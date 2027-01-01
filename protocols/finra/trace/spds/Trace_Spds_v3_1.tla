-------------------------- MODULE Trace_Spds_v3_1 --------------------------
(***************************************************************************)
(* Financial Industry Regulatory Authority Securitized Products            *)
(* Dissemination Service v3.1                                              *)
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
(* Datetime: 14 bytes                                                      *)
(***************************************************************************)

Datetime ==
    [ year   : Sample(4),
      month  : Sample(2),
      day    : Sample(2),
      hour   : Sample(2),
      minute : Sample(2),
      second : Sample(2) ]

EncodeDatetime(message) ==
    message.year
        \o message.month
        \o message.day
        \o message.hour
        \o message.minute
        \o message.second

DecodeDatetime(bytes) ==
    LET year == ReadBytes(bytes, 4) IN IF ~year.ok THEN Fail ELSE
    LET month == ReadBytes(year.rest, 2) IN IF ~month.ok THEN Fail ELSE
    LET day == ReadBytes(month.rest, 2) IN IF ~day.ok THEN Fail ELSE
    LET hour == ReadBytes(day.rest, 2) IN IF ~hour.ok THEN Fail ELSE
    LET minute == ReadBytes(hour.rest, 2) IN IF ~minute.ok THEN Fail ELSE
    LET second == ReadBytes(minute.rest, 2) IN IF ~second.ok THEN Fail ELSE
    Ok([ year   |-> year.value,
         month  |-> month.value,
         day    |-> day.value,
         hour   |-> hour.value,
         minute |-> minute.value,
         second |-> second.value ], second.rest)

ZeroDatetime ==
    [ year   |-> [i \in 1 .. 4 |-> 0],
      month  |-> [i \in 1 .. 2 |-> 0],
      day    |-> [i \in 1 .. 2 |-> 0],
      hour   |-> [i \in 1 .. 2 |-> 0],
      minute |-> [i \in 1 .. 2 |-> 0],
      second |-> [i \in 1 .. 2 |-> 0] ]

(* Datetime at zero, then each field in turn at the values it is checked at *)
CheckedDatetime ==
    { ZeroDatetime }
        \cup { [ZeroDatetime EXCEPT !.year = one] : one \in Sample(4) }
        \cup { [ZeroDatetime EXCEPT !.month = one] : one \in Sample(2) }
        \cup { [ZeroDatetime EXCEPT !.day = one] : one \in Sample(2) }
        \cup { [ZeroDatetime EXCEPT !.hour = one] : one \in Sample(2) }
        \cup { [ZeroDatetime EXCEPT !.minute = one] : one \in Sample(2) }
        \cup { [ZeroDatetime EXCEPT !.second = one] : one \in Sample(2) }

(***************************************************************************)
(* Message Header: 22 bytes                                                *)
(***************************************************************************)

MessageHeader ==
    [ tradeIdentifier          : Sample(7),
      marketCenterOriginatorId : Sample(1),
      datetime                 : Datetime ]

EncodeMessageHeader(message) ==
    message.tradeIdentifier
        \o message.marketCenterOriginatorId
        \o EncodeDatetime(message.datetime)

DecodeMessageHeader(bytes) ==
    LET tradeIdentifier == ReadBytes(bytes, 7) IN IF ~tradeIdentifier.ok THEN Fail ELSE
    LET marketCenterOriginatorId == ReadBytes(tradeIdentifier.rest, 1) IN IF ~marketCenterOriginatorId.ok THEN Fail ELSE
    LET datetime == DecodeDatetime(marketCenterOriginatorId.rest) IN IF ~datetime.ok THEN Fail ELSE
    Ok([ tradeIdentifier          |-> tradeIdentifier.value,
         marketCenterOriginatorId |-> marketCenterOriginatorId.value,
         datetime                 |-> datetime.value ], datetime.rest)

ZeroMessageHeader ==
    [ tradeIdentifier          |-> [i \in 1 .. 7 |-> 0],
      marketCenterOriginatorId |-> [i \in 1 .. 1 |-> 0],
      datetime                 |-> ZeroDatetime ]

(* Message Header at zero, then each field in turn at the values it is checked at *)
CheckedMessageHeader ==
    { ZeroMessageHeader }
        \cup { [ZeroMessageHeader EXCEPT !.tradeIdentifier = one] : one \in Sample(7) }
        \cup { [ZeroMessageHeader EXCEPT !.marketCenterOriginatorId = one] : one \in Sample(1) }
        \cup { [ZeroMessageHeader EXCEPT !.datetime = one] : one \in CheckedDatetime }

(***************************************************************************)
(* Label: 40 bytes                                                         *)
(***************************************************************************)

Label ==
    [ symbol         : Sample(14),
      cusip          : Sample(9),
      bsym           : Sample(12),
      subProductType : Sample(5) ]

EncodeLabel(message) ==
    message.symbol
        \o message.cusip
        \o message.bsym
        \o message.subProductType

DecodeLabel(bytes) ==
    LET symbol == ReadBytes(bytes, 14) IN IF ~symbol.ok THEN Fail ELSE
    LET cusip == ReadBytes(symbol.rest, 9) IN IF ~cusip.ok THEN Fail ELSE
    LET bsym == ReadBytes(cusip.rest, 12) IN IF ~bsym.ok THEN Fail ELSE
    LET subProductType == ReadBytes(bsym.rest, 5) IN IF ~subProductType.ok THEN Fail ELSE
    Ok([ symbol         |-> symbol.value,
         cusip          |-> cusip.value,
         bsym           |-> bsym.value,
         subProductType |-> subProductType.value ], subProductType.rest)

ZeroLabel ==
    [ symbol         |-> [i \in 1 .. 14 |-> 0],
      cusip          |-> [i \in 1 .. 9 |-> 0],
      bsym           |-> [i \in 1 .. 12 |-> 0],
      subProductType |-> [i \in 1 .. 5 |-> 0] ]

(* Label at zero, then each field in turn at the values it is checked at *)
CheckedLabel ==
    { ZeroLabel }
        \cup { [ZeroLabel EXCEPT !.symbol = one] : one \in Sample(14) }
        \cup { [ZeroLabel EXCEPT !.cusip = one] : one \in Sample(9) }
        \cup { [ZeroLabel EXCEPT !.bsym = one] : one \in Sample(12) }
        \cup { [ZeroLabel EXCEPT !.subProductType = one] : one \in Sample(5) }

(***************************************************************************)
(* Original Dissemination Date: 8 bytes                                    *)
(***************************************************************************)

OriginalDisseminationDate ==
    [ year  : Sample(4),
      month : Sample(2),
      day   : Sample(2) ]

EncodeOriginalDisseminationDate(message) ==
    message.year
        \o message.month
        \o message.day

DecodeOriginalDisseminationDate(bytes) ==
    LET year == ReadBytes(bytes, 4) IN IF ~year.ok THEN Fail ELSE
    LET month == ReadBytes(year.rest, 2) IN IF ~month.ok THEN Fail ELSE
    LET day == ReadBytes(month.rest, 2) IN IF ~day.ok THEN Fail ELSE
    Ok([ year  |-> year.value,
         month |-> month.value,
         day   |-> day.value ], day.rest)

ZeroOriginalDisseminationDate ==
    [ year  |-> [i \in 1 .. 4 |-> 0],
      month |-> [i \in 1 .. 2 |-> 0],
      day   |-> [i \in 1 .. 2 |-> 0] ]

(* Original Dissemination Date at zero, then each field in turn at the values it is checked at *)
CheckedOriginalDisseminationDate ==
    { ZeroOriginalDisseminationDate }
        \cup { [ZeroOriginalDisseminationDate EXCEPT !.year = one] : one \in Sample(4) }
        \cup { [ZeroOriginalDisseminationDate EXCEPT !.month = one] : one \in Sample(2) }
        \cup { [ZeroOriginalDisseminationDate EXCEPT !.day = one] : one \in Sample(2) }

(***************************************************************************)
(* Execution Datetime: 14 bytes                                            *)
(***************************************************************************)

ExecutionDatetime ==
    [ year   : Sample(4),
      month  : Sample(2),
      day    : Sample(2),
      hour   : Sample(2),
      minute : Sample(2),
      second : Sample(2) ]

EncodeExecutionDatetime(message) ==
    message.year
        \o message.month
        \o message.day
        \o message.hour
        \o message.minute
        \o message.second

DecodeExecutionDatetime(bytes) ==
    LET year == ReadBytes(bytes, 4) IN IF ~year.ok THEN Fail ELSE
    LET month == ReadBytes(year.rest, 2) IN IF ~month.ok THEN Fail ELSE
    LET day == ReadBytes(month.rest, 2) IN IF ~day.ok THEN Fail ELSE
    LET hour == ReadBytes(day.rest, 2) IN IF ~hour.ok THEN Fail ELSE
    LET minute == ReadBytes(hour.rest, 2) IN IF ~minute.ok THEN Fail ELSE
    LET second == ReadBytes(minute.rest, 2) IN IF ~second.ok THEN Fail ELSE
    Ok([ year   |-> year.value,
         month  |-> month.value,
         day    |-> day.value,
         hour   |-> hour.value,
         minute |-> minute.value,
         second |-> second.value ], second.rest)

ZeroExecutionDatetime ==
    [ year   |-> [i \in 1 .. 4 |-> 0],
      month  |-> [i \in 1 .. 2 |-> 0],
      day    |-> [i \in 1 .. 2 |-> 0],
      hour   |-> [i \in 1 .. 2 |-> 0],
      minute |-> [i \in 1 .. 2 |-> 0],
      second |-> [i \in 1 .. 2 |-> 0] ]

(* Execution Datetime at zero, then each field in turn at the values it is checked at *)
CheckedExecutionDatetime ==
    { ZeroExecutionDatetime }
        \cup { [ZeroExecutionDatetime EXCEPT !.year = one] : one \in Sample(4) }
        \cup { [ZeroExecutionDatetime EXCEPT !.month = one] : one \in Sample(2) }
        \cup { [ZeroExecutionDatetime EXCEPT !.day = one] : one \in Sample(2) }
        \cup { [ZeroExecutionDatetime EXCEPT !.hour = one] : one \in Sample(2) }
        \cup { [ZeroExecutionDatetime EXCEPT !.minute = one] : one \in Sample(2) }
        \cup { [ZeroExecutionDatetime EXCEPT !.second = one] : one \in Sample(2) }

(***************************************************************************)
(* Settlement Date: 8 bytes                                                *)
(***************************************************************************)

SettlementDate ==
    [ year  : Sample(4),
      month : Sample(2),
      day   : Sample(2) ]

EncodeSettlementDate(message) ==
    message.year
        \o message.month
        \o message.day

DecodeSettlementDate(bytes) ==
    LET year == ReadBytes(bytes, 4) IN IF ~year.ok THEN Fail ELSE
    LET month == ReadBytes(year.rest, 2) IN IF ~month.ok THEN Fail ELSE
    LET day == ReadBytes(month.rest, 2) IN IF ~day.ok THEN Fail ELSE
    Ok([ year  |-> year.value,
         month |-> month.value,
         day   |-> day.value ], day.rest)

ZeroSettlementDate ==
    [ year  |-> [i \in 1 .. 4 |-> 0],
      month |-> [i \in 1 .. 2 |-> 0],
      day   |-> [i \in 1 .. 2 |-> 0] ]

(* Settlement Date at zero, then each field in turn at the values it is checked at *)
CheckedSettlementDate ==
    { ZeroSettlementDate }
        \cup { [ZeroSettlementDate EXCEPT !.year = one] : one \in Sample(4) }
        \cup { [ZeroSettlementDate EXCEPT !.month = one] : one \in Sample(2) }
        \cup { [ZeroSettlementDate EXCEPT !.day = one] : one \in Sample(2) }

(***************************************************************************)
(* Trade Information: 76 bytes                                             *)
(***************************************************************************)

TradeInformation ==
    [ quantityIndicator     : Sample(1),
      quantity              : Sample(14),
      price                 : Sample(11),
      remuneration          : Sample(1),
      specialPriceIndicator : Sample(1),
      side                  : Sample(1),
      asOfIndicator         : Sample(1),
      executionDatetime     : ExecutionDatetime,
      futureUse             : Sample(2),
      saleCondition3        : Sample(1),
      saleCondition4        : Sample(1),
      settlementDate        : SettlementDate,
      factor                : Sample(12),
      reportingPartyType    : Sample(1),
      contraPartyType       : Sample(1),
      atsIndicator          : Sample(1),
      allocations           : Sample(5) ]

EncodeTradeInformation(message) ==
    message.quantityIndicator
        \o message.quantity
        \o message.price
        \o message.remuneration
        \o message.specialPriceIndicator
        \o message.side
        \o message.asOfIndicator
        \o EncodeExecutionDatetime(message.executionDatetime)
        \o message.futureUse
        \o message.saleCondition3
        \o message.saleCondition4
        \o EncodeSettlementDate(message.settlementDate)
        \o message.factor
        \o message.reportingPartyType
        \o message.contraPartyType
        \o message.atsIndicator
        \o message.allocations

DecodeTradeInformation(bytes) ==
    LET quantityIndicator == ReadBytes(bytes, 1) IN IF ~quantityIndicator.ok THEN Fail ELSE
    LET quantity == ReadBytes(quantityIndicator.rest, 14) IN IF ~quantity.ok THEN Fail ELSE
    LET price == ReadBytes(quantity.rest, 11) IN IF ~price.ok THEN Fail ELSE
    LET remuneration == ReadBytes(price.rest, 1) IN IF ~remuneration.ok THEN Fail ELSE
    LET specialPriceIndicator == ReadBytes(remuneration.rest, 1) IN IF ~specialPriceIndicator.ok THEN Fail ELSE
    LET side == ReadBytes(specialPriceIndicator.rest, 1) IN IF ~side.ok THEN Fail ELSE
    LET asOfIndicator == ReadBytes(side.rest, 1) IN IF ~asOfIndicator.ok THEN Fail ELSE
    LET executionDatetime == DecodeExecutionDatetime(asOfIndicator.rest) IN IF ~executionDatetime.ok THEN Fail ELSE
    LET futureUse == ReadBytes(executionDatetime.rest, 2) IN IF ~futureUse.ok THEN Fail ELSE
    LET saleCondition3 == ReadBytes(futureUse.rest, 1) IN IF ~saleCondition3.ok THEN Fail ELSE
    LET saleCondition4 == ReadBytes(saleCondition3.rest, 1) IN IF ~saleCondition4.ok THEN Fail ELSE
    LET settlementDate == DecodeSettlementDate(saleCondition4.rest) IN IF ~settlementDate.ok THEN Fail ELSE
    LET factor == ReadBytes(settlementDate.rest, 12) IN IF ~factor.ok THEN Fail ELSE
    LET reportingPartyType == ReadBytes(factor.rest, 1) IN IF ~reportingPartyType.ok THEN Fail ELSE
    LET contraPartyType == ReadBytes(reportingPartyType.rest, 1) IN IF ~contraPartyType.ok THEN Fail ELSE
    LET atsIndicator == ReadBytes(contraPartyType.rest, 1) IN IF ~atsIndicator.ok THEN Fail ELSE
    LET allocations == ReadBytes(atsIndicator.rest, 5) IN IF ~allocations.ok THEN Fail ELSE
    Ok([ quantityIndicator     |-> quantityIndicator.value,
         quantity              |-> quantity.value,
         price                 |-> price.value,
         remuneration          |-> remuneration.value,
         specialPriceIndicator |-> specialPriceIndicator.value,
         side                  |-> side.value,
         asOfIndicator         |-> asOfIndicator.value,
         executionDatetime     |-> executionDatetime.value,
         futureUse             |-> futureUse.value,
         saleCondition3        |-> saleCondition3.value,
         saleCondition4        |-> saleCondition4.value,
         settlementDate        |-> settlementDate.value,
         factor                |-> factor.value,
         reportingPartyType    |-> reportingPartyType.value,
         contraPartyType       |-> contraPartyType.value,
         atsIndicator          |-> atsIndicator.value,
         allocations           |-> allocations.value ], allocations.rest)

ZeroTradeInformation ==
    [ quantityIndicator     |-> [i \in 1 .. 1 |-> 0],
      quantity              |-> [i \in 1 .. 14 |-> 0],
      price                 |-> [i \in 1 .. 11 |-> 0],
      remuneration          |-> [i \in 1 .. 1 |-> 0],
      specialPriceIndicator |-> [i \in 1 .. 1 |-> 0],
      side                  |-> [i \in 1 .. 1 |-> 0],
      asOfIndicator         |-> [i \in 1 .. 1 |-> 0],
      executionDatetime     |-> ZeroExecutionDatetime,
      futureUse             |-> [i \in 1 .. 2 |-> 0],
      saleCondition3        |-> [i \in 1 .. 1 |-> 0],
      saleCondition4        |-> [i \in 1 .. 1 |-> 0],
      settlementDate        |-> ZeroSettlementDate,
      factor                |-> [i \in 1 .. 12 |-> 0],
      reportingPartyType    |-> [i \in 1 .. 1 |-> 0],
      contraPartyType       |-> [i \in 1 .. 1 |-> 0],
      atsIndicator          |-> [i \in 1 .. 1 |-> 0],
      allocations           |-> [i \in 1 .. 5 |-> 0] ]

(* Trade Information at zero, then each field in turn at the values it is checked at *)
CheckedTradeInformation ==
    { ZeroTradeInformation }
        \cup { [ZeroTradeInformation EXCEPT !.quantityIndicator = one] : one \in Sample(1) }
        \cup { [ZeroTradeInformation EXCEPT !.quantity = one] : one \in Sample(14) }
        \cup { [ZeroTradeInformation EXCEPT !.price = one] : one \in Sample(11) }
        \cup { [ZeroTradeInformation EXCEPT !.remuneration = one] : one \in Sample(1) }
        \cup { [ZeroTradeInformation EXCEPT !.specialPriceIndicator = one] : one \in Sample(1) }
        \cup { [ZeroTradeInformation EXCEPT !.side = one] : one \in Sample(1) }
        \cup { [ZeroTradeInformation EXCEPT !.asOfIndicator = one] : one \in Sample(1) }
        \cup { [ZeroTradeInformation EXCEPT !.executionDatetime = one] : one \in CheckedExecutionDatetime }
        \cup { [ZeroTradeInformation EXCEPT !.futureUse = one] : one \in Sample(2) }
        \cup { [ZeroTradeInformation EXCEPT !.saleCondition3 = one] : one \in Sample(1) }
        \cup { [ZeroTradeInformation EXCEPT !.saleCondition4 = one] : one \in Sample(1) }
        \cup { [ZeroTradeInformation EXCEPT !.settlementDate = one] : one \in CheckedSettlementDate }
        \cup { [ZeroTradeInformation EXCEPT !.factor = one] : one \in Sample(12) }
        \cup { [ZeroTradeInformation EXCEPT !.reportingPartyType = one] : one \in Sample(1) }
        \cup { [ZeroTradeInformation EXCEPT !.contraPartyType = one] : one \in Sample(1) }
        \cup { [ZeroTradeInformation EXCEPT !.atsIndicator = one] : one \in Sample(1) }
        \cup { [ZeroTradeInformation EXCEPT !.allocations = one] : one \in Sample(5) }

(***************************************************************************)
(* Trade Report Message: 147 bytes                                         *)
(***************************************************************************)

TradeReportMessage ==
    [ messageHeader             : MessageHeader,
      label                     : Label,
      originalDisseminationDate : OriginalDisseminationDate,
      tradeInformation          : TradeInformation,
      changeIndicator           : Sample(1) ]

EncodeTradeReportMessage(message) ==
    EncodeMessageHeader(message.messageHeader)
        \o EncodeLabel(message.label)
        \o EncodeOriginalDisseminationDate(message.originalDisseminationDate)
        \o EncodeTradeInformation(message.tradeInformation)
        \o message.changeIndicator

DecodeTradeReportMessage(bytes) ==
    LET messageHeader == DecodeMessageHeader(bytes) IN IF ~messageHeader.ok THEN Fail ELSE
    LET label == DecodeLabel(messageHeader.rest) IN IF ~label.ok THEN Fail ELSE
    LET originalDisseminationDate == DecodeOriginalDisseminationDate(label.rest) IN IF ~originalDisseminationDate.ok THEN Fail ELSE
    LET tradeInformation == DecodeTradeInformation(originalDisseminationDate.rest) IN IF ~tradeInformation.ok THEN Fail ELSE
    LET changeIndicator == ReadBytes(tradeInformation.rest, 1) IN IF ~changeIndicator.ok THEN Fail ELSE
    Ok([ messageHeader             |-> messageHeader.value,
         label                     |-> label.value,
         originalDisseminationDate |-> originalDisseminationDate.value,
         tradeInformation          |-> tradeInformation.value,
         changeIndicator           |-> changeIndicator.value ], changeIndicator.rest)

ZeroTradeReportMessage ==
    [ messageHeader             |-> ZeroMessageHeader,
      label                     |-> ZeroLabel,
      originalDisseminationDate |-> ZeroOriginalDisseminationDate,
      tradeInformation          |-> ZeroTradeInformation,
      changeIndicator           |-> [i \in 1 .. 1 |-> 0] ]

(* Trade Report Message at zero, then each field in turn at the values it is checked at *)
CheckedTradeReportMessage ==
    { ZeroTradeReportMessage }
        \cup { [ZeroTradeReportMessage EXCEPT !.messageHeader = one] : one \in CheckedMessageHeader }
        \cup { [ZeroTradeReportMessage EXCEPT !.label = one] : one \in CheckedLabel }
        \cup { [ZeroTradeReportMessage EXCEPT !.originalDisseminationDate = one] : one \in CheckedOriginalDisseminationDate }
        \cup { [ZeroTradeReportMessage EXCEPT !.tradeInformation = one] : one \in CheckedTradeInformation }
        \cup { [ZeroTradeReportMessage EXCEPT !.changeIndicator = one] : one \in Sample(1) }

(***************************************************************************)
(* Datetime: 14 bytes                                                      *)
(***************************************************************************)

Datetime2 ==
    [ year   : Sample(4),
      month  : Sample(2),
      day    : Sample(2),
      hour   : Sample(2),
      minute : Sample(2),
      second : Sample(2) ]

EncodeDatetime2(message) ==
    message.year
        \o message.month
        \o message.day
        \o message.hour
        \o message.minute
        \o message.second

DecodeDatetime2(bytes) ==
    LET year == ReadBytes(bytes, 4) IN IF ~year.ok THEN Fail ELSE
    LET month == ReadBytes(year.rest, 2) IN IF ~month.ok THEN Fail ELSE
    LET day == ReadBytes(month.rest, 2) IN IF ~day.ok THEN Fail ELSE
    LET hour == ReadBytes(day.rest, 2) IN IF ~hour.ok THEN Fail ELSE
    LET minute == ReadBytes(hour.rest, 2) IN IF ~minute.ok THEN Fail ELSE
    LET second == ReadBytes(minute.rest, 2) IN IF ~second.ok THEN Fail ELSE
    Ok([ year   |-> year.value,
         month  |-> month.value,
         day    |-> day.value,
         hour   |-> hour.value,
         minute |-> minute.value,
         second |-> second.value ], second.rest)

ZeroDatetime2 ==
    [ year   |-> [i \in 1 .. 4 |-> 0],
      month  |-> [i \in 1 .. 2 |-> 0],
      day    |-> [i \in 1 .. 2 |-> 0],
      hour   |-> [i \in 1 .. 2 |-> 0],
      minute |-> [i \in 1 .. 2 |-> 0],
      second |-> [i \in 1 .. 2 |-> 0] ]

(* Datetime at zero, then each field in turn at the values it is checked at *)
CheckedDatetime2 ==
    { ZeroDatetime2 }
        \cup { [ZeroDatetime2 EXCEPT !.year = one] : one \in Sample(4) }
        \cup { [ZeroDatetime2 EXCEPT !.month = one] : one \in Sample(2) }
        \cup { [ZeroDatetime2 EXCEPT !.day = one] : one \in Sample(2) }
        \cup { [ZeroDatetime2 EXCEPT !.hour = one] : one \in Sample(2) }
        \cup { [ZeroDatetime2 EXCEPT !.minute = one] : one \in Sample(2) }
        \cup { [ZeroDatetime2 EXCEPT !.second = one] : one \in Sample(2) }

(***************************************************************************)
(* Message Header: 22 bytes                                                *)
(***************************************************************************)

MessageHeader2 ==
    [ tradeIdentifier          : Sample(7),
      marketCenterOriginatorId : Sample(1),
      datetime                 : Datetime2 ]

EncodeMessageHeader2(message) ==
    message.tradeIdentifier
        \o message.marketCenterOriginatorId
        \o EncodeDatetime2(message.datetime)

DecodeMessageHeader2(bytes) ==
    LET tradeIdentifier == ReadBytes(bytes, 7) IN IF ~tradeIdentifier.ok THEN Fail ELSE
    LET marketCenterOriginatorId == ReadBytes(tradeIdentifier.rest, 1) IN IF ~marketCenterOriginatorId.ok THEN Fail ELSE
    LET datetime == DecodeDatetime2(marketCenterOriginatorId.rest) IN IF ~datetime.ok THEN Fail ELSE
    Ok([ tradeIdentifier          |-> tradeIdentifier.value,
         marketCenterOriginatorId |-> marketCenterOriginatorId.value,
         datetime                 |-> datetime.value ], datetime.rest)

ZeroMessageHeader2 ==
    [ tradeIdentifier          |-> [i \in 1 .. 7 |-> 0],
      marketCenterOriginatorId |-> [i \in 1 .. 1 |-> 0],
      datetime                 |-> ZeroDatetime2 ]

(* Message Header at zero, then each field in turn at the values it is checked at *)
CheckedMessageHeader2 ==
    { ZeroMessageHeader2 }
        \cup { [ZeroMessageHeader2 EXCEPT !.tradeIdentifier = one] : one \in Sample(7) }
        \cup { [ZeroMessageHeader2 EXCEPT !.marketCenterOriginatorId = one] : one \in Sample(1) }
        \cup { [ZeroMessageHeader2 EXCEPT !.datetime = one] : one \in CheckedDatetime2 }

(***************************************************************************)
(* Mbs Label: 30 bytes                                                     *)
(***************************************************************************)

MbsLabel ==
    [ rdid           : Sample(25),
      subProductType : Sample(5) ]

EncodeMbsLabel(message) ==
    message.rdid
        \o message.subProductType

DecodeMbsLabel(bytes) ==
    LET rdid == ReadBytes(bytes, 25) IN IF ~rdid.ok THEN Fail ELSE
    LET subProductType == ReadBytes(rdid.rest, 5) IN IF ~subProductType.ok THEN Fail ELSE
    Ok([ rdid           |-> rdid.value,
         subProductType |-> subProductType.value ], subProductType.rest)

ZeroMbsLabel ==
    [ rdid           |-> [i \in 1 .. 25 |-> 0],
      subProductType |-> [i \in 1 .. 5 |-> 0] ]

(* Mbs Label at zero, then each field in turn at the values it is checked at *)
CheckedMbsLabel ==
    { ZeroMbsLabel }
        \cup { [ZeroMbsLabel EXCEPT !.rdid = one] : one \in Sample(25) }
        \cup { [ZeroMbsLabel EXCEPT !.subProductType = one] : one \in Sample(5) }

(***************************************************************************)
(* Original Dissemination Date: 8 bytes                                    *)
(***************************************************************************)

OriginalDisseminationDate2 ==
    [ year  : Sample(4),
      month : Sample(2),
      day   : Sample(2) ]

EncodeOriginalDisseminationDate2(message) ==
    message.year
        \o message.month
        \o message.day

DecodeOriginalDisseminationDate2(bytes) ==
    LET year == ReadBytes(bytes, 4) IN IF ~year.ok THEN Fail ELSE
    LET month == ReadBytes(year.rest, 2) IN IF ~month.ok THEN Fail ELSE
    LET day == ReadBytes(month.rest, 2) IN IF ~day.ok THEN Fail ELSE
    Ok([ year  |-> year.value,
         month |-> month.value,
         day   |-> day.value ], day.rest)

ZeroOriginalDisseminationDate2 ==
    [ year  |-> [i \in 1 .. 4 |-> 0],
      month |-> [i \in 1 .. 2 |-> 0],
      day   |-> [i \in 1 .. 2 |-> 0] ]

(* Original Dissemination Date at zero, then each field in turn at the values it is checked at *)
CheckedOriginalDisseminationDate2 ==
    { ZeroOriginalDisseminationDate2 }
        \cup { [ZeroOriginalDisseminationDate2 EXCEPT !.year = one] : one \in Sample(4) }
        \cup { [ZeroOriginalDisseminationDate2 EXCEPT !.month = one] : one \in Sample(2) }
        \cup { [ZeroOriginalDisseminationDate2 EXCEPT !.day = one] : one \in Sample(2) }

(***************************************************************************)
(* Execution Datetime: 14 bytes                                            *)
(***************************************************************************)

ExecutionDatetime2 ==
    [ year   : Sample(4),
      month  : Sample(2),
      day    : Sample(2),
      hour   : Sample(2),
      minute : Sample(2),
      second : Sample(2) ]

EncodeExecutionDatetime2(message) ==
    message.year
        \o message.month
        \o message.day
        \o message.hour
        \o message.minute
        \o message.second

DecodeExecutionDatetime2(bytes) ==
    LET year == ReadBytes(bytes, 4) IN IF ~year.ok THEN Fail ELSE
    LET month == ReadBytes(year.rest, 2) IN IF ~month.ok THEN Fail ELSE
    LET day == ReadBytes(month.rest, 2) IN IF ~day.ok THEN Fail ELSE
    LET hour == ReadBytes(day.rest, 2) IN IF ~hour.ok THEN Fail ELSE
    LET minute == ReadBytes(hour.rest, 2) IN IF ~minute.ok THEN Fail ELSE
    LET second == ReadBytes(minute.rest, 2) IN IF ~second.ok THEN Fail ELSE
    Ok([ year   |-> year.value,
         month  |-> month.value,
         day    |-> day.value,
         hour   |-> hour.value,
         minute |-> minute.value,
         second |-> second.value ], second.rest)

ZeroExecutionDatetime2 ==
    [ year   |-> [i \in 1 .. 4 |-> 0],
      month  |-> [i \in 1 .. 2 |-> 0],
      day    |-> [i \in 1 .. 2 |-> 0],
      hour   |-> [i \in 1 .. 2 |-> 0],
      minute |-> [i \in 1 .. 2 |-> 0],
      second |-> [i \in 1 .. 2 |-> 0] ]

(* Execution Datetime at zero, then each field in turn at the values it is checked at *)
CheckedExecutionDatetime2 ==
    { ZeroExecutionDatetime2 }
        \cup { [ZeroExecutionDatetime2 EXCEPT !.year = one] : one \in Sample(4) }
        \cup { [ZeroExecutionDatetime2 EXCEPT !.month = one] : one \in Sample(2) }
        \cup { [ZeroExecutionDatetime2 EXCEPT !.day = one] : one \in Sample(2) }
        \cup { [ZeroExecutionDatetime2 EXCEPT !.hour = one] : one \in Sample(2) }
        \cup { [ZeroExecutionDatetime2 EXCEPT !.minute = one] : one \in Sample(2) }
        \cup { [ZeroExecutionDatetime2 EXCEPT !.second = one] : one \in Sample(2) }

(***************************************************************************)
(* Settlement Date: 8 bytes                                                *)
(***************************************************************************)

SettlementDate2 ==
    [ year  : Sample(4),
      month : Sample(2),
      day   : Sample(2) ]

EncodeSettlementDate2(message) ==
    message.year
        \o message.month
        \o message.day

DecodeSettlementDate2(bytes) ==
    LET year == ReadBytes(bytes, 4) IN IF ~year.ok THEN Fail ELSE
    LET month == ReadBytes(year.rest, 2) IN IF ~month.ok THEN Fail ELSE
    LET day == ReadBytes(month.rest, 2) IN IF ~day.ok THEN Fail ELSE
    Ok([ year  |-> year.value,
         month |-> month.value,
         day   |-> day.value ], day.rest)

ZeroSettlementDate2 ==
    [ year  |-> [i \in 1 .. 4 |-> 0],
      month |-> [i \in 1 .. 2 |-> 0],
      day   |-> [i \in 1 .. 2 |-> 0] ]

(* Settlement Date at zero, then each field in turn at the values it is checked at *)
CheckedSettlementDate2 ==
    { ZeroSettlementDate2 }
        \cup { [ZeroSettlementDate2 EXCEPT !.year = one] : one \in Sample(4) }
        \cup { [ZeroSettlementDate2 EXCEPT !.month = one] : one \in Sample(2) }
        \cup { [ZeroSettlementDate2 EXCEPT !.day = one] : one \in Sample(2) }

(***************************************************************************)
(* Mbs Trade Information: 64 bytes                                         *)
(***************************************************************************)

MbsTradeInformation ==
    [ quantityIndicator     : Sample(1),
      quantity              : Sample(14),
      price                 : Sample(11),
      remuneration          : Sample(1),
      specialPriceIndicator : Sample(1),
      side                  : Sample(1),
      asOfIndicator         : Sample(1),
      executionDatetime     : ExecutionDatetime2,
      futureUse             : Sample(2),
      saleCondition3        : Sample(1),
      saleCondition4        : Sample(1),
      settlementDate        : SettlementDate2,
      reportingPartyType    : Sample(1),
      contraPartyType       : Sample(1),
      atsIndicator          : Sample(1),
      allocations           : Sample(5) ]

EncodeMbsTradeInformation(message) ==
    message.quantityIndicator
        \o message.quantity
        \o message.price
        \o message.remuneration
        \o message.specialPriceIndicator
        \o message.side
        \o message.asOfIndicator
        \o EncodeExecutionDatetime2(message.executionDatetime)
        \o message.futureUse
        \o message.saleCondition3
        \o message.saleCondition4
        \o EncodeSettlementDate2(message.settlementDate)
        \o message.reportingPartyType
        \o message.contraPartyType
        \o message.atsIndicator
        \o message.allocations

DecodeMbsTradeInformation(bytes) ==
    LET quantityIndicator == ReadBytes(bytes, 1) IN IF ~quantityIndicator.ok THEN Fail ELSE
    LET quantity == ReadBytes(quantityIndicator.rest, 14) IN IF ~quantity.ok THEN Fail ELSE
    LET price == ReadBytes(quantity.rest, 11) IN IF ~price.ok THEN Fail ELSE
    LET remuneration == ReadBytes(price.rest, 1) IN IF ~remuneration.ok THEN Fail ELSE
    LET specialPriceIndicator == ReadBytes(remuneration.rest, 1) IN IF ~specialPriceIndicator.ok THEN Fail ELSE
    LET side == ReadBytes(specialPriceIndicator.rest, 1) IN IF ~side.ok THEN Fail ELSE
    LET asOfIndicator == ReadBytes(side.rest, 1) IN IF ~asOfIndicator.ok THEN Fail ELSE
    LET executionDatetime == DecodeExecutionDatetime2(asOfIndicator.rest) IN IF ~executionDatetime.ok THEN Fail ELSE
    LET futureUse == ReadBytes(executionDatetime.rest, 2) IN IF ~futureUse.ok THEN Fail ELSE
    LET saleCondition3 == ReadBytes(futureUse.rest, 1) IN IF ~saleCondition3.ok THEN Fail ELSE
    LET saleCondition4 == ReadBytes(saleCondition3.rest, 1) IN IF ~saleCondition4.ok THEN Fail ELSE
    LET settlementDate == DecodeSettlementDate2(saleCondition4.rest) IN IF ~settlementDate.ok THEN Fail ELSE
    LET reportingPartyType == ReadBytes(settlementDate.rest, 1) IN IF ~reportingPartyType.ok THEN Fail ELSE
    LET contraPartyType == ReadBytes(reportingPartyType.rest, 1) IN IF ~contraPartyType.ok THEN Fail ELSE
    LET atsIndicator == ReadBytes(contraPartyType.rest, 1) IN IF ~atsIndicator.ok THEN Fail ELSE
    LET allocations == ReadBytes(atsIndicator.rest, 5) IN IF ~allocations.ok THEN Fail ELSE
    Ok([ quantityIndicator     |-> quantityIndicator.value,
         quantity              |-> quantity.value,
         price                 |-> price.value,
         remuneration          |-> remuneration.value,
         specialPriceIndicator |-> specialPriceIndicator.value,
         side                  |-> side.value,
         asOfIndicator         |-> asOfIndicator.value,
         executionDatetime     |-> executionDatetime.value,
         futureUse             |-> futureUse.value,
         saleCondition3        |-> saleCondition3.value,
         saleCondition4        |-> saleCondition4.value,
         settlementDate        |-> settlementDate.value,
         reportingPartyType    |-> reportingPartyType.value,
         contraPartyType       |-> contraPartyType.value,
         atsIndicator          |-> atsIndicator.value,
         allocations           |-> allocations.value ], allocations.rest)

ZeroMbsTradeInformation ==
    [ quantityIndicator     |-> [i \in 1 .. 1 |-> 0],
      quantity              |-> [i \in 1 .. 14 |-> 0],
      price                 |-> [i \in 1 .. 11 |-> 0],
      remuneration          |-> [i \in 1 .. 1 |-> 0],
      specialPriceIndicator |-> [i \in 1 .. 1 |-> 0],
      side                  |-> [i \in 1 .. 1 |-> 0],
      asOfIndicator         |-> [i \in 1 .. 1 |-> 0],
      executionDatetime     |-> ZeroExecutionDatetime2,
      futureUse             |-> [i \in 1 .. 2 |-> 0],
      saleCondition3        |-> [i \in 1 .. 1 |-> 0],
      saleCondition4        |-> [i \in 1 .. 1 |-> 0],
      settlementDate        |-> ZeroSettlementDate2,
      reportingPartyType    |-> [i \in 1 .. 1 |-> 0],
      contraPartyType       |-> [i \in 1 .. 1 |-> 0],
      atsIndicator          |-> [i \in 1 .. 1 |-> 0],
      allocations           |-> [i \in 1 .. 5 |-> 0] ]

(* Mbs Trade Information at zero, then each field in turn at the values it is checked at *)
CheckedMbsTradeInformation ==
    { ZeroMbsTradeInformation }
        \cup { [ZeroMbsTradeInformation EXCEPT !.quantityIndicator = one] : one \in Sample(1) }
        \cup { [ZeroMbsTradeInformation EXCEPT !.quantity = one] : one \in Sample(14) }
        \cup { [ZeroMbsTradeInformation EXCEPT !.price = one] : one \in Sample(11) }
        \cup { [ZeroMbsTradeInformation EXCEPT !.remuneration = one] : one \in Sample(1) }
        \cup { [ZeroMbsTradeInformation EXCEPT !.specialPriceIndicator = one] : one \in Sample(1) }
        \cup { [ZeroMbsTradeInformation EXCEPT !.side = one] : one \in Sample(1) }
        \cup { [ZeroMbsTradeInformation EXCEPT !.asOfIndicator = one] : one \in Sample(1) }
        \cup { [ZeroMbsTradeInformation EXCEPT !.executionDatetime = one] : one \in CheckedExecutionDatetime2 }
        \cup { [ZeroMbsTradeInformation EXCEPT !.futureUse = one] : one \in Sample(2) }
        \cup { [ZeroMbsTradeInformation EXCEPT !.saleCondition3 = one] : one \in Sample(1) }
        \cup { [ZeroMbsTradeInformation EXCEPT !.saleCondition4 = one] : one \in Sample(1) }
        \cup { [ZeroMbsTradeInformation EXCEPT !.settlementDate = one] : one \in CheckedSettlementDate2 }
        \cup { [ZeroMbsTradeInformation EXCEPT !.reportingPartyType = one] : one \in Sample(1) }
        \cup { [ZeroMbsTradeInformation EXCEPT !.contraPartyType = one] : one \in Sample(1) }
        \cup { [ZeroMbsTradeInformation EXCEPT !.atsIndicator = one] : one \in Sample(1) }
        \cup { [ZeroMbsTradeInformation EXCEPT !.allocations = one] : one \in Sample(5) }

(***************************************************************************)
(* Mbs Trade Report Message: 125 bytes                                     *)
(***************************************************************************)

MbsTradeReportMessage ==
    [ messageHeader             : MessageHeader2,
      mbsLabel                  : MbsLabel,
      originalDisseminationDate : OriginalDisseminationDate2,
      mbsTradeInformation       : MbsTradeInformation,
      changeIndicator           : Sample(1) ]

EncodeMbsTradeReportMessage(message) ==
    EncodeMessageHeader2(message.messageHeader)
        \o EncodeMbsLabel(message.mbsLabel)
        \o EncodeOriginalDisseminationDate2(message.originalDisseminationDate)
        \o EncodeMbsTradeInformation(message.mbsTradeInformation)
        \o message.changeIndicator

DecodeMbsTradeReportMessage(bytes) ==
    LET messageHeader == DecodeMessageHeader2(bytes) IN IF ~messageHeader.ok THEN Fail ELSE
    LET mbsLabel == DecodeMbsLabel(messageHeader.rest) IN IF ~mbsLabel.ok THEN Fail ELSE
    LET originalDisseminationDate == DecodeOriginalDisseminationDate2(mbsLabel.rest) IN IF ~originalDisseminationDate.ok THEN Fail ELSE
    LET mbsTradeInformation == DecodeMbsTradeInformation(originalDisseminationDate.rest) IN IF ~mbsTradeInformation.ok THEN Fail ELSE
    LET changeIndicator == ReadBytes(mbsTradeInformation.rest, 1) IN IF ~changeIndicator.ok THEN Fail ELSE
    Ok([ messageHeader             |-> messageHeader.value,
         mbsLabel                  |-> mbsLabel.value,
         originalDisseminationDate |-> originalDisseminationDate.value,
         mbsTradeInformation       |-> mbsTradeInformation.value,
         changeIndicator           |-> changeIndicator.value ], changeIndicator.rest)

ZeroMbsTradeReportMessage ==
    [ messageHeader             |-> ZeroMessageHeader2,
      mbsLabel                  |-> ZeroMbsLabel,
      originalDisseminationDate |-> ZeroOriginalDisseminationDate2,
      mbsTradeInformation       |-> ZeroMbsTradeInformation,
      changeIndicator           |-> [i \in 1 .. 1 |-> 0] ]

(* Mbs Trade Report Message at zero, then each field in turn at the values it is checked at *)
CheckedMbsTradeReportMessage ==
    { ZeroMbsTradeReportMessage }
        \cup { [ZeroMbsTradeReportMessage EXCEPT !.messageHeader = one] : one \in CheckedMessageHeader2 }
        \cup { [ZeroMbsTradeReportMessage EXCEPT !.mbsLabel = one] : one \in CheckedMbsLabel }
        \cup { [ZeroMbsTradeReportMessage EXCEPT !.originalDisseminationDate = one] : one \in CheckedOriginalDisseminationDate2 }
        \cup { [ZeroMbsTradeReportMessage EXCEPT !.mbsTradeInformation = one] : one \in CheckedMbsTradeInformation }
        \cup { [ZeroMbsTradeReportMessage EXCEPT !.changeIndicator = one] : one \in Sample(1) }

(***************************************************************************)
(* Datetime: 14 bytes                                                      *)
(***************************************************************************)

Datetime3 ==
    [ year   : Sample(4),
      month  : Sample(2),
      day    : Sample(2),
      hour   : Sample(2),
      minute : Sample(2),
      second : Sample(2) ]

EncodeDatetime3(message) ==
    message.year
        \o message.month
        \o message.day
        \o message.hour
        \o message.minute
        \o message.second

DecodeDatetime3(bytes) ==
    LET year == ReadBytes(bytes, 4) IN IF ~year.ok THEN Fail ELSE
    LET month == ReadBytes(year.rest, 2) IN IF ~month.ok THEN Fail ELSE
    LET day == ReadBytes(month.rest, 2) IN IF ~day.ok THEN Fail ELSE
    LET hour == ReadBytes(day.rest, 2) IN IF ~hour.ok THEN Fail ELSE
    LET minute == ReadBytes(hour.rest, 2) IN IF ~minute.ok THEN Fail ELSE
    LET second == ReadBytes(minute.rest, 2) IN IF ~second.ok THEN Fail ELSE
    Ok([ year   |-> year.value,
         month  |-> month.value,
         day    |-> day.value,
         hour   |-> hour.value,
         minute |-> minute.value,
         second |-> second.value ], second.rest)

ZeroDatetime3 ==
    [ year   |-> [i \in 1 .. 4 |-> 0],
      month  |-> [i \in 1 .. 2 |-> 0],
      day    |-> [i \in 1 .. 2 |-> 0],
      hour   |-> [i \in 1 .. 2 |-> 0],
      minute |-> [i \in 1 .. 2 |-> 0],
      second |-> [i \in 1 .. 2 |-> 0] ]

(* Datetime at zero, then each field in turn at the values it is checked at *)
CheckedDatetime3 ==
    { ZeroDatetime3 }
        \cup { [ZeroDatetime3 EXCEPT !.year = one] : one \in Sample(4) }
        \cup { [ZeroDatetime3 EXCEPT !.month = one] : one \in Sample(2) }
        \cup { [ZeroDatetime3 EXCEPT !.day = one] : one \in Sample(2) }
        \cup { [ZeroDatetime3 EXCEPT !.hour = one] : one \in Sample(2) }
        \cup { [ZeroDatetime3 EXCEPT !.minute = one] : one \in Sample(2) }
        \cup { [ZeroDatetime3 EXCEPT !.second = one] : one \in Sample(2) }

(***************************************************************************)
(* Message Header: 22 bytes                                                *)
(***************************************************************************)

MessageHeader3 ==
    [ tradeIdentifier          : Sample(7),
      marketCenterOriginatorId : Sample(1),
      datetime                 : Datetime3 ]

EncodeMessageHeader3(message) ==
    message.tradeIdentifier
        \o message.marketCenterOriginatorId
        \o EncodeDatetime3(message.datetime)

DecodeMessageHeader3(bytes) ==
    LET tradeIdentifier == ReadBytes(bytes, 7) IN IF ~tradeIdentifier.ok THEN Fail ELSE
    LET marketCenterOriginatorId == ReadBytes(tradeIdentifier.rest, 1) IN IF ~marketCenterOriginatorId.ok THEN Fail ELSE
    LET datetime == DecodeDatetime3(marketCenterOriginatorId.rest) IN IF ~datetime.ok THEN Fail ELSE
    Ok([ tradeIdentifier          |-> tradeIdentifier.value,
         marketCenterOriginatorId |-> marketCenterOriginatorId.value,
         datetime                 |-> datetime.value ], datetime.rest)

ZeroMessageHeader3 ==
    [ tradeIdentifier          |-> [i \in 1 .. 7 |-> 0],
      marketCenterOriginatorId |-> [i \in 1 .. 1 |-> 0],
      datetime                 |-> ZeroDatetime3 ]

(* Message Header at zero, then each field in turn at the values it is checked at *)
CheckedMessageHeader3 ==
    { ZeroMessageHeader3 }
        \cup { [ZeroMessageHeader3 EXCEPT !.tradeIdentifier = one] : one \in Sample(7) }
        \cup { [ZeroMessageHeader3 EXCEPT !.marketCenterOriginatorId = one] : one \in Sample(1) }
        \cup { [ZeroMessageHeader3 EXCEPT !.datetime = one] : one \in CheckedDatetime3 }

(***************************************************************************)
(* Label: 40 bytes                                                         *)
(***************************************************************************)

Label2 ==
    [ symbol         : Sample(14),
      cusip          : Sample(9),
      bsym           : Sample(12),
      subProductType : Sample(5) ]

EncodeLabel2(message) ==
    message.symbol
        \o message.cusip
        \o message.bsym
        \o message.subProductType

DecodeLabel2(bytes) ==
    LET symbol == ReadBytes(bytes, 14) IN IF ~symbol.ok THEN Fail ELSE
    LET cusip == ReadBytes(symbol.rest, 9) IN IF ~cusip.ok THEN Fail ELSE
    LET bsym == ReadBytes(cusip.rest, 12) IN IF ~bsym.ok THEN Fail ELSE
    LET subProductType == ReadBytes(bsym.rest, 5) IN IF ~subProductType.ok THEN Fail ELSE
    Ok([ symbol         |-> symbol.value,
         cusip          |-> cusip.value,
         bsym           |-> bsym.value,
         subProductType |-> subProductType.value ], subProductType.rest)

ZeroLabel2 ==
    [ symbol         |-> [i \in 1 .. 14 |-> 0],
      cusip          |-> [i \in 1 .. 9 |-> 0],
      bsym           |-> [i \in 1 .. 12 |-> 0],
      subProductType |-> [i \in 1 .. 5 |-> 0] ]

(* Label at zero, then each field in turn at the values it is checked at *)
CheckedLabel2 ==
    { ZeroLabel2 }
        \cup { [ZeroLabel2 EXCEPT !.symbol = one] : one \in Sample(14) }
        \cup { [ZeroLabel2 EXCEPT !.cusip = one] : one \in Sample(9) }
        \cup { [ZeroLabel2 EXCEPT !.bsym = one] : one \in Sample(12) }
        \cup { [ZeroLabel2 EXCEPT !.subProductType = one] : one \in Sample(5) }

(***************************************************************************)
(* Original Dissemination Date: 8 bytes                                    *)
(***************************************************************************)

OriginalDisseminationDate3 ==
    [ year  : Sample(4),
      month : Sample(2),
      day   : Sample(2) ]

EncodeOriginalDisseminationDate3(message) ==
    message.year
        \o message.month
        \o message.day

DecodeOriginalDisseminationDate3(bytes) ==
    LET year == ReadBytes(bytes, 4) IN IF ~year.ok THEN Fail ELSE
    LET month == ReadBytes(year.rest, 2) IN IF ~month.ok THEN Fail ELSE
    LET day == ReadBytes(month.rest, 2) IN IF ~day.ok THEN Fail ELSE
    Ok([ year  |-> year.value,
         month |-> month.value,
         day   |-> day.value ], day.rest)

ZeroOriginalDisseminationDate3 ==
    [ year  |-> [i \in 1 .. 4 |-> 0],
      month |-> [i \in 1 .. 2 |-> 0],
      day   |-> [i \in 1 .. 2 |-> 0] ]

(* Original Dissemination Date at zero, then each field in turn at the values it is checked at *)
CheckedOriginalDisseminationDate3 ==
    { ZeroOriginalDisseminationDate3 }
        \cup { [ZeroOriginalDisseminationDate3 EXCEPT !.year = one] : one \in Sample(4) }
        \cup { [ZeroOriginalDisseminationDate3 EXCEPT !.month = one] : one \in Sample(2) }
        \cup { [ZeroOriginalDisseminationDate3 EXCEPT !.day = one] : one \in Sample(2) }

(***************************************************************************)
(* Execution Datetime: 14 bytes                                            *)
(***************************************************************************)

ExecutionDatetime3 ==
    [ year   : Sample(4),
      month  : Sample(2),
      day    : Sample(2),
      hour   : Sample(2),
      minute : Sample(2),
      second : Sample(2) ]

EncodeExecutionDatetime3(message) ==
    message.year
        \o message.month
        \o message.day
        \o message.hour
        \o message.minute
        \o message.second

DecodeExecutionDatetime3(bytes) ==
    LET year == ReadBytes(bytes, 4) IN IF ~year.ok THEN Fail ELSE
    LET month == ReadBytes(year.rest, 2) IN IF ~month.ok THEN Fail ELSE
    LET day == ReadBytes(month.rest, 2) IN IF ~day.ok THEN Fail ELSE
    LET hour == ReadBytes(day.rest, 2) IN IF ~hour.ok THEN Fail ELSE
    LET minute == ReadBytes(hour.rest, 2) IN IF ~minute.ok THEN Fail ELSE
    LET second == ReadBytes(minute.rest, 2) IN IF ~second.ok THEN Fail ELSE
    Ok([ year   |-> year.value,
         month  |-> month.value,
         day    |-> day.value,
         hour   |-> hour.value,
         minute |-> minute.value,
         second |-> second.value ], second.rest)

ZeroExecutionDatetime3 ==
    [ year   |-> [i \in 1 .. 4 |-> 0],
      month  |-> [i \in 1 .. 2 |-> 0],
      day    |-> [i \in 1 .. 2 |-> 0],
      hour   |-> [i \in 1 .. 2 |-> 0],
      minute |-> [i \in 1 .. 2 |-> 0],
      second |-> [i \in 1 .. 2 |-> 0] ]

(* Execution Datetime at zero, then each field in turn at the values it is checked at *)
CheckedExecutionDatetime3 ==
    { ZeroExecutionDatetime3 }
        \cup { [ZeroExecutionDatetime3 EXCEPT !.year = one] : one \in Sample(4) }
        \cup { [ZeroExecutionDatetime3 EXCEPT !.month = one] : one \in Sample(2) }
        \cup { [ZeroExecutionDatetime3 EXCEPT !.day = one] : one \in Sample(2) }
        \cup { [ZeroExecutionDatetime3 EXCEPT !.hour = one] : one \in Sample(2) }
        \cup { [ZeroExecutionDatetime3 EXCEPT !.minute = one] : one \in Sample(2) }
        \cup { [ZeroExecutionDatetime3 EXCEPT !.second = one] : one \in Sample(2) }

(***************************************************************************)
(* Settlement Date: 8 bytes                                                *)
(***************************************************************************)

SettlementDate3 ==
    [ year  : Sample(4),
      month : Sample(2),
      day   : Sample(2) ]

EncodeSettlementDate3(message) ==
    message.year
        \o message.month
        \o message.day

DecodeSettlementDate3(bytes) ==
    LET year == ReadBytes(bytes, 4) IN IF ~year.ok THEN Fail ELSE
    LET month == ReadBytes(year.rest, 2) IN IF ~month.ok THEN Fail ELSE
    LET day == ReadBytes(month.rest, 2) IN IF ~day.ok THEN Fail ELSE
    Ok([ year  |-> year.value,
         month |-> month.value,
         day   |-> day.value ], day.rest)

ZeroSettlementDate3 ==
    [ year  |-> [i \in 1 .. 4 |-> 0],
      month |-> [i \in 1 .. 2 |-> 0],
      day   |-> [i \in 1 .. 2 |-> 0] ]

(* Settlement Date at zero, then each field in turn at the values it is checked at *)
CheckedSettlementDate3 ==
    { ZeroSettlementDate3 }
        \cup { [ZeroSettlementDate3 EXCEPT !.year = one] : one \in Sample(4) }
        \cup { [ZeroSettlementDate3 EXCEPT !.month = one] : one \in Sample(2) }
        \cup { [ZeroSettlementDate3 EXCEPT !.day = one] : one \in Sample(2) }

(***************************************************************************)
(* Original Trade Information: 76 bytes                                    *)
(***************************************************************************)

OriginalTradeInformation ==
    [ quantityIndicator     : Sample(1),
      quantity              : Sample(14),
      price                 : Sample(11),
      remuneration          : Sample(1),
      specialPriceIndicator : Sample(1),
      side                  : Sample(1),
      asOfIndicator         : Sample(1),
      executionDatetime     : ExecutionDatetime3,
      futureUse             : Sample(2),
      saleCondition3        : Sample(1),
      saleCondition4        : Sample(1),
      settlementDate        : SettlementDate3,
      factor                : Sample(12),
      reportingPartyType    : Sample(1),
      contraPartyType       : Sample(1),
      atsIndicator          : Sample(1),
      allocations           : Sample(5) ]

EncodeOriginalTradeInformation(message) ==
    message.quantityIndicator
        \o message.quantity
        \o message.price
        \o message.remuneration
        \o message.specialPriceIndicator
        \o message.side
        \o message.asOfIndicator
        \o EncodeExecutionDatetime3(message.executionDatetime)
        \o message.futureUse
        \o message.saleCondition3
        \o message.saleCondition4
        \o EncodeSettlementDate3(message.settlementDate)
        \o message.factor
        \o message.reportingPartyType
        \o message.contraPartyType
        \o message.atsIndicator
        \o message.allocations

DecodeOriginalTradeInformation(bytes) ==
    LET quantityIndicator == ReadBytes(bytes, 1) IN IF ~quantityIndicator.ok THEN Fail ELSE
    LET quantity == ReadBytes(quantityIndicator.rest, 14) IN IF ~quantity.ok THEN Fail ELSE
    LET price == ReadBytes(quantity.rest, 11) IN IF ~price.ok THEN Fail ELSE
    LET remuneration == ReadBytes(price.rest, 1) IN IF ~remuneration.ok THEN Fail ELSE
    LET specialPriceIndicator == ReadBytes(remuneration.rest, 1) IN IF ~specialPriceIndicator.ok THEN Fail ELSE
    LET side == ReadBytes(specialPriceIndicator.rest, 1) IN IF ~side.ok THEN Fail ELSE
    LET asOfIndicator == ReadBytes(side.rest, 1) IN IF ~asOfIndicator.ok THEN Fail ELSE
    LET executionDatetime == DecodeExecutionDatetime3(asOfIndicator.rest) IN IF ~executionDatetime.ok THEN Fail ELSE
    LET futureUse == ReadBytes(executionDatetime.rest, 2) IN IF ~futureUse.ok THEN Fail ELSE
    LET saleCondition3 == ReadBytes(futureUse.rest, 1) IN IF ~saleCondition3.ok THEN Fail ELSE
    LET saleCondition4 == ReadBytes(saleCondition3.rest, 1) IN IF ~saleCondition4.ok THEN Fail ELSE
    LET settlementDate == DecodeSettlementDate3(saleCondition4.rest) IN IF ~settlementDate.ok THEN Fail ELSE
    LET factor == ReadBytes(settlementDate.rest, 12) IN IF ~factor.ok THEN Fail ELSE
    LET reportingPartyType == ReadBytes(factor.rest, 1) IN IF ~reportingPartyType.ok THEN Fail ELSE
    LET contraPartyType == ReadBytes(reportingPartyType.rest, 1) IN IF ~contraPartyType.ok THEN Fail ELSE
    LET atsIndicator == ReadBytes(contraPartyType.rest, 1) IN IF ~atsIndicator.ok THEN Fail ELSE
    LET allocations == ReadBytes(atsIndicator.rest, 5) IN IF ~allocations.ok THEN Fail ELSE
    Ok([ quantityIndicator     |-> quantityIndicator.value,
         quantity              |-> quantity.value,
         price                 |-> price.value,
         remuneration          |-> remuneration.value,
         specialPriceIndicator |-> specialPriceIndicator.value,
         side                  |-> side.value,
         asOfIndicator         |-> asOfIndicator.value,
         executionDatetime     |-> executionDatetime.value,
         futureUse             |-> futureUse.value,
         saleCondition3        |-> saleCondition3.value,
         saleCondition4        |-> saleCondition4.value,
         settlementDate        |-> settlementDate.value,
         factor                |-> factor.value,
         reportingPartyType    |-> reportingPartyType.value,
         contraPartyType       |-> contraPartyType.value,
         atsIndicator          |-> atsIndicator.value,
         allocations           |-> allocations.value ], allocations.rest)

ZeroOriginalTradeInformation ==
    [ quantityIndicator     |-> [i \in 1 .. 1 |-> 0],
      quantity              |-> [i \in 1 .. 14 |-> 0],
      price                 |-> [i \in 1 .. 11 |-> 0],
      remuneration          |-> [i \in 1 .. 1 |-> 0],
      specialPriceIndicator |-> [i \in 1 .. 1 |-> 0],
      side                  |-> [i \in 1 .. 1 |-> 0],
      asOfIndicator         |-> [i \in 1 .. 1 |-> 0],
      executionDatetime     |-> ZeroExecutionDatetime3,
      futureUse             |-> [i \in 1 .. 2 |-> 0],
      saleCondition3        |-> [i \in 1 .. 1 |-> 0],
      saleCondition4        |-> [i \in 1 .. 1 |-> 0],
      settlementDate        |-> ZeroSettlementDate3,
      factor                |-> [i \in 1 .. 12 |-> 0],
      reportingPartyType    |-> [i \in 1 .. 1 |-> 0],
      contraPartyType       |-> [i \in 1 .. 1 |-> 0],
      atsIndicator          |-> [i \in 1 .. 1 |-> 0],
      allocations           |-> [i \in 1 .. 5 |-> 0] ]

(* Original Trade Information at zero, then each field in turn at the values it is checked at *)
CheckedOriginalTradeInformation ==
    { ZeroOriginalTradeInformation }
        \cup { [ZeroOriginalTradeInformation EXCEPT !.quantityIndicator = one] : one \in Sample(1) }
        \cup { [ZeroOriginalTradeInformation EXCEPT !.quantity = one] : one \in Sample(14) }
        \cup { [ZeroOriginalTradeInformation EXCEPT !.price = one] : one \in Sample(11) }
        \cup { [ZeroOriginalTradeInformation EXCEPT !.remuneration = one] : one \in Sample(1) }
        \cup { [ZeroOriginalTradeInformation EXCEPT !.specialPriceIndicator = one] : one \in Sample(1) }
        \cup { [ZeroOriginalTradeInformation EXCEPT !.side = one] : one \in Sample(1) }
        \cup { [ZeroOriginalTradeInformation EXCEPT !.asOfIndicator = one] : one \in Sample(1) }
        \cup { [ZeroOriginalTradeInformation EXCEPT !.executionDatetime = one] : one \in CheckedExecutionDatetime3 }
        \cup { [ZeroOriginalTradeInformation EXCEPT !.futureUse = one] : one \in Sample(2) }
        \cup { [ZeroOriginalTradeInformation EXCEPT !.saleCondition3 = one] : one \in Sample(1) }
        \cup { [ZeroOriginalTradeInformation EXCEPT !.saleCondition4 = one] : one \in Sample(1) }
        \cup { [ZeroOriginalTradeInformation EXCEPT !.settlementDate = one] : one \in CheckedSettlementDate3 }
        \cup { [ZeroOriginalTradeInformation EXCEPT !.factor = one] : one \in Sample(12) }
        \cup { [ZeroOriginalTradeInformation EXCEPT !.reportingPartyType = one] : one \in Sample(1) }
        \cup { [ZeroOriginalTradeInformation EXCEPT !.contraPartyType = one] : one \in Sample(1) }
        \cup { [ZeroOriginalTradeInformation EXCEPT !.atsIndicator = one] : one \in Sample(1) }
        \cup { [ZeroOriginalTradeInformation EXCEPT !.allocations = one] : one \in Sample(5) }

(***************************************************************************)
(* Trade Summary Information: 34 bytes                                     *)
(***************************************************************************)

TradeSummaryInformation ==
    [ highPrice       : Sample(11),
      lowPrice        : Sample(11),
      lastSalePrice   : Sample(11),
      changeIndicator : Sample(1) ]

EncodeTradeSummaryInformation(message) ==
    message.highPrice
        \o message.lowPrice
        \o message.lastSalePrice
        \o message.changeIndicator

DecodeTradeSummaryInformation(bytes) ==
    LET highPrice == ReadBytes(bytes, 11) IN IF ~highPrice.ok THEN Fail ELSE
    LET lowPrice == ReadBytes(highPrice.rest, 11) IN IF ~lowPrice.ok THEN Fail ELSE
    LET lastSalePrice == ReadBytes(lowPrice.rest, 11) IN IF ~lastSalePrice.ok THEN Fail ELSE
    LET changeIndicator == ReadBytes(lastSalePrice.rest, 1) IN IF ~changeIndicator.ok THEN Fail ELSE
    Ok([ highPrice       |-> highPrice.value,
         lowPrice        |-> lowPrice.value,
         lastSalePrice   |-> lastSalePrice.value,
         changeIndicator |-> changeIndicator.value ], changeIndicator.rest)

ZeroTradeSummaryInformation ==
    [ highPrice       |-> [i \in 1 .. 11 |-> 0],
      lowPrice        |-> [i \in 1 .. 11 |-> 0],
      lastSalePrice   |-> [i \in 1 .. 11 |-> 0],
      changeIndicator |-> [i \in 1 .. 1 |-> 0] ]

(* Trade Summary Information at zero, then each field in turn at the values it is checked at *)
CheckedTradeSummaryInformation ==
    { ZeroTradeSummaryInformation }
        \cup { [ZeroTradeSummaryInformation EXCEPT !.highPrice = one] : one \in Sample(11) }
        \cup { [ZeroTradeSummaryInformation EXCEPT !.lowPrice = one] : one \in Sample(11) }
        \cup { [ZeroTradeSummaryInformation EXCEPT !.lastSalePrice = one] : one \in Sample(11) }
        \cup { [ZeroTradeSummaryInformation EXCEPT !.changeIndicator = one] : one \in Sample(1) }

(***************************************************************************)
(* Trade Cancel Message: 188 bytes                                         *)
(***************************************************************************)

TradeCancelMessage ==
    [ messageHeader             : MessageHeader3,
      label                     : Label2,
      originalDisseminationDate : OriginalDisseminationDate3,
      originalTradeIdentifier   : Sample(7),
      reportFunction            : Sample(1),
      originalTradeInformation  : OriginalTradeInformation,
      tradeSummaryInformation   : TradeSummaryInformation ]

EncodeTradeCancelMessage(message) ==
    EncodeMessageHeader3(message.messageHeader)
        \o EncodeLabel2(message.label)
        \o EncodeOriginalDisseminationDate3(message.originalDisseminationDate)
        \o message.originalTradeIdentifier
        \o message.reportFunction
        \o EncodeOriginalTradeInformation(message.originalTradeInformation)
        \o EncodeTradeSummaryInformation(message.tradeSummaryInformation)

DecodeTradeCancelMessage(bytes) ==
    LET messageHeader == DecodeMessageHeader3(bytes) IN IF ~messageHeader.ok THEN Fail ELSE
    LET label == DecodeLabel2(messageHeader.rest) IN IF ~label.ok THEN Fail ELSE
    LET originalDisseminationDate == DecodeOriginalDisseminationDate3(label.rest) IN IF ~originalDisseminationDate.ok THEN Fail ELSE
    LET originalTradeIdentifier == ReadBytes(originalDisseminationDate.rest, 7) IN IF ~originalTradeIdentifier.ok THEN Fail ELSE
    LET reportFunction == ReadBytes(originalTradeIdentifier.rest, 1) IN IF ~reportFunction.ok THEN Fail ELSE
    LET originalTradeInformation == DecodeOriginalTradeInformation(reportFunction.rest) IN IF ~originalTradeInformation.ok THEN Fail ELSE
    LET tradeSummaryInformation == DecodeTradeSummaryInformation(originalTradeInformation.rest) IN IF ~tradeSummaryInformation.ok THEN Fail ELSE
    Ok([ messageHeader             |-> messageHeader.value,
         label                     |-> label.value,
         originalDisseminationDate |-> originalDisseminationDate.value,
         originalTradeIdentifier   |-> originalTradeIdentifier.value,
         reportFunction            |-> reportFunction.value,
         originalTradeInformation  |-> originalTradeInformation.value,
         tradeSummaryInformation   |-> tradeSummaryInformation.value ], tradeSummaryInformation.rest)

ZeroTradeCancelMessage ==
    [ messageHeader             |-> ZeroMessageHeader3,
      label                     |-> ZeroLabel2,
      originalDisseminationDate |-> ZeroOriginalDisseminationDate3,
      originalTradeIdentifier   |-> [i \in 1 .. 7 |-> 0],
      reportFunction            |-> [i \in 1 .. 1 |-> 0],
      originalTradeInformation  |-> ZeroOriginalTradeInformation,
      tradeSummaryInformation   |-> ZeroTradeSummaryInformation ]

(* Trade Cancel Message at zero, then each field in turn at the values it is checked at *)
CheckedTradeCancelMessage ==
    { ZeroTradeCancelMessage }
        \cup { [ZeroTradeCancelMessage EXCEPT !.messageHeader = one] : one \in CheckedMessageHeader3 }
        \cup { [ZeroTradeCancelMessage EXCEPT !.label = one] : one \in CheckedLabel2 }
        \cup { [ZeroTradeCancelMessage EXCEPT !.originalDisseminationDate = one] : one \in CheckedOriginalDisseminationDate3 }
        \cup { [ZeroTradeCancelMessage EXCEPT !.originalTradeIdentifier = one] : one \in Sample(7) }
        \cup { [ZeroTradeCancelMessage EXCEPT !.reportFunction = one] : one \in Sample(1) }
        \cup { [ZeroTradeCancelMessage EXCEPT !.originalTradeInformation = one] : one \in CheckedOriginalTradeInformation }
        \cup { [ZeroTradeCancelMessage EXCEPT !.tradeSummaryInformation = one] : one \in CheckedTradeSummaryInformation }

(***************************************************************************)
(* Datetime: 14 bytes                                                      *)
(***************************************************************************)

Datetime4 ==
    [ year   : Sample(4),
      month  : Sample(2),
      day    : Sample(2),
      hour   : Sample(2),
      minute : Sample(2),
      second : Sample(2) ]

EncodeDatetime4(message) ==
    message.year
        \o message.month
        \o message.day
        \o message.hour
        \o message.minute
        \o message.second

DecodeDatetime4(bytes) ==
    LET year == ReadBytes(bytes, 4) IN IF ~year.ok THEN Fail ELSE
    LET month == ReadBytes(year.rest, 2) IN IF ~month.ok THEN Fail ELSE
    LET day == ReadBytes(month.rest, 2) IN IF ~day.ok THEN Fail ELSE
    LET hour == ReadBytes(day.rest, 2) IN IF ~hour.ok THEN Fail ELSE
    LET minute == ReadBytes(hour.rest, 2) IN IF ~minute.ok THEN Fail ELSE
    LET second == ReadBytes(minute.rest, 2) IN IF ~second.ok THEN Fail ELSE
    Ok([ year   |-> year.value,
         month  |-> month.value,
         day    |-> day.value,
         hour   |-> hour.value,
         minute |-> minute.value,
         second |-> second.value ], second.rest)

ZeroDatetime4 ==
    [ year   |-> [i \in 1 .. 4 |-> 0],
      month  |-> [i \in 1 .. 2 |-> 0],
      day    |-> [i \in 1 .. 2 |-> 0],
      hour   |-> [i \in 1 .. 2 |-> 0],
      minute |-> [i \in 1 .. 2 |-> 0],
      second |-> [i \in 1 .. 2 |-> 0] ]

(* Datetime at zero, then each field in turn at the values it is checked at *)
CheckedDatetime4 ==
    { ZeroDatetime4 }
        \cup { [ZeroDatetime4 EXCEPT !.year = one] : one \in Sample(4) }
        \cup { [ZeroDatetime4 EXCEPT !.month = one] : one \in Sample(2) }
        \cup { [ZeroDatetime4 EXCEPT !.day = one] : one \in Sample(2) }
        \cup { [ZeroDatetime4 EXCEPT !.hour = one] : one \in Sample(2) }
        \cup { [ZeroDatetime4 EXCEPT !.minute = one] : one \in Sample(2) }
        \cup { [ZeroDatetime4 EXCEPT !.second = one] : one \in Sample(2) }

(***************************************************************************)
(* Message Header: 22 bytes                                                *)
(***************************************************************************)

MessageHeader4 ==
    [ tradeIdentifier          : Sample(7),
      marketCenterOriginatorId : Sample(1),
      datetime                 : Datetime4 ]

EncodeMessageHeader4(message) ==
    message.tradeIdentifier
        \o message.marketCenterOriginatorId
        \o EncodeDatetime4(message.datetime)

DecodeMessageHeader4(bytes) ==
    LET tradeIdentifier == ReadBytes(bytes, 7) IN IF ~tradeIdentifier.ok THEN Fail ELSE
    LET marketCenterOriginatorId == ReadBytes(tradeIdentifier.rest, 1) IN IF ~marketCenterOriginatorId.ok THEN Fail ELSE
    LET datetime == DecodeDatetime4(marketCenterOriginatorId.rest) IN IF ~datetime.ok THEN Fail ELSE
    Ok([ tradeIdentifier          |-> tradeIdentifier.value,
         marketCenterOriginatorId |-> marketCenterOriginatorId.value,
         datetime                 |-> datetime.value ], datetime.rest)

ZeroMessageHeader4 ==
    [ tradeIdentifier          |-> [i \in 1 .. 7 |-> 0],
      marketCenterOriginatorId |-> [i \in 1 .. 1 |-> 0],
      datetime                 |-> ZeroDatetime4 ]

(* Message Header at zero, then each field in turn at the values it is checked at *)
CheckedMessageHeader4 ==
    { ZeroMessageHeader4 }
        \cup { [ZeroMessageHeader4 EXCEPT !.tradeIdentifier = one] : one \in Sample(7) }
        \cup { [ZeroMessageHeader4 EXCEPT !.marketCenterOriginatorId = one] : one \in Sample(1) }
        \cup { [ZeroMessageHeader4 EXCEPT !.datetime = one] : one \in CheckedDatetime4 }

(***************************************************************************)
(* Mbs Label: 30 bytes                                                     *)
(***************************************************************************)

MbsLabel2 ==
    [ rdid           : Sample(25),
      subProductType : Sample(5) ]

EncodeMbsLabel2(message) ==
    message.rdid
        \o message.subProductType

DecodeMbsLabel2(bytes) ==
    LET rdid == ReadBytes(bytes, 25) IN IF ~rdid.ok THEN Fail ELSE
    LET subProductType == ReadBytes(rdid.rest, 5) IN IF ~subProductType.ok THEN Fail ELSE
    Ok([ rdid           |-> rdid.value,
         subProductType |-> subProductType.value ], subProductType.rest)

ZeroMbsLabel2 ==
    [ rdid           |-> [i \in 1 .. 25 |-> 0],
      subProductType |-> [i \in 1 .. 5 |-> 0] ]

(* Mbs Label at zero, then each field in turn at the values it is checked at *)
CheckedMbsLabel2 ==
    { ZeroMbsLabel2 }
        \cup { [ZeroMbsLabel2 EXCEPT !.rdid = one] : one \in Sample(25) }
        \cup { [ZeroMbsLabel2 EXCEPT !.subProductType = one] : one \in Sample(5) }

(***************************************************************************)
(* Original Dissemination Date: 8 bytes                                    *)
(***************************************************************************)

OriginalDisseminationDate4 ==
    [ year  : Sample(4),
      month : Sample(2),
      day   : Sample(2) ]

EncodeOriginalDisseminationDate4(message) ==
    message.year
        \o message.month
        \o message.day

DecodeOriginalDisseminationDate4(bytes) ==
    LET year == ReadBytes(bytes, 4) IN IF ~year.ok THEN Fail ELSE
    LET month == ReadBytes(year.rest, 2) IN IF ~month.ok THEN Fail ELSE
    LET day == ReadBytes(month.rest, 2) IN IF ~day.ok THEN Fail ELSE
    Ok([ year  |-> year.value,
         month |-> month.value,
         day   |-> day.value ], day.rest)

ZeroOriginalDisseminationDate4 ==
    [ year  |-> [i \in 1 .. 4 |-> 0],
      month |-> [i \in 1 .. 2 |-> 0],
      day   |-> [i \in 1 .. 2 |-> 0] ]

(* Original Dissemination Date at zero, then each field in turn at the values it is checked at *)
CheckedOriginalDisseminationDate4 ==
    { ZeroOriginalDisseminationDate4 }
        \cup { [ZeroOriginalDisseminationDate4 EXCEPT !.year = one] : one \in Sample(4) }
        \cup { [ZeroOriginalDisseminationDate4 EXCEPT !.month = one] : one \in Sample(2) }
        \cup { [ZeroOriginalDisseminationDate4 EXCEPT !.day = one] : one \in Sample(2) }

(***************************************************************************)
(* Execution Datetime: 14 bytes                                            *)
(***************************************************************************)

ExecutionDatetime4 ==
    [ year   : Sample(4),
      month  : Sample(2),
      day    : Sample(2),
      hour   : Sample(2),
      minute : Sample(2),
      second : Sample(2) ]

EncodeExecutionDatetime4(message) ==
    message.year
        \o message.month
        \o message.day
        \o message.hour
        \o message.minute
        \o message.second

DecodeExecutionDatetime4(bytes) ==
    LET year == ReadBytes(bytes, 4) IN IF ~year.ok THEN Fail ELSE
    LET month == ReadBytes(year.rest, 2) IN IF ~month.ok THEN Fail ELSE
    LET day == ReadBytes(month.rest, 2) IN IF ~day.ok THEN Fail ELSE
    LET hour == ReadBytes(day.rest, 2) IN IF ~hour.ok THEN Fail ELSE
    LET minute == ReadBytes(hour.rest, 2) IN IF ~minute.ok THEN Fail ELSE
    LET second == ReadBytes(minute.rest, 2) IN IF ~second.ok THEN Fail ELSE
    Ok([ year   |-> year.value,
         month  |-> month.value,
         day    |-> day.value,
         hour   |-> hour.value,
         minute |-> minute.value,
         second |-> second.value ], second.rest)

ZeroExecutionDatetime4 ==
    [ year   |-> [i \in 1 .. 4 |-> 0],
      month  |-> [i \in 1 .. 2 |-> 0],
      day    |-> [i \in 1 .. 2 |-> 0],
      hour   |-> [i \in 1 .. 2 |-> 0],
      minute |-> [i \in 1 .. 2 |-> 0],
      second |-> [i \in 1 .. 2 |-> 0] ]

(* Execution Datetime at zero, then each field in turn at the values it is checked at *)
CheckedExecutionDatetime4 ==
    { ZeroExecutionDatetime4 }
        \cup { [ZeroExecutionDatetime4 EXCEPT !.year = one] : one \in Sample(4) }
        \cup { [ZeroExecutionDatetime4 EXCEPT !.month = one] : one \in Sample(2) }
        \cup { [ZeroExecutionDatetime4 EXCEPT !.day = one] : one \in Sample(2) }
        \cup { [ZeroExecutionDatetime4 EXCEPT !.hour = one] : one \in Sample(2) }
        \cup { [ZeroExecutionDatetime4 EXCEPT !.minute = one] : one \in Sample(2) }
        \cup { [ZeroExecutionDatetime4 EXCEPT !.second = one] : one \in Sample(2) }

(***************************************************************************)
(* Settlement Date: 8 bytes                                                *)
(***************************************************************************)

SettlementDate4 ==
    [ year  : Sample(4),
      month : Sample(2),
      day   : Sample(2) ]

EncodeSettlementDate4(message) ==
    message.year
        \o message.month
        \o message.day

DecodeSettlementDate4(bytes) ==
    LET year == ReadBytes(bytes, 4) IN IF ~year.ok THEN Fail ELSE
    LET month == ReadBytes(year.rest, 2) IN IF ~month.ok THEN Fail ELSE
    LET day == ReadBytes(month.rest, 2) IN IF ~day.ok THEN Fail ELSE
    Ok([ year  |-> year.value,
         month |-> month.value,
         day   |-> day.value ], day.rest)

ZeroSettlementDate4 ==
    [ year  |-> [i \in 1 .. 4 |-> 0],
      month |-> [i \in 1 .. 2 |-> 0],
      day   |-> [i \in 1 .. 2 |-> 0] ]

(* Settlement Date at zero, then each field in turn at the values it is checked at *)
CheckedSettlementDate4 ==
    { ZeroSettlementDate4 }
        \cup { [ZeroSettlementDate4 EXCEPT !.year = one] : one \in Sample(4) }
        \cup { [ZeroSettlementDate4 EXCEPT !.month = one] : one \in Sample(2) }
        \cup { [ZeroSettlementDate4 EXCEPT !.day = one] : one \in Sample(2) }

(***************************************************************************)
(* Mbs Original Trade Information: 64 bytes                                *)
(***************************************************************************)

MbsOriginalTradeInformation ==
    [ quantityIndicator     : Sample(1),
      quantity              : Sample(14),
      price                 : Sample(11),
      remuneration          : Sample(1),
      specialPriceIndicator : Sample(1),
      side                  : Sample(1),
      asOfIndicator         : Sample(1),
      executionDatetime     : ExecutionDatetime4,
      futureUse             : Sample(2),
      saleCondition3        : Sample(1),
      saleCondition4        : Sample(1),
      settlementDate        : SettlementDate4,
      reportingPartyType    : Sample(1),
      contraPartyType       : Sample(1),
      atsIndicator          : Sample(1),
      allocations           : Sample(5) ]

EncodeMbsOriginalTradeInformation(message) ==
    message.quantityIndicator
        \o message.quantity
        \o message.price
        \o message.remuneration
        \o message.specialPriceIndicator
        \o message.side
        \o message.asOfIndicator
        \o EncodeExecutionDatetime4(message.executionDatetime)
        \o message.futureUse
        \o message.saleCondition3
        \o message.saleCondition4
        \o EncodeSettlementDate4(message.settlementDate)
        \o message.reportingPartyType
        \o message.contraPartyType
        \o message.atsIndicator
        \o message.allocations

DecodeMbsOriginalTradeInformation(bytes) ==
    LET quantityIndicator == ReadBytes(bytes, 1) IN IF ~quantityIndicator.ok THEN Fail ELSE
    LET quantity == ReadBytes(quantityIndicator.rest, 14) IN IF ~quantity.ok THEN Fail ELSE
    LET price == ReadBytes(quantity.rest, 11) IN IF ~price.ok THEN Fail ELSE
    LET remuneration == ReadBytes(price.rest, 1) IN IF ~remuneration.ok THEN Fail ELSE
    LET specialPriceIndicator == ReadBytes(remuneration.rest, 1) IN IF ~specialPriceIndicator.ok THEN Fail ELSE
    LET side == ReadBytes(specialPriceIndicator.rest, 1) IN IF ~side.ok THEN Fail ELSE
    LET asOfIndicator == ReadBytes(side.rest, 1) IN IF ~asOfIndicator.ok THEN Fail ELSE
    LET executionDatetime == DecodeExecutionDatetime4(asOfIndicator.rest) IN IF ~executionDatetime.ok THEN Fail ELSE
    LET futureUse == ReadBytes(executionDatetime.rest, 2) IN IF ~futureUse.ok THEN Fail ELSE
    LET saleCondition3 == ReadBytes(futureUse.rest, 1) IN IF ~saleCondition3.ok THEN Fail ELSE
    LET saleCondition4 == ReadBytes(saleCondition3.rest, 1) IN IF ~saleCondition4.ok THEN Fail ELSE
    LET settlementDate == DecodeSettlementDate4(saleCondition4.rest) IN IF ~settlementDate.ok THEN Fail ELSE
    LET reportingPartyType == ReadBytes(settlementDate.rest, 1) IN IF ~reportingPartyType.ok THEN Fail ELSE
    LET contraPartyType == ReadBytes(reportingPartyType.rest, 1) IN IF ~contraPartyType.ok THEN Fail ELSE
    LET atsIndicator == ReadBytes(contraPartyType.rest, 1) IN IF ~atsIndicator.ok THEN Fail ELSE
    LET allocations == ReadBytes(atsIndicator.rest, 5) IN IF ~allocations.ok THEN Fail ELSE
    Ok([ quantityIndicator     |-> quantityIndicator.value,
         quantity              |-> quantity.value,
         price                 |-> price.value,
         remuneration          |-> remuneration.value,
         specialPriceIndicator |-> specialPriceIndicator.value,
         side                  |-> side.value,
         asOfIndicator         |-> asOfIndicator.value,
         executionDatetime     |-> executionDatetime.value,
         futureUse             |-> futureUse.value,
         saleCondition3        |-> saleCondition3.value,
         saleCondition4        |-> saleCondition4.value,
         settlementDate        |-> settlementDate.value,
         reportingPartyType    |-> reportingPartyType.value,
         contraPartyType       |-> contraPartyType.value,
         atsIndicator          |-> atsIndicator.value,
         allocations           |-> allocations.value ], allocations.rest)

ZeroMbsOriginalTradeInformation ==
    [ quantityIndicator     |-> [i \in 1 .. 1 |-> 0],
      quantity              |-> [i \in 1 .. 14 |-> 0],
      price                 |-> [i \in 1 .. 11 |-> 0],
      remuneration          |-> [i \in 1 .. 1 |-> 0],
      specialPriceIndicator |-> [i \in 1 .. 1 |-> 0],
      side                  |-> [i \in 1 .. 1 |-> 0],
      asOfIndicator         |-> [i \in 1 .. 1 |-> 0],
      executionDatetime     |-> ZeroExecutionDatetime4,
      futureUse             |-> [i \in 1 .. 2 |-> 0],
      saleCondition3        |-> [i \in 1 .. 1 |-> 0],
      saleCondition4        |-> [i \in 1 .. 1 |-> 0],
      settlementDate        |-> ZeroSettlementDate4,
      reportingPartyType    |-> [i \in 1 .. 1 |-> 0],
      contraPartyType       |-> [i \in 1 .. 1 |-> 0],
      atsIndicator          |-> [i \in 1 .. 1 |-> 0],
      allocations           |-> [i \in 1 .. 5 |-> 0] ]

(* Mbs Original Trade Information at zero, then each field in turn at the values it is checked at *)
CheckedMbsOriginalTradeInformation ==
    { ZeroMbsOriginalTradeInformation }
        \cup { [ZeroMbsOriginalTradeInformation EXCEPT !.quantityIndicator = one] : one \in Sample(1) }
        \cup { [ZeroMbsOriginalTradeInformation EXCEPT !.quantity = one] : one \in Sample(14) }
        \cup { [ZeroMbsOriginalTradeInformation EXCEPT !.price = one] : one \in Sample(11) }
        \cup { [ZeroMbsOriginalTradeInformation EXCEPT !.remuneration = one] : one \in Sample(1) }
        \cup { [ZeroMbsOriginalTradeInformation EXCEPT !.specialPriceIndicator = one] : one \in Sample(1) }
        \cup { [ZeroMbsOriginalTradeInformation EXCEPT !.side = one] : one \in Sample(1) }
        \cup { [ZeroMbsOriginalTradeInformation EXCEPT !.asOfIndicator = one] : one \in Sample(1) }
        \cup { [ZeroMbsOriginalTradeInformation EXCEPT !.executionDatetime = one] : one \in CheckedExecutionDatetime4 }
        \cup { [ZeroMbsOriginalTradeInformation EXCEPT !.futureUse = one] : one \in Sample(2) }
        \cup { [ZeroMbsOriginalTradeInformation EXCEPT !.saleCondition3 = one] : one \in Sample(1) }
        \cup { [ZeroMbsOriginalTradeInformation EXCEPT !.saleCondition4 = one] : one \in Sample(1) }
        \cup { [ZeroMbsOriginalTradeInformation EXCEPT !.settlementDate = one] : one \in CheckedSettlementDate4 }
        \cup { [ZeroMbsOriginalTradeInformation EXCEPT !.reportingPartyType = one] : one \in Sample(1) }
        \cup { [ZeroMbsOriginalTradeInformation EXCEPT !.contraPartyType = one] : one \in Sample(1) }
        \cup { [ZeroMbsOriginalTradeInformation EXCEPT !.atsIndicator = one] : one \in Sample(1) }
        \cup { [ZeroMbsOriginalTradeInformation EXCEPT !.allocations = one] : one \in Sample(5) }

(***************************************************************************)
(* Trade Summary Information: 34 bytes                                     *)
(***************************************************************************)

TradeSummaryInformation2 ==
    [ highPrice       : Sample(11),
      lowPrice        : Sample(11),
      lastSalePrice   : Sample(11),
      changeIndicator : Sample(1) ]

EncodeTradeSummaryInformation2(message) ==
    message.highPrice
        \o message.lowPrice
        \o message.lastSalePrice
        \o message.changeIndicator

DecodeTradeSummaryInformation2(bytes) ==
    LET highPrice == ReadBytes(bytes, 11) IN IF ~highPrice.ok THEN Fail ELSE
    LET lowPrice == ReadBytes(highPrice.rest, 11) IN IF ~lowPrice.ok THEN Fail ELSE
    LET lastSalePrice == ReadBytes(lowPrice.rest, 11) IN IF ~lastSalePrice.ok THEN Fail ELSE
    LET changeIndicator == ReadBytes(lastSalePrice.rest, 1) IN IF ~changeIndicator.ok THEN Fail ELSE
    Ok([ highPrice       |-> highPrice.value,
         lowPrice        |-> lowPrice.value,
         lastSalePrice   |-> lastSalePrice.value,
         changeIndicator |-> changeIndicator.value ], changeIndicator.rest)

ZeroTradeSummaryInformation2 ==
    [ highPrice       |-> [i \in 1 .. 11 |-> 0],
      lowPrice        |-> [i \in 1 .. 11 |-> 0],
      lastSalePrice   |-> [i \in 1 .. 11 |-> 0],
      changeIndicator |-> [i \in 1 .. 1 |-> 0] ]

(* Trade Summary Information at zero, then each field in turn at the values it is checked at *)
CheckedTradeSummaryInformation2 ==
    { ZeroTradeSummaryInformation2 }
        \cup { [ZeroTradeSummaryInformation2 EXCEPT !.highPrice = one] : one \in Sample(11) }
        \cup { [ZeroTradeSummaryInformation2 EXCEPT !.lowPrice = one] : one \in Sample(11) }
        \cup { [ZeroTradeSummaryInformation2 EXCEPT !.lastSalePrice = one] : one \in Sample(11) }
        \cup { [ZeroTradeSummaryInformation2 EXCEPT !.changeIndicator = one] : one \in Sample(1) }

(***************************************************************************)
(* Mbs Trade Cancel Message: 166 bytes                                     *)
(***************************************************************************)

MbsTradeCancelMessage ==
    [ messageHeader               : MessageHeader4,
      mbsLabel                    : MbsLabel2,
      originalDisseminationDate   : OriginalDisseminationDate4,
      originalTradeIdentifier     : Sample(7),
      reportFunction              : Sample(1),
      mbsOriginalTradeInformation : MbsOriginalTradeInformation,
      tradeSummaryInformation     : TradeSummaryInformation2 ]

EncodeMbsTradeCancelMessage(message) ==
    EncodeMessageHeader4(message.messageHeader)
        \o EncodeMbsLabel2(message.mbsLabel)
        \o EncodeOriginalDisseminationDate4(message.originalDisseminationDate)
        \o message.originalTradeIdentifier
        \o message.reportFunction
        \o EncodeMbsOriginalTradeInformation(message.mbsOriginalTradeInformation)
        \o EncodeTradeSummaryInformation2(message.tradeSummaryInformation)

DecodeMbsTradeCancelMessage(bytes) ==
    LET messageHeader == DecodeMessageHeader4(bytes) IN IF ~messageHeader.ok THEN Fail ELSE
    LET mbsLabel == DecodeMbsLabel2(messageHeader.rest) IN IF ~mbsLabel.ok THEN Fail ELSE
    LET originalDisseminationDate == DecodeOriginalDisseminationDate4(mbsLabel.rest) IN IF ~originalDisseminationDate.ok THEN Fail ELSE
    LET originalTradeIdentifier == ReadBytes(originalDisseminationDate.rest, 7) IN IF ~originalTradeIdentifier.ok THEN Fail ELSE
    LET reportFunction == ReadBytes(originalTradeIdentifier.rest, 1) IN IF ~reportFunction.ok THEN Fail ELSE
    LET mbsOriginalTradeInformation == DecodeMbsOriginalTradeInformation(reportFunction.rest) IN IF ~mbsOriginalTradeInformation.ok THEN Fail ELSE
    LET tradeSummaryInformation == DecodeTradeSummaryInformation2(mbsOriginalTradeInformation.rest) IN IF ~tradeSummaryInformation.ok THEN Fail ELSE
    Ok([ messageHeader               |-> messageHeader.value,
         mbsLabel                    |-> mbsLabel.value,
         originalDisseminationDate   |-> originalDisseminationDate.value,
         originalTradeIdentifier     |-> originalTradeIdentifier.value,
         reportFunction              |-> reportFunction.value,
         mbsOriginalTradeInformation |-> mbsOriginalTradeInformation.value,
         tradeSummaryInformation     |-> tradeSummaryInformation.value ], tradeSummaryInformation.rest)

ZeroMbsTradeCancelMessage ==
    [ messageHeader               |-> ZeroMessageHeader4,
      mbsLabel                    |-> ZeroMbsLabel2,
      originalDisseminationDate   |-> ZeroOriginalDisseminationDate4,
      originalTradeIdentifier     |-> [i \in 1 .. 7 |-> 0],
      reportFunction              |-> [i \in 1 .. 1 |-> 0],
      mbsOriginalTradeInformation |-> ZeroMbsOriginalTradeInformation,
      tradeSummaryInformation     |-> ZeroTradeSummaryInformation2 ]

(* Mbs Trade Cancel Message at zero, then each field in turn at the values it is checked at *)
CheckedMbsTradeCancelMessage ==
    { ZeroMbsTradeCancelMessage }
        \cup { [ZeroMbsTradeCancelMessage EXCEPT !.messageHeader = one] : one \in CheckedMessageHeader4 }
        \cup { [ZeroMbsTradeCancelMessage EXCEPT !.mbsLabel = one] : one \in CheckedMbsLabel2 }
        \cup { [ZeroMbsTradeCancelMessage EXCEPT !.originalDisseminationDate = one] : one \in CheckedOriginalDisseminationDate4 }
        \cup { [ZeroMbsTradeCancelMessage EXCEPT !.originalTradeIdentifier = one] : one \in Sample(7) }
        \cup { [ZeroMbsTradeCancelMessage EXCEPT !.reportFunction = one] : one \in Sample(1) }
        \cup { [ZeroMbsTradeCancelMessage EXCEPT !.mbsOriginalTradeInformation = one] : one \in CheckedMbsOriginalTradeInformation }
        \cup { [ZeroMbsTradeCancelMessage EXCEPT !.tradeSummaryInformation = one] : one \in CheckedTradeSummaryInformation2 }

(***************************************************************************)
(* Datetime: 14 bytes                                                      *)
(***************************************************************************)

Datetime5 ==
    [ year   : Sample(4),
      month  : Sample(2),
      day    : Sample(2),
      hour   : Sample(2),
      minute : Sample(2),
      second : Sample(2) ]

EncodeDatetime5(message) ==
    message.year
        \o message.month
        \o message.day
        \o message.hour
        \o message.minute
        \o message.second

DecodeDatetime5(bytes) ==
    LET year == ReadBytes(bytes, 4) IN IF ~year.ok THEN Fail ELSE
    LET month == ReadBytes(year.rest, 2) IN IF ~month.ok THEN Fail ELSE
    LET day == ReadBytes(month.rest, 2) IN IF ~day.ok THEN Fail ELSE
    LET hour == ReadBytes(day.rest, 2) IN IF ~hour.ok THEN Fail ELSE
    LET minute == ReadBytes(hour.rest, 2) IN IF ~minute.ok THEN Fail ELSE
    LET second == ReadBytes(minute.rest, 2) IN IF ~second.ok THEN Fail ELSE
    Ok([ year   |-> year.value,
         month  |-> month.value,
         day    |-> day.value,
         hour   |-> hour.value,
         minute |-> minute.value,
         second |-> second.value ], second.rest)

ZeroDatetime5 ==
    [ year   |-> [i \in 1 .. 4 |-> 0],
      month  |-> [i \in 1 .. 2 |-> 0],
      day    |-> [i \in 1 .. 2 |-> 0],
      hour   |-> [i \in 1 .. 2 |-> 0],
      minute |-> [i \in 1 .. 2 |-> 0],
      second |-> [i \in 1 .. 2 |-> 0] ]

(* Datetime at zero, then each field in turn at the values it is checked at *)
CheckedDatetime5 ==
    { ZeroDatetime5 }
        \cup { [ZeroDatetime5 EXCEPT !.year = one] : one \in Sample(4) }
        \cup { [ZeroDatetime5 EXCEPT !.month = one] : one \in Sample(2) }
        \cup { [ZeroDatetime5 EXCEPT !.day = one] : one \in Sample(2) }
        \cup { [ZeroDatetime5 EXCEPT !.hour = one] : one \in Sample(2) }
        \cup { [ZeroDatetime5 EXCEPT !.minute = one] : one \in Sample(2) }
        \cup { [ZeroDatetime5 EXCEPT !.second = one] : one \in Sample(2) }

(***************************************************************************)
(* Message Header: 22 bytes                                                *)
(***************************************************************************)

MessageHeader5 ==
    [ tradeIdentifier          : Sample(7),
      marketCenterOriginatorId : Sample(1),
      datetime                 : Datetime5 ]

EncodeMessageHeader5(message) ==
    message.tradeIdentifier
        \o message.marketCenterOriginatorId
        \o EncodeDatetime5(message.datetime)

DecodeMessageHeader5(bytes) ==
    LET tradeIdentifier == ReadBytes(bytes, 7) IN IF ~tradeIdentifier.ok THEN Fail ELSE
    LET marketCenterOriginatorId == ReadBytes(tradeIdentifier.rest, 1) IN IF ~marketCenterOriginatorId.ok THEN Fail ELSE
    LET datetime == DecodeDatetime5(marketCenterOriginatorId.rest) IN IF ~datetime.ok THEN Fail ELSE
    Ok([ tradeIdentifier          |-> tradeIdentifier.value,
         marketCenterOriginatorId |-> marketCenterOriginatorId.value,
         datetime                 |-> datetime.value ], datetime.rest)

ZeroMessageHeader5 ==
    [ tradeIdentifier          |-> [i \in 1 .. 7 |-> 0],
      marketCenterOriginatorId |-> [i \in 1 .. 1 |-> 0],
      datetime                 |-> ZeroDatetime5 ]

(* Message Header at zero, then each field in turn at the values it is checked at *)
CheckedMessageHeader5 ==
    { ZeroMessageHeader5 }
        \cup { [ZeroMessageHeader5 EXCEPT !.tradeIdentifier = one] : one \in Sample(7) }
        \cup { [ZeroMessageHeader5 EXCEPT !.marketCenterOriginatorId = one] : one \in Sample(1) }
        \cup { [ZeroMessageHeader5 EXCEPT !.datetime = one] : one \in CheckedDatetime5 }

(***************************************************************************)
(* Label: 40 bytes                                                         *)
(***************************************************************************)

Label3 ==
    [ symbol         : Sample(14),
      cusip          : Sample(9),
      bsym           : Sample(12),
      subProductType : Sample(5) ]

EncodeLabel3(message) ==
    message.symbol
        \o message.cusip
        \o message.bsym
        \o message.subProductType

DecodeLabel3(bytes) ==
    LET symbol == ReadBytes(bytes, 14) IN IF ~symbol.ok THEN Fail ELSE
    LET cusip == ReadBytes(symbol.rest, 9) IN IF ~cusip.ok THEN Fail ELSE
    LET bsym == ReadBytes(cusip.rest, 12) IN IF ~bsym.ok THEN Fail ELSE
    LET subProductType == ReadBytes(bsym.rest, 5) IN IF ~subProductType.ok THEN Fail ELSE
    Ok([ symbol         |-> symbol.value,
         cusip          |-> cusip.value,
         bsym           |-> bsym.value,
         subProductType |-> subProductType.value ], subProductType.rest)

ZeroLabel3 ==
    [ symbol         |-> [i \in 1 .. 14 |-> 0],
      cusip          |-> [i \in 1 .. 9 |-> 0],
      bsym           |-> [i \in 1 .. 12 |-> 0],
      subProductType |-> [i \in 1 .. 5 |-> 0] ]

(* Label at zero, then each field in turn at the values it is checked at *)
CheckedLabel3 ==
    { ZeroLabel3 }
        \cup { [ZeroLabel3 EXCEPT !.symbol = one] : one \in Sample(14) }
        \cup { [ZeroLabel3 EXCEPT !.cusip = one] : one \in Sample(9) }
        \cup { [ZeroLabel3 EXCEPT !.bsym = one] : one \in Sample(12) }
        \cup { [ZeroLabel3 EXCEPT !.subProductType = one] : one \in Sample(5) }

(***************************************************************************)
(* Original Dissemination Date: 8 bytes                                    *)
(***************************************************************************)

OriginalDisseminationDate5 ==
    [ year  : Sample(4),
      month : Sample(2),
      day   : Sample(2) ]

EncodeOriginalDisseminationDate5(message) ==
    message.year
        \o message.month
        \o message.day

DecodeOriginalDisseminationDate5(bytes) ==
    LET year == ReadBytes(bytes, 4) IN IF ~year.ok THEN Fail ELSE
    LET month == ReadBytes(year.rest, 2) IN IF ~month.ok THEN Fail ELSE
    LET day == ReadBytes(month.rest, 2) IN IF ~day.ok THEN Fail ELSE
    Ok([ year  |-> year.value,
         month |-> month.value,
         day   |-> day.value ], day.rest)

ZeroOriginalDisseminationDate5 ==
    [ year  |-> [i \in 1 .. 4 |-> 0],
      month |-> [i \in 1 .. 2 |-> 0],
      day   |-> [i \in 1 .. 2 |-> 0] ]

(* Original Dissemination Date at zero, then each field in turn at the values it is checked at *)
CheckedOriginalDisseminationDate5 ==
    { ZeroOriginalDisseminationDate5 }
        \cup { [ZeroOriginalDisseminationDate5 EXCEPT !.year = one] : one \in Sample(4) }
        \cup { [ZeroOriginalDisseminationDate5 EXCEPT !.month = one] : one \in Sample(2) }
        \cup { [ZeroOriginalDisseminationDate5 EXCEPT !.day = one] : one \in Sample(2) }

(***************************************************************************)
(* Execution Datetime: 14 bytes                                            *)
(***************************************************************************)

ExecutionDatetime5 ==
    [ year   : Sample(4),
      month  : Sample(2),
      day    : Sample(2),
      hour   : Sample(2),
      minute : Sample(2),
      second : Sample(2) ]

EncodeExecutionDatetime5(message) ==
    message.year
        \o message.month
        \o message.day
        \o message.hour
        \o message.minute
        \o message.second

DecodeExecutionDatetime5(bytes) ==
    LET year == ReadBytes(bytes, 4) IN IF ~year.ok THEN Fail ELSE
    LET month == ReadBytes(year.rest, 2) IN IF ~month.ok THEN Fail ELSE
    LET day == ReadBytes(month.rest, 2) IN IF ~day.ok THEN Fail ELSE
    LET hour == ReadBytes(day.rest, 2) IN IF ~hour.ok THEN Fail ELSE
    LET minute == ReadBytes(hour.rest, 2) IN IF ~minute.ok THEN Fail ELSE
    LET second == ReadBytes(minute.rest, 2) IN IF ~second.ok THEN Fail ELSE
    Ok([ year   |-> year.value,
         month  |-> month.value,
         day    |-> day.value,
         hour   |-> hour.value,
         minute |-> minute.value,
         second |-> second.value ], second.rest)

ZeroExecutionDatetime5 ==
    [ year   |-> [i \in 1 .. 4 |-> 0],
      month  |-> [i \in 1 .. 2 |-> 0],
      day    |-> [i \in 1 .. 2 |-> 0],
      hour   |-> [i \in 1 .. 2 |-> 0],
      minute |-> [i \in 1 .. 2 |-> 0],
      second |-> [i \in 1 .. 2 |-> 0] ]

(* Execution Datetime at zero, then each field in turn at the values it is checked at *)
CheckedExecutionDatetime5 ==
    { ZeroExecutionDatetime5 }
        \cup { [ZeroExecutionDatetime5 EXCEPT !.year = one] : one \in Sample(4) }
        \cup { [ZeroExecutionDatetime5 EXCEPT !.month = one] : one \in Sample(2) }
        \cup { [ZeroExecutionDatetime5 EXCEPT !.day = one] : one \in Sample(2) }
        \cup { [ZeroExecutionDatetime5 EXCEPT !.hour = one] : one \in Sample(2) }
        \cup { [ZeroExecutionDatetime5 EXCEPT !.minute = one] : one \in Sample(2) }
        \cup { [ZeroExecutionDatetime5 EXCEPT !.second = one] : one \in Sample(2) }

(***************************************************************************)
(* Settlement Date: 8 bytes                                                *)
(***************************************************************************)

SettlementDate5 ==
    [ year  : Sample(4),
      month : Sample(2),
      day   : Sample(2) ]

EncodeSettlementDate5(message) ==
    message.year
        \o message.month
        \o message.day

DecodeSettlementDate5(bytes) ==
    LET year == ReadBytes(bytes, 4) IN IF ~year.ok THEN Fail ELSE
    LET month == ReadBytes(year.rest, 2) IN IF ~month.ok THEN Fail ELSE
    LET day == ReadBytes(month.rest, 2) IN IF ~day.ok THEN Fail ELSE
    Ok([ year  |-> year.value,
         month |-> month.value,
         day   |-> day.value ], day.rest)

ZeroSettlementDate5 ==
    [ year  |-> [i \in 1 .. 4 |-> 0],
      month |-> [i \in 1 .. 2 |-> 0],
      day   |-> [i \in 1 .. 2 |-> 0] ]

(* Settlement Date at zero, then each field in turn at the values it is checked at *)
CheckedSettlementDate5 ==
    { ZeroSettlementDate5 }
        \cup { [ZeroSettlementDate5 EXCEPT !.year = one] : one \in Sample(4) }
        \cup { [ZeroSettlementDate5 EXCEPT !.month = one] : one \in Sample(2) }
        \cup { [ZeroSettlementDate5 EXCEPT !.day = one] : one \in Sample(2) }

(***************************************************************************)
(* Original Trade Information: 76 bytes                                    *)
(***************************************************************************)

OriginalTradeInformation2 ==
    [ quantityIndicator     : Sample(1),
      quantity              : Sample(14),
      price                 : Sample(11),
      remuneration          : Sample(1),
      specialPriceIndicator : Sample(1),
      side                  : Sample(1),
      asOfIndicator         : Sample(1),
      executionDatetime     : ExecutionDatetime5,
      futureUse             : Sample(2),
      saleCondition3        : Sample(1),
      saleCondition4        : Sample(1),
      settlementDate        : SettlementDate5,
      factor                : Sample(12),
      reportingPartyType    : Sample(1),
      contraPartyType       : Sample(1),
      atsIndicator          : Sample(1),
      allocations           : Sample(5) ]

EncodeOriginalTradeInformation2(message) ==
    message.quantityIndicator
        \o message.quantity
        \o message.price
        \o message.remuneration
        \o message.specialPriceIndicator
        \o message.side
        \o message.asOfIndicator
        \o EncodeExecutionDatetime5(message.executionDatetime)
        \o message.futureUse
        \o message.saleCondition3
        \o message.saleCondition4
        \o EncodeSettlementDate5(message.settlementDate)
        \o message.factor
        \o message.reportingPartyType
        \o message.contraPartyType
        \o message.atsIndicator
        \o message.allocations

DecodeOriginalTradeInformation2(bytes) ==
    LET quantityIndicator == ReadBytes(bytes, 1) IN IF ~quantityIndicator.ok THEN Fail ELSE
    LET quantity == ReadBytes(quantityIndicator.rest, 14) IN IF ~quantity.ok THEN Fail ELSE
    LET price == ReadBytes(quantity.rest, 11) IN IF ~price.ok THEN Fail ELSE
    LET remuneration == ReadBytes(price.rest, 1) IN IF ~remuneration.ok THEN Fail ELSE
    LET specialPriceIndicator == ReadBytes(remuneration.rest, 1) IN IF ~specialPriceIndicator.ok THEN Fail ELSE
    LET side == ReadBytes(specialPriceIndicator.rest, 1) IN IF ~side.ok THEN Fail ELSE
    LET asOfIndicator == ReadBytes(side.rest, 1) IN IF ~asOfIndicator.ok THEN Fail ELSE
    LET executionDatetime == DecodeExecutionDatetime5(asOfIndicator.rest) IN IF ~executionDatetime.ok THEN Fail ELSE
    LET futureUse == ReadBytes(executionDatetime.rest, 2) IN IF ~futureUse.ok THEN Fail ELSE
    LET saleCondition3 == ReadBytes(futureUse.rest, 1) IN IF ~saleCondition3.ok THEN Fail ELSE
    LET saleCondition4 == ReadBytes(saleCondition3.rest, 1) IN IF ~saleCondition4.ok THEN Fail ELSE
    LET settlementDate == DecodeSettlementDate5(saleCondition4.rest) IN IF ~settlementDate.ok THEN Fail ELSE
    LET factor == ReadBytes(settlementDate.rest, 12) IN IF ~factor.ok THEN Fail ELSE
    LET reportingPartyType == ReadBytes(factor.rest, 1) IN IF ~reportingPartyType.ok THEN Fail ELSE
    LET contraPartyType == ReadBytes(reportingPartyType.rest, 1) IN IF ~contraPartyType.ok THEN Fail ELSE
    LET atsIndicator == ReadBytes(contraPartyType.rest, 1) IN IF ~atsIndicator.ok THEN Fail ELSE
    LET allocations == ReadBytes(atsIndicator.rest, 5) IN IF ~allocations.ok THEN Fail ELSE
    Ok([ quantityIndicator     |-> quantityIndicator.value,
         quantity              |-> quantity.value,
         price                 |-> price.value,
         remuneration          |-> remuneration.value,
         specialPriceIndicator |-> specialPriceIndicator.value,
         side                  |-> side.value,
         asOfIndicator         |-> asOfIndicator.value,
         executionDatetime     |-> executionDatetime.value,
         futureUse             |-> futureUse.value,
         saleCondition3        |-> saleCondition3.value,
         saleCondition4        |-> saleCondition4.value,
         settlementDate        |-> settlementDate.value,
         factor                |-> factor.value,
         reportingPartyType    |-> reportingPartyType.value,
         contraPartyType       |-> contraPartyType.value,
         atsIndicator          |-> atsIndicator.value,
         allocations           |-> allocations.value ], allocations.rest)

ZeroOriginalTradeInformation2 ==
    [ quantityIndicator     |-> [i \in 1 .. 1 |-> 0],
      quantity              |-> [i \in 1 .. 14 |-> 0],
      price                 |-> [i \in 1 .. 11 |-> 0],
      remuneration          |-> [i \in 1 .. 1 |-> 0],
      specialPriceIndicator |-> [i \in 1 .. 1 |-> 0],
      side                  |-> [i \in 1 .. 1 |-> 0],
      asOfIndicator         |-> [i \in 1 .. 1 |-> 0],
      executionDatetime     |-> ZeroExecutionDatetime5,
      futureUse             |-> [i \in 1 .. 2 |-> 0],
      saleCondition3        |-> [i \in 1 .. 1 |-> 0],
      saleCondition4        |-> [i \in 1 .. 1 |-> 0],
      settlementDate        |-> ZeroSettlementDate5,
      factor                |-> [i \in 1 .. 12 |-> 0],
      reportingPartyType    |-> [i \in 1 .. 1 |-> 0],
      contraPartyType       |-> [i \in 1 .. 1 |-> 0],
      atsIndicator          |-> [i \in 1 .. 1 |-> 0],
      allocations           |-> [i \in 1 .. 5 |-> 0] ]

(* Original Trade Information at zero, then each field in turn at the values it is checked at *)
CheckedOriginalTradeInformation2 ==
    { ZeroOriginalTradeInformation2 }
        \cup { [ZeroOriginalTradeInformation2 EXCEPT !.quantityIndicator = one] : one \in Sample(1) }
        \cup { [ZeroOriginalTradeInformation2 EXCEPT !.quantity = one] : one \in Sample(14) }
        \cup { [ZeroOriginalTradeInformation2 EXCEPT !.price = one] : one \in Sample(11) }
        \cup { [ZeroOriginalTradeInformation2 EXCEPT !.remuneration = one] : one \in Sample(1) }
        \cup { [ZeroOriginalTradeInformation2 EXCEPT !.specialPriceIndicator = one] : one \in Sample(1) }
        \cup { [ZeroOriginalTradeInformation2 EXCEPT !.side = one] : one \in Sample(1) }
        \cup { [ZeroOriginalTradeInformation2 EXCEPT !.asOfIndicator = one] : one \in Sample(1) }
        \cup { [ZeroOriginalTradeInformation2 EXCEPT !.executionDatetime = one] : one \in CheckedExecutionDatetime5 }
        \cup { [ZeroOriginalTradeInformation2 EXCEPT !.futureUse = one] : one \in Sample(2) }
        \cup { [ZeroOriginalTradeInformation2 EXCEPT !.saleCondition3 = one] : one \in Sample(1) }
        \cup { [ZeroOriginalTradeInformation2 EXCEPT !.saleCondition4 = one] : one \in Sample(1) }
        \cup { [ZeroOriginalTradeInformation2 EXCEPT !.settlementDate = one] : one \in CheckedSettlementDate5 }
        \cup { [ZeroOriginalTradeInformation2 EXCEPT !.factor = one] : one \in Sample(12) }
        \cup { [ZeroOriginalTradeInformation2 EXCEPT !.reportingPartyType = one] : one \in Sample(1) }
        \cup { [ZeroOriginalTradeInformation2 EXCEPT !.contraPartyType = one] : one \in Sample(1) }
        \cup { [ZeroOriginalTradeInformation2 EXCEPT !.atsIndicator = one] : one \in Sample(1) }
        \cup { [ZeroOriginalTradeInformation2 EXCEPT !.allocations = one] : one \in Sample(5) }

(***************************************************************************)
(* Execution Datetime: 14 bytes                                            *)
(***************************************************************************)

ExecutionDatetime6 ==
    [ year   : Sample(4),
      month  : Sample(2),
      day    : Sample(2),
      hour   : Sample(2),
      minute : Sample(2),
      second : Sample(2) ]

EncodeExecutionDatetime6(message) ==
    message.year
        \o message.month
        \o message.day
        \o message.hour
        \o message.minute
        \o message.second

DecodeExecutionDatetime6(bytes) ==
    LET year == ReadBytes(bytes, 4) IN IF ~year.ok THEN Fail ELSE
    LET month == ReadBytes(year.rest, 2) IN IF ~month.ok THEN Fail ELSE
    LET day == ReadBytes(month.rest, 2) IN IF ~day.ok THEN Fail ELSE
    LET hour == ReadBytes(day.rest, 2) IN IF ~hour.ok THEN Fail ELSE
    LET minute == ReadBytes(hour.rest, 2) IN IF ~minute.ok THEN Fail ELSE
    LET second == ReadBytes(minute.rest, 2) IN IF ~second.ok THEN Fail ELSE
    Ok([ year   |-> year.value,
         month  |-> month.value,
         day    |-> day.value,
         hour   |-> hour.value,
         minute |-> minute.value,
         second |-> second.value ], second.rest)

ZeroExecutionDatetime6 ==
    [ year   |-> [i \in 1 .. 4 |-> 0],
      month  |-> [i \in 1 .. 2 |-> 0],
      day    |-> [i \in 1 .. 2 |-> 0],
      hour   |-> [i \in 1 .. 2 |-> 0],
      minute |-> [i \in 1 .. 2 |-> 0],
      second |-> [i \in 1 .. 2 |-> 0] ]

(* Execution Datetime at zero, then each field in turn at the values it is checked at *)
CheckedExecutionDatetime6 ==
    { ZeroExecutionDatetime6 }
        \cup { [ZeroExecutionDatetime6 EXCEPT !.year = one] : one \in Sample(4) }
        \cup { [ZeroExecutionDatetime6 EXCEPT !.month = one] : one \in Sample(2) }
        \cup { [ZeroExecutionDatetime6 EXCEPT !.day = one] : one \in Sample(2) }
        \cup { [ZeroExecutionDatetime6 EXCEPT !.hour = one] : one \in Sample(2) }
        \cup { [ZeroExecutionDatetime6 EXCEPT !.minute = one] : one \in Sample(2) }
        \cup { [ZeroExecutionDatetime6 EXCEPT !.second = one] : one \in Sample(2) }

(***************************************************************************)
(* Settlement Date: 8 bytes                                                *)
(***************************************************************************)

SettlementDate6 ==
    [ year  : Sample(4),
      month : Sample(2),
      day   : Sample(2) ]

EncodeSettlementDate6(message) ==
    message.year
        \o message.month
        \o message.day

DecodeSettlementDate6(bytes) ==
    LET year == ReadBytes(bytes, 4) IN IF ~year.ok THEN Fail ELSE
    LET month == ReadBytes(year.rest, 2) IN IF ~month.ok THEN Fail ELSE
    LET day == ReadBytes(month.rest, 2) IN IF ~day.ok THEN Fail ELSE
    Ok([ year  |-> year.value,
         month |-> month.value,
         day   |-> day.value ], day.rest)

ZeroSettlementDate6 ==
    [ year  |-> [i \in 1 .. 4 |-> 0],
      month |-> [i \in 1 .. 2 |-> 0],
      day   |-> [i \in 1 .. 2 |-> 0] ]

(* Settlement Date at zero, then each field in turn at the values it is checked at *)
CheckedSettlementDate6 ==
    { ZeroSettlementDate6 }
        \cup { [ZeroSettlementDate6 EXCEPT !.year = one] : one \in Sample(4) }
        \cup { [ZeroSettlementDate6 EXCEPT !.month = one] : one \in Sample(2) }
        \cup { [ZeroSettlementDate6 EXCEPT !.day = one] : one \in Sample(2) }

(***************************************************************************)
(* Correction Trade Information: 76 bytes                                  *)
(***************************************************************************)

CorrectionTradeInformation ==
    [ quantityIndicator     : Sample(1),
      quantity              : Sample(14),
      price                 : Sample(11),
      remuneration          : Sample(1),
      specialPriceIndicator : Sample(1),
      side                  : Sample(1),
      asOfIndicator         : Sample(1),
      executionDatetime     : ExecutionDatetime6,
      futureUse             : Sample(2),
      saleCondition3        : Sample(1),
      saleCondition4        : Sample(1),
      settlementDate        : SettlementDate6,
      factor                : Sample(12),
      reportingPartyType    : Sample(1),
      contraPartyType       : Sample(1),
      atsIndicator          : Sample(1),
      allocations           : Sample(5) ]

EncodeCorrectionTradeInformation(message) ==
    message.quantityIndicator
        \o message.quantity
        \o message.price
        \o message.remuneration
        \o message.specialPriceIndicator
        \o message.side
        \o message.asOfIndicator
        \o EncodeExecutionDatetime6(message.executionDatetime)
        \o message.futureUse
        \o message.saleCondition3
        \o message.saleCondition4
        \o EncodeSettlementDate6(message.settlementDate)
        \o message.factor
        \o message.reportingPartyType
        \o message.contraPartyType
        \o message.atsIndicator
        \o message.allocations

DecodeCorrectionTradeInformation(bytes) ==
    LET quantityIndicator == ReadBytes(bytes, 1) IN IF ~quantityIndicator.ok THEN Fail ELSE
    LET quantity == ReadBytes(quantityIndicator.rest, 14) IN IF ~quantity.ok THEN Fail ELSE
    LET price == ReadBytes(quantity.rest, 11) IN IF ~price.ok THEN Fail ELSE
    LET remuneration == ReadBytes(price.rest, 1) IN IF ~remuneration.ok THEN Fail ELSE
    LET specialPriceIndicator == ReadBytes(remuneration.rest, 1) IN IF ~specialPriceIndicator.ok THEN Fail ELSE
    LET side == ReadBytes(specialPriceIndicator.rest, 1) IN IF ~side.ok THEN Fail ELSE
    LET asOfIndicator == ReadBytes(side.rest, 1) IN IF ~asOfIndicator.ok THEN Fail ELSE
    LET executionDatetime == DecodeExecutionDatetime6(asOfIndicator.rest) IN IF ~executionDatetime.ok THEN Fail ELSE
    LET futureUse == ReadBytes(executionDatetime.rest, 2) IN IF ~futureUse.ok THEN Fail ELSE
    LET saleCondition3 == ReadBytes(futureUse.rest, 1) IN IF ~saleCondition3.ok THEN Fail ELSE
    LET saleCondition4 == ReadBytes(saleCondition3.rest, 1) IN IF ~saleCondition4.ok THEN Fail ELSE
    LET settlementDate == DecodeSettlementDate6(saleCondition4.rest) IN IF ~settlementDate.ok THEN Fail ELSE
    LET factor == ReadBytes(settlementDate.rest, 12) IN IF ~factor.ok THEN Fail ELSE
    LET reportingPartyType == ReadBytes(factor.rest, 1) IN IF ~reportingPartyType.ok THEN Fail ELSE
    LET contraPartyType == ReadBytes(reportingPartyType.rest, 1) IN IF ~contraPartyType.ok THEN Fail ELSE
    LET atsIndicator == ReadBytes(contraPartyType.rest, 1) IN IF ~atsIndicator.ok THEN Fail ELSE
    LET allocations == ReadBytes(atsIndicator.rest, 5) IN IF ~allocations.ok THEN Fail ELSE
    Ok([ quantityIndicator     |-> quantityIndicator.value,
         quantity              |-> quantity.value,
         price                 |-> price.value,
         remuneration          |-> remuneration.value,
         specialPriceIndicator |-> specialPriceIndicator.value,
         side                  |-> side.value,
         asOfIndicator         |-> asOfIndicator.value,
         executionDatetime     |-> executionDatetime.value,
         futureUse             |-> futureUse.value,
         saleCondition3        |-> saleCondition3.value,
         saleCondition4        |-> saleCondition4.value,
         settlementDate        |-> settlementDate.value,
         factor                |-> factor.value,
         reportingPartyType    |-> reportingPartyType.value,
         contraPartyType       |-> contraPartyType.value,
         atsIndicator          |-> atsIndicator.value,
         allocations           |-> allocations.value ], allocations.rest)

ZeroCorrectionTradeInformation ==
    [ quantityIndicator     |-> [i \in 1 .. 1 |-> 0],
      quantity              |-> [i \in 1 .. 14 |-> 0],
      price                 |-> [i \in 1 .. 11 |-> 0],
      remuneration          |-> [i \in 1 .. 1 |-> 0],
      specialPriceIndicator |-> [i \in 1 .. 1 |-> 0],
      side                  |-> [i \in 1 .. 1 |-> 0],
      asOfIndicator         |-> [i \in 1 .. 1 |-> 0],
      executionDatetime     |-> ZeroExecutionDatetime6,
      futureUse             |-> [i \in 1 .. 2 |-> 0],
      saleCondition3        |-> [i \in 1 .. 1 |-> 0],
      saleCondition4        |-> [i \in 1 .. 1 |-> 0],
      settlementDate        |-> ZeroSettlementDate6,
      factor                |-> [i \in 1 .. 12 |-> 0],
      reportingPartyType    |-> [i \in 1 .. 1 |-> 0],
      contraPartyType       |-> [i \in 1 .. 1 |-> 0],
      atsIndicator          |-> [i \in 1 .. 1 |-> 0],
      allocations           |-> [i \in 1 .. 5 |-> 0] ]

(* Correction Trade Information at zero, then each field in turn at the values it is checked at *)
CheckedCorrectionTradeInformation ==
    { ZeroCorrectionTradeInformation }
        \cup { [ZeroCorrectionTradeInformation EXCEPT !.quantityIndicator = one] : one \in Sample(1) }
        \cup { [ZeroCorrectionTradeInformation EXCEPT !.quantity = one] : one \in Sample(14) }
        \cup { [ZeroCorrectionTradeInformation EXCEPT !.price = one] : one \in Sample(11) }
        \cup { [ZeroCorrectionTradeInformation EXCEPT !.remuneration = one] : one \in Sample(1) }
        \cup { [ZeroCorrectionTradeInformation EXCEPT !.specialPriceIndicator = one] : one \in Sample(1) }
        \cup { [ZeroCorrectionTradeInformation EXCEPT !.side = one] : one \in Sample(1) }
        \cup { [ZeroCorrectionTradeInformation EXCEPT !.asOfIndicator = one] : one \in Sample(1) }
        \cup { [ZeroCorrectionTradeInformation EXCEPT !.executionDatetime = one] : one \in CheckedExecutionDatetime6 }
        \cup { [ZeroCorrectionTradeInformation EXCEPT !.futureUse = one] : one \in Sample(2) }
        \cup { [ZeroCorrectionTradeInformation EXCEPT !.saleCondition3 = one] : one \in Sample(1) }
        \cup { [ZeroCorrectionTradeInformation EXCEPT !.saleCondition4 = one] : one \in Sample(1) }
        \cup { [ZeroCorrectionTradeInformation EXCEPT !.settlementDate = one] : one \in CheckedSettlementDate6 }
        \cup { [ZeroCorrectionTradeInformation EXCEPT !.factor = one] : one \in Sample(12) }
        \cup { [ZeroCorrectionTradeInformation EXCEPT !.reportingPartyType = one] : one \in Sample(1) }
        \cup { [ZeroCorrectionTradeInformation EXCEPT !.contraPartyType = one] : one \in Sample(1) }
        \cup { [ZeroCorrectionTradeInformation EXCEPT !.atsIndicator = one] : one \in Sample(1) }
        \cup { [ZeroCorrectionTradeInformation EXCEPT !.allocations = one] : one \in Sample(5) }

(***************************************************************************)
(* Trade Summary Information: 34 bytes                                     *)
(***************************************************************************)

TradeSummaryInformation3 ==
    [ highPrice       : Sample(11),
      lowPrice        : Sample(11),
      lastSalePrice   : Sample(11),
      changeIndicator : Sample(1) ]

EncodeTradeSummaryInformation3(message) ==
    message.highPrice
        \o message.lowPrice
        \o message.lastSalePrice
        \o message.changeIndicator

DecodeTradeSummaryInformation3(bytes) ==
    LET highPrice == ReadBytes(bytes, 11) IN IF ~highPrice.ok THEN Fail ELSE
    LET lowPrice == ReadBytes(highPrice.rest, 11) IN IF ~lowPrice.ok THEN Fail ELSE
    LET lastSalePrice == ReadBytes(lowPrice.rest, 11) IN IF ~lastSalePrice.ok THEN Fail ELSE
    LET changeIndicator == ReadBytes(lastSalePrice.rest, 1) IN IF ~changeIndicator.ok THEN Fail ELSE
    Ok([ highPrice       |-> highPrice.value,
         lowPrice        |-> lowPrice.value,
         lastSalePrice   |-> lastSalePrice.value,
         changeIndicator |-> changeIndicator.value ], changeIndicator.rest)

ZeroTradeSummaryInformation3 ==
    [ highPrice       |-> [i \in 1 .. 11 |-> 0],
      lowPrice        |-> [i \in 1 .. 11 |-> 0],
      lastSalePrice   |-> [i \in 1 .. 11 |-> 0],
      changeIndicator |-> [i \in 1 .. 1 |-> 0] ]

(* Trade Summary Information at zero, then each field in turn at the values it is checked at *)
CheckedTradeSummaryInformation3 ==
    { ZeroTradeSummaryInformation3 }
        \cup { [ZeroTradeSummaryInformation3 EXCEPT !.highPrice = one] : one \in Sample(11) }
        \cup { [ZeroTradeSummaryInformation3 EXCEPT !.lowPrice = one] : one \in Sample(11) }
        \cup { [ZeroTradeSummaryInformation3 EXCEPT !.lastSalePrice = one] : one \in Sample(11) }
        \cup { [ZeroTradeSummaryInformation3 EXCEPT !.changeIndicator = one] : one \in Sample(1) }

(***************************************************************************)
(* Trade Correction Message: 264 bytes                                     *)
(***************************************************************************)

TradeCorrectionMessage ==
    [ messageHeader              : MessageHeader5,
      label                      : Label3,
      originalDisseminationDate  : OriginalDisseminationDate5,
      originalTradeIdentifier    : Sample(7),
      reportFunction             : Sample(1),
      originalTradeInformation   : OriginalTradeInformation2,
      correctionTradeInformation : CorrectionTradeInformation,
      tradeSummaryInformation    : TradeSummaryInformation3 ]

EncodeTradeCorrectionMessage(message) ==
    EncodeMessageHeader5(message.messageHeader)
        \o EncodeLabel3(message.label)
        \o EncodeOriginalDisseminationDate5(message.originalDisseminationDate)
        \o message.originalTradeIdentifier
        \o message.reportFunction
        \o EncodeOriginalTradeInformation2(message.originalTradeInformation)
        \o EncodeCorrectionTradeInformation(message.correctionTradeInformation)
        \o EncodeTradeSummaryInformation3(message.tradeSummaryInformation)

DecodeTradeCorrectionMessage(bytes) ==
    LET messageHeader == DecodeMessageHeader5(bytes) IN IF ~messageHeader.ok THEN Fail ELSE
    LET label == DecodeLabel3(messageHeader.rest) IN IF ~label.ok THEN Fail ELSE
    LET originalDisseminationDate == DecodeOriginalDisseminationDate5(label.rest) IN IF ~originalDisseminationDate.ok THEN Fail ELSE
    LET originalTradeIdentifier == ReadBytes(originalDisseminationDate.rest, 7) IN IF ~originalTradeIdentifier.ok THEN Fail ELSE
    LET reportFunction == ReadBytes(originalTradeIdentifier.rest, 1) IN IF ~reportFunction.ok THEN Fail ELSE
    LET originalTradeInformation == DecodeOriginalTradeInformation2(reportFunction.rest) IN IF ~originalTradeInformation.ok THEN Fail ELSE
    LET correctionTradeInformation == DecodeCorrectionTradeInformation(originalTradeInformation.rest) IN IF ~correctionTradeInformation.ok THEN Fail ELSE
    LET tradeSummaryInformation == DecodeTradeSummaryInformation3(correctionTradeInformation.rest) IN IF ~tradeSummaryInformation.ok THEN Fail ELSE
    Ok([ messageHeader              |-> messageHeader.value,
         label                      |-> label.value,
         originalDisseminationDate  |-> originalDisseminationDate.value,
         originalTradeIdentifier    |-> originalTradeIdentifier.value,
         reportFunction             |-> reportFunction.value,
         originalTradeInformation   |-> originalTradeInformation.value,
         correctionTradeInformation |-> correctionTradeInformation.value,
         tradeSummaryInformation    |-> tradeSummaryInformation.value ], tradeSummaryInformation.rest)

ZeroTradeCorrectionMessage ==
    [ messageHeader              |-> ZeroMessageHeader5,
      label                      |-> ZeroLabel3,
      originalDisseminationDate  |-> ZeroOriginalDisseminationDate5,
      originalTradeIdentifier    |-> [i \in 1 .. 7 |-> 0],
      reportFunction             |-> [i \in 1 .. 1 |-> 0],
      originalTradeInformation   |-> ZeroOriginalTradeInformation2,
      correctionTradeInformation |-> ZeroCorrectionTradeInformation,
      tradeSummaryInformation    |-> ZeroTradeSummaryInformation3 ]

(* Trade Correction Message at zero, then each field in turn at the values it is checked at *)
CheckedTradeCorrectionMessage ==
    { ZeroTradeCorrectionMessage }
        \cup { [ZeroTradeCorrectionMessage EXCEPT !.messageHeader = one] : one \in CheckedMessageHeader5 }
        \cup { [ZeroTradeCorrectionMessage EXCEPT !.label = one] : one \in CheckedLabel3 }
        \cup { [ZeroTradeCorrectionMessage EXCEPT !.originalDisseminationDate = one] : one \in CheckedOriginalDisseminationDate5 }
        \cup { [ZeroTradeCorrectionMessage EXCEPT !.originalTradeIdentifier = one] : one \in Sample(7) }
        \cup { [ZeroTradeCorrectionMessage EXCEPT !.reportFunction = one] : one \in Sample(1) }
        \cup { [ZeroTradeCorrectionMessage EXCEPT !.originalTradeInformation = one] : one \in CheckedOriginalTradeInformation2 }
        \cup { [ZeroTradeCorrectionMessage EXCEPT !.correctionTradeInformation = one] : one \in CheckedCorrectionTradeInformation }
        \cup { [ZeroTradeCorrectionMessage EXCEPT !.tradeSummaryInformation = one] : one \in CheckedTradeSummaryInformation3 }

(***************************************************************************)
(* Datetime: 14 bytes                                                      *)
(***************************************************************************)

Datetime6 ==
    [ year   : Sample(4),
      month  : Sample(2),
      day    : Sample(2),
      hour   : Sample(2),
      minute : Sample(2),
      second : Sample(2) ]

EncodeDatetime6(message) ==
    message.year
        \o message.month
        \o message.day
        \o message.hour
        \o message.minute
        \o message.second

DecodeDatetime6(bytes) ==
    LET year == ReadBytes(bytes, 4) IN IF ~year.ok THEN Fail ELSE
    LET month == ReadBytes(year.rest, 2) IN IF ~month.ok THEN Fail ELSE
    LET day == ReadBytes(month.rest, 2) IN IF ~day.ok THEN Fail ELSE
    LET hour == ReadBytes(day.rest, 2) IN IF ~hour.ok THEN Fail ELSE
    LET minute == ReadBytes(hour.rest, 2) IN IF ~minute.ok THEN Fail ELSE
    LET second == ReadBytes(minute.rest, 2) IN IF ~second.ok THEN Fail ELSE
    Ok([ year   |-> year.value,
         month  |-> month.value,
         day    |-> day.value,
         hour   |-> hour.value,
         minute |-> minute.value,
         second |-> second.value ], second.rest)

ZeroDatetime6 ==
    [ year   |-> [i \in 1 .. 4 |-> 0],
      month  |-> [i \in 1 .. 2 |-> 0],
      day    |-> [i \in 1 .. 2 |-> 0],
      hour   |-> [i \in 1 .. 2 |-> 0],
      minute |-> [i \in 1 .. 2 |-> 0],
      second |-> [i \in 1 .. 2 |-> 0] ]

(* Datetime at zero, then each field in turn at the values it is checked at *)
CheckedDatetime6 ==
    { ZeroDatetime6 }
        \cup { [ZeroDatetime6 EXCEPT !.year = one] : one \in Sample(4) }
        \cup { [ZeroDatetime6 EXCEPT !.month = one] : one \in Sample(2) }
        \cup { [ZeroDatetime6 EXCEPT !.day = one] : one \in Sample(2) }
        \cup { [ZeroDatetime6 EXCEPT !.hour = one] : one \in Sample(2) }
        \cup { [ZeroDatetime6 EXCEPT !.minute = one] : one \in Sample(2) }
        \cup { [ZeroDatetime6 EXCEPT !.second = one] : one \in Sample(2) }

(***************************************************************************)
(* Message Header: 22 bytes                                                *)
(***************************************************************************)

MessageHeader6 ==
    [ tradeIdentifier          : Sample(7),
      marketCenterOriginatorId : Sample(1),
      datetime                 : Datetime6 ]

EncodeMessageHeader6(message) ==
    message.tradeIdentifier
        \o message.marketCenterOriginatorId
        \o EncodeDatetime6(message.datetime)

DecodeMessageHeader6(bytes) ==
    LET tradeIdentifier == ReadBytes(bytes, 7) IN IF ~tradeIdentifier.ok THEN Fail ELSE
    LET marketCenterOriginatorId == ReadBytes(tradeIdentifier.rest, 1) IN IF ~marketCenterOriginatorId.ok THEN Fail ELSE
    LET datetime == DecodeDatetime6(marketCenterOriginatorId.rest) IN IF ~datetime.ok THEN Fail ELSE
    Ok([ tradeIdentifier          |-> tradeIdentifier.value,
         marketCenterOriginatorId |-> marketCenterOriginatorId.value,
         datetime                 |-> datetime.value ], datetime.rest)

ZeroMessageHeader6 ==
    [ tradeIdentifier          |-> [i \in 1 .. 7 |-> 0],
      marketCenterOriginatorId |-> [i \in 1 .. 1 |-> 0],
      datetime                 |-> ZeroDatetime6 ]

(* Message Header at zero, then each field in turn at the values it is checked at *)
CheckedMessageHeader6 ==
    { ZeroMessageHeader6 }
        \cup { [ZeroMessageHeader6 EXCEPT !.tradeIdentifier = one] : one \in Sample(7) }
        \cup { [ZeroMessageHeader6 EXCEPT !.marketCenterOriginatorId = one] : one \in Sample(1) }
        \cup { [ZeroMessageHeader6 EXCEPT !.datetime = one] : one \in CheckedDatetime6 }

(***************************************************************************)
(* Mbs Label: 30 bytes                                                     *)
(***************************************************************************)

MbsLabel3 ==
    [ rdid           : Sample(25),
      subProductType : Sample(5) ]

EncodeMbsLabel3(message) ==
    message.rdid
        \o message.subProductType

DecodeMbsLabel3(bytes) ==
    LET rdid == ReadBytes(bytes, 25) IN IF ~rdid.ok THEN Fail ELSE
    LET subProductType == ReadBytes(rdid.rest, 5) IN IF ~subProductType.ok THEN Fail ELSE
    Ok([ rdid           |-> rdid.value,
         subProductType |-> subProductType.value ], subProductType.rest)

ZeroMbsLabel3 ==
    [ rdid           |-> [i \in 1 .. 25 |-> 0],
      subProductType |-> [i \in 1 .. 5 |-> 0] ]

(* Mbs Label at zero, then each field in turn at the values it is checked at *)
CheckedMbsLabel3 ==
    { ZeroMbsLabel3 }
        \cup { [ZeroMbsLabel3 EXCEPT !.rdid = one] : one \in Sample(25) }
        \cup { [ZeroMbsLabel3 EXCEPT !.subProductType = one] : one \in Sample(5) }

(***************************************************************************)
(* Original Dissemination Date: 8 bytes                                    *)
(***************************************************************************)

OriginalDisseminationDate6 ==
    [ year  : Sample(4),
      month : Sample(2),
      day   : Sample(2) ]

EncodeOriginalDisseminationDate6(message) ==
    message.year
        \o message.month
        \o message.day

DecodeOriginalDisseminationDate6(bytes) ==
    LET year == ReadBytes(bytes, 4) IN IF ~year.ok THEN Fail ELSE
    LET month == ReadBytes(year.rest, 2) IN IF ~month.ok THEN Fail ELSE
    LET day == ReadBytes(month.rest, 2) IN IF ~day.ok THEN Fail ELSE
    Ok([ year  |-> year.value,
         month |-> month.value,
         day   |-> day.value ], day.rest)

ZeroOriginalDisseminationDate6 ==
    [ year  |-> [i \in 1 .. 4 |-> 0],
      month |-> [i \in 1 .. 2 |-> 0],
      day   |-> [i \in 1 .. 2 |-> 0] ]

(* Original Dissemination Date at zero, then each field in turn at the values it is checked at *)
CheckedOriginalDisseminationDate6 ==
    { ZeroOriginalDisseminationDate6 }
        \cup { [ZeroOriginalDisseminationDate6 EXCEPT !.year = one] : one \in Sample(4) }
        \cup { [ZeroOriginalDisseminationDate6 EXCEPT !.month = one] : one \in Sample(2) }
        \cup { [ZeroOriginalDisseminationDate6 EXCEPT !.day = one] : one \in Sample(2) }

(***************************************************************************)
(* Execution Datetime: 14 bytes                                            *)
(***************************************************************************)

ExecutionDatetime7 ==
    [ year   : Sample(4),
      month  : Sample(2),
      day    : Sample(2),
      hour   : Sample(2),
      minute : Sample(2),
      second : Sample(2) ]

EncodeExecutionDatetime7(message) ==
    message.year
        \o message.month
        \o message.day
        \o message.hour
        \o message.minute
        \o message.second

DecodeExecutionDatetime7(bytes) ==
    LET year == ReadBytes(bytes, 4) IN IF ~year.ok THEN Fail ELSE
    LET month == ReadBytes(year.rest, 2) IN IF ~month.ok THEN Fail ELSE
    LET day == ReadBytes(month.rest, 2) IN IF ~day.ok THEN Fail ELSE
    LET hour == ReadBytes(day.rest, 2) IN IF ~hour.ok THEN Fail ELSE
    LET minute == ReadBytes(hour.rest, 2) IN IF ~minute.ok THEN Fail ELSE
    LET second == ReadBytes(minute.rest, 2) IN IF ~second.ok THEN Fail ELSE
    Ok([ year   |-> year.value,
         month  |-> month.value,
         day    |-> day.value,
         hour   |-> hour.value,
         minute |-> minute.value,
         second |-> second.value ], second.rest)

ZeroExecutionDatetime7 ==
    [ year   |-> [i \in 1 .. 4 |-> 0],
      month  |-> [i \in 1 .. 2 |-> 0],
      day    |-> [i \in 1 .. 2 |-> 0],
      hour   |-> [i \in 1 .. 2 |-> 0],
      minute |-> [i \in 1 .. 2 |-> 0],
      second |-> [i \in 1 .. 2 |-> 0] ]

(* Execution Datetime at zero, then each field in turn at the values it is checked at *)
CheckedExecutionDatetime7 ==
    { ZeroExecutionDatetime7 }
        \cup { [ZeroExecutionDatetime7 EXCEPT !.year = one] : one \in Sample(4) }
        \cup { [ZeroExecutionDatetime7 EXCEPT !.month = one] : one \in Sample(2) }
        \cup { [ZeroExecutionDatetime7 EXCEPT !.day = one] : one \in Sample(2) }
        \cup { [ZeroExecutionDatetime7 EXCEPT !.hour = one] : one \in Sample(2) }
        \cup { [ZeroExecutionDatetime7 EXCEPT !.minute = one] : one \in Sample(2) }
        \cup { [ZeroExecutionDatetime7 EXCEPT !.second = one] : one \in Sample(2) }

(***************************************************************************)
(* Settlement Date: 8 bytes                                                *)
(***************************************************************************)

SettlementDate7 ==
    [ year  : Sample(4),
      month : Sample(2),
      day   : Sample(2) ]

EncodeSettlementDate7(message) ==
    message.year
        \o message.month
        \o message.day

DecodeSettlementDate7(bytes) ==
    LET year == ReadBytes(bytes, 4) IN IF ~year.ok THEN Fail ELSE
    LET month == ReadBytes(year.rest, 2) IN IF ~month.ok THEN Fail ELSE
    LET day == ReadBytes(month.rest, 2) IN IF ~day.ok THEN Fail ELSE
    Ok([ year  |-> year.value,
         month |-> month.value,
         day   |-> day.value ], day.rest)

ZeroSettlementDate7 ==
    [ year  |-> [i \in 1 .. 4 |-> 0],
      month |-> [i \in 1 .. 2 |-> 0],
      day   |-> [i \in 1 .. 2 |-> 0] ]

(* Settlement Date at zero, then each field in turn at the values it is checked at *)
CheckedSettlementDate7 ==
    { ZeroSettlementDate7 }
        \cup { [ZeroSettlementDate7 EXCEPT !.year = one] : one \in Sample(4) }
        \cup { [ZeroSettlementDate7 EXCEPT !.month = one] : one \in Sample(2) }
        \cup { [ZeroSettlementDate7 EXCEPT !.day = one] : one \in Sample(2) }

(***************************************************************************)
(* Mbs Original Trade Information: 64 bytes                                *)
(***************************************************************************)

MbsOriginalTradeInformation2 ==
    [ quantityIndicator     : Sample(1),
      quantity              : Sample(14),
      price                 : Sample(11),
      remuneration          : Sample(1),
      specialPriceIndicator : Sample(1),
      side                  : Sample(1),
      asOfIndicator         : Sample(1),
      executionDatetime     : ExecutionDatetime7,
      futureUse             : Sample(2),
      saleCondition3        : Sample(1),
      saleCondition4        : Sample(1),
      settlementDate        : SettlementDate7,
      reportingPartyType    : Sample(1),
      contraPartyType       : Sample(1),
      atsIndicator          : Sample(1),
      allocations           : Sample(5) ]

EncodeMbsOriginalTradeInformation2(message) ==
    message.quantityIndicator
        \o message.quantity
        \o message.price
        \o message.remuneration
        \o message.specialPriceIndicator
        \o message.side
        \o message.asOfIndicator
        \o EncodeExecutionDatetime7(message.executionDatetime)
        \o message.futureUse
        \o message.saleCondition3
        \o message.saleCondition4
        \o EncodeSettlementDate7(message.settlementDate)
        \o message.reportingPartyType
        \o message.contraPartyType
        \o message.atsIndicator
        \o message.allocations

DecodeMbsOriginalTradeInformation2(bytes) ==
    LET quantityIndicator == ReadBytes(bytes, 1) IN IF ~quantityIndicator.ok THEN Fail ELSE
    LET quantity == ReadBytes(quantityIndicator.rest, 14) IN IF ~quantity.ok THEN Fail ELSE
    LET price == ReadBytes(quantity.rest, 11) IN IF ~price.ok THEN Fail ELSE
    LET remuneration == ReadBytes(price.rest, 1) IN IF ~remuneration.ok THEN Fail ELSE
    LET specialPriceIndicator == ReadBytes(remuneration.rest, 1) IN IF ~specialPriceIndicator.ok THEN Fail ELSE
    LET side == ReadBytes(specialPriceIndicator.rest, 1) IN IF ~side.ok THEN Fail ELSE
    LET asOfIndicator == ReadBytes(side.rest, 1) IN IF ~asOfIndicator.ok THEN Fail ELSE
    LET executionDatetime == DecodeExecutionDatetime7(asOfIndicator.rest) IN IF ~executionDatetime.ok THEN Fail ELSE
    LET futureUse == ReadBytes(executionDatetime.rest, 2) IN IF ~futureUse.ok THEN Fail ELSE
    LET saleCondition3 == ReadBytes(futureUse.rest, 1) IN IF ~saleCondition3.ok THEN Fail ELSE
    LET saleCondition4 == ReadBytes(saleCondition3.rest, 1) IN IF ~saleCondition4.ok THEN Fail ELSE
    LET settlementDate == DecodeSettlementDate7(saleCondition4.rest) IN IF ~settlementDate.ok THEN Fail ELSE
    LET reportingPartyType == ReadBytes(settlementDate.rest, 1) IN IF ~reportingPartyType.ok THEN Fail ELSE
    LET contraPartyType == ReadBytes(reportingPartyType.rest, 1) IN IF ~contraPartyType.ok THEN Fail ELSE
    LET atsIndicator == ReadBytes(contraPartyType.rest, 1) IN IF ~atsIndicator.ok THEN Fail ELSE
    LET allocations == ReadBytes(atsIndicator.rest, 5) IN IF ~allocations.ok THEN Fail ELSE
    Ok([ quantityIndicator     |-> quantityIndicator.value,
         quantity              |-> quantity.value,
         price                 |-> price.value,
         remuneration          |-> remuneration.value,
         specialPriceIndicator |-> specialPriceIndicator.value,
         side                  |-> side.value,
         asOfIndicator         |-> asOfIndicator.value,
         executionDatetime     |-> executionDatetime.value,
         futureUse             |-> futureUse.value,
         saleCondition3        |-> saleCondition3.value,
         saleCondition4        |-> saleCondition4.value,
         settlementDate        |-> settlementDate.value,
         reportingPartyType    |-> reportingPartyType.value,
         contraPartyType       |-> contraPartyType.value,
         atsIndicator          |-> atsIndicator.value,
         allocations           |-> allocations.value ], allocations.rest)

ZeroMbsOriginalTradeInformation2 ==
    [ quantityIndicator     |-> [i \in 1 .. 1 |-> 0],
      quantity              |-> [i \in 1 .. 14 |-> 0],
      price                 |-> [i \in 1 .. 11 |-> 0],
      remuneration          |-> [i \in 1 .. 1 |-> 0],
      specialPriceIndicator |-> [i \in 1 .. 1 |-> 0],
      side                  |-> [i \in 1 .. 1 |-> 0],
      asOfIndicator         |-> [i \in 1 .. 1 |-> 0],
      executionDatetime     |-> ZeroExecutionDatetime7,
      futureUse             |-> [i \in 1 .. 2 |-> 0],
      saleCondition3        |-> [i \in 1 .. 1 |-> 0],
      saleCondition4        |-> [i \in 1 .. 1 |-> 0],
      settlementDate        |-> ZeroSettlementDate7,
      reportingPartyType    |-> [i \in 1 .. 1 |-> 0],
      contraPartyType       |-> [i \in 1 .. 1 |-> 0],
      atsIndicator          |-> [i \in 1 .. 1 |-> 0],
      allocations           |-> [i \in 1 .. 5 |-> 0] ]

(* Mbs Original Trade Information at zero, then each field in turn at the values it is checked at *)
CheckedMbsOriginalTradeInformation2 ==
    { ZeroMbsOriginalTradeInformation2 }
        \cup { [ZeroMbsOriginalTradeInformation2 EXCEPT !.quantityIndicator = one] : one \in Sample(1) }
        \cup { [ZeroMbsOriginalTradeInformation2 EXCEPT !.quantity = one] : one \in Sample(14) }
        \cup { [ZeroMbsOriginalTradeInformation2 EXCEPT !.price = one] : one \in Sample(11) }
        \cup { [ZeroMbsOriginalTradeInformation2 EXCEPT !.remuneration = one] : one \in Sample(1) }
        \cup { [ZeroMbsOriginalTradeInformation2 EXCEPT !.specialPriceIndicator = one] : one \in Sample(1) }
        \cup { [ZeroMbsOriginalTradeInformation2 EXCEPT !.side = one] : one \in Sample(1) }
        \cup { [ZeroMbsOriginalTradeInformation2 EXCEPT !.asOfIndicator = one] : one \in Sample(1) }
        \cup { [ZeroMbsOriginalTradeInformation2 EXCEPT !.executionDatetime = one] : one \in CheckedExecutionDatetime7 }
        \cup { [ZeroMbsOriginalTradeInformation2 EXCEPT !.futureUse = one] : one \in Sample(2) }
        \cup { [ZeroMbsOriginalTradeInformation2 EXCEPT !.saleCondition3 = one] : one \in Sample(1) }
        \cup { [ZeroMbsOriginalTradeInformation2 EXCEPT !.saleCondition4 = one] : one \in Sample(1) }
        \cup { [ZeroMbsOriginalTradeInformation2 EXCEPT !.settlementDate = one] : one \in CheckedSettlementDate7 }
        \cup { [ZeroMbsOriginalTradeInformation2 EXCEPT !.reportingPartyType = one] : one \in Sample(1) }
        \cup { [ZeroMbsOriginalTradeInformation2 EXCEPT !.contraPartyType = one] : one \in Sample(1) }
        \cup { [ZeroMbsOriginalTradeInformation2 EXCEPT !.atsIndicator = one] : one \in Sample(1) }
        \cup { [ZeroMbsOriginalTradeInformation2 EXCEPT !.allocations = one] : one \in Sample(5) }

(***************************************************************************)
(* Execution Datetime: 14 bytes                                            *)
(***************************************************************************)

ExecutionDatetime8 ==
    [ year   : Sample(4),
      month  : Sample(2),
      day    : Sample(2),
      hour   : Sample(2),
      minute : Sample(2),
      second : Sample(2) ]

EncodeExecutionDatetime8(message) ==
    message.year
        \o message.month
        \o message.day
        \o message.hour
        \o message.minute
        \o message.second

DecodeExecutionDatetime8(bytes) ==
    LET year == ReadBytes(bytes, 4) IN IF ~year.ok THEN Fail ELSE
    LET month == ReadBytes(year.rest, 2) IN IF ~month.ok THEN Fail ELSE
    LET day == ReadBytes(month.rest, 2) IN IF ~day.ok THEN Fail ELSE
    LET hour == ReadBytes(day.rest, 2) IN IF ~hour.ok THEN Fail ELSE
    LET minute == ReadBytes(hour.rest, 2) IN IF ~minute.ok THEN Fail ELSE
    LET second == ReadBytes(minute.rest, 2) IN IF ~second.ok THEN Fail ELSE
    Ok([ year   |-> year.value,
         month  |-> month.value,
         day    |-> day.value,
         hour   |-> hour.value,
         minute |-> minute.value,
         second |-> second.value ], second.rest)

ZeroExecutionDatetime8 ==
    [ year   |-> [i \in 1 .. 4 |-> 0],
      month  |-> [i \in 1 .. 2 |-> 0],
      day    |-> [i \in 1 .. 2 |-> 0],
      hour   |-> [i \in 1 .. 2 |-> 0],
      minute |-> [i \in 1 .. 2 |-> 0],
      second |-> [i \in 1 .. 2 |-> 0] ]

(* Execution Datetime at zero, then each field in turn at the values it is checked at *)
CheckedExecutionDatetime8 ==
    { ZeroExecutionDatetime8 }
        \cup { [ZeroExecutionDatetime8 EXCEPT !.year = one] : one \in Sample(4) }
        \cup { [ZeroExecutionDatetime8 EXCEPT !.month = one] : one \in Sample(2) }
        \cup { [ZeroExecutionDatetime8 EXCEPT !.day = one] : one \in Sample(2) }
        \cup { [ZeroExecutionDatetime8 EXCEPT !.hour = one] : one \in Sample(2) }
        \cup { [ZeroExecutionDatetime8 EXCEPT !.minute = one] : one \in Sample(2) }
        \cup { [ZeroExecutionDatetime8 EXCEPT !.second = one] : one \in Sample(2) }

(***************************************************************************)
(* Settlement Date: 8 bytes                                                *)
(***************************************************************************)

SettlementDate8 ==
    [ year  : Sample(4),
      month : Sample(2),
      day   : Sample(2) ]

EncodeSettlementDate8(message) ==
    message.year
        \o message.month
        \o message.day

DecodeSettlementDate8(bytes) ==
    LET year == ReadBytes(bytes, 4) IN IF ~year.ok THEN Fail ELSE
    LET month == ReadBytes(year.rest, 2) IN IF ~month.ok THEN Fail ELSE
    LET day == ReadBytes(month.rest, 2) IN IF ~day.ok THEN Fail ELSE
    Ok([ year  |-> year.value,
         month |-> month.value,
         day   |-> day.value ], day.rest)

ZeroSettlementDate8 ==
    [ year  |-> [i \in 1 .. 4 |-> 0],
      month |-> [i \in 1 .. 2 |-> 0],
      day   |-> [i \in 1 .. 2 |-> 0] ]

(* Settlement Date at zero, then each field in turn at the values it is checked at *)
CheckedSettlementDate8 ==
    { ZeroSettlementDate8 }
        \cup { [ZeroSettlementDate8 EXCEPT !.year = one] : one \in Sample(4) }
        \cup { [ZeroSettlementDate8 EXCEPT !.month = one] : one \in Sample(2) }
        \cup { [ZeroSettlementDate8 EXCEPT !.day = one] : one \in Sample(2) }

(***************************************************************************)
(* Mbs Correction Trade Information: 64 bytes                              *)
(***************************************************************************)

MbsCorrectionTradeInformation ==
    [ quantityIndicator     : Sample(1),
      quantity              : Sample(14),
      price                 : Sample(11),
      remuneration          : Sample(1),
      specialPriceIndicator : Sample(1),
      side                  : Sample(1),
      asOfIndicator         : Sample(1),
      executionDatetime     : ExecutionDatetime8,
      futureUse             : Sample(2),
      saleCondition3        : Sample(1),
      saleCondition4        : Sample(1),
      settlementDate        : SettlementDate8,
      reportingPartyType    : Sample(1),
      contraPartyType       : Sample(1),
      atsIndicator          : Sample(1),
      allocations           : Sample(5) ]

EncodeMbsCorrectionTradeInformation(message) ==
    message.quantityIndicator
        \o message.quantity
        \o message.price
        \o message.remuneration
        \o message.specialPriceIndicator
        \o message.side
        \o message.asOfIndicator
        \o EncodeExecutionDatetime8(message.executionDatetime)
        \o message.futureUse
        \o message.saleCondition3
        \o message.saleCondition4
        \o EncodeSettlementDate8(message.settlementDate)
        \o message.reportingPartyType
        \o message.contraPartyType
        \o message.atsIndicator
        \o message.allocations

DecodeMbsCorrectionTradeInformation(bytes) ==
    LET quantityIndicator == ReadBytes(bytes, 1) IN IF ~quantityIndicator.ok THEN Fail ELSE
    LET quantity == ReadBytes(quantityIndicator.rest, 14) IN IF ~quantity.ok THEN Fail ELSE
    LET price == ReadBytes(quantity.rest, 11) IN IF ~price.ok THEN Fail ELSE
    LET remuneration == ReadBytes(price.rest, 1) IN IF ~remuneration.ok THEN Fail ELSE
    LET specialPriceIndicator == ReadBytes(remuneration.rest, 1) IN IF ~specialPriceIndicator.ok THEN Fail ELSE
    LET side == ReadBytes(specialPriceIndicator.rest, 1) IN IF ~side.ok THEN Fail ELSE
    LET asOfIndicator == ReadBytes(side.rest, 1) IN IF ~asOfIndicator.ok THEN Fail ELSE
    LET executionDatetime == DecodeExecutionDatetime8(asOfIndicator.rest) IN IF ~executionDatetime.ok THEN Fail ELSE
    LET futureUse == ReadBytes(executionDatetime.rest, 2) IN IF ~futureUse.ok THEN Fail ELSE
    LET saleCondition3 == ReadBytes(futureUse.rest, 1) IN IF ~saleCondition3.ok THEN Fail ELSE
    LET saleCondition4 == ReadBytes(saleCondition3.rest, 1) IN IF ~saleCondition4.ok THEN Fail ELSE
    LET settlementDate == DecodeSettlementDate8(saleCondition4.rest) IN IF ~settlementDate.ok THEN Fail ELSE
    LET reportingPartyType == ReadBytes(settlementDate.rest, 1) IN IF ~reportingPartyType.ok THEN Fail ELSE
    LET contraPartyType == ReadBytes(reportingPartyType.rest, 1) IN IF ~contraPartyType.ok THEN Fail ELSE
    LET atsIndicator == ReadBytes(contraPartyType.rest, 1) IN IF ~atsIndicator.ok THEN Fail ELSE
    LET allocations == ReadBytes(atsIndicator.rest, 5) IN IF ~allocations.ok THEN Fail ELSE
    Ok([ quantityIndicator     |-> quantityIndicator.value,
         quantity              |-> quantity.value,
         price                 |-> price.value,
         remuneration          |-> remuneration.value,
         specialPriceIndicator |-> specialPriceIndicator.value,
         side                  |-> side.value,
         asOfIndicator         |-> asOfIndicator.value,
         executionDatetime     |-> executionDatetime.value,
         futureUse             |-> futureUse.value,
         saleCondition3        |-> saleCondition3.value,
         saleCondition4        |-> saleCondition4.value,
         settlementDate        |-> settlementDate.value,
         reportingPartyType    |-> reportingPartyType.value,
         contraPartyType       |-> contraPartyType.value,
         atsIndicator          |-> atsIndicator.value,
         allocations           |-> allocations.value ], allocations.rest)

ZeroMbsCorrectionTradeInformation ==
    [ quantityIndicator     |-> [i \in 1 .. 1 |-> 0],
      quantity              |-> [i \in 1 .. 14 |-> 0],
      price                 |-> [i \in 1 .. 11 |-> 0],
      remuneration          |-> [i \in 1 .. 1 |-> 0],
      specialPriceIndicator |-> [i \in 1 .. 1 |-> 0],
      side                  |-> [i \in 1 .. 1 |-> 0],
      asOfIndicator         |-> [i \in 1 .. 1 |-> 0],
      executionDatetime     |-> ZeroExecutionDatetime8,
      futureUse             |-> [i \in 1 .. 2 |-> 0],
      saleCondition3        |-> [i \in 1 .. 1 |-> 0],
      saleCondition4        |-> [i \in 1 .. 1 |-> 0],
      settlementDate        |-> ZeroSettlementDate8,
      reportingPartyType    |-> [i \in 1 .. 1 |-> 0],
      contraPartyType       |-> [i \in 1 .. 1 |-> 0],
      atsIndicator          |-> [i \in 1 .. 1 |-> 0],
      allocations           |-> [i \in 1 .. 5 |-> 0] ]

(* Mbs Correction Trade Information at zero, then each field in turn at the values it is checked at *)
CheckedMbsCorrectionTradeInformation ==
    { ZeroMbsCorrectionTradeInformation }
        \cup { [ZeroMbsCorrectionTradeInformation EXCEPT !.quantityIndicator = one] : one \in Sample(1) }
        \cup { [ZeroMbsCorrectionTradeInformation EXCEPT !.quantity = one] : one \in Sample(14) }
        \cup { [ZeroMbsCorrectionTradeInformation EXCEPT !.price = one] : one \in Sample(11) }
        \cup { [ZeroMbsCorrectionTradeInformation EXCEPT !.remuneration = one] : one \in Sample(1) }
        \cup { [ZeroMbsCorrectionTradeInformation EXCEPT !.specialPriceIndicator = one] : one \in Sample(1) }
        \cup { [ZeroMbsCorrectionTradeInformation EXCEPT !.side = one] : one \in Sample(1) }
        \cup { [ZeroMbsCorrectionTradeInformation EXCEPT !.asOfIndicator = one] : one \in Sample(1) }
        \cup { [ZeroMbsCorrectionTradeInformation EXCEPT !.executionDatetime = one] : one \in CheckedExecutionDatetime8 }
        \cup { [ZeroMbsCorrectionTradeInformation EXCEPT !.futureUse = one] : one \in Sample(2) }
        \cup { [ZeroMbsCorrectionTradeInformation EXCEPT !.saleCondition3 = one] : one \in Sample(1) }
        \cup { [ZeroMbsCorrectionTradeInformation EXCEPT !.saleCondition4 = one] : one \in Sample(1) }
        \cup { [ZeroMbsCorrectionTradeInformation EXCEPT !.settlementDate = one] : one \in CheckedSettlementDate8 }
        \cup { [ZeroMbsCorrectionTradeInformation EXCEPT !.reportingPartyType = one] : one \in Sample(1) }
        \cup { [ZeroMbsCorrectionTradeInformation EXCEPT !.contraPartyType = one] : one \in Sample(1) }
        \cup { [ZeroMbsCorrectionTradeInformation EXCEPT !.atsIndicator = one] : one \in Sample(1) }
        \cup { [ZeroMbsCorrectionTradeInformation EXCEPT !.allocations = one] : one \in Sample(5) }

(***************************************************************************)
(* Trade Summary Information: 34 bytes                                     *)
(***************************************************************************)

TradeSummaryInformation4 ==
    [ highPrice       : Sample(11),
      lowPrice        : Sample(11),
      lastSalePrice   : Sample(11),
      changeIndicator : Sample(1) ]

EncodeTradeSummaryInformation4(message) ==
    message.highPrice
        \o message.lowPrice
        \o message.lastSalePrice
        \o message.changeIndicator

DecodeTradeSummaryInformation4(bytes) ==
    LET highPrice == ReadBytes(bytes, 11) IN IF ~highPrice.ok THEN Fail ELSE
    LET lowPrice == ReadBytes(highPrice.rest, 11) IN IF ~lowPrice.ok THEN Fail ELSE
    LET lastSalePrice == ReadBytes(lowPrice.rest, 11) IN IF ~lastSalePrice.ok THEN Fail ELSE
    LET changeIndicator == ReadBytes(lastSalePrice.rest, 1) IN IF ~changeIndicator.ok THEN Fail ELSE
    Ok([ highPrice       |-> highPrice.value,
         lowPrice        |-> lowPrice.value,
         lastSalePrice   |-> lastSalePrice.value,
         changeIndicator |-> changeIndicator.value ], changeIndicator.rest)

ZeroTradeSummaryInformation4 ==
    [ highPrice       |-> [i \in 1 .. 11 |-> 0],
      lowPrice        |-> [i \in 1 .. 11 |-> 0],
      lastSalePrice   |-> [i \in 1 .. 11 |-> 0],
      changeIndicator |-> [i \in 1 .. 1 |-> 0] ]

(* Trade Summary Information at zero, then each field in turn at the values it is checked at *)
CheckedTradeSummaryInformation4 ==
    { ZeroTradeSummaryInformation4 }
        \cup { [ZeroTradeSummaryInformation4 EXCEPT !.highPrice = one] : one \in Sample(11) }
        \cup { [ZeroTradeSummaryInformation4 EXCEPT !.lowPrice = one] : one \in Sample(11) }
        \cup { [ZeroTradeSummaryInformation4 EXCEPT !.lastSalePrice = one] : one \in Sample(11) }
        \cup { [ZeroTradeSummaryInformation4 EXCEPT !.changeIndicator = one] : one \in Sample(1) }

(***************************************************************************)
(* Mbs Trade Correction Message: 230 bytes                                 *)
(***************************************************************************)

MbsTradeCorrectionMessage ==
    [ messageHeader                 : MessageHeader6,
      mbsLabel                      : MbsLabel3,
      originalDisseminationDate     : OriginalDisseminationDate6,
      originalTradeIdentifier       : Sample(7),
      reportFunction                : Sample(1),
      mbsOriginalTradeInformation   : MbsOriginalTradeInformation2,
      mbsCorrectionTradeInformation : MbsCorrectionTradeInformation,
      tradeSummaryInformation       : TradeSummaryInformation4 ]

EncodeMbsTradeCorrectionMessage(message) ==
    EncodeMessageHeader6(message.messageHeader)
        \o EncodeMbsLabel3(message.mbsLabel)
        \o EncodeOriginalDisseminationDate6(message.originalDisseminationDate)
        \o message.originalTradeIdentifier
        \o message.reportFunction
        \o EncodeMbsOriginalTradeInformation2(message.mbsOriginalTradeInformation)
        \o EncodeMbsCorrectionTradeInformation(message.mbsCorrectionTradeInformation)
        \o EncodeTradeSummaryInformation4(message.tradeSummaryInformation)

DecodeMbsTradeCorrectionMessage(bytes) ==
    LET messageHeader == DecodeMessageHeader6(bytes) IN IF ~messageHeader.ok THEN Fail ELSE
    LET mbsLabel == DecodeMbsLabel3(messageHeader.rest) IN IF ~mbsLabel.ok THEN Fail ELSE
    LET originalDisseminationDate == DecodeOriginalDisseminationDate6(mbsLabel.rest) IN IF ~originalDisseminationDate.ok THEN Fail ELSE
    LET originalTradeIdentifier == ReadBytes(originalDisseminationDate.rest, 7) IN IF ~originalTradeIdentifier.ok THEN Fail ELSE
    LET reportFunction == ReadBytes(originalTradeIdentifier.rest, 1) IN IF ~reportFunction.ok THEN Fail ELSE
    LET mbsOriginalTradeInformation == DecodeMbsOriginalTradeInformation2(reportFunction.rest) IN IF ~mbsOriginalTradeInformation.ok THEN Fail ELSE
    LET mbsCorrectionTradeInformation == DecodeMbsCorrectionTradeInformation(mbsOriginalTradeInformation.rest) IN IF ~mbsCorrectionTradeInformation.ok THEN Fail ELSE
    LET tradeSummaryInformation == DecodeTradeSummaryInformation4(mbsCorrectionTradeInformation.rest) IN IF ~tradeSummaryInformation.ok THEN Fail ELSE
    Ok([ messageHeader                 |-> messageHeader.value,
         mbsLabel                      |-> mbsLabel.value,
         originalDisseminationDate     |-> originalDisseminationDate.value,
         originalTradeIdentifier       |-> originalTradeIdentifier.value,
         reportFunction                |-> reportFunction.value,
         mbsOriginalTradeInformation   |-> mbsOriginalTradeInformation.value,
         mbsCorrectionTradeInformation |-> mbsCorrectionTradeInformation.value,
         tradeSummaryInformation       |-> tradeSummaryInformation.value ], tradeSummaryInformation.rest)

ZeroMbsTradeCorrectionMessage ==
    [ messageHeader                 |-> ZeroMessageHeader6,
      mbsLabel                      |-> ZeroMbsLabel3,
      originalDisseminationDate     |-> ZeroOriginalDisseminationDate6,
      originalTradeIdentifier       |-> [i \in 1 .. 7 |-> 0],
      reportFunction                |-> [i \in 1 .. 1 |-> 0],
      mbsOriginalTradeInformation   |-> ZeroMbsOriginalTradeInformation2,
      mbsCorrectionTradeInformation |-> ZeroMbsCorrectionTradeInformation,
      tradeSummaryInformation       |-> ZeroTradeSummaryInformation4 ]

(* Mbs Trade Correction Message at zero, then each field in turn at the values it is checked at *)
CheckedMbsTradeCorrectionMessage ==
    { ZeroMbsTradeCorrectionMessage }
        \cup { [ZeroMbsTradeCorrectionMessage EXCEPT !.messageHeader = one] : one \in CheckedMessageHeader6 }
        \cup { [ZeroMbsTradeCorrectionMessage EXCEPT !.mbsLabel = one] : one \in CheckedMbsLabel3 }
        \cup { [ZeroMbsTradeCorrectionMessage EXCEPT !.originalDisseminationDate = one] : one \in CheckedOriginalDisseminationDate6 }
        \cup { [ZeroMbsTradeCorrectionMessage EXCEPT !.originalTradeIdentifier = one] : one \in Sample(7) }
        \cup { [ZeroMbsTradeCorrectionMessage EXCEPT !.reportFunction = one] : one \in Sample(1) }
        \cup { [ZeroMbsTradeCorrectionMessage EXCEPT !.mbsOriginalTradeInformation = one] : one \in CheckedMbsOriginalTradeInformation2 }
        \cup { [ZeroMbsTradeCorrectionMessage EXCEPT !.mbsCorrectionTradeInformation = one] : one \in CheckedMbsCorrectionTradeInformation }
        \cup { [ZeroMbsTradeCorrectionMessage EXCEPT !.tradeSummaryInformation = one] : one \in CheckedTradeSummaryInformation4 }

(***************************************************************************)
(* Trade Message Payload, selected by Trade Message Type                   *)
(***************************************************************************)

TradeReportMessageCode == 77  \* "M"
MbsTradeReportMessageCode == 80  \* "P"
TradeCancelMessageCode == 78  \* "N"
MbsTradeCancelMessageCode == 81  \* "Q"
TradeCorrectionMessageCode == 79  \* "O"
MbsTradeCorrectionMessageCode == 82  \* "R"

TradeMessagePayload ==
    [ tag : {TradeReportMessageCode}, body : TradeReportMessage ]
        \cup [ tag : {MbsTradeReportMessageCode}, body : MbsTradeReportMessage ]
        \cup [ tag : {TradeCancelMessageCode}, body : TradeCancelMessage ]
        \cup [ tag : {MbsTradeCancelMessageCode}, body : MbsTradeCancelMessage ]
        \cup [ tag : {TradeCorrectionMessageCode}, body : TradeCorrectionMessage ]
        \cup [ tag : {MbsTradeCorrectionMessageCode}, body : MbsTradeCorrectionMessage ]

EncodeTradeMessagePayload(message) ==
    CASE message.tag = TradeReportMessageCode -> EncodeTradeReportMessage(message.body)
      [] message.tag = MbsTradeReportMessageCode -> EncodeMbsTradeReportMessage(message.body)
      [] message.tag = TradeCancelMessageCode -> EncodeTradeCancelMessage(message.body)
      [] message.tag = MbsTradeCancelMessageCode -> EncodeMbsTradeCancelMessage(message.body)
      [] message.tag = TradeCorrectionMessageCode -> EncodeTradeCorrectionMessage(message.body)
      [] message.tag = MbsTradeCorrectionMessageCode -> EncodeMbsTradeCorrectionMessage(message.body)

DecodeTradeMessagePayload(tag, bytes) ==
    LET read ==
            CASE tag = TradeReportMessageCode -> DecodeTradeReportMessage(bytes)
              [] tag = MbsTradeReportMessageCode -> DecodeMbsTradeReportMessage(bytes)
              [] tag = TradeCancelMessageCode -> DecodeTradeCancelMessage(bytes)
              [] tag = MbsTradeCancelMessageCode -> DecodeMbsTradeCancelMessage(bytes)
              [] tag = TradeCorrectionMessageCode -> DecodeTradeCorrectionMessage(bytes)
              [] tag = MbsTradeCorrectionMessageCode -> DecodeMbsTradeCorrectionMessage(bytes)
              [] OTHER -> Fail
    IN  IF ~read.ok THEN Fail ELSE Ok([tag |-> tag, body |-> read.value], read.rest)

ZeroTradeMessagePayload == [tag |-> TradeReportMessageCode, body |-> ZeroTradeReportMessage]

(* Each Trade Message Payload in turn, at the values the message it names is checked at *)
CheckedTradeMessagePayload ==
    { [tag |-> TradeReportMessageCode, body |-> one] : one \in CheckedTradeReportMessage }
        \cup { [tag |-> MbsTradeReportMessageCode, body |-> one] : one \in CheckedMbsTradeReportMessage }
        \cup { [tag |-> TradeCancelMessageCode, body |-> one] : one \in CheckedTradeCancelMessage }
        \cup { [tag |-> MbsTradeCancelMessageCode, body |-> one] : one \in CheckedMbsTradeCancelMessage }
        \cup { [tag |-> TradeCorrectionMessageCode, body |-> one] : one \in CheckedTradeCorrectionMessage }
        \cup { [tag |-> MbsTradeCorrectionMessageCode, body |-> one] : one \in CheckedMbsTradeCorrectionMessage }

(***************************************************************************)
(* Trade Message                                                           *)
(***************************************************************************)

TradeMessage ==
    [ tradeMessagePayload : TradeMessagePayload ]

EncodeTradeMessage(message) ==
    EncodeUIntBE(message.tradeMessagePayload.tag, 1)
        \o EncodeTradeMessagePayload(message.tradeMessagePayload)

DecodeTradeMessage(bytes) ==
    LET tradeMessageType == ReadUIntBE(bytes, 1) IN IF ~tradeMessageType.ok THEN Fail ELSE
    LET tradeMessagePayload == DecodeTradeMessagePayload(tradeMessageType.value, tradeMessageType.rest) IN IF ~tradeMessagePayload.ok THEN Fail ELSE
    Ok([ tradeMessagePayload |-> tradeMessagePayload.value ], tradeMessagePayload.rest)

ZeroTradeMessage ==
    [ tradeMessagePayload |-> ZeroTradeMessagePayload ]

(* Trade Message at zero, then each field in turn at the values it is checked at *)
CheckedTradeMessage ==
    { ZeroTradeMessage }
        \cup { [ZeroTradeMessage EXCEPT !.tradeMessagePayload = one] : one \in CheckedTradeMessagePayload }

(***************************************************************************)
(* Datetime: 14 bytes                                                      *)
(***************************************************************************)

Datetime7 ==
    [ year   : Sample(4),
      month  : Sample(2),
      day    : Sample(2),
      hour   : Sample(2),
      minute : Sample(2),
      second : Sample(2) ]

EncodeDatetime7(message) ==
    message.year
        \o message.month
        \o message.day
        \o message.hour
        \o message.minute
        \o message.second

DecodeDatetime7(bytes) ==
    LET year == ReadBytes(bytes, 4) IN IF ~year.ok THEN Fail ELSE
    LET month == ReadBytes(year.rest, 2) IN IF ~month.ok THEN Fail ELSE
    LET day == ReadBytes(month.rest, 2) IN IF ~day.ok THEN Fail ELSE
    LET hour == ReadBytes(day.rest, 2) IN IF ~hour.ok THEN Fail ELSE
    LET minute == ReadBytes(hour.rest, 2) IN IF ~minute.ok THEN Fail ELSE
    LET second == ReadBytes(minute.rest, 2) IN IF ~second.ok THEN Fail ELSE
    Ok([ year   |-> year.value,
         month  |-> month.value,
         day    |-> day.value,
         hour   |-> hour.value,
         minute |-> minute.value,
         second |-> second.value ], second.rest)

ZeroDatetime7 ==
    [ year   |-> [i \in 1 .. 4 |-> 0],
      month  |-> [i \in 1 .. 2 |-> 0],
      day    |-> [i \in 1 .. 2 |-> 0],
      hour   |-> [i \in 1 .. 2 |-> 0],
      minute |-> [i \in 1 .. 2 |-> 0],
      second |-> [i \in 1 .. 2 |-> 0] ]

(* Datetime at zero, then each field in turn at the values it is checked at *)
CheckedDatetime7 ==
    { ZeroDatetime7 }
        \cup { [ZeroDatetime7 EXCEPT !.year = one] : one \in Sample(4) }
        \cup { [ZeroDatetime7 EXCEPT !.month = one] : one \in Sample(2) }
        \cup { [ZeroDatetime7 EXCEPT !.day = one] : one \in Sample(2) }
        \cup { [ZeroDatetime7 EXCEPT !.hour = one] : one \in Sample(2) }
        \cup { [ZeroDatetime7 EXCEPT !.minute = one] : one \in Sample(2) }
        \cup { [ZeroDatetime7 EXCEPT !.second = one] : one \in Sample(2) }

(***************************************************************************)
(* Message Header: 22 bytes                                                *)
(***************************************************************************)

MessageHeader7 ==
    [ tradeIdentifier          : Sample(7),
      marketCenterOriginatorId : Sample(1),
      datetime                 : Datetime7 ]

EncodeMessageHeader7(message) ==
    message.tradeIdentifier
        \o message.marketCenterOriginatorId
        \o EncodeDatetime7(message.datetime)

DecodeMessageHeader7(bytes) ==
    LET tradeIdentifier == ReadBytes(bytes, 7) IN IF ~tradeIdentifier.ok THEN Fail ELSE
    LET marketCenterOriginatorId == ReadBytes(tradeIdentifier.rest, 1) IN IF ~marketCenterOriginatorId.ok THEN Fail ELSE
    LET datetime == DecodeDatetime7(marketCenterOriginatorId.rest) IN IF ~datetime.ok THEN Fail ELSE
    Ok([ tradeIdentifier          |-> tradeIdentifier.value,
         marketCenterOriginatorId |-> marketCenterOriginatorId.value,
         datetime                 |-> datetime.value ], datetime.rest)

ZeroMessageHeader7 ==
    [ tradeIdentifier          |-> [i \in 1 .. 7 |-> 0],
      marketCenterOriginatorId |-> [i \in 1 .. 1 |-> 0],
      datetime                 |-> ZeroDatetime7 ]

(* Message Header at zero, then each field in turn at the values it is checked at *)
CheckedMessageHeader7 ==
    { ZeroMessageHeader7 }
        \cup { [ZeroMessageHeader7 EXCEPT !.tradeIdentifier = one] : one \in Sample(7) }
        \cup { [ZeroMessageHeader7 EXCEPT !.marketCenterOriginatorId = one] : one \in Sample(1) }
        \cup { [ZeroMessageHeader7 EXCEPT !.datetime = one] : one \in CheckedDatetime7 }

(***************************************************************************)
(* Label: 40 bytes                                                         *)
(***************************************************************************)

Label4 ==
    [ symbol         : Sample(14),
      cusip          : Sample(9),
      bsym           : Sample(12),
      subProductType : Sample(5) ]

EncodeLabel4(message) ==
    message.symbol
        \o message.cusip
        \o message.bsym
        \o message.subProductType

DecodeLabel4(bytes) ==
    LET symbol == ReadBytes(bytes, 14) IN IF ~symbol.ok THEN Fail ELSE
    LET cusip == ReadBytes(symbol.rest, 9) IN IF ~cusip.ok THEN Fail ELSE
    LET bsym == ReadBytes(cusip.rest, 12) IN IF ~bsym.ok THEN Fail ELSE
    LET subProductType == ReadBytes(bsym.rest, 5) IN IF ~subProductType.ok THEN Fail ELSE
    Ok([ symbol         |-> symbol.value,
         cusip          |-> cusip.value,
         bsym           |-> bsym.value,
         subProductType |-> subProductType.value ], subProductType.rest)

ZeroLabel4 ==
    [ symbol         |-> [i \in 1 .. 14 |-> 0],
      cusip          |-> [i \in 1 .. 9 |-> 0],
      bsym           |-> [i \in 1 .. 12 |-> 0],
      subProductType |-> [i \in 1 .. 5 |-> 0] ]

(* Label at zero, then each field in turn at the values it is checked at *)
CheckedLabel4 ==
    { ZeroLabel4 }
        \cup { [ZeroLabel4 EXCEPT !.symbol = one] : one \in Sample(14) }
        \cup { [ZeroLabel4 EXCEPT !.cusip = one] : one \in Sample(9) }
        \cup { [ZeroLabel4 EXCEPT !.bsym = one] : one \in Sample(12) }
        \cup { [ZeroLabel4 EXCEPT !.subProductType = one] : one \in Sample(5) }

(***************************************************************************)
(* Daily Trade Summary Message: 95 bytes                                   *)
(***************************************************************************)

DailyTradeSummaryMessage ==
    [ messageHeader   : MessageHeader7,
      label           : Label4,
      dailyHighPrice  : Sample(11),
      dailyLowPrice   : Sample(11),
      dailyClosePrice : Sample(11) ]

EncodeDailyTradeSummaryMessage(message) ==
    EncodeMessageHeader7(message.messageHeader)
        \o EncodeLabel4(message.label)
        \o message.dailyHighPrice
        \o message.dailyLowPrice
        \o message.dailyClosePrice

DecodeDailyTradeSummaryMessage(bytes) ==
    LET messageHeader == DecodeMessageHeader7(bytes) IN IF ~messageHeader.ok THEN Fail ELSE
    LET label == DecodeLabel4(messageHeader.rest) IN IF ~label.ok THEN Fail ELSE
    LET dailyHighPrice == ReadBytes(label.rest, 11) IN IF ~dailyHighPrice.ok THEN Fail ELSE
    LET dailyLowPrice == ReadBytes(dailyHighPrice.rest, 11) IN IF ~dailyLowPrice.ok THEN Fail ELSE
    LET dailyClosePrice == ReadBytes(dailyLowPrice.rest, 11) IN IF ~dailyClosePrice.ok THEN Fail ELSE
    Ok([ messageHeader   |-> messageHeader.value,
         label           |-> label.value,
         dailyHighPrice  |-> dailyHighPrice.value,
         dailyLowPrice   |-> dailyLowPrice.value,
         dailyClosePrice |-> dailyClosePrice.value ], dailyClosePrice.rest)

ZeroDailyTradeSummaryMessage ==
    [ messageHeader   |-> ZeroMessageHeader7,
      label           |-> ZeroLabel4,
      dailyHighPrice  |-> [i \in 1 .. 11 |-> 0],
      dailyLowPrice   |-> [i \in 1 .. 11 |-> 0],
      dailyClosePrice |-> [i \in 1 .. 11 |-> 0] ]

(* Daily Trade Summary Message at zero, then each field in turn at the values it is checked at *)
CheckedDailyTradeSummaryMessage ==
    { ZeroDailyTradeSummaryMessage }
        \cup { [ZeroDailyTradeSummaryMessage EXCEPT !.messageHeader = one] : one \in CheckedMessageHeader7 }
        \cup { [ZeroDailyTradeSummaryMessage EXCEPT !.label = one] : one \in CheckedLabel4 }
        \cup { [ZeroDailyTradeSummaryMessage EXCEPT !.dailyHighPrice = one] : one \in Sample(11) }
        \cup { [ZeroDailyTradeSummaryMessage EXCEPT !.dailyLowPrice = one] : one \in Sample(11) }
        \cup { [ZeroDailyTradeSummaryMessage EXCEPT !.dailyClosePrice = one] : one \in Sample(11) }

(***************************************************************************)
(* Datetime: 14 bytes                                                      *)
(***************************************************************************)

Datetime8 ==
    [ year   : Sample(4),
      month  : Sample(2),
      day    : Sample(2),
      hour   : Sample(2),
      minute : Sample(2),
      second : Sample(2) ]

EncodeDatetime8(message) ==
    message.year
        \o message.month
        \o message.day
        \o message.hour
        \o message.minute
        \o message.second

DecodeDatetime8(bytes) ==
    LET year == ReadBytes(bytes, 4) IN IF ~year.ok THEN Fail ELSE
    LET month == ReadBytes(year.rest, 2) IN IF ~month.ok THEN Fail ELSE
    LET day == ReadBytes(month.rest, 2) IN IF ~day.ok THEN Fail ELSE
    LET hour == ReadBytes(day.rest, 2) IN IF ~hour.ok THEN Fail ELSE
    LET minute == ReadBytes(hour.rest, 2) IN IF ~minute.ok THEN Fail ELSE
    LET second == ReadBytes(minute.rest, 2) IN IF ~second.ok THEN Fail ELSE
    Ok([ year   |-> year.value,
         month  |-> month.value,
         day    |-> day.value,
         hour   |-> hour.value,
         minute |-> minute.value,
         second |-> second.value ], second.rest)

ZeroDatetime8 ==
    [ year   |-> [i \in 1 .. 4 |-> 0],
      month  |-> [i \in 1 .. 2 |-> 0],
      day    |-> [i \in 1 .. 2 |-> 0],
      hour   |-> [i \in 1 .. 2 |-> 0],
      minute |-> [i \in 1 .. 2 |-> 0],
      second |-> [i \in 1 .. 2 |-> 0] ]

(* Datetime at zero, then each field in turn at the values it is checked at *)
CheckedDatetime8 ==
    { ZeroDatetime8 }
        \cup { [ZeroDatetime8 EXCEPT !.year = one] : one \in Sample(4) }
        \cup { [ZeroDatetime8 EXCEPT !.month = one] : one \in Sample(2) }
        \cup { [ZeroDatetime8 EXCEPT !.day = one] : one \in Sample(2) }
        \cup { [ZeroDatetime8 EXCEPT !.hour = one] : one \in Sample(2) }
        \cup { [ZeroDatetime8 EXCEPT !.minute = one] : one \in Sample(2) }
        \cup { [ZeroDatetime8 EXCEPT !.second = one] : one \in Sample(2) }

(***************************************************************************)
(* Message Header: 22 bytes                                                *)
(***************************************************************************)

MessageHeader8 ==
    [ tradeIdentifier          : Sample(7),
      marketCenterOriginatorId : Sample(1),
      datetime                 : Datetime8 ]

EncodeMessageHeader8(message) ==
    message.tradeIdentifier
        \o message.marketCenterOriginatorId
        \o EncodeDatetime8(message.datetime)

DecodeMessageHeader8(bytes) ==
    LET tradeIdentifier == ReadBytes(bytes, 7) IN IF ~tradeIdentifier.ok THEN Fail ELSE
    LET marketCenterOriginatorId == ReadBytes(tradeIdentifier.rest, 1) IN IF ~marketCenterOriginatorId.ok THEN Fail ELSE
    LET datetime == DecodeDatetime8(marketCenterOriginatorId.rest) IN IF ~datetime.ok THEN Fail ELSE
    Ok([ tradeIdentifier          |-> tradeIdentifier.value,
         marketCenterOriginatorId |-> marketCenterOriginatorId.value,
         datetime                 |-> datetime.value ], datetime.rest)

ZeroMessageHeader8 ==
    [ tradeIdentifier          |-> [i \in 1 .. 7 |-> 0],
      marketCenterOriginatorId |-> [i \in 1 .. 1 |-> 0],
      datetime                 |-> ZeroDatetime8 ]

(* Message Header at zero, then each field in turn at the values it is checked at *)
CheckedMessageHeader8 ==
    { ZeroMessageHeader8 }
        \cup { [ZeroMessageHeader8 EXCEPT !.tradeIdentifier = one] : one \in Sample(7) }
        \cup { [ZeroMessageHeader8 EXCEPT !.marketCenterOriginatorId = one] : one \in Sample(1) }
        \cup { [ZeroMessageHeader8 EXCEPT !.datetime = one] : one \in CheckedDatetime8 }

(***************************************************************************)
(* Mbs Label: 30 bytes                                                     *)
(***************************************************************************)

MbsLabel4 ==
    [ rdid           : Sample(25),
      subProductType : Sample(5) ]

EncodeMbsLabel4(message) ==
    message.rdid
        \o message.subProductType

DecodeMbsLabel4(bytes) ==
    LET rdid == ReadBytes(bytes, 25) IN IF ~rdid.ok THEN Fail ELSE
    LET subProductType == ReadBytes(rdid.rest, 5) IN IF ~subProductType.ok THEN Fail ELSE
    Ok([ rdid           |-> rdid.value,
         subProductType |-> subProductType.value ], subProductType.rest)

ZeroMbsLabel4 ==
    [ rdid           |-> [i \in 1 .. 25 |-> 0],
      subProductType |-> [i \in 1 .. 5 |-> 0] ]

(* Mbs Label at zero, then each field in turn at the values it is checked at *)
CheckedMbsLabel4 ==
    { ZeroMbsLabel4 }
        \cup { [ZeroMbsLabel4 EXCEPT !.rdid = one] : one \in Sample(25) }
        \cup { [ZeroMbsLabel4 EXCEPT !.subProductType = one] : one \in Sample(5) }

(***************************************************************************)
(* Mbs Daily Trade Summary Message: 85 bytes                               *)
(***************************************************************************)

MbsDailyTradeSummaryMessage ==
    [ messageHeader   : MessageHeader8,
      mbsLabel        : MbsLabel4,
      dailyHighPrice  : Sample(11),
      dailyLowPrice   : Sample(11),
      dailyClosePrice : Sample(11) ]

EncodeMbsDailyTradeSummaryMessage(message) ==
    EncodeMessageHeader8(message.messageHeader)
        \o EncodeMbsLabel4(message.mbsLabel)
        \o message.dailyHighPrice
        \o message.dailyLowPrice
        \o message.dailyClosePrice

DecodeMbsDailyTradeSummaryMessage(bytes) ==
    LET messageHeader == DecodeMessageHeader8(bytes) IN IF ~messageHeader.ok THEN Fail ELSE
    LET mbsLabel == DecodeMbsLabel4(messageHeader.rest) IN IF ~mbsLabel.ok THEN Fail ELSE
    LET dailyHighPrice == ReadBytes(mbsLabel.rest, 11) IN IF ~dailyHighPrice.ok THEN Fail ELSE
    LET dailyLowPrice == ReadBytes(dailyHighPrice.rest, 11) IN IF ~dailyLowPrice.ok THEN Fail ELSE
    LET dailyClosePrice == ReadBytes(dailyLowPrice.rest, 11) IN IF ~dailyClosePrice.ok THEN Fail ELSE
    Ok([ messageHeader   |-> messageHeader.value,
         mbsLabel        |-> mbsLabel.value,
         dailyHighPrice  |-> dailyHighPrice.value,
         dailyLowPrice   |-> dailyLowPrice.value,
         dailyClosePrice |-> dailyClosePrice.value ], dailyClosePrice.rest)

ZeroMbsDailyTradeSummaryMessage ==
    [ messageHeader   |-> ZeroMessageHeader8,
      mbsLabel        |-> ZeroMbsLabel4,
      dailyHighPrice  |-> [i \in 1 .. 11 |-> 0],
      dailyLowPrice   |-> [i \in 1 .. 11 |-> 0],
      dailyClosePrice |-> [i \in 1 .. 11 |-> 0] ]

(* Mbs Daily Trade Summary Message at zero, then each field in turn at the values it is checked at *)
CheckedMbsDailyTradeSummaryMessage ==
    { ZeroMbsDailyTradeSummaryMessage }
        \cup { [ZeroMbsDailyTradeSummaryMessage EXCEPT !.messageHeader = one] : one \in CheckedMessageHeader8 }
        \cup { [ZeroMbsDailyTradeSummaryMessage EXCEPT !.mbsLabel = one] : one \in CheckedMbsLabel4 }
        \cup { [ZeroMbsDailyTradeSummaryMessage EXCEPT !.dailyHighPrice = one] : one \in Sample(11) }
        \cup { [ZeroMbsDailyTradeSummaryMessage EXCEPT !.dailyLowPrice = one] : one \in Sample(11) }
        \cup { [ZeroMbsDailyTradeSummaryMessage EXCEPT !.dailyClosePrice = one] : one \in Sample(11) }

(***************************************************************************)
(* Datetime: 14 bytes                                                      *)
(***************************************************************************)

Datetime9 ==
    [ year   : Sample(4),
      month  : Sample(2),
      day    : Sample(2),
      hour   : Sample(2),
      minute : Sample(2),
      second : Sample(2) ]

EncodeDatetime9(message) ==
    message.year
        \o message.month
        \o message.day
        \o message.hour
        \o message.minute
        \o message.second

DecodeDatetime9(bytes) ==
    LET year == ReadBytes(bytes, 4) IN IF ~year.ok THEN Fail ELSE
    LET month == ReadBytes(year.rest, 2) IN IF ~month.ok THEN Fail ELSE
    LET day == ReadBytes(month.rest, 2) IN IF ~day.ok THEN Fail ELSE
    LET hour == ReadBytes(day.rest, 2) IN IF ~hour.ok THEN Fail ELSE
    LET minute == ReadBytes(hour.rest, 2) IN IF ~minute.ok THEN Fail ELSE
    LET second == ReadBytes(minute.rest, 2) IN IF ~second.ok THEN Fail ELSE
    Ok([ year   |-> year.value,
         month  |-> month.value,
         day    |-> day.value,
         hour   |-> hour.value,
         minute |-> minute.value,
         second |-> second.value ], second.rest)

ZeroDatetime9 ==
    [ year   |-> [i \in 1 .. 4 |-> 0],
      month  |-> [i \in 1 .. 2 |-> 0],
      day    |-> [i \in 1 .. 2 |-> 0],
      hour   |-> [i \in 1 .. 2 |-> 0],
      minute |-> [i \in 1 .. 2 |-> 0],
      second |-> [i \in 1 .. 2 |-> 0] ]

(* Datetime at zero, then each field in turn at the values it is checked at *)
CheckedDatetime9 ==
    { ZeroDatetime9 }
        \cup { [ZeroDatetime9 EXCEPT !.year = one] : one \in Sample(4) }
        \cup { [ZeroDatetime9 EXCEPT !.month = one] : one \in Sample(2) }
        \cup { [ZeroDatetime9 EXCEPT !.day = one] : one \in Sample(2) }
        \cup { [ZeroDatetime9 EXCEPT !.hour = one] : one \in Sample(2) }
        \cup { [ZeroDatetime9 EXCEPT !.minute = one] : one \in Sample(2) }
        \cup { [ZeroDatetime9 EXCEPT !.second = one] : one \in Sample(2) }

(***************************************************************************)
(* Message Header: 22 bytes                                                *)
(***************************************************************************)

MessageHeader9 ==
    [ tradeIdentifier          : Sample(7),
      marketCenterOriginatorId : Sample(1),
      datetime                 : Datetime9 ]

EncodeMessageHeader9(message) ==
    message.tradeIdentifier
        \o message.marketCenterOriginatorId
        \o EncodeDatetime9(message.datetime)

DecodeMessageHeader9(bytes) ==
    LET tradeIdentifier == ReadBytes(bytes, 7) IN IF ~tradeIdentifier.ok THEN Fail ELSE
    LET marketCenterOriginatorId == ReadBytes(tradeIdentifier.rest, 1) IN IF ~marketCenterOriginatorId.ok THEN Fail ELSE
    LET datetime == DecodeDatetime9(marketCenterOriginatorId.rest) IN IF ~datetime.ok THEN Fail ELSE
    Ok([ tradeIdentifier          |-> tradeIdentifier.value,
         marketCenterOriginatorId |-> marketCenterOriginatorId.value,
         datetime                 |-> datetime.value ], datetime.rest)

ZeroMessageHeader9 ==
    [ tradeIdentifier          |-> [i \in 1 .. 7 |-> 0],
      marketCenterOriginatorId |-> [i \in 1 .. 1 |-> 0],
      datetime                 |-> ZeroDatetime9 ]

(* Message Header at zero, then each field in turn at the values it is checked at *)
CheckedMessageHeader9 ==
    { ZeroMessageHeader9 }
        \cup { [ZeroMessageHeader9 EXCEPT !.tradeIdentifier = one] : one \in Sample(7) }
        \cup { [ZeroMessageHeader9 EXCEPT !.marketCenterOriginatorId = one] : one \in Sample(1) }
        \cup { [ZeroMessageHeader9 EXCEPT !.datetime = one] : one \in CheckedDatetime9 }

(***************************************************************************)
(* Label: 40 bytes                                                         *)
(***************************************************************************)

Label5 ==
    [ symbol         : Sample(14),
      cusip          : Sample(9),
      bsym           : Sample(12),
      subProductType : Sample(5) ]

EncodeLabel5(message) ==
    message.symbol
        \o message.cusip
        \o message.bsym
        \o message.subProductType

DecodeLabel5(bytes) ==
    LET symbol == ReadBytes(bytes, 14) IN IF ~symbol.ok THEN Fail ELSE
    LET cusip == ReadBytes(symbol.rest, 9) IN IF ~cusip.ok THEN Fail ELSE
    LET bsym == ReadBytes(cusip.rest, 12) IN IF ~bsym.ok THEN Fail ELSE
    LET subProductType == ReadBytes(bsym.rest, 5) IN IF ~subProductType.ok THEN Fail ELSE
    Ok([ symbol         |-> symbol.value,
         cusip          |-> cusip.value,
         bsym           |-> bsym.value,
         subProductType |-> subProductType.value ], subProductType.rest)

ZeroLabel5 ==
    [ symbol         |-> [i \in 1 .. 14 |-> 0],
      cusip          |-> [i \in 1 .. 9 |-> 0],
      bsym           |-> [i \in 1 .. 12 |-> 0],
      subProductType |-> [i \in 1 .. 5 |-> 0] ]

(* Label at zero, then each field in turn at the values it is checked at *)
CheckedLabel5 ==
    { ZeroLabel5 }
        \cup { [ZeroLabel5 EXCEPT !.symbol = one] : one \in Sample(14) }
        \cup { [ZeroLabel5 EXCEPT !.cusip = one] : one \in Sample(9) }
        \cup { [ZeroLabel5 EXCEPT !.bsym = one] : one \in Sample(12) }
        \cup { [ZeroLabel5 EXCEPT !.subProductType = one] : one \in Sample(5) }

(***************************************************************************)
(* Action Datetime: 14 bytes                                               *)
(***************************************************************************)

ActionDatetime ==
    [ year   : Sample(4),
      month  : Sample(2),
      day    : Sample(2),
      hour   : Sample(2),
      minute : Sample(2),
      second : Sample(2) ]

EncodeActionDatetime(message) ==
    message.year
        \o message.month
        \o message.day
        \o message.hour
        \o message.minute
        \o message.second

DecodeActionDatetime(bytes) ==
    LET year == ReadBytes(bytes, 4) IN IF ~year.ok THEN Fail ELSE
    LET month == ReadBytes(year.rest, 2) IN IF ~month.ok THEN Fail ELSE
    LET day == ReadBytes(month.rest, 2) IN IF ~day.ok THEN Fail ELSE
    LET hour == ReadBytes(day.rest, 2) IN IF ~hour.ok THEN Fail ELSE
    LET minute == ReadBytes(hour.rest, 2) IN IF ~minute.ok THEN Fail ELSE
    LET second == ReadBytes(minute.rest, 2) IN IF ~second.ok THEN Fail ELSE
    Ok([ year   |-> year.value,
         month  |-> month.value,
         day    |-> day.value,
         hour   |-> hour.value,
         minute |-> minute.value,
         second |-> second.value ], second.rest)

ZeroActionDatetime ==
    [ year   |-> [i \in 1 .. 4 |-> 0],
      month  |-> [i \in 1 .. 2 |-> 0],
      day    |-> [i \in 1 .. 2 |-> 0],
      hour   |-> [i \in 1 .. 2 |-> 0],
      minute |-> [i \in 1 .. 2 |-> 0],
      second |-> [i \in 1 .. 2 |-> 0] ]

(* Action Datetime at zero, then each field in turn at the values it is checked at *)
CheckedActionDatetime ==
    { ZeroActionDatetime }
        \cup { [ZeroActionDatetime EXCEPT !.year = one] : one \in Sample(4) }
        \cup { [ZeroActionDatetime EXCEPT !.month = one] : one \in Sample(2) }
        \cup { [ZeroActionDatetime EXCEPT !.day = one] : one \in Sample(2) }
        \cup { [ZeroActionDatetime EXCEPT !.hour = one] : one \in Sample(2) }
        \cup { [ZeroActionDatetime EXCEPT !.minute = one] : one \in Sample(2) }
        \cup { [ZeroActionDatetime EXCEPT !.second = one] : one \in Sample(2) }

(***************************************************************************)
(* Trading Halt Message: 111 bytes                                         *)
(***************************************************************************)

TradingHaltMessage ==
    [ messageHeader  : MessageHeader9,
      label          : Label5,
      issuer         : Sample(30),
      action         : Sample(1),
      actionDatetime : ActionDatetime,
      haltReason     : Sample(4) ]

EncodeTradingHaltMessage(message) ==
    EncodeMessageHeader9(message.messageHeader)
        \o EncodeLabel5(message.label)
        \o message.issuer
        \o message.action
        \o EncodeActionDatetime(message.actionDatetime)
        \o message.haltReason

DecodeTradingHaltMessage(bytes) ==
    LET messageHeader == DecodeMessageHeader9(bytes) IN IF ~messageHeader.ok THEN Fail ELSE
    LET label == DecodeLabel5(messageHeader.rest) IN IF ~label.ok THEN Fail ELSE
    LET issuer == ReadBytes(label.rest, 30) IN IF ~issuer.ok THEN Fail ELSE
    LET action == ReadBytes(issuer.rest, 1) IN IF ~action.ok THEN Fail ELSE
    LET actionDatetime == DecodeActionDatetime(action.rest) IN IF ~actionDatetime.ok THEN Fail ELSE
    LET haltReason == ReadBytes(actionDatetime.rest, 4) IN IF ~haltReason.ok THEN Fail ELSE
    Ok([ messageHeader  |-> messageHeader.value,
         label          |-> label.value,
         issuer         |-> issuer.value,
         action         |-> action.value,
         actionDatetime |-> actionDatetime.value,
         haltReason     |-> haltReason.value ], haltReason.rest)

ZeroTradingHaltMessage ==
    [ messageHeader  |-> ZeroMessageHeader9,
      label          |-> ZeroLabel5,
      issuer         |-> [i \in 1 .. 30 |-> 0],
      action         |-> [i \in 1 .. 1 |-> 0],
      actionDatetime |-> ZeroActionDatetime,
      haltReason     |-> [i \in 1 .. 4 |-> 0] ]

(* Trading Halt Message at zero, then each field in turn at the values it is checked at *)
CheckedTradingHaltMessage ==
    { ZeroTradingHaltMessage }
        \cup { [ZeroTradingHaltMessage EXCEPT !.messageHeader = one] : one \in CheckedMessageHeader9 }
        \cup { [ZeroTradingHaltMessage EXCEPT !.label = one] : one \in CheckedLabel5 }
        \cup { [ZeroTradingHaltMessage EXCEPT !.issuer = one] : one \in Sample(30) }
        \cup { [ZeroTradingHaltMessage EXCEPT !.action = one] : one \in Sample(1) }
        \cup { [ZeroTradingHaltMessage EXCEPT !.actionDatetime = one] : one \in CheckedActionDatetime }
        \cup { [ZeroTradingHaltMessage EXCEPT !.haltReason = one] : one \in Sample(4) }

(***************************************************************************)
(* Datetime: 14 bytes                                                      *)
(***************************************************************************)

Datetime10 ==
    [ year   : Sample(4),
      month  : Sample(2),
      day    : Sample(2),
      hour   : Sample(2),
      minute : Sample(2),
      second : Sample(2) ]

EncodeDatetime10(message) ==
    message.year
        \o message.month
        \o message.day
        \o message.hour
        \o message.minute
        \o message.second

DecodeDatetime10(bytes) ==
    LET year == ReadBytes(bytes, 4) IN IF ~year.ok THEN Fail ELSE
    LET month == ReadBytes(year.rest, 2) IN IF ~month.ok THEN Fail ELSE
    LET day == ReadBytes(month.rest, 2) IN IF ~day.ok THEN Fail ELSE
    LET hour == ReadBytes(day.rest, 2) IN IF ~hour.ok THEN Fail ELSE
    LET minute == ReadBytes(hour.rest, 2) IN IF ~minute.ok THEN Fail ELSE
    LET second == ReadBytes(minute.rest, 2) IN IF ~second.ok THEN Fail ELSE
    Ok([ year   |-> year.value,
         month  |-> month.value,
         day    |-> day.value,
         hour   |-> hour.value,
         minute |-> minute.value,
         second |-> second.value ], second.rest)

ZeroDatetime10 ==
    [ year   |-> [i \in 1 .. 4 |-> 0],
      month  |-> [i \in 1 .. 2 |-> 0],
      day    |-> [i \in 1 .. 2 |-> 0],
      hour   |-> [i \in 1 .. 2 |-> 0],
      minute |-> [i \in 1 .. 2 |-> 0],
      second |-> [i \in 1 .. 2 |-> 0] ]

(* Datetime at zero, then each field in turn at the values it is checked at *)
CheckedDatetime10 ==
    { ZeroDatetime10 }
        \cup { [ZeroDatetime10 EXCEPT !.year = one] : one \in Sample(4) }
        \cup { [ZeroDatetime10 EXCEPT !.month = one] : one \in Sample(2) }
        \cup { [ZeroDatetime10 EXCEPT !.day = one] : one \in Sample(2) }
        \cup { [ZeroDatetime10 EXCEPT !.hour = one] : one \in Sample(2) }
        \cup { [ZeroDatetime10 EXCEPT !.minute = one] : one \in Sample(2) }
        \cup { [ZeroDatetime10 EXCEPT !.second = one] : one \in Sample(2) }

(***************************************************************************)
(* Message Header: 22 bytes                                                *)
(***************************************************************************)

MessageHeader10 ==
    [ tradeIdentifier          : Sample(7),
      marketCenterOriginatorId : Sample(1),
      datetime                 : Datetime10 ]

EncodeMessageHeader10(message) ==
    message.tradeIdentifier
        \o message.marketCenterOriginatorId
        \o EncodeDatetime10(message.datetime)

DecodeMessageHeader10(bytes) ==
    LET tradeIdentifier == ReadBytes(bytes, 7) IN IF ~tradeIdentifier.ok THEN Fail ELSE
    LET marketCenterOriginatorId == ReadBytes(tradeIdentifier.rest, 1) IN IF ~marketCenterOriginatorId.ok THEN Fail ELSE
    LET datetime == DecodeDatetime10(marketCenterOriginatorId.rest) IN IF ~datetime.ok THEN Fail ELSE
    Ok([ tradeIdentifier          |-> tradeIdentifier.value,
         marketCenterOriginatorId |-> marketCenterOriginatorId.value,
         datetime                 |-> datetime.value ], datetime.rest)

ZeroMessageHeader10 ==
    [ tradeIdentifier          |-> [i \in 1 .. 7 |-> 0],
      marketCenterOriginatorId |-> [i \in 1 .. 1 |-> 0],
      datetime                 |-> ZeroDatetime10 ]

(* Message Header at zero, then each field in turn at the values it is checked at *)
CheckedMessageHeader10 ==
    { ZeroMessageHeader10 }
        \cup { [ZeroMessageHeader10 EXCEPT !.tradeIdentifier = one] : one \in Sample(7) }
        \cup { [ZeroMessageHeader10 EXCEPT !.marketCenterOriginatorId = one] : one \in Sample(1) }
        \cup { [ZeroMessageHeader10 EXCEPT !.datetime = one] : one \in CheckedDatetime10 }

(***************************************************************************)
(* General Administrative Message                                          *)
(***************************************************************************)

GeneralAdministrativeMessage ==
    [ messageHeader : MessageHeader10,
      text          : SampleBytes ]

EncodeGeneralAdministrativeMessage(message) ==
    EncodeMessageHeader10(message.messageHeader)
        \o message.text

DecodeGeneralAdministrativeMessage(bytes) ==
    LET messageHeader == DecodeMessageHeader10(bytes) IN IF ~messageHeader.ok THEN Fail ELSE
    LET text == Ok(messageHeader.rest, << >>) IN IF ~text.ok THEN Fail ELSE
    Ok([ messageHeader |-> messageHeader.value,
         text          |-> text.value ], text.rest)

ZeroGeneralAdministrativeMessage ==
    [ messageHeader |-> ZeroMessageHeader10,
      text          |-> << >> ]

(* General Administrative Message at zero, then each field in turn at the values it is checked at *)
CheckedGeneralAdministrativeMessage ==
    { ZeroGeneralAdministrativeMessage }
        \cup { [ZeroGeneralAdministrativeMessage EXCEPT !.messageHeader = one] : one \in CheckedMessageHeader10 }
        \cup { [ZeroGeneralAdministrativeMessage EXCEPT !.text = one] : one \in SampleBytes }

(***************************************************************************)
(* Administrative Message Payload, selected by Administrative Message Type *)
(***************************************************************************)

DailyTradeSummaryMessageCode == 69  \* "E"
MbsDailyTradeSummaryMessageCode == 70  \* "F"
TradingHaltMessageCode == 72  \* "H"
GeneralAdministrativeMessageCode == 65  \* "A"

AdministrativeMessagePayload ==
    [ tag : {DailyTradeSummaryMessageCode}, body : DailyTradeSummaryMessage ]
        \cup [ tag : {MbsDailyTradeSummaryMessageCode}, body : MbsDailyTradeSummaryMessage ]
        \cup [ tag : {TradingHaltMessageCode}, body : TradingHaltMessage ]
        \cup [ tag : {GeneralAdministrativeMessageCode}, body : GeneralAdministrativeMessage ]

EncodeAdministrativeMessagePayload(message) ==
    CASE message.tag = DailyTradeSummaryMessageCode -> EncodeDailyTradeSummaryMessage(message.body)
      [] message.tag = MbsDailyTradeSummaryMessageCode -> EncodeMbsDailyTradeSummaryMessage(message.body)
      [] message.tag = TradingHaltMessageCode -> EncodeTradingHaltMessage(message.body)
      [] message.tag = GeneralAdministrativeMessageCode -> EncodeGeneralAdministrativeMessage(message.body)

DecodeAdministrativeMessagePayload(tag, bytes) ==
    LET read ==
            CASE tag = DailyTradeSummaryMessageCode -> DecodeDailyTradeSummaryMessage(bytes)
              [] tag = MbsDailyTradeSummaryMessageCode -> DecodeMbsDailyTradeSummaryMessage(bytes)
              [] tag = TradingHaltMessageCode -> DecodeTradingHaltMessage(bytes)
              [] tag = GeneralAdministrativeMessageCode -> DecodeGeneralAdministrativeMessage(bytes)
              [] OTHER -> Fail
    IN  IF ~read.ok THEN Fail ELSE Ok([tag |-> tag, body |-> read.value], read.rest)

ZeroAdministrativeMessagePayload == [tag |-> DailyTradeSummaryMessageCode, body |-> ZeroDailyTradeSummaryMessage]

(* Each Administrative Message Payload in turn, at the values the message it names is checked at *)
CheckedAdministrativeMessagePayload ==
    { [tag |-> DailyTradeSummaryMessageCode, body |-> one] : one \in CheckedDailyTradeSummaryMessage }
        \cup { [tag |-> MbsDailyTradeSummaryMessageCode, body |-> one] : one \in CheckedMbsDailyTradeSummaryMessage }
        \cup { [tag |-> TradingHaltMessageCode, body |-> one] : one \in CheckedTradingHaltMessage }
        \cup { [tag |-> GeneralAdministrativeMessageCode, body |-> one] : one \in CheckedGeneralAdministrativeMessage }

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
(* Datetime: 14 bytes                                                      *)
(***************************************************************************)

Datetime11 ==
    [ year   : Sample(4),
      month  : Sample(2),
      day    : Sample(2),
      hour   : Sample(2),
      minute : Sample(2),
      second : Sample(2) ]

EncodeDatetime11(message) ==
    message.year
        \o message.month
        \o message.day
        \o message.hour
        \o message.minute
        \o message.second

DecodeDatetime11(bytes) ==
    LET year == ReadBytes(bytes, 4) IN IF ~year.ok THEN Fail ELSE
    LET month == ReadBytes(year.rest, 2) IN IF ~month.ok THEN Fail ELSE
    LET day == ReadBytes(month.rest, 2) IN IF ~day.ok THEN Fail ELSE
    LET hour == ReadBytes(day.rest, 2) IN IF ~hour.ok THEN Fail ELSE
    LET minute == ReadBytes(hour.rest, 2) IN IF ~minute.ok THEN Fail ELSE
    LET second == ReadBytes(minute.rest, 2) IN IF ~second.ok THEN Fail ELSE
    Ok([ year   |-> year.value,
         month  |-> month.value,
         day    |-> day.value,
         hour   |-> hour.value,
         minute |-> minute.value,
         second |-> second.value ], second.rest)

ZeroDatetime11 ==
    [ year   |-> [i \in 1 .. 4 |-> 0],
      month  |-> [i \in 1 .. 2 |-> 0],
      day    |-> [i \in 1 .. 2 |-> 0],
      hour   |-> [i \in 1 .. 2 |-> 0],
      minute |-> [i \in 1 .. 2 |-> 0],
      second |-> [i \in 1 .. 2 |-> 0] ]

(* Datetime at zero, then each field in turn at the values it is checked at *)
CheckedDatetime11 ==
    { ZeroDatetime11 }
        \cup { [ZeroDatetime11 EXCEPT !.year = one] : one \in Sample(4) }
        \cup { [ZeroDatetime11 EXCEPT !.month = one] : one \in Sample(2) }
        \cup { [ZeroDatetime11 EXCEPT !.day = one] : one \in Sample(2) }
        \cup { [ZeroDatetime11 EXCEPT !.hour = one] : one \in Sample(2) }
        \cup { [ZeroDatetime11 EXCEPT !.minute = one] : one \in Sample(2) }
        \cup { [ZeroDatetime11 EXCEPT !.second = one] : one \in Sample(2) }

(***************************************************************************)
(* Message Header: 22 bytes                                                *)
(***************************************************************************)

MessageHeader11 ==
    [ tradeIdentifier          : Sample(7),
      marketCenterOriginatorId : Sample(1),
      datetime                 : Datetime11 ]

EncodeMessageHeader11(message) ==
    message.tradeIdentifier
        \o message.marketCenterOriginatorId
        \o EncodeDatetime11(message.datetime)

DecodeMessageHeader11(bytes) ==
    LET tradeIdentifier == ReadBytes(bytes, 7) IN IF ~tradeIdentifier.ok THEN Fail ELSE
    LET marketCenterOriginatorId == ReadBytes(tradeIdentifier.rest, 1) IN IF ~marketCenterOriginatorId.ok THEN Fail ELSE
    LET datetime == DecodeDatetime11(marketCenterOriginatorId.rest) IN IF ~datetime.ok THEN Fail ELSE
    Ok([ tradeIdentifier          |-> tradeIdentifier.value,
         marketCenterOriginatorId |-> marketCenterOriginatorId.value,
         datetime                 |-> datetime.value ], datetime.rest)

ZeroMessageHeader11 ==
    [ tradeIdentifier          |-> [i \in 1 .. 7 |-> 0],
      marketCenterOriginatorId |-> [i \in 1 .. 1 |-> 0],
      datetime                 |-> ZeroDatetime11 ]

(* Message Header at zero, then each field in turn at the values it is checked at *)
CheckedMessageHeader11 ==
    { ZeroMessageHeader11 }
        \cup { [ZeroMessageHeader11 EXCEPT !.tradeIdentifier = one] : one \in Sample(7) }
        \cup { [ZeroMessageHeader11 EXCEPT !.marketCenterOriginatorId = one] : one \in Sample(1) }
        \cup { [ZeroMessageHeader11 EXCEPT !.datetime = one] : one \in CheckedDatetime11 }

(***************************************************************************)
(* Start Of Day Message: 22 bytes                                          *)
(***************************************************************************)

StartOfDayMessage ==
    [ messageHeader : MessageHeader11 ]

EncodeStartOfDayMessage(message) ==
    EncodeMessageHeader11(message.messageHeader)

DecodeStartOfDayMessage(bytes) ==
    LET messageHeader == DecodeMessageHeader11(bytes) IN IF ~messageHeader.ok THEN Fail ELSE
    Ok([ messageHeader |-> messageHeader.value ], messageHeader.rest)

ZeroStartOfDayMessage ==
    [ messageHeader |-> ZeroMessageHeader11 ]

(* Start Of Day Message at zero, then each field in turn at the values it is checked at *)
CheckedStartOfDayMessage ==
    { ZeroStartOfDayMessage }
        \cup { [ZeroStartOfDayMessage EXCEPT !.messageHeader = one] : one \in CheckedMessageHeader11 }

(***************************************************************************)
(* Datetime: 14 bytes                                                      *)
(***************************************************************************)

Datetime12 ==
    [ year   : Sample(4),
      month  : Sample(2),
      day    : Sample(2),
      hour   : Sample(2),
      minute : Sample(2),
      second : Sample(2) ]

EncodeDatetime12(message) ==
    message.year
        \o message.month
        \o message.day
        \o message.hour
        \o message.minute
        \o message.second

DecodeDatetime12(bytes) ==
    LET year == ReadBytes(bytes, 4) IN IF ~year.ok THEN Fail ELSE
    LET month == ReadBytes(year.rest, 2) IN IF ~month.ok THEN Fail ELSE
    LET day == ReadBytes(month.rest, 2) IN IF ~day.ok THEN Fail ELSE
    LET hour == ReadBytes(day.rest, 2) IN IF ~hour.ok THEN Fail ELSE
    LET minute == ReadBytes(hour.rest, 2) IN IF ~minute.ok THEN Fail ELSE
    LET second == ReadBytes(minute.rest, 2) IN IF ~second.ok THEN Fail ELSE
    Ok([ year   |-> year.value,
         month  |-> month.value,
         day    |-> day.value,
         hour   |-> hour.value,
         minute |-> minute.value,
         second |-> second.value ], second.rest)

ZeroDatetime12 ==
    [ year   |-> [i \in 1 .. 4 |-> 0],
      month  |-> [i \in 1 .. 2 |-> 0],
      day    |-> [i \in 1 .. 2 |-> 0],
      hour   |-> [i \in 1 .. 2 |-> 0],
      minute |-> [i \in 1 .. 2 |-> 0],
      second |-> [i \in 1 .. 2 |-> 0] ]

(* Datetime at zero, then each field in turn at the values it is checked at *)
CheckedDatetime12 ==
    { ZeroDatetime12 }
        \cup { [ZeroDatetime12 EXCEPT !.year = one] : one \in Sample(4) }
        \cup { [ZeroDatetime12 EXCEPT !.month = one] : one \in Sample(2) }
        \cup { [ZeroDatetime12 EXCEPT !.day = one] : one \in Sample(2) }
        \cup { [ZeroDatetime12 EXCEPT !.hour = one] : one \in Sample(2) }
        \cup { [ZeroDatetime12 EXCEPT !.minute = one] : one \in Sample(2) }
        \cup { [ZeroDatetime12 EXCEPT !.second = one] : one \in Sample(2) }

(***************************************************************************)
(* Message Header: 22 bytes                                                *)
(***************************************************************************)

MessageHeader12 ==
    [ tradeIdentifier          : Sample(7),
      marketCenterOriginatorId : Sample(1),
      datetime                 : Datetime12 ]

EncodeMessageHeader12(message) ==
    message.tradeIdentifier
        \o message.marketCenterOriginatorId
        \o EncodeDatetime12(message.datetime)

DecodeMessageHeader12(bytes) ==
    LET tradeIdentifier == ReadBytes(bytes, 7) IN IF ~tradeIdentifier.ok THEN Fail ELSE
    LET marketCenterOriginatorId == ReadBytes(tradeIdentifier.rest, 1) IN IF ~marketCenterOriginatorId.ok THEN Fail ELSE
    LET datetime == DecodeDatetime12(marketCenterOriginatorId.rest) IN IF ~datetime.ok THEN Fail ELSE
    Ok([ tradeIdentifier          |-> tradeIdentifier.value,
         marketCenterOriginatorId |-> marketCenterOriginatorId.value,
         datetime                 |-> datetime.value ], datetime.rest)

ZeroMessageHeader12 ==
    [ tradeIdentifier          |-> [i \in 1 .. 7 |-> 0],
      marketCenterOriginatorId |-> [i \in 1 .. 1 |-> 0],
      datetime                 |-> ZeroDatetime12 ]

(* Message Header at zero, then each field in turn at the values it is checked at *)
CheckedMessageHeader12 ==
    { ZeroMessageHeader12 }
        \cup { [ZeroMessageHeader12 EXCEPT !.tradeIdentifier = one] : one \in Sample(7) }
        \cup { [ZeroMessageHeader12 EXCEPT !.marketCenterOriginatorId = one] : one \in Sample(1) }
        \cup { [ZeroMessageHeader12 EXCEPT !.datetime = one] : one \in CheckedDatetime12 }

(***************************************************************************)
(* End Of Day Message: 22 bytes                                            *)
(***************************************************************************)

EndOfDayMessage ==
    [ messageHeader : MessageHeader12 ]

EncodeEndOfDayMessage(message) ==
    EncodeMessageHeader12(message.messageHeader)

DecodeEndOfDayMessage(bytes) ==
    LET messageHeader == DecodeMessageHeader12(bytes) IN IF ~messageHeader.ok THEN Fail ELSE
    Ok([ messageHeader |-> messageHeader.value ], messageHeader.rest)

ZeroEndOfDayMessage ==
    [ messageHeader |-> ZeroMessageHeader12 ]

(* End Of Day Message at zero, then each field in turn at the values it is checked at *)
CheckedEndOfDayMessage ==
    { ZeroEndOfDayMessage }
        \cup { [ZeroEndOfDayMessage EXCEPT !.messageHeader = one] : one \in CheckedMessageHeader12 }

(***************************************************************************)
(* Datetime: 14 bytes                                                      *)
(***************************************************************************)

Datetime13 ==
    [ year   : Sample(4),
      month  : Sample(2),
      day    : Sample(2),
      hour   : Sample(2),
      minute : Sample(2),
      second : Sample(2) ]

EncodeDatetime13(message) ==
    message.year
        \o message.month
        \o message.day
        \o message.hour
        \o message.minute
        \o message.second

DecodeDatetime13(bytes) ==
    LET year == ReadBytes(bytes, 4) IN IF ~year.ok THEN Fail ELSE
    LET month == ReadBytes(year.rest, 2) IN IF ~month.ok THEN Fail ELSE
    LET day == ReadBytes(month.rest, 2) IN IF ~day.ok THEN Fail ELSE
    LET hour == ReadBytes(day.rest, 2) IN IF ~hour.ok THEN Fail ELSE
    LET minute == ReadBytes(hour.rest, 2) IN IF ~minute.ok THEN Fail ELSE
    LET second == ReadBytes(minute.rest, 2) IN IF ~second.ok THEN Fail ELSE
    Ok([ year   |-> year.value,
         month  |-> month.value,
         day    |-> day.value,
         hour   |-> hour.value,
         minute |-> minute.value,
         second |-> second.value ], second.rest)

ZeroDatetime13 ==
    [ year   |-> [i \in 1 .. 4 |-> 0],
      month  |-> [i \in 1 .. 2 |-> 0],
      day    |-> [i \in 1 .. 2 |-> 0],
      hour   |-> [i \in 1 .. 2 |-> 0],
      minute |-> [i \in 1 .. 2 |-> 0],
      second |-> [i \in 1 .. 2 |-> 0] ]

(* Datetime at zero, then each field in turn at the values it is checked at *)
CheckedDatetime13 ==
    { ZeroDatetime13 }
        \cup { [ZeroDatetime13 EXCEPT !.year = one] : one \in Sample(4) }
        \cup { [ZeroDatetime13 EXCEPT !.month = one] : one \in Sample(2) }
        \cup { [ZeroDatetime13 EXCEPT !.day = one] : one \in Sample(2) }
        \cup { [ZeroDatetime13 EXCEPT !.hour = one] : one \in Sample(2) }
        \cup { [ZeroDatetime13 EXCEPT !.minute = one] : one \in Sample(2) }
        \cup { [ZeroDatetime13 EXCEPT !.second = one] : one \in Sample(2) }

(***************************************************************************)
(* Message Header: 22 bytes                                                *)
(***************************************************************************)

MessageHeader13 ==
    [ tradeIdentifier          : Sample(7),
      marketCenterOriginatorId : Sample(1),
      datetime                 : Datetime13 ]

EncodeMessageHeader13(message) ==
    message.tradeIdentifier
        \o message.marketCenterOriginatorId
        \o EncodeDatetime13(message.datetime)

DecodeMessageHeader13(bytes) ==
    LET tradeIdentifier == ReadBytes(bytes, 7) IN IF ~tradeIdentifier.ok THEN Fail ELSE
    LET marketCenterOriginatorId == ReadBytes(tradeIdentifier.rest, 1) IN IF ~marketCenterOriginatorId.ok THEN Fail ELSE
    LET datetime == DecodeDatetime13(marketCenterOriginatorId.rest) IN IF ~datetime.ok THEN Fail ELSE
    Ok([ tradeIdentifier          |-> tradeIdentifier.value,
         marketCenterOriginatorId |-> marketCenterOriginatorId.value,
         datetime                 |-> datetime.value ], datetime.rest)

ZeroMessageHeader13 ==
    [ tradeIdentifier          |-> [i \in 1 .. 7 |-> 0],
      marketCenterOriginatorId |-> [i \in 1 .. 1 |-> 0],
      datetime                 |-> ZeroDatetime13 ]

(* Message Header at zero, then each field in turn at the values it is checked at *)
CheckedMessageHeader13 ==
    { ZeroMessageHeader13 }
        \cup { [ZeroMessageHeader13 EXCEPT !.tradeIdentifier = one] : one \in Sample(7) }
        \cup { [ZeroMessageHeader13 EXCEPT !.marketCenterOriginatorId = one] : one \in Sample(1) }
        \cup { [ZeroMessageHeader13 EXCEPT !.datetime = one] : one \in CheckedDatetime13 }

(***************************************************************************)
(* Market Session Open Message: 22 bytes                                   *)
(***************************************************************************)

MarketSessionOpenMessage ==
    [ messageHeader : MessageHeader13 ]

EncodeMarketSessionOpenMessage(message) ==
    EncodeMessageHeader13(message.messageHeader)

DecodeMarketSessionOpenMessage(bytes) ==
    LET messageHeader == DecodeMessageHeader13(bytes) IN IF ~messageHeader.ok THEN Fail ELSE
    Ok([ messageHeader |-> messageHeader.value ], messageHeader.rest)

ZeroMarketSessionOpenMessage ==
    [ messageHeader |-> ZeroMessageHeader13 ]

(* Market Session Open Message at zero, then each field in turn at the values it is checked at *)
CheckedMarketSessionOpenMessage ==
    { ZeroMarketSessionOpenMessage }
        \cup { [ZeroMarketSessionOpenMessage EXCEPT !.messageHeader = one] : one \in CheckedMessageHeader13 }

(***************************************************************************)
(* Datetime: 14 bytes                                                      *)
(***************************************************************************)

Datetime14 ==
    [ year   : Sample(4),
      month  : Sample(2),
      day    : Sample(2),
      hour   : Sample(2),
      minute : Sample(2),
      second : Sample(2) ]

EncodeDatetime14(message) ==
    message.year
        \o message.month
        \o message.day
        \o message.hour
        \o message.minute
        \o message.second

DecodeDatetime14(bytes) ==
    LET year == ReadBytes(bytes, 4) IN IF ~year.ok THEN Fail ELSE
    LET month == ReadBytes(year.rest, 2) IN IF ~month.ok THEN Fail ELSE
    LET day == ReadBytes(month.rest, 2) IN IF ~day.ok THEN Fail ELSE
    LET hour == ReadBytes(day.rest, 2) IN IF ~hour.ok THEN Fail ELSE
    LET minute == ReadBytes(hour.rest, 2) IN IF ~minute.ok THEN Fail ELSE
    LET second == ReadBytes(minute.rest, 2) IN IF ~second.ok THEN Fail ELSE
    Ok([ year   |-> year.value,
         month  |-> month.value,
         day    |-> day.value,
         hour   |-> hour.value,
         minute |-> minute.value,
         second |-> second.value ], second.rest)

ZeroDatetime14 ==
    [ year   |-> [i \in 1 .. 4 |-> 0],
      month  |-> [i \in 1 .. 2 |-> 0],
      day    |-> [i \in 1 .. 2 |-> 0],
      hour   |-> [i \in 1 .. 2 |-> 0],
      minute |-> [i \in 1 .. 2 |-> 0],
      second |-> [i \in 1 .. 2 |-> 0] ]

(* Datetime at zero, then each field in turn at the values it is checked at *)
CheckedDatetime14 ==
    { ZeroDatetime14 }
        \cup { [ZeroDatetime14 EXCEPT !.year = one] : one \in Sample(4) }
        \cup { [ZeroDatetime14 EXCEPT !.month = one] : one \in Sample(2) }
        \cup { [ZeroDatetime14 EXCEPT !.day = one] : one \in Sample(2) }
        \cup { [ZeroDatetime14 EXCEPT !.hour = one] : one \in Sample(2) }
        \cup { [ZeroDatetime14 EXCEPT !.minute = one] : one \in Sample(2) }
        \cup { [ZeroDatetime14 EXCEPT !.second = one] : one \in Sample(2) }

(***************************************************************************)
(* Message Header: 22 bytes                                                *)
(***************************************************************************)

MessageHeader14 ==
    [ tradeIdentifier          : Sample(7),
      marketCenterOriginatorId : Sample(1),
      datetime                 : Datetime14 ]

EncodeMessageHeader14(message) ==
    message.tradeIdentifier
        \o message.marketCenterOriginatorId
        \o EncodeDatetime14(message.datetime)

DecodeMessageHeader14(bytes) ==
    LET tradeIdentifier == ReadBytes(bytes, 7) IN IF ~tradeIdentifier.ok THEN Fail ELSE
    LET marketCenterOriginatorId == ReadBytes(tradeIdentifier.rest, 1) IN IF ~marketCenterOriginatorId.ok THEN Fail ELSE
    LET datetime == DecodeDatetime14(marketCenterOriginatorId.rest) IN IF ~datetime.ok THEN Fail ELSE
    Ok([ tradeIdentifier          |-> tradeIdentifier.value,
         marketCenterOriginatorId |-> marketCenterOriginatorId.value,
         datetime                 |-> datetime.value ], datetime.rest)

ZeroMessageHeader14 ==
    [ tradeIdentifier          |-> [i \in 1 .. 7 |-> 0],
      marketCenterOriginatorId |-> [i \in 1 .. 1 |-> 0],
      datetime                 |-> ZeroDatetime14 ]

(* Message Header at zero, then each field in turn at the values it is checked at *)
CheckedMessageHeader14 ==
    { ZeroMessageHeader14 }
        \cup { [ZeroMessageHeader14 EXCEPT !.tradeIdentifier = one] : one \in Sample(7) }
        \cup { [ZeroMessageHeader14 EXCEPT !.marketCenterOriginatorId = one] : one \in Sample(1) }
        \cup { [ZeroMessageHeader14 EXCEPT !.datetime = one] : one \in CheckedDatetime14 }

(***************************************************************************)
(* Market Session Close Message: 22 bytes                                  *)
(***************************************************************************)

MarketSessionCloseMessage ==
    [ messageHeader : MessageHeader14 ]

EncodeMarketSessionCloseMessage(message) ==
    EncodeMessageHeader14(message.messageHeader)

DecodeMarketSessionCloseMessage(bytes) ==
    LET messageHeader == DecodeMessageHeader14(bytes) IN IF ~messageHeader.ok THEN Fail ELSE
    Ok([ messageHeader |-> messageHeader.value ], messageHeader.rest)

ZeroMarketSessionCloseMessage ==
    [ messageHeader |-> ZeroMessageHeader14 ]

(* Market Session Close Message at zero, then each field in turn at the values it is checked at *)
CheckedMarketSessionCloseMessage ==
    { ZeroMarketSessionCloseMessage }
        \cup { [ZeroMarketSessionCloseMessage EXCEPT !.messageHeader = one] : one \in CheckedMessageHeader14 }

(***************************************************************************)
(* Datetime: 14 bytes                                                      *)
(***************************************************************************)

Datetime15 ==
    [ year   : Sample(4),
      month  : Sample(2),
      day    : Sample(2),
      hour   : Sample(2),
      minute : Sample(2),
      second : Sample(2) ]

EncodeDatetime15(message) ==
    message.year
        \o message.month
        \o message.day
        \o message.hour
        \o message.minute
        \o message.second

DecodeDatetime15(bytes) ==
    LET year == ReadBytes(bytes, 4) IN IF ~year.ok THEN Fail ELSE
    LET month == ReadBytes(year.rest, 2) IN IF ~month.ok THEN Fail ELSE
    LET day == ReadBytes(month.rest, 2) IN IF ~day.ok THEN Fail ELSE
    LET hour == ReadBytes(day.rest, 2) IN IF ~hour.ok THEN Fail ELSE
    LET minute == ReadBytes(hour.rest, 2) IN IF ~minute.ok THEN Fail ELSE
    LET second == ReadBytes(minute.rest, 2) IN IF ~second.ok THEN Fail ELSE
    Ok([ year   |-> year.value,
         month  |-> month.value,
         day    |-> day.value,
         hour   |-> hour.value,
         minute |-> minute.value,
         second |-> second.value ], second.rest)

ZeroDatetime15 ==
    [ year   |-> [i \in 1 .. 4 |-> 0],
      month  |-> [i \in 1 .. 2 |-> 0],
      day    |-> [i \in 1 .. 2 |-> 0],
      hour   |-> [i \in 1 .. 2 |-> 0],
      minute |-> [i \in 1 .. 2 |-> 0],
      second |-> [i \in 1 .. 2 |-> 0] ]

(* Datetime at zero, then each field in turn at the values it is checked at *)
CheckedDatetime15 ==
    { ZeroDatetime15 }
        \cup { [ZeroDatetime15 EXCEPT !.year = one] : one \in Sample(4) }
        \cup { [ZeroDatetime15 EXCEPT !.month = one] : one \in Sample(2) }
        \cup { [ZeroDatetime15 EXCEPT !.day = one] : one \in Sample(2) }
        \cup { [ZeroDatetime15 EXCEPT !.hour = one] : one \in Sample(2) }
        \cup { [ZeroDatetime15 EXCEPT !.minute = one] : one \in Sample(2) }
        \cup { [ZeroDatetime15 EXCEPT !.second = one] : one \in Sample(2) }

(***************************************************************************)
(* Message Header: 22 bytes                                                *)
(***************************************************************************)

MessageHeader15 ==
    [ tradeIdentifier          : Sample(7),
      marketCenterOriginatorId : Sample(1),
      datetime                 : Datetime15 ]

EncodeMessageHeader15(message) ==
    message.tradeIdentifier
        \o message.marketCenterOriginatorId
        \o EncodeDatetime15(message.datetime)

DecodeMessageHeader15(bytes) ==
    LET tradeIdentifier == ReadBytes(bytes, 7) IN IF ~tradeIdentifier.ok THEN Fail ELSE
    LET marketCenterOriginatorId == ReadBytes(tradeIdentifier.rest, 1) IN IF ~marketCenterOriginatorId.ok THEN Fail ELSE
    LET datetime == DecodeDatetime15(marketCenterOriginatorId.rest) IN IF ~datetime.ok THEN Fail ELSE
    Ok([ tradeIdentifier          |-> tradeIdentifier.value,
         marketCenterOriginatorId |-> marketCenterOriginatorId.value,
         datetime                 |-> datetime.value ], datetime.rest)

ZeroMessageHeader15 ==
    [ tradeIdentifier          |-> [i \in 1 .. 7 |-> 0],
      marketCenterOriginatorId |-> [i \in 1 .. 1 |-> 0],
      datetime                 |-> ZeroDatetime15 ]

(* Message Header at zero, then each field in turn at the values it is checked at *)
CheckedMessageHeader15 ==
    { ZeroMessageHeader15 }
        \cup { [ZeroMessageHeader15 EXCEPT !.tradeIdentifier = one] : one \in Sample(7) }
        \cup { [ZeroMessageHeader15 EXCEPT !.marketCenterOriginatorId = one] : one \in Sample(1) }
        \cup { [ZeroMessageHeader15 EXCEPT !.datetime = one] : one \in CheckedDatetime15 }

(***************************************************************************)
(* End Of Trade Reporting Message: 22 bytes                                *)
(***************************************************************************)

EndOfTradeReportingMessage ==
    [ messageHeader : MessageHeader15 ]

EncodeEndOfTradeReportingMessage(message) ==
    EncodeMessageHeader15(message.messageHeader)

DecodeEndOfTradeReportingMessage(bytes) ==
    LET messageHeader == DecodeMessageHeader15(bytes) IN IF ~messageHeader.ok THEN Fail ELSE
    Ok([ messageHeader |-> messageHeader.value ], messageHeader.rest)

ZeroEndOfTradeReportingMessage ==
    [ messageHeader |-> ZeroMessageHeader15 ]

(* End Of Trade Reporting Message at zero, then each field in turn at the values it is checked at *)
CheckedEndOfTradeReportingMessage ==
    { ZeroEndOfTradeReportingMessage }
        \cup { [ZeroEndOfTradeReportingMessage EXCEPT !.messageHeader = one] : one \in CheckedMessageHeader15 }

(***************************************************************************)
(* Datetime: 14 bytes                                                      *)
(***************************************************************************)

Datetime16 ==
    [ year   : Sample(4),
      month  : Sample(2),
      day    : Sample(2),
      hour   : Sample(2),
      minute : Sample(2),
      second : Sample(2) ]

EncodeDatetime16(message) ==
    message.year
        \o message.month
        \o message.day
        \o message.hour
        \o message.minute
        \o message.second

DecodeDatetime16(bytes) ==
    LET year == ReadBytes(bytes, 4) IN IF ~year.ok THEN Fail ELSE
    LET month == ReadBytes(year.rest, 2) IN IF ~month.ok THEN Fail ELSE
    LET day == ReadBytes(month.rest, 2) IN IF ~day.ok THEN Fail ELSE
    LET hour == ReadBytes(day.rest, 2) IN IF ~hour.ok THEN Fail ELSE
    LET minute == ReadBytes(hour.rest, 2) IN IF ~minute.ok THEN Fail ELSE
    LET second == ReadBytes(minute.rest, 2) IN IF ~second.ok THEN Fail ELSE
    Ok([ year   |-> year.value,
         month  |-> month.value,
         day    |-> day.value,
         hour   |-> hour.value,
         minute |-> minute.value,
         second |-> second.value ], second.rest)

ZeroDatetime16 ==
    [ year   |-> [i \in 1 .. 4 |-> 0],
      month  |-> [i \in 1 .. 2 |-> 0],
      day    |-> [i \in 1 .. 2 |-> 0],
      hour   |-> [i \in 1 .. 2 |-> 0],
      minute |-> [i \in 1 .. 2 |-> 0],
      second |-> [i \in 1 .. 2 |-> 0] ]

(* Datetime at zero, then each field in turn at the values it is checked at *)
CheckedDatetime16 ==
    { ZeroDatetime16 }
        \cup { [ZeroDatetime16 EXCEPT !.year = one] : one \in Sample(4) }
        \cup { [ZeroDatetime16 EXCEPT !.month = one] : one \in Sample(2) }
        \cup { [ZeroDatetime16 EXCEPT !.day = one] : one \in Sample(2) }
        \cup { [ZeroDatetime16 EXCEPT !.hour = one] : one \in Sample(2) }
        \cup { [ZeroDatetime16 EXCEPT !.minute = one] : one \in Sample(2) }
        \cup { [ZeroDatetime16 EXCEPT !.second = one] : one \in Sample(2) }

(***************************************************************************)
(* Message Header: 22 bytes                                                *)
(***************************************************************************)

MessageHeader16 ==
    [ tradeIdentifier          : Sample(7),
      marketCenterOriginatorId : Sample(1),
      datetime                 : Datetime16 ]

EncodeMessageHeader16(message) ==
    message.tradeIdentifier
        \o message.marketCenterOriginatorId
        \o EncodeDatetime16(message.datetime)

DecodeMessageHeader16(bytes) ==
    LET tradeIdentifier == ReadBytes(bytes, 7) IN IF ~tradeIdentifier.ok THEN Fail ELSE
    LET marketCenterOriginatorId == ReadBytes(tradeIdentifier.rest, 1) IN IF ~marketCenterOriginatorId.ok THEN Fail ELSE
    LET datetime == DecodeDatetime16(marketCenterOriginatorId.rest) IN IF ~datetime.ok THEN Fail ELSE
    Ok([ tradeIdentifier          |-> tradeIdentifier.value,
         marketCenterOriginatorId |-> marketCenterOriginatorId.value,
         datetime                 |-> datetime.value ], datetime.rest)

ZeroMessageHeader16 ==
    [ tradeIdentifier          |-> [i \in 1 .. 7 |-> 0],
      marketCenterOriginatorId |-> [i \in 1 .. 1 |-> 0],
      datetime                 |-> ZeroDatetime16 ]

(* Message Header at zero, then each field in turn at the values it is checked at *)
CheckedMessageHeader16 ==
    { ZeroMessageHeader16 }
        \cup { [ZeroMessageHeader16 EXCEPT !.tradeIdentifier = one] : one \in Sample(7) }
        \cup { [ZeroMessageHeader16 EXCEPT !.marketCenterOriginatorId = one] : one \in Sample(1) }
        \cup { [ZeroMessageHeader16 EXCEPT !.datetime = one] : one \in CheckedDatetime16 }

(***************************************************************************)
(* End Of Transmissions Message: 22 bytes                                  *)
(***************************************************************************)

EndOfTransmissionsMessage ==
    [ messageHeader : MessageHeader16 ]

EncodeEndOfTransmissionsMessage(message) ==
    EncodeMessageHeader16(message.messageHeader)

DecodeEndOfTransmissionsMessage(bytes) ==
    LET messageHeader == DecodeMessageHeader16(bytes) IN IF ~messageHeader.ok THEN Fail ELSE
    Ok([ messageHeader |-> messageHeader.value ], messageHeader.rest)

ZeroEndOfTransmissionsMessage ==
    [ messageHeader |-> ZeroMessageHeader16 ]

(* End Of Transmissions Message at zero, then each field in turn at the values it is checked at *)
CheckedEndOfTransmissionsMessage ==
    { ZeroEndOfTransmissionsMessage }
        \cup { [ZeroEndOfTransmissionsMessage EXCEPT !.messageHeader = one] : one \in CheckedMessageHeader16 }

(***************************************************************************)
(* Control Message Payload, selected by Control Message Type               *)
(***************************************************************************)

StartOfDayMessageCode == 73  \* "I"
EndOfDayMessageCode == 74  \* "J"
MarketSessionOpenMessageCode == 79  \* "O"
MarketSessionCloseMessageCode == 67  \* "C"
EndOfTradeReportingMessageCode == 88  \* "X"
EndOfTransmissionsMessageCode == 90  \* "Z"

ControlMessagePayload ==
    [ tag : {StartOfDayMessageCode}, body : StartOfDayMessage ]
        \cup [ tag : {EndOfDayMessageCode}, body : EndOfDayMessage ]
        \cup [ tag : {MarketSessionOpenMessageCode}, body : MarketSessionOpenMessage ]
        \cup [ tag : {MarketSessionCloseMessageCode}, body : MarketSessionCloseMessage ]
        \cup [ tag : {EndOfTradeReportingMessageCode}, body : EndOfTradeReportingMessage ]
        \cup [ tag : {EndOfTransmissionsMessageCode}, body : EndOfTransmissionsMessage ]

EncodeControlMessagePayload(message) ==
    CASE message.tag = StartOfDayMessageCode -> EncodeStartOfDayMessage(message.body)
      [] message.tag = EndOfDayMessageCode -> EncodeEndOfDayMessage(message.body)
      [] message.tag = MarketSessionOpenMessageCode -> EncodeMarketSessionOpenMessage(message.body)
      [] message.tag = MarketSessionCloseMessageCode -> EncodeMarketSessionCloseMessage(message.body)
      [] message.tag = EndOfTradeReportingMessageCode -> EncodeEndOfTradeReportingMessage(message.body)
      [] message.tag = EndOfTransmissionsMessageCode -> EncodeEndOfTransmissionsMessage(message.body)

DecodeControlMessagePayload(tag, bytes) ==
    LET read ==
            CASE tag = StartOfDayMessageCode -> DecodeStartOfDayMessage(bytes)
              [] tag = EndOfDayMessageCode -> DecodeEndOfDayMessage(bytes)
              [] tag = MarketSessionOpenMessageCode -> DecodeMarketSessionOpenMessage(bytes)
              [] tag = MarketSessionCloseMessageCode -> DecodeMarketSessionCloseMessage(bytes)
              [] tag = EndOfTradeReportingMessageCode -> DecodeEndOfTradeReportingMessage(bytes)
              [] tag = EndOfTransmissionsMessageCode -> DecodeEndOfTransmissionsMessage(bytes)
              [] OTHER -> Fail
    IN  IF ~read.ok THEN Fail ELSE Ok([tag |-> tag, body |-> read.value], read.rest)

ZeroControlMessagePayload == [tag |-> StartOfDayMessageCode, body |-> ZeroStartOfDayMessage]

(* Each Control Message Payload in turn, at the values the message it names is checked at *)
CheckedControlMessagePayload ==
    { [tag |-> StartOfDayMessageCode, body |-> one] : one \in CheckedStartOfDayMessage }
        \cup { [tag |-> EndOfDayMessageCode, body |-> one] : one \in CheckedEndOfDayMessage }
        \cup { [tag |-> MarketSessionOpenMessageCode, body |-> one] : one \in CheckedMarketSessionOpenMessage }
        \cup { [tag |-> MarketSessionCloseMessageCode, body |-> one] : one \in CheckedMarketSessionCloseMessage }
        \cup { [tag |-> EndOfTradeReportingMessageCode, body |-> one] : one \in CheckedEndOfTradeReportingMessage }
        \cup { [tag |-> EndOfTransmissionsMessageCode, body |-> one] : one \in CheckedEndOfTransmissionsMessage }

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
(* Payload, selected by Message Category                                   *)
(***************************************************************************)

TradeMessageCode == 84  \* "T"
AdministrativeMessageCode == 65  \* "A"
ControlMessageCode == 67  \* "C"

Payload ==
    [ tag : {TradeMessageCode}, body : TradeMessage ]
        \cup [ tag : {AdministrativeMessageCode}, body : AdministrativeMessage ]
        \cup [ tag : {ControlMessageCode}, body : ControlMessage ]

EncodePayload(message) ==
    CASE message.tag = TradeMessageCode -> EncodeTradeMessage(message.body)
      [] message.tag = AdministrativeMessageCode -> EncodeAdministrativeMessage(message.body)
      [] message.tag = ControlMessageCode -> EncodeControlMessage(message.body)

DecodePayload(tag, bytes) ==
    LET read ==
            CASE tag = TradeMessageCode -> DecodeTradeMessage(bytes)
              [] tag = AdministrativeMessageCode -> DecodeAdministrativeMessage(bytes)
              [] tag = ControlMessageCode -> DecodeControlMessage(bytes)
              [] OTHER -> Fail
    IN  IF ~read.ok THEN Fail ELSE Ok([tag |-> tag, body |-> read.value], read.rest)

ZeroPayload == [tag |-> TradeMessageCode, body |-> ZeroTradeMessage]

(* Each Payload in turn, at the values the message it names is checked at *)
CheckedPayload ==
    { [tag |-> TradeMessageCode, body |-> one] : one \in CheckedTradeMessage }
        \cup { [tag |-> AdministrativeMessageCode, body |-> one] : one \in CheckedAdministrativeMessage }
        \cup { [tag |-> ControlMessageCode, body |-> one] : one \in CheckedControlMessage }

(***************************************************************************)
(* Message, framed by Length                                               *)
(***************************************************************************)

Message ==
    [ payload : Payload ]

EncodeMessageBody(message) ==
    EncodeUIntBE(message.payload.tag, 1)
        \o EncodePayload(message.payload)

(* Length counts the bytes it frames, so it is written from them *)
EncodeMessage(message) ==
    LET body == EncodeMessageBody(message)
    IN  EncodeUIntBE(Len(body), 2) \o body

DecodeMessageBody(bytes) ==
    LET messageCategory == ReadUIntBE(bytes, 1) IN IF ~messageCategory.ok THEN Fail ELSE
    LET payload == DecodePayload(messageCategory.value, messageCategory.rest) IN IF ~payload.ok THEN Fail ELSE
    Ok([ payload |-> payload.value ], payload.rest)

DecodeMessage(bytes) ==
    LET length == ReadUIntBE(bytes, 2) IN IF ~length.ok THEN Fail ELSE
    IF Len(length.rest) < length.value THEN Fail ELSE
    LET framed == SubSeq(length.rest, 1, length.value)
        beyond == SubSeq(length.rest, length.value + 1, Len(length.rest))
        body   == DecodeMessageBody(framed)
    IN  IF ~body.ok \/ body.rest # << >> THEN Fail ELSE
    Ok(body.value, beyond)

ZeroMessage ==
    [ payload |-> ZeroPayload ]

(* Message at zero, then each field in turn at the values it is checked at *)
CheckedMessage ==
    { ZeroMessage }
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
    { [ZeroMessage EXCEPT !.payload = [tag |-> TradeMessageCode, body |-> ZeroTradeMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> AdministrativeMessageCode, body |-> ZeroAdministrativeMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> ControlMessageCode, body |-> ZeroControlMessage]] }

(***************************************************************************)
(* Packet                                                                  *)
(***************************************************************************)

Packet ==
    [ session  : Sample(10),
      sequence : Sample(8),
      message  : SampleLists(OneMessage) ]

EncodePacket(message) ==
    message.session
        \o message.sequence
        \o EncodeUIntBE(Len(message.message), 2)
        \o EncodeMessageList(message.message)

DecodePacket(bytes) ==
    LET session == ReadBytes(bytes, 10) IN IF ~session.ok THEN Fail ELSE
    LET sequence == ReadBytes(session.rest, 8) IN IF ~sequence.ok THEN Fail ELSE
    LET count == ReadUIntBE(sequence.rest, 2) IN IF ~count.ok THEN Fail ELSE
    LET message == ReadMessageList(count.rest, count.value) IN IF ~message.ok THEN Fail ELSE
    Ok([ session  |-> session.value,
         sequence |-> sequence.value,
         message  |-> message.value ], message.rest)

ZeroPacket ==
    [ session  |-> [i \in 1 .. 10 |-> 0],
      sequence |-> [i \in 1 .. 8 |-> 0],
      message  |-> << >> ]

(* Packet at zero, then each field in turn at the values it is checked at *)
CheckedPacket ==
    { ZeroPacket }
        \cup { [ZeroPacket EXCEPT !.session = one] : one \in Sample(10) }
        \cup { [ZeroPacket EXCEPT !.sequence = one] : one \in Sample(8) }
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

(* Every Datetime decodes back to what was encoded, and leaves nothing over *)
RoundTripDatetime ==
    \A message \in CheckedDatetime :
        LET read == DecodeDatetime(EncodeDatetime(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Message Header decodes back to what was encoded, and leaves nothing over *)
RoundTripMessageHeader ==
    \A message \in CheckedMessageHeader :
        LET read == DecodeMessageHeader(EncodeMessageHeader(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Label decodes back to what was encoded, and leaves nothing over *)
RoundTripLabel ==
    \A message \in CheckedLabel :
        LET read == DecodeLabel(EncodeLabel(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Original Dissemination Date decodes back to what was encoded, and leaves nothing over *)
RoundTripOriginalDisseminationDate ==
    \A message \in CheckedOriginalDisseminationDate :
        LET read == DecodeOriginalDisseminationDate(EncodeOriginalDisseminationDate(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Execution Datetime decodes back to what was encoded, and leaves nothing over *)
RoundTripExecutionDatetime ==
    \A message \in CheckedExecutionDatetime :
        LET read == DecodeExecutionDatetime(EncodeExecutionDatetime(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Settlement Date decodes back to what was encoded, and leaves nothing over *)
RoundTripSettlementDate ==
    \A message \in CheckedSettlementDate :
        LET read == DecodeSettlementDate(EncodeSettlementDate(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Trade Information decodes back to what was encoded, and leaves nothing over *)
RoundTripTradeInformation ==
    \A message \in CheckedTradeInformation :
        LET read == DecodeTradeInformation(EncodeTradeInformation(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Trade Report Message decodes back to what was encoded, and leaves nothing over *)
RoundTripTradeReportMessage ==
    \A message \in CheckedTradeReportMessage :
        LET read == DecodeTradeReportMessage(EncodeTradeReportMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Datetime decodes back to what was encoded, and leaves nothing over *)
RoundTripDatetime2 ==
    \A message \in CheckedDatetime2 :
        LET read == DecodeDatetime2(EncodeDatetime2(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Message Header decodes back to what was encoded, and leaves nothing over *)
RoundTripMessageHeader2 ==
    \A message \in CheckedMessageHeader2 :
        LET read == DecodeMessageHeader2(EncodeMessageHeader2(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Mbs Label decodes back to what was encoded, and leaves nothing over *)
RoundTripMbsLabel ==
    \A message \in CheckedMbsLabel :
        LET read == DecodeMbsLabel(EncodeMbsLabel(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Original Dissemination Date decodes back to what was encoded, and leaves nothing over *)
RoundTripOriginalDisseminationDate2 ==
    \A message \in CheckedOriginalDisseminationDate2 :
        LET read == DecodeOriginalDisseminationDate2(EncodeOriginalDisseminationDate2(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Execution Datetime decodes back to what was encoded, and leaves nothing over *)
RoundTripExecutionDatetime2 ==
    \A message \in CheckedExecutionDatetime2 :
        LET read == DecodeExecutionDatetime2(EncodeExecutionDatetime2(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Settlement Date decodes back to what was encoded, and leaves nothing over *)
RoundTripSettlementDate2 ==
    \A message \in CheckedSettlementDate2 :
        LET read == DecodeSettlementDate2(EncodeSettlementDate2(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Mbs Trade Information decodes back to what was encoded, and leaves nothing over *)
RoundTripMbsTradeInformation ==
    \A message \in CheckedMbsTradeInformation :
        LET read == DecodeMbsTradeInformation(EncodeMbsTradeInformation(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Mbs Trade Report Message decodes back to what was encoded, and leaves nothing over *)
RoundTripMbsTradeReportMessage ==
    \A message \in CheckedMbsTradeReportMessage :
        LET read == DecodeMbsTradeReportMessage(EncodeMbsTradeReportMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Datetime decodes back to what was encoded, and leaves nothing over *)
RoundTripDatetime3 ==
    \A message \in CheckedDatetime3 :
        LET read == DecodeDatetime3(EncodeDatetime3(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Message Header decodes back to what was encoded, and leaves nothing over *)
RoundTripMessageHeader3 ==
    \A message \in CheckedMessageHeader3 :
        LET read == DecodeMessageHeader3(EncodeMessageHeader3(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Label decodes back to what was encoded, and leaves nothing over *)
RoundTripLabel2 ==
    \A message \in CheckedLabel2 :
        LET read == DecodeLabel2(EncodeLabel2(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Original Dissemination Date decodes back to what was encoded, and leaves nothing over *)
RoundTripOriginalDisseminationDate3 ==
    \A message \in CheckedOriginalDisseminationDate3 :
        LET read == DecodeOriginalDisseminationDate3(EncodeOriginalDisseminationDate3(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Execution Datetime decodes back to what was encoded, and leaves nothing over *)
RoundTripExecutionDatetime3 ==
    \A message \in CheckedExecutionDatetime3 :
        LET read == DecodeExecutionDatetime3(EncodeExecutionDatetime3(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Settlement Date decodes back to what was encoded, and leaves nothing over *)
RoundTripSettlementDate3 ==
    \A message \in CheckedSettlementDate3 :
        LET read == DecodeSettlementDate3(EncodeSettlementDate3(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Original Trade Information decodes back to what was encoded, and leaves nothing over *)
RoundTripOriginalTradeInformation ==
    \A message \in CheckedOriginalTradeInformation :
        LET read == DecodeOriginalTradeInformation(EncodeOriginalTradeInformation(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Trade Summary Information decodes back to what was encoded, and leaves nothing over *)
RoundTripTradeSummaryInformation ==
    \A message \in CheckedTradeSummaryInformation :
        LET read == DecodeTradeSummaryInformation(EncodeTradeSummaryInformation(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Trade Cancel Message decodes back to what was encoded, and leaves nothing over *)
RoundTripTradeCancelMessage ==
    \A message \in CheckedTradeCancelMessage :
        LET read == DecodeTradeCancelMessage(EncodeTradeCancelMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Datetime decodes back to what was encoded, and leaves nothing over *)
RoundTripDatetime4 ==
    \A message \in CheckedDatetime4 :
        LET read == DecodeDatetime4(EncodeDatetime4(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Message Header decodes back to what was encoded, and leaves nothing over *)
RoundTripMessageHeader4 ==
    \A message \in CheckedMessageHeader4 :
        LET read == DecodeMessageHeader4(EncodeMessageHeader4(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Mbs Label decodes back to what was encoded, and leaves nothing over *)
RoundTripMbsLabel2 ==
    \A message \in CheckedMbsLabel2 :
        LET read == DecodeMbsLabel2(EncodeMbsLabel2(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Original Dissemination Date decodes back to what was encoded, and leaves nothing over *)
RoundTripOriginalDisseminationDate4 ==
    \A message \in CheckedOriginalDisseminationDate4 :
        LET read == DecodeOriginalDisseminationDate4(EncodeOriginalDisseminationDate4(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Execution Datetime decodes back to what was encoded, and leaves nothing over *)
RoundTripExecutionDatetime4 ==
    \A message \in CheckedExecutionDatetime4 :
        LET read == DecodeExecutionDatetime4(EncodeExecutionDatetime4(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Settlement Date decodes back to what was encoded, and leaves nothing over *)
RoundTripSettlementDate4 ==
    \A message \in CheckedSettlementDate4 :
        LET read == DecodeSettlementDate4(EncodeSettlementDate4(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Mbs Original Trade Information decodes back to what was encoded, and leaves nothing over *)
RoundTripMbsOriginalTradeInformation ==
    \A message \in CheckedMbsOriginalTradeInformation :
        LET read == DecodeMbsOriginalTradeInformation(EncodeMbsOriginalTradeInformation(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Trade Summary Information decodes back to what was encoded, and leaves nothing over *)
RoundTripTradeSummaryInformation2 ==
    \A message \in CheckedTradeSummaryInformation2 :
        LET read == DecodeTradeSummaryInformation2(EncodeTradeSummaryInformation2(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Mbs Trade Cancel Message decodes back to what was encoded, and leaves nothing over *)
RoundTripMbsTradeCancelMessage ==
    \A message \in CheckedMbsTradeCancelMessage :
        LET read == DecodeMbsTradeCancelMessage(EncodeMbsTradeCancelMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Datetime decodes back to what was encoded, and leaves nothing over *)
RoundTripDatetime5 ==
    \A message \in CheckedDatetime5 :
        LET read == DecodeDatetime5(EncodeDatetime5(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Message Header decodes back to what was encoded, and leaves nothing over *)
RoundTripMessageHeader5 ==
    \A message \in CheckedMessageHeader5 :
        LET read == DecodeMessageHeader5(EncodeMessageHeader5(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Label decodes back to what was encoded, and leaves nothing over *)
RoundTripLabel3 ==
    \A message \in CheckedLabel3 :
        LET read == DecodeLabel3(EncodeLabel3(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Original Dissemination Date decodes back to what was encoded, and leaves nothing over *)
RoundTripOriginalDisseminationDate5 ==
    \A message \in CheckedOriginalDisseminationDate5 :
        LET read == DecodeOriginalDisseminationDate5(EncodeOriginalDisseminationDate5(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Execution Datetime decodes back to what was encoded, and leaves nothing over *)
RoundTripExecutionDatetime5 ==
    \A message \in CheckedExecutionDatetime5 :
        LET read == DecodeExecutionDatetime5(EncodeExecutionDatetime5(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Settlement Date decodes back to what was encoded, and leaves nothing over *)
RoundTripSettlementDate5 ==
    \A message \in CheckedSettlementDate5 :
        LET read == DecodeSettlementDate5(EncodeSettlementDate5(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Original Trade Information decodes back to what was encoded, and leaves nothing over *)
RoundTripOriginalTradeInformation2 ==
    \A message \in CheckedOriginalTradeInformation2 :
        LET read == DecodeOriginalTradeInformation2(EncodeOriginalTradeInformation2(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Execution Datetime decodes back to what was encoded, and leaves nothing over *)
RoundTripExecutionDatetime6 ==
    \A message \in CheckedExecutionDatetime6 :
        LET read == DecodeExecutionDatetime6(EncodeExecutionDatetime6(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Settlement Date decodes back to what was encoded, and leaves nothing over *)
RoundTripSettlementDate6 ==
    \A message \in CheckedSettlementDate6 :
        LET read == DecodeSettlementDate6(EncodeSettlementDate6(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Correction Trade Information decodes back to what was encoded, and leaves nothing over *)
RoundTripCorrectionTradeInformation ==
    \A message \in CheckedCorrectionTradeInformation :
        LET read == DecodeCorrectionTradeInformation(EncodeCorrectionTradeInformation(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Trade Summary Information decodes back to what was encoded, and leaves nothing over *)
RoundTripTradeSummaryInformation3 ==
    \A message \in CheckedTradeSummaryInformation3 :
        LET read == DecodeTradeSummaryInformation3(EncodeTradeSummaryInformation3(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Trade Correction Message decodes back to what was encoded, and leaves nothing over *)
RoundTripTradeCorrectionMessage ==
    \A message \in CheckedTradeCorrectionMessage :
        LET read == DecodeTradeCorrectionMessage(EncodeTradeCorrectionMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Datetime decodes back to what was encoded, and leaves nothing over *)
RoundTripDatetime6 ==
    \A message \in CheckedDatetime6 :
        LET read == DecodeDatetime6(EncodeDatetime6(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Message Header decodes back to what was encoded, and leaves nothing over *)
RoundTripMessageHeader6 ==
    \A message \in CheckedMessageHeader6 :
        LET read == DecodeMessageHeader6(EncodeMessageHeader6(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Mbs Label decodes back to what was encoded, and leaves nothing over *)
RoundTripMbsLabel3 ==
    \A message \in CheckedMbsLabel3 :
        LET read == DecodeMbsLabel3(EncodeMbsLabel3(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Original Dissemination Date decodes back to what was encoded, and leaves nothing over *)
RoundTripOriginalDisseminationDate6 ==
    \A message \in CheckedOriginalDisseminationDate6 :
        LET read == DecodeOriginalDisseminationDate6(EncodeOriginalDisseminationDate6(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Execution Datetime decodes back to what was encoded, and leaves nothing over *)
RoundTripExecutionDatetime7 ==
    \A message \in CheckedExecutionDatetime7 :
        LET read == DecodeExecutionDatetime7(EncodeExecutionDatetime7(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Settlement Date decodes back to what was encoded, and leaves nothing over *)
RoundTripSettlementDate7 ==
    \A message \in CheckedSettlementDate7 :
        LET read == DecodeSettlementDate7(EncodeSettlementDate7(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Mbs Original Trade Information decodes back to what was encoded, and leaves nothing over *)
RoundTripMbsOriginalTradeInformation2 ==
    \A message \in CheckedMbsOriginalTradeInformation2 :
        LET read == DecodeMbsOriginalTradeInformation2(EncodeMbsOriginalTradeInformation2(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Execution Datetime decodes back to what was encoded, and leaves nothing over *)
RoundTripExecutionDatetime8 ==
    \A message \in CheckedExecutionDatetime8 :
        LET read == DecodeExecutionDatetime8(EncodeExecutionDatetime8(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Settlement Date decodes back to what was encoded, and leaves nothing over *)
RoundTripSettlementDate8 ==
    \A message \in CheckedSettlementDate8 :
        LET read == DecodeSettlementDate8(EncodeSettlementDate8(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Mbs Correction Trade Information decodes back to what was encoded, and leaves nothing over *)
RoundTripMbsCorrectionTradeInformation ==
    \A message \in CheckedMbsCorrectionTradeInformation :
        LET read == DecodeMbsCorrectionTradeInformation(EncodeMbsCorrectionTradeInformation(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Trade Summary Information decodes back to what was encoded, and leaves nothing over *)
RoundTripTradeSummaryInformation4 ==
    \A message \in CheckedTradeSummaryInformation4 :
        LET read == DecodeTradeSummaryInformation4(EncodeTradeSummaryInformation4(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Mbs Trade Correction Message decodes back to what was encoded, and leaves nothing over *)
RoundTripMbsTradeCorrectionMessage ==
    \A message \in CheckedMbsTradeCorrectionMessage :
        LET read == DecodeMbsTradeCorrectionMessage(EncodeMbsTradeCorrectionMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Trade Message decodes back to what was encoded, and leaves nothing over *)
RoundTripTradeMessage ==
    \A message \in CheckedTradeMessage :
        LET read == DecodeTradeMessage(EncodeTradeMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Datetime decodes back to what was encoded, and leaves nothing over *)
RoundTripDatetime7 ==
    \A message \in CheckedDatetime7 :
        LET read == DecodeDatetime7(EncodeDatetime7(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Message Header decodes back to what was encoded, and leaves nothing over *)
RoundTripMessageHeader7 ==
    \A message \in CheckedMessageHeader7 :
        LET read == DecodeMessageHeader7(EncodeMessageHeader7(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Label decodes back to what was encoded, and leaves nothing over *)
RoundTripLabel4 ==
    \A message \in CheckedLabel4 :
        LET read == DecodeLabel4(EncodeLabel4(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Daily Trade Summary Message decodes back to what was encoded, and leaves nothing over *)
RoundTripDailyTradeSummaryMessage ==
    \A message \in CheckedDailyTradeSummaryMessage :
        LET read == DecodeDailyTradeSummaryMessage(EncodeDailyTradeSummaryMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Datetime decodes back to what was encoded, and leaves nothing over *)
RoundTripDatetime8 ==
    \A message \in CheckedDatetime8 :
        LET read == DecodeDatetime8(EncodeDatetime8(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Message Header decodes back to what was encoded, and leaves nothing over *)
RoundTripMessageHeader8 ==
    \A message \in CheckedMessageHeader8 :
        LET read == DecodeMessageHeader8(EncodeMessageHeader8(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Mbs Label decodes back to what was encoded, and leaves nothing over *)
RoundTripMbsLabel4 ==
    \A message \in CheckedMbsLabel4 :
        LET read == DecodeMbsLabel4(EncodeMbsLabel4(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Mbs Daily Trade Summary Message decodes back to what was encoded, and leaves nothing over *)
RoundTripMbsDailyTradeSummaryMessage ==
    \A message \in CheckedMbsDailyTradeSummaryMessage :
        LET read == DecodeMbsDailyTradeSummaryMessage(EncodeMbsDailyTradeSummaryMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Datetime decodes back to what was encoded, and leaves nothing over *)
RoundTripDatetime9 ==
    \A message \in CheckedDatetime9 :
        LET read == DecodeDatetime9(EncodeDatetime9(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Message Header decodes back to what was encoded, and leaves nothing over *)
RoundTripMessageHeader9 ==
    \A message \in CheckedMessageHeader9 :
        LET read == DecodeMessageHeader9(EncodeMessageHeader9(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Label decodes back to what was encoded, and leaves nothing over *)
RoundTripLabel5 ==
    \A message \in CheckedLabel5 :
        LET read == DecodeLabel5(EncodeLabel5(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Action Datetime decodes back to what was encoded, and leaves nothing over *)
RoundTripActionDatetime ==
    \A message \in CheckedActionDatetime :
        LET read == DecodeActionDatetime(EncodeActionDatetime(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Trading Halt Message decodes back to what was encoded, and leaves nothing over *)
RoundTripTradingHaltMessage ==
    \A message \in CheckedTradingHaltMessage :
        LET read == DecodeTradingHaltMessage(EncodeTradingHaltMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Datetime decodes back to what was encoded, and leaves nothing over *)
RoundTripDatetime10 ==
    \A message \in CheckedDatetime10 :
        LET read == DecodeDatetime10(EncodeDatetime10(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Message Header decodes back to what was encoded, and leaves nothing over *)
RoundTripMessageHeader10 ==
    \A message \in CheckedMessageHeader10 :
        LET read == DecodeMessageHeader10(EncodeMessageHeader10(message))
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

(* Every Administrative Message decodes back to what was encoded, and leaves nothing over *)
RoundTripAdministrativeMessage ==
    \A message \in CheckedAdministrativeMessage :
        LET read == DecodeAdministrativeMessage(EncodeAdministrativeMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Datetime decodes back to what was encoded, and leaves nothing over *)
RoundTripDatetime11 ==
    \A message \in CheckedDatetime11 :
        LET read == DecodeDatetime11(EncodeDatetime11(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Message Header decodes back to what was encoded, and leaves nothing over *)
RoundTripMessageHeader11 ==
    \A message \in CheckedMessageHeader11 :
        LET read == DecodeMessageHeader11(EncodeMessageHeader11(message))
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

(* Every Datetime decodes back to what was encoded, and leaves nothing over *)
RoundTripDatetime12 ==
    \A message \in CheckedDatetime12 :
        LET read == DecodeDatetime12(EncodeDatetime12(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Message Header decodes back to what was encoded, and leaves nothing over *)
RoundTripMessageHeader12 ==
    \A message \in CheckedMessageHeader12 :
        LET read == DecodeMessageHeader12(EncodeMessageHeader12(message))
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

(* Every Datetime decodes back to what was encoded, and leaves nothing over *)
RoundTripDatetime13 ==
    \A message \in CheckedDatetime13 :
        LET read == DecodeDatetime13(EncodeDatetime13(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Message Header decodes back to what was encoded, and leaves nothing over *)
RoundTripMessageHeader13 ==
    \A message \in CheckedMessageHeader13 :
        LET read == DecodeMessageHeader13(EncodeMessageHeader13(message))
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

(* Every Datetime decodes back to what was encoded, and leaves nothing over *)
RoundTripDatetime14 ==
    \A message \in CheckedDatetime14 :
        LET read == DecodeDatetime14(EncodeDatetime14(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Message Header decodes back to what was encoded, and leaves nothing over *)
RoundTripMessageHeader14 ==
    \A message \in CheckedMessageHeader14 :
        LET read == DecodeMessageHeader14(EncodeMessageHeader14(message))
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

(* Every Datetime decodes back to what was encoded, and leaves nothing over *)
RoundTripDatetime15 ==
    \A message \in CheckedDatetime15 :
        LET read == DecodeDatetime15(EncodeDatetime15(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Message Header decodes back to what was encoded, and leaves nothing over *)
RoundTripMessageHeader15 ==
    \A message \in CheckedMessageHeader15 :
        LET read == DecodeMessageHeader15(EncodeMessageHeader15(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every End Of Trade Reporting Message decodes back to what was encoded, and leaves nothing over *)
RoundTripEndOfTradeReportingMessage ==
    \A message \in CheckedEndOfTradeReportingMessage :
        LET read == DecodeEndOfTradeReportingMessage(EncodeEndOfTradeReportingMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Datetime decodes back to what was encoded, and leaves nothing over *)
RoundTripDatetime16 ==
    \A message \in CheckedDatetime16 :
        LET read == DecodeDatetime16(EncodeDatetime16(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Message Header decodes back to what was encoded, and leaves nothing over *)
RoundTripMessageHeader16 ==
    \A message \in CheckedMessageHeader16 :
        LET read == DecodeMessageHeader16(EncodeMessageHeader16(message))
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

(* A Trade Message Payload is selected by the Trade Message Type it is written under *)
SelectsTradeMessagePayload ==
    \A message \in CheckedTradeMessagePayload :
        LET sent == EncodeTradeMessagePayload(message)
            read == DecodeTradeMessagePayload(message.tag, sent)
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

(* A Payload is selected by the Message Category it is written under *)
SelectsPayload ==
    \A message \in CheckedPayload :
        LET sent == EncodePayload(message)
            read == DecodePayload(message.tag, sent)
        IN  read.ok /\ read.value.tag = message.tag

(* Length is written from the bytes it frames *)
FramesMessage ==
    \A message \in CheckedMessage :
        LET bytes == EncodeMessage(message)
        IN  DecodeUIntBE(SubSeq(bytes, 1, 2)) = Len(bytes) - 2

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

(* Datetime laid out: what each field holds, and the bytes the model sends it as *)
LaidDatetime ==
    << [ value |-> [ year   |-> Placed(1, 4),
                     month  |-> Placed(5, 2),
                     day    |-> Placed(7, 2),
                     hour   |-> Placed(9, 2),
                     minute |-> Placed(11, 2),
                     second |-> Placed(13, 2) ],
         sent  |-> Placed(1, 14) ] >>

(* Datetime writes every byte where the model places it, and reads it from there *)
LayoutDatetime ==
    \A at \in DOMAIN LaidDatetime :
        LET laid == LaidDatetime[at]
            read == DecodeDatetime(laid.sent)
        IN  /\ EncodeDatetime(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Message Header laid out: what each field holds, and the bytes the model sends it as *)
LaidMessageHeader ==
    << [ value |-> [ tradeIdentifier          |-> Placed(1, 7),
                     marketCenterOriginatorId |-> Placed(8, 1),
                     datetime                 |-> LaidDatetime[1].value ],
         sent  |-> Placed(1, 8) \o LaidDatetime[1].sent ] >>

(* Message Header writes every byte where the model places it, and reads it from there *)
LayoutMessageHeader ==
    \A at \in DOMAIN LaidMessageHeader :
        LET laid == LaidMessageHeader[at]
            read == DecodeMessageHeader(laid.sent)
        IN  /\ EncodeMessageHeader(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Label laid out: what each field holds, and the bytes the model sends it as *)
LaidLabel ==
    << [ value |-> [ symbol         |-> Placed(1, 14),
                     cusip          |-> Placed(15, 9),
                     bsym           |-> Placed(24, 12),
                     subProductType |-> Placed(36, 5) ],
         sent  |-> Placed(1, 40) ] >>

(* Label writes every byte where the model places it, and reads it from there *)
LayoutLabel ==
    \A at \in DOMAIN LaidLabel :
        LET laid == LaidLabel[at]
            read == DecodeLabel(laid.sent)
        IN  /\ EncodeLabel(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Original Dissemination Date laid out: what each field holds, and the bytes the model sends it as *)
LaidOriginalDisseminationDate ==
    << [ value |-> [ year  |-> Placed(1, 4),
                     month |-> Placed(5, 2),
                     day   |-> Placed(7, 2) ],
         sent  |-> Placed(1, 8) ] >>

(* Original Dissemination Date writes every byte where the model places it, and reads it from there *)
LayoutOriginalDisseminationDate ==
    \A at \in DOMAIN LaidOriginalDisseminationDate :
        LET laid == LaidOriginalDisseminationDate[at]
            read == DecodeOriginalDisseminationDate(laid.sent)
        IN  /\ EncodeOriginalDisseminationDate(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Execution Datetime laid out: what each field holds, and the bytes the model sends it as *)
LaidExecutionDatetime ==
    << [ value |-> [ year   |-> Placed(1, 4),
                     month  |-> Placed(5, 2),
                     day    |-> Placed(7, 2),
                     hour   |-> Placed(9, 2),
                     minute |-> Placed(11, 2),
                     second |-> Placed(13, 2) ],
         sent  |-> Placed(1, 14) ] >>

(* Execution Datetime writes every byte where the model places it, and reads it from there *)
LayoutExecutionDatetime ==
    \A at \in DOMAIN LaidExecutionDatetime :
        LET laid == LaidExecutionDatetime[at]
            read == DecodeExecutionDatetime(laid.sent)
        IN  /\ EncodeExecutionDatetime(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Settlement Date laid out: what each field holds, and the bytes the model sends it as *)
LaidSettlementDate ==
    << [ value |-> [ year  |-> Placed(1, 4),
                     month |-> Placed(5, 2),
                     day   |-> Placed(7, 2) ],
         sent  |-> Placed(1, 8) ] >>

(* Settlement Date writes every byte where the model places it, and reads it from there *)
LayoutSettlementDate ==
    \A at \in DOMAIN LaidSettlementDate :
        LET laid == LaidSettlementDate[at]
            read == DecodeSettlementDate(laid.sent)
        IN  /\ EncodeSettlementDate(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Trade Information laid out: what each field holds, and the bytes the model sends it as *)
LaidTradeInformation ==
    << [ value |-> [ quantityIndicator     |-> Placed(1, 1),
                     quantity              |-> Placed(2, 14),
                     price                 |-> Placed(16, 11),
                     remuneration          |-> Placed(27, 1),
                     specialPriceIndicator |-> Placed(28, 1),
                     side                  |-> Placed(29, 1),
                     asOfIndicator         |-> Placed(30, 1),
                     executionDatetime     |-> LaidExecutionDatetime[1].value,
                     futureUse             |-> Placed(45, 2),
                     saleCondition3        |-> Placed(47, 1),
                     saleCondition4        |-> Placed(48, 1),
                     settlementDate        |-> LaidSettlementDate[1].value,
                     factor                |-> Placed(57, 12),
                     reportingPartyType    |-> Placed(69, 1),
                     contraPartyType       |-> Placed(70, 1),
                     atsIndicator          |-> Placed(71, 1),
                     allocations           |-> Placed(72, 5) ],
         sent  |-> Placed(1, 30) \o LaidExecutionDatetime[1].sent \o Placed(45, 4) \o LaidSettlementDate[1].sent \o Placed(57, 20) ] >>

(* Trade Information writes every byte where the model places it, and reads it from there *)
LayoutTradeInformation ==
    \A at \in DOMAIN LaidTradeInformation :
        LET laid == LaidTradeInformation[at]
            read == DecodeTradeInformation(laid.sent)
        IN  /\ EncodeTradeInformation(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Trade Report Message laid out: what each field holds, and the bytes the model sends it as *)
LaidTradeReportMessage ==
    << [ value |-> [ messageHeader             |-> LaidMessageHeader[1].value,
                     label                     |-> LaidLabel[1].value,
                     originalDisseminationDate |-> LaidOriginalDisseminationDate[1].value,
                     tradeInformation          |-> LaidTradeInformation[1].value,
                     changeIndicator           |-> Placed(147, 1) ],
         sent  |-> LaidMessageHeader[1].sent \o LaidLabel[1].sent \o LaidOriginalDisseminationDate[1].sent \o LaidTradeInformation[1].sent \o Placed(147, 1) ] >>

(* Trade Report Message writes every byte where the model places it, and reads it from there *)
LayoutTradeReportMessage ==
    \A at \in DOMAIN LaidTradeReportMessage :
        LET laid == LaidTradeReportMessage[at]
            read == DecodeTradeReportMessage(laid.sent)
        IN  /\ EncodeTradeReportMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Datetime laid out: what each field holds, and the bytes the model sends it as *)
LaidDatetime2 ==
    << [ value |-> [ year   |-> Placed(1, 4),
                     month  |-> Placed(5, 2),
                     day    |-> Placed(7, 2),
                     hour   |-> Placed(9, 2),
                     minute |-> Placed(11, 2),
                     second |-> Placed(13, 2) ],
         sent  |-> Placed(1, 14) ] >>

(* Datetime writes every byte where the model places it, and reads it from there *)
LayoutDatetime2 ==
    \A at \in DOMAIN LaidDatetime2 :
        LET laid == LaidDatetime2[at]
            read == DecodeDatetime2(laid.sent)
        IN  /\ EncodeDatetime2(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Message Header laid out: what each field holds, and the bytes the model sends it as *)
LaidMessageHeader2 ==
    << [ value |-> [ tradeIdentifier          |-> Placed(1, 7),
                     marketCenterOriginatorId |-> Placed(8, 1),
                     datetime                 |-> LaidDatetime2[1].value ],
         sent  |-> Placed(1, 8) \o LaidDatetime2[1].sent ] >>

(* Message Header writes every byte where the model places it, and reads it from there *)
LayoutMessageHeader2 ==
    \A at \in DOMAIN LaidMessageHeader2 :
        LET laid == LaidMessageHeader2[at]
            read == DecodeMessageHeader2(laid.sent)
        IN  /\ EncodeMessageHeader2(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Mbs Label laid out: what each field holds, and the bytes the model sends it as *)
LaidMbsLabel ==
    << [ value |-> [ rdid           |-> Placed(1, 25),
                     subProductType |-> Placed(26, 5) ],
         sent  |-> Placed(1, 30) ] >>

(* Mbs Label writes every byte where the model places it, and reads it from there *)
LayoutMbsLabel ==
    \A at \in DOMAIN LaidMbsLabel :
        LET laid == LaidMbsLabel[at]
            read == DecodeMbsLabel(laid.sent)
        IN  /\ EncodeMbsLabel(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Original Dissemination Date laid out: what each field holds, and the bytes the model sends it as *)
LaidOriginalDisseminationDate2 ==
    << [ value |-> [ year  |-> Placed(1, 4),
                     month |-> Placed(5, 2),
                     day   |-> Placed(7, 2) ],
         sent  |-> Placed(1, 8) ] >>

(* Original Dissemination Date writes every byte where the model places it, and reads it from there *)
LayoutOriginalDisseminationDate2 ==
    \A at \in DOMAIN LaidOriginalDisseminationDate2 :
        LET laid == LaidOriginalDisseminationDate2[at]
            read == DecodeOriginalDisseminationDate2(laid.sent)
        IN  /\ EncodeOriginalDisseminationDate2(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Execution Datetime laid out: what each field holds, and the bytes the model sends it as *)
LaidExecutionDatetime2 ==
    << [ value |-> [ year   |-> Placed(1, 4),
                     month  |-> Placed(5, 2),
                     day    |-> Placed(7, 2),
                     hour   |-> Placed(9, 2),
                     minute |-> Placed(11, 2),
                     second |-> Placed(13, 2) ],
         sent  |-> Placed(1, 14) ] >>

(* Execution Datetime writes every byte where the model places it, and reads it from there *)
LayoutExecutionDatetime2 ==
    \A at \in DOMAIN LaidExecutionDatetime2 :
        LET laid == LaidExecutionDatetime2[at]
            read == DecodeExecutionDatetime2(laid.sent)
        IN  /\ EncodeExecutionDatetime2(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Settlement Date laid out: what each field holds, and the bytes the model sends it as *)
LaidSettlementDate2 ==
    << [ value |-> [ year  |-> Placed(1, 4),
                     month |-> Placed(5, 2),
                     day   |-> Placed(7, 2) ],
         sent  |-> Placed(1, 8) ] >>

(* Settlement Date writes every byte where the model places it, and reads it from there *)
LayoutSettlementDate2 ==
    \A at \in DOMAIN LaidSettlementDate2 :
        LET laid == LaidSettlementDate2[at]
            read == DecodeSettlementDate2(laid.sent)
        IN  /\ EncodeSettlementDate2(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Mbs Trade Information laid out: what each field holds, and the bytes the model sends it as *)
LaidMbsTradeInformation ==
    << [ value |-> [ quantityIndicator     |-> Placed(1, 1),
                     quantity              |-> Placed(2, 14),
                     price                 |-> Placed(16, 11),
                     remuneration          |-> Placed(27, 1),
                     specialPriceIndicator |-> Placed(28, 1),
                     side                  |-> Placed(29, 1),
                     asOfIndicator         |-> Placed(30, 1),
                     executionDatetime     |-> LaidExecutionDatetime2[1].value,
                     futureUse             |-> Placed(45, 2),
                     saleCondition3        |-> Placed(47, 1),
                     saleCondition4        |-> Placed(48, 1),
                     settlementDate        |-> LaidSettlementDate2[1].value,
                     reportingPartyType    |-> Placed(57, 1),
                     contraPartyType       |-> Placed(58, 1),
                     atsIndicator          |-> Placed(59, 1),
                     allocations           |-> Placed(60, 5) ],
         sent  |-> Placed(1, 30) \o LaidExecutionDatetime2[1].sent \o Placed(45, 4) \o LaidSettlementDate2[1].sent \o Placed(57, 8) ] >>

(* Mbs Trade Information writes every byte where the model places it, and reads it from there *)
LayoutMbsTradeInformation ==
    \A at \in DOMAIN LaidMbsTradeInformation :
        LET laid == LaidMbsTradeInformation[at]
            read == DecodeMbsTradeInformation(laid.sent)
        IN  /\ EncodeMbsTradeInformation(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Mbs Trade Report Message laid out: what each field holds, and the bytes the model sends it as *)
LaidMbsTradeReportMessage ==
    << [ value |-> [ messageHeader             |-> LaidMessageHeader2[1].value,
                     mbsLabel                  |-> LaidMbsLabel[1].value,
                     originalDisseminationDate |-> LaidOriginalDisseminationDate2[1].value,
                     mbsTradeInformation       |-> LaidMbsTradeInformation[1].value,
                     changeIndicator           |-> Placed(125, 1) ],
         sent  |-> LaidMessageHeader2[1].sent \o LaidMbsLabel[1].sent \o LaidOriginalDisseminationDate2[1].sent \o LaidMbsTradeInformation[1].sent \o Placed(125, 1) ] >>

(* Mbs Trade Report Message writes every byte where the model places it, and reads it from there *)
LayoutMbsTradeReportMessage ==
    \A at \in DOMAIN LaidMbsTradeReportMessage :
        LET laid == LaidMbsTradeReportMessage[at]
            read == DecodeMbsTradeReportMessage(laid.sent)
        IN  /\ EncodeMbsTradeReportMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Datetime laid out: what each field holds, and the bytes the model sends it as *)
LaidDatetime3 ==
    << [ value |-> [ year   |-> Placed(1, 4),
                     month  |-> Placed(5, 2),
                     day    |-> Placed(7, 2),
                     hour   |-> Placed(9, 2),
                     minute |-> Placed(11, 2),
                     second |-> Placed(13, 2) ],
         sent  |-> Placed(1, 14) ] >>

(* Datetime writes every byte where the model places it, and reads it from there *)
LayoutDatetime3 ==
    \A at \in DOMAIN LaidDatetime3 :
        LET laid == LaidDatetime3[at]
            read == DecodeDatetime3(laid.sent)
        IN  /\ EncodeDatetime3(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Message Header laid out: what each field holds, and the bytes the model sends it as *)
LaidMessageHeader3 ==
    << [ value |-> [ tradeIdentifier          |-> Placed(1, 7),
                     marketCenterOriginatorId |-> Placed(8, 1),
                     datetime                 |-> LaidDatetime3[1].value ],
         sent  |-> Placed(1, 8) \o LaidDatetime3[1].sent ] >>

(* Message Header writes every byte where the model places it, and reads it from there *)
LayoutMessageHeader3 ==
    \A at \in DOMAIN LaidMessageHeader3 :
        LET laid == LaidMessageHeader3[at]
            read == DecodeMessageHeader3(laid.sent)
        IN  /\ EncodeMessageHeader3(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Label laid out: what each field holds, and the bytes the model sends it as *)
LaidLabel2 ==
    << [ value |-> [ symbol         |-> Placed(1, 14),
                     cusip          |-> Placed(15, 9),
                     bsym           |-> Placed(24, 12),
                     subProductType |-> Placed(36, 5) ],
         sent  |-> Placed(1, 40) ] >>

(* Label writes every byte where the model places it, and reads it from there *)
LayoutLabel2 ==
    \A at \in DOMAIN LaidLabel2 :
        LET laid == LaidLabel2[at]
            read == DecodeLabel2(laid.sent)
        IN  /\ EncodeLabel2(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Original Dissemination Date laid out: what each field holds, and the bytes the model sends it as *)
LaidOriginalDisseminationDate3 ==
    << [ value |-> [ year  |-> Placed(1, 4),
                     month |-> Placed(5, 2),
                     day   |-> Placed(7, 2) ],
         sent  |-> Placed(1, 8) ] >>

(* Original Dissemination Date writes every byte where the model places it, and reads it from there *)
LayoutOriginalDisseminationDate3 ==
    \A at \in DOMAIN LaidOriginalDisseminationDate3 :
        LET laid == LaidOriginalDisseminationDate3[at]
            read == DecodeOriginalDisseminationDate3(laid.sent)
        IN  /\ EncodeOriginalDisseminationDate3(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Execution Datetime laid out: what each field holds, and the bytes the model sends it as *)
LaidExecutionDatetime3 ==
    << [ value |-> [ year   |-> Placed(1, 4),
                     month  |-> Placed(5, 2),
                     day    |-> Placed(7, 2),
                     hour   |-> Placed(9, 2),
                     minute |-> Placed(11, 2),
                     second |-> Placed(13, 2) ],
         sent  |-> Placed(1, 14) ] >>

(* Execution Datetime writes every byte where the model places it, and reads it from there *)
LayoutExecutionDatetime3 ==
    \A at \in DOMAIN LaidExecutionDatetime3 :
        LET laid == LaidExecutionDatetime3[at]
            read == DecodeExecutionDatetime3(laid.sent)
        IN  /\ EncodeExecutionDatetime3(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Settlement Date laid out: what each field holds, and the bytes the model sends it as *)
LaidSettlementDate3 ==
    << [ value |-> [ year  |-> Placed(1, 4),
                     month |-> Placed(5, 2),
                     day   |-> Placed(7, 2) ],
         sent  |-> Placed(1, 8) ] >>

(* Settlement Date writes every byte where the model places it, and reads it from there *)
LayoutSettlementDate3 ==
    \A at \in DOMAIN LaidSettlementDate3 :
        LET laid == LaidSettlementDate3[at]
            read == DecodeSettlementDate3(laid.sent)
        IN  /\ EncodeSettlementDate3(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Original Trade Information laid out: what each field holds, and the bytes the model sends it as *)
LaidOriginalTradeInformation ==
    << [ value |-> [ quantityIndicator     |-> Placed(1, 1),
                     quantity              |-> Placed(2, 14),
                     price                 |-> Placed(16, 11),
                     remuneration          |-> Placed(27, 1),
                     specialPriceIndicator |-> Placed(28, 1),
                     side                  |-> Placed(29, 1),
                     asOfIndicator         |-> Placed(30, 1),
                     executionDatetime     |-> LaidExecutionDatetime3[1].value,
                     futureUse             |-> Placed(45, 2),
                     saleCondition3        |-> Placed(47, 1),
                     saleCondition4        |-> Placed(48, 1),
                     settlementDate        |-> LaidSettlementDate3[1].value,
                     factor                |-> Placed(57, 12),
                     reportingPartyType    |-> Placed(69, 1),
                     contraPartyType       |-> Placed(70, 1),
                     atsIndicator          |-> Placed(71, 1),
                     allocations           |-> Placed(72, 5) ],
         sent  |-> Placed(1, 30) \o LaidExecutionDatetime3[1].sent \o Placed(45, 4) \o LaidSettlementDate3[1].sent \o Placed(57, 20) ] >>

(* Original Trade Information writes every byte where the model places it, and reads it from there *)
LayoutOriginalTradeInformation ==
    \A at \in DOMAIN LaidOriginalTradeInformation :
        LET laid == LaidOriginalTradeInformation[at]
            read == DecodeOriginalTradeInformation(laid.sent)
        IN  /\ EncodeOriginalTradeInformation(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Trade Summary Information laid out: what each field holds, and the bytes the model sends it as *)
LaidTradeSummaryInformation ==
    << [ value |-> [ highPrice       |-> Placed(1, 11),
                     lowPrice        |-> Placed(12, 11),
                     lastSalePrice   |-> Placed(23, 11),
                     changeIndicator |-> Placed(34, 1) ],
         sent  |-> Placed(1, 34) ] >>

(* Trade Summary Information writes every byte where the model places it, and reads it from there *)
LayoutTradeSummaryInformation ==
    \A at \in DOMAIN LaidTradeSummaryInformation :
        LET laid == LaidTradeSummaryInformation[at]
            read == DecodeTradeSummaryInformation(laid.sent)
        IN  /\ EncodeTradeSummaryInformation(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Trade Cancel Message laid out: what each field holds, and the bytes the model sends it as *)
LaidTradeCancelMessage ==
    << [ value |-> [ messageHeader             |-> LaidMessageHeader3[1].value,
                     label                     |-> LaidLabel2[1].value,
                     originalDisseminationDate |-> LaidOriginalDisseminationDate3[1].value,
                     originalTradeIdentifier   |-> Placed(71, 7),
                     reportFunction            |-> Placed(78, 1),
                     originalTradeInformation  |-> LaidOriginalTradeInformation[1].value,
                     tradeSummaryInformation   |-> LaidTradeSummaryInformation[1].value ],
         sent  |-> LaidMessageHeader3[1].sent \o LaidLabel2[1].sent \o LaidOriginalDisseminationDate3[1].sent \o Placed(71, 8) \o LaidOriginalTradeInformation[1].sent \o LaidTradeSummaryInformation[1].sent ] >>

(* Trade Cancel Message writes every byte where the model places it, and reads it from there *)
LayoutTradeCancelMessage ==
    \A at \in DOMAIN LaidTradeCancelMessage :
        LET laid == LaidTradeCancelMessage[at]
            read == DecodeTradeCancelMessage(laid.sent)
        IN  /\ EncodeTradeCancelMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Datetime laid out: what each field holds, and the bytes the model sends it as *)
LaidDatetime4 ==
    << [ value |-> [ year   |-> Placed(1, 4),
                     month  |-> Placed(5, 2),
                     day    |-> Placed(7, 2),
                     hour   |-> Placed(9, 2),
                     minute |-> Placed(11, 2),
                     second |-> Placed(13, 2) ],
         sent  |-> Placed(1, 14) ] >>

(* Datetime writes every byte where the model places it, and reads it from there *)
LayoutDatetime4 ==
    \A at \in DOMAIN LaidDatetime4 :
        LET laid == LaidDatetime4[at]
            read == DecodeDatetime4(laid.sent)
        IN  /\ EncodeDatetime4(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Message Header laid out: what each field holds, and the bytes the model sends it as *)
LaidMessageHeader4 ==
    << [ value |-> [ tradeIdentifier          |-> Placed(1, 7),
                     marketCenterOriginatorId |-> Placed(8, 1),
                     datetime                 |-> LaidDatetime4[1].value ],
         sent  |-> Placed(1, 8) \o LaidDatetime4[1].sent ] >>

(* Message Header writes every byte where the model places it, and reads it from there *)
LayoutMessageHeader4 ==
    \A at \in DOMAIN LaidMessageHeader4 :
        LET laid == LaidMessageHeader4[at]
            read == DecodeMessageHeader4(laid.sent)
        IN  /\ EncodeMessageHeader4(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Mbs Label laid out: what each field holds, and the bytes the model sends it as *)
LaidMbsLabel2 ==
    << [ value |-> [ rdid           |-> Placed(1, 25),
                     subProductType |-> Placed(26, 5) ],
         sent  |-> Placed(1, 30) ] >>

(* Mbs Label writes every byte where the model places it, and reads it from there *)
LayoutMbsLabel2 ==
    \A at \in DOMAIN LaidMbsLabel2 :
        LET laid == LaidMbsLabel2[at]
            read == DecodeMbsLabel2(laid.sent)
        IN  /\ EncodeMbsLabel2(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Original Dissemination Date laid out: what each field holds, and the bytes the model sends it as *)
LaidOriginalDisseminationDate4 ==
    << [ value |-> [ year  |-> Placed(1, 4),
                     month |-> Placed(5, 2),
                     day   |-> Placed(7, 2) ],
         sent  |-> Placed(1, 8) ] >>

(* Original Dissemination Date writes every byte where the model places it, and reads it from there *)
LayoutOriginalDisseminationDate4 ==
    \A at \in DOMAIN LaidOriginalDisseminationDate4 :
        LET laid == LaidOriginalDisseminationDate4[at]
            read == DecodeOriginalDisseminationDate4(laid.sent)
        IN  /\ EncodeOriginalDisseminationDate4(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Execution Datetime laid out: what each field holds, and the bytes the model sends it as *)
LaidExecutionDatetime4 ==
    << [ value |-> [ year   |-> Placed(1, 4),
                     month  |-> Placed(5, 2),
                     day    |-> Placed(7, 2),
                     hour   |-> Placed(9, 2),
                     minute |-> Placed(11, 2),
                     second |-> Placed(13, 2) ],
         sent  |-> Placed(1, 14) ] >>

(* Execution Datetime writes every byte where the model places it, and reads it from there *)
LayoutExecutionDatetime4 ==
    \A at \in DOMAIN LaidExecutionDatetime4 :
        LET laid == LaidExecutionDatetime4[at]
            read == DecodeExecutionDatetime4(laid.sent)
        IN  /\ EncodeExecutionDatetime4(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Settlement Date laid out: what each field holds, and the bytes the model sends it as *)
LaidSettlementDate4 ==
    << [ value |-> [ year  |-> Placed(1, 4),
                     month |-> Placed(5, 2),
                     day   |-> Placed(7, 2) ],
         sent  |-> Placed(1, 8) ] >>

(* Settlement Date writes every byte where the model places it, and reads it from there *)
LayoutSettlementDate4 ==
    \A at \in DOMAIN LaidSettlementDate4 :
        LET laid == LaidSettlementDate4[at]
            read == DecodeSettlementDate4(laid.sent)
        IN  /\ EncodeSettlementDate4(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Mbs Original Trade Information laid out: what each field holds, and the bytes the model sends it as *)
LaidMbsOriginalTradeInformation ==
    << [ value |-> [ quantityIndicator     |-> Placed(1, 1),
                     quantity              |-> Placed(2, 14),
                     price                 |-> Placed(16, 11),
                     remuneration          |-> Placed(27, 1),
                     specialPriceIndicator |-> Placed(28, 1),
                     side                  |-> Placed(29, 1),
                     asOfIndicator         |-> Placed(30, 1),
                     executionDatetime     |-> LaidExecutionDatetime4[1].value,
                     futureUse             |-> Placed(45, 2),
                     saleCondition3        |-> Placed(47, 1),
                     saleCondition4        |-> Placed(48, 1),
                     settlementDate        |-> LaidSettlementDate4[1].value,
                     reportingPartyType    |-> Placed(57, 1),
                     contraPartyType       |-> Placed(58, 1),
                     atsIndicator          |-> Placed(59, 1),
                     allocations           |-> Placed(60, 5) ],
         sent  |-> Placed(1, 30) \o LaidExecutionDatetime4[1].sent \o Placed(45, 4) \o LaidSettlementDate4[1].sent \o Placed(57, 8) ] >>

(* Mbs Original Trade Information writes every byte where the model places it, and reads it from there *)
LayoutMbsOriginalTradeInformation ==
    \A at \in DOMAIN LaidMbsOriginalTradeInformation :
        LET laid == LaidMbsOriginalTradeInformation[at]
            read == DecodeMbsOriginalTradeInformation(laid.sent)
        IN  /\ EncodeMbsOriginalTradeInformation(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Trade Summary Information laid out: what each field holds, and the bytes the model sends it as *)
LaidTradeSummaryInformation2 ==
    << [ value |-> [ highPrice       |-> Placed(1, 11),
                     lowPrice        |-> Placed(12, 11),
                     lastSalePrice   |-> Placed(23, 11),
                     changeIndicator |-> Placed(34, 1) ],
         sent  |-> Placed(1, 34) ] >>

(* Trade Summary Information writes every byte where the model places it, and reads it from there *)
LayoutTradeSummaryInformation2 ==
    \A at \in DOMAIN LaidTradeSummaryInformation2 :
        LET laid == LaidTradeSummaryInformation2[at]
            read == DecodeTradeSummaryInformation2(laid.sent)
        IN  /\ EncodeTradeSummaryInformation2(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Mbs Trade Cancel Message laid out: what each field holds, and the bytes the model sends it as *)
LaidMbsTradeCancelMessage ==
    << [ value |-> [ messageHeader               |-> LaidMessageHeader4[1].value,
                     mbsLabel                    |-> LaidMbsLabel2[1].value,
                     originalDisseminationDate   |-> LaidOriginalDisseminationDate4[1].value,
                     originalTradeIdentifier     |-> Placed(61, 7),
                     reportFunction              |-> Placed(68, 1),
                     mbsOriginalTradeInformation |-> LaidMbsOriginalTradeInformation[1].value,
                     tradeSummaryInformation     |-> LaidTradeSummaryInformation2[1].value ],
         sent  |-> LaidMessageHeader4[1].sent \o LaidMbsLabel2[1].sent \o LaidOriginalDisseminationDate4[1].sent \o Placed(61, 8) \o LaidMbsOriginalTradeInformation[1].sent \o LaidTradeSummaryInformation2[1].sent ] >>

(* Mbs Trade Cancel Message writes every byte where the model places it, and reads it from there *)
LayoutMbsTradeCancelMessage ==
    \A at \in DOMAIN LaidMbsTradeCancelMessage :
        LET laid == LaidMbsTradeCancelMessage[at]
            read == DecodeMbsTradeCancelMessage(laid.sent)
        IN  /\ EncodeMbsTradeCancelMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Datetime laid out: what each field holds, and the bytes the model sends it as *)
LaidDatetime5 ==
    << [ value |-> [ year   |-> Placed(1, 4),
                     month  |-> Placed(5, 2),
                     day    |-> Placed(7, 2),
                     hour   |-> Placed(9, 2),
                     minute |-> Placed(11, 2),
                     second |-> Placed(13, 2) ],
         sent  |-> Placed(1, 14) ] >>

(* Datetime writes every byte where the model places it, and reads it from there *)
LayoutDatetime5 ==
    \A at \in DOMAIN LaidDatetime5 :
        LET laid == LaidDatetime5[at]
            read == DecodeDatetime5(laid.sent)
        IN  /\ EncodeDatetime5(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Message Header laid out: what each field holds, and the bytes the model sends it as *)
LaidMessageHeader5 ==
    << [ value |-> [ tradeIdentifier          |-> Placed(1, 7),
                     marketCenterOriginatorId |-> Placed(8, 1),
                     datetime                 |-> LaidDatetime5[1].value ],
         sent  |-> Placed(1, 8) \o LaidDatetime5[1].sent ] >>

(* Message Header writes every byte where the model places it, and reads it from there *)
LayoutMessageHeader5 ==
    \A at \in DOMAIN LaidMessageHeader5 :
        LET laid == LaidMessageHeader5[at]
            read == DecodeMessageHeader5(laid.sent)
        IN  /\ EncodeMessageHeader5(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Label laid out: what each field holds, and the bytes the model sends it as *)
LaidLabel3 ==
    << [ value |-> [ symbol         |-> Placed(1, 14),
                     cusip          |-> Placed(15, 9),
                     bsym           |-> Placed(24, 12),
                     subProductType |-> Placed(36, 5) ],
         sent  |-> Placed(1, 40) ] >>

(* Label writes every byte where the model places it, and reads it from there *)
LayoutLabel3 ==
    \A at \in DOMAIN LaidLabel3 :
        LET laid == LaidLabel3[at]
            read == DecodeLabel3(laid.sent)
        IN  /\ EncodeLabel3(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Original Dissemination Date laid out: what each field holds, and the bytes the model sends it as *)
LaidOriginalDisseminationDate5 ==
    << [ value |-> [ year  |-> Placed(1, 4),
                     month |-> Placed(5, 2),
                     day   |-> Placed(7, 2) ],
         sent  |-> Placed(1, 8) ] >>

(* Original Dissemination Date writes every byte where the model places it, and reads it from there *)
LayoutOriginalDisseminationDate5 ==
    \A at \in DOMAIN LaidOriginalDisseminationDate5 :
        LET laid == LaidOriginalDisseminationDate5[at]
            read == DecodeOriginalDisseminationDate5(laid.sent)
        IN  /\ EncodeOriginalDisseminationDate5(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Execution Datetime laid out: what each field holds, and the bytes the model sends it as *)
LaidExecutionDatetime5 ==
    << [ value |-> [ year   |-> Placed(1, 4),
                     month  |-> Placed(5, 2),
                     day    |-> Placed(7, 2),
                     hour   |-> Placed(9, 2),
                     minute |-> Placed(11, 2),
                     second |-> Placed(13, 2) ],
         sent  |-> Placed(1, 14) ] >>

(* Execution Datetime writes every byte where the model places it, and reads it from there *)
LayoutExecutionDatetime5 ==
    \A at \in DOMAIN LaidExecutionDatetime5 :
        LET laid == LaidExecutionDatetime5[at]
            read == DecodeExecutionDatetime5(laid.sent)
        IN  /\ EncodeExecutionDatetime5(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Settlement Date laid out: what each field holds, and the bytes the model sends it as *)
LaidSettlementDate5 ==
    << [ value |-> [ year  |-> Placed(1, 4),
                     month |-> Placed(5, 2),
                     day   |-> Placed(7, 2) ],
         sent  |-> Placed(1, 8) ] >>

(* Settlement Date writes every byte where the model places it, and reads it from there *)
LayoutSettlementDate5 ==
    \A at \in DOMAIN LaidSettlementDate5 :
        LET laid == LaidSettlementDate5[at]
            read == DecodeSettlementDate5(laid.sent)
        IN  /\ EncodeSettlementDate5(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Original Trade Information laid out: what each field holds, and the bytes the model sends it as *)
LaidOriginalTradeInformation2 ==
    << [ value |-> [ quantityIndicator     |-> Placed(1, 1),
                     quantity              |-> Placed(2, 14),
                     price                 |-> Placed(16, 11),
                     remuneration          |-> Placed(27, 1),
                     specialPriceIndicator |-> Placed(28, 1),
                     side                  |-> Placed(29, 1),
                     asOfIndicator         |-> Placed(30, 1),
                     executionDatetime     |-> LaidExecutionDatetime5[1].value,
                     futureUse             |-> Placed(45, 2),
                     saleCondition3        |-> Placed(47, 1),
                     saleCondition4        |-> Placed(48, 1),
                     settlementDate        |-> LaidSettlementDate5[1].value,
                     factor                |-> Placed(57, 12),
                     reportingPartyType    |-> Placed(69, 1),
                     contraPartyType       |-> Placed(70, 1),
                     atsIndicator          |-> Placed(71, 1),
                     allocations           |-> Placed(72, 5) ],
         sent  |-> Placed(1, 30) \o LaidExecutionDatetime5[1].sent \o Placed(45, 4) \o LaidSettlementDate5[1].sent \o Placed(57, 20) ] >>

(* Original Trade Information writes every byte where the model places it, and reads it from there *)
LayoutOriginalTradeInformation2 ==
    \A at \in DOMAIN LaidOriginalTradeInformation2 :
        LET laid == LaidOriginalTradeInformation2[at]
            read == DecodeOriginalTradeInformation2(laid.sent)
        IN  /\ EncodeOriginalTradeInformation2(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Execution Datetime laid out: what each field holds, and the bytes the model sends it as *)
LaidExecutionDatetime6 ==
    << [ value |-> [ year   |-> Placed(1, 4),
                     month  |-> Placed(5, 2),
                     day    |-> Placed(7, 2),
                     hour   |-> Placed(9, 2),
                     minute |-> Placed(11, 2),
                     second |-> Placed(13, 2) ],
         sent  |-> Placed(1, 14) ] >>

(* Execution Datetime writes every byte where the model places it, and reads it from there *)
LayoutExecutionDatetime6 ==
    \A at \in DOMAIN LaidExecutionDatetime6 :
        LET laid == LaidExecutionDatetime6[at]
            read == DecodeExecutionDatetime6(laid.sent)
        IN  /\ EncodeExecutionDatetime6(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Settlement Date laid out: what each field holds, and the bytes the model sends it as *)
LaidSettlementDate6 ==
    << [ value |-> [ year  |-> Placed(1, 4),
                     month |-> Placed(5, 2),
                     day   |-> Placed(7, 2) ],
         sent  |-> Placed(1, 8) ] >>

(* Settlement Date writes every byte where the model places it, and reads it from there *)
LayoutSettlementDate6 ==
    \A at \in DOMAIN LaidSettlementDate6 :
        LET laid == LaidSettlementDate6[at]
            read == DecodeSettlementDate6(laid.sent)
        IN  /\ EncodeSettlementDate6(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Correction Trade Information laid out: what each field holds, and the bytes the model sends it as *)
LaidCorrectionTradeInformation ==
    << [ value |-> [ quantityIndicator     |-> Placed(1, 1),
                     quantity              |-> Placed(2, 14),
                     price                 |-> Placed(16, 11),
                     remuneration          |-> Placed(27, 1),
                     specialPriceIndicator |-> Placed(28, 1),
                     side                  |-> Placed(29, 1),
                     asOfIndicator         |-> Placed(30, 1),
                     executionDatetime     |-> LaidExecutionDatetime6[1].value,
                     futureUse             |-> Placed(45, 2),
                     saleCondition3        |-> Placed(47, 1),
                     saleCondition4        |-> Placed(48, 1),
                     settlementDate        |-> LaidSettlementDate6[1].value,
                     factor                |-> Placed(57, 12),
                     reportingPartyType    |-> Placed(69, 1),
                     contraPartyType       |-> Placed(70, 1),
                     atsIndicator          |-> Placed(71, 1),
                     allocations           |-> Placed(72, 5) ],
         sent  |-> Placed(1, 30) \o LaidExecutionDatetime6[1].sent \o Placed(45, 4) \o LaidSettlementDate6[1].sent \o Placed(57, 20) ] >>

(* Correction Trade Information writes every byte where the model places it, and reads it from there *)
LayoutCorrectionTradeInformation ==
    \A at \in DOMAIN LaidCorrectionTradeInformation :
        LET laid == LaidCorrectionTradeInformation[at]
            read == DecodeCorrectionTradeInformation(laid.sent)
        IN  /\ EncodeCorrectionTradeInformation(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Trade Summary Information laid out: what each field holds, and the bytes the model sends it as *)
LaidTradeSummaryInformation3 ==
    << [ value |-> [ highPrice       |-> Placed(1, 11),
                     lowPrice        |-> Placed(12, 11),
                     lastSalePrice   |-> Placed(23, 11),
                     changeIndicator |-> Placed(34, 1) ],
         sent  |-> Placed(1, 34) ] >>

(* Trade Summary Information writes every byte where the model places it, and reads it from there *)
LayoutTradeSummaryInformation3 ==
    \A at \in DOMAIN LaidTradeSummaryInformation3 :
        LET laid == LaidTradeSummaryInformation3[at]
            read == DecodeTradeSummaryInformation3(laid.sent)
        IN  /\ EncodeTradeSummaryInformation3(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Trade Correction Message laid out: what each field holds, and the bytes the model sends it as *)
LaidTradeCorrectionMessage ==
    << [ value |-> [ messageHeader              |-> LaidMessageHeader5[1].value,
                     label                      |-> LaidLabel3[1].value,
                     originalDisseminationDate  |-> LaidOriginalDisseminationDate5[1].value,
                     originalTradeIdentifier    |-> Placed(71, 7),
                     reportFunction             |-> Placed(78, 1),
                     originalTradeInformation   |-> LaidOriginalTradeInformation2[1].value,
                     correctionTradeInformation |-> LaidCorrectionTradeInformation[1].value,
                     tradeSummaryInformation    |-> LaidTradeSummaryInformation3[1].value ],
         sent  |-> LaidMessageHeader5[1].sent \o LaidLabel3[1].sent \o LaidOriginalDisseminationDate5[1].sent \o Placed(71, 8) \o LaidOriginalTradeInformation2[1].sent \o LaidCorrectionTradeInformation[1].sent \o LaidTradeSummaryInformation3[1].sent ] >>

(* Trade Correction Message writes every byte where the model places it, and reads it from there *)
LayoutTradeCorrectionMessage ==
    \A at \in DOMAIN LaidTradeCorrectionMessage :
        LET laid == LaidTradeCorrectionMessage[at]
            read == DecodeTradeCorrectionMessage(laid.sent)
        IN  /\ EncodeTradeCorrectionMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Datetime laid out: what each field holds, and the bytes the model sends it as *)
LaidDatetime6 ==
    << [ value |-> [ year   |-> Placed(1, 4),
                     month  |-> Placed(5, 2),
                     day    |-> Placed(7, 2),
                     hour   |-> Placed(9, 2),
                     minute |-> Placed(11, 2),
                     second |-> Placed(13, 2) ],
         sent  |-> Placed(1, 14) ] >>

(* Datetime writes every byte where the model places it, and reads it from there *)
LayoutDatetime6 ==
    \A at \in DOMAIN LaidDatetime6 :
        LET laid == LaidDatetime6[at]
            read == DecodeDatetime6(laid.sent)
        IN  /\ EncodeDatetime6(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Message Header laid out: what each field holds, and the bytes the model sends it as *)
LaidMessageHeader6 ==
    << [ value |-> [ tradeIdentifier          |-> Placed(1, 7),
                     marketCenterOriginatorId |-> Placed(8, 1),
                     datetime                 |-> LaidDatetime6[1].value ],
         sent  |-> Placed(1, 8) \o LaidDatetime6[1].sent ] >>

(* Message Header writes every byte where the model places it, and reads it from there *)
LayoutMessageHeader6 ==
    \A at \in DOMAIN LaidMessageHeader6 :
        LET laid == LaidMessageHeader6[at]
            read == DecodeMessageHeader6(laid.sent)
        IN  /\ EncodeMessageHeader6(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Mbs Label laid out: what each field holds, and the bytes the model sends it as *)
LaidMbsLabel3 ==
    << [ value |-> [ rdid           |-> Placed(1, 25),
                     subProductType |-> Placed(26, 5) ],
         sent  |-> Placed(1, 30) ] >>

(* Mbs Label writes every byte where the model places it, and reads it from there *)
LayoutMbsLabel3 ==
    \A at \in DOMAIN LaidMbsLabel3 :
        LET laid == LaidMbsLabel3[at]
            read == DecodeMbsLabel3(laid.sent)
        IN  /\ EncodeMbsLabel3(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Original Dissemination Date laid out: what each field holds, and the bytes the model sends it as *)
LaidOriginalDisseminationDate6 ==
    << [ value |-> [ year  |-> Placed(1, 4),
                     month |-> Placed(5, 2),
                     day   |-> Placed(7, 2) ],
         sent  |-> Placed(1, 8) ] >>

(* Original Dissemination Date writes every byte where the model places it, and reads it from there *)
LayoutOriginalDisseminationDate6 ==
    \A at \in DOMAIN LaidOriginalDisseminationDate6 :
        LET laid == LaidOriginalDisseminationDate6[at]
            read == DecodeOriginalDisseminationDate6(laid.sent)
        IN  /\ EncodeOriginalDisseminationDate6(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Execution Datetime laid out: what each field holds, and the bytes the model sends it as *)
LaidExecutionDatetime7 ==
    << [ value |-> [ year   |-> Placed(1, 4),
                     month  |-> Placed(5, 2),
                     day    |-> Placed(7, 2),
                     hour   |-> Placed(9, 2),
                     minute |-> Placed(11, 2),
                     second |-> Placed(13, 2) ],
         sent  |-> Placed(1, 14) ] >>

(* Execution Datetime writes every byte where the model places it, and reads it from there *)
LayoutExecutionDatetime7 ==
    \A at \in DOMAIN LaidExecutionDatetime7 :
        LET laid == LaidExecutionDatetime7[at]
            read == DecodeExecutionDatetime7(laid.sent)
        IN  /\ EncodeExecutionDatetime7(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Settlement Date laid out: what each field holds, and the bytes the model sends it as *)
LaidSettlementDate7 ==
    << [ value |-> [ year  |-> Placed(1, 4),
                     month |-> Placed(5, 2),
                     day   |-> Placed(7, 2) ],
         sent  |-> Placed(1, 8) ] >>

(* Settlement Date writes every byte where the model places it, and reads it from there *)
LayoutSettlementDate7 ==
    \A at \in DOMAIN LaidSettlementDate7 :
        LET laid == LaidSettlementDate7[at]
            read == DecodeSettlementDate7(laid.sent)
        IN  /\ EncodeSettlementDate7(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Mbs Original Trade Information laid out: what each field holds, and the bytes the model sends it as *)
LaidMbsOriginalTradeInformation2 ==
    << [ value |-> [ quantityIndicator     |-> Placed(1, 1),
                     quantity              |-> Placed(2, 14),
                     price                 |-> Placed(16, 11),
                     remuneration          |-> Placed(27, 1),
                     specialPriceIndicator |-> Placed(28, 1),
                     side                  |-> Placed(29, 1),
                     asOfIndicator         |-> Placed(30, 1),
                     executionDatetime     |-> LaidExecutionDatetime7[1].value,
                     futureUse             |-> Placed(45, 2),
                     saleCondition3        |-> Placed(47, 1),
                     saleCondition4        |-> Placed(48, 1),
                     settlementDate        |-> LaidSettlementDate7[1].value,
                     reportingPartyType    |-> Placed(57, 1),
                     contraPartyType       |-> Placed(58, 1),
                     atsIndicator          |-> Placed(59, 1),
                     allocations           |-> Placed(60, 5) ],
         sent  |-> Placed(1, 30) \o LaidExecutionDatetime7[1].sent \o Placed(45, 4) \o LaidSettlementDate7[1].sent \o Placed(57, 8) ] >>

(* Mbs Original Trade Information writes every byte where the model places it, and reads it from there *)
LayoutMbsOriginalTradeInformation2 ==
    \A at \in DOMAIN LaidMbsOriginalTradeInformation2 :
        LET laid == LaidMbsOriginalTradeInformation2[at]
            read == DecodeMbsOriginalTradeInformation2(laid.sent)
        IN  /\ EncodeMbsOriginalTradeInformation2(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Execution Datetime laid out: what each field holds, and the bytes the model sends it as *)
LaidExecutionDatetime8 ==
    << [ value |-> [ year   |-> Placed(1, 4),
                     month  |-> Placed(5, 2),
                     day    |-> Placed(7, 2),
                     hour   |-> Placed(9, 2),
                     minute |-> Placed(11, 2),
                     second |-> Placed(13, 2) ],
         sent  |-> Placed(1, 14) ] >>

(* Execution Datetime writes every byte where the model places it, and reads it from there *)
LayoutExecutionDatetime8 ==
    \A at \in DOMAIN LaidExecutionDatetime8 :
        LET laid == LaidExecutionDatetime8[at]
            read == DecodeExecutionDatetime8(laid.sent)
        IN  /\ EncodeExecutionDatetime8(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Settlement Date laid out: what each field holds, and the bytes the model sends it as *)
LaidSettlementDate8 ==
    << [ value |-> [ year  |-> Placed(1, 4),
                     month |-> Placed(5, 2),
                     day   |-> Placed(7, 2) ],
         sent  |-> Placed(1, 8) ] >>

(* Settlement Date writes every byte where the model places it, and reads it from there *)
LayoutSettlementDate8 ==
    \A at \in DOMAIN LaidSettlementDate8 :
        LET laid == LaidSettlementDate8[at]
            read == DecodeSettlementDate8(laid.sent)
        IN  /\ EncodeSettlementDate8(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Mbs Correction Trade Information laid out: what each field holds, and the bytes the model sends it as *)
LaidMbsCorrectionTradeInformation ==
    << [ value |-> [ quantityIndicator     |-> Placed(1, 1),
                     quantity              |-> Placed(2, 14),
                     price                 |-> Placed(16, 11),
                     remuneration          |-> Placed(27, 1),
                     specialPriceIndicator |-> Placed(28, 1),
                     side                  |-> Placed(29, 1),
                     asOfIndicator         |-> Placed(30, 1),
                     executionDatetime     |-> LaidExecutionDatetime8[1].value,
                     futureUse             |-> Placed(45, 2),
                     saleCondition3        |-> Placed(47, 1),
                     saleCondition4        |-> Placed(48, 1),
                     settlementDate        |-> LaidSettlementDate8[1].value,
                     reportingPartyType    |-> Placed(57, 1),
                     contraPartyType       |-> Placed(58, 1),
                     atsIndicator          |-> Placed(59, 1),
                     allocations           |-> Placed(60, 5) ],
         sent  |-> Placed(1, 30) \o LaidExecutionDatetime8[1].sent \o Placed(45, 4) \o LaidSettlementDate8[1].sent \o Placed(57, 8) ] >>

(* Mbs Correction Trade Information writes every byte where the model places it, and reads it from there *)
LayoutMbsCorrectionTradeInformation ==
    \A at \in DOMAIN LaidMbsCorrectionTradeInformation :
        LET laid == LaidMbsCorrectionTradeInformation[at]
            read == DecodeMbsCorrectionTradeInformation(laid.sent)
        IN  /\ EncodeMbsCorrectionTradeInformation(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Trade Summary Information laid out: what each field holds, and the bytes the model sends it as *)
LaidTradeSummaryInformation4 ==
    << [ value |-> [ highPrice       |-> Placed(1, 11),
                     lowPrice        |-> Placed(12, 11),
                     lastSalePrice   |-> Placed(23, 11),
                     changeIndicator |-> Placed(34, 1) ],
         sent  |-> Placed(1, 34) ] >>

(* Trade Summary Information writes every byte where the model places it, and reads it from there *)
LayoutTradeSummaryInformation4 ==
    \A at \in DOMAIN LaidTradeSummaryInformation4 :
        LET laid == LaidTradeSummaryInformation4[at]
            read == DecodeTradeSummaryInformation4(laid.sent)
        IN  /\ EncodeTradeSummaryInformation4(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Mbs Trade Correction Message laid out: what each field holds, and the bytes the model sends it as *)
LaidMbsTradeCorrectionMessage ==
    << [ value |-> [ messageHeader                 |-> LaidMessageHeader6[1].value,
                     mbsLabel                      |-> LaidMbsLabel3[1].value,
                     originalDisseminationDate     |-> LaidOriginalDisseminationDate6[1].value,
                     originalTradeIdentifier       |-> Placed(61, 7),
                     reportFunction                |-> Placed(68, 1),
                     mbsOriginalTradeInformation   |-> LaidMbsOriginalTradeInformation2[1].value,
                     mbsCorrectionTradeInformation |-> LaidMbsCorrectionTradeInformation[1].value,
                     tradeSummaryInformation       |-> LaidTradeSummaryInformation4[1].value ],
         sent  |-> LaidMessageHeader6[1].sent \o LaidMbsLabel3[1].sent \o LaidOriginalDisseminationDate6[1].sent \o Placed(61, 8) \o LaidMbsOriginalTradeInformation2[1].sent \o LaidMbsCorrectionTradeInformation[1].sent \o LaidTradeSummaryInformation4[1].sent ] >>

(* Mbs Trade Correction Message writes every byte where the model places it, and reads it from there *)
LayoutMbsTradeCorrectionMessage ==
    \A at \in DOMAIN LaidMbsTradeCorrectionMessage :
        LET laid == LaidMbsTradeCorrectionMessage[at]
            read == DecodeMbsTradeCorrectionMessage(laid.sent)
        IN  /\ EncodeMbsTradeCorrectionMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Trade Message laid out: what each field holds, and the bytes the model sends it as *)
LaidTradeMessage ==
    << [ value |-> [ tradeMessagePayload |-> [tag |-> TradeReportMessageCode, body |-> LaidTradeReportMessage[1].value] ],
         sent  |-> <<77>> \o LaidTradeReportMessage[1].sent ],
       [ value |-> [ tradeMessagePayload |-> [tag |-> MbsTradeReportMessageCode, body |-> LaidMbsTradeReportMessage[1].value] ],
         sent  |-> <<80>> \o LaidMbsTradeReportMessage[1].sent ],
       [ value |-> [ tradeMessagePayload |-> [tag |-> TradeCancelMessageCode, body |-> LaidTradeCancelMessage[1].value] ],
         sent  |-> <<78>> \o LaidTradeCancelMessage[1].sent ],
       [ value |-> [ tradeMessagePayload |-> [tag |-> MbsTradeCancelMessageCode, body |-> LaidMbsTradeCancelMessage[1].value] ],
         sent  |-> <<81>> \o LaidMbsTradeCancelMessage[1].sent ],
       [ value |-> [ tradeMessagePayload |-> [tag |-> TradeCorrectionMessageCode, body |-> LaidTradeCorrectionMessage[1].value] ],
         sent  |-> <<79>> \o LaidTradeCorrectionMessage[1].sent ],
       [ value |-> [ tradeMessagePayload |-> [tag |-> MbsTradeCorrectionMessageCode, body |-> LaidMbsTradeCorrectionMessage[1].value] ],
         sent  |-> <<82>> \o LaidMbsTradeCorrectionMessage[1].sent ] >>

(* Trade Message writes every byte where the model places it, and reads it from there *)
LayoutTradeMessage ==
    \A at \in DOMAIN LaidTradeMessage :
        LET laid == LaidTradeMessage[at]
            read == DecodeTradeMessage(laid.sent)
        IN  /\ EncodeTradeMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Datetime laid out: what each field holds, and the bytes the model sends it as *)
LaidDatetime7 ==
    << [ value |-> [ year   |-> Placed(1, 4),
                     month  |-> Placed(5, 2),
                     day    |-> Placed(7, 2),
                     hour   |-> Placed(9, 2),
                     minute |-> Placed(11, 2),
                     second |-> Placed(13, 2) ],
         sent  |-> Placed(1, 14) ] >>

(* Datetime writes every byte where the model places it, and reads it from there *)
LayoutDatetime7 ==
    \A at \in DOMAIN LaidDatetime7 :
        LET laid == LaidDatetime7[at]
            read == DecodeDatetime7(laid.sent)
        IN  /\ EncodeDatetime7(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Message Header laid out: what each field holds, and the bytes the model sends it as *)
LaidMessageHeader7 ==
    << [ value |-> [ tradeIdentifier          |-> Placed(1, 7),
                     marketCenterOriginatorId |-> Placed(8, 1),
                     datetime                 |-> LaidDatetime7[1].value ],
         sent  |-> Placed(1, 8) \o LaidDatetime7[1].sent ] >>

(* Message Header writes every byte where the model places it, and reads it from there *)
LayoutMessageHeader7 ==
    \A at \in DOMAIN LaidMessageHeader7 :
        LET laid == LaidMessageHeader7[at]
            read == DecodeMessageHeader7(laid.sent)
        IN  /\ EncodeMessageHeader7(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Label laid out: what each field holds, and the bytes the model sends it as *)
LaidLabel4 ==
    << [ value |-> [ symbol         |-> Placed(1, 14),
                     cusip          |-> Placed(15, 9),
                     bsym           |-> Placed(24, 12),
                     subProductType |-> Placed(36, 5) ],
         sent  |-> Placed(1, 40) ] >>

(* Label writes every byte where the model places it, and reads it from there *)
LayoutLabel4 ==
    \A at \in DOMAIN LaidLabel4 :
        LET laid == LaidLabel4[at]
            read == DecodeLabel4(laid.sent)
        IN  /\ EncodeLabel4(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Daily Trade Summary Message laid out: what each field holds, and the bytes the model sends it as *)
LaidDailyTradeSummaryMessage ==
    << [ value |-> [ messageHeader   |-> LaidMessageHeader7[1].value,
                     label           |-> LaidLabel4[1].value,
                     dailyHighPrice  |-> Placed(63, 11),
                     dailyLowPrice   |-> Placed(74, 11),
                     dailyClosePrice |-> Placed(85, 11) ],
         sent  |-> LaidMessageHeader7[1].sent \o LaidLabel4[1].sent \o Placed(63, 33) ] >>

(* Daily Trade Summary Message writes every byte where the model places it, and reads it from there *)
LayoutDailyTradeSummaryMessage ==
    \A at \in DOMAIN LaidDailyTradeSummaryMessage :
        LET laid == LaidDailyTradeSummaryMessage[at]
            read == DecodeDailyTradeSummaryMessage(laid.sent)
        IN  /\ EncodeDailyTradeSummaryMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Datetime laid out: what each field holds, and the bytes the model sends it as *)
LaidDatetime8 ==
    << [ value |-> [ year   |-> Placed(1, 4),
                     month  |-> Placed(5, 2),
                     day    |-> Placed(7, 2),
                     hour   |-> Placed(9, 2),
                     minute |-> Placed(11, 2),
                     second |-> Placed(13, 2) ],
         sent  |-> Placed(1, 14) ] >>

(* Datetime writes every byte where the model places it, and reads it from there *)
LayoutDatetime8 ==
    \A at \in DOMAIN LaidDatetime8 :
        LET laid == LaidDatetime8[at]
            read == DecodeDatetime8(laid.sent)
        IN  /\ EncodeDatetime8(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Message Header laid out: what each field holds, and the bytes the model sends it as *)
LaidMessageHeader8 ==
    << [ value |-> [ tradeIdentifier          |-> Placed(1, 7),
                     marketCenterOriginatorId |-> Placed(8, 1),
                     datetime                 |-> LaidDatetime8[1].value ],
         sent  |-> Placed(1, 8) \o LaidDatetime8[1].sent ] >>

(* Message Header writes every byte where the model places it, and reads it from there *)
LayoutMessageHeader8 ==
    \A at \in DOMAIN LaidMessageHeader8 :
        LET laid == LaidMessageHeader8[at]
            read == DecodeMessageHeader8(laid.sent)
        IN  /\ EncodeMessageHeader8(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Mbs Label laid out: what each field holds, and the bytes the model sends it as *)
LaidMbsLabel4 ==
    << [ value |-> [ rdid           |-> Placed(1, 25),
                     subProductType |-> Placed(26, 5) ],
         sent  |-> Placed(1, 30) ] >>

(* Mbs Label writes every byte where the model places it, and reads it from there *)
LayoutMbsLabel4 ==
    \A at \in DOMAIN LaidMbsLabel4 :
        LET laid == LaidMbsLabel4[at]
            read == DecodeMbsLabel4(laid.sent)
        IN  /\ EncodeMbsLabel4(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Mbs Daily Trade Summary Message laid out: what each field holds, and the bytes the model sends it as *)
LaidMbsDailyTradeSummaryMessage ==
    << [ value |-> [ messageHeader   |-> LaidMessageHeader8[1].value,
                     mbsLabel        |-> LaidMbsLabel4[1].value,
                     dailyHighPrice  |-> Placed(53, 11),
                     dailyLowPrice   |-> Placed(64, 11),
                     dailyClosePrice |-> Placed(75, 11) ],
         sent  |-> LaidMessageHeader8[1].sent \o LaidMbsLabel4[1].sent \o Placed(53, 33) ] >>

(* Mbs Daily Trade Summary Message writes every byte where the model places it, and reads it from there *)
LayoutMbsDailyTradeSummaryMessage ==
    \A at \in DOMAIN LaidMbsDailyTradeSummaryMessage :
        LET laid == LaidMbsDailyTradeSummaryMessage[at]
            read == DecodeMbsDailyTradeSummaryMessage(laid.sent)
        IN  /\ EncodeMbsDailyTradeSummaryMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Datetime laid out: what each field holds, and the bytes the model sends it as *)
LaidDatetime9 ==
    << [ value |-> [ year   |-> Placed(1, 4),
                     month  |-> Placed(5, 2),
                     day    |-> Placed(7, 2),
                     hour   |-> Placed(9, 2),
                     minute |-> Placed(11, 2),
                     second |-> Placed(13, 2) ],
         sent  |-> Placed(1, 14) ] >>

(* Datetime writes every byte where the model places it, and reads it from there *)
LayoutDatetime9 ==
    \A at \in DOMAIN LaidDatetime9 :
        LET laid == LaidDatetime9[at]
            read == DecodeDatetime9(laid.sent)
        IN  /\ EncodeDatetime9(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Message Header laid out: what each field holds, and the bytes the model sends it as *)
LaidMessageHeader9 ==
    << [ value |-> [ tradeIdentifier          |-> Placed(1, 7),
                     marketCenterOriginatorId |-> Placed(8, 1),
                     datetime                 |-> LaidDatetime9[1].value ],
         sent  |-> Placed(1, 8) \o LaidDatetime9[1].sent ] >>

(* Message Header writes every byte where the model places it, and reads it from there *)
LayoutMessageHeader9 ==
    \A at \in DOMAIN LaidMessageHeader9 :
        LET laid == LaidMessageHeader9[at]
            read == DecodeMessageHeader9(laid.sent)
        IN  /\ EncodeMessageHeader9(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Label laid out: what each field holds, and the bytes the model sends it as *)
LaidLabel5 ==
    << [ value |-> [ symbol         |-> Placed(1, 14),
                     cusip          |-> Placed(15, 9),
                     bsym           |-> Placed(24, 12),
                     subProductType |-> Placed(36, 5) ],
         sent  |-> Placed(1, 40) ] >>

(* Label writes every byte where the model places it, and reads it from there *)
LayoutLabel5 ==
    \A at \in DOMAIN LaidLabel5 :
        LET laid == LaidLabel5[at]
            read == DecodeLabel5(laid.sent)
        IN  /\ EncodeLabel5(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Action Datetime laid out: what each field holds, and the bytes the model sends it as *)
LaidActionDatetime ==
    << [ value |-> [ year   |-> Placed(1, 4),
                     month  |-> Placed(5, 2),
                     day    |-> Placed(7, 2),
                     hour   |-> Placed(9, 2),
                     minute |-> Placed(11, 2),
                     second |-> Placed(13, 2) ],
         sent  |-> Placed(1, 14) ] >>

(* Action Datetime writes every byte where the model places it, and reads it from there *)
LayoutActionDatetime ==
    \A at \in DOMAIN LaidActionDatetime :
        LET laid == LaidActionDatetime[at]
            read == DecodeActionDatetime(laid.sent)
        IN  /\ EncodeActionDatetime(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Trading Halt Message laid out: what each field holds, and the bytes the model sends it as *)
LaidTradingHaltMessage ==
    << [ value |-> [ messageHeader  |-> LaidMessageHeader9[1].value,
                     label          |-> LaidLabel5[1].value,
                     issuer         |-> Placed(63, 30),
                     action         |-> Placed(93, 1),
                     actionDatetime |-> LaidActionDatetime[1].value,
                     haltReason     |-> Placed(108, 4) ],
         sent  |-> LaidMessageHeader9[1].sent \o LaidLabel5[1].sent \o Placed(63, 31) \o LaidActionDatetime[1].sent \o Placed(108, 4) ] >>

(* Trading Halt Message writes every byte where the model places it, and reads it from there *)
LayoutTradingHaltMessage ==
    \A at \in DOMAIN LaidTradingHaltMessage :
        LET laid == LaidTradingHaltMessage[at]
            read == DecodeTradingHaltMessage(laid.sent)
        IN  /\ EncodeTradingHaltMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Datetime laid out: what each field holds, and the bytes the model sends it as *)
LaidDatetime10 ==
    << [ value |-> [ year   |-> Placed(1, 4),
                     month  |-> Placed(5, 2),
                     day    |-> Placed(7, 2),
                     hour   |-> Placed(9, 2),
                     minute |-> Placed(11, 2),
                     second |-> Placed(13, 2) ],
         sent  |-> Placed(1, 14) ] >>

(* Datetime writes every byte where the model places it, and reads it from there *)
LayoutDatetime10 ==
    \A at \in DOMAIN LaidDatetime10 :
        LET laid == LaidDatetime10[at]
            read == DecodeDatetime10(laid.sent)
        IN  /\ EncodeDatetime10(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Message Header laid out: what each field holds, and the bytes the model sends it as *)
LaidMessageHeader10 ==
    << [ value |-> [ tradeIdentifier          |-> Placed(1, 7),
                     marketCenterOriginatorId |-> Placed(8, 1),
                     datetime                 |-> LaidDatetime10[1].value ],
         sent  |-> Placed(1, 8) \o LaidDatetime10[1].sent ] >>

(* Message Header writes every byte where the model places it, and reads it from there *)
LayoutMessageHeader10 ==
    \A at \in DOMAIN LaidMessageHeader10 :
        LET laid == LaidMessageHeader10[at]
            read == DecodeMessageHeader10(laid.sent)
        IN  /\ EncodeMessageHeader10(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* General Administrative Message laid out: what each field holds, and the bytes the model sends it as *)
LaidGeneralAdministrativeMessage ==
    << [ value |-> [ messageHeader |-> LaidMessageHeader10[1].value,
                     text          |-> Placed(23, 3) ],
         sent  |-> LaidMessageHeader10[1].sent \o Placed(23, 3) ] >>

(* General Administrative Message writes every byte where the model places it, and reads it from there *)
LayoutGeneralAdministrativeMessage ==
    \A at \in DOMAIN LaidGeneralAdministrativeMessage :
        LET laid == LaidGeneralAdministrativeMessage[at]
            read == DecodeGeneralAdministrativeMessage(laid.sent)
        IN  /\ EncodeGeneralAdministrativeMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Administrative Message laid out: what each field holds, and the bytes the model sends it as *)
LaidAdministrativeMessage ==
    << [ value |-> [ administrativeMessagePayload |-> [tag |-> DailyTradeSummaryMessageCode, body |-> LaidDailyTradeSummaryMessage[1].value] ],
         sent  |-> <<69>> \o LaidDailyTradeSummaryMessage[1].sent ],
       [ value |-> [ administrativeMessagePayload |-> [tag |-> MbsDailyTradeSummaryMessageCode, body |-> LaidMbsDailyTradeSummaryMessage[1].value] ],
         sent  |-> <<70>> \o LaidMbsDailyTradeSummaryMessage[1].sent ],
       [ value |-> [ administrativeMessagePayload |-> [tag |-> TradingHaltMessageCode, body |-> LaidTradingHaltMessage[1].value] ],
         sent  |-> <<72>> \o LaidTradingHaltMessage[1].sent ],
       [ value |-> [ administrativeMessagePayload |-> [tag |-> GeneralAdministrativeMessageCode, body |-> LaidGeneralAdministrativeMessage[1].value] ],
         sent  |-> <<65>> \o LaidGeneralAdministrativeMessage[1].sent ] >>

(* Administrative Message writes every byte where the model places it, and reads it from there *)
LayoutAdministrativeMessage ==
    \A at \in DOMAIN LaidAdministrativeMessage :
        LET laid == LaidAdministrativeMessage[at]
            read == DecodeAdministrativeMessage(laid.sent)
        IN  /\ EncodeAdministrativeMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Datetime laid out: what each field holds, and the bytes the model sends it as *)
LaidDatetime11 ==
    << [ value |-> [ year   |-> Placed(1, 4),
                     month  |-> Placed(5, 2),
                     day    |-> Placed(7, 2),
                     hour   |-> Placed(9, 2),
                     minute |-> Placed(11, 2),
                     second |-> Placed(13, 2) ],
         sent  |-> Placed(1, 14) ] >>

(* Datetime writes every byte where the model places it, and reads it from there *)
LayoutDatetime11 ==
    \A at \in DOMAIN LaidDatetime11 :
        LET laid == LaidDatetime11[at]
            read == DecodeDatetime11(laid.sent)
        IN  /\ EncodeDatetime11(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Message Header laid out: what each field holds, and the bytes the model sends it as *)
LaidMessageHeader11 ==
    << [ value |-> [ tradeIdentifier          |-> Placed(1, 7),
                     marketCenterOriginatorId |-> Placed(8, 1),
                     datetime                 |-> LaidDatetime11[1].value ],
         sent  |-> Placed(1, 8) \o LaidDatetime11[1].sent ] >>

(* Message Header writes every byte where the model places it, and reads it from there *)
LayoutMessageHeader11 ==
    \A at \in DOMAIN LaidMessageHeader11 :
        LET laid == LaidMessageHeader11[at]
            read == DecodeMessageHeader11(laid.sent)
        IN  /\ EncodeMessageHeader11(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Start Of Day Message laid out: what each field holds, and the bytes the model sends it as *)
LaidStartOfDayMessage ==
    << [ value |-> [ messageHeader |-> LaidMessageHeader11[1].value ],
         sent  |-> LaidMessageHeader11[1].sent ] >>

(* Start Of Day Message writes every byte where the model places it, and reads it from there *)
LayoutStartOfDayMessage ==
    \A at \in DOMAIN LaidStartOfDayMessage :
        LET laid == LaidStartOfDayMessage[at]
            read == DecodeStartOfDayMessage(laid.sent)
        IN  /\ EncodeStartOfDayMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Datetime laid out: what each field holds, and the bytes the model sends it as *)
LaidDatetime12 ==
    << [ value |-> [ year   |-> Placed(1, 4),
                     month  |-> Placed(5, 2),
                     day    |-> Placed(7, 2),
                     hour   |-> Placed(9, 2),
                     minute |-> Placed(11, 2),
                     second |-> Placed(13, 2) ],
         sent  |-> Placed(1, 14) ] >>

(* Datetime writes every byte where the model places it, and reads it from there *)
LayoutDatetime12 ==
    \A at \in DOMAIN LaidDatetime12 :
        LET laid == LaidDatetime12[at]
            read == DecodeDatetime12(laid.sent)
        IN  /\ EncodeDatetime12(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Message Header laid out: what each field holds, and the bytes the model sends it as *)
LaidMessageHeader12 ==
    << [ value |-> [ tradeIdentifier          |-> Placed(1, 7),
                     marketCenterOriginatorId |-> Placed(8, 1),
                     datetime                 |-> LaidDatetime12[1].value ],
         sent  |-> Placed(1, 8) \o LaidDatetime12[1].sent ] >>

(* Message Header writes every byte where the model places it, and reads it from there *)
LayoutMessageHeader12 ==
    \A at \in DOMAIN LaidMessageHeader12 :
        LET laid == LaidMessageHeader12[at]
            read == DecodeMessageHeader12(laid.sent)
        IN  /\ EncodeMessageHeader12(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* End Of Day Message laid out: what each field holds, and the bytes the model sends it as *)
LaidEndOfDayMessage ==
    << [ value |-> [ messageHeader |-> LaidMessageHeader12[1].value ],
         sent  |-> LaidMessageHeader12[1].sent ] >>

(* End Of Day Message writes every byte where the model places it, and reads it from there *)
LayoutEndOfDayMessage ==
    \A at \in DOMAIN LaidEndOfDayMessage :
        LET laid == LaidEndOfDayMessage[at]
            read == DecodeEndOfDayMessage(laid.sent)
        IN  /\ EncodeEndOfDayMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Datetime laid out: what each field holds, and the bytes the model sends it as *)
LaidDatetime13 ==
    << [ value |-> [ year   |-> Placed(1, 4),
                     month  |-> Placed(5, 2),
                     day    |-> Placed(7, 2),
                     hour   |-> Placed(9, 2),
                     minute |-> Placed(11, 2),
                     second |-> Placed(13, 2) ],
         sent  |-> Placed(1, 14) ] >>

(* Datetime writes every byte where the model places it, and reads it from there *)
LayoutDatetime13 ==
    \A at \in DOMAIN LaidDatetime13 :
        LET laid == LaidDatetime13[at]
            read == DecodeDatetime13(laid.sent)
        IN  /\ EncodeDatetime13(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Message Header laid out: what each field holds, and the bytes the model sends it as *)
LaidMessageHeader13 ==
    << [ value |-> [ tradeIdentifier          |-> Placed(1, 7),
                     marketCenterOriginatorId |-> Placed(8, 1),
                     datetime                 |-> LaidDatetime13[1].value ],
         sent  |-> Placed(1, 8) \o LaidDatetime13[1].sent ] >>

(* Message Header writes every byte where the model places it, and reads it from there *)
LayoutMessageHeader13 ==
    \A at \in DOMAIN LaidMessageHeader13 :
        LET laid == LaidMessageHeader13[at]
            read == DecodeMessageHeader13(laid.sent)
        IN  /\ EncodeMessageHeader13(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Market Session Open Message laid out: what each field holds, and the bytes the model sends it as *)
LaidMarketSessionOpenMessage ==
    << [ value |-> [ messageHeader |-> LaidMessageHeader13[1].value ],
         sent  |-> LaidMessageHeader13[1].sent ] >>

(* Market Session Open Message writes every byte where the model places it, and reads it from there *)
LayoutMarketSessionOpenMessage ==
    \A at \in DOMAIN LaidMarketSessionOpenMessage :
        LET laid == LaidMarketSessionOpenMessage[at]
            read == DecodeMarketSessionOpenMessage(laid.sent)
        IN  /\ EncodeMarketSessionOpenMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Datetime laid out: what each field holds, and the bytes the model sends it as *)
LaidDatetime14 ==
    << [ value |-> [ year   |-> Placed(1, 4),
                     month  |-> Placed(5, 2),
                     day    |-> Placed(7, 2),
                     hour   |-> Placed(9, 2),
                     minute |-> Placed(11, 2),
                     second |-> Placed(13, 2) ],
         sent  |-> Placed(1, 14) ] >>

(* Datetime writes every byte where the model places it, and reads it from there *)
LayoutDatetime14 ==
    \A at \in DOMAIN LaidDatetime14 :
        LET laid == LaidDatetime14[at]
            read == DecodeDatetime14(laid.sent)
        IN  /\ EncodeDatetime14(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Message Header laid out: what each field holds, and the bytes the model sends it as *)
LaidMessageHeader14 ==
    << [ value |-> [ tradeIdentifier          |-> Placed(1, 7),
                     marketCenterOriginatorId |-> Placed(8, 1),
                     datetime                 |-> LaidDatetime14[1].value ],
         sent  |-> Placed(1, 8) \o LaidDatetime14[1].sent ] >>

(* Message Header writes every byte where the model places it, and reads it from there *)
LayoutMessageHeader14 ==
    \A at \in DOMAIN LaidMessageHeader14 :
        LET laid == LaidMessageHeader14[at]
            read == DecodeMessageHeader14(laid.sent)
        IN  /\ EncodeMessageHeader14(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Market Session Close Message laid out: what each field holds, and the bytes the model sends it as *)
LaidMarketSessionCloseMessage ==
    << [ value |-> [ messageHeader |-> LaidMessageHeader14[1].value ],
         sent  |-> LaidMessageHeader14[1].sent ] >>

(* Market Session Close Message writes every byte where the model places it, and reads it from there *)
LayoutMarketSessionCloseMessage ==
    \A at \in DOMAIN LaidMarketSessionCloseMessage :
        LET laid == LaidMarketSessionCloseMessage[at]
            read == DecodeMarketSessionCloseMessage(laid.sent)
        IN  /\ EncodeMarketSessionCloseMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Datetime laid out: what each field holds, and the bytes the model sends it as *)
LaidDatetime15 ==
    << [ value |-> [ year   |-> Placed(1, 4),
                     month  |-> Placed(5, 2),
                     day    |-> Placed(7, 2),
                     hour   |-> Placed(9, 2),
                     minute |-> Placed(11, 2),
                     second |-> Placed(13, 2) ],
         sent  |-> Placed(1, 14) ] >>

(* Datetime writes every byte where the model places it, and reads it from there *)
LayoutDatetime15 ==
    \A at \in DOMAIN LaidDatetime15 :
        LET laid == LaidDatetime15[at]
            read == DecodeDatetime15(laid.sent)
        IN  /\ EncodeDatetime15(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Message Header laid out: what each field holds, and the bytes the model sends it as *)
LaidMessageHeader15 ==
    << [ value |-> [ tradeIdentifier          |-> Placed(1, 7),
                     marketCenterOriginatorId |-> Placed(8, 1),
                     datetime                 |-> LaidDatetime15[1].value ],
         sent  |-> Placed(1, 8) \o LaidDatetime15[1].sent ] >>

(* Message Header writes every byte where the model places it, and reads it from there *)
LayoutMessageHeader15 ==
    \A at \in DOMAIN LaidMessageHeader15 :
        LET laid == LaidMessageHeader15[at]
            read == DecodeMessageHeader15(laid.sent)
        IN  /\ EncodeMessageHeader15(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* End Of Trade Reporting Message laid out: what each field holds, and the bytes the model sends it as *)
LaidEndOfTradeReportingMessage ==
    << [ value |-> [ messageHeader |-> LaidMessageHeader15[1].value ],
         sent  |-> LaidMessageHeader15[1].sent ] >>

(* End Of Trade Reporting Message writes every byte where the model places it, and reads it from there *)
LayoutEndOfTradeReportingMessage ==
    \A at \in DOMAIN LaidEndOfTradeReportingMessage :
        LET laid == LaidEndOfTradeReportingMessage[at]
            read == DecodeEndOfTradeReportingMessage(laid.sent)
        IN  /\ EncodeEndOfTradeReportingMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Datetime laid out: what each field holds, and the bytes the model sends it as *)
LaidDatetime16 ==
    << [ value |-> [ year   |-> Placed(1, 4),
                     month  |-> Placed(5, 2),
                     day    |-> Placed(7, 2),
                     hour   |-> Placed(9, 2),
                     minute |-> Placed(11, 2),
                     second |-> Placed(13, 2) ],
         sent  |-> Placed(1, 14) ] >>

(* Datetime writes every byte where the model places it, and reads it from there *)
LayoutDatetime16 ==
    \A at \in DOMAIN LaidDatetime16 :
        LET laid == LaidDatetime16[at]
            read == DecodeDatetime16(laid.sent)
        IN  /\ EncodeDatetime16(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Message Header laid out: what each field holds, and the bytes the model sends it as *)
LaidMessageHeader16 ==
    << [ value |-> [ tradeIdentifier          |-> Placed(1, 7),
                     marketCenterOriginatorId |-> Placed(8, 1),
                     datetime                 |-> LaidDatetime16[1].value ],
         sent  |-> Placed(1, 8) \o LaidDatetime16[1].sent ] >>

(* Message Header writes every byte where the model places it, and reads it from there *)
LayoutMessageHeader16 ==
    \A at \in DOMAIN LaidMessageHeader16 :
        LET laid == LaidMessageHeader16[at]
            read == DecodeMessageHeader16(laid.sent)
        IN  /\ EncodeMessageHeader16(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* End Of Transmissions Message laid out: what each field holds, and the bytes the model sends it as *)
LaidEndOfTransmissionsMessage ==
    << [ value |-> [ messageHeader |-> LaidMessageHeader16[1].value ],
         sent  |-> LaidMessageHeader16[1].sent ] >>

(* End Of Transmissions Message writes every byte where the model places it, and reads it from there *)
LayoutEndOfTransmissionsMessage ==
    \A at \in DOMAIN LaidEndOfTransmissionsMessage :
        LET laid == LaidEndOfTransmissionsMessage[at]
            read == DecodeEndOfTransmissionsMessage(laid.sent)
        IN  /\ EncodeEndOfTransmissionsMessage(laid.value) = laid.sent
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
       [ value |-> [ controlMessagePayload |-> [tag |-> EndOfTradeReportingMessageCode, body |-> LaidEndOfTradeReportingMessage[1].value] ],
         sent  |-> <<88>> \o LaidEndOfTradeReportingMessage[1].sent ],
       [ value |-> [ controlMessagePayload |-> [tag |-> EndOfTransmissionsMessageCode, body |-> LaidEndOfTransmissionsMessage[1].value] ],
         sent  |-> <<90>> \o LaidEndOfTransmissionsMessage[1].sent ] >>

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
    << [ value |-> [ payload |-> [tag |-> TradeMessageCode, body |-> LaidTradeMessage[1].value] ],
         sent  |-> <<0, 149, 84>> \o LaidTradeMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> AdministrativeMessageCode, body |-> LaidAdministrativeMessage[1].value] ],
         sent  |-> <<0, 97, 65>> \o LaidAdministrativeMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> ControlMessageCode, body |-> LaidControlMessage[1].value] ],
         sent  |-> <<0, 24, 67>> \o LaidControlMessage[1].sent ] >>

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
    << [ value |-> [ session  |-> Placed(1, 10),
                     sequence |-> Placed(11, 8),
                     message  |-> <<LaidMessage[1].value, LaidMessage[2].value>> ],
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

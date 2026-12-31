----------- MODULE EmeraldOptions_ComplexTopOfMarket_v1_0_b_Udp ------------
(***************************************************************************)
(* Miami International Holdings Complex Top of Market v1.0.b               *)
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
(* Note: Application Message fills what is left of the frame Packet Length *)
(* states, which is what it is read from.                                  *)
(*                                                                         *)
(* Note: a Mach Message that ends the session is the last of its Udp       *)
(* Packet: nothing may follow it.                                          *)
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
(* System Time Message: 4 bytes                                            *)
(***************************************************************************)

SystemTimeMessage ==
    [ seconds : Sample(4) ]

EncodeSystemTimeMessage(message) ==
    message.seconds

DecodeSystemTimeMessage(bytes) ==
    LET seconds == ReadBytes(bytes, 4) IN IF ~seconds.ok THEN Fail ELSE
    Ok([ seconds |-> seconds.value ], seconds.rest)

ZeroSystemTimeMessage ==
    [ seconds |-> [i \in 1 .. 4 |-> 0] ]

(* System Time Message at zero, then each field in turn at the values it is checked at *)
CheckedSystemTimeMessage ==
    { ZeroSystemTimeMessage }
        \cup { [ZeroSystemTimeMessage EXCEPT !.seconds = one] : one \in Sample(4) }

(***************************************************************************)
(* Simple Series Update Message: 72 bytes                                  *)
(***************************************************************************)

SimpleSeriesUpdateMessage ==
    [ nanoseconds                           : Sample(4),
      productId                             : Sample(4),
      underlyingSymbol                      : Sample(11),
      securitySymbol                        : Sample(6),
      expirationDate                        : Sample(8),
      strikePrice                           : Sample(4),
      callOrPut                             : Sample(1),
      openingTime                           : Sample(8),
      closingTime                           : Sample(8),
      restrictedOption                      : Sample(1),
      longTermOption                        : Sample(1),
      activeOnEmerald                       : Sample(1),
      emeraldBboPostingIncrementIndicator   : Sample(1),
      liquidityAcceptanceIncrementIndicator : Sample(1),
      openingUnderlyingMarketCode           : Sample(1),
      priorityQuoteWidth                    : Sample(4),
      reserved8                             : Sample(8) ]

EncodeSimpleSeriesUpdateMessage(message) ==
    message.nanoseconds
        \o message.productId
        \o message.underlyingSymbol
        \o message.securitySymbol
        \o message.expirationDate
        \o message.strikePrice
        \o message.callOrPut
        \o message.openingTime
        \o message.closingTime
        \o message.restrictedOption
        \o message.longTermOption
        \o message.activeOnEmerald
        \o message.emeraldBboPostingIncrementIndicator
        \o message.liquidityAcceptanceIncrementIndicator
        \o message.openingUnderlyingMarketCode
        \o message.priorityQuoteWidth
        \o message.reserved8

DecodeSimpleSeriesUpdateMessage(bytes) ==
    LET nanoseconds == ReadBytes(bytes, 4) IN IF ~nanoseconds.ok THEN Fail ELSE
    LET productId == ReadBytes(nanoseconds.rest, 4) IN IF ~productId.ok THEN Fail ELSE
    LET underlyingSymbol == ReadBytes(productId.rest, 11) IN IF ~underlyingSymbol.ok THEN Fail ELSE
    LET securitySymbol == ReadBytes(underlyingSymbol.rest, 6) IN IF ~securitySymbol.ok THEN Fail ELSE
    LET expirationDate == ReadBytes(securitySymbol.rest, 8) IN IF ~expirationDate.ok THEN Fail ELSE
    LET strikePrice == ReadBytes(expirationDate.rest, 4) IN IF ~strikePrice.ok THEN Fail ELSE
    LET callOrPut == ReadBytes(strikePrice.rest, 1) IN IF ~callOrPut.ok THEN Fail ELSE
    LET openingTime == ReadBytes(callOrPut.rest, 8) IN IF ~openingTime.ok THEN Fail ELSE
    LET closingTime == ReadBytes(openingTime.rest, 8) IN IF ~closingTime.ok THEN Fail ELSE
    LET restrictedOption == ReadBytes(closingTime.rest, 1) IN IF ~restrictedOption.ok THEN Fail ELSE
    LET longTermOption == ReadBytes(restrictedOption.rest, 1) IN IF ~longTermOption.ok THEN Fail ELSE
    LET activeOnEmerald == ReadBytes(longTermOption.rest, 1) IN IF ~activeOnEmerald.ok THEN Fail ELSE
    LET emeraldBboPostingIncrementIndicator == ReadBytes(activeOnEmerald.rest, 1) IN IF ~emeraldBboPostingIncrementIndicator.ok THEN Fail ELSE
    LET liquidityAcceptanceIncrementIndicator == ReadBytes(emeraldBboPostingIncrementIndicator.rest, 1) IN IF ~liquidityAcceptanceIncrementIndicator.ok THEN Fail ELSE
    LET openingUnderlyingMarketCode == ReadBytes(liquidityAcceptanceIncrementIndicator.rest, 1) IN IF ~openingUnderlyingMarketCode.ok THEN Fail ELSE
    LET priorityQuoteWidth == ReadBytes(openingUnderlyingMarketCode.rest, 4) IN IF ~priorityQuoteWidth.ok THEN Fail ELSE
    LET reserved8 == ReadBytes(priorityQuoteWidth.rest, 8) IN IF ~reserved8.ok THEN Fail ELSE
    Ok([ nanoseconds                           |-> nanoseconds.value,
         productId                             |-> productId.value,
         underlyingSymbol                      |-> underlyingSymbol.value,
         securitySymbol                        |-> securitySymbol.value,
         expirationDate                        |-> expirationDate.value,
         strikePrice                           |-> strikePrice.value,
         callOrPut                             |-> callOrPut.value,
         openingTime                           |-> openingTime.value,
         closingTime                           |-> closingTime.value,
         restrictedOption                      |-> restrictedOption.value,
         longTermOption                        |-> longTermOption.value,
         activeOnEmerald                       |-> activeOnEmerald.value,
         emeraldBboPostingIncrementIndicator   |-> emeraldBboPostingIncrementIndicator.value,
         liquidityAcceptanceIncrementIndicator |-> liquidityAcceptanceIncrementIndicator.value,
         openingUnderlyingMarketCode           |-> openingUnderlyingMarketCode.value,
         priorityQuoteWidth                    |-> priorityQuoteWidth.value,
         reserved8                             |-> reserved8.value ], reserved8.rest)

ZeroSimpleSeriesUpdateMessage ==
    [ nanoseconds                           |-> [i \in 1 .. 4 |-> 0],
      productId                             |-> [i \in 1 .. 4 |-> 0],
      underlyingSymbol                      |-> [i \in 1 .. 11 |-> 0],
      securitySymbol                        |-> [i \in 1 .. 6 |-> 0],
      expirationDate                        |-> [i \in 1 .. 8 |-> 0],
      strikePrice                           |-> [i \in 1 .. 4 |-> 0],
      callOrPut                             |-> [i \in 1 .. 1 |-> 0],
      openingTime                           |-> [i \in 1 .. 8 |-> 0],
      closingTime                           |-> [i \in 1 .. 8 |-> 0],
      restrictedOption                      |-> [i \in 1 .. 1 |-> 0],
      longTermOption                        |-> [i \in 1 .. 1 |-> 0],
      activeOnEmerald                       |-> [i \in 1 .. 1 |-> 0],
      emeraldBboPostingIncrementIndicator   |-> [i \in 1 .. 1 |-> 0],
      liquidityAcceptanceIncrementIndicator |-> [i \in 1 .. 1 |-> 0],
      openingUnderlyingMarketCode           |-> [i \in 1 .. 1 |-> 0],
      priorityQuoteWidth                    |-> [i \in 1 .. 4 |-> 0],
      reserved8                             |-> [i \in 1 .. 8 |-> 0] ]

(* Simple Series Update Message at zero, then each field in turn at the values it is checked at *)
CheckedSimpleSeriesUpdateMessage ==
    { ZeroSimpleSeriesUpdateMessage }
        \cup { [ZeroSimpleSeriesUpdateMessage EXCEPT !.nanoseconds = one] : one \in Sample(4) }
        \cup { [ZeroSimpleSeriesUpdateMessage EXCEPT !.productId = one] : one \in Sample(4) }
        \cup { [ZeroSimpleSeriesUpdateMessage EXCEPT !.underlyingSymbol = one] : one \in Sample(11) }
        \cup { [ZeroSimpleSeriesUpdateMessage EXCEPT !.securitySymbol = one] : one \in Sample(6) }
        \cup { [ZeroSimpleSeriesUpdateMessage EXCEPT !.expirationDate = one] : one \in Sample(8) }
        \cup { [ZeroSimpleSeriesUpdateMessage EXCEPT !.strikePrice = one] : one \in Sample(4) }
        \cup { [ZeroSimpleSeriesUpdateMessage EXCEPT !.callOrPut = one] : one \in Sample(1) }
        \cup { [ZeroSimpleSeriesUpdateMessage EXCEPT !.openingTime = one] : one \in Sample(8) }
        \cup { [ZeroSimpleSeriesUpdateMessage EXCEPT !.closingTime = one] : one \in Sample(8) }
        \cup { [ZeroSimpleSeriesUpdateMessage EXCEPT !.restrictedOption = one] : one \in Sample(1) }
        \cup { [ZeroSimpleSeriesUpdateMessage EXCEPT !.longTermOption = one] : one \in Sample(1) }
        \cup { [ZeroSimpleSeriesUpdateMessage EXCEPT !.activeOnEmerald = one] : one \in Sample(1) }
        \cup { [ZeroSimpleSeriesUpdateMessage EXCEPT !.emeraldBboPostingIncrementIndicator = one] : one \in Sample(1) }
        \cup { [ZeroSimpleSeriesUpdateMessage EXCEPT !.liquidityAcceptanceIncrementIndicator = one] : one \in Sample(1) }
        \cup { [ZeroSimpleSeriesUpdateMessage EXCEPT !.openingUnderlyingMarketCode = one] : one \in Sample(1) }
        \cup { [ZeroSimpleSeriesUpdateMessage EXCEPT !.priorityQuoteWidth = one] : one \in Sample(4) }
        \cup { [ZeroSimpleSeriesUpdateMessage EXCEPT !.reserved8 = one] : one \in Sample(8) }

(***************************************************************************)
(* Leg Definition: 15 bytes                                                *)
(***************************************************************************)

LegDefinition ==
    [ legProductId : Sample(4),
      legRatioQty  : Sample(2),
      legSide      : Sample(1),
      reserved8    : Sample(8) ]

EncodeLegDefinition(message) ==
    message.legProductId
        \o message.legRatioQty
        \o message.legSide
        \o message.reserved8

DecodeLegDefinition(bytes) ==
    LET legProductId == ReadBytes(bytes, 4) IN IF ~legProductId.ok THEN Fail ELSE
    LET legRatioQty == ReadBytes(legProductId.rest, 2) IN IF ~legRatioQty.ok THEN Fail ELSE
    LET legSide == ReadBytes(legRatioQty.rest, 1) IN IF ~legSide.ok THEN Fail ELSE
    LET reserved8 == ReadBytes(legSide.rest, 8) IN IF ~reserved8.ok THEN Fail ELSE
    Ok([ legProductId |-> legProductId.value,
         legRatioQty  |-> legRatioQty.value,
         legSide      |-> legSide.value,
         reserved8    |-> reserved8.value ], reserved8.rest)

ZeroLegDefinition ==
    [ legProductId |-> [i \in 1 .. 4 |-> 0],
      legRatioQty  |-> [i \in 1 .. 2 |-> 0],
      legSide      |-> [i \in 1 .. 1 |-> 0],
      reserved8    |-> [i \in 1 .. 8 |-> 0] ]

(* Leg Definition at zero, then each field in turn at the values it is checked at *)
CheckedLegDefinition ==
    { ZeroLegDefinition }
        \cup { [ZeroLegDefinition EXCEPT !.legProductId = one] : one \in Sample(4) }
        \cup { [ZeroLegDefinition EXCEPT !.legRatioQty = one] : one \in Sample(2) }
        \cup { [ZeroLegDefinition EXCEPT !.legSide = one] : one \in Sample(1) }
        \cup { [ZeroLegDefinition EXCEPT !.reserved8 = one] : one \in Sample(8) }

(* A run of Leg Definition, written one after another *)
RECURSIVE EncodeLegDefinitionList(_)
EncodeLegDefinitionList(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeLegDefinition(Head(messages)) \o EncodeLegDefinitionList(Tail(messages))

(* As many Leg Definition as the field that counts them says *)
RECURSIVE ReadLegDefinitionList(_, _)
ReadLegDefinitionList(bytes, count) ==
    IF count = 0
    THEN Ok(<< >>, bytes)
    ELSE LET one == DecodeLegDefinition(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadLegDefinitionList(one.rest, count - 1)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Leg Definition of each kind, for the lists that carry them *)
OneLegDefinition == { ZeroLegDefinition }

(***************************************************************************)
(* Complex Strategy Definition Message                                     *)
(***************************************************************************)

ComplexStrategyDefinitionMessage ==
    [ nanoseconds      : Sample(4),
      strategyId       : Sample(4),
      underlyingSymbol : Sample(11),
      activeOnEmerald  : Sample(1),
      reserved1        : Sample(1),
      updateReason     : Sample(1),
      reserved10       : Sample(10),
      legDefinition    : SampleLists(OneLegDefinition) ]

EncodeComplexStrategyDefinitionMessage(message) ==
    message.nanoseconds
        \o message.strategyId
        \o message.underlyingSymbol
        \o message.activeOnEmerald
        \o message.reserved1
        \o message.updateReason
        \o message.reserved10
        \o EncodeUIntBE(Len(message.legDefinition), 1)
        \o EncodeLegDefinitionList(message.legDefinition)

DecodeComplexStrategyDefinitionMessage(bytes) ==
    LET nanoseconds == ReadBytes(bytes, 4) IN IF ~nanoseconds.ok THEN Fail ELSE
    LET strategyId == ReadBytes(nanoseconds.rest, 4) IN IF ~strategyId.ok THEN Fail ELSE
    LET underlyingSymbol == ReadBytes(strategyId.rest, 11) IN IF ~underlyingSymbol.ok THEN Fail ELSE
    LET activeOnEmerald == ReadBytes(underlyingSymbol.rest, 1) IN IF ~activeOnEmerald.ok THEN Fail ELSE
    LET reserved1 == ReadBytes(activeOnEmerald.rest, 1) IN IF ~reserved1.ok THEN Fail ELSE
    LET updateReason == ReadBytes(reserved1.rest, 1) IN IF ~updateReason.ok THEN Fail ELSE
    LET reserved10 == ReadBytes(updateReason.rest, 10) IN IF ~reserved10.ok THEN Fail ELSE
    LET numberOfLegs == ReadUIntBE(reserved10.rest, 1) IN IF ~numberOfLegs.ok THEN Fail ELSE
    LET legDefinition == ReadLegDefinitionList(numberOfLegs.rest, numberOfLegs.value) IN IF ~legDefinition.ok THEN Fail ELSE
    Ok([ nanoseconds      |-> nanoseconds.value,
         strategyId       |-> strategyId.value,
         underlyingSymbol |-> underlyingSymbol.value,
         activeOnEmerald  |-> activeOnEmerald.value,
         reserved1        |-> reserved1.value,
         updateReason     |-> updateReason.value,
         reserved10       |-> reserved10.value,
         legDefinition    |-> legDefinition.value ], legDefinition.rest)

ZeroComplexStrategyDefinitionMessage ==
    [ nanoseconds      |-> [i \in 1 .. 4 |-> 0],
      strategyId       |-> [i \in 1 .. 4 |-> 0],
      underlyingSymbol |-> [i \in 1 .. 11 |-> 0],
      activeOnEmerald  |-> [i \in 1 .. 1 |-> 0],
      reserved1        |-> [i \in 1 .. 1 |-> 0],
      updateReason     |-> [i \in 1 .. 1 |-> 0],
      reserved10       |-> [i \in 1 .. 10 |-> 0],
      legDefinition    |-> << >> ]

(* Complex Strategy Definition Message at zero, then each field in turn at the values it is checked at *)
CheckedComplexStrategyDefinitionMessage ==
    { ZeroComplexStrategyDefinitionMessage }
        \cup { [ZeroComplexStrategyDefinitionMessage EXCEPT !.nanoseconds = one] : one \in Sample(4) }
        \cup { [ZeroComplexStrategyDefinitionMessage EXCEPT !.strategyId = one] : one \in Sample(4) }
        \cup { [ZeroComplexStrategyDefinitionMessage EXCEPT !.underlyingSymbol = one] : one \in Sample(11) }
        \cup { [ZeroComplexStrategyDefinitionMessage EXCEPT !.activeOnEmerald = one] : one \in Sample(1) }
        \cup { [ZeroComplexStrategyDefinitionMessage EXCEPT !.reserved1 = one] : one \in Sample(1) }
        \cup { [ZeroComplexStrategyDefinitionMessage EXCEPT !.updateReason = one] : one \in Sample(1) }
        \cup { [ZeroComplexStrategyDefinitionMessage EXCEPT !.reserved10 = one] : one \in Sample(10) }
        \cup { [ZeroComplexStrategyDefinitionMessage EXCEPT !.legDefinition = one] : one \in SampleLists(OneLegDefinition) }

(***************************************************************************)
(* System State Message: 17 bytes                                          *)
(***************************************************************************)

SystemStateMessage ==
    [ nanoseconds  : Sample(4),
      cToMVersion  : Sample(8),
      sessionId    : Sample(4),
      systemStatus : Sample(1) ]

EncodeSystemStateMessage(message) ==
    message.nanoseconds
        \o message.cToMVersion
        \o message.sessionId
        \o message.systemStatus

DecodeSystemStateMessage(bytes) ==
    LET nanoseconds == ReadBytes(bytes, 4) IN IF ~nanoseconds.ok THEN Fail ELSE
    LET cToMVersion == ReadBytes(nanoseconds.rest, 8) IN IF ~cToMVersion.ok THEN Fail ELSE
    LET sessionId == ReadBytes(cToMVersion.rest, 4) IN IF ~sessionId.ok THEN Fail ELSE
    LET systemStatus == ReadBytes(sessionId.rest, 1) IN IF ~systemStatus.ok THEN Fail ELSE
    Ok([ nanoseconds  |-> nanoseconds.value,
         cToMVersion  |-> cToMVersion.value,
         sessionId    |-> sessionId.value,
         systemStatus |-> systemStatus.value ], systemStatus.rest)

ZeroSystemStateMessage ==
    [ nanoseconds  |-> [i \in 1 .. 4 |-> 0],
      cToMVersion  |-> [i \in 1 .. 8 |-> 0],
      sessionId    |-> [i \in 1 .. 4 |-> 0],
      systemStatus |-> [i \in 1 .. 1 |-> 0] ]

(* System State Message at zero, then each field in turn at the values it is checked at *)
CheckedSystemStateMessage ==
    { ZeroSystemStateMessage }
        \cup { [ZeroSystemStateMessage EXCEPT !.nanoseconds = one] : one \in Sample(4) }
        \cup { [ZeroSystemStateMessage EXCEPT !.cToMVersion = one] : one \in Sample(8) }
        \cup { [ZeroSystemStateMessage EXCEPT !.sessionId = one] : one \in Sample(4) }
        \cup { [ZeroSystemStateMessage EXCEPT !.systemStatus = one] : one \in Sample(1) }

(***************************************************************************)
(* Complex Top Of Market Best Bid Or Offer Compact Format Bid Message: 15  *)
(* bytes                                                                   *)
(***************************************************************************)

ComplexTopOfMarketBestBidOrOfferCompactFormatBidMessage ==
    [ nanoseconds               : Sample(4),
      strategyId                : Sample(4),
      priceShort                : Sample(2),
      sizeShort                 : Sample(2),
      priorityCustomerSizeShort : Sample(2),
      condition                 : Sample(1) ]

EncodeComplexTopOfMarketBestBidOrOfferCompactFormatBidMessage(message) ==
    message.nanoseconds
        \o message.strategyId
        \o message.priceShort
        \o message.sizeShort
        \o message.priorityCustomerSizeShort
        \o message.condition

DecodeComplexTopOfMarketBestBidOrOfferCompactFormatBidMessage(bytes) ==
    LET nanoseconds == ReadBytes(bytes, 4) IN IF ~nanoseconds.ok THEN Fail ELSE
    LET strategyId == ReadBytes(nanoseconds.rest, 4) IN IF ~strategyId.ok THEN Fail ELSE
    LET priceShort == ReadBytes(strategyId.rest, 2) IN IF ~priceShort.ok THEN Fail ELSE
    LET sizeShort == ReadBytes(priceShort.rest, 2) IN IF ~sizeShort.ok THEN Fail ELSE
    LET priorityCustomerSizeShort == ReadBytes(sizeShort.rest, 2) IN IF ~priorityCustomerSizeShort.ok THEN Fail ELSE
    LET condition == ReadBytes(priorityCustomerSizeShort.rest, 1) IN IF ~condition.ok THEN Fail ELSE
    Ok([ nanoseconds               |-> nanoseconds.value,
         strategyId                |-> strategyId.value,
         priceShort                |-> priceShort.value,
         sizeShort                 |-> sizeShort.value,
         priorityCustomerSizeShort |-> priorityCustomerSizeShort.value,
         condition                 |-> condition.value ], condition.rest)

ZeroComplexTopOfMarketBestBidOrOfferCompactFormatBidMessage ==
    [ nanoseconds               |-> [i \in 1 .. 4 |-> 0],
      strategyId                |-> [i \in 1 .. 4 |-> 0],
      priceShort                |-> [i \in 1 .. 2 |-> 0],
      sizeShort                 |-> [i \in 1 .. 2 |-> 0],
      priorityCustomerSizeShort |-> [i \in 1 .. 2 |-> 0],
      condition                 |-> [i \in 1 .. 1 |-> 0] ]

(* Complex Top Of Market Best Bid Or Offer Compact Format Bid Message at zero, then each field in turn at the values it is checked at *)
CheckedComplexTopOfMarketBestBidOrOfferCompactFormatBidMessage ==
    { ZeroComplexTopOfMarketBestBidOrOfferCompactFormatBidMessage }
        \cup { [ZeroComplexTopOfMarketBestBidOrOfferCompactFormatBidMessage EXCEPT !.nanoseconds = one] : one \in Sample(4) }
        \cup { [ZeroComplexTopOfMarketBestBidOrOfferCompactFormatBidMessage EXCEPT !.strategyId = one] : one \in Sample(4) }
        \cup { [ZeroComplexTopOfMarketBestBidOrOfferCompactFormatBidMessage EXCEPT !.priceShort = one] : one \in Sample(2) }
        \cup { [ZeroComplexTopOfMarketBestBidOrOfferCompactFormatBidMessage EXCEPT !.sizeShort = one] : one \in Sample(2) }
        \cup { [ZeroComplexTopOfMarketBestBidOrOfferCompactFormatBidMessage EXCEPT !.priorityCustomerSizeShort = one] : one \in Sample(2) }
        \cup { [ZeroComplexTopOfMarketBestBidOrOfferCompactFormatBidMessage EXCEPT !.condition = one] : one \in Sample(1) }

(***************************************************************************)
(* Complex Top Of Market Best Bid Or Offer Compact Format Offer Message:   *)
(* 15 bytes                                                                *)
(***************************************************************************)

ComplexTopOfMarketBestBidOrOfferCompactFormatOfferMessage ==
    [ nanoseconds               : Sample(4),
      strategyId                : Sample(4),
      priceShort                : Sample(2),
      sizeShort                 : Sample(2),
      priorityCustomerSizeShort : Sample(2),
      condition                 : Sample(1) ]

EncodeComplexTopOfMarketBestBidOrOfferCompactFormatOfferMessage(message) ==
    message.nanoseconds
        \o message.strategyId
        \o message.priceShort
        \o message.sizeShort
        \o message.priorityCustomerSizeShort
        \o message.condition

DecodeComplexTopOfMarketBestBidOrOfferCompactFormatOfferMessage(bytes) ==
    LET nanoseconds == ReadBytes(bytes, 4) IN IF ~nanoseconds.ok THEN Fail ELSE
    LET strategyId == ReadBytes(nanoseconds.rest, 4) IN IF ~strategyId.ok THEN Fail ELSE
    LET priceShort == ReadBytes(strategyId.rest, 2) IN IF ~priceShort.ok THEN Fail ELSE
    LET sizeShort == ReadBytes(priceShort.rest, 2) IN IF ~sizeShort.ok THEN Fail ELSE
    LET priorityCustomerSizeShort == ReadBytes(sizeShort.rest, 2) IN IF ~priorityCustomerSizeShort.ok THEN Fail ELSE
    LET condition == ReadBytes(priorityCustomerSizeShort.rest, 1) IN IF ~condition.ok THEN Fail ELSE
    Ok([ nanoseconds               |-> nanoseconds.value,
         strategyId                |-> strategyId.value,
         priceShort                |-> priceShort.value,
         sizeShort                 |-> sizeShort.value,
         priorityCustomerSizeShort |-> priorityCustomerSizeShort.value,
         condition                 |-> condition.value ], condition.rest)

ZeroComplexTopOfMarketBestBidOrOfferCompactFormatOfferMessage ==
    [ nanoseconds               |-> [i \in 1 .. 4 |-> 0],
      strategyId                |-> [i \in 1 .. 4 |-> 0],
      priceShort                |-> [i \in 1 .. 2 |-> 0],
      sizeShort                 |-> [i \in 1 .. 2 |-> 0],
      priorityCustomerSizeShort |-> [i \in 1 .. 2 |-> 0],
      condition                 |-> [i \in 1 .. 1 |-> 0] ]

(* Complex Top Of Market Best Bid Or Offer Compact Format Offer Message at zero, then each field in turn at the values it is checked at *)
CheckedComplexTopOfMarketBestBidOrOfferCompactFormatOfferMessage ==
    { ZeroComplexTopOfMarketBestBidOrOfferCompactFormatOfferMessage }
        \cup { [ZeroComplexTopOfMarketBestBidOrOfferCompactFormatOfferMessage EXCEPT !.nanoseconds = one] : one \in Sample(4) }
        \cup { [ZeroComplexTopOfMarketBestBidOrOfferCompactFormatOfferMessage EXCEPT !.strategyId = one] : one \in Sample(4) }
        \cup { [ZeroComplexTopOfMarketBestBidOrOfferCompactFormatOfferMessage EXCEPT !.priceShort = one] : one \in Sample(2) }
        \cup { [ZeroComplexTopOfMarketBestBidOrOfferCompactFormatOfferMessage EXCEPT !.sizeShort = one] : one \in Sample(2) }
        \cup { [ZeroComplexTopOfMarketBestBidOrOfferCompactFormatOfferMessage EXCEPT !.priorityCustomerSizeShort = one] : one \in Sample(2) }
        \cup { [ZeroComplexTopOfMarketBestBidOrOfferCompactFormatOfferMessage EXCEPT !.condition = one] : one \in Sample(1) }

(***************************************************************************)
(* Complex Top Of Market Best Bid Or Offer Wide Format Bid Message: 25     *)
(* bytes                                                                   *)
(***************************************************************************)

ComplexTopOfMarketBestBidOrOfferWideFormatBidMessage ==
    [ nanoseconds              : Sample(4),
      strategyId               : Sample(4),
      priceLong                : Sample(8),
      sizeLong                 : Sample(4),
      priorityCustomerSizeLong : Sample(4),
      condition                : Sample(1) ]

EncodeComplexTopOfMarketBestBidOrOfferWideFormatBidMessage(message) ==
    message.nanoseconds
        \o message.strategyId
        \o message.priceLong
        \o message.sizeLong
        \o message.priorityCustomerSizeLong
        \o message.condition

DecodeComplexTopOfMarketBestBidOrOfferWideFormatBidMessage(bytes) ==
    LET nanoseconds == ReadBytes(bytes, 4) IN IF ~nanoseconds.ok THEN Fail ELSE
    LET strategyId == ReadBytes(nanoseconds.rest, 4) IN IF ~strategyId.ok THEN Fail ELSE
    LET priceLong == ReadBytes(strategyId.rest, 8) IN IF ~priceLong.ok THEN Fail ELSE
    LET sizeLong == ReadBytes(priceLong.rest, 4) IN IF ~sizeLong.ok THEN Fail ELSE
    LET priorityCustomerSizeLong == ReadBytes(sizeLong.rest, 4) IN IF ~priorityCustomerSizeLong.ok THEN Fail ELSE
    LET condition == ReadBytes(priorityCustomerSizeLong.rest, 1) IN IF ~condition.ok THEN Fail ELSE
    Ok([ nanoseconds              |-> nanoseconds.value,
         strategyId               |-> strategyId.value,
         priceLong                |-> priceLong.value,
         sizeLong                 |-> sizeLong.value,
         priorityCustomerSizeLong |-> priorityCustomerSizeLong.value,
         condition                |-> condition.value ], condition.rest)

ZeroComplexTopOfMarketBestBidOrOfferWideFormatBidMessage ==
    [ nanoseconds              |-> [i \in 1 .. 4 |-> 0],
      strategyId               |-> [i \in 1 .. 4 |-> 0],
      priceLong                |-> [i \in 1 .. 8 |-> 0],
      sizeLong                 |-> [i \in 1 .. 4 |-> 0],
      priorityCustomerSizeLong |-> [i \in 1 .. 4 |-> 0],
      condition                |-> [i \in 1 .. 1 |-> 0] ]

(* Complex Top Of Market Best Bid Or Offer Wide Format Bid Message at zero, then each field in turn at the values it is checked at *)
CheckedComplexTopOfMarketBestBidOrOfferWideFormatBidMessage ==
    { ZeroComplexTopOfMarketBestBidOrOfferWideFormatBidMessage }
        \cup { [ZeroComplexTopOfMarketBestBidOrOfferWideFormatBidMessage EXCEPT !.nanoseconds = one] : one \in Sample(4) }
        \cup { [ZeroComplexTopOfMarketBestBidOrOfferWideFormatBidMessage EXCEPT !.strategyId = one] : one \in Sample(4) }
        \cup { [ZeroComplexTopOfMarketBestBidOrOfferWideFormatBidMessage EXCEPT !.priceLong = one] : one \in Sample(8) }
        \cup { [ZeroComplexTopOfMarketBestBidOrOfferWideFormatBidMessage EXCEPT !.sizeLong = one] : one \in Sample(4) }
        \cup { [ZeroComplexTopOfMarketBestBidOrOfferWideFormatBidMessage EXCEPT !.priorityCustomerSizeLong = one] : one \in Sample(4) }
        \cup { [ZeroComplexTopOfMarketBestBidOrOfferWideFormatBidMessage EXCEPT !.condition = one] : one \in Sample(1) }

(***************************************************************************)
(* Complex Top Of Market Best Bid Or Offer Wide Format Offer Message: 25   *)
(* bytes                                                                   *)
(***************************************************************************)

ComplexTopOfMarketBestBidOrOfferWideFormatOfferMessage ==
    [ nanoseconds              : Sample(4),
      strategyId               : Sample(4),
      priceLong                : Sample(8),
      sizeLong                 : Sample(4),
      priorityCustomerSizeLong : Sample(4),
      condition                : Sample(1) ]

EncodeComplexTopOfMarketBestBidOrOfferWideFormatOfferMessage(message) ==
    message.nanoseconds
        \o message.strategyId
        \o message.priceLong
        \o message.sizeLong
        \o message.priorityCustomerSizeLong
        \o message.condition

DecodeComplexTopOfMarketBestBidOrOfferWideFormatOfferMessage(bytes) ==
    LET nanoseconds == ReadBytes(bytes, 4) IN IF ~nanoseconds.ok THEN Fail ELSE
    LET strategyId == ReadBytes(nanoseconds.rest, 4) IN IF ~strategyId.ok THEN Fail ELSE
    LET priceLong == ReadBytes(strategyId.rest, 8) IN IF ~priceLong.ok THEN Fail ELSE
    LET sizeLong == ReadBytes(priceLong.rest, 4) IN IF ~sizeLong.ok THEN Fail ELSE
    LET priorityCustomerSizeLong == ReadBytes(sizeLong.rest, 4) IN IF ~priorityCustomerSizeLong.ok THEN Fail ELSE
    LET condition == ReadBytes(priorityCustomerSizeLong.rest, 1) IN IF ~condition.ok THEN Fail ELSE
    Ok([ nanoseconds              |-> nanoseconds.value,
         strategyId               |-> strategyId.value,
         priceLong                |-> priceLong.value,
         sizeLong                 |-> sizeLong.value,
         priorityCustomerSizeLong |-> priorityCustomerSizeLong.value,
         condition                |-> condition.value ], condition.rest)

ZeroComplexTopOfMarketBestBidOrOfferWideFormatOfferMessage ==
    [ nanoseconds              |-> [i \in 1 .. 4 |-> 0],
      strategyId               |-> [i \in 1 .. 4 |-> 0],
      priceLong                |-> [i \in 1 .. 8 |-> 0],
      sizeLong                 |-> [i \in 1 .. 4 |-> 0],
      priorityCustomerSizeLong |-> [i \in 1 .. 4 |-> 0],
      condition                |-> [i \in 1 .. 1 |-> 0] ]

(* Complex Top Of Market Best Bid Or Offer Wide Format Offer Message at zero, then each field in turn at the values it is checked at *)
CheckedComplexTopOfMarketBestBidOrOfferWideFormatOfferMessage ==
    { ZeroComplexTopOfMarketBestBidOrOfferWideFormatOfferMessage }
        \cup { [ZeroComplexTopOfMarketBestBidOrOfferWideFormatOfferMessage EXCEPT !.nanoseconds = one] : one \in Sample(4) }
        \cup { [ZeroComplexTopOfMarketBestBidOrOfferWideFormatOfferMessage EXCEPT !.strategyId = one] : one \in Sample(4) }
        \cup { [ZeroComplexTopOfMarketBestBidOrOfferWideFormatOfferMessage EXCEPT !.priceLong = one] : one \in Sample(8) }
        \cup { [ZeroComplexTopOfMarketBestBidOrOfferWideFormatOfferMessage EXCEPT !.sizeLong = one] : one \in Sample(4) }
        \cup { [ZeroComplexTopOfMarketBestBidOrOfferWideFormatOfferMessage EXCEPT !.priorityCustomerSizeLong = one] : one \in Sample(4) }
        \cup { [ZeroComplexTopOfMarketBestBidOrOfferWideFormatOfferMessage EXCEPT !.condition = one] : one \in Sample(1) }

(***************************************************************************)
(* Complex Double Sided Top Of Market Best Bid And Offer Compact Format    *)
(* Message: 22 bytes                                                       *)
(***************************************************************************)

ComplexDoubleSidedTopOfMarketBestBidAndOfferCompactFormatMessage ==
    [ nanoseconds                    : Sample(4),
      strategyId                     : Sample(4),
      bidPriceShort                  : Sample(2),
      bidSizeShort                   : Sample(2),
      bidPriorityCustomerSizeShort   : Sample(2),
      bidCondition                   : Sample(1),
      offerPriceShort                : Sample(2),
      offerSizeShort                 : Sample(2),
      offerPriorityCustomerSizeShort : Sample(2),
      offerCondition                 : Sample(1) ]

EncodeComplexDoubleSidedTopOfMarketBestBidAndOfferCompactFormatMessage(message) ==
    message.nanoseconds
        \o message.strategyId
        \o message.bidPriceShort
        \o message.bidSizeShort
        \o message.bidPriorityCustomerSizeShort
        \o message.bidCondition
        \o message.offerPriceShort
        \o message.offerSizeShort
        \o message.offerPriorityCustomerSizeShort
        \o message.offerCondition

DecodeComplexDoubleSidedTopOfMarketBestBidAndOfferCompactFormatMessage(bytes) ==
    LET nanoseconds == ReadBytes(bytes, 4) IN IF ~nanoseconds.ok THEN Fail ELSE
    LET strategyId == ReadBytes(nanoseconds.rest, 4) IN IF ~strategyId.ok THEN Fail ELSE
    LET bidPriceShort == ReadBytes(strategyId.rest, 2) IN IF ~bidPriceShort.ok THEN Fail ELSE
    LET bidSizeShort == ReadBytes(bidPriceShort.rest, 2) IN IF ~bidSizeShort.ok THEN Fail ELSE
    LET bidPriorityCustomerSizeShort == ReadBytes(bidSizeShort.rest, 2) IN IF ~bidPriorityCustomerSizeShort.ok THEN Fail ELSE
    LET bidCondition == ReadBytes(bidPriorityCustomerSizeShort.rest, 1) IN IF ~bidCondition.ok THEN Fail ELSE
    LET offerPriceShort == ReadBytes(bidCondition.rest, 2) IN IF ~offerPriceShort.ok THEN Fail ELSE
    LET offerSizeShort == ReadBytes(offerPriceShort.rest, 2) IN IF ~offerSizeShort.ok THEN Fail ELSE
    LET offerPriorityCustomerSizeShort == ReadBytes(offerSizeShort.rest, 2) IN IF ~offerPriorityCustomerSizeShort.ok THEN Fail ELSE
    LET offerCondition == ReadBytes(offerPriorityCustomerSizeShort.rest, 1) IN IF ~offerCondition.ok THEN Fail ELSE
    Ok([ nanoseconds                    |-> nanoseconds.value,
         strategyId                     |-> strategyId.value,
         bidPriceShort                  |-> bidPriceShort.value,
         bidSizeShort                   |-> bidSizeShort.value,
         bidPriorityCustomerSizeShort   |-> bidPriorityCustomerSizeShort.value,
         bidCondition                   |-> bidCondition.value,
         offerPriceShort                |-> offerPriceShort.value,
         offerSizeShort                 |-> offerSizeShort.value,
         offerPriorityCustomerSizeShort |-> offerPriorityCustomerSizeShort.value,
         offerCondition                 |-> offerCondition.value ], offerCondition.rest)

ZeroComplexDoubleSidedTopOfMarketBestBidAndOfferCompactFormatMessage ==
    [ nanoseconds                    |-> [i \in 1 .. 4 |-> 0],
      strategyId                     |-> [i \in 1 .. 4 |-> 0],
      bidPriceShort                  |-> [i \in 1 .. 2 |-> 0],
      bidSizeShort                   |-> [i \in 1 .. 2 |-> 0],
      bidPriorityCustomerSizeShort   |-> [i \in 1 .. 2 |-> 0],
      bidCondition                   |-> [i \in 1 .. 1 |-> 0],
      offerPriceShort                |-> [i \in 1 .. 2 |-> 0],
      offerSizeShort                 |-> [i \in 1 .. 2 |-> 0],
      offerPriorityCustomerSizeShort |-> [i \in 1 .. 2 |-> 0],
      offerCondition                 |-> [i \in 1 .. 1 |-> 0] ]

(* Complex Double Sided Top Of Market Best Bid And Offer Compact Format Message at zero, then each field in turn at the values it is checked at *)
CheckedComplexDoubleSidedTopOfMarketBestBidAndOfferCompactFormatMessage ==
    { ZeroComplexDoubleSidedTopOfMarketBestBidAndOfferCompactFormatMessage }
        \cup { [ZeroComplexDoubleSidedTopOfMarketBestBidAndOfferCompactFormatMessage EXCEPT !.nanoseconds = one] : one \in Sample(4) }
        \cup { [ZeroComplexDoubleSidedTopOfMarketBestBidAndOfferCompactFormatMessage EXCEPT !.strategyId = one] : one \in Sample(4) }
        \cup { [ZeroComplexDoubleSidedTopOfMarketBestBidAndOfferCompactFormatMessage EXCEPT !.bidPriceShort = one] : one \in Sample(2) }
        \cup { [ZeroComplexDoubleSidedTopOfMarketBestBidAndOfferCompactFormatMessage EXCEPT !.bidSizeShort = one] : one \in Sample(2) }
        \cup { [ZeroComplexDoubleSidedTopOfMarketBestBidAndOfferCompactFormatMessage EXCEPT !.bidPriorityCustomerSizeShort = one] : one \in Sample(2) }
        \cup { [ZeroComplexDoubleSidedTopOfMarketBestBidAndOfferCompactFormatMessage EXCEPT !.bidCondition = one] : one \in Sample(1) }
        \cup { [ZeroComplexDoubleSidedTopOfMarketBestBidAndOfferCompactFormatMessage EXCEPT !.offerPriceShort = one] : one \in Sample(2) }
        \cup { [ZeroComplexDoubleSidedTopOfMarketBestBidAndOfferCompactFormatMessage EXCEPT !.offerSizeShort = one] : one \in Sample(2) }
        \cup { [ZeroComplexDoubleSidedTopOfMarketBestBidAndOfferCompactFormatMessage EXCEPT !.offerPriorityCustomerSizeShort = one] : one \in Sample(2) }
        \cup { [ZeroComplexDoubleSidedTopOfMarketBestBidAndOfferCompactFormatMessage EXCEPT !.offerCondition = one] : one \in Sample(1) }

(***************************************************************************)
(* Complex Double Sided Top Of Market Best Bid And Offer Wide Format       *)
(* Message: 42 bytes                                                       *)
(***************************************************************************)

ComplexDoubleSidedTopOfMarketBestBidAndOfferWideFormatMessage ==
    [ nanoseconds                   : Sample(4),
      strategyId                    : Sample(4),
      bidPriceLong                  : Sample(8),
      bidSizeLong                   : Sample(4),
      bidPriorityCustomerSizeLong   : Sample(4),
      bidCondition                  : Sample(1),
      offerPriceLong                : Sample(8),
      offerSizeLong                 : Sample(4),
      offerPriorityCustomerSizeLong : Sample(4),
      offerCondition                : Sample(1) ]

EncodeComplexDoubleSidedTopOfMarketBestBidAndOfferWideFormatMessage(message) ==
    message.nanoseconds
        \o message.strategyId
        \o message.bidPriceLong
        \o message.bidSizeLong
        \o message.bidPriorityCustomerSizeLong
        \o message.bidCondition
        \o message.offerPriceLong
        \o message.offerSizeLong
        \o message.offerPriorityCustomerSizeLong
        \o message.offerCondition

DecodeComplexDoubleSidedTopOfMarketBestBidAndOfferWideFormatMessage(bytes) ==
    LET nanoseconds == ReadBytes(bytes, 4) IN IF ~nanoseconds.ok THEN Fail ELSE
    LET strategyId == ReadBytes(nanoseconds.rest, 4) IN IF ~strategyId.ok THEN Fail ELSE
    LET bidPriceLong == ReadBytes(strategyId.rest, 8) IN IF ~bidPriceLong.ok THEN Fail ELSE
    LET bidSizeLong == ReadBytes(bidPriceLong.rest, 4) IN IF ~bidSizeLong.ok THEN Fail ELSE
    LET bidPriorityCustomerSizeLong == ReadBytes(bidSizeLong.rest, 4) IN IF ~bidPriorityCustomerSizeLong.ok THEN Fail ELSE
    LET bidCondition == ReadBytes(bidPriorityCustomerSizeLong.rest, 1) IN IF ~bidCondition.ok THEN Fail ELSE
    LET offerPriceLong == ReadBytes(bidCondition.rest, 8) IN IF ~offerPriceLong.ok THEN Fail ELSE
    LET offerSizeLong == ReadBytes(offerPriceLong.rest, 4) IN IF ~offerSizeLong.ok THEN Fail ELSE
    LET offerPriorityCustomerSizeLong == ReadBytes(offerSizeLong.rest, 4) IN IF ~offerPriorityCustomerSizeLong.ok THEN Fail ELSE
    LET offerCondition == ReadBytes(offerPriorityCustomerSizeLong.rest, 1) IN IF ~offerCondition.ok THEN Fail ELSE
    Ok([ nanoseconds                   |-> nanoseconds.value,
         strategyId                    |-> strategyId.value,
         bidPriceLong                  |-> bidPriceLong.value,
         bidSizeLong                   |-> bidSizeLong.value,
         bidPriorityCustomerSizeLong   |-> bidPriorityCustomerSizeLong.value,
         bidCondition                  |-> bidCondition.value,
         offerPriceLong                |-> offerPriceLong.value,
         offerSizeLong                 |-> offerSizeLong.value,
         offerPriorityCustomerSizeLong |-> offerPriorityCustomerSizeLong.value,
         offerCondition                |-> offerCondition.value ], offerCondition.rest)

ZeroComplexDoubleSidedTopOfMarketBestBidAndOfferWideFormatMessage ==
    [ nanoseconds                   |-> [i \in 1 .. 4 |-> 0],
      strategyId                    |-> [i \in 1 .. 4 |-> 0],
      bidPriceLong                  |-> [i \in 1 .. 8 |-> 0],
      bidSizeLong                   |-> [i \in 1 .. 4 |-> 0],
      bidPriorityCustomerSizeLong   |-> [i \in 1 .. 4 |-> 0],
      bidCondition                  |-> [i \in 1 .. 1 |-> 0],
      offerPriceLong                |-> [i \in 1 .. 8 |-> 0],
      offerSizeLong                 |-> [i \in 1 .. 4 |-> 0],
      offerPriorityCustomerSizeLong |-> [i \in 1 .. 4 |-> 0],
      offerCondition                |-> [i \in 1 .. 1 |-> 0] ]

(* Complex Double Sided Top Of Market Best Bid And Offer Wide Format Message at zero, then each field in turn at the values it is checked at *)
CheckedComplexDoubleSidedTopOfMarketBestBidAndOfferWideFormatMessage ==
    { ZeroComplexDoubleSidedTopOfMarketBestBidAndOfferWideFormatMessage }
        \cup { [ZeroComplexDoubleSidedTopOfMarketBestBidAndOfferWideFormatMessage EXCEPT !.nanoseconds = one] : one \in Sample(4) }
        \cup { [ZeroComplexDoubleSidedTopOfMarketBestBidAndOfferWideFormatMessage EXCEPT !.strategyId = one] : one \in Sample(4) }
        \cup { [ZeroComplexDoubleSidedTopOfMarketBestBidAndOfferWideFormatMessage EXCEPT !.bidPriceLong = one] : one \in Sample(8) }
        \cup { [ZeroComplexDoubleSidedTopOfMarketBestBidAndOfferWideFormatMessage EXCEPT !.bidSizeLong = one] : one \in Sample(4) }
        \cup { [ZeroComplexDoubleSidedTopOfMarketBestBidAndOfferWideFormatMessage EXCEPT !.bidPriorityCustomerSizeLong = one] : one \in Sample(4) }
        \cup { [ZeroComplexDoubleSidedTopOfMarketBestBidAndOfferWideFormatMessage EXCEPT !.bidCondition = one] : one \in Sample(1) }
        \cup { [ZeroComplexDoubleSidedTopOfMarketBestBidAndOfferWideFormatMessage EXCEPT !.offerPriceLong = one] : one \in Sample(8) }
        \cup { [ZeroComplexDoubleSidedTopOfMarketBestBidAndOfferWideFormatMessage EXCEPT !.offerSizeLong = one] : one \in Sample(4) }
        \cup { [ZeroComplexDoubleSidedTopOfMarketBestBidAndOfferWideFormatMessage EXCEPT !.offerPriorityCustomerSizeLong = one] : one \in Sample(4) }
        \cup { [ZeroComplexDoubleSidedTopOfMarketBestBidAndOfferWideFormatMessage EXCEPT !.offerCondition = one] : one \in Sample(1) }

(***************************************************************************)
(* Strategy Last Sale Message: 41 bytes                                    *)
(***************************************************************************)

StrategyLastSaleMessage ==
    [ nanoseconds    : Sample(4),
      strategyId     : Sample(4),
      tradeId        : Sample(4),
      netPrice       : Sample(8),
      sizeLong       : Sample(4),
      tradeCondition : Sample(1),
      reserved16     : Sample(16) ]

EncodeStrategyLastSaleMessage(message) ==
    message.nanoseconds
        \o message.strategyId
        \o message.tradeId
        \o message.netPrice
        \o message.sizeLong
        \o message.tradeCondition
        \o message.reserved16

DecodeStrategyLastSaleMessage(bytes) ==
    LET nanoseconds == ReadBytes(bytes, 4) IN IF ~nanoseconds.ok THEN Fail ELSE
    LET strategyId == ReadBytes(nanoseconds.rest, 4) IN IF ~strategyId.ok THEN Fail ELSE
    LET tradeId == ReadBytes(strategyId.rest, 4) IN IF ~tradeId.ok THEN Fail ELSE
    LET netPrice == ReadBytes(tradeId.rest, 8) IN IF ~netPrice.ok THEN Fail ELSE
    LET sizeLong == ReadBytes(netPrice.rest, 4) IN IF ~sizeLong.ok THEN Fail ELSE
    LET tradeCondition == ReadBytes(sizeLong.rest, 1) IN IF ~tradeCondition.ok THEN Fail ELSE
    LET reserved16 == ReadBytes(tradeCondition.rest, 16) IN IF ~reserved16.ok THEN Fail ELSE
    Ok([ nanoseconds    |-> nanoseconds.value,
         strategyId     |-> strategyId.value,
         tradeId        |-> tradeId.value,
         netPrice       |-> netPrice.value,
         sizeLong       |-> sizeLong.value,
         tradeCondition |-> tradeCondition.value,
         reserved16     |-> reserved16.value ], reserved16.rest)

ZeroStrategyLastSaleMessage ==
    [ nanoseconds    |-> [i \in 1 .. 4 |-> 0],
      strategyId     |-> [i \in 1 .. 4 |-> 0],
      tradeId        |-> [i \in 1 .. 4 |-> 0],
      netPrice       |-> [i \in 1 .. 8 |-> 0],
      sizeLong       |-> [i \in 1 .. 4 |-> 0],
      tradeCondition |-> [i \in 1 .. 1 |-> 0],
      reserved16     |-> [i \in 1 .. 16 |-> 0] ]

(* Strategy Last Sale Message at zero, then each field in turn at the values it is checked at *)
CheckedStrategyLastSaleMessage ==
    { ZeroStrategyLastSaleMessage }
        \cup { [ZeroStrategyLastSaleMessage EXCEPT !.nanoseconds = one] : one \in Sample(4) }
        \cup { [ZeroStrategyLastSaleMessage EXCEPT !.strategyId = one] : one \in Sample(4) }
        \cup { [ZeroStrategyLastSaleMessage EXCEPT !.tradeId = one] : one \in Sample(4) }
        \cup { [ZeroStrategyLastSaleMessage EXCEPT !.netPrice = one] : one \in Sample(8) }
        \cup { [ZeroStrategyLastSaleMessage EXCEPT !.sizeLong = one] : one \in Sample(4) }
        \cup { [ZeroStrategyLastSaleMessage EXCEPT !.tradeCondition = one] : one \in Sample(1) }
        \cup { [ZeroStrategyLastSaleMessage EXCEPT !.reserved16 = one] : one \in Sample(16) }

(***************************************************************************)
(* Underlying Trading Status Notification Message: 25 bytes                *)
(***************************************************************************)

UnderlyingTradingStatusNotificationMessage ==
    [ nanoseconds                      : Sample(4),
      underlyingSymbol                 : Sample(11),
      tradingStatus                    : Sample(1),
      eventReason                      : Sample(1),
      expectedEventTimeSecondsPart     : Sample(4),
      expectedEventTimeNanoSecondsPart : Sample(4) ]

EncodeUnderlyingTradingStatusNotificationMessage(message) ==
    message.nanoseconds
        \o message.underlyingSymbol
        \o message.tradingStatus
        \o message.eventReason
        \o message.expectedEventTimeSecondsPart
        \o message.expectedEventTimeNanoSecondsPart

DecodeUnderlyingTradingStatusNotificationMessage(bytes) ==
    LET nanoseconds == ReadBytes(bytes, 4) IN IF ~nanoseconds.ok THEN Fail ELSE
    LET underlyingSymbol == ReadBytes(nanoseconds.rest, 11) IN IF ~underlyingSymbol.ok THEN Fail ELSE
    LET tradingStatus == ReadBytes(underlyingSymbol.rest, 1) IN IF ~tradingStatus.ok THEN Fail ELSE
    LET eventReason == ReadBytes(tradingStatus.rest, 1) IN IF ~eventReason.ok THEN Fail ELSE
    LET expectedEventTimeSecondsPart == ReadBytes(eventReason.rest, 4) IN IF ~expectedEventTimeSecondsPart.ok THEN Fail ELSE
    LET expectedEventTimeNanoSecondsPart == ReadBytes(expectedEventTimeSecondsPart.rest, 4) IN IF ~expectedEventTimeNanoSecondsPart.ok THEN Fail ELSE
    Ok([ nanoseconds                      |-> nanoseconds.value,
         underlyingSymbol                 |-> underlyingSymbol.value,
         tradingStatus                    |-> tradingStatus.value,
         eventReason                      |-> eventReason.value,
         expectedEventTimeSecondsPart     |-> expectedEventTimeSecondsPart.value,
         expectedEventTimeNanoSecondsPart |-> expectedEventTimeNanoSecondsPart.value ], expectedEventTimeNanoSecondsPart.rest)

ZeroUnderlyingTradingStatusNotificationMessage ==
    [ nanoseconds                      |-> [i \in 1 .. 4 |-> 0],
      underlyingSymbol                 |-> [i \in 1 .. 11 |-> 0],
      tradingStatus                    |-> [i \in 1 .. 1 |-> 0],
      eventReason                      |-> [i \in 1 .. 1 |-> 0],
      expectedEventTimeSecondsPart     |-> [i \in 1 .. 4 |-> 0],
      expectedEventTimeNanoSecondsPart |-> [i \in 1 .. 4 |-> 0] ]

(* Underlying Trading Status Notification Message at zero, then each field in turn at the values it is checked at *)
CheckedUnderlyingTradingStatusNotificationMessage ==
    { ZeroUnderlyingTradingStatusNotificationMessage }
        \cup { [ZeroUnderlyingTradingStatusNotificationMessage EXCEPT !.nanoseconds = one] : one \in Sample(4) }
        \cup { [ZeroUnderlyingTradingStatusNotificationMessage EXCEPT !.underlyingSymbol = one] : one \in Sample(11) }
        \cup { [ZeroUnderlyingTradingStatusNotificationMessage EXCEPT !.tradingStatus = one] : one \in Sample(1) }
        \cup { [ZeroUnderlyingTradingStatusNotificationMessage EXCEPT !.eventReason = one] : one \in Sample(1) }
        \cup { [ZeroUnderlyingTradingStatusNotificationMessage EXCEPT !.expectedEventTimeSecondsPart = one] : one \in Sample(4) }
        \cup { [ZeroUnderlyingTradingStatusNotificationMessage EXCEPT !.expectedEventTimeNanoSecondsPart = one] : one \in Sample(4) }

(***************************************************************************)
(* Data, selected by Message Type                                          *)
(***************************************************************************)

SystemTimeMessageCode == 49  \* "1"
SimpleSeriesUpdateMessageCode == 80  \* "P"
ComplexStrategyDefinitionMessageCode == 67  \* "C"
SystemStateMessageCode == 83  \* "S"
ComplexTopOfMarketBestBidOrOfferCompactFormatBidMessageCode == 98  \* "b"
ComplexTopOfMarketBestBidOrOfferCompactFormatOfferMessageCode == 111  \* "o"
ComplexTopOfMarketBestBidOrOfferWideFormatBidMessageCode == 101  \* "e"
ComplexTopOfMarketBestBidOrOfferWideFormatOfferMessageCode == 102  \* "f"
ComplexDoubleSidedTopOfMarketBestBidAndOfferCompactFormatMessageCode == 109  \* "m"
ComplexDoubleSidedTopOfMarketBestBidAndOfferWideFormatMessageCode == 119  \* "w"
StrategyLastSaleMessageCode == 116  \* "t"
UnderlyingTradingStatusNotificationMessageCode == 72  \* "H"

Data ==
    [ tag : {SystemTimeMessageCode}, body : SystemTimeMessage ]
        \cup [ tag : {SimpleSeriesUpdateMessageCode}, body : SimpleSeriesUpdateMessage ]
        \cup [ tag : {ComplexStrategyDefinitionMessageCode}, body : ComplexStrategyDefinitionMessage ]
        \cup [ tag : {SystemStateMessageCode}, body : SystemStateMessage ]
        \cup [ tag : {ComplexTopOfMarketBestBidOrOfferCompactFormatBidMessageCode}, body : ComplexTopOfMarketBestBidOrOfferCompactFormatBidMessage ]
        \cup [ tag : {ComplexTopOfMarketBestBidOrOfferCompactFormatOfferMessageCode}, body : ComplexTopOfMarketBestBidOrOfferCompactFormatOfferMessage ]
        \cup [ tag : {ComplexTopOfMarketBestBidOrOfferWideFormatBidMessageCode}, body : ComplexTopOfMarketBestBidOrOfferWideFormatBidMessage ]
        \cup [ tag : {ComplexTopOfMarketBestBidOrOfferWideFormatOfferMessageCode}, body : ComplexTopOfMarketBestBidOrOfferWideFormatOfferMessage ]
        \cup [ tag : {ComplexDoubleSidedTopOfMarketBestBidAndOfferCompactFormatMessageCode}, body : ComplexDoubleSidedTopOfMarketBestBidAndOfferCompactFormatMessage ]
        \cup [ tag : {ComplexDoubleSidedTopOfMarketBestBidAndOfferWideFormatMessageCode}, body : ComplexDoubleSidedTopOfMarketBestBidAndOfferWideFormatMessage ]
        \cup [ tag : {StrategyLastSaleMessageCode}, body : StrategyLastSaleMessage ]
        \cup [ tag : {UnderlyingTradingStatusNotificationMessageCode}, body : UnderlyingTradingStatusNotificationMessage ]

EncodeData(message) ==
    CASE message.tag = SystemTimeMessageCode -> EncodeSystemTimeMessage(message.body)
      [] message.tag = SimpleSeriesUpdateMessageCode -> EncodeSimpleSeriesUpdateMessage(message.body)
      [] message.tag = ComplexStrategyDefinitionMessageCode -> EncodeComplexStrategyDefinitionMessage(message.body)
      [] message.tag = SystemStateMessageCode -> EncodeSystemStateMessage(message.body)
      [] message.tag = ComplexTopOfMarketBestBidOrOfferCompactFormatBidMessageCode -> EncodeComplexTopOfMarketBestBidOrOfferCompactFormatBidMessage(message.body)
      [] message.tag = ComplexTopOfMarketBestBidOrOfferCompactFormatOfferMessageCode -> EncodeComplexTopOfMarketBestBidOrOfferCompactFormatOfferMessage(message.body)
      [] message.tag = ComplexTopOfMarketBestBidOrOfferWideFormatBidMessageCode -> EncodeComplexTopOfMarketBestBidOrOfferWideFormatBidMessage(message.body)
      [] message.tag = ComplexTopOfMarketBestBidOrOfferWideFormatOfferMessageCode -> EncodeComplexTopOfMarketBestBidOrOfferWideFormatOfferMessage(message.body)
      [] message.tag = ComplexDoubleSidedTopOfMarketBestBidAndOfferCompactFormatMessageCode -> EncodeComplexDoubleSidedTopOfMarketBestBidAndOfferCompactFormatMessage(message.body)
      [] message.tag = ComplexDoubleSidedTopOfMarketBestBidAndOfferWideFormatMessageCode -> EncodeComplexDoubleSidedTopOfMarketBestBidAndOfferWideFormatMessage(message.body)
      [] message.tag = StrategyLastSaleMessageCode -> EncodeStrategyLastSaleMessage(message.body)
      [] message.tag = UnderlyingTradingStatusNotificationMessageCode -> EncodeUnderlyingTradingStatusNotificationMessage(message.body)

DecodeData(tag, bytes) ==
    LET read ==
            CASE tag = SystemTimeMessageCode -> DecodeSystemTimeMessage(bytes)
              [] tag = SimpleSeriesUpdateMessageCode -> DecodeSimpleSeriesUpdateMessage(bytes)
              [] tag = ComplexStrategyDefinitionMessageCode -> DecodeComplexStrategyDefinitionMessage(bytes)
              [] tag = SystemStateMessageCode -> DecodeSystemStateMessage(bytes)
              [] tag = ComplexTopOfMarketBestBidOrOfferCompactFormatBidMessageCode -> DecodeComplexTopOfMarketBestBidOrOfferCompactFormatBidMessage(bytes)
              [] tag = ComplexTopOfMarketBestBidOrOfferCompactFormatOfferMessageCode -> DecodeComplexTopOfMarketBestBidOrOfferCompactFormatOfferMessage(bytes)
              [] tag = ComplexTopOfMarketBestBidOrOfferWideFormatBidMessageCode -> DecodeComplexTopOfMarketBestBidOrOfferWideFormatBidMessage(bytes)
              [] tag = ComplexTopOfMarketBestBidOrOfferWideFormatOfferMessageCode -> DecodeComplexTopOfMarketBestBidOrOfferWideFormatOfferMessage(bytes)
              [] tag = ComplexDoubleSidedTopOfMarketBestBidAndOfferCompactFormatMessageCode -> DecodeComplexDoubleSidedTopOfMarketBestBidAndOfferCompactFormatMessage(bytes)
              [] tag = ComplexDoubleSidedTopOfMarketBestBidAndOfferWideFormatMessageCode -> DecodeComplexDoubleSidedTopOfMarketBestBidAndOfferWideFormatMessage(bytes)
              [] tag = StrategyLastSaleMessageCode -> DecodeStrategyLastSaleMessage(bytes)
              [] tag = UnderlyingTradingStatusNotificationMessageCode -> DecodeUnderlyingTradingStatusNotificationMessage(bytes)
              [] OTHER -> Fail
    IN  IF ~read.ok THEN Fail ELSE Ok([tag |-> tag, body |-> read.value], read.rest)

ZeroData == [tag |-> SystemTimeMessageCode, body |-> ZeroSystemTimeMessage]

(* Each Data in turn, at the values the message it names is checked at *)
CheckedData ==
    { [tag |-> SystemTimeMessageCode, body |-> one] : one \in CheckedSystemTimeMessage }
        \cup { [tag |-> SimpleSeriesUpdateMessageCode, body |-> one] : one \in CheckedSimpleSeriesUpdateMessage }
        \cup { [tag |-> ComplexStrategyDefinitionMessageCode, body |-> one] : one \in CheckedComplexStrategyDefinitionMessage }
        \cup { [tag |-> SystemStateMessageCode, body |-> one] : one \in CheckedSystemStateMessage }
        \cup { [tag |-> ComplexTopOfMarketBestBidOrOfferCompactFormatBidMessageCode, body |-> one] : one \in CheckedComplexTopOfMarketBestBidOrOfferCompactFormatBidMessage }
        \cup { [tag |-> ComplexTopOfMarketBestBidOrOfferCompactFormatOfferMessageCode, body |-> one] : one \in CheckedComplexTopOfMarketBestBidOrOfferCompactFormatOfferMessage }
        \cup { [tag |-> ComplexTopOfMarketBestBidOrOfferWideFormatBidMessageCode, body |-> one] : one \in CheckedComplexTopOfMarketBestBidOrOfferWideFormatBidMessage }
        \cup { [tag |-> ComplexTopOfMarketBestBidOrOfferWideFormatOfferMessageCode, body |-> one] : one \in CheckedComplexTopOfMarketBestBidOrOfferWideFormatOfferMessage }
        \cup { [tag |-> ComplexDoubleSidedTopOfMarketBestBidAndOfferCompactFormatMessageCode, body |-> one] : one \in CheckedComplexDoubleSidedTopOfMarketBestBidAndOfferCompactFormatMessage }
        \cup { [tag |-> ComplexDoubleSidedTopOfMarketBestBidAndOfferWideFormatMessageCode, body |-> one] : one \in CheckedComplexDoubleSidedTopOfMarketBestBidAndOfferWideFormatMessage }
        \cup { [tag |-> StrategyLastSaleMessageCode, body |-> one] : one \in CheckedStrategyLastSaleMessage }
        \cup { [tag |-> UnderlyingTradingStatusNotificationMessageCode, body |-> one] : one \in CheckedUnderlyingTradingStatusNotificationMessage }

(***************************************************************************)
(* Application Message                                                     *)
(***************************************************************************)

ApplicationMessage ==
    [ data : Data ]

EncodeApplicationMessage(message) ==
    EncodeUIntBE(message.data.tag, 1)
        \o EncodeData(message.data)

DecodeApplicationMessage(bytes) ==
    LET messageType == ReadUIntBE(bytes, 1) IN IF ~messageType.ok THEN Fail ELSE
    LET data == DecodeData(messageType.value, messageType.rest) IN IF ~data.ok THEN Fail ELSE
    Ok([ data |-> data.value ], data.rest)

ZeroApplicationMessage ==
    [ data |-> ZeroData ]

(* Application Message at zero, then each field in turn at the values it is checked at *)
CheckedApplicationMessage ==
    { ZeroApplicationMessage }
        \cup { [ZeroApplicationMessage EXCEPT !.data = one] : one \in CheckedData }

(***************************************************************************)
(* Payload, selected by Packet Type                                        *)
(***************************************************************************)

HeartbeatCode == 0  \* 0x00
StartOfSessionCode == 1  \* 0x01
EndOfSessionCode == 2  \* 0x02
ApplicationMessageCode == 3  \* 0x03

Payload ==
    [ tag : {HeartbeatCode}, body : {[empty |-> 0]} ]
        \cup [ tag : {StartOfSessionCode}, body : {[empty |-> 0]} ]
        \cup [ tag : {EndOfSessionCode}, body : {[empty |-> 0]} ]
        \cup [ tag : {ApplicationMessageCode}, body : ApplicationMessage ]

EncodePayload(message) ==
    CASE message.tag = HeartbeatCode -> << >>
      [] message.tag = StartOfSessionCode -> << >>
      [] message.tag = EndOfSessionCode -> << >>
      [] message.tag = ApplicationMessageCode -> EncodeApplicationMessage(message.body)

DecodePayload(tag, bytes) ==
    LET read ==
            CASE tag = HeartbeatCode -> Ok([empty |-> 0], bytes)
              [] tag = StartOfSessionCode -> Ok([empty |-> 0], bytes)
              [] tag = EndOfSessionCode -> Ok([empty |-> 0], bytes)
              [] tag = ApplicationMessageCode -> DecodeApplicationMessage(bytes)
              [] OTHER -> Fail
    IN  IF ~read.ok THEN Fail ELSE Ok([tag |-> tag, body |-> read.value], read.rest)

ZeroPayload == [tag |-> HeartbeatCode, body |-> [empty |-> 0]]

(* Each Payload in turn, at the values the message it names is checked at *)
CheckedPayload ==
    { [tag |-> HeartbeatCode, body |-> [empty |-> 0]] }
        \cup { [tag |-> StartOfSessionCode, body |-> [empty |-> 0]] }
        \cup { [tag |-> EndOfSessionCode, body |-> [empty |-> 0]] }
        \cup { [tag |-> ApplicationMessageCode, body |-> one] : one \in CheckedApplicationMessage }

(***************************************************************************)
(* Mach Message, framed by Packet Length                                   *)
(***************************************************************************)

MachMessage ==
    [ sequenceNumber : Sample(8),
      sessionNumber  : Sample(1),
      payload        : Payload ]

EncodeMachMessageBody(message) ==
    EncodeUIntBE(message.payload.tag, 1)
        \o message.sessionNumber
        \o EncodePayload(message.payload)

(* Packet Length counts the bytes it frames, so it is written from them *)
EncodeMachMessage(message) ==
    LET body == EncodeMachMessageBody(message)
    IN  message.sequenceNumber \o EncodeUIntLE(Len(body) + 10, 2) \o body

DecodeMachMessage(bytes) ==
    LET sequenceNumber == ReadBytes(bytes, 8) IN IF ~sequenceNumber.ok THEN Fail ELSE
    LET length == ReadUIntLE(sequenceNumber.rest, 2) IN IF ~length.ok THEN Fail ELSE
    LET size == length.value - 10 IN
    IF size < 0 \/ Len(length.rest) < size THEN Fail ELSE
    LET framed == SubSeq(length.rest, 1, size)
        beyond == SubSeq(length.rest, size + 1, Len(length.rest))
    IN
    LET packetType == ReadUIntBE(framed, 1) IN IF ~packetType.ok THEN Fail ELSE
    LET sessionNumber == ReadBytes(packetType.rest, 1) IN IF ~sessionNumber.ok THEN Fail ELSE
    LET payload == DecodePayload(packetType.value, sessionNumber.rest) IN IF ~payload.ok THEN Fail ELSE
    IF payload.rest # << >> THEN Fail ELSE
    Ok([ sequenceNumber |-> sequenceNumber.value,
         sessionNumber  |-> sessionNumber.value,
         payload        |-> payload.value ], beyond)

ZeroMachMessage ==
    [ sequenceNumber |-> [i \in 1 .. 8 |-> 0],
      sessionNumber  |-> [i \in 1 .. 1 |-> 0],
      payload        |-> ZeroPayload ]

(* Mach Message at zero, then each field in turn at the values it is checked at *)
CheckedMachMessage ==
    { ZeroMachMessage }
        \cup { [ZeroMachMessage EXCEPT !.sequenceNumber = one] : one \in Sample(8) }
        \cup { [ZeroMachMessage EXCEPT !.sessionNumber = one] : one \in Sample(1) }
        \cup { [ZeroMachMessage EXCEPT !.payload = one] : one \in CheckedPayload }

(* Does a Mach Message end the session? Nothing may follow one that does *)
EndsSessionMachMessage(message) == message.payload.tag \in {EndOfSessionCode}

(* A run of Mach Message, written one after another *)
RECURSIVE EncodeMachMessageList(_)
EncodeMachMessageList(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeMachMessage(Head(messages)) \o EncodeMachMessageList(Tail(messages))

(* As many Mach Message as the bytes hold, which is what its payload rule states. *)
(* Each one takes bytes off the reader, so the run ends where the data does. *)
(* Only the last of them may end the session, so one that does with bytes left fails *)
RECURSIVE ReadMachMessageAll(_)
ReadMachMessageAll(bytes) ==
    IF bytes = << >>
    THEN Ok(<< >>, << >>)
    ELSE LET one == DecodeMachMessage(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE IF EndsSessionMachMessage(one.value) /\ one.rest # << >> THEN Fail
             ELSE LET more == ReadMachMessageAll(one.rest)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Mach Message of each kind, for the lists that carry them *)
OneMachMessage ==
    { [ZeroMachMessage EXCEPT !.payload = [tag |-> HeartbeatCode, body |-> [empty |-> 0]]],
      [ZeroMachMessage EXCEPT !.payload = [tag |-> StartOfSessionCode, body |-> [empty |-> 0]]],
      [ZeroMachMessage EXCEPT !.payload = [tag |-> EndOfSessionCode, body |-> [empty |-> 0]]],
      [ZeroMachMessage EXCEPT !.payload = [tag |-> ApplicationMessageCode, body |-> ZeroApplicationMessage]] }

(* The runs of Mach Message checked: none, one, two of a kind and each kind followed by *)
(* another, keeping those in which only the last may end the session *)
SampleMachMessageLists ==
    { run \in SampleLists(OneMachMessage) \cup { <<one, other>> : one \in OneMachMessage, other \in OneMachMessage } :
          \A at \in 1 .. Len(run) - 1 : ~EndsSessionMachMessage(run[at]) }

(***************************************************************************)
(* Udp Packet                                                              *)
(***************************************************************************)

UdpPacket ==
    [ machMessage : SampleMachMessageLists ]

EncodeUdpPacket(message) ==
    EncodeMachMessageList(message.machMessage)

DecodeUdpPacket(bytes) ==
    LET machMessage == ReadMachMessageAll(bytes) IN IF ~machMessage.ok THEN Fail ELSE
    Ok([ machMessage |-> machMessage.value ], machMessage.rest)

ZeroUdpPacket ==
    [ machMessage |-> << >> ]

(* Udp Packet at zero, then each field in turn at the values it is checked at *)
CheckedUdpPacket ==
    { ZeroUdpPacket }
        \cup { [ZeroUdpPacket EXCEPT !.machMessage = one] : one \in SampleMachMessageLists }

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

(* Every System Time Message decodes back to what was encoded, and leaves nothing over *)
RoundTripSystemTimeMessage ==
    \A message \in CheckedSystemTimeMessage :
        LET read == DecodeSystemTimeMessage(EncodeSystemTimeMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Simple Series Update Message decodes back to what was encoded, and leaves nothing over *)
RoundTripSimpleSeriesUpdateMessage ==
    \A message \in CheckedSimpleSeriesUpdateMessage :
        LET read == DecodeSimpleSeriesUpdateMessage(EncodeSimpleSeriesUpdateMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Leg Definition decodes back to what was encoded, and leaves nothing over *)
RoundTripLegDefinition ==
    \A message \in CheckedLegDefinition :
        LET read == DecodeLegDefinition(EncodeLegDefinition(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Complex Strategy Definition Message decodes back to what was encoded, and leaves nothing over *)
RoundTripComplexStrategyDefinitionMessage ==
    \A message \in CheckedComplexStrategyDefinitionMessage :
        LET read == DecodeComplexStrategyDefinitionMessage(EncodeComplexStrategyDefinitionMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every System State Message decodes back to what was encoded, and leaves nothing over *)
RoundTripSystemStateMessage ==
    \A message \in CheckedSystemStateMessage :
        LET read == DecodeSystemStateMessage(EncodeSystemStateMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Complex Top Of Market Best Bid Or Offer Compact Format Bid Message decodes back to what was encoded, and leaves nothing over *)
RoundTripComplexTopOfMarketBestBidOrOfferCompactFormatBidMessage ==
    \A message \in CheckedComplexTopOfMarketBestBidOrOfferCompactFormatBidMessage :
        LET read == DecodeComplexTopOfMarketBestBidOrOfferCompactFormatBidMessage(EncodeComplexTopOfMarketBestBidOrOfferCompactFormatBidMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Complex Top Of Market Best Bid Or Offer Compact Format Offer Message decodes back to what was encoded, and leaves nothing over *)
RoundTripComplexTopOfMarketBestBidOrOfferCompactFormatOfferMessage ==
    \A message \in CheckedComplexTopOfMarketBestBidOrOfferCompactFormatOfferMessage :
        LET read == DecodeComplexTopOfMarketBestBidOrOfferCompactFormatOfferMessage(EncodeComplexTopOfMarketBestBidOrOfferCompactFormatOfferMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Complex Top Of Market Best Bid Or Offer Wide Format Bid Message decodes back to what was encoded, and leaves nothing over *)
RoundTripComplexTopOfMarketBestBidOrOfferWideFormatBidMessage ==
    \A message \in CheckedComplexTopOfMarketBestBidOrOfferWideFormatBidMessage :
        LET read == DecodeComplexTopOfMarketBestBidOrOfferWideFormatBidMessage(EncodeComplexTopOfMarketBestBidOrOfferWideFormatBidMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Complex Top Of Market Best Bid Or Offer Wide Format Offer Message decodes back to what was encoded, and leaves nothing over *)
RoundTripComplexTopOfMarketBestBidOrOfferWideFormatOfferMessage ==
    \A message \in CheckedComplexTopOfMarketBestBidOrOfferWideFormatOfferMessage :
        LET read == DecodeComplexTopOfMarketBestBidOrOfferWideFormatOfferMessage(EncodeComplexTopOfMarketBestBidOrOfferWideFormatOfferMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Complex Double Sided Top Of Market Best Bid And Offer Compact Format Message decodes back to what was encoded, and leaves nothing over *)
RoundTripComplexDoubleSidedTopOfMarketBestBidAndOfferCompactFormatMessage ==
    \A message \in CheckedComplexDoubleSidedTopOfMarketBestBidAndOfferCompactFormatMessage :
        LET read == DecodeComplexDoubleSidedTopOfMarketBestBidAndOfferCompactFormatMessage(EncodeComplexDoubleSidedTopOfMarketBestBidAndOfferCompactFormatMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Complex Double Sided Top Of Market Best Bid And Offer Wide Format Message decodes back to what was encoded, and leaves nothing over *)
RoundTripComplexDoubleSidedTopOfMarketBestBidAndOfferWideFormatMessage ==
    \A message \in CheckedComplexDoubleSidedTopOfMarketBestBidAndOfferWideFormatMessage :
        LET read == DecodeComplexDoubleSidedTopOfMarketBestBidAndOfferWideFormatMessage(EncodeComplexDoubleSidedTopOfMarketBestBidAndOfferWideFormatMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Strategy Last Sale Message decodes back to what was encoded, and leaves nothing over *)
RoundTripStrategyLastSaleMessage ==
    \A message \in CheckedStrategyLastSaleMessage :
        LET read == DecodeStrategyLastSaleMessage(EncodeStrategyLastSaleMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Underlying Trading Status Notification Message decodes back to what was encoded, and leaves nothing over *)
RoundTripUnderlyingTradingStatusNotificationMessage ==
    \A message \in CheckedUnderlyingTradingStatusNotificationMessage :
        LET read == DecodeUnderlyingTradingStatusNotificationMessage(EncodeUnderlyingTradingStatusNotificationMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Application Message decodes back to what was encoded, and leaves nothing over *)
RoundTripApplicationMessage ==
    \A message \in CheckedApplicationMessage :
        LET read == DecodeApplicationMessage(EncodeApplicationMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Mach Message decodes back to what was encoded, and leaves nothing over *)
RoundTripMachMessage ==
    \A message \in CheckedMachMessage :
        LET read == DecodeMachMessage(EncodeMachMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Udp Packet decodes back to what was encoded, and leaves nothing over *)
RoundTripUdpPacket ==
    \A message \in CheckedUdpPacket :
        LET read == DecodeUdpPacket(EncodeUdpPacket(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* A Data is selected by the Message Type it is written under *)
SelectsData ==
    \A message \in CheckedData :
        LET sent == EncodeData(message)
            read == DecodeData(message.tag, sent)
        IN  read.ok /\ read.value.tag = message.tag

(* A Payload is selected by the Packet Type it is written under *)
SelectsPayload ==
    \A message \in CheckedPayload :
        LET sent == EncodePayload(message)
            read == DecodePayload(message.tag, sent)
        IN  read.ok /\ read.value.tag = message.tag

(* Packet Length is written from the bytes it frames *)
FramesMachMessage ==
    \A message \in CheckedMachMessage :
        LET bytes == EncodeMachMessage(message)
        IN  DecodeUIntLE(SubSeq(bytes, 9, 10)) = Len(bytes) - 0

(* A Mach Message that ends the session is the last of its Udp Packet: a run with one after it does not decode *)
EndsSessionLastMachMessage ==
    \A last \in { one \in OneMachMessage : EndsSessionMachMessage(one) } :
        \A after \in OneMachMessage :
            ~ReadMachMessageAll(EncodeMachMessageList(<<last, after>>)).ok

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

(* System Time Message laid out: what each field holds, and the bytes the model sends it as *)
LaidSystemTimeMessage ==
    << [ value |-> [ seconds |-> Placed(1, 4) ],
         sent  |-> Placed(1, 4) ] >>

(* System Time Message writes every byte where the model places it, and reads it from there *)
LayoutSystemTimeMessage ==
    \A at \in DOMAIN LaidSystemTimeMessage :
        LET laid == LaidSystemTimeMessage[at]
            read == DecodeSystemTimeMessage(laid.sent)
        IN  /\ EncodeSystemTimeMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Simple Series Update Message laid out: what each field holds, and the bytes the model sends it as *)
LaidSimpleSeriesUpdateMessage ==
    << [ value |-> [ nanoseconds                           |-> Placed(1, 4),
                     productId                             |-> Placed(5, 4),
                     underlyingSymbol                      |-> Placed(9, 11),
                     securitySymbol                        |-> Placed(20, 6),
                     expirationDate                        |-> Placed(26, 8),
                     strikePrice                           |-> Placed(34, 4),
                     callOrPut                             |-> Placed(38, 1),
                     openingTime                           |-> Placed(39, 8),
                     closingTime                           |-> Placed(47, 8),
                     restrictedOption                      |-> Placed(55, 1),
                     longTermOption                        |-> Placed(56, 1),
                     activeOnEmerald                       |-> Placed(57, 1),
                     emeraldBboPostingIncrementIndicator   |-> Placed(58, 1),
                     liquidityAcceptanceIncrementIndicator |-> Placed(59, 1),
                     openingUnderlyingMarketCode           |-> Placed(60, 1),
                     priorityQuoteWidth                    |-> Placed(61, 4),
                     reserved8                             |-> Placed(65, 8) ],
         sent  |-> Placed(1, 72) ] >>

(* Simple Series Update Message writes every byte where the model places it, and reads it from there *)
LayoutSimpleSeriesUpdateMessage ==
    \A at \in DOMAIN LaidSimpleSeriesUpdateMessage :
        LET laid == LaidSimpleSeriesUpdateMessage[at]
            read == DecodeSimpleSeriesUpdateMessage(laid.sent)
        IN  /\ EncodeSimpleSeriesUpdateMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Leg Definition laid out: what each field holds, and the bytes the model sends it as *)
LaidLegDefinition ==
    << [ value |-> [ legProductId |-> Placed(1, 4),
                     legRatioQty  |-> Placed(5, 2),
                     legSide      |-> Placed(7, 1),
                     reserved8    |-> Placed(8, 8) ],
         sent  |-> Placed(1, 15) ] >>

(* Leg Definition writes every byte where the model places it, and reads it from there *)
LayoutLegDefinition ==
    \A at \in DOMAIN LaidLegDefinition :
        LET laid == LaidLegDefinition[at]
            read == DecodeLegDefinition(laid.sent)
        IN  /\ EncodeLegDefinition(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Complex Strategy Definition Message laid out: what each field holds, and the bytes the model sends it as *)
LaidComplexStrategyDefinitionMessage ==
    << [ value |-> [ nanoseconds      |-> Placed(1, 4),
                     strategyId       |-> Placed(5, 4),
                     underlyingSymbol |-> Placed(9, 11),
                     activeOnEmerald  |-> Placed(20, 1),
                     reserved1        |-> Placed(21, 1),
                     updateReason     |-> Placed(22, 1),
                     reserved10       |-> Placed(23, 10),
                     legDefinition    |-> <<LaidLegDefinition[1].value, LaidLegDefinition[1].value>> ],
         sent  |-> Placed(1, 32) \o <<2>> \o LaidLegDefinition[1].sent \o LaidLegDefinition[1].sent ] >>

(* Complex Strategy Definition Message writes every byte where the model places it, and reads it from there *)
LayoutComplexStrategyDefinitionMessage ==
    \A at \in DOMAIN LaidComplexStrategyDefinitionMessage :
        LET laid == LaidComplexStrategyDefinitionMessage[at]
            read == DecodeComplexStrategyDefinitionMessage(laid.sent)
        IN  /\ EncodeComplexStrategyDefinitionMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* System State Message laid out: what each field holds, and the bytes the model sends it as *)
LaidSystemStateMessage ==
    << [ value |-> [ nanoseconds  |-> Placed(1, 4),
                     cToMVersion  |-> Placed(5, 8),
                     sessionId    |-> Placed(13, 4),
                     systemStatus |-> Placed(17, 1) ],
         sent  |-> Placed(1, 17) ] >>

(* System State Message writes every byte where the model places it, and reads it from there *)
LayoutSystemStateMessage ==
    \A at \in DOMAIN LaidSystemStateMessage :
        LET laid == LaidSystemStateMessage[at]
            read == DecodeSystemStateMessage(laid.sent)
        IN  /\ EncodeSystemStateMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Complex Top Of Market Best Bid Or Offer Compact Format Bid Message laid out: what each field holds, and the bytes the model sends it as *)
LaidComplexTopOfMarketBestBidOrOfferCompactFormatBidMessage ==
    << [ value |-> [ nanoseconds               |-> Placed(1, 4),
                     strategyId                |-> Placed(5, 4),
                     priceShort                |-> Placed(9, 2),
                     sizeShort                 |-> Placed(11, 2),
                     priorityCustomerSizeShort |-> Placed(13, 2),
                     condition                 |-> Placed(15, 1) ],
         sent  |-> Placed(1, 15) ] >>

(* Complex Top Of Market Best Bid Or Offer Compact Format Bid Message writes every byte where the model places it, and reads it from there *)
LayoutComplexTopOfMarketBestBidOrOfferCompactFormatBidMessage ==
    \A at \in DOMAIN LaidComplexTopOfMarketBestBidOrOfferCompactFormatBidMessage :
        LET laid == LaidComplexTopOfMarketBestBidOrOfferCompactFormatBidMessage[at]
            read == DecodeComplexTopOfMarketBestBidOrOfferCompactFormatBidMessage(laid.sent)
        IN  /\ EncodeComplexTopOfMarketBestBidOrOfferCompactFormatBidMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Complex Top Of Market Best Bid Or Offer Compact Format Offer Message laid out: what each field holds, and the bytes the model sends it as *)
LaidComplexTopOfMarketBestBidOrOfferCompactFormatOfferMessage ==
    << [ value |-> [ nanoseconds               |-> Placed(1, 4),
                     strategyId                |-> Placed(5, 4),
                     priceShort                |-> Placed(9, 2),
                     sizeShort                 |-> Placed(11, 2),
                     priorityCustomerSizeShort |-> Placed(13, 2),
                     condition                 |-> Placed(15, 1) ],
         sent  |-> Placed(1, 15) ] >>

(* Complex Top Of Market Best Bid Or Offer Compact Format Offer Message writes every byte where the model places it, and reads it from there *)
LayoutComplexTopOfMarketBestBidOrOfferCompactFormatOfferMessage ==
    \A at \in DOMAIN LaidComplexTopOfMarketBestBidOrOfferCompactFormatOfferMessage :
        LET laid == LaidComplexTopOfMarketBestBidOrOfferCompactFormatOfferMessage[at]
            read == DecodeComplexTopOfMarketBestBidOrOfferCompactFormatOfferMessage(laid.sent)
        IN  /\ EncodeComplexTopOfMarketBestBidOrOfferCompactFormatOfferMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Complex Top Of Market Best Bid Or Offer Wide Format Bid Message laid out: what each field holds, and the bytes the model sends it as *)
LaidComplexTopOfMarketBestBidOrOfferWideFormatBidMessage ==
    << [ value |-> [ nanoseconds              |-> Placed(1, 4),
                     strategyId               |-> Placed(5, 4),
                     priceLong                |-> Placed(9, 8),
                     sizeLong                 |-> Placed(17, 4),
                     priorityCustomerSizeLong |-> Placed(21, 4),
                     condition                |-> Placed(25, 1) ],
         sent  |-> Placed(1, 25) ] >>

(* Complex Top Of Market Best Bid Or Offer Wide Format Bid Message writes every byte where the model places it, and reads it from there *)
LayoutComplexTopOfMarketBestBidOrOfferWideFormatBidMessage ==
    \A at \in DOMAIN LaidComplexTopOfMarketBestBidOrOfferWideFormatBidMessage :
        LET laid == LaidComplexTopOfMarketBestBidOrOfferWideFormatBidMessage[at]
            read == DecodeComplexTopOfMarketBestBidOrOfferWideFormatBidMessage(laid.sent)
        IN  /\ EncodeComplexTopOfMarketBestBidOrOfferWideFormatBidMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Complex Top Of Market Best Bid Or Offer Wide Format Offer Message laid out: what each field holds, and the bytes the model sends it as *)
LaidComplexTopOfMarketBestBidOrOfferWideFormatOfferMessage ==
    << [ value |-> [ nanoseconds              |-> Placed(1, 4),
                     strategyId               |-> Placed(5, 4),
                     priceLong                |-> Placed(9, 8),
                     sizeLong                 |-> Placed(17, 4),
                     priorityCustomerSizeLong |-> Placed(21, 4),
                     condition                |-> Placed(25, 1) ],
         sent  |-> Placed(1, 25) ] >>

(* Complex Top Of Market Best Bid Or Offer Wide Format Offer Message writes every byte where the model places it, and reads it from there *)
LayoutComplexTopOfMarketBestBidOrOfferWideFormatOfferMessage ==
    \A at \in DOMAIN LaidComplexTopOfMarketBestBidOrOfferWideFormatOfferMessage :
        LET laid == LaidComplexTopOfMarketBestBidOrOfferWideFormatOfferMessage[at]
            read == DecodeComplexTopOfMarketBestBidOrOfferWideFormatOfferMessage(laid.sent)
        IN  /\ EncodeComplexTopOfMarketBestBidOrOfferWideFormatOfferMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Complex Double Sided Top Of Market Best Bid And Offer Compact Format Message laid out: what each field holds, and the bytes the model sends it as *)
LaidComplexDoubleSidedTopOfMarketBestBidAndOfferCompactFormatMessage ==
    << [ value |-> [ nanoseconds                    |-> Placed(1, 4),
                     strategyId                     |-> Placed(5, 4),
                     bidPriceShort                  |-> Placed(9, 2),
                     bidSizeShort                   |-> Placed(11, 2),
                     bidPriorityCustomerSizeShort   |-> Placed(13, 2),
                     bidCondition                   |-> Placed(15, 1),
                     offerPriceShort                |-> Placed(16, 2),
                     offerSizeShort                 |-> Placed(18, 2),
                     offerPriorityCustomerSizeShort |-> Placed(20, 2),
                     offerCondition                 |-> Placed(22, 1) ],
         sent  |-> Placed(1, 22) ] >>

(* Complex Double Sided Top Of Market Best Bid And Offer Compact Format Message writes every byte where the model places it, and reads it from there *)
LayoutComplexDoubleSidedTopOfMarketBestBidAndOfferCompactFormatMessage ==
    \A at \in DOMAIN LaidComplexDoubleSidedTopOfMarketBestBidAndOfferCompactFormatMessage :
        LET laid == LaidComplexDoubleSidedTopOfMarketBestBidAndOfferCompactFormatMessage[at]
            read == DecodeComplexDoubleSidedTopOfMarketBestBidAndOfferCompactFormatMessage(laid.sent)
        IN  /\ EncodeComplexDoubleSidedTopOfMarketBestBidAndOfferCompactFormatMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Complex Double Sided Top Of Market Best Bid And Offer Wide Format Message laid out: what each field holds, and the bytes the model sends it as *)
LaidComplexDoubleSidedTopOfMarketBestBidAndOfferWideFormatMessage ==
    << [ value |-> [ nanoseconds                   |-> Placed(1, 4),
                     strategyId                    |-> Placed(5, 4),
                     bidPriceLong                  |-> Placed(9, 8),
                     bidSizeLong                   |-> Placed(17, 4),
                     bidPriorityCustomerSizeLong   |-> Placed(21, 4),
                     bidCondition                  |-> Placed(25, 1),
                     offerPriceLong                |-> Placed(26, 8),
                     offerSizeLong                 |-> Placed(34, 4),
                     offerPriorityCustomerSizeLong |-> Placed(38, 4),
                     offerCondition                |-> Placed(42, 1) ],
         sent  |-> Placed(1, 42) ] >>

(* Complex Double Sided Top Of Market Best Bid And Offer Wide Format Message writes every byte where the model places it, and reads it from there *)
LayoutComplexDoubleSidedTopOfMarketBestBidAndOfferWideFormatMessage ==
    \A at \in DOMAIN LaidComplexDoubleSidedTopOfMarketBestBidAndOfferWideFormatMessage :
        LET laid == LaidComplexDoubleSidedTopOfMarketBestBidAndOfferWideFormatMessage[at]
            read == DecodeComplexDoubleSidedTopOfMarketBestBidAndOfferWideFormatMessage(laid.sent)
        IN  /\ EncodeComplexDoubleSidedTopOfMarketBestBidAndOfferWideFormatMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Strategy Last Sale Message laid out: what each field holds, and the bytes the model sends it as *)
LaidStrategyLastSaleMessage ==
    << [ value |-> [ nanoseconds    |-> Placed(1, 4),
                     strategyId     |-> Placed(5, 4),
                     tradeId        |-> Placed(9, 4),
                     netPrice       |-> Placed(13, 8),
                     sizeLong       |-> Placed(21, 4),
                     tradeCondition |-> Placed(25, 1),
                     reserved16     |-> Placed(26, 16) ],
         sent  |-> Placed(1, 41) ] >>

(* Strategy Last Sale Message writes every byte where the model places it, and reads it from there *)
LayoutStrategyLastSaleMessage ==
    \A at \in DOMAIN LaidStrategyLastSaleMessage :
        LET laid == LaidStrategyLastSaleMessage[at]
            read == DecodeStrategyLastSaleMessage(laid.sent)
        IN  /\ EncodeStrategyLastSaleMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Underlying Trading Status Notification Message laid out: what each field holds, and the bytes the model sends it as *)
LaidUnderlyingTradingStatusNotificationMessage ==
    << [ value |-> [ nanoseconds                      |-> Placed(1, 4),
                     underlyingSymbol                 |-> Placed(5, 11),
                     tradingStatus                    |-> Placed(16, 1),
                     eventReason                      |-> Placed(17, 1),
                     expectedEventTimeSecondsPart     |-> Placed(18, 4),
                     expectedEventTimeNanoSecondsPart |-> Placed(22, 4) ],
         sent  |-> Placed(1, 25) ] >>

(* Underlying Trading Status Notification Message writes every byte where the model places it, and reads it from there *)
LayoutUnderlyingTradingStatusNotificationMessage ==
    \A at \in DOMAIN LaidUnderlyingTradingStatusNotificationMessage :
        LET laid == LaidUnderlyingTradingStatusNotificationMessage[at]
            read == DecodeUnderlyingTradingStatusNotificationMessage(laid.sent)
        IN  /\ EncodeUnderlyingTradingStatusNotificationMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Application Message laid out: what each field holds, and the bytes the model sends it as *)
LaidApplicationMessage ==
    << [ value |-> [ data |-> [tag |-> SystemTimeMessageCode, body |-> LaidSystemTimeMessage[1].value] ],
         sent  |-> <<49>> \o LaidSystemTimeMessage[1].sent ],
       [ value |-> [ data |-> [tag |-> SimpleSeriesUpdateMessageCode, body |-> LaidSimpleSeriesUpdateMessage[1].value] ],
         sent  |-> <<80>> \o LaidSimpleSeriesUpdateMessage[1].sent ],
       [ value |-> [ data |-> [tag |-> ComplexStrategyDefinitionMessageCode, body |-> LaidComplexStrategyDefinitionMessage[1].value] ],
         sent  |-> <<67>> \o LaidComplexStrategyDefinitionMessage[1].sent ],
       [ value |-> [ data |-> [tag |-> SystemStateMessageCode, body |-> LaidSystemStateMessage[1].value] ],
         sent  |-> <<83>> \o LaidSystemStateMessage[1].sent ],
       [ value |-> [ data |-> [tag |-> ComplexTopOfMarketBestBidOrOfferCompactFormatBidMessageCode, body |-> LaidComplexTopOfMarketBestBidOrOfferCompactFormatBidMessage[1].value] ],
         sent  |-> <<98>> \o LaidComplexTopOfMarketBestBidOrOfferCompactFormatBidMessage[1].sent ],
       [ value |-> [ data |-> [tag |-> ComplexTopOfMarketBestBidOrOfferCompactFormatOfferMessageCode, body |-> LaidComplexTopOfMarketBestBidOrOfferCompactFormatOfferMessage[1].value] ],
         sent  |-> <<111>> \o LaidComplexTopOfMarketBestBidOrOfferCompactFormatOfferMessage[1].sent ],
       [ value |-> [ data |-> [tag |-> ComplexTopOfMarketBestBidOrOfferWideFormatBidMessageCode, body |-> LaidComplexTopOfMarketBestBidOrOfferWideFormatBidMessage[1].value] ],
         sent  |-> <<101>> \o LaidComplexTopOfMarketBestBidOrOfferWideFormatBidMessage[1].sent ],
       [ value |-> [ data |-> [tag |-> ComplexTopOfMarketBestBidOrOfferWideFormatOfferMessageCode, body |-> LaidComplexTopOfMarketBestBidOrOfferWideFormatOfferMessage[1].value] ],
         sent  |-> <<102>> \o LaidComplexTopOfMarketBestBidOrOfferWideFormatOfferMessage[1].sent ],
       [ value |-> [ data |-> [tag |-> ComplexDoubleSidedTopOfMarketBestBidAndOfferCompactFormatMessageCode, body |-> LaidComplexDoubleSidedTopOfMarketBestBidAndOfferCompactFormatMessage[1].value] ],
         sent  |-> <<109>> \o LaidComplexDoubleSidedTopOfMarketBestBidAndOfferCompactFormatMessage[1].sent ],
       [ value |-> [ data |-> [tag |-> ComplexDoubleSidedTopOfMarketBestBidAndOfferWideFormatMessageCode, body |-> LaidComplexDoubleSidedTopOfMarketBestBidAndOfferWideFormatMessage[1].value] ],
         sent  |-> <<119>> \o LaidComplexDoubleSidedTopOfMarketBestBidAndOfferWideFormatMessage[1].sent ],
       [ value |-> [ data |-> [tag |-> StrategyLastSaleMessageCode, body |-> LaidStrategyLastSaleMessage[1].value] ],
         sent  |-> <<116>> \o LaidStrategyLastSaleMessage[1].sent ],
       [ value |-> [ data |-> [tag |-> UnderlyingTradingStatusNotificationMessageCode, body |-> LaidUnderlyingTradingStatusNotificationMessage[1].value] ],
         sent  |-> <<72>> \o LaidUnderlyingTradingStatusNotificationMessage[1].sent ] >>

(* Application Message writes every byte where the model places it, and reads it from there *)
LayoutApplicationMessage ==
    \A at \in DOMAIN LaidApplicationMessage :
        LET laid == LaidApplicationMessage[at]
            read == DecodeApplicationMessage(laid.sent)
        IN  /\ EncodeApplicationMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Mach Message laid out: what each field holds, and the bytes the model sends it as *)
LaidMachMessage ==
    LET first ==
            [ sequenceNumber |-> Placed(1, 8),
              sessionNumber  |-> Placed(12, 1),
              payload        |-> [tag |-> HeartbeatCode, body |-> [empty |-> 0]] ]
    IN
    << [ value |-> first,
         sent  |-> Placed(1, 8) \o <<12, 0, 0>> \o Placed(12, 1) ],
       [ value |-> [first EXCEPT !.payload = [tag |-> StartOfSessionCode, body |-> [empty |-> 0]]],
         sent  |-> Placed(1, 8) \o <<12, 0, 1>> \o Placed(12, 1) ],
       [ value |-> [first EXCEPT !.payload = [tag |-> EndOfSessionCode, body |-> [empty |-> 0]]],
         sent  |-> Placed(1, 8) \o <<12, 0, 2>> \o Placed(12, 1) ],
       [ value |-> [first EXCEPT !.payload = [tag |-> ApplicationMessageCode, body |-> LaidApplicationMessage[1].value]],
         sent  |-> Placed(1, 8) \o <<17, 0, 3>> \o Placed(12, 1) \o LaidApplicationMessage[1].sent ] >>

(* Mach Message writes every byte where the model places it, and reads it from there *)
LayoutMachMessage ==
    \A at \in DOMAIN LaidMachMessage :
        LET laid == LaidMachMessage[at]
            read == DecodeMachMessage(laid.sent)
        IN  /\ EncodeMachMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Udp Packet laid out: what each field holds, and the bytes the model sends it as *)
LaidUdpPacket ==
    << [ value |-> [ machMessage |-> <<LaidMachMessage[1].value, LaidMachMessage[2].value>> ],
         sent  |-> LaidMachMessage[1].sent \o LaidMachMessage[2].sent ] >>

(* Udp Packet writes every byte where the model places it, and reads it from there *)
LayoutUdpPacket ==
    \A at \in DOMAIN LaidUdpPacket :
        LET laid == LaidUdpPacket[at]
            read == DecodeUdpPacket(laid.sent)
        IN  /\ EncodeUdpPacket(laid.value) = laid.sent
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

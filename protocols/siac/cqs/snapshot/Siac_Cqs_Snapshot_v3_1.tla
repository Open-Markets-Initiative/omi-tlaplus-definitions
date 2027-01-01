---------------------- MODULE Siac_Cqs_Snapshot_v3_1 -----------------------
(***************************************************************************)
(* The Securities Industry Automation Corporation  v3.1                    *)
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
(* Note: Block Pad Byte pads to a 2 byte boundary: it is read as the bytes *)
(* left to the end of the frame, and the frame's length is trusted to keep *)
(* that boundary.                                                          *)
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
(* Sip Block Timestamp: 8 bytes                                            *)
(***************************************************************************)

SipBlockTimestamp ==
    [ seconds     : Sample(4),
      nanoseconds : Sample(4) ]

EncodeSipBlockTimestamp(message) ==
    message.seconds
        \o message.nanoseconds

DecodeSipBlockTimestamp(bytes) ==
    LET seconds == ReadBytes(bytes, 4) IN IF ~seconds.ok THEN Fail ELSE
    LET nanoseconds == ReadBytes(seconds.rest, 4) IN IF ~nanoseconds.ok THEN Fail ELSE
    Ok([ seconds     |-> seconds.value,
         nanoseconds |-> nanoseconds.value ], nanoseconds.rest)

ZeroSipBlockTimestamp ==
    [ seconds     |-> [i \in 1 .. 4 |-> 0],
      nanoseconds |-> [i \in 1 .. 4 |-> 0] ]

(* Sip Block Timestamp at zero, then each field in turn at the values it is checked at *)
CheckedSipBlockTimestamp ==
    { ZeroSipBlockTimestamp }
        \cup { [ZeroSipBlockTimestamp EXCEPT !.seconds = one] : one \in Sample(4) }
        \cup { [ZeroSipBlockTimestamp EXCEPT !.nanoseconds = one] : one \in Sample(4) }

(***************************************************************************)
(* Line Integrity Message: 1 bytes                                         *)
(***************************************************************************)

LineIntegrityMessage ==
    [ participantId : Sample(1) ]

EncodeLineIntegrityMessage(message) ==
    message.participantId

DecodeLineIntegrityMessage(bytes) ==
    LET participantId == ReadBytes(bytes, 1) IN IF ~participantId.ok THEN Fail ELSE
    Ok([ participantId |-> participantId.value ], participantId.rest)

ZeroLineIntegrityMessage ==
    [ participantId |-> [i \in 1 .. 1 |-> 0] ]

(* Line Integrity Message at zero, then each field in turn at the values it is checked at *)
CheckedLineIntegrityMessage ==
    { ZeroLineIntegrityMessage }
        \cup { [ZeroLineIntegrityMessage EXCEPT !.participantId = one] : one \in Sample(1) }

(***************************************************************************)
(* Symbol Reference Data Message: 184 bytes                                *)
(***************************************************************************)

SymbolReferenceDataMessage ==
    [ participantId                            : Sample(1),
      securitySymbol                           : Sample(11),
      priorSecuritySymbol                      : Sample(11),
      primaryListingMarketParticipantId        : Sample(1),
      primaryListingMarketPreviousClosingPrice : Sample(8),
      consolidatedClosingPrice                 : Sample(8),
      roundLotSize                             : Sample(2),
      minimumPriceIncrementIndicator           : Sample(1),
      luldTier                                 : Sample(1),
      luldLeverageRatio                        : Sample(4),
      test                                     : Sample(1),
      ipo                                      : Sample(1),
      financialStatusIndicator                 : Sample(1),
      shortSaleRestrictionIndicator            : Sample(1),
      haltReason                               : Sample(1),
      instrumentType                           : Sample(1),
      reserved                                 : Sample(1),
      secondReserved                           : Sample(1),
      reserved128                              : Sample(128) ]

EncodeSymbolReferenceDataMessage(message) ==
    message.participantId
        \o message.securitySymbol
        \o message.priorSecuritySymbol
        \o message.primaryListingMarketParticipantId
        \o message.primaryListingMarketPreviousClosingPrice
        \o message.consolidatedClosingPrice
        \o message.roundLotSize
        \o message.minimumPriceIncrementIndicator
        \o message.luldTier
        \o message.luldLeverageRatio
        \o message.test
        \o message.ipo
        \o message.financialStatusIndicator
        \o message.shortSaleRestrictionIndicator
        \o message.haltReason
        \o message.instrumentType
        \o message.reserved
        \o message.secondReserved
        \o message.reserved128

DecodeSymbolReferenceDataMessage(bytes) ==
    LET participantId == ReadBytes(bytes, 1) IN IF ~participantId.ok THEN Fail ELSE
    LET securitySymbol == ReadBytes(participantId.rest, 11) IN IF ~securitySymbol.ok THEN Fail ELSE
    LET priorSecuritySymbol == ReadBytes(securitySymbol.rest, 11) IN IF ~priorSecuritySymbol.ok THEN Fail ELSE
    LET primaryListingMarketParticipantId == ReadBytes(priorSecuritySymbol.rest, 1) IN IF ~primaryListingMarketParticipantId.ok THEN Fail ELSE
    LET primaryListingMarketPreviousClosingPrice == ReadBytes(primaryListingMarketParticipantId.rest, 8) IN IF ~primaryListingMarketPreviousClosingPrice.ok THEN Fail ELSE
    LET consolidatedClosingPrice == ReadBytes(primaryListingMarketPreviousClosingPrice.rest, 8) IN IF ~consolidatedClosingPrice.ok THEN Fail ELSE
    LET roundLotSize == ReadBytes(consolidatedClosingPrice.rest, 2) IN IF ~roundLotSize.ok THEN Fail ELSE
    LET minimumPriceIncrementIndicator == ReadBytes(roundLotSize.rest, 1) IN IF ~minimumPriceIncrementIndicator.ok THEN Fail ELSE
    LET luldTier == ReadBytes(minimumPriceIncrementIndicator.rest, 1) IN IF ~luldTier.ok THEN Fail ELSE
    LET luldLeverageRatio == ReadBytes(luldTier.rest, 4) IN IF ~luldLeverageRatio.ok THEN Fail ELSE
    LET test == ReadBytes(luldLeverageRatio.rest, 1) IN IF ~test.ok THEN Fail ELSE
    LET ipo == ReadBytes(test.rest, 1) IN IF ~ipo.ok THEN Fail ELSE
    LET financialStatusIndicator == ReadBytes(ipo.rest, 1) IN IF ~financialStatusIndicator.ok THEN Fail ELSE
    LET shortSaleRestrictionIndicator == ReadBytes(financialStatusIndicator.rest, 1) IN IF ~shortSaleRestrictionIndicator.ok THEN Fail ELSE
    LET haltReason == ReadBytes(shortSaleRestrictionIndicator.rest, 1) IN IF ~haltReason.ok THEN Fail ELSE
    LET instrumentType == ReadBytes(haltReason.rest, 1) IN IF ~instrumentType.ok THEN Fail ELSE
    LET reserved == ReadBytes(instrumentType.rest, 1) IN IF ~reserved.ok THEN Fail ELSE
    LET secondReserved == ReadBytes(reserved.rest, 1) IN IF ~secondReserved.ok THEN Fail ELSE
    LET reserved128 == ReadBytes(secondReserved.rest, 128) IN IF ~reserved128.ok THEN Fail ELSE
    Ok([ participantId                            |-> participantId.value,
         securitySymbol                           |-> securitySymbol.value,
         priorSecuritySymbol                      |-> priorSecuritySymbol.value,
         primaryListingMarketParticipantId        |-> primaryListingMarketParticipantId.value,
         primaryListingMarketPreviousClosingPrice |-> primaryListingMarketPreviousClosingPrice.value,
         consolidatedClosingPrice                 |-> consolidatedClosingPrice.value,
         roundLotSize                             |-> roundLotSize.value,
         minimumPriceIncrementIndicator           |-> minimumPriceIncrementIndicator.value,
         luldTier                                 |-> luldTier.value,
         luldLeverageRatio                        |-> luldLeverageRatio.value,
         test                                     |-> test.value,
         ipo                                      |-> ipo.value,
         financialStatusIndicator                 |-> financialStatusIndicator.value,
         shortSaleRestrictionIndicator            |-> shortSaleRestrictionIndicator.value,
         haltReason                               |-> haltReason.value,
         instrumentType                           |-> instrumentType.value,
         reserved                                 |-> reserved.value,
         secondReserved                           |-> secondReserved.value,
         reserved128                              |-> reserved128.value ], reserved128.rest)

ZeroSymbolReferenceDataMessage ==
    [ participantId                            |-> [i \in 1 .. 1 |-> 0],
      securitySymbol                           |-> [i \in 1 .. 11 |-> 0],
      priorSecuritySymbol                      |-> [i \in 1 .. 11 |-> 0],
      primaryListingMarketParticipantId        |-> [i \in 1 .. 1 |-> 0],
      primaryListingMarketPreviousClosingPrice |-> [i \in 1 .. 8 |-> 0],
      consolidatedClosingPrice                 |-> [i \in 1 .. 8 |-> 0],
      roundLotSize                             |-> [i \in 1 .. 2 |-> 0],
      minimumPriceIncrementIndicator           |-> [i \in 1 .. 1 |-> 0],
      luldTier                                 |-> [i \in 1 .. 1 |-> 0],
      luldLeverageRatio                        |-> [i \in 1 .. 4 |-> 0],
      test                                     |-> [i \in 1 .. 1 |-> 0],
      ipo                                      |-> [i \in 1 .. 1 |-> 0],
      financialStatusIndicator                 |-> [i \in 1 .. 1 |-> 0],
      shortSaleRestrictionIndicator            |-> [i \in 1 .. 1 |-> 0],
      haltReason                               |-> [i \in 1 .. 1 |-> 0],
      instrumentType                           |-> [i \in 1 .. 1 |-> 0],
      reserved                                 |-> [i \in 1 .. 1 |-> 0],
      secondReserved                           |-> [i \in 1 .. 1 |-> 0],
      reserved128                              |-> [i \in 1 .. 128 |-> 0] ]

(* Symbol Reference Data Message at zero, then each field in turn at the values it is checked at *)
CheckedSymbolReferenceDataMessage ==
    { ZeroSymbolReferenceDataMessage }
        \cup { [ZeroSymbolReferenceDataMessage EXCEPT !.participantId = one] : one \in Sample(1) }
        \cup { [ZeroSymbolReferenceDataMessage EXCEPT !.securitySymbol = one] : one \in Sample(11) }
        \cup { [ZeroSymbolReferenceDataMessage EXCEPT !.priorSecuritySymbol = one] : one \in Sample(11) }
        \cup { [ZeroSymbolReferenceDataMessage EXCEPT !.primaryListingMarketParticipantId = one] : one \in Sample(1) }
        \cup { [ZeroSymbolReferenceDataMessage EXCEPT !.primaryListingMarketPreviousClosingPrice = one] : one \in Sample(8) }
        \cup { [ZeroSymbolReferenceDataMessage EXCEPT !.consolidatedClosingPrice = one] : one \in Sample(8) }
        \cup { [ZeroSymbolReferenceDataMessage EXCEPT !.roundLotSize = one] : one \in Sample(2) }
        \cup { [ZeroSymbolReferenceDataMessage EXCEPT !.minimumPriceIncrementIndicator = one] : one \in Sample(1) }
        \cup { [ZeroSymbolReferenceDataMessage EXCEPT !.luldTier = one] : one \in Sample(1) }
        \cup { [ZeroSymbolReferenceDataMessage EXCEPT !.luldLeverageRatio = one] : one \in Sample(4) }
        \cup { [ZeroSymbolReferenceDataMessage EXCEPT !.test = one] : one \in Sample(1) }
        \cup { [ZeroSymbolReferenceDataMessage EXCEPT !.ipo = one] : one \in Sample(1) }
        \cup { [ZeroSymbolReferenceDataMessage EXCEPT !.financialStatusIndicator = one] : one \in Sample(1) }
        \cup { [ZeroSymbolReferenceDataMessage EXCEPT !.shortSaleRestrictionIndicator = one] : one \in Sample(1) }
        \cup { [ZeroSymbolReferenceDataMessage EXCEPT !.haltReason = one] : one \in Sample(1) }
        \cup { [ZeroSymbolReferenceDataMessage EXCEPT !.instrumentType = one] : one \in Sample(1) }
        \cup { [ZeroSymbolReferenceDataMessage EXCEPT !.reserved = one] : one \in Sample(1) }
        \cup { [ZeroSymbolReferenceDataMessage EXCEPT !.secondReserved = one] : one \in Sample(1) }
        \cup { [ZeroSymbolReferenceDataMessage EXCEPT !.reserved128 = one] : one \in Sample(128) }

(***************************************************************************)
(* Market Wide Circuit Breaker Decline Level Status Snapshot Message: 26   *)
(* bytes                                                                   *)
(***************************************************************************)

MarketWideCircuitBreakerDeclineLevelStatusSnapshotMessage ==
    [ participantId : Sample(1),
      mwcbLevel1    : Sample(8),
      mwcbLevel2    : Sample(8),
      mwcbLevel3    : Sample(8),
      reserved      : Sample(1) ]

EncodeMarketWideCircuitBreakerDeclineLevelStatusSnapshotMessage(message) ==
    message.participantId
        \o message.mwcbLevel1
        \o message.mwcbLevel2
        \o message.mwcbLevel3
        \o message.reserved

DecodeMarketWideCircuitBreakerDeclineLevelStatusSnapshotMessage(bytes) ==
    LET participantId == ReadBytes(bytes, 1) IN IF ~participantId.ok THEN Fail ELSE
    LET mwcbLevel1 == ReadBytes(participantId.rest, 8) IN IF ~mwcbLevel1.ok THEN Fail ELSE
    LET mwcbLevel2 == ReadBytes(mwcbLevel1.rest, 8) IN IF ~mwcbLevel2.ok THEN Fail ELSE
    LET mwcbLevel3 == ReadBytes(mwcbLevel2.rest, 8) IN IF ~mwcbLevel3.ok THEN Fail ELSE
    LET reserved == ReadBytes(mwcbLevel3.rest, 1) IN IF ~reserved.ok THEN Fail ELSE
    Ok([ participantId |-> participantId.value,
         mwcbLevel1    |-> mwcbLevel1.value,
         mwcbLevel2    |-> mwcbLevel2.value,
         mwcbLevel3    |-> mwcbLevel3.value,
         reserved      |-> reserved.value ], reserved.rest)

ZeroMarketWideCircuitBreakerDeclineLevelStatusSnapshotMessage ==
    [ participantId |-> [i \in 1 .. 1 |-> 0],
      mwcbLevel1    |-> [i \in 1 .. 8 |-> 0],
      mwcbLevel2    |-> [i \in 1 .. 8 |-> 0],
      mwcbLevel3    |-> [i \in 1 .. 8 |-> 0],
      reserved      |-> [i \in 1 .. 1 |-> 0] ]

(* Market Wide Circuit Breaker Decline Level Status Snapshot Message at zero, then each field in turn at the values it is checked at *)
CheckedMarketWideCircuitBreakerDeclineLevelStatusSnapshotMessage ==
    { ZeroMarketWideCircuitBreakerDeclineLevelStatusSnapshotMessage }
        \cup { [ZeroMarketWideCircuitBreakerDeclineLevelStatusSnapshotMessage EXCEPT !.participantId = one] : one \in Sample(1) }
        \cup { [ZeroMarketWideCircuitBreakerDeclineLevelStatusSnapshotMessage EXCEPT !.mwcbLevel1 = one] : one \in Sample(8) }
        \cup { [ZeroMarketWideCircuitBreakerDeclineLevelStatusSnapshotMessage EXCEPT !.mwcbLevel2 = one] : one \in Sample(8) }
        \cup { [ZeroMarketWideCircuitBreakerDeclineLevelStatusSnapshotMessage EXCEPT !.mwcbLevel3 = one] : one \in Sample(8) }
        \cup { [ZeroMarketWideCircuitBreakerDeclineLevelStatusSnapshotMessage EXCEPT !.reserved = one] : one \in Sample(1) }

(***************************************************************************)
(* Consolidated Snapshot Message C: 98 bytes                               *)
(***************************************************************************)

ConsolidatedSnapshotMessageC ==
    [ participantId                     : Sample(1),
      securitySymbol                    : Sample(11),
      instrumentType                    : Sample(1),
      lowerLimitPriceBand               : Sample(8),
      upperLimitPriceBand               : Sample(8),
      auctionCollarReferencePrice       : Sample(8),
      auctionCollarUpperThresholdPrice  : Sample(8),
      auctionCollarLowerThresholdPrice  : Sample(8),
      numberOfExtensions                : Sample(1),
      nationalBestBidParticipantId      : Sample(1),
      nationalBestBidQuoteCondition     : Sample(1),
      nationalBestBidPrice              : Sample(8),
      nationalBestBidSize               : Sample(4),
      finraBestBidMarketMakerId         : Sample(4),
      nationalBestOfferParticipantId    : Sample(1),
      nationalBestOfferQuoteCondition   : Sample(1),
      nationalBestOfferPrice            : Sample(8),
      nationalBestOfferSize             : Sample(4),
      finraBestOfferMarketMakerId       : Sample(4),
      nationalBboLuldIndicator          : Sample(1),
      primaryListingMarketParticipantId : Sample(1),
      financialStatusIndicator          : Sample(1),
      shortSaleRestrictionIndicator     : Sample(1),
      haltReason                        : Sample(1),
      reserved3                         : Sample(3) ]

EncodeConsolidatedSnapshotMessageC(message) ==
    message.participantId
        \o message.securitySymbol
        \o message.instrumentType
        \o message.lowerLimitPriceBand
        \o message.upperLimitPriceBand
        \o message.auctionCollarReferencePrice
        \o message.auctionCollarUpperThresholdPrice
        \o message.auctionCollarLowerThresholdPrice
        \o message.numberOfExtensions
        \o message.nationalBestBidParticipantId
        \o message.nationalBestBidQuoteCondition
        \o message.nationalBestBidPrice
        \o message.nationalBestBidSize
        \o message.finraBestBidMarketMakerId
        \o message.nationalBestOfferParticipantId
        \o message.nationalBestOfferQuoteCondition
        \o message.nationalBestOfferPrice
        \o message.nationalBestOfferSize
        \o message.finraBestOfferMarketMakerId
        \o message.nationalBboLuldIndicator
        \o message.primaryListingMarketParticipantId
        \o message.financialStatusIndicator
        \o message.shortSaleRestrictionIndicator
        \o message.haltReason
        \o message.reserved3

DecodeConsolidatedSnapshotMessageC(bytes) ==
    LET participantId == ReadBytes(bytes, 1) IN IF ~participantId.ok THEN Fail ELSE
    LET securitySymbol == ReadBytes(participantId.rest, 11) IN IF ~securitySymbol.ok THEN Fail ELSE
    LET instrumentType == ReadBytes(securitySymbol.rest, 1) IN IF ~instrumentType.ok THEN Fail ELSE
    LET lowerLimitPriceBand == ReadBytes(instrumentType.rest, 8) IN IF ~lowerLimitPriceBand.ok THEN Fail ELSE
    LET upperLimitPriceBand == ReadBytes(lowerLimitPriceBand.rest, 8) IN IF ~upperLimitPriceBand.ok THEN Fail ELSE
    LET auctionCollarReferencePrice == ReadBytes(upperLimitPriceBand.rest, 8) IN IF ~auctionCollarReferencePrice.ok THEN Fail ELSE
    LET auctionCollarUpperThresholdPrice == ReadBytes(auctionCollarReferencePrice.rest, 8) IN IF ~auctionCollarUpperThresholdPrice.ok THEN Fail ELSE
    LET auctionCollarLowerThresholdPrice == ReadBytes(auctionCollarUpperThresholdPrice.rest, 8) IN IF ~auctionCollarLowerThresholdPrice.ok THEN Fail ELSE
    LET numberOfExtensions == ReadBytes(auctionCollarLowerThresholdPrice.rest, 1) IN IF ~numberOfExtensions.ok THEN Fail ELSE
    LET nationalBestBidParticipantId == ReadBytes(numberOfExtensions.rest, 1) IN IF ~nationalBestBidParticipantId.ok THEN Fail ELSE
    LET nationalBestBidQuoteCondition == ReadBytes(nationalBestBidParticipantId.rest, 1) IN IF ~nationalBestBidQuoteCondition.ok THEN Fail ELSE
    LET nationalBestBidPrice == ReadBytes(nationalBestBidQuoteCondition.rest, 8) IN IF ~nationalBestBidPrice.ok THEN Fail ELSE
    LET nationalBestBidSize == ReadBytes(nationalBestBidPrice.rest, 4) IN IF ~nationalBestBidSize.ok THEN Fail ELSE
    LET finraBestBidMarketMakerId == ReadBytes(nationalBestBidSize.rest, 4) IN IF ~finraBestBidMarketMakerId.ok THEN Fail ELSE
    LET nationalBestOfferParticipantId == ReadBytes(finraBestBidMarketMakerId.rest, 1) IN IF ~nationalBestOfferParticipantId.ok THEN Fail ELSE
    LET nationalBestOfferQuoteCondition == ReadBytes(nationalBestOfferParticipantId.rest, 1) IN IF ~nationalBestOfferQuoteCondition.ok THEN Fail ELSE
    LET nationalBestOfferPrice == ReadBytes(nationalBestOfferQuoteCondition.rest, 8) IN IF ~nationalBestOfferPrice.ok THEN Fail ELSE
    LET nationalBestOfferSize == ReadBytes(nationalBestOfferPrice.rest, 4) IN IF ~nationalBestOfferSize.ok THEN Fail ELSE
    LET finraBestOfferMarketMakerId == ReadBytes(nationalBestOfferSize.rest, 4) IN IF ~finraBestOfferMarketMakerId.ok THEN Fail ELSE
    LET nationalBboLuldIndicator == ReadBytes(finraBestOfferMarketMakerId.rest, 1) IN IF ~nationalBboLuldIndicator.ok THEN Fail ELSE
    LET primaryListingMarketParticipantId == ReadBytes(nationalBboLuldIndicator.rest, 1) IN IF ~primaryListingMarketParticipantId.ok THEN Fail ELSE
    LET financialStatusIndicator == ReadBytes(primaryListingMarketParticipantId.rest, 1) IN IF ~financialStatusIndicator.ok THEN Fail ELSE
    LET shortSaleRestrictionIndicator == ReadBytes(financialStatusIndicator.rest, 1) IN IF ~shortSaleRestrictionIndicator.ok THEN Fail ELSE
    LET haltReason == ReadBytes(shortSaleRestrictionIndicator.rest, 1) IN IF ~haltReason.ok THEN Fail ELSE
    LET reserved3 == ReadBytes(haltReason.rest, 3) IN IF ~reserved3.ok THEN Fail ELSE
    Ok([ participantId                     |-> participantId.value,
         securitySymbol                    |-> securitySymbol.value,
         instrumentType                    |-> instrumentType.value,
         lowerLimitPriceBand               |-> lowerLimitPriceBand.value,
         upperLimitPriceBand               |-> upperLimitPriceBand.value,
         auctionCollarReferencePrice       |-> auctionCollarReferencePrice.value,
         auctionCollarUpperThresholdPrice  |-> auctionCollarUpperThresholdPrice.value,
         auctionCollarLowerThresholdPrice  |-> auctionCollarLowerThresholdPrice.value,
         numberOfExtensions                |-> numberOfExtensions.value,
         nationalBestBidParticipantId      |-> nationalBestBidParticipantId.value,
         nationalBestBidQuoteCondition     |-> nationalBestBidQuoteCondition.value,
         nationalBestBidPrice              |-> nationalBestBidPrice.value,
         nationalBestBidSize               |-> nationalBestBidSize.value,
         finraBestBidMarketMakerId         |-> finraBestBidMarketMakerId.value,
         nationalBestOfferParticipantId    |-> nationalBestOfferParticipantId.value,
         nationalBestOfferQuoteCondition   |-> nationalBestOfferQuoteCondition.value,
         nationalBestOfferPrice            |-> nationalBestOfferPrice.value,
         nationalBestOfferSize             |-> nationalBestOfferSize.value,
         finraBestOfferMarketMakerId       |-> finraBestOfferMarketMakerId.value,
         nationalBboLuldIndicator          |-> nationalBboLuldIndicator.value,
         primaryListingMarketParticipantId |-> primaryListingMarketParticipantId.value,
         financialStatusIndicator          |-> financialStatusIndicator.value,
         shortSaleRestrictionIndicator     |-> shortSaleRestrictionIndicator.value,
         haltReason                        |-> haltReason.value,
         reserved3                         |-> reserved3.value ], reserved3.rest)

ZeroConsolidatedSnapshotMessageC ==
    [ participantId                     |-> [i \in 1 .. 1 |-> 0],
      securitySymbol                    |-> [i \in 1 .. 11 |-> 0],
      instrumentType                    |-> [i \in 1 .. 1 |-> 0],
      lowerLimitPriceBand               |-> [i \in 1 .. 8 |-> 0],
      upperLimitPriceBand               |-> [i \in 1 .. 8 |-> 0],
      auctionCollarReferencePrice       |-> [i \in 1 .. 8 |-> 0],
      auctionCollarUpperThresholdPrice  |-> [i \in 1 .. 8 |-> 0],
      auctionCollarLowerThresholdPrice  |-> [i \in 1 .. 8 |-> 0],
      numberOfExtensions                |-> [i \in 1 .. 1 |-> 0],
      nationalBestBidParticipantId      |-> [i \in 1 .. 1 |-> 0],
      nationalBestBidQuoteCondition     |-> [i \in 1 .. 1 |-> 0],
      nationalBestBidPrice              |-> [i \in 1 .. 8 |-> 0],
      nationalBestBidSize               |-> [i \in 1 .. 4 |-> 0],
      finraBestBidMarketMakerId         |-> [i \in 1 .. 4 |-> 0],
      nationalBestOfferParticipantId    |-> [i \in 1 .. 1 |-> 0],
      nationalBestOfferQuoteCondition   |-> [i \in 1 .. 1 |-> 0],
      nationalBestOfferPrice            |-> [i \in 1 .. 8 |-> 0],
      nationalBestOfferSize             |-> [i \in 1 .. 4 |-> 0],
      finraBestOfferMarketMakerId       |-> [i \in 1 .. 4 |-> 0],
      nationalBboLuldIndicator          |-> [i \in 1 .. 1 |-> 0],
      primaryListingMarketParticipantId |-> [i \in 1 .. 1 |-> 0],
      financialStatusIndicator          |-> [i \in 1 .. 1 |-> 0],
      shortSaleRestrictionIndicator     |-> [i \in 1 .. 1 |-> 0],
      haltReason                        |-> [i \in 1 .. 1 |-> 0],
      reserved3                         |-> [i \in 1 .. 3 |-> 0] ]

(* Consolidated Snapshot Message C at zero, then each field in turn at the values it is checked at *)
CheckedConsolidatedSnapshotMessageC ==
    { ZeroConsolidatedSnapshotMessageC }
        \cup { [ZeroConsolidatedSnapshotMessageC EXCEPT !.participantId = one] : one \in Sample(1) }
        \cup { [ZeroConsolidatedSnapshotMessageC EXCEPT !.securitySymbol = one] : one \in Sample(11) }
        \cup { [ZeroConsolidatedSnapshotMessageC EXCEPT !.instrumentType = one] : one \in Sample(1) }
        \cup { [ZeroConsolidatedSnapshotMessageC EXCEPT !.lowerLimitPriceBand = one] : one \in Sample(8) }
        \cup { [ZeroConsolidatedSnapshotMessageC EXCEPT !.upperLimitPriceBand = one] : one \in Sample(8) }
        \cup { [ZeroConsolidatedSnapshotMessageC EXCEPT !.auctionCollarReferencePrice = one] : one \in Sample(8) }
        \cup { [ZeroConsolidatedSnapshotMessageC EXCEPT !.auctionCollarUpperThresholdPrice = one] : one \in Sample(8) }
        \cup { [ZeroConsolidatedSnapshotMessageC EXCEPT !.auctionCollarLowerThresholdPrice = one] : one \in Sample(8) }
        \cup { [ZeroConsolidatedSnapshotMessageC EXCEPT !.numberOfExtensions = one] : one \in Sample(1) }
        \cup { [ZeroConsolidatedSnapshotMessageC EXCEPT !.nationalBestBidParticipantId = one] : one \in Sample(1) }
        \cup { [ZeroConsolidatedSnapshotMessageC EXCEPT !.nationalBestBidQuoteCondition = one] : one \in Sample(1) }
        \cup { [ZeroConsolidatedSnapshotMessageC EXCEPT !.nationalBestBidPrice = one] : one \in Sample(8) }
        \cup { [ZeroConsolidatedSnapshotMessageC EXCEPT !.nationalBestBidSize = one] : one \in Sample(4) }
        \cup { [ZeroConsolidatedSnapshotMessageC EXCEPT !.finraBestBidMarketMakerId = one] : one \in Sample(4) }
        \cup { [ZeroConsolidatedSnapshotMessageC EXCEPT !.nationalBestOfferParticipantId = one] : one \in Sample(1) }
        \cup { [ZeroConsolidatedSnapshotMessageC EXCEPT !.nationalBestOfferQuoteCondition = one] : one \in Sample(1) }
        \cup { [ZeroConsolidatedSnapshotMessageC EXCEPT !.nationalBestOfferPrice = one] : one \in Sample(8) }
        \cup { [ZeroConsolidatedSnapshotMessageC EXCEPT !.nationalBestOfferSize = one] : one \in Sample(4) }
        \cup { [ZeroConsolidatedSnapshotMessageC EXCEPT !.finraBestOfferMarketMakerId = one] : one \in Sample(4) }
        \cup { [ZeroConsolidatedSnapshotMessageC EXCEPT !.nationalBboLuldIndicator = one] : one \in Sample(1) }
        \cup { [ZeroConsolidatedSnapshotMessageC EXCEPT !.primaryListingMarketParticipantId = one] : one \in Sample(1) }
        \cup { [ZeroConsolidatedSnapshotMessageC EXCEPT !.financialStatusIndicator = one] : one \in Sample(1) }
        \cup { [ZeroConsolidatedSnapshotMessageC EXCEPT !.shortSaleRestrictionIndicator = one] : one \in Sample(1) }
        \cup { [ZeroConsolidatedSnapshotMessageC EXCEPT !.haltReason = one] : one \in Sample(1) }
        \cup { [ZeroConsolidatedSnapshotMessageC EXCEPT !.reserved3 = one] : one \in Sample(3) }

(***************************************************************************)
(* Consolidated Snapshot Message A: 123 bytes                              *)
(***************************************************************************)

ConsolidatedSnapshotMessageA ==
    [ participantId                     : Sample(1),
      securitySymbol                    : Sample(11),
      instrumentType                    : Sample(1),
      lowerLimitPriceBand               : Sample(8),
      upperLimitPriceBand               : Sample(8),
      auctionCollarReferencePrice       : Sample(8),
      auctionCollarUpperThresholdPrice  : Sample(8),
      auctionCollarLowerThresholdPrice  : Sample(8),
      numberOfExtensions                : Sample(1),
      nationalBestBidParticipantId      : Sample(1),
      nationalBestBidQuoteCondition     : Sample(1),
      nationalBestBidPrice              : Sample(8),
      nationalBestBidSize               : Sample(4),
      finraBestBidMarketMakerId         : Sample(4),
      nationalBestOfferParticipantId    : Sample(1),
      nationalBestOfferQuoteCondition   : Sample(1),
      nationalBestOfferPrice            : Sample(8),
      nationalBestOfferSize             : Sample(4),
      finraBestOfferMarketMakerId       : Sample(4),
      nationalBboLuldIndicator          : Sample(1),
      primaryListingMarketParticipantId : Sample(1),
      financialStatusIndicator          : Sample(1),
      shortSaleRestrictionIndicator     : Sample(1),
      haltReason                        : Sample(1),
      oddLotBestBidParticipantId        : Sample(1),
      oddLotBestBidQuotePrice           : Sample(8),
      oddLotBestBidQuoteSize            : Sample(1),
      oddLotFinraBestBidMarketMakerId   : Sample(4),
      oddLotBestOfferParticipantId      : Sample(1),
      oddLotBestOfferQuotePrice         : Sample(8),
      oddLotBestOfferQuoteSize          : Sample(1),
      oddLotFinraBestOfferMarketMakerId : Sample(4) ]

EncodeConsolidatedSnapshotMessageA(message) ==
    message.participantId
        \o message.securitySymbol
        \o message.instrumentType
        \o message.lowerLimitPriceBand
        \o message.upperLimitPriceBand
        \o message.auctionCollarReferencePrice
        \o message.auctionCollarUpperThresholdPrice
        \o message.auctionCollarLowerThresholdPrice
        \o message.numberOfExtensions
        \o message.nationalBestBidParticipantId
        \o message.nationalBestBidQuoteCondition
        \o message.nationalBestBidPrice
        \o message.nationalBestBidSize
        \o message.finraBestBidMarketMakerId
        \o message.nationalBestOfferParticipantId
        \o message.nationalBestOfferQuoteCondition
        \o message.nationalBestOfferPrice
        \o message.nationalBestOfferSize
        \o message.finraBestOfferMarketMakerId
        \o message.nationalBboLuldIndicator
        \o message.primaryListingMarketParticipantId
        \o message.financialStatusIndicator
        \o message.shortSaleRestrictionIndicator
        \o message.haltReason
        \o message.oddLotBestBidParticipantId
        \o message.oddLotBestBidQuotePrice
        \o message.oddLotBestBidQuoteSize
        \o message.oddLotFinraBestBidMarketMakerId
        \o message.oddLotBestOfferParticipantId
        \o message.oddLotBestOfferQuotePrice
        \o message.oddLotBestOfferQuoteSize
        \o message.oddLotFinraBestOfferMarketMakerId

DecodeConsolidatedSnapshotMessageA(bytes) ==
    LET participantId == ReadBytes(bytes, 1) IN IF ~participantId.ok THEN Fail ELSE
    LET securitySymbol == ReadBytes(participantId.rest, 11) IN IF ~securitySymbol.ok THEN Fail ELSE
    LET instrumentType == ReadBytes(securitySymbol.rest, 1) IN IF ~instrumentType.ok THEN Fail ELSE
    LET lowerLimitPriceBand == ReadBytes(instrumentType.rest, 8) IN IF ~lowerLimitPriceBand.ok THEN Fail ELSE
    LET upperLimitPriceBand == ReadBytes(lowerLimitPriceBand.rest, 8) IN IF ~upperLimitPriceBand.ok THEN Fail ELSE
    LET auctionCollarReferencePrice == ReadBytes(upperLimitPriceBand.rest, 8) IN IF ~auctionCollarReferencePrice.ok THEN Fail ELSE
    LET auctionCollarUpperThresholdPrice == ReadBytes(auctionCollarReferencePrice.rest, 8) IN IF ~auctionCollarUpperThresholdPrice.ok THEN Fail ELSE
    LET auctionCollarLowerThresholdPrice == ReadBytes(auctionCollarUpperThresholdPrice.rest, 8) IN IF ~auctionCollarLowerThresholdPrice.ok THEN Fail ELSE
    LET numberOfExtensions == ReadBytes(auctionCollarLowerThresholdPrice.rest, 1) IN IF ~numberOfExtensions.ok THEN Fail ELSE
    LET nationalBestBidParticipantId == ReadBytes(numberOfExtensions.rest, 1) IN IF ~nationalBestBidParticipantId.ok THEN Fail ELSE
    LET nationalBestBidQuoteCondition == ReadBytes(nationalBestBidParticipantId.rest, 1) IN IF ~nationalBestBidQuoteCondition.ok THEN Fail ELSE
    LET nationalBestBidPrice == ReadBytes(nationalBestBidQuoteCondition.rest, 8) IN IF ~nationalBestBidPrice.ok THEN Fail ELSE
    LET nationalBestBidSize == ReadBytes(nationalBestBidPrice.rest, 4) IN IF ~nationalBestBidSize.ok THEN Fail ELSE
    LET finraBestBidMarketMakerId == ReadBytes(nationalBestBidSize.rest, 4) IN IF ~finraBestBidMarketMakerId.ok THEN Fail ELSE
    LET nationalBestOfferParticipantId == ReadBytes(finraBestBidMarketMakerId.rest, 1) IN IF ~nationalBestOfferParticipantId.ok THEN Fail ELSE
    LET nationalBestOfferQuoteCondition == ReadBytes(nationalBestOfferParticipantId.rest, 1) IN IF ~nationalBestOfferQuoteCondition.ok THEN Fail ELSE
    LET nationalBestOfferPrice == ReadBytes(nationalBestOfferQuoteCondition.rest, 8) IN IF ~nationalBestOfferPrice.ok THEN Fail ELSE
    LET nationalBestOfferSize == ReadBytes(nationalBestOfferPrice.rest, 4) IN IF ~nationalBestOfferSize.ok THEN Fail ELSE
    LET finraBestOfferMarketMakerId == ReadBytes(nationalBestOfferSize.rest, 4) IN IF ~finraBestOfferMarketMakerId.ok THEN Fail ELSE
    LET nationalBboLuldIndicator == ReadBytes(finraBestOfferMarketMakerId.rest, 1) IN IF ~nationalBboLuldIndicator.ok THEN Fail ELSE
    LET primaryListingMarketParticipantId == ReadBytes(nationalBboLuldIndicator.rest, 1) IN IF ~primaryListingMarketParticipantId.ok THEN Fail ELSE
    LET financialStatusIndicator == ReadBytes(primaryListingMarketParticipantId.rest, 1) IN IF ~financialStatusIndicator.ok THEN Fail ELSE
    LET shortSaleRestrictionIndicator == ReadBytes(financialStatusIndicator.rest, 1) IN IF ~shortSaleRestrictionIndicator.ok THEN Fail ELSE
    LET haltReason == ReadBytes(shortSaleRestrictionIndicator.rest, 1) IN IF ~haltReason.ok THEN Fail ELSE
    LET oddLotBestBidParticipantId == ReadBytes(haltReason.rest, 1) IN IF ~oddLotBestBidParticipantId.ok THEN Fail ELSE
    LET oddLotBestBidQuotePrice == ReadBytes(oddLotBestBidParticipantId.rest, 8) IN IF ~oddLotBestBidQuotePrice.ok THEN Fail ELSE
    LET oddLotBestBidQuoteSize == ReadBytes(oddLotBestBidQuotePrice.rest, 1) IN IF ~oddLotBestBidQuoteSize.ok THEN Fail ELSE
    LET oddLotFinraBestBidMarketMakerId == ReadBytes(oddLotBestBidQuoteSize.rest, 4) IN IF ~oddLotFinraBestBidMarketMakerId.ok THEN Fail ELSE
    LET oddLotBestOfferParticipantId == ReadBytes(oddLotFinraBestBidMarketMakerId.rest, 1) IN IF ~oddLotBestOfferParticipantId.ok THEN Fail ELSE
    LET oddLotBestOfferQuotePrice == ReadBytes(oddLotBestOfferParticipantId.rest, 8) IN IF ~oddLotBestOfferQuotePrice.ok THEN Fail ELSE
    LET oddLotBestOfferQuoteSize == ReadBytes(oddLotBestOfferQuotePrice.rest, 1) IN IF ~oddLotBestOfferQuoteSize.ok THEN Fail ELSE
    LET oddLotFinraBestOfferMarketMakerId == ReadBytes(oddLotBestOfferQuoteSize.rest, 4) IN IF ~oddLotFinraBestOfferMarketMakerId.ok THEN Fail ELSE
    Ok([ participantId                     |-> participantId.value,
         securitySymbol                    |-> securitySymbol.value,
         instrumentType                    |-> instrumentType.value,
         lowerLimitPriceBand               |-> lowerLimitPriceBand.value,
         upperLimitPriceBand               |-> upperLimitPriceBand.value,
         auctionCollarReferencePrice       |-> auctionCollarReferencePrice.value,
         auctionCollarUpperThresholdPrice  |-> auctionCollarUpperThresholdPrice.value,
         auctionCollarLowerThresholdPrice  |-> auctionCollarLowerThresholdPrice.value,
         numberOfExtensions                |-> numberOfExtensions.value,
         nationalBestBidParticipantId      |-> nationalBestBidParticipantId.value,
         nationalBestBidQuoteCondition     |-> nationalBestBidQuoteCondition.value,
         nationalBestBidPrice              |-> nationalBestBidPrice.value,
         nationalBestBidSize               |-> nationalBestBidSize.value,
         finraBestBidMarketMakerId         |-> finraBestBidMarketMakerId.value,
         nationalBestOfferParticipantId    |-> nationalBestOfferParticipantId.value,
         nationalBestOfferQuoteCondition   |-> nationalBestOfferQuoteCondition.value,
         nationalBestOfferPrice            |-> nationalBestOfferPrice.value,
         nationalBestOfferSize             |-> nationalBestOfferSize.value,
         finraBestOfferMarketMakerId       |-> finraBestOfferMarketMakerId.value,
         nationalBboLuldIndicator          |-> nationalBboLuldIndicator.value,
         primaryListingMarketParticipantId |-> primaryListingMarketParticipantId.value,
         financialStatusIndicator          |-> financialStatusIndicator.value,
         shortSaleRestrictionIndicator     |-> shortSaleRestrictionIndicator.value,
         haltReason                        |-> haltReason.value,
         oddLotBestBidParticipantId        |-> oddLotBestBidParticipantId.value,
         oddLotBestBidQuotePrice           |-> oddLotBestBidQuotePrice.value,
         oddLotBestBidQuoteSize            |-> oddLotBestBidQuoteSize.value,
         oddLotFinraBestBidMarketMakerId   |-> oddLotFinraBestBidMarketMakerId.value,
         oddLotBestOfferParticipantId      |-> oddLotBestOfferParticipantId.value,
         oddLotBestOfferQuotePrice         |-> oddLotBestOfferQuotePrice.value,
         oddLotBestOfferQuoteSize          |-> oddLotBestOfferQuoteSize.value,
         oddLotFinraBestOfferMarketMakerId |-> oddLotFinraBestOfferMarketMakerId.value ], oddLotFinraBestOfferMarketMakerId.rest)

ZeroConsolidatedSnapshotMessageA ==
    [ participantId                     |-> [i \in 1 .. 1 |-> 0],
      securitySymbol                    |-> [i \in 1 .. 11 |-> 0],
      instrumentType                    |-> [i \in 1 .. 1 |-> 0],
      lowerLimitPriceBand               |-> [i \in 1 .. 8 |-> 0],
      upperLimitPriceBand               |-> [i \in 1 .. 8 |-> 0],
      auctionCollarReferencePrice       |-> [i \in 1 .. 8 |-> 0],
      auctionCollarUpperThresholdPrice  |-> [i \in 1 .. 8 |-> 0],
      auctionCollarLowerThresholdPrice  |-> [i \in 1 .. 8 |-> 0],
      numberOfExtensions                |-> [i \in 1 .. 1 |-> 0],
      nationalBestBidParticipantId      |-> [i \in 1 .. 1 |-> 0],
      nationalBestBidQuoteCondition     |-> [i \in 1 .. 1 |-> 0],
      nationalBestBidPrice              |-> [i \in 1 .. 8 |-> 0],
      nationalBestBidSize               |-> [i \in 1 .. 4 |-> 0],
      finraBestBidMarketMakerId         |-> [i \in 1 .. 4 |-> 0],
      nationalBestOfferParticipantId    |-> [i \in 1 .. 1 |-> 0],
      nationalBestOfferQuoteCondition   |-> [i \in 1 .. 1 |-> 0],
      nationalBestOfferPrice            |-> [i \in 1 .. 8 |-> 0],
      nationalBestOfferSize             |-> [i \in 1 .. 4 |-> 0],
      finraBestOfferMarketMakerId       |-> [i \in 1 .. 4 |-> 0],
      nationalBboLuldIndicator          |-> [i \in 1 .. 1 |-> 0],
      primaryListingMarketParticipantId |-> [i \in 1 .. 1 |-> 0],
      financialStatusIndicator          |-> [i \in 1 .. 1 |-> 0],
      shortSaleRestrictionIndicator     |-> [i \in 1 .. 1 |-> 0],
      haltReason                        |-> [i \in 1 .. 1 |-> 0],
      oddLotBestBidParticipantId        |-> [i \in 1 .. 1 |-> 0],
      oddLotBestBidQuotePrice           |-> [i \in 1 .. 8 |-> 0],
      oddLotBestBidQuoteSize            |-> [i \in 1 .. 1 |-> 0],
      oddLotFinraBestBidMarketMakerId   |-> [i \in 1 .. 4 |-> 0],
      oddLotBestOfferParticipantId      |-> [i \in 1 .. 1 |-> 0],
      oddLotBestOfferQuotePrice         |-> [i \in 1 .. 8 |-> 0],
      oddLotBestOfferQuoteSize          |-> [i \in 1 .. 1 |-> 0],
      oddLotFinraBestOfferMarketMakerId |-> [i \in 1 .. 4 |-> 0] ]

(* Consolidated Snapshot Message A at zero, then each field in turn at the values it is checked at *)
CheckedConsolidatedSnapshotMessageA ==
    { ZeroConsolidatedSnapshotMessageA }
        \cup { [ZeroConsolidatedSnapshotMessageA EXCEPT !.participantId = one] : one \in Sample(1) }
        \cup { [ZeroConsolidatedSnapshotMessageA EXCEPT !.securitySymbol = one] : one \in Sample(11) }
        \cup { [ZeroConsolidatedSnapshotMessageA EXCEPT !.instrumentType = one] : one \in Sample(1) }
        \cup { [ZeroConsolidatedSnapshotMessageA EXCEPT !.lowerLimitPriceBand = one] : one \in Sample(8) }
        \cup { [ZeroConsolidatedSnapshotMessageA EXCEPT !.upperLimitPriceBand = one] : one \in Sample(8) }
        \cup { [ZeroConsolidatedSnapshotMessageA EXCEPT !.auctionCollarReferencePrice = one] : one \in Sample(8) }
        \cup { [ZeroConsolidatedSnapshotMessageA EXCEPT !.auctionCollarUpperThresholdPrice = one] : one \in Sample(8) }
        \cup { [ZeroConsolidatedSnapshotMessageA EXCEPT !.auctionCollarLowerThresholdPrice = one] : one \in Sample(8) }
        \cup { [ZeroConsolidatedSnapshotMessageA EXCEPT !.numberOfExtensions = one] : one \in Sample(1) }
        \cup { [ZeroConsolidatedSnapshotMessageA EXCEPT !.nationalBestBidParticipantId = one] : one \in Sample(1) }
        \cup { [ZeroConsolidatedSnapshotMessageA EXCEPT !.nationalBestBidQuoteCondition = one] : one \in Sample(1) }
        \cup { [ZeroConsolidatedSnapshotMessageA EXCEPT !.nationalBestBidPrice = one] : one \in Sample(8) }
        \cup { [ZeroConsolidatedSnapshotMessageA EXCEPT !.nationalBestBidSize = one] : one \in Sample(4) }
        \cup { [ZeroConsolidatedSnapshotMessageA EXCEPT !.finraBestBidMarketMakerId = one] : one \in Sample(4) }
        \cup { [ZeroConsolidatedSnapshotMessageA EXCEPT !.nationalBestOfferParticipantId = one] : one \in Sample(1) }
        \cup { [ZeroConsolidatedSnapshotMessageA EXCEPT !.nationalBestOfferQuoteCondition = one] : one \in Sample(1) }
        \cup { [ZeroConsolidatedSnapshotMessageA EXCEPT !.nationalBestOfferPrice = one] : one \in Sample(8) }
        \cup { [ZeroConsolidatedSnapshotMessageA EXCEPT !.nationalBestOfferSize = one] : one \in Sample(4) }
        \cup { [ZeroConsolidatedSnapshotMessageA EXCEPT !.finraBestOfferMarketMakerId = one] : one \in Sample(4) }
        \cup { [ZeroConsolidatedSnapshotMessageA EXCEPT !.nationalBboLuldIndicator = one] : one \in Sample(1) }
        \cup { [ZeroConsolidatedSnapshotMessageA EXCEPT !.primaryListingMarketParticipantId = one] : one \in Sample(1) }
        \cup { [ZeroConsolidatedSnapshotMessageA EXCEPT !.financialStatusIndicator = one] : one \in Sample(1) }
        \cup { [ZeroConsolidatedSnapshotMessageA EXCEPT !.shortSaleRestrictionIndicator = one] : one \in Sample(1) }
        \cup { [ZeroConsolidatedSnapshotMessageA EXCEPT !.haltReason = one] : one \in Sample(1) }
        \cup { [ZeroConsolidatedSnapshotMessageA EXCEPT !.oddLotBestBidParticipantId = one] : one \in Sample(1) }
        \cup { [ZeroConsolidatedSnapshotMessageA EXCEPT !.oddLotBestBidQuotePrice = one] : one \in Sample(8) }
        \cup { [ZeroConsolidatedSnapshotMessageA EXCEPT !.oddLotBestBidQuoteSize = one] : one \in Sample(1) }
        \cup { [ZeroConsolidatedSnapshotMessageA EXCEPT !.oddLotFinraBestBidMarketMakerId = one] : one \in Sample(4) }
        \cup { [ZeroConsolidatedSnapshotMessageA EXCEPT !.oddLotBestOfferParticipantId = one] : one \in Sample(1) }
        \cup { [ZeroConsolidatedSnapshotMessageA EXCEPT !.oddLotBestOfferQuotePrice = one] : one \in Sample(8) }
        \cup { [ZeroConsolidatedSnapshotMessageA EXCEPT !.oddLotBestOfferQuoteSize = one] : one \in Sample(1) }
        \cup { [ZeroConsolidatedSnapshotMessageA EXCEPT !.oddLotFinraBestOfferMarketMakerId = one] : one \in Sample(4) }

(***************************************************************************)
(* Participant Snapshot Message: 58 bytes                                  *)
(***************************************************************************)

ParticipantSnapshotMessage ==
    [ participantId                 : Sample(1),
      securitySymbol                : Sample(11),
      quoteCondition                : Sample(1),
      roundLotBidPrice              : Sample(8),
      roundLotBidSize               : Sample(4),
      roundLotOfferPrice            : Sample(8),
      roundLotOfferSize             : Sample(4),
      retailInterestIndicator       : Sample(1),
      settlementCondition           : Sample(1),
      marketCondition               : Sample(1),
      limitUpLimitDownLuldIndicator : Sample(1),
      highIndicationPrice           : Sample(8),
      lowIndicationPrice            : Sample(8),
      haltReason                    : Sample(1) ]

EncodeParticipantSnapshotMessage(message) ==
    message.participantId
        \o message.securitySymbol
        \o message.quoteCondition
        \o message.roundLotBidPrice
        \o message.roundLotBidSize
        \o message.roundLotOfferPrice
        \o message.roundLotOfferSize
        \o message.retailInterestIndicator
        \o message.settlementCondition
        \o message.marketCondition
        \o message.limitUpLimitDownLuldIndicator
        \o message.highIndicationPrice
        \o message.lowIndicationPrice
        \o message.haltReason

DecodeParticipantSnapshotMessage(bytes) ==
    LET participantId == ReadBytes(bytes, 1) IN IF ~participantId.ok THEN Fail ELSE
    LET securitySymbol == ReadBytes(participantId.rest, 11) IN IF ~securitySymbol.ok THEN Fail ELSE
    LET quoteCondition == ReadBytes(securitySymbol.rest, 1) IN IF ~quoteCondition.ok THEN Fail ELSE
    LET roundLotBidPrice == ReadBytes(quoteCondition.rest, 8) IN IF ~roundLotBidPrice.ok THEN Fail ELSE
    LET roundLotBidSize == ReadBytes(roundLotBidPrice.rest, 4) IN IF ~roundLotBidSize.ok THEN Fail ELSE
    LET roundLotOfferPrice == ReadBytes(roundLotBidSize.rest, 8) IN IF ~roundLotOfferPrice.ok THEN Fail ELSE
    LET roundLotOfferSize == ReadBytes(roundLotOfferPrice.rest, 4) IN IF ~roundLotOfferSize.ok THEN Fail ELSE
    LET retailInterestIndicator == ReadBytes(roundLotOfferSize.rest, 1) IN IF ~retailInterestIndicator.ok THEN Fail ELSE
    LET settlementCondition == ReadBytes(retailInterestIndicator.rest, 1) IN IF ~settlementCondition.ok THEN Fail ELSE
    LET marketCondition == ReadBytes(settlementCondition.rest, 1) IN IF ~marketCondition.ok THEN Fail ELSE
    LET limitUpLimitDownLuldIndicator == ReadBytes(marketCondition.rest, 1) IN IF ~limitUpLimitDownLuldIndicator.ok THEN Fail ELSE
    LET highIndicationPrice == ReadBytes(limitUpLimitDownLuldIndicator.rest, 8) IN IF ~highIndicationPrice.ok THEN Fail ELSE
    LET lowIndicationPrice == ReadBytes(highIndicationPrice.rest, 8) IN IF ~lowIndicationPrice.ok THEN Fail ELSE
    LET haltReason == ReadBytes(lowIndicationPrice.rest, 1) IN IF ~haltReason.ok THEN Fail ELSE
    Ok([ participantId                 |-> participantId.value,
         securitySymbol                |-> securitySymbol.value,
         quoteCondition                |-> quoteCondition.value,
         roundLotBidPrice              |-> roundLotBidPrice.value,
         roundLotBidSize               |-> roundLotBidSize.value,
         roundLotOfferPrice            |-> roundLotOfferPrice.value,
         roundLotOfferSize             |-> roundLotOfferSize.value,
         retailInterestIndicator       |-> retailInterestIndicator.value,
         settlementCondition           |-> settlementCondition.value,
         marketCondition               |-> marketCondition.value,
         limitUpLimitDownLuldIndicator |-> limitUpLimitDownLuldIndicator.value,
         highIndicationPrice           |-> highIndicationPrice.value,
         lowIndicationPrice            |-> lowIndicationPrice.value,
         haltReason                    |-> haltReason.value ], haltReason.rest)

ZeroParticipantSnapshotMessage ==
    [ participantId                 |-> [i \in 1 .. 1 |-> 0],
      securitySymbol                |-> [i \in 1 .. 11 |-> 0],
      quoteCondition                |-> [i \in 1 .. 1 |-> 0],
      roundLotBidPrice              |-> [i \in 1 .. 8 |-> 0],
      roundLotBidSize               |-> [i \in 1 .. 4 |-> 0],
      roundLotOfferPrice            |-> [i \in 1 .. 8 |-> 0],
      roundLotOfferSize             |-> [i \in 1 .. 4 |-> 0],
      retailInterestIndicator       |-> [i \in 1 .. 1 |-> 0],
      settlementCondition           |-> [i \in 1 .. 1 |-> 0],
      marketCondition               |-> [i \in 1 .. 1 |-> 0],
      limitUpLimitDownLuldIndicator |-> [i \in 1 .. 1 |-> 0],
      highIndicationPrice           |-> [i \in 1 .. 8 |-> 0],
      lowIndicationPrice            |-> [i \in 1 .. 8 |-> 0],
      haltReason                    |-> [i \in 1 .. 1 |-> 0] ]

(* Participant Snapshot Message at zero, then each field in turn at the values it is checked at *)
CheckedParticipantSnapshotMessage ==
    { ZeroParticipantSnapshotMessage }
        \cup { [ZeroParticipantSnapshotMessage EXCEPT !.participantId = one] : one \in Sample(1) }
        \cup { [ZeroParticipantSnapshotMessage EXCEPT !.securitySymbol = one] : one \in Sample(11) }
        \cup { [ZeroParticipantSnapshotMessage EXCEPT !.quoteCondition = one] : one \in Sample(1) }
        \cup { [ZeroParticipantSnapshotMessage EXCEPT !.roundLotBidPrice = one] : one \in Sample(8) }
        \cup { [ZeroParticipantSnapshotMessage EXCEPT !.roundLotBidSize = one] : one \in Sample(4) }
        \cup { [ZeroParticipantSnapshotMessage EXCEPT !.roundLotOfferPrice = one] : one \in Sample(8) }
        \cup { [ZeroParticipantSnapshotMessage EXCEPT !.roundLotOfferSize = one] : one \in Sample(4) }
        \cup { [ZeroParticipantSnapshotMessage EXCEPT !.retailInterestIndicator = one] : one \in Sample(1) }
        \cup { [ZeroParticipantSnapshotMessage EXCEPT !.settlementCondition = one] : one \in Sample(1) }
        \cup { [ZeroParticipantSnapshotMessage EXCEPT !.marketCondition = one] : one \in Sample(1) }
        \cup { [ZeroParticipantSnapshotMessage EXCEPT !.limitUpLimitDownLuldIndicator = one] : one \in Sample(1) }
        \cup { [ZeroParticipantSnapshotMessage EXCEPT !.highIndicationPrice = one] : one \in Sample(8) }
        \cup { [ZeroParticipantSnapshotMessage EXCEPT !.lowIndicationPrice = one] : one \in Sample(8) }
        \cup { [ZeroParticipantSnapshotMessage EXCEPT !.haltReason = one] : one \in Sample(1) }

(***************************************************************************)
(* Finra Snapshot Message: 64 bytes                                        *)
(***************************************************************************)

FinraSnapshotMessage ==
    [ participantId                : Sample(1),
      securitySymbol               : Sample(11),
      finraBestBidQuoteCondition   : Sample(1),
      finraBestBidPrice            : Sample(8),
      finraBestBidSize             : Sample(4),
      finraBestBidMarketMakerId    : Sample(4),
      finraBestOfferQuoteCondition : Sample(1),
      finraBestOfferPrice          : Sample(8),
      finraBestOfferSize           : Sample(4),
      finraBestOfferMarketMakerId  : Sample(4),
      finraBboLuldIndicator        : Sample(1),
      highIndicationPrice          : Sample(8),
      lowIndicationPrice           : Sample(8),
      haltReason                   : Sample(1) ]

EncodeFinraSnapshotMessage(message) ==
    message.participantId
        \o message.securitySymbol
        \o message.finraBestBidQuoteCondition
        \o message.finraBestBidPrice
        \o message.finraBestBidSize
        \o message.finraBestBidMarketMakerId
        \o message.finraBestOfferQuoteCondition
        \o message.finraBestOfferPrice
        \o message.finraBestOfferSize
        \o message.finraBestOfferMarketMakerId
        \o message.finraBboLuldIndicator
        \o message.highIndicationPrice
        \o message.lowIndicationPrice
        \o message.haltReason

DecodeFinraSnapshotMessage(bytes) ==
    LET participantId == ReadBytes(bytes, 1) IN IF ~participantId.ok THEN Fail ELSE
    LET securitySymbol == ReadBytes(participantId.rest, 11) IN IF ~securitySymbol.ok THEN Fail ELSE
    LET finraBestBidQuoteCondition == ReadBytes(securitySymbol.rest, 1) IN IF ~finraBestBidQuoteCondition.ok THEN Fail ELSE
    LET finraBestBidPrice == ReadBytes(finraBestBidQuoteCondition.rest, 8) IN IF ~finraBestBidPrice.ok THEN Fail ELSE
    LET finraBestBidSize == ReadBytes(finraBestBidPrice.rest, 4) IN IF ~finraBestBidSize.ok THEN Fail ELSE
    LET finraBestBidMarketMakerId == ReadBytes(finraBestBidSize.rest, 4) IN IF ~finraBestBidMarketMakerId.ok THEN Fail ELSE
    LET finraBestOfferQuoteCondition == ReadBytes(finraBestBidMarketMakerId.rest, 1) IN IF ~finraBestOfferQuoteCondition.ok THEN Fail ELSE
    LET finraBestOfferPrice == ReadBytes(finraBestOfferQuoteCondition.rest, 8) IN IF ~finraBestOfferPrice.ok THEN Fail ELSE
    LET finraBestOfferSize == ReadBytes(finraBestOfferPrice.rest, 4) IN IF ~finraBestOfferSize.ok THEN Fail ELSE
    LET finraBestOfferMarketMakerId == ReadBytes(finraBestOfferSize.rest, 4) IN IF ~finraBestOfferMarketMakerId.ok THEN Fail ELSE
    LET finraBboLuldIndicator == ReadBytes(finraBestOfferMarketMakerId.rest, 1) IN IF ~finraBboLuldIndicator.ok THEN Fail ELSE
    LET highIndicationPrice == ReadBytes(finraBboLuldIndicator.rest, 8) IN IF ~highIndicationPrice.ok THEN Fail ELSE
    LET lowIndicationPrice == ReadBytes(highIndicationPrice.rest, 8) IN IF ~lowIndicationPrice.ok THEN Fail ELSE
    LET haltReason == ReadBytes(lowIndicationPrice.rest, 1) IN IF ~haltReason.ok THEN Fail ELSE
    Ok([ participantId                |-> participantId.value,
         securitySymbol               |-> securitySymbol.value,
         finraBestBidQuoteCondition   |-> finraBestBidQuoteCondition.value,
         finraBestBidPrice            |-> finraBestBidPrice.value,
         finraBestBidSize             |-> finraBestBidSize.value,
         finraBestBidMarketMakerId    |-> finraBestBidMarketMakerId.value,
         finraBestOfferQuoteCondition |-> finraBestOfferQuoteCondition.value,
         finraBestOfferPrice          |-> finraBestOfferPrice.value,
         finraBestOfferSize           |-> finraBestOfferSize.value,
         finraBestOfferMarketMakerId  |-> finraBestOfferMarketMakerId.value,
         finraBboLuldIndicator        |-> finraBboLuldIndicator.value,
         highIndicationPrice          |-> highIndicationPrice.value,
         lowIndicationPrice           |-> lowIndicationPrice.value,
         haltReason                   |-> haltReason.value ], haltReason.rest)

ZeroFinraSnapshotMessage ==
    [ participantId                |-> [i \in 1 .. 1 |-> 0],
      securitySymbol               |-> [i \in 1 .. 11 |-> 0],
      finraBestBidQuoteCondition   |-> [i \in 1 .. 1 |-> 0],
      finraBestBidPrice            |-> [i \in 1 .. 8 |-> 0],
      finraBestBidSize             |-> [i \in 1 .. 4 |-> 0],
      finraBestBidMarketMakerId    |-> [i \in 1 .. 4 |-> 0],
      finraBestOfferQuoteCondition |-> [i \in 1 .. 1 |-> 0],
      finraBestOfferPrice          |-> [i \in 1 .. 8 |-> 0],
      finraBestOfferSize           |-> [i \in 1 .. 4 |-> 0],
      finraBestOfferMarketMakerId  |-> [i \in 1 .. 4 |-> 0],
      finraBboLuldIndicator        |-> [i \in 1 .. 1 |-> 0],
      highIndicationPrice          |-> [i \in 1 .. 8 |-> 0],
      lowIndicationPrice           |-> [i \in 1 .. 8 |-> 0],
      haltReason                   |-> [i \in 1 .. 1 |-> 0] ]

(* Finra Snapshot Message at zero, then each field in turn at the values it is checked at *)
CheckedFinraSnapshotMessage ==
    { ZeroFinraSnapshotMessage }
        \cup { [ZeroFinraSnapshotMessage EXCEPT !.participantId = one] : one \in Sample(1) }
        \cup { [ZeroFinraSnapshotMessage EXCEPT !.securitySymbol = one] : one \in Sample(11) }
        \cup { [ZeroFinraSnapshotMessage EXCEPT !.finraBestBidQuoteCondition = one] : one \in Sample(1) }
        \cup { [ZeroFinraSnapshotMessage EXCEPT !.finraBestBidPrice = one] : one \in Sample(8) }
        \cup { [ZeroFinraSnapshotMessage EXCEPT !.finraBestBidSize = one] : one \in Sample(4) }
        \cup { [ZeroFinraSnapshotMessage EXCEPT !.finraBestBidMarketMakerId = one] : one \in Sample(4) }
        \cup { [ZeroFinraSnapshotMessage EXCEPT !.finraBestOfferQuoteCondition = one] : one \in Sample(1) }
        \cup { [ZeroFinraSnapshotMessage EXCEPT !.finraBestOfferPrice = one] : one \in Sample(8) }
        \cup { [ZeroFinraSnapshotMessage EXCEPT !.finraBestOfferSize = one] : one \in Sample(4) }
        \cup { [ZeroFinraSnapshotMessage EXCEPT !.finraBestOfferMarketMakerId = one] : one \in Sample(4) }
        \cup { [ZeroFinraSnapshotMessage EXCEPT !.finraBboLuldIndicator = one] : one \in Sample(1) }
        \cup { [ZeroFinraSnapshotMessage EXCEPT !.highIndicationPrice = one] : one \in Sample(8) }
        \cup { [ZeroFinraSnapshotMessage EXCEPT !.lowIndicationPrice = one] : one \in Sample(8) }
        \cup { [ZeroFinraSnapshotMessage EXCEPT !.haltReason = one] : one \in Sample(1) }

(***************************************************************************)
(* Odd Lot Quote Snapshot Message: 14 bytes                                *)
(***************************************************************************)

OddLotQuoteSnapshotMessage ==
    [ participantId                : Sample(1),
      securitySymbol               : Sample(11),
      countOfOddLotBidAppendages   : Sample(1),
      countOfOddLotOfferAppendages : Sample(1) ]

EncodeOddLotQuoteSnapshotMessage(message) ==
    message.participantId
        \o message.securitySymbol
        \o message.countOfOddLotBidAppendages
        \o message.countOfOddLotOfferAppendages

DecodeOddLotQuoteSnapshotMessage(bytes) ==
    LET participantId == ReadBytes(bytes, 1) IN IF ~participantId.ok THEN Fail ELSE
    LET securitySymbol == ReadBytes(participantId.rest, 11) IN IF ~securitySymbol.ok THEN Fail ELSE
    LET countOfOddLotBidAppendages == ReadBytes(securitySymbol.rest, 1) IN IF ~countOfOddLotBidAppendages.ok THEN Fail ELSE
    LET countOfOddLotOfferAppendages == ReadBytes(countOfOddLotBidAppendages.rest, 1) IN IF ~countOfOddLotOfferAppendages.ok THEN Fail ELSE
    Ok([ participantId                |-> participantId.value,
         securitySymbol               |-> securitySymbol.value,
         countOfOddLotBidAppendages   |-> countOfOddLotBidAppendages.value,
         countOfOddLotOfferAppendages |-> countOfOddLotOfferAppendages.value ], countOfOddLotOfferAppendages.rest)

ZeroOddLotQuoteSnapshotMessage ==
    [ participantId                |-> [i \in 1 .. 1 |-> 0],
      securitySymbol               |-> [i \in 1 .. 11 |-> 0],
      countOfOddLotBidAppendages   |-> [i \in 1 .. 1 |-> 0],
      countOfOddLotOfferAppendages |-> [i \in 1 .. 1 |-> 0] ]

(* Odd Lot Quote Snapshot Message at zero, then each field in turn at the values it is checked at *)
CheckedOddLotQuoteSnapshotMessage ==
    { ZeroOddLotQuoteSnapshotMessage }
        \cup { [ZeroOddLotQuoteSnapshotMessage EXCEPT !.participantId = one] : one \in Sample(1) }
        \cup { [ZeroOddLotQuoteSnapshotMessage EXCEPT !.securitySymbol = one] : one \in Sample(11) }
        \cup { [ZeroOddLotQuoteSnapshotMessage EXCEPT !.countOfOddLotBidAppendages = one] : one \in Sample(1) }
        \cup { [ZeroOddLotQuoteSnapshotMessage EXCEPT !.countOfOddLotOfferAppendages = one] : one \in Sample(1) }

(***************************************************************************)
(* Snapshot Message Payload, selected by Snapshot Message Type             *)
(***************************************************************************)

LineIntegrityMessageCode == 84  \* "T"
SymbolReferenceDataMessageCode == 83  \* "S"
MarketWideCircuitBreakerDeclineLevelStatusSnapshotMessageCode == 75  \* "K"
ConsolidatedSnapshotMessageCCode == 67  \* "C"
ConsolidatedSnapshotMessageACode == 65  \* "A"
ParticipantSnapshotMessageCode == 80  \* "P"
FinraSnapshotMessageCode == 70  \* "F"
OddLotQuoteSnapshotMessageCode == 79  \* "O"

SnapshotMessagePayload ==
    [ tag : {LineIntegrityMessageCode}, body : LineIntegrityMessage ]
        \cup [ tag : {SymbolReferenceDataMessageCode}, body : SymbolReferenceDataMessage ]
        \cup [ tag : {MarketWideCircuitBreakerDeclineLevelStatusSnapshotMessageCode}, body : MarketWideCircuitBreakerDeclineLevelStatusSnapshotMessage ]
        \cup [ tag : {ConsolidatedSnapshotMessageCCode}, body : ConsolidatedSnapshotMessageC ]
        \cup [ tag : {ConsolidatedSnapshotMessageACode}, body : ConsolidatedSnapshotMessageA ]
        \cup [ tag : {ParticipantSnapshotMessageCode}, body : ParticipantSnapshotMessage ]
        \cup [ tag : {FinraSnapshotMessageCode}, body : FinraSnapshotMessage ]
        \cup [ tag : {OddLotQuoteSnapshotMessageCode}, body : OddLotQuoteSnapshotMessage ]

EncodeSnapshotMessagePayload(message) ==
    CASE message.tag = LineIntegrityMessageCode -> EncodeLineIntegrityMessage(message.body)
      [] message.tag = SymbolReferenceDataMessageCode -> EncodeSymbolReferenceDataMessage(message.body)
      [] message.tag = MarketWideCircuitBreakerDeclineLevelStatusSnapshotMessageCode -> EncodeMarketWideCircuitBreakerDeclineLevelStatusSnapshotMessage(message.body)
      [] message.tag = ConsolidatedSnapshotMessageCCode -> EncodeConsolidatedSnapshotMessageC(message.body)
      [] message.tag = ConsolidatedSnapshotMessageACode -> EncodeConsolidatedSnapshotMessageA(message.body)
      [] message.tag = ParticipantSnapshotMessageCode -> EncodeParticipantSnapshotMessage(message.body)
      [] message.tag = FinraSnapshotMessageCode -> EncodeFinraSnapshotMessage(message.body)
      [] message.tag = OddLotQuoteSnapshotMessageCode -> EncodeOddLotQuoteSnapshotMessage(message.body)

DecodeSnapshotMessagePayload(tag, bytes) ==
    LET read ==
            CASE tag = LineIntegrityMessageCode -> DecodeLineIntegrityMessage(bytes)
              [] tag = SymbolReferenceDataMessageCode -> DecodeSymbolReferenceDataMessage(bytes)
              [] tag = MarketWideCircuitBreakerDeclineLevelStatusSnapshotMessageCode -> DecodeMarketWideCircuitBreakerDeclineLevelStatusSnapshotMessage(bytes)
              [] tag = ConsolidatedSnapshotMessageCCode -> DecodeConsolidatedSnapshotMessageC(bytes)
              [] tag = ConsolidatedSnapshotMessageACode -> DecodeConsolidatedSnapshotMessageA(bytes)
              [] tag = ParticipantSnapshotMessageCode -> DecodeParticipantSnapshotMessage(bytes)
              [] tag = FinraSnapshotMessageCode -> DecodeFinraSnapshotMessage(bytes)
              [] tag = OddLotQuoteSnapshotMessageCode -> DecodeOddLotQuoteSnapshotMessage(bytes)
              [] OTHER -> Fail
    IN  IF ~read.ok THEN Fail ELSE Ok([tag |-> tag, body |-> read.value], read.rest)

ZeroSnapshotMessagePayload == [tag |-> LineIntegrityMessageCode, body |-> ZeroLineIntegrityMessage]

(* Each Snapshot Message Payload in turn, at the values the message it names is checked at *)
CheckedSnapshotMessagePayload ==
    { [tag |-> LineIntegrityMessageCode, body |-> one] : one \in CheckedLineIntegrityMessage }
        \cup { [tag |-> SymbolReferenceDataMessageCode, body |-> one] : one \in CheckedSymbolReferenceDataMessage }
        \cup { [tag |-> MarketWideCircuitBreakerDeclineLevelStatusSnapshotMessageCode, body |-> one] : one \in CheckedMarketWideCircuitBreakerDeclineLevelStatusSnapshotMessage }
        \cup { [tag |-> ConsolidatedSnapshotMessageCCode, body |-> one] : one \in CheckedConsolidatedSnapshotMessageC }
        \cup { [tag |-> ConsolidatedSnapshotMessageACode, body |-> one] : one \in CheckedConsolidatedSnapshotMessageA }
        \cup { [tag |-> ParticipantSnapshotMessageCode, body |-> one] : one \in CheckedParticipantSnapshotMessage }
        \cup { [tag |-> FinraSnapshotMessageCode, body |-> one] : one \in CheckedFinraSnapshotMessage }
        \cup { [tag |-> OddLotQuoteSnapshotMessageCode, body |-> one] : one \in CheckedOddLotQuoteSnapshotMessage }

(***************************************************************************)
(* Snapshot Message                                                        *)
(***************************************************************************)

SnapshotMessage ==
    [ snapshotMessagePayload : SnapshotMessagePayload ]

EncodeSnapshotMessage(message) ==
    EncodeUIntBE(message.snapshotMessagePayload.tag, 1)
        \o EncodeSnapshotMessagePayload(message.snapshotMessagePayload)

DecodeSnapshotMessage(bytes) ==
    LET snapshotMessageType == ReadUIntBE(bytes, 1) IN IF ~snapshotMessageType.ok THEN Fail ELSE
    LET snapshotMessagePayload == DecodeSnapshotMessagePayload(snapshotMessageType.value, snapshotMessageType.rest) IN IF ~snapshotMessagePayload.ok THEN Fail ELSE
    Ok([ snapshotMessagePayload |-> snapshotMessagePayload.value ], snapshotMessagePayload.rest)

ZeroSnapshotMessage ==
    [ snapshotMessagePayload |-> ZeroSnapshotMessagePayload ]

(* Snapshot Message at zero, then each field in turn at the values it is checked at *)
CheckedSnapshotMessage ==
    { ZeroSnapshotMessage }
        \cup { [ZeroSnapshotMessage EXCEPT !.snapshotMessagePayload = one] : one \in CheckedSnapshotMessagePayload }

(***************************************************************************)
(* Category Payload, selected by Message Category                          *)
(***************************************************************************)

SnapshotMessageCode == 82  \* "R"

CategoryPayload ==
    [ tag : {SnapshotMessageCode}, body : SnapshotMessage ]

EncodeCategoryPayload(message) ==
    CASE message.tag = SnapshotMessageCode -> EncodeSnapshotMessage(message.body)

DecodeCategoryPayload(tag, bytes) ==
    LET read ==
            CASE tag = SnapshotMessageCode -> DecodeSnapshotMessage(bytes)
              [] OTHER -> Fail
    IN  IF ~read.ok THEN Fail ELSE Ok([tag |-> tag, body |-> read.value], read.rest)

ZeroCategoryPayload == [tag |-> SnapshotMessageCode, body |-> ZeroSnapshotMessage]

(* Each Category Payload in turn, at the values the message it names is checked at *)
CheckedCategoryPayload ==
    { [tag |-> SnapshotMessageCode, body |-> one] : one \in CheckedSnapshotMessage }

(***************************************************************************)
(* Message, framed by Message Length                                       *)
(***************************************************************************)

Message ==
    [ categoryPayload : CategoryPayload ]

EncodeMessageBody(message) ==
    EncodeUIntBE(message.categoryPayload.tag, 1)
        \o EncodeCategoryPayload(message.categoryPayload)

(* Message Length counts the bytes it frames, so it is written from them *)
EncodeMessage(message) ==
    LET body == EncodeMessageBody(message)
    IN  EncodeUIntBE(Len(body) + 2, 2) \o body

DecodeMessageBody(bytes) ==
    LET messageCategory == ReadUIntBE(bytes, 1) IN IF ~messageCategory.ok THEN Fail ELSE
    LET categoryPayload == DecodeCategoryPayload(messageCategory.value, messageCategory.rest) IN IF ~categoryPayload.ok THEN Fail ELSE
    Ok([ categoryPayload |-> categoryPayload.value ], categoryPayload.rest)

DecodeMessage(bytes) ==
    LET length == ReadUIntBE(bytes, 2) IN IF ~length.ok THEN Fail ELSE
    LET size == length.value - 2 IN
    IF size < 0 \/ Len(length.rest) < size THEN Fail ELSE
    LET framed == SubSeq(length.rest, 1, size)
        beyond == SubSeq(length.rest, size + 1, Len(length.rest))
        body   == DecodeMessageBody(framed)
    IN  IF ~body.ok \/ body.rest # << >> THEN Fail ELSE
    Ok(body.value, beyond)

ZeroMessage ==
    [ categoryPayload |-> ZeroCategoryPayload ]

(* Message at zero, then each field in turn at the values it is checked at *)
CheckedMessage ==
    { ZeroMessage }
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
    { [ZeroMessage EXCEPT !.categoryPayload = [tag |-> SnapshotMessageCode, body |-> ZeroSnapshotMessage]] }

(***************************************************************************)
(* Packet                                                                  *)
(***************************************************************************)

Packet ==
    [ version             : Sample(1),
      blockSize           : Sample(2),
      blockSequenceNumber : Sample(4),
      deliveryflag        : Sample(1),
      lastseqnum          : Sample(4),
      totpubseqrollover   : Sample(1),
      sipBlockTimestamp   : SipBlockTimestamp,
      blockChecksum       : Sample(2),
      message             : SampleLists(OneMessage),
      blockPadByte        : SampleBytes ]

EncodePacket(message) ==
    message.version
        \o message.blockSize
        \o message.blockSequenceNumber
        \o EncodeUIntBE(Len(message.message), 1)
        \o message.deliveryflag
        \o message.lastseqnum
        \o message.totpubseqrollover
        \o EncodeSipBlockTimestamp(message.sipBlockTimestamp)
        \o message.blockChecksum
        \o EncodeMessageList(message.message)
        \o message.blockPadByte

DecodePacket(bytes) ==
    LET version == ReadBytes(bytes, 1) IN IF ~version.ok THEN Fail ELSE
    LET blockSize == ReadBytes(version.rest, 2) IN IF ~blockSize.ok THEN Fail ELSE
    LET blockSequenceNumber == ReadBytes(blockSize.rest, 4) IN IF ~blockSequenceNumber.ok THEN Fail ELSE
    LET messagesInBlock == ReadUIntBE(blockSequenceNumber.rest, 1) IN IF ~messagesInBlock.ok THEN Fail ELSE
    LET deliveryflag == ReadBytes(messagesInBlock.rest, 1) IN IF ~deliveryflag.ok THEN Fail ELSE
    LET lastseqnum == ReadBytes(deliveryflag.rest, 4) IN IF ~lastseqnum.ok THEN Fail ELSE
    LET totpubseqrollover == ReadBytes(lastseqnum.rest, 1) IN IF ~totpubseqrollover.ok THEN Fail ELSE
    LET sipBlockTimestamp == DecodeSipBlockTimestamp(totpubseqrollover.rest) IN IF ~sipBlockTimestamp.ok THEN Fail ELSE
    LET blockChecksum == ReadBytes(sipBlockTimestamp.rest, 2) IN IF ~blockChecksum.ok THEN Fail ELSE
    LET message == ReadMessageList(blockChecksum.rest, messagesInBlock.value) IN IF ~message.ok THEN Fail ELSE
    LET blockPadByte == Ok(message.rest, << >>) IN IF ~blockPadByte.ok THEN Fail ELSE
    Ok([ version             |-> version.value,
         blockSize           |-> blockSize.value,
         blockSequenceNumber |-> blockSequenceNumber.value,
         deliveryflag        |-> deliveryflag.value,
         lastseqnum          |-> lastseqnum.value,
         totpubseqrollover   |-> totpubseqrollover.value,
         sipBlockTimestamp   |-> sipBlockTimestamp.value,
         blockChecksum       |-> blockChecksum.value,
         message             |-> message.value,
         blockPadByte        |-> blockPadByte.value ], blockPadByte.rest)

ZeroPacket ==
    [ version             |-> [i \in 1 .. 1 |-> 0],
      blockSize           |-> [i \in 1 .. 2 |-> 0],
      blockSequenceNumber |-> [i \in 1 .. 4 |-> 0],
      deliveryflag        |-> [i \in 1 .. 1 |-> 0],
      lastseqnum          |-> [i \in 1 .. 4 |-> 0],
      totpubseqrollover   |-> [i \in 1 .. 1 |-> 0],
      sipBlockTimestamp   |-> ZeroSipBlockTimestamp,
      blockChecksum       |-> [i \in 1 .. 2 |-> 0],
      message             |-> << >>,
      blockPadByte        |-> << >> ]

(* Packet at zero, then each field in turn at the values it is checked at *)
CheckedPacket ==
    { ZeroPacket }
        \cup { [ZeroPacket EXCEPT !.version = one] : one \in Sample(1) }
        \cup { [ZeroPacket EXCEPT !.blockSize = one] : one \in Sample(2) }
        \cup { [ZeroPacket EXCEPT !.blockSequenceNumber = one] : one \in Sample(4) }
        \cup { [ZeroPacket EXCEPT !.deliveryflag = one] : one \in Sample(1) }
        \cup { [ZeroPacket EXCEPT !.lastseqnum = one] : one \in Sample(4) }
        \cup { [ZeroPacket EXCEPT !.totpubseqrollover = one] : one \in Sample(1) }
        \cup { [ZeroPacket EXCEPT !.sipBlockTimestamp = one] : one \in CheckedSipBlockTimestamp }
        \cup { [ZeroPacket EXCEPT !.blockChecksum = one] : one \in Sample(2) }
        \cup { [ZeroPacket EXCEPT !.message = one] : one \in SampleLists(OneMessage) }
        \cup { [ZeroPacket EXCEPT !.blockPadByte = one] : one \in SampleBytes }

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

(* Every Sip Block Timestamp decodes back to what was encoded, and leaves nothing over *)
RoundTripSipBlockTimestamp ==
    \A message \in CheckedSipBlockTimestamp :
        LET read == DecodeSipBlockTimestamp(EncodeSipBlockTimestamp(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Line Integrity Message decodes back to what was encoded, and leaves nothing over *)
RoundTripLineIntegrityMessage ==
    \A message \in CheckedLineIntegrityMessage :
        LET read == DecodeLineIntegrityMessage(EncodeLineIntegrityMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Symbol Reference Data Message decodes back to what was encoded, and leaves nothing over *)
RoundTripSymbolReferenceDataMessage ==
    \A message \in CheckedSymbolReferenceDataMessage :
        LET read == DecodeSymbolReferenceDataMessage(EncodeSymbolReferenceDataMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Market Wide Circuit Breaker Decline Level Status Snapshot Message decodes back to what was encoded, and leaves nothing over *)
RoundTripMarketWideCircuitBreakerDeclineLevelStatusSnapshotMessage ==
    \A message \in CheckedMarketWideCircuitBreakerDeclineLevelStatusSnapshotMessage :
        LET read == DecodeMarketWideCircuitBreakerDeclineLevelStatusSnapshotMessage(EncodeMarketWideCircuitBreakerDeclineLevelStatusSnapshotMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Consolidated Snapshot Message C decodes back to what was encoded, and leaves nothing over *)
RoundTripConsolidatedSnapshotMessageC ==
    \A message \in CheckedConsolidatedSnapshotMessageC :
        LET read == DecodeConsolidatedSnapshotMessageC(EncodeConsolidatedSnapshotMessageC(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Consolidated Snapshot Message A decodes back to what was encoded, and leaves nothing over *)
RoundTripConsolidatedSnapshotMessageA ==
    \A message \in CheckedConsolidatedSnapshotMessageA :
        LET read == DecodeConsolidatedSnapshotMessageA(EncodeConsolidatedSnapshotMessageA(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Participant Snapshot Message decodes back to what was encoded, and leaves nothing over *)
RoundTripParticipantSnapshotMessage ==
    \A message \in CheckedParticipantSnapshotMessage :
        LET read == DecodeParticipantSnapshotMessage(EncodeParticipantSnapshotMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Finra Snapshot Message decodes back to what was encoded, and leaves nothing over *)
RoundTripFinraSnapshotMessage ==
    \A message \in CheckedFinraSnapshotMessage :
        LET read == DecodeFinraSnapshotMessage(EncodeFinraSnapshotMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Odd Lot Quote Snapshot Message decodes back to what was encoded, and leaves nothing over *)
RoundTripOddLotQuoteSnapshotMessage ==
    \A message \in CheckedOddLotQuoteSnapshotMessage :
        LET read == DecodeOddLotQuoteSnapshotMessage(EncodeOddLotQuoteSnapshotMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Snapshot Message decodes back to what was encoded, and leaves nothing over *)
RoundTripSnapshotMessage ==
    \A message \in CheckedSnapshotMessage :
        LET read == DecodeSnapshotMessage(EncodeSnapshotMessage(message))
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

(* A Snapshot Message Payload is selected by the Snapshot Message Type it is written under *)
SelectsSnapshotMessagePayload ==
    \A message \in CheckedSnapshotMessagePayload :
        LET sent == EncodeSnapshotMessagePayload(message)
            read == DecodeSnapshotMessagePayload(message.tag, sent)
        IN  read.ok /\ read.value.tag = message.tag

(* A Category Payload is selected by the Message Category it is written under *)
SelectsCategoryPayload ==
    \A message \in CheckedCategoryPayload :
        LET sent == EncodeCategoryPayload(message)
            read == DecodeCategoryPayload(message.tag, sent)
        IN  read.ok /\ read.value.tag = message.tag

(* Message Length is written from the bytes it frames *)
FramesMessage ==
    \A message \in CheckedMessage :
        LET bytes == EncodeMessage(message)
        IN  DecodeUIntBE(SubSeq(bytes, 1, 2)) = Len(bytes) - 0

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

(* Sip Block Timestamp laid out: what each field holds, and the bytes the model sends it as *)
LaidSipBlockTimestamp ==
    << [ value |-> [ seconds     |-> Placed(1, 4),
                     nanoseconds |-> Placed(5, 4) ],
         sent  |-> Placed(1, 8) ] >>

(* Sip Block Timestamp writes every byte where the model places it, and reads it from there *)
LayoutSipBlockTimestamp ==
    \A at \in DOMAIN LaidSipBlockTimestamp :
        LET laid == LaidSipBlockTimestamp[at]
            read == DecodeSipBlockTimestamp(laid.sent)
        IN  /\ EncodeSipBlockTimestamp(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Line Integrity Message laid out: what each field holds, and the bytes the model sends it as *)
LaidLineIntegrityMessage ==
    << [ value |-> [ participantId |-> Placed(1, 1) ],
         sent  |-> Placed(1, 1) ] >>

(* Line Integrity Message writes every byte where the model places it, and reads it from there *)
LayoutLineIntegrityMessage ==
    \A at \in DOMAIN LaidLineIntegrityMessage :
        LET laid == LaidLineIntegrityMessage[at]
            read == DecodeLineIntegrityMessage(laid.sent)
        IN  /\ EncodeLineIntegrityMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Symbol Reference Data Message laid out: what each field holds, and the bytes the model sends it as *)
LaidSymbolReferenceDataMessage ==
    << [ value |-> [ participantId                            |-> Placed(1, 1),
                     securitySymbol                           |-> Placed(2, 11),
                     priorSecuritySymbol                      |-> Placed(13, 11),
                     primaryListingMarketParticipantId        |-> Placed(24, 1),
                     primaryListingMarketPreviousClosingPrice |-> Placed(25, 8),
                     consolidatedClosingPrice                 |-> Placed(33, 8),
                     roundLotSize                             |-> Placed(41, 2),
                     minimumPriceIncrementIndicator           |-> Placed(43, 1),
                     luldTier                                 |-> Placed(44, 1),
                     luldLeverageRatio                        |-> Placed(45, 4),
                     test                                     |-> Placed(49, 1),
                     ipo                                      |-> Placed(50, 1),
                     financialStatusIndicator                 |-> Placed(51, 1),
                     shortSaleRestrictionIndicator            |-> Placed(52, 1),
                     haltReason                               |-> Placed(53, 1),
                     instrumentType                           |-> Placed(54, 1),
                     reserved                                 |-> Placed(55, 1),
                     secondReserved                           |-> Placed(56, 1),
                     reserved128                              |-> Placed(57, 128) ],
         sent  |-> Placed(1, 184) ] >>

(* Symbol Reference Data Message writes every byte where the model places it, and reads it from there *)
LayoutSymbolReferenceDataMessage ==
    \A at \in DOMAIN LaidSymbolReferenceDataMessage :
        LET laid == LaidSymbolReferenceDataMessage[at]
            read == DecodeSymbolReferenceDataMessage(laid.sent)
        IN  /\ EncodeSymbolReferenceDataMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Market Wide Circuit Breaker Decline Level Status Snapshot Message laid out: what each field holds, and the bytes the model sends it as *)
LaidMarketWideCircuitBreakerDeclineLevelStatusSnapshotMessage ==
    << [ value |-> [ participantId |-> Placed(1, 1),
                     mwcbLevel1    |-> Placed(2, 8),
                     mwcbLevel2    |-> Placed(10, 8),
                     mwcbLevel3    |-> Placed(18, 8),
                     reserved      |-> Placed(26, 1) ],
         sent  |-> Placed(1, 26) ] >>

(* Market Wide Circuit Breaker Decline Level Status Snapshot Message writes every byte where the model places it, and reads it from there *)
LayoutMarketWideCircuitBreakerDeclineLevelStatusSnapshotMessage ==
    \A at \in DOMAIN LaidMarketWideCircuitBreakerDeclineLevelStatusSnapshotMessage :
        LET laid == LaidMarketWideCircuitBreakerDeclineLevelStatusSnapshotMessage[at]
            read == DecodeMarketWideCircuitBreakerDeclineLevelStatusSnapshotMessage(laid.sent)
        IN  /\ EncodeMarketWideCircuitBreakerDeclineLevelStatusSnapshotMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Consolidated Snapshot Message C laid out: what each field holds, and the bytes the model sends it as *)
LaidConsolidatedSnapshotMessageC ==
    << [ value |-> [ participantId                     |-> Placed(1, 1),
                     securitySymbol                    |-> Placed(2, 11),
                     instrumentType                    |-> Placed(13, 1),
                     lowerLimitPriceBand               |-> Placed(14, 8),
                     upperLimitPriceBand               |-> Placed(22, 8),
                     auctionCollarReferencePrice       |-> Placed(30, 8),
                     auctionCollarUpperThresholdPrice  |-> Placed(38, 8),
                     auctionCollarLowerThresholdPrice  |-> Placed(46, 8),
                     numberOfExtensions                |-> Placed(54, 1),
                     nationalBestBidParticipantId      |-> Placed(55, 1),
                     nationalBestBidQuoteCondition     |-> Placed(56, 1),
                     nationalBestBidPrice              |-> Placed(57, 8),
                     nationalBestBidSize               |-> Placed(65, 4),
                     finraBestBidMarketMakerId         |-> Placed(69, 4),
                     nationalBestOfferParticipantId    |-> Placed(73, 1),
                     nationalBestOfferQuoteCondition   |-> Placed(74, 1),
                     nationalBestOfferPrice            |-> Placed(75, 8),
                     nationalBestOfferSize             |-> Placed(83, 4),
                     finraBestOfferMarketMakerId       |-> Placed(87, 4),
                     nationalBboLuldIndicator          |-> Placed(91, 1),
                     primaryListingMarketParticipantId |-> Placed(92, 1),
                     financialStatusIndicator          |-> Placed(93, 1),
                     shortSaleRestrictionIndicator     |-> Placed(94, 1),
                     haltReason                        |-> Placed(95, 1),
                     reserved3                         |-> Placed(96, 3) ],
         sent  |-> Placed(1, 98) ] >>

(* Consolidated Snapshot Message C writes every byte where the model places it, and reads it from there *)
LayoutConsolidatedSnapshotMessageC ==
    \A at \in DOMAIN LaidConsolidatedSnapshotMessageC :
        LET laid == LaidConsolidatedSnapshotMessageC[at]
            read == DecodeConsolidatedSnapshotMessageC(laid.sent)
        IN  /\ EncodeConsolidatedSnapshotMessageC(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Consolidated Snapshot Message A laid out: what each field holds, and the bytes the model sends it as *)
LaidConsolidatedSnapshotMessageA ==
    << [ value |-> [ participantId                     |-> Placed(1, 1),
                     securitySymbol                    |-> Placed(2, 11),
                     instrumentType                    |-> Placed(13, 1),
                     lowerLimitPriceBand               |-> Placed(14, 8),
                     upperLimitPriceBand               |-> Placed(22, 8),
                     auctionCollarReferencePrice       |-> Placed(30, 8),
                     auctionCollarUpperThresholdPrice  |-> Placed(38, 8),
                     auctionCollarLowerThresholdPrice  |-> Placed(46, 8),
                     numberOfExtensions                |-> Placed(54, 1),
                     nationalBestBidParticipantId      |-> Placed(55, 1),
                     nationalBestBidQuoteCondition     |-> Placed(56, 1),
                     nationalBestBidPrice              |-> Placed(57, 8),
                     nationalBestBidSize               |-> Placed(65, 4),
                     finraBestBidMarketMakerId         |-> Placed(69, 4),
                     nationalBestOfferParticipantId    |-> Placed(73, 1),
                     nationalBestOfferQuoteCondition   |-> Placed(74, 1),
                     nationalBestOfferPrice            |-> Placed(75, 8),
                     nationalBestOfferSize             |-> Placed(83, 4),
                     finraBestOfferMarketMakerId       |-> Placed(87, 4),
                     nationalBboLuldIndicator          |-> Placed(91, 1),
                     primaryListingMarketParticipantId |-> Placed(92, 1),
                     financialStatusIndicator          |-> Placed(93, 1),
                     shortSaleRestrictionIndicator     |-> Placed(94, 1),
                     haltReason                        |-> Placed(95, 1),
                     oddLotBestBidParticipantId        |-> Placed(96, 1),
                     oddLotBestBidQuotePrice           |-> Placed(97, 8),
                     oddLotBestBidQuoteSize            |-> Placed(105, 1),
                     oddLotFinraBestBidMarketMakerId   |-> Placed(106, 4),
                     oddLotBestOfferParticipantId      |-> Placed(110, 1),
                     oddLotBestOfferQuotePrice         |-> Placed(111, 8),
                     oddLotBestOfferQuoteSize          |-> Placed(119, 1),
                     oddLotFinraBestOfferMarketMakerId |-> Placed(120, 4) ],
         sent  |-> Placed(1, 123) ] >>

(* Consolidated Snapshot Message A writes every byte where the model places it, and reads it from there *)
LayoutConsolidatedSnapshotMessageA ==
    \A at \in DOMAIN LaidConsolidatedSnapshotMessageA :
        LET laid == LaidConsolidatedSnapshotMessageA[at]
            read == DecodeConsolidatedSnapshotMessageA(laid.sent)
        IN  /\ EncodeConsolidatedSnapshotMessageA(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Participant Snapshot Message laid out: what each field holds, and the bytes the model sends it as *)
LaidParticipantSnapshotMessage ==
    << [ value |-> [ participantId                 |-> Placed(1, 1),
                     securitySymbol                |-> Placed(2, 11),
                     quoteCondition                |-> Placed(13, 1),
                     roundLotBidPrice              |-> Placed(14, 8),
                     roundLotBidSize               |-> Placed(22, 4),
                     roundLotOfferPrice            |-> Placed(26, 8),
                     roundLotOfferSize             |-> Placed(34, 4),
                     retailInterestIndicator       |-> Placed(38, 1),
                     settlementCondition           |-> Placed(39, 1),
                     marketCondition               |-> Placed(40, 1),
                     limitUpLimitDownLuldIndicator |-> Placed(41, 1),
                     highIndicationPrice           |-> Placed(42, 8),
                     lowIndicationPrice            |-> Placed(50, 8),
                     haltReason                    |-> Placed(58, 1) ],
         sent  |-> Placed(1, 58) ] >>

(* Participant Snapshot Message writes every byte where the model places it, and reads it from there *)
LayoutParticipantSnapshotMessage ==
    \A at \in DOMAIN LaidParticipantSnapshotMessage :
        LET laid == LaidParticipantSnapshotMessage[at]
            read == DecodeParticipantSnapshotMessage(laid.sent)
        IN  /\ EncodeParticipantSnapshotMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Finra Snapshot Message laid out: what each field holds, and the bytes the model sends it as *)
LaidFinraSnapshotMessage ==
    << [ value |-> [ participantId                |-> Placed(1, 1),
                     securitySymbol               |-> Placed(2, 11),
                     finraBestBidQuoteCondition   |-> Placed(13, 1),
                     finraBestBidPrice            |-> Placed(14, 8),
                     finraBestBidSize             |-> Placed(22, 4),
                     finraBestBidMarketMakerId    |-> Placed(26, 4),
                     finraBestOfferQuoteCondition |-> Placed(30, 1),
                     finraBestOfferPrice          |-> Placed(31, 8),
                     finraBestOfferSize           |-> Placed(39, 4),
                     finraBestOfferMarketMakerId  |-> Placed(43, 4),
                     finraBboLuldIndicator        |-> Placed(47, 1),
                     highIndicationPrice          |-> Placed(48, 8),
                     lowIndicationPrice           |-> Placed(56, 8),
                     haltReason                   |-> Placed(64, 1) ],
         sent  |-> Placed(1, 64) ] >>

(* Finra Snapshot Message writes every byte where the model places it, and reads it from there *)
LayoutFinraSnapshotMessage ==
    \A at \in DOMAIN LaidFinraSnapshotMessage :
        LET laid == LaidFinraSnapshotMessage[at]
            read == DecodeFinraSnapshotMessage(laid.sent)
        IN  /\ EncodeFinraSnapshotMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Odd Lot Quote Snapshot Message laid out: what each field holds, and the bytes the model sends it as *)
LaidOddLotQuoteSnapshotMessage ==
    << [ value |-> [ participantId                |-> Placed(1, 1),
                     securitySymbol               |-> Placed(2, 11),
                     countOfOddLotBidAppendages   |-> Placed(13, 1),
                     countOfOddLotOfferAppendages |-> Placed(14, 1) ],
         sent  |-> Placed(1, 14) ] >>

(* Odd Lot Quote Snapshot Message writes every byte where the model places it, and reads it from there *)
LayoutOddLotQuoteSnapshotMessage ==
    \A at \in DOMAIN LaidOddLotQuoteSnapshotMessage :
        LET laid == LaidOddLotQuoteSnapshotMessage[at]
            read == DecodeOddLotQuoteSnapshotMessage(laid.sent)
        IN  /\ EncodeOddLotQuoteSnapshotMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Snapshot Message laid out: what each field holds, and the bytes the model sends it as *)
LaidSnapshotMessage ==
    << [ value |-> [ snapshotMessagePayload |-> [tag |-> LineIntegrityMessageCode, body |-> LaidLineIntegrityMessage[1].value] ],
         sent  |-> <<84>> \o LaidLineIntegrityMessage[1].sent ],
       [ value |-> [ snapshotMessagePayload |-> [tag |-> SymbolReferenceDataMessageCode, body |-> LaidSymbolReferenceDataMessage[1].value] ],
         sent  |-> <<83>> \o LaidSymbolReferenceDataMessage[1].sent ],
       [ value |-> [ snapshotMessagePayload |-> [tag |-> MarketWideCircuitBreakerDeclineLevelStatusSnapshotMessageCode, body |-> LaidMarketWideCircuitBreakerDeclineLevelStatusSnapshotMessage[1].value] ],
         sent  |-> <<75>> \o LaidMarketWideCircuitBreakerDeclineLevelStatusSnapshotMessage[1].sent ],
       [ value |-> [ snapshotMessagePayload |-> [tag |-> ConsolidatedSnapshotMessageCCode, body |-> LaidConsolidatedSnapshotMessageC[1].value] ],
         sent  |-> <<67>> \o LaidConsolidatedSnapshotMessageC[1].sent ],
       [ value |-> [ snapshotMessagePayload |-> [tag |-> ConsolidatedSnapshotMessageACode, body |-> LaidConsolidatedSnapshotMessageA[1].value] ],
         sent  |-> <<65>> \o LaidConsolidatedSnapshotMessageA[1].sent ],
       [ value |-> [ snapshotMessagePayload |-> [tag |-> ParticipantSnapshotMessageCode, body |-> LaidParticipantSnapshotMessage[1].value] ],
         sent  |-> <<80>> \o LaidParticipantSnapshotMessage[1].sent ],
       [ value |-> [ snapshotMessagePayload |-> [tag |-> FinraSnapshotMessageCode, body |-> LaidFinraSnapshotMessage[1].value] ],
         sent  |-> <<70>> \o LaidFinraSnapshotMessage[1].sent ],
       [ value |-> [ snapshotMessagePayload |-> [tag |-> OddLotQuoteSnapshotMessageCode, body |-> LaidOddLotQuoteSnapshotMessage[1].value] ],
         sent  |-> <<79>> \o LaidOddLotQuoteSnapshotMessage[1].sent ] >>

(* Snapshot Message writes every byte where the model places it, and reads it from there *)
LayoutSnapshotMessage ==
    \A at \in DOMAIN LaidSnapshotMessage :
        LET laid == LaidSnapshotMessage[at]
            read == DecodeSnapshotMessage(laid.sent)
        IN  /\ EncodeSnapshotMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Message laid out: what each field holds, and the bytes the model sends it as *)
LaidMessage ==
    << [ value |-> [ categoryPayload |-> [tag |-> SnapshotMessageCode, body |-> LaidSnapshotMessage[1].value] ],
         sent  |-> <<0, 5, 82>> \o LaidSnapshotMessage[1].sent ] >>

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
    << [ value |-> [ version             |-> Placed(1, 1),
                     blockSize           |-> Placed(2, 2),
                     blockSequenceNumber |-> Placed(4, 4),
                     deliveryflag        |-> Placed(9, 1),
                     lastseqnum          |-> Placed(10, 4),
                     totpubseqrollover   |-> Placed(14, 1),
                     sipBlockTimestamp   |-> LaidSipBlockTimestamp[1].value,
                     blockChecksum       |-> Placed(23, 2),
                     message             |-> <<LaidMessage[1].value, LaidMessage[1].value>>,
                     blockPadByte        |-> Placed(35, 3) ],
         sent  |-> Placed(1, 7) \o <<2>> \o Placed(9, 6) \o LaidSipBlockTimestamp[1].sent \o Placed(23, 2) \o LaidMessage[1].sent \o LaidMessage[1].sent \o Placed(35, 3) ] >>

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

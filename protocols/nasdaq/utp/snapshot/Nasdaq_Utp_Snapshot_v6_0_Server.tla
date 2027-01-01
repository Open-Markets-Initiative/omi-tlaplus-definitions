------------------ MODULE Nasdaq_Utp_Snapshot_v6_0_Server ------------------
(***************************************************************************)
(* National Association of Securities Dealers Automated Quotations         *)
(* (Nasdaq) Snapshot v6.0                                                  *)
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
(* Note: a Nbbo Appendage Indicator of any value but 51 carries none of    *)
(* them.                                                                   *)
(*                                                                         *)
(* Note: a Finra Adf Mpid Appendage Indicator of any value but 50 carries  *)
(* none of them.                                                           *)
(*                                                                         *)
(* Note: a Bolo Appendage Indicator of any value but 53 carries none of    *)
(* them.                                                                   *)
(*                                                                         *)
(* Note: a Odd Lot Attachment Type of any value but 53 carries none of     *)
(* them.                                                                   *)
(*                                                                         *)
(* Note: Server Packet fills its datagram with as many messages as the     *)
(* bytes hold, so it is read as a run of them.                             *)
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
(* Issue Symbol Directory Message: 87 bytes                                *)
(***************************************************************************)

IssueSymbolDirectoryMessage ==
    [ marketCenterOriginator      : Sample(1),
      subMarketCenterId           : Sample(1),
      sipTimestamp                : Sample(8),
      timestamp1                  : Sample(8),
      participantToken            : Sample(8),
      symbol                      : Sample(11),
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
        \o message.symbol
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
    LET symbol == ReadBytes(participantToken.rest, 11) IN IF ~symbol.ok THEN Fail ELSE
    LET oldSymbol == ReadBytes(symbol.rest, 11) IN IF ~oldSymbol.ok THEN Fail ELSE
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
         symbol                      |-> symbol.value,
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
      symbol                      |-> [i \in 1 .. 11 |-> 0],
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
        \cup { [ZeroIssueSymbolDirectoryMessage EXCEPT !.symbol = one] : one \in Sample(11) }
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
(* Enhanced Issue Symbol Directory Message: 114 bytes                      *)
(***************************************************************************)

EnhancedIssueSymbolDirectoryMessage ==
    [ marketCenterOriginator                  : Sample(1),
      subMarketCenterId                       : Sample(1),
      sipTimestamp                            : Sample(8),
      timestamp1                              : Sample(8),
      participantToken                        : Sample(8),
      symbol                                  : Sample(11),
      oldSymbol                               : Sample(11),
      issueName                               : Sample(30),
      issueType                               : Sample(1),
      issueSubtype                            : Sample(2),
      marketTier                              : Sample(1),
      authenticity                            : Sample(1),
      shortSaleThresholdIndicator             : Sample(1),
      roundLotSize                            : Sample(2),
      financialStatusIndicator                : Sample(1),
      etpIndicator                            : Sample(1),
      newIssueIndicator                       : Sample(1),
      mpiTick                                 : Sample(1),
      tradingState                            : Sample(1),
      haltReason                              : Sample(6),
      regShoAction                            : Sample(1),
      consolidatedPriorDayClosePrice          : Sample(8),
      listingMarketOfficialPriorDayClosePrice : Sample(8) ]

EncodeEnhancedIssueSymbolDirectoryMessage(message) ==
    message.marketCenterOriginator
        \o message.subMarketCenterId
        \o message.sipTimestamp
        \o message.timestamp1
        \o message.participantToken
        \o message.symbol
        \o message.oldSymbol
        \o message.issueName
        \o message.issueType
        \o message.issueSubtype
        \o message.marketTier
        \o message.authenticity
        \o message.shortSaleThresholdIndicator
        \o message.roundLotSize
        \o message.financialStatusIndicator
        \o message.etpIndicator
        \o message.newIssueIndicator
        \o message.mpiTick
        \o message.tradingState
        \o message.haltReason
        \o message.regShoAction
        \o message.consolidatedPriorDayClosePrice
        \o message.listingMarketOfficialPriorDayClosePrice

DecodeEnhancedIssueSymbolDirectoryMessage(bytes) ==
    LET marketCenterOriginator == ReadBytes(bytes, 1) IN IF ~marketCenterOriginator.ok THEN Fail ELSE
    LET subMarketCenterId == ReadBytes(marketCenterOriginator.rest, 1) IN IF ~subMarketCenterId.ok THEN Fail ELSE
    LET sipTimestamp == ReadBytes(subMarketCenterId.rest, 8) IN IF ~sipTimestamp.ok THEN Fail ELSE
    LET timestamp1 == ReadBytes(sipTimestamp.rest, 8) IN IF ~timestamp1.ok THEN Fail ELSE
    LET participantToken == ReadBytes(timestamp1.rest, 8) IN IF ~participantToken.ok THEN Fail ELSE
    LET symbol == ReadBytes(participantToken.rest, 11) IN IF ~symbol.ok THEN Fail ELSE
    LET oldSymbol == ReadBytes(symbol.rest, 11) IN IF ~oldSymbol.ok THEN Fail ELSE
    LET issueName == ReadBytes(oldSymbol.rest, 30) IN IF ~issueName.ok THEN Fail ELSE
    LET issueType == ReadBytes(issueName.rest, 1) IN IF ~issueType.ok THEN Fail ELSE
    LET issueSubtype == ReadBytes(issueType.rest, 2) IN IF ~issueSubtype.ok THEN Fail ELSE
    LET marketTier == ReadBytes(issueSubtype.rest, 1) IN IF ~marketTier.ok THEN Fail ELSE
    LET authenticity == ReadBytes(marketTier.rest, 1) IN IF ~authenticity.ok THEN Fail ELSE
    LET shortSaleThresholdIndicator == ReadBytes(authenticity.rest, 1) IN IF ~shortSaleThresholdIndicator.ok THEN Fail ELSE
    LET roundLotSize == ReadBytes(shortSaleThresholdIndicator.rest, 2) IN IF ~roundLotSize.ok THEN Fail ELSE
    LET financialStatusIndicator == ReadBytes(roundLotSize.rest, 1) IN IF ~financialStatusIndicator.ok THEN Fail ELSE
    LET etpIndicator == ReadBytes(financialStatusIndicator.rest, 1) IN IF ~etpIndicator.ok THEN Fail ELSE
    LET newIssueIndicator == ReadBytes(etpIndicator.rest, 1) IN IF ~newIssueIndicator.ok THEN Fail ELSE
    LET mpiTick == ReadBytes(newIssueIndicator.rest, 1) IN IF ~mpiTick.ok THEN Fail ELSE
    LET tradingState == ReadBytes(mpiTick.rest, 1) IN IF ~tradingState.ok THEN Fail ELSE
    LET haltReason == ReadBytes(tradingState.rest, 6) IN IF ~haltReason.ok THEN Fail ELSE
    LET regShoAction == ReadBytes(haltReason.rest, 1) IN IF ~regShoAction.ok THEN Fail ELSE
    LET consolidatedPriorDayClosePrice == ReadBytes(regShoAction.rest, 8) IN IF ~consolidatedPriorDayClosePrice.ok THEN Fail ELSE
    LET listingMarketOfficialPriorDayClosePrice == ReadBytes(consolidatedPriorDayClosePrice.rest, 8) IN IF ~listingMarketOfficialPriorDayClosePrice.ok THEN Fail ELSE
    Ok([ marketCenterOriginator                  |-> marketCenterOriginator.value,
         subMarketCenterId                       |-> subMarketCenterId.value,
         sipTimestamp                            |-> sipTimestamp.value,
         timestamp1                              |-> timestamp1.value,
         participantToken                        |-> participantToken.value,
         symbol                                  |-> symbol.value,
         oldSymbol                               |-> oldSymbol.value,
         issueName                               |-> issueName.value,
         issueType                               |-> issueType.value,
         issueSubtype                            |-> issueSubtype.value,
         marketTier                              |-> marketTier.value,
         authenticity                            |-> authenticity.value,
         shortSaleThresholdIndicator             |-> shortSaleThresholdIndicator.value,
         roundLotSize                            |-> roundLotSize.value,
         financialStatusIndicator                |-> financialStatusIndicator.value,
         etpIndicator                            |-> etpIndicator.value,
         newIssueIndicator                       |-> newIssueIndicator.value,
         mpiTick                                 |-> mpiTick.value,
         tradingState                            |-> tradingState.value,
         haltReason                              |-> haltReason.value,
         regShoAction                            |-> regShoAction.value,
         consolidatedPriorDayClosePrice          |-> consolidatedPriorDayClosePrice.value,
         listingMarketOfficialPriorDayClosePrice |-> listingMarketOfficialPriorDayClosePrice.value ], listingMarketOfficialPriorDayClosePrice.rest)

ZeroEnhancedIssueSymbolDirectoryMessage ==
    [ marketCenterOriginator                  |-> [i \in 1 .. 1 |-> 0],
      subMarketCenterId                       |-> [i \in 1 .. 1 |-> 0],
      sipTimestamp                            |-> [i \in 1 .. 8 |-> 0],
      timestamp1                              |-> [i \in 1 .. 8 |-> 0],
      participantToken                        |-> [i \in 1 .. 8 |-> 0],
      symbol                                  |-> [i \in 1 .. 11 |-> 0],
      oldSymbol                               |-> [i \in 1 .. 11 |-> 0],
      issueName                               |-> [i \in 1 .. 30 |-> 0],
      issueType                               |-> [i \in 1 .. 1 |-> 0],
      issueSubtype                            |-> [i \in 1 .. 2 |-> 0],
      marketTier                              |-> [i \in 1 .. 1 |-> 0],
      authenticity                            |-> [i \in 1 .. 1 |-> 0],
      shortSaleThresholdIndicator             |-> [i \in 1 .. 1 |-> 0],
      roundLotSize                            |-> [i \in 1 .. 2 |-> 0],
      financialStatusIndicator                |-> [i \in 1 .. 1 |-> 0],
      etpIndicator                            |-> [i \in 1 .. 1 |-> 0],
      newIssueIndicator                       |-> [i \in 1 .. 1 |-> 0],
      mpiTick                                 |-> [i \in 1 .. 1 |-> 0],
      tradingState                            |-> [i \in 1 .. 1 |-> 0],
      haltReason                              |-> [i \in 1 .. 6 |-> 0],
      regShoAction                            |-> [i \in 1 .. 1 |-> 0],
      consolidatedPriorDayClosePrice          |-> [i \in 1 .. 8 |-> 0],
      listingMarketOfficialPriorDayClosePrice |-> [i \in 1 .. 8 |-> 0] ]

(* Enhanced Issue Symbol Directory Message at zero, then each field in turn at the values it is checked at *)
CheckedEnhancedIssueSymbolDirectoryMessage ==
    { ZeroEnhancedIssueSymbolDirectoryMessage }
        \cup { [ZeroEnhancedIssueSymbolDirectoryMessage EXCEPT !.marketCenterOriginator = one] : one \in Sample(1) }
        \cup { [ZeroEnhancedIssueSymbolDirectoryMessage EXCEPT !.subMarketCenterId = one] : one \in Sample(1) }
        \cup { [ZeroEnhancedIssueSymbolDirectoryMessage EXCEPT !.sipTimestamp = one] : one \in Sample(8) }
        \cup { [ZeroEnhancedIssueSymbolDirectoryMessage EXCEPT !.timestamp1 = one] : one \in Sample(8) }
        \cup { [ZeroEnhancedIssueSymbolDirectoryMessage EXCEPT !.participantToken = one] : one \in Sample(8) }
        \cup { [ZeroEnhancedIssueSymbolDirectoryMessage EXCEPT !.symbol = one] : one \in Sample(11) }
        \cup { [ZeroEnhancedIssueSymbolDirectoryMessage EXCEPT !.oldSymbol = one] : one \in Sample(11) }
        \cup { [ZeroEnhancedIssueSymbolDirectoryMessage EXCEPT !.issueName = one] : one \in Sample(30) }
        \cup { [ZeroEnhancedIssueSymbolDirectoryMessage EXCEPT !.issueType = one] : one \in Sample(1) }
        \cup { [ZeroEnhancedIssueSymbolDirectoryMessage EXCEPT !.issueSubtype = one] : one \in Sample(2) }
        \cup { [ZeroEnhancedIssueSymbolDirectoryMessage EXCEPT !.marketTier = one] : one \in Sample(1) }
        \cup { [ZeroEnhancedIssueSymbolDirectoryMessage EXCEPT !.authenticity = one] : one \in Sample(1) }
        \cup { [ZeroEnhancedIssueSymbolDirectoryMessage EXCEPT !.shortSaleThresholdIndicator = one] : one \in Sample(1) }
        \cup { [ZeroEnhancedIssueSymbolDirectoryMessage EXCEPT !.roundLotSize = one] : one \in Sample(2) }
        \cup { [ZeroEnhancedIssueSymbolDirectoryMessage EXCEPT !.financialStatusIndicator = one] : one \in Sample(1) }
        \cup { [ZeroEnhancedIssueSymbolDirectoryMessage EXCEPT !.etpIndicator = one] : one \in Sample(1) }
        \cup { [ZeroEnhancedIssueSymbolDirectoryMessage EXCEPT !.newIssueIndicator = one] : one \in Sample(1) }
        \cup { [ZeroEnhancedIssueSymbolDirectoryMessage EXCEPT !.mpiTick = one] : one \in Sample(1) }
        \cup { [ZeroEnhancedIssueSymbolDirectoryMessage EXCEPT !.tradingState = one] : one \in Sample(1) }
        \cup { [ZeroEnhancedIssueSymbolDirectoryMessage EXCEPT !.haltReason = one] : one \in Sample(6) }
        \cup { [ZeroEnhancedIssueSymbolDirectoryMessage EXCEPT !.regShoAction = one] : one \in Sample(1) }
        \cup { [ZeroEnhancedIssueSymbolDirectoryMessage EXCEPT !.consolidatedPriorDayClosePrice = one] : one \in Sample(8) }
        \cup { [ZeroEnhancedIssueSymbolDirectoryMessage EXCEPT !.listingMarketOfficialPriorDayClosePrice = one] : one \in Sample(8) }

(***************************************************************************)
(* Reg Sho Short Sale Price Test Restricted Indicator Message: 38 bytes    *)
(***************************************************************************)

RegShoShortSalePriceTestRestrictedIndicatorMessage ==
    [ marketCenterOriginator : Sample(1),
      subMarketCenterId      : Sample(1),
      sipTimestamp           : Sample(8),
      timestamp1             : Sample(8),
      participantToken       : Sample(8),
      symbol                 : Sample(11),
      regShoAction           : Sample(1) ]

EncodeRegShoShortSalePriceTestRestrictedIndicatorMessage(message) ==
    message.marketCenterOriginator
        \o message.subMarketCenterId
        \o message.sipTimestamp
        \o message.timestamp1
        \o message.participantToken
        \o message.symbol
        \o message.regShoAction

DecodeRegShoShortSalePriceTestRestrictedIndicatorMessage(bytes) ==
    LET marketCenterOriginator == ReadBytes(bytes, 1) IN IF ~marketCenterOriginator.ok THEN Fail ELSE
    LET subMarketCenterId == ReadBytes(marketCenterOriginator.rest, 1) IN IF ~subMarketCenterId.ok THEN Fail ELSE
    LET sipTimestamp == ReadBytes(subMarketCenterId.rest, 8) IN IF ~sipTimestamp.ok THEN Fail ELSE
    LET timestamp1 == ReadBytes(sipTimestamp.rest, 8) IN IF ~timestamp1.ok THEN Fail ELSE
    LET participantToken == ReadBytes(timestamp1.rest, 8) IN IF ~participantToken.ok THEN Fail ELSE
    LET symbol == ReadBytes(participantToken.rest, 11) IN IF ~symbol.ok THEN Fail ELSE
    LET regShoAction == ReadBytes(symbol.rest, 1) IN IF ~regShoAction.ok THEN Fail ELSE
    Ok([ marketCenterOriginator |-> marketCenterOriginator.value,
         subMarketCenterId      |-> subMarketCenterId.value,
         sipTimestamp           |-> sipTimestamp.value,
         timestamp1             |-> timestamp1.value,
         participantToken       |-> participantToken.value,
         symbol                 |-> symbol.value,
         regShoAction           |-> regShoAction.value ], regShoAction.rest)

ZeroRegShoShortSalePriceTestRestrictedIndicatorMessage ==
    [ marketCenterOriginator |-> [i \in 1 .. 1 |-> 0],
      subMarketCenterId      |-> [i \in 1 .. 1 |-> 0],
      sipTimestamp           |-> [i \in 1 .. 8 |-> 0],
      timestamp1             |-> [i \in 1 .. 8 |-> 0],
      participantToken       |-> [i \in 1 .. 8 |-> 0],
      symbol                 |-> [i \in 1 .. 11 |-> 0],
      regShoAction           |-> [i \in 1 .. 1 |-> 0] ]

(* Reg Sho Short Sale Price Test Restricted Indicator Message at zero, then each field in turn at the values it is checked at *)
CheckedRegShoShortSalePriceTestRestrictedIndicatorMessage ==
    { ZeroRegShoShortSalePriceTestRestrictedIndicatorMessage }
        \cup { [ZeroRegShoShortSalePriceTestRestrictedIndicatorMessage EXCEPT !.marketCenterOriginator = one] : one \in Sample(1) }
        \cup { [ZeroRegShoShortSalePriceTestRestrictedIndicatorMessage EXCEPT !.subMarketCenterId = one] : one \in Sample(1) }
        \cup { [ZeroRegShoShortSalePriceTestRestrictedIndicatorMessage EXCEPT !.sipTimestamp = one] : one \in Sample(8) }
        \cup { [ZeroRegShoShortSalePriceTestRestrictedIndicatorMessage EXCEPT !.timestamp1 = one] : one \in Sample(8) }
        \cup { [ZeroRegShoShortSalePriceTestRestrictedIndicatorMessage EXCEPT !.participantToken = one] : one \in Sample(8) }
        \cup { [ZeroRegShoShortSalePriceTestRestrictedIndicatorMessage EXCEPT !.symbol = one] : one \in Sample(11) }
        \cup { [ZeroRegShoShortSalePriceTestRestrictedIndicatorMessage EXCEPT !.regShoAction = one] : one \in Sample(1) }

(***************************************************************************)
(* Cross Sro Trading Action Message: 56 bytes                              *)
(***************************************************************************)

CrossSroTradingActionMessage ==
    [ marketCenterOriginator      : Sample(1),
      subMarketCenterId           : Sample(1),
      sipTimestamp                : Sample(8),
      timestamp1                  : Sample(8),
      participantToken            : Sample(8),
      symbol                      : Sample(11),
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
        \o message.symbol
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
    LET symbol == ReadBytes(participantToken.rest, 11) IN IF ~symbol.ok THEN Fail ELSE
    LET tradingActionCode == ReadBytes(symbol.rest, 1) IN IF ~tradingActionCode.ok THEN Fail ELSE
    LET tradingActionSequenceNumber == ReadBytes(tradingActionCode.rest, 4) IN IF ~tradingActionSequenceNumber.ok THEN Fail ELSE
    LET actionTime == ReadBytes(tradingActionSequenceNumber.rest, 8) IN IF ~actionTime.ok THEN Fail ELSE
    LET reasonForTheTradingAction == ReadBytes(actionTime.rest, 6) IN IF ~reasonForTheTradingAction.ok THEN Fail ELSE
    Ok([ marketCenterOriginator      |-> marketCenterOriginator.value,
         subMarketCenterId           |-> subMarketCenterId.value,
         sipTimestamp                |-> sipTimestamp.value,
         timestamp1                  |-> timestamp1.value,
         participantToken            |-> participantToken.value,
         symbol                      |-> symbol.value,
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
      symbol                      |-> [i \in 1 .. 11 |-> 0],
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
        \cup { [ZeroCrossSroTradingActionMessage EXCEPT !.symbol = one] : one \in Sample(11) }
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
      symbol                 : Sample(11),
      tradingActionCode      : Sample(1),
      actionTime             : Sample(8),
      marketCenterIdentifier : Sample(1) ]

EncodeMarketCenterTradingActionMessage(message) ==
    message.marketCenterOriginator
        \o message.subMarketCenterId
        \o message.sipTimestamp
        \o message.timestamp1
        \o message.participantToken
        \o message.symbol
        \o message.tradingActionCode
        \o message.actionTime
        \o message.marketCenterIdentifier

DecodeMarketCenterTradingActionMessage(bytes) ==
    LET marketCenterOriginator == ReadBytes(bytes, 1) IN IF ~marketCenterOriginator.ok THEN Fail ELSE
    LET subMarketCenterId == ReadBytes(marketCenterOriginator.rest, 1) IN IF ~subMarketCenterId.ok THEN Fail ELSE
    LET sipTimestamp == ReadBytes(subMarketCenterId.rest, 8) IN IF ~sipTimestamp.ok THEN Fail ELSE
    LET timestamp1 == ReadBytes(sipTimestamp.rest, 8) IN IF ~timestamp1.ok THEN Fail ELSE
    LET participantToken == ReadBytes(timestamp1.rest, 8) IN IF ~participantToken.ok THEN Fail ELSE
    LET symbol == ReadBytes(participantToken.rest, 11) IN IF ~symbol.ok THEN Fail ELSE
    LET tradingActionCode == ReadBytes(symbol.rest, 1) IN IF ~tradingActionCode.ok THEN Fail ELSE
    LET actionTime == ReadBytes(tradingActionCode.rest, 8) IN IF ~actionTime.ok THEN Fail ELSE
    LET marketCenterIdentifier == ReadBytes(actionTime.rest, 1) IN IF ~marketCenterIdentifier.ok THEN Fail ELSE
    Ok([ marketCenterOriginator |-> marketCenterOriginator.value,
         subMarketCenterId      |-> subMarketCenterId.value,
         sipTimestamp           |-> sipTimestamp.value,
         timestamp1             |-> timestamp1.value,
         participantToken       |-> participantToken.value,
         symbol                 |-> symbol.value,
         tradingActionCode      |-> tradingActionCode.value,
         actionTime             |-> actionTime.value,
         marketCenterIdentifier |-> marketCenterIdentifier.value ], marketCenterIdentifier.rest)

ZeroMarketCenterTradingActionMessage ==
    [ marketCenterOriginator |-> [i \in 1 .. 1 |-> 0],
      subMarketCenterId      |-> [i \in 1 .. 1 |-> 0],
      sipTimestamp           |-> [i \in 1 .. 8 |-> 0],
      timestamp1             |-> [i \in 1 .. 8 |-> 0],
      participantToken       |-> [i \in 1 .. 8 |-> 0],
      symbol                 |-> [i \in 1 .. 11 |-> 0],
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
        \cup { [ZeroMarketCenterTradingActionMessage EXCEPT !.symbol = one] : one \in Sample(11) }
        \cup { [ZeroMarketCenterTradingActionMessage EXCEPT !.tradingActionCode = one] : one \in Sample(1) }
        \cup { [ZeroMarketCenterTradingActionMessage EXCEPT !.actionTime = one] : one \in Sample(8) }
        \cup { [ZeroMarketCenterTradingActionMessage EXCEPT !.marketCenterIdentifier = one] : one \in Sample(1) }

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
(* Limit Up Limit Down Price Band Message: 62 bytes                        *)
(***************************************************************************)

LimitUpLimitDownPriceBandMessage ==
    [ marketCenterOriginator     : Sample(1),
      subMarketCenterId          : Sample(1),
      sipTimestamp               : Sample(8),
      timestamp1                 : Sample(8),
      participantToken           : Sample(8),
      symbol                     : Sample(11),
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
        \o message.symbol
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
    LET symbol == ReadBytes(participantToken.rest, 11) IN IF ~symbol.ok THEN Fail ELSE
    LET luldPriceBandIndicator == ReadBytes(symbol.rest, 1) IN IF ~luldPriceBandIndicator.ok THEN Fail ELSE
    LET luldPriceBandEffectiveTime == ReadBytes(luldPriceBandIndicator.rest, 8) IN IF ~luldPriceBandEffectiveTime.ok THEN Fail ELSE
    LET limitDownPrice == ReadBytes(luldPriceBandEffectiveTime.rest, 8) IN IF ~limitDownPrice.ok THEN Fail ELSE
    LET limitUpPrice == ReadBytes(limitDownPrice.rest, 8) IN IF ~limitUpPrice.ok THEN Fail ELSE
    Ok([ marketCenterOriginator     |-> marketCenterOriginator.value,
         subMarketCenterId          |-> subMarketCenterId.value,
         sipTimestamp               |-> sipTimestamp.value,
         timestamp1                 |-> timestamp1.value,
         participantToken           |-> participantToken.value,
         symbol                     |-> symbol.value,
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
      symbol                     |-> [i \in 1 .. 11 |-> 0],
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
        \cup { [ZeroLimitUpLimitDownPriceBandMessage EXCEPT !.symbol = one] : one \in Sample(11) }
        \cup { [ZeroLimitUpLimitDownPriceBandMessage EXCEPT !.luldPriceBandIndicator = one] : one \in Sample(1) }
        \cup { [ZeroLimitUpLimitDownPriceBandMessage EXCEPT !.luldPriceBandEffectiveTime = one] : one \in Sample(8) }
        \cup { [ZeroLimitUpLimitDownPriceBandMessage EXCEPT !.limitDownPrice = one] : one \in Sample(8) }
        \cup { [ZeroLimitUpLimitDownPriceBandMessage EXCEPT !.limitUpPrice = one] : one \in Sample(8) }

(***************************************************************************)
(* Auction Collar Message: 66 bytes                                        *)
(***************************************************************************)

AuctionCollarMessage ==
    [ marketCenterOriginator      : Sample(1),
      subMarketCenterId           : Sample(1),
      sipTimestamp                : Sample(8),
      timestamp1                  : Sample(8),
      participantToken            : Sample(8),
      symbol                      : Sample(11),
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
        \o message.symbol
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
    LET symbol == ReadBytes(participantToken.rest, 11) IN IF ~symbol.ok THEN Fail ELSE
    LET tradingActionSequenceNumber == ReadBytes(symbol.rest, 4) IN IF ~tradingActionSequenceNumber.ok THEN Fail ELSE
    LET collarReferencePrice == ReadBytes(tradingActionSequenceNumber.rest, 8) IN IF ~collarReferencePrice.ok THEN Fail ELSE
    LET collarUpPrice == ReadBytes(collarReferencePrice.rest, 8) IN IF ~collarUpPrice.ok THEN Fail ELSE
    LET collarDownPrice == ReadBytes(collarUpPrice.rest, 8) IN IF ~collarDownPrice.ok THEN Fail ELSE
    LET collarExtensionIndicator == ReadBytes(collarDownPrice.rest, 1) IN IF ~collarExtensionIndicator.ok THEN Fail ELSE
    Ok([ marketCenterOriginator      |-> marketCenterOriginator.value,
         subMarketCenterId           |-> subMarketCenterId.value,
         sipTimestamp                |-> sipTimestamp.value,
         timestamp1                  |-> timestamp1.value,
         participantToken            |-> participantToken.value,
         symbol                      |-> symbol.value,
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
      symbol                      |-> [i \in 1 .. 11 |-> 0],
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
        \cup { [ZeroAuctionCollarMessage EXCEPT !.symbol = one] : one \in Sample(11) }
        \cup { [ZeroAuctionCollarMessage EXCEPT !.tradingActionSequenceNumber = one] : one \in Sample(4) }
        \cup { [ZeroAuctionCollarMessage EXCEPT !.collarReferencePrice = one] : one \in Sample(8) }
        \cup { [ZeroAuctionCollarMessage EXCEPT !.collarUpPrice = one] : one \in Sample(8) }
        \cup { [ZeroAuctionCollarMessage EXCEPT !.collarDownPrice = one] : one \in Sample(8) }
        \cup { [ZeroAuctionCollarMessage EXCEPT !.collarExtensionIndicator = one] : one \in Sample(1) }

(***************************************************************************)
(* Snapshot Sequence Message: 34 bytes                                     *)
(***************************************************************************)

SnapshotSequenceMessage ==
    [ marketCenterOriginator : Sample(1),
      subMarketCenterId      : Sample(1),
      sipTimestamp           : Sample(8),
      timestamp1             : Sample(8),
      participantToken       : Sample(8),
      sequenceNumber         : Sample(8) ]

EncodeSnapshotSequenceMessage(message) ==
    message.marketCenterOriginator
        \o message.subMarketCenterId
        \o message.sipTimestamp
        \o message.timestamp1
        \o message.participantToken
        \o message.sequenceNumber

DecodeSnapshotSequenceMessage(bytes) ==
    LET marketCenterOriginator == ReadBytes(bytes, 1) IN IF ~marketCenterOriginator.ok THEN Fail ELSE
    LET subMarketCenterId == ReadBytes(marketCenterOriginator.rest, 1) IN IF ~subMarketCenterId.ok THEN Fail ELSE
    LET sipTimestamp == ReadBytes(subMarketCenterId.rest, 8) IN IF ~sipTimestamp.ok THEN Fail ELSE
    LET timestamp1 == ReadBytes(sipTimestamp.rest, 8) IN IF ~timestamp1.ok THEN Fail ELSE
    LET participantToken == ReadBytes(timestamp1.rest, 8) IN IF ~participantToken.ok THEN Fail ELSE
    LET sequenceNumber == ReadBytes(participantToken.rest, 8) IN IF ~sequenceNumber.ok THEN Fail ELSE
    Ok([ marketCenterOriginator |-> marketCenterOriginator.value,
         subMarketCenterId      |-> subMarketCenterId.value,
         sipTimestamp           |-> sipTimestamp.value,
         timestamp1             |-> timestamp1.value,
         participantToken       |-> participantToken.value,
         sequenceNumber         |-> sequenceNumber.value ], sequenceNumber.rest)

ZeroSnapshotSequenceMessage ==
    [ marketCenterOriginator |-> [i \in 1 .. 1 |-> 0],
      subMarketCenterId      |-> [i \in 1 .. 1 |-> 0],
      sipTimestamp           |-> [i \in 1 .. 8 |-> 0],
      timestamp1             |-> [i \in 1 .. 8 |-> 0],
      participantToken       |-> [i \in 1 .. 8 |-> 0],
      sequenceNumber         |-> [i \in 1 .. 8 |-> 0] ]

(* Snapshot Sequence Message at zero, then each field in turn at the values it is checked at *)
CheckedSnapshotSequenceMessage ==
    { ZeroSnapshotSequenceMessage }
        \cup { [ZeroSnapshotSequenceMessage EXCEPT !.marketCenterOriginator = one] : one \in Sample(1) }
        \cup { [ZeroSnapshotSequenceMessage EXCEPT !.subMarketCenterId = one] : one \in Sample(1) }
        \cup { [ZeroSnapshotSequenceMessage EXCEPT !.sipTimestamp = one] : one \in Sample(8) }
        \cup { [ZeroSnapshotSequenceMessage EXCEPT !.timestamp1 = one] : one \in Sample(8) }
        \cup { [ZeroSnapshotSequenceMessage EXCEPT !.participantToken = one] : one \in Sample(8) }
        \cup { [ZeroSnapshotSequenceMessage EXCEPT !.sequenceNumber = one] : one \in Sample(8) }

(***************************************************************************)
(* Administrative Message Payload, selected by Administrative Message Type *)
(***************************************************************************)

IssueSymbolDirectoryMessageCode == 66  \* "B"
EnhancedIssueSymbolDirectoryMessageCode == 70  \* "F"
RegShoShortSalePriceTestRestrictedIndicatorMessageCode == 86  \* "V"
CrossSroTradingActionMessageCode == 72  \* "H"
MarketCenterTradingActionMessageCode == 75  \* "K"
MarketWideCircuitBreakerDeclineLevelMessageCode == 67  \* "C"
LimitUpLimitDownPriceBandMessageCode == 80  \* "P"
AuctionCollarMessageCode == 69  \* "E"
SnapshotSequenceMessageCode == 83  \* "S"

AdministrativeMessagePayload ==
    [ tag : {IssueSymbolDirectoryMessageCode}, body : IssueSymbolDirectoryMessage ]
        \cup [ tag : {EnhancedIssueSymbolDirectoryMessageCode}, body : EnhancedIssueSymbolDirectoryMessage ]
        \cup [ tag : {RegShoShortSalePriceTestRestrictedIndicatorMessageCode}, body : RegShoShortSalePriceTestRestrictedIndicatorMessage ]
        \cup [ tag : {CrossSroTradingActionMessageCode}, body : CrossSroTradingActionMessage ]
        \cup [ tag : {MarketCenterTradingActionMessageCode}, body : MarketCenterTradingActionMessage ]
        \cup [ tag : {MarketWideCircuitBreakerDeclineLevelMessageCode}, body : MarketWideCircuitBreakerDeclineLevelMessage ]
        \cup [ tag : {LimitUpLimitDownPriceBandMessageCode}, body : LimitUpLimitDownPriceBandMessage ]
        \cup [ tag : {AuctionCollarMessageCode}, body : AuctionCollarMessage ]
        \cup [ tag : {SnapshotSequenceMessageCode}, body : SnapshotSequenceMessage ]

EncodeAdministrativeMessagePayload(message) ==
    CASE message.tag = IssueSymbolDirectoryMessageCode -> EncodeIssueSymbolDirectoryMessage(message.body)
      [] message.tag = EnhancedIssueSymbolDirectoryMessageCode -> EncodeEnhancedIssueSymbolDirectoryMessage(message.body)
      [] message.tag = RegShoShortSalePriceTestRestrictedIndicatorMessageCode -> EncodeRegShoShortSalePriceTestRestrictedIndicatorMessage(message.body)
      [] message.tag = CrossSroTradingActionMessageCode -> EncodeCrossSroTradingActionMessage(message.body)
      [] message.tag = MarketCenterTradingActionMessageCode -> EncodeMarketCenterTradingActionMessage(message.body)
      [] message.tag = MarketWideCircuitBreakerDeclineLevelMessageCode -> EncodeMarketWideCircuitBreakerDeclineLevelMessage(message.body)
      [] message.tag = LimitUpLimitDownPriceBandMessageCode -> EncodeLimitUpLimitDownPriceBandMessage(message.body)
      [] message.tag = AuctionCollarMessageCode -> EncodeAuctionCollarMessage(message.body)
      [] message.tag = SnapshotSequenceMessageCode -> EncodeSnapshotSequenceMessage(message.body)

DecodeAdministrativeMessagePayload(tag, bytes) ==
    LET read ==
            CASE tag = IssueSymbolDirectoryMessageCode -> DecodeIssueSymbolDirectoryMessage(bytes)
              [] tag = EnhancedIssueSymbolDirectoryMessageCode -> DecodeEnhancedIssueSymbolDirectoryMessage(bytes)
              [] tag = RegShoShortSalePriceTestRestrictedIndicatorMessageCode -> DecodeRegShoShortSalePriceTestRestrictedIndicatorMessage(bytes)
              [] tag = CrossSroTradingActionMessageCode -> DecodeCrossSroTradingActionMessage(bytes)
              [] tag = MarketCenterTradingActionMessageCode -> DecodeMarketCenterTradingActionMessage(bytes)
              [] tag = MarketWideCircuitBreakerDeclineLevelMessageCode -> DecodeMarketWideCircuitBreakerDeclineLevelMessage(bytes)
              [] tag = LimitUpLimitDownPriceBandMessageCode -> DecodeLimitUpLimitDownPriceBandMessage(bytes)
              [] tag = AuctionCollarMessageCode -> DecodeAuctionCollarMessage(bytes)
              [] tag = SnapshotSequenceMessageCode -> DecodeSnapshotSequenceMessage(bytes)
              [] OTHER -> Fail
    IN  IF ~read.ok THEN Fail ELSE Ok([tag |-> tag, body |-> read.value], read.rest)

ZeroAdministrativeMessagePayload == [tag |-> IssueSymbolDirectoryMessageCode, body |-> ZeroIssueSymbolDirectoryMessage]

(* Each Administrative Message Payload in turn, at the values the message it names is checked at *)
CheckedAdministrativeMessagePayload ==
    { [tag |-> IssueSymbolDirectoryMessageCode, body |-> one] : one \in CheckedIssueSymbolDirectoryMessage }
        \cup { [tag |-> EnhancedIssueSymbolDirectoryMessageCode, body |-> one] : one \in CheckedEnhancedIssueSymbolDirectoryMessage }
        \cup { [tag |-> RegShoShortSalePriceTestRestrictedIndicatorMessageCode, body |-> one] : one \in CheckedRegShoShortSalePriceTestRestrictedIndicatorMessage }
        \cup { [tag |-> CrossSroTradingActionMessageCode, body |-> one] : one \in CheckedCrossSroTradingActionMessage }
        \cup { [tag |-> MarketCenterTradingActionMessageCode, body |-> one] : one \in CheckedMarketCenterTradingActionMessage }
        \cup { [tag |-> MarketWideCircuitBreakerDeclineLevelMessageCode, body |-> one] : one \in CheckedMarketWideCircuitBreakerDeclineLevelMessage }
        \cup { [tag |-> LimitUpLimitDownPriceBandMessageCode, body |-> one] : one \in CheckedLimitUpLimitDownPriceBandMessage }
        \cup { [tag |-> AuctionCollarMessageCode, body |-> one] : one \in CheckedAuctionCollarMessage }
        \cup { [tag |-> SnapshotSequenceMessageCode, body |-> one] : one \in CheckedSnapshotSequenceMessage }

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
(* Control Message Payload, selected by Control Message Type               *)
(***************************************************************************)

StartOfDayMessageCode == 73  \* "I"
MarketSessionOpenMessageCode == 79  \* "O"
MarketSessionCloseMessageCode == 67  \* "C"
EndOfDayMessageCode == 74  \* "J"
EndOfTransmissionsMessageCode == 90  \* "Z"

ControlMessagePayload ==
    [ tag : {StartOfDayMessageCode}, body : StartOfDayMessage ]
        \cup [ tag : {MarketSessionOpenMessageCode}, body : MarketSessionOpenMessage ]
        \cup [ tag : {MarketSessionCloseMessageCode}, body : MarketSessionCloseMessage ]
        \cup [ tag : {EndOfDayMessageCode}, body : EndOfDayMessage ]
        \cup [ tag : {EndOfTransmissionsMessageCode}, body : EndOfTransmissionsMessage ]

EncodeControlMessagePayload(message) ==
    CASE message.tag = StartOfDayMessageCode -> EncodeStartOfDayMessage(message.body)
      [] message.tag = MarketSessionOpenMessageCode -> EncodeMarketSessionOpenMessage(message.body)
      [] message.tag = MarketSessionCloseMessageCode -> EncodeMarketSessionCloseMessage(message.body)
      [] message.tag = EndOfDayMessageCode -> EncodeEndOfDayMessage(message.body)
      [] message.tag = EndOfTransmissionsMessageCode -> EncodeEndOfTransmissionsMessage(message.body)

DecodeControlMessagePayload(tag, bytes) ==
    LET read ==
            CASE tag = StartOfDayMessageCode -> DecodeStartOfDayMessage(bytes)
              [] tag = MarketSessionOpenMessageCode -> DecodeMarketSessionOpenMessage(bytes)
              [] tag = MarketSessionCloseMessageCode -> DecodeMarketSessionCloseMessage(bytes)
              [] tag = EndOfDayMessageCode -> DecodeEndOfDayMessage(bytes)
              [] tag = EndOfTransmissionsMessageCode -> DecodeEndOfTransmissionsMessage(bytes)
              [] OTHER -> Fail
    IN  IF ~read.ok THEN Fail ELSE Ok([tag |-> tag, body |-> read.value], read.rest)

ZeroControlMessagePayload == [tag |-> StartOfDayMessageCode, body |-> ZeroStartOfDayMessage]

(* Each Control Message Payload in turn, at the values the message it names is checked at *)
CheckedControlMessagePayload ==
    { [tag |-> StartOfDayMessageCode, body |-> one] : one \in CheckedStartOfDayMessage }
        \cup { [tag |-> MarketSessionOpenMessageCode, body |-> one] : one \in CheckedMarketSessionOpenMessage }
        \cup { [tag |-> MarketSessionCloseMessageCode, body |-> one] : one \in CheckedMarketSessionCloseMessage }
        \cup { [tag |-> EndOfDayMessageCode, body |-> one] : one \in CheckedEndOfDayMessage }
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
(* National Bbo Appendage Long Form: 27 bytes                              *)
(***************************************************************************)

NationalBboAppendageLongForm ==
    [ nbboQuoteCondition          : Sample(1),
      nationalBestBidMarketCenter : Sample(1),
      nationalBestBidPrice        : Sample(8),
      nationalBestBidSize         : Sample(4),
      nationalBestAskMarketCenter : Sample(1),
      nationalBestAskPrice        : Sample(8),
      nationalBestAskSize         : Sample(4) ]

EncodeNationalBboAppendageLongForm(message) ==
    message.nbboQuoteCondition
        \o message.nationalBestBidMarketCenter
        \o message.nationalBestBidPrice
        \o message.nationalBestBidSize
        \o message.nationalBestAskMarketCenter
        \o message.nationalBestAskPrice
        \o message.nationalBestAskSize

DecodeNationalBboAppendageLongForm(bytes) ==
    LET nbboQuoteCondition == ReadBytes(bytes, 1) IN IF ~nbboQuoteCondition.ok THEN Fail ELSE
    LET nationalBestBidMarketCenter == ReadBytes(nbboQuoteCondition.rest, 1) IN IF ~nationalBestBidMarketCenter.ok THEN Fail ELSE
    LET nationalBestBidPrice == ReadBytes(nationalBestBidMarketCenter.rest, 8) IN IF ~nationalBestBidPrice.ok THEN Fail ELSE
    LET nationalBestBidSize == ReadBytes(nationalBestBidPrice.rest, 4) IN IF ~nationalBestBidSize.ok THEN Fail ELSE
    LET nationalBestAskMarketCenter == ReadBytes(nationalBestBidSize.rest, 1) IN IF ~nationalBestAskMarketCenter.ok THEN Fail ELSE
    LET nationalBestAskPrice == ReadBytes(nationalBestAskMarketCenter.rest, 8) IN IF ~nationalBestAskPrice.ok THEN Fail ELSE
    LET nationalBestAskSize == ReadBytes(nationalBestAskPrice.rest, 4) IN IF ~nationalBestAskSize.ok THEN Fail ELSE
    Ok([ nbboQuoteCondition          |-> nbboQuoteCondition.value,
         nationalBestBidMarketCenter |-> nationalBestBidMarketCenter.value,
         nationalBestBidPrice        |-> nationalBestBidPrice.value,
         nationalBestBidSize         |-> nationalBestBidSize.value,
         nationalBestAskMarketCenter |-> nationalBestAskMarketCenter.value,
         nationalBestAskPrice        |-> nationalBestAskPrice.value,
         nationalBestAskSize         |-> nationalBestAskSize.value ], nationalBestAskSize.rest)

ZeroNationalBboAppendageLongForm ==
    [ nbboQuoteCondition          |-> [i \in 1 .. 1 |-> 0],
      nationalBestBidMarketCenter |-> [i \in 1 .. 1 |-> 0],
      nationalBestBidPrice        |-> [i \in 1 .. 8 |-> 0],
      nationalBestBidSize         |-> [i \in 1 .. 4 |-> 0],
      nationalBestAskMarketCenter |-> [i \in 1 .. 1 |-> 0],
      nationalBestAskPrice        |-> [i \in 1 .. 8 |-> 0],
      nationalBestAskSize         |-> [i \in 1 .. 4 |-> 0] ]

(* National Bbo Appendage Long Form at zero, then each field in turn at the values it is checked at *)
CheckedNationalBboAppendageLongForm ==
    { ZeroNationalBboAppendageLongForm }
        \cup { [ZeroNationalBboAppendageLongForm EXCEPT !.nbboQuoteCondition = one] : one \in Sample(1) }
        \cup { [ZeroNationalBboAppendageLongForm EXCEPT !.nationalBestBidMarketCenter = one] : one \in Sample(1) }
        \cup { [ZeroNationalBboAppendageLongForm EXCEPT !.nationalBestBidPrice = one] : one \in Sample(8) }
        \cup { [ZeroNationalBboAppendageLongForm EXCEPT !.nationalBestBidSize = one] : one \in Sample(4) }
        \cup { [ZeroNationalBboAppendageLongForm EXCEPT !.nationalBestAskMarketCenter = one] : one \in Sample(1) }
        \cup { [ZeroNationalBboAppendageLongForm EXCEPT !.nationalBestAskPrice = one] : one \in Sample(8) }
        \cup { [ZeroNationalBboAppendageLongForm EXCEPT !.nationalBestAskSize = one] : one \in Sample(4) }

(***************************************************************************)
(* What Nbbo Appendage Indicator decides is present                        *)
(***************************************************************************)

NationalBboAppendageLongFormCode == 51  \* "3"
NbboAppendageIndicatorNoneCode == 0  \* 

NbboAppendageIndicatorChoice ==
    [ tag : {NationalBboAppendageLongFormCode}, body : NationalBboAppendageLongForm ]
        \cup [ tag : {NbboAppendageIndicatorNoneCode}, body : {[empty |-> 0]} ]

EncodeNbboAppendageIndicatorChoice(message) ==
    CASE message.tag = NationalBboAppendageLongFormCode -> EncodeNationalBboAppendageLongForm(message.body)
      [] OTHER -> << >>

DecodeNbboAppendageIndicatorChoice(tag, bytes) ==
    LET read ==
            CASE tag = NationalBboAppendageLongFormCode -> DecodeNationalBboAppendageLongForm(bytes)
              [] OTHER -> Ok([empty |-> 0], bytes)
    IN  IF ~read.ok THEN Fail ELSE Ok([tag |-> tag, body |-> read.value], read.rest)

ZeroNbboAppendageIndicatorChoice == [tag |-> NationalBboAppendageLongFormCode, body |-> ZeroNationalBboAppendageLongForm]

(* Each Nbbo Appendage Indicator in turn, at the values the message it names is checked at *)
CheckedNbboAppendageIndicatorChoice ==
    { [tag |-> NationalBboAppendageLongFormCode, body |-> one] : one \in CheckedNationalBboAppendageLongForm }
        \cup { [tag |-> NbboAppendageIndicatorNoneCode, body |-> [empty |-> 0]] }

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
(* Bolo Appendage Mpid Form: 30 bytes                                      *)
(***************************************************************************)

BoloAppendageMpidForm ==
    [ boloBestBidMarketCenter                : Sample(1),
      boloBidPrice                           : Sample(8),
      boloBidSize                            : Sample(2),
      boloBestAskMarketCenter                : Sample(1),
      boloAskPrice                           : Sample(8),
      boloAskSize                            : Sample(2),
      boloBestBidMarketParticipantIdentifier : Sample(4),
      boloBestAskMarketParticipantIdentifier : Sample(4) ]

EncodeBoloAppendageMpidForm(message) ==
    message.boloBestBidMarketCenter
        \o message.boloBidPrice
        \o message.boloBidSize
        \o message.boloBestAskMarketCenter
        \o message.boloAskPrice
        \o message.boloAskSize
        \o message.boloBestBidMarketParticipantIdentifier
        \o message.boloBestAskMarketParticipantIdentifier

DecodeBoloAppendageMpidForm(bytes) ==
    LET boloBestBidMarketCenter == ReadBytes(bytes, 1) IN IF ~boloBestBidMarketCenter.ok THEN Fail ELSE
    LET boloBidPrice == ReadBytes(boloBestBidMarketCenter.rest, 8) IN IF ~boloBidPrice.ok THEN Fail ELSE
    LET boloBidSize == ReadBytes(boloBidPrice.rest, 2) IN IF ~boloBidSize.ok THEN Fail ELSE
    LET boloBestAskMarketCenter == ReadBytes(boloBidSize.rest, 1) IN IF ~boloBestAskMarketCenter.ok THEN Fail ELSE
    LET boloAskPrice == ReadBytes(boloBestAskMarketCenter.rest, 8) IN IF ~boloAskPrice.ok THEN Fail ELSE
    LET boloAskSize == ReadBytes(boloAskPrice.rest, 2) IN IF ~boloAskSize.ok THEN Fail ELSE
    LET boloBestBidMarketParticipantIdentifier == ReadBytes(boloAskSize.rest, 4) IN IF ~boloBestBidMarketParticipantIdentifier.ok THEN Fail ELSE
    LET boloBestAskMarketParticipantIdentifier == ReadBytes(boloBestBidMarketParticipantIdentifier.rest, 4) IN IF ~boloBestAskMarketParticipantIdentifier.ok THEN Fail ELSE
    Ok([ boloBestBidMarketCenter                |-> boloBestBidMarketCenter.value,
         boloBidPrice                           |-> boloBidPrice.value,
         boloBidSize                            |-> boloBidSize.value,
         boloBestAskMarketCenter                |-> boloBestAskMarketCenter.value,
         boloAskPrice                           |-> boloAskPrice.value,
         boloAskSize                            |-> boloAskSize.value,
         boloBestBidMarketParticipantIdentifier |-> boloBestBidMarketParticipantIdentifier.value,
         boloBestAskMarketParticipantIdentifier |-> boloBestAskMarketParticipantIdentifier.value ], boloBestAskMarketParticipantIdentifier.rest)

ZeroBoloAppendageMpidForm ==
    [ boloBestBidMarketCenter                |-> [i \in 1 .. 1 |-> 0],
      boloBidPrice                           |-> [i \in 1 .. 8 |-> 0],
      boloBidSize                            |-> [i \in 1 .. 2 |-> 0],
      boloBestAskMarketCenter                |-> [i \in 1 .. 1 |-> 0],
      boloAskPrice                           |-> [i \in 1 .. 8 |-> 0],
      boloAskSize                            |-> [i \in 1 .. 2 |-> 0],
      boloBestBidMarketParticipantIdentifier |-> [i \in 1 .. 4 |-> 0],
      boloBestAskMarketParticipantIdentifier |-> [i \in 1 .. 4 |-> 0] ]

(* Bolo Appendage Mpid Form at zero, then each field in turn at the values it is checked at *)
CheckedBoloAppendageMpidForm ==
    { ZeroBoloAppendageMpidForm }
        \cup { [ZeroBoloAppendageMpidForm EXCEPT !.boloBestBidMarketCenter = one] : one \in Sample(1) }
        \cup { [ZeroBoloAppendageMpidForm EXCEPT !.boloBidPrice = one] : one \in Sample(8) }
        \cup { [ZeroBoloAppendageMpidForm EXCEPT !.boloBidSize = one] : one \in Sample(2) }
        \cup { [ZeroBoloAppendageMpidForm EXCEPT !.boloBestAskMarketCenter = one] : one \in Sample(1) }
        \cup { [ZeroBoloAppendageMpidForm EXCEPT !.boloAskPrice = one] : one \in Sample(8) }
        \cup { [ZeroBoloAppendageMpidForm EXCEPT !.boloAskSize = one] : one \in Sample(2) }
        \cup { [ZeroBoloAppendageMpidForm EXCEPT !.boloBestBidMarketParticipantIdentifier = one] : one \in Sample(4) }
        \cup { [ZeroBoloAppendageMpidForm EXCEPT !.boloBestAskMarketParticipantIdentifier = one] : one \in Sample(4) }

(***************************************************************************)
(* What Bolo Appendage Indicator decides is present                        *)
(***************************************************************************)

BoloAppendageMpidFormCode == 53  \* "5"
BoloAppendageIndicatorNoneCode == 0  \* 

BoloAppendageIndicatorChoice ==
    [ tag : {BoloAppendageMpidFormCode}, body : BoloAppendageMpidForm ]
        \cup [ tag : {BoloAppendageIndicatorNoneCode}, body : {[empty |-> 0]} ]

EncodeBoloAppendageIndicatorChoice(message) ==
    CASE message.tag = BoloAppendageMpidFormCode -> EncodeBoloAppendageMpidForm(message.body)
      [] OTHER -> << >>

DecodeBoloAppendageIndicatorChoice(tag, bytes) ==
    LET read ==
            CASE tag = BoloAppendageMpidFormCode -> DecodeBoloAppendageMpidForm(bytes)
              [] OTHER -> Ok([empty |-> 0], bytes)
    IN  IF ~read.ok THEN Fail ELSE Ok([tag |-> tag, body |-> read.value], read.rest)

ZeroBoloAppendageIndicatorChoice == [tag |-> BoloAppendageMpidFormCode, body |-> ZeroBoloAppendageMpidForm]

(* Each Bolo Appendage Indicator in turn, at the values the message it names is checked at *)
CheckedBoloAppendageIndicatorChoice ==
    { [tag |-> BoloAppendageMpidFormCode, body |-> one] : one \in CheckedBoloAppendageMpidForm }
        \cup { [tag |-> BoloAppendageIndicatorNoneCode, body |-> [empty |-> 0]] }

(***************************************************************************)
(* Utp Adf Mpid Odd Lot Attachment: 16 bytes                               *)
(***************************************************************************)

UtpAdfMpidOddLotAttachment ==
    [ marketCenterId                 : Sample(1),
      side                           : Sample(1),
      oddLotPrice                    : Sample(8),
      sharesAtOddLotPrice            : Sample(2),
      adfMarketParticipantIdentifier : Sample(4) ]

EncodeUtpAdfMpidOddLotAttachment(message) ==
    message.marketCenterId
        \o message.side
        \o message.oddLotPrice
        \o message.sharesAtOddLotPrice
        \o message.adfMarketParticipantIdentifier

DecodeUtpAdfMpidOddLotAttachment(bytes) ==
    LET marketCenterId == ReadBytes(bytes, 1) IN IF ~marketCenterId.ok THEN Fail ELSE
    LET side == ReadBytes(marketCenterId.rest, 1) IN IF ~side.ok THEN Fail ELSE
    LET oddLotPrice == ReadBytes(side.rest, 8) IN IF ~oddLotPrice.ok THEN Fail ELSE
    LET sharesAtOddLotPrice == ReadBytes(oddLotPrice.rest, 2) IN IF ~sharesAtOddLotPrice.ok THEN Fail ELSE
    LET adfMarketParticipantIdentifier == ReadBytes(sharesAtOddLotPrice.rest, 4) IN IF ~adfMarketParticipantIdentifier.ok THEN Fail ELSE
    Ok([ marketCenterId                 |-> marketCenterId.value,
         side                           |-> side.value,
         oddLotPrice                    |-> oddLotPrice.value,
         sharesAtOddLotPrice            |-> sharesAtOddLotPrice.value,
         adfMarketParticipantIdentifier |-> adfMarketParticipantIdentifier.value ], adfMarketParticipantIdentifier.rest)

ZeroUtpAdfMpidOddLotAttachment ==
    [ marketCenterId                 |-> [i \in 1 .. 1 |-> 0],
      side                           |-> [i \in 1 .. 1 |-> 0],
      oddLotPrice                    |-> [i \in 1 .. 8 |-> 0],
      sharesAtOddLotPrice            |-> [i \in 1 .. 2 |-> 0],
      adfMarketParticipantIdentifier |-> [i \in 1 .. 4 |-> 0] ]

(* Utp Adf Mpid Odd Lot Attachment at zero, then each field in turn at the values it is checked at *)
CheckedUtpAdfMpidOddLotAttachment ==
    { ZeroUtpAdfMpidOddLotAttachment }
        \cup { [ZeroUtpAdfMpidOddLotAttachment EXCEPT !.marketCenterId = one] : one \in Sample(1) }
        \cup { [ZeroUtpAdfMpidOddLotAttachment EXCEPT !.side = one] : one \in Sample(1) }
        \cup { [ZeroUtpAdfMpidOddLotAttachment EXCEPT !.oddLotPrice = one] : one \in Sample(8) }
        \cup { [ZeroUtpAdfMpidOddLotAttachment EXCEPT !.sharesAtOddLotPrice = one] : one \in Sample(2) }
        \cup { [ZeroUtpAdfMpidOddLotAttachment EXCEPT !.adfMarketParticipantIdentifier = one] : one \in Sample(4) }

(***************************************************************************)
(* What Odd Lot Attachment Type decides is present                         *)
(***************************************************************************)

UtpAdfMpidOddLotAttachmentCode == 53  \* "5"
OddLotAttachmentTypeNoneCode == 0  \* 

OddLotAttachmentTypeChoice ==
    [ tag : {UtpAdfMpidOddLotAttachmentCode}, body : UtpAdfMpidOddLotAttachment ]
        \cup [ tag : {OddLotAttachmentTypeNoneCode}, body : {[empty |-> 0]} ]

EncodeOddLotAttachmentTypeChoice(message) ==
    CASE message.tag = UtpAdfMpidOddLotAttachmentCode -> EncodeUtpAdfMpidOddLotAttachment(message.body)
      [] OTHER -> << >>

DecodeOddLotAttachmentTypeChoice(tag, bytes) ==
    LET read ==
            CASE tag = UtpAdfMpidOddLotAttachmentCode -> DecodeUtpAdfMpidOddLotAttachment(bytes)
              [] OTHER -> Ok([empty |-> 0], bytes)
    IN  IF ~read.ok THEN Fail ELSE Ok([tag |-> tag, body |-> read.value], read.rest)

ZeroOddLotAttachmentTypeChoice == [tag |-> UtpAdfMpidOddLotAttachmentCode, body |-> ZeroUtpAdfMpidOddLotAttachment]

(* Each Odd Lot Attachment Type in turn, at the values the message it names is checked at *)
CheckedOddLotAttachmentTypeChoice ==
    { [tag |-> UtpAdfMpidOddLotAttachmentCode, body |-> one] : one \in CheckedUtpAdfMpidOddLotAttachment }
        \cup { [tag |-> OddLotAttachmentTypeNoneCode, body |-> [empty |-> 0]] }

(***************************************************************************)
(* Utp Combined Quote Message Long Form                                    *)
(***************************************************************************)

UtpCombinedQuoteMessageLongForm ==
    [ marketCenterOriginator               : Sample(1),
      subMarketCenterId                    : Sample(1),
      sipTimestamp                         : Sample(8),
      timestamp1                           : Sample(8),
      participantToken                     : Sample(8),
      finraAdfTimestamp                    : Sample(8),
      symbol                               : Sample(11),
      bidPrice                             : Sample(8),
      bidSize                              : Sample(4),
      askPrice                             : Sample(8),
      askSize                              : Sample(4),
      quoteCondition                       : Sample(1),
      sipGeneratedUpdateFlag               : Sample(1),
      luldBboIndicator                     : Sample(1),
      retailInterestIndicator              : Sample(1),
      luldNationalBboIndicator             : Sample(1),
      oddLotAttachmentCount                : 0 .. 255,
      nbboAppendageIndicatorChoice         : NbboAppendageIndicatorChoice,
      finraAdfMpidAppendageIndicatorChoice : FinraAdfMpidAppendageIndicatorChoice,
      boloAppendageIndicatorChoice         : BoloAppendageIndicatorChoice,
      oddLotAttachmentTypeChoice           : OddLotAttachmentTypeChoice ]

EncodeUtpCombinedQuoteMessageLongForm(message) ==
    message.marketCenterOriginator
        \o message.subMarketCenterId
        \o message.sipTimestamp
        \o message.timestamp1
        \o message.participantToken
        \o message.finraAdfTimestamp
        \o message.symbol
        \o message.bidPrice
        \o message.bidSize
        \o message.askPrice
        \o message.askSize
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
        \o EncodeNbboAppendageIndicatorChoice(message.nbboAppendageIndicatorChoice)
        \o EncodeFinraAdfMpidAppendageIndicatorChoice(message.finraAdfMpidAppendageIndicatorChoice)
        \o EncodeBoloAppendageIndicatorChoice(message.boloAppendageIndicatorChoice)
        \o EncodeOddLotAttachmentTypeChoice(message.oddLotAttachmentTypeChoice)

DecodeUtpCombinedQuoteMessageLongForm(bytes) ==
    LET marketCenterOriginator == ReadBytes(bytes, 1) IN IF ~marketCenterOriginator.ok THEN Fail ELSE
    LET subMarketCenterId == ReadBytes(marketCenterOriginator.rest, 1) IN IF ~subMarketCenterId.ok THEN Fail ELSE
    LET sipTimestamp == ReadBytes(subMarketCenterId.rest, 8) IN IF ~sipTimestamp.ok THEN Fail ELSE
    LET timestamp1 == ReadBytes(sipTimestamp.rest, 8) IN IF ~timestamp1.ok THEN Fail ELSE
    LET participantToken == ReadBytes(timestamp1.rest, 8) IN IF ~participantToken.ok THEN Fail ELSE
    LET finraAdfTimestamp == ReadBytes(participantToken.rest, 8) IN IF ~finraAdfTimestamp.ok THEN Fail ELSE
    LET symbol == ReadBytes(finraAdfTimestamp.rest, 11) IN IF ~symbol.ok THEN Fail ELSE
    LET bidPrice == ReadBytes(symbol.rest, 8) IN IF ~bidPrice.ok THEN Fail ELSE
    LET bidSize == ReadBytes(bidPrice.rest, 4) IN IF ~bidSize.ok THEN Fail ELSE
    LET askPrice == ReadBytes(bidSize.rest, 8) IN IF ~askPrice.ok THEN Fail ELSE
    LET askSize == ReadBytes(askPrice.rest, 4) IN IF ~askSize.ok THEN Fail ELSE
    LET quoteCondition == ReadBytes(askSize.rest, 1) IN IF ~quoteCondition.ok THEN Fail ELSE
    LET sipGeneratedUpdateFlag == ReadBytes(quoteCondition.rest, 1) IN IF ~sipGeneratedUpdateFlag.ok THEN Fail ELSE
    LET luldBboIndicator == ReadBytes(sipGeneratedUpdateFlag.rest, 1) IN IF ~luldBboIndicator.ok THEN Fail ELSE
    LET retailInterestIndicator == ReadBytes(luldBboIndicator.rest, 1) IN IF ~retailInterestIndicator.ok THEN Fail ELSE
    LET nbboAppendageIndicator == ReadUIntBE(retailInterestIndicator.rest, 1) IN IF ~nbboAppendageIndicator.ok THEN Fail ELSE
    LET luldNationalBboIndicator == ReadBytes(nbboAppendageIndicator.rest, 1) IN IF ~luldNationalBboIndicator.ok THEN Fail ELSE
    LET finraAdfMpidAppendageIndicator == ReadUIntBE(luldNationalBboIndicator.rest, 1) IN IF ~finraAdfMpidAppendageIndicator.ok THEN Fail ELSE
    LET boloAppendageIndicator == ReadUIntBE(finraAdfMpidAppendageIndicator.rest, 1) IN IF ~boloAppendageIndicator.ok THEN Fail ELSE
    LET oddLotAttachmentType == ReadUIntBE(boloAppendageIndicator.rest, 1) IN IF ~oddLotAttachmentType.ok THEN Fail ELSE
    LET oddLotAttachmentCount == ReadUIntBE(oddLotAttachmentType.rest, 2) IN IF ~oddLotAttachmentCount.ok THEN Fail ELSE
    LET nbboAppendageIndicatorChoice == DecodeNbboAppendageIndicatorChoice(nbboAppendageIndicator.value, oddLotAttachmentCount.rest) IN IF ~nbboAppendageIndicatorChoice.ok THEN Fail ELSE
    LET finraAdfMpidAppendageIndicatorChoice == DecodeFinraAdfMpidAppendageIndicatorChoice(finraAdfMpidAppendageIndicator.value, nbboAppendageIndicatorChoice.rest) IN IF ~finraAdfMpidAppendageIndicatorChoice.ok THEN Fail ELSE
    LET boloAppendageIndicatorChoice == DecodeBoloAppendageIndicatorChoice(boloAppendageIndicator.value, finraAdfMpidAppendageIndicatorChoice.rest) IN IF ~boloAppendageIndicatorChoice.ok THEN Fail ELSE
    LET oddLotAttachmentTypeChoice == DecodeOddLotAttachmentTypeChoice(oddLotAttachmentType.value, boloAppendageIndicatorChoice.rest) IN IF ~oddLotAttachmentTypeChoice.ok THEN Fail ELSE
    Ok([ marketCenterOriginator               |-> marketCenterOriginator.value,
         subMarketCenterId                    |-> subMarketCenterId.value,
         sipTimestamp                         |-> sipTimestamp.value,
         timestamp1                           |-> timestamp1.value,
         participantToken                     |-> participantToken.value,
         finraAdfTimestamp                    |-> finraAdfTimestamp.value,
         symbol                               |-> symbol.value,
         bidPrice                             |-> bidPrice.value,
         bidSize                              |-> bidSize.value,
         askPrice                             |-> askPrice.value,
         askSize                              |-> askSize.value,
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

ZeroUtpCombinedQuoteMessageLongForm ==
    [ marketCenterOriginator               |-> [i \in 1 .. 1 |-> 0],
      subMarketCenterId                    |-> [i \in 1 .. 1 |-> 0],
      sipTimestamp                         |-> [i \in 1 .. 8 |-> 0],
      timestamp1                           |-> [i \in 1 .. 8 |-> 0],
      participantToken                     |-> [i \in 1 .. 8 |-> 0],
      finraAdfTimestamp                    |-> [i \in 1 .. 8 |-> 0],
      symbol                               |-> [i \in 1 .. 11 |-> 0],
      bidPrice                             |-> [i \in 1 .. 8 |-> 0],
      bidSize                              |-> [i \in 1 .. 4 |-> 0],
      askPrice                             |-> [i \in 1 .. 8 |-> 0],
      askSize                              |-> [i \in 1 .. 4 |-> 0],
      quoteCondition                       |-> [i \in 1 .. 1 |-> 0],
      sipGeneratedUpdateFlag               |-> [i \in 1 .. 1 |-> 0],
      luldBboIndicator                     |-> [i \in 1 .. 1 |-> 0],
      retailInterestIndicator              |-> [i \in 1 .. 1 |-> 0],
      luldNationalBboIndicator             |-> [i \in 1 .. 1 |-> 0],
      oddLotAttachmentCount                |-> 0,
      nbboAppendageIndicatorChoice         |-> ZeroNbboAppendageIndicatorChoice,
      finraAdfMpidAppendageIndicatorChoice |-> ZeroFinraAdfMpidAppendageIndicatorChoice,
      boloAppendageIndicatorChoice         |-> ZeroBoloAppendageIndicatorChoice,
      oddLotAttachmentTypeChoice           |-> ZeroOddLotAttachmentTypeChoice ]

(* Utp Combined Quote Message Long Form at zero, then each field in turn at the values it is checked at *)
CheckedUtpCombinedQuoteMessageLongForm ==
    { ZeroUtpCombinedQuoteMessageLongForm }
        \cup { [ZeroUtpCombinedQuoteMessageLongForm EXCEPT !.marketCenterOriginator = one] : one \in Sample(1) }
        \cup { [ZeroUtpCombinedQuoteMessageLongForm EXCEPT !.subMarketCenterId = one] : one \in Sample(1) }
        \cup { [ZeroUtpCombinedQuoteMessageLongForm EXCEPT !.sipTimestamp = one] : one \in Sample(8) }
        \cup { [ZeroUtpCombinedQuoteMessageLongForm EXCEPT !.timestamp1 = one] : one \in Sample(8) }
        \cup { [ZeroUtpCombinedQuoteMessageLongForm EXCEPT !.participantToken = one] : one \in Sample(8) }
        \cup { [ZeroUtpCombinedQuoteMessageLongForm EXCEPT !.finraAdfTimestamp = one] : one \in Sample(8) }
        \cup { [ZeroUtpCombinedQuoteMessageLongForm EXCEPT !.symbol = one] : one \in Sample(11) }
        \cup { [ZeroUtpCombinedQuoteMessageLongForm EXCEPT !.bidPrice = one] : one \in Sample(8) }
        \cup { [ZeroUtpCombinedQuoteMessageLongForm EXCEPT !.bidSize = one] : one \in Sample(4) }
        \cup { [ZeroUtpCombinedQuoteMessageLongForm EXCEPT !.askPrice = one] : one \in Sample(8) }
        \cup { [ZeroUtpCombinedQuoteMessageLongForm EXCEPT !.askSize = one] : one \in Sample(4) }
        \cup { [ZeroUtpCombinedQuoteMessageLongForm EXCEPT !.quoteCondition = one] : one \in Sample(1) }
        \cup { [ZeroUtpCombinedQuoteMessageLongForm EXCEPT !.sipGeneratedUpdateFlag = one] : one \in Sample(1) }
        \cup { [ZeroUtpCombinedQuoteMessageLongForm EXCEPT !.luldBboIndicator = one] : one \in Sample(1) }
        \cup { [ZeroUtpCombinedQuoteMessageLongForm EXCEPT !.retailInterestIndicator = one] : one \in Sample(1) }
        \cup { [ZeroUtpCombinedQuoteMessageLongForm EXCEPT !.luldNationalBboIndicator = one] : one \in Sample(1) }
        \cup { [ZeroUtpCombinedQuoteMessageLongForm EXCEPT !.oddLotAttachmentCount = one] : one \in {0, 1, 255} }
        \cup { [ZeroUtpCombinedQuoteMessageLongForm EXCEPT !.nbboAppendageIndicatorChoice = one] : one \in CheckedNbboAppendageIndicatorChoice }
        \cup { [ZeroUtpCombinedQuoteMessageLongForm EXCEPT !.finraAdfMpidAppendageIndicatorChoice = one] : one \in CheckedFinraAdfMpidAppendageIndicatorChoice }
        \cup { [ZeroUtpCombinedQuoteMessageLongForm EXCEPT !.boloAppendageIndicatorChoice = one] : one \in CheckedBoloAppendageIndicatorChoice }
        \cup { [ZeroUtpCombinedQuoteMessageLongForm EXCEPT !.oddLotAttachmentTypeChoice = one] : one \in CheckedOddLotAttachmentTypeChoice }

(***************************************************************************)
(* Bolo Appendage Mpid Form: 30 bytes                                      *)
(***************************************************************************)

BoloAppendageMpidForm2 ==
    [ boloBestBidMarketCenter                : Sample(1),
      boloBidPrice                           : Sample(8),
      boloBidSize                            : Sample(2),
      boloBestAskMarketCenter                : Sample(1),
      boloAskPrice                           : Sample(8),
      boloAskSize                            : Sample(2),
      boloBestBidMarketParticipantIdentifier : Sample(4),
      boloBestAskMarketParticipantIdentifier : Sample(4) ]

EncodeBoloAppendageMpidForm2(message) ==
    message.boloBestBidMarketCenter
        \o message.boloBidPrice
        \o message.boloBidSize
        \o message.boloBestAskMarketCenter
        \o message.boloAskPrice
        \o message.boloAskSize
        \o message.boloBestBidMarketParticipantIdentifier
        \o message.boloBestAskMarketParticipantIdentifier

DecodeBoloAppendageMpidForm2(bytes) ==
    LET boloBestBidMarketCenter == ReadBytes(bytes, 1) IN IF ~boloBestBidMarketCenter.ok THEN Fail ELSE
    LET boloBidPrice == ReadBytes(boloBestBidMarketCenter.rest, 8) IN IF ~boloBidPrice.ok THEN Fail ELSE
    LET boloBidSize == ReadBytes(boloBidPrice.rest, 2) IN IF ~boloBidSize.ok THEN Fail ELSE
    LET boloBestAskMarketCenter == ReadBytes(boloBidSize.rest, 1) IN IF ~boloBestAskMarketCenter.ok THEN Fail ELSE
    LET boloAskPrice == ReadBytes(boloBestAskMarketCenter.rest, 8) IN IF ~boloAskPrice.ok THEN Fail ELSE
    LET boloAskSize == ReadBytes(boloAskPrice.rest, 2) IN IF ~boloAskSize.ok THEN Fail ELSE
    LET boloBestBidMarketParticipantIdentifier == ReadBytes(boloAskSize.rest, 4) IN IF ~boloBestBidMarketParticipantIdentifier.ok THEN Fail ELSE
    LET boloBestAskMarketParticipantIdentifier == ReadBytes(boloBestBidMarketParticipantIdentifier.rest, 4) IN IF ~boloBestAskMarketParticipantIdentifier.ok THEN Fail ELSE
    Ok([ boloBestBidMarketCenter                |-> boloBestBidMarketCenter.value,
         boloBidPrice                           |-> boloBidPrice.value,
         boloBidSize                            |-> boloBidSize.value,
         boloBestAskMarketCenter                |-> boloBestAskMarketCenter.value,
         boloAskPrice                           |-> boloAskPrice.value,
         boloAskSize                            |-> boloAskSize.value,
         boloBestBidMarketParticipantIdentifier |-> boloBestBidMarketParticipantIdentifier.value,
         boloBestAskMarketParticipantIdentifier |-> boloBestAskMarketParticipantIdentifier.value ], boloBestAskMarketParticipantIdentifier.rest)

ZeroBoloAppendageMpidForm2 ==
    [ boloBestBidMarketCenter                |-> [i \in 1 .. 1 |-> 0],
      boloBidPrice                           |-> [i \in 1 .. 8 |-> 0],
      boloBidSize                            |-> [i \in 1 .. 2 |-> 0],
      boloBestAskMarketCenter                |-> [i \in 1 .. 1 |-> 0],
      boloAskPrice                           |-> [i \in 1 .. 8 |-> 0],
      boloAskSize                            |-> [i \in 1 .. 2 |-> 0],
      boloBestBidMarketParticipantIdentifier |-> [i \in 1 .. 4 |-> 0],
      boloBestAskMarketParticipantIdentifier |-> [i \in 1 .. 4 |-> 0] ]

(* Bolo Appendage Mpid Form at zero, then each field in turn at the values it is checked at *)
CheckedBoloAppendageMpidForm2 ==
    { ZeroBoloAppendageMpidForm2 }
        \cup { [ZeroBoloAppendageMpidForm2 EXCEPT !.boloBestBidMarketCenter = one] : one \in Sample(1) }
        \cup { [ZeroBoloAppendageMpidForm2 EXCEPT !.boloBidPrice = one] : one \in Sample(8) }
        \cup { [ZeroBoloAppendageMpidForm2 EXCEPT !.boloBidSize = one] : one \in Sample(2) }
        \cup { [ZeroBoloAppendageMpidForm2 EXCEPT !.boloBestAskMarketCenter = one] : one \in Sample(1) }
        \cup { [ZeroBoloAppendageMpidForm2 EXCEPT !.boloAskPrice = one] : one \in Sample(8) }
        \cup { [ZeroBoloAppendageMpidForm2 EXCEPT !.boloAskSize = one] : one \in Sample(2) }
        \cup { [ZeroBoloAppendageMpidForm2 EXCEPT !.boloBestBidMarketParticipantIdentifier = one] : one \in Sample(4) }
        \cup { [ZeroBoloAppendageMpidForm2 EXCEPT !.boloBestAskMarketParticipantIdentifier = one] : one \in Sample(4) }

(***************************************************************************)
(* What Bolo Appendage Indicator decides is present                        *)
(***************************************************************************)

BoloAppendageMpidFormCode2 == 53  \* "5"
BoloAppendageIndicatorNoneCode2 == 0  \* 

BoloAppendageIndicatorChoice2 ==
    [ tag : {BoloAppendageMpidFormCode2}, body : BoloAppendageMpidForm2 ]
        \cup [ tag : {BoloAppendageIndicatorNoneCode2}, body : {[empty |-> 0]} ]

EncodeBoloAppendageIndicatorChoice2(message) ==
    CASE message.tag = BoloAppendageMpidFormCode2 -> EncodeBoloAppendageMpidForm2(message.body)
      [] OTHER -> << >>

DecodeBoloAppendageIndicatorChoice2(tag, bytes) ==
    LET read ==
            CASE tag = BoloAppendageMpidFormCode2 -> DecodeBoloAppendageMpidForm2(bytes)
              [] OTHER -> Ok([empty |-> 0], bytes)
    IN  IF ~read.ok THEN Fail ELSE Ok([tag |-> tag, body |-> read.value], read.rest)

ZeroBoloAppendageIndicatorChoice2 == [tag |-> BoloAppendageMpidFormCode2, body |-> ZeroBoloAppendageMpidForm2]

(* Each Bolo Appendage Indicator in turn, at the values the message it names is checked at *)
CheckedBoloAppendageIndicatorChoice2 ==
    { [tag |-> BoloAppendageMpidFormCode2, body |-> one] : one \in CheckedBoloAppendageMpidForm2 }
        \cup { [tag |-> BoloAppendageIndicatorNoneCode2, body |-> [empty |-> 0]] }

(***************************************************************************)
(* Utp Adf Mpid Odd Lot Attachment: 16 bytes                               *)
(***************************************************************************)

UtpAdfMpidOddLotAttachment2 ==
    [ marketCenterId                 : Sample(1),
      side                           : Sample(1),
      oddLotPrice                    : Sample(8),
      sharesAtOddLotPrice            : Sample(2),
      adfMarketParticipantIdentifier : Sample(4) ]

EncodeUtpAdfMpidOddLotAttachment2(message) ==
    message.marketCenterId
        \o message.side
        \o message.oddLotPrice
        \o message.sharesAtOddLotPrice
        \o message.adfMarketParticipantIdentifier

DecodeUtpAdfMpidOddLotAttachment2(bytes) ==
    LET marketCenterId == ReadBytes(bytes, 1) IN IF ~marketCenterId.ok THEN Fail ELSE
    LET side == ReadBytes(marketCenterId.rest, 1) IN IF ~side.ok THEN Fail ELSE
    LET oddLotPrice == ReadBytes(side.rest, 8) IN IF ~oddLotPrice.ok THEN Fail ELSE
    LET sharesAtOddLotPrice == ReadBytes(oddLotPrice.rest, 2) IN IF ~sharesAtOddLotPrice.ok THEN Fail ELSE
    LET adfMarketParticipantIdentifier == ReadBytes(sharesAtOddLotPrice.rest, 4) IN IF ~adfMarketParticipantIdentifier.ok THEN Fail ELSE
    Ok([ marketCenterId                 |-> marketCenterId.value,
         side                           |-> side.value,
         oddLotPrice                    |-> oddLotPrice.value,
         sharesAtOddLotPrice            |-> sharesAtOddLotPrice.value,
         adfMarketParticipantIdentifier |-> adfMarketParticipantIdentifier.value ], adfMarketParticipantIdentifier.rest)

ZeroUtpAdfMpidOddLotAttachment2 ==
    [ marketCenterId                 |-> [i \in 1 .. 1 |-> 0],
      side                           |-> [i \in 1 .. 1 |-> 0],
      oddLotPrice                    |-> [i \in 1 .. 8 |-> 0],
      sharesAtOddLotPrice            |-> [i \in 1 .. 2 |-> 0],
      adfMarketParticipantIdentifier |-> [i \in 1 .. 4 |-> 0] ]

(* Utp Adf Mpid Odd Lot Attachment at zero, then each field in turn at the values it is checked at *)
CheckedUtpAdfMpidOddLotAttachment2 ==
    { ZeroUtpAdfMpidOddLotAttachment2 }
        \cup { [ZeroUtpAdfMpidOddLotAttachment2 EXCEPT !.marketCenterId = one] : one \in Sample(1) }
        \cup { [ZeroUtpAdfMpidOddLotAttachment2 EXCEPT !.side = one] : one \in Sample(1) }
        \cup { [ZeroUtpAdfMpidOddLotAttachment2 EXCEPT !.oddLotPrice = one] : one \in Sample(8) }
        \cup { [ZeroUtpAdfMpidOddLotAttachment2 EXCEPT !.sharesAtOddLotPrice = one] : one \in Sample(2) }
        \cup { [ZeroUtpAdfMpidOddLotAttachment2 EXCEPT !.adfMarketParticipantIdentifier = one] : one \in Sample(4) }

(***************************************************************************)
(* What Odd Lot Attachment Type decides is present                         *)
(***************************************************************************)

UtpAdfMpidOddLotAttachmentCode2 == 53  \* "5"
OddLotAttachmentTypeNoneCode2 == 0  \* 

OddLotAttachmentTypeChoice2 ==
    [ tag : {UtpAdfMpidOddLotAttachmentCode2}, body : UtpAdfMpidOddLotAttachment2 ]
        \cup [ tag : {OddLotAttachmentTypeNoneCode2}, body : {[empty |-> 0]} ]

EncodeOddLotAttachmentTypeChoice2(message) ==
    CASE message.tag = UtpAdfMpidOddLotAttachmentCode2 -> EncodeUtpAdfMpidOddLotAttachment2(message.body)
      [] OTHER -> << >>

DecodeOddLotAttachmentTypeChoice2(tag, bytes) ==
    LET read ==
            CASE tag = UtpAdfMpidOddLotAttachmentCode2 -> DecodeUtpAdfMpidOddLotAttachment2(bytes)
              [] OTHER -> Ok([empty |-> 0], bytes)
    IN  IF ~read.ok THEN Fail ELSE Ok([tag |-> tag, body |-> read.value], read.rest)

ZeroOddLotAttachmentTypeChoice2 == [tag |-> UtpAdfMpidOddLotAttachmentCode2, body |-> ZeroUtpAdfMpidOddLotAttachment2]

(* Each Odd Lot Attachment Type in turn, at the values the message it names is checked at *)
CheckedOddLotAttachmentTypeChoice2 ==
    { [tag |-> UtpAdfMpidOddLotAttachmentCode2, body |-> one] : one \in CheckedUtpAdfMpidOddLotAttachment2 }
        \cup { [tag |-> OddLotAttachmentTypeNoneCode2, body |-> [empty |-> 0]] }

(***************************************************************************)
(* Odd Lot Quote Message Long Form                                         *)
(***************************************************************************)

OddLotQuoteMessageLongForm ==
    [ marketCenterOriginator       : Sample(1),
      subMarketCenterId            : Sample(1),
      sipTimestamp                 : Sample(8),
      timestamp1                   : Sample(8),
      participantToken             : Sample(8),
      adfTimestamp                 : Sample(8),
      symbol                       : Sample(11),
      sipGeneratedUpdateFlag       : Sample(1),
      oddLotAttachmentCount        : 0 .. 255,
      boloAppendageIndicatorChoice : BoloAppendageIndicatorChoice2,
      oddLotAttachmentTypeChoice   : OddLotAttachmentTypeChoice2 ]

EncodeOddLotQuoteMessageLongForm(message) ==
    message.marketCenterOriginator
        \o message.subMarketCenterId
        \o message.sipTimestamp
        \o message.timestamp1
        \o message.participantToken
        \o message.adfTimestamp
        \o message.symbol
        \o message.sipGeneratedUpdateFlag
        \o EncodeUIntBE(message.boloAppendageIndicatorChoice.tag, 1)
        \o EncodeUIntBE(message.oddLotAttachmentTypeChoice.tag, 1)
        \o EncodeUIntBE(message.oddLotAttachmentCount, 2)
        \o EncodeBoloAppendageIndicatorChoice2(message.boloAppendageIndicatorChoice)
        \o EncodeOddLotAttachmentTypeChoice2(message.oddLotAttachmentTypeChoice)

DecodeOddLotQuoteMessageLongForm(bytes) ==
    LET marketCenterOriginator == ReadBytes(bytes, 1) IN IF ~marketCenterOriginator.ok THEN Fail ELSE
    LET subMarketCenterId == ReadBytes(marketCenterOriginator.rest, 1) IN IF ~subMarketCenterId.ok THEN Fail ELSE
    LET sipTimestamp == ReadBytes(subMarketCenterId.rest, 8) IN IF ~sipTimestamp.ok THEN Fail ELSE
    LET timestamp1 == ReadBytes(sipTimestamp.rest, 8) IN IF ~timestamp1.ok THEN Fail ELSE
    LET participantToken == ReadBytes(timestamp1.rest, 8) IN IF ~participantToken.ok THEN Fail ELSE
    LET adfTimestamp == ReadBytes(participantToken.rest, 8) IN IF ~adfTimestamp.ok THEN Fail ELSE
    LET symbol == ReadBytes(adfTimestamp.rest, 11) IN IF ~symbol.ok THEN Fail ELSE
    LET sipGeneratedUpdateFlag == ReadBytes(symbol.rest, 1) IN IF ~sipGeneratedUpdateFlag.ok THEN Fail ELSE
    LET boloAppendageIndicator == ReadUIntBE(sipGeneratedUpdateFlag.rest, 1) IN IF ~boloAppendageIndicator.ok THEN Fail ELSE
    LET oddLotAttachmentType == ReadUIntBE(boloAppendageIndicator.rest, 1) IN IF ~oddLotAttachmentType.ok THEN Fail ELSE
    LET oddLotAttachmentCount == ReadUIntBE(oddLotAttachmentType.rest, 2) IN IF ~oddLotAttachmentCount.ok THEN Fail ELSE
    LET boloAppendageIndicatorChoice == DecodeBoloAppendageIndicatorChoice2(boloAppendageIndicator.value, oddLotAttachmentCount.rest) IN IF ~boloAppendageIndicatorChoice.ok THEN Fail ELSE
    LET oddLotAttachmentTypeChoice == DecodeOddLotAttachmentTypeChoice2(oddLotAttachmentType.value, boloAppendageIndicatorChoice.rest) IN IF ~oddLotAttachmentTypeChoice.ok THEN Fail ELSE
    Ok([ marketCenterOriginator       |-> marketCenterOriginator.value,
         subMarketCenterId            |-> subMarketCenterId.value,
         sipTimestamp                 |-> sipTimestamp.value,
         timestamp1                   |-> timestamp1.value,
         participantToken             |-> participantToken.value,
         adfTimestamp                 |-> adfTimestamp.value,
         symbol                       |-> symbol.value,
         sipGeneratedUpdateFlag       |-> sipGeneratedUpdateFlag.value,
         oddLotAttachmentCount        |-> oddLotAttachmentCount.value,
         boloAppendageIndicatorChoice |-> boloAppendageIndicatorChoice.value,
         oddLotAttachmentTypeChoice   |-> oddLotAttachmentTypeChoice.value ], oddLotAttachmentTypeChoice.rest)

ZeroOddLotQuoteMessageLongForm ==
    [ marketCenterOriginator       |-> [i \in 1 .. 1 |-> 0],
      subMarketCenterId            |-> [i \in 1 .. 1 |-> 0],
      sipTimestamp                 |-> [i \in 1 .. 8 |-> 0],
      timestamp1                   |-> [i \in 1 .. 8 |-> 0],
      participantToken             |-> [i \in 1 .. 8 |-> 0],
      adfTimestamp                 |-> [i \in 1 .. 8 |-> 0],
      symbol                       |-> [i \in 1 .. 11 |-> 0],
      sipGeneratedUpdateFlag       |-> [i \in 1 .. 1 |-> 0],
      oddLotAttachmentCount        |-> 0,
      boloAppendageIndicatorChoice |-> ZeroBoloAppendageIndicatorChoice2,
      oddLotAttachmentTypeChoice   |-> ZeroOddLotAttachmentTypeChoice2 ]

(* Odd Lot Quote Message Long Form at zero, then each field in turn at the values it is checked at *)
CheckedOddLotQuoteMessageLongForm ==
    { ZeroOddLotQuoteMessageLongForm }
        \cup { [ZeroOddLotQuoteMessageLongForm EXCEPT !.marketCenterOriginator = one] : one \in Sample(1) }
        \cup { [ZeroOddLotQuoteMessageLongForm EXCEPT !.subMarketCenterId = one] : one \in Sample(1) }
        \cup { [ZeroOddLotQuoteMessageLongForm EXCEPT !.sipTimestamp = one] : one \in Sample(8) }
        \cup { [ZeroOddLotQuoteMessageLongForm EXCEPT !.timestamp1 = one] : one \in Sample(8) }
        \cup { [ZeroOddLotQuoteMessageLongForm EXCEPT !.participantToken = one] : one \in Sample(8) }
        \cup { [ZeroOddLotQuoteMessageLongForm EXCEPT !.adfTimestamp = one] : one \in Sample(8) }
        \cup { [ZeroOddLotQuoteMessageLongForm EXCEPT !.symbol = one] : one \in Sample(11) }
        \cup { [ZeroOddLotQuoteMessageLongForm EXCEPT !.sipGeneratedUpdateFlag = one] : one \in Sample(1) }
        \cup { [ZeroOddLotQuoteMessageLongForm EXCEPT !.oddLotAttachmentCount = one] : one \in {0, 1, 255} }
        \cup { [ZeroOddLotQuoteMessageLongForm EXCEPT !.boloAppendageIndicatorChoice = one] : one \in CheckedBoloAppendageIndicatorChoice2 }
        \cup { [ZeroOddLotQuoteMessageLongForm EXCEPT !.oddLotAttachmentTypeChoice = one] : one \in CheckedOddLotAttachmentTypeChoice2 }

(***************************************************************************)
(* Quote Message Payload, selected by Quote Message Type                   *)
(***************************************************************************)

UtpCombinedQuoteMessageLongFormCode == 68  \* "D"
OddLotQuoteMessageLongFormCode == 66  \* "B"

QuoteMessagePayload ==
    [ tag : {UtpCombinedQuoteMessageLongFormCode}, body : UtpCombinedQuoteMessageLongForm ]
        \cup [ tag : {OddLotQuoteMessageLongFormCode}, body : OddLotQuoteMessageLongForm ]

EncodeQuoteMessagePayload(message) ==
    CASE message.tag = UtpCombinedQuoteMessageLongFormCode -> EncodeUtpCombinedQuoteMessageLongForm(message.body)
      [] message.tag = OddLotQuoteMessageLongFormCode -> EncodeOddLotQuoteMessageLongForm(message.body)

DecodeQuoteMessagePayload(tag, bytes) ==
    LET read ==
            CASE tag = UtpCombinedQuoteMessageLongFormCode -> DecodeUtpCombinedQuoteMessageLongForm(bytes)
              [] tag = OddLotQuoteMessageLongFormCode -> DecodeOddLotQuoteMessageLongForm(bytes)
              [] OTHER -> Fail
    IN  IF ~read.ok THEN Fail ELSE Ok([tag |-> tag, body |-> read.value], read.rest)

ZeroQuoteMessagePayload == [tag |-> UtpCombinedQuoteMessageLongFormCode, body |-> ZeroUtpCombinedQuoteMessageLongForm]

(* Each Quote Message Payload in turn, at the values the message it names is checked at *)
CheckedQuoteMessagePayload ==
    { [tag |-> UtpCombinedQuoteMessageLongFormCode, body |-> one] : one \in CheckedUtpCombinedQuoteMessageLongForm }
        \cup { [tag |-> OddLotQuoteMessageLongFormCode, body |-> one] : one \in CheckedOddLotQuoteMessageLongForm }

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
(* Category Payload, selected by Message Category                          *)
(***************************************************************************)

AdministrativeMessageCode == 65  \* "A"
ControlMessageCode == 67  \* "C"
QuoteMessageCode == 81  \* "Q"

CategoryPayload ==
    [ tag : {AdministrativeMessageCode}, body : AdministrativeMessage ]
        \cup [ tag : {ControlMessageCode}, body : ControlMessage ]
        \cup [ tag : {QuoteMessageCode}, body : QuoteMessage ]

EncodeCategoryPayload(message) ==
    CASE message.tag = AdministrativeMessageCode -> EncodeAdministrativeMessage(message.body)
      [] message.tag = ControlMessageCode -> EncodeControlMessage(message.body)
      [] message.tag = QuoteMessageCode -> EncodeQuoteMessage(message.body)

DecodeCategoryPayload(tag, bytes) ==
    LET read ==
            CASE tag = AdministrativeMessageCode -> DecodeAdministrativeMessage(bytes)
              [] tag = ControlMessageCode -> DecodeControlMessage(bytes)
              [] tag = QuoteMessageCode -> DecodeQuoteMessage(bytes)
              [] OTHER -> Fail
    IN  IF ~read.ok THEN Fail ELSE Ok([tag |-> tag, body |-> read.value], read.rest)

ZeroCategoryPayload == [tag |-> AdministrativeMessageCode, body |-> ZeroAdministrativeMessage]

(* Each Category Payload in turn, at the values the message it names is checked at *)
CheckedCategoryPayload ==
    { [tag |-> AdministrativeMessageCode, body |-> one] : one \in CheckedAdministrativeMessage }
        \cup { [tag |-> ControlMessageCode, body |-> one] : one \in CheckedControlMessage }
        \cup { [tag |-> QuoteMessageCode, body |-> one] : one \in CheckedQuoteMessage }

(***************************************************************************)
(* Sequenced Data Packet                                                   *)
(***************************************************************************)

SequencedDataPacket ==
    [ version         : Sample(1),
      categoryPayload : CategoryPayload ]

EncodeSequencedDataPacket(message) ==
    message.version
        \o EncodeUIntBE(message.categoryPayload.tag, 1)
        \o EncodeCategoryPayload(message.categoryPayload)

DecodeSequencedDataPacket(bytes) ==
    LET version == ReadBytes(bytes, 1) IN IF ~version.ok THEN Fail ELSE
    LET messageCategory == ReadUIntBE(version.rest, 1) IN IF ~messageCategory.ok THEN Fail ELSE
    LET categoryPayload == DecodeCategoryPayload(messageCategory.value, messageCategory.rest) IN IF ~categoryPayload.ok THEN Fail ELSE
    Ok([ version         |-> version.value,
         categoryPayload |-> categoryPayload.value ], categoryPayload.rest)

ZeroSequencedDataPacket ==
    [ version         |-> [i \in 1 .. 1 |-> 0],
      categoryPayload |-> ZeroCategoryPayload ]

(* Sequenced Data Packet at zero, then each field in turn at the values it is checked at *)
CheckedSequencedDataPacket ==
    { ZeroSequencedDataPacket }
        \cup { [ZeroSequencedDataPacket EXCEPT !.version = one] : one \in Sample(1) }
        \cup { [ZeroSequencedDataPacket EXCEPT !.categoryPayload = one] : one \in CheckedCategoryPayload }

(***************************************************************************)
(* Debug Packet                                                            *)
(***************************************************************************)

DebugPacket ==
    [ debugText : SampleBytes ]

EncodeDebugPacket(message) ==
    message.debugText

DecodeDebugPacket(bytes) ==
    LET debugText == Ok(bytes, << >>) IN IF ~debugText.ok THEN Fail ELSE
    Ok([ debugText |-> debugText.value ], debugText.rest)

ZeroDebugPacket ==
    [ debugText |-> << >> ]

(* Debug Packet at zero, then each field in turn at the values it is checked at *)
CheckedDebugPacket ==
    { ZeroDebugPacket }
        \cup { [ZeroDebugPacket EXCEPT !.debugText = one] : one \in SampleBytes }

(***************************************************************************)
(* Login Accepted Packet: 30 bytes                                         *)
(***************************************************************************)

LoginAcceptedPacket ==
    [ acceptedSession        : Sample(10),
      acceptedSequenceNumber : Sample(20) ]

EncodeLoginAcceptedPacket(message) ==
    message.acceptedSession
        \o message.acceptedSequenceNumber

DecodeLoginAcceptedPacket(bytes) ==
    LET acceptedSession == ReadBytes(bytes, 10) IN IF ~acceptedSession.ok THEN Fail ELSE
    LET acceptedSequenceNumber == ReadBytes(acceptedSession.rest, 20) IN IF ~acceptedSequenceNumber.ok THEN Fail ELSE
    Ok([ acceptedSession        |-> acceptedSession.value,
         acceptedSequenceNumber |-> acceptedSequenceNumber.value ], acceptedSequenceNumber.rest)

ZeroLoginAcceptedPacket ==
    [ acceptedSession        |-> [i \in 1 .. 10 |-> 0],
      acceptedSequenceNumber |-> [i \in 1 .. 20 |-> 0] ]

(* Login Accepted Packet at zero, then each field in turn at the values it is checked at *)
CheckedLoginAcceptedPacket ==
    { ZeroLoginAcceptedPacket }
        \cup { [ZeroLoginAcceptedPacket EXCEPT !.acceptedSession = one] : one \in Sample(10) }
        \cup { [ZeroLoginAcceptedPacket EXCEPT !.acceptedSequenceNumber = one] : one \in Sample(20) }

(***************************************************************************)
(* Login Rejected Packet: 1 bytes                                          *)
(***************************************************************************)

LoginRejectedPacket ==
    [ rejectReasonCode : Sample(1) ]

EncodeLoginRejectedPacket(message) ==
    message.rejectReasonCode

DecodeLoginRejectedPacket(bytes) ==
    LET rejectReasonCode == ReadBytes(bytes, 1) IN IF ~rejectReasonCode.ok THEN Fail ELSE
    Ok([ rejectReasonCode |-> rejectReasonCode.value ], rejectReasonCode.rest)

ZeroLoginRejectedPacket ==
    [ rejectReasonCode |-> [i \in 1 .. 1 |-> 0] ]

(* Login Rejected Packet at zero, then each field in turn at the values it is checked at *)
CheckedLoginRejectedPacket ==
    { ZeroLoginRejectedPacket }
        \cup { [ZeroLoginRejectedPacket EXCEPT !.rejectReasonCode = one] : one \in Sample(1) }

(***************************************************************************)
(* Server Tcp Payload, selected by Server Packet Type                      *)
(***************************************************************************)

SequencedDataPacketCode == 83  \* "S"
DebugPacketCode == 43  \* "+"
LoginAcceptedPacketCode == 65  \* "A"
LoginRejectedPacketCode == 74  \* "J"
ServerHeartbeatPacketCode == 72  \* "H"
EndOfSessionPacketCode == 90  \* "Z"

ServerTcpPayload ==
    [ tag : {SequencedDataPacketCode}, body : SequencedDataPacket ]
        \cup [ tag : {DebugPacketCode}, body : DebugPacket ]
        \cup [ tag : {LoginAcceptedPacketCode}, body : LoginAcceptedPacket ]
        \cup [ tag : {LoginRejectedPacketCode}, body : LoginRejectedPacket ]
        \cup [ tag : {ServerHeartbeatPacketCode}, body : {[empty |-> 0]} ]
        \cup [ tag : {EndOfSessionPacketCode}, body : {[empty |-> 0]} ]

EncodeServerTcpPayload(message) ==
    CASE message.tag = SequencedDataPacketCode -> EncodeSequencedDataPacket(message.body)
      [] message.tag = DebugPacketCode -> EncodeDebugPacket(message.body)
      [] message.tag = LoginAcceptedPacketCode -> EncodeLoginAcceptedPacket(message.body)
      [] message.tag = LoginRejectedPacketCode -> EncodeLoginRejectedPacket(message.body)
      [] message.tag = ServerHeartbeatPacketCode -> << >>
      [] message.tag = EndOfSessionPacketCode -> << >>

DecodeServerTcpPayload(tag, bytes) ==
    LET read ==
            CASE tag = SequencedDataPacketCode -> DecodeSequencedDataPacket(bytes)
              [] tag = DebugPacketCode -> DecodeDebugPacket(bytes)
              [] tag = LoginAcceptedPacketCode -> DecodeLoginAcceptedPacket(bytes)
              [] tag = LoginRejectedPacketCode -> DecodeLoginRejectedPacket(bytes)
              [] tag = ServerHeartbeatPacketCode -> Ok([empty |-> 0], bytes)
              [] tag = EndOfSessionPacketCode -> Ok([empty |-> 0], bytes)
              [] OTHER -> Fail
    IN  IF ~read.ok THEN Fail ELSE Ok([tag |-> tag, body |-> read.value], read.rest)

ZeroServerTcpPayload == [tag |-> SequencedDataPacketCode, body |-> ZeroSequencedDataPacket]

(* Each Server Tcp Payload in turn, at the values the message it names is checked at *)
CheckedServerTcpPayload ==
    { [tag |-> SequencedDataPacketCode, body |-> one] : one \in CheckedSequencedDataPacket }
        \cup { [tag |-> DebugPacketCode, body |-> one] : one \in CheckedDebugPacket }
        \cup { [tag |-> LoginAcceptedPacketCode, body |-> one] : one \in CheckedLoginAcceptedPacket }
        \cup { [tag |-> LoginRejectedPacketCode, body |-> one] : one \in CheckedLoginRejectedPacket }
        \cup { [tag |-> ServerHeartbeatPacketCode, body |-> [empty |-> 0]] }
        \cup { [tag |-> EndOfSessionPacketCode, body |-> [empty |-> 0]] }

(***************************************************************************)
(* Server Packet, framed by Packet Length                                  *)
(***************************************************************************)

ServerPacket ==
    [ serverTcpPayload : ServerTcpPayload ]

EncodeServerPacketBody(message) ==
    EncodeUIntBE(message.serverTcpPayload.tag, 1)
        \o EncodeServerTcpPayload(message.serverTcpPayload)

(* Packet Length counts the bytes it frames, so it is written from them *)
EncodeServerPacket(message) ==
    LET body == EncodeServerPacketBody(message)
    IN  EncodeUIntBE(Len(body), 2) \o body

DecodeServerPacketBody(bytes) ==
    LET serverPacketType == ReadUIntBE(bytes, 1) IN IF ~serverPacketType.ok THEN Fail ELSE
    LET serverTcpPayload == DecodeServerTcpPayload(serverPacketType.value, serverPacketType.rest) IN IF ~serverTcpPayload.ok THEN Fail ELSE
    Ok([ serverTcpPayload |-> serverTcpPayload.value ], serverTcpPayload.rest)

DecodeServerPacket(bytes) ==
    LET length == ReadUIntBE(bytes, 2) IN IF ~length.ok THEN Fail ELSE
    IF Len(length.rest) < length.value THEN Fail ELSE
    LET framed == SubSeq(length.rest, 1, length.value)
        beyond == SubSeq(length.rest, length.value + 1, Len(length.rest))
        body   == DecodeServerPacketBody(framed)
    IN  IF ~body.ok \/ body.rest # << >> THEN Fail ELSE
    Ok(body.value, beyond)

ZeroServerPacket ==
    [ serverTcpPayload |-> ZeroServerTcpPayload ]

(* Server Packet at zero, then each field in turn at the values it is checked at *)
CheckedServerPacket ==
    { ZeroServerPacket }
        \cup { [ZeroServerPacket EXCEPT !.serverTcpPayload = one] : one \in CheckedServerTcpPayload }

(* A run of Server Packet, written one after another *)
RECURSIVE EncodeServerPacketList(_)
EncodeServerPacketList(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeServerPacket(Head(messages)) \o EncodeServerPacketList(Tail(messages))

(* As many Server Packet as the bytes hold, which is what its payload rule states. *)
(* Each one takes bytes off the reader, so the run ends where the data does. *)
RECURSIVE ReadServerPacketAll(_)
ReadServerPacketAll(bytes) ==
    IF bytes = << >>
    THEN Ok(<< >>, << >>)
    ELSE LET one == DecodeServerPacket(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadServerPacketAll(one.rest)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Server Packet of each kind, for the lists that carry them *)
OneServerPacket ==
    { [ZeroServerPacket EXCEPT !.serverTcpPayload = [tag |-> SequencedDataPacketCode, body |-> ZeroSequencedDataPacket]],
      [ZeroServerPacket EXCEPT !.serverTcpPayload = [tag |-> DebugPacketCode, body |-> ZeroDebugPacket]],
      [ZeroServerPacket EXCEPT !.serverTcpPayload = [tag |-> LoginAcceptedPacketCode, body |-> ZeroLoginAcceptedPacket]],
      [ZeroServerPacket EXCEPT !.serverTcpPayload = [tag |-> LoginRejectedPacketCode, body |-> ZeroLoginRejectedPacket]],
      [ZeroServerPacket EXCEPT !.serverTcpPayload = [tag |-> ServerHeartbeatPacketCode, body |-> [empty |-> 0]]],
      [ZeroServerPacket EXCEPT !.serverTcpPayload = [tag |-> EndOfSessionPacketCode, body |-> [empty |-> 0]]] }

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

(* Every Issue Symbol Directory Message decodes back to what was encoded, and leaves nothing over *)
RoundTripIssueSymbolDirectoryMessage ==
    \A message \in CheckedIssueSymbolDirectoryMessage :
        LET read == DecodeIssueSymbolDirectoryMessage(EncodeIssueSymbolDirectoryMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Enhanced Issue Symbol Directory Message decodes back to what was encoded, and leaves nothing over *)
RoundTripEnhancedIssueSymbolDirectoryMessage ==
    \A message \in CheckedEnhancedIssueSymbolDirectoryMessage :
        LET read == DecodeEnhancedIssueSymbolDirectoryMessage(EncodeEnhancedIssueSymbolDirectoryMessage(message))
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

(* Every Market Wide Circuit Breaker Decline Level Message decodes back to what was encoded, and leaves nothing over *)
RoundTripMarketWideCircuitBreakerDeclineLevelMessage ==
    \A message \in CheckedMarketWideCircuitBreakerDeclineLevelMessage :
        LET read == DecodeMarketWideCircuitBreakerDeclineLevelMessage(EncodeMarketWideCircuitBreakerDeclineLevelMessage(message))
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

(* Every Auction Collar Message decodes back to what was encoded, and leaves nothing over *)
RoundTripAuctionCollarMessage ==
    \A message \in CheckedAuctionCollarMessage :
        LET read == DecodeAuctionCollarMessage(EncodeAuctionCollarMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Snapshot Sequence Message decodes back to what was encoded, and leaves nothing over *)
RoundTripSnapshotSequenceMessage ==
    \A message \in CheckedSnapshotSequenceMessage :
        LET read == DecodeSnapshotSequenceMessage(EncodeSnapshotSequenceMessage(message))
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

(* Every End Of Day Message decodes back to what was encoded, and leaves nothing over *)
RoundTripEndOfDayMessage ==
    \A message \in CheckedEndOfDayMessage :
        LET read == DecodeEndOfDayMessage(EncodeEndOfDayMessage(message))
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

(* Every National Bbo Appendage Long Form decodes back to what was encoded, and leaves nothing over *)
RoundTripNationalBboAppendageLongForm ==
    \A message \in CheckedNationalBboAppendageLongForm :
        LET read == DecodeNationalBboAppendageLongForm(EncodeNationalBboAppendageLongForm(message))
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

(* Every Bolo Appendage Mpid Form decodes back to what was encoded, and leaves nothing over *)
RoundTripBoloAppendageMpidForm ==
    \A message \in CheckedBoloAppendageMpidForm :
        LET read == DecodeBoloAppendageMpidForm(EncodeBoloAppendageMpidForm(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Utp Adf Mpid Odd Lot Attachment decodes back to what was encoded, and leaves nothing over *)
RoundTripUtpAdfMpidOddLotAttachment ==
    \A message \in CheckedUtpAdfMpidOddLotAttachment :
        LET read == DecodeUtpAdfMpidOddLotAttachment(EncodeUtpAdfMpidOddLotAttachment(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Utp Combined Quote Message Long Form decodes back to what was encoded, and leaves nothing over *)
RoundTripUtpCombinedQuoteMessageLongForm ==
    \A message \in CheckedUtpCombinedQuoteMessageLongForm :
        LET read == DecodeUtpCombinedQuoteMessageLongForm(EncodeUtpCombinedQuoteMessageLongForm(message))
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

(* Every Utp Adf Mpid Odd Lot Attachment decodes back to what was encoded, and leaves nothing over *)
RoundTripUtpAdfMpidOddLotAttachment2 ==
    \A message \in CheckedUtpAdfMpidOddLotAttachment2 :
        LET read == DecodeUtpAdfMpidOddLotAttachment2(EncodeUtpAdfMpidOddLotAttachment2(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Odd Lot Quote Message Long Form decodes back to what was encoded, and leaves nothing over *)
RoundTripOddLotQuoteMessageLongForm ==
    \A message \in CheckedOddLotQuoteMessageLongForm :
        LET read == DecodeOddLotQuoteMessageLongForm(EncodeOddLotQuoteMessageLongForm(message))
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

(* Every Sequenced Data Packet decodes back to what was encoded, and leaves nothing over *)
RoundTripSequencedDataPacket ==
    \A message \in CheckedSequencedDataPacket :
        LET read == DecodeSequencedDataPacket(EncodeSequencedDataPacket(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Debug Packet decodes back to what was encoded, and leaves nothing over *)
RoundTripDebugPacket ==
    \A message \in CheckedDebugPacket :
        LET read == DecodeDebugPacket(EncodeDebugPacket(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Login Accepted Packet decodes back to what was encoded, and leaves nothing over *)
RoundTripLoginAcceptedPacket ==
    \A message \in CheckedLoginAcceptedPacket :
        LET read == DecodeLoginAcceptedPacket(EncodeLoginAcceptedPacket(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Login Rejected Packet decodes back to what was encoded, and leaves nothing over *)
RoundTripLoginRejectedPacket ==
    \A message \in CheckedLoginRejectedPacket :
        LET read == DecodeLoginRejectedPacket(EncodeLoginRejectedPacket(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Server Packet decodes back to what was encoded, and leaves nothing over *)
RoundTripServerPacket ==
    \A message \in CheckedServerPacket :
        LET read == DecodeServerPacket(EncodeServerPacket(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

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

(* A Nbbo Appendage Indicator is selected by the Nbbo Appendage Indicator it is written under *)
SelectsNbboAppendageIndicatorChoice ==
    \A message \in CheckedNbboAppendageIndicatorChoice :
        LET sent == EncodeNbboAppendageIndicatorChoice(message)
            read == DecodeNbboAppendageIndicatorChoice(message.tag, sent)
        IN  read.ok /\ read.value.tag = message.tag

(* A Finra Adf Mpid Appendage Indicator is selected by the Finra Adf Mpid Appendage Indicator it is written under *)
SelectsFinraAdfMpidAppendageIndicatorChoice ==
    \A message \in CheckedFinraAdfMpidAppendageIndicatorChoice :
        LET sent == EncodeFinraAdfMpidAppendageIndicatorChoice(message)
            read == DecodeFinraAdfMpidAppendageIndicatorChoice(message.tag, sent)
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

(* A Quote Message Payload is selected by the Quote Message Type it is written under *)
SelectsQuoteMessagePayload ==
    \A message \in CheckedQuoteMessagePayload :
        LET sent == EncodeQuoteMessagePayload(message)
            read == DecodeQuoteMessagePayload(message.tag, sent)
        IN  read.ok /\ read.value.tag = message.tag

(* A Category Payload is selected by the Message Category it is written under *)
SelectsCategoryPayload ==
    \A message \in CheckedCategoryPayload :
        LET sent == EncodeCategoryPayload(message)
            read == DecodeCategoryPayload(message.tag, sent)
        IN  read.ok /\ read.value.tag = message.tag

(* A Server Tcp Payload is selected by the Server Packet Type it is written under *)
SelectsServerTcpPayload ==
    \A message \in CheckedServerTcpPayload :
        LET sent == EncodeServerTcpPayload(message)
            read == DecodeServerTcpPayload(message.tag, sent)
        IN  read.ok /\ read.value.tag = message.tag

(* Packet Length is written from the bytes it frames *)
FramesServerPacket ==
    \A message \in CheckedServerPacket :
        LET bytes == EncodeServerPacket(message)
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

(* Issue Symbol Directory Message laid out: what each field holds, and the bytes the model sends it as *)
LaidIssueSymbolDirectoryMessage ==
    << [ value |-> [ marketCenterOriginator      |-> Placed(1, 1),
                     subMarketCenterId           |-> Placed(2, 1),
                     sipTimestamp                |-> Placed(3, 8),
                     timestamp1                  |-> Placed(11, 8),
                     participantToken            |-> Placed(19, 8),
                     symbol                      |-> Placed(27, 11),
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

(* Enhanced Issue Symbol Directory Message laid out: what each field holds, and the bytes the model sends it as *)
LaidEnhancedIssueSymbolDirectoryMessage ==
    << [ value |-> [ marketCenterOriginator                  |-> Placed(1, 1),
                     subMarketCenterId                       |-> Placed(2, 1),
                     sipTimestamp                            |-> Placed(3, 8),
                     timestamp1                              |-> Placed(11, 8),
                     participantToken                        |-> Placed(19, 8),
                     symbol                                  |-> Placed(27, 11),
                     oldSymbol                               |-> Placed(38, 11),
                     issueName                               |-> Placed(49, 30),
                     issueType                               |-> Placed(79, 1),
                     issueSubtype                            |-> Placed(80, 2),
                     marketTier                              |-> Placed(82, 1),
                     authenticity                            |-> Placed(83, 1),
                     shortSaleThresholdIndicator             |-> Placed(84, 1),
                     roundLotSize                            |-> Placed(85, 2),
                     financialStatusIndicator                |-> Placed(87, 1),
                     etpIndicator                            |-> Placed(88, 1),
                     newIssueIndicator                       |-> Placed(89, 1),
                     mpiTick                                 |-> Placed(90, 1),
                     tradingState                            |-> Placed(91, 1),
                     haltReason                              |-> Placed(92, 6),
                     regShoAction                            |-> Placed(98, 1),
                     consolidatedPriorDayClosePrice          |-> Placed(99, 8),
                     listingMarketOfficialPriorDayClosePrice |-> Placed(107, 8) ],
         sent  |-> Placed(1, 114) ] >>

(* Enhanced Issue Symbol Directory Message writes every byte where the model places it, and reads it from there *)
LayoutEnhancedIssueSymbolDirectoryMessage ==
    \A at \in DOMAIN LaidEnhancedIssueSymbolDirectoryMessage :
        LET laid == LaidEnhancedIssueSymbolDirectoryMessage[at]
            read == DecodeEnhancedIssueSymbolDirectoryMessage(laid.sent)
        IN  /\ EncodeEnhancedIssueSymbolDirectoryMessage(laid.value) = laid.sent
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
                     symbol                 |-> Placed(27, 11),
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

(* Cross Sro Trading Action Message laid out: what each field holds, and the bytes the model sends it as *)
LaidCrossSroTradingActionMessage ==
    << [ value |-> [ marketCenterOriginator      |-> Placed(1, 1),
                     subMarketCenterId           |-> Placed(2, 1),
                     sipTimestamp                |-> Placed(3, 8),
                     timestamp1                  |-> Placed(11, 8),
                     participantToken            |-> Placed(19, 8),
                     symbol                      |-> Placed(27, 11),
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
                     symbol                 |-> Placed(27, 11),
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

(* Limit Up Limit Down Price Band Message laid out: what each field holds, and the bytes the model sends it as *)
LaidLimitUpLimitDownPriceBandMessage ==
    << [ value |-> [ marketCenterOriginator     |-> Placed(1, 1),
                     subMarketCenterId          |-> Placed(2, 1),
                     sipTimestamp               |-> Placed(3, 8),
                     timestamp1                 |-> Placed(11, 8),
                     participantToken           |-> Placed(19, 8),
                     symbol                     |-> Placed(27, 11),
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

(* Auction Collar Message laid out: what each field holds, and the bytes the model sends it as *)
LaidAuctionCollarMessage ==
    << [ value |-> [ marketCenterOriginator      |-> Placed(1, 1),
                     subMarketCenterId           |-> Placed(2, 1),
                     sipTimestamp                |-> Placed(3, 8),
                     timestamp1                  |-> Placed(11, 8),
                     participantToken            |-> Placed(19, 8),
                     symbol                      |-> Placed(27, 11),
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

(* Snapshot Sequence Message laid out: what each field holds, and the bytes the model sends it as *)
LaidSnapshotSequenceMessage ==
    << [ value |-> [ marketCenterOriginator |-> Placed(1, 1),
                     subMarketCenterId      |-> Placed(2, 1),
                     sipTimestamp           |-> Placed(3, 8),
                     timestamp1             |-> Placed(11, 8),
                     participantToken       |-> Placed(19, 8),
                     sequenceNumber         |-> Placed(27, 8) ],
         sent  |-> Placed(1, 34) ] >>

(* Snapshot Sequence Message writes every byte where the model places it, and reads it from there *)
LayoutSnapshotSequenceMessage ==
    \A at \in DOMAIN LaidSnapshotSequenceMessage :
        LET laid == LaidSnapshotSequenceMessage[at]
            read == DecodeSnapshotSequenceMessage(laid.sent)
        IN  /\ EncodeSnapshotSequenceMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Administrative Message laid out: what each field holds, and the bytes the model sends it as *)
LaidAdministrativeMessage ==
    << [ value |-> [ administrativeMessagePayload |-> [tag |-> IssueSymbolDirectoryMessageCode, body |-> LaidIssueSymbolDirectoryMessage[1].value] ],
         sent  |-> <<66>> \o LaidIssueSymbolDirectoryMessage[1].sent ],
       [ value |-> [ administrativeMessagePayload |-> [tag |-> EnhancedIssueSymbolDirectoryMessageCode, body |-> LaidEnhancedIssueSymbolDirectoryMessage[1].value] ],
         sent  |-> <<70>> \o LaidEnhancedIssueSymbolDirectoryMessage[1].sent ],
       [ value |-> [ administrativeMessagePayload |-> [tag |-> RegShoShortSalePriceTestRestrictedIndicatorMessageCode, body |-> LaidRegShoShortSalePriceTestRestrictedIndicatorMessage[1].value] ],
         sent  |-> <<86>> \o LaidRegShoShortSalePriceTestRestrictedIndicatorMessage[1].sent ],
       [ value |-> [ administrativeMessagePayload |-> [tag |-> CrossSroTradingActionMessageCode, body |-> LaidCrossSroTradingActionMessage[1].value] ],
         sent  |-> <<72>> \o LaidCrossSroTradingActionMessage[1].sent ],
       [ value |-> [ administrativeMessagePayload |-> [tag |-> MarketCenterTradingActionMessageCode, body |-> LaidMarketCenterTradingActionMessage[1].value] ],
         sent  |-> <<75>> \o LaidMarketCenterTradingActionMessage[1].sent ],
       [ value |-> [ administrativeMessagePayload |-> [tag |-> MarketWideCircuitBreakerDeclineLevelMessageCode, body |-> LaidMarketWideCircuitBreakerDeclineLevelMessage[1].value] ],
         sent  |-> <<67>> \o LaidMarketWideCircuitBreakerDeclineLevelMessage[1].sent ],
       [ value |-> [ administrativeMessagePayload |-> [tag |-> LimitUpLimitDownPriceBandMessageCode, body |-> LaidLimitUpLimitDownPriceBandMessage[1].value] ],
         sent  |-> <<80>> \o LaidLimitUpLimitDownPriceBandMessage[1].sent ],
       [ value |-> [ administrativeMessagePayload |-> [tag |-> AuctionCollarMessageCode, body |-> LaidAuctionCollarMessage[1].value] ],
         sent  |-> <<69>> \o LaidAuctionCollarMessage[1].sent ],
       [ value |-> [ administrativeMessagePayload |-> [tag |-> SnapshotSequenceMessageCode, body |-> LaidSnapshotSequenceMessage[1].value] ],
         sent  |-> <<83>> \o LaidSnapshotSequenceMessage[1].sent ] >>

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

(* Control Message laid out: what each field holds, and the bytes the model sends it as *)
LaidControlMessage ==
    << [ value |-> [ controlMessagePayload |-> [tag |-> StartOfDayMessageCode, body |-> LaidStartOfDayMessage[1].value] ],
         sent  |-> <<73>> \o LaidStartOfDayMessage[1].sent ],
       [ value |-> [ controlMessagePayload |-> [tag |-> MarketSessionOpenMessageCode, body |-> LaidMarketSessionOpenMessage[1].value] ],
         sent  |-> <<79>> \o LaidMarketSessionOpenMessage[1].sent ],
       [ value |-> [ controlMessagePayload |-> [tag |-> MarketSessionCloseMessageCode, body |-> LaidMarketSessionCloseMessage[1].value] ],
         sent  |-> <<67>> \o LaidMarketSessionCloseMessage[1].sent ],
       [ value |-> [ controlMessagePayload |-> [tag |-> EndOfDayMessageCode, body |-> LaidEndOfDayMessage[1].value] ],
         sent  |-> <<74>> \o LaidEndOfDayMessage[1].sent ],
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

(* National Bbo Appendage Long Form laid out: what each field holds, and the bytes the model sends it as *)
LaidNationalBboAppendageLongForm ==
    << [ value |-> [ nbboQuoteCondition          |-> Placed(1, 1),
                     nationalBestBidMarketCenter |-> Placed(2, 1),
                     nationalBestBidPrice        |-> Placed(3, 8),
                     nationalBestBidSize         |-> Placed(11, 4),
                     nationalBestAskMarketCenter |-> Placed(15, 1),
                     nationalBestAskPrice        |-> Placed(16, 8),
                     nationalBestAskSize         |-> Placed(24, 4) ],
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

(* Bolo Appendage Mpid Form laid out: what each field holds, and the bytes the model sends it as *)
LaidBoloAppendageMpidForm ==
    << [ value |-> [ boloBestBidMarketCenter                |-> Placed(1, 1),
                     boloBidPrice                           |-> Placed(2, 8),
                     boloBidSize                            |-> Placed(10, 2),
                     boloBestAskMarketCenter                |-> Placed(12, 1),
                     boloAskPrice                           |-> Placed(13, 8),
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

(* Utp Adf Mpid Odd Lot Attachment laid out: what each field holds, and the bytes the model sends it as *)
LaidUtpAdfMpidOddLotAttachment ==
    << [ value |-> [ marketCenterId                 |-> Placed(1, 1),
                     side                           |-> Placed(2, 1),
                     oddLotPrice                    |-> Placed(3, 8),
                     sharesAtOddLotPrice            |-> Placed(11, 2),
                     adfMarketParticipantIdentifier |-> Placed(13, 4) ],
         sent  |-> Placed(1, 16) ] >>

(* Utp Adf Mpid Odd Lot Attachment writes every byte where the model places it, and reads it from there *)
LayoutUtpAdfMpidOddLotAttachment ==
    \A at \in DOMAIN LaidUtpAdfMpidOddLotAttachment :
        LET laid == LaidUtpAdfMpidOddLotAttachment[at]
            read == DecodeUtpAdfMpidOddLotAttachment(laid.sent)
        IN  /\ EncodeUtpAdfMpidOddLotAttachment(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Utp Combined Quote Message Long Form laid out: what each field holds, and the bytes the model sends it as *)
LaidUtpCombinedQuoteMessageLongForm ==
    LET first ==
            [ marketCenterOriginator               |-> Placed(1, 1),
              subMarketCenterId                    |-> Placed(2, 1),
              sipTimestamp                         |-> Placed(3, 8),
              timestamp1                           |-> Placed(11, 8),
              participantToken                     |-> Placed(19, 8),
              finraAdfTimestamp                    |-> Placed(27, 8),
              symbol                               |-> Placed(35, 11),
              bidPrice                             |-> Placed(46, 8),
              bidSize                              |-> Placed(54, 4),
              askPrice                             |-> Placed(58, 8),
              askSize                              |-> Placed(66, 4),
              quoteCondition                       |-> Placed(70, 1),
              sipGeneratedUpdateFlag               |-> Placed(71, 1),
              luldBboIndicator                     |-> Placed(72, 1),
              retailInterestIndicator              |-> Placed(73, 1),
              luldNationalBboIndicator             |-> Placed(75, 1),
              oddLotAttachmentCount                |-> 20304,
              nbboAppendageIndicatorChoice         |-> [tag |-> NationalBboAppendageLongFormCode, body |-> LaidNationalBboAppendageLongForm[1].value],
              finraAdfMpidAppendageIndicatorChoice |-> [tag |-> FinraAdfMpidAppendageCode, body |-> LaidFinraAdfMpidAppendage[1].value],
              boloAppendageIndicatorChoice         |-> [tag |-> BoloAppendageMpidFormCode, body |-> LaidBoloAppendageMpidForm[1].value],
              oddLotAttachmentTypeChoice           |-> [tag |-> UtpAdfMpidOddLotAttachmentCode, body |-> LaidUtpAdfMpidOddLotAttachment[1].value] ]
    IN
    << [ value |-> first,
         sent  |-> Placed(1, 73) \o <<51>> \o Placed(75, 1) \o <<50, 53, 53, 79, 80>> \o LaidNationalBboAppendageLongForm[1].sent \o LaidFinraAdfMpidAppendage[1].sent \o LaidBoloAppendageMpidForm[1].sent \o LaidUtpAdfMpidOddLotAttachment[1].sent ],
       [ value |-> [first EXCEPT !.nbboAppendageIndicatorChoice = [tag |-> NbboAppendageIndicatorNoneCode, body |-> [empty |-> 0]]],
         sent  |-> Placed(1, 73) \o <<0>> \o Placed(75, 1) \o <<50, 53, 53, 79, 80>> \o LaidFinraAdfMpidAppendage[1].sent \o LaidBoloAppendageMpidForm[1].sent \o LaidUtpAdfMpidOddLotAttachment[1].sent ],
       [ value |-> [first EXCEPT !.finraAdfMpidAppendageIndicatorChoice = [tag |-> FinraAdfMpidAppendageIndicatorNoneCode, body |-> [empty |-> 0]]],
         sent  |-> Placed(1, 73) \o <<51>> \o Placed(75, 1) \o <<0, 53, 53, 79, 80>> \o LaidNationalBboAppendageLongForm[1].sent \o LaidBoloAppendageMpidForm[1].sent \o LaidUtpAdfMpidOddLotAttachment[1].sent ],
       [ value |-> [first EXCEPT !.boloAppendageIndicatorChoice = [tag |-> BoloAppendageIndicatorNoneCode, body |-> [empty |-> 0]]],
         sent  |-> Placed(1, 73) \o <<51>> \o Placed(75, 1) \o <<50, 0, 53, 79, 80>> \o LaidNationalBboAppendageLongForm[1].sent \o LaidFinraAdfMpidAppendage[1].sent \o LaidUtpAdfMpidOddLotAttachment[1].sent ],
       [ value |-> [first EXCEPT !.oddLotAttachmentTypeChoice = [tag |-> OddLotAttachmentTypeNoneCode, body |-> [empty |-> 0]]],
         sent  |-> Placed(1, 73) \o <<51>> \o Placed(75, 1) \o <<50, 53, 0, 79, 80>> \o LaidNationalBboAppendageLongForm[1].sent \o LaidFinraAdfMpidAppendage[1].sent \o LaidBoloAppendageMpidForm[1].sent ] >>

(* Utp Combined Quote Message Long Form writes every byte where the model places it, and reads it from there *)
LayoutUtpCombinedQuoteMessageLongForm ==
    \A at \in DOMAIN LaidUtpCombinedQuoteMessageLongForm :
        LET laid == LaidUtpCombinedQuoteMessageLongForm[at]
            read == DecodeUtpCombinedQuoteMessageLongForm(laid.sent)
        IN  /\ EncodeUtpCombinedQuoteMessageLongForm(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Bolo Appendage Mpid Form laid out: what each field holds, and the bytes the model sends it as *)
LaidBoloAppendageMpidForm2 ==
    << [ value |-> [ boloBestBidMarketCenter                |-> Placed(1, 1),
                     boloBidPrice                           |-> Placed(2, 8),
                     boloBidSize                            |-> Placed(10, 2),
                     boloBestAskMarketCenter                |-> Placed(12, 1),
                     boloAskPrice                           |-> Placed(13, 8),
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

(* Utp Adf Mpid Odd Lot Attachment laid out: what each field holds, and the bytes the model sends it as *)
LaidUtpAdfMpidOddLotAttachment2 ==
    << [ value |-> [ marketCenterId                 |-> Placed(1, 1),
                     side                           |-> Placed(2, 1),
                     oddLotPrice                    |-> Placed(3, 8),
                     sharesAtOddLotPrice            |-> Placed(11, 2),
                     adfMarketParticipantIdentifier |-> Placed(13, 4) ],
         sent  |-> Placed(1, 16) ] >>

(* Utp Adf Mpid Odd Lot Attachment writes every byte where the model places it, and reads it from there *)
LayoutUtpAdfMpidOddLotAttachment2 ==
    \A at \in DOMAIN LaidUtpAdfMpidOddLotAttachment2 :
        LET laid == LaidUtpAdfMpidOddLotAttachment2[at]
            read == DecodeUtpAdfMpidOddLotAttachment2(laid.sent)
        IN  /\ EncodeUtpAdfMpidOddLotAttachment2(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Odd Lot Quote Message Long Form laid out: what each field holds, and the bytes the model sends it as *)
LaidOddLotQuoteMessageLongForm ==
    LET first ==
            [ marketCenterOriginator       |-> Placed(1, 1),
              subMarketCenterId            |-> Placed(2, 1),
              sipTimestamp                 |-> Placed(3, 8),
              timestamp1                   |-> Placed(11, 8),
              participantToken             |-> Placed(19, 8),
              adfTimestamp                 |-> Placed(27, 8),
              symbol                       |-> Placed(35, 11),
              sipGeneratedUpdateFlag       |-> Placed(46, 1),
              oddLotAttachmentCount        |-> 12594,
              boloAppendageIndicatorChoice |-> [tag |-> BoloAppendageMpidFormCode2, body |-> LaidBoloAppendageMpidForm2[1].value],
              oddLotAttachmentTypeChoice   |-> [tag |-> UtpAdfMpidOddLotAttachmentCode2, body |-> LaidUtpAdfMpidOddLotAttachment2[1].value] ]
    IN
    << [ value |-> first,
         sent  |-> Placed(1, 46) \o <<53, 53, 49, 50>> \o LaidBoloAppendageMpidForm2[1].sent \o LaidUtpAdfMpidOddLotAttachment2[1].sent ],
       [ value |-> [first EXCEPT !.boloAppendageIndicatorChoice = [tag |-> BoloAppendageIndicatorNoneCode2, body |-> [empty |-> 0]]],
         sent  |-> Placed(1, 46) \o <<0, 53, 49, 50>> \o LaidUtpAdfMpidOddLotAttachment2[1].sent ],
       [ value |-> [first EXCEPT !.oddLotAttachmentTypeChoice = [tag |-> OddLotAttachmentTypeNoneCode2, body |-> [empty |-> 0]]],
         sent  |-> Placed(1, 46) \o <<53, 0, 49, 50>> \o LaidBoloAppendageMpidForm2[1].sent ] >>

(* Odd Lot Quote Message Long Form writes every byte where the model places it, and reads it from there *)
LayoutOddLotQuoteMessageLongForm ==
    \A at \in DOMAIN LaidOddLotQuoteMessageLongForm :
        LET laid == LaidOddLotQuoteMessageLongForm[at]
            read == DecodeOddLotQuoteMessageLongForm(laid.sent)
        IN  /\ EncodeOddLotQuoteMessageLongForm(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Quote Message laid out: what each field holds, and the bytes the model sends it as *)
LaidQuoteMessage ==
    << [ value |-> [ quoteMessagePayload |-> [tag |-> UtpCombinedQuoteMessageLongFormCode, body |-> LaidUtpCombinedQuoteMessageLongForm[1].value] ],
         sent  |-> <<68>> \o LaidUtpCombinedQuoteMessageLongForm[1].sent ],
       [ value |-> [ quoteMessagePayload |-> [tag |-> OddLotQuoteMessageLongFormCode, body |-> LaidOddLotQuoteMessageLongForm[1].value] ],
         sent  |-> <<66>> \o LaidOddLotQuoteMessageLongForm[1].sent ] >>

(* Quote Message writes every byte where the model places it, and reads it from there *)
LayoutQuoteMessage ==
    \A at \in DOMAIN LaidQuoteMessage :
        LET laid == LaidQuoteMessage[at]
            read == DecodeQuoteMessage(laid.sent)
        IN  /\ EncodeQuoteMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Sequenced Data Packet laid out: what each field holds, and the bytes the model sends it as *)
LaidSequencedDataPacket ==
    LET first ==
            [ version         |-> Placed(1, 1),
              categoryPayload |-> [tag |-> AdministrativeMessageCode, body |-> LaidAdministrativeMessage[1].value] ]
    IN
    << [ value |-> first,
         sent  |-> Placed(1, 1) \o <<65>> \o LaidAdministrativeMessage[1].sent ],
       [ value |-> [first EXCEPT !.categoryPayload = [tag |-> ControlMessageCode, body |-> LaidControlMessage[1].value]],
         sent  |-> Placed(1, 1) \o <<67>> \o LaidControlMessage[1].sent ],
       [ value |-> [first EXCEPT !.categoryPayload = [tag |-> QuoteMessageCode, body |-> LaidQuoteMessage[1].value]],
         sent  |-> Placed(1, 1) \o <<81>> \o LaidQuoteMessage[1].sent ] >>

(* Sequenced Data Packet writes every byte where the model places it, and reads it from there *)
LayoutSequencedDataPacket ==
    \A at \in DOMAIN LaidSequencedDataPacket :
        LET laid == LaidSequencedDataPacket[at]
            read == DecodeSequencedDataPacket(laid.sent)
        IN  /\ EncodeSequencedDataPacket(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Debug Packet laid out: what each field holds, and the bytes the model sends it as *)
LaidDebugPacket ==
    << [ value |-> [ debugText |-> Placed(1, 3) ],
         sent  |-> Placed(1, 3) ] >>

(* Debug Packet writes every byte where the model places it, and reads it from there *)
LayoutDebugPacket ==
    \A at \in DOMAIN LaidDebugPacket :
        LET laid == LaidDebugPacket[at]
            read == DecodeDebugPacket(laid.sent)
        IN  /\ EncodeDebugPacket(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Login Accepted Packet laid out: what each field holds, and the bytes the model sends it as *)
LaidLoginAcceptedPacket ==
    << [ value |-> [ acceptedSession        |-> Placed(1, 10),
                     acceptedSequenceNumber |-> Placed(11, 20) ],
         sent  |-> Placed(1, 30) ] >>

(* Login Accepted Packet writes every byte where the model places it, and reads it from there *)
LayoutLoginAcceptedPacket ==
    \A at \in DOMAIN LaidLoginAcceptedPacket :
        LET laid == LaidLoginAcceptedPacket[at]
            read == DecodeLoginAcceptedPacket(laid.sent)
        IN  /\ EncodeLoginAcceptedPacket(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Login Rejected Packet laid out: what each field holds, and the bytes the model sends it as *)
LaidLoginRejectedPacket ==
    << [ value |-> [ rejectReasonCode |-> Placed(1, 1) ],
         sent  |-> Placed(1, 1) ] >>

(* Login Rejected Packet writes every byte where the model places it, and reads it from there *)
LayoutLoginRejectedPacket ==
    \A at \in DOMAIN LaidLoginRejectedPacket :
        LET laid == LaidLoginRejectedPacket[at]
            read == DecodeLoginRejectedPacket(laid.sent)
        IN  /\ EncodeLoginRejectedPacket(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Server Packet laid out: what each field holds, and the bytes the model sends it as *)
LaidServerPacket ==
    << [ value |-> [ serverTcpPayload |-> [tag |-> SequencedDataPacketCode, body |-> LaidSequencedDataPacket[1].value] ],
         sent  |-> <<0, 91, 83>> \o LaidSequencedDataPacket[1].sent ],
       [ value |-> [ serverTcpPayload |-> [tag |-> DebugPacketCode, body |-> LaidDebugPacket[1].value] ],
         sent  |-> <<0, 4, 43>> \o LaidDebugPacket[1].sent ],
       [ value |-> [ serverTcpPayload |-> [tag |-> LoginAcceptedPacketCode, body |-> LaidLoginAcceptedPacket[1].value] ],
         sent  |-> <<0, 31, 65>> \o LaidLoginAcceptedPacket[1].sent ],
       [ value |-> [ serverTcpPayload |-> [tag |-> LoginRejectedPacketCode, body |-> LaidLoginRejectedPacket[1].value] ],
         sent  |-> <<0, 2, 74>> \o LaidLoginRejectedPacket[1].sent ],
       [ value |-> [ serverTcpPayload |-> [tag |-> ServerHeartbeatPacketCode, body |-> [empty |-> 0]] ],
         sent  |-> <<0, 1, 72>> ],
       [ value |-> [ serverTcpPayload |-> [tag |-> EndOfSessionPacketCode, body |-> [empty |-> 0]] ],
         sent  |-> <<0, 1, 90>> ] >>

(* Server Packet writes every byte where the model places it, and reads it from there *)
LayoutServerPacket ==
    \A at \in DOMAIN LaidServerPacket :
        LET laid == LaidServerPacket[at]
            read == DecodeServerPacket(laid.sent)
        IN  /\ EncodeServerPacket(laid.value) = laid.sent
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

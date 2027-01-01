---------------------- MODULE Siac_Cqs_Output_v2_11_b ----------------------
(***************************************************************************)
(* The Securities Industry Automation Corporation  v2.11.b                 *)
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
(* Note: a National Bbo Indicator of any value but 81 or 68 or 85 or 80 or *)
(* 67 or 84 carries none of them.                                          *)
(*                                                                         *)
(* Note: a Bolo Indicator of any value but 77 or 67 carries none of them.  *)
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
(* SIP Block Timestamp: 8 bytes                                            *)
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

(* SIP Block Timestamp at zero, then each field in turn at the values it is checked at *)
CheckedSipBlockTimestamp ==
    { ZeroSipBlockTimestamp }
        \cup { [ZeroSipBlockTimestamp EXCEPT !.seconds = one] : one \in Sample(4) }
        \cup { [ZeroSipBlockTimestamp EXCEPT !.nanoseconds = one] : one \in Sample(4) }

(***************************************************************************)
(* Timestamp 1: 8 bytes                                                    *)
(***************************************************************************)

Timestamp1 ==
    [ seconds     : Sample(4),
      nanoseconds : Sample(4) ]

EncodeTimestamp1(message) ==
    message.seconds
        \o message.nanoseconds

DecodeTimestamp1(bytes) ==
    LET seconds == ReadBytes(bytes, 4) IN IF ~seconds.ok THEN Fail ELSE
    LET nanoseconds == ReadBytes(seconds.rest, 4) IN IF ~nanoseconds.ok THEN Fail ELSE
    Ok([ seconds     |-> seconds.value,
         nanoseconds |-> nanoseconds.value ], nanoseconds.rest)

ZeroTimestamp1 ==
    [ seconds     |-> [i \in 1 .. 4 |-> 0],
      nanoseconds |-> [i \in 1 .. 4 |-> 0] ]

(* Timestamp 1 at zero, then each field in turn at the values it is checked at *)
CheckedTimestamp1 ==
    { ZeroTimestamp1 }
        \cup { [ZeroTimestamp1 EXCEPT !.seconds = one] : one \in Sample(4) }
        \cup { [ZeroTimestamp1 EXCEPT !.nanoseconds = one] : one \in Sample(4) }

(***************************************************************************)
(* Symbol Reference Data Message: 205 bytes                                *)
(***************************************************************************)

SymbolReferenceDataMessage ==
    [ participantId                            : Sample(1),
      timestamp1                               : Timestamp1,
      messageId                                : Sample(1),
      transactionId                            : Sample(4),
      participantReferenceNumber               : Sample(8),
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
        \o EncodeTimestamp1(message.timestamp1)
        \o message.messageId
        \o message.transactionId
        \o message.participantReferenceNumber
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
    LET timestamp1 == DecodeTimestamp1(participantId.rest) IN IF ~timestamp1.ok THEN Fail ELSE
    LET messageId == ReadBytes(timestamp1.rest, 1) IN IF ~messageId.ok THEN Fail ELSE
    LET transactionId == ReadBytes(messageId.rest, 4) IN IF ~transactionId.ok THEN Fail ELSE
    LET participantReferenceNumber == ReadBytes(transactionId.rest, 8) IN IF ~participantReferenceNumber.ok THEN Fail ELSE
    LET securitySymbol == ReadBytes(participantReferenceNumber.rest, 11) IN IF ~securitySymbol.ok THEN Fail ELSE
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
         timestamp1                               |-> timestamp1.value,
         messageId                                |-> messageId.value,
         transactionId                            |-> transactionId.value,
         participantReferenceNumber               |-> participantReferenceNumber.value,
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
      timestamp1                               |-> ZeroTimestamp1,
      messageId                                |-> [i \in 1 .. 1 |-> 0],
      transactionId                            |-> [i \in 1 .. 4 |-> 0],
      participantReferenceNumber               |-> [i \in 1 .. 8 |-> 0],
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
        \cup { [ZeroSymbolReferenceDataMessage EXCEPT !.timestamp1 = one] : one \in CheckedTimestamp1 }
        \cup { [ZeroSymbolReferenceDataMessage EXCEPT !.messageId = one] : one \in Sample(1) }
        \cup { [ZeroSymbolReferenceDataMessage EXCEPT !.transactionId = one] : one \in Sample(4) }
        \cup { [ZeroSymbolReferenceDataMessage EXCEPT !.participantReferenceNumber = one] : one \in Sample(8) }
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
(* Administrative Message Payload, selected by Administrative Message Type *)
(***************************************************************************)

SymbolReferenceDataMessageCode == 83  \* "S"

AdministrativeMessagePayload ==
    [ tag : {SymbolReferenceDataMessageCode}, body : SymbolReferenceDataMessage ]

EncodeAdministrativeMessagePayload(message) ==
    CASE message.tag = SymbolReferenceDataMessageCode -> EncodeSymbolReferenceDataMessage(message.body)

DecodeAdministrativeMessagePayload(tag, bytes) ==
    LET read ==
            CASE tag = SymbolReferenceDataMessageCode -> DecodeSymbolReferenceDataMessage(bytes)
              [] OTHER -> Fail
    IN  IF ~read.ok THEN Fail ELSE Ok([tag |-> tag, body |-> read.value], read.rest)

ZeroAdministrativeMessagePayload == [tag |-> SymbolReferenceDataMessageCode, body |-> ZeroSymbolReferenceDataMessage]

(* Each Administrative Message Payload in turn, at the values the message it names is checked at *)
CheckedAdministrativeMessagePayload ==
    { [tag |-> SymbolReferenceDataMessageCode, body |-> one] : one \in CheckedSymbolReferenceDataMessage }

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
(* Timestamp 1: 8 bytes                                                    *)
(***************************************************************************)

Timestamp12 ==
    [ seconds     : Sample(4),
      nanoseconds : Sample(4) ]

EncodeTimestamp12(message) ==
    message.seconds
        \o message.nanoseconds

DecodeTimestamp12(bytes) ==
    LET seconds == ReadBytes(bytes, 4) IN IF ~seconds.ok THEN Fail ELSE
    LET nanoseconds == ReadBytes(seconds.rest, 4) IN IF ~nanoseconds.ok THEN Fail ELSE
    Ok([ seconds     |-> seconds.value,
         nanoseconds |-> nanoseconds.value ], nanoseconds.rest)

ZeroTimestamp12 ==
    [ seconds     |-> [i \in 1 .. 4 |-> 0],
      nanoseconds |-> [i \in 1 .. 4 |-> 0] ]

(* Timestamp 1 at zero, then each field in turn at the values it is checked at *)
CheckedTimestamp12 ==
    { ZeroTimestamp12 }
        \cup { [ZeroTimestamp12 EXCEPT !.seconds = one] : one \in Sample(4) }
        \cup { [ZeroTimestamp12 EXCEPT !.nanoseconds = one] : one \in Sample(4) }

(***************************************************************************)
(* Start Of Day Message: 22 bytes                                          *)
(***************************************************************************)

StartOfDayMessage ==
    [ participantId              : Sample(1),
      timestamp1                 : Timestamp12,
      messageId                  : Sample(1),
      transactionId              : Sample(4),
      participantReferenceNumber : Sample(8) ]

EncodeStartOfDayMessage(message) ==
    message.participantId
        \o EncodeTimestamp12(message.timestamp1)
        \o message.messageId
        \o message.transactionId
        \o message.participantReferenceNumber

DecodeStartOfDayMessage(bytes) ==
    LET participantId == ReadBytes(bytes, 1) IN IF ~participantId.ok THEN Fail ELSE
    LET timestamp1 == DecodeTimestamp12(participantId.rest) IN IF ~timestamp1.ok THEN Fail ELSE
    LET messageId == ReadBytes(timestamp1.rest, 1) IN IF ~messageId.ok THEN Fail ELSE
    LET transactionId == ReadBytes(messageId.rest, 4) IN IF ~transactionId.ok THEN Fail ELSE
    LET participantReferenceNumber == ReadBytes(transactionId.rest, 8) IN IF ~participantReferenceNumber.ok THEN Fail ELSE
    Ok([ participantId              |-> participantId.value,
         timestamp1                 |-> timestamp1.value,
         messageId                  |-> messageId.value,
         transactionId              |-> transactionId.value,
         participantReferenceNumber |-> participantReferenceNumber.value ], participantReferenceNumber.rest)

ZeroStartOfDayMessage ==
    [ participantId              |-> [i \in 1 .. 1 |-> 0],
      timestamp1                 |-> ZeroTimestamp12,
      messageId                  |-> [i \in 1 .. 1 |-> 0],
      transactionId              |-> [i \in 1 .. 4 |-> 0],
      participantReferenceNumber |-> [i \in 1 .. 8 |-> 0] ]

(* Start Of Day Message at zero, then each field in turn at the values it is checked at *)
CheckedStartOfDayMessage ==
    { ZeroStartOfDayMessage }
        \cup { [ZeroStartOfDayMessage EXCEPT !.participantId = one] : one \in Sample(1) }
        \cup { [ZeroStartOfDayMessage EXCEPT !.timestamp1 = one] : one \in CheckedTimestamp12 }
        \cup { [ZeroStartOfDayMessage EXCEPT !.messageId = one] : one \in Sample(1) }
        \cup { [ZeroStartOfDayMessage EXCEPT !.transactionId = one] : one \in Sample(4) }
        \cup { [ZeroStartOfDayMessage EXCEPT !.participantReferenceNumber = one] : one \in Sample(8) }

(***************************************************************************)
(* Timestamp 1: 8 bytes                                                    *)
(***************************************************************************)

Timestamp13 ==
    [ seconds     : Sample(4),
      nanoseconds : Sample(4) ]

EncodeTimestamp13(message) ==
    message.seconds
        \o message.nanoseconds

DecodeTimestamp13(bytes) ==
    LET seconds == ReadBytes(bytes, 4) IN IF ~seconds.ok THEN Fail ELSE
    LET nanoseconds == ReadBytes(seconds.rest, 4) IN IF ~nanoseconds.ok THEN Fail ELSE
    Ok([ seconds     |-> seconds.value,
         nanoseconds |-> nanoseconds.value ], nanoseconds.rest)

ZeroTimestamp13 ==
    [ seconds     |-> [i \in 1 .. 4 |-> 0],
      nanoseconds |-> [i \in 1 .. 4 |-> 0] ]

(* Timestamp 1 at zero, then each field in turn at the values it is checked at *)
CheckedTimestamp13 ==
    { ZeroTimestamp13 }
        \cup { [ZeroTimestamp13 EXCEPT !.seconds = one] : one \in Sample(4) }
        \cup { [ZeroTimestamp13 EXCEPT !.nanoseconds = one] : one \in Sample(4) }

(***************************************************************************)
(* Finra Close Message: 22 bytes                                           *)
(***************************************************************************)

FinraCloseMessage ==
    [ participantId              : Sample(1),
      timestamp1                 : Timestamp13,
      messageId                  : Sample(1),
      transactionId              : Sample(4),
      participantReferenceNumber : Sample(8) ]

EncodeFinraCloseMessage(message) ==
    message.participantId
        \o EncodeTimestamp13(message.timestamp1)
        \o message.messageId
        \o message.transactionId
        \o message.participantReferenceNumber

DecodeFinraCloseMessage(bytes) ==
    LET participantId == ReadBytes(bytes, 1) IN IF ~participantId.ok THEN Fail ELSE
    LET timestamp1 == DecodeTimestamp13(participantId.rest) IN IF ~timestamp1.ok THEN Fail ELSE
    LET messageId == ReadBytes(timestamp1.rest, 1) IN IF ~messageId.ok THEN Fail ELSE
    LET transactionId == ReadBytes(messageId.rest, 4) IN IF ~transactionId.ok THEN Fail ELSE
    LET participantReferenceNumber == ReadBytes(transactionId.rest, 8) IN IF ~participantReferenceNumber.ok THEN Fail ELSE
    Ok([ participantId              |-> participantId.value,
         timestamp1                 |-> timestamp1.value,
         messageId                  |-> messageId.value,
         transactionId              |-> transactionId.value,
         participantReferenceNumber |-> participantReferenceNumber.value ], participantReferenceNumber.rest)

ZeroFinraCloseMessage ==
    [ participantId              |-> [i \in 1 .. 1 |-> 0],
      timestamp1                 |-> ZeroTimestamp13,
      messageId                  |-> [i \in 1 .. 1 |-> 0],
      transactionId              |-> [i \in 1 .. 4 |-> 0],
      participantReferenceNumber |-> [i \in 1 .. 8 |-> 0] ]

(* Finra Close Message at zero, then each field in turn at the values it is checked at *)
CheckedFinraCloseMessage ==
    { ZeroFinraCloseMessage }
        \cup { [ZeroFinraCloseMessage EXCEPT !.participantId = one] : one \in Sample(1) }
        \cup { [ZeroFinraCloseMessage EXCEPT !.timestamp1 = one] : one \in CheckedTimestamp13 }
        \cup { [ZeroFinraCloseMessage EXCEPT !.messageId = one] : one \in Sample(1) }
        \cup { [ZeroFinraCloseMessage EXCEPT !.transactionId = one] : one \in Sample(4) }
        \cup { [ZeroFinraCloseMessage EXCEPT !.participantReferenceNumber = one] : one \in Sample(8) }

(***************************************************************************)
(* Timestamp 1: 8 bytes                                                    *)
(***************************************************************************)

Timestamp14 ==
    [ seconds     : Sample(4),
      nanoseconds : Sample(4) ]

EncodeTimestamp14(message) ==
    message.seconds
        \o message.nanoseconds

DecodeTimestamp14(bytes) ==
    LET seconds == ReadBytes(bytes, 4) IN IF ~seconds.ok THEN Fail ELSE
    LET nanoseconds == ReadBytes(seconds.rest, 4) IN IF ~nanoseconds.ok THEN Fail ELSE
    Ok([ seconds     |-> seconds.value,
         nanoseconds |-> nanoseconds.value ], nanoseconds.rest)

ZeroTimestamp14 ==
    [ seconds     |-> [i \in 1 .. 4 |-> 0],
      nanoseconds |-> [i \in 1 .. 4 |-> 0] ]

(* Timestamp 1 at zero, then each field in turn at the values it is checked at *)
CheckedTimestamp14 ==
    { ZeroTimestamp14 }
        \cup { [ZeroTimestamp14 EXCEPT !.seconds = one] : one \in Sample(4) }
        \cup { [ZeroTimestamp14 EXCEPT !.nanoseconds = one] : one \in Sample(4) }

(***************************************************************************)
(* Reset Block Sequence Number Message: 22 bytes                           *)
(***************************************************************************)

ResetBlockSequenceNumberMessage ==
    [ participantId              : Sample(1),
      timestamp1                 : Timestamp14,
      messageId                  : Sample(1),
      transactionId              : Sample(4),
      participantReferenceNumber : Sample(8) ]

EncodeResetBlockSequenceNumberMessage(message) ==
    message.participantId
        \o EncodeTimestamp14(message.timestamp1)
        \o message.messageId
        \o message.transactionId
        \o message.participantReferenceNumber

DecodeResetBlockSequenceNumberMessage(bytes) ==
    LET participantId == ReadBytes(bytes, 1) IN IF ~participantId.ok THEN Fail ELSE
    LET timestamp1 == DecodeTimestamp14(participantId.rest) IN IF ~timestamp1.ok THEN Fail ELSE
    LET messageId == ReadBytes(timestamp1.rest, 1) IN IF ~messageId.ok THEN Fail ELSE
    LET transactionId == ReadBytes(messageId.rest, 4) IN IF ~transactionId.ok THEN Fail ELSE
    LET participantReferenceNumber == ReadBytes(transactionId.rest, 8) IN IF ~participantReferenceNumber.ok THEN Fail ELSE
    Ok([ participantId              |-> participantId.value,
         timestamp1                 |-> timestamp1.value,
         messageId                  |-> messageId.value,
         transactionId              |-> transactionId.value,
         participantReferenceNumber |-> participantReferenceNumber.value ], participantReferenceNumber.rest)

ZeroResetBlockSequenceNumberMessage ==
    [ participantId              |-> [i \in 1 .. 1 |-> 0],
      timestamp1                 |-> ZeroTimestamp14,
      messageId                  |-> [i \in 1 .. 1 |-> 0],
      transactionId              |-> [i \in 1 .. 4 |-> 0],
      participantReferenceNumber |-> [i \in 1 .. 8 |-> 0] ]

(* Reset Block Sequence Number Message at zero, then each field in turn at the values it is checked at *)
CheckedResetBlockSequenceNumberMessage ==
    { ZeroResetBlockSequenceNumberMessage }
        \cup { [ZeroResetBlockSequenceNumberMessage EXCEPT !.participantId = one] : one \in Sample(1) }
        \cup { [ZeroResetBlockSequenceNumberMessage EXCEPT !.timestamp1 = one] : one \in CheckedTimestamp14 }
        \cup { [ZeroResetBlockSequenceNumberMessage EXCEPT !.messageId = one] : one \in Sample(1) }
        \cup { [ZeroResetBlockSequenceNumberMessage EXCEPT !.transactionId = one] : one \in Sample(4) }
        \cup { [ZeroResetBlockSequenceNumberMessage EXCEPT !.participantReferenceNumber = one] : one \in Sample(8) }

(***************************************************************************)
(* Timestamp 1: 8 bytes                                                    *)
(***************************************************************************)

Timestamp15 ==
    [ seconds     : Sample(4),
      nanoseconds : Sample(4) ]

EncodeTimestamp15(message) ==
    message.seconds
        \o message.nanoseconds

DecodeTimestamp15(bytes) ==
    LET seconds == ReadBytes(bytes, 4) IN IF ~seconds.ok THEN Fail ELSE
    LET nanoseconds == ReadBytes(seconds.rest, 4) IN IF ~nanoseconds.ok THEN Fail ELSE
    Ok([ seconds     |-> seconds.value,
         nanoseconds |-> nanoseconds.value ], nanoseconds.rest)

ZeroTimestamp15 ==
    [ seconds     |-> [i \in 1 .. 4 |-> 0],
      nanoseconds |-> [i \in 1 .. 4 |-> 0] ]

(* Timestamp 1 at zero, then each field in turn at the values it is checked at *)
CheckedTimestamp15 ==
    { ZeroTimestamp15 }
        \cup { [ZeroTimestamp15 EXCEPT !.seconds = one] : one \in Sample(4) }
        \cup { [ZeroTimestamp15 EXCEPT !.nanoseconds = one] : one \in Sample(4) }

(***************************************************************************)
(* Finra Open Message: 22 bytes                                            *)
(***************************************************************************)

FinraOpenMessage ==
    [ participantId              : Sample(1),
      timestamp1                 : Timestamp15,
      messageId                  : Sample(1),
      transactionId              : Sample(4),
      participantReferenceNumber : Sample(8) ]

EncodeFinraOpenMessage(message) ==
    message.participantId
        \o EncodeTimestamp15(message.timestamp1)
        \o message.messageId
        \o message.transactionId
        \o message.participantReferenceNumber

DecodeFinraOpenMessage(bytes) ==
    LET participantId == ReadBytes(bytes, 1) IN IF ~participantId.ok THEN Fail ELSE
    LET timestamp1 == DecodeTimestamp15(participantId.rest) IN IF ~timestamp1.ok THEN Fail ELSE
    LET messageId == ReadBytes(timestamp1.rest, 1) IN IF ~messageId.ok THEN Fail ELSE
    LET transactionId == ReadBytes(messageId.rest, 4) IN IF ~transactionId.ok THEN Fail ELSE
    LET participantReferenceNumber == ReadBytes(transactionId.rest, 8) IN IF ~participantReferenceNumber.ok THEN Fail ELSE
    Ok([ participantId              |-> participantId.value,
         timestamp1                 |-> timestamp1.value,
         messageId                  |-> messageId.value,
         transactionId              |-> transactionId.value,
         participantReferenceNumber |-> participantReferenceNumber.value ], participantReferenceNumber.rest)

ZeroFinraOpenMessage ==
    [ participantId              |-> [i \in 1 .. 1 |-> 0],
      timestamp1                 |-> ZeroTimestamp15,
      messageId                  |-> [i \in 1 .. 1 |-> 0],
      transactionId              |-> [i \in 1 .. 4 |-> 0],
      participantReferenceNumber |-> [i \in 1 .. 8 |-> 0] ]

(* Finra Open Message at zero, then each field in turn at the values it is checked at *)
CheckedFinraOpenMessage ==
    { ZeroFinraOpenMessage }
        \cup { [ZeroFinraOpenMessage EXCEPT !.participantId = one] : one \in Sample(1) }
        \cup { [ZeroFinraOpenMessage EXCEPT !.timestamp1 = one] : one \in CheckedTimestamp15 }
        \cup { [ZeroFinraOpenMessage EXCEPT !.messageId = one] : one \in Sample(1) }
        \cup { [ZeroFinraOpenMessage EXCEPT !.transactionId = one] : one \in Sample(4) }
        \cup { [ZeroFinraOpenMessage EXCEPT !.participantReferenceNumber = one] : one \in Sample(8) }

(***************************************************************************)
(* Timestamp 1: 8 bytes                                                    *)
(***************************************************************************)

Timestamp16 ==
    [ seconds     : Sample(4),
      nanoseconds : Sample(4) ]

EncodeTimestamp16(message) ==
    message.seconds
        \o message.nanoseconds

DecodeTimestamp16(bytes) ==
    LET seconds == ReadBytes(bytes, 4) IN IF ~seconds.ok THEN Fail ELSE
    LET nanoseconds == ReadBytes(seconds.rest, 4) IN IF ~nanoseconds.ok THEN Fail ELSE
    Ok([ seconds     |-> seconds.value,
         nanoseconds |-> nanoseconds.value ], nanoseconds.rest)

ZeroTimestamp16 ==
    [ seconds     |-> [i \in 1 .. 4 |-> 0],
      nanoseconds |-> [i \in 1 .. 4 |-> 0] ]

(* Timestamp 1 at zero, then each field in turn at the values it is checked at *)
CheckedTimestamp16 ==
    { ZeroTimestamp16 }
        \cup { [ZeroTimestamp16 EXCEPT !.seconds = one] : one \in Sample(4) }
        \cup { [ZeroTimestamp16 EXCEPT !.nanoseconds = one] : one \in Sample(4) }

(***************************************************************************)
(* Disaster Recovery Data Center Activation Message: 22 bytes              *)
(***************************************************************************)

DisasterRecoveryDataCenterActivationMessage ==
    [ participantId              : Sample(1),
      timestamp1                 : Timestamp16,
      messageId                  : Sample(1),
      transactionId              : Sample(4),
      participantReferenceNumber : Sample(8) ]

EncodeDisasterRecoveryDataCenterActivationMessage(message) ==
    message.participantId
        \o EncodeTimestamp16(message.timestamp1)
        \o message.messageId
        \o message.transactionId
        \o message.participantReferenceNumber

DecodeDisasterRecoveryDataCenterActivationMessage(bytes) ==
    LET participantId == ReadBytes(bytes, 1) IN IF ~participantId.ok THEN Fail ELSE
    LET timestamp1 == DecodeTimestamp16(participantId.rest) IN IF ~timestamp1.ok THEN Fail ELSE
    LET messageId == ReadBytes(timestamp1.rest, 1) IN IF ~messageId.ok THEN Fail ELSE
    LET transactionId == ReadBytes(messageId.rest, 4) IN IF ~transactionId.ok THEN Fail ELSE
    LET participantReferenceNumber == ReadBytes(transactionId.rest, 8) IN IF ~participantReferenceNumber.ok THEN Fail ELSE
    Ok([ participantId              |-> participantId.value,
         timestamp1                 |-> timestamp1.value,
         messageId                  |-> messageId.value,
         transactionId              |-> transactionId.value,
         participantReferenceNumber |-> participantReferenceNumber.value ], participantReferenceNumber.rest)

ZeroDisasterRecoveryDataCenterActivationMessage ==
    [ participantId              |-> [i \in 1 .. 1 |-> 0],
      timestamp1                 |-> ZeroTimestamp16,
      messageId                  |-> [i \in 1 .. 1 |-> 0],
      transactionId              |-> [i \in 1 .. 4 |-> 0],
      participantReferenceNumber |-> [i \in 1 .. 8 |-> 0] ]

(* Disaster Recovery Data Center Activation Message at zero, then each field in turn at the values it is checked at *)
CheckedDisasterRecoveryDataCenterActivationMessage ==
    { ZeroDisasterRecoveryDataCenterActivationMessage }
        \cup { [ZeroDisasterRecoveryDataCenterActivationMessage EXCEPT !.participantId = one] : one \in Sample(1) }
        \cup { [ZeroDisasterRecoveryDataCenterActivationMessage EXCEPT !.timestamp1 = one] : one \in CheckedTimestamp16 }
        \cup { [ZeroDisasterRecoveryDataCenterActivationMessage EXCEPT !.messageId = one] : one \in Sample(1) }
        \cup { [ZeroDisasterRecoveryDataCenterActivationMessage EXCEPT !.transactionId = one] : one \in Sample(4) }
        \cup { [ZeroDisasterRecoveryDataCenterActivationMessage EXCEPT !.participantReferenceNumber = one] : one \in Sample(8) }

(***************************************************************************)
(* Timestamp 1: 8 bytes                                                    *)
(***************************************************************************)

Timestamp17 ==
    [ seconds     : Sample(4),
      nanoseconds : Sample(4) ]

EncodeTimestamp17(message) ==
    message.seconds
        \o message.nanoseconds

DecodeTimestamp17(bytes) ==
    LET seconds == ReadBytes(bytes, 4) IN IF ~seconds.ok THEN Fail ELSE
    LET nanoseconds == ReadBytes(seconds.rest, 4) IN IF ~nanoseconds.ok THEN Fail ELSE
    Ok([ seconds     |-> seconds.value,
         nanoseconds |-> nanoseconds.value ], nanoseconds.rest)

ZeroTimestamp17 ==
    [ seconds     |-> [i \in 1 .. 4 |-> 0],
      nanoseconds |-> [i \in 1 .. 4 |-> 0] ]

(* Timestamp 1 at zero, then each field in turn at the values it is checked at *)
CheckedTimestamp17 ==
    { ZeroTimestamp17 }
        \cup { [ZeroTimestamp17 EXCEPT !.seconds = one] : one \in Sample(4) }
        \cup { [ZeroTimestamp17 EXCEPT !.nanoseconds = one] : one \in Sample(4) }

(***************************************************************************)
(* Line Integrity Message: 22 bytes                                        *)
(***************************************************************************)

LineIntegrityMessage ==
    [ participantId              : Sample(1),
      timestamp1                 : Timestamp17,
      messageId                  : Sample(1),
      transactionId              : Sample(4),
      participantReferenceNumber : Sample(8) ]

EncodeLineIntegrityMessage(message) ==
    message.participantId
        \o EncodeTimestamp17(message.timestamp1)
        \o message.messageId
        \o message.transactionId
        \o message.participantReferenceNumber

DecodeLineIntegrityMessage(bytes) ==
    LET participantId == ReadBytes(bytes, 1) IN IF ~participantId.ok THEN Fail ELSE
    LET timestamp1 == DecodeTimestamp17(participantId.rest) IN IF ~timestamp1.ok THEN Fail ELSE
    LET messageId == ReadBytes(timestamp1.rest, 1) IN IF ~messageId.ok THEN Fail ELSE
    LET transactionId == ReadBytes(messageId.rest, 4) IN IF ~transactionId.ok THEN Fail ELSE
    LET participantReferenceNumber == ReadBytes(transactionId.rest, 8) IN IF ~participantReferenceNumber.ok THEN Fail ELSE
    Ok([ participantId              |-> participantId.value,
         timestamp1                 |-> timestamp1.value,
         messageId                  |-> messageId.value,
         transactionId              |-> transactionId.value,
         participantReferenceNumber |-> participantReferenceNumber.value ], participantReferenceNumber.rest)

ZeroLineIntegrityMessage ==
    [ participantId              |-> [i \in 1 .. 1 |-> 0],
      timestamp1                 |-> ZeroTimestamp17,
      messageId                  |-> [i \in 1 .. 1 |-> 0],
      transactionId              |-> [i \in 1 .. 4 |-> 0],
      participantReferenceNumber |-> [i \in 1 .. 8 |-> 0] ]

(* Line Integrity Message at zero, then each field in turn at the values it is checked at *)
CheckedLineIntegrityMessage ==
    { ZeroLineIntegrityMessage }
        \cup { [ZeroLineIntegrityMessage EXCEPT !.participantId = one] : one \in Sample(1) }
        \cup { [ZeroLineIntegrityMessage EXCEPT !.timestamp1 = one] : one \in CheckedTimestamp17 }
        \cup { [ZeroLineIntegrityMessage EXCEPT !.messageId = one] : one \in Sample(1) }
        \cup { [ZeroLineIntegrityMessage EXCEPT !.transactionId = one] : one \in Sample(4) }
        \cup { [ZeroLineIntegrityMessage EXCEPT !.participantReferenceNumber = one] : one \in Sample(8) }

(***************************************************************************)
(* Timestamp 1: 8 bytes                                                    *)
(***************************************************************************)

Timestamp18 ==
    [ seconds     : Sample(4),
      nanoseconds : Sample(4) ]

EncodeTimestamp18(message) ==
    message.seconds
        \o message.nanoseconds

DecodeTimestamp18(bytes) ==
    LET seconds == ReadBytes(bytes, 4) IN IF ~seconds.ok THEN Fail ELSE
    LET nanoseconds == ReadBytes(seconds.rest, 4) IN IF ~nanoseconds.ok THEN Fail ELSE
    Ok([ seconds     |-> seconds.value,
         nanoseconds |-> nanoseconds.value ], nanoseconds.rest)

ZeroTimestamp18 ==
    [ seconds     |-> [i \in 1 .. 4 |-> 0],
      nanoseconds |-> [i \in 1 .. 4 |-> 0] ]

(* Timestamp 1 at zero, then each field in turn at the values it is checked at *)
CheckedTimestamp18 ==
    { ZeroTimestamp18 }
        \cup { [ZeroTimestamp18 EXCEPT !.seconds = one] : one \in Sample(4) }
        \cup { [ZeroTimestamp18 EXCEPT !.nanoseconds = one] : one \in Sample(4) }

(***************************************************************************)
(* End Of Day Message: 22 bytes                                            *)
(***************************************************************************)

EndOfDayMessage ==
    [ participantId              : Sample(1),
      timestamp1                 : Timestamp18,
      messageId                  : Sample(1),
      transactionId              : Sample(4),
      participantReferenceNumber : Sample(8) ]

EncodeEndOfDayMessage(message) ==
    message.participantId
        \o EncodeTimestamp18(message.timestamp1)
        \o message.messageId
        \o message.transactionId
        \o message.participantReferenceNumber

DecodeEndOfDayMessage(bytes) ==
    LET participantId == ReadBytes(bytes, 1) IN IF ~participantId.ok THEN Fail ELSE
    LET timestamp1 == DecodeTimestamp18(participantId.rest) IN IF ~timestamp1.ok THEN Fail ELSE
    LET messageId == ReadBytes(timestamp1.rest, 1) IN IF ~messageId.ok THEN Fail ELSE
    LET transactionId == ReadBytes(messageId.rest, 4) IN IF ~transactionId.ok THEN Fail ELSE
    LET participantReferenceNumber == ReadBytes(transactionId.rest, 8) IN IF ~participantReferenceNumber.ok THEN Fail ELSE
    Ok([ participantId              |-> participantId.value,
         timestamp1                 |-> timestamp1.value,
         messageId                  |-> messageId.value,
         transactionId              |-> transactionId.value,
         participantReferenceNumber |-> participantReferenceNumber.value ], participantReferenceNumber.rest)

ZeroEndOfDayMessage ==
    [ participantId              |-> [i \in 1 .. 1 |-> 0],
      timestamp1                 |-> ZeroTimestamp18,
      messageId                  |-> [i \in 1 .. 1 |-> 0],
      transactionId              |-> [i \in 1 .. 4 |-> 0],
      participantReferenceNumber |-> [i \in 1 .. 8 |-> 0] ]

(* End Of Day Message at zero, then each field in turn at the values it is checked at *)
CheckedEndOfDayMessage ==
    { ZeroEndOfDayMessage }
        \cup { [ZeroEndOfDayMessage EXCEPT !.participantId = one] : one \in Sample(1) }
        \cup { [ZeroEndOfDayMessage EXCEPT !.timestamp1 = one] : one \in CheckedTimestamp18 }
        \cup { [ZeroEndOfDayMessage EXCEPT !.messageId = one] : one \in Sample(1) }
        \cup { [ZeroEndOfDayMessage EXCEPT !.transactionId = one] : one \in Sample(4) }
        \cup { [ZeroEndOfDayMessage EXCEPT !.participantReferenceNumber = one] : one \in Sample(8) }

(***************************************************************************)
(* Control Message Payload, selected by Control Message Type               *)
(***************************************************************************)

StartOfDayMessageCode == 65  \* "A"
FinraCloseMessageCode == 67  \* "C"
ResetBlockSequenceNumberMessageCode == 76  \* "L"
FinraOpenMessageCode == 79  \* "O"
DisasterRecoveryDataCenterActivationMessageCode == 80  \* "P"
LineIntegrityMessageCode == 84  \* "T"
EndOfDayMessageCode == 90  \* "Z"

ControlMessagePayload ==
    [ tag : {StartOfDayMessageCode}, body : StartOfDayMessage ]
        \cup [ tag : {FinraCloseMessageCode}, body : FinraCloseMessage ]
        \cup [ tag : {ResetBlockSequenceNumberMessageCode}, body : ResetBlockSequenceNumberMessage ]
        \cup [ tag : {FinraOpenMessageCode}, body : FinraOpenMessage ]
        \cup [ tag : {DisasterRecoveryDataCenterActivationMessageCode}, body : DisasterRecoveryDataCenterActivationMessage ]
        \cup [ tag : {LineIntegrityMessageCode}, body : LineIntegrityMessage ]
        \cup [ tag : {EndOfDayMessageCode}, body : EndOfDayMessage ]

EncodeControlMessagePayload(message) ==
    CASE message.tag = StartOfDayMessageCode -> EncodeStartOfDayMessage(message.body)
      [] message.tag = FinraCloseMessageCode -> EncodeFinraCloseMessage(message.body)
      [] message.tag = ResetBlockSequenceNumberMessageCode -> EncodeResetBlockSequenceNumberMessage(message.body)
      [] message.tag = FinraOpenMessageCode -> EncodeFinraOpenMessage(message.body)
      [] message.tag = DisasterRecoveryDataCenterActivationMessageCode -> EncodeDisasterRecoveryDataCenterActivationMessage(message.body)
      [] message.tag = LineIntegrityMessageCode -> EncodeLineIntegrityMessage(message.body)
      [] message.tag = EndOfDayMessageCode -> EncodeEndOfDayMessage(message.body)

DecodeControlMessagePayload(tag, bytes) ==
    LET read ==
            CASE tag = StartOfDayMessageCode -> DecodeStartOfDayMessage(bytes)
              [] tag = FinraCloseMessageCode -> DecodeFinraCloseMessage(bytes)
              [] tag = ResetBlockSequenceNumberMessageCode -> DecodeResetBlockSequenceNumberMessage(bytes)
              [] tag = FinraOpenMessageCode -> DecodeFinraOpenMessage(bytes)
              [] tag = DisasterRecoveryDataCenterActivationMessageCode -> DecodeDisasterRecoveryDataCenterActivationMessage(bytes)
              [] tag = LineIntegrityMessageCode -> DecodeLineIntegrityMessage(bytes)
              [] tag = EndOfDayMessageCode -> DecodeEndOfDayMessage(bytes)
              [] OTHER -> Fail
    IN  IF ~read.ok THEN Fail ELSE Ok([tag |-> tag, body |-> read.value], read.rest)

ZeroControlMessagePayload == [tag |-> StartOfDayMessageCode, body |-> ZeroStartOfDayMessage]

(* Each Control Message Payload in turn, at the values the message it names is checked at *)
CheckedControlMessagePayload ==
    { [tag |-> StartOfDayMessageCode, body |-> one] : one \in CheckedStartOfDayMessage }
        \cup { [tag |-> FinraCloseMessageCode, body |-> one] : one \in CheckedFinraCloseMessage }
        \cup { [tag |-> ResetBlockSequenceNumberMessageCode, body |-> one] : one \in CheckedResetBlockSequenceNumberMessage }
        \cup { [tag |-> FinraOpenMessageCode, body |-> one] : one \in CheckedFinraOpenMessage }
        \cup { [tag |-> DisasterRecoveryDataCenterActivationMessageCode, body |-> one] : one \in CheckedDisasterRecoveryDataCenterActivationMessage }
        \cup { [tag |-> LineIntegrityMessageCode, body |-> one] : one \in CheckedLineIntegrityMessage }
        \cup { [tag |-> EndOfDayMessageCode, body |-> one] : one \in CheckedEndOfDayMessage }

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
(* Timestamp 1: 8 bytes                                                    *)
(***************************************************************************)

Timestamp19 ==
    [ seconds     : Sample(4),
      nanoseconds : Sample(4) ]

EncodeTimestamp19(message) ==
    message.seconds
        \o message.nanoseconds

DecodeTimestamp19(bytes) ==
    LET seconds == ReadBytes(bytes, 4) IN IF ~seconds.ok THEN Fail ELSE
    LET nanoseconds == ReadBytes(seconds.rest, 4) IN IF ~nanoseconds.ok THEN Fail ELSE
    Ok([ seconds     |-> seconds.value,
         nanoseconds |-> nanoseconds.value ], nanoseconds.rest)

ZeroTimestamp19 ==
    [ seconds     |-> [i \in 1 .. 4 |-> 0],
      nanoseconds |-> [i \in 1 .. 4 |-> 0] ]

(* Timestamp 1 at zero, then each field in turn at the values it is checked at *)
CheckedTimestamp19 ==
    { ZeroTimestamp19 }
        \cup { [ZeroTimestamp19 EXCEPT !.seconds = one] : one \in Sample(4) }
        \cup { [ZeroTimestamp19 EXCEPT !.nanoseconds = one] : one \in Sample(4) }

(***************************************************************************)
(* Market Wide Circuit Breaker Decline Level Status Message: 47 bytes      *)
(***************************************************************************)

MarketWideCircuitBreakerDeclineLevelStatusMessage ==
    [ participantId              : Sample(1),
      timestamp1                 : Timestamp19,
      messageId                  : Sample(1),
      transactionId              : Sample(4),
      participantReferenceNumber : Sample(8),
      mwcbLevel1                 : Sample(8),
      mwcbLevel2                 : Sample(8),
      mwcbLevel3                 : Sample(8),
      reserved                   : Sample(1) ]

EncodeMarketWideCircuitBreakerDeclineLevelStatusMessage(message) ==
    message.participantId
        \o EncodeTimestamp19(message.timestamp1)
        \o message.messageId
        \o message.transactionId
        \o message.participantReferenceNumber
        \o message.mwcbLevel1
        \o message.mwcbLevel2
        \o message.mwcbLevel3
        \o message.reserved

DecodeMarketWideCircuitBreakerDeclineLevelStatusMessage(bytes) ==
    LET participantId == ReadBytes(bytes, 1) IN IF ~participantId.ok THEN Fail ELSE
    LET timestamp1 == DecodeTimestamp19(participantId.rest) IN IF ~timestamp1.ok THEN Fail ELSE
    LET messageId == ReadBytes(timestamp1.rest, 1) IN IF ~messageId.ok THEN Fail ELSE
    LET transactionId == ReadBytes(messageId.rest, 4) IN IF ~transactionId.ok THEN Fail ELSE
    LET participantReferenceNumber == ReadBytes(transactionId.rest, 8) IN IF ~participantReferenceNumber.ok THEN Fail ELSE
    LET mwcbLevel1 == ReadBytes(participantReferenceNumber.rest, 8) IN IF ~mwcbLevel1.ok THEN Fail ELSE
    LET mwcbLevel2 == ReadBytes(mwcbLevel1.rest, 8) IN IF ~mwcbLevel2.ok THEN Fail ELSE
    LET mwcbLevel3 == ReadBytes(mwcbLevel2.rest, 8) IN IF ~mwcbLevel3.ok THEN Fail ELSE
    LET reserved == ReadBytes(mwcbLevel3.rest, 1) IN IF ~reserved.ok THEN Fail ELSE
    Ok([ participantId              |-> participantId.value,
         timestamp1                 |-> timestamp1.value,
         messageId                  |-> messageId.value,
         transactionId              |-> transactionId.value,
         participantReferenceNumber |-> participantReferenceNumber.value,
         mwcbLevel1                 |-> mwcbLevel1.value,
         mwcbLevel2                 |-> mwcbLevel2.value,
         mwcbLevel3                 |-> mwcbLevel3.value,
         reserved                   |-> reserved.value ], reserved.rest)

ZeroMarketWideCircuitBreakerDeclineLevelStatusMessage ==
    [ participantId              |-> [i \in 1 .. 1 |-> 0],
      timestamp1                 |-> ZeroTimestamp19,
      messageId                  |-> [i \in 1 .. 1 |-> 0],
      transactionId              |-> [i \in 1 .. 4 |-> 0],
      participantReferenceNumber |-> [i \in 1 .. 8 |-> 0],
      mwcbLevel1                 |-> [i \in 1 .. 8 |-> 0],
      mwcbLevel2                 |-> [i \in 1 .. 8 |-> 0],
      mwcbLevel3                 |-> [i \in 1 .. 8 |-> 0],
      reserved                   |-> [i \in 1 .. 1 |-> 0] ]

(* Market Wide Circuit Breaker Decline Level Status Message at zero, then each field in turn at the values it is checked at *)
CheckedMarketWideCircuitBreakerDeclineLevelStatusMessage ==
    { ZeroMarketWideCircuitBreakerDeclineLevelStatusMessage }
        \cup { [ZeroMarketWideCircuitBreakerDeclineLevelStatusMessage EXCEPT !.participantId = one] : one \in Sample(1) }
        \cup { [ZeroMarketWideCircuitBreakerDeclineLevelStatusMessage EXCEPT !.timestamp1 = one] : one \in CheckedTimestamp19 }
        \cup { [ZeroMarketWideCircuitBreakerDeclineLevelStatusMessage EXCEPT !.messageId = one] : one \in Sample(1) }
        \cup { [ZeroMarketWideCircuitBreakerDeclineLevelStatusMessage EXCEPT !.transactionId = one] : one \in Sample(4) }
        \cup { [ZeroMarketWideCircuitBreakerDeclineLevelStatusMessage EXCEPT !.participantReferenceNumber = one] : one \in Sample(8) }
        \cup { [ZeroMarketWideCircuitBreakerDeclineLevelStatusMessage EXCEPT !.mwcbLevel1 = one] : one \in Sample(8) }
        \cup { [ZeroMarketWideCircuitBreakerDeclineLevelStatusMessage EXCEPT !.mwcbLevel2 = one] : one \in Sample(8) }
        \cup { [ZeroMarketWideCircuitBreakerDeclineLevelStatusMessage EXCEPT !.mwcbLevel3 = one] : one \in Sample(8) }
        \cup { [ZeroMarketWideCircuitBreakerDeclineLevelStatusMessage EXCEPT !.reserved = one] : one \in Sample(1) }

(***************************************************************************)
(* Timestamp 1: 8 bytes                                                    *)
(***************************************************************************)

Timestamp110 ==
    [ seconds     : Sample(4),
      nanoseconds : Sample(4) ]

EncodeTimestamp110(message) ==
    message.seconds
        \o message.nanoseconds

DecodeTimestamp110(bytes) ==
    LET seconds == ReadBytes(bytes, 4) IN IF ~seconds.ok THEN Fail ELSE
    LET nanoseconds == ReadBytes(seconds.rest, 4) IN IF ~nanoseconds.ok THEN Fail ELSE
    Ok([ seconds     |-> seconds.value,
         nanoseconds |-> nanoseconds.value ], nanoseconds.rest)

ZeroTimestamp110 ==
    [ seconds     |-> [i \in 1 .. 4 |-> 0],
      nanoseconds |-> [i \in 1 .. 4 |-> 0] ]

(* Timestamp 1 at zero, then each field in turn at the values it is checked at *)
CheckedTimestamp110 ==
    { ZeroTimestamp110 }
        \cup { [ZeroTimestamp110 EXCEPT !.seconds = one] : one \in Sample(4) }
        \cup { [ZeroTimestamp110 EXCEPT !.nanoseconds = one] : one \in Sample(4) }

(***************************************************************************)
(* Market Wide Circuit Breaker Status Message: 24 bytes                    *)
(***************************************************************************)

MarketWideCircuitBreakerStatusMessage ==
    [ participantId                          : Sample(1),
      timestamp1                             : Timestamp110,
      messageId                              : Sample(1),
      transactionId                          : Sample(4),
      participantReferenceNumber             : Sample(8),
      marketWideCircuitBreakerLevelIndicator : Sample(1),
      reserved                               : Sample(1) ]

EncodeMarketWideCircuitBreakerStatusMessage(message) ==
    message.participantId
        \o EncodeTimestamp110(message.timestamp1)
        \o message.messageId
        \o message.transactionId
        \o message.participantReferenceNumber
        \o message.marketWideCircuitBreakerLevelIndicator
        \o message.reserved

DecodeMarketWideCircuitBreakerStatusMessage(bytes) ==
    LET participantId == ReadBytes(bytes, 1) IN IF ~participantId.ok THEN Fail ELSE
    LET timestamp1 == DecodeTimestamp110(participantId.rest) IN IF ~timestamp1.ok THEN Fail ELSE
    LET messageId == ReadBytes(timestamp1.rest, 1) IN IF ~messageId.ok THEN Fail ELSE
    LET transactionId == ReadBytes(messageId.rest, 4) IN IF ~transactionId.ok THEN Fail ELSE
    LET participantReferenceNumber == ReadBytes(transactionId.rest, 8) IN IF ~participantReferenceNumber.ok THEN Fail ELSE
    LET marketWideCircuitBreakerLevelIndicator == ReadBytes(participantReferenceNumber.rest, 1) IN IF ~marketWideCircuitBreakerLevelIndicator.ok THEN Fail ELSE
    LET reserved == ReadBytes(marketWideCircuitBreakerLevelIndicator.rest, 1) IN IF ~reserved.ok THEN Fail ELSE
    Ok([ participantId                          |-> participantId.value,
         timestamp1                             |-> timestamp1.value,
         messageId                              |-> messageId.value,
         transactionId                          |-> transactionId.value,
         participantReferenceNumber             |-> participantReferenceNumber.value,
         marketWideCircuitBreakerLevelIndicator |-> marketWideCircuitBreakerLevelIndicator.value,
         reserved                               |-> reserved.value ], reserved.rest)

ZeroMarketWideCircuitBreakerStatusMessage ==
    [ participantId                          |-> [i \in 1 .. 1 |-> 0],
      timestamp1                             |-> ZeroTimestamp110,
      messageId                              |-> [i \in 1 .. 1 |-> 0],
      transactionId                          |-> [i \in 1 .. 4 |-> 0],
      participantReferenceNumber             |-> [i \in 1 .. 8 |-> 0],
      marketWideCircuitBreakerLevelIndicator |-> [i \in 1 .. 1 |-> 0],
      reserved                               |-> [i \in 1 .. 1 |-> 0] ]

(* Market Wide Circuit Breaker Status Message at zero, then each field in turn at the values it is checked at *)
CheckedMarketWideCircuitBreakerStatusMessage ==
    { ZeroMarketWideCircuitBreakerStatusMessage }
        \cup { [ZeroMarketWideCircuitBreakerStatusMessage EXCEPT !.participantId = one] : one \in Sample(1) }
        \cup { [ZeroMarketWideCircuitBreakerStatusMessage EXCEPT !.timestamp1 = one] : one \in CheckedTimestamp110 }
        \cup { [ZeroMarketWideCircuitBreakerStatusMessage EXCEPT !.messageId = one] : one \in Sample(1) }
        \cup { [ZeroMarketWideCircuitBreakerStatusMessage EXCEPT !.transactionId = one] : one \in Sample(4) }
        \cup { [ZeroMarketWideCircuitBreakerStatusMessage EXCEPT !.participantReferenceNumber = one] : one \in Sample(8) }
        \cup { [ZeroMarketWideCircuitBreakerStatusMessage EXCEPT !.marketWideCircuitBreakerLevelIndicator = one] : one \in Sample(1) }
        \cup { [ZeroMarketWideCircuitBreakerStatusMessage EXCEPT !.reserved = one] : one \in Sample(1) }

(***************************************************************************)
(* Market Status Message Payload, selected by Market Status Message Type   *)
(***************************************************************************)

MarketWideCircuitBreakerDeclineLevelStatusMessageCode == 75  \* "K"
MarketWideCircuitBreakerStatusMessageCode == 76  \* "L"

MarketStatusMessagePayload ==
    [ tag : {MarketWideCircuitBreakerDeclineLevelStatusMessageCode}, body : MarketWideCircuitBreakerDeclineLevelStatusMessage ]
        \cup [ tag : {MarketWideCircuitBreakerStatusMessageCode}, body : MarketWideCircuitBreakerStatusMessage ]

EncodeMarketStatusMessagePayload(message) ==
    CASE message.tag = MarketWideCircuitBreakerDeclineLevelStatusMessageCode -> EncodeMarketWideCircuitBreakerDeclineLevelStatusMessage(message.body)
      [] message.tag = MarketWideCircuitBreakerStatusMessageCode -> EncodeMarketWideCircuitBreakerStatusMessage(message.body)

DecodeMarketStatusMessagePayload(tag, bytes) ==
    LET read ==
            CASE tag = MarketWideCircuitBreakerDeclineLevelStatusMessageCode -> DecodeMarketWideCircuitBreakerDeclineLevelStatusMessage(bytes)
              [] tag = MarketWideCircuitBreakerStatusMessageCode -> DecodeMarketWideCircuitBreakerStatusMessage(bytes)
              [] OTHER -> Fail
    IN  IF ~read.ok THEN Fail ELSE Ok([tag |-> tag, body |-> read.value], read.rest)

ZeroMarketStatusMessagePayload == [tag |-> MarketWideCircuitBreakerDeclineLevelStatusMessageCode, body |-> ZeroMarketWideCircuitBreakerDeclineLevelStatusMessage]

(* Each Market Status Message Payload in turn, at the values the message it names is checked at *)
CheckedMarketStatusMessagePayload ==
    { [tag |-> MarketWideCircuitBreakerDeclineLevelStatusMessageCode, body |-> one] : one \in CheckedMarketWideCircuitBreakerDeclineLevelStatusMessage }
        \cup { [tag |-> MarketWideCircuitBreakerStatusMessageCode, body |-> one] : one \in CheckedMarketWideCircuitBreakerStatusMessage }

(***************************************************************************)
(* Market Status Message                                                   *)
(***************************************************************************)

MarketStatusMessage ==
    [ marketStatusMessagePayload : MarketStatusMessagePayload ]

EncodeMarketStatusMessage(message) ==
    EncodeUIntBE(message.marketStatusMessagePayload.tag, 1)
        \o EncodeMarketStatusMessagePayload(message.marketStatusMessagePayload)

DecodeMarketStatusMessage(bytes) ==
    LET marketStatusMessageType == ReadUIntBE(bytes, 1) IN IF ~marketStatusMessageType.ok THEN Fail ELSE
    LET marketStatusMessagePayload == DecodeMarketStatusMessagePayload(marketStatusMessageType.value, marketStatusMessageType.rest) IN IF ~marketStatusMessagePayload.ok THEN Fail ELSE
    Ok([ marketStatusMessagePayload |-> marketStatusMessagePayload.value ], marketStatusMessagePayload.rest)

ZeroMarketStatusMessage ==
    [ marketStatusMessagePayload |-> ZeroMarketStatusMessagePayload ]

(* Market Status Message at zero, then each field in turn at the values it is checked at *)
CheckedMarketStatusMessage ==
    { ZeroMarketStatusMessage }
        \cup { [ZeroMarketStatusMessage EXCEPT !.marketStatusMessagePayload = one] : one \in CheckedMarketStatusMessagePayload }

(***************************************************************************)
(* Timestamp 1: 8 bytes                                                    *)
(***************************************************************************)

Timestamp111 ==
    [ seconds     : Sample(4),
      nanoseconds : Sample(4) ]

EncodeTimestamp111(message) ==
    message.seconds
        \o message.nanoseconds

DecodeTimestamp111(bytes) ==
    LET seconds == ReadBytes(bytes, 4) IN IF ~seconds.ok THEN Fail ELSE
    LET nanoseconds == ReadBytes(seconds.rest, 4) IN IF ~nanoseconds.ok THEN Fail ELSE
    Ok([ seconds     |-> seconds.value,
         nanoseconds |-> nanoseconds.value ], nanoseconds.rest)

ZeroTimestamp111 ==
    [ seconds     |-> [i \in 1 .. 4 |-> 0],
      nanoseconds |-> [i \in 1 .. 4 |-> 0] ]

(* Timestamp 1 at zero, then each field in turn at the values it is checked at *)
CheckedTimestamp111 ==
    { ZeroTimestamp111 }
        \cup { [ZeroTimestamp111 EXCEPT !.seconds = one] : one \in Sample(4) }
        \cup { [ZeroTimestamp111 EXCEPT !.nanoseconds = one] : one \in Sample(4) }

(***************************************************************************)
(* Auction Status Message: 124 bytes                                       *)
(***************************************************************************)

AuctionStatusMessage ==
    [ participantId                     : Sample(1),
      timestamp1                        : Timestamp111,
      messageId                         : Sample(1),
      transactionId                     : Sample(4),
      participantReferenceNumber        : Sample(8),
      securitySymbol                    : Sample(11),
      instrumentType                    : Sample(1),
      auctionCollarReferencePrice       : Sample(8),
      auctionCollarUpperThresholdPrice  : Sample(8),
      auctionCollarLowerThresholdPrice  : Sample(8),
      numberOfExtensions                : Sample(1),
      shortSaleRestrictionIndicator     : Sample(1),
      primaryListingMarketParticipantId : Sample(1),
      financialStatusIndicator          : Sample(1),
      reserved62                        : Sample(62) ]

EncodeAuctionStatusMessage(message) ==
    message.participantId
        \o EncodeTimestamp111(message.timestamp1)
        \o message.messageId
        \o message.transactionId
        \o message.participantReferenceNumber
        \o message.securitySymbol
        \o message.instrumentType
        \o message.auctionCollarReferencePrice
        \o message.auctionCollarUpperThresholdPrice
        \o message.auctionCollarLowerThresholdPrice
        \o message.numberOfExtensions
        \o message.shortSaleRestrictionIndicator
        \o message.primaryListingMarketParticipantId
        \o message.financialStatusIndicator
        \o message.reserved62

DecodeAuctionStatusMessage(bytes) ==
    LET participantId == ReadBytes(bytes, 1) IN IF ~participantId.ok THEN Fail ELSE
    LET timestamp1 == DecodeTimestamp111(participantId.rest) IN IF ~timestamp1.ok THEN Fail ELSE
    LET messageId == ReadBytes(timestamp1.rest, 1) IN IF ~messageId.ok THEN Fail ELSE
    LET transactionId == ReadBytes(messageId.rest, 4) IN IF ~transactionId.ok THEN Fail ELSE
    LET participantReferenceNumber == ReadBytes(transactionId.rest, 8) IN IF ~participantReferenceNumber.ok THEN Fail ELSE
    LET securitySymbol == ReadBytes(participantReferenceNumber.rest, 11) IN IF ~securitySymbol.ok THEN Fail ELSE
    LET instrumentType == ReadBytes(securitySymbol.rest, 1) IN IF ~instrumentType.ok THEN Fail ELSE
    LET auctionCollarReferencePrice == ReadBytes(instrumentType.rest, 8) IN IF ~auctionCollarReferencePrice.ok THEN Fail ELSE
    LET auctionCollarUpperThresholdPrice == ReadBytes(auctionCollarReferencePrice.rest, 8) IN IF ~auctionCollarUpperThresholdPrice.ok THEN Fail ELSE
    LET auctionCollarLowerThresholdPrice == ReadBytes(auctionCollarUpperThresholdPrice.rest, 8) IN IF ~auctionCollarLowerThresholdPrice.ok THEN Fail ELSE
    LET numberOfExtensions == ReadBytes(auctionCollarLowerThresholdPrice.rest, 1) IN IF ~numberOfExtensions.ok THEN Fail ELSE
    LET shortSaleRestrictionIndicator == ReadBytes(numberOfExtensions.rest, 1) IN IF ~shortSaleRestrictionIndicator.ok THEN Fail ELSE
    LET primaryListingMarketParticipantId == ReadBytes(shortSaleRestrictionIndicator.rest, 1) IN IF ~primaryListingMarketParticipantId.ok THEN Fail ELSE
    LET financialStatusIndicator == ReadBytes(primaryListingMarketParticipantId.rest, 1) IN IF ~financialStatusIndicator.ok THEN Fail ELSE
    LET reserved62 == ReadBytes(financialStatusIndicator.rest, 62) IN IF ~reserved62.ok THEN Fail ELSE
    Ok([ participantId                     |-> participantId.value,
         timestamp1                        |-> timestamp1.value,
         messageId                         |-> messageId.value,
         transactionId                     |-> transactionId.value,
         participantReferenceNumber        |-> participantReferenceNumber.value,
         securitySymbol                    |-> securitySymbol.value,
         instrumentType                    |-> instrumentType.value,
         auctionCollarReferencePrice       |-> auctionCollarReferencePrice.value,
         auctionCollarUpperThresholdPrice  |-> auctionCollarUpperThresholdPrice.value,
         auctionCollarLowerThresholdPrice  |-> auctionCollarLowerThresholdPrice.value,
         numberOfExtensions                |-> numberOfExtensions.value,
         shortSaleRestrictionIndicator     |-> shortSaleRestrictionIndicator.value,
         primaryListingMarketParticipantId |-> primaryListingMarketParticipantId.value,
         financialStatusIndicator          |-> financialStatusIndicator.value,
         reserved62                        |-> reserved62.value ], reserved62.rest)

ZeroAuctionStatusMessage ==
    [ participantId                     |-> [i \in 1 .. 1 |-> 0],
      timestamp1                        |-> ZeroTimestamp111,
      messageId                         |-> [i \in 1 .. 1 |-> 0],
      transactionId                     |-> [i \in 1 .. 4 |-> 0],
      participantReferenceNumber        |-> [i \in 1 .. 8 |-> 0],
      securitySymbol                    |-> [i \in 1 .. 11 |-> 0],
      instrumentType                    |-> [i \in 1 .. 1 |-> 0],
      auctionCollarReferencePrice       |-> [i \in 1 .. 8 |-> 0],
      auctionCollarUpperThresholdPrice  |-> [i \in 1 .. 8 |-> 0],
      auctionCollarLowerThresholdPrice  |-> [i \in 1 .. 8 |-> 0],
      numberOfExtensions                |-> [i \in 1 .. 1 |-> 0],
      shortSaleRestrictionIndicator     |-> [i \in 1 .. 1 |-> 0],
      primaryListingMarketParticipantId |-> [i \in 1 .. 1 |-> 0],
      financialStatusIndicator          |-> [i \in 1 .. 1 |-> 0],
      reserved62                        |-> [i \in 1 .. 62 |-> 0] ]

(* Auction Status Message at zero, then each field in turn at the values it is checked at *)
CheckedAuctionStatusMessage ==
    { ZeroAuctionStatusMessage }
        \cup { [ZeroAuctionStatusMessage EXCEPT !.participantId = one] : one \in Sample(1) }
        \cup { [ZeroAuctionStatusMessage EXCEPT !.timestamp1 = one] : one \in CheckedTimestamp111 }
        \cup { [ZeroAuctionStatusMessage EXCEPT !.messageId = one] : one \in Sample(1) }
        \cup { [ZeroAuctionStatusMessage EXCEPT !.transactionId = one] : one \in Sample(4) }
        \cup { [ZeroAuctionStatusMessage EXCEPT !.participantReferenceNumber = one] : one \in Sample(8) }
        \cup { [ZeroAuctionStatusMessage EXCEPT !.securitySymbol = one] : one \in Sample(11) }
        \cup { [ZeroAuctionStatusMessage EXCEPT !.instrumentType = one] : one \in Sample(1) }
        \cup { [ZeroAuctionStatusMessage EXCEPT !.auctionCollarReferencePrice = one] : one \in Sample(8) }
        \cup { [ZeroAuctionStatusMessage EXCEPT !.auctionCollarUpperThresholdPrice = one] : one \in Sample(8) }
        \cup { [ZeroAuctionStatusMessage EXCEPT !.auctionCollarLowerThresholdPrice = one] : one \in Sample(8) }
        \cup { [ZeroAuctionStatusMessage EXCEPT !.numberOfExtensions = one] : one \in Sample(1) }
        \cup { [ZeroAuctionStatusMessage EXCEPT !.shortSaleRestrictionIndicator = one] : one \in Sample(1) }
        \cup { [ZeroAuctionStatusMessage EXCEPT !.primaryListingMarketParticipantId = one] : one \in Sample(1) }
        \cup { [ZeroAuctionStatusMessage EXCEPT !.financialStatusIndicator = one] : one \in Sample(1) }
        \cup { [ZeroAuctionStatusMessage EXCEPT !.reserved62 = one] : one \in Sample(62) }

(***************************************************************************)
(* Timestamp 1: 8 bytes                                                    *)
(***************************************************************************)

Timestamp112 ==
    [ seconds     : Sample(4),
      nanoseconds : Sample(4) ]

EncodeTimestamp112(message) ==
    message.seconds
        \o message.nanoseconds

DecodeTimestamp112(bytes) ==
    LET seconds == ReadBytes(bytes, 4) IN IF ~seconds.ok THEN Fail ELSE
    LET nanoseconds == ReadBytes(seconds.rest, 4) IN IF ~nanoseconds.ok THEN Fail ELSE
    Ok([ seconds     |-> seconds.value,
         nanoseconds |-> nanoseconds.value ], nanoseconds.rest)

ZeroTimestamp112 ==
    [ seconds     |-> [i \in 1 .. 4 |-> 0],
      nanoseconds |-> [i \in 1 .. 4 |-> 0] ]

(* Timestamp 1 at zero, then each field in turn at the values it is checked at *)
CheckedTimestamp112 ==
    { ZeroTimestamp112 }
        \cup { [ZeroTimestamp112 EXCEPT !.seconds = one] : one \in Sample(4) }
        \cup { [ZeroTimestamp112 EXCEPT !.nanoseconds = one] : one \in Sample(4) }

(***************************************************************************)
(* National Best Bid Long Appendage: 18 bytes                              *)
(***************************************************************************)

NationalBestBidLongAppendage ==
    [ bestBidParticipantId      : Sample(1),
      bestBidQuoteCondition     : Sample(1),
      bestBidPriceLong          : Sample(8),
      bestBidSizeLong           : Sample(4),
      finraBestBidMarketMakerId : Sample(4) ]

EncodeNationalBestBidLongAppendage(message) ==
    message.bestBidParticipantId
        \o message.bestBidQuoteCondition
        \o message.bestBidPriceLong
        \o message.bestBidSizeLong
        \o message.finraBestBidMarketMakerId

DecodeNationalBestBidLongAppendage(bytes) ==
    LET bestBidParticipantId == ReadBytes(bytes, 1) IN IF ~bestBidParticipantId.ok THEN Fail ELSE
    LET bestBidQuoteCondition == ReadBytes(bestBidParticipantId.rest, 1) IN IF ~bestBidQuoteCondition.ok THEN Fail ELSE
    LET bestBidPriceLong == ReadBytes(bestBidQuoteCondition.rest, 8) IN IF ~bestBidPriceLong.ok THEN Fail ELSE
    LET bestBidSizeLong == ReadBytes(bestBidPriceLong.rest, 4) IN IF ~bestBidSizeLong.ok THEN Fail ELSE
    LET finraBestBidMarketMakerId == ReadBytes(bestBidSizeLong.rest, 4) IN IF ~finraBestBidMarketMakerId.ok THEN Fail ELSE
    Ok([ bestBidParticipantId      |-> bestBidParticipantId.value,
         bestBidQuoteCondition     |-> bestBidQuoteCondition.value,
         bestBidPriceLong          |-> bestBidPriceLong.value,
         bestBidSizeLong           |-> bestBidSizeLong.value,
         finraBestBidMarketMakerId |-> finraBestBidMarketMakerId.value ], finraBestBidMarketMakerId.rest)

ZeroNationalBestBidLongAppendage ==
    [ bestBidParticipantId      |-> [i \in 1 .. 1 |-> 0],
      bestBidQuoteCondition     |-> [i \in 1 .. 1 |-> 0],
      bestBidPriceLong          |-> [i \in 1 .. 8 |-> 0],
      bestBidSizeLong           |-> [i \in 1 .. 4 |-> 0],
      finraBestBidMarketMakerId |-> [i \in 1 .. 4 |-> 0] ]

(* National Best Bid Long Appendage at zero, then each field in turn at the values it is checked at *)
CheckedNationalBestBidLongAppendage ==
    { ZeroNationalBestBidLongAppendage }
        \cup { [ZeroNationalBestBidLongAppendage EXCEPT !.bestBidParticipantId = one] : one \in Sample(1) }
        \cup { [ZeroNationalBestBidLongAppendage EXCEPT !.bestBidQuoteCondition = one] : one \in Sample(1) }
        \cup { [ZeroNationalBestBidLongAppendage EXCEPT !.bestBidPriceLong = one] : one \in Sample(8) }
        \cup { [ZeroNationalBestBidLongAppendage EXCEPT !.bestBidSizeLong = one] : one \in Sample(4) }
        \cup { [ZeroNationalBestBidLongAppendage EXCEPT !.finraBestBidMarketMakerId = one] : one \in Sample(4) }

(***************************************************************************)
(* National Best Offer Long Appendage: 18 bytes                            *)
(***************************************************************************)

NationalBestOfferLongAppendage ==
    [ bestOfferParticipantId      : Sample(1),
      bestOfferQuoteCondition     : Sample(1),
      bestOfferPriceLong          : Sample(8),
      bestOfferSizeLong           : Sample(4),
      finraBestOfferMarketMakerId : Sample(4) ]

EncodeNationalBestOfferLongAppendage(message) ==
    message.bestOfferParticipantId
        \o message.bestOfferQuoteCondition
        \o message.bestOfferPriceLong
        \o message.bestOfferSizeLong
        \o message.finraBestOfferMarketMakerId

DecodeNationalBestOfferLongAppendage(bytes) ==
    LET bestOfferParticipantId == ReadBytes(bytes, 1) IN IF ~bestOfferParticipantId.ok THEN Fail ELSE
    LET bestOfferQuoteCondition == ReadBytes(bestOfferParticipantId.rest, 1) IN IF ~bestOfferQuoteCondition.ok THEN Fail ELSE
    LET bestOfferPriceLong == ReadBytes(bestOfferQuoteCondition.rest, 8) IN IF ~bestOfferPriceLong.ok THEN Fail ELSE
    LET bestOfferSizeLong == ReadBytes(bestOfferPriceLong.rest, 4) IN IF ~bestOfferSizeLong.ok THEN Fail ELSE
    LET finraBestOfferMarketMakerId == ReadBytes(bestOfferSizeLong.rest, 4) IN IF ~finraBestOfferMarketMakerId.ok THEN Fail ELSE
    Ok([ bestOfferParticipantId      |-> bestOfferParticipantId.value,
         bestOfferQuoteCondition     |-> bestOfferQuoteCondition.value,
         bestOfferPriceLong          |-> bestOfferPriceLong.value,
         bestOfferSizeLong           |-> bestOfferSizeLong.value,
         finraBestOfferMarketMakerId |-> finraBestOfferMarketMakerId.value ], finraBestOfferMarketMakerId.rest)

ZeroNationalBestOfferLongAppendage ==
    [ bestOfferParticipantId      |-> [i \in 1 .. 1 |-> 0],
      bestOfferQuoteCondition     |-> [i \in 1 .. 1 |-> 0],
      bestOfferPriceLong          |-> [i \in 1 .. 8 |-> 0],
      bestOfferSizeLong           |-> [i \in 1 .. 4 |-> 0],
      finraBestOfferMarketMakerId |-> [i \in 1 .. 4 |-> 0] ]

(* National Best Offer Long Appendage at zero, then each field in turn at the values it is checked at *)
CheckedNationalBestOfferLongAppendage ==
    { ZeroNationalBestOfferLongAppendage }
        \cup { [ZeroNationalBestOfferLongAppendage EXCEPT !.bestOfferParticipantId = one] : one \in Sample(1) }
        \cup { [ZeroNationalBestOfferLongAppendage EXCEPT !.bestOfferQuoteCondition = one] : one \in Sample(1) }
        \cup { [ZeroNationalBestOfferLongAppendage EXCEPT !.bestOfferPriceLong = one] : one \in Sample(8) }
        \cup { [ZeroNationalBestOfferLongAppendage EXCEPT !.bestOfferSizeLong = one] : one \in Sample(4) }
        \cup { [ZeroNationalBestOfferLongAppendage EXCEPT !.finraBestOfferMarketMakerId = one] : one \in Sample(4) }

(***************************************************************************)
(* National Best Bid And Offer Long Appendage: 36 bytes                    *)
(***************************************************************************)

NationalBestBidAndOfferLongAppendage ==
    [ bestBidParticipantId        : Sample(1),
      bestBidQuoteCondition       : Sample(1),
      bestBidPriceLong            : Sample(8),
      bestBidSizeLong             : Sample(4),
      finraBestBidMarketMakerId   : Sample(4),
      bestOfferParticipantId      : Sample(1),
      bestOfferQuoteCondition     : Sample(1),
      bestOfferPriceLong          : Sample(8),
      bestOfferSizeLong           : Sample(4),
      finraBestOfferMarketMakerId : Sample(4) ]

EncodeNationalBestBidAndOfferLongAppendage(message) ==
    message.bestBidParticipantId
        \o message.bestBidQuoteCondition
        \o message.bestBidPriceLong
        \o message.bestBidSizeLong
        \o message.finraBestBidMarketMakerId
        \o message.bestOfferParticipantId
        \o message.bestOfferQuoteCondition
        \o message.bestOfferPriceLong
        \o message.bestOfferSizeLong
        \o message.finraBestOfferMarketMakerId

DecodeNationalBestBidAndOfferLongAppendage(bytes) ==
    LET bestBidParticipantId == ReadBytes(bytes, 1) IN IF ~bestBidParticipantId.ok THEN Fail ELSE
    LET bestBidQuoteCondition == ReadBytes(bestBidParticipantId.rest, 1) IN IF ~bestBidQuoteCondition.ok THEN Fail ELSE
    LET bestBidPriceLong == ReadBytes(bestBidQuoteCondition.rest, 8) IN IF ~bestBidPriceLong.ok THEN Fail ELSE
    LET bestBidSizeLong == ReadBytes(bestBidPriceLong.rest, 4) IN IF ~bestBidSizeLong.ok THEN Fail ELSE
    LET finraBestBidMarketMakerId == ReadBytes(bestBidSizeLong.rest, 4) IN IF ~finraBestBidMarketMakerId.ok THEN Fail ELSE
    LET bestOfferParticipantId == ReadBytes(finraBestBidMarketMakerId.rest, 1) IN IF ~bestOfferParticipantId.ok THEN Fail ELSE
    LET bestOfferQuoteCondition == ReadBytes(bestOfferParticipantId.rest, 1) IN IF ~bestOfferQuoteCondition.ok THEN Fail ELSE
    LET bestOfferPriceLong == ReadBytes(bestOfferQuoteCondition.rest, 8) IN IF ~bestOfferPriceLong.ok THEN Fail ELSE
    LET bestOfferSizeLong == ReadBytes(bestOfferPriceLong.rest, 4) IN IF ~bestOfferSizeLong.ok THEN Fail ELSE
    LET finraBestOfferMarketMakerId == ReadBytes(bestOfferSizeLong.rest, 4) IN IF ~finraBestOfferMarketMakerId.ok THEN Fail ELSE
    Ok([ bestBidParticipantId        |-> bestBidParticipantId.value,
         bestBidQuoteCondition       |-> bestBidQuoteCondition.value,
         bestBidPriceLong            |-> bestBidPriceLong.value,
         bestBidSizeLong             |-> bestBidSizeLong.value,
         finraBestBidMarketMakerId   |-> finraBestBidMarketMakerId.value,
         bestOfferParticipantId      |-> bestOfferParticipantId.value,
         bestOfferQuoteCondition     |-> bestOfferQuoteCondition.value,
         bestOfferPriceLong          |-> bestOfferPriceLong.value,
         bestOfferSizeLong           |-> bestOfferSizeLong.value,
         finraBestOfferMarketMakerId |-> finraBestOfferMarketMakerId.value ], finraBestOfferMarketMakerId.rest)

ZeroNationalBestBidAndOfferLongAppendage ==
    [ bestBidParticipantId        |-> [i \in 1 .. 1 |-> 0],
      bestBidQuoteCondition       |-> [i \in 1 .. 1 |-> 0],
      bestBidPriceLong            |-> [i \in 1 .. 8 |-> 0],
      bestBidSizeLong             |-> [i \in 1 .. 4 |-> 0],
      finraBestBidMarketMakerId   |-> [i \in 1 .. 4 |-> 0],
      bestOfferParticipantId      |-> [i \in 1 .. 1 |-> 0],
      bestOfferQuoteCondition     |-> [i \in 1 .. 1 |-> 0],
      bestOfferPriceLong          |-> [i \in 1 .. 8 |-> 0],
      bestOfferSizeLong           |-> [i \in 1 .. 4 |-> 0],
      finraBestOfferMarketMakerId |-> [i \in 1 .. 4 |-> 0] ]

(* National Best Bid And Offer Long Appendage at zero, then each field in turn at the values it is checked at *)
CheckedNationalBestBidAndOfferLongAppendage ==
    { ZeroNationalBestBidAndOfferLongAppendage }
        \cup { [ZeroNationalBestBidAndOfferLongAppendage EXCEPT !.bestBidParticipantId = one] : one \in Sample(1) }
        \cup { [ZeroNationalBestBidAndOfferLongAppendage EXCEPT !.bestBidQuoteCondition = one] : one \in Sample(1) }
        \cup { [ZeroNationalBestBidAndOfferLongAppendage EXCEPT !.bestBidPriceLong = one] : one \in Sample(8) }
        \cup { [ZeroNationalBestBidAndOfferLongAppendage EXCEPT !.bestBidSizeLong = one] : one \in Sample(4) }
        \cup { [ZeroNationalBestBidAndOfferLongAppendage EXCEPT !.finraBestBidMarketMakerId = one] : one \in Sample(4) }
        \cup { [ZeroNationalBestBidAndOfferLongAppendage EXCEPT !.bestOfferParticipantId = one] : one \in Sample(1) }
        \cup { [ZeroNationalBestBidAndOfferLongAppendage EXCEPT !.bestOfferQuoteCondition = one] : one \in Sample(1) }
        \cup { [ZeroNationalBestBidAndOfferLongAppendage EXCEPT !.bestOfferPriceLong = one] : one \in Sample(8) }
        \cup { [ZeroNationalBestBidAndOfferLongAppendage EXCEPT !.bestOfferSizeLong = one] : one \in Sample(4) }
        \cup { [ZeroNationalBestBidAndOfferLongAppendage EXCEPT !.finraBestOfferMarketMakerId = one] : one \in Sample(4) }

(***************************************************************************)
(* National Best Bid Short Appendage: 5 bytes                              *)
(***************************************************************************)

NationalBestBidShortAppendage ==
    [ bestBidParticipantId : Sample(1),
      bestBidPriceShort    : Sample(2),
      bestBidSizeShort     : Sample(2) ]

EncodeNationalBestBidShortAppendage(message) ==
    message.bestBidParticipantId
        \o message.bestBidPriceShort
        \o message.bestBidSizeShort

DecodeNationalBestBidShortAppendage(bytes) ==
    LET bestBidParticipantId == ReadBytes(bytes, 1) IN IF ~bestBidParticipantId.ok THEN Fail ELSE
    LET bestBidPriceShort == ReadBytes(bestBidParticipantId.rest, 2) IN IF ~bestBidPriceShort.ok THEN Fail ELSE
    LET bestBidSizeShort == ReadBytes(bestBidPriceShort.rest, 2) IN IF ~bestBidSizeShort.ok THEN Fail ELSE
    Ok([ bestBidParticipantId |-> bestBidParticipantId.value,
         bestBidPriceShort    |-> bestBidPriceShort.value,
         bestBidSizeShort     |-> bestBidSizeShort.value ], bestBidSizeShort.rest)

ZeroNationalBestBidShortAppendage ==
    [ bestBidParticipantId |-> [i \in 1 .. 1 |-> 0],
      bestBidPriceShort    |-> [i \in 1 .. 2 |-> 0],
      bestBidSizeShort     |-> [i \in 1 .. 2 |-> 0] ]

(* National Best Bid Short Appendage at zero, then each field in turn at the values it is checked at *)
CheckedNationalBestBidShortAppendage ==
    { ZeroNationalBestBidShortAppendage }
        \cup { [ZeroNationalBestBidShortAppendage EXCEPT !.bestBidParticipantId = one] : one \in Sample(1) }
        \cup { [ZeroNationalBestBidShortAppendage EXCEPT !.bestBidPriceShort = one] : one \in Sample(2) }
        \cup { [ZeroNationalBestBidShortAppendage EXCEPT !.bestBidSizeShort = one] : one \in Sample(2) }

(***************************************************************************)
(* National Best Offer Short Appendage: 5 bytes                            *)
(***************************************************************************)

NationalBestOfferShortAppendage ==
    [ bestOfferParticipantId : Sample(1),
      bestOfferPriceShort    : Sample(2),
      bestOfferSizeShort     : Sample(2) ]

EncodeNationalBestOfferShortAppendage(message) ==
    message.bestOfferParticipantId
        \o message.bestOfferPriceShort
        \o message.bestOfferSizeShort

DecodeNationalBestOfferShortAppendage(bytes) ==
    LET bestOfferParticipantId == ReadBytes(bytes, 1) IN IF ~bestOfferParticipantId.ok THEN Fail ELSE
    LET bestOfferPriceShort == ReadBytes(bestOfferParticipantId.rest, 2) IN IF ~bestOfferPriceShort.ok THEN Fail ELSE
    LET bestOfferSizeShort == ReadBytes(bestOfferPriceShort.rest, 2) IN IF ~bestOfferSizeShort.ok THEN Fail ELSE
    Ok([ bestOfferParticipantId |-> bestOfferParticipantId.value,
         bestOfferPriceShort    |-> bestOfferPriceShort.value,
         bestOfferSizeShort     |-> bestOfferSizeShort.value ], bestOfferSizeShort.rest)

ZeroNationalBestOfferShortAppendage ==
    [ bestOfferParticipantId |-> [i \in 1 .. 1 |-> 0],
      bestOfferPriceShort    |-> [i \in 1 .. 2 |-> 0],
      bestOfferSizeShort     |-> [i \in 1 .. 2 |-> 0] ]

(* National Best Offer Short Appendage at zero, then each field in turn at the values it is checked at *)
CheckedNationalBestOfferShortAppendage ==
    { ZeroNationalBestOfferShortAppendage }
        \cup { [ZeroNationalBestOfferShortAppendage EXCEPT !.bestOfferParticipantId = one] : one \in Sample(1) }
        \cup { [ZeroNationalBestOfferShortAppendage EXCEPT !.bestOfferPriceShort = one] : one \in Sample(2) }
        \cup { [ZeroNationalBestOfferShortAppendage EXCEPT !.bestOfferSizeShort = one] : one \in Sample(2) }

(***************************************************************************)
(* National Best Bid And Offer Short Appendage: 10 bytes                   *)
(***************************************************************************)

NationalBestBidAndOfferShortAppendage ==
    [ bestBidParticipantId   : Sample(1),
      bestBidPriceShort      : Sample(2),
      bestBidSizeShort       : Sample(2),
      bestOfferParticipantId : Sample(1),
      bestOfferPriceShort    : Sample(2),
      bestOfferSizeShort     : Sample(2) ]

EncodeNationalBestBidAndOfferShortAppendage(message) ==
    message.bestBidParticipantId
        \o message.bestBidPriceShort
        \o message.bestBidSizeShort
        \o message.bestOfferParticipantId
        \o message.bestOfferPriceShort
        \o message.bestOfferSizeShort

DecodeNationalBestBidAndOfferShortAppendage(bytes) ==
    LET bestBidParticipantId == ReadBytes(bytes, 1) IN IF ~bestBidParticipantId.ok THEN Fail ELSE
    LET bestBidPriceShort == ReadBytes(bestBidParticipantId.rest, 2) IN IF ~bestBidPriceShort.ok THEN Fail ELSE
    LET bestBidSizeShort == ReadBytes(bestBidPriceShort.rest, 2) IN IF ~bestBidSizeShort.ok THEN Fail ELSE
    LET bestOfferParticipantId == ReadBytes(bestBidSizeShort.rest, 1) IN IF ~bestOfferParticipantId.ok THEN Fail ELSE
    LET bestOfferPriceShort == ReadBytes(bestOfferParticipantId.rest, 2) IN IF ~bestOfferPriceShort.ok THEN Fail ELSE
    LET bestOfferSizeShort == ReadBytes(bestOfferPriceShort.rest, 2) IN IF ~bestOfferSizeShort.ok THEN Fail ELSE
    Ok([ bestBidParticipantId   |-> bestBidParticipantId.value,
         bestBidPriceShort      |-> bestBidPriceShort.value,
         bestBidSizeShort       |-> bestBidSizeShort.value,
         bestOfferParticipantId |-> bestOfferParticipantId.value,
         bestOfferPriceShort    |-> bestOfferPriceShort.value,
         bestOfferSizeShort     |-> bestOfferSizeShort.value ], bestOfferSizeShort.rest)

ZeroNationalBestBidAndOfferShortAppendage ==
    [ bestBidParticipantId   |-> [i \in 1 .. 1 |-> 0],
      bestBidPriceShort      |-> [i \in 1 .. 2 |-> 0],
      bestBidSizeShort       |-> [i \in 1 .. 2 |-> 0],
      bestOfferParticipantId |-> [i \in 1 .. 1 |-> 0],
      bestOfferPriceShort    |-> [i \in 1 .. 2 |-> 0],
      bestOfferSizeShort     |-> [i \in 1 .. 2 |-> 0] ]

(* National Best Bid And Offer Short Appendage at zero, then each field in turn at the values it is checked at *)
CheckedNationalBestBidAndOfferShortAppendage ==
    { ZeroNationalBestBidAndOfferShortAppendage }
        \cup { [ZeroNationalBestBidAndOfferShortAppendage EXCEPT !.bestBidParticipantId = one] : one \in Sample(1) }
        \cup { [ZeroNationalBestBidAndOfferShortAppendage EXCEPT !.bestBidPriceShort = one] : one \in Sample(2) }
        \cup { [ZeroNationalBestBidAndOfferShortAppendage EXCEPT !.bestBidSizeShort = one] : one \in Sample(2) }
        \cup { [ZeroNationalBestBidAndOfferShortAppendage EXCEPT !.bestOfferParticipantId = one] : one \in Sample(1) }
        \cup { [ZeroNationalBestBidAndOfferShortAppendage EXCEPT !.bestOfferPriceShort = one] : one \in Sample(2) }
        \cup { [ZeroNationalBestBidAndOfferShortAppendage EXCEPT !.bestOfferSizeShort = one] : one \in Sample(2) }

(***************************************************************************)
(* What National Bbo Indicator decides is present                          *)
(***************************************************************************)

NationalBestBidLongAppendageCode == 81  \* "Q"
NationalBestOfferLongAppendageCode == 68  \* "D"
NationalBestBidAndOfferLongAppendageCode == 85  \* "U"
NationalBestBidShortAppendageCode == 80  \* "P"
NationalBestOfferShortAppendageCode == 67  \* "C"
NationalBestBidAndOfferShortAppendageCode == 84  \* "T"
NationalBboIndicatorNoneCode == 0  \* 

NationalBboIndicatorChoice ==
    [ tag : {NationalBestBidLongAppendageCode}, body : NationalBestBidLongAppendage ]
        \cup [ tag : {NationalBestOfferLongAppendageCode}, body : NationalBestOfferLongAppendage ]
        \cup [ tag : {NationalBestBidAndOfferLongAppendageCode}, body : NationalBestBidAndOfferLongAppendage ]
        \cup [ tag : {NationalBestBidShortAppendageCode}, body : NationalBestBidShortAppendage ]
        \cup [ tag : {NationalBestOfferShortAppendageCode}, body : NationalBestOfferShortAppendage ]
        \cup [ tag : {NationalBestBidAndOfferShortAppendageCode}, body : NationalBestBidAndOfferShortAppendage ]
        \cup [ tag : {NationalBboIndicatorNoneCode}, body : {[empty |-> 0]} ]

EncodeNationalBboIndicatorChoice(message) ==
    CASE message.tag = NationalBestBidLongAppendageCode -> EncodeNationalBestBidLongAppendage(message.body)
      [] message.tag = NationalBestOfferLongAppendageCode -> EncodeNationalBestOfferLongAppendage(message.body)
      [] message.tag = NationalBestBidAndOfferLongAppendageCode -> EncodeNationalBestBidAndOfferLongAppendage(message.body)
      [] message.tag = NationalBestBidShortAppendageCode -> EncodeNationalBestBidShortAppendage(message.body)
      [] message.tag = NationalBestOfferShortAppendageCode -> EncodeNationalBestOfferShortAppendage(message.body)
      [] message.tag = NationalBestBidAndOfferShortAppendageCode -> EncodeNationalBestBidAndOfferShortAppendage(message.body)
      [] OTHER -> << >>

DecodeNationalBboIndicatorChoice(tag, bytes) ==
    LET read ==
            CASE tag = NationalBestBidLongAppendageCode -> DecodeNationalBestBidLongAppendage(bytes)
              [] tag = NationalBestOfferLongAppendageCode -> DecodeNationalBestOfferLongAppendage(bytes)
              [] tag = NationalBestBidAndOfferLongAppendageCode -> DecodeNationalBestBidAndOfferLongAppendage(bytes)
              [] tag = NationalBestBidShortAppendageCode -> DecodeNationalBestBidShortAppendage(bytes)
              [] tag = NationalBestOfferShortAppendageCode -> DecodeNationalBestOfferShortAppendage(bytes)
              [] tag = NationalBestBidAndOfferShortAppendageCode -> DecodeNationalBestBidAndOfferShortAppendage(bytes)
              [] OTHER -> Ok([empty |-> 0], bytes)
    IN  IF ~read.ok THEN Fail ELSE Ok([tag |-> tag, body |-> read.value], read.rest)

ZeroNationalBboIndicatorChoice == [tag |-> NationalBestBidLongAppendageCode, body |-> ZeroNationalBestBidLongAppendage]

(* Each National Bbo Indicator in turn, at the values the message it names is checked at *)
CheckedNationalBboIndicatorChoice ==
    { [tag |-> NationalBestBidLongAppendageCode, body |-> one] : one \in CheckedNationalBestBidLongAppendage }
        \cup { [tag |-> NationalBestOfferLongAppendageCode, body |-> one] : one \in CheckedNationalBestOfferLongAppendage }
        \cup { [tag |-> NationalBestBidAndOfferLongAppendageCode, body |-> one] : one \in CheckedNationalBestBidAndOfferLongAppendage }
        \cup { [tag |-> NationalBestBidShortAppendageCode, body |-> one] : one \in CheckedNationalBestBidShortAppendage }
        \cup { [tag |-> NationalBestOfferShortAppendageCode, body |-> one] : one \in CheckedNationalBestOfferShortAppendage }
        \cup { [tag |-> NationalBestBidAndOfferShortAppendageCode, body |-> one] : one \in CheckedNationalBestBidAndOfferShortAppendage }
        \cup { [tag |-> NationalBboIndicatorNoneCode, body |-> [empty |-> 0]] }

(***************************************************************************)
(* Short Quote Message                                                     *)
(***************************************************************************)

ShortQuoteMessage ==
    [ participantId                     : Sample(1),
      timestamp1                        : Timestamp112,
      messageId                         : Sample(1),
      transactionId                     : Sample(4),
      participantReferenceNumber        : Sample(8),
      securitySymbol5                   : Sample(5),
      bidPriceShort                     : Sample(2),
      bidSizeShort                      : Sample(2),
      offerPriceShort                   : Sample(2),
      offerSizeShort                    : Sample(2),
      primaryListingMarketParticipantId : Sample(1),
      nationalBboIndicatorChoice        : NationalBboIndicatorChoice ]

EncodeShortQuoteMessage(message) ==
    message.participantId
        \o EncodeTimestamp112(message.timestamp1)
        \o message.messageId
        \o message.transactionId
        \o message.participantReferenceNumber
        \o message.securitySymbol5
        \o message.bidPriceShort
        \o message.bidSizeShort
        \o message.offerPriceShort
        \o message.offerSizeShort
        \o message.primaryListingMarketParticipantId
        \o EncodeUIntBE(message.nationalBboIndicatorChoice.tag, 1)
        \o EncodeNationalBboIndicatorChoice(message.nationalBboIndicatorChoice)

DecodeShortQuoteMessage(bytes) ==
    LET participantId == ReadBytes(bytes, 1) IN IF ~participantId.ok THEN Fail ELSE
    LET timestamp1 == DecodeTimestamp112(participantId.rest) IN IF ~timestamp1.ok THEN Fail ELSE
    LET messageId == ReadBytes(timestamp1.rest, 1) IN IF ~messageId.ok THEN Fail ELSE
    LET transactionId == ReadBytes(messageId.rest, 4) IN IF ~transactionId.ok THEN Fail ELSE
    LET participantReferenceNumber == ReadBytes(transactionId.rest, 8) IN IF ~participantReferenceNumber.ok THEN Fail ELSE
    LET securitySymbol5 == ReadBytes(participantReferenceNumber.rest, 5) IN IF ~securitySymbol5.ok THEN Fail ELSE
    LET bidPriceShort == ReadBytes(securitySymbol5.rest, 2) IN IF ~bidPriceShort.ok THEN Fail ELSE
    LET bidSizeShort == ReadBytes(bidPriceShort.rest, 2) IN IF ~bidSizeShort.ok THEN Fail ELSE
    LET offerPriceShort == ReadBytes(bidSizeShort.rest, 2) IN IF ~offerPriceShort.ok THEN Fail ELSE
    LET offerSizeShort == ReadBytes(offerPriceShort.rest, 2) IN IF ~offerSizeShort.ok THEN Fail ELSE
    LET primaryListingMarketParticipantId == ReadBytes(offerSizeShort.rest, 1) IN IF ~primaryListingMarketParticipantId.ok THEN Fail ELSE
    LET nationalBboIndicator == ReadUIntBE(primaryListingMarketParticipantId.rest, 1) IN IF ~nationalBboIndicator.ok THEN Fail ELSE
    LET nationalBboIndicatorChoice == DecodeNationalBboIndicatorChoice(nationalBboIndicator.value, nationalBboIndicator.rest) IN IF ~nationalBboIndicatorChoice.ok THEN Fail ELSE
    Ok([ participantId                     |-> participantId.value,
         timestamp1                        |-> timestamp1.value,
         messageId                         |-> messageId.value,
         transactionId                     |-> transactionId.value,
         participantReferenceNumber        |-> participantReferenceNumber.value,
         securitySymbol5                   |-> securitySymbol5.value,
         bidPriceShort                     |-> bidPriceShort.value,
         bidSizeShort                      |-> bidSizeShort.value,
         offerPriceShort                   |-> offerPriceShort.value,
         offerSizeShort                    |-> offerSizeShort.value,
         primaryListingMarketParticipantId |-> primaryListingMarketParticipantId.value,
         nationalBboIndicatorChoice        |-> nationalBboIndicatorChoice.value ], nationalBboIndicatorChoice.rest)

ZeroShortQuoteMessage ==
    [ participantId                     |-> [i \in 1 .. 1 |-> 0],
      timestamp1                        |-> ZeroTimestamp112,
      messageId                         |-> [i \in 1 .. 1 |-> 0],
      transactionId                     |-> [i \in 1 .. 4 |-> 0],
      participantReferenceNumber        |-> [i \in 1 .. 8 |-> 0],
      securitySymbol5                   |-> [i \in 1 .. 5 |-> 0],
      bidPriceShort                     |-> [i \in 1 .. 2 |-> 0],
      bidSizeShort                      |-> [i \in 1 .. 2 |-> 0],
      offerPriceShort                   |-> [i \in 1 .. 2 |-> 0],
      offerSizeShort                    |-> [i \in 1 .. 2 |-> 0],
      primaryListingMarketParticipantId |-> [i \in 1 .. 1 |-> 0],
      nationalBboIndicatorChoice        |-> ZeroNationalBboIndicatorChoice ]

(* Short Quote Message at zero, then each field in turn at the values it is checked at *)
CheckedShortQuoteMessage ==
    { ZeroShortQuoteMessage }
        \cup { [ZeroShortQuoteMessage EXCEPT !.participantId = one] : one \in Sample(1) }
        \cup { [ZeroShortQuoteMessage EXCEPT !.timestamp1 = one] : one \in CheckedTimestamp112 }
        \cup { [ZeroShortQuoteMessage EXCEPT !.messageId = one] : one \in Sample(1) }
        \cup { [ZeroShortQuoteMessage EXCEPT !.transactionId = one] : one \in Sample(4) }
        \cup { [ZeroShortQuoteMessage EXCEPT !.participantReferenceNumber = one] : one \in Sample(8) }
        \cup { [ZeroShortQuoteMessage EXCEPT !.securitySymbol5 = one] : one \in Sample(5) }
        \cup { [ZeroShortQuoteMessage EXCEPT !.bidPriceShort = one] : one \in Sample(2) }
        \cup { [ZeroShortQuoteMessage EXCEPT !.bidSizeShort = one] : one \in Sample(2) }
        \cup { [ZeroShortQuoteMessage EXCEPT !.offerPriceShort = one] : one \in Sample(2) }
        \cup { [ZeroShortQuoteMessage EXCEPT !.offerSizeShort = one] : one \in Sample(2) }
        \cup { [ZeroShortQuoteMessage EXCEPT !.primaryListingMarketParticipantId = one] : one \in Sample(1) }
        \cup { [ZeroShortQuoteMessage EXCEPT !.nationalBboIndicatorChoice = one] : one \in CheckedNationalBboIndicatorChoice }

(***************************************************************************)
(* Timestamp 1: 8 bytes                                                    *)
(***************************************************************************)

Timestamp113 ==
    [ seconds     : Sample(4),
      nanoseconds : Sample(4) ]

EncodeTimestamp113(message) ==
    message.seconds
        \o message.nanoseconds

DecodeTimestamp113(bytes) ==
    LET seconds == ReadBytes(bytes, 4) IN IF ~seconds.ok THEN Fail ELSE
    LET nanoseconds == ReadBytes(seconds.rest, 4) IN IF ~nanoseconds.ok THEN Fail ELSE
    Ok([ seconds     |-> seconds.value,
         nanoseconds |-> nanoseconds.value ], nanoseconds.rest)

ZeroTimestamp113 ==
    [ seconds     |-> [i \in 1 .. 4 |-> 0],
      nanoseconds |-> [i \in 1 .. 4 |-> 0] ]

(* Timestamp 1 at zero, then each field in turn at the values it is checked at *)
CheckedTimestamp113 ==
    { ZeroTimestamp113 }
        \cup { [ZeroTimestamp113 EXCEPT !.seconds = one] : one \in Sample(4) }
        \cup { [ZeroTimestamp113 EXCEPT !.nanoseconds = one] : one \in Sample(4) }

(***************************************************************************)
(* Timestamp 2: 8 bytes                                                    *)
(***************************************************************************)

Timestamp2 ==
    [ seconds     : Sample(4),
      nanoseconds : Sample(4) ]

EncodeTimestamp2(message) ==
    message.seconds
        \o message.nanoseconds

DecodeTimestamp2(bytes) ==
    LET seconds == ReadBytes(bytes, 4) IN IF ~seconds.ok THEN Fail ELSE
    LET nanoseconds == ReadBytes(seconds.rest, 4) IN IF ~nanoseconds.ok THEN Fail ELSE
    Ok([ seconds     |-> seconds.value,
         nanoseconds |-> nanoseconds.value ], nanoseconds.rest)

ZeroTimestamp2 ==
    [ seconds     |-> [i \in 1 .. 4 |-> 0],
      nanoseconds |-> [i \in 1 .. 4 |-> 0] ]

(* Timestamp 2 at zero, then each field in turn at the values it is checked at *)
CheckedTimestamp2 ==
    { ZeroTimestamp2 }
        \cup { [ZeroTimestamp2 EXCEPT !.seconds = one] : one \in Sample(4) }
        \cup { [ZeroTimestamp2 EXCEPT !.nanoseconds = one] : one \in Sample(4) }

(***************************************************************************)
(* National Best Bid Long Appendage: 18 bytes                              *)
(***************************************************************************)

NationalBestBidLongAppendage2 ==
    [ bestBidParticipantId      : Sample(1),
      bestBidQuoteCondition     : Sample(1),
      bestBidPriceLong          : Sample(8),
      bestBidSizeLong           : Sample(4),
      finraBestBidMarketMakerId : Sample(4) ]

EncodeNationalBestBidLongAppendage2(message) ==
    message.bestBidParticipantId
        \o message.bestBidQuoteCondition
        \o message.bestBidPriceLong
        \o message.bestBidSizeLong
        \o message.finraBestBidMarketMakerId

DecodeNationalBestBidLongAppendage2(bytes) ==
    LET bestBidParticipantId == ReadBytes(bytes, 1) IN IF ~bestBidParticipantId.ok THEN Fail ELSE
    LET bestBidQuoteCondition == ReadBytes(bestBidParticipantId.rest, 1) IN IF ~bestBidQuoteCondition.ok THEN Fail ELSE
    LET bestBidPriceLong == ReadBytes(bestBidQuoteCondition.rest, 8) IN IF ~bestBidPriceLong.ok THEN Fail ELSE
    LET bestBidSizeLong == ReadBytes(bestBidPriceLong.rest, 4) IN IF ~bestBidSizeLong.ok THEN Fail ELSE
    LET finraBestBidMarketMakerId == ReadBytes(bestBidSizeLong.rest, 4) IN IF ~finraBestBidMarketMakerId.ok THEN Fail ELSE
    Ok([ bestBidParticipantId      |-> bestBidParticipantId.value,
         bestBidQuoteCondition     |-> bestBidQuoteCondition.value,
         bestBidPriceLong          |-> bestBidPriceLong.value,
         bestBidSizeLong           |-> bestBidSizeLong.value,
         finraBestBidMarketMakerId |-> finraBestBidMarketMakerId.value ], finraBestBidMarketMakerId.rest)

ZeroNationalBestBidLongAppendage2 ==
    [ bestBidParticipantId      |-> [i \in 1 .. 1 |-> 0],
      bestBidQuoteCondition     |-> [i \in 1 .. 1 |-> 0],
      bestBidPriceLong          |-> [i \in 1 .. 8 |-> 0],
      bestBidSizeLong           |-> [i \in 1 .. 4 |-> 0],
      finraBestBidMarketMakerId |-> [i \in 1 .. 4 |-> 0] ]

(* National Best Bid Long Appendage at zero, then each field in turn at the values it is checked at *)
CheckedNationalBestBidLongAppendage2 ==
    { ZeroNationalBestBidLongAppendage2 }
        \cup { [ZeroNationalBestBidLongAppendage2 EXCEPT !.bestBidParticipantId = one] : one \in Sample(1) }
        \cup { [ZeroNationalBestBidLongAppendage2 EXCEPT !.bestBidQuoteCondition = one] : one \in Sample(1) }
        \cup { [ZeroNationalBestBidLongAppendage2 EXCEPT !.bestBidPriceLong = one] : one \in Sample(8) }
        \cup { [ZeroNationalBestBidLongAppendage2 EXCEPT !.bestBidSizeLong = one] : one \in Sample(4) }
        \cup { [ZeroNationalBestBidLongAppendage2 EXCEPT !.finraBestBidMarketMakerId = one] : one \in Sample(4) }

(***************************************************************************)
(* National Best Offer Long Appendage: 18 bytes                            *)
(***************************************************************************)

NationalBestOfferLongAppendage2 ==
    [ bestOfferParticipantId      : Sample(1),
      bestOfferQuoteCondition     : Sample(1),
      bestOfferPriceLong          : Sample(8),
      bestOfferSizeLong           : Sample(4),
      finraBestOfferMarketMakerId : Sample(4) ]

EncodeNationalBestOfferLongAppendage2(message) ==
    message.bestOfferParticipantId
        \o message.bestOfferQuoteCondition
        \o message.bestOfferPriceLong
        \o message.bestOfferSizeLong
        \o message.finraBestOfferMarketMakerId

DecodeNationalBestOfferLongAppendage2(bytes) ==
    LET bestOfferParticipantId == ReadBytes(bytes, 1) IN IF ~bestOfferParticipantId.ok THEN Fail ELSE
    LET bestOfferQuoteCondition == ReadBytes(bestOfferParticipantId.rest, 1) IN IF ~bestOfferQuoteCondition.ok THEN Fail ELSE
    LET bestOfferPriceLong == ReadBytes(bestOfferQuoteCondition.rest, 8) IN IF ~bestOfferPriceLong.ok THEN Fail ELSE
    LET bestOfferSizeLong == ReadBytes(bestOfferPriceLong.rest, 4) IN IF ~bestOfferSizeLong.ok THEN Fail ELSE
    LET finraBestOfferMarketMakerId == ReadBytes(bestOfferSizeLong.rest, 4) IN IF ~finraBestOfferMarketMakerId.ok THEN Fail ELSE
    Ok([ bestOfferParticipantId      |-> bestOfferParticipantId.value,
         bestOfferQuoteCondition     |-> bestOfferQuoteCondition.value,
         bestOfferPriceLong          |-> bestOfferPriceLong.value,
         bestOfferSizeLong           |-> bestOfferSizeLong.value,
         finraBestOfferMarketMakerId |-> finraBestOfferMarketMakerId.value ], finraBestOfferMarketMakerId.rest)

ZeroNationalBestOfferLongAppendage2 ==
    [ bestOfferParticipantId      |-> [i \in 1 .. 1 |-> 0],
      bestOfferQuoteCondition     |-> [i \in 1 .. 1 |-> 0],
      bestOfferPriceLong          |-> [i \in 1 .. 8 |-> 0],
      bestOfferSizeLong           |-> [i \in 1 .. 4 |-> 0],
      finraBestOfferMarketMakerId |-> [i \in 1 .. 4 |-> 0] ]

(* National Best Offer Long Appendage at zero, then each field in turn at the values it is checked at *)
CheckedNationalBestOfferLongAppendage2 ==
    { ZeroNationalBestOfferLongAppendage2 }
        \cup { [ZeroNationalBestOfferLongAppendage2 EXCEPT !.bestOfferParticipantId = one] : one \in Sample(1) }
        \cup { [ZeroNationalBestOfferLongAppendage2 EXCEPT !.bestOfferQuoteCondition = one] : one \in Sample(1) }
        \cup { [ZeroNationalBestOfferLongAppendage2 EXCEPT !.bestOfferPriceLong = one] : one \in Sample(8) }
        \cup { [ZeroNationalBestOfferLongAppendage2 EXCEPT !.bestOfferSizeLong = one] : one \in Sample(4) }
        \cup { [ZeroNationalBestOfferLongAppendage2 EXCEPT !.finraBestOfferMarketMakerId = one] : one \in Sample(4) }

(***************************************************************************)
(* National Best Bid And Offer Long Appendage: 36 bytes                    *)
(***************************************************************************)

NationalBestBidAndOfferLongAppendage2 ==
    [ bestBidParticipantId        : Sample(1),
      bestBidQuoteCondition       : Sample(1),
      bestBidPriceLong            : Sample(8),
      bestBidSizeLong             : Sample(4),
      finraBestBidMarketMakerId   : Sample(4),
      bestOfferParticipantId      : Sample(1),
      bestOfferQuoteCondition     : Sample(1),
      bestOfferPriceLong          : Sample(8),
      bestOfferSizeLong           : Sample(4),
      finraBestOfferMarketMakerId : Sample(4) ]

EncodeNationalBestBidAndOfferLongAppendage2(message) ==
    message.bestBidParticipantId
        \o message.bestBidQuoteCondition
        \o message.bestBidPriceLong
        \o message.bestBidSizeLong
        \o message.finraBestBidMarketMakerId
        \o message.bestOfferParticipantId
        \o message.bestOfferQuoteCondition
        \o message.bestOfferPriceLong
        \o message.bestOfferSizeLong
        \o message.finraBestOfferMarketMakerId

DecodeNationalBestBidAndOfferLongAppendage2(bytes) ==
    LET bestBidParticipantId == ReadBytes(bytes, 1) IN IF ~bestBidParticipantId.ok THEN Fail ELSE
    LET bestBidQuoteCondition == ReadBytes(bestBidParticipantId.rest, 1) IN IF ~bestBidQuoteCondition.ok THEN Fail ELSE
    LET bestBidPriceLong == ReadBytes(bestBidQuoteCondition.rest, 8) IN IF ~bestBidPriceLong.ok THEN Fail ELSE
    LET bestBidSizeLong == ReadBytes(bestBidPriceLong.rest, 4) IN IF ~bestBidSizeLong.ok THEN Fail ELSE
    LET finraBestBidMarketMakerId == ReadBytes(bestBidSizeLong.rest, 4) IN IF ~finraBestBidMarketMakerId.ok THEN Fail ELSE
    LET bestOfferParticipantId == ReadBytes(finraBestBidMarketMakerId.rest, 1) IN IF ~bestOfferParticipantId.ok THEN Fail ELSE
    LET bestOfferQuoteCondition == ReadBytes(bestOfferParticipantId.rest, 1) IN IF ~bestOfferQuoteCondition.ok THEN Fail ELSE
    LET bestOfferPriceLong == ReadBytes(bestOfferQuoteCondition.rest, 8) IN IF ~bestOfferPriceLong.ok THEN Fail ELSE
    LET bestOfferSizeLong == ReadBytes(bestOfferPriceLong.rest, 4) IN IF ~bestOfferSizeLong.ok THEN Fail ELSE
    LET finraBestOfferMarketMakerId == ReadBytes(bestOfferSizeLong.rest, 4) IN IF ~finraBestOfferMarketMakerId.ok THEN Fail ELSE
    Ok([ bestBidParticipantId        |-> bestBidParticipantId.value,
         bestBidQuoteCondition       |-> bestBidQuoteCondition.value,
         bestBidPriceLong            |-> bestBidPriceLong.value,
         bestBidSizeLong             |-> bestBidSizeLong.value,
         finraBestBidMarketMakerId   |-> finraBestBidMarketMakerId.value,
         bestOfferParticipantId      |-> bestOfferParticipantId.value,
         bestOfferQuoteCondition     |-> bestOfferQuoteCondition.value,
         bestOfferPriceLong          |-> bestOfferPriceLong.value,
         bestOfferSizeLong           |-> bestOfferSizeLong.value,
         finraBestOfferMarketMakerId |-> finraBestOfferMarketMakerId.value ], finraBestOfferMarketMakerId.rest)

ZeroNationalBestBidAndOfferLongAppendage2 ==
    [ bestBidParticipantId        |-> [i \in 1 .. 1 |-> 0],
      bestBidQuoteCondition       |-> [i \in 1 .. 1 |-> 0],
      bestBidPriceLong            |-> [i \in 1 .. 8 |-> 0],
      bestBidSizeLong             |-> [i \in 1 .. 4 |-> 0],
      finraBestBidMarketMakerId   |-> [i \in 1 .. 4 |-> 0],
      bestOfferParticipantId      |-> [i \in 1 .. 1 |-> 0],
      bestOfferQuoteCondition     |-> [i \in 1 .. 1 |-> 0],
      bestOfferPriceLong          |-> [i \in 1 .. 8 |-> 0],
      bestOfferSizeLong           |-> [i \in 1 .. 4 |-> 0],
      finraBestOfferMarketMakerId |-> [i \in 1 .. 4 |-> 0] ]

(* National Best Bid And Offer Long Appendage at zero, then each field in turn at the values it is checked at *)
CheckedNationalBestBidAndOfferLongAppendage2 ==
    { ZeroNationalBestBidAndOfferLongAppendage2 }
        \cup { [ZeroNationalBestBidAndOfferLongAppendage2 EXCEPT !.bestBidParticipantId = one] : one \in Sample(1) }
        \cup { [ZeroNationalBestBidAndOfferLongAppendage2 EXCEPT !.bestBidQuoteCondition = one] : one \in Sample(1) }
        \cup { [ZeroNationalBestBidAndOfferLongAppendage2 EXCEPT !.bestBidPriceLong = one] : one \in Sample(8) }
        \cup { [ZeroNationalBestBidAndOfferLongAppendage2 EXCEPT !.bestBidSizeLong = one] : one \in Sample(4) }
        \cup { [ZeroNationalBestBidAndOfferLongAppendage2 EXCEPT !.finraBestBidMarketMakerId = one] : one \in Sample(4) }
        \cup { [ZeroNationalBestBidAndOfferLongAppendage2 EXCEPT !.bestOfferParticipantId = one] : one \in Sample(1) }
        \cup { [ZeroNationalBestBidAndOfferLongAppendage2 EXCEPT !.bestOfferQuoteCondition = one] : one \in Sample(1) }
        \cup { [ZeroNationalBestBidAndOfferLongAppendage2 EXCEPT !.bestOfferPriceLong = one] : one \in Sample(8) }
        \cup { [ZeroNationalBestBidAndOfferLongAppendage2 EXCEPT !.bestOfferSizeLong = one] : one \in Sample(4) }
        \cup { [ZeroNationalBestBidAndOfferLongAppendage2 EXCEPT !.finraBestOfferMarketMakerId = one] : one \in Sample(4) }

(***************************************************************************)
(* National Best Bid Short Appendage: 5 bytes                              *)
(***************************************************************************)

NationalBestBidShortAppendage2 ==
    [ bestBidParticipantId : Sample(1),
      bestBidPriceShort    : Sample(2),
      bestBidSizeShort     : Sample(2) ]

EncodeNationalBestBidShortAppendage2(message) ==
    message.bestBidParticipantId
        \o message.bestBidPriceShort
        \o message.bestBidSizeShort

DecodeNationalBestBidShortAppendage2(bytes) ==
    LET bestBidParticipantId == ReadBytes(bytes, 1) IN IF ~bestBidParticipantId.ok THEN Fail ELSE
    LET bestBidPriceShort == ReadBytes(bestBidParticipantId.rest, 2) IN IF ~bestBidPriceShort.ok THEN Fail ELSE
    LET bestBidSizeShort == ReadBytes(bestBidPriceShort.rest, 2) IN IF ~bestBidSizeShort.ok THEN Fail ELSE
    Ok([ bestBidParticipantId |-> bestBidParticipantId.value,
         bestBidPriceShort    |-> bestBidPriceShort.value,
         bestBidSizeShort     |-> bestBidSizeShort.value ], bestBidSizeShort.rest)

ZeroNationalBestBidShortAppendage2 ==
    [ bestBidParticipantId |-> [i \in 1 .. 1 |-> 0],
      bestBidPriceShort    |-> [i \in 1 .. 2 |-> 0],
      bestBidSizeShort     |-> [i \in 1 .. 2 |-> 0] ]

(* National Best Bid Short Appendage at zero, then each field in turn at the values it is checked at *)
CheckedNationalBestBidShortAppendage2 ==
    { ZeroNationalBestBidShortAppendage2 }
        \cup { [ZeroNationalBestBidShortAppendage2 EXCEPT !.bestBidParticipantId = one] : one \in Sample(1) }
        \cup { [ZeroNationalBestBidShortAppendage2 EXCEPT !.bestBidPriceShort = one] : one \in Sample(2) }
        \cup { [ZeroNationalBestBidShortAppendage2 EXCEPT !.bestBidSizeShort = one] : one \in Sample(2) }

(***************************************************************************)
(* National Best Offer Short Appendage: 5 bytes                            *)
(***************************************************************************)

NationalBestOfferShortAppendage2 ==
    [ bestOfferParticipantId : Sample(1),
      bestOfferPriceShort    : Sample(2),
      bestOfferSizeShort     : Sample(2) ]

EncodeNationalBestOfferShortAppendage2(message) ==
    message.bestOfferParticipantId
        \o message.bestOfferPriceShort
        \o message.bestOfferSizeShort

DecodeNationalBestOfferShortAppendage2(bytes) ==
    LET bestOfferParticipantId == ReadBytes(bytes, 1) IN IF ~bestOfferParticipantId.ok THEN Fail ELSE
    LET bestOfferPriceShort == ReadBytes(bestOfferParticipantId.rest, 2) IN IF ~bestOfferPriceShort.ok THEN Fail ELSE
    LET bestOfferSizeShort == ReadBytes(bestOfferPriceShort.rest, 2) IN IF ~bestOfferSizeShort.ok THEN Fail ELSE
    Ok([ bestOfferParticipantId |-> bestOfferParticipantId.value,
         bestOfferPriceShort    |-> bestOfferPriceShort.value,
         bestOfferSizeShort     |-> bestOfferSizeShort.value ], bestOfferSizeShort.rest)

ZeroNationalBestOfferShortAppendage2 ==
    [ bestOfferParticipantId |-> [i \in 1 .. 1 |-> 0],
      bestOfferPriceShort    |-> [i \in 1 .. 2 |-> 0],
      bestOfferSizeShort     |-> [i \in 1 .. 2 |-> 0] ]

(* National Best Offer Short Appendage at zero, then each field in turn at the values it is checked at *)
CheckedNationalBestOfferShortAppendage2 ==
    { ZeroNationalBestOfferShortAppendage2 }
        \cup { [ZeroNationalBestOfferShortAppendage2 EXCEPT !.bestOfferParticipantId = one] : one \in Sample(1) }
        \cup { [ZeroNationalBestOfferShortAppendage2 EXCEPT !.bestOfferPriceShort = one] : one \in Sample(2) }
        \cup { [ZeroNationalBestOfferShortAppendage2 EXCEPT !.bestOfferSizeShort = one] : one \in Sample(2) }

(***************************************************************************)
(* National Best Bid And Offer Short Appendage: 10 bytes                   *)
(***************************************************************************)

NationalBestBidAndOfferShortAppendage2 ==
    [ bestBidParticipantId   : Sample(1),
      bestBidPriceShort      : Sample(2),
      bestBidSizeShort       : Sample(2),
      bestOfferParticipantId : Sample(1),
      bestOfferPriceShort    : Sample(2),
      bestOfferSizeShort     : Sample(2) ]

EncodeNationalBestBidAndOfferShortAppendage2(message) ==
    message.bestBidParticipantId
        \o message.bestBidPriceShort
        \o message.bestBidSizeShort
        \o message.bestOfferParticipantId
        \o message.bestOfferPriceShort
        \o message.bestOfferSizeShort

DecodeNationalBestBidAndOfferShortAppendage2(bytes) ==
    LET bestBidParticipantId == ReadBytes(bytes, 1) IN IF ~bestBidParticipantId.ok THEN Fail ELSE
    LET bestBidPriceShort == ReadBytes(bestBidParticipantId.rest, 2) IN IF ~bestBidPriceShort.ok THEN Fail ELSE
    LET bestBidSizeShort == ReadBytes(bestBidPriceShort.rest, 2) IN IF ~bestBidSizeShort.ok THEN Fail ELSE
    LET bestOfferParticipantId == ReadBytes(bestBidSizeShort.rest, 1) IN IF ~bestOfferParticipantId.ok THEN Fail ELSE
    LET bestOfferPriceShort == ReadBytes(bestOfferParticipantId.rest, 2) IN IF ~bestOfferPriceShort.ok THEN Fail ELSE
    LET bestOfferSizeShort == ReadBytes(bestOfferPriceShort.rest, 2) IN IF ~bestOfferSizeShort.ok THEN Fail ELSE
    Ok([ bestBidParticipantId   |-> bestBidParticipantId.value,
         bestBidPriceShort      |-> bestBidPriceShort.value,
         bestBidSizeShort       |-> bestBidSizeShort.value,
         bestOfferParticipantId |-> bestOfferParticipantId.value,
         bestOfferPriceShort    |-> bestOfferPriceShort.value,
         bestOfferSizeShort     |-> bestOfferSizeShort.value ], bestOfferSizeShort.rest)

ZeroNationalBestBidAndOfferShortAppendage2 ==
    [ bestBidParticipantId   |-> [i \in 1 .. 1 |-> 0],
      bestBidPriceShort      |-> [i \in 1 .. 2 |-> 0],
      bestBidSizeShort       |-> [i \in 1 .. 2 |-> 0],
      bestOfferParticipantId |-> [i \in 1 .. 1 |-> 0],
      bestOfferPriceShort    |-> [i \in 1 .. 2 |-> 0],
      bestOfferSizeShort     |-> [i \in 1 .. 2 |-> 0] ]

(* National Best Bid And Offer Short Appendage at zero, then each field in turn at the values it is checked at *)
CheckedNationalBestBidAndOfferShortAppendage2 ==
    { ZeroNationalBestBidAndOfferShortAppendage2 }
        \cup { [ZeroNationalBestBidAndOfferShortAppendage2 EXCEPT !.bestBidParticipantId = one] : one \in Sample(1) }
        \cup { [ZeroNationalBestBidAndOfferShortAppendage2 EXCEPT !.bestBidPriceShort = one] : one \in Sample(2) }
        \cup { [ZeroNationalBestBidAndOfferShortAppendage2 EXCEPT !.bestBidSizeShort = one] : one \in Sample(2) }
        \cup { [ZeroNationalBestBidAndOfferShortAppendage2 EXCEPT !.bestOfferParticipantId = one] : one \in Sample(1) }
        \cup { [ZeroNationalBestBidAndOfferShortAppendage2 EXCEPT !.bestOfferPriceShort = one] : one \in Sample(2) }
        \cup { [ZeroNationalBestBidAndOfferShortAppendage2 EXCEPT !.bestOfferSizeShort = one] : one \in Sample(2) }

(***************************************************************************)
(* What National Bbo Indicator decides is present                          *)
(***************************************************************************)

NationalBestBidLongAppendageCode2 == 81  \* "Q"
NationalBestOfferLongAppendageCode2 == 68  \* "D"
NationalBestBidAndOfferLongAppendageCode2 == 85  \* "U"
NationalBestBidShortAppendageCode2 == 80  \* "P"
NationalBestOfferShortAppendageCode2 == 67  \* "C"
NationalBestBidAndOfferShortAppendageCode2 == 84  \* "T"
NationalBboIndicatorNoneCode2 == 0  \* 

NationalBboIndicatorChoice2 ==
    [ tag : {NationalBestBidLongAppendageCode2}, body : NationalBestBidLongAppendage2 ]
        \cup [ tag : {NationalBestOfferLongAppendageCode2}, body : NationalBestOfferLongAppendage2 ]
        \cup [ tag : {NationalBestBidAndOfferLongAppendageCode2}, body : NationalBestBidAndOfferLongAppendage2 ]
        \cup [ tag : {NationalBestBidShortAppendageCode2}, body : NationalBestBidShortAppendage2 ]
        \cup [ tag : {NationalBestOfferShortAppendageCode2}, body : NationalBestOfferShortAppendage2 ]
        \cup [ tag : {NationalBestBidAndOfferShortAppendageCode2}, body : NationalBestBidAndOfferShortAppendage2 ]
        \cup [ tag : {NationalBboIndicatorNoneCode2}, body : {[empty |-> 0]} ]

EncodeNationalBboIndicatorChoice2(message) ==
    CASE message.tag = NationalBestBidLongAppendageCode2 -> EncodeNationalBestBidLongAppendage2(message.body)
      [] message.tag = NationalBestOfferLongAppendageCode2 -> EncodeNationalBestOfferLongAppendage2(message.body)
      [] message.tag = NationalBestBidAndOfferLongAppendageCode2 -> EncodeNationalBestBidAndOfferLongAppendage2(message.body)
      [] message.tag = NationalBestBidShortAppendageCode2 -> EncodeNationalBestBidShortAppendage2(message.body)
      [] message.tag = NationalBestOfferShortAppendageCode2 -> EncodeNationalBestOfferShortAppendage2(message.body)
      [] message.tag = NationalBestBidAndOfferShortAppendageCode2 -> EncodeNationalBestBidAndOfferShortAppendage2(message.body)
      [] OTHER -> << >>

DecodeNationalBboIndicatorChoice2(tag, bytes) ==
    LET read ==
            CASE tag = NationalBestBidLongAppendageCode2 -> DecodeNationalBestBidLongAppendage2(bytes)
              [] tag = NationalBestOfferLongAppendageCode2 -> DecodeNationalBestOfferLongAppendage2(bytes)
              [] tag = NationalBestBidAndOfferLongAppendageCode2 -> DecodeNationalBestBidAndOfferLongAppendage2(bytes)
              [] tag = NationalBestBidShortAppendageCode2 -> DecodeNationalBestBidShortAppendage2(bytes)
              [] tag = NationalBestOfferShortAppendageCode2 -> DecodeNationalBestOfferShortAppendage2(bytes)
              [] tag = NationalBestBidAndOfferShortAppendageCode2 -> DecodeNationalBestBidAndOfferShortAppendage2(bytes)
              [] OTHER -> Ok([empty |-> 0], bytes)
    IN  IF ~read.ok THEN Fail ELSE Ok([tag |-> tag, body |-> read.value], read.rest)

ZeroNationalBboIndicatorChoice2 == [tag |-> NationalBestBidLongAppendageCode2, body |-> ZeroNationalBestBidLongAppendage2]

(* Each National Bbo Indicator in turn, at the values the message it names is checked at *)
CheckedNationalBboIndicatorChoice2 ==
    { [tag |-> NationalBestBidLongAppendageCode2, body |-> one] : one \in CheckedNationalBestBidLongAppendage2 }
        \cup { [tag |-> NationalBestOfferLongAppendageCode2, body |-> one] : one \in CheckedNationalBestOfferLongAppendage2 }
        \cup { [tag |-> NationalBestBidAndOfferLongAppendageCode2, body |-> one] : one \in CheckedNationalBestBidAndOfferLongAppendage2 }
        \cup { [tag |-> NationalBestBidShortAppendageCode2, body |-> one] : one \in CheckedNationalBestBidShortAppendage2 }
        \cup { [tag |-> NationalBestOfferShortAppendageCode2, body |-> one] : one \in CheckedNationalBestOfferShortAppendage2 }
        \cup { [tag |-> NationalBestBidAndOfferShortAppendageCode2, body |-> one] : one \in CheckedNationalBestBidAndOfferShortAppendage2 }
        \cup { [tag |-> NationalBboIndicatorNoneCode2, body |-> [empty |-> 0]] }

(***************************************************************************)
(* Long Quote Message                                                      *)
(***************************************************************************)

LongQuoteMessage ==
    [ participantId                     : Sample(1),
      timestamp1                        : Timestamp113,
      messageId                         : Sample(1),
      transactionId                     : Sample(4),
      participantReferenceNumber        : Sample(8),
      securitySymbol                    : Sample(11),
      instrumentType                    : Sample(1),
      quoteCondition                    : Sample(1),
      securityStatusIndicator           : Sample(1),
      bidPriceLowerLimitPriceBand       : Sample(8),
      bidSizeLong                       : Sample(4),
      offerPriceUpperLimitPriceBand     : Sample(8),
      offerSizeLong                     : Sample(4),
      retailInterestIndicator           : Sample(1),
      settlementCondition               : Sample(1),
      marketCondition                   : Sample(1),
      finraMarketMakerId                : Sample(4),
      finraBboIndicator                 : Sample(1),
      timestamp2                        : Timestamp2,
      shortSaleRestrictionIndicator     : Sample(1),
      primaryListingMarketParticipantId : Sample(1),
      financialStatusIndicator          : Sample(1),
      sipGeneratedMessageIdentifier     : Sample(1),
      limitUpLimitDownLuldIndicator     : Sample(1),
      nationalBboLuldIndicator          : Sample(1),
      nationalBboIndicatorChoice        : NationalBboIndicatorChoice2 ]

EncodeLongQuoteMessage(message) ==
    message.participantId
        \o EncodeTimestamp113(message.timestamp1)
        \o message.messageId
        \o message.transactionId
        \o message.participantReferenceNumber
        \o message.securitySymbol
        \o message.instrumentType
        \o message.quoteCondition
        \o message.securityStatusIndicator
        \o message.bidPriceLowerLimitPriceBand
        \o message.bidSizeLong
        \o message.offerPriceUpperLimitPriceBand
        \o message.offerSizeLong
        \o message.retailInterestIndicator
        \o message.settlementCondition
        \o message.marketCondition
        \o message.finraMarketMakerId
        \o message.finraBboIndicator
        \o EncodeTimestamp2(message.timestamp2)
        \o message.shortSaleRestrictionIndicator
        \o message.primaryListingMarketParticipantId
        \o message.financialStatusIndicator
        \o message.sipGeneratedMessageIdentifier
        \o message.limitUpLimitDownLuldIndicator
        \o message.nationalBboLuldIndicator
        \o EncodeUIntBE(message.nationalBboIndicatorChoice.tag, 1)
        \o EncodeNationalBboIndicatorChoice2(message.nationalBboIndicatorChoice)

DecodeLongQuoteMessage(bytes) ==
    LET participantId == ReadBytes(bytes, 1) IN IF ~participantId.ok THEN Fail ELSE
    LET timestamp1 == DecodeTimestamp113(participantId.rest) IN IF ~timestamp1.ok THEN Fail ELSE
    LET messageId == ReadBytes(timestamp1.rest, 1) IN IF ~messageId.ok THEN Fail ELSE
    LET transactionId == ReadBytes(messageId.rest, 4) IN IF ~transactionId.ok THEN Fail ELSE
    LET participantReferenceNumber == ReadBytes(transactionId.rest, 8) IN IF ~participantReferenceNumber.ok THEN Fail ELSE
    LET securitySymbol == ReadBytes(participantReferenceNumber.rest, 11) IN IF ~securitySymbol.ok THEN Fail ELSE
    LET instrumentType == ReadBytes(securitySymbol.rest, 1) IN IF ~instrumentType.ok THEN Fail ELSE
    LET quoteCondition == ReadBytes(instrumentType.rest, 1) IN IF ~quoteCondition.ok THEN Fail ELSE
    LET securityStatusIndicator == ReadBytes(quoteCondition.rest, 1) IN IF ~securityStatusIndicator.ok THEN Fail ELSE
    LET bidPriceLowerLimitPriceBand == ReadBytes(securityStatusIndicator.rest, 8) IN IF ~bidPriceLowerLimitPriceBand.ok THEN Fail ELSE
    LET bidSizeLong == ReadBytes(bidPriceLowerLimitPriceBand.rest, 4) IN IF ~bidSizeLong.ok THEN Fail ELSE
    LET offerPriceUpperLimitPriceBand == ReadBytes(bidSizeLong.rest, 8) IN IF ~offerPriceUpperLimitPriceBand.ok THEN Fail ELSE
    LET offerSizeLong == ReadBytes(offerPriceUpperLimitPriceBand.rest, 4) IN IF ~offerSizeLong.ok THEN Fail ELSE
    LET retailInterestIndicator == ReadBytes(offerSizeLong.rest, 1) IN IF ~retailInterestIndicator.ok THEN Fail ELSE
    LET settlementCondition == ReadBytes(retailInterestIndicator.rest, 1) IN IF ~settlementCondition.ok THEN Fail ELSE
    LET marketCondition == ReadBytes(settlementCondition.rest, 1) IN IF ~marketCondition.ok THEN Fail ELSE
    LET finraMarketMakerId == ReadBytes(marketCondition.rest, 4) IN IF ~finraMarketMakerId.ok THEN Fail ELSE
    LET finraBboIndicator == ReadBytes(finraMarketMakerId.rest, 1) IN IF ~finraBboIndicator.ok THEN Fail ELSE
    LET timestamp2 == DecodeTimestamp2(finraBboIndicator.rest) IN IF ~timestamp2.ok THEN Fail ELSE
    LET shortSaleRestrictionIndicator == ReadBytes(timestamp2.rest, 1) IN IF ~shortSaleRestrictionIndicator.ok THEN Fail ELSE
    LET primaryListingMarketParticipantId == ReadBytes(shortSaleRestrictionIndicator.rest, 1) IN IF ~primaryListingMarketParticipantId.ok THEN Fail ELSE
    LET financialStatusIndicator == ReadBytes(primaryListingMarketParticipantId.rest, 1) IN IF ~financialStatusIndicator.ok THEN Fail ELSE
    LET sipGeneratedMessageIdentifier == ReadBytes(financialStatusIndicator.rest, 1) IN IF ~sipGeneratedMessageIdentifier.ok THEN Fail ELSE
    LET limitUpLimitDownLuldIndicator == ReadBytes(sipGeneratedMessageIdentifier.rest, 1) IN IF ~limitUpLimitDownLuldIndicator.ok THEN Fail ELSE
    LET nationalBboLuldIndicator == ReadBytes(limitUpLimitDownLuldIndicator.rest, 1) IN IF ~nationalBboLuldIndicator.ok THEN Fail ELSE
    LET nationalBboIndicator == ReadUIntBE(nationalBboLuldIndicator.rest, 1) IN IF ~nationalBboIndicator.ok THEN Fail ELSE
    LET nationalBboIndicatorChoice == DecodeNationalBboIndicatorChoice2(nationalBboIndicator.value, nationalBboIndicator.rest) IN IF ~nationalBboIndicatorChoice.ok THEN Fail ELSE
    Ok([ participantId                     |-> participantId.value,
         timestamp1                        |-> timestamp1.value,
         messageId                         |-> messageId.value,
         transactionId                     |-> transactionId.value,
         participantReferenceNumber        |-> participantReferenceNumber.value,
         securitySymbol                    |-> securitySymbol.value,
         instrumentType                    |-> instrumentType.value,
         quoteCondition                    |-> quoteCondition.value,
         securityStatusIndicator           |-> securityStatusIndicator.value,
         bidPriceLowerLimitPriceBand       |-> bidPriceLowerLimitPriceBand.value,
         bidSizeLong                       |-> bidSizeLong.value,
         offerPriceUpperLimitPriceBand     |-> offerPriceUpperLimitPriceBand.value,
         offerSizeLong                     |-> offerSizeLong.value,
         retailInterestIndicator           |-> retailInterestIndicator.value,
         settlementCondition               |-> settlementCondition.value,
         marketCondition                   |-> marketCondition.value,
         finraMarketMakerId                |-> finraMarketMakerId.value,
         finraBboIndicator                 |-> finraBboIndicator.value,
         timestamp2                        |-> timestamp2.value,
         shortSaleRestrictionIndicator     |-> shortSaleRestrictionIndicator.value,
         primaryListingMarketParticipantId |-> primaryListingMarketParticipantId.value,
         financialStatusIndicator          |-> financialStatusIndicator.value,
         sipGeneratedMessageIdentifier     |-> sipGeneratedMessageIdentifier.value,
         limitUpLimitDownLuldIndicator     |-> limitUpLimitDownLuldIndicator.value,
         nationalBboLuldIndicator          |-> nationalBboLuldIndicator.value,
         nationalBboIndicatorChoice        |-> nationalBboIndicatorChoice.value ], nationalBboIndicatorChoice.rest)

ZeroLongQuoteMessage ==
    [ participantId                     |-> [i \in 1 .. 1 |-> 0],
      timestamp1                        |-> ZeroTimestamp113,
      messageId                         |-> [i \in 1 .. 1 |-> 0],
      transactionId                     |-> [i \in 1 .. 4 |-> 0],
      participantReferenceNumber        |-> [i \in 1 .. 8 |-> 0],
      securitySymbol                    |-> [i \in 1 .. 11 |-> 0],
      instrumentType                    |-> [i \in 1 .. 1 |-> 0],
      quoteCondition                    |-> [i \in 1 .. 1 |-> 0],
      securityStatusIndicator           |-> [i \in 1 .. 1 |-> 0],
      bidPriceLowerLimitPriceBand       |-> [i \in 1 .. 8 |-> 0],
      bidSizeLong                       |-> [i \in 1 .. 4 |-> 0],
      offerPriceUpperLimitPriceBand     |-> [i \in 1 .. 8 |-> 0],
      offerSizeLong                     |-> [i \in 1 .. 4 |-> 0],
      retailInterestIndicator           |-> [i \in 1 .. 1 |-> 0],
      settlementCondition               |-> [i \in 1 .. 1 |-> 0],
      marketCondition                   |-> [i \in 1 .. 1 |-> 0],
      finraMarketMakerId                |-> [i \in 1 .. 4 |-> 0],
      finraBboIndicator                 |-> [i \in 1 .. 1 |-> 0],
      timestamp2                        |-> ZeroTimestamp2,
      shortSaleRestrictionIndicator     |-> [i \in 1 .. 1 |-> 0],
      primaryListingMarketParticipantId |-> [i \in 1 .. 1 |-> 0],
      financialStatusIndicator          |-> [i \in 1 .. 1 |-> 0],
      sipGeneratedMessageIdentifier     |-> [i \in 1 .. 1 |-> 0],
      limitUpLimitDownLuldIndicator     |-> [i \in 1 .. 1 |-> 0],
      nationalBboLuldIndicator          |-> [i \in 1 .. 1 |-> 0],
      nationalBboIndicatorChoice        |-> ZeroNationalBboIndicatorChoice2 ]

(* Long Quote Message at zero, then each field in turn at the values it is checked at *)
CheckedLongQuoteMessage ==
    { ZeroLongQuoteMessage }
        \cup { [ZeroLongQuoteMessage EXCEPT !.participantId = one] : one \in Sample(1) }
        \cup { [ZeroLongQuoteMessage EXCEPT !.timestamp1 = one] : one \in CheckedTimestamp113 }
        \cup { [ZeroLongQuoteMessage EXCEPT !.messageId = one] : one \in Sample(1) }
        \cup { [ZeroLongQuoteMessage EXCEPT !.transactionId = one] : one \in Sample(4) }
        \cup { [ZeroLongQuoteMessage EXCEPT !.participantReferenceNumber = one] : one \in Sample(8) }
        \cup { [ZeroLongQuoteMessage EXCEPT !.securitySymbol = one] : one \in Sample(11) }
        \cup { [ZeroLongQuoteMessage EXCEPT !.instrumentType = one] : one \in Sample(1) }
        \cup { [ZeroLongQuoteMessage EXCEPT !.quoteCondition = one] : one \in Sample(1) }
        \cup { [ZeroLongQuoteMessage EXCEPT !.securityStatusIndicator = one] : one \in Sample(1) }
        \cup { [ZeroLongQuoteMessage EXCEPT !.bidPriceLowerLimitPriceBand = one] : one \in Sample(8) }
        \cup { [ZeroLongQuoteMessage EXCEPT !.bidSizeLong = one] : one \in Sample(4) }
        \cup { [ZeroLongQuoteMessage EXCEPT !.offerPriceUpperLimitPriceBand = one] : one \in Sample(8) }
        \cup { [ZeroLongQuoteMessage EXCEPT !.offerSizeLong = one] : one \in Sample(4) }
        \cup { [ZeroLongQuoteMessage EXCEPT !.retailInterestIndicator = one] : one \in Sample(1) }
        \cup { [ZeroLongQuoteMessage EXCEPT !.settlementCondition = one] : one \in Sample(1) }
        \cup { [ZeroLongQuoteMessage EXCEPT !.marketCondition = one] : one \in Sample(1) }
        \cup { [ZeroLongQuoteMessage EXCEPT !.finraMarketMakerId = one] : one \in Sample(4) }
        \cup { [ZeroLongQuoteMessage EXCEPT !.finraBboIndicator = one] : one \in Sample(1) }
        \cup { [ZeroLongQuoteMessage EXCEPT !.timestamp2 = one] : one \in CheckedTimestamp2 }
        \cup { [ZeroLongQuoteMessage EXCEPT !.shortSaleRestrictionIndicator = one] : one \in Sample(1) }
        \cup { [ZeroLongQuoteMessage EXCEPT !.primaryListingMarketParticipantId = one] : one \in Sample(1) }
        \cup { [ZeroLongQuoteMessage EXCEPT !.financialStatusIndicator = one] : one \in Sample(1) }
        \cup { [ZeroLongQuoteMessage EXCEPT !.sipGeneratedMessageIdentifier = one] : one \in Sample(1) }
        \cup { [ZeroLongQuoteMessage EXCEPT !.limitUpLimitDownLuldIndicator = one] : one \in Sample(1) }
        \cup { [ZeroLongQuoteMessage EXCEPT !.nationalBboLuldIndicator = one] : one \in Sample(1) }
        \cup { [ZeroLongQuoteMessage EXCEPT !.nationalBboIndicatorChoice = one] : one \in CheckedNationalBboIndicatorChoice2 }

(***************************************************************************)
(* Timestamp 1: 8 bytes                                                    *)
(***************************************************************************)

Timestamp114 ==
    [ seconds     : Sample(4),
      nanoseconds : Sample(4) ]

EncodeTimestamp114(message) ==
    message.seconds
        \o message.nanoseconds

DecodeTimestamp114(bytes) ==
    LET seconds == ReadBytes(bytes, 4) IN IF ~seconds.ok THEN Fail ELSE
    LET nanoseconds == ReadBytes(seconds.rest, 4) IN IF ~nanoseconds.ok THEN Fail ELSE
    Ok([ seconds     |-> seconds.value,
         nanoseconds |-> nanoseconds.value ], nanoseconds.rest)

ZeroTimestamp114 ==
    [ seconds     |-> [i \in 1 .. 4 |-> 0],
      nanoseconds |-> [i \in 1 .. 4 |-> 0] ]

(* Timestamp 1 at zero, then each field in turn at the values it is checked at *)
CheckedTimestamp114 ==
    { ZeroTimestamp114 }
        \cup { [ZeroTimestamp114 EXCEPT !.seconds = one] : one \in Sample(4) }
        \cup { [ZeroTimestamp114 EXCEPT !.nanoseconds = one] : one \in Sample(4) }

(***************************************************************************)
(* Timestamp 2: 8 bytes                                                    *)
(***************************************************************************)

Timestamp22 ==
    [ seconds     : Sample(4),
      nanoseconds : Sample(4) ]

EncodeTimestamp22(message) ==
    message.seconds
        \o message.nanoseconds

DecodeTimestamp22(bytes) ==
    LET seconds == ReadBytes(bytes, 4) IN IF ~seconds.ok THEN Fail ELSE
    LET nanoseconds == ReadBytes(seconds.rest, 4) IN IF ~nanoseconds.ok THEN Fail ELSE
    Ok([ seconds     |-> seconds.value,
         nanoseconds |-> nanoseconds.value ], nanoseconds.rest)

ZeroTimestamp22 ==
    [ seconds     |-> [i \in 1 .. 4 |-> 0],
      nanoseconds |-> [i \in 1 .. 4 |-> 0] ]

(* Timestamp 2 at zero, then each field in turn at the values it is checked at *)
CheckedTimestamp22 ==
    { ZeroTimestamp22 }
        \cup { [ZeroTimestamp22 EXCEPT !.seconds = one] : one \in Sample(4) }
        \cup { [ZeroTimestamp22 EXCEPT !.nanoseconds = one] : one \in Sample(4) }

(***************************************************************************)
(* National Best Bid Long Appendage: 18 bytes                              *)
(***************************************************************************)

NationalBestBidLongAppendage3 ==
    [ bestBidParticipantId      : Sample(1),
      bestBidQuoteCondition     : Sample(1),
      bestBidPriceLong          : Sample(8),
      bestBidSizeLong           : Sample(4),
      finraBestBidMarketMakerId : Sample(4) ]

EncodeNationalBestBidLongAppendage3(message) ==
    message.bestBidParticipantId
        \o message.bestBidQuoteCondition
        \o message.bestBidPriceLong
        \o message.bestBidSizeLong
        \o message.finraBestBidMarketMakerId

DecodeNationalBestBidLongAppendage3(bytes) ==
    LET bestBidParticipantId == ReadBytes(bytes, 1) IN IF ~bestBidParticipantId.ok THEN Fail ELSE
    LET bestBidQuoteCondition == ReadBytes(bestBidParticipantId.rest, 1) IN IF ~bestBidQuoteCondition.ok THEN Fail ELSE
    LET bestBidPriceLong == ReadBytes(bestBidQuoteCondition.rest, 8) IN IF ~bestBidPriceLong.ok THEN Fail ELSE
    LET bestBidSizeLong == ReadBytes(bestBidPriceLong.rest, 4) IN IF ~bestBidSizeLong.ok THEN Fail ELSE
    LET finraBestBidMarketMakerId == ReadBytes(bestBidSizeLong.rest, 4) IN IF ~finraBestBidMarketMakerId.ok THEN Fail ELSE
    Ok([ bestBidParticipantId      |-> bestBidParticipantId.value,
         bestBidQuoteCondition     |-> bestBidQuoteCondition.value,
         bestBidPriceLong          |-> bestBidPriceLong.value,
         bestBidSizeLong           |-> bestBidSizeLong.value,
         finraBestBidMarketMakerId |-> finraBestBidMarketMakerId.value ], finraBestBidMarketMakerId.rest)

ZeroNationalBestBidLongAppendage3 ==
    [ bestBidParticipantId      |-> [i \in 1 .. 1 |-> 0],
      bestBidQuoteCondition     |-> [i \in 1 .. 1 |-> 0],
      bestBidPriceLong          |-> [i \in 1 .. 8 |-> 0],
      bestBidSizeLong           |-> [i \in 1 .. 4 |-> 0],
      finraBestBidMarketMakerId |-> [i \in 1 .. 4 |-> 0] ]

(* National Best Bid Long Appendage at zero, then each field in turn at the values it is checked at *)
CheckedNationalBestBidLongAppendage3 ==
    { ZeroNationalBestBidLongAppendage3 }
        \cup { [ZeroNationalBestBidLongAppendage3 EXCEPT !.bestBidParticipantId = one] : one \in Sample(1) }
        \cup { [ZeroNationalBestBidLongAppendage3 EXCEPT !.bestBidQuoteCondition = one] : one \in Sample(1) }
        \cup { [ZeroNationalBestBidLongAppendage3 EXCEPT !.bestBidPriceLong = one] : one \in Sample(8) }
        \cup { [ZeroNationalBestBidLongAppendage3 EXCEPT !.bestBidSizeLong = one] : one \in Sample(4) }
        \cup { [ZeroNationalBestBidLongAppendage3 EXCEPT !.finraBestBidMarketMakerId = one] : one \in Sample(4) }

(***************************************************************************)
(* National Best Offer Long Appendage: 18 bytes                            *)
(***************************************************************************)

NationalBestOfferLongAppendage3 ==
    [ bestOfferParticipantId      : Sample(1),
      bestOfferQuoteCondition     : Sample(1),
      bestOfferPriceLong          : Sample(8),
      bestOfferSizeLong           : Sample(4),
      finraBestOfferMarketMakerId : Sample(4) ]

EncodeNationalBestOfferLongAppendage3(message) ==
    message.bestOfferParticipantId
        \o message.bestOfferQuoteCondition
        \o message.bestOfferPriceLong
        \o message.bestOfferSizeLong
        \o message.finraBestOfferMarketMakerId

DecodeNationalBestOfferLongAppendage3(bytes) ==
    LET bestOfferParticipantId == ReadBytes(bytes, 1) IN IF ~bestOfferParticipantId.ok THEN Fail ELSE
    LET bestOfferQuoteCondition == ReadBytes(bestOfferParticipantId.rest, 1) IN IF ~bestOfferQuoteCondition.ok THEN Fail ELSE
    LET bestOfferPriceLong == ReadBytes(bestOfferQuoteCondition.rest, 8) IN IF ~bestOfferPriceLong.ok THEN Fail ELSE
    LET bestOfferSizeLong == ReadBytes(bestOfferPriceLong.rest, 4) IN IF ~bestOfferSizeLong.ok THEN Fail ELSE
    LET finraBestOfferMarketMakerId == ReadBytes(bestOfferSizeLong.rest, 4) IN IF ~finraBestOfferMarketMakerId.ok THEN Fail ELSE
    Ok([ bestOfferParticipantId      |-> bestOfferParticipantId.value,
         bestOfferQuoteCondition     |-> bestOfferQuoteCondition.value,
         bestOfferPriceLong          |-> bestOfferPriceLong.value,
         bestOfferSizeLong           |-> bestOfferSizeLong.value,
         finraBestOfferMarketMakerId |-> finraBestOfferMarketMakerId.value ], finraBestOfferMarketMakerId.rest)

ZeroNationalBestOfferLongAppendage3 ==
    [ bestOfferParticipantId      |-> [i \in 1 .. 1 |-> 0],
      bestOfferQuoteCondition     |-> [i \in 1 .. 1 |-> 0],
      bestOfferPriceLong          |-> [i \in 1 .. 8 |-> 0],
      bestOfferSizeLong           |-> [i \in 1 .. 4 |-> 0],
      finraBestOfferMarketMakerId |-> [i \in 1 .. 4 |-> 0] ]

(* National Best Offer Long Appendage at zero, then each field in turn at the values it is checked at *)
CheckedNationalBestOfferLongAppendage3 ==
    { ZeroNationalBestOfferLongAppendage3 }
        \cup { [ZeroNationalBestOfferLongAppendage3 EXCEPT !.bestOfferParticipantId = one] : one \in Sample(1) }
        \cup { [ZeroNationalBestOfferLongAppendage3 EXCEPT !.bestOfferQuoteCondition = one] : one \in Sample(1) }
        \cup { [ZeroNationalBestOfferLongAppendage3 EXCEPT !.bestOfferPriceLong = one] : one \in Sample(8) }
        \cup { [ZeroNationalBestOfferLongAppendage3 EXCEPT !.bestOfferSizeLong = one] : one \in Sample(4) }
        \cup { [ZeroNationalBestOfferLongAppendage3 EXCEPT !.finraBestOfferMarketMakerId = one] : one \in Sample(4) }

(***************************************************************************)
(* National Best Bid And Offer Long Appendage: 36 bytes                    *)
(***************************************************************************)

NationalBestBidAndOfferLongAppendage3 ==
    [ bestBidParticipantId        : Sample(1),
      bestBidQuoteCondition       : Sample(1),
      bestBidPriceLong            : Sample(8),
      bestBidSizeLong             : Sample(4),
      finraBestBidMarketMakerId   : Sample(4),
      bestOfferParticipantId      : Sample(1),
      bestOfferQuoteCondition     : Sample(1),
      bestOfferPriceLong          : Sample(8),
      bestOfferSizeLong           : Sample(4),
      finraBestOfferMarketMakerId : Sample(4) ]

EncodeNationalBestBidAndOfferLongAppendage3(message) ==
    message.bestBidParticipantId
        \o message.bestBidQuoteCondition
        \o message.bestBidPriceLong
        \o message.bestBidSizeLong
        \o message.finraBestBidMarketMakerId
        \o message.bestOfferParticipantId
        \o message.bestOfferQuoteCondition
        \o message.bestOfferPriceLong
        \o message.bestOfferSizeLong
        \o message.finraBestOfferMarketMakerId

DecodeNationalBestBidAndOfferLongAppendage3(bytes) ==
    LET bestBidParticipantId == ReadBytes(bytes, 1) IN IF ~bestBidParticipantId.ok THEN Fail ELSE
    LET bestBidQuoteCondition == ReadBytes(bestBidParticipantId.rest, 1) IN IF ~bestBidQuoteCondition.ok THEN Fail ELSE
    LET bestBidPriceLong == ReadBytes(bestBidQuoteCondition.rest, 8) IN IF ~bestBidPriceLong.ok THEN Fail ELSE
    LET bestBidSizeLong == ReadBytes(bestBidPriceLong.rest, 4) IN IF ~bestBidSizeLong.ok THEN Fail ELSE
    LET finraBestBidMarketMakerId == ReadBytes(bestBidSizeLong.rest, 4) IN IF ~finraBestBidMarketMakerId.ok THEN Fail ELSE
    LET bestOfferParticipantId == ReadBytes(finraBestBidMarketMakerId.rest, 1) IN IF ~bestOfferParticipantId.ok THEN Fail ELSE
    LET bestOfferQuoteCondition == ReadBytes(bestOfferParticipantId.rest, 1) IN IF ~bestOfferQuoteCondition.ok THEN Fail ELSE
    LET bestOfferPriceLong == ReadBytes(bestOfferQuoteCondition.rest, 8) IN IF ~bestOfferPriceLong.ok THEN Fail ELSE
    LET bestOfferSizeLong == ReadBytes(bestOfferPriceLong.rest, 4) IN IF ~bestOfferSizeLong.ok THEN Fail ELSE
    LET finraBestOfferMarketMakerId == ReadBytes(bestOfferSizeLong.rest, 4) IN IF ~finraBestOfferMarketMakerId.ok THEN Fail ELSE
    Ok([ bestBidParticipantId        |-> bestBidParticipantId.value,
         bestBidQuoteCondition       |-> bestBidQuoteCondition.value,
         bestBidPriceLong            |-> bestBidPriceLong.value,
         bestBidSizeLong             |-> bestBidSizeLong.value,
         finraBestBidMarketMakerId   |-> finraBestBidMarketMakerId.value,
         bestOfferParticipantId      |-> bestOfferParticipantId.value,
         bestOfferQuoteCondition     |-> bestOfferQuoteCondition.value,
         bestOfferPriceLong          |-> bestOfferPriceLong.value,
         bestOfferSizeLong           |-> bestOfferSizeLong.value,
         finraBestOfferMarketMakerId |-> finraBestOfferMarketMakerId.value ], finraBestOfferMarketMakerId.rest)

ZeroNationalBestBidAndOfferLongAppendage3 ==
    [ bestBidParticipantId        |-> [i \in 1 .. 1 |-> 0],
      bestBidQuoteCondition       |-> [i \in 1 .. 1 |-> 0],
      bestBidPriceLong            |-> [i \in 1 .. 8 |-> 0],
      bestBidSizeLong             |-> [i \in 1 .. 4 |-> 0],
      finraBestBidMarketMakerId   |-> [i \in 1 .. 4 |-> 0],
      bestOfferParticipantId      |-> [i \in 1 .. 1 |-> 0],
      bestOfferQuoteCondition     |-> [i \in 1 .. 1 |-> 0],
      bestOfferPriceLong          |-> [i \in 1 .. 8 |-> 0],
      bestOfferSizeLong           |-> [i \in 1 .. 4 |-> 0],
      finraBestOfferMarketMakerId |-> [i \in 1 .. 4 |-> 0] ]

(* National Best Bid And Offer Long Appendage at zero, then each field in turn at the values it is checked at *)
CheckedNationalBestBidAndOfferLongAppendage3 ==
    { ZeroNationalBestBidAndOfferLongAppendage3 }
        \cup { [ZeroNationalBestBidAndOfferLongAppendage3 EXCEPT !.bestBidParticipantId = one] : one \in Sample(1) }
        \cup { [ZeroNationalBestBidAndOfferLongAppendage3 EXCEPT !.bestBidQuoteCondition = one] : one \in Sample(1) }
        \cup { [ZeroNationalBestBidAndOfferLongAppendage3 EXCEPT !.bestBidPriceLong = one] : one \in Sample(8) }
        \cup { [ZeroNationalBestBidAndOfferLongAppendage3 EXCEPT !.bestBidSizeLong = one] : one \in Sample(4) }
        \cup { [ZeroNationalBestBidAndOfferLongAppendage3 EXCEPT !.finraBestBidMarketMakerId = one] : one \in Sample(4) }
        \cup { [ZeroNationalBestBidAndOfferLongAppendage3 EXCEPT !.bestOfferParticipantId = one] : one \in Sample(1) }
        \cup { [ZeroNationalBestBidAndOfferLongAppendage3 EXCEPT !.bestOfferQuoteCondition = one] : one \in Sample(1) }
        \cup { [ZeroNationalBestBidAndOfferLongAppendage3 EXCEPT !.bestOfferPriceLong = one] : one \in Sample(8) }
        \cup { [ZeroNationalBestBidAndOfferLongAppendage3 EXCEPT !.bestOfferSizeLong = one] : one \in Sample(4) }
        \cup { [ZeroNationalBestBidAndOfferLongAppendage3 EXCEPT !.finraBestOfferMarketMakerId = one] : one \in Sample(4) }

(***************************************************************************)
(* National Best Bid Short Appendage: 5 bytes                              *)
(***************************************************************************)

NationalBestBidShortAppendage3 ==
    [ bestBidParticipantId : Sample(1),
      bestBidPriceShort    : Sample(2),
      bestBidSizeShort     : Sample(2) ]

EncodeNationalBestBidShortAppendage3(message) ==
    message.bestBidParticipantId
        \o message.bestBidPriceShort
        \o message.bestBidSizeShort

DecodeNationalBestBidShortAppendage3(bytes) ==
    LET bestBidParticipantId == ReadBytes(bytes, 1) IN IF ~bestBidParticipantId.ok THEN Fail ELSE
    LET bestBidPriceShort == ReadBytes(bestBidParticipantId.rest, 2) IN IF ~bestBidPriceShort.ok THEN Fail ELSE
    LET bestBidSizeShort == ReadBytes(bestBidPriceShort.rest, 2) IN IF ~bestBidSizeShort.ok THEN Fail ELSE
    Ok([ bestBidParticipantId |-> bestBidParticipantId.value,
         bestBidPriceShort    |-> bestBidPriceShort.value,
         bestBidSizeShort     |-> bestBidSizeShort.value ], bestBidSizeShort.rest)

ZeroNationalBestBidShortAppendage3 ==
    [ bestBidParticipantId |-> [i \in 1 .. 1 |-> 0],
      bestBidPriceShort    |-> [i \in 1 .. 2 |-> 0],
      bestBidSizeShort     |-> [i \in 1 .. 2 |-> 0] ]

(* National Best Bid Short Appendage at zero, then each field in turn at the values it is checked at *)
CheckedNationalBestBidShortAppendage3 ==
    { ZeroNationalBestBidShortAppendage3 }
        \cup { [ZeroNationalBestBidShortAppendage3 EXCEPT !.bestBidParticipantId = one] : one \in Sample(1) }
        \cup { [ZeroNationalBestBidShortAppendage3 EXCEPT !.bestBidPriceShort = one] : one \in Sample(2) }
        \cup { [ZeroNationalBestBidShortAppendage3 EXCEPT !.bestBidSizeShort = one] : one \in Sample(2) }

(***************************************************************************)
(* National Best Offer Short Appendage: 5 bytes                            *)
(***************************************************************************)

NationalBestOfferShortAppendage3 ==
    [ bestOfferParticipantId : Sample(1),
      bestOfferPriceShort    : Sample(2),
      bestOfferSizeShort     : Sample(2) ]

EncodeNationalBestOfferShortAppendage3(message) ==
    message.bestOfferParticipantId
        \o message.bestOfferPriceShort
        \o message.bestOfferSizeShort

DecodeNationalBestOfferShortAppendage3(bytes) ==
    LET bestOfferParticipantId == ReadBytes(bytes, 1) IN IF ~bestOfferParticipantId.ok THEN Fail ELSE
    LET bestOfferPriceShort == ReadBytes(bestOfferParticipantId.rest, 2) IN IF ~bestOfferPriceShort.ok THEN Fail ELSE
    LET bestOfferSizeShort == ReadBytes(bestOfferPriceShort.rest, 2) IN IF ~bestOfferSizeShort.ok THEN Fail ELSE
    Ok([ bestOfferParticipantId |-> bestOfferParticipantId.value,
         bestOfferPriceShort    |-> bestOfferPriceShort.value,
         bestOfferSizeShort     |-> bestOfferSizeShort.value ], bestOfferSizeShort.rest)

ZeroNationalBestOfferShortAppendage3 ==
    [ bestOfferParticipantId |-> [i \in 1 .. 1 |-> 0],
      bestOfferPriceShort    |-> [i \in 1 .. 2 |-> 0],
      bestOfferSizeShort     |-> [i \in 1 .. 2 |-> 0] ]

(* National Best Offer Short Appendage at zero, then each field in turn at the values it is checked at *)
CheckedNationalBestOfferShortAppendage3 ==
    { ZeroNationalBestOfferShortAppendage3 }
        \cup { [ZeroNationalBestOfferShortAppendage3 EXCEPT !.bestOfferParticipantId = one] : one \in Sample(1) }
        \cup { [ZeroNationalBestOfferShortAppendage3 EXCEPT !.bestOfferPriceShort = one] : one \in Sample(2) }
        \cup { [ZeroNationalBestOfferShortAppendage3 EXCEPT !.bestOfferSizeShort = one] : one \in Sample(2) }

(***************************************************************************)
(* National Best Bid And Offer Short Appendage: 10 bytes                   *)
(***************************************************************************)

NationalBestBidAndOfferShortAppendage3 ==
    [ bestBidParticipantId   : Sample(1),
      bestBidPriceShort      : Sample(2),
      bestBidSizeShort       : Sample(2),
      bestOfferParticipantId : Sample(1),
      bestOfferPriceShort    : Sample(2),
      bestOfferSizeShort     : Sample(2) ]

EncodeNationalBestBidAndOfferShortAppendage3(message) ==
    message.bestBidParticipantId
        \o message.bestBidPriceShort
        \o message.bestBidSizeShort
        \o message.bestOfferParticipantId
        \o message.bestOfferPriceShort
        \o message.bestOfferSizeShort

DecodeNationalBestBidAndOfferShortAppendage3(bytes) ==
    LET bestBidParticipantId == ReadBytes(bytes, 1) IN IF ~bestBidParticipantId.ok THEN Fail ELSE
    LET bestBidPriceShort == ReadBytes(bestBidParticipantId.rest, 2) IN IF ~bestBidPriceShort.ok THEN Fail ELSE
    LET bestBidSizeShort == ReadBytes(bestBidPriceShort.rest, 2) IN IF ~bestBidSizeShort.ok THEN Fail ELSE
    LET bestOfferParticipantId == ReadBytes(bestBidSizeShort.rest, 1) IN IF ~bestOfferParticipantId.ok THEN Fail ELSE
    LET bestOfferPriceShort == ReadBytes(bestOfferParticipantId.rest, 2) IN IF ~bestOfferPriceShort.ok THEN Fail ELSE
    LET bestOfferSizeShort == ReadBytes(bestOfferPriceShort.rest, 2) IN IF ~bestOfferSizeShort.ok THEN Fail ELSE
    Ok([ bestBidParticipantId   |-> bestBidParticipantId.value,
         bestBidPriceShort      |-> bestBidPriceShort.value,
         bestBidSizeShort       |-> bestBidSizeShort.value,
         bestOfferParticipantId |-> bestOfferParticipantId.value,
         bestOfferPriceShort    |-> bestOfferPriceShort.value,
         bestOfferSizeShort     |-> bestOfferSizeShort.value ], bestOfferSizeShort.rest)

ZeroNationalBestBidAndOfferShortAppendage3 ==
    [ bestBidParticipantId   |-> [i \in 1 .. 1 |-> 0],
      bestBidPriceShort      |-> [i \in 1 .. 2 |-> 0],
      bestBidSizeShort       |-> [i \in 1 .. 2 |-> 0],
      bestOfferParticipantId |-> [i \in 1 .. 1 |-> 0],
      bestOfferPriceShort    |-> [i \in 1 .. 2 |-> 0],
      bestOfferSizeShort     |-> [i \in 1 .. 2 |-> 0] ]

(* National Best Bid And Offer Short Appendage at zero, then each field in turn at the values it is checked at *)
CheckedNationalBestBidAndOfferShortAppendage3 ==
    { ZeroNationalBestBidAndOfferShortAppendage3 }
        \cup { [ZeroNationalBestBidAndOfferShortAppendage3 EXCEPT !.bestBidParticipantId = one] : one \in Sample(1) }
        \cup { [ZeroNationalBestBidAndOfferShortAppendage3 EXCEPT !.bestBidPriceShort = one] : one \in Sample(2) }
        \cup { [ZeroNationalBestBidAndOfferShortAppendage3 EXCEPT !.bestBidSizeShort = one] : one \in Sample(2) }
        \cup { [ZeroNationalBestBidAndOfferShortAppendage3 EXCEPT !.bestOfferParticipantId = one] : one \in Sample(1) }
        \cup { [ZeroNationalBestBidAndOfferShortAppendage3 EXCEPT !.bestOfferPriceShort = one] : one \in Sample(2) }
        \cup { [ZeroNationalBestBidAndOfferShortAppendage3 EXCEPT !.bestOfferSizeShort = one] : one \in Sample(2) }

(***************************************************************************)
(* What National Bbo Indicator decides is present                          *)
(***************************************************************************)

NationalBestBidLongAppendageCode3 == 81  \* "Q"
NationalBestOfferLongAppendageCode3 == 68  \* "D"
NationalBestBidAndOfferLongAppendageCode3 == 85  \* "U"
NationalBestBidShortAppendageCode3 == 80  \* "P"
NationalBestOfferShortAppendageCode3 == 67  \* "C"
NationalBestBidAndOfferShortAppendageCode3 == 84  \* "T"
NationalBboIndicatorNoneCode3 == 0  \* 

NationalBboIndicatorChoice3 ==
    [ tag : {NationalBestBidLongAppendageCode3}, body : NationalBestBidLongAppendage3 ]
        \cup [ tag : {NationalBestOfferLongAppendageCode3}, body : NationalBestOfferLongAppendage3 ]
        \cup [ tag : {NationalBestBidAndOfferLongAppendageCode3}, body : NationalBestBidAndOfferLongAppendage3 ]
        \cup [ tag : {NationalBestBidShortAppendageCode3}, body : NationalBestBidShortAppendage3 ]
        \cup [ tag : {NationalBestOfferShortAppendageCode3}, body : NationalBestOfferShortAppendage3 ]
        \cup [ tag : {NationalBestBidAndOfferShortAppendageCode3}, body : NationalBestBidAndOfferShortAppendage3 ]
        \cup [ tag : {NationalBboIndicatorNoneCode3}, body : {[empty |-> 0]} ]

EncodeNationalBboIndicatorChoice3(message) ==
    CASE message.tag = NationalBestBidLongAppendageCode3 -> EncodeNationalBestBidLongAppendage3(message.body)
      [] message.tag = NationalBestOfferLongAppendageCode3 -> EncodeNationalBestOfferLongAppendage3(message.body)
      [] message.tag = NationalBestBidAndOfferLongAppendageCode3 -> EncodeNationalBestBidAndOfferLongAppendage3(message.body)
      [] message.tag = NationalBestBidShortAppendageCode3 -> EncodeNationalBestBidShortAppendage3(message.body)
      [] message.tag = NationalBestOfferShortAppendageCode3 -> EncodeNationalBestOfferShortAppendage3(message.body)
      [] message.tag = NationalBestBidAndOfferShortAppendageCode3 -> EncodeNationalBestBidAndOfferShortAppendage3(message.body)
      [] OTHER -> << >>

DecodeNationalBboIndicatorChoice3(tag, bytes) ==
    LET read ==
            CASE tag = NationalBestBidLongAppendageCode3 -> DecodeNationalBestBidLongAppendage3(bytes)
              [] tag = NationalBestOfferLongAppendageCode3 -> DecodeNationalBestOfferLongAppendage3(bytes)
              [] tag = NationalBestBidAndOfferLongAppendageCode3 -> DecodeNationalBestBidAndOfferLongAppendage3(bytes)
              [] tag = NationalBestBidShortAppendageCode3 -> DecodeNationalBestBidShortAppendage3(bytes)
              [] tag = NationalBestOfferShortAppendageCode3 -> DecodeNationalBestOfferShortAppendage3(bytes)
              [] tag = NationalBestBidAndOfferShortAppendageCode3 -> DecodeNationalBestBidAndOfferShortAppendage3(bytes)
              [] OTHER -> Ok([empty |-> 0], bytes)
    IN  IF ~read.ok THEN Fail ELSE Ok([tag |-> tag, body |-> read.value], read.rest)

ZeroNationalBboIndicatorChoice3 == [tag |-> NationalBestBidLongAppendageCode3, body |-> ZeroNationalBestBidLongAppendage3]

(* Each National Bbo Indicator in turn, at the values the message it names is checked at *)
CheckedNationalBboIndicatorChoice3 ==
    { [tag |-> NationalBestBidLongAppendageCode3, body |-> one] : one \in CheckedNationalBestBidLongAppendage3 }
        \cup { [tag |-> NationalBestOfferLongAppendageCode3, body |-> one] : one \in CheckedNationalBestOfferLongAppendage3 }
        \cup { [tag |-> NationalBestBidAndOfferLongAppendageCode3, body |-> one] : one \in CheckedNationalBestBidAndOfferLongAppendage3 }
        \cup { [tag |-> NationalBestBidShortAppendageCode3, body |-> one] : one \in CheckedNationalBestBidShortAppendage3 }
        \cup { [tag |-> NationalBestOfferShortAppendageCode3, body |-> one] : one \in CheckedNationalBestOfferShortAppendage3 }
        \cup { [tag |-> NationalBestBidAndOfferShortAppendageCode3, body |-> one] : one \in CheckedNationalBestBidAndOfferShortAppendage3 }
        \cup { [tag |-> NationalBboIndicatorNoneCode3, body |-> [empty |-> 0]] }

(***************************************************************************)
(* Special Long Quote Message                                              *)
(***************************************************************************)

SpecialLongQuoteMessage ==
    [ participantId                     : Sample(1),
      timestamp1                        : Timestamp114,
      messageId                         : Sample(1),
      transactionId                     : Sample(4),
      participantReferenceNumber        : Sample(8),
      securitySymbol                    : Sample(11),
      instrumentType                    : Sample(1),
      quoteCondition                    : Sample(1),
      securityStatusIndicator           : Sample(1),
      bidPriceLong                      : Sample(8),
      bidSizeLong                       : Sample(4),
      offerPriceLong                    : Sample(8),
      offerSizeLong                     : Sample(4),
      retailInterestIndicator           : Sample(1),
      settlementCondition               : Sample(1),
      marketCondition                   : Sample(1),
      finraMarketMakerId                : Sample(4),
      finraBestBidQuoteCondition        : Sample(1),
      finraBestBidPrice                 : Sample(8),
      finraBestBidSize                  : Sample(4),
      finraBestBidMarketMakerId         : Sample(4),
      finraBestOfferQuoteCondition      : Sample(1),
      finraBestOfferPrice               : Sample(8),
      finraBestOfferSize                : Sample(4),
      finraBestOfferMarketMakerId       : Sample(4),
      timestamp2                        : Timestamp22,
      shortSaleRestrictionIndicator     : Sample(1),
      primaryListingMarketParticipantId : Sample(1),
      financialStatusIndicator          : Sample(1),
      sipGeneratedMessageIdentifier     : Sample(1),
      finraBboLuldIndicator             : Sample(1),
      nationalBboLuldIndicator          : Sample(1),
      nationalBboIndicatorChoice        : NationalBboIndicatorChoice3 ]

EncodeSpecialLongQuoteMessage(message) ==
    message.participantId
        \o EncodeTimestamp114(message.timestamp1)
        \o message.messageId
        \o message.transactionId
        \o message.participantReferenceNumber
        \o message.securitySymbol
        \o message.instrumentType
        \o message.quoteCondition
        \o message.securityStatusIndicator
        \o message.bidPriceLong
        \o message.bidSizeLong
        \o message.offerPriceLong
        \o message.offerSizeLong
        \o message.retailInterestIndicator
        \o message.settlementCondition
        \o message.marketCondition
        \o message.finraMarketMakerId
        \o message.finraBestBidQuoteCondition
        \o message.finraBestBidPrice
        \o message.finraBestBidSize
        \o message.finraBestBidMarketMakerId
        \o message.finraBestOfferQuoteCondition
        \o message.finraBestOfferPrice
        \o message.finraBestOfferSize
        \o message.finraBestOfferMarketMakerId
        \o EncodeTimestamp22(message.timestamp2)
        \o message.shortSaleRestrictionIndicator
        \o message.primaryListingMarketParticipantId
        \o message.financialStatusIndicator
        \o message.sipGeneratedMessageIdentifier
        \o message.finraBboLuldIndicator
        \o message.nationalBboLuldIndicator
        \o EncodeUIntBE(message.nationalBboIndicatorChoice.tag, 1)
        \o EncodeNationalBboIndicatorChoice3(message.nationalBboIndicatorChoice)

DecodeSpecialLongQuoteMessage(bytes) ==
    LET participantId == ReadBytes(bytes, 1) IN IF ~participantId.ok THEN Fail ELSE
    LET timestamp1 == DecodeTimestamp114(participantId.rest) IN IF ~timestamp1.ok THEN Fail ELSE
    LET messageId == ReadBytes(timestamp1.rest, 1) IN IF ~messageId.ok THEN Fail ELSE
    LET transactionId == ReadBytes(messageId.rest, 4) IN IF ~transactionId.ok THEN Fail ELSE
    LET participantReferenceNumber == ReadBytes(transactionId.rest, 8) IN IF ~participantReferenceNumber.ok THEN Fail ELSE
    LET securitySymbol == ReadBytes(participantReferenceNumber.rest, 11) IN IF ~securitySymbol.ok THEN Fail ELSE
    LET instrumentType == ReadBytes(securitySymbol.rest, 1) IN IF ~instrumentType.ok THEN Fail ELSE
    LET quoteCondition == ReadBytes(instrumentType.rest, 1) IN IF ~quoteCondition.ok THEN Fail ELSE
    LET securityStatusIndicator == ReadBytes(quoteCondition.rest, 1) IN IF ~securityStatusIndicator.ok THEN Fail ELSE
    LET bidPriceLong == ReadBytes(securityStatusIndicator.rest, 8) IN IF ~bidPriceLong.ok THEN Fail ELSE
    LET bidSizeLong == ReadBytes(bidPriceLong.rest, 4) IN IF ~bidSizeLong.ok THEN Fail ELSE
    LET offerPriceLong == ReadBytes(bidSizeLong.rest, 8) IN IF ~offerPriceLong.ok THEN Fail ELSE
    LET offerSizeLong == ReadBytes(offerPriceLong.rest, 4) IN IF ~offerSizeLong.ok THEN Fail ELSE
    LET retailInterestIndicator == ReadBytes(offerSizeLong.rest, 1) IN IF ~retailInterestIndicator.ok THEN Fail ELSE
    LET settlementCondition == ReadBytes(retailInterestIndicator.rest, 1) IN IF ~settlementCondition.ok THEN Fail ELSE
    LET marketCondition == ReadBytes(settlementCondition.rest, 1) IN IF ~marketCondition.ok THEN Fail ELSE
    LET finraMarketMakerId == ReadBytes(marketCondition.rest, 4) IN IF ~finraMarketMakerId.ok THEN Fail ELSE
    LET finraBestBidQuoteCondition == ReadBytes(finraMarketMakerId.rest, 1) IN IF ~finraBestBidQuoteCondition.ok THEN Fail ELSE
    LET finraBestBidPrice == ReadBytes(finraBestBidQuoteCondition.rest, 8) IN IF ~finraBestBidPrice.ok THEN Fail ELSE
    LET finraBestBidSize == ReadBytes(finraBestBidPrice.rest, 4) IN IF ~finraBestBidSize.ok THEN Fail ELSE
    LET finraBestBidMarketMakerId == ReadBytes(finraBestBidSize.rest, 4) IN IF ~finraBestBidMarketMakerId.ok THEN Fail ELSE
    LET finraBestOfferQuoteCondition == ReadBytes(finraBestBidMarketMakerId.rest, 1) IN IF ~finraBestOfferQuoteCondition.ok THEN Fail ELSE
    LET finraBestOfferPrice == ReadBytes(finraBestOfferQuoteCondition.rest, 8) IN IF ~finraBestOfferPrice.ok THEN Fail ELSE
    LET finraBestOfferSize == ReadBytes(finraBestOfferPrice.rest, 4) IN IF ~finraBestOfferSize.ok THEN Fail ELSE
    LET finraBestOfferMarketMakerId == ReadBytes(finraBestOfferSize.rest, 4) IN IF ~finraBestOfferMarketMakerId.ok THEN Fail ELSE
    LET timestamp2 == DecodeTimestamp22(finraBestOfferMarketMakerId.rest) IN IF ~timestamp2.ok THEN Fail ELSE
    LET shortSaleRestrictionIndicator == ReadBytes(timestamp2.rest, 1) IN IF ~shortSaleRestrictionIndicator.ok THEN Fail ELSE
    LET primaryListingMarketParticipantId == ReadBytes(shortSaleRestrictionIndicator.rest, 1) IN IF ~primaryListingMarketParticipantId.ok THEN Fail ELSE
    LET financialStatusIndicator == ReadBytes(primaryListingMarketParticipantId.rest, 1) IN IF ~financialStatusIndicator.ok THEN Fail ELSE
    LET sipGeneratedMessageIdentifier == ReadBytes(financialStatusIndicator.rest, 1) IN IF ~sipGeneratedMessageIdentifier.ok THEN Fail ELSE
    LET finraBboLuldIndicator == ReadBytes(sipGeneratedMessageIdentifier.rest, 1) IN IF ~finraBboLuldIndicator.ok THEN Fail ELSE
    LET nationalBboLuldIndicator == ReadBytes(finraBboLuldIndicator.rest, 1) IN IF ~nationalBboLuldIndicator.ok THEN Fail ELSE
    LET nationalBboIndicator == ReadUIntBE(nationalBboLuldIndicator.rest, 1) IN IF ~nationalBboIndicator.ok THEN Fail ELSE
    LET nationalBboIndicatorChoice == DecodeNationalBboIndicatorChoice3(nationalBboIndicator.value, nationalBboIndicator.rest) IN IF ~nationalBboIndicatorChoice.ok THEN Fail ELSE
    Ok([ participantId                     |-> participantId.value,
         timestamp1                        |-> timestamp1.value,
         messageId                         |-> messageId.value,
         transactionId                     |-> transactionId.value,
         participantReferenceNumber        |-> participantReferenceNumber.value,
         securitySymbol                    |-> securitySymbol.value,
         instrumentType                    |-> instrumentType.value,
         quoteCondition                    |-> quoteCondition.value,
         securityStatusIndicator           |-> securityStatusIndicator.value,
         bidPriceLong                      |-> bidPriceLong.value,
         bidSizeLong                       |-> bidSizeLong.value,
         offerPriceLong                    |-> offerPriceLong.value,
         offerSizeLong                     |-> offerSizeLong.value,
         retailInterestIndicator           |-> retailInterestIndicator.value,
         settlementCondition               |-> settlementCondition.value,
         marketCondition                   |-> marketCondition.value,
         finraMarketMakerId                |-> finraMarketMakerId.value,
         finraBestBidQuoteCondition        |-> finraBestBidQuoteCondition.value,
         finraBestBidPrice                 |-> finraBestBidPrice.value,
         finraBestBidSize                  |-> finraBestBidSize.value,
         finraBestBidMarketMakerId         |-> finraBestBidMarketMakerId.value,
         finraBestOfferQuoteCondition      |-> finraBestOfferQuoteCondition.value,
         finraBestOfferPrice               |-> finraBestOfferPrice.value,
         finraBestOfferSize                |-> finraBestOfferSize.value,
         finraBestOfferMarketMakerId       |-> finraBestOfferMarketMakerId.value,
         timestamp2                        |-> timestamp2.value,
         shortSaleRestrictionIndicator     |-> shortSaleRestrictionIndicator.value,
         primaryListingMarketParticipantId |-> primaryListingMarketParticipantId.value,
         financialStatusIndicator          |-> financialStatusIndicator.value,
         sipGeneratedMessageIdentifier     |-> sipGeneratedMessageIdentifier.value,
         finraBboLuldIndicator             |-> finraBboLuldIndicator.value,
         nationalBboLuldIndicator          |-> nationalBboLuldIndicator.value,
         nationalBboIndicatorChoice        |-> nationalBboIndicatorChoice.value ], nationalBboIndicatorChoice.rest)

ZeroSpecialLongQuoteMessage ==
    [ participantId                     |-> [i \in 1 .. 1 |-> 0],
      timestamp1                        |-> ZeroTimestamp114,
      messageId                         |-> [i \in 1 .. 1 |-> 0],
      transactionId                     |-> [i \in 1 .. 4 |-> 0],
      participantReferenceNumber        |-> [i \in 1 .. 8 |-> 0],
      securitySymbol                    |-> [i \in 1 .. 11 |-> 0],
      instrumentType                    |-> [i \in 1 .. 1 |-> 0],
      quoteCondition                    |-> [i \in 1 .. 1 |-> 0],
      securityStatusIndicator           |-> [i \in 1 .. 1 |-> 0],
      bidPriceLong                      |-> [i \in 1 .. 8 |-> 0],
      bidSizeLong                       |-> [i \in 1 .. 4 |-> 0],
      offerPriceLong                    |-> [i \in 1 .. 8 |-> 0],
      offerSizeLong                     |-> [i \in 1 .. 4 |-> 0],
      retailInterestIndicator           |-> [i \in 1 .. 1 |-> 0],
      settlementCondition               |-> [i \in 1 .. 1 |-> 0],
      marketCondition                   |-> [i \in 1 .. 1 |-> 0],
      finraMarketMakerId                |-> [i \in 1 .. 4 |-> 0],
      finraBestBidQuoteCondition        |-> [i \in 1 .. 1 |-> 0],
      finraBestBidPrice                 |-> [i \in 1 .. 8 |-> 0],
      finraBestBidSize                  |-> [i \in 1 .. 4 |-> 0],
      finraBestBidMarketMakerId         |-> [i \in 1 .. 4 |-> 0],
      finraBestOfferQuoteCondition      |-> [i \in 1 .. 1 |-> 0],
      finraBestOfferPrice               |-> [i \in 1 .. 8 |-> 0],
      finraBestOfferSize                |-> [i \in 1 .. 4 |-> 0],
      finraBestOfferMarketMakerId       |-> [i \in 1 .. 4 |-> 0],
      timestamp2                        |-> ZeroTimestamp22,
      shortSaleRestrictionIndicator     |-> [i \in 1 .. 1 |-> 0],
      primaryListingMarketParticipantId |-> [i \in 1 .. 1 |-> 0],
      financialStatusIndicator          |-> [i \in 1 .. 1 |-> 0],
      sipGeneratedMessageIdentifier     |-> [i \in 1 .. 1 |-> 0],
      finraBboLuldIndicator             |-> [i \in 1 .. 1 |-> 0],
      nationalBboLuldIndicator          |-> [i \in 1 .. 1 |-> 0],
      nationalBboIndicatorChoice        |-> ZeroNationalBboIndicatorChoice3 ]

(* Special Long Quote Message at zero, then each field in turn at the values it is checked at *)
CheckedSpecialLongQuoteMessage ==
    { ZeroSpecialLongQuoteMessage }
        \cup { [ZeroSpecialLongQuoteMessage EXCEPT !.participantId = one] : one \in Sample(1) }
        \cup { [ZeroSpecialLongQuoteMessage EXCEPT !.timestamp1 = one] : one \in CheckedTimestamp114 }
        \cup { [ZeroSpecialLongQuoteMessage EXCEPT !.messageId = one] : one \in Sample(1) }
        \cup { [ZeroSpecialLongQuoteMessage EXCEPT !.transactionId = one] : one \in Sample(4) }
        \cup { [ZeroSpecialLongQuoteMessage EXCEPT !.participantReferenceNumber = one] : one \in Sample(8) }
        \cup { [ZeroSpecialLongQuoteMessage EXCEPT !.securitySymbol = one] : one \in Sample(11) }
        \cup { [ZeroSpecialLongQuoteMessage EXCEPT !.instrumentType = one] : one \in Sample(1) }
        \cup { [ZeroSpecialLongQuoteMessage EXCEPT !.quoteCondition = one] : one \in Sample(1) }
        \cup { [ZeroSpecialLongQuoteMessage EXCEPT !.securityStatusIndicator = one] : one \in Sample(1) }
        \cup { [ZeroSpecialLongQuoteMessage EXCEPT !.bidPriceLong = one] : one \in Sample(8) }
        \cup { [ZeroSpecialLongQuoteMessage EXCEPT !.bidSizeLong = one] : one \in Sample(4) }
        \cup { [ZeroSpecialLongQuoteMessage EXCEPT !.offerPriceLong = one] : one \in Sample(8) }
        \cup { [ZeroSpecialLongQuoteMessage EXCEPT !.offerSizeLong = one] : one \in Sample(4) }
        \cup { [ZeroSpecialLongQuoteMessage EXCEPT !.retailInterestIndicator = one] : one \in Sample(1) }
        \cup { [ZeroSpecialLongQuoteMessage EXCEPT !.settlementCondition = one] : one \in Sample(1) }
        \cup { [ZeroSpecialLongQuoteMessage EXCEPT !.marketCondition = one] : one \in Sample(1) }
        \cup { [ZeroSpecialLongQuoteMessage EXCEPT !.finraMarketMakerId = one] : one \in Sample(4) }
        \cup { [ZeroSpecialLongQuoteMessage EXCEPT !.finraBestBidQuoteCondition = one] : one \in Sample(1) }
        \cup { [ZeroSpecialLongQuoteMessage EXCEPT !.finraBestBidPrice = one] : one \in Sample(8) }
        \cup { [ZeroSpecialLongQuoteMessage EXCEPT !.finraBestBidSize = one] : one \in Sample(4) }
        \cup { [ZeroSpecialLongQuoteMessage EXCEPT !.finraBestBidMarketMakerId = one] : one \in Sample(4) }
        \cup { [ZeroSpecialLongQuoteMessage EXCEPT !.finraBestOfferQuoteCondition = one] : one \in Sample(1) }
        \cup { [ZeroSpecialLongQuoteMessage EXCEPT !.finraBestOfferPrice = one] : one \in Sample(8) }
        \cup { [ZeroSpecialLongQuoteMessage EXCEPT !.finraBestOfferSize = one] : one \in Sample(4) }
        \cup { [ZeroSpecialLongQuoteMessage EXCEPT !.finraBestOfferMarketMakerId = one] : one \in Sample(4) }
        \cup { [ZeroSpecialLongQuoteMessage EXCEPT !.timestamp2 = one] : one \in CheckedTimestamp22 }
        \cup { [ZeroSpecialLongQuoteMessage EXCEPT !.shortSaleRestrictionIndicator = one] : one \in Sample(1) }
        \cup { [ZeroSpecialLongQuoteMessage EXCEPT !.primaryListingMarketParticipantId = one] : one \in Sample(1) }
        \cup { [ZeroSpecialLongQuoteMessage EXCEPT !.financialStatusIndicator = one] : one \in Sample(1) }
        \cup { [ZeroSpecialLongQuoteMessage EXCEPT !.sipGeneratedMessageIdentifier = one] : one \in Sample(1) }
        \cup { [ZeroSpecialLongQuoteMessage EXCEPT !.finraBboLuldIndicator = one] : one \in Sample(1) }
        \cup { [ZeroSpecialLongQuoteMessage EXCEPT !.nationalBboLuldIndicator = one] : one \in Sample(1) }
        \cup { [ZeroSpecialLongQuoteMessage EXCEPT !.nationalBboIndicatorChoice = one] : one \in CheckedNationalBboIndicatorChoice3 }

(***************************************************************************)
(* Timestamp 1: 8 bytes                                                    *)
(***************************************************************************)

Timestamp115 ==
    [ seconds     : Sample(4),
      nanoseconds : Sample(4) ]

EncodeTimestamp115(message) ==
    message.seconds
        \o message.nanoseconds

DecodeTimestamp115(bytes) ==
    LET seconds == ReadBytes(bytes, 4) IN IF ~seconds.ok THEN Fail ELSE
    LET nanoseconds == ReadBytes(seconds.rest, 4) IN IF ~nanoseconds.ok THEN Fail ELSE
    Ok([ seconds     |-> seconds.value,
         nanoseconds |-> nanoseconds.value ], nanoseconds.rest)

ZeroTimestamp115 ==
    [ seconds     |-> [i \in 1 .. 4 |-> 0],
      nanoseconds |-> [i \in 1 .. 4 |-> 0] ]

(* Timestamp 1 at zero, then each field in turn at the values it is checked at *)
CheckedTimestamp115 ==
    { ZeroTimestamp115 }
        \cup { [ZeroTimestamp115 EXCEPT !.seconds = one] : one \in Sample(4) }
        \cup { [ZeroTimestamp115 EXCEPT !.nanoseconds = one] : one \in Sample(4) }

(***************************************************************************)
(* National Best Bid Long Appendage: 18 bytes                              *)
(***************************************************************************)

NationalBestBidLongAppendage4 ==
    [ bestBidParticipantId      : Sample(1),
      bestBidQuoteCondition     : Sample(1),
      bestBidPriceLong          : Sample(8),
      bestBidSizeLong           : Sample(4),
      finraBestBidMarketMakerId : Sample(4) ]

EncodeNationalBestBidLongAppendage4(message) ==
    message.bestBidParticipantId
        \o message.bestBidQuoteCondition
        \o message.bestBidPriceLong
        \o message.bestBidSizeLong
        \o message.finraBestBidMarketMakerId

DecodeNationalBestBidLongAppendage4(bytes) ==
    LET bestBidParticipantId == ReadBytes(bytes, 1) IN IF ~bestBidParticipantId.ok THEN Fail ELSE
    LET bestBidQuoteCondition == ReadBytes(bestBidParticipantId.rest, 1) IN IF ~bestBidQuoteCondition.ok THEN Fail ELSE
    LET bestBidPriceLong == ReadBytes(bestBidQuoteCondition.rest, 8) IN IF ~bestBidPriceLong.ok THEN Fail ELSE
    LET bestBidSizeLong == ReadBytes(bestBidPriceLong.rest, 4) IN IF ~bestBidSizeLong.ok THEN Fail ELSE
    LET finraBestBidMarketMakerId == ReadBytes(bestBidSizeLong.rest, 4) IN IF ~finraBestBidMarketMakerId.ok THEN Fail ELSE
    Ok([ bestBidParticipantId      |-> bestBidParticipantId.value,
         bestBidQuoteCondition     |-> bestBidQuoteCondition.value,
         bestBidPriceLong          |-> bestBidPriceLong.value,
         bestBidSizeLong           |-> bestBidSizeLong.value,
         finraBestBidMarketMakerId |-> finraBestBidMarketMakerId.value ], finraBestBidMarketMakerId.rest)

ZeroNationalBestBidLongAppendage4 ==
    [ bestBidParticipantId      |-> [i \in 1 .. 1 |-> 0],
      bestBidQuoteCondition     |-> [i \in 1 .. 1 |-> 0],
      bestBidPriceLong          |-> [i \in 1 .. 8 |-> 0],
      bestBidSizeLong           |-> [i \in 1 .. 4 |-> 0],
      finraBestBidMarketMakerId |-> [i \in 1 .. 4 |-> 0] ]

(* National Best Bid Long Appendage at zero, then each field in turn at the values it is checked at *)
CheckedNationalBestBidLongAppendage4 ==
    { ZeroNationalBestBidLongAppendage4 }
        \cup { [ZeroNationalBestBidLongAppendage4 EXCEPT !.bestBidParticipantId = one] : one \in Sample(1) }
        \cup { [ZeroNationalBestBidLongAppendage4 EXCEPT !.bestBidQuoteCondition = one] : one \in Sample(1) }
        \cup { [ZeroNationalBestBidLongAppendage4 EXCEPT !.bestBidPriceLong = one] : one \in Sample(8) }
        \cup { [ZeroNationalBestBidLongAppendage4 EXCEPT !.bestBidSizeLong = one] : one \in Sample(4) }
        \cup { [ZeroNationalBestBidLongAppendage4 EXCEPT !.finraBestBidMarketMakerId = one] : one \in Sample(4) }

(***************************************************************************)
(* National Best Offer Long Appendage: 18 bytes                            *)
(***************************************************************************)

NationalBestOfferLongAppendage4 ==
    [ bestOfferParticipantId      : Sample(1),
      bestOfferQuoteCondition     : Sample(1),
      bestOfferPriceLong          : Sample(8),
      bestOfferSizeLong           : Sample(4),
      finraBestOfferMarketMakerId : Sample(4) ]

EncodeNationalBestOfferLongAppendage4(message) ==
    message.bestOfferParticipantId
        \o message.bestOfferQuoteCondition
        \o message.bestOfferPriceLong
        \o message.bestOfferSizeLong
        \o message.finraBestOfferMarketMakerId

DecodeNationalBestOfferLongAppendage4(bytes) ==
    LET bestOfferParticipantId == ReadBytes(bytes, 1) IN IF ~bestOfferParticipantId.ok THEN Fail ELSE
    LET bestOfferQuoteCondition == ReadBytes(bestOfferParticipantId.rest, 1) IN IF ~bestOfferQuoteCondition.ok THEN Fail ELSE
    LET bestOfferPriceLong == ReadBytes(bestOfferQuoteCondition.rest, 8) IN IF ~bestOfferPriceLong.ok THEN Fail ELSE
    LET bestOfferSizeLong == ReadBytes(bestOfferPriceLong.rest, 4) IN IF ~bestOfferSizeLong.ok THEN Fail ELSE
    LET finraBestOfferMarketMakerId == ReadBytes(bestOfferSizeLong.rest, 4) IN IF ~finraBestOfferMarketMakerId.ok THEN Fail ELSE
    Ok([ bestOfferParticipantId      |-> bestOfferParticipantId.value,
         bestOfferQuoteCondition     |-> bestOfferQuoteCondition.value,
         bestOfferPriceLong          |-> bestOfferPriceLong.value,
         bestOfferSizeLong           |-> bestOfferSizeLong.value,
         finraBestOfferMarketMakerId |-> finraBestOfferMarketMakerId.value ], finraBestOfferMarketMakerId.rest)

ZeroNationalBestOfferLongAppendage4 ==
    [ bestOfferParticipantId      |-> [i \in 1 .. 1 |-> 0],
      bestOfferQuoteCondition     |-> [i \in 1 .. 1 |-> 0],
      bestOfferPriceLong          |-> [i \in 1 .. 8 |-> 0],
      bestOfferSizeLong           |-> [i \in 1 .. 4 |-> 0],
      finraBestOfferMarketMakerId |-> [i \in 1 .. 4 |-> 0] ]

(* National Best Offer Long Appendage at zero, then each field in turn at the values it is checked at *)
CheckedNationalBestOfferLongAppendage4 ==
    { ZeroNationalBestOfferLongAppendage4 }
        \cup { [ZeroNationalBestOfferLongAppendage4 EXCEPT !.bestOfferParticipantId = one] : one \in Sample(1) }
        \cup { [ZeroNationalBestOfferLongAppendage4 EXCEPT !.bestOfferQuoteCondition = one] : one \in Sample(1) }
        \cup { [ZeroNationalBestOfferLongAppendage4 EXCEPT !.bestOfferPriceLong = one] : one \in Sample(8) }
        \cup { [ZeroNationalBestOfferLongAppendage4 EXCEPT !.bestOfferSizeLong = one] : one \in Sample(4) }
        \cup { [ZeroNationalBestOfferLongAppendage4 EXCEPT !.finraBestOfferMarketMakerId = one] : one \in Sample(4) }

(***************************************************************************)
(* National Best Bid And Offer Long Appendage: 36 bytes                    *)
(***************************************************************************)

NationalBestBidAndOfferLongAppendage4 ==
    [ bestBidParticipantId        : Sample(1),
      bestBidQuoteCondition       : Sample(1),
      bestBidPriceLong            : Sample(8),
      bestBidSizeLong             : Sample(4),
      finraBestBidMarketMakerId   : Sample(4),
      bestOfferParticipantId      : Sample(1),
      bestOfferQuoteCondition     : Sample(1),
      bestOfferPriceLong          : Sample(8),
      bestOfferSizeLong           : Sample(4),
      finraBestOfferMarketMakerId : Sample(4) ]

EncodeNationalBestBidAndOfferLongAppendage4(message) ==
    message.bestBidParticipantId
        \o message.bestBidQuoteCondition
        \o message.bestBidPriceLong
        \o message.bestBidSizeLong
        \o message.finraBestBidMarketMakerId
        \o message.bestOfferParticipantId
        \o message.bestOfferQuoteCondition
        \o message.bestOfferPriceLong
        \o message.bestOfferSizeLong
        \o message.finraBestOfferMarketMakerId

DecodeNationalBestBidAndOfferLongAppendage4(bytes) ==
    LET bestBidParticipantId == ReadBytes(bytes, 1) IN IF ~bestBidParticipantId.ok THEN Fail ELSE
    LET bestBidQuoteCondition == ReadBytes(bestBidParticipantId.rest, 1) IN IF ~bestBidQuoteCondition.ok THEN Fail ELSE
    LET bestBidPriceLong == ReadBytes(bestBidQuoteCondition.rest, 8) IN IF ~bestBidPriceLong.ok THEN Fail ELSE
    LET bestBidSizeLong == ReadBytes(bestBidPriceLong.rest, 4) IN IF ~bestBidSizeLong.ok THEN Fail ELSE
    LET finraBestBidMarketMakerId == ReadBytes(bestBidSizeLong.rest, 4) IN IF ~finraBestBidMarketMakerId.ok THEN Fail ELSE
    LET bestOfferParticipantId == ReadBytes(finraBestBidMarketMakerId.rest, 1) IN IF ~bestOfferParticipantId.ok THEN Fail ELSE
    LET bestOfferQuoteCondition == ReadBytes(bestOfferParticipantId.rest, 1) IN IF ~bestOfferQuoteCondition.ok THEN Fail ELSE
    LET bestOfferPriceLong == ReadBytes(bestOfferQuoteCondition.rest, 8) IN IF ~bestOfferPriceLong.ok THEN Fail ELSE
    LET bestOfferSizeLong == ReadBytes(bestOfferPriceLong.rest, 4) IN IF ~bestOfferSizeLong.ok THEN Fail ELSE
    LET finraBestOfferMarketMakerId == ReadBytes(bestOfferSizeLong.rest, 4) IN IF ~finraBestOfferMarketMakerId.ok THEN Fail ELSE
    Ok([ bestBidParticipantId        |-> bestBidParticipantId.value,
         bestBidQuoteCondition       |-> bestBidQuoteCondition.value,
         bestBidPriceLong            |-> bestBidPriceLong.value,
         bestBidSizeLong             |-> bestBidSizeLong.value,
         finraBestBidMarketMakerId   |-> finraBestBidMarketMakerId.value,
         bestOfferParticipantId      |-> bestOfferParticipantId.value,
         bestOfferQuoteCondition     |-> bestOfferQuoteCondition.value,
         bestOfferPriceLong          |-> bestOfferPriceLong.value,
         bestOfferSizeLong           |-> bestOfferSizeLong.value,
         finraBestOfferMarketMakerId |-> finraBestOfferMarketMakerId.value ], finraBestOfferMarketMakerId.rest)

ZeroNationalBestBidAndOfferLongAppendage4 ==
    [ bestBidParticipantId        |-> [i \in 1 .. 1 |-> 0],
      bestBidQuoteCondition       |-> [i \in 1 .. 1 |-> 0],
      bestBidPriceLong            |-> [i \in 1 .. 8 |-> 0],
      bestBidSizeLong             |-> [i \in 1 .. 4 |-> 0],
      finraBestBidMarketMakerId   |-> [i \in 1 .. 4 |-> 0],
      bestOfferParticipantId      |-> [i \in 1 .. 1 |-> 0],
      bestOfferQuoteCondition     |-> [i \in 1 .. 1 |-> 0],
      bestOfferPriceLong          |-> [i \in 1 .. 8 |-> 0],
      bestOfferSizeLong           |-> [i \in 1 .. 4 |-> 0],
      finraBestOfferMarketMakerId |-> [i \in 1 .. 4 |-> 0] ]

(* National Best Bid And Offer Long Appendage at zero, then each field in turn at the values it is checked at *)
CheckedNationalBestBidAndOfferLongAppendage4 ==
    { ZeroNationalBestBidAndOfferLongAppendage4 }
        \cup { [ZeroNationalBestBidAndOfferLongAppendage4 EXCEPT !.bestBidParticipantId = one] : one \in Sample(1) }
        \cup { [ZeroNationalBestBidAndOfferLongAppendage4 EXCEPT !.bestBidQuoteCondition = one] : one \in Sample(1) }
        \cup { [ZeroNationalBestBidAndOfferLongAppendage4 EXCEPT !.bestBidPriceLong = one] : one \in Sample(8) }
        \cup { [ZeroNationalBestBidAndOfferLongAppendage4 EXCEPT !.bestBidSizeLong = one] : one \in Sample(4) }
        \cup { [ZeroNationalBestBidAndOfferLongAppendage4 EXCEPT !.finraBestBidMarketMakerId = one] : one \in Sample(4) }
        \cup { [ZeroNationalBestBidAndOfferLongAppendage4 EXCEPT !.bestOfferParticipantId = one] : one \in Sample(1) }
        \cup { [ZeroNationalBestBidAndOfferLongAppendage4 EXCEPT !.bestOfferQuoteCondition = one] : one \in Sample(1) }
        \cup { [ZeroNationalBestBidAndOfferLongAppendage4 EXCEPT !.bestOfferPriceLong = one] : one \in Sample(8) }
        \cup { [ZeroNationalBestBidAndOfferLongAppendage4 EXCEPT !.bestOfferSizeLong = one] : one \in Sample(4) }
        \cup { [ZeroNationalBestBidAndOfferLongAppendage4 EXCEPT !.finraBestOfferMarketMakerId = one] : one \in Sample(4) }

(***************************************************************************)
(* National Best Bid Short Appendage: 5 bytes                              *)
(***************************************************************************)

NationalBestBidShortAppendage4 ==
    [ bestBidParticipantId : Sample(1),
      bestBidPriceShort    : Sample(2),
      bestBidSizeShort     : Sample(2) ]

EncodeNationalBestBidShortAppendage4(message) ==
    message.bestBidParticipantId
        \o message.bestBidPriceShort
        \o message.bestBidSizeShort

DecodeNationalBestBidShortAppendage4(bytes) ==
    LET bestBidParticipantId == ReadBytes(bytes, 1) IN IF ~bestBidParticipantId.ok THEN Fail ELSE
    LET bestBidPriceShort == ReadBytes(bestBidParticipantId.rest, 2) IN IF ~bestBidPriceShort.ok THEN Fail ELSE
    LET bestBidSizeShort == ReadBytes(bestBidPriceShort.rest, 2) IN IF ~bestBidSizeShort.ok THEN Fail ELSE
    Ok([ bestBidParticipantId |-> bestBidParticipantId.value,
         bestBidPriceShort    |-> bestBidPriceShort.value,
         bestBidSizeShort     |-> bestBidSizeShort.value ], bestBidSizeShort.rest)

ZeroNationalBestBidShortAppendage4 ==
    [ bestBidParticipantId |-> [i \in 1 .. 1 |-> 0],
      bestBidPriceShort    |-> [i \in 1 .. 2 |-> 0],
      bestBidSizeShort     |-> [i \in 1 .. 2 |-> 0] ]

(* National Best Bid Short Appendage at zero, then each field in turn at the values it is checked at *)
CheckedNationalBestBidShortAppendage4 ==
    { ZeroNationalBestBidShortAppendage4 }
        \cup { [ZeroNationalBestBidShortAppendage4 EXCEPT !.bestBidParticipantId = one] : one \in Sample(1) }
        \cup { [ZeroNationalBestBidShortAppendage4 EXCEPT !.bestBidPriceShort = one] : one \in Sample(2) }
        \cup { [ZeroNationalBestBidShortAppendage4 EXCEPT !.bestBidSizeShort = one] : one \in Sample(2) }

(***************************************************************************)
(* National Best Offer Short Appendage: 5 bytes                            *)
(***************************************************************************)

NationalBestOfferShortAppendage4 ==
    [ bestOfferParticipantId : Sample(1),
      bestOfferPriceShort    : Sample(2),
      bestOfferSizeShort     : Sample(2) ]

EncodeNationalBestOfferShortAppendage4(message) ==
    message.bestOfferParticipantId
        \o message.bestOfferPriceShort
        \o message.bestOfferSizeShort

DecodeNationalBestOfferShortAppendage4(bytes) ==
    LET bestOfferParticipantId == ReadBytes(bytes, 1) IN IF ~bestOfferParticipantId.ok THEN Fail ELSE
    LET bestOfferPriceShort == ReadBytes(bestOfferParticipantId.rest, 2) IN IF ~bestOfferPriceShort.ok THEN Fail ELSE
    LET bestOfferSizeShort == ReadBytes(bestOfferPriceShort.rest, 2) IN IF ~bestOfferSizeShort.ok THEN Fail ELSE
    Ok([ bestOfferParticipantId |-> bestOfferParticipantId.value,
         bestOfferPriceShort    |-> bestOfferPriceShort.value,
         bestOfferSizeShort     |-> bestOfferSizeShort.value ], bestOfferSizeShort.rest)

ZeroNationalBestOfferShortAppendage4 ==
    [ bestOfferParticipantId |-> [i \in 1 .. 1 |-> 0],
      bestOfferPriceShort    |-> [i \in 1 .. 2 |-> 0],
      bestOfferSizeShort     |-> [i \in 1 .. 2 |-> 0] ]

(* National Best Offer Short Appendage at zero, then each field in turn at the values it is checked at *)
CheckedNationalBestOfferShortAppendage4 ==
    { ZeroNationalBestOfferShortAppendage4 }
        \cup { [ZeroNationalBestOfferShortAppendage4 EXCEPT !.bestOfferParticipantId = one] : one \in Sample(1) }
        \cup { [ZeroNationalBestOfferShortAppendage4 EXCEPT !.bestOfferPriceShort = one] : one \in Sample(2) }
        \cup { [ZeroNationalBestOfferShortAppendage4 EXCEPT !.bestOfferSizeShort = one] : one \in Sample(2) }

(***************************************************************************)
(* National Best Bid And Offer Short Appendage: 10 bytes                   *)
(***************************************************************************)

NationalBestBidAndOfferShortAppendage4 ==
    [ bestBidParticipantId   : Sample(1),
      bestBidPriceShort      : Sample(2),
      bestBidSizeShort       : Sample(2),
      bestOfferParticipantId : Sample(1),
      bestOfferPriceShort    : Sample(2),
      bestOfferSizeShort     : Sample(2) ]

EncodeNationalBestBidAndOfferShortAppendage4(message) ==
    message.bestBidParticipantId
        \o message.bestBidPriceShort
        \o message.bestBidSizeShort
        \o message.bestOfferParticipantId
        \o message.bestOfferPriceShort
        \o message.bestOfferSizeShort

DecodeNationalBestBidAndOfferShortAppendage4(bytes) ==
    LET bestBidParticipantId == ReadBytes(bytes, 1) IN IF ~bestBidParticipantId.ok THEN Fail ELSE
    LET bestBidPriceShort == ReadBytes(bestBidParticipantId.rest, 2) IN IF ~bestBidPriceShort.ok THEN Fail ELSE
    LET bestBidSizeShort == ReadBytes(bestBidPriceShort.rest, 2) IN IF ~bestBidSizeShort.ok THEN Fail ELSE
    LET bestOfferParticipantId == ReadBytes(bestBidSizeShort.rest, 1) IN IF ~bestOfferParticipantId.ok THEN Fail ELSE
    LET bestOfferPriceShort == ReadBytes(bestOfferParticipantId.rest, 2) IN IF ~bestOfferPriceShort.ok THEN Fail ELSE
    LET bestOfferSizeShort == ReadBytes(bestOfferPriceShort.rest, 2) IN IF ~bestOfferSizeShort.ok THEN Fail ELSE
    Ok([ bestBidParticipantId   |-> bestBidParticipantId.value,
         bestBidPriceShort      |-> bestBidPriceShort.value,
         bestBidSizeShort       |-> bestBidSizeShort.value,
         bestOfferParticipantId |-> bestOfferParticipantId.value,
         bestOfferPriceShort    |-> bestOfferPriceShort.value,
         bestOfferSizeShort     |-> bestOfferSizeShort.value ], bestOfferSizeShort.rest)

ZeroNationalBestBidAndOfferShortAppendage4 ==
    [ bestBidParticipantId   |-> [i \in 1 .. 1 |-> 0],
      bestBidPriceShort      |-> [i \in 1 .. 2 |-> 0],
      bestBidSizeShort       |-> [i \in 1 .. 2 |-> 0],
      bestOfferParticipantId |-> [i \in 1 .. 1 |-> 0],
      bestOfferPriceShort    |-> [i \in 1 .. 2 |-> 0],
      bestOfferSizeShort     |-> [i \in 1 .. 2 |-> 0] ]

(* National Best Bid And Offer Short Appendage at zero, then each field in turn at the values it is checked at *)
CheckedNationalBestBidAndOfferShortAppendage4 ==
    { ZeroNationalBestBidAndOfferShortAppendage4 }
        \cup { [ZeroNationalBestBidAndOfferShortAppendage4 EXCEPT !.bestBidParticipantId = one] : one \in Sample(1) }
        \cup { [ZeroNationalBestBidAndOfferShortAppendage4 EXCEPT !.bestBidPriceShort = one] : one \in Sample(2) }
        \cup { [ZeroNationalBestBidAndOfferShortAppendage4 EXCEPT !.bestBidSizeShort = one] : one \in Sample(2) }
        \cup { [ZeroNationalBestBidAndOfferShortAppendage4 EXCEPT !.bestOfferParticipantId = one] : one \in Sample(1) }
        \cup { [ZeroNationalBestBidAndOfferShortAppendage4 EXCEPT !.bestOfferPriceShort = one] : one \in Sample(2) }
        \cup { [ZeroNationalBestBidAndOfferShortAppendage4 EXCEPT !.bestOfferSizeShort = one] : one \in Sample(2) }

(***************************************************************************)
(* What National Bbo Indicator decides is present                          *)
(***************************************************************************)

NationalBestBidLongAppendageCode4 == 81  \* "Q"
NationalBestOfferLongAppendageCode4 == 68  \* "D"
NationalBestBidAndOfferLongAppendageCode4 == 85  \* "U"
NationalBestBidShortAppendageCode4 == 80  \* "P"
NationalBestOfferShortAppendageCode4 == 67  \* "C"
NationalBestBidAndOfferShortAppendageCode4 == 84  \* "T"
NationalBboIndicatorNoneCode4 == 0  \* 

NationalBboIndicatorChoice4 ==
    [ tag : {NationalBestBidLongAppendageCode4}, body : NationalBestBidLongAppendage4 ]
        \cup [ tag : {NationalBestOfferLongAppendageCode4}, body : NationalBestOfferLongAppendage4 ]
        \cup [ tag : {NationalBestBidAndOfferLongAppendageCode4}, body : NationalBestBidAndOfferLongAppendage4 ]
        \cup [ tag : {NationalBestBidShortAppendageCode4}, body : NationalBestBidShortAppendage4 ]
        \cup [ tag : {NationalBestOfferShortAppendageCode4}, body : NationalBestOfferShortAppendage4 ]
        \cup [ tag : {NationalBestBidAndOfferShortAppendageCode4}, body : NationalBestBidAndOfferShortAppendage4 ]
        \cup [ tag : {NationalBboIndicatorNoneCode4}, body : {[empty |-> 0]} ]

EncodeNationalBboIndicatorChoice4(message) ==
    CASE message.tag = NationalBestBidLongAppendageCode4 -> EncodeNationalBestBidLongAppendage4(message.body)
      [] message.tag = NationalBestOfferLongAppendageCode4 -> EncodeNationalBestOfferLongAppendage4(message.body)
      [] message.tag = NationalBestBidAndOfferLongAppendageCode4 -> EncodeNationalBestBidAndOfferLongAppendage4(message.body)
      [] message.tag = NationalBestBidShortAppendageCode4 -> EncodeNationalBestBidShortAppendage4(message.body)
      [] message.tag = NationalBestOfferShortAppendageCode4 -> EncodeNationalBestOfferShortAppendage4(message.body)
      [] message.tag = NationalBestBidAndOfferShortAppendageCode4 -> EncodeNationalBestBidAndOfferShortAppendage4(message.body)
      [] OTHER -> << >>

DecodeNationalBboIndicatorChoice4(tag, bytes) ==
    LET read ==
            CASE tag = NationalBestBidLongAppendageCode4 -> DecodeNationalBestBidLongAppendage4(bytes)
              [] tag = NationalBestOfferLongAppendageCode4 -> DecodeNationalBestOfferLongAppendage4(bytes)
              [] tag = NationalBestBidAndOfferLongAppendageCode4 -> DecodeNationalBestBidAndOfferLongAppendage4(bytes)
              [] tag = NationalBestBidShortAppendageCode4 -> DecodeNationalBestBidShortAppendage4(bytes)
              [] tag = NationalBestOfferShortAppendageCode4 -> DecodeNationalBestOfferShortAppendage4(bytes)
              [] tag = NationalBestBidAndOfferShortAppendageCode4 -> DecodeNationalBestBidAndOfferShortAppendage4(bytes)
              [] OTHER -> Ok([empty |-> 0], bytes)
    IN  IF ~read.ok THEN Fail ELSE Ok([tag |-> tag, body |-> read.value], read.rest)

ZeroNationalBboIndicatorChoice4 == [tag |-> NationalBestBidLongAppendageCode4, body |-> ZeroNationalBestBidLongAppendage4]

(* Each National Bbo Indicator in turn, at the values the message it names is checked at *)
CheckedNationalBboIndicatorChoice4 ==
    { [tag |-> NationalBestBidLongAppendageCode4, body |-> one] : one \in CheckedNationalBestBidLongAppendage4 }
        \cup { [tag |-> NationalBestOfferLongAppendageCode4, body |-> one] : one \in CheckedNationalBestOfferLongAppendage4 }
        \cup { [tag |-> NationalBestBidAndOfferLongAppendageCode4, body |-> one] : one \in CheckedNationalBestBidAndOfferLongAppendage4 }
        \cup { [tag |-> NationalBestBidShortAppendageCode4, body |-> one] : one \in CheckedNationalBestBidShortAppendage4 }
        \cup { [tag |-> NationalBestOfferShortAppendageCode4, body |-> one] : one \in CheckedNationalBestOfferShortAppendage4 }
        \cup { [tag |-> NationalBestBidAndOfferShortAppendageCode4, body |-> one] : one \in CheckedNationalBestBidAndOfferShortAppendage4 }
        \cup { [tag |-> NationalBboIndicatorNoneCode4, body |-> [empty |-> 0]] }

(***************************************************************************)
(* Odd Lot Bid Extended Quote Appendage: 14 bytes                          *)
(***************************************************************************)

OddLotBidExtendedQuoteAppendage ==
    [ oddLotQuoteParticipantId : Sample(1),
      oddLotQuotePriceLong     : Sample(8),
      oddLotQuoteSize          : Sample(1),
      oddLotFinraMarketMakerId : Sample(4) ]

EncodeOddLotBidExtendedQuoteAppendage(message) ==
    message.oddLotQuoteParticipantId
        \o message.oddLotQuotePriceLong
        \o message.oddLotQuoteSize
        \o message.oddLotFinraMarketMakerId

DecodeOddLotBidExtendedQuoteAppendage(bytes) ==
    LET oddLotQuoteParticipantId == ReadBytes(bytes, 1) IN IF ~oddLotQuoteParticipantId.ok THEN Fail ELSE
    LET oddLotQuotePriceLong == ReadBytes(oddLotQuoteParticipantId.rest, 8) IN IF ~oddLotQuotePriceLong.ok THEN Fail ELSE
    LET oddLotQuoteSize == ReadBytes(oddLotQuotePriceLong.rest, 1) IN IF ~oddLotQuoteSize.ok THEN Fail ELSE
    LET oddLotFinraMarketMakerId == ReadBytes(oddLotQuoteSize.rest, 4) IN IF ~oddLotFinraMarketMakerId.ok THEN Fail ELSE
    Ok([ oddLotQuoteParticipantId |-> oddLotQuoteParticipantId.value,
         oddLotQuotePriceLong     |-> oddLotQuotePriceLong.value,
         oddLotQuoteSize          |-> oddLotQuoteSize.value,
         oddLotFinraMarketMakerId |-> oddLotFinraMarketMakerId.value ], oddLotFinraMarketMakerId.rest)

ZeroOddLotBidExtendedQuoteAppendage ==
    [ oddLotQuoteParticipantId |-> [i \in 1 .. 1 |-> 0],
      oddLotQuotePriceLong     |-> [i \in 1 .. 8 |-> 0],
      oddLotQuoteSize          |-> [i \in 1 .. 1 |-> 0],
      oddLotFinraMarketMakerId |-> [i \in 1 .. 4 |-> 0] ]

(* Odd Lot Bid Extended Quote Appendage at zero, then each field in turn at the values it is checked at *)
CheckedOddLotBidExtendedQuoteAppendage ==
    { ZeroOddLotBidExtendedQuoteAppendage }
        \cup { [ZeroOddLotBidExtendedQuoteAppendage EXCEPT !.oddLotQuoteParticipantId = one] : one \in Sample(1) }
        \cup { [ZeroOddLotBidExtendedQuoteAppendage EXCEPT !.oddLotQuotePriceLong = one] : one \in Sample(8) }
        \cup { [ZeroOddLotBidExtendedQuoteAppendage EXCEPT !.oddLotQuoteSize = one] : one \in Sample(1) }
        \cup { [ZeroOddLotBidExtendedQuoteAppendage EXCEPT !.oddLotFinraMarketMakerId = one] : one \in Sample(4) }

(* A run of Odd Lot Bid Extended Quote Appendage, written one after another *)
RECURSIVE EncodeOddLotBidExtendedQuoteAppendageList(_)
EncodeOddLotBidExtendedQuoteAppendageList(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeOddLotBidExtendedQuoteAppendage(Head(messages)) \o EncodeOddLotBidExtendedQuoteAppendageList(Tail(messages))

(* As many Odd Lot Bid Extended Quote Appendage as the field that counts them says *)
RECURSIVE ReadOddLotBidExtendedQuoteAppendageList(_, _)
ReadOddLotBidExtendedQuoteAppendageList(bytes, count) ==
    IF count = 0
    THEN Ok(<< >>, bytes)
    ELSE LET one == DecodeOddLotBidExtendedQuoteAppendage(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadOddLotBidExtendedQuoteAppendageList(one.rest, count - 1)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Odd Lot Bid Extended Quote Appendage of each kind, for the lists that carry them *)
OneOddLotBidExtendedQuoteAppendage == { ZeroOddLotBidExtendedQuoteAppendage }

(***************************************************************************)
(* Odd Lot Offer Extended Quote Appendage: 14 bytes                        *)
(***************************************************************************)

OddLotOfferExtendedQuoteAppendage ==
    [ oddLotQuoteParticipantId : Sample(1),
      oddLotQuotePriceLong     : Sample(8),
      oddLotQuoteSize          : Sample(1),
      oddLotFinraMarketMakerId : Sample(4) ]

EncodeOddLotOfferExtendedQuoteAppendage(message) ==
    message.oddLotQuoteParticipantId
        \o message.oddLotQuotePriceLong
        \o message.oddLotQuoteSize
        \o message.oddLotFinraMarketMakerId

DecodeOddLotOfferExtendedQuoteAppendage(bytes) ==
    LET oddLotQuoteParticipantId == ReadBytes(bytes, 1) IN IF ~oddLotQuoteParticipantId.ok THEN Fail ELSE
    LET oddLotQuotePriceLong == ReadBytes(oddLotQuoteParticipantId.rest, 8) IN IF ~oddLotQuotePriceLong.ok THEN Fail ELSE
    LET oddLotQuoteSize == ReadBytes(oddLotQuotePriceLong.rest, 1) IN IF ~oddLotQuoteSize.ok THEN Fail ELSE
    LET oddLotFinraMarketMakerId == ReadBytes(oddLotQuoteSize.rest, 4) IN IF ~oddLotFinraMarketMakerId.ok THEN Fail ELSE
    Ok([ oddLotQuoteParticipantId |-> oddLotQuoteParticipantId.value,
         oddLotQuotePriceLong     |-> oddLotQuotePriceLong.value,
         oddLotQuoteSize          |-> oddLotQuoteSize.value,
         oddLotFinraMarketMakerId |-> oddLotFinraMarketMakerId.value ], oddLotFinraMarketMakerId.rest)

ZeroOddLotOfferExtendedQuoteAppendage ==
    [ oddLotQuoteParticipantId |-> [i \in 1 .. 1 |-> 0],
      oddLotQuotePriceLong     |-> [i \in 1 .. 8 |-> 0],
      oddLotQuoteSize          |-> [i \in 1 .. 1 |-> 0],
      oddLotFinraMarketMakerId |-> [i \in 1 .. 4 |-> 0] ]

(* Odd Lot Offer Extended Quote Appendage at zero, then each field in turn at the values it is checked at *)
CheckedOddLotOfferExtendedQuoteAppendage ==
    { ZeroOddLotOfferExtendedQuoteAppendage }
        \cup { [ZeroOddLotOfferExtendedQuoteAppendage EXCEPT !.oddLotQuoteParticipantId = one] : one \in Sample(1) }
        \cup { [ZeroOddLotOfferExtendedQuoteAppendage EXCEPT !.oddLotQuotePriceLong = one] : one \in Sample(8) }
        \cup { [ZeroOddLotOfferExtendedQuoteAppendage EXCEPT !.oddLotQuoteSize = one] : one \in Sample(1) }
        \cup { [ZeroOddLotOfferExtendedQuoteAppendage EXCEPT !.oddLotFinraMarketMakerId = one] : one \in Sample(4) }

(* A run of Odd Lot Offer Extended Quote Appendage, written one after another *)
RECURSIVE EncodeOddLotOfferExtendedQuoteAppendageList(_)
EncodeOddLotOfferExtendedQuoteAppendageList(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeOddLotOfferExtendedQuoteAppendage(Head(messages)) \o EncodeOddLotOfferExtendedQuoteAppendageList(Tail(messages))

(* As many Odd Lot Offer Extended Quote Appendage as the field that counts them says *)
RECURSIVE ReadOddLotOfferExtendedQuoteAppendageList(_, _)
ReadOddLotOfferExtendedQuoteAppendageList(bytes, count) ==
    IF count = 0
    THEN Ok(<< >>, bytes)
    ELSE LET one == DecodeOddLotOfferExtendedQuoteAppendage(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadOddLotOfferExtendedQuoteAppendageList(one.rest, count - 1)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Odd Lot Offer Extended Quote Appendage of each kind, for the lists that carry them *)
OneOddLotOfferExtendedQuoteAppendage == { ZeroOddLotOfferExtendedQuoteAppendage }

(***************************************************************************)
(* Best Odd Lot Bid Appendage: 14 bytes                                    *)
(***************************************************************************)

BestOddLotBidAppendage ==
    [ oddLotBestBidParticipantId      : Sample(1),
      oddLotBestBidQuotePrice         : Sample(8),
      oddLotBestBidQuoteSize          : Sample(1),
      oddLotFinraBestBidMarketMakerId : Sample(4) ]

EncodeBestOddLotBidAppendage(message) ==
    message.oddLotBestBidParticipantId
        \o message.oddLotBestBidQuotePrice
        \o message.oddLotBestBidQuoteSize
        \o message.oddLotFinraBestBidMarketMakerId

DecodeBestOddLotBidAppendage(bytes) ==
    LET oddLotBestBidParticipantId == ReadBytes(bytes, 1) IN IF ~oddLotBestBidParticipantId.ok THEN Fail ELSE
    LET oddLotBestBidQuotePrice == ReadBytes(oddLotBestBidParticipantId.rest, 8) IN IF ~oddLotBestBidQuotePrice.ok THEN Fail ELSE
    LET oddLotBestBidQuoteSize == ReadBytes(oddLotBestBidQuotePrice.rest, 1) IN IF ~oddLotBestBidQuoteSize.ok THEN Fail ELSE
    LET oddLotFinraBestBidMarketMakerId == ReadBytes(oddLotBestBidQuoteSize.rest, 4) IN IF ~oddLotFinraBestBidMarketMakerId.ok THEN Fail ELSE
    Ok([ oddLotBestBidParticipantId      |-> oddLotBestBidParticipantId.value,
         oddLotBestBidQuotePrice         |-> oddLotBestBidQuotePrice.value,
         oddLotBestBidQuoteSize          |-> oddLotBestBidQuoteSize.value,
         oddLotFinraBestBidMarketMakerId |-> oddLotFinraBestBidMarketMakerId.value ], oddLotFinraBestBidMarketMakerId.rest)

ZeroBestOddLotBidAppendage ==
    [ oddLotBestBidParticipantId      |-> [i \in 1 .. 1 |-> 0],
      oddLotBestBidQuotePrice         |-> [i \in 1 .. 8 |-> 0],
      oddLotBestBidQuoteSize          |-> [i \in 1 .. 1 |-> 0],
      oddLotFinraBestBidMarketMakerId |-> [i \in 1 .. 4 |-> 0] ]

(* Best Odd Lot Bid Appendage at zero, then each field in turn at the values it is checked at *)
CheckedBestOddLotBidAppendage ==
    { ZeroBestOddLotBidAppendage }
        \cup { [ZeroBestOddLotBidAppendage EXCEPT !.oddLotBestBidParticipantId = one] : one \in Sample(1) }
        \cup { [ZeroBestOddLotBidAppendage EXCEPT !.oddLotBestBidQuotePrice = one] : one \in Sample(8) }
        \cup { [ZeroBestOddLotBidAppendage EXCEPT !.oddLotBestBidQuoteSize = one] : one \in Sample(1) }
        \cup { [ZeroBestOddLotBidAppendage EXCEPT !.oddLotFinraBestBidMarketMakerId = one] : one \in Sample(4) }

(***************************************************************************)
(* Best Odd Lot Offer Appendage: 14 bytes                                  *)
(***************************************************************************)

BestOddLotOfferAppendage ==
    [ oddLotBestOfferParticipantId      : Sample(1),
      oddLotBestOfferQuotePrice         : Sample(8),
      oddLotBestOfferQuoteSize          : Sample(1),
      oddLotFinraBestOfferMarketMakerId : Sample(4) ]

EncodeBestOddLotOfferAppendage(message) ==
    message.oddLotBestOfferParticipantId
        \o message.oddLotBestOfferQuotePrice
        \o message.oddLotBestOfferQuoteSize
        \o message.oddLotFinraBestOfferMarketMakerId

DecodeBestOddLotOfferAppendage(bytes) ==
    LET oddLotBestOfferParticipantId == ReadBytes(bytes, 1) IN IF ~oddLotBestOfferParticipantId.ok THEN Fail ELSE
    LET oddLotBestOfferQuotePrice == ReadBytes(oddLotBestOfferParticipantId.rest, 8) IN IF ~oddLotBestOfferQuotePrice.ok THEN Fail ELSE
    LET oddLotBestOfferQuoteSize == ReadBytes(oddLotBestOfferQuotePrice.rest, 1) IN IF ~oddLotBestOfferQuoteSize.ok THEN Fail ELSE
    LET oddLotFinraBestOfferMarketMakerId == ReadBytes(oddLotBestOfferQuoteSize.rest, 4) IN IF ~oddLotFinraBestOfferMarketMakerId.ok THEN Fail ELSE
    Ok([ oddLotBestOfferParticipantId      |-> oddLotBestOfferParticipantId.value,
         oddLotBestOfferQuotePrice         |-> oddLotBestOfferQuotePrice.value,
         oddLotBestOfferQuoteSize          |-> oddLotBestOfferQuoteSize.value,
         oddLotFinraBestOfferMarketMakerId |-> oddLotFinraBestOfferMarketMakerId.value ], oddLotFinraBestOfferMarketMakerId.rest)

ZeroBestOddLotOfferAppendage ==
    [ oddLotBestOfferParticipantId      |-> [i \in 1 .. 1 |-> 0],
      oddLotBestOfferQuotePrice         |-> [i \in 1 .. 8 |-> 0],
      oddLotBestOfferQuoteSize          |-> [i \in 1 .. 1 |-> 0],
      oddLotFinraBestOfferMarketMakerId |-> [i \in 1 .. 4 |-> 0] ]

(* Best Odd Lot Offer Appendage at zero, then each field in turn at the values it is checked at *)
CheckedBestOddLotOfferAppendage ==
    { ZeroBestOddLotOfferAppendage }
        \cup { [ZeroBestOddLotOfferAppendage EXCEPT !.oddLotBestOfferParticipantId = one] : one \in Sample(1) }
        \cup { [ZeroBestOddLotOfferAppendage EXCEPT !.oddLotBestOfferQuotePrice = one] : one \in Sample(8) }
        \cup { [ZeroBestOddLotOfferAppendage EXCEPT !.oddLotBestOfferQuoteSize = one] : one \in Sample(1) }
        \cup { [ZeroBestOddLotOfferAppendage EXCEPT !.oddLotFinraBestOfferMarketMakerId = one] : one \in Sample(4) }

(***************************************************************************)
(* What Bolo Indicator decides is present                                  *)
(***************************************************************************)

BestOddLotBidAppendageCode == 77  \* "M"
BestOddLotOfferAppendageCode == 67  \* "C"
BoloIndicatorNoneCode == 0  \* 

BoloIndicatorChoice ==
    [ tag : {BestOddLotBidAppendageCode}, body : BestOddLotBidAppendage ]
        \cup [ tag : {BestOddLotOfferAppendageCode}, body : BestOddLotOfferAppendage ]
        \cup [ tag : {BoloIndicatorNoneCode}, body : {[empty |-> 0]} ]

EncodeBoloIndicatorChoice(message) ==
    CASE message.tag = BestOddLotBidAppendageCode -> EncodeBestOddLotBidAppendage(message.body)
      [] message.tag = BestOddLotOfferAppendageCode -> EncodeBestOddLotOfferAppendage(message.body)
      [] OTHER -> << >>

DecodeBoloIndicatorChoice(tag, bytes) ==
    LET read ==
            CASE tag = BestOddLotBidAppendageCode -> DecodeBestOddLotBidAppendage(bytes)
              [] tag = BestOddLotOfferAppendageCode -> DecodeBestOddLotOfferAppendage(bytes)
              [] OTHER -> Ok([empty |-> 0], bytes)
    IN  IF ~read.ok THEN Fail ELSE Ok([tag |-> tag, body |-> read.value], read.rest)

ZeroBoloIndicatorChoice == [tag |-> BestOddLotBidAppendageCode, body |-> ZeroBestOddLotBidAppendage]

(* Each Bolo Indicator in turn, at the values the message it names is checked at *)
CheckedBoloIndicatorChoice ==
    { [tag |-> BestOddLotBidAppendageCode, body |-> one] : one \in CheckedBestOddLotBidAppendage }
        \cup { [tag |-> BestOddLotOfferAppendageCode, body |-> one] : one \in CheckedBestOddLotOfferAppendage }
        \cup { [tag |-> BoloIndicatorNoneCode, body |-> [empty |-> 0]] }

(***************************************************************************)
(* Round Lot Short Quote Message                                           *)
(***************************************************************************)

RoundLotShortQuoteMessage ==
    [ participantId                     : Sample(1),
      timestamp1                        : Timestamp115,
      messageId                         : Sample(1),
      transactionId                     : Sample(4),
      participantReferenceNumber        : Sample(8),
      securitySymbol5                   : Sample(5),
      roundLotBidPriceShort             : Sample(2),
      roundLotBidSizeShort              : Sample(2),
      roundLotOfferPriceShort           : Sample(2),
      roundLotOfferSizeShort            : Sample(2),
      primaryListingMarketParticipantId : Sample(1),
      clearPriorOddLotQuotes            : Sample(1),
      nationalBboIndicatorChoice        : NationalBboIndicatorChoice4,
      oddLotBidExtendedQuoteAppendage   : SampleLists(OneOddLotBidExtendedQuoteAppendage),
      oddLotOfferExtendedQuoteAppendage : SampleLists(OneOddLotOfferExtendedQuoteAppendage),
      boloIndicatorChoice               : BoloIndicatorChoice ]

EncodeRoundLotShortQuoteMessage(message) ==
    message.participantId
        \o EncodeTimestamp115(message.timestamp1)
        \o message.messageId
        \o message.transactionId
        \o message.participantReferenceNumber
        \o message.securitySymbol5
        \o message.roundLotBidPriceShort
        \o message.roundLotBidSizeShort
        \o message.roundLotOfferPriceShort
        \o message.roundLotOfferSizeShort
        \o message.primaryListingMarketParticipantId
        \o EncodeUIntBE(message.nationalBboIndicatorChoice.tag, 1)
        \o EncodeUIntBE(message.boloIndicatorChoice.tag, 1)
        \o message.clearPriorOddLotQuotes
        \o EncodeUIntBE(Len(message.oddLotBidExtendedQuoteAppendage), 1)
        \o EncodeUIntBE(Len(message.oddLotOfferExtendedQuoteAppendage), 1)
        \o EncodeNationalBboIndicatorChoice4(message.nationalBboIndicatorChoice)
        \o EncodeOddLotBidExtendedQuoteAppendageList(message.oddLotBidExtendedQuoteAppendage)
        \o EncodeOddLotOfferExtendedQuoteAppendageList(message.oddLotOfferExtendedQuoteAppendage)
        \o EncodeBoloIndicatorChoice(message.boloIndicatorChoice)

DecodeRoundLotShortQuoteMessage(bytes) ==
    LET participantId == ReadBytes(bytes, 1) IN IF ~participantId.ok THEN Fail ELSE
    LET timestamp1 == DecodeTimestamp115(participantId.rest) IN IF ~timestamp1.ok THEN Fail ELSE
    LET messageId == ReadBytes(timestamp1.rest, 1) IN IF ~messageId.ok THEN Fail ELSE
    LET transactionId == ReadBytes(messageId.rest, 4) IN IF ~transactionId.ok THEN Fail ELSE
    LET participantReferenceNumber == ReadBytes(transactionId.rest, 8) IN IF ~participantReferenceNumber.ok THEN Fail ELSE
    LET securitySymbol5 == ReadBytes(participantReferenceNumber.rest, 5) IN IF ~securitySymbol5.ok THEN Fail ELSE
    LET roundLotBidPriceShort == ReadBytes(securitySymbol5.rest, 2) IN IF ~roundLotBidPriceShort.ok THEN Fail ELSE
    LET roundLotBidSizeShort == ReadBytes(roundLotBidPriceShort.rest, 2) IN IF ~roundLotBidSizeShort.ok THEN Fail ELSE
    LET roundLotOfferPriceShort == ReadBytes(roundLotBidSizeShort.rest, 2) IN IF ~roundLotOfferPriceShort.ok THEN Fail ELSE
    LET roundLotOfferSizeShort == ReadBytes(roundLotOfferPriceShort.rest, 2) IN IF ~roundLotOfferSizeShort.ok THEN Fail ELSE
    LET primaryListingMarketParticipantId == ReadBytes(roundLotOfferSizeShort.rest, 1) IN IF ~primaryListingMarketParticipantId.ok THEN Fail ELSE
    LET nationalBboIndicator == ReadUIntBE(primaryListingMarketParticipantId.rest, 1) IN IF ~nationalBboIndicator.ok THEN Fail ELSE
    LET boloIndicator == ReadUIntBE(nationalBboIndicator.rest, 1) IN IF ~boloIndicator.ok THEN Fail ELSE
    LET clearPriorOddLotQuotes == ReadBytes(boloIndicator.rest, 1) IN IF ~clearPriorOddLotQuotes.ok THEN Fail ELSE
    LET countOfOddLotBidAppendages == ReadUIntBE(clearPriorOddLotQuotes.rest, 1) IN IF ~countOfOddLotBidAppendages.ok THEN Fail ELSE
    LET countOfOddLotOfferAppendages == ReadUIntBE(countOfOddLotBidAppendages.rest, 1) IN IF ~countOfOddLotOfferAppendages.ok THEN Fail ELSE
    LET nationalBboIndicatorChoice == DecodeNationalBboIndicatorChoice4(nationalBboIndicator.value, countOfOddLotOfferAppendages.rest) IN IF ~nationalBboIndicatorChoice.ok THEN Fail ELSE
    LET oddLotBidExtendedQuoteAppendage == ReadOddLotBidExtendedQuoteAppendageList(nationalBboIndicatorChoice.rest, countOfOddLotBidAppendages.value) IN IF ~oddLotBidExtendedQuoteAppendage.ok THEN Fail ELSE
    LET oddLotOfferExtendedQuoteAppendage == ReadOddLotOfferExtendedQuoteAppendageList(oddLotBidExtendedQuoteAppendage.rest, countOfOddLotOfferAppendages.value) IN IF ~oddLotOfferExtendedQuoteAppendage.ok THEN Fail ELSE
    LET boloIndicatorChoice == DecodeBoloIndicatorChoice(boloIndicator.value, oddLotOfferExtendedQuoteAppendage.rest) IN IF ~boloIndicatorChoice.ok THEN Fail ELSE
    Ok([ participantId                     |-> participantId.value,
         timestamp1                        |-> timestamp1.value,
         messageId                         |-> messageId.value,
         transactionId                     |-> transactionId.value,
         participantReferenceNumber        |-> participantReferenceNumber.value,
         securitySymbol5                   |-> securitySymbol5.value,
         roundLotBidPriceShort             |-> roundLotBidPriceShort.value,
         roundLotBidSizeShort              |-> roundLotBidSizeShort.value,
         roundLotOfferPriceShort           |-> roundLotOfferPriceShort.value,
         roundLotOfferSizeShort            |-> roundLotOfferSizeShort.value,
         primaryListingMarketParticipantId |-> primaryListingMarketParticipantId.value,
         clearPriorOddLotQuotes            |-> clearPriorOddLotQuotes.value,
         nationalBboIndicatorChoice        |-> nationalBboIndicatorChoice.value,
         oddLotBidExtendedQuoteAppendage   |-> oddLotBidExtendedQuoteAppendage.value,
         oddLotOfferExtendedQuoteAppendage |-> oddLotOfferExtendedQuoteAppendage.value,
         boloIndicatorChoice               |-> boloIndicatorChoice.value ], boloIndicatorChoice.rest)

ZeroRoundLotShortQuoteMessage ==
    [ participantId                     |-> [i \in 1 .. 1 |-> 0],
      timestamp1                        |-> ZeroTimestamp115,
      messageId                         |-> [i \in 1 .. 1 |-> 0],
      transactionId                     |-> [i \in 1 .. 4 |-> 0],
      participantReferenceNumber        |-> [i \in 1 .. 8 |-> 0],
      securitySymbol5                   |-> [i \in 1 .. 5 |-> 0],
      roundLotBidPriceShort             |-> [i \in 1 .. 2 |-> 0],
      roundLotBidSizeShort              |-> [i \in 1 .. 2 |-> 0],
      roundLotOfferPriceShort           |-> [i \in 1 .. 2 |-> 0],
      roundLotOfferSizeShort            |-> [i \in 1 .. 2 |-> 0],
      primaryListingMarketParticipantId |-> [i \in 1 .. 1 |-> 0],
      clearPriorOddLotQuotes            |-> [i \in 1 .. 1 |-> 0],
      nationalBboIndicatorChoice        |-> ZeroNationalBboIndicatorChoice4,
      oddLotBidExtendedQuoteAppendage   |-> << >>,
      oddLotOfferExtendedQuoteAppendage |-> << >>,
      boloIndicatorChoice               |-> ZeroBoloIndicatorChoice ]

(* Round Lot Short Quote Message at zero, then each field in turn at the values it is checked at *)
CheckedRoundLotShortQuoteMessage ==
    { ZeroRoundLotShortQuoteMessage }
        \cup { [ZeroRoundLotShortQuoteMessage EXCEPT !.participantId = one] : one \in Sample(1) }
        \cup { [ZeroRoundLotShortQuoteMessage EXCEPT !.timestamp1 = one] : one \in CheckedTimestamp115 }
        \cup { [ZeroRoundLotShortQuoteMessage EXCEPT !.messageId = one] : one \in Sample(1) }
        \cup { [ZeroRoundLotShortQuoteMessage EXCEPT !.transactionId = one] : one \in Sample(4) }
        \cup { [ZeroRoundLotShortQuoteMessage EXCEPT !.participantReferenceNumber = one] : one \in Sample(8) }
        \cup { [ZeroRoundLotShortQuoteMessage EXCEPT !.securitySymbol5 = one] : one \in Sample(5) }
        \cup { [ZeroRoundLotShortQuoteMessage EXCEPT !.roundLotBidPriceShort = one] : one \in Sample(2) }
        \cup { [ZeroRoundLotShortQuoteMessage EXCEPT !.roundLotBidSizeShort = one] : one \in Sample(2) }
        \cup { [ZeroRoundLotShortQuoteMessage EXCEPT !.roundLotOfferPriceShort = one] : one \in Sample(2) }
        \cup { [ZeroRoundLotShortQuoteMessage EXCEPT !.roundLotOfferSizeShort = one] : one \in Sample(2) }
        \cup { [ZeroRoundLotShortQuoteMessage EXCEPT !.primaryListingMarketParticipantId = one] : one \in Sample(1) }
        \cup { [ZeroRoundLotShortQuoteMessage EXCEPT !.clearPriorOddLotQuotes = one] : one \in Sample(1) }
        \cup { [ZeroRoundLotShortQuoteMessage EXCEPT !.nationalBboIndicatorChoice = one] : one \in CheckedNationalBboIndicatorChoice4 }
        \cup { [ZeroRoundLotShortQuoteMessage EXCEPT !.oddLotBidExtendedQuoteAppendage = one] : one \in SampleLists(OneOddLotBidExtendedQuoteAppendage) }
        \cup { [ZeroRoundLotShortQuoteMessage EXCEPT !.oddLotOfferExtendedQuoteAppendage = one] : one \in SampleLists(OneOddLotOfferExtendedQuoteAppendage) }
        \cup { [ZeroRoundLotShortQuoteMessage EXCEPT !.boloIndicatorChoice = one] : one \in CheckedBoloIndicatorChoice }

(***************************************************************************)
(* Timestamp 1: 8 bytes                                                    *)
(***************************************************************************)

Timestamp116 ==
    [ seconds     : Sample(4),
      nanoseconds : Sample(4) ]

EncodeTimestamp116(message) ==
    message.seconds
        \o message.nanoseconds

DecodeTimestamp116(bytes) ==
    LET seconds == ReadBytes(bytes, 4) IN IF ~seconds.ok THEN Fail ELSE
    LET nanoseconds == ReadBytes(seconds.rest, 4) IN IF ~nanoseconds.ok THEN Fail ELSE
    Ok([ seconds     |-> seconds.value,
         nanoseconds |-> nanoseconds.value ], nanoseconds.rest)

ZeroTimestamp116 ==
    [ seconds     |-> [i \in 1 .. 4 |-> 0],
      nanoseconds |-> [i \in 1 .. 4 |-> 0] ]

(* Timestamp 1 at zero, then each field in turn at the values it is checked at *)
CheckedTimestamp116 ==
    { ZeroTimestamp116 }
        \cup { [ZeroTimestamp116 EXCEPT !.seconds = one] : one \in Sample(4) }
        \cup { [ZeroTimestamp116 EXCEPT !.nanoseconds = one] : one \in Sample(4) }

(***************************************************************************)
(* Timestamp 2: 8 bytes                                                    *)
(***************************************************************************)

Timestamp23 ==
    [ seconds     : Sample(4),
      nanoseconds : Sample(4) ]

EncodeTimestamp23(message) ==
    message.seconds
        \o message.nanoseconds

DecodeTimestamp23(bytes) ==
    LET seconds == ReadBytes(bytes, 4) IN IF ~seconds.ok THEN Fail ELSE
    LET nanoseconds == ReadBytes(seconds.rest, 4) IN IF ~nanoseconds.ok THEN Fail ELSE
    Ok([ seconds     |-> seconds.value,
         nanoseconds |-> nanoseconds.value ], nanoseconds.rest)

ZeroTimestamp23 ==
    [ seconds     |-> [i \in 1 .. 4 |-> 0],
      nanoseconds |-> [i \in 1 .. 4 |-> 0] ]

(* Timestamp 2 at zero, then each field in turn at the values it is checked at *)
CheckedTimestamp23 ==
    { ZeroTimestamp23 }
        \cup { [ZeroTimestamp23 EXCEPT !.seconds = one] : one \in Sample(4) }
        \cup { [ZeroTimestamp23 EXCEPT !.nanoseconds = one] : one \in Sample(4) }

(***************************************************************************)
(* National Best Bid Long Appendage: 18 bytes                              *)
(***************************************************************************)

NationalBestBidLongAppendage5 ==
    [ bestBidParticipantId      : Sample(1),
      bestBidQuoteCondition     : Sample(1),
      bestBidPriceLong          : Sample(8),
      bestBidSizeLong           : Sample(4),
      finraBestBidMarketMakerId : Sample(4) ]

EncodeNationalBestBidLongAppendage5(message) ==
    message.bestBidParticipantId
        \o message.bestBidQuoteCondition
        \o message.bestBidPriceLong
        \o message.bestBidSizeLong
        \o message.finraBestBidMarketMakerId

DecodeNationalBestBidLongAppendage5(bytes) ==
    LET bestBidParticipantId == ReadBytes(bytes, 1) IN IF ~bestBidParticipantId.ok THEN Fail ELSE
    LET bestBidQuoteCondition == ReadBytes(bestBidParticipantId.rest, 1) IN IF ~bestBidQuoteCondition.ok THEN Fail ELSE
    LET bestBidPriceLong == ReadBytes(bestBidQuoteCondition.rest, 8) IN IF ~bestBidPriceLong.ok THEN Fail ELSE
    LET bestBidSizeLong == ReadBytes(bestBidPriceLong.rest, 4) IN IF ~bestBidSizeLong.ok THEN Fail ELSE
    LET finraBestBidMarketMakerId == ReadBytes(bestBidSizeLong.rest, 4) IN IF ~finraBestBidMarketMakerId.ok THEN Fail ELSE
    Ok([ bestBidParticipantId      |-> bestBidParticipantId.value,
         bestBidQuoteCondition     |-> bestBidQuoteCondition.value,
         bestBidPriceLong          |-> bestBidPriceLong.value,
         bestBidSizeLong           |-> bestBidSizeLong.value,
         finraBestBidMarketMakerId |-> finraBestBidMarketMakerId.value ], finraBestBidMarketMakerId.rest)

ZeroNationalBestBidLongAppendage5 ==
    [ bestBidParticipantId      |-> [i \in 1 .. 1 |-> 0],
      bestBidQuoteCondition     |-> [i \in 1 .. 1 |-> 0],
      bestBidPriceLong          |-> [i \in 1 .. 8 |-> 0],
      bestBidSizeLong           |-> [i \in 1 .. 4 |-> 0],
      finraBestBidMarketMakerId |-> [i \in 1 .. 4 |-> 0] ]

(* National Best Bid Long Appendage at zero, then each field in turn at the values it is checked at *)
CheckedNationalBestBidLongAppendage5 ==
    { ZeroNationalBestBidLongAppendage5 }
        \cup { [ZeroNationalBestBidLongAppendage5 EXCEPT !.bestBidParticipantId = one] : one \in Sample(1) }
        \cup { [ZeroNationalBestBidLongAppendage5 EXCEPT !.bestBidQuoteCondition = one] : one \in Sample(1) }
        \cup { [ZeroNationalBestBidLongAppendage5 EXCEPT !.bestBidPriceLong = one] : one \in Sample(8) }
        \cup { [ZeroNationalBestBidLongAppendage5 EXCEPT !.bestBidSizeLong = one] : one \in Sample(4) }
        \cup { [ZeroNationalBestBidLongAppendage5 EXCEPT !.finraBestBidMarketMakerId = one] : one \in Sample(4) }

(***************************************************************************)
(* National Best Offer Long Appendage: 18 bytes                            *)
(***************************************************************************)

NationalBestOfferLongAppendage5 ==
    [ bestOfferParticipantId      : Sample(1),
      bestOfferQuoteCondition     : Sample(1),
      bestOfferPriceLong          : Sample(8),
      bestOfferSizeLong           : Sample(4),
      finraBestOfferMarketMakerId : Sample(4) ]

EncodeNationalBestOfferLongAppendage5(message) ==
    message.bestOfferParticipantId
        \o message.bestOfferQuoteCondition
        \o message.bestOfferPriceLong
        \o message.bestOfferSizeLong
        \o message.finraBestOfferMarketMakerId

DecodeNationalBestOfferLongAppendage5(bytes) ==
    LET bestOfferParticipantId == ReadBytes(bytes, 1) IN IF ~bestOfferParticipantId.ok THEN Fail ELSE
    LET bestOfferQuoteCondition == ReadBytes(bestOfferParticipantId.rest, 1) IN IF ~bestOfferQuoteCondition.ok THEN Fail ELSE
    LET bestOfferPriceLong == ReadBytes(bestOfferQuoteCondition.rest, 8) IN IF ~bestOfferPriceLong.ok THEN Fail ELSE
    LET bestOfferSizeLong == ReadBytes(bestOfferPriceLong.rest, 4) IN IF ~bestOfferSizeLong.ok THEN Fail ELSE
    LET finraBestOfferMarketMakerId == ReadBytes(bestOfferSizeLong.rest, 4) IN IF ~finraBestOfferMarketMakerId.ok THEN Fail ELSE
    Ok([ bestOfferParticipantId      |-> bestOfferParticipantId.value,
         bestOfferQuoteCondition     |-> bestOfferQuoteCondition.value,
         bestOfferPriceLong          |-> bestOfferPriceLong.value,
         bestOfferSizeLong           |-> bestOfferSizeLong.value,
         finraBestOfferMarketMakerId |-> finraBestOfferMarketMakerId.value ], finraBestOfferMarketMakerId.rest)

ZeroNationalBestOfferLongAppendage5 ==
    [ bestOfferParticipantId      |-> [i \in 1 .. 1 |-> 0],
      bestOfferQuoteCondition     |-> [i \in 1 .. 1 |-> 0],
      bestOfferPriceLong          |-> [i \in 1 .. 8 |-> 0],
      bestOfferSizeLong           |-> [i \in 1 .. 4 |-> 0],
      finraBestOfferMarketMakerId |-> [i \in 1 .. 4 |-> 0] ]

(* National Best Offer Long Appendage at zero, then each field in turn at the values it is checked at *)
CheckedNationalBestOfferLongAppendage5 ==
    { ZeroNationalBestOfferLongAppendage5 }
        \cup { [ZeroNationalBestOfferLongAppendage5 EXCEPT !.bestOfferParticipantId = one] : one \in Sample(1) }
        \cup { [ZeroNationalBestOfferLongAppendage5 EXCEPT !.bestOfferQuoteCondition = one] : one \in Sample(1) }
        \cup { [ZeroNationalBestOfferLongAppendage5 EXCEPT !.bestOfferPriceLong = one] : one \in Sample(8) }
        \cup { [ZeroNationalBestOfferLongAppendage5 EXCEPT !.bestOfferSizeLong = one] : one \in Sample(4) }
        \cup { [ZeroNationalBestOfferLongAppendage5 EXCEPT !.finraBestOfferMarketMakerId = one] : one \in Sample(4) }

(***************************************************************************)
(* National Best Bid And Offer Long Appendage: 36 bytes                    *)
(***************************************************************************)

NationalBestBidAndOfferLongAppendage5 ==
    [ bestBidParticipantId        : Sample(1),
      bestBidQuoteCondition       : Sample(1),
      bestBidPriceLong            : Sample(8),
      bestBidSizeLong             : Sample(4),
      finraBestBidMarketMakerId   : Sample(4),
      bestOfferParticipantId      : Sample(1),
      bestOfferQuoteCondition     : Sample(1),
      bestOfferPriceLong          : Sample(8),
      bestOfferSizeLong           : Sample(4),
      finraBestOfferMarketMakerId : Sample(4) ]

EncodeNationalBestBidAndOfferLongAppendage5(message) ==
    message.bestBidParticipantId
        \o message.bestBidQuoteCondition
        \o message.bestBidPriceLong
        \o message.bestBidSizeLong
        \o message.finraBestBidMarketMakerId
        \o message.bestOfferParticipantId
        \o message.bestOfferQuoteCondition
        \o message.bestOfferPriceLong
        \o message.bestOfferSizeLong
        \o message.finraBestOfferMarketMakerId

DecodeNationalBestBidAndOfferLongAppendage5(bytes) ==
    LET bestBidParticipantId == ReadBytes(bytes, 1) IN IF ~bestBidParticipantId.ok THEN Fail ELSE
    LET bestBidQuoteCondition == ReadBytes(bestBidParticipantId.rest, 1) IN IF ~bestBidQuoteCondition.ok THEN Fail ELSE
    LET bestBidPriceLong == ReadBytes(bestBidQuoteCondition.rest, 8) IN IF ~bestBidPriceLong.ok THEN Fail ELSE
    LET bestBidSizeLong == ReadBytes(bestBidPriceLong.rest, 4) IN IF ~bestBidSizeLong.ok THEN Fail ELSE
    LET finraBestBidMarketMakerId == ReadBytes(bestBidSizeLong.rest, 4) IN IF ~finraBestBidMarketMakerId.ok THEN Fail ELSE
    LET bestOfferParticipantId == ReadBytes(finraBestBidMarketMakerId.rest, 1) IN IF ~bestOfferParticipantId.ok THEN Fail ELSE
    LET bestOfferQuoteCondition == ReadBytes(bestOfferParticipantId.rest, 1) IN IF ~bestOfferQuoteCondition.ok THEN Fail ELSE
    LET bestOfferPriceLong == ReadBytes(bestOfferQuoteCondition.rest, 8) IN IF ~bestOfferPriceLong.ok THEN Fail ELSE
    LET bestOfferSizeLong == ReadBytes(bestOfferPriceLong.rest, 4) IN IF ~bestOfferSizeLong.ok THEN Fail ELSE
    LET finraBestOfferMarketMakerId == ReadBytes(bestOfferSizeLong.rest, 4) IN IF ~finraBestOfferMarketMakerId.ok THEN Fail ELSE
    Ok([ bestBidParticipantId        |-> bestBidParticipantId.value,
         bestBidQuoteCondition       |-> bestBidQuoteCondition.value,
         bestBidPriceLong            |-> bestBidPriceLong.value,
         bestBidSizeLong             |-> bestBidSizeLong.value,
         finraBestBidMarketMakerId   |-> finraBestBidMarketMakerId.value,
         bestOfferParticipantId      |-> bestOfferParticipantId.value,
         bestOfferQuoteCondition     |-> bestOfferQuoteCondition.value,
         bestOfferPriceLong          |-> bestOfferPriceLong.value,
         bestOfferSizeLong           |-> bestOfferSizeLong.value,
         finraBestOfferMarketMakerId |-> finraBestOfferMarketMakerId.value ], finraBestOfferMarketMakerId.rest)

ZeroNationalBestBidAndOfferLongAppendage5 ==
    [ bestBidParticipantId        |-> [i \in 1 .. 1 |-> 0],
      bestBidQuoteCondition       |-> [i \in 1 .. 1 |-> 0],
      bestBidPriceLong            |-> [i \in 1 .. 8 |-> 0],
      bestBidSizeLong             |-> [i \in 1 .. 4 |-> 0],
      finraBestBidMarketMakerId   |-> [i \in 1 .. 4 |-> 0],
      bestOfferParticipantId      |-> [i \in 1 .. 1 |-> 0],
      bestOfferQuoteCondition     |-> [i \in 1 .. 1 |-> 0],
      bestOfferPriceLong          |-> [i \in 1 .. 8 |-> 0],
      bestOfferSizeLong           |-> [i \in 1 .. 4 |-> 0],
      finraBestOfferMarketMakerId |-> [i \in 1 .. 4 |-> 0] ]

(* National Best Bid And Offer Long Appendage at zero, then each field in turn at the values it is checked at *)
CheckedNationalBestBidAndOfferLongAppendage5 ==
    { ZeroNationalBestBidAndOfferLongAppendage5 }
        \cup { [ZeroNationalBestBidAndOfferLongAppendage5 EXCEPT !.bestBidParticipantId = one] : one \in Sample(1) }
        \cup { [ZeroNationalBestBidAndOfferLongAppendage5 EXCEPT !.bestBidQuoteCondition = one] : one \in Sample(1) }
        \cup { [ZeroNationalBestBidAndOfferLongAppendage5 EXCEPT !.bestBidPriceLong = one] : one \in Sample(8) }
        \cup { [ZeroNationalBestBidAndOfferLongAppendage5 EXCEPT !.bestBidSizeLong = one] : one \in Sample(4) }
        \cup { [ZeroNationalBestBidAndOfferLongAppendage5 EXCEPT !.finraBestBidMarketMakerId = one] : one \in Sample(4) }
        \cup { [ZeroNationalBestBidAndOfferLongAppendage5 EXCEPT !.bestOfferParticipantId = one] : one \in Sample(1) }
        \cup { [ZeroNationalBestBidAndOfferLongAppendage5 EXCEPT !.bestOfferQuoteCondition = one] : one \in Sample(1) }
        \cup { [ZeroNationalBestBidAndOfferLongAppendage5 EXCEPT !.bestOfferPriceLong = one] : one \in Sample(8) }
        \cup { [ZeroNationalBestBidAndOfferLongAppendage5 EXCEPT !.bestOfferSizeLong = one] : one \in Sample(4) }
        \cup { [ZeroNationalBestBidAndOfferLongAppendage5 EXCEPT !.finraBestOfferMarketMakerId = one] : one \in Sample(4) }

(***************************************************************************)
(* National Best Bid Short Appendage: 5 bytes                              *)
(***************************************************************************)

NationalBestBidShortAppendage5 ==
    [ bestBidParticipantId : Sample(1),
      bestBidPriceShort    : Sample(2),
      bestBidSizeShort     : Sample(2) ]

EncodeNationalBestBidShortAppendage5(message) ==
    message.bestBidParticipantId
        \o message.bestBidPriceShort
        \o message.bestBidSizeShort

DecodeNationalBestBidShortAppendage5(bytes) ==
    LET bestBidParticipantId == ReadBytes(bytes, 1) IN IF ~bestBidParticipantId.ok THEN Fail ELSE
    LET bestBidPriceShort == ReadBytes(bestBidParticipantId.rest, 2) IN IF ~bestBidPriceShort.ok THEN Fail ELSE
    LET bestBidSizeShort == ReadBytes(bestBidPriceShort.rest, 2) IN IF ~bestBidSizeShort.ok THEN Fail ELSE
    Ok([ bestBidParticipantId |-> bestBidParticipantId.value,
         bestBidPriceShort    |-> bestBidPriceShort.value,
         bestBidSizeShort     |-> bestBidSizeShort.value ], bestBidSizeShort.rest)

ZeroNationalBestBidShortAppendage5 ==
    [ bestBidParticipantId |-> [i \in 1 .. 1 |-> 0],
      bestBidPriceShort    |-> [i \in 1 .. 2 |-> 0],
      bestBidSizeShort     |-> [i \in 1 .. 2 |-> 0] ]

(* National Best Bid Short Appendage at zero, then each field in turn at the values it is checked at *)
CheckedNationalBestBidShortAppendage5 ==
    { ZeroNationalBestBidShortAppendage5 }
        \cup { [ZeroNationalBestBidShortAppendage5 EXCEPT !.bestBidParticipantId = one] : one \in Sample(1) }
        \cup { [ZeroNationalBestBidShortAppendage5 EXCEPT !.bestBidPriceShort = one] : one \in Sample(2) }
        \cup { [ZeroNationalBestBidShortAppendage5 EXCEPT !.bestBidSizeShort = one] : one \in Sample(2) }

(***************************************************************************)
(* National Best Offer Short Appendage: 5 bytes                            *)
(***************************************************************************)

NationalBestOfferShortAppendage5 ==
    [ bestOfferParticipantId : Sample(1),
      bestOfferPriceShort    : Sample(2),
      bestOfferSizeShort     : Sample(2) ]

EncodeNationalBestOfferShortAppendage5(message) ==
    message.bestOfferParticipantId
        \o message.bestOfferPriceShort
        \o message.bestOfferSizeShort

DecodeNationalBestOfferShortAppendage5(bytes) ==
    LET bestOfferParticipantId == ReadBytes(bytes, 1) IN IF ~bestOfferParticipantId.ok THEN Fail ELSE
    LET bestOfferPriceShort == ReadBytes(bestOfferParticipantId.rest, 2) IN IF ~bestOfferPriceShort.ok THEN Fail ELSE
    LET bestOfferSizeShort == ReadBytes(bestOfferPriceShort.rest, 2) IN IF ~bestOfferSizeShort.ok THEN Fail ELSE
    Ok([ bestOfferParticipantId |-> bestOfferParticipantId.value,
         bestOfferPriceShort    |-> bestOfferPriceShort.value,
         bestOfferSizeShort     |-> bestOfferSizeShort.value ], bestOfferSizeShort.rest)

ZeroNationalBestOfferShortAppendage5 ==
    [ bestOfferParticipantId |-> [i \in 1 .. 1 |-> 0],
      bestOfferPriceShort    |-> [i \in 1 .. 2 |-> 0],
      bestOfferSizeShort     |-> [i \in 1 .. 2 |-> 0] ]

(* National Best Offer Short Appendage at zero, then each field in turn at the values it is checked at *)
CheckedNationalBestOfferShortAppendage5 ==
    { ZeroNationalBestOfferShortAppendage5 }
        \cup { [ZeroNationalBestOfferShortAppendage5 EXCEPT !.bestOfferParticipantId = one] : one \in Sample(1) }
        \cup { [ZeroNationalBestOfferShortAppendage5 EXCEPT !.bestOfferPriceShort = one] : one \in Sample(2) }
        \cup { [ZeroNationalBestOfferShortAppendage5 EXCEPT !.bestOfferSizeShort = one] : one \in Sample(2) }

(***************************************************************************)
(* National Best Bid And Offer Short Appendage: 10 bytes                   *)
(***************************************************************************)

NationalBestBidAndOfferShortAppendage5 ==
    [ bestBidParticipantId   : Sample(1),
      bestBidPriceShort      : Sample(2),
      bestBidSizeShort       : Sample(2),
      bestOfferParticipantId : Sample(1),
      bestOfferPriceShort    : Sample(2),
      bestOfferSizeShort     : Sample(2) ]

EncodeNationalBestBidAndOfferShortAppendage5(message) ==
    message.bestBidParticipantId
        \o message.bestBidPriceShort
        \o message.bestBidSizeShort
        \o message.bestOfferParticipantId
        \o message.bestOfferPriceShort
        \o message.bestOfferSizeShort

DecodeNationalBestBidAndOfferShortAppendage5(bytes) ==
    LET bestBidParticipantId == ReadBytes(bytes, 1) IN IF ~bestBidParticipantId.ok THEN Fail ELSE
    LET bestBidPriceShort == ReadBytes(bestBidParticipantId.rest, 2) IN IF ~bestBidPriceShort.ok THEN Fail ELSE
    LET bestBidSizeShort == ReadBytes(bestBidPriceShort.rest, 2) IN IF ~bestBidSizeShort.ok THEN Fail ELSE
    LET bestOfferParticipantId == ReadBytes(bestBidSizeShort.rest, 1) IN IF ~bestOfferParticipantId.ok THEN Fail ELSE
    LET bestOfferPriceShort == ReadBytes(bestOfferParticipantId.rest, 2) IN IF ~bestOfferPriceShort.ok THEN Fail ELSE
    LET bestOfferSizeShort == ReadBytes(bestOfferPriceShort.rest, 2) IN IF ~bestOfferSizeShort.ok THEN Fail ELSE
    Ok([ bestBidParticipantId   |-> bestBidParticipantId.value,
         bestBidPriceShort      |-> bestBidPriceShort.value,
         bestBidSizeShort       |-> bestBidSizeShort.value,
         bestOfferParticipantId |-> bestOfferParticipantId.value,
         bestOfferPriceShort    |-> bestOfferPriceShort.value,
         bestOfferSizeShort     |-> bestOfferSizeShort.value ], bestOfferSizeShort.rest)

ZeroNationalBestBidAndOfferShortAppendage5 ==
    [ bestBidParticipantId   |-> [i \in 1 .. 1 |-> 0],
      bestBidPriceShort      |-> [i \in 1 .. 2 |-> 0],
      bestBidSizeShort       |-> [i \in 1 .. 2 |-> 0],
      bestOfferParticipantId |-> [i \in 1 .. 1 |-> 0],
      bestOfferPriceShort    |-> [i \in 1 .. 2 |-> 0],
      bestOfferSizeShort     |-> [i \in 1 .. 2 |-> 0] ]

(* National Best Bid And Offer Short Appendage at zero, then each field in turn at the values it is checked at *)
CheckedNationalBestBidAndOfferShortAppendage5 ==
    { ZeroNationalBestBidAndOfferShortAppendage5 }
        \cup { [ZeroNationalBestBidAndOfferShortAppendage5 EXCEPT !.bestBidParticipantId = one] : one \in Sample(1) }
        \cup { [ZeroNationalBestBidAndOfferShortAppendage5 EXCEPT !.bestBidPriceShort = one] : one \in Sample(2) }
        \cup { [ZeroNationalBestBidAndOfferShortAppendage5 EXCEPT !.bestBidSizeShort = one] : one \in Sample(2) }
        \cup { [ZeroNationalBestBidAndOfferShortAppendage5 EXCEPT !.bestOfferParticipantId = one] : one \in Sample(1) }
        \cup { [ZeroNationalBestBidAndOfferShortAppendage5 EXCEPT !.bestOfferPriceShort = one] : one \in Sample(2) }
        \cup { [ZeroNationalBestBidAndOfferShortAppendage5 EXCEPT !.bestOfferSizeShort = one] : one \in Sample(2) }

(***************************************************************************)
(* What National Bbo Indicator decides is present                          *)
(***************************************************************************)

NationalBestBidLongAppendageCode5 == 81  \* "Q"
NationalBestOfferLongAppendageCode5 == 68  \* "D"
NationalBestBidAndOfferLongAppendageCode5 == 85  \* "U"
NationalBestBidShortAppendageCode5 == 80  \* "P"
NationalBestOfferShortAppendageCode5 == 67  \* "C"
NationalBestBidAndOfferShortAppendageCode5 == 84  \* "T"
NationalBboIndicatorNoneCode5 == 0  \* 

NationalBboIndicatorChoice5 ==
    [ tag : {NationalBestBidLongAppendageCode5}, body : NationalBestBidLongAppendage5 ]
        \cup [ tag : {NationalBestOfferLongAppendageCode5}, body : NationalBestOfferLongAppendage5 ]
        \cup [ tag : {NationalBestBidAndOfferLongAppendageCode5}, body : NationalBestBidAndOfferLongAppendage5 ]
        \cup [ tag : {NationalBestBidShortAppendageCode5}, body : NationalBestBidShortAppendage5 ]
        \cup [ tag : {NationalBestOfferShortAppendageCode5}, body : NationalBestOfferShortAppendage5 ]
        \cup [ tag : {NationalBestBidAndOfferShortAppendageCode5}, body : NationalBestBidAndOfferShortAppendage5 ]
        \cup [ tag : {NationalBboIndicatorNoneCode5}, body : {[empty |-> 0]} ]

EncodeNationalBboIndicatorChoice5(message) ==
    CASE message.tag = NationalBestBidLongAppendageCode5 -> EncodeNationalBestBidLongAppendage5(message.body)
      [] message.tag = NationalBestOfferLongAppendageCode5 -> EncodeNationalBestOfferLongAppendage5(message.body)
      [] message.tag = NationalBestBidAndOfferLongAppendageCode5 -> EncodeNationalBestBidAndOfferLongAppendage5(message.body)
      [] message.tag = NationalBestBidShortAppendageCode5 -> EncodeNationalBestBidShortAppendage5(message.body)
      [] message.tag = NationalBestOfferShortAppendageCode5 -> EncodeNationalBestOfferShortAppendage5(message.body)
      [] message.tag = NationalBestBidAndOfferShortAppendageCode5 -> EncodeNationalBestBidAndOfferShortAppendage5(message.body)
      [] OTHER -> << >>

DecodeNationalBboIndicatorChoice5(tag, bytes) ==
    LET read ==
            CASE tag = NationalBestBidLongAppendageCode5 -> DecodeNationalBestBidLongAppendage5(bytes)
              [] tag = NationalBestOfferLongAppendageCode5 -> DecodeNationalBestOfferLongAppendage5(bytes)
              [] tag = NationalBestBidAndOfferLongAppendageCode5 -> DecodeNationalBestBidAndOfferLongAppendage5(bytes)
              [] tag = NationalBestBidShortAppendageCode5 -> DecodeNationalBestBidShortAppendage5(bytes)
              [] tag = NationalBestOfferShortAppendageCode5 -> DecodeNationalBestOfferShortAppendage5(bytes)
              [] tag = NationalBestBidAndOfferShortAppendageCode5 -> DecodeNationalBestBidAndOfferShortAppendage5(bytes)
              [] OTHER -> Ok([empty |-> 0], bytes)
    IN  IF ~read.ok THEN Fail ELSE Ok([tag |-> tag, body |-> read.value], read.rest)

ZeroNationalBboIndicatorChoice5 == [tag |-> NationalBestBidLongAppendageCode5, body |-> ZeroNationalBestBidLongAppendage5]

(* Each National Bbo Indicator in turn, at the values the message it names is checked at *)
CheckedNationalBboIndicatorChoice5 ==
    { [tag |-> NationalBestBidLongAppendageCode5, body |-> one] : one \in CheckedNationalBestBidLongAppendage5 }
        \cup { [tag |-> NationalBestOfferLongAppendageCode5, body |-> one] : one \in CheckedNationalBestOfferLongAppendage5 }
        \cup { [tag |-> NationalBestBidAndOfferLongAppendageCode5, body |-> one] : one \in CheckedNationalBestBidAndOfferLongAppendage5 }
        \cup { [tag |-> NationalBestBidShortAppendageCode5, body |-> one] : one \in CheckedNationalBestBidShortAppendage5 }
        \cup { [tag |-> NationalBestOfferShortAppendageCode5, body |-> one] : one \in CheckedNationalBestOfferShortAppendage5 }
        \cup { [tag |-> NationalBestBidAndOfferShortAppendageCode5, body |-> one] : one \in CheckedNationalBestBidAndOfferShortAppendage5 }
        \cup { [tag |-> NationalBboIndicatorNoneCode5, body |-> [empty |-> 0]] }

(***************************************************************************)
(* Odd Lot Bid Extended Quote Appendage: 14 bytes                          *)
(***************************************************************************)

OddLotBidExtendedQuoteAppendage2 ==
    [ oddLotQuoteParticipantId : Sample(1),
      oddLotQuotePriceLong     : Sample(8),
      oddLotQuoteSize          : Sample(1),
      oddLotFinraMarketMakerId : Sample(4) ]

EncodeOddLotBidExtendedQuoteAppendage2(message) ==
    message.oddLotQuoteParticipantId
        \o message.oddLotQuotePriceLong
        \o message.oddLotQuoteSize
        \o message.oddLotFinraMarketMakerId

DecodeOddLotBidExtendedQuoteAppendage2(bytes) ==
    LET oddLotQuoteParticipantId == ReadBytes(bytes, 1) IN IF ~oddLotQuoteParticipantId.ok THEN Fail ELSE
    LET oddLotQuotePriceLong == ReadBytes(oddLotQuoteParticipantId.rest, 8) IN IF ~oddLotQuotePriceLong.ok THEN Fail ELSE
    LET oddLotQuoteSize == ReadBytes(oddLotQuotePriceLong.rest, 1) IN IF ~oddLotQuoteSize.ok THEN Fail ELSE
    LET oddLotFinraMarketMakerId == ReadBytes(oddLotQuoteSize.rest, 4) IN IF ~oddLotFinraMarketMakerId.ok THEN Fail ELSE
    Ok([ oddLotQuoteParticipantId |-> oddLotQuoteParticipantId.value,
         oddLotQuotePriceLong     |-> oddLotQuotePriceLong.value,
         oddLotQuoteSize          |-> oddLotQuoteSize.value,
         oddLotFinraMarketMakerId |-> oddLotFinraMarketMakerId.value ], oddLotFinraMarketMakerId.rest)

ZeroOddLotBidExtendedQuoteAppendage2 ==
    [ oddLotQuoteParticipantId |-> [i \in 1 .. 1 |-> 0],
      oddLotQuotePriceLong     |-> [i \in 1 .. 8 |-> 0],
      oddLotQuoteSize          |-> [i \in 1 .. 1 |-> 0],
      oddLotFinraMarketMakerId |-> [i \in 1 .. 4 |-> 0] ]

(* Odd Lot Bid Extended Quote Appendage at zero, then each field in turn at the values it is checked at *)
CheckedOddLotBidExtendedQuoteAppendage2 ==
    { ZeroOddLotBidExtendedQuoteAppendage2 }
        \cup { [ZeroOddLotBidExtendedQuoteAppendage2 EXCEPT !.oddLotQuoteParticipantId = one] : one \in Sample(1) }
        \cup { [ZeroOddLotBidExtendedQuoteAppendage2 EXCEPT !.oddLotQuotePriceLong = one] : one \in Sample(8) }
        \cup { [ZeroOddLotBidExtendedQuoteAppendage2 EXCEPT !.oddLotQuoteSize = one] : one \in Sample(1) }
        \cup { [ZeroOddLotBidExtendedQuoteAppendage2 EXCEPT !.oddLotFinraMarketMakerId = one] : one \in Sample(4) }

(* A run of Odd Lot Bid Extended Quote Appendage, written one after another *)
RECURSIVE EncodeOddLotBidExtendedQuoteAppendage2List(_)
EncodeOddLotBidExtendedQuoteAppendage2List(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeOddLotBidExtendedQuoteAppendage2(Head(messages)) \o EncodeOddLotBidExtendedQuoteAppendage2List(Tail(messages))

(* As many Odd Lot Bid Extended Quote Appendage as the field that counts them says *)
RECURSIVE ReadOddLotBidExtendedQuoteAppendage2List(_, _)
ReadOddLotBidExtendedQuoteAppendage2List(bytes, count) ==
    IF count = 0
    THEN Ok(<< >>, bytes)
    ELSE LET one == DecodeOddLotBidExtendedQuoteAppendage2(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadOddLotBidExtendedQuoteAppendage2List(one.rest, count - 1)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Odd Lot Bid Extended Quote Appendage of each kind, for the lists that carry them *)
OneOddLotBidExtendedQuoteAppendage2 == { ZeroOddLotBidExtendedQuoteAppendage2 }

(***************************************************************************)
(* Odd Lot Offer Extended Quote Appendage: 14 bytes                        *)
(***************************************************************************)

OddLotOfferExtendedQuoteAppendage2 ==
    [ oddLotQuoteParticipantId : Sample(1),
      oddLotQuotePriceLong     : Sample(8),
      oddLotQuoteSize          : Sample(1),
      oddLotFinraMarketMakerId : Sample(4) ]

EncodeOddLotOfferExtendedQuoteAppendage2(message) ==
    message.oddLotQuoteParticipantId
        \o message.oddLotQuotePriceLong
        \o message.oddLotQuoteSize
        \o message.oddLotFinraMarketMakerId

DecodeOddLotOfferExtendedQuoteAppendage2(bytes) ==
    LET oddLotQuoteParticipantId == ReadBytes(bytes, 1) IN IF ~oddLotQuoteParticipantId.ok THEN Fail ELSE
    LET oddLotQuotePriceLong == ReadBytes(oddLotQuoteParticipantId.rest, 8) IN IF ~oddLotQuotePriceLong.ok THEN Fail ELSE
    LET oddLotQuoteSize == ReadBytes(oddLotQuotePriceLong.rest, 1) IN IF ~oddLotQuoteSize.ok THEN Fail ELSE
    LET oddLotFinraMarketMakerId == ReadBytes(oddLotQuoteSize.rest, 4) IN IF ~oddLotFinraMarketMakerId.ok THEN Fail ELSE
    Ok([ oddLotQuoteParticipantId |-> oddLotQuoteParticipantId.value,
         oddLotQuotePriceLong     |-> oddLotQuotePriceLong.value,
         oddLotQuoteSize          |-> oddLotQuoteSize.value,
         oddLotFinraMarketMakerId |-> oddLotFinraMarketMakerId.value ], oddLotFinraMarketMakerId.rest)

ZeroOddLotOfferExtendedQuoteAppendage2 ==
    [ oddLotQuoteParticipantId |-> [i \in 1 .. 1 |-> 0],
      oddLotQuotePriceLong     |-> [i \in 1 .. 8 |-> 0],
      oddLotQuoteSize          |-> [i \in 1 .. 1 |-> 0],
      oddLotFinraMarketMakerId |-> [i \in 1 .. 4 |-> 0] ]

(* Odd Lot Offer Extended Quote Appendage at zero, then each field in turn at the values it is checked at *)
CheckedOddLotOfferExtendedQuoteAppendage2 ==
    { ZeroOddLotOfferExtendedQuoteAppendage2 }
        \cup { [ZeroOddLotOfferExtendedQuoteAppendage2 EXCEPT !.oddLotQuoteParticipantId = one] : one \in Sample(1) }
        \cup { [ZeroOddLotOfferExtendedQuoteAppendage2 EXCEPT !.oddLotQuotePriceLong = one] : one \in Sample(8) }
        \cup { [ZeroOddLotOfferExtendedQuoteAppendage2 EXCEPT !.oddLotQuoteSize = one] : one \in Sample(1) }
        \cup { [ZeroOddLotOfferExtendedQuoteAppendage2 EXCEPT !.oddLotFinraMarketMakerId = one] : one \in Sample(4) }

(* A run of Odd Lot Offer Extended Quote Appendage, written one after another *)
RECURSIVE EncodeOddLotOfferExtendedQuoteAppendage2List(_)
EncodeOddLotOfferExtendedQuoteAppendage2List(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeOddLotOfferExtendedQuoteAppendage2(Head(messages)) \o EncodeOddLotOfferExtendedQuoteAppendage2List(Tail(messages))

(* As many Odd Lot Offer Extended Quote Appendage as the field that counts them says *)
RECURSIVE ReadOddLotOfferExtendedQuoteAppendage2List(_, _)
ReadOddLotOfferExtendedQuoteAppendage2List(bytes, count) ==
    IF count = 0
    THEN Ok(<< >>, bytes)
    ELSE LET one == DecodeOddLotOfferExtendedQuoteAppendage2(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadOddLotOfferExtendedQuoteAppendage2List(one.rest, count - 1)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Odd Lot Offer Extended Quote Appendage of each kind, for the lists that carry them *)
OneOddLotOfferExtendedQuoteAppendage2 == { ZeroOddLotOfferExtendedQuoteAppendage2 }

(***************************************************************************)
(* Best Odd Lot Bid Appendage: 14 bytes                                    *)
(***************************************************************************)

BestOddLotBidAppendage2 ==
    [ oddLotBestBidParticipantId      : Sample(1),
      oddLotBestBidQuotePrice         : Sample(8),
      oddLotBestBidQuoteSize          : Sample(1),
      oddLotFinraBestBidMarketMakerId : Sample(4) ]

EncodeBestOddLotBidAppendage2(message) ==
    message.oddLotBestBidParticipantId
        \o message.oddLotBestBidQuotePrice
        \o message.oddLotBestBidQuoteSize
        \o message.oddLotFinraBestBidMarketMakerId

DecodeBestOddLotBidAppendage2(bytes) ==
    LET oddLotBestBidParticipantId == ReadBytes(bytes, 1) IN IF ~oddLotBestBidParticipantId.ok THEN Fail ELSE
    LET oddLotBestBidQuotePrice == ReadBytes(oddLotBestBidParticipantId.rest, 8) IN IF ~oddLotBestBidQuotePrice.ok THEN Fail ELSE
    LET oddLotBestBidQuoteSize == ReadBytes(oddLotBestBidQuotePrice.rest, 1) IN IF ~oddLotBestBidQuoteSize.ok THEN Fail ELSE
    LET oddLotFinraBestBidMarketMakerId == ReadBytes(oddLotBestBidQuoteSize.rest, 4) IN IF ~oddLotFinraBestBidMarketMakerId.ok THEN Fail ELSE
    Ok([ oddLotBestBidParticipantId      |-> oddLotBestBidParticipantId.value,
         oddLotBestBidQuotePrice         |-> oddLotBestBidQuotePrice.value,
         oddLotBestBidQuoteSize          |-> oddLotBestBidQuoteSize.value,
         oddLotFinraBestBidMarketMakerId |-> oddLotFinraBestBidMarketMakerId.value ], oddLotFinraBestBidMarketMakerId.rest)

ZeroBestOddLotBidAppendage2 ==
    [ oddLotBestBidParticipantId      |-> [i \in 1 .. 1 |-> 0],
      oddLotBestBidQuotePrice         |-> [i \in 1 .. 8 |-> 0],
      oddLotBestBidQuoteSize          |-> [i \in 1 .. 1 |-> 0],
      oddLotFinraBestBidMarketMakerId |-> [i \in 1 .. 4 |-> 0] ]

(* Best Odd Lot Bid Appendage at zero, then each field in turn at the values it is checked at *)
CheckedBestOddLotBidAppendage2 ==
    { ZeroBestOddLotBidAppendage2 }
        \cup { [ZeroBestOddLotBidAppendage2 EXCEPT !.oddLotBestBidParticipantId = one] : one \in Sample(1) }
        \cup { [ZeroBestOddLotBidAppendage2 EXCEPT !.oddLotBestBidQuotePrice = one] : one \in Sample(8) }
        \cup { [ZeroBestOddLotBidAppendage2 EXCEPT !.oddLotBestBidQuoteSize = one] : one \in Sample(1) }
        \cup { [ZeroBestOddLotBidAppendage2 EXCEPT !.oddLotFinraBestBidMarketMakerId = one] : one \in Sample(4) }

(***************************************************************************)
(* Best Odd Lot Offer Appendage: 14 bytes                                  *)
(***************************************************************************)

BestOddLotOfferAppendage2 ==
    [ oddLotBestOfferParticipantId      : Sample(1),
      oddLotBestOfferQuotePrice         : Sample(8),
      oddLotBestOfferQuoteSize          : Sample(1),
      oddLotFinraBestOfferMarketMakerId : Sample(4) ]

EncodeBestOddLotOfferAppendage2(message) ==
    message.oddLotBestOfferParticipantId
        \o message.oddLotBestOfferQuotePrice
        \o message.oddLotBestOfferQuoteSize
        \o message.oddLotFinraBestOfferMarketMakerId

DecodeBestOddLotOfferAppendage2(bytes) ==
    LET oddLotBestOfferParticipantId == ReadBytes(bytes, 1) IN IF ~oddLotBestOfferParticipantId.ok THEN Fail ELSE
    LET oddLotBestOfferQuotePrice == ReadBytes(oddLotBestOfferParticipantId.rest, 8) IN IF ~oddLotBestOfferQuotePrice.ok THEN Fail ELSE
    LET oddLotBestOfferQuoteSize == ReadBytes(oddLotBestOfferQuotePrice.rest, 1) IN IF ~oddLotBestOfferQuoteSize.ok THEN Fail ELSE
    LET oddLotFinraBestOfferMarketMakerId == ReadBytes(oddLotBestOfferQuoteSize.rest, 4) IN IF ~oddLotFinraBestOfferMarketMakerId.ok THEN Fail ELSE
    Ok([ oddLotBestOfferParticipantId      |-> oddLotBestOfferParticipantId.value,
         oddLotBestOfferQuotePrice         |-> oddLotBestOfferQuotePrice.value,
         oddLotBestOfferQuoteSize          |-> oddLotBestOfferQuoteSize.value,
         oddLotFinraBestOfferMarketMakerId |-> oddLotFinraBestOfferMarketMakerId.value ], oddLotFinraBestOfferMarketMakerId.rest)

ZeroBestOddLotOfferAppendage2 ==
    [ oddLotBestOfferParticipantId      |-> [i \in 1 .. 1 |-> 0],
      oddLotBestOfferQuotePrice         |-> [i \in 1 .. 8 |-> 0],
      oddLotBestOfferQuoteSize          |-> [i \in 1 .. 1 |-> 0],
      oddLotFinraBestOfferMarketMakerId |-> [i \in 1 .. 4 |-> 0] ]

(* Best Odd Lot Offer Appendage at zero, then each field in turn at the values it is checked at *)
CheckedBestOddLotOfferAppendage2 ==
    { ZeroBestOddLotOfferAppendage2 }
        \cup { [ZeroBestOddLotOfferAppendage2 EXCEPT !.oddLotBestOfferParticipantId = one] : one \in Sample(1) }
        \cup { [ZeroBestOddLotOfferAppendage2 EXCEPT !.oddLotBestOfferQuotePrice = one] : one \in Sample(8) }
        \cup { [ZeroBestOddLotOfferAppendage2 EXCEPT !.oddLotBestOfferQuoteSize = one] : one \in Sample(1) }
        \cup { [ZeroBestOddLotOfferAppendage2 EXCEPT !.oddLotFinraBestOfferMarketMakerId = one] : one \in Sample(4) }

(***************************************************************************)
(* What Bolo Indicator decides is present                                  *)
(***************************************************************************)

BestOddLotBidAppendageCode2 == 77  \* "M"
BestOddLotOfferAppendageCode2 == 67  \* "C"
BoloIndicatorNoneCode2 == 0  \* 

BoloIndicatorChoice2 ==
    [ tag : {BestOddLotBidAppendageCode2}, body : BestOddLotBidAppendage2 ]
        \cup [ tag : {BestOddLotOfferAppendageCode2}, body : BestOddLotOfferAppendage2 ]
        \cup [ tag : {BoloIndicatorNoneCode2}, body : {[empty |-> 0]} ]

EncodeBoloIndicatorChoice2(message) ==
    CASE message.tag = BestOddLotBidAppendageCode2 -> EncodeBestOddLotBidAppendage2(message.body)
      [] message.tag = BestOddLotOfferAppendageCode2 -> EncodeBestOddLotOfferAppendage2(message.body)
      [] OTHER -> << >>

DecodeBoloIndicatorChoice2(tag, bytes) ==
    LET read ==
            CASE tag = BestOddLotBidAppendageCode2 -> DecodeBestOddLotBidAppendage2(bytes)
              [] tag = BestOddLotOfferAppendageCode2 -> DecodeBestOddLotOfferAppendage2(bytes)
              [] OTHER -> Ok([empty |-> 0], bytes)
    IN  IF ~read.ok THEN Fail ELSE Ok([tag |-> tag, body |-> read.value], read.rest)

ZeroBoloIndicatorChoice2 == [tag |-> BestOddLotBidAppendageCode2, body |-> ZeroBestOddLotBidAppendage2]

(* Each Bolo Indicator in turn, at the values the message it names is checked at *)
CheckedBoloIndicatorChoice2 ==
    { [tag |-> BestOddLotBidAppendageCode2, body |-> one] : one \in CheckedBestOddLotBidAppendage2 }
        \cup { [tag |-> BestOddLotOfferAppendageCode2, body |-> one] : one \in CheckedBestOddLotOfferAppendage2 }
        \cup { [tag |-> BoloIndicatorNoneCode2, body |-> [empty |-> 0]] }

(***************************************************************************)
(* Round Lot Long Quote Message                                            *)
(***************************************************************************)

RoundLotLongQuoteMessage ==
    [ participantId                         : Sample(1),
      timestamp1                            : Timestamp116,
      messageId                             : Sample(1),
      transactionId                         : Sample(4),
      participantReferenceNumber            : Sample(8),
      securitySymbol                        : Sample(11),
      quoteCondition                        : Sample(1),
      securityStatusIndicator               : Sample(1),
      roundLotBidPriceLowerLimitPriceBand   : Sample(8),
      roundLotBidSizeLong                   : Sample(4),
      roundLotOfferPriceUpperLimitPriceBand : Sample(8),
      roundLotOfferSizeLong                 : Sample(4),
      retailInterestIndicator               : Sample(1),
      settlementCondition                   : Sample(1),
      marketCondition                       : Sample(1),
      finraMarketMakerId                    : Sample(4),
      finraBboIndicator                     : Sample(1),
      timestamp2                            : Timestamp23,
      shortSaleRestrictionIndicator         : Sample(1),
      primaryListingMarketParticipantId     : Sample(1),
      sipGeneratedMessageIdentifier         : Sample(1),
      limitUpLimitDownLuldIndicator         : Sample(1),
      nationalBboLuldIndicator              : Sample(1),
      clearPriorOddLotQuotes                : Sample(1),
      nationalBboIndicatorChoice            : NationalBboIndicatorChoice5,
      oddLotBidExtendedQuoteAppendage       : SampleLists(OneOddLotBidExtendedQuoteAppendage2),
      oddLotOfferExtendedQuoteAppendage     : SampleLists(OneOddLotOfferExtendedQuoteAppendage2),
      boloIndicatorChoice                   : BoloIndicatorChoice2 ]

EncodeRoundLotLongQuoteMessage(message) ==
    message.participantId
        \o EncodeTimestamp116(message.timestamp1)
        \o message.messageId
        \o message.transactionId
        \o message.participantReferenceNumber
        \o message.securitySymbol
        \o message.quoteCondition
        \o message.securityStatusIndicator
        \o message.roundLotBidPriceLowerLimitPriceBand
        \o message.roundLotBidSizeLong
        \o message.roundLotOfferPriceUpperLimitPriceBand
        \o message.roundLotOfferSizeLong
        \o message.retailInterestIndicator
        \o message.settlementCondition
        \o message.marketCondition
        \o message.finraMarketMakerId
        \o message.finraBboIndicator
        \o EncodeTimestamp23(message.timestamp2)
        \o message.shortSaleRestrictionIndicator
        \o message.primaryListingMarketParticipantId
        \o message.sipGeneratedMessageIdentifier
        \o message.limitUpLimitDownLuldIndicator
        \o message.nationalBboLuldIndicator
        \o EncodeUIntBE(message.nationalBboIndicatorChoice.tag, 1)
        \o EncodeUIntBE(message.boloIndicatorChoice.tag, 1)
        \o message.clearPriorOddLotQuotes
        \o EncodeUIntBE(Len(message.oddLotBidExtendedQuoteAppendage), 1)
        \o EncodeUIntBE(Len(message.oddLotOfferExtendedQuoteAppendage), 1)
        \o EncodeNationalBboIndicatorChoice5(message.nationalBboIndicatorChoice)
        \o EncodeOddLotBidExtendedQuoteAppendage2List(message.oddLotBidExtendedQuoteAppendage)
        \o EncodeOddLotOfferExtendedQuoteAppendage2List(message.oddLotOfferExtendedQuoteAppendage)
        \o EncodeBoloIndicatorChoice2(message.boloIndicatorChoice)

DecodeRoundLotLongQuoteMessage(bytes) ==
    LET participantId == ReadBytes(bytes, 1) IN IF ~participantId.ok THEN Fail ELSE
    LET timestamp1 == DecodeTimestamp116(participantId.rest) IN IF ~timestamp1.ok THEN Fail ELSE
    LET messageId == ReadBytes(timestamp1.rest, 1) IN IF ~messageId.ok THEN Fail ELSE
    LET transactionId == ReadBytes(messageId.rest, 4) IN IF ~transactionId.ok THEN Fail ELSE
    LET participantReferenceNumber == ReadBytes(transactionId.rest, 8) IN IF ~participantReferenceNumber.ok THEN Fail ELSE
    LET securitySymbol == ReadBytes(participantReferenceNumber.rest, 11) IN IF ~securitySymbol.ok THEN Fail ELSE
    LET quoteCondition == ReadBytes(securitySymbol.rest, 1) IN IF ~quoteCondition.ok THEN Fail ELSE
    LET securityStatusIndicator == ReadBytes(quoteCondition.rest, 1) IN IF ~securityStatusIndicator.ok THEN Fail ELSE
    LET roundLotBidPriceLowerLimitPriceBand == ReadBytes(securityStatusIndicator.rest, 8) IN IF ~roundLotBidPriceLowerLimitPriceBand.ok THEN Fail ELSE
    LET roundLotBidSizeLong == ReadBytes(roundLotBidPriceLowerLimitPriceBand.rest, 4) IN IF ~roundLotBidSizeLong.ok THEN Fail ELSE
    LET roundLotOfferPriceUpperLimitPriceBand == ReadBytes(roundLotBidSizeLong.rest, 8) IN IF ~roundLotOfferPriceUpperLimitPriceBand.ok THEN Fail ELSE
    LET roundLotOfferSizeLong == ReadBytes(roundLotOfferPriceUpperLimitPriceBand.rest, 4) IN IF ~roundLotOfferSizeLong.ok THEN Fail ELSE
    LET retailInterestIndicator == ReadBytes(roundLotOfferSizeLong.rest, 1) IN IF ~retailInterestIndicator.ok THEN Fail ELSE
    LET settlementCondition == ReadBytes(retailInterestIndicator.rest, 1) IN IF ~settlementCondition.ok THEN Fail ELSE
    LET marketCondition == ReadBytes(settlementCondition.rest, 1) IN IF ~marketCondition.ok THEN Fail ELSE
    LET finraMarketMakerId == ReadBytes(marketCondition.rest, 4) IN IF ~finraMarketMakerId.ok THEN Fail ELSE
    LET finraBboIndicator == ReadBytes(finraMarketMakerId.rest, 1) IN IF ~finraBboIndicator.ok THEN Fail ELSE
    LET timestamp2 == DecodeTimestamp23(finraBboIndicator.rest) IN IF ~timestamp2.ok THEN Fail ELSE
    LET shortSaleRestrictionIndicator == ReadBytes(timestamp2.rest, 1) IN IF ~shortSaleRestrictionIndicator.ok THEN Fail ELSE
    LET primaryListingMarketParticipantId == ReadBytes(shortSaleRestrictionIndicator.rest, 1) IN IF ~primaryListingMarketParticipantId.ok THEN Fail ELSE
    LET sipGeneratedMessageIdentifier == ReadBytes(primaryListingMarketParticipantId.rest, 1) IN IF ~sipGeneratedMessageIdentifier.ok THEN Fail ELSE
    LET limitUpLimitDownLuldIndicator == ReadBytes(sipGeneratedMessageIdentifier.rest, 1) IN IF ~limitUpLimitDownLuldIndicator.ok THEN Fail ELSE
    LET nationalBboLuldIndicator == ReadBytes(limitUpLimitDownLuldIndicator.rest, 1) IN IF ~nationalBboLuldIndicator.ok THEN Fail ELSE
    LET nationalBboIndicator == ReadUIntBE(nationalBboLuldIndicator.rest, 1) IN IF ~nationalBboIndicator.ok THEN Fail ELSE
    LET boloIndicator == ReadUIntBE(nationalBboIndicator.rest, 1) IN IF ~boloIndicator.ok THEN Fail ELSE
    LET clearPriorOddLotQuotes == ReadBytes(boloIndicator.rest, 1) IN IF ~clearPriorOddLotQuotes.ok THEN Fail ELSE
    LET countOfOddLotBidAppendages == ReadUIntBE(clearPriorOddLotQuotes.rest, 1) IN IF ~countOfOddLotBidAppendages.ok THEN Fail ELSE
    LET countOfOddLotOfferAppendages == ReadUIntBE(countOfOddLotBidAppendages.rest, 1) IN IF ~countOfOddLotOfferAppendages.ok THEN Fail ELSE
    LET nationalBboIndicatorChoice == DecodeNationalBboIndicatorChoice5(nationalBboIndicator.value, countOfOddLotOfferAppendages.rest) IN IF ~nationalBboIndicatorChoice.ok THEN Fail ELSE
    LET oddLotBidExtendedQuoteAppendage == ReadOddLotBidExtendedQuoteAppendage2List(nationalBboIndicatorChoice.rest, countOfOddLotBidAppendages.value) IN IF ~oddLotBidExtendedQuoteAppendage.ok THEN Fail ELSE
    LET oddLotOfferExtendedQuoteAppendage == ReadOddLotOfferExtendedQuoteAppendage2List(oddLotBidExtendedQuoteAppendage.rest, countOfOddLotOfferAppendages.value) IN IF ~oddLotOfferExtendedQuoteAppendage.ok THEN Fail ELSE
    LET boloIndicatorChoice == DecodeBoloIndicatorChoice2(boloIndicator.value, oddLotOfferExtendedQuoteAppendage.rest) IN IF ~boloIndicatorChoice.ok THEN Fail ELSE
    Ok([ participantId                         |-> participantId.value,
         timestamp1                            |-> timestamp1.value,
         messageId                             |-> messageId.value,
         transactionId                         |-> transactionId.value,
         participantReferenceNumber            |-> participantReferenceNumber.value,
         securitySymbol                        |-> securitySymbol.value,
         quoteCondition                        |-> quoteCondition.value,
         securityStatusIndicator               |-> securityStatusIndicator.value,
         roundLotBidPriceLowerLimitPriceBand   |-> roundLotBidPriceLowerLimitPriceBand.value,
         roundLotBidSizeLong                   |-> roundLotBidSizeLong.value,
         roundLotOfferPriceUpperLimitPriceBand |-> roundLotOfferPriceUpperLimitPriceBand.value,
         roundLotOfferSizeLong                 |-> roundLotOfferSizeLong.value,
         retailInterestIndicator               |-> retailInterestIndicator.value,
         settlementCondition                   |-> settlementCondition.value,
         marketCondition                       |-> marketCondition.value,
         finraMarketMakerId                    |-> finraMarketMakerId.value,
         finraBboIndicator                     |-> finraBboIndicator.value,
         timestamp2                            |-> timestamp2.value,
         shortSaleRestrictionIndicator         |-> shortSaleRestrictionIndicator.value,
         primaryListingMarketParticipantId     |-> primaryListingMarketParticipantId.value,
         sipGeneratedMessageIdentifier         |-> sipGeneratedMessageIdentifier.value,
         limitUpLimitDownLuldIndicator         |-> limitUpLimitDownLuldIndicator.value,
         nationalBboLuldIndicator              |-> nationalBboLuldIndicator.value,
         clearPriorOddLotQuotes                |-> clearPriorOddLotQuotes.value,
         nationalBboIndicatorChoice            |-> nationalBboIndicatorChoice.value,
         oddLotBidExtendedQuoteAppendage       |-> oddLotBidExtendedQuoteAppendage.value,
         oddLotOfferExtendedQuoteAppendage     |-> oddLotOfferExtendedQuoteAppendage.value,
         boloIndicatorChoice                   |-> boloIndicatorChoice.value ], boloIndicatorChoice.rest)

ZeroRoundLotLongQuoteMessage ==
    [ participantId                         |-> [i \in 1 .. 1 |-> 0],
      timestamp1                            |-> ZeroTimestamp116,
      messageId                             |-> [i \in 1 .. 1 |-> 0],
      transactionId                         |-> [i \in 1 .. 4 |-> 0],
      participantReferenceNumber            |-> [i \in 1 .. 8 |-> 0],
      securitySymbol                        |-> [i \in 1 .. 11 |-> 0],
      quoteCondition                        |-> [i \in 1 .. 1 |-> 0],
      securityStatusIndicator               |-> [i \in 1 .. 1 |-> 0],
      roundLotBidPriceLowerLimitPriceBand   |-> [i \in 1 .. 8 |-> 0],
      roundLotBidSizeLong                   |-> [i \in 1 .. 4 |-> 0],
      roundLotOfferPriceUpperLimitPriceBand |-> [i \in 1 .. 8 |-> 0],
      roundLotOfferSizeLong                 |-> [i \in 1 .. 4 |-> 0],
      retailInterestIndicator               |-> [i \in 1 .. 1 |-> 0],
      settlementCondition                   |-> [i \in 1 .. 1 |-> 0],
      marketCondition                       |-> [i \in 1 .. 1 |-> 0],
      finraMarketMakerId                    |-> [i \in 1 .. 4 |-> 0],
      finraBboIndicator                     |-> [i \in 1 .. 1 |-> 0],
      timestamp2                            |-> ZeroTimestamp23,
      shortSaleRestrictionIndicator         |-> [i \in 1 .. 1 |-> 0],
      primaryListingMarketParticipantId     |-> [i \in 1 .. 1 |-> 0],
      sipGeneratedMessageIdentifier         |-> [i \in 1 .. 1 |-> 0],
      limitUpLimitDownLuldIndicator         |-> [i \in 1 .. 1 |-> 0],
      nationalBboLuldIndicator              |-> [i \in 1 .. 1 |-> 0],
      clearPriorOddLotQuotes                |-> [i \in 1 .. 1 |-> 0],
      nationalBboIndicatorChoice            |-> ZeroNationalBboIndicatorChoice5,
      oddLotBidExtendedQuoteAppendage       |-> << >>,
      oddLotOfferExtendedQuoteAppendage     |-> << >>,
      boloIndicatorChoice                   |-> ZeroBoloIndicatorChoice2 ]

(* Round Lot Long Quote Message at zero, then each field in turn at the values it is checked at *)
CheckedRoundLotLongQuoteMessage ==
    { ZeroRoundLotLongQuoteMessage }
        \cup { [ZeroRoundLotLongQuoteMessage EXCEPT !.participantId = one] : one \in Sample(1) }
        \cup { [ZeroRoundLotLongQuoteMessage EXCEPT !.timestamp1 = one] : one \in CheckedTimestamp116 }
        \cup { [ZeroRoundLotLongQuoteMessage EXCEPT !.messageId = one] : one \in Sample(1) }
        \cup { [ZeroRoundLotLongQuoteMessage EXCEPT !.transactionId = one] : one \in Sample(4) }
        \cup { [ZeroRoundLotLongQuoteMessage EXCEPT !.participantReferenceNumber = one] : one \in Sample(8) }
        \cup { [ZeroRoundLotLongQuoteMessage EXCEPT !.securitySymbol = one] : one \in Sample(11) }
        \cup { [ZeroRoundLotLongQuoteMessage EXCEPT !.quoteCondition = one] : one \in Sample(1) }
        \cup { [ZeroRoundLotLongQuoteMessage EXCEPT !.securityStatusIndicator = one] : one \in Sample(1) }
        \cup { [ZeroRoundLotLongQuoteMessage EXCEPT !.roundLotBidPriceLowerLimitPriceBand = one] : one \in Sample(8) }
        \cup { [ZeroRoundLotLongQuoteMessage EXCEPT !.roundLotBidSizeLong = one] : one \in Sample(4) }
        \cup { [ZeroRoundLotLongQuoteMessage EXCEPT !.roundLotOfferPriceUpperLimitPriceBand = one] : one \in Sample(8) }
        \cup { [ZeroRoundLotLongQuoteMessage EXCEPT !.roundLotOfferSizeLong = one] : one \in Sample(4) }
        \cup { [ZeroRoundLotLongQuoteMessage EXCEPT !.retailInterestIndicator = one] : one \in Sample(1) }
        \cup { [ZeroRoundLotLongQuoteMessage EXCEPT !.settlementCondition = one] : one \in Sample(1) }
        \cup { [ZeroRoundLotLongQuoteMessage EXCEPT !.marketCondition = one] : one \in Sample(1) }
        \cup { [ZeroRoundLotLongQuoteMessage EXCEPT !.finraMarketMakerId = one] : one \in Sample(4) }
        \cup { [ZeroRoundLotLongQuoteMessage EXCEPT !.finraBboIndicator = one] : one \in Sample(1) }
        \cup { [ZeroRoundLotLongQuoteMessage EXCEPT !.timestamp2 = one] : one \in CheckedTimestamp23 }
        \cup { [ZeroRoundLotLongQuoteMessage EXCEPT !.shortSaleRestrictionIndicator = one] : one \in Sample(1) }
        \cup { [ZeroRoundLotLongQuoteMessage EXCEPT !.primaryListingMarketParticipantId = one] : one \in Sample(1) }
        \cup { [ZeroRoundLotLongQuoteMessage EXCEPT !.sipGeneratedMessageIdentifier = one] : one \in Sample(1) }
        \cup { [ZeroRoundLotLongQuoteMessage EXCEPT !.limitUpLimitDownLuldIndicator = one] : one \in Sample(1) }
        \cup { [ZeroRoundLotLongQuoteMessage EXCEPT !.nationalBboLuldIndicator = one] : one \in Sample(1) }
        \cup { [ZeroRoundLotLongQuoteMessage EXCEPT !.clearPriorOddLotQuotes = one] : one \in Sample(1) }
        \cup { [ZeroRoundLotLongQuoteMessage EXCEPT !.nationalBboIndicatorChoice = one] : one \in CheckedNationalBboIndicatorChoice5 }
        \cup { [ZeroRoundLotLongQuoteMessage EXCEPT !.oddLotBidExtendedQuoteAppendage = one] : one \in SampleLists(OneOddLotBidExtendedQuoteAppendage2) }
        \cup { [ZeroRoundLotLongQuoteMessage EXCEPT !.oddLotOfferExtendedQuoteAppendage = one] : one \in SampleLists(OneOddLotOfferExtendedQuoteAppendage2) }
        \cup { [ZeroRoundLotLongQuoteMessage EXCEPT !.boloIndicatorChoice = one] : one \in CheckedBoloIndicatorChoice2 }

(***************************************************************************)
(* Timestamp 1: 8 bytes                                                    *)
(***************************************************************************)

Timestamp117 ==
    [ seconds     : Sample(4),
      nanoseconds : Sample(4) ]

EncodeTimestamp117(message) ==
    message.seconds
        \o message.nanoseconds

DecodeTimestamp117(bytes) ==
    LET seconds == ReadBytes(bytes, 4) IN IF ~seconds.ok THEN Fail ELSE
    LET nanoseconds == ReadBytes(seconds.rest, 4) IN IF ~nanoseconds.ok THEN Fail ELSE
    Ok([ seconds     |-> seconds.value,
         nanoseconds |-> nanoseconds.value ], nanoseconds.rest)

ZeroTimestamp117 ==
    [ seconds     |-> [i \in 1 .. 4 |-> 0],
      nanoseconds |-> [i \in 1 .. 4 |-> 0] ]

(* Timestamp 1 at zero, then each field in turn at the values it is checked at *)
CheckedTimestamp117 ==
    { ZeroTimestamp117 }
        \cup { [ZeroTimestamp117 EXCEPT !.seconds = one] : one \in Sample(4) }
        \cup { [ZeroTimestamp117 EXCEPT !.nanoseconds = one] : one \in Sample(4) }

(***************************************************************************)
(* Timestamp 2: 8 bytes                                                    *)
(***************************************************************************)

Timestamp24 ==
    [ seconds     : Sample(4),
      nanoseconds : Sample(4) ]

EncodeTimestamp24(message) ==
    message.seconds
        \o message.nanoseconds

DecodeTimestamp24(bytes) ==
    LET seconds == ReadBytes(bytes, 4) IN IF ~seconds.ok THEN Fail ELSE
    LET nanoseconds == ReadBytes(seconds.rest, 4) IN IF ~nanoseconds.ok THEN Fail ELSE
    Ok([ seconds     |-> seconds.value,
         nanoseconds |-> nanoseconds.value ], nanoseconds.rest)

ZeroTimestamp24 ==
    [ seconds     |-> [i \in 1 .. 4 |-> 0],
      nanoseconds |-> [i \in 1 .. 4 |-> 0] ]

(* Timestamp 2 at zero, then each field in turn at the values it is checked at *)
CheckedTimestamp24 ==
    { ZeroTimestamp24 }
        \cup { [ZeroTimestamp24 EXCEPT !.seconds = one] : one \in Sample(4) }
        \cup { [ZeroTimestamp24 EXCEPT !.nanoseconds = one] : one \in Sample(4) }

(***************************************************************************)
(* National Best Bid Long Appendage: 18 bytes                              *)
(***************************************************************************)

NationalBestBidLongAppendage6 ==
    [ bestBidParticipantId      : Sample(1),
      bestBidQuoteCondition     : Sample(1),
      bestBidPriceLong          : Sample(8),
      bestBidSizeLong           : Sample(4),
      finraBestBidMarketMakerId : Sample(4) ]

EncodeNationalBestBidLongAppendage6(message) ==
    message.bestBidParticipantId
        \o message.bestBidQuoteCondition
        \o message.bestBidPriceLong
        \o message.bestBidSizeLong
        \o message.finraBestBidMarketMakerId

DecodeNationalBestBidLongAppendage6(bytes) ==
    LET bestBidParticipantId == ReadBytes(bytes, 1) IN IF ~bestBidParticipantId.ok THEN Fail ELSE
    LET bestBidQuoteCondition == ReadBytes(bestBidParticipantId.rest, 1) IN IF ~bestBidQuoteCondition.ok THEN Fail ELSE
    LET bestBidPriceLong == ReadBytes(bestBidQuoteCondition.rest, 8) IN IF ~bestBidPriceLong.ok THEN Fail ELSE
    LET bestBidSizeLong == ReadBytes(bestBidPriceLong.rest, 4) IN IF ~bestBidSizeLong.ok THEN Fail ELSE
    LET finraBestBidMarketMakerId == ReadBytes(bestBidSizeLong.rest, 4) IN IF ~finraBestBidMarketMakerId.ok THEN Fail ELSE
    Ok([ bestBidParticipantId      |-> bestBidParticipantId.value,
         bestBidQuoteCondition     |-> bestBidQuoteCondition.value,
         bestBidPriceLong          |-> bestBidPriceLong.value,
         bestBidSizeLong           |-> bestBidSizeLong.value,
         finraBestBidMarketMakerId |-> finraBestBidMarketMakerId.value ], finraBestBidMarketMakerId.rest)

ZeroNationalBestBidLongAppendage6 ==
    [ bestBidParticipantId      |-> [i \in 1 .. 1 |-> 0],
      bestBidQuoteCondition     |-> [i \in 1 .. 1 |-> 0],
      bestBidPriceLong          |-> [i \in 1 .. 8 |-> 0],
      bestBidSizeLong           |-> [i \in 1 .. 4 |-> 0],
      finraBestBidMarketMakerId |-> [i \in 1 .. 4 |-> 0] ]

(* National Best Bid Long Appendage at zero, then each field in turn at the values it is checked at *)
CheckedNationalBestBidLongAppendage6 ==
    { ZeroNationalBestBidLongAppendage6 }
        \cup { [ZeroNationalBestBidLongAppendage6 EXCEPT !.bestBidParticipantId = one] : one \in Sample(1) }
        \cup { [ZeroNationalBestBidLongAppendage6 EXCEPT !.bestBidQuoteCondition = one] : one \in Sample(1) }
        \cup { [ZeroNationalBestBidLongAppendage6 EXCEPT !.bestBidPriceLong = one] : one \in Sample(8) }
        \cup { [ZeroNationalBestBidLongAppendage6 EXCEPT !.bestBidSizeLong = one] : one \in Sample(4) }
        \cup { [ZeroNationalBestBidLongAppendage6 EXCEPT !.finraBestBidMarketMakerId = one] : one \in Sample(4) }

(***************************************************************************)
(* National Best Offer Long Appendage: 18 bytes                            *)
(***************************************************************************)

NationalBestOfferLongAppendage6 ==
    [ bestOfferParticipantId      : Sample(1),
      bestOfferQuoteCondition     : Sample(1),
      bestOfferPriceLong          : Sample(8),
      bestOfferSizeLong           : Sample(4),
      finraBestOfferMarketMakerId : Sample(4) ]

EncodeNationalBestOfferLongAppendage6(message) ==
    message.bestOfferParticipantId
        \o message.bestOfferQuoteCondition
        \o message.bestOfferPriceLong
        \o message.bestOfferSizeLong
        \o message.finraBestOfferMarketMakerId

DecodeNationalBestOfferLongAppendage6(bytes) ==
    LET bestOfferParticipantId == ReadBytes(bytes, 1) IN IF ~bestOfferParticipantId.ok THEN Fail ELSE
    LET bestOfferQuoteCondition == ReadBytes(bestOfferParticipantId.rest, 1) IN IF ~bestOfferQuoteCondition.ok THEN Fail ELSE
    LET bestOfferPriceLong == ReadBytes(bestOfferQuoteCondition.rest, 8) IN IF ~bestOfferPriceLong.ok THEN Fail ELSE
    LET bestOfferSizeLong == ReadBytes(bestOfferPriceLong.rest, 4) IN IF ~bestOfferSizeLong.ok THEN Fail ELSE
    LET finraBestOfferMarketMakerId == ReadBytes(bestOfferSizeLong.rest, 4) IN IF ~finraBestOfferMarketMakerId.ok THEN Fail ELSE
    Ok([ bestOfferParticipantId      |-> bestOfferParticipantId.value,
         bestOfferQuoteCondition     |-> bestOfferQuoteCondition.value,
         bestOfferPriceLong          |-> bestOfferPriceLong.value,
         bestOfferSizeLong           |-> bestOfferSizeLong.value,
         finraBestOfferMarketMakerId |-> finraBestOfferMarketMakerId.value ], finraBestOfferMarketMakerId.rest)

ZeroNationalBestOfferLongAppendage6 ==
    [ bestOfferParticipantId      |-> [i \in 1 .. 1 |-> 0],
      bestOfferQuoteCondition     |-> [i \in 1 .. 1 |-> 0],
      bestOfferPriceLong          |-> [i \in 1 .. 8 |-> 0],
      bestOfferSizeLong           |-> [i \in 1 .. 4 |-> 0],
      finraBestOfferMarketMakerId |-> [i \in 1 .. 4 |-> 0] ]

(* National Best Offer Long Appendage at zero, then each field in turn at the values it is checked at *)
CheckedNationalBestOfferLongAppendage6 ==
    { ZeroNationalBestOfferLongAppendage6 }
        \cup { [ZeroNationalBestOfferLongAppendage6 EXCEPT !.bestOfferParticipantId = one] : one \in Sample(1) }
        \cup { [ZeroNationalBestOfferLongAppendage6 EXCEPT !.bestOfferQuoteCondition = one] : one \in Sample(1) }
        \cup { [ZeroNationalBestOfferLongAppendage6 EXCEPT !.bestOfferPriceLong = one] : one \in Sample(8) }
        \cup { [ZeroNationalBestOfferLongAppendage6 EXCEPT !.bestOfferSizeLong = one] : one \in Sample(4) }
        \cup { [ZeroNationalBestOfferLongAppendage6 EXCEPT !.finraBestOfferMarketMakerId = one] : one \in Sample(4) }

(***************************************************************************)
(* National Best Bid And Offer Long Appendage: 36 bytes                    *)
(***************************************************************************)

NationalBestBidAndOfferLongAppendage6 ==
    [ bestBidParticipantId        : Sample(1),
      bestBidQuoteCondition       : Sample(1),
      bestBidPriceLong            : Sample(8),
      bestBidSizeLong             : Sample(4),
      finraBestBidMarketMakerId   : Sample(4),
      bestOfferParticipantId      : Sample(1),
      bestOfferQuoteCondition     : Sample(1),
      bestOfferPriceLong          : Sample(8),
      bestOfferSizeLong           : Sample(4),
      finraBestOfferMarketMakerId : Sample(4) ]

EncodeNationalBestBidAndOfferLongAppendage6(message) ==
    message.bestBidParticipantId
        \o message.bestBidQuoteCondition
        \o message.bestBidPriceLong
        \o message.bestBidSizeLong
        \o message.finraBestBidMarketMakerId
        \o message.bestOfferParticipantId
        \o message.bestOfferQuoteCondition
        \o message.bestOfferPriceLong
        \o message.bestOfferSizeLong
        \o message.finraBestOfferMarketMakerId

DecodeNationalBestBidAndOfferLongAppendage6(bytes) ==
    LET bestBidParticipantId == ReadBytes(bytes, 1) IN IF ~bestBidParticipantId.ok THEN Fail ELSE
    LET bestBidQuoteCondition == ReadBytes(bestBidParticipantId.rest, 1) IN IF ~bestBidQuoteCondition.ok THEN Fail ELSE
    LET bestBidPriceLong == ReadBytes(bestBidQuoteCondition.rest, 8) IN IF ~bestBidPriceLong.ok THEN Fail ELSE
    LET bestBidSizeLong == ReadBytes(bestBidPriceLong.rest, 4) IN IF ~bestBidSizeLong.ok THEN Fail ELSE
    LET finraBestBidMarketMakerId == ReadBytes(bestBidSizeLong.rest, 4) IN IF ~finraBestBidMarketMakerId.ok THEN Fail ELSE
    LET bestOfferParticipantId == ReadBytes(finraBestBidMarketMakerId.rest, 1) IN IF ~bestOfferParticipantId.ok THEN Fail ELSE
    LET bestOfferQuoteCondition == ReadBytes(bestOfferParticipantId.rest, 1) IN IF ~bestOfferQuoteCondition.ok THEN Fail ELSE
    LET bestOfferPriceLong == ReadBytes(bestOfferQuoteCondition.rest, 8) IN IF ~bestOfferPriceLong.ok THEN Fail ELSE
    LET bestOfferSizeLong == ReadBytes(bestOfferPriceLong.rest, 4) IN IF ~bestOfferSizeLong.ok THEN Fail ELSE
    LET finraBestOfferMarketMakerId == ReadBytes(bestOfferSizeLong.rest, 4) IN IF ~finraBestOfferMarketMakerId.ok THEN Fail ELSE
    Ok([ bestBidParticipantId        |-> bestBidParticipantId.value,
         bestBidQuoteCondition       |-> bestBidQuoteCondition.value,
         bestBidPriceLong            |-> bestBidPriceLong.value,
         bestBidSizeLong             |-> bestBidSizeLong.value,
         finraBestBidMarketMakerId   |-> finraBestBidMarketMakerId.value,
         bestOfferParticipantId      |-> bestOfferParticipantId.value,
         bestOfferQuoteCondition     |-> bestOfferQuoteCondition.value,
         bestOfferPriceLong          |-> bestOfferPriceLong.value,
         bestOfferSizeLong           |-> bestOfferSizeLong.value,
         finraBestOfferMarketMakerId |-> finraBestOfferMarketMakerId.value ], finraBestOfferMarketMakerId.rest)

ZeroNationalBestBidAndOfferLongAppendage6 ==
    [ bestBidParticipantId        |-> [i \in 1 .. 1 |-> 0],
      bestBidQuoteCondition       |-> [i \in 1 .. 1 |-> 0],
      bestBidPriceLong            |-> [i \in 1 .. 8 |-> 0],
      bestBidSizeLong             |-> [i \in 1 .. 4 |-> 0],
      finraBestBidMarketMakerId   |-> [i \in 1 .. 4 |-> 0],
      bestOfferParticipantId      |-> [i \in 1 .. 1 |-> 0],
      bestOfferQuoteCondition     |-> [i \in 1 .. 1 |-> 0],
      bestOfferPriceLong          |-> [i \in 1 .. 8 |-> 0],
      bestOfferSizeLong           |-> [i \in 1 .. 4 |-> 0],
      finraBestOfferMarketMakerId |-> [i \in 1 .. 4 |-> 0] ]

(* National Best Bid And Offer Long Appendage at zero, then each field in turn at the values it is checked at *)
CheckedNationalBestBidAndOfferLongAppendage6 ==
    { ZeroNationalBestBidAndOfferLongAppendage6 }
        \cup { [ZeroNationalBestBidAndOfferLongAppendage6 EXCEPT !.bestBidParticipantId = one] : one \in Sample(1) }
        \cup { [ZeroNationalBestBidAndOfferLongAppendage6 EXCEPT !.bestBidQuoteCondition = one] : one \in Sample(1) }
        \cup { [ZeroNationalBestBidAndOfferLongAppendage6 EXCEPT !.bestBidPriceLong = one] : one \in Sample(8) }
        \cup { [ZeroNationalBestBidAndOfferLongAppendage6 EXCEPT !.bestBidSizeLong = one] : one \in Sample(4) }
        \cup { [ZeroNationalBestBidAndOfferLongAppendage6 EXCEPT !.finraBestBidMarketMakerId = one] : one \in Sample(4) }
        \cup { [ZeroNationalBestBidAndOfferLongAppendage6 EXCEPT !.bestOfferParticipantId = one] : one \in Sample(1) }
        \cup { [ZeroNationalBestBidAndOfferLongAppendage6 EXCEPT !.bestOfferQuoteCondition = one] : one \in Sample(1) }
        \cup { [ZeroNationalBestBidAndOfferLongAppendage6 EXCEPT !.bestOfferPriceLong = one] : one \in Sample(8) }
        \cup { [ZeroNationalBestBidAndOfferLongAppendage6 EXCEPT !.bestOfferSizeLong = one] : one \in Sample(4) }
        \cup { [ZeroNationalBestBidAndOfferLongAppendage6 EXCEPT !.finraBestOfferMarketMakerId = one] : one \in Sample(4) }

(***************************************************************************)
(* National Best Bid Short Appendage: 5 bytes                              *)
(***************************************************************************)

NationalBestBidShortAppendage6 ==
    [ bestBidParticipantId : Sample(1),
      bestBidPriceShort    : Sample(2),
      bestBidSizeShort     : Sample(2) ]

EncodeNationalBestBidShortAppendage6(message) ==
    message.bestBidParticipantId
        \o message.bestBidPriceShort
        \o message.bestBidSizeShort

DecodeNationalBestBidShortAppendage6(bytes) ==
    LET bestBidParticipantId == ReadBytes(bytes, 1) IN IF ~bestBidParticipantId.ok THEN Fail ELSE
    LET bestBidPriceShort == ReadBytes(bestBidParticipantId.rest, 2) IN IF ~bestBidPriceShort.ok THEN Fail ELSE
    LET bestBidSizeShort == ReadBytes(bestBidPriceShort.rest, 2) IN IF ~bestBidSizeShort.ok THEN Fail ELSE
    Ok([ bestBidParticipantId |-> bestBidParticipantId.value,
         bestBidPriceShort    |-> bestBidPriceShort.value,
         bestBidSizeShort     |-> bestBidSizeShort.value ], bestBidSizeShort.rest)

ZeroNationalBestBidShortAppendage6 ==
    [ bestBidParticipantId |-> [i \in 1 .. 1 |-> 0],
      bestBidPriceShort    |-> [i \in 1 .. 2 |-> 0],
      bestBidSizeShort     |-> [i \in 1 .. 2 |-> 0] ]

(* National Best Bid Short Appendage at zero, then each field in turn at the values it is checked at *)
CheckedNationalBestBidShortAppendage6 ==
    { ZeroNationalBestBidShortAppendage6 }
        \cup { [ZeroNationalBestBidShortAppendage6 EXCEPT !.bestBidParticipantId = one] : one \in Sample(1) }
        \cup { [ZeroNationalBestBidShortAppendage6 EXCEPT !.bestBidPriceShort = one] : one \in Sample(2) }
        \cup { [ZeroNationalBestBidShortAppendage6 EXCEPT !.bestBidSizeShort = one] : one \in Sample(2) }

(***************************************************************************)
(* National Best Offer Short Appendage: 5 bytes                            *)
(***************************************************************************)

NationalBestOfferShortAppendage6 ==
    [ bestOfferParticipantId : Sample(1),
      bestOfferPriceShort    : Sample(2),
      bestOfferSizeShort     : Sample(2) ]

EncodeNationalBestOfferShortAppendage6(message) ==
    message.bestOfferParticipantId
        \o message.bestOfferPriceShort
        \o message.bestOfferSizeShort

DecodeNationalBestOfferShortAppendage6(bytes) ==
    LET bestOfferParticipantId == ReadBytes(bytes, 1) IN IF ~bestOfferParticipantId.ok THEN Fail ELSE
    LET bestOfferPriceShort == ReadBytes(bestOfferParticipantId.rest, 2) IN IF ~bestOfferPriceShort.ok THEN Fail ELSE
    LET bestOfferSizeShort == ReadBytes(bestOfferPriceShort.rest, 2) IN IF ~bestOfferSizeShort.ok THEN Fail ELSE
    Ok([ bestOfferParticipantId |-> bestOfferParticipantId.value,
         bestOfferPriceShort    |-> bestOfferPriceShort.value,
         bestOfferSizeShort     |-> bestOfferSizeShort.value ], bestOfferSizeShort.rest)

ZeroNationalBestOfferShortAppendage6 ==
    [ bestOfferParticipantId |-> [i \in 1 .. 1 |-> 0],
      bestOfferPriceShort    |-> [i \in 1 .. 2 |-> 0],
      bestOfferSizeShort     |-> [i \in 1 .. 2 |-> 0] ]

(* National Best Offer Short Appendage at zero, then each field in turn at the values it is checked at *)
CheckedNationalBestOfferShortAppendage6 ==
    { ZeroNationalBestOfferShortAppendage6 }
        \cup { [ZeroNationalBestOfferShortAppendage6 EXCEPT !.bestOfferParticipantId = one] : one \in Sample(1) }
        \cup { [ZeroNationalBestOfferShortAppendage6 EXCEPT !.bestOfferPriceShort = one] : one \in Sample(2) }
        \cup { [ZeroNationalBestOfferShortAppendage6 EXCEPT !.bestOfferSizeShort = one] : one \in Sample(2) }

(***************************************************************************)
(* National Best Bid And Offer Short Appendage: 10 bytes                   *)
(***************************************************************************)

NationalBestBidAndOfferShortAppendage6 ==
    [ bestBidParticipantId   : Sample(1),
      bestBidPriceShort      : Sample(2),
      bestBidSizeShort       : Sample(2),
      bestOfferParticipantId : Sample(1),
      bestOfferPriceShort    : Sample(2),
      bestOfferSizeShort     : Sample(2) ]

EncodeNationalBestBidAndOfferShortAppendage6(message) ==
    message.bestBidParticipantId
        \o message.bestBidPriceShort
        \o message.bestBidSizeShort
        \o message.bestOfferParticipantId
        \o message.bestOfferPriceShort
        \o message.bestOfferSizeShort

DecodeNationalBestBidAndOfferShortAppendage6(bytes) ==
    LET bestBidParticipantId == ReadBytes(bytes, 1) IN IF ~bestBidParticipantId.ok THEN Fail ELSE
    LET bestBidPriceShort == ReadBytes(bestBidParticipantId.rest, 2) IN IF ~bestBidPriceShort.ok THEN Fail ELSE
    LET bestBidSizeShort == ReadBytes(bestBidPriceShort.rest, 2) IN IF ~bestBidSizeShort.ok THEN Fail ELSE
    LET bestOfferParticipantId == ReadBytes(bestBidSizeShort.rest, 1) IN IF ~bestOfferParticipantId.ok THEN Fail ELSE
    LET bestOfferPriceShort == ReadBytes(bestOfferParticipantId.rest, 2) IN IF ~bestOfferPriceShort.ok THEN Fail ELSE
    LET bestOfferSizeShort == ReadBytes(bestOfferPriceShort.rest, 2) IN IF ~bestOfferSizeShort.ok THEN Fail ELSE
    Ok([ bestBidParticipantId   |-> bestBidParticipantId.value,
         bestBidPriceShort      |-> bestBidPriceShort.value,
         bestBidSizeShort       |-> bestBidSizeShort.value,
         bestOfferParticipantId |-> bestOfferParticipantId.value,
         bestOfferPriceShort    |-> bestOfferPriceShort.value,
         bestOfferSizeShort     |-> bestOfferSizeShort.value ], bestOfferSizeShort.rest)

ZeroNationalBestBidAndOfferShortAppendage6 ==
    [ bestBidParticipantId   |-> [i \in 1 .. 1 |-> 0],
      bestBidPriceShort      |-> [i \in 1 .. 2 |-> 0],
      bestBidSizeShort       |-> [i \in 1 .. 2 |-> 0],
      bestOfferParticipantId |-> [i \in 1 .. 1 |-> 0],
      bestOfferPriceShort    |-> [i \in 1 .. 2 |-> 0],
      bestOfferSizeShort     |-> [i \in 1 .. 2 |-> 0] ]

(* National Best Bid And Offer Short Appendage at zero, then each field in turn at the values it is checked at *)
CheckedNationalBestBidAndOfferShortAppendage6 ==
    { ZeroNationalBestBidAndOfferShortAppendage6 }
        \cup { [ZeroNationalBestBidAndOfferShortAppendage6 EXCEPT !.bestBidParticipantId = one] : one \in Sample(1) }
        \cup { [ZeroNationalBestBidAndOfferShortAppendage6 EXCEPT !.bestBidPriceShort = one] : one \in Sample(2) }
        \cup { [ZeroNationalBestBidAndOfferShortAppendage6 EXCEPT !.bestBidSizeShort = one] : one \in Sample(2) }
        \cup { [ZeroNationalBestBidAndOfferShortAppendage6 EXCEPT !.bestOfferParticipantId = one] : one \in Sample(1) }
        \cup { [ZeroNationalBestBidAndOfferShortAppendage6 EXCEPT !.bestOfferPriceShort = one] : one \in Sample(2) }
        \cup { [ZeroNationalBestBidAndOfferShortAppendage6 EXCEPT !.bestOfferSizeShort = one] : one \in Sample(2) }

(***************************************************************************)
(* What National Bbo Indicator decides is present                          *)
(***************************************************************************)

NationalBestBidLongAppendageCode6 == 81  \* "Q"
NationalBestOfferLongAppendageCode6 == 68  \* "D"
NationalBestBidAndOfferLongAppendageCode6 == 85  \* "U"
NationalBestBidShortAppendageCode6 == 80  \* "P"
NationalBestOfferShortAppendageCode6 == 67  \* "C"
NationalBestBidAndOfferShortAppendageCode6 == 84  \* "T"
NationalBboIndicatorNoneCode6 == 0  \* 

NationalBboIndicatorChoice6 ==
    [ tag : {NationalBestBidLongAppendageCode6}, body : NationalBestBidLongAppendage6 ]
        \cup [ tag : {NationalBestOfferLongAppendageCode6}, body : NationalBestOfferLongAppendage6 ]
        \cup [ tag : {NationalBestBidAndOfferLongAppendageCode6}, body : NationalBestBidAndOfferLongAppendage6 ]
        \cup [ tag : {NationalBestBidShortAppendageCode6}, body : NationalBestBidShortAppendage6 ]
        \cup [ tag : {NationalBestOfferShortAppendageCode6}, body : NationalBestOfferShortAppendage6 ]
        \cup [ tag : {NationalBestBidAndOfferShortAppendageCode6}, body : NationalBestBidAndOfferShortAppendage6 ]
        \cup [ tag : {NationalBboIndicatorNoneCode6}, body : {[empty |-> 0]} ]

EncodeNationalBboIndicatorChoice6(message) ==
    CASE message.tag = NationalBestBidLongAppendageCode6 -> EncodeNationalBestBidLongAppendage6(message.body)
      [] message.tag = NationalBestOfferLongAppendageCode6 -> EncodeNationalBestOfferLongAppendage6(message.body)
      [] message.tag = NationalBestBidAndOfferLongAppendageCode6 -> EncodeNationalBestBidAndOfferLongAppendage6(message.body)
      [] message.tag = NationalBestBidShortAppendageCode6 -> EncodeNationalBestBidShortAppendage6(message.body)
      [] message.tag = NationalBestOfferShortAppendageCode6 -> EncodeNationalBestOfferShortAppendage6(message.body)
      [] message.tag = NationalBestBidAndOfferShortAppendageCode6 -> EncodeNationalBestBidAndOfferShortAppendage6(message.body)
      [] OTHER -> << >>

DecodeNationalBboIndicatorChoice6(tag, bytes) ==
    LET read ==
            CASE tag = NationalBestBidLongAppendageCode6 -> DecodeNationalBestBidLongAppendage6(bytes)
              [] tag = NationalBestOfferLongAppendageCode6 -> DecodeNationalBestOfferLongAppendage6(bytes)
              [] tag = NationalBestBidAndOfferLongAppendageCode6 -> DecodeNationalBestBidAndOfferLongAppendage6(bytes)
              [] tag = NationalBestBidShortAppendageCode6 -> DecodeNationalBestBidShortAppendage6(bytes)
              [] tag = NationalBestOfferShortAppendageCode6 -> DecodeNationalBestOfferShortAppendage6(bytes)
              [] tag = NationalBestBidAndOfferShortAppendageCode6 -> DecodeNationalBestBidAndOfferShortAppendage6(bytes)
              [] OTHER -> Ok([empty |-> 0], bytes)
    IN  IF ~read.ok THEN Fail ELSE Ok([tag |-> tag, body |-> read.value], read.rest)

ZeroNationalBboIndicatorChoice6 == [tag |-> NationalBestBidLongAppendageCode6, body |-> ZeroNationalBestBidLongAppendage6]

(* Each National Bbo Indicator in turn, at the values the message it names is checked at *)
CheckedNationalBboIndicatorChoice6 ==
    { [tag |-> NationalBestBidLongAppendageCode6, body |-> one] : one \in CheckedNationalBestBidLongAppendage6 }
        \cup { [tag |-> NationalBestOfferLongAppendageCode6, body |-> one] : one \in CheckedNationalBestOfferLongAppendage6 }
        \cup { [tag |-> NationalBestBidAndOfferLongAppendageCode6, body |-> one] : one \in CheckedNationalBestBidAndOfferLongAppendage6 }
        \cup { [tag |-> NationalBestBidShortAppendageCode6, body |-> one] : one \in CheckedNationalBestBidShortAppendage6 }
        \cup { [tag |-> NationalBestOfferShortAppendageCode6, body |-> one] : one \in CheckedNationalBestOfferShortAppendage6 }
        \cup { [tag |-> NationalBestBidAndOfferShortAppendageCode6, body |-> one] : one \in CheckedNationalBestBidAndOfferShortAppendage6 }
        \cup { [tag |-> NationalBboIndicatorNoneCode6, body |-> [empty |-> 0]] }

(***************************************************************************)
(* Odd Lot Bid Extended Quote Appendage: 14 bytes                          *)
(***************************************************************************)

OddLotBidExtendedQuoteAppendage3 ==
    [ oddLotQuoteParticipantId : Sample(1),
      oddLotQuotePriceLong     : Sample(8),
      oddLotQuoteSize          : Sample(1),
      oddLotFinraMarketMakerId : Sample(4) ]

EncodeOddLotBidExtendedQuoteAppendage3(message) ==
    message.oddLotQuoteParticipantId
        \o message.oddLotQuotePriceLong
        \o message.oddLotQuoteSize
        \o message.oddLotFinraMarketMakerId

DecodeOddLotBidExtendedQuoteAppendage3(bytes) ==
    LET oddLotQuoteParticipantId == ReadBytes(bytes, 1) IN IF ~oddLotQuoteParticipantId.ok THEN Fail ELSE
    LET oddLotQuotePriceLong == ReadBytes(oddLotQuoteParticipantId.rest, 8) IN IF ~oddLotQuotePriceLong.ok THEN Fail ELSE
    LET oddLotQuoteSize == ReadBytes(oddLotQuotePriceLong.rest, 1) IN IF ~oddLotQuoteSize.ok THEN Fail ELSE
    LET oddLotFinraMarketMakerId == ReadBytes(oddLotQuoteSize.rest, 4) IN IF ~oddLotFinraMarketMakerId.ok THEN Fail ELSE
    Ok([ oddLotQuoteParticipantId |-> oddLotQuoteParticipantId.value,
         oddLotQuotePriceLong     |-> oddLotQuotePriceLong.value,
         oddLotQuoteSize          |-> oddLotQuoteSize.value,
         oddLotFinraMarketMakerId |-> oddLotFinraMarketMakerId.value ], oddLotFinraMarketMakerId.rest)

ZeroOddLotBidExtendedQuoteAppendage3 ==
    [ oddLotQuoteParticipantId |-> [i \in 1 .. 1 |-> 0],
      oddLotQuotePriceLong     |-> [i \in 1 .. 8 |-> 0],
      oddLotQuoteSize          |-> [i \in 1 .. 1 |-> 0],
      oddLotFinraMarketMakerId |-> [i \in 1 .. 4 |-> 0] ]

(* Odd Lot Bid Extended Quote Appendage at zero, then each field in turn at the values it is checked at *)
CheckedOddLotBidExtendedQuoteAppendage3 ==
    { ZeroOddLotBidExtendedQuoteAppendage3 }
        \cup { [ZeroOddLotBidExtendedQuoteAppendage3 EXCEPT !.oddLotQuoteParticipantId = one] : one \in Sample(1) }
        \cup { [ZeroOddLotBidExtendedQuoteAppendage3 EXCEPT !.oddLotQuotePriceLong = one] : one \in Sample(8) }
        \cup { [ZeroOddLotBidExtendedQuoteAppendage3 EXCEPT !.oddLotQuoteSize = one] : one \in Sample(1) }
        \cup { [ZeroOddLotBidExtendedQuoteAppendage3 EXCEPT !.oddLotFinraMarketMakerId = one] : one \in Sample(4) }

(* A run of Odd Lot Bid Extended Quote Appendage, written one after another *)
RECURSIVE EncodeOddLotBidExtendedQuoteAppendage3List(_)
EncodeOddLotBidExtendedQuoteAppendage3List(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeOddLotBidExtendedQuoteAppendage3(Head(messages)) \o EncodeOddLotBidExtendedQuoteAppendage3List(Tail(messages))

(* As many Odd Lot Bid Extended Quote Appendage as the field that counts them says *)
RECURSIVE ReadOddLotBidExtendedQuoteAppendage3List(_, _)
ReadOddLotBidExtendedQuoteAppendage3List(bytes, count) ==
    IF count = 0
    THEN Ok(<< >>, bytes)
    ELSE LET one == DecodeOddLotBidExtendedQuoteAppendage3(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadOddLotBidExtendedQuoteAppendage3List(one.rest, count - 1)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Odd Lot Bid Extended Quote Appendage of each kind, for the lists that carry them *)
OneOddLotBidExtendedQuoteAppendage3 == { ZeroOddLotBidExtendedQuoteAppendage3 }

(***************************************************************************)
(* Odd Lot Offer Extended Quote Appendage: 14 bytes                        *)
(***************************************************************************)

OddLotOfferExtendedQuoteAppendage3 ==
    [ oddLotQuoteParticipantId : Sample(1),
      oddLotQuotePriceLong     : Sample(8),
      oddLotQuoteSize          : Sample(1),
      oddLotFinraMarketMakerId : Sample(4) ]

EncodeOddLotOfferExtendedQuoteAppendage3(message) ==
    message.oddLotQuoteParticipantId
        \o message.oddLotQuotePriceLong
        \o message.oddLotQuoteSize
        \o message.oddLotFinraMarketMakerId

DecodeOddLotOfferExtendedQuoteAppendage3(bytes) ==
    LET oddLotQuoteParticipantId == ReadBytes(bytes, 1) IN IF ~oddLotQuoteParticipantId.ok THEN Fail ELSE
    LET oddLotQuotePriceLong == ReadBytes(oddLotQuoteParticipantId.rest, 8) IN IF ~oddLotQuotePriceLong.ok THEN Fail ELSE
    LET oddLotQuoteSize == ReadBytes(oddLotQuotePriceLong.rest, 1) IN IF ~oddLotQuoteSize.ok THEN Fail ELSE
    LET oddLotFinraMarketMakerId == ReadBytes(oddLotQuoteSize.rest, 4) IN IF ~oddLotFinraMarketMakerId.ok THEN Fail ELSE
    Ok([ oddLotQuoteParticipantId |-> oddLotQuoteParticipantId.value,
         oddLotQuotePriceLong     |-> oddLotQuotePriceLong.value,
         oddLotQuoteSize          |-> oddLotQuoteSize.value,
         oddLotFinraMarketMakerId |-> oddLotFinraMarketMakerId.value ], oddLotFinraMarketMakerId.rest)

ZeroOddLotOfferExtendedQuoteAppendage3 ==
    [ oddLotQuoteParticipantId |-> [i \in 1 .. 1 |-> 0],
      oddLotQuotePriceLong     |-> [i \in 1 .. 8 |-> 0],
      oddLotQuoteSize          |-> [i \in 1 .. 1 |-> 0],
      oddLotFinraMarketMakerId |-> [i \in 1 .. 4 |-> 0] ]

(* Odd Lot Offer Extended Quote Appendage at zero, then each field in turn at the values it is checked at *)
CheckedOddLotOfferExtendedQuoteAppendage3 ==
    { ZeroOddLotOfferExtendedQuoteAppendage3 }
        \cup { [ZeroOddLotOfferExtendedQuoteAppendage3 EXCEPT !.oddLotQuoteParticipantId = one] : one \in Sample(1) }
        \cup { [ZeroOddLotOfferExtendedQuoteAppendage3 EXCEPT !.oddLotQuotePriceLong = one] : one \in Sample(8) }
        \cup { [ZeroOddLotOfferExtendedQuoteAppendage3 EXCEPT !.oddLotQuoteSize = one] : one \in Sample(1) }
        \cup { [ZeroOddLotOfferExtendedQuoteAppendage3 EXCEPT !.oddLotFinraMarketMakerId = one] : one \in Sample(4) }

(* A run of Odd Lot Offer Extended Quote Appendage, written one after another *)
RECURSIVE EncodeOddLotOfferExtendedQuoteAppendage3List(_)
EncodeOddLotOfferExtendedQuoteAppendage3List(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeOddLotOfferExtendedQuoteAppendage3(Head(messages)) \o EncodeOddLotOfferExtendedQuoteAppendage3List(Tail(messages))

(* As many Odd Lot Offer Extended Quote Appendage as the field that counts them says *)
RECURSIVE ReadOddLotOfferExtendedQuoteAppendage3List(_, _)
ReadOddLotOfferExtendedQuoteAppendage3List(bytes, count) ==
    IF count = 0
    THEN Ok(<< >>, bytes)
    ELSE LET one == DecodeOddLotOfferExtendedQuoteAppendage3(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadOddLotOfferExtendedQuoteAppendage3List(one.rest, count - 1)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Odd Lot Offer Extended Quote Appendage of each kind, for the lists that carry them *)
OneOddLotOfferExtendedQuoteAppendage3 == { ZeroOddLotOfferExtendedQuoteAppendage3 }

(***************************************************************************)
(* Best Odd Lot Bid Appendage: 14 bytes                                    *)
(***************************************************************************)

BestOddLotBidAppendage3 ==
    [ oddLotBestBidParticipantId      : Sample(1),
      oddLotBestBidQuotePrice         : Sample(8),
      oddLotBestBidQuoteSize          : Sample(1),
      oddLotFinraBestBidMarketMakerId : Sample(4) ]

EncodeBestOddLotBidAppendage3(message) ==
    message.oddLotBestBidParticipantId
        \o message.oddLotBestBidQuotePrice
        \o message.oddLotBestBidQuoteSize
        \o message.oddLotFinraBestBidMarketMakerId

DecodeBestOddLotBidAppendage3(bytes) ==
    LET oddLotBestBidParticipantId == ReadBytes(bytes, 1) IN IF ~oddLotBestBidParticipantId.ok THEN Fail ELSE
    LET oddLotBestBidQuotePrice == ReadBytes(oddLotBestBidParticipantId.rest, 8) IN IF ~oddLotBestBidQuotePrice.ok THEN Fail ELSE
    LET oddLotBestBidQuoteSize == ReadBytes(oddLotBestBidQuotePrice.rest, 1) IN IF ~oddLotBestBidQuoteSize.ok THEN Fail ELSE
    LET oddLotFinraBestBidMarketMakerId == ReadBytes(oddLotBestBidQuoteSize.rest, 4) IN IF ~oddLotFinraBestBidMarketMakerId.ok THEN Fail ELSE
    Ok([ oddLotBestBidParticipantId      |-> oddLotBestBidParticipantId.value,
         oddLotBestBidQuotePrice         |-> oddLotBestBidQuotePrice.value,
         oddLotBestBidQuoteSize          |-> oddLotBestBidQuoteSize.value,
         oddLotFinraBestBidMarketMakerId |-> oddLotFinraBestBidMarketMakerId.value ], oddLotFinraBestBidMarketMakerId.rest)

ZeroBestOddLotBidAppendage3 ==
    [ oddLotBestBidParticipantId      |-> [i \in 1 .. 1 |-> 0],
      oddLotBestBidQuotePrice         |-> [i \in 1 .. 8 |-> 0],
      oddLotBestBidQuoteSize          |-> [i \in 1 .. 1 |-> 0],
      oddLotFinraBestBidMarketMakerId |-> [i \in 1 .. 4 |-> 0] ]

(* Best Odd Lot Bid Appendage at zero, then each field in turn at the values it is checked at *)
CheckedBestOddLotBidAppendage3 ==
    { ZeroBestOddLotBidAppendage3 }
        \cup { [ZeroBestOddLotBidAppendage3 EXCEPT !.oddLotBestBidParticipantId = one] : one \in Sample(1) }
        \cup { [ZeroBestOddLotBidAppendage3 EXCEPT !.oddLotBestBidQuotePrice = one] : one \in Sample(8) }
        \cup { [ZeroBestOddLotBidAppendage3 EXCEPT !.oddLotBestBidQuoteSize = one] : one \in Sample(1) }
        \cup { [ZeroBestOddLotBidAppendage3 EXCEPT !.oddLotFinraBestBidMarketMakerId = one] : one \in Sample(4) }

(***************************************************************************)
(* Best Odd Lot Offer Appendage: 14 bytes                                  *)
(***************************************************************************)

BestOddLotOfferAppendage3 ==
    [ oddLotBestOfferParticipantId      : Sample(1),
      oddLotBestOfferQuotePrice         : Sample(8),
      oddLotBestOfferQuoteSize          : Sample(1),
      oddLotFinraBestOfferMarketMakerId : Sample(4) ]

EncodeBestOddLotOfferAppendage3(message) ==
    message.oddLotBestOfferParticipantId
        \o message.oddLotBestOfferQuotePrice
        \o message.oddLotBestOfferQuoteSize
        \o message.oddLotFinraBestOfferMarketMakerId

DecodeBestOddLotOfferAppendage3(bytes) ==
    LET oddLotBestOfferParticipantId == ReadBytes(bytes, 1) IN IF ~oddLotBestOfferParticipantId.ok THEN Fail ELSE
    LET oddLotBestOfferQuotePrice == ReadBytes(oddLotBestOfferParticipantId.rest, 8) IN IF ~oddLotBestOfferQuotePrice.ok THEN Fail ELSE
    LET oddLotBestOfferQuoteSize == ReadBytes(oddLotBestOfferQuotePrice.rest, 1) IN IF ~oddLotBestOfferQuoteSize.ok THEN Fail ELSE
    LET oddLotFinraBestOfferMarketMakerId == ReadBytes(oddLotBestOfferQuoteSize.rest, 4) IN IF ~oddLotFinraBestOfferMarketMakerId.ok THEN Fail ELSE
    Ok([ oddLotBestOfferParticipantId      |-> oddLotBestOfferParticipantId.value,
         oddLotBestOfferQuotePrice         |-> oddLotBestOfferQuotePrice.value,
         oddLotBestOfferQuoteSize          |-> oddLotBestOfferQuoteSize.value,
         oddLotFinraBestOfferMarketMakerId |-> oddLotFinraBestOfferMarketMakerId.value ], oddLotFinraBestOfferMarketMakerId.rest)

ZeroBestOddLotOfferAppendage3 ==
    [ oddLotBestOfferParticipantId      |-> [i \in 1 .. 1 |-> 0],
      oddLotBestOfferQuotePrice         |-> [i \in 1 .. 8 |-> 0],
      oddLotBestOfferQuoteSize          |-> [i \in 1 .. 1 |-> 0],
      oddLotFinraBestOfferMarketMakerId |-> [i \in 1 .. 4 |-> 0] ]

(* Best Odd Lot Offer Appendage at zero, then each field in turn at the values it is checked at *)
CheckedBestOddLotOfferAppendage3 ==
    { ZeroBestOddLotOfferAppendage3 }
        \cup { [ZeroBestOddLotOfferAppendage3 EXCEPT !.oddLotBestOfferParticipantId = one] : one \in Sample(1) }
        \cup { [ZeroBestOddLotOfferAppendage3 EXCEPT !.oddLotBestOfferQuotePrice = one] : one \in Sample(8) }
        \cup { [ZeroBestOddLotOfferAppendage3 EXCEPT !.oddLotBestOfferQuoteSize = one] : one \in Sample(1) }
        \cup { [ZeroBestOddLotOfferAppendage3 EXCEPT !.oddLotFinraBestOfferMarketMakerId = one] : one \in Sample(4) }

(***************************************************************************)
(* What Bolo Indicator decides is present                                  *)
(***************************************************************************)

BestOddLotBidAppendageCode3 == 77  \* "M"
BestOddLotOfferAppendageCode3 == 67  \* "C"
BoloIndicatorNoneCode3 == 0  \* 

BoloIndicatorChoice3 ==
    [ tag : {BestOddLotBidAppendageCode3}, body : BestOddLotBidAppendage3 ]
        \cup [ tag : {BestOddLotOfferAppendageCode3}, body : BestOddLotOfferAppendage3 ]
        \cup [ tag : {BoloIndicatorNoneCode3}, body : {[empty |-> 0]} ]

EncodeBoloIndicatorChoice3(message) ==
    CASE message.tag = BestOddLotBidAppendageCode3 -> EncodeBestOddLotBidAppendage3(message.body)
      [] message.tag = BestOddLotOfferAppendageCode3 -> EncodeBestOddLotOfferAppendage3(message.body)
      [] OTHER -> << >>

DecodeBoloIndicatorChoice3(tag, bytes) ==
    LET read ==
            CASE tag = BestOddLotBidAppendageCode3 -> DecodeBestOddLotBidAppendage3(bytes)
              [] tag = BestOddLotOfferAppendageCode3 -> DecodeBestOddLotOfferAppendage3(bytes)
              [] OTHER -> Ok([empty |-> 0], bytes)
    IN  IF ~read.ok THEN Fail ELSE Ok([tag |-> tag, body |-> read.value], read.rest)

ZeroBoloIndicatorChoice3 == [tag |-> BestOddLotBidAppendageCode3, body |-> ZeroBestOddLotBidAppendage3]

(* Each Bolo Indicator in turn, at the values the message it names is checked at *)
CheckedBoloIndicatorChoice3 ==
    { [tag |-> BestOddLotBidAppendageCode3, body |-> one] : one \in CheckedBestOddLotBidAppendage3 }
        \cup { [tag |-> BestOddLotOfferAppendageCode3, body |-> one] : one \in CheckedBestOddLotOfferAppendage3 }
        \cup { [tag |-> BoloIndicatorNoneCode3, body |-> [empty |-> 0]] }

(***************************************************************************)
(* Round Lot Finra Adf Quote Message                                       *)
(***************************************************************************)

RoundLotFinraAdfQuoteMessage ==
    [ participantId                     : Sample(1),
      timestamp1                        : Timestamp117,
      messageId                         : Sample(1),
      transactionId                     : Sample(4),
      participantReferenceNumber        : Sample(8),
      securitySymbol                    : Sample(11),
      quoteCondition                    : Sample(1),
      roundLotBidPriceLong              : Sample(8),
      roundLotBidSizeLong               : Sample(4),
      roundLotOfferPriceLong            : Sample(8),
      roundLotOfferSizeLong             : Sample(4),
      retailInterestIndicator           : Sample(1),
      settlementCondition               : Sample(1),
      marketCondition                   : Sample(1),
      finraMarketMakerId                : Sample(4),
      finraBestBidQuoteCondition        : Sample(1),
      finraBestBidPrice                 : Sample(8),
      finraBestBidSize                  : Sample(4),
      finraBestBidMarketMakerId         : Sample(4),
      finraBestOfferQuoteCondition      : Sample(1),
      finraBestOfferPrice               : Sample(8),
      finraBestOfferSize                : Sample(4),
      finraBestOfferMarketMakerId       : Sample(4),
      timestamp2                        : Timestamp24,
      sipGeneratedMessageIdentifier     : Sample(1),
      finraBboLuldIndicator             : Sample(1),
      nationalBboLuldIndicator          : Sample(1),
      clearPriorOddLotQuotes            : Sample(1),
      nationalBboIndicatorChoice        : NationalBboIndicatorChoice6,
      oddLotBidExtendedQuoteAppendage   : SampleLists(OneOddLotBidExtendedQuoteAppendage3),
      oddLotOfferExtendedQuoteAppendage : SampleLists(OneOddLotOfferExtendedQuoteAppendage3),
      boloIndicatorChoice               : BoloIndicatorChoice3 ]

EncodeRoundLotFinraAdfQuoteMessage(message) ==
    message.participantId
        \o EncodeTimestamp117(message.timestamp1)
        \o message.messageId
        \o message.transactionId
        \o message.participantReferenceNumber
        \o message.securitySymbol
        \o message.quoteCondition
        \o message.roundLotBidPriceLong
        \o message.roundLotBidSizeLong
        \o message.roundLotOfferPriceLong
        \o message.roundLotOfferSizeLong
        \o message.retailInterestIndicator
        \o message.settlementCondition
        \o message.marketCondition
        \o message.finraMarketMakerId
        \o message.finraBestBidQuoteCondition
        \o message.finraBestBidPrice
        \o message.finraBestBidSize
        \o message.finraBestBidMarketMakerId
        \o message.finraBestOfferQuoteCondition
        \o message.finraBestOfferPrice
        \o message.finraBestOfferSize
        \o message.finraBestOfferMarketMakerId
        \o EncodeTimestamp24(message.timestamp2)
        \o message.sipGeneratedMessageIdentifier
        \o message.finraBboLuldIndicator
        \o message.nationalBboLuldIndicator
        \o EncodeUIntBE(message.nationalBboIndicatorChoice.tag, 1)
        \o EncodeUIntBE(message.boloIndicatorChoice.tag, 1)
        \o message.clearPriorOddLotQuotes
        \o EncodeUIntBE(Len(message.oddLotBidExtendedQuoteAppendage), 1)
        \o EncodeUIntBE(Len(message.oddLotOfferExtendedQuoteAppendage), 1)
        \o EncodeNationalBboIndicatorChoice6(message.nationalBboIndicatorChoice)
        \o EncodeOddLotBidExtendedQuoteAppendage3List(message.oddLotBidExtendedQuoteAppendage)
        \o EncodeOddLotOfferExtendedQuoteAppendage3List(message.oddLotOfferExtendedQuoteAppendage)
        \o EncodeBoloIndicatorChoice3(message.boloIndicatorChoice)

DecodeRoundLotFinraAdfQuoteMessage(bytes) ==
    LET participantId == ReadBytes(bytes, 1) IN IF ~participantId.ok THEN Fail ELSE
    LET timestamp1 == DecodeTimestamp117(participantId.rest) IN IF ~timestamp1.ok THEN Fail ELSE
    LET messageId == ReadBytes(timestamp1.rest, 1) IN IF ~messageId.ok THEN Fail ELSE
    LET transactionId == ReadBytes(messageId.rest, 4) IN IF ~transactionId.ok THEN Fail ELSE
    LET participantReferenceNumber == ReadBytes(transactionId.rest, 8) IN IF ~participantReferenceNumber.ok THEN Fail ELSE
    LET securitySymbol == ReadBytes(participantReferenceNumber.rest, 11) IN IF ~securitySymbol.ok THEN Fail ELSE
    LET quoteCondition == ReadBytes(securitySymbol.rest, 1) IN IF ~quoteCondition.ok THEN Fail ELSE
    LET roundLotBidPriceLong == ReadBytes(quoteCondition.rest, 8) IN IF ~roundLotBidPriceLong.ok THEN Fail ELSE
    LET roundLotBidSizeLong == ReadBytes(roundLotBidPriceLong.rest, 4) IN IF ~roundLotBidSizeLong.ok THEN Fail ELSE
    LET roundLotOfferPriceLong == ReadBytes(roundLotBidSizeLong.rest, 8) IN IF ~roundLotOfferPriceLong.ok THEN Fail ELSE
    LET roundLotOfferSizeLong == ReadBytes(roundLotOfferPriceLong.rest, 4) IN IF ~roundLotOfferSizeLong.ok THEN Fail ELSE
    LET retailInterestIndicator == ReadBytes(roundLotOfferSizeLong.rest, 1) IN IF ~retailInterestIndicator.ok THEN Fail ELSE
    LET settlementCondition == ReadBytes(retailInterestIndicator.rest, 1) IN IF ~settlementCondition.ok THEN Fail ELSE
    LET marketCondition == ReadBytes(settlementCondition.rest, 1) IN IF ~marketCondition.ok THEN Fail ELSE
    LET finraMarketMakerId == ReadBytes(marketCondition.rest, 4) IN IF ~finraMarketMakerId.ok THEN Fail ELSE
    LET finraBestBidQuoteCondition == ReadBytes(finraMarketMakerId.rest, 1) IN IF ~finraBestBidQuoteCondition.ok THEN Fail ELSE
    LET finraBestBidPrice == ReadBytes(finraBestBidQuoteCondition.rest, 8) IN IF ~finraBestBidPrice.ok THEN Fail ELSE
    LET finraBestBidSize == ReadBytes(finraBestBidPrice.rest, 4) IN IF ~finraBestBidSize.ok THEN Fail ELSE
    LET finraBestBidMarketMakerId == ReadBytes(finraBestBidSize.rest, 4) IN IF ~finraBestBidMarketMakerId.ok THEN Fail ELSE
    LET finraBestOfferQuoteCondition == ReadBytes(finraBestBidMarketMakerId.rest, 1) IN IF ~finraBestOfferQuoteCondition.ok THEN Fail ELSE
    LET finraBestOfferPrice == ReadBytes(finraBestOfferQuoteCondition.rest, 8) IN IF ~finraBestOfferPrice.ok THEN Fail ELSE
    LET finraBestOfferSize == ReadBytes(finraBestOfferPrice.rest, 4) IN IF ~finraBestOfferSize.ok THEN Fail ELSE
    LET finraBestOfferMarketMakerId == ReadBytes(finraBestOfferSize.rest, 4) IN IF ~finraBestOfferMarketMakerId.ok THEN Fail ELSE
    LET timestamp2 == DecodeTimestamp24(finraBestOfferMarketMakerId.rest) IN IF ~timestamp2.ok THEN Fail ELSE
    LET sipGeneratedMessageIdentifier == ReadBytes(timestamp2.rest, 1) IN IF ~sipGeneratedMessageIdentifier.ok THEN Fail ELSE
    LET finraBboLuldIndicator == ReadBytes(sipGeneratedMessageIdentifier.rest, 1) IN IF ~finraBboLuldIndicator.ok THEN Fail ELSE
    LET nationalBboLuldIndicator == ReadBytes(finraBboLuldIndicator.rest, 1) IN IF ~nationalBboLuldIndicator.ok THEN Fail ELSE
    LET nationalBboIndicator == ReadUIntBE(nationalBboLuldIndicator.rest, 1) IN IF ~nationalBboIndicator.ok THEN Fail ELSE
    LET boloIndicator == ReadUIntBE(nationalBboIndicator.rest, 1) IN IF ~boloIndicator.ok THEN Fail ELSE
    LET clearPriorOddLotQuotes == ReadBytes(boloIndicator.rest, 1) IN IF ~clearPriorOddLotQuotes.ok THEN Fail ELSE
    LET countOfOddLotBidAppendages == ReadUIntBE(clearPriorOddLotQuotes.rest, 1) IN IF ~countOfOddLotBidAppendages.ok THEN Fail ELSE
    LET countOfOddLotOfferAppendages == ReadUIntBE(countOfOddLotBidAppendages.rest, 1) IN IF ~countOfOddLotOfferAppendages.ok THEN Fail ELSE
    LET nationalBboIndicatorChoice == DecodeNationalBboIndicatorChoice6(nationalBboIndicator.value, countOfOddLotOfferAppendages.rest) IN IF ~nationalBboIndicatorChoice.ok THEN Fail ELSE
    LET oddLotBidExtendedQuoteAppendage == ReadOddLotBidExtendedQuoteAppendage3List(nationalBboIndicatorChoice.rest, countOfOddLotBidAppendages.value) IN IF ~oddLotBidExtendedQuoteAppendage.ok THEN Fail ELSE
    LET oddLotOfferExtendedQuoteAppendage == ReadOddLotOfferExtendedQuoteAppendage3List(oddLotBidExtendedQuoteAppendage.rest, countOfOddLotOfferAppendages.value) IN IF ~oddLotOfferExtendedQuoteAppendage.ok THEN Fail ELSE
    LET boloIndicatorChoice == DecodeBoloIndicatorChoice3(boloIndicator.value, oddLotOfferExtendedQuoteAppendage.rest) IN IF ~boloIndicatorChoice.ok THEN Fail ELSE
    Ok([ participantId                     |-> participantId.value,
         timestamp1                        |-> timestamp1.value,
         messageId                         |-> messageId.value,
         transactionId                     |-> transactionId.value,
         participantReferenceNumber        |-> participantReferenceNumber.value,
         securitySymbol                    |-> securitySymbol.value,
         quoteCondition                    |-> quoteCondition.value,
         roundLotBidPriceLong              |-> roundLotBidPriceLong.value,
         roundLotBidSizeLong               |-> roundLotBidSizeLong.value,
         roundLotOfferPriceLong            |-> roundLotOfferPriceLong.value,
         roundLotOfferSizeLong             |-> roundLotOfferSizeLong.value,
         retailInterestIndicator           |-> retailInterestIndicator.value,
         settlementCondition               |-> settlementCondition.value,
         marketCondition                   |-> marketCondition.value,
         finraMarketMakerId                |-> finraMarketMakerId.value,
         finraBestBidQuoteCondition        |-> finraBestBidQuoteCondition.value,
         finraBestBidPrice                 |-> finraBestBidPrice.value,
         finraBestBidSize                  |-> finraBestBidSize.value,
         finraBestBidMarketMakerId         |-> finraBestBidMarketMakerId.value,
         finraBestOfferQuoteCondition      |-> finraBestOfferQuoteCondition.value,
         finraBestOfferPrice               |-> finraBestOfferPrice.value,
         finraBestOfferSize                |-> finraBestOfferSize.value,
         finraBestOfferMarketMakerId       |-> finraBestOfferMarketMakerId.value,
         timestamp2                        |-> timestamp2.value,
         sipGeneratedMessageIdentifier     |-> sipGeneratedMessageIdentifier.value,
         finraBboLuldIndicator             |-> finraBboLuldIndicator.value,
         nationalBboLuldIndicator          |-> nationalBboLuldIndicator.value,
         clearPriorOddLotQuotes            |-> clearPriorOddLotQuotes.value,
         nationalBboIndicatorChoice        |-> nationalBboIndicatorChoice.value,
         oddLotBidExtendedQuoteAppendage   |-> oddLotBidExtendedQuoteAppendage.value,
         oddLotOfferExtendedQuoteAppendage |-> oddLotOfferExtendedQuoteAppendage.value,
         boloIndicatorChoice               |-> boloIndicatorChoice.value ], boloIndicatorChoice.rest)

ZeroRoundLotFinraAdfQuoteMessage ==
    [ participantId                     |-> [i \in 1 .. 1 |-> 0],
      timestamp1                        |-> ZeroTimestamp117,
      messageId                         |-> [i \in 1 .. 1 |-> 0],
      transactionId                     |-> [i \in 1 .. 4 |-> 0],
      participantReferenceNumber        |-> [i \in 1 .. 8 |-> 0],
      securitySymbol                    |-> [i \in 1 .. 11 |-> 0],
      quoteCondition                    |-> [i \in 1 .. 1 |-> 0],
      roundLotBidPriceLong              |-> [i \in 1 .. 8 |-> 0],
      roundLotBidSizeLong               |-> [i \in 1 .. 4 |-> 0],
      roundLotOfferPriceLong            |-> [i \in 1 .. 8 |-> 0],
      roundLotOfferSizeLong             |-> [i \in 1 .. 4 |-> 0],
      retailInterestIndicator           |-> [i \in 1 .. 1 |-> 0],
      settlementCondition               |-> [i \in 1 .. 1 |-> 0],
      marketCondition                   |-> [i \in 1 .. 1 |-> 0],
      finraMarketMakerId                |-> [i \in 1 .. 4 |-> 0],
      finraBestBidQuoteCondition        |-> [i \in 1 .. 1 |-> 0],
      finraBestBidPrice                 |-> [i \in 1 .. 8 |-> 0],
      finraBestBidSize                  |-> [i \in 1 .. 4 |-> 0],
      finraBestBidMarketMakerId         |-> [i \in 1 .. 4 |-> 0],
      finraBestOfferQuoteCondition      |-> [i \in 1 .. 1 |-> 0],
      finraBestOfferPrice               |-> [i \in 1 .. 8 |-> 0],
      finraBestOfferSize                |-> [i \in 1 .. 4 |-> 0],
      finraBestOfferMarketMakerId       |-> [i \in 1 .. 4 |-> 0],
      timestamp2                        |-> ZeroTimestamp24,
      sipGeneratedMessageIdentifier     |-> [i \in 1 .. 1 |-> 0],
      finraBboLuldIndicator             |-> [i \in 1 .. 1 |-> 0],
      nationalBboLuldIndicator          |-> [i \in 1 .. 1 |-> 0],
      clearPriorOddLotQuotes            |-> [i \in 1 .. 1 |-> 0],
      nationalBboIndicatorChoice        |-> ZeroNationalBboIndicatorChoice6,
      oddLotBidExtendedQuoteAppendage   |-> << >>,
      oddLotOfferExtendedQuoteAppendage |-> << >>,
      boloIndicatorChoice               |-> ZeroBoloIndicatorChoice3 ]

(* Round Lot Finra Adf Quote Message at zero, then each field in turn at the values it is checked at *)
CheckedRoundLotFinraAdfQuoteMessage ==
    { ZeroRoundLotFinraAdfQuoteMessage }
        \cup { [ZeroRoundLotFinraAdfQuoteMessage EXCEPT !.participantId = one] : one \in Sample(1) }
        \cup { [ZeroRoundLotFinraAdfQuoteMessage EXCEPT !.timestamp1 = one] : one \in CheckedTimestamp117 }
        \cup { [ZeroRoundLotFinraAdfQuoteMessage EXCEPT !.messageId = one] : one \in Sample(1) }
        \cup { [ZeroRoundLotFinraAdfQuoteMessage EXCEPT !.transactionId = one] : one \in Sample(4) }
        \cup { [ZeroRoundLotFinraAdfQuoteMessage EXCEPT !.participantReferenceNumber = one] : one \in Sample(8) }
        \cup { [ZeroRoundLotFinraAdfQuoteMessage EXCEPT !.securitySymbol = one] : one \in Sample(11) }
        \cup { [ZeroRoundLotFinraAdfQuoteMessage EXCEPT !.quoteCondition = one] : one \in Sample(1) }
        \cup { [ZeroRoundLotFinraAdfQuoteMessage EXCEPT !.roundLotBidPriceLong = one] : one \in Sample(8) }
        \cup { [ZeroRoundLotFinraAdfQuoteMessage EXCEPT !.roundLotBidSizeLong = one] : one \in Sample(4) }
        \cup { [ZeroRoundLotFinraAdfQuoteMessage EXCEPT !.roundLotOfferPriceLong = one] : one \in Sample(8) }
        \cup { [ZeroRoundLotFinraAdfQuoteMessage EXCEPT !.roundLotOfferSizeLong = one] : one \in Sample(4) }
        \cup { [ZeroRoundLotFinraAdfQuoteMessage EXCEPT !.retailInterestIndicator = one] : one \in Sample(1) }
        \cup { [ZeroRoundLotFinraAdfQuoteMessage EXCEPT !.settlementCondition = one] : one \in Sample(1) }
        \cup { [ZeroRoundLotFinraAdfQuoteMessage EXCEPT !.marketCondition = one] : one \in Sample(1) }
        \cup { [ZeroRoundLotFinraAdfQuoteMessage EXCEPT !.finraMarketMakerId = one] : one \in Sample(4) }
        \cup { [ZeroRoundLotFinraAdfQuoteMessage EXCEPT !.finraBestBidQuoteCondition = one] : one \in Sample(1) }
        \cup { [ZeroRoundLotFinraAdfQuoteMessage EXCEPT !.finraBestBidPrice = one] : one \in Sample(8) }
        \cup { [ZeroRoundLotFinraAdfQuoteMessage EXCEPT !.finraBestBidSize = one] : one \in Sample(4) }
        \cup { [ZeroRoundLotFinraAdfQuoteMessage EXCEPT !.finraBestBidMarketMakerId = one] : one \in Sample(4) }
        \cup { [ZeroRoundLotFinraAdfQuoteMessage EXCEPT !.finraBestOfferQuoteCondition = one] : one \in Sample(1) }
        \cup { [ZeroRoundLotFinraAdfQuoteMessage EXCEPT !.finraBestOfferPrice = one] : one \in Sample(8) }
        \cup { [ZeroRoundLotFinraAdfQuoteMessage EXCEPT !.finraBestOfferSize = one] : one \in Sample(4) }
        \cup { [ZeroRoundLotFinraAdfQuoteMessage EXCEPT !.finraBestOfferMarketMakerId = one] : one \in Sample(4) }
        \cup { [ZeroRoundLotFinraAdfQuoteMessage EXCEPT !.timestamp2 = one] : one \in CheckedTimestamp24 }
        \cup { [ZeroRoundLotFinraAdfQuoteMessage EXCEPT !.sipGeneratedMessageIdentifier = one] : one \in Sample(1) }
        \cup { [ZeroRoundLotFinraAdfQuoteMessage EXCEPT !.finraBboLuldIndicator = one] : one \in Sample(1) }
        \cup { [ZeroRoundLotFinraAdfQuoteMessage EXCEPT !.nationalBboLuldIndicator = one] : one \in Sample(1) }
        \cup { [ZeroRoundLotFinraAdfQuoteMessage EXCEPT !.clearPriorOddLotQuotes = one] : one \in Sample(1) }
        \cup { [ZeroRoundLotFinraAdfQuoteMessage EXCEPT !.nationalBboIndicatorChoice = one] : one \in CheckedNationalBboIndicatorChoice6 }
        \cup { [ZeroRoundLotFinraAdfQuoteMessage EXCEPT !.oddLotBidExtendedQuoteAppendage = one] : one \in SampleLists(OneOddLotBidExtendedQuoteAppendage3) }
        \cup { [ZeroRoundLotFinraAdfQuoteMessage EXCEPT !.oddLotOfferExtendedQuoteAppendage = one] : one \in SampleLists(OneOddLotOfferExtendedQuoteAppendage3) }
        \cup { [ZeroRoundLotFinraAdfQuoteMessage EXCEPT !.boloIndicatorChoice = one] : one \in CheckedBoloIndicatorChoice3 }

(***************************************************************************)
(* Timestamp 1: 8 bytes                                                    *)
(***************************************************************************)

Timestamp118 ==
    [ seconds     : Sample(4),
      nanoseconds : Sample(4) ]

EncodeTimestamp118(message) ==
    message.seconds
        \o message.nanoseconds

DecodeTimestamp118(bytes) ==
    LET seconds == ReadBytes(bytes, 4) IN IF ~seconds.ok THEN Fail ELSE
    LET nanoseconds == ReadBytes(seconds.rest, 4) IN IF ~nanoseconds.ok THEN Fail ELSE
    Ok([ seconds     |-> seconds.value,
         nanoseconds |-> nanoseconds.value ], nanoseconds.rest)

ZeroTimestamp118 ==
    [ seconds     |-> [i \in 1 .. 4 |-> 0],
      nanoseconds |-> [i \in 1 .. 4 |-> 0] ]

(* Timestamp 1 at zero, then each field in turn at the values it is checked at *)
CheckedTimestamp118 ==
    { ZeroTimestamp118 }
        \cup { [ZeroTimestamp118 EXCEPT !.seconds = one] : one \in Sample(4) }
        \cup { [ZeroTimestamp118 EXCEPT !.nanoseconds = one] : one \in Sample(4) }

(***************************************************************************)
(* Odd Lot Bid Short Quote Appendage: 4 bytes                              *)
(***************************************************************************)

OddLotBidShortQuoteAppendage ==
    [ oddLotQuoteParticipantId : Sample(1),
      oddLotQuotePriceShort    : Sample(2),
      oddLotQuoteSize          : Sample(1) ]

EncodeOddLotBidShortQuoteAppendage(message) ==
    message.oddLotQuoteParticipantId
        \o message.oddLotQuotePriceShort
        \o message.oddLotQuoteSize

DecodeOddLotBidShortQuoteAppendage(bytes) ==
    LET oddLotQuoteParticipantId == ReadBytes(bytes, 1) IN IF ~oddLotQuoteParticipantId.ok THEN Fail ELSE
    LET oddLotQuotePriceShort == ReadBytes(oddLotQuoteParticipantId.rest, 2) IN IF ~oddLotQuotePriceShort.ok THEN Fail ELSE
    LET oddLotQuoteSize == ReadBytes(oddLotQuotePriceShort.rest, 1) IN IF ~oddLotQuoteSize.ok THEN Fail ELSE
    Ok([ oddLotQuoteParticipantId |-> oddLotQuoteParticipantId.value,
         oddLotQuotePriceShort    |-> oddLotQuotePriceShort.value,
         oddLotQuoteSize          |-> oddLotQuoteSize.value ], oddLotQuoteSize.rest)

ZeroOddLotBidShortQuoteAppendage ==
    [ oddLotQuoteParticipantId |-> [i \in 1 .. 1 |-> 0],
      oddLotQuotePriceShort    |-> [i \in 1 .. 2 |-> 0],
      oddLotQuoteSize          |-> [i \in 1 .. 1 |-> 0] ]

(* Odd Lot Bid Short Quote Appendage at zero, then each field in turn at the values it is checked at *)
CheckedOddLotBidShortQuoteAppendage ==
    { ZeroOddLotBidShortQuoteAppendage }
        \cup { [ZeroOddLotBidShortQuoteAppendage EXCEPT !.oddLotQuoteParticipantId = one] : one \in Sample(1) }
        \cup { [ZeroOddLotBidShortQuoteAppendage EXCEPT !.oddLotQuotePriceShort = one] : one \in Sample(2) }
        \cup { [ZeroOddLotBidShortQuoteAppendage EXCEPT !.oddLotQuoteSize = one] : one \in Sample(1) }

(* A run of Odd Lot Bid Short Quote Appendage, written one after another *)
RECURSIVE EncodeOddLotBidShortQuoteAppendageList(_)
EncodeOddLotBidShortQuoteAppendageList(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeOddLotBidShortQuoteAppendage(Head(messages)) \o EncodeOddLotBidShortQuoteAppendageList(Tail(messages))

(* As many Odd Lot Bid Short Quote Appendage as the field that counts them says *)
RECURSIVE ReadOddLotBidShortQuoteAppendageList(_, _)
ReadOddLotBidShortQuoteAppendageList(bytes, count) ==
    IF count = 0
    THEN Ok(<< >>, bytes)
    ELSE LET one == DecodeOddLotBidShortQuoteAppendage(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadOddLotBidShortQuoteAppendageList(one.rest, count - 1)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Odd Lot Bid Short Quote Appendage of each kind, for the lists that carry them *)
OneOddLotBidShortQuoteAppendage == { ZeroOddLotBidShortQuoteAppendage }

(***************************************************************************)
(* Odd Lot Offer Short Quote Appendage: 4 bytes                            *)
(***************************************************************************)

OddLotOfferShortQuoteAppendage ==
    [ oddLotQuoteParticipantId : Sample(1),
      oddLotQuotePriceShort    : Sample(2),
      oddLotQuoteSize          : Sample(1) ]

EncodeOddLotOfferShortQuoteAppendage(message) ==
    message.oddLotQuoteParticipantId
        \o message.oddLotQuotePriceShort
        \o message.oddLotQuoteSize

DecodeOddLotOfferShortQuoteAppendage(bytes) ==
    LET oddLotQuoteParticipantId == ReadBytes(bytes, 1) IN IF ~oddLotQuoteParticipantId.ok THEN Fail ELSE
    LET oddLotQuotePriceShort == ReadBytes(oddLotQuoteParticipantId.rest, 2) IN IF ~oddLotQuotePriceShort.ok THEN Fail ELSE
    LET oddLotQuoteSize == ReadBytes(oddLotQuotePriceShort.rest, 1) IN IF ~oddLotQuoteSize.ok THEN Fail ELSE
    Ok([ oddLotQuoteParticipantId |-> oddLotQuoteParticipantId.value,
         oddLotQuotePriceShort    |-> oddLotQuotePriceShort.value,
         oddLotQuoteSize          |-> oddLotQuoteSize.value ], oddLotQuoteSize.rest)

ZeroOddLotOfferShortQuoteAppendage ==
    [ oddLotQuoteParticipantId |-> [i \in 1 .. 1 |-> 0],
      oddLotQuotePriceShort    |-> [i \in 1 .. 2 |-> 0],
      oddLotQuoteSize          |-> [i \in 1 .. 1 |-> 0] ]

(* Odd Lot Offer Short Quote Appendage at zero, then each field in turn at the values it is checked at *)
CheckedOddLotOfferShortQuoteAppendage ==
    { ZeroOddLotOfferShortQuoteAppendage }
        \cup { [ZeroOddLotOfferShortQuoteAppendage EXCEPT !.oddLotQuoteParticipantId = one] : one \in Sample(1) }
        \cup { [ZeroOddLotOfferShortQuoteAppendage EXCEPT !.oddLotQuotePriceShort = one] : one \in Sample(2) }
        \cup { [ZeroOddLotOfferShortQuoteAppendage EXCEPT !.oddLotQuoteSize = one] : one \in Sample(1) }

(* A run of Odd Lot Offer Short Quote Appendage, written one after another *)
RECURSIVE EncodeOddLotOfferShortQuoteAppendageList(_)
EncodeOddLotOfferShortQuoteAppendageList(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeOddLotOfferShortQuoteAppendage(Head(messages)) \o EncodeOddLotOfferShortQuoteAppendageList(Tail(messages))

(* As many Odd Lot Offer Short Quote Appendage as the field that counts them says *)
RECURSIVE ReadOddLotOfferShortQuoteAppendageList(_, _)
ReadOddLotOfferShortQuoteAppendageList(bytes, count) ==
    IF count = 0
    THEN Ok(<< >>, bytes)
    ELSE LET one == DecodeOddLotOfferShortQuoteAppendage(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadOddLotOfferShortQuoteAppendageList(one.rest, count - 1)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Odd Lot Offer Short Quote Appendage of each kind, for the lists that carry them *)
OneOddLotOfferShortQuoteAppendage == { ZeroOddLotOfferShortQuoteAppendage }

(***************************************************************************)
(* Best Odd Lot Bid Appendage: 14 bytes                                    *)
(***************************************************************************)

BestOddLotBidAppendage4 ==
    [ oddLotBestBidParticipantId      : Sample(1),
      oddLotBestBidQuotePrice         : Sample(8),
      oddLotBestBidQuoteSize          : Sample(1),
      oddLotFinraBestBidMarketMakerId : Sample(4) ]

EncodeBestOddLotBidAppendage4(message) ==
    message.oddLotBestBidParticipantId
        \o message.oddLotBestBidQuotePrice
        \o message.oddLotBestBidQuoteSize
        \o message.oddLotFinraBestBidMarketMakerId

DecodeBestOddLotBidAppendage4(bytes) ==
    LET oddLotBestBidParticipantId == ReadBytes(bytes, 1) IN IF ~oddLotBestBidParticipantId.ok THEN Fail ELSE
    LET oddLotBestBidQuotePrice == ReadBytes(oddLotBestBidParticipantId.rest, 8) IN IF ~oddLotBestBidQuotePrice.ok THEN Fail ELSE
    LET oddLotBestBidQuoteSize == ReadBytes(oddLotBestBidQuotePrice.rest, 1) IN IF ~oddLotBestBidQuoteSize.ok THEN Fail ELSE
    LET oddLotFinraBestBidMarketMakerId == ReadBytes(oddLotBestBidQuoteSize.rest, 4) IN IF ~oddLotFinraBestBidMarketMakerId.ok THEN Fail ELSE
    Ok([ oddLotBestBidParticipantId      |-> oddLotBestBidParticipantId.value,
         oddLotBestBidQuotePrice         |-> oddLotBestBidQuotePrice.value,
         oddLotBestBidQuoteSize          |-> oddLotBestBidQuoteSize.value,
         oddLotFinraBestBidMarketMakerId |-> oddLotFinraBestBidMarketMakerId.value ], oddLotFinraBestBidMarketMakerId.rest)

ZeroBestOddLotBidAppendage4 ==
    [ oddLotBestBidParticipantId      |-> [i \in 1 .. 1 |-> 0],
      oddLotBestBidQuotePrice         |-> [i \in 1 .. 8 |-> 0],
      oddLotBestBidQuoteSize          |-> [i \in 1 .. 1 |-> 0],
      oddLotFinraBestBidMarketMakerId |-> [i \in 1 .. 4 |-> 0] ]

(* Best Odd Lot Bid Appendage at zero, then each field in turn at the values it is checked at *)
CheckedBestOddLotBidAppendage4 ==
    { ZeroBestOddLotBidAppendage4 }
        \cup { [ZeroBestOddLotBidAppendage4 EXCEPT !.oddLotBestBidParticipantId = one] : one \in Sample(1) }
        \cup { [ZeroBestOddLotBidAppendage4 EXCEPT !.oddLotBestBidQuotePrice = one] : one \in Sample(8) }
        \cup { [ZeroBestOddLotBidAppendage4 EXCEPT !.oddLotBestBidQuoteSize = one] : one \in Sample(1) }
        \cup { [ZeroBestOddLotBidAppendage4 EXCEPT !.oddLotFinraBestBidMarketMakerId = one] : one \in Sample(4) }

(***************************************************************************)
(* Best Odd Lot Offer Appendage: 14 bytes                                  *)
(***************************************************************************)

BestOddLotOfferAppendage4 ==
    [ oddLotBestOfferParticipantId      : Sample(1),
      oddLotBestOfferQuotePrice         : Sample(8),
      oddLotBestOfferQuoteSize          : Sample(1),
      oddLotFinraBestOfferMarketMakerId : Sample(4) ]

EncodeBestOddLotOfferAppendage4(message) ==
    message.oddLotBestOfferParticipantId
        \o message.oddLotBestOfferQuotePrice
        \o message.oddLotBestOfferQuoteSize
        \o message.oddLotFinraBestOfferMarketMakerId

DecodeBestOddLotOfferAppendage4(bytes) ==
    LET oddLotBestOfferParticipantId == ReadBytes(bytes, 1) IN IF ~oddLotBestOfferParticipantId.ok THEN Fail ELSE
    LET oddLotBestOfferQuotePrice == ReadBytes(oddLotBestOfferParticipantId.rest, 8) IN IF ~oddLotBestOfferQuotePrice.ok THEN Fail ELSE
    LET oddLotBestOfferQuoteSize == ReadBytes(oddLotBestOfferQuotePrice.rest, 1) IN IF ~oddLotBestOfferQuoteSize.ok THEN Fail ELSE
    LET oddLotFinraBestOfferMarketMakerId == ReadBytes(oddLotBestOfferQuoteSize.rest, 4) IN IF ~oddLotFinraBestOfferMarketMakerId.ok THEN Fail ELSE
    Ok([ oddLotBestOfferParticipantId      |-> oddLotBestOfferParticipantId.value,
         oddLotBestOfferQuotePrice         |-> oddLotBestOfferQuotePrice.value,
         oddLotBestOfferQuoteSize          |-> oddLotBestOfferQuoteSize.value,
         oddLotFinraBestOfferMarketMakerId |-> oddLotFinraBestOfferMarketMakerId.value ], oddLotFinraBestOfferMarketMakerId.rest)

ZeroBestOddLotOfferAppendage4 ==
    [ oddLotBestOfferParticipantId      |-> [i \in 1 .. 1 |-> 0],
      oddLotBestOfferQuotePrice         |-> [i \in 1 .. 8 |-> 0],
      oddLotBestOfferQuoteSize          |-> [i \in 1 .. 1 |-> 0],
      oddLotFinraBestOfferMarketMakerId |-> [i \in 1 .. 4 |-> 0] ]

(* Best Odd Lot Offer Appendage at zero, then each field in turn at the values it is checked at *)
CheckedBestOddLotOfferAppendage4 ==
    { ZeroBestOddLotOfferAppendage4 }
        \cup { [ZeroBestOddLotOfferAppendage4 EXCEPT !.oddLotBestOfferParticipantId = one] : one \in Sample(1) }
        \cup { [ZeroBestOddLotOfferAppendage4 EXCEPT !.oddLotBestOfferQuotePrice = one] : one \in Sample(8) }
        \cup { [ZeroBestOddLotOfferAppendage4 EXCEPT !.oddLotBestOfferQuoteSize = one] : one \in Sample(1) }
        \cup { [ZeroBestOddLotOfferAppendage4 EXCEPT !.oddLotFinraBestOfferMarketMakerId = one] : one \in Sample(4) }

(***************************************************************************)
(* What Bolo Indicator decides is present                                  *)
(***************************************************************************)

BestOddLotBidAppendageCode4 == 77  \* "M"
BestOddLotOfferAppendageCode4 == 67  \* "C"
BoloIndicatorNoneCode4 == 0  \* 

BoloIndicatorChoice4 ==
    [ tag : {BestOddLotBidAppendageCode4}, body : BestOddLotBidAppendage4 ]
        \cup [ tag : {BestOddLotOfferAppendageCode4}, body : BestOddLotOfferAppendage4 ]
        \cup [ tag : {BoloIndicatorNoneCode4}, body : {[empty |-> 0]} ]

EncodeBoloIndicatorChoice4(message) ==
    CASE message.tag = BestOddLotBidAppendageCode4 -> EncodeBestOddLotBidAppendage4(message.body)
      [] message.tag = BestOddLotOfferAppendageCode4 -> EncodeBestOddLotOfferAppendage4(message.body)
      [] OTHER -> << >>

DecodeBoloIndicatorChoice4(tag, bytes) ==
    LET read ==
            CASE tag = BestOddLotBidAppendageCode4 -> DecodeBestOddLotBidAppendage4(bytes)
              [] tag = BestOddLotOfferAppendageCode4 -> DecodeBestOddLotOfferAppendage4(bytes)
              [] OTHER -> Ok([empty |-> 0], bytes)
    IN  IF ~read.ok THEN Fail ELSE Ok([tag |-> tag, body |-> read.value], read.rest)

ZeroBoloIndicatorChoice4 == [tag |-> BestOddLotBidAppendageCode4, body |-> ZeroBestOddLotBidAppendage4]

(* Each Bolo Indicator in turn, at the values the message it names is checked at *)
CheckedBoloIndicatorChoice4 ==
    { [tag |-> BestOddLotBidAppendageCode4, body |-> one] : one \in CheckedBestOddLotBidAppendage4 }
        \cup { [tag |-> BestOddLotOfferAppendageCode4, body |-> one] : one \in CheckedBestOddLotOfferAppendage4 }
        \cup { [tag |-> BoloIndicatorNoneCode4, body |-> [empty |-> 0]] }

(***************************************************************************)
(* Odd Lot Short Quote Message                                             *)
(***************************************************************************)

OddLotShortQuoteMessage ==
    [ participantId                  : Sample(1),
      timestamp1                     : Timestamp118,
      messageId                      : Sample(1),
      transactionId                  : Sample(4),
      participantReferenceNumber     : Sample(8),
      securitySymbol5                : Sample(5),
      clearPriorOddLotQuotes         : Sample(1),
      oddLotBidShortQuoteAppendage   : SampleLists(OneOddLotBidShortQuoteAppendage),
      oddLotOfferShortQuoteAppendage : SampleLists(OneOddLotOfferShortQuoteAppendage),
      boloIndicatorChoice            : BoloIndicatorChoice4 ]

EncodeOddLotShortQuoteMessage(message) ==
    message.participantId
        \o EncodeTimestamp118(message.timestamp1)
        \o message.messageId
        \o message.transactionId
        \o message.participantReferenceNumber
        \o message.securitySymbol5
        \o EncodeUIntBE(message.boloIndicatorChoice.tag, 1)
        \o message.clearPriorOddLotQuotes
        \o EncodeUIntBE(Len(message.oddLotBidShortQuoteAppendage), 1)
        \o EncodeUIntBE(Len(message.oddLotOfferShortQuoteAppendage), 1)
        \o EncodeOddLotBidShortQuoteAppendageList(message.oddLotBidShortQuoteAppendage)
        \o EncodeOddLotOfferShortQuoteAppendageList(message.oddLotOfferShortQuoteAppendage)
        \o EncodeBoloIndicatorChoice4(message.boloIndicatorChoice)

DecodeOddLotShortQuoteMessage(bytes) ==
    LET participantId == ReadBytes(bytes, 1) IN IF ~participantId.ok THEN Fail ELSE
    LET timestamp1 == DecodeTimestamp118(participantId.rest) IN IF ~timestamp1.ok THEN Fail ELSE
    LET messageId == ReadBytes(timestamp1.rest, 1) IN IF ~messageId.ok THEN Fail ELSE
    LET transactionId == ReadBytes(messageId.rest, 4) IN IF ~transactionId.ok THEN Fail ELSE
    LET participantReferenceNumber == ReadBytes(transactionId.rest, 8) IN IF ~participantReferenceNumber.ok THEN Fail ELSE
    LET securitySymbol5 == ReadBytes(participantReferenceNumber.rest, 5) IN IF ~securitySymbol5.ok THEN Fail ELSE
    LET boloIndicator == ReadUIntBE(securitySymbol5.rest, 1) IN IF ~boloIndicator.ok THEN Fail ELSE
    LET clearPriorOddLotQuotes == ReadBytes(boloIndicator.rest, 1) IN IF ~clearPriorOddLotQuotes.ok THEN Fail ELSE
    LET countOfOddLotBidAppendages == ReadUIntBE(clearPriorOddLotQuotes.rest, 1) IN IF ~countOfOddLotBidAppendages.ok THEN Fail ELSE
    LET countOfOddLotOfferAppendages == ReadUIntBE(countOfOddLotBidAppendages.rest, 1) IN IF ~countOfOddLotOfferAppendages.ok THEN Fail ELSE
    LET oddLotBidShortQuoteAppendage == ReadOddLotBidShortQuoteAppendageList(countOfOddLotOfferAppendages.rest, countOfOddLotBidAppendages.value) IN IF ~oddLotBidShortQuoteAppendage.ok THEN Fail ELSE
    LET oddLotOfferShortQuoteAppendage == ReadOddLotOfferShortQuoteAppendageList(oddLotBidShortQuoteAppendage.rest, countOfOddLotOfferAppendages.value) IN IF ~oddLotOfferShortQuoteAppendage.ok THEN Fail ELSE
    LET boloIndicatorChoice == DecodeBoloIndicatorChoice4(boloIndicator.value, oddLotOfferShortQuoteAppendage.rest) IN IF ~boloIndicatorChoice.ok THEN Fail ELSE
    Ok([ participantId                  |-> participantId.value,
         timestamp1                     |-> timestamp1.value,
         messageId                      |-> messageId.value,
         transactionId                  |-> transactionId.value,
         participantReferenceNumber     |-> participantReferenceNumber.value,
         securitySymbol5                |-> securitySymbol5.value,
         clearPriorOddLotQuotes         |-> clearPriorOddLotQuotes.value,
         oddLotBidShortQuoteAppendage   |-> oddLotBidShortQuoteAppendage.value,
         oddLotOfferShortQuoteAppendage |-> oddLotOfferShortQuoteAppendage.value,
         boloIndicatorChoice            |-> boloIndicatorChoice.value ], boloIndicatorChoice.rest)

ZeroOddLotShortQuoteMessage ==
    [ participantId                  |-> [i \in 1 .. 1 |-> 0],
      timestamp1                     |-> ZeroTimestamp118,
      messageId                      |-> [i \in 1 .. 1 |-> 0],
      transactionId                  |-> [i \in 1 .. 4 |-> 0],
      participantReferenceNumber     |-> [i \in 1 .. 8 |-> 0],
      securitySymbol5                |-> [i \in 1 .. 5 |-> 0],
      clearPriorOddLotQuotes         |-> [i \in 1 .. 1 |-> 0],
      oddLotBidShortQuoteAppendage   |-> << >>,
      oddLotOfferShortQuoteAppendage |-> << >>,
      boloIndicatorChoice            |-> ZeroBoloIndicatorChoice4 ]

(* Odd Lot Short Quote Message at zero, then each field in turn at the values it is checked at *)
CheckedOddLotShortQuoteMessage ==
    { ZeroOddLotShortQuoteMessage }
        \cup { [ZeroOddLotShortQuoteMessage EXCEPT !.participantId = one] : one \in Sample(1) }
        \cup { [ZeroOddLotShortQuoteMessage EXCEPT !.timestamp1 = one] : one \in CheckedTimestamp118 }
        \cup { [ZeroOddLotShortQuoteMessage EXCEPT !.messageId = one] : one \in Sample(1) }
        \cup { [ZeroOddLotShortQuoteMessage EXCEPT !.transactionId = one] : one \in Sample(4) }
        \cup { [ZeroOddLotShortQuoteMessage EXCEPT !.participantReferenceNumber = one] : one \in Sample(8) }
        \cup { [ZeroOddLotShortQuoteMessage EXCEPT !.securitySymbol5 = one] : one \in Sample(5) }
        \cup { [ZeroOddLotShortQuoteMessage EXCEPT !.clearPriorOddLotQuotes = one] : one \in Sample(1) }
        \cup { [ZeroOddLotShortQuoteMessage EXCEPT !.oddLotBidShortQuoteAppendage = one] : one \in SampleLists(OneOddLotBidShortQuoteAppendage) }
        \cup { [ZeroOddLotShortQuoteMessage EXCEPT !.oddLotOfferShortQuoteAppendage = one] : one \in SampleLists(OneOddLotOfferShortQuoteAppendage) }
        \cup { [ZeroOddLotShortQuoteMessage EXCEPT !.boloIndicatorChoice = one] : one \in CheckedBoloIndicatorChoice4 }

(***************************************************************************)
(* Timestamp 1: 8 bytes                                                    *)
(***************************************************************************)

Timestamp119 ==
    [ seconds     : Sample(4),
      nanoseconds : Sample(4) ]

EncodeTimestamp119(message) ==
    message.seconds
        \o message.nanoseconds

DecodeTimestamp119(bytes) ==
    LET seconds == ReadBytes(bytes, 4) IN IF ~seconds.ok THEN Fail ELSE
    LET nanoseconds == ReadBytes(seconds.rest, 4) IN IF ~nanoseconds.ok THEN Fail ELSE
    Ok([ seconds     |-> seconds.value,
         nanoseconds |-> nanoseconds.value ], nanoseconds.rest)

ZeroTimestamp119 ==
    [ seconds     |-> [i \in 1 .. 4 |-> 0],
      nanoseconds |-> [i \in 1 .. 4 |-> 0] ]

(* Timestamp 1 at zero, then each field in turn at the values it is checked at *)
CheckedTimestamp119 ==
    { ZeroTimestamp119 }
        \cup { [ZeroTimestamp119 EXCEPT !.seconds = one] : one \in Sample(4) }
        \cup { [ZeroTimestamp119 EXCEPT !.nanoseconds = one] : one \in Sample(4) }

(***************************************************************************)
(* Odd Lot Bid Long Quote Appendage: 10 bytes                              *)
(***************************************************************************)

OddLotBidLongQuoteAppendage ==
    [ oddLotQuoteParticipantId : Sample(1),
      oddLotQuotePriceLong     : Sample(8),
      oddLotQuoteSize          : Sample(1) ]

EncodeOddLotBidLongQuoteAppendage(message) ==
    message.oddLotQuoteParticipantId
        \o message.oddLotQuotePriceLong
        \o message.oddLotQuoteSize

DecodeOddLotBidLongQuoteAppendage(bytes) ==
    LET oddLotQuoteParticipantId == ReadBytes(bytes, 1) IN IF ~oddLotQuoteParticipantId.ok THEN Fail ELSE
    LET oddLotQuotePriceLong == ReadBytes(oddLotQuoteParticipantId.rest, 8) IN IF ~oddLotQuotePriceLong.ok THEN Fail ELSE
    LET oddLotQuoteSize == ReadBytes(oddLotQuotePriceLong.rest, 1) IN IF ~oddLotQuoteSize.ok THEN Fail ELSE
    Ok([ oddLotQuoteParticipantId |-> oddLotQuoteParticipantId.value,
         oddLotQuotePriceLong     |-> oddLotQuotePriceLong.value,
         oddLotQuoteSize          |-> oddLotQuoteSize.value ], oddLotQuoteSize.rest)

ZeroOddLotBidLongQuoteAppendage ==
    [ oddLotQuoteParticipantId |-> [i \in 1 .. 1 |-> 0],
      oddLotQuotePriceLong     |-> [i \in 1 .. 8 |-> 0],
      oddLotQuoteSize          |-> [i \in 1 .. 1 |-> 0] ]

(* Odd Lot Bid Long Quote Appendage at zero, then each field in turn at the values it is checked at *)
CheckedOddLotBidLongQuoteAppendage ==
    { ZeroOddLotBidLongQuoteAppendage }
        \cup { [ZeroOddLotBidLongQuoteAppendage EXCEPT !.oddLotQuoteParticipantId = one] : one \in Sample(1) }
        \cup { [ZeroOddLotBidLongQuoteAppendage EXCEPT !.oddLotQuotePriceLong = one] : one \in Sample(8) }
        \cup { [ZeroOddLotBidLongQuoteAppendage EXCEPT !.oddLotQuoteSize = one] : one \in Sample(1) }

(* A run of Odd Lot Bid Long Quote Appendage, written one after another *)
RECURSIVE EncodeOddLotBidLongQuoteAppendageList(_)
EncodeOddLotBidLongQuoteAppendageList(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeOddLotBidLongQuoteAppendage(Head(messages)) \o EncodeOddLotBidLongQuoteAppendageList(Tail(messages))

(* As many Odd Lot Bid Long Quote Appendage as the field that counts them says *)
RECURSIVE ReadOddLotBidLongQuoteAppendageList(_, _)
ReadOddLotBidLongQuoteAppendageList(bytes, count) ==
    IF count = 0
    THEN Ok(<< >>, bytes)
    ELSE LET one == DecodeOddLotBidLongQuoteAppendage(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadOddLotBidLongQuoteAppendageList(one.rest, count - 1)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Odd Lot Bid Long Quote Appendage of each kind, for the lists that carry them *)
OneOddLotBidLongQuoteAppendage == { ZeroOddLotBidLongQuoteAppendage }

(***************************************************************************)
(* Odd Lot Offer Long Quote Appendage: 10 bytes                            *)
(***************************************************************************)

OddLotOfferLongQuoteAppendage ==
    [ oddLotQuoteParticipantId : Sample(1),
      oddLotQuotePriceLong     : Sample(8),
      oddLotQuoteSize          : Sample(1) ]

EncodeOddLotOfferLongQuoteAppendage(message) ==
    message.oddLotQuoteParticipantId
        \o message.oddLotQuotePriceLong
        \o message.oddLotQuoteSize

DecodeOddLotOfferLongQuoteAppendage(bytes) ==
    LET oddLotQuoteParticipantId == ReadBytes(bytes, 1) IN IF ~oddLotQuoteParticipantId.ok THEN Fail ELSE
    LET oddLotQuotePriceLong == ReadBytes(oddLotQuoteParticipantId.rest, 8) IN IF ~oddLotQuotePriceLong.ok THEN Fail ELSE
    LET oddLotQuoteSize == ReadBytes(oddLotQuotePriceLong.rest, 1) IN IF ~oddLotQuoteSize.ok THEN Fail ELSE
    Ok([ oddLotQuoteParticipantId |-> oddLotQuoteParticipantId.value,
         oddLotQuotePriceLong     |-> oddLotQuotePriceLong.value,
         oddLotQuoteSize          |-> oddLotQuoteSize.value ], oddLotQuoteSize.rest)

ZeroOddLotOfferLongQuoteAppendage ==
    [ oddLotQuoteParticipantId |-> [i \in 1 .. 1 |-> 0],
      oddLotQuotePriceLong     |-> [i \in 1 .. 8 |-> 0],
      oddLotQuoteSize          |-> [i \in 1 .. 1 |-> 0] ]

(* Odd Lot Offer Long Quote Appendage at zero, then each field in turn at the values it is checked at *)
CheckedOddLotOfferLongQuoteAppendage ==
    { ZeroOddLotOfferLongQuoteAppendage }
        \cup { [ZeroOddLotOfferLongQuoteAppendage EXCEPT !.oddLotQuoteParticipantId = one] : one \in Sample(1) }
        \cup { [ZeroOddLotOfferLongQuoteAppendage EXCEPT !.oddLotQuotePriceLong = one] : one \in Sample(8) }
        \cup { [ZeroOddLotOfferLongQuoteAppendage EXCEPT !.oddLotQuoteSize = one] : one \in Sample(1) }

(* A run of Odd Lot Offer Long Quote Appendage, written one after another *)
RECURSIVE EncodeOddLotOfferLongQuoteAppendageList(_)
EncodeOddLotOfferLongQuoteAppendageList(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeOddLotOfferLongQuoteAppendage(Head(messages)) \o EncodeOddLotOfferLongQuoteAppendageList(Tail(messages))

(* As many Odd Lot Offer Long Quote Appendage as the field that counts them says *)
RECURSIVE ReadOddLotOfferLongQuoteAppendageList(_, _)
ReadOddLotOfferLongQuoteAppendageList(bytes, count) ==
    IF count = 0
    THEN Ok(<< >>, bytes)
    ELSE LET one == DecodeOddLotOfferLongQuoteAppendage(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadOddLotOfferLongQuoteAppendageList(one.rest, count - 1)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Odd Lot Offer Long Quote Appendage of each kind, for the lists that carry them *)
OneOddLotOfferLongQuoteAppendage == { ZeroOddLotOfferLongQuoteAppendage }

(***************************************************************************)
(* Best Odd Lot Bid Appendage: 14 bytes                                    *)
(***************************************************************************)

BestOddLotBidAppendage5 ==
    [ oddLotBestBidParticipantId      : Sample(1),
      oddLotBestBidQuotePrice         : Sample(8),
      oddLotBestBidQuoteSize          : Sample(1),
      oddLotFinraBestBidMarketMakerId : Sample(4) ]

EncodeBestOddLotBidAppendage5(message) ==
    message.oddLotBestBidParticipantId
        \o message.oddLotBestBidQuotePrice
        \o message.oddLotBestBidQuoteSize
        \o message.oddLotFinraBestBidMarketMakerId

DecodeBestOddLotBidAppendage5(bytes) ==
    LET oddLotBestBidParticipantId == ReadBytes(bytes, 1) IN IF ~oddLotBestBidParticipantId.ok THEN Fail ELSE
    LET oddLotBestBidQuotePrice == ReadBytes(oddLotBestBidParticipantId.rest, 8) IN IF ~oddLotBestBidQuotePrice.ok THEN Fail ELSE
    LET oddLotBestBidQuoteSize == ReadBytes(oddLotBestBidQuotePrice.rest, 1) IN IF ~oddLotBestBidQuoteSize.ok THEN Fail ELSE
    LET oddLotFinraBestBidMarketMakerId == ReadBytes(oddLotBestBidQuoteSize.rest, 4) IN IF ~oddLotFinraBestBidMarketMakerId.ok THEN Fail ELSE
    Ok([ oddLotBestBidParticipantId      |-> oddLotBestBidParticipantId.value,
         oddLotBestBidQuotePrice         |-> oddLotBestBidQuotePrice.value,
         oddLotBestBidQuoteSize          |-> oddLotBestBidQuoteSize.value,
         oddLotFinraBestBidMarketMakerId |-> oddLotFinraBestBidMarketMakerId.value ], oddLotFinraBestBidMarketMakerId.rest)

ZeroBestOddLotBidAppendage5 ==
    [ oddLotBestBidParticipantId      |-> [i \in 1 .. 1 |-> 0],
      oddLotBestBidQuotePrice         |-> [i \in 1 .. 8 |-> 0],
      oddLotBestBidQuoteSize          |-> [i \in 1 .. 1 |-> 0],
      oddLotFinraBestBidMarketMakerId |-> [i \in 1 .. 4 |-> 0] ]

(* Best Odd Lot Bid Appendage at zero, then each field in turn at the values it is checked at *)
CheckedBestOddLotBidAppendage5 ==
    { ZeroBestOddLotBidAppendage5 }
        \cup { [ZeroBestOddLotBidAppendage5 EXCEPT !.oddLotBestBidParticipantId = one] : one \in Sample(1) }
        \cup { [ZeroBestOddLotBidAppendage5 EXCEPT !.oddLotBestBidQuotePrice = one] : one \in Sample(8) }
        \cup { [ZeroBestOddLotBidAppendage5 EXCEPT !.oddLotBestBidQuoteSize = one] : one \in Sample(1) }
        \cup { [ZeroBestOddLotBidAppendage5 EXCEPT !.oddLotFinraBestBidMarketMakerId = one] : one \in Sample(4) }

(***************************************************************************)
(* Best Odd Lot Offer Appendage: 14 bytes                                  *)
(***************************************************************************)

BestOddLotOfferAppendage5 ==
    [ oddLotBestOfferParticipantId      : Sample(1),
      oddLotBestOfferQuotePrice         : Sample(8),
      oddLotBestOfferQuoteSize          : Sample(1),
      oddLotFinraBestOfferMarketMakerId : Sample(4) ]

EncodeBestOddLotOfferAppendage5(message) ==
    message.oddLotBestOfferParticipantId
        \o message.oddLotBestOfferQuotePrice
        \o message.oddLotBestOfferQuoteSize
        \o message.oddLotFinraBestOfferMarketMakerId

DecodeBestOddLotOfferAppendage5(bytes) ==
    LET oddLotBestOfferParticipantId == ReadBytes(bytes, 1) IN IF ~oddLotBestOfferParticipantId.ok THEN Fail ELSE
    LET oddLotBestOfferQuotePrice == ReadBytes(oddLotBestOfferParticipantId.rest, 8) IN IF ~oddLotBestOfferQuotePrice.ok THEN Fail ELSE
    LET oddLotBestOfferQuoteSize == ReadBytes(oddLotBestOfferQuotePrice.rest, 1) IN IF ~oddLotBestOfferQuoteSize.ok THEN Fail ELSE
    LET oddLotFinraBestOfferMarketMakerId == ReadBytes(oddLotBestOfferQuoteSize.rest, 4) IN IF ~oddLotFinraBestOfferMarketMakerId.ok THEN Fail ELSE
    Ok([ oddLotBestOfferParticipantId      |-> oddLotBestOfferParticipantId.value,
         oddLotBestOfferQuotePrice         |-> oddLotBestOfferQuotePrice.value,
         oddLotBestOfferQuoteSize          |-> oddLotBestOfferQuoteSize.value,
         oddLotFinraBestOfferMarketMakerId |-> oddLotFinraBestOfferMarketMakerId.value ], oddLotFinraBestOfferMarketMakerId.rest)

ZeroBestOddLotOfferAppendage5 ==
    [ oddLotBestOfferParticipantId      |-> [i \in 1 .. 1 |-> 0],
      oddLotBestOfferQuotePrice         |-> [i \in 1 .. 8 |-> 0],
      oddLotBestOfferQuoteSize          |-> [i \in 1 .. 1 |-> 0],
      oddLotFinraBestOfferMarketMakerId |-> [i \in 1 .. 4 |-> 0] ]

(* Best Odd Lot Offer Appendage at zero, then each field in turn at the values it is checked at *)
CheckedBestOddLotOfferAppendage5 ==
    { ZeroBestOddLotOfferAppendage5 }
        \cup { [ZeroBestOddLotOfferAppendage5 EXCEPT !.oddLotBestOfferParticipantId = one] : one \in Sample(1) }
        \cup { [ZeroBestOddLotOfferAppendage5 EXCEPT !.oddLotBestOfferQuotePrice = one] : one \in Sample(8) }
        \cup { [ZeroBestOddLotOfferAppendage5 EXCEPT !.oddLotBestOfferQuoteSize = one] : one \in Sample(1) }
        \cup { [ZeroBestOddLotOfferAppendage5 EXCEPT !.oddLotFinraBestOfferMarketMakerId = one] : one \in Sample(4) }

(***************************************************************************)
(* What Bolo Indicator decides is present                                  *)
(***************************************************************************)

BestOddLotBidAppendageCode5 == 77  \* "M"
BestOddLotOfferAppendageCode5 == 67  \* "C"
BoloIndicatorNoneCode5 == 0  \* 

BoloIndicatorChoice5 ==
    [ tag : {BestOddLotBidAppendageCode5}, body : BestOddLotBidAppendage5 ]
        \cup [ tag : {BestOddLotOfferAppendageCode5}, body : BestOddLotOfferAppendage5 ]
        \cup [ tag : {BoloIndicatorNoneCode5}, body : {[empty |-> 0]} ]

EncodeBoloIndicatorChoice5(message) ==
    CASE message.tag = BestOddLotBidAppendageCode5 -> EncodeBestOddLotBidAppendage5(message.body)
      [] message.tag = BestOddLotOfferAppendageCode5 -> EncodeBestOddLotOfferAppendage5(message.body)
      [] OTHER -> << >>

DecodeBoloIndicatorChoice5(tag, bytes) ==
    LET read ==
            CASE tag = BestOddLotBidAppendageCode5 -> DecodeBestOddLotBidAppendage5(bytes)
              [] tag = BestOddLotOfferAppendageCode5 -> DecodeBestOddLotOfferAppendage5(bytes)
              [] OTHER -> Ok([empty |-> 0], bytes)
    IN  IF ~read.ok THEN Fail ELSE Ok([tag |-> tag, body |-> read.value], read.rest)

ZeroBoloIndicatorChoice5 == [tag |-> BestOddLotBidAppendageCode5, body |-> ZeroBestOddLotBidAppendage5]

(* Each Bolo Indicator in turn, at the values the message it names is checked at *)
CheckedBoloIndicatorChoice5 ==
    { [tag |-> BestOddLotBidAppendageCode5, body |-> one] : one \in CheckedBestOddLotBidAppendage5 }
        \cup { [tag |-> BestOddLotOfferAppendageCode5, body |-> one] : one \in CheckedBestOddLotOfferAppendage5 }
        \cup { [tag |-> BoloIndicatorNoneCode5, body |-> [empty |-> 0]] }

(***************************************************************************)
(* Odd Lot Long Quote Message                                              *)
(***************************************************************************)

OddLotLongQuoteMessage ==
    [ participantId                 : Sample(1),
      timestamp1                    : Timestamp119,
      messageId                     : Sample(1),
      transactionId                 : Sample(4),
      participantReferenceNumber    : Sample(8),
      securitySymbol                : Sample(11),
      clearPriorOddLotQuotes        : Sample(1),
      oddLotBidLongQuoteAppendage   : SampleLists(OneOddLotBidLongQuoteAppendage),
      oddLotOfferLongQuoteAppendage : SampleLists(OneOddLotOfferLongQuoteAppendage),
      boloIndicatorChoice           : BoloIndicatorChoice5 ]

EncodeOddLotLongQuoteMessage(message) ==
    message.participantId
        \o EncodeTimestamp119(message.timestamp1)
        \o message.messageId
        \o message.transactionId
        \o message.participantReferenceNumber
        \o message.securitySymbol
        \o EncodeUIntBE(message.boloIndicatorChoice.tag, 1)
        \o message.clearPriorOddLotQuotes
        \o EncodeUIntBE(Len(message.oddLotBidLongQuoteAppendage), 1)
        \o EncodeUIntBE(Len(message.oddLotOfferLongQuoteAppendage), 1)
        \o EncodeOddLotBidLongQuoteAppendageList(message.oddLotBidLongQuoteAppendage)
        \o EncodeOddLotOfferLongQuoteAppendageList(message.oddLotOfferLongQuoteAppendage)
        \o EncodeBoloIndicatorChoice5(message.boloIndicatorChoice)

DecodeOddLotLongQuoteMessage(bytes) ==
    LET participantId == ReadBytes(bytes, 1) IN IF ~participantId.ok THEN Fail ELSE
    LET timestamp1 == DecodeTimestamp119(participantId.rest) IN IF ~timestamp1.ok THEN Fail ELSE
    LET messageId == ReadBytes(timestamp1.rest, 1) IN IF ~messageId.ok THEN Fail ELSE
    LET transactionId == ReadBytes(messageId.rest, 4) IN IF ~transactionId.ok THEN Fail ELSE
    LET participantReferenceNumber == ReadBytes(transactionId.rest, 8) IN IF ~participantReferenceNumber.ok THEN Fail ELSE
    LET securitySymbol == ReadBytes(participantReferenceNumber.rest, 11) IN IF ~securitySymbol.ok THEN Fail ELSE
    LET boloIndicator == ReadUIntBE(securitySymbol.rest, 1) IN IF ~boloIndicator.ok THEN Fail ELSE
    LET clearPriorOddLotQuotes == ReadBytes(boloIndicator.rest, 1) IN IF ~clearPriorOddLotQuotes.ok THEN Fail ELSE
    LET countOfOddLotBidAppendages == ReadUIntBE(clearPriorOddLotQuotes.rest, 1) IN IF ~countOfOddLotBidAppendages.ok THEN Fail ELSE
    LET countOfOddLotOfferAppendages == ReadUIntBE(countOfOddLotBidAppendages.rest, 1) IN IF ~countOfOddLotOfferAppendages.ok THEN Fail ELSE
    LET oddLotBidLongQuoteAppendage == ReadOddLotBidLongQuoteAppendageList(countOfOddLotOfferAppendages.rest, countOfOddLotBidAppendages.value) IN IF ~oddLotBidLongQuoteAppendage.ok THEN Fail ELSE
    LET oddLotOfferLongQuoteAppendage == ReadOddLotOfferLongQuoteAppendageList(oddLotBidLongQuoteAppendage.rest, countOfOddLotOfferAppendages.value) IN IF ~oddLotOfferLongQuoteAppendage.ok THEN Fail ELSE
    LET boloIndicatorChoice == DecodeBoloIndicatorChoice5(boloIndicator.value, oddLotOfferLongQuoteAppendage.rest) IN IF ~boloIndicatorChoice.ok THEN Fail ELSE
    Ok([ participantId                 |-> participantId.value,
         timestamp1                    |-> timestamp1.value,
         messageId                     |-> messageId.value,
         transactionId                 |-> transactionId.value,
         participantReferenceNumber    |-> participantReferenceNumber.value,
         securitySymbol                |-> securitySymbol.value,
         clearPriorOddLotQuotes        |-> clearPriorOddLotQuotes.value,
         oddLotBidLongQuoteAppendage   |-> oddLotBidLongQuoteAppendage.value,
         oddLotOfferLongQuoteAppendage |-> oddLotOfferLongQuoteAppendage.value,
         boloIndicatorChoice           |-> boloIndicatorChoice.value ], boloIndicatorChoice.rest)

ZeroOddLotLongQuoteMessage ==
    [ participantId                 |-> [i \in 1 .. 1 |-> 0],
      timestamp1                    |-> ZeroTimestamp119,
      messageId                     |-> [i \in 1 .. 1 |-> 0],
      transactionId                 |-> [i \in 1 .. 4 |-> 0],
      participantReferenceNumber    |-> [i \in 1 .. 8 |-> 0],
      securitySymbol                |-> [i \in 1 .. 11 |-> 0],
      clearPriorOddLotQuotes        |-> [i \in 1 .. 1 |-> 0],
      oddLotBidLongQuoteAppendage   |-> << >>,
      oddLotOfferLongQuoteAppendage |-> << >>,
      boloIndicatorChoice           |-> ZeroBoloIndicatorChoice5 ]

(* Odd Lot Long Quote Message at zero, then each field in turn at the values it is checked at *)
CheckedOddLotLongQuoteMessage ==
    { ZeroOddLotLongQuoteMessage }
        \cup { [ZeroOddLotLongQuoteMessage EXCEPT !.participantId = one] : one \in Sample(1) }
        \cup { [ZeroOddLotLongQuoteMessage EXCEPT !.timestamp1 = one] : one \in CheckedTimestamp119 }
        \cup { [ZeroOddLotLongQuoteMessage EXCEPT !.messageId = one] : one \in Sample(1) }
        \cup { [ZeroOddLotLongQuoteMessage EXCEPT !.transactionId = one] : one \in Sample(4) }
        \cup { [ZeroOddLotLongQuoteMessage EXCEPT !.participantReferenceNumber = one] : one \in Sample(8) }
        \cup { [ZeroOddLotLongQuoteMessage EXCEPT !.securitySymbol = one] : one \in Sample(11) }
        \cup { [ZeroOddLotLongQuoteMessage EXCEPT !.clearPriorOddLotQuotes = one] : one \in Sample(1) }
        \cup { [ZeroOddLotLongQuoteMessage EXCEPT !.oddLotBidLongQuoteAppendage = one] : one \in SampleLists(OneOddLotBidLongQuoteAppendage) }
        \cup { [ZeroOddLotLongQuoteMessage EXCEPT !.oddLotOfferLongQuoteAppendage = one] : one \in SampleLists(OneOddLotOfferLongQuoteAppendage) }
        \cup { [ZeroOddLotLongQuoteMessage EXCEPT !.boloIndicatorChoice = one] : one \in CheckedBoloIndicatorChoice5 }

(***************************************************************************)
(* Timestamp 1: 8 bytes                                                    *)
(***************************************************************************)

Timestamp120 ==
    [ seconds     : Sample(4),
      nanoseconds : Sample(4) ]

EncodeTimestamp120(message) ==
    message.seconds
        \o message.nanoseconds

DecodeTimestamp120(bytes) ==
    LET seconds == ReadBytes(bytes, 4) IN IF ~seconds.ok THEN Fail ELSE
    LET nanoseconds == ReadBytes(seconds.rest, 4) IN IF ~nanoseconds.ok THEN Fail ELSE
    Ok([ seconds     |-> seconds.value,
         nanoseconds |-> nanoseconds.value ], nanoseconds.rest)

ZeroTimestamp120 ==
    [ seconds     |-> [i \in 1 .. 4 |-> 0],
      nanoseconds |-> [i \in 1 .. 4 |-> 0] ]

(* Timestamp 1 at zero, then each field in turn at the values it is checked at *)
CheckedTimestamp120 ==
    { ZeroTimestamp120 }
        \cup { [ZeroTimestamp120 EXCEPT !.seconds = one] : one \in Sample(4) }
        \cup { [ZeroTimestamp120 EXCEPT !.nanoseconds = one] : one \in Sample(4) }

(***************************************************************************)
(* Odd Lot Bid Extended Quote Appendage: 14 bytes                          *)
(***************************************************************************)

OddLotBidExtendedQuoteAppendage4 ==
    [ oddLotQuoteParticipantId : Sample(1),
      oddLotQuotePriceLong     : Sample(8),
      oddLotQuoteSize          : Sample(1),
      oddLotFinraMarketMakerId : Sample(4) ]

EncodeOddLotBidExtendedQuoteAppendage4(message) ==
    message.oddLotQuoteParticipantId
        \o message.oddLotQuotePriceLong
        \o message.oddLotQuoteSize
        \o message.oddLotFinraMarketMakerId

DecodeOddLotBidExtendedQuoteAppendage4(bytes) ==
    LET oddLotQuoteParticipantId == ReadBytes(bytes, 1) IN IF ~oddLotQuoteParticipantId.ok THEN Fail ELSE
    LET oddLotQuotePriceLong == ReadBytes(oddLotQuoteParticipantId.rest, 8) IN IF ~oddLotQuotePriceLong.ok THEN Fail ELSE
    LET oddLotQuoteSize == ReadBytes(oddLotQuotePriceLong.rest, 1) IN IF ~oddLotQuoteSize.ok THEN Fail ELSE
    LET oddLotFinraMarketMakerId == ReadBytes(oddLotQuoteSize.rest, 4) IN IF ~oddLotFinraMarketMakerId.ok THEN Fail ELSE
    Ok([ oddLotQuoteParticipantId |-> oddLotQuoteParticipantId.value,
         oddLotQuotePriceLong     |-> oddLotQuotePriceLong.value,
         oddLotQuoteSize          |-> oddLotQuoteSize.value,
         oddLotFinraMarketMakerId |-> oddLotFinraMarketMakerId.value ], oddLotFinraMarketMakerId.rest)

ZeroOddLotBidExtendedQuoteAppendage4 ==
    [ oddLotQuoteParticipantId |-> [i \in 1 .. 1 |-> 0],
      oddLotQuotePriceLong     |-> [i \in 1 .. 8 |-> 0],
      oddLotQuoteSize          |-> [i \in 1 .. 1 |-> 0],
      oddLotFinraMarketMakerId |-> [i \in 1 .. 4 |-> 0] ]

(* Odd Lot Bid Extended Quote Appendage at zero, then each field in turn at the values it is checked at *)
CheckedOddLotBidExtendedQuoteAppendage4 ==
    { ZeroOddLotBidExtendedQuoteAppendage4 }
        \cup { [ZeroOddLotBidExtendedQuoteAppendage4 EXCEPT !.oddLotQuoteParticipantId = one] : one \in Sample(1) }
        \cup { [ZeroOddLotBidExtendedQuoteAppendage4 EXCEPT !.oddLotQuotePriceLong = one] : one \in Sample(8) }
        \cup { [ZeroOddLotBidExtendedQuoteAppendage4 EXCEPT !.oddLotQuoteSize = one] : one \in Sample(1) }
        \cup { [ZeroOddLotBidExtendedQuoteAppendage4 EXCEPT !.oddLotFinraMarketMakerId = one] : one \in Sample(4) }

(* A run of Odd Lot Bid Extended Quote Appendage, written one after another *)
RECURSIVE EncodeOddLotBidExtendedQuoteAppendage4List(_)
EncodeOddLotBidExtendedQuoteAppendage4List(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeOddLotBidExtendedQuoteAppendage4(Head(messages)) \o EncodeOddLotBidExtendedQuoteAppendage4List(Tail(messages))

(* As many Odd Lot Bid Extended Quote Appendage as the field that counts them says *)
RECURSIVE ReadOddLotBidExtendedQuoteAppendage4List(_, _)
ReadOddLotBidExtendedQuoteAppendage4List(bytes, count) ==
    IF count = 0
    THEN Ok(<< >>, bytes)
    ELSE LET one == DecodeOddLotBidExtendedQuoteAppendage4(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadOddLotBidExtendedQuoteAppendage4List(one.rest, count - 1)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Odd Lot Bid Extended Quote Appendage of each kind, for the lists that carry them *)
OneOddLotBidExtendedQuoteAppendage4 == { ZeroOddLotBidExtendedQuoteAppendage4 }

(***************************************************************************)
(* Odd Lot Offer Extended Quote Appendage: 14 bytes                        *)
(***************************************************************************)

OddLotOfferExtendedQuoteAppendage4 ==
    [ oddLotQuoteParticipantId : Sample(1),
      oddLotQuotePriceLong     : Sample(8),
      oddLotQuoteSize          : Sample(1),
      oddLotFinraMarketMakerId : Sample(4) ]

EncodeOddLotOfferExtendedQuoteAppendage4(message) ==
    message.oddLotQuoteParticipantId
        \o message.oddLotQuotePriceLong
        \o message.oddLotQuoteSize
        \o message.oddLotFinraMarketMakerId

DecodeOddLotOfferExtendedQuoteAppendage4(bytes) ==
    LET oddLotQuoteParticipantId == ReadBytes(bytes, 1) IN IF ~oddLotQuoteParticipantId.ok THEN Fail ELSE
    LET oddLotQuotePriceLong == ReadBytes(oddLotQuoteParticipantId.rest, 8) IN IF ~oddLotQuotePriceLong.ok THEN Fail ELSE
    LET oddLotQuoteSize == ReadBytes(oddLotQuotePriceLong.rest, 1) IN IF ~oddLotQuoteSize.ok THEN Fail ELSE
    LET oddLotFinraMarketMakerId == ReadBytes(oddLotQuoteSize.rest, 4) IN IF ~oddLotFinraMarketMakerId.ok THEN Fail ELSE
    Ok([ oddLotQuoteParticipantId |-> oddLotQuoteParticipantId.value,
         oddLotQuotePriceLong     |-> oddLotQuotePriceLong.value,
         oddLotQuoteSize          |-> oddLotQuoteSize.value,
         oddLotFinraMarketMakerId |-> oddLotFinraMarketMakerId.value ], oddLotFinraMarketMakerId.rest)

ZeroOddLotOfferExtendedQuoteAppendage4 ==
    [ oddLotQuoteParticipantId |-> [i \in 1 .. 1 |-> 0],
      oddLotQuotePriceLong     |-> [i \in 1 .. 8 |-> 0],
      oddLotQuoteSize          |-> [i \in 1 .. 1 |-> 0],
      oddLotFinraMarketMakerId |-> [i \in 1 .. 4 |-> 0] ]

(* Odd Lot Offer Extended Quote Appendage at zero, then each field in turn at the values it is checked at *)
CheckedOddLotOfferExtendedQuoteAppendage4 ==
    { ZeroOddLotOfferExtendedQuoteAppendage4 }
        \cup { [ZeroOddLotOfferExtendedQuoteAppendage4 EXCEPT !.oddLotQuoteParticipantId = one] : one \in Sample(1) }
        \cup { [ZeroOddLotOfferExtendedQuoteAppendage4 EXCEPT !.oddLotQuotePriceLong = one] : one \in Sample(8) }
        \cup { [ZeroOddLotOfferExtendedQuoteAppendage4 EXCEPT !.oddLotQuoteSize = one] : one \in Sample(1) }
        \cup { [ZeroOddLotOfferExtendedQuoteAppendage4 EXCEPT !.oddLotFinraMarketMakerId = one] : one \in Sample(4) }

(* A run of Odd Lot Offer Extended Quote Appendage, written one after another *)
RECURSIVE EncodeOddLotOfferExtendedQuoteAppendage4List(_)
EncodeOddLotOfferExtendedQuoteAppendage4List(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeOddLotOfferExtendedQuoteAppendage4(Head(messages)) \o EncodeOddLotOfferExtendedQuoteAppendage4List(Tail(messages))

(* As many Odd Lot Offer Extended Quote Appendage as the field that counts them says *)
RECURSIVE ReadOddLotOfferExtendedQuoteAppendage4List(_, _)
ReadOddLotOfferExtendedQuoteAppendage4List(bytes, count) ==
    IF count = 0
    THEN Ok(<< >>, bytes)
    ELSE LET one == DecodeOddLotOfferExtendedQuoteAppendage4(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadOddLotOfferExtendedQuoteAppendage4List(one.rest, count - 1)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Odd Lot Offer Extended Quote Appendage of each kind, for the lists that carry them *)
OneOddLotOfferExtendedQuoteAppendage4 == { ZeroOddLotOfferExtendedQuoteAppendage4 }

(***************************************************************************)
(* Best Odd Lot Bid Appendage: 14 bytes                                    *)
(***************************************************************************)

BestOddLotBidAppendage6 ==
    [ oddLotBestBidParticipantId      : Sample(1),
      oddLotBestBidQuotePrice         : Sample(8),
      oddLotBestBidQuoteSize          : Sample(1),
      oddLotFinraBestBidMarketMakerId : Sample(4) ]

EncodeBestOddLotBidAppendage6(message) ==
    message.oddLotBestBidParticipantId
        \o message.oddLotBestBidQuotePrice
        \o message.oddLotBestBidQuoteSize
        \o message.oddLotFinraBestBidMarketMakerId

DecodeBestOddLotBidAppendage6(bytes) ==
    LET oddLotBestBidParticipantId == ReadBytes(bytes, 1) IN IF ~oddLotBestBidParticipantId.ok THEN Fail ELSE
    LET oddLotBestBidQuotePrice == ReadBytes(oddLotBestBidParticipantId.rest, 8) IN IF ~oddLotBestBidQuotePrice.ok THEN Fail ELSE
    LET oddLotBestBidQuoteSize == ReadBytes(oddLotBestBidQuotePrice.rest, 1) IN IF ~oddLotBestBidQuoteSize.ok THEN Fail ELSE
    LET oddLotFinraBestBidMarketMakerId == ReadBytes(oddLotBestBidQuoteSize.rest, 4) IN IF ~oddLotFinraBestBidMarketMakerId.ok THEN Fail ELSE
    Ok([ oddLotBestBidParticipantId      |-> oddLotBestBidParticipantId.value,
         oddLotBestBidQuotePrice         |-> oddLotBestBidQuotePrice.value,
         oddLotBestBidQuoteSize          |-> oddLotBestBidQuoteSize.value,
         oddLotFinraBestBidMarketMakerId |-> oddLotFinraBestBidMarketMakerId.value ], oddLotFinraBestBidMarketMakerId.rest)

ZeroBestOddLotBidAppendage6 ==
    [ oddLotBestBidParticipantId      |-> [i \in 1 .. 1 |-> 0],
      oddLotBestBidQuotePrice         |-> [i \in 1 .. 8 |-> 0],
      oddLotBestBidQuoteSize          |-> [i \in 1 .. 1 |-> 0],
      oddLotFinraBestBidMarketMakerId |-> [i \in 1 .. 4 |-> 0] ]

(* Best Odd Lot Bid Appendage at zero, then each field in turn at the values it is checked at *)
CheckedBestOddLotBidAppendage6 ==
    { ZeroBestOddLotBidAppendage6 }
        \cup { [ZeroBestOddLotBidAppendage6 EXCEPT !.oddLotBestBidParticipantId = one] : one \in Sample(1) }
        \cup { [ZeroBestOddLotBidAppendage6 EXCEPT !.oddLotBestBidQuotePrice = one] : one \in Sample(8) }
        \cup { [ZeroBestOddLotBidAppendage6 EXCEPT !.oddLotBestBidQuoteSize = one] : one \in Sample(1) }
        \cup { [ZeroBestOddLotBidAppendage6 EXCEPT !.oddLotFinraBestBidMarketMakerId = one] : one \in Sample(4) }

(***************************************************************************)
(* Best Odd Lot Offer Appendage: 14 bytes                                  *)
(***************************************************************************)

BestOddLotOfferAppendage6 ==
    [ oddLotBestOfferParticipantId      : Sample(1),
      oddLotBestOfferQuotePrice         : Sample(8),
      oddLotBestOfferQuoteSize          : Sample(1),
      oddLotFinraBestOfferMarketMakerId : Sample(4) ]

EncodeBestOddLotOfferAppendage6(message) ==
    message.oddLotBestOfferParticipantId
        \o message.oddLotBestOfferQuotePrice
        \o message.oddLotBestOfferQuoteSize
        \o message.oddLotFinraBestOfferMarketMakerId

DecodeBestOddLotOfferAppendage6(bytes) ==
    LET oddLotBestOfferParticipantId == ReadBytes(bytes, 1) IN IF ~oddLotBestOfferParticipantId.ok THEN Fail ELSE
    LET oddLotBestOfferQuotePrice == ReadBytes(oddLotBestOfferParticipantId.rest, 8) IN IF ~oddLotBestOfferQuotePrice.ok THEN Fail ELSE
    LET oddLotBestOfferQuoteSize == ReadBytes(oddLotBestOfferQuotePrice.rest, 1) IN IF ~oddLotBestOfferQuoteSize.ok THEN Fail ELSE
    LET oddLotFinraBestOfferMarketMakerId == ReadBytes(oddLotBestOfferQuoteSize.rest, 4) IN IF ~oddLotFinraBestOfferMarketMakerId.ok THEN Fail ELSE
    Ok([ oddLotBestOfferParticipantId      |-> oddLotBestOfferParticipantId.value,
         oddLotBestOfferQuotePrice         |-> oddLotBestOfferQuotePrice.value,
         oddLotBestOfferQuoteSize          |-> oddLotBestOfferQuoteSize.value,
         oddLotFinraBestOfferMarketMakerId |-> oddLotFinraBestOfferMarketMakerId.value ], oddLotFinraBestOfferMarketMakerId.rest)

ZeroBestOddLotOfferAppendage6 ==
    [ oddLotBestOfferParticipantId      |-> [i \in 1 .. 1 |-> 0],
      oddLotBestOfferQuotePrice         |-> [i \in 1 .. 8 |-> 0],
      oddLotBestOfferQuoteSize          |-> [i \in 1 .. 1 |-> 0],
      oddLotFinraBestOfferMarketMakerId |-> [i \in 1 .. 4 |-> 0] ]

(* Best Odd Lot Offer Appendage at zero, then each field in turn at the values it is checked at *)
CheckedBestOddLotOfferAppendage6 ==
    { ZeroBestOddLotOfferAppendage6 }
        \cup { [ZeroBestOddLotOfferAppendage6 EXCEPT !.oddLotBestOfferParticipantId = one] : one \in Sample(1) }
        \cup { [ZeroBestOddLotOfferAppendage6 EXCEPT !.oddLotBestOfferQuotePrice = one] : one \in Sample(8) }
        \cup { [ZeroBestOddLotOfferAppendage6 EXCEPT !.oddLotBestOfferQuoteSize = one] : one \in Sample(1) }
        \cup { [ZeroBestOddLotOfferAppendage6 EXCEPT !.oddLotFinraBestOfferMarketMakerId = one] : one \in Sample(4) }

(***************************************************************************)
(* What Bolo Indicator decides is present                                  *)
(***************************************************************************)

BestOddLotBidAppendageCode6 == 77  \* "M"
BestOddLotOfferAppendageCode6 == 67  \* "C"
BoloIndicatorNoneCode6 == 0  \* 

BoloIndicatorChoice6 ==
    [ tag : {BestOddLotBidAppendageCode6}, body : BestOddLotBidAppendage6 ]
        \cup [ tag : {BestOddLotOfferAppendageCode6}, body : BestOddLotOfferAppendage6 ]
        \cup [ tag : {BoloIndicatorNoneCode6}, body : {[empty |-> 0]} ]

EncodeBoloIndicatorChoice6(message) ==
    CASE message.tag = BestOddLotBidAppendageCode6 -> EncodeBestOddLotBidAppendage6(message.body)
      [] message.tag = BestOddLotOfferAppendageCode6 -> EncodeBestOddLotOfferAppendage6(message.body)
      [] OTHER -> << >>

DecodeBoloIndicatorChoice6(tag, bytes) ==
    LET read ==
            CASE tag = BestOddLotBidAppendageCode6 -> DecodeBestOddLotBidAppendage6(bytes)
              [] tag = BestOddLotOfferAppendageCode6 -> DecodeBestOddLotOfferAppendage6(bytes)
              [] OTHER -> Ok([empty |-> 0], bytes)
    IN  IF ~read.ok THEN Fail ELSE Ok([tag |-> tag, body |-> read.value], read.rest)

ZeroBoloIndicatorChoice6 == [tag |-> BestOddLotBidAppendageCode6, body |-> ZeroBestOddLotBidAppendage6]

(* Each Bolo Indicator in turn, at the values the message it names is checked at *)
CheckedBoloIndicatorChoice6 ==
    { [tag |-> BestOddLotBidAppendageCode6, body |-> one] : one \in CheckedBestOddLotBidAppendage6 }
        \cup { [tag |-> BestOddLotOfferAppendageCode6, body |-> one] : one \in CheckedBestOddLotOfferAppendage6 }
        \cup { [tag |-> BoloIndicatorNoneCode6, body |-> [empty |-> 0]] }

(***************************************************************************)
(* Odd Lot Extended Quote Message                                          *)
(***************************************************************************)

OddLotExtendedQuoteMessage ==
    [ participantId                     : Sample(1),
      timestamp1                        : Timestamp120,
      messageId                         : Sample(1),
      transactionId                     : Sample(4),
      participantReferenceNumber        : Sample(8),
      securitySymbol                    : Sample(11),
      clearPriorOddLotQuotes            : Sample(1),
      oddLotBidExtendedQuoteAppendage   : SampleLists(OneOddLotBidExtendedQuoteAppendage4),
      oddLotOfferExtendedQuoteAppendage : SampleLists(OneOddLotOfferExtendedQuoteAppendage4),
      boloIndicatorChoice               : BoloIndicatorChoice6 ]

EncodeOddLotExtendedQuoteMessage(message) ==
    message.participantId
        \o EncodeTimestamp120(message.timestamp1)
        \o message.messageId
        \o message.transactionId
        \o message.participantReferenceNumber
        \o message.securitySymbol
        \o EncodeUIntBE(message.boloIndicatorChoice.tag, 1)
        \o message.clearPriorOddLotQuotes
        \o EncodeUIntBE(Len(message.oddLotBidExtendedQuoteAppendage), 1)
        \o EncodeUIntBE(Len(message.oddLotOfferExtendedQuoteAppendage), 1)
        \o EncodeOddLotBidExtendedQuoteAppendage4List(message.oddLotBidExtendedQuoteAppendage)
        \o EncodeOddLotOfferExtendedQuoteAppendage4List(message.oddLotOfferExtendedQuoteAppendage)
        \o EncodeBoloIndicatorChoice6(message.boloIndicatorChoice)

DecodeOddLotExtendedQuoteMessage(bytes) ==
    LET participantId == ReadBytes(bytes, 1) IN IF ~participantId.ok THEN Fail ELSE
    LET timestamp1 == DecodeTimestamp120(participantId.rest) IN IF ~timestamp1.ok THEN Fail ELSE
    LET messageId == ReadBytes(timestamp1.rest, 1) IN IF ~messageId.ok THEN Fail ELSE
    LET transactionId == ReadBytes(messageId.rest, 4) IN IF ~transactionId.ok THEN Fail ELSE
    LET participantReferenceNumber == ReadBytes(transactionId.rest, 8) IN IF ~participantReferenceNumber.ok THEN Fail ELSE
    LET securitySymbol == ReadBytes(participantReferenceNumber.rest, 11) IN IF ~securitySymbol.ok THEN Fail ELSE
    LET boloIndicator == ReadUIntBE(securitySymbol.rest, 1) IN IF ~boloIndicator.ok THEN Fail ELSE
    LET clearPriorOddLotQuotes == ReadBytes(boloIndicator.rest, 1) IN IF ~clearPriorOddLotQuotes.ok THEN Fail ELSE
    LET countOfOddLotBidAppendages == ReadUIntBE(clearPriorOddLotQuotes.rest, 1) IN IF ~countOfOddLotBidAppendages.ok THEN Fail ELSE
    LET countOfOddLotOfferAppendages == ReadUIntBE(countOfOddLotBidAppendages.rest, 1) IN IF ~countOfOddLotOfferAppendages.ok THEN Fail ELSE
    LET oddLotBidExtendedQuoteAppendage == ReadOddLotBidExtendedQuoteAppendage4List(countOfOddLotOfferAppendages.rest, countOfOddLotBidAppendages.value) IN IF ~oddLotBidExtendedQuoteAppendage.ok THEN Fail ELSE
    LET oddLotOfferExtendedQuoteAppendage == ReadOddLotOfferExtendedQuoteAppendage4List(oddLotBidExtendedQuoteAppendage.rest, countOfOddLotOfferAppendages.value) IN IF ~oddLotOfferExtendedQuoteAppendage.ok THEN Fail ELSE
    LET boloIndicatorChoice == DecodeBoloIndicatorChoice6(boloIndicator.value, oddLotOfferExtendedQuoteAppendage.rest) IN IF ~boloIndicatorChoice.ok THEN Fail ELSE
    Ok([ participantId                     |-> participantId.value,
         timestamp1                        |-> timestamp1.value,
         messageId                         |-> messageId.value,
         transactionId                     |-> transactionId.value,
         participantReferenceNumber        |-> participantReferenceNumber.value,
         securitySymbol                    |-> securitySymbol.value,
         clearPriorOddLotQuotes            |-> clearPriorOddLotQuotes.value,
         oddLotBidExtendedQuoteAppendage   |-> oddLotBidExtendedQuoteAppendage.value,
         oddLotOfferExtendedQuoteAppendage |-> oddLotOfferExtendedQuoteAppendage.value,
         boloIndicatorChoice               |-> boloIndicatorChoice.value ], boloIndicatorChoice.rest)

ZeroOddLotExtendedQuoteMessage ==
    [ participantId                     |-> [i \in 1 .. 1 |-> 0],
      timestamp1                        |-> ZeroTimestamp120,
      messageId                         |-> [i \in 1 .. 1 |-> 0],
      transactionId                     |-> [i \in 1 .. 4 |-> 0],
      participantReferenceNumber        |-> [i \in 1 .. 8 |-> 0],
      securitySymbol                    |-> [i \in 1 .. 11 |-> 0],
      clearPriorOddLotQuotes            |-> [i \in 1 .. 1 |-> 0],
      oddLotBidExtendedQuoteAppendage   |-> << >>,
      oddLotOfferExtendedQuoteAppendage |-> << >>,
      boloIndicatorChoice               |-> ZeroBoloIndicatorChoice6 ]

(* Odd Lot Extended Quote Message at zero, then each field in turn at the values it is checked at *)
CheckedOddLotExtendedQuoteMessage ==
    { ZeroOddLotExtendedQuoteMessage }
        \cup { [ZeroOddLotExtendedQuoteMessage EXCEPT !.participantId = one] : one \in Sample(1) }
        \cup { [ZeroOddLotExtendedQuoteMessage EXCEPT !.timestamp1 = one] : one \in CheckedTimestamp120 }
        \cup { [ZeroOddLotExtendedQuoteMessage EXCEPT !.messageId = one] : one \in Sample(1) }
        \cup { [ZeroOddLotExtendedQuoteMessage EXCEPT !.transactionId = one] : one \in Sample(4) }
        \cup { [ZeroOddLotExtendedQuoteMessage EXCEPT !.participantReferenceNumber = one] : one \in Sample(8) }
        \cup { [ZeroOddLotExtendedQuoteMessage EXCEPT !.securitySymbol = one] : one \in Sample(11) }
        \cup { [ZeroOddLotExtendedQuoteMessage EXCEPT !.clearPriorOddLotQuotes = one] : one \in Sample(1) }
        \cup { [ZeroOddLotExtendedQuoteMessage EXCEPT !.oddLotBidExtendedQuoteAppendage = one] : one \in SampleLists(OneOddLotBidExtendedQuoteAppendage4) }
        \cup { [ZeroOddLotExtendedQuoteMessage EXCEPT !.oddLotOfferExtendedQuoteAppendage = one] : one \in SampleLists(OneOddLotOfferExtendedQuoteAppendage4) }
        \cup { [ZeroOddLotExtendedQuoteMessage EXCEPT !.boloIndicatorChoice = one] : one \in CheckedBoloIndicatorChoice6 }

(***************************************************************************)
(* Quote Message Payload, selected by Quote Message Type                   *)
(***************************************************************************)

AuctionStatusMessageCode == 65  \* "A"
ShortQuoteMessageCode == 81  \* "Q"
LongQuoteMessageCode == 76  \* "L"
SpecialLongQuoteMessageCode == 83  \* "S"
RoundLotShortQuoteMessageCode == 80  \* "P"
RoundLotLongQuoteMessageCode == 75  \* "K"
RoundLotFinraAdfQuoteMessageCode == 85  \* "U"
OddLotShortQuoteMessageCode == 82  \* "R"
OddLotLongQuoteMessageCode == 77  \* "M"
OddLotExtendedQuoteMessageCode == 84  \* "T"

QuoteMessagePayload ==
    [ tag : {AuctionStatusMessageCode}, body : AuctionStatusMessage ]
        \cup [ tag : {ShortQuoteMessageCode}, body : ShortQuoteMessage ]
        \cup [ tag : {LongQuoteMessageCode}, body : LongQuoteMessage ]
        \cup [ tag : {SpecialLongQuoteMessageCode}, body : SpecialLongQuoteMessage ]
        \cup [ tag : {RoundLotShortQuoteMessageCode}, body : RoundLotShortQuoteMessage ]
        \cup [ tag : {RoundLotLongQuoteMessageCode}, body : RoundLotLongQuoteMessage ]
        \cup [ tag : {RoundLotFinraAdfQuoteMessageCode}, body : RoundLotFinraAdfQuoteMessage ]
        \cup [ tag : {OddLotShortQuoteMessageCode}, body : OddLotShortQuoteMessage ]
        \cup [ tag : {OddLotLongQuoteMessageCode}, body : OddLotLongQuoteMessage ]
        \cup [ tag : {OddLotExtendedQuoteMessageCode}, body : OddLotExtendedQuoteMessage ]

EncodeQuoteMessagePayload(message) ==
    CASE message.tag = AuctionStatusMessageCode -> EncodeAuctionStatusMessage(message.body)
      [] message.tag = ShortQuoteMessageCode -> EncodeShortQuoteMessage(message.body)
      [] message.tag = LongQuoteMessageCode -> EncodeLongQuoteMessage(message.body)
      [] message.tag = SpecialLongQuoteMessageCode -> EncodeSpecialLongQuoteMessage(message.body)
      [] message.tag = RoundLotShortQuoteMessageCode -> EncodeRoundLotShortQuoteMessage(message.body)
      [] message.tag = RoundLotLongQuoteMessageCode -> EncodeRoundLotLongQuoteMessage(message.body)
      [] message.tag = RoundLotFinraAdfQuoteMessageCode -> EncodeRoundLotFinraAdfQuoteMessage(message.body)
      [] message.tag = OddLotShortQuoteMessageCode -> EncodeOddLotShortQuoteMessage(message.body)
      [] message.tag = OddLotLongQuoteMessageCode -> EncodeOddLotLongQuoteMessage(message.body)
      [] message.tag = OddLotExtendedQuoteMessageCode -> EncodeOddLotExtendedQuoteMessage(message.body)

DecodeQuoteMessagePayload(tag, bytes) ==
    LET read ==
            CASE tag = AuctionStatusMessageCode -> DecodeAuctionStatusMessage(bytes)
              [] tag = ShortQuoteMessageCode -> DecodeShortQuoteMessage(bytes)
              [] tag = LongQuoteMessageCode -> DecodeLongQuoteMessage(bytes)
              [] tag = SpecialLongQuoteMessageCode -> DecodeSpecialLongQuoteMessage(bytes)
              [] tag = RoundLotShortQuoteMessageCode -> DecodeRoundLotShortQuoteMessage(bytes)
              [] tag = RoundLotLongQuoteMessageCode -> DecodeRoundLotLongQuoteMessage(bytes)
              [] tag = RoundLotFinraAdfQuoteMessageCode -> DecodeRoundLotFinraAdfQuoteMessage(bytes)
              [] tag = OddLotShortQuoteMessageCode -> DecodeOddLotShortQuoteMessage(bytes)
              [] tag = OddLotLongQuoteMessageCode -> DecodeOddLotLongQuoteMessage(bytes)
              [] tag = OddLotExtendedQuoteMessageCode -> DecodeOddLotExtendedQuoteMessage(bytes)
              [] OTHER -> Fail
    IN  IF ~read.ok THEN Fail ELSE Ok([tag |-> tag, body |-> read.value], read.rest)

ZeroQuoteMessagePayload == [tag |-> AuctionStatusMessageCode, body |-> ZeroAuctionStatusMessage]

(* Each Quote Message Payload in turn, at the values the message it names is checked at *)
CheckedQuoteMessagePayload ==
    { [tag |-> AuctionStatusMessageCode, body |-> one] : one \in CheckedAuctionStatusMessage }
        \cup { [tag |-> ShortQuoteMessageCode, body |-> one] : one \in CheckedShortQuoteMessage }
        \cup { [tag |-> LongQuoteMessageCode, body |-> one] : one \in CheckedLongQuoteMessage }
        \cup { [tag |-> SpecialLongQuoteMessageCode, body |-> one] : one \in CheckedSpecialLongQuoteMessage }
        \cup { [tag |-> RoundLotShortQuoteMessageCode, body |-> one] : one \in CheckedRoundLotShortQuoteMessage }
        \cup { [tag |-> RoundLotLongQuoteMessageCode, body |-> one] : one \in CheckedRoundLotLongQuoteMessage }
        \cup { [tag |-> RoundLotFinraAdfQuoteMessageCode, body |-> one] : one \in CheckedRoundLotFinraAdfQuoteMessage }
        \cup { [tag |-> OddLotShortQuoteMessageCode, body |-> one] : one \in CheckedOddLotShortQuoteMessage }
        \cup { [tag |-> OddLotLongQuoteMessageCode, body |-> one] : one \in CheckedOddLotLongQuoteMessage }
        \cup { [tag |-> OddLotExtendedQuoteMessageCode, body |-> one] : one \in CheckedOddLotExtendedQuoteMessage }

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
MarketStatusMessageCode == 77  \* "M"
QuoteMessageCode == 81  \* "Q"

CategoryPayload ==
    [ tag : {AdministrativeMessageCode}, body : AdministrativeMessage ]
        \cup [ tag : {ControlMessageCode}, body : ControlMessage ]
        \cup [ tag : {MarketStatusMessageCode}, body : MarketStatusMessage ]
        \cup [ tag : {QuoteMessageCode}, body : QuoteMessage ]

EncodeCategoryPayload(message) ==
    CASE message.tag = AdministrativeMessageCode -> EncodeAdministrativeMessage(message.body)
      [] message.tag = ControlMessageCode -> EncodeControlMessage(message.body)
      [] message.tag = MarketStatusMessageCode -> EncodeMarketStatusMessage(message.body)
      [] message.tag = QuoteMessageCode -> EncodeQuoteMessage(message.body)

DecodeCategoryPayload(tag, bytes) ==
    LET read ==
            CASE tag = AdministrativeMessageCode -> DecodeAdministrativeMessage(bytes)
              [] tag = ControlMessageCode -> DecodeControlMessage(bytes)
              [] tag = MarketStatusMessageCode -> DecodeMarketStatusMessage(bytes)
              [] tag = QuoteMessageCode -> DecodeQuoteMessage(bytes)
              [] OTHER -> Fail
    IN  IF ~read.ok THEN Fail ELSE Ok([tag |-> tag, body |-> read.value], read.rest)

ZeroCategoryPayload == [tag |-> AdministrativeMessageCode, body |-> ZeroAdministrativeMessage]

(* Each Category Payload in turn, at the values the message it names is checked at *)
CheckedCategoryPayload ==
    { [tag |-> AdministrativeMessageCode, body |-> one] : one \in CheckedAdministrativeMessage }
        \cup { [tag |-> ControlMessageCode, body |-> one] : one \in CheckedControlMessage }
        \cup { [tag |-> MarketStatusMessageCode, body |-> one] : one \in CheckedMarketStatusMessage }
        \cup { [tag |-> QuoteMessageCode, body |-> one] : one \in CheckedQuoteMessage }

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
    { [ZeroMessage EXCEPT !.categoryPayload = [tag |-> AdministrativeMessageCode, body |-> ZeroAdministrativeMessage]],
      [ZeroMessage EXCEPT !.categoryPayload = [tag |-> ControlMessageCode, body |-> ZeroControlMessage]],
      [ZeroMessage EXCEPT !.categoryPayload = [tag |-> MarketStatusMessageCode, body |-> ZeroMarketStatusMessage]],
      [ZeroMessage EXCEPT !.categoryPayload = [tag |-> QuoteMessageCode, body |-> ZeroQuoteMessage]] }

(***************************************************************************)
(* Packet                                                                  *)
(***************************************************************************)

Packet ==
    [ version                 : Sample(1),
      blockSize               : Sample(2),
      dataFeedIndicator       : Sample(1),
      retransmissionIndicator : Sample(1),
      blockSequenceNumber     : Sample(4),
      sipBlockTimestamp       : SipBlockTimestamp,
      blockChecksum           : Sample(2),
      message                 : SampleLists(OneMessage),
      blockPadByte            : SampleBytes ]

EncodePacket(message) ==
    message.version
        \o message.blockSize
        \o message.dataFeedIndicator
        \o message.retransmissionIndicator
        \o message.blockSequenceNumber
        \o EncodeUIntBE(Len(message.message), 1)
        \o EncodeSipBlockTimestamp(message.sipBlockTimestamp)
        \o message.blockChecksum
        \o EncodeMessageList(message.message)
        \o message.blockPadByte

DecodePacket(bytes) ==
    LET version == ReadBytes(bytes, 1) IN IF ~version.ok THEN Fail ELSE
    LET blockSize == ReadBytes(version.rest, 2) IN IF ~blockSize.ok THEN Fail ELSE
    LET dataFeedIndicator == ReadBytes(blockSize.rest, 1) IN IF ~dataFeedIndicator.ok THEN Fail ELSE
    LET retransmissionIndicator == ReadBytes(dataFeedIndicator.rest, 1) IN IF ~retransmissionIndicator.ok THEN Fail ELSE
    LET blockSequenceNumber == ReadBytes(retransmissionIndicator.rest, 4) IN IF ~blockSequenceNumber.ok THEN Fail ELSE
    LET messagesInBlock == ReadUIntBE(blockSequenceNumber.rest, 1) IN IF ~messagesInBlock.ok THEN Fail ELSE
    LET sipBlockTimestamp == DecodeSipBlockTimestamp(messagesInBlock.rest) IN IF ~sipBlockTimestamp.ok THEN Fail ELSE
    LET blockChecksum == ReadBytes(sipBlockTimestamp.rest, 2) IN IF ~blockChecksum.ok THEN Fail ELSE
    LET message == ReadMessageList(blockChecksum.rest, messagesInBlock.value) IN IF ~message.ok THEN Fail ELSE
    LET blockPadByte == Ok(message.rest, << >>) IN IF ~blockPadByte.ok THEN Fail ELSE
    Ok([ version                 |-> version.value,
         blockSize               |-> blockSize.value,
         dataFeedIndicator       |-> dataFeedIndicator.value,
         retransmissionIndicator |-> retransmissionIndicator.value,
         blockSequenceNumber     |-> blockSequenceNumber.value,
         sipBlockTimestamp       |-> sipBlockTimestamp.value,
         blockChecksum           |-> blockChecksum.value,
         message                 |-> message.value,
         blockPadByte            |-> blockPadByte.value ], blockPadByte.rest)

ZeroPacket ==
    [ version                 |-> [i \in 1 .. 1 |-> 0],
      blockSize               |-> [i \in 1 .. 2 |-> 0],
      dataFeedIndicator       |-> [i \in 1 .. 1 |-> 0],
      retransmissionIndicator |-> [i \in 1 .. 1 |-> 0],
      blockSequenceNumber     |-> [i \in 1 .. 4 |-> 0],
      sipBlockTimestamp       |-> ZeroSipBlockTimestamp,
      blockChecksum           |-> [i \in 1 .. 2 |-> 0],
      message                 |-> << >>,
      blockPadByte            |-> << >> ]

(* Packet at zero, then each field in turn at the values it is checked at *)
CheckedPacket ==
    { ZeroPacket }
        \cup { [ZeroPacket EXCEPT !.version = one] : one \in Sample(1) }
        \cup { [ZeroPacket EXCEPT !.blockSize = one] : one \in Sample(2) }
        \cup { [ZeroPacket EXCEPT !.dataFeedIndicator = one] : one \in Sample(1) }
        \cup { [ZeroPacket EXCEPT !.retransmissionIndicator = one] : one \in Sample(1) }
        \cup { [ZeroPacket EXCEPT !.blockSequenceNumber = one] : one \in Sample(4) }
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

(* Every SIP Block Timestamp decodes back to what was encoded, and leaves nothing over *)
RoundTripSipBlockTimestamp ==
    \A message \in CheckedSipBlockTimestamp :
        LET read == DecodeSipBlockTimestamp(EncodeSipBlockTimestamp(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Timestamp 1 decodes back to what was encoded, and leaves nothing over *)
RoundTripTimestamp1 ==
    \A message \in CheckedTimestamp1 :
        LET read == DecodeTimestamp1(EncodeTimestamp1(message))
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

(* Every Administrative Message decodes back to what was encoded, and leaves nothing over *)
RoundTripAdministrativeMessage ==
    \A message \in CheckedAdministrativeMessage :
        LET read == DecodeAdministrativeMessage(EncodeAdministrativeMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Timestamp 1 decodes back to what was encoded, and leaves nothing over *)
RoundTripTimestamp12 ==
    \A message \in CheckedTimestamp12 :
        LET read == DecodeTimestamp12(EncodeTimestamp12(message))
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

(* Every Timestamp 1 decodes back to what was encoded, and leaves nothing over *)
RoundTripTimestamp13 ==
    \A message \in CheckedTimestamp13 :
        LET read == DecodeTimestamp13(EncodeTimestamp13(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Finra Close Message decodes back to what was encoded, and leaves nothing over *)
RoundTripFinraCloseMessage ==
    \A message \in CheckedFinraCloseMessage :
        LET read == DecodeFinraCloseMessage(EncodeFinraCloseMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Timestamp 1 decodes back to what was encoded, and leaves nothing over *)
RoundTripTimestamp14 ==
    \A message \in CheckedTimestamp14 :
        LET read == DecodeTimestamp14(EncodeTimestamp14(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Reset Block Sequence Number Message decodes back to what was encoded, and leaves nothing over *)
RoundTripResetBlockSequenceNumberMessage ==
    \A message \in CheckedResetBlockSequenceNumberMessage :
        LET read == DecodeResetBlockSequenceNumberMessage(EncodeResetBlockSequenceNumberMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Timestamp 1 decodes back to what was encoded, and leaves nothing over *)
RoundTripTimestamp15 ==
    \A message \in CheckedTimestamp15 :
        LET read == DecodeTimestamp15(EncodeTimestamp15(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Finra Open Message decodes back to what was encoded, and leaves nothing over *)
RoundTripFinraOpenMessage ==
    \A message \in CheckedFinraOpenMessage :
        LET read == DecodeFinraOpenMessage(EncodeFinraOpenMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Timestamp 1 decodes back to what was encoded, and leaves nothing over *)
RoundTripTimestamp16 ==
    \A message \in CheckedTimestamp16 :
        LET read == DecodeTimestamp16(EncodeTimestamp16(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Disaster Recovery Data Center Activation Message decodes back to what was encoded, and leaves nothing over *)
RoundTripDisasterRecoveryDataCenterActivationMessage ==
    \A message \in CheckedDisasterRecoveryDataCenterActivationMessage :
        LET read == DecodeDisasterRecoveryDataCenterActivationMessage(EncodeDisasterRecoveryDataCenterActivationMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Timestamp 1 decodes back to what was encoded, and leaves nothing over *)
RoundTripTimestamp17 ==
    \A message \in CheckedTimestamp17 :
        LET read == DecodeTimestamp17(EncodeTimestamp17(message))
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

(* Every Timestamp 1 decodes back to what was encoded, and leaves nothing over *)
RoundTripTimestamp18 ==
    \A message \in CheckedTimestamp18 :
        LET read == DecodeTimestamp18(EncodeTimestamp18(message))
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

(* Every Control Message decodes back to what was encoded, and leaves nothing over *)
RoundTripControlMessage ==
    \A message \in CheckedControlMessage :
        LET read == DecodeControlMessage(EncodeControlMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Timestamp 1 decodes back to what was encoded, and leaves nothing over *)
RoundTripTimestamp19 ==
    \A message \in CheckedTimestamp19 :
        LET read == DecodeTimestamp19(EncodeTimestamp19(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Market Wide Circuit Breaker Decline Level Status Message decodes back to what was encoded, and leaves nothing over *)
RoundTripMarketWideCircuitBreakerDeclineLevelStatusMessage ==
    \A message \in CheckedMarketWideCircuitBreakerDeclineLevelStatusMessage :
        LET read == DecodeMarketWideCircuitBreakerDeclineLevelStatusMessage(EncodeMarketWideCircuitBreakerDeclineLevelStatusMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Timestamp 1 decodes back to what was encoded, and leaves nothing over *)
RoundTripTimestamp110 ==
    \A message \in CheckedTimestamp110 :
        LET read == DecodeTimestamp110(EncodeTimestamp110(message))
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

(* Every Market Status Message decodes back to what was encoded, and leaves nothing over *)
RoundTripMarketStatusMessage ==
    \A message \in CheckedMarketStatusMessage :
        LET read == DecodeMarketStatusMessage(EncodeMarketStatusMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Timestamp 1 decodes back to what was encoded, and leaves nothing over *)
RoundTripTimestamp111 ==
    \A message \in CheckedTimestamp111 :
        LET read == DecodeTimestamp111(EncodeTimestamp111(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Auction Status Message decodes back to what was encoded, and leaves nothing over *)
RoundTripAuctionStatusMessage ==
    \A message \in CheckedAuctionStatusMessage :
        LET read == DecodeAuctionStatusMessage(EncodeAuctionStatusMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Timestamp 1 decodes back to what was encoded, and leaves nothing over *)
RoundTripTimestamp112 ==
    \A message \in CheckedTimestamp112 :
        LET read == DecodeTimestamp112(EncodeTimestamp112(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every National Best Bid Long Appendage decodes back to what was encoded, and leaves nothing over *)
RoundTripNationalBestBidLongAppendage ==
    \A message \in CheckedNationalBestBidLongAppendage :
        LET read == DecodeNationalBestBidLongAppendage(EncodeNationalBestBidLongAppendage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every National Best Offer Long Appendage decodes back to what was encoded, and leaves nothing over *)
RoundTripNationalBestOfferLongAppendage ==
    \A message \in CheckedNationalBestOfferLongAppendage :
        LET read == DecodeNationalBestOfferLongAppendage(EncodeNationalBestOfferLongAppendage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every National Best Bid And Offer Long Appendage decodes back to what was encoded, and leaves nothing over *)
RoundTripNationalBestBidAndOfferLongAppendage ==
    \A message \in CheckedNationalBestBidAndOfferLongAppendage :
        LET read == DecodeNationalBestBidAndOfferLongAppendage(EncodeNationalBestBidAndOfferLongAppendage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every National Best Bid Short Appendage decodes back to what was encoded, and leaves nothing over *)
RoundTripNationalBestBidShortAppendage ==
    \A message \in CheckedNationalBestBidShortAppendage :
        LET read == DecodeNationalBestBidShortAppendage(EncodeNationalBestBidShortAppendage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every National Best Offer Short Appendage decodes back to what was encoded, and leaves nothing over *)
RoundTripNationalBestOfferShortAppendage ==
    \A message \in CheckedNationalBestOfferShortAppendage :
        LET read == DecodeNationalBestOfferShortAppendage(EncodeNationalBestOfferShortAppendage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every National Best Bid And Offer Short Appendage decodes back to what was encoded, and leaves nothing over *)
RoundTripNationalBestBidAndOfferShortAppendage ==
    \A message \in CheckedNationalBestBidAndOfferShortAppendage :
        LET read == DecodeNationalBestBidAndOfferShortAppendage(EncodeNationalBestBidAndOfferShortAppendage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Short Quote Message decodes back to what was encoded, and leaves nothing over *)
RoundTripShortQuoteMessage ==
    \A message \in CheckedShortQuoteMessage :
        LET read == DecodeShortQuoteMessage(EncodeShortQuoteMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Timestamp 1 decodes back to what was encoded, and leaves nothing over *)
RoundTripTimestamp113 ==
    \A message \in CheckedTimestamp113 :
        LET read == DecodeTimestamp113(EncodeTimestamp113(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Timestamp 2 decodes back to what was encoded, and leaves nothing over *)
RoundTripTimestamp2 ==
    \A message \in CheckedTimestamp2 :
        LET read == DecodeTimestamp2(EncodeTimestamp2(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every National Best Bid Long Appendage decodes back to what was encoded, and leaves nothing over *)
RoundTripNationalBestBidLongAppendage2 ==
    \A message \in CheckedNationalBestBidLongAppendage2 :
        LET read == DecodeNationalBestBidLongAppendage2(EncodeNationalBestBidLongAppendage2(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every National Best Offer Long Appendage decodes back to what was encoded, and leaves nothing over *)
RoundTripNationalBestOfferLongAppendage2 ==
    \A message \in CheckedNationalBestOfferLongAppendage2 :
        LET read == DecodeNationalBestOfferLongAppendage2(EncodeNationalBestOfferLongAppendage2(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every National Best Bid And Offer Long Appendage decodes back to what was encoded, and leaves nothing over *)
RoundTripNationalBestBidAndOfferLongAppendage2 ==
    \A message \in CheckedNationalBestBidAndOfferLongAppendage2 :
        LET read == DecodeNationalBestBidAndOfferLongAppendage2(EncodeNationalBestBidAndOfferLongAppendage2(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every National Best Bid Short Appendage decodes back to what was encoded, and leaves nothing over *)
RoundTripNationalBestBidShortAppendage2 ==
    \A message \in CheckedNationalBestBidShortAppendage2 :
        LET read == DecodeNationalBestBidShortAppendage2(EncodeNationalBestBidShortAppendage2(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every National Best Offer Short Appendage decodes back to what was encoded, and leaves nothing over *)
RoundTripNationalBestOfferShortAppendage2 ==
    \A message \in CheckedNationalBestOfferShortAppendage2 :
        LET read == DecodeNationalBestOfferShortAppendage2(EncodeNationalBestOfferShortAppendage2(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every National Best Bid And Offer Short Appendage decodes back to what was encoded, and leaves nothing over *)
RoundTripNationalBestBidAndOfferShortAppendage2 ==
    \A message \in CheckedNationalBestBidAndOfferShortAppendage2 :
        LET read == DecodeNationalBestBidAndOfferShortAppendage2(EncodeNationalBestBidAndOfferShortAppendage2(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Long Quote Message decodes back to what was encoded, and leaves nothing over *)
RoundTripLongQuoteMessage ==
    \A message \in CheckedLongQuoteMessage :
        LET read == DecodeLongQuoteMessage(EncodeLongQuoteMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Timestamp 1 decodes back to what was encoded, and leaves nothing over *)
RoundTripTimestamp114 ==
    \A message \in CheckedTimestamp114 :
        LET read == DecodeTimestamp114(EncodeTimestamp114(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Timestamp 2 decodes back to what was encoded, and leaves nothing over *)
RoundTripTimestamp22 ==
    \A message \in CheckedTimestamp22 :
        LET read == DecodeTimestamp22(EncodeTimestamp22(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every National Best Bid Long Appendage decodes back to what was encoded, and leaves nothing over *)
RoundTripNationalBestBidLongAppendage3 ==
    \A message \in CheckedNationalBestBidLongAppendage3 :
        LET read == DecodeNationalBestBidLongAppendage3(EncodeNationalBestBidLongAppendage3(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every National Best Offer Long Appendage decodes back to what was encoded, and leaves nothing over *)
RoundTripNationalBestOfferLongAppendage3 ==
    \A message \in CheckedNationalBestOfferLongAppendage3 :
        LET read == DecodeNationalBestOfferLongAppendage3(EncodeNationalBestOfferLongAppendage3(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every National Best Bid And Offer Long Appendage decodes back to what was encoded, and leaves nothing over *)
RoundTripNationalBestBidAndOfferLongAppendage3 ==
    \A message \in CheckedNationalBestBidAndOfferLongAppendage3 :
        LET read == DecodeNationalBestBidAndOfferLongAppendage3(EncodeNationalBestBidAndOfferLongAppendage3(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every National Best Bid Short Appendage decodes back to what was encoded, and leaves nothing over *)
RoundTripNationalBestBidShortAppendage3 ==
    \A message \in CheckedNationalBestBidShortAppendage3 :
        LET read == DecodeNationalBestBidShortAppendage3(EncodeNationalBestBidShortAppendage3(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every National Best Offer Short Appendage decodes back to what was encoded, and leaves nothing over *)
RoundTripNationalBestOfferShortAppendage3 ==
    \A message \in CheckedNationalBestOfferShortAppendage3 :
        LET read == DecodeNationalBestOfferShortAppendage3(EncodeNationalBestOfferShortAppendage3(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every National Best Bid And Offer Short Appendage decodes back to what was encoded, and leaves nothing over *)
RoundTripNationalBestBidAndOfferShortAppendage3 ==
    \A message \in CheckedNationalBestBidAndOfferShortAppendage3 :
        LET read == DecodeNationalBestBidAndOfferShortAppendage3(EncodeNationalBestBidAndOfferShortAppendage3(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Special Long Quote Message decodes back to what was encoded, and leaves nothing over *)
RoundTripSpecialLongQuoteMessage ==
    \A message \in CheckedSpecialLongQuoteMessage :
        LET read == DecodeSpecialLongQuoteMessage(EncodeSpecialLongQuoteMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Timestamp 1 decodes back to what was encoded, and leaves nothing over *)
RoundTripTimestamp115 ==
    \A message \in CheckedTimestamp115 :
        LET read == DecodeTimestamp115(EncodeTimestamp115(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every National Best Bid Long Appendage decodes back to what was encoded, and leaves nothing over *)
RoundTripNationalBestBidLongAppendage4 ==
    \A message \in CheckedNationalBestBidLongAppendage4 :
        LET read == DecodeNationalBestBidLongAppendage4(EncodeNationalBestBidLongAppendage4(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every National Best Offer Long Appendage decodes back to what was encoded, and leaves nothing over *)
RoundTripNationalBestOfferLongAppendage4 ==
    \A message \in CheckedNationalBestOfferLongAppendage4 :
        LET read == DecodeNationalBestOfferLongAppendage4(EncodeNationalBestOfferLongAppendage4(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every National Best Bid And Offer Long Appendage decodes back to what was encoded, and leaves nothing over *)
RoundTripNationalBestBidAndOfferLongAppendage4 ==
    \A message \in CheckedNationalBestBidAndOfferLongAppendage4 :
        LET read == DecodeNationalBestBidAndOfferLongAppendage4(EncodeNationalBestBidAndOfferLongAppendage4(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every National Best Bid Short Appendage decodes back to what was encoded, and leaves nothing over *)
RoundTripNationalBestBidShortAppendage4 ==
    \A message \in CheckedNationalBestBidShortAppendage4 :
        LET read == DecodeNationalBestBidShortAppendage4(EncodeNationalBestBidShortAppendage4(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every National Best Offer Short Appendage decodes back to what was encoded, and leaves nothing over *)
RoundTripNationalBestOfferShortAppendage4 ==
    \A message \in CheckedNationalBestOfferShortAppendage4 :
        LET read == DecodeNationalBestOfferShortAppendage4(EncodeNationalBestOfferShortAppendage4(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every National Best Bid And Offer Short Appendage decodes back to what was encoded, and leaves nothing over *)
RoundTripNationalBestBidAndOfferShortAppendage4 ==
    \A message \in CheckedNationalBestBidAndOfferShortAppendage4 :
        LET read == DecodeNationalBestBidAndOfferShortAppendage4(EncodeNationalBestBidAndOfferShortAppendage4(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Odd Lot Bid Extended Quote Appendage decodes back to what was encoded, and leaves nothing over *)
RoundTripOddLotBidExtendedQuoteAppendage ==
    \A message \in CheckedOddLotBidExtendedQuoteAppendage :
        LET read == DecodeOddLotBidExtendedQuoteAppendage(EncodeOddLotBidExtendedQuoteAppendage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Odd Lot Offer Extended Quote Appendage decodes back to what was encoded, and leaves nothing over *)
RoundTripOddLotOfferExtendedQuoteAppendage ==
    \A message \in CheckedOddLotOfferExtendedQuoteAppendage :
        LET read == DecodeOddLotOfferExtendedQuoteAppendage(EncodeOddLotOfferExtendedQuoteAppendage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Best Odd Lot Bid Appendage decodes back to what was encoded, and leaves nothing over *)
RoundTripBestOddLotBidAppendage ==
    \A message \in CheckedBestOddLotBidAppendage :
        LET read == DecodeBestOddLotBidAppendage(EncodeBestOddLotBidAppendage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Best Odd Lot Offer Appendage decodes back to what was encoded, and leaves nothing over *)
RoundTripBestOddLotOfferAppendage ==
    \A message \in CheckedBestOddLotOfferAppendage :
        LET read == DecodeBestOddLotOfferAppendage(EncodeBestOddLotOfferAppendage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Round Lot Short Quote Message decodes back to what was encoded, and leaves nothing over *)
RoundTripRoundLotShortQuoteMessage ==
    \A message \in CheckedRoundLotShortQuoteMessage :
        LET read == DecodeRoundLotShortQuoteMessage(EncodeRoundLotShortQuoteMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Timestamp 1 decodes back to what was encoded, and leaves nothing over *)
RoundTripTimestamp116 ==
    \A message \in CheckedTimestamp116 :
        LET read == DecodeTimestamp116(EncodeTimestamp116(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Timestamp 2 decodes back to what was encoded, and leaves nothing over *)
RoundTripTimestamp23 ==
    \A message \in CheckedTimestamp23 :
        LET read == DecodeTimestamp23(EncodeTimestamp23(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every National Best Bid Long Appendage decodes back to what was encoded, and leaves nothing over *)
RoundTripNationalBestBidLongAppendage5 ==
    \A message \in CheckedNationalBestBidLongAppendage5 :
        LET read == DecodeNationalBestBidLongAppendage5(EncodeNationalBestBidLongAppendage5(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every National Best Offer Long Appendage decodes back to what was encoded, and leaves nothing over *)
RoundTripNationalBestOfferLongAppendage5 ==
    \A message \in CheckedNationalBestOfferLongAppendage5 :
        LET read == DecodeNationalBestOfferLongAppendage5(EncodeNationalBestOfferLongAppendage5(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every National Best Bid And Offer Long Appendage decodes back to what was encoded, and leaves nothing over *)
RoundTripNationalBestBidAndOfferLongAppendage5 ==
    \A message \in CheckedNationalBestBidAndOfferLongAppendage5 :
        LET read == DecodeNationalBestBidAndOfferLongAppendage5(EncodeNationalBestBidAndOfferLongAppendage5(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every National Best Bid Short Appendage decodes back to what was encoded, and leaves nothing over *)
RoundTripNationalBestBidShortAppendage5 ==
    \A message \in CheckedNationalBestBidShortAppendage5 :
        LET read == DecodeNationalBestBidShortAppendage5(EncodeNationalBestBidShortAppendage5(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every National Best Offer Short Appendage decodes back to what was encoded, and leaves nothing over *)
RoundTripNationalBestOfferShortAppendage5 ==
    \A message \in CheckedNationalBestOfferShortAppendage5 :
        LET read == DecodeNationalBestOfferShortAppendage5(EncodeNationalBestOfferShortAppendage5(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every National Best Bid And Offer Short Appendage decodes back to what was encoded, and leaves nothing over *)
RoundTripNationalBestBidAndOfferShortAppendage5 ==
    \A message \in CheckedNationalBestBidAndOfferShortAppendage5 :
        LET read == DecodeNationalBestBidAndOfferShortAppendage5(EncodeNationalBestBidAndOfferShortAppendage5(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Odd Lot Bid Extended Quote Appendage decodes back to what was encoded, and leaves nothing over *)
RoundTripOddLotBidExtendedQuoteAppendage2 ==
    \A message \in CheckedOddLotBidExtendedQuoteAppendage2 :
        LET read == DecodeOddLotBidExtendedQuoteAppendage2(EncodeOddLotBidExtendedQuoteAppendage2(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Odd Lot Offer Extended Quote Appendage decodes back to what was encoded, and leaves nothing over *)
RoundTripOddLotOfferExtendedQuoteAppendage2 ==
    \A message \in CheckedOddLotOfferExtendedQuoteAppendage2 :
        LET read == DecodeOddLotOfferExtendedQuoteAppendage2(EncodeOddLotOfferExtendedQuoteAppendage2(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Best Odd Lot Bid Appendage decodes back to what was encoded, and leaves nothing over *)
RoundTripBestOddLotBidAppendage2 ==
    \A message \in CheckedBestOddLotBidAppendage2 :
        LET read == DecodeBestOddLotBidAppendage2(EncodeBestOddLotBidAppendage2(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Best Odd Lot Offer Appendage decodes back to what was encoded, and leaves nothing over *)
RoundTripBestOddLotOfferAppendage2 ==
    \A message \in CheckedBestOddLotOfferAppendage2 :
        LET read == DecodeBestOddLotOfferAppendage2(EncodeBestOddLotOfferAppendage2(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Round Lot Long Quote Message decodes back to what was encoded, and leaves nothing over *)
RoundTripRoundLotLongQuoteMessage ==
    \A message \in CheckedRoundLotLongQuoteMessage :
        LET read == DecodeRoundLotLongQuoteMessage(EncodeRoundLotLongQuoteMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Timestamp 1 decodes back to what was encoded, and leaves nothing over *)
RoundTripTimestamp117 ==
    \A message \in CheckedTimestamp117 :
        LET read == DecodeTimestamp117(EncodeTimestamp117(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Timestamp 2 decodes back to what was encoded, and leaves nothing over *)
RoundTripTimestamp24 ==
    \A message \in CheckedTimestamp24 :
        LET read == DecodeTimestamp24(EncodeTimestamp24(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every National Best Bid Long Appendage decodes back to what was encoded, and leaves nothing over *)
RoundTripNationalBestBidLongAppendage6 ==
    \A message \in CheckedNationalBestBidLongAppendage6 :
        LET read == DecodeNationalBestBidLongAppendage6(EncodeNationalBestBidLongAppendage6(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every National Best Offer Long Appendage decodes back to what was encoded, and leaves nothing over *)
RoundTripNationalBestOfferLongAppendage6 ==
    \A message \in CheckedNationalBestOfferLongAppendage6 :
        LET read == DecodeNationalBestOfferLongAppendage6(EncodeNationalBestOfferLongAppendage6(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every National Best Bid And Offer Long Appendage decodes back to what was encoded, and leaves nothing over *)
RoundTripNationalBestBidAndOfferLongAppendage6 ==
    \A message \in CheckedNationalBestBidAndOfferLongAppendage6 :
        LET read == DecodeNationalBestBidAndOfferLongAppendage6(EncodeNationalBestBidAndOfferLongAppendage6(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every National Best Bid Short Appendage decodes back to what was encoded, and leaves nothing over *)
RoundTripNationalBestBidShortAppendage6 ==
    \A message \in CheckedNationalBestBidShortAppendage6 :
        LET read == DecodeNationalBestBidShortAppendage6(EncodeNationalBestBidShortAppendage6(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every National Best Offer Short Appendage decodes back to what was encoded, and leaves nothing over *)
RoundTripNationalBestOfferShortAppendage6 ==
    \A message \in CheckedNationalBestOfferShortAppendage6 :
        LET read == DecodeNationalBestOfferShortAppendage6(EncodeNationalBestOfferShortAppendage6(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every National Best Bid And Offer Short Appendage decodes back to what was encoded, and leaves nothing over *)
RoundTripNationalBestBidAndOfferShortAppendage6 ==
    \A message \in CheckedNationalBestBidAndOfferShortAppendage6 :
        LET read == DecodeNationalBestBidAndOfferShortAppendage6(EncodeNationalBestBidAndOfferShortAppendage6(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Odd Lot Bid Extended Quote Appendage decodes back to what was encoded, and leaves nothing over *)
RoundTripOddLotBidExtendedQuoteAppendage3 ==
    \A message \in CheckedOddLotBidExtendedQuoteAppendage3 :
        LET read == DecodeOddLotBidExtendedQuoteAppendage3(EncodeOddLotBidExtendedQuoteAppendage3(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Odd Lot Offer Extended Quote Appendage decodes back to what was encoded, and leaves nothing over *)
RoundTripOddLotOfferExtendedQuoteAppendage3 ==
    \A message \in CheckedOddLotOfferExtendedQuoteAppendage3 :
        LET read == DecodeOddLotOfferExtendedQuoteAppendage3(EncodeOddLotOfferExtendedQuoteAppendage3(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Best Odd Lot Bid Appendage decodes back to what was encoded, and leaves nothing over *)
RoundTripBestOddLotBidAppendage3 ==
    \A message \in CheckedBestOddLotBidAppendage3 :
        LET read == DecodeBestOddLotBidAppendage3(EncodeBestOddLotBidAppendage3(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Best Odd Lot Offer Appendage decodes back to what was encoded, and leaves nothing over *)
RoundTripBestOddLotOfferAppendage3 ==
    \A message \in CheckedBestOddLotOfferAppendage3 :
        LET read == DecodeBestOddLotOfferAppendage3(EncodeBestOddLotOfferAppendage3(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Round Lot Finra Adf Quote Message decodes back to what was encoded, and leaves nothing over *)
RoundTripRoundLotFinraAdfQuoteMessage ==
    \A message \in CheckedRoundLotFinraAdfQuoteMessage :
        LET read == DecodeRoundLotFinraAdfQuoteMessage(EncodeRoundLotFinraAdfQuoteMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Timestamp 1 decodes back to what was encoded, and leaves nothing over *)
RoundTripTimestamp118 ==
    \A message \in CheckedTimestamp118 :
        LET read == DecodeTimestamp118(EncodeTimestamp118(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Odd Lot Bid Short Quote Appendage decodes back to what was encoded, and leaves nothing over *)
RoundTripOddLotBidShortQuoteAppendage ==
    \A message \in CheckedOddLotBidShortQuoteAppendage :
        LET read == DecodeOddLotBidShortQuoteAppendage(EncodeOddLotBidShortQuoteAppendage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Odd Lot Offer Short Quote Appendage decodes back to what was encoded, and leaves nothing over *)
RoundTripOddLotOfferShortQuoteAppendage ==
    \A message \in CheckedOddLotOfferShortQuoteAppendage :
        LET read == DecodeOddLotOfferShortQuoteAppendage(EncodeOddLotOfferShortQuoteAppendage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Best Odd Lot Bid Appendage decodes back to what was encoded, and leaves nothing over *)
RoundTripBestOddLotBidAppendage4 ==
    \A message \in CheckedBestOddLotBidAppendage4 :
        LET read == DecodeBestOddLotBidAppendage4(EncodeBestOddLotBidAppendage4(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Best Odd Lot Offer Appendage decodes back to what was encoded, and leaves nothing over *)
RoundTripBestOddLotOfferAppendage4 ==
    \A message \in CheckedBestOddLotOfferAppendage4 :
        LET read == DecodeBestOddLotOfferAppendage4(EncodeBestOddLotOfferAppendage4(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Odd Lot Short Quote Message decodes back to what was encoded, and leaves nothing over *)
RoundTripOddLotShortQuoteMessage ==
    \A message \in CheckedOddLotShortQuoteMessage :
        LET read == DecodeOddLotShortQuoteMessage(EncodeOddLotShortQuoteMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Timestamp 1 decodes back to what was encoded, and leaves nothing over *)
RoundTripTimestamp119 ==
    \A message \in CheckedTimestamp119 :
        LET read == DecodeTimestamp119(EncodeTimestamp119(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Odd Lot Bid Long Quote Appendage decodes back to what was encoded, and leaves nothing over *)
RoundTripOddLotBidLongQuoteAppendage ==
    \A message \in CheckedOddLotBidLongQuoteAppendage :
        LET read == DecodeOddLotBidLongQuoteAppendage(EncodeOddLotBidLongQuoteAppendage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Odd Lot Offer Long Quote Appendage decodes back to what was encoded, and leaves nothing over *)
RoundTripOddLotOfferLongQuoteAppendage ==
    \A message \in CheckedOddLotOfferLongQuoteAppendage :
        LET read == DecodeOddLotOfferLongQuoteAppendage(EncodeOddLotOfferLongQuoteAppendage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Best Odd Lot Bid Appendage decodes back to what was encoded, and leaves nothing over *)
RoundTripBestOddLotBidAppendage5 ==
    \A message \in CheckedBestOddLotBidAppendage5 :
        LET read == DecodeBestOddLotBidAppendage5(EncodeBestOddLotBidAppendage5(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Best Odd Lot Offer Appendage decodes back to what was encoded, and leaves nothing over *)
RoundTripBestOddLotOfferAppendage5 ==
    \A message \in CheckedBestOddLotOfferAppendage5 :
        LET read == DecodeBestOddLotOfferAppendage5(EncodeBestOddLotOfferAppendage5(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Odd Lot Long Quote Message decodes back to what was encoded, and leaves nothing over *)
RoundTripOddLotLongQuoteMessage ==
    \A message \in CheckedOddLotLongQuoteMessage :
        LET read == DecodeOddLotLongQuoteMessage(EncodeOddLotLongQuoteMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Timestamp 1 decodes back to what was encoded, and leaves nothing over *)
RoundTripTimestamp120 ==
    \A message \in CheckedTimestamp120 :
        LET read == DecodeTimestamp120(EncodeTimestamp120(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Odd Lot Bid Extended Quote Appendage decodes back to what was encoded, and leaves nothing over *)
RoundTripOddLotBidExtendedQuoteAppendage4 ==
    \A message \in CheckedOddLotBidExtendedQuoteAppendage4 :
        LET read == DecodeOddLotBidExtendedQuoteAppendage4(EncodeOddLotBidExtendedQuoteAppendage4(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Odd Lot Offer Extended Quote Appendage decodes back to what was encoded, and leaves nothing over *)
RoundTripOddLotOfferExtendedQuoteAppendage4 ==
    \A message \in CheckedOddLotOfferExtendedQuoteAppendage4 :
        LET read == DecodeOddLotOfferExtendedQuoteAppendage4(EncodeOddLotOfferExtendedQuoteAppendage4(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Best Odd Lot Bid Appendage decodes back to what was encoded, and leaves nothing over *)
RoundTripBestOddLotBidAppendage6 ==
    \A message \in CheckedBestOddLotBidAppendage6 :
        LET read == DecodeBestOddLotBidAppendage6(EncodeBestOddLotBidAppendage6(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Best Odd Lot Offer Appendage decodes back to what was encoded, and leaves nothing over *)
RoundTripBestOddLotOfferAppendage6 ==
    \A message \in CheckedBestOddLotOfferAppendage6 :
        LET read == DecodeBestOddLotOfferAppendage6(EncodeBestOddLotOfferAppendage6(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Odd Lot Extended Quote Message decodes back to what was encoded, and leaves nothing over *)
RoundTripOddLotExtendedQuoteMessage ==
    \A message \in CheckedOddLotExtendedQuoteMessage :
        LET read == DecodeOddLotExtendedQuoteMessage(EncodeOddLotExtendedQuoteMessage(message))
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

(* A Market Status Message Payload is selected by the Market Status Message Type it is written under *)
SelectsMarketStatusMessagePayload ==
    \A message \in CheckedMarketStatusMessagePayload :
        LET sent == EncodeMarketStatusMessagePayload(message)
            read == DecodeMarketStatusMessagePayload(message.tag, sent)
        IN  read.ok /\ read.value.tag = message.tag

(* A National Bbo Indicator is selected by the National Bbo Indicator it is written under *)
SelectsNationalBboIndicatorChoice ==
    \A message \in CheckedNationalBboIndicatorChoice :
        LET sent == EncodeNationalBboIndicatorChoice(message)
            read == DecodeNationalBboIndicatorChoice(message.tag, sent)
        IN  read.ok /\ read.value.tag = message.tag

(* A National Bbo Indicator is selected by the National Bbo Indicator it is written under *)
SelectsNationalBboIndicatorChoice2 ==
    \A message \in CheckedNationalBboIndicatorChoice2 :
        LET sent == EncodeNationalBboIndicatorChoice2(message)
            read == DecodeNationalBboIndicatorChoice2(message.tag, sent)
        IN  read.ok /\ read.value.tag = message.tag

(* A National Bbo Indicator is selected by the National Bbo Indicator it is written under *)
SelectsNationalBboIndicatorChoice3 ==
    \A message \in CheckedNationalBboIndicatorChoice3 :
        LET sent == EncodeNationalBboIndicatorChoice3(message)
            read == DecodeNationalBboIndicatorChoice3(message.tag, sent)
        IN  read.ok /\ read.value.tag = message.tag

(* A National Bbo Indicator is selected by the National Bbo Indicator it is written under *)
SelectsNationalBboIndicatorChoice4 ==
    \A message \in CheckedNationalBboIndicatorChoice4 :
        LET sent == EncodeNationalBboIndicatorChoice4(message)
            read == DecodeNationalBboIndicatorChoice4(message.tag, sent)
        IN  read.ok /\ read.value.tag = message.tag

(* A Bolo Indicator is selected by the Bolo Indicator it is written under *)
SelectsBoloIndicatorChoice ==
    \A message \in CheckedBoloIndicatorChoice :
        LET sent == EncodeBoloIndicatorChoice(message)
            read == DecodeBoloIndicatorChoice(message.tag, sent)
        IN  read.ok /\ read.value.tag = message.tag

(* A National Bbo Indicator is selected by the National Bbo Indicator it is written under *)
SelectsNationalBboIndicatorChoice5 ==
    \A message \in CheckedNationalBboIndicatorChoice5 :
        LET sent == EncodeNationalBboIndicatorChoice5(message)
            read == DecodeNationalBboIndicatorChoice5(message.tag, sent)
        IN  read.ok /\ read.value.tag = message.tag

(* A Bolo Indicator is selected by the Bolo Indicator it is written under *)
SelectsBoloIndicatorChoice2 ==
    \A message \in CheckedBoloIndicatorChoice2 :
        LET sent == EncodeBoloIndicatorChoice2(message)
            read == DecodeBoloIndicatorChoice2(message.tag, sent)
        IN  read.ok /\ read.value.tag = message.tag

(* A National Bbo Indicator is selected by the National Bbo Indicator it is written under *)
SelectsNationalBboIndicatorChoice6 ==
    \A message \in CheckedNationalBboIndicatorChoice6 :
        LET sent == EncodeNationalBboIndicatorChoice6(message)
            read == DecodeNationalBboIndicatorChoice6(message.tag, sent)
        IN  read.ok /\ read.value.tag = message.tag

(* A Bolo Indicator is selected by the Bolo Indicator it is written under *)
SelectsBoloIndicatorChoice3 ==
    \A message \in CheckedBoloIndicatorChoice3 :
        LET sent == EncodeBoloIndicatorChoice3(message)
            read == DecodeBoloIndicatorChoice3(message.tag, sent)
        IN  read.ok /\ read.value.tag = message.tag

(* A Bolo Indicator is selected by the Bolo Indicator it is written under *)
SelectsBoloIndicatorChoice4 ==
    \A message \in CheckedBoloIndicatorChoice4 :
        LET sent == EncodeBoloIndicatorChoice4(message)
            read == DecodeBoloIndicatorChoice4(message.tag, sent)
        IN  read.ok /\ read.value.tag = message.tag

(* A Bolo Indicator is selected by the Bolo Indicator it is written under *)
SelectsBoloIndicatorChoice5 ==
    \A message \in CheckedBoloIndicatorChoice5 :
        LET sent == EncodeBoloIndicatorChoice5(message)
            read == DecodeBoloIndicatorChoice5(message.tag, sent)
        IN  read.ok /\ read.value.tag = message.tag

(* A Bolo Indicator is selected by the Bolo Indicator it is written under *)
SelectsBoloIndicatorChoice6 ==
    \A message \in CheckedBoloIndicatorChoice6 :
        LET sent == EncodeBoloIndicatorChoice6(message)
            read == DecodeBoloIndicatorChoice6(message.tag, sent)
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

(* The same bytes, each holding which 256 its position is in *)
Paged(first, width) == [index \in 1 .. width |-> (first + index - 2) \div 256]

(* SIP Block Timestamp laid out: what each field holds, and the bytes the model sends it as *)
LaidSipBlockTimestamp ==
    << [ value |-> [ seconds     |-> Placed(1, 4),
                     nanoseconds |-> Placed(5, 4) ],
         sent  |-> Placed(1, 8) ] >>

(* SIP Block Timestamp writes every byte where the model places it, and reads it from there *)
LayoutSipBlockTimestamp ==
    \A at \in DOMAIN LaidSipBlockTimestamp :
        LET laid == LaidSipBlockTimestamp[at]
            read == DecodeSipBlockTimestamp(laid.sent)
        IN  /\ EncodeSipBlockTimestamp(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Timestamp 1 laid out: what each field holds, and the bytes the model sends it as *)
LaidTimestamp1 ==
    << [ value |-> [ seconds     |-> Placed(1, 4),
                     nanoseconds |-> Placed(5, 4) ],
         sent  |-> Placed(1, 8) ] >>

(* Timestamp 1 writes every byte where the model places it, and reads it from there *)
LayoutTimestamp1 ==
    \A at \in DOMAIN LaidTimestamp1 :
        LET laid == LaidTimestamp1[at]
            read == DecodeTimestamp1(laid.sent)
        IN  /\ EncodeTimestamp1(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Symbol Reference Data Message laid out: what each field holds, and the bytes the model sends it as *)
LaidSymbolReferenceDataMessage ==
    << [ value |-> [ participantId                            |-> Placed(1, 1),
                     timestamp1                               |-> LaidTimestamp1[1].value,
                     messageId                                |-> Placed(10, 1),
                     transactionId                            |-> Placed(11, 4),
                     participantReferenceNumber               |-> Placed(15, 8),
                     securitySymbol                           |-> Placed(23, 11),
                     priorSecuritySymbol                      |-> Placed(34, 11),
                     primaryListingMarketParticipantId        |-> Placed(45, 1),
                     primaryListingMarketPreviousClosingPrice |-> Placed(46, 8),
                     consolidatedClosingPrice                 |-> Placed(54, 8),
                     roundLotSize                             |-> Placed(62, 2),
                     minimumPriceIncrementIndicator           |-> Placed(64, 1),
                     luldTier                                 |-> Placed(65, 1),
                     luldLeverageRatio                        |-> Placed(66, 4),
                     test                                     |-> Placed(70, 1),
                     ipo                                      |-> Placed(71, 1),
                     financialStatusIndicator                 |-> Placed(72, 1),
                     shortSaleRestrictionIndicator            |-> Placed(73, 1),
                     haltReason                               |-> Placed(74, 1),
                     instrumentType                           |-> Placed(75, 1),
                     reserved                                 |-> Placed(76, 1),
                     secondReserved                           |-> Placed(77, 1),
                     reserved128                              |-> Placed(78, 128) ],
         sent  |-> Placed(1, 1) \o LaidTimestamp1[1].sent \o Placed(10, 196) ] >>

(* Symbol Reference Data Message writes every byte where the model places it, and reads it from there *)
LayoutSymbolReferenceDataMessage ==
    \A at \in DOMAIN LaidSymbolReferenceDataMessage :
        LET laid == LaidSymbolReferenceDataMessage[at]
            read == DecodeSymbolReferenceDataMessage(laid.sent)
        IN  /\ EncodeSymbolReferenceDataMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Administrative Message laid out: what each field holds, and the bytes the model sends it as *)
LaidAdministrativeMessage ==
    << [ value |-> [ administrativeMessagePayload |-> [tag |-> SymbolReferenceDataMessageCode, body |-> LaidSymbolReferenceDataMessage[1].value] ],
         sent  |-> <<83>> \o LaidSymbolReferenceDataMessage[1].sent ] >>

(* Administrative Message writes every byte where the model places it, and reads it from there *)
LayoutAdministrativeMessage ==
    \A at \in DOMAIN LaidAdministrativeMessage :
        LET laid == LaidAdministrativeMessage[at]
            read == DecodeAdministrativeMessage(laid.sent)
        IN  /\ EncodeAdministrativeMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Timestamp 1 laid out: what each field holds, and the bytes the model sends it as *)
LaidTimestamp12 ==
    << [ value |-> [ seconds     |-> Placed(1, 4),
                     nanoseconds |-> Placed(5, 4) ],
         sent  |-> Placed(1, 8) ] >>

(* Timestamp 1 writes every byte where the model places it, and reads it from there *)
LayoutTimestamp12 ==
    \A at \in DOMAIN LaidTimestamp12 :
        LET laid == LaidTimestamp12[at]
            read == DecodeTimestamp12(laid.sent)
        IN  /\ EncodeTimestamp12(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Start Of Day Message laid out: what each field holds, and the bytes the model sends it as *)
LaidStartOfDayMessage ==
    << [ value |-> [ participantId              |-> Placed(1, 1),
                     timestamp1                 |-> LaidTimestamp12[1].value,
                     messageId                  |-> Placed(10, 1),
                     transactionId              |-> Placed(11, 4),
                     participantReferenceNumber |-> Placed(15, 8) ],
         sent  |-> Placed(1, 1) \o LaidTimestamp12[1].sent \o Placed(10, 13) ] >>

(* Start Of Day Message writes every byte where the model places it, and reads it from there *)
LayoutStartOfDayMessage ==
    \A at \in DOMAIN LaidStartOfDayMessage :
        LET laid == LaidStartOfDayMessage[at]
            read == DecodeStartOfDayMessage(laid.sent)
        IN  /\ EncodeStartOfDayMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Timestamp 1 laid out: what each field holds, and the bytes the model sends it as *)
LaidTimestamp13 ==
    << [ value |-> [ seconds     |-> Placed(1, 4),
                     nanoseconds |-> Placed(5, 4) ],
         sent  |-> Placed(1, 8) ] >>

(* Timestamp 1 writes every byte where the model places it, and reads it from there *)
LayoutTimestamp13 ==
    \A at \in DOMAIN LaidTimestamp13 :
        LET laid == LaidTimestamp13[at]
            read == DecodeTimestamp13(laid.sent)
        IN  /\ EncodeTimestamp13(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Finra Close Message laid out: what each field holds, and the bytes the model sends it as *)
LaidFinraCloseMessage ==
    << [ value |-> [ participantId              |-> Placed(1, 1),
                     timestamp1                 |-> LaidTimestamp13[1].value,
                     messageId                  |-> Placed(10, 1),
                     transactionId              |-> Placed(11, 4),
                     participantReferenceNumber |-> Placed(15, 8) ],
         sent  |-> Placed(1, 1) \o LaidTimestamp13[1].sent \o Placed(10, 13) ] >>

(* Finra Close Message writes every byte where the model places it, and reads it from there *)
LayoutFinraCloseMessage ==
    \A at \in DOMAIN LaidFinraCloseMessage :
        LET laid == LaidFinraCloseMessage[at]
            read == DecodeFinraCloseMessage(laid.sent)
        IN  /\ EncodeFinraCloseMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Timestamp 1 laid out: what each field holds, and the bytes the model sends it as *)
LaidTimestamp14 ==
    << [ value |-> [ seconds     |-> Placed(1, 4),
                     nanoseconds |-> Placed(5, 4) ],
         sent  |-> Placed(1, 8) ] >>

(* Timestamp 1 writes every byte where the model places it, and reads it from there *)
LayoutTimestamp14 ==
    \A at \in DOMAIN LaidTimestamp14 :
        LET laid == LaidTimestamp14[at]
            read == DecodeTimestamp14(laid.sent)
        IN  /\ EncodeTimestamp14(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Reset Block Sequence Number Message laid out: what each field holds, and the bytes the model sends it as *)
LaidResetBlockSequenceNumberMessage ==
    << [ value |-> [ participantId              |-> Placed(1, 1),
                     timestamp1                 |-> LaidTimestamp14[1].value,
                     messageId                  |-> Placed(10, 1),
                     transactionId              |-> Placed(11, 4),
                     participantReferenceNumber |-> Placed(15, 8) ],
         sent  |-> Placed(1, 1) \o LaidTimestamp14[1].sent \o Placed(10, 13) ] >>

(* Reset Block Sequence Number Message writes every byte where the model places it, and reads it from there *)
LayoutResetBlockSequenceNumberMessage ==
    \A at \in DOMAIN LaidResetBlockSequenceNumberMessage :
        LET laid == LaidResetBlockSequenceNumberMessage[at]
            read == DecodeResetBlockSequenceNumberMessage(laid.sent)
        IN  /\ EncodeResetBlockSequenceNumberMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Timestamp 1 laid out: what each field holds, and the bytes the model sends it as *)
LaidTimestamp15 ==
    << [ value |-> [ seconds     |-> Placed(1, 4),
                     nanoseconds |-> Placed(5, 4) ],
         sent  |-> Placed(1, 8) ] >>

(* Timestamp 1 writes every byte where the model places it, and reads it from there *)
LayoutTimestamp15 ==
    \A at \in DOMAIN LaidTimestamp15 :
        LET laid == LaidTimestamp15[at]
            read == DecodeTimestamp15(laid.sent)
        IN  /\ EncodeTimestamp15(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Finra Open Message laid out: what each field holds, and the bytes the model sends it as *)
LaidFinraOpenMessage ==
    << [ value |-> [ participantId              |-> Placed(1, 1),
                     timestamp1                 |-> LaidTimestamp15[1].value,
                     messageId                  |-> Placed(10, 1),
                     transactionId              |-> Placed(11, 4),
                     participantReferenceNumber |-> Placed(15, 8) ],
         sent  |-> Placed(1, 1) \o LaidTimestamp15[1].sent \o Placed(10, 13) ] >>

(* Finra Open Message writes every byte where the model places it, and reads it from there *)
LayoutFinraOpenMessage ==
    \A at \in DOMAIN LaidFinraOpenMessage :
        LET laid == LaidFinraOpenMessage[at]
            read == DecodeFinraOpenMessage(laid.sent)
        IN  /\ EncodeFinraOpenMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Timestamp 1 laid out: what each field holds, and the bytes the model sends it as *)
LaidTimestamp16 ==
    << [ value |-> [ seconds     |-> Placed(1, 4),
                     nanoseconds |-> Placed(5, 4) ],
         sent  |-> Placed(1, 8) ] >>

(* Timestamp 1 writes every byte where the model places it, and reads it from there *)
LayoutTimestamp16 ==
    \A at \in DOMAIN LaidTimestamp16 :
        LET laid == LaidTimestamp16[at]
            read == DecodeTimestamp16(laid.sent)
        IN  /\ EncodeTimestamp16(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Disaster Recovery Data Center Activation Message laid out: what each field holds, and the bytes the model sends it as *)
LaidDisasterRecoveryDataCenterActivationMessage ==
    << [ value |-> [ participantId              |-> Placed(1, 1),
                     timestamp1                 |-> LaidTimestamp16[1].value,
                     messageId                  |-> Placed(10, 1),
                     transactionId              |-> Placed(11, 4),
                     participantReferenceNumber |-> Placed(15, 8) ],
         sent  |-> Placed(1, 1) \o LaidTimestamp16[1].sent \o Placed(10, 13) ] >>

(* Disaster Recovery Data Center Activation Message writes every byte where the model places it, and reads it from there *)
LayoutDisasterRecoveryDataCenterActivationMessage ==
    \A at \in DOMAIN LaidDisasterRecoveryDataCenterActivationMessage :
        LET laid == LaidDisasterRecoveryDataCenterActivationMessage[at]
            read == DecodeDisasterRecoveryDataCenterActivationMessage(laid.sent)
        IN  /\ EncodeDisasterRecoveryDataCenterActivationMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Timestamp 1 laid out: what each field holds, and the bytes the model sends it as *)
LaidTimestamp17 ==
    << [ value |-> [ seconds     |-> Placed(1, 4),
                     nanoseconds |-> Placed(5, 4) ],
         sent  |-> Placed(1, 8) ] >>

(* Timestamp 1 writes every byte where the model places it, and reads it from there *)
LayoutTimestamp17 ==
    \A at \in DOMAIN LaidTimestamp17 :
        LET laid == LaidTimestamp17[at]
            read == DecodeTimestamp17(laid.sent)
        IN  /\ EncodeTimestamp17(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Line Integrity Message laid out: what each field holds, and the bytes the model sends it as *)
LaidLineIntegrityMessage ==
    << [ value |-> [ participantId              |-> Placed(1, 1),
                     timestamp1                 |-> LaidTimestamp17[1].value,
                     messageId                  |-> Placed(10, 1),
                     transactionId              |-> Placed(11, 4),
                     participantReferenceNumber |-> Placed(15, 8) ],
         sent  |-> Placed(1, 1) \o LaidTimestamp17[1].sent \o Placed(10, 13) ] >>

(* Line Integrity Message writes every byte where the model places it, and reads it from there *)
LayoutLineIntegrityMessage ==
    \A at \in DOMAIN LaidLineIntegrityMessage :
        LET laid == LaidLineIntegrityMessage[at]
            read == DecodeLineIntegrityMessage(laid.sent)
        IN  /\ EncodeLineIntegrityMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Timestamp 1 laid out: what each field holds, and the bytes the model sends it as *)
LaidTimestamp18 ==
    << [ value |-> [ seconds     |-> Placed(1, 4),
                     nanoseconds |-> Placed(5, 4) ],
         sent  |-> Placed(1, 8) ] >>

(* Timestamp 1 writes every byte where the model places it, and reads it from there *)
LayoutTimestamp18 ==
    \A at \in DOMAIN LaidTimestamp18 :
        LET laid == LaidTimestamp18[at]
            read == DecodeTimestamp18(laid.sent)
        IN  /\ EncodeTimestamp18(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* End Of Day Message laid out: what each field holds, and the bytes the model sends it as *)
LaidEndOfDayMessage ==
    << [ value |-> [ participantId              |-> Placed(1, 1),
                     timestamp1                 |-> LaidTimestamp18[1].value,
                     messageId                  |-> Placed(10, 1),
                     transactionId              |-> Placed(11, 4),
                     participantReferenceNumber |-> Placed(15, 8) ],
         sent  |-> Placed(1, 1) \o LaidTimestamp18[1].sent \o Placed(10, 13) ] >>

(* End Of Day Message writes every byte where the model places it, and reads it from there *)
LayoutEndOfDayMessage ==
    \A at \in DOMAIN LaidEndOfDayMessage :
        LET laid == LaidEndOfDayMessage[at]
            read == DecodeEndOfDayMessage(laid.sent)
        IN  /\ EncodeEndOfDayMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Control Message laid out: what each field holds, and the bytes the model sends it as *)
LaidControlMessage ==
    << [ value |-> [ controlMessagePayload |-> [tag |-> StartOfDayMessageCode, body |-> LaidStartOfDayMessage[1].value] ],
         sent  |-> <<65>> \o LaidStartOfDayMessage[1].sent ],
       [ value |-> [ controlMessagePayload |-> [tag |-> FinraCloseMessageCode, body |-> LaidFinraCloseMessage[1].value] ],
         sent  |-> <<67>> \o LaidFinraCloseMessage[1].sent ],
       [ value |-> [ controlMessagePayload |-> [tag |-> ResetBlockSequenceNumberMessageCode, body |-> LaidResetBlockSequenceNumberMessage[1].value] ],
         sent  |-> <<76>> \o LaidResetBlockSequenceNumberMessage[1].sent ],
       [ value |-> [ controlMessagePayload |-> [tag |-> FinraOpenMessageCode, body |-> LaidFinraOpenMessage[1].value] ],
         sent  |-> <<79>> \o LaidFinraOpenMessage[1].sent ],
       [ value |-> [ controlMessagePayload |-> [tag |-> DisasterRecoveryDataCenterActivationMessageCode, body |-> LaidDisasterRecoveryDataCenterActivationMessage[1].value] ],
         sent  |-> <<80>> \o LaidDisasterRecoveryDataCenterActivationMessage[1].sent ],
       [ value |-> [ controlMessagePayload |-> [tag |-> LineIntegrityMessageCode, body |-> LaidLineIntegrityMessage[1].value] ],
         sent  |-> <<84>> \o LaidLineIntegrityMessage[1].sent ],
       [ value |-> [ controlMessagePayload |-> [tag |-> EndOfDayMessageCode, body |-> LaidEndOfDayMessage[1].value] ],
         sent  |-> <<90>> \o LaidEndOfDayMessage[1].sent ] >>

(* Control Message writes every byte where the model places it, and reads it from there *)
LayoutControlMessage ==
    \A at \in DOMAIN LaidControlMessage :
        LET laid == LaidControlMessage[at]
            read == DecodeControlMessage(laid.sent)
        IN  /\ EncodeControlMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Timestamp 1 laid out: what each field holds, and the bytes the model sends it as *)
LaidTimestamp19 ==
    << [ value |-> [ seconds     |-> Placed(1, 4),
                     nanoseconds |-> Placed(5, 4) ],
         sent  |-> Placed(1, 8) ] >>

(* Timestamp 1 writes every byte where the model places it, and reads it from there *)
LayoutTimestamp19 ==
    \A at \in DOMAIN LaidTimestamp19 :
        LET laid == LaidTimestamp19[at]
            read == DecodeTimestamp19(laid.sent)
        IN  /\ EncodeTimestamp19(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Market Wide Circuit Breaker Decline Level Status Message laid out: what each field holds, and the bytes the model sends it as *)
LaidMarketWideCircuitBreakerDeclineLevelStatusMessage ==
    << [ value |-> [ participantId              |-> Placed(1, 1),
                     timestamp1                 |-> LaidTimestamp19[1].value,
                     messageId                  |-> Placed(10, 1),
                     transactionId              |-> Placed(11, 4),
                     participantReferenceNumber |-> Placed(15, 8),
                     mwcbLevel1                 |-> Placed(23, 8),
                     mwcbLevel2                 |-> Placed(31, 8),
                     mwcbLevel3                 |-> Placed(39, 8),
                     reserved                   |-> Placed(47, 1) ],
         sent  |-> Placed(1, 1) \o LaidTimestamp19[1].sent \o Placed(10, 38) ] >>

(* Market Wide Circuit Breaker Decline Level Status Message writes every byte where the model places it, and reads it from there *)
LayoutMarketWideCircuitBreakerDeclineLevelStatusMessage ==
    \A at \in DOMAIN LaidMarketWideCircuitBreakerDeclineLevelStatusMessage :
        LET laid == LaidMarketWideCircuitBreakerDeclineLevelStatusMessage[at]
            read == DecodeMarketWideCircuitBreakerDeclineLevelStatusMessage(laid.sent)
        IN  /\ EncodeMarketWideCircuitBreakerDeclineLevelStatusMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Timestamp 1 laid out: what each field holds, and the bytes the model sends it as *)
LaidTimestamp110 ==
    << [ value |-> [ seconds     |-> Placed(1, 4),
                     nanoseconds |-> Placed(5, 4) ],
         sent  |-> Placed(1, 8) ] >>

(* Timestamp 1 writes every byte where the model places it, and reads it from there *)
LayoutTimestamp110 ==
    \A at \in DOMAIN LaidTimestamp110 :
        LET laid == LaidTimestamp110[at]
            read == DecodeTimestamp110(laid.sent)
        IN  /\ EncodeTimestamp110(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Market Wide Circuit Breaker Status Message laid out: what each field holds, and the bytes the model sends it as *)
LaidMarketWideCircuitBreakerStatusMessage ==
    << [ value |-> [ participantId                          |-> Placed(1, 1),
                     timestamp1                             |-> LaidTimestamp110[1].value,
                     messageId                              |-> Placed(10, 1),
                     transactionId                          |-> Placed(11, 4),
                     participantReferenceNumber             |-> Placed(15, 8),
                     marketWideCircuitBreakerLevelIndicator |-> Placed(23, 1),
                     reserved                               |-> Placed(24, 1) ],
         sent  |-> Placed(1, 1) \o LaidTimestamp110[1].sent \o Placed(10, 15) ] >>

(* Market Wide Circuit Breaker Status Message writes every byte where the model places it, and reads it from there *)
LayoutMarketWideCircuitBreakerStatusMessage ==
    \A at \in DOMAIN LaidMarketWideCircuitBreakerStatusMessage :
        LET laid == LaidMarketWideCircuitBreakerStatusMessage[at]
            read == DecodeMarketWideCircuitBreakerStatusMessage(laid.sent)
        IN  /\ EncodeMarketWideCircuitBreakerStatusMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Market Status Message laid out: what each field holds, and the bytes the model sends it as *)
LaidMarketStatusMessage ==
    << [ value |-> [ marketStatusMessagePayload |-> [tag |-> MarketWideCircuitBreakerDeclineLevelStatusMessageCode, body |-> LaidMarketWideCircuitBreakerDeclineLevelStatusMessage[1].value] ],
         sent  |-> <<75>> \o LaidMarketWideCircuitBreakerDeclineLevelStatusMessage[1].sent ],
       [ value |-> [ marketStatusMessagePayload |-> [tag |-> MarketWideCircuitBreakerStatusMessageCode, body |-> LaidMarketWideCircuitBreakerStatusMessage[1].value] ],
         sent  |-> <<76>> \o LaidMarketWideCircuitBreakerStatusMessage[1].sent ] >>

(* Market Status Message writes every byte where the model places it, and reads it from there *)
LayoutMarketStatusMessage ==
    \A at \in DOMAIN LaidMarketStatusMessage :
        LET laid == LaidMarketStatusMessage[at]
            read == DecodeMarketStatusMessage(laid.sent)
        IN  /\ EncodeMarketStatusMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Timestamp 1 laid out: what each field holds, and the bytes the model sends it as *)
LaidTimestamp111 ==
    << [ value |-> [ seconds     |-> Placed(1, 4),
                     nanoseconds |-> Placed(5, 4) ],
         sent  |-> Placed(1, 8) ] >>

(* Timestamp 1 writes every byte where the model places it, and reads it from there *)
LayoutTimestamp111 ==
    \A at \in DOMAIN LaidTimestamp111 :
        LET laid == LaidTimestamp111[at]
            read == DecodeTimestamp111(laid.sent)
        IN  /\ EncodeTimestamp111(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Auction Status Message laid out: what each field holds, and the bytes the model sends it as *)
LaidAuctionStatusMessage ==
    << [ value |-> [ participantId                     |-> Placed(1, 1),
                     timestamp1                        |-> LaidTimestamp111[1].value,
                     messageId                         |-> Placed(10, 1),
                     transactionId                     |-> Placed(11, 4),
                     participantReferenceNumber        |-> Placed(15, 8),
                     securitySymbol                    |-> Placed(23, 11),
                     instrumentType                    |-> Placed(34, 1),
                     auctionCollarReferencePrice       |-> Placed(35, 8),
                     auctionCollarUpperThresholdPrice  |-> Placed(43, 8),
                     auctionCollarLowerThresholdPrice  |-> Placed(51, 8),
                     numberOfExtensions                |-> Placed(59, 1),
                     shortSaleRestrictionIndicator     |-> Placed(60, 1),
                     primaryListingMarketParticipantId |-> Placed(61, 1),
                     financialStatusIndicator          |-> Placed(62, 1),
                     reserved62                        |-> Placed(63, 62) ],
         sent  |-> Placed(1, 1) \o LaidTimestamp111[1].sent \o Placed(10, 115) ] >>

(* Auction Status Message writes every byte where the model places it, and reads it from there *)
LayoutAuctionStatusMessage ==
    \A at \in DOMAIN LaidAuctionStatusMessage :
        LET laid == LaidAuctionStatusMessage[at]
            read == DecodeAuctionStatusMessage(laid.sent)
        IN  /\ EncodeAuctionStatusMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Timestamp 1 laid out: what each field holds, and the bytes the model sends it as *)
LaidTimestamp112 ==
    << [ value |-> [ seconds     |-> Placed(1, 4),
                     nanoseconds |-> Placed(5, 4) ],
         sent  |-> Placed(1, 8) ] >>

(* Timestamp 1 writes every byte where the model places it, and reads it from there *)
LayoutTimestamp112 ==
    \A at \in DOMAIN LaidTimestamp112 :
        LET laid == LaidTimestamp112[at]
            read == DecodeTimestamp112(laid.sent)
        IN  /\ EncodeTimestamp112(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* National Best Bid Long Appendage laid out: what each field holds, and the bytes the model sends it as *)
LaidNationalBestBidLongAppendage ==
    << [ value |-> [ bestBidParticipantId      |-> Placed(1, 1),
                     bestBidQuoteCondition     |-> Placed(2, 1),
                     bestBidPriceLong          |-> Placed(3, 8),
                     bestBidSizeLong           |-> Placed(11, 4),
                     finraBestBidMarketMakerId |-> Placed(15, 4) ],
         sent  |-> Placed(1, 18) ] >>

(* National Best Bid Long Appendage writes every byte where the model places it, and reads it from there *)
LayoutNationalBestBidLongAppendage ==
    \A at \in DOMAIN LaidNationalBestBidLongAppendage :
        LET laid == LaidNationalBestBidLongAppendage[at]
            read == DecodeNationalBestBidLongAppendage(laid.sent)
        IN  /\ EncodeNationalBestBidLongAppendage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* National Best Offer Long Appendage laid out: what each field holds, and the bytes the model sends it as *)
LaidNationalBestOfferLongAppendage ==
    << [ value |-> [ bestOfferParticipantId      |-> Placed(1, 1),
                     bestOfferQuoteCondition     |-> Placed(2, 1),
                     bestOfferPriceLong          |-> Placed(3, 8),
                     bestOfferSizeLong           |-> Placed(11, 4),
                     finraBestOfferMarketMakerId |-> Placed(15, 4) ],
         sent  |-> Placed(1, 18) ] >>

(* National Best Offer Long Appendage writes every byte where the model places it, and reads it from there *)
LayoutNationalBestOfferLongAppendage ==
    \A at \in DOMAIN LaidNationalBestOfferLongAppendage :
        LET laid == LaidNationalBestOfferLongAppendage[at]
            read == DecodeNationalBestOfferLongAppendage(laid.sent)
        IN  /\ EncodeNationalBestOfferLongAppendage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* National Best Bid And Offer Long Appendage laid out: what each field holds, and the bytes the model sends it as *)
LaidNationalBestBidAndOfferLongAppendage ==
    << [ value |-> [ bestBidParticipantId        |-> Placed(1, 1),
                     bestBidQuoteCondition       |-> Placed(2, 1),
                     bestBidPriceLong            |-> Placed(3, 8),
                     bestBidSizeLong             |-> Placed(11, 4),
                     finraBestBidMarketMakerId   |-> Placed(15, 4),
                     bestOfferParticipantId      |-> Placed(19, 1),
                     bestOfferQuoteCondition     |-> Placed(20, 1),
                     bestOfferPriceLong          |-> Placed(21, 8),
                     bestOfferSizeLong           |-> Placed(29, 4),
                     finraBestOfferMarketMakerId |-> Placed(33, 4) ],
         sent  |-> Placed(1, 36) ] >>

(* National Best Bid And Offer Long Appendage writes every byte where the model places it, and reads it from there *)
LayoutNationalBestBidAndOfferLongAppendage ==
    \A at \in DOMAIN LaidNationalBestBidAndOfferLongAppendage :
        LET laid == LaidNationalBestBidAndOfferLongAppendage[at]
            read == DecodeNationalBestBidAndOfferLongAppendage(laid.sent)
        IN  /\ EncodeNationalBestBidAndOfferLongAppendage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* National Best Bid Short Appendage laid out: what each field holds, and the bytes the model sends it as *)
LaidNationalBestBidShortAppendage ==
    << [ value |-> [ bestBidParticipantId |-> Placed(1, 1),
                     bestBidPriceShort    |-> Placed(2, 2),
                     bestBidSizeShort     |-> Placed(4, 2) ],
         sent  |-> Placed(1, 5) ] >>

(* National Best Bid Short Appendage writes every byte where the model places it, and reads it from there *)
LayoutNationalBestBidShortAppendage ==
    \A at \in DOMAIN LaidNationalBestBidShortAppendage :
        LET laid == LaidNationalBestBidShortAppendage[at]
            read == DecodeNationalBestBidShortAppendage(laid.sent)
        IN  /\ EncodeNationalBestBidShortAppendage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* National Best Offer Short Appendage laid out: what each field holds, and the bytes the model sends it as *)
LaidNationalBestOfferShortAppendage ==
    << [ value |-> [ bestOfferParticipantId |-> Placed(1, 1),
                     bestOfferPriceShort    |-> Placed(2, 2),
                     bestOfferSizeShort     |-> Placed(4, 2) ],
         sent  |-> Placed(1, 5) ] >>

(* National Best Offer Short Appendage writes every byte where the model places it, and reads it from there *)
LayoutNationalBestOfferShortAppendage ==
    \A at \in DOMAIN LaidNationalBestOfferShortAppendage :
        LET laid == LaidNationalBestOfferShortAppendage[at]
            read == DecodeNationalBestOfferShortAppendage(laid.sent)
        IN  /\ EncodeNationalBestOfferShortAppendage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* National Best Bid And Offer Short Appendage laid out: what each field holds, and the bytes the model sends it as *)
LaidNationalBestBidAndOfferShortAppendage ==
    << [ value |-> [ bestBidParticipantId   |-> Placed(1, 1),
                     bestBidPriceShort      |-> Placed(2, 2),
                     bestBidSizeShort       |-> Placed(4, 2),
                     bestOfferParticipantId |-> Placed(6, 1),
                     bestOfferPriceShort    |-> Placed(7, 2),
                     bestOfferSizeShort     |-> Placed(9, 2) ],
         sent  |-> Placed(1, 10) ] >>

(* National Best Bid And Offer Short Appendage writes every byte where the model places it, and reads it from there *)
LayoutNationalBestBidAndOfferShortAppendage ==
    \A at \in DOMAIN LaidNationalBestBidAndOfferShortAppendage :
        LET laid == LaidNationalBestBidAndOfferShortAppendage[at]
            read == DecodeNationalBestBidAndOfferShortAppendage(laid.sent)
        IN  /\ EncodeNationalBestBidAndOfferShortAppendage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Short Quote Message laid out: what each field holds, and the bytes the model sends it as *)
LaidShortQuoteMessage ==
    LET first ==
            [ participantId                     |-> Placed(1, 1),
              timestamp1                        |-> LaidTimestamp112[1].value,
              messageId                         |-> Placed(10, 1),
              transactionId                     |-> Placed(11, 4),
              participantReferenceNumber        |-> Placed(15, 8),
              securitySymbol5                   |-> Placed(23, 5),
              bidPriceShort                     |-> Placed(28, 2),
              bidSizeShort                      |-> Placed(30, 2),
              offerPriceShort                   |-> Placed(32, 2),
              offerSizeShort                    |-> Placed(34, 2),
              primaryListingMarketParticipantId |-> Placed(36, 1),
              nationalBboIndicatorChoice        |-> [tag |-> NationalBestBidLongAppendageCode, body |-> LaidNationalBestBidLongAppendage[1].value] ]
    IN
    << [ value |-> first,
         sent  |-> Placed(1, 1) \o LaidTimestamp112[1].sent \o Placed(10, 27) \o <<81>> \o LaidNationalBestBidLongAppendage[1].sent ],
       [ value |-> [first EXCEPT !.nationalBboIndicatorChoice = [tag |-> NationalBestOfferLongAppendageCode, body |-> LaidNationalBestOfferLongAppendage[1].value]],
         sent  |-> Placed(1, 1) \o LaidTimestamp112[1].sent \o Placed(10, 27) \o <<68>> \o LaidNationalBestOfferLongAppendage[1].sent ],
       [ value |-> [first EXCEPT !.nationalBboIndicatorChoice = [tag |-> NationalBestBidAndOfferLongAppendageCode, body |-> LaidNationalBestBidAndOfferLongAppendage[1].value]],
         sent  |-> Placed(1, 1) \o LaidTimestamp112[1].sent \o Placed(10, 27) \o <<85>> \o LaidNationalBestBidAndOfferLongAppendage[1].sent ],
       [ value |-> [first EXCEPT !.nationalBboIndicatorChoice = [tag |-> NationalBestBidShortAppendageCode, body |-> LaidNationalBestBidShortAppendage[1].value]],
         sent  |-> Placed(1, 1) \o LaidTimestamp112[1].sent \o Placed(10, 27) \o <<80>> \o LaidNationalBestBidShortAppendage[1].sent ],
       [ value |-> [first EXCEPT !.nationalBboIndicatorChoice = [tag |-> NationalBestOfferShortAppendageCode, body |-> LaidNationalBestOfferShortAppendage[1].value]],
         sent  |-> Placed(1, 1) \o LaidTimestamp112[1].sent \o Placed(10, 27) \o <<67>> \o LaidNationalBestOfferShortAppendage[1].sent ],
       [ value |-> [first EXCEPT !.nationalBboIndicatorChoice = [tag |-> NationalBestBidAndOfferShortAppendageCode, body |-> LaidNationalBestBidAndOfferShortAppendage[1].value]],
         sent  |-> Placed(1, 1) \o LaidTimestamp112[1].sent \o Placed(10, 27) \o <<84>> \o LaidNationalBestBidAndOfferShortAppendage[1].sent ],
       [ value |-> [first EXCEPT !.nationalBboIndicatorChoice = [tag |-> NationalBboIndicatorNoneCode, body |-> [empty |-> 0]]],
         sent  |-> Placed(1, 1) \o LaidTimestamp112[1].sent \o Placed(10, 27) \o <<0>> ] >>

(* Short Quote Message writes every byte where the model places it, and reads it from there *)
LayoutShortQuoteMessage ==
    \A at \in DOMAIN LaidShortQuoteMessage :
        LET laid == LaidShortQuoteMessage[at]
            read == DecodeShortQuoteMessage(laid.sent)
        IN  /\ EncodeShortQuoteMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Timestamp 1 laid out: what each field holds, and the bytes the model sends it as *)
LaidTimestamp113 ==
    << [ value |-> [ seconds     |-> Placed(1, 4),
                     nanoseconds |-> Placed(5, 4) ],
         sent  |-> Placed(1, 8) ] >>

(* Timestamp 1 writes every byte where the model places it, and reads it from there *)
LayoutTimestamp113 ==
    \A at \in DOMAIN LaidTimestamp113 :
        LET laid == LaidTimestamp113[at]
            read == DecodeTimestamp113(laid.sent)
        IN  /\ EncodeTimestamp113(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Timestamp 2 laid out: what each field holds, and the bytes the model sends it as *)
LaidTimestamp2 ==
    << [ value |-> [ seconds     |-> Placed(1, 4),
                     nanoseconds |-> Placed(5, 4) ],
         sent  |-> Placed(1, 8) ] >>

(* Timestamp 2 writes every byte where the model places it, and reads it from there *)
LayoutTimestamp2 ==
    \A at \in DOMAIN LaidTimestamp2 :
        LET laid == LaidTimestamp2[at]
            read == DecodeTimestamp2(laid.sent)
        IN  /\ EncodeTimestamp2(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* National Best Bid Long Appendage laid out: what each field holds, and the bytes the model sends it as *)
LaidNationalBestBidLongAppendage2 ==
    << [ value |-> [ bestBidParticipantId      |-> Placed(1, 1),
                     bestBidQuoteCondition     |-> Placed(2, 1),
                     bestBidPriceLong          |-> Placed(3, 8),
                     bestBidSizeLong           |-> Placed(11, 4),
                     finraBestBidMarketMakerId |-> Placed(15, 4) ],
         sent  |-> Placed(1, 18) ] >>

(* National Best Bid Long Appendage writes every byte where the model places it, and reads it from there *)
LayoutNationalBestBidLongAppendage2 ==
    \A at \in DOMAIN LaidNationalBestBidLongAppendage2 :
        LET laid == LaidNationalBestBidLongAppendage2[at]
            read == DecodeNationalBestBidLongAppendage2(laid.sent)
        IN  /\ EncodeNationalBestBidLongAppendage2(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* National Best Offer Long Appendage laid out: what each field holds, and the bytes the model sends it as *)
LaidNationalBestOfferLongAppendage2 ==
    << [ value |-> [ bestOfferParticipantId      |-> Placed(1, 1),
                     bestOfferQuoteCondition     |-> Placed(2, 1),
                     bestOfferPriceLong          |-> Placed(3, 8),
                     bestOfferSizeLong           |-> Placed(11, 4),
                     finraBestOfferMarketMakerId |-> Placed(15, 4) ],
         sent  |-> Placed(1, 18) ] >>

(* National Best Offer Long Appendage writes every byte where the model places it, and reads it from there *)
LayoutNationalBestOfferLongAppendage2 ==
    \A at \in DOMAIN LaidNationalBestOfferLongAppendage2 :
        LET laid == LaidNationalBestOfferLongAppendage2[at]
            read == DecodeNationalBestOfferLongAppendage2(laid.sent)
        IN  /\ EncodeNationalBestOfferLongAppendage2(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* National Best Bid And Offer Long Appendage laid out: what each field holds, and the bytes the model sends it as *)
LaidNationalBestBidAndOfferLongAppendage2 ==
    << [ value |-> [ bestBidParticipantId        |-> Placed(1, 1),
                     bestBidQuoteCondition       |-> Placed(2, 1),
                     bestBidPriceLong            |-> Placed(3, 8),
                     bestBidSizeLong             |-> Placed(11, 4),
                     finraBestBidMarketMakerId   |-> Placed(15, 4),
                     bestOfferParticipantId      |-> Placed(19, 1),
                     bestOfferQuoteCondition     |-> Placed(20, 1),
                     bestOfferPriceLong          |-> Placed(21, 8),
                     bestOfferSizeLong           |-> Placed(29, 4),
                     finraBestOfferMarketMakerId |-> Placed(33, 4) ],
         sent  |-> Placed(1, 36) ] >>

(* National Best Bid And Offer Long Appendage writes every byte where the model places it, and reads it from there *)
LayoutNationalBestBidAndOfferLongAppendage2 ==
    \A at \in DOMAIN LaidNationalBestBidAndOfferLongAppendage2 :
        LET laid == LaidNationalBestBidAndOfferLongAppendage2[at]
            read == DecodeNationalBestBidAndOfferLongAppendage2(laid.sent)
        IN  /\ EncodeNationalBestBidAndOfferLongAppendage2(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* National Best Bid Short Appendage laid out: what each field holds, and the bytes the model sends it as *)
LaidNationalBestBidShortAppendage2 ==
    << [ value |-> [ bestBidParticipantId |-> Placed(1, 1),
                     bestBidPriceShort    |-> Placed(2, 2),
                     bestBidSizeShort     |-> Placed(4, 2) ],
         sent  |-> Placed(1, 5) ] >>

(* National Best Bid Short Appendage writes every byte where the model places it, and reads it from there *)
LayoutNationalBestBidShortAppendage2 ==
    \A at \in DOMAIN LaidNationalBestBidShortAppendage2 :
        LET laid == LaidNationalBestBidShortAppendage2[at]
            read == DecodeNationalBestBidShortAppendage2(laid.sent)
        IN  /\ EncodeNationalBestBidShortAppendage2(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* National Best Offer Short Appendage laid out: what each field holds, and the bytes the model sends it as *)
LaidNationalBestOfferShortAppendage2 ==
    << [ value |-> [ bestOfferParticipantId |-> Placed(1, 1),
                     bestOfferPriceShort    |-> Placed(2, 2),
                     bestOfferSizeShort     |-> Placed(4, 2) ],
         sent  |-> Placed(1, 5) ] >>

(* National Best Offer Short Appendage writes every byte where the model places it, and reads it from there *)
LayoutNationalBestOfferShortAppendage2 ==
    \A at \in DOMAIN LaidNationalBestOfferShortAppendage2 :
        LET laid == LaidNationalBestOfferShortAppendage2[at]
            read == DecodeNationalBestOfferShortAppendage2(laid.sent)
        IN  /\ EncodeNationalBestOfferShortAppendage2(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* National Best Bid And Offer Short Appendage laid out: what each field holds, and the bytes the model sends it as *)
LaidNationalBestBidAndOfferShortAppendage2 ==
    << [ value |-> [ bestBidParticipantId   |-> Placed(1, 1),
                     bestBidPriceShort      |-> Placed(2, 2),
                     bestBidSizeShort       |-> Placed(4, 2),
                     bestOfferParticipantId |-> Placed(6, 1),
                     bestOfferPriceShort    |-> Placed(7, 2),
                     bestOfferSizeShort     |-> Placed(9, 2) ],
         sent  |-> Placed(1, 10) ] >>

(* National Best Bid And Offer Short Appendage writes every byte where the model places it, and reads it from there *)
LayoutNationalBestBidAndOfferShortAppendage2 ==
    \A at \in DOMAIN LaidNationalBestBidAndOfferShortAppendage2 :
        LET laid == LaidNationalBestBidAndOfferShortAppendage2[at]
            read == DecodeNationalBestBidAndOfferShortAppendage2(laid.sent)
        IN  /\ EncodeNationalBestBidAndOfferShortAppendage2(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Long Quote Message laid out: what each field holds, and the bytes the model sends it as *)
LaidLongQuoteMessage ==
    LET first ==
            [ participantId                     |-> Placed(1, 1),
              timestamp1                        |-> LaidTimestamp113[1].value,
              messageId                         |-> Placed(10, 1),
              transactionId                     |-> Placed(11, 4),
              participantReferenceNumber        |-> Placed(15, 8),
              securitySymbol                    |-> Placed(23, 11),
              instrumentType                    |-> Placed(34, 1),
              quoteCondition                    |-> Placed(35, 1),
              securityStatusIndicator           |-> Placed(36, 1),
              bidPriceLowerLimitPriceBand       |-> Placed(37, 8),
              bidSizeLong                       |-> Placed(45, 4),
              offerPriceUpperLimitPriceBand     |-> Placed(49, 8),
              offerSizeLong                     |-> Placed(57, 4),
              retailInterestIndicator           |-> Placed(61, 1),
              settlementCondition               |-> Placed(62, 1),
              marketCondition                   |-> Placed(63, 1),
              finraMarketMakerId                |-> Placed(64, 4),
              finraBboIndicator                 |-> Placed(68, 1),
              timestamp2                        |-> LaidTimestamp2[1].value,
              shortSaleRestrictionIndicator     |-> Placed(77, 1),
              primaryListingMarketParticipantId |-> Placed(78, 1),
              financialStatusIndicator          |-> Placed(79, 1),
              sipGeneratedMessageIdentifier     |-> Placed(80, 1),
              limitUpLimitDownLuldIndicator     |-> Placed(81, 1),
              nationalBboLuldIndicator          |-> Placed(82, 1),
              nationalBboIndicatorChoice        |-> [tag |-> NationalBestBidLongAppendageCode2, body |-> LaidNationalBestBidLongAppendage2[1].value] ]
    IN
    << [ value |-> first,
         sent  |-> Placed(1, 1) \o LaidTimestamp113[1].sent \o Placed(10, 59) \o LaidTimestamp2[1].sent \o Placed(77, 6) \o <<81>> \o LaidNationalBestBidLongAppendage2[1].sent ],
       [ value |-> [first EXCEPT !.nationalBboIndicatorChoice = [tag |-> NationalBestOfferLongAppendageCode2, body |-> LaidNationalBestOfferLongAppendage2[1].value]],
         sent  |-> Placed(1, 1) \o LaidTimestamp113[1].sent \o Placed(10, 59) \o LaidTimestamp2[1].sent \o Placed(77, 6) \o <<68>> \o LaidNationalBestOfferLongAppendage2[1].sent ],
       [ value |-> [first EXCEPT !.nationalBboIndicatorChoice = [tag |-> NationalBestBidAndOfferLongAppendageCode2, body |-> LaidNationalBestBidAndOfferLongAppendage2[1].value]],
         sent  |-> Placed(1, 1) \o LaidTimestamp113[1].sent \o Placed(10, 59) \o LaidTimestamp2[1].sent \o Placed(77, 6) \o <<85>> \o LaidNationalBestBidAndOfferLongAppendage2[1].sent ],
       [ value |-> [first EXCEPT !.nationalBboIndicatorChoice = [tag |-> NationalBestBidShortAppendageCode2, body |-> LaidNationalBestBidShortAppendage2[1].value]],
         sent  |-> Placed(1, 1) \o LaidTimestamp113[1].sent \o Placed(10, 59) \o LaidTimestamp2[1].sent \o Placed(77, 6) \o <<80>> \o LaidNationalBestBidShortAppendage2[1].sent ],
       [ value |-> [first EXCEPT !.nationalBboIndicatorChoice = [tag |-> NationalBestOfferShortAppendageCode2, body |-> LaidNationalBestOfferShortAppendage2[1].value]],
         sent  |-> Placed(1, 1) \o LaidTimestamp113[1].sent \o Placed(10, 59) \o LaidTimestamp2[1].sent \o Placed(77, 6) \o <<67>> \o LaidNationalBestOfferShortAppendage2[1].sent ],
       [ value |-> [first EXCEPT !.nationalBboIndicatorChoice = [tag |-> NationalBestBidAndOfferShortAppendageCode2, body |-> LaidNationalBestBidAndOfferShortAppendage2[1].value]],
         sent  |-> Placed(1, 1) \o LaidTimestamp113[1].sent \o Placed(10, 59) \o LaidTimestamp2[1].sent \o Placed(77, 6) \o <<84>> \o LaidNationalBestBidAndOfferShortAppendage2[1].sent ],
       [ value |-> [first EXCEPT !.nationalBboIndicatorChoice = [tag |-> NationalBboIndicatorNoneCode2, body |-> [empty |-> 0]]],
         sent  |-> Placed(1, 1) \o LaidTimestamp113[1].sent \o Placed(10, 59) \o LaidTimestamp2[1].sent \o Placed(77, 6) \o <<0>> ] >>

(* Long Quote Message writes every byte where the model places it, and reads it from there *)
LayoutLongQuoteMessage ==
    \A at \in DOMAIN LaidLongQuoteMessage :
        LET laid == LaidLongQuoteMessage[at]
            read == DecodeLongQuoteMessage(laid.sent)
        IN  /\ EncodeLongQuoteMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Timestamp 1 laid out: what each field holds, and the bytes the model sends it as *)
LaidTimestamp114 ==
    << [ value |-> [ seconds     |-> Placed(1, 4),
                     nanoseconds |-> Placed(5, 4) ],
         sent  |-> Placed(1, 8) ] >>

(* Timestamp 1 writes every byte where the model places it, and reads it from there *)
LayoutTimestamp114 ==
    \A at \in DOMAIN LaidTimestamp114 :
        LET laid == LaidTimestamp114[at]
            read == DecodeTimestamp114(laid.sent)
        IN  /\ EncodeTimestamp114(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Timestamp 2 laid out: what each field holds, and the bytes the model sends it as *)
LaidTimestamp22 ==
    << [ value |-> [ seconds     |-> Placed(1, 4),
                     nanoseconds |-> Placed(5, 4) ],
         sent  |-> Placed(1, 8) ] >>

(* Timestamp 2 writes every byte where the model places it, and reads it from there *)
LayoutTimestamp22 ==
    \A at \in DOMAIN LaidTimestamp22 :
        LET laid == LaidTimestamp22[at]
            read == DecodeTimestamp22(laid.sent)
        IN  /\ EncodeTimestamp22(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* National Best Bid Long Appendage laid out: what each field holds, and the bytes the model sends it as *)
LaidNationalBestBidLongAppendage3 ==
    << [ value |-> [ bestBidParticipantId      |-> Placed(1, 1),
                     bestBidQuoteCondition     |-> Placed(2, 1),
                     bestBidPriceLong          |-> Placed(3, 8),
                     bestBidSizeLong           |-> Placed(11, 4),
                     finraBestBidMarketMakerId |-> Placed(15, 4) ],
         sent  |-> Placed(1, 18) ] >>

(* National Best Bid Long Appendage writes every byte where the model places it, and reads it from there *)
LayoutNationalBestBidLongAppendage3 ==
    \A at \in DOMAIN LaidNationalBestBidLongAppendage3 :
        LET laid == LaidNationalBestBidLongAppendage3[at]
            read == DecodeNationalBestBidLongAppendage3(laid.sent)
        IN  /\ EncodeNationalBestBidLongAppendage3(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* National Best Offer Long Appendage laid out: what each field holds, and the bytes the model sends it as *)
LaidNationalBestOfferLongAppendage3 ==
    << [ value |-> [ bestOfferParticipantId      |-> Placed(1, 1),
                     bestOfferQuoteCondition     |-> Placed(2, 1),
                     bestOfferPriceLong          |-> Placed(3, 8),
                     bestOfferSizeLong           |-> Placed(11, 4),
                     finraBestOfferMarketMakerId |-> Placed(15, 4) ],
         sent  |-> Placed(1, 18) ] >>

(* National Best Offer Long Appendage writes every byte where the model places it, and reads it from there *)
LayoutNationalBestOfferLongAppendage3 ==
    \A at \in DOMAIN LaidNationalBestOfferLongAppendage3 :
        LET laid == LaidNationalBestOfferLongAppendage3[at]
            read == DecodeNationalBestOfferLongAppendage3(laid.sent)
        IN  /\ EncodeNationalBestOfferLongAppendage3(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* National Best Bid And Offer Long Appendage laid out: what each field holds, and the bytes the model sends it as *)
LaidNationalBestBidAndOfferLongAppendage3 ==
    << [ value |-> [ bestBidParticipantId        |-> Placed(1, 1),
                     bestBidQuoteCondition       |-> Placed(2, 1),
                     bestBidPriceLong            |-> Placed(3, 8),
                     bestBidSizeLong             |-> Placed(11, 4),
                     finraBestBidMarketMakerId   |-> Placed(15, 4),
                     bestOfferParticipantId      |-> Placed(19, 1),
                     bestOfferQuoteCondition     |-> Placed(20, 1),
                     bestOfferPriceLong          |-> Placed(21, 8),
                     bestOfferSizeLong           |-> Placed(29, 4),
                     finraBestOfferMarketMakerId |-> Placed(33, 4) ],
         sent  |-> Placed(1, 36) ] >>

(* National Best Bid And Offer Long Appendage writes every byte where the model places it, and reads it from there *)
LayoutNationalBestBidAndOfferLongAppendage3 ==
    \A at \in DOMAIN LaidNationalBestBidAndOfferLongAppendage3 :
        LET laid == LaidNationalBestBidAndOfferLongAppendage3[at]
            read == DecodeNationalBestBidAndOfferLongAppendage3(laid.sent)
        IN  /\ EncodeNationalBestBidAndOfferLongAppendage3(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* National Best Bid Short Appendage laid out: what each field holds, and the bytes the model sends it as *)
LaidNationalBestBidShortAppendage3 ==
    << [ value |-> [ bestBidParticipantId |-> Placed(1, 1),
                     bestBidPriceShort    |-> Placed(2, 2),
                     bestBidSizeShort     |-> Placed(4, 2) ],
         sent  |-> Placed(1, 5) ] >>

(* National Best Bid Short Appendage writes every byte where the model places it, and reads it from there *)
LayoutNationalBestBidShortAppendage3 ==
    \A at \in DOMAIN LaidNationalBestBidShortAppendage3 :
        LET laid == LaidNationalBestBidShortAppendage3[at]
            read == DecodeNationalBestBidShortAppendage3(laid.sent)
        IN  /\ EncodeNationalBestBidShortAppendage3(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* National Best Offer Short Appendage laid out: what each field holds, and the bytes the model sends it as *)
LaidNationalBestOfferShortAppendage3 ==
    << [ value |-> [ bestOfferParticipantId |-> Placed(1, 1),
                     bestOfferPriceShort    |-> Placed(2, 2),
                     bestOfferSizeShort     |-> Placed(4, 2) ],
         sent  |-> Placed(1, 5) ] >>

(* National Best Offer Short Appendage writes every byte where the model places it, and reads it from there *)
LayoutNationalBestOfferShortAppendage3 ==
    \A at \in DOMAIN LaidNationalBestOfferShortAppendage3 :
        LET laid == LaidNationalBestOfferShortAppendage3[at]
            read == DecodeNationalBestOfferShortAppendage3(laid.sent)
        IN  /\ EncodeNationalBestOfferShortAppendage3(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* National Best Bid And Offer Short Appendage laid out: what each field holds, and the bytes the model sends it as *)
LaidNationalBestBidAndOfferShortAppendage3 ==
    << [ value |-> [ bestBidParticipantId   |-> Placed(1, 1),
                     bestBidPriceShort      |-> Placed(2, 2),
                     bestBidSizeShort       |-> Placed(4, 2),
                     bestOfferParticipantId |-> Placed(6, 1),
                     bestOfferPriceShort    |-> Placed(7, 2),
                     bestOfferSizeShort     |-> Placed(9, 2) ],
         sent  |-> Placed(1, 10) ] >>

(* National Best Bid And Offer Short Appendage writes every byte where the model places it, and reads it from there *)
LayoutNationalBestBidAndOfferShortAppendage3 ==
    \A at \in DOMAIN LaidNationalBestBidAndOfferShortAppendage3 :
        LET laid == LaidNationalBestBidAndOfferShortAppendage3[at]
            read == DecodeNationalBestBidAndOfferShortAppendage3(laid.sent)
        IN  /\ EncodeNationalBestBidAndOfferShortAppendage3(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Special Long Quote Message laid out: what each field holds, and the bytes the model sends it as *)
LaidSpecialLongQuoteMessage ==
    LET first ==
            [ participantId                     |-> Placed(1, 1),
              timestamp1                        |-> LaidTimestamp114[1].value,
              messageId                         |-> Placed(10, 1),
              transactionId                     |-> Placed(11, 4),
              participantReferenceNumber        |-> Placed(15, 8),
              securitySymbol                    |-> Placed(23, 11),
              instrumentType                    |-> Placed(34, 1),
              quoteCondition                    |-> Placed(35, 1),
              securityStatusIndicator           |-> Placed(36, 1),
              bidPriceLong                      |-> Placed(37, 8),
              bidSizeLong                       |-> Placed(45, 4),
              offerPriceLong                    |-> Placed(49, 8),
              offerSizeLong                     |-> Placed(57, 4),
              retailInterestIndicator           |-> Placed(61, 1),
              settlementCondition               |-> Placed(62, 1),
              marketCondition                   |-> Placed(63, 1),
              finraMarketMakerId                |-> Placed(64, 4),
              finraBestBidQuoteCondition        |-> Placed(68, 1),
              finraBestBidPrice                 |-> Placed(69, 8),
              finraBestBidSize                  |-> Placed(77, 4),
              finraBestBidMarketMakerId         |-> Placed(81, 4),
              finraBestOfferQuoteCondition      |-> Placed(85, 1),
              finraBestOfferPrice               |-> Placed(86, 8),
              finraBestOfferSize                |-> Placed(94, 4),
              finraBestOfferMarketMakerId       |-> Placed(98, 4),
              timestamp2                        |-> LaidTimestamp22[1].value,
              shortSaleRestrictionIndicator     |-> Placed(110, 1),
              primaryListingMarketParticipantId |-> Placed(111, 1),
              financialStatusIndicator          |-> Placed(112, 1),
              sipGeneratedMessageIdentifier     |-> Placed(113, 1),
              finraBboLuldIndicator             |-> Placed(114, 1),
              nationalBboLuldIndicator          |-> Placed(115, 1),
              nationalBboIndicatorChoice        |-> [tag |-> NationalBestBidLongAppendageCode3, body |-> LaidNationalBestBidLongAppendage3[1].value] ]
    IN
    << [ value |-> first,
         sent  |-> Placed(1, 1) \o LaidTimestamp114[1].sent \o Placed(10, 92) \o LaidTimestamp22[1].sent \o Placed(110, 6) \o <<81>> \o LaidNationalBestBidLongAppendage3[1].sent ],
       [ value |-> [first EXCEPT !.nationalBboIndicatorChoice = [tag |-> NationalBestOfferLongAppendageCode3, body |-> LaidNationalBestOfferLongAppendage3[1].value]],
         sent  |-> Placed(1, 1) \o LaidTimestamp114[1].sent \o Placed(10, 92) \o LaidTimestamp22[1].sent \o Placed(110, 6) \o <<68>> \o LaidNationalBestOfferLongAppendage3[1].sent ],
       [ value |-> [first EXCEPT !.nationalBboIndicatorChoice = [tag |-> NationalBestBidAndOfferLongAppendageCode3, body |-> LaidNationalBestBidAndOfferLongAppendage3[1].value]],
         sent  |-> Placed(1, 1) \o LaidTimestamp114[1].sent \o Placed(10, 92) \o LaidTimestamp22[1].sent \o Placed(110, 6) \o <<85>> \o LaidNationalBestBidAndOfferLongAppendage3[1].sent ],
       [ value |-> [first EXCEPT !.nationalBboIndicatorChoice = [tag |-> NationalBestBidShortAppendageCode3, body |-> LaidNationalBestBidShortAppendage3[1].value]],
         sent  |-> Placed(1, 1) \o LaidTimestamp114[1].sent \o Placed(10, 92) \o LaidTimestamp22[1].sent \o Placed(110, 6) \o <<80>> \o LaidNationalBestBidShortAppendage3[1].sent ],
       [ value |-> [first EXCEPT !.nationalBboIndicatorChoice = [tag |-> NationalBestOfferShortAppendageCode3, body |-> LaidNationalBestOfferShortAppendage3[1].value]],
         sent  |-> Placed(1, 1) \o LaidTimestamp114[1].sent \o Placed(10, 92) \o LaidTimestamp22[1].sent \o Placed(110, 6) \o <<67>> \o LaidNationalBestOfferShortAppendage3[1].sent ],
       [ value |-> [first EXCEPT !.nationalBboIndicatorChoice = [tag |-> NationalBestBidAndOfferShortAppendageCode3, body |-> LaidNationalBestBidAndOfferShortAppendage3[1].value]],
         sent  |-> Placed(1, 1) \o LaidTimestamp114[1].sent \o Placed(10, 92) \o LaidTimestamp22[1].sent \o Placed(110, 6) \o <<84>> \o LaidNationalBestBidAndOfferShortAppendage3[1].sent ],
       [ value |-> [first EXCEPT !.nationalBboIndicatorChoice = [tag |-> NationalBboIndicatorNoneCode3, body |-> [empty |-> 0]]],
         sent  |-> Placed(1, 1) \o LaidTimestamp114[1].sent \o Placed(10, 92) \o LaidTimestamp22[1].sent \o Placed(110, 6) \o <<0>> ] >>

(* Special Long Quote Message writes every byte where the model places it, and reads it from there *)
LayoutSpecialLongQuoteMessage ==
    \A at \in DOMAIN LaidSpecialLongQuoteMessage :
        LET laid == LaidSpecialLongQuoteMessage[at]
            read == DecodeSpecialLongQuoteMessage(laid.sent)
        IN  /\ EncodeSpecialLongQuoteMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Timestamp 1 laid out: what each field holds, and the bytes the model sends it as *)
LaidTimestamp115 ==
    << [ value |-> [ seconds     |-> Placed(1, 4),
                     nanoseconds |-> Placed(5, 4) ],
         sent  |-> Placed(1, 8) ] >>

(* Timestamp 1 writes every byte where the model places it, and reads it from there *)
LayoutTimestamp115 ==
    \A at \in DOMAIN LaidTimestamp115 :
        LET laid == LaidTimestamp115[at]
            read == DecodeTimestamp115(laid.sent)
        IN  /\ EncodeTimestamp115(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* National Best Bid Long Appendage laid out: what each field holds, and the bytes the model sends it as *)
LaidNationalBestBidLongAppendage4 ==
    << [ value |-> [ bestBidParticipantId      |-> Placed(1, 1),
                     bestBidQuoteCondition     |-> Placed(2, 1),
                     bestBidPriceLong          |-> Placed(3, 8),
                     bestBidSizeLong           |-> Placed(11, 4),
                     finraBestBidMarketMakerId |-> Placed(15, 4) ],
         sent  |-> Placed(1, 18) ] >>

(* National Best Bid Long Appendage writes every byte where the model places it, and reads it from there *)
LayoutNationalBestBidLongAppendage4 ==
    \A at \in DOMAIN LaidNationalBestBidLongAppendage4 :
        LET laid == LaidNationalBestBidLongAppendage4[at]
            read == DecodeNationalBestBidLongAppendage4(laid.sent)
        IN  /\ EncodeNationalBestBidLongAppendage4(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* National Best Offer Long Appendage laid out: what each field holds, and the bytes the model sends it as *)
LaidNationalBestOfferLongAppendage4 ==
    << [ value |-> [ bestOfferParticipantId      |-> Placed(1, 1),
                     bestOfferQuoteCondition     |-> Placed(2, 1),
                     bestOfferPriceLong          |-> Placed(3, 8),
                     bestOfferSizeLong           |-> Placed(11, 4),
                     finraBestOfferMarketMakerId |-> Placed(15, 4) ],
         sent  |-> Placed(1, 18) ] >>

(* National Best Offer Long Appendage writes every byte where the model places it, and reads it from there *)
LayoutNationalBestOfferLongAppendage4 ==
    \A at \in DOMAIN LaidNationalBestOfferLongAppendage4 :
        LET laid == LaidNationalBestOfferLongAppendage4[at]
            read == DecodeNationalBestOfferLongAppendage4(laid.sent)
        IN  /\ EncodeNationalBestOfferLongAppendage4(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* National Best Bid And Offer Long Appendage laid out: what each field holds, and the bytes the model sends it as *)
LaidNationalBestBidAndOfferLongAppendage4 ==
    << [ value |-> [ bestBidParticipantId        |-> Placed(1, 1),
                     bestBidQuoteCondition       |-> Placed(2, 1),
                     bestBidPriceLong            |-> Placed(3, 8),
                     bestBidSizeLong             |-> Placed(11, 4),
                     finraBestBidMarketMakerId   |-> Placed(15, 4),
                     bestOfferParticipantId      |-> Placed(19, 1),
                     bestOfferQuoteCondition     |-> Placed(20, 1),
                     bestOfferPriceLong          |-> Placed(21, 8),
                     bestOfferSizeLong           |-> Placed(29, 4),
                     finraBestOfferMarketMakerId |-> Placed(33, 4) ],
         sent  |-> Placed(1, 36) ] >>

(* National Best Bid And Offer Long Appendage writes every byte where the model places it, and reads it from there *)
LayoutNationalBestBidAndOfferLongAppendage4 ==
    \A at \in DOMAIN LaidNationalBestBidAndOfferLongAppendage4 :
        LET laid == LaidNationalBestBidAndOfferLongAppendage4[at]
            read == DecodeNationalBestBidAndOfferLongAppendage4(laid.sent)
        IN  /\ EncodeNationalBestBidAndOfferLongAppendage4(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* National Best Bid Short Appendage laid out: what each field holds, and the bytes the model sends it as *)
LaidNationalBestBidShortAppendage4 ==
    << [ value |-> [ bestBidParticipantId |-> Placed(1, 1),
                     bestBidPriceShort    |-> Placed(2, 2),
                     bestBidSizeShort     |-> Placed(4, 2) ],
         sent  |-> Placed(1, 5) ] >>

(* National Best Bid Short Appendage writes every byte where the model places it, and reads it from there *)
LayoutNationalBestBidShortAppendage4 ==
    \A at \in DOMAIN LaidNationalBestBidShortAppendage4 :
        LET laid == LaidNationalBestBidShortAppendage4[at]
            read == DecodeNationalBestBidShortAppendage4(laid.sent)
        IN  /\ EncodeNationalBestBidShortAppendage4(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* National Best Offer Short Appendage laid out: what each field holds, and the bytes the model sends it as *)
LaidNationalBestOfferShortAppendage4 ==
    << [ value |-> [ bestOfferParticipantId |-> Placed(1, 1),
                     bestOfferPriceShort    |-> Placed(2, 2),
                     bestOfferSizeShort     |-> Placed(4, 2) ],
         sent  |-> Placed(1, 5) ] >>

(* National Best Offer Short Appendage writes every byte where the model places it, and reads it from there *)
LayoutNationalBestOfferShortAppendage4 ==
    \A at \in DOMAIN LaidNationalBestOfferShortAppendage4 :
        LET laid == LaidNationalBestOfferShortAppendage4[at]
            read == DecodeNationalBestOfferShortAppendage4(laid.sent)
        IN  /\ EncodeNationalBestOfferShortAppendage4(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* National Best Bid And Offer Short Appendage laid out: what each field holds, and the bytes the model sends it as *)
LaidNationalBestBidAndOfferShortAppendage4 ==
    << [ value |-> [ bestBidParticipantId   |-> Placed(1, 1),
                     bestBidPriceShort      |-> Placed(2, 2),
                     bestBidSizeShort       |-> Placed(4, 2),
                     bestOfferParticipantId |-> Placed(6, 1),
                     bestOfferPriceShort    |-> Placed(7, 2),
                     bestOfferSizeShort     |-> Placed(9, 2) ],
         sent  |-> Placed(1, 10) ] >>

(* National Best Bid And Offer Short Appendage writes every byte where the model places it, and reads it from there *)
LayoutNationalBestBidAndOfferShortAppendage4 ==
    \A at \in DOMAIN LaidNationalBestBidAndOfferShortAppendage4 :
        LET laid == LaidNationalBestBidAndOfferShortAppendage4[at]
            read == DecodeNationalBestBidAndOfferShortAppendage4(laid.sent)
        IN  /\ EncodeNationalBestBidAndOfferShortAppendage4(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Odd Lot Bid Extended Quote Appendage laid out: what each field holds, and the bytes the model sends it as *)
LaidOddLotBidExtendedQuoteAppendage ==
    << [ value |-> [ oddLotQuoteParticipantId |-> Placed(1, 1),
                     oddLotQuotePriceLong     |-> Placed(2, 8),
                     oddLotQuoteSize          |-> Placed(10, 1),
                     oddLotFinraMarketMakerId |-> Placed(11, 4) ],
         sent  |-> Placed(1, 14) ] >>

(* Odd Lot Bid Extended Quote Appendage writes every byte where the model places it, and reads it from there *)
LayoutOddLotBidExtendedQuoteAppendage ==
    \A at \in DOMAIN LaidOddLotBidExtendedQuoteAppendage :
        LET laid == LaidOddLotBidExtendedQuoteAppendage[at]
            read == DecodeOddLotBidExtendedQuoteAppendage(laid.sent)
        IN  /\ EncodeOddLotBidExtendedQuoteAppendage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Odd Lot Offer Extended Quote Appendage laid out: what each field holds, and the bytes the model sends it as *)
LaidOddLotOfferExtendedQuoteAppendage ==
    << [ value |-> [ oddLotQuoteParticipantId |-> Placed(1, 1),
                     oddLotQuotePriceLong     |-> Placed(2, 8),
                     oddLotQuoteSize          |-> Placed(10, 1),
                     oddLotFinraMarketMakerId |-> Placed(11, 4) ],
         sent  |-> Placed(1, 14) ] >>

(* Odd Lot Offer Extended Quote Appendage writes every byte where the model places it, and reads it from there *)
LayoutOddLotOfferExtendedQuoteAppendage ==
    \A at \in DOMAIN LaidOddLotOfferExtendedQuoteAppendage :
        LET laid == LaidOddLotOfferExtendedQuoteAppendage[at]
            read == DecodeOddLotOfferExtendedQuoteAppendage(laid.sent)
        IN  /\ EncodeOddLotOfferExtendedQuoteAppendage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Best Odd Lot Bid Appendage laid out: what each field holds, and the bytes the model sends it as *)
LaidBestOddLotBidAppendage ==
    << [ value |-> [ oddLotBestBidParticipantId      |-> Placed(1, 1),
                     oddLotBestBidQuotePrice         |-> Placed(2, 8),
                     oddLotBestBidQuoteSize          |-> Placed(10, 1),
                     oddLotFinraBestBidMarketMakerId |-> Placed(11, 4) ],
         sent  |-> Placed(1, 14) ] >>

(* Best Odd Lot Bid Appendage writes every byte where the model places it, and reads it from there *)
LayoutBestOddLotBidAppendage ==
    \A at \in DOMAIN LaidBestOddLotBidAppendage :
        LET laid == LaidBestOddLotBidAppendage[at]
            read == DecodeBestOddLotBidAppendage(laid.sent)
        IN  /\ EncodeBestOddLotBidAppendage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Best Odd Lot Offer Appendage laid out: what each field holds, and the bytes the model sends it as *)
LaidBestOddLotOfferAppendage ==
    << [ value |-> [ oddLotBestOfferParticipantId      |-> Placed(1, 1),
                     oddLotBestOfferQuotePrice         |-> Placed(2, 8),
                     oddLotBestOfferQuoteSize          |-> Placed(10, 1),
                     oddLotFinraBestOfferMarketMakerId |-> Placed(11, 4) ],
         sent  |-> Placed(1, 14) ] >>

(* Best Odd Lot Offer Appendage writes every byte where the model places it, and reads it from there *)
LayoutBestOddLotOfferAppendage ==
    \A at \in DOMAIN LaidBestOddLotOfferAppendage :
        LET laid == LaidBestOddLotOfferAppendage[at]
            read == DecodeBestOddLotOfferAppendage(laid.sent)
        IN  /\ EncodeBestOddLotOfferAppendage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Round Lot Short Quote Message laid out: what each field holds, and the bytes the model sends it as *)
LaidRoundLotShortQuoteMessage ==
    LET first ==
            [ participantId                     |-> Placed(1, 1),
              timestamp1                        |-> LaidTimestamp115[1].value,
              messageId                         |-> Placed(10, 1),
              transactionId                     |-> Placed(11, 4),
              participantReferenceNumber        |-> Placed(15, 8),
              securitySymbol5                   |-> Placed(23, 5),
              roundLotBidPriceShort             |-> Placed(28, 2),
              roundLotBidSizeShort              |-> Placed(30, 2),
              roundLotOfferPriceShort           |-> Placed(32, 2),
              roundLotOfferSizeShort            |-> Placed(34, 2),
              primaryListingMarketParticipantId |-> Placed(36, 1),
              clearPriorOddLotQuotes            |-> Placed(39, 1),
              nationalBboIndicatorChoice        |-> [tag |-> NationalBestBidLongAppendageCode4, body |-> LaidNationalBestBidLongAppendage4[1].value],
              oddLotBidExtendedQuoteAppendage   |-> <<LaidOddLotBidExtendedQuoteAppendage[1].value, LaidOddLotBidExtendedQuoteAppendage[1].value>>,
              oddLotOfferExtendedQuoteAppendage |-> <<LaidOddLotOfferExtendedQuoteAppendage[1].value, LaidOddLotOfferExtendedQuoteAppendage[1].value>>,
              boloIndicatorChoice               |-> [tag |-> BestOddLotBidAppendageCode, body |-> LaidBestOddLotBidAppendage[1].value] ]
    IN
    << [ value |-> first,
         sent  |-> Placed(1, 1) \o LaidTimestamp115[1].sent \o Placed(10, 27) \o <<81, 77>> \o Placed(39, 1) \o <<2, 2>> \o LaidNationalBestBidLongAppendage4[1].sent \o LaidOddLotBidExtendedQuoteAppendage[1].sent \o LaidOddLotBidExtendedQuoteAppendage[1].sent \o LaidOddLotOfferExtendedQuoteAppendage[1].sent \o LaidOddLotOfferExtendedQuoteAppendage[1].sent \o LaidBestOddLotBidAppendage[1].sent ],
       [ value |-> [first EXCEPT !.nationalBboIndicatorChoice = [tag |-> NationalBestOfferLongAppendageCode4, body |-> LaidNationalBestOfferLongAppendage4[1].value]],
         sent  |-> Placed(1, 1) \o LaidTimestamp115[1].sent \o Placed(10, 27) \o <<68, 77>> \o Placed(39, 1) \o <<2, 2>> \o LaidNationalBestOfferLongAppendage4[1].sent \o LaidOddLotBidExtendedQuoteAppendage[1].sent \o LaidOddLotBidExtendedQuoteAppendage[1].sent \o LaidOddLotOfferExtendedQuoteAppendage[1].sent \o LaidOddLotOfferExtendedQuoteAppendage[1].sent \o LaidBestOddLotBidAppendage[1].sent ],
       [ value |-> [first EXCEPT !.nationalBboIndicatorChoice = [tag |-> NationalBestBidAndOfferLongAppendageCode4, body |-> LaidNationalBestBidAndOfferLongAppendage4[1].value]],
         sent  |-> Placed(1, 1) \o LaidTimestamp115[1].sent \o Placed(10, 27) \o <<85, 77>> \o Placed(39, 1) \o <<2, 2>> \o LaidNationalBestBidAndOfferLongAppendage4[1].sent \o LaidOddLotBidExtendedQuoteAppendage[1].sent \o LaidOddLotBidExtendedQuoteAppendage[1].sent \o LaidOddLotOfferExtendedQuoteAppendage[1].sent \o LaidOddLotOfferExtendedQuoteAppendage[1].sent \o LaidBestOddLotBidAppendage[1].sent ],
       [ value |-> [first EXCEPT !.nationalBboIndicatorChoice = [tag |-> NationalBestBidShortAppendageCode4, body |-> LaidNationalBestBidShortAppendage4[1].value]],
         sent  |-> Placed(1, 1) \o LaidTimestamp115[1].sent \o Placed(10, 27) \o <<80, 77>> \o Placed(39, 1) \o <<2, 2>> \o LaidNationalBestBidShortAppendage4[1].sent \o LaidOddLotBidExtendedQuoteAppendage[1].sent \o LaidOddLotBidExtendedQuoteAppendage[1].sent \o LaidOddLotOfferExtendedQuoteAppendage[1].sent \o LaidOddLotOfferExtendedQuoteAppendage[1].sent \o LaidBestOddLotBidAppendage[1].sent ],
       [ value |-> [first EXCEPT !.nationalBboIndicatorChoice = [tag |-> NationalBestOfferShortAppendageCode4, body |-> LaidNationalBestOfferShortAppendage4[1].value]],
         sent  |-> Placed(1, 1) \o LaidTimestamp115[1].sent \o Placed(10, 27) \o <<67, 77>> \o Placed(39, 1) \o <<2, 2>> \o LaidNationalBestOfferShortAppendage4[1].sent \o LaidOddLotBidExtendedQuoteAppendage[1].sent \o LaidOddLotBidExtendedQuoteAppendage[1].sent \o LaidOddLotOfferExtendedQuoteAppendage[1].sent \o LaidOddLotOfferExtendedQuoteAppendage[1].sent \o LaidBestOddLotBidAppendage[1].sent ],
       [ value |-> [first EXCEPT !.nationalBboIndicatorChoice = [tag |-> NationalBestBidAndOfferShortAppendageCode4, body |-> LaidNationalBestBidAndOfferShortAppendage4[1].value]],
         sent  |-> Placed(1, 1) \o LaidTimestamp115[1].sent \o Placed(10, 27) \o <<84, 77>> \o Placed(39, 1) \o <<2, 2>> \o LaidNationalBestBidAndOfferShortAppendage4[1].sent \o LaidOddLotBidExtendedQuoteAppendage[1].sent \o LaidOddLotBidExtendedQuoteAppendage[1].sent \o LaidOddLotOfferExtendedQuoteAppendage[1].sent \o LaidOddLotOfferExtendedQuoteAppendage[1].sent \o LaidBestOddLotBidAppendage[1].sent ],
       [ value |-> [first EXCEPT !.nationalBboIndicatorChoice = [tag |-> NationalBboIndicatorNoneCode4, body |-> [empty |-> 0]]],
         sent  |-> Placed(1, 1) \o LaidTimestamp115[1].sent \o Placed(10, 27) \o <<0, 77>> \o Placed(39, 1) \o <<2, 2>> \o LaidOddLotBidExtendedQuoteAppendage[1].sent \o LaidOddLotBidExtendedQuoteAppendage[1].sent \o LaidOddLotOfferExtendedQuoteAppendage[1].sent \o LaidOddLotOfferExtendedQuoteAppendage[1].sent \o LaidBestOddLotBidAppendage[1].sent ],
       [ value |-> [first EXCEPT !.boloIndicatorChoice = [tag |-> BestOddLotOfferAppendageCode, body |-> LaidBestOddLotOfferAppendage[1].value]],
         sent  |-> Placed(1, 1) \o LaidTimestamp115[1].sent \o Placed(10, 27) \o <<81, 67>> \o Placed(39, 1) \o <<2, 2>> \o LaidNationalBestBidLongAppendage4[1].sent \o LaidOddLotBidExtendedQuoteAppendage[1].sent \o LaidOddLotBidExtendedQuoteAppendage[1].sent \o LaidOddLotOfferExtendedQuoteAppendage[1].sent \o LaidOddLotOfferExtendedQuoteAppendage[1].sent \o LaidBestOddLotOfferAppendage[1].sent ],
       [ value |-> [first EXCEPT !.boloIndicatorChoice = [tag |-> BoloIndicatorNoneCode, body |-> [empty |-> 0]]],
         sent  |-> Placed(1, 1) \o LaidTimestamp115[1].sent \o Placed(10, 27) \o <<81, 0>> \o Placed(39, 1) \o <<2, 2>> \o LaidNationalBestBidLongAppendage4[1].sent \o LaidOddLotBidExtendedQuoteAppendage[1].sent \o LaidOddLotBidExtendedQuoteAppendage[1].sent \o LaidOddLotOfferExtendedQuoteAppendage[1].sent \o LaidOddLotOfferExtendedQuoteAppendage[1].sent ] >>

(* Round Lot Short Quote Message writes every byte where the model places it, and reads it from there *)
LayoutRoundLotShortQuoteMessage ==
    \A at \in DOMAIN LaidRoundLotShortQuoteMessage :
        LET laid == LaidRoundLotShortQuoteMessage[at]
            read == DecodeRoundLotShortQuoteMessage(laid.sent)
        IN  /\ EncodeRoundLotShortQuoteMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Timestamp 1 laid out: what each field holds, and the bytes the model sends it as *)
LaidTimestamp116 ==
    << [ value |-> [ seconds     |-> Placed(1, 4),
                     nanoseconds |-> Placed(5, 4) ],
         sent  |-> Placed(1, 8) ] >>

(* Timestamp 1 writes every byte where the model places it, and reads it from there *)
LayoutTimestamp116 ==
    \A at \in DOMAIN LaidTimestamp116 :
        LET laid == LaidTimestamp116[at]
            read == DecodeTimestamp116(laid.sent)
        IN  /\ EncodeTimestamp116(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Timestamp 2 laid out: what each field holds, and the bytes the model sends it as *)
LaidTimestamp23 ==
    << [ value |-> [ seconds     |-> Placed(1, 4),
                     nanoseconds |-> Placed(5, 4) ],
         sent  |-> Placed(1, 8) ] >>

(* Timestamp 2 writes every byte where the model places it, and reads it from there *)
LayoutTimestamp23 ==
    \A at \in DOMAIN LaidTimestamp23 :
        LET laid == LaidTimestamp23[at]
            read == DecodeTimestamp23(laid.sent)
        IN  /\ EncodeTimestamp23(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* National Best Bid Long Appendage laid out: what each field holds, and the bytes the model sends it as *)
LaidNationalBestBidLongAppendage5 ==
    << [ value |-> [ bestBidParticipantId      |-> Placed(1, 1),
                     bestBidQuoteCondition     |-> Placed(2, 1),
                     bestBidPriceLong          |-> Placed(3, 8),
                     bestBidSizeLong           |-> Placed(11, 4),
                     finraBestBidMarketMakerId |-> Placed(15, 4) ],
         sent  |-> Placed(1, 18) ] >>

(* National Best Bid Long Appendage writes every byte where the model places it, and reads it from there *)
LayoutNationalBestBidLongAppendage5 ==
    \A at \in DOMAIN LaidNationalBestBidLongAppendage5 :
        LET laid == LaidNationalBestBidLongAppendage5[at]
            read == DecodeNationalBestBidLongAppendage5(laid.sent)
        IN  /\ EncodeNationalBestBidLongAppendage5(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* National Best Offer Long Appendage laid out: what each field holds, and the bytes the model sends it as *)
LaidNationalBestOfferLongAppendage5 ==
    << [ value |-> [ bestOfferParticipantId      |-> Placed(1, 1),
                     bestOfferQuoteCondition     |-> Placed(2, 1),
                     bestOfferPriceLong          |-> Placed(3, 8),
                     bestOfferSizeLong           |-> Placed(11, 4),
                     finraBestOfferMarketMakerId |-> Placed(15, 4) ],
         sent  |-> Placed(1, 18) ] >>

(* National Best Offer Long Appendage writes every byte where the model places it, and reads it from there *)
LayoutNationalBestOfferLongAppendage5 ==
    \A at \in DOMAIN LaidNationalBestOfferLongAppendage5 :
        LET laid == LaidNationalBestOfferLongAppendage5[at]
            read == DecodeNationalBestOfferLongAppendage5(laid.sent)
        IN  /\ EncodeNationalBestOfferLongAppendage5(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* National Best Bid And Offer Long Appendage laid out: what each field holds, and the bytes the model sends it as *)
LaidNationalBestBidAndOfferLongAppendage5 ==
    << [ value |-> [ bestBidParticipantId        |-> Placed(1, 1),
                     bestBidQuoteCondition       |-> Placed(2, 1),
                     bestBidPriceLong            |-> Placed(3, 8),
                     bestBidSizeLong             |-> Placed(11, 4),
                     finraBestBidMarketMakerId   |-> Placed(15, 4),
                     bestOfferParticipantId      |-> Placed(19, 1),
                     bestOfferQuoteCondition     |-> Placed(20, 1),
                     bestOfferPriceLong          |-> Placed(21, 8),
                     bestOfferSizeLong           |-> Placed(29, 4),
                     finraBestOfferMarketMakerId |-> Placed(33, 4) ],
         sent  |-> Placed(1, 36) ] >>

(* National Best Bid And Offer Long Appendage writes every byte where the model places it, and reads it from there *)
LayoutNationalBestBidAndOfferLongAppendage5 ==
    \A at \in DOMAIN LaidNationalBestBidAndOfferLongAppendage5 :
        LET laid == LaidNationalBestBidAndOfferLongAppendage5[at]
            read == DecodeNationalBestBidAndOfferLongAppendage5(laid.sent)
        IN  /\ EncodeNationalBestBidAndOfferLongAppendage5(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* National Best Bid Short Appendage laid out: what each field holds, and the bytes the model sends it as *)
LaidNationalBestBidShortAppendage5 ==
    << [ value |-> [ bestBidParticipantId |-> Placed(1, 1),
                     bestBidPriceShort    |-> Placed(2, 2),
                     bestBidSizeShort     |-> Placed(4, 2) ],
         sent  |-> Placed(1, 5) ] >>

(* National Best Bid Short Appendage writes every byte where the model places it, and reads it from there *)
LayoutNationalBestBidShortAppendage5 ==
    \A at \in DOMAIN LaidNationalBestBidShortAppendage5 :
        LET laid == LaidNationalBestBidShortAppendage5[at]
            read == DecodeNationalBestBidShortAppendage5(laid.sent)
        IN  /\ EncodeNationalBestBidShortAppendage5(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* National Best Offer Short Appendage laid out: what each field holds, and the bytes the model sends it as *)
LaidNationalBestOfferShortAppendage5 ==
    << [ value |-> [ bestOfferParticipantId |-> Placed(1, 1),
                     bestOfferPriceShort    |-> Placed(2, 2),
                     bestOfferSizeShort     |-> Placed(4, 2) ],
         sent  |-> Placed(1, 5) ] >>

(* National Best Offer Short Appendage writes every byte where the model places it, and reads it from there *)
LayoutNationalBestOfferShortAppendage5 ==
    \A at \in DOMAIN LaidNationalBestOfferShortAppendage5 :
        LET laid == LaidNationalBestOfferShortAppendage5[at]
            read == DecodeNationalBestOfferShortAppendage5(laid.sent)
        IN  /\ EncodeNationalBestOfferShortAppendage5(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* National Best Bid And Offer Short Appendage laid out: what each field holds, and the bytes the model sends it as *)
LaidNationalBestBidAndOfferShortAppendage5 ==
    << [ value |-> [ bestBidParticipantId   |-> Placed(1, 1),
                     bestBidPriceShort      |-> Placed(2, 2),
                     bestBidSizeShort       |-> Placed(4, 2),
                     bestOfferParticipantId |-> Placed(6, 1),
                     bestOfferPriceShort    |-> Placed(7, 2),
                     bestOfferSizeShort     |-> Placed(9, 2) ],
         sent  |-> Placed(1, 10) ] >>

(* National Best Bid And Offer Short Appendage writes every byte where the model places it, and reads it from there *)
LayoutNationalBestBidAndOfferShortAppendage5 ==
    \A at \in DOMAIN LaidNationalBestBidAndOfferShortAppendage5 :
        LET laid == LaidNationalBestBidAndOfferShortAppendage5[at]
            read == DecodeNationalBestBidAndOfferShortAppendage5(laid.sent)
        IN  /\ EncodeNationalBestBidAndOfferShortAppendage5(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Odd Lot Bid Extended Quote Appendage laid out: what each field holds, and the bytes the model sends it as *)
LaidOddLotBidExtendedQuoteAppendage2 ==
    << [ value |-> [ oddLotQuoteParticipantId |-> Placed(1, 1),
                     oddLotQuotePriceLong     |-> Placed(2, 8),
                     oddLotQuoteSize          |-> Placed(10, 1),
                     oddLotFinraMarketMakerId |-> Placed(11, 4) ],
         sent  |-> Placed(1, 14) ] >>

(* Odd Lot Bid Extended Quote Appendage writes every byte where the model places it, and reads it from there *)
LayoutOddLotBidExtendedQuoteAppendage2 ==
    \A at \in DOMAIN LaidOddLotBidExtendedQuoteAppendage2 :
        LET laid == LaidOddLotBidExtendedQuoteAppendage2[at]
            read == DecodeOddLotBidExtendedQuoteAppendage2(laid.sent)
        IN  /\ EncodeOddLotBidExtendedQuoteAppendage2(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Odd Lot Offer Extended Quote Appendage laid out: what each field holds, and the bytes the model sends it as *)
LaidOddLotOfferExtendedQuoteAppendage2 ==
    << [ value |-> [ oddLotQuoteParticipantId |-> Placed(1, 1),
                     oddLotQuotePriceLong     |-> Placed(2, 8),
                     oddLotQuoteSize          |-> Placed(10, 1),
                     oddLotFinraMarketMakerId |-> Placed(11, 4) ],
         sent  |-> Placed(1, 14) ] >>

(* Odd Lot Offer Extended Quote Appendage writes every byte where the model places it, and reads it from there *)
LayoutOddLotOfferExtendedQuoteAppendage2 ==
    \A at \in DOMAIN LaidOddLotOfferExtendedQuoteAppendage2 :
        LET laid == LaidOddLotOfferExtendedQuoteAppendage2[at]
            read == DecodeOddLotOfferExtendedQuoteAppendage2(laid.sent)
        IN  /\ EncodeOddLotOfferExtendedQuoteAppendage2(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Best Odd Lot Bid Appendage laid out: what each field holds, and the bytes the model sends it as *)
LaidBestOddLotBidAppendage2 ==
    << [ value |-> [ oddLotBestBidParticipantId      |-> Placed(1, 1),
                     oddLotBestBidQuotePrice         |-> Placed(2, 8),
                     oddLotBestBidQuoteSize          |-> Placed(10, 1),
                     oddLotFinraBestBidMarketMakerId |-> Placed(11, 4) ],
         sent  |-> Placed(1, 14) ] >>

(* Best Odd Lot Bid Appendage writes every byte where the model places it, and reads it from there *)
LayoutBestOddLotBidAppendage2 ==
    \A at \in DOMAIN LaidBestOddLotBidAppendage2 :
        LET laid == LaidBestOddLotBidAppendage2[at]
            read == DecodeBestOddLotBidAppendage2(laid.sent)
        IN  /\ EncodeBestOddLotBidAppendage2(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Best Odd Lot Offer Appendage laid out: what each field holds, and the bytes the model sends it as *)
LaidBestOddLotOfferAppendage2 ==
    << [ value |-> [ oddLotBestOfferParticipantId      |-> Placed(1, 1),
                     oddLotBestOfferQuotePrice         |-> Placed(2, 8),
                     oddLotBestOfferQuoteSize          |-> Placed(10, 1),
                     oddLotFinraBestOfferMarketMakerId |-> Placed(11, 4) ],
         sent  |-> Placed(1, 14) ] >>

(* Best Odd Lot Offer Appendage writes every byte where the model places it, and reads it from there *)
LayoutBestOddLotOfferAppendage2 ==
    \A at \in DOMAIN LaidBestOddLotOfferAppendage2 :
        LET laid == LaidBestOddLotOfferAppendage2[at]
            read == DecodeBestOddLotOfferAppendage2(laid.sent)
        IN  /\ EncodeBestOddLotOfferAppendage2(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Round Lot Long Quote Message laid out: what each field holds, and the bytes the model sends it as *)
LaidRoundLotLongQuoteMessage ==
    LET first ==
            [ participantId                         |-> Placed(1, 1),
              timestamp1                            |-> LaidTimestamp116[1].value,
              messageId                             |-> Placed(10, 1),
              transactionId                         |-> Placed(11, 4),
              participantReferenceNumber            |-> Placed(15, 8),
              securitySymbol                        |-> Placed(23, 11),
              quoteCondition                        |-> Placed(34, 1),
              securityStatusIndicator               |-> Placed(35, 1),
              roundLotBidPriceLowerLimitPriceBand   |-> Placed(36, 8),
              roundLotBidSizeLong                   |-> Placed(44, 4),
              roundLotOfferPriceUpperLimitPriceBand |-> Placed(48, 8),
              roundLotOfferSizeLong                 |-> Placed(56, 4),
              retailInterestIndicator               |-> Placed(60, 1),
              settlementCondition                   |-> Placed(61, 1),
              marketCondition                       |-> Placed(62, 1),
              finraMarketMakerId                    |-> Placed(63, 4),
              finraBboIndicator                     |-> Placed(67, 1),
              timestamp2                            |-> LaidTimestamp23[1].value,
              shortSaleRestrictionIndicator         |-> Placed(76, 1),
              primaryListingMarketParticipantId     |-> Placed(77, 1),
              sipGeneratedMessageIdentifier         |-> Placed(78, 1),
              limitUpLimitDownLuldIndicator         |-> Placed(79, 1),
              nationalBboLuldIndicator              |-> Placed(80, 1),
              clearPriorOddLotQuotes                |-> Placed(83, 1),
              nationalBboIndicatorChoice            |-> [tag |-> NationalBestBidLongAppendageCode5, body |-> LaidNationalBestBidLongAppendage5[1].value],
              oddLotBidExtendedQuoteAppendage       |-> <<LaidOddLotBidExtendedQuoteAppendage2[1].value, LaidOddLotBidExtendedQuoteAppendage2[1].value>>,
              oddLotOfferExtendedQuoteAppendage     |-> <<LaidOddLotOfferExtendedQuoteAppendage2[1].value, LaidOddLotOfferExtendedQuoteAppendage2[1].value>>,
              boloIndicatorChoice                   |-> [tag |-> BestOddLotBidAppendageCode2, body |-> LaidBestOddLotBidAppendage2[1].value] ]
    IN
    << [ value |-> first,
         sent  |-> Placed(1, 1) \o LaidTimestamp116[1].sent \o Placed(10, 58) \o LaidTimestamp23[1].sent \o Placed(76, 5) \o <<81, 77>> \o Placed(83, 1) \o <<2, 2>> \o LaidNationalBestBidLongAppendage5[1].sent \o LaidOddLotBidExtendedQuoteAppendage2[1].sent \o LaidOddLotBidExtendedQuoteAppendage2[1].sent \o LaidOddLotOfferExtendedQuoteAppendage2[1].sent \o LaidOddLotOfferExtendedQuoteAppendage2[1].sent \o LaidBestOddLotBidAppendage2[1].sent ],
       [ value |-> [first EXCEPT !.nationalBboIndicatorChoice = [tag |-> NationalBestOfferLongAppendageCode5, body |-> LaidNationalBestOfferLongAppendage5[1].value]],
         sent  |-> Placed(1, 1) \o LaidTimestamp116[1].sent \o Placed(10, 58) \o LaidTimestamp23[1].sent \o Placed(76, 5) \o <<68, 77>> \o Placed(83, 1) \o <<2, 2>> \o LaidNationalBestOfferLongAppendage5[1].sent \o LaidOddLotBidExtendedQuoteAppendage2[1].sent \o LaidOddLotBidExtendedQuoteAppendage2[1].sent \o LaidOddLotOfferExtendedQuoteAppendage2[1].sent \o LaidOddLotOfferExtendedQuoteAppendage2[1].sent \o LaidBestOddLotBidAppendage2[1].sent ],
       [ value |-> [first EXCEPT !.nationalBboIndicatorChoice = [tag |-> NationalBestBidAndOfferLongAppendageCode5, body |-> LaidNationalBestBidAndOfferLongAppendage5[1].value]],
         sent  |-> Placed(1, 1) \o LaidTimestamp116[1].sent \o Placed(10, 58) \o LaidTimestamp23[1].sent \o Placed(76, 5) \o <<85, 77>> \o Placed(83, 1) \o <<2, 2>> \o LaidNationalBestBidAndOfferLongAppendage5[1].sent \o LaidOddLotBidExtendedQuoteAppendage2[1].sent \o LaidOddLotBidExtendedQuoteAppendage2[1].sent \o LaidOddLotOfferExtendedQuoteAppendage2[1].sent \o LaidOddLotOfferExtendedQuoteAppendage2[1].sent \o LaidBestOddLotBidAppendage2[1].sent ],
       [ value |-> [first EXCEPT !.nationalBboIndicatorChoice = [tag |-> NationalBestBidShortAppendageCode5, body |-> LaidNationalBestBidShortAppendage5[1].value]],
         sent  |-> Placed(1, 1) \o LaidTimestamp116[1].sent \o Placed(10, 58) \o LaidTimestamp23[1].sent \o Placed(76, 5) \o <<80, 77>> \o Placed(83, 1) \o <<2, 2>> \o LaidNationalBestBidShortAppendage5[1].sent \o LaidOddLotBidExtendedQuoteAppendage2[1].sent \o LaidOddLotBidExtendedQuoteAppendage2[1].sent \o LaidOddLotOfferExtendedQuoteAppendage2[1].sent \o LaidOddLotOfferExtendedQuoteAppendage2[1].sent \o LaidBestOddLotBidAppendage2[1].sent ],
       [ value |-> [first EXCEPT !.nationalBboIndicatorChoice = [tag |-> NationalBestOfferShortAppendageCode5, body |-> LaidNationalBestOfferShortAppendage5[1].value]],
         sent  |-> Placed(1, 1) \o LaidTimestamp116[1].sent \o Placed(10, 58) \o LaidTimestamp23[1].sent \o Placed(76, 5) \o <<67, 77>> \o Placed(83, 1) \o <<2, 2>> \o LaidNationalBestOfferShortAppendage5[1].sent \o LaidOddLotBidExtendedQuoteAppendage2[1].sent \o LaidOddLotBidExtendedQuoteAppendage2[1].sent \o LaidOddLotOfferExtendedQuoteAppendage2[1].sent \o LaidOddLotOfferExtendedQuoteAppendage2[1].sent \o LaidBestOddLotBidAppendage2[1].sent ],
       [ value |-> [first EXCEPT !.nationalBboIndicatorChoice = [tag |-> NationalBestBidAndOfferShortAppendageCode5, body |-> LaidNationalBestBidAndOfferShortAppendage5[1].value]],
         sent  |-> Placed(1, 1) \o LaidTimestamp116[1].sent \o Placed(10, 58) \o LaidTimestamp23[1].sent \o Placed(76, 5) \o <<84, 77>> \o Placed(83, 1) \o <<2, 2>> \o LaidNationalBestBidAndOfferShortAppendage5[1].sent \o LaidOddLotBidExtendedQuoteAppendage2[1].sent \o LaidOddLotBidExtendedQuoteAppendage2[1].sent \o LaidOddLotOfferExtendedQuoteAppendage2[1].sent \o LaidOddLotOfferExtendedQuoteAppendage2[1].sent \o LaidBestOddLotBidAppendage2[1].sent ],
       [ value |-> [first EXCEPT !.nationalBboIndicatorChoice = [tag |-> NationalBboIndicatorNoneCode5, body |-> [empty |-> 0]]],
         sent  |-> Placed(1, 1) \o LaidTimestamp116[1].sent \o Placed(10, 58) \o LaidTimestamp23[1].sent \o Placed(76, 5) \o <<0, 77>> \o Placed(83, 1) \o <<2, 2>> \o LaidOddLotBidExtendedQuoteAppendage2[1].sent \o LaidOddLotBidExtendedQuoteAppendage2[1].sent \o LaidOddLotOfferExtendedQuoteAppendage2[1].sent \o LaidOddLotOfferExtendedQuoteAppendage2[1].sent \o LaidBestOddLotBidAppendage2[1].sent ],
       [ value |-> [first EXCEPT !.boloIndicatorChoice = [tag |-> BestOddLotOfferAppendageCode2, body |-> LaidBestOddLotOfferAppendage2[1].value]],
         sent  |-> Placed(1, 1) \o LaidTimestamp116[1].sent \o Placed(10, 58) \o LaidTimestamp23[1].sent \o Placed(76, 5) \o <<81, 67>> \o Placed(83, 1) \o <<2, 2>> \o LaidNationalBestBidLongAppendage5[1].sent \o LaidOddLotBidExtendedQuoteAppendage2[1].sent \o LaidOddLotBidExtendedQuoteAppendage2[1].sent \o LaidOddLotOfferExtendedQuoteAppendage2[1].sent \o LaidOddLotOfferExtendedQuoteAppendage2[1].sent \o LaidBestOddLotOfferAppendage2[1].sent ],
       [ value |-> [first EXCEPT !.boloIndicatorChoice = [tag |-> BoloIndicatorNoneCode2, body |-> [empty |-> 0]]],
         sent  |-> Placed(1, 1) \o LaidTimestamp116[1].sent \o Placed(10, 58) \o LaidTimestamp23[1].sent \o Placed(76, 5) \o <<81, 0>> \o Placed(83, 1) \o <<2, 2>> \o LaidNationalBestBidLongAppendage5[1].sent \o LaidOddLotBidExtendedQuoteAppendage2[1].sent \o LaidOddLotBidExtendedQuoteAppendage2[1].sent \o LaidOddLotOfferExtendedQuoteAppendage2[1].sent \o LaidOddLotOfferExtendedQuoteAppendage2[1].sent ] >>

(* Round Lot Long Quote Message writes every byte where the model places it, and reads it from there *)
LayoutRoundLotLongQuoteMessage ==
    \A at \in DOMAIN LaidRoundLotLongQuoteMessage :
        LET laid == LaidRoundLotLongQuoteMessage[at]
            read == DecodeRoundLotLongQuoteMessage(laid.sent)
        IN  /\ EncodeRoundLotLongQuoteMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Timestamp 1 laid out: what each field holds, and the bytes the model sends it as *)
LaidTimestamp117 ==
    << [ value |-> [ seconds     |-> Placed(1, 4),
                     nanoseconds |-> Placed(5, 4) ],
         sent  |-> Placed(1, 8) ] >>

(* Timestamp 1 writes every byte where the model places it, and reads it from there *)
LayoutTimestamp117 ==
    \A at \in DOMAIN LaidTimestamp117 :
        LET laid == LaidTimestamp117[at]
            read == DecodeTimestamp117(laid.sent)
        IN  /\ EncodeTimestamp117(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Timestamp 2 laid out: what each field holds, and the bytes the model sends it as *)
LaidTimestamp24 ==
    << [ value |-> [ seconds     |-> Placed(1, 4),
                     nanoseconds |-> Placed(5, 4) ],
         sent  |-> Placed(1, 8) ] >>

(* Timestamp 2 writes every byte where the model places it, and reads it from there *)
LayoutTimestamp24 ==
    \A at \in DOMAIN LaidTimestamp24 :
        LET laid == LaidTimestamp24[at]
            read == DecodeTimestamp24(laid.sent)
        IN  /\ EncodeTimestamp24(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* National Best Bid Long Appendage laid out: what each field holds, and the bytes the model sends it as *)
LaidNationalBestBidLongAppendage6 ==
    << [ value |-> [ bestBidParticipantId      |-> Placed(1, 1),
                     bestBidQuoteCondition     |-> Placed(2, 1),
                     bestBidPriceLong          |-> Placed(3, 8),
                     bestBidSizeLong           |-> Placed(11, 4),
                     finraBestBidMarketMakerId |-> Placed(15, 4) ],
         sent  |-> Placed(1, 18) ] >>

(* National Best Bid Long Appendage writes every byte where the model places it, and reads it from there *)
LayoutNationalBestBidLongAppendage6 ==
    \A at \in DOMAIN LaidNationalBestBidLongAppendage6 :
        LET laid == LaidNationalBestBidLongAppendage6[at]
            read == DecodeNationalBestBidLongAppendage6(laid.sent)
        IN  /\ EncodeNationalBestBidLongAppendage6(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* National Best Offer Long Appendage laid out: what each field holds, and the bytes the model sends it as *)
LaidNationalBestOfferLongAppendage6 ==
    << [ value |-> [ bestOfferParticipantId      |-> Placed(1, 1),
                     bestOfferQuoteCondition     |-> Placed(2, 1),
                     bestOfferPriceLong          |-> Placed(3, 8),
                     bestOfferSizeLong           |-> Placed(11, 4),
                     finraBestOfferMarketMakerId |-> Placed(15, 4) ],
         sent  |-> Placed(1, 18) ] >>

(* National Best Offer Long Appendage writes every byte where the model places it, and reads it from there *)
LayoutNationalBestOfferLongAppendage6 ==
    \A at \in DOMAIN LaidNationalBestOfferLongAppendage6 :
        LET laid == LaidNationalBestOfferLongAppendage6[at]
            read == DecodeNationalBestOfferLongAppendage6(laid.sent)
        IN  /\ EncodeNationalBestOfferLongAppendage6(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* National Best Bid And Offer Long Appendage laid out: what each field holds, and the bytes the model sends it as *)
LaidNationalBestBidAndOfferLongAppendage6 ==
    << [ value |-> [ bestBidParticipantId        |-> Placed(1, 1),
                     bestBidQuoteCondition       |-> Placed(2, 1),
                     bestBidPriceLong            |-> Placed(3, 8),
                     bestBidSizeLong             |-> Placed(11, 4),
                     finraBestBidMarketMakerId   |-> Placed(15, 4),
                     bestOfferParticipantId      |-> Placed(19, 1),
                     bestOfferQuoteCondition     |-> Placed(20, 1),
                     bestOfferPriceLong          |-> Placed(21, 8),
                     bestOfferSizeLong           |-> Placed(29, 4),
                     finraBestOfferMarketMakerId |-> Placed(33, 4) ],
         sent  |-> Placed(1, 36) ] >>

(* National Best Bid And Offer Long Appendage writes every byte where the model places it, and reads it from there *)
LayoutNationalBestBidAndOfferLongAppendage6 ==
    \A at \in DOMAIN LaidNationalBestBidAndOfferLongAppendage6 :
        LET laid == LaidNationalBestBidAndOfferLongAppendage6[at]
            read == DecodeNationalBestBidAndOfferLongAppendage6(laid.sent)
        IN  /\ EncodeNationalBestBidAndOfferLongAppendage6(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* National Best Bid Short Appendage laid out: what each field holds, and the bytes the model sends it as *)
LaidNationalBestBidShortAppendage6 ==
    << [ value |-> [ bestBidParticipantId |-> Placed(1, 1),
                     bestBidPriceShort    |-> Placed(2, 2),
                     bestBidSizeShort     |-> Placed(4, 2) ],
         sent  |-> Placed(1, 5) ] >>

(* National Best Bid Short Appendage writes every byte where the model places it, and reads it from there *)
LayoutNationalBestBidShortAppendage6 ==
    \A at \in DOMAIN LaidNationalBestBidShortAppendage6 :
        LET laid == LaidNationalBestBidShortAppendage6[at]
            read == DecodeNationalBestBidShortAppendage6(laid.sent)
        IN  /\ EncodeNationalBestBidShortAppendage6(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* National Best Offer Short Appendage laid out: what each field holds, and the bytes the model sends it as *)
LaidNationalBestOfferShortAppendage6 ==
    << [ value |-> [ bestOfferParticipantId |-> Placed(1, 1),
                     bestOfferPriceShort    |-> Placed(2, 2),
                     bestOfferSizeShort     |-> Placed(4, 2) ],
         sent  |-> Placed(1, 5) ] >>

(* National Best Offer Short Appendage writes every byte where the model places it, and reads it from there *)
LayoutNationalBestOfferShortAppendage6 ==
    \A at \in DOMAIN LaidNationalBestOfferShortAppendage6 :
        LET laid == LaidNationalBestOfferShortAppendage6[at]
            read == DecodeNationalBestOfferShortAppendage6(laid.sent)
        IN  /\ EncodeNationalBestOfferShortAppendage6(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* National Best Bid And Offer Short Appendage laid out: what each field holds, and the bytes the model sends it as *)
LaidNationalBestBidAndOfferShortAppendage6 ==
    << [ value |-> [ bestBidParticipantId   |-> Placed(1, 1),
                     bestBidPriceShort      |-> Placed(2, 2),
                     bestBidSizeShort       |-> Placed(4, 2),
                     bestOfferParticipantId |-> Placed(6, 1),
                     bestOfferPriceShort    |-> Placed(7, 2),
                     bestOfferSizeShort     |-> Placed(9, 2) ],
         sent  |-> Placed(1, 10) ] >>

(* National Best Bid And Offer Short Appendage writes every byte where the model places it, and reads it from there *)
LayoutNationalBestBidAndOfferShortAppendage6 ==
    \A at \in DOMAIN LaidNationalBestBidAndOfferShortAppendage6 :
        LET laid == LaidNationalBestBidAndOfferShortAppendage6[at]
            read == DecodeNationalBestBidAndOfferShortAppendage6(laid.sent)
        IN  /\ EncodeNationalBestBidAndOfferShortAppendage6(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Odd Lot Bid Extended Quote Appendage laid out: what each field holds, and the bytes the model sends it as *)
LaidOddLotBidExtendedQuoteAppendage3 ==
    << [ value |-> [ oddLotQuoteParticipantId |-> Placed(1, 1),
                     oddLotQuotePriceLong     |-> Placed(2, 8),
                     oddLotQuoteSize          |-> Placed(10, 1),
                     oddLotFinraMarketMakerId |-> Placed(11, 4) ],
         sent  |-> Placed(1, 14) ] >>

(* Odd Lot Bid Extended Quote Appendage writes every byte where the model places it, and reads it from there *)
LayoutOddLotBidExtendedQuoteAppendage3 ==
    \A at \in DOMAIN LaidOddLotBidExtendedQuoteAppendage3 :
        LET laid == LaidOddLotBidExtendedQuoteAppendage3[at]
            read == DecodeOddLotBidExtendedQuoteAppendage3(laid.sent)
        IN  /\ EncodeOddLotBidExtendedQuoteAppendage3(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Odd Lot Offer Extended Quote Appendage laid out: what each field holds, and the bytes the model sends it as *)
LaidOddLotOfferExtendedQuoteAppendage3 ==
    << [ value |-> [ oddLotQuoteParticipantId |-> Placed(1, 1),
                     oddLotQuotePriceLong     |-> Placed(2, 8),
                     oddLotQuoteSize          |-> Placed(10, 1),
                     oddLotFinraMarketMakerId |-> Placed(11, 4) ],
         sent  |-> Placed(1, 14) ] >>

(* Odd Lot Offer Extended Quote Appendage writes every byte where the model places it, and reads it from there *)
LayoutOddLotOfferExtendedQuoteAppendage3 ==
    \A at \in DOMAIN LaidOddLotOfferExtendedQuoteAppendage3 :
        LET laid == LaidOddLotOfferExtendedQuoteAppendage3[at]
            read == DecodeOddLotOfferExtendedQuoteAppendage3(laid.sent)
        IN  /\ EncodeOddLotOfferExtendedQuoteAppendage3(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Best Odd Lot Bid Appendage laid out: what each field holds, and the bytes the model sends it as *)
LaidBestOddLotBidAppendage3 ==
    << [ value |-> [ oddLotBestBidParticipantId      |-> Placed(1, 1),
                     oddLotBestBidQuotePrice         |-> Placed(2, 8),
                     oddLotBestBidQuoteSize          |-> Placed(10, 1),
                     oddLotFinraBestBidMarketMakerId |-> Placed(11, 4) ],
         sent  |-> Placed(1, 14) ] >>

(* Best Odd Lot Bid Appendage writes every byte where the model places it, and reads it from there *)
LayoutBestOddLotBidAppendage3 ==
    \A at \in DOMAIN LaidBestOddLotBidAppendage3 :
        LET laid == LaidBestOddLotBidAppendage3[at]
            read == DecodeBestOddLotBidAppendage3(laid.sent)
        IN  /\ EncodeBestOddLotBidAppendage3(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Best Odd Lot Offer Appendage laid out: what each field holds, and the bytes the model sends it as *)
LaidBestOddLotOfferAppendage3 ==
    << [ value |-> [ oddLotBestOfferParticipantId      |-> Placed(1, 1),
                     oddLotBestOfferQuotePrice         |-> Placed(2, 8),
                     oddLotBestOfferQuoteSize          |-> Placed(10, 1),
                     oddLotFinraBestOfferMarketMakerId |-> Placed(11, 4) ],
         sent  |-> Placed(1, 14) ] >>

(* Best Odd Lot Offer Appendage writes every byte where the model places it, and reads it from there *)
LayoutBestOddLotOfferAppendage3 ==
    \A at \in DOMAIN LaidBestOddLotOfferAppendage3 :
        LET laid == LaidBestOddLotOfferAppendage3[at]
            read == DecodeBestOddLotOfferAppendage3(laid.sent)
        IN  /\ EncodeBestOddLotOfferAppendage3(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Round Lot Finra Adf Quote Message laid out: what each field holds, and the bytes the model sends it as *)
LaidRoundLotFinraAdfQuoteMessage ==
    LET first ==
            [ participantId                     |-> Placed(1, 1),
              timestamp1                        |-> LaidTimestamp117[1].value,
              messageId                         |-> Placed(10, 1),
              transactionId                     |-> Placed(11, 4),
              participantReferenceNumber        |-> Placed(15, 8),
              securitySymbol                    |-> Placed(23, 11),
              quoteCondition                    |-> Placed(34, 1),
              roundLotBidPriceLong              |-> Placed(35, 8),
              roundLotBidSizeLong               |-> Placed(43, 4),
              roundLotOfferPriceLong            |-> Placed(47, 8),
              roundLotOfferSizeLong             |-> Placed(55, 4),
              retailInterestIndicator           |-> Placed(59, 1),
              settlementCondition               |-> Placed(60, 1),
              marketCondition                   |-> Placed(61, 1),
              finraMarketMakerId                |-> Placed(62, 4),
              finraBestBidQuoteCondition        |-> Placed(66, 1),
              finraBestBidPrice                 |-> Placed(67, 8),
              finraBestBidSize                  |-> Placed(75, 4),
              finraBestBidMarketMakerId         |-> Placed(79, 4),
              finraBestOfferQuoteCondition      |-> Placed(83, 1),
              finraBestOfferPrice               |-> Placed(84, 8),
              finraBestOfferSize                |-> Placed(92, 4),
              finraBestOfferMarketMakerId       |-> Placed(96, 4),
              timestamp2                        |-> LaidTimestamp24[1].value,
              sipGeneratedMessageIdentifier     |-> Placed(108, 1),
              finraBboLuldIndicator             |-> Placed(109, 1),
              nationalBboLuldIndicator          |-> Placed(110, 1),
              clearPriorOddLotQuotes            |-> Placed(113, 1),
              nationalBboIndicatorChoice        |-> [tag |-> NationalBestBidLongAppendageCode6, body |-> LaidNationalBestBidLongAppendage6[1].value],
              oddLotBidExtendedQuoteAppendage   |-> <<LaidOddLotBidExtendedQuoteAppendage3[1].value, LaidOddLotBidExtendedQuoteAppendage3[1].value>>,
              oddLotOfferExtendedQuoteAppendage |-> <<LaidOddLotOfferExtendedQuoteAppendage3[1].value, LaidOddLotOfferExtendedQuoteAppendage3[1].value>>,
              boloIndicatorChoice               |-> [tag |-> BestOddLotBidAppendageCode3, body |-> LaidBestOddLotBidAppendage3[1].value] ]
    IN
    << [ value |-> first,
         sent  |-> Placed(1, 1) \o LaidTimestamp117[1].sent \o Placed(10, 90) \o LaidTimestamp24[1].sent \o Placed(108, 3) \o <<81, 77>> \o Placed(113, 1) \o <<2, 2>> \o LaidNationalBestBidLongAppendage6[1].sent \o LaidOddLotBidExtendedQuoteAppendage3[1].sent \o LaidOddLotBidExtendedQuoteAppendage3[1].sent \o LaidOddLotOfferExtendedQuoteAppendage3[1].sent \o LaidOddLotOfferExtendedQuoteAppendage3[1].sent \o LaidBestOddLotBidAppendage3[1].sent ],
       [ value |-> [first EXCEPT !.nationalBboIndicatorChoice = [tag |-> NationalBestOfferLongAppendageCode6, body |-> LaidNationalBestOfferLongAppendage6[1].value]],
         sent  |-> Placed(1, 1) \o LaidTimestamp117[1].sent \o Placed(10, 90) \o LaidTimestamp24[1].sent \o Placed(108, 3) \o <<68, 77>> \o Placed(113, 1) \o <<2, 2>> \o LaidNationalBestOfferLongAppendage6[1].sent \o LaidOddLotBidExtendedQuoteAppendage3[1].sent \o LaidOddLotBidExtendedQuoteAppendage3[1].sent \o LaidOddLotOfferExtendedQuoteAppendage3[1].sent \o LaidOddLotOfferExtendedQuoteAppendage3[1].sent \o LaidBestOddLotBidAppendage3[1].sent ],
       [ value |-> [first EXCEPT !.nationalBboIndicatorChoice = [tag |-> NationalBestBidAndOfferLongAppendageCode6, body |-> LaidNationalBestBidAndOfferLongAppendage6[1].value]],
         sent  |-> Placed(1, 1) \o LaidTimestamp117[1].sent \o Placed(10, 90) \o LaidTimestamp24[1].sent \o Placed(108, 3) \o <<85, 77>> \o Placed(113, 1) \o <<2, 2>> \o LaidNationalBestBidAndOfferLongAppendage6[1].sent \o LaidOddLotBidExtendedQuoteAppendage3[1].sent \o LaidOddLotBidExtendedQuoteAppendage3[1].sent \o LaidOddLotOfferExtendedQuoteAppendage3[1].sent \o LaidOddLotOfferExtendedQuoteAppendage3[1].sent \o LaidBestOddLotBidAppendage3[1].sent ],
       [ value |-> [first EXCEPT !.nationalBboIndicatorChoice = [tag |-> NationalBestBidShortAppendageCode6, body |-> LaidNationalBestBidShortAppendage6[1].value]],
         sent  |-> Placed(1, 1) \o LaidTimestamp117[1].sent \o Placed(10, 90) \o LaidTimestamp24[1].sent \o Placed(108, 3) \o <<80, 77>> \o Placed(113, 1) \o <<2, 2>> \o LaidNationalBestBidShortAppendage6[1].sent \o LaidOddLotBidExtendedQuoteAppendage3[1].sent \o LaidOddLotBidExtendedQuoteAppendage3[1].sent \o LaidOddLotOfferExtendedQuoteAppendage3[1].sent \o LaidOddLotOfferExtendedQuoteAppendage3[1].sent \o LaidBestOddLotBidAppendage3[1].sent ],
       [ value |-> [first EXCEPT !.nationalBboIndicatorChoice = [tag |-> NationalBestOfferShortAppendageCode6, body |-> LaidNationalBestOfferShortAppendage6[1].value]],
         sent  |-> Placed(1, 1) \o LaidTimestamp117[1].sent \o Placed(10, 90) \o LaidTimestamp24[1].sent \o Placed(108, 3) \o <<67, 77>> \o Placed(113, 1) \o <<2, 2>> \o LaidNationalBestOfferShortAppendage6[1].sent \o LaidOddLotBidExtendedQuoteAppendage3[1].sent \o LaidOddLotBidExtendedQuoteAppendage3[1].sent \o LaidOddLotOfferExtendedQuoteAppendage3[1].sent \o LaidOddLotOfferExtendedQuoteAppendage3[1].sent \o LaidBestOddLotBidAppendage3[1].sent ],
       [ value |-> [first EXCEPT !.nationalBboIndicatorChoice = [tag |-> NationalBestBidAndOfferShortAppendageCode6, body |-> LaidNationalBestBidAndOfferShortAppendage6[1].value]],
         sent  |-> Placed(1, 1) \o LaidTimestamp117[1].sent \o Placed(10, 90) \o LaidTimestamp24[1].sent \o Placed(108, 3) \o <<84, 77>> \o Placed(113, 1) \o <<2, 2>> \o LaidNationalBestBidAndOfferShortAppendage6[1].sent \o LaidOddLotBidExtendedQuoteAppendage3[1].sent \o LaidOddLotBidExtendedQuoteAppendage3[1].sent \o LaidOddLotOfferExtendedQuoteAppendage3[1].sent \o LaidOddLotOfferExtendedQuoteAppendage3[1].sent \o LaidBestOddLotBidAppendage3[1].sent ],
       [ value |-> [first EXCEPT !.nationalBboIndicatorChoice = [tag |-> NationalBboIndicatorNoneCode6, body |-> [empty |-> 0]]],
         sent  |-> Placed(1, 1) \o LaidTimestamp117[1].sent \o Placed(10, 90) \o LaidTimestamp24[1].sent \o Placed(108, 3) \o <<0, 77>> \o Placed(113, 1) \o <<2, 2>> \o LaidOddLotBidExtendedQuoteAppendage3[1].sent \o LaidOddLotBidExtendedQuoteAppendage3[1].sent \o LaidOddLotOfferExtendedQuoteAppendage3[1].sent \o LaidOddLotOfferExtendedQuoteAppendage3[1].sent \o LaidBestOddLotBidAppendage3[1].sent ],
       [ value |-> [first EXCEPT !.boloIndicatorChoice = [tag |-> BestOddLotOfferAppendageCode3, body |-> LaidBestOddLotOfferAppendage3[1].value]],
         sent  |-> Placed(1, 1) \o LaidTimestamp117[1].sent \o Placed(10, 90) \o LaidTimestamp24[1].sent \o Placed(108, 3) \o <<81, 67>> \o Placed(113, 1) \o <<2, 2>> \o LaidNationalBestBidLongAppendage6[1].sent \o LaidOddLotBidExtendedQuoteAppendage3[1].sent \o LaidOddLotBidExtendedQuoteAppendage3[1].sent \o LaidOddLotOfferExtendedQuoteAppendage3[1].sent \o LaidOddLotOfferExtendedQuoteAppendage3[1].sent \o LaidBestOddLotOfferAppendage3[1].sent ],
       [ value |-> [first EXCEPT !.boloIndicatorChoice = [tag |-> BoloIndicatorNoneCode3, body |-> [empty |-> 0]]],
         sent  |-> Placed(1, 1) \o LaidTimestamp117[1].sent \o Placed(10, 90) \o LaidTimestamp24[1].sent \o Placed(108, 3) \o <<81, 0>> \o Placed(113, 1) \o <<2, 2>> \o LaidNationalBestBidLongAppendage6[1].sent \o LaidOddLotBidExtendedQuoteAppendage3[1].sent \o LaidOddLotBidExtendedQuoteAppendage3[1].sent \o LaidOddLotOfferExtendedQuoteAppendage3[1].sent \o LaidOddLotOfferExtendedQuoteAppendage3[1].sent ] >>

(* Round Lot Finra Adf Quote Message writes every byte where the model places it, and reads it from there *)
LayoutRoundLotFinraAdfQuoteMessage ==
    \A at \in DOMAIN LaidRoundLotFinraAdfQuoteMessage :
        LET laid == LaidRoundLotFinraAdfQuoteMessage[at]
            read == DecodeRoundLotFinraAdfQuoteMessage(laid.sent)
        IN  /\ EncodeRoundLotFinraAdfQuoteMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Timestamp 1 laid out: what each field holds, and the bytes the model sends it as *)
LaidTimestamp118 ==
    << [ value |-> [ seconds     |-> Placed(1, 4),
                     nanoseconds |-> Placed(5, 4) ],
         sent  |-> Placed(1, 8) ] >>

(* Timestamp 1 writes every byte where the model places it, and reads it from there *)
LayoutTimestamp118 ==
    \A at \in DOMAIN LaidTimestamp118 :
        LET laid == LaidTimestamp118[at]
            read == DecodeTimestamp118(laid.sent)
        IN  /\ EncodeTimestamp118(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Odd Lot Bid Short Quote Appendage laid out: what each field holds, and the bytes the model sends it as *)
LaidOddLotBidShortQuoteAppendage ==
    << [ value |-> [ oddLotQuoteParticipantId |-> Placed(1, 1),
                     oddLotQuotePriceShort    |-> Placed(2, 2),
                     oddLotQuoteSize          |-> Placed(4, 1) ],
         sent  |-> Placed(1, 4) ] >>

(* Odd Lot Bid Short Quote Appendage writes every byte where the model places it, and reads it from there *)
LayoutOddLotBidShortQuoteAppendage ==
    \A at \in DOMAIN LaidOddLotBidShortQuoteAppendage :
        LET laid == LaidOddLotBidShortQuoteAppendage[at]
            read == DecodeOddLotBidShortQuoteAppendage(laid.sent)
        IN  /\ EncodeOddLotBidShortQuoteAppendage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Odd Lot Offer Short Quote Appendage laid out: what each field holds, and the bytes the model sends it as *)
LaidOddLotOfferShortQuoteAppendage ==
    << [ value |-> [ oddLotQuoteParticipantId |-> Placed(1, 1),
                     oddLotQuotePriceShort    |-> Placed(2, 2),
                     oddLotQuoteSize          |-> Placed(4, 1) ],
         sent  |-> Placed(1, 4) ] >>

(* Odd Lot Offer Short Quote Appendage writes every byte where the model places it, and reads it from there *)
LayoutOddLotOfferShortQuoteAppendage ==
    \A at \in DOMAIN LaidOddLotOfferShortQuoteAppendage :
        LET laid == LaidOddLotOfferShortQuoteAppendage[at]
            read == DecodeOddLotOfferShortQuoteAppendage(laid.sent)
        IN  /\ EncodeOddLotOfferShortQuoteAppendage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Best Odd Lot Bid Appendage laid out: what each field holds, and the bytes the model sends it as *)
LaidBestOddLotBidAppendage4 ==
    << [ value |-> [ oddLotBestBidParticipantId      |-> Placed(1, 1),
                     oddLotBestBidQuotePrice         |-> Placed(2, 8),
                     oddLotBestBidQuoteSize          |-> Placed(10, 1),
                     oddLotFinraBestBidMarketMakerId |-> Placed(11, 4) ],
         sent  |-> Placed(1, 14) ] >>

(* Best Odd Lot Bid Appendage writes every byte where the model places it, and reads it from there *)
LayoutBestOddLotBidAppendage4 ==
    \A at \in DOMAIN LaidBestOddLotBidAppendage4 :
        LET laid == LaidBestOddLotBidAppendage4[at]
            read == DecodeBestOddLotBidAppendage4(laid.sent)
        IN  /\ EncodeBestOddLotBidAppendage4(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Best Odd Lot Offer Appendage laid out: what each field holds, and the bytes the model sends it as *)
LaidBestOddLotOfferAppendage4 ==
    << [ value |-> [ oddLotBestOfferParticipantId      |-> Placed(1, 1),
                     oddLotBestOfferQuotePrice         |-> Placed(2, 8),
                     oddLotBestOfferQuoteSize          |-> Placed(10, 1),
                     oddLotFinraBestOfferMarketMakerId |-> Placed(11, 4) ],
         sent  |-> Placed(1, 14) ] >>

(* Best Odd Lot Offer Appendage writes every byte where the model places it, and reads it from there *)
LayoutBestOddLotOfferAppendage4 ==
    \A at \in DOMAIN LaidBestOddLotOfferAppendage4 :
        LET laid == LaidBestOddLotOfferAppendage4[at]
            read == DecodeBestOddLotOfferAppendage4(laid.sent)
        IN  /\ EncodeBestOddLotOfferAppendage4(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Odd Lot Short Quote Message laid out: what each field holds, and the bytes the model sends it as *)
LaidOddLotShortQuoteMessage ==
    LET first ==
            [ participantId                  |-> Placed(1, 1),
              timestamp1                     |-> LaidTimestamp118[1].value,
              messageId                      |-> Placed(10, 1),
              transactionId                  |-> Placed(11, 4),
              participantReferenceNumber     |-> Placed(15, 8),
              securitySymbol5                |-> Placed(23, 5),
              clearPriorOddLotQuotes         |-> Placed(29, 1),
              oddLotBidShortQuoteAppendage   |-> <<LaidOddLotBidShortQuoteAppendage[1].value, LaidOddLotBidShortQuoteAppendage[1].value>>,
              oddLotOfferShortQuoteAppendage |-> <<LaidOddLotOfferShortQuoteAppendage[1].value, LaidOddLotOfferShortQuoteAppendage[1].value>>,
              boloIndicatorChoice            |-> [tag |-> BestOddLotBidAppendageCode4, body |-> LaidBestOddLotBidAppendage4[1].value] ]
    IN
    << [ value |-> first,
         sent  |-> Placed(1, 1) \o LaidTimestamp118[1].sent \o Placed(10, 18) \o <<77>> \o Placed(29, 1) \o <<2, 2>> \o LaidOddLotBidShortQuoteAppendage[1].sent \o LaidOddLotBidShortQuoteAppendage[1].sent \o LaidOddLotOfferShortQuoteAppendage[1].sent \o LaidOddLotOfferShortQuoteAppendage[1].sent \o LaidBestOddLotBidAppendage4[1].sent ],
       [ value |-> [first EXCEPT !.boloIndicatorChoice = [tag |-> BestOddLotOfferAppendageCode4, body |-> LaidBestOddLotOfferAppendage4[1].value]],
         sent  |-> Placed(1, 1) \o LaidTimestamp118[1].sent \o Placed(10, 18) \o <<67>> \o Placed(29, 1) \o <<2, 2>> \o LaidOddLotBidShortQuoteAppendage[1].sent \o LaidOddLotBidShortQuoteAppendage[1].sent \o LaidOddLotOfferShortQuoteAppendage[1].sent \o LaidOddLotOfferShortQuoteAppendage[1].sent \o LaidBestOddLotOfferAppendage4[1].sent ],
       [ value |-> [first EXCEPT !.boloIndicatorChoice = [tag |-> BoloIndicatorNoneCode4, body |-> [empty |-> 0]]],
         sent  |-> Placed(1, 1) \o LaidTimestamp118[1].sent \o Placed(10, 18) \o <<0>> \o Placed(29, 1) \o <<2, 2>> \o LaidOddLotBidShortQuoteAppendage[1].sent \o LaidOddLotBidShortQuoteAppendage[1].sent \o LaidOddLotOfferShortQuoteAppendage[1].sent \o LaidOddLotOfferShortQuoteAppendage[1].sent ] >>

(* Odd Lot Short Quote Message writes every byte where the model places it, and reads it from there *)
LayoutOddLotShortQuoteMessage ==
    \A at \in DOMAIN LaidOddLotShortQuoteMessage :
        LET laid == LaidOddLotShortQuoteMessage[at]
            read == DecodeOddLotShortQuoteMessage(laid.sent)
        IN  /\ EncodeOddLotShortQuoteMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Timestamp 1 laid out: what each field holds, and the bytes the model sends it as *)
LaidTimestamp119 ==
    << [ value |-> [ seconds     |-> Placed(1, 4),
                     nanoseconds |-> Placed(5, 4) ],
         sent  |-> Placed(1, 8) ] >>

(* Timestamp 1 writes every byte where the model places it, and reads it from there *)
LayoutTimestamp119 ==
    \A at \in DOMAIN LaidTimestamp119 :
        LET laid == LaidTimestamp119[at]
            read == DecodeTimestamp119(laid.sent)
        IN  /\ EncodeTimestamp119(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Odd Lot Bid Long Quote Appendage laid out: what each field holds, and the bytes the model sends it as *)
LaidOddLotBidLongQuoteAppendage ==
    << [ value |-> [ oddLotQuoteParticipantId |-> Placed(1, 1),
                     oddLotQuotePriceLong     |-> Placed(2, 8),
                     oddLotQuoteSize          |-> Placed(10, 1) ],
         sent  |-> Placed(1, 10) ] >>

(* Odd Lot Bid Long Quote Appendage writes every byte where the model places it, and reads it from there *)
LayoutOddLotBidLongQuoteAppendage ==
    \A at \in DOMAIN LaidOddLotBidLongQuoteAppendage :
        LET laid == LaidOddLotBidLongQuoteAppendage[at]
            read == DecodeOddLotBidLongQuoteAppendage(laid.sent)
        IN  /\ EncodeOddLotBidLongQuoteAppendage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Odd Lot Offer Long Quote Appendage laid out: what each field holds, and the bytes the model sends it as *)
LaidOddLotOfferLongQuoteAppendage ==
    << [ value |-> [ oddLotQuoteParticipantId |-> Placed(1, 1),
                     oddLotQuotePriceLong     |-> Placed(2, 8),
                     oddLotQuoteSize          |-> Placed(10, 1) ],
         sent  |-> Placed(1, 10) ] >>

(* Odd Lot Offer Long Quote Appendage writes every byte where the model places it, and reads it from there *)
LayoutOddLotOfferLongQuoteAppendage ==
    \A at \in DOMAIN LaidOddLotOfferLongQuoteAppendage :
        LET laid == LaidOddLotOfferLongQuoteAppendage[at]
            read == DecodeOddLotOfferLongQuoteAppendage(laid.sent)
        IN  /\ EncodeOddLotOfferLongQuoteAppendage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Best Odd Lot Bid Appendage laid out: what each field holds, and the bytes the model sends it as *)
LaidBestOddLotBidAppendage5 ==
    << [ value |-> [ oddLotBestBidParticipantId      |-> Placed(1, 1),
                     oddLotBestBidQuotePrice         |-> Placed(2, 8),
                     oddLotBestBidQuoteSize          |-> Placed(10, 1),
                     oddLotFinraBestBidMarketMakerId |-> Placed(11, 4) ],
         sent  |-> Placed(1, 14) ] >>

(* Best Odd Lot Bid Appendage writes every byte where the model places it, and reads it from there *)
LayoutBestOddLotBidAppendage5 ==
    \A at \in DOMAIN LaidBestOddLotBidAppendage5 :
        LET laid == LaidBestOddLotBidAppendage5[at]
            read == DecodeBestOddLotBidAppendage5(laid.sent)
        IN  /\ EncodeBestOddLotBidAppendage5(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Best Odd Lot Offer Appendage laid out: what each field holds, and the bytes the model sends it as *)
LaidBestOddLotOfferAppendage5 ==
    << [ value |-> [ oddLotBestOfferParticipantId      |-> Placed(1, 1),
                     oddLotBestOfferQuotePrice         |-> Placed(2, 8),
                     oddLotBestOfferQuoteSize          |-> Placed(10, 1),
                     oddLotFinraBestOfferMarketMakerId |-> Placed(11, 4) ],
         sent  |-> Placed(1, 14) ] >>

(* Best Odd Lot Offer Appendage writes every byte where the model places it, and reads it from there *)
LayoutBestOddLotOfferAppendage5 ==
    \A at \in DOMAIN LaidBestOddLotOfferAppendage5 :
        LET laid == LaidBestOddLotOfferAppendage5[at]
            read == DecodeBestOddLotOfferAppendage5(laid.sent)
        IN  /\ EncodeBestOddLotOfferAppendage5(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Odd Lot Long Quote Message laid out: what each field holds, and the bytes the model sends it as *)
LaidOddLotLongQuoteMessage ==
    LET first ==
            [ participantId                 |-> Placed(1, 1),
              timestamp1                    |-> LaidTimestamp119[1].value,
              messageId                     |-> Placed(10, 1),
              transactionId                 |-> Placed(11, 4),
              participantReferenceNumber    |-> Placed(15, 8),
              securitySymbol                |-> Placed(23, 11),
              clearPriorOddLotQuotes        |-> Placed(35, 1),
              oddLotBidLongQuoteAppendage   |-> <<LaidOddLotBidLongQuoteAppendage[1].value, LaidOddLotBidLongQuoteAppendage[1].value>>,
              oddLotOfferLongQuoteAppendage |-> <<LaidOddLotOfferLongQuoteAppendage[1].value, LaidOddLotOfferLongQuoteAppendage[1].value>>,
              boloIndicatorChoice           |-> [tag |-> BestOddLotBidAppendageCode5, body |-> LaidBestOddLotBidAppendage5[1].value] ]
    IN
    << [ value |-> first,
         sent  |-> Placed(1, 1) \o LaidTimestamp119[1].sent \o Placed(10, 24) \o <<77>> \o Placed(35, 1) \o <<2, 2>> \o LaidOddLotBidLongQuoteAppendage[1].sent \o LaidOddLotBidLongQuoteAppendage[1].sent \o LaidOddLotOfferLongQuoteAppendage[1].sent \o LaidOddLotOfferLongQuoteAppendage[1].sent \o LaidBestOddLotBidAppendage5[1].sent ],
       [ value |-> [first EXCEPT !.boloIndicatorChoice = [tag |-> BestOddLotOfferAppendageCode5, body |-> LaidBestOddLotOfferAppendage5[1].value]],
         sent  |-> Placed(1, 1) \o LaidTimestamp119[1].sent \o Placed(10, 24) \o <<67>> \o Placed(35, 1) \o <<2, 2>> \o LaidOddLotBidLongQuoteAppendage[1].sent \o LaidOddLotBidLongQuoteAppendage[1].sent \o LaidOddLotOfferLongQuoteAppendage[1].sent \o LaidOddLotOfferLongQuoteAppendage[1].sent \o LaidBestOddLotOfferAppendage5[1].sent ],
       [ value |-> [first EXCEPT !.boloIndicatorChoice = [tag |-> BoloIndicatorNoneCode5, body |-> [empty |-> 0]]],
         sent  |-> Placed(1, 1) \o LaidTimestamp119[1].sent \o Placed(10, 24) \o <<0>> \o Placed(35, 1) \o <<2, 2>> \o LaidOddLotBidLongQuoteAppendage[1].sent \o LaidOddLotBidLongQuoteAppendage[1].sent \o LaidOddLotOfferLongQuoteAppendage[1].sent \o LaidOddLotOfferLongQuoteAppendage[1].sent ] >>

(* Odd Lot Long Quote Message writes every byte where the model places it, and reads it from there *)
LayoutOddLotLongQuoteMessage ==
    \A at \in DOMAIN LaidOddLotLongQuoteMessage :
        LET laid == LaidOddLotLongQuoteMessage[at]
            read == DecodeOddLotLongQuoteMessage(laid.sent)
        IN  /\ EncodeOddLotLongQuoteMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Timestamp 1 laid out: what each field holds, and the bytes the model sends it as *)
LaidTimestamp120 ==
    << [ value |-> [ seconds     |-> Placed(1, 4),
                     nanoseconds |-> Placed(5, 4) ],
         sent  |-> Placed(1, 8) ] >>

(* Timestamp 1 writes every byte where the model places it, and reads it from there *)
LayoutTimestamp120 ==
    \A at \in DOMAIN LaidTimestamp120 :
        LET laid == LaidTimestamp120[at]
            read == DecodeTimestamp120(laid.sent)
        IN  /\ EncodeTimestamp120(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Odd Lot Bid Extended Quote Appendage laid out: what each field holds, and the bytes the model sends it as *)
LaidOddLotBidExtendedQuoteAppendage4 ==
    << [ value |-> [ oddLotQuoteParticipantId |-> Placed(1, 1),
                     oddLotQuotePriceLong     |-> Placed(2, 8),
                     oddLotQuoteSize          |-> Placed(10, 1),
                     oddLotFinraMarketMakerId |-> Placed(11, 4) ],
         sent  |-> Placed(1, 14) ] >>

(* Odd Lot Bid Extended Quote Appendage writes every byte where the model places it, and reads it from there *)
LayoutOddLotBidExtendedQuoteAppendage4 ==
    \A at \in DOMAIN LaidOddLotBidExtendedQuoteAppendage4 :
        LET laid == LaidOddLotBidExtendedQuoteAppendage4[at]
            read == DecodeOddLotBidExtendedQuoteAppendage4(laid.sent)
        IN  /\ EncodeOddLotBidExtendedQuoteAppendage4(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Odd Lot Offer Extended Quote Appendage laid out: what each field holds, and the bytes the model sends it as *)
LaidOddLotOfferExtendedQuoteAppendage4 ==
    << [ value |-> [ oddLotQuoteParticipantId |-> Placed(1, 1),
                     oddLotQuotePriceLong     |-> Placed(2, 8),
                     oddLotQuoteSize          |-> Placed(10, 1),
                     oddLotFinraMarketMakerId |-> Placed(11, 4) ],
         sent  |-> Placed(1, 14) ] >>

(* Odd Lot Offer Extended Quote Appendage writes every byte where the model places it, and reads it from there *)
LayoutOddLotOfferExtendedQuoteAppendage4 ==
    \A at \in DOMAIN LaidOddLotOfferExtendedQuoteAppendage4 :
        LET laid == LaidOddLotOfferExtendedQuoteAppendage4[at]
            read == DecodeOddLotOfferExtendedQuoteAppendage4(laid.sent)
        IN  /\ EncodeOddLotOfferExtendedQuoteAppendage4(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Best Odd Lot Bid Appendage laid out: what each field holds, and the bytes the model sends it as *)
LaidBestOddLotBidAppendage6 ==
    << [ value |-> [ oddLotBestBidParticipantId      |-> Placed(1, 1),
                     oddLotBestBidQuotePrice         |-> Placed(2, 8),
                     oddLotBestBidQuoteSize          |-> Placed(10, 1),
                     oddLotFinraBestBidMarketMakerId |-> Placed(11, 4) ],
         sent  |-> Placed(1, 14) ] >>

(* Best Odd Lot Bid Appendage writes every byte where the model places it, and reads it from there *)
LayoutBestOddLotBidAppendage6 ==
    \A at \in DOMAIN LaidBestOddLotBidAppendage6 :
        LET laid == LaidBestOddLotBidAppendage6[at]
            read == DecodeBestOddLotBidAppendage6(laid.sent)
        IN  /\ EncodeBestOddLotBidAppendage6(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Best Odd Lot Offer Appendage laid out: what each field holds, and the bytes the model sends it as *)
LaidBestOddLotOfferAppendage6 ==
    << [ value |-> [ oddLotBestOfferParticipantId      |-> Placed(1, 1),
                     oddLotBestOfferQuotePrice         |-> Placed(2, 8),
                     oddLotBestOfferQuoteSize          |-> Placed(10, 1),
                     oddLotFinraBestOfferMarketMakerId |-> Placed(11, 4) ],
         sent  |-> Placed(1, 14) ] >>

(* Best Odd Lot Offer Appendage writes every byte where the model places it, and reads it from there *)
LayoutBestOddLotOfferAppendage6 ==
    \A at \in DOMAIN LaidBestOddLotOfferAppendage6 :
        LET laid == LaidBestOddLotOfferAppendage6[at]
            read == DecodeBestOddLotOfferAppendage6(laid.sent)
        IN  /\ EncodeBestOddLotOfferAppendage6(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Odd Lot Extended Quote Message laid out: what each field holds, and the bytes the model sends it as *)
LaidOddLotExtendedQuoteMessage ==
    LET first ==
            [ participantId                     |-> Placed(1, 1),
              timestamp1                        |-> LaidTimestamp120[1].value,
              messageId                         |-> Placed(10, 1),
              transactionId                     |-> Placed(11, 4),
              participantReferenceNumber        |-> Placed(15, 8),
              securitySymbol                    |-> Placed(23, 11),
              clearPriorOddLotQuotes            |-> Placed(35, 1),
              oddLotBidExtendedQuoteAppendage   |-> <<LaidOddLotBidExtendedQuoteAppendage4[1].value, LaidOddLotBidExtendedQuoteAppendage4[1].value>>,
              oddLotOfferExtendedQuoteAppendage |-> <<LaidOddLotOfferExtendedQuoteAppendage4[1].value, LaidOddLotOfferExtendedQuoteAppendage4[1].value>>,
              boloIndicatorChoice               |-> [tag |-> BestOddLotBidAppendageCode6, body |-> LaidBestOddLotBidAppendage6[1].value] ]
    IN
    << [ value |-> first,
         sent  |-> Placed(1, 1) \o LaidTimestamp120[1].sent \o Placed(10, 24) \o <<77>> \o Placed(35, 1) \o <<2, 2>> \o LaidOddLotBidExtendedQuoteAppendage4[1].sent \o LaidOddLotBidExtendedQuoteAppendage4[1].sent \o LaidOddLotOfferExtendedQuoteAppendage4[1].sent \o LaidOddLotOfferExtendedQuoteAppendage4[1].sent \o LaidBestOddLotBidAppendage6[1].sent ],
       [ value |-> [first EXCEPT !.boloIndicatorChoice = [tag |-> BestOddLotOfferAppendageCode6, body |-> LaidBestOddLotOfferAppendage6[1].value]],
         sent  |-> Placed(1, 1) \o LaidTimestamp120[1].sent \o Placed(10, 24) \o <<67>> \o Placed(35, 1) \o <<2, 2>> \o LaidOddLotBidExtendedQuoteAppendage4[1].sent \o LaidOddLotBidExtendedQuoteAppendage4[1].sent \o LaidOddLotOfferExtendedQuoteAppendage4[1].sent \o LaidOddLotOfferExtendedQuoteAppendage4[1].sent \o LaidBestOddLotOfferAppendage6[1].sent ],
       [ value |-> [first EXCEPT !.boloIndicatorChoice = [tag |-> BoloIndicatorNoneCode6, body |-> [empty |-> 0]]],
         sent  |-> Placed(1, 1) \o LaidTimestamp120[1].sent \o Placed(10, 24) \o <<0>> \o Placed(35, 1) \o <<2, 2>> \o LaidOddLotBidExtendedQuoteAppendage4[1].sent \o LaidOddLotBidExtendedQuoteAppendage4[1].sent \o LaidOddLotOfferExtendedQuoteAppendage4[1].sent \o LaidOddLotOfferExtendedQuoteAppendage4[1].sent ] >>

(* Odd Lot Extended Quote Message writes every byte where the model places it, and reads it from there *)
LayoutOddLotExtendedQuoteMessage ==
    \A at \in DOMAIN LaidOddLotExtendedQuoteMessage :
        LET laid == LaidOddLotExtendedQuoteMessage[at]
            read == DecodeOddLotExtendedQuoteMessage(laid.sent)
        IN  /\ EncodeOddLotExtendedQuoteMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Quote Message laid out: what each field holds, and the bytes the model sends it as *)
LaidQuoteMessage ==
    << [ value |-> [ quoteMessagePayload |-> [tag |-> AuctionStatusMessageCode, body |-> LaidAuctionStatusMessage[1].value] ],
         sent  |-> <<65>> \o LaidAuctionStatusMessage[1].sent ],
       [ value |-> [ quoteMessagePayload |-> [tag |-> ShortQuoteMessageCode, body |-> LaidShortQuoteMessage[1].value] ],
         sent  |-> <<81>> \o LaidShortQuoteMessage[1].sent ],
       [ value |-> [ quoteMessagePayload |-> [tag |-> LongQuoteMessageCode, body |-> LaidLongQuoteMessage[1].value] ],
         sent  |-> <<76>> \o LaidLongQuoteMessage[1].sent ],
       [ value |-> [ quoteMessagePayload |-> [tag |-> SpecialLongQuoteMessageCode, body |-> LaidSpecialLongQuoteMessage[1].value] ],
         sent  |-> <<83>> \o LaidSpecialLongQuoteMessage[1].sent ],
       [ value |-> [ quoteMessagePayload |-> [tag |-> RoundLotShortQuoteMessageCode, body |-> LaidRoundLotShortQuoteMessage[1].value] ],
         sent  |-> <<80>> \o LaidRoundLotShortQuoteMessage[1].sent ],
       [ value |-> [ quoteMessagePayload |-> [tag |-> RoundLotLongQuoteMessageCode, body |-> LaidRoundLotLongQuoteMessage[1].value] ],
         sent  |-> <<75>> \o LaidRoundLotLongQuoteMessage[1].sent ],
       [ value |-> [ quoteMessagePayload |-> [tag |-> RoundLotFinraAdfQuoteMessageCode, body |-> LaidRoundLotFinraAdfQuoteMessage[1].value] ],
         sent  |-> <<85>> \o LaidRoundLotFinraAdfQuoteMessage[1].sent ],
       [ value |-> [ quoteMessagePayload |-> [tag |-> OddLotShortQuoteMessageCode, body |-> LaidOddLotShortQuoteMessage[1].value] ],
         sent  |-> <<82>> \o LaidOddLotShortQuoteMessage[1].sent ],
       [ value |-> [ quoteMessagePayload |-> [tag |-> OddLotLongQuoteMessageCode, body |-> LaidOddLotLongQuoteMessage[1].value] ],
         sent  |-> <<77>> \o LaidOddLotLongQuoteMessage[1].sent ],
       [ value |-> [ quoteMessagePayload |-> [tag |-> OddLotExtendedQuoteMessageCode, body |-> LaidOddLotExtendedQuoteMessage[1].value] ],
         sent  |-> <<84>> \o LaidOddLotExtendedQuoteMessage[1].sent ] >>

(* Quote Message writes every byte where the model places it, and reads it from there *)
LayoutQuoteMessage ==
    \A at \in DOMAIN LaidQuoteMessage :
        LET laid == LaidQuoteMessage[at]
            read == DecodeQuoteMessage(laid.sent)
        IN  /\ EncodeQuoteMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Message laid out: what each field holds, and the bytes the model sends it as *)
LaidMessage ==
    << [ value |-> [ categoryPayload |-> [tag |-> AdministrativeMessageCode, body |-> LaidAdministrativeMessage[1].value] ],
         sent  |-> <<0, 209, 65>> \o LaidAdministrativeMessage[1].sent ],
       [ value |-> [ categoryPayload |-> [tag |-> ControlMessageCode, body |-> LaidControlMessage[1].value] ],
         sent  |-> <<0, 26, 67>> \o LaidControlMessage[1].sent ],
       [ value |-> [ categoryPayload |-> [tag |-> MarketStatusMessageCode, body |-> LaidMarketStatusMessage[1].value] ],
         sent  |-> <<0, 51, 77>> \o LaidMarketStatusMessage[1].sent ],
       [ value |-> [ categoryPayload |-> [tag |-> QuoteMessageCode, body |-> LaidQuoteMessage[1].value] ],
         sent  |-> <<0, 128, 81>> \o LaidQuoteMessage[1].sent ] >>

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
    LET first ==
            [ version                 |-> Placed(1, 1),
              blockSize               |-> Placed(2, 2),
              dataFeedIndicator       |-> Placed(4, 1),
              retransmissionIndicator |-> Placed(5, 1),
              blockSequenceNumber     |-> Placed(6, 4),
              sipBlockTimestamp       |-> LaidSipBlockTimestamp[1].value,
              blockChecksum           |-> Placed(19, 2),
              message                 |-> <<LaidMessage[1].value, LaidMessage[2].value>>,
              blockPadByte            |-> Placed(256, 3) ]
    IN
    << [ value |-> first,
         sent  |-> Placed(1, 9) \o <<2>> \o LaidSipBlockTimestamp[1].sent \o Placed(19, 2) \o LaidMessage[1].sent \o LaidMessage[2].sent \o Placed(256, 3) ],
       [ value |-> [first EXCEPT !.version = Paged(1, 1), !.blockSize = Paged(2, 2), !.dataFeedIndicator = Paged(4, 1), !.retransmissionIndicator = Paged(5, 1), !.blockSequenceNumber = Paged(6, 4), !.blockChecksum = Paged(19, 2), !.blockPadByte = Paged(256, 3)],
         sent  |-> Paged(1, 9) \o <<2>> \o LaidSipBlockTimestamp[1].sent \o Paged(19, 2) \o LaidMessage[1].sent \o LaidMessage[2].sent \o Paged(256, 3) ] >>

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

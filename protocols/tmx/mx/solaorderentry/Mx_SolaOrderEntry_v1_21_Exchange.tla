----------------- MODULE Mx_SolaOrderEntry_v1_21_Exchange ------------------
(***************************************************************************)
(* TMX Group Sola Order Entry v1.21                                        *)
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
(* Note: Alignment Padding pads to a 4 byte boundary: it is read as the    *)
(* bytes left to the end of the frame, and the frame's length is trusted   *)
(* to keep that boundary.                                                  *)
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
(* Connection Acknowledgement: 12 bytes                                    *)
(***************************************************************************)

ConnectionAcknowledgement ==
    [ currentSessionId           : Sample(4),
      lastUserSequenceIdReceived : Sample(8) ]

EncodeConnectionAcknowledgement(message) ==
    message.currentSessionId
        \o message.lastUserSequenceIdReceived

DecodeConnectionAcknowledgement(bytes) ==
    LET currentSessionId == ReadBytes(bytes, 4) IN IF ~currentSessionId.ok THEN Fail ELSE
    LET lastUserSequenceIdReceived == ReadBytes(currentSessionId.rest, 8) IN IF ~lastUserSequenceIdReceived.ok THEN Fail ELSE
    Ok([ currentSessionId           |-> currentSessionId.value,
         lastUserSequenceIdReceived |-> lastUserSequenceIdReceived.value ], lastUserSequenceIdReceived.rest)

ZeroConnectionAcknowledgement ==
    [ currentSessionId           |-> [i \in 1 .. 4 |-> 0],
      lastUserSequenceIdReceived |-> [i \in 1 .. 8 |-> 0] ]

(* Connection Acknowledgement at zero, then each field in turn at the values it is checked at *)
CheckedConnectionAcknowledgement ==
    { ZeroConnectionAcknowledgement }
        \cup { [ZeroConnectionAcknowledgement EXCEPT !.currentSessionId = one] : one \in Sample(4) }
        \cup { [ZeroConnectionAcknowledgement EXCEPT !.lastUserSequenceIdReceived = one] : one \in Sample(8) }

(***************************************************************************)
(* Disconnection Instruction Acknowledgement: 12 bytes                     *)
(***************************************************************************)

DisconnectionInstructionAcknowledgement ==
    [ currentSessionId           : Sample(4),
      lastUserSequenceIdReceived : Sample(8) ]

EncodeDisconnectionInstructionAcknowledgement(message) ==
    message.currentSessionId
        \o message.lastUserSequenceIdReceived

DecodeDisconnectionInstructionAcknowledgement(bytes) ==
    LET currentSessionId == ReadBytes(bytes, 4) IN IF ~currentSessionId.ok THEN Fail ELSE
    LET lastUserSequenceIdReceived == ReadBytes(currentSessionId.rest, 8) IN IF ~lastUserSequenceIdReceived.ok THEN Fail ELSE
    Ok([ currentSessionId           |-> currentSessionId.value,
         lastUserSequenceIdReceived |-> lastUserSequenceIdReceived.value ], lastUserSequenceIdReceived.rest)

ZeroDisconnectionInstructionAcknowledgement ==
    [ currentSessionId           |-> [i \in 1 .. 4 |-> 0],
      lastUserSequenceIdReceived |-> [i \in 1 .. 8 |-> 0] ]

(* Disconnection Instruction Acknowledgement at zero, then each field in turn at the values it is checked at *)
CheckedDisconnectionInstructionAcknowledgement ==
    { ZeroDisconnectionInstructionAcknowledgement }
        \cup { [ZeroDisconnectionInstructionAcknowledgement EXCEPT !.currentSessionId = one] : one \in Sample(4) }
        \cup { [ZeroDisconnectionInstructionAcknowledgement EXCEPT !.lastUserSequenceIdReceived = one] : one \in Sample(8) }

(***************************************************************************)
(* Heartbeat Question: 20 bytes                                            *)
(***************************************************************************)

HeartbeatQuestion ==
    [ userSequenceIdFirstUserSequenceIdForNextcurrentHeartbeatPeriod : Sample(8),
      lastExchangeMessageIdSentToParticipant                         : Sample(6),
      tradingEngineTimestampLocalHhmmss                              : Sample(6) ]

EncodeHeartbeatQuestion(message) ==
    message.userSequenceIdFirstUserSequenceIdForNextcurrentHeartbeatPeriod
        \o message.lastExchangeMessageIdSentToParticipant
        \o message.tradingEngineTimestampLocalHhmmss

DecodeHeartbeatQuestion(bytes) ==
    LET userSequenceIdFirstUserSequenceIdForNextcurrentHeartbeatPeriod == ReadBytes(bytes, 8) IN IF ~userSequenceIdFirstUserSequenceIdForNextcurrentHeartbeatPeriod.ok THEN Fail ELSE
    LET lastExchangeMessageIdSentToParticipant == ReadBytes(userSequenceIdFirstUserSequenceIdForNextcurrentHeartbeatPeriod.rest, 6) IN IF ~lastExchangeMessageIdSentToParticipant.ok THEN Fail ELSE
    LET tradingEngineTimestampLocalHhmmss == ReadBytes(lastExchangeMessageIdSentToParticipant.rest, 6) IN IF ~tradingEngineTimestampLocalHhmmss.ok THEN Fail ELSE
    Ok([ userSequenceIdFirstUserSequenceIdForNextcurrentHeartbeatPeriod |-> userSequenceIdFirstUserSequenceIdForNextcurrentHeartbeatPeriod.value,
         lastExchangeMessageIdSentToParticipant                         |-> lastExchangeMessageIdSentToParticipant.value,
         tradingEngineTimestampLocalHhmmss                              |-> tradingEngineTimestampLocalHhmmss.value ], tradingEngineTimestampLocalHhmmss.rest)

ZeroHeartbeatQuestion ==
    [ userSequenceIdFirstUserSequenceIdForNextcurrentHeartbeatPeriod |-> [i \in 1 .. 8 |-> 0],
      lastExchangeMessageIdSentToParticipant                         |-> [i \in 1 .. 6 |-> 0],
      tradingEngineTimestampLocalHhmmss                              |-> [i \in 1 .. 6 |-> 0] ]

(* Heartbeat Question at zero, then each field in turn at the values it is checked at *)
CheckedHeartbeatQuestion ==
    { ZeroHeartbeatQuestion }
        \cup { [ZeroHeartbeatQuestion EXCEPT !.userSequenceIdFirstUserSequenceIdForNextcurrentHeartbeatPeriod = one] : one \in Sample(8) }
        \cup { [ZeroHeartbeatQuestion EXCEPT !.lastExchangeMessageIdSentToParticipant = one] : one \in Sample(6) }
        \cup { [ZeroHeartbeatQuestion EXCEPT !.tradingEngineTimestampLocalHhmmss = one] : one \in Sample(6) }

(***************************************************************************)
(* Out Of Sequence: 22 bytes                                               *)
(***************************************************************************)

OutOfSequence ==
    [ receivedUserSequenceId          : Sample(8),
      expectedLastUserSequenceId      : Sample(8),
      userMessageTimestampLocalHhmmss : Sample(6) ]

EncodeOutOfSequence(message) ==
    message.receivedUserSequenceId
        \o message.expectedLastUserSequenceId
        \o message.userMessageTimestampLocalHhmmss

DecodeOutOfSequence(bytes) ==
    LET receivedUserSequenceId == ReadBytes(bytes, 8) IN IF ~receivedUserSequenceId.ok THEN Fail ELSE
    LET expectedLastUserSequenceId == ReadBytes(receivedUserSequenceId.rest, 8) IN IF ~expectedLastUserSequenceId.ok THEN Fail ELSE
    LET userMessageTimestampLocalHhmmss == ReadBytes(expectedLastUserSequenceId.rest, 6) IN IF ~userMessageTimestampLocalHhmmss.ok THEN Fail ELSE
    Ok([ receivedUserSequenceId          |-> receivedUserSequenceId.value,
         expectedLastUserSequenceId      |-> expectedLastUserSequenceId.value,
         userMessageTimestampLocalHhmmss |-> userMessageTimestampLocalHhmmss.value ], userMessageTimestampLocalHhmmss.rest)

ZeroOutOfSequence ==
    [ receivedUserSequenceId          |-> [i \in 1 .. 8 |-> 0],
      expectedLastUserSequenceId      |-> [i \in 1 .. 8 |-> 0],
      userMessageTimestampLocalHhmmss |-> [i \in 1 .. 6 |-> 0] ]

(* Out Of Sequence at zero, then each field in turn at the values it is checked at *)
CheckedOutOfSequence ==
    { ZeroOutOfSequence }
        \cup { [ZeroOutOfSequence EXCEPT !.receivedUserSequenceId = one] : one \in Sample(8) }
        \cup { [ZeroOutOfSequence EXCEPT !.expectedLastUserSequenceId = one] : one \in Sample(8) }
        \cup { [ZeroOutOfSequence EXCEPT !.userMessageTimestampLocalHhmmss = one] : one \in Sample(6) }

(***************************************************************************)
(* Technical Error Notice: 218 bytes                                       *)
(***************************************************************************)

TechnicalErrorNotice ==
    [ receivedMessageType                         : Sample(2),
      precedingUserSequenceIdReceivedZeroesIfNone : Sample(8),
      errorCode                                   : Sample(4),
      errorPosition                               : Sample(4),
      errorMessage                                : Sample(100),
      startOfMessageInError                       : Sample(100) ]

EncodeTechnicalErrorNotice(message) ==
    message.receivedMessageType
        \o message.precedingUserSequenceIdReceivedZeroesIfNone
        \o message.errorCode
        \o message.errorPosition
        \o message.errorMessage
        \o message.startOfMessageInError

DecodeTechnicalErrorNotice(bytes) ==
    LET receivedMessageType == ReadBytes(bytes, 2) IN IF ~receivedMessageType.ok THEN Fail ELSE
    LET precedingUserSequenceIdReceivedZeroesIfNone == ReadBytes(receivedMessageType.rest, 8) IN IF ~precedingUserSequenceIdReceivedZeroesIfNone.ok THEN Fail ELSE
    LET errorCode == ReadBytes(precedingUserSequenceIdReceivedZeroesIfNone.rest, 4) IN IF ~errorCode.ok THEN Fail ELSE
    LET errorPosition == ReadBytes(errorCode.rest, 4) IN IF ~errorPosition.ok THEN Fail ELSE
    LET errorMessage == ReadBytes(errorPosition.rest, 100) IN IF ~errorMessage.ok THEN Fail ELSE
    LET startOfMessageInError == ReadBytes(errorMessage.rest, 100) IN IF ~startOfMessageInError.ok THEN Fail ELSE
    Ok([ receivedMessageType                         |-> receivedMessageType.value,
         precedingUserSequenceIdReceivedZeroesIfNone |-> precedingUserSequenceIdReceivedZeroesIfNone.value,
         errorCode                                   |-> errorCode.value,
         errorPosition                               |-> errorPosition.value,
         errorMessage                                |-> errorMessage.value,
         startOfMessageInError                       |-> startOfMessageInError.value ], startOfMessageInError.rest)

ZeroTechnicalErrorNotice ==
    [ receivedMessageType                         |-> [i \in 1 .. 2 |-> 0],
      precedingUserSequenceIdReceivedZeroesIfNone |-> [i \in 1 .. 8 |-> 0],
      errorCode                                   |-> [i \in 1 .. 4 |-> 0],
      errorPosition                               |-> [i \in 1 .. 4 |-> 0],
      errorMessage                                |-> [i \in 1 .. 100 |-> 0],
      startOfMessageInError                       |-> [i \in 1 .. 100 |-> 0] ]

(* Technical Error Notice at zero, then each field in turn at the values it is checked at *)
CheckedTechnicalErrorNotice ==
    { ZeroTechnicalErrorNotice }
        \cup { [ZeroTechnicalErrorNotice EXCEPT !.receivedMessageType = one] : one \in Sample(2) }
        \cup { [ZeroTechnicalErrorNotice EXCEPT !.precedingUserSequenceIdReceivedZeroesIfNone = one] : one \in Sample(8) }
        \cup { [ZeroTechnicalErrorNotice EXCEPT !.errorCode = one] : one \in Sample(4) }
        \cup { [ZeroTechnicalErrorNotice EXCEPT !.errorPosition = one] : one \in Sample(4) }
        \cup { [ZeroTechnicalErrorNotice EXCEPT !.errorMessage = one] : one \in Sample(100) }
        \cup { [ZeroTechnicalErrorNotice EXCEPT !.startOfMessageInError = one] : one \in Sample(100) }

(***************************************************************************)
(* Disconnection Acknowledgement: 12 bytes                                 *)
(***************************************************************************)

DisconnectionAcknowledgement ==
    [ currentSessionId           : Sample(4),
      lastUserSequenceIdReceived : Sample(8) ]

EncodeDisconnectionAcknowledgement(message) ==
    message.currentSessionId
        \o message.lastUserSequenceIdReceived

DecodeDisconnectionAcknowledgement(bytes) ==
    LET currentSessionId == ReadBytes(bytes, 4) IN IF ~currentSessionId.ok THEN Fail ELSE
    LET lastUserSequenceIdReceived == ReadBytes(currentSessionId.rest, 8) IN IF ~lastUserSequenceIdReceived.ok THEN Fail ELSE
    Ok([ currentSessionId           |-> currentSessionId.value,
         lastUserSequenceIdReceived |-> lastUserSequenceIdReceived.value ], lastUserSequenceIdReceived.rest)

ZeroDisconnectionAcknowledgement ==
    [ currentSessionId           |-> [i \in 1 .. 4 |-> 0],
      lastUserSequenceIdReceived |-> [i \in 1 .. 8 |-> 0] ]

(* Disconnection Acknowledgement at zero, then each field in turn at the values it is checked at *)
CheckedDisconnectionAcknowledgement ==
    { ZeroDisconnectionAcknowledgement }
        \cup { [ZeroDisconnectionAcknowledgement EXCEPT !.currentSessionId = one] : one \in Sample(4) }
        \cup { [ZeroDisconnectionAcknowledgement EXCEPT !.lastUserSequenceIdReceived = one] : one \in Sample(8) }

(***************************************************************************)
(* End Of Transmission: 18 bytes                                           *)
(***************************************************************************)

EndOfTransmission ==
    [ endedSessionId                                                                                       : Sample(4),
      lastUserSequenceIdReceivedIfNoBusinessMessageHasBeenReceivedOnThisConnectionThisFieldIsEqualToZeroes : Sample(8),
      tradingEngineTimestampLocalHhmmss                                                                    : Sample(6) ]

EncodeEndOfTransmission(message) ==
    message.endedSessionId
        \o message.lastUserSequenceIdReceivedIfNoBusinessMessageHasBeenReceivedOnThisConnectionThisFieldIsEqualToZeroes
        \o message.tradingEngineTimestampLocalHhmmss

DecodeEndOfTransmission(bytes) ==
    LET endedSessionId == ReadBytes(bytes, 4) IN IF ~endedSessionId.ok THEN Fail ELSE
    LET lastUserSequenceIdReceivedIfNoBusinessMessageHasBeenReceivedOnThisConnectionThisFieldIsEqualToZeroes == ReadBytes(endedSessionId.rest, 8) IN IF ~lastUserSequenceIdReceivedIfNoBusinessMessageHasBeenReceivedOnThisConnectionThisFieldIsEqualToZeroes.ok THEN Fail ELSE
    LET tradingEngineTimestampLocalHhmmss == ReadBytes(lastUserSequenceIdReceivedIfNoBusinessMessageHasBeenReceivedOnThisConnectionThisFieldIsEqualToZeroes.rest, 6) IN IF ~tradingEngineTimestampLocalHhmmss.ok THEN Fail ELSE
    Ok([ endedSessionId                                                                                       |-> endedSessionId.value,
         lastUserSequenceIdReceivedIfNoBusinessMessageHasBeenReceivedOnThisConnectionThisFieldIsEqualToZeroes |-> lastUserSequenceIdReceivedIfNoBusinessMessageHasBeenReceivedOnThisConnectionThisFieldIsEqualToZeroes.value,
         tradingEngineTimestampLocalHhmmss                                                                    |-> tradingEngineTimestampLocalHhmmss.value ], tradingEngineTimestampLocalHhmmss.rest)

ZeroEndOfTransmission ==
    [ endedSessionId                                                                                       |-> [i \in 1 .. 4 |-> 0],
      lastUserSequenceIdReceivedIfNoBusinessMessageHasBeenReceivedOnThisConnectionThisFieldIsEqualToZeroes |-> [i \in 1 .. 8 |-> 0],
      tradingEngineTimestampLocalHhmmss                                                                    |-> [i \in 1 .. 6 |-> 0] ]

(* End Of Transmission at zero, then each field in turn at the values it is checked at *)
CheckedEndOfTransmission ==
    { ZeroEndOfTransmission }
        \cup { [ZeroEndOfTransmission EXCEPT !.endedSessionId = one] : one \in Sample(4) }
        \cup { [ZeroEndOfTransmission EXCEPT !.lastUserSequenceIdReceivedIfNoBusinessMessageHasBeenReceivedOnThisConnectionThisFieldIsEqualToZeroes = one] : one \in Sample(8) }
        \cup { [ZeroEndOfTransmission EXCEPT !.tradingEngineTimestampLocalHhmmss = one] : one \in Sample(6) }

(***************************************************************************)
(* Outgoing Messages Header: 22 bytes                                      *)
(***************************************************************************)

OutgoingMessagesHeader ==
    [ tradingEngineTimestampLocalHhmmss : Sample(6),
      userSequenceId                    : Sample(8),
      exchangeMessageId                 : Sample(6),
      gapSequenceId                     : Sample(2) ]

EncodeOutgoingMessagesHeader(message) ==
    message.tradingEngineTimestampLocalHhmmss
        \o message.userSequenceId
        \o message.exchangeMessageId
        \o message.gapSequenceId

DecodeOutgoingMessagesHeader(bytes) ==
    LET tradingEngineTimestampLocalHhmmss == ReadBytes(bytes, 6) IN IF ~tradingEngineTimestampLocalHhmmss.ok THEN Fail ELSE
    LET userSequenceId == ReadBytes(tradingEngineTimestampLocalHhmmss.rest, 8) IN IF ~userSequenceId.ok THEN Fail ELSE
    LET exchangeMessageId == ReadBytes(userSequenceId.rest, 6) IN IF ~exchangeMessageId.ok THEN Fail ELSE
    LET gapSequenceId == ReadBytes(exchangeMessageId.rest, 2) IN IF ~gapSequenceId.ok THEN Fail ELSE
    Ok([ tradingEngineTimestampLocalHhmmss |-> tradingEngineTimestampLocalHhmmss.value,
         userSequenceId                    |-> userSequenceId.value,
         exchangeMessageId                 |-> exchangeMessageId.value,
         gapSequenceId                     |-> gapSequenceId.value ], gapSequenceId.rest)

ZeroOutgoingMessagesHeader ==
    [ tradingEngineTimestampLocalHhmmss |-> [i \in 1 .. 6 |-> 0],
      userSequenceId                    |-> [i \in 1 .. 8 |-> 0],
      exchangeMessageId                 |-> [i \in 1 .. 6 |-> 0],
      gapSequenceId                     |-> [i \in 1 .. 2 |-> 0] ]

(* Outgoing Messages Header at zero, then each field in turn at the values it is checked at *)
CheckedOutgoingMessagesHeader ==
    { ZeroOutgoingMessagesHeader }
        \cup { [ZeroOutgoingMessagesHeader EXCEPT !.tradingEngineTimestampLocalHhmmss = one] : one \in Sample(6) }
        \cup { [ZeroOutgoingMessagesHeader EXCEPT !.userSequenceId = one] : one \in Sample(8) }
        \cup { [ZeroOutgoingMessagesHeader EXCEPT !.exchangeMessageId = one] : one \in Sample(6) }
        \cup { [ZeroOutgoingMessagesHeader EXCEPT !.gapSequenceId = one] : one \in Sample(2) }

(***************************************************************************)
(* Clearing Data: 20 bytes                                                 *)
(***************************************************************************)

ClearingData ==
    [ clearingInstruction : Sample(12),
      accountType         : Sample(1),
      openClose           : Sample(1),
      hedgeSpec           : Sample(1),
      filler5             : Sample(5) ]

EncodeClearingData(message) ==
    message.clearingInstruction
        \o message.accountType
        \o message.openClose
        \o message.hedgeSpec
        \o message.filler5

DecodeClearingData(bytes) ==
    LET clearingInstruction == ReadBytes(bytes, 12) IN IF ~clearingInstruction.ok THEN Fail ELSE
    LET accountType == ReadBytes(clearingInstruction.rest, 1) IN IF ~accountType.ok THEN Fail ELSE
    LET openClose == ReadBytes(accountType.rest, 1) IN IF ~openClose.ok THEN Fail ELSE
    LET hedgeSpec == ReadBytes(openClose.rest, 1) IN IF ~hedgeSpec.ok THEN Fail ELSE
    LET filler5 == ReadBytes(hedgeSpec.rest, 5) IN IF ~filler5.ok THEN Fail ELSE
    Ok([ clearingInstruction |-> clearingInstruction.value,
         accountType         |-> accountType.value,
         openClose           |-> openClose.value,
         hedgeSpec           |-> hedgeSpec.value,
         filler5             |-> filler5.value ], filler5.rest)

ZeroClearingData ==
    [ clearingInstruction |-> [i \in 1 .. 12 |-> 0],
      accountType         |-> [i \in 1 .. 1 |-> 0],
      openClose           |-> [i \in 1 .. 1 |-> 0],
      hedgeSpec           |-> [i \in 1 .. 1 |-> 0],
      filler5             |-> [i \in 1 .. 5 |-> 0] ]

(* Clearing Data at zero, then each field in turn at the values it is checked at *)
CheckedClearingData ==
    { ZeroClearingData }
        \cup { [ZeroClearingData EXCEPT !.clearingInstruction = one] : one \in Sample(12) }
        \cup { [ZeroClearingData EXCEPT !.accountType = one] : one \in Sample(1) }
        \cup { [ZeroClearingData EXCEPT !.openClose = one] : one \in Sample(1) }
        \cup { [ZeroClearingData EXCEPT !.hedgeSpec = one] : one \in Sample(1) }
        \cup { [ZeroClearingData EXCEPT !.filler5 = one] : one \in Sample(5) }

(***************************************************************************)
(* Owner Data: 50 bytes                                                    *)
(***************************************************************************)

OwnerData ==
    [ memo : Sample(50) ]

EncodeOwnerData(message) ==
    message.memo

DecodeOwnerData(bytes) ==
    LET memo == ReadBytes(bytes, 50) IN IF ~memo.ok THEN Fail ELSE
    Ok([ memo |-> memo.value ], memo.rest)

ZeroOwnerData ==
    [ memo |-> [i \in 1 .. 50 |-> 0] ]

(* Owner Data at zero, then each field in turn at the values it is checked at *)
CheckedOwnerData ==
    { ZeroOwnerData }
        \cup { [ZeroOwnerData EXCEPT !.memo = one] : one \in Sample(50) }

(***************************************************************************)
(* Order Reply: 134 bytes                                                  *)
(***************************************************************************)

OrderReply ==
    [ outgoingMessagesHeader : OutgoingMessagesHeader,
      group                  : Sample(2),
      instrument             : Sample(4),
      traderId               : Sample(8),
      orderId                : Sample(8),
      status                 : Sample(1),
      verbSide               : Sample(1),
      quantityRemaining      : Sample(8),
      assignedPrice          : Sample(10),
      clearingData           : ClearingData,
      ownerData              : OwnerData ]

EncodeOrderReply(message) ==
    EncodeOutgoingMessagesHeader(message.outgoingMessagesHeader)
        \o message.group
        \o message.instrument
        \o message.traderId
        \o message.orderId
        \o message.status
        \o message.verbSide
        \o message.quantityRemaining
        \o message.assignedPrice
        \o EncodeClearingData(message.clearingData)
        \o EncodeOwnerData(message.ownerData)

DecodeOrderReply(bytes) ==
    LET outgoingMessagesHeader == DecodeOutgoingMessagesHeader(bytes) IN IF ~outgoingMessagesHeader.ok THEN Fail ELSE
    LET group == ReadBytes(outgoingMessagesHeader.rest, 2) IN IF ~group.ok THEN Fail ELSE
    LET instrument == ReadBytes(group.rest, 4) IN IF ~instrument.ok THEN Fail ELSE
    LET traderId == ReadBytes(instrument.rest, 8) IN IF ~traderId.ok THEN Fail ELSE
    LET orderId == ReadBytes(traderId.rest, 8) IN IF ~orderId.ok THEN Fail ELSE
    LET status == ReadBytes(orderId.rest, 1) IN IF ~status.ok THEN Fail ELSE
    LET verbSide == ReadBytes(status.rest, 1) IN IF ~verbSide.ok THEN Fail ELSE
    LET quantityRemaining == ReadBytes(verbSide.rest, 8) IN IF ~quantityRemaining.ok THEN Fail ELSE
    LET assignedPrice == ReadBytes(quantityRemaining.rest, 10) IN IF ~assignedPrice.ok THEN Fail ELSE
    LET clearingData == DecodeClearingData(assignedPrice.rest) IN IF ~clearingData.ok THEN Fail ELSE
    LET ownerData == DecodeOwnerData(clearingData.rest) IN IF ~ownerData.ok THEN Fail ELSE
    Ok([ outgoingMessagesHeader |-> outgoingMessagesHeader.value,
         group                  |-> group.value,
         instrument             |-> instrument.value,
         traderId               |-> traderId.value,
         orderId                |-> orderId.value,
         status                 |-> status.value,
         verbSide               |-> verbSide.value,
         quantityRemaining      |-> quantityRemaining.value,
         assignedPrice          |-> assignedPrice.value,
         clearingData           |-> clearingData.value,
         ownerData              |-> ownerData.value ], ownerData.rest)

ZeroOrderReply ==
    [ outgoingMessagesHeader |-> ZeroOutgoingMessagesHeader,
      group                  |-> [i \in 1 .. 2 |-> 0],
      instrument             |-> [i \in 1 .. 4 |-> 0],
      traderId               |-> [i \in 1 .. 8 |-> 0],
      orderId                |-> [i \in 1 .. 8 |-> 0],
      status                 |-> [i \in 1 .. 1 |-> 0],
      verbSide               |-> [i \in 1 .. 1 |-> 0],
      quantityRemaining      |-> [i \in 1 .. 8 |-> 0],
      assignedPrice          |-> [i \in 1 .. 10 |-> 0],
      clearingData           |-> ZeroClearingData,
      ownerData              |-> ZeroOwnerData ]

(* Order Reply at zero, then each field in turn at the values it is checked at *)
CheckedOrderReply ==
    { ZeroOrderReply }
        \cup { [ZeroOrderReply EXCEPT !.outgoingMessagesHeader = one] : one \in CheckedOutgoingMessagesHeader }
        \cup { [ZeroOrderReply EXCEPT !.group = one] : one \in Sample(2) }
        \cup { [ZeroOrderReply EXCEPT !.instrument = one] : one \in Sample(4) }
        \cup { [ZeroOrderReply EXCEPT !.traderId = one] : one \in Sample(8) }
        \cup { [ZeroOrderReply EXCEPT !.orderId = one] : one \in Sample(8) }
        \cup { [ZeroOrderReply EXCEPT !.status = one] : one \in Sample(1) }
        \cup { [ZeroOrderReply EXCEPT !.verbSide = one] : one \in Sample(1) }
        \cup { [ZeroOrderReply EXCEPT !.quantityRemaining = one] : one \in Sample(8) }
        \cup { [ZeroOrderReply EXCEPT !.assignedPrice = one] : one \in Sample(10) }
        \cup { [ZeroOrderReply EXCEPT !.clearingData = one] : one \in CheckedClearingData }
        \cup { [ZeroOrderReply EXCEPT !.ownerData = one] : one \in CheckedOwnerData }

(***************************************************************************)
(* Outgoing Messages Header: 22 bytes                                      *)
(***************************************************************************)

OutgoingMessagesHeader2 ==
    [ tradingEngineTimestampLocalHhmmss : Sample(6),
      userSequenceId                    : Sample(8),
      exchangeMessageId                 : Sample(6),
      gapSequenceId                     : Sample(2) ]

EncodeOutgoingMessagesHeader2(message) ==
    message.tradingEngineTimestampLocalHhmmss
        \o message.userSequenceId
        \o message.exchangeMessageId
        \o message.gapSequenceId

DecodeOutgoingMessagesHeader2(bytes) ==
    LET tradingEngineTimestampLocalHhmmss == ReadBytes(bytes, 6) IN IF ~tradingEngineTimestampLocalHhmmss.ok THEN Fail ELSE
    LET userSequenceId == ReadBytes(tradingEngineTimestampLocalHhmmss.rest, 8) IN IF ~userSequenceId.ok THEN Fail ELSE
    LET exchangeMessageId == ReadBytes(userSequenceId.rest, 6) IN IF ~exchangeMessageId.ok THEN Fail ELSE
    LET gapSequenceId == ReadBytes(exchangeMessageId.rest, 2) IN IF ~gapSequenceId.ok THEN Fail ELSE
    Ok([ tradingEngineTimestampLocalHhmmss |-> tradingEngineTimestampLocalHhmmss.value,
         userSequenceId                    |-> userSequenceId.value,
         exchangeMessageId                 |-> exchangeMessageId.value,
         gapSequenceId                     |-> gapSequenceId.value ], gapSequenceId.rest)

ZeroOutgoingMessagesHeader2 ==
    [ tradingEngineTimestampLocalHhmmss |-> [i \in 1 .. 6 |-> 0],
      userSequenceId                    |-> [i \in 1 .. 8 |-> 0],
      exchangeMessageId                 |-> [i \in 1 .. 6 |-> 0],
      gapSequenceId                     |-> [i \in 1 .. 2 |-> 0] ]

(* Outgoing Messages Header at zero, then each field in turn at the values it is checked at *)
CheckedOutgoingMessagesHeader2 ==
    { ZeroOutgoingMessagesHeader2 }
        \cup { [ZeroOutgoingMessagesHeader2 EXCEPT !.tradingEngineTimestampLocalHhmmss = one] : one \in Sample(6) }
        \cup { [ZeroOutgoingMessagesHeader2 EXCEPT !.userSequenceId = one] : one \in Sample(8) }
        \cup { [ZeroOutgoingMessagesHeader2 EXCEPT !.exchangeMessageId = one] : one \in Sample(6) }
        \cup { [ZeroOutgoingMessagesHeader2 EXCEPT !.gapSequenceId = one] : one \in Sample(2) }

(***************************************************************************)
(* Error Notice: 126 bytes                                                 *)
(***************************************************************************)

ErrorNotice ==
    [ outgoingMessagesHeader : OutgoingMessagesHeader2,
      errorCode              : Sample(4),
      errorDescription       : Sample(100) ]

EncodeErrorNotice(message) ==
    EncodeOutgoingMessagesHeader2(message.outgoingMessagesHeader)
        \o message.errorCode
        \o message.errorDescription

DecodeErrorNotice(bytes) ==
    LET outgoingMessagesHeader == DecodeOutgoingMessagesHeader2(bytes) IN IF ~outgoingMessagesHeader.ok THEN Fail ELSE
    LET errorCode == ReadBytes(outgoingMessagesHeader.rest, 4) IN IF ~errorCode.ok THEN Fail ELSE
    LET errorDescription == ReadBytes(errorCode.rest, 100) IN IF ~errorDescription.ok THEN Fail ELSE
    Ok([ outgoingMessagesHeader |-> outgoingMessagesHeader.value,
         errorCode              |-> errorCode.value,
         errorDescription       |-> errorDescription.value ], errorDescription.rest)

ZeroErrorNotice ==
    [ outgoingMessagesHeader |-> ZeroOutgoingMessagesHeader2,
      errorCode              |-> [i \in 1 .. 4 |-> 0],
      errorDescription       |-> [i \in 1 .. 100 |-> 0] ]

(* Error Notice at zero, then each field in turn at the values it is checked at *)
CheckedErrorNotice ==
    { ZeroErrorNotice }
        \cup { [ZeroErrorNotice EXCEPT !.outgoingMessagesHeader = one] : one \in CheckedOutgoingMessagesHeader2 }
        \cup { [ZeroErrorNotice EXCEPT !.errorCode = one] : one \in Sample(4) }
        \cup { [ZeroErrorNotice EXCEPT !.errorDescription = one] : one \in Sample(100) }

(***************************************************************************)
(* Outgoing Messages Header: 22 bytes                                      *)
(***************************************************************************)

OutgoingMessagesHeader3 ==
    [ tradingEngineTimestampLocalHhmmss : Sample(6),
      userSequenceId                    : Sample(8),
      exchangeMessageId                 : Sample(6),
      gapSequenceId                     : Sample(2) ]

EncodeOutgoingMessagesHeader3(message) ==
    message.tradingEngineTimestampLocalHhmmss
        \o message.userSequenceId
        \o message.exchangeMessageId
        \o message.gapSequenceId

DecodeOutgoingMessagesHeader3(bytes) ==
    LET tradingEngineTimestampLocalHhmmss == ReadBytes(bytes, 6) IN IF ~tradingEngineTimestampLocalHhmmss.ok THEN Fail ELSE
    LET userSequenceId == ReadBytes(tradingEngineTimestampLocalHhmmss.rest, 8) IN IF ~userSequenceId.ok THEN Fail ELSE
    LET exchangeMessageId == ReadBytes(userSequenceId.rest, 6) IN IF ~exchangeMessageId.ok THEN Fail ELSE
    LET gapSequenceId == ReadBytes(exchangeMessageId.rest, 2) IN IF ~gapSequenceId.ok THEN Fail ELSE
    Ok([ tradingEngineTimestampLocalHhmmss |-> tradingEngineTimestampLocalHhmmss.value,
         userSequenceId                    |-> userSequenceId.value,
         exchangeMessageId                 |-> exchangeMessageId.value,
         gapSequenceId                     |-> gapSequenceId.value ], gapSequenceId.rest)

ZeroOutgoingMessagesHeader3 ==
    [ tradingEngineTimestampLocalHhmmss |-> [i \in 1 .. 6 |-> 0],
      userSequenceId                    |-> [i \in 1 .. 8 |-> 0],
      exchangeMessageId                 |-> [i \in 1 .. 6 |-> 0],
      gapSequenceId                     |-> [i \in 1 .. 2 |-> 0] ]

(* Outgoing Messages Header at zero, then each field in turn at the values it is checked at *)
CheckedOutgoingMessagesHeader3 ==
    { ZeroOutgoingMessagesHeader3 }
        \cup { [ZeroOutgoingMessagesHeader3 EXCEPT !.tradingEngineTimestampLocalHhmmss = one] : one \in Sample(6) }
        \cup { [ZeroOutgoingMessagesHeader3 EXCEPT !.userSequenceId = one] : one \in Sample(8) }
        \cup { [ZeroOutgoingMessagesHeader3 EXCEPT !.exchangeMessageId = one] : one \in Sample(6) }
        \cup { [ZeroOutgoingMessagesHeader3 EXCEPT !.gapSequenceId = one] : one \in Sample(2) }

(***************************************************************************)
(* Bulk Quote Data Acknowledgement: 40 bytes                               *)
(***************************************************************************)

BulkQuoteDataAcknowledgement ==
    [ outgoingMessagesHeader                   : OutgoingMessagesHeader3,
      group                                    : Sample(2),
      traderId                                 : Sample(8),
      quoteIdIdentifiesTradersQuoteOnThisGroup : Sample(8) ]

EncodeBulkQuoteDataAcknowledgement(message) ==
    EncodeOutgoingMessagesHeader3(message.outgoingMessagesHeader)
        \o message.group
        \o message.traderId
        \o message.quoteIdIdentifiesTradersQuoteOnThisGroup

DecodeBulkQuoteDataAcknowledgement(bytes) ==
    LET outgoingMessagesHeader == DecodeOutgoingMessagesHeader3(bytes) IN IF ~outgoingMessagesHeader.ok THEN Fail ELSE
    LET group == ReadBytes(outgoingMessagesHeader.rest, 2) IN IF ~group.ok THEN Fail ELSE
    LET traderId == ReadBytes(group.rest, 8) IN IF ~traderId.ok THEN Fail ELSE
    LET quoteIdIdentifiesTradersQuoteOnThisGroup == ReadBytes(traderId.rest, 8) IN IF ~quoteIdIdentifiesTradersQuoteOnThisGroup.ok THEN Fail ELSE
    Ok([ outgoingMessagesHeader                   |-> outgoingMessagesHeader.value,
         group                                    |-> group.value,
         traderId                                 |-> traderId.value,
         quoteIdIdentifiesTradersQuoteOnThisGroup |-> quoteIdIdentifiesTradersQuoteOnThisGroup.value ], quoteIdIdentifiesTradersQuoteOnThisGroup.rest)

ZeroBulkQuoteDataAcknowledgement ==
    [ outgoingMessagesHeader                   |-> ZeroOutgoingMessagesHeader3,
      group                                    |-> [i \in 1 .. 2 |-> 0],
      traderId                                 |-> [i \in 1 .. 8 |-> 0],
      quoteIdIdentifiesTradersQuoteOnThisGroup |-> [i \in 1 .. 8 |-> 0] ]

(* Bulk Quote Data Acknowledgement at zero, then each field in turn at the values it is checked at *)
CheckedBulkQuoteDataAcknowledgement ==
    { ZeroBulkQuoteDataAcknowledgement }
        \cup { [ZeroBulkQuoteDataAcknowledgement EXCEPT !.outgoingMessagesHeader = one] : one \in CheckedOutgoingMessagesHeader3 }
        \cup { [ZeroBulkQuoteDataAcknowledgement EXCEPT !.group = one] : one \in Sample(2) }
        \cup { [ZeroBulkQuoteDataAcknowledgement EXCEPT !.traderId = one] : one \in Sample(8) }
        \cup { [ZeroBulkQuoteDataAcknowledgement EXCEPT !.quoteIdIdentifiesTradersQuoteOnThisGroup = one] : one \in Sample(8) }

(***************************************************************************)
(* Outgoing Messages Header: 22 bytes                                      *)
(***************************************************************************)

OutgoingMessagesHeader4 ==
    [ tradingEngineTimestampLocalHhmmss : Sample(6),
      userSequenceId                    : Sample(8),
      exchangeMessageId                 : Sample(6),
      gapSequenceId                     : Sample(2) ]

EncodeOutgoingMessagesHeader4(message) ==
    message.tradingEngineTimestampLocalHhmmss
        \o message.userSequenceId
        \o message.exchangeMessageId
        \o message.gapSequenceId

DecodeOutgoingMessagesHeader4(bytes) ==
    LET tradingEngineTimestampLocalHhmmss == ReadBytes(bytes, 6) IN IF ~tradingEngineTimestampLocalHhmmss.ok THEN Fail ELSE
    LET userSequenceId == ReadBytes(tradingEngineTimestampLocalHhmmss.rest, 8) IN IF ~userSequenceId.ok THEN Fail ELSE
    LET exchangeMessageId == ReadBytes(userSequenceId.rest, 6) IN IF ~exchangeMessageId.ok THEN Fail ELSE
    LET gapSequenceId == ReadBytes(exchangeMessageId.rest, 2) IN IF ~gapSequenceId.ok THEN Fail ELSE
    Ok([ tradingEngineTimestampLocalHhmmss |-> tradingEngineTimestampLocalHhmmss.value,
         userSequenceId                    |-> userSequenceId.value,
         exchangeMessageId                 |-> exchangeMessageId.value,
         gapSequenceId                     |-> gapSequenceId.value ], gapSequenceId.rest)

ZeroOutgoingMessagesHeader4 ==
    [ tradingEngineTimestampLocalHhmmss |-> [i \in 1 .. 6 |-> 0],
      userSequenceId                    |-> [i \in 1 .. 8 |-> 0],
      exchangeMessageId                 |-> [i \in 1 .. 6 |-> 0],
      gapSequenceId                     |-> [i \in 1 .. 2 |-> 0] ]

(* Outgoing Messages Header at zero, then each field in turn at the values it is checked at *)
CheckedOutgoingMessagesHeader4 ==
    { ZeroOutgoingMessagesHeader4 }
        \cup { [ZeroOutgoingMessagesHeader4 EXCEPT !.tradingEngineTimestampLocalHhmmss = one] : one \in Sample(6) }
        \cup { [ZeroOutgoingMessagesHeader4 EXCEPT !.userSequenceId = one] : one \in Sample(8) }
        \cup { [ZeroOutgoingMessagesHeader4 EXCEPT !.exchangeMessageId = one] : one \in Sample(6) }
        \cup { [ZeroOutgoingMessagesHeader4 EXCEPT !.gapSequenceId = one] : one \in Sample(2) }

(***************************************************************************)
(* Clearing Data: 20 bytes                                                 *)
(***************************************************************************)

ClearingData2 ==
    [ clearingInstruction : Sample(12),
      accountType         : Sample(1),
      openClose           : Sample(1),
      hedgeSpec           : Sample(1),
      filler5             : Sample(5) ]

EncodeClearingData2(message) ==
    message.clearingInstruction
        \o message.accountType
        \o message.openClose
        \o message.hedgeSpec
        \o message.filler5

DecodeClearingData2(bytes) ==
    LET clearingInstruction == ReadBytes(bytes, 12) IN IF ~clearingInstruction.ok THEN Fail ELSE
    LET accountType == ReadBytes(clearingInstruction.rest, 1) IN IF ~accountType.ok THEN Fail ELSE
    LET openClose == ReadBytes(accountType.rest, 1) IN IF ~openClose.ok THEN Fail ELSE
    LET hedgeSpec == ReadBytes(openClose.rest, 1) IN IF ~hedgeSpec.ok THEN Fail ELSE
    LET filler5 == ReadBytes(hedgeSpec.rest, 5) IN IF ~filler5.ok THEN Fail ELSE
    Ok([ clearingInstruction |-> clearingInstruction.value,
         accountType         |-> accountType.value,
         openClose           |-> openClose.value,
         hedgeSpec           |-> hedgeSpec.value,
         filler5             |-> filler5.value ], filler5.rest)

ZeroClearingData2 ==
    [ clearingInstruction |-> [i \in 1 .. 12 |-> 0],
      accountType         |-> [i \in 1 .. 1 |-> 0],
      openClose           |-> [i \in 1 .. 1 |-> 0],
      hedgeSpec           |-> [i \in 1 .. 1 |-> 0],
      filler5             |-> [i \in 1 .. 5 |-> 0] ]

(* Clearing Data at zero, then each field in turn at the values it is checked at *)
CheckedClearingData2 ==
    { ZeroClearingData2 }
        \cup { [ZeroClearingData2 EXCEPT !.clearingInstruction = one] : one \in Sample(12) }
        \cup { [ZeroClearingData2 EXCEPT !.accountType = one] : one \in Sample(1) }
        \cup { [ZeroClearingData2 EXCEPT !.openClose = one] : one \in Sample(1) }
        \cup { [ZeroClearingData2 EXCEPT !.hedgeSpec = one] : one \in Sample(1) }
        \cup { [ZeroClearingData2 EXCEPT !.filler5 = one] : one \in Sample(5) }

(***************************************************************************)
(* Owner Data: 50 bytes                                                    *)
(***************************************************************************)

OwnerData2 ==
    [ memo : Sample(50) ]

EncodeOwnerData2(message) ==
    message.memo

DecodeOwnerData2(bytes) ==
    LET memo == ReadBytes(bytes, 50) IN IF ~memo.ok THEN Fail ELSE
    Ok([ memo |-> memo.value ], memo.rest)

ZeroOwnerData2 ==
    [ memo |-> [i \in 1 .. 50 |-> 0] ]

(* Owner Data at zero, then each field in turn at the values it is checked at *)
CheckedOwnerData2 ==
    { ZeroOwnerData2 }
        \cup { [ZeroOwnerData2 EXCEPT !.memo = one] : one \in Sample(50) }

(***************************************************************************)
(* Order Acknowledgement: 148 bytes                                        *)
(***************************************************************************)

OrderAcknowledgement ==
    [ outgoingMessagesHeader : OutgoingMessagesHeader4,
      group                  : Sample(2),
      instrument             : Sample(4),
      traderId               : Sample(8),
      orderId                : Sample(8),
      status                 : Sample(1),
      verbSide               : Sample(1),
      quantity               : Sample(8),
      assignedPrice          : Sample(10),
      clearingData           : ClearingData2,
      ownerData              : OwnerData2,
      originalOrderId        : Sample(8),
      filler6                : Sample(6) ]

EncodeOrderAcknowledgement(message) ==
    EncodeOutgoingMessagesHeader4(message.outgoingMessagesHeader)
        \o message.group
        \o message.instrument
        \o message.traderId
        \o message.orderId
        \o message.status
        \o message.verbSide
        \o message.quantity
        \o message.assignedPrice
        \o EncodeClearingData2(message.clearingData)
        \o EncodeOwnerData2(message.ownerData)
        \o message.originalOrderId
        \o message.filler6

DecodeOrderAcknowledgement(bytes) ==
    LET outgoingMessagesHeader == DecodeOutgoingMessagesHeader4(bytes) IN IF ~outgoingMessagesHeader.ok THEN Fail ELSE
    LET group == ReadBytes(outgoingMessagesHeader.rest, 2) IN IF ~group.ok THEN Fail ELSE
    LET instrument == ReadBytes(group.rest, 4) IN IF ~instrument.ok THEN Fail ELSE
    LET traderId == ReadBytes(instrument.rest, 8) IN IF ~traderId.ok THEN Fail ELSE
    LET orderId == ReadBytes(traderId.rest, 8) IN IF ~orderId.ok THEN Fail ELSE
    LET status == ReadBytes(orderId.rest, 1) IN IF ~status.ok THEN Fail ELSE
    LET verbSide == ReadBytes(status.rest, 1) IN IF ~verbSide.ok THEN Fail ELSE
    LET quantity == ReadBytes(verbSide.rest, 8) IN IF ~quantity.ok THEN Fail ELSE
    LET assignedPrice == ReadBytes(quantity.rest, 10) IN IF ~assignedPrice.ok THEN Fail ELSE
    LET clearingData == DecodeClearingData2(assignedPrice.rest) IN IF ~clearingData.ok THEN Fail ELSE
    LET ownerData == DecodeOwnerData2(clearingData.rest) IN IF ~ownerData.ok THEN Fail ELSE
    LET originalOrderId == ReadBytes(ownerData.rest, 8) IN IF ~originalOrderId.ok THEN Fail ELSE
    LET filler6 == ReadBytes(originalOrderId.rest, 6) IN IF ~filler6.ok THEN Fail ELSE
    Ok([ outgoingMessagesHeader |-> outgoingMessagesHeader.value,
         group                  |-> group.value,
         instrument             |-> instrument.value,
         traderId               |-> traderId.value,
         orderId                |-> orderId.value,
         status                 |-> status.value,
         verbSide               |-> verbSide.value,
         quantity               |-> quantity.value,
         assignedPrice          |-> assignedPrice.value,
         clearingData           |-> clearingData.value,
         ownerData              |-> ownerData.value,
         originalOrderId        |-> originalOrderId.value,
         filler6                |-> filler6.value ], filler6.rest)

ZeroOrderAcknowledgement ==
    [ outgoingMessagesHeader |-> ZeroOutgoingMessagesHeader4,
      group                  |-> [i \in 1 .. 2 |-> 0],
      instrument             |-> [i \in 1 .. 4 |-> 0],
      traderId               |-> [i \in 1 .. 8 |-> 0],
      orderId                |-> [i \in 1 .. 8 |-> 0],
      status                 |-> [i \in 1 .. 1 |-> 0],
      verbSide               |-> [i \in 1 .. 1 |-> 0],
      quantity               |-> [i \in 1 .. 8 |-> 0],
      assignedPrice          |-> [i \in 1 .. 10 |-> 0],
      clearingData           |-> ZeroClearingData2,
      ownerData              |-> ZeroOwnerData2,
      originalOrderId        |-> [i \in 1 .. 8 |-> 0],
      filler6                |-> [i \in 1 .. 6 |-> 0] ]

(* Order Acknowledgement at zero, then each field in turn at the values it is checked at *)
CheckedOrderAcknowledgement ==
    { ZeroOrderAcknowledgement }
        \cup { [ZeroOrderAcknowledgement EXCEPT !.outgoingMessagesHeader = one] : one \in CheckedOutgoingMessagesHeader4 }
        \cup { [ZeroOrderAcknowledgement EXCEPT !.group = one] : one \in Sample(2) }
        \cup { [ZeroOrderAcknowledgement EXCEPT !.instrument = one] : one \in Sample(4) }
        \cup { [ZeroOrderAcknowledgement EXCEPT !.traderId = one] : one \in Sample(8) }
        \cup { [ZeroOrderAcknowledgement EXCEPT !.orderId = one] : one \in Sample(8) }
        \cup { [ZeroOrderAcknowledgement EXCEPT !.status = one] : one \in Sample(1) }
        \cup { [ZeroOrderAcknowledgement EXCEPT !.verbSide = one] : one \in Sample(1) }
        \cup { [ZeroOrderAcknowledgement EXCEPT !.quantity = one] : one \in Sample(8) }
        \cup { [ZeroOrderAcknowledgement EXCEPT !.assignedPrice = one] : one \in Sample(10) }
        \cup { [ZeroOrderAcknowledgement EXCEPT !.clearingData = one] : one \in CheckedClearingData2 }
        \cup { [ZeroOrderAcknowledgement EXCEPT !.ownerData = one] : one \in CheckedOwnerData2 }
        \cup { [ZeroOrderAcknowledgement EXCEPT !.originalOrderId = one] : one \in Sample(8) }
        \cup { [ZeroOrderAcknowledgement EXCEPT !.filler6 = one] : one \in Sample(6) }

(***************************************************************************)
(* Outgoing Messages Header: 22 bytes                                      *)
(***************************************************************************)

OutgoingMessagesHeader5 ==
    [ tradingEngineTimestampLocalHhmmss : Sample(6),
      userSequenceId                    : Sample(8),
      exchangeMessageId                 : Sample(6),
      gapSequenceId                     : Sample(2) ]

EncodeOutgoingMessagesHeader5(message) ==
    message.tradingEngineTimestampLocalHhmmss
        \o message.userSequenceId
        \o message.exchangeMessageId
        \o message.gapSequenceId

DecodeOutgoingMessagesHeader5(bytes) ==
    LET tradingEngineTimestampLocalHhmmss == ReadBytes(bytes, 6) IN IF ~tradingEngineTimestampLocalHhmmss.ok THEN Fail ELSE
    LET userSequenceId == ReadBytes(tradingEngineTimestampLocalHhmmss.rest, 8) IN IF ~userSequenceId.ok THEN Fail ELSE
    LET exchangeMessageId == ReadBytes(userSequenceId.rest, 6) IN IF ~exchangeMessageId.ok THEN Fail ELSE
    LET gapSequenceId == ReadBytes(exchangeMessageId.rest, 2) IN IF ~gapSequenceId.ok THEN Fail ELSE
    Ok([ tradingEngineTimestampLocalHhmmss |-> tradingEngineTimestampLocalHhmmss.value,
         userSequenceId                    |-> userSequenceId.value,
         exchangeMessageId                 |-> exchangeMessageId.value,
         gapSequenceId                     |-> gapSequenceId.value ], gapSequenceId.rest)

ZeroOutgoingMessagesHeader5 ==
    [ tradingEngineTimestampLocalHhmmss |-> [i \in 1 .. 6 |-> 0],
      userSequenceId                    |-> [i \in 1 .. 8 |-> 0],
      exchangeMessageId                 |-> [i \in 1 .. 6 |-> 0],
      gapSequenceId                     |-> [i \in 1 .. 2 |-> 0] ]

(* Outgoing Messages Header at zero, then each field in turn at the values it is checked at *)
CheckedOutgoingMessagesHeader5 ==
    { ZeroOutgoingMessagesHeader5 }
        \cup { [ZeroOutgoingMessagesHeader5 EXCEPT !.tradingEngineTimestampLocalHhmmss = one] : one \in Sample(6) }
        \cup { [ZeroOutgoingMessagesHeader5 EXCEPT !.userSequenceId = one] : one \in Sample(8) }
        \cup { [ZeroOutgoingMessagesHeader5 EXCEPT !.exchangeMessageId = one] : one \in Sample(6) }
        \cup { [ZeroOutgoingMessagesHeader5 EXCEPT !.gapSequenceId = one] : one \in Sample(2) }

(***************************************************************************)
(* Global Cancellation Confirmation: 33 bytes                              *)
(***************************************************************************)

GlobalCancellationConfirmation ==
    [ outgoingMessagesHeader                         : OutgoingMessagesHeader5,
      group                                          : Sample(2),
      traderId                                       : Sample(8),
      typeOfCancellationOnlyQQuotesOnlyCanBeReturned : Sample(1) ]

EncodeGlobalCancellationConfirmation(message) ==
    EncodeOutgoingMessagesHeader5(message.outgoingMessagesHeader)
        \o message.group
        \o message.traderId
        \o message.typeOfCancellationOnlyQQuotesOnlyCanBeReturned

DecodeGlobalCancellationConfirmation(bytes) ==
    LET outgoingMessagesHeader == DecodeOutgoingMessagesHeader5(bytes) IN IF ~outgoingMessagesHeader.ok THEN Fail ELSE
    LET group == ReadBytes(outgoingMessagesHeader.rest, 2) IN IF ~group.ok THEN Fail ELSE
    LET traderId == ReadBytes(group.rest, 8) IN IF ~traderId.ok THEN Fail ELSE
    LET typeOfCancellationOnlyQQuotesOnlyCanBeReturned == ReadBytes(traderId.rest, 1) IN IF ~typeOfCancellationOnlyQQuotesOnlyCanBeReturned.ok THEN Fail ELSE
    Ok([ outgoingMessagesHeader                         |-> outgoingMessagesHeader.value,
         group                                          |-> group.value,
         traderId                                       |-> traderId.value,
         typeOfCancellationOnlyQQuotesOnlyCanBeReturned |-> typeOfCancellationOnlyQQuotesOnlyCanBeReturned.value ], typeOfCancellationOnlyQQuotesOnlyCanBeReturned.rest)

ZeroGlobalCancellationConfirmation ==
    [ outgoingMessagesHeader                         |-> ZeroOutgoingMessagesHeader5,
      group                                          |-> [i \in 1 .. 2 |-> 0],
      traderId                                       |-> [i \in 1 .. 8 |-> 0],
      typeOfCancellationOnlyQQuotesOnlyCanBeReturned |-> [i \in 1 .. 1 |-> 0] ]

(* Global Cancellation Confirmation at zero, then each field in turn at the values it is checked at *)
CheckedGlobalCancellationConfirmation ==
    { ZeroGlobalCancellationConfirmation }
        \cup { [ZeroGlobalCancellationConfirmation EXCEPT !.outgoingMessagesHeader = one] : one \in CheckedOutgoingMessagesHeader5 }
        \cup { [ZeroGlobalCancellationConfirmation EXCEPT !.group = one] : one \in Sample(2) }
        \cup { [ZeroGlobalCancellationConfirmation EXCEPT !.traderId = one] : one \in Sample(8) }
        \cup { [ZeroGlobalCancellationConfirmation EXCEPT !.typeOfCancellationOnlyQQuotesOnlyCanBeReturned = one] : one \in Sample(1) }

(***************************************************************************)
(* Outgoing Messages Header: 22 bytes                                      *)
(***************************************************************************)

OutgoingMessagesHeader6 ==
    [ tradingEngineTimestampLocalHhmmss : Sample(6),
      userSequenceId                    : Sample(8),
      exchangeMessageId                 : Sample(6),
      gapSequenceId                     : Sample(2) ]

EncodeOutgoingMessagesHeader6(message) ==
    message.tradingEngineTimestampLocalHhmmss
        \o message.userSequenceId
        \o message.exchangeMessageId
        \o message.gapSequenceId

DecodeOutgoingMessagesHeader6(bytes) ==
    LET tradingEngineTimestampLocalHhmmss == ReadBytes(bytes, 6) IN IF ~tradingEngineTimestampLocalHhmmss.ok THEN Fail ELSE
    LET userSequenceId == ReadBytes(tradingEngineTimestampLocalHhmmss.rest, 8) IN IF ~userSequenceId.ok THEN Fail ELSE
    LET exchangeMessageId == ReadBytes(userSequenceId.rest, 6) IN IF ~exchangeMessageId.ok THEN Fail ELSE
    LET gapSequenceId == ReadBytes(exchangeMessageId.rest, 2) IN IF ~gapSequenceId.ok THEN Fail ELSE
    Ok([ tradingEngineTimestampLocalHhmmss |-> tradingEngineTimestampLocalHhmmss.value,
         userSequenceId                    |-> userSequenceId.value,
         exchangeMessageId                 |-> exchangeMessageId.value,
         gapSequenceId                     |-> gapSequenceId.value ], gapSequenceId.rest)

ZeroOutgoingMessagesHeader6 ==
    [ tradingEngineTimestampLocalHhmmss |-> [i \in 1 .. 6 |-> 0],
      userSequenceId                    |-> [i \in 1 .. 8 |-> 0],
      exchangeMessageId                 |-> [i \in 1 .. 6 |-> 0],
      gapSequenceId                     |-> [i \in 1 .. 2 |-> 0] ]

(* Outgoing Messages Header at zero, then each field in turn at the values it is checked at *)
CheckedOutgoingMessagesHeader6 ==
    { ZeroOutgoingMessagesHeader6 }
        \cup { [ZeroOutgoingMessagesHeader6 EXCEPT !.tradingEngineTimestampLocalHhmmss = one] : one \in Sample(6) }
        \cup { [ZeroOutgoingMessagesHeader6 EXCEPT !.userSequenceId = one] : one \in Sample(8) }
        \cup { [ZeroOutgoingMessagesHeader6 EXCEPT !.exchangeMessageId = one] : one \in Sample(6) }
        \cup { [ZeroOutgoingMessagesHeader6 EXCEPT !.gapSequenceId = one] : one \in Sample(2) }

(***************************************************************************)
(* Clearing Data: 20 bytes                                                 *)
(***************************************************************************)

ClearingData3 ==
    [ clearingInstruction : Sample(12),
      accountType         : Sample(1),
      openClose           : Sample(1),
      hedgeSpec           : Sample(1),
      filler5             : Sample(5) ]

EncodeClearingData3(message) ==
    message.clearingInstruction
        \o message.accountType
        \o message.openClose
        \o message.hedgeSpec
        \o message.filler5

DecodeClearingData3(bytes) ==
    LET clearingInstruction == ReadBytes(bytes, 12) IN IF ~clearingInstruction.ok THEN Fail ELSE
    LET accountType == ReadBytes(clearingInstruction.rest, 1) IN IF ~accountType.ok THEN Fail ELSE
    LET openClose == ReadBytes(accountType.rest, 1) IN IF ~openClose.ok THEN Fail ELSE
    LET hedgeSpec == ReadBytes(openClose.rest, 1) IN IF ~hedgeSpec.ok THEN Fail ELSE
    LET filler5 == ReadBytes(hedgeSpec.rest, 5) IN IF ~filler5.ok THEN Fail ELSE
    Ok([ clearingInstruction |-> clearingInstruction.value,
         accountType         |-> accountType.value,
         openClose           |-> openClose.value,
         hedgeSpec           |-> hedgeSpec.value,
         filler5             |-> filler5.value ], filler5.rest)

ZeroClearingData3 ==
    [ clearingInstruction |-> [i \in 1 .. 12 |-> 0],
      accountType         |-> [i \in 1 .. 1 |-> 0],
      openClose           |-> [i \in 1 .. 1 |-> 0],
      hedgeSpec           |-> [i \in 1 .. 1 |-> 0],
      filler5             |-> [i \in 1 .. 5 |-> 0] ]

(* Clearing Data at zero, then each field in turn at the values it is checked at *)
CheckedClearingData3 ==
    { ZeroClearingData3 }
        \cup { [ZeroClearingData3 EXCEPT !.clearingInstruction = one] : one \in Sample(12) }
        \cup { [ZeroClearingData3 EXCEPT !.accountType = one] : one \in Sample(1) }
        \cup { [ZeroClearingData3 EXCEPT !.openClose = one] : one \in Sample(1) }
        \cup { [ZeroClearingData3 EXCEPT !.hedgeSpec = one] : one \in Sample(1) }
        \cup { [ZeroClearingData3 EXCEPT !.filler5 = one] : one \in Sample(5) }

(***************************************************************************)
(* Owner Data: 50 bytes                                                    *)
(***************************************************************************)

OwnerData3 ==
    [ memo : Sample(50) ]

EncodeOwnerData3(message) ==
    message.memo

DecodeOwnerData3(bytes) ==
    LET memo == ReadBytes(bytes, 50) IN IF ~memo.ok THEN Fail ELSE
    Ok([ memo |-> memo.value ], memo.rest)

ZeroOwnerData3 ==
    [ memo |-> [i \in 1 .. 50 |-> 0] ]

(* Owner Data at zero, then each field in turn at the values it is checked at *)
CheckedOwnerData3 ==
    { ZeroOwnerData3 }
        \cup { [ZeroOwnerData3 EXCEPT !.memo = one] : one \in Sample(50) }

(***************************************************************************)
(* Order Modification Acknowledgement: 148 bytes                           *)
(***************************************************************************)

OrderModificationAcknowledgement ==
    [ outgoingMessagesHeader : OutgoingMessagesHeader6,
      group                  : Sample(2),
      instrument             : Sample(4),
      traderId               : Sample(8),
      orderId                : Sample(8),
      status                 : Sample(1),
      verbSide               : Sample(1),
      quantity               : Sample(8),
      assignedPrice          : Sample(10),
      clearingData           : ClearingData3,
      ownerData              : OwnerData3,
      originalOrderId        : Sample(8),
      filler6                : Sample(6) ]

EncodeOrderModificationAcknowledgement(message) ==
    EncodeOutgoingMessagesHeader6(message.outgoingMessagesHeader)
        \o message.group
        \o message.instrument
        \o message.traderId
        \o message.orderId
        \o message.status
        \o message.verbSide
        \o message.quantity
        \o message.assignedPrice
        \o EncodeClearingData3(message.clearingData)
        \o EncodeOwnerData3(message.ownerData)
        \o message.originalOrderId
        \o message.filler6

DecodeOrderModificationAcknowledgement(bytes) ==
    LET outgoingMessagesHeader == DecodeOutgoingMessagesHeader6(bytes) IN IF ~outgoingMessagesHeader.ok THEN Fail ELSE
    LET group == ReadBytes(outgoingMessagesHeader.rest, 2) IN IF ~group.ok THEN Fail ELSE
    LET instrument == ReadBytes(group.rest, 4) IN IF ~instrument.ok THEN Fail ELSE
    LET traderId == ReadBytes(instrument.rest, 8) IN IF ~traderId.ok THEN Fail ELSE
    LET orderId == ReadBytes(traderId.rest, 8) IN IF ~orderId.ok THEN Fail ELSE
    LET status == ReadBytes(orderId.rest, 1) IN IF ~status.ok THEN Fail ELSE
    LET verbSide == ReadBytes(status.rest, 1) IN IF ~verbSide.ok THEN Fail ELSE
    LET quantity == ReadBytes(verbSide.rest, 8) IN IF ~quantity.ok THEN Fail ELSE
    LET assignedPrice == ReadBytes(quantity.rest, 10) IN IF ~assignedPrice.ok THEN Fail ELSE
    LET clearingData == DecodeClearingData3(assignedPrice.rest) IN IF ~clearingData.ok THEN Fail ELSE
    LET ownerData == DecodeOwnerData3(clearingData.rest) IN IF ~ownerData.ok THEN Fail ELSE
    LET originalOrderId == ReadBytes(ownerData.rest, 8) IN IF ~originalOrderId.ok THEN Fail ELSE
    LET filler6 == ReadBytes(originalOrderId.rest, 6) IN IF ~filler6.ok THEN Fail ELSE
    Ok([ outgoingMessagesHeader |-> outgoingMessagesHeader.value,
         group                  |-> group.value,
         instrument             |-> instrument.value,
         traderId               |-> traderId.value,
         orderId                |-> orderId.value,
         status                 |-> status.value,
         verbSide               |-> verbSide.value,
         quantity               |-> quantity.value,
         assignedPrice          |-> assignedPrice.value,
         clearingData           |-> clearingData.value,
         ownerData              |-> ownerData.value,
         originalOrderId        |-> originalOrderId.value,
         filler6                |-> filler6.value ], filler6.rest)

ZeroOrderModificationAcknowledgement ==
    [ outgoingMessagesHeader |-> ZeroOutgoingMessagesHeader6,
      group                  |-> [i \in 1 .. 2 |-> 0],
      instrument             |-> [i \in 1 .. 4 |-> 0],
      traderId               |-> [i \in 1 .. 8 |-> 0],
      orderId                |-> [i \in 1 .. 8 |-> 0],
      status                 |-> [i \in 1 .. 1 |-> 0],
      verbSide               |-> [i \in 1 .. 1 |-> 0],
      quantity               |-> [i \in 1 .. 8 |-> 0],
      assignedPrice          |-> [i \in 1 .. 10 |-> 0],
      clearingData           |-> ZeroClearingData3,
      ownerData              |-> ZeroOwnerData3,
      originalOrderId        |-> [i \in 1 .. 8 |-> 0],
      filler6                |-> [i \in 1 .. 6 |-> 0] ]

(* Order Modification Acknowledgement at zero, then each field in turn at the values it is checked at *)
CheckedOrderModificationAcknowledgement ==
    { ZeroOrderModificationAcknowledgement }
        \cup { [ZeroOrderModificationAcknowledgement EXCEPT !.outgoingMessagesHeader = one] : one \in CheckedOutgoingMessagesHeader6 }
        \cup { [ZeroOrderModificationAcknowledgement EXCEPT !.group = one] : one \in Sample(2) }
        \cup { [ZeroOrderModificationAcknowledgement EXCEPT !.instrument = one] : one \in Sample(4) }
        \cup { [ZeroOrderModificationAcknowledgement EXCEPT !.traderId = one] : one \in Sample(8) }
        \cup { [ZeroOrderModificationAcknowledgement EXCEPT !.orderId = one] : one \in Sample(8) }
        \cup { [ZeroOrderModificationAcknowledgement EXCEPT !.status = one] : one \in Sample(1) }
        \cup { [ZeroOrderModificationAcknowledgement EXCEPT !.verbSide = one] : one \in Sample(1) }
        \cup { [ZeroOrderModificationAcknowledgement EXCEPT !.quantity = one] : one \in Sample(8) }
        \cup { [ZeroOrderModificationAcknowledgement EXCEPT !.assignedPrice = one] : one \in Sample(10) }
        \cup { [ZeroOrderModificationAcknowledgement EXCEPT !.clearingData = one] : one \in CheckedClearingData3 }
        \cup { [ZeroOrderModificationAcknowledgement EXCEPT !.ownerData = one] : one \in CheckedOwnerData3 }
        \cup { [ZeroOrderModificationAcknowledgement EXCEPT !.originalOrderId = one] : one \in Sample(8) }
        \cup { [ZeroOrderModificationAcknowledgement EXCEPT !.filler6 = one] : one \in Sample(6) }

(***************************************************************************)
(* Outgoing Messages Header: 22 bytes                                      *)
(***************************************************************************)

OutgoingMessagesHeader7 ==
    [ tradingEngineTimestampLocalHhmmss : Sample(6),
      userSequenceId                    : Sample(8),
      exchangeMessageId                 : Sample(6),
      gapSequenceId                     : Sample(2) ]

EncodeOutgoingMessagesHeader7(message) ==
    message.tradingEngineTimestampLocalHhmmss
        \o message.userSequenceId
        \o message.exchangeMessageId
        \o message.gapSequenceId

DecodeOutgoingMessagesHeader7(bytes) ==
    LET tradingEngineTimestampLocalHhmmss == ReadBytes(bytes, 6) IN IF ~tradingEngineTimestampLocalHhmmss.ok THEN Fail ELSE
    LET userSequenceId == ReadBytes(tradingEngineTimestampLocalHhmmss.rest, 8) IN IF ~userSequenceId.ok THEN Fail ELSE
    LET exchangeMessageId == ReadBytes(userSequenceId.rest, 6) IN IF ~exchangeMessageId.ok THEN Fail ELSE
    LET gapSequenceId == ReadBytes(exchangeMessageId.rest, 2) IN IF ~gapSequenceId.ok THEN Fail ELSE
    Ok([ tradingEngineTimestampLocalHhmmss |-> tradingEngineTimestampLocalHhmmss.value,
         userSequenceId                    |-> userSequenceId.value,
         exchangeMessageId                 |-> exchangeMessageId.value,
         gapSequenceId                     |-> gapSequenceId.value ], gapSequenceId.rest)

ZeroOutgoingMessagesHeader7 ==
    [ tradingEngineTimestampLocalHhmmss |-> [i \in 1 .. 6 |-> 0],
      userSequenceId                    |-> [i \in 1 .. 8 |-> 0],
      exchangeMessageId                 |-> [i \in 1 .. 6 |-> 0],
      gapSequenceId                     |-> [i \in 1 .. 2 |-> 0] ]

(* Outgoing Messages Header at zero, then each field in turn at the values it is checked at *)
CheckedOutgoingMessagesHeader7 ==
    { ZeroOutgoingMessagesHeader7 }
        \cup { [ZeroOutgoingMessagesHeader7 EXCEPT !.tradingEngineTimestampLocalHhmmss = one] : one \in Sample(6) }
        \cup { [ZeroOutgoingMessagesHeader7 EXCEPT !.userSequenceId = one] : one \in Sample(8) }
        \cup { [ZeroOutgoingMessagesHeader7 EXCEPT !.exchangeMessageId = one] : one \in Sample(6) }
        \cup { [ZeroOutgoingMessagesHeader7 EXCEPT !.gapSequenceId = one] : one \in Sample(2) }

(***************************************************************************)
(* New Strategy Instrument Acknowledgement Leg Definition Repeating Block: *)
(* 16 bytes                                                                *)
(***************************************************************************)

NewStrategyInstrumentAcknowledgementLegDefinitionRepeatingBlock ==
    [ legGroup         : Sample(2),
      legInstrument    : Sample(4),
      legVerb          : Sample(1),
      filler1          : Sample(1),
      legQuantityRatio : Sample(8) ]

EncodeNewStrategyInstrumentAcknowledgementLegDefinitionRepeatingBlock(message) ==
    message.legGroup
        \o message.legInstrument
        \o message.legVerb
        \o message.filler1
        \o message.legQuantityRatio

DecodeNewStrategyInstrumentAcknowledgementLegDefinitionRepeatingBlock(bytes) ==
    LET legGroup == ReadBytes(bytes, 2) IN IF ~legGroup.ok THEN Fail ELSE
    LET legInstrument == ReadBytes(legGroup.rest, 4) IN IF ~legInstrument.ok THEN Fail ELSE
    LET legVerb == ReadBytes(legInstrument.rest, 1) IN IF ~legVerb.ok THEN Fail ELSE
    LET filler1 == ReadBytes(legVerb.rest, 1) IN IF ~filler1.ok THEN Fail ELSE
    LET legQuantityRatio == ReadBytes(filler1.rest, 8) IN IF ~legQuantityRatio.ok THEN Fail ELSE
    Ok([ legGroup         |-> legGroup.value,
         legInstrument    |-> legInstrument.value,
         legVerb          |-> legVerb.value,
         filler1          |-> filler1.value,
         legQuantityRatio |-> legQuantityRatio.value ], legQuantityRatio.rest)

ZeroNewStrategyInstrumentAcknowledgementLegDefinitionRepeatingBlock ==
    [ legGroup         |-> [i \in 1 .. 2 |-> 0],
      legInstrument    |-> [i \in 1 .. 4 |-> 0],
      legVerb          |-> [i \in 1 .. 1 |-> 0],
      filler1          |-> [i \in 1 .. 1 |-> 0],
      legQuantityRatio |-> [i \in 1 .. 8 |-> 0] ]

(* New Strategy Instrument Acknowledgement Leg Definition Repeating Block at zero, then each field in turn at the values it is checked at *)
CheckedNewStrategyInstrumentAcknowledgementLegDefinitionRepeatingBlock ==
    { ZeroNewStrategyInstrumentAcknowledgementLegDefinitionRepeatingBlock }
        \cup { [ZeroNewStrategyInstrumentAcknowledgementLegDefinitionRepeatingBlock EXCEPT !.legGroup = one] : one \in Sample(2) }
        \cup { [ZeroNewStrategyInstrumentAcknowledgementLegDefinitionRepeatingBlock EXCEPT !.legInstrument = one] : one \in Sample(4) }
        \cup { [ZeroNewStrategyInstrumentAcknowledgementLegDefinitionRepeatingBlock EXCEPT !.legVerb = one] : one \in Sample(1) }
        \cup { [ZeroNewStrategyInstrumentAcknowledgementLegDefinitionRepeatingBlock EXCEPT !.filler1 = one] : one \in Sample(1) }
        \cup { [ZeroNewStrategyInstrumentAcknowledgementLegDefinitionRepeatingBlock EXCEPT !.legQuantityRatio = one] : one \in Sample(8) }

(* A run of New Strategy Instrument Acknowledgement Leg Definition Repeating Block, written one after another *)
RECURSIVE EncodeNewStrategyInstrumentAcknowledgementLegDefinitionRepeatingBlockList(_)
EncodeNewStrategyInstrumentAcknowledgementLegDefinitionRepeatingBlockList(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeNewStrategyInstrumentAcknowledgementLegDefinitionRepeatingBlock(Head(messages)) \o EncodeNewStrategyInstrumentAcknowledgementLegDefinitionRepeatingBlockList(Tail(messages))

(* As many New Strategy Instrument Acknowledgement Leg Definition Repeating Block as the field that counts them says *)
RECURSIVE ReadNewStrategyInstrumentAcknowledgementLegDefinitionRepeatingBlockList(_, _)
ReadNewStrategyInstrumentAcknowledgementLegDefinitionRepeatingBlockList(bytes, count) ==
    IF count = 0
    THEN Ok(<< >>, bytes)
    ELSE LET one == DecodeNewStrategyInstrumentAcknowledgementLegDefinitionRepeatingBlock(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadNewStrategyInstrumentAcknowledgementLegDefinitionRepeatingBlockList(one.rest, count - 1)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One New Strategy Instrument Acknowledgement Leg Definition Repeating Block of each kind, for the lists that carry them *)
OneNewStrategyInstrumentAcknowledgementLegDefinitionRepeatingBlock == { ZeroNewStrategyInstrumentAcknowledgementLegDefinitionRepeatingBlock }

(***************************************************************************)
(* New Strategy Instrument Acknowledgement                                 *)
(***************************************************************************)

NewStrategyInstrumentAcknowledgement ==
    [ outgoingMessagesHeader                                          : OutgoingMessagesHeader7,
      strategyGroup                                                   : Sample(2),
      strategyInstrument                                              : Sample(4),
      creationStatus                                                  : Sample(1),
      newStrategyInstrumentAcknowledgementLegDefinitionRepeatingBlock : SampleLists(OneNewStrategyInstrumentAcknowledgementLegDefinitionRepeatingBlock) ]

EncodeNewStrategyInstrumentAcknowledgement(message) ==
    EncodeOutgoingMessagesHeader7(message.outgoingMessagesHeader)
        \o message.strategyGroup
        \o message.strategyInstrument
        \o message.creationStatus
        \o EncodeDigits(Len(message.newStrategyInstrumentAcknowledgementLegDefinitionRepeatingBlock), 2)
        \o EncodeNewStrategyInstrumentAcknowledgementLegDefinitionRepeatingBlockList(message.newStrategyInstrumentAcknowledgementLegDefinitionRepeatingBlock)

DecodeNewStrategyInstrumentAcknowledgement(bytes) ==
    LET outgoingMessagesHeader == DecodeOutgoingMessagesHeader7(bytes) IN IF ~outgoingMessagesHeader.ok THEN Fail ELSE
    LET strategyGroup == ReadBytes(outgoingMessagesHeader.rest, 2) IN IF ~strategyGroup.ok THEN Fail ELSE
    LET strategyInstrument == ReadBytes(strategyGroup.rest, 4) IN IF ~strategyInstrument.ok THEN Fail ELSE
    LET creationStatus == ReadBytes(strategyInstrument.rest, 1) IN IF ~creationStatus.ok THEN Fail ELSE
    LET numberOfLegs == ReadDigits(creationStatus.rest, 2) IN IF ~numberOfLegs.ok THEN Fail ELSE
    LET newStrategyInstrumentAcknowledgementLegDefinitionRepeatingBlock == ReadNewStrategyInstrumentAcknowledgementLegDefinitionRepeatingBlockList(numberOfLegs.rest, numberOfLegs.value) IN IF ~newStrategyInstrumentAcknowledgementLegDefinitionRepeatingBlock.ok THEN Fail ELSE
    Ok([ outgoingMessagesHeader                                          |-> outgoingMessagesHeader.value,
         strategyGroup                                                   |-> strategyGroup.value,
         strategyInstrument                                              |-> strategyInstrument.value,
         creationStatus                                                  |-> creationStatus.value,
         newStrategyInstrumentAcknowledgementLegDefinitionRepeatingBlock |-> newStrategyInstrumentAcknowledgementLegDefinitionRepeatingBlock.value ], newStrategyInstrumentAcknowledgementLegDefinitionRepeatingBlock.rest)

ZeroNewStrategyInstrumentAcknowledgement ==
    [ outgoingMessagesHeader                                          |-> ZeroOutgoingMessagesHeader7,
      strategyGroup                                                   |-> [i \in 1 .. 2 |-> 0],
      strategyInstrument                                              |-> [i \in 1 .. 4 |-> 0],
      creationStatus                                                  |-> [i \in 1 .. 1 |-> 0],
      newStrategyInstrumentAcknowledgementLegDefinitionRepeatingBlock |-> << >> ]

(* New Strategy Instrument Acknowledgement at zero, then each field in turn at the values it is checked at *)
CheckedNewStrategyInstrumentAcknowledgement ==
    { ZeroNewStrategyInstrumentAcknowledgement }
        \cup { [ZeroNewStrategyInstrumentAcknowledgement EXCEPT !.outgoingMessagesHeader = one] : one \in CheckedOutgoingMessagesHeader7 }
        \cup { [ZeroNewStrategyInstrumentAcknowledgement EXCEPT !.strategyGroup = one] : one \in Sample(2) }
        \cup { [ZeroNewStrategyInstrumentAcknowledgement EXCEPT !.strategyInstrument = one] : one \in Sample(4) }
        \cup { [ZeroNewStrategyInstrumentAcknowledgement EXCEPT !.creationStatus = one] : one \in Sample(1) }
        \cup { [ZeroNewStrategyInstrumentAcknowledgement EXCEPT !.newStrategyInstrumentAcknowledgementLegDefinitionRepeatingBlock = one] : one \in SampleLists(OneNewStrategyInstrumentAcknowledgementLegDefinitionRepeatingBlock) }

(***************************************************************************)
(* Outgoing Messages Header: 22 bytes                                      *)
(***************************************************************************)

OutgoingMessagesHeader8 ==
    [ tradingEngineTimestampLocalHhmmss : Sample(6),
      userSequenceId                    : Sample(8),
      exchangeMessageId                 : Sample(6),
      gapSequenceId                     : Sample(2) ]

EncodeOutgoingMessagesHeader8(message) ==
    message.tradingEngineTimestampLocalHhmmss
        \o message.userSequenceId
        \o message.exchangeMessageId
        \o message.gapSequenceId

DecodeOutgoingMessagesHeader8(bytes) ==
    LET tradingEngineTimestampLocalHhmmss == ReadBytes(bytes, 6) IN IF ~tradingEngineTimestampLocalHhmmss.ok THEN Fail ELSE
    LET userSequenceId == ReadBytes(tradingEngineTimestampLocalHhmmss.rest, 8) IN IF ~userSequenceId.ok THEN Fail ELSE
    LET exchangeMessageId == ReadBytes(userSequenceId.rest, 6) IN IF ~exchangeMessageId.ok THEN Fail ELSE
    LET gapSequenceId == ReadBytes(exchangeMessageId.rest, 2) IN IF ~gapSequenceId.ok THEN Fail ELSE
    Ok([ tradingEngineTimestampLocalHhmmss |-> tradingEngineTimestampLocalHhmmss.value,
         userSequenceId                    |-> userSequenceId.value,
         exchangeMessageId                 |-> exchangeMessageId.value,
         gapSequenceId                     |-> gapSequenceId.value ], gapSequenceId.rest)

ZeroOutgoingMessagesHeader8 ==
    [ tradingEngineTimestampLocalHhmmss |-> [i \in 1 .. 6 |-> 0],
      userSequenceId                    |-> [i \in 1 .. 8 |-> 0],
      exchangeMessageId                 |-> [i \in 1 .. 6 |-> 0],
      gapSequenceId                     |-> [i \in 1 .. 2 |-> 0] ]

(* Outgoing Messages Header at zero, then each field in turn at the values it is checked at *)
CheckedOutgoingMessagesHeader8 ==
    { ZeroOutgoingMessagesHeader8 }
        \cup { [ZeroOutgoingMessagesHeader8 EXCEPT !.tradingEngineTimestampLocalHhmmss = one] : one \in Sample(6) }
        \cup { [ZeroOutgoingMessagesHeader8 EXCEPT !.userSequenceId = one] : one \in Sample(8) }
        \cup { [ZeroOutgoingMessagesHeader8 EXCEPT !.exchangeMessageId = one] : one \in Sample(6) }
        \cup { [ZeroOutgoingMessagesHeader8 EXCEPT !.gapSequenceId = one] : one \in Sample(2) }

(***************************************************************************)
(* Standard Acknowledgement: 32 bytes                                      *)
(***************************************************************************)

StandardAcknowledgement ==
    [ outgoingMessagesHeader          : OutgoingMessagesHeader8,
      traderId                        : Sample(8),
      originalMessageTypeAfGzMlOxOrRq : Sample(2) ]

EncodeStandardAcknowledgement(message) ==
    EncodeOutgoingMessagesHeader8(message.outgoingMessagesHeader)
        \o message.traderId
        \o message.originalMessageTypeAfGzMlOxOrRq

DecodeStandardAcknowledgement(bytes) ==
    LET outgoingMessagesHeader == DecodeOutgoingMessagesHeader8(bytes) IN IF ~outgoingMessagesHeader.ok THEN Fail ELSE
    LET traderId == ReadBytes(outgoingMessagesHeader.rest, 8) IN IF ~traderId.ok THEN Fail ELSE
    LET originalMessageTypeAfGzMlOxOrRq == ReadBytes(traderId.rest, 2) IN IF ~originalMessageTypeAfGzMlOxOrRq.ok THEN Fail ELSE
    Ok([ outgoingMessagesHeader          |-> outgoingMessagesHeader.value,
         traderId                        |-> traderId.value,
         originalMessageTypeAfGzMlOxOrRq |-> originalMessageTypeAfGzMlOxOrRq.value ], originalMessageTypeAfGzMlOxOrRq.rest)

ZeroStandardAcknowledgement ==
    [ outgoingMessagesHeader          |-> ZeroOutgoingMessagesHeader8,
      traderId                        |-> [i \in 1 .. 8 |-> 0],
      originalMessageTypeAfGzMlOxOrRq |-> [i \in 1 .. 2 |-> 0] ]

(* Standard Acknowledgement at zero, then each field in turn at the values it is checked at *)
CheckedStandardAcknowledgement ==
    { ZeroStandardAcknowledgement }
        \cup { [ZeroStandardAcknowledgement EXCEPT !.outgoingMessagesHeader = one] : one \in CheckedOutgoingMessagesHeader8 }
        \cup { [ZeroStandardAcknowledgement EXCEPT !.traderId = one] : one \in Sample(8) }
        \cup { [ZeroStandardAcknowledgement EXCEPT !.originalMessageTypeAfGzMlOxOrRq = one] : one \in Sample(2) }

(***************************************************************************)
(* Outgoing Messages Header: 22 bytes                                      *)
(***************************************************************************)

OutgoingMessagesHeader9 ==
    [ tradingEngineTimestampLocalHhmmss : Sample(6),
      userSequenceId                    : Sample(8),
      exchangeMessageId                 : Sample(6),
      gapSequenceId                     : Sample(2) ]

EncodeOutgoingMessagesHeader9(message) ==
    message.tradingEngineTimestampLocalHhmmss
        \o message.userSequenceId
        \o message.exchangeMessageId
        \o message.gapSequenceId

DecodeOutgoingMessagesHeader9(bytes) ==
    LET tradingEngineTimestampLocalHhmmss == ReadBytes(bytes, 6) IN IF ~tradingEngineTimestampLocalHhmmss.ok THEN Fail ELSE
    LET userSequenceId == ReadBytes(tradingEngineTimestampLocalHhmmss.rest, 8) IN IF ~userSequenceId.ok THEN Fail ELSE
    LET exchangeMessageId == ReadBytes(userSequenceId.rest, 6) IN IF ~exchangeMessageId.ok THEN Fail ELSE
    LET gapSequenceId == ReadBytes(exchangeMessageId.rest, 2) IN IF ~gapSequenceId.ok THEN Fail ELSE
    Ok([ tradingEngineTimestampLocalHhmmss |-> tradingEngineTimestampLocalHhmmss.value,
         userSequenceId                    |-> userSequenceId.value,
         exchangeMessageId                 |-> exchangeMessageId.value,
         gapSequenceId                     |-> gapSequenceId.value ], gapSequenceId.rest)

ZeroOutgoingMessagesHeader9 ==
    [ tradingEngineTimestampLocalHhmmss |-> [i \in 1 .. 6 |-> 0],
      userSequenceId                    |-> [i \in 1 .. 8 |-> 0],
      exchangeMessageId                 |-> [i \in 1 .. 6 |-> 0],
      gapSequenceId                     |-> [i \in 1 .. 2 |-> 0] ]

(* Outgoing Messages Header at zero, then each field in turn at the values it is checked at *)
CheckedOutgoingMessagesHeader9 ==
    { ZeroOutgoingMessagesHeader9 }
        \cup { [ZeroOutgoingMessagesHeader9 EXCEPT !.tradingEngineTimestampLocalHhmmss = one] : one \in Sample(6) }
        \cup { [ZeroOutgoingMessagesHeader9 EXCEPT !.userSequenceId = one] : one \in Sample(8) }
        \cup { [ZeroOutgoingMessagesHeader9 EXCEPT !.exchangeMessageId = one] : one \in Sample(6) }
        \cup { [ZeroOutgoingMessagesHeader9 EXCEPT !.gapSequenceId = one] : one \in Sample(2) }

(***************************************************************************)
(* Clearing Data: 20 bytes                                                 *)
(***************************************************************************)

ClearingData4 ==
    [ clearingInstruction : Sample(12),
      accountType         : Sample(1),
      openClose           : Sample(1),
      hedgeSpec           : Sample(1),
      filler5             : Sample(5) ]

EncodeClearingData4(message) ==
    message.clearingInstruction
        \o message.accountType
        \o message.openClose
        \o message.hedgeSpec
        \o message.filler5

DecodeClearingData4(bytes) ==
    LET clearingInstruction == ReadBytes(bytes, 12) IN IF ~clearingInstruction.ok THEN Fail ELSE
    LET accountType == ReadBytes(clearingInstruction.rest, 1) IN IF ~accountType.ok THEN Fail ELSE
    LET openClose == ReadBytes(accountType.rest, 1) IN IF ~openClose.ok THEN Fail ELSE
    LET hedgeSpec == ReadBytes(openClose.rest, 1) IN IF ~hedgeSpec.ok THEN Fail ELSE
    LET filler5 == ReadBytes(hedgeSpec.rest, 5) IN IF ~filler5.ok THEN Fail ELSE
    Ok([ clearingInstruction |-> clearingInstruction.value,
         accountType         |-> accountType.value,
         openClose           |-> openClose.value,
         hedgeSpec           |-> hedgeSpec.value,
         filler5             |-> filler5.value ], filler5.rest)

ZeroClearingData4 ==
    [ clearingInstruction |-> [i \in 1 .. 12 |-> 0],
      accountType         |-> [i \in 1 .. 1 |-> 0],
      openClose           |-> [i \in 1 .. 1 |-> 0],
      hedgeSpec           |-> [i \in 1 .. 1 |-> 0],
      filler5             |-> [i \in 1 .. 5 |-> 0] ]

(* Clearing Data at zero, then each field in turn at the values it is checked at *)
CheckedClearingData4 ==
    { ZeroClearingData4 }
        \cup { [ZeroClearingData4 EXCEPT !.clearingInstruction = one] : one \in Sample(12) }
        \cup { [ZeroClearingData4 EXCEPT !.accountType = one] : one \in Sample(1) }
        \cup { [ZeroClearingData4 EXCEPT !.openClose = one] : one \in Sample(1) }
        \cup { [ZeroClearingData4 EXCEPT !.hedgeSpec = one] : one \in Sample(1) }
        \cup { [ZeroClearingData4 EXCEPT !.filler5 = one] : one \in Sample(5) }

(***************************************************************************)
(* Owner Data: 50 bytes                                                    *)
(***************************************************************************)

OwnerData4 ==
    [ memo : Sample(50) ]

EncodeOwnerData4(message) ==
    message.memo

DecodeOwnerData4(bytes) ==
    LET memo == ReadBytes(bytes, 50) IN IF ~memo.ok THEN Fail ELSE
    Ok([ memo |-> memo.value ], memo.rest)

ZeroOwnerData4 ==
    [ memo |-> [i \in 1 .. 50 |-> 0] ]

(* Owner Data at zero, then each field in turn at the values it is checked at *)
CheckedOwnerData4 ==
    { ZeroOwnerData4 }
        \cup { [ZeroOwnerData4 EXCEPT !.memo = one] : one \in Sample(50) }

(***************************************************************************)
(* Order Cancellation Acknowledgement: 148 bytes                           *)
(***************************************************************************)

OrderCancellationAcknowledgement ==
    [ outgoingMessagesHeader : OutgoingMessagesHeader9,
      group                  : Sample(2),
      instrument             : Sample(4),
      traderId               : Sample(8),
      orderId                : Sample(8),
      status                 : Sample(1),
      verbSide               : Sample(1),
      quantity               : Sample(8),
      assignedPrice          : Sample(10),
      clearingData           : ClearingData4,
      ownerData              : OwnerData4,
      originalOrderId        : Sample(8),
      filler6                : Sample(6) ]

EncodeOrderCancellationAcknowledgement(message) ==
    EncodeOutgoingMessagesHeader9(message.outgoingMessagesHeader)
        \o message.group
        \o message.instrument
        \o message.traderId
        \o message.orderId
        \o message.status
        \o message.verbSide
        \o message.quantity
        \o message.assignedPrice
        \o EncodeClearingData4(message.clearingData)
        \o EncodeOwnerData4(message.ownerData)
        \o message.originalOrderId
        \o message.filler6

DecodeOrderCancellationAcknowledgement(bytes) ==
    LET outgoingMessagesHeader == DecodeOutgoingMessagesHeader9(bytes) IN IF ~outgoingMessagesHeader.ok THEN Fail ELSE
    LET group == ReadBytes(outgoingMessagesHeader.rest, 2) IN IF ~group.ok THEN Fail ELSE
    LET instrument == ReadBytes(group.rest, 4) IN IF ~instrument.ok THEN Fail ELSE
    LET traderId == ReadBytes(instrument.rest, 8) IN IF ~traderId.ok THEN Fail ELSE
    LET orderId == ReadBytes(traderId.rest, 8) IN IF ~orderId.ok THEN Fail ELSE
    LET status == ReadBytes(orderId.rest, 1) IN IF ~status.ok THEN Fail ELSE
    LET verbSide == ReadBytes(status.rest, 1) IN IF ~verbSide.ok THEN Fail ELSE
    LET quantity == ReadBytes(verbSide.rest, 8) IN IF ~quantity.ok THEN Fail ELSE
    LET assignedPrice == ReadBytes(quantity.rest, 10) IN IF ~assignedPrice.ok THEN Fail ELSE
    LET clearingData == DecodeClearingData4(assignedPrice.rest) IN IF ~clearingData.ok THEN Fail ELSE
    LET ownerData == DecodeOwnerData4(clearingData.rest) IN IF ~ownerData.ok THEN Fail ELSE
    LET originalOrderId == ReadBytes(ownerData.rest, 8) IN IF ~originalOrderId.ok THEN Fail ELSE
    LET filler6 == ReadBytes(originalOrderId.rest, 6) IN IF ~filler6.ok THEN Fail ELSE
    Ok([ outgoingMessagesHeader |-> outgoingMessagesHeader.value,
         group                  |-> group.value,
         instrument             |-> instrument.value,
         traderId               |-> traderId.value,
         orderId                |-> orderId.value,
         status                 |-> status.value,
         verbSide               |-> verbSide.value,
         quantity               |-> quantity.value,
         assignedPrice          |-> assignedPrice.value,
         clearingData           |-> clearingData.value,
         ownerData              |-> ownerData.value,
         originalOrderId        |-> originalOrderId.value,
         filler6                |-> filler6.value ], filler6.rest)

ZeroOrderCancellationAcknowledgement ==
    [ outgoingMessagesHeader |-> ZeroOutgoingMessagesHeader9,
      group                  |-> [i \in 1 .. 2 |-> 0],
      instrument             |-> [i \in 1 .. 4 |-> 0],
      traderId               |-> [i \in 1 .. 8 |-> 0],
      orderId                |-> [i \in 1 .. 8 |-> 0],
      status                 |-> [i \in 1 .. 1 |-> 0],
      verbSide               |-> [i \in 1 .. 1 |-> 0],
      quantity               |-> [i \in 1 .. 8 |-> 0],
      assignedPrice          |-> [i \in 1 .. 10 |-> 0],
      clearingData           |-> ZeroClearingData4,
      ownerData              |-> ZeroOwnerData4,
      originalOrderId        |-> [i \in 1 .. 8 |-> 0],
      filler6                |-> [i \in 1 .. 6 |-> 0] ]

(* Order Cancellation Acknowledgement at zero, then each field in turn at the values it is checked at *)
CheckedOrderCancellationAcknowledgement ==
    { ZeroOrderCancellationAcknowledgement }
        \cup { [ZeroOrderCancellationAcknowledgement EXCEPT !.outgoingMessagesHeader = one] : one \in CheckedOutgoingMessagesHeader9 }
        \cup { [ZeroOrderCancellationAcknowledgement EXCEPT !.group = one] : one \in Sample(2) }
        \cup { [ZeroOrderCancellationAcknowledgement EXCEPT !.instrument = one] : one \in Sample(4) }
        \cup { [ZeroOrderCancellationAcknowledgement EXCEPT !.traderId = one] : one \in Sample(8) }
        \cup { [ZeroOrderCancellationAcknowledgement EXCEPT !.orderId = one] : one \in Sample(8) }
        \cup { [ZeroOrderCancellationAcknowledgement EXCEPT !.status = one] : one \in Sample(1) }
        \cup { [ZeroOrderCancellationAcknowledgement EXCEPT !.verbSide = one] : one \in Sample(1) }
        \cup { [ZeroOrderCancellationAcknowledgement EXCEPT !.quantity = one] : one \in Sample(8) }
        \cup { [ZeroOrderCancellationAcknowledgement EXCEPT !.assignedPrice = one] : one \in Sample(10) }
        \cup { [ZeroOrderCancellationAcknowledgement EXCEPT !.clearingData = one] : one \in CheckedClearingData4 }
        \cup { [ZeroOrderCancellationAcknowledgement EXCEPT !.ownerData = one] : one \in CheckedOwnerData4 }
        \cup { [ZeroOrderCancellationAcknowledgement EXCEPT !.originalOrderId = one] : one \in Sample(8) }
        \cup { [ZeroOrderCancellationAcknowledgement EXCEPT !.filler6 = one] : one \in Sample(6) }

(***************************************************************************)
(* Outgoing Messages Header: 22 bytes                                      *)
(***************************************************************************)

OutgoingMessagesHeader10 ==
    [ tradingEngineTimestampLocalHhmmss : Sample(6),
      userSequenceId                    : Sample(8),
      exchangeMessageId                 : Sample(6),
      gapSequenceId                     : Sample(2) ]

EncodeOutgoingMessagesHeader10(message) ==
    message.tradingEngineTimestampLocalHhmmss
        \o message.userSequenceId
        \o message.exchangeMessageId
        \o message.gapSequenceId

DecodeOutgoingMessagesHeader10(bytes) ==
    LET tradingEngineTimestampLocalHhmmss == ReadBytes(bytes, 6) IN IF ~tradingEngineTimestampLocalHhmmss.ok THEN Fail ELSE
    LET userSequenceId == ReadBytes(tradingEngineTimestampLocalHhmmss.rest, 8) IN IF ~userSequenceId.ok THEN Fail ELSE
    LET exchangeMessageId == ReadBytes(userSequenceId.rest, 6) IN IF ~exchangeMessageId.ok THEN Fail ELSE
    LET gapSequenceId == ReadBytes(exchangeMessageId.rest, 2) IN IF ~gapSequenceId.ok THEN Fail ELSE
    Ok([ tradingEngineTimestampLocalHhmmss |-> tradingEngineTimestampLocalHhmmss.value,
         userSequenceId                    |-> userSequenceId.value,
         exchangeMessageId                 |-> exchangeMessageId.value,
         gapSequenceId                     |-> gapSequenceId.value ], gapSequenceId.rest)

ZeroOutgoingMessagesHeader10 ==
    [ tradingEngineTimestampLocalHhmmss |-> [i \in 1 .. 6 |-> 0],
      userSequenceId                    |-> [i \in 1 .. 8 |-> 0],
      exchangeMessageId                 |-> [i \in 1 .. 6 |-> 0],
      gapSequenceId                     |-> [i \in 1 .. 2 |-> 0] ]

(* Outgoing Messages Header at zero, then each field in turn at the values it is checked at *)
CheckedOutgoingMessagesHeader10 ==
    { ZeroOutgoingMessagesHeader10 }
        \cup { [ZeroOutgoingMessagesHeader10 EXCEPT !.tradingEngineTimestampLocalHhmmss = one] : one \in Sample(6) }
        \cup { [ZeroOutgoingMessagesHeader10 EXCEPT !.userSequenceId = one] : one \in Sample(8) }
        \cup { [ZeroOutgoingMessagesHeader10 EXCEPT !.exchangeMessageId = one] : one \in Sample(6) }
        \cup { [ZeroOutgoingMessagesHeader10 EXCEPT !.gapSequenceId = one] : one \in Sample(2) }

(***************************************************************************)
(* Bulk Quote Acknowledgement Occurrence: 7 bytes                          *)
(***************************************************************************)

BulkQuoteAcknowledgementOccurrence ==
    [ quoteNumber : Sample(3),
      errorCode   : Sample(4) ]

EncodeBulkQuoteAcknowledgementOccurrence(message) ==
    message.quoteNumber
        \o message.errorCode

DecodeBulkQuoteAcknowledgementOccurrence(bytes) ==
    LET quoteNumber == ReadBytes(bytes, 3) IN IF ~quoteNumber.ok THEN Fail ELSE
    LET errorCode == ReadBytes(quoteNumber.rest, 4) IN IF ~errorCode.ok THEN Fail ELSE
    Ok([ quoteNumber |-> quoteNumber.value,
         errorCode   |-> errorCode.value ], errorCode.rest)

ZeroBulkQuoteAcknowledgementOccurrence ==
    [ quoteNumber |-> [i \in 1 .. 3 |-> 0],
      errorCode   |-> [i \in 1 .. 4 |-> 0] ]

(* Bulk Quote Acknowledgement Occurrence at zero, then each field in turn at the values it is checked at *)
CheckedBulkQuoteAcknowledgementOccurrence ==
    { ZeroBulkQuoteAcknowledgementOccurrence }
        \cup { [ZeroBulkQuoteAcknowledgementOccurrence EXCEPT !.quoteNumber = one] : one \in Sample(3) }
        \cup { [ZeroBulkQuoteAcknowledgementOccurrence EXCEPT !.errorCode = one] : one \in Sample(4) }

(* A run of Bulk Quote Acknowledgement Occurrence, written one after another *)
RECURSIVE EncodeBulkQuoteAcknowledgementOccurrenceList(_)
EncodeBulkQuoteAcknowledgementOccurrenceList(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeBulkQuoteAcknowledgementOccurrence(Head(messages)) \o EncodeBulkQuoteAcknowledgementOccurrenceList(Tail(messages))

(* As many Bulk Quote Acknowledgement Occurrence as the field that counts them says *)
RECURSIVE ReadBulkQuoteAcknowledgementOccurrenceList(_, _)
ReadBulkQuoteAcknowledgementOccurrenceList(bytes, count) ==
    IF count = 0
    THEN Ok(<< >>, bytes)
    ELSE LET one == DecodeBulkQuoteAcknowledgementOccurrence(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadBulkQuoteAcknowledgementOccurrenceList(one.rest, count - 1)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Bulk Quote Acknowledgement Occurrence of each kind, for the lists that carry them *)
OneBulkQuoteAcknowledgementOccurrence == { ZeroBulkQuoteAcknowledgementOccurrence }

(***************************************************************************)
(* Bulk Quote Acknowledgement                                              *)
(***************************************************************************)

BulkQuoteAcknowledgement ==
    [ outgoingMessagesHeader             : OutgoingMessagesHeader10,
      group                              : Sample(2),
      quoteIdentifierOnThisGroup         : Sample(8),
      bulkQuoteAcknowledgementOccurrence : SampleLists(OneBulkQuoteAcknowledgementOccurrence) ]

EncodeBulkQuoteAcknowledgement(message) ==
    EncodeOutgoingMessagesHeader10(message.outgoingMessagesHeader)
        \o message.group
        \o message.quoteIdentifierOnThisGroup
        \o EncodeDigits(Len(message.bulkQuoteAcknowledgementOccurrence), 3)
        \o EncodeBulkQuoteAcknowledgementOccurrenceList(message.bulkQuoteAcknowledgementOccurrence)

DecodeBulkQuoteAcknowledgement(bytes) ==
    LET outgoingMessagesHeader == DecodeOutgoingMessagesHeader10(bytes) IN IF ~outgoingMessagesHeader.ok THEN Fail ELSE
    LET group == ReadBytes(outgoingMessagesHeader.rest, 2) IN IF ~group.ok THEN Fail ELSE
    LET quoteIdentifierOnThisGroup == ReadBytes(group.rest, 8) IN IF ~quoteIdentifierOnThisGroup.ok THEN Fail ELSE
    LET numberOfQuotesInError == ReadDigits(quoteIdentifierOnThisGroup.rest, 3) IN IF ~numberOfQuotesInError.ok THEN Fail ELSE
    LET bulkQuoteAcknowledgementOccurrence == ReadBulkQuoteAcknowledgementOccurrenceList(numberOfQuotesInError.rest, numberOfQuotesInError.value) IN IF ~bulkQuoteAcknowledgementOccurrence.ok THEN Fail ELSE
    Ok([ outgoingMessagesHeader             |-> outgoingMessagesHeader.value,
         group                              |-> group.value,
         quoteIdentifierOnThisGroup         |-> quoteIdentifierOnThisGroup.value,
         bulkQuoteAcknowledgementOccurrence |-> bulkQuoteAcknowledgementOccurrence.value ], bulkQuoteAcknowledgementOccurrence.rest)

ZeroBulkQuoteAcknowledgement ==
    [ outgoingMessagesHeader             |-> ZeroOutgoingMessagesHeader10,
      group                              |-> [i \in 1 .. 2 |-> 0],
      quoteIdentifierOnThisGroup         |-> [i \in 1 .. 8 |-> 0],
      bulkQuoteAcknowledgementOccurrence |-> << >> ]

(* Bulk Quote Acknowledgement at zero, then each field in turn at the values it is checked at *)
CheckedBulkQuoteAcknowledgement ==
    { ZeroBulkQuoteAcknowledgement }
        \cup { [ZeroBulkQuoteAcknowledgement EXCEPT !.outgoingMessagesHeader = one] : one \in CheckedOutgoingMessagesHeader10 }
        \cup { [ZeroBulkQuoteAcknowledgement EXCEPT !.group = one] : one \in Sample(2) }
        \cup { [ZeroBulkQuoteAcknowledgement EXCEPT !.quoteIdentifierOnThisGroup = one] : one \in Sample(8) }
        \cup { [ZeroBulkQuoteAcknowledgement EXCEPT !.bulkQuoteAcknowledgementOccurrence = one] : one \in SampleLists(OneBulkQuoteAcknowledgementOccurrence) }

(***************************************************************************)
(* Outgoing Messages Header: 22 bytes                                      *)
(***************************************************************************)

OutgoingMessagesHeader11 ==
    [ tradingEngineTimestampLocalHhmmss : Sample(6),
      userSequenceId                    : Sample(8),
      exchangeMessageId                 : Sample(6),
      gapSequenceId                     : Sample(2) ]

EncodeOutgoingMessagesHeader11(message) ==
    message.tradingEngineTimestampLocalHhmmss
        \o message.userSequenceId
        \o message.exchangeMessageId
        \o message.gapSequenceId

DecodeOutgoingMessagesHeader11(bytes) ==
    LET tradingEngineTimestampLocalHhmmss == ReadBytes(bytes, 6) IN IF ~tradingEngineTimestampLocalHhmmss.ok THEN Fail ELSE
    LET userSequenceId == ReadBytes(tradingEngineTimestampLocalHhmmss.rest, 8) IN IF ~userSequenceId.ok THEN Fail ELSE
    LET exchangeMessageId == ReadBytes(userSequenceId.rest, 6) IN IF ~exchangeMessageId.ok THEN Fail ELSE
    LET gapSequenceId == ReadBytes(exchangeMessageId.rest, 2) IN IF ~gapSequenceId.ok THEN Fail ELSE
    Ok([ tradingEngineTimestampLocalHhmmss |-> tradingEngineTimestampLocalHhmmss.value,
         userSequenceId                    |-> userSequenceId.value,
         exchangeMessageId                 |-> exchangeMessageId.value,
         gapSequenceId                     |-> gapSequenceId.value ], gapSequenceId.rest)

ZeroOutgoingMessagesHeader11 ==
    [ tradingEngineTimestampLocalHhmmss |-> [i \in 1 .. 6 |-> 0],
      userSequenceId                    |-> [i \in 1 .. 8 |-> 0],
      exchangeMessageId                 |-> [i \in 1 .. 6 |-> 0],
      gapSequenceId                     |-> [i \in 1 .. 2 |-> 0] ]

(* Outgoing Messages Header at zero, then each field in turn at the values it is checked at *)
CheckedOutgoingMessagesHeader11 ==
    { ZeroOutgoingMessagesHeader11 }
        \cup { [ZeroOutgoingMessagesHeader11 EXCEPT !.tradingEngineTimestampLocalHhmmss = one] : one \in Sample(6) }
        \cup { [ZeroOutgoingMessagesHeader11 EXCEPT !.userSequenceId = one] : one \in Sample(8) }
        \cup { [ZeroOutgoingMessagesHeader11 EXCEPT !.exchangeMessageId = one] : one \in Sample(6) }
        \cup { [ZeroOutgoingMessagesHeader11 EXCEPT !.gapSequenceId = one] : one \in Sample(2) }

(***************************************************************************)
(* Bulk Command Acknowledgement Occurrence: 8 bytes                        *)
(***************************************************************************)

BulkCommandAcknowledgementOccurrence ==
    [ commandNumber : Sample(4),
      errorCode     : Sample(4) ]

EncodeBulkCommandAcknowledgementOccurrence(message) ==
    message.commandNumber
        \o message.errorCode

DecodeBulkCommandAcknowledgementOccurrence(bytes) ==
    LET commandNumber == ReadBytes(bytes, 4) IN IF ~commandNumber.ok THEN Fail ELSE
    LET errorCode == ReadBytes(commandNumber.rest, 4) IN IF ~errorCode.ok THEN Fail ELSE
    Ok([ commandNumber |-> commandNumber.value,
         errorCode     |-> errorCode.value ], errorCode.rest)

ZeroBulkCommandAcknowledgementOccurrence ==
    [ commandNumber |-> [i \in 1 .. 4 |-> 0],
      errorCode     |-> [i \in 1 .. 4 |-> 0] ]

(* Bulk Command Acknowledgement Occurrence at zero, then each field in turn at the values it is checked at *)
CheckedBulkCommandAcknowledgementOccurrence ==
    { ZeroBulkCommandAcknowledgementOccurrence }
        \cup { [ZeroBulkCommandAcknowledgementOccurrence EXCEPT !.commandNumber = one] : one \in Sample(4) }
        \cup { [ZeroBulkCommandAcknowledgementOccurrence EXCEPT !.errorCode = one] : one \in Sample(4) }

(* A run of Bulk Command Acknowledgement Occurrence, written one after another *)
RECURSIVE EncodeBulkCommandAcknowledgementOccurrenceList(_)
EncodeBulkCommandAcknowledgementOccurrenceList(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeBulkCommandAcknowledgementOccurrence(Head(messages)) \o EncodeBulkCommandAcknowledgementOccurrenceList(Tail(messages))

(* As many Bulk Command Acknowledgement Occurrence as the field that counts them says *)
RECURSIVE ReadBulkCommandAcknowledgementOccurrenceList(_, _)
ReadBulkCommandAcknowledgementOccurrenceList(bytes, count) ==
    IF count = 0
    THEN Ok(<< >>, bytes)
    ELSE LET one == DecodeBulkCommandAcknowledgementOccurrence(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadBulkCommandAcknowledgementOccurrenceList(one.rest, count - 1)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Bulk Command Acknowledgement Occurrence of each kind, for the lists that carry them *)
OneBulkCommandAcknowledgementOccurrence == { ZeroBulkCommandAcknowledgementOccurrence }

(***************************************************************************)
(* Bulk Command Acknowledgement                                            *)
(***************************************************************************)

BulkCommandAcknowledgement ==
    [ outgoingMessagesHeader               : OutgoingMessagesHeader11,
      bulkCommandAcknowledgementOccurrence : SampleLists(OneBulkCommandAcknowledgementOccurrence) ]

EncodeBulkCommandAcknowledgement(message) ==
    EncodeOutgoingMessagesHeader11(message.outgoingMessagesHeader)
        \o EncodeDigits(Len(message.bulkCommandAcknowledgementOccurrence), 4)
        \o EncodeBulkCommandAcknowledgementOccurrenceList(message.bulkCommandAcknowledgementOccurrence)

DecodeBulkCommandAcknowledgement(bytes) ==
    LET outgoingMessagesHeader == DecodeOutgoingMessagesHeader11(bytes) IN IF ~outgoingMessagesHeader.ok THEN Fail ELSE
    LET numberOfCommands == ReadDigits(outgoingMessagesHeader.rest, 4) IN IF ~numberOfCommands.ok THEN Fail ELSE
    LET bulkCommandAcknowledgementOccurrence == ReadBulkCommandAcknowledgementOccurrenceList(numberOfCommands.rest, numberOfCommands.value) IN IF ~bulkCommandAcknowledgementOccurrence.ok THEN Fail ELSE
    Ok([ outgoingMessagesHeader               |-> outgoingMessagesHeader.value,
         bulkCommandAcknowledgementOccurrence |-> bulkCommandAcknowledgementOccurrence.value ], bulkCommandAcknowledgementOccurrence.rest)

ZeroBulkCommandAcknowledgement ==
    [ outgoingMessagesHeader               |-> ZeroOutgoingMessagesHeader11,
      bulkCommandAcknowledgementOccurrence |-> << >> ]

(* Bulk Command Acknowledgement at zero, then each field in turn at the values it is checked at *)
CheckedBulkCommandAcknowledgement ==
    { ZeroBulkCommandAcknowledgement }
        \cup { [ZeroBulkCommandAcknowledgement EXCEPT !.outgoingMessagesHeader = one] : one \in CheckedOutgoingMessagesHeader11 }
        \cup { [ZeroBulkCommandAcknowledgement EXCEPT !.bulkCommandAcknowledgementOccurrence = one] : one \in SampleLists(OneBulkCommandAcknowledgementOccurrence) }

(***************************************************************************)
(* Outgoing Messages Header: 22 bytes                                      *)
(***************************************************************************)

OutgoingMessagesHeader12 ==
    [ tradingEngineTimestampLocalHhmmss : Sample(6),
      userSequenceId                    : Sample(8),
      exchangeMessageId                 : Sample(6),
      gapSequenceId                     : Sample(2) ]

EncodeOutgoingMessagesHeader12(message) ==
    message.tradingEngineTimestampLocalHhmmss
        \o message.userSequenceId
        \o message.exchangeMessageId
        \o message.gapSequenceId

DecodeOutgoingMessagesHeader12(bytes) ==
    LET tradingEngineTimestampLocalHhmmss == ReadBytes(bytes, 6) IN IF ~tradingEngineTimestampLocalHhmmss.ok THEN Fail ELSE
    LET userSequenceId == ReadBytes(tradingEngineTimestampLocalHhmmss.rest, 8) IN IF ~userSequenceId.ok THEN Fail ELSE
    LET exchangeMessageId == ReadBytes(userSequenceId.rest, 6) IN IF ~exchangeMessageId.ok THEN Fail ELSE
    LET gapSequenceId == ReadBytes(exchangeMessageId.rest, 2) IN IF ~gapSequenceId.ok THEN Fail ELSE
    Ok([ tradingEngineTimestampLocalHhmmss |-> tradingEngineTimestampLocalHhmmss.value,
         userSequenceId                    |-> userSequenceId.value,
         exchangeMessageId                 |-> exchangeMessageId.value,
         gapSequenceId                     |-> gapSequenceId.value ], gapSequenceId.rest)

ZeroOutgoingMessagesHeader12 ==
    [ tradingEngineTimestampLocalHhmmss |-> [i \in 1 .. 6 |-> 0],
      userSequenceId                    |-> [i \in 1 .. 8 |-> 0],
      exchangeMessageId                 |-> [i \in 1 .. 6 |-> 0],
      gapSequenceId                     |-> [i \in 1 .. 2 |-> 0] ]

(* Outgoing Messages Header at zero, then each field in turn at the values it is checked at *)
CheckedOutgoingMessagesHeader12 ==
    { ZeroOutgoingMessagesHeader12 }
        \cup { [ZeroOutgoingMessagesHeader12 EXCEPT !.tradingEngineTimestampLocalHhmmss = one] : one \in Sample(6) }
        \cup { [ZeroOutgoingMessagesHeader12 EXCEPT !.userSequenceId = one] : one \in Sample(8) }
        \cup { [ZeroOutgoingMessagesHeader12 EXCEPT !.exchangeMessageId = one] : one \in Sample(6) }
        \cup { [ZeroOutgoingMessagesHeader12 EXCEPT !.gapSequenceId = one] : one \in Sample(2) }

(***************************************************************************)
(* Risk Limits Usage Occurrence: 28 bytes                                  *)
(***************************************************************************)

RiskLimitsUsageOccurrence ==
    [ usageTrader  : Sample(4),
      usageGroup   : Sample(2),
      usageStatus  : Sample(1),
      limitType    : Sample(1),
      currentUsage : Sample(10),
      limitValue   : Sample(10) ]

EncodeRiskLimitsUsageOccurrence(message) ==
    message.usageTrader
        \o message.usageGroup
        \o message.usageStatus
        \o message.limitType
        \o message.currentUsage
        \o message.limitValue

DecodeRiskLimitsUsageOccurrence(bytes) ==
    LET usageTrader == ReadBytes(bytes, 4) IN IF ~usageTrader.ok THEN Fail ELSE
    LET usageGroup == ReadBytes(usageTrader.rest, 2) IN IF ~usageGroup.ok THEN Fail ELSE
    LET usageStatus == ReadBytes(usageGroup.rest, 1) IN IF ~usageStatus.ok THEN Fail ELSE
    LET limitType == ReadBytes(usageStatus.rest, 1) IN IF ~limitType.ok THEN Fail ELSE
    LET currentUsage == ReadBytes(limitType.rest, 10) IN IF ~currentUsage.ok THEN Fail ELSE
    LET limitValue == ReadBytes(currentUsage.rest, 10) IN IF ~limitValue.ok THEN Fail ELSE
    Ok([ usageTrader  |-> usageTrader.value,
         usageGroup   |-> usageGroup.value,
         usageStatus  |-> usageStatus.value,
         limitType    |-> limitType.value,
         currentUsage |-> currentUsage.value,
         limitValue   |-> limitValue.value ], limitValue.rest)

ZeroRiskLimitsUsageOccurrence ==
    [ usageTrader  |-> [i \in 1 .. 4 |-> 0],
      usageGroup   |-> [i \in 1 .. 2 |-> 0],
      usageStatus  |-> [i \in 1 .. 1 |-> 0],
      limitType    |-> [i \in 1 .. 1 |-> 0],
      currentUsage |-> [i \in 1 .. 10 |-> 0],
      limitValue   |-> [i \in 1 .. 10 |-> 0] ]

(* Risk Limits Usage Occurrence at zero, then each field in turn at the values it is checked at *)
CheckedRiskLimitsUsageOccurrence ==
    { ZeroRiskLimitsUsageOccurrence }
        \cup { [ZeroRiskLimitsUsageOccurrence EXCEPT !.usageTrader = one] : one \in Sample(4) }
        \cup { [ZeroRiskLimitsUsageOccurrence EXCEPT !.usageGroup = one] : one \in Sample(2) }
        \cup { [ZeroRiskLimitsUsageOccurrence EXCEPT !.usageStatus = one] : one \in Sample(1) }
        \cup { [ZeroRiskLimitsUsageOccurrence EXCEPT !.limitType = one] : one \in Sample(1) }
        \cup { [ZeroRiskLimitsUsageOccurrence EXCEPT !.currentUsage = one] : one \in Sample(10) }
        \cup { [ZeroRiskLimitsUsageOccurrence EXCEPT !.limitValue = one] : one \in Sample(10) }

(* A run of Risk Limits Usage Occurrence, written one after another *)
RECURSIVE EncodeRiskLimitsUsageOccurrenceList(_)
EncodeRiskLimitsUsageOccurrenceList(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeRiskLimitsUsageOccurrence(Head(messages)) \o EncodeRiskLimitsUsageOccurrenceList(Tail(messages))

(* As many Risk Limits Usage Occurrence as the field that counts them says *)
RECURSIVE ReadRiskLimitsUsageOccurrenceList(_, _)
ReadRiskLimitsUsageOccurrenceList(bytes, count) ==
    IF count = 0
    THEN Ok(<< >>, bytes)
    ELSE LET one == DecodeRiskLimitsUsageOccurrence(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadRiskLimitsUsageOccurrenceList(one.rest, count - 1)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Risk Limits Usage Occurrence of each kind, for the lists that carry them *)
OneRiskLimitsUsageOccurrence == { ZeroRiskLimitsUsageOccurrence }

(***************************************************************************)
(* Risk Limits Usage                                                       *)
(***************************************************************************)

RiskLimitsUsage ==
    [ outgoingMessagesHeader    : OutgoingMessagesHeader12,
      riskLimitsUsageOccurrence : SampleLists(OneRiskLimitsUsageOccurrence) ]

EncodeRiskLimitsUsage(message) ==
    EncodeOutgoingMessagesHeader12(message.outgoingMessagesHeader)
        \o EncodeDigits(Len(message.riskLimitsUsageOccurrence), 4)
        \o EncodeRiskLimitsUsageOccurrenceList(message.riskLimitsUsageOccurrence)

DecodeRiskLimitsUsage(bytes) ==
    LET outgoingMessagesHeader == DecodeOutgoingMessagesHeader12(bytes) IN IF ~outgoingMessagesHeader.ok THEN Fail ELSE
    LET numberOfUsageBlocks == ReadDigits(outgoingMessagesHeader.rest, 4) IN IF ~numberOfUsageBlocks.ok THEN Fail ELSE
    LET riskLimitsUsageOccurrence == ReadRiskLimitsUsageOccurrenceList(numberOfUsageBlocks.rest, numberOfUsageBlocks.value) IN IF ~riskLimitsUsageOccurrence.ok THEN Fail ELSE
    Ok([ outgoingMessagesHeader    |-> outgoingMessagesHeader.value,
         riskLimitsUsageOccurrence |-> riskLimitsUsageOccurrence.value ], riskLimitsUsageOccurrence.rest)

ZeroRiskLimitsUsage ==
    [ outgoingMessagesHeader    |-> ZeroOutgoingMessagesHeader12,
      riskLimitsUsageOccurrence |-> << >> ]

(* Risk Limits Usage at zero, then each field in turn at the values it is checked at *)
CheckedRiskLimitsUsage ==
    { ZeroRiskLimitsUsage }
        \cup { [ZeroRiskLimitsUsage EXCEPT !.outgoingMessagesHeader = one] : one \in CheckedOutgoingMessagesHeader12 }
        \cup { [ZeroRiskLimitsUsage EXCEPT !.riskLimitsUsageOccurrence = one] : one \in SampleLists(OneRiskLimitsUsageOccurrence) }

(***************************************************************************)
(* Outgoing Messages Header: 22 bytes                                      *)
(***************************************************************************)

OutgoingMessagesHeader13 ==
    [ tradingEngineTimestampLocalHhmmss : Sample(6),
      userSequenceId                    : Sample(8),
      exchangeMessageId                 : Sample(6),
      gapSequenceId                     : Sample(2) ]

EncodeOutgoingMessagesHeader13(message) ==
    message.tradingEngineTimestampLocalHhmmss
        \o message.userSequenceId
        \o message.exchangeMessageId
        \o message.gapSequenceId

DecodeOutgoingMessagesHeader13(bytes) ==
    LET tradingEngineTimestampLocalHhmmss == ReadBytes(bytes, 6) IN IF ~tradingEngineTimestampLocalHhmmss.ok THEN Fail ELSE
    LET userSequenceId == ReadBytes(tradingEngineTimestampLocalHhmmss.rest, 8) IN IF ~userSequenceId.ok THEN Fail ELSE
    LET exchangeMessageId == ReadBytes(userSequenceId.rest, 6) IN IF ~exchangeMessageId.ok THEN Fail ELSE
    LET gapSequenceId == ReadBytes(exchangeMessageId.rest, 2) IN IF ~gapSequenceId.ok THEN Fail ELSE
    Ok([ tradingEngineTimestampLocalHhmmss |-> tradingEngineTimestampLocalHhmmss.value,
         userSequenceId                    |-> userSequenceId.value,
         exchangeMessageId                 |-> exchangeMessageId.value,
         gapSequenceId                     |-> gapSequenceId.value ], gapSequenceId.rest)

ZeroOutgoingMessagesHeader13 ==
    [ tradingEngineTimestampLocalHhmmss |-> [i \in 1 .. 6 |-> 0],
      userSequenceId                    |-> [i \in 1 .. 8 |-> 0],
      exchangeMessageId                 |-> [i \in 1 .. 6 |-> 0],
      gapSequenceId                     |-> [i \in 1 .. 2 |-> 0] ]

(* Outgoing Messages Header at zero, then each field in turn at the values it is checked at *)
CheckedOutgoingMessagesHeader13 ==
    { ZeroOutgoingMessagesHeader13 }
        \cup { [ZeroOutgoingMessagesHeader13 EXCEPT !.tradingEngineTimestampLocalHhmmss = one] : one \in Sample(6) }
        \cup { [ZeroOutgoingMessagesHeader13 EXCEPT !.userSequenceId = one] : one \in Sample(8) }
        \cup { [ZeroOutgoingMessagesHeader13 EXCEPT !.exchangeMessageId = one] : one \in Sample(6) }
        \cup { [ZeroOutgoingMessagesHeader13 EXCEPT !.gapSequenceId = one] : one \in Sample(2) }

(***************************************************************************)
(* Excluded Instrument Notice Occurrence: 4 bytes                          *)
(***************************************************************************)

ExcludedInstrumentNoticeOccurrence ==
    [ instrument : Sample(4) ]

EncodeExcludedInstrumentNoticeOccurrence(message) ==
    message.instrument

DecodeExcludedInstrumentNoticeOccurrence(bytes) ==
    LET instrument == ReadBytes(bytes, 4) IN IF ~instrument.ok THEN Fail ELSE
    Ok([ instrument |-> instrument.value ], instrument.rest)

ZeroExcludedInstrumentNoticeOccurrence ==
    [ instrument |-> [i \in 1 .. 4 |-> 0] ]

(* Excluded Instrument Notice Occurrence at zero, then each field in turn at the values it is checked at *)
CheckedExcludedInstrumentNoticeOccurrence ==
    { ZeroExcludedInstrumentNoticeOccurrence }
        \cup { [ZeroExcludedInstrumentNoticeOccurrence EXCEPT !.instrument = one] : one \in Sample(4) }

(* A run of Excluded Instrument Notice Occurrence, written one after another *)
RECURSIVE EncodeExcludedInstrumentNoticeOccurrenceList(_)
EncodeExcludedInstrumentNoticeOccurrenceList(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeExcludedInstrumentNoticeOccurrence(Head(messages)) \o EncodeExcludedInstrumentNoticeOccurrenceList(Tail(messages))

(* As many Excluded Instrument Notice Occurrence as the field that counts them says *)
RECURSIVE ReadExcludedInstrumentNoticeOccurrenceList(_, _)
ReadExcludedInstrumentNoticeOccurrenceList(bytes, count) ==
    IF count = 0
    THEN Ok(<< >>, bytes)
    ELSE LET one == DecodeExcludedInstrumentNoticeOccurrence(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadExcludedInstrumentNoticeOccurrenceList(one.rest, count - 1)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Excluded Instrument Notice Occurrence of each kind, for the lists that carry them *)
OneExcludedInstrumentNoticeOccurrence == { ZeroExcludedInstrumentNoticeOccurrence }

(***************************************************************************)
(* Excluded Instrument Notice                                              *)
(***************************************************************************)

ExcludedInstrumentNotice ==
    [ outgoingMessagesHeader             : OutgoingMessagesHeader13,
      group                              : Sample(2),
      filler2                            : Sample(2),
      traderId                           : Sample(8),
      filler4                            : Sample(4),
      excludedInstrumentNoticeOccurrence : SampleLists(OneExcludedInstrumentNoticeOccurrence) ]

EncodeExcludedInstrumentNotice(message) ==
    EncodeOutgoingMessagesHeader13(message.outgoingMessagesHeader)
        \o message.group
        \o message.filler2
        \o message.traderId
        \o message.filler4
        \o EncodeDigits(Len(message.excludedInstrumentNoticeOccurrence), 4)
        \o EncodeExcludedInstrumentNoticeOccurrenceList(message.excludedInstrumentNoticeOccurrence)

DecodeExcludedInstrumentNotice(bytes) ==
    LET outgoingMessagesHeader == DecodeOutgoingMessagesHeader13(bytes) IN IF ~outgoingMessagesHeader.ok THEN Fail ELSE
    LET group == ReadBytes(outgoingMessagesHeader.rest, 2) IN IF ~group.ok THEN Fail ELSE
    LET filler2 == ReadBytes(group.rest, 2) IN IF ~filler2.ok THEN Fail ELSE
    LET traderId == ReadBytes(filler2.rest, 8) IN IF ~traderId.ok THEN Fail ELSE
    LET filler4 == ReadBytes(traderId.rest, 4) IN IF ~filler4.ok THEN Fail ELSE
    LET nbOfInstruments == ReadDigits(filler4.rest, 4) IN IF ~nbOfInstruments.ok THEN Fail ELSE
    LET excludedInstrumentNoticeOccurrence == ReadExcludedInstrumentNoticeOccurrenceList(nbOfInstruments.rest, nbOfInstruments.value) IN IF ~excludedInstrumentNoticeOccurrence.ok THEN Fail ELSE
    Ok([ outgoingMessagesHeader             |-> outgoingMessagesHeader.value,
         group                              |-> group.value,
         filler2                            |-> filler2.value,
         traderId                           |-> traderId.value,
         filler4                            |-> filler4.value,
         excludedInstrumentNoticeOccurrence |-> excludedInstrumentNoticeOccurrence.value ], excludedInstrumentNoticeOccurrence.rest)

ZeroExcludedInstrumentNotice ==
    [ outgoingMessagesHeader             |-> ZeroOutgoingMessagesHeader13,
      group                              |-> [i \in 1 .. 2 |-> 0],
      filler2                            |-> [i \in 1 .. 2 |-> 0],
      traderId                           |-> [i \in 1 .. 8 |-> 0],
      filler4                            |-> [i \in 1 .. 4 |-> 0],
      excludedInstrumentNoticeOccurrence |-> << >> ]

(* Excluded Instrument Notice at zero, then each field in turn at the values it is checked at *)
CheckedExcludedInstrumentNotice ==
    { ZeroExcludedInstrumentNotice }
        \cup { [ZeroExcludedInstrumentNotice EXCEPT !.outgoingMessagesHeader = one] : one \in CheckedOutgoingMessagesHeader13 }
        \cup { [ZeroExcludedInstrumentNotice EXCEPT !.group = one] : one \in Sample(2) }
        \cup { [ZeroExcludedInstrumentNotice EXCEPT !.filler2 = one] : one \in Sample(2) }
        \cup { [ZeroExcludedInstrumentNotice EXCEPT !.traderId = one] : one \in Sample(8) }
        \cup { [ZeroExcludedInstrumentNotice EXCEPT !.filler4 = one] : one \in Sample(4) }
        \cup { [ZeroExcludedInstrumentNotice EXCEPT !.excludedInstrumentNoticeOccurrence = one] : one \in SampleLists(OneExcludedInstrumentNoticeOccurrence) }

(***************************************************************************)
(* Outgoing Messages Header: 22 bytes                                      *)
(***************************************************************************)

OutgoingMessagesHeader14 ==
    [ tradingEngineTimestampLocalHhmmss : Sample(6),
      userSequenceId                    : Sample(8),
      exchangeMessageId                 : Sample(6),
      gapSequenceId                     : Sample(2) ]

EncodeOutgoingMessagesHeader14(message) ==
    message.tradingEngineTimestampLocalHhmmss
        \o message.userSequenceId
        \o message.exchangeMessageId
        \o message.gapSequenceId

DecodeOutgoingMessagesHeader14(bytes) ==
    LET tradingEngineTimestampLocalHhmmss == ReadBytes(bytes, 6) IN IF ~tradingEngineTimestampLocalHhmmss.ok THEN Fail ELSE
    LET userSequenceId == ReadBytes(tradingEngineTimestampLocalHhmmss.rest, 8) IN IF ~userSequenceId.ok THEN Fail ELSE
    LET exchangeMessageId == ReadBytes(userSequenceId.rest, 6) IN IF ~exchangeMessageId.ok THEN Fail ELSE
    LET gapSequenceId == ReadBytes(exchangeMessageId.rest, 2) IN IF ~gapSequenceId.ok THEN Fail ELSE
    Ok([ tradingEngineTimestampLocalHhmmss |-> tradingEngineTimestampLocalHhmmss.value,
         userSequenceId                    |-> userSequenceId.value,
         exchangeMessageId                 |-> exchangeMessageId.value,
         gapSequenceId                     |-> gapSequenceId.value ], gapSequenceId.rest)

ZeroOutgoingMessagesHeader14 ==
    [ tradingEngineTimestampLocalHhmmss |-> [i \in 1 .. 6 |-> 0],
      userSequenceId                    |-> [i \in 1 .. 8 |-> 0],
      exchangeMessageId                 |-> [i \in 1 .. 6 |-> 0],
      gapSequenceId                     |-> [i \in 1 .. 2 |-> 0] ]

(* Outgoing Messages Header at zero, then each field in turn at the values it is checked at *)
CheckedOutgoingMessagesHeader14 ==
    { ZeroOutgoingMessagesHeader14 }
        \cup { [ZeroOutgoingMessagesHeader14 EXCEPT !.tradingEngineTimestampLocalHhmmss = one] : one \in Sample(6) }
        \cup { [ZeroOutgoingMessagesHeader14 EXCEPT !.userSequenceId = one] : one \in Sample(8) }
        \cup { [ZeroOutgoingMessagesHeader14 EXCEPT !.exchangeMessageId = one] : one \in Sample(6) }
        \cup { [ZeroOutgoingMessagesHeader14 EXCEPT !.gapSequenceId = one] : one \in Sample(2) }

(***************************************************************************)
(* Group State Change: 25 bytes                                            *)
(***************************************************************************)

GroupStateChange ==
    [ outgoingMessagesHeader : OutgoingMessagesHeader14,
      group                  : Sample(2),
      groupState             : Sample(1) ]

EncodeGroupStateChange(message) ==
    EncodeOutgoingMessagesHeader14(message.outgoingMessagesHeader)
        \o message.group
        \o message.groupState

DecodeGroupStateChange(bytes) ==
    LET outgoingMessagesHeader == DecodeOutgoingMessagesHeader14(bytes) IN IF ~outgoingMessagesHeader.ok THEN Fail ELSE
    LET group == ReadBytes(outgoingMessagesHeader.rest, 2) IN IF ~group.ok THEN Fail ELSE
    LET groupState == ReadBytes(group.rest, 1) IN IF ~groupState.ok THEN Fail ELSE
    Ok([ outgoingMessagesHeader |-> outgoingMessagesHeader.value,
         group                  |-> group.value,
         groupState             |-> groupState.value ], groupState.rest)

ZeroGroupStateChange ==
    [ outgoingMessagesHeader |-> ZeroOutgoingMessagesHeader14,
      group                  |-> [i \in 1 .. 2 |-> 0],
      groupState             |-> [i \in 1 .. 1 |-> 0] ]

(* Group State Change at zero, then each field in turn at the values it is checked at *)
CheckedGroupStateChange ==
    { ZeroGroupStateChange }
        \cup { [ZeroGroupStateChange EXCEPT !.outgoingMessagesHeader = one] : one \in CheckedOutgoingMessagesHeader14 }
        \cup { [ZeroGroupStateChange EXCEPT !.group = one] : one \in Sample(2) }
        \cup { [ZeroGroupStateChange EXCEPT !.groupState = one] : one \in Sample(1) }

(***************************************************************************)
(* Outgoing Messages Header: 22 bytes                                      *)
(***************************************************************************)

OutgoingMessagesHeader15 ==
    [ tradingEngineTimestampLocalHhmmss : Sample(6),
      userSequenceId                    : Sample(8),
      exchangeMessageId                 : Sample(6),
      gapSequenceId                     : Sample(2) ]

EncodeOutgoingMessagesHeader15(message) ==
    message.tradingEngineTimestampLocalHhmmss
        \o message.userSequenceId
        \o message.exchangeMessageId
        \o message.gapSequenceId

DecodeOutgoingMessagesHeader15(bytes) ==
    LET tradingEngineTimestampLocalHhmmss == ReadBytes(bytes, 6) IN IF ~tradingEngineTimestampLocalHhmmss.ok THEN Fail ELSE
    LET userSequenceId == ReadBytes(tradingEngineTimestampLocalHhmmss.rest, 8) IN IF ~userSequenceId.ok THEN Fail ELSE
    LET exchangeMessageId == ReadBytes(userSequenceId.rest, 6) IN IF ~exchangeMessageId.ok THEN Fail ELSE
    LET gapSequenceId == ReadBytes(exchangeMessageId.rest, 2) IN IF ~gapSequenceId.ok THEN Fail ELSE
    Ok([ tradingEngineTimestampLocalHhmmss |-> tradingEngineTimestampLocalHhmmss.value,
         userSequenceId                    |-> userSequenceId.value,
         exchangeMessageId                 |-> exchangeMessageId.value,
         gapSequenceId                     |-> gapSequenceId.value ], gapSequenceId.rest)

ZeroOutgoingMessagesHeader15 ==
    [ tradingEngineTimestampLocalHhmmss |-> [i \in 1 .. 6 |-> 0],
      userSequenceId                    |-> [i \in 1 .. 8 |-> 0],
      exchangeMessageId                 |-> [i \in 1 .. 6 |-> 0],
      gapSequenceId                     |-> [i \in 1 .. 2 |-> 0] ]

(* Outgoing Messages Header at zero, then each field in turn at the values it is checked at *)
CheckedOutgoingMessagesHeader15 ==
    { ZeroOutgoingMessagesHeader15 }
        \cup { [ZeroOutgoingMessagesHeader15 EXCEPT !.tradingEngineTimestampLocalHhmmss = one] : one \in Sample(6) }
        \cup { [ZeroOutgoingMessagesHeader15 EXCEPT !.userSequenceId = one] : one \in Sample(8) }
        \cup { [ZeroOutgoingMessagesHeader15 EXCEPT !.exchangeMessageId = one] : one \in Sample(6) }
        \cup { [ZeroOutgoingMessagesHeader15 EXCEPT !.gapSequenceId = one] : one \in Sample(2) }

(***************************************************************************)
(* Instrument State Change: 29 bytes                                       *)
(***************************************************************************)

InstrumentStateChange ==
    [ outgoingMessagesHeader : OutgoingMessagesHeader15,
      group                  : Sample(2),
      instrument             : Sample(4),
      instrumentState        : Sample(1) ]

EncodeInstrumentStateChange(message) ==
    EncodeOutgoingMessagesHeader15(message.outgoingMessagesHeader)
        \o message.group
        \o message.instrument
        \o message.instrumentState

DecodeInstrumentStateChange(bytes) ==
    LET outgoingMessagesHeader == DecodeOutgoingMessagesHeader15(bytes) IN IF ~outgoingMessagesHeader.ok THEN Fail ELSE
    LET group == ReadBytes(outgoingMessagesHeader.rest, 2) IN IF ~group.ok THEN Fail ELSE
    LET instrument == ReadBytes(group.rest, 4) IN IF ~instrument.ok THEN Fail ELSE
    LET instrumentState == ReadBytes(instrument.rest, 1) IN IF ~instrumentState.ok THEN Fail ELSE
    Ok([ outgoingMessagesHeader |-> outgoingMessagesHeader.value,
         group                  |-> group.value,
         instrument             |-> instrument.value,
         instrumentState        |-> instrumentState.value ], instrumentState.rest)

ZeroInstrumentStateChange ==
    [ outgoingMessagesHeader |-> ZeroOutgoingMessagesHeader15,
      group                  |-> [i \in 1 .. 2 |-> 0],
      instrument             |-> [i \in 1 .. 4 |-> 0],
      instrumentState        |-> [i \in 1 .. 1 |-> 0] ]

(* Instrument State Change at zero, then each field in turn at the values it is checked at *)
CheckedInstrumentStateChange ==
    { ZeroInstrumentStateChange }
        \cup { [ZeroInstrumentStateChange EXCEPT !.outgoingMessagesHeader = one] : one \in CheckedOutgoingMessagesHeader15 }
        \cup { [ZeroInstrumentStateChange EXCEPT !.group = one] : one \in Sample(2) }
        \cup { [ZeroInstrumentStateChange EXCEPT !.instrument = one] : one \in Sample(4) }
        \cup { [ZeroInstrumentStateChange EXCEPT !.instrumentState = one] : one \in Sample(1) }

(***************************************************************************)
(* Outgoing Messages Header: 22 bytes                                      *)
(***************************************************************************)

OutgoingMessagesHeader16 ==
    [ tradingEngineTimestampLocalHhmmss : Sample(6),
      userSequenceId                    : Sample(8),
      exchangeMessageId                 : Sample(6),
      gapSequenceId                     : Sample(2) ]

EncodeOutgoingMessagesHeader16(message) ==
    message.tradingEngineTimestampLocalHhmmss
        \o message.userSequenceId
        \o message.exchangeMessageId
        \o message.gapSequenceId

DecodeOutgoingMessagesHeader16(bytes) ==
    LET tradingEngineTimestampLocalHhmmss == ReadBytes(bytes, 6) IN IF ~tradingEngineTimestampLocalHhmmss.ok THEN Fail ELSE
    LET userSequenceId == ReadBytes(tradingEngineTimestampLocalHhmmss.rest, 8) IN IF ~userSequenceId.ok THEN Fail ELSE
    LET exchangeMessageId == ReadBytes(userSequenceId.rest, 6) IN IF ~exchangeMessageId.ok THEN Fail ELSE
    LET gapSequenceId == ReadBytes(exchangeMessageId.rest, 2) IN IF ~gapSequenceId.ok THEN Fail ELSE
    Ok([ tradingEngineTimestampLocalHhmmss |-> tradingEngineTimestampLocalHhmmss.value,
         userSequenceId                    |-> userSequenceId.value,
         exchangeMessageId                 |-> exchangeMessageId.value,
         gapSequenceId                     |-> gapSequenceId.value ], gapSequenceId.rest)

ZeroOutgoingMessagesHeader16 ==
    [ tradingEngineTimestampLocalHhmmss |-> [i \in 1 .. 6 |-> 0],
      userSequenceId                    |-> [i \in 1 .. 8 |-> 0],
      exchangeMessageId                 |-> [i \in 1 .. 6 |-> 0],
      gapSequenceId                     |-> [i \in 1 .. 2 |-> 0] ]

(* Outgoing Messages Header at zero, then each field in turn at the values it is checked at *)
CheckedOutgoingMessagesHeader16 ==
    { ZeroOutgoingMessagesHeader16 }
        \cup { [ZeroOutgoingMessagesHeader16 EXCEPT !.tradingEngineTimestampLocalHhmmss = one] : one \in Sample(6) }
        \cup { [ZeroOutgoingMessagesHeader16 EXCEPT !.userSequenceId = one] : one \in Sample(8) }
        \cup { [ZeroOutgoingMessagesHeader16 EXCEPT !.exchangeMessageId = one] : one \in Sample(6) }
        \cup { [ZeroOutgoingMessagesHeader16 EXCEPT !.gapSequenceId = one] : one \in Sample(2) }

(***************************************************************************)
(* Clearing Data: 20 bytes                                                 *)
(***************************************************************************)

ClearingData5 ==
    [ clearingInstruction : Sample(12),
      accountType         : Sample(1),
      openClose           : Sample(1),
      hedgeSpec           : Sample(1),
      filler5             : Sample(5) ]

EncodeClearingData5(message) ==
    message.clearingInstruction
        \o message.accountType
        \o message.openClose
        \o message.hedgeSpec
        \o message.filler5

DecodeClearingData5(bytes) ==
    LET clearingInstruction == ReadBytes(bytes, 12) IN IF ~clearingInstruction.ok THEN Fail ELSE
    LET accountType == ReadBytes(clearingInstruction.rest, 1) IN IF ~accountType.ok THEN Fail ELSE
    LET openClose == ReadBytes(accountType.rest, 1) IN IF ~openClose.ok THEN Fail ELSE
    LET hedgeSpec == ReadBytes(openClose.rest, 1) IN IF ~hedgeSpec.ok THEN Fail ELSE
    LET filler5 == ReadBytes(hedgeSpec.rest, 5) IN IF ~filler5.ok THEN Fail ELSE
    Ok([ clearingInstruction |-> clearingInstruction.value,
         accountType         |-> accountType.value,
         openClose           |-> openClose.value,
         hedgeSpec           |-> hedgeSpec.value,
         filler5             |-> filler5.value ], filler5.rest)

ZeroClearingData5 ==
    [ clearingInstruction |-> [i \in 1 .. 12 |-> 0],
      accountType         |-> [i \in 1 .. 1 |-> 0],
      openClose           |-> [i \in 1 .. 1 |-> 0],
      hedgeSpec           |-> [i \in 1 .. 1 |-> 0],
      filler5             |-> [i \in 1 .. 5 |-> 0] ]

(* Clearing Data at zero, then each field in turn at the values it is checked at *)
CheckedClearingData5 ==
    { ZeroClearingData5 }
        \cup { [ZeroClearingData5 EXCEPT !.clearingInstruction = one] : one \in Sample(12) }
        \cup { [ZeroClearingData5 EXCEPT !.accountType = one] : one \in Sample(1) }
        \cup { [ZeroClearingData5 EXCEPT !.openClose = one] : one \in Sample(1) }
        \cup { [ZeroClearingData5 EXCEPT !.hedgeSpec = one] : one \in Sample(1) }
        \cup { [ZeroClearingData5 EXCEPT !.filler5 = one] : one \in Sample(5) }

(***************************************************************************)
(* Owner Data: 50 bytes                                                    *)
(***************************************************************************)

OwnerData5 ==
    [ memo : Sample(50) ]

EncodeOwnerData5(message) ==
    message.memo

DecodeOwnerData5(bytes) ==
    LET memo == ReadBytes(bytes, 50) IN IF ~memo.ok THEN Fail ELSE
    Ok([ memo |-> memo.value ], memo.rest)

ZeroOwnerData5 ==
    [ memo |-> [i \in 1 .. 50 |-> 0] ]

(* Owner Data at zero, then each field in turn at the values it is checked at *)
CheckedOwnerData5 ==
    { ZeroOwnerData5 }
        \cup { [ZeroOwnerData5 EXCEPT !.memo = one] : one \in Sample(50) }

(***************************************************************************)
(* Leg Execution Notice: 235 bytes                                         *)
(***************************************************************************)

LegExecutionNotice ==
    [ outgoingMessagesHeader                      : OutgoingMessagesHeader16,
      group                                       : Sample(2),
      instrument                                  : Sample(4),
      traderId                                    : Sample(8),
      referenceIdOrderIdOrQuoteId                 : Sample(8),
      verbSide                                    : Sample(1),
      quantityTraded                              : Sample(8),
      tradePrice                                  : Sample(10),
      tradingEngineTimestampOfTheTradeLocalHhmmss : Sample(6),
      clearingData                                : ClearingData5,
      ownerData                                   : OwnerData5,
      specialTradeIndicator                       : Sample(1),
      priceType                                   : Sample(1),
      tradeType                                   : Sample(1),
      filler6                                     : Sample(6),
      tradeNumber                                 : Sample(8),
      tradeMemo                                   : Sample(50),
      originalReferenceId                         : Sample(8),
      idCodeForTheCounterpartParticipant          : Sample(4),
      strategyGroup                               : Sample(2),
      strategyInstrumentId                        : Sample(4),
      strategyVerbSide                            : Sample(1),
      strategyTradeNumber                         : Sample(8),
      legNumber                                   : Sample(2) ]

EncodeLegExecutionNotice(message) ==
    EncodeOutgoingMessagesHeader16(message.outgoingMessagesHeader)
        \o message.group
        \o message.instrument
        \o message.traderId
        \o message.referenceIdOrderIdOrQuoteId
        \o message.verbSide
        \o message.quantityTraded
        \o message.tradePrice
        \o message.tradingEngineTimestampOfTheTradeLocalHhmmss
        \o EncodeClearingData5(message.clearingData)
        \o EncodeOwnerData5(message.ownerData)
        \o message.specialTradeIndicator
        \o message.priceType
        \o message.tradeType
        \o message.filler6
        \o message.tradeNumber
        \o message.tradeMemo
        \o message.originalReferenceId
        \o message.idCodeForTheCounterpartParticipant
        \o message.strategyGroup
        \o message.strategyInstrumentId
        \o message.strategyVerbSide
        \o message.strategyTradeNumber
        \o message.legNumber

DecodeLegExecutionNotice(bytes) ==
    LET outgoingMessagesHeader == DecodeOutgoingMessagesHeader16(bytes) IN IF ~outgoingMessagesHeader.ok THEN Fail ELSE
    LET group == ReadBytes(outgoingMessagesHeader.rest, 2) IN IF ~group.ok THEN Fail ELSE
    LET instrument == ReadBytes(group.rest, 4) IN IF ~instrument.ok THEN Fail ELSE
    LET traderId == ReadBytes(instrument.rest, 8) IN IF ~traderId.ok THEN Fail ELSE
    LET referenceIdOrderIdOrQuoteId == ReadBytes(traderId.rest, 8) IN IF ~referenceIdOrderIdOrQuoteId.ok THEN Fail ELSE
    LET verbSide == ReadBytes(referenceIdOrderIdOrQuoteId.rest, 1) IN IF ~verbSide.ok THEN Fail ELSE
    LET quantityTraded == ReadBytes(verbSide.rest, 8) IN IF ~quantityTraded.ok THEN Fail ELSE
    LET tradePrice == ReadBytes(quantityTraded.rest, 10) IN IF ~tradePrice.ok THEN Fail ELSE
    LET tradingEngineTimestampOfTheTradeLocalHhmmss == ReadBytes(tradePrice.rest, 6) IN IF ~tradingEngineTimestampOfTheTradeLocalHhmmss.ok THEN Fail ELSE
    LET clearingData == DecodeClearingData5(tradingEngineTimestampOfTheTradeLocalHhmmss.rest) IN IF ~clearingData.ok THEN Fail ELSE
    LET ownerData == DecodeOwnerData5(clearingData.rest) IN IF ~ownerData.ok THEN Fail ELSE
    LET specialTradeIndicator == ReadBytes(ownerData.rest, 1) IN IF ~specialTradeIndicator.ok THEN Fail ELSE
    LET priceType == ReadBytes(specialTradeIndicator.rest, 1) IN IF ~priceType.ok THEN Fail ELSE
    LET tradeType == ReadBytes(priceType.rest, 1) IN IF ~tradeType.ok THEN Fail ELSE
    LET filler6 == ReadBytes(tradeType.rest, 6) IN IF ~filler6.ok THEN Fail ELSE
    LET tradeNumber == ReadBytes(filler6.rest, 8) IN IF ~tradeNumber.ok THEN Fail ELSE
    LET tradeMemo == ReadBytes(tradeNumber.rest, 50) IN IF ~tradeMemo.ok THEN Fail ELSE
    LET originalReferenceId == ReadBytes(tradeMemo.rest, 8) IN IF ~originalReferenceId.ok THEN Fail ELSE
    LET idCodeForTheCounterpartParticipant == ReadBytes(originalReferenceId.rest, 4) IN IF ~idCodeForTheCounterpartParticipant.ok THEN Fail ELSE
    LET strategyGroup == ReadBytes(idCodeForTheCounterpartParticipant.rest, 2) IN IF ~strategyGroup.ok THEN Fail ELSE
    LET strategyInstrumentId == ReadBytes(strategyGroup.rest, 4) IN IF ~strategyInstrumentId.ok THEN Fail ELSE
    LET strategyVerbSide == ReadBytes(strategyInstrumentId.rest, 1) IN IF ~strategyVerbSide.ok THEN Fail ELSE
    LET strategyTradeNumber == ReadBytes(strategyVerbSide.rest, 8) IN IF ~strategyTradeNumber.ok THEN Fail ELSE
    LET legNumber == ReadBytes(strategyTradeNumber.rest, 2) IN IF ~legNumber.ok THEN Fail ELSE
    Ok([ outgoingMessagesHeader                      |-> outgoingMessagesHeader.value,
         group                                       |-> group.value,
         instrument                                  |-> instrument.value,
         traderId                                    |-> traderId.value,
         referenceIdOrderIdOrQuoteId                 |-> referenceIdOrderIdOrQuoteId.value,
         verbSide                                    |-> verbSide.value,
         quantityTraded                              |-> quantityTraded.value,
         tradePrice                                  |-> tradePrice.value,
         tradingEngineTimestampOfTheTradeLocalHhmmss |-> tradingEngineTimestampOfTheTradeLocalHhmmss.value,
         clearingData                                |-> clearingData.value,
         ownerData                                   |-> ownerData.value,
         specialTradeIndicator                       |-> specialTradeIndicator.value,
         priceType                                   |-> priceType.value,
         tradeType                                   |-> tradeType.value,
         filler6                                     |-> filler6.value,
         tradeNumber                                 |-> tradeNumber.value,
         tradeMemo                                   |-> tradeMemo.value,
         originalReferenceId                         |-> originalReferenceId.value,
         idCodeForTheCounterpartParticipant          |-> idCodeForTheCounterpartParticipant.value,
         strategyGroup                               |-> strategyGroup.value,
         strategyInstrumentId                        |-> strategyInstrumentId.value,
         strategyVerbSide                            |-> strategyVerbSide.value,
         strategyTradeNumber                         |-> strategyTradeNumber.value,
         legNumber                                   |-> legNumber.value ], legNumber.rest)

ZeroLegExecutionNotice ==
    [ outgoingMessagesHeader                      |-> ZeroOutgoingMessagesHeader16,
      group                                       |-> [i \in 1 .. 2 |-> 0],
      instrument                                  |-> [i \in 1 .. 4 |-> 0],
      traderId                                    |-> [i \in 1 .. 8 |-> 0],
      referenceIdOrderIdOrQuoteId                 |-> [i \in 1 .. 8 |-> 0],
      verbSide                                    |-> [i \in 1 .. 1 |-> 0],
      quantityTraded                              |-> [i \in 1 .. 8 |-> 0],
      tradePrice                                  |-> [i \in 1 .. 10 |-> 0],
      tradingEngineTimestampOfTheTradeLocalHhmmss |-> [i \in 1 .. 6 |-> 0],
      clearingData                                |-> ZeroClearingData5,
      ownerData                                   |-> ZeroOwnerData5,
      specialTradeIndicator                       |-> [i \in 1 .. 1 |-> 0],
      priceType                                   |-> [i \in 1 .. 1 |-> 0],
      tradeType                                   |-> [i \in 1 .. 1 |-> 0],
      filler6                                     |-> [i \in 1 .. 6 |-> 0],
      tradeNumber                                 |-> [i \in 1 .. 8 |-> 0],
      tradeMemo                                   |-> [i \in 1 .. 50 |-> 0],
      originalReferenceId                         |-> [i \in 1 .. 8 |-> 0],
      idCodeForTheCounterpartParticipant          |-> [i \in 1 .. 4 |-> 0],
      strategyGroup                               |-> [i \in 1 .. 2 |-> 0],
      strategyInstrumentId                        |-> [i \in 1 .. 4 |-> 0],
      strategyVerbSide                            |-> [i \in 1 .. 1 |-> 0],
      strategyTradeNumber                         |-> [i \in 1 .. 8 |-> 0],
      legNumber                                   |-> [i \in 1 .. 2 |-> 0] ]

(* Leg Execution Notice at zero, then each field in turn at the values it is checked at *)
CheckedLegExecutionNotice ==
    { ZeroLegExecutionNotice }
        \cup { [ZeroLegExecutionNotice EXCEPT !.outgoingMessagesHeader = one] : one \in CheckedOutgoingMessagesHeader16 }
        \cup { [ZeroLegExecutionNotice EXCEPT !.group = one] : one \in Sample(2) }
        \cup { [ZeroLegExecutionNotice EXCEPT !.instrument = one] : one \in Sample(4) }
        \cup { [ZeroLegExecutionNotice EXCEPT !.traderId = one] : one \in Sample(8) }
        \cup { [ZeroLegExecutionNotice EXCEPT !.referenceIdOrderIdOrQuoteId = one] : one \in Sample(8) }
        \cup { [ZeroLegExecutionNotice EXCEPT !.verbSide = one] : one \in Sample(1) }
        \cup { [ZeroLegExecutionNotice EXCEPT !.quantityTraded = one] : one \in Sample(8) }
        \cup { [ZeroLegExecutionNotice EXCEPT !.tradePrice = one] : one \in Sample(10) }
        \cup { [ZeroLegExecutionNotice EXCEPT !.tradingEngineTimestampOfTheTradeLocalHhmmss = one] : one \in Sample(6) }
        \cup { [ZeroLegExecutionNotice EXCEPT !.clearingData = one] : one \in CheckedClearingData5 }
        \cup { [ZeroLegExecutionNotice EXCEPT !.ownerData = one] : one \in CheckedOwnerData5 }
        \cup { [ZeroLegExecutionNotice EXCEPT !.specialTradeIndicator = one] : one \in Sample(1) }
        \cup { [ZeroLegExecutionNotice EXCEPT !.priceType = one] : one \in Sample(1) }
        \cup { [ZeroLegExecutionNotice EXCEPT !.tradeType = one] : one \in Sample(1) }
        \cup { [ZeroLegExecutionNotice EXCEPT !.filler6 = one] : one \in Sample(6) }
        \cup { [ZeroLegExecutionNotice EXCEPT !.tradeNumber = one] : one \in Sample(8) }
        \cup { [ZeroLegExecutionNotice EXCEPT !.tradeMemo = one] : one \in Sample(50) }
        \cup { [ZeroLegExecutionNotice EXCEPT !.originalReferenceId = one] : one \in Sample(8) }
        \cup { [ZeroLegExecutionNotice EXCEPT !.idCodeForTheCounterpartParticipant = one] : one \in Sample(4) }
        \cup { [ZeroLegExecutionNotice EXCEPT !.strategyGroup = one] : one \in Sample(2) }
        \cup { [ZeroLegExecutionNotice EXCEPT !.strategyInstrumentId = one] : one \in Sample(4) }
        \cup { [ZeroLegExecutionNotice EXCEPT !.strategyVerbSide = one] : one \in Sample(1) }
        \cup { [ZeroLegExecutionNotice EXCEPT !.strategyTradeNumber = one] : one \in Sample(8) }
        \cup { [ZeroLegExecutionNotice EXCEPT !.legNumber = one] : one \in Sample(2) }

(***************************************************************************)
(* Outgoing Messages Header: 22 bytes                                      *)
(***************************************************************************)

OutgoingMessagesHeader17 ==
    [ tradingEngineTimestampLocalHhmmss : Sample(6),
      userSequenceId                    : Sample(8),
      exchangeMessageId                 : Sample(6),
      gapSequenceId                     : Sample(2) ]

EncodeOutgoingMessagesHeader17(message) ==
    message.tradingEngineTimestampLocalHhmmss
        \o message.userSequenceId
        \o message.exchangeMessageId
        \o message.gapSequenceId

DecodeOutgoingMessagesHeader17(bytes) ==
    LET tradingEngineTimestampLocalHhmmss == ReadBytes(bytes, 6) IN IF ~tradingEngineTimestampLocalHhmmss.ok THEN Fail ELSE
    LET userSequenceId == ReadBytes(tradingEngineTimestampLocalHhmmss.rest, 8) IN IF ~userSequenceId.ok THEN Fail ELSE
    LET exchangeMessageId == ReadBytes(userSequenceId.rest, 6) IN IF ~exchangeMessageId.ok THEN Fail ELSE
    LET gapSequenceId == ReadBytes(exchangeMessageId.rest, 2) IN IF ~gapSequenceId.ok THEN Fail ELSE
    Ok([ tradingEngineTimestampLocalHhmmss |-> tradingEngineTimestampLocalHhmmss.value,
         userSequenceId                    |-> userSequenceId.value,
         exchangeMessageId                 |-> exchangeMessageId.value,
         gapSequenceId                     |-> gapSequenceId.value ], gapSequenceId.rest)

ZeroOutgoingMessagesHeader17 ==
    [ tradingEngineTimestampLocalHhmmss |-> [i \in 1 .. 6 |-> 0],
      userSequenceId                    |-> [i \in 1 .. 8 |-> 0],
      exchangeMessageId                 |-> [i \in 1 .. 6 |-> 0],
      gapSequenceId                     |-> [i \in 1 .. 2 |-> 0] ]

(* Outgoing Messages Header at zero, then each field in turn at the values it is checked at *)
CheckedOutgoingMessagesHeader17 ==
    { ZeroOutgoingMessagesHeader17 }
        \cup { [ZeroOutgoingMessagesHeader17 EXCEPT !.tradingEngineTimestampLocalHhmmss = one] : one \in Sample(6) }
        \cup { [ZeroOutgoingMessagesHeader17 EXCEPT !.userSequenceId = one] : one \in Sample(8) }
        \cup { [ZeroOutgoingMessagesHeader17 EXCEPT !.exchangeMessageId = one] : one \in Sample(6) }
        \cup { [ZeroOutgoingMessagesHeader17 EXCEPT !.gapSequenceId = one] : one \in Sample(2) }

(***************************************************************************)
(* Counterpart Owner Data: 50 bytes                                        *)
(***************************************************************************)

CounterpartOwnerData ==
    [ memo : Sample(50) ]

EncodeCounterpartOwnerData(message) ==
    message.memo

DecodeCounterpartOwnerData(bytes) ==
    LET memo == ReadBytes(bytes, 50) IN IF ~memo.ok THEN Fail ELSE
    Ok([ memo |-> memo.value ], memo.rest)

ZeroCounterpartOwnerData ==
    [ memo |-> [i \in 1 .. 50 |-> 0] ]

(* Counterpart Owner Data at zero, then each field in turn at the values it is checked at *)
CheckedCounterpartOwnerData ==
    { ZeroCounterpartOwnerData }
        \cup { [ZeroCounterpartOwnerData EXCEPT !.memo = one] : one \in Sample(50) }

(***************************************************************************)
(* Overstepped Order Or Quote Notice: 112 bytes                            *)
(***************************************************************************)

OversteppedOrderOrQuoteNotice ==
    [ outgoingMessagesHeader : OutgoingMessagesHeader17,
      group                  : Sample(2),
      instrument             : Sample(4),
      verb                   : Sample(1),
      orderType              : Sample(1),
      traderId               : Sample(8),
      orderId                : Sample(8),
      counterpartTraderId    : Sample(8),
      counterpartOrderId     : Sample(8),
      counterpartOwnerData   : CounterpartOwnerData ]

EncodeOversteppedOrderOrQuoteNotice(message) ==
    EncodeOutgoingMessagesHeader17(message.outgoingMessagesHeader)
        \o message.group
        \o message.instrument
        \o message.verb
        \o message.orderType
        \o message.traderId
        \o message.orderId
        \o message.counterpartTraderId
        \o message.counterpartOrderId
        \o EncodeCounterpartOwnerData(message.counterpartOwnerData)

DecodeOversteppedOrderOrQuoteNotice(bytes) ==
    LET outgoingMessagesHeader == DecodeOutgoingMessagesHeader17(bytes) IN IF ~outgoingMessagesHeader.ok THEN Fail ELSE
    LET group == ReadBytes(outgoingMessagesHeader.rest, 2) IN IF ~group.ok THEN Fail ELSE
    LET instrument == ReadBytes(group.rest, 4) IN IF ~instrument.ok THEN Fail ELSE
    LET verb == ReadBytes(instrument.rest, 1) IN IF ~verb.ok THEN Fail ELSE
    LET orderType == ReadBytes(verb.rest, 1) IN IF ~orderType.ok THEN Fail ELSE
    LET traderId == ReadBytes(orderType.rest, 8) IN IF ~traderId.ok THEN Fail ELSE
    LET orderId == ReadBytes(traderId.rest, 8) IN IF ~orderId.ok THEN Fail ELSE
    LET counterpartTraderId == ReadBytes(orderId.rest, 8) IN IF ~counterpartTraderId.ok THEN Fail ELSE
    LET counterpartOrderId == ReadBytes(counterpartTraderId.rest, 8) IN IF ~counterpartOrderId.ok THEN Fail ELSE
    LET counterpartOwnerData == DecodeCounterpartOwnerData(counterpartOrderId.rest) IN IF ~counterpartOwnerData.ok THEN Fail ELSE
    Ok([ outgoingMessagesHeader |-> outgoingMessagesHeader.value,
         group                  |-> group.value,
         instrument             |-> instrument.value,
         verb                   |-> verb.value,
         orderType              |-> orderType.value,
         traderId               |-> traderId.value,
         orderId                |-> orderId.value,
         counterpartTraderId    |-> counterpartTraderId.value,
         counterpartOrderId     |-> counterpartOrderId.value,
         counterpartOwnerData   |-> counterpartOwnerData.value ], counterpartOwnerData.rest)

ZeroOversteppedOrderOrQuoteNotice ==
    [ outgoingMessagesHeader |-> ZeroOutgoingMessagesHeader17,
      group                  |-> [i \in 1 .. 2 |-> 0],
      instrument             |-> [i \in 1 .. 4 |-> 0],
      verb                   |-> [i \in 1 .. 1 |-> 0],
      orderType              |-> [i \in 1 .. 1 |-> 0],
      traderId               |-> [i \in 1 .. 8 |-> 0],
      orderId                |-> [i \in 1 .. 8 |-> 0],
      counterpartTraderId    |-> [i \in 1 .. 8 |-> 0],
      counterpartOrderId     |-> [i \in 1 .. 8 |-> 0],
      counterpartOwnerData   |-> ZeroCounterpartOwnerData ]

(* Overstepped Order Or Quote Notice at zero, then each field in turn at the values it is checked at *)
CheckedOversteppedOrderOrQuoteNotice ==
    { ZeroOversteppedOrderOrQuoteNotice }
        \cup { [ZeroOversteppedOrderOrQuoteNotice EXCEPT !.outgoingMessagesHeader = one] : one \in CheckedOutgoingMessagesHeader17 }
        \cup { [ZeroOversteppedOrderOrQuoteNotice EXCEPT !.group = one] : one \in Sample(2) }
        \cup { [ZeroOversteppedOrderOrQuoteNotice EXCEPT !.instrument = one] : one \in Sample(4) }
        \cup { [ZeroOversteppedOrderOrQuoteNotice EXCEPT !.verb = one] : one \in Sample(1) }
        \cup { [ZeroOversteppedOrderOrQuoteNotice EXCEPT !.orderType = one] : one \in Sample(1) }
        \cup { [ZeroOversteppedOrderOrQuoteNotice EXCEPT !.traderId = one] : one \in Sample(8) }
        \cup { [ZeroOversteppedOrderOrQuoteNotice EXCEPT !.orderId = one] : one \in Sample(8) }
        \cup { [ZeroOversteppedOrderOrQuoteNotice EXCEPT !.counterpartTraderId = one] : one \in Sample(8) }
        \cup { [ZeroOversteppedOrderOrQuoteNotice EXCEPT !.counterpartOrderId = one] : one \in Sample(8) }
        \cup { [ZeroOversteppedOrderOrQuoteNotice EXCEPT !.counterpartOwnerData = one] : one \in CheckedCounterpartOwnerData }

(***************************************************************************)
(* Outgoing Messages Header: 22 bytes                                      *)
(***************************************************************************)

OutgoingMessagesHeader18 ==
    [ tradingEngineTimestampLocalHhmmss : Sample(6),
      userSequenceId                    : Sample(8),
      exchangeMessageId                 : Sample(6),
      gapSequenceId                     : Sample(2) ]

EncodeOutgoingMessagesHeader18(message) ==
    message.tradingEngineTimestampLocalHhmmss
        \o message.userSequenceId
        \o message.exchangeMessageId
        \o message.gapSequenceId

DecodeOutgoingMessagesHeader18(bytes) ==
    LET tradingEngineTimestampLocalHhmmss == ReadBytes(bytes, 6) IN IF ~tradingEngineTimestampLocalHhmmss.ok THEN Fail ELSE
    LET userSequenceId == ReadBytes(tradingEngineTimestampLocalHhmmss.rest, 8) IN IF ~userSequenceId.ok THEN Fail ELSE
    LET exchangeMessageId == ReadBytes(userSequenceId.rest, 6) IN IF ~exchangeMessageId.ok THEN Fail ELSE
    LET gapSequenceId == ReadBytes(exchangeMessageId.rest, 2) IN IF ~gapSequenceId.ok THEN Fail ELSE
    Ok([ tradingEngineTimestampLocalHhmmss |-> tradingEngineTimestampLocalHhmmss.value,
         userSequenceId                    |-> userSequenceId.value,
         exchangeMessageId                 |-> exchangeMessageId.value,
         gapSequenceId                     |-> gapSequenceId.value ], gapSequenceId.rest)

ZeroOutgoingMessagesHeader18 ==
    [ tradingEngineTimestampLocalHhmmss |-> [i \in 1 .. 6 |-> 0],
      userSequenceId                    |-> [i \in 1 .. 8 |-> 0],
      exchangeMessageId                 |-> [i \in 1 .. 6 |-> 0],
      gapSequenceId                     |-> [i \in 1 .. 2 |-> 0] ]

(* Outgoing Messages Header at zero, then each field in turn at the values it is checked at *)
CheckedOutgoingMessagesHeader18 ==
    { ZeroOutgoingMessagesHeader18 }
        \cup { [ZeroOutgoingMessagesHeader18 EXCEPT !.tradingEngineTimestampLocalHhmmss = one] : one \in Sample(6) }
        \cup { [ZeroOutgoingMessagesHeader18 EXCEPT !.userSequenceId = one] : one \in Sample(8) }
        \cup { [ZeroOutgoingMessagesHeader18 EXCEPT !.exchangeMessageId = one] : one \in Sample(6) }
        \cup { [ZeroOutgoingMessagesHeader18 EXCEPT !.gapSequenceId = one] : one \in Sample(2) }

(***************************************************************************)
(* Cancellation Of All Quotes Notice: 37 bytes                             *)
(***************************************************************************)

CancellationOfAllQuotesNotice ==
    [ outgoingMessagesHeader : OutgoingMessagesHeader18,
      group                  : Sample(2),
      instrument             : Sample(4),
      traderId               : Sample(8),
      cancelReason           : Sample(1) ]

EncodeCancellationOfAllQuotesNotice(message) ==
    EncodeOutgoingMessagesHeader18(message.outgoingMessagesHeader)
        \o message.group
        \o message.instrument
        \o message.traderId
        \o message.cancelReason

DecodeCancellationOfAllQuotesNotice(bytes) ==
    LET outgoingMessagesHeader == DecodeOutgoingMessagesHeader18(bytes) IN IF ~outgoingMessagesHeader.ok THEN Fail ELSE
    LET group == ReadBytes(outgoingMessagesHeader.rest, 2) IN IF ~group.ok THEN Fail ELSE
    LET instrument == ReadBytes(group.rest, 4) IN IF ~instrument.ok THEN Fail ELSE
    LET traderId == ReadBytes(instrument.rest, 8) IN IF ~traderId.ok THEN Fail ELSE
    LET cancelReason == ReadBytes(traderId.rest, 1) IN IF ~cancelReason.ok THEN Fail ELSE
    Ok([ outgoingMessagesHeader |-> outgoingMessagesHeader.value,
         group                  |-> group.value,
         instrument             |-> instrument.value,
         traderId               |-> traderId.value,
         cancelReason           |-> cancelReason.value ], cancelReason.rest)

ZeroCancellationOfAllQuotesNotice ==
    [ outgoingMessagesHeader |-> ZeroOutgoingMessagesHeader18,
      group                  |-> [i \in 1 .. 2 |-> 0],
      instrument             |-> [i \in 1 .. 4 |-> 0],
      traderId               |-> [i \in 1 .. 8 |-> 0],
      cancelReason           |-> [i \in 1 .. 1 |-> 0] ]

(* Cancellation Of All Quotes Notice at zero, then each field in turn at the values it is checked at *)
CheckedCancellationOfAllQuotesNotice ==
    { ZeroCancellationOfAllQuotesNotice }
        \cup { [ZeroCancellationOfAllQuotesNotice EXCEPT !.outgoingMessagesHeader = one] : one \in CheckedOutgoingMessagesHeader18 }
        \cup { [ZeroCancellationOfAllQuotesNotice EXCEPT !.group = one] : one \in Sample(2) }
        \cup { [ZeroCancellationOfAllQuotesNotice EXCEPT !.instrument = one] : one \in Sample(4) }
        \cup { [ZeroCancellationOfAllQuotesNotice EXCEPT !.traderId = one] : one \in Sample(8) }
        \cup { [ZeroCancellationOfAllQuotesNotice EXCEPT !.cancelReason = one] : one \in Sample(1) }

(***************************************************************************)
(* Outgoing Messages Header: 22 bytes                                      *)
(***************************************************************************)

OutgoingMessagesHeader19 ==
    [ tradingEngineTimestampLocalHhmmss : Sample(6),
      userSequenceId                    : Sample(8),
      exchangeMessageId                 : Sample(6),
      gapSequenceId                     : Sample(2) ]

EncodeOutgoingMessagesHeader19(message) ==
    message.tradingEngineTimestampLocalHhmmss
        \o message.userSequenceId
        \o message.exchangeMessageId
        \o message.gapSequenceId

DecodeOutgoingMessagesHeader19(bytes) ==
    LET tradingEngineTimestampLocalHhmmss == ReadBytes(bytes, 6) IN IF ~tradingEngineTimestampLocalHhmmss.ok THEN Fail ELSE
    LET userSequenceId == ReadBytes(tradingEngineTimestampLocalHhmmss.rest, 8) IN IF ~userSequenceId.ok THEN Fail ELSE
    LET exchangeMessageId == ReadBytes(userSequenceId.rest, 6) IN IF ~exchangeMessageId.ok THEN Fail ELSE
    LET gapSequenceId == ReadBytes(exchangeMessageId.rest, 2) IN IF ~gapSequenceId.ok THEN Fail ELSE
    Ok([ tradingEngineTimestampLocalHhmmss |-> tradingEngineTimestampLocalHhmmss.value,
         userSequenceId                    |-> userSequenceId.value,
         exchangeMessageId                 |-> exchangeMessageId.value,
         gapSequenceId                     |-> gapSequenceId.value ], gapSequenceId.rest)

ZeroOutgoingMessagesHeader19 ==
    [ tradingEngineTimestampLocalHhmmss |-> [i \in 1 .. 6 |-> 0],
      userSequenceId                    |-> [i \in 1 .. 8 |-> 0],
      exchangeMessageId                 |-> [i \in 1 .. 6 |-> 0],
      gapSequenceId                     |-> [i \in 1 .. 2 |-> 0] ]

(* Outgoing Messages Header at zero, then each field in turn at the values it is checked at *)
CheckedOutgoingMessagesHeader19 ==
    { ZeroOutgoingMessagesHeader19 }
        \cup { [ZeroOutgoingMessagesHeader19 EXCEPT !.tradingEngineTimestampLocalHhmmss = one] : one \in Sample(6) }
        \cup { [ZeroOutgoingMessagesHeader19 EXCEPT !.userSequenceId = one] : one \in Sample(8) }
        \cup { [ZeroOutgoingMessagesHeader19 EXCEPT !.exchangeMessageId = one] : one \in Sample(6) }
        \cup { [ZeroOutgoingMessagesHeader19 EXCEPT !.gapSequenceId = one] : one \in Sample(2) }

(***************************************************************************)
(* Clearing Data: 20 bytes                                                 *)
(***************************************************************************)

ClearingData6 ==
    [ clearingInstruction : Sample(12),
      accountType         : Sample(1),
      openClose           : Sample(1),
      hedgeSpec           : Sample(1),
      filler5             : Sample(5) ]

EncodeClearingData6(message) ==
    message.clearingInstruction
        \o message.accountType
        \o message.openClose
        \o message.hedgeSpec
        \o message.filler5

DecodeClearingData6(bytes) ==
    LET clearingInstruction == ReadBytes(bytes, 12) IN IF ~clearingInstruction.ok THEN Fail ELSE
    LET accountType == ReadBytes(clearingInstruction.rest, 1) IN IF ~accountType.ok THEN Fail ELSE
    LET openClose == ReadBytes(accountType.rest, 1) IN IF ~openClose.ok THEN Fail ELSE
    LET hedgeSpec == ReadBytes(openClose.rest, 1) IN IF ~hedgeSpec.ok THEN Fail ELSE
    LET filler5 == ReadBytes(hedgeSpec.rest, 5) IN IF ~filler5.ok THEN Fail ELSE
    Ok([ clearingInstruction |-> clearingInstruction.value,
         accountType         |-> accountType.value,
         openClose           |-> openClose.value,
         hedgeSpec           |-> hedgeSpec.value,
         filler5             |-> filler5.value ], filler5.rest)

ZeroClearingData6 ==
    [ clearingInstruction |-> [i \in 1 .. 12 |-> 0],
      accountType         |-> [i \in 1 .. 1 |-> 0],
      openClose           |-> [i \in 1 .. 1 |-> 0],
      hedgeSpec           |-> [i \in 1 .. 1 |-> 0],
      filler5             |-> [i \in 1 .. 5 |-> 0] ]

(* Clearing Data at zero, then each field in turn at the values it is checked at *)
CheckedClearingData6 ==
    { ZeroClearingData6 }
        \cup { [ZeroClearingData6 EXCEPT !.clearingInstruction = one] : one \in Sample(12) }
        \cup { [ZeroClearingData6 EXCEPT !.accountType = one] : one \in Sample(1) }
        \cup { [ZeroClearingData6 EXCEPT !.openClose = one] : one \in Sample(1) }
        \cup { [ZeroClearingData6 EXCEPT !.hedgeSpec = one] : one \in Sample(1) }
        \cup { [ZeroClearingData6 EXCEPT !.filler5 = one] : one \in Sample(5) }

(***************************************************************************)
(* Owner Data: 50 bytes                                                    *)
(***************************************************************************)

OwnerData6 ==
    [ memo : Sample(50) ]

EncodeOwnerData6(message) ==
    message.memo

DecodeOwnerData6(bytes) ==
    LET memo == ReadBytes(bytes, 50) IN IF ~memo.ok THEN Fail ELSE
    Ok([ memo |-> memo.value ], memo.rest)

ZeroOwnerData6 ==
    [ memo |-> [i \in 1 .. 50 |-> 0] ]

(* Owner Data at zero, then each field in turn at the values it is checked at *)
CheckedOwnerData6 ==
    { ZeroOwnerData6 }
        \cup { [ZeroOwnerData6 EXCEPT !.memo = one] : one \in Sample(50) }

(***************************************************************************)
(* Execution Notice: 218 bytes                                             *)
(***************************************************************************)

ExecutionNotice ==
    [ outgoingMessagesHeader                      : OutgoingMessagesHeader19,
      group                                       : Sample(2),
      instrument                                  : Sample(4),
      traderId                                    : Sample(8),
      referenceIdOrderIdOrQuoteId                 : Sample(8),
      verbSide                                    : Sample(1),
      quantityTraded                              : Sample(8),
      tradePrice                                  : Sample(10),
      tradingEngineTimestampOfTheTradeLocalHhmmss : Sample(6),
      clearingData                                : ClearingData6,
      ownerData                                   : OwnerData6,
      specialTradeIndicator                       : Sample(1),
      priceType                                   : Sample(1),
      tradeType                                   : Sample(1),
      filler6                                     : Sample(6),
      tradeNumber                                 : Sample(8),
      tradeMemo                                   : Sample(50),
      originalReferenceId                         : Sample(8),
      idCodeForTheCounterpartParticipant          : Sample(4) ]

EncodeExecutionNotice(message) ==
    EncodeOutgoingMessagesHeader19(message.outgoingMessagesHeader)
        \o message.group
        \o message.instrument
        \o message.traderId
        \o message.referenceIdOrderIdOrQuoteId
        \o message.verbSide
        \o message.quantityTraded
        \o message.tradePrice
        \o message.tradingEngineTimestampOfTheTradeLocalHhmmss
        \o EncodeClearingData6(message.clearingData)
        \o EncodeOwnerData6(message.ownerData)
        \o message.specialTradeIndicator
        \o message.priceType
        \o message.tradeType
        \o message.filler6
        \o message.tradeNumber
        \o message.tradeMemo
        \o message.originalReferenceId
        \o message.idCodeForTheCounterpartParticipant

DecodeExecutionNotice(bytes) ==
    LET outgoingMessagesHeader == DecodeOutgoingMessagesHeader19(bytes) IN IF ~outgoingMessagesHeader.ok THEN Fail ELSE
    LET group == ReadBytes(outgoingMessagesHeader.rest, 2) IN IF ~group.ok THEN Fail ELSE
    LET instrument == ReadBytes(group.rest, 4) IN IF ~instrument.ok THEN Fail ELSE
    LET traderId == ReadBytes(instrument.rest, 8) IN IF ~traderId.ok THEN Fail ELSE
    LET referenceIdOrderIdOrQuoteId == ReadBytes(traderId.rest, 8) IN IF ~referenceIdOrderIdOrQuoteId.ok THEN Fail ELSE
    LET verbSide == ReadBytes(referenceIdOrderIdOrQuoteId.rest, 1) IN IF ~verbSide.ok THEN Fail ELSE
    LET quantityTraded == ReadBytes(verbSide.rest, 8) IN IF ~quantityTraded.ok THEN Fail ELSE
    LET tradePrice == ReadBytes(quantityTraded.rest, 10) IN IF ~tradePrice.ok THEN Fail ELSE
    LET tradingEngineTimestampOfTheTradeLocalHhmmss == ReadBytes(tradePrice.rest, 6) IN IF ~tradingEngineTimestampOfTheTradeLocalHhmmss.ok THEN Fail ELSE
    LET clearingData == DecodeClearingData6(tradingEngineTimestampOfTheTradeLocalHhmmss.rest) IN IF ~clearingData.ok THEN Fail ELSE
    LET ownerData == DecodeOwnerData6(clearingData.rest) IN IF ~ownerData.ok THEN Fail ELSE
    LET specialTradeIndicator == ReadBytes(ownerData.rest, 1) IN IF ~specialTradeIndicator.ok THEN Fail ELSE
    LET priceType == ReadBytes(specialTradeIndicator.rest, 1) IN IF ~priceType.ok THEN Fail ELSE
    LET tradeType == ReadBytes(priceType.rest, 1) IN IF ~tradeType.ok THEN Fail ELSE
    LET filler6 == ReadBytes(tradeType.rest, 6) IN IF ~filler6.ok THEN Fail ELSE
    LET tradeNumber == ReadBytes(filler6.rest, 8) IN IF ~tradeNumber.ok THEN Fail ELSE
    LET tradeMemo == ReadBytes(tradeNumber.rest, 50) IN IF ~tradeMemo.ok THEN Fail ELSE
    LET originalReferenceId == ReadBytes(tradeMemo.rest, 8) IN IF ~originalReferenceId.ok THEN Fail ELSE
    LET idCodeForTheCounterpartParticipant == ReadBytes(originalReferenceId.rest, 4) IN IF ~idCodeForTheCounterpartParticipant.ok THEN Fail ELSE
    Ok([ outgoingMessagesHeader                      |-> outgoingMessagesHeader.value,
         group                                       |-> group.value,
         instrument                                  |-> instrument.value,
         traderId                                    |-> traderId.value,
         referenceIdOrderIdOrQuoteId                 |-> referenceIdOrderIdOrQuoteId.value,
         verbSide                                    |-> verbSide.value,
         quantityTraded                              |-> quantityTraded.value,
         tradePrice                                  |-> tradePrice.value,
         tradingEngineTimestampOfTheTradeLocalHhmmss |-> tradingEngineTimestampOfTheTradeLocalHhmmss.value,
         clearingData                                |-> clearingData.value,
         ownerData                                   |-> ownerData.value,
         specialTradeIndicator                       |-> specialTradeIndicator.value,
         priceType                                   |-> priceType.value,
         tradeType                                   |-> tradeType.value,
         filler6                                     |-> filler6.value,
         tradeNumber                                 |-> tradeNumber.value,
         tradeMemo                                   |-> tradeMemo.value,
         originalReferenceId                         |-> originalReferenceId.value,
         idCodeForTheCounterpartParticipant          |-> idCodeForTheCounterpartParticipant.value ], idCodeForTheCounterpartParticipant.rest)

ZeroExecutionNotice ==
    [ outgoingMessagesHeader                      |-> ZeroOutgoingMessagesHeader19,
      group                                       |-> [i \in 1 .. 2 |-> 0],
      instrument                                  |-> [i \in 1 .. 4 |-> 0],
      traderId                                    |-> [i \in 1 .. 8 |-> 0],
      referenceIdOrderIdOrQuoteId                 |-> [i \in 1 .. 8 |-> 0],
      verbSide                                    |-> [i \in 1 .. 1 |-> 0],
      quantityTraded                              |-> [i \in 1 .. 8 |-> 0],
      tradePrice                                  |-> [i \in 1 .. 10 |-> 0],
      tradingEngineTimestampOfTheTradeLocalHhmmss |-> [i \in 1 .. 6 |-> 0],
      clearingData                                |-> ZeroClearingData6,
      ownerData                                   |-> ZeroOwnerData6,
      specialTradeIndicator                       |-> [i \in 1 .. 1 |-> 0],
      priceType                                   |-> [i \in 1 .. 1 |-> 0],
      tradeType                                   |-> [i \in 1 .. 1 |-> 0],
      filler6                                     |-> [i \in 1 .. 6 |-> 0],
      tradeNumber                                 |-> [i \in 1 .. 8 |-> 0],
      tradeMemo                                   |-> [i \in 1 .. 50 |-> 0],
      originalReferenceId                         |-> [i \in 1 .. 8 |-> 0],
      idCodeForTheCounterpartParticipant          |-> [i \in 1 .. 4 |-> 0] ]

(* Execution Notice at zero, then each field in turn at the values it is checked at *)
CheckedExecutionNotice ==
    { ZeroExecutionNotice }
        \cup { [ZeroExecutionNotice EXCEPT !.outgoingMessagesHeader = one] : one \in CheckedOutgoingMessagesHeader19 }
        \cup { [ZeroExecutionNotice EXCEPT !.group = one] : one \in Sample(2) }
        \cup { [ZeroExecutionNotice EXCEPT !.instrument = one] : one \in Sample(4) }
        \cup { [ZeroExecutionNotice EXCEPT !.traderId = one] : one \in Sample(8) }
        \cup { [ZeroExecutionNotice EXCEPT !.referenceIdOrderIdOrQuoteId = one] : one \in Sample(8) }
        \cup { [ZeroExecutionNotice EXCEPT !.verbSide = one] : one \in Sample(1) }
        \cup { [ZeroExecutionNotice EXCEPT !.quantityTraded = one] : one \in Sample(8) }
        \cup { [ZeroExecutionNotice EXCEPT !.tradePrice = one] : one \in Sample(10) }
        \cup { [ZeroExecutionNotice EXCEPT !.tradingEngineTimestampOfTheTradeLocalHhmmss = one] : one \in Sample(6) }
        \cup { [ZeroExecutionNotice EXCEPT !.clearingData = one] : one \in CheckedClearingData6 }
        \cup { [ZeroExecutionNotice EXCEPT !.ownerData = one] : one \in CheckedOwnerData6 }
        \cup { [ZeroExecutionNotice EXCEPT !.specialTradeIndicator = one] : one \in Sample(1) }
        \cup { [ZeroExecutionNotice EXCEPT !.priceType = one] : one \in Sample(1) }
        \cup { [ZeroExecutionNotice EXCEPT !.tradeType = one] : one \in Sample(1) }
        \cup { [ZeroExecutionNotice EXCEPT !.filler6 = one] : one \in Sample(6) }
        \cup { [ZeroExecutionNotice EXCEPT !.tradeNumber = one] : one \in Sample(8) }
        \cup { [ZeroExecutionNotice EXCEPT !.tradeMemo = one] : one \in Sample(50) }
        \cup { [ZeroExecutionNotice EXCEPT !.originalReferenceId = one] : one \in Sample(8) }
        \cup { [ZeroExecutionNotice EXCEPT !.idCodeForTheCounterpartParticipant = one] : one \in Sample(4) }

(***************************************************************************)
(* Outgoing Messages Header: 22 bytes                                      *)
(***************************************************************************)

OutgoingMessagesHeader20 ==
    [ tradingEngineTimestampLocalHhmmss : Sample(6),
      userSequenceId                    : Sample(8),
      exchangeMessageId                 : Sample(6),
      gapSequenceId                     : Sample(2) ]

EncodeOutgoingMessagesHeader20(message) ==
    message.tradingEngineTimestampLocalHhmmss
        \o message.userSequenceId
        \o message.exchangeMessageId
        \o message.gapSequenceId

DecodeOutgoingMessagesHeader20(bytes) ==
    LET tradingEngineTimestampLocalHhmmss == ReadBytes(bytes, 6) IN IF ~tradingEngineTimestampLocalHhmmss.ok THEN Fail ELSE
    LET userSequenceId == ReadBytes(tradingEngineTimestampLocalHhmmss.rest, 8) IN IF ~userSequenceId.ok THEN Fail ELSE
    LET exchangeMessageId == ReadBytes(userSequenceId.rest, 6) IN IF ~exchangeMessageId.ok THEN Fail ELSE
    LET gapSequenceId == ReadBytes(exchangeMessageId.rest, 2) IN IF ~gapSequenceId.ok THEN Fail ELSE
    Ok([ tradingEngineTimestampLocalHhmmss |-> tradingEngineTimestampLocalHhmmss.value,
         userSequenceId                    |-> userSequenceId.value,
         exchangeMessageId                 |-> exchangeMessageId.value,
         gapSequenceId                     |-> gapSequenceId.value ], gapSequenceId.rest)

ZeroOutgoingMessagesHeader20 ==
    [ tradingEngineTimestampLocalHhmmss |-> [i \in 1 .. 6 |-> 0],
      userSequenceId                    |-> [i \in 1 .. 8 |-> 0],
      exchangeMessageId                 |-> [i \in 1 .. 6 |-> 0],
      gapSequenceId                     |-> [i \in 1 .. 2 |-> 0] ]

(* Outgoing Messages Header at zero, then each field in turn at the values it is checked at *)
CheckedOutgoingMessagesHeader20 ==
    { ZeroOutgoingMessagesHeader20 }
        \cup { [ZeroOutgoingMessagesHeader20 EXCEPT !.tradingEngineTimestampLocalHhmmss = one] : one \in Sample(6) }
        \cup { [ZeroOutgoingMessagesHeader20 EXCEPT !.userSequenceId = one] : one \in Sample(8) }
        \cup { [ZeroOutgoingMessagesHeader20 EXCEPT !.exchangeMessageId = one] : one \in Sample(6) }
        \cup { [ZeroOutgoingMessagesHeader20 EXCEPT !.gapSequenceId = one] : one \in Sample(2) }

(***************************************************************************)
(* Clearing Data: 20 bytes                                                 *)
(***************************************************************************)

ClearingData7 ==
    [ clearingInstruction : Sample(12),
      accountType         : Sample(1),
      openClose           : Sample(1),
      hedgeSpec           : Sample(1),
      filler5             : Sample(5) ]

EncodeClearingData7(message) ==
    message.clearingInstruction
        \o message.accountType
        \o message.openClose
        \o message.hedgeSpec
        \o message.filler5

DecodeClearingData7(bytes) ==
    LET clearingInstruction == ReadBytes(bytes, 12) IN IF ~clearingInstruction.ok THEN Fail ELSE
    LET accountType == ReadBytes(clearingInstruction.rest, 1) IN IF ~accountType.ok THEN Fail ELSE
    LET openClose == ReadBytes(accountType.rest, 1) IN IF ~openClose.ok THEN Fail ELSE
    LET hedgeSpec == ReadBytes(openClose.rest, 1) IN IF ~hedgeSpec.ok THEN Fail ELSE
    LET filler5 == ReadBytes(hedgeSpec.rest, 5) IN IF ~filler5.ok THEN Fail ELSE
    Ok([ clearingInstruction |-> clearingInstruction.value,
         accountType         |-> accountType.value,
         openClose           |-> openClose.value,
         hedgeSpec           |-> hedgeSpec.value,
         filler5             |-> filler5.value ], filler5.rest)

ZeroClearingData7 ==
    [ clearingInstruction |-> [i \in 1 .. 12 |-> 0],
      accountType         |-> [i \in 1 .. 1 |-> 0],
      openClose           |-> [i \in 1 .. 1 |-> 0],
      hedgeSpec           |-> [i \in 1 .. 1 |-> 0],
      filler5             |-> [i \in 1 .. 5 |-> 0] ]

(* Clearing Data at zero, then each field in turn at the values it is checked at *)
CheckedClearingData7 ==
    { ZeroClearingData7 }
        \cup { [ZeroClearingData7 EXCEPT !.clearingInstruction = one] : one \in Sample(12) }
        \cup { [ZeroClearingData7 EXCEPT !.accountType = one] : one \in Sample(1) }
        \cup { [ZeroClearingData7 EXCEPT !.openClose = one] : one \in Sample(1) }
        \cup { [ZeroClearingData7 EXCEPT !.hedgeSpec = one] : one \in Sample(1) }
        \cup { [ZeroClearingData7 EXCEPT !.filler5 = one] : one \in Sample(5) }

(***************************************************************************)
(* Owner Data: 50 bytes                                                    *)
(***************************************************************************)

OwnerData7 ==
    [ memo : Sample(50) ]

EncodeOwnerData7(message) ==
    message.memo

DecodeOwnerData7(bytes) ==
    LET memo == ReadBytes(bytes, 50) IN IF ~memo.ok THEN Fail ELSE
    Ok([ memo |-> memo.value ], memo.rest)

ZeroOwnerData7 ==
    [ memo |-> [i \in 1 .. 50 |-> 0] ]

(* Owner Data at zero, then each field in turn at the values it is checked at *)
CheckedOwnerData7 ==
    { ZeroOwnerData7 }
        \cup { [ZeroOwnerData7 EXCEPT !.memo = one] : one \in Sample(50) }

(***************************************************************************)
(* Execution Cancellation Notice: 218 bytes                                *)
(***************************************************************************)

ExecutionCancellationNotice ==
    [ outgoingMessagesHeader                      : OutgoingMessagesHeader20,
      group                                       : Sample(2),
      instrument                                  : Sample(4),
      traderId                                    : Sample(8),
      referenceIdOrderIdOrQuoteId                 : Sample(8),
      verbSide                                    : Sample(1),
      quantityTraded                              : Sample(8),
      tradePrice                                  : Sample(10),
      tradingEngineTimestampOfTheTradeLocalHhmmss : Sample(6),
      clearingData                                : ClearingData7,
      ownerData                                   : OwnerData7,
      specialTradeIndicator                       : Sample(1),
      priceType                                   : Sample(1),
      tradeType                                   : Sample(1),
      filler6                                     : Sample(6),
      tradeNumber                                 : Sample(8),
      tradeMemo                                   : Sample(50),
      originalReferenceId                         : Sample(8),
      idCodeForTheCounterpartParticipant          : Sample(4) ]

EncodeExecutionCancellationNotice(message) ==
    EncodeOutgoingMessagesHeader20(message.outgoingMessagesHeader)
        \o message.group
        \o message.instrument
        \o message.traderId
        \o message.referenceIdOrderIdOrQuoteId
        \o message.verbSide
        \o message.quantityTraded
        \o message.tradePrice
        \o message.tradingEngineTimestampOfTheTradeLocalHhmmss
        \o EncodeClearingData7(message.clearingData)
        \o EncodeOwnerData7(message.ownerData)
        \o message.specialTradeIndicator
        \o message.priceType
        \o message.tradeType
        \o message.filler6
        \o message.tradeNumber
        \o message.tradeMemo
        \o message.originalReferenceId
        \o message.idCodeForTheCounterpartParticipant

DecodeExecutionCancellationNotice(bytes) ==
    LET outgoingMessagesHeader == DecodeOutgoingMessagesHeader20(bytes) IN IF ~outgoingMessagesHeader.ok THEN Fail ELSE
    LET group == ReadBytes(outgoingMessagesHeader.rest, 2) IN IF ~group.ok THEN Fail ELSE
    LET instrument == ReadBytes(group.rest, 4) IN IF ~instrument.ok THEN Fail ELSE
    LET traderId == ReadBytes(instrument.rest, 8) IN IF ~traderId.ok THEN Fail ELSE
    LET referenceIdOrderIdOrQuoteId == ReadBytes(traderId.rest, 8) IN IF ~referenceIdOrderIdOrQuoteId.ok THEN Fail ELSE
    LET verbSide == ReadBytes(referenceIdOrderIdOrQuoteId.rest, 1) IN IF ~verbSide.ok THEN Fail ELSE
    LET quantityTraded == ReadBytes(verbSide.rest, 8) IN IF ~quantityTraded.ok THEN Fail ELSE
    LET tradePrice == ReadBytes(quantityTraded.rest, 10) IN IF ~tradePrice.ok THEN Fail ELSE
    LET tradingEngineTimestampOfTheTradeLocalHhmmss == ReadBytes(tradePrice.rest, 6) IN IF ~tradingEngineTimestampOfTheTradeLocalHhmmss.ok THEN Fail ELSE
    LET clearingData == DecodeClearingData7(tradingEngineTimestampOfTheTradeLocalHhmmss.rest) IN IF ~clearingData.ok THEN Fail ELSE
    LET ownerData == DecodeOwnerData7(clearingData.rest) IN IF ~ownerData.ok THEN Fail ELSE
    LET specialTradeIndicator == ReadBytes(ownerData.rest, 1) IN IF ~specialTradeIndicator.ok THEN Fail ELSE
    LET priceType == ReadBytes(specialTradeIndicator.rest, 1) IN IF ~priceType.ok THEN Fail ELSE
    LET tradeType == ReadBytes(priceType.rest, 1) IN IF ~tradeType.ok THEN Fail ELSE
    LET filler6 == ReadBytes(tradeType.rest, 6) IN IF ~filler6.ok THEN Fail ELSE
    LET tradeNumber == ReadBytes(filler6.rest, 8) IN IF ~tradeNumber.ok THEN Fail ELSE
    LET tradeMemo == ReadBytes(tradeNumber.rest, 50) IN IF ~tradeMemo.ok THEN Fail ELSE
    LET originalReferenceId == ReadBytes(tradeMemo.rest, 8) IN IF ~originalReferenceId.ok THEN Fail ELSE
    LET idCodeForTheCounterpartParticipant == ReadBytes(originalReferenceId.rest, 4) IN IF ~idCodeForTheCounterpartParticipant.ok THEN Fail ELSE
    Ok([ outgoingMessagesHeader                      |-> outgoingMessagesHeader.value,
         group                                       |-> group.value,
         instrument                                  |-> instrument.value,
         traderId                                    |-> traderId.value,
         referenceIdOrderIdOrQuoteId                 |-> referenceIdOrderIdOrQuoteId.value,
         verbSide                                    |-> verbSide.value,
         quantityTraded                              |-> quantityTraded.value,
         tradePrice                                  |-> tradePrice.value,
         tradingEngineTimestampOfTheTradeLocalHhmmss |-> tradingEngineTimestampOfTheTradeLocalHhmmss.value,
         clearingData                                |-> clearingData.value,
         ownerData                                   |-> ownerData.value,
         specialTradeIndicator                       |-> specialTradeIndicator.value,
         priceType                                   |-> priceType.value,
         tradeType                                   |-> tradeType.value,
         filler6                                     |-> filler6.value,
         tradeNumber                                 |-> tradeNumber.value,
         tradeMemo                                   |-> tradeMemo.value,
         originalReferenceId                         |-> originalReferenceId.value,
         idCodeForTheCounterpartParticipant          |-> idCodeForTheCounterpartParticipant.value ], idCodeForTheCounterpartParticipant.rest)

ZeroExecutionCancellationNotice ==
    [ outgoingMessagesHeader                      |-> ZeroOutgoingMessagesHeader20,
      group                                       |-> [i \in 1 .. 2 |-> 0],
      instrument                                  |-> [i \in 1 .. 4 |-> 0],
      traderId                                    |-> [i \in 1 .. 8 |-> 0],
      referenceIdOrderIdOrQuoteId                 |-> [i \in 1 .. 8 |-> 0],
      verbSide                                    |-> [i \in 1 .. 1 |-> 0],
      quantityTraded                              |-> [i \in 1 .. 8 |-> 0],
      tradePrice                                  |-> [i \in 1 .. 10 |-> 0],
      tradingEngineTimestampOfTheTradeLocalHhmmss |-> [i \in 1 .. 6 |-> 0],
      clearingData                                |-> ZeroClearingData7,
      ownerData                                   |-> ZeroOwnerData7,
      specialTradeIndicator                       |-> [i \in 1 .. 1 |-> 0],
      priceType                                   |-> [i \in 1 .. 1 |-> 0],
      tradeType                                   |-> [i \in 1 .. 1 |-> 0],
      filler6                                     |-> [i \in 1 .. 6 |-> 0],
      tradeNumber                                 |-> [i \in 1 .. 8 |-> 0],
      tradeMemo                                   |-> [i \in 1 .. 50 |-> 0],
      originalReferenceId                         |-> [i \in 1 .. 8 |-> 0],
      idCodeForTheCounterpartParticipant          |-> [i \in 1 .. 4 |-> 0] ]

(* Execution Cancellation Notice at zero, then each field in turn at the values it is checked at *)
CheckedExecutionCancellationNotice ==
    { ZeroExecutionCancellationNotice }
        \cup { [ZeroExecutionCancellationNotice EXCEPT !.outgoingMessagesHeader = one] : one \in CheckedOutgoingMessagesHeader20 }
        \cup { [ZeroExecutionCancellationNotice EXCEPT !.group = one] : one \in Sample(2) }
        \cup { [ZeroExecutionCancellationNotice EXCEPT !.instrument = one] : one \in Sample(4) }
        \cup { [ZeroExecutionCancellationNotice EXCEPT !.traderId = one] : one \in Sample(8) }
        \cup { [ZeroExecutionCancellationNotice EXCEPT !.referenceIdOrderIdOrQuoteId = one] : one \in Sample(8) }
        \cup { [ZeroExecutionCancellationNotice EXCEPT !.verbSide = one] : one \in Sample(1) }
        \cup { [ZeroExecutionCancellationNotice EXCEPT !.quantityTraded = one] : one \in Sample(8) }
        \cup { [ZeroExecutionCancellationNotice EXCEPT !.tradePrice = one] : one \in Sample(10) }
        \cup { [ZeroExecutionCancellationNotice EXCEPT !.tradingEngineTimestampOfTheTradeLocalHhmmss = one] : one \in Sample(6) }
        \cup { [ZeroExecutionCancellationNotice EXCEPT !.clearingData = one] : one \in CheckedClearingData7 }
        \cup { [ZeroExecutionCancellationNotice EXCEPT !.ownerData = one] : one \in CheckedOwnerData7 }
        \cup { [ZeroExecutionCancellationNotice EXCEPT !.specialTradeIndicator = one] : one \in Sample(1) }
        \cup { [ZeroExecutionCancellationNotice EXCEPT !.priceType = one] : one \in Sample(1) }
        \cup { [ZeroExecutionCancellationNotice EXCEPT !.tradeType = one] : one \in Sample(1) }
        \cup { [ZeroExecutionCancellationNotice EXCEPT !.filler6 = one] : one \in Sample(6) }
        \cup { [ZeroExecutionCancellationNotice EXCEPT !.tradeNumber = one] : one \in Sample(8) }
        \cup { [ZeroExecutionCancellationNotice EXCEPT !.tradeMemo = one] : one \in Sample(50) }
        \cup { [ZeroExecutionCancellationNotice EXCEPT !.originalReferenceId = one] : one \in Sample(8) }
        \cup { [ZeroExecutionCancellationNotice EXCEPT !.idCodeForTheCounterpartParticipant = one] : one \in Sample(4) }

(***************************************************************************)
(* Outgoing Messages Header: 22 bytes                                      *)
(***************************************************************************)

OutgoingMessagesHeader21 ==
    [ tradingEngineTimestampLocalHhmmss : Sample(6),
      userSequenceId                    : Sample(8),
      exchangeMessageId                 : Sample(6),
      gapSequenceId                     : Sample(2) ]

EncodeOutgoingMessagesHeader21(message) ==
    message.tradingEngineTimestampLocalHhmmss
        \o message.userSequenceId
        \o message.exchangeMessageId
        \o message.gapSequenceId

DecodeOutgoingMessagesHeader21(bytes) ==
    LET tradingEngineTimestampLocalHhmmss == ReadBytes(bytes, 6) IN IF ~tradingEngineTimestampLocalHhmmss.ok THEN Fail ELSE
    LET userSequenceId == ReadBytes(tradingEngineTimestampLocalHhmmss.rest, 8) IN IF ~userSequenceId.ok THEN Fail ELSE
    LET exchangeMessageId == ReadBytes(userSequenceId.rest, 6) IN IF ~exchangeMessageId.ok THEN Fail ELSE
    LET gapSequenceId == ReadBytes(exchangeMessageId.rest, 2) IN IF ~gapSequenceId.ok THEN Fail ELSE
    Ok([ tradingEngineTimestampLocalHhmmss |-> tradingEngineTimestampLocalHhmmss.value,
         userSequenceId                    |-> userSequenceId.value,
         exchangeMessageId                 |-> exchangeMessageId.value,
         gapSequenceId                     |-> gapSequenceId.value ], gapSequenceId.rest)

ZeroOutgoingMessagesHeader21 ==
    [ tradingEngineTimestampLocalHhmmss |-> [i \in 1 .. 6 |-> 0],
      userSequenceId                    |-> [i \in 1 .. 8 |-> 0],
      exchangeMessageId                 |-> [i \in 1 .. 6 |-> 0],
      gapSequenceId                     |-> [i \in 1 .. 2 |-> 0] ]

(* Outgoing Messages Header at zero, then each field in turn at the values it is checked at *)
CheckedOutgoingMessagesHeader21 ==
    { ZeroOutgoingMessagesHeader21 }
        \cup { [ZeroOutgoingMessagesHeader21 EXCEPT !.tradingEngineTimestampLocalHhmmss = one] : one \in Sample(6) }
        \cup { [ZeroOutgoingMessagesHeader21 EXCEPT !.userSequenceId = one] : one \in Sample(8) }
        \cup { [ZeroOutgoingMessagesHeader21 EXCEPT !.exchangeMessageId = one] : one \in Sample(6) }
        \cup { [ZeroOutgoingMessagesHeader21 EXCEPT !.gapSequenceId = one] : one \in Sample(2) }

(***************************************************************************)
(* Clearing Data: 20 bytes                                                 *)
(***************************************************************************)

ClearingData8 ==
    [ clearingInstruction : Sample(12),
      accountType         : Sample(1),
      openClose           : Sample(1),
      hedgeSpec           : Sample(1),
      filler5             : Sample(5) ]

EncodeClearingData8(message) ==
    message.clearingInstruction
        \o message.accountType
        \o message.openClose
        \o message.hedgeSpec
        \o message.filler5

DecodeClearingData8(bytes) ==
    LET clearingInstruction == ReadBytes(bytes, 12) IN IF ~clearingInstruction.ok THEN Fail ELSE
    LET accountType == ReadBytes(clearingInstruction.rest, 1) IN IF ~accountType.ok THEN Fail ELSE
    LET openClose == ReadBytes(accountType.rest, 1) IN IF ~openClose.ok THEN Fail ELSE
    LET hedgeSpec == ReadBytes(openClose.rest, 1) IN IF ~hedgeSpec.ok THEN Fail ELSE
    LET filler5 == ReadBytes(hedgeSpec.rest, 5) IN IF ~filler5.ok THEN Fail ELSE
    Ok([ clearingInstruction |-> clearingInstruction.value,
         accountType         |-> accountType.value,
         openClose           |-> openClose.value,
         hedgeSpec           |-> hedgeSpec.value,
         filler5             |-> filler5.value ], filler5.rest)

ZeroClearingData8 ==
    [ clearingInstruction |-> [i \in 1 .. 12 |-> 0],
      accountType         |-> [i \in 1 .. 1 |-> 0],
      openClose           |-> [i \in 1 .. 1 |-> 0],
      hedgeSpec           |-> [i \in 1 .. 1 |-> 0],
      filler5             |-> [i \in 1 .. 5 |-> 0] ]

(* Clearing Data at zero, then each field in turn at the values it is checked at *)
CheckedClearingData8 ==
    { ZeroClearingData8 }
        \cup { [ZeroClearingData8 EXCEPT !.clearingInstruction = one] : one \in Sample(12) }
        \cup { [ZeroClearingData8 EXCEPT !.accountType = one] : one \in Sample(1) }
        \cup { [ZeroClearingData8 EXCEPT !.openClose = one] : one \in Sample(1) }
        \cup { [ZeroClearingData8 EXCEPT !.hedgeSpec = one] : one \in Sample(1) }
        \cup { [ZeroClearingData8 EXCEPT !.filler5 = one] : one \in Sample(5) }

(***************************************************************************)
(* Owner Data: 50 bytes                                                    *)
(***************************************************************************)

OwnerData8 ==
    [ memo : Sample(50) ]

EncodeOwnerData8(message) ==
    message.memo

DecodeOwnerData8(bytes) ==
    LET memo == ReadBytes(bytes, 50) IN IF ~memo.ok THEN Fail ELSE
    Ok([ memo |-> memo.value ], memo.rest)

ZeroOwnerData8 ==
    [ memo |-> [i \in 1 .. 50 |-> 0] ]

(* Owner Data at zero, then each field in turn at the values it is checked at *)
CheckedOwnerData8 ==
    { ZeroOwnerData8 }
        \cup { [ZeroOwnerData8 EXCEPT !.memo = one] : one \in Sample(50) }

(***************************************************************************)
(* Leg Execution Cancellation Notice: 235 bytes                            *)
(***************************************************************************)

LegExecutionCancellationNotice ==
    [ outgoingMessagesHeader                      : OutgoingMessagesHeader21,
      group                                       : Sample(2),
      instrument                                  : Sample(4),
      traderId                                    : Sample(8),
      referenceIdOrderIdOrQuoteId                 : Sample(8),
      verbSide                                    : Sample(1),
      quantityTraded                              : Sample(8),
      tradePrice                                  : Sample(10),
      tradingEngineTimestampOfTheTradeLocalHhmmss : Sample(6),
      clearingData                                : ClearingData8,
      ownerData                                   : OwnerData8,
      specialTradeIndicator                       : Sample(1),
      priceType                                   : Sample(1),
      tradeType                                   : Sample(1),
      filler6                                     : Sample(6),
      tradeNumber                                 : Sample(8),
      tradeMemo                                   : Sample(50),
      originalReferenceId                         : Sample(8),
      idCodeForTheCounterpartParticipant          : Sample(4),
      strategyGroup                               : Sample(2),
      strategyInstrumentId                        : Sample(4),
      strategyVerbSide                            : Sample(1),
      strategyTradeNumber                         : Sample(8),
      legNumber                                   : Sample(2) ]

EncodeLegExecutionCancellationNotice(message) ==
    EncodeOutgoingMessagesHeader21(message.outgoingMessagesHeader)
        \o message.group
        \o message.instrument
        \o message.traderId
        \o message.referenceIdOrderIdOrQuoteId
        \o message.verbSide
        \o message.quantityTraded
        \o message.tradePrice
        \o message.tradingEngineTimestampOfTheTradeLocalHhmmss
        \o EncodeClearingData8(message.clearingData)
        \o EncodeOwnerData8(message.ownerData)
        \o message.specialTradeIndicator
        \o message.priceType
        \o message.tradeType
        \o message.filler6
        \o message.tradeNumber
        \o message.tradeMemo
        \o message.originalReferenceId
        \o message.idCodeForTheCounterpartParticipant
        \o message.strategyGroup
        \o message.strategyInstrumentId
        \o message.strategyVerbSide
        \o message.strategyTradeNumber
        \o message.legNumber

DecodeLegExecutionCancellationNotice(bytes) ==
    LET outgoingMessagesHeader == DecodeOutgoingMessagesHeader21(bytes) IN IF ~outgoingMessagesHeader.ok THEN Fail ELSE
    LET group == ReadBytes(outgoingMessagesHeader.rest, 2) IN IF ~group.ok THEN Fail ELSE
    LET instrument == ReadBytes(group.rest, 4) IN IF ~instrument.ok THEN Fail ELSE
    LET traderId == ReadBytes(instrument.rest, 8) IN IF ~traderId.ok THEN Fail ELSE
    LET referenceIdOrderIdOrQuoteId == ReadBytes(traderId.rest, 8) IN IF ~referenceIdOrderIdOrQuoteId.ok THEN Fail ELSE
    LET verbSide == ReadBytes(referenceIdOrderIdOrQuoteId.rest, 1) IN IF ~verbSide.ok THEN Fail ELSE
    LET quantityTraded == ReadBytes(verbSide.rest, 8) IN IF ~quantityTraded.ok THEN Fail ELSE
    LET tradePrice == ReadBytes(quantityTraded.rest, 10) IN IF ~tradePrice.ok THEN Fail ELSE
    LET tradingEngineTimestampOfTheTradeLocalHhmmss == ReadBytes(tradePrice.rest, 6) IN IF ~tradingEngineTimestampOfTheTradeLocalHhmmss.ok THEN Fail ELSE
    LET clearingData == DecodeClearingData8(tradingEngineTimestampOfTheTradeLocalHhmmss.rest) IN IF ~clearingData.ok THEN Fail ELSE
    LET ownerData == DecodeOwnerData8(clearingData.rest) IN IF ~ownerData.ok THEN Fail ELSE
    LET specialTradeIndicator == ReadBytes(ownerData.rest, 1) IN IF ~specialTradeIndicator.ok THEN Fail ELSE
    LET priceType == ReadBytes(specialTradeIndicator.rest, 1) IN IF ~priceType.ok THEN Fail ELSE
    LET tradeType == ReadBytes(priceType.rest, 1) IN IF ~tradeType.ok THEN Fail ELSE
    LET filler6 == ReadBytes(tradeType.rest, 6) IN IF ~filler6.ok THEN Fail ELSE
    LET tradeNumber == ReadBytes(filler6.rest, 8) IN IF ~tradeNumber.ok THEN Fail ELSE
    LET tradeMemo == ReadBytes(tradeNumber.rest, 50) IN IF ~tradeMemo.ok THEN Fail ELSE
    LET originalReferenceId == ReadBytes(tradeMemo.rest, 8) IN IF ~originalReferenceId.ok THEN Fail ELSE
    LET idCodeForTheCounterpartParticipant == ReadBytes(originalReferenceId.rest, 4) IN IF ~idCodeForTheCounterpartParticipant.ok THEN Fail ELSE
    LET strategyGroup == ReadBytes(idCodeForTheCounterpartParticipant.rest, 2) IN IF ~strategyGroup.ok THEN Fail ELSE
    LET strategyInstrumentId == ReadBytes(strategyGroup.rest, 4) IN IF ~strategyInstrumentId.ok THEN Fail ELSE
    LET strategyVerbSide == ReadBytes(strategyInstrumentId.rest, 1) IN IF ~strategyVerbSide.ok THEN Fail ELSE
    LET strategyTradeNumber == ReadBytes(strategyVerbSide.rest, 8) IN IF ~strategyTradeNumber.ok THEN Fail ELSE
    LET legNumber == ReadBytes(strategyTradeNumber.rest, 2) IN IF ~legNumber.ok THEN Fail ELSE
    Ok([ outgoingMessagesHeader                      |-> outgoingMessagesHeader.value,
         group                                       |-> group.value,
         instrument                                  |-> instrument.value,
         traderId                                    |-> traderId.value,
         referenceIdOrderIdOrQuoteId                 |-> referenceIdOrderIdOrQuoteId.value,
         verbSide                                    |-> verbSide.value,
         quantityTraded                              |-> quantityTraded.value,
         tradePrice                                  |-> tradePrice.value,
         tradingEngineTimestampOfTheTradeLocalHhmmss |-> tradingEngineTimestampOfTheTradeLocalHhmmss.value,
         clearingData                                |-> clearingData.value,
         ownerData                                   |-> ownerData.value,
         specialTradeIndicator                       |-> specialTradeIndicator.value,
         priceType                                   |-> priceType.value,
         tradeType                                   |-> tradeType.value,
         filler6                                     |-> filler6.value,
         tradeNumber                                 |-> tradeNumber.value,
         tradeMemo                                   |-> tradeMemo.value,
         originalReferenceId                         |-> originalReferenceId.value,
         idCodeForTheCounterpartParticipant          |-> idCodeForTheCounterpartParticipant.value,
         strategyGroup                               |-> strategyGroup.value,
         strategyInstrumentId                        |-> strategyInstrumentId.value,
         strategyVerbSide                            |-> strategyVerbSide.value,
         strategyTradeNumber                         |-> strategyTradeNumber.value,
         legNumber                                   |-> legNumber.value ], legNumber.rest)

ZeroLegExecutionCancellationNotice ==
    [ outgoingMessagesHeader                      |-> ZeroOutgoingMessagesHeader21,
      group                                       |-> [i \in 1 .. 2 |-> 0],
      instrument                                  |-> [i \in 1 .. 4 |-> 0],
      traderId                                    |-> [i \in 1 .. 8 |-> 0],
      referenceIdOrderIdOrQuoteId                 |-> [i \in 1 .. 8 |-> 0],
      verbSide                                    |-> [i \in 1 .. 1 |-> 0],
      quantityTraded                              |-> [i \in 1 .. 8 |-> 0],
      tradePrice                                  |-> [i \in 1 .. 10 |-> 0],
      tradingEngineTimestampOfTheTradeLocalHhmmss |-> [i \in 1 .. 6 |-> 0],
      clearingData                                |-> ZeroClearingData8,
      ownerData                                   |-> ZeroOwnerData8,
      specialTradeIndicator                       |-> [i \in 1 .. 1 |-> 0],
      priceType                                   |-> [i \in 1 .. 1 |-> 0],
      tradeType                                   |-> [i \in 1 .. 1 |-> 0],
      filler6                                     |-> [i \in 1 .. 6 |-> 0],
      tradeNumber                                 |-> [i \in 1 .. 8 |-> 0],
      tradeMemo                                   |-> [i \in 1 .. 50 |-> 0],
      originalReferenceId                         |-> [i \in 1 .. 8 |-> 0],
      idCodeForTheCounterpartParticipant          |-> [i \in 1 .. 4 |-> 0],
      strategyGroup                               |-> [i \in 1 .. 2 |-> 0],
      strategyInstrumentId                        |-> [i \in 1 .. 4 |-> 0],
      strategyVerbSide                            |-> [i \in 1 .. 1 |-> 0],
      strategyTradeNumber                         |-> [i \in 1 .. 8 |-> 0],
      legNumber                                   |-> [i \in 1 .. 2 |-> 0] ]

(* Leg Execution Cancellation Notice at zero, then each field in turn at the values it is checked at *)
CheckedLegExecutionCancellationNotice ==
    { ZeroLegExecutionCancellationNotice }
        \cup { [ZeroLegExecutionCancellationNotice EXCEPT !.outgoingMessagesHeader = one] : one \in CheckedOutgoingMessagesHeader21 }
        \cup { [ZeroLegExecutionCancellationNotice EXCEPT !.group = one] : one \in Sample(2) }
        \cup { [ZeroLegExecutionCancellationNotice EXCEPT !.instrument = one] : one \in Sample(4) }
        \cup { [ZeroLegExecutionCancellationNotice EXCEPT !.traderId = one] : one \in Sample(8) }
        \cup { [ZeroLegExecutionCancellationNotice EXCEPT !.referenceIdOrderIdOrQuoteId = one] : one \in Sample(8) }
        \cup { [ZeroLegExecutionCancellationNotice EXCEPT !.verbSide = one] : one \in Sample(1) }
        \cup { [ZeroLegExecutionCancellationNotice EXCEPT !.quantityTraded = one] : one \in Sample(8) }
        \cup { [ZeroLegExecutionCancellationNotice EXCEPT !.tradePrice = one] : one \in Sample(10) }
        \cup { [ZeroLegExecutionCancellationNotice EXCEPT !.tradingEngineTimestampOfTheTradeLocalHhmmss = one] : one \in Sample(6) }
        \cup { [ZeroLegExecutionCancellationNotice EXCEPT !.clearingData = one] : one \in CheckedClearingData8 }
        \cup { [ZeroLegExecutionCancellationNotice EXCEPT !.ownerData = one] : one \in CheckedOwnerData8 }
        \cup { [ZeroLegExecutionCancellationNotice EXCEPT !.specialTradeIndicator = one] : one \in Sample(1) }
        \cup { [ZeroLegExecutionCancellationNotice EXCEPT !.priceType = one] : one \in Sample(1) }
        \cup { [ZeroLegExecutionCancellationNotice EXCEPT !.tradeType = one] : one \in Sample(1) }
        \cup { [ZeroLegExecutionCancellationNotice EXCEPT !.filler6 = one] : one \in Sample(6) }
        \cup { [ZeroLegExecutionCancellationNotice EXCEPT !.tradeNumber = one] : one \in Sample(8) }
        \cup { [ZeroLegExecutionCancellationNotice EXCEPT !.tradeMemo = one] : one \in Sample(50) }
        \cup { [ZeroLegExecutionCancellationNotice EXCEPT !.originalReferenceId = one] : one \in Sample(8) }
        \cup { [ZeroLegExecutionCancellationNotice EXCEPT !.idCodeForTheCounterpartParticipant = one] : one \in Sample(4) }
        \cup { [ZeroLegExecutionCancellationNotice EXCEPT !.strategyGroup = one] : one \in Sample(2) }
        \cup { [ZeroLegExecutionCancellationNotice EXCEPT !.strategyInstrumentId = one] : one \in Sample(4) }
        \cup { [ZeroLegExecutionCancellationNotice EXCEPT !.strategyVerbSide = one] : one \in Sample(1) }
        \cup { [ZeroLegExecutionCancellationNotice EXCEPT !.strategyTradeNumber = one] : one \in Sample(8) }
        \cup { [ZeroLegExecutionCancellationNotice EXCEPT !.legNumber = one] : one \in Sample(2) }

(***************************************************************************)
(* Outgoing Messages Header: 22 bytes                                      *)
(***************************************************************************)

OutgoingMessagesHeader22 ==
    [ tradingEngineTimestampLocalHhmmss : Sample(6),
      userSequenceId                    : Sample(8),
      exchangeMessageId                 : Sample(6),
      gapSequenceId                     : Sample(2) ]

EncodeOutgoingMessagesHeader22(message) ==
    message.tradingEngineTimestampLocalHhmmss
        \o message.userSequenceId
        \o message.exchangeMessageId
        \o message.gapSequenceId

DecodeOutgoingMessagesHeader22(bytes) ==
    LET tradingEngineTimestampLocalHhmmss == ReadBytes(bytes, 6) IN IF ~tradingEngineTimestampLocalHhmmss.ok THEN Fail ELSE
    LET userSequenceId == ReadBytes(tradingEngineTimestampLocalHhmmss.rest, 8) IN IF ~userSequenceId.ok THEN Fail ELSE
    LET exchangeMessageId == ReadBytes(userSequenceId.rest, 6) IN IF ~exchangeMessageId.ok THEN Fail ELSE
    LET gapSequenceId == ReadBytes(exchangeMessageId.rest, 2) IN IF ~gapSequenceId.ok THEN Fail ELSE
    Ok([ tradingEngineTimestampLocalHhmmss |-> tradingEngineTimestampLocalHhmmss.value,
         userSequenceId                    |-> userSequenceId.value,
         exchangeMessageId                 |-> exchangeMessageId.value,
         gapSequenceId                     |-> gapSequenceId.value ], gapSequenceId.rest)

ZeroOutgoingMessagesHeader22 ==
    [ tradingEngineTimestampLocalHhmmss |-> [i \in 1 .. 6 |-> 0],
      userSequenceId                    |-> [i \in 1 .. 8 |-> 0],
      exchangeMessageId                 |-> [i \in 1 .. 6 |-> 0],
      gapSequenceId                     |-> [i \in 1 .. 2 |-> 0] ]

(* Outgoing Messages Header at zero, then each field in turn at the values it is checked at *)
CheckedOutgoingMessagesHeader22 ==
    { ZeroOutgoingMessagesHeader22 }
        \cup { [ZeroOutgoingMessagesHeader22 EXCEPT !.tradingEngineTimestampLocalHhmmss = one] : one \in Sample(6) }
        \cup { [ZeroOutgoingMessagesHeader22 EXCEPT !.userSequenceId = one] : one \in Sample(8) }
        \cup { [ZeroOutgoingMessagesHeader22 EXCEPT !.exchangeMessageId = one] : one \in Sample(6) }
        \cup { [ZeroOutgoingMessagesHeader22 EXCEPT !.gapSequenceId = one] : one \in Sample(2) }

(***************************************************************************)
(* Clearing Data: 20 bytes                                                 *)
(***************************************************************************)

ClearingData9 ==
    [ clearingInstruction : Sample(12),
      accountType         : Sample(1),
      openClose           : Sample(1),
      hedgeSpec           : Sample(1),
      filler5             : Sample(5) ]

EncodeClearingData9(message) ==
    message.clearingInstruction
        \o message.accountType
        \o message.openClose
        \o message.hedgeSpec
        \o message.filler5

DecodeClearingData9(bytes) ==
    LET clearingInstruction == ReadBytes(bytes, 12) IN IF ~clearingInstruction.ok THEN Fail ELSE
    LET accountType == ReadBytes(clearingInstruction.rest, 1) IN IF ~accountType.ok THEN Fail ELSE
    LET openClose == ReadBytes(accountType.rest, 1) IN IF ~openClose.ok THEN Fail ELSE
    LET hedgeSpec == ReadBytes(openClose.rest, 1) IN IF ~hedgeSpec.ok THEN Fail ELSE
    LET filler5 == ReadBytes(hedgeSpec.rest, 5) IN IF ~filler5.ok THEN Fail ELSE
    Ok([ clearingInstruction |-> clearingInstruction.value,
         accountType         |-> accountType.value,
         openClose           |-> openClose.value,
         hedgeSpec           |-> hedgeSpec.value,
         filler5             |-> filler5.value ], filler5.rest)

ZeroClearingData9 ==
    [ clearingInstruction |-> [i \in 1 .. 12 |-> 0],
      accountType         |-> [i \in 1 .. 1 |-> 0],
      openClose           |-> [i \in 1 .. 1 |-> 0],
      hedgeSpec           |-> [i \in 1 .. 1 |-> 0],
      filler5             |-> [i \in 1 .. 5 |-> 0] ]

(* Clearing Data at zero, then each field in turn at the values it is checked at *)
CheckedClearingData9 ==
    { ZeroClearingData9 }
        \cup { [ZeroClearingData9 EXCEPT !.clearingInstruction = one] : one \in Sample(12) }
        \cup { [ZeroClearingData9 EXCEPT !.accountType = one] : one \in Sample(1) }
        \cup { [ZeroClearingData9 EXCEPT !.openClose = one] : one \in Sample(1) }
        \cup { [ZeroClearingData9 EXCEPT !.hedgeSpec = one] : one \in Sample(1) }
        \cup { [ZeroClearingData9 EXCEPT !.filler5 = one] : one \in Sample(5) }

(***************************************************************************)
(* Owner Data: 50 bytes                                                    *)
(***************************************************************************)

OwnerData9 ==
    [ memo : Sample(50) ]

EncodeOwnerData9(message) ==
    message.memo

DecodeOwnerData9(bytes) ==
    LET memo == ReadBytes(bytes, 50) IN IF ~memo.ok THEN Fail ELSE
    Ok([ memo |-> memo.value ], memo.rest)

ZeroOwnerData9 ==
    [ memo |-> [i \in 1 .. 50 |-> 0] ]

(* Owner Data at zero, then each field in turn at the values it is checked at *)
CheckedOwnerData9 ==
    { ZeroOwnerData9 }
        \cup { [ZeroOwnerData9 EXCEPT !.memo = one] : one \in Sample(50) }

(***************************************************************************)
(* Order Cancellation Notice By Mod Or System: 148 bytes                   *)
(***************************************************************************)

OrderCancellationNoticeByModOrSystem ==
    [ outgoingMessagesHeader : OutgoingMessagesHeader22,
      group                  : Sample(2),
      instrument             : Sample(4),
      traderId               : Sample(8),
      orderId                : Sample(8),
      status                 : Sample(1),
      verbSide               : Sample(1),
      quantity               : Sample(8),
      assignedPrice          : Sample(10),
      clearingData           : ClearingData9,
      ownerData              : OwnerData9,
      originalOrderId        : Sample(8),
      filler6                : Sample(6) ]

EncodeOrderCancellationNoticeByModOrSystem(message) ==
    EncodeOutgoingMessagesHeader22(message.outgoingMessagesHeader)
        \o message.group
        \o message.instrument
        \o message.traderId
        \o message.orderId
        \o message.status
        \o message.verbSide
        \o message.quantity
        \o message.assignedPrice
        \o EncodeClearingData9(message.clearingData)
        \o EncodeOwnerData9(message.ownerData)
        \o message.originalOrderId
        \o message.filler6

DecodeOrderCancellationNoticeByModOrSystem(bytes) ==
    LET outgoingMessagesHeader == DecodeOutgoingMessagesHeader22(bytes) IN IF ~outgoingMessagesHeader.ok THEN Fail ELSE
    LET group == ReadBytes(outgoingMessagesHeader.rest, 2) IN IF ~group.ok THEN Fail ELSE
    LET instrument == ReadBytes(group.rest, 4) IN IF ~instrument.ok THEN Fail ELSE
    LET traderId == ReadBytes(instrument.rest, 8) IN IF ~traderId.ok THEN Fail ELSE
    LET orderId == ReadBytes(traderId.rest, 8) IN IF ~orderId.ok THEN Fail ELSE
    LET status == ReadBytes(orderId.rest, 1) IN IF ~status.ok THEN Fail ELSE
    LET verbSide == ReadBytes(status.rest, 1) IN IF ~verbSide.ok THEN Fail ELSE
    LET quantity == ReadBytes(verbSide.rest, 8) IN IF ~quantity.ok THEN Fail ELSE
    LET assignedPrice == ReadBytes(quantity.rest, 10) IN IF ~assignedPrice.ok THEN Fail ELSE
    LET clearingData == DecodeClearingData9(assignedPrice.rest) IN IF ~clearingData.ok THEN Fail ELSE
    LET ownerData == DecodeOwnerData9(clearingData.rest) IN IF ~ownerData.ok THEN Fail ELSE
    LET originalOrderId == ReadBytes(ownerData.rest, 8) IN IF ~originalOrderId.ok THEN Fail ELSE
    LET filler6 == ReadBytes(originalOrderId.rest, 6) IN IF ~filler6.ok THEN Fail ELSE
    Ok([ outgoingMessagesHeader |-> outgoingMessagesHeader.value,
         group                  |-> group.value,
         instrument             |-> instrument.value,
         traderId               |-> traderId.value,
         orderId                |-> orderId.value,
         status                 |-> status.value,
         verbSide               |-> verbSide.value,
         quantity               |-> quantity.value,
         assignedPrice          |-> assignedPrice.value,
         clearingData           |-> clearingData.value,
         ownerData              |-> ownerData.value,
         originalOrderId        |-> originalOrderId.value,
         filler6                |-> filler6.value ], filler6.rest)

ZeroOrderCancellationNoticeByModOrSystem ==
    [ outgoingMessagesHeader |-> ZeroOutgoingMessagesHeader22,
      group                  |-> [i \in 1 .. 2 |-> 0],
      instrument             |-> [i \in 1 .. 4 |-> 0],
      traderId               |-> [i \in 1 .. 8 |-> 0],
      orderId                |-> [i \in 1 .. 8 |-> 0],
      status                 |-> [i \in 1 .. 1 |-> 0],
      verbSide               |-> [i \in 1 .. 1 |-> 0],
      quantity               |-> [i \in 1 .. 8 |-> 0],
      assignedPrice          |-> [i \in 1 .. 10 |-> 0],
      clearingData           |-> ZeroClearingData9,
      ownerData              |-> ZeroOwnerData9,
      originalOrderId        |-> [i \in 1 .. 8 |-> 0],
      filler6                |-> [i \in 1 .. 6 |-> 0] ]

(* Order Cancellation Notice By Mod Or System at zero, then each field in turn at the values it is checked at *)
CheckedOrderCancellationNoticeByModOrSystem ==
    { ZeroOrderCancellationNoticeByModOrSystem }
        \cup { [ZeroOrderCancellationNoticeByModOrSystem EXCEPT !.outgoingMessagesHeader = one] : one \in CheckedOutgoingMessagesHeader22 }
        \cup { [ZeroOrderCancellationNoticeByModOrSystem EXCEPT !.group = one] : one \in Sample(2) }
        \cup { [ZeroOrderCancellationNoticeByModOrSystem EXCEPT !.instrument = one] : one \in Sample(4) }
        \cup { [ZeroOrderCancellationNoticeByModOrSystem EXCEPT !.traderId = one] : one \in Sample(8) }
        \cup { [ZeroOrderCancellationNoticeByModOrSystem EXCEPT !.orderId = one] : one \in Sample(8) }
        \cup { [ZeroOrderCancellationNoticeByModOrSystem EXCEPT !.status = one] : one \in Sample(1) }
        \cup { [ZeroOrderCancellationNoticeByModOrSystem EXCEPT !.verbSide = one] : one \in Sample(1) }
        \cup { [ZeroOrderCancellationNoticeByModOrSystem EXCEPT !.quantity = one] : one \in Sample(8) }
        \cup { [ZeroOrderCancellationNoticeByModOrSystem EXCEPT !.assignedPrice = one] : one \in Sample(10) }
        \cup { [ZeroOrderCancellationNoticeByModOrSystem EXCEPT !.clearingData = one] : one \in CheckedClearingData9 }
        \cup { [ZeroOrderCancellationNoticeByModOrSystem EXCEPT !.ownerData = one] : one \in CheckedOwnerData9 }
        \cup { [ZeroOrderCancellationNoticeByModOrSystem EXCEPT !.originalOrderId = one] : one \in Sample(8) }
        \cup { [ZeroOrderCancellationNoticeByModOrSystem EXCEPT !.filler6 = one] : one \in Sample(6) }

(***************************************************************************)
(* Outgoing Messages Header: 22 bytes                                      *)
(***************************************************************************)

OutgoingMessagesHeader23 ==
    [ tradingEngineTimestampLocalHhmmss : Sample(6),
      userSequenceId                    : Sample(8),
      exchangeMessageId                 : Sample(6),
      gapSequenceId                     : Sample(2) ]

EncodeOutgoingMessagesHeader23(message) ==
    message.tradingEngineTimestampLocalHhmmss
        \o message.userSequenceId
        \o message.exchangeMessageId
        \o message.gapSequenceId

DecodeOutgoingMessagesHeader23(bytes) ==
    LET tradingEngineTimestampLocalHhmmss == ReadBytes(bytes, 6) IN IF ~tradingEngineTimestampLocalHhmmss.ok THEN Fail ELSE
    LET userSequenceId == ReadBytes(tradingEngineTimestampLocalHhmmss.rest, 8) IN IF ~userSequenceId.ok THEN Fail ELSE
    LET exchangeMessageId == ReadBytes(userSequenceId.rest, 6) IN IF ~exchangeMessageId.ok THEN Fail ELSE
    LET gapSequenceId == ReadBytes(exchangeMessageId.rest, 2) IN IF ~gapSequenceId.ok THEN Fail ELSE
    Ok([ tradingEngineTimestampLocalHhmmss |-> tradingEngineTimestampLocalHhmmss.value,
         userSequenceId                    |-> userSequenceId.value,
         exchangeMessageId                 |-> exchangeMessageId.value,
         gapSequenceId                     |-> gapSequenceId.value ], gapSequenceId.rest)

ZeroOutgoingMessagesHeader23 ==
    [ tradingEngineTimestampLocalHhmmss |-> [i \in 1 .. 6 |-> 0],
      userSequenceId                    |-> [i \in 1 .. 8 |-> 0],
      exchangeMessageId                 |-> [i \in 1 .. 6 |-> 0],
      gapSequenceId                     |-> [i \in 1 .. 2 |-> 0] ]

(* Outgoing Messages Header at zero, then each field in turn at the values it is checked at *)
CheckedOutgoingMessagesHeader23 ==
    { ZeroOutgoingMessagesHeader23 }
        \cup { [ZeroOutgoingMessagesHeader23 EXCEPT !.tradingEngineTimestampLocalHhmmss = one] : one \in Sample(6) }
        \cup { [ZeroOutgoingMessagesHeader23 EXCEPT !.userSequenceId = one] : one \in Sample(8) }
        \cup { [ZeroOutgoingMessagesHeader23 EXCEPT !.exchangeMessageId = one] : one \in Sample(6) }
        \cup { [ZeroOutgoingMessagesHeader23 EXCEPT !.gapSequenceId = one] : one \in Sample(2) }

(***************************************************************************)
(* Request For Quote With Side Acknowledgement: 37 bytes                   *)
(***************************************************************************)

RequestForQuoteWithSideAcknowledgement ==
    [ outgoingMessagesHeader : OutgoingMessagesHeader23,
      group                  : Sample(2),
      instrument             : Sample(4),
      quantity               : Sample(8),
      marketSide             : Sample(1) ]

EncodeRequestForQuoteWithSideAcknowledgement(message) ==
    EncodeOutgoingMessagesHeader23(message.outgoingMessagesHeader)
        \o message.group
        \o message.instrument
        \o message.quantity
        \o message.marketSide

DecodeRequestForQuoteWithSideAcknowledgement(bytes) ==
    LET outgoingMessagesHeader == DecodeOutgoingMessagesHeader23(bytes) IN IF ~outgoingMessagesHeader.ok THEN Fail ELSE
    LET group == ReadBytes(outgoingMessagesHeader.rest, 2) IN IF ~group.ok THEN Fail ELSE
    LET instrument == ReadBytes(group.rest, 4) IN IF ~instrument.ok THEN Fail ELSE
    LET quantity == ReadBytes(instrument.rest, 8) IN IF ~quantity.ok THEN Fail ELSE
    LET marketSide == ReadBytes(quantity.rest, 1) IN IF ~marketSide.ok THEN Fail ELSE
    Ok([ outgoingMessagesHeader |-> outgoingMessagesHeader.value,
         group                  |-> group.value,
         instrument             |-> instrument.value,
         quantity               |-> quantity.value,
         marketSide             |-> marketSide.value ], marketSide.rest)

ZeroRequestForQuoteWithSideAcknowledgement ==
    [ outgoingMessagesHeader |-> ZeroOutgoingMessagesHeader23,
      group                  |-> [i \in 1 .. 2 |-> 0],
      instrument             |-> [i \in 1 .. 4 |-> 0],
      quantity               |-> [i \in 1 .. 8 |-> 0],
      marketSide             |-> [i \in 1 .. 1 |-> 0] ]

(* Request For Quote With Side Acknowledgement at zero, then each field in turn at the values it is checked at *)
CheckedRequestForQuoteWithSideAcknowledgement ==
    { ZeroRequestForQuoteWithSideAcknowledgement }
        \cup { [ZeroRequestForQuoteWithSideAcknowledgement EXCEPT !.outgoingMessagesHeader = one] : one \in CheckedOutgoingMessagesHeader23 }
        \cup { [ZeroRequestForQuoteWithSideAcknowledgement EXCEPT !.group = one] : one \in Sample(2) }
        \cup { [ZeroRequestForQuoteWithSideAcknowledgement EXCEPT !.instrument = one] : one \in Sample(4) }
        \cup { [ZeroRequestForQuoteWithSideAcknowledgement EXCEPT !.quantity = one] : one \in Sample(8) }
        \cup { [ZeroRequestForQuoteWithSideAcknowledgement EXCEPT !.marketSide = one] : one \in Sample(1) }

(***************************************************************************)
(* Exchange Message, selected by Message Type                              *)
(***************************************************************************)

ConnectionAcknowledgementCode == 21579  \* "TK"
DisconnectionInstructionAcknowledgementCode == 21581  \* "TM"
HeartbeatQuestionCode == 21576  \* "TH"
OutOfSequenceCode == 21583  \* "TO"
TechnicalErrorNoticeCode == 21573  \* "TE"
DisconnectionAcknowledgementCode == 21580  \* "TL"
EndOfTransmissionCode == 21588  \* "TT"
OrderReplyCode == 16709  \* "AE"
ErrorNoticeCode == 17746  \* "ER"
BulkQuoteDataAcknowledgementCode == 19268  \* "KD"
OrderAcknowledgementCode == 19269  \* "KE"
GlobalCancellationConfirmationCode == 19271  \* "KG"
OrderModificationAcknowledgementCode == 19277  \* "KM"
NewStrategyInstrumentAcknowledgementCode == 19278  \* "KN"
StandardAcknowledgementCode == 19279  \* "KO"
OrderCancellationAcknowledgementCode == 19290  \* "KZ"
BulkQuoteAcknowledgementCode == 19521  \* "LA"
BulkCommandAcknowledgementCode == 19522  \* "LB"
RiskLimitsUsageCode == 19790  \* "MN"
ExcludedInstrumentNoticeCode == 20037  \* "NE"
GroupStateChangeCode == 20039  \* "NG"
InstrumentStateChangeCode == 20041  \* "NI"
LegExecutionNoticeCode == 20044  \* "NL"
OversteppedOrderOrQuoteNoticeCode == 20047  \* "NO"
CancellationOfAllQuotesNoticeCode == 20048  \* "NP"
ExecutionNoticeCode == 20052  \* "NT"
ExecutionCancellationNoticeCode == 20056  \* "NX"
LegExecutionCancellationNoticeCode == 20057  \* "NY"
OrderCancellationNoticeByModOrSystemCode == 20058  \* "NZ"
RequestForQuoteWithSideAcknowledgementCode == 20823  \* "QW"

ExchangeMessage ==
    [ tag : {ConnectionAcknowledgementCode}, body : ConnectionAcknowledgement ]
        \cup [ tag : {DisconnectionInstructionAcknowledgementCode}, body : DisconnectionInstructionAcknowledgement ]
        \cup [ tag : {HeartbeatQuestionCode}, body : HeartbeatQuestion ]
        \cup [ tag : {OutOfSequenceCode}, body : OutOfSequence ]
        \cup [ tag : {TechnicalErrorNoticeCode}, body : TechnicalErrorNotice ]
        \cup [ tag : {DisconnectionAcknowledgementCode}, body : DisconnectionAcknowledgement ]
        \cup [ tag : {EndOfTransmissionCode}, body : EndOfTransmission ]
        \cup [ tag : {OrderReplyCode}, body : OrderReply ]
        \cup [ tag : {ErrorNoticeCode}, body : ErrorNotice ]
        \cup [ tag : {BulkQuoteDataAcknowledgementCode}, body : BulkQuoteDataAcknowledgement ]
        \cup [ tag : {OrderAcknowledgementCode}, body : OrderAcknowledgement ]
        \cup [ tag : {GlobalCancellationConfirmationCode}, body : GlobalCancellationConfirmation ]
        \cup [ tag : {OrderModificationAcknowledgementCode}, body : OrderModificationAcknowledgement ]
        \cup [ tag : {NewStrategyInstrumentAcknowledgementCode}, body : NewStrategyInstrumentAcknowledgement ]
        \cup [ tag : {StandardAcknowledgementCode}, body : StandardAcknowledgement ]
        \cup [ tag : {OrderCancellationAcknowledgementCode}, body : OrderCancellationAcknowledgement ]
        \cup [ tag : {BulkQuoteAcknowledgementCode}, body : BulkQuoteAcknowledgement ]
        \cup [ tag : {BulkCommandAcknowledgementCode}, body : BulkCommandAcknowledgement ]
        \cup [ tag : {RiskLimitsUsageCode}, body : RiskLimitsUsage ]
        \cup [ tag : {ExcludedInstrumentNoticeCode}, body : ExcludedInstrumentNotice ]
        \cup [ tag : {GroupStateChangeCode}, body : GroupStateChange ]
        \cup [ tag : {InstrumentStateChangeCode}, body : InstrumentStateChange ]
        \cup [ tag : {LegExecutionNoticeCode}, body : LegExecutionNotice ]
        \cup [ tag : {OversteppedOrderOrQuoteNoticeCode}, body : OversteppedOrderOrQuoteNotice ]
        \cup [ tag : {CancellationOfAllQuotesNoticeCode}, body : CancellationOfAllQuotesNotice ]
        \cup [ tag : {ExecutionNoticeCode}, body : ExecutionNotice ]
        \cup [ tag : {ExecutionCancellationNoticeCode}, body : ExecutionCancellationNotice ]
        \cup [ tag : {LegExecutionCancellationNoticeCode}, body : LegExecutionCancellationNotice ]
        \cup [ tag : {OrderCancellationNoticeByModOrSystemCode}, body : OrderCancellationNoticeByModOrSystem ]
        \cup [ tag : {RequestForQuoteWithSideAcknowledgementCode}, body : RequestForQuoteWithSideAcknowledgement ]

EncodeExchangeMessage(message) ==
    CASE message.tag = ConnectionAcknowledgementCode -> EncodeConnectionAcknowledgement(message.body)
      [] message.tag = DisconnectionInstructionAcknowledgementCode -> EncodeDisconnectionInstructionAcknowledgement(message.body)
      [] message.tag = HeartbeatQuestionCode -> EncodeHeartbeatQuestion(message.body)
      [] message.tag = OutOfSequenceCode -> EncodeOutOfSequence(message.body)
      [] message.tag = TechnicalErrorNoticeCode -> EncodeTechnicalErrorNotice(message.body)
      [] message.tag = DisconnectionAcknowledgementCode -> EncodeDisconnectionAcknowledgement(message.body)
      [] message.tag = EndOfTransmissionCode -> EncodeEndOfTransmission(message.body)
      [] message.tag = OrderReplyCode -> EncodeOrderReply(message.body)
      [] message.tag = ErrorNoticeCode -> EncodeErrorNotice(message.body)
      [] message.tag = BulkQuoteDataAcknowledgementCode -> EncodeBulkQuoteDataAcknowledgement(message.body)
      [] message.tag = OrderAcknowledgementCode -> EncodeOrderAcknowledgement(message.body)
      [] message.tag = GlobalCancellationConfirmationCode -> EncodeGlobalCancellationConfirmation(message.body)
      [] message.tag = OrderModificationAcknowledgementCode -> EncodeOrderModificationAcknowledgement(message.body)
      [] message.tag = NewStrategyInstrumentAcknowledgementCode -> EncodeNewStrategyInstrumentAcknowledgement(message.body)
      [] message.tag = StandardAcknowledgementCode -> EncodeStandardAcknowledgement(message.body)
      [] message.tag = OrderCancellationAcknowledgementCode -> EncodeOrderCancellationAcknowledgement(message.body)
      [] message.tag = BulkQuoteAcknowledgementCode -> EncodeBulkQuoteAcknowledgement(message.body)
      [] message.tag = BulkCommandAcknowledgementCode -> EncodeBulkCommandAcknowledgement(message.body)
      [] message.tag = RiskLimitsUsageCode -> EncodeRiskLimitsUsage(message.body)
      [] message.tag = ExcludedInstrumentNoticeCode -> EncodeExcludedInstrumentNotice(message.body)
      [] message.tag = GroupStateChangeCode -> EncodeGroupStateChange(message.body)
      [] message.tag = InstrumentStateChangeCode -> EncodeInstrumentStateChange(message.body)
      [] message.tag = LegExecutionNoticeCode -> EncodeLegExecutionNotice(message.body)
      [] message.tag = OversteppedOrderOrQuoteNoticeCode -> EncodeOversteppedOrderOrQuoteNotice(message.body)
      [] message.tag = CancellationOfAllQuotesNoticeCode -> EncodeCancellationOfAllQuotesNotice(message.body)
      [] message.tag = ExecutionNoticeCode -> EncodeExecutionNotice(message.body)
      [] message.tag = ExecutionCancellationNoticeCode -> EncodeExecutionCancellationNotice(message.body)
      [] message.tag = LegExecutionCancellationNoticeCode -> EncodeLegExecutionCancellationNotice(message.body)
      [] message.tag = OrderCancellationNoticeByModOrSystemCode -> EncodeOrderCancellationNoticeByModOrSystem(message.body)
      [] message.tag = RequestForQuoteWithSideAcknowledgementCode -> EncodeRequestForQuoteWithSideAcknowledgement(message.body)

DecodeExchangeMessage(tag, bytes) ==
    LET read ==
            CASE tag = ConnectionAcknowledgementCode -> DecodeConnectionAcknowledgement(bytes)
              [] tag = DisconnectionInstructionAcknowledgementCode -> DecodeDisconnectionInstructionAcknowledgement(bytes)
              [] tag = HeartbeatQuestionCode -> DecodeHeartbeatQuestion(bytes)
              [] tag = OutOfSequenceCode -> DecodeOutOfSequence(bytes)
              [] tag = TechnicalErrorNoticeCode -> DecodeTechnicalErrorNotice(bytes)
              [] tag = DisconnectionAcknowledgementCode -> DecodeDisconnectionAcknowledgement(bytes)
              [] tag = EndOfTransmissionCode -> DecodeEndOfTransmission(bytes)
              [] tag = OrderReplyCode -> DecodeOrderReply(bytes)
              [] tag = ErrorNoticeCode -> DecodeErrorNotice(bytes)
              [] tag = BulkQuoteDataAcknowledgementCode -> DecodeBulkQuoteDataAcknowledgement(bytes)
              [] tag = OrderAcknowledgementCode -> DecodeOrderAcknowledgement(bytes)
              [] tag = GlobalCancellationConfirmationCode -> DecodeGlobalCancellationConfirmation(bytes)
              [] tag = OrderModificationAcknowledgementCode -> DecodeOrderModificationAcknowledgement(bytes)
              [] tag = NewStrategyInstrumentAcknowledgementCode -> DecodeNewStrategyInstrumentAcknowledgement(bytes)
              [] tag = StandardAcknowledgementCode -> DecodeStandardAcknowledgement(bytes)
              [] tag = OrderCancellationAcknowledgementCode -> DecodeOrderCancellationAcknowledgement(bytes)
              [] tag = BulkQuoteAcknowledgementCode -> DecodeBulkQuoteAcknowledgement(bytes)
              [] tag = BulkCommandAcknowledgementCode -> DecodeBulkCommandAcknowledgement(bytes)
              [] tag = RiskLimitsUsageCode -> DecodeRiskLimitsUsage(bytes)
              [] tag = ExcludedInstrumentNoticeCode -> DecodeExcludedInstrumentNotice(bytes)
              [] tag = GroupStateChangeCode -> DecodeGroupStateChange(bytes)
              [] tag = InstrumentStateChangeCode -> DecodeInstrumentStateChange(bytes)
              [] tag = LegExecutionNoticeCode -> DecodeLegExecutionNotice(bytes)
              [] tag = OversteppedOrderOrQuoteNoticeCode -> DecodeOversteppedOrderOrQuoteNotice(bytes)
              [] tag = CancellationOfAllQuotesNoticeCode -> DecodeCancellationOfAllQuotesNotice(bytes)
              [] tag = ExecutionNoticeCode -> DecodeExecutionNotice(bytes)
              [] tag = ExecutionCancellationNoticeCode -> DecodeExecutionCancellationNotice(bytes)
              [] tag = LegExecutionCancellationNoticeCode -> DecodeLegExecutionCancellationNotice(bytes)
              [] tag = OrderCancellationNoticeByModOrSystemCode -> DecodeOrderCancellationNoticeByModOrSystem(bytes)
              [] tag = RequestForQuoteWithSideAcknowledgementCode -> DecodeRequestForQuoteWithSideAcknowledgement(bytes)
              [] OTHER -> Fail
    IN  IF ~read.ok THEN Fail ELSE Ok([tag |-> tag, body |-> read.value], read.rest)

ZeroExchangeMessage == [tag |-> ConnectionAcknowledgementCode, body |-> ZeroConnectionAcknowledgement]

(* Each Exchange Message in turn, at the values the message it names is checked at *)
CheckedExchangeMessage ==
    { [tag |-> ConnectionAcknowledgementCode, body |-> one] : one \in CheckedConnectionAcknowledgement }
        \cup { [tag |-> DisconnectionInstructionAcknowledgementCode, body |-> one] : one \in CheckedDisconnectionInstructionAcknowledgement }
        \cup { [tag |-> HeartbeatQuestionCode, body |-> one] : one \in CheckedHeartbeatQuestion }
        \cup { [tag |-> OutOfSequenceCode, body |-> one] : one \in CheckedOutOfSequence }
        \cup { [tag |-> TechnicalErrorNoticeCode, body |-> one] : one \in CheckedTechnicalErrorNotice }
        \cup { [tag |-> DisconnectionAcknowledgementCode, body |-> one] : one \in CheckedDisconnectionAcknowledgement }
        \cup { [tag |-> EndOfTransmissionCode, body |-> one] : one \in CheckedEndOfTransmission }
        \cup { [tag |-> OrderReplyCode, body |-> one] : one \in CheckedOrderReply }
        \cup { [tag |-> ErrorNoticeCode, body |-> one] : one \in CheckedErrorNotice }
        \cup { [tag |-> BulkQuoteDataAcknowledgementCode, body |-> one] : one \in CheckedBulkQuoteDataAcknowledgement }
        \cup { [tag |-> OrderAcknowledgementCode, body |-> one] : one \in CheckedOrderAcknowledgement }
        \cup { [tag |-> GlobalCancellationConfirmationCode, body |-> one] : one \in CheckedGlobalCancellationConfirmation }
        \cup { [tag |-> OrderModificationAcknowledgementCode, body |-> one] : one \in CheckedOrderModificationAcknowledgement }
        \cup { [tag |-> NewStrategyInstrumentAcknowledgementCode, body |-> one] : one \in CheckedNewStrategyInstrumentAcknowledgement }
        \cup { [tag |-> StandardAcknowledgementCode, body |-> one] : one \in CheckedStandardAcknowledgement }
        \cup { [tag |-> OrderCancellationAcknowledgementCode, body |-> one] : one \in CheckedOrderCancellationAcknowledgement }
        \cup { [tag |-> BulkQuoteAcknowledgementCode, body |-> one] : one \in CheckedBulkQuoteAcknowledgement }
        \cup { [tag |-> BulkCommandAcknowledgementCode, body |-> one] : one \in CheckedBulkCommandAcknowledgement }
        \cup { [tag |-> RiskLimitsUsageCode, body |-> one] : one \in CheckedRiskLimitsUsage }
        \cup { [tag |-> ExcludedInstrumentNoticeCode, body |-> one] : one \in CheckedExcludedInstrumentNotice }
        \cup { [tag |-> GroupStateChangeCode, body |-> one] : one \in CheckedGroupStateChange }
        \cup { [tag |-> InstrumentStateChangeCode, body |-> one] : one \in CheckedInstrumentStateChange }
        \cup { [tag |-> LegExecutionNoticeCode, body |-> one] : one \in CheckedLegExecutionNotice }
        \cup { [tag |-> OversteppedOrderOrQuoteNoticeCode, body |-> one] : one \in CheckedOversteppedOrderOrQuoteNotice }
        \cup { [tag |-> CancellationOfAllQuotesNoticeCode, body |-> one] : one \in CheckedCancellationOfAllQuotesNotice }
        \cup { [tag |-> ExecutionNoticeCode, body |-> one] : one \in CheckedExecutionNotice }
        \cup { [tag |-> ExecutionCancellationNoticeCode, body |-> one] : one \in CheckedExecutionCancellationNotice }
        \cup { [tag |-> LegExecutionCancellationNoticeCode, body |-> one] : one \in CheckedLegExecutionCancellationNotice }
        \cup { [tag |-> OrderCancellationNoticeByModOrSystemCode, body |-> one] : one \in CheckedOrderCancellationNoticeByModOrSystem }
        \cup { [tag |-> RequestForQuoteWithSideAcknowledgementCode, body |-> one] : one \in CheckedRequestForQuoteWithSideAcknowledgement }

(***************************************************************************)
(* Exchange Packet                                                         *)
(***************************************************************************)

ExchangePacket ==
    [ messageLength    : 0 .. 255,
      exchangeMessage  : ExchangeMessage,
      endOfText        : Sample(1),
      alignmentPadding : SampleBytes ]

EncodeExchangePacket(message) ==
    EncodeUIntLE(message.messageLength, 4)
        \o EncodeUIntBE(message.exchangeMessage.tag, 2)
        \o EncodeExchangeMessage(message.exchangeMessage)
        \o message.endOfText
        \o message.alignmentPadding

DecodeExchangePacket(bytes) ==
    LET messageLength == ReadUIntLE(bytes, 4) IN IF ~messageLength.ok THEN Fail ELSE
    LET messageType == ReadUIntBE(messageLength.rest, 2) IN IF ~messageType.ok THEN Fail ELSE
    LET exchangeMessage == DecodeExchangeMessage(messageType.value, messageType.rest) IN IF ~exchangeMessage.ok THEN Fail ELSE
    LET endOfText == ReadBytes(exchangeMessage.rest, 1) IN IF ~endOfText.ok THEN Fail ELSE
    LET alignmentPadding == Ok(endOfText.rest, << >>) IN IF ~alignmentPadding.ok THEN Fail ELSE
    Ok([ messageLength    |-> messageLength.value,
         exchangeMessage  |-> exchangeMessage.value,
         endOfText        |-> endOfText.value,
         alignmentPadding |-> alignmentPadding.value ], alignmentPadding.rest)

ZeroExchangePacket ==
    [ messageLength    |-> 0,
      exchangeMessage  |-> ZeroExchangeMessage,
      endOfText        |-> [i \in 1 .. 1 |-> 0],
      alignmentPadding |-> << >> ]

(* Exchange Packet at zero, then each field in turn at the values it is checked at *)
CheckedExchangePacket ==
    { ZeroExchangePacket }
        \cup { [ZeroExchangePacket EXCEPT !.messageLength = one] : one \in {0, 1, 255} }
        \cup { [ZeroExchangePacket EXCEPT !.exchangeMessage = one] : one \in CheckedExchangeMessage }
        \cup { [ZeroExchangePacket EXCEPT !.endOfText = one] : one \in Sample(1) }
        \cup { [ZeroExchangePacket EXCEPT !.alignmentPadding = one] : one \in SampleBytes }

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

(* Every Connection Acknowledgement decodes back to what was encoded, and leaves nothing over *)
RoundTripConnectionAcknowledgement ==
    \A message \in CheckedConnectionAcknowledgement :
        LET read == DecodeConnectionAcknowledgement(EncodeConnectionAcknowledgement(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Disconnection Instruction Acknowledgement decodes back to what was encoded, and leaves nothing over *)
RoundTripDisconnectionInstructionAcknowledgement ==
    \A message \in CheckedDisconnectionInstructionAcknowledgement :
        LET read == DecodeDisconnectionInstructionAcknowledgement(EncodeDisconnectionInstructionAcknowledgement(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Heartbeat Question decodes back to what was encoded, and leaves nothing over *)
RoundTripHeartbeatQuestion ==
    \A message \in CheckedHeartbeatQuestion :
        LET read == DecodeHeartbeatQuestion(EncodeHeartbeatQuestion(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Out Of Sequence decodes back to what was encoded, and leaves nothing over *)
RoundTripOutOfSequence ==
    \A message \in CheckedOutOfSequence :
        LET read == DecodeOutOfSequence(EncodeOutOfSequence(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Technical Error Notice decodes back to what was encoded, and leaves nothing over *)
RoundTripTechnicalErrorNotice ==
    \A message \in CheckedTechnicalErrorNotice :
        LET read == DecodeTechnicalErrorNotice(EncodeTechnicalErrorNotice(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Disconnection Acknowledgement decodes back to what was encoded, and leaves nothing over *)
RoundTripDisconnectionAcknowledgement ==
    \A message \in CheckedDisconnectionAcknowledgement :
        LET read == DecodeDisconnectionAcknowledgement(EncodeDisconnectionAcknowledgement(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every End Of Transmission decodes back to what was encoded, and leaves nothing over *)
RoundTripEndOfTransmission ==
    \A message \in CheckedEndOfTransmission :
        LET read == DecodeEndOfTransmission(EncodeEndOfTransmission(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Outgoing Messages Header decodes back to what was encoded, and leaves nothing over *)
RoundTripOutgoingMessagesHeader ==
    \A message \in CheckedOutgoingMessagesHeader :
        LET read == DecodeOutgoingMessagesHeader(EncodeOutgoingMessagesHeader(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Clearing Data decodes back to what was encoded, and leaves nothing over *)
RoundTripClearingData ==
    \A message \in CheckedClearingData :
        LET read == DecodeClearingData(EncodeClearingData(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Owner Data decodes back to what was encoded, and leaves nothing over *)
RoundTripOwnerData ==
    \A message \in CheckedOwnerData :
        LET read == DecodeOwnerData(EncodeOwnerData(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Order Reply decodes back to what was encoded, and leaves nothing over *)
RoundTripOrderReply ==
    \A message \in CheckedOrderReply :
        LET read == DecodeOrderReply(EncodeOrderReply(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Outgoing Messages Header decodes back to what was encoded, and leaves nothing over *)
RoundTripOutgoingMessagesHeader2 ==
    \A message \in CheckedOutgoingMessagesHeader2 :
        LET read == DecodeOutgoingMessagesHeader2(EncodeOutgoingMessagesHeader2(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Error Notice decodes back to what was encoded, and leaves nothing over *)
RoundTripErrorNotice ==
    \A message \in CheckedErrorNotice :
        LET read == DecodeErrorNotice(EncodeErrorNotice(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Outgoing Messages Header decodes back to what was encoded, and leaves nothing over *)
RoundTripOutgoingMessagesHeader3 ==
    \A message \in CheckedOutgoingMessagesHeader3 :
        LET read == DecodeOutgoingMessagesHeader3(EncodeOutgoingMessagesHeader3(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Bulk Quote Data Acknowledgement decodes back to what was encoded, and leaves nothing over *)
RoundTripBulkQuoteDataAcknowledgement ==
    \A message \in CheckedBulkQuoteDataAcknowledgement :
        LET read == DecodeBulkQuoteDataAcknowledgement(EncodeBulkQuoteDataAcknowledgement(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Outgoing Messages Header decodes back to what was encoded, and leaves nothing over *)
RoundTripOutgoingMessagesHeader4 ==
    \A message \in CheckedOutgoingMessagesHeader4 :
        LET read == DecodeOutgoingMessagesHeader4(EncodeOutgoingMessagesHeader4(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Clearing Data decodes back to what was encoded, and leaves nothing over *)
RoundTripClearingData2 ==
    \A message \in CheckedClearingData2 :
        LET read == DecodeClearingData2(EncodeClearingData2(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Owner Data decodes back to what was encoded, and leaves nothing over *)
RoundTripOwnerData2 ==
    \A message \in CheckedOwnerData2 :
        LET read == DecodeOwnerData2(EncodeOwnerData2(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Order Acknowledgement decodes back to what was encoded, and leaves nothing over *)
RoundTripOrderAcknowledgement ==
    \A message \in CheckedOrderAcknowledgement :
        LET read == DecodeOrderAcknowledgement(EncodeOrderAcknowledgement(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Outgoing Messages Header decodes back to what was encoded, and leaves nothing over *)
RoundTripOutgoingMessagesHeader5 ==
    \A message \in CheckedOutgoingMessagesHeader5 :
        LET read == DecodeOutgoingMessagesHeader5(EncodeOutgoingMessagesHeader5(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Global Cancellation Confirmation decodes back to what was encoded, and leaves nothing over *)
RoundTripGlobalCancellationConfirmation ==
    \A message \in CheckedGlobalCancellationConfirmation :
        LET read == DecodeGlobalCancellationConfirmation(EncodeGlobalCancellationConfirmation(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Outgoing Messages Header decodes back to what was encoded, and leaves nothing over *)
RoundTripOutgoingMessagesHeader6 ==
    \A message \in CheckedOutgoingMessagesHeader6 :
        LET read == DecodeOutgoingMessagesHeader6(EncodeOutgoingMessagesHeader6(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Clearing Data decodes back to what was encoded, and leaves nothing over *)
RoundTripClearingData3 ==
    \A message \in CheckedClearingData3 :
        LET read == DecodeClearingData3(EncodeClearingData3(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Owner Data decodes back to what was encoded, and leaves nothing over *)
RoundTripOwnerData3 ==
    \A message \in CheckedOwnerData3 :
        LET read == DecodeOwnerData3(EncodeOwnerData3(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Order Modification Acknowledgement decodes back to what was encoded, and leaves nothing over *)
RoundTripOrderModificationAcknowledgement ==
    \A message \in CheckedOrderModificationAcknowledgement :
        LET read == DecodeOrderModificationAcknowledgement(EncodeOrderModificationAcknowledgement(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Outgoing Messages Header decodes back to what was encoded, and leaves nothing over *)
RoundTripOutgoingMessagesHeader7 ==
    \A message \in CheckedOutgoingMessagesHeader7 :
        LET read == DecodeOutgoingMessagesHeader7(EncodeOutgoingMessagesHeader7(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every New Strategy Instrument Acknowledgement Leg Definition Repeating Block decodes back to what was encoded, and leaves nothing over *)
RoundTripNewStrategyInstrumentAcknowledgementLegDefinitionRepeatingBlock ==
    \A message \in CheckedNewStrategyInstrumentAcknowledgementLegDefinitionRepeatingBlock :
        LET read == DecodeNewStrategyInstrumentAcknowledgementLegDefinitionRepeatingBlock(EncodeNewStrategyInstrumentAcknowledgementLegDefinitionRepeatingBlock(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every New Strategy Instrument Acknowledgement decodes back to what was encoded, and leaves nothing over *)
RoundTripNewStrategyInstrumentAcknowledgement ==
    \A message \in CheckedNewStrategyInstrumentAcknowledgement :
        LET read == DecodeNewStrategyInstrumentAcknowledgement(EncodeNewStrategyInstrumentAcknowledgement(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Outgoing Messages Header decodes back to what was encoded, and leaves nothing over *)
RoundTripOutgoingMessagesHeader8 ==
    \A message \in CheckedOutgoingMessagesHeader8 :
        LET read == DecodeOutgoingMessagesHeader8(EncodeOutgoingMessagesHeader8(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Standard Acknowledgement decodes back to what was encoded, and leaves nothing over *)
RoundTripStandardAcknowledgement ==
    \A message \in CheckedStandardAcknowledgement :
        LET read == DecodeStandardAcknowledgement(EncodeStandardAcknowledgement(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Outgoing Messages Header decodes back to what was encoded, and leaves nothing over *)
RoundTripOutgoingMessagesHeader9 ==
    \A message \in CheckedOutgoingMessagesHeader9 :
        LET read == DecodeOutgoingMessagesHeader9(EncodeOutgoingMessagesHeader9(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Clearing Data decodes back to what was encoded, and leaves nothing over *)
RoundTripClearingData4 ==
    \A message \in CheckedClearingData4 :
        LET read == DecodeClearingData4(EncodeClearingData4(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Owner Data decodes back to what was encoded, and leaves nothing over *)
RoundTripOwnerData4 ==
    \A message \in CheckedOwnerData4 :
        LET read == DecodeOwnerData4(EncodeOwnerData4(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Order Cancellation Acknowledgement decodes back to what was encoded, and leaves nothing over *)
RoundTripOrderCancellationAcknowledgement ==
    \A message \in CheckedOrderCancellationAcknowledgement :
        LET read == DecodeOrderCancellationAcknowledgement(EncodeOrderCancellationAcknowledgement(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Outgoing Messages Header decodes back to what was encoded, and leaves nothing over *)
RoundTripOutgoingMessagesHeader10 ==
    \A message \in CheckedOutgoingMessagesHeader10 :
        LET read == DecodeOutgoingMessagesHeader10(EncodeOutgoingMessagesHeader10(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Bulk Quote Acknowledgement Occurrence decodes back to what was encoded, and leaves nothing over *)
RoundTripBulkQuoteAcknowledgementOccurrence ==
    \A message \in CheckedBulkQuoteAcknowledgementOccurrence :
        LET read == DecodeBulkQuoteAcknowledgementOccurrence(EncodeBulkQuoteAcknowledgementOccurrence(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Bulk Quote Acknowledgement decodes back to what was encoded, and leaves nothing over *)
RoundTripBulkQuoteAcknowledgement ==
    \A message \in CheckedBulkQuoteAcknowledgement :
        LET read == DecodeBulkQuoteAcknowledgement(EncodeBulkQuoteAcknowledgement(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Outgoing Messages Header decodes back to what was encoded, and leaves nothing over *)
RoundTripOutgoingMessagesHeader11 ==
    \A message \in CheckedOutgoingMessagesHeader11 :
        LET read == DecodeOutgoingMessagesHeader11(EncodeOutgoingMessagesHeader11(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Bulk Command Acknowledgement Occurrence decodes back to what was encoded, and leaves nothing over *)
RoundTripBulkCommandAcknowledgementOccurrence ==
    \A message \in CheckedBulkCommandAcknowledgementOccurrence :
        LET read == DecodeBulkCommandAcknowledgementOccurrence(EncodeBulkCommandAcknowledgementOccurrence(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Bulk Command Acknowledgement decodes back to what was encoded, and leaves nothing over *)
RoundTripBulkCommandAcknowledgement ==
    \A message \in CheckedBulkCommandAcknowledgement :
        LET read == DecodeBulkCommandAcknowledgement(EncodeBulkCommandAcknowledgement(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Outgoing Messages Header decodes back to what was encoded, and leaves nothing over *)
RoundTripOutgoingMessagesHeader12 ==
    \A message \in CheckedOutgoingMessagesHeader12 :
        LET read == DecodeOutgoingMessagesHeader12(EncodeOutgoingMessagesHeader12(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Risk Limits Usage Occurrence decodes back to what was encoded, and leaves nothing over *)
RoundTripRiskLimitsUsageOccurrence ==
    \A message \in CheckedRiskLimitsUsageOccurrence :
        LET read == DecodeRiskLimitsUsageOccurrence(EncodeRiskLimitsUsageOccurrence(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Risk Limits Usage decodes back to what was encoded, and leaves nothing over *)
RoundTripRiskLimitsUsage ==
    \A message \in CheckedRiskLimitsUsage :
        LET read == DecodeRiskLimitsUsage(EncodeRiskLimitsUsage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Outgoing Messages Header decodes back to what was encoded, and leaves nothing over *)
RoundTripOutgoingMessagesHeader13 ==
    \A message \in CheckedOutgoingMessagesHeader13 :
        LET read == DecodeOutgoingMessagesHeader13(EncodeOutgoingMessagesHeader13(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Excluded Instrument Notice Occurrence decodes back to what was encoded, and leaves nothing over *)
RoundTripExcludedInstrumentNoticeOccurrence ==
    \A message \in CheckedExcludedInstrumentNoticeOccurrence :
        LET read == DecodeExcludedInstrumentNoticeOccurrence(EncodeExcludedInstrumentNoticeOccurrence(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Excluded Instrument Notice decodes back to what was encoded, and leaves nothing over *)
RoundTripExcludedInstrumentNotice ==
    \A message \in CheckedExcludedInstrumentNotice :
        LET read == DecodeExcludedInstrumentNotice(EncodeExcludedInstrumentNotice(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Outgoing Messages Header decodes back to what was encoded, and leaves nothing over *)
RoundTripOutgoingMessagesHeader14 ==
    \A message \in CheckedOutgoingMessagesHeader14 :
        LET read == DecodeOutgoingMessagesHeader14(EncodeOutgoingMessagesHeader14(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Group State Change decodes back to what was encoded, and leaves nothing over *)
RoundTripGroupStateChange ==
    \A message \in CheckedGroupStateChange :
        LET read == DecodeGroupStateChange(EncodeGroupStateChange(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Outgoing Messages Header decodes back to what was encoded, and leaves nothing over *)
RoundTripOutgoingMessagesHeader15 ==
    \A message \in CheckedOutgoingMessagesHeader15 :
        LET read == DecodeOutgoingMessagesHeader15(EncodeOutgoingMessagesHeader15(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Instrument State Change decodes back to what was encoded, and leaves nothing over *)
RoundTripInstrumentStateChange ==
    \A message \in CheckedInstrumentStateChange :
        LET read == DecodeInstrumentStateChange(EncodeInstrumentStateChange(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Outgoing Messages Header decodes back to what was encoded, and leaves nothing over *)
RoundTripOutgoingMessagesHeader16 ==
    \A message \in CheckedOutgoingMessagesHeader16 :
        LET read == DecodeOutgoingMessagesHeader16(EncodeOutgoingMessagesHeader16(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Clearing Data decodes back to what was encoded, and leaves nothing over *)
RoundTripClearingData5 ==
    \A message \in CheckedClearingData5 :
        LET read == DecodeClearingData5(EncodeClearingData5(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Owner Data decodes back to what was encoded, and leaves nothing over *)
RoundTripOwnerData5 ==
    \A message \in CheckedOwnerData5 :
        LET read == DecodeOwnerData5(EncodeOwnerData5(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Leg Execution Notice decodes back to what was encoded, and leaves nothing over *)
RoundTripLegExecutionNotice ==
    \A message \in CheckedLegExecutionNotice :
        LET read == DecodeLegExecutionNotice(EncodeLegExecutionNotice(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Outgoing Messages Header decodes back to what was encoded, and leaves nothing over *)
RoundTripOutgoingMessagesHeader17 ==
    \A message \in CheckedOutgoingMessagesHeader17 :
        LET read == DecodeOutgoingMessagesHeader17(EncodeOutgoingMessagesHeader17(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Counterpart Owner Data decodes back to what was encoded, and leaves nothing over *)
RoundTripCounterpartOwnerData ==
    \A message \in CheckedCounterpartOwnerData :
        LET read == DecodeCounterpartOwnerData(EncodeCounterpartOwnerData(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Overstepped Order Or Quote Notice decodes back to what was encoded, and leaves nothing over *)
RoundTripOversteppedOrderOrQuoteNotice ==
    \A message \in CheckedOversteppedOrderOrQuoteNotice :
        LET read == DecodeOversteppedOrderOrQuoteNotice(EncodeOversteppedOrderOrQuoteNotice(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Outgoing Messages Header decodes back to what was encoded, and leaves nothing over *)
RoundTripOutgoingMessagesHeader18 ==
    \A message \in CheckedOutgoingMessagesHeader18 :
        LET read == DecodeOutgoingMessagesHeader18(EncodeOutgoingMessagesHeader18(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Cancellation Of All Quotes Notice decodes back to what was encoded, and leaves nothing over *)
RoundTripCancellationOfAllQuotesNotice ==
    \A message \in CheckedCancellationOfAllQuotesNotice :
        LET read == DecodeCancellationOfAllQuotesNotice(EncodeCancellationOfAllQuotesNotice(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Outgoing Messages Header decodes back to what was encoded, and leaves nothing over *)
RoundTripOutgoingMessagesHeader19 ==
    \A message \in CheckedOutgoingMessagesHeader19 :
        LET read == DecodeOutgoingMessagesHeader19(EncodeOutgoingMessagesHeader19(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Clearing Data decodes back to what was encoded, and leaves nothing over *)
RoundTripClearingData6 ==
    \A message \in CheckedClearingData6 :
        LET read == DecodeClearingData6(EncodeClearingData6(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Owner Data decodes back to what was encoded, and leaves nothing over *)
RoundTripOwnerData6 ==
    \A message \in CheckedOwnerData6 :
        LET read == DecodeOwnerData6(EncodeOwnerData6(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Execution Notice decodes back to what was encoded, and leaves nothing over *)
RoundTripExecutionNotice ==
    \A message \in CheckedExecutionNotice :
        LET read == DecodeExecutionNotice(EncodeExecutionNotice(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Outgoing Messages Header decodes back to what was encoded, and leaves nothing over *)
RoundTripOutgoingMessagesHeader20 ==
    \A message \in CheckedOutgoingMessagesHeader20 :
        LET read == DecodeOutgoingMessagesHeader20(EncodeOutgoingMessagesHeader20(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Clearing Data decodes back to what was encoded, and leaves nothing over *)
RoundTripClearingData7 ==
    \A message \in CheckedClearingData7 :
        LET read == DecodeClearingData7(EncodeClearingData7(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Owner Data decodes back to what was encoded, and leaves nothing over *)
RoundTripOwnerData7 ==
    \A message \in CheckedOwnerData7 :
        LET read == DecodeOwnerData7(EncodeOwnerData7(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Execution Cancellation Notice decodes back to what was encoded, and leaves nothing over *)
RoundTripExecutionCancellationNotice ==
    \A message \in CheckedExecutionCancellationNotice :
        LET read == DecodeExecutionCancellationNotice(EncodeExecutionCancellationNotice(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Outgoing Messages Header decodes back to what was encoded, and leaves nothing over *)
RoundTripOutgoingMessagesHeader21 ==
    \A message \in CheckedOutgoingMessagesHeader21 :
        LET read == DecodeOutgoingMessagesHeader21(EncodeOutgoingMessagesHeader21(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Clearing Data decodes back to what was encoded, and leaves nothing over *)
RoundTripClearingData8 ==
    \A message \in CheckedClearingData8 :
        LET read == DecodeClearingData8(EncodeClearingData8(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Owner Data decodes back to what was encoded, and leaves nothing over *)
RoundTripOwnerData8 ==
    \A message \in CheckedOwnerData8 :
        LET read == DecodeOwnerData8(EncodeOwnerData8(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Leg Execution Cancellation Notice decodes back to what was encoded, and leaves nothing over *)
RoundTripLegExecutionCancellationNotice ==
    \A message \in CheckedLegExecutionCancellationNotice :
        LET read == DecodeLegExecutionCancellationNotice(EncodeLegExecutionCancellationNotice(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Outgoing Messages Header decodes back to what was encoded, and leaves nothing over *)
RoundTripOutgoingMessagesHeader22 ==
    \A message \in CheckedOutgoingMessagesHeader22 :
        LET read == DecodeOutgoingMessagesHeader22(EncodeOutgoingMessagesHeader22(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Clearing Data decodes back to what was encoded, and leaves nothing over *)
RoundTripClearingData9 ==
    \A message \in CheckedClearingData9 :
        LET read == DecodeClearingData9(EncodeClearingData9(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Owner Data decodes back to what was encoded, and leaves nothing over *)
RoundTripOwnerData9 ==
    \A message \in CheckedOwnerData9 :
        LET read == DecodeOwnerData9(EncodeOwnerData9(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Order Cancellation Notice By Mod Or System decodes back to what was encoded, and leaves nothing over *)
RoundTripOrderCancellationNoticeByModOrSystem ==
    \A message \in CheckedOrderCancellationNoticeByModOrSystem :
        LET read == DecodeOrderCancellationNoticeByModOrSystem(EncodeOrderCancellationNoticeByModOrSystem(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Outgoing Messages Header decodes back to what was encoded, and leaves nothing over *)
RoundTripOutgoingMessagesHeader23 ==
    \A message \in CheckedOutgoingMessagesHeader23 :
        LET read == DecodeOutgoingMessagesHeader23(EncodeOutgoingMessagesHeader23(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Request For Quote With Side Acknowledgement decodes back to what was encoded, and leaves nothing over *)
RoundTripRequestForQuoteWithSideAcknowledgement ==
    \A message \in CheckedRequestForQuoteWithSideAcknowledgement :
        LET read == DecodeRequestForQuoteWithSideAcknowledgement(EncodeRequestForQuoteWithSideAcknowledgement(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Exchange Packet decodes back to what was encoded, and leaves nothing over *)
RoundTripExchangePacket ==
    \A message \in CheckedExchangePacket :
        LET read == DecodeExchangePacket(EncodeExchangePacket(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* A Exchange Message is selected by the Message Type it is written under *)
SelectsExchangeMessage ==
    \A message \in CheckedExchangeMessage :
        LET sent == EncodeExchangeMessage(message)
            read == DecodeExchangeMessage(message.tag, sent)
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

(* Connection Acknowledgement laid out: what each field holds, and the bytes the model sends it as *)
LaidConnectionAcknowledgement ==
    << [ value |-> [ currentSessionId           |-> Placed(1, 4),
                     lastUserSequenceIdReceived |-> Placed(5, 8) ],
         sent  |-> Placed(1, 12) ] >>

(* Connection Acknowledgement writes every byte where the model places it, and reads it from there *)
LayoutConnectionAcknowledgement ==
    \A at \in DOMAIN LaidConnectionAcknowledgement :
        LET laid == LaidConnectionAcknowledgement[at]
            read == DecodeConnectionAcknowledgement(laid.sent)
        IN  /\ EncodeConnectionAcknowledgement(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Disconnection Instruction Acknowledgement laid out: what each field holds, and the bytes the model sends it as *)
LaidDisconnectionInstructionAcknowledgement ==
    << [ value |-> [ currentSessionId           |-> Placed(1, 4),
                     lastUserSequenceIdReceived |-> Placed(5, 8) ],
         sent  |-> Placed(1, 12) ] >>

(* Disconnection Instruction Acknowledgement writes every byte where the model places it, and reads it from there *)
LayoutDisconnectionInstructionAcknowledgement ==
    \A at \in DOMAIN LaidDisconnectionInstructionAcknowledgement :
        LET laid == LaidDisconnectionInstructionAcknowledgement[at]
            read == DecodeDisconnectionInstructionAcknowledgement(laid.sent)
        IN  /\ EncodeDisconnectionInstructionAcknowledgement(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Heartbeat Question laid out: what each field holds, and the bytes the model sends it as *)
LaidHeartbeatQuestion ==
    << [ value |-> [ userSequenceIdFirstUserSequenceIdForNextcurrentHeartbeatPeriod |-> Placed(1, 8),
                     lastExchangeMessageIdSentToParticipant                         |-> Placed(9, 6),
                     tradingEngineTimestampLocalHhmmss                              |-> Placed(15, 6) ],
         sent  |-> Placed(1, 20) ] >>

(* Heartbeat Question writes every byte where the model places it, and reads it from there *)
LayoutHeartbeatQuestion ==
    \A at \in DOMAIN LaidHeartbeatQuestion :
        LET laid == LaidHeartbeatQuestion[at]
            read == DecodeHeartbeatQuestion(laid.sent)
        IN  /\ EncodeHeartbeatQuestion(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Out Of Sequence laid out: what each field holds, and the bytes the model sends it as *)
LaidOutOfSequence ==
    << [ value |-> [ receivedUserSequenceId          |-> Placed(1, 8),
                     expectedLastUserSequenceId      |-> Placed(9, 8),
                     userMessageTimestampLocalHhmmss |-> Placed(17, 6) ],
         sent  |-> Placed(1, 22) ] >>

(* Out Of Sequence writes every byte where the model places it, and reads it from there *)
LayoutOutOfSequence ==
    \A at \in DOMAIN LaidOutOfSequence :
        LET laid == LaidOutOfSequence[at]
            read == DecodeOutOfSequence(laid.sent)
        IN  /\ EncodeOutOfSequence(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Technical Error Notice laid out: what each field holds, and the bytes the model sends it as *)
LaidTechnicalErrorNotice ==
    << [ value |-> [ receivedMessageType                         |-> Placed(1, 2),
                     precedingUserSequenceIdReceivedZeroesIfNone |-> Placed(3, 8),
                     errorCode                                   |-> Placed(11, 4),
                     errorPosition                               |-> Placed(15, 4),
                     errorMessage                                |-> Placed(19, 100),
                     startOfMessageInError                       |-> Placed(119, 100) ],
         sent  |-> Placed(1, 218) ] >>

(* Technical Error Notice writes every byte where the model places it, and reads it from there *)
LayoutTechnicalErrorNotice ==
    \A at \in DOMAIN LaidTechnicalErrorNotice :
        LET laid == LaidTechnicalErrorNotice[at]
            read == DecodeTechnicalErrorNotice(laid.sent)
        IN  /\ EncodeTechnicalErrorNotice(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Disconnection Acknowledgement laid out: what each field holds, and the bytes the model sends it as *)
LaidDisconnectionAcknowledgement ==
    << [ value |-> [ currentSessionId           |-> Placed(1, 4),
                     lastUserSequenceIdReceived |-> Placed(5, 8) ],
         sent  |-> Placed(1, 12) ] >>

(* Disconnection Acknowledgement writes every byte where the model places it, and reads it from there *)
LayoutDisconnectionAcknowledgement ==
    \A at \in DOMAIN LaidDisconnectionAcknowledgement :
        LET laid == LaidDisconnectionAcknowledgement[at]
            read == DecodeDisconnectionAcknowledgement(laid.sent)
        IN  /\ EncodeDisconnectionAcknowledgement(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* End Of Transmission laid out: what each field holds, and the bytes the model sends it as *)
LaidEndOfTransmission ==
    << [ value |-> [ endedSessionId                                                                                       |-> Placed(1, 4),
                     lastUserSequenceIdReceivedIfNoBusinessMessageHasBeenReceivedOnThisConnectionThisFieldIsEqualToZeroes |-> Placed(5, 8),
                     tradingEngineTimestampLocalHhmmss                                                                    |-> Placed(13, 6) ],
         sent  |-> Placed(1, 18) ] >>

(* End Of Transmission writes every byte where the model places it, and reads it from there *)
LayoutEndOfTransmission ==
    \A at \in DOMAIN LaidEndOfTransmission :
        LET laid == LaidEndOfTransmission[at]
            read == DecodeEndOfTransmission(laid.sent)
        IN  /\ EncodeEndOfTransmission(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Outgoing Messages Header laid out: what each field holds, and the bytes the model sends it as *)
LaidOutgoingMessagesHeader ==
    << [ value |-> [ tradingEngineTimestampLocalHhmmss |-> Placed(1, 6),
                     userSequenceId                    |-> Placed(7, 8),
                     exchangeMessageId                 |-> Placed(15, 6),
                     gapSequenceId                     |-> Placed(21, 2) ],
         sent  |-> Placed(1, 22) ] >>

(* Outgoing Messages Header writes every byte where the model places it, and reads it from there *)
LayoutOutgoingMessagesHeader ==
    \A at \in DOMAIN LaidOutgoingMessagesHeader :
        LET laid == LaidOutgoingMessagesHeader[at]
            read == DecodeOutgoingMessagesHeader(laid.sent)
        IN  /\ EncodeOutgoingMessagesHeader(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Clearing Data laid out: what each field holds, and the bytes the model sends it as *)
LaidClearingData ==
    << [ value |-> [ clearingInstruction |-> Placed(1, 12),
                     accountType         |-> Placed(13, 1),
                     openClose           |-> Placed(14, 1),
                     hedgeSpec           |-> Placed(15, 1),
                     filler5             |-> Placed(16, 5) ],
         sent  |-> Placed(1, 20) ] >>

(* Clearing Data writes every byte where the model places it, and reads it from there *)
LayoutClearingData ==
    \A at \in DOMAIN LaidClearingData :
        LET laid == LaidClearingData[at]
            read == DecodeClearingData(laid.sent)
        IN  /\ EncodeClearingData(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Owner Data laid out: what each field holds, and the bytes the model sends it as *)
LaidOwnerData ==
    << [ value |-> [ memo |-> Placed(1, 50) ],
         sent  |-> Placed(1, 50) ] >>

(* Owner Data writes every byte where the model places it, and reads it from there *)
LayoutOwnerData ==
    \A at \in DOMAIN LaidOwnerData :
        LET laid == LaidOwnerData[at]
            read == DecodeOwnerData(laid.sent)
        IN  /\ EncodeOwnerData(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Order Reply laid out: what each field holds, and the bytes the model sends it as *)
LaidOrderReply ==
    << [ value |-> [ outgoingMessagesHeader |-> LaidOutgoingMessagesHeader[1].value,
                     group                  |-> Placed(23, 2),
                     instrument             |-> Placed(25, 4),
                     traderId               |-> Placed(29, 8),
                     orderId                |-> Placed(37, 8),
                     status                 |-> Placed(45, 1),
                     verbSide               |-> Placed(46, 1),
                     quantityRemaining      |-> Placed(47, 8),
                     assignedPrice          |-> Placed(55, 10),
                     clearingData           |-> LaidClearingData[1].value,
                     ownerData              |-> LaidOwnerData[1].value ],
         sent  |-> LaidOutgoingMessagesHeader[1].sent \o Placed(23, 42) \o LaidClearingData[1].sent \o LaidOwnerData[1].sent ] >>

(* Order Reply writes every byte where the model places it, and reads it from there *)
LayoutOrderReply ==
    \A at \in DOMAIN LaidOrderReply :
        LET laid == LaidOrderReply[at]
            read == DecodeOrderReply(laid.sent)
        IN  /\ EncodeOrderReply(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Outgoing Messages Header laid out: what each field holds, and the bytes the model sends it as *)
LaidOutgoingMessagesHeader2 ==
    << [ value |-> [ tradingEngineTimestampLocalHhmmss |-> Placed(1, 6),
                     userSequenceId                    |-> Placed(7, 8),
                     exchangeMessageId                 |-> Placed(15, 6),
                     gapSequenceId                     |-> Placed(21, 2) ],
         sent  |-> Placed(1, 22) ] >>

(* Outgoing Messages Header writes every byte where the model places it, and reads it from there *)
LayoutOutgoingMessagesHeader2 ==
    \A at \in DOMAIN LaidOutgoingMessagesHeader2 :
        LET laid == LaidOutgoingMessagesHeader2[at]
            read == DecodeOutgoingMessagesHeader2(laid.sent)
        IN  /\ EncodeOutgoingMessagesHeader2(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Error Notice laid out: what each field holds, and the bytes the model sends it as *)
LaidErrorNotice ==
    << [ value |-> [ outgoingMessagesHeader |-> LaidOutgoingMessagesHeader2[1].value,
                     errorCode              |-> Placed(23, 4),
                     errorDescription       |-> Placed(27, 100) ],
         sent  |-> LaidOutgoingMessagesHeader2[1].sent \o Placed(23, 104) ] >>

(* Error Notice writes every byte where the model places it, and reads it from there *)
LayoutErrorNotice ==
    \A at \in DOMAIN LaidErrorNotice :
        LET laid == LaidErrorNotice[at]
            read == DecodeErrorNotice(laid.sent)
        IN  /\ EncodeErrorNotice(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Outgoing Messages Header laid out: what each field holds, and the bytes the model sends it as *)
LaidOutgoingMessagesHeader3 ==
    << [ value |-> [ tradingEngineTimestampLocalHhmmss |-> Placed(1, 6),
                     userSequenceId                    |-> Placed(7, 8),
                     exchangeMessageId                 |-> Placed(15, 6),
                     gapSequenceId                     |-> Placed(21, 2) ],
         sent  |-> Placed(1, 22) ] >>

(* Outgoing Messages Header writes every byte where the model places it, and reads it from there *)
LayoutOutgoingMessagesHeader3 ==
    \A at \in DOMAIN LaidOutgoingMessagesHeader3 :
        LET laid == LaidOutgoingMessagesHeader3[at]
            read == DecodeOutgoingMessagesHeader3(laid.sent)
        IN  /\ EncodeOutgoingMessagesHeader3(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Bulk Quote Data Acknowledgement laid out: what each field holds, and the bytes the model sends it as *)
LaidBulkQuoteDataAcknowledgement ==
    << [ value |-> [ outgoingMessagesHeader                   |-> LaidOutgoingMessagesHeader3[1].value,
                     group                                    |-> Placed(23, 2),
                     traderId                                 |-> Placed(25, 8),
                     quoteIdIdentifiesTradersQuoteOnThisGroup |-> Placed(33, 8) ],
         sent  |-> LaidOutgoingMessagesHeader3[1].sent \o Placed(23, 18) ] >>

(* Bulk Quote Data Acknowledgement writes every byte where the model places it, and reads it from there *)
LayoutBulkQuoteDataAcknowledgement ==
    \A at \in DOMAIN LaidBulkQuoteDataAcknowledgement :
        LET laid == LaidBulkQuoteDataAcknowledgement[at]
            read == DecodeBulkQuoteDataAcknowledgement(laid.sent)
        IN  /\ EncodeBulkQuoteDataAcknowledgement(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Outgoing Messages Header laid out: what each field holds, and the bytes the model sends it as *)
LaidOutgoingMessagesHeader4 ==
    << [ value |-> [ tradingEngineTimestampLocalHhmmss |-> Placed(1, 6),
                     userSequenceId                    |-> Placed(7, 8),
                     exchangeMessageId                 |-> Placed(15, 6),
                     gapSequenceId                     |-> Placed(21, 2) ],
         sent  |-> Placed(1, 22) ] >>

(* Outgoing Messages Header writes every byte where the model places it, and reads it from there *)
LayoutOutgoingMessagesHeader4 ==
    \A at \in DOMAIN LaidOutgoingMessagesHeader4 :
        LET laid == LaidOutgoingMessagesHeader4[at]
            read == DecodeOutgoingMessagesHeader4(laid.sent)
        IN  /\ EncodeOutgoingMessagesHeader4(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Clearing Data laid out: what each field holds, and the bytes the model sends it as *)
LaidClearingData2 ==
    << [ value |-> [ clearingInstruction |-> Placed(1, 12),
                     accountType         |-> Placed(13, 1),
                     openClose           |-> Placed(14, 1),
                     hedgeSpec           |-> Placed(15, 1),
                     filler5             |-> Placed(16, 5) ],
         sent  |-> Placed(1, 20) ] >>

(* Clearing Data writes every byte where the model places it, and reads it from there *)
LayoutClearingData2 ==
    \A at \in DOMAIN LaidClearingData2 :
        LET laid == LaidClearingData2[at]
            read == DecodeClearingData2(laid.sent)
        IN  /\ EncodeClearingData2(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Owner Data laid out: what each field holds, and the bytes the model sends it as *)
LaidOwnerData2 ==
    << [ value |-> [ memo |-> Placed(1, 50) ],
         sent  |-> Placed(1, 50) ] >>

(* Owner Data writes every byte where the model places it, and reads it from there *)
LayoutOwnerData2 ==
    \A at \in DOMAIN LaidOwnerData2 :
        LET laid == LaidOwnerData2[at]
            read == DecodeOwnerData2(laid.sent)
        IN  /\ EncodeOwnerData2(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Order Acknowledgement laid out: what each field holds, and the bytes the model sends it as *)
LaidOrderAcknowledgement ==
    << [ value |-> [ outgoingMessagesHeader |-> LaidOutgoingMessagesHeader4[1].value,
                     group                  |-> Placed(23, 2),
                     instrument             |-> Placed(25, 4),
                     traderId               |-> Placed(29, 8),
                     orderId                |-> Placed(37, 8),
                     status                 |-> Placed(45, 1),
                     verbSide               |-> Placed(46, 1),
                     quantity               |-> Placed(47, 8),
                     assignedPrice          |-> Placed(55, 10),
                     clearingData           |-> LaidClearingData2[1].value,
                     ownerData              |-> LaidOwnerData2[1].value,
                     originalOrderId        |-> Placed(135, 8),
                     filler6                |-> Placed(143, 6) ],
         sent  |-> LaidOutgoingMessagesHeader4[1].sent \o Placed(23, 42) \o LaidClearingData2[1].sent \o LaidOwnerData2[1].sent \o Placed(135, 14) ] >>

(* Order Acknowledgement writes every byte where the model places it, and reads it from there *)
LayoutOrderAcknowledgement ==
    \A at \in DOMAIN LaidOrderAcknowledgement :
        LET laid == LaidOrderAcknowledgement[at]
            read == DecodeOrderAcknowledgement(laid.sent)
        IN  /\ EncodeOrderAcknowledgement(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Outgoing Messages Header laid out: what each field holds, and the bytes the model sends it as *)
LaidOutgoingMessagesHeader5 ==
    << [ value |-> [ tradingEngineTimestampLocalHhmmss |-> Placed(1, 6),
                     userSequenceId                    |-> Placed(7, 8),
                     exchangeMessageId                 |-> Placed(15, 6),
                     gapSequenceId                     |-> Placed(21, 2) ],
         sent  |-> Placed(1, 22) ] >>

(* Outgoing Messages Header writes every byte where the model places it, and reads it from there *)
LayoutOutgoingMessagesHeader5 ==
    \A at \in DOMAIN LaidOutgoingMessagesHeader5 :
        LET laid == LaidOutgoingMessagesHeader5[at]
            read == DecodeOutgoingMessagesHeader5(laid.sent)
        IN  /\ EncodeOutgoingMessagesHeader5(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Global Cancellation Confirmation laid out: what each field holds, and the bytes the model sends it as *)
LaidGlobalCancellationConfirmation ==
    << [ value |-> [ outgoingMessagesHeader                         |-> LaidOutgoingMessagesHeader5[1].value,
                     group                                          |-> Placed(23, 2),
                     traderId                                       |-> Placed(25, 8),
                     typeOfCancellationOnlyQQuotesOnlyCanBeReturned |-> Placed(33, 1) ],
         sent  |-> LaidOutgoingMessagesHeader5[1].sent \o Placed(23, 11) ] >>

(* Global Cancellation Confirmation writes every byte where the model places it, and reads it from there *)
LayoutGlobalCancellationConfirmation ==
    \A at \in DOMAIN LaidGlobalCancellationConfirmation :
        LET laid == LaidGlobalCancellationConfirmation[at]
            read == DecodeGlobalCancellationConfirmation(laid.sent)
        IN  /\ EncodeGlobalCancellationConfirmation(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Outgoing Messages Header laid out: what each field holds, and the bytes the model sends it as *)
LaidOutgoingMessagesHeader6 ==
    << [ value |-> [ tradingEngineTimestampLocalHhmmss |-> Placed(1, 6),
                     userSequenceId                    |-> Placed(7, 8),
                     exchangeMessageId                 |-> Placed(15, 6),
                     gapSequenceId                     |-> Placed(21, 2) ],
         sent  |-> Placed(1, 22) ] >>

(* Outgoing Messages Header writes every byte where the model places it, and reads it from there *)
LayoutOutgoingMessagesHeader6 ==
    \A at \in DOMAIN LaidOutgoingMessagesHeader6 :
        LET laid == LaidOutgoingMessagesHeader6[at]
            read == DecodeOutgoingMessagesHeader6(laid.sent)
        IN  /\ EncodeOutgoingMessagesHeader6(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Clearing Data laid out: what each field holds, and the bytes the model sends it as *)
LaidClearingData3 ==
    << [ value |-> [ clearingInstruction |-> Placed(1, 12),
                     accountType         |-> Placed(13, 1),
                     openClose           |-> Placed(14, 1),
                     hedgeSpec           |-> Placed(15, 1),
                     filler5             |-> Placed(16, 5) ],
         sent  |-> Placed(1, 20) ] >>

(* Clearing Data writes every byte where the model places it, and reads it from there *)
LayoutClearingData3 ==
    \A at \in DOMAIN LaidClearingData3 :
        LET laid == LaidClearingData3[at]
            read == DecodeClearingData3(laid.sent)
        IN  /\ EncodeClearingData3(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Owner Data laid out: what each field holds, and the bytes the model sends it as *)
LaidOwnerData3 ==
    << [ value |-> [ memo |-> Placed(1, 50) ],
         sent  |-> Placed(1, 50) ] >>

(* Owner Data writes every byte where the model places it, and reads it from there *)
LayoutOwnerData3 ==
    \A at \in DOMAIN LaidOwnerData3 :
        LET laid == LaidOwnerData3[at]
            read == DecodeOwnerData3(laid.sent)
        IN  /\ EncodeOwnerData3(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Order Modification Acknowledgement laid out: what each field holds, and the bytes the model sends it as *)
LaidOrderModificationAcknowledgement ==
    << [ value |-> [ outgoingMessagesHeader |-> LaidOutgoingMessagesHeader6[1].value,
                     group                  |-> Placed(23, 2),
                     instrument             |-> Placed(25, 4),
                     traderId               |-> Placed(29, 8),
                     orderId                |-> Placed(37, 8),
                     status                 |-> Placed(45, 1),
                     verbSide               |-> Placed(46, 1),
                     quantity               |-> Placed(47, 8),
                     assignedPrice          |-> Placed(55, 10),
                     clearingData           |-> LaidClearingData3[1].value,
                     ownerData              |-> LaidOwnerData3[1].value,
                     originalOrderId        |-> Placed(135, 8),
                     filler6                |-> Placed(143, 6) ],
         sent  |-> LaidOutgoingMessagesHeader6[1].sent \o Placed(23, 42) \o LaidClearingData3[1].sent \o LaidOwnerData3[1].sent \o Placed(135, 14) ] >>

(* Order Modification Acknowledgement writes every byte where the model places it, and reads it from there *)
LayoutOrderModificationAcknowledgement ==
    \A at \in DOMAIN LaidOrderModificationAcknowledgement :
        LET laid == LaidOrderModificationAcknowledgement[at]
            read == DecodeOrderModificationAcknowledgement(laid.sent)
        IN  /\ EncodeOrderModificationAcknowledgement(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Outgoing Messages Header laid out: what each field holds, and the bytes the model sends it as *)
LaidOutgoingMessagesHeader7 ==
    << [ value |-> [ tradingEngineTimestampLocalHhmmss |-> Placed(1, 6),
                     userSequenceId                    |-> Placed(7, 8),
                     exchangeMessageId                 |-> Placed(15, 6),
                     gapSequenceId                     |-> Placed(21, 2) ],
         sent  |-> Placed(1, 22) ] >>

(* Outgoing Messages Header writes every byte where the model places it, and reads it from there *)
LayoutOutgoingMessagesHeader7 ==
    \A at \in DOMAIN LaidOutgoingMessagesHeader7 :
        LET laid == LaidOutgoingMessagesHeader7[at]
            read == DecodeOutgoingMessagesHeader7(laid.sent)
        IN  /\ EncodeOutgoingMessagesHeader7(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* New Strategy Instrument Acknowledgement Leg Definition Repeating Block laid out: what each field holds, and the bytes the model sends it as *)
LaidNewStrategyInstrumentAcknowledgementLegDefinitionRepeatingBlock ==
    << [ value |-> [ legGroup         |-> Placed(1, 2),
                     legInstrument    |-> Placed(3, 4),
                     legVerb          |-> Placed(7, 1),
                     filler1          |-> Placed(8, 1),
                     legQuantityRatio |-> Placed(9, 8) ],
         sent  |-> Placed(1, 16) ] >>

(* New Strategy Instrument Acknowledgement Leg Definition Repeating Block writes every byte where the model places it, and reads it from there *)
LayoutNewStrategyInstrumentAcknowledgementLegDefinitionRepeatingBlock ==
    \A at \in DOMAIN LaidNewStrategyInstrumentAcknowledgementLegDefinitionRepeatingBlock :
        LET laid == LaidNewStrategyInstrumentAcknowledgementLegDefinitionRepeatingBlock[at]
            read == DecodeNewStrategyInstrumentAcknowledgementLegDefinitionRepeatingBlock(laid.sent)
        IN  /\ EncodeNewStrategyInstrumentAcknowledgementLegDefinitionRepeatingBlock(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* New Strategy Instrument Acknowledgement laid out: what each field holds, and the bytes the model sends it as *)
LaidNewStrategyInstrumentAcknowledgement ==
    << [ value |-> [ outgoingMessagesHeader                                          |-> LaidOutgoingMessagesHeader7[1].value,
                     strategyGroup                                                   |-> Placed(23, 2),
                     strategyInstrument                                              |-> Placed(25, 4),
                     creationStatus                                                  |-> Placed(29, 1),
                     newStrategyInstrumentAcknowledgementLegDefinitionRepeatingBlock |-> <<LaidNewStrategyInstrumentAcknowledgementLegDefinitionRepeatingBlock[1].value, LaidNewStrategyInstrumentAcknowledgementLegDefinitionRepeatingBlock[1].value>> ],
         sent  |-> LaidOutgoingMessagesHeader7[1].sent \o Placed(23, 7) \o <<48, 50>> \o LaidNewStrategyInstrumentAcknowledgementLegDefinitionRepeatingBlock[1].sent \o LaidNewStrategyInstrumentAcknowledgementLegDefinitionRepeatingBlock[1].sent ] >>

(* New Strategy Instrument Acknowledgement writes every byte where the model places it, and reads it from there *)
LayoutNewStrategyInstrumentAcknowledgement ==
    \A at \in DOMAIN LaidNewStrategyInstrumentAcknowledgement :
        LET laid == LaidNewStrategyInstrumentAcknowledgement[at]
            read == DecodeNewStrategyInstrumentAcknowledgement(laid.sent)
        IN  /\ EncodeNewStrategyInstrumentAcknowledgement(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Outgoing Messages Header laid out: what each field holds, and the bytes the model sends it as *)
LaidOutgoingMessagesHeader8 ==
    << [ value |-> [ tradingEngineTimestampLocalHhmmss |-> Placed(1, 6),
                     userSequenceId                    |-> Placed(7, 8),
                     exchangeMessageId                 |-> Placed(15, 6),
                     gapSequenceId                     |-> Placed(21, 2) ],
         sent  |-> Placed(1, 22) ] >>

(* Outgoing Messages Header writes every byte where the model places it, and reads it from there *)
LayoutOutgoingMessagesHeader8 ==
    \A at \in DOMAIN LaidOutgoingMessagesHeader8 :
        LET laid == LaidOutgoingMessagesHeader8[at]
            read == DecodeOutgoingMessagesHeader8(laid.sent)
        IN  /\ EncodeOutgoingMessagesHeader8(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Standard Acknowledgement laid out: what each field holds, and the bytes the model sends it as *)
LaidStandardAcknowledgement ==
    << [ value |-> [ outgoingMessagesHeader          |-> LaidOutgoingMessagesHeader8[1].value,
                     traderId                        |-> Placed(23, 8),
                     originalMessageTypeAfGzMlOxOrRq |-> Placed(31, 2) ],
         sent  |-> LaidOutgoingMessagesHeader8[1].sent \o Placed(23, 10) ] >>

(* Standard Acknowledgement writes every byte where the model places it, and reads it from there *)
LayoutStandardAcknowledgement ==
    \A at \in DOMAIN LaidStandardAcknowledgement :
        LET laid == LaidStandardAcknowledgement[at]
            read == DecodeStandardAcknowledgement(laid.sent)
        IN  /\ EncodeStandardAcknowledgement(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Outgoing Messages Header laid out: what each field holds, and the bytes the model sends it as *)
LaidOutgoingMessagesHeader9 ==
    << [ value |-> [ tradingEngineTimestampLocalHhmmss |-> Placed(1, 6),
                     userSequenceId                    |-> Placed(7, 8),
                     exchangeMessageId                 |-> Placed(15, 6),
                     gapSequenceId                     |-> Placed(21, 2) ],
         sent  |-> Placed(1, 22) ] >>

(* Outgoing Messages Header writes every byte where the model places it, and reads it from there *)
LayoutOutgoingMessagesHeader9 ==
    \A at \in DOMAIN LaidOutgoingMessagesHeader9 :
        LET laid == LaidOutgoingMessagesHeader9[at]
            read == DecodeOutgoingMessagesHeader9(laid.sent)
        IN  /\ EncodeOutgoingMessagesHeader9(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Clearing Data laid out: what each field holds, and the bytes the model sends it as *)
LaidClearingData4 ==
    << [ value |-> [ clearingInstruction |-> Placed(1, 12),
                     accountType         |-> Placed(13, 1),
                     openClose           |-> Placed(14, 1),
                     hedgeSpec           |-> Placed(15, 1),
                     filler5             |-> Placed(16, 5) ],
         sent  |-> Placed(1, 20) ] >>

(* Clearing Data writes every byte where the model places it, and reads it from there *)
LayoutClearingData4 ==
    \A at \in DOMAIN LaidClearingData4 :
        LET laid == LaidClearingData4[at]
            read == DecodeClearingData4(laid.sent)
        IN  /\ EncodeClearingData4(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Owner Data laid out: what each field holds, and the bytes the model sends it as *)
LaidOwnerData4 ==
    << [ value |-> [ memo |-> Placed(1, 50) ],
         sent  |-> Placed(1, 50) ] >>

(* Owner Data writes every byte where the model places it, and reads it from there *)
LayoutOwnerData4 ==
    \A at \in DOMAIN LaidOwnerData4 :
        LET laid == LaidOwnerData4[at]
            read == DecodeOwnerData4(laid.sent)
        IN  /\ EncodeOwnerData4(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Order Cancellation Acknowledgement laid out: what each field holds, and the bytes the model sends it as *)
LaidOrderCancellationAcknowledgement ==
    << [ value |-> [ outgoingMessagesHeader |-> LaidOutgoingMessagesHeader9[1].value,
                     group                  |-> Placed(23, 2),
                     instrument             |-> Placed(25, 4),
                     traderId               |-> Placed(29, 8),
                     orderId                |-> Placed(37, 8),
                     status                 |-> Placed(45, 1),
                     verbSide               |-> Placed(46, 1),
                     quantity               |-> Placed(47, 8),
                     assignedPrice          |-> Placed(55, 10),
                     clearingData           |-> LaidClearingData4[1].value,
                     ownerData              |-> LaidOwnerData4[1].value,
                     originalOrderId        |-> Placed(135, 8),
                     filler6                |-> Placed(143, 6) ],
         sent  |-> LaidOutgoingMessagesHeader9[1].sent \o Placed(23, 42) \o LaidClearingData4[1].sent \o LaidOwnerData4[1].sent \o Placed(135, 14) ] >>

(* Order Cancellation Acknowledgement writes every byte where the model places it, and reads it from there *)
LayoutOrderCancellationAcknowledgement ==
    \A at \in DOMAIN LaidOrderCancellationAcknowledgement :
        LET laid == LaidOrderCancellationAcknowledgement[at]
            read == DecodeOrderCancellationAcknowledgement(laid.sent)
        IN  /\ EncodeOrderCancellationAcknowledgement(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Outgoing Messages Header laid out: what each field holds, and the bytes the model sends it as *)
LaidOutgoingMessagesHeader10 ==
    << [ value |-> [ tradingEngineTimestampLocalHhmmss |-> Placed(1, 6),
                     userSequenceId                    |-> Placed(7, 8),
                     exchangeMessageId                 |-> Placed(15, 6),
                     gapSequenceId                     |-> Placed(21, 2) ],
         sent  |-> Placed(1, 22) ] >>

(* Outgoing Messages Header writes every byte where the model places it, and reads it from there *)
LayoutOutgoingMessagesHeader10 ==
    \A at \in DOMAIN LaidOutgoingMessagesHeader10 :
        LET laid == LaidOutgoingMessagesHeader10[at]
            read == DecodeOutgoingMessagesHeader10(laid.sent)
        IN  /\ EncodeOutgoingMessagesHeader10(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Bulk Quote Acknowledgement Occurrence laid out: what each field holds, and the bytes the model sends it as *)
LaidBulkQuoteAcknowledgementOccurrence ==
    << [ value |-> [ quoteNumber |-> Placed(1, 3),
                     errorCode   |-> Placed(4, 4) ],
         sent  |-> Placed(1, 7) ] >>

(* Bulk Quote Acknowledgement Occurrence writes every byte where the model places it, and reads it from there *)
LayoutBulkQuoteAcknowledgementOccurrence ==
    \A at \in DOMAIN LaidBulkQuoteAcknowledgementOccurrence :
        LET laid == LaidBulkQuoteAcknowledgementOccurrence[at]
            read == DecodeBulkQuoteAcknowledgementOccurrence(laid.sent)
        IN  /\ EncodeBulkQuoteAcknowledgementOccurrence(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Bulk Quote Acknowledgement laid out: what each field holds, and the bytes the model sends it as *)
LaidBulkQuoteAcknowledgement ==
    << [ value |-> [ outgoingMessagesHeader             |-> LaidOutgoingMessagesHeader10[1].value,
                     group                              |-> Placed(23, 2),
                     quoteIdentifierOnThisGroup         |-> Placed(25, 8),
                     bulkQuoteAcknowledgementOccurrence |-> <<LaidBulkQuoteAcknowledgementOccurrence[1].value, LaidBulkQuoteAcknowledgementOccurrence[1].value>> ],
         sent  |-> LaidOutgoingMessagesHeader10[1].sent \o Placed(23, 10) \o <<48, 48, 50>> \o LaidBulkQuoteAcknowledgementOccurrence[1].sent \o LaidBulkQuoteAcknowledgementOccurrence[1].sent ] >>

(* Bulk Quote Acknowledgement writes every byte where the model places it, and reads it from there *)
LayoutBulkQuoteAcknowledgement ==
    \A at \in DOMAIN LaidBulkQuoteAcknowledgement :
        LET laid == LaidBulkQuoteAcknowledgement[at]
            read == DecodeBulkQuoteAcknowledgement(laid.sent)
        IN  /\ EncodeBulkQuoteAcknowledgement(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Outgoing Messages Header laid out: what each field holds, and the bytes the model sends it as *)
LaidOutgoingMessagesHeader11 ==
    << [ value |-> [ tradingEngineTimestampLocalHhmmss |-> Placed(1, 6),
                     userSequenceId                    |-> Placed(7, 8),
                     exchangeMessageId                 |-> Placed(15, 6),
                     gapSequenceId                     |-> Placed(21, 2) ],
         sent  |-> Placed(1, 22) ] >>

(* Outgoing Messages Header writes every byte where the model places it, and reads it from there *)
LayoutOutgoingMessagesHeader11 ==
    \A at \in DOMAIN LaidOutgoingMessagesHeader11 :
        LET laid == LaidOutgoingMessagesHeader11[at]
            read == DecodeOutgoingMessagesHeader11(laid.sent)
        IN  /\ EncodeOutgoingMessagesHeader11(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Bulk Command Acknowledgement Occurrence laid out: what each field holds, and the bytes the model sends it as *)
LaidBulkCommandAcknowledgementOccurrence ==
    << [ value |-> [ commandNumber |-> Placed(1, 4),
                     errorCode     |-> Placed(5, 4) ],
         sent  |-> Placed(1, 8) ] >>

(* Bulk Command Acknowledgement Occurrence writes every byte where the model places it, and reads it from there *)
LayoutBulkCommandAcknowledgementOccurrence ==
    \A at \in DOMAIN LaidBulkCommandAcknowledgementOccurrence :
        LET laid == LaidBulkCommandAcknowledgementOccurrence[at]
            read == DecodeBulkCommandAcknowledgementOccurrence(laid.sent)
        IN  /\ EncodeBulkCommandAcknowledgementOccurrence(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Bulk Command Acknowledgement laid out: what each field holds, and the bytes the model sends it as *)
LaidBulkCommandAcknowledgement ==
    << [ value |-> [ outgoingMessagesHeader               |-> LaidOutgoingMessagesHeader11[1].value,
                     bulkCommandAcknowledgementOccurrence |-> <<LaidBulkCommandAcknowledgementOccurrence[1].value, LaidBulkCommandAcknowledgementOccurrence[1].value>> ],
         sent  |-> LaidOutgoingMessagesHeader11[1].sent \o <<48, 48, 48, 50>> \o LaidBulkCommandAcknowledgementOccurrence[1].sent \o LaidBulkCommandAcknowledgementOccurrence[1].sent ] >>

(* Bulk Command Acknowledgement writes every byte where the model places it, and reads it from there *)
LayoutBulkCommandAcknowledgement ==
    \A at \in DOMAIN LaidBulkCommandAcknowledgement :
        LET laid == LaidBulkCommandAcknowledgement[at]
            read == DecodeBulkCommandAcknowledgement(laid.sent)
        IN  /\ EncodeBulkCommandAcknowledgement(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Outgoing Messages Header laid out: what each field holds, and the bytes the model sends it as *)
LaidOutgoingMessagesHeader12 ==
    << [ value |-> [ tradingEngineTimestampLocalHhmmss |-> Placed(1, 6),
                     userSequenceId                    |-> Placed(7, 8),
                     exchangeMessageId                 |-> Placed(15, 6),
                     gapSequenceId                     |-> Placed(21, 2) ],
         sent  |-> Placed(1, 22) ] >>

(* Outgoing Messages Header writes every byte where the model places it, and reads it from there *)
LayoutOutgoingMessagesHeader12 ==
    \A at \in DOMAIN LaidOutgoingMessagesHeader12 :
        LET laid == LaidOutgoingMessagesHeader12[at]
            read == DecodeOutgoingMessagesHeader12(laid.sent)
        IN  /\ EncodeOutgoingMessagesHeader12(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Risk Limits Usage Occurrence laid out: what each field holds, and the bytes the model sends it as *)
LaidRiskLimitsUsageOccurrence ==
    << [ value |-> [ usageTrader  |-> Placed(1, 4),
                     usageGroup   |-> Placed(5, 2),
                     usageStatus  |-> Placed(7, 1),
                     limitType    |-> Placed(8, 1),
                     currentUsage |-> Placed(9, 10),
                     limitValue   |-> Placed(19, 10) ],
         sent  |-> Placed(1, 28) ] >>

(* Risk Limits Usage Occurrence writes every byte where the model places it, and reads it from there *)
LayoutRiskLimitsUsageOccurrence ==
    \A at \in DOMAIN LaidRiskLimitsUsageOccurrence :
        LET laid == LaidRiskLimitsUsageOccurrence[at]
            read == DecodeRiskLimitsUsageOccurrence(laid.sent)
        IN  /\ EncodeRiskLimitsUsageOccurrence(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Risk Limits Usage laid out: what each field holds, and the bytes the model sends it as *)
LaidRiskLimitsUsage ==
    << [ value |-> [ outgoingMessagesHeader    |-> LaidOutgoingMessagesHeader12[1].value,
                     riskLimitsUsageOccurrence |-> <<LaidRiskLimitsUsageOccurrence[1].value, LaidRiskLimitsUsageOccurrence[1].value>> ],
         sent  |-> LaidOutgoingMessagesHeader12[1].sent \o <<48, 48, 48, 50>> \o LaidRiskLimitsUsageOccurrence[1].sent \o LaidRiskLimitsUsageOccurrence[1].sent ] >>

(* Risk Limits Usage writes every byte where the model places it, and reads it from there *)
LayoutRiskLimitsUsage ==
    \A at \in DOMAIN LaidRiskLimitsUsage :
        LET laid == LaidRiskLimitsUsage[at]
            read == DecodeRiskLimitsUsage(laid.sent)
        IN  /\ EncodeRiskLimitsUsage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Outgoing Messages Header laid out: what each field holds, and the bytes the model sends it as *)
LaidOutgoingMessagesHeader13 ==
    << [ value |-> [ tradingEngineTimestampLocalHhmmss |-> Placed(1, 6),
                     userSequenceId                    |-> Placed(7, 8),
                     exchangeMessageId                 |-> Placed(15, 6),
                     gapSequenceId                     |-> Placed(21, 2) ],
         sent  |-> Placed(1, 22) ] >>

(* Outgoing Messages Header writes every byte where the model places it, and reads it from there *)
LayoutOutgoingMessagesHeader13 ==
    \A at \in DOMAIN LaidOutgoingMessagesHeader13 :
        LET laid == LaidOutgoingMessagesHeader13[at]
            read == DecodeOutgoingMessagesHeader13(laid.sent)
        IN  /\ EncodeOutgoingMessagesHeader13(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Excluded Instrument Notice Occurrence laid out: what each field holds, and the bytes the model sends it as *)
LaidExcludedInstrumentNoticeOccurrence ==
    << [ value |-> [ instrument |-> Placed(1, 4) ],
         sent  |-> Placed(1, 4) ] >>

(* Excluded Instrument Notice Occurrence writes every byte where the model places it, and reads it from there *)
LayoutExcludedInstrumentNoticeOccurrence ==
    \A at \in DOMAIN LaidExcludedInstrumentNoticeOccurrence :
        LET laid == LaidExcludedInstrumentNoticeOccurrence[at]
            read == DecodeExcludedInstrumentNoticeOccurrence(laid.sent)
        IN  /\ EncodeExcludedInstrumentNoticeOccurrence(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Excluded Instrument Notice laid out: what each field holds, and the bytes the model sends it as *)
LaidExcludedInstrumentNotice ==
    << [ value |-> [ outgoingMessagesHeader             |-> LaidOutgoingMessagesHeader13[1].value,
                     group                              |-> Placed(23, 2),
                     filler2                            |-> Placed(25, 2),
                     traderId                           |-> Placed(27, 8),
                     filler4                            |-> Placed(35, 4),
                     excludedInstrumentNoticeOccurrence |-> <<LaidExcludedInstrumentNoticeOccurrence[1].value, LaidExcludedInstrumentNoticeOccurrence[1].value>> ],
         sent  |-> LaidOutgoingMessagesHeader13[1].sent \o Placed(23, 16) \o <<48, 48, 48, 50>> \o LaidExcludedInstrumentNoticeOccurrence[1].sent \o LaidExcludedInstrumentNoticeOccurrence[1].sent ] >>

(* Excluded Instrument Notice writes every byte where the model places it, and reads it from there *)
LayoutExcludedInstrumentNotice ==
    \A at \in DOMAIN LaidExcludedInstrumentNotice :
        LET laid == LaidExcludedInstrumentNotice[at]
            read == DecodeExcludedInstrumentNotice(laid.sent)
        IN  /\ EncodeExcludedInstrumentNotice(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Outgoing Messages Header laid out: what each field holds, and the bytes the model sends it as *)
LaidOutgoingMessagesHeader14 ==
    << [ value |-> [ tradingEngineTimestampLocalHhmmss |-> Placed(1, 6),
                     userSequenceId                    |-> Placed(7, 8),
                     exchangeMessageId                 |-> Placed(15, 6),
                     gapSequenceId                     |-> Placed(21, 2) ],
         sent  |-> Placed(1, 22) ] >>

(* Outgoing Messages Header writes every byte where the model places it, and reads it from there *)
LayoutOutgoingMessagesHeader14 ==
    \A at \in DOMAIN LaidOutgoingMessagesHeader14 :
        LET laid == LaidOutgoingMessagesHeader14[at]
            read == DecodeOutgoingMessagesHeader14(laid.sent)
        IN  /\ EncodeOutgoingMessagesHeader14(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Group State Change laid out: what each field holds, and the bytes the model sends it as *)
LaidGroupStateChange ==
    << [ value |-> [ outgoingMessagesHeader |-> LaidOutgoingMessagesHeader14[1].value,
                     group                  |-> Placed(23, 2),
                     groupState             |-> Placed(25, 1) ],
         sent  |-> LaidOutgoingMessagesHeader14[1].sent \o Placed(23, 3) ] >>

(* Group State Change writes every byte where the model places it, and reads it from there *)
LayoutGroupStateChange ==
    \A at \in DOMAIN LaidGroupStateChange :
        LET laid == LaidGroupStateChange[at]
            read == DecodeGroupStateChange(laid.sent)
        IN  /\ EncodeGroupStateChange(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Outgoing Messages Header laid out: what each field holds, and the bytes the model sends it as *)
LaidOutgoingMessagesHeader15 ==
    << [ value |-> [ tradingEngineTimestampLocalHhmmss |-> Placed(1, 6),
                     userSequenceId                    |-> Placed(7, 8),
                     exchangeMessageId                 |-> Placed(15, 6),
                     gapSequenceId                     |-> Placed(21, 2) ],
         sent  |-> Placed(1, 22) ] >>

(* Outgoing Messages Header writes every byte where the model places it, and reads it from there *)
LayoutOutgoingMessagesHeader15 ==
    \A at \in DOMAIN LaidOutgoingMessagesHeader15 :
        LET laid == LaidOutgoingMessagesHeader15[at]
            read == DecodeOutgoingMessagesHeader15(laid.sent)
        IN  /\ EncodeOutgoingMessagesHeader15(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Instrument State Change laid out: what each field holds, and the bytes the model sends it as *)
LaidInstrumentStateChange ==
    << [ value |-> [ outgoingMessagesHeader |-> LaidOutgoingMessagesHeader15[1].value,
                     group                  |-> Placed(23, 2),
                     instrument             |-> Placed(25, 4),
                     instrumentState        |-> Placed(29, 1) ],
         sent  |-> LaidOutgoingMessagesHeader15[1].sent \o Placed(23, 7) ] >>

(* Instrument State Change writes every byte where the model places it, and reads it from there *)
LayoutInstrumentStateChange ==
    \A at \in DOMAIN LaidInstrumentStateChange :
        LET laid == LaidInstrumentStateChange[at]
            read == DecodeInstrumentStateChange(laid.sent)
        IN  /\ EncodeInstrumentStateChange(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Outgoing Messages Header laid out: what each field holds, and the bytes the model sends it as *)
LaidOutgoingMessagesHeader16 ==
    << [ value |-> [ tradingEngineTimestampLocalHhmmss |-> Placed(1, 6),
                     userSequenceId                    |-> Placed(7, 8),
                     exchangeMessageId                 |-> Placed(15, 6),
                     gapSequenceId                     |-> Placed(21, 2) ],
         sent  |-> Placed(1, 22) ] >>

(* Outgoing Messages Header writes every byte where the model places it, and reads it from there *)
LayoutOutgoingMessagesHeader16 ==
    \A at \in DOMAIN LaidOutgoingMessagesHeader16 :
        LET laid == LaidOutgoingMessagesHeader16[at]
            read == DecodeOutgoingMessagesHeader16(laid.sent)
        IN  /\ EncodeOutgoingMessagesHeader16(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Clearing Data laid out: what each field holds, and the bytes the model sends it as *)
LaidClearingData5 ==
    << [ value |-> [ clearingInstruction |-> Placed(1, 12),
                     accountType         |-> Placed(13, 1),
                     openClose           |-> Placed(14, 1),
                     hedgeSpec           |-> Placed(15, 1),
                     filler5             |-> Placed(16, 5) ],
         sent  |-> Placed(1, 20) ] >>

(* Clearing Data writes every byte where the model places it, and reads it from there *)
LayoutClearingData5 ==
    \A at \in DOMAIN LaidClearingData5 :
        LET laid == LaidClearingData5[at]
            read == DecodeClearingData5(laid.sent)
        IN  /\ EncodeClearingData5(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Owner Data laid out: what each field holds, and the bytes the model sends it as *)
LaidOwnerData5 ==
    << [ value |-> [ memo |-> Placed(1, 50) ],
         sent  |-> Placed(1, 50) ] >>

(* Owner Data writes every byte where the model places it, and reads it from there *)
LayoutOwnerData5 ==
    \A at \in DOMAIN LaidOwnerData5 :
        LET laid == LaidOwnerData5[at]
            read == DecodeOwnerData5(laid.sent)
        IN  /\ EncodeOwnerData5(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Leg Execution Notice laid out: what each field holds, and the bytes the model sends it as *)
LaidLegExecutionNotice ==
    << [ value |-> [ outgoingMessagesHeader                      |-> LaidOutgoingMessagesHeader16[1].value,
                     group                                       |-> Placed(23, 2),
                     instrument                                  |-> Placed(25, 4),
                     traderId                                    |-> Placed(29, 8),
                     referenceIdOrderIdOrQuoteId                 |-> Placed(37, 8),
                     verbSide                                    |-> Placed(45, 1),
                     quantityTraded                              |-> Placed(46, 8),
                     tradePrice                                  |-> Placed(54, 10),
                     tradingEngineTimestampOfTheTradeLocalHhmmss |-> Placed(64, 6),
                     clearingData                                |-> LaidClearingData5[1].value,
                     ownerData                                   |-> LaidOwnerData5[1].value,
                     specialTradeIndicator                       |-> Placed(140, 1),
                     priceType                                   |-> Placed(141, 1),
                     tradeType                                   |-> Placed(142, 1),
                     filler6                                     |-> Placed(143, 6),
                     tradeNumber                                 |-> Placed(149, 8),
                     tradeMemo                                   |-> Placed(157, 50),
                     originalReferenceId                         |-> Placed(207, 8),
                     idCodeForTheCounterpartParticipant          |-> Placed(215, 4),
                     strategyGroup                               |-> Placed(219, 2),
                     strategyInstrumentId                        |-> Placed(221, 4),
                     strategyVerbSide                            |-> Placed(225, 1),
                     strategyTradeNumber                         |-> Placed(226, 8),
                     legNumber                                   |-> Placed(234, 2) ],
         sent  |-> LaidOutgoingMessagesHeader16[1].sent \o Placed(23, 47) \o LaidClearingData5[1].sent \o LaidOwnerData5[1].sent \o Placed(140, 96) ] >>

(* Leg Execution Notice writes every byte where the model places it, and reads it from there *)
LayoutLegExecutionNotice ==
    \A at \in DOMAIN LaidLegExecutionNotice :
        LET laid == LaidLegExecutionNotice[at]
            read == DecodeLegExecutionNotice(laid.sent)
        IN  /\ EncodeLegExecutionNotice(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Outgoing Messages Header laid out: what each field holds, and the bytes the model sends it as *)
LaidOutgoingMessagesHeader17 ==
    << [ value |-> [ tradingEngineTimestampLocalHhmmss |-> Placed(1, 6),
                     userSequenceId                    |-> Placed(7, 8),
                     exchangeMessageId                 |-> Placed(15, 6),
                     gapSequenceId                     |-> Placed(21, 2) ],
         sent  |-> Placed(1, 22) ] >>

(* Outgoing Messages Header writes every byte where the model places it, and reads it from there *)
LayoutOutgoingMessagesHeader17 ==
    \A at \in DOMAIN LaidOutgoingMessagesHeader17 :
        LET laid == LaidOutgoingMessagesHeader17[at]
            read == DecodeOutgoingMessagesHeader17(laid.sent)
        IN  /\ EncodeOutgoingMessagesHeader17(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Counterpart Owner Data laid out: what each field holds, and the bytes the model sends it as *)
LaidCounterpartOwnerData ==
    << [ value |-> [ memo |-> Placed(1, 50) ],
         sent  |-> Placed(1, 50) ] >>

(* Counterpart Owner Data writes every byte where the model places it, and reads it from there *)
LayoutCounterpartOwnerData ==
    \A at \in DOMAIN LaidCounterpartOwnerData :
        LET laid == LaidCounterpartOwnerData[at]
            read == DecodeCounterpartOwnerData(laid.sent)
        IN  /\ EncodeCounterpartOwnerData(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Overstepped Order Or Quote Notice laid out: what each field holds, and the bytes the model sends it as *)
LaidOversteppedOrderOrQuoteNotice ==
    << [ value |-> [ outgoingMessagesHeader |-> LaidOutgoingMessagesHeader17[1].value,
                     group                  |-> Placed(23, 2),
                     instrument             |-> Placed(25, 4),
                     verb                   |-> Placed(29, 1),
                     orderType              |-> Placed(30, 1),
                     traderId               |-> Placed(31, 8),
                     orderId                |-> Placed(39, 8),
                     counterpartTraderId    |-> Placed(47, 8),
                     counterpartOrderId     |-> Placed(55, 8),
                     counterpartOwnerData   |-> LaidCounterpartOwnerData[1].value ],
         sent  |-> LaidOutgoingMessagesHeader17[1].sent \o Placed(23, 40) \o LaidCounterpartOwnerData[1].sent ] >>

(* Overstepped Order Or Quote Notice writes every byte where the model places it, and reads it from there *)
LayoutOversteppedOrderOrQuoteNotice ==
    \A at \in DOMAIN LaidOversteppedOrderOrQuoteNotice :
        LET laid == LaidOversteppedOrderOrQuoteNotice[at]
            read == DecodeOversteppedOrderOrQuoteNotice(laid.sent)
        IN  /\ EncodeOversteppedOrderOrQuoteNotice(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Outgoing Messages Header laid out: what each field holds, and the bytes the model sends it as *)
LaidOutgoingMessagesHeader18 ==
    << [ value |-> [ tradingEngineTimestampLocalHhmmss |-> Placed(1, 6),
                     userSequenceId                    |-> Placed(7, 8),
                     exchangeMessageId                 |-> Placed(15, 6),
                     gapSequenceId                     |-> Placed(21, 2) ],
         sent  |-> Placed(1, 22) ] >>

(* Outgoing Messages Header writes every byte where the model places it, and reads it from there *)
LayoutOutgoingMessagesHeader18 ==
    \A at \in DOMAIN LaidOutgoingMessagesHeader18 :
        LET laid == LaidOutgoingMessagesHeader18[at]
            read == DecodeOutgoingMessagesHeader18(laid.sent)
        IN  /\ EncodeOutgoingMessagesHeader18(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Cancellation Of All Quotes Notice laid out: what each field holds, and the bytes the model sends it as *)
LaidCancellationOfAllQuotesNotice ==
    << [ value |-> [ outgoingMessagesHeader |-> LaidOutgoingMessagesHeader18[1].value,
                     group                  |-> Placed(23, 2),
                     instrument             |-> Placed(25, 4),
                     traderId               |-> Placed(29, 8),
                     cancelReason           |-> Placed(37, 1) ],
         sent  |-> LaidOutgoingMessagesHeader18[1].sent \o Placed(23, 15) ] >>

(* Cancellation Of All Quotes Notice writes every byte where the model places it, and reads it from there *)
LayoutCancellationOfAllQuotesNotice ==
    \A at \in DOMAIN LaidCancellationOfAllQuotesNotice :
        LET laid == LaidCancellationOfAllQuotesNotice[at]
            read == DecodeCancellationOfAllQuotesNotice(laid.sent)
        IN  /\ EncodeCancellationOfAllQuotesNotice(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Outgoing Messages Header laid out: what each field holds, and the bytes the model sends it as *)
LaidOutgoingMessagesHeader19 ==
    << [ value |-> [ tradingEngineTimestampLocalHhmmss |-> Placed(1, 6),
                     userSequenceId                    |-> Placed(7, 8),
                     exchangeMessageId                 |-> Placed(15, 6),
                     gapSequenceId                     |-> Placed(21, 2) ],
         sent  |-> Placed(1, 22) ] >>

(* Outgoing Messages Header writes every byte where the model places it, and reads it from there *)
LayoutOutgoingMessagesHeader19 ==
    \A at \in DOMAIN LaidOutgoingMessagesHeader19 :
        LET laid == LaidOutgoingMessagesHeader19[at]
            read == DecodeOutgoingMessagesHeader19(laid.sent)
        IN  /\ EncodeOutgoingMessagesHeader19(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Clearing Data laid out: what each field holds, and the bytes the model sends it as *)
LaidClearingData6 ==
    << [ value |-> [ clearingInstruction |-> Placed(1, 12),
                     accountType         |-> Placed(13, 1),
                     openClose           |-> Placed(14, 1),
                     hedgeSpec           |-> Placed(15, 1),
                     filler5             |-> Placed(16, 5) ],
         sent  |-> Placed(1, 20) ] >>

(* Clearing Data writes every byte where the model places it, and reads it from there *)
LayoutClearingData6 ==
    \A at \in DOMAIN LaidClearingData6 :
        LET laid == LaidClearingData6[at]
            read == DecodeClearingData6(laid.sent)
        IN  /\ EncodeClearingData6(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Owner Data laid out: what each field holds, and the bytes the model sends it as *)
LaidOwnerData6 ==
    << [ value |-> [ memo |-> Placed(1, 50) ],
         sent  |-> Placed(1, 50) ] >>

(* Owner Data writes every byte where the model places it, and reads it from there *)
LayoutOwnerData6 ==
    \A at \in DOMAIN LaidOwnerData6 :
        LET laid == LaidOwnerData6[at]
            read == DecodeOwnerData6(laid.sent)
        IN  /\ EncodeOwnerData6(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Execution Notice laid out: what each field holds, and the bytes the model sends it as *)
LaidExecutionNotice ==
    << [ value |-> [ outgoingMessagesHeader                      |-> LaidOutgoingMessagesHeader19[1].value,
                     group                                       |-> Placed(23, 2),
                     instrument                                  |-> Placed(25, 4),
                     traderId                                    |-> Placed(29, 8),
                     referenceIdOrderIdOrQuoteId                 |-> Placed(37, 8),
                     verbSide                                    |-> Placed(45, 1),
                     quantityTraded                              |-> Placed(46, 8),
                     tradePrice                                  |-> Placed(54, 10),
                     tradingEngineTimestampOfTheTradeLocalHhmmss |-> Placed(64, 6),
                     clearingData                                |-> LaidClearingData6[1].value,
                     ownerData                                   |-> LaidOwnerData6[1].value,
                     specialTradeIndicator                       |-> Placed(140, 1),
                     priceType                                   |-> Placed(141, 1),
                     tradeType                                   |-> Placed(142, 1),
                     filler6                                     |-> Placed(143, 6),
                     tradeNumber                                 |-> Placed(149, 8),
                     tradeMemo                                   |-> Placed(157, 50),
                     originalReferenceId                         |-> Placed(207, 8),
                     idCodeForTheCounterpartParticipant          |-> Placed(215, 4) ],
         sent  |-> LaidOutgoingMessagesHeader19[1].sent \o Placed(23, 47) \o LaidClearingData6[1].sent \o LaidOwnerData6[1].sent \o Placed(140, 79) ] >>

(* Execution Notice writes every byte where the model places it, and reads it from there *)
LayoutExecutionNotice ==
    \A at \in DOMAIN LaidExecutionNotice :
        LET laid == LaidExecutionNotice[at]
            read == DecodeExecutionNotice(laid.sent)
        IN  /\ EncodeExecutionNotice(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Outgoing Messages Header laid out: what each field holds, and the bytes the model sends it as *)
LaidOutgoingMessagesHeader20 ==
    << [ value |-> [ tradingEngineTimestampLocalHhmmss |-> Placed(1, 6),
                     userSequenceId                    |-> Placed(7, 8),
                     exchangeMessageId                 |-> Placed(15, 6),
                     gapSequenceId                     |-> Placed(21, 2) ],
         sent  |-> Placed(1, 22) ] >>

(* Outgoing Messages Header writes every byte where the model places it, and reads it from there *)
LayoutOutgoingMessagesHeader20 ==
    \A at \in DOMAIN LaidOutgoingMessagesHeader20 :
        LET laid == LaidOutgoingMessagesHeader20[at]
            read == DecodeOutgoingMessagesHeader20(laid.sent)
        IN  /\ EncodeOutgoingMessagesHeader20(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Clearing Data laid out: what each field holds, and the bytes the model sends it as *)
LaidClearingData7 ==
    << [ value |-> [ clearingInstruction |-> Placed(1, 12),
                     accountType         |-> Placed(13, 1),
                     openClose           |-> Placed(14, 1),
                     hedgeSpec           |-> Placed(15, 1),
                     filler5             |-> Placed(16, 5) ],
         sent  |-> Placed(1, 20) ] >>

(* Clearing Data writes every byte where the model places it, and reads it from there *)
LayoutClearingData7 ==
    \A at \in DOMAIN LaidClearingData7 :
        LET laid == LaidClearingData7[at]
            read == DecodeClearingData7(laid.sent)
        IN  /\ EncodeClearingData7(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Owner Data laid out: what each field holds, and the bytes the model sends it as *)
LaidOwnerData7 ==
    << [ value |-> [ memo |-> Placed(1, 50) ],
         sent  |-> Placed(1, 50) ] >>

(* Owner Data writes every byte where the model places it, and reads it from there *)
LayoutOwnerData7 ==
    \A at \in DOMAIN LaidOwnerData7 :
        LET laid == LaidOwnerData7[at]
            read == DecodeOwnerData7(laid.sent)
        IN  /\ EncodeOwnerData7(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Execution Cancellation Notice laid out: what each field holds, and the bytes the model sends it as *)
LaidExecutionCancellationNotice ==
    << [ value |-> [ outgoingMessagesHeader                      |-> LaidOutgoingMessagesHeader20[1].value,
                     group                                       |-> Placed(23, 2),
                     instrument                                  |-> Placed(25, 4),
                     traderId                                    |-> Placed(29, 8),
                     referenceIdOrderIdOrQuoteId                 |-> Placed(37, 8),
                     verbSide                                    |-> Placed(45, 1),
                     quantityTraded                              |-> Placed(46, 8),
                     tradePrice                                  |-> Placed(54, 10),
                     tradingEngineTimestampOfTheTradeLocalHhmmss |-> Placed(64, 6),
                     clearingData                                |-> LaidClearingData7[1].value,
                     ownerData                                   |-> LaidOwnerData7[1].value,
                     specialTradeIndicator                       |-> Placed(140, 1),
                     priceType                                   |-> Placed(141, 1),
                     tradeType                                   |-> Placed(142, 1),
                     filler6                                     |-> Placed(143, 6),
                     tradeNumber                                 |-> Placed(149, 8),
                     tradeMemo                                   |-> Placed(157, 50),
                     originalReferenceId                         |-> Placed(207, 8),
                     idCodeForTheCounterpartParticipant          |-> Placed(215, 4) ],
         sent  |-> LaidOutgoingMessagesHeader20[1].sent \o Placed(23, 47) \o LaidClearingData7[1].sent \o LaidOwnerData7[1].sent \o Placed(140, 79) ] >>

(* Execution Cancellation Notice writes every byte where the model places it, and reads it from there *)
LayoutExecutionCancellationNotice ==
    \A at \in DOMAIN LaidExecutionCancellationNotice :
        LET laid == LaidExecutionCancellationNotice[at]
            read == DecodeExecutionCancellationNotice(laid.sent)
        IN  /\ EncodeExecutionCancellationNotice(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Outgoing Messages Header laid out: what each field holds, and the bytes the model sends it as *)
LaidOutgoingMessagesHeader21 ==
    << [ value |-> [ tradingEngineTimestampLocalHhmmss |-> Placed(1, 6),
                     userSequenceId                    |-> Placed(7, 8),
                     exchangeMessageId                 |-> Placed(15, 6),
                     gapSequenceId                     |-> Placed(21, 2) ],
         sent  |-> Placed(1, 22) ] >>

(* Outgoing Messages Header writes every byte where the model places it, and reads it from there *)
LayoutOutgoingMessagesHeader21 ==
    \A at \in DOMAIN LaidOutgoingMessagesHeader21 :
        LET laid == LaidOutgoingMessagesHeader21[at]
            read == DecodeOutgoingMessagesHeader21(laid.sent)
        IN  /\ EncodeOutgoingMessagesHeader21(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Clearing Data laid out: what each field holds, and the bytes the model sends it as *)
LaidClearingData8 ==
    << [ value |-> [ clearingInstruction |-> Placed(1, 12),
                     accountType         |-> Placed(13, 1),
                     openClose           |-> Placed(14, 1),
                     hedgeSpec           |-> Placed(15, 1),
                     filler5             |-> Placed(16, 5) ],
         sent  |-> Placed(1, 20) ] >>

(* Clearing Data writes every byte where the model places it, and reads it from there *)
LayoutClearingData8 ==
    \A at \in DOMAIN LaidClearingData8 :
        LET laid == LaidClearingData8[at]
            read == DecodeClearingData8(laid.sent)
        IN  /\ EncodeClearingData8(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Owner Data laid out: what each field holds, and the bytes the model sends it as *)
LaidOwnerData8 ==
    << [ value |-> [ memo |-> Placed(1, 50) ],
         sent  |-> Placed(1, 50) ] >>

(* Owner Data writes every byte where the model places it, and reads it from there *)
LayoutOwnerData8 ==
    \A at \in DOMAIN LaidOwnerData8 :
        LET laid == LaidOwnerData8[at]
            read == DecodeOwnerData8(laid.sent)
        IN  /\ EncodeOwnerData8(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Leg Execution Cancellation Notice laid out: what each field holds, and the bytes the model sends it as *)
LaidLegExecutionCancellationNotice ==
    << [ value |-> [ outgoingMessagesHeader                      |-> LaidOutgoingMessagesHeader21[1].value,
                     group                                       |-> Placed(23, 2),
                     instrument                                  |-> Placed(25, 4),
                     traderId                                    |-> Placed(29, 8),
                     referenceIdOrderIdOrQuoteId                 |-> Placed(37, 8),
                     verbSide                                    |-> Placed(45, 1),
                     quantityTraded                              |-> Placed(46, 8),
                     tradePrice                                  |-> Placed(54, 10),
                     tradingEngineTimestampOfTheTradeLocalHhmmss |-> Placed(64, 6),
                     clearingData                                |-> LaidClearingData8[1].value,
                     ownerData                                   |-> LaidOwnerData8[1].value,
                     specialTradeIndicator                       |-> Placed(140, 1),
                     priceType                                   |-> Placed(141, 1),
                     tradeType                                   |-> Placed(142, 1),
                     filler6                                     |-> Placed(143, 6),
                     tradeNumber                                 |-> Placed(149, 8),
                     tradeMemo                                   |-> Placed(157, 50),
                     originalReferenceId                         |-> Placed(207, 8),
                     idCodeForTheCounterpartParticipant          |-> Placed(215, 4),
                     strategyGroup                               |-> Placed(219, 2),
                     strategyInstrumentId                        |-> Placed(221, 4),
                     strategyVerbSide                            |-> Placed(225, 1),
                     strategyTradeNumber                         |-> Placed(226, 8),
                     legNumber                                   |-> Placed(234, 2) ],
         sent  |-> LaidOutgoingMessagesHeader21[1].sent \o Placed(23, 47) \o LaidClearingData8[1].sent \o LaidOwnerData8[1].sent \o Placed(140, 96) ] >>

(* Leg Execution Cancellation Notice writes every byte where the model places it, and reads it from there *)
LayoutLegExecutionCancellationNotice ==
    \A at \in DOMAIN LaidLegExecutionCancellationNotice :
        LET laid == LaidLegExecutionCancellationNotice[at]
            read == DecodeLegExecutionCancellationNotice(laid.sent)
        IN  /\ EncodeLegExecutionCancellationNotice(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Outgoing Messages Header laid out: what each field holds, and the bytes the model sends it as *)
LaidOutgoingMessagesHeader22 ==
    << [ value |-> [ tradingEngineTimestampLocalHhmmss |-> Placed(1, 6),
                     userSequenceId                    |-> Placed(7, 8),
                     exchangeMessageId                 |-> Placed(15, 6),
                     gapSequenceId                     |-> Placed(21, 2) ],
         sent  |-> Placed(1, 22) ] >>

(* Outgoing Messages Header writes every byte where the model places it, and reads it from there *)
LayoutOutgoingMessagesHeader22 ==
    \A at \in DOMAIN LaidOutgoingMessagesHeader22 :
        LET laid == LaidOutgoingMessagesHeader22[at]
            read == DecodeOutgoingMessagesHeader22(laid.sent)
        IN  /\ EncodeOutgoingMessagesHeader22(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Clearing Data laid out: what each field holds, and the bytes the model sends it as *)
LaidClearingData9 ==
    << [ value |-> [ clearingInstruction |-> Placed(1, 12),
                     accountType         |-> Placed(13, 1),
                     openClose           |-> Placed(14, 1),
                     hedgeSpec           |-> Placed(15, 1),
                     filler5             |-> Placed(16, 5) ],
         sent  |-> Placed(1, 20) ] >>

(* Clearing Data writes every byte where the model places it, and reads it from there *)
LayoutClearingData9 ==
    \A at \in DOMAIN LaidClearingData9 :
        LET laid == LaidClearingData9[at]
            read == DecodeClearingData9(laid.sent)
        IN  /\ EncodeClearingData9(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Owner Data laid out: what each field holds, and the bytes the model sends it as *)
LaidOwnerData9 ==
    << [ value |-> [ memo |-> Placed(1, 50) ],
         sent  |-> Placed(1, 50) ] >>

(* Owner Data writes every byte where the model places it, and reads it from there *)
LayoutOwnerData9 ==
    \A at \in DOMAIN LaidOwnerData9 :
        LET laid == LaidOwnerData9[at]
            read == DecodeOwnerData9(laid.sent)
        IN  /\ EncodeOwnerData9(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Order Cancellation Notice By Mod Or System laid out: what each field holds, and the bytes the model sends it as *)
LaidOrderCancellationNoticeByModOrSystem ==
    << [ value |-> [ outgoingMessagesHeader |-> LaidOutgoingMessagesHeader22[1].value,
                     group                  |-> Placed(23, 2),
                     instrument             |-> Placed(25, 4),
                     traderId               |-> Placed(29, 8),
                     orderId                |-> Placed(37, 8),
                     status                 |-> Placed(45, 1),
                     verbSide               |-> Placed(46, 1),
                     quantity               |-> Placed(47, 8),
                     assignedPrice          |-> Placed(55, 10),
                     clearingData           |-> LaidClearingData9[1].value,
                     ownerData              |-> LaidOwnerData9[1].value,
                     originalOrderId        |-> Placed(135, 8),
                     filler6                |-> Placed(143, 6) ],
         sent  |-> LaidOutgoingMessagesHeader22[1].sent \o Placed(23, 42) \o LaidClearingData9[1].sent \o LaidOwnerData9[1].sent \o Placed(135, 14) ] >>

(* Order Cancellation Notice By Mod Or System writes every byte where the model places it, and reads it from there *)
LayoutOrderCancellationNoticeByModOrSystem ==
    \A at \in DOMAIN LaidOrderCancellationNoticeByModOrSystem :
        LET laid == LaidOrderCancellationNoticeByModOrSystem[at]
            read == DecodeOrderCancellationNoticeByModOrSystem(laid.sent)
        IN  /\ EncodeOrderCancellationNoticeByModOrSystem(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Outgoing Messages Header laid out: what each field holds, and the bytes the model sends it as *)
LaidOutgoingMessagesHeader23 ==
    << [ value |-> [ tradingEngineTimestampLocalHhmmss |-> Placed(1, 6),
                     userSequenceId                    |-> Placed(7, 8),
                     exchangeMessageId                 |-> Placed(15, 6),
                     gapSequenceId                     |-> Placed(21, 2) ],
         sent  |-> Placed(1, 22) ] >>

(* Outgoing Messages Header writes every byte where the model places it, and reads it from there *)
LayoutOutgoingMessagesHeader23 ==
    \A at \in DOMAIN LaidOutgoingMessagesHeader23 :
        LET laid == LaidOutgoingMessagesHeader23[at]
            read == DecodeOutgoingMessagesHeader23(laid.sent)
        IN  /\ EncodeOutgoingMessagesHeader23(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Request For Quote With Side Acknowledgement laid out: what each field holds, and the bytes the model sends it as *)
LaidRequestForQuoteWithSideAcknowledgement ==
    << [ value |-> [ outgoingMessagesHeader |-> LaidOutgoingMessagesHeader23[1].value,
                     group                  |-> Placed(23, 2),
                     instrument             |-> Placed(25, 4),
                     quantity               |-> Placed(29, 8),
                     marketSide             |-> Placed(37, 1) ],
         sent  |-> LaidOutgoingMessagesHeader23[1].sent \o Placed(23, 15) ] >>

(* Request For Quote With Side Acknowledgement writes every byte where the model places it, and reads it from there *)
LayoutRequestForQuoteWithSideAcknowledgement ==
    \A at \in DOMAIN LaidRequestForQuoteWithSideAcknowledgement :
        LET laid == LaidRequestForQuoteWithSideAcknowledgement[at]
            read == DecodeRequestForQuoteWithSideAcknowledgement(laid.sent)
        IN  /\ EncodeRequestForQuoteWithSideAcknowledgement(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Exchange Packet laid out: what each field holds, and the bytes the model sends it as *)
LaidExchangePacket ==
    LET first ==
            [ messageLength    |-> 67305985,
              exchangeMessage  |-> [tag |-> ConnectionAcknowledgementCode, body |-> LaidConnectionAcknowledgement[1].value],
              endOfText        |-> Placed(19, 1),
              alignmentPadding |-> Placed(20, 3) ]
    IN
    << [ value |-> first,
         sent  |-> <<1, 2, 3, 4, 84, 75>> \o LaidConnectionAcknowledgement[1].sent \o Placed(19, 4) ],
       [ value |-> [first EXCEPT !.exchangeMessage = [tag |-> DisconnectionInstructionAcknowledgementCode, body |-> LaidDisconnectionInstructionAcknowledgement[1].value]],
         sent  |-> <<1, 2, 3, 4, 84, 77>> \o LaidDisconnectionInstructionAcknowledgement[1].sent \o Placed(19, 4) ],
       [ value |-> [first EXCEPT !.exchangeMessage = [tag |-> HeartbeatQuestionCode, body |-> LaidHeartbeatQuestion[1].value], !.endOfText = Placed(27, 1), !.alignmentPadding = Placed(28, 3)],
         sent  |-> <<1, 2, 3, 4, 84, 72>> \o LaidHeartbeatQuestion[1].sent \o Placed(27, 4) ],
       [ value |-> [first EXCEPT !.exchangeMessage = [tag |-> OutOfSequenceCode, body |-> LaidOutOfSequence[1].value], !.endOfText = Placed(29, 1), !.alignmentPadding = Placed(30, 3)],
         sent  |-> <<1, 2, 3, 4, 84, 79>> \o LaidOutOfSequence[1].sent \o Placed(29, 4) ],
       [ value |-> [first EXCEPT !.exchangeMessage = [tag |-> TechnicalErrorNoticeCode, body |-> LaidTechnicalErrorNotice[1].value], !.endOfText = Placed(225, 1), !.alignmentPadding = Placed(226, 3)],
         sent  |-> <<1, 2, 3, 4, 84, 69>> \o LaidTechnicalErrorNotice[1].sent \o Placed(225, 4) ],
       [ value |-> [first EXCEPT !.exchangeMessage = [tag |-> DisconnectionAcknowledgementCode, body |-> LaidDisconnectionAcknowledgement[1].value]],
         sent  |-> <<1, 2, 3, 4, 84, 76>> \o LaidDisconnectionAcknowledgement[1].sent \o Placed(19, 4) ],
       [ value |-> [first EXCEPT !.exchangeMessage = [tag |-> EndOfTransmissionCode, body |-> LaidEndOfTransmission[1].value], !.endOfText = Placed(25, 1), !.alignmentPadding = Placed(26, 3)],
         sent  |-> <<1, 2, 3, 4, 84, 84>> \o LaidEndOfTransmission[1].sent \o Placed(25, 4) ],
       [ value |-> [first EXCEPT !.exchangeMessage = [tag |-> OrderReplyCode, body |-> LaidOrderReply[1].value], !.endOfText = Placed(141, 1), !.alignmentPadding = Placed(142, 3)],
         sent  |-> <<1, 2, 3, 4, 65, 69>> \o LaidOrderReply[1].sent \o Placed(141, 4) ],
       [ value |-> [first EXCEPT !.exchangeMessage = [tag |-> ErrorNoticeCode, body |-> LaidErrorNotice[1].value], !.endOfText = Placed(133, 1), !.alignmentPadding = Placed(134, 3)],
         sent  |-> <<1, 2, 3, 4, 69, 82>> \o LaidErrorNotice[1].sent \o Placed(133, 4) ],
       [ value |-> [first EXCEPT !.exchangeMessage = [tag |-> BulkQuoteDataAcknowledgementCode, body |-> LaidBulkQuoteDataAcknowledgement[1].value], !.endOfText = Placed(47, 1), !.alignmentPadding = Placed(48, 3)],
         sent  |-> <<1, 2, 3, 4, 75, 68>> \o LaidBulkQuoteDataAcknowledgement[1].sent \o Placed(47, 4) ],
       [ value |-> [first EXCEPT !.exchangeMessage = [tag |-> OrderAcknowledgementCode, body |-> LaidOrderAcknowledgement[1].value], !.endOfText = Placed(155, 1), !.alignmentPadding = Placed(156, 3)],
         sent  |-> <<1, 2, 3, 4, 75, 69>> \o LaidOrderAcknowledgement[1].sent \o Placed(155, 4) ],
       [ value |-> [first EXCEPT !.exchangeMessage = [tag |-> GlobalCancellationConfirmationCode, body |-> LaidGlobalCancellationConfirmation[1].value], !.endOfText = Placed(40, 1), !.alignmentPadding = Placed(41, 3)],
         sent  |-> <<1, 2, 3, 4, 75, 71>> \o LaidGlobalCancellationConfirmation[1].sent \o Placed(40, 4) ],
       [ value |-> [first EXCEPT !.exchangeMessage = [tag |-> OrderModificationAcknowledgementCode, body |-> LaidOrderModificationAcknowledgement[1].value], !.endOfText = Placed(155, 1), !.alignmentPadding = Placed(156, 3)],
         sent  |-> <<1, 2, 3, 4, 75, 77>> \o LaidOrderModificationAcknowledgement[1].sent \o Placed(155, 4) ],
       [ value |-> [first EXCEPT !.exchangeMessage = [tag |-> NewStrategyInstrumentAcknowledgementCode, body |-> LaidNewStrategyInstrumentAcknowledgement[1].value], !.endOfText = Placed(70, 1), !.alignmentPadding = Placed(71, 3)],
         sent  |-> <<1, 2, 3, 4, 75, 78>> \o LaidNewStrategyInstrumentAcknowledgement[1].sent \o Placed(70, 4) ],
       [ value |-> [first EXCEPT !.exchangeMessage = [tag |-> StandardAcknowledgementCode, body |-> LaidStandardAcknowledgement[1].value], !.endOfText = Placed(39, 1), !.alignmentPadding = Placed(40, 3)],
         sent  |-> <<1, 2, 3, 4, 75, 79>> \o LaidStandardAcknowledgement[1].sent \o Placed(39, 4) ],
       [ value |-> [first EXCEPT !.exchangeMessage = [tag |-> OrderCancellationAcknowledgementCode, body |-> LaidOrderCancellationAcknowledgement[1].value], !.endOfText = Placed(155, 1), !.alignmentPadding = Placed(156, 3)],
         sent  |-> <<1, 2, 3, 4, 75, 90>> \o LaidOrderCancellationAcknowledgement[1].sent \o Placed(155, 4) ],
       [ value |-> [first EXCEPT !.exchangeMessage = [tag |-> BulkQuoteAcknowledgementCode, body |-> LaidBulkQuoteAcknowledgement[1].value], !.endOfText = Placed(56, 1), !.alignmentPadding = Placed(57, 3)],
         sent  |-> <<1, 2, 3, 4, 76, 65>> \o LaidBulkQuoteAcknowledgement[1].sent \o Placed(56, 4) ],
       [ value |-> [first EXCEPT !.exchangeMessage = [tag |-> BulkCommandAcknowledgementCode, body |-> LaidBulkCommandAcknowledgement[1].value], !.endOfText = Placed(49, 1), !.alignmentPadding = Placed(50, 3)],
         sent  |-> <<1, 2, 3, 4, 76, 66>> \o LaidBulkCommandAcknowledgement[1].sent \o Placed(49, 4) ],
       [ value |-> [first EXCEPT !.exchangeMessage = [tag |-> RiskLimitsUsageCode, body |-> LaidRiskLimitsUsage[1].value], !.endOfText = Placed(89, 1), !.alignmentPadding = Placed(90, 3)],
         sent  |-> <<1, 2, 3, 4, 77, 78>> \o LaidRiskLimitsUsage[1].sent \o Placed(89, 4) ],
       [ value |-> [first EXCEPT !.exchangeMessage = [tag |-> ExcludedInstrumentNoticeCode, body |-> LaidExcludedInstrumentNotice[1].value], !.endOfText = Placed(57, 1), !.alignmentPadding = Placed(58, 3)],
         sent  |-> <<1, 2, 3, 4, 78, 69>> \o LaidExcludedInstrumentNotice[1].sent \o Placed(57, 4) ],
       [ value |-> [first EXCEPT !.exchangeMessage = [tag |-> GroupStateChangeCode, body |-> LaidGroupStateChange[1].value], !.endOfText = Placed(32, 1), !.alignmentPadding = Placed(33, 3)],
         sent  |-> <<1, 2, 3, 4, 78, 71>> \o LaidGroupStateChange[1].sent \o Placed(32, 4) ],
       [ value |-> [first EXCEPT !.exchangeMessage = [tag |-> InstrumentStateChangeCode, body |-> LaidInstrumentStateChange[1].value], !.endOfText = Placed(36, 1), !.alignmentPadding = Placed(37, 3)],
         sent  |-> <<1, 2, 3, 4, 78, 73>> \o LaidInstrumentStateChange[1].sent \o Placed(36, 4) ],
       [ value |-> [first EXCEPT !.exchangeMessage = [tag |-> LegExecutionNoticeCode, body |-> LaidLegExecutionNotice[1].value], !.endOfText = Placed(242, 1), !.alignmentPadding = Placed(243, 3)],
         sent  |-> <<1, 2, 3, 4, 78, 76>> \o LaidLegExecutionNotice[1].sent \o Placed(242, 4) ],
       [ value |-> [first EXCEPT !.exchangeMessage = [tag |-> OversteppedOrderOrQuoteNoticeCode, body |-> LaidOversteppedOrderOrQuoteNotice[1].value], !.endOfText = Placed(119, 1), !.alignmentPadding = Placed(120, 3)],
         sent  |-> <<1, 2, 3, 4, 78, 79>> \o LaidOversteppedOrderOrQuoteNotice[1].sent \o Placed(119, 4) ],
       [ value |-> [first EXCEPT !.exchangeMessage = [tag |-> CancellationOfAllQuotesNoticeCode, body |-> LaidCancellationOfAllQuotesNotice[1].value], !.endOfText = Placed(44, 1), !.alignmentPadding = Placed(45, 3)],
         sent  |-> <<1, 2, 3, 4, 78, 80>> \o LaidCancellationOfAllQuotesNotice[1].sent \o Placed(44, 4) ],
       [ value |-> [first EXCEPT !.exchangeMessage = [tag |-> ExecutionNoticeCode, body |-> LaidExecutionNotice[1].value], !.endOfText = Placed(225, 1), !.alignmentPadding = Placed(226, 3)],
         sent  |-> <<1, 2, 3, 4, 78, 84>> \o LaidExecutionNotice[1].sent \o Placed(225, 4) ],
       [ value |-> [first EXCEPT !.exchangeMessage = [tag |-> ExecutionCancellationNoticeCode, body |-> LaidExecutionCancellationNotice[1].value], !.endOfText = Placed(225, 1), !.alignmentPadding = Placed(226, 3)],
         sent  |-> <<1, 2, 3, 4, 78, 88>> \o LaidExecutionCancellationNotice[1].sent \o Placed(225, 4) ],
       [ value |-> [first EXCEPT !.exchangeMessage = [tag |-> LegExecutionCancellationNoticeCode, body |-> LaidLegExecutionCancellationNotice[1].value], !.endOfText = Placed(242, 1), !.alignmentPadding = Placed(243, 3)],
         sent  |-> <<1, 2, 3, 4, 78, 89>> \o LaidLegExecutionCancellationNotice[1].sent \o Placed(242, 4) ],
       [ value |-> [first EXCEPT !.exchangeMessage = [tag |-> OrderCancellationNoticeByModOrSystemCode, body |-> LaidOrderCancellationNoticeByModOrSystem[1].value], !.endOfText = Placed(155, 1), !.alignmentPadding = Placed(156, 3)],
         sent  |-> <<1, 2, 3, 4, 78, 90>> \o LaidOrderCancellationNoticeByModOrSystem[1].sent \o Placed(155, 4) ],
       [ value |-> [first EXCEPT !.exchangeMessage = [tag |-> RequestForQuoteWithSideAcknowledgementCode, body |-> LaidRequestForQuoteWithSideAcknowledgement[1].value], !.endOfText = Placed(44, 1), !.alignmentPadding = Placed(45, 3)],
         sent  |-> <<1, 2, 3, 4, 81, 87>> \o LaidRequestForQuoteWithSideAcknowledgement[1].sent \o Placed(44, 4) ] >>

(* Exchange Packet writes every byte where the model places it, and reads it from there *)
LayoutExchangePacket ==
    \A at \in DOMAIN LaidExchangePacket :
        LET laid == LaidExchangePacket[at]
            read == DecodeExchangePacket(laid.sent)
        IN  /\ EncodeExchangePacket(laid.value) = laid.sent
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

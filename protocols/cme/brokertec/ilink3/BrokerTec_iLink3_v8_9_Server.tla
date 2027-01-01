------------------- MODULE BrokerTec_iLink3_v8_9_Server --------------------
(***************************************************************************)
(* CME Group iLink 3 v8.9                                                  *)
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
(* Credentials                                                             *)
(***************************************************************************)

Credentials ==
    [ credentialsData : SampleBytes ]

EncodeCredentials(message) ==
    EncodeUIntLE(Len(message.credentialsData), 2)
        \o message.credentialsData

DecodeCredentials(bytes) ==
    LET credentialsLength == ReadUIntLE(bytes, 2) IN IF ~credentialsLength.ok THEN Fail ELSE
    LET credentialsData == ReadBytes(credentialsLength.rest, credentialsLength.value) IN IF ~credentialsData.ok THEN Fail ELSE
    Ok([ credentialsData |-> credentialsData.value ], credentialsData.rest)

ZeroCredentials ==
    [ credentialsData |-> << >> ]

(* Credentials at zero, then each field in turn at the values it is checked at *)
CheckedCredentials ==
    { ZeroCredentials }
        \cup { [ZeroCredentials EXCEPT !.credentialsData = one] : one \in SampleBytes }

(***************************************************************************)
(* Negotiation Response                                                    *)
(***************************************************************************)

NegotiationResponse ==
    [ uuid                        : Sample(8),
      requestTimestamp            : Sample(8),
      secretKeySecureIdExpiration : Sample(2),
      faultToleranceIndicator     : Sample(1),
      splitMsg                    : Sample(1),
      previousSeqNo               : Sample(4),
      previousUuid                : Sample(8),
      environmentIndicator        : Sample(1),
      credentials                 : Credentials ]

EncodeNegotiationResponse(message) ==
    message.uuid
        \o message.requestTimestamp
        \o message.secretKeySecureIdExpiration
        \o message.faultToleranceIndicator
        \o message.splitMsg
        \o message.previousSeqNo
        \o message.previousUuid
        \o message.environmentIndicator
        \o EncodeCredentials(message.credentials)

DecodeNegotiationResponse(bytes) ==
    LET uuid == ReadBytes(bytes, 8) IN IF ~uuid.ok THEN Fail ELSE
    LET requestTimestamp == ReadBytes(uuid.rest, 8) IN IF ~requestTimestamp.ok THEN Fail ELSE
    LET secretKeySecureIdExpiration == ReadBytes(requestTimestamp.rest, 2) IN IF ~secretKeySecureIdExpiration.ok THEN Fail ELSE
    LET faultToleranceIndicator == ReadBytes(secretKeySecureIdExpiration.rest, 1) IN IF ~faultToleranceIndicator.ok THEN Fail ELSE
    LET splitMsg == ReadBytes(faultToleranceIndicator.rest, 1) IN IF ~splitMsg.ok THEN Fail ELSE
    LET previousSeqNo == ReadBytes(splitMsg.rest, 4) IN IF ~previousSeqNo.ok THEN Fail ELSE
    LET previousUuid == ReadBytes(previousSeqNo.rest, 8) IN IF ~previousUuid.ok THEN Fail ELSE
    LET environmentIndicator == ReadBytes(previousUuid.rest, 1) IN IF ~environmentIndicator.ok THEN Fail ELSE
    LET credentials == DecodeCredentials(environmentIndicator.rest) IN IF ~credentials.ok THEN Fail ELSE
    Ok([ uuid                        |-> uuid.value,
         requestTimestamp            |-> requestTimestamp.value,
         secretKeySecureIdExpiration |-> secretKeySecureIdExpiration.value,
         faultToleranceIndicator     |-> faultToleranceIndicator.value,
         splitMsg                    |-> splitMsg.value,
         previousSeqNo               |-> previousSeqNo.value,
         previousUuid                |-> previousUuid.value,
         environmentIndicator        |-> environmentIndicator.value,
         credentials                 |-> credentials.value ], credentials.rest)

ZeroNegotiationResponse ==
    [ uuid                        |-> [i \in 1 .. 8 |-> 0],
      requestTimestamp            |-> [i \in 1 .. 8 |-> 0],
      secretKeySecureIdExpiration |-> [i \in 1 .. 2 |-> 0],
      faultToleranceIndicator     |-> [i \in 1 .. 1 |-> 0],
      splitMsg                    |-> [i \in 1 .. 1 |-> 0],
      previousSeqNo               |-> [i \in 1 .. 4 |-> 0],
      previousUuid                |-> [i \in 1 .. 8 |-> 0],
      environmentIndicator        |-> [i \in 1 .. 1 |-> 0],
      credentials                 |-> ZeroCredentials ]

(* Negotiation Response at zero, then each field in turn at the values it is checked at *)
CheckedNegotiationResponse ==
    { ZeroNegotiationResponse }
        \cup { [ZeroNegotiationResponse EXCEPT !.uuid = one] : one \in Sample(8) }
        \cup { [ZeroNegotiationResponse EXCEPT !.requestTimestamp = one] : one \in Sample(8) }
        \cup { [ZeroNegotiationResponse EXCEPT !.secretKeySecureIdExpiration = one] : one \in Sample(2) }
        \cup { [ZeroNegotiationResponse EXCEPT !.faultToleranceIndicator = one] : one \in Sample(1) }
        \cup { [ZeroNegotiationResponse EXCEPT !.splitMsg = one] : one \in Sample(1) }
        \cup { [ZeroNegotiationResponse EXCEPT !.previousSeqNo = one] : one \in Sample(4) }
        \cup { [ZeroNegotiationResponse EXCEPT !.previousUuid = one] : one \in Sample(8) }
        \cup { [ZeroNegotiationResponse EXCEPT !.environmentIndicator = one] : one \in Sample(1) }
        \cup { [ZeroNegotiationResponse EXCEPT !.credentials = one] : one \in CheckedCredentials }

(***************************************************************************)
(* Negotiation Reject: 69 bytes                                            *)
(***************************************************************************)

NegotiationReject ==
    [ reason                  : Sample(48),
      uuid                    : Sample(8),
      requestTimestamp        : Sample(8),
      errorCodes              : Sample(2),
      faultToleranceIndicator : Sample(1),
      splitMsg                : Sample(1),
      environmentIndicator    : Sample(1) ]

EncodeNegotiationReject(message) ==
    message.reason
        \o message.uuid
        \o message.requestTimestamp
        \o message.errorCodes
        \o message.faultToleranceIndicator
        \o message.splitMsg
        \o message.environmentIndicator

DecodeNegotiationReject(bytes) ==
    LET reason == ReadBytes(bytes, 48) IN IF ~reason.ok THEN Fail ELSE
    LET uuid == ReadBytes(reason.rest, 8) IN IF ~uuid.ok THEN Fail ELSE
    LET requestTimestamp == ReadBytes(uuid.rest, 8) IN IF ~requestTimestamp.ok THEN Fail ELSE
    LET errorCodes == ReadBytes(requestTimestamp.rest, 2) IN IF ~errorCodes.ok THEN Fail ELSE
    LET faultToleranceIndicator == ReadBytes(errorCodes.rest, 1) IN IF ~faultToleranceIndicator.ok THEN Fail ELSE
    LET splitMsg == ReadBytes(faultToleranceIndicator.rest, 1) IN IF ~splitMsg.ok THEN Fail ELSE
    LET environmentIndicator == ReadBytes(splitMsg.rest, 1) IN IF ~environmentIndicator.ok THEN Fail ELSE
    Ok([ reason                  |-> reason.value,
         uuid                    |-> uuid.value,
         requestTimestamp        |-> requestTimestamp.value,
         errorCodes              |-> errorCodes.value,
         faultToleranceIndicator |-> faultToleranceIndicator.value,
         splitMsg                |-> splitMsg.value,
         environmentIndicator    |-> environmentIndicator.value ], environmentIndicator.rest)

ZeroNegotiationReject ==
    [ reason                  |-> [i \in 1 .. 48 |-> 0],
      uuid                    |-> [i \in 1 .. 8 |-> 0],
      requestTimestamp        |-> [i \in 1 .. 8 |-> 0],
      errorCodes              |-> [i \in 1 .. 2 |-> 0],
      faultToleranceIndicator |-> [i \in 1 .. 1 |-> 0],
      splitMsg                |-> [i \in 1 .. 1 |-> 0],
      environmentIndicator    |-> [i \in 1 .. 1 |-> 0] ]

(* Negotiation Reject at zero, then each field in turn at the values it is checked at *)
CheckedNegotiationReject ==
    { ZeroNegotiationReject }
        \cup { [ZeroNegotiationReject EXCEPT !.reason = one] : one \in Sample(48) }
        \cup { [ZeroNegotiationReject EXCEPT !.uuid = one] : one \in Sample(8) }
        \cup { [ZeroNegotiationReject EXCEPT !.requestTimestamp = one] : one \in Sample(8) }
        \cup { [ZeroNegotiationReject EXCEPT !.errorCodes = one] : one \in Sample(2) }
        \cup { [ZeroNegotiationReject EXCEPT !.faultToleranceIndicator = one] : one \in Sample(1) }
        \cup { [ZeroNegotiationReject EXCEPT !.splitMsg = one] : one \in Sample(1) }
        \cup { [ZeroNegotiationReject EXCEPT !.environmentIndicator = one] : one \in Sample(1) }

(***************************************************************************)
(* Establishment Ack: 39 bytes                                             *)
(***************************************************************************)

EstablishmentAck ==
    [ uuid                        : Sample(8),
      requestTimestamp            : Sample(8),
      nextSeqNo                   : Sample(4),
      previousSeqNo               : Sample(4),
      previousUuid                : Sample(8),
      keepAliveInterval           : Sample(2),
      secretKeySecureIdExpiration : Sample(2),
      faultToleranceIndicator     : Sample(1),
      splitMsg                    : Sample(1),
      environmentIndicator        : Sample(1) ]

EncodeEstablishmentAck(message) ==
    message.uuid
        \o message.requestTimestamp
        \o message.nextSeqNo
        \o message.previousSeqNo
        \o message.previousUuid
        \o message.keepAliveInterval
        \o message.secretKeySecureIdExpiration
        \o message.faultToleranceIndicator
        \o message.splitMsg
        \o message.environmentIndicator

DecodeEstablishmentAck(bytes) ==
    LET uuid == ReadBytes(bytes, 8) IN IF ~uuid.ok THEN Fail ELSE
    LET requestTimestamp == ReadBytes(uuid.rest, 8) IN IF ~requestTimestamp.ok THEN Fail ELSE
    LET nextSeqNo == ReadBytes(requestTimestamp.rest, 4) IN IF ~nextSeqNo.ok THEN Fail ELSE
    LET previousSeqNo == ReadBytes(nextSeqNo.rest, 4) IN IF ~previousSeqNo.ok THEN Fail ELSE
    LET previousUuid == ReadBytes(previousSeqNo.rest, 8) IN IF ~previousUuid.ok THEN Fail ELSE
    LET keepAliveInterval == ReadBytes(previousUuid.rest, 2) IN IF ~keepAliveInterval.ok THEN Fail ELSE
    LET secretKeySecureIdExpiration == ReadBytes(keepAliveInterval.rest, 2) IN IF ~secretKeySecureIdExpiration.ok THEN Fail ELSE
    LET faultToleranceIndicator == ReadBytes(secretKeySecureIdExpiration.rest, 1) IN IF ~faultToleranceIndicator.ok THEN Fail ELSE
    LET splitMsg == ReadBytes(faultToleranceIndicator.rest, 1) IN IF ~splitMsg.ok THEN Fail ELSE
    LET environmentIndicator == ReadBytes(splitMsg.rest, 1) IN IF ~environmentIndicator.ok THEN Fail ELSE
    Ok([ uuid                        |-> uuid.value,
         requestTimestamp            |-> requestTimestamp.value,
         nextSeqNo                   |-> nextSeqNo.value,
         previousSeqNo               |-> previousSeqNo.value,
         previousUuid                |-> previousUuid.value,
         keepAliveInterval           |-> keepAliveInterval.value,
         secretKeySecureIdExpiration |-> secretKeySecureIdExpiration.value,
         faultToleranceIndicator     |-> faultToleranceIndicator.value,
         splitMsg                    |-> splitMsg.value,
         environmentIndicator        |-> environmentIndicator.value ], environmentIndicator.rest)

ZeroEstablishmentAck ==
    [ uuid                        |-> [i \in 1 .. 8 |-> 0],
      requestTimestamp            |-> [i \in 1 .. 8 |-> 0],
      nextSeqNo                   |-> [i \in 1 .. 4 |-> 0],
      previousSeqNo               |-> [i \in 1 .. 4 |-> 0],
      previousUuid                |-> [i \in 1 .. 8 |-> 0],
      keepAliveInterval           |-> [i \in 1 .. 2 |-> 0],
      secretKeySecureIdExpiration |-> [i \in 1 .. 2 |-> 0],
      faultToleranceIndicator     |-> [i \in 1 .. 1 |-> 0],
      splitMsg                    |-> [i \in 1 .. 1 |-> 0],
      environmentIndicator        |-> [i \in 1 .. 1 |-> 0] ]

(* Establishment Ack at zero, then each field in turn at the values it is checked at *)
CheckedEstablishmentAck ==
    { ZeroEstablishmentAck }
        \cup { [ZeroEstablishmentAck EXCEPT !.uuid = one] : one \in Sample(8) }
        \cup { [ZeroEstablishmentAck EXCEPT !.requestTimestamp = one] : one \in Sample(8) }
        \cup { [ZeroEstablishmentAck EXCEPT !.nextSeqNo = one] : one \in Sample(4) }
        \cup { [ZeroEstablishmentAck EXCEPT !.previousSeqNo = one] : one \in Sample(4) }
        \cup { [ZeroEstablishmentAck EXCEPT !.previousUuid = one] : one \in Sample(8) }
        \cup { [ZeroEstablishmentAck EXCEPT !.keepAliveInterval = one] : one \in Sample(2) }
        \cup { [ZeroEstablishmentAck EXCEPT !.secretKeySecureIdExpiration = one] : one \in Sample(2) }
        \cup { [ZeroEstablishmentAck EXCEPT !.faultToleranceIndicator = one] : one \in Sample(1) }
        \cup { [ZeroEstablishmentAck EXCEPT !.splitMsg = one] : one \in Sample(1) }
        \cup { [ZeroEstablishmentAck EXCEPT !.environmentIndicator = one] : one \in Sample(1) }

(***************************************************************************)
(* Establishment Reject: 73 bytes                                          *)
(***************************************************************************)

EstablishmentReject ==
    [ reason                  : Sample(48),
      uuid                    : Sample(8),
      requestTimestamp        : Sample(8),
      nextSeqNo               : Sample(4),
      errorCodes              : Sample(2),
      faultToleranceIndicator : Sample(1),
      splitMsg                : Sample(1),
      environmentIndicator    : Sample(1) ]

EncodeEstablishmentReject(message) ==
    message.reason
        \o message.uuid
        \o message.requestTimestamp
        \o message.nextSeqNo
        \o message.errorCodes
        \o message.faultToleranceIndicator
        \o message.splitMsg
        \o message.environmentIndicator

DecodeEstablishmentReject(bytes) ==
    LET reason == ReadBytes(bytes, 48) IN IF ~reason.ok THEN Fail ELSE
    LET uuid == ReadBytes(reason.rest, 8) IN IF ~uuid.ok THEN Fail ELSE
    LET requestTimestamp == ReadBytes(uuid.rest, 8) IN IF ~requestTimestamp.ok THEN Fail ELSE
    LET nextSeqNo == ReadBytes(requestTimestamp.rest, 4) IN IF ~nextSeqNo.ok THEN Fail ELSE
    LET errorCodes == ReadBytes(nextSeqNo.rest, 2) IN IF ~errorCodes.ok THEN Fail ELSE
    LET faultToleranceIndicator == ReadBytes(errorCodes.rest, 1) IN IF ~faultToleranceIndicator.ok THEN Fail ELSE
    LET splitMsg == ReadBytes(faultToleranceIndicator.rest, 1) IN IF ~splitMsg.ok THEN Fail ELSE
    LET environmentIndicator == ReadBytes(splitMsg.rest, 1) IN IF ~environmentIndicator.ok THEN Fail ELSE
    Ok([ reason                  |-> reason.value,
         uuid                    |-> uuid.value,
         requestTimestamp        |-> requestTimestamp.value,
         nextSeqNo               |-> nextSeqNo.value,
         errorCodes              |-> errorCodes.value,
         faultToleranceIndicator |-> faultToleranceIndicator.value,
         splitMsg                |-> splitMsg.value,
         environmentIndicator    |-> environmentIndicator.value ], environmentIndicator.rest)

ZeroEstablishmentReject ==
    [ reason                  |-> [i \in 1 .. 48 |-> 0],
      uuid                    |-> [i \in 1 .. 8 |-> 0],
      requestTimestamp        |-> [i \in 1 .. 8 |-> 0],
      nextSeqNo               |-> [i \in 1 .. 4 |-> 0],
      errorCodes              |-> [i \in 1 .. 2 |-> 0],
      faultToleranceIndicator |-> [i \in 1 .. 1 |-> 0],
      splitMsg                |-> [i \in 1 .. 1 |-> 0],
      environmentIndicator    |-> [i \in 1 .. 1 |-> 0] ]

(* Establishment Reject at zero, then each field in turn at the values it is checked at *)
CheckedEstablishmentReject ==
    { ZeroEstablishmentReject }
        \cup { [ZeroEstablishmentReject EXCEPT !.reason = one] : one \in Sample(48) }
        \cup { [ZeroEstablishmentReject EXCEPT !.uuid = one] : one \in Sample(8) }
        \cup { [ZeroEstablishmentReject EXCEPT !.requestTimestamp = one] : one \in Sample(8) }
        \cup { [ZeroEstablishmentReject EXCEPT !.nextSeqNo = one] : one \in Sample(4) }
        \cup { [ZeroEstablishmentReject EXCEPT !.errorCodes = one] : one \in Sample(2) }
        \cup { [ZeroEstablishmentReject EXCEPT !.faultToleranceIndicator = one] : one \in Sample(1) }
        \cup { [ZeroEstablishmentReject EXCEPT !.splitMsg = one] : one \in Sample(1) }
        \cup { [ZeroEstablishmentReject EXCEPT !.environmentIndicator = one] : one \in Sample(1) }

(***************************************************************************)
(* Sequence: 14 bytes                                                      *)
(***************************************************************************)

Sequence ==
    [ uuid                    : Sample(8),
      nextSeqNo               : Sample(4),
      faultToleranceIndicator : Sample(1),
      keepAliveIntervalLapsed : Sample(1) ]

EncodeSequence(message) ==
    message.uuid
        \o message.nextSeqNo
        \o message.faultToleranceIndicator
        \o message.keepAliveIntervalLapsed

DecodeSequence(bytes) ==
    LET uuid == ReadBytes(bytes, 8) IN IF ~uuid.ok THEN Fail ELSE
    LET nextSeqNo == ReadBytes(uuid.rest, 4) IN IF ~nextSeqNo.ok THEN Fail ELSE
    LET faultToleranceIndicator == ReadBytes(nextSeqNo.rest, 1) IN IF ~faultToleranceIndicator.ok THEN Fail ELSE
    LET keepAliveIntervalLapsed == ReadBytes(faultToleranceIndicator.rest, 1) IN IF ~keepAliveIntervalLapsed.ok THEN Fail ELSE
    Ok([ uuid                    |-> uuid.value,
         nextSeqNo               |-> nextSeqNo.value,
         faultToleranceIndicator |-> faultToleranceIndicator.value,
         keepAliveIntervalLapsed |-> keepAliveIntervalLapsed.value ], keepAliveIntervalLapsed.rest)

ZeroSequence ==
    [ uuid                    |-> [i \in 1 .. 8 |-> 0],
      nextSeqNo               |-> [i \in 1 .. 4 |-> 0],
      faultToleranceIndicator |-> [i \in 1 .. 1 |-> 0],
      keepAliveIntervalLapsed |-> [i \in 1 .. 1 |-> 0] ]

(* Sequence at zero, then each field in turn at the values it is checked at *)
CheckedSequence ==
    { ZeroSequence }
        \cup { [ZeroSequence EXCEPT !.uuid = one] : one \in Sample(8) }
        \cup { [ZeroSequence EXCEPT !.nextSeqNo = one] : one \in Sample(4) }
        \cup { [ZeroSequence EXCEPT !.faultToleranceIndicator = one] : one \in Sample(1) }
        \cup { [ZeroSequence EXCEPT !.keepAliveIntervalLapsed = one] : one \in Sample(1) }

(***************************************************************************)
(* Terminate: 67 bytes                                                     *)
(***************************************************************************)

Terminate ==
    [ reason           : Sample(48),
      uuid             : Sample(8),
      requestTimestamp : Sample(8),
      errorCodes       : Sample(2),
      splitMsg         : Sample(1) ]

EncodeTerminate(message) ==
    message.reason
        \o message.uuid
        \o message.requestTimestamp
        \o message.errorCodes
        \o message.splitMsg

DecodeTerminate(bytes) ==
    LET reason == ReadBytes(bytes, 48) IN IF ~reason.ok THEN Fail ELSE
    LET uuid == ReadBytes(reason.rest, 8) IN IF ~uuid.ok THEN Fail ELSE
    LET requestTimestamp == ReadBytes(uuid.rest, 8) IN IF ~requestTimestamp.ok THEN Fail ELSE
    LET errorCodes == ReadBytes(requestTimestamp.rest, 2) IN IF ~errorCodes.ok THEN Fail ELSE
    LET splitMsg == ReadBytes(errorCodes.rest, 1) IN IF ~splitMsg.ok THEN Fail ELSE
    Ok([ reason           |-> reason.value,
         uuid             |-> uuid.value,
         requestTimestamp |-> requestTimestamp.value,
         errorCodes       |-> errorCodes.value,
         splitMsg         |-> splitMsg.value ], splitMsg.rest)

ZeroTerminate ==
    [ reason           |-> [i \in 1 .. 48 |-> 0],
      uuid             |-> [i \in 1 .. 8 |-> 0],
      requestTimestamp |-> [i \in 1 .. 8 |-> 0],
      errorCodes       |-> [i \in 1 .. 2 |-> 0],
      splitMsg         |-> [i \in 1 .. 1 |-> 0] ]

(* Terminate at zero, then each field in turn at the values it is checked at *)
CheckedTerminate ==
    { ZeroTerminate }
        \cup { [ZeroTerminate EXCEPT !.reason = one] : one \in Sample(48) }
        \cup { [ZeroTerminate EXCEPT !.uuid = one] : one \in Sample(8) }
        \cup { [ZeroTerminate EXCEPT !.requestTimestamp = one] : one \in Sample(8) }
        \cup { [ZeroTerminate EXCEPT !.errorCodes = one] : one \in Sample(2) }
        \cup { [ZeroTerminate EXCEPT !.splitMsg = one] : one \in Sample(1) }

(***************************************************************************)
(* Retransmission: 31 bytes                                                *)
(***************************************************************************)

Retransmission ==
    [ uuid             : Sample(8),
      lastUuid         : Sample(8),
      requestTimestamp : Sample(8),
      fromSeqNo        : Sample(4),
      msgCount16       : Sample(2),
      splitMsg         : Sample(1) ]

EncodeRetransmission(message) ==
    message.uuid
        \o message.lastUuid
        \o message.requestTimestamp
        \o message.fromSeqNo
        \o message.msgCount16
        \o message.splitMsg

DecodeRetransmission(bytes) ==
    LET uuid == ReadBytes(bytes, 8) IN IF ~uuid.ok THEN Fail ELSE
    LET lastUuid == ReadBytes(uuid.rest, 8) IN IF ~lastUuid.ok THEN Fail ELSE
    LET requestTimestamp == ReadBytes(lastUuid.rest, 8) IN IF ~requestTimestamp.ok THEN Fail ELSE
    LET fromSeqNo == ReadBytes(requestTimestamp.rest, 4) IN IF ~fromSeqNo.ok THEN Fail ELSE
    LET msgCount16 == ReadBytes(fromSeqNo.rest, 2) IN IF ~msgCount16.ok THEN Fail ELSE
    LET splitMsg == ReadBytes(msgCount16.rest, 1) IN IF ~splitMsg.ok THEN Fail ELSE
    Ok([ uuid             |-> uuid.value,
         lastUuid         |-> lastUuid.value,
         requestTimestamp |-> requestTimestamp.value,
         fromSeqNo        |-> fromSeqNo.value,
         msgCount16       |-> msgCount16.value,
         splitMsg         |-> splitMsg.value ], splitMsg.rest)

ZeroRetransmission ==
    [ uuid             |-> [i \in 1 .. 8 |-> 0],
      lastUuid         |-> [i \in 1 .. 8 |-> 0],
      requestTimestamp |-> [i \in 1 .. 8 |-> 0],
      fromSeqNo        |-> [i \in 1 .. 4 |-> 0],
      msgCount16       |-> [i \in 1 .. 2 |-> 0],
      splitMsg         |-> [i \in 1 .. 1 |-> 0] ]

(* Retransmission at zero, then each field in turn at the values it is checked at *)
CheckedRetransmission ==
    { ZeroRetransmission }
        \cup { [ZeroRetransmission EXCEPT !.uuid = one] : one \in Sample(8) }
        \cup { [ZeroRetransmission EXCEPT !.lastUuid = one] : one \in Sample(8) }
        \cup { [ZeroRetransmission EXCEPT !.requestTimestamp = one] : one \in Sample(8) }
        \cup { [ZeroRetransmission EXCEPT !.fromSeqNo = one] : one \in Sample(4) }
        \cup { [ZeroRetransmission EXCEPT !.msgCount16 = one] : one \in Sample(2) }
        \cup { [ZeroRetransmission EXCEPT !.splitMsg = one] : one \in Sample(1) }

(***************************************************************************)
(* Retransmit Reject: 75 bytes                                             *)
(***************************************************************************)

RetransmitReject ==
    [ reason           : Sample(48),
      uuid             : Sample(8),
      lastUuid         : Sample(8),
      requestTimestamp : Sample(8),
      errorCodes       : Sample(2),
      splitMsg         : Sample(1) ]

EncodeRetransmitReject(message) ==
    message.reason
        \o message.uuid
        \o message.lastUuid
        \o message.requestTimestamp
        \o message.errorCodes
        \o message.splitMsg

DecodeRetransmitReject(bytes) ==
    LET reason == ReadBytes(bytes, 48) IN IF ~reason.ok THEN Fail ELSE
    LET uuid == ReadBytes(reason.rest, 8) IN IF ~uuid.ok THEN Fail ELSE
    LET lastUuid == ReadBytes(uuid.rest, 8) IN IF ~lastUuid.ok THEN Fail ELSE
    LET requestTimestamp == ReadBytes(lastUuid.rest, 8) IN IF ~requestTimestamp.ok THEN Fail ELSE
    LET errorCodes == ReadBytes(requestTimestamp.rest, 2) IN IF ~errorCodes.ok THEN Fail ELSE
    LET splitMsg == ReadBytes(errorCodes.rest, 1) IN IF ~splitMsg.ok THEN Fail ELSE
    Ok([ reason           |-> reason.value,
         uuid             |-> uuid.value,
         lastUuid         |-> lastUuid.value,
         requestTimestamp |-> requestTimestamp.value,
         errorCodes       |-> errorCodes.value,
         splitMsg         |-> splitMsg.value ], splitMsg.rest)

ZeroRetransmitReject ==
    [ reason           |-> [i \in 1 .. 48 |-> 0],
      uuid             |-> [i \in 1 .. 8 |-> 0],
      lastUuid         |-> [i \in 1 .. 8 |-> 0],
      requestTimestamp |-> [i \in 1 .. 8 |-> 0],
      errorCodes       |-> [i \in 1 .. 2 |-> 0],
      splitMsg         |-> [i \in 1 .. 1 |-> 0] ]

(* Retransmit Reject at zero, then each field in turn at the values it is checked at *)
CheckedRetransmitReject ==
    { ZeroRetransmitReject }
        \cup { [ZeroRetransmitReject EXCEPT !.reason = one] : one \in Sample(48) }
        \cup { [ZeroRetransmitReject EXCEPT !.uuid = one] : one \in Sample(8) }
        \cup { [ZeroRetransmitReject EXCEPT !.lastUuid = one] : one \in Sample(8) }
        \cup { [ZeroRetransmitReject EXCEPT !.requestTimestamp = one] : one \in Sample(8) }
        \cup { [ZeroRetransmitReject EXCEPT !.errorCodes = one] : one \in Sample(2) }
        \cup { [ZeroRetransmitReject EXCEPT !.splitMsg = one] : one \in Sample(1) }

(***************************************************************************)
(* Not Applied: 17 bytes                                                   *)
(***************************************************************************)

NotApplied ==
    [ uuid      : Sample(8),
      fromSeqNo : Sample(4),
      msgCount  : Sample(4),
      splitMsg  : Sample(1) ]

EncodeNotApplied(message) ==
    message.uuid
        \o message.fromSeqNo
        \o message.msgCount
        \o message.splitMsg

DecodeNotApplied(bytes) ==
    LET uuid == ReadBytes(bytes, 8) IN IF ~uuid.ok THEN Fail ELSE
    LET fromSeqNo == ReadBytes(uuid.rest, 4) IN IF ~fromSeqNo.ok THEN Fail ELSE
    LET msgCount == ReadBytes(fromSeqNo.rest, 4) IN IF ~msgCount.ok THEN Fail ELSE
    LET splitMsg == ReadBytes(msgCount.rest, 1) IN IF ~splitMsg.ok THEN Fail ELSE
    Ok([ uuid      |-> uuid.value,
         fromSeqNo |-> fromSeqNo.value,
         msgCount  |-> msgCount.value,
         splitMsg  |-> splitMsg.value ], splitMsg.rest)

ZeroNotApplied ==
    [ uuid      |-> [i \in 1 .. 8 |-> 0],
      fromSeqNo |-> [i \in 1 .. 4 |-> 0],
      msgCount  |-> [i \in 1 .. 4 |-> 0],
      splitMsg  |-> [i \in 1 .. 1 |-> 0] ]

(* Not Applied at zero, then each field in turn at the values it is checked at *)
CheckedNotApplied ==
    { ZeroNotApplied }
        \cup { [ZeroNotApplied EXCEPT !.uuid = one] : one \in Sample(8) }
        \cup { [ZeroNotApplied EXCEPT !.fromSeqNo = one] : one \in Sample(4) }
        \cup { [ZeroNotApplied EXCEPT !.msgCount = one] : one \in Sample(4) }
        \cup { [ZeroNotApplied EXCEPT !.splitMsg = one] : one \in Sample(1) }

(***************************************************************************)
(* Party Details Group: 22 bytes                                           *)
(***************************************************************************)

PartyDetailsGroup ==
    [ partyDetailId   : Sample(20),
      partyDetailRole : Sample(2) ]

EncodePartyDetailsGroup(message) ==
    message.partyDetailId
        \o message.partyDetailRole

DecodePartyDetailsGroup(bytes) ==
    LET partyDetailId == ReadBytes(bytes, 20) IN IF ~partyDetailId.ok THEN Fail ELSE
    LET partyDetailRole == ReadBytes(partyDetailId.rest, 2) IN IF ~partyDetailRole.ok THEN Fail ELSE
    Ok([ partyDetailId   |-> partyDetailId.value,
         partyDetailRole |-> partyDetailRole.value ], partyDetailRole.rest)

ZeroPartyDetailsGroup ==
    [ partyDetailId   |-> [i \in 1 .. 20 |-> 0],
      partyDetailRole |-> [i \in 1 .. 2 |-> 0] ]

(* Party Details Group at zero, then each field in turn at the values it is checked at *)
CheckedPartyDetailsGroup ==
    { ZeroPartyDetailsGroup }
        \cup { [ZeroPartyDetailsGroup EXCEPT !.partyDetailId = one] : one \in Sample(20) }
        \cup { [ZeroPartyDetailsGroup EXCEPT !.partyDetailRole = one] : one \in Sample(2) }

(* A run of Party Details Group, written one after another *)
RECURSIVE EncodePartyDetailsGroupList(_)
EncodePartyDetailsGroupList(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodePartyDetailsGroup(Head(messages)) \o EncodePartyDetailsGroupList(Tail(messages))

(* As many Party Details Group as the field that counts them says *)
RECURSIVE ReadPartyDetailsGroupList(_, _)
ReadPartyDetailsGroupList(bytes, count) ==
    IF count = 0
    THEN Ok(<< >>, bytes)
    ELSE LET one == DecodePartyDetailsGroup(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadPartyDetailsGroupList(one.rest, count - 1)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Party Details Group of each kind, for the lists that carry them *)
OnePartyDetailsGroup == { ZeroPartyDetailsGroup }

(***************************************************************************)
(* Party Details Groups                                                    *)
(***************************************************************************)

PartyDetailsGroups ==
    [ blockLength       : Sample(2),
      partyDetailsGroup : SampleLists(OnePartyDetailsGroup) ]

EncodePartyDetailsGroups(message) ==
    message.blockLength
        \o EncodeUIntBE(Len(message.partyDetailsGroup), 1)
        \o EncodePartyDetailsGroupList(message.partyDetailsGroup)

DecodePartyDetailsGroups(bytes) ==
    LET blockLength == ReadBytes(bytes, 2) IN IF ~blockLength.ok THEN Fail ELSE
    LET numInGroup == ReadUIntBE(blockLength.rest, 1) IN IF ~numInGroup.ok THEN Fail ELSE
    LET partyDetailsGroup == ReadPartyDetailsGroupList(numInGroup.rest, numInGroup.value) IN IF ~partyDetailsGroup.ok THEN Fail ELSE
    Ok([ blockLength       |-> blockLength.value,
         partyDetailsGroup |-> partyDetailsGroup.value ], partyDetailsGroup.rest)

ZeroPartyDetailsGroups ==
    [ blockLength       |-> [i \in 1 .. 2 |-> 0],
      partyDetailsGroup |-> << >> ]

(* Party Details Groups at zero, then each field in turn at the values it is checked at *)
CheckedPartyDetailsGroups ==
    { ZeroPartyDetailsGroups }
        \cup { [ZeroPartyDetailsGroups EXCEPT !.blockLength = one] : one \in Sample(2) }
        \cup { [ZeroPartyDetailsGroups EXCEPT !.partyDetailsGroup = one] : one \in SampleLists(OnePartyDetailsGroup) }

(***************************************************************************)
(* Trd Reg Publications Group: 2 bytes                                     *)
(***************************************************************************)

TrdRegPublicationsGroup ==
    [ trdRegPublicationType   : Sample(1),
      trdRegPublicationReason : Sample(1) ]

EncodeTrdRegPublicationsGroup(message) ==
    message.trdRegPublicationType
        \o message.trdRegPublicationReason

DecodeTrdRegPublicationsGroup(bytes) ==
    LET trdRegPublicationType == ReadBytes(bytes, 1) IN IF ~trdRegPublicationType.ok THEN Fail ELSE
    LET trdRegPublicationReason == ReadBytes(trdRegPublicationType.rest, 1) IN IF ~trdRegPublicationReason.ok THEN Fail ELSE
    Ok([ trdRegPublicationType   |-> trdRegPublicationType.value,
         trdRegPublicationReason |-> trdRegPublicationReason.value ], trdRegPublicationReason.rest)

ZeroTrdRegPublicationsGroup ==
    [ trdRegPublicationType   |-> [i \in 1 .. 1 |-> 0],
      trdRegPublicationReason |-> [i \in 1 .. 1 |-> 0] ]

(* Trd Reg Publications Group at zero, then each field in turn at the values it is checked at *)
CheckedTrdRegPublicationsGroup ==
    { ZeroTrdRegPublicationsGroup }
        \cup { [ZeroTrdRegPublicationsGroup EXCEPT !.trdRegPublicationType = one] : one \in Sample(1) }
        \cup { [ZeroTrdRegPublicationsGroup EXCEPT !.trdRegPublicationReason = one] : one \in Sample(1) }

(* A run of Trd Reg Publications Group, written one after another *)
RECURSIVE EncodeTrdRegPublicationsGroupList(_)
EncodeTrdRegPublicationsGroupList(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeTrdRegPublicationsGroup(Head(messages)) \o EncodeTrdRegPublicationsGroupList(Tail(messages))

(* As many Trd Reg Publications Group as the field that counts them says *)
RECURSIVE ReadTrdRegPublicationsGroupList(_, _)
ReadTrdRegPublicationsGroupList(bytes, count) ==
    IF count = 0
    THEN Ok(<< >>, bytes)
    ELSE LET one == DecodeTrdRegPublicationsGroup(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadTrdRegPublicationsGroupList(one.rest, count - 1)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Trd Reg Publications Group of each kind, for the lists that carry them *)
OneTrdRegPublicationsGroup == { ZeroTrdRegPublicationsGroup }

(***************************************************************************)
(* Trd Reg Publications Groups                                             *)
(***************************************************************************)

TrdRegPublicationsGroups ==
    [ blockLength             : Sample(2),
      trdRegPublicationsGroup : SampleLists(OneTrdRegPublicationsGroup) ]

EncodeTrdRegPublicationsGroups(message) ==
    message.blockLength
        \o EncodeUIntBE(Len(message.trdRegPublicationsGroup), 1)
        \o EncodeTrdRegPublicationsGroupList(message.trdRegPublicationsGroup)

DecodeTrdRegPublicationsGroups(bytes) ==
    LET blockLength == ReadBytes(bytes, 2) IN IF ~blockLength.ok THEN Fail ELSE
    LET numInGroup == ReadUIntBE(blockLength.rest, 1) IN IF ~numInGroup.ok THEN Fail ELSE
    LET trdRegPublicationsGroup == ReadTrdRegPublicationsGroupList(numInGroup.rest, numInGroup.value) IN IF ~trdRegPublicationsGroup.ok THEN Fail ELSE
    Ok([ blockLength             |-> blockLength.value,
         trdRegPublicationsGroup |-> trdRegPublicationsGroup.value ], trdRegPublicationsGroup.rest)

ZeroTrdRegPublicationsGroups ==
    [ blockLength             |-> [i \in 1 .. 2 |-> 0],
      trdRegPublicationsGroup |-> << >> ]

(* Trd Reg Publications Groups at zero, then each field in turn at the values it is checked at *)
CheckedTrdRegPublicationsGroups ==
    { ZeroTrdRegPublicationsGroups }
        \cup { [ZeroTrdRegPublicationsGroups EXCEPT !.blockLength = one] : one \in Sample(2) }
        \cup { [ZeroTrdRegPublicationsGroups EXCEPT !.trdRegPublicationsGroup = one] : one \in SampleLists(OneTrdRegPublicationsGroup) }

(***************************************************************************)
(* Party Details Definition Request Ack                                    *)
(***************************************************************************)

PartyDetailsDefinitionRequestAck ==
    [ seqNum                         : Sample(4),
      uuid                           : Sample(8),
      memo                           : Sample(75),
      avgPxGroupId                   : Sample(20),
      partyDetailsListReqId          : Sample(8),
      sendingTimeEpoch               : Sample(8),
      selfMatchPreventionId          : Sample(8),
      partyDetailRequestStatus       : Sample(1),
      custOrderCapacity              : Sample(1),
      clearingAccountType            : Sample(1),
      selfMatchPreventionInstruction : Sample(1),
      avgPxIndicator                 : Sample(1),
      clearingTradePriceType         : Sample(1),
      cmtaGiveupCd                   : Sample(1),
      custOrderHandlingInst          : Sample(1),
      listUpdateAction               : Sample(1),
      partyDetailDefinitionStatus    : Sample(1),
      executor                       : Sample(8),
      idmShortCode                   : Sample(8),
      possRetransFlag                : Sample(1),
      splitMsg                       : Sample(1),
      partyDetailsGroups             : PartyDetailsGroups,
      trdRegPublicationsGroups       : TrdRegPublicationsGroups ]

EncodePartyDetailsDefinitionRequestAck(message) ==
    message.seqNum
        \o message.uuid
        \o message.memo
        \o message.avgPxGroupId
        \o message.partyDetailsListReqId
        \o message.sendingTimeEpoch
        \o message.selfMatchPreventionId
        \o message.partyDetailRequestStatus
        \o message.custOrderCapacity
        \o message.clearingAccountType
        \o message.selfMatchPreventionInstruction
        \o message.avgPxIndicator
        \o message.clearingTradePriceType
        \o message.cmtaGiveupCd
        \o message.custOrderHandlingInst
        \o message.listUpdateAction
        \o message.partyDetailDefinitionStatus
        \o message.executor
        \o message.idmShortCode
        \o message.possRetransFlag
        \o message.splitMsg
        \o EncodePartyDetailsGroups(message.partyDetailsGroups)
        \o EncodeTrdRegPublicationsGroups(message.trdRegPublicationsGroups)

DecodePartyDetailsDefinitionRequestAck(bytes) ==
    LET seqNum == ReadBytes(bytes, 4) IN IF ~seqNum.ok THEN Fail ELSE
    LET uuid == ReadBytes(seqNum.rest, 8) IN IF ~uuid.ok THEN Fail ELSE
    LET memo == ReadBytes(uuid.rest, 75) IN IF ~memo.ok THEN Fail ELSE
    LET avgPxGroupId == ReadBytes(memo.rest, 20) IN IF ~avgPxGroupId.ok THEN Fail ELSE
    LET partyDetailsListReqId == ReadBytes(avgPxGroupId.rest, 8) IN IF ~partyDetailsListReqId.ok THEN Fail ELSE
    LET sendingTimeEpoch == ReadBytes(partyDetailsListReqId.rest, 8) IN IF ~sendingTimeEpoch.ok THEN Fail ELSE
    LET selfMatchPreventionId == ReadBytes(sendingTimeEpoch.rest, 8) IN IF ~selfMatchPreventionId.ok THEN Fail ELSE
    LET partyDetailRequestStatus == ReadBytes(selfMatchPreventionId.rest, 1) IN IF ~partyDetailRequestStatus.ok THEN Fail ELSE
    LET custOrderCapacity == ReadBytes(partyDetailRequestStatus.rest, 1) IN IF ~custOrderCapacity.ok THEN Fail ELSE
    LET clearingAccountType == ReadBytes(custOrderCapacity.rest, 1) IN IF ~clearingAccountType.ok THEN Fail ELSE
    LET selfMatchPreventionInstruction == ReadBytes(clearingAccountType.rest, 1) IN IF ~selfMatchPreventionInstruction.ok THEN Fail ELSE
    LET avgPxIndicator == ReadBytes(selfMatchPreventionInstruction.rest, 1) IN IF ~avgPxIndicator.ok THEN Fail ELSE
    LET clearingTradePriceType == ReadBytes(avgPxIndicator.rest, 1) IN IF ~clearingTradePriceType.ok THEN Fail ELSE
    LET cmtaGiveupCd == ReadBytes(clearingTradePriceType.rest, 1) IN IF ~cmtaGiveupCd.ok THEN Fail ELSE
    LET custOrderHandlingInst == ReadBytes(cmtaGiveupCd.rest, 1) IN IF ~custOrderHandlingInst.ok THEN Fail ELSE
    LET listUpdateAction == ReadBytes(custOrderHandlingInst.rest, 1) IN IF ~listUpdateAction.ok THEN Fail ELSE
    LET partyDetailDefinitionStatus == ReadBytes(listUpdateAction.rest, 1) IN IF ~partyDetailDefinitionStatus.ok THEN Fail ELSE
    LET executor == ReadBytes(partyDetailDefinitionStatus.rest, 8) IN IF ~executor.ok THEN Fail ELSE
    LET idmShortCode == ReadBytes(executor.rest, 8) IN IF ~idmShortCode.ok THEN Fail ELSE
    LET possRetransFlag == ReadBytes(idmShortCode.rest, 1) IN IF ~possRetransFlag.ok THEN Fail ELSE
    LET splitMsg == ReadBytes(possRetransFlag.rest, 1) IN IF ~splitMsg.ok THEN Fail ELSE
    LET partyDetailsGroups == DecodePartyDetailsGroups(splitMsg.rest) IN IF ~partyDetailsGroups.ok THEN Fail ELSE
    LET trdRegPublicationsGroups == DecodeTrdRegPublicationsGroups(partyDetailsGroups.rest) IN IF ~trdRegPublicationsGroups.ok THEN Fail ELSE
    Ok([ seqNum                         |-> seqNum.value,
         uuid                           |-> uuid.value,
         memo                           |-> memo.value,
         avgPxGroupId                   |-> avgPxGroupId.value,
         partyDetailsListReqId          |-> partyDetailsListReqId.value,
         sendingTimeEpoch               |-> sendingTimeEpoch.value,
         selfMatchPreventionId          |-> selfMatchPreventionId.value,
         partyDetailRequestStatus       |-> partyDetailRequestStatus.value,
         custOrderCapacity              |-> custOrderCapacity.value,
         clearingAccountType            |-> clearingAccountType.value,
         selfMatchPreventionInstruction |-> selfMatchPreventionInstruction.value,
         avgPxIndicator                 |-> avgPxIndicator.value,
         clearingTradePriceType         |-> clearingTradePriceType.value,
         cmtaGiveupCd                   |-> cmtaGiveupCd.value,
         custOrderHandlingInst          |-> custOrderHandlingInst.value,
         listUpdateAction               |-> listUpdateAction.value,
         partyDetailDefinitionStatus    |-> partyDetailDefinitionStatus.value,
         executor                       |-> executor.value,
         idmShortCode                   |-> idmShortCode.value,
         possRetransFlag                |-> possRetransFlag.value,
         splitMsg                       |-> splitMsg.value,
         partyDetailsGroups             |-> partyDetailsGroups.value,
         trdRegPublicationsGroups       |-> trdRegPublicationsGroups.value ], trdRegPublicationsGroups.rest)

ZeroPartyDetailsDefinitionRequestAck ==
    [ seqNum                         |-> [i \in 1 .. 4 |-> 0],
      uuid                           |-> [i \in 1 .. 8 |-> 0],
      memo                           |-> [i \in 1 .. 75 |-> 0],
      avgPxGroupId                   |-> [i \in 1 .. 20 |-> 0],
      partyDetailsListReqId          |-> [i \in 1 .. 8 |-> 0],
      sendingTimeEpoch               |-> [i \in 1 .. 8 |-> 0],
      selfMatchPreventionId          |-> [i \in 1 .. 8 |-> 0],
      partyDetailRequestStatus       |-> [i \in 1 .. 1 |-> 0],
      custOrderCapacity              |-> [i \in 1 .. 1 |-> 0],
      clearingAccountType            |-> [i \in 1 .. 1 |-> 0],
      selfMatchPreventionInstruction |-> [i \in 1 .. 1 |-> 0],
      avgPxIndicator                 |-> [i \in 1 .. 1 |-> 0],
      clearingTradePriceType         |-> [i \in 1 .. 1 |-> 0],
      cmtaGiveupCd                   |-> [i \in 1 .. 1 |-> 0],
      custOrderHandlingInst          |-> [i \in 1 .. 1 |-> 0],
      listUpdateAction               |-> [i \in 1 .. 1 |-> 0],
      partyDetailDefinitionStatus    |-> [i \in 1 .. 1 |-> 0],
      executor                       |-> [i \in 1 .. 8 |-> 0],
      idmShortCode                   |-> [i \in 1 .. 8 |-> 0],
      possRetransFlag                |-> [i \in 1 .. 1 |-> 0],
      splitMsg                       |-> [i \in 1 .. 1 |-> 0],
      partyDetailsGroups             |-> ZeroPartyDetailsGroups,
      trdRegPublicationsGroups       |-> ZeroTrdRegPublicationsGroups ]

(* Party Details Definition Request Ack at zero, then each field in turn at the values it is checked at *)
CheckedPartyDetailsDefinitionRequestAck ==
    { ZeroPartyDetailsDefinitionRequestAck }
        \cup { [ZeroPartyDetailsDefinitionRequestAck EXCEPT !.seqNum = one] : one \in Sample(4) }
        \cup { [ZeroPartyDetailsDefinitionRequestAck EXCEPT !.uuid = one] : one \in Sample(8) }
        \cup { [ZeroPartyDetailsDefinitionRequestAck EXCEPT !.memo = one] : one \in Sample(75) }
        \cup { [ZeroPartyDetailsDefinitionRequestAck EXCEPT !.avgPxGroupId = one] : one \in Sample(20) }
        \cup { [ZeroPartyDetailsDefinitionRequestAck EXCEPT !.partyDetailsListReqId = one] : one \in Sample(8) }
        \cup { [ZeroPartyDetailsDefinitionRequestAck EXCEPT !.sendingTimeEpoch = one] : one \in Sample(8) }
        \cup { [ZeroPartyDetailsDefinitionRequestAck EXCEPT !.selfMatchPreventionId = one] : one \in Sample(8) }
        \cup { [ZeroPartyDetailsDefinitionRequestAck EXCEPT !.partyDetailRequestStatus = one] : one \in Sample(1) }
        \cup { [ZeroPartyDetailsDefinitionRequestAck EXCEPT !.custOrderCapacity = one] : one \in Sample(1) }
        \cup { [ZeroPartyDetailsDefinitionRequestAck EXCEPT !.clearingAccountType = one] : one \in Sample(1) }
        \cup { [ZeroPartyDetailsDefinitionRequestAck EXCEPT !.selfMatchPreventionInstruction = one] : one \in Sample(1) }
        \cup { [ZeroPartyDetailsDefinitionRequestAck EXCEPT !.avgPxIndicator = one] : one \in Sample(1) }
        \cup { [ZeroPartyDetailsDefinitionRequestAck EXCEPT !.clearingTradePriceType = one] : one \in Sample(1) }
        \cup { [ZeroPartyDetailsDefinitionRequestAck EXCEPT !.cmtaGiveupCd = one] : one \in Sample(1) }
        \cup { [ZeroPartyDetailsDefinitionRequestAck EXCEPT !.custOrderHandlingInst = one] : one \in Sample(1) }
        \cup { [ZeroPartyDetailsDefinitionRequestAck EXCEPT !.listUpdateAction = one] : one \in Sample(1) }
        \cup { [ZeroPartyDetailsDefinitionRequestAck EXCEPT !.partyDetailDefinitionStatus = one] : one \in Sample(1) }
        \cup { [ZeroPartyDetailsDefinitionRequestAck EXCEPT !.executor = one] : one \in Sample(8) }
        \cup { [ZeroPartyDetailsDefinitionRequestAck EXCEPT !.idmShortCode = one] : one \in Sample(8) }
        \cup { [ZeroPartyDetailsDefinitionRequestAck EXCEPT !.possRetransFlag = one] : one \in Sample(1) }
        \cup { [ZeroPartyDetailsDefinitionRequestAck EXCEPT !.splitMsg = one] : one \in Sample(1) }
        \cup { [ZeroPartyDetailsDefinitionRequestAck EXCEPT !.partyDetailsGroups = one] : one \in CheckedPartyDetailsGroups }
        \cup { [ZeroPartyDetailsDefinitionRequestAck EXCEPT !.trdRegPublicationsGroups = one] : one \in CheckedTrdRegPublicationsGroups }

(***************************************************************************)
(* Business Reject: 330 bytes                                              *)
(***************************************************************************)

BusinessReject ==
    [ seqNum                        : Sample(4),
      uuid                          : Sample(8),
      text                          : Sample(256),
      senderIdOptional              : Sample(20),
      partyDetailsListReqIdOptional : Sample(8),
      sendingTimeEpoch              : Sample(8),
      businessRejectRefId           : Sample(8),
      locationOptional              : Sample(5),
      refSeqNum                     : Sample(4),
      refTagId                      : Sample(2),
      businessRejectReason          : Sample(2),
      refMsgType                    : Sample(2),
      possRetransFlag               : Sample(1),
      manualOrderIndicatorOptional  : Sample(1),
      splitMsg                      : Sample(1) ]

EncodeBusinessReject(message) ==
    message.seqNum
        \o message.uuid
        \o message.text
        \o message.senderIdOptional
        \o message.partyDetailsListReqIdOptional
        \o message.sendingTimeEpoch
        \o message.businessRejectRefId
        \o message.locationOptional
        \o message.refSeqNum
        \o message.refTagId
        \o message.businessRejectReason
        \o message.refMsgType
        \o message.possRetransFlag
        \o message.manualOrderIndicatorOptional
        \o message.splitMsg

DecodeBusinessReject(bytes) ==
    LET seqNum == ReadBytes(bytes, 4) IN IF ~seqNum.ok THEN Fail ELSE
    LET uuid == ReadBytes(seqNum.rest, 8) IN IF ~uuid.ok THEN Fail ELSE
    LET text == ReadBytes(uuid.rest, 256) IN IF ~text.ok THEN Fail ELSE
    LET senderIdOptional == ReadBytes(text.rest, 20) IN IF ~senderIdOptional.ok THEN Fail ELSE
    LET partyDetailsListReqIdOptional == ReadBytes(senderIdOptional.rest, 8) IN IF ~partyDetailsListReqIdOptional.ok THEN Fail ELSE
    LET sendingTimeEpoch == ReadBytes(partyDetailsListReqIdOptional.rest, 8) IN IF ~sendingTimeEpoch.ok THEN Fail ELSE
    LET businessRejectRefId == ReadBytes(sendingTimeEpoch.rest, 8) IN IF ~businessRejectRefId.ok THEN Fail ELSE
    LET locationOptional == ReadBytes(businessRejectRefId.rest, 5) IN IF ~locationOptional.ok THEN Fail ELSE
    LET refSeqNum == ReadBytes(locationOptional.rest, 4) IN IF ~refSeqNum.ok THEN Fail ELSE
    LET refTagId == ReadBytes(refSeqNum.rest, 2) IN IF ~refTagId.ok THEN Fail ELSE
    LET businessRejectReason == ReadBytes(refTagId.rest, 2) IN IF ~businessRejectReason.ok THEN Fail ELSE
    LET refMsgType == ReadBytes(businessRejectReason.rest, 2) IN IF ~refMsgType.ok THEN Fail ELSE
    LET possRetransFlag == ReadBytes(refMsgType.rest, 1) IN IF ~possRetransFlag.ok THEN Fail ELSE
    LET manualOrderIndicatorOptional == ReadBytes(possRetransFlag.rest, 1) IN IF ~manualOrderIndicatorOptional.ok THEN Fail ELSE
    LET splitMsg == ReadBytes(manualOrderIndicatorOptional.rest, 1) IN IF ~splitMsg.ok THEN Fail ELSE
    Ok([ seqNum                        |-> seqNum.value,
         uuid                          |-> uuid.value,
         text                          |-> text.value,
         senderIdOptional              |-> senderIdOptional.value,
         partyDetailsListReqIdOptional |-> partyDetailsListReqIdOptional.value,
         sendingTimeEpoch              |-> sendingTimeEpoch.value,
         businessRejectRefId           |-> businessRejectRefId.value,
         locationOptional              |-> locationOptional.value,
         refSeqNum                     |-> refSeqNum.value,
         refTagId                      |-> refTagId.value,
         businessRejectReason          |-> businessRejectReason.value,
         refMsgType                    |-> refMsgType.value,
         possRetransFlag               |-> possRetransFlag.value,
         manualOrderIndicatorOptional  |-> manualOrderIndicatorOptional.value,
         splitMsg                      |-> splitMsg.value ], splitMsg.rest)

ZeroBusinessReject ==
    [ seqNum                        |-> [i \in 1 .. 4 |-> 0],
      uuid                          |-> [i \in 1 .. 8 |-> 0],
      text                          |-> [i \in 1 .. 256 |-> 0],
      senderIdOptional              |-> [i \in 1 .. 20 |-> 0],
      partyDetailsListReqIdOptional |-> [i \in 1 .. 8 |-> 0],
      sendingTimeEpoch              |-> [i \in 1 .. 8 |-> 0],
      businessRejectRefId           |-> [i \in 1 .. 8 |-> 0],
      locationOptional              |-> [i \in 1 .. 5 |-> 0],
      refSeqNum                     |-> [i \in 1 .. 4 |-> 0],
      refTagId                      |-> [i \in 1 .. 2 |-> 0],
      businessRejectReason          |-> [i \in 1 .. 2 |-> 0],
      refMsgType                    |-> [i \in 1 .. 2 |-> 0],
      possRetransFlag               |-> [i \in 1 .. 1 |-> 0],
      manualOrderIndicatorOptional  |-> [i \in 1 .. 1 |-> 0],
      splitMsg                      |-> [i \in 1 .. 1 |-> 0] ]

(* Business Reject at zero, then each field in turn at the values it is checked at *)
CheckedBusinessReject ==
    { ZeroBusinessReject }
        \cup { [ZeroBusinessReject EXCEPT !.seqNum = one] : one \in Sample(4) }
        \cup { [ZeroBusinessReject EXCEPT !.uuid = one] : one \in Sample(8) }
        \cup { [ZeroBusinessReject EXCEPT !.text = one] : one \in Sample(256) }
        \cup { [ZeroBusinessReject EXCEPT !.senderIdOptional = one] : one \in Sample(20) }
        \cup { [ZeroBusinessReject EXCEPT !.partyDetailsListReqIdOptional = one] : one \in Sample(8) }
        \cup { [ZeroBusinessReject EXCEPT !.sendingTimeEpoch = one] : one \in Sample(8) }
        \cup { [ZeroBusinessReject EXCEPT !.businessRejectRefId = one] : one \in Sample(8) }
        \cup { [ZeroBusinessReject EXCEPT !.locationOptional = one] : one \in Sample(5) }
        \cup { [ZeroBusinessReject EXCEPT !.refSeqNum = one] : one \in Sample(4) }
        \cup { [ZeroBusinessReject EXCEPT !.refTagId = one] : one \in Sample(2) }
        \cup { [ZeroBusinessReject EXCEPT !.businessRejectReason = one] : one \in Sample(2) }
        \cup { [ZeroBusinessReject EXCEPT !.refMsgType = one] : one \in Sample(2) }
        \cup { [ZeroBusinessReject EXCEPT !.possRetransFlag = one] : one \in Sample(1) }
        \cup { [ZeroBusinessReject EXCEPT !.manualOrderIndicatorOptional = one] : one \in Sample(1) }
        \cup { [ZeroBusinessReject EXCEPT !.splitMsg = one] : one \in Sample(1) }

(***************************************************************************)
(* Execution Report New: 226 bytes                                         *)
(***************************************************************************)

ExecutionReportNew ==
    [ seqNum                : Sample(4),
      uuid                  : Sample(8),
      execId                : Sample(40),
      senderId              : Sample(20),
      clordid               : Sample(20),
      partyDetailsListReqId : Sample(8),
      orderId               : Sample(8),
      price                 : Sample(8),
      stopPx                : Sample(8),
      transactTime          : Sample(8),
      sendingTimeEpoch      : Sample(8),
      orderRequestId        : Sample(8),
      crossIdOptional       : Sample(8),
      hostCrossId           : Sample(8),
      location              : Sample(5),
      securityId            : Sample(4),
      orderQty              : Sample(4),
      minQty                : Sample(4),
      displayQty            : Sample(4),
      expireDate            : Sample(2),
      delayDuration         : Sample(2),
      ordTypeOptional       : Sample(1),
      side                  : Sample(1),
      timeInForce           : Sample(1),
      manualOrderIndicator  : Sample(1),
      possRetransFlag       : Sample(1),
      splitMsg              : Sample(1),
      crossTypeOptional     : Sample(1),
      execInst              : Sample(1),
      executionMode         : Sample(1),
      liquidityFlag         : Sample(1),
      managedOrder          : Sample(1),
      shortSaleType         : Sample(1),
      delayToTime           : Sample(8),
      discretionPrice       : Sample(8),
      reservationPrice      : Sample(8),
      priorityIndicator     : Sample(1) ]

EncodeExecutionReportNew(message) ==
    message.seqNum
        \o message.uuid
        \o message.execId
        \o message.senderId
        \o message.clordid
        \o message.partyDetailsListReqId
        \o message.orderId
        \o message.price
        \o message.stopPx
        \o message.transactTime
        \o message.sendingTimeEpoch
        \o message.orderRequestId
        \o message.crossIdOptional
        \o message.hostCrossId
        \o message.location
        \o message.securityId
        \o message.orderQty
        \o message.minQty
        \o message.displayQty
        \o message.expireDate
        \o message.delayDuration
        \o message.ordTypeOptional
        \o message.side
        \o message.timeInForce
        \o message.manualOrderIndicator
        \o message.possRetransFlag
        \o message.splitMsg
        \o message.crossTypeOptional
        \o message.execInst
        \o message.executionMode
        \o message.liquidityFlag
        \o message.managedOrder
        \o message.shortSaleType
        \o message.delayToTime
        \o message.discretionPrice
        \o message.reservationPrice
        \o message.priorityIndicator

DecodeExecutionReportNew(bytes) ==
    LET seqNum == ReadBytes(bytes, 4) IN IF ~seqNum.ok THEN Fail ELSE
    LET uuid == ReadBytes(seqNum.rest, 8) IN IF ~uuid.ok THEN Fail ELSE
    LET execId == ReadBytes(uuid.rest, 40) IN IF ~execId.ok THEN Fail ELSE
    LET senderId == ReadBytes(execId.rest, 20) IN IF ~senderId.ok THEN Fail ELSE
    LET clordid == ReadBytes(senderId.rest, 20) IN IF ~clordid.ok THEN Fail ELSE
    LET partyDetailsListReqId == ReadBytes(clordid.rest, 8) IN IF ~partyDetailsListReqId.ok THEN Fail ELSE
    LET orderId == ReadBytes(partyDetailsListReqId.rest, 8) IN IF ~orderId.ok THEN Fail ELSE
    LET price == ReadBytes(orderId.rest, 8) IN IF ~price.ok THEN Fail ELSE
    LET stopPx == ReadBytes(price.rest, 8) IN IF ~stopPx.ok THEN Fail ELSE
    LET transactTime == ReadBytes(stopPx.rest, 8) IN IF ~transactTime.ok THEN Fail ELSE
    LET sendingTimeEpoch == ReadBytes(transactTime.rest, 8) IN IF ~sendingTimeEpoch.ok THEN Fail ELSE
    LET orderRequestId == ReadBytes(sendingTimeEpoch.rest, 8) IN IF ~orderRequestId.ok THEN Fail ELSE
    LET crossIdOptional == ReadBytes(orderRequestId.rest, 8) IN IF ~crossIdOptional.ok THEN Fail ELSE
    LET hostCrossId == ReadBytes(crossIdOptional.rest, 8) IN IF ~hostCrossId.ok THEN Fail ELSE
    LET location == ReadBytes(hostCrossId.rest, 5) IN IF ~location.ok THEN Fail ELSE
    LET securityId == ReadBytes(location.rest, 4) IN IF ~securityId.ok THEN Fail ELSE
    LET orderQty == ReadBytes(securityId.rest, 4) IN IF ~orderQty.ok THEN Fail ELSE
    LET minQty == ReadBytes(orderQty.rest, 4) IN IF ~minQty.ok THEN Fail ELSE
    LET displayQty == ReadBytes(minQty.rest, 4) IN IF ~displayQty.ok THEN Fail ELSE
    LET expireDate == ReadBytes(displayQty.rest, 2) IN IF ~expireDate.ok THEN Fail ELSE
    LET delayDuration == ReadBytes(expireDate.rest, 2) IN IF ~delayDuration.ok THEN Fail ELSE
    LET ordTypeOptional == ReadBytes(delayDuration.rest, 1) IN IF ~ordTypeOptional.ok THEN Fail ELSE
    LET side == ReadBytes(ordTypeOptional.rest, 1) IN IF ~side.ok THEN Fail ELSE
    LET timeInForce == ReadBytes(side.rest, 1) IN IF ~timeInForce.ok THEN Fail ELSE
    LET manualOrderIndicator == ReadBytes(timeInForce.rest, 1) IN IF ~manualOrderIndicator.ok THEN Fail ELSE
    LET possRetransFlag == ReadBytes(manualOrderIndicator.rest, 1) IN IF ~possRetransFlag.ok THEN Fail ELSE
    LET splitMsg == ReadBytes(possRetransFlag.rest, 1) IN IF ~splitMsg.ok THEN Fail ELSE
    LET crossTypeOptional == ReadBytes(splitMsg.rest, 1) IN IF ~crossTypeOptional.ok THEN Fail ELSE
    LET execInst == ReadBytes(crossTypeOptional.rest, 1) IN IF ~execInst.ok THEN Fail ELSE
    LET executionMode == ReadBytes(execInst.rest, 1) IN IF ~executionMode.ok THEN Fail ELSE
    LET liquidityFlag == ReadBytes(executionMode.rest, 1) IN IF ~liquidityFlag.ok THEN Fail ELSE
    LET managedOrder == ReadBytes(liquidityFlag.rest, 1) IN IF ~managedOrder.ok THEN Fail ELSE
    LET shortSaleType == ReadBytes(managedOrder.rest, 1) IN IF ~shortSaleType.ok THEN Fail ELSE
    LET delayToTime == ReadBytes(shortSaleType.rest, 8) IN IF ~delayToTime.ok THEN Fail ELSE
    LET discretionPrice == ReadBytes(delayToTime.rest, 8) IN IF ~discretionPrice.ok THEN Fail ELSE
    LET reservationPrice == ReadBytes(discretionPrice.rest, 8) IN IF ~reservationPrice.ok THEN Fail ELSE
    LET priorityIndicator == ReadBytes(reservationPrice.rest, 1) IN IF ~priorityIndicator.ok THEN Fail ELSE
    Ok([ seqNum                |-> seqNum.value,
         uuid                  |-> uuid.value,
         execId                |-> execId.value,
         senderId              |-> senderId.value,
         clordid               |-> clordid.value,
         partyDetailsListReqId |-> partyDetailsListReqId.value,
         orderId               |-> orderId.value,
         price                 |-> price.value,
         stopPx                |-> stopPx.value,
         transactTime          |-> transactTime.value,
         sendingTimeEpoch      |-> sendingTimeEpoch.value,
         orderRequestId        |-> orderRequestId.value,
         crossIdOptional       |-> crossIdOptional.value,
         hostCrossId           |-> hostCrossId.value,
         location              |-> location.value,
         securityId            |-> securityId.value,
         orderQty              |-> orderQty.value,
         minQty                |-> minQty.value,
         displayQty            |-> displayQty.value,
         expireDate            |-> expireDate.value,
         delayDuration         |-> delayDuration.value,
         ordTypeOptional       |-> ordTypeOptional.value,
         side                  |-> side.value,
         timeInForce           |-> timeInForce.value,
         manualOrderIndicator  |-> manualOrderIndicator.value,
         possRetransFlag       |-> possRetransFlag.value,
         splitMsg              |-> splitMsg.value,
         crossTypeOptional     |-> crossTypeOptional.value,
         execInst              |-> execInst.value,
         executionMode         |-> executionMode.value,
         liquidityFlag         |-> liquidityFlag.value,
         managedOrder          |-> managedOrder.value,
         shortSaleType         |-> shortSaleType.value,
         delayToTime           |-> delayToTime.value,
         discretionPrice       |-> discretionPrice.value,
         reservationPrice      |-> reservationPrice.value,
         priorityIndicator     |-> priorityIndicator.value ], priorityIndicator.rest)

ZeroExecutionReportNew ==
    [ seqNum                |-> [i \in 1 .. 4 |-> 0],
      uuid                  |-> [i \in 1 .. 8 |-> 0],
      execId                |-> [i \in 1 .. 40 |-> 0],
      senderId              |-> [i \in 1 .. 20 |-> 0],
      clordid               |-> [i \in 1 .. 20 |-> 0],
      partyDetailsListReqId |-> [i \in 1 .. 8 |-> 0],
      orderId               |-> [i \in 1 .. 8 |-> 0],
      price                 |-> [i \in 1 .. 8 |-> 0],
      stopPx                |-> [i \in 1 .. 8 |-> 0],
      transactTime          |-> [i \in 1 .. 8 |-> 0],
      sendingTimeEpoch      |-> [i \in 1 .. 8 |-> 0],
      orderRequestId        |-> [i \in 1 .. 8 |-> 0],
      crossIdOptional       |-> [i \in 1 .. 8 |-> 0],
      hostCrossId           |-> [i \in 1 .. 8 |-> 0],
      location              |-> [i \in 1 .. 5 |-> 0],
      securityId            |-> [i \in 1 .. 4 |-> 0],
      orderQty              |-> [i \in 1 .. 4 |-> 0],
      minQty                |-> [i \in 1 .. 4 |-> 0],
      displayQty            |-> [i \in 1 .. 4 |-> 0],
      expireDate            |-> [i \in 1 .. 2 |-> 0],
      delayDuration         |-> [i \in 1 .. 2 |-> 0],
      ordTypeOptional       |-> [i \in 1 .. 1 |-> 0],
      side                  |-> [i \in 1 .. 1 |-> 0],
      timeInForce           |-> [i \in 1 .. 1 |-> 0],
      manualOrderIndicator  |-> [i \in 1 .. 1 |-> 0],
      possRetransFlag       |-> [i \in 1 .. 1 |-> 0],
      splitMsg              |-> [i \in 1 .. 1 |-> 0],
      crossTypeOptional     |-> [i \in 1 .. 1 |-> 0],
      execInst              |-> [i \in 1 .. 1 |-> 0],
      executionMode         |-> [i \in 1 .. 1 |-> 0],
      liquidityFlag         |-> [i \in 1 .. 1 |-> 0],
      managedOrder          |-> [i \in 1 .. 1 |-> 0],
      shortSaleType         |-> [i \in 1 .. 1 |-> 0],
      delayToTime           |-> [i \in 1 .. 8 |-> 0],
      discretionPrice       |-> [i \in 1 .. 8 |-> 0],
      reservationPrice      |-> [i \in 1 .. 8 |-> 0],
      priorityIndicator     |-> [i \in 1 .. 1 |-> 0] ]

(* Execution Report New at zero, then each field in turn at the values it is checked at *)
CheckedExecutionReportNew ==
    { ZeroExecutionReportNew }
        \cup { [ZeroExecutionReportNew EXCEPT !.seqNum = one] : one \in Sample(4) }
        \cup { [ZeroExecutionReportNew EXCEPT !.uuid = one] : one \in Sample(8) }
        \cup { [ZeroExecutionReportNew EXCEPT !.execId = one] : one \in Sample(40) }
        \cup { [ZeroExecutionReportNew EXCEPT !.senderId = one] : one \in Sample(20) }
        \cup { [ZeroExecutionReportNew EXCEPT !.clordid = one] : one \in Sample(20) }
        \cup { [ZeroExecutionReportNew EXCEPT !.partyDetailsListReqId = one] : one \in Sample(8) }
        \cup { [ZeroExecutionReportNew EXCEPT !.orderId = one] : one \in Sample(8) }
        \cup { [ZeroExecutionReportNew EXCEPT !.price = one] : one \in Sample(8) }
        \cup { [ZeroExecutionReportNew EXCEPT !.stopPx = one] : one \in Sample(8) }
        \cup { [ZeroExecutionReportNew EXCEPT !.transactTime = one] : one \in Sample(8) }
        \cup { [ZeroExecutionReportNew EXCEPT !.sendingTimeEpoch = one] : one \in Sample(8) }
        \cup { [ZeroExecutionReportNew EXCEPT !.orderRequestId = one] : one \in Sample(8) }
        \cup { [ZeroExecutionReportNew EXCEPT !.crossIdOptional = one] : one \in Sample(8) }
        \cup { [ZeroExecutionReportNew EXCEPT !.hostCrossId = one] : one \in Sample(8) }
        \cup { [ZeroExecutionReportNew EXCEPT !.location = one] : one \in Sample(5) }
        \cup { [ZeroExecutionReportNew EXCEPT !.securityId = one] : one \in Sample(4) }
        \cup { [ZeroExecutionReportNew EXCEPT !.orderQty = one] : one \in Sample(4) }
        \cup { [ZeroExecutionReportNew EXCEPT !.minQty = one] : one \in Sample(4) }
        \cup { [ZeroExecutionReportNew EXCEPT !.displayQty = one] : one \in Sample(4) }
        \cup { [ZeroExecutionReportNew EXCEPT !.expireDate = one] : one \in Sample(2) }
        \cup { [ZeroExecutionReportNew EXCEPT !.delayDuration = one] : one \in Sample(2) }
        \cup { [ZeroExecutionReportNew EXCEPT !.ordTypeOptional = one] : one \in Sample(1) }
        \cup { [ZeroExecutionReportNew EXCEPT !.side = one] : one \in Sample(1) }
        \cup { [ZeroExecutionReportNew EXCEPT !.timeInForce = one] : one \in Sample(1) }
        \cup { [ZeroExecutionReportNew EXCEPT !.manualOrderIndicator = one] : one \in Sample(1) }
        \cup { [ZeroExecutionReportNew EXCEPT !.possRetransFlag = one] : one \in Sample(1) }
        \cup { [ZeroExecutionReportNew EXCEPT !.splitMsg = one] : one \in Sample(1) }
        \cup { [ZeroExecutionReportNew EXCEPT !.crossTypeOptional = one] : one \in Sample(1) }
        \cup { [ZeroExecutionReportNew EXCEPT !.execInst = one] : one \in Sample(1) }
        \cup { [ZeroExecutionReportNew EXCEPT !.executionMode = one] : one \in Sample(1) }
        \cup { [ZeroExecutionReportNew EXCEPT !.liquidityFlag = one] : one \in Sample(1) }
        \cup { [ZeroExecutionReportNew EXCEPT !.managedOrder = one] : one \in Sample(1) }
        \cup { [ZeroExecutionReportNew EXCEPT !.shortSaleType = one] : one \in Sample(1) }
        \cup { [ZeroExecutionReportNew EXCEPT !.delayToTime = one] : one \in Sample(8) }
        \cup { [ZeroExecutionReportNew EXCEPT !.discretionPrice = one] : one \in Sample(8) }
        \cup { [ZeroExecutionReportNew EXCEPT !.reservationPrice = one] : one \in Sample(8) }
        \cup { [ZeroExecutionReportNew EXCEPT !.priorityIndicator = one] : one \in Sample(1) }

(***************************************************************************)
(* Execution Report Reject: 483 bytes                                      *)
(***************************************************************************)

ExecutionReportReject ==
    [ seqNum                : Sample(4),
      uuid                  : Sample(8),
      text                  : Sample(256),
      execId                : Sample(40),
      senderId              : Sample(20),
      clordid               : Sample(20),
      partyDetailsListReqId : Sample(8),
      orderId               : Sample(8),
      priceOptional         : Sample(8),
      stopPx                : Sample(8),
      transactTime          : Sample(8),
      sendingTimeEpoch      : Sample(8),
      orderRequestId        : Sample(8),
      crossIdOptional       : Sample(8),
      hostCrossId           : Sample(8),
      location              : Sample(5),
      securityId            : Sample(4),
      orderQty              : Sample(4),
      minQty                : Sample(4),
      displayQty            : Sample(4),
      ordRejReason          : Sample(2),
      expireDate            : Sample(2),
      delayDuration         : Sample(2),
      ordTypeOptional       : Sample(1),
      side                  : Sample(1),
      timeInForce           : Sample(1),
      manualOrderIndicator  : Sample(1),
      possRetransFlag       : Sample(1),
      splitMsg              : Sample(1),
      crossTypeOptional     : Sample(1),
      execInst              : Sample(1),
      executionMode         : Sample(1),
      liquidityFlag         : Sample(1),
      managedOrder          : Sample(1),
      shortSaleType         : Sample(1),
      delayToTime           : Sample(8),
      discretionPrice       : Sample(8),
      reservationPrice      : Sample(8) ]

EncodeExecutionReportReject(message) ==
    message.seqNum
        \o message.uuid
        \o message.text
        \o message.execId
        \o message.senderId
        \o message.clordid
        \o message.partyDetailsListReqId
        \o message.orderId
        \o message.priceOptional
        \o message.stopPx
        \o message.transactTime
        \o message.sendingTimeEpoch
        \o message.orderRequestId
        \o message.crossIdOptional
        \o message.hostCrossId
        \o message.location
        \o message.securityId
        \o message.orderQty
        \o message.minQty
        \o message.displayQty
        \o message.ordRejReason
        \o message.expireDate
        \o message.delayDuration
        \o message.ordTypeOptional
        \o message.side
        \o message.timeInForce
        \o message.manualOrderIndicator
        \o message.possRetransFlag
        \o message.splitMsg
        \o message.crossTypeOptional
        \o message.execInst
        \o message.executionMode
        \o message.liquidityFlag
        \o message.managedOrder
        \o message.shortSaleType
        \o message.delayToTime
        \o message.discretionPrice
        \o message.reservationPrice

DecodeExecutionReportReject(bytes) ==
    LET seqNum == ReadBytes(bytes, 4) IN IF ~seqNum.ok THEN Fail ELSE
    LET uuid == ReadBytes(seqNum.rest, 8) IN IF ~uuid.ok THEN Fail ELSE
    LET text == ReadBytes(uuid.rest, 256) IN IF ~text.ok THEN Fail ELSE
    LET execId == ReadBytes(text.rest, 40) IN IF ~execId.ok THEN Fail ELSE
    LET senderId == ReadBytes(execId.rest, 20) IN IF ~senderId.ok THEN Fail ELSE
    LET clordid == ReadBytes(senderId.rest, 20) IN IF ~clordid.ok THEN Fail ELSE
    LET partyDetailsListReqId == ReadBytes(clordid.rest, 8) IN IF ~partyDetailsListReqId.ok THEN Fail ELSE
    LET orderId == ReadBytes(partyDetailsListReqId.rest, 8) IN IF ~orderId.ok THEN Fail ELSE
    LET priceOptional == ReadBytes(orderId.rest, 8) IN IF ~priceOptional.ok THEN Fail ELSE
    LET stopPx == ReadBytes(priceOptional.rest, 8) IN IF ~stopPx.ok THEN Fail ELSE
    LET transactTime == ReadBytes(stopPx.rest, 8) IN IF ~transactTime.ok THEN Fail ELSE
    LET sendingTimeEpoch == ReadBytes(transactTime.rest, 8) IN IF ~sendingTimeEpoch.ok THEN Fail ELSE
    LET orderRequestId == ReadBytes(sendingTimeEpoch.rest, 8) IN IF ~orderRequestId.ok THEN Fail ELSE
    LET crossIdOptional == ReadBytes(orderRequestId.rest, 8) IN IF ~crossIdOptional.ok THEN Fail ELSE
    LET hostCrossId == ReadBytes(crossIdOptional.rest, 8) IN IF ~hostCrossId.ok THEN Fail ELSE
    LET location == ReadBytes(hostCrossId.rest, 5) IN IF ~location.ok THEN Fail ELSE
    LET securityId == ReadBytes(location.rest, 4) IN IF ~securityId.ok THEN Fail ELSE
    LET orderQty == ReadBytes(securityId.rest, 4) IN IF ~orderQty.ok THEN Fail ELSE
    LET minQty == ReadBytes(orderQty.rest, 4) IN IF ~minQty.ok THEN Fail ELSE
    LET displayQty == ReadBytes(minQty.rest, 4) IN IF ~displayQty.ok THEN Fail ELSE
    LET ordRejReason == ReadBytes(displayQty.rest, 2) IN IF ~ordRejReason.ok THEN Fail ELSE
    LET expireDate == ReadBytes(ordRejReason.rest, 2) IN IF ~expireDate.ok THEN Fail ELSE
    LET delayDuration == ReadBytes(expireDate.rest, 2) IN IF ~delayDuration.ok THEN Fail ELSE
    LET ordTypeOptional == ReadBytes(delayDuration.rest, 1) IN IF ~ordTypeOptional.ok THEN Fail ELSE
    LET side == ReadBytes(ordTypeOptional.rest, 1) IN IF ~side.ok THEN Fail ELSE
    LET timeInForce == ReadBytes(side.rest, 1) IN IF ~timeInForce.ok THEN Fail ELSE
    LET manualOrderIndicator == ReadBytes(timeInForce.rest, 1) IN IF ~manualOrderIndicator.ok THEN Fail ELSE
    LET possRetransFlag == ReadBytes(manualOrderIndicator.rest, 1) IN IF ~possRetransFlag.ok THEN Fail ELSE
    LET splitMsg == ReadBytes(possRetransFlag.rest, 1) IN IF ~splitMsg.ok THEN Fail ELSE
    LET crossTypeOptional == ReadBytes(splitMsg.rest, 1) IN IF ~crossTypeOptional.ok THEN Fail ELSE
    LET execInst == ReadBytes(crossTypeOptional.rest, 1) IN IF ~execInst.ok THEN Fail ELSE
    LET executionMode == ReadBytes(execInst.rest, 1) IN IF ~executionMode.ok THEN Fail ELSE
    LET liquidityFlag == ReadBytes(executionMode.rest, 1) IN IF ~liquidityFlag.ok THEN Fail ELSE
    LET managedOrder == ReadBytes(liquidityFlag.rest, 1) IN IF ~managedOrder.ok THEN Fail ELSE
    LET shortSaleType == ReadBytes(managedOrder.rest, 1) IN IF ~shortSaleType.ok THEN Fail ELSE
    LET delayToTime == ReadBytes(shortSaleType.rest, 8) IN IF ~delayToTime.ok THEN Fail ELSE
    LET discretionPrice == ReadBytes(delayToTime.rest, 8) IN IF ~discretionPrice.ok THEN Fail ELSE
    LET reservationPrice == ReadBytes(discretionPrice.rest, 8) IN IF ~reservationPrice.ok THEN Fail ELSE
    Ok([ seqNum                |-> seqNum.value,
         uuid                  |-> uuid.value,
         text                  |-> text.value,
         execId                |-> execId.value,
         senderId              |-> senderId.value,
         clordid               |-> clordid.value,
         partyDetailsListReqId |-> partyDetailsListReqId.value,
         orderId               |-> orderId.value,
         priceOptional         |-> priceOptional.value,
         stopPx                |-> stopPx.value,
         transactTime          |-> transactTime.value,
         sendingTimeEpoch      |-> sendingTimeEpoch.value,
         orderRequestId        |-> orderRequestId.value,
         crossIdOptional       |-> crossIdOptional.value,
         hostCrossId           |-> hostCrossId.value,
         location              |-> location.value,
         securityId            |-> securityId.value,
         orderQty              |-> orderQty.value,
         minQty                |-> minQty.value,
         displayQty            |-> displayQty.value,
         ordRejReason          |-> ordRejReason.value,
         expireDate            |-> expireDate.value,
         delayDuration         |-> delayDuration.value,
         ordTypeOptional       |-> ordTypeOptional.value,
         side                  |-> side.value,
         timeInForce           |-> timeInForce.value,
         manualOrderIndicator  |-> manualOrderIndicator.value,
         possRetransFlag       |-> possRetransFlag.value,
         splitMsg              |-> splitMsg.value,
         crossTypeOptional     |-> crossTypeOptional.value,
         execInst              |-> execInst.value,
         executionMode         |-> executionMode.value,
         liquidityFlag         |-> liquidityFlag.value,
         managedOrder          |-> managedOrder.value,
         shortSaleType         |-> shortSaleType.value,
         delayToTime           |-> delayToTime.value,
         discretionPrice       |-> discretionPrice.value,
         reservationPrice      |-> reservationPrice.value ], reservationPrice.rest)

ZeroExecutionReportReject ==
    [ seqNum                |-> [i \in 1 .. 4 |-> 0],
      uuid                  |-> [i \in 1 .. 8 |-> 0],
      text                  |-> [i \in 1 .. 256 |-> 0],
      execId                |-> [i \in 1 .. 40 |-> 0],
      senderId              |-> [i \in 1 .. 20 |-> 0],
      clordid               |-> [i \in 1 .. 20 |-> 0],
      partyDetailsListReqId |-> [i \in 1 .. 8 |-> 0],
      orderId               |-> [i \in 1 .. 8 |-> 0],
      priceOptional         |-> [i \in 1 .. 8 |-> 0],
      stopPx                |-> [i \in 1 .. 8 |-> 0],
      transactTime          |-> [i \in 1 .. 8 |-> 0],
      sendingTimeEpoch      |-> [i \in 1 .. 8 |-> 0],
      orderRequestId        |-> [i \in 1 .. 8 |-> 0],
      crossIdOptional       |-> [i \in 1 .. 8 |-> 0],
      hostCrossId           |-> [i \in 1 .. 8 |-> 0],
      location              |-> [i \in 1 .. 5 |-> 0],
      securityId            |-> [i \in 1 .. 4 |-> 0],
      orderQty              |-> [i \in 1 .. 4 |-> 0],
      minQty                |-> [i \in 1 .. 4 |-> 0],
      displayQty            |-> [i \in 1 .. 4 |-> 0],
      ordRejReason          |-> [i \in 1 .. 2 |-> 0],
      expireDate            |-> [i \in 1 .. 2 |-> 0],
      delayDuration         |-> [i \in 1 .. 2 |-> 0],
      ordTypeOptional       |-> [i \in 1 .. 1 |-> 0],
      side                  |-> [i \in 1 .. 1 |-> 0],
      timeInForce           |-> [i \in 1 .. 1 |-> 0],
      manualOrderIndicator  |-> [i \in 1 .. 1 |-> 0],
      possRetransFlag       |-> [i \in 1 .. 1 |-> 0],
      splitMsg              |-> [i \in 1 .. 1 |-> 0],
      crossTypeOptional     |-> [i \in 1 .. 1 |-> 0],
      execInst              |-> [i \in 1 .. 1 |-> 0],
      executionMode         |-> [i \in 1 .. 1 |-> 0],
      liquidityFlag         |-> [i \in 1 .. 1 |-> 0],
      managedOrder          |-> [i \in 1 .. 1 |-> 0],
      shortSaleType         |-> [i \in 1 .. 1 |-> 0],
      delayToTime           |-> [i \in 1 .. 8 |-> 0],
      discretionPrice       |-> [i \in 1 .. 8 |-> 0],
      reservationPrice      |-> [i \in 1 .. 8 |-> 0] ]

(* Execution Report Reject at zero, then each field in turn at the values it is checked at *)
CheckedExecutionReportReject ==
    { ZeroExecutionReportReject }
        \cup { [ZeroExecutionReportReject EXCEPT !.seqNum = one] : one \in Sample(4) }
        \cup { [ZeroExecutionReportReject EXCEPT !.uuid = one] : one \in Sample(8) }
        \cup { [ZeroExecutionReportReject EXCEPT !.text = one] : one \in Sample(256) }
        \cup { [ZeroExecutionReportReject EXCEPT !.execId = one] : one \in Sample(40) }
        \cup { [ZeroExecutionReportReject EXCEPT !.senderId = one] : one \in Sample(20) }
        \cup { [ZeroExecutionReportReject EXCEPT !.clordid = one] : one \in Sample(20) }
        \cup { [ZeroExecutionReportReject EXCEPT !.partyDetailsListReqId = one] : one \in Sample(8) }
        \cup { [ZeroExecutionReportReject EXCEPT !.orderId = one] : one \in Sample(8) }
        \cup { [ZeroExecutionReportReject EXCEPT !.priceOptional = one] : one \in Sample(8) }
        \cup { [ZeroExecutionReportReject EXCEPT !.stopPx = one] : one \in Sample(8) }
        \cup { [ZeroExecutionReportReject EXCEPT !.transactTime = one] : one \in Sample(8) }
        \cup { [ZeroExecutionReportReject EXCEPT !.sendingTimeEpoch = one] : one \in Sample(8) }
        \cup { [ZeroExecutionReportReject EXCEPT !.orderRequestId = one] : one \in Sample(8) }
        \cup { [ZeroExecutionReportReject EXCEPT !.crossIdOptional = one] : one \in Sample(8) }
        \cup { [ZeroExecutionReportReject EXCEPT !.hostCrossId = one] : one \in Sample(8) }
        \cup { [ZeroExecutionReportReject EXCEPT !.location = one] : one \in Sample(5) }
        \cup { [ZeroExecutionReportReject EXCEPT !.securityId = one] : one \in Sample(4) }
        \cup { [ZeroExecutionReportReject EXCEPT !.orderQty = one] : one \in Sample(4) }
        \cup { [ZeroExecutionReportReject EXCEPT !.minQty = one] : one \in Sample(4) }
        \cup { [ZeroExecutionReportReject EXCEPT !.displayQty = one] : one \in Sample(4) }
        \cup { [ZeroExecutionReportReject EXCEPT !.ordRejReason = one] : one \in Sample(2) }
        \cup { [ZeroExecutionReportReject EXCEPT !.expireDate = one] : one \in Sample(2) }
        \cup { [ZeroExecutionReportReject EXCEPT !.delayDuration = one] : one \in Sample(2) }
        \cup { [ZeroExecutionReportReject EXCEPT !.ordTypeOptional = one] : one \in Sample(1) }
        \cup { [ZeroExecutionReportReject EXCEPT !.side = one] : one \in Sample(1) }
        \cup { [ZeroExecutionReportReject EXCEPT !.timeInForce = one] : one \in Sample(1) }
        \cup { [ZeroExecutionReportReject EXCEPT !.manualOrderIndicator = one] : one \in Sample(1) }
        \cup { [ZeroExecutionReportReject EXCEPT !.possRetransFlag = one] : one \in Sample(1) }
        \cup { [ZeroExecutionReportReject EXCEPT !.splitMsg = one] : one \in Sample(1) }
        \cup { [ZeroExecutionReportReject EXCEPT !.crossTypeOptional = one] : one \in Sample(1) }
        \cup { [ZeroExecutionReportReject EXCEPT !.execInst = one] : one \in Sample(1) }
        \cup { [ZeroExecutionReportReject EXCEPT !.executionMode = one] : one \in Sample(1) }
        \cup { [ZeroExecutionReportReject EXCEPT !.liquidityFlag = one] : one \in Sample(1) }
        \cup { [ZeroExecutionReportReject EXCEPT !.managedOrder = one] : one \in Sample(1) }
        \cup { [ZeroExecutionReportReject EXCEPT !.shortSaleType = one] : one \in Sample(1) }
        \cup { [ZeroExecutionReportReject EXCEPT !.delayToTime = one] : one \in Sample(8) }
        \cup { [ZeroExecutionReportReject EXCEPT !.discretionPrice = one] : one \in Sample(8) }
        \cup { [ZeroExecutionReportReject EXCEPT !.reservationPrice = one] : one \in Sample(8) }

(***************************************************************************)
(* Execution Report Elimination: 219 bytes                                 *)
(***************************************************************************)

ExecutionReportElimination ==
    [ seqNum                : Sample(4),
      uuid                  : Sample(8),
      execId                : Sample(40),
      senderId              : Sample(20),
      clordid               : Sample(20),
      partyDetailsListReqId : Sample(8),
      orderId               : Sample(8),
      price                 : Sample(8),
      stopPx                : Sample(8),
      transactTime          : Sample(8),
      sendingTimeEpoch      : Sample(8),
      orderRequestId        : Sample(8),
      crossIdOptional       : Sample(8),
      hostCrossId           : Sample(8),
      location              : Sample(5),
      securityId            : Sample(4),
      cumQty                : Sample(4),
      orderQty              : Sample(4),
      minQty                : Sample(4),
      displayQty            : Sample(4),
      expireDate            : Sample(2),
      ordTypeOptional       : Sample(1),
      side                  : Sample(1),
      timeInForce           : Sample(1),
      manualOrderIndicator  : Sample(1),
      possRetransFlag       : Sample(1),
      crossTypeOptional     : Sample(1),
      execInst              : Sample(1),
      executionMode         : Sample(1),
      liquidityFlag         : Sample(1),
      managedOrder          : Sample(1),
      shortSaleType         : Sample(1),
      discretionPrice       : Sample(8),
      reservationPrice      : Sample(8),
      priorityIndicator     : Sample(1) ]

EncodeExecutionReportElimination(message) ==
    message.seqNum
        \o message.uuid
        \o message.execId
        \o message.senderId
        \o message.clordid
        \o message.partyDetailsListReqId
        \o message.orderId
        \o message.price
        \o message.stopPx
        \o message.transactTime
        \o message.sendingTimeEpoch
        \o message.orderRequestId
        \o message.crossIdOptional
        \o message.hostCrossId
        \o message.location
        \o message.securityId
        \o message.cumQty
        \o message.orderQty
        \o message.minQty
        \o message.displayQty
        \o message.expireDate
        \o message.ordTypeOptional
        \o message.side
        \o message.timeInForce
        \o message.manualOrderIndicator
        \o message.possRetransFlag
        \o message.crossTypeOptional
        \o message.execInst
        \o message.executionMode
        \o message.liquidityFlag
        \o message.managedOrder
        \o message.shortSaleType
        \o message.discretionPrice
        \o message.reservationPrice
        \o message.priorityIndicator

DecodeExecutionReportElimination(bytes) ==
    LET seqNum == ReadBytes(bytes, 4) IN IF ~seqNum.ok THEN Fail ELSE
    LET uuid == ReadBytes(seqNum.rest, 8) IN IF ~uuid.ok THEN Fail ELSE
    LET execId == ReadBytes(uuid.rest, 40) IN IF ~execId.ok THEN Fail ELSE
    LET senderId == ReadBytes(execId.rest, 20) IN IF ~senderId.ok THEN Fail ELSE
    LET clordid == ReadBytes(senderId.rest, 20) IN IF ~clordid.ok THEN Fail ELSE
    LET partyDetailsListReqId == ReadBytes(clordid.rest, 8) IN IF ~partyDetailsListReqId.ok THEN Fail ELSE
    LET orderId == ReadBytes(partyDetailsListReqId.rest, 8) IN IF ~orderId.ok THEN Fail ELSE
    LET price == ReadBytes(orderId.rest, 8) IN IF ~price.ok THEN Fail ELSE
    LET stopPx == ReadBytes(price.rest, 8) IN IF ~stopPx.ok THEN Fail ELSE
    LET transactTime == ReadBytes(stopPx.rest, 8) IN IF ~transactTime.ok THEN Fail ELSE
    LET sendingTimeEpoch == ReadBytes(transactTime.rest, 8) IN IF ~sendingTimeEpoch.ok THEN Fail ELSE
    LET orderRequestId == ReadBytes(sendingTimeEpoch.rest, 8) IN IF ~orderRequestId.ok THEN Fail ELSE
    LET crossIdOptional == ReadBytes(orderRequestId.rest, 8) IN IF ~crossIdOptional.ok THEN Fail ELSE
    LET hostCrossId == ReadBytes(crossIdOptional.rest, 8) IN IF ~hostCrossId.ok THEN Fail ELSE
    LET location == ReadBytes(hostCrossId.rest, 5) IN IF ~location.ok THEN Fail ELSE
    LET securityId == ReadBytes(location.rest, 4) IN IF ~securityId.ok THEN Fail ELSE
    LET cumQty == ReadBytes(securityId.rest, 4) IN IF ~cumQty.ok THEN Fail ELSE
    LET orderQty == ReadBytes(cumQty.rest, 4) IN IF ~orderQty.ok THEN Fail ELSE
    LET minQty == ReadBytes(orderQty.rest, 4) IN IF ~minQty.ok THEN Fail ELSE
    LET displayQty == ReadBytes(minQty.rest, 4) IN IF ~displayQty.ok THEN Fail ELSE
    LET expireDate == ReadBytes(displayQty.rest, 2) IN IF ~expireDate.ok THEN Fail ELSE
    LET ordTypeOptional == ReadBytes(expireDate.rest, 1) IN IF ~ordTypeOptional.ok THEN Fail ELSE
    LET side == ReadBytes(ordTypeOptional.rest, 1) IN IF ~side.ok THEN Fail ELSE
    LET timeInForce == ReadBytes(side.rest, 1) IN IF ~timeInForce.ok THEN Fail ELSE
    LET manualOrderIndicator == ReadBytes(timeInForce.rest, 1) IN IF ~manualOrderIndicator.ok THEN Fail ELSE
    LET possRetransFlag == ReadBytes(manualOrderIndicator.rest, 1) IN IF ~possRetransFlag.ok THEN Fail ELSE
    LET crossTypeOptional == ReadBytes(possRetransFlag.rest, 1) IN IF ~crossTypeOptional.ok THEN Fail ELSE
    LET execInst == ReadBytes(crossTypeOptional.rest, 1) IN IF ~execInst.ok THEN Fail ELSE
    LET executionMode == ReadBytes(execInst.rest, 1) IN IF ~executionMode.ok THEN Fail ELSE
    LET liquidityFlag == ReadBytes(executionMode.rest, 1) IN IF ~liquidityFlag.ok THEN Fail ELSE
    LET managedOrder == ReadBytes(liquidityFlag.rest, 1) IN IF ~managedOrder.ok THEN Fail ELSE
    LET shortSaleType == ReadBytes(managedOrder.rest, 1) IN IF ~shortSaleType.ok THEN Fail ELSE
    LET discretionPrice == ReadBytes(shortSaleType.rest, 8) IN IF ~discretionPrice.ok THEN Fail ELSE
    LET reservationPrice == ReadBytes(discretionPrice.rest, 8) IN IF ~reservationPrice.ok THEN Fail ELSE
    LET priorityIndicator == ReadBytes(reservationPrice.rest, 1) IN IF ~priorityIndicator.ok THEN Fail ELSE
    Ok([ seqNum                |-> seqNum.value,
         uuid                  |-> uuid.value,
         execId                |-> execId.value,
         senderId              |-> senderId.value,
         clordid               |-> clordid.value,
         partyDetailsListReqId |-> partyDetailsListReqId.value,
         orderId               |-> orderId.value,
         price                 |-> price.value,
         stopPx                |-> stopPx.value,
         transactTime          |-> transactTime.value,
         sendingTimeEpoch      |-> sendingTimeEpoch.value,
         orderRequestId        |-> orderRequestId.value,
         crossIdOptional       |-> crossIdOptional.value,
         hostCrossId           |-> hostCrossId.value,
         location              |-> location.value,
         securityId            |-> securityId.value,
         cumQty                |-> cumQty.value,
         orderQty              |-> orderQty.value,
         minQty                |-> minQty.value,
         displayQty            |-> displayQty.value,
         expireDate            |-> expireDate.value,
         ordTypeOptional       |-> ordTypeOptional.value,
         side                  |-> side.value,
         timeInForce           |-> timeInForce.value,
         manualOrderIndicator  |-> manualOrderIndicator.value,
         possRetransFlag       |-> possRetransFlag.value,
         crossTypeOptional     |-> crossTypeOptional.value,
         execInst              |-> execInst.value,
         executionMode         |-> executionMode.value,
         liquidityFlag         |-> liquidityFlag.value,
         managedOrder          |-> managedOrder.value,
         shortSaleType         |-> shortSaleType.value,
         discretionPrice       |-> discretionPrice.value,
         reservationPrice      |-> reservationPrice.value,
         priorityIndicator     |-> priorityIndicator.value ], priorityIndicator.rest)

ZeroExecutionReportElimination ==
    [ seqNum                |-> [i \in 1 .. 4 |-> 0],
      uuid                  |-> [i \in 1 .. 8 |-> 0],
      execId                |-> [i \in 1 .. 40 |-> 0],
      senderId              |-> [i \in 1 .. 20 |-> 0],
      clordid               |-> [i \in 1 .. 20 |-> 0],
      partyDetailsListReqId |-> [i \in 1 .. 8 |-> 0],
      orderId               |-> [i \in 1 .. 8 |-> 0],
      price                 |-> [i \in 1 .. 8 |-> 0],
      stopPx                |-> [i \in 1 .. 8 |-> 0],
      transactTime          |-> [i \in 1 .. 8 |-> 0],
      sendingTimeEpoch      |-> [i \in 1 .. 8 |-> 0],
      orderRequestId        |-> [i \in 1 .. 8 |-> 0],
      crossIdOptional       |-> [i \in 1 .. 8 |-> 0],
      hostCrossId           |-> [i \in 1 .. 8 |-> 0],
      location              |-> [i \in 1 .. 5 |-> 0],
      securityId            |-> [i \in 1 .. 4 |-> 0],
      cumQty                |-> [i \in 1 .. 4 |-> 0],
      orderQty              |-> [i \in 1 .. 4 |-> 0],
      minQty                |-> [i \in 1 .. 4 |-> 0],
      displayQty            |-> [i \in 1 .. 4 |-> 0],
      expireDate            |-> [i \in 1 .. 2 |-> 0],
      ordTypeOptional       |-> [i \in 1 .. 1 |-> 0],
      side                  |-> [i \in 1 .. 1 |-> 0],
      timeInForce           |-> [i \in 1 .. 1 |-> 0],
      manualOrderIndicator  |-> [i \in 1 .. 1 |-> 0],
      possRetransFlag       |-> [i \in 1 .. 1 |-> 0],
      crossTypeOptional     |-> [i \in 1 .. 1 |-> 0],
      execInst              |-> [i \in 1 .. 1 |-> 0],
      executionMode         |-> [i \in 1 .. 1 |-> 0],
      liquidityFlag         |-> [i \in 1 .. 1 |-> 0],
      managedOrder          |-> [i \in 1 .. 1 |-> 0],
      shortSaleType         |-> [i \in 1 .. 1 |-> 0],
      discretionPrice       |-> [i \in 1 .. 8 |-> 0],
      reservationPrice      |-> [i \in 1 .. 8 |-> 0],
      priorityIndicator     |-> [i \in 1 .. 1 |-> 0] ]

(* Execution Report Elimination at zero, then each field in turn at the values it is checked at *)
CheckedExecutionReportElimination ==
    { ZeroExecutionReportElimination }
        \cup { [ZeroExecutionReportElimination EXCEPT !.seqNum = one] : one \in Sample(4) }
        \cup { [ZeroExecutionReportElimination EXCEPT !.uuid = one] : one \in Sample(8) }
        \cup { [ZeroExecutionReportElimination EXCEPT !.execId = one] : one \in Sample(40) }
        \cup { [ZeroExecutionReportElimination EXCEPT !.senderId = one] : one \in Sample(20) }
        \cup { [ZeroExecutionReportElimination EXCEPT !.clordid = one] : one \in Sample(20) }
        \cup { [ZeroExecutionReportElimination EXCEPT !.partyDetailsListReqId = one] : one \in Sample(8) }
        \cup { [ZeroExecutionReportElimination EXCEPT !.orderId = one] : one \in Sample(8) }
        \cup { [ZeroExecutionReportElimination EXCEPT !.price = one] : one \in Sample(8) }
        \cup { [ZeroExecutionReportElimination EXCEPT !.stopPx = one] : one \in Sample(8) }
        \cup { [ZeroExecutionReportElimination EXCEPT !.transactTime = one] : one \in Sample(8) }
        \cup { [ZeroExecutionReportElimination EXCEPT !.sendingTimeEpoch = one] : one \in Sample(8) }
        \cup { [ZeroExecutionReportElimination EXCEPT !.orderRequestId = one] : one \in Sample(8) }
        \cup { [ZeroExecutionReportElimination EXCEPT !.crossIdOptional = one] : one \in Sample(8) }
        \cup { [ZeroExecutionReportElimination EXCEPT !.hostCrossId = one] : one \in Sample(8) }
        \cup { [ZeroExecutionReportElimination EXCEPT !.location = one] : one \in Sample(5) }
        \cup { [ZeroExecutionReportElimination EXCEPT !.securityId = one] : one \in Sample(4) }
        \cup { [ZeroExecutionReportElimination EXCEPT !.cumQty = one] : one \in Sample(4) }
        \cup { [ZeroExecutionReportElimination EXCEPT !.orderQty = one] : one \in Sample(4) }
        \cup { [ZeroExecutionReportElimination EXCEPT !.minQty = one] : one \in Sample(4) }
        \cup { [ZeroExecutionReportElimination EXCEPT !.displayQty = one] : one \in Sample(4) }
        \cup { [ZeroExecutionReportElimination EXCEPT !.expireDate = one] : one \in Sample(2) }
        \cup { [ZeroExecutionReportElimination EXCEPT !.ordTypeOptional = one] : one \in Sample(1) }
        \cup { [ZeroExecutionReportElimination EXCEPT !.side = one] : one \in Sample(1) }
        \cup { [ZeroExecutionReportElimination EXCEPT !.timeInForce = one] : one \in Sample(1) }
        \cup { [ZeroExecutionReportElimination EXCEPT !.manualOrderIndicator = one] : one \in Sample(1) }
        \cup { [ZeroExecutionReportElimination EXCEPT !.possRetransFlag = one] : one \in Sample(1) }
        \cup { [ZeroExecutionReportElimination EXCEPT !.crossTypeOptional = one] : one \in Sample(1) }
        \cup { [ZeroExecutionReportElimination EXCEPT !.execInst = one] : one \in Sample(1) }
        \cup { [ZeroExecutionReportElimination EXCEPT !.executionMode = one] : one \in Sample(1) }
        \cup { [ZeroExecutionReportElimination EXCEPT !.liquidityFlag = one] : one \in Sample(1) }
        \cup { [ZeroExecutionReportElimination EXCEPT !.managedOrder = one] : one \in Sample(1) }
        \cup { [ZeroExecutionReportElimination EXCEPT !.shortSaleType = one] : one \in Sample(1) }
        \cup { [ZeroExecutionReportElimination EXCEPT !.discretionPrice = one] : one \in Sample(8) }
        \cup { [ZeroExecutionReportElimination EXCEPT !.reservationPrice = one] : one \in Sample(8) }
        \cup { [ZeroExecutionReportElimination EXCEPT !.priorityIndicator = one] : one \in Sample(1) }

(***************************************************************************)
(* Calculated Ccy Last Qty: 9 bytes                                        *)
(***************************************************************************)

CalculatedCcyLastQty ==
    [ mantissa : Sample(8),
      exponent : Sample(1) ]

EncodeCalculatedCcyLastQty(message) ==
    message.mantissa
        \o message.exponent

DecodeCalculatedCcyLastQty(bytes) ==
    LET mantissa == ReadBytes(bytes, 8) IN IF ~mantissa.ok THEN Fail ELSE
    LET exponent == ReadBytes(mantissa.rest, 1) IN IF ~exponent.ok THEN Fail ELSE
    Ok([ mantissa |-> mantissa.value,
         exponent |-> exponent.value ], exponent.rest)

ZeroCalculatedCcyLastQty ==
    [ mantissa |-> [i \in 1 .. 8 |-> 0],
      exponent |-> [i \in 1 .. 1 |-> 0] ]

(* Calculated Ccy Last Qty at zero, then each field in turn at the values it is checked at *)
CheckedCalculatedCcyLastQty ==
    { ZeroCalculatedCcyLastQty }
        \cup { [ZeroCalculatedCcyLastQty EXCEPT !.mantissa = one] : one \in Sample(8) }
        \cup { [ZeroCalculatedCcyLastQty EXCEPT !.exponent = one] : one \in Sample(1) }

(***************************************************************************)
(* Gross Trade Amt: 9 bytes                                                *)
(***************************************************************************)

GrossTradeAmt ==
    [ mantissa : Sample(8),
      exponent : Sample(1) ]

EncodeGrossTradeAmt(message) ==
    message.mantissa
        \o message.exponent

DecodeGrossTradeAmt(bytes) ==
    LET mantissa == ReadBytes(bytes, 8) IN IF ~mantissa.ok THEN Fail ELSE
    LET exponent == ReadBytes(mantissa.rest, 1) IN IF ~exponent.ok THEN Fail ELSE
    Ok([ mantissa |-> mantissa.value,
         exponent |-> exponent.value ], exponent.rest)

ZeroGrossTradeAmt ==
    [ mantissa |-> [i \in 1 .. 8 |-> 0],
      exponent |-> [i \in 1 .. 1 |-> 0] ]

(* Gross Trade Amt at zero, then each field in turn at the values it is checked at *)
CheckedGrossTradeAmt ==
    { ZeroGrossTradeAmt }
        \cup { [ZeroGrossTradeAmt EXCEPT !.mantissa = one] : one \in Sample(8) }
        \cup { [ZeroGrossTradeAmt EXCEPT !.exponent = one] : one \in Sample(1) }

(***************************************************************************)
(* Fills Group: 15 bytes                                                   *)
(***************************************************************************)

FillsGroup ==
    [ fillPx        : Sample(8),
      fillQty       : Sample(4),
      fillExecId    : Sample(2),
      fillYieldType : Sample(1) ]

EncodeFillsGroup(message) ==
    message.fillPx
        \o message.fillQty
        \o message.fillExecId
        \o message.fillYieldType

DecodeFillsGroup(bytes) ==
    LET fillPx == ReadBytes(bytes, 8) IN IF ~fillPx.ok THEN Fail ELSE
    LET fillQty == ReadBytes(fillPx.rest, 4) IN IF ~fillQty.ok THEN Fail ELSE
    LET fillExecId == ReadBytes(fillQty.rest, 2) IN IF ~fillExecId.ok THEN Fail ELSE
    LET fillYieldType == ReadBytes(fillExecId.rest, 1) IN IF ~fillYieldType.ok THEN Fail ELSE
    Ok([ fillPx        |-> fillPx.value,
         fillQty       |-> fillQty.value,
         fillExecId    |-> fillExecId.value,
         fillYieldType |-> fillYieldType.value ], fillYieldType.rest)

ZeroFillsGroup ==
    [ fillPx        |-> [i \in 1 .. 8 |-> 0],
      fillQty       |-> [i \in 1 .. 4 |-> 0],
      fillExecId    |-> [i \in 1 .. 2 |-> 0],
      fillYieldType |-> [i \in 1 .. 1 |-> 0] ]

(* Fills Group at zero, then each field in turn at the values it is checked at *)
CheckedFillsGroup ==
    { ZeroFillsGroup }
        \cup { [ZeroFillsGroup EXCEPT !.fillPx = one] : one \in Sample(8) }
        \cup { [ZeroFillsGroup EXCEPT !.fillQty = one] : one \in Sample(4) }
        \cup { [ZeroFillsGroup EXCEPT !.fillExecId = one] : one \in Sample(2) }
        \cup { [ZeroFillsGroup EXCEPT !.fillYieldType = one] : one \in Sample(1) }

(* A run of Fills Group, written one after another *)
RECURSIVE EncodeFillsGroupList(_)
EncodeFillsGroupList(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeFillsGroup(Head(messages)) \o EncodeFillsGroupList(Tail(messages))

(* As many Fills Group as the field that counts them says *)
RECURSIVE ReadFillsGroupList(_, _)
ReadFillsGroupList(bytes, count) ==
    IF count = 0
    THEN Ok(<< >>, bytes)
    ELSE LET one == DecodeFillsGroup(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadFillsGroupList(one.rest, count - 1)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Fills Group of each kind, for the lists that carry them *)
OneFillsGroup == { ZeroFillsGroup }

(***************************************************************************)
(* Fills Groups                                                            *)
(***************************************************************************)

FillsGroups ==
    [ blockLength : Sample(2),
      fillsGroup  : SampleLists(OneFillsGroup) ]

EncodeFillsGroups(message) ==
    message.blockLength
        \o EncodeUIntBE(Len(message.fillsGroup), 1)
        \o EncodeFillsGroupList(message.fillsGroup)

DecodeFillsGroups(bytes) ==
    LET blockLength == ReadBytes(bytes, 2) IN IF ~blockLength.ok THEN Fail ELSE
    LET numInGroup == ReadUIntBE(blockLength.rest, 1) IN IF ~numInGroup.ok THEN Fail ELSE
    LET fillsGroup == ReadFillsGroupList(numInGroup.rest, numInGroup.value) IN IF ~fillsGroup.ok THEN Fail ELSE
    Ok([ blockLength |-> blockLength.value,
         fillsGroup  |-> fillsGroup.value ], fillsGroup.rest)

ZeroFillsGroups ==
    [ blockLength |-> [i \in 1 .. 2 |-> 0],
      fillsGroup  |-> << >> ]

(* Fills Groups at zero, then each field in turn at the values it is checked at *)
CheckedFillsGroups ==
    { ZeroFillsGroups }
        \cup { [ZeroFillsGroups EXCEPT !.blockLength = one] : one \in Sample(2) }
        \cup { [ZeroFillsGroups EXCEPT !.fillsGroup = one] : one \in SampleLists(OneFillsGroup) }

(***************************************************************************)
(* Contra Gross Trade Amt: 9 bytes                                         *)
(***************************************************************************)

ContraGrossTradeAmt ==
    [ mantissa : Sample(8),
      exponent : Sample(1) ]

EncodeContraGrossTradeAmt(message) ==
    message.mantissa
        \o message.exponent

DecodeContraGrossTradeAmt(bytes) ==
    LET mantissa == ReadBytes(bytes, 8) IN IF ~mantissa.ok THEN Fail ELSE
    LET exponent == ReadBytes(mantissa.rest, 1) IN IF ~exponent.ok THEN Fail ELSE
    Ok([ mantissa |-> mantissa.value,
         exponent |-> exponent.value ], exponent.rest)

ZeroContraGrossTradeAmt ==
    [ mantissa |-> [i \in 1 .. 8 |-> 0],
      exponent |-> [i \in 1 .. 1 |-> 0] ]

(* Contra Gross Trade Amt at zero, then each field in turn at the values it is checked at *)
CheckedContraGrossTradeAmt ==
    { ZeroContraGrossTradeAmt }
        \cup { [ZeroContraGrossTradeAmt EXCEPT !.mantissa = one] : one \in Sample(8) }
        \cup { [ZeroContraGrossTradeAmt EXCEPT !.exponent = one] : one \in Sample(1) }

(***************************************************************************)
(* Contra Calculated Ccy Last Qty: 9 bytes                                 *)
(***************************************************************************)

ContraCalculatedCcyLastQty ==
    [ mantissa : Sample(8),
      exponent : Sample(1) ]

EncodeContraCalculatedCcyLastQty(message) ==
    message.mantissa
        \o message.exponent

DecodeContraCalculatedCcyLastQty(bytes) ==
    LET mantissa == ReadBytes(bytes, 8) IN IF ~mantissa.ok THEN Fail ELSE
    LET exponent == ReadBytes(mantissa.rest, 1) IN IF ~exponent.ok THEN Fail ELSE
    Ok([ mantissa |-> mantissa.value,
         exponent |-> exponent.value ], exponent.rest)

ZeroContraCalculatedCcyLastQty ==
    [ mantissa |-> [i \in 1 .. 8 |-> 0],
      exponent |-> [i \in 1 .. 1 |-> 0] ]

(* Contra Calculated Ccy Last Qty at zero, then each field in turn at the values it is checked at *)
CheckedContraCalculatedCcyLastQty ==
    { ZeroContraCalculatedCcyLastQty }
        \cup { [ZeroContraCalculatedCcyLastQty EXCEPT !.mantissa = one] : one \in Sample(8) }
        \cup { [ZeroContraCalculatedCcyLastQty EXCEPT !.exponent = one] : one \in Sample(1) }

(***************************************************************************)
(* Outright Order Events Group: 41 bytes                                   *)
(***************************************************************************)

OutrightOrderEventsGroup ==
    [ orderEventPx               : Sample(8),
      orderEventText             : Sample(5),
      orderEventExecId           : Sample(4),
      orderEventQty              : Sample(4),
      orderEventType             : Sample(1),
      orderEventReason           : Sample(1),
      contraGrossTradeAmt        : ContraGrossTradeAmt,
      contraCalculatedCcyLastQty : ContraCalculatedCcyLastQty ]

EncodeOutrightOrderEventsGroup(message) ==
    message.orderEventPx
        \o message.orderEventText
        \o message.orderEventExecId
        \o message.orderEventQty
        \o message.orderEventType
        \o message.orderEventReason
        \o EncodeContraGrossTradeAmt(message.contraGrossTradeAmt)
        \o EncodeContraCalculatedCcyLastQty(message.contraCalculatedCcyLastQty)

DecodeOutrightOrderEventsGroup(bytes) ==
    LET orderEventPx == ReadBytes(bytes, 8) IN IF ~orderEventPx.ok THEN Fail ELSE
    LET orderEventText == ReadBytes(orderEventPx.rest, 5) IN IF ~orderEventText.ok THEN Fail ELSE
    LET orderEventExecId == ReadBytes(orderEventText.rest, 4) IN IF ~orderEventExecId.ok THEN Fail ELSE
    LET orderEventQty == ReadBytes(orderEventExecId.rest, 4) IN IF ~orderEventQty.ok THEN Fail ELSE
    LET orderEventType == ReadBytes(orderEventQty.rest, 1) IN IF ~orderEventType.ok THEN Fail ELSE
    LET orderEventReason == ReadBytes(orderEventType.rest, 1) IN IF ~orderEventReason.ok THEN Fail ELSE
    LET contraGrossTradeAmt == DecodeContraGrossTradeAmt(orderEventReason.rest) IN IF ~contraGrossTradeAmt.ok THEN Fail ELSE
    LET contraCalculatedCcyLastQty == DecodeContraCalculatedCcyLastQty(contraGrossTradeAmt.rest) IN IF ~contraCalculatedCcyLastQty.ok THEN Fail ELSE
    Ok([ orderEventPx               |-> orderEventPx.value,
         orderEventText             |-> orderEventText.value,
         orderEventExecId           |-> orderEventExecId.value,
         orderEventQty              |-> orderEventQty.value,
         orderEventType             |-> orderEventType.value,
         orderEventReason           |-> orderEventReason.value,
         contraGrossTradeAmt        |-> contraGrossTradeAmt.value,
         contraCalculatedCcyLastQty |-> contraCalculatedCcyLastQty.value ], contraCalculatedCcyLastQty.rest)

ZeroOutrightOrderEventsGroup ==
    [ orderEventPx               |-> [i \in 1 .. 8 |-> 0],
      orderEventText             |-> [i \in 1 .. 5 |-> 0],
      orderEventExecId           |-> [i \in 1 .. 4 |-> 0],
      orderEventQty              |-> [i \in 1 .. 4 |-> 0],
      orderEventType             |-> [i \in 1 .. 1 |-> 0],
      orderEventReason           |-> [i \in 1 .. 1 |-> 0],
      contraGrossTradeAmt        |-> ZeroContraGrossTradeAmt,
      contraCalculatedCcyLastQty |-> ZeroContraCalculatedCcyLastQty ]

(* Outright Order Events Group at zero, then each field in turn at the values it is checked at *)
CheckedOutrightOrderEventsGroup ==
    { ZeroOutrightOrderEventsGroup }
        \cup { [ZeroOutrightOrderEventsGroup EXCEPT !.orderEventPx = one] : one \in Sample(8) }
        \cup { [ZeroOutrightOrderEventsGroup EXCEPT !.orderEventText = one] : one \in Sample(5) }
        \cup { [ZeroOutrightOrderEventsGroup EXCEPT !.orderEventExecId = one] : one \in Sample(4) }
        \cup { [ZeroOutrightOrderEventsGroup EXCEPT !.orderEventQty = one] : one \in Sample(4) }
        \cup { [ZeroOutrightOrderEventsGroup EXCEPT !.orderEventType = one] : one \in Sample(1) }
        \cup { [ZeroOutrightOrderEventsGroup EXCEPT !.orderEventReason = one] : one \in Sample(1) }
        \cup { [ZeroOutrightOrderEventsGroup EXCEPT !.contraGrossTradeAmt = one] : one \in CheckedContraGrossTradeAmt }
        \cup { [ZeroOutrightOrderEventsGroup EXCEPT !.contraCalculatedCcyLastQty = one] : one \in CheckedContraCalculatedCcyLastQty }

(* A run of Outright Order Events Group, written one after another *)
RECURSIVE EncodeOutrightOrderEventsGroupList(_)
EncodeOutrightOrderEventsGroupList(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeOutrightOrderEventsGroup(Head(messages)) \o EncodeOutrightOrderEventsGroupList(Tail(messages))

(* As many Outright Order Events Group as the field that counts them says *)
RECURSIVE ReadOutrightOrderEventsGroupList(_, _)
ReadOutrightOrderEventsGroupList(bytes, count) ==
    IF count = 0
    THEN Ok(<< >>, bytes)
    ELSE LET one == DecodeOutrightOrderEventsGroup(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadOutrightOrderEventsGroupList(one.rest, count - 1)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Outright Order Events Group of each kind, for the lists that carry them *)
OneOutrightOrderEventsGroup == { ZeroOutrightOrderEventsGroup }

(***************************************************************************)
(* Outright Order Events Groups                                            *)
(***************************************************************************)

OutrightOrderEventsGroups ==
    [ blockLength              : Sample(2),
      outrightOrderEventsGroup : SampleLists(OneOutrightOrderEventsGroup) ]

EncodeOutrightOrderEventsGroups(message) ==
    message.blockLength
        \o EncodeUIntBE(Len(message.outrightOrderEventsGroup), 1)
        \o EncodeOutrightOrderEventsGroupList(message.outrightOrderEventsGroup)

DecodeOutrightOrderEventsGroups(bytes) ==
    LET blockLength == ReadBytes(bytes, 2) IN IF ~blockLength.ok THEN Fail ELSE
    LET numInGroup == ReadUIntBE(blockLength.rest, 1) IN IF ~numInGroup.ok THEN Fail ELSE
    LET outrightOrderEventsGroup == ReadOutrightOrderEventsGroupList(numInGroup.rest, numInGroup.value) IN IF ~outrightOrderEventsGroup.ok THEN Fail ELSE
    Ok([ blockLength              |-> blockLength.value,
         outrightOrderEventsGroup |-> outrightOrderEventsGroup.value ], outrightOrderEventsGroup.rest)

ZeroOutrightOrderEventsGroups ==
    [ blockLength              |-> [i \in 1 .. 2 |-> 0],
      outrightOrderEventsGroup |-> << >> ]

(* Outright Order Events Groups at zero, then each field in turn at the values it is checked at *)
CheckedOutrightOrderEventsGroups ==
    { ZeroOutrightOrderEventsGroups }
        \cup { [ZeroOutrightOrderEventsGroups EXCEPT !.blockLength = one] : one \in Sample(2) }
        \cup { [ZeroOutrightOrderEventsGroups EXCEPT !.outrightOrderEventsGroup = one] : one \in SampleLists(OneOutrightOrderEventsGroup) }

(***************************************************************************)
(* Execution Report Trade Outright                                         *)
(***************************************************************************)

ExecutionReportTradeOutright ==
    [ seqNum                    : Sample(4),
      uuid                      : Sample(8),
      execId                    : Sample(40),
      senderId                  : Sample(20),
      clordid                   : Sample(20),
      partyDetailsListReqId     : Sample(8),
      lastPx                    : Sample(8),
      orderId                   : Sample(8),
      price                     : Sample(8),
      stopPx                    : Sample(8),
      transactTime              : Sample(8),
      sendingTimeEpoch          : Sample(8),
      orderRequestId            : Sample(8),
      secExecId                 : Sample(8),
      crossIdOptional           : Sample(8),
      hostCrossId               : Sample(8),
      location                  : Sample(5),
      securityId                : Sample(4),
      orderQty                  : Sample(4),
      lastQty                   : Sample(4),
      cumQty                    : Sample(4),
      mdTradeEntryId            : Sample(4),
      sideTradeId               : Sample(4),
      tradeLinkId               : Sample(4),
      leaves                    : Sample(4),
      tradeDate                 : Sample(2),
      expireDate                : Sample(2),
      ordStatusTrd              : Sample(1),
      ordTypeOptional           : Sample(1),
      side                      : Sample(1),
      timeInForce               : Sample(1),
      manualOrderIndicator      : Sample(1),
      possRetransFlag           : Sample(1),
      aggressorIndicator        : Sample(1),
      crossTypeOptional         : Sample(1),
      execInst                  : Sample(1),
      executionMode             : Sample(1),
      liquidityFlag             : Sample(1),
      managedOrder              : Sample(1),
      shortSaleType             : Sample(1),
      ownership                 : Sample(1),
      discretionPrice           : Sample(8),
      trdType                   : Sample(2),
      execRestatementReason     : Sample(1),
      settlDate                 : Sample(2),
      maturityDate              : Sample(2),
      calculatedCcyLastQty      : CalculatedCcyLastQty,
      grossTradeAmt             : GrossTradeAmt,
      benchmarkPrice            : Sample(8),
      reservationPrice          : Sample(8),
      priorityIndicator         : Sample(1),
      displayLimitPrice         : Sample(8),
      fillsGroups               : FillsGroups,
      outrightOrderEventsGroups : OutrightOrderEventsGroups ]

EncodeExecutionReportTradeOutright(message) ==
    message.seqNum
        \o message.uuid
        \o message.execId
        \o message.senderId
        \o message.clordid
        \o message.partyDetailsListReqId
        \o message.lastPx
        \o message.orderId
        \o message.price
        \o message.stopPx
        \o message.transactTime
        \o message.sendingTimeEpoch
        \o message.orderRequestId
        \o message.secExecId
        \o message.crossIdOptional
        \o message.hostCrossId
        \o message.location
        \o message.securityId
        \o message.orderQty
        \o message.lastQty
        \o message.cumQty
        \o message.mdTradeEntryId
        \o message.sideTradeId
        \o message.tradeLinkId
        \o message.leaves
        \o message.tradeDate
        \o message.expireDate
        \o message.ordStatusTrd
        \o message.ordTypeOptional
        \o message.side
        \o message.timeInForce
        \o message.manualOrderIndicator
        \o message.possRetransFlag
        \o message.aggressorIndicator
        \o message.crossTypeOptional
        \o message.execInst
        \o message.executionMode
        \o message.liquidityFlag
        \o message.managedOrder
        \o message.shortSaleType
        \o message.ownership
        \o message.discretionPrice
        \o message.trdType
        \o message.execRestatementReason
        \o message.settlDate
        \o message.maturityDate
        \o EncodeCalculatedCcyLastQty(message.calculatedCcyLastQty)
        \o EncodeGrossTradeAmt(message.grossTradeAmt)
        \o message.benchmarkPrice
        \o message.reservationPrice
        \o message.priorityIndicator
        \o message.displayLimitPrice
        \o EncodeFillsGroups(message.fillsGroups)
        \o EncodeOutrightOrderEventsGroups(message.outrightOrderEventsGroups)

DecodeExecutionReportTradeOutright(bytes) ==
    LET seqNum == ReadBytes(bytes, 4) IN IF ~seqNum.ok THEN Fail ELSE
    LET uuid == ReadBytes(seqNum.rest, 8) IN IF ~uuid.ok THEN Fail ELSE
    LET execId == ReadBytes(uuid.rest, 40) IN IF ~execId.ok THEN Fail ELSE
    LET senderId == ReadBytes(execId.rest, 20) IN IF ~senderId.ok THEN Fail ELSE
    LET clordid == ReadBytes(senderId.rest, 20) IN IF ~clordid.ok THEN Fail ELSE
    LET partyDetailsListReqId == ReadBytes(clordid.rest, 8) IN IF ~partyDetailsListReqId.ok THEN Fail ELSE
    LET lastPx == ReadBytes(partyDetailsListReqId.rest, 8) IN IF ~lastPx.ok THEN Fail ELSE
    LET orderId == ReadBytes(lastPx.rest, 8) IN IF ~orderId.ok THEN Fail ELSE
    LET price == ReadBytes(orderId.rest, 8) IN IF ~price.ok THEN Fail ELSE
    LET stopPx == ReadBytes(price.rest, 8) IN IF ~stopPx.ok THEN Fail ELSE
    LET transactTime == ReadBytes(stopPx.rest, 8) IN IF ~transactTime.ok THEN Fail ELSE
    LET sendingTimeEpoch == ReadBytes(transactTime.rest, 8) IN IF ~sendingTimeEpoch.ok THEN Fail ELSE
    LET orderRequestId == ReadBytes(sendingTimeEpoch.rest, 8) IN IF ~orderRequestId.ok THEN Fail ELSE
    LET secExecId == ReadBytes(orderRequestId.rest, 8) IN IF ~secExecId.ok THEN Fail ELSE
    LET crossIdOptional == ReadBytes(secExecId.rest, 8) IN IF ~crossIdOptional.ok THEN Fail ELSE
    LET hostCrossId == ReadBytes(crossIdOptional.rest, 8) IN IF ~hostCrossId.ok THEN Fail ELSE
    LET location == ReadBytes(hostCrossId.rest, 5) IN IF ~location.ok THEN Fail ELSE
    LET securityId == ReadBytes(location.rest, 4) IN IF ~securityId.ok THEN Fail ELSE
    LET orderQty == ReadBytes(securityId.rest, 4) IN IF ~orderQty.ok THEN Fail ELSE
    LET lastQty == ReadBytes(orderQty.rest, 4) IN IF ~lastQty.ok THEN Fail ELSE
    LET cumQty == ReadBytes(lastQty.rest, 4) IN IF ~cumQty.ok THEN Fail ELSE
    LET mdTradeEntryId == ReadBytes(cumQty.rest, 4) IN IF ~mdTradeEntryId.ok THEN Fail ELSE
    LET sideTradeId == ReadBytes(mdTradeEntryId.rest, 4) IN IF ~sideTradeId.ok THEN Fail ELSE
    LET tradeLinkId == ReadBytes(sideTradeId.rest, 4) IN IF ~tradeLinkId.ok THEN Fail ELSE
    LET leaves == ReadBytes(tradeLinkId.rest, 4) IN IF ~leaves.ok THEN Fail ELSE
    LET tradeDate == ReadBytes(leaves.rest, 2) IN IF ~tradeDate.ok THEN Fail ELSE
    LET expireDate == ReadBytes(tradeDate.rest, 2) IN IF ~expireDate.ok THEN Fail ELSE
    LET ordStatusTrd == ReadBytes(expireDate.rest, 1) IN IF ~ordStatusTrd.ok THEN Fail ELSE
    LET ordTypeOptional == ReadBytes(ordStatusTrd.rest, 1) IN IF ~ordTypeOptional.ok THEN Fail ELSE
    LET side == ReadBytes(ordTypeOptional.rest, 1) IN IF ~side.ok THEN Fail ELSE
    LET timeInForce == ReadBytes(side.rest, 1) IN IF ~timeInForce.ok THEN Fail ELSE
    LET manualOrderIndicator == ReadBytes(timeInForce.rest, 1) IN IF ~manualOrderIndicator.ok THEN Fail ELSE
    LET possRetransFlag == ReadBytes(manualOrderIndicator.rest, 1) IN IF ~possRetransFlag.ok THEN Fail ELSE
    LET aggressorIndicator == ReadBytes(possRetransFlag.rest, 1) IN IF ~aggressorIndicator.ok THEN Fail ELSE
    LET crossTypeOptional == ReadBytes(aggressorIndicator.rest, 1) IN IF ~crossTypeOptional.ok THEN Fail ELSE
    LET execInst == ReadBytes(crossTypeOptional.rest, 1) IN IF ~execInst.ok THEN Fail ELSE
    LET executionMode == ReadBytes(execInst.rest, 1) IN IF ~executionMode.ok THEN Fail ELSE
    LET liquidityFlag == ReadBytes(executionMode.rest, 1) IN IF ~liquidityFlag.ok THEN Fail ELSE
    LET managedOrder == ReadBytes(liquidityFlag.rest, 1) IN IF ~managedOrder.ok THEN Fail ELSE
    LET shortSaleType == ReadBytes(managedOrder.rest, 1) IN IF ~shortSaleType.ok THEN Fail ELSE
    LET ownership == ReadBytes(shortSaleType.rest, 1) IN IF ~ownership.ok THEN Fail ELSE
    LET discretionPrice == ReadBytes(ownership.rest, 8) IN IF ~discretionPrice.ok THEN Fail ELSE
    LET trdType == ReadBytes(discretionPrice.rest, 2) IN IF ~trdType.ok THEN Fail ELSE
    LET execRestatementReason == ReadBytes(trdType.rest, 1) IN IF ~execRestatementReason.ok THEN Fail ELSE
    LET settlDate == ReadBytes(execRestatementReason.rest, 2) IN IF ~settlDate.ok THEN Fail ELSE
    LET maturityDate == ReadBytes(settlDate.rest, 2) IN IF ~maturityDate.ok THEN Fail ELSE
    LET calculatedCcyLastQty == DecodeCalculatedCcyLastQty(maturityDate.rest) IN IF ~calculatedCcyLastQty.ok THEN Fail ELSE
    LET grossTradeAmt == DecodeGrossTradeAmt(calculatedCcyLastQty.rest) IN IF ~grossTradeAmt.ok THEN Fail ELSE
    LET benchmarkPrice == ReadBytes(grossTradeAmt.rest, 8) IN IF ~benchmarkPrice.ok THEN Fail ELSE
    LET reservationPrice == ReadBytes(benchmarkPrice.rest, 8) IN IF ~reservationPrice.ok THEN Fail ELSE
    LET priorityIndicator == ReadBytes(reservationPrice.rest, 1) IN IF ~priorityIndicator.ok THEN Fail ELSE
    LET displayLimitPrice == ReadBytes(priorityIndicator.rest, 8) IN IF ~displayLimitPrice.ok THEN Fail ELSE
    LET fillsGroups == DecodeFillsGroups(displayLimitPrice.rest) IN IF ~fillsGroups.ok THEN Fail ELSE
    LET outrightOrderEventsGroups == DecodeOutrightOrderEventsGroups(fillsGroups.rest) IN IF ~outrightOrderEventsGroups.ok THEN Fail ELSE
    Ok([ seqNum                    |-> seqNum.value,
         uuid                      |-> uuid.value,
         execId                    |-> execId.value,
         senderId                  |-> senderId.value,
         clordid                   |-> clordid.value,
         partyDetailsListReqId     |-> partyDetailsListReqId.value,
         lastPx                    |-> lastPx.value,
         orderId                   |-> orderId.value,
         price                     |-> price.value,
         stopPx                    |-> stopPx.value,
         transactTime              |-> transactTime.value,
         sendingTimeEpoch          |-> sendingTimeEpoch.value,
         orderRequestId            |-> orderRequestId.value,
         secExecId                 |-> secExecId.value,
         crossIdOptional           |-> crossIdOptional.value,
         hostCrossId               |-> hostCrossId.value,
         location                  |-> location.value,
         securityId                |-> securityId.value,
         orderQty                  |-> orderQty.value,
         lastQty                   |-> lastQty.value,
         cumQty                    |-> cumQty.value,
         mdTradeEntryId            |-> mdTradeEntryId.value,
         sideTradeId               |-> sideTradeId.value,
         tradeLinkId               |-> tradeLinkId.value,
         leaves                    |-> leaves.value,
         tradeDate                 |-> tradeDate.value,
         expireDate                |-> expireDate.value,
         ordStatusTrd              |-> ordStatusTrd.value,
         ordTypeOptional           |-> ordTypeOptional.value,
         side                      |-> side.value,
         timeInForce               |-> timeInForce.value,
         manualOrderIndicator      |-> manualOrderIndicator.value,
         possRetransFlag           |-> possRetransFlag.value,
         aggressorIndicator        |-> aggressorIndicator.value,
         crossTypeOptional         |-> crossTypeOptional.value,
         execInst                  |-> execInst.value,
         executionMode             |-> executionMode.value,
         liquidityFlag             |-> liquidityFlag.value,
         managedOrder              |-> managedOrder.value,
         shortSaleType             |-> shortSaleType.value,
         ownership                 |-> ownership.value,
         discretionPrice           |-> discretionPrice.value,
         trdType                   |-> trdType.value,
         execRestatementReason     |-> execRestatementReason.value,
         settlDate                 |-> settlDate.value,
         maturityDate              |-> maturityDate.value,
         calculatedCcyLastQty      |-> calculatedCcyLastQty.value,
         grossTradeAmt             |-> grossTradeAmt.value,
         benchmarkPrice            |-> benchmarkPrice.value,
         reservationPrice          |-> reservationPrice.value,
         priorityIndicator         |-> priorityIndicator.value,
         displayLimitPrice         |-> displayLimitPrice.value,
         fillsGroups               |-> fillsGroups.value,
         outrightOrderEventsGroups |-> outrightOrderEventsGroups.value ], outrightOrderEventsGroups.rest)

ZeroExecutionReportTradeOutright ==
    [ seqNum                    |-> [i \in 1 .. 4 |-> 0],
      uuid                      |-> [i \in 1 .. 8 |-> 0],
      execId                    |-> [i \in 1 .. 40 |-> 0],
      senderId                  |-> [i \in 1 .. 20 |-> 0],
      clordid                   |-> [i \in 1 .. 20 |-> 0],
      partyDetailsListReqId     |-> [i \in 1 .. 8 |-> 0],
      lastPx                    |-> [i \in 1 .. 8 |-> 0],
      orderId                   |-> [i \in 1 .. 8 |-> 0],
      price                     |-> [i \in 1 .. 8 |-> 0],
      stopPx                    |-> [i \in 1 .. 8 |-> 0],
      transactTime              |-> [i \in 1 .. 8 |-> 0],
      sendingTimeEpoch          |-> [i \in 1 .. 8 |-> 0],
      orderRequestId            |-> [i \in 1 .. 8 |-> 0],
      secExecId                 |-> [i \in 1 .. 8 |-> 0],
      crossIdOptional           |-> [i \in 1 .. 8 |-> 0],
      hostCrossId               |-> [i \in 1 .. 8 |-> 0],
      location                  |-> [i \in 1 .. 5 |-> 0],
      securityId                |-> [i \in 1 .. 4 |-> 0],
      orderQty                  |-> [i \in 1 .. 4 |-> 0],
      lastQty                   |-> [i \in 1 .. 4 |-> 0],
      cumQty                    |-> [i \in 1 .. 4 |-> 0],
      mdTradeEntryId            |-> [i \in 1 .. 4 |-> 0],
      sideTradeId               |-> [i \in 1 .. 4 |-> 0],
      tradeLinkId               |-> [i \in 1 .. 4 |-> 0],
      leaves                    |-> [i \in 1 .. 4 |-> 0],
      tradeDate                 |-> [i \in 1 .. 2 |-> 0],
      expireDate                |-> [i \in 1 .. 2 |-> 0],
      ordStatusTrd              |-> [i \in 1 .. 1 |-> 0],
      ordTypeOptional           |-> [i \in 1 .. 1 |-> 0],
      side                      |-> [i \in 1 .. 1 |-> 0],
      timeInForce               |-> [i \in 1 .. 1 |-> 0],
      manualOrderIndicator      |-> [i \in 1 .. 1 |-> 0],
      possRetransFlag           |-> [i \in 1 .. 1 |-> 0],
      aggressorIndicator        |-> [i \in 1 .. 1 |-> 0],
      crossTypeOptional         |-> [i \in 1 .. 1 |-> 0],
      execInst                  |-> [i \in 1 .. 1 |-> 0],
      executionMode             |-> [i \in 1 .. 1 |-> 0],
      liquidityFlag             |-> [i \in 1 .. 1 |-> 0],
      managedOrder              |-> [i \in 1 .. 1 |-> 0],
      shortSaleType             |-> [i \in 1 .. 1 |-> 0],
      ownership                 |-> [i \in 1 .. 1 |-> 0],
      discretionPrice           |-> [i \in 1 .. 8 |-> 0],
      trdType                   |-> [i \in 1 .. 2 |-> 0],
      execRestatementReason     |-> [i \in 1 .. 1 |-> 0],
      settlDate                 |-> [i \in 1 .. 2 |-> 0],
      maturityDate              |-> [i \in 1 .. 2 |-> 0],
      calculatedCcyLastQty      |-> ZeroCalculatedCcyLastQty,
      grossTradeAmt             |-> ZeroGrossTradeAmt,
      benchmarkPrice            |-> [i \in 1 .. 8 |-> 0],
      reservationPrice          |-> [i \in 1 .. 8 |-> 0],
      priorityIndicator         |-> [i \in 1 .. 1 |-> 0],
      displayLimitPrice         |-> [i \in 1 .. 8 |-> 0],
      fillsGroups               |-> ZeroFillsGroups,
      outrightOrderEventsGroups |-> ZeroOutrightOrderEventsGroups ]

(* Execution Report Trade Outright at zero, then each field in turn at the values it is checked at *)
CheckedExecutionReportTradeOutright ==
    { ZeroExecutionReportTradeOutright }
        \cup { [ZeroExecutionReportTradeOutright EXCEPT !.seqNum = one] : one \in Sample(4) }
        \cup { [ZeroExecutionReportTradeOutright EXCEPT !.uuid = one] : one \in Sample(8) }
        \cup { [ZeroExecutionReportTradeOutright EXCEPT !.execId = one] : one \in Sample(40) }
        \cup { [ZeroExecutionReportTradeOutright EXCEPT !.senderId = one] : one \in Sample(20) }
        \cup { [ZeroExecutionReportTradeOutright EXCEPT !.clordid = one] : one \in Sample(20) }
        \cup { [ZeroExecutionReportTradeOutright EXCEPT !.partyDetailsListReqId = one] : one \in Sample(8) }
        \cup { [ZeroExecutionReportTradeOutright EXCEPT !.lastPx = one] : one \in Sample(8) }
        \cup { [ZeroExecutionReportTradeOutright EXCEPT !.orderId = one] : one \in Sample(8) }
        \cup { [ZeroExecutionReportTradeOutright EXCEPT !.price = one] : one \in Sample(8) }
        \cup { [ZeroExecutionReportTradeOutright EXCEPT !.stopPx = one] : one \in Sample(8) }
        \cup { [ZeroExecutionReportTradeOutright EXCEPT !.transactTime = one] : one \in Sample(8) }
        \cup { [ZeroExecutionReportTradeOutright EXCEPT !.sendingTimeEpoch = one] : one \in Sample(8) }
        \cup { [ZeroExecutionReportTradeOutright EXCEPT !.orderRequestId = one] : one \in Sample(8) }
        \cup { [ZeroExecutionReportTradeOutright EXCEPT !.secExecId = one] : one \in Sample(8) }
        \cup { [ZeroExecutionReportTradeOutright EXCEPT !.crossIdOptional = one] : one \in Sample(8) }
        \cup { [ZeroExecutionReportTradeOutright EXCEPT !.hostCrossId = one] : one \in Sample(8) }
        \cup { [ZeroExecutionReportTradeOutright EXCEPT !.location = one] : one \in Sample(5) }
        \cup { [ZeroExecutionReportTradeOutright EXCEPT !.securityId = one] : one \in Sample(4) }
        \cup { [ZeroExecutionReportTradeOutright EXCEPT !.orderQty = one] : one \in Sample(4) }
        \cup { [ZeroExecutionReportTradeOutright EXCEPT !.lastQty = one] : one \in Sample(4) }
        \cup { [ZeroExecutionReportTradeOutright EXCEPT !.cumQty = one] : one \in Sample(4) }
        \cup { [ZeroExecutionReportTradeOutright EXCEPT !.mdTradeEntryId = one] : one \in Sample(4) }
        \cup { [ZeroExecutionReportTradeOutright EXCEPT !.sideTradeId = one] : one \in Sample(4) }
        \cup { [ZeroExecutionReportTradeOutright EXCEPT !.tradeLinkId = one] : one \in Sample(4) }
        \cup { [ZeroExecutionReportTradeOutright EXCEPT !.leaves = one] : one \in Sample(4) }
        \cup { [ZeroExecutionReportTradeOutright EXCEPT !.tradeDate = one] : one \in Sample(2) }
        \cup { [ZeroExecutionReportTradeOutright EXCEPT !.expireDate = one] : one \in Sample(2) }
        \cup { [ZeroExecutionReportTradeOutright EXCEPT !.ordStatusTrd = one] : one \in Sample(1) }
        \cup { [ZeroExecutionReportTradeOutright EXCEPT !.ordTypeOptional = one] : one \in Sample(1) }
        \cup { [ZeroExecutionReportTradeOutright EXCEPT !.side = one] : one \in Sample(1) }
        \cup { [ZeroExecutionReportTradeOutright EXCEPT !.timeInForce = one] : one \in Sample(1) }
        \cup { [ZeroExecutionReportTradeOutright EXCEPT !.manualOrderIndicator = one] : one \in Sample(1) }
        \cup { [ZeroExecutionReportTradeOutright EXCEPT !.possRetransFlag = one] : one \in Sample(1) }
        \cup { [ZeroExecutionReportTradeOutright EXCEPT !.aggressorIndicator = one] : one \in Sample(1) }
        \cup { [ZeroExecutionReportTradeOutright EXCEPT !.crossTypeOptional = one] : one \in Sample(1) }
        \cup { [ZeroExecutionReportTradeOutright EXCEPT !.execInst = one] : one \in Sample(1) }
        \cup { [ZeroExecutionReportTradeOutright EXCEPT !.executionMode = one] : one \in Sample(1) }
        \cup { [ZeroExecutionReportTradeOutright EXCEPT !.liquidityFlag = one] : one \in Sample(1) }
        \cup { [ZeroExecutionReportTradeOutright EXCEPT !.managedOrder = one] : one \in Sample(1) }
        \cup { [ZeroExecutionReportTradeOutright EXCEPT !.shortSaleType = one] : one \in Sample(1) }
        \cup { [ZeroExecutionReportTradeOutright EXCEPT !.ownership = one] : one \in Sample(1) }
        \cup { [ZeroExecutionReportTradeOutright EXCEPT !.discretionPrice = one] : one \in Sample(8) }
        \cup { [ZeroExecutionReportTradeOutright EXCEPT !.trdType = one] : one \in Sample(2) }
        \cup { [ZeroExecutionReportTradeOutright EXCEPT !.execRestatementReason = one] : one \in Sample(1) }
        \cup { [ZeroExecutionReportTradeOutright EXCEPT !.settlDate = one] : one \in Sample(2) }
        \cup { [ZeroExecutionReportTradeOutright EXCEPT !.maturityDate = one] : one \in Sample(2) }
        \cup { [ZeroExecutionReportTradeOutright EXCEPT !.calculatedCcyLastQty = one] : one \in CheckedCalculatedCcyLastQty }
        \cup { [ZeroExecutionReportTradeOutright EXCEPT !.grossTradeAmt = one] : one \in CheckedGrossTradeAmt }
        \cup { [ZeroExecutionReportTradeOutright EXCEPT !.benchmarkPrice = one] : one \in Sample(8) }
        \cup { [ZeroExecutionReportTradeOutright EXCEPT !.reservationPrice = one] : one \in Sample(8) }
        \cup { [ZeroExecutionReportTradeOutright EXCEPT !.priorityIndicator = one] : one \in Sample(1) }
        \cup { [ZeroExecutionReportTradeOutright EXCEPT !.displayLimitPrice = one] : one \in Sample(8) }
        \cup { [ZeroExecutionReportTradeOutright EXCEPT !.fillsGroups = one] : one \in CheckedFillsGroups }
        \cup { [ZeroExecutionReportTradeOutright EXCEPT !.outrightOrderEventsGroups = one] : one \in CheckedOutrightOrderEventsGroups }

(***************************************************************************)
(* Fills Group: 15 bytes                                                   *)
(***************************************************************************)

FillsGroup2 ==
    [ fillPx        : Sample(8),
      fillQty       : Sample(4),
      fillExecId    : Sample(2),
      fillYieldType : Sample(1) ]

EncodeFillsGroup2(message) ==
    message.fillPx
        \o message.fillQty
        \o message.fillExecId
        \o message.fillYieldType

DecodeFillsGroup2(bytes) ==
    LET fillPx == ReadBytes(bytes, 8) IN IF ~fillPx.ok THEN Fail ELSE
    LET fillQty == ReadBytes(fillPx.rest, 4) IN IF ~fillQty.ok THEN Fail ELSE
    LET fillExecId == ReadBytes(fillQty.rest, 2) IN IF ~fillExecId.ok THEN Fail ELSE
    LET fillYieldType == ReadBytes(fillExecId.rest, 1) IN IF ~fillYieldType.ok THEN Fail ELSE
    Ok([ fillPx        |-> fillPx.value,
         fillQty       |-> fillQty.value,
         fillExecId    |-> fillExecId.value,
         fillYieldType |-> fillYieldType.value ], fillYieldType.rest)

ZeroFillsGroup2 ==
    [ fillPx        |-> [i \in 1 .. 8 |-> 0],
      fillQty       |-> [i \in 1 .. 4 |-> 0],
      fillExecId    |-> [i \in 1 .. 2 |-> 0],
      fillYieldType |-> [i \in 1 .. 1 |-> 0] ]

(* Fills Group at zero, then each field in turn at the values it is checked at *)
CheckedFillsGroup2 ==
    { ZeroFillsGroup2 }
        \cup { [ZeroFillsGroup2 EXCEPT !.fillPx = one] : one \in Sample(8) }
        \cup { [ZeroFillsGroup2 EXCEPT !.fillQty = one] : one \in Sample(4) }
        \cup { [ZeroFillsGroup2 EXCEPT !.fillExecId = one] : one \in Sample(2) }
        \cup { [ZeroFillsGroup2 EXCEPT !.fillYieldType = one] : one \in Sample(1) }

(* A run of Fills Group, written one after another *)
RECURSIVE EncodeFillsGroup2List(_)
EncodeFillsGroup2List(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeFillsGroup2(Head(messages)) \o EncodeFillsGroup2List(Tail(messages))

(* As many Fills Group as the field that counts them says *)
RECURSIVE ReadFillsGroup2List(_, _)
ReadFillsGroup2List(bytes, count) ==
    IF count = 0
    THEN Ok(<< >>, bytes)
    ELSE LET one == DecodeFillsGroup2(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadFillsGroup2List(one.rest, count - 1)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Fills Group of each kind, for the lists that carry them *)
OneFillsGroup2 == { ZeroFillsGroup2 }

(***************************************************************************)
(* Fills Groups                                                            *)
(***************************************************************************)

FillsGroups2 ==
    [ blockLength : Sample(2),
      fillsGroup  : SampleLists(OneFillsGroup2) ]

EncodeFillsGroups2(message) ==
    message.blockLength
        \o EncodeUIntBE(Len(message.fillsGroup), 1)
        \o EncodeFillsGroup2List(message.fillsGroup)

DecodeFillsGroups2(bytes) ==
    LET blockLength == ReadBytes(bytes, 2) IN IF ~blockLength.ok THEN Fail ELSE
    LET numInGroup == ReadUIntBE(blockLength.rest, 1) IN IF ~numInGroup.ok THEN Fail ELSE
    LET fillsGroup == ReadFillsGroup2List(numInGroup.rest, numInGroup.value) IN IF ~fillsGroup.ok THEN Fail ELSE
    Ok([ blockLength |-> blockLength.value,
         fillsGroup  |-> fillsGroup.value ], fillsGroup.rest)

ZeroFillsGroups2 ==
    [ blockLength |-> [i \in 1 .. 2 |-> 0],
      fillsGroup  |-> << >> ]

(* Fills Groups at zero, then each field in turn at the values it is checked at *)
CheckedFillsGroups2 ==
    { ZeroFillsGroups2 }
        \cup { [ZeroFillsGroups2 EXCEPT !.blockLength = one] : one \in Sample(2) }
        \cup { [ZeroFillsGroups2 EXCEPT !.fillsGroup = one] : one \in SampleLists(OneFillsGroup2) }

(***************************************************************************)
(* Trade Legs Group: 29 bytes                                              *)
(***************************************************************************)

TradeLegsGroup ==
    [ legExecId     : Sample(8),
      legLastPx     : Sample(8),
      legSecurityId : Sample(4),
      legTradeId    : Sample(4),
      legLastQty    : Sample(4),
      legSide       : Sample(1) ]

EncodeTradeLegsGroup(message) ==
    message.legExecId
        \o message.legLastPx
        \o message.legSecurityId
        \o message.legTradeId
        \o message.legLastQty
        \o message.legSide

DecodeTradeLegsGroup(bytes) ==
    LET legExecId == ReadBytes(bytes, 8) IN IF ~legExecId.ok THEN Fail ELSE
    LET legLastPx == ReadBytes(legExecId.rest, 8) IN IF ~legLastPx.ok THEN Fail ELSE
    LET legSecurityId == ReadBytes(legLastPx.rest, 4) IN IF ~legSecurityId.ok THEN Fail ELSE
    LET legTradeId == ReadBytes(legSecurityId.rest, 4) IN IF ~legTradeId.ok THEN Fail ELSE
    LET legLastQty == ReadBytes(legTradeId.rest, 4) IN IF ~legLastQty.ok THEN Fail ELSE
    LET legSide == ReadBytes(legLastQty.rest, 1) IN IF ~legSide.ok THEN Fail ELSE
    Ok([ legExecId     |-> legExecId.value,
         legLastPx     |-> legLastPx.value,
         legSecurityId |-> legSecurityId.value,
         legTradeId    |-> legTradeId.value,
         legLastQty    |-> legLastQty.value,
         legSide       |-> legSide.value ], legSide.rest)

ZeroTradeLegsGroup ==
    [ legExecId     |-> [i \in 1 .. 8 |-> 0],
      legLastPx     |-> [i \in 1 .. 8 |-> 0],
      legSecurityId |-> [i \in 1 .. 4 |-> 0],
      legTradeId    |-> [i \in 1 .. 4 |-> 0],
      legLastQty    |-> [i \in 1 .. 4 |-> 0],
      legSide       |-> [i \in 1 .. 1 |-> 0] ]

(* Trade Legs Group at zero, then each field in turn at the values it is checked at *)
CheckedTradeLegsGroup ==
    { ZeroTradeLegsGroup }
        \cup { [ZeroTradeLegsGroup EXCEPT !.legExecId = one] : one \in Sample(8) }
        \cup { [ZeroTradeLegsGroup EXCEPT !.legLastPx = one] : one \in Sample(8) }
        \cup { [ZeroTradeLegsGroup EXCEPT !.legSecurityId = one] : one \in Sample(4) }
        \cup { [ZeroTradeLegsGroup EXCEPT !.legTradeId = one] : one \in Sample(4) }
        \cup { [ZeroTradeLegsGroup EXCEPT !.legLastQty = one] : one \in Sample(4) }
        \cup { [ZeroTradeLegsGroup EXCEPT !.legSide = one] : one \in Sample(1) }

(* A run of Trade Legs Group, written one after another *)
RECURSIVE EncodeTradeLegsGroupList(_)
EncodeTradeLegsGroupList(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeTradeLegsGroup(Head(messages)) \o EncodeTradeLegsGroupList(Tail(messages))

(* As many Trade Legs Group as the field that counts them says *)
RECURSIVE ReadTradeLegsGroupList(_, _)
ReadTradeLegsGroupList(bytes, count) ==
    IF count = 0
    THEN Ok(<< >>, bytes)
    ELSE LET one == DecodeTradeLegsGroup(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadTradeLegsGroupList(one.rest, count - 1)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Trade Legs Group of each kind, for the lists that carry them *)
OneTradeLegsGroup == { ZeroTradeLegsGroup }

(***************************************************************************)
(* Trade Legs Groups                                                       *)
(***************************************************************************)

TradeLegsGroups ==
    [ blockLength    : Sample(2),
      tradeLegsGroup : SampleLists(OneTradeLegsGroup) ]

EncodeTradeLegsGroups(message) ==
    message.blockLength
        \o EncodeUIntBE(Len(message.tradeLegsGroup), 1)
        \o EncodeTradeLegsGroupList(message.tradeLegsGroup)

DecodeTradeLegsGroups(bytes) ==
    LET blockLength == ReadBytes(bytes, 2) IN IF ~blockLength.ok THEN Fail ELSE
    LET numInGroup == ReadUIntBE(blockLength.rest, 1) IN IF ~numInGroup.ok THEN Fail ELSE
    LET tradeLegsGroup == ReadTradeLegsGroupList(numInGroup.rest, numInGroup.value) IN IF ~tradeLegsGroup.ok THEN Fail ELSE
    Ok([ blockLength    |-> blockLength.value,
         tradeLegsGroup |-> tradeLegsGroup.value ], tradeLegsGroup.rest)

ZeroTradeLegsGroups ==
    [ blockLength    |-> [i \in 1 .. 2 |-> 0],
      tradeLegsGroup |-> << >> ]

(* Trade Legs Groups at zero, then each field in turn at the values it is checked at *)
CheckedTradeLegsGroups ==
    { ZeroTradeLegsGroups }
        \cup { [ZeroTradeLegsGroups EXCEPT !.blockLength = one] : one \in Sample(2) }
        \cup { [ZeroTradeLegsGroups EXCEPT !.tradeLegsGroup = one] : one \in SampleLists(OneTradeLegsGroup) }

(***************************************************************************)
(* Spread Order Events Group: 23 bytes                                     *)
(***************************************************************************)

SpreadOrderEventsGroup ==
    [ orderEventPx     : Sample(8),
      orderEventText   : Sample(5),
      orderEventExecId : Sample(4),
      orderEventQty    : Sample(4),
      orderEventType   : Sample(1),
      orderEventReason : Sample(1) ]

EncodeSpreadOrderEventsGroup(message) ==
    message.orderEventPx
        \o message.orderEventText
        \o message.orderEventExecId
        \o message.orderEventQty
        \o message.orderEventType
        \o message.orderEventReason

DecodeSpreadOrderEventsGroup(bytes) ==
    LET orderEventPx == ReadBytes(bytes, 8) IN IF ~orderEventPx.ok THEN Fail ELSE
    LET orderEventText == ReadBytes(orderEventPx.rest, 5) IN IF ~orderEventText.ok THEN Fail ELSE
    LET orderEventExecId == ReadBytes(orderEventText.rest, 4) IN IF ~orderEventExecId.ok THEN Fail ELSE
    LET orderEventQty == ReadBytes(orderEventExecId.rest, 4) IN IF ~orderEventQty.ok THEN Fail ELSE
    LET orderEventType == ReadBytes(orderEventQty.rest, 1) IN IF ~orderEventType.ok THEN Fail ELSE
    LET orderEventReason == ReadBytes(orderEventType.rest, 1) IN IF ~orderEventReason.ok THEN Fail ELSE
    Ok([ orderEventPx     |-> orderEventPx.value,
         orderEventText   |-> orderEventText.value,
         orderEventExecId |-> orderEventExecId.value,
         orderEventQty    |-> orderEventQty.value,
         orderEventType   |-> orderEventType.value,
         orderEventReason |-> orderEventReason.value ], orderEventReason.rest)

ZeroSpreadOrderEventsGroup ==
    [ orderEventPx     |-> [i \in 1 .. 8 |-> 0],
      orderEventText   |-> [i \in 1 .. 5 |-> 0],
      orderEventExecId |-> [i \in 1 .. 4 |-> 0],
      orderEventQty    |-> [i \in 1 .. 4 |-> 0],
      orderEventType   |-> [i \in 1 .. 1 |-> 0],
      orderEventReason |-> [i \in 1 .. 1 |-> 0] ]

(* Spread Order Events Group at zero, then each field in turn at the values it is checked at *)
CheckedSpreadOrderEventsGroup ==
    { ZeroSpreadOrderEventsGroup }
        \cup { [ZeroSpreadOrderEventsGroup EXCEPT !.orderEventPx = one] : one \in Sample(8) }
        \cup { [ZeroSpreadOrderEventsGroup EXCEPT !.orderEventText = one] : one \in Sample(5) }
        \cup { [ZeroSpreadOrderEventsGroup EXCEPT !.orderEventExecId = one] : one \in Sample(4) }
        \cup { [ZeroSpreadOrderEventsGroup EXCEPT !.orderEventQty = one] : one \in Sample(4) }
        \cup { [ZeroSpreadOrderEventsGroup EXCEPT !.orderEventType = one] : one \in Sample(1) }
        \cup { [ZeroSpreadOrderEventsGroup EXCEPT !.orderEventReason = one] : one \in Sample(1) }

(* A run of Spread Order Events Group, written one after another *)
RECURSIVE EncodeSpreadOrderEventsGroupList(_)
EncodeSpreadOrderEventsGroupList(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeSpreadOrderEventsGroup(Head(messages)) \o EncodeSpreadOrderEventsGroupList(Tail(messages))

(* As many Spread Order Events Group as the field that counts them says *)
RECURSIVE ReadSpreadOrderEventsGroupList(_, _)
ReadSpreadOrderEventsGroupList(bytes, count) ==
    IF count = 0
    THEN Ok(<< >>, bytes)
    ELSE LET one == DecodeSpreadOrderEventsGroup(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadSpreadOrderEventsGroupList(one.rest, count - 1)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Spread Order Events Group of each kind, for the lists that carry them *)
OneSpreadOrderEventsGroup == { ZeroSpreadOrderEventsGroup }

(***************************************************************************)
(* Spread Order Events Groups                                              *)
(***************************************************************************)

SpreadOrderEventsGroups ==
    [ blockLength            : Sample(2),
      spreadOrderEventsGroup : SampleLists(OneSpreadOrderEventsGroup) ]

EncodeSpreadOrderEventsGroups(message) ==
    message.blockLength
        \o EncodeUIntBE(Len(message.spreadOrderEventsGroup), 1)
        \o EncodeSpreadOrderEventsGroupList(message.spreadOrderEventsGroup)

DecodeSpreadOrderEventsGroups(bytes) ==
    LET blockLength == ReadBytes(bytes, 2) IN IF ~blockLength.ok THEN Fail ELSE
    LET numInGroup == ReadUIntBE(blockLength.rest, 1) IN IF ~numInGroup.ok THEN Fail ELSE
    LET spreadOrderEventsGroup == ReadSpreadOrderEventsGroupList(numInGroup.rest, numInGroup.value) IN IF ~spreadOrderEventsGroup.ok THEN Fail ELSE
    Ok([ blockLength            |-> blockLength.value,
         spreadOrderEventsGroup |-> spreadOrderEventsGroup.value ], spreadOrderEventsGroup.rest)

ZeroSpreadOrderEventsGroups ==
    [ blockLength            |-> [i \in 1 .. 2 |-> 0],
      spreadOrderEventsGroup |-> << >> ]

(* Spread Order Events Groups at zero, then each field in turn at the values it is checked at *)
CheckedSpreadOrderEventsGroups ==
    { ZeroSpreadOrderEventsGroups }
        \cup { [ZeroSpreadOrderEventsGroups EXCEPT !.blockLength = one] : one \in Sample(2) }
        \cup { [ZeroSpreadOrderEventsGroups EXCEPT !.spreadOrderEventsGroup = one] : one \in SampleLists(OneSpreadOrderEventsGroup) }

(***************************************************************************)
(* Execution Report Trade Spread                                           *)
(***************************************************************************)

ExecutionReportTradeSpread ==
    [ seqNum                  : Sample(4),
      uuid                    : Sample(8),
      execId                  : Sample(40),
      senderId                : Sample(20),
      clordid                 : Sample(20),
      partyDetailsListReqId   : Sample(8),
      lastPx                  : Sample(8),
      orderId                 : Sample(8),
      price                   : Sample(8),
      stopPx                  : Sample(8),
      transactTime            : Sample(8),
      sendingTimeEpoch        : Sample(8),
      orderRequestId          : Sample(8),
      secExecId               : Sample(8),
      crossIdOptional         : Sample(8),
      hostCrossId             : Sample(8),
      location                : Sample(5),
      securityId              : Sample(4),
      orderQty                : Sample(4),
      lastQty                 : Sample(4),
      cumQty                  : Sample(4),
      mdTradeEntryId          : Sample(4),
      sideTradeId             : Sample(4),
      leaves                  : Sample(4),
      tradeDate               : Sample(2),
      expireDate              : Sample(2),
      ordStatusTrd            : Sample(1),
      ordTypeOptional         : Sample(1),
      side                    : Sample(1),
      timeInForce             : Sample(1),
      manualOrderIndicator    : Sample(1),
      possRetransFlag         : Sample(1),
      aggressorIndicator      : Sample(1),
      crossTypeOptional       : Sample(1),
      totalNumSecurities      : Sample(1),
      execInst                : Sample(1),
      executionMode           : Sample(1),
      liquidityFlag           : Sample(1),
      shortSaleType           : Sample(1),
      fillsGroups             : FillsGroups2,
      tradeLegsGroups         : TradeLegsGroups,
      spreadOrderEventsGroups : SpreadOrderEventsGroups ]

EncodeExecutionReportTradeSpread(message) ==
    message.seqNum
        \o message.uuid
        \o message.execId
        \o message.senderId
        \o message.clordid
        \o message.partyDetailsListReqId
        \o message.lastPx
        \o message.orderId
        \o message.price
        \o message.stopPx
        \o message.transactTime
        \o message.sendingTimeEpoch
        \o message.orderRequestId
        \o message.secExecId
        \o message.crossIdOptional
        \o message.hostCrossId
        \o message.location
        \o message.securityId
        \o message.orderQty
        \o message.lastQty
        \o message.cumQty
        \o message.mdTradeEntryId
        \o message.sideTradeId
        \o message.leaves
        \o message.tradeDate
        \o message.expireDate
        \o message.ordStatusTrd
        \o message.ordTypeOptional
        \o message.side
        \o message.timeInForce
        \o message.manualOrderIndicator
        \o message.possRetransFlag
        \o message.aggressorIndicator
        \o message.crossTypeOptional
        \o message.totalNumSecurities
        \o message.execInst
        \o message.executionMode
        \o message.liquidityFlag
        \o message.shortSaleType
        \o EncodeFillsGroups2(message.fillsGroups)
        \o EncodeTradeLegsGroups(message.tradeLegsGroups)
        \o EncodeSpreadOrderEventsGroups(message.spreadOrderEventsGroups)

DecodeExecutionReportTradeSpread(bytes) ==
    LET seqNum == ReadBytes(bytes, 4) IN IF ~seqNum.ok THEN Fail ELSE
    LET uuid == ReadBytes(seqNum.rest, 8) IN IF ~uuid.ok THEN Fail ELSE
    LET execId == ReadBytes(uuid.rest, 40) IN IF ~execId.ok THEN Fail ELSE
    LET senderId == ReadBytes(execId.rest, 20) IN IF ~senderId.ok THEN Fail ELSE
    LET clordid == ReadBytes(senderId.rest, 20) IN IF ~clordid.ok THEN Fail ELSE
    LET partyDetailsListReqId == ReadBytes(clordid.rest, 8) IN IF ~partyDetailsListReqId.ok THEN Fail ELSE
    LET lastPx == ReadBytes(partyDetailsListReqId.rest, 8) IN IF ~lastPx.ok THEN Fail ELSE
    LET orderId == ReadBytes(lastPx.rest, 8) IN IF ~orderId.ok THEN Fail ELSE
    LET price == ReadBytes(orderId.rest, 8) IN IF ~price.ok THEN Fail ELSE
    LET stopPx == ReadBytes(price.rest, 8) IN IF ~stopPx.ok THEN Fail ELSE
    LET transactTime == ReadBytes(stopPx.rest, 8) IN IF ~transactTime.ok THEN Fail ELSE
    LET sendingTimeEpoch == ReadBytes(transactTime.rest, 8) IN IF ~sendingTimeEpoch.ok THEN Fail ELSE
    LET orderRequestId == ReadBytes(sendingTimeEpoch.rest, 8) IN IF ~orderRequestId.ok THEN Fail ELSE
    LET secExecId == ReadBytes(orderRequestId.rest, 8) IN IF ~secExecId.ok THEN Fail ELSE
    LET crossIdOptional == ReadBytes(secExecId.rest, 8) IN IF ~crossIdOptional.ok THEN Fail ELSE
    LET hostCrossId == ReadBytes(crossIdOptional.rest, 8) IN IF ~hostCrossId.ok THEN Fail ELSE
    LET location == ReadBytes(hostCrossId.rest, 5) IN IF ~location.ok THEN Fail ELSE
    LET securityId == ReadBytes(location.rest, 4) IN IF ~securityId.ok THEN Fail ELSE
    LET orderQty == ReadBytes(securityId.rest, 4) IN IF ~orderQty.ok THEN Fail ELSE
    LET lastQty == ReadBytes(orderQty.rest, 4) IN IF ~lastQty.ok THEN Fail ELSE
    LET cumQty == ReadBytes(lastQty.rest, 4) IN IF ~cumQty.ok THEN Fail ELSE
    LET mdTradeEntryId == ReadBytes(cumQty.rest, 4) IN IF ~mdTradeEntryId.ok THEN Fail ELSE
    LET sideTradeId == ReadBytes(mdTradeEntryId.rest, 4) IN IF ~sideTradeId.ok THEN Fail ELSE
    LET leaves == ReadBytes(sideTradeId.rest, 4) IN IF ~leaves.ok THEN Fail ELSE
    LET tradeDate == ReadBytes(leaves.rest, 2) IN IF ~tradeDate.ok THEN Fail ELSE
    LET expireDate == ReadBytes(tradeDate.rest, 2) IN IF ~expireDate.ok THEN Fail ELSE
    LET ordStatusTrd == ReadBytes(expireDate.rest, 1) IN IF ~ordStatusTrd.ok THEN Fail ELSE
    LET ordTypeOptional == ReadBytes(ordStatusTrd.rest, 1) IN IF ~ordTypeOptional.ok THEN Fail ELSE
    LET side == ReadBytes(ordTypeOptional.rest, 1) IN IF ~side.ok THEN Fail ELSE
    LET timeInForce == ReadBytes(side.rest, 1) IN IF ~timeInForce.ok THEN Fail ELSE
    LET manualOrderIndicator == ReadBytes(timeInForce.rest, 1) IN IF ~manualOrderIndicator.ok THEN Fail ELSE
    LET possRetransFlag == ReadBytes(manualOrderIndicator.rest, 1) IN IF ~possRetransFlag.ok THEN Fail ELSE
    LET aggressorIndicator == ReadBytes(possRetransFlag.rest, 1) IN IF ~aggressorIndicator.ok THEN Fail ELSE
    LET crossTypeOptional == ReadBytes(aggressorIndicator.rest, 1) IN IF ~crossTypeOptional.ok THEN Fail ELSE
    LET totalNumSecurities == ReadBytes(crossTypeOptional.rest, 1) IN IF ~totalNumSecurities.ok THEN Fail ELSE
    LET execInst == ReadBytes(totalNumSecurities.rest, 1) IN IF ~execInst.ok THEN Fail ELSE
    LET executionMode == ReadBytes(execInst.rest, 1) IN IF ~executionMode.ok THEN Fail ELSE
    LET liquidityFlag == ReadBytes(executionMode.rest, 1) IN IF ~liquidityFlag.ok THEN Fail ELSE
    LET shortSaleType == ReadBytes(liquidityFlag.rest, 1) IN IF ~shortSaleType.ok THEN Fail ELSE
    LET fillsGroups == DecodeFillsGroups2(shortSaleType.rest) IN IF ~fillsGroups.ok THEN Fail ELSE
    LET tradeLegsGroups == DecodeTradeLegsGroups(fillsGroups.rest) IN IF ~tradeLegsGroups.ok THEN Fail ELSE
    LET spreadOrderEventsGroups == DecodeSpreadOrderEventsGroups(tradeLegsGroups.rest) IN IF ~spreadOrderEventsGroups.ok THEN Fail ELSE
    Ok([ seqNum                  |-> seqNum.value,
         uuid                    |-> uuid.value,
         execId                  |-> execId.value,
         senderId                |-> senderId.value,
         clordid                 |-> clordid.value,
         partyDetailsListReqId   |-> partyDetailsListReqId.value,
         lastPx                  |-> lastPx.value,
         orderId                 |-> orderId.value,
         price                   |-> price.value,
         stopPx                  |-> stopPx.value,
         transactTime            |-> transactTime.value,
         sendingTimeEpoch        |-> sendingTimeEpoch.value,
         orderRequestId          |-> orderRequestId.value,
         secExecId               |-> secExecId.value,
         crossIdOptional         |-> crossIdOptional.value,
         hostCrossId             |-> hostCrossId.value,
         location                |-> location.value,
         securityId              |-> securityId.value,
         orderQty                |-> orderQty.value,
         lastQty                 |-> lastQty.value,
         cumQty                  |-> cumQty.value,
         mdTradeEntryId          |-> mdTradeEntryId.value,
         sideTradeId             |-> sideTradeId.value,
         leaves                  |-> leaves.value,
         tradeDate               |-> tradeDate.value,
         expireDate              |-> expireDate.value,
         ordStatusTrd            |-> ordStatusTrd.value,
         ordTypeOptional         |-> ordTypeOptional.value,
         side                    |-> side.value,
         timeInForce             |-> timeInForce.value,
         manualOrderIndicator    |-> manualOrderIndicator.value,
         possRetransFlag         |-> possRetransFlag.value,
         aggressorIndicator      |-> aggressorIndicator.value,
         crossTypeOptional       |-> crossTypeOptional.value,
         totalNumSecurities      |-> totalNumSecurities.value,
         execInst                |-> execInst.value,
         executionMode           |-> executionMode.value,
         liquidityFlag           |-> liquidityFlag.value,
         shortSaleType           |-> shortSaleType.value,
         fillsGroups             |-> fillsGroups.value,
         tradeLegsGroups         |-> tradeLegsGroups.value,
         spreadOrderEventsGroups |-> spreadOrderEventsGroups.value ], spreadOrderEventsGroups.rest)

ZeroExecutionReportTradeSpread ==
    [ seqNum                  |-> [i \in 1 .. 4 |-> 0],
      uuid                    |-> [i \in 1 .. 8 |-> 0],
      execId                  |-> [i \in 1 .. 40 |-> 0],
      senderId                |-> [i \in 1 .. 20 |-> 0],
      clordid                 |-> [i \in 1 .. 20 |-> 0],
      partyDetailsListReqId   |-> [i \in 1 .. 8 |-> 0],
      lastPx                  |-> [i \in 1 .. 8 |-> 0],
      orderId                 |-> [i \in 1 .. 8 |-> 0],
      price                   |-> [i \in 1 .. 8 |-> 0],
      stopPx                  |-> [i \in 1 .. 8 |-> 0],
      transactTime            |-> [i \in 1 .. 8 |-> 0],
      sendingTimeEpoch        |-> [i \in 1 .. 8 |-> 0],
      orderRequestId          |-> [i \in 1 .. 8 |-> 0],
      secExecId               |-> [i \in 1 .. 8 |-> 0],
      crossIdOptional         |-> [i \in 1 .. 8 |-> 0],
      hostCrossId             |-> [i \in 1 .. 8 |-> 0],
      location                |-> [i \in 1 .. 5 |-> 0],
      securityId              |-> [i \in 1 .. 4 |-> 0],
      orderQty                |-> [i \in 1 .. 4 |-> 0],
      lastQty                 |-> [i \in 1 .. 4 |-> 0],
      cumQty                  |-> [i \in 1 .. 4 |-> 0],
      mdTradeEntryId          |-> [i \in 1 .. 4 |-> 0],
      sideTradeId             |-> [i \in 1 .. 4 |-> 0],
      leaves                  |-> [i \in 1 .. 4 |-> 0],
      tradeDate               |-> [i \in 1 .. 2 |-> 0],
      expireDate              |-> [i \in 1 .. 2 |-> 0],
      ordStatusTrd            |-> [i \in 1 .. 1 |-> 0],
      ordTypeOptional         |-> [i \in 1 .. 1 |-> 0],
      side                    |-> [i \in 1 .. 1 |-> 0],
      timeInForce             |-> [i \in 1 .. 1 |-> 0],
      manualOrderIndicator    |-> [i \in 1 .. 1 |-> 0],
      possRetransFlag         |-> [i \in 1 .. 1 |-> 0],
      aggressorIndicator      |-> [i \in 1 .. 1 |-> 0],
      crossTypeOptional       |-> [i \in 1 .. 1 |-> 0],
      totalNumSecurities      |-> [i \in 1 .. 1 |-> 0],
      execInst                |-> [i \in 1 .. 1 |-> 0],
      executionMode           |-> [i \in 1 .. 1 |-> 0],
      liquidityFlag           |-> [i \in 1 .. 1 |-> 0],
      shortSaleType           |-> [i \in 1 .. 1 |-> 0],
      fillsGroups             |-> ZeroFillsGroups2,
      tradeLegsGroups         |-> ZeroTradeLegsGroups,
      spreadOrderEventsGroups |-> ZeroSpreadOrderEventsGroups ]

(* Execution Report Trade Spread at zero, then each field in turn at the values it is checked at *)
CheckedExecutionReportTradeSpread ==
    { ZeroExecutionReportTradeSpread }
        \cup { [ZeroExecutionReportTradeSpread EXCEPT !.seqNum = one] : one \in Sample(4) }
        \cup { [ZeroExecutionReportTradeSpread EXCEPT !.uuid = one] : one \in Sample(8) }
        \cup { [ZeroExecutionReportTradeSpread EXCEPT !.execId = one] : one \in Sample(40) }
        \cup { [ZeroExecutionReportTradeSpread EXCEPT !.senderId = one] : one \in Sample(20) }
        \cup { [ZeroExecutionReportTradeSpread EXCEPT !.clordid = one] : one \in Sample(20) }
        \cup { [ZeroExecutionReportTradeSpread EXCEPT !.partyDetailsListReqId = one] : one \in Sample(8) }
        \cup { [ZeroExecutionReportTradeSpread EXCEPT !.lastPx = one] : one \in Sample(8) }
        \cup { [ZeroExecutionReportTradeSpread EXCEPT !.orderId = one] : one \in Sample(8) }
        \cup { [ZeroExecutionReportTradeSpread EXCEPT !.price = one] : one \in Sample(8) }
        \cup { [ZeroExecutionReportTradeSpread EXCEPT !.stopPx = one] : one \in Sample(8) }
        \cup { [ZeroExecutionReportTradeSpread EXCEPT !.transactTime = one] : one \in Sample(8) }
        \cup { [ZeroExecutionReportTradeSpread EXCEPT !.sendingTimeEpoch = one] : one \in Sample(8) }
        \cup { [ZeroExecutionReportTradeSpread EXCEPT !.orderRequestId = one] : one \in Sample(8) }
        \cup { [ZeroExecutionReportTradeSpread EXCEPT !.secExecId = one] : one \in Sample(8) }
        \cup { [ZeroExecutionReportTradeSpread EXCEPT !.crossIdOptional = one] : one \in Sample(8) }
        \cup { [ZeroExecutionReportTradeSpread EXCEPT !.hostCrossId = one] : one \in Sample(8) }
        \cup { [ZeroExecutionReportTradeSpread EXCEPT !.location = one] : one \in Sample(5) }
        \cup { [ZeroExecutionReportTradeSpread EXCEPT !.securityId = one] : one \in Sample(4) }
        \cup { [ZeroExecutionReportTradeSpread EXCEPT !.orderQty = one] : one \in Sample(4) }
        \cup { [ZeroExecutionReportTradeSpread EXCEPT !.lastQty = one] : one \in Sample(4) }
        \cup { [ZeroExecutionReportTradeSpread EXCEPT !.cumQty = one] : one \in Sample(4) }
        \cup { [ZeroExecutionReportTradeSpread EXCEPT !.mdTradeEntryId = one] : one \in Sample(4) }
        \cup { [ZeroExecutionReportTradeSpread EXCEPT !.sideTradeId = one] : one \in Sample(4) }
        \cup { [ZeroExecutionReportTradeSpread EXCEPT !.leaves = one] : one \in Sample(4) }
        \cup { [ZeroExecutionReportTradeSpread EXCEPT !.tradeDate = one] : one \in Sample(2) }
        \cup { [ZeroExecutionReportTradeSpread EXCEPT !.expireDate = one] : one \in Sample(2) }
        \cup { [ZeroExecutionReportTradeSpread EXCEPT !.ordStatusTrd = one] : one \in Sample(1) }
        \cup { [ZeroExecutionReportTradeSpread EXCEPT !.ordTypeOptional = one] : one \in Sample(1) }
        \cup { [ZeroExecutionReportTradeSpread EXCEPT !.side = one] : one \in Sample(1) }
        \cup { [ZeroExecutionReportTradeSpread EXCEPT !.timeInForce = one] : one \in Sample(1) }
        \cup { [ZeroExecutionReportTradeSpread EXCEPT !.manualOrderIndicator = one] : one \in Sample(1) }
        \cup { [ZeroExecutionReportTradeSpread EXCEPT !.possRetransFlag = one] : one \in Sample(1) }
        \cup { [ZeroExecutionReportTradeSpread EXCEPT !.aggressorIndicator = one] : one \in Sample(1) }
        \cup { [ZeroExecutionReportTradeSpread EXCEPT !.crossTypeOptional = one] : one \in Sample(1) }
        \cup { [ZeroExecutionReportTradeSpread EXCEPT !.totalNumSecurities = one] : one \in Sample(1) }
        \cup { [ZeroExecutionReportTradeSpread EXCEPT !.execInst = one] : one \in Sample(1) }
        \cup { [ZeroExecutionReportTradeSpread EXCEPT !.executionMode = one] : one \in Sample(1) }
        \cup { [ZeroExecutionReportTradeSpread EXCEPT !.liquidityFlag = one] : one \in Sample(1) }
        \cup { [ZeroExecutionReportTradeSpread EXCEPT !.shortSaleType = one] : one \in Sample(1) }
        \cup { [ZeroExecutionReportTradeSpread EXCEPT !.fillsGroups = one] : one \in CheckedFillsGroups2 }
        \cup { [ZeroExecutionReportTradeSpread EXCEPT !.tradeLegsGroups = one] : one \in CheckedTradeLegsGroups }
        \cup { [ZeroExecutionReportTradeSpread EXCEPT !.spreadOrderEventsGroups = one] : one \in CheckedSpreadOrderEventsGroups }

(***************************************************************************)
(* Volatility: 9 bytes                                                     *)
(***************************************************************************)

Volatility ==
    [ mantissa : Sample(8),
      exponent : Sample(1) ]

EncodeVolatility(message) ==
    message.mantissa
        \o message.exponent

DecodeVolatility(bytes) ==
    LET mantissa == ReadBytes(bytes, 8) IN IF ~mantissa.ok THEN Fail ELSE
    LET exponent == ReadBytes(mantissa.rest, 1) IN IF ~exponent.ok THEN Fail ELSE
    Ok([ mantissa |-> mantissa.value,
         exponent |-> exponent.value ], exponent.rest)

ZeroVolatility ==
    [ mantissa |-> [i \in 1 .. 8 |-> 0],
      exponent |-> [i \in 1 .. 1 |-> 0] ]

(* Volatility at zero, then each field in turn at the values it is checked at *)
CheckedVolatility ==
    { ZeroVolatility }
        \cup { [ZeroVolatility EXCEPT !.mantissa = one] : one \in Sample(8) }
        \cup { [ZeroVolatility EXCEPT !.exponent = one] : one \in Sample(1) }

(***************************************************************************)
(* Option Delta: 5 bytes                                                   *)
(***************************************************************************)

OptionDelta ==
    [ mantissa32 : Sample(4),
      exponent   : Sample(1) ]

EncodeOptionDelta(message) ==
    message.mantissa32
        \o message.exponent

DecodeOptionDelta(bytes) ==
    LET mantissa32 == ReadBytes(bytes, 4) IN IF ~mantissa32.ok THEN Fail ELSE
    LET exponent == ReadBytes(mantissa32.rest, 1) IN IF ~exponent.ok THEN Fail ELSE
    Ok([ mantissa32 |-> mantissa32.value,
         exponent   |-> exponent.value ], exponent.rest)

ZeroOptionDelta ==
    [ mantissa32 |-> [i \in 1 .. 4 |-> 0],
      exponent   |-> [i \in 1 .. 1 |-> 0] ]

(* Option Delta at zero, then each field in turn at the values it is checked at *)
CheckedOptionDelta ==
    { ZeroOptionDelta }
        \cup { [ZeroOptionDelta EXCEPT !.mantissa32 = one] : one \in Sample(4) }
        \cup { [ZeroOptionDelta EXCEPT !.exponent = one] : one \in Sample(1) }

(***************************************************************************)
(* Time To Expiration: 5 bytes                                             *)
(***************************************************************************)

TimeToExpiration ==
    [ mantissa32 : Sample(4),
      exponent   : Sample(1) ]

EncodeTimeToExpiration(message) ==
    message.mantissa32
        \o message.exponent

DecodeTimeToExpiration(bytes) ==
    LET mantissa32 == ReadBytes(bytes, 4) IN IF ~mantissa32.ok THEN Fail ELSE
    LET exponent == ReadBytes(mantissa32.rest, 1) IN IF ~exponent.ok THEN Fail ELSE
    Ok([ mantissa32 |-> mantissa32.value,
         exponent   |-> exponent.value ], exponent.rest)

ZeroTimeToExpiration ==
    [ mantissa32 |-> [i \in 1 .. 4 |-> 0],
      exponent   |-> [i \in 1 .. 1 |-> 0] ]

(* Time To Expiration at zero, then each field in turn at the values it is checked at *)
CheckedTimeToExpiration ==
    { ZeroTimeToExpiration }
        \cup { [ZeroTimeToExpiration EXCEPT !.mantissa32 = one] : one \in Sample(4) }
        \cup { [ZeroTimeToExpiration EXCEPT !.exponent = one] : one \in Sample(1) }

(***************************************************************************)
(* Risk Free Rate: 5 bytes                                                 *)
(***************************************************************************)

RiskFreeRate ==
    [ mantissa32 : Sample(4),
      exponent   : Sample(1) ]

EncodeRiskFreeRate(message) ==
    message.mantissa32
        \o message.exponent

DecodeRiskFreeRate(bytes) ==
    LET mantissa32 == ReadBytes(bytes, 4) IN IF ~mantissa32.ok THEN Fail ELSE
    LET exponent == ReadBytes(mantissa32.rest, 1) IN IF ~exponent.ok THEN Fail ELSE
    Ok([ mantissa32 |-> mantissa32.value,
         exponent   |-> exponent.value ], exponent.rest)

ZeroRiskFreeRate ==
    [ mantissa32 |-> [i \in 1 .. 4 |-> 0],
      exponent   |-> [i \in 1 .. 1 |-> 0] ]

(* Risk Free Rate at zero, then each field in turn at the values it is checked at *)
CheckedRiskFreeRate ==
    { ZeroRiskFreeRate }
        \cup { [ZeroRiskFreeRate EXCEPT !.mantissa32 = one] : one \in Sample(4) }
        \cup { [ZeroRiskFreeRate EXCEPT !.exponent = one] : one \in Sample(1) }

(***************************************************************************)
(* Calculated Ccy Last Qty: 9 bytes                                        *)
(***************************************************************************)

CalculatedCcyLastQty2 ==
    [ mantissa : Sample(8),
      exponent : Sample(1) ]

EncodeCalculatedCcyLastQty2(message) ==
    message.mantissa
        \o message.exponent

DecodeCalculatedCcyLastQty2(bytes) ==
    LET mantissa == ReadBytes(bytes, 8) IN IF ~mantissa.ok THEN Fail ELSE
    LET exponent == ReadBytes(mantissa.rest, 1) IN IF ~exponent.ok THEN Fail ELSE
    Ok([ mantissa |-> mantissa.value,
         exponent |-> exponent.value ], exponent.rest)

ZeroCalculatedCcyLastQty2 ==
    [ mantissa |-> [i \in 1 .. 8 |-> 0],
      exponent |-> [i \in 1 .. 1 |-> 0] ]

(* Calculated Ccy Last Qty at zero, then each field in turn at the values it is checked at *)
CheckedCalculatedCcyLastQty2 ==
    { ZeroCalculatedCcyLastQty2 }
        \cup { [ZeroCalculatedCcyLastQty2 EXCEPT !.mantissa = one] : one \in Sample(8) }
        \cup { [ZeroCalculatedCcyLastQty2 EXCEPT !.exponent = one] : one \in Sample(1) }

(***************************************************************************)
(* Gross Trade Amt: 9 bytes                                                *)
(***************************************************************************)

GrossTradeAmt2 ==
    [ mantissa : Sample(8),
      exponent : Sample(1) ]

EncodeGrossTradeAmt2(message) ==
    message.mantissa
        \o message.exponent

DecodeGrossTradeAmt2(bytes) ==
    LET mantissa == ReadBytes(bytes, 8) IN IF ~mantissa.ok THEN Fail ELSE
    LET exponent == ReadBytes(mantissa.rest, 1) IN IF ~exponent.ok THEN Fail ELSE
    Ok([ mantissa |-> mantissa.value,
         exponent |-> exponent.value ], exponent.rest)

ZeroGrossTradeAmt2 ==
    [ mantissa |-> [i \in 1 .. 8 |-> 0],
      exponent |-> [i \in 1 .. 1 |-> 0] ]

(* Gross Trade Amt at zero, then each field in turn at the values it is checked at *)
CheckedGrossTradeAmt2 ==
    { ZeroGrossTradeAmt2 }
        \cup { [ZeroGrossTradeAmt2 EXCEPT !.mantissa = one] : one \in Sample(8) }
        \cup { [ZeroGrossTradeAmt2 EXCEPT !.exponent = one] : one \in Sample(1) }

(***************************************************************************)
(* Fills Group: 15 bytes                                                   *)
(***************************************************************************)

FillsGroup3 ==
    [ fillPx        : Sample(8),
      fillQty       : Sample(4),
      fillExecId    : Sample(2),
      fillYieldType : Sample(1) ]

EncodeFillsGroup3(message) ==
    message.fillPx
        \o message.fillQty
        \o message.fillExecId
        \o message.fillYieldType

DecodeFillsGroup3(bytes) ==
    LET fillPx == ReadBytes(bytes, 8) IN IF ~fillPx.ok THEN Fail ELSE
    LET fillQty == ReadBytes(fillPx.rest, 4) IN IF ~fillQty.ok THEN Fail ELSE
    LET fillExecId == ReadBytes(fillQty.rest, 2) IN IF ~fillExecId.ok THEN Fail ELSE
    LET fillYieldType == ReadBytes(fillExecId.rest, 1) IN IF ~fillYieldType.ok THEN Fail ELSE
    Ok([ fillPx        |-> fillPx.value,
         fillQty       |-> fillQty.value,
         fillExecId    |-> fillExecId.value,
         fillYieldType |-> fillYieldType.value ], fillYieldType.rest)

ZeroFillsGroup3 ==
    [ fillPx        |-> [i \in 1 .. 8 |-> 0],
      fillQty       |-> [i \in 1 .. 4 |-> 0],
      fillExecId    |-> [i \in 1 .. 2 |-> 0],
      fillYieldType |-> [i \in 1 .. 1 |-> 0] ]

(* Fills Group at zero, then each field in turn at the values it is checked at *)
CheckedFillsGroup3 ==
    { ZeroFillsGroup3 }
        \cup { [ZeroFillsGroup3 EXCEPT !.fillPx = one] : one \in Sample(8) }
        \cup { [ZeroFillsGroup3 EXCEPT !.fillQty = one] : one \in Sample(4) }
        \cup { [ZeroFillsGroup3 EXCEPT !.fillExecId = one] : one \in Sample(2) }
        \cup { [ZeroFillsGroup3 EXCEPT !.fillYieldType = one] : one \in Sample(1) }

(* A run of Fills Group, written one after another *)
RECURSIVE EncodeFillsGroup3List(_)
EncodeFillsGroup3List(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeFillsGroup3(Head(messages)) \o EncodeFillsGroup3List(Tail(messages))

(* As many Fills Group as the field that counts them says *)
RECURSIVE ReadFillsGroup3List(_, _)
ReadFillsGroup3List(bytes, count) ==
    IF count = 0
    THEN Ok(<< >>, bytes)
    ELSE LET one == DecodeFillsGroup3(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadFillsGroup3List(one.rest, count - 1)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Fills Group of each kind, for the lists that carry them *)
OneFillsGroup3 == { ZeroFillsGroup3 }

(***************************************************************************)
(* Fills Groups                                                            *)
(***************************************************************************)

FillsGroups3 ==
    [ blockLength : Sample(2),
      fillsGroup  : SampleLists(OneFillsGroup3) ]

EncodeFillsGroups3(message) ==
    message.blockLength
        \o EncodeUIntBE(Len(message.fillsGroup), 1)
        \o EncodeFillsGroup3List(message.fillsGroup)

DecodeFillsGroups3(bytes) ==
    LET blockLength == ReadBytes(bytes, 2) IN IF ~blockLength.ok THEN Fail ELSE
    LET numInGroup == ReadUIntBE(blockLength.rest, 1) IN IF ~numInGroup.ok THEN Fail ELSE
    LET fillsGroup == ReadFillsGroup3List(numInGroup.rest, numInGroup.value) IN IF ~fillsGroup.ok THEN Fail ELSE
    Ok([ blockLength |-> blockLength.value,
         fillsGroup  |-> fillsGroup.value ], fillsGroup.rest)

ZeroFillsGroups3 ==
    [ blockLength |-> [i \in 1 .. 2 |-> 0],
      fillsGroup  |-> << >> ]

(* Fills Groups at zero, then each field in turn at the values it is checked at *)
CheckedFillsGroups3 ==
    { ZeroFillsGroups3 }
        \cup { [ZeroFillsGroups3 EXCEPT !.blockLength = one] : one \in Sample(2) }
        \cup { [ZeroFillsGroups3 EXCEPT !.fillsGroup = one] : one \in SampleLists(OneFillsGroup3) }

(***************************************************************************)
(* Contra Gross Trade Amt: 9 bytes                                         *)
(***************************************************************************)

ContraGrossTradeAmt2 ==
    [ mantissa : Sample(8),
      exponent : Sample(1) ]

EncodeContraGrossTradeAmt2(message) ==
    message.mantissa
        \o message.exponent

DecodeContraGrossTradeAmt2(bytes) ==
    LET mantissa == ReadBytes(bytes, 8) IN IF ~mantissa.ok THEN Fail ELSE
    LET exponent == ReadBytes(mantissa.rest, 1) IN IF ~exponent.ok THEN Fail ELSE
    Ok([ mantissa |-> mantissa.value,
         exponent |-> exponent.value ], exponent.rest)

ZeroContraGrossTradeAmt2 ==
    [ mantissa |-> [i \in 1 .. 8 |-> 0],
      exponent |-> [i \in 1 .. 1 |-> 0] ]

(* Contra Gross Trade Amt at zero, then each field in turn at the values it is checked at *)
CheckedContraGrossTradeAmt2 ==
    { ZeroContraGrossTradeAmt2 }
        \cup { [ZeroContraGrossTradeAmt2 EXCEPT !.mantissa = one] : one \in Sample(8) }
        \cup { [ZeroContraGrossTradeAmt2 EXCEPT !.exponent = one] : one \in Sample(1) }

(***************************************************************************)
(* Contra Calculated Ccy Last Qty: 9 bytes                                 *)
(***************************************************************************)

ContraCalculatedCcyLastQty2 ==
    [ mantissa : Sample(8),
      exponent : Sample(1) ]

EncodeContraCalculatedCcyLastQty2(message) ==
    message.mantissa
        \o message.exponent

DecodeContraCalculatedCcyLastQty2(bytes) ==
    LET mantissa == ReadBytes(bytes, 8) IN IF ~mantissa.ok THEN Fail ELSE
    LET exponent == ReadBytes(mantissa.rest, 1) IN IF ~exponent.ok THEN Fail ELSE
    Ok([ mantissa |-> mantissa.value,
         exponent |-> exponent.value ], exponent.rest)

ZeroContraCalculatedCcyLastQty2 ==
    [ mantissa |-> [i \in 1 .. 8 |-> 0],
      exponent |-> [i \in 1 .. 1 |-> 0] ]

(* Contra Calculated Ccy Last Qty at zero, then each field in turn at the values it is checked at *)
CheckedContraCalculatedCcyLastQty2 ==
    { ZeroContraCalculatedCcyLastQty2 }
        \cup { [ZeroContraCalculatedCcyLastQty2 EXCEPT !.mantissa = one] : one \in Sample(8) }
        \cup { [ZeroContraCalculatedCcyLastQty2 EXCEPT !.exponent = one] : one \in Sample(1) }

(***************************************************************************)
(* Spread Leg Order Events Group: 41 bytes                                 *)
(***************************************************************************)

SpreadLegOrderEventsGroup ==
    [ orderEventPx               : Sample(8),
      orderEventText             : Sample(5),
      orderEventExecId           : Sample(4),
      orderEventQty              : Sample(4),
      orderEventType             : Sample(1),
      orderEventReason           : Sample(1),
      contraGrossTradeAmt        : ContraGrossTradeAmt2,
      contraCalculatedCcyLastQty : ContraCalculatedCcyLastQty2 ]

EncodeSpreadLegOrderEventsGroup(message) ==
    message.orderEventPx
        \o message.orderEventText
        \o message.orderEventExecId
        \o message.orderEventQty
        \o message.orderEventType
        \o message.orderEventReason
        \o EncodeContraGrossTradeAmt2(message.contraGrossTradeAmt)
        \o EncodeContraCalculatedCcyLastQty2(message.contraCalculatedCcyLastQty)

DecodeSpreadLegOrderEventsGroup(bytes) ==
    LET orderEventPx == ReadBytes(bytes, 8) IN IF ~orderEventPx.ok THEN Fail ELSE
    LET orderEventText == ReadBytes(orderEventPx.rest, 5) IN IF ~orderEventText.ok THEN Fail ELSE
    LET orderEventExecId == ReadBytes(orderEventText.rest, 4) IN IF ~orderEventExecId.ok THEN Fail ELSE
    LET orderEventQty == ReadBytes(orderEventExecId.rest, 4) IN IF ~orderEventQty.ok THEN Fail ELSE
    LET orderEventType == ReadBytes(orderEventQty.rest, 1) IN IF ~orderEventType.ok THEN Fail ELSE
    LET orderEventReason == ReadBytes(orderEventType.rest, 1) IN IF ~orderEventReason.ok THEN Fail ELSE
    LET contraGrossTradeAmt == DecodeContraGrossTradeAmt2(orderEventReason.rest) IN IF ~contraGrossTradeAmt.ok THEN Fail ELSE
    LET contraCalculatedCcyLastQty == DecodeContraCalculatedCcyLastQty2(contraGrossTradeAmt.rest) IN IF ~contraCalculatedCcyLastQty.ok THEN Fail ELSE
    Ok([ orderEventPx               |-> orderEventPx.value,
         orderEventText             |-> orderEventText.value,
         orderEventExecId           |-> orderEventExecId.value,
         orderEventQty              |-> orderEventQty.value,
         orderEventType             |-> orderEventType.value,
         orderEventReason           |-> orderEventReason.value,
         contraGrossTradeAmt        |-> contraGrossTradeAmt.value,
         contraCalculatedCcyLastQty |-> contraCalculatedCcyLastQty.value ], contraCalculatedCcyLastQty.rest)

ZeroSpreadLegOrderEventsGroup ==
    [ orderEventPx               |-> [i \in 1 .. 8 |-> 0],
      orderEventText             |-> [i \in 1 .. 5 |-> 0],
      orderEventExecId           |-> [i \in 1 .. 4 |-> 0],
      orderEventQty              |-> [i \in 1 .. 4 |-> 0],
      orderEventType             |-> [i \in 1 .. 1 |-> 0],
      orderEventReason           |-> [i \in 1 .. 1 |-> 0],
      contraGrossTradeAmt        |-> ZeroContraGrossTradeAmt2,
      contraCalculatedCcyLastQty |-> ZeroContraCalculatedCcyLastQty2 ]

(* Spread Leg Order Events Group at zero, then each field in turn at the values it is checked at *)
CheckedSpreadLegOrderEventsGroup ==
    { ZeroSpreadLegOrderEventsGroup }
        \cup { [ZeroSpreadLegOrderEventsGroup EXCEPT !.orderEventPx = one] : one \in Sample(8) }
        \cup { [ZeroSpreadLegOrderEventsGroup EXCEPT !.orderEventText = one] : one \in Sample(5) }
        \cup { [ZeroSpreadLegOrderEventsGroup EXCEPT !.orderEventExecId = one] : one \in Sample(4) }
        \cup { [ZeroSpreadLegOrderEventsGroup EXCEPT !.orderEventQty = one] : one \in Sample(4) }
        \cup { [ZeroSpreadLegOrderEventsGroup EXCEPT !.orderEventType = one] : one \in Sample(1) }
        \cup { [ZeroSpreadLegOrderEventsGroup EXCEPT !.orderEventReason = one] : one \in Sample(1) }
        \cup { [ZeroSpreadLegOrderEventsGroup EXCEPT !.contraGrossTradeAmt = one] : one \in CheckedContraGrossTradeAmt2 }
        \cup { [ZeroSpreadLegOrderEventsGroup EXCEPT !.contraCalculatedCcyLastQty = one] : one \in CheckedContraCalculatedCcyLastQty2 }

(* A run of Spread Leg Order Events Group, written one after another *)
RECURSIVE EncodeSpreadLegOrderEventsGroupList(_)
EncodeSpreadLegOrderEventsGroupList(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeSpreadLegOrderEventsGroup(Head(messages)) \o EncodeSpreadLegOrderEventsGroupList(Tail(messages))

(* As many Spread Leg Order Events Group as the field that counts them says *)
RECURSIVE ReadSpreadLegOrderEventsGroupList(_, _)
ReadSpreadLegOrderEventsGroupList(bytes, count) ==
    IF count = 0
    THEN Ok(<< >>, bytes)
    ELSE LET one == DecodeSpreadLegOrderEventsGroup(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadSpreadLegOrderEventsGroupList(one.rest, count - 1)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Spread Leg Order Events Group of each kind, for the lists that carry them *)
OneSpreadLegOrderEventsGroup == { ZeroSpreadLegOrderEventsGroup }

(***************************************************************************)
(* Spread Leg Order Events Groups                                          *)
(***************************************************************************)

SpreadLegOrderEventsGroups ==
    [ blockLength               : Sample(2),
      spreadLegOrderEventsGroup : SampleLists(OneSpreadLegOrderEventsGroup) ]

EncodeSpreadLegOrderEventsGroups(message) ==
    message.blockLength
        \o EncodeUIntBE(Len(message.spreadLegOrderEventsGroup), 1)
        \o EncodeSpreadLegOrderEventsGroupList(message.spreadLegOrderEventsGroup)

DecodeSpreadLegOrderEventsGroups(bytes) ==
    LET blockLength == ReadBytes(bytes, 2) IN IF ~blockLength.ok THEN Fail ELSE
    LET numInGroup == ReadUIntBE(blockLength.rest, 1) IN IF ~numInGroup.ok THEN Fail ELSE
    LET spreadLegOrderEventsGroup == ReadSpreadLegOrderEventsGroupList(numInGroup.rest, numInGroup.value) IN IF ~spreadLegOrderEventsGroup.ok THEN Fail ELSE
    Ok([ blockLength               |-> blockLength.value,
         spreadLegOrderEventsGroup |-> spreadLegOrderEventsGroup.value ], spreadLegOrderEventsGroup.rest)

ZeroSpreadLegOrderEventsGroups ==
    [ blockLength               |-> [i \in 1 .. 2 |-> 0],
      spreadLegOrderEventsGroup |-> << >> ]

(* Spread Leg Order Events Groups at zero, then each field in turn at the values it is checked at *)
CheckedSpreadLegOrderEventsGroups ==
    { ZeroSpreadLegOrderEventsGroups }
        \cup { [ZeroSpreadLegOrderEventsGroups EXCEPT !.blockLength = one] : one \in Sample(2) }
        \cup { [ZeroSpreadLegOrderEventsGroups EXCEPT !.spreadLegOrderEventsGroup = one] : one \in SampleLists(OneSpreadLegOrderEventsGroup) }

(***************************************************************************)
(* Execution Report Trade Spread Leg                                       *)
(***************************************************************************)

ExecutionReportTradeSpreadLeg ==
    [ seqNum                     : Sample(4),
      uuid                       : Sample(8),
      execId                     : Sample(40),
      senderId                   : Sample(20),
      clordid                    : Sample(20),
      volatility                 : Volatility,
      partyDetailsListReqId      : Sample(8),
      lastPx                     : Sample(8),
      orderId                    : Sample(8),
      underlyingPx               : Sample(8),
      transactTime               : Sample(8),
      sendingTimeEpoch           : Sample(8),
      secExecId                  : Sample(8),
      location                   : Sample(5),
      optionDelta                : OptionDelta,
      timeToExpiration           : TimeToExpiration,
      riskFreeRate               : RiskFreeRate,
      securityId                 : Sample(4),
      lastQty                    : Sample(4),
      cumQty                     : Sample(4),
      sideTradeId                : Sample(4),
      tradeDate                  : Sample(2),
      ordStatusTrd               : Sample(1),
      ordTypeOptional            : Sample(1),
      side                       : Sample(1),
      possRetransFlag            : Sample(1),
      settlDate                  : Sample(2),
      calculatedCcyLastQty       : CalculatedCcyLastQty2,
      grossTradeAmt              : GrossTradeAmt2,
      fillsGroups                : FillsGroups3,
      spreadLegOrderEventsGroups : SpreadLegOrderEventsGroups ]

EncodeExecutionReportTradeSpreadLeg(message) ==
    message.seqNum
        \o message.uuid
        \o message.execId
        \o message.senderId
        \o message.clordid
        \o EncodeVolatility(message.volatility)
        \o message.partyDetailsListReqId
        \o message.lastPx
        \o message.orderId
        \o message.underlyingPx
        \o message.transactTime
        \o message.sendingTimeEpoch
        \o message.secExecId
        \o message.location
        \o EncodeOptionDelta(message.optionDelta)
        \o EncodeTimeToExpiration(message.timeToExpiration)
        \o EncodeRiskFreeRate(message.riskFreeRate)
        \o message.securityId
        \o message.lastQty
        \o message.cumQty
        \o message.sideTradeId
        \o message.tradeDate
        \o message.ordStatusTrd
        \o message.ordTypeOptional
        \o message.side
        \o message.possRetransFlag
        \o message.settlDate
        \o EncodeCalculatedCcyLastQty2(message.calculatedCcyLastQty)
        \o EncodeGrossTradeAmt2(message.grossTradeAmt)
        \o EncodeFillsGroups3(message.fillsGroups)
        \o EncodeSpreadLegOrderEventsGroups(message.spreadLegOrderEventsGroups)

DecodeExecutionReportTradeSpreadLeg(bytes) ==
    LET seqNum == ReadBytes(bytes, 4) IN IF ~seqNum.ok THEN Fail ELSE
    LET uuid == ReadBytes(seqNum.rest, 8) IN IF ~uuid.ok THEN Fail ELSE
    LET execId == ReadBytes(uuid.rest, 40) IN IF ~execId.ok THEN Fail ELSE
    LET senderId == ReadBytes(execId.rest, 20) IN IF ~senderId.ok THEN Fail ELSE
    LET clordid == ReadBytes(senderId.rest, 20) IN IF ~clordid.ok THEN Fail ELSE
    LET volatility == DecodeVolatility(clordid.rest) IN IF ~volatility.ok THEN Fail ELSE
    LET partyDetailsListReqId == ReadBytes(volatility.rest, 8) IN IF ~partyDetailsListReqId.ok THEN Fail ELSE
    LET lastPx == ReadBytes(partyDetailsListReqId.rest, 8) IN IF ~lastPx.ok THEN Fail ELSE
    LET orderId == ReadBytes(lastPx.rest, 8) IN IF ~orderId.ok THEN Fail ELSE
    LET underlyingPx == ReadBytes(orderId.rest, 8) IN IF ~underlyingPx.ok THEN Fail ELSE
    LET transactTime == ReadBytes(underlyingPx.rest, 8) IN IF ~transactTime.ok THEN Fail ELSE
    LET sendingTimeEpoch == ReadBytes(transactTime.rest, 8) IN IF ~sendingTimeEpoch.ok THEN Fail ELSE
    LET secExecId == ReadBytes(sendingTimeEpoch.rest, 8) IN IF ~secExecId.ok THEN Fail ELSE
    LET location == ReadBytes(secExecId.rest, 5) IN IF ~location.ok THEN Fail ELSE
    LET optionDelta == DecodeOptionDelta(location.rest) IN IF ~optionDelta.ok THEN Fail ELSE
    LET timeToExpiration == DecodeTimeToExpiration(optionDelta.rest) IN IF ~timeToExpiration.ok THEN Fail ELSE
    LET riskFreeRate == DecodeRiskFreeRate(timeToExpiration.rest) IN IF ~riskFreeRate.ok THEN Fail ELSE
    LET securityId == ReadBytes(riskFreeRate.rest, 4) IN IF ~securityId.ok THEN Fail ELSE
    LET lastQty == ReadBytes(securityId.rest, 4) IN IF ~lastQty.ok THEN Fail ELSE
    LET cumQty == ReadBytes(lastQty.rest, 4) IN IF ~cumQty.ok THEN Fail ELSE
    LET sideTradeId == ReadBytes(cumQty.rest, 4) IN IF ~sideTradeId.ok THEN Fail ELSE
    LET tradeDate == ReadBytes(sideTradeId.rest, 2) IN IF ~tradeDate.ok THEN Fail ELSE
    LET ordStatusTrd == ReadBytes(tradeDate.rest, 1) IN IF ~ordStatusTrd.ok THEN Fail ELSE
    LET ordTypeOptional == ReadBytes(ordStatusTrd.rest, 1) IN IF ~ordTypeOptional.ok THEN Fail ELSE
    LET side == ReadBytes(ordTypeOptional.rest, 1) IN IF ~side.ok THEN Fail ELSE
    LET possRetransFlag == ReadBytes(side.rest, 1) IN IF ~possRetransFlag.ok THEN Fail ELSE
    LET settlDate == ReadBytes(possRetransFlag.rest, 2) IN IF ~settlDate.ok THEN Fail ELSE
    LET calculatedCcyLastQty == DecodeCalculatedCcyLastQty2(settlDate.rest) IN IF ~calculatedCcyLastQty.ok THEN Fail ELSE
    LET grossTradeAmt == DecodeGrossTradeAmt2(calculatedCcyLastQty.rest) IN IF ~grossTradeAmt.ok THEN Fail ELSE
    LET fillsGroups == DecodeFillsGroups3(grossTradeAmt.rest) IN IF ~fillsGroups.ok THEN Fail ELSE
    LET spreadLegOrderEventsGroups == DecodeSpreadLegOrderEventsGroups(fillsGroups.rest) IN IF ~spreadLegOrderEventsGroups.ok THEN Fail ELSE
    Ok([ seqNum                     |-> seqNum.value,
         uuid                       |-> uuid.value,
         execId                     |-> execId.value,
         senderId                   |-> senderId.value,
         clordid                    |-> clordid.value,
         volatility                 |-> volatility.value,
         partyDetailsListReqId      |-> partyDetailsListReqId.value,
         lastPx                     |-> lastPx.value,
         orderId                    |-> orderId.value,
         underlyingPx               |-> underlyingPx.value,
         transactTime               |-> transactTime.value,
         sendingTimeEpoch           |-> sendingTimeEpoch.value,
         secExecId                  |-> secExecId.value,
         location                   |-> location.value,
         optionDelta                |-> optionDelta.value,
         timeToExpiration           |-> timeToExpiration.value,
         riskFreeRate               |-> riskFreeRate.value,
         securityId                 |-> securityId.value,
         lastQty                    |-> lastQty.value,
         cumQty                     |-> cumQty.value,
         sideTradeId                |-> sideTradeId.value,
         tradeDate                  |-> tradeDate.value,
         ordStatusTrd               |-> ordStatusTrd.value,
         ordTypeOptional            |-> ordTypeOptional.value,
         side                       |-> side.value,
         possRetransFlag            |-> possRetransFlag.value,
         settlDate                  |-> settlDate.value,
         calculatedCcyLastQty       |-> calculatedCcyLastQty.value,
         grossTradeAmt              |-> grossTradeAmt.value,
         fillsGroups                |-> fillsGroups.value,
         spreadLegOrderEventsGroups |-> spreadLegOrderEventsGroups.value ], spreadLegOrderEventsGroups.rest)

ZeroExecutionReportTradeSpreadLeg ==
    [ seqNum                     |-> [i \in 1 .. 4 |-> 0],
      uuid                       |-> [i \in 1 .. 8 |-> 0],
      execId                     |-> [i \in 1 .. 40 |-> 0],
      senderId                   |-> [i \in 1 .. 20 |-> 0],
      clordid                    |-> [i \in 1 .. 20 |-> 0],
      volatility                 |-> ZeroVolatility,
      partyDetailsListReqId      |-> [i \in 1 .. 8 |-> 0],
      lastPx                     |-> [i \in 1 .. 8 |-> 0],
      orderId                    |-> [i \in 1 .. 8 |-> 0],
      underlyingPx               |-> [i \in 1 .. 8 |-> 0],
      transactTime               |-> [i \in 1 .. 8 |-> 0],
      sendingTimeEpoch           |-> [i \in 1 .. 8 |-> 0],
      secExecId                  |-> [i \in 1 .. 8 |-> 0],
      location                   |-> [i \in 1 .. 5 |-> 0],
      optionDelta                |-> ZeroOptionDelta,
      timeToExpiration           |-> ZeroTimeToExpiration,
      riskFreeRate               |-> ZeroRiskFreeRate,
      securityId                 |-> [i \in 1 .. 4 |-> 0],
      lastQty                    |-> [i \in 1 .. 4 |-> 0],
      cumQty                     |-> [i \in 1 .. 4 |-> 0],
      sideTradeId                |-> [i \in 1 .. 4 |-> 0],
      tradeDate                  |-> [i \in 1 .. 2 |-> 0],
      ordStatusTrd               |-> [i \in 1 .. 1 |-> 0],
      ordTypeOptional            |-> [i \in 1 .. 1 |-> 0],
      side                       |-> [i \in 1 .. 1 |-> 0],
      possRetransFlag            |-> [i \in 1 .. 1 |-> 0],
      settlDate                  |-> [i \in 1 .. 2 |-> 0],
      calculatedCcyLastQty       |-> ZeroCalculatedCcyLastQty2,
      grossTradeAmt              |-> ZeroGrossTradeAmt2,
      fillsGroups                |-> ZeroFillsGroups3,
      spreadLegOrderEventsGroups |-> ZeroSpreadLegOrderEventsGroups ]

(* Execution Report Trade Spread Leg at zero, then each field in turn at the values it is checked at *)
CheckedExecutionReportTradeSpreadLeg ==
    { ZeroExecutionReportTradeSpreadLeg }
        \cup { [ZeroExecutionReportTradeSpreadLeg EXCEPT !.seqNum = one] : one \in Sample(4) }
        \cup { [ZeroExecutionReportTradeSpreadLeg EXCEPT !.uuid = one] : one \in Sample(8) }
        \cup { [ZeroExecutionReportTradeSpreadLeg EXCEPT !.execId = one] : one \in Sample(40) }
        \cup { [ZeroExecutionReportTradeSpreadLeg EXCEPT !.senderId = one] : one \in Sample(20) }
        \cup { [ZeroExecutionReportTradeSpreadLeg EXCEPT !.clordid = one] : one \in Sample(20) }
        \cup { [ZeroExecutionReportTradeSpreadLeg EXCEPT !.volatility = one] : one \in CheckedVolatility }
        \cup { [ZeroExecutionReportTradeSpreadLeg EXCEPT !.partyDetailsListReqId = one] : one \in Sample(8) }
        \cup { [ZeroExecutionReportTradeSpreadLeg EXCEPT !.lastPx = one] : one \in Sample(8) }
        \cup { [ZeroExecutionReportTradeSpreadLeg EXCEPT !.orderId = one] : one \in Sample(8) }
        \cup { [ZeroExecutionReportTradeSpreadLeg EXCEPT !.underlyingPx = one] : one \in Sample(8) }
        \cup { [ZeroExecutionReportTradeSpreadLeg EXCEPT !.transactTime = one] : one \in Sample(8) }
        \cup { [ZeroExecutionReportTradeSpreadLeg EXCEPT !.sendingTimeEpoch = one] : one \in Sample(8) }
        \cup { [ZeroExecutionReportTradeSpreadLeg EXCEPT !.secExecId = one] : one \in Sample(8) }
        \cup { [ZeroExecutionReportTradeSpreadLeg EXCEPT !.location = one] : one \in Sample(5) }
        \cup { [ZeroExecutionReportTradeSpreadLeg EXCEPT !.optionDelta = one] : one \in CheckedOptionDelta }
        \cup { [ZeroExecutionReportTradeSpreadLeg EXCEPT !.timeToExpiration = one] : one \in CheckedTimeToExpiration }
        \cup { [ZeroExecutionReportTradeSpreadLeg EXCEPT !.riskFreeRate = one] : one \in CheckedRiskFreeRate }
        \cup { [ZeroExecutionReportTradeSpreadLeg EXCEPT !.securityId = one] : one \in Sample(4) }
        \cup { [ZeroExecutionReportTradeSpreadLeg EXCEPT !.lastQty = one] : one \in Sample(4) }
        \cup { [ZeroExecutionReportTradeSpreadLeg EXCEPT !.cumQty = one] : one \in Sample(4) }
        \cup { [ZeroExecutionReportTradeSpreadLeg EXCEPT !.sideTradeId = one] : one \in Sample(4) }
        \cup { [ZeroExecutionReportTradeSpreadLeg EXCEPT !.tradeDate = one] : one \in Sample(2) }
        \cup { [ZeroExecutionReportTradeSpreadLeg EXCEPT !.ordStatusTrd = one] : one \in Sample(1) }
        \cup { [ZeroExecutionReportTradeSpreadLeg EXCEPT !.ordTypeOptional = one] : one \in Sample(1) }
        \cup { [ZeroExecutionReportTradeSpreadLeg EXCEPT !.side = one] : one \in Sample(1) }
        \cup { [ZeroExecutionReportTradeSpreadLeg EXCEPT !.possRetransFlag = one] : one \in Sample(1) }
        \cup { [ZeroExecutionReportTradeSpreadLeg EXCEPT !.settlDate = one] : one \in Sample(2) }
        \cup { [ZeroExecutionReportTradeSpreadLeg EXCEPT !.calculatedCcyLastQty = one] : one \in CheckedCalculatedCcyLastQty2 }
        \cup { [ZeroExecutionReportTradeSpreadLeg EXCEPT !.grossTradeAmt = one] : one \in CheckedGrossTradeAmt2 }
        \cup { [ZeroExecutionReportTradeSpreadLeg EXCEPT !.fillsGroups = one] : one \in CheckedFillsGroups3 }
        \cup { [ZeroExecutionReportTradeSpreadLeg EXCEPT !.spreadLegOrderEventsGroups = one] : one \in CheckedSpreadLegOrderEventsGroups }

(***************************************************************************)
(* Execution Report Modify: 226 bytes                                      *)
(***************************************************************************)

ExecutionReportModify ==
    [ seqNum                : Sample(4),
      uuid                  : Sample(8),
      execId                : Sample(40),
      senderId              : Sample(20),
      clordid               : Sample(20),
      partyDetailsListReqId : Sample(8),
      orderId               : Sample(8),
      price                 : Sample(8),
      stopPx                : Sample(8),
      transactTime          : Sample(8),
      sendingTimeEpoch      : Sample(8),
      orderRequestId        : Sample(8),
      crossIdOptional       : Sample(8),
      hostCrossId           : Sample(8),
      location              : Sample(5),
      securityId            : Sample(4),
      orderQty              : Sample(4),
      cumQty                : Sample(4),
      leaves                : Sample(4),
      minQty                : Sample(4),
      displayQty            : Sample(4),
      expireDate            : Sample(2),
      delayDuration         : Sample(2),
      ordTypeOptional       : Sample(1),
      side                  : Sample(1),
      timeInForce           : Sample(1),
      manualOrderIndicator  : Sample(1),
      possRetransFlag       : Sample(1),
      splitMsg              : Sample(1),
      crossTypeOptional     : Sample(1),
      execInst              : Sample(1),
      executionMode         : Sample(1),
      liquidityFlag         : Sample(1),
      managedOrder          : Sample(1),
      shortSaleType         : Sample(1),
      delayToTime           : Sample(8),
      discretionPrice       : Sample(8),
      priorityIndicator     : Sample(1) ]

EncodeExecutionReportModify(message) ==
    message.seqNum
        \o message.uuid
        \o message.execId
        \o message.senderId
        \o message.clordid
        \o message.partyDetailsListReqId
        \o message.orderId
        \o message.price
        \o message.stopPx
        \o message.transactTime
        \o message.sendingTimeEpoch
        \o message.orderRequestId
        \o message.crossIdOptional
        \o message.hostCrossId
        \o message.location
        \o message.securityId
        \o message.orderQty
        \o message.cumQty
        \o message.leaves
        \o message.minQty
        \o message.displayQty
        \o message.expireDate
        \o message.delayDuration
        \o message.ordTypeOptional
        \o message.side
        \o message.timeInForce
        \o message.manualOrderIndicator
        \o message.possRetransFlag
        \o message.splitMsg
        \o message.crossTypeOptional
        \o message.execInst
        \o message.executionMode
        \o message.liquidityFlag
        \o message.managedOrder
        \o message.shortSaleType
        \o message.delayToTime
        \o message.discretionPrice
        \o message.priorityIndicator

DecodeExecutionReportModify(bytes) ==
    LET seqNum == ReadBytes(bytes, 4) IN IF ~seqNum.ok THEN Fail ELSE
    LET uuid == ReadBytes(seqNum.rest, 8) IN IF ~uuid.ok THEN Fail ELSE
    LET execId == ReadBytes(uuid.rest, 40) IN IF ~execId.ok THEN Fail ELSE
    LET senderId == ReadBytes(execId.rest, 20) IN IF ~senderId.ok THEN Fail ELSE
    LET clordid == ReadBytes(senderId.rest, 20) IN IF ~clordid.ok THEN Fail ELSE
    LET partyDetailsListReqId == ReadBytes(clordid.rest, 8) IN IF ~partyDetailsListReqId.ok THEN Fail ELSE
    LET orderId == ReadBytes(partyDetailsListReqId.rest, 8) IN IF ~orderId.ok THEN Fail ELSE
    LET price == ReadBytes(orderId.rest, 8) IN IF ~price.ok THEN Fail ELSE
    LET stopPx == ReadBytes(price.rest, 8) IN IF ~stopPx.ok THEN Fail ELSE
    LET transactTime == ReadBytes(stopPx.rest, 8) IN IF ~transactTime.ok THEN Fail ELSE
    LET sendingTimeEpoch == ReadBytes(transactTime.rest, 8) IN IF ~sendingTimeEpoch.ok THEN Fail ELSE
    LET orderRequestId == ReadBytes(sendingTimeEpoch.rest, 8) IN IF ~orderRequestId.ok THEN Fail ELSE
    LET crossIdOptional == ReadBytes(orderRequestId.rest, 8) IN IF ~crossIdOptional.ok THEN Fail ELSE
    LET hostCrossId == ReadBytes(crossIdOptional.rest, 8) IN IF ~hostCrossId.ok THEN Fail ELSE
    LET location == ReadBytes(hostCrossId.rest, 5) IN IF ~location.ok THEN Fail ELSE
    LET securityId == ReadBytes(location.rest, 4) IN IF ~securityId.ok THEN Fail ELSE
    LET orderQty == ReadBytes(securityId.rest, 4) IN IF ~orderQty.ok THEN Fail ELSE
    LET cumQty == ReadBytes(orderQty.rest, 4) IN IF ~cumQty.ok THEN Fail ELSE
    LET leaves == ReadBytes(cumQty.rest, 4) IN IF ~leaves.ok THEN Fail ELSE
    LET minQty == ReadBytes(leaves.rest, 4) IN IF ~minQty.ok THEN Fail ELSE
    LET displayQty == ReadBytes(minQty.rest, 4) IN IF ~displayQty.ok THEN Fail ELSE
    LET expireDate == ReadBytes(displayQty.rest, 2) IN IF ~expireDate.ok THEN Fail ELSE
    LET delayDuration == ReadBytes(expireDate.rest, 2) IN IF ~delayDuration.ok THEN Fail ELSE
    LET ordTypeOptional == ReadBytes(delayDuration.rest, 1) IN IF ~ordTypeOptional.ok THEN Fail ELSE
    LET side == ReadBytes(ordTypeOptional.rest, 1) IN IF ~side.ok THEN Fail ELSE
    LET timeInForce == ReadBytes(side.rest, 1) IN IF ~timeInForce.ok THEN Fail ELSE
    LET manualOrderIndicator == ReadBytes(timeInForce.rest, 1) IN IF ~manualOrderIndicator.ok THEN Fail ELSE
    LET possRetransFlag == ReadBytes(manualOrderIndicator.rest, 1) IN IF ~possRetransFlag.ok THEN Fail ELSE
    LET splitMsg == ReadBytes(possRetransFlag.rest, 1) IN IF ~splitMsg.ok THEN Fail ELSE
    LET crossTypeOptional == ReadBytes(splitMsg.rest, 1) IN IF ~crossTypeOptional.ok THEN Fail ELSE
    LET execInst == ReadBytes(crossTypeOptional.rest, 1) IN IF ~execInst.ok THEN Fail ELSE
    LET executionMode == ReadBytes(execInst.rest, 1) IN IF ~executionMode.ok THEN Fail ELSE
    LET liquidityFlag == ReadBytes(executionMode.rest, 1) IN IF ~liquidityFlag.ok THEN Fail ELSE
    LET managedOrder == ReadBytes(liquidityFlag.rest, 1) IN IF ~managedOrder.ok THEN Fail ELSE
    LET shortSaleType == ReadBytes(managedOrder.rest, 1) IN IF ~shortSaleType.ok THEN Fail ELSE
    LET delayToTime == ReadBytes(shortSaleType.rest, 8) IN IF ~delayToTime.ok THEN Fail ELSE
    LET discretionPrice == ReadBytes(delayToTime.rest, 8) IN IF ~discretionPrice.ok THEN Fail ELSE
    LET priorityIndicator == ReadBytes(discretionPrice.rest, 1) IN IF ~priorityIndicator.ok THEN Fail ELSE
    Ok([ seqNum                |-> seqNum.value,
         uuid                  |-> uuid.value,
         execId                |-> execId.value,
         senderId              |-> senderId.value,
         clordid               |-> clordid.value,
         partyDetailsListReqId |-> partyDetailsListReqId.value,
         orderId               |-> orderId.value,
         price                 |-> price.value,
         stopPx                |-> stopPx.value,
         transactTime          |-> transactTime.value,
         sendingTimeEpoch      |-> sendingTimeEpoch.value,
         orderRequestId        |-> orderRequestId.value,
         crossIdOptional       |-> crossIdOptional.value,
         hostCrossId           |-> hostCrossId.value,
         location              |-> location.value,
         securityId            |-> securityId.value,
         orderQty              |-> orderQty.value,
         cumQty                |-> cumQty.value,
         leaves                |-> leaves.value,
         minQty                |-> minQty.value,
         displayQty            |-> displayQty.value,
         expireDate            |-> expireDate.value,
         delayDuration         |-> delayDuration.value,
         ordTypeOptional       |-> ordTypeOptional.value,
         side                  |-> side.value,
         timeInForce           |-> timeInForce.value,
         manualOrderIndicator  |-> manualOrderIndicator.value,
         possRetransFlag       |-> possRetransFlag.value,
         splitMsg              |-> splitMsg.value,
         crossTypeOptional     |-> crossTypeOptional.value,
         execInst              |-> execInst.value,
         executionMode         |-> executionMode.value,
         liquidityFlag         |-> liquidityFlag.value,
         managedOrder          |-> managedOrder.value,
         shortSaleType         |-> shortSaleType.value,
         delayToTime           |-> delayToTime.value,
         discretionPrice       |-> discretionPrice.value,
         priorityIndicator     |-> priorityIndicator.value ], priorityIndicator.rest)

ZeroExecutionReportModify ==
    [ seqNum                |-> [i \in 1 .. 4 |-> 0],
      uuid                  |-> [i \in 1 .. 8 |-> 0],
      execId                |-> [i \in 1 .. 40 |-> 0],
      senderId              |-> [i \in 1 .. 20 |-> 0],
      clordid               |-> [i \in 1 .. 20 |-> 0],
      partyDetailsListReqId |-> [i \in 1 .. 8 |-> 0],
      orderId               |-> [i \in 1 .. 8 |-> 0],
      price                 |-> [i \in 1 .. 8 |-> 0],
      stopPx                |-> [i \in 1 .. 8 |-> 0],
      transactTime          |-> [i \in 1 .. 8 |-> 0],
      sendingTimeEpoch      |-> [i \in 1 .. 8 |-> 0],
      orderRequestId        |-> [i \in 1 .. 8 |-> 0],
      crossIdOptional       |-> [i \in 1 .. 8 |-> 0],
      hostCrossId           |-> [i \in 1 .. 8 |-> 0],
      location              |-> [i \in 1 .. 5 |-> 0],
      securityId            |-> [i \in 1 .. 4 |-> 0],
      orderQty              |-> [i \in 1 .. 4 |-> 0],
      cumQty                |-> [i \in 1 .. 4 |-> 0],
      leaves                |-> [i \in 1 .. 4 |-> 0],
      minQty                |-> [i \in 1 .. 4 |-> 0],
      displayQty            |-> [i \in 1 .. 4 |-> 0],
      expireDate            |-> [i \in 1 .. 2 |-> 0],
      delayDuration         |-> [i \in 1 .. 2 |-> 0],
      ordTypeOptional       |-> [i \in 1 .. 1 |-> 0],
      side                  |-> [i \in 1 .. 1 |-> 0],
      timeInForce           |-> [i \in 1 .. 1 |-> 0],
      manualOrderIndicator  |-> [i \in 1 .. 1 |-> 0],
      possRetransFlag       |-> [i \in 1 .. 1 |-> 0],
      splitMsg              |-> [i \in 1 .. 1 |-> 0],
      crossTypeOptional     |-> [i \in 1 .. 1 |-> 0],
      execInst              |-> [i \in 1 .. 1 |-> 0],
      executionMode         |-> [i \in 1 .. 1 |-> 0],
      liquidityFlag         |-> [i \in 1 .. 1 |-> 0],
      managedOrder          |-> [i \in 1 .. 1 |-> 0],
      shortSaleType         |-> [i \in 1 .. 1 |-> 0],
      delayToTime           |-> [i \in 1 .. 8 |-> 0],
      discretionPrice       |-> [i \in 1 .. 8 |-> 0],
      priorityIndicator     |-> [i \in 1 .. 1 |-> 0] ]

(* Execution Report Modify at zero, then each field in turn at the values it is checked at *)
CheckedExecutionReportModify ==
    { ZeroExecutionReportModify }
        \cup { [ZeroExecutionReportModify EXCEPT !.seqNum = one] : one \in Sample(4) }
        \cup { [ZeroExecutionReportModify EXCEPT !.uuid = one] : one \in Sample(8) }
        \cup { [ZeroExecutionReportModify EXCEPT !.execId = one] : one \in Sample(40) }
        \cup { [ZeroExecutionReportModify EXCEPT !.senderId = one] : one \in Sample(20) }
        \cup { [ZeroExecutionReportModify EXCEPT !.clordid = one] : one \in Sample(20) }
        \cup { [ZeroExecutionReportModify EXCEPT !.partyDetailsListReqId = one] : one \in Sample(8) }
        \cup { [ZeroExecutionReportModify EXCEPT !.orderId = one] : one \in Sample(8) }
        \cup { [ZeroExecutionReportModify EXCEPT !.price = one] : one \in Sample(8) }
        \cup { [ZeroExecutionReportModify EXCEPT !.stopPx = one] : one \in Sample(8) }
        \cup { [ZeroExecutionReportModify EXCEPT !.transactTime = one] : one \in Sample(8) }
        \cup { [ZeroExecutionReportModify EXCEPT !.sendingTimeEpoch = one] : one \in Sample(8) }
        \cup { [ZeroExecutionReportModify EXCEPT !.orderRequestId = one] : one \in Sample(8) }
        \cup { [ZeroExecutionReportModify EXCEPT !.crossIdOptional = one] : one \in Sample(8) }
        \cup { [ZeroExecutionReportModify EXCEPT !.hostCrossId = one] : one \in Sample(8) }
        \cup { [ZeroExecutionReportModify EXCEPT !.location = one] : one \in Sample(5) }
        \cup { [ZeroExecutionReportModify EXCEPT !.securityId = one] : one \in Sample(4) }
        \cup { [ZeroExecutionReportModify EXCEPT !.orderQty = one] : one \in Sample(4) }
        \cup { [ZeroExecutionReportModify EXCEPT !.cumQty = one] : one \in Sample(4) }
        \cup { [ZeroExecutionReportModify EXCEPT !.leaves = one] : one \in Sample(4) }
        \cup { [ZeroExecutionReportModify EXCEPT !.minQty = one] : one \in Sample(4) }
        \cup { [ZeroExecutionReportModify EXCEPT !.displayQty = one] : one \in Sample(4) }
        \cup { [ZeroExecutionReportModify EXCEPT !.expireDate = one] : one \in Sample(2) }
        \cup { [ZeroExecutionReportModify EXCEPT !.delayDuration = one] : one \in Sample(2) }
        \cup { [ZeroExecutionReportModify EXCEPT !.ordTypeOptional = one] : one \in Sample(1) }
        \cup { [ZeroExecutionReportModify EXCEPT !.side = one] : one \in Sample(1) }
        \cup { [ZeroExecutionReportModify EXCEPT !.timeInForce = one] : one \in Sample(1) }
        \cup { [ZeroExecutionReportModify EXCEPT !.manualOrderIndicator = one] : one \in Sample(1) }
        \cup { [ZeroExecutionReportModify EXCEPT !.possRetransFlag = one] : one \in Sample(1) }
        \cup { [ZeroExecutionReportModify EXCEPT !.splitMsg = one] : one \in Sample(1) }
        \cup { [ZeroExecutionReportModify EXCEPT !.crossTypeOptional = one] : one \in Sample(1) }
        \cup { [ZeroExecutionReportModify EXCEPT !.execInst = one] : one \in Sample(1) }
        \cup { [ZeroExecutionReportModify EXCEPT !.executionMode = one] : one \in Sample(1) }
        \cup { [ZeroExecutionReportModify EXCEPT !.liquidityFlag = one] : one \in Sample(1) }
        \cup { [ZeroExecutionReportModify EXCEPT !.managedOrder = one] : one \in Sample(1) }
        \cup { [ZeroExecutionReportModify EXCEPT !.shortSaleType = one] : one \in Sample(1) }
        \cup { [ZeroExecutionReportModify EXCEPT !.delayToTime = one] : one \in Sample(8) }
        \cup { [ZeroExecutionReportModify EXCEPT !.discretionPrice = one] : one \in Sample(8) }
        \cup { [ZeroExecutionReportModify EXCEPT !.priorityIndicator = one] : one \in Sample(1) }

(***************************************************************************)
(* Execution Report Status: 513 bytes                                      *)
(***************************************************************************)

ExecutionReportStatus ==
    [ seqNum                  : Sample(4),
      uuid                    : Sample(8),
      text                    : Sample(256),
      execId                  : Sample(40),
      senderId                : Sample(20),
      clordid                 : Sample(20),
      partyDetailsListReqId   : Sample(8),
      orderId                 : Sample(8),
      priceOptional           : Sample(8),
      stopPx                  : Sample(8),
      transactTime            : Sample(8),
      sendingTimeEpoch        : Sample(8),
      orderRequestId          : Sample(8),
      ordStatusReqIdOptional  : Sample(8),
      massStatusReqIdOptional : Sample(8),
      crossIdOptional         : Sample(8),
      hostCrossId             : Sample(8),
      location                : Sample(5),
      securityId              : Sample(4),
      orderQty                : Sample(4),
      cumQty                  : Sample(4),
      leaves                  : Sample(4),
      minQty                  : Sample(4),
      displayQty              : Sample(4),
      expireDate              : Sample(2),
      ordStatus               : Sample(1),
      ordTypeOptional         : Sample(1),
      side                    : Sample(1),
      timeInForce             : Sample(1),
      manualOrderIndicator    : Sample(1),
      possRetransFlag         : Sample(1),
      lastRptRequested        : Sample(1),
      crossTypeOptional       : Sample(1),
      execInst                : Sample(1),
      executionMode           : Sample(1),
      liquidityFlag           : Sample(1),
      managedOrder            : Sample(1),
      shortSaleType           : Sample(1),
      discretionPrice         : Sample(8),
      reservationPrice        : Sample(8),
      priorityIndicator       : Sample(1),
      origOrderUser           : Sample(8),
      cancelText              : Sample(8) ]

EncodeExecutionReportStatus(message) ==
    message.seqNum
        \o message.uuid
        \o message.text
        \o message.execId
        \o message.senderId
        \o message.clordid
        \o message.partyDetailsListReqId
        \o message.orderId
        \o message.priceOptional
        \o message.stopPx
        \o message.transactTime
        \o message.sendingTimeEpoch
        \o message.orderRequestId
        \o message.ordStatusReqIdOptional
        \o message.massStatusReqIdOptional
        \o message.crossIdOptional
        \o message.hostCrossId
        \o message.location
        \o message.securityId
        \o message.orderQty
        \o message.cumQty
        \o message.leaves
        \o message.minQty
        \o message.displayQty
        \o message.expireDate
        \o message.ordStatus
        \o message.ordTypeOptional
        \o message.side
        \o message.timeInForce
        \o message.manualOrderIndicator
        \o message.possRetransFlag
        \o message.lastRptRequested
        \o message.crossTypeOptional
        \o message.execInst
        \o message.executionMode
        \o message.liquidityFlag
        \o message.managedOrder
        \o message.shortSaleType
        \o message.discretionPrice
        \o message.reservationPrice
        \o message.priorityIndicator
        \o message.origOrderUser
        \o message.cancelText

DecodeExecutionReportStatus(bytes) ==
    LET seqNum == ReadBytes(bytes, 4) IN IF ~seqNum.ok THEN Fail ELSE
    LET uuid == ReadBytes(seqNum.rest, 8) IN IF ~uuid.ok THEN Fail ELSE
    LET text == ReadBytes(uuid.rest, 256) IN IF ~text.ok THEN Fail ELSE
    LET execId == ReadBytes(text.rest, 40) IN IF ~execId.ok THEN Fail ELSE
    LET senderId == ReadBytes(execId.rest, 20) IN IF ~senderId.ok THEN Fail ELSE
    LET clordid == ReadBytes(senderId.rest, 20) IN IF ~clordid.ok THEN Fail ELSE
    LET partyDetailsListReqId == ReadBytes(clordid.rest, 8) IN IF ~partyDetailsListReqId.ok THEN Fail ELSE
    LET orderId == ReadBytes(partyDetailsListReqId.rest, 8) IN IF ~orderId.ok THEN Fail ELSE
    LET priceOptional == ReadBytes(orderId.rest, 8) IN IF ~priceOptional.ok THEN Fail ELSE
    LET stopPx == ReadBytes(priceOptional.rest, 8) IN IF ~stopPx.ok THEN Fail ELSE
    LET transactTime == ReadBytes(stopPx.rest, 8) IN IF ~transactTime.ok THEN Fail ELSE
    LET sendingTimeEpoch == ReadBytes(transactTime.rest, 8) IN IF ~sendingTimeEpoch.ok THEN Fail ELSE
    LET orderRequestId == ReadBytes(sendingTimeEpoch.rest, 8) IN IF ~orderRequestId.ok THEN Fail ELSE
    LET ordStatusReqIdOptional == ReadBytes(orderRequestId.rest, 8) IN IF ~ordStatusReqIdOptional.ok THEN Fail ELSE
    LET massStatusReqIdOptional == ReadBytes(ordStatusReqIdOptional.rest, 8) IN IF ~massStatusReqIdOptional.ok THEN Fail ELSE
    LET crossIdOptional == ReadBytes(massStatusReqIdOptional.rest, 8) IN IF ~crossIdOptional.ok THEN Fail ELSE
    LET hostCrossId == ReadBytes(crossIdOptional.rest, 8) IN IF ~hostCrossId.ok THEN Fail ELSE
    LET location == ReadBytes(hostCrossId.rest, 5) IN IF ~location.ok THEN Fail ELSE
    LET securityId == ReadBytes(location.rest, 4) IN IF ~securityId.ok THEN Fail ELSE
    LET orderQty == ReadBytes(securityId.rest, 4) IN IF ~orderQty.ok THEN Fail ELSE
    LET cumQty == ReadBytes(orderQty.rest, 4) IN IF ~cumQty.ok THEN Fail ELSE
    LET leaves == ReadBytes(cumQty.rest, 4) IN IF ~leaves.ok THEN Fail ELSE
    LET minQty == ReadBytes(leaves.rest, 4) IN IF ~minQty.ok THEN Fail ELSE
    LET displayQty == ReadBytes(minQty.rest, 4) IN IF ~displayQty.ok THEN Fail ELSE
    LET expireDate == ReadBytes(displayQty.rest, 2) IN IF ~expireDate.ok THEN Fail ELSE
    LET ordStatus == ReadBytes(expireDate.rest, 1) IN IF ~ordStatus.ok THEN Fail ELSE
    LET ordTypeOptional == ReadBytes(ordStatus.rest, 1) IN IF ~ordTypeOptional.ok THEN Fail ELSE
    LET side == ReadBytes(ordTypeOptional.rest, 1) IN IF ~side.ok THEN Fail ELSE
    LET timeInForce == ReadBytes(side.rest, 1) IN IF ~timeInForce.ok THEN Fail ELSE
    LET manualOrderIndicator == ReadBytes(timeInForce.rest, 1) IN IF ~manualOrderIndicator.ok THEN Fail ELSE
    LET possRetransFlag == ReadBytes(manualOrderIndicator.rest, 1) IN IF ~possRetransFlag.ok THEN Fail ELSE
    LET lastRptRequested == ReadBytes(possRetransFlag.rest, 1) IN IF ~lastRptRequested.ok THEN Fail ELSE
    LET crossTypeOptional == ReadBytes(lastRptRequested.rest, 1) IN IF ~crossTypeOptional.ok THEN Fail ELSE
    LET execInst == ReadBytes(crossTypeOptional.rest, 1) IN IF ~execInst.ok THEN Fail ELSE
    LET executionMode == ReadBytes(execInst.rest, 1) IN IF ~executionMode.ok THEN Fail ELSE
    LET liquidityFlag == ReadBytes(executionMode.rest, 1) IN IF ~liquidityFlag.ok THEN Fail ELSE
    LET managedOrder == ReadBytes(liquidityFlag.rest, 1) IN IF ~managedOrder.ok THEN Fail ELSE
    LET shortSaleType == ReadBytes(managedOrder.rest, 1) IN IF ~shortSaleType.ok THEN Fail ELSE
    LET discretionPrice == ReadBytes(shortSaleType.rest, 8) IN IF ~discretionPrice.ok THEN Fail ELSE
    LET reservationPrice == ReadBytes(discretionPrice.rest, 8) IN IF ~reservationPrice.ok THEN Fail ELSE
    LET priorityIndicator == ReadBytes(reservationPrice.rest, 1) IN IF ~priorityIndicator.ok THEN Fail ELSE
    LET origOrderUser == ReadBytes(priorityIndicator.rest, 8) IN IF ~origOrderUser.ok THEN Fail ELSE
    LET cancelText == ReadBytes(origOrderUser.rest, 8) IN IF ~cancelText.ok THEN Fail ELSE
    Ok([ seqNum                  |-> seqNum.value,
         uuid                    |-> uuid.value,
         text                    |-> text.value,
         execId                  |-> execId.value,
         senderId                |-> senderId.value,
         clordid                 |-> clordid.value,
         partyDetailsListReqId   |-> partyDetailsListReqId.value,
         orderId                 |-> orderId.value,
         priceOptional           |-> priceOptional.value,
         stopPx                  |-> stopPx.value,
         transactTime            |-> transactTime.value,
         sendingTimeEpoch        |-> sendingTimeEpoch.value,
         orderRequestId          |-> orderRequestId.value,
         ordStatusReqIdOptional  |-> ordStatusReqIdOptional.value,
         massStatusReqIdOptional |-> massStatusReqIdOptional.value,
         crossIdOptional         |-> crossIdOptional.value,
         hostCrossId             |-> hostCrossId.value,
         location                |-> location.value,
         securityId              |-> securityId.value,
         orderQty                |-> orderQty.value,
         cumQty                  |-> cumQty.value,
         leaves                  |-> leaves.value,
         minQty                  |-> minQty.value,
         displayQty              |-> displayQty.value,
         expireDate              |-> expireDate.value,
         ordStatus               |-> ordStatus.value,
         ordTypeOptional         |-> ordTypeOptional.value,
         side                    |-> side.value,
         timeInForce             |-> timeInForce.value,
         manualOrderIndicator    |-> manualOrderIndicator.value,
         possRetransFlag         |-> possRetransFlag.value,
         lastRptRequested        |-> lastRptRequested.value,
         crossTypeOptional       |-> crossTypeOptional.value,
         execInst                |-> execInst.value,
         executionMode           |-> executionMode.value,
         liquidityFlag           |-> liquidityFlag.value,
         managedOrder            |-> managedOrder.value,
         shortSaleType           |-> shortSaleType.value,
         discretionPrice         |-> discretionPrice.value,
         reservationPrice        |-> reservationPrice.value,
         priorityIndicator       |-> priorityIndicator.value,
         origOrderUser           |-> origOrderUser.value,
         cancelText              |-> cancelText.value ], cancelText.rest)

ZeroExecutionReportStatus ==
    [ seqNum                  |-> [i \in 1 .. 4 |-> 0],
      uuid                    |-> [i \in 1 .. 8 |-> 0],
      text                    |-> [i \in 1 .. 256 |-> 0],
      execId                  |-> [i \in 1 .. 40 |-> 0],
      senderId                |-> [i \in 1 .. 20 |-> 0],
      clordid                 |-> [i \in 1 .. 20 |-> 0],
      partyDetailsListReqId   |-> [i \in 1 .. 8 |-> 0],
      orderId                 |-> [i \in 1 .. 8 |-> 0],
      priceOptional           |-> [i \in 1 .. 8 |-> 0],
      stopPx                  |-> [i \in 1 .. 8 |-> 0],
      transactTime            |-> [i \in 1 .. 8 |-> 0],
      sendingTimeEpoch        |-> [i \in 1 .. 8 |-> 0],
      orderRequestId          |-> [i \in 1 .. 8 |-> 0],
      ordStatusReqIdOptional  |-> [i \in 1 .. 8 |-> 0],
      massStatusReqIdOptional |-> [i \in 1 .. 8 |-> 0],
      crossIdOptional         |-> [i \in 1 .. 8 |-> 0],
      hostCrossId             |-> [i \in 1 .. 8 |-> 0],
      location                |-> [i \in 1 .. 5 |-> 0],
      securityId              |-> [i \in 1 .. 4 |-> 0],
      orderQty                |-> [i \in 1 .. 4 |-> 0],
      cumQty                  |-> [i \in 1 .. 4 |-> 0],
      leaves                  |-> [i \in 1 .. 4 |-> 0],
      minQty                  |-> [i \in 1 .. 4 |-> 0],
      displayQty              |-> [i \in 1 .. 4 |-> 0],
      expireDate              |-> [i \in 1 .. 2 |-> 0],
      ordStatus               |-> [i \in 1 .. 1 |-> 0],
      ordTypeOptional         |-> [i \in 1 .. 1 |-> 0],
      side                    |-> [i \in 1 .. 1 |-> 0],
      timeInForce             |-> [i \in 1 .. 1 |-> 0],
      manualOrderIndicator    |-> [i \in 1 .. 1 |-> 0],
      possRetransFlag         |-> [i \in 1 .. 1 |-> 0],
      lastRptRequested        |-> [i \in 1 .. 1 |-> 0],
      crossTypeOptional       |-> [i \in 1 .. 1 |-> 0],
      execInst                |-> [i \in 1 .. 1 |-> 0],
      executionMode           |-> [i \in 1 .. 1 |-> 0],
      liquidityFlag           |-> [i \in 1 .. 1 |-> 0],
      managedOrder            |-> [i \in 1 .. 1 |-> 0],
      shortSaleType           |-> [i \in 1 .. 1 |-> 0],
      discretionPrice         |-> [i \in 1 .. 8 |-> 0],
      reservationPrice        |-> [i \in 1 .. 8 |-> 0],
      priorityIndicator       |-> [i \in 1 .. 1 |-> 0],
      origOrderUser           |-> [i \in 1 .. 8 |-> 0],
      cancelText              |-> [i \in 1 .. 8 |-> 0] ]

(* Execution Report Status at zero, then each field in turn at the values it is checked at *)
CheckedExecutionReportStatus ==
    { ZeroExecutionReportStatus }
        \cup { [ZeroExecutionReportStatus EXCEPT !.seqNum = one] : one \in Sample(4) }
        \cup { [ZeroExecutionReportStatus EXCEPT !.uuid = one] : one \in Sample(8) }
        \cup { [ZeroExecutionReportStatus EXCEPT !.text = one] : one \in Sample(256) }
        \cup { [ZeroExecutionReportStatus EXCEPT !.execId = one] : one \in Sample(40) }
        \cup { [ZeroExecutionReportStatus EXCEPT !.senderId = one] : one \in Sample(20) }
        \cup { [ZeroExecutionReportStatus EXCEPT !.clordid = one] : one \in Sample(20) }
        \cup { [ZeroExecutionReportStatus EXCEPT !.partyDetailsListReqId = one] : one \in Sample(8) }
        \cup { [ZeroExecutionReportStatus EXCEPT !.orderId = one] : one \in Sample(8) }
        \cup { [ZeroExecutionReportStatus EXCEPT !.priceOptional = one] : one \in Sample(8) }
        \cup { [ZeroExecutionReportStatus EXCEPT !.stopPx = one] : one \in Sample(8) }
        \cup { [ZeroExecutionReportStatus EXCEPT !.transactTime = one] : one \in Sample(8) }
        \cup { [ZeroExecutionReportStatus EXCEPT !.sendingTimeEpoch = one] : one \in Sample(8) }
        \cup { [ZeroExecutionReportStatus EXCEPT !.orderRequestId = one] : one \in Sample(8) }
        \cup { [ZeroExecutionReportStatus EXCEPT !.ordStatusReqIdOptional = one] : one \in Sample(8) }
        \cup { [ZeroExecutionReportStatus EXCEPT !.massStatusReqIdOptional = one] : one \in Sample(8) }
        \cup { [ZeroExecutionReportStatus EXCEPT !.crossIdOptional = one] : one \in Sample(8) }
        \cup { [ZeroExecutionReportStatus EXCEPT !.hostCrossId = one] : one \in Sample(8) }
        \cup { [ZeroExecutionReportStatus EXCEPT !.location = one] : one \in Sample(5) }
        \cup { [ZeroExecutionReportStatus EXCEPT !.securityId = one] : one \in Sample(4) }
        \cup { [ZeroExecutionReportStatus EXCEPT !.orderQty = one] : one \in Sample(4) }
        \cup { [ZeroExecutionReportStatus EXCEPT !.cumQty = one] : one \in Sample(4) }
        \cup { [ZeroExecutionReportStatus EXCEPT !.leaves = one] : one \in Sample(4) }
        \cup { [ZeroExecutionReportStatus EXCEPT !.minQty = one] : one \in Sample(4) }
        \cup { [ZeroExecutionReportStatus EXCEPT !.displayQty = one] : one \in Sample(4) }
        \cup { [ZeroExecutionReportStatus EXCEPT !.expireDate = one] : one \in Sample(2) }
        \cup { [ZeroExecutionReportStatus EXCEPT !.ordStatus = one] : one \in Sample(1) }
        \cup { [ZeroExecutionReportStatus EXCEPT !.ordTypeOptional = one] : one \in Sample(1) }
        \cup { [ZeroExecutionReportStatus EXCEPT !.side = one] : one \in Sample(1) }
        \cup { [ZeroExecutionReportStatus EXCEPT !.timeInForce = one] : one \in Sample(1) }
        \cup { [ZeroExecutionReportStatus EXCEPT !.manualOrderIndicator = one] : one \in Sample(1) }
        \cup { [ZeroExecutionReportStatus EXCEPT !.possRetransFlag = one] : one \in Sample(1) }
        \cup { [ZeroExecutionReportStatus EXCEPT !.lastRptRequested = one] : one \in Sample(1) }
        \cup { [ZeroExecutionReportStatus EXCEPT !.crossTypeOptional = one] : one \in Sample(1) }
        \cup { [ZeroExecutionReportStatus EXCEPT !.execInst = one] : one \in Sample(1) }
        \cup { [ZeroExecutionReportStatus EXCEPT !.executionMode = one] : one \in Sample(1) }
        \cup { [ZeroExecutionReportStatus EXCEPT !.liquidityFlag = one] : one \in Sample(1) }
        \cup { [ZeroExecutionReportStatus EXCEPT !.managedOrder = one] : one \in Sample(1) }
        \cup { [ZeroExecutionReportStatus EXCEPT !.shortSaleType = one] : one \in Sample(1) }
        \cup { [ZeroExecutionReportStatus EXCEPT !.discretionPrice = one] : one \in Sample(8) }
        \cup { [ZeroExecutionReportStatus EXCEPT !.reservationPrice = one] : one \in Sample(8) }
        \cup { [ZeroExecutionReportStatus EXCEPT !.priorityIndicator = one] : one \in Sample(1) }
        \cup { [ZeroExecutionReportStatus EXCEPT !.origOrderUser = one] : one \in Sample(8) }
        \cup { [ZeroExecutionReportStatus EXCEPT !.cancelText = one] : one \in Sample(8) }

(***************************************************************************)
(* Execution Report Cancel: 247 bytes                                      *)
(***************************************************************************)

ExecutionReportCancel ==
    [ seqNum                : Sample(4),
      uuid                  : Sample(8),
      execId                : Sample(40),
      senderId              : Sample(20),
      clordid               : Sample(20),
      partyDetailsListReqId : Sample(8),
      orderId               : Sample(8),
      price                 : Sample(8),
      stopPx                : Sample(8),
      transactTime          : Sample(8),
      sendingTimeEpoch      : Sample(8),
      orderRequestId        : Sample(8),
      crossIdOptional       : Sample(8),
      hostCrossId           : Sample(8),
      location              : Sample(5),
      securityId            : Sample(4),
      orderQty              : Sample(4),
      cumQty                : Sample(4),
      minQty                : Sample(4),
      displayQty            : Sample(4),
      expireDate            : Sample(2),
      delayDuration         : Sample(2),
      ordTypeOptional       : Sample(1),
      side                  : Sample(1),
      timeInForce           : Sample(1),
      manualOrderIndicator  : Sample(1),
      possRetransFlag       : Sample(1),
      splitMsg              : Sample(1),
      execRestatementReason : Sample(1),
      crossTypeOptional     : Sample(1),
      execInst              : Sample(1),
      executionMode         : Sample(1),
      liquidityFlag         : Sample(1),
      managedOrder          : Sample(1),
      shortSaleType         : Sample(1),
      delayToTime           : Sample(8),
      discretionPrice       : Sample(8),
      reservationPrice      : Sample(8),
      priorityIndicator     : Sample(1),
      origOrderUser         : Sample(8),
      cancelText            : Sample(8) ]

EncodeExecutionReportCancel(message) ==
    message.seqNum
        \o message.uuid
        \o message.execId
        \o message.senderId
        \o message.clordid
        \o message.partyDetailsListReqId
        \o message.orderId
        \o message.price
        \o message.stopPx
        \o message.transactTime
        \o message.sendingTimeEpoch
        \o message.orderRequestId
        \o message.crossIdOptional
        \o message.hostCrossId
        \o message.location
        \o message.securityId
        \o message.orderQty
        \o message.cumQty
        \o message.minQty
        \o message.displayQty
        \o message.expireDate
        \o message.delayDuration
        \o message.ordTypeOptional
        \o message.side
        \o message.timeInForce
        \o message.manualOrderIndicator
        \o message.possRetransFlag
        \o message.splitMsg
        \o message.execRestatementReason
        \o message.crossTypeOptional
        \o message.execInst
        \o message.executionMode
        \o message.liquidityFlag
        \o message.managedOrder
        \o message.shortSaleType
        \o message.delayToTime
        \o message.discretionPrice
        \o message.reservationPrice
        \o message.priorityIndicator
        \o message.origOrderUser
        \o message.cancelText

DecodeExecutionReportCancel(bytes) ==
    LET seqNum == ReadBytes(bytes, 4) IN IF ~seqNum.ok THEN Fail ELSE
    LET uuid == ReadBytes(seqNum.rest, 8) IN IF ~uuid.ok THEN Fail ELSE
    LET execId == ReadBytes(uuid.rest, 40) IN IF ~execId.ok THEN Fail ELSE
    LET senderId == ReadBytes(execId.rest, 20) IN IF ~senderId.ok THEN Fail ELSE
    LET clordid == ReadBytes(senderId.rest, 20) IN IF ~clordid.ok THEN Fail ELSE
    LET partyDetailsListReqId == ReadBytes(clordid.rest, 8) IN IF ~partyDetailsListReqId.ok THEN Fail ELSE
    LET orderId == ReadBytes(partyDetailsListReqId.rest, 8) IN IF ~orderId.ok THEN Fail ELSE
    LET price == ReadBytes(orderId.rest, 8) IN IF ~price.ok THEN Fail ELSE
    LET stopPx == ReadBytes(price.rest, 8) IN IF ~stopPx.ok THEN Fail ELSE
    LET transactTime == ReadBytes(stopPx.rest, 8) IN IF ~transactTime.ok THEN Fail ELSE
    LET sendingTimeEpoch == ReadBytes(transactTime.rest, 8) IN IF ~sendingTimeEpoch.ok THEN Fail ELSE
    LET orderRequestId == ReadBytes(sendingTimeEpoch.rest, 8) IN IF ~orderRequestId.ok THEN Fail ELSE
    LET crossIdOptional == ReadBytes(orderRequestId.rest, 8) IN IF ~crossIdOptional.ok THEN Fail ELSE
    LET hostCrossId == ReadBytes(crossIdOptional.rest, 8) IN IF ~hostCrossId.ok THEN Fail ELSE
    LET location == ReadBytes(hostCrossId.rest, 5) IN IF ~location.ok THEN Fail ELSE
    LET securityId == ReadBytes(location.rest, 4) IN IF ~securityId.ok THEN Fail ELSE
    LET orderQty == ReadBytes(securityId.rest, 4) IN IF ~orderQty.ok THEN Fail ELSE
    LET cumQty == ReadBytes(orderQty.rest, 4) IN IF ~cumQty.ok THEN Fail ELSE
    LET minQty == ReadBytes(cumQty.rest, 4) IN IF ~minQty.ok THEN Fail ELSE
    LET displayQty == ReadBytes(minQty.rest, 4) IN IF ~displayQty.ok THEN Fail ELSE
    LET expireDate == ReadBytes(displayQty.rest, 2) IN IF ~expireDate.ok THEN Fail ELSE
    LET delayDuration == ReadBytes(expireDate.rest, 2) IN IF ~delayDuration.ok THEN Fail ELSE
    LET ordTypeOptional == ReadBytes(delayDuration.rest, 1) IN IF ~ordTypeOptional.ok THEN Fail ELSE
    LET side == ReadBytes(ordTypeOptional.rest, 1) IN IF ~side.ok THEN Fail ELSE
    LET timeInForce == ReadBytes(side.rest, 1) IN IF ~timeInForce.ok THEN Fail ELSE
    LET manualOrderIndicator == ReadBytes(timeInForce.rest, 1) IN IF ~manualOrderIndicator.ok THEN Fail ELSE
    LET possRetransFlag == ReadBytes(manualOrderIndicator.rest, 1) IN IF ~possRetransFlag.ok THEN Fail ELSE
    LET splitMsg == ReadBytes(possRetransFlag.rest, 1) IN IF ~splitMsg.ok THEN Fail ELSE
    LET execRestatementReason == ReadBytes(splitMsg.rest, 1) IN IF ~execRestatementReason.ok THEN Fail ELSE
    LET crossTypeOptional == ReadBytes(execRestatementReason.rest, 1) IN IF ~crossTypeOptional.ok THEN Fail ELSE
    LET execInst == ReadBytes(crossTypeOptional.rest, 1) IN IF ~execInst.ok THEN Fail ELSE
    LET executionMode == ReadBytes(execInst.rest, 1) IN IF ~executionMode.ok THEN Fail ELSE
    LET liquidityFlag == ReadBytes(executionMode.rest, 1) IN IF ~liquidityFlag.ok THEN Fail ELSE
    LET managedOrder == ReadBytes(liquidityFlag.rest, 1) IN IF ~managedOrder.ok THEN Fail ELSE
    LET shortSaleType == ReadBytes(managedOrder.rest, 1) IN IF ~shortSaleType.ok THEN Fail ELSE
    LET delayToTime == ReadBytes(shortSaleType.rest, 8) IN IF ~delayToTime.ok THEN Fail ELSE
    LET discretionPrice == ReadBytes(delayToTime.rest, 8) IN IF ~discretionPrice.ok THEN Fail ELSE
    LET reservationPrice == ReadBytes(discretionPrice.rest, 8) IN IF ~reservationPrice.ok THEN Fail ELSE
    LET priorityIndicator == ReadBytes(reservationPrice.rest, 1) IN IF ~priorityIndicator.ok THEN Fail ELSE
    LET origOrderUser == ReadBytes(priorityIndicator.rest, 8) IN IF ~origOrderUser.ok THEN Fail ELSE
    LET cancelText == ReadBytes(origOrderUser.rest, 8) IN IF ~cancelText.ok THEN Fail ELSE
    Ok([ seqNum                |-> seqNum.value,
         uuid                  |-> uuid.value,
         execId                |-> execId.value,
         senderId              |-> senderId.value,
         clordid               |-> clordid.value,
         partyDetailsListReqId |-> partyDetailsListReqId.value,
         orderId               |-> orderId.value,
         price                 |-> price.value,
         stopPx                |-> stopPx.value,
         transactTime          |-> transactTime.value,
         sendingTimeEpoch      |-> sendingTimeEpoch.value,
         orderRequestId        |-> orderRequestId.value,
         crossIdOptional       |-> crossIdOptional.value,
         hostCrossId           |-> hostCrossId.value,
         location              |-> location.value,
         securityId            |-> securityId.value,
         orderQty              |-> orderQty.value,
         cumQty                |-> cumQty.value,
         minQty                |-> minQty.value,
         displayQty            |-> displayQty.value,
         expireDate            |-> expireDate.value,
         delayDuration         |-> delayDuration.value,
         ordTypeOptional       |-> ordTypeOptional.value,
         side                  |-> side.value,
         timeInForce           |-> timeInForce.value,
         manualOrderIndicator  |-> manualOrderIndicator.value,
         possRetransFlag       |-> possRetransFlag.value,
         splitMsg              |-> splitMsg.value,
         execRestatementReason |-> execRestatementReason.value,
         crossTypeOptional     |-> crossTypeOptional.value,
         execInst              |-> execInst.value,
         executionMode         |-> executionMode.value,
         liquidityFlag         |-> liquidityFlag.value,
         managedOrder          |-> managedOrder.value,
         shortSaleType         |-> shortSaleType.value,
         delayToTime           |-> delayToTime.value,
         discretionPrice       |-> discretionPrice.value,
         reservationPrice      |-> reservationPrice.value,
         priorityIndicator     |-> priorityIndicator.value,
         origOrderUser         |-> origOrderUser.value,
         cancelText            |-> cancelText.value ], cancelText.rest)

ZeroExecutionReportCancel ==
    [ seqNum                |-> [i \in 1 .. 4 |-> 0],
      uuid                  |-> [i \in 1 .. 8 |-> 0],
      execId                |-> [i \in 1 .. 40 |-> 0],
      senderId              |-> [i \in 1 .. 20 |-> 0],
      clordid               |-> [i \in 1 .. 20 |-> 0],
      partyDetailsListReqId |-> [i \in 1 .. 8 |-> 0],
      orderId               |-> [i \in 1 .. 8 |-> 0],
      price                 |-> [i \in 1 .. 8 |-> 0],
      stopPx                |-> [i \in 1 .. 8 |-> 0],
      transactTime          |-> [i \in 1 .. 8 |-> 0],
      sendingTimeEpoch      |-> [i \in 1 .. 8 |-> 0],
      orderRequestId        |-> [i \in 1 .. 8 |-> 0],
      crossIdOptional       |-> [i \in 1 .. 8 |-> 0],
      hostCrossId           |-> [i \in 1 .. 8 |-> 0],
      location              |-> [i \in 1 .. 5 |-> 0],
      securityId            |-> [i \in 1 .. 4 |-> 0],
      orderQty              |-> [i \in 1 .. 4 |-> 0],
      cumQty                |-> [i \in 1 .. 4 |-> 0],
      minQty                |-> [i \in 1 .. 4 |-> 0],
      displayQty            |-> [i \in 1 .. 4 |-> 0],
      expireDate            |-> [i \in 1 .. 2 |-> 0],
      delayDuration         |-> [i \in 1 .. 2 |-> 0],
      ordTypeOptional       |-> [i \in 1 .. 1 |-> 0],
      side                  |-> [i \in 1 .. 1 |-> 0],
      timeInForce           |-> [i \in 1 .. 1 |-> 0],
      manualOrderIndicator  |-> [i \in 1 .. 1 |-> 0],
      possRetransFlag       |-> [i \in 1 .. 1 |-> 0],
      splitMsg              |-> [i \in 1 .. 1 |-> 0],
      execRestatementReason |-> [i \in 1 .. 1 |-> 0],
      crossTypeOptional     |-> [i \in 1 .. 1 |-> 0],
      execInst              |-> [i \in 1 .. 1 |-> 0],
      executionMode         |-> [i \in 1 .. 1 |-> 0],
      liquidityFlag         |-> [i \in 1 .. 1 |-> 0],
      managedOrder          |-> [i \in 1 .. 1 |-> 0],
      shortSaleType         |-> [i \in 1 .. 1 |-> 0],
      delayToTime           |-> [i \in 1 .. 8 |-> 0],
      discretionPrice       |-> [i \in 1 .. 8 |-> 0],
      reservationPrice      |-> [i \in 1 .. 8 |-> 0],
      priorityIndicator     |-> [i \in 1 .. 1 |-> 0],
      origOrderUser         |-> [i \in 1 .. 8 |-> 0],
      cancelText            |-> [i \in 1 .. 8 |-> 0] ]

(* Execution Report Cancel at zero, then each field in turn at the values it is checked at *)
CheckedExecutionReportCancel ==
    { ZeroExecutionReportCancel }
        \cup { [ZeroExecutionReportCancel EXCEPT !.seqNum = one] : one \in Sample(4) }
        \cup { [ZeroExecutionReportCancel EXCEPT !.uuid = one] : one \in Sample(8) }
        \cup { [ZeroExecutionReportCancel EXCEPT !.execId = one] : one \in Sample(40) }
        \cup { [ZeroExecutionReportCancel EXCEPT !.senderId = one] : one \in Sample(20) }
        \cup { [ZeroExecutionReportCancel EXCEPT !.clordid = one] : one \in Sample(20) }
        \cup { [ZeroExecutionReportCancel EXCEPT !.partyDetailsListReqId = one] : one \in Sample(8) }
        \cup { [ZeroExecutionReportCancel EXCEPT !.orderId = one] : one \in Sample(8) }
        \cup { [ZeroExecutionReportCancel EXCEPT !.price = one] : one \in Sample(8) }
        \cup { [ZeroExecutionReportCancel EXCEPT !.stopPx = one] : one \in Sample(8) }
        \cup { [ZeroExecutionReportCancel EXCEPT !.transactTime = one] : one \in Sample(8) }
        \cup { [ZeroExecutionReportCancel EXCEPT !.sendingTimeEpoch = one] : one \in Sample(8) }
        \cup { [ZeroExecutionReportCancel EXCEPT !.orderRequestId = one] : one \in Sample(8) }
        \cup { [ZeroExecutionReportCancel EXCEPT !.crossIdOptional = one] : one \in Sample(8) }
        \cup { [ZeroExecutionReportCancel EXCEPT !.hostCrossId = one] : one \in Sample(8) }
        \cup { [ZeroExecutionReportCancel EXCEPT !.location = one] : one \in Sample(5) }
        \cup { [ZeroExecutionReportCancel EXCEPT !.securityId = one] : one \in Sample(4) }
        \cup { [ZeroExecutionReportCancel EXCEPT !.orderQty = one] : one \in Sample(4) }
        \cup { [ZeroExecutionReportCancel EXCEPT !.cumQty = one] : one \in Sample(4) }
        \cup { [ZeroExecutionReportCancel EXCEPT !.minQty = one] : one \in Sample(4) }
        \cup { [ZeroExecutionReportCancel EXCEPT !.displayQty = one] : one \in Sample(4) }
        \cup { [ZeroExecutionReportCancel EXCEPT !.expireDate = one] : one \in Sample(2) }
        \cup { [ZeroExecutionReportCancel EXCEPT !.delayDuration = one] : one \in Sample(2) }
        \cup { [ZeroExecutionReportCancel EXCEPT !.ordTypeOptional = one] : one \in Sample(1) }
        \cup { [ZeroExecutionReportCancel EXCEPT !.side = one] : one \in Sample(1) }
        \cup { [ZeroExecutionReportCancel EXCEPT !.timeInForce = one] : one \in Sample(1) }
        \cup { [ZeroExecutionReportCancel EXCEPT !.manualOrderIndicator = one] : one \in Sample(1) }
        \cup { [ZeroExecutionReportCancel EXCEPT !.possRetransFlag = one] : one \in Sample(1) }
        \cup { [ZeroExecutionReportCancel EXCEPT !.splitMsg = one] : one \in Sample(1) }
        \cup { [ZeroExecutionReportCancel EXCEPT !.execRestatementReason = one] : one \in Sample(1) }
        \cup { [ZeroExecutionReportCancel EXCEPT !.crossTypeOptional = one] : one \in Sample(1) }
        \cup { [ZeroExecutionReportCancel EXCEPT !.execInst = one] : one \in Sample(1) }
        \cup { [ZeroExecutionReportCancel EXCEPT !.executionMode = one] : one \in Sample(1) }
        \cup { [ZeroExecutionReportCancel EXCEPT !.liquidityFlag = one] : one \in Sample(1) }
        \cup { [ZeroExecutionReportCancel EXCEPT !.managedOrder = one] : one \in Sample(1) }
        \cup { [ZeroExecutionReportCancel EXCEPT !.shortSaleType = one] : one \in Sample(1) }
        \cup { [ZeroExecutionReportCancel EXCEPT !.delayToTime = one] : one \in Sample(8) }
        \cup { [ZeroExecutionReportCancel EXCEPT !.discretionPrice = one] : one \in Sample(8) }
        \cup { [ZeroExecutionReportCancel EXCEPT !.reservationPrice = one] : one \in Sample(8) }
        \cup { [ZeroExecutionReportCancel EXCEPT !.priorityIndicator = one] : one \in Sample(1) }
        \cup { [ZeroExecutionReportCancel EXCEPT !.origOrderUser = one] : one \in Sample(8) }
        \cup { [ZeroExecutionReportCancel EXCEPT !.cancelText = one] : one \in Sample(8) }

(***************************************************************************)
(* Order Cancel Reject: 409 bytes                                          *)
(***************************************************************************)

OrderCancelReject ==
    [ seqNum                : Sample(4),
      uuid                  : Sample(8),
      text                  : Sample(256),
      execId                : Sample(40),
      senderId              : Sample(20),
      clordid               : Sample(20),
      partyDetailsListReqId : Sample(8),
      orderId               : Sample(8),
      transactTime          : Sample(8),
      sendingTimeEpoch      : Sample(8),
      orderRequestId        : Sample(8),
      location              : Sample(5),
      cxlRejReason          : Sample(2),
      delayDuration         : Sample(2),
      manualOrderIndicator  : Sample(1),
      possRetransFlag       : Sample(1),
      splitMsg              : Sample(1),
      liquidityFlag         : Sample(1),
      delayToTime           : Sample(8) ]

EncodeOrderCancelReject(message) ==
    message.seqNum
        \o message.uuid
        \o message.text
        \o message.execId
        \o message.senderId
        \o message.clordid
        \o message.partyDetailsListReqId
        \o message.orderId
        \o message.transactTime
        \o message.sendingTimeEpoch
        \o message.orderRequestId
        \o message.location
        \o message.cxlRejReason
        \o message.delayDuration
        \o message.manualOrderIndicator
        \o message.possRetransFlag
        \o message.splitMsg
        \o message.liquidityFlag
        \o message.delayToTime

DecodeOrderCancelReject(bytes) ==
    LET seqNum == ReadBytes(bytes, 4) IN IF ~seqNum.ok THEN Fail ELSE
    LET uuid == ReadBytes(seqNum.rest, 8) IN IF ~uuid.ok THEN Fail ELSE
    LET text == ReadBytes(uuid.rest, 256) IN IF ~text.ok THEN Fail ELSE
    LET execId == ReadBytes(text.rest, 40) IN IF ~execId.ok THEN Fail ELSE
    LET senderId == ReadBytes(execId.rest, 20) IN IF ~senderId.ok THEN Fail ELSE
    LET clordid == ReadBytes(senderId.rest, 20) IN IF ~clordid.ok THEN Fail ELSE
    LET partyDetailsListReqId == ReadBytes(clordid.rest, 8) IN IF ~partyDetailsListReqId.ok THEN Fail ELSE
    LET orderId == ReadBytes(partyDetailsListReqId.rest, 8) IN IF ~orderId.ok THEN Fail ELSE
    LET transactTime == ReadBytes(orderId.rest, 8) IN IF ~transactTime.ok THEN Fail ELSE
    LET sendingTimeEpoch == ReadBytes(transactTime.rest, 8) IN IF ~sendingTimeEpoch.ok THEN Fail ELSE
    LET orderRequestId == ReadBytes(sendingTimeEpoch.rest, 8) IN IF ~orderRequestId.ok THEN Fail ELSE
    LET location == ReadBytes(orderRequestId.rest, 5) IN IF ~location.ok THEN Fail ELSE
    LET cxlRejReason == ReadBytes(location.rest, 2) IN IF ~cxlRejReason.ok THEN Fail ELSE
    LET delayDuration == ReadBytes(cxlRejReason.rest, 2) IN IF ~delayDuration.ok THEN Fail ELSE
    LET manualOrderIndicator == ReadBytes(delayDuration.rest, 1) IN IF ~manualOrderIndicator.ok THEN Fail ELSE
    LET possRetransFlag == ReadBytes(manualOrderIndicator.rest, 1) IN IF ~possRetransFlag.ok THEN Fail ELSE
    LET splitMsg == ReadBytes(possRetransFlag.rest, 1) IN IF ~splitMsg.ok THEN Fail ELSE
    LET liquidityFlag == ReadBytes(splitMsg.rest, 1) IN IF ~liquidityFlag.ok THEN Fail ELSE
    LET delayToTime == ReadBytes(liquidityFlag.rest, 8) IN IF ~delayToTime.ok THEN Fail ELSE
    Ok([ seqNum                |-> seqNum.value,
         uuid                  |-> uuid.value,
         text                  |-> text.value,
         execId                |-> execId.value,
         senderId              |-> senderId.value,
         clordid               |-> clordid.value,
         partyDetailsListReqId |-> partyDetailsListReqId.value,
         orderId               |-> orderId.value,
         transactTime          |-> transactTime.value,
         sendingTimeEpoch      |-> sendingTimeEpoch.value,
         orderRequestId        |-> orderRequestId.value,
         location              |-> location.value,
         cxlRejReason          |-> cxlRejReason.value,
         delayDuration         |-> delayDuration.value,
         manualOrderIndicator  |-> manualOrderIndicator.value,
         possRetransFlag       |-> possRetransFlag.value,
         splitMsg              |-> splitMsg.value,
         liquidityFlag         |-> liquidityFlag.value,
         delayToTime           |-> delayToTime.value ], delayToTime.rest)

ZeroOrderCancelReject ==
    [ seqNum                |-> [i \in 1 .. 4 |-> 0],
      uuid                  |-> [i \in 1 .. 8 |-> 0],
      text                  |-> [i \in 1 .. 256 |-> 0],
      execId                |-> [i \in 1 .. 40 |-> 0],
      senderId              |-> [i \in 1 .. 20 |-> 0],
      clordid               |-> [i \in 1 .. 20 |-> 0],
      partyDetailsListReqId |-> [i \in 1 .. 8 |-> 0],
      orderId               |-> [i \in 1 .. 8 |-> 0],
      transactTime          |-> [i \in 1 .. 8 |-> 0],
      sendingTimeEpoch      |-> [i \in 1 .. 8 |-> 0],
      orderRequestId        |-> [i \in 1 .. 8 |-> 0],
      location              |-> [i \in 1 .. 5 |-> 0],
      cxlRejReason          |-> [i \in 1 .. 2 |-> 0],
      delayDuration         |-> [i \in 1 .. 2 |-> 0],
      manualOrderIndicator  |-> [i \in 1 .. 1 |-> 0],
      possRetransFlag       |-> [i \in 1 .. 1 |-> 0],
      splitMsg              |-> [i \in 1 .. 1 |-> 0],
      liquidityFlag         |-> [i \in 1 .. 1 |-> 0],
      delayToTime           |-> [i \in 1 .. 8 |-> 0] ]

(* Order Cancel Reject at zero, then each field in turn at the values it is checked at *)
CheckedOrderCancelReject ==
    { ZeroOrderCancelReject }
        \cup { [ZeroOrderCancelReject EXCEPT !.seqNum = one] : one \in Sample(4) }
        \cup { [ZeroOrderCancelReject EXCEPT !.uuid = one] : one \in Sample(8) }
        \cup { [ZeroOrderCancelReject EXCEPT !.text = one] : one \in Sample(256) }
        \cup { [ZeroOrderCancelReject EXCEPT !.execId = one] : one \in Sample(40) }
        \cup { [ZeroOrderCancelReject EXCEPT !.senderId = one] : one \in Sample(20) }
        \cup { [ZeroOrderCancelReject EXCEPT !.clordid = one] : one \in Sample(20) }
        \cup { [ZeroOrderCancelReject EXCEPT !.partyDetailsListReqId = one] : one \in Sample(8) }
        \cup { [ZeroOrderCancelReject EXCEPT !.orderId = one] : one \in Sample(8) }
        \cup { [ZeroOrderCancelReject EXCEPT !.transactTime = one] : one \in Sample(8) }
        \cup { [ZeroOrderCancelReject EXCEPT !.sendingTimeEpoch = one] : one \in Sample(8) }
        \cup { [ZeroOrderCancelReject EXCEPT !.orderRequestId = one] : one \in Sample(8) }
        \cup { [ZeroOrderCancelReject EXCEPT !.location = one] : one \in Sample(5) }
        \cup { [ZeroOrderCancelReject EXCEPT !.cxlRejReason = one] : one \in Sample(2) }
        \cup { [ZeroOrderCancelReject EXCEPT !.delayDuration = one] : one \in Sample(2) }
        \cup { [ZeroOrderCancelReject EXCEPT !.manualOrderIndicator = one] : one \in Sample(1) }
        \cup { [ZeroOrderCancelReject EXCEPT !.possRetransFlag = one] : one \in Sample(1) }
        \cup { [ZeroOrderCancelReject EXCEPT !.splitMsg = one] : one \in Sample(1) }
        \cup { [ZeroOrderCancelReject EXCEPT !.liquidityFlag = one] : one \in Sample(1) }
        \cup { [ZeroOrderCancelReject EXCEPT !.delayToTime = one] : one \in Sample(8) }

(***************************************************************************)
(* Order Cancel Replace Reject: 409 bytes                                  *)
(***************************************************************************)

OrderCancelReplaceReject ==
    [ seqNum                : Sample(4),
      uuid                  : Sample(8),
      text                  : Sample(256),
      execId                : Sample(40),
      senderId              : Sample(20),
      clordid               : Sample(20),
      partyDetailsListReqId : Sample(8),
      orderId               : Sample(8),
      transactTime          : Sample(8),
      sendingTimeEpoch      : Sample(8),
      orderRequestId        : Sample(8),
      location              : Sample(5),
      cxlRejReason          : Sample(2),
      delayDuration         : Sample(2),
      manualOrderIndicator  : Sample(1),
      possRetransFlag       : Sample(1),
      splitMsg              : Sample(1),
      liquidityFlag         : Sample(1),
      delayToTime           : Sample(8) ]

EncodeOrderCancelReplaceReject(message) ==
    message.seqNum
        \o message.uuid
        \o message.text
        \o message.execId
        \o message.senderId
        \o message.clordid
        \o message.partyDetailsListReqId
        \o message.orderId
        \o message.transactTime
        \o message.sendingTimeEpoch
        \o message.orderRequestId
        \o message.location
        \o message.cxlRejReason
        \o message.delayDuration
        \o message.manualOrderIndicator
        \o message.possRetransFlag
        \o message.splitMsg
        \o message.liquidityFlag
        \o message.delayToTime

DecodeOrderCancelReplaceReject(bytes) ==
    LET seqNum == ReadBytes(bytes, 4) IN IF ~seqNum.ok THEN Fail ELSE
    LET uuid == ReadBytes(seqNum.rest, 8) IN IF ~uuid.ok THEN Fail ELSE
    LET text == ReadBytes(uuid.rest, 256) IN IF ~text.ok THEN Fail ELSE
    LET execId == ReadBytes(text.rest, 40) IN IF ~execId.ok THEN Fail ELSE
    LET senderId == ReadBytes(execId.rest, 20) IN IF ~senderId.ok THEN Fail ELSE
    LET clordid == ReadBytes(senderId.rest, 20) IN IF ~clordid.ok THEN Fail ELSE
    LET partyDetailsListReqId == ReadBytes(clordid.rest, 8) IN IF ~partyDetailsListReqId.ok THEN Fail ELSE
    LET orderId == ReadBytes(partyDetailsListReqId.rest, 8) IN IF ~orderId.ok THEN Fail ELSE
    LET transactTime == ReadBytes(orderId.rest, 8) IN IF ~transactTime.ok THEN Fail ELSE
    LET sendingTimeEpoch == ReadBytes(transactTime.rest, 8) IN IF ~sendingTimeEpoch.ok THEN Fail ELSE
    LET orderRequestId == ReadBytes(sendingTimeEpoch.rest, 8) IN IF ~orderRequestId.ok THEN Fail ELSE
    LET location == ReadBytes(orderRequestId.rest, 5) IN IF ~location.ok THEN Fail ELSE
    LET cxlRejReason == ReadBytes(location.rest, 2) IN IF ~cxlRejReason.ok THEN Fail ELSE
    LET delayDuration == ReadBytes(cxlRejReason.rest, 2) IN IF ~delayDuration.ok THEN Fail ELSE
    LET manualOrderIndicator == ReadBytes(delayDuration.rest, 1) IN IF ~manualOrderIndicator.ok THEN Fail ELSE
    LET possRetransFlag == ReadBytes(manualOrderIndicator.rest, 1) IN IF ~possRetransFlag.ok THEN Fail ELSE
    LET splitMsg == ReadBytes(possRetransFlag.rest, 1) IN IF ~splitMsg.ok THEN Fail ELSE
    LET liquidityFlag == ReadBytes(splitMsg.rest, 1) IN IF ~liquidityFlag.ok THEN Fail ELSE
    LET delayToTime == ReadBytes(liquidityFlag.rest, 8) IN IF ~delayToTime.ok THEN Fail ELSE
    Ok([ seqNum                |-> seqNum.value,
         uuid                  |-> uuid.value,
         text                  |-> text.value,
         execId                |-> execId.value,
         senderId              |-> senderId.value,
         clordid               |-> clordid.value,
         partyDetailsListReqId |-> partyDetailsListReqId.value,
         orderId               |-> orderId.value,
         transactTime          |-> transactTime.value,
         sendingTimeEpoch      |-> sendingTimeEpoch.value,
         orderRequestId        |-> orderRequestId.value,
         location              |-> location.value,
         cxlRejReason          |-> cxlRejReason.value,
         delayDuration         |-> delayDuration.value,
         manualOrderIndicator  |-> manualOrderIndicator.value,
         possRetransFlag       |-> possRetransFlag.value,
         splitMsg              |-> splitMsg.value,
         liquidityFlag         |-> liquidityFlag.value,
         delayToTime           |-> delayToTime.value ], delayToTime.rest)

ZeroOrderCancelReplaceReject ==
    [ seqNum                |-> [i \in 1 .. 4 |-> 0],
      uuid                  |-> [i \in 1 .. 8 |-> 0],
      text                  |-> [i \in 1 .. 256 |-> 0],
      execId                |-> [i \in 1 .. 40 |-> 0],
      senderId              |-> [i \in 1 .. 20 |-> 0],
      clordid               |-> [i \in 1 .. 20 |-> 0],
      partyDetailsListReqId |-> [i \in 1 .. 8 |-> 0],
      orderId               |-> [i \in 1 .. 8 |-> 0],
      transactTime          |-> [i \in 1 .. 8 |-> 0],
      sendingTimeEpoch      |-> [i \in 1 .. 8 |-> 0],
      orderRequestId        |-> [i \in 1 .. 8 |-> 0],
      location              |-> [i \in 1 .. 5 |-> 0],
      cxlRejReason          |-> [i \in 1 .. 2 |-> 0],
      delayDuration         |-> [i \in 1 .. 2 |-> 0],
      manualOrderIndicator  |-> [i \in 1 .. 1 |-> 0],
      possRetransFlag       |-> [i \in 1 .. 1 |-> 0],
      splitMsg              |-> [i \in 1 .. 1 |-> 0],
      liquidityFlag         |-> [i \in 1 .. 1 |-> 0],
      delayToTime           |-> [i \in 1 .. 8 |-> 0] ]

(* Order Cancel Replace Reject at zero, then each field in turn at the values it is checked at *)
CheckedOrderCancelReplaceReject ==
    { ZeroOrderCancelReplaceReject }
        \cup { [ZeroOrderCancelReplaceReject EXCEPT !.seqNum = one] : one \in Sample(4) }
        \cup { [ZeroOrderCancelReplaceReject EXCEPT !.uuid = one] : one \in Sample(8) }
        \cup { [ZeroOrderCancelReplaceReject EXCEPT !.text = one] : one \in Sample(256) }
        \cup { [ZeroOrderCancelReplaceReject EXCEPT !.execId = one] : one \in Sample(40) }
        \cup { [ZeroOrderCancelReplaceReject EXCEPT !.senderId = one] : one \in Sample(20) }
        \cup { [ZeroOrderCancelReplaceReject EXCEPT !.clordid = one] : one \in Sample(20) }
        \cup { [ZeroOrderCancelReplaceReject EXCEPT !.partyDetailsListReqId = one] : one \in Sample(8) }
        \cup { [ZeroOrderCancelReplaceReject EXCEPT !.orderId = one] : one \in Sample(8) }
        \cup { [ZeroOrderCancelReplaceReject EXCEPT !.transactTime = one] : one \in Sample(8) }
        \cup { [ZeroOrderCancelReplaceReject EXCEPT !.sendingTimeEpoch = one] : one \in Sample(8) }
        \cup { [ZeroOrderCancelReplaceReject EXCEPT !.orderRequestId = one] : one \in Sample(8) }
        \cup { [ZeroOrderCancelReplaceReject EXCEPT !.location = one] : one \in Sample(5) }
        \cup { [ZeroOrderCancelReplaceReject EXCEPT !.cxlRejReason = one] : one \in Sample(2) }
        \cup { [ZeroOrderCancelReplaceReject EXCEPT !.delayDuration = one] : one \in Sample(2) }
        \cup { [ZeroOrderCancelReplaceReject EXCEPT !.manualOrderIndicator = one] : one \in Sample(1) }
        \cup { [ZeroOrderCancelReplaceReject EXCEPT !.possRetransFlag = one] : one \in Sample(1) }
        \cup { [ZeroOrderCancelReplaceReject EXCEPT !.splitMsg = one] : one \in Sample(1) }
        \cup { [ZeroOrderCancelReplaceReject EXCEPT !.liquidityFlag = one] : one \in Sample(1) }
        \cup { [ZeroOrderCancelReplaceReject EXCEPT !.delayToTime = one] : one \in Sample(8) }

(***************************************************************************)
(* Party Details Group: 22 bytes                                           *)
(***************************************************************************)

PartyDetailsGroup2 ==
    [ partyDetailId   : Sample(20),
      partyDetailRole : Sample(2) ]

EncodePartyDetailsGroup2(message) ==
    message.partyDetailId
        \o message.partyDetailRole

DecodePartyDetailsGroup2(bytes) ==
    LET partyDetailId == ReadBytes(bytes, 20) IN IF ~partyDetailId.ok THEN Fail ELSE
    LET partyDetailRole == ReadBytes(partyDetailId.rest, 2) IN IF ~partyDetailRole.ok THEN Fail ELSE
    Ok([ partyDetailId   |-> partyDetailId.value,
         partyDetailRole |-> partyDetailRole.value ], partyDetailRole.rest)

ZeroPartyDetailsGroup2 ==
    [ partyDetailId   |-> [i \in 1 .. 20 |-> 0],
      partyDetailRole |-> [i \in 1 .. 2 |-> 0] ]

(* Party Details Group at zero, then each field in turn at the values it is checked at *)
CheckedPartyDetailsGroup2 ==
    { ZeroPartyDetailsGroup2 }
        \cup { [ZeroPartyDetailsGroup2 EXCEPT !.partyDetailId = one] : one \in Sample(20) }
        \cup { [ZeroPartyDetailsGroup2 EXCEPT !.partyDetailRole = one] : one \in Sample(2) }

(* A run of Party Details Group, written one after another *)
RECURSIVE EncodePartyDetailsGroup2List(_)
EncodePartyDetailsGroup2List(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodePartyDetailsGroup2(Head(messages)) \o EncodePartyDetailsGroup2List(Tail(messages))

(* As many Party Details Group as the field that counts them says *)
RECURSIVE ReadPartyDetailsGroup2List(_, _)
ReadPartyDetailsGroup2List(bytes, count) ==
    IF count = 0
    THEN Ok(<< >>, bytes)
    ELSE LET one == DecodePartyDetailsGroup2(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadPartyDetailsGroup2List(one.rest, count - 1)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Party Details Group of each kind, for the lists that carry them *)
OnePartyDetailsGroup2 == { ZeroPartyDetailsGroup2 }

(***************************************************************************)
(* Party Details Groups                                                    *)
(***************************************************************************)

PartyDetailsGroups2 ==
    [ blockLength       : Sample(2),
      partyDetailsGroup : SampleLists(OnePartyDetailsGroup2) ]

EncodePartyDetailsGroups2(message) ==
    message.blockLength
        \o EncodeUIntBE(Len(message.partyDetailsGroup), 1)
        \o EncodePartyDetailsGroup2List(message.partyDetailsGroup)

DecodePartyDetailsGroups2(bytes) ==
    LET blockLength == ReadBytes(bytes, 2) IN IF ~blockLength.ok THEN Fail ELSE
    LET numInGroup == ReadUIntBE(blockLength.rest, 1) IN IF ~numInGroup.ok THEN Fail ELSE
    LET partyDetailsGroup == ReadPartyDetailsGroup2List(numInGroup.rest, numInGroup.value) IN IF ~partyDetailsGroup.ok THEN Fail ELSE
    Ok([ blockLength       |-> blockLength.value,
         partyDetailsGroup |-> partyDetailsGroup.value ], partyDetailsGroup.rest)

ZeroPartyDetailsGroups2 ==
    [ blockLength       |-> [i \in 1 .. 2 |-> 0],
      partyDetailsGroup |-> << >> ]

(* Party Details Groups at zero, then each field in turn at the values it is checked at *)
CheckedPartyDetailsGroups2 ==
    { ZeroPartyDetailsGroups2 }
        \cup { [ZeroPartyDetailsGroups2 EXCEPT !.blockLength = one] : one \in Sample(2) }
        \cup { [ZeroPartyDetailsGroups2 EXCEPT !.partyDetailsGroup = one] : one \in SampleLists(OnePartyDetailsGroup2) }

(***************************************************************************)
(* Trd Reg Publications Group: 2 bytes                                     *)
(***************************************************************************)

TrdRegPublicationsGroup2 ==
    [ trdRegPublicationType   : Sample(1),
      trdRegPublicationReason : Sample(1) ]

EncodeTrdRegPublicationsGroup2(message) ==
    message.trdRegPublicationType
        \o message.trdRegPublicationReason

DecodeTrdRegPublicationsGroup2(bytes) ==
    LET trdRegPublicationType == ReadBytes(bytes, 1) IN IF ~trdRegPublicationType.ok THEN Fail ELSE
    LET trdRegPublicationReason == ReadBytes(trdRegPublicationType.rest, 1) IN IF ~trdRegPublicationReason.ok THEN Fail ELSE
    Ok([ trdRegPublicationType   |-> trdRegPublicationType.value,
         trdRegPublicationReason |-> trdRegPublicationReason.value ], trdRegPublicationReason.rest)

ZeroTrdRegPublicationsGroup2 ==
    [ trdRegPublicationType   |-> [i \in 1 .. 1 |-> 0],
      trdRegPublicationReason |-> [i \in 1 .. 1 |-> 0] ]

(* Trd Reg Publications Group at zero, then each field in turn at the values it is checked at *)
CheckedTrdRegPublicationsGroup2 ==
    { ZeroTrdRegPublicationsGroup2 }
        \cup { [ZeroTrdRegPublicationsGroup2 EXCEPT !.trdRegPublicationType = one] : one \in Sample(1) }
        \cup { [ZeroTrdRegPublicationsGroup2 EXCEPT !.trdRegPublicationReason = one] : one \in Sample(1) }

(* A run of Trd Reg Publications Group, written one after another *)
RECURSIVE EncodeTrdRegPublicationsGroup2List(_)
EncodeTrdRegPublicationsGroup2List(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeTrdRegPublicationsGroup2(Head(messages)) \o EncodeTrdRegPublicationsGroup2List(Tail(messages))

(* As many Trd Reg Publications Group as the field that counts them says *)
RECURSIVE ReadTrdRegPublicationsGroup2List(_, _)
ReadTrdRegPublicationsGroup2List(bytes, count) ==
    IF count = 0
    THEN Ok(<< >>, bytes)
    ELSE LET one == DecodeTrdRegPublicationsGroup2(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadTrdRegPublicationsGroup2List(one.rest, count - 1)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Trd Reg Publications Group of each kind, for the lists that carry them *)
OneTrdRegPublicationsGroup2 == { ZeroTrdRegPublicationsGroup2 }

(***************************************************************************)
(* Trd Reg Publications Groups                                             *)
(***************************************************************************)

TrdRegPublicationsGroups2 ==
    [ blockLength             : Sample(2),
      trdRegPublicationsGroup : SampleLists(OneTrdRegPublicationsGroup2) ]

EncodeTrdRegPublicationsGroups2(message) ==
    message.blockLength
        \o EncodeUIntBE(Len(message.trdRegPublicationsGroup), 1)
        \o EncodeTrdRegPublicationsGroup2List(message.trdRegPublicationsGroup)

DecodeTrdRegPublicationsGroups2(bytes) ==
    LET blockLength == ReadBytes(bytes, 2) IN IF ~blockLength.ok THEN Fail ELSE
    LET numInGroup == ReadUIntBE(blockLength.rest, 1) IN IF ~numInGroup.ok THEN Fail ELSE
    LET trdRegPublicationsGroup == ReadTrdRegPublicationsGroup2List(numInGroup.rest, numInGroup.value) IN IF ~trdRegPublicationsGroup.ok THEN Fail ELSE
    Ok([ blockLength             |-> blockLength.value,
         trdRegPublicationsGroup |-> trdRegPublicationsGroup.value ], trdRegPublicationsGroup.rest)

ZeroTrdRegPublicationsGroups2 ==
    [ blockLength             |-> [i \in 1 .. 2 |-> 0],
      trdRegPublicationsGroup |-> << >> ]

(* Trd Reg Publications Groups at zero, then each field in turn at the values it is checked at *)
CheckedTrdRegPublicationsGroups2 ==
    { ZeroTrdRegPublicationsGroups2 }
        \cup { [ZeroTrdRegPublicationsGroups2 EXCEPT !.blockLength = one] : one \in Sample(2) }
        \cup { [ZeroTrdRegPublicationsGroups2 EXCEPT !.trdRegPublicationsGroup = one] : one \in SampleLists(OneTrdRegPublicationsGroup2) }

(***************************************************************************)
(* Party Details List Report                                               *)
(***************************************************************************)

PartyDetailsListReport ==
    [ seqNum                         : Sample(4),
      uuid                           : Sample(8),
      avgPxGroupId                   : Sample(20),
      partyDetailsListReqId          : Sample(8),
      partyDetailsListReportId       : Sample(8),
      sendingTimeEpoch               : Sample(8),
      selfMatchPreventionId          : Sample(8),
      totNumParties                  : Sample(2),
      requestResult                  : Sample(1),
      lastFragment                   : Sample(1),
      custOrderCapacity              : Sample(1),
      clearingAccountType            : Sample(1),
      selfMatchPreventionInstruction : Sample(1),
      avgPxIndicator                 : Sample(1),
      clearingTradePriceType         : Sample(1),
      cmtaGiveupCd                   : Sample(1),
      custOrderHandlingInst          : Sample(1),
      executor                       : Sample(8),
      idmShortCode                   : Sample(8),
      possRetransFlag                : Sample(1),
      splitMsg                       : Sample(1),
      partyDetailsGroups             : PartyDetailsGroups2,
      trdRegPublicationsGroups       : TrdRegPublicationsGroups2 ]

EncodePartyDetailsListReport(message) ==
    message.seqNum
        \o message.uuid
        \o message.avgPxGroupId
        \o message.partyDetailsListReqId
        \o message.partyDetailsListReportId
        \o message.sendingTimeEpoch
        \o message.selfMatchPreventionId
        \o message.totNumParties
        \o message.requestResult
        \o message.lastFragment
        \o message.custOrderCapacity
        \o message.clearingAccountType
        \o message.selfMatchPreventionInstruction
        \o message.avgPxIndicator
        \o message.clearingTradePriceType
        \o message.cmtaGiveupCd
        \o message.custOrderHandlingInst
        \o message.executor
        \o message.idmShortCode
        \o message.possRetransFlag
        \o message.splitMsg
        \o EncodePartyDetailsGroups2(message.partyDetailsGroups)
        \o EncodeTrdRegPublicationsGroups2(message.trdRegPublicationsGroups)

DecodePartyDetailsListReport(bytes) ==
    LET seqNum == ReadBytes(bytes, 4) IN IF ~seqNum.ok THEN Fail ELSE
    LET uuid == ReadBytes(seqNum.rest, 8) IN IF ~uuid.ok THEN Fail ELSE
    LET avgPxGroupId == ReadBytes(uuid.rest, 20) IN IF ~avgPxGroupId.ok THEN Fail ELSE
    LET partyDetailsListReqId == ReadBytes(avgPxGroupId.rest, 8) IN IF ~partyDetailsListReqId.ok THEN Fail ELSE
    LET partyDetailsListReportId == ReadBytes(partyDetailsListReqId.rest, 8) IN IF ~partyDetailsListReportId.ok THEN Fail ELSE
    LET sendingTimeEpoch == ReadBytes(partyDetailsListReportId.rest, 8) IN IF ~sendingTimeEpoch.ok THEN Fail ELSE
    LET selfMatchPreventionId == ReadBytes(sendingTimeEpoch.rest, 8) IN IF ~selfMatchPreventionId.ok THEN Fail ELSE
    LET totNumParties == ReadBytes(selfMatchPreventionId.rest, 2) IN IF ~totNumParties.ok THEN Fail ELSE
    LET requestResult == ReadBytes(totNumParties.rest, 1) IN IF ~requestResult.ok THEN Fail ELSE
    LET lastFragment == ReadBytes(requestResult.rest, 1) IN IF ~lastFragment.ok THEN Fail ELSE
    LET custOrderCapacity == ReadBytes(lastFragment.rest, 1) IN IF ~custOrderCapacity.ok THEN Fail ELSE
    LET clearingAccountType == ReadBytes(custOrderCapacity.rest, 1) IN IF ~clearingAccountType.ok THEN Fail ELSE
    LET selfMatchPreventionInstruction == ReadBytes(clearingAccountType.rest, 1) IN IF ~selfMatchPreventionInstruction.ok THEN Fail ELSE
    LET avgPxIndicator == ReadBytes(selfMatchPreventionInstruction.rest, 1) IN IF ~avgPxIndicator.ok THEN Fail ELSE
    LET clearingTradePriceType == ReadBytes(avgPxIndicator.rest, 1) IN IF ~clearingTradePriceType.ok THEN Fail ELSE
    LET cmtaGiveupCd == ReadBytes(clearingTradePriceType.rest, 1) IN IF ~cmtaGiveupCd.ok THEN Fail ELSE
    LET custOrderHandlingInst == ReadBytes(cmtaGiveupCd.rest, 1) IN IF ~custOrderHandlingInst.ok THEN Fail ELSE
    LET executor == ReadBytes(custOrderHandlingInst.rest, 8) IN IF ~executor.ok THEN Fail ELSE
    LET idmShortCode == ReadBytes(executor.rest, 8) IN IF ~idmShortCode.ok THEN Fail ELSE
    LET possRetransFlag == ReadBytes(idmShortCode.rest, 1) IN IF ~possRetransFlag.ok THEN Fail ELSE
    LET splitMsg == ReadBytes(possRetransFlag.rest, 1) IN IF ~splitMsg.ok THEN Fail ELSE
    LET partyDetailsGroups == DecodePartyDetailsGroups2(splitMsg.rest) IN IF ~partyDetailsGroups.ok THEN Fail ELSE
    LET trdRegPublicationsGroups == DecodeTrdRegPublicationsGroups2(partyDetailsGroups.rest) IN IF ~trdRegPublicationsGroups.ok THEN Fail ELSE
    Ok([ seqNum                         |-> seqNum.value,
         uuid                           |-> uuid.value,
         avgPxGroupId                   |-> avgPxGroupId.value,
         partyDetailsListReqId          |-> partyDetailsListReqId.value,
         partyDetailsListReportId       |-> partyDetailsListReportId.value,
         sendingTimeEpoch               |-> sendingTimeEpoch.value,
         selfMatchPreventionId          |-> selfMatchPreventionId.value,
         totNumParties                  |-> totNumParties.value,
         requestResult                  |-> requestResult.value,
         lastFragment                   |-> lastFragment.value,
         custOrderCapacity              |-> custOrderCapacity.value,
         clearingAccountType            |-> clearingAccountType.value,
         selfMatchPreventionInstruction |-> selfMatchPreventionInstruction.value,
         avgPxIndicator                 |-> avgPxIndicator.value,
         clearingTradePriceType         |-> clearingTradePriceType.value,
         cmtaGiveupCd                   |-> cmtaGiveupCd.value,
         custOrderHandlingInst          |-> custOrderHandlingInst.value,
         executor                       |-> executor.value,
         idmShortCode                   |-> idmShortCode.value,
         possRetransFlag                |-> possRetransFlag.value,
         splitMsg                       |-> splitMsg.value,
         partyDetailsGroups             |-> partyDetailsGroups.value,
         trdRegPublicationsGroups       |-> trdRegPublicationsGroups.value ], trdRegPublicationsGroups.rest)

ZeroPartyDetailsListReport ==
    [ seqNum                         |-> [i \in 1 .. 4 |-> 0],
      uuid                           |-> [i \in 1 .. 8 |-> 0],
      avgPxGroupId                   |-> [i \in 1 .. 20 |-> 0],
      partyDetailsListReqId          |-> [i \in 1 .. 8 |-> 0],
      partyDetailsListReportId       |-> [i \in 1 .. 8 |-> 0],
      sendingTimeEpoch               |-> [i \in 1 .. 8 |-> 0],
      selfMatchPreventionId          |-> [i \in 1 .. 8 |-> 0],
      totNumParties                  |-> [i \in 1 .. 2 |-> 0],
      requestResult                  |-> [i \in 1 .. 1 |-> 0],
      lastFragment                   |-> [i \in 1 .. 1 |-> 0],
      custOrderCapacity              |-> [i \in 1 .. 1 |-> 0],
      clearingAccountType            |-> [i \in 1 .. 1 |-> 0],
      selfMatchPreventionInstruction |-> [i \in 1 .. 1 |-> 0],
      avgPxIndicator                 |-> [i \in 1 .. 1 |-> 0],
      clearingTradePriceType         |-> [i \in 1 .. 1 |-> 0],
      cmtaGiveupCd                   |-> [i \in 1 .. 1 |-> 0],
      custOrderHandlingInst          |-> [i \in 1 .. 1 |-> 0],
      executor                       |-> [i \in 1 .. 8 |-> 0],
      idmShortCode                   |-> [i \in 1 .. 8 |-> 0],
      possRetransFlag                |-> [i \in 1 .. 1 |-> 0],
      splitMsg                       |-> [i \in 1 .. 1 |-> 0],
      partyDetailsGroups             |-> ZeroPartyDetailsGroups2,
      trdRegPublicationsGroups       |-> ZeroTrdRegPublicationsGroups2 ]

(* Party Details List Report at zero, then each field in turn at the values it is checked at *)
CheckedPartyDetailsListReport ==
    { ZeroPartyDetailsListReport }
        \cup { [ZeroPartyDetailsListReport EXCEPT !.seqNum = one] : one \in Sample(4) }
        \cup { [ZeroPartyDetailsListReport EXCEPT !.uuid = one] : one \in Sample(8) }
        \cup { [ZeroPartyDetailsListReport EXCEPT !.avgPxGroupId = one] : one \in Sample(20) }
        \cup { [ZeroPartyDetailsListReport EXCEPT !.partyDetailsListReqId = one] : one \in Sample(8) }
        \cup { [ZeroPartyDetailsListReport EXCEPT !.partyDetailsListReportId = one] : one \in Sample(8) }
        \cup { [ZeroPartyDetailsListReport EXCEPT !.sendingTimeEpoch = one] : one \in Sample(8) }
        \cup { [ZeroPartyDetailsListReport EXCEPT !.selfMatchPreventionId = one] : one \in Sample(8) }
        \cup { [ZeroPartyDetailsListReport EXCEPT !.totNumParties = one] : one \in Sample(2) }
        \cup { [ZeroPartyDetailsListReport EXCEPT !.requestResult = one] : one \in Sample(1) }
        \cup { [ZeroPartyDetailsListReport EXCEPT !.lastFragment = one] : one \in Sample(1) }
        \cup { [ZeroPartyDetailsListReport EXCEPT !.custOrderCapacity = one] : one \in Sample(1) }
        \cup { [ZeroPartyDetailsListReport EXCEPT !.clearingAccountType = one] : one \in Sample(1) }
        \cup { [ZeroPartyDetailsListReport EXCEPT !.selfMatchPreventionInstruction = one] : one \in Sample(1) }
        \cup { [ZeroPartyDetailsListReport EXCEPT !.avgPxIndicator = one] : one \in Sample(1) }
        \cup { [ZeroPartyDetailsListReport EXCEPT !.clearingTradePriceType = one] : one \in Sample(1) }
        \cup { [ZeroPartyDetailsListReport EXCEPT !.cmtaGiveupCd = one] : one \in Sample(1) }
        \cup { [ZeroPartyDetailsListReport EXCEPT !.custOrderHandlingInst = one] : one \in Sample(1) }
        \cup { [ZeroPartyDetailsListReport EXCEPT !.executor = one] : one \in Sample(8) }
        \cup { [ZeroPartyDetailsListReport EXCEPT !.idmShortCode = one] : one \in Sample(8) }
        \cup { [ZeroPartyDetailsListReport EXCEPT !.possRetransFlag = one] : one \in Sample(1) }
        \cup { [ZeroPartyDetailsListReport EXCEPT !.splitMsg = one] : one \in Sample(1) }
        \cup { [ZeroPartyDetailsListReport EXCEPT !.partyDetailsGroups = one] : one \in CheckedPartyDetailsGroups2 }
        \cup { [ZeroPartyDetailsListReport EXCEPT !.trdRegPublicationsGroups = one] : one \in CheckedTrdRegPublicationsGroups2 }

(***************************************************************************)
(* Quote Ack Entries Group: 11 bytes                                       *)
(***************************************************************************)

QuoteAckEntriesGroup ==
    [ quoteEntryId           : Sample(4),
      securityId             : Sample(4),
      quoteSetId             : Sample(2),
      quoteEntryRejectReason : Sample(1) ]

EncodeQuoteAckEntriesGroup(message) ==
    message.quoteEntryId
        \o message.securityId
        \o message.quoteSetId
        \o message.quoteEntryRejectReason

DecodeQuoteAckEntriesGroup(bytes) ==
    LET quoteEntryId == ReadBytes(bytes, 4) IN IF ~quoteEntryId.ok THEN Fail ELSE
    LET securityId == ReadBytes(quoteEntryId.rest, 4) IN IF ~securityId.ok THEN Fail ELSE
    LET quoteSetId == ReadBytes(securityId.rest, 2) IN IF ~quoteSetId.ok THEN Fail ELSE
    LET quoteEntryRejectReason == ReadBytes(quoteSetId.rest, 1) IN IF ~quoteEntryRejectReason.ok THEN Fail ELSE
    Ok([ quoteEntryId           |-> quoteEntryId.value,
         securityId             |-> securityId.value,
         quoteSetId             |-> quoteSetId.value,
         quoteEntryRejectReason |-> quoteEntryRejectReason.value ], quoteEntryRejectReason.rest)

ZeroQuoteAckEntriesGroup ==
    [ quoteEntryId           |-> [i \in 1 .. 4 |-> 0],
      securityId             |-> [i \in 1 .. 4 |-> 0],
      quoteSetId             |-> [i \in 1 .. 2 |-> 0],
      quoteEntryRejectReason |-> [i \in 1 .. 1 |-> 0] ]

(* Quote Ack Entries Group at zero, then each field in turn at the values it is checked at *)
CheckedQuoteAckEntriesGroup ==
    { ZeroQuoteAckEntriesGroup }
        \cup { [ZeroQuoteAckEntriesGroup EXCEPT !.quoteEntryId = one] : one \in Sample(4) }
        \cup { [ZeroQuoteAckEntriesGroup EXCEPT !.securityId = one] : one \in Sample(4) }
        \cup { [ZeroQuoteAckEntriesGroup EXCEPT !.quoteSetId = one] : one \in Sample(2) }
        \cup { [ZeroQuoteAckEntriesGroup EXCEPT !.quoteEntryRejectReason = one] : one \in Sample(1) }

(* A run of Quote Ack Entries Group, written one after another *)
RECURSIVE EncodeQuoteAckEntriesGroupList(_)
EncodeQuoteAckEntriesGroupList(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeQuoteAckEntriesGroup(Head(messages)) \o EncodeQuoteAckEntriesGroupList(Tail(messages))

(* As many Quote Ack Entries Group as the field that counts them says *)
RECURSIVE ReadQuoteAckEntriesGroupList(_, _)
ReadQuoteAckEntriesGroupList(bytes, count) ==
    IF count = 0
    THEN Ok(<< >>, bytes)
    ELSE LET one == DecodeQuoteAckEntriesGroup(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadQuoteAckEntriesGroupList(one.rest, count - 1)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Quote Ack Entries Group of each kind, for the lists that carry them *)
OneQuoteAckEntriesGroup == { ZeroQuoteAckEntriesGroup }

(***************************************************************************)
(* Quote Ack Entries Groups                                                *)
(***************************************************************************)

QuoteAckEntriesGroups ==
    [ blockLength          : Sample(2),
      quoteAckEntriesGroup : SampleLists(OneQuoteAckEntriesGroup) ]

EncodeQuoteAckEntriesGroups(message) ==
    message.blockLength
        \o EncodeUIntBE(Len(message.quoteAckEntriesGroup), 1)
        \o EncodeQuoteAckEntriesGroupList(message.quoteAckEntriesGroup)

DecodeQuoteAckEntriesGroups(bytes) ==
    LET blockLength == ReadBytes(bytes, 2) IN IF ~blockLength.ok THEN Fail ELSE
    LET numInGroup == ReadUIntBE(blockLength.rest, 1) IN IF ~numInGroup.ok THEN Fail ELSE
    LET quoteAckEntriesGroup == ReadQuoteAckEntriesGroupList(numInGroup.rest, numInGroup.value) IN IF ~quoteAckEntriesGroup.ok THEN Fail ELSE
    Ok([ blockLength          |-> blockLength.value,
         quoteAckEntriesGroup |-> quoteAckEntriesGroup.value ], quoteAckEntriesGroup.rest)

ZeroQuoteAckEntriesGroups ==
    [ blockLength          |-> [i \in 1 .. 2 |-> 0],
      quoteAckEntriesGroup |-> << >> ]

(* Quote Ack Entries Groups at zero, then each field in turn at the values it is checked at *)
CheckedQuoteAckEntriesGroups ==
    { ZeroQuoteAckEntriesGroups }
        \cup { [ZeroQuoteAckEntriesGroups EXCEPT !.blockLength = one] : one \in Sample(2) }
        \cup { [ZeroQuoteAckEntriesGroups EXCEPT !.quoteAckEntriesGroup = one] : one \in SampleLists(OneQuoteAckEntriesGroup) }

(***************************************************************************)
(* Mass Quote Ack                                                          *)
(***************************************************************************)

MassQuoteAck ==
    [ seqNum                    : Sample(4),
      uuid                      : Sample(8),
      text                      : Sample(256),
      senderId                  : Sample(20),
      partyDetailsListReqId     : Sample(8),
      requestTime               : Sample(8),
      sendingTimeEpoch          : Sample(8),
      quoteReqIdOptional        : Sample(8),
      location                  : Sample(5),
      quoteId                   : Sample(4),
      quoteRejectReason         : Sample(2),
      delayDuration             : Sample(2),
      quoteAckStatus            : Sample(1),
      manualOrderIndicator      : Sample(1),
      noProcessedEntries        : Sample(1),
      mmProtectionReset         : Sample(1),
      splitMsg                  : Sample(1),
      liquidityFlag             : Sample(1),
      shortSaleType             : Sample(1),
      totNoQuoteEntriesOptional : Sample(1),
      possRetransFlag           : Sample(1),
      delayToTime               : Sample(8),
      quoteEntryOpen            : Sample(1),
      quoteEntryControl         : Sample(1),
      quoteAckEntriesGroups     : QuoteAckEntriesGroups ]

EncodeMassQuoteAck(message) ==
    message.seqNum
        \o message.uuid
        \o message.text
        \o message.senderId
        \o message.partyDetailsListReqId
        \o message.requestTime
        \o message.sendingTimeEpoch
        \o message.quoteReqIdOptional
        \o message.location
        \o message.quoteId
        \o message.quoteRejectReason
        \o message.delayDuration
        \o message.quoteAckStatus
        \o message.manualOrderIndicator
        \o message.noProcessedEntries
        \o message.mmProtectionReset
        \o message.splitMsg
        \o message.liquidityFlag
        \o message.shortSaleType
        \o message.totNoQuoteEntriesOptional
        \o message.possRetransFlag
        \o message.delayToTime
        \o message.quoteEntryOpen
        \o message.quoteEntryControl
        \o EncodeQuoteAckEntriesGroups(message.quoteAckEntriesGroups)

DecodeMassQuoteAck(bytes) ==
    LET seqNum == ReadBytes(bytes, 4) IN IF ~seqNum.ok THEN Fail ELSE
    LET uuid == ReadBytes(seqNum.rest, 8) IN IF ~uuid.ok THEN Fail ELSE
    LET text == ReadBytes(uuid.rest, 256) IN IF ~text.ok THEN Fail ELSE
    LET senderId == ReadBytes(text.rest, 20) IN IF ~senderId.ok THEN Fail ELSE
    LET partyDetailsListReqId == ReadBytes(senderId.rest, 8) IN IF ~partyDetailsListReqId.ok THEN Fail ELSE
    LET requestTime == ReadBytes(partyDetailsListReqId.rest, 8) IN IF ~requestTime.ok THEN Fail ELSE
    LET sendingTimeEpoch == ReadBytes(requestTime.rest, 8) IN IF ~sendingTimeEpoch.ok THEN Fail ELSE
    LET quoteReqIdOptional == ReadBytes(sendingTimeEpoch.rest, 8) IN IF ~quoteReqIdOptional.ok THEN Fail ELSE
    LET location == ReadBytes(quoteReqIdOptional.rest, 5) IN IF ~location.ok THEN Fail ELSE
    LET quoteId == ReadBytes(location.rest, 4) IN IF ~quoteId.ok THEN Fail ELSE
    LET quoteRejectReason == ReadBytes(quoteId.rest, 2) IN IF ~quoteRejectReason.ok THEN Fail ELSE
    LET delayDuration == ReadBytes(quoteRejectReason.rest, 2) IN IF ~delayDuration.ok THEN Fail ELSE
    LET quoteAckStatus == ReadBytes(delayDuration.rest, 1) IN IF ~quoteAckStatus.ok THEN Fail ELSE
    LET manualOrderIndicator == ReadBytes(quoteAckStatus.rest, 1) IN IF ~manualOrderIndicator.ok THEN Fail ELSE
    LET noProcessedEntries == ReadBytes(manualOrderIndicator.rest, 1) IN IF ~noProcessedEntries.ok THEN Fail ELSE
    LET mmProtectionReset == ReadBytes(noProcessedEntries.rest, 1) IN IF ~mmProtectionReset.ok THEN Fail ELSE
    LET splitMsg == ReadBytes(mmProtectionReset.rest, 1) IN IF ~splitMsg.ok THEN Fail ELSE
    LET liquidityFlag == ReadBytes(splitMsg.rest, 1) IN IF ~liquidityFlag.ok THEN Fail ELSE
    LET shortSaleType == ReadBytes(liquidityFlag.rest, 1) IN IF ~shortSaleType.ok THEN Fail ELSE
    LET totNoQuoteEntriesOptional == ReadBytes(shortSaleType.rest, 1) IN IF ~totNoQuoteEntriesOptional.ok THEN Fail ELSE
    LET possRetransFlag == ReadBytes(totNoQuoteEntriesOptional.rest, 1) IN IF ~possRetransFlag.ok THEN Fail ELSE
    LET delayToTime == ReadBytes(possRetransFlag.rest, 8) IN IF ~delayToTime.ok THEN Fail ELSE
    LET quoteEntryOpen == ReadBytes(delayToTime.rest, 1) IN IF ~quoteEntryOpen.ok THEN Fail ELSE
    LET quoteEntryControl == ReadBytes(quoteEntryOpen.rest, 1) IN IF ~quoteEntryControl.ok THEN Fail ELSE
    LET quoteAckEntriesGroups == DecodeQuoteAckEntriesGroups(quoteEntryControl.rest) IN IF ~quoteAckEntriesGroups.ok THEN Fail ELSE
    Ok([ seqNum                    |-> seqNum.value,
         uuid                      |-> uuid.value,
         text                      |-> text.value,
         senderId                  |-> senderId.value,
         partyDetailsListReqId     |-> partyDetailsListReqId.value,
         requestTime               |-> requestTime.value,
         sendingTimeEpoch          |-> sendingTimeEpoch.value,
         quoteReqIdOptional        |-> quoteReqIdOptional.value,
         location                  |-> location.value,
         quoteId                   |-> quoteId.value,
         quoteRejectReason         |-> quoteRejectReason.value,
         delayDuration             |-> delayDuration.value,
         quoteAckStatus            |-> quoteAckStatus.value,
         manualOrderIndicator      |-> manualOrderIndicator.value,
         noProcessedEntries        |-> noProcessedEntries.value,
         mmProtectionReset         |-> mmProtectionReset.value,
         splitMsg                  |-> splitMsg.value,
         liquidityFlag             |-> liquidityFlag.value,
         shortSaleType             |-> shortSaleType.value,
         totNoQuoteEntriesOptional |-> totNoQuoteEntriesOptional.value,
         possRetransFlag           |-> possRetransFlag.value,
         delayToTime               |-> delayToTime.value,
         quoteEntryOpen            |-> quoteEntryOpen.value,
         quoteEntryControl         |-> quoteEntryControl.value,
         quoteAckEntriesGroups     |-> quoteAckEntriesGroups.value ], quoteAckEntriesGroups.rest)

ZeroMassQuoteAck ==
    [ seqNum                    |-> [i \in 1 .. 4 |-> 0],
      uuid                      |-> [i \in 1 .. 8 |-> 0],
      text                      |-> [i \in 1 .. 256 |-> 0],
      senderId                  |-> [i \in 1 .. 20 |-> 0],
      partyDetailsListReqId     |-> [i \in 1 .. 8 |-> 0],
      requestTime               |-> [i \in 1 .. 8 |-> 0],
      sendingTimeEpoch          |-> [i \in 1 .. 8 |-> 0],
      quoteReqIdOptional        |-> [i \in 1 .. 8 |-> 0],
      location                  |-> [i \in 1 .. 5 |-> 0],
      quoteId                   |-> [i \in 1 .. 4 |-> 0],
      quoteRejectReason         |-> [i \in 1 .. 2 |-> 0],
      delayDuration             |-> [i \in 1 .. 2 |-> 0],
      quoteAckStatus            |-> [i \in 1 .. 1 |-> 0],
      manualOrderIndicator      |-> [i \in 1 .. 1 |-> 0],
      noProcessedEntries        |-> [i \in 1 .. 1 |-> 0],
      mmProtectionReset         |-> [i \in 1 .. 1 |-> 0],
      splitMsg                  |-> [i \in 1 .. 1 |-> 0],
      liquidityFlag             |-> [i \in 1 .. 1 |-> 0],
      shortSaleType             |-> [i \in 1 .. 1 |-> 0],
      totNoQuoteEntriesOptional |-> [i \in 1 .. 1 |-> 0],
      possRetransFlag           |-> [i \in 1 .. 1 |-> 0],
      delayToTime               |-> [i \in 1 .. 8 |-> 0],
      quoteEntryOpen            |-> [i \in 1 .. 1 |-> 0],
      quoteEntryControl         |-> [i \in 1 .. 1 |-> 0],
      quoteAckEntriesGroups     |-> ZeroQuoteAckEntriesGroups ]

(* Mass Quote Ack at zero, then each field in turn at the values it is checked at *)
CheckedMassQuoteAck ==
    { ZeroMassQuoteAck }
        \cup { [ZeroMassQuoteAck EXCEPT !.seqNum = one] : one \in Sample(4) }
        \cup { [ZeroMassQuoteAck EXCEPT !.uuid = one] : one \in Sample(8) }
        \cup { [ZeroMassQuoteAck EXCEPT !.text = one] : one \in Sample(256) }
        \cup { [ZeroMassQuoteAck EXCEPT !.senderId = one] : one \in Sample(20) }
        \cup { [ZeroMassQuoteAck EXCEPT !.partyDetailsListReqId = one] : one \in Sample(8) }
        \cup { [ZeroMassQuoteAck EXCEPT !.requestTime = one] : one \in Sample(8) }
        \cup { [ZeroMassQuoteAck EXCEPT !.sendingTimeEpoch = one] : one \in Sample(8) }
        \cup { [ZeroMassQuoteAck EXCEPT !.quoteReqIdOptional = one] : one \in Sample(8) }
        \cup { [ZeroMassQuoteAck EXCEPT !.location = one] : one \in Sample(5) }
        \cup { [ZeroMassQuoteAck EXCEPT !.quoteId = one] : one \in Sample(4) }
        \cup { [ZeroMassQuoteAck EXCEPT !.quoteRejectReason = one] : one \in Sample(2) }
        \cup { [ZeroMassQuoteAck EXCEPT !.delayDuration = one] : one \in Sample(2) }
        \cup { [ZeroMassQuoteAck EXCEPT !.quoteAckStatus = one] : one \in Sample(1) }
        \cup { [ZeroMassQuoteAck EXCEPT !.manualOrderIndicator = one] : one \in Sample(1) }
        \cup { [ZeroMassQuoteAck EXCEPT !.noProcessedEntries = one] : one \in Sample(1) }
        \cup { [ZeroMassQuoteAck EXCEPT !.mmProtectionReset = one] : one \in Sample(1) }
        \cup { [ZeroMassQuoteAck EXCEPT !.splitMsg = one] : one \in Sample(1) }
        \cup { [ZeroMassQuoteAck EXCEPT !.liquidityFlag = one] : one \in Sample(1) }
        \cup { [ZeroMassQuoteAck EXCEPT !.shortSaleType = one] : one \in Sample(1) }
        \cup { [ZeroMassQuoteAck EXCEPT !.totNoQuoteEntriesOptional = one] : one \in Sample(1) }
        \cup { [ZeroMassQuoteAck EXCEPT !.possRetransFlag = one] : one \in Sample(1) }
        \cup { [ZeroMassQuoteAck EXCEPT !.delayToTime = one] : one \in Sample(8) }
        \cup { [ZeroMassQuoteAck EXCEPT !.quoteEntryOpen = one] : one \in Sample(1) }
        \cup { [ZeroMassQuoteAck EXCEPT !.quoteEntryControl = one] : one \in Sample(1) }
        \cup { [ZeroMassQuoteAck EXCEPT !.quoteAckEntriesGroups = one] : one \in CheckedQuoteAckEntriesGroups }

(***************************************************************************)
(* Request For Quote Ack: 358 bytes                                        *)
(***************************************************************************)

RequestForQuoteAck ==
    [ seqNum                : Sample(4),
      uuid                  : Sample(8),
      text                  : Sample(256),
      senderId              : Sample(20),
      exchangeQuoteReqId    : Sample(17),
      partyDetailsListReqId : Sample(8),
      requestTime           : Sample(8),
      sendingTimeEpoch      : Sample(8),
      quoteReqId            : Sample(8),
      location              : Sample(5),
      quoteRejectReason     : Sample(2),
      delayDuration         : Sample(2),
      quoteAckStatus        : Sample(1),
      manualOrderIndicator  : Sample(1),
      splitMsg              : Sample(1),
      possRetransFlag       : Sample(1),
      delayToTime           : Sample(8) ]

EncodeRequestForQuoteAck(message) ==
    message.seqNum
        \o message.uuid
        \o message.text
        \o message.senderId
        \o message.exchangeQuoteReqId
        \o message.partyDetailsListReqId
        \o message.requestTime
        \o message.sendingTimeEpoch
        \o message.quoteReqId
        \o message.location
        \o message.quoteRejectReason
        \o message.delayDuration
        \o message.quoteAckStatus
        \o message.manualOrderIndicator
        \o message.splitMsg
        \o message.possRetransFlag
        \o message.delayToTime

DecodeRequestForQuoteAck(bytes) ==
    LET seqNum == ReadBytes(bytes, 4) IN IF ~seqNum.ok THEN Fail ELSE
    LET uuid == ReadBytes(seqNum.rest, 8) IN IF ~uuid.ok THEN Fail ELSE
    LET text == ReadBytes(uuid.rest, 256) IN IF ~text.ok THEN Fail ELSE
    LET senderId == ReadBytes(text.rest, 20) IN IF ~senderId.ok THEN Fail ELSE
    LET exchangeQuoteReqId == ReadBytes(senderId.rest, 17) IN IF ~exchangeQuoteReqId.ok THEN Fail ELSE
    LET partyDetailsListReqId == ReadBytes(exchangeQuoteReqId.rest, 8) IN IF ~partyDetailsListReqId.ok THEN Fail ELSE
    LET requestTime == ReadBytes(partyDetailsListReqId.rest, 8) IN IF ~requestTime.ok THEN Fail ELSE
    LET sendingTimeEpoch == ReadBytes(requestTime.rest, 8) IN IF ~sendingTimeEpoch.ok THEN Fail ELSE
    LET quoteReqId == ReadBytes(sendingTimeEpoch.rest, 8) IN IF ~quoteReqId.ok THEN Fail ELSE
    LET location == ReadBytes(quoteReqId.rest, 5) IN IF ~location.ok THEN Fail ELSE
    LET quoteRejectReason == ReadBytes(location.rest, 2) IN IF ~quoteRejectReason.ok THEN Fail ELSE
    LET delayDuration == ReadBytes(quoteRejectReason.rest, 2) IN IF ~delayDuration.ok THEN Fail ELSE
    LET quoteAckStatus == ReadBytes(delayDuration.rest, 1) IN IF ~quoteAckStatus.ok THEN Fail ELSE
    LET manualOrderIndicator == ReadBytes(quoteAckStatus.rest, 1) IN IF ~manualOrderIndicator.ok THEN Fail ELSE
    LET splitMsg == ReadBytes(manualOrderIndicator.rest, 1) IN IF ~splitMsg.ok THEN Fail ELSE
    LET possRetransFlag == ReadBytes(splitMsg.rest, 1) IN IF ~possRetransFlag.ok THEN Fail ELSE
    LET delayToTime == ReadBytes(possRetransFlag.rest, 8) IN IF ~delayToTime.ok THEN Fail ELSE
    Ok([ seqNum                |-> seqNum.value,
         uuid                  |-> uuid.value,
         text                  |-> text.value,
         senderId              |-> senderId.value,
         exchangeQuoteReqId    |-> exchangeQuoteReqId.value,
         partyDetailsListReqId |-> partyDetailsListReqId.value,
         requestTime           |-> requestTime.value,
         sendingTimeEpoch      |-> sendingTimeEpoch.value,
         quoteReqId            |-> quoteReqId.value,
         location              |-> location.value,
         quoteRejectReason     |-> quoteRejectReason.value,
         delayDuration         |-> delayDuration.value,
         quoteAckStatus        |-> quoteAckStatus.value,
         manualOrderIndicator  |-> manualOrderIndicator.value,
         splitMsg              |-> splitMsg.value,
         possRetransFlag       |-> possRetransFlag.value,
         delayToTime           |-> delayToTime.value ], delayToTime.rest)

ZeroRequestForQuoteAck ==
    [ seqNum                |-> [i \in 1 .. 4 |-> 0],
      uuid                  |-> [i \in 1 .. 8 |-> 0],
      text                  |-> [i \in 1 .. 256 |-> 0],
      senderId              |-> [i \in 1 .. 20 |-> 0],
      exchangeQuoteReqId    |-> [i \in 1 .. 17 |-> 0],
      partyDetailsListReqId |-> [i \in 1 .. 8 |-> 0],
      requestTime           |-> [i \in 1 .. 8 |-> 0],
      sendingTimeEpoch      |-> [i \in 1 .. 8 |-> 0],
      quoteReqId            |-> [i \in 1 .. 8 |-> 0],
      location              |-> [i \in 1 .. 5 |-> 0],
      quoteRejectReason     |-> [i \in 1 .. 2 |-> 0],
      delayDuration         |-> [i \in 1 .. 2 |-> 0],
      quoteAckStatus        |-> [i \in 1 .. 1 |-> 0],
      manualOrderIndicator  |-> [i \in 1 .. 1 |-> 0],
      splitMsg              |-> [i \in 1 .. 1 |-> 0],
      possRetransFlag       |-> [i \in 1 .. 1 |-> 0],
      delayToTime           |-> [i \in 1 .. 8 |-> 0] ]

(* Request For Quote Ack at zero, then each field in turn at the values it is checked at *)
CheckedRequestForQuoteAck ==
    { ZeroRequestForQuoteAck }
        \cup { [ZeroRequestForQuoteAck EXCEPT !.seqNum = one] : one \in Sample(4) }
        \cup { [ZeroRequestForQuoteAck EXCEPT !.uuid = one] : one \in Sample(8) }
        \cup { [ZeroRequestForQuoteAck EXCEPT !.text = one] : one \in Sample(256) }
        \cup { [ZeroRequestForQuoteAck EXCEPT !.senderId = one] : one \in Sample(20) }
        \cup { [ZeroRequestForQuoteAck EXCEPT !.exchangeQuoteReqId = one] : one \in Sample(17) }
        \cup { [ZeroRequestForQuoteAck EXCEPT !.partyDetailsListReqId = one] : one \in Sample(8) }
        \cup { [ZeroRequestForQuoteAck EXCEPT !.requestTime = one] : one \in Sample(8) }
        \cup { [ZeroRequestForQuoteAck EXCEPT !.sendingTimeEpoch = one] : one \in Sample(8) }
        \cup { [ZeroRequestForQuoteAck EXCEPT !.quoteReqId = one] : one \in Sample(8) }
        \cup { [ZeroRequestForQuoteAck EXCEPT !.location = one] : one \in Sample(5) }
        \cup { [ZeroRequestForQuoteAck EXCEPT !.quoteRejectReason = one] : one \in Sample(2) }
        \cup { [ZeroRequestForQuoteAck EXCEPT !.delayDuration = one] : one \in Sample(2) }
        \cup { [ZeroRequestForQuoteAck EXCEPT !.quoteAckStatus = one] : one \in Sample(1) }
        \cup { [ZeroRequestForQuoteAck EXCEPT !.manualOrderIndicator = one] : one \in Sample(1) }
        \cup { [ZeroRequestForQuoteAck EXCEPT !.splitMsg = one] : one \in Sample(1) }
        \cup { [ZeroRequestForQuoteAck EXCEPT !.possRetransFlag = one] : one \in Sample(1) }
        \cup { [ZeroRequestForQuoteAck EXCEPT !.delayToTime = one] : one \in Sample(8) }

(***************************************************************************)
(* Calculated Ccy Last Qty: 9 bytes                                        *)
(***************************************************************************)

CalculatedCcyLastQty3 ==
    [ mantissa : Sample(8),
      exponent : Sample(1) ]

EncodeCalculatedCcyLastQty3(message) ==
    message.mantissa
        \o message.exponent

DecodeCalculatedCcyLastQty3(bytes) ==
    LET mantissa == ReadBytes(bytes, 8) IN IF ~mantissa.ok THEN Fail ELSE
    LET exponent == ReadBytes(mantissa.rest, 1) IN IF ~exponent.ok THEN Fail ELSE
    Ok([ mantissa |-> mantissa.value,
         exponent |-> exponent.value ], exponent.rest)

ZeroCalculatedCcyLastQty3 ==
    [ mantissa |-> [i \in 1 .. 8 |-> 0],
      exponent |-> [i \in 1 .. 1 |-> 0] ]

(* Calculated Ccy Last Qty at zero, then each field in turn at the values it is checked at *)
CheckedCalculatedCcyLastQty3 ==
    { ZeroCalculatedCcyLastQty3 }
        \cup { [ZeroCalculatedCcyLastQty3 EXCEPT !.mantissa = one] : one \in Sample(8) }
        \cup { [ZeroCalculatedCcyLastQty3 EXCEPT !.exponent = one] : one \in Sample(1) }

(***************************************************************************)
(* Gross Trade Amt: 9 bytes                                                *)
(***************************************************************************)

GrossTradeAmt3 ==
    [ mantissa : Sample(8),
      exponent : Sample(1) ]

EncodeGrossTradeAmt3(message) ==
    message.mantissa
        \o message.exponent

DecodeGrossTradeAmt3(bytes) ==
    LET mantissa == ReadBytes(bytes, 8) IN IF ~mantissa.ok THEN Fail ELSE
    LET exponent == ReadBytes(mantissa.rest, 1) IN IF ~exponent.ok THEN Fail ELSE
    Ok([ mantissa |-> mantissa.value,
         exponent |-> exponent.value ], exponent.rest)

ZeroGrossTradeAmt3 ==
    [ mantissa |-> [i \in 1 .. 8 |-> 0],
      exponent |-> [i \in 1 .. 1 |-> 0] ]

(* Gross Trade Amt at zero, then each field in turn at the values it is checked at *)
CheckedGrossTradeAmt3 ==
    { ZeroGrossTradeAmt3 }
        \cup { [ZeroGrossTradeAmt3 EXCEPT !.mantissa = one] : one \in Sample(8) }
        \cup { [ZeroGrossTradeAmt3 EXCEPT !.exponent = one] : one \in Sample(1) }

(***************************************************************************)
(* Fills Group: 15 bytes                                                   *)
(***************************************************************************)

FillsGroup4 ==
    [ fillPx        : Sample(8),
      fillQty       : Sample(4),
      fillExecId    : Sample(2),
      fillYieldType : Sample(1) ]

EncodeFillsGroup4(message) ==
    message.fillPx
        \o message.fillQty
        \o message.fillExecId
        \o message.fillYieldType

DecodeFillsGroup4(bytes) ==
    LET fillPx == ReadBytes(bytes, 8) IN IF ~fillPx.ok THEN Fail ELSE
    LET fillQty == ReadBytes(fillPx.rest, 4) IN IF ~fillQty.ok THEN Fail ELSE
    LET fillExecId == ReadBytes(fillQty.rest, 2) IN IF ~fillExecId.ok THEN Fail ELSE
    LET fillYieldType == ReadBytes(fillExecId.rest, 1) IN IF ~fillYieldType.ok THEN Fail ELSE
    Ok([ fillPx        |-> fillPx.value,
         fillQty       |-> fillQty.value,
         fillExecId    |-> fillExecId.value,
         fillYieldType |-> fillYieldType.value ], fillYieldType.rest)

ZeroFillsGroup4 ==
    [ fillPx        |-> [i \in 1 .. 8 |-> 0],
      fillQty       |-> [i \in 1 .. 4 |-> 0],
      fillExecId    |-> [i \in 1 .. 2 |-> 0],
      fillYieldType |-> [i \in 1 .. 1 |-> 0] ]

(* Fills Group at zero, then each field in turn at the values it is checked at *)
CheckedFillsGroup4 ==
    { ZeroFillsGroup4 }
        \cup { [ZeroFillsGroup4 EXCEPT !.fillPx = one] : one \in Sample(8) }
        \cup { [ZeroFillsGroup4 EXCEPT !.fillQty = one] : one \in Sample(4) }
        \cup { [ZeroFillsGroup4 EXCEPT !.fillExecId = one] : one \in Sample(2) }
        \cup { [ZeroFillsGroup4 EXCEPT !.fillYieldType = one] : one \in Sample(1) }

(* A run of Fills Group, written one after another *)
RECURSIVE EncodeFillsGroup4List(_)
EncodeFillsGroup4List(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeFillsGroup4(Head(messages)) \o EncodeFillsGroup4List(Tail(messages))

(* As many Fills Group as the field that counts them says *)
RECURSIVE ReadFillsGroup4List(_, _)
ReadFillsGroup4List(bytes, count) ==
    IF count = 0
    THEN Ok(<< >>, bytes)
    ELSE LET one == DecodeFillsGroup4(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadFillsGroup4List(one.rest, count - 1)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Fills Group of each kind, for the lists that carry them *)
OneFillsGroup4 == { ZeroFillsGroup4 }

(***************************************************************************)
(* Fills Groups                                                            *)
(***************************************************************************)

FillsGroups4 ==
    [ blockLength : Sample(2),
      fillsGroup  : SampleLists(OneFillsGroup4) ]

EncodeFillsGroups4(message) ==
    message.blockLength
        \o EncodeUIntBE(Len(message.fillsGroup), 1)
        \o EncodeFillsGroup4List(message.fillsGroup)

DecodeFillsGroups4(bytes) ==
    LET blockLength == ReadBytes(bytes, 2) IN IF ~blockLength.ok THEN Fail ELSE
    LET numInGroup == ReadUIntBE(blockLength.rest, 1) IN IF ~numInGroup.ok THEN Fail ELSE
    LET fillsGroup == ReadFillsGroup4List(numInGroup.rest, numInGroup.value) IN IF ~fillsGroup.ok THEN Fail ELSE
    Ok([ blockLength |-> blockLength.value,
         fillsGroup  |-> fillsGroup.value ], fillsGroup.rest)

ZeroFillsGroups4 ==
    [ blockLength |-> [i \in 1 .. 2 |-> 0],
      fillsGroup  |-> << >> ]

(* Fills Groups at zero, then each field in turn at the values it is checked at *)
CheckedFillsGroups4 ==
    { ZeroFillsGroups4 }
        \cup { [ZeroFillsGroups4 EXCEPT !.blockLength = one] : one \in Sample(2) }
        \cup { [ZeroFillsGroups4 EXCEPT !.fillsGroup = one] : one \in SampleLists(OneFillsGroup4) }

(***************************************************************************)
(* Contra Gross Trade Amt: 9 bytes                                         *)
(***************************************************************************)

ContraGrossTradeAmt3 ==
    [ mantissa : Sample(8),
      exponent : Sample(1) ]

EncodeContraGrossTradeAmt3(message) ==
    message.mantissa
        \o message.exponent

DecodeContraGrossTradeAmt3(bytes) ==
    LET mantissa == ReadBytes(bytes, 8) IN IF ~mantissa.ok THEN Fail ELSE
    LET exponent == ReadBytes(mantissa.rest, 1) IN IF ~exponent.ok THEN Fail ELSE
    Ok([ mantissa |-> mantissa.value,
         exponent |-> exponent.value ], exponent.rest)

ZeroContraGrossTradeAmt3 ==
    [ mantissa |-> [i \in 1 .. 8 |-> 0],
      exponent |-> [i \in 1 .. 1 |-> 0] ]

(* Contra Gross Trade Amt at zero, then each field in turn at the values it is checked at *)
CheckedContraGrossTradeAmt3 ==
    { ZeroContraGrossTradeAmt3 }
        \cup { [ZeroContraGrossTradeAmt3 EXCEPT !.mantissa = one] : one \in Sample(8) }
        \cup { [ZeroContraGrossTradeAmt3 EXCEPT !.exponent = one] : one \in Sample(1) }

(***************************************************************************)
(* Contra Calculated Ccy Last Qty: 9 bytes                                 *)
(***************************************************************************)

ContraCalculatedCcyLastQty3 ==
    [ mantissa : Sample(8),
      exponent : Sample(1) ]

EncodeContraCalculatedCcyLastQty3(message) ==
    message.mantissa
        \o message.exponent

DecodeContraCalculatedCcyLastQty3(bytes) ==
    LET mantissa == ReadBytes(bytes, 8) IN IF ~mantissa.ok THEN Fail ELSE
    LET exponent == ReadBytes(mantissa.rest, 1) IN IF ~exponent.ok THEN Fail ELSE
    Ok([ mantissa |-> mantissa.value,
         exponent |-> exponent.value ], exponent.rest)

ZeroContraCalculatedCcyLastQty3 ==
    [ mantissa |-> [i \in 1 .. 8 |-> 0],
      exponent |-> [i \in 1 .. 1 |-> 0] ]

(* Contra Calculated Ccy Last Qty at zero, then each field in turn at the values it is checked at *)
CheckedContraCalculatedCcyLastQty3 ==
    { ZeroContraCalculatedCcyLastQty3 }
        \cup { [ZeroContraCalculatedCcyLastQty3 EXCEPT !.mantissa = one] : one \in Sample(8) }
        \cup { [ZeroContraCalculatedCcyLastQty3 EXCEPT !.exponent = one] : one \in Sample(1) }

(***************************************************************************)
(* Outright Trade Events Group: 45 bytes                                   *)
(***************************************************************************)

OutrightTradeEventsGroup ==
    [ orderEventPx               : Sample(8),
      orderEventText             : Sample(5),
      orderEventExecId           : Sample(4),
      orderEventQty              : Sample(4),
      tradeAddendum              : Sample(1),
      orderEventReason           : Sample(1),
      originalOrderEventExecId   : Sample(4),
      contraGrossTradeAmt        : ContraGrossTradeAmt3,
      contraCalculatedCcyLastQty : ContraCalculatedCcyLastQty3 ]

EncodeOutrightTradeEventsGroup(message) ==
    message.orderEventPx
        \o message.orderEventText
        \o message.orderEventExecId
        \o message.orderEventQty
        \o message.tradeAddendum
        \o message.orderEventReason
        \o message.originalOrderEventExecId
        \o EncodeContraGrossTradeAmt3(message.contraGrossTradeAmt)
        \o EncodeContraCalculatedCcyLastQty3(message.contraCalculatedCcyLastQty)

DecodeOutrightTradeEventsGroup(bytes) ==
    LET orderEventPx == ReadBytes(bytes, 8) IN IF ~orderEventPx.ok THEN Fail ELSE
    LET orderEventText == ReadBytes(orderEventPx.rest, 5) IN IF ~orderEventText.ok THEN Fail ELSE
    LET orderEventExecId == ReadBytes(orderEventText.rest, 4) IN IF ~orderEventExecId.ok THEN Fail ELSE
    LET orderEventQty == ReadBytes(orderEventExecId.rest, 4) IN IF ~orderEventQty.ok THEN Fail ELSE
    LET tradeAddendum == ReadBytes(orderEventQty.rest, 1) IN IF ~tradeAddendum.ok THEN Fail ELSE
    LET orderEventReason == ReadBytes(tradeAddendum.rest, 1) IN IF ~orderEventReason.ok THEN Fail ELSE
    LET originalOrderEventExecId == ReadBytes(orderEventReason.rest, 4) IN IF ~originalOrderEventExecId.ok THEN Fail ELSE
    LET contraGrossTradeAmt == DecodeContraGrossTradeAmt3(originalOrderEventExecId.rest) IN IF ~contraGrossTradeAmt.ok THEN Fail ELSE
    LET contraCalculatedCcyLastQty == DecodeContraCalculatedCcyLastQty3(contraGrossTradeAmt.rest) IN IF ~contraCalculatedCcyLastQty.ok THEN Fail ELSE
    Ok([ orderEventPx               |-> orderEventPx.value,
         orderEventText             |-> orderEventText.value,
         orderEventExecId           |-> orderEventExecId.value,
         orderEventQty              |-> orderEventQty.value,
         tradeAddendum              |-> tradeAddendum.value,
         orderEventReason           |-> orderEventReason.value,
         originalOrderEventExecId   |-> originalOrderEventExecId.value,
         contraGrossTradeAmt        |-> contraGrossTradeAmt.value,
         contraCalculatedCcyLastQty |-> contraCalculatedCcyLastQty.value ], contraCalculatedCcyLastQty.rest)

ZeroOutrightTradeEventsGroup ==
    [ orderEventPx               |-> [i \in 1 .. 8 |-> 0],
      orderEventText             |-> [i \in 1 .. 5 |-> 0],
      orderEventExecId           |-> [i \in 1 .. 4 |-> 0],
      orderEventQty              |-> [i \in 1 .. 4 |-> 0],
      tradeAddendum              |-> [i \in 1 .. 1 |-> 0],
      orderEventReason           |-> [i \in 1 .. 1 |-> 0],
      originalOrderEventExecId   |-> [i \in 1 .. 4 |-> 0],
      contraGrossTradeAmt        |-> ZeroContraGrossTradeAmt3,
      contraCalculatedCcyLastQty |-> ZeroContraCalculatedCcyLastQty3 ]

(* Outright Trade Events Group at zero, then each field in turn at the values it is checked at *)
CheckedOutrightTradeEventsGroup ==
    { ZeroOutrightTradeEventsGroup }
        \cup { [ZeroOutrightTradeEventsGroup EXCEPT !.orderEventPx = one] : one \in Sample(8) }
        \cup { [ZeroOutrightTradeEventsGroup EXCEPT !.orderEventText = one] : one \in Sample(5) }
        \cup { [ZeroOutrightTradeEventsGroup EXCEPT !.orderEventExecId = one] : one \in Sample(4) }
        \cup { [ZeroOutrightTradeEventsGroup EXCEPT !.orderEventQty = one] : one \in Sample(4) }
        \cup { [ZeroOutrightTradeEventsGroup EXCEPT !.tradeAddendum = one] : one \in Sample(1) }
        \cup { [ZeroOutrightTradeEventsGroup EXCEPT !.orderEventReason = one] : one \in Sample(1) }
        \cup { [ZeroOutrightTradeEventsGroup EXCEPT !.originalOrderEventExecId = one] : one \in Sample(4) }
        \cup { [ZeroOutrightTradeEventsGroup EXCEPT !.contraGrossTradeAmt = one] : one \in CheckedContraGrossTradeAmt3 }
        \cup { [ZeroOutrightTradeEventsGroup EXCEPT !.contraCalculatedCcyLastQty = one] : one \in CheckedContraCalculatedCcyLastQty3 }

(* A run of Outright Trade Events Group, written one after another *)
RECURSIVE EncodeOutrightTradeEventsGroupList(_)
EncodeOutrightTradeEventsGroupList(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeOutrightTradeEventsGroup(Head(messages)) \o EncodeOutrightTradeEventsGroupList(Tail(messages))

(* As many Outright Trade Events Group as the field that counts them says *)
RECURSIVE ReadOutrightTradeEventsGroupList(_, _)
ReadOutrightTradeEventsGroupList(bytes, count) ==
    IF count = 0
    THEN Ok(<< >>, bytes)
    ELSE LET one == DecodeOutrightTradeEventsGroup(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadOutrightTradeEventsGroupList(one.rest, count - 1)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Outright Trade Events Group of each kind, for the lists that carry them *)
OneOutrightTradeEventsGroup == { ZeroOutrightTradeEventsGroup }

(***************************************************************************)
(* Outright Trade Events Groups                                            *)
(***************************************************************************)

OutrightTradeEventsGroups ==
    [ blockLength              : Sample(2),
      outrightTradeEventsGroup : SampleLists(OneOutrightTradeEventsGroup) ]

EncodeOutrightTradeEventsGroups(message) ==
    message.blockLength
        \o EncodeUIntBE(Len(message.outrightTradeEventsGroup), 1)
        \o EncodeOutrightTradeEventsGroupList(message.outrightTradeEventsGroup)

DecodeOutrightTradeEventsGroups(bytes) ==
    LET blockLength == ReadBytes(bytes, 2) IN IF ~blockLength.ok THEN Fail ELSE
    LET numInGroup == ReadUIntBE(blockLength.rest, 1) IN IF ~numInGroup.ok THEN Fail ELSE
    LET outrightTradeEventsGroup == ReadOutrightTradeEventsGroupList(numInGroup.rest, numInGroup.value) IN IF ~outrightTradeEventsGroup.ok THEN Fail ELSE
    Ok([ blockLength              |-> blockLength.value,
         outrightTradeEventsGroup |-> outrightTradeEventsGroup.value ], outrightTradeEventsGroup.rest)

ZeroOutrightTradeEventsGroups ==
    [ blockLength              |-> [i \in 1 .. 2 |-> 0],
      outrightTradeEventsGroup |-> << >> ]

(* Outright Trade Events Groups at zero, then each field in turn at the values it is checked at *)
CheckedOutrightTradeEventsGroups ==
    { ZeroOutrightTradeEventsGroups }
        \cup { [ZeroOutrightTradeEventsGroups EXCEPT !.blockLength = one] : one \in Sample(2) }
        \cup { [ZeroOutrightTradeEventsGroups EXCEPT !.outrightTradeEventsGroup = one] : one \in SampleLists(OneOutrightTradeEventsGroup) }

(***************************************************************************)
(* Execution Report Trade Addendum Outright                                *)
(***************************************************************************)

ExecutionReportTradeAddendumOutright ==
    [ seqNum                    : Sample(4),
      uuid                      : Sample(8),
      execId                    : Sample(40),
      senderId                  : Sample(20),
      clordid                   : Sample(20),
      partyDetailsListReqId     : Sample(8),
      lastPx                    : Sample(8),
      orderId                   : Sample(8),
      transactTime              : Sample(8),
      sendingTimeEpoch          : Sample(8),
      secExecId                 : Sample(8),
      origSecondaryExecutionId  : Sample(8),
      location                  : Sample(5),
      securityId                : Sample(4),
      lastQty                   : Sample(4),
      sideTradeId               : Sample(4),
      origSideTradeId           : Sample(4),
      tradeDate                 : Sample(2),
      ordStatusTrdCxl           : Sample(1),
      execType                  : Sample(1),
      side                      : Sample(1),
      manualOrderIndicator      : Sample(1),
      possRetransFlag           : Sample(1),
      execInst                  : Sample(1),
      executionMode             : Sample(1),
      liquidityFlag             : Sample(1),
      managedOrder              : Sample(1),
      shortSaleType             : Sample(1),
      discretionPrice           : Sample(8),
      trdType                   : Sample(2),
      execRestatementReason     : Sample(1),
      settlDate                 : Sample(2),
      maturityDate              : Sample(2),
      calculatedCcyLastQty      : CalculatedCcyLastQty3,
      grossTradeAmt             : GrossTradeAmt3,
      benchmarkPrice            : Sample(8),
      mdTradeEntryId            : Sample(4),
      execRefId                 : Sample(40),
      fillsGroups               : FillsGroups4,
      outrightTradeEventsGroups : OutrightTradeEventsGroups ]

EncodeExecutionReportTradeAddendumOutright(message) ==
    message.seqNum
        \o message.uuid
        \o message.execId
        \o message.senderId
        \o message.clordid
        \o message.partyDetailsListReqId
        \o message.lastPx
        \o message.orderId
        \o message.transactTime
        \o message.sendingTimeEpoch
        \o message.secExecId
        \o message.origSecondaryExecutionId
        \o message.location
        \o message.securityId
        \o message.lastQty
        \o message.sideTradeId
        \o message.origSideTradeId
        \o message.tradeDate
        \o message.ordStatusTrdCxl
        \o message.execType
        \o message.side
        \o message.manualOrderIndicator
        \o message.possRetransFlag
        \o message.execInst
        \o message.executionMode
        \o message.liquidityFlag
        \o message.managedOrder
        \o message.shortSaleType
        \o message.discretionPrice
        \o message.trdType
        \o message.execRestatementReason
        \o message.settlDate
        \o message.maturityDate
        \o EncodeCalculatedCcyLastQty3(message.calculatedCcyLastQty)
        \o EncodeGrossTradeAmt3(message.grossTradeAmt)
        \o message.benchmarkPrice
        \o message.mdTradeEntryId
        \o message.execRefId
        \o EncodeFillsGroups4(message.fillsGroups)
        \o EncodeOutrightTradeEventsGroups(message.outrightTradeEventsGroups)

DecodeExecutionReportTradeAddendumOutright(bytes) ==
    LET seqNum == ReadBytes(bytes, 4) IN IF ~seqNum.ok THEN Fail ELSE
    LET uuid == ReadBytes(seqNum.rest, 8) IN IF ~uuid.ok THEN Fail ELSE
    LET execId == ReadBytes(uuid.rest, 40) IN IF ~execId.ok THEN Fail ELSE
    LET senderId == ReadBytes(execId.rest, 20) IN IF ~senderId.ok THEN Fail ELSE
    LET clordid == ReadBytes(senderId.rest, 20) IN IF ~clordid.ok THEN Fail ELSE
    LET partyDetailsListReqId == ReadBytes(clordid.rest, 8) IN IF ~partyDetailsListReqId.ok THEN Fail ELSE
    LET lastPx == ReadBytes(partyDetailsListReqId.rest, 8) IN IF ~lastPx.ok THEN Fail ELSE
    LET orderId == ReadBytes(lastPx.rest, 8) IN IF ~orderId.ok THEN Fail ELSE
    LET transactTime == ReadBytes(orderId.rest, 8) IN IF ~transactTime.ok THEN Fail ELSE
    LET sendingTimeEpoch == ReadBytes(transactTime.rest, 8) IN IF ~sendingTimeEpoch.ok THEN Fail ELSE
    LET secExecId == ReadBytes(sendingTimeEpoch.rest, 8) IN IF ~secExecId.ok THEN Fail ELSE
    LET origSecondaryExecutionId == ReadBytes(secExecId.rest, 8) IN IF ~origSecondaryExecutionId.ok THEN Fail ELSE
    LET location == ReadBytes(origSecondaryExecutionId.rest, 5) IN IF ~location.ok THEN Fail ELSE
    LET securityId == ReadBytes(location.rest, 4) IN IF ~securityId.ok THEN Fail ELSE
    LET lastQty == ReadBytes(securityId.rest, 4) IN IF ~lastQty.ok THEN Fail ELSE
    LET sideTradeId == ReadBytes(lastQty.rest, 4) IN IF ~sideTradeId.ok THEN Fail ELSE
    LET origSideTradeId == ReadBytes(sideTradeId.rest, 4) IN IF ~origSideTradeId.ok THEN Fail ELSE
    LET tradeDate == ReadBytes(origSideTradeId.rest, 2) IN IF ~tradeDate.ok THEN Fail ELSE
    LET ordStatusTrdCxl == ReadBytes(tradeDate.rest, 1) IN IF ~ordStatusTrdCxl.ok THEN Fail ELSE
    LET execType == ReadBytes(ordStatusTrdCxl.rest, 1) IN IF ~execType.ok THEN Fail ELSE
    LET side == ReadBytes(execType.rest, 1) IN IF ~side.ok THEN Fail ELSE
    LET manualOrderIndicator == ReadBytes(side.rest, 1) IN IF ~manualOrderIndicator.ok THEN Fail ELSE
    LET possRetransFlag == ReadBytes(manualOrderIndicator.rest, 1) IN IF ~possRetransFlag.ok THEN Fail ELSE
    LET execInst == ReadBytes(possRetransFlag.rest, 1) IN IF ~execInst.ok THEN Fail ELSE
    LET executionMode == ReadBytes(execInst.rest, 1) IN IF ~executionMode.ok THEN Fail ELSE
    LET liquidityFlag == ReadBytes(executionMode.rest, 1) IN IF ~liquidityFlag.ok THEN Fail ELSE
    LET managedOrder == ReadBytes(liquidityFlag.rest, 1) IN IF ~managedOrder.ok THEN Fail ELSE
    LET shortSaleType == ReadBytes(managedOrder.rest, 1) IN IF ~shortSaleType.ok THEN Fail ELSE
    LET discretionPrice == ReadBytes(shortSaleType.rest, 8) IN IF ~discretionPrice.ok THEN Fail ELSE
    LET trdType == ReadBytes(discretionPrice.rest, 2) IN IF ~trdType.ok THEN Fail ELSE
    LET execRestatementReason == ReadBytes(trdType.rest, 1) IN IF ~execRestatementReason.ok THEN Fail ELSE
    LET settlDate == ReadBytes(execRestatementReason.rest, 2) IN IF ~settlDate.ok THEN Fail ELSE
    LET maturityDate == ReadBytes(settlDate.rest, 2) IN IF ~maturityDate.ok THEN Fail ELSE
    LET calculatedCcyLastQty == DecodeCalculatedCcyLastQty3(maturityDate.rest) IN IF ~calculatedCcyLastQty.ok THEN Fail ELSE
    LET grossTradeAmt == DecodeGrossTradeAmt3(calculatedCcyLastQty.rest) IN IF ~grossTradeAmt.ok THEN Fail ELSE
    LET benchmarkPrice == ReadBytes(grossTradeAmt.rest, 8) IN IF ~benchmarkPrice.ok THEN Fail ELSE
    LET mdTradeEntryId == ReadBytes(benchmarkPrice.rest, 4) IN IF ~mdTradeEntryId.ok THEN Fail ELSE
    LET execRefId == ReadBytes(mdTradeEntryId.rest, 40) IN IF ~execRefId.ok THEN Fail ELSE
    LET fillsGroups == DecodeFillsGroups4(execRefId.rest) IN IF ~fillsGroups.ok THEN Fail ELSE
    LET outrightTradeEventsGroups == DecodeOutrightTradeEventsGroups(fillsGroups.rest) IN IF ~outrightTradeEventsGroups.ok THEN Fail ELSE
    Ok([ seqNum                    |-> seqNum.value,
         uuid                      |-> uuid.value,
         execId                    |-> execId.value,
         senderId                  |-> senderId.value,
         clordid                   |-> clordid.value,
         partyDetailsListReqId     |-> partyDetailsListReqId.value,
         lastPx                    |-> lastPx.value,
         orderId                   |-> orderId.value,
         transactTime              |-> transactTime.value,
         sendingTimeEpoch          |-> sendingTimeEpoch.value,
         secExecId                 |-> secExecId.value,
         origSecondaryExecutionId  |-> origSecondaryExecutionId.value,
         location                  |-> location.value,
         securityId                |-> securityId.value,
         lastQty                   |-> lastQty.value,
         sideTradeId               |-> sideTradeId.value,
         origSideTradeId           |-> origSideTradeId.value,
         tradeDate                 |-> tradeDate.value,
         ordStatusTrdCxl           |-> ordStatusTrdCxl.value,
         execType                  |-> execType.value,
         side                      |-> side.value,
         manualOrderIndicator      |-> manualOrderIndicator.value,
         possRetransFlag           |-> possRetransFlag.value,
         execInst                  |-> execInst.value,
         executionMode             |-> executionMode.value,
         liquidityFlag             |-> liquidityFlag.value,
         managedOrder              |-> managedOrder.value,
         shortSaleType             |-> shortSaleType.value,
         discretionPrice           |-> discretionPrice.value,
         trdType                   |-> trdType.value,
         execRestatementReason     |-> execRestatementReason.value,
         settlDate                 |-> settlDate.value,
         maturityDate              |-> maturityDate.value,
         calculatedCcyLastQty      |-> calculatedCcyLastQty.value,
         grossTradeAmt             |-> grossTradeAmt.value,
         benchmarkPrice            |-> benchmarkPrice.value,
         mdTradeEntryId            |-> mdTradeEntryId.value,
         execRefId                 |-> execRefId.value,
         fillsGroups               |-> fillsGroups.value,
         outrightTradeEventsGroups |-> outrightTradeEventsGroups.value ], outrightTradeEventsGroups.rest)

ZeroExecutionReportTradeAddendumOutright ==
    [ seqNum                    |-> [i \in 1 .. 4 |-> 0],
      uuid                      |-> [i \in 1 .. 8 |-> 0],
      execId                    |-> [i \in 1 .. 40 |-> 0],
      senderId                  |-> [i \in 1 .. 20 |-> 0],
      clordid                   |-> [i \in 1 .. 20 |-> 0],
      partyDetailsListReqId     |-> [i \in 1 .. 8 |-> 0],
      lastPx                    |-> [i \in 1 .. 8 |-> 0],
      orderId                   |-> [i \in 1 .. 8 |-> 0],
      transactTime              |-> [i \in 1 .. 8 |-> 0],
      sendingTimeEpoch          |-> [i \in 1 .. 8 |-> 0],
      secExecId                 |-> [i \in 1 .. 8 |-> 0],
      origSecondaryExecutionId  |-> [i \in 1 .. 8 |-> 0],
      location                  |-> [i \in 1 .. 5 |-> 0],
      securityId                |-> [i \in 1 .. 4 |-> 0],
      lastQty                   |-> [i \in 1 .. 4 |-> 0],
      sideTradeId               |-> [i \in 1 .. 4 |-> 0],
      origSideTradeId           |-> [i \in 1 .. 4 |-> 0],
      tradeDate                 |-> [i \in 1 .. 2 |-> 0],
      ordStatusTrdCxl           |-> [i \in 1 .. 1 |-> 0],
      execType                  |-> [i \in 1 .. 1 |-> 0],
      side                      |-> [i \in 1 .. 1 |-> 0],
      manualOrderIndicator      |-> [i \in 1 .. 1 |-> 0],
      possRetransFlag           |-> [i \in 1 .. 1 |-> 0],
      execInst                  |-> [i \in 1 .. 1 |-> 0],
      executionMode             |-> [i \in 1 .. 1 |-> 0],
      liquidityFlag             |-> [i \in 1 .. 1 |-> 0],
      managedOrder              |-> [i \in 1 .. 1 |-> 0],
      shortSaleType             |-> [i \in 1 .. 1 |-> 0],
      discretionPrice           |-> [i \in 1 .. 8 |-> 0],
      trdType                   |-> [i \in 1 .. 2 |-> 0],
      execRestatementReason     |-> [i \in 1 .. 1 |-> 0],
      settlDate                 |-> [i \in 1 .. 2 |-> 0],
      maturityDate              |-> [i \in 1 .. 2 |-> 0],
      calculatedCcyLastQty      |-> ZeroCalculatedCcyLastQty3,
      grossTradeAmt             |-> ZeroGrossTradeAmt3,
      benchmarkPrice            |-> [i \in 1 .. 8 |-> 0],
      mdTradeEntryId            |-> [i \in 1 .. 4 |-> 0],
      execRefId                 |-> [i \in 1 .. 40 |-> 0],
      fillsGroups               |-> ZeroFillsGroups4,
      outrightTradeEventsGroups |-> ZeroOutrightTradeEventsGroups ]

(* Execution Report Trade Addendum Outright at zero, then each field in turn at the values it is checked at *)
CheckedExecutionReportTradeAddendumOutright ==
    { ZeroExecutionReportTradeAddendumOutright }
        \cup { [ZeroExecutionReportTradeAddendumOutright EXCEPT !.seqNum = one] : one \in Sample(4) }
        \cup { [ZeroExecutionReportTradeAddendumOutright EXCEPT !.uuid = one] : one \in Sample(8) }
        \cup { [ZeroExecutionReportTradeAddendumOutright EXCEPT !.execId = one] : one \in Sample(40) }
        \cup { [ZeroExecutionReportTradeAddendumOutright EXCEPT !.senderId = one] : one \in Sample(20) }
        \cup { [ZeroExecutionReportTradeAddendumOutright EXCEPT !.clordid = one] : one \in Sample(20) }
        \cup { [ZeroExecutionReportTradeAddendumOutright EXCEPT !.partyDetailsListReqId = one] : one \in Sample(8) }
        \cup { [ZeroExecutionReportTradeAddendumOutright EXCEPT !.lastPx = one] : one \in Sample(8) }
        \cup { [ZeroExecutionReportTradeAddendumOutright EXCEPT !.orderId = one] : one \in Sample(8) }
        \cup { [ZeroExecutionReportTradeAddendumOutright EXCEPT !.transactTime = one] : one \in Sample(8) }
        \cup { [ZeroExecutionReportTradeAddendumOutright EXCEPT !.sendingTimeEpoch = one] : one \in Sample(8) }
        \cup { [ZeroExecutionReportTradeAddendumOutright EXCEPT !.secExecId = one] : one \in Sample(8) }
        \cup { [ZeroExecutionReportTradeAddendumOutright EXCEPT !.origSecondaryExecutionId = one] : one \in Sample(8) }
        \cup { [ZeroExecutionReportTradeAddendumOutright EXCEPT !.location = one] : one \in Sample(5) }
        \cup { [ZeroExecutionReportTradeAddendumOutright EXCEPT !.securityId = one] : one \in Sample(4) }
        \cup { [ZeroExecutionReportTradeAddendumOutright EXCEPT !.lastQty = one] : one \in Sample(4) }
        \cup { [ZeroExecutionReportTradeAddendumOutright EXCEPT !.sideTradeId = one] : one \in Sample(4) }
        \cup { [ZeroExecutionReportTradeAddendumOutright EXCEPT !.origSideTradeId = one] : one \in Sample(4) }
        \cup { [ZeroExecutionReportTradeAddendumOutright EXCEPT !.tradeDate = one] : one \in Sample(2) }
        \cup { [ZeroExecutionReportTradeAddendumOutright EXCEPT !.ordStatusTrdCxl = one] : one \in Sample(1) }
        \cup { [ZeroExecutionReportTradeAddendumOutright EXCEPT !.execType = one] : one \in Sample(1) }
        \cup { [ZeroExecutionReportTradeAddendumOutright EXCEPT !.side = one] : one \in Sample(1) }
        \cup { [ZeroExecutionReportTradeAddendumOutright EXCEPT !.manualOrderIndicator = one] : one \in Sample(1) }
        \cup { [ZeroExecutionReportTradeAddendumOutright EXCEPT !.possRetransFlag = one] : one \in Sample(1) }
        \cup { [ZeroExecutionReportTradeAddendumOutright EXCEPT !.execInst = one] : one \in Sample(1) }
        \cup { [ZeroExecutionReportTradeAddendumOutright EXCEPT !.executionMode = one] : one \in Sample(1) }
        \cup { [ZeroExecutionReportTradeAddendumOutright EXCEPT !.liquidityFlag = one] : one \in Sample(1) }
        \cup { [ZeroExecutionReportTradeAddendumOutright EXCEPT !.managedOrder = one] : one \in Sample(1) }
        \cup { [ZeroExecutionReportTradeAddendumOutright EXCEPT !.shortSaleType = one] : one \in Sample(1) }
        \cup { [ZeroExecutionReportTradeAddendumOutright EXCEPT !.discretionPrice = one] : one \in Sample(8) }
        \cup { [ZeroExecutionReportTradeAddendumOutright EXCEPT !.trdType = one] : one \in Sample(2) }
        \cup { [ZeroExecutionReportTradeAddendumOutright EXCEPT !.execRestatementReason = one] : one \in Sample(1) }
        \cup { [ZeroExecutionReportTradeAddendumOutright EXCEPT !.settlDate = one] : one \in Sample(2) }
        \cup { [ZeroExecutionReportTradeAddendumOutright EXCEPT !.maturityDate = one] : one \in Sample(2) }
        \cup { [ZeroExecutionReportTradeAddendumOutright EXCEPT !.calculatedCcyLastQty = one] : one \in CheckedCalculatedCcyLastQty3 }
        \cup { [ZeroExecutionReportTradeAddendumOutright EXCEPT !.grossTradeAmt = one] : one \in CheckedGrossTradeAmt3 }
        \cup { [ZeroExecutionReportTradeAddendumOutright EXCEPT !.benchmarkPrice = one] : one \in Sample(8) }
        \cup { [ZeroExecutionReportTradeAddendumOutright EXCEPT !.mdTradeEntryId = one] : one \in Sample(4) }
        \cup { [ZeroExecutionReportTradeAddendumOutright EXCEPT !.execRefId = one] : one \in Sample(40) }
        \cup { [ZeroExecutionReportTradeAddendumOutright EXCEPT !.fillsGroups = one] : one \in CheckedFillsGroups4 }
        \cup { [ZeroExecutionReportTradeAddendumOutright EXCEPT !.outrightTradeEventsGroups = one] : one \in CheckedOutrightTradeEventsGroups }

(***************************************************************************)
(* Fills Group: 15 bytes                                                   *)
(***************************************************************************)

FillsGroup5 ==
    [ fillPx        : Sample(8),
      fillQty       : Sample(4),
      fillExecId    : Sample(2),
      fillYieldType : Sample(1) ]

EncodeFillsGroup5(message) ==
    message.fillPx
        \o message.fillQty
        \o message.fillExecId
        \o message.fillYieldType

DecodeFillsGroup5(bytes) ==
    LET fillPx == ReadBytes(bytes, 8) IN IF ~fillPx.ok THEN Fail ELSE
    LET fillQty == ReadBytes(fillPx.rest, 4) IN IF ~fillQty.ok THEN Fail ELSE
    LET fillExecId == ReadBytes(fillQty.rest, 2) IN IF ~fillExecId.ok THEN Fail ELSE
    LET fillYieldType == ReadBytes(fillExecId.rest, 1) IN IF ~fillYieldType.ok THEN Fail ELSE
    Ok([ fillPx        |-> fillPx.value,
         fillQty       |-> fillQty.value,
         fillExecId    |-> fillExecId.value,
         fillYieldType |-> fillYieldType.value ], fillYieldType.rest)

ZeroFillsGroup5 ==
    [ fillPx        |-> [i \in 1 .. 8 |-> 0],
      fillQty       |-> [i \in 1 .. 4 |-> 0],
      fillExecId    |-> [i \in 1 .. 2 |-> 0],
      fillYieldType |-> [i \in 1 .. 1 |-> 0] ]

(* Fills Group at zero, then each field in turn at the values it is checked at *)
CheckedFillsGroup5 ==
    { ZeroFillsGroup5 }
        \cup { [ZeroFillsGroup5 EXCEPT !.fillPx = one] : one \in Sample(8) }
        \cup { [ZeroFillsGroup5 EXCEPT !.fillQty = one] : one \in Sample(4) }
        \cup { [ZeroFillsGroup5 EXCEPT !.fillExecId = one] : one \in Sample(2) }
        \cup { [ZeroFillsGroup5 EXCEPT !.fillYieldType = one] : one \in Sample(1) }

(* A run of Fills Group, written one after another *)
RECURSIVE EncodeFillsGroup5List(_)
EncodeFillsGroup5List(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeFillsGroup5(Head(messages)) \o EncodeFillsGroup5List(Tail(messages))

(* As many Fills Group as the field that counts them says *)
RECURSIVE ReadFillsGroup5List(_, _)
ReadFillsGroup5List(bytes, count) ==
    IF count = 0
    THEN Ok(<< >>, bytes)
    ELSE LET one == DecodeFillsGroup5(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadFillsGroup5List(one.rest, count - 1)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Fills Group of each kind, for the lists that carry them *)
OneFillsGroup5 == { ZeroFillsGroup5 }

(***************************************************************************)
(* Fills Groups                                                            *)
(***************************************************************************)

FillsGroups5 ==
    [ blockLength : Sample(2),
      fillsGroup  : SampleLists(OneFillsGroup5) ]

EncodeFillsGroups5(message) ==
    message.blockLength
        \o EncodeUIntBE(Len(message.fillsGroup), 1)
        \o EncodeFillsGroup5List(message.fillsGroup)

DecodeFillsGroups5(bytes) ==
    LET blockLength == ReadBytes(bytes, 2) IN IF ~blockLength.ok THEN Fail ELSE
    LET numInGroup == ReadUIntBE(blockLength.rest, 1) IN IF ~numInGroup.ok THEN Fail ELSE
    LET fillsGroup == ReadFillsGroup5List(numInGroup.rest, numInGroup.value) IN IF ~fillsGroup.ok THEN Fail ELSE
    Ok([ blockLength |-> blockLength.value,
         fillsGroup  |-> fillsGroup.value ], fillsGroup.rest)

ZeroFillsGroups5 ==
    [ blockLength |-> [i \in 1 .. 2 |-> 0],
      fillsGroup  |-> << >> ]

(* Fills Groups at zero, then each field in turn at the values it is checked at *)
CheckedFillsGroups5 ==
    { ZeroFillsGroups5 }
        \cup { [ZeroFillsGroups5 EXCEPT !.blockLength = one] : one \in Sample(2) }
        \cup { [ZeroFillsGroups5 EXCEPT !.fillsGroup = one] : one \in SampleLists(OneFillsGroup5) }

(***************************************************************************)
(* Trade Addendum Legs Group: 41 bytes                                     *)
(***************************************************************************)

TradeAddendumLegsGroup ==
    [ legExecId     : Sample(8),
      legLastPx     : Sample(8),
      legExecRefId  : Sample(8),
      legTradeId    : Sample(4),
      legTradeRefId : Sample(4),
      legSecurityId : Sample(4),
      legLastQty    : Sample(4),
      legSide       : Sample(1) ]

EncodeTradeAddendumLegsGroup(message) ==
    message.legExecId
        \o message.legLastPx
        \o message.legExecRefId
        \o message.legTradeId
        \o message.legTradeRefId
        \o message.legSecurityId
        \o message.legLastQty
        \o message.legSide

DecodeTradeAddendumLegsGroup(bytes) ==
    LET legExecId == ReadBytes(bytes, 8) IN IF ~legExecId.ok THEN Fail ELSE
    LET legLastPx == ReadBytes(legExecId.rest, 8) IN IF ~legLastPx.ok THEN Fail ELSE
    LET legExecRefId == ReadBytes(legLastPx.rest, 8) IN IF ~legExecRefId.ok THEN Fail ELSE
    LET legTradeId == ReadBytes(legExecRefId.rest, 4) IN IF ~legTradeId.ok THEN Fail ELSE
    LET legTradeRefId == ReadBytes(legTradeId.rest, 4) IN IF ~legTradeRefId.ok THEN Fail ELSE
    LET legSecurityId == ReadBytes(legTradeRefId.rest, 4) IN IF ~legSecurityId.ok THEN Fail ELSE
    LET legLastQty == ReadBytes(legSecurityId.rest, 4) IN IF ~legLastQty.ok THEN Fail ELSE
    LET legSide == ReadBytes(legLastQty.rest, 1) IN IF ~legSide.ok THEN Fail ELSE
    Ok([ legExecId     |-> legExecId.value,
         legLastPx     |-> legLastPx.value,
         legExecRefId  |-> legExecRefId.value,
         legTradeId    |-> legTradeId.value,
         legTradeRefId |-> legTradeRefId.value,
         legSecurityId |-> legSecurityId.value,
         legLastQty    |-> legLastQty.value,
         legSide       |-> legSide.value ], legSide.rest)

ZeroTradeAddendumLegsGroup ==
    [ legExecId     |-> [i \in 1 .. 8 |-> 0],
      legLastPx     |-> [i \in 1 .. 8 |-> 0],
      legExecRefId  |-> [i \in 1 .. 8 |-> 0],
      legTradeId    |-> [i \in 1 .. 4 |-> 0],
      legTradeRefId |-> [i \in 1 .. 4 |-> 0],
      legSecurityId |-> [i \in 1 .. 4 |-> 0],
      legLastQty    |-> [i \in 1 .. 4 |-> 0],
      legSide       |-> [i \in 1 .. 1 |-> 0] ]

(* Trade Addendum Legs Group at zero, then each field in turn at the values it is checked at *)
CheckedTradeAddendumLegsGroup ==
    { ZeroTradeAddendumLegsGroup }
        \cup { [ZeroTradeAddendumLegsGroup EXCEPT !.legExecId = one] : one \in Sample(8) }
        \cup { [ZeroTradeAddendumLegsGroup EXCEPT !.legLastPx = one] : one \in Sample(8) }
        \cup { [ZeroTradeAddendumLegsGroup EXCEPT !.legExecRefId = one] : one \in Sample(8) }
        \cup { [ZeroTradeAddendumLegsGroup EXCEPT !.legTradeId = one] : one \in Sample(4) }
        \cup { [ZeroTradeAddendumLegsGroup EXCEPT !.legTradeRefId = one] : one \in Sample(4) }
        \cup { [ZeroTradeAddendumLegsGroup EXCEPT !.legSecurityId = one] : one \in Sample(4) }
        \cup { [ZeroTradeAddendumLegsGroup EXCEPT !.legLastQty = one] : one \in Sample(4) }
        \cup { [ZeroTradeAddendumLegsGroup EXCEPT !.legSide = one] : one \in Sample(1) }

(* A run of Trade Addendum Legs Group, written one after another *)
RECURSIVE EncodeTradeAddendumLegsGroupList(_)
EncodeTradeAddendumLegsGroupList(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeTradeAddendumLegsGroup(Head(messages)) \o EncodeTradeAddendumLegsGroupList(Tail(messages))

(* As many Trade Addendum Legs Group as the field that counts them says *)
RECURSIVE ReadTradeAddendumLegsGroupList(_, _)
ReadTradeAddendumLegsGroupList(bytes, count) ==
    IF count = 0
    THEN Ok(<< >>, bytes)
    ELSE LET one == DecodeTradeAddendumLegsGroup(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadTradeAddendumLegsGroupList(one.rest, count - 1)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Trade Addendum Legs Group of each kind, for the lists that carry them *)
OneTradeAddendumLegsGroup == { ZeroTradeAddendumLegsGroup }

(***************************************************************************)
(* Trade Addendum Legs Groups                                              *)
(***************************************************************************)

TradeAddendumLegsGroups ==
    [ blockLength            : Sample(2),
      tradeAddendumLegsGroup : SampleLists(OneTradeAddendumLegsGroup) ]

EncodeTradeAddendumLegsGroups(message) ==
    message.blockLength
        \o EncodeUIntBE(Len(message.tradeAddendumLegsGroup), 1)
        \o EncodeTradeAddendumLegsGroupList(message.tradeAddendumLegsGroup)

DecodeTradeAddendumLegsGroups(bytes) ==
    LET blockLength == ReadBytes(bytes, 2) IN IF ~blockLength.ok THEN Fail ELSE
    LET numInGroup == ReadUIntBE(blockLength.rest, 1) IN IF ~numInGroup.ok THEN Fail ELSE
    LET tradeAddendumLegsGroup == ReadTradeAddendumLegsGroupList(numInGroup.rest, numInGroup.value) IN IF ~tradeAddendumLegsGroup.ok THEN Fail ELSE
    Ok([ blockLength            |-> blockLength.value,
         tradeAddendumLegsGroup |-> tradeAddendumLegsGroup.value ], tradeAddendumLegsGroup.rest)

ZeroTradeAddendumLegsGroups ==
    [ blockLength            |-> [i \in 1 .. 2 |-> 0],
      tradeAddendumLegsGroup |-> << >> ]

(* Trade Addendum Legs Groups at zero, then each field in turn at the values it is checked at *)
CheckedTradeAddendumLegsGroups ==
    { ZeroTradeAddendumLegsGroups }
        \cup { [ZeroTradeAddendumLegsGroups EXCEPT !.blockLength = one] : one \in Sample(2) }
        \cup { [ZeroTradeAddendumLegsGroups EXCEPT !.tradeAddendumLegsGroup = one] : one \in SampleLists(OneTradeAddendumLegsGroup) }

(***************************************************************************)
(* Spread Trade Events Group: 27 bytes                                     *)
(***************************************************************************)

SpreadTradeEventsGroup ==
    [ orderEventPx             : Sample(8),
      orderEventText           : Sample(5),
      orderEventExecId         : Sample(4),
      orderEventQty            : Sample(4),
      tradeAddendum            : Sample(1),
      orderEventReason         : Sample(1),
      originalOrderEventExecId : Sample(4) ]

EncodeSpreadTradeEventsGroup(message) ==
    message.orderEventPx
        \o message.orderEventText
        \o message.orderEventExecId
        \o message.orderEventQty
        \o message.tradeAddendum
        \o message.orderEventReason
        \o message.originalOrderEventExecId

DecodeSpreadTradeEventsGroup(bytes) ==
    LET orderEventPx == ReadBytes(bytes, 8) IN IF ~orderEventPx.ok THEN Fail ELSE
    LET orderEventText == ReadBytes(orderEventPx.rest, 5) IN IF ~orderEventText.ok THEN Fail ELSE
    LET orderEventExecId == ReadBytes(orderEventText.rest, 4) IN IF ~orderEventExecId.ok THEN Fail ELSE
    LET orderEventQty == ReadBytes(orderEventExecId.rest, 4) IN IF ~orderEventQty.ok THEN Fail ELSE
    LET tradeAddendum == ReadBytes(orderEventQty.rest, 1) IN IF ~tradeAddendum.ok THEN Fail ELSE
    LET orderEventReason == ReadBytes(tradeAddendum.rest, 1) IN IF ~orderEventReason.ok THEN Fail ELSE
    LET originalOrderEventExecId == ReadBytes(orderEventReason.rest, 4) IN IF ~originalOrderEventExecId.ok THEN Fail ELSE
    Ok([ orderEventPx             |-> orderEventPx.value,
         orderEventText           |-> orderEventText.value,
         orderEventExecId         |-> orderEventExecId.value,
         orderEventQty            |-> orderEventQty.value,
         tradeAddendum            |-> tradeAddendum.value,
         orderEventReason         |-> orderEventReason.value,
         originalOrderEventExecId |-> originalOrderEventExecId.value ], originalOrderEventExecId.rest)

ZeroSpreadTradeEventsGroup ==
    [ orderEventPx             |-> [i \in 1 .. 8 |-> 0],
      orderEventText           |-> [i \in 1 .. 5 |-> 0],
      orderEventExecId         |-> [i \in 1 .. 4 |-> 0],
      orderEventQty            |-> [i \in 1 .. 4 |-> 0],
      tradeAddendum            |-> [i \in 1 .. 1 |-> 0],
      orderEventReason         |-> [i \in 1 .. 1 |-> 0],
      originalOrderEventExecId |-> [i \in 1 .. 4 |-> 0] ]

(* Spread Trade Events Group at zero, then each field in turn at the values it is checked at *)
CheckedSpreadTradeEventsGroup ==
    { ZeroSpreadTradeEventsGroup }
        \cup { [ZeroSpreadTradeEventsGroup EXCEPT !.orderEventPx = one] : one \in Sample(8) }
        \cup { [ZeroSpreadTradeEventsGroup EXCEPT !.orderEventText = one] : one \in Sample(5) }
        \cup { [ZeroSpreadTradeEventsGroup EXCEPT !.orderEventExecId = one] : one \in Sample(4) }
        \cup { [ZeroSpreadTradeEventsGroup EXCEPT !.orderEventQty = one] : one \in Sample(4) }
        \cup { [ZeroSpreadTradeEventsGroup EXCEPT !.tradeAddendum = one] : one \in Sample(1) }
        \cup { [ZeroSpreadTradeEventsGroup EXCEPT !.orderEventReason = one] : one \in Sample(1) }
        \cup { [ZeroSpreadTradeEventsGroup EXCEPT !.originalOrderEventExecId = one] : one \in Sample(4) }

(* A run of Spread Trade Events Group, written one after another *)
RECURSIVE EncodeSpreadTradeEventsGroupList(_)
EncodeSpreadTradeEventsGroupList(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeSpreadTradeEventsGroup(Head(messages)) \o EncodeSpreadTradeEventsGroupList(Tail(messages))

(* As many Spread Trade Events Group as the field that counts them says *)
RECURSIVE ReadSpreadTradeEventsGroupList(_, _)
ReadSpreadTradeEventsGroupList(bytes, count) ==
    IF count = 0
    THEN Ok(<< >>, bytes)
    ELSE LET one == DecodeSpreadTradeEventsGroup(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadSpreadTradeEventsGroupList(one.rest, count - 1)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Spread Trade Events Group of each kind, for the lists that carry them *)
OneSpreadTradeEventsGroup == { ZeroSpreadTradeEventsGroup }

(***************************************************************************)
(* Spread Trade Events Groups                                              *)
(***************************************************************************)

SpreadTradeEventsGroups ==
    [ blockLength            : Sample(2),
      spreadTradeEventsGroup : SampleLists(OneSpreadTradeEventsGroup) ]

EncodeSpreadTradeEventsGroups(message) ==
    message.blockLength
        \o EncodeUIntBE(Len(message.spreadTradeEventsGroup), 1)
        \o EncodeSpreadTradeEventsGroupList(message.spreadTradeEventsGroup)

DecodeSpreadTradeEventsGroups(bytes) ==
    LET blockLength == ReadBytes(bytes, 2) IN IF ~blockLength.ok THEN Fail ELSE
    LET numInGroup == ReadUIntBE(blockLength.rest, 1) IN IF ~numInGroup.ok THEN Fail ELSE
    LET spreadTradeEventsGroup == ReadSpreadTradeEventsGroupList(numInGroup.rest, numInGroup.value) IN IF ~spreadTradeEventsGroup.ok THEN Fail ELSE
    Ok([ blockLength            |-> blockLength.value,
         spreadTradeEventsGroup |-> spreadTradeEventsGroup.value ], spreadTradeEventsGroup.rest)

ZeroSpreadTradeEventsGroups ==
    [ blockLength            |-> [i \in 1 .. 2 |-> 0],
      spreadTradeEventsGroup |-> << >> ]

(* Spread Trade Events Groups at zero, then each field in turn at the values it is checked at *)
CheckedSpreadTradeEventsGroups ==
    { ZeroSpreadTradeEventsGroups }
        \cup { [ZeroSpreadTradeEventsGroups EXCEPT !.blockLength = one] : one \in Sample(2) }
        \cup { [ZeroSpreadTradeEventsGroups EXCEPT !.spreadTradeEventsGroup = one] : one \in SampleLists(OneSpreadTradeEventsGroup) }

(***************************************************************************)
(* Execution Report Trade Addendum Spread                                  *)
(***************************************************************************)

ExecutionReportTradeAddendumSpread ==
    [ seqNum                   : Sample(4),
      uuid                     : Sample(8),
      execId                   : Sample(40),
      senderId                 : Sample(20),
      clordid                  : Sample(20),
      partyDetailsListReqId    : Sample(8),
      lastPx                   : Sample(8),
      orderId                  : Sample(8),
      transactTime             : Sample(8),
      sendingTimeEpoch         : Sample(8),
      secExecId                : Sample(8),
      origSecondaryExecutionId : Sample(8),
      location                 : Sample(5),
      securityId               : Sample(4),
      mdTradeEntryId           : Sample(4),
      lastQty                  : Sample(4),
      sideTradeId              : Sample(4),
      origSideTradeId          : Sample(4),
      tradeDate                : Sample(2),
      ordStatusTrdCxl          : Sample(1),
      execType                 : Sample(1),
      ordTypeOptional          : Sample(1),
      side                     : Sample(1),
      manualOrderIndicator     : Sample(1),
      possRetransFlag          : Sample(1),
      totalNumSecurities       : Sample(1),
      execInst                 : Sample(1),
      executionMode            : Sample(1),
      liquidityFlag            : Sample(1),
      managedOrder             : Sample(1),
      shortSaleType            : Sample(1),
      execRefId                : Sample(40),
      fillsGroups              : FillsGroups5,
      tradeAddendumLegsGroups  : TradeAddendumLegsGroups,
      spreadTradeEventsGroups  : SpreadTradeEventsGroups ]

EncodeExecutionReportTradeAddendumSpread(message) ==
    message.seqNum
        \o message.uuid
        \o message.execId
        \o message.senderId
        \o message.clordid
        \o message.partyDetailsListReqId
        \o message.lastPx
        \o message.orderId
        \o message.transactTime
        \o message.sendingTimeEpoch
        \o message.secExecId
        \o message.origSecondaryExecutionId
        \o message.location
        \o message.securityId
        \o message.mdTradeEntryId
        \o message.lastQty
        \o message.sideTradeId
        \o message.origSideTradeId
        \o message.tradeDate
        \o message.ordStatusTrdCxl
        \o message.execType
        \o message.ordTypeOptional
        \o message.side
        \o message.manualOrderIndicator
        \o message.possRetransFlag
        \o message.totalNumSecurities
        \o message.execInst
        \o message.executionMode
        \o message.liquidityFlag
        \o message.managedOrder
        \o message.shortSaleType
        \o message.execRefId
        \o EncodeFillsGroups5(message.fillsGroups)
        \o EncodeTradeAddendumLegsGroups(message.tradeAddendumLegsGroups)
        \o EncodeSpreadTradeEventsGroups(message.spreadTradeEventsGroups)

DecodeExecutionReportTradeAddendumSpread(bytes) ==
    LET seqNum == ReadBytes(bytes, 4) IN IF ~seqNum.ok THEN Fail ELSE
    LET uuid == ReadBytes(seqNum.rest, 8) IN IF ~uuid.ok THEN Fail ELSE
    LET execId == ReadBytes(uuid.rest, 40) IN IF ~execId.ok THEN Fail ELSE
    LET senderId == ReadBytes(execId.rest, 20) IN IF ~senderId.ok THEN Fail ELSE
    LET clordid == ReadBytes(senderId.rest, 20) IN IF ~clordid.ok THEN Fail ELSE
    LET partyDetailsListReqId == ReadBytes(clordid.rest, 8) IN IF ~partyDetailsListReqId.ok THEN Fail ELSE
    LET lastPx == ReadBytes(partyDetailsListReqId.rest, 8) IN IF ~lastPx.ok THEN Fail ELSE
    LET orderId == ReadBytes(lastPx.rest, 8) IN IF ~orderId.ok THEN Fail ELSE
    LET transactTime == ReadBytes(orderId.rest, 8) IN IF ~transactTime.ok THEN Fail ELSE
    LET sendingTimeEpoch == ReadBytes(transactTime.rest, 8) IN IF ~sendingTimeEpoch.ok THEN Fail ELSE
    LET secExecId == ReadBytes(sendingTimeEpoch.rest, 8) IN IF ~secExecId.ok THEN Fail ELSE
    LET origSecondaryExecutionId == ReadBytes(secExecId.rest, 8) IN IF ~origSecondaryExecutionId.ok THEN Fail ELSE
    LET location == ReadBytes(origSecondaryExecutionId.rest, 5) IN IF ~location.ok THEN Fail ELSE
    LET securityId == ReadBytes(location.rest, 4) IN IF ~securityId.ok THEN Fail ELSE
    LET mdTradeEntryId == ReadBytes(securityId.rest, 4) IN IF ~mdTradeEntryId.ok THEN Fail ELSE
    LET lastQty == ReadBytes(mdTradeEntryId.rest, 4) IN IF ~lastQty.ok THEN Fail ELSE
    LET sideTradeId == ReadBytes(lastQty.rest, 4) IN IF ~sideTradeId.ok THEN Fail ELSE
    LET origSideTradeId == ReadBytes(sideTradeId.rest, 4) IN IF ~origSideTradeId.ok THEN Fail ELSE
    LET tradeDate == ReadBytes(origSideTradeId.rest, 2) IN IF ~tradeDate.ok THEN Fail ELSE
    LET ordStatusTrdCxl == ReadBytes(tradeDate.rest, 1) IN IF ~ordStatusTrdCxl.ok THEN Fail ELSE
    LET execType == ReadBytes(ordStatusTrdCxl.rest, 1) IN IF ~execType.ok THEN Fail ELSE
    LET ordTypeOptional == ReadBytes(execType.rest, 1) IN IF ~ordTypeOptional.ok THEN Fail ELSE
    LET side == ReadBytes(ordTypeOptional.rest, 1) IN IF ~side.ok THEN Fail ELSE
    LET manualOrderIndicator == ReadBytes(side.rest, 1) IN IF ~manualOrderIndicator.ok THEN Fail ELSE
    LET possRetransFlag == ReadBytes(manualOrderIndicator.rest, 1) IN IF ~possRetransFlag.ok THEN Fail ELSE
    LET totalNumSecurities == ReadBytes(possRetransFlag.rest, 1) IN IF ~totalNumSecurities.ok THEN Fail ELSE
    LET execInst == ReadBytes(totalNumSecurities.rest, 1) IN IF ~execInst.ok THEN Fail ELSE
    LET executionMode == ReadBytes(execInst.rest, 1) IN IF ~executionMode.ok THEN Fail ELSE
    LET liquidityFlag == ReadBytes(executionMode.rest, 1) IN IF ~liquidityFlag.ok THEN Fail ELSE
    LET managedOrder == ReadBytes(liquidityFlag.rest, 1) IN IF ~managedOrder.ok THEN Fail ELSE
    LET shortSaleType == ReadBytes(managedOrder.rest, 1) IN IF ~shortSaleType.ok THEN Fail ELSE
    LET execRefId == ReadBytes(shortSaleType.rest, 40) IN IF ~execRefId.ok THEN Fail ELSE
    LET fillsGroups == DecodeFillsGroups5(execRefId.rest) IN IF ~fillsGroups.ok THEN Fail ELSE
    LET tradeAddendumLegsGroups == DecodeTradeAddendumLegsGroups(fillsGroups.rest) IN IF ~tradeAddendumLegsGroups.ok THEN Fail ELSE
    LET spreadTradeEventsGroups == DecodeSpreadTradeEventsGroups(tradeAddendumLegsGroups.rest) IN IF ~spreadTradeEventsGroups.ok THEN Fail ELSE
    Ok([ seqNum                   |-> seqNum.value,
         uuid                     |-> uuid.value,
         execId                   |-> execId.value,
         senderId                 |-> senderId.value,
         clordid                  |-> clordid.value,
         partyDetailsListReqId    |-> partyDetailsListReqId.value,
         lastPx                   |-> lastPx.value,
         orderId                  |-> orderId.value,
         transactTime             |-> transactTime.value,
         sendingTimeEpoch         |-> sendingTimeEpoch.value,
         secExecId                |-> secExecId.value,
         origSecondaryExecutionId |-> origSecondaryExecutionId.value,
         location                 |-> location.value,
         securityId               |-> securityId.value,
         mdTradeEntryId           |-> mdTradeEntryId.value,
         lastQty                  |-> lastQty.value,
         sideTradeId              |-> sideTradeId.value,
         origSideTradeId          |-> origSideTradeId.value,
         tradeDate                |-> tradeDate.value,
         ordStatusTrdCxl          |-> ordStatusTrdCxl.value,
         execType                 |-> execType.value,
         ordTypeOptional          |-> ordTypeOptional.value,
         side                     |-> side.value,
         manualOrderIndicator     |-> manualOrderIndicator.value,
         possRetransFlag          |-> possRetransFlag.value,
         totalNumSecurities       |-> totalNumSecurities.value,
         execInst                 |-> execInst.value,
         executionMode            |-> executionMode.value,
         liquidityFlag            |-> liquidityFlag.value,
         managedOrder             |-> managedOrder.value,
         shortSaleType            |-> shortSaleType.value,
         execRefId                |-> execRefId.value,
         fillsGroups              |-> fillsGroups.value,
         tradeAddendumLegsGroups  |-> tradeAddendumLegsGroups.value,
         spreadTradeEventsGroups  |-> spreadTradeEventsGroups.value ], spreadTradeEventsGroups.rest)

ZeroExecutionReportTradeAddendumSpread ==
    [ seqNum                   |-> [i \in 1 .. 4 |-> 0],
      uuid                     |-> [i \in 1 .. 8 |-> 0],
      execId                   |-> [i \in 1 .. 40 |-> 0],
      senderId                 |-> [i \in 1 .. 20 |-> 0],
      clordid                  |-> [i \in 1 .. 20 |-> 0],
      partyDetailsListReqId    |-> [i \in 1 .. 8 |-> 0],
      lastPx                   |-> [i \in 1 .. 8 |-> 0],
      orderId                  |-> [i \in 1 .. 8 |-> 0],
      transactTime             |-> [i \in 1 .. 8 |-> 0],
      sendingTimeEpoch         |-> [i \in 1 .. 8 |-> 0],
      secExecId                |-> [i \in 1 .. 8 |-> 0],
      origSecondaryExecutionId |-> [i \in 1 .. 8 |-> 0],
      location                 |-> [i \in 1 .. 5 |-> 0],
      securityId               |-> [i \in 1 .. 4 |-> 0],
      mdTradeEntryId           |-> [i \in 1 .. 4 |-> 0],
      lastQty                  |-> [i \in 1 .. 4 |-> 0],
      sideTradeId              |-> [i \in 1 .. 4 |-> 0],
      origSideTradeId          |-> [i \in 1 .. 4 |-> 0],
      tradeDate                |-> [i \in 1 .. 2 |-> 0],
      ordStatusTrdCxl          |-> [i \in 1 .. 1 |-> 0],
      execType                 |-> [i \in 1 .. 1 |-> 0],
      ordTypeOptional          |-> [i \in 1 .. 1 |-> 0],
      side                     |-> [i \in 1 .. 1 |-> 0],
      manualOrderIndicator     |-> [i \in 1 .. 1 |-> 0],
      possRetransFlag          |-> [i \in 1 .. 1 |-> 0],
      totalNumSecurities       |-> [i \in 1 .. 1 |-> 0],
      execInst                 |-> [i \in 1 .. 1 |-> 0],
      executionMode            |-> [i \in 1 .. 1 |-> 0],
      liquidityFlag            |-> [i \in 1 .. 1 |-> 0],
      managedOrder             |-> [i \in 1 .. 1 |-> 0],
      shortSaleType            |-> [i \in 1 .. 1 |-> 0],
      execRefId                |-> [i \in 1 .. 40 |-> 0],
      fillsGroups              |-> ZeroFillsGroups5,
      tradeAddendumLegsGroups  |-> ZeroTradeAddendumLegsGroups,
      spreadTradeEventsGroups  |-> ZeroSpreadTradeEventsGroups ]

(* Execution Report Trade Addendum Spread at zero, then each field in turn at the values it is checked at *)
CheckedExecutionReportTradeAddendumSpread ==
    { ZeroExecutionReportTradeAddendumSpread }
        \cup { [ZeroExecutionReportTradeAddendumSpread EXCEPT !.seqNum = one] : one \in Sample(4) }
        \cup { [ZeroExecutionReportTradeAddendumSpread EXCEPT !.uuid = one] : one \in Sample(8) }
        \cup { [ZeroExecutionReportTradeAddendumSpread EXCEPT !.execId = one] : one \in Sample(40) }
        \cup { [ZeroExecutionReportTradeAddendumSpread EXCEPT !.senderId = one] : one \in Sample(20) }
        \cup { [ZeroExecutionReportTradeAddendumSpread EXCEPT !.clordid = one] : one \in Sample(20) }
        \cup { [ZeroExecutionReportTradeAddendumSpread EXCEPT !.partyDetailsListReqId = one] : one \in Sample(8) }
        \cup { [ZeroExecutionReportTradeAddendumSpread EXCEPT !.lastPx = one] : one \in Sample(8) }
        \cup { [ZeroExecutionReportTradeAddendumSpread EXCEPT !.orderId = one] : one \in Sample(8) }
        \cup { [ZeroExecutionReportTradeAddendumSpread EXCEPT !.transactTime = one] : one \in Sample(8) }
        \cup { [ZeroExecutionReportTradeAddendumSpread EXCEPT !.sendingTimeEpoch = one] : one \in Sample(8) }
        \cup { [ZeroExecutionReportTradeAddendumSpread EXCEPT !.secExecId = one] : one \in Sample(8) }
        \cup { [ZeroExecutionReportTradeAddendumSpread EXCEPT !.origSecondaryExecutionId = one] : one \in Sample(8) }
        \cup { [ZeroExecutionReportTradeAddendumSpread EXCEPT !.location = one] : one \in Sample(5) }
        \cup { [ZeroExecutionReportTradeAddendumSpread EXCEPT !.securityId = one] : one \in Sample(4) }
        \cup { [ZeroExecutionReportTradeAddendumSpread EXCEPT !.mdTradeEntryId = one] : one \in Sample(4) }
        \cup { [ZeroExecutionReportTradeAddendumSpread EXCEPT !.lastQty = one] : one \in Sample(4) }
        \cup { [ZeroExecutionReportTradeAddendumSpread EXCEPT !.sideTradeId = one] : one \in Sample(4) }
        \cup { [ZeroExecutionReportTradeAddendumSpread EXCEPT !.origSideTradeId = one] : one \in Sample(4) }
        \cup { [ZeroExecutionReportTradeAddendumSpread EXCEPT !.tradeDate = one] : one \in Sample(2) }
        \cup { [ZeroExecutionReportTradeAddendumSpread EXCEPT !.ordStatusTrdCxl = one] : one \in Sample(1) }
        \cup { [ZeroExecutionReportTradeAddendumSpread EXCEPT !.execType = one] : one \in Sample(1) }
        \cup { [ZeroExecutionReportTradeAddendumSpread EXCEPT !.ordTypeOptional = one] : one \in Sample(1) }
        \cup { [ZeroExecutionReportTradeAddendumSpread EXCEPT !.side = one] : one \in Sample(1) }
        \cup { [ZeroExecutionReportTradeAddendumSpread EXCEPT !.manualOrderIndicator = one] : one \in Sample(1) }
        \cup { [ZeroExecutionReportTradeAddendumSpread EXCEPT !.possRetransFlag = one] : one \in Sample(1) }
        \cup { [ZeroExecutionReportTradeAddendumSpread EXCEPT !.totalNumSecurities = one] : one \in Sample(1) }
        \cup { [ZeroExecutionReportTradeAddendumSpread EXCEPT !.execInst = one] : one \in Sample(1) }
        \cup { [ZeroExecutionReportTradeAddendumSpread EXCEPT !.executionMode = one] : one \in Sample(1) }
        \cup { [ZeroExecutionReportTradeAddendumSpread EXCEPT !.liquidityFlag = one] : one \in Sample(1) }
        \cup { [ZeroExecutionReportTradeAddendumSpread EXCEPT !.managedOrder = one] : one \in Sample(1) }
        \cup { [ZeroExecutionReportTradeAddendumSpread EXCEPT !.shortSaleType = one] : one \in Sample(1) }
        \cup { [ZeroExecutionReportTradeAddendumSpread EXCEPT !.execRefId = one] : one \in Sample(40) }
        \cup { [ZeroExecutionReportTradeAddendumSpread EXCEPT !.fillsGroups = one] : one \in CheckedFillsGroups5 }
        \cup { [ZeroExecutionReportTradeAddendumSpread EXCEPT !.tradeAddendumLegsGroups = one] : one \in CheckedTradeAddendumLegsGroups }
        \cup { [ZeroExecutionReportTradeAddendumSpread EXCEPT !.spreadTradeEventsGroups = one] : one \in CheckedSpreadTradeEventsGroups }

(***************************************************************************)
(* Calculated Ccy Last Qty: 9 bytes                                        *)
(***************************************************************************)

CalculatedCcyLastQty4 ==
    [ mantissa : Sample(8),
      exponent : Sample(1) ]

EncodeCalculatedCcyLastQty4(message) ==
    message.mantissa
        \o message.exponent

DecodeCalculatedCcyLastQty4(bytes) ==
    LET mantissa == ReadBytes(bytes, 8) IN IF ~mantissa.ok THEN Fail ELSE
    LET exponent == ReadBytes(mantissa.rest, 1) IN IF ~exponent.ok THEN Fail ELSE
    Ok([ mantissa |-> mantissa.value,
         exponent |-> exponent.value ], exponent.rest)

ZeroCalculatedCcyLastQty4 ==
    [ mantissa |-> [i \in 1 .. 8 |-> 0],
      exponent |-> [i \in 1 .. 1 |-> 0] ]

(* Calculated Ccy Last Qty at zero, then each field in turn at the values it is checked at *)
CheckedCalculatedCcyLastQty4 ==
    { ZeroCalculatedCcyLastQty4 }
        \cup { [ZeroCalculatedCcyLastQty4 EXCEPT !.mantissa = one] : one \in Sample(8) }
        \cup { [ZeroCalculatedCcyLastQty4 EXCEPT !.exponent = one] : one \in Sample(1) }

(***************************************************************************)
(* Gross Trade Amt: 9 bytes                                                *)
(***************************************************************************)

GrossTradeAmt4 ==
    [ mantissa : Sample(8),
      exponent : Sample(1) ]

EncodeGrossTradeAmt4(message) ==
    message.mantissa
        \o message.exponent

DecodeGrossTradeAmt4(bytes) ==
    LET mantissa == ReadBytes(bytes, 8) IN IF ~mantissa.ok THEN Fail ELSE
    LET exponent == ReadBytes(mantissa.rest, 1) IN IF ~exponent.ok THEN Fail ELSE
    Ok([ mantissa |-> mantissa.value,
         exponent |-> exponent.value ], exponent.rest)

ZeroGrossTradeAmt4 ==
    [ mantissa |-> [i \in 1 .. 8 |-> 0],
      exponent |-> [i \in 1 .. 1 |-> 0] ]

(* Gross Trade Amt at zero, then each field in turn at the values it is checked at *)
CheckedGrossTradeAmt4 ==
    { ZeroGrossTradeAmt4 }
        \cup { [ZeroGrossTradeAmt4 EXCEPT !.mantissa = one] : one \in Sample(8) }
        \cup { [ZeroGrossTradeAmt4 EXCEPT !.exponent = one] : one \in Sample(1) }

(***************************************************************************)
(* Fills Group: 15 bytes                                                   *)
(***************************************************************************)

FillsGroup6 ==
    [ fillPx        : Sample(8),
      fillQty       : Sample(4),
      fillExecId    : Sample(2),
      fillYieldType : Sample(1) ]

EncodeFillsGroup6(message) ==
    message.fillPx
        \o message.fillQty
        \o message.fillExecId
        \o message.fillYieldType

DecodeFillsGroup6(bytes) ==
    LET fillPx == ReadBytes(bytes, 8) IN IF ~fillPx.ok THEN Fail ELSE
    LET fillQty == ReadBytes(fillPx.rest, 4) IN IF ~fillQty.ok THEN Fail ELSE
    LET fillExecId == ReadBytes(fillQty.rest, 2) IN IF ~fillExecId.ok THEN Fail ELSE
    LET fillYieldType == ReadBytes(fillExecId.rest, 1) IN IF ~fillYieldType.ok THEN Fail ELSE
    Ok([ fillPx        |-> fillPx.value,
         fillQty       |-> fillQty.value,
         fillExecId    |-> fillExecId.value,
         fillYieldType |-> fillYieldType.value ], fillYieldType.rest)

ZeroFillsGroup6 ==
    [ fillPx        |-> [i \in 1 .. 8 |-> 0],
      fillQty       |-> [i \in 1 .. 4 |-> 0],
      fillExecId    |-> [i \in 1 .. 2 |-> 0],
      fillYieldType |-> [i \in 1 .. 1 |-> 0] ]

(* Fills Group at zero, then each field in turn at the values it is checked at *)
CheckedFillsGroup6 ==
    { ZeroFillsGroup6 }
        \cup { [ZeroFillsGroup6 EXCEPT !.fillPx = one] : one \in Sample(8) }
        \cup { [ZeroFillsGroup6 EXCEPT !.fillQty = one] : one \in Sample(4) }
        \cup { [ZeroFillsGroup6 EXCEPT !.fillExecId = one] : one \in Sample(2) }
        \cup { [ZeroFillsGroup6 EXCEPT !.fillYieldType = one] : one \in Sample(1) }

(* A run of Fills Group, written one after another *)
RECURSIVE EncodeFillsGroup6List(_)
EncodeFillsGroup6List(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeFillsGroup6(Head(messages)) \o EncodeFillsGroup6List(Tail(messages))

(* As many Fills Group as the field that counts them says *)
RECURSIVE ReadFillsGroup6List(_, _)
ReadFillsGroup6List(bytes, count) ==
    IF count = 0
    THEN Ok(<< >>, bytes)
    ELSE LET one == DecodeFillsGroup6(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadFillsGroup6List(one.rest, count - 1)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Fills Group of each kind, for the lists that carry them *)
OneFillsGroup6 == { ZeroFillsGroup6 }

(***************************************************************************)
(* Fills Groups                                                            *)
(***************************************************************************)

FillsGroups6 ==
    [ blockLength : Sample(2),
      fillsGroup  : SampleLists(OneFillsGroup6) ]

EncodeFillsGroups6(message) ==
    message.blockLength
        \o EncodeUIntBE(Len(message.fillsGroup), 1)
        \o EncodeFillsGroup6List(message.fillsGroup)

DecodeFillsGroups6(bytes) ==
    LET blockLength == ReadBytes(bytes, 2) IN IF ~blockLength.ok THEN Fail ELSE
    LET numInGroup == ReadUIntBE(blockLength.rest, 1) IN IF ~numInGroup.ok THEN Fail ELSE
    LET fillsGroup == ReadFillsGroup6List(numInGroup.rest, numInGroup.value) IN IF ~fillsGroup.ok THEN Fail ELSE
    Ok([ blockLength |-> blockLength.value,
         fillsGroup  |-> fillsGroup.value ], fillsGroup.rest)

ZeroFillsGroups6 ==
    [ blockLength |-> [i \in 1 .. 2 |-> 0],
      fillsGroup  |-> << >> ]

(* Fills Groups at zero, then each field in turn at the values it is checked at *)
CheckedFillsGroups6 ==
    { ZeroFillsGroups6 }
        \cup { [ZeroFillsGroups6 EXCEPT !.blockLength = one] : one \in Sample(2) }
        \cup { [ZeroFillsGroups6 EXCEPT !.fillsGroup = one] : one \in SampleLists(OneFillsGroup6) }

(***************************************************************************)
(* Contra Gross Trade Amt: 9 bytes                                         *)
(***************************************************************************)

ContraGrossTradeAmt4 ==
    [ mantissa : Sample(8),
      exponent : Sample(1) ]

EncodeContraGrossTradeAmt4(message) ==
    message.mantissa
        \o message.exponent

DecodeContraGrossTradeAmt4(bytes) ==
    LET mantissa == ReadBytes(bytes, 8) IN IF ~mantissa.ok THEN Fail ELSE
    LET exponent == ReadBytes(mantissa.rest, 1) IN IF ~exponent.ok THEN Fail ELSE
    Ok([ mantissa |-> mantissa.value,
         exponent |-> exponent.value ], exponent.rest)

ZeroContraGrossTradeAmt4 ==
    [ mantissa |-> [i \in 1 .. 8 |-> 0],
      exponent |-> [i \in 1 .. 1 |-> 0] ]

(* Contra Gross Trade Amt at zero, then each field in turn at the values it is checked at *)
CheckedContraGrossTradeAmt4 ==
    { ZeroContraGrossTradeAmt4 }
        \cup { [ZeroContraGrossTradeAmt4 EXCEPT !.mantissa = one] : one \in Sample(8) }
        \cup { [ZeroContraGrossTradeAmt4 EXCEPT !.exponent = one] : one \in Sample(1) }

(***************************************************************************)
(* Contra Calculated Ccy Last Qty: 9 bytes                                 *)
(***************************************************************************)

ContraCalculatedCcyLastQty4 ==
    [ mantissa : Sample(8),
      exponent : Sample(1) ]

EncodeContraCalculatedCcyLastQty4(message) ==
    message.mantissa
        \o message.exponent

DecodeContraCalculatedCcyLastQty4(bytes) ==
    LET mantissa == ReadBytes(bytes, 8) IN IF ~mantissa.ok THEN Fail ELSE
    LET exponent == ReadBytes(mantissa.rest, 1) IN IF ~exponent.ok THEN Fail ELSE
    Ok([ mantissa |-> mantissa.value,
         exponent |-> exponent.value ], exponent.rest)

ZeroContraCalculatedCcyLastQty4 ==
    [ mantissa |-> [i \in 1 .. 8 |-> 0],
      exponent |-> [i \in 1 .. 1 |-> 0] ]

(* Contra Calculated Ccy Last Qty at zero, then each field in turn at the values it is checked at *)
CheckedContraCalculatedCcyLastQty4 ==
    { ZeroContraCalculatedCcyLastQty4 }
        \cup { [ZeroContraCalculatedCcyLastQty4 EXCEPT !.mantissa = one] : one \in Sample(8) }
        \cup { [ZeroContraCalculatedCcyLastQty4 EXCEPT !.exponent = one] : one \in Sample(1) }

(***************************************************************************)
(* Spread Leg Trade Events Group: 45 bytes                                 *)
(***************************************************************************)

SpreadLegTradeEventsGroup ==
    [ orderEventPx               : Sample(8),
      orderEventText             : Sample(5),
      orderEventExecId           : Sample(4),
      orderEventQty              : Sample(4),
      tradeAddendum              : Sample(1),
      orderEventReason           : Sample(1),
      originalOrderEventExecId   : Sample(4),
      contraGrossTradeAmt        : ContraGrossTradeAmt4,
      contraCalculatedCcyLastQty : ContraCalculatedCcyLastQty4 ]

EncodeSpreadLegTradeEventsGroup(message) ==
    message.orderEventPx
        \o message.orderEventText
        \o message.orderEventExecId
        \o message.orderEventQty
        \o message.tradeAddendum
        \o message.orderEventReason
        \o message.originalOrderEventExecId
        \o EncodeContraGrossTradeAmt4(message.contraGrossTradeAmt)
        \o EncodeContraCalculatedCcyLastQty4(message.contraCalculatedCcyLastQty)

DecodeSpreadLegTradeEventsGroup(bytes) ==
    LET orderEventPx == ReadBytes(bytes, 8) IN IF ~orderEventPx.ok THEN Fail ELSE
    LET orderEventText == ReadBytes(orderEventPx.rest, 5) IN IF ~orderEventText.ok THEN Fail ELSE
    LET orderEventExecId == ReadBytes(orderEventText.rest, 4) IN IF ~orderEventExecId.ok THEN Fail ELSE
    LET orderEventQty == ReadBytes(orderEventExecId.rest, 4) IN IF ~orderEventQty.ok THEN Fail ELSE
    LET tradeAddendum == ReadBytes(orderEventQty.rest, 1) IN IF ~tradeAddendum.ok THEN Fail ELSE
    LET orderEventReason == ReadBytes(tradeAddendum.rest, 1) IN IF ~orderEventReason.ok THEN Fail ELSE
    LET originalOrderEventExecId == ReadBytes(orderEventReason.rest, 4) IN IF ~originalOrderEventExecId.ok THEN Fail ELSE
    LET contraGrossTradeAmt == DecodeContraGrossTradeAmt4(originalOrderEventExecId.rest) IN IF ~contraGrossTradeAmt.ok THEN Fail ELSE
    LET contraCalculatedCcyLastQty == DecodeContraCalculatedCcyLastQty4(contraGrossTradeAmt.rest) IN IF ~contraCalculatedCcyLastQty.ok THEN Fail ELSE
    Ok([ orderEventPx               |-> orderEventPx.value,
         orderEventText             |-> orderEventText.value,
         orderEventExecId           |-> orderEventExecId.value,
         orderEventQty              |-> orderEventQty.value,
         tradeAddendum              |-> tradeAddendum.value,
         orderEventReason           |-> orderEventReason.value,
         originalOrderEventExecId   |-> originalOrderEventExecId.value,
         contraGrossTradeAmt        |-> contraGrossTradeAmt.value,
         contraCalculatedCcyLastQty |-> contraCalculatedCcyLastQty.value ], contraCalculatedCcyLastQty.rest)

ZeroSpreadLegTradeEventsGroup ==
    [ orderEventPx               |-> [i \in 1 .. 8 |-> 0],
      orderEventText             |-> [i \in 1 .. 5 |-> 0],
      orderEventExecId           |-> [i \in 1 .. 4 |-> 0],
      orderEventQty              |-> [i \in 1 .. 4 |-> 0],
      tradeAddendum              |-> [i \in 1 .. 1 |-> 0],
      orderEventReason           |-> [i \in 1 .. 1 |-> 0],
      originalOrderEventExecId   |-> [i \in 1 .. 4 |-> 0],
      contraGrossTradeAmt        |-> ZeroContraGrossTradeAmt4,
      contraCalculatedCcyLastQty |-> ZeroContraCalculatedCcyLastQty4 ]

(* Spread Leg Trade Events Group at zero, then each field in turn at the values it is checked at *)
CheckedSpreadLegTradeEventsGroup ==
    { ZeroSpreadLegTradeEventsGroup }
        \cup { [ZeroSpreadLegTradeEventsGroup EXCEPT !.orderEventPx = one] : one \in Sample(8) }
        \cup { [ZeroSpreadLegTradeEventsGroup EXCEPT !.orderEventText = one] : one \in Sample(5) }
        \cup { [ZeroSpreadLegTradeEventsGroup EXCEPT !.orderEventExecId = one] : one \in Sample(4) }
        \cup { [ZeroSpreadLegTradeEventsGroup EXCEPT !.orderEventQty = one] : one \in Sample(4) }
        \cup { [ZeroSpreadLegTradeEventsGroup EXCEPT !.tradeAddendum = one] : one \in Sample(1) }
        \cup { [ZeroSpreadLegTradeEventsGroup EXCEPT !.orderEventReason = one] : one \in Sample(1) }
        \cup { [ZeroSpreadLegTradeEventsGroup EXCEPT !.originalOrderEventExecId = one] : one \in Sample(4) }
        \cup { [ZeroSpreadLegTradeEventsGroup EXCEPT !.contraGrossTradeAmt = one] : one \in CheckedContraGrossTradeAmt4 }
        \cup { [ZeroSpreadLegTradeEventsGroup EXCEPT !.contraCalculatedCcyLastQty = one] : one \in CheckedContraCalculatedCcyLastQty4 }

(* A run of Spread Leg Trade Events Group, written one after another *)
RECURSIVE EncodeSpreadLegTradeEventsGroupList(_)
EncodeSpreadLegTradeEventsGroupList(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeSpreadLegTradeEventsGroup(Head(messages)) \o EncodeSpreadLegTradeEventsGroupList(Tail(messages))

(* As many Spread Leg Trade Events Group as the field that counts them says *)
RECURSIVE ReadSpreadLegTradeEventsGroupList(_, _)
ReadSpreadLegTradeEventsGroupList(bytes, count) ==
    IF count = 0
    THEN Ok(<< >>, bytes)
    ELSE LET one == DecodeSpreadLegTradeEventsGroup(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadSpreadLegTradeEventsGroupList(one.rest, count - 1)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Spread Leg Trade Events Group of each kind, for the lists that carry them *)
OneSpreadLegTradeEventsGroup == { ZeroSpreadLegTradeEventsGroup }

(***************************************************************************)
(* Spread Leg Trade Events Groups                                          *)
(***************************************************************************)

SpreadLegTradeEventsGroups ==
    [ blockLength               : Sample(2),
      spreadLegTradeEventsGroup : SampleLists(OneSpreadLegTradeEventsGroup) ]

EncodeSpreadLegTradeEventsGroups(message) ==
    message.blockLength
        \o EncodeUIntBE(Len(message.spreadLegTradeEventsGroup), 1)
        \o EncodeSpreadLegTradeEventsGroupList(message.spreadLegTradeEventsGroup)

DecodeSpreadLegTradeEventsGroups(bytes) ==
    LET blockLength == ReadBytes(bytes, 2) IN IF ~blockLength.ok THEN Fail ELSE
    LET numInGroup == ReadUIntBE(blockLength.rest, 1) IN IF ~numInGroup.ok THEN Fail ELSE
    LET spreadLegTradeEventsGroup == ReadSpreadLegTradeEventsGroupList(numInGroup.rest, numInGroup.value) IN IF ~spreadLegTradeEventsGroup.ok THEN Fail ELSE
    Ok([ blockLength               |-> blockLength.value,
         spreadLegTradeEventsGroup |-> spreadLegTradeEventsGroup.value ], spreadLegTradeEventsGroup.rest)

ZeroSpreadLegTradeEventsGroups ==
    [ blockLength               |-> [i \in 1 .. 2 |-> 0],
      spreadLegTradeEventsGroup |-> << >> ]

(* Spread Leg Trade Events Groups at zero, then each field in turn at the values it is checked at *)
CheckedSpreadLegTradeEventsGroups ==
    { ZeroSpreadLegTradeEventsGroups }
        \cup { [ZeroSpreadLegTradeEventsGroups EXCEPT !.blockLength = one] : one \in Sample(2) }
        \cup { [ZeroSpreadLegTradeEventsGroups EXCEPT !.spreadLegTradeEventsGroup = one] : one \in SampleLists(OneSpreadLegTradeEventsGroup) }

(***************************************************************************)
(* Execution Report Trade Addendum Spread Leg                              *)
(***************************************************************************)

ExecutionReportTradeAddendumSpreadLeg ==
    [ seqNum                     : Sample(4),
      uuid                       : Sample(8),
      execId                     : Sample(40),
      senderId                   : Sample(20),
      clordid                    : Sample(20),
      partyDetailsListReqId      : Sample(8),
      lastPx                     : Sample(8),
      orderId                    : Sample(8),
      transactTime               : Sample(8),
      sendingTimeEpoch           : Sample(8),
      secExecId                  : Sample(8),
      origSecondaryExecutionId   : Sample(8),
      location                   : Sample(5),
      securityId                 : Sample(4),
      lastQty                    : Sample(4),
      sideTradeId                : Sample(4),
      origSideTradeId            : Sample(4),
      tradeDate                  : Sample(2),
      ordStatusTrdCxl            : Sample(1),
      execType                   : Sample(1),
      manualOrderIndicator       : Sample(1),
      possRetransFlag            : Sample(1),
      side                       : Sample(1),
      settlDate                  : Sample(2),
      calculatedCcyLastQty       : CalculatedCcyLastQty4,
      grossTradeAmt              : GrossTradeAmt4,
      execRefId                  : Sample(40),
      fillsGroups                : FillsGroups6,
      spreadLegTradeEventsGroups : SpreadLegTradeEventsGroups ]

EncodeExecutionReportTradeAddendumSpreadLeg(message) ==
    message.seqNum
        \o message.uuid
        \o message.execId
        \o message.senderId
        \o message.clordid
        \o message.partyDetailsListReqId
        \o message.lastPx
        \o message.orderId
        \o message.transactTime
        \o message.sendingTimeEpoch
        \o message.secExecId
        \o message.origSecondaryExecutionId
        \o message.location
        \o message.securityId
        \o message.lastQty
        \o message.sideTradeId
        \o message.origSideTradeId
        \o message.tradeDate
        \o message.ordStatusTrdCxl
        \o message.execType
        \o message.manualOrderIndicator
        \o message.possRetransFlag
        \o message.side
        \o message.settlDate
        \o EncodeCalculatedCcyLastQty4(message.calculatedCcyLastQty)
        \o EncodeGrossTradeAmt4(message.grossTradeAmt)
        \o message.execRefId
        \o EncodeFillsGroups6(message.fillsGroups)
        \o EncodeSpreadLegTradeEventsGroups(message.spreadLegTradeEventsGroups)

DecodeExecutionReportTradeAddendumSpreadLeg(bytes) ==
    LET seqNum == ReadBytes(bytes, 4) IN IF ~seqNum.ok THEN Fail ELSE
    LET uuid == ReadBytes(seqNum.rest, 8) IN IF ~uuid.ok THEN Fail ELSE
    LET execId == ReadBytes(uuid.rest, 40) IN IF ~execId.ok THEN Fail ELSE
    LET senderId == ReadBytes(execId.rest, 20) IN IF ~senderId.ok THEN Fail ELSE
    LET clordid == ReadBytes(senderId.rest, 20) IN IF ~clordid.ok THEN Fail ELSE
    LET partyDetailsListReqId == ReadBytes(clordid.rest, 8) IN IF ~partyDetailsListReqId.ok THEN Fail ELSE
    LET lastPx == ReadBytes(partyDetailsListReqId.rest, 8) IN IF ~lastPx.ok THEN Fail ELSE
    LET orderId == ReadBytes(lastPx.rest, 8) IN IF ~orderId.ok THEN Fail ELSE
    LET transactTime == ReadBytes(orderId.rest, 8) IN IF ~transactTime.ok THEN Fail ELSE
    LET sendingTimeEpoch == ReadBytes(transactTime.rest, 8) IN IF ~sendingTimeEpoch.ok THEN Fail ELSE
    LET secExecId == ReadBytes(sendingTimeEpoch.rest, 8) IN IF ~secExecId.ok THEN Fail ELSE
    LET origSecondaryExecutionId == ReadBytes(secExecId.rest, 8) IN IF ~origSecondaryExecutionId.ok THEN Fail ELSE
    LET location == ReadBytes(origSecondaryExecutionId.rest, 5) IN IF ~location.ok THEN Fail ELSE
    LET securityId == ReadBytes(location.rest, 4) IN IF ~securityId.ok THEN Fail ELSE
    LET lastQty == ReadBytes(securityId.rest, 4) IN IF ~lastQty.ok THEN Fail ELSE
    LET sideTradeId == ReadBytes(lastQty.rest, 4) IN IF ~sideTradeId.ok THEN Fail ELSE
    LET origSideTradeId == ReadBytes(sideTradeId.rest, 4) IN IF ~origSideTradeId.ok THEN Fail ELSE
    LET tradeDate == ReadBytes(origSideTradeId.rest, 2) IN IF ~tradeDate.ok THEN Fail ELSE
    LET ordStatusTrdCxl == ReadBytes(tradeDate.rest, 1) IN IF ~ordStatusTrdCxl.ok THEN Fail ELSE
    LET execType == ReadBytes(ordStatusTrdCxl.rest, 1) IN IF ~execType.ok THEN Fail ELSE
    LET manualOrderIndicator == ReadBytes(execType.rest, 1) IN IF ~manualOrderIndicator.ok THEN Fail ELSE
    LET possRetransFlag == ReadBytes(manualOrderIndicator.rest, 1) IN IF ~possRetransFlag.ok THEN Fail ELSE
    LET side == ReadBytes(possRetransFlag.rest, 1) IN IF ~side.ok THEN Fail ELSE
    LET settlDate == ReadBytes(side.rest, 2) IN IF ~settlDate.ok THEN Fail ELSE
    LET calculatedCcyLastQty == DecodeCalculatedCcyLastQty4(settlDate.rest) IN IF ~calculatedCcyLastQty.ok THEN Fail ELSE
    LET grossTradeAmt == DecodeGrossTradeAmt4(calculatedCcyLastQty.rest) IN IF ~grossTradeAmt.ok THEN Fail ELSE
    LET execRefId == ReadBytes(grossTradeAmt.rest, 40) IN IF ~execRefId.ok THEN Fail ELSE
    LET fillsGroups == DecodeFillsGroups6(execRefId.rest) IN IF ~fillsGroups.ok THEN Fail ELSE
    LET spreadLegTradeEventsGroups == DecodeSpreadLegTradeEventsGroups(fillsGroups.rest) IN IF ~spreadLegTradeEventsGroups.ok THEN Fail ELSE
    Ok([ seqNum                     |-> seqNum.value,
         uuid                       |-> uuid.value,
         execId                     |-> execId.value,
         senderId                   |-> senderId.value,
         clordid                    |-> clordid.value,
         partyDetailsListReqId      |-> partyDetailsListReqId.value,
         lastPx                     |-> lastPx.value,
         orderId                    |-> orderId.value,
         transactTime               |-> transactTime.value,
         sendingTimeEpoch           |-> sendingTimeEpoch.value,
         secExecId                  |-> secExecId.value,
         origSecondaryExecutionId   |-> origSecondaryExecutionId.value,
         location                   |-> location.value,
         securityId                 |-> securityId.value,
         lastQty                    |-> lastQty.value,
         sideTradeId                |-> sideTradeId.value,
         origSideTradeId            |-> origSideTradeId.value,
         tradeDate                  |-> tradeDate.value,
         ordStatusTrdCxl            |-> ordStatusTrdCxl.value,
         execType                   |-> execType.value,
         manualOrderIndicator       |-> manualOrderIndicator.value,
         possRetransFlag            |-> possRetransFlag.value,
         side                       |-> side.value,
         settlDate                  |-> settlDate.value,
         calculatedCcyLastQty       |-> calculatedCcyLastQty.value,
         grossTradeAmt              |-> grossTradeAmt.value,
         execRefId                  |-> execRefId.value,
         fillsGroups                |-> fillsGroups.value,
         spreadLegTradeEventsGroups |-> spreadLegTradeEventsGroups.value ], spreadLegTradeEventsGroups.rest)

ZeroExecutionReportTradeAddendumSpreadLeg ==
    [ seqNum                     |-> [i \in 1 .. 4 |-> 0],
      uuid                       |-> [i \in 1 .. 8 |-> 0],
      execId                     |-> [i \in 1 .. 40 |-> 0],
      senderId                   |-> [i \in 1 .. 20 |-> 0],
      clordid                    |-> [i \in 1 .. 20 |-> 0],
      partyDetailsListReqId      |-> [i \in 1 .. 8 |-> 0],
      lastPx                     |-> [i \in 1 .. 8 |-> 0],
      orderId                    |-> [i \in 1 .. 8 |-> 0],
      transactTime               |-> [i \in 1 .. 8 |-> 0],
      sendingTimeEpoch           |-> [i \in 1 .. 8 |-> 0],
      secExecId                  |-> [i \in 1 .. 8 |-> 0],
      origSecondaryExecutionId   |-> [i \in 1 .. 8 |-> 0],
      location                   |-> [i \in 1 .. 5 |-> 0],
      securityId                 |-> [i \in 1 .. 4 |-> 0],
      lastQty                    |-> [i \in 1 .. 4 |-> 0],
      sideTradeId                |-> [i \in 1 .. 4 |-> 0],
      origSideTradeId            |-> [i \in 1 .. 4 |-> 0],
      tradeDate                  |-> [i \in 1 .. 2 |-> 0],
      ordStatusTrdCxl            |-> [i \in 1 .. 1 |-> 0],
      execType                   |-> [i \in 1 .. 1 |-> 0],
      manualOrderIndicator       |-> [i \in 1 .. 1 |-> 0],
      possRetransFlag            |-> [i \in 1 .. 1 |-> 0],
      side                       |-> [i \in 1 .. 1 |-> 0],
      settlDate                  |-> [i \in 1 .. 2 |-> 0],
      calculatedCcyLastQty       |-> ZeroCalculatedCcyLastQty4,
      grossTradeAmt              |-> ZeroGrossTradeAmt4,
      execRefId                  |-> [i \in 1 .. 40 |-> 0],
      fillsGroups                |-> ZeroFillsGroups6,
      spreadLegTradeEventsGroups |-> ZeroSpreadLegTradeEventsGroups ]

(* Execution Report Trade Addendum Spread Leg at zero, then each field in turn at the values it is checked at *)
CheckedExecutionReportTradeAddendumSpreadLeg ==
    { ZeroExecutionReportTradeAddendumSpreadLeg }
        \cup { [ZeroExecutionReportTradeAddendumSpreadLeg EXCEPT !.seqNum = one] : one \in Sample(4) }
        \cup { [ZeroExecutionReportTradeAddendumSpreadLeg EXCEPT !.uuid = one] : one \in Sample(8) }
        \cup { [ZeroExecutionReportTradeAddendumSpreadLeg EXCEPT !.execId = one] : one \in Sample(40) }
        \cup { [ZeroExecutionReportTradeAddendumSpreadLeg EXCEPT !.senderId = one] : one \in Sample(20) }
        \cup { [ZeroExecutionReportTradeAddendumSpreadLeg EXCEPT !.clordid = one] : one \in Sample(20) }
        \cup { [ZeroExecutionReportTradeAddendumSpreadLeg EXCEPT !.partyDetailsListReqId = one] : one \in Sample(8) }
        \cup { [ZeroExecutionReportTradeAddendumSpreadLeg EXCEPT !.lastPx = one] : one \in Sample(8) }
        \cup { [ZeroExecutionReportTradeAddendumSpreadLeg EXCEPT !.orderId = one] : one \in Sample(8) }
        \cup { [ZeroExecutionReportTradeAddendumSpreadLeg EXCEPT !.transactTime = one] : one \in Sample(8) }
        \cup { [ZeroExecutionReportTradeAddendumSpreadLeg EXCEPT !.sendingTimeEpoch = one] : one \in Sample(8) }
        \cup { [ZeroExecutionReportTradeAddendumSpreadLeg EXCEPT !.secExecId = one] : one \in Sample(8) }
        \cup { [ZeroExecutionReportTradeAddendumSpreadLeg EXCEPT !.origSecondaryExecutionId = one] : one \in Sample(8) }
        \cup { [ZeroExecutionReportTradeAddendumSpreadLeg EXCEPT !.location = one] : one \in Sample(5) }
        \cup { [ZeroExecutionReportTradeAddendumSpreadLeg EXCEPT !.securityId = one] : one \in Sample(4) }
        \cup { [ZeroExecutionReportTradeAddendumSpreadLeg EXCEPT !.lastQty = one] : one \in Sample(4) }
        \cup { [ZeroExecutionReportTradeAddendumSpreadLeg EXCEPT !.sideTradeId = one] : one \in Sample(4) }
        \cup { [ZeroExecutionReportTradeAddendumSpreadLeg EXCEPT !.origSideTradeId = one] : one \in Sample(4) }
        \cup { [ZeroExecutionReportTradeAddendumSpreadLeg EXCEPT !.tradeDate = one] : one \in Sample(2) }
        \cup { [ZeroExecutionReportTradeAddendumSpreadLeg EXCEPT !.ordStatusTrdCxl = one] : one \in Sample(1) }
        \cup { [ZeroExecutionReportTradeAddendumSpreadLeg EXCEPT !.execType = one] : one \in Sample(1) }
        \cup { [ZeroExecutionReportTradeAddendumSpreadLeg EXCEPT !.manualOrderIndicator = one] : one \in Sample(1) }
        \cup { [ZeroExecutionReportTradeAddendumSpreadLeg EXCEPT !.possRetransFlag = one] : one \in Sample(1) }
        \cup { [ZeroExecutionReportTradeAddendumSpreadLeg EXCEPT !.side = one] : one \in Sample(1) }
        \cup { [ZeroExecutionReportTradeAddendumSpreadLeg EXCEPT !.settlDate = one] : one \in Sample(2) }
        \cup { [ZeroExecutionReportTradeAddendumSpreadLeg EXCEPT !.calculatedCcyLastQty = one] : one \in CheckedCalculatedCcyLastQty4 }
        \cup { [ZeroExecutionReportTradeAddendumSpreadLeg EXCEPT !.grossTradeAmt = one] : one \in CheckedGrossTradeAmt4 }
        \cup { [ZeroExecutionReportTradeAddendumSpreadLeg EXCEPT !.execRefId = one] : one \in Sample(40) }
        \cup { [ZeroExecutionReportTradeAddendumSpreadLeg EXCEPT !.fillsGroups = one] : one \in CheckedFillsGroups6 }
        \cup { [ZeroExecutionReportTradeAddendumSpreadLeg EXCEPT !.spreadLegTradeEventsGroups = one] : one \in CheckedSpreadLegTradeEventsGroups }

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
(* Leg Option Delta: 5 bytes                                               *)
(***************************************************************************)

LegOptionDelta ==
    [ mantissa32 : Sample(4),
      exponent   : Sample(1) ]

EncodeLegOptionDelta(message) ==
    message.mantissa32
        \o message.exponent

DecodeLegOptionDelta(bytes) ==
    LET mantissa32 == ReadBytes(bytes, 4) IN IF ~mantissa32.ok THEN Fail ELSE
    LET exponent == ReadBytes(mantissa32.rest, 1) IN IF ~exponent.ok THEN Fail ELSE
    Ok([ mantissa32 |-> mantissa32.value,
         exponent   |-> exponent.value ], exponent.rest)

ZeroLegOptionDelta ==
    [ mantissa32 |-> [i \in 1 .. 4 |-> 0],
      exponent   |-> [i \in 1 .. 1 |-> 0] ]

(* Leg Option Delta at zero, then each field in turn at the values it is checked at *)
CheckedLegOptionDelta ==
    { ZeroLegOptionDelta }
        \cup { [ZeroLegOptionDelta EXCEPT !.mantissa32 = one] : one \in Sample(4) }
        \cup { [ZeroLegOptionDelta EXCEPT !.exponent = one] : one \in Sample(1) }

(***************************************************************************)
(* Response Legs Group: 19 bytes                                           *)
(***************************************************************************)

ResponseLegsGroup ==
    [ legPrice       : Sample(8),
      legOptionDelta : LegOptionDelta,
      legSecurityId  : Sample(4),
      legSide        : Sample(1),
      legRatioQty    : Sample(1) ]

EncodeResponseLegsGroup(message) ==
    message.legPrice
        \o EncodeLegOptionDelta(message.legOptionDelta)
        \o message.legSecurityId
        \o message.legSide
        \o message.legRatioQty

DecodeResponseLegsGroup(bytes) ==
    LET legPrice == ReadBytes(bytes, 8) IN IF ~legPrice.ok THEN Fail ELSE
    LET legOptionDelta == DecodeLegOptionDelta(legPrice.rest) IN IF ~legOptionDelta.ok THEN Fail ELSE
    LET legSecurityId == ReadBytes(legOptionDelta.rest, 4) IN IF ~legSecurityId.ok THEN Fail ELSE
    LET legSide == ReadBytes(legSecurityId.rest, 1) IN IF ~legSide.ok THEN Fail ELSE
    LET legRatioQty == ReadBytes(legSide.rest, 1) IN IF ~legRatioQty.ok THEN Fail ELSE
    Ok([ legPrice       |-> legPrice.value,
         legOptionDelta |-> legOptionDelta.value,
         legSecurityId  |-> legSecurityId.value,
         legSide        |-> legSide.value,
         legRatioQty    |-> legRatioQty.value ], legRatioQty.rest)

ZeroResponseLegsGroup ==
    [ legPrice       |-> [i \in 1 .. 8 |-> 0],
      legOptionDelta |-> ZeroLegOptionDelta,
      legSecurityId  |-> [i \in 1 .. 4 |-> 0],
      legSide        |-> [i \in 1 .. 1 |-> 0],
      legRatioQty    |-> [i \in 1 .. 1 |-> 0] ]

(* Response Legs Group at zero, then each field in turn at the values it is checked at *)
CheckedResponseLegsGroup ==
    { ZeroResponseLegsGroup }
        \cup { [ZeroResponseLegsGroup EXCEPT !.legPrice = one] : one \in Sample(8) }
        \cup { [ZeroResponseLegsGroup EXCEPT !.legOptionDelta = one] : one \in CheckedLegOptionDelta }
        \cup { [ZeroResponseLegsGroup EXCEPT !.legSecurityId = one] : one \in Sample(4) }
        \cup { [ZeroResponseLegsGroup EXCEPT !.legSide = one] : one \in Sample(1) }
        \cup { [ZeroResponseLegsGroup EXCEPT !.legRatioQty = one] : one \in Sample(1) }

(* A run of Response Legs Group, written one after another *)
RECURSIVE EncodeResponseLegsGroupList(_)
EncodeResponseLegsGroupList(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeResponseLegsGroup(Head(messages)) \o EncodeResponseLegsGroupList(Tail(messages))

(* As many Response Legs Group as the field that counts them says *)
RECURSIVE ReadResponseLegsGroupList(_, _)
ReadResponseLegsGroupList(bytes, count) ==
    IF count = 0
    THEN Ok(<< >>, bytes)
    ELSE LET one == DecodeResponseLegsGroup(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadResponseLegsGroupList(one.rest, count - 1)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Response Legs Group of each kind, for the lists that carry them *)
OneResponseLegsGroup == { ZeroResponseLegsGroup }

(***************************************************************************)
(* Response Legs Groups                                                    *)
(***************************************************************************)

ResponseLegsGroups ==
    [ blockLength       : Sample(2),
      responseLegsGroup : SampleLists(OneResponseLegsGroup) ]

EncodeResponseLegsGroups(message) ==
    message.blockLength
        \o EncodeUIntBE(Len(message.responseLegsGroup), 1)
        \o EncodeResponseLegsGroupList(message.responseLegsGroup)

DecodeResponseLegsGroups(bytes) ==
    LET blockLength == ReadBytes(bytes, 2) IN IF ~blockLength.ok THEN Fail ELSE
    LET numInGroup == ReadUIntBE(blockLength.rest, 1) IN IF ~numInGroup.ok THEN Fail ELSE
    LET responseLegsGroup == ReadResponseLegsGroupList(numInGroup.rest, numInGroup.value) IN IF ~responseLegsGroup.ok THEN Fail ELSE
    Ok([ blockLength       |-> blockLength.value,
         responseLegsGroup |-> responseLegsGroup.value ], responseLegsGroup.rest)

ZeroResponseLegsGroups ==
    [ blockLength       |-> [i \in 1 .. 2 |-> 0],
      responseLegsGroup |-> << >> ]

(* Response Legs Groups at zero, then each field in turn at the values it is checked at *)
CheckedResponseLegsGroups ==
    { ZeroResponseLegsGroups }
        \cup { [ZeroResponseLegsGroups EXCEPT !.blockLength = one] : one \in Sample(2) }
        \cup { [ZeroResponseLegsGroups EXCEPT !.responseLegsGroup = one] : one \in SampleLists(OneResponseLegsGroup) }

(***************************************************************************)
(* Broken Dates Response Group: 16 bytes                                   *)
(***************************************************************************)

BrokenDatesResponseGroup ==
    [ brokenDateGuid       : Sample(8),
      brokenDateSecurityId : Sample(4),
      brokenDateStart      : Sample(2),
      brokenDateEnd        : Sample(2) ]

EncodeBrokenDatesResponseGroup(message) ==
    message.brokenDateGuid
        \o message.brokenDateSecurityId
        \o message.brokenDateStart
        \o message.brokenDateEnd

DecodeBrokenDatesResponseGroup(bytes) ==
    LET brokenDateGuid == ReadBytes(bytes, 8) IN IF ~brokenDateGuid.ok THEN Fail ELSE
    LET brokenDateSecurityId == ReadBytes(brokenDateGuid.rest, 4) IN IF ~brokenDateSecurityId.ok THEN Fail ELSE
    LET brokenDateStart == ReadBytes(brokenDateSecurityId.rest, 2) IN IF ~brokenDateStart.ok THEN Fail ELSE
    LET brokenDateEnd == ReadBytes(brokenDateStart.rest, 2) IN IF ~brokenDateEnd.ok THEN Fail ELSE
    Ok([ brokenDateGuid       |-> brokenDateGuid.value,
         brokenDateSecurityId |-> brokenDateSecurityId.value,
         brokenDateStart      |-> brokenDateStart.value,
         brokenDateEnd        |-> brokenDateEnd.value ], brokenDateEnd.rest)

ZeroBrokenDatesResponseGroup ==
    [ brokenDateGuid       |-> [i \in 1 .. 8 |-> 0],
      brokenDateSecurityId |-> [i \in 1 .. 4 |-> 0],
      brokenDateStart      |-> [i \in 1 .. 2 |-> 0],
      brokenDateEnd        |-> [i \in 1 .. 2 |-> 0] ]

(* Broken Dates Response Group at zero, then each field in turn at the values it is checked at *)
CheckedBrokenDatesResponseGroup ==
    { ZeroBrokenDatesResponseGroup }
        \cup { [ZeroBrokenDatesResponseGroup EXCEPT !.brokenDateGuid = one] : one \in Sample(8) }
        \cup { [ZeroBrokenDatesResponseGroup EXCEPT !.brokenDateSecurityId = one] : one \in Sample(4) }
        \cup { [ZeroBrokenDatesResponseGroup EXCEPT !.brokenDateStart = one] : one \in Sample(2) }
        \cup { [ZeroBrokenDatesResponseGroup EXCEPT !.brokenDateEnd = one] : one \in Sample(2) }

(* A run of Broken Dates Response Group, written one after another *)
RECURSIVE EncodeBrokenDatesResponseGroupList(_)
EncodeBrokenDatesResponseGroupList(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeBrokenDatesResponseGroup(Head(messages)) \o EncodeBrokenDatesResponseGroupList(Tail(messages))

(* As many Broken Dates Response Group as the field that counts them says *)
RECURSIVE ReadBrokenDatesResponseGroupList(_, _)
ReadBrokenDatesResponseGroupList(bytes, count) ==
    IF count = 0
    THEN Ok(<< >>, bytes)
    ELSE LET one == DecodeBrokenDatesResponseGroup(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadBrokenDatesResponseGroupList(one.rest, count - 1)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Broken Dates Response Group of each kind, for the lists that carry them *)
OneBrokenDatesResponseGroup == { ZeroBrokenDatesResponseGroup }

(***************************************************************************)
(* Broken Dates Response Groups                                            *)
(***************************************************************************)

BrokenDatesResponseGroups ==
    [ blockLength              : Sample(2),
      brokenDatesResponseGroup : SampleLists(OneBrokenDatesResponseGroup) ]

EncodeBrokenDatesResponseGroups(message) ==
    message.blockLength
        \o EncodeUIntBE(Len(message.brokenDatesResponseGroup), 1)
        \o EncodeBrokenDatesResponseGroupList(message.brokenDatesResponseGroup)

DecodeBrokenDatesResponseGroups(bytes) ==
    LET blockLength == ReadBytes(bytes, 2) IN IF ~blockLength.ok THEN Fail ELSE
    LET numInGroup == ReadUIntBE(blockLength.rest, 1) IN IF ~numInGroup.ok THEN Fail ELSE
    LET brokenDatesResponseGroup == ReadBrokenDatesResponseGroupList(numInGroup.rest, numInGroup.value) IN IF ~brokenDatesResponseGroup.ok THEN Fail ELSE
    Ok([ blockLength              |-> blockLength.value,
         brokenDatesResponseGroup |-> brokenDatesResponseGroup.value ], brokenDatesResponseGroup.rest)

ZeroBrokenDatesResponseGroups ==
    [ blockLength              |-> [i \in 1 .. 2 |-> 0],
      brokenDatesResponseGroup |-> << >> ]

(* Broken Dates Response Groups at zero, then each field in turn at the values it is checked at *)
CheckedBrokenDatesResponseGroups ==
    { ZeroBrokenDatesResponseGroups }
        \cup { [ZeroBrokenDatesResponseGroups EXCEPT !.blockLength = one] : one \in Sample(2) }
        \cup { [ZeroBrokenDatesResponseGroups EXCEPT !.brokenDatesResponseGroup = one] : one \in SampleLists(OneBrokenDatesResponseGroup) }

(***************************************************************************)
(* Security Definition Response                                            *)
(***************************************************************************)

SecurityDefinitionResponse ==
    [ seqNum                      : Sample(4),
      uuid                        : Sample(8),
      text                        : Sample(256),
      financialInstrumentFullName : Sample(35),
      senderId                    : Sample(20),
      symbol                      : Sample(20),
      partyDetailsListReqId       : Sample(8),
      securityReqId               : Sample(8),
      securityResponseId          : Sample(8),
      sendingTimeEpoch            : Sample(8),
      securityGroup               : Sample(6),
      securityType                : Sample(6),
      location                    : Sample(5),
      securityIdOptional          : Sample(4),
      currency                    : Sample(3),
      maturityMonthYear           : MaturityMonthYear,
      delayDuration               : Sample(2),
      startDate                   : Sample(2),
      endDate                     : Sample(2),
      maxNoOfSubstitutions        : Sample(1),
      sourceRepoId                : Sample(4),
      terminationType             : Sample(8),
      securityResponseType        : Sample(1),
      expirationCycle             : Sample(1),
      manualOrderIndicator        : Sample(1),
      splitMsg                    : Sample(1),
      autoQuoteRequest            : Sample(1),
      possRetransFlag             : Sample(1),
      brokenDateTermType          : Sample(1),
      responseLegsGroups          : ResponseLegsGroups,
      brokenDatesResponseGroups   : BrokenDatesResponseGroups ]

EncodeSecurityDefinitionResponse(message) ==
    message.seqNum
        \o message.uuid
        \o message.text
        \o message.financialInstrumentFullName
        \o message.senderId
        \o message.symbol
        \o message.partyDetailsListReqId
        \o message.securityReqId
        \o message.securityResponseId
        \o message.sendingTimeEpoch
        \o message.securityGroup
        \o message.securityType
        \o message.location
        \o message.securityIdOptional
        \o message.currency
        \o EncodeMaturityMonthYear(message.maturityMonthYear)
        \o message.delayDuration
        \o message.startDate
        \o message.endDate
        \o message.maxNoOfSubstitutions
        \o message.sourceRepoId
        \o message.terminationType
        \o message.securityResponseType
        \o message.expirationCycle
        \o message.manualOrderIndicator
        \o message.splitMsg
        \o message.autoQuoteRequest
        \o message.possRetransFlag
        \o message.brokenDateTermType
        \o EncodeResponseLegsGroups(message.responseLegsGroups)
        \o EncodeBrokenDatesResponseGroups(message.brokenDatesResponseGroups)

DecodeSecurityDefinitionResponse(bytes) ==
    LET seqNum == ReadBytes(bytes, 4) IN IF ~seqNum.ok THEN Fail ELSE
    LET uuid == ReadBytes(seqNum.rest, 8) IN IF ~uuid.ok THEN Fail ELSE
    LET text == ReadBytes(uuid.rest, 256) IN IF ~text.ok THEN Fail ELSE
    LET financialInstrumentFullName == ReadBytes(text.rest, 35) IN IF ~financialInstrumentFullName.ok THEN Fail ELSE
    LET senderId == ReadBytes(financialInstrumentFullName.rest, 20) IN IF ~senderId.ok THEN Fail ELSE
    LET symbol == ReadBytes(senderId.rest, 20) IN IF ~symbol.ok THEN Fail ELSE
    LET partyDetailsListReqId == ReadBytes(symbol.rest, 8) IN IF ~partyDetailsListReqId.ok THEN Fail ELSE
    LET securityReqId == ReadBytes(partyDetailsListReqId.rest, 8) IN IF ~securityReqId.ok THEN Fail ELSE
    LET securityResponseId == ReadBytes(securityReqId.rest, 8) IN IF ~securityResponseId.ok THEN Fail ELSE
    LET sendingTimeEpoch == ReadBytes(securityResponseId.rest, 8) IN IF ~sendingTimeEpoch.ok THEN Fail ELSE
    LET securityGroup == ReadBytes(sendingTimeEpoch.rest, 6) IN IF ~securityGroup.ok THEN Fail ELSE
    LET securityType == ReadBytes(securityGroup.rest, 6) IN IF ~securityType.ok THEN Fail ELSE
    LET location == ReadBytes(securityType.rest, 5) IN IF ~location.ok THEN Fail ELSE
    LET securityIdOptional == ReadBytes(location.rest, 4) IN IF ~securityIdOptional.ok THEN Fail ELSE
    LET currency == ReadBytes(securityIdOptional.rest, 3) IN IF ~currency.ok THEN Fail ELSE
    LET maturityMonthYear == DecodeMaturityMonthYear(currency.rest) IN IF ~maturityMonthYear.ok THEN Fail ELSE
    LET delayDuration == ReadBytes(maturityMonthYear.rest, 2) IN IF ~delayDuration.ok THEN Fail ELSE
    LET startDate == ReadBytes(delayDuration.rest, 2) IN IF ~startDate.ok THEN Fail ELSE
    LET endDate == ReadBytes(startDate.rest, 2) IN IF ~endDate.ok THEN Fail ELSE
    LET maxNoOfSubstitutions == ReadBytes(endDate.rest, 1) IN IF ~maxNoOfSubstitutions.ok THEN Fail ELSE
    LET sourceRepoId == ReadBytes(maxNoOfSubstitutions.rest, 4) IN IF ~sourceRepoId.ok THEN Fail ELSE
    LET terminationType == ReadBytes(sourceRepoId.rest, 8) IN IF ~terminationType.ok THEN Fail ELSE
    LET securityResponseType == ReadBytes(terminationType.rest, 1) IN IF ~securityResponseType.ok THEN Fail ELSE
    LET expirationCycle == ReadBytes(securityResponseType.rest, 1) IN IF ~expirationCycle.ok THEN Fail ELSE
    LET manualOrderIndicator == ReadBytes(expirationCycle.rest, 1) IN IF ~manualOrderIndicator.ok THEN Fail ELSE
    LET splitMsg == ReadBytes(manualOrderIndicator.rest, 1) IN IF ~splitMsg.ok THEN Fail ELSE
    LET autoQuoteRequest == ReadBytes(splitMsg.rest, 1) IN IF ~autoQuoteRequest.ok THEN Fail ELSE
    LET possRetransFlag == ReadBytes(autoQuoteRequest.rest, 1) IN IF ~possRetransFlag.ok THEN Fail ELSE
    LET brokenDateTermType == ReadBytes(possRetransFlag.rest, 1) IN IF ~brokenDateTermType.ok THEN Fail ELSE
    LET responseLegsGroups == DecodeResponseLegsGroups(brokenDateTermType.rest) IN IF ~responseLegsGroups.ok THEN Fail ELSE
    LET brokenDatesResponseGroups == DecodeBrokenDatesResponseGroups(responseLegsGroups.rest) IN IF ~brokenDatesResponseGroups.ok THEN Fail ELSE
    Ok([ seqNum                      |-> seqNum.value,
         uuid                        |-> uuid.value,
         text                        |-> text.value,
         financialInstrumentFullName |-> financialInstrumentFullName.value,
         senderId                    |-> senderId.value,
         symbol                      |-> symbol.value,
         partyDetailsListReqId       |-> partyDetailsListReqId.value,
         securityReqId               |-> securityReqId.value,
         securityResponseId          |-> securityResponseId.value,
         sendingTimeEpoch            |-> sendingTimeEpoch.value,
         securityGroup               |-> securityGroup.value,
         securityType                |-> securityType.value,
         location                    |-> location.value,
         securityIdOptional          |-> securityIdOptional.value,
         currency                    |-> currency.value,
         maturityMonthYear           |-> maturityMonthYear.value,
         delayDuration               |-> delayDuration.value,
         startDate                   |-> startDate.value,
         endDate                     |-> endDate.value,
         maxNoOfSubstitutions        |-> maxNoOfSubstitutions.value,
         sourceRepoId                |-> sourceRepoId.value,
         terminationType             |-> terminationType.value,
         securityResponseType        |-> securityResponseType.value,
         expirationCycle             |-> expirationCycle.value,
         manualOrderIndicator        |-> manualOrderIndicator.value,
         splitMsg                    |-> splitMsg.value,
         autoQuoteRequest            |-> autoQuoteRequest.value,
         possRetransFlag             |-> possRetransFlag.value,
         brokenDateTermType          |-> brokenDateTermType.value,
         responseLegsGroups          |-> responseLegsGroups.value,
         brokenDatesResponseGroups   |-> brokenDatesResponseGroups.value ], brokenDatesResponseGroups.rest)

ZeroSecurityDefinitionResponse ==
    [ seqNum                      |-> [i \in 1 .. 4 |-> 0],
      uuid                        |-> [i \in 1 .. 8 |-> 0],
      text                        |-> [i \in 1 .. 256 |-> 0],
      financialInstrumentFullName |-> [i \in 1 .. 35 |-> 0],
      senderId                    |-> [i \in 1 .. 20 |-> 0],
      symbol                      |-> [i \in 1 .. 20 |-> 0],
      partyDetailsListReqId       |-> [i \in 1 .. 8 |-> 0],
      securityReqId               |-> [i \in 1 .. 8 |-> 0],
      securityResponseId          |-> [i \in 1 .. 8 |-> 0],
      sendingTimeEpoch            |-> [i \in 1 .. 8 |-> 0],
      securityGroup               |-> [i \in 1 .. 6 |-> 0],
      securityType                |-> [i \in 1 .. 6 |-> 0],
      location                    |-> [i \in 1 .. 5 |-> 0],
      securityIdOptional          |-> [i \in 1 .. 4 |-> 0],
      currency                    |-> [i \in 1 .. 3 |-> 0],
      maturityMonthYear           |-> ZeroMaturityMonthYear,
      delayDuration               |-> [i \in 1 .. 2 |-> 0],
      startDate                   |-> [i \in 1 .. 2 |-> 0],
      endDate                     |-> [i \in 1 .. 2 |-> 0],
      maxNoOfSubstitutions        |-> [i \in 1 .. 1 |-> 0],
      sourceRepoId                |-> [i \in 1 .. 4 |-> 0],
      terminationType             |-> [i \in 1 .. 8 |-> 0],
      securityResponseType        |-> [i \in 1 .. 1 |-> 0],
      expirationCycle             |-> [i \in 1 .. 1 |-> 0],
      manualOrderIndicator        |-> [i \in 1 .. 1 |-> 0],
      splitMsg                    |-> [i \in 1 .. 1 |-> 0],
      autoQuoteRequest            |-> [i \in 1 .. 1 |-> 0],
      possRetransFlag             |-> [i \in 1 .. 1 |-> 0],
      brokenDateTermType          |-> [i \in 1 .. 1 |-> 0],
      responseLegsGroups          |-> ZeroResponseLegsGroups,
      brokenDatesResponseGroups   |-> ZeroBrokenDatesResponseGroups ]

(* Security Definition Response at zero, then each field in turn at the values it is checked at *)
CheckedSecurityDefinitionResponse ==
    { ZeroSecurityDefinitionResponse }
        \cup { [ZeroSecurityDefinitionResponse EXCEPT !.seqNum = one] : one \in Sample(4) }
        \cup { [ZeroSecurityDefinitionResponse EXCEPT !.uuid = one] : one \in Sample(8) }
        \cup { [ZeroSecurityDefinitionResponse EXCEPT !.text = one] : one \in Sample(256) }
        \cup { [ZeroSecurityDefinitionResponse EXCEPT !.financialInstrumentFullName = one] : one \in Sample(35) }
        \cup { [ZeroSecurityDefinitionResponse EXCEPT !.senderId = one] : one \in Sample(20) }
        \cup { [ZeroSecurityDefinitionResponse EXCEPT !.symbol = one] : one \in Sample(20) }
        \cup { [ZeroSecurityDefinitionResponse EXCEPT !.partyDetailsListReqId = one] : one \in Sample(8) }
        \cup { [ZeroSecurityDefinitionResponse EXCEPT !.securityReqId = one] : one \in Sample(8) }
        \cup { [ZeroSecurityDefinitionResponse EXCEPT !.securityResponseId = one] : one \in Sample(8) }
        \cup { [ZeroSecurityDefinitionResponse EXCEPT !.sendingTimeEpoch = one] : one \in Sample(8) }
        \cup { [ZeroSecurityDefinitionResponse EXCEPT !.securityGroup = one] : one \in Sample(6) }
        \cup { [ZeroSecurityDefinitionResponse EXCEPT !.securityType = one] : one \in Sample(6) }
        \cup { [ZeroSecurityDefinitionResponse EXCEPT !.location = one] : one \in Sample(5) }
        \cup { [ZeroSecurityDefinitionResponse EXCEPT !.securityIdOptional = one] : one \in Sample(4) }
        \cup { [ZeroSecurityDefinitionResponse EXCEPT !.currency = one] : one \in Sample(3) }
        \cup { [ZeroSecurityDefinitionResponse EXCEPT !.maturityMonthYear = one] : one \in CheckedMaturityMonthYear }
        \cup { [ZeroSecurityDefinitionResponse EXCEPT !.delayDuration = one] : one \in Sample(2) }
        \cup { [ZeroSecurityDefinitionResponse EXCEPT !.startDate = one] : one \in Sample(2) }
        \cup { [ZeroSecurityDefinitionResponse EXCEPT !.endDate = one] : one \in Sample(2) }
        \cup { [ZeroSecurityDefinitionResponse EXCEPT !.maxNoOfSubstitutions = one] : one \in Sample(1) }
        \cup { [ZeroSecurityDefinitionResponse EXCEPT !.sourceRepoId = one] : one \in Sample(4) }
        \cup { [ZeroSecurityDefinitionResponse EXCEPT !.terminationType = one] : one \in Sample(8) }
        \cup { [ZeroSecurityDefinitionResponse EXCEPT !.securityResponseType = one] : one \in Sample(1) }
        \cup { [ZeroSecurityDefinitionResponse EXCEPT !.expirationCycle = one] : one \in Sample(1) }
        \cup { [ZeroSecurityDefinitionResponse EXCEPT !.manualOrderIndicator = one] : one \in Sample(1) }
        \cup { [ZeroSecurityDefinitionResponse EXCEPT !.splitMsg = one] : one \in Sample(1) }
        \cup { [ZeroSecurityDefinitionResponse EXCEPT !.autoQuoteRequest = one] : one \in Sample(1) }
        \cup { [ZeroSecurityDefinitionResponse EXCEPT !.possRetransFlag = one] : one \in Sample(1) }
        \cup { [ZeroSecurityDefinitionResponse EXCEPT !.brokenDateTermType = one] : one \in Sample(1) }
        \cup { [ZeroSecurityDefinitionResponse EXCEPT !.responseLegsGroups = one] : one \in CheckedResponseLegsGroups }
        \cup { [ZeroSecurityDefinitionResponse EXCEPT !.brokenDatesResponseGroups = one] : one \in CheckedBrokenDatesResponseGroups }

(***************************************************************************)
(* Affected Orders Group: 32 bytes                                         *)
(***************************************************************************)

AffectedOrdersGroup ==
    [ origclordid     : Sample(20),
      affectedOrderId : Sample(8),
      cxlQuantity     : Sample(4) ]

EncodeAffectedOrdersGroup(message) ==
    message.origclordid
        \o message.affectedOrderId
        \o message.cxlQuantity

DecodeAffectedOrdersGroup(bytes) ==
    LET origclordid == ReadBytes(bytes, 20) IN IF ~origclordid.ok THEN Fail ELSE
    LET affectedOrderId == ReadBytes(origclordid.rest, 8) IN IF ~affectedOrderId.ok THEN Fail ELSE
    LET cxlQuantity == ReadBytes(affectedOrderId.rest, 4) IN IF ~cxlQuantity.ok THEN Fail ELSE
    Ok([ origclordid     |-> origclordid.value,
         affectedOrderId |-> affectedOrderId.value,
         cxlQuantity     |-> cxlQuantity.value ], cxlQuantity.rest)

ZeroAffectedOrdersGroup ==
    [ origclordid     |-> [i \in 1 .. 20 |-> 0],
      affectedOrderId |-> [i \in 1 .. 8 |-> 0],
      cxlQuantity     |-> [i \in 1 .. 4 |-> 0] ]

(* Affected Orders Group at zero, then each field in turn at the values it is checked at *)
CheckedAffectedOrdersGroup ==
    { ZeroAffectedOrdersGroup }
        \cup { [ZeroAffectedOrdersGroup EXCEPT !.origclordid = one] : one \in Sample(20) }
        \cup { [ZeroAffectedOrdersGroup EXCEPT !.affectedOrderId = one] : one \in Sample(8) }
        \cup { [ZeroAffectedOrdersGroup EXCEPT !.cxlQuantity = one] : one \in Sample(4) }

(* A run of Affected Orders Group, written one after another *)
RECURSIVE EncodeAffectedOrdersGroupList(_)
EncodeAffectedOrdersGroupList(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeAffectedOrdersGroup(Head(messages)) \o EncodeAffectedOrdersGroupList(Tail(messages))

(* As many Affected Orders Group as the field that counts them says *)
RECURSIVE ReadAffectedOrdersGroupList(_, _)
ReadAffectedOrdersGroupList(bytes, count) ==
    IF count = 0
    THEN Ok(<< >>, bytes)
    ELSE LET one == DecodeAffectedOrdersGroup(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadAffectedOrdersGroupList(one.rest, count - 1)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Affected Orders Group of each kind, for the lists that carry them *)
OneAffectedOrdersGroup == { ZeroAffectedOrdersGroup }

(***************************************************************************)
(* Affected Orders Groups                                                  *)
(***************************************************************************)

AffectedOrdersGroups ==
    [ blockLength         : Sample(2),
      affectedOrdersGroup : SampleLists(OneAffectedOrdersGroup) ]

EncodeAffectedOrdersGroups(message) ==
    message.blockLength
        \o EncodeUIntBE(Len(message.affectedOrdersGroup), 1)
        \o EncodeAffectedOrdersGroupList(message.affectedOrdersGroup)

DecodeAffectedOrdersGroups(bytes) ==
    LET blockLength == ReadBytes(bytes, 2) IN IF ~blockLength.ok THEN Fail ELSE
    LET numInGroup == ReadUIntBE(blockLength.rest, 1) IN IF ~numInGroup.ok THEN Fail ELSE
    LET affectedOrdersGroup == ReadAffectedOrdersGroupList(numInGroup.rest, numInGroup.value) IN IF ~affectedOrdersGroup.ok THEN Fail ELSE
    Ok([ blockLength         |-> blockLength.value,
         affectedOrdersGroup |-> affectedOrdersGroup.value ], affectedOrdersGroup.rest)

ZeroAffectedOrdersGroups ==
    [ blockLength         |-> [i \in 1 .. 2 |-> 0],
      affectedOrdersGroup |-> << >> ]

(* Affected Orders Groups at zero, then each field in turn at the values it is checked at *)
CheckedAffectedOrdersGroups ==
    { ZeroAffectedOrdersGroups }
        \cup { [ZeroAffectedOrdersGroups EXCEPT !.blockLength = one] : one \in Sample(2) }
        \cup { [ZeroAffectedOrdersGroups EXCEPT !.affectedOrdersGroup = one] : one \in SampleLists(OneAffectedOrdersGroup) }

(***************************************************************************)
(* Order Mass Action Report                                                *)
(***************************************************************************)

OrderMassActionReport ==
    [ seqNum                 : Sample(4),
      uuid                   : Sample(8),
      senderId               : Sample(20),
      partyDetailsListReqId  : Sample(8),
      transactTime           : Sample(8),
      sendingTimeEpoch       : Sample(8),
      orderRequestId         : Sample(8),
      massActionReportId     : Sample(8),
      securityGroup          : Sample(6),
      location               : Sample(5),
      securityIdOptional     : Sample(4),
      delayDuration          : Sample(2),
      massActionResponse     : Sample(1),
      manualOrderIndicator   : Sample(1),
      massActionScope        : Sample(1),
      totalAffectedOrders    : Sample(4),
      lastFragment           : Sample(1),
      massActionRejectReason : Sample(1),
      marketSegmentId        : Sample(1),
      massCancelRequestType  : Sample(1),
      sideOptional           : Sample(1),
      massActionOrdTyp       : Sample(1),
      massCancelTif          : Sample(1),
      splitMsg               : Sample(1),
      liquidityFlag          : Sample(1),
      possRetransFlag        : Sample(1),
      delayToTime            : Sample(8),
      origOrderUser          : Sample(8),
      cancelText             : Sample(8),
      affectedOrdersGroups   : AffectedOrdersGroups ]

EncodeOrderMassActionReport(message) ==
    message.seqNum
        \o message.uuid
        \o message.senderId
        \o message.partyDetailsListReqId
        \o message.transactTime
        \o message.sendingTimeEpoch
        \o message.orderRequestId
        \o message.massActionReportId
        \o message.securityGroup
        \o message.location
        \o message.securityIdOptional
        \o message.delayDuration
        \o message.massActionResponse
        \o message.manualOrderIndicator
        \o message.massActionScope
        \o message.totalAffectedOrders
        \o message.lastFragment
        \o message.massActionRejectReason
        \o message.marketSegmentId
        \o message.massCancelRequestType
        \o message.sideOptional
        \o message.massActionOrdTyp
        \o message.massCancelTif
        \o message.splitMsg
        \o message.liquidityFlag
        \o message.possRetransFlag
        \o message.delayToTime
        \o message.origOrderUser
        \o message.cancelText
        \o EncodeAffectedOrdersGroups(message.affectedOrdersGroups)

DecodeOrderMassActionReport(bytes) ==
    LET seqNum == ReadBytes(bytes, 4) IN IF ~seqNum.ok THEN Fail ELSE
    LET uuid == ReadBytes(seqNum.rest, 8) IN IF ~uuid.ok THEN Fail ELSE
    LET senderId == ReadBytes(uuid.rest, 20) IN IF ~senderId.ok THEN Fail ELSE
    LET partyDetailsListReqId == ReadBytes(senderId.rest, 8) IN IF ~partyDetailsListReqId.ok THEN Fail ELSE
    LET transactTime == ReadBytes(partyDetailsListReqId.rest, 8) IN IF ~transactTime.ok THEN Fail ELSE
    LET sendingTimeEpoch == ReadBytes(transactTime.rest, 8) IN IF ~sendingTimeEpoch.ok THEN Fail ELSE
    LET orderRequestId == ReadBytes(sendingTimeEpoch.rest, 8) IN IF ~orderRequestId.ok THEN Fail ELSE
    LET massActionReportId == ReadBytes(orderRequestId.rest, 8) IN IF ~massActionReportId.ok THEN Fail ELSE
    LET securityGroup == ReadBytes(massActionReportId.rest, 6) IN IF ~securityGroup.ok THEN Fail ELSE
    LET location == ReadBytes(securityGroup.rest, 5) IN IF ~location.ok THEN Fail ELSE
    LET securityIdOptional == ReadBytes(location.rest, 4) IN IF ~securityIdOptional.ok THEN Fail ELSE
    LET delayDuration == ReadBytes(securityIdOptional.rest, 2) IN IF ~delayDuration.ok THEN Fail ELSE
    LET massActionResponse == ReadBytes(delayDuration.rest, 1) IN IF ~massActionResponse.ok THEN Fail ELSE
    LET manualOrderIndicator == ReadBytes(massActionResponse.rest, 1) IN IF ~manualOrderIndicator.ok THEN Fail ELSE
    LET massActionScope == ReadBytes(manualOrderIndicator.rest, 1) IN IF ~massActionScope.ok THEN Fail ELSE
    LET totalAffectedOrders == ReadBytes(massActionScope.rest, 4) IN IF ~totalAffectedOrders.ok THEN Fail ELSE
    LET lastFragment == ReadBytes(totalAffectedOrders.rest, 1) IN IF ~lastFragment.ok THEN Fail ELSE
    LET massActionRejectReason == ReadBytes(lastFragment.rest, 1) IN IF ~massActionRejectReason.ok THEN Fail ELSE
    LET marketSegmentId == ReadBytes(massActionRejectReason.rest, 1) IN IF ~marketSegmentId.ok THEN Fail ELSE
    LET massCancelRequestType == ReadBytes(marketSegmentId.rest, 1) IN IF ~massCancelRequestType.ok THEN Fail ELSE
    LET sideOptional == ReadBytes(massCancelRequestType.rest, 1) IN IF ~sideOptional.ok THEN Fail ELSE
    LET massActionOrdTyp == ReadBytes(sideOptional.rest, 1) IN IF ~massActionOrdTyp.ok THEN Fail ELSE
    LET massCancelTif == ReadBytes(massActionOrdTyp.rest, 1) IN IF ~massCancelTif.ok THEN Fail ELSE
    LET splitMsg == ReadBytes(massCancelTif.rest, 1) IN IF ~splitMsg.ok THEN Fail ELSE
    LET liquidityFlag == ReadBytes(splitMsg.rest, 1) IN IF ~liquidityFlag.ok THEN Fail ELSE
    LET possRetransFlag == ReadBytes(liquidityFlag.rest, 1) IN IF ~possRetransFlag.ok THEN Fail ELSE
    LET delayToTime == ReadBytes(possRetransFlag.rest, 8) IN IF ~delayToTime.ok THEN Fail ELSE
    LET origOrderUser == ReadBytes(delayToTime.rest, 8) IN IF ~origOrderUser.ok THEN Fail ELSE
    LET cancelText == ReadBytes(origOrderUser.rest, 8) IN IF ~cancelText.ok THEN Fail ELSE
    LET affectedOrdersGroups == DecodeAffectedOrdersGroups(cancelText.rest) IN IF ~affectedOrdersGroups.ok THEN Fail ELSE
    Ok([ seqNum                 |-> seqNum.value,
         uuid                   |-> uuid.value,
         senderId               |-> senderId.value,
         partyDetailsListReqId  |-> partyDetailsListReqId.value,
         transactTime           |-> transactTime.value,
         sendingTimeEpoch       |-> sendingTimeEpoch.value,
         orderRequestId         |-> orderRequestId.value,
         massActionReportId     |-> massActionReportId.value,
         securityGroup          |-> securityGroup.value,
         location               |-> location.value,
         securityIdOptional     |-> securityIdOptional.value,
         delayDuration          |-> delayDuration.value,
         massActionResponse     |-> massActionResponse.value,
         manualOrderIndicator   |-> manualOrderIndicator.value,
         massActionScope        |-> massActionScope.value,
         totalAffectedOrders    |-> totalAffectedOrders.value,
         lastFragment           |-> lastFragment.value,
         massActionRejectReason |-> massActionRejectReason.value,
         marketSegmentId        |-> marketSegmentId.value,
         massCancelRequestType  |-> massCancelRequestType.value,
         sideOptional           |-> sideOptional.value,
         massActionOrdTyp       |-> massActionOrdTyp.value,
         massCancelTif          |-> massCancelTif.value,
         splitMsg               |-> splitMsg.value,
         liquidityFlag          |-> liquidityFlag.value,
         possRetransFlag        |-> possRetransFlag.value,
         delayToTime            |-> delayToTime.value,
         origOrderUser          |-> origOrderUser.value,
         cancelText             |-> cancelText.value,
         affectedOrdersGroups   |-> affectedOrdersGroups.value ], affectedOrdersGroups.rest)

ZeroOrderMassActionReport ==
    [ seqNum                 |-> [i \in 1 .. 4 |-> 0],
      uuid                   |-> [i \in 1 .. 8 |-> 0],
      senderId               |-> [i \in 1 .. 20 |-> 0],
      partyDetailsListReqId  |-> [i \in 1 .. 8 |-> 0],
      transactTime           |-> [i \in 1 .. 8 |-> 0],
      sendingTimeEpoch       |-> [i \in 1 .. 8 |-> 0],
      orderRequestId         |-> [i \in 1 .. 8 |-> 0],
      massActionReportId     |-> [i \in 1 .. 8 |-> 0],
      securityGroup          |-> [i \in 1 .. 6 |-> 0],
      location               |-> [i \in 1 .. 5 |-> 0],
      securityIdOptional     |-> [i \in 1 .. 4 |-> 0],
      delayDuration          |-> [i \in 1 .. 2 |-> 0],
      massActionResponse     |-> [i \in 1 .. 1 |-> 0],
      manualOrderIndicator   |-> [i \in 1 .. 1 |-> 0],
      massActionScope        |-> [i \in 1 .. 1 |-> 0],
      totalAffectedOrders    |-> [i \in 1 .. 4 |-> 0],
      lastFragment           |-> [i \in 1 .. 1 |-> 0],
      massActionRejectReason |-> [i \in 1 .. 1 |-> 0],
      marketSegmentId        |-> [i \in 1 .. 1 |-> 0],
      massCancelRequestType  |-> [i \in 1 .. 1 |-> 0],
      sideOptional           |-> [i \in 1 .. 1 |-> 0],
      massActionOrdTyp       |-> [i \in 1 .. 1 |-> 0],
      massCancelTif          |-> [i \in 1 .. 1 |-> 0],
      splitMsg               |-> [i \in 1 .. 1 |-> 0],
      liquidityFlag          |-> [i \in 1 .. 1 |-> 0],
      possRetransFlag        |-> [i \in 1 .. 1 |-> 0],
      delayToTime            |-> [i \in 1 .. 8 |-> 0],
      origOrderUser          |-> [i \in 1 .. 8 |-> 0],
      cancelText             |-> [i \in 1 .. 8 |-> 0],
      affectedOrdersGroups   |-> ZeroAffectedOrdersGroups ]

(* Order Mass Action Report at zero, then each field in turn at the values it is checked at *)
CheckedOrderMassActionReport ==
    { ZeroOrderMassActionReport }
        \cup { [ZeroOrderMassActionReport EXCEPT !.seqNum = one] : one \in Sample(4) }
        \cup { [ZeroOrderMassActionReport EXCEPT !.uuid = one] : one \in Sample(8) }
        \cup { [ZeroOrderMassActionReport EXCEPT !.senderId = one] : one \in Sample(20) }
        \cup { [ZeroOrderMassActionReport EXCEPT !.partyDetailsListReqId = one] : one \in Sample(8) }
        \cup { [ZeroOrderMassActionReport EXCEPT !.transactTime = one] : one \in Sample(8) }
        \cup { [ZeroOrderMassActionReport EXCEPT !.sendingTimeEpoch = one] : one \in Sample(8) }
        \cup { [ZeroOrderMassActionReport EXCEPT !.orderRequestId = one] : one \in Sample(8) }
        \cup { [ZeroOrderMassActionReport EXCEPT !.massActionReportId = one] : one \in Sample(8) }
        \cup { [ZeroOrderMassActionReport EXCEPT !.securityGroup = one] : one \in Sample(6) }
        \cup { [ZeroOrderMassActionReport EXCEPT !.location = one] : one \in Sample(5) }
        \cup { [ZeroOrderMassActionReport EXCEPT !.securityIdOptional = one] : one \in Sample(4) }
        \cup { [ZeroOrderMassActionReport EXCEPT !.delayDuration = one] : one \in Sample(2) }
        \cup { [ZeroOrderMassActionReport EXCEPT !.massActionResponse = one] : one \in Sample(1) }
        \cup { [ZeroOrderMassActionReport EXCEPT !.manualOrderIndicator = one] : one \in Sample(1) }
        \cup { [ZeroOrderMassActionReport EXCEPT !.massActionScope = one] : one \in Sample(1) }
        \cup { [ZeroOrderMassActionReport EXCEPT !.totalAffectedOrders = one] : one \in Sample(4) }
        \cup { [ZeroOrderMassActionReport EXCEPT !.lastFragment = one] : one \in Sample(1) }
        \cup { [ZeroOrderMassActionReport EXCEPT !.massActionRejectReason = one] : one \in Sample(1) }
        \cup { [ZeroOrderMassActionReport EXCEPT !.marketSegmentId = one] : one \in Sample(1) }
        \cup { [ZeroOrderMassActionReport EXCEPT !.massCancelRequestType = one] : one \in Sample(1) }
        \cup { [ZeroOrderMassActionReport EXCEPT !.sideOptional = one] : one \in Sample(1) }
        \cup { [ZeroOrderMassActionReport EXCEPT !.massActionOrdTyp = one] : one \in Sample(1) }
        \cup { [ZeroOrderMassActionReport EXCEPT !.massCancelTif = one] : one \in Sample(1) }
        \cup { [ZeroOrderMassActionReport EXCEPT !.splitMsg = one] : one \in Sample(1) }
        \cup { [ZeroOrderMassActionReport EXCEPT !.liquidityFlag = one] : one \in Sample(1) }
        \cup { [ZeroOrderMassActionReport EXCEPT !.possRetransFlag = one] : one \in Sample(1) }
        \cup { [ZeroOrderMassActionReport EXCEPT !.delayToTime = one] : one \in Sample(8) }
        \cup { [ZeroOrderMassActionReport EXCEPT !.origOrderUser = one] : one \in Sample(8) }
        \cup { [ZeroOrderMassActionReport EXCEPT !.cancelText = one] : one \in Sample(8) }
        \cup { [ZeroOrderMassActionReport EXCEPT !.affectedOrdersGroups = one] : one \in CheckedAffectedOrdersGroups }

(***************************************************************************)
(* Quote Cancel Ack Entries Group: 9 bytes                                 *)
(***************************************************************************)

QuoteCancelAckEntriesGroup ==
    [ quoteEntryId           : Sample(4),
      securityId             : Sample(4),
      quoteEntryRejectReason : Sample(1) ]

EncodeQuoteCancelAckEntriesGroup(message) ==
    message.quoteEntryId
        \o message.securityId
        \o message.quoteEntryRejectReason

DecodeQuoteCancelAckEntriesGroup(bytes) ==
    LET quoteEntryId == ReadBytes(bytes, 4) IN IF ~quoteEntryId.ok THEN Fail ELSE
    LET securityId == ReadBytes(quoteEntryId.rest, 4) IN IF ~securityId.ok THEN Fail ELSE
    LET quoteEntryRejectReason == ReadBytes(securityId.rest, 1) IN IF ~quoteEntryRejectReason.ok THEN Fail ELSE
    Ok([ quoteEntryId           |-> quoteEntryId.value,
         securityId             |-> securityId.value,
         quoteEntryRejectReason |-> quoteEntryRejectReason.value ], quoteEntryRejectReason.rest)

ZeroQuoteCancelAckEntriesGroup ==
    [ quoteEntryId           |-> [i \in 1 .. 4 |-> 0],
      securityId             |-> [i \in 1 .. 4 |-> 0],
      quoteEntryRejectReason |-> [i \in 1 .. 1 |-> 0] ]

(* Quote Cancel Ack Entries Group at zero, then each field in turn at the values it is checked at *)
CheckedQuoteCancelAckEntriesGroup ==
    { ZeroQuoteCancelAckEntriesGroup }
        \cup { [ZeroQuoteCancelAckEntriesGroup EXCEPT !.quoteEntryId = one] : one \in Sample(4) }
        \cup { [ZeroQuoteCancelAckEntriesGroup EXCEPT !.securityId = one] : one \in Sample(4) }
        \cup { [ZeroQuoteCancelAckEntriesGroup EXCEPT !.quoteEntryRejectReason = one] : one \in Sample(1) }

(* A run of Quote Cancel Ack Entries Group, written one after another *)
RECURSIVE EncodeQuoteCancelAckEntriesGroupList(_)
EncodeQuoteCancelAckEntriesGroupList(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeQuoteCancelAckEntriesGroup(Head(messages)) \o EncodeQuoteCancelAckEntriesGroupList(Tail(messages))

(* As many Quote Cancel Ack Entries Group as the field that counts them says *)
RECURSIVE ReadQuoteCancelAckEntriesGroupList(_, _)
ReadQuoteCancelAckEntriesGroupList(bytes, count) ==
    IF count = 0
    THEN Ok(<< >>, bytes)
    ELSE LET one == DecodeQuoteCancelAckEntriesGroup(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadQuoteCancelAckEntriesGroupList(one.rest, count - 1)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Quote Cancel Ack Entries Group of each kind, for the lists that carry them *)
OneQuoteCancelAckEntriesGroup == { ZeroQuoteCancelAckEntriesGroup }

(***************************************************************************)
(* Quote Cancel Ack Entries Groups                                         *)
(***************************************************************************)

QuoteCancelAckEntriesGroups ==
    [ blockLength                : Sample(2),
      quoteCancelAckEntriesGroup : SampleLists(OneQuoteCancelAckEntriesGroup) ]

EncodeQuoteCancelAckEntriesGroups(message) ==
    message.blockLength
        \o EncodeUIntBE(Len(message.quoteCancelAckEntriesGroup), 1)
        \o EncodeQuoteCancelAckEntriesGroupList(message.quoteCancelAckEntriesGroup)

DecodeQuoteCancelAckEntriesGroups(bytes) ==
    LET blockLength == ReadBytes(bytes, 2) IN IF ~blockLength.ok THEN Fail ELSE
    LET numInGroup == ReadUIntBE(blockLength.rest, 1) IN IF ~numInGroup.ok THEN Fail ELSE
    LET quoteCancelAckEntriesGroup == ReadQuoteCancelAckEntriesGroupList(numInGroup.rest, numInGroup.value) IN IF ~quoteCancelAckEntriesGroup.ok THEN Fail ELSE
    Ok([ blockLength                |-> blockLength.value,
         quoteCancelAckEntriesGroup |-> quoteCancelAckEntriesGroup.value ], quoteCancelAckEntriesGroup.rest)

ZeroQuoteCancelAckEntriesGroups ==
    [ blockLength                |-> [i \in 1 .. 2 |-> 0],
      quoteCancelAckEntriesGroup |-> << >> ]

(* Quote Cancel Ack Entries Groups at zero, then each field in turn at the values it is checked at *)
CheckedQuoteCancelAckEntriesGroups ==
    { ZeroQuoteCancelAckEntriesGroups }
        \cup { [ZeroQuoteCancelAckEntriesGroups EXCEPT !.blockLength = one] : one \in Sample(2) }
        \cup { [ZeroQuoteCancelAckEntriesGroups EXCEPT !.quoteCancelAckEntriesGroup = one] : one \in SampleLists(OneQuoteCancelAckEntriesGroup) }

(***************************************************************************)
(* Quote Cancel Ack Sets Group: 4 bytes                                    *)
(***************************************************************************)

QuoteCancelAckSetsGroup ==
    [ quoteSetId     : Sample(2),
      quoteErrorCode : Sample(2) ]

EncodeQuoteCancelAckSetsGroup(message) ==
    message.quoteSetId
        \o message.quoteErrorCode

DecodeQuoteCancelAckSetsGroup(bytes) ==
    LET quoteSetId == ReadBytes(bytes, 2) IN IF ~quoteSetId.ok THEN Fail ELSE
    LET quoteErrorCode == ReadBytes(quoteSetId.rest, 2) IN IF ~quoteErrorCode.ok THEN Fail ELSE
    Ok([ quoteSetId     |-> quoteSetId.value,
         quoteErrorCode |-> quoteErrorCode.value ], quoteErrorCode.rest)

ZeroQuoteCancelAckSetsGroup ==
    [ quoteSetId     |-> [i \in 1 .. 2 |-> 0],
      quoteErrorCode |-> [i \in 1 .. 2 |-> 0] ]

(* Quote Cancel Ack Sets Group at zero, then each field in turn at the values it is checked at *)
CheckedQuoteCancelAckSetsGroup ==
    { ZeroQuoteCancelAckSetsGroup }
        \cup { [ZeroQuoteCancelAckSetsGroup EXCEPT !.quoteSetId = one] : one \in Sample(2) }
        \cup { [ZeroQuoteCancelAckSetsGroup EXCEPT !.quoteErrorCode = one] : one \in Sample(2) }

(* A run of Quote Cancel Ack Sets Group, written one after another *)
RECURSIVE EncodeQuoteCancelAckSetsGroupList(_)
EncodeQuoteCancelAckSetsGroupList(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeQuoteCancelAckSetsGroup(Head(messages)) \o EncodeQuoteCancelAckSetsGroupList(Tail(messages))

(* As many Quote Cancel Ack Sets Group as the field that counts them says *)
RECURSIVE ReadQuoteCancelAckSetsGroupList(_, _)
ReadQuoteCancelAckSetsGroupList(bytes, count) ==
    IF count = 0
    THEN Ok(<< >>, bytes)
    ELSE LET one == DecodeQuoteCancelAckSetsGroup(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadQuoteCancelAckSetsGroupList(one.rest, count - 1)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Quote Cancel Ack Sets Group of each kind, for the lists that carry them *)
OneQuoteCancelAckSetsGroup == { ZeroQuoteCancelAckSetsGroup }

(***************************************************************************)
(* Quote Cancel Ack Sets Groups                                            *)
(***************************************************************************)

QuoteCancelAckSetsGroups ==
    [ blockLength             : Sample(2),
      quoteCancelAckSetsGroup : SampleLists(OneQuoteCancelAckSetsGroup) ]

EncodeQuoteCancelAckSetsGroups(message) ==
    message.blockLength
        \o EncodeUIntBE(Len(message.quoteCancelAckSetsGroup), 1)
        \o EncodeQuoteCancelAckSetsGroupList(message.quoteCancelAckSetsGroup)

DecodeQuoteCancelAckSetsGroups(bytes) ==
    LET blockLength == ReadBytes(bytes, 2) IN IF ~blockLength.ok THEN Fail ELSE
    LET numInGroup == ReadUIntBE(blockLength.rest, 1) IN IF ~numInGroup.ok THEN Fail ELSE
    LET quoteCancelAckSetsGroup == ReadQuoteCancelAckSetsGroupList(numInGroup.rest, numInGroup.value) IN IF ~quoteCancelAckSetsGroup.ok THEN Fail ELSE
    Ok([ blockLength             |-> blockLength.value,
         quoteCancelAckSetsGroup |-> quoteCancelAckSetsGroup.value ], quoteCancelAckSetsGroup.rest)

ZeroQuoteCancelAckSetsGroups ==
    [ blockLength             |-> [i \in 1 .. 2 |-> 0],
      quoteCancelAckSetsGroup |-> << >> ]

(* Quote Cancel Ack Sets Groups at zero, then each field in turn at the values it is checked at *)
CheckedQuoteCancelAckSetsGroups ==
    { ZeroQuoteCancelAckSetsGroups }
        \cup { [ZeroQuoteCancelAckSetsGroups EXCEPT !.blockLength = one] : one \in Sample(2) }
        \cup { [ZeroQuoteCancelAckSetsGroups EXCEPT !.quoteCancelAckSetsGroup = one] : one \in SampleLists(OneQuoteCancelAckSetsGroup) }

(***************************************************************************)
(* Quote Cancel Ack                                                        *)
(***************************************************************************)

QuoteCancelAck ==
    [ seqNum                      : Sample(4),
      uuid                        : Sample(8),
      text                        : Sample(256),
      senderId                    : Sample(20),
      partyDetailsListReqId       : Sample(8),
      requestTime                 : Sample(8),
      sendingTimeEpoch            : Sample(8),
      cancelledSymbol             : Sample(6),
      location                    : Sample(5),
      quoteId                     : Sample(4),
      quoteRejectReason           : Sample(2),
      delayDuration               : Sample(2),
      manualOrderIndicator        : Sample(1),
      quoteCxlStatus              : Sample(1),
      noProcessedEntries32        : Sample(4),
      mmProtectionReset           : Sample(1),
      unsolicitedCancelType       : Sample(1),
      splitMsg                    : Sample(1),
      totNoQuoteEntriesOptional   : Sample(1),
      liquidityFlag               : Sample(1),
      possRetransFlag             : Sample(1),
      delayToTime                 : Sample(8),
      origOrderUser               : Sample(8),
      cancelText                  : Sample(8),
      quoteEntryOpen              : Sample(1),
      cxlLinkedSessions           : Sample(1),
      quoteEntryControl           : Sample(1),
      quoteCancelAckEntriesGroups : QuoteCancelAckEntriesGroups,
      quoteCancelAckSetsGroups    : QuoteCancelAckSetsGroups ]

EncodeQuoteCancelAck(message) ==
    message.seqNum
        \o message.uuid
        \o message.text
        \o message.senderId
        \o message.partyDetailsListReqId
        \o message.requestTime
        \o message.sendingTimeEpoch
        \o message.cancelledSymbol
        \o message.location
        \o message.quoteId
        \o message.quoteRejectReason
        \o message.delayDuration
        \o message.manualOrderIndicator
        \o message.quoteCxlStatus
        \o message.noProcessedEntries32
        \o message.mmProtectionReset
        \o message.unsolicitedCancelType
        \o message.splitMsg
        \o message.totNoQuoteEntriesOptional
        \o message.liquidityFlag
        \o message.possRetransFlag
        \o message.delayToTime
        \o message.origOrderUser
        \o message.cancelText
        \o message.quoteEntryOpen
        \o message.cxlLinkedSessions
        \o message.quoteEntryControl
        \o EncodeQuoteCancelAckEntriesGroups(message.quoteCancelAckEntriesGroups)
        \o EncodeQuoteCancelAckSetsGroups(message.quoteCancelAckSetsGroups)

DecodeQuoteCancelAck(bytes) ==
    LET seqNum == ReadBytes(bytes, 4) IN IF ~seqNum.ok THEN Fail ELSE
    LET uuid == ReadBytes(seqNum.rest, 8) IN IF ~uuid.ok THEN Fail ELSE
    LET text == ReadBytes(uuid.rest, 256) IN IF ~text.ok THEN Fail ELSE
    LET senderId == ReadBytes(text.rest, 20) IN IF ~senderId.ok THEN Fail ELSE
    LET partyDetailsListReqId == ReadBytes(senderId.rest, 8) IN IF ~partyDetailsListReqId.ok THEN Fail ELSE
    LET requestTime == ReadBytes(partyDetailsListReqId.rest, 8) IN IF ~requestTime.ok THEN Fail ELSE
    LET sendingTimeEpoch == ReadBytes(requestTime.rest, 8) IN IF ~sendingTimeEpoch.ok THEN Fail ELSE
    LET cancelledSymbol == ReadBytes(sendingTimeEpoch.rest, 6) IN IF ~cancelledSymbol.ok THEN Fail ELSE
    LET location == ReadBytes(cancelledSymbol.rest, 5) IN IF ~location.ok THEN Fail ELSE
    LET quoteId == ReadBytes(location.rest, 4) IN IF ~quoteId.ok THEN Fail ELSE
    LET quoteRejectReason == ReadBytes(quoteId.rest, 2) IN IF ~quoteRejectReason.ok THEN Fail ELSE
    LET delayDuration == ReadBytes(quoteRejectReason.rest, 2) IN IF ~delayDuration.ok THEN Fail ELSE
    LET manualOrderIndicator == ReadBytes(delayDuration.rest, 1) IN IF ~manualOrderIndicator.ok THEN Fail ELSE
    LET quoteCxlStatus == ReadBytes(manualOrderIndicator.rest, 1) IN IF ~quoteCxlStatus.ok THEN Fail ELSE
    LET noProcessedEntries32 == ReadBytes(quoteCxlStatus.rest, 4) IN IF ~noProcessedEntries32.ok THEN Fail ELSE
    LET mmProtectionReset == ReadBytes(noProcessedEntries32.rest, 1) IN IF ~mmProtectionReset.ok THEN Fail ELSE
    LET unsolicitedCancelType == ReadBytes(mmProtectionReset.rest, 1) IN IF ~unsolicitedCancelType.ok THEN Fail ELSE
    LET splitMsg == ReadBytes(unsolicitedCancelType.rest, 1) IN IF ~splitMsg.ok THEN Fail ELSE
    LET totNoQuoteEntriesOptional == ReadBytes(splitMsg.rest, 1) IN IF ~totNoQuoteEntriesOptional.ok THEN Fail ELSE
    LET liquidityFlag == ReadBytes(totNoQuoteEntriesOptional.rest, 1) IN IF ~liquidityFlag.ok THEN Fail ELSE
    LET possRetransFlag == ReadBytes(liquidityFlag.rest, 1) IN IF ~possRetransFlag.ok THEN Fail ELSE
    LET delayToTime == ReadBytes(possRetransFlag.rest, 8) IN IF ~delayToTime.ok THEN Fail ELSE
    LET origOrderUser == ReadBytes(delayToTime.rest, 8) IN IF ~origOrderUser.ok THEN Fail ELSE
    LET cancelText == ReadBytes(origOrderUser.rest, 8) IN IF ~cancelText.ok THEN Fail ELSE
    LET quoteEntryOpen == ReadBytes(cancelText.rest, 1) IN IF ~quoteEntryOpen.ok THEN Fail ELSE
    LET cxlLinkedSessions == ReadBytes(quoteEntryOpen.rest, 1) IN IF ~cxlLinkedSessions.ok THEN Fail ELSE
    LET quoteEntryControl == ReadBytes(cxlLinkedSessions.rest, 1) IN IF ~quoteEntryControl.ok THEN Fail ELSE
    LET quoteCancelAckEntriesGroups == DecodeQuoteCancelAckEntriesGroups(quoteEntryControl.rest) IN IF ~quoteCancelAckEntriesGroups.ok THEN Fail ELSE
    LET quoteCancelAckSetsGroups == DecodeQuoteCancelAckSetsGroups(quoteCancelAckEntriesGroups.rest) IN IF ~quoteCancelAckSetsGroups.ok THEN Fail ELSE
    Ok([ seqNum                      |-> seqNum.value,
         uuid                        |-> uuid.value,
         text                        |-> text.value,
         senderId                    |-> senderId.value,
         partyDetailsListReqId       |-> partyDetailsListReqId.value,
         requestTime                 |-> requestTime.value,
         sendingTimeEpoch            |-> sendingTimeEpoch.value,
         cancelledSymbol             |-> cancelledSymbol.value,
         location                    |-> location.value,
         quoteId                     |-> quoteId.value,
         quoteRejectReason           |-> quoteRejectReason.value,
         delayDuration               |-> delayDuration.value,
         manualOrderIndicator        |-> manualOrderIndicator.value,
         quoteCxlStatus              |-> quoteCxlStatus.value,
         noProcessedEntries32        |-> noProcessedEntries32.value,
         mmProtectionReset           |-> mmProtectionReset.value,
         unsolicitedCancelType       |-> unsolicitedCancelType.value,
         splitMsg                    |-> splitMsg.value,
         totNoQuoteEntriesOptional   |-> totNoQuoteEntriesOptional.value,
         liquidityFlag               |-> liquidityFlag.value,
         possRetransFlag             |-> possRetransFlag.value,
         delayToTime                 |-> delayToTime.value,
         origOrderUser               |-> origOrderUser.value,
         cancelText                  |-> cancelText.value,
         quoteEntryOpen              |-> quoteEntryOpen.value,
         cxlLinkedSessions           |-> cxlLinkedSessions.value,
         quoteEntryControl           |-> quoteEntryControl.value,
         quoteCancelAckEntriesGroups |-> quoteCancelAckEntriesGroups.value,
         quoteCancelAckSetsGroups    |-> quoteCancelAckSetsGroups.value ], quoteCancelAckSetsGroups.rest)

ZeroQuoteCancelAck ==
    [ seqNum                      |-> [i \in 1 .. 4 |-> 0],
      uuid                        |-> [i \in 1 .. 8 |-> 0],
      text                        |-> [i \in 1 .. 256 |-> 0],
      senderId                    |-> [i \in 1 .. 20 |-> 0],
      partyDetailsListReqId       |-> [i \in 1 .. 8 |-> 0],
      requestTime                 |-> [i \in 1 .. 8 |-> 0],
      sendingTimeEpoch            |-> [i \in 1 .. 8 |-> 0],
      cancelledSymbol             |-> [i \in 1 .. 6 |-> 0],
      location                    |-> [i \in 1 .. 5 |-> 0],
      quoteId                     |-> [i \in 1 .. 4 |-> 0],
      quoteRejectReason           |-> [i \in 1 .. 2 |-> 0],
      delayDuration               |-> [i \in 1 .. 2 |-> 0],
      manualOrderIndicator        |-> [i \in 1 .. 1 |-> 0],
      quoteCxlStatus              |-> [i \in 1 .. 1 |-> 0],
      noProcessedEntries32        |-> [i \in 1 .. 4 |-> 0],
      mmProtectionReset           |-> [i \in 1 .. 1 |-> 0],
      unsolicitedCancelType       |-> [i \in 1 .. 1 |-> 0],
      splitMsg                    |-> [i \in 1 .. 1 |-> 0],
      totNoQuoteEntriesOptional   |-> [i \in 1 .. 1 |-> 0],
      liquidityFlag               |-> [i \in 1 .. 1 |-> 0],
      possRetransFlag             |-> [i \in 1 .. 1 |-> 0],
      delayToTime                 |-> [i \in 1 .. 8 |-> 0],
      origOrderUser               |-> [i \in 1 .. 8 |-> 0],
      cancelText                  |-> [i \in 1 .. 8 |-> 0],
      quoteEntryOpen              |-> [i \in 1 .. 1 |-> 0],
      cxlLinkedSessions           |-> [i \in 1 .. 1 |-> 0],
      quoteEntryControl           |-> [i \in 1 .. 1 |-> 0],
      quoteCancelAckEntriesGroups |-> ZeroQuoteCancelAckEntriesGroups,
      quoteCancelAckSetsGroups    |-> ZeroQuoteCancelAckSetsGroups ]

(* Quote Cancel Ack at zero, then each field in turn at the values it is checked at *)
CheckedQuoteCancelAck ==
    { ZeroQuoteCancelAck }
        \cup { [ZeroQuoteCancelAck EXCEPT !.seqNum = one] : one \in Sample(4) }
        \cup { [ZeroQuoteCancelAck EXCEPT !.uuid = one] : one \in Sample(8) }
        \cup { [ZeroQuoteCancelAck EXCEPT !.text = one] : one \in Sample(256) }
        \cup { [ZeroQuoteCancelAck EXCEPT !.senderId = one] : one \in Sample(20) }
        \cup { [ZeroQuoteCancelAck EXCEPT !.partyDetailsListReqId = one] : one \in Sample(8) }
        \cup { [ZeroQuoteCancelAck EXCEPT !.requestTime = one] : one \in Sample(8) }
        \cup { [ZeroQuoteCancelAck EXCEPT !.sendingTimeEpoch = one] : one \in Sample(8) }
        \cup { [ZeroQuoteCancelAck EXCEPT !.cancelledSymbol = one] : one \in Sample(6) }
        \cup { [ZeroQuoteCancelAck EXCEPT !.location = one] : one \in Sample(5) }
        \cup { [ZeroQuoteCancelAck EXCEPT !.quoteId = one] : one \in Sample(4) }
        \cup { [ZeroQuoteCancelAck EXCEPT !.quoteRejectReason = one] : one \in Sample(2) }
        \cup { [ZeroQuoteCancelAck EXCEPT !.delayDuration = one] : one \in Sample(2) }
        \cup { [ZeroQuoteCancelAck EXCEPT !.manualOrderIndicator = one] : one \in Sample(1) }
        \cup { [ZeroQuoteCancelAck EXCEPT !.quoteCxlStatus = one] : one \in Sample(1) }
        \cup { [ZeroQuoteCancelAck EXCEPT !.noProcessedEntries32 = one] : one \in Sample(4) }
        \cup { [ZeroQuoteCancelAck EXCEPT !.mmProtectionReset = one] : one \in Sample(1) }
        \cup { [ZeroQuoteCancelAck EXCEPT !.unsolicitedCancelType = one] : one \in Sample(1) }
        \cup { [ZeroQuoteCancelAck EXCEPT !.splitMsg = one] : one \in Sample(1) }
        \cup { [ZeroQuoteCancelAck EXCEPT !.totNoQuoteEntriesOptional = one] : one \in Sample(1) }
        \cup { [ZeroQuoteCancelAck EXCEPT !.liquidityFlag = one] : one \in Sample(1) }
        \cup { [ZeroQuoteCancelAck EXCEPT !.possRetransFlag = one] : one \in Sample(1) }
        \cup { [ZeroQuoteCancelAck EXCEPT !.delayToTime = one] : one \in Sample(8) }
        \cup { [ZeroQuoteCancelAck EXCEPT !.origOrderUser = one] : one \in Sample(8) }
        \cup { [ZeroQuoteCancelAck EXCEPT !.cancelText = one] : one \in Sample(8) }
        \cup { [ZeroQuoteCancelAck EXCEPT !.quoteEntryOpen = one] : one \in Sample(1) }
        \cup { [ZeroQuoteCancelAck EXCEPT !.cxlLinkedSessions = one] : one \in Sample(1) }
        \cup { [ZeroQuoteCancelAck EXCEPT !.quoteEntryControl = one] : one \in Sample(1) }
        \cup { [ZeroQuoteCancelAck EXCEPT !.quoteCancelAckEntriesGroups = one] : one \in CheckedQuoteCancelAckEntriesGroups }
        \cup { [ZeroQuoteCancelAck EXCEPT !.quoteCancelAckSetsGroups = one] : one \in CheckedQuoteCancelAckSetsGroups }

(***************************************************************************)
(* Mass Quote Response Entries Group: 20 bytes                             *)
(***************************************************************************)

MassQuoteResponseEntriesGroup ==
    [ orderIdOptional                : Sample(8),
      quoteEntryId                   : Sample(4),
      quoteSetId                     : Sample(2),
      securityId                     : Sample(4),
      quoteSide                      : Sample(1),
      quoteEntryRejectReasonOptional : Sample(1) ]

EncodeMassQuoteResponseEntriesGroup(message) ==
    message.orderIdOptional
        \o message.quoteEntryId
        \o message.quoteSetId
        \o message.securityId
        \o message.quoteSide
        \o message.quoteEntryRejectReasonOptional

DecodeMassQuoteResponseEntriesGroup(bytes) ==
    LET orderIdOptional == ReadBytes(bytes, 8) IN IF ~orderIdOptional.ok THEN Fail ELSE
    LET quoteEntryId == ReadBytes(orderIdOptional.rest, 4) IN IF ~quoteEntryId.ok THEN Fail ELSE
    LET quoteSetId == ReadBytes(quoteEntryId.rest, 2) IN IF ~quoteSetId.ok THEN Fail ELSE
    LET securityId == ReadBytes(quoteSetId.rest, 4) IN IF ~securityId.ok THEN Fail ELSE
    LET quoteSide == ReadBytes(securityId.rest, 1) IN IF ~quoteSide.ok THEN Fail ELSE
    LET quoteEntryRejectReasonOptional == ReadBytes(quoteSide.rest, 1) IN IF ~quoteEntryRejectReasonOptional.ok THEN Fail ELSE
    Ok([ orderIdOptional                |-> orderIdOptional.value,
         quoteEntryId                   |-> quoteEntryId.value,
         quoteSetId                     |-> quoteSetId.value,
         securityId                     |-> securityId.value,
         quoteSide                      |-> quoteSide.value,
         quoteEntryRejectReasonOptional |-> quoteEntryRejectReasonOptional.value ], quoteEntryRejectReasonOptional.rest)

ZeroMassQuoteResponseEntriesGroup ==
    [ orderIdOptional                |-> [i \in 1 .. 8 |-> 0],
      quoteEntryId                   |-> [i \in 1 .. 4 |-> 0],
      quoteSetId                     |-> [i \in 1 .. 2 |-> 0],
      securityId                     |-> [i \in 1 .. 4 |-> 0],
      quoteSide                      |-> [i \in 1 .. 1 |-> 0],
      quoteEntryRejectReasonOptional |-> [i \in 1 .. 1 |-> 0] ]

(* Mass Quote Response Entries Group at zero, then each field in turn at the values it is checked at *)
CheckedMassQuoteResponseEntriesGroup ==
    { ZeroMassQuoteResponseEntriesGroup }
        \cup { [ZeroMassQuoteResponseEntriesGroup EXCEPT !.orderIdOptional = one] : one \in Sample(8) }
        \cup { [ZeroMassQuoteResponseEntriesGroup EXCEPT !.quoteEntryId = one] : one \in Sample(4) }
        \cup { [ZeroMassQuoteResponseEntriesGroup EXCEPT !.quoteSetId = one] : one \in Sample(2) }
        \cup { [ZeroMassQuoteResponseEntriesGroup EXCEPT !.securityId = one] : one \in Sample(4) }
        \cup { [ZeroMassQuoteResponseEntriesGroup EXCEPT !.quoteSide = one] : one \in Sample(1) }
        \cup { [ZeroMassQuoteResponseEntriesGroup EXCEPT !.quoteEntryRejectReasonOptional = one] : one \in Sample(1) }

(* A run of Mass Quote Response Entries Group, written one after another *)
RECURSIVE EncodeMassQuoteResponseEntriesGroupList(_)
EncodeMassQuoteResponseEntriesGroupList(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeMassQuoteResponseEntriesGroup(Head(messages)) \o EncodeMassQuoteResponseEntriesGroupList(Tail(messages))

(* As many Mass Quote Response Entries Group as the field that counts them says *)
RECURSIVE ReadMassQuoteResponseEntriesGroupList(_, _)
ReadMassQuoteResponseEntriesGroupList(bytes, count) ==
    IF count = 0
    THEN Ok(<< >>, bytes)
    ELSE LET one == DecodeMassQuoteResponseEntriesGroup(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadMassQuoteResponseEntriesGroupList(one.rest, count - 1)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Mass Quote Response Entries Group of each kind, for the lists that carry them *)
OneMassQuoteResponseEntriesGroup == { ZeroMassQuoteResponseEntriesGroup }

(***************************************************************************)
(* Mass Quote Response Entries Groups                                      *)
(***************************************************************************)

MassQuoteResponseEntriesGroups ==
    [ blockLength                   : Sample(2),
      massQuoteResponseEntriesGroup : SampleLists(OneMassQuoteResponseEntriesGroup) ]

EncodeMassQuoteResponseEntriesGroups(message) ==
    message.blockLength
        \o EncodeUIntBE(Len(message.massQuoteResponseEntriesGroup), 1)
        \o EncodeMassQuoteResponseEntriesGroupList(message.massQuoteResponseEntriesGroup)

DecodeMassQuoteResponseEntriesGroups(bytes) ==
    LET blockLength == ReadBytes(bytes, 2) IN IF ~blockLength.ok THEN Fail ELSE
    LET numInGroup == ReadUIntBE(blockLength.rest, 1) IN IF ~numInGroup.ok THEN Fail ELSE
    LET massQuoteResponseEntriesGroup == ReadMassQuoteResponseEntriesGroupList(numInGroup.rest, numInGroup.value) IN IF ~massQuoteResponseEntriesGroup.ok THEN Fail ELSE
    Ok([ blockLength                   |-> blockLength.value,
         massQuoteResponseEntriesGroup |-> massQuoteResponseEntriesGroup.value ], massQuoteResponseEntriesGroup.rest)

ZeroMassQuoteResponseEntriesGroups ==
    [ blockLength                   |-> [i \in 1 .. 2 |-> 0],
      massQuoteResponseEntriesGroup |-> << >> ]

(* Mass Quote Response Entries Groups at zero, then each field in turn at the values it is checked at *)
CheckedMassQuoteResponseEntriesGroups ==
    { ZeroMassQuoteResponseEntriesGroups }
        \cup { [ZeroMassQuoteResponseEntriesGroups EXCEPT !.blockLength = one] : one \in Sample(2) }
        \cup { [ZeroMassQuoteResponseEntriesGroups EXCEPT !.massQuoteResponseEntriesGroup = one] : one \in SampleLists(OneMassQuoteResponseEntriesGroup) }

(***************************************************************************)
(* Mass Quote Response                                                     *)
(***************************************************************************)

MassQuoteResponse ==
    [ seqNum                         : Sample(4),
      uuid                           : Sample(8),
      text                           : Sample(256),
      senderId                       : Sample(20),
      partyDetailsListReqId          : Sample(8),
      transactTime                   : Sample(8),
      sendingTimeEpoch               : Sample(8),
      quoteReqIdOptional             : Sample(8),
      location                       : Sample(5),
      quoteId                        : Sample(4),
      quoteRejectReason              : Sample(2),
      quoteAckStatus                 : Sample(1),
      manualOrderIndicator           : Sample(1),
      noProcessedEntries             : Sample(1),
      mmProtectionReset              : Sample(1),
      splitMsg                       : Sample(1),
      liquidityFlag                  : Sample(1),
      shortSaleType                  : Sample(1),
      totNoQuoteEntriesOptional      : Sample(1),
      possRetransFlag                : Sample(1),
      delayToTime                    : Sample(8),
      quoteEntryOpen                 : Sample(1),
      quoteEntryControl              : Sample(1),
      massQuoteResponseEntriesGroups : MassQuoteResponseEntriesGroups ]

EncodeMassQuoteResponse(message) ==
    message.seqNum
        \o message.uuid
        \o message.text
        \o message.senderId
        \o message.partyDetailsListReqId
        \o message.transactTime
        \o message.sendingTimeEpoch
        \o message.quoteReqIdOptional
        \o message.location
        \o message.quoteId
        \o message.quoteRejectReason
        \o message.quoteAckStatus
        \o message.manualOrderIndicator
        \o message.noProcessedEntries
        \o message.mmProtectionReset
        \o message.splitMsg
        \o message.liquidityFlag
        \o message.shortSaleType
        \o message.totNoQuoteEntriesOptional
        \o message.possRetransFlag
        \o message.delayToTime
        \o message.quoteEntryOpen
        \o message.quoteEntryControl
        \o EncodeMassQuoteResponseEntriesGroups(message.massQuoteResponseEntriesGroups)

DecodeMassQuoteResponse(bytes) ==
    LET seqNum == ReadBytes(bytes, 4) IN IF ~seqNum.ok THEN Fail ELSE
    LET uuid == ReadBytes(seqNum.rest, 8) IN IF ~uuid.ok THEN Fail ELSE
    LET text == ReadBytes(uuid.rest, 256) IN IF ~text.ok THEN Fail ELSE
    LET senderId == ReadBytes(text.rest, 20) IN IF ~senderId.ok THEN Fail ELSE
    LET partyDetailsListReqId == ReadBytes(senderId.rest, 8) IN IF ~partyDetailsListReqId.ok THEN Fail ELSE
    LET transactTime == ReadBytes(partyDetailsListReqId.rest, 8) IN IF ~transactTime.ok THEN Fail ELSE
    LET sendingTimeEpoch == ReadBytes(transactTime.rest, 8) IN IF ~sendingTimeEpoch.ok THEN Fail ELSE
    LET quoteReqIdOptional == ReadBytes(sendingTimeEpoch.rest, 8) IN IF ~quoteReqIdOptional.ok THEN Fail ELSE
    LET location == ReadBytes(quoteReqIdOptional.rest, 5) IN IF ~location.ok THEN Fail ELSE
    LET quoteId == ReadBytes(location.rest, 4) IN IF ~quoteId.ok THEN Fail ELSE
    LET quoteRejectReason == ReadBytes(quoteId.rest, 2) IN IF ~quoteRejectReason.ok THEN Fail ELSE
    LET quoteAckStatus == ReadBytes(quoteRejectReason.rest, 1) IN IF ~quoteAckStatus.ok THEN Fail ELSE
    LET manualOrderIndicator == ReadBytes(quoteAckStatus.rest, 1) IN IF ~manualOrderIndicator.ok THEN Fail ELSE
    LET noProcessedEntries == ReadBytes(manualOrderIndicator.rest, 1) IN IF ~noProcessedEntries.ok THEN Fail ELSE
    LET mmProtectionReset == ReadBytes(noProcessedEntries.rest, 1) IN IF ~mmProtectionReset.ok THEN Fail ELSE
    LET splitMsg == ReadBytes(mmProtectionReset.rest, 1) IN IF ~splitMsg.ok THEN Fail ELSE
    LET liquidityFlag == ReadBytes(splitMsg.rest, 1) IN IF ~liquidityFlag.ok THEN Fail ELSE
    LET shortSaleType == ReadBytes(liquidityFlag.rest, 1) IN IF ~shortSaleType.ok THEN Fail ELSE
    LET totNoQuoteEntriesOptional == ReadBytes(shortSaleType.rest, 1) IN IF ~totNoQuoteEntriesOptional.ok THEN Fail ELSE
    LET possRetransFlag == ReadBytes(totNoQuoteEntriesOptional.rest, 1) IN IF ~possRetransFlag.ok THEN Fail ELSE
    LET delayToTime == ReadBytes(possRetransFlag.rest, 8) IN IF ~delayToTime.ok THEN Fail ELSE
    LET quoteEntryOpen == ReadBytes(delayToTime.rest, 1) IN IF ~quoteEntryOpen.ok THEN Fail ELSE
    LET quoteEntryControl == ReadBytes(quoteEntryOpen.rest, 1) IN IF ~quoteEntryControl.ok THEN Fail ELSE
    LET massQuoteResponseEntriesGroups == DecodeMassQuoteResponseEntriesGroups(quoteEntryControl.rest) IN IF ~massQuoteResponseEntriesGroups.ok THEN Fail ELSE
    Ok([ seqNum                         |-> seqNum.value,
         uuid                           |-> uuid.value,
         text                           |-> text.value,
         senderId                       |-> senderId.value,
         partyDetailsListReqId          |-> partyDetailsListReqId.value,
         transactTime                   |-> transactTime.value,
         sendingTimeEpoch               |-> sendingTimeEpoch.value,
         quoteReqIdOptional             |-> quoteReqIdOptional.value,
         location                       |-> location.value,
         quoteId                        |-> quoteId.value,
         quoteRejectReason              |-> quoteRejectReason.value,
         quoteAckStatus                 |-> quoteAckStatus.value,
         manualOrderIndicator           |-> manualOrderIndicator.value,
         noProcessedEntries             |-> noProcessedEntries.value,
         mmProtectionReset              |-> mmProtectionReset.value,
         splitMsg                       |-> splitMsg.value,
         liquidityFlag                  |-> liquidityFlag.value,
         shortSaleType                  |-> shortSaleType.value,
         totNoQuoteEntriesOptional      |-> totNoQuoteEntriesOptional.value,
         possRetransFlag                |-> possRetransFlag.value,
         delayToTime                    |-> delayToTime.value,
         quoteEntryOpen                 |-> quoteEntryOpen.value,
         quoteEntryControl              |-> quoteEntryControl.value,
         massQuoteResponseEntriesGroups |-> massQuoteResponseEntriesGroups.value ], massQuoteResponseEntriesGroups.rest)

ZeroMassQuoteResponse ==
    [ seqNum                         |-> [i \in 1 .. 4 |-> 0],
      uuid                           |-> [i \in 1 .. 8 |-> 0],
      text                           |-> [i \in 1 .. 256 |-> 0],
      senderId                       |-> [i \in 1 .. 20 |-> 0],
      partyDetailsListReqId          |-> [i \in 1 .. 8 |-> 0],
      transactTime                   |-> [i \in 1 .. 8 |-> 0],
      sendingTimeEpoch               |-> [i \in 1 .. 8 |-> 0],
      quoteReqIdOptional             |-> [i \in 1 .. 8 |-> 0],
      location                       |-> [i \in 1 .. 5 |-> 0],
      quoteId                        |-> [i \in 1 .. 4 |-> 0],
      quoteRejectReason              |-> [i \in 1 .. 2 |-> 0],
      quoteAckStatus                 |-> [i \in 1 .. 1 |-> 0],
      manualOrderIndicator           |-> [i \in 1 .. 1 |-> 0],
      noProcessedEntries             |-> [i \in 1 .. 1 |-> 0],
      mmProtectionReset              |-> [i \in 1 .. 1 |-> 0],
      splitMsg                       |-> [i \in 1 .. 1 |-> 0],
      liquidityFlag                  |-> [i \in 1 .. 1 |-> 0],
      shortSaleType                  |-> [i \in 1 .. 1 |-> 0],
      totNoQuoteEntriesOptional      |-> [i \in 1 .. 1 |-> 0],
      possRetransFlag                |-> [i \in 1 .. 1 |-> 0],
      delayToTime                    |-> [i \in 1 .. 8 |-> 0],
      quoteEntryOpen                 |-> [i \in 1 .. 1 |-> 0],
      quoteEntryControl              |-> [i \in 1 .. 1 |-> 0],
      massQuoteResponseEntriesGroups |-> ZeroMassQuoteResponseEntriesGroups ]

(* Mass Quote Response at zero, then each field in turn at the values it is checked at *)
CheckedMassQuoteResponse ==
    { ZeroMassQuoteResponse }
        \cup { [ZeroMassQuoteResponse EXCEPT !.seqNum = one] : one \in Sample(4) }
        \cup { [ZeroMassQuoteResponse EXCEPT !.uuid = one] : one \in Sample(8) }
        \cup { [ZeroMassQuoteResponse EXCEPT !.text = one] : one \in Sample(256) }
        \cup { [ZeroMassQuoteResponse EXCEPT !.senderId = one] : one \in Sample(20) }
        \cup { [ZeroMassQuoteResponse EXCEPT !.partyDetailsListReqId = one] : one \in Sample(8) }
        \cup { [ZeroMassQuoteResponse EXCEPT !.transactTime = one] : one \in Sample(8) }
        \cup { [ZeroMassQuoteResponse EXCEPT !.sendingTimeEpoch = one] : one \in Sample(8) }
        \cup { [ZeroMassQuoteResponse EXCEPT !.quoteReqIdOptional = one] : one \in Sample(8) }
        \cup { [ZeroMassQuoteResponse EXCEPT !.location = one] : one \in Sample(5) }
        \cup { [ZeroMassQuoteResponse EXCEPT !.quoteId = one] : one \in Sample(4) }
        \cup { [ZeroMassQuoteResponse EXCEPT !.quoteRejectReason = one] : one \in Sample(2) }
        \cup { [ZeroMassQuoteResponse EXCEPT !.quoteAckStatus = one] : one \in Sample(1) }
        \cup { [ZeroMassQuoteResponse EXCEPT !.manualOrderIndicator = one] : one \in Sample(1) }
        \cup { [ZeroMassQuoteResponse EXCEPT !.noProcessedEntries = one] : one \in Sample(1) }
        \cup { [ZeroMassQuoteResponse EXCEPT !.mmProtectionReset = one] : one \in Sample(1) }
        \cup { [ZeroMassQuoteResponse EXCEPT !.splitMsg = one] : one \in Sample(1) }
        \cup { [ZeroMassQuoteResponse EXCEPT !.liquidityFlag = one] : one \in Sample(1) }
        \cup { [ZeroMassQuoteResponse EXCEPT !.shortSaleType = one] : one \in Sample(1) }
        \cup { [ZeroMassQuoteResponse EXCEPT !.totNoQuoteEntriesOptional = one] : one \in Sample(1) }
        \cup { [ZeroMassQuoteResponse EXCEPT !.possRetransFlag = one] : one \in Sample(1) }
        \cup { [ZeroMassQuoteResponse EXCEPT !.delayToTime = one] : one \in Sample(8) }
        \cup { [ZeroMassQuoteResponse EXCEPT !.quoteEntryOpen = one] : one \in Sample(1) }
        \cup { [ZeroMassQuoteResponse EXCEPT !.quoteEntryControl = one] : one \in Sample(1) }
        \cup { [ZeroMassQuoteResponse EXCEPT !.massQuoteResponseEntriesGroups = one] : one \in CheckedMassQuoteResponseEntriesGroups }

(***************************************************************************)
(* Server Payload, selected by Template Id                                 *)
(***************************************************************************)

NegotiationResponseCode == 501  \* 0x1f5
NegotiationRejectCode == 502  \* 0x1f6
EstablishmentAckCode == 504  \* 0x1f8
EstablishmentRejectCode == 505  \* 0x1f9
SequenceCode == 506  \* 0x1fa
TerminateCode == 507  \* 0x1fb
RetransmissionCode == 509  \* 0x1fd
RetransmitRejectCode == 510  \* 0x1fe
NotAppliedCode == 513  \* 0x201
PartyDetailsDefinitionRequestAckCode == 519  \* 0x207
BusinessRejectCode == 521  \* 0x209
ExecutionReportNewCode == 522  \* 0x20a
ExecutionReportRejectCode == 523  \* 0x20b
ExecutionReportEliminationCode == 524  \* 0x20c
ExecutionReportTradeOutrightCode == 525  \* 0x20d
ExecutionReportTradeSpreadCode == 526  \* 0x20e
ExecutionReportTradeSpreadLegCode == 527  \* 0x20f
ExecutionReportModifyCode == 531  \* 0x213
ExecutionReportStatusCode == 532  \* 0x214
ExecutionReportCancelCode == 534  \* 0x216
OrderCancelRejectCode == 535  \* 0x217
OrderCancelReplaceRejectCode == 536  \* 0x218
PartyDetailsListReportCode == 538  \* 0x21a
MassQuoteAckCode == 545  \* 0x221
RequestForQuoteAckCode == 546  \* 0x222
ExecutionReportTradeAddendumOutrightCode == 548  \* 0x224
ExecutionReportTradeAddendumSpreadCode == 549  \* 0x225
ExecutionReportTradeAddendumSpreadLegCode == 550  \* 0x226
SecurityDefinitionResponseCode == 561  \* 0x231
OrderMassActionReportCode == 562  \* 0x232
QuoteCancelAckCode == 563  \* 0x233
MassQuoteResponseCode == 571  \* 0x23b

ServerPayload ==
    [ tag : {NegotiationResponseCode}, body : NegotiationResponse ]
        \cup [ tag : {NegotiationRejectCode}, body : NegotiationReject ]
        \cup [ tag : {EstablishmentAckCode}, body : EstablishmentAck ]
        \cup [ tag : {EstablishmentRejectCode}, body : EstablishmentReject ]
        \cup [ tag : {SequenceCode}, body : Sequence ]
        \cup [ tag : {TerminateCode}, body : Terminate ]
        \cup [ tag : {RetransmissionCode}, body : Retransmission ]
        \cup [ tag : {RetransmitRejectCode}, body : RetransmitReject ]
        \cup [ tag : {NotAppliedCode}, body : NotApplied ]
        \cup [ tag : {PartyDetailsDefinitionRequestAckCode}, body : PartyDetailsDefinitionRequestAck ]
        \cup [ tag : {BusinessRejectCode}, body : BusinessReject ]
        \cup [ tag : {ExecutionReportNewCode}, body : ExecutionReportNew ]
        \cup [ tag : {ExecutionReportRejectCode}, body : ExecutionReportReject ]
        \cup [ tag : {ExecutionReportEliminationCode}, body : ExecutionReportElimination ]
        \cup [ tag : {ExecutionReportTradeOutrightCode}, body : ExecutionReportTradeOutright ]
        \cup [ tag : {ExecutionReportTradeSpreadCode}, body : ExecutionReportTradeSpread ]
        \cup [ tag : {ExecutionReportTradeSpreadLegCode}, body : ExecutionReportTradeSpreadLeg ]
        \cup [ tag : {ExecutionReportModifyCode}, body : ExecutionReportModify ]
        \cup [ tag : {ExecutionReportStatusCode}, body : ExecutionReportStatus ]
        \cup [ tag : {ExecutionReportCancelCode}, body : ExecutionReportCancel ]
        \cup [ tag : {OrderCancelRejectCode}, body : OrderCancelReject ]
        \cup [ tag : {OrderCancelReplaceRejectCode}, body : OrderCancelReplaceReject ]
        \cup [ tag : {PartyDetailsListReportCode}, body : PartyDetailsListReport ]
        \cup [ tag : {MassQuoteAckCode}, body : MassQuoteAck ]
        \cup [ tag : {RequestForQuoteAckCode}, body : RequestForQuoteAck ]
        \cup [ tag : {ExecutionReportTradeAddendumOutrightCode}, body : ExecutionReportTradeAddendumOutright ]
        \cup [ tag : {ExecutionReportTradeAddendumSpreadCode}, body : ExecutionReportTradeAddendumSpread ]
        \cup [ tag : {ExecutionReportTradeAddendumSpreadLegCode}, body : ExecutionReportTradeAddendumSpreadLeg ]
        \cup [ tag : {SecurityDefinitionResponseCode}, body : SecurityDefinitionResponse ]
        \cup [ tag : {OrderMassActionReportCode}, body : OrderMassActionReport ]
        \cup [ tag : {QuoteCancelAckCode}, body : QuoteCancelAck ]
        \cup [ tag : {MassQuoteResponseCode}, body : MassQuoteResponse ]

EncodeServerPayload(message) ==
    CASE message.tag = NegotiationResponseCode -> EncodeNegotiationResponse(message.body)
      [] message.tag = NegotiationRejectCode -> EncodeNegotiationReject(message.body)
      [] message.tag = EstablishmentAckCode -> EncodeEstablishmentAck(message.body)
      [] message.tag = EstablishmentRejectCode -> EncodeEstablishmentReject(message.body)
      [] message.tag = SequenceCode -> EncodeSequence(message.body)
      [] message.tag = TerminateCode -> EncodeTerminate(message.body)
      [] message.tag = RetransmissionCode -> EncodeRetransmission(message.body)
      [] message.tag = RetransmitRejectCode -> EncodeRetransmitReject(message.body)
      [] message.tag = NotAppliedCode -> EncodeNotApplied(message.body)
      [] message.tag = PartyDetailsDefinitionRequestAckCode -> EncodePartyDetailsDefinitionRequestAck(message.body)
      [] message.tag = BusinessRejectCode -> EncodeBusinessReject(message.body)
      [] message.tag = ExecutionReportNewCode -> EncodeExecutionReportNew(message.body)
      [] message.tag = ExecutionReportRejectCode -> EncodeExecutionReportReject(message.body)
      [] message.tag = ExecutionReportEliminationCode -> EncodeExecutionReportElimination(message.body)
      [] message.tag = ExecutionReportTradeOutrightCode -> EncodeExecutionReportTradeOutright(message.body)
      [] message.tag = ExecutionReportTradeSpreadCode -> EncodeExecutionReportTradeSpread(message.body)
      [] message.tag = ExecutionReportTradeSpreadLegCode -> EncodeExecutionReportTradeSpreadLeg(message.body)
      [] message.tag = ExecutionReportModifyCode -> EncodeExecutionReportModify(message.body)
      [] message.tag = ExecutionReportStatusCode -> EncodeExecutionReportStatus(message.body)
      [] message.tag = ExecutionReportCancelCode -> EncodeExecutionReportCancel(message.body)
      [] message.tag = OrderCancelRejectCode -> EncodeOrderCancelReject(message.body)
      [] message.tag = OrderCancelReplaceRejectCode -> EncodeOrderCancelReplaceReject(message.body)
      [] message.tag = PartyDetailsListReportCode -> EncodePartyDetailsListReport(message.body)
      [] message.tag = MassQuoteAckCode -> EncodeMassQuoteAck(message.body)
      [] message.tag = RequestForQuoteAckCode -> EncodeRequestForQuoteAck(message.body)
      [] message.tag = ExecutionReportTradeAddendumOutrightCode -> EncodeExecutionReportTradeAddendumOutright(message.body)
      [] message.tag = ExecutionReportTradeAddendumSpreadCode -> EncodeExecutionReportTradeAddendumSpread(message.body)
      [] message.tag = ExecutionReportTradeAddendumSpreadLegCode -> EncodeExecutionReportTradeAddendumSpreadLeg(message.body)
      [] message.tag = SecurityDefinitionResponseCode -> EncodeSecurityDefinitionResponse(message.body)
      [] message.tag = OrderMassActionReportCode -> EncodeOrderMassActionReport(message.body)
      [] message.tag = QuoteCancelAckCode -> EncodeQuoteCancelAck(message.body)
      [] message.tag = MassQuoteResponseCode -> EncodeMassQuoteResponse(message.body)

DecodeServerPayload(tag, bytes) ==
    LET read ==
            CASE tag = NegotiationResponseCode -> DecodeNegotiationResponse(bytes)
              [] tag = NegotiationRejectCode -> DecodeNegotiationReject(bytes)
              [] tag = EstablishmentAckCode -> DecodeEstablishmentAck(bytes)
              [] tag = EstablishmentRejectCode -> DecodeEstablishmentReject(bytes)
              [] tag = SequenceCode -> DecodeSequence(bytes)
              [] tag = TerminateCode -> DecodeTerminate(bytes)
              [] tag = RetransmissionCode -> DecodeRetransmission(bytes)
              [] tag = RetransmitRejectCode -> DecodeRetransmitReject(bytes)
              [] tag = NotAppliedCode -> DecodeNotApplied(bytes)
              [] tag = PartyDetailsDefinitionRequestAckCode -> DecodePartyDetailsDefinitionRequestAck(bytes)
              [] tag = BusinessRejectCode -> DecodeBusinessReject(bytes)
              [] tag = ExecutionReportNewCode -> DecodeExecutionReportNew(bytes)
              [] tag = ExecutionReportRejectCode -> DecodeExecutionReportReject(bytes)
              [] tag = ExecutionReportEliminationCode -> DecodeExecutionReportElimination(bytes)
              [] tag = ExecutionReportTradeOutrightCode -> DecodeExecutionReportTradeOutright(bytes)
              [] tag = ExecutionReportTradeSpreadCode -> DecodeExecutionReportTradeSpread(bytes)
              [] tag = ExecutionReportTradeSpreadLegCode -> DecodeExecutionReportTradeSpreadLeg(bytes)
              [] tag = ExecutionReportModifyCode -> DecodeExecutionReportModify(bytes)
              [] tag = ExecutionReportStatusCode -> DecodeExecutionReportStatus(bytes)
              [] tag = ExecutionReportCancelCode -> DecodeExecutionReportCancel(bytes)
              [] tag = OrderCancelRejectCode -> DecodeOrderCancelReject(bytes)
              [] tag = OrderCancelReplaceRejectCode -> DecodeOrderCancelReplaceReject(bytes)
              [] tag = PartyDetailsListReportCode -> DecodePartyDetailsListReport(bytes)
              [] tag = MassQuoteAckCode -> DecodeMassQuoteAck(bytes)
              [] tag = RequestForQuoteAckCode -> DecodeRequestForQuoteAck(bytes)
              [] tag = ExecutionReportTradeAddendumOutrightCode -> DecodeExecutionReportTradeAddendumOutright(bytes)
              [] tag = ExecutionReportTradeAddendumSpreadCode -> DecodeExecutionReportTradeAddendumSpread(bytes)
              [] tag = ExecutionReportTradeAddendumSpreadLegCode -> DecodeExecutionReportTradeAddendumSpreadLeg(bytes)
              [] tag = SecurityDefinitionResponseCode -> DecodeSecurityDefinitionResponse(bytes)
              [] tag = OrderMassActionReportCode -> DecodeOrderMassActionReport(bytes)
              [] tag = QuoteCancelAckCode -> DecodeQuoteCancelAck(bytes)
              [] tag = MassQuoteResponseCode -> DecodeMassQuoteResponse(bytes)
              [] OTHER -> Fail
    IN  IF ~read.ok THEN Fail ELSE Ok([tag |-> tag, body |-> read.value], read.rest)

ZeroServerPayload == [tag |-> NegotiationResponseCode, body |-> ZeroNegotiationResponse]

(* Each Server Payload in turn, at the values the message it names is checked at *)
CheckedServerPayload ==
    { [tag |-> NegotiationResponseCode, body |-> one] : one \in CheckedNegotiationResponse }
        \cup { [tag |-> NegotiationRejectCode, body |-> one] : one \in CheckedNegotiationReject }
        \cup { [tag |-> EstablishmentAckCode, body |-> one] : one \in CheckedEstablishmentAck }
        \cup { [tag |-> EstablishmentRejectCode, body |-> one] : one \in CheckedEstablishmentReject }
        \cup { [tag |-> SequenceCode, body |-> one] : one \in CheckedSequence }
        \cup { [tag |-> TerminateCode, body |-> one] : one \in CheckedTerminate }
        \cup { [tag |-> RetransmissionCode, body |-> one] : one \in CheckedRetransmission }
        \cup { [tag |-> RetransmitRejectCode, body |-> one] : one \in CheckedRetransmitReject }
        \cup { [tag |-> NotAppliedCode, body |-> one] : one \in CheckedNotApplied }
        \cup { [tag |-> PartyDetailsDefinitionRequestAckCode, body |-> one] : one \in CheckedPartyDetailsDefinitionRequestAck }
        \cup { [tag |-> BusinessRejectCode, body |-> one] : one \in CheckedBusinessReject }
        \cup { [tag |-> ExecutionReportNewCode, body |-> one] : one \in CheckedExecutionReportNew }
        \cup { [tag |-> ExecutionReportRejectCode, body |-> one] : one \in CheckedExecutionReportReject }
        \cup { [tag |-> ExecutionReportEliminationCode, body |-> one] : one \in CheckedExecutionReportElimination }
        \cup { [tag |-> ExecutionReportTradeOutrightCode, body |-> one] : one \in CheckedExecutionReportTradeOutright }
        \cup { [tag |-> ExecutionReportTradeSpreadCode, body |-> one] : one \in CheckedExecutionReportTradeSpread }
        \cup { [tag |-> ExecutionReportTradeSpreadLegCode, body |-> one] : one \in CheckedExecutionReportTradeSpreadLeg }
        \cup { [tag |-> ExecutionReportModifyCode, body |-> one] : one \in CheckedExecutionReportModify }
        \cup { [tag |-> ExecutionReportStatusCode, body |-> one] : one \in CheckedExecutionReportStatus }
        \cup { [tag |-> ExecutionReportCancelCode, body |-> one] : one \in CheckedExecutionReportCancel }
        \cup { [tag |-> OrderCancelRejectCode, body |-> one] : one \in CheckedOrderCancelReject }
        \cup { [tag |-> OrderCancelReplaceRejectCode, body |-> one] : one \in CheckedOrderCancelReplaceReject }
        \cup { [tag |-> PartyDetailsListReportCode, body |-> one] : one \in CheckedPartyDetailsListReport }
        \cup { [tag |-> MassQuoteAckCode, body |-> one] : one \in CheckedMassQuoteAck }
        \cup { [tag |-> RequestForQuoteAckCode, body |-> one] : one \in CheckedRequestForQuoteAck }
        \cup { [tag |-> ExecutionReportTradeAddendumOutrightCode, body |-> one] : one \in CheckedExecutionReportTradeAddendumOutright }
        \cup { [tag |-> ExecutionReportTradeAddendumSpreadCode, body |-> one] : one \in CheckedExecutionReportTradeAddendumSpread }
        \cup { [tag |-> ExecutionReportTradeAddendumSpreadLegCode, body |-> one] : one \in CheckedExecutionReportTradeAddendumSpreadLeg }
        \cup { [tag |-> SecurityDefinitionResponseCode, body |-> one] : one \in CheckedSecurityDefinitionResponse }
        \cup { [tag |-> OrderMassActionReportCode, body |-> one] : one \in CheckedOrderMassActionReport }
        \cup { [tag |-> QuoteCancelAckCode, body |-> one] : one \in CheckedQuoteCancelAck }
        \cup { [tag |-> MassQuoteResponseCode, body |-> one] : one \in CheckedMassQuoteResponse }

(***************************************************************************)
(* Server Simple Open Frame, framed by Message Length                      *)
(***************************************************************************)

ServerSimpleOpenFrame ==
    [ encodingType  : Sample(2),
      blockLength   : Sample(2),
      schemaId      : Sample(2),
      version       : Sample(2),
      serverPayload : ServerPayload ]

EncodeServerSimpleOpenFrameBody(message) ==
    message.encodingType
        \o message.blockLength
        \o EncodeUIntLE(message.serverPayload.tag, 2)
        \o message.schemaId
        \o message.version
        \o EncodeServerPayload(message.serverPayload)

(* Message Length counts the bytes it frames, so it is written from them *)
EncodeServerSimpleOpenFrame(message) ==
    LET body == EncodeServerSimpleOpenFrameBody(message)
    IN  EncodeUIntLE(Len(body) + 2, 2) \o body

DecodeServerSimpleOpenFrameBody(bytes) ==
    LET encodingType == ReadBytes(bytes, 2) IN IF ~encodingType.ok THEN Fail ELSE
    LET blockLength == ReadBytes(encodingType.rest, 2) IN IF ~blockLength.ok THEN Fail ELSE
    LET templateId == ReadUIntLE(blockLength.rest, 2) IN IF ~templateId.ok THEN Fail ELSE
    LET schemaId == ReadBytes(templateId.rest, 2) IN IF ~schemaId.ok THEN Fail ELSE
    LET version == ReadBytes(schemaId.rest, 2) IN IF ~version.ok THEN Fail ELSE
    LET serverPayload == DecodeServerPayload(templateId.value, version.rest) IN IF ~serverPayload.ok THEN Fail ELSE
    Ok([ encodingType  |-> encodingType.value,
         blockLength   |-> blockLength.value,
         schemaId      |-> schemaId.value,
         version       |-> version.value,
         serverPayload |-> serverPayload.value ], serverPayload.rest)

DecodeServerSimpleOpenFrame(bytes) ==
    LET length == ReadUIntLE(bytes, 2) IN IF ~length.ok THEN Fail ELSE
    LET size == length.value - 2 IN
    IF size < 0 \/ Len(length.rest) < size THEN Fail ELSE
    LET framed == SubSeq(length.rest, 1, size)
        beyond == SubSeq(length.rest, size + 1, Len(length.rest))
        body   == DecodeServerSimpleOpenFrameBody(framed)
    IN  IF ~body.ok \/ body.rest # << >> THEN Fail ELSE
    Ok(body.value, beyond)

ZeroServerSimpleOpenFrame ==
    [ encodingType  |-> [i \in 1 .. 2 |-> 0],
      blockLength   |-> [i \in 1 .. 2 |-> 0],
      schemaId      |-> [i \in 1 .. 2 |-> 0],
      version       |-> [i \in 1 .. 2 |-> 0],
      serverPayload |-> ZeroServerPayload ]

(* Server Simple Open Frame at zero, then each field in turn at the values it is checked at *)
CheckedServerSimpleOpenFrame ==
    { ZeroServerSimpleOpenFrame }
        \cup { [ZeroServerSimpleOpenFrame EXCEPT !.encodingType = one] : one \in Sample(2) }
        \cup { [ZeroServerSimpleOpenFrame EXCEPT !.blockLength = one] : one \in Sample(2) }
        \cup { [ZeroServerSimpleOpenFrame EXCEPT !.schemaId = one] : one \in Sample(2) }
        \cup { [ZeroServerSimpleOpenFrame EXCEPT !.version = one] : one \in Sample(2) }
        \cup { [ZeroServerSimpleOpenFrame EXCEPT !.serverPayload = one] : one \in CheckedServerPayload }

(* A run of Server Simple Open Frame, written one after another *)
RECURSIVE EncodeServerSimpleOpenFrameList(_)
EncodeServerSimpleOpenFrameList(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeServerSimpleOpenFrame(Head(messages)) \o EncodeServerSimpleOpenFrameList(Tail(messages))

(* As many Server Simple Open Frame as the bytes hold, which is what its payload rule states. *)
(* Each one takes bytes off the reader, so the run ends where the data does. *)
RECURSIVE ReadServerSimpleOpenFrameAll(_)
ReadServerSimpleOpenFrameAll(bytes) ==
    IF bytes = << >>
    THEN Ok(<< >>, << >>)
    ELSE LET one == DecodeServerSimpleOpenFrame(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadServerSimpleOpenFrameAll(one.rest)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Server Simple Open Frame of each kind, for the lists that carry them *)
OneServerSimpleOpenFrame ==
    { [ZeroServerSimpleOpenFrame EXCEPT !.serverPayload = [tag |-> NegotiationResponseCode, body |-> ZeroNegotiationResponse]],
      [ZeroServerSimpleOpenFrame EXCEPT !.serverPayload = [tag |-> NegotiationRejectCode, body |-> ZeroNegotiationReject]],
      [ZeroServerSimpleOpenFrame EXCEPT !.serverPayload = [tag |-> EstablishmentAckCode, body |-> ZeroEstablishmentAck]],
      [ZeroServerSimpleOpenFrame EXCEPT !.serverPayload = [tag |-> EstablishmentRejectCode, body |-> ZeroEstablishmentReject]],
      [ZeroServerSimpleOpenFrame EXCEPT !.serverPayload = [tag |-> SequenceCode, body |-> ZeroSequence]],
      [ZeroServerSimpleOpenFrame EXCEPT !.serverPayload = [tag |-> TerminateCode, body |-> ZeroTerminate]],
      [ZeroServerSimpleOpenFrame EXCEPT !.serverPayload = [tag |-> RetransmissionCode, body |-> ZeroRetransmission]],
      [ZeroServerSimpleOpenFrame EXCEPT !.serverPayload = [tag |-> RetransmitRejectCode, body |-> ZeroRetransmitReject]],
      [ZeroServerSimpleOpenFrame EXCEPT !.serverPayload = [tag |-> NotAppliedCode, body |-> ZeroNotApplied]],
      [ZeroServerSimpleOpenFrame EXCEPT !.serverPayload = [tag |-> PartyDetailsDefinitionRequestAckCode, body |-> ZeroPartyDetailsDefinitionRequestAck]],
      [ZeroServerSimpleOpenFrame EXCEPT !.serverPayload = [tag |-> BusinessRejectCode, body |-> ZeroBusinessReject]],
      [ZeroServerSimpleOpenFrame EXCEPT !.serverPayload = [tag |-> ExecutionReportNewCode, body |-> ZeroExecutionReportNew]],
      [ZeroServerSimpleOpenFrame EXCEPT !.serverPayload = [tag |-> ExecutionReportRejectCode, body |-> ZeroExecutionReportReject]],
      [ZeroServerSimpleOpenFrame EXCEPT !.serverPayload = [tag |-> ExecutionReportEliminationCode, body |-> ZeroExecutionReportElimination]],
      [ZeroServerSimpleOpenFrame EXCEPT !.serverPayload = [tag |-> ExecutionReportTradeOutrightCode, body |-> ZeroExecutionReportTradeOutright]],
      [ZeroServerSimpleOpenFrame EXCEPT !.serverPayload = [tag |-> ExecutionReportTradeSpreadCode, body |-> ZeroExecutionReportTradeSpread]],
      [ZeroServerSimpleOpenFrame EXCEPT !.serverPayload = [tag |-> ExecutionReportTradeSpreadLegCode, body |-> ZeroExecutionReportTradeSpreadLeg]],
      [ZeroServerSimpleOpenFrame EXCEPT !.serverPayload = [tag |-> ExecutionReportModifyCode, body |-> ZeroExecutionReportModify]],
      [ZeroServerSimpleOpenFrame EXCEPT !.serverPayload = [tag |-> ExecutionReportStatusCode, body |-> ZeroExecutionReportStatus]],
      [ZeroServerSimpleOpenFrame EXCEPT !.serverPayload = [tag |-> ExecutionReportCancelCode, body |-> ZeroExecutionReportCancel]],
      [ZeroServerSimpleOpenFrame EXCEPT !.serverPayload = [tag |-> OrderCancelRejectCode, body |-> ZeroOrderCancelReject]],
      [ZeroServerSimpleOpenFrame EXCEPT !.serverPayload = [tag |-> OrderCancelReplaceRejectCode, body |-> ZeroOrderCancelReplaceReject]],
      [ZeroServerSimpleOpenFrame EXCEPT !.serverPayload = [tag |-> PartyDetailsListReportCode, body |-> ZeroPartyDetailsListReport]],
      [ZeroServerSimpleOpenFrame EXCEPT !.serverPayload = [tag |-> MassQuoteAckCode, body |-> ZeroMassQuoteAck]],
      [ZeroServerSimpleOpenFrame EXCEPT !.serverPayload = [tag |-> RequestForQuoteAckCode, body |-> ZeroRequestForQuoteAck]],
      [ZeroServerSimpleOpenFrame EXCEPT !.serverPayload = [tag |-> ExecutionReportTradeAddendumOutrightCode, body |-> ZeroExecutionReportTradeAddendumOutright]],
      [ZeroServerSimpleOpenFrame EXCEPT !.serverPayload = [tag |-> ExecutionReportTradeAddendumSpreadCode, body |-> ZeroExecutionReportTradeAddendumSpread]],
      [ZeroServerSimpleOpenFrame EXCEPT !.serverPayload = [tag |-> ExecutionReportTradeAddendumSpreadLegCode, body |-> ZeroExecutionReportTradeAddendumSpreadLeg]],
      [ZeroServerSimpleOpenFrame EXCEPT !.serverPayload = [tag |-> SecurityDefinitionResponseCode, body |-> ZeroSecurityDefinitionResponse]],
      [ZeroServerSimpleOpenFrame EXCEPT !.serverPayload = [tag |-> OrderMassActionReportCode, body |-> ZeroOrderMassActionReport]],
      [ZeroServerSimpleOpenFrame EXCEPT !.serverPayload = [tag |-> QuoteCancelAckCode, body |-> ZeroQuoteCancelAck]],
      [ZeroServerSimpleOpenFrame EXCEPT !.serverPayload = [tag |-> MassQuoteResponseCode, body |-> ZeroMassQuoteResponse]] }

(***************************************************************************)
(* Server Packet                                                           *)
(***************************************************************************)

ServerPacket ==
    [ serverSimpleOpenFrame : SampleLists(OneServerSimpleOpenFrame) ]

EncodeServerPacket(message) ==
    EncodeServerSimpleOpenFrameList(message.serverSimpleOpenFrame)

DecodeServerPacket(bytes) ==
    LET serverSimpleOpenFrame == ReadServerSimpleOpenFrameAll(bytes) IN IF ~serverSimpleOpenFrame.ok THEN Fail ELSE
    Ok([ serverSimpleOpenFrame |-> serverSimpleOpenFrame.value ], serverSimpleOpenFrame.rest)

ZeroServerPacket ==
    [ serverSimpleOpenFrame |-> << >> ]

(* Server Packet at zero, then each field in turn at the values it is checked at *)
CheckedServerPacket ==
    { ZeroServerPacket }
        \cup { [ZeroServerPacket EXCEPT !.serverSimpleOpenFrame = one] : one \in SampleLists(OneServerSimpleOpenFrame) }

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

(* Every Credentials decodes back to what was encoded, and leaves nothing over *)
RoundTripCredentials ==
    \A message \in CheckedCredentials :
        LET read == DecodeCredentials(EncodeCredentials(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Negotiation Response decodes back to what was encoded, and leaves nothing over *)
RoundTripNegotiationResponse ==
    \A message \in CheckedNegotiationResponse :
        LET read == DecodeNegotiationResponse(EncodeNegotiationResponse(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Negotiation Reject decodes back to what was encoded, and leaves nothing over *)
RoundTripNegotiationReject ==
    \A message \in CheckedNegotiationReject :
        LET read == DecodeNegotiationReject(EncodeNegotiationReject(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Establishment Ack decodes back to what was encoded, and leaves nothing over *)
RoundTripEstablishmentAck ==
    \A message \in CheckedEstablishmentAck :
        LET read == DecodeEstablishmentAck(EncodeEstablishmentAck(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Establishment Reject decodes back to what was encoded, and leaves nothing over *)
RoundTripEstablishmentReject ==
    \A message \in CheckedEstablishmentReject :
        LET read == DecodeEstablishmentReject(EncodeEstablishmentReject(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Sequence decodes back to what was encoded, and leaves nothing over *)
RoundTripSequence ==
    \A message \in CheckedSequence :
        LET read == DecodeSequence(EncodeSequence(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Terminate decodes back to what was encoded, and leaves nothing over *)
RoundTripTerminate ==
    \A message \in CheckedTerminate :
        LET read == DecodeTerminate(EncodeTerminate(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Retransmission decodes back to what was encoded, and leaves nothing over *)
RoundTripRetransmission ==
    \A message \in CheckedRetransmission :
        LET read == DecodeRetransmission(EncodeRetransmission(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Retransmit Reject decodes back to what was encoded, and leaves nothing over *)
RoundTripRetransmitReject ==
    \A message \in CheckedRetransmitReject :
        LET read == DecodeRetransmitReject(EncodeRetransmitReject(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Not Applied decodes back to what was encoded, and leaves nothing over *)
RoundTripNotApplied ==
    \A message \in CheckedNotApplied :
        LET read == DecodeNotApplied(EncodeNotApplied(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Party Details Group decodes back to what was encoded, and leaves nothing over *)
RoundTripPartyDetailsGroup ==
    \A message \in CheckedPartyDetailsGroup :
        LET read == DecodePartyDetailsGroup(EncodePartyDetailsGroup(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Party Details Groups decodes back to what was encoded, and leaves nothing over *)
RoundTripPartyDetailsGroups ==
    \A message \in CheckedPartyDetailsGroups :
        LET read == DecodePartyDetailsGroups(EncodePartyDetailsGroups(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Trd Reg Publications Group decodes back to what was encoded, and leaves nothing over *)
RoundTripTrdRegPublicationsGroup ==
    \A message \in CheckedTrdRegPublicationsGroup :
        LET read == DecodeTrdRegPublicationsGroup(EncodeTrdRegPublicationsGroup(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Trd Reg Publications Groups decodes back to what was encoded, and leaves nothing over *)
RoundTripTrdRegPublicationsGroups ==
    \A message \in CheckedTrdRegPublicationsGroups :
        LET read == DecodeTrdRegPublicationsGroups(EncodeTrdRegPublicationsGroups(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Party Details Definition Request Ack decodes back to what was encoded, and leaves nothing over *)
RoundTripPartyDetailsDefinitionRequestAck ==
    \A message \in CheckedPartyDetailsDefinitionRequestAck :
        LET read == DecodePartyDetailsDefinitionRequestAck(EncodePartyDetailsDefinitionRequestAck(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Business Reject decodes back to what was encoded, and leaves nothing over *)
RoundTripBusinessReject ==
    \A message \in CheckedBusinessReject :
        LET read == DecodeBusinessReject(EncodeBusinessReject(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Execution Report New decodes back to what was encoded, and leaves nothing over *)
RoundTripExecutionReportNew ==
    \A message \in CheckedExecutionReportNew :
        LET read == DecodeExecutionReportNew(EncodeExecutionReportNew(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Execution Report Reject decodes back to what was encoded, and leaves nothing over *)
RoundTripExecutionReportReject ==
    \A message \in CheckedExecutionReportReject :
        LET read == DecodeExecutionReportReject(EncodeExecutionReportReject(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Execution Report Elimination decodes back to what was encoded, and leaves nothing over *)
RoundTripExecutionReportElimination ==
    \A message \in CheckedExecutionReportElimination :
        LET read == DecodeExecutionReportElimination(EncodeExecutionReportElimination(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Calculated Ccy Last Qty decodes back to what was encoded, and leaves nothing over *)
RoundTripCalculatedCcyLastQty ==
    \A message \in CheckedCalculatedCcyLastQty :
        LET read == DecodeCalculatedCcyLastQty(EncodeCalculatedCcyLastQty(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Gross Trade Amt decodes back to what was encoded, and leaves nothing over *)
RoundTripGrossTradeAmt ==
    \A message \in CheckedGrossTradeAmt :
        LET read == DecodeGrossTradeAmt(EncodeGrossTradeAmt(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Fills Group decodes back to what was encoded, and leaves nothing over *)
RoundTripFillsGroup ==
    \A message \in CheckedFillsGroup :
        LET read == DecodeFillsGroup(EncodeFillsGroup(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Fills Groups decodes back to what was encoded, and leaves nothing over *)
RoundTripFillsGroups ==
    \A message \in CheckedFillsGroups :
        LET read == DecodeFillsGroups(EncodeFillsGroups(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Contra Gross Trade Amt decodes back to what was encoded, and leaves nothing over *)
RoundTripContraGrossTradeAmt ==
    \A message \in CheckedContraGrossTradeAmt :
        LET read == DecodeContraGrossTradeAmt(EncodeContraGrossTradeAmt(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Contra Calculated Ccy Last Qty decodes back to what was encoded, and leaves nothing over *)
RoundTripContraCalculatedCcyLastQty ==
    \A message \in CheckedContraCalculatedCcyLastQty :
        LET read == DecodeContraCalculatedCcyLastQty(EncodeContraCalculatedCcyLastQty(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Outright Order Events Group decodes back to what was encoded, and leaves nothing over *)
RoundTripOutrightOrderEventsGroup ==
    \A message \in CheckedOutrightOrderEventsGroup :
        LET read == DecodeOutrightOrderEventsGroup(EncodeOutrightOrderEventsGroup(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Outright Order Events Groups decodes back to what was encoded, and leaves nothing over *)
RoundTripOutrightOrderEventsGroups ==
    \A message \in CheckedOutrightOrderEventsGroups :
        LET read == DecodeOutrightOrderEventsGroups(EncodeOutrightOrderEventsGroups(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Execution Report Trade Outright decodes back to what was encoded, and leaves nothing over *)
RoundTripExecutionReportTradeOutright ==
    \A message \in CheckedExecutionReportTradeOutright :
        LET read == DecodeExecutionReportTradeOutright(EncodeExecutionReportTradeOutright(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Fills Group decodes back to what was encoded, and leaves nothing over *)
RoundTripFillsGroup2 ==
    \A message \in CheckedFillsGroup2 :
        LET read == DecodeFillsGroup2(EncodeFillsGroup2(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Fills Groups decodes back to what was encoded, and leaves nothing over *)
RoundTripFillsGroups2 ==
    \A message \in CheckedFillsGroups2 :
        LET read == DecodeFillsGroups2(EncodeFillsGroups2(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Trade Legs Group decodes back to what was encoded, and leaves nothing over *)
RoundTripTradeLegsGroup ==
    \A message \in CheckedTradeLegsGroup :
        LET read == DecodeTradeLegsGroup(EncodeTradeLegsGroup(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Trade Legs Groups decodes back to what was encoded, and leaves nothing over *)
RoundTripTradeLegsGroups ==
    \A message \in CheckedTradeLegsGroups :
        LET read == DecodeTradeLegsGroups(EncodeTradeLegsGroups(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Spread Order Events Group decodes back to what was encoded, and leaves nothing over *)
RoundTripSpreadOrderEventsGroup ==
    \A message \in CheckedSpreadOrderEventsGroup :
        LET read == DecodeSpreadOrderEventsGroup(EncodeSpreadOrderEventsGroup(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Spread Order Events Groups decodes back to what was encoded, and leaves nothing over *)
RoundTripSpreadOrderEventsGroups ==
    \A message \in CheckedSpreadOrderEventsGroups :
        LET read == DecodeSpreadOrderEventsGroups(EncodeSpreadOrderEventsGroups(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Execution Report Trade Spread decodes back to what was encoded, and leaves nothing over *)
RoundTripExecutionReportTradeSpread ==
    \A message \in CheckedExecutionReportTradeSpread :
        LET read == DecodeExecutionReportTradeSpread(EncodeExecutionReportTradeSpread(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Volatility decodes back to what was encoded, and leaves nothing over *)
RoundTripVolatility ==
    \A message \in CheckedVolatility :
        LET read == DecodeVolatility(EncodeVolatility(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Option Delta decodes back to what was encoded, and leaves nothing over *)
RoundTripOptionDelta ==
    \A message \in CheckedOptionDelta :
        LET read == DecodeOptionDelta(EncodeOptionDelta(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Time To Expiration decodes back to what was encoded, and leaves nothing over *)
RoundTripTimeToExpiration ==
    \A message \in CheckedTimeToExpiration :
        LET read == DecodeTimeToExpiration(EncodeTimeToExpiration(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Risk Free Rate decodes back to what was encoded, and leaves nothing over *)
RoundTripRiskFreeRate ==
    \A message \in CheckedRiskFreeRate :
        LET read == DecodeRiskFreeRate(EncodeRiskFreeRate(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Calculated Ccy Last Qty decodes back to what was encoded, and leaves nothing over *)
RoundTripCalculatedCcyLastQty2 ==
    \A message \in CheckedCalculatedCcyLastQty2 :
        LET read == DecodeCalculatedCcyLastQty2(EncodeCalculatedCcyLastQty2(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Gross Trade Amt decodes back to what was encoded, and leaves nothing over *)
RoundTripGrossTradeAmt2 ==
    \A message \in CheckedGrossTradeAmt2 :
        LET read == DecodeGrossTradeAmt2(EncodeGrossTradeAmt2(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Fills Group decodes back to what was encoded, and leaves nothing over *)
RoundTripFillsGroup3 ==
    \A message \in CheckedFillsGroup3 :
        LET read == DecodeFillsGroup3(EncodeFillsGroup3(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Fills Groups decodes back to what was encoded, and leaves nothing over *)
RoundTripFillsGroups3 ==
    \A message \in CheckedFillsGroups3 :
        LET read == DecodeFillsGroups3(EncodeFillsGroups3(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Contra Gross Trade Amt decodes back to what was encoded, and leaves nothing over *)
RoundTripContraGrossTradeAmt2 ==
    \A message \in CheckedContraGrossTradeAmt2 :
        LET read == DecodeContraGrossTradeAmt2(EncodeContraGrossTradeAmt2(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Contra Calculated Ccy Last Qty decodes back to what was encoded, and leaves nothing over *)
RoundTripContraCalculatedCcyLastQty2 ==
    \A message \in CheckedContraCalculatedCcyLastQty2 :
        LET read == DecodeContraCalculatedCcyLastQty2(EncodeContraCalculatedCcyLastQty2(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Spread Leg Order Events Group decodes back to what was encoded, and leaves nothing over *)
RoundTripSpreadLegOrderEventsGroup ==
    \A message \in CheckedSpreadLegOrderEventsGroup :
        LET read == DecodeSpreadLegOrderEventsGroup(EncodeSpreadLegOrderEventsGroup(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Spread Leg Order Events Groups decodes back to what was encoded, and leaves nothing over *)
RoundTripSpreadLegOrderEventsGroups ==
    \A message \in CheckedSpreadLegOrderEventsGroups :
        LET read == DecodeSpreadLegOrderEventsGroups(EncodeSpreadLegOrderEventsGroups(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Execution Report Trade Spread Leg decodes back to what was encoded, and leaves nothing over *)
RoundTripExecutionReportTradeSpreadLeg ==
    \A message \in CheckedExecutionReportTradeSpreadLeg :
        LET read == DecodeExecutionReportTradeSpreadLeg(EncodeExecutionReportTradeSpreadLeg(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Execution Report Modify decodes back to what was encoded, and leaves nothing over *)
RoundTripExecutionReportModify ==
    \A message \in CheckedExecutionReportModify :
        LET read == DecodeExecutionReportModify(EncodeExecutionReportModify(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Execution Report Status decodes back to what was encoded, and leaves nothing over *)
RoundTripExecutionReportStatus ==
    \A message \in CheckedExecutionReportStatus :
        LET read == DecodeExecutionReportStatus(EncodeExecutionReportStatus(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Execution Report Cancel decodes back to what was encoded, and leaves nothing over *)
RoundTripExecutionReportCancel ==
    \A message \in CheckedExecutionReportCancel :
        LET read == DecodeExecutionReportCancel(EncodeExecutionReportCancel(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Order Cancel Reject decodes back to what was encoded, and leaves nothing over *)
RoundTripOrderCancelReject ==
    \A message \in CheckedOrderCancelReject :
        LET read == DecodeOrderCancelReject(EncodeOrderCancelReject(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Order Cancel Replace Reject decodes back to what was encoded, and leaves nothing over *)
RoundTripOrderCancelReplaceReject ==
    \A message \in CheckedOrderCancelReplaceReject :
        LET read == DecodeOrderCancelReplaceReject(EncodeOrderCancelReplaceReject(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Party Details Group decodes back to what was encoded, and leaves nothing over *)
RoundTripPartyDetailsGroup2 ==
    \A message \in CheckedPartyDetailsGroup2 :
        LET read == DecodePartyDetailsGroup2(EncodePartyDetailsGroup2(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Party Details Groups decodes back to what was encoded, and leaves nothing over *)
RoundTripPartyDetailsGroups2 ==
    \A message \in CheckedPartyDetailsGroups2 :
        LET read == DecodePartyDetailsGroups2(EncodePartyDetailsGroups2(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Trd Reg Publications Group decodes back to what was encoded, and leaves nothing over *)
RoundTripTrdRegPublicationsGroup2 ==
    \A message \in CheckedTrdRegPublicationsGroup2 :
        LET read == DecodeTrdRegPublicationsGroup2(EncodeTrdRegPublicationsGroup2(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Trd Reg Publications Groups decodes back to what was encoded, and leaves nothing over *)
RoundTripTrdRegPublicationsGroups2 ==
    \A message \in CheckedTrdRegPublicationsGroups2 :
        LET read == DecodeTrdRegPublicationsGroups2(EncodeTrdRegPublicationsGroups2(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Party Details List Report decodes back to what was encoded, and leaves nothing over *)
RoundTripPartyDetailsListReport ==
    \A message \in CheckedPartyDetailsListReport :
        LET read == DecodePartyDetailsListReport(EncodePartyDetailsListReport(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Quote Ack Entries Group decodes back to what was encoded, and leaves nothing over *)
RoundTripQuoteAckEntriesGroup ==
    \A message \in CheckedQuoteAckEntriesGroup :
        LET read == DecodeQuoteAckEntriesGroup(EncodeQuoteAckEntriesGroup(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Quote Ack Entries Groups decodes back to what was encoded, and leaves nothing over *)
RoundTripQuoteAckEntriesGroups ==
    \A message \in CheckedQuoteAckEntriesGroups :
        LET read == DecodeQuoteAckEntriesGroups(EncodeQuoteAckEntriesGroups(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Mass Quote Ack decodes back to what was encoded, and leaves nothing over *)
RoundTripMassQuoteAck ==
    \A message \in CheckedMassQuoteAck :
        LET read == DecodeMassQuoteAck(EncodeMassQuoteAck(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Request For Quote Ack decodes back to what was encoded, and leaves nothing over *)
RoundTripRequestForQuoteAck ==
    \A message \in CheckedRequestForQuoteAck :
        LET read == DecodeRequestForQuoteAck(EncodeRequestForQuoteAck(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Calculated Ccy Last Qty decodes back to what was encoded, and leaves nothing over *)
RoundTripCalculatedCcyLastQty3 ==
    \A message \in CheckedCalculatedCcyLastQty3 :
        LET read == DecodeCalculatedCcyLastQty3(EncodeCalculatedCcyLastQty3(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Gross Trade Amt decodes back to what was encoded, and leaves nothing over *)
RoundTripGrossTradeAmt3 ==
    \A message \in CheckedGrossTradeAmt3 :
        LET read == DecodeGrossTradeAmt3(EncodeGrossTradeAmt3(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Fills Group decodes back to what was encoded, and leaves nothing over *)
RoundTripFillsGroup4 ==
    \A message \in CheckedFillsGroup4 :
        LET read == DecodeFillsGroup4(EncodeFillsGroup4(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Fills Groups decodes back to what was encoded, and leaves nothing over *)
RoundTripFillsGroups4 ==
    \A message \in CheckedFillsGroups4 :
        LET read == DecodeFillsGroups4(EncodeFillsGroups4(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Contra Gross Trade Amt decodes back to what was encoded, and leaves nothing over *)
RoundTripContraGrossTradeAmt3 ==
    \A message \in CheckedContraGrossTradeAmt3 :
        LET read == DecodeContraGrossTradeAmt3(EncodeContraGrossTradeAmt3(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Contra Calculated Ccy Last Qty decodes back to what was encoded, and leaves nothing over *)
RoundTripContraCalculatedCcyLastQty3 ==
    \A message \in CheckedContraCalculatedCcyLastQty3 :
        LET read == DecodeContraCalculatedCcyLastQty3(EncodeContraCalculatedCcyLastQty3(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Outright Trade Events Group decodes back to what was encoded, and leaves nothing over *)
RoundTripOutrightTradeEventsGroup ==
    \A message \in CheckedOutrightTradeEventsGroup :
        LET read == DecodeOutrightTradeEventsGroup(EncodeOutrightTradeEventsGroup(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Outright Trade Events Groups decodes back to what was encoded, and leaves nothing over *)
RoundTripOutrightTradeEventsGroups ==
    \A message \in CheckedOutrightTradeEventsGroups :
        LET read == DecodeOutrightTradeEventsGroups(EncodeOutrightTradeEventsGroups(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Execution Report Trade Addendum Outright decodes back to what was encoded, and leaves nothing over *)
RoundTripExecutionReportTradeAddendumOutright ==
    \A message \in CheckedExecutionReportTradeAddendumOutright :
        LET read == DecodeExecutionReportTradeAddendumOutright(EncodeExecutionReportTradeAddendumOutright(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Fills Group decodes back to what was encoded, and leaves nothing over *)
RoundTripFillsGroup5 ==
    \A message \in CheckedFillsGroup5 :
        LET read == DecodeFillsGroup5(EncodeFillsGroup5(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Fills Groups decodes back to what was encoded, and leaves nothing over *)
RoundTripFillsGroups5 ==
    \A message \in CheckedFillsGroups5 :
        LET read == DecodeFillsGroups5(EncodeFillsGroups5(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Trade Addendum Legs Group decodes back to what was encoded, and leaves nothing over *)
RoundTripTradeAddendumLegsGroup ==
    \A message \in CheckedTradeAddendumLegsGroup :
        LET read == DecodeTradeAddendumLegsGroup(EncodeTradeAddendumLegsGroup(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Trade Addendum Legs Groups decodes back to what was encoded, and leaves nothing over *)
RoundTripTradeAddendumLegsGroups ==
    \A message \in CheckedTradeAddendumLegsGroups :
        LET read == DecodeTradeAddendumLegsGroups(EncodeTradeAddendumLegsGroups(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Spread Trade Events Group decodes back to what was encoded, and leaves nothing over *)
RoundTripSpreadTradeEventsGroup ==
    \A message \in CheckedSpreadTradeEventsGroup :
        LET read == DecodeSpreadTradeEventsGroup(EncodeSpreadTradeEventsGroup(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Spread Trade Events Groups decodes back to what was encoded, and leaves nothing over *)
RoundTripSpreadTradeEventsGroups ==
    \A message \in CheckedSpreadTradeEventsGroups :
        LET read == DecodeSpreadTradeEventsGroups(EncodeSpreadTradeEventsGroups(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Execution Report Trade Addendum Spread decodes back to what was encoded, and leaves nothing over *)
RoundTripExecutionReportTradeAddendumSpread ==
    \A message \in CheckedExecutionReportTradeAddendumSpread :
        LET read == DecodeExecutionReportTradeAddendumSpread(EncodeExecutionReportTradeAddendumSpread(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Calculated Ccy Last Qty decodes back to what was encoded, and leaves nothing over *)
RoundTripCalculatedCcyLastQty4 ==
    \A message \in CheckedCalculatedCcyLastQty4 :
        LET read == DecodeCalculatedCcyLastQty4(EncodeCalculatedCcyLastQty4(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Gross Trade Amt decodes back to what was encoded, and leaves nothing over *)
RoundTripGrossTradeAmt4 ==
    \A message \in CheckedGrossTradeAmt4 :
        LET read == DecodeGrossTradeAmt4(EncodeGrossTradeAmt4(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Fills Group decodes back to what was encoded, and leaves nothing over *)
RoundTripFillsGroup6 ==
    \A message \in CheckedFillsGroup6 :
        LET read == DecodeFillsGroup6(EncodeFillsGroup6(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Fills Groups decodes back to what was encoded, and leaves nothing over *)
RoundTripFillsGroups6 ==
    \A message \in CheckedFillsGroups6 :
        LET read == DecodeFillsGroups6(EncodeFillsGroups6(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Contra Gross Trade Amt decodes back to what was encoded, and leaves nothing over *)
RoundTripContraGrossTradeAmt4 ==
    \A message \in CheckedContraGrossTradeAmt4 :
        LET read == DecodeContraGrossTradeAmt4(EncodeContraGrossTradeAmt4(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Contra Calculated Ccy Last Qty decodes back to what was encoded, and leaves nothing over *)
RoundTripContraCalculatedCcyLastQty4 ==
    \A message \in CheckedContraCalculatedCcyLastQty4 :
        LET read == DecodeContraCalculatedCcyLastQty4(EncodeContraCalculatedCcyLastQty4(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Spread Leg Trade Events Group decodes back to what was encoded, and leaves nothing over *)
RoundTripSpreadLegTradeEventsGroup ==
    \A message \in CheckedSpreadLegTradeEventsGroup :
        LET read == DecodeSpreadLegTradeEventsGroup(EncodeSpreadLegTradeEventsGroup(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Spread Leg Trade Events Groups decodes back to what was encoded, and leaves nothing over *)
RoundTripSpreadLegTradeEventsGroups ==
    \A message \in CheckedSpreadLegTradeEventsGroups :
        LET read == DecodeSpreadLegTradeEventsGroups(EncodeSpreadLegTradeEventsGroups(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Execution Report Trade Addendum Spread Leg decodes back to what was encoded, and leaves nothing over *)
RoundTripExecutionReportTradeAddendumSpreadLeg ==
    \A message \in CheckedExecutionReportTradeAddendumSpreadLeg :
        LET read == DecodeExecutionReportTradeAddendumSpreadLeg(EncodeExecutionReportTradeAddendumSpreadLeg(message))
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

(* Every Leg Option Delta decodes back to what was encoded, and leaves nothing over *)
RoundTripLegOptionDelta ==
    \A message \in CheckedLegOptionDelta :
        LET read == DecodeLegOptionDelta(EncodeLegOptionDelta(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Response Legs Group decodes back to what was encoded, and leaves nothing over *)
RoundTripResponseLegsGroup ==
    \A message \in CheckedResponseLegsGroup :
        LET read == DecodeResponseLegsGroup(EncodeResponseLegsGroup(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Response Legs Groups decodes back to what was encoded, and leaves nothing over *)
RoundTripResponseLegsGroups ==
    \A message \in CheckedResponseLegsGroups :
        LET read == DecodeResponseLegsGroups(EncodeResponseLegsGroups(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Broken Dates Response Group decodes back to what was encoded, and leaves nothing over *)
RoundTripBrokenDatesResponseGroup ==
    \A message \in CheckedBrokenDatesResponseGroup :
        LET read == DecodeBrokenDatesResponseGroup(EncodeBrokenDatesResponseGroup(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Broken Dates Response Groups decodes back to what was encoded, and leaves nothing over *)
RoundTripBrokenDatesResponseGroups ==
    \A message \in CheckedBrokenDatesResponseGroups :
        LET read == DecodeBrokenDatesResponseGroups(EncodeBrokenDatesResponseGroups(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Security Definition Response decodes back to what was encoded, and leaves nothing over *)
RoundTripSecurityDefinitionResponse ==
    \A message \in CheckedSecurityDefinitionResponse :
        LET read == DecodeSecurityDefinitionResponse(EncodeSecurityDefinitionResponse(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Affected Orders Group decodes back to what was encoded, and leaves nothing over *)
RoundTripAffectedOrdersGroup ==
    \A message \in CheckedAffectedOrdersGroup :
        LET read == DecodeAffectedOrdersGroup(EncodeAffectedOrdersGroup(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Affected Orders Groups decodes back to what was encoded, and leaves nothing over *)
RoundTripAffectedOrdersGroups ==
    \A message \in CheckedAffectedOrdersGroups :
        LET read == DecodeAffectedOrdersGroups(EncodeAffectedOrdersGroups(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Order Mass Action Report decodes back to what was encoded, and leaves nothing over *)
RoundTripOrderMassActionReport ==
    \A message \in CheckedOrderMassActionReport :
        LET read == DecodeOrderMassActionReport(EncodeOrderMassActionReport(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Quote Cancel Ack Entries Group decodes back to what was encoded, and leaves nothing over *)
RoundTripQuoteCancelAckEntriesGroup ==
    \A message \in CheckedQuoteCancelAckEntriesGroup :
        LET read == DecodeQuoteCancelAckEntriesGroup(EncodeQuoteCancelAckEntriesGroup(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Quote Cancel Ack Entries Groups decodes back to what was encoded, and leaves nothing over *)
RoundTripQuoteCancelAckEntriesGroups ==
    \A message \in CheckedQuoteCancelAckEntriesGroups :
        LET read == DecodeQuoteCancelAckEntriesGroups(EncodeQuoteCancelAckEntriesGroups(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Quote Cancel Ack Sets Group decodes back to what was encoded, and leaves nothing over *)
RoundTripQuoteCancelAckSetsGroup ==
    \A message \in CheckedQuoteCancelAckSetsGroup :
        LET read == DecodeQuoteCancelAckSetsGroup(EncodeQuoteCancelAckSetsGroup(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Quote Cancel Ack Sets Groups decodes back to what was encoded, and leaves nothing over *)
RoundTripQuoteCancelAckSetsGroups ==
    \A message \in CheckedQuoteCancelAckSetsGroups :
        LET read == DecodeQuoteCancelAckSetsGroups(EncodeQuoteCancelAckSetsGroups(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Quote Cancel Ack decodes back to what was encoded, and leaves nothing over *)
RoundTripQuoteCancelAck ==
    \A message \in CheckedQuoteCancelAck :
        LET read == DecodeQuoteCancelAck(EncodeQuoteCancelAck(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Mass Quote Response Entries Group decodes back to what was encoded, and leaves nothing over *)
RoundTripMassQuoteResponseEntriesGroup ==
    \A message \in CheckedMassQuoteResponseEntriesGroup :
        LET read == DecodeMassQuoteResponseEntriesGroup(EncodeMassQuoteResponseEntriesGroup(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Mass Quote Response Entries Groups decodes back to what was encoded, and leaves nothing over *)
RoundTripMassQuoteResponseEntriesGroups ==
    \A message \in CheckedMassQuoteResponseEntriesGroups :
        LET read == DecodeMassQuoteResponseEntriesGroups(EncodeMassQuoteResponseEntriesGroups(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Mass Quote Response decodes back to what was encoded, and leaves nothing over *)
RoundTripMassQuoteResponse ==
    \A message \in CheckedMassQuoteResponse :
        LET read == DecodeMassQuoteResponse(EncodeMassQuoteResponse(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Server Simple Open Frame decodes back to what was encoded, and leaves nothing over *)
RoundTripServerSimpleOpenFrame ==
    \A message \in CheckedServerSimpleOpenFrame :
        LET read == DecodeServerSimpleOpenFrame(EncodeServerSimpleOpenFrame(message))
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

(* A Server Payload is selected by the Template Id it is written under *)
SelectsServerPayload ==
    \A message \in CheckedServerPayload :
        LET sent == EncodeServerPayload(message)
            read == DecodeServerPayload(message.tag, sent)
        IN  read.ok /\ read.value.tag = message.tag

(* Message Length is written from the bytes it frames *)
FramesServerSimpleOpenFrame ==
    \A message \in CheckedServerSimpleOpenFrame :
        LET bytes == EncodeServerSimpleOpenFrame(message)
        IN  DecodeUIntLE(SubSeq(bytes, 1, 2)) = Len(bytes) - 0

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

(* Credentials laid out: what each field holds, and the bytes the model sends it as *)
LaidCredentials ==
    << [ value |-> [ credentialsData |-> Placed(3, 3) ],
         sent  |-> <<3, 0>> \o Placed(3, 3) ] >>

(* Credentials writes every byte where the model places it, and reads it from there *)
LayoutCredentials ==
    \A at \in DOMAIN LaidCredentials :
        LET laid == LaidCredentials[at]
            read == DecodeCredentials(laid.sent)
        IN  /\ EncodeCredentials(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Negotiation Response laid out: what each field holds, and the bytes the model sends it as *)
LaidNegotiationResponse ==
    << [ value |-> [ uuid                        |-> Placed(1, 8),
                     requestTimestamp            |-> Placed(9, 8),
                     secretKeySecureIdExpiration |-> Placed(17, 2),
                     faultToleranceIndicator     |-> Placed(19, 1),
                     splitMsg                    |-> Placed(20, 1),
                     previousSeqNo               |-> Placed(21, 4),
                     previousUuid                |-> Placed(25, 8),
                     environmentIndicator        |-> Placed(33, 1),
                     credentials                 |-> LaidCredentials[1].value ],
         sent  |-> Placed(1, 33) \o LaidCredentials[1].sent ] >>

(* Negotiation Response writes every byte where the model places it, and reads it from there *)
LayoutNegotiationResponse ==
    \A at \in DOMAIN LaidNegotiationResponse :
        LET laid == LaidNegotiationResponse[at]
            read == DecodeNegotiationResponse(laid.sent)
        IN  /\ EncodeNegotiationResponse(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Negotiation Reject laid out: what each field holds, and the bytes the model sends it as *)
LaidNegotiationReject ==
    << [ value |-> [ reason                  |-> Placed(1, 48),
                     uuid                    |-> Placed(49, 8),
                     requestTimestamp        |-> Placed(57, 8),
                     errorCodes              |-> Placed(65, 2),
                     faultToleranceIndicator |-> Placed(67, 1),
                     splitMsg                |-> Placed(68, 1),
                     environmentIndicator    |-> Placed(69, 1) ],
         sent  |-> Placed(1, 69) ] >>

(* Negotiation Reject writes every byte where the model places it, and reads it from there *)
LayoutNegotiationReject ==
    \A at \in DOMAIN LaidNegotiationReject :
        LET laid == LaidNegotiationReject[at]
            read == DecodeNegotiationReject(laid.sent)
        IN  /\ EncodeNegotiationReject(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Establishment Ack laid out: what each field holds, and the bytes the model sends it as *)
LaidEstablishmentAck ==
    << [ value |-> [ uuid                        |-> Placed(1, 8),
                     requestTimestamp            |-> Placed(9, 8),
                     nextSeqNo                   |-> Placed(17, 4),
                     previousSeqNo               |-> Placed(21, 4),
                     previousUuid                |-> Placed(25, 8),
                     keepAliveInterval           |-> Placed(33, 2),
                     secretKeySecureIdExpiration |-> Placed(35, 2),
                     faultToleranceIndicator     |-> Placed(37, 1),
                     splitMsg                    |-> Placed(38, 1),
                     environmentIndicator        |-> Placed(39, 1) ],
         sent  |-> Placed(1, 39) ] >>

(* Establishment Ack writes every byte where the model places it, and reads it from there *)
LayoutEstablishmentAck ==
    \A at \in DOMAIN LaidEstablishmentAck :
        LET laid == LaidEstablishmentAck[at]
            read == DecodeEstablishmentAck(laid.sent)
        IN  /\ EncodeEstablishmentAck(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Establishment Reject laid out: what each field holds, and the bytes the model sends it as *)
LaidEstablishmentReject ==
    << [ value |-> [ reason                  |-> Placed(1, 48),
                     uuid                    |-> Placed(49, 8),
                     requestTimestamp        |-> Placed(57, 8),
                     nextSeqNo               |-> Placed(65, 4),
                     errorCodes              |-> Placed(69, 2),
                     faultToleranceIndicator |-> Placed(71, 1),
                     splitMsg                |-> Placed(72, 1),
                     environmentIndicator    |-> Placed(73, 1) ],
         sent  |-> Placed(1, 73) ] >>

(* Establishment Reject writes every byte where the model places it, and reads it from there *)
LayoutEstablishmentReject ==
    \A at \in DOMAIN LaidEstablishmentReject :
        LET laid == LaidEstablishmentReject[at]
            read == DecodeEstablishmentReject(laid.sent)
        IN  /\ EncodeEstablishmentReject(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Sequence laid out: what each field holds, and the bytes the model sends it as *)
LaidSequence ==
    << [ value |-> [ uuid                    |-> Placed(1, 8),
                     nextSeqNo               |-> Placed(9, 4),
                     faultToleranceIndicator |-> Placed(13, 1),
                     keepAliveIntervalLapsed |-> Placed(14, 1) ],
         sent  |-> Placed(1, 14) ] >>

(* Sequence writes every byte where the model places it, and reads it from there *)
LayoutSequence ==
    \A at \in DOMAIN LaidSequence :
        LET laid == LaidSequence[at]
            read == DecodeSequence(laid.sent)
        IN  /\ EncodeSequence(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Terminate laid out: what each field holds, and the bytes the model sends it as *)
LaidTerminate ==
    << [ value |-> [ reason           |-> Placed(1, 48),
                     uuid             |-> Placed(49, 8),
                     requestTimestamp |-> Placed(57, 8),
                     errorCodes       |-> Placed(65, 2),
                     splitMsg         |-> Placed(67, 1) ],
         sent  |-> Placed(1, 67) ] >>

(* Terminate writes every byte where the model places it, and reads it from there *)
LayoutTerminate ==
    \A at \in DOMAIN LaidTerminate :
        LET laid == LaidTerminate[at]
            read == DecodeTerminate(laid.sent)
        IN  /\ EncodeTerminate(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Retransmission laid out: what each field holds, and the bytes the model sends it as *)
LaidRetransmission ==
    << [ value |-> [ uuid             |-> Placed(1, 8),
                     lastUuid         |-> Placed(9, 8),
                     requestTimestamp |-> Placed(17, 8),
                     fromSeqNo        |-> Placed(25, 4),
                     msgCount16       |-> Placed(29, 2),
                     splitMsg         |-> Placed(31, 1) ],
         sent  |-> Placed(1, 31) ] >>

(* Retransmission writes every byte where the model places it, and reads it from there *)
LayoutRetransmission ==
    \A at \in DOMAIN LaidRetransmission :
        LET laid == LaidRetransmission[at]
            read == DecodeRetransmission(laid.sent)
        IN  /\ EncodeRetransmission(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Retransmit Reject laid out: what each field holds, and the bytes the model sends it as *)
LaidRetransmitReject ==
    << [ value |-> [ reason           |-> Placed(1, 48),
                     uuid             |-> Placed(49, 8),
                     lastUuid         |-> Placed(57, 8),
                     requestTimestamp |-> Placed(65, 8),
                     errorCodes       |-> Placed(73, 2),
                     splitMsg         |-> Placed(75, 1) ],
         sent  |-> Placed(1, 75) ] >>

(* Retransmit Reject writes every byte where the model places it, and reads it from there *)
LayoutRetransmitReject ==
    \A at \in DOMAIN LaidRetransmitReject :
        LET laid == LaidRetransmitReject[at]
            read == DecodeRetransmitReject(laid.sent)
        IN  /\ EncodeRetransmitReject(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Not Applied laid out: what each field holds, and the bytes the model sends it as *)
LaidNotApplied ==
    << [ value |-> [ uuid      |-> Placed(1, 8),
                     fromSeqNo |-> Placed(9, 4),
                     msgCount  |-> Placed(13, 4),
                     splitMsg  |-> Placed(17, 1) ],
         sent  |-> Placed(1, 17) ] >>

(* Not Applied writes every byte where the model places it, and reads it from there *)
LayoutNotApplied ==
    \A at \in DOMAIN LaidNotApplied :
        LET laid == LaidNotApplied[at]
            read == DecodeNotApplied(laid.sent)
        IN  /\ EncodeNotApplied(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Party Details Group laid out: what each field holds, and the bytes the model sends it as *)
LaidPartyDetailsGroup ==
    << [ value |-> [ partyDetailId   |-> Placed(1, 20),
                     partyDetailRole |-> Placed(21, 2) ],
         sent  |-> Placed(1, 22) ] >>

(* Party Details Group writes every byte where the model places it, and reads it from there *)
LayoutPartyDetailsGroup ==
    \A at \in DOMAIN LaidPartyDetailsGroup :
        LET laid == LaidPartyDetailsGroup[at]
            read == DecodePartyDetailsGroup(laid.sent)
        IN  /\ EncodePartyDetailsGroup(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Party Details Groups laid out: what each field holds, and the bytes the model sends it as *)
LaidPartyDetailsGroups ==
    << [ value |-> [ blockLength       |-> Placed(1, 2),
                     partyDetailsGroup |-> <<LaidPartyDetailsGroup[1].value, LaidPartyDetailsGroup[1].value>> ],
         sent  |-> Placed(1, 2) \o <<2>> \o LaidPartyDetailsGroup[1].sent \o LaidPartyDetailsGroup[1].sent ] >>

(* Party Details Groups writes every byte where the model places it, and reads it from there *)
LayoutPartyDetailsGroups ==
    \A at \in DOMAIN LaidPartyDetailsGroups :
        LET laid == LaidPartyDetailsGroups[at]
            read == DecodePartyDetailsGroups(laid.sent)
        IN  /\ EncodePartyDetailsGroups(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Trd Reg Publications Group laid out: what each field holds, and the bytes the model sends it as *)
LaidTrdRegPublicationsGroup ==
    << [ value |-> [ trdRegPublicationType   |-> Placed(1, 1),
                     trdRegPublicationReason |-> Placed(2, 1) ],
         sent  |-> Placed(1, 2) ] >>

(* Trd Reg Publications Group writes every byte where the model places it, and reads it from there *)
LayoutTrdRegPublicationsGroup ==
    \A at \in DOMAIN LaidTrdRegPublicationsGroup :
        LET laid == LaidTrdRegPublicationsGroup[at]
            read == DecodeTrdRegPublicationsGroup(laid.sent)
        IN  /\ EncodeTrdRegPublicationsGroup(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Trd Reg Publications Groups laid out: what each field holds, and the bytes the model sends it as *)
LaidTrdRegPublicationsGroups ==
    << [ value |-> [ blockLength             |-> Placed(1, 2),
                     trdRegPublicationsGroup |-> <<LaidTrdRegPublicationsGroup[1].value, LaidTrdRegPublicationsGroup[1].value>> ],
         sent  |-> Placed(1, 2) \o <<2>> \o LaidTrdRegPublicationsGroup[1].sent \o LaidTrdRegPublicationsGroup[1].sent ] >>

(* Trd Reg Publications Groups writes every byte where the model places it, and reads it from there *)
LayoutTrdRegPublicationsGroups ==
    \A at \in DOMAIN LaidTrdRegPublicationsGroups :
        LET laid == LaidTrdRegPublicationsGroups[at]
            read == DecodeTrdRegPublicationsGroups(laid.sent)
        IN  /\ EncodeTrdRegPublicationsGroups(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Party Details Definition Request Ack laid out: what each field holds, and the bytes the model sends it as *)
LaidPartyDetailsDefinitionRequestAck ==
    << [ value |-> [ seqNum                         |-> Placed(1, 4),
                     uuid                           |-> Placed(5, 8),
                     memo                           |-> Placed(13, 75),
                     avgPxGroupId                   |-> Placed(88, 20),
                     partyDetailsListReqId          |-> Placed(108, 8),
                     sendingTimeEpoch               |-> Placed(116, 8),
                     selfMatchPreventionId          |-> Placed(124, 8),
                     partyDetailRequestStatus       |-> Placed(132, 1),
                     custOrderCapacity              |-> Placed(133, 1),
                     clearingAccountType            |-> Placed(134, 1),
                     selfMatchPreventionInstruction |-> Placed(135, 1),
                     avgPxIndicator                 |-> Placed(136, 1),
                     clearingTradePriceType         |-> Placed(137, 1),
                     cmtaGiveupCd                   |-> Placed(138, 1),
                     custOrderHandlingInst          |-> Placed(139, 1),
                     listUpdateAction               |-> Placed(140, 1),
                     partyDetailDefinitionStatus    |-> Placed(141, 1),
                     executor                       |-> Placed(142, 8),
                     idmShortCode                   |-> Placed(150, 8),
                     possRetransFlag                |-> Placed(158, 1),
                     splitMsg                       |-> Placed(159, 1),
                     partyDetailsGroups             |-> LaidPartyDetailsGroups[1].value,
                     trdRegPublicationsGroups       |-> LaidTrdRegPublicationsGroups[1].value ],
         sent  |-> Placed(1, 159) \o LaidPartyDetailsGroups[1].sent \o LaidTrdRegPublicationsGroups[1].sent ] >>

(* Party Details Definition Request Ack writes every byte where the model places it, and reads it from there *)
LayoutPartyDetailsDefinitionRequestAck ==
    \A at \in DOMAIN LaidPartyDetailsDefinitionRequestAck :
        LET laid == LaidPartyDetailsDefinitionRequestAck[at]
            read == DecodePartyDetailsDefinitionRequestAck(laid.sent)
        IN  /\ EncodePartyDetailsDefinitionRequestAck(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Business Reject laid out: what each field holds, and the bytes the model sends it as *)
LaidBusinessReject ==
    LET first ==
            [ seqNum                        |-> Placed(1, 4),
              uuid                          |-> Placed(5, 8),
              text                          |-> Placed(13, 256),
              senderIdOptional              |-> Placed(269, 20),
              partyDetailsListReqIdOptional |-> Placed(289, 8),
              sendingTimeEpoch              |-> Placed(297, 8),
              businessRejectRefId           |-> Placed(305, 8),
              locationOptional              |-> Placed(313, 5),
              refSeqNum                     |-> Placed(318, 4),
              refTagId                      |-> Placed(322, 2),
              businessRejectReason          |-> Placed(324, 2),
              refMsgType                    |-> Placed(326, 2),
              possRetransFlag               |-> Placed(328, 1),
              manualOrderIndicatorOptional  |-> Placed(329, 1),
              splitMsg                      |-> Placed(330, 1) ]
    IN
    << [ value |-> first,
         sent  |-> Placed(1, 330) ],
       [ value |-> [first EXCEPT !.seqNum = Paged(1, 4), !.uuid = Paged(5, 8), !.text = Paged(13, 256), !.senderIdOptional = Paged(269, 20), !.partyDetailsListReqIdOptional = Paged(289, 8), !.sendingTimeEpoch = Paged(297, 8), !.businessRejectRefId = Paged(305, 8), !.locationOptional = Paged(313, 5), !.refSeqNum = Paged(318, 4), !.refTagId = Paged(322, 2), !.businessRejectReason = Paged(324, 2), !.refMsgType = Paged(326, 2), !.possRetransFlag = Paged(328, 1), !.manualOrderIndicatorOptional = Paged(329, 1), !.splitMsg = Paged(330, 1)],
         sent  |-> Paged(1, 330) ] >>

(* Business Reject writes every byte where the model places it, and reads it from there *)
LayoutBusinessReject ==
    \A at \in DOMAIN LaidBusinessReject :
        LET laid == LaidBusinessReject[at]
            read == DecodeBusinessReject(laid.sent)
        IN  /\ EncodeBusinessReject(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Execution Report New laid out: what each field holds, and the bytes the model sends it as *)
LaidExecutionReportNew ==
    << [ value |-> [ seqNum                |-> Placed(1, 4),
                     uuid                  |-> Placed(5, 8),
                     execId                |-> Placed(13, 40),
                     senderId              |-> Placed(53, 20),
                     clordid               |-> Placed(73, 20),
                     partyDetailsListReqId |-> Placed(93, 8),
                     orderId               |-> Placed(101, 8),
                     price                 |-> Placed(109, 8),
                     stopPx                |-> Placed(117, 8),
                     transactTime          |-> Placed(125, 8),
                     sendingTimeEpoch      |-> Placed(133, 8),
                     orderRequestId        |-> Placed(141, 8),
                     crossIdOptional       |-> Placed(149, 8),
                     hostCrossId           |-> Placed(157, 8),
                     location              |-> Placed(165, 5),
                     securityId            |-> Placed(170, 4),
                     orderQty              |-> Placed(174, 4),
                     minQty                |-> Placed(178, 4),
                     displayQty            |-> Placed(182, 4),
                     expireDate            |-> Placed(186, 2),
                     delayDuration         |-> Placed(188, 2),
                     ordTypeOptional       |-> Placed(190, 1),
                     side                  |-> Placed(191, 1),
                     timeInForce           |-> Placed(192, 1),
                     manualOrderIndicator  |-> Placed(193, 1),
                     possRetransFlag       |-> Placed(194, 1),
                     splitMsg              |-> Placed(195, 1),
                     crossTypeOptional     |-> Placed(196, 1),
                     execInst              |-> Placed(197, 1),
                     executionMode         |-> Placed(198, 1),
                     liquidityFlag         |-> Placed(199, 1),
                     managedOrder          |-> Placed(200, 1),
                     shortSaleType         |-> Placed(201, 1),
                     delayToTime           |-> Placed(202, 8),
                     discretionPrice       |-> Placed(210, 8),
                     reservationPrice      |-> Placed(218, 8),
                     priorityIndicator     |-> Placed(226, 1) ],
         sent  |-> Placed(1, 226) ] >>

(* Execution Report New writes every byte where the model places it, and reads it from there *)
LayoutExecutionReportNew ==
    \A at \in DOMAIN LaidExecutionReportNew :
        LET laid == LaidExecutionReportNew[at]
            read == DecodeExecutionReportNew(laid.sent)
        IN  /\ EncodeExecutionReportNew(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Execution Report Reject laid out: what each field holds, and the bytes the model sends it as *)
LaidExecutionReportReject ==
    LET first ==
            [ seqNum                |-> Placed(1, 4),
              uuid                  |-> Placed(5, 8),
              text                  |-> Placed(13, 256),
              execId                |-> Placed(269, 40),
              senderId              |-> Placed(309, 20),
              clordid               |-> Placed(329, 20),
              partyDetailsListReqId |-> Placed(349, 8),
              orderId               |-> Placed(357, 8),
              priceOptional         |-> Placed(365, 8),
              stopPx                |-> Placed(373, 8),
              transactTime          |-> Placed(381, 8),
              sendingTimeEpoch      |-> Placed(389, 8),
              orderRequestId        |-> Placed(397, 8),
              crossIdOptional       |-> Placed(405, 8),
              hostCrossId           |-> Placed(413, 8),
              location              |-> Placed(421, 5),
              securityId            |-> Placed(426, 4),
              orderQty              |-> Placed(430, 4),
              minQty                |-> Placed(434, 4),
              displayQty            |-> Placed(438, 4),
              ordRejReason          |-> Placed(442, 2),
              expireDate            |-> Placed(444, 2),
              delayDuration         |-> Placed(446, 2),
              ordTypeOptional       |-> Placed(448, 1),
              side                  |-> Placed(449, 1),
              timeInForce           |-> Placed(450, 1),
              manualOrderIndicator  |-> Placed(451, 1),
              possRetransFlag       |-> Placed(452, 1),
              splitMsg              |-> Placed(453, 1),
              crossTypeOptional     |-> Placed(454, 1),
              execInst              |-> Placed(455, 1),
              executionMode         |-> Placed(456, 1),
              liquidityFlag         |-> Placed(457, 1),
              managedOrder          |-> Placed(458, 1),
              shortSaleType         |-> Placed(459, 1),
              delayToTime           |-> Placed(460, 8),
              discretionPrice       |-> Placed(468, 8),
              reservationPrice      |-> Placed(476, 8) ]
    IN
    << [ value |-> first,
         sent  |-> Placed(1, 483) ],
       [ value |-> [first EXCEPT !.seqNum = Paged(1, 4), !.uuid = Paged(5, 8), !.text = Paged(13, 256), !.execId = Paged(269, 40), !.senderId = Paged(309, 20), !.clordid = Paged(329, 20), !.partyDetailsListReqId = Paged(349, 8), !.orderId = Paged(357, 8), !.priceOptional = Paged(365, 8), !.stopPx = Paged(373, 8), !.transactTime = Paged(381, 8), !.sendingTimeEpoch = Paged(389, 8), !.orderRequestId = Paged(397, 8), !.crossIdOptional = Paged(405, 8), !.hostCrossId = Paged(413, 8), !.location = Paged(421, 5), !.securityId = Paged(426, 4), !.orderQty = Paged(430, 4), !.minQty = Paged(434, 4), !.displayQty = Paged(438, 4), !.ordRejReason = Paged(442, 2), !.expireDate = Paged(444, 2), !.delayDuration = Paged(446, 2), !.ordTypeOptional = Paged(448, 1), !.side = Paged(449, 1), !.timeInForce = Paged(450, 1), !.manualOrderIndicator = Paged(451, 1), !.possRetransFlag = Paged(452, 1), !.splitMsg = Paged(453, 1), !.crossTypeOptional = Paged(454, 1), !.execInst = Paged(455, 1), !.executionMode = Paged(456, 1), !.liquidityFlag = Paged(457, 1), !.managedOrder = Paged(458, 1), !.shortSaleType = Paged(459, 1), !.delayToTime = Paged(460, 8), !.discretionPrice = Paged(468, 8), !.reservationPrice = Paged(476, 8)],
         sent  |-> Paged(1, 483) ] >>

(* Execution Report Reject writes every byte where the model places it, and reads it from there *)
LayoutExecutionReportReject ==
    \A at \in DOMAIN LaidExecutionReportReject :
        LET laid == LaidExecutionReportReject[at]
            read == DecodeExecutionReportReject(laid.sent)
        IN  /\ EncodeExecutionReportReject(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Execution Report Elimination laid out: what each field holds, and the bytes the model sends it as *)
LaidExecutionReportElimination ==
    << [ value |-> [ seqNum                |-> Placed(1, 4),
                     uuid                  |-> Placed(5, 8),
                     execId                |-> Placed(13, 40),
                     senderId              |-> Placed(53, 20),
                     clordid               |-> Placed(73, 20),
                     partyDetailsListReqId |-> Placed(93, 8),
                     orderId               |-> Placed(101, 8),
                     price                 |-> Placed(109, 8),
                     stopPx                |-> Placed(117, 8),
                     transactTime          |-> Placed(125, 8),
                     sendingTimeEpoch      |-> Placed(133, 8),
                     orderRequestId        |-> Placed(141, 8),
                     crossIdOptional       |-> Placed(149, 8),
                     hostCrossId           |-> Placed(157, 8),
                     location              |-> Placed(165, 5),
                     securityId            |-> Placed(170, 4),
                     cumQty                |-> Placed(174, 4),
                     orderQty              |-> Placed(178, 4),
                     minQty                |-> Placed(182, 4),
                     displayQty            |-> Placed(186, 4),
                     expireDate            |-> Placed(190, 2),
                     ordTypeOptional       |-> Placed(192, 1),
                     side                  |-> Placed(193, 1),
                     timeInForce           |-> Placed(194, 1),
                     manualOrderIndicator  |-> Placed(195, 1),
                     possRetransFlag       |-> Placed(196, 1),
                     crossTypeOptional     |-> Placed(197, 1),
                     execInst              |-> Placed(198, 1),
                     executionMode         |-> Placed(199, 1),
                     liquidityFlag         |-> Placed(200, 1),
                     managedOrder          |-> Placed(201, 1),
                     shortSaleType         |-> Placed(202, 1),
                     discretionPrice       |-> Placed(203, 8),
                     reservationPrice      |-> Placed(211, 8),
                     priorityIndicator     |-> Placed(219, 1) ],
         sent  |-> Placed(1, 219) ] >>

(* Execution Report Elimination writes every byte where the model places it, and reads it from there *)
LayoutExecutionReportElimination ==
    \A at \in DOMAIN LaidExecutionReportElimination :
        LET laid == LaidExecutionReportElimination[at]
            read == DecodeExecutionReportElimination(laid.sent)
        IN  /\ EncodeExecutionReportElimination(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Calculated Ccy Last Qty laid out: what each field holds, and the bytes the model sends it as *)
LaidCalculatedCcyLastQty ==
    << [ value |-> [ mantissa |-> Placed(1, 8),
                     exponent |-> Placed(9, 1) ],
         sent  |-> Placed(1, 9) ] >>

(* Calculated Ccy Last Qty writes every byte where the model places it, and reads it from there *)
LayoutCalculatedCcyLastQty ==
    \A at \in DOMAIN LaidCalculatedCcyLastQty :
        LET laid == LaidCalculatedCcyLastQty[at]
            read == DecodeCalculatedCcyLastQty(laid.sent)
        IN  /\ EncodeCalculatedCcyLastQty(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Gross Trade Amt laid out: what each field holds, and the bytes the model sends it as *)
LaidGrossTradeAmt ==
    << [ value |-> [ mantissa |-> Placed(1, 8),
                     exponent |-> Placed(9, 1) ],
         sent  |-> Placed(1, 9) ] >>

(* Gross Trade Amt writes every byte where the model places it, and reads it from there *)
LayoutGrossTradeAmt ==
    \A at \in DOMAIN LaidGrossTradeAmt :
        LET laid == LaidGrossTradeAmt[at]
            read == DecodeGrossTradeAmt(laid.sent)
        IN  /\ EncodeGrossTradeAmt(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Fills Group laid out: what each field holds, and the bytes the model sends it as *)
LaidFillsGroup ==
    << [ value |-> [ fillPx        |-> Placed(1, 8),
                     fillQty       |-> Placed(9, 4),
                     fillExecId    |-> Placed(13, 2),
                     fillYieldType |-> Placed(15, 1) ],
         sent  |-> Placed(1, 15) ] >>

(* Fills Group writes every byte where the model places it, and reads it from there *)
LayoutFillsGroup ==
    \A at \in DOMAIN LaidFillsGroup :
        LET laid == LaidFillsGroup[at]
            read == DecodeFillsGroup(laid.sent)
        IN  /\ EncodeFillsGroup(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Fills Groups laid out: what each field holds, and the bytes the model sends it as *)
LaidFillsGroups ==
    << [ value |-> [ blockLength |-> Placed(1, 2),
                     fillsGroup  |-> <<LaidFillsGroup[1].value, LaidFillsGroup[1].value>> ],
         sent  |-> Placed(1, 2) \o <<2>> \o LaidFillsGroup[1].sent \o LaidFillsGroup[1].sent ] >>

(* Fills Groups writes every byte where the model places it, and reads it from there *)
LayoutFillsGroups ==
    \A at \in DOMAIN LaidFillsGroups :
        LET laid == LaidFillsGroups[at]
            read == DecodeFillsGroups(laid.sent)
        IN  /\ EncodeFillsGroups(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Contra Gross Trade Amt laid out: what each field holds, and the bytes the model sends it as *)
LaidContraGrossTradeAmt ==
    << [ value |-> [ mantissa |-> Placed(1, 8),
                     exponent |-> Placed(9, 1) ],
         sent  |-> Placed(1, 9) ] >>

(* Contra Gross Trade Amt writes every byte where the model places it, and reads it from there *)
LayoutContraGrossTradeAmt ==
    \A at \in DOMAIN LaidContraGrossTradeAmt :
        LET laid == LaidContraGrossTradeAmt[at]
            read == DecodeContraGrossTradeAmt(laid.sent)
        IN  /\ EncodeContraGrossTradeAmt(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Contra Calculated Ccy Last Qty laid out: what each field holds, and the bytes the model sends it as *)
LaidContraCalculatedCcyLastQty ==
    << [ value |-> [ mantissa |-> Placed(1, 8),
                     exponent |-> Placed(9, 1) ],
         sent  |-> Placed(1, 9) ] >>

(* Contra Calculated Ccy Last Qty writes every byte where the model places it, and reads it from there *)
LayoutContraCalculatedCcyLastQty ==
    \A at \in DOMAIN LaidContraCalculatedCcyLastQty :
        LET laid == LaidContraCalculatedCcyLastQty[at]
            read == DecodeContraCalculatedCcyLastQty(laid.sent)
        IN  /\ EncodeContraCalculatedCcyLastQty(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Outright Order Events Group laid out: what each field holds, and the bytes the model sends it as *)
LaidOutrightOrderEventsGroup ==
    << [ value |-> [ orderEventPx               |-> Placed(1, 8),
                     orderEventText             |-> Placed(9, 5),
                     orderEventExecId           |-> Placed(14, 4),
                     orderEventQty              |-> Placed(18, 4),
                     orderEventType             |-> Placed(22, 1),
                     orderEventReason           |-> Placed(23, 1),
                     contraGrossTradeAmt        |-> LaidContraGrossTradeAmt[1].value,
                     contraCalculatedCcyLastQty |-> LaidContraCalculatedCcyLastQty[1].value ],
         sent  |-> Placed(1, 23) \o LaidContraGrossTradeAmt[1].sent \o LaidContraCalculatedCcyLastQty[1].sent ] >>

(* Outright Order Events Group writes every byte where the model places it, and reads it from there *)
LayoutOutrightOrderEventsGroup ==
    \A at \in DOMAIN LaidOutrightOrderEventsGroup :
        LET laid == LaidOutrightOrderEventsGroup[at]
            read == DecodeOutrightOrderEventsGroup(laid.sent)
        IN  /\ EncodeOutrightOrderEventsGroup(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Outright Order Events Groups laid out: what each field holds, and the bytes the model sends it as *)
LaidOutrightOrderEventsGroups ==
    << [ value |-> [ blockLength              |-> Placed(1, 2),
                     outrightOrderEventsGroup |-> <<LaidOutrightOrderEventsGroup[1].value, LaidOutrightOrderEventsGroup[1].value>> ],
         sent  |-> Placed(1, 2) \o <<2>> \o LaidOutrightOrderEventsGroup[1].sent \o LaidOutrightOrderEventsGroup[1].sent ] >>

(* Outright Order Events Groups writes every byte where the model places it, and reads it from there *)
LayoutOutrightOrderEventsGroups ==
    \A at \in DOMAIN LaidOutrightOrderEventsGroups :
        LET laid == LaidOutrightOrderEventsGroups[at]
            read == DecodeOutrightOrderEventsGroups(laid.sent)
        IN  /\ EncodeOutrightOrderEventsGroups(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Execution Report Trade Outright laid out: what each field holds, and the bytes the model sends it as *)
LaidExecutionReportTradeOutright ==
    LET first ==
            [ seqNum                    |-> Placed(1, 4),
              uuid                      |-> Placed(5, 8),
              execId                    |-> Placed(13, 40),
              senderId                  |-> Placed(53, 20),
              clordid                   |-> Placed(73, 20),
              partyDetailsListReqId     |-> Placed(93, 8),
              lastPx                    |-> Placed(101, 8),
              orderId                   |-> Placed(109, 8),
              price                     |-> Placed(117, 8),
              stopPx                    |-> Placed(125, 8),
              transactTime              |-> Placed(133, 8),
              sendingTimeEpoch          |-> Placed(141, 8),
              orderRequestId            |-> Placed(149, 8),
              secExecId                 |-> Placed(157, 8),
              crossIdOptional           |-> Placed(165, 8),
              hostCrossId               |-> Placed(173, 8),
              location                  |-> Placed(181, 5),
              securityId                |-> Placed(186, 4),
              orderQty                  |-> Placed(190, 4),
              lastQty                   |-> Placed(194, 4),
              cumQty                    |-> Placed(198, 4),
              mdTradeEntryId            |-> Placed(202, 4),
              sideTradeId               |-> Placed(206, 4),
              tradeLinkId               |-> Placed(210, 4),
              leaves                    |-> Placed(214, 4),
              tradeDate                 |-> Placed(218, 2),
              expireDate                |-> Placed(220, 2),
              ordStatusTrd              |-> Placed(222, 1),
              ordTypeOptional           |-> Placed(223, 1),
              side                      |-> Placed(224, 1),
              timeInForce               |-> Placed(225, 1),
              manualOrderIndicator      |-> Placed(226, 1),
              possRetransFlag           |-> Placed(227, 1),
              aggressorIndicator        |-> Placed(228, 1),
              crossTypeOptional         |-> Placed(229, 1),
              execInst                  |-> Placed(230, 1),
              executionMode             |-> Placed(231, 1),
              liquidityFlag             |-> Placed(232, 1),
              managedOrder              |-> Placed(233, 1),
              shortSaleType             |-> Placed(234, 1),
              ownership                 |-> Placed(235, 1),
              discretionPrice           |-> Placed(236, 8),
              trdType                   |-> Placed(244, 2),
              execRestatementReason     |-> Placed(246, 1),
              settlDate                 |-> Placed(247, 2),
              maturityDate              |-> Placed(249, 2),
              calculatedCcyLastQty      |-> LaidCalculatedCcyLastQty[1].value,
              grossTradeAmt             |-> LaidGrossTradeAmt[1].value,
              benchmarkPrice            |-> Placed(269, 8),
              reservationPrice          |-> Placed(277, 8),
              priorityIndicator         |-> Placed(285, 1),
              displayLimitPrice         |-> Placed(286, 8),
              fillsGroups               |-> LaidFillsGroups[1].value,
              outrightOrderEventsGroups |-> LaidOutrightOrderEventsGroups[1].value ]
    IN
    << [ value |-> first,
         sent  |-> Placed(1, 250) \o LaidCalculatedCcyLastQty[1].sent \o LaidGrossTradeAmt[1].sent \o Placed(269, 25) \o LaidFillsGroups[1].sent \o LaidOutrightOrderEventsGroups[1].sent ],
       [ value |-> [first EXCEPT !.seqNum = Paged(1, 4), !.uuid = Paged(5, 8), !.execId = Paged(13, 40), !.senderId = Paged(53, 20), !.clordid = Paged(73, 20), !.partyDetailsListReqId = Paged(93, 8), !.lastPx = Paged(101, 8), !.orderId = Paged(109, 8), !.price = Paged(117, 8), !.stopPx = Paged(125, 8), !.transactTime = Paged(133, 8), !.sendingTimeEpoch = Paged(141, 8), !.orderRequestId = Paged(149, 8), !.secExecId = Paged(157, 8), !.crossIdOptional = Paged(165, 8), !.hostCrossId = Paged(173, 8), !.location = Paged(181, 5), !.securityId = Paged(186, 4), !.orderQty = Paged(190, 4), !.lastQty = Paged(194, 4), !.cumQty = Paged(198, 4), !.mdTradeEntryId = Paged(202, 4), !.sideTradeId = Paged(206, 4), !.tradeLinkId = Paged(210, 4), !.leaves = Paged(214, 4), !.tradeDate = Paged(218, 2), !.expireDate = Paged(220, 2), !.ordStatusTrd = Paged(222, 1), !.ordTypeOptional = Paged(223, 1), !.side = Paged(224, 1), !.timeInForce = Paged(225, 1), !.manualOrderIndicator = Paged(226, 1), !.possRetransFlag = Paged(227, 1), !.aggressorIndicator = Paged(228, 1), !.crossTypeOptional = Paged(229, 1), !.execInst = Paged(230, 1), !.executionMode = Paged(231, 1), !.liquidityFlag = Paged(232, 1), !.managedOrder = Paged(233, 1), !.shortSaleType = Paged(234, 1), !.ownership = Paged(235, 1), !.discretionPrice = Paged(236, 8), !.trdType = Paged(244, 2), !.execRestatementReason = Paged(246, 1), !.settlDate = Paged(247, 2), !.maturityDate = Paged(249, 2), !.benchmarkPrice = Paged(269, 8), !.reservationPrice = Paged(277, 8), !.priorityIndicator = Paged(285, 1), !.displayLimitPrice = Paged(286, 8)],
         sent  |-> Paged(1, 250) \o LaidCalculatedCcyLastQty[1].sent \o LaidGrossTradeAmt[1].sent \o Paged(269, 25) \o LaidFillsGroups[1].sent \o LaidOutrightOrderEventsGroups[1].sent ] >>

(* Execution Report Trade Outright writes every byte where the model places it, and reads it from there *)
LayoutExecutionReportTradeOutright ==
    \A at \in DOMAIN LaidExecutionReportTradeOutright :
        LET laid == LaidExecutionReportTradeOutright[at]
            read == DecodeExecutionReportTradeOutright(laid.sent)
        IN  /\ EncodeExecutionReportTradeOutright(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Fills Group laid out: what each field holds, and the bytes the model sends it as *)
LaidFillsGroup2 ==
    << [ value |-> [ fillPx        |-> Placed(1, 8),
                     fillQty       |-> Placed(9, 4),
                     fillExecId    |-> Placed(13, 2),
                     fillYieldType |-> Placed(15, 1) ],
         sent  |-> Placed(1, 15) ] >>

(* Fills Group writes every byte where the model places it, and reads it from there *)
LayoutFillsGroup2 ==
    \A at \in DOMAIN LaidFillsGroup2 :
        LET laid == LaidFillsGroup2[at]
            read == DecodeFillsGroup2(laid.sent)
        IN  /\ EncodeFillsGroup2(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Fills Groups laid out: what each field holds, and the bytes the model sends it as *)
LaidFillsGroups2 ==
    << [ value |-> [ blockLength |-> Placed(1, 2),
                     fillsGroup  |-> <<LaidFillsGroup2[1].value, LaidFillsGroup2[1].value>> ],
         sent  |-> Placed(1, 2) \o <<2>> \o LaidFillsGroup2[1].sent \o LaidFillsGroup2[1].sent ] >>

(* Fills Groups writes every byte where the model places it, and reads it from there *)
LayoutFillsGroups2 ==
    \A at \in DOMAIN LaidFillsGroups2 :
        LET laid == LaidFillsGroups2[at]
            read == DecodeFillsGroups2(laid.sent)
        IN  /\ EncodeFillsGroups2(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Trade Legs Group laid out: what each field holds, and the bytes the model sends it as *)
LaidTradeLegsGroup ==
    << [ value |-> [ legExecId     |-> Placed(1, 8),
                     legLastPx     |-> Placed(9, 8),
                     legSecurityId |-> Placed(17, 4),
                     legTradeId    |-> Placed(21, 4),
                     legLastQty    |-> Placed(25, 4),
                     legSide       |-> Placed(29, 1) ],
         sent  |-> Placed(1, 29) ] >>

(* Trade Legs Group writes every byte where the model places it, and reads it from there *)
LayoutTradeLegsGroup ==
    \A at \in DOMAIN LaidTradeLegsGroup :
        LET laid == LaidTradeLegsGroup[at]
            read == DecodeTradeLegsGroup(laid.sent)
        IN  /\ EncodeTradeLegsGroup(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Trade Legs Groups laid out: what each field holds, and the bytes the model sends it as *)
LaidTradeLegsGroups ==
    << [ value |-> [ blockLength    |-> Placed(1, 2),
                     tradeLegsGroup |-> <<LaidTradeLegsGroup[1].value, LaidTradeLegsGroup[1].value>> ],
         sent  |-> Placed(1, 2) \o <<2>> \o LaidTradeLegsGroup[1].sent \o LaidTradeLegsGroup[1].sent ] >>

(* Trade Legs Groups writes every byte where the model places it, and reads it from there *)
LayoutTradeLegsGroups ==
    \A at \in DOMAIN LaidTradeLegsGroups :
        LET laid == LaidTradeLegsGroups[at]
            read == DecodeTradeLegsGroups(laid.sent)
        IN  /\ EncodeTradeLegsGroups(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Spread Order Events Group laid out: what each field holds, and the bytes the model sends it as *)
LaidSpreadOrderEventsGroup ==
    << [ value |-> [ orderEventPx     |-> Placed(1, 8),
                     orderEventText   |-> Placed(9, 5),
                     orderEventExecId |-> Placed(14, 4),
                     orderEventQty    |-> Placed(18, 4),
                     orderEventType   |-> Placed(22, 1),
                     orderEventReason |-> Placed(23, 1) ],
         sent  |-> Placed(1, 23) ] >>

(* Spread Order Events Group writes every byte where the model places it, and reads it from there *)
LayoutSpreadOrderEventsGroup ==
    \A at \in DOMAIN LaidSpreadOrderEventsGroup :
        LET laid == LaidSpreadOrderEventsGroup[at]
            read == DecodeSpreadOrderEventsGroup(laid.sent)
        IN  /\ EncodeSpreadOrderEventsGroup(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Spread Order Events Groups laid out: what each field holds, and the bytes the model sends it as *)
LaidSpreadOrderEventsGroups ==
    << [ value |-> [ blockLength            |-> Placed(1, 2),
                     spreadOrderEventsGroup |-> <<LaidSpreadOrderEventsGroup[1].value, LaidSpreadOrderEventsGroup[1].value>> ],
         sent  |-> Placed(1, 2) \o <<2>> \o LaidSpreadOrderEventsGroup[1].sent \o LaidSpreadOrderEventsGroup[1].sent ] >>

(* Spread Order Events Groups writes every byte where the model places it, and reads it from there *)
LayoutSpreadOrderEventsGroups ==
    \A at \in DOMAIN LaidSpreadOrderEventsGroups :
        LET laid == LaidSpreadOrderEventsGroups[at]
            read == DecodeSpreadOrderEventsGroups(laid.sent)
        IN  /\ EncodeSpreadOrderEventsGroups(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Execution Report Trade Spread laid out: what each field holds, and the bytes the model sends it as *)
LaidExecutionReportTradeSpread ==
    << [ value |-> [ seqNum                  |-> Placed(1, 4),
                     uuid                    |-> Placed(5, 8),
                     execId                  |-> Placed(13, 40),
                     senderId                |-> Placed(53, 20),
                     clordid                 |-> Placed(73, 20),
                     partyDetailsListReqId   |-> Placed(93, 8),
                     lastPx                  |-> Placed(101, 8),
                     orderId                 |-> Placed(109, 8),
                     price                   |-> Placed(117, 8),
                     stopPx                  |-> Placed(125, 8),
                     transactTime            |-> Placed(133, 8),
                     sendingTimeEpoch        |-> Placed(141, 8),
                     orderRequestId          |-> Placed(149, 8),
                     secExecId               |-> Placed(157, 8),
                     crossIdOptional         |-> Placed(165, 8),
                     hostCrossId             |-> Placed(173, 8),
                     location                |-> Placed(181, 5),
                     securityId              |-> Placed(186, 4),
                     orderQty                |-> Placed(190, 4),
                     lastQty                 |-> Placed(194, 4),
                     cumQty                  |-> Placed(198, 4),
                     mdTradeEntryId          |-> Placed(202, 4),
                     sideTradeId             |-> Placed(206, 4),
                     leaves                  |-> Placed(210, 4),
                     tradeDate               |-> Placed(214, 2),
                     expireDate              |-> Placed(216, 2),
                     ordStatusTrd            |-> Placed(218, 1),
                     ordTypeOptional         |-> Placed(219, 1),
                     side                    |-> Placed(220, 1),
                     timeInForce             |-> Placed(221, 1),
                     manualOrderIndicator    |-> Placed(222, 1),
                     possRetransFlag         |-> Placed(223, 1),
                     aggressorIndicator      |-> Placed(224, 1),
                     crossTypeOptional       |-> Placed(225, 1),
                     totalNumSecurities      |-> Placed(226, 1),
                     execInst                |-> Placed(227, 1),
                     executionMode           |-> Placed(228, 1),
                     liquidityFlag           |-> Placed(229, 1),
                     shortSaleType           |-> Placed(230, 1),
                     fillsGroups             |-> LaidFillsGroups2[1].value,
                     tradeLegsGroups         |-> LaidTradeLegsGroups[1].value,
                     spreadOrderEventsGroups |-> LaidSpreadOrderEventsGroups[1].value ],
         sent  |-> Placed(1, 230) \o LaidFillsGroups2[1].sent \o LaidTradeLegsGroups[1].sent \o LaidSpreadOrderEventsGroups[1].sent ] >>

(* Execution Report Trade Spread writes every byte where the model places it, and reads it from there *)
LayoutExecutionReportTradeSpread ==
    \A at \in DOMAIN LaidExecutionReportTradeSpread :
        LET laid == LaidExecutionReportTradeSpread[at]
            read == DecodeExecutionReportTradeSpread(laid.sent)
        IN  /\ EncodeExecutionReportTradeSpread(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Volatility laid out: what each field holds, and the bytes the model sends it as *)
LaidVolatility ==
    << [ value |-> [ mantissa |-> Placed(1, 8),
                     exponent |-> Placed(9, 1) ],
         sent  |-> Placed(1, 9) ] >>

(* Volatility writes every byte where the model places it, and reads it from there *)
LayoutVolatility ==
    \A at \in DOMAIN LaidVolatility :
        LET laid == LaidVolatility[at]
            read == DecodeVolatility(laid.sent)
        IN  /\ EncodeVolatility(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Option Delta laid out: what each field holds, and the bytes the model sends it as *)
LaidOptionDelta ==
    << [ value |-> [ mantissa32 |-> Placed(1, 4),
                     exponent   |-> Placed(5, 1) ],
         sent  |-> Placed(1, 5) ] >>

(* Option Delta writes every byte where the model places it, and reads it from there *)
LayoutOptionDelta ==
    \A at \in DOMAIN LaidOptionDelta :
        LET laid == LaidOptionDelta[at]
            read == DecodeOptionDelta(laid.sent)
        IN  /\ EncodeOptionDelta(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Time To Expiration laid out: what each field holds, and the bytes the model sends it as *)
LaidTimeToExpiration ==
    << [ value |-> [ mantissa32 |-> Placed(1, 4),
                     exponent   |-> Placed(5, 1) ],
         sent  |-> Placed(1, 5) ] >>

(* Time To Expiration writes every byte where the model places it, and reads it from there *)
LayoutTimeToExpiration ==
    \A at \in DOMAIN LaidTimeToExpiration :
        LET laid == LaidTimeToExpiration[at]
            read == DecodeTimeToExpiration(laid.sent)
        IN  /\ EncodeTimeToExpiration(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Risk Free Rate laid out: what each field holds, and the bytes the model sends it as *)
LaidRiskFreeRate ==
    << [ value |-> [ mantissa32 |-> Placed(1, 4),
                     exponent   |-> Placed(5, 1) ],
         sent  |-> Placed(1, 5) ] >>

(* Risk Free Rate writes every byte where the model places it, and reads it from there *)
LayoutRiskFreeRate ==
    \A at \in DOMAIN LaidRiskFreeRate :
        LET laid == LaidRiskFreeRate[at]
            read == DecodeRiskFreeRate(laid.sent)
        IN  /\ EncodeRiskFreeRate(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Calculated Ccy Last Qty laid out: what each field holds, and the bytes the model sends it as *)
LaidCalculatedCcyLastQty2 ==
    << [ value |-> [ mantissa |-> Placed(1, 8),
                     exponent |-> Placed(9, 1) ],
         sent  |-> Placed(1, 9) ] >>

(* Calculated Ccy Last Qty writes every byte where the model places it, and reads it from there *)
LayoutCalculatedCcyLastQty2 ==
    \A at \in DOMAIN LaidCalculatedCcyLastQty2 :
        LET laid == LaidCalculatedCcyLastQty2[at]
            read == DecodeCalculatedCcyLastQty2(laid.sent)
        IN  /\ EncodeCalculatedCcyLastQty2(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Gross Trade Amt laid out: what each field holds, and the bytes the model sends it as *)
LaidGrossTradeAmt2 ==
    << [ value |-> [ mantissa |-> Placed(1, 8),
                     exponent |-> Placed(9, 1) ],
         sent  |-> Placed(1, 9) ] >>

(* Gross Trade Amt writes every byte where the model places it, and reads it from there *)
LayoutGrossTradeAmt2 ==
    \A at \in DOMAIN LaidGrossTradeAmt2 :
        LET laid == LaidGrossTradeAmt2[at]
            read == DecodeGrossTradeAmt2(laid.sent)
        IN  /\ EncodeGrossTradeAmt2(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Fills Group laid out: what each field holds, and the bytes the model sends it as *)
LaidFillsGroup3 ==
    << [ value |-> [ fillPx        |-> Placed(1, 8),
                     fillQty       |-> Placed(9, 4),
                     fillExecId    |-> Placed(13, 2),
                     fillYieldType |-> Placed(15, 1) ],
         sent  |-> Placed(1, 15) ] >>

(* Fills Group writes every byte where the model places it, and reads it from there *)
LayoutFillsGroup3 ==
    \A at \in DOMAIN LaidFillsGroup3 :
        LET laid == LaidFillsGroup3[at]
            read == DecodeFillsGroup3(laid.sent)
        IN  /\ EncodeFillsGroup3(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Fills Groups laid out: what each field holds, and the bytes the model sends it as *)
LaidFillsGroups3 ==
    << [ value |-> [ blockLength |-> Placed(1, 2),
                     fillsGroup  |-> <<LaidFillsGroup3[1].value, LaidFillsGroup3[1].value>> ],
         sent  |-> Placed(1, 2) \o <<2>> \o LaidFillsGroup3[1].sent \o LaidFillsGroup3[1].sent ] >>

(* Fills Groups writes every byte where the model places it, and reads it from there *)
LayoutFillsGroups3 ==
    \A at \in DOMAIN LaidFillsGroups3 :
        LET laid == LaidFillsGroups3[at]
            read == DecodeFillsGroups3(laid.sent)
        IN  /\ EncodeFillsGroups3(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Contra Gross Trade Amt laid out: what each field holds, and the bytes the model sends it as *)
LaidContraGrossTradeAmt2 ==
    << [ value |-> [ mantissa |-> Placed(1, 8),
                     exponent |-> Placed(9, 1) ],
         sent  |-> Placed(1, 9) ] >>

(* Contra Gross Trade Amt writes every byte where the model places it, and reads it from there *)
LayoutContraGrossTradeAmt2 ==
    \A at \in DOMAIN LaidContraGrossTradeAmt2 :
        LET laid == LaidContraGrossTradeAmt2[at]
            read == DecodeContraGrossTradeAmt2(laid.sent)
        IN  /\ EncodeContraGrossTradeAmt2(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Contra Calculated Ccy Last Qty laid out: what each field holds, and the bytes the model sends it as *)
LaidContraCalculatedCcyLastQty2 ==
    << [ value |-> [ mantissa |-> Placed(1, 8),
                     exponent |-> Placed(9, 1) ],
         sent  |-> Placed(1, 9) ] >>

(* Contra Calculated Ccy Last Qty writes every byte where the model places it, and reads it from there *)
LayoutContraCalculatedCcyLastQty2 ==
    \A at \in DOMAIN LaidContraCalculatedCcyLastQty2 :
        LET laid == LaidContraCalculatedCcyLastQty2[at]
            read == DecodeContraCalculatedCcyLastQty2(laid.sent)
        IN  /\ EncodeContraCalculatedCcyLastQty2(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Spread Leg Order Events Group laid out: what each field holds, and the bytes the model sends it as *)
LaidSpreadLegOrderEventsGroup ==
    << [ value |-> [ orderEventPx               |-> Placed(1, 8),
                     orderEventText             |-> Placed(9, 5),
                     orderEventExecId           |-> Placed(14, 4),
                     orderEventQty              |-> Placed(18, 4),
                     orderEventType             |-> Placed(22, 1),
                     orderEventReason           |-> Placed(23, 1),
                     contraGrossTradeAmt        |-> LaidContraGrossTradeAmt2[1].value,
                     contraCalculatedCcyLastQty |-> LaidContraCalculatedCcyLastQty2[1].value ],
         sent  |-> Placed(1, 23) \o LaidContraGrossTradeAmt2[1].sent \o LaidContraCalculatedCcyLastQty2[1].sent ] >>

(* Spread Leg Order Events Group writes every byte where the model places it, and reads it from there *)
LayoutSpreadLegOrderEventsGroup ==
    \A at \in DOMAIN LaidSpreadLegOrderEventsGroup :
        LET laid == LaidSpreadLegOrderEventsGroup[at]
            read == DecodeSpreadLegOrderEventsGroup(laid.sent)
        IN  /\ EncodeSpreadLegOrderEventsGroup(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Spread Leg Order Events Groups laid out: what each field holds, and the bytes the model sends it as *)
LaidSpreadLegOrderEventsGroups ==
    << [ value |-> [ blockLength               |-> Placed(1, 2),
                     spreadLegOrderEventsGroup |-> <<LaidSpreadLegOrderEventsGroup[1].value, LaidSpreadLegOrderEventsGroup[1].value>> ],
         sent  |-> Placed(1, 2) \o <<2>> \o LaidSpreadLegOrderEventsGroup[1].sent \o LaidSpreadLegOrderEventsGroup[1].sent ] >>

(* Spread Leg Order Events Groups writes every byte where the model places it, and reads it from there *)
LayoutSpreadLegOrderEventsGroups ==
    \A at \in DOMAIN LaidSpreadLegOrderEventsGroups :
        LET laid == LaidSpreadLegOrderEventsGroups[at]
            read == DecodeSpreadLegOrderEventsGroups(laid.sent)
        IN  /\ EncodeSpreadLegOrderEventsGroups(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Execution Report Trade Spread Leg laid out: what each field holds, and the bytes the model sends it as *)
LaidExecutionReportTradeSpreadLeg ==
    << [ value |-> [ seqNum                     |-> Placed(1, 4),
                     uuid                       |-> Placed(5, 8),
                     execId                     |-> Placed(13, 40),
                     senderId                   |-> Placed(53, 20),
                     clordid                    |-> Placed(73, 20),
                     volatility                 |-> LaidVolatility[1].value,
                     partyDetailsListReqId      |-> Placed(102, 8),
                     lastPx                     |-> Placed(110, 8),
                     orderId                    |-> Placed(118, 8),
                     underlyingPx               |-> Placed(126, 8),
                     transactTime               |-> Placed(134, 8),
                     sendingTimeEpoch           |-> Placed(142, 8),
                     secExecId                  |-> Placed(150, 8),
                     location                   |-> Placed(158, 5),
                     optionDelta                |-> LaidOptionDelta[1].value,
                     timeToExpiration           |-> LaidTimeToExpiration[1].value,
                     riskFreeRate               |-> LaidRiskFreeRate[1].value,
                     securityId                 |-> Placed(178, 4),
                     lastQty                    |-> Placed(182, 4),
                     cumQty                     |-> Placed(186, 4),
                     sideTradeId                |-> Placed(190, 4),
                     tradeDate                  |-> Placed(194, 2),
                     ordStatusTrd               |-> Placed(196, 1),
                     ordTypeOptional            |-> Placed(197, 1),
                     side                       |-> Placed(198, 1),
                     possRetransFlag            |-> Placed(199, 1),
                     settlDate                  |-> Placed(200, 2),
                     calculatedCcyLastQty       |-> LaidCalculatedCcyLastQty2[1].value,
                     grossTradeAmt              |-> LaidGrossTradeAmt2[1].value,
                     fillsGroups                |-> LaidFillsGroups3[1].value,
                     spreadLegOrderEventsGroups |-> LaidSpreadLegOrderEventsGroups[1].value ],
         sent  |-> Placed(1, 92) \o LaidVolatility[1].sent \o Placed(102, 61) \o LaidOptionDelta[1].sent \o LaidTimeToExpiration[1].sent \o LaidRiskFreeRate[1].sent \o Placed(178, 24) \o LaidCalculatedCcyLastQty2[1].sent \o LaidGrossTradeAmt2[1].sent \o LaidFillsGroups3[1].sent \o LaidSpreadLegOrderEventsGroups[1].sent ] >>

(* Execution Report Trade Spread Leg writes every byte where the model places it, and reads it from there *)
LayoutExecutionReportTradeSpreadLeg ==
    \A at \in DOMAIN LaidExecutionReportTradeSpreadLeg :
        LET laid == LaidExecutionReportTradeSpreadLeg[at]
            read == DecodeExecutionReportTradeSpreadLeg(laid.sent)
        IN  /\ EncodeExecutionReportTradeSpreadLeg(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Execution Report Modify laid out: what each field holds, and the bytes the model sends it as *)
LaidExecutionReportModify ==
    << [ value |-> [ seqNum                |-> Placed(1, 4),
                     uuid                  |-> Placed(5, 8),
                     execId                |-> Placed(13, 40),
                     senderId              |-> Placed(53, 20),
                     clordid               |-> Placed(73, 20),
                     partyDetailsListReqId |-> Placed(93, 8),
                     orderId               |-> Placed(101, 8),
                     price                 |-> Placed(109, 8),
                     stopPx                |-> Placed(117, 8),
                     transactTime          |-> Placed(125, 8),
                     sendingTimeEpoch      |-> Placed(133, 8),
                     orderRequestId        |-> Placed(141, 8),
                     crossIdOptional       |-> Placed(149, 8),
                     hostCrossId           |-> Placed(157, 8),
                     location              |-> Placed(165, 5),
                     securityId            |-> Placed(170, 4),
                     orderQty              |-> Placed(174, 4),
                     cumQty                |-> Placed(178, 4),
                     leaves                |-> Placed(182, 4),
                     minQty                |-> Placed(186, 4),
                     displayQty            |-> Placed(190, 4),
                     expireDate            |-> Placed(194, 2),
                     delayDuration         |-> Placed(196, 2),
                     ordTypeOptional       |-> Placed(198, 1),
                     side                  |-> Placed(199, 1),
                     timeInForce           |-> Placed(200, 1),
                     manualOrderIndicator  |-> Placed(201, 1),
                     possRetransFlag       |-> Placed(202, 1),
                     splitMsg              |-> Placed(203, 1),
                     crossTypeOptional     |-> Placed(204, 1),
                     execInst              |-> Placed(205, 1),
                     executionMode         |-> Placed(206, 1),
                     liquidityFlag         |-> Placed(207, 1),
                     managedOrder          |-> Placed(208, 1),
                     shortSaleType         |-> Placed(209, 1),
                     delayToTime           |-> Placed(210, 8),
                     discretionPrice       |-> Placed(218, 8),
                     priorityIndicator     |-> Placed(226, 1) ],
         sent  |-> Placed(1, 226) ] >>

(* Execution Report Modify writes every byte where the model places it, and reads it from there *)
LayoutExecutionReportModify ==
    \A at \in DOMAIN LaidExecutionReportModify :
        LET laid == LaidExecutionReportModify[at]
            read == DecodeExecutionReportModify(laid.sent)
        IN  /\ EncodeExecutionReportModify(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Execution Report Status laid out: what each field holds, and the bytes the model sends it as *)
LaidExecutionReportStatus ==
    LET first ==
            [ seqNum                  |-> Placed(1, 4),
              uuid                    |-> Placed(5, 8),
              text                    |-> Placed(13, 256),
              execId                  |-> Placed(269, 40),
              senderId                |-> Placed(309, 20),
              clordid                 |-> Placed(329, 20),
              partyDetailsListReqId   |-> Placed(349, 8),
              orderId                 |-> Placed(357, 8),
              priceOptional           |-> Placed(365, 8),
              stopPx                  |-> Placed(373, 8),
              transactTime            |-> Placed(381, 8),
              sendingTimeEpoch        |-> Placed(389, 8),
              orderRequestId          |-> Placed(397, 8),
              ordStatusReqIdOptional  |-> Placed(405, 8),
              massStatusReqIdOptional |-> Placed(413, 8),
              crossIdOptional         |-> Placed(421, 8),
              hostCrossId             |-> Placed(429, 8),
              location                |-> Placed(437, 5),
              securityId              |-> Placed(442, 4),
              orderQty                |-> Placed(446, 4),
              cumQty                  |-> Placed(450, 4),
              leaves                  |-> Placed(454, 4),
              minQty                  |-> Placed(458, 4),
              displayQty              |-> Placed(462, 4),
              expireDate              |-> Placed(466, 2),
              ordStatus               |-> Placed(468, 1),
              ordTypeOptional         |-> Placed(469, 1),
              side                    |-> Placed(470, 1),
              timeInForce             |-> Placed(471, 1),
              manualOrderIndicator    |-> Placed(472, 1),
              possRetransFlag         |-> Placed(473, 1),
              lastRptRequested        |-> Placed(474, 1),
              crossTypeOptional       |-> Placed(475, 1),
              execInst                |-> Placed(476, 1),
              executionMode           |-> Placed(477, 1),
              liquidityFlag           |-> Placed(478, 1),
              managedOrder            |-> Placed(479, 1),
              shortSaleType           |-> Placed(480, 1),
              discretionPrice         |-> Placed(481, 8),
              reservationPrice        |-> Placed(489, 8),
              priorityIndicator       |-> Placed(497, 1),
              origOrderUser           |-> Placed(498, 8),
              cancelText              |-> Placed(506, 8) ]
    IN
    << [ value |-> first,
         sent  |-> Placed(1, 513) ],
       [ value |-> [first EXCEPT !.seqNum = Paged(1, 4), !.uuid = Paged(5, 8), !.text = Paged(13, 256), !.execId = Paged(269, 40), !.senderId = Paged(309, 20), !.clordid = Paged(329, 20), !.partyDetailsListReqId = Paged(349, 8), !.orderId = Paged(357, 8), !.priceOptional = Paged(365, 8), !.stopPx = Paged(373, 8), !.transactTime = Paged(381, 8), !.sendingTimeEpoch = Paged(389, 8), !.orderRequestId = Paged(397, 8), !.ordStatusReqIdOptional = Paged(405, 8), !.massStatusReqIdOptional = Paged(413, 8), !.crossIdOptional = Paged(421, 8), !.hostCrossId = Paged(429, 8), !.location = Paged(437, 5), !.securityId = Paged(442, 4), !.orderQty = Paged(446, 4), !.cumQty = Paged(450, 4), !.leaves = Paged(454, 4), !.minQty = Paged(458, 4), !.displayQty = Paged(462, 4), !.expireDate = Paged(466, 2), !.ordStatus = Paged(468, 1), !.ordTypeOptional = Paged(469, 1), !.side = Paged(470, 1), !.timeInForce = Paged(471, 1), !.manualOrderIndicator = Paged(472, 1), !.possRetransFlag = Paged(473, 1), !.lastRptRequested = Paged(474, 1), !.crossTypeOptional = Paged(475, 1), !.execInst = Paged(476, 1), !.executionMode = Paged(477, 1), !.liquidityFlag = Paged(478, 1), !.managedOrder = Paged(479, 1), !.shortSaleType = Paged(480, 1), !.discretionPrice = Paged(481, 8), !.reservationPrice = Paged(489, 8), !.priorityIndicator = Paged(497, 1), !.origOrderUser = Paged(498, 8), !.cancelText = Paged(506, 8)],
         sent  |-> Paged(1, 513) ] >>

(* Execution Report Status writes every byte where the model places it, and reads it from there *)
LayoutExecutionReportStatus ==
    \A at \in DOMAIN LaidExecutionReportStatus :
        LET laid == LaidExecutionReportStatus[at]
            read == DecodeExecutionReportStatus(laid.sent)
        IN  /\ EncodeExecutionReportStatus(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Execution Report Cancel laid out: what each field holds, and the bytes the model sends it as *)
LaidExecutionReportCancel ==
    << [ value |-> [ seqNum                |-> Placed(1, 4),
                     uuid                  |-> Placed(5, 8),
                     execId                |-> Placed(13, 40),
                     senderId              |-> Placed(53, 20),
                     clordid               |-> Placed(73, 20),
                     partyDetailsListReqId |-> Placed(93, 8),
                     orderId               |-> Placed(101, 8),
                     price                 |-> Placed(109, 8),
                     stopPx                |-> Placed(117, 8),
                     transactTime          |-> Placed(125, 8),
                     sendingTimeEpoch      |-> Placed(133, 8),
                     orderRequestId        |-> Placed(141, 8),
                     crossIdOptional       |-> Placed(149, 8),
                     hostCrossId           |-> Placed(157, 8),
                     location              |-> Placed(165, 5),
                     securityId            |-> Placed(170, 4),
                     orderQty              |-> Placed(174, 4),
                     cumQty                |-> Placed(178, 4),
                     minQty                |-> Placed(182, 4),
                     displayQty            |-> Placed(186, 4),
                     expireDate            |-> Placed(190, 2),
                     delayDuration         |-> Placed(192, 2),
                     ordTypeOptional       |-> Placed(194, 1),
                     side                  |-> Placed(195, 1),
                     timeInForce           |-> Placed(196, 1),
                     manualOrderIndicator  |-> Placed(197, 1),
                     possRetransFlag       |-> Placed(198, 1),
                     splitMsg              |-> Placed(199, 1),
                     execRestatementReason |-> Placed(200, 1),
                     crossTypeOptional     |-> Placed(201, 1),
                     execInst              |-> Placed(202, 1),
                     executionMode         |-> Placed(203, 1),
                     liquidityFlag         |-> Placed(204, 1),
                     managedOrder          |-> Placed(205, 1),
                     shortSaleType         |-> Placed(206, 1),
                     delayToTime           |-> Placed(207, 8),
                     discretionPrice       |-> Placed(215, 8),
                     reservationPrice      |-> Placed(223, 8),
                     priorityIndicator     |-> Placed(231, 1),
                     origOrderUser         |-> Placed(232, 8),
                     cancelText            |-> Placed(240, 8) ],
         sent  |-> Placed(1, 247) ] >>

(* Execution Report Cancel writes every byte where the model places it, and reads it from there *)
LayoutExecutionReportCancel ==
    \A at \in DOMAIN LaidExecutionReportCancel :
        LET laid == LaidExecutionReportCancel[at]
            read == DecodeExecutionReportCancel(laid.sent)
        IN  /\ EncodeExecutionReportCancel(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Order Cancel Reject laid out: what each field holds, and the bytes the model sends it as *)
LaidOrderCancelReject ==
    LET first ==
            [ seqNum                |-> Placed(1, 4),
              uuid                  |-> Placed(5, 8),
              text                  |-> Placed(13, 256),
              execId                |-> Placed(269, 40),
              senderId              |-> Placed(309, 20),
              clordid               |-> Placed(329, 20),
              partyDetailsListReqId |-> Placed(349, 8),
              orderId               |-> Placed(357, 8),
              transactTime          |-> Placed(365, 8),
              sendingTimeEpoch      |-> Placed(373, 8),
              orderRequestId        |-> Placed(381, 8),
              location              |-> Placed(389, 5),
              cxlRejReason          |-> Placed(394, 2),
              delayDuration         |-> Placed(396, 2),
              manualOrderIndicator  |-> Placed(398, 1),
              possRetransFlag       |-> Placed(399, 1),
              splitMsg              |-> Placed(400, 1),
              liquidityFlag         |-> Placed(401, 1),
              delayToTime           |-> Placed(402, 8) ]
    IN
    << [ value |-> first,
         sent  |-> Placed(1, 409) ],
       [ value |-> [first EXCEPT !.seqNum = Paged(1, 4), !.uuid = Paged(5, 8), !.text = Paged(13, 256), !.execId = Paged(269, 40), !.senderId = Paged(309, 20), !.clordid = Paged(329, 20), !.partyDetailsListReqId = Paged(349, 8), !.orderId = Paged(357, 8), !.transactTime = Paged(365, 8), !.sendingTimeEpoch = Paged(373, 8), !.orderRequestId = Paged(381, 8), !.location = Paged(389, 5), !.cxlRejReason = Paged(394, 2), !.delayDuration = Paged(396, 2), !.manualOrderIndicator = Paged(398, 1), !.possRetransFlag = Paged(399, 1), !.splitMsg = Paged(400, 1), !.liquidityFlag = Paged(401, 1), !.delayToTime = Paged(402, 8)],
         sent  |-> Paged(1, 409) ] >>

(* Order Cancel Reject writes every byte where the model places it, and reads it from there *)
LayoutOrderCancelReject ==
    \A at \in DOMAIN LaidOrderCancelReject :
        LET laid == LaidOrderCancelReject[at]
            read == DecodeOrderCancelReject(laid.sent)
        IN  /\ EncodeOrderCancelReject(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Order Cancel Replace Reject laid out: what each field holds, and the bytes the model sends it as *)
LaidOrderCancelReplaceReject ==
    LET first ==
            [ seqNum                |-> Placed(1, 4),
              uuid                  |-> Placed(5, 8),
              text                  |-> Placed(13, 256),
              execId                |-> Placed(269, 40),
              senderId              |-> Placed(309, 20),
              clordid               |-> Placed(329, 20),
              partyDetailsListReqId |-> Placed(349, 8),
              orderId               |-> Placed(357, 8),
              transactTime          |-> Placed(365, 8),
              sendingTimeEpoch      |-> Placed(373, 8),
              orderRequestId        |-> Placed(381, 8),
              location              |-> Placed(389, 5),
              cxlRejReason          |-> Placed(394, 2),
              delayDuration         |-> Placed(396, 2),
              manualOrderIndicator  |-> Placed(398, 1),
              possRetransFlag       |-> Placed(399, 1),
              splitMsg              |-> Placed(400, 1),
              liquidityFlag         |-> Placed(401, 1),
              delayToTime           |-> Placed(402, 8) ]
    IN
    << [ value |-> first,
         sent  |-> Placed(1, 409) ],
       [ value |-> [first EXCEPT !.seqNum = Paged(1, 4), !.uuid = Paged(5, 8), !.text = Paged(13, 256), !.execId = Paged(269, 40), !.senderId = Paged(309, 20), !.clordid = Paged(329, 20), !.partyDetailsListReqId = Paged(349, 8), !.orderId = Paged(357, 8), !.transactTime = Paged(365, 8), !.sendingTimeEpoch = Paged(373, 8), !.orderRequestId = Paged(381, 8), !.location = Paged(389, 5), !.cxlRejReason = Paged(394, 2), !.delayDuration = Paged(396, 2), !.manualOrderIndicator = Paged(398, 1), !.possRetransFlag = Paged(399, 1), !.splitMsg = Paged(400, 1), !.liquidityFlag = Paged(401, 1), !.delayToTime = Paged(402, 8)],
         sent  |-> Paged(1, 409) ] >>

(* Order Cancel Replace Reject writes every byte where the model places it, and reads it from there *)
LayoutOrderCancelReplaceReject ==
    \A at \in DOMAIN LaidOrderCancelReplaceReject :
        LET laid == LaidOrderCancelReplaceReject[at]
            read == DecodeOrderCancelReplaceReject(laid.sent)
        IN  /\ EncodeOrderCancelReplaceReject(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Party Details Group laid out: what each field holds, and the bytes the model sends it as *)
LaidPartyDetailsGroup2 ==
    << [ value |-> [ partyDetailId   |-> Placed(1, 20),
                     partyDetailRole |-> Placed(21, 2) ],
         sent  |-> Placed(1, 22) ] >>

(* Party Details Group writes every byte where the model places it, and reads it from there *)
LayoutPartyDetailsGroup2 ==
    \A at \in DOMAIN LaidPartyDetailsGroup2 :
        LET laid == LaidPartyDetailsGroup2[at]
            read == DecodePartyDetailsGroup2(laid.sent)
        IN  /\ EncodePartyDetailsGroup2(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Party Details Groups laid out: what each field holds, and the bytes the model sends it as *)
LaidPartyDetailsGroups2 ==
    << [ value |-> [ blockLength       |-> Placed(1, 2),
                     partyDetailsGroup |-> <<LaidPartyDetailsGroup2[1].value, LaidPartyDetailsGroup2[1].value>> ],
         sent  |-> Placed(1, 2) \o <<2>> \o LaidPartyDetailsGroup2[1].sent \o LaidPartyDetailsGroup2[1].sent ] >>

(* Party Details Groups writes every byte where the model places it, and reads it from there *)
LayoutPartyDetailsGroups2 ==
    \A at \in DOMAIN LaidPartyDetailsGroups2 :
        LET laid == LaidPartyDetailsGroups2[at]
            read == DecodePartyDetailsGroups2(laid.sent)
        IN  /\ EncodePartyDetailsGroups2(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Trd Reg Publications Group laid out: what each field holds, and the bytes the model sends it as *)
LaidTrdRegPublicationsGroup2 ==
    << [ value |-> [ trdRegPublicationType   |-> Placed(1, 1),
                     trdRegPublicationReason |-> Placed(2, 1) ],
         sent  |-> Placed(1, 2) ] >>

(* Trd Reg Publications Group writes every byte where the model places it, and reads it from there *)
LayoutTrdRegPublicationsGroup2 ==
    \A at \in DOMAIN LaidTrdRegPublicationsGroup2 :
        LET laid == LaidTrdRegPublicationsGroup2[at]
            read == DecodeTrdRegPublicationsGroup2(laid.sent)
        IN  /\ EncodeTrdRegPublicationsGroup2(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Trd Reg Publications Groups laid out: what each field holds, and the bytes the model sends it as *)
LaidTrdRegPublicationsGroups2 ==
    << [ value |-> [ blockLength             |-> Placed(1, 2),
                     trdRegPublicationsGroup |-> <<LaidTrdRegPublicationsGroup2[1].value, LaidTrdRegPublicationsGroup2[1].value>> ],
         sent  |-> Placed(1, 2) \o <<2>> \o LaidTrdRegPublicationsGroup2[1].sent \o LaidTrdRegPublicationsGroup2[1].sent ] >>

(* Trd Reg Publications Groups writes every byte where the model places it, and reads it from there *)
LayoutTrdRegPublicationsGroups2 ==
    \A at \in DOMAIN LaidTrdRegPublicationsGroups2 :
        LET laid == LaidTrdRegPublicationsGroups2[at]
            read == DecodeTrdRegPublicationsGroups2(laid.sent)
        IN  /\ EncodeTrdRegPublicationsGroups2(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Party Details List Report laid out: what each field holds, and the bytes the model sends it as *)
LaidPartyDetailsListReport ==
    << [ value |-> [ seqNum                         |-> Placed(1, 4),
                     uuid                           |-> Placed(5, 8),
                     avgPxGroupId                   |-> Placed(13, 20),
                     partyDetailsListReqId          |-> Placed(33, 8),
                     partyDetailsListReportId       |-> Placed(41, 8),
                     sendingTimeEpoch               |-> Placed(49, 8),
                     selfMatchPreventionId          |-> Placed(57, 8),
                     totNumParties                  |-> Placed(65, 2),
                     requestResult                  |-> Placed(67, 1),
                     lastFragment                   |-> Placed(68, 1),
                     custOrderCapacity              |-> Placed(69, 1),
                     clearingAccountType            |-> Placed(70, 1),
                     selfMatchPreventionInstruction |-> Placed(71, 1),
                     avgPxIndicator                 |-> Placed(72, 1),
                     clearingTradePriceType         |-> Placed(73, 1),
                     cmtaGiveupCd                   |-> Placed(74, 1),
                     custOrderHandlingInst          |-> Placed(75, 1),
                     executor                       |-> Placed(76, 8),
                     idmShortCode                   |-> Placed(84, 8),
                     possRetransFlag                |-> Placed(92, 1),
                     splitMsg                       |-> Placed(93, 1),
                     partyDetailsGroups             |-> LaidPartyDetailsGroups2[1].value,
                     trdRegPublicationsGroups       |-> LaidTrdRegPublicationsGroups2[1].value ],
         sent  |-> Placed(1, 93) \o LaidPartyDetailsGroups2[1].sent \o LaidTrdRegPublicationsGroups2[1].sent ] >>

(* Party Details List Report writes every byte where the model places it, and reads it from there *)
LayoutPartyDetailsListReport ==
    \A at \in DOMAIN LaidPartyDetailsListReport :
        LET laid == LaidPartyDetailsListReport[at]
            read == DecodePartyDetailsListReport(laid.sent)
        IN  /\ EncodePartyDetailsListReport(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Quote Ack Entries Group laid out: what each field holds, and the bytes the model sends it as *)
LaidQuoteAckEntriesGroup ==
    << [ value |-> [ quoteEntryId           |-> Placed(1, 4),
                     securityId             |-> Placed(5, 4),
                     quoteSetId             |-> Placed(9, 2),
                     quoteEntryRejectReason |-> Placed(11, 1) ],
         sent  |-> Placed(1, 11) ] >>

(* Quote Ack Entries Group writes every byte where the model places it, and reads it from there *)
LayoutQuoteAckEntriesGroup ==
    \A at \in DOMAIN LaidQuoteAckEntriesGroup :
        LET laid == LaidQuoteAckEntriesGroup[at]
            read == DecodeQuoteAckEntriesGroup(laid.sent)
        IN  /\ EncodeQuoteAckEntriesGroup(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Quote Ack Entries Groups laid out: what each field holds, and the bytes the model sends it as *)
LaidQuoteAckEntriesGroups ==
    << [ value |-> [ blockLength          |-> Placed(1, 2),
                     quoteAckEntriesGroup |-> <<LaidQuoteAckEntriesGroup[1].value, LaidQuoteAckEntriesGroup[1].value>> ],
         sent  |-> Placed(1, 2) \o <<2>> \o LaidQuoteAckEntriesGroup[1].sent \o LaidQuoteAckEntriesGroup[1].sent ] >>

(* Quote Ack Entries Groups writes every byte where the model places it, and reads it from there *)
LayoutQuoteAckEntriesGroups ==
    \A at \in DOMAIN LaidQuoteAckEntriesGroups :
        LET laid == LaidQuoteAckEntriesGroups[at]
            read == DecodeQuoteAckEntriesGroups(laid.sent)
        IN  /\ EncodeQuoteAckEntriesGroups(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Mass Quote Ack laid out: what each field holds, and the bytes the model sends it as *)
LaidMassQuoteAck ==
    LET first ==
            [ seqNum                    |-> Placed(1, 4),
              uuid                      |-> Placed(5, 8),
              text                      |-> Placed(13, 256),
              senderId                  |-> Placed(269, 20),
              partyDetailsListReqId     |-> Placed(289, 8),
              requestTime               |-> Placed(297, 8),
              sendingTimeEpoch          |-> Placed(305, 8),
              quoteReqIdOptional        |-> Placed(313, 8),
              location                  |-> Placed(321, 5),
              quoteId                   |-> Placed(326, 4),
              quoteRejectReason         |-> Placed(330, 2),
              delayDuration             |-> Placed(332, 2),
              quoteAckStatus            |-> Placed(334, 1),
              manualOrderIndicator      |-> Placed(335, 1),
              noProcessedEntries        |-> Placed(336, 1),
              mmProtectionReset         |-> Placed(337, 1),
              splitMsg                  |-> Placed(338, 1),
              liquidityFlag             |-> Placed(339, 1),
              shortSaleType             |-> Placed(340, 1),
              totNoQuoteEntriesOptional |-> Placed(341, 1),
              possRetransFlag           |-> Placed(342, 1),
              delayToTime               |-> Placed(343, 8),
              quoteEntryOpen            |-> Placed(351, 1),
              quoteEntryControl         |-> Placed(352, 1),
              quoteAckEntriesGroups     |-> LaidQuoteAckEntriesGroups[1].value ]
    IN
    << [ value |-> first,
         sent  |-> Placed(1, 352) \o LaidQuoteAckEntriesGroups[1].sent ],
       [ value |-> [first EXCEPT !.seqNum = Paged(1, 4), !.uuid = Paged(5, 8), !.text = Paged(13, 256), !.senderId = Paged(269, 20), !.partyDetailsListReqId = Paged(289, 8), !.requestTime = Paged(297, 8), !.sendingTimeEpoch = Paged(305, 8), !.quoteReqIdOptional = Paged(313, 8), !.location = Paged(321, 5), !.quoteId = Paged(326, 4), !.quoteRejectReason = Paged(330, 2), !.delayDuration = Paged(332, 2), !.quoteAckStatus = Paged(334, 1), !.manualOrderIndicator = Paged(335, 1), !.noProcessedEntries = Paged(336, 1), !.mmProtectionReset = Paged(337, 1), !.splitMsg = Paged(338, 1), !.liquidityFlag = Paged(339, 1), !.shortSaleType = Paged(340, 1), !.totNoQuoteEntriesOptional = Paged(341, 1), !.possRetransFlag = Paged(342, 1), !.delayToTime = Paged(343, 8), !.quoteEntryOpen = Paged(351, 1), !.quoteEntryControl = Paged(352, 1)],
         sent  |-> Paged(1, 352) \o LaidQuoteAckEntriesGroups[1].sent ] >>

(* Mass Quote Ack writes every byte where the model places it, and reads it from there *)
LayoutMassQuoteAck ==
    \A at \in DOMAIN LaidMassQuoteAck :
        LET laid == LaidMassQuoteAck[at]
            read == DecodeMassQuoteAck(laid.sent)
        IN  /\ EncodeMassQuoteAck(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Request For Quote Ack laid out: what each field holds, and the bytes the model sends it as *)
LaidRequestForQuoteAck ==
    LET first ==
            [ seqNum                |-> Placed(1, 4),
              uuid                  |-> Placed(5, 8),
              text                  |-> Placed(13, 256),
              senderId              |-> Placed(269, 20),
              exchangeQuoteReqId    |-> Placed(289, 17),
              partyDetailsListReqId |-> Placed(306, 8),
              requestTime           |-> Placed(314, 8),
              sendingTimeEpoch      |-> Placed(322, 8),
              quoteReqId            |-> Placed(330, 8),
              location              |-> Placed(338, 5),
              quoteRejectReason     |-> Placed(343, 2),
              delayDuration         |-> Placed(345, 2),
              quoteAckStatus        |-> Placed(347, 1),
              manualOrderIndicator  |-> Placed(348, 1),
              splitMsg              |-> Placed(349, 1),
              possRetransFlag       |-> Placed(350, 1),
              delayToTime           |-> Placed(351, 8) ]
    IN
    << [ value |-> first,
         sent  |-> Placed(1, 358) ],
       [ value |-> [first EXCEPT !.seqNum = Paged(1, 4), !.uuid = Paged(5, 8), !.text = Paged(13, 256), !.senderId = Paged(269, 20), !.exchangeQuoteReqId = Paged(289, 17), !.partyDetailsListReqId = Paged(306, 8), !.requestTime = Paged(314, 8), !.sendingTimeEpoch = Paged(322, 8), !.quoteReqId = Paged(330, 8), !.location = Paged(338, 5), !.quoteRejectReason = Paged(343, 2), !.delayDuration = Paged(345, 2), !.quoteAckStatus = Paged(347, 1), !.manualOrderIndicator = Paged(348, 1), !.splitMsg = Paged(349, 1), !.possRetransFlag = Paged(350, 1), !.delayToTime = Paged(351, 8)],
         sent  |-> Paged(1, 358) ] >>

(* Request For Quote Ack writes every byte where the model places it, and reads it from there *)
LayoutRequestForQuoteAck ==
    \A at \in DOMAIN LaidRequestForQuoteAck :
        LET laid == LaidRequestForQuoteAck[at]
            read == DecodeRequestForQuoteAck(laid.sent)
        IN  /\ EncodeRequestForQuoteAck(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Calculated Ccy Last Qty laid out: what each field holds, and the bytes the model sends it as *)
LaidCalculatedCcyLastQty3 ==
    << [ value |-> [ mantissa |-> Placed(1, 8),
                     exponent |-> Placed(9, 1) ],
         sent  |-> Placed(1, 9) ] >>

(* Calculated Ccy Last Qty writes every byte where the model places it, and reads it from there *)
LayoutCalculatedCcyLastQty3 ==
    \A at \in DOMAIN LaidCalculatedCcyLastQty3 :
        LET laid == LaidCalculatedCcyLastQty3[at]
            read == DecodeCalculatedCcyLastQty3(laid.sent)
        IN  /\ EncodeCalculatedCcyLastQty3(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Gross Trade Amt laid out: what each field holds, and the bytes the model sends it as *)
LaidGrossTradeAmt3 ==
    << [ value |-> [ mantissa |-> Placed(1, 8),
                     exponent |-> Placed(9, 1) ],
         sent  |-> Placed(1, 9) ] >>

(* Gross Trade Amt writes every byte where the model places it, and reads it from there *)
LayoutGrossTradeAmt3 ==
    \A at \in DOMAIN LaidGrossTradeAmt3 :
        LET laid == LaidGrossTradeAmt3[at]
            read == DecodeGrossTradeAmt3(laid.sent)
        IN  /\ EncodeGrossTradeAmt3(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Fills Group laid out: what each field holds, and the bytes the model sends it as *)
LaidFillsGroup4 ==
    << [ value |-> [ fillPx        |-> Placed(1, 8),
                     fillQty       |-> Placed(9, 4),
                     fillExecId    |-> Placed(13, 2),
                     fillYieldType |-> Placed(15, 1) ],
         sent  |-> Placed(1, 15) ] >>

(* Fills Group writes every byte where the model places it, and reads it from there *)
LayoutFillsGroup4 ==
    \A at \in DOMAIN LaidFillsGroup4 :
        LET laid == LaidFillsGroup4[at]
            read == DecodeFillsGroup4(laid.sent)
        IN  /\ EncodeFillsGroup4(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Fills Groups laid out: what each field holds, and the bytes the model sends it as *)
LaidFillsGroups4 ==
    << [ value |-> [ blockLength |-> Placed(1, 2),
                     fillsGroup  |-> <<LaidFillsGroup4[1].value, LaidFillsGroup4[1].value>> ],
         sent  |-> Placed(1, 2) \o <<2>> \o LaidFillsGroup4[1].sent \o LaidFillsGroup4[1].sent ] >>

(* Fills Groups writes every byte where the model places it, and reads it from there *)
LayoutFillsGroups4 ==
    \A at \in DOMAIN LaidFillsGroups4 :
        LET laid == LaidFillsGroups4[at]
            read == DecodeFillsGroups4(laid.sent)
        IN  /\ EncodeFillsGroups4(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Contra Gross Trade Amt laid out: what each field holds, and the bytes the model sends it as *)
LaidContraGrossTradeAmt3 ==
    << [ value |-> [ mantissa |-> Placed(1, 8),
                     exponent |-> Placed(9, 1) ],
         sent  |-> Placed(1, 9) ] >>

(* Contra Gross Trade Amt writes every byte where the model places it, and reads it from there *)
LayoutContraGrossTradeAmt3 ==
    \A at \in DOMAIN LaidContraGrossTradeAmt3 :
        LET laid == LaidContraGrossTradeAmt3[at]
            read == DecodeContraGrossTradeAmt3(laid.sent)
        IN  /\ EncodeContraGrossTradeAmt3(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Contra Calculated Ccy Last Qty laid out: what each field holds, and the bytes the model sends it as *)
LaidContraCalculatedCcyLastQty3 ==
    << [ value |-> [ mantissa |-> Placed(1, 8),
                     exponent |-> Placed(9, 1) ],
         sent  |-> Placed(1, 9) ] >>

(* Contra Calculated Ccy Last Qty writes every byte where the model places it, and reads it from there *)
LayoutContraCalculatedCcyLastQty3 ==
    \A at \in DOMAIN LaidContraCalculatedCcyLastQty3 :
        LET laid == LaidContraCalculatedCcyLastQty3[at]
            read == DecodeContraCalculatedCcyLastQty3(laid.sent)
        IN  /\ EncodeContraCalculatedCcyLastQty3(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Outright Trade Events Group laid out: what each field holds, and the bytes the model sends it as *)
LaidOutrightTradeEventsGroup ==
    << [ value |-> [ orderEventPx               |-> Placed(1, 8),
                     orderEventText             |-> Placed(9, 5),
                     orderEventExecId           |-> Placed(14, 4),
                     orderEventQty              |-> Placed(18, 4),
                     tradeAddendum              |-> Placed(22, 1),
                     orderEventReason           |-> Placed(23, 1),
                     originalOrderEventExecId   |-> Placed(24, 4),
                     contraGrossTradeAmt        |-> LaidContraGrossTradeAmt3[1].value,
                     contraCalculatedCcyLastQty |-> LaidContraCalculatedCcyLastQty3[1].value ],
         sent  |-> Placed(1, 27) \o LaidContraGrossTradeAmt3[1].sent \o LaidContraCalculatedCcyLastQty3[1].sent ] >>

(* Outright Trade Events Group writes every byte where the model places it, and reads it from there *)
LayoutOutrightTradeEventsGroup ==
    \A at \in DOMAIN LaidOutrightTradeEventsGroup :
        LET laid == LaidOutrightTradeEventsGroup[at]
            read == DecodeOutrightTradeEventsGroup(laid.sent)
        IN  /\ EncodeOutrightTradeEventsGroup(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Outright Trade Events Groups laid out: what each field holds, and the bytes the model sends it as *)
LaidOutrightTradeEventsGroups ==
    << [ value |-> [ blockLength              |-> Placed(1, 2),
                     outrightTradeEventsGroup |-> <<LaidOutrightTradeEventsGroup[1].value, LaidOutrightTradeEventsGroup[1].value>> ],
         sent  |-> Placed(1, 2) \o <<2>> \o LaidOutrightTradeEventsGroup[1].sent \o LaidOutrightTradeEventsGroup[1].sent ] >>

(* Outright Trade Events Groups writes every byte where the model places it, and reads it from there *)
LayoutOutrightTradeEventsGroups ==
    \A at \in DOMAIN LaidOutrightTradeEventsGroups :
        LET laid == LaidOutrightTradeEventsGroups[at]
            read == DecodeOutrightTradeEventsGroups(laid.sent)
        IN  /\ EncodeOutrightTradeEventsGroups(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Execution Report Trade Addendum Outright laid out: what each field holds, and the bytes the model sends it as *)
LaidExecutionReportTradeAddendumOutright ==
    LET first ==
            [ seqNum                    |-> Placed(1, 4),
              uuid                      |-> Placed(5, 8),
              execId                    |-> Placed(13, 40),
              senderId                  |-> Placed(53, 20),
              clordid                   |-> Placed(73, 20),
              partyDetailsListReqId     |-> Placed(93, 8),
              lastPx                    |-> Placed(101, 8),
              orderId                   |-> Placed(109, 8),
              transactTime              |-> Placed(117, 8),
              sendingTimeEpoch          |-> Placed(125, 8),
              secExecId                 |-> Placed(133, 8),
              origSecondaryExecutionId  |-> Placed(141, 8),
              location                  |-> Placed(149, 5),
              securityId                |-> Placed(154, 4),
              lastQty                   |-> Placed(158, 4),
              sideTradeId               |-> Placed(162, 4),
              origSideTradeId           |-> Placed(166, 4),
              tradeDate                 |-> Placed(170, 2),
              ordStatusTrdCxl           |-> Placed(172, 1),
              execType                  |-> Placed(173, 1),
              side                      |-> Placed(174, 1),
              manualOrderIndicator      |-> Placed(175, 1),
              possRetransFlag           |-> Placed(176, 1),
              execInst                  |-> Placed(177, 1),
              executionMode             |-> Placed(178, 1),
              liquidityFlag             |-> Placed(179, 1),
              managedOrder              |-> Placed(180, 1),
              shortSaleType             |-> Placed(181, 1),
              discretionPrice           |-> Placed(182, 8),
              trdType                   |-> Placed(190, 2),
              execRestatementReason     |-> Placed(192, 1),
              settlDate                 |-> Placed(193, 2),
              maturityDate              |-> Placed(195, 2),
              calculatedCcyLastQty      |-> LaidCalculatedCcyLastQty3[1].value,
              grossTradeAmt             |-> LaidGrossTradeAmt3[1].value,
              benchmarkPrice            |-> Placed(215, 8),
              mdTradeEntryId            |-> Placed(223, 4),
              execRefId                 |-> Placed(227, 40),
              fillsGroups               |-> LaidFillsGroups4[1].value,
              outrightTradeEventsGroups |-> LaidOutrightTradeEventsGroups[1].value ]
    IN
    << [ value |-> first,
         sent  |-> Placed(1, 196) \o LaidCalculatedCcyLastQty3[1].sent \o LaidGrossTradeAmt3[1].sent \o Placed(215, 52) \o LaidFillsGroups4[1].sent \o LaidOutrightTradeEventsGroups[1].sent ],
       [ value |-> [first EXCEPT !.seqNum = Paged(1, 4), !.uuid = Paged(5, 8), !.execId = Paged(13, 40), !.senderId = Paged(53, 20), !.clordid = Paged(73, 20), !.partyDetailsListReqId = Paged(93, 8), !.lastPx = Paged(101, 8), !.orderId = Paged(109, 8), !.transactTime = Paged(117, 8), !.sendingTimeEpoch = Paged(125, 8), !.secExecId = Paged(133, 8), !.origSecondaryExecutionId = Paged(141, 8), !.location = Paged(149, 5), !.securityId = Paged(154, 4), !.lastQty = Paged(158, 4), !.sideTradeId = Paged(162, 4), !.origSideTradeId = Paged(166, 4), !.tradeDate = Paged(170, 2), !.ordStatusTrdCxl = Paged(172, 1), !.execType = Paged(173, 1), !.side = Paged(174, 1), !.manualOrderIndicator = Paged(175, 1), !.possRetransFlag = Paged(176, 1), !.execInst = Paged(177, 1), !.executionMode = Paged(178, 1), !.liquidityFlag = Paged(179, 1), !.managedOrder = Paged(180, 1), !.shortSaleType = Paged(181, 1), !.discretionPrice = Paged(182, 8), !.trdType = Paged(190, 2), !.execRestatementReason = Paged(192, 1), !.settlDate = Paged(193, 2), !.maturityDate = Paged(195, 2), !.benchmarkPrice = Paged(215, 8), !.mdTradeEntryId = Paged(223, 4), !.execRefId = Paged(227, 40)],
         sent  |-> Paged(1, 196) \o LaidCalculatedCcyLastQty3[1].sent \o LaidGrossTradeAmt3[1].sent \o Paged(215, 52) \o LaidFillsGroups4[1].sent \o LaidOutrightTradeEventsGroups[1].sent ] >>

(* Execution Report Trade Addendum Outright writes every byte where the model places it, and reads it from there *)
LayoutExecutionReportTradeAddendumOutright ==
    \A at \in DOMAIN LaidExecutionReportTradeAddendumOutright :
        LET laid == LaidExecutionReportTradeAddendumOutright[at]
            read == DecodeExecutionReportTradeAddendumOutright(laid.sent)
        IN  /\ EncodeExecutionReportTradeAddendumOutright(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Fills Group laid out: what each field holds, and the bytes the model sends it as *)
LaidFillsGroup5 ==
    << [ value |-> [ fillPx        |-> Placed(1, 8),
                     fillQty       |-> Placed(9, 4),
                     fillExecId    |-> Placed(13, 2),
                     fillYieldType |-> Placed(15, 1) ],
         sent  |-> Placed(1, 15) ] >>

(* Fills Group writes every byte where the model places it, and reads it from there *)
LayoutFillsGroup5 ==
    \A at \in DOMAIN LaidFillsGroup5 :
        LET laid == LaidFillsGroup5[at]
            read == DecodeFillsGroup5(laid.sent)
        IN  /\ EncodeFillsGroup5(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Fills Groups laid out: what each field holds, and the bytes the model sends it as *)
LaidFillsGroups5 ==
    << [ value |-> [ blockLength |-> Placed(1, 2),
                     fillsGroup  |-> <<LaidFillsGroup5[1].value, LaidFillsGroup5[1].value>> ],
         sent  |-> Placed(1, 2) \o <<2>> \o LaidFillsGroup5[1].sent \o LaidFillsGroup5[1].sent ] >>

(* Fills Groups writes every byte where the model places it, and reads it from there *)
LayoutFillsGroups5 ==
    \A at \in DOMAIN LaidFillsGroups5 :
        LET laid == LaidFillsGroups5[at]
            read == DecodeFillsGroups5(laid.sent)
        IN  /\ EncodeFillsGroups5(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Trade Addendum Legs Group laid out: what each field holds, and the bytes the model sends it as *)
LaidTradeAddendumLegsGroup ==
    << [ value |-> [ legExecId     |-> Placed(1, 8),
                     legLastPx     |-> Placed(9, 8),
                     legExecRefId  |-> Placed(17, 8),
                     legTradeId    |-> Placed(25, 4),
                     legTradeRefId |-> Placed(29, 4),
                     legSecurityId |-> Placed(33, 4),
                     legLastQty    |-> Placed(37, 4),
                     legSide       |-> Placed(41, 1) ],
         sent  |-> Placed(1, 41) ] >>

(* Trade Addendum Legs Group writes every byte where the model places it, and reads it from there *)
LayoutTradeAddendumLegsGroup ==
    \A at \in DOMAIN LaidTradeAddendumLegsGroup :
        LET laid == LaidTradeAddendumLegsGroup[at]
            read == DecodeTradeAddendumLegsGroup(laid.sent)
        IN  /\ EncodeTradeAddendumLegsGroup(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Trade Addendum Legs Groups laid out: what each field holds, and the bytes the model sends it as *)
LaidTradeAddendumLegsGroups ==
    << [ value |-> [ blockLength            |-> Placed(1, 2),
                     tradeAddendumLegsGroup |-> <<LaidTradeAddendumLegsGroup[1].value, LaidTradeAddendumLegsGroup[1].value>> ],
         sent  |-> Placed(1, 2) \o <<2>> \o LaidTradeAddendumLegsGroup[1].sent \o LaidTradeAddendumLegsGroup[1].sent ] >>

(* Trade Addendum Legs Groups writes every byte where the model places it, and reads it from there *)
LayoutTradeAddendumLegsGroups ==
    \A at \in DOMAIN LaidTradeAddendumLegsGroups :
        LET laid == LaidTradeAddendumLegsGroups[at]
            read == DecodeTradeAddendumLegsGroups(laid.sent)
        IN  /\ EncodeTradeAddendumLegsGroups(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Spread Trade Events Group laid out: what each field holds, and the bytes the model sends it as *)
LaidSpreadTradeEventsGroup ==
    << [ value |-> [ orderEventPx             |-> Placed(1, 8),
                     orderEventText           |-> Placed(9, 5),
                     orderEventExecId         |-> Placed(14, 4),
                     orderEventQty            |-> Placed(18, 4),
                     tradeAddendum            |-> Placed(22, 1),
                     orderEventReason         |-> Placed(23, 1),
                     originalOrderEventExecId |-> Placed(24, 4) ],
         sent  |-> Placed(1, 27) ] >>

(* Spread Trade Events Group writes every byte where the model places it, and reads it from there *)
LayoutSpreadTradeEventsGroup ==
    \A at \in DOMAIN LaidSpreadTradeEventsGroup :
        LET laid == LaidSpreadTradeEventsGroup[at]
            read == DecodeSpreadTradeEventsGroup(laid.sent)
        IN  /\ EncodeSpreadTradeEventsGroup(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Spread Trade Events Groups laid out: what each field holds, and the bytes the model sends it as *)
LaidSpreadTradeEventsGroups ==
    << [ value |-> [ blockLength            |-> Placed(1, 2),
                     spreadTradeEventsGroup |-> <<LaidSpreadTradeEventsGroup[1].value, LaidSpreadTradeEventsGroup[1].value>> ],
         sent  |-> Placed(1, 2) \o <<2>> \o LaidSpreadTradeEventsGroup[1].sent \o LaidSpreadTradeEventsGroup[1].sent ] >>

(* Spread Trade Events Groups writes every byte where the model places it, and reads it from there *)
LayoutSpreadTradeEventsGroups ==
    \A at \in DOMAIN LaidSpreadTradeEventsGroups :
        LET laid == LaidSpreadTradeEventsGroups[at]
            read == DecodeSpreadTradeEventsGroups(laid.sent)
        IN  /\ EncodeSpreadTradeEventsGroups(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Execution Report Trade Addendum Spread laid out: what each field holds, and the bytes the model sends it as *)
LaidExecutionReportTradeAddendumSpread ==
    << [ value |-> [ seqNum                   |-> Placed(1, 4),
                     uuid                     |-> Placed(5, 8),
                     execId                   |-> Placed(13, 40),
                     senderId                 |-> Placed(53, 20),
                     clordid                  |-> Placed(73, 20),
                     partyDetailsListReqId    |-> Placed(93, 8),
                     lastPx                   |-> Placed(101, 8),
                     orderId                  |-> Placed(109, 8),
                     transactTime             |-> Placed(117, 8),
                     sendingTimeEpoch         |-> Placed(125, 8),
                     secExecId                |-> Placed(133, 8),
                     origSecondaryExecutionId |-> Placed(141, 8),
                     location                 |-> Placed(149, 5),
                     securityId               |-> Placed(154, 4),
                     mdTradeEntryId           |-> Placed(158, 4),
                     lastQty                  |-> Placed(162, 4),
                     sideTradeId              |-> Placed(166, 4),
                     origSideTradeId          |-> Placed(170, 4),
                     tradeDate                |-> Placed(174, 2),
                     ordStatusTrdCxl          |-> Placed(176, 1),
                     execType                 |-> Placed(177, 1),
                     ordTypeOptional          |-> Placed(178, 1),
                     side                     |-> Placed(179, 1),
                     manualOrderIndicator     |-> Placed(180, 1),
                     possRetransFlag          |-> Placed(181, 1),
                     totalNumSecurities       |-> Placed(182, 1),
                     execInst                 |-> Placed(183, 1),
                     executionMode            |-> Placed(184, 1),
                     liquidityFlag            |-> Placed(185, 1),
                     managedOrder             |-> Placed(186, 1),
                     shortSaleType            |-> Placed(187, 1),
                     execRefId                |-> Placed(188, 40),
                     fillsGroups              |-> LaidFillsGroups5[1].value,
                     tradeAddendumLegsGroups  |-> LaidTradeAddendumLegsGroups[1].value,
                     spreadTradeEventsGroups  |-> LaidSpreadTradeEventsGroups[1].value ],
         sent  |-> Placed(1, 227) \o LaidFillsGroups5[1].sent \o LaidTradeAddendumLegsGroups[1].sent \o LaidSpreadTradeEventsGroups[1].sent ] >>

(* Execution Report Trade Addendum Spread writes every byte where the model places it, and reads it from there *)
LayoutExecutionReportTradeAddendumSpread ==
    \A at \in DOMAIN LaidExecutionReportTradeAddendumSpread :
        LET laid == LaidExecutionReportTradeAddendumSpread[at]
            read == DecodeExecutionReportTradeAddendumSpread(laid.sent)
        IN  /\ EncodeExecutionReportTradeAddendumSpread(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Calculated Ccy Last Qty laid out: what each field holds, and the bytes the model sends it as *)
LaidCalculatedCcyLastQty4 ==
    << [ value |-> [ mantissa |-> Placed(1, 8),
                     exponent |-> Placed(9, 1) ],
         sent  |-> Placed(1, 9) ] >>

(* Calculated Ccy Last Qty writes every byte where the model places it, and reads it from there *)
LayoutCalculatedCcyLastQty4 ==
    \A at \in DOMAIN LaidCalculatedCcyLastQty4 :
        LET laid == LaidCalculatedCcyLastQty4[at]
            read == DecodeCalculatedCcyLastQty4(laid.sent)
        IN  /\ EncodeCalculatedCcyLastQty4(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Gross Trade Amt laid out: what each field holds, and the bytes the model sends it as *)
LaidGrossTradeAmt4 ==
    << [ value |-> [ mantissa |-> Placed(1, 8),
                     exponent |-> Placed(9, 1) ],
         sent  |-> Placed(1, 9) ] >>

(* Gross Trade Amt writes every byte where the model places it, and reads it from there *)
LayoutGrossTradeAmt4 ==
    \A at \in DOMAIN LaidGrossTradeAmt4 :
        LET laid == LaidGrossTradeAmt4[at]
            read == DecodeGrossTradeAmt4(laid.sent)
        IN  /\ EncodeGrossTradeAmt4(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Fills Group laid out: what each field holds, and the bytes the model sends it as *)
LaidFillsGroup6 ==
    << [ value |-> [ fillPx        |-> Placed(1, 8),
                     fillQty       |-> Placed(9, 4),
                     fillExecId    |-> Placed(13, 2),
                     fillYieldType |-> Placed(15, 1) ],
         sent  |-> Placed(1, 15) ] >>

(* Fills Group writes every byte where the model places it, and reads it from there *)
LayoutFillsGroup6 ==
    \A at \in DOMAIN LaidFillsGroup6 :
        LET laid == LaidFillsGroup6[at]
            read == DecodeFillsGroup6(laid.sent)
        IN  /\ EncodeFillsGroup6(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Fills Groups laid out: what each field holds, and the bytes the model sends it as *)
LaidFillsGroups6 ==
    << [ value |-> [ blockLength |-> Placed(1, 2),
                     fillsGroup  |-> <<LaidFillsGroup6[1].value, LaidFillsGroup6[1].value>> ],
         sent  |-> Placed(1, 2) \o <<2>> \o LaidFillsGroup6[1].sent \o LaidFillsGroup6[1].sent ] >>

(* Fills Groups writes every byte where the model places it, and reads it from there *)
LayoutFillsGroups6 ==
    \A at \in DOMAIN LaidFillsGroups6 :
        LET laid == LaidFillsGroups6[at]
            read == DecodeFillsGroups6(laid.sent)
        IN  /\ EncodeFillsGroups6(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Contra Gross Trade Amt laid out: what each field holds, and the bytes the model sends it as *)
LaidContraGrossTradeAmt4 ==
    << [ value |-> [ mantissa |-> Placed(1, 8),
                     exponent |-> Placed(9, 1) ],
         sent  |-> Placed(1, 9) ] >>

(* Contra Gross Trade Amt writes every byte where the model places it, and reads it from there *)
LayoutContraGrossTradeAmt4 ==
    \A at \in DOMAIN LaidContraGrossTradeAmt4 :
        LET laid == LaidContraGrossTradeAmt4[at]
            read == DecodeContraGrossTradeAmt4(laid.sent)
        IN  /\ EncodeContraGrossTradeAmt4(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Contra Calculated Ccy Last Qty laid out: what each field holds, and the bytes the model sends it as *)
LaidContraCalculatedCcyLastQty4 ==
    << [ value |-> [ mantissa |-> Placed(1, 8),
                     exponent |-> Placed(9, 1) ],
         sent  |-> Placed(1, 9) ] >>

(* Contra Calculated Ccy Last Qty writes every byte where the model places it, and reads it from there *)
LayoutContraCalculatedCcyLastQty4 ==
    \A at \in DOMAIN LaidContraCalculatedCcyLastQty4 :
        LET laid == LaidContraCalculatedCcyLastQty4[at]
            read == DecodeContraCalculatedCcyLastQty4(laid.sent)
        IN  /\ EncodeContraCalculatedCcyLastQty4(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Spread Leg Trade Events Group laid out: what each field holds, and the bytes the model sends it as *)
LaidSpreadLegTradeEventsGroup ==
    << [ value |-> [ orderEventPx               |-> Placed(1, 8),
                     orderEventText             |-> Placed(9, 5),
                     orderEventExecId           |-> Placed(14, 4),
                     orderEventQty              |-> Placed(18, 4),
                     tradeAddendum              |-> Placed(22, 1),
                     orderEventReason           |-> Placed(23, 1),
                     originalOrderEventExecId   |-> Placed(24, 4),
                     contraGrossTradeAmt        |-> LaidContraGrossTradeAmt4[1].value,
                     contraCalculatedCcyLastQty |-> LaidContraCalculatedCcyLastQty4[1].value ],
         sent  |-> Placed(1, 27) \o LaidContraGrossTradeAmt4[1].sent \o LaidContraCalculatedCcyLastQty4[1].sent ] >>

(* Spread Leg Trade Events Group writes every byte where the model places it, and reads it from there *)
LayoutSpreadLegTradeEventsGroup ==
    \A at \in DOMAIN LaidSpreadLegTradeEventsGroup :
        LET laid == LaidSpreadLegTradeEventsGroup[at]
            read == DecodeSpreadLegTradeEventsGroup(laid.sent)
        IN  /\ EncodeSpreadLegTradeEventsGroup(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Spread Leg Trade Events Groups laid out: what each field holds, and the bytes the model sends it as *)
LaidSpreadLegTradeEventsGroups ==
    << [ value |-> [ blockLength               |-> Placed(1, 2),
                     spreadLegTradeEventsGroup |-> <<LaidSpreadLegTradeEventsGroup[1].value, LaidSpreadLegTradeEventsGroup[1].value>> ],
         sent  |-> Placed(1, 2) \o <<2>> \o LaidSpreadLegTradeEventsGroup[1].sent \o LaidSpreadLegTradeEventsGroup[1].sent ] >>

(* Spread Leg Trade Events Groups writes every byte where the model places it, and reads it from there *)
LayoutSpreadLegTradeEventsGroups ==
    \A at \in DOMAIN LaidSpreadLegTradeEventsGroups :
        LET laid == LaidSpreadLegTradeEventsGroups[at]
            read == DecodeSpreadLegTradeEventsGroups(laid.sent)
        IN  /\ EncodeSpreadLegTradeEventsGroups(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Execution Report Trade Addendum Spread Leg laid out: what each field holds, and the bytes the model sends it as *)
LaidExecutionReportTradeAddendumSpreadLeg ==
    << [ value |-> [ seqNum                     |-> Placed(1, 4),
                     uuid                       |-> Placed(5, 8),
                     execId                     |-> Placed(13, 40),
                     senderId                   |-> Placed(53, 20),
                     clordid                    |-> Placed(73, 20),
                     partyDetailsListReqId      |-> Placed(93, 8),
                     lastPx                     |-> Placed(101, 8),
                     orderId                    |-> Placed(109, 8),
                     transactTime               |-> Placed(117, 8),
                     sendingTimeEpoch           |-> Placed(125, 8),
                     secExecId                  |-> Placed(133, 8),
                     origSecondaryExecutionId   |-> Placed(141, 8),
                     location                   |-> Placed(149, 5),
                     securityId                 |-> Placed(154, 4),
                     lastQty                    |-> Placed(158, 4),
                     sideTradeId                |-> Placed(162, 4),
                     origSideTradeId            |-> Placed(166, 4),
                     tradeDate                  |-> Placed(170, 2),
                     ordStatusTrdCxl            |-> Placed(172, 1),
                     execType                   |-> Placed(173, 1),
                     manualOrderIndicator       |-> Placed(174, 1),
                     possRetransFlag            |-> Placed(175, 1),
                     side                       |-> Placed(176, 1),
                     settlDate                  |-> Placed(177, 2),
                     calculatedCcyLastQty       |-> LaidCalculatedCcyLastQty4[1].value,
                     grossTradeAmt              |-> LaidGrossTradeAmt4[1].value,
                     execRefId                  |-> Placed(197, 40),
                     fillsGroups                |-> LaidFillsGroups6[1].value,
                     spreadLegTradeEventsGroups |-> LaidSpreadLegTradeEventsGroups[1].value ],
         sent  |-> Placed(1, 178) \o LaidCalculatedCcyLastQty4[1].sent \o LaidGrossTradeAmt4[1].sent \o Placed(197, 40) \o LaidFillsGroups6[1].sent \o LaidSpreadLegTradeEventsGroups[1].sent ] >>

(* Execution Report Trade Addendum Spread Leg writes every byte where the model places it, and reads it from there *)
LayoutExecutionReportTradeAddendumSpreadLeg ==
    \A at \in DOMAIN LaidExecutionReportTradeAddendumSpreadLeg :
        LET laid == LaidExecutionReportTradeAddendumSpreadLeg[at]
            read == DecodeExecutionReportTradeAddendumSpreadLeg(laid.sent)
        IN  /\ EncodeExecutionReportTradeAddendumSpreadLeg(laid.value) = laid.sent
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

(* Leg Option Delta laid out: what each field holds, and the bytes the model sends it as *)
LaidLegOptionDelta ==
    << [ value |-> [ mantissa32 |-> Placed(1, 4),
                     exponent   |-> Placed(5, 1) ],
         sent  |-> Placed(1, 5) ] >>

(* Leg Option Delta writes every byte where the model places it, and reads it from there *)
LayoutLegOptionDelta ==
    \A at \in DOMAIN LaidLegOptionDelta :
        LET laid == LaidLegOptionDelta[at]
            read == DecodeLegOptionDelta(laid.sent)
        IN  /\ EncodeLegOptionDelta(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Response Legs Group laid out: what each field holds, and the bytes the model sends it as *)
LaidResponseLegsGroup ==
    << [ value |-> [ legPrice       |-> Placed(1, 8),
                     legOptionDelta |-> LaidLegOptionDelta[1].value,
                     legSecurityId  |-> Placed(14, 4),
                     legSide        |-> Placed(18, 1),
                     legRatioQty    |-> Placed(19, 1) ],
         sent  |-> Placed(1, 8) \o LaidLegOptionDelta[1].sent \o Placed(14, 6) ] >>

(* Response Legs Group writes every byte where the model places it, and reads it from there *)
LayoutResponseLegsGroup ==
    \A at \in DOMAIN LaidResponseLegsGroup :
        LET laid == LaidResponseLegsGroup[at]
            read == DecodeResponseLegsGroup(laid.sent)
        IN  /\ EncodeResponseLegsGroup(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Response Legs Groups laid out: what each field holds, and the bytes the model sends it as *)
LaidResponseLegsGroups ==
    << [ value |-> [ blockLength       |-> Placed(1, 2),
                     responseLegsGroup |-> <<LaidResponseLegsGroup[1].value, LaidResponseLegsGroup[1].value>> ],
         sent  |-> Placed(1, 2) \o <<2>> \o LaidResponseLegsGroup[1].sent \o LaidResponseLegsGroup[1].sent ] >>

(* Response Legs Groups writes every byte where the model places it, and reads it from there *)
LayoutResponseLegsGroups ==
    \A at \in DOMAIN LaidResponseLegsGroups :
        LET laid == LaidResponseLegsGroups[at]
            read == DecodeResponseLegsGroups(laid.sent)
        IN  /\ EncodeResponseLegsGroups(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Broken Dates Response Group laid out: what each field holds, and the bytes the model sends it as *)
LaidBrokenDatesResponseGroup ==
    << [ value |-> [ brokenDateGuid       |-> Placed(1, 8),
                     brokenDateSecurityId |-> Placed(9, 4),
                     brokenDateStart      |-> Placed(13, 2),
                     brokenDateEnd        |-> Placed(15, 2) ],
         sent  |-> Placed(1, 16) ] >>

(* Broken Dates Response Group writes every byte where the model places it, and reads it from there *)
LayoutBrokenDatesResponseGroup ==
    \A at \in DOMAIN LaidBrokenDatesResponseGroup :
        LET laid == LaidBrokenDatesResponseGroup[at]
            read == DecodeBrokenDatesResponseGroup(laid.sent)
        IN  /\ EncodeBrokenDatesResponseGroup(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Broken Dates Response Groups laid out: what each field holds, and the bytes the model sends it as *)
LaidBrokenDatesResponseGroups ==
    << [ value |-> [ blockLength              |-> Placed(1, 2),
                     brokenDatesResponseGroup |-> <<LaidBrokenDatesResponseGroup[1].value, LaidBrokenDatesResponseGroup[1].value>> ],
         sent  |-> Placed(1, 2) \o <<2>> \o LaidBrokenDatesResponseGroup[1].sent \o LaidBrokenDatesResponseGroup[1].sent ] >>

(* Broken Dates Response Groups writes every byte where the model places it, and reads it from there *)
LayoutBrokenDatesResponseGroups ==
    \A at \in DOMAIN LaidBrokenDatesResponseGroups :
        LET laid == LaidBrokenDatesResponseGroups[at]
            read == DecodeBrokenDatesResponseGroups(laid.sent)
        IN  /\ EncodeBrokenDatesResponseGroups(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Security Definition Response laid out: what each field holds, and the bytes the model sends it as *)
LaidSecurityDefinitionResponse ==
    LET first ==
            [ seqNum                      |-> Placed(1, 4),
              uuid                        |-> Placed(5, 8),
              text                        |-> Placed(13, 256),
              financialInstrumentFullName |-> Placed(269, 35),
              senderId                    |-> Placed(304, 20),
              symbol                      |-> Placed(324, 20),
              partyDetailsListReqId       |-> Placed(344, 8),
              securityReqId               |-> Placed(352, 8),
              securityResponseId          |-> Placed(360, 8),
              sendingTimeEpoch            |-> Placed(368, 8),
              securityGroup               |-> Placed(376, 6),
              securityType                |-> Placed(382, 6),
              location                    |-> Placed(388, 5),
              securityIdOptional          |-> Placed(393, 4),
              currency                    |-> Placed(397, 3),
              maturityMonthYear           |-> LaidMaturityMonthYear[1].value,
              delayDuration               |-> Placed(405, 2),
              startDate                   |-> Placed(407, 2),
              endDate                     |-> Placed(409, 2),
              maxNoOfSubstitutions        |-> Placed(411, 1),
              sourceRepoId                |-> Placed(412, 4),
              terminationType             |-> Placed(416, 8),
              securityResponseType        |-> Placed(424, 1),
              expirationCycle             |-> Placed(425, 1),
              manualOrderIndicator        |-> Placed(426, 1),
              splitMsg                    |-> Placed(427, 1),
              autoQuoteRequest            |-> Placed(428, 1),
              possRetransFlag             |-> Placed(429, 1),
              brokenDateTermType          |-> Placed(430, 1),
              responseLegsGroups          |-> LaidResponseLegsGroups[1].value,
              brokenDatesResponseGroups   |-> LaidBrokenDatesResponseGroups[1].value ]
    IN
    << [ value |-> first,
         sent  |-> Placed(1, 399) \o LaidMaturityMonthYear[1].sent \o Placed(405, 26) \o LaidResponseLegsGroups[1].sent \o LaidBrokenDatesResponseGroups[1].sent ],
       [ value |-> [first EXCEPT !.seqNum = Paged(1, 4), !.uuid = Paged(5, 8), !.text = Paged(13, 256), !.financialInstrumentFullName = Paged(269, 35), !.senderId = Paged(304, 20), !.symbol = Paged(324, 20), !.partyDetailsListReqId = Paged(344, 8), !.securityReqId = Paged(352, 8), !.securityResponseId = Paged(360, 8), !.sendingTimeEpoch = Paged(368, 8), !.securityGroup = Paged(376, 6), !.securityType = Paged(382, 6), !.location = Paged(388, 5), !.securityIdOptional = Paged(393, 4), !.currency = Paged(397, 3), !.delayDuration = Paged(405, 2), !.startDate = Paged(407, 2), !.endDate = Paged(409, 2), !.maxNoOfSubstitutions = Paged(411, 1), !.sourceRepoId = Paged(412, 4), !.terminationType = Paged(416, 8), !.securityResponseType = Paged(424, 1), !.expirationCycle = Paged(425, 1), !.manualOrderIndicator = Paged(426, 1), !.splitMsg = Paged(427, 1), !.autoQuoteRequest = Paged(428, 1), !.possRetransFlag = Paged(429, 1), !.brokenDateTermType = Paged(430, 1)],
         sent  |-> Paged(1, 399) \o LaidMaturityMonthYear[1].sent \o Paged(405, 26) \o LaidResponseLegsGroups[1].sent \o LaidBrokenDatesResponseGroups[1].sent ] >>

(* Security Definition Response writes every byte where the model places it, and reads it from there *)
LayoutSecurityDefinitionResponse ==
    \A at \in DOMAIN LaidSecurityDefinitionResponse :
        LET laid == LaidSecurityDefinitionResponse[at]
            read == DecodeSecurityDefinitionResponse(laid.sent)
        IN  /\ EncodeSecurityDefinitionResponse(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Affected Orders Group laid out: what each field holds, and the bytes the model sends it as *)
LaidAffectedOrdersGroup ==
    << [ value |-> [ origclordid     |-> Placed(1, 20),
                     affectedOrderId |-> Placed(21, 8),
                     cxlQuantity     |-> Placed(29, 4) ],
         sent  |-> Placed(1, 32) ] >>

(* Affected Orders Group writes every byte where the model places it, and reads it from there *)
LayoutAffectedOrdersGroup ==
    \A at \in DOMAIN LaidAffectedOrdersGroup :
        LET laid == LaidAffectedOrdersGroup[at]
            read == DecodeAffectedOrdersGroup(laid.sent)
        IN  /\ EncodeAffectedOrdersGroup(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Affected Orders Groups laid out: what each field holds, and the bytes the model sends it as *)
LaidAffectedOrdersGroups ==
    << [ value |-> [ blockLength         |-> Placed(1, 2),
                     affectedOrdersGroup |-> <<LaidAffectedOrdersGroup[1].value, LaidAffectedOrdersGroup[1].value>> ],
         sent  |-> Placed(1, 2) \o <<2>> \o LaidAffectedOrdersGroup[1].sent \o LaidAffectedOrdersGroup[1].sent ] >>

(* Affected Orders Groups writes every byte where the model places it, and reads it from there *)
LayoutAffectedOrdersGroups ==
    \A at \in DOMAIN LaidAffectedOrdersGroups :
        LET laid == LaidAffectedOrdersGroups[at]
            read == DecodeAffectedOrdersGroups(laid.sent)
        IN  /\ EncodeAffectedOrdersGroups(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Order Mass Action Report laid out: what each field holds, and the bytes the model sends it as *)
LaidOrderMassActionReport ==
    << [ value |-> [ seqNum                 |-> Placed(1, 4),
                     uuid                   |-> Placed(5, 8),
                     senderId               |-> Placed(13, 20),
                     partyDetailsListReqId  |-> Placed(33, 8),
                     transactTime           |-> Placed(41, 8),
                     sendingTimeEpoch       |-> Placed(49, 8),
                     orderRequestId         |-> Placed(57, 8),
                     massActionReportId     |-> Placed(65, 8),
                     securityGroup          |-> Placed(73, 6),
                     location               |-> Placed(79, 5),
                     securityIdOptional     |-> Placed(84, 4),
                     delayDuration          |-> Placed(88, 2),
                     massActionResponse     |-> Placed(90, 1),
                     manualOrderIndicator   |-> Placed(91, 1),
                     massActionScope        |-> Placed(92, 1),
                     totalAffectedOrders    |-> Placed(93, 4),
                     lastFragment           |-> Placed(97, 1),
                     massActionRejectReason |-> Placed(98, 1),
                     marketSegmentId        |-> Placed(99, 1),
                     massCancelRequestType  |-> Placed(100, 1),
                     sideOptional           |-> Placed(101, 1),
                     massActionOrdTyp       |-> Placed(102, 1),
                     massCancelTif          |-> Placed(103, 1),
                     splitMsg               |-> Placed(104, 1),
                     liquidityFlag          |-> Placed(105, 1),
                     possRetransFlag        |-> Placed(106, 1),
                     delayToTime            |-> Placed(107, 8),
                     origOrderUser          |-> Placed(115, 8),
                     cancelText             |-> Placed(123, 8),
                     affectedOrdersGroups   |-> LaidAffectedOrdersGroups[1].value ],
         sent  |-> Placed(1, 130) \o LaidAffectedOrdersGroups[1].sent ] >>

(* Order Mass Action Report writes every byte where the model places it, and reads it from there *)
LayoutOrderMassActionReport ==
    \A at \in DOMAIN LaidOrderMassActionReport :
        LET laid == LaidOrderMassActionReport[at]
            read == DecodeOrderMassActionReport(laid.sent)
        IN  /\ EncodeOrderMassActionReport(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Quote Cancel Ack Entries Group laid out: what each field holds, and the bytes the model sends it as *)
LaidQuoteCancelAckEntriesGroup ==
    << [ value |-> [ quoteEntryId           |-> Placed(1, 4),
                     securityId             |-> Placed(5, 4),
                     quoteEntryRejectReason |-> Placed(9, 1) ],
         sent  |-> Placed(1, 9) ] >>

(* Quote Cancel Ack Entries Group writes every byte where the model places it, and reads it from there *)
LayoutQuoteCancelAckEntriesGroup ==
    \A at \in DOMAIN LaidQuoteCancelAckEntriesGroup :
        LET laid == LaidQuoteCancelAckEntriesGroup[at]
            read == DecodeQuoteCancelAckEntriesGroup(laid.sent)
        IN  /\ EncodeQuoteCancelAckEntriesGroup(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Quote Cancel Ack Entries Groups laid out: what each field holds, and the bytes the model sends it as *)
LaidQuoteCancelAckEntriesGroups ==
    << [ value |-> [ blockLength                |-> Placed(1, 2),
                     quoteCancelAckEntriesGroup |-> <<LaidQuoteCancelAckEntriesGroup[1].value, LaidQuoteCancelAckEntriesGroup[1].value>> ],
         sent  |-> Placed(1, 2) \o <<2>> \o LaidQuoteCancelAckEntriesGroup[1].sent \o LaidQuoteCancelAckEntriesGroup[1].sent ] >>

(* Quote Cancel Ack Entries Groups writes every byte where the model places it, and reads it from there *)
LayoutQuoteCancelAckEntriesGroups ==
    \A at \in DOMAIN LaidQuoteCancelAckEntriesGroups :
        LET laid == LaidQuoteCancelAckEntriesGroups[at]
            read == DecodeQuoteCancelAckEntriesGroups(laid.sent)
        IN  /\ EncodeQuoteCancelAckEntriesGroups(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Quote Cancel Ack Sets Group laid out: what each field holds, and the bytes the model sends it as *)
LaidQuoteCancelAckSetsGroup ==
    << [ value |-> [ quoteSetId     |-> Placed(1, 2),
                     quoteErrorCode |-> Placed(3, 2) ],
         sent  |-> Placed(1, 4) ] >>

(* Quote Cancel Ack Sets Group writes every byte where the model places it, and reads it from there *)
LayoutQuoteCancelAckSetsGroup ==
    \A at \in DOMAIN LaidQuoteCancelAckSetsGroup :
        LET laid == LaidQuoteCancelAckSetsGroup[at]
            read == DecodeQuoteCancelAckSetsGroup(laid.sent)
        IN  /\ EncodeQuoteCancelAckSetsGroup(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Quote Cancel Ack Sets Groups laid out: what each field holds, and the bytes the model sends it as *)
LaidQuoteCancelAckSetsGroups ==
    << [ value |-> [ blockLength             |-> Placed(1, 2),
                     quoteCancelAckSetsGroup |-> <<LaidQuoteCancelAckSetsGroup[1].value, LaidQuoteCancelAckSetsGroup[1].value>> ],
         sent  |-> Placed(1, 2) \o <<2>> \o LaidQuoteCancelAckSetsGroup[1].sent \o LaidQuoteCancelAckSetsGroup[1].sent ] >>

(* Quote Cancel Ack Sets Groups writes every byte where the model places it, and reads it from there *)
LayoutQuoteCancelAckSetsGroups ==
    \A at \in DOMAIN LaidQuoteCancelAckSetsGroups :
        LET laid == LaidQuoteCancelAckSetsGroups[at]
            read == DecodeQuoteCancelAckSetsGroups(laid.sent)
        IN  /\ EncodeQuoteCancelAckSetsGroups(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Quote Cancel Ack laid out: what each field holds, and the bytes the model sends it as *)
LaidQuoteCancelAck ==
    LET first ==
            [ seqNum                      |-> Placed(1, 4),
              uuid                        |-> Placed(5, 8),
              text                        |-> Placed(13, 256),
              senderId                    |-> Placed(269, 20),
              partyDetailsListReqId       |-> Placed(289, 8),
              requestTime                 |-> Placed(297, 8),
              sendingTimeEpoch            |-> Placed(305, 8),
              cancelledSymbol             |-> Placed(313, 6),
              location                    |-> Placed(319, 5),
              quoteId                     |-> Placed(324, 4),
              quoteRejectReason           |-> Placed(328, 2),
              delayDuration               |-> Placed(330, 2),
              manualOrderIndicator        |-> Placed(332, 1),
              quoteCxlStatus              |-> Placed(333, 1),
              noProcessedEntries32        |-> Placed(334, 4),
              mmProtectionReset           |-> Placed(338, 1),
              unsolicitedCancelType       |-> Placed(339, 1),
              splitMsg                    |-> Placed(340, 1),
              totNoQuoteEntriesOptional   |-> Placed(341, 1),
              liquidityFlag               |-> Placed(342, 1),
              possRetransFlag             |-> Placed(343, 1),
              delayToTime                 |-> Placed(344, 8),
              origOrderUser               |-> Placed(352, 8),
              cancelText                  |-> Placed(360, 8),
              quoteEntryOpen              |-> Placed(368, 1),
              cxlLinkedSessions           |-> Placed(369, 1),
              quoteEntryControl           |-> Placed(370, 1),
              quoteCancelAckEntriesGroups |-> LaidQuoteCancelAckEntriesGroups[1].value,
              quoteCancelAckSetsGroups    |-> LaidQuoteCancelAckSetsGroups[1].value ]
    IN
    << [ value |-> first,
         sent  |-> Placed(1, 370) \o LaidQuoteCancelAckEntriesGroups[1].sent \o LaidQuoteCancelAckSetsGroups[1].sent ],
       [ value |-> [first EXCEPT !.seqNum = Paged(1, 4), !.uuid = Paged(5, 8), !.text = Paged(13, 256), !.senderId = Paged(269, 20), !.partyDetailsListReqId = Paged(289, 8), !.requestTime = Paged(297, 8), !.sendingTimeEpoch = Paged(305, 8), !.cancelledSymbol = Paged(313, 6), !.location = Paged(319, 5), !.quoteId = Paged(324, 4), !.quoteRejectReason = Paged(328, 2), !.delayDuration = Paged(330, 2), !.manualOrderIndicator = Paged(332, 1), !.quoteCxlStatus = Paged(333, 1), !.noProcessedEntries32 = Paged(334, 4), !.mmProtectionReset = Paged(338, 1), !.unsolicitedCancelType = Paged(339, 1), !.splitMsg = Paged(340, 1), !.totNoQuoteEntriesOptional = Paged(341, 1), !.liquidityFlag = Paged(342, 1), !.possRetransFlag = Paged(343, 1), !.delayToTime = Paged(344, 8), !.origOrderUser = Paged(352, 8), !.cancelText = Paged(360, 8), !.quoteEntryOpen = Paged(368, 1), !.cxlLinkedSessions = Paged(369, 1), !.quoteEntryControl = Paged(370, 1)],
         sent  |-> Paged(1, 370) \o LaidQuoteCancelAckEntriesGroups[1].sent \o LaidQuoteCancelAckSetsGroups[1].sent ] >>

(* Quote Cancel Ack writes every byte where the model places it, and reads it from there *)
LayoutQuoteCancelAck ==
    \A at \in DOMAIN LaidQuoteCancelAck :
        LET laid == LaidQuoteCancelAck[at]
            read == DecodeQuoteCancelAck(laid.sent)
        IN  /\ EncodeQuoteCancelAck(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Mass Quote Response Entries Group laid out: what each field holds, and the bytes the model sends it as *)
LaidMassQuoteResponseEntriesGroup ==
    << [ value |-> [ orderIdOptional                |-> Placed(1, 8),
                     quoteEntryId                   |-> Placed(9, 4),
                     quoteSetId                     |-> Placed(13, 2),
                     securityId                     |-> Placed(15, 4),
                     quoteSide                      |-> Placed(19, 1),
                     quoteEntryRejectReasonOptional |-> Placed(20, 1) ],
         sent  |-> Placed(1, 20) ] >>

(* Mass Quote Response Entries Group writes every byte where the model places it, and reads it from there *)
LayoutMassQuoteResponseEntriesGroup ==
    \A at \in DOMAIN LaidMassQuoteResponseEntriesGroup :
        LET laid == LaidMassQuoteResponseEntriesGroup[at]
            read == DecodeMassQuoteResponseEntriesGroup(laid.sent)
        IN  /\ EncodeMassQuoteResponseEntriesGroup(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Mass Quote Response Entries Groups laid out: what each field holds, and the bytes the model sends it as *)
LaidMassQuoteResponseEntriesGroups ==
    << [ value |-> [ blockLength                   |-> Placed(1, 2),
                     massQuoteResponseEntriesGroup |-> <<LaidMassQuoteResponseEntriesGroup[1].value, LaidMassQuoteResponseEntriesGroup[1].value>> ],
         sent  |-> Placed(1, 2) \o <<2>> \o LaidMassQuoteResponseEntriesGroup[1].sent \o LaidMassQuoteResponseEntriesGroup[1].sent ] >>

(* Mass Quote Response Entries Groups writes every byte where the model places it, and reads it from there *)
LayoutMassQuoteResponseEntriesGroups ==
    \A at \in DOMAIN LaidMassQuoteResponseEntriesGroups :
        LET laid == LaidMassQuoteResponseEntriesGroups[at]
            read == DecodeMassQuoteResponseEntriesGroups(laid.sent)
        IN  /\ EncodeMassQuoteResponseEntriesGroups(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Mass Quote Response laid out: what each field holds, and the bytes the model sends it as *)
LaidMassQuoteResponse ==
    LET first ==
            [ seqNum                         |-> Placed(1, 4),
              uuid                           |-> Placed(5, 8),
              text                           |-> Placed(13, 256),
              senderId                       |-> Placed(269, 20),
              partyDetailsListReqId          |-> Placed(289, 8),
              transactTime                   |-> Placed(297, 8),
              sendingTimeEpoch               |-> Placed(305, 8),
              quoteReqIdOptional             |-> Placed(313, 8),
              location                       |-> Placed(321, 5),
              quoteId                        |-> Placed(326, 4),
              quoteRejectReason              |-> Placed(330, 2),
              quoteAckStatus                 |-> Placed(332, 1),
              manualOrderIndicator           |-> Placed(333, 1),
              noProcessedEntries             |-> Placed(334, 1),
              mmProtectionReset              |-> Placed(335, 1),
              splitMsg                       |-> Placed(336, 1),
              liquidityFlag                  |-> Placed(337, 1),
              shortSaleType                  |-> Placed(338, 1),
              totNoQuoteEntriesOptional      |-> Placed(339, 1),
              possRetransFlag                |-> Placed(340, 1),
              delayToTime                    |-> Placed(341, 8),
              quoteEntryOpen                 |-> Placed(349, 1),
              quoteEntryControl              |-> Placed(350, 1),
              massQuoteResponseEntriesGroups |-> LaidMassQuoteResponseEntriesGroups[1].value ]
    IN
    << [ value |-> first,
         sent  |-> Placed(1, 350) \o LaidMassQuoteResponseEntriesGroups[1].sent ],
       [ value |-> [first EXCEPT !.seqNum = Paged(1, 4), !.uuid = Paged(5, 8), !.text = Paged(13, 256), !.senderId = Paged(269, 20), !.partyDetailsListReqId = Paged(289, 8), !.transactTime = Paged(297, 8), !.sendingTimeEpoch = Paged(305, 8), !.quoteReqIdOptional = Paged(313, 8), !.location = Paged(321, 5), !.quoteId = Paged(326, 4), !.quoteRejectReason = Paged(330, 2), !.quoteAckStatus = Paged(332, 1), !.manualOrderIndicator = Paged(333, 1), !.noProcessedEntries = Paged(334, 1), !.mmProtectionReset = Paged(335, 1), !.splitMsg = Paged(336, 1), !.liquidityFlag = Paged(337, 1), !.shortSaleType = Paged(338, 1), !.totNoQuoteEntriesOptional = Paged(339, 1), !.possRetransFlag = Paged(340, 1), !.delayToTime = Paged(341, 8), !.quoteEntryOpen = Paged(349, 1), !.quoteEntryControl = Paged(350, 1)],
         sent  |-> Paged(1, 350) \o LaidMassQuoteResponseEntriesGroups[1].sent ] >>

(* Mass Quote Response writes every byte where the model places it, and reads it from there *)
LayoutMassQuoteResponse ==
    \A at \in DOMAIN LaidMassQuoteResponse :
        LET laid == LaidMassQuoteResponse[at]
            read == DecodeMassQuoteResponse(laid.sent)
        IN  /\ EncodeMassQuoteResponse(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Server Simple Open Frame laid out: what each field holds, and the bytes the model sends it as *)
LaidServerSimpleOpenFrame ==
    LET first ==
            [ encodingType  |-> Placed(3, 2),
              blockLength   |-> Placed(5, 2),
              schemaId      |-> Placed(9, 2),
              version       |-> Placed(11, 2),
              serverPayload |-> [tag |-> NegotiationResponseCode, body |-> LaidNegotiationResponse[1].value] ]
    IN
    << [ value |-> first,
         sent  |-> <<50, 0>> \o Placed(3, 4) \o <<245, 1>> \o Placed(9, 4) \o LaidNegotiationResponse[1].sent ],
       [ value |-> [first EXCEPT !.serverPayload = [tag |-> NegotiationRejectCode, body |-> LaidNegotiationReject[1].value]],
         sent  |-> <<81, 0>> \o Placed(3, 4) \o <<246, 1>> \o Placed(9, 4) \o LaidNegotiationReject[1].sent ],
       [ value |-> [first EXCEPT !.serverPayload = [tag |-> EstablishmentAckCode, body |-> LaidEstablishmentAck[1].value]],
         sent  |-> <<51, 0>> \o Placed(3, 4) \o <<248, 1>> \o Placed(9, 4) \o LaidEstablishmentAck[1].sent ],
       [ value |-> [first EXCEPT !.serverPayload = [tag |-> EstablishmentRejectCode, body |-> LaidEstablishmentReject[1].value]],
         sent  |-> <<85, 0>> \o Placed(3, 4) \o <<249, 1>> \o Placed(9, 4) \o LaidEstablishmentReject[1].sent ],
       [ value |-> [first EXCEPT !.serverPayload = [tag |-> SequenceCode, body |-> LaidSequence[1].value]],
         sent  |-> <<26, 0>> \o Placed(3, 4) \o <<250, 1>> \o Placed(9, 4) \o LaidSequence[1].sent ],
       [ value |-> [first EXCEPT !.serverPayload = [tag |-> TerminateCode, body |-> LaidTerminate[1].value]],
         sent  |-> <<79, 0>> \o Placed(3, 4) \o <<251, 1>> \o Placed(9, 4) \o LaidTerminate[1].sent ],
       [ value |-> [first EXCEPT !.serverPayload = [tag |-> RetransmissionCode, body |-> LaidRetransmission[1].value]],
         sent  |-> <<43, 0>> \o Placed(3, 4) \o <<253, 1>> \o Placed(9, 4) \o LaidRetransmission[1].sent ],
       [ value |-> [first EXCEPT !.serverPayload = [tag |-> RetransmitRejectCode, body |-> LaidRetransmitReject[1].value]],
         sent  |-> <<87, 0>> \o Placed(3, 4) \o <<254, 1>> \o Placed(9, 4) \o LaidRetransmitReject[1].sent ],
       [ value |-> [first EXCEPT !.serverPayload = [tag |-> NotAppliedCode, body |-> LaidNotApplied[1].value]],
         sent  |-> <<29, 0>> \o Placed(3, 4) \o <<1, 2>> \o Placed(9, 4) \o LaidNotApplied[1].sent ],
       [ value |-> [first EXCEPT !.serverPayload = [tag |-> PartyDetailsDefinitionRequestAckCode, body |-> LaidPartyDetailsDefinitionRequestAck[1].value]],
         sent  |-> <<225, 0>> \o Placed(3, 4) \o <<7, 2>> \o Placed(9, 4) \o LaidPartyDetailsDefinitionRequestAck[1].sent ],
       [ value |-> [first EXCEPT !.serverPayload = [tag |-> BusinessRejectCode, body |-> LaidBusinessReject[1].value]],
         sent  |-> <<86, 1>> \o Placed(3, 4) \o <<9, 2>> \o Placed(9, 4) \o LaidBusinessReject[1].sent ],
       [ value |-> [first EXCEPT !.serverPayload = [tag |-> ExecutionReportNewCode, body |-> LaidExecutionReportNew[1].value]],
         sent  |-> <<238, 0>> \o Placed(3, 4) \o <<10, 2>> \o Placed(9, 4) \o LaidExecutionReportNew[1].sent ],
       [ value |-> [first EXCEPT !.serverPayload = [tag |-> ExecutionReportRejectCode, body |-> LaidExecutionReportReject[1].value]],
         sent  |-> <<239, 1>> \o Placed(3, 4) \o <<11, 2>> \o Placed(9, 4) \o LaidExecutionReportReject[1].sent ],
       [ value |-> [first EXCEPT !.serverPayload = [tag |-> ExecutionReportEliminationCode, body |-> LaidExecutionReportElimination[1].value]],
         sent  |-> <<231, 0>> \o Placed(3, 4) \o <<12, 2>> \o Placed(9, 4) \o LaidExecutionReportElimination[1].sent ],
       [ value |-> [first EXCEPT !.serverPayload = [tag |-> ExecutionReportTradeOutrightCode, body |-> LaidExecutionReportTradeOutright[1].value]],
         sent  |-> <<167, 1>> \o Placed(3, 4) \o <<13, 2>> \o Placed(9, 4) \o LaidExecutionReportTradeOutright[1].sent ],
       [ value |-> [first EXCEPT !.serverPayload = [tag |-> ExecutionReportTradeSpreadCode, body |-> LaidExecutionReportTradeSpread[1].value]],
         sent  |-> <<129, 1>> \o Placed(3, 4) \o <<14, 2>> \o Placed(9, 4) \o LaidExecutionReportTradeSpread[1].sent ],
       [ value |-> [first EXCEPT !.serverPayload = [tag |-> ExecutionReportTradeSpreadLegCode, body |-> LaidExecutionReportTradeSpreadLeg[1].value]],
         sent  |-> <<93, 1>> \o Placed(3, 4) \o <<15, 2>> \o Placed(9, 4) \o LaidExecutionReportTradeSpreadLeg[1].sent ],
       [ value |-> [first EXCEPT !.serverPayload = [tag |-> ExecutionReportModifyCode, body |-> LaidExecutionReportModify[1].value]],
         sent  |-> <<238, 0>> \o Placed(3, 4) \o <<19, 2>> \o Placed(9, 4) \o LaidExecutionReportModify[1].sent ],
       [ value |-> [first EXCEPT !.serverPayload = [tag |-> ExecutionReportStatusCode, body |-> LaidExecutionReportStatus[1].value]],
         sent  |-> <<13, 2>> \o Placed(3, 4) \o <<20, 2>> \o Placed(9, 4) \o LaidExecutionReportStatus[1].sent ],
       [ value |-> [first EXCEPT !.serverPayload = [tag |-> ExecutionReportCancelCode, body |-> LaidExecutionReportCancel[1].value]],
         sent  |-> <<3, 1>> \o Placed(3, 4) \o <<22, 2>> \o Placed(9, 4) \o LaidExecutionReportCancel[1].sent ],
       [ value |-> [first EXCEPT !.serverPayload = [tag |-> OrderCancelRejectCode, body |-> LaidOrderCancelReject[1].value]],
         sent  |-> <<165, 1>> \o Placed(3, 4) \o <<23, 2>> \o Placed(9, 4) \o LaidOrderCancelReject[1].sent ],
       [ value |-> [first EXCEPT !.serverPayload = [tag |-> OrderCancelReplaceRejectCode, body |-> LaidOrderCancelReplaceReject[1].value]],
         sent  |-> <<165, 1>> \o Placed(3, 4) \o <<24, 2>> \o Placed(9, 4) \o LaidOrderCancelReplaceReject[1].sent ],
       [ value |-> [first EXCEPT !.serverPayload = [tag |-> PartyDetailsListReportCode, body |-> LaidPartyDetailsListReport[1].value]],
         sent  |-> <<159, 0>> \o Placed(3, 4) \o <<26, 2>> \o Placed(9, 4) \o LaidPartyDetailsListReport[1].sent ],
       [ value |-> [first EXCEPT !.serverPayload = [tag |-> MassQuoteAckCode, body |-> LaidMassQuoteAck[1].value]],
         sent  |-> <<133, 1>> \o Placed(3, 4) \o <<33, 2>> \o Placed(9, 4) \o LaidMassQuoteAck[1].sent ],
       [ value |-> [first EXCEPT !.serverPayload = [tag |-> RequestForQuoteAckCode, body |-> LaidRequestForQuoteAck[1].value]],
         sent  |-> <<114, 1>> \o Placed(3, 4) \o <<34, 2>> \o Placed(9, 4) \o LaidRequestForQuoteAck[1].sent ],
       [ value |-> [first EXCEPT !.serverPayload = [tag |-> ExecutionReportTradeAddendumOutrightCode, body |-> LaidExecutionReportTradeAddendumOutright[1].value]],
         sent  |-> <<148, 1>> \o Placed(3, 4) \o <<36, 2>> \o Placed(9, 4) \o LaidExecutionReportTradeAddendumOutright[1].sent ],
       [ value |-> [first EXCEPT !.serverPayload = [tag |-> ExecutionReportTradeAddendumSpreadCode, body |-> LaidExecutionReportTradeAddendumSpread[1].value]],
         sent  |-> <<158, 1>> \o Placed(3, 4) \o <<37, 2>> \o Placed(9, 4) \o LaidExecutionReportTradeAddendumSpread[1].sent ],
       [ value |-> [first EXCEPT !.serverPayload = [tag |-> ExecutionReportTradeAddendumSpreadLegCode, body |-> LaidExecutionReportTradeAddendumSpreadLeg[1].value]],
         sent  |-> <<118, 1>> \o Placed(3, 4) \o <<38, 2>> \o Placed(9, 4) \o LaidExecutionReportTradeAddendumSpreadLeg[1].sent ],
       [ value |-> [first EXCEPT !.serverPayload = [tag |-> SecurityDefinitionResponseCode, body |-> LaidSecurityDefinitionResponse[1].value]],
         sent  |-> <<6, 2>> \o Placed(3, 4) \o <<49, 2>> \o Placed(9, 4) \o LaidSecurityDefinitionResponse[1].sent ],
       [ value |-> [first EXCEPT !.serverPayload = [tag |-> OrderMassActionReportCode, body |-> LaidOrderMassActionReport[1].value]],
         sent  |-> <<209, 0>> \o Placed(3, 4) \o <<50, 2>> \o Placed(9, 4) \o LaidOrderMassActionReport[1].sent ],
       [ value |-> [first EXCEPT !.serverPayload = [tag |-> QuoteCancelAckCode, body |-> LaidQuoteCancelAck[1].value]],
         sent  |-> <<158, 1>> \o Placed(3, 4) \o <<51, 2>> \o Placed(9, 4) \o LaidQuoteCancelAck[1].sent ],
       [ value |-> [first EXCEPT !.serverPayload = [tag |-> MassQuoteResponseCode, body |-> LaidMassQuoteResponse[1].value]],
         sent  |-> <<149, 1>> \o Placed(3, 4) \o <<59, 2>> \o Placed(9, 4) \o LaidMassQuoteResponse[1].sent ] >>

(* Server Simple Open Frame writes every byte where the model places it, and reads it from there *)
LayoutServerSimpleOpenFrame ==
    \A at \in DOMAIN LaidServerSimpleOpenFrame :
        LET laid == LaidServerSimpleOpenFrame[at]
            read == DecodeServerSimpleOpenFrame(laid.sent)
        IN  /\ EncodeServerSimpleOpenFrame(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Server Packet laid out: what each field holds, and the bytes the model sends it as *)
LaidServerPacket ==
    << [ value |-> [ serverSimpleOpenFrame |-> <<LaidServerSimpleOpenFrame[1].value, LaidServerSimpleOpenFrame[2].value>> ],
         sent  |-> LaidServerSimpleOpenFrame[1].sent \o LaidServerSimpleOpenFrame[2].sent ] >>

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

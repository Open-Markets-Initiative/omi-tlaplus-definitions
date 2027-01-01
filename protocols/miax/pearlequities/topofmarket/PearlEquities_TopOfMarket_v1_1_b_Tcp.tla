--------------- MODULE PearlEquities_TopOfMarket_v1_1_b_Tcp ----------------
(***************************************************************************)
(* Miami International Holdings Top Of Market v1.1.b                       *)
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
(* Note: Sequenced Data Packet fills what is left of the frame Esesm       *)
(* Packet Length states, which is what it is read from.                    *)
(*                                                                         *)
(* Note: Unsequenced Data Packet fills what is left of the frame Esesm     *)
(* Packet Length states, which is what it is read from.                    *)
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
(* Sequenced Data Packet: 10 bytes                                         *)
(***************************************************************************)

SequencedDataPacket ==
    [ sequenceNumber       : Sample(8),
      matchingEngineId     : Sample(1),
      sequencedMessageType : Sample(1) ]

EncodeSequencedDataPacket(message) ==
    message.sequenceNumber
        \o message.matchingEngineId
        \o message.sequencedMessageType

DecodeSequencedDataPacket(bytes) ==
    LET sequenceNumber == ReadBytes(bytes, 8) IN IF ~sequenceNumber.ok THEN Fail ELSE
    LET matchingEngineId == ReadBytes(sequenceNumber.rest, 1) IN IF ~matchingEngineId.ok THEN Fail ELSE
    LET sequencedMessageType == ReadBytes(matchingEngineId.rest, 1) IN IF ~sequencedMessageType.ok THEN Fail ELSE
    Ok([ sequenceNumber       |-> sequenceNumber.value,
         matchingEngineId     |-> matchingEngineId.value,
         sequencedMessageType |-> sequencedMessageType.value ], sequencedMessageType.rest)

ZeroSequencedDataPacket ==
    [ sequenceNumber       |-> [i \in 1 .. 8 |-> 0],
      matchingEngineId     |-> [i \in 1 .. 1 |-> 0],
      sequencedMessageType |-> [i \in 1 .. 1 |-> 0] ]

(* Sequenced Data Packet at zero, then each field in turn at the values it is checked at *)
CheckedSequencedDataPacket ==
    { ZeroSequencedDataPacket }
        \cup { [ZeroSequencedDataPacket EXCEPT !.sequenceNumber = one] : one \in Sample(8) }
        \cup { [ZeroSequencedDataPacket EXCEPT !.matchingEngineId = one] : one \in Sample(1) }
        \cup { [ZeroSequencedDataPacket EXCEPT !.sequencedMessageType = one] : one \in Sample(1) }

(***************************************************************************)
(* Refresh Request Message: 1 bytes                                        *)
(***************************************************************************)

RefreshRequestMessage ==
    [ refreshMessageType : Sample(1) ]

EncodeRefreshRequestMessage(message) ==
    message.refreshMessageType

DecodeRefreshRequestMessage(bytes) ==
    LET refreshMessageType == ReadBytes(bytes, 1) IN IF ~refreshMessageType.ok THEN Fail ELSE
    Ok([ refreshMessageType |-> refreshMessageType.value ], refreshMessageType.rest)

ZeroRefreshRequestMessage ==
    [ refreshMessageType |-> [i \in 1 .. 1 |-> 0] ]

(* Refresh Request Message at zero, then each field in turn at the values it is checked at *)
CheckedRefreshRequestMessage ==
    { ZeroRefreshRequestMessage }
        \cup { [ZeroRefreshRequestMessage EXCEPT !.refreshMessageType = one] : one \in Sample(1) }

(***************************************************************************)
(* Refresh Response Message: 8 bytes                                       *)
(***************************************************************************)

RefreshResponseMessage ==
    [ sequenceNumber : Sample(8) ]

EncodeRefreshResponseMessage(message) ==
    message.sequenceNumber

DecodeRefreshResponseMessage(bytes) ==
    LET sequenceNumber == ReadBytes(bytes, 8) IN IF ~sequenceNumber.ok THEN Fail ELSE
    Ok([ sequenceNumber |-> sequenceNumber.value ], sequenceNumber.rest)

ZeroRefreshResponseMessage ==
    [ sequenceNumber |-> [i \in 1 .. 8 |-> 0] ]

(* Refresh Response Message at zero, then each field in turn at the values it is checked at *)
CheckedRefreshResponseMessage ==
    { ZeroRefreshResponseMessage }
        \cup { [ZeroRefreshResponseMessage EXCEPT !.sequenceNumber = one] : one \in Sample(8) }

(***************************************************************************)
(* End Of Refresh Notification Message: 1 bytes                            *)
(***************************************************************************)

EndOfRefreshNotificationMessage ==
    [ refreshMessageType : Sample(1) ]

EncodeEndOfRefreshNotificationMessage(message) ==
    message.refreshMessageType

DecodeEndOfRefreshNotificationMessage(bytes) ==
    LET refreshMessageType == ReadBytes(bytes, 1) IN IF ~refreshMessageType.ok THEN Fail ELSE
    Ok([ refreshMessageType |-> refreshMessageType.value ], refreshMessageType.rest)

ZeroEndOfRefreshNotificationMessage ==
    [ refreshMessageType |-> [i \in 1 .. 1 |-> 0] ]

(* End Of Refresh Notification Message at zero, then each field in turn at the values it is checked at *)
CheckedEndOfRefreshNotificationMessage ==
    { ZeroEndOfRefreshNotificationMessage }
        \cup { [ZeroEndOfRefreshNotificationMessage EXCEPT !.refreshMessageType = one] : one \in Sample(1) }

(***************************************************************************)
(* Unsequenced Message, selected by Unsequenced Message Type               *)
(***************************************************************************)

RefreshRequestMessageCode == 82  \* "R"
RefreshResponseMessageCode == 114  \* "r"
EndOfRefreshNotificationMessageCode == 69  \* "E"

UnsequencedMessage ==
    [ tag : {RefreshRequestMessageCode}, body : RefreshRequestMessage ]
        \cup [ tag : {RefreshResponseMessageCode}, body : RefreshResponseMessage ]
        \cup [ tag : {EndOfRefreshNotificationMessageCode}, body : EndOfRefreshNotificationMessage ]

EncodeUnsequencedMessage(message) ==
    CASE message.tag = RefreshRequestMessageCode -> EncodeRefreshRequestMessage(message.body)
      [] message.tag = RefreshResponseMessageCode -> EncodeRefreshResponseMessage(message.body)
      [] message.tag = EndOfRefreshNotificationMessageCode -> EncodeEndOfRefreshNotificationMessage(message.body)

DecodeUnsequencedMessage(tag, bytes) ==
    LET read ==
            CASE tag = RefreshRequestMessageCode -> DecodeRefreshRequestMessage(bytes)
              [] tag = RefreshResponseMessageCode -> DecodeRefreshResponseMessage(bytes)
              [] tag = EndOfRefreshNotificationMessageCode -> DecodeEndOfRefreshNotificationMessage(bytes)
              [] OTHER -> Fail
    IN  IF ~read.ok THEN Fail ELSE Ok([tag |-> tag, body |-> read.value], read.rest)

ZeroUnsequencedMessage == [tag |-> RefreshRequestMessageCode, body |-> ZeroRefreshRequestMessage]

(* Each Unsequenced Message in turn, at the values the message it names is checked at *)
CheckedUnsequencedMessage ==
    { [tag |-> RefreshRequestMessageCode, body |-> one] : one \in CheckedRefreshRequestMessage }
        \cup { [tag |-> RefreshResponseMessageCode, body |-> one] : one \in CheckedRefreshResponseMessage }
        \cup { [tag |-> EndOfRefreshNotificationMessageCode, body |-> one] : one \in CheckedEndOfRefreshNotificationMessage }

(***************************************************************************)
(* Unsequenced Data Packet                                                 *)
(***************************************************************************)

UnsequencedDataPacket ==
    [ unsequencedMessage : UnsequencedMessage ]

EncodeUnsequencedDataPacket(message) ==
    EncodeUIntBE(message.unsequencedMessage.tag, 1)
        \o EncodeUnsequencedMessage(message.unsequencedMessage)

DecodeUnsequencedDataPacket(bytes) ==
    LET unsequencedMessageType == ReadUIntBE(bytes, 1) IN IF ~unsequencedMessageType.ok THEN Fail ELSE
    LET unsequencedMessage == DecodeUnsequencedMessage(unsequencedMessageType.value, unsequencedMessageType.rest) IN IF ~unsequencedMessage.ok THEN Fail ELSE
    Ok([ unsequencedMessage |-> unsequencedMessage.value ], unsequencedMessage.rest)

ZeroUnsequencedDataPacket ==
    [ unsequencedMessage |-> ZeroUnsequencedMessage ]

(* Unsequenced Data Packet at zero, then each field in turn at the values it is checked at *)
CheckedUnsequencedDataPacket ==
    { ZeroUnsequencedDataPacket }
        \cup { [ZeroUnsequencedDataPacket EXCEPT !.unsequencedMessage = one] : one \in CheckedUnsequencedMessage }

(***************************************************************************)
(* Requested Matching Engine: 9 bytes                                      *)
(***************************************************************************)

RequestedMatchingEngine ==
    [ requestedTradingSessionId : Sample(1),
      requestedSequenceNumber   : Sample(8) ]

EncodeRequestedMatchingEngine(message) ==
    message.requestedTradingSessionId
        \o message.requestedSequenceNumber

DecodeRequestedMatchingEngine(bytes) ==
    LET requestedTradingSessionId == ReadBytes(bytes, 1) IN IF ~requestedTradingSessionId.ok THEN Fail ELSE
    LET requestedSequenceNumber == ReadBytes(requestedTradingSessionId.rest, 8) IN IF ~requestedSequenceNumber.ok THEN Fail ELSE
    Ok([ requestedTradingSessionId |-> requestedTradingSessionId.value,
         requestedSequenceNumber   |-> requestedSequenceNumber.value ], requestedSequenceNumber.rest)

ZeroRequestedMatchingEngine ==
    [ requestedTradingSessionId |-> [i \in 1 .. 1 |-> 0],
      requestedSequenceNumber   |-> [i \in 1 .. 8 |-> 0] ]

(* Requested Matching Engine at zero, then each field in turn at the values it is checked at *)
CheckedRequestedMatchingEngine ==
    { ZeroRequestedMatchingEngine }
        \cup { [ZeroRequestedMatchingEngine EXCEPT !.requestedTradingSessionId = one] : one \in Sample(1) }
        \cup { [ZeroRequestedMatchingEngine EXCEPT !.requestedSequenceNumber = one] : one \in Sample(8) }

(* A run of Requested Matching Engine, written one after another *)
RECURSIVE EncodeRequestedMatchingEngineList(_)
EncodeRequestedMatchingEngineList(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeRequestedMatchingEngine(Head(messages)) \o EncodeRequestedMatchingEngineList(Tail(messages))

(* As many Requested Matching Engine as the field that counts them says *)
RECURSIVE ReadRequestedMatchingEngineList(_, _)
ReadRequestedMatchingEngineList(bytes, count) ==
    IF count = 0
    THEN Ok(<< >>, bytes)
    ELSE LET one == DecodeRequestedMatchingEngine(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadRequestedMatchingEngineList(one.rest, count - 1)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Requested Matching Engine of each kind, for the lists that carry them *)
OneRequestedMatchingEngine == { ZeroRequestedMatchingEngine }

(***************************************************************************)
(* Login Request                                                           *)
(***************************************************************************)

LoginRequest ==
    [ esesmVersion            : Sample(5),
      username                : Sample(5),
      computerId              : Sample(8),
      applicationProtocol     : Sample(8),
      requestedMatchingEngine : SampleLists(OneRequestedMatchingEngine) ]

EncodeLoginRequest(message) ==
    message.esesmVersion
        \o message.username
        \o message.computerId
        \o message.applicationProtocol
        \o EncodeUIntBE(Len(message.requestedMatchingEngine), 1)
        \o EncodeRequestedMatchingEngineList(message.requestedMatchingEngine)

DecodeLoginRequest(bytes) ==
    LET esesmVersion == ReadBytes(bytes, 5) IN IF ~esesmVersion.ok THEN Fail ELSE
    LET username == ReadBytes(esesmVersion.rest, 5) IN IF ~username.ok THEN Fail ELSE
    LET computerId == ReadBytes(username.rest, 8) IN IF ~computerId.ok THEN Fail ELSE
    LET applicationProtocol == ReadBytes(computerId.rest, 8) IN IF ~applicationProtocol.ok THEN Fail ELSE
    LET numberOfMatchingEngines == ReadUIntBE(applicationProtocol.rest, 1) IN IF ~numberOfMatchingEngines.ok THEN Fail ELSE
    LET requestedMatchingEngine == ReadRequestedMatchingEngineList(numberOfMatchingEngines.rest, numberOfMatchingEngines.value) IN IF ~requestedMatchingEngine.ok THEN Fail ELSE
    Ok([ esesmVersion            |-> esesmVersion.value,
         username                |-> username.value,
         computerId              |-> computerId.value,
         applicationProtocol     |-> applicationProtocol.value,
         requestedMatchingEngine |-> requestedMatchingEngine.value ], requestedMatchingEngine.rest)

ZeroLoginRequest ==
    [ esesmVersion            |-> [i \in 1 .. 5 |-> 0],
      username                |-> [i \in 1 .. 5 |-> 0],
      computerId              |-> [i \in 1 .. 8 |-> 0],
      applicationProtocol     |-> [i \in 1 .. 8 |-> 0],
      requestedMatchingEngine |-> << >> ]

(* Login Request at zero, then each field in turn at the values it is checked at *)
CheckedLoginRequest ==
    { ZeroLoginRequest }
        \cup { [ZeroLoginRequest EXCEPT !.esesmVersion = one] : one \in Sample(5) }
        \cup { [ZeroLoginRequest EXCEPT !.username = one] : one \in Sample(5) }
        \cup { [ZeroLoginRequest EXCEPT !.computerId = one] : one \in Sample(8) }
        \cup { [ZeroLoginRequest EXCEPT !.applicationProtocol = one] : one \in Sample(8) }
        \cup { [ZeroLoginRequest EXCEPT !.requestedMatchingEngine = one] : one \in SampleLists(OneRequestedMatchingEngine) }

(***************************************************************************)
(* Login Matching Engine: 10 bytes                                         *)
(***************************************************************************)

LoginMatchingEngine ==
    [ loginStatus           : Sample(1),
      tradingSessionId      : Sample(1),
      highestSequenceNumber : Sample(8) ]

EncodeLoginMatchingEngine(message) ==
    message.loginStatus
        \o message.tradingSessionId
        \o message.highestSequenceNumber

DecodeLoginMatchingEngine(bytes) ==
    LET loginStatus == ReadBytes(bytes, 1) IN IF ~loginStatus.ok THEN Fail ELSE
    LET tradingSessionId == ReadBytes(loginStatus.rest, 1) IN IF ~tradingSessionId.ok THEN Fail ELSE
    LET highestSequenceNumber == ReadBytes(tradingSessionId.rest, 8) IN IF ~highestSequenceNumber.ok THEN Fail ELSE
    Ok([ loginStatus           |-> loginStatus.value,
         tradingSessionId      |-> tradingSessionId.value,
         highestSequenceNumber |-> highestSequenceNumber.value ], highestSequenceNumber.rest)

ZeroLoginMatchingEngine ==
    [ loginStatus           |-> [i \in 1 .. 1 |-> 0],
      tradingSessionId      |-> [i \in 1 .. 1 |-> 0],
      highestSequenceNumber |-> [i \in 1 .. 8 |-> 0] ]

(* Login Matching Engine at zero, then each field in turn at the values it is checked at *)
CheckedLoginMatchingEngine ==
    { ZeroLoginMatchingEngine }
        \cup { [ZeroLoginMatchingEngine EXCEPT !.loginStatus = one] : one \in Sample(1) }
        \cup { [ZeroLoginMatchingEngine EXCEPT !.tradingSessionId = one] : one \in Sample(1) }
        \cup { [ZeroLoginMatchingEngine EXCEPT !.highestSequenceNumber = one] : one \in Sample(8) }

(* A run of Login Matching Engine, written one after another *)
RECURSIVE EncodeLoginMatchingEngineList(_)
EncodeLoginMatchingEngineList(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeLoginMatchingEngine(Head(messages)) \o EncodeLoginMatchingEngineList(Tail(messages))

(* As many Login Matching Engine as the field that counts them says *)
RECURSIVE ReadLoginMatchingEngineList(_, _)
ReadLoginMatchingEngineList(bytes, count) ==
    IF count = 0
    THEN Ok(<< >>, bytes)
    ELSE LET one == DecodeLoginMatchingEngine(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadLoginMatchingEngineList(one.rest, count - 1)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Login Matching Engine of each kind, for the lists that carry them *)
OneLoginMatchingEngine == { ZeroLoginMatchingEngine }

(***************************************************************************)
(* Login Response                                                          *)
(***************************************************************************)

LoginResponse ==
    [ loginMatchingEngine : SampleLists(OneLoginMatchingEngine) ]

EncodeLoginResponse(message) ==
    EncodeUIntBE(Len(message.loginMatchingEngine), 1)
        \o EncodeLoginMatchingEngineList(message.loginMatchingEngine)

DecodeLoginResponse(bytes) ==
    LET numberOfMatchingEngines == ReadUIntBE(bytes, 1) IN IF ~numberOfMatchingEngines.ok THEN Fail ELSE
    LET loginMatchingEngine == ReadLoginMatchingEngineList(numberOfMatchingEngines.rest, numberOfMatchingEngines.value) IN IF ~loginMatchingEngine.ok THEN Fail ELSE
    Ok([ loginMatchingEngine |-> loginMatchingEngine.value ], loginMatchingEngine.rest)

ZeroLoginResponse ==
    [ loginMatchingEngine |-> << >> ]

(* Login Response at zero, then each field in turn at the values it is checked at *)
CheckedLoginResponse ==
    { ZeroLoginResponse }
        \cup { [ZeroLoginResponse EXCEPT !.loginMatchingEngine = one] : one \in SampleLists(OneLoginMatchingEngine) }

(***************************************************************************)
(* Synchronization Complete: 1 bytes                                       *)
(***************************************************************************)

SynchronizationComplete ==
    [ matchingEngineId : Sample(1) ]

EncodeSynchronizationComplete(message) ==
    message.matchingEngineId

DecodeSynchronizationComplete(bytes) ==
    LET matchingEngineId == ReadBytes(bytes, 1) IN IF ~matchingEngineId.ok THEN Fail ELSE
    Ok([ matchingEngineId |-> matchingEngineId.value ], matchingEngineId.rest)

ZeroSynchronizationComplete ==
    [ matchingEngineId |-> [i \in 1 .. 1 |-> 0] ]

(* Synchronization Complete at zero, then each field in turn at the values it is checked at *)
CheckedSynchronizationComplete ==
    { ZeroSynchronizationComplete }
        \cup { [ZeroSynchronizationComplete EXCEPT !.matchingEngineId = one] : one \in Sample(1) }

(***************************************************************************)
(* Retransmission Request: 16 bytes                                        *)
(***************************************************************************)

RetransmissionRequest ==
    [ startSequenceNumber : Sample(8),
      endSequenceNumber   : Sample(8) ]

EncodeRetransmissionRequest(message) ==
    message.startSequenceNumber
        \o message.endSequenceNumber

DecodeRetransmissionRequest(bytes) ==
    LET startSequenceNumber == ReadBytes(bytes, 8) IN IF ~startSequenceNumber.ok THEN Fail ELSE
    LET endSequenceNumber == ReadBytes(startSequenceNumber.rest, 8) IN IF ~endSequenceNumber.ok THEN Fail ELSE
    Ok([ startSequenceNumber |-> startSequenceNumber.value,
         endSequenceNumber   |-> endSequenceNumber.value ], endSequenceNumber.rest)

ZeroRetransmissionRequest ==
    [ startSequenceNumber |-> [i \in 1 .. 8 |-> 0],
      endSequenceNumber   |-> [i \in 1 .. 8 |-> 0] ]

(* Retransmission Request at zero, then each field in turn at the values it is checked at *)
CheckedRetransmissionRequest ==
    { ZeroRetransmissionRequest }
        \cup { [ZeroRetransmissionRequest EXCEPT !.startSequenceNumber = one] : one \in Sample(8) }
        \cup { [ZeroRetransmissionRequest EXCEPT !.endSequenceNumber = one] : one \in Sample(8) }

(***************************************************************************)
(* Logout Request                                                          *)
(***************************************************************************)

LogoutRequest ==
    [ logoutReason : Sample(1),
      logoutText   : SampleBytes ]

EncodeLogoutRequest(message) ==
    message.logoutReason
        \o message.logoutText

DecodeLogoutRequest(bytes) ==
    LET logoutReason == ReadBytes(bytes, 1) IN IF ~logoutReason.ok THEN Fail ELSE
    LET logoutText == Ok(logoutReason.rest, << >>) IN IF ~logoutText.ok THEN Fail ELSE
    Ok([ logoutReason |-> logoutReason.value,
         logoutText   |-> logoutText.value ], logoutText.rest)

ZeroLogoutRequest ==
    [ logoutReason |-> [i \in 1 .. 1 |-> 0],
      logoutText   |-> << >> ]

(* Logout Request at zero, then each field in turn at the values it is checked at *)
CheckedLogoutRequest ==
    { ZeroLogoutRequest }
        \cup { [ZeroLogoutRequest EXCEPT !.logoutReason = one] : one \in Sample(1) }
        \cup { [ZeroLogoutRequest EXCEPT !.logoutText = one] : one \in SampleBytes }

(***************************************************************************)
(* Goodbye Packet                                                          *)
(***************************************************************************)

GoodbyePacket ==
    [ goodbyeReason : Sample(1),
      logoutText    : SampleBytes ]

EncodeGoodbyePacket(message) ==
    message.goodbyeReason
        \o message.logoutText

DecodeGoodbyePacket(bytes) ==
    LET goodbyeReason == ReadBytes(bytes, 1) IN IF ~goodbyeReason.ok THEN Fail ELSE
    LET logoutText == Ok(goodbyeReason.rest, << >>) IN IF ~logoutText.ok THEN Fail ELSE
    Ok([ goodbyeReason |-> goodbyeReason.value,
         logoutText    |-> logoutText.value ], logoutText.rest)

ZeroGoodbyePacket ==
    [ goodbyeReason |-> [i \in 1 .. 1 |-> 0],
      logoutText    |-> << >> ]

(* Goodbye Packet at zero, then each field in turn at the values it is checked at *)
CheckedGoodbyePacket ==
    { ZeroGoodbyePacket }
        \cup { [ZeroGoodbyePacket EXCEPT !.goodbyeReason = one] : one \in Sample(1) }
        \cup { [ZeroGoodbyePacket EXCEPT !.logoutText = one] : one \in SampleBytes }

(***************************************************************************)
(* Trading Session Update: 2 bytes                                         *)
(***************************************************************************)

TradingSessionUpdate ==
    [ matchingEngineId : Sample(1),
      tradingSessionId : Sample(1) ]

EncodeTradingSessionUpdate(message) ==
    message.matchingEngineId
        \o message.tradingSessionId

DecodeTradingSessionUpdate(bytes) ==
    LET matchingEngineId == ReadBytes(bytes, 1) IN IF ~matchingEngineId.ok THEN Fail ELSE
    LET tradingSessionId == ReadBytes(matchingEngineId.rest, 1) IN IF ~tradingSessionId.ok THEN Fail ELSE
    Ok([ matchingEngineId |-> matchingEngineId.value,
         tradingSessionId |-> tradingSessionId.value ], tradingSessionId.rest)

ZeroTradingSessionUpdate ==
    [ matchingEngineId |-> [i \in 1 .. 1 |-> 0],
      tradingSessionId |-> [i \in 1 .. 1 |-> 0] ]

(* Trading Session Update at zero, then each field in turn at the values it is checked at *)
CheckedTradingSessionUpdate ==
    { ZeroTradingSessionUpdate }
        \cup { [ZeroTradingSessionUpdate EXCEPT !.matchingEngineId = one] : one \in Sample(1) }
        \cup { [ZeroTradingSessionUpdate EXCEPT !.tradingSessionId = one] : one \in Sample(1) }

(***************************************************************************)
(* Test Packet                                                             *)
(***************************************************************************)

TestPacket ==
    [ testText : SampleBytes ]

EncodeTestPacket(message) ==
    message.testText

DecodeTestPacket(bytes) ==
    LET testText == Ok(bytes, << >>) IN IF ~testText.ok THEN Fail ELSE
    Ok([ testText |-> testText.value ], testText.rest)

ZeroTestPacket ==
    [ testText |-> << >> ]

(* Test Packet at zero, then each field in turn at the values it is checked at *)
CheckedTestPacket ==
    { ZeroTestPacket }
        \cup { [ZeroTestPacket EXCEPT !.testText = one] : one \in SampleBytes }

(***************************************************************************)
(* Esesm Payload, selected by Esesm Packet Type                            *)
(***************************************************************************)

SequencedDataPacketCode == 115  \* "s"
UnsequencedDataPacketCode == 85  \* "U"
LoginRequestCode == 108  \* "l"
LoginResponseCode == 114  \* "r"
SynchronizationCompleteCode == 99  \* "c"
RetransmissionRequestCode == 97  \* "a"
LogoutRequestCode == 88  \* "X"
GoodbyePacketCode == 71  \* "G"
TradingSessionUpdateCode == 117  \* "u"
ServerHeartbeatCode == 48  \* "0"
ClientHeartbeatCode == 49  \* "1"
TestPacketCode == 84  \* "T"

EsesmPayload ==
    [ tag : {SequencedDataPacketCode}, body : SequencedDataPacket ]
        \cup [ tag : {UnsequencedDataPacketCode}, body : UnsequencedDataPacket ]
        \cup [ tag : {LoginRequestCode}, body : LoginRequest ]
        \cup [ tag : {LoginResponseCode}, body : LoginResponse ]
        \cup [ tag : {SynchronizationCompleteCode}, body : SynchronizationComplete ]
        \cup [ tag : {RetransmissionRequestCode}, body : RetransmissionRequest ]
        \cup [ tag : {LogoutRequestCode}, body : LogoutRequest ]
        \cup [ tag : {GoodbyePacketCode}, body : GoodbyePacket ]
        \cup [ tag : {TradingSessionUpdateCode}, body : TradingSessionUpdate ]
        \cup [ tag : {ServerHeartbeatCode}, body : {[empty |-> 0]} ]
        \cup [ tag : {ClientHeartbeatCode}, body : {[empty |-> 0]} ]
        \cup [ tag : {TestPacketCode}, body : TestPacket ]

EncodeEsesmPayload(message) ==
    CASE message.tag = SequencedDataPacketCode -> EncodeSequencedDataPacket(message.body)
      [] message.tag = UnsequencedDataPacketCode -> EncodeUnsequencedDataPacket(message.body)
      [] message.tag = LoginRequestCode -> EncodeLoginRequest(message.body)
      [] message.tag = LoginResponseCode -> EncodeLoginResponse(message.body)
      [] message.tag = SynchronizationCompleteCode -> EncodeSynchronizationComplete(message.body)
      [] message.tag = RetransmissionRequestCode -> EncodeRetransmissionRequest(message.body)
      [] message.tag = LogoutRequestCode -> EncodeLogoutRequest(message.body)
      [] message.tag = GoodbyePacketCode -> EncodeGoodbyePacket(message.body)
      [] message.tag = TradingSessionUpdateCode -> EncodeTradingSessionUpdate(message.body)
      [] message.tag = ServerHeartbeatCode -> << >>
      [] message.tag = ClientHeartbeatCode -> << >>
      [] message.tag = TestPacketCode -> EncodeTestPacket(message.body)

DecodeEsesmPayload(tag, bytes) ==
    LET read ==
            CASE tag = SequencedDataPacketCode -> DecodeSequencedDataPacket(bytes)
              [] tag = UnsequencedDataPacketCode -> DecodeUnsequencedDataPacket(bytes)
              [] tag = LoginRequestCode -> DecodeLoginRequest(bytes)
              [] tag = LoginResponseCode -> DecodeLoginResponse(bytes)
              [] tag = SynchronizationCompleteCode -> DecodeSynchronizationComplete(bytes)
              [] tag = RetransmissionRequestCode -> DecodeRetransmissionRequest(bytes)
              [] tag = LogoutRequestCode -> DecodeLogoutRequest(bytes)
              [] tag = GoodbyePacketCode -> DecodeGoodbyePacket(bytes)
              [] tag = TradingSessionUpdateCode -> DecodeTradingSessionUpdate(bytes)
              [] tag = ServerHeartbeatCode -> Ok([empty |-> 0], bytes)
              [] tag = ClientHeartbeatCode -> Ok([empty |-> 0], bytes)
              [] tag = TestPacketCode -> DecodeTestPacket(bytes)
              [] OTHER -> Fail
    IN  IF ~read.ok THEN Fail ELSE Ok([tag |-> tag, body |-> read.value], read.rest)

ZeroEsesmPayload == [tag |-> SequencedDataPacketCode, body |-> ZeroSequencedDataPacket]

(* Each Esesm Payload in turn, at the values the message it names is checked at *)
CheckedEsesmPayload ==
    { [tag |-> SequencedDataPacketCode, body |-> one] : one \in CheckedSequencedDataPacket }
        \cup { [tag |-> UnsequencedDataPacketCode, body |-> one] : one \in CheckedUnsequencedDataPacket }
        \cup { [tag |-> LoginRequestCode, body |-> one] : one \in CheckedLoginRequest }
        \cup { [tag |-> LoginResponseCode, body |-> one] : one \in CheckedLoginResponse }
        \cup { [tag |-> SynchronizationCompleteCode, body |-> one] : one \in CheckedSynchronizationComplete }
        \cup { [tag |-> RetransmissionRequestCode, body |-> one] : one \in CheckedRetransmissionRequest }
        \cup { [tag |-> LogoutRequestCode, body |-> one] : one \in CheckedLogoutRequest }
        \cup { [tag |-> GoodbyePacketCode, body |-> one] : one \in CheckedGoodbyePacket }
        \cup { [tag |-> TradingSessionUpdateCode, body |-> one] : one \in CheckedTradingSessionUpdate }
        \cup { [tag |-> ServerHeartbeatCode, body |-> [empty |-> 0]] }
        \cup { [tag |-> ClientHeartbeatCode, body |-> [empty |-> 0]] }
        \cup { [tag |-> TestPacketCode, body |-> one] : one \in CheckedTestPacket }

(***************************************************************************)
(* Esesm Tcp Packet, framed by Esesm Packet Length                         *)
(***************************************************************************)

EsesmTcpPacket ==
    [ esesmPayload : EsesmPayload ]

EncodeEsesmTcpPacketBody(message) ==
    EncodeUIntBE(message.esesmPayload.tag, 1)
        \o EncodeEsesmPayload(message.esesmPayload)

(* Esesm Packet Length counts the bytes it frames, so it is written from them *)
EncodeEsesmTcpPacket(message) ==
    LET body == EncodeEsesmTcpPacketBody(message)
    IN  EncodeUIntLE(Len(body), 2) \o body

DecodeEsesmTcpPacketBody(bytes) ==
    LET esesmPacketType == ReadUIntBE(bytes, 1) IN IF ~esesmPacketType.ok THEN Fail ELSE
    LET esesmPayload == DecodeEsesmPayload(esesmPacketType.value, esesmPacketType.rest) IN IF ~esesmPayload.ok THEN Fail ELSE
    Ok([ esesmPayload |-> esesmPayload.value ], esesmPayload.rest)

DecodeEsesmTcpPacket(bytes) ==
    LET length == ReadUIntLE(bytes, 2) IN IF ~length.ok THEN Fail ELSE
    IF Len(length.rest) < length.value THEN Fail ELSE
    LET framed == SubSeq(length.rest, 1, length.value)
        beyond == SubSeq(length.rest, length.value + 1, Len(length.rest))
        body   == DecodeEsesmTcpPacketBody(framed)
    IN  IF ~body.ok \/ body.rest # << >> THEN Fail ELSE
    Ok(body.value, beyond)

ZeroEsesmTcpPacket ==
    [ esesmPayload |-> ZeroEsesmPayload ]

(* Esesm Tcp Packet at zero, then each field in turn at the values it is checked at *)
CheckedEsesmTcpPacket ==
    { ZeroEsesmTcpPacket }
        \cup { [ZeroEsesmTcpPacket EXCEPT !.esesmPayload = one] : one \in CheckedEsesmPayload }

(* A run of Esesm Tcp Packet, written one after another *)
RECURSIVE EncodeEsesmTcpPacketList(_)
EncodeEsesmTcpPacketList(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeEsesmTcpPacket(Head(messages)) \o EncodeEsesmTcpPacketList(Tail(messages))

(* As many Esesm Tcp Packet as the bytes hold, which is what its payload rule states. *)
(* Each one takes bytes off the reader, so the run ends where the data does. *)
RECURSIVE ReadEsesmTcpPacketAll(_)
ReadEsesmTcpPacketAll(bytes) ==
    IF bytes = << >>
    THEN Ok(<< >>, << >>)
    ELSE LET one == DecodeEsesmTcpPacket(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadEsesmTcpPacketAll(one.rest)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Esesm Tcp Packet of each kind, for the lists that carry them *)
OneEsesmTcpPacket ==
    { [ZeroEsesmTcpPacket EXCEPT !.esesmPayload = [tag |-> SequencedDataPacketCode, body |-> ZeroSequencedDataPacket]],
      [ZeroEsesmTcpPacket EXCEPT !.esesmPayload = [tag |-> UnsequencedDataPacketCode, body |-> ZeroUnsequencedDataPacket]],
      [ZeroEsesmTcpPacket EXCEPT !.esesmPayload = [tag |-> LoginRequestCode, body |-> ZeroLoginRequest]],
      [ZeroEsesmTcpPacket EXCEPT !.esesmPayload = [tag |-> LoginResponseCode, body |-> ZeroLoginResponse]],
      [ZeroEsesmTcpPacket EXCEPT !.esesmPayload = [tag |-> SynchronizationCompleteCode, body |-> ZeroSynchronizationComplete]],
      [ZeroEsesmTcpPacket EXCEPT !.esesmPayload = [tag |-> RetransmissionRequestCode, body |-> ZeroRetransmissionRequest]],
      [ZeroEsesmTcpPacket EXCEPT !.esesmPayload = [tag |-> LogoutRequestCode, body |-> ZeroLogoutRequest]],
      [ZeroEsesmTcpPacket EXCEPT !.esesmPayload = [tag |-> GoodbyePacketCode, body |-> ZeroGoodbyePacket]],
      [ZeroEsesmTcpPacket EXCEPT !.esesmPayload = [tag |-> TradingSessionUpdateCode, body |-> ZeroTradingSessionUpdate]],
      [ZeroEsesmTcpPacket EXCEPT !.esesmPayload = [tag |-> ServerHeartbeatCode, body |-> [empty |-> 0]]],
      [ZeroEsesmTcpPacket EXCEPT !.esesmPayload = [tag |-> ClientHeartbeatCode, body |-> [empty |-> 0]]],
      [ZeroEsesmTcpPacket EXCEPT !.esesmPayload = [tag |-> TestPacketCode, body |-> ZeroTestPacket]] }

(***************************************************************************)
(* Tcp Packet                                                              *)
(***************************************************************************)

TcpPacket ==
    [ esesmTcpPacket : SampleLists(OneEsesmTcpPacket) ]

EncodeTcpPacket(message) ==
    EncodeEsesmTcpPacketList(message.esesmTcpPacket)

DecodeTcpPacket(bytes) ==
    LET esesmTcpPacket == ReadEsesmTcpPacketAll(bytes) IN IF ~esesmTcpPacket.ok THEN Fail ELSE
    Ok([ esesmTcpPacket |-> esesmTcpPacket.value ], esesmTcpPacket.rest)

ZeroTcpPacket ==
    [ esesmTcpPacket |-> << >> ]

(* Tcp Packet at zero, then each field in turn at the values it is checked at *)
CheckedTcpPacket ==
    { ZeroTcpPacket }
        \cup { [ZeroTcpPacket EXCEPT !.esesmTcpPacket = one] : one \in SampleLists(OneEsesmTcpPacket) }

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

(* Every Sequenced Data Packet decodes back to what was encoded, and leaves nothing over *)
RoundTripSequencedDataPacket ==
    \A message \in CheckedSequencedDataPacket :
        LET read == DecodeSequencedDataPacket(EncodeSequencedDataPacket(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Refresh Request Message decodes back to what was encoded, and leaves nothing over *)
RoundTripRefreshRequestMessage ==
    \A message \in CheckedRefreshRequestMessage :
        LET read == DecodeRefreshRequestMessage(EncodeRefreshRequestMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Refresh Response Message decodes back to what was encoded, and leaves nothing over *)
RoundTripRefreshResponseMessage ==
    \A message \in CheckedRefreshResponseMessage :
        LET read == DecodeRefreshResponseMessage(EncodeRefreshResponseMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every End Of Refresh Notification Message decodes back to what was encoded, and leaves nothing over *)
RoundTripEndOfRefreshNotificationMessage ==
    \A message \in CheckedEndOfRefreshNotificationMessage :
        LET read == DecodeEndOfRefreshNotificationMessage(EncodeEndOfRefreshNotificationMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Unsequenced Data Packet decodes back to what was encoded, and leaves nothing over *)
RoundTripUnsequencedDataPacket ==
    \A message \in CheckedUnsequencedDataPacket :
        LET read == DecodeUnsequencedDataPacket(EncodeUnsequencedDataPacket(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Requested Matching Engine decodes back to what was encoded, and leaves nothing over *)
RoundTripRequestedMatchingEngine ==
    \A message \in CheckedRequestedMatchingEngine :
        LET read == DecodeRequestedMatchingEngine(EncodeRequestedMatchingEngine(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Login Request decodes back to what was encoded, and leaves nothing over *)
RoundTripLoginRequest ==
    \A message \in CheckedLoginRequest :
        LET read == DecodeLoginRequest(EncodeLoginRequest(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Login Matching Engine decodes back to what was encoded, and leaves nothing over *)
RoundTripLoginMatchingEngine ==
    \A message \in CheckedLoginMatchingEngine :
        LET read == DecodeLoginMatchingEngine(EncodeLoginMatchingEngine(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Login Response decodes back to what was encoded, and leaves nothing over *)
RoundTripLoginResponse ==
    \A message \in CheckedLoginResponse :
        LET read == DecodeLoginResponse(EncodeLoginResponse(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Synchronization Complete decodes back to what was encoded, and leaves nothing over *)
RoundTripSynchronizationComplete ==
    \A message \in CheckedSynchronizationComplete :
        LET read == DecodeSynchronizationComplete(EncodeSynchronizationComplete(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Retransmission Request decodes back to what was encoded, and leaves nothing over *)
RoundTripRetransmissionRequest ==
    \A message \in CheckedRetransmissionRequest :
        LET read == DecodeRetransmissionRequest(EncodeRetransmissionRequest(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Logout Request decodes back to what was encoded, and leaves nothing over *)
RoundTripLogoutRequest ==
    \A message \in CheckedLogoutRequest :
        LET read == DecodeLogoutRequest(EncodeLogoutRequest(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Goodbye Packet decodes back to what was encoded, and leaves nothing over *)
RoundTripGoodbyePacket ==
    \A message \in CheckedGoodbyePacket :
        LET read == DecodeGoodbyePacket(EncodeGoodbyePacket(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Trading Session Update decodes back to what was encoded, and leaves nothing over *)
RoundTripTradingSessionUpdate ==
    \A message \in CheckedTradingSessionUpdate :
        LET read == DecodeTradingSessionUpdate(EncodeTradingSessionUpdate(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Test Packet decodes back to what was encoded, and leaves nothing over *)
RoundTripTestPacket ==
    \A message \in CheckedTestPacket :
        LET read == DecodeTestPacket(EncodeTestPacket(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Esesm Tcp Packet decodes back to what was encoded, and leaves nothing over *)
RoundTripEsesmTcpPacket ==
    \A message \in CheckedEsesmTcpPacket :
        LET read == DecodeEsesmTcpPacket(EncodeEsesmTcpPacket(message))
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

(* A Unsequenced Message is selected by the Unsequenced Message Type it is written under *)
SelectsUnsequencedMessage ==
    \A message \in CheckedUnsequencedMessage :
        LET sent == EncodeUnsequencedMessage(message)
            read == DecodeUnsequencedMessage(message.tag, sent)
        IN  read.ok /\ read.value.tag = message.tag

(* A Esesm Payload is selected by the Esesm Packet Type it is written under *)
SelectsEsesmPayload ==
    \A message \in CheckedEsesmPayload :
        LET sent == EncodeEsesmPayload(message)
            read == DecodeEsesmPayload(message.tag, sent)
        IN  read.ok /\ read.value.tag = message.tag

(* Esesm Packet Length is written from the bytes it frames *)
FramesEsesmTcpPacket ==
    \A message \in CheckedEsesmTcpPacket :
        LET bytes == EncodeEsesmTcpPacket(message)
        IN  DecodeUIntLE(SubSeq(bytes, 1, 2)) = Len(bytes) - 2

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

(* Sequenced Data Packet laid out: what each field holds, and the bytes the model sends it as *)
LaidSequencedDataPacket ==
    << [ value |-> [ sequenceNumber       |-> Placed(1, 8),
                     matchingEngineId     |-> Placed(9, 1),
                     sequencedMessageType |-> Placed(10, 1) ],
         sent  |-> Placed(1, 10) ] >>

(* Sequenced Data Packet writes every byte where the model places it, and reads it from there *)
LayoutSequencedDataPacket ==
    \A at \in DOMAIN LaidSequencedDataPacket :
        LET laid == LaidSequencedDataPacket[at]
            read == DecodeSequencedDataPacket(laid.sent)
        IN  /\ EncodeSequencedDataPacket(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Refresh Request Message laid out: what each field holds, and the bytes the model sends it as *)
LaidRefreshRequestMessage ==
    << [ value |-> [ refreshMessageType |-> Placed(1, 1) ],
         sent  |-> Placed(1, 1) ] >>

(* Refresh Request Message writes every byte where the model places it, and reads it from there *)
LayoutRefreshRequestMessage ==
    \A at \in DOMAIN LaidRefreshRequestMessage :
        LET laid == LaidRefreshRequestMessage[at]
            read == DecodeRefreshRequestMessage(laid.sent)
        IN  /\ EncodeRefreshRequestMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Refresh Response Message laid out: what each field holds, and the bytes the model sends it as *)
LaidRefreshResponseMessage ==
    << [ value |-> [ sequenceNumber |-> Placed(1, 8) ],
         sent  |-> Placed(1, 8) ] >>

(* Refresh Response Message writes every byte where the model places it, and reads it from there *)
LayoutRefreshResponseMessage ==
    \A at \in DOMAIN LaidRefreshResponseMessage :
        LET laid == LaidRefreshResponseMessage[at]
            read == DecodeRefreshResponseMessage(laid.sent)
        IN  /\ EncodeRefreshResponseMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* End Of Refresh Notification Message laid out: what each field holds, and the bytes the model sends it as *)
LaidEndOfRefreshNotificationMessage ==
    << [ value |-> [ refreshMessageType |-> Placed(1, 1) ],
         sent  |-> Placed(1, 1) ] >>

(* End Of Refresh Notification Message writes every byte where the model places it, and reads it from there *)
LayoutEndOfRefreshNotificationMessage ==
    \A at \in DOMAIN LaidEndOfRefreshNotificationMessage :
        LET laid == LaidEndOfRefreshNotificationMessage[at]
            read == DecodeEndOfRefreshNotificationMessage(laid.sent)
        IN  /\ EncodeEndOfRefreshNotificationMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Unsequenced Data Packet laid out: what each field holds, and the bytes the model sends it as *)
LaidUnsequencedDataPacket ==
    << [ value |-> [ unsequencedMessage |-> [tag |-> RefreshRequestMessageCode, body |-> LaidRefreshRequestMessage[1].value] ],
         sent  |-> <<82>> \o LaidRefreshRequestMessage[1].sent ],
       [ value |-> [ unsequencedMessage |-> [tag |-> RefreshResponseMessageCode, body |-> LaidRefreshResponseMessage[1].value] ],
         sent  |-> <<114>> \o LaidRefreshResponseMessage[1].sent ],
       [ value |-> [ unsequencedMessage |-> [tag |-> EndOfRefreshNotificationMessageCode, body |-> LaidEndOfRefreshNotificationMessage[1].value] ],
         sent  |-> <<69>> \o LaidEndOfRefreshNotificationMessage[1].sent ] >>

(* Unsequenced Data Packet writes every byte where the model places it, and reads it from there *)
LayoutUnsequencedDataPacket ==
    \A at \in DOMAIN LaidUnsequencedDataPacket :
        LET laid == LaidUnsequencedDataPacket[at]
            read == DecodeUnsequencedDataPacket(laid.sent)
        IN  /\ EncodeUnsequencedDataPacket(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Requested Matching Engine laid out: what each field holds, and the bytes the model sends it as *)
LaidRequestedMatchingEngine ==
    << [ value |-> [ requestedTradingSessionId |-> Placed(1, 1),
                     requestedSequenceNumber   |-> Placed(2, 8) ],
         sent  |-> Placed(1, 9) ] >>

(* Requested Matching Engine writes every byte where the model places it, and reads it from there *)
LayoutRequestedMatchingEngine ==
    \A at \in DOMAIN LaidRequestedMatchingEngine :
        LET laid == LaidRequestedMatchingEngine[at]
            read == DecodeRequestedMatchingEngine(laid.sent)
        IN  /\ EncodeRequestedMatchingEngine(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Login Request laid out: what each field holds, and the bytes the model sends it as *)
LaidLoginRequest ==
    << [ value |-> [ esesmVersion            |-> Placed(1, 5),
                     username                |-> Placed(6, 5),
                     computerId              |-> Placed(11, 8),
                     applicationProtocol     |-> Placed(19, 8),
                     requestedMatchingEngine |-> <<LaidRequestedMatchingEngine[1].value, LaidRequestedMatchingEngine[1].value>> ],
         sent  |-> Placed(1, 26) \o <<2>> \o LaidRequestedMatchingEngine[1].sent \o LaidRequestedMatchingEngine[1].sent ] >>

(* Login Request writes every byte where the model places it, and reads it from there *)
LayoutLoginRequest ==
    \A at \in DOMAIN LaidLoginRequest :
        LET laid == LaidLoginRequest[at]
            read == DecodeLoginRequest(laid.sent)
        IN  /\ EncodeLoginRequest(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Login Matching Engine laid out: what each field holds, and the bytes the model sends it as *)
LaidLoginMatchingEngine ==
    << [ value |-> [ loginStatus           |-> Placed(1, 1),
                     tradingSessionId      |-> Placed(2, 1),
                     highestSequenceNumber |-> Placed(3, 8) ],
         sent  |-> Placed(1, 10) ] >>

(* Login Matching Engine writes every byte where the model places it, and reads it from there *)
LayoutLoginMatchingEngine ==
    \A at \in DOMAIN LaidLoginMatchingEngine :
        LET laid == LaidLoginMatchingEngine[at]
            read == DecodeLoginMatchingEngine(laid.sent)
        IN  /\ EncodeLoginMatchingEngine(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Login Response laid out: what each field holds, and the bytes the model sends it as *)
LaidLoginResponse ==
    << [ value |-> [ loginMatchingEngine |-> <<LaidLoginMatchingEngine[1].value, LaidLoginMatchingEngine[1].value>> ],
         sent  |-> <<2>> \o LaidLoginMatchingEngine[1].sent \o LaidLoginMatchingEngine[1].sent ] >>

(* Login Response writes every byte where the model places it, and reads it from there *)
LayoutLoginResponse ==
    \A at \in DOMAIN LaidLoginResponse :
        LET laid == LaidLoginResponse[at]
            read == DecodeLoginResponse(laid.sent)
        IN  /\ EncodeLoginResponse(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Synchronization Complete laid out: what each field holds, and the bytes the model sends it as *)
LaidSynchronizationComplete ==
    << [ value |-> [ matchingEngineId |-> Placed(1, 1) ],
         sent  |-> Placed(1, 1) ] >>

(* Synchronization Complete writes every byte where the model places it, and reads it from there *)
LayoutSynchronizationComplete ==
    \A at \in DOMAIN LaidSynchronizationComplete :
        LET laid == LaidSynchronizationComplete[at]
            read == DecodeSynchronizationComplete(laid.sent)
        IN  /\ EncodeSynchronizationComplete(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Retransmission Request laid out: what each field holds, and the bytes the model sends it as *)
LaidRetransmissionRequest ==
    << [ value |-> [ startSequenceNumber |-> Placed(1, 8),
                     endSequenceNumber   |-> Placed(9, 8) ],
         sent  |-> Placed(1, 16) ] >>

(* Retransmission Request writes every byte where the model places it, and reads it from there *)
LayoutRetransmissionRequest ==
    \A at \in DOMAIN LaidRetransmissionRequest :
        LET laid == LaidRetransmissionRequest[at]
            read == DecodeRetransmissionRequest(laid.sent)
        IN  /\ EncodeRetransmissionRequest(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Logout Request laid out: what each field holds, and the bytes the model sends it as *)
LaidLogoutRequest ==
    << [ value |-> [ logoutReason |-> Placed(1, 1),
                     logoutText   |-> Placed(2, 3) ],
         sent  |-> Placed(1, 4) ] >>

(* Logout Request writes every byte where the model places it, and reads it from there *)
LayoutLogoutRequest ==
    \A at \in DOMAIN LaidLogoutRequest :
        LET laid == LaidLogoutRequest[at]
            read == DecodeLogoutRequest(laid.sent)
        IN  /\ EncodeLogoutRequest(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Goodbye Packet laid out: what each field holds, and the bytes the model sends it as *)
LaidGoodbyePacket ==
    << [ value |-> [ goodbyeReason |-> Placed(1, 1),
                     logoutText    |-> Placed(2, 3) ],
         sent  |-> Placed(1, 4) ] >>

(* Goodbye Packet writes every byte where the model places it, and reads it from there *)
LayoutGoodbyePacket ==
    \A at \in DOMAIN LaidGoodbyePacket :
        LET laid == LaidGoodbyePacket[at]
            read == DecodeGoodbyePacket(laid.sent)
        IN  /\ EncodeGoodbyePacket(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Trading Session Update laid out: what each field holds, and the bytes the model sends it as *)
LaidTradingSessionUpdate ==
    << [ value |-> [ matchingEngineId |-> Placed(1, 1),
                     tradingSessionId |-> Placed(2, 1) ],
         sent  |-> Placed(1, 2) ] >>

(* Trading Session Update writes every byte where the model places it, and reads it from there *)
LayoutTradingSessionUpdate ==
    \A at \in DOMAIN LaidTradingSessionUpdate :
        LET laid == LaidTradingSessionUpdate[at]
            read == DecodeTradingSessionUpdate(laid.sent)
        IN  /\ EncodeTradingSessionUpdate(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Test Packet laid out: what each field holds, and the bytes the model sends it as *)
LaidTestPacket ==
    << [ value |-> [ testText |-> Placed(1, 3) ],
         sent  |-> Placed(1, 3) ] >>

(* Test Packet writes every byte where the model places it, and reads it from there *)
LayoutTestPacket ==
    \A at \in DOMAIN LaidTestPacket :
        LET laid == LaidTestPacket[at]
            read == DecodeTestPacket(laid.sent)
        IN  /\ EncodeTestPacket(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Esesm Tcp Packet laid out: what each field holds, and the bytes the model sends it as *)
LaidEsesmTcpPacket ==
    << [ value |-> [ esesmPayload |-> [tag |-> SequencedDataPacketCode, body |-> LaidSequencedDataPacket[1].value] ],
         sent  |-> <<11, 0, 115>> \o LaidSequencedDataPacket[1].sent ],
       [ value |-> [ esesmPayload |-> [tag |-> UnsequencedDataPacketCode, body |-> LaidUnsequencedDataPacket[1].value] ],
         sent  |-> <<3, 0, 85>> \o LaidUnsequencedDataPacket[1].sent ],
       [ value |-> [ esesmPayload |-> [tag |-> LoginRequestCode, body |-> LaidLoginRequest[1].value] ],
         sent  |-> <<46, 0, 108>> \o LaidLoginRequest[1].sent ],
       [ value |-> [ esesmPayload |-> [tag |-> LoginResponseCode, body |-> LaidLoginResponse[1].value] ],
         sent  |-> <<22, 0, 114>> \o LaidLoginResponse[1].sent ],
       [ value |-> [ esesmPayload |-> [tag |-> SynchronizationCompleteCode, body |-> LaidSynchronizationComplete[1].value] ],
         sent  |-> <<2, 0, 99>> \o LaidSynchronizationComplete[1].sent ],
       [ value |-> [ esesmPayload |-> [tag |-> RetransmissionRequestCode, body |-> LaidRetransmissionRequest[1].value] ],
         sent  |-> <<17, 0, 97>> \o LaidRetransmissionRequest[1].sent ],
       [ value |-> [ esesmPayload |-> [tag |-> LogoutRequestCode, body |-> LaidLogoutRequest[1].value] ],
         sent  |-> <<5, 0, 88>> \o LaidLogoutRequest[1].sent ],
       [ value |-> [ esesmPayload |-> [tag |-> GoodbyePacketCode, body |-> LaidGoodbyePacket[1].value] ],
         sent  |-> <<5, 0, 71>> \o LaidGoodbyePacket[1].sent ],
       [ value |-> [ esesmPayload |-> [tag |-> TradingSessionUpdateCode, body |-> LaidTradingSessionUpdate[1].value] ],
         sent  |-> <<3, 0, 117>> \o LaidTradingSessionUpdate[1].sent ],
       [ value |-> [ esesmPayload |-> [tag |-> ServerHeartbeatCode, body |-> [empty |-> 0]] ],
         sent  |-> <<1, 0, 48>> ],
       [ value |-> [ esesmPayload |-> [tag |-> ClientHeartbeatCode, body |-> [empty |-> 0]] ],
         sent  |-> <<1, 0, 49>> ],
       [ value |-> [ esesmPayload |-> [tag |-> TestPacketCode, body |-> LaidTestPacket[1].value] ],
         sent  |-> <<4, 0, 84>> \o LaidTestPacket[1].sent ] >>

(* Esesm Tcp Packet writes every byte where the model places it, and reads it from there *)
LayoutEsesmTcpPacket ==
    \A at \in DOMAIN LaidEsesmTcpPacket :
        LET laid == LaidEsesmTcpPacket[at]
            read == DecodeEsesmTcpPacket(laid.sent)
        IN  /\ EncodeEsesmTcpPacket(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Tcp Packet laid out: what each field holds, and the bytes the model sends it as *)
LaidTcpPacket ==
    << [ value |-> [ esesmTcpPacket |-> <<LaidEsesmTcpPacket[1].value, LaidEsesmTcpPacket[2].value>> ],
         sent  |-> LaidEsesmTcpPacket[1].sent \o LaidEsesmTcpPacket[2].sent ] >>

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

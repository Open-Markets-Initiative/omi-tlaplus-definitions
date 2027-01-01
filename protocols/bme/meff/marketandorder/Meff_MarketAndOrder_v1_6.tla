--------------------- MODULE Meff_MarketAndOrder_v1_6 ----------------------
(***************************************************************************)
(* Bolsas y Mercados Españoles MEFF Market And Order v1.6                  *)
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
(* Logon Response Message: 26 bytes                                        *)
(***************************************************************************)

LogonResponseMessage ==
    [ sequenceNumber         : Sample(4),
      heartBtInt             : Sample(1),
      protocolVersion        : Sample(6),
      testProductionInd      : Sample(1),
      environmentCode        : Sample(2),
      sessionDate            : Sample(4),
      expectedSequenceNumber : Sample(4),
      sequenceNumberTo       : Sample(4) ]

EncodeLogonResponseMessage(message) ==
    message.sequenceNumber
        \o message.heartBtInt
        \o message.protocolVersion
        \o message.testProductionInd
        \o message.environmentCode
        \o message.sessionDate
        \o message.expectedSequenceNumber
        \o message.sequenceNumberTo

DecodeLogonResponseMessage(bytes) ==
    LET sequenceNumber == ReadBytes(bytes, 4) IN IF ~sequenceNumber.ok THEN Fail ELSE
    LET heartBtInt == ReadBytes(sequenceNumber.rest, 1) IN IF ~heartBtInt.ok THEN Fail ELSE
    LET protocolVersion == ReadBytes(heartBtInt.rest, 6) IN IF ~protocolVersion.ok THEN Fail ELSE
    LET testProductionInd == ReadBytes(protocolVersion.rest, 1) IN IF ~testProductionInd.ok THEN Fail ELSE
    LET environmentCode == ReadBytes(testProductionInd.rest, 2) IN IF ~environmentCode.ok THEN Fail ELSE
    LET sessionDate == ReadBytes(environmentCode.rest, 4) IN IF ~sessionDate.ok THEN Fail ELSE
    LET expectedSequenceNumber == ReadBytes(sessionDate.rest, 4) IN IF ~expectedSequenceNumber.ok THEN Fail ELSE
    LET sequenceNumberTo == ReadBytes(expectedSequenceNumber.rest, 4) IN IF ~sequenceNumberTo.ok THEN Fail ELSE
    Ok([ sequenceNumber         |-> sequenceNumber.value,
         heartBtInt             |-> heartBtInt.value,
         protocolVersion        |-> protocolVersion.value,
         testProductionInd      |-> testProductionInd.value,
         environmentCode        |-> environmentCode.value,
         sessionDate            |-> sessionDate.value,
         expectedSequenceNumber |-> expectedSequenceNumber.value,
         sequenceNumberTo       |-> sequenceNumberTo.value ], sequenceNumberTo.rest)

ZeroLogonResponseMessage ==
    [ sequenceNumber         |-> [i \in 1 .. 4 |-> 0],
      heartBtInt             |-> [i \in 1 .. 1 |-> 0],
      protocolVersion        |-> [i \in 1 .. 6 |-> 0],
      testProductionInd      |-> [i \in 1 .. 1 |-> 0],
      environmentCode        |-> [i \in 1 .. 2 |-> 0],
      sessionDate            |-> [i \in 1 .. 4 |-> 0],
      expectedSequenceNumber |-> [i \in 1 .. 4 |-> 0],
      sequenceNumberTo       |-> [i \in 1 .. 4 |-> 0] ]

(* Logon Response Message at zero, then each field in turn at the values it is checked at *)
CheckedLogonResponseMessage ==
    { ZeroLogonResponseMessage }
        \cup { [ZeroLogonResponseMessage EXCEPT !.sequenceNumber = one] : one \in Sample(4) }
        \cup { [ZeroLogonResponseMessage EXCEPT !.heartBtInt = one] : one \in Sample(1) }
        \cup { [ZeroLogonResponseMessage EXCEPT !.protocolVersion = one] : one \in Sample(6) }
        \cup { [ZeroLogonResponseMessage EXCEPT !.testProductionInd = one] : one \in Sample(1) }
        \cup { [ZeroLogonResponseMessage EXCEPT !.environmentCode = one] : one \in Sample(2) }
        \cup { [ZeroLogonResponseMessage EXCEPT !.sessionDate = one] : one \in Sample(4) }
        \cup { [ZeroLogonResponseMessage EXCEPT !.expectedSequenceNumber = one] : one \in Sample(4) }
        \cup { [ZeroLogonResponseMessage EXCEPT !.sequenceNumberTo = one] : one \in Sample(4) }

(***************************************************************************)
(* Logout Response Message: 5 bytes                                        *)
(***************************************************************************)

LogoutResponseMessage ==
    [ sequenceNumber : Sample(4),
      logoutReason   : Sample(1) ]

EncodeLogoutResponseMessage(message) ==
    message.sequenceNumber
        \o message.logoutReason

DecodeLogoutResponseMessage(bytes) ==
    LET sequenceNumber == ReadBytes(bytes, 4) IN IF ~sequenceNumber.ok THEN Fail ELSE
    LET logoutReason == ReadBytes(sequenceNumber.rest, 1) IN IF ~logoutReason.ok THEN Fail ELSE
    Ok([ sequenceNumber |-> sequenceNumber.value,
         logoutReason   |-> logoutReason.value ], logoutReason.rest)

ZeroLogoutResponseMessage ==
    [ sequenceNumber |-> [i \in 1 .. 4 |-> 0],
      logoutReason   |-> [i \in 1 .. 1 |-> 0] ]

(* Logout Response Message at zero, then each field in turn at the values it is checked at *)
CheckedLogoutResponseMessage ==
    { ZeroLogoutResponseMessage }
        \cup { [ZeroLogoutResponseMessage EXCEPT !.sequenceNumber = one] : one \in Sample(4) }
        \cup { [ZeroLogoutResponseMessage EXCEPT !.logoutReason = one] : one \in Sample(1) }

(***************************************************************************)
(* Heartbeat Message: 4 bytes                                              *)
(***************************************************************************)

HeartbeatMessage ==
    [ sequenceNumber : Sample(4) ]

EncodeHeartbeatMessage(message) ==
    message.sequenceNumber

DecodeHeartbeatMessage(bytes) ==
    LET sequenceNumber == ReadBytes(bytes, 4) IN IF ~sequenceNumber.ok THEN Fail ELSE
    Ok([ sequenceNumber |-> sequenceNumber.value ], sequenceNumber.rest)

ZeroHeartbeatMessage ==
    [ sequenceNumber |-> [i \in 1 .. 4 |-> 0] ]

(* Heartbeat Message at zero, then each field in turn at the values it is checked at *)
CheckedHeartbeatMessage ==
    { ZeroHeartbeatMessage }
        \cup { [ZeroHeartbeatMessage EXCEPT !.sequenceNumber = one] : one \in Sample(4) }

(***************************************************************************)
(* Network Status Message: 5 bytes                                         *)
(***************************************************************************)

NetworkStatusMessage ==
    [ sequenceNumber     : Sample(4),
      networkStatusValue : Sample(1) ]

EncodeNetworkStatusMessage(message) ==
    message.sequenceNumber
        \o message.networkStatusValue

DecodeNetworkStatusMessage(bytes) ==
    LET sequenceNumber == ReadBytes(bytes, 4) IN IF ~sequenceNumber.ok THEN Fail ELSE
    LET networkStatusValue == ReadBytes(sequenceNumber.rest, 1) IN IF ~networkStatusValue.ok THEN Fail ELSE
    Ok([ sequenceNumber     |-> sequenceNumber.value,
         networkStatusValue |-> networkStatusValue.value ], networkStatusValue.rest)

ZeroNetworkStatusMessage ==
    [ sequenceNumber     |-> [i \in 1 .. 4 |-> 0],
      networkStatusValue |-> [i \in 1 .. 1 |-> 0] ]

(* Network Status Message at zero, then each field in turn at the values it is checked at *)
CheckedNetworkStatusMessage ==
    { ZeroNetworkStatusMessage }
        \cup { [ZeroNetworkStatusMessage EXCEPT !.sequenceNumber = one] : one \in Sample(4) }
        \cup { [ZeroNetworkStatusMessage EXCEPT !.networkStatusValue = one] : one \in Sample(1) }

(***************************************************************************)
(* Logon Message: 53 bytes                                                 *)
(***************************************************************************)

LogonMessage ==
    [ username               : Sample(7),
      password               : Sample(10),
      softwareName           : Sample(25),
      expectedSequenceNumber : Sample(4),
      subscriptions          : Sample(1),
      protocolVersion        : Sample(6) ]

EncodeLogonMessage(message) ==
    message.username
        \o message.password
        \o message.softwareName
        \o message.expectedSequenceNumber
        \o message.subscriptions
        \o message.protocolVersion

DecodeLogonMessage(bytes) ==
    LET username == ReadBytes(bytes, 7) IN IF ~username.ok THEN Fail ELSE
    LET password == ReadBytes(username.rest, 10) IN IF ~password.ok THEN Fail ELSE
    LET softwareName == ReadBytes(password.rest, 25) IN IF ~softwareName.ok THEN Fail ELSE
    LET expectedSequenceNumber == ReadBytes(softwareName.rest, 4) IN IF ~expectedSequenceNumber.ok THEN Fail ELSE
    LET subscriptions == ReadBytes(expectedSequenceNumber.rest, 1) IN IF ~subscriptions.ok THEN Fail ELSE
    LET protocolVersion == ReadBytes(subscriptions.rest, 6) IN IF ~protocolVersion.ok THEN Fail ELSE
    Ok([ username               |-> username.value,
         password               |-> password.value,
         softwareName           |-> softwareName.value,
         expectedSequenceNumber |-> expectedSequenceNumber.value,
         subscriptions          |-> subscriptions.value,
         protocolVersion        |-> protocolVersion.value ], protocolVersion.rest)

ZeroLogonMessage ==
    [ username               |-> [i \in 1 .. 7 |-> 0],
      password               |-> [i \in 1 .. 10 |-> 0],
      softwareName           |-> [i \in 1 .. 25 |-> 0],
      expectedSequenceNumber |-> [i \in 1 .. 4 |-> 0],
      subscriptions          |-> [i \in 1 .. 1 |-> 0],
      protocolVersion        |-> [i \in 1 .. 6 |-> 0] ]

(* Logon Message at zero, then each field in turn at the values it is checked at *)
CheckedLogonMessage ==
    { ZeroLogonMessage }
        \cup { [ZeroLogonMessage EXCEPT !.username = one] : one \in Sample(7) }
        \cup { [ZeroLogonMessage EXCEPT !.password = one] : one \in Sample(10) }
        \cup { [ZeroLogonMessage EXCEPT !.softwareName = one] : one \in Sample(25) }
        \cup { [ZeroLogonMessage EXCEPT !.expectedSequenceNumber = one] : one \in Sample(4) }
        \cup { [ZeroLogonMessage EXCEPT !.subscriptions = one] : one \in Sample(1) }
        \cup { [ZeroLogonMessage EXCEPT !.protocolVersion = one] : one \in Sample(6) }

(***************************************************************************)
(* Reject Message: 70 bytes                                                *)
(***************************************************************************)

RejectMessage ==
    [ sequenceNumber       : Sample(4),
      sessionRejectReason  : Sample(1),
      textC58              : Sample(58),
      msgRejectedReference : Sample(7) ]

EncodeRejectMessage(message) ==
    message.sequenceNumber
        \o message.sessionRejectReason
        \o message.textC58
        \o message.msgRejectedReference

DecodeRejectMessage(bytes) ==
    LET sequenceNumber == ReadBytes(bytes, 4) IN IF ~sequenceNumber.ok THEN Fail ELSE
    LET sessionRejectReason == ReadBytes(sequenceNumber.rest, 1) IN IF ~sessionRejectReason.ok THEN Fail ELSE
    LET textC58 == ReadBytes(sessionRejectReason.rest, 58) IN IF ~textC58.ok THEN Fail ELSE
    LET msgRejectedReference == ReadBytes(textC58.rest, 7) IN IF ~msgRejectedReference.ok THEN Fail ELSE
    Ok([ sequenceNumber       |-> sequenceNumber.value,
         sessionRejectReason  |-> sessionRejectReason.value,
         textC58              |-> textC58.value,
         msgRejectedReference |-> msgRejectedReference.value ], msgRejectedReference.rest)

ZeroRejectMessage ==
    [ sequenceNumber       |-> [i \in 1 .. 4 |-> 0],
      sessionRejectReason  |-> [i \in 1 .. 1 |-> 0],
      textC58              |-> [i \in 1 .. 58 |-> 0],
      msgRejectedReference |-> [i \in 1 .. 7 |-> 0] ]

(* Reject Message at zero, then each field in turn at the values it is checked at *)
CheckedRejectMessage ==
    { ZeroRejectMessage }
        \cup { [ZeroRejectMessage EXCEPT !.sequenceNumber = one] : one \in Sample(4) }
        \cup { [ZeroRejectMessage EXCEPT !.sessionRejectReason = one] : one \in Sample(1) }
        \cup { [ZeroRejectMessage EXCEPT !.textC58 = one] : one \in Sample(58) }
        \cup { [ZeroRejectMessage EXCEPT !.msgRejectedReference = one] : one \in Sample(7) }

(***************************************************************************)
(* Trading Session Status Message: 15 bytes                                *)
(***************************************************************************)

TradingSessionStatusMessage ==
    [ sequenceNumber         : Sample(4),
      tradingSessionId       : Sample(1),
      tradingSessionSubId    : Sample(1),
      tradSesStatus          : Sample(1),
      transactionDateAndTime : Sample(8) ]

EncodeTradingSessionStatusMessage(message) ==
    message.sequenceNumber
        \o message.tradingSessionId
        \o message.tradingSessionSubId
        \o message.tradSesStatus
        \o message.transactionDateAndTime

DecodeTradingSessionStatusMessage(bytes) ==
    LET sequenceNumber == ReadBytes(bytes, 4) IN IF ~sequenceNumber.ok THEN Fail ELSE
    LET tradingSessionId == ReadBytes(sequenceNumber.rest, 1) IN IF ~tradingSessionId.ok THEN Fail ELSE
    LET tradingSessionSubId == ReadBytes(tradingSessionId.rest, 1) IN IF ~tradingSessionSubId.ok THEN Fail ELSE
    LET tradSesStatus == ReadBytes(tradingSessionSubId.rest, 1) IN IF ~tradSesStatus.ok THEN Fail ELSE
    LET transactionDateAndTime == ReadBytes(tradSesStatus.rest, 8) IN IF ~transactionDateAndTime.ok THEN Fail ELSE
    Ok([ sequenceNumber         |-> sequenceNumber.value,
         tradingSessionId       |-> tradingSessionId.value,
         tradingSessionSubId    |-> tradingSessionSubId.value,
         tradSesStatus          |-> tradSesStatus.value,
         transactionDateAndTime |-> transactionDateAndTime.value ], transactionDateAndTime.rest)

ZeroTradingSessionStatusMessage ==
    [ sequenceNumber         |-> [i \in 1 .. 4 |-> 0],
      tradingSessionId       |-> [i \in 1 .. 1 |-> 0],
      tradingSessionSubId    |-> [i \in 1 .. 1 |-> 0],
      tradSesStatus          |-> [i \in 1 .. 1 |-> 0],
      transactionDateAndTime |-> [i \in 1 .. 8 |-> 0] ]

(* Trading Session Status Message at zero, then each field in turn at the values it is checked at *)
CheckedTradingSessionStatusMessage ==
    { ZeroTradingSessionStatusMessage }
        \cup { [ZeroTradingSessionStatusMessage EXCEPT !.sequenceNumber = one] : one \in Sample(4) }
        \cup { [ZeroTradingSessionStatusMessage EXCEPT !.tradingSessionId = one] : one \in Sample(1) }
        \cup { [ZeroTradingSessionStatusMessage EXCEPT !.tradingSessionSubId = one] : one \in Sample(1) }
        \cup { [ZeroTradingSessionStatusMessage EXCEPT !.tradSesStatus = one] : one \in Sample(1) }
        \cup { [ZeroTradingSessionStatusMessage EXCEPT !.transactionDateAndTime = one] : one \in Sample(8) }

(***************************************************************************)
(* News Message: 82 bytes                                                  *)
(***************************************************************************)

NewsMessage ==
    [ sequenceNumber : Sample(4),
      newsText       : Sample(78) ]

EncodeNewsMessage(message) ==
    message.sequenceNumber
        \o message.newsText

DecodeNewsMessage(bytes) ==
    LET sequenceNumber == ReadBytes(bytes, 4) IN IF ~sequenceNumber.ok THEN Fail ELSE
    LET newsText == ReadBytes(sequenceNumber.rest, 78) IN IF ~newsText.ok THEN Fail ELSE
    Ok([ sequenceNumber |-> sequenceNumber.value,
         newsText       |-> newsText.value ], newsText.rest)

ZeroNewsMessage ==
    [ sequenceNumber |-> [i \in 1 .. 4 |-> 0],
      newsText       |-> [i \in 1 .. 78 |-> 0] ]

(* News Message at zero, then each field in turn at the values it is checked at *)
CheckedNewsMessage ==
    { ZeroNewsMessage }
        \cup { [ZeroNewsMessage EXCEPT !.sequenceNumber = one] : one \in Sample(4) }
        \cup { [ZeroNewsMessage EXCEPT !.newsText = one] : one \in Sample(78) }

(***************************************************************************)
(* Security List Cancellation Report Message: 50 bytes                     *)
(***************************************************************************)

SecurityListCancellationReportMessage ==
    [ sequenceNumber  : Sample(4),
      marketId        : Sample(4),
      marketSegmentId : Sample(4),
      securityCode    : Sample(4),
      symbol          : Sample(22),
      symbolIsin      : Sample(12) ]

EncodeSecurityListCancellationReportMessage(message) ==
    message.sequenceNumber
        \o message.marketId
        \o message.marketSegmentId
        \o message.securityCode
        \o message.symbol
        \o message.symbolIsin

DecodeSecurityListCancellationReportMessage(bytes) ==
    LET sequenceNumber == ReadBytes(bytes, 4) IN IF ~sequenceNumber.ok THEN Fail ELSE
    LET marketId == ReadBytes(sequenceNumber.rest, 4) IN IF ~marketId.ok THEN Fail ELSE
    LET marketSegmentId == ReadBytes(marketId.rest, 4) IN IF ~marketSegmentId.ok THEN Fail ELSE
    LET securityCode == ReadBytes(marketSegmentId.rest, 4) IN IF ~securityCode.ok THEN Fail ELSE
    LET symbol == ReadBytes(securityCode.rest, 22) IN IF ~symbol.ok THEN Fail ELSE
    LET symbolIsin == ReadBytes(symbol.rest, 12) IN IF ~symbolIsin.ok THEN Fail ELSE
    Ok([ sequenceNumber  |-> sequenceNumber.value,
         marketId        |-> marketId.value,
         marketSegmentId |-> marketSegmentId.value,
         securityCode    |-> securityCode.value,
         symbol          |-> symbol.value,
         symbolIsin      |-> symbolIsin.value ], symbolIsin.rest)

ZeroSecurityListCancellationReportMessage ==
    [ sequenceNumber  |-> [i \in 1 .. 4 |-> 0],
      marketId        |-> [i \in 1 .. 4 |-> 0],
      marketSegmentId |-> [i \in 1 .. 4 |-> 0],
      securityCode    |-> [i \in 1 .. 4 |-> 0],
      symbol          |-> [i \in 1 .. 22 |-> 0],
      symbolIsin      |-> [i \in 1 .. 12 |-> 0] ]

(* Security List Cancellation Report Message at zero, then each field in turn at the values it is checked at *)
CheckedSecurityListCancellationReportMessage ==
    { ZeroSecurityListCancellationReportMessage }
        \cup { [ZeroSecurityListCancellationReportMessage EXCEPT !.sequenceNumber = one] : one \in Sample(4) }
        \cup { [ZeroSecurityListCancellationReportMessage EXCEPT !.marketId = one] : one \in Sample(4) }
        \cup { [ZeroSecurityListCancellationReportMessage EXCEPT !.marketSegmentId = one] : one \in Sample(4) }
        \cup { [ZeroSecurityListCancellationReportMessage EXCEPT !.securityCode = one] : one \in Sample(4) }
        \cup { [ZeroSecurityListCancellationReportMessage EXCEPT !.symbol = one] : one \in Sample(22) }
        \cup { [ZeroSecurityListCancellationReportMessage EXCEPT !.symbolIsin = one] : one \in Sample(12) }

(***************************************************************************)
(* Statistics Repeating Group: 9 bytes                                     *)
(***************************************************************************)

StatisticsRepeatingGroup ==
    [ dataCode  : Sample(1),
      dataValue : Sample(8) ]

EncodeStatisticsRepeatingGroup(message) ==
    message.dataCode
        \o message.dataValue

DecodeStatisticsRepeatingGroup(bytes) ==
    LET dataCode == ReadBytes(bytes, 1) IN IF ~dataCode.ok THEN Fail ELSE
    LET dataValue == ReadBytes(dataCode.rest, 8) IN IF ~dataValue.ok THEN Fail ELSE
    Ok([ dataCode  |-> dataCode.value,
         dataValue |-> dataValue.value ], dataValue.rest)

ZeroStatisticsRepeatingGroup ==
    [ dataCode  |-> [i \in 1 .. 1 |-> 0],
      dataValue |-> [i \in 1 .. 8 |-> 0] ]

(* Statistics Repeating Group at zero, then each field in turn at the values it is checked at *)
CheckedStatisticsRepeatingGroup ==
    { ZeroStatisticsRepeatingGroup }
        \cup { [ZeroStatisticsRepeatingGroup EXCEPT !.dataCode = one] : one \in Sample(1) }
        \cup { [ZeroStatisticsRepeatingGroup EXCEPT !.dataValue = one] : one \in Sample(8) }

(* A run of Statistics Repeating Group, written one after another *)
RECURSIVE EncodeStatisticsRepeatingGroupList(_)
EncodeStatisticsRepeatingGroupList(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeStatisticsRepeatingGroup(Head(messages)) \o EncodeStatisticsRepeatingGroupList(Tail(messages))

(* As many Statistics Repeating Group as the field that counts them says *)
RECURSIVE ReadStatisticsRepeatingGroupList(_, _)
ReadStatisticsRepeatingGroupList(bytes, count) ==
    IF count = 0
    THEN Ok(<< >>, bytes)
    ELSE LET one == DecodeStatisticsRepeatingGroup(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadStatisticsRepeatingGroupList(one.rest, count - 1)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Statistics Repeating Group of each kind, for the lists that carry them *)
OneStatisticsRepeatingGroup == { ZeroStatisticsRepeatingGroup }

(***************************************************************************)
(* Statistics Message                                                      *)
(***************************************************************************)

StatisticsMessage ==
    [ sequenceNumber           : Sample(4),
      securityCode             : Sample(4),
      transactionDateAndTime   : Sample(8),
      statisticsRepeatingGroup : SampleLists(OneStatisticsRepeatingGroup) ]

EncodeStatisticsMessage(message) ==
    message.sequenceNumber
        \o message.securityCode
        \o message.transactionDateAndTime
        \o EncodeUIntBE(Len(message.statisticsRepeatingGroup), 1)
        \o EncodeStatisticsRepeatingGroupList(message.statisticsRepeatingGroup)

DecodeStatisticsMessage(bytes) ==
    LET sequenceNumber == ReadBytes(bytes, 4) IN IF ~sequenceNumber.ok THEN Fail ELSE
    LET securityCode == ReadBytes(sequenceNumber.rest, 4) IN IF ~securityCode.ok THEN Fail ELSE
    LET transactionDateAndTime == ReadBytes(securityCode.rest, 8) IN IF ~transactionDateAndTime.ok THEN Fail ELSE
    LET dataCount == ReadUIntBE(transactionDateAndTime.rest, 1) IN IF ~dataCount.ok THEN Fail ELSE
    LET statisticsRepeatingGroup == ReadStatisticsRepeatingGroupList(dataCount.rest, dataCount.value) IN IF ~statisticsRepeatingGroup.ok THEN Fail ELSE
    Ok([ sequenceNumber           |-> sequenceNumber.value,
         securityCode             |-> securityCode.value,
         transactionDateAndTime   |-> transactionDateAndTime.value,
         statisticsRepeatingGroup |-> statisticsRepeatingGroup.value ], statisticsRepeatingGroup.rest)

ZeroStatisticsMessage ==
    [ sequenceNumber           |-> [i \in 1 .. 4 |-> 0],
      securityCode             |-> [i \in 1 .. 4 |-> 0],
      transactionDateAndTime   |-> [i \in 1 .. 8 |-> 0],
      statisticsRepeatingGroup |-> << >> ]

(* Statistics Message at zero, then each field in turn at the values it is checked at *)
CheckedStatisticsMessage ==
    { ZeroStatisticsMessage }
        \cup { [ZeroStatisticsMessage EXCEPT !.sequenceNumber = one] : one \in Sample(4) }
        \cup { [ZeroStatisticsMessage EXCEPT !.securityCode = one] : one \in Sample(4) }
        \cup { [ZeroStatisticsMessage EXCEPT !.transactionDateAndTime = one] : one \in Sample(8) }
        \cup { [ZeroStatisticsMessage EXCEPT !.statisticsRepeatingGroup = one] : one \in SampleLists(OneStatisticsRepeatingGroup) }

(***************************************************************************)
(* Security List Message: 713 bytes                                        *)
(***************************************************************************)

SecurityListMessage ==
    [ sequenceNumber                  : Sample(4),
      marketId                        : Sample(4),
      marketSegmentId                 : Sample(4),
      securityCode                    : Sample(4),
      symbol                          : Sample(22),
      symbolIsin                      : Sample(12),
      fisn                            : Sample(35),
      issuerLei                       : Sample(20),
      securityGroup                   : Sample(2),
      familyCode                      : Sample(5),
      cfiCode                         : Sample(6),
      securityType                    : Sample(2),
      maturityDate                    : Sample(4),
      issueDate                       : Sample(4),
      contractMultiplier              : Sample(8),
      liSpre                          : Sample(8),
      sstIpre                         : Sample(8),
      liSpost                         : Sample(8),
      sstIpost                        : Sample(8),
      liquidInstrument                : Sample(1),
      admissionRequestedByIssuer      : Sample(1),
      minTradeVol                     : Sample(4),
      roundLot                        : Sample(4),
      currency                        : Sample(3),
      modalityMaskB4                  : Sample(4),
      securityDescription             : Sample(80),
      tradingObligation               : Sample(1),
      secDescription                  : Sample(20),
      underlyingAsset                 : Sample(22),
      securitySubType                 : Sample(12),
      maturityMonthYear               : Sample(8),
      strikePrice                     : Sample(8),
      strikeValue                     : Sample(8),
      optAttribute                    : Sample(1),
      minPriceIncrement               : Sample(8),
      unitOfMeasure                   : Sample(20),
      settlMethod                     : Sample(1),
      exerciseStyle                   : Sample(1),
      putOrCall                       : Sample(1),
      flexibleIndicator               : Sample(1),
      lastTradingDay                  : Sample(4),
      numberOfDecimals                : Sample(1),
      orderNumberOfDecimals           : Sample(1),
      adjustmentsRule                 : Sample(1),
      maximumOrderSize                : Sample(8),
      selfMatchPrevention             : Sample(1),
      commodityDerivativeIndicator    : Sample(1),
      stockWhenUnderlyingIsDividend   : Sample(22),
      baseProduct                     : Sample(4),
      subProduct                      : Sample(4),
      furtherSubProduct               : Sample(4),
      baseCurrency                    : Sample(3),
      quotedCurrency                  : Sample(3),
      maturityMonthYearIncrementUnits : Sample(1),
      startMaturityMonthYear          : Sample(8),
      endMaturityMonthYear            : Sample(8),
      maturityMonthYearIncrement      : Sample(1),
      underlyingSymbol                : Sample(22),
      underlyingIsin                  : Sample(12),
      underlyingCurrency              : Sample(3),
      underlyingSecurityIssuerLei     : Sample(20),
      xRollingClosingType             : Sample(1),
      xRollingReferenceBuyerRate      : Sample(1),
      xRollingBuyerMarkup             : Sample(8),
      xRollingReferenceSellerRate     : Sample(1),
      xRollingSellerMarkup            : Sample(8),
      xRollingDividendPercentage      : Sample(8),
      xRollingDividendPayDateDiff     : Sample(2),
      legSymbol1                      : Sample(22),
      legRatioQty1                    : Sample(4),
      legSide1                        : Sample(1),
      legPrice1                       : Sample(8),
      legSymbol2                      : Sample(22),
      legRatioQty2                    : Sample(4),
      legSide2                        : Sample(1),
      legPrice2                       : Sample(8),
      legSymbol3                      : Sample(22),
      legRatioQty3                    : Sample(4),
      legSide3                        : Sample(1),
      legPrice3                       : Sample(8),
      legSymbol4                      : Sample(22),
      legRatioQty4                    : Sample(4),
      legSide4                        : Sample(1),
      legPrice4                       : Sample(8),
      legSymbol5                      : Sample(22),
      legRatioQty5                    : Sample(4),
      legSide5                        : Sample(1),
      legPrice5                       : Sample(8) ]

EncodeSecurityListMessage(message) ==
    message.sequenceNumber
        \o message.marketId
        \o message.marketSegmentId
        \o message.securityCode
        \o message.symbol
        \o message.symbolIsin
        \o message.fisn
        \o message.issuerLei
        \o message.securityGroup
        \o message.familyCode
        \o message.cfiCode
        \o message.securityType
        \o message.maturityDate
        \o message.issueDate
        \o message.contractMultiplier
        \o message.liSpre
        \o message.sstIpre
        \o message.liSpost
        \o message.sstIpost
        \o message.liquidInstrument
        \o message.admissionRequestedByIssuer
        \o message.minTradeVol
        \o message.roundLot
        \o message.currency
        \o message.modalityMaskB4
        \o message.securityDescription
        \o message.tradingObligation
        \o message.secDescription
        \o message.underlyingAsset
        \o message.securitySubType
        \o message.maturityMonthYear
        \o message.strikePrice
        \o message.strikeValue
        \o message.optAttribute
        \o message.minPriceIncrement
        \o message.unitOfMeasure
        \o message.settlMethod
        \o message.exerciseStyle
        \o message.putOrCall
        \o message.flexibleIndicator
        \o message.lastTradingDay
        \o message.numberOfDecimals
        \o message.orderNumberOfDecimals
        \o message.adjustmentsRule
        \o message.maximumOrderSize
        \o message.selfMatchPrevention
        \o message.commodityDerivativeIndicator
        \o message.stockWhenUnderlyingIsDividend
        \o message.baseProduct
        \o message.subProduct
        \o message.furtherSubProduct
        \o message.baseCurrency
        \o message.quotedCurrency
        \o message.maturityMonthYearIncrementUnits
        \o message.startMaturityMonthYear
        \o message.endMaturityMonthYear
        \o message.maturityMonthYearIncrement
        \o message.underlyingSymbol
        \o message.underlyingIsin
        \o message.underlyingCurrency
        \o message.underlyingSecurityIssuerLei
        \o message.xRollingClosingType
        \o message.xRollingReferenceBuyerRate
        \o message.xRollingBuyerMarkup
        \o message.xRollingReferenceSellerRate
        \o message.xRollingSellerMarkup
        \o message.xRollingDividendPercentage
        \o message.xRollingDividendPayDateDiff
        \o message.legSymbol1
        \o message.legRatioQty1
        \o message.legSide1
        \o message.legPrice1
        \o message.legSymbol2
        \o message.legRatioQty2
        \o message.legSide2
        \o message.legPrice2
        \o message.legSymbol3
        \o message.legRatioQty3
        \o message.legSide3
        \o message.legPrice3
        \o message.legSymbol4
        \o message.legRatioQty4
        \o message.legSide4
        \o message.legPrice4
        \o message.legSymbol5
        \o message.legRatioQty5
        \o message.legSide5
        \o message.legPrice5

DecodeSecurityListMessage(bytes) ==
    LET sequenceNumber == ReadBytes(bytes, 4) IN IF ~sequenceNumber.ok THEN Fail ELSE
    LET marketId == ReadBytes(sequenceNumber.rest, 4) IN IF ~marketId.ok THEN Fail ELSE
    LET marketSegmentId == ReadBytes(marketId.rest, 4) IN IF ~marketSegmentId.ok THEN Fail ELSE
    LET securityCode == ReadBytes(marketSegmentId.rest, 4) IN IF ~securityCode.ok THEN Fail ELSE
    LET symbol == ReadBytes(securityCode.rest, 22) IN IF ~symbol.ok THEN Fail ELSE
    LET symbolIsin == ReadBytes(symbol.rest, 12) IN IF ~symbolIsin.ok THEN Fail ELSE
    LET fisn == ReadBytes(symbolIsin.rest, 35) IN IF ~fisn.ok THEN Fail ELSE
    LET issuerLei == ReadBytes(fisn.rest, 20) IN IF ~issuerLei.ok THEN Fail ELSE
    LET securityGroup == ReadBytes(issuerLei.rest, 2) IN IF ~securityGroup.ok THEN Fail ELSE
    LET familyCode == ReadBytes(securityGroup.rest, 5) IN IF ~familyCode.ok THEN Fail ELSE
    LET cfiCode == ReadBytes(familyCode.rest, 6) IN IF ~cfiCode.ok THEN Fail ELSE
    LET securityType == ReadBytes(cfiCode.rest, 2) IN IF ~securityType.ok THEN Fail ELSE
    LET maturityDate == ReadBytes(securityType.rest, 4) IN IF ~maturityDate.ok THEN Fail ELSE
    LET issueDate == ReadBytes(maturityDate.rest, 4) IN IF ~issueDate.ok THEN Fail ELSE
    LET contractMultiplier == ReadBytes(issueDate.rest, 8) IN IF ~contractMultiplier.ok THEN Fail ELSE
    LET liSpre == ReadBytes(contractMultiplier.rest, 8) IN IF ~liSpre.ok THEN Fail ELSE
    LET sstIpre == ReadBytes(liSpre.rest, 8) IN IF ~sstIpre.ok THEN Fail ELSE
    LET liSpost == ReadBytes(sstIpre.rest, 8) IN IF ~liSpost.ok THEN Fail ELSE
    LET sstIpost == ReadBytes(liSpost.rest, 8) IN IF ~sstIpost.ok THEN Fail ELSE
    LET liquidInstrument == ReadBytes(sstIpost.rest, 1) IN IF ~liquidInstrument.ok THEN Fail ELSE
    LET admissionRequestedByIssuer == ReadBytes(liquidInstrument.rest, 1) IN IF ~admissionRequestedByIssuer.ok THEN Fail ELSE
    LET minTradeVol == ReadBytes(admissionRequestedByIssuer.rest, 4) IN IF ~minTradeVol.ok THEN Fail ELSE
    LET roundLot == ReadBytes(minTradeVol.rest, 4) IN IF ~roundLot.ok THEN Fail ELSE
    LET currency == ReadBytes(roundLot.rest, 3) IN IF ~currency.ok THEN Fail ELSE
    LET modalityMaskB4 == ReadBytes(currency.rest, 4) IN IF ~modalityMaskB4.ok THEN Fail ELSE
    LET securityDescription == ReadBytes(modalityMaskB4.rest, 80) IN IF ~securityDescription.ok THEN Fail ELSE
    LET tradingObligation == ReadBytes(securityDescription.rest, 1) IN IF ~tradingObligation.ok THEN Fail ELSE
    LET secDescription == ReadBytes(tradingObligation.rest, 20) IN IF ~secDescription.ok THEN Fail ELSE
    LET underlyingAsset == ReadBytes(secDescription.rest, 22) IN IF ~underlyingAsset.ok THEN Fail ELSE
    LET securitySubType == ReadBytes(underlyingAsset.rest, 12) IN IF ~securitySubType.ok THEN Fail ELSE
    LET maturityMonthYear == ReadBytes(securitySubType.rest, 8) IN IF ~maturityMonthYear.ok THEN Fail ELSE
    LET strikePrice == ReadBytes(maturityMonthYear.rest, 8) IN IF ~strikePrice.ok THEN Fail ELSE
    LET strikeValue == ReadBytes(strikePrice.rest, 8) IN IF ~strikeValue.ok THEN Fail ELSE
    LET optAttribute == ReadBytes(strikeValue.rest, 1) IN IF ~optAttribute.ok THEN Fail ELSE
    LET minPriceIncrement == ReadBytes(optAttribute.rest, 8) IN IF ~minPriceIncrement.ok THEN Fail ELSE
    LET unitOfMeasure == ReadBytes(minPriceIncrement.rest, 20) IN IF ~unitOfMeasure.ok THEN Fail ELSE
    LET settlMethod == ReadBytes(unitOfMeasure.rest, 1) IN IF ~settlMethod.ok THEN Fail ELSE
    LET exerciseStyle == ReadBytes(settlMethod.rest, 1) IN IF ~exerciseStyle.ok THEN Fail ELSE
    LET putOrCall == ReadBytes(exerciseStyle.rest, 1) IN IF ~putOrCall.ok THEN Fail ELSE
    LET flexibleIndicator == ReadBytes(putOrCall.rest, 1) IN IF ~flexibleIndicator.ok THEN Fail ELSE
    LET lastTradingDay == ReadBytes(flexibleIndicator.rest, 4) IN IF ~lastTradingDay.ok THEN Fail ELSE
    LET numberOfDecimals == ReadBytes(lastTradingDay.rest, 1) IN IF ~numberOfDecimals.ok THEN Fail ELSE
    LET orderNumberOfDecimals == ReadBytes(numberOfDecimals.rest, 1) IN IF ~orderNumberOfDecimals.ok THEN Fail ELSE
    LET adjustmentsRule == ReadBytes(orderNumberOfDecimals.rest, 1) IN IF ~adjustmentsRule.ok THEN Fail ELSE
    LET maximumOrderSize == ReadBytes(adjustmentsRule.rest, 8) IN IF ~maximumOrderSize.ok THEN Fail ELSE
    LET selfMatchPrevention == ReadBytes(maximumOrderSize.rest, 1) IN IF ~selfMatchPrevention.ok THEN Fail ELSE
    LET commodityDerivativeIndicator == ReadBytes(selfMatchPrevention.rest, 1) IN IF ~commodityDerivativeIndicator.ok THEN Fail ELSE
    LET stockWhenUnderlyingIsDividend == ReadBytes(commodityDerivativeIndicator.rest, 22) IN IF ~stockWhenUnderlyingIsDividend.ok THEN Fail ELSE
    LET baseProduct == ReadBytes(stockWhenUnderlyingIsDividend.rest, 4) IN IF ~baseProduct.ok THEN Fail ELSE
    LET subProduct == ReadBytes(baseProduct.rest, 4) IN IF ~subProduct.ok THEN Fail ELSE
    LET furtherSubProduct == ReadBytes(subProduct.rest, 4) IN IF ~furtherSubProduct.ok THEN Fail ELSE
    LET baseCurrency == ReadBytes(furtherSubProduct.rest, 3) IN IF ~baseCurrency.ok THEN Fail ELSE
    LET quotedCurrency == ReadBytes(baseCurrency.rest, 3) IN IF ~quotedCurrency.ok THEN Fail ELSE
    LET maturityMonthYearIncrementUnits == ReadBytes(quotedCurrency.rest, 1) IN IF ~maturityMonthYearIncrementUnits.ok THEN Fail ELSE
    LET startMaturityMonthYear == ReadBytes(maturityMonthYearIncrementUnits.rest, 8) IN IF ~startMaturityMonthYear.ok THEN Fail ELSE
    LET endMaturityMonthYear == ReadBytes(startMaturityMonthYear.rest, 8) IN IF ~endMaturityMonthYear.ok THEN Fail ELSE
    LET maturityMonthYearIncrement == ReadBytes(endMaturityMonthYear.rest, 1) IN IF ~maturityMonthYearIncrement.ok THEN Fail ELSE
    LET underlyingSymbol == ReadBytes(maturityMonthYearIncrement.rest, 22) IN IF ~underlyingSymbol.ok THEN Fail ELSE
    LET underlyingIsin == ReadBytes(underlyingSymbol.rest, 12) IN IF ~underlyingIsin.ok THEN Fail ELSE
    LET underlyingCurrency == ReadBytes(underlyingIsin.rest, 3) IN IF ~underlyingCurrency.ok THEN Fail ELSE
    LET underlyingSecurityIssuerLei == ReadBytes(underlyingCurrency.rest, 20) IN IF ~underlyingSecurityIssuerLei.ok THEN Fail ELSE
    LET xRollingClosingType == ReadBytes(underlyingSecurityIssuerLei.rest, 1) IN IF ~xRollingClosingType.ok THEN Fail ELSE
    LET xRollingReferenceBuyerRate == ReadBytes(xRollingClosingType.rest, 1) IN IF ~xRollingReferenceBuyerRate.ok THEN Fail ELSE
    LET xRollingBuyerMarkup == ReadBytes(xRollingReferenceBuyerRate.rest, 8) IN IF ~xRollingBuyerMarkup.ok THEN Fail ELSE
    LET xRollingReferenceSellerRate == ReadBytes(xRollingBuyerMarkup.rest, 1) IN IF ~xRollingReferenceSellerRate.ok THEN Fail ELSE
    LET xRollingSellerMarkup == ReadBytes(xRollingReferenceSellerRate.rest, 8) IN IF ~xRollingSellerMarkup.ok THEN Fail ELSE
    LET xRollingDividendPercentage == ReadBytes(xRollingSellerMarkup.rest, 8) IN IF ~xRollingDividendPercentage.ok THEN Fail ELSE
    LET xRollingDividendPayDateDiff == ReadBytes(xRollingDividendPercentage.rest, 2) IN IF ~xRollingDividendPayDateDiff.ok THEN Fail ELSE
    LET legSymbol1 == ReadBytes(xRollingDividendPayDateDiff.rest, 22) IN IF ~legSymbol1.ok THEN Fail ELSE
    LET legRatioQty1 == ReadBytes(legSymbol1.rest, 4) IN IF ~legRatioQty1.ok THEN Fail ELSE
    LET legSide1 == ReadBytes(legRatioQty1.rest, 1) IN IF ~legSide1.ok THEN Fail ELSE
    LET legPrice1 == ReadBytes(legSide1.rest, 8) IN IF ~legPrice1.ok THEN Fail ELSE
    LET legSymbol2 == ReadBytes(legPrice1.rest, 22) IN IF ~legSymbol2.ok THEN Fail ELSE
    LET legRatioQty2 == ReadBytes(legSymbol2.rest, 4) IN IF ~legRatioQty2.ok THEN Fail ELSE
    LET legSide2 == ReadBytes(legRatioQty2.rest, 1) IN IF ~legSide2.ok THEN Fail ELSE
    LET legPrice2 == ReadBytes(legSide2.rest, 8) IN IF ~legPrice2.ok THEN Fail ELSE
    LET legSymbol3 == ReadBytes(legPrice2.rest, 22) IN IF ~legSymbol3.ok THEN Fail ELSE
    LET legRatioQty3 == ReadBytes(legSymbol3.rest, 4) IN IF ~legRatioQty3.ok THEN Fail ELSE
    LET legSide3 == ReadBytes(legRatioQty3.rest, 1) IN IF ~legSide3.ok THEN Fail ELSE
    LET legPrice3 == ReadBytes(legSide3.rest, 8) IN IF ~legPrice3.ok THEN Fail ELSE
    LET legSymbol4 == ReadBytes(legPrice3.rest, 22) IN IF ~legSymbol4.ok THEN Fail ELSE
    LET legRatioQty4 == ReadBytes(legSymbol4.rest, 4) IN IF ~legRatioQty4.ok THEN Fail ELSE
    LET legSide4 == ReadBytes(legRatioQty4.rest, 1) IN IF ~legSide4.ok THEN Fail ELSE
    LET legPrice4 == ReadBytes(legSide4.rest, 8) IN IF ~legPrice4.ok THEN Fail ELSE
    LET legSymbol5 == ReadBytes(legPrice4.rest, 22) IN IF ~legSymbol5.ok THEN Fail ELSE
    LET legRatioQty5 == ReadBytes(legSymbol5.rest, 4) IN IF ~legRatioQty5.ok THEN Fail ELSE
    LET legSide5 == ReadBytes(legRatioQty5.rest, 1) IN IF ~legSide5.ok THEN Fail ELSE
    LET legPrice5 == ReadBytes(legSide5.rest, 8) IN IF ~legPrice5.ok THEN Fail ELSE
    Ok([ sequenceNumber                  |-> sequenceNumber.value,
         marketId                        |-> marketId.value,
         marketSegmentId                 |-> marketSegmentId.value,
         securityCode                    |-> securityCode.value,
         symbol                          |-> symbol.value,
         symbolIsin                      |-> symbolIsin.value,
         fisn                            |-> fisn.value,
         issuerLei                       |-> issuerLei.value,
         securityGroup                   |-> securityGroup.value,
         familyCode                      |-> familyCode.value,
         cfiCode                         |-> cfiCode.value,
         securityType                    |-> securityType.value,
         maturityDate                    |-> maturityDate.value,
         issueDate                       |-> issueDate.value,
         contractMultiplier              |-> contractMultiplier.value,
         liSpre                          |-> liSpre.value,
         sstIpre                         |-> sstIpre.value,
         liSpost                         |-> liSpost.value,
         sstIpost                        |-> sstIpost.value,
         liquidInstrument                |-> liquidInstrument.value,
         admissionRequestedByIssuer      |-> admissionRequestedByIssuer.value,
         minTradeVol                     |-> minTradeVol.value,
         roundLot                        |-> roundLot.value,
         currency                        |-> currency.value,
         modalityMaskB4                  |-> modalityMaskB4.value,
         securityDescription             |-> securityDescription.value,
         tradingObligation               |-> tradingObligation.value,
         secDescription                  |-> secDescription.value,
         underlyingAsset                 |-> underlyingAsset.value,
         securitySubType                 |-> securitySubType.value,
         maturityMonthYear               |-> maturityMonthYear.value,
         strikePrice                     |-> strikePrice.value,
         strikeValue                     |-> strikeValue.value,
         optAttribute                    |-> optAttribute.value,
         minPriceIncrement               |-> minPriceIncrement.value,
         unitOfMeasure                   |-> unitOfMeasure.value,
         settlMethod                     |-> settlMethod.value,
         exerciseStyle                   |-> exerciseStyle.value,
         putOrCall                       |-> putOrCall.value,
         flexibleIndicator               |-> flexibleIndicator.value,
         lastTradingDay                  |-> lastTradingDay.value,
         numberOfDecimals                |-> numberOfDecimals.value,
         orderNumberOfDecimals           |-> orderNumberOfDecimals.value,
         adjustmentsRule                 |-> adjustmentsRule.value,
         maximumOrderSize                |-> maximumOrderSize.value,
         selfMatchPrevention             |-> selfMatchPrevention.value,
         commodityDerivativeIndicator    |-> commodityDerivativeIndicator.value,
         stockWhenUnderlyingIsDividend   |-> stockWhenUnderlyingIsDividend.value,
         baseProduct                     |-> baseProduct.value,
         subProduct                      |-> subProduct.value,
         furtherSubProduct               |-> furtherSubProduct.value,
         baseCurrency                    |-> baseCurrency.value,
         quotedCurrency                  |-> quotedCurrency.value,
         maturityMonthYearIncrementUnits |-> maturityMonthYearIncrementUnits.value,
         startMaturityMonthYear          |-> startMaturityMonthYear.value,
         endMaturityMonthYear            |-> endMaturityMonthYear.value,
         maturityMonthYearIncrement      |-> maturityMonthYearIncrement.value,
         underlyingSymbol                |-> underlyingSymbol.value,
         underlyingIsin                  |-> underlyingIsin.value,
         underlyingCurrency              |-> underlyingCurrency.value,
         underlyingSecurityIssuerLei     |-> underlyingSecurityIssuerLei.value,
         xRollingClosingType             |-> xRollingClosingType.value,
         xRollingReferenceBuyerRate      |-> xRollingReferenceBuyerRate.value,
         xRollingBuyerMarkup             |-> xRollingBuyerMarkup.value,
         xRollingReferenceSellerRate     |-> xRollingReferenceSellerRate.value,
         xRollingSellerMarkup            |-> xRollingSellerMarkup.value,
         xRollingDividendPercentage      |-> xRollingDividendPercentage.value,
         xRollingDividendPayDateDiff     |-> xRollingDividendPayDateDiff.value,
         legSymbol1                      |-> legSymbol1.value,
         legRatioQty1                    |-> legRatioQty1.value,
         legSide1                        |-> legSide1.value,
         legPrice1                       |-> legPrice1.value,
         legSymbol2                      |-> legSymbol2.value,
         legRatioQty2                    |-> legRatioQty2.value,
         legSide2                        |-> legSide2.value,
         legPrice2                       |-> legPrice2.value,
         legSymbol3                      |-> legSymbol3.value,
         legRatioQty3                    |-> legRatioQty3.value,
         legSide3                        |-> legSide3.value,
         legPrice3                       |-> legPrice3.value,
         legSymbol4                      |-> legSymbol4.value,
         legRatioQty4                    |-> legRatioQty4.value,
         legSide4                        |-> legSide4.value,
         legPrice4                       |-> legPrice4.value,
         legSymbol5                      |-> legSymbol5.value,
         legRatioQty5                    |-> legRatioQty5.value,
         legSide5                        |-> legSide5.value,
         legPrice5                       |-> legPrice5.value ], legPrice5.rest)

ZeroSecurityListMessage ==
    [ sequenceNumber                  |-> [i \in 1 .. 4 |-> 0],
      marketId                        |-> [i \in 1 .. 4 |-> 0],
      marketSegmentId                 |-> [i \in 1 .. 4 |-> 0],
      securityCode                    |-> [i \in 1 .. 4 |-> 0],
      symbol                          |-> [i \in 1 .. 22 |-> 0],
      symbolIsin                      |-> [i \in 1 .. 12 |-> 0],
      fisn                            |-> [i \in 1 .. 35 |-> 0],
      issuerLei                       |-> [i \in 1 .. 20 |-> 0],
      securityGroup                   |-> [i \in 1 .. 2 |-> 0],
      familyCode                      |-> [i \in 1 .. 5 |-> 0],
      cfiCode                         |-> [i \in 1 .. 6 |-> 0],
      securityType                    |-> [i \in 1 .. 2 |-> 0],
      maturityDate                    |-> [i \in 1 .. 4 |-> 0],
      issueDate                       |-> [i \in 1 .. 4 |-> 0],
      contractMultiplier              |-> [i \in 1 .. 8 |-> 0],
      liSpre                          |-> [i \in 1 .. 8 |-> 0],
      sstIpre                         |-> [i \in 1 .. 8 |-> 0],
      liSpost                         |-> [i \in 1 .. 8 |-> 0],
      sstIpost                        |-> [i \in 1 .. 8 |-> 0],
      liquidInstrument                |-> [i \in 1 .. 1 |-> 0],
      admissionRequestedByIssuer      |-> [i \in 1 .. 1 |-> 0],
      minTradeVol                     |-> [i \in 1 .. 4 |-> 0],
      roundLot                        |-> [i \in 1 .. 4 |-> 0],
      currency                        |-> [i \in 1 .. 3 |-> 0],
      modalityMaskB4                  |-> [i \in 1 .. 4 |-> 0],
      securityDescription             |-> [i \in 1 .. 80 |-> 0],
      tradingObligation               |-> [i \in 1 .. 1 |-> 0],
      secDescription                  |-> [i \in 1 .. 20 |-> 0],
      underlyingAsset                 |-> [i \in 1 .. 22 |-> 0],
      securitySubType                 |-> [i \in 1 .. 12 |-> 0],
      maturityMonthYear               |-> [i \in 1 .. 8 |-> 0],
      strikePrice                     |-> [i \in 1 .. 8 |-> 0],
      strikeValue                     |-> [i \in 1 .. 8 |-> 0],
      optAttribute                    |-> [i \in 1 .. 1 |-> 0],
      minPriceIncrement               |-> [i \in 1 .. 8 |-> 0],
      unitOfMeasure                   |-> [i \in 1 .. 20 |-> 0],
      settlMethod                     |-> [i \in 1 .. 1 |-> 0],
      exerciseStyle                   |-> [i \in 1 .. 1 |-> 0],
      putOrCall                       |-> [i \in 1 .. 1 |-> 0],
      flexibleIndicator               |-> [i \in 1 .. 1 |-> 0],
      lastTradingDay                  |-> [i \in 1 .. 4 |-> 0],
      numberOfDecimals                |-> [i \in 1 .. 1 |-> 0],
      orderNumberOfDecimals           |-> [i \in 1 .. 1 |-> 0],
      adjustmentsRule                 |-> [i \in 1 .. 1 |-> 0],
      maximumOrderSize                |-> [i \in 1 .. 8 |-> 0],
      selfMatchPrevention             |-> [i \in 1 .. 1 |-> 0],
      commodityDerivativeIndicator    |-> [i \in 1 .. 1 |-> 0],
      stockWhenUnderlyingIsDividend   |-> [i \in 1 .. 22 |-> 0],
      baseProduct                     |-> [i \in 1 .. 4 |-> 0],
      subProduct                      |-> [i \in 1 .. 4 |-> 0],
      furtherSubProduct               |-> [i \in 1 .. 4 |-> 0],
      baseCurrency                    |-> [i \in 1 .. 3 |-> 0],
      quotedCurrency                  |-> [i \in 1 .. 3 |-> 0],
      maturityMonthYearIncrementUnits |-> [i \in 1 .. 1 |-> 0],
      startMaturityMonthYear          |-> [i \in 1 .. 8 |-> 0],
      endMaturityMonthYear            |-> [i \in 1 .. 8 |-> 0],
      maturityMonthYearIncrement      |-> [i \in 1 .. 1 |-> 0],
      underlyingSymbol                |-> [i \in 1 .. 22 |-> 0],
      underlyingIsin                  |-> [i \in 1 .. 12 |-> 0],
      underlyingCurrency              |-> [i \in 1 .. 3 |-> 0],
      underlyingSecurityIssuerLei     |-> [i \in 1 .. 20 |-> 0],
      xRollingClosingType             |-> [i \in 1 .. 1 |-> 0],
      xRollingReferenceBuyerRate      |-> [i \in 1 .. 1 |-> 0],
      xRollingBuyerMarkup             |-> [i \in 1 .. 8 |-> 0],
      xRollingReferenceSellerRate     |-> [i \in 1 .. 1 |-> 0],
      xRollingSellerMarkup            |-> [i \in 1 .. 8 |-> 0],
      xRollingDividendPercentage      |-> [i \in 1 .. 8 |-> 0],
      xRollingDividendPayDateDiff     |-> [i \in 1 .. 2 |-> 0],
      legSymbol1                      |-> [i \in 1 .. 22 |-> 0],
      legRatioQty1                    |-> [i \in 1 .. 4 |-> 0],
      legSide1                        |-> [i \in 1 .. 1 |-> 0],
      legPrice1                       |-> [i \in 1 .. 8 |-> 0],
      legSymbol2                      |-> [i \in 1 .. 22 |-> 0],
      legRatioQty2                    |-> [i \in 1 .. 4 |-> 0],
      legSide2                        |-> [i \in 1 .. 1 |-> 0],
      legPrice2                       |-> [i \in 1 .. 8 |-> 0],
      legSymbol3                      |-> [i \in 1 .. 22 |-> 0],
      legRatioQty3                    |-> [i \in 1 .. 4 |-> 0],
      legSide3                        |-> [i \in 1 .. 1 |-> 0],
      legPrice3                       |-> [i \in 1 .. 8 |-> 0],
      legSymbol4                      |-> [i \in 1 .. 22 |-> 0],
      legRatioQty4                    |-> [i \in 1 .. 4 |-> 0],
      legSide4                        |-> [i \in 1 .. 1 |-> 0],
      legPrice4                       |-> [i \in 1 .. 8 |-> 0],
      legSymbol5                      |-> [i \in 1 .. 22 |-> 0],
      legRatioQty5                    |-> [i \in 1 .. 4 |-> 0],
      legSide5                        |-> [i \in 1 .. 1 |-> 0],
      legPrice5                       |-> [i \in 1 .. 8 |-> 0] ]

(* Security List Message at zero, then each field in turn at the values it is checked at *)
CheckedSecurityListMessage ==
    { ZeroSecurityListMessage }
        \cup { [ZeroSecurityListMessage EXCEPT !.sequenceNumber = one] : one \in Sample(4) }
        \cup { [ZeroSecurityListMessage EXCEPT !.marketId = one] : one \in Sample(4) }
        \cup { [ZeroSecurityListMessage EXCEPT !.marketSegmentId = one] : one \in Sample(4) }
        \cup { [ZeroSecurityListMessage EXCEPT !.securityCode = one] : one \in Sample(4) }
        \cup { [ZeroSecurityListMessage EXCEPT !.symbol = one] : one \in Sample(22) }
        \cup { [ZeroSecurityListMessage EXCEPT !.symbolIsin = one] : one \in Sample(12) }
        \cup { [ZeroSecurityListMessage EXCEPT !.fisn = one] : one \in Sample(35) }
        \cup { [ZeroSecurityListMessage EXCEPT !.issuerLei = one] : one \in Sample(20) }
        \cup { [ZeroSecurityListMessage EXCEPT !.securityGroup = one] : one \in Sample(2) }
        \cup { [ZeroSecurityListMessage EXCEPT !.familyCode = one] : one \in Sample(5) }
        \cup { [ZeroSecurityListMessage EXCEPT !.cfiCode = one] : one \in Sample(6) }
        \cup { [ZeroSecurityListMessage EXCEPT !.securityType = one] : one \in Sample(2) }
        \cup { [ZeroSecurityListMessage EXCEPT !.maturityDate = one] : one \in Sample(4) }
        \cup { [ZeroSecurityListMessage EXCEPT !.issueDate = one] : one \in Sample(4) }
        \cup { [ZeroSecurityListMessage EXCEPT !.contractMultiplier = one] : one \in Sample(8) }
        \cup { [ZeroSecurityListMessage EXCEPT !.liSpre = one] : one \in Sample(8) }
        \cup { [ZeroSecurityListMessage EXCEPT !.sstIpre = one] : one \in Sample(8) }
        \cup { [ZeroSecurityListMessage EXCEPT !.liSpost = one] : one \in Sample(8) }
        \cup { [ZeroSecurityListMessage EXCEPT !.sstIpost = one] : one \in Sample(8) }
        \cup { [ZeroSecurityListMessage EXCEPT !.liquidInstrument = one] : one \in Sample(1) }
        \cup { [ZeroSecurityListMessage EXCEPT !.admissionRequestedByIssuer = one] : one \in Sample(1) }
        \cup { [ZeroSecurityListMessage EXCEPT !.minTradeVol = one] : one \in Sample(4) }
        \cup { [ZeroSecurityListMessage EXCEPT !.roundLot = one] : one \in Sample(4) }
        \cup { [ZeroSecurityListMessage EXCEPT !.currency = one] : one \in Sample(3) }
        \cup { [ZeroSecurityListMessage EXCEPT !.modalityMaskB4 = one] : one \in Sample(4) }
        \cup { [ZeroSecurityListMessage EXCEPT !.securityDescription = one] : one \in Sample(80) }
        \cup { [ZeroSecurityListMessage EXCEPT !.tradingObligation = one] : one \in Sample(1) }
        \cup { [ZeroSecurityListMessage EXCEPT !.secDescription = one] : one \in Sample(20) }
        \cup { [ZeroSecurityListMessage EXCEPT !.underlyingAsset = one] : one \in Sample(22) }
        \cup { [ZeroSecurityListMessage EXCEPT !.securitySubType = one] : one \in Sample(12) }
        \cup { [ZeroSecurityListMessage EXCEPT !.maturityMonthYear = one] : one \in Sample(8) }
        \cup { [ZeroSecurityListMessage EXCEPT !.strikePrice = one] : one \in Sample(8) }
        \cup { [ZeroSecurityListMessage EXCEPT !.strikeValue = one] : one \in Sample(8) }
        \cup { [ZeroSecurityListMessage EXCEPT !.optAttribute = one] : one \in Sample(1) }
        \cup { [ZeroSecurityListMessage EXCEPT !.minPriceIncrement = one] : one \in Sample(8) }
        \cup { [ZeroSecurityListMessage EXCEPT !.unitOfMeasure = one] : one \in Sample(20) }
        \cup { [ZeroSecurityListMessage EXCEPT !.settlMethod = one] : one \in Sample(1) }
        \cup { [ZeroSecurityListMessage EXCEPT !.exerciseStyle = one] : one \in Sample(1) }
        \cup { [ZeroSecurityListMessage EXCEPT !.putOrCall = one] : one \in Sample(1) }
        \cup { [ZeroSecurityListMessage EXCEPT !.flexibleIndicator = one] : one \in Sample(1) }
        \cup { [ZeroSecurityListMessage EXCEPT !.lastTradingDay = one] : one \in Sample(4) }
        \cup { [ZeroSecurityListMessage EXCEPT !.numberOfDecimals = one] : one \in Sample(1) }
        \cup { [ZeroSecurityListMessage EXCEPT !.orderNumberOfDecimals = one] : one \in Sample(1) }
        \cup { [ZeroSecurityListMessage EXCEPT !.adjustmentsRule = one] : one \in Sample(1) }
        \cup { [ZeroSecurityListMessage EXCEPT !.maximumOrderSize = one] : one \in Sample(8) }
        \cup { [ZeroSecurityListMessage EXCEPT !.selfMatchPrevention = one] : one \in Sample(1) }
        \cup { [ZeroSecurityListMessage EXCEPT !.commodityDerivativeIndicator = one] : one \in Sample(1) }
        \cup { [ZeroSecurityListMessage EXCEPT !.stockWhenUnderlyingIsDividend = one] : one \in Sample(22) }
        \cup { [ZeroSecurityListMessage EXCEPT !.baseProduct = one] : one \in Sample(4) }
        \cup { [ZeroSecurityListMessage EXCEPT !.subProduct = one] : one \in Sample(4) }
        \cup { [ZeroSecurityListMessage EXCEPT !.furtherSubProduct = one] : one \in Sample(4) }
        \cup { [ZeroSecurityListMessage EXCEPT !.baseCurrency = one] : one \in Sample(3) }
        \cup { [ZeroSecurityListMessage EXCEPT !.quotedCurrency = one] : one \in Sample(3) }
        \cup { [ZeroSecurityListMessage EXCEPT !.maturityMonthYearIncrementUnits = one] : one \in Sample(1) }
        \cup { [ZeroSecurityListMessage EXCEPT !.startMaturityMonthYear = one] : one \in Sample(8) }
        \cup { [ZeroSecurityListMessage EXCEPT !.endMaturityMonthYear = one] : one \in Sample(8) }
        \cup { [ZeroSecurityListMessage EXCEPT !.maturityMonthYearIncrement = one] : one \in Sample(1) }
        \cup { [ZeroSecurityListMessage EXCEPT !.underlyingSymbol = one] : one \in Sample(22) }
        \cup { [ZeroSecurityListMessage EXCEPT !.underlyingIsin = one] : one \in Sample(12) }
        \cup { [ZeroSecurityListMessage EXCEPT !.underlyingCurrency = one] : one \in Sample(3) }
        \cup { [ZeroSecurityListMessage EXCEPT !.underlyingSecurityIssuerLei = one] : one \in Sample(20) }
        \cup { [ZeroSecurityListMessage EXCEPT !.xRollingClosingType = one] : one \in Sample(1) }
        \cup { [ZeroSecurityListMessage EXCEPT !.xRollingReferenceBuyerRate = one] : one \in Sample(1) }
        \cup { [ZeroSecurityListMessage EXCEPT !.xRollingBuyerMarkup = one] : one \in Sample(8) }
        \cup { [ZeroSecurityListMessage EXCEPT !.xRollingReferenceSellerRate = one] : one \in Sample(1) }
        \cup { [ZeroSecurityListMessage EXCEPT !.xRollingSellerMarkup = one] : one \in Sample(8) }
        \cup { [ZeroSecurityListMessage EXCEPT !.xRollingDividendPercentage = one] : one \in Sample(8) }
        \cup { [ZeroSecurityListMessage EXCEPT !.xRollingDividendPayDateDiff = one] : one \in Sample(2) }
        \cup { [ZeroSecurityListMessage EXCEPT !.legSymbol1 = one] : one \in Sample(22) }
        \cup { [ZeroSecurityListMessage EXCEPT !.legRatioQty1 = one] : one \in Sample(4) }
        \cup { [ZeroSecurityListMessage EXCEPT !.legSide1 = one] : one \in Sample(1) }
        \cup { [ZeroSecurityListMessage EXCEPT !.legPrice1 = one] : one \in Sample(8) }
        \cup { [ZeroSecurityListMessage EXCEPT !.legSymbol2 = one] : one \in Sample(22) }
        \cup { [ZeroSecurityListMessage EXCEPT !.legRatioQty2 = one] : one \in Sample(4) }
        \cup { [ZeroSecurityListMessage EXCEPT !.legSide2 = one] : one \in Sample(1) }
        \cup { [ZeroSecurityListMessage EXCEPT !.legPrice2 = one] : one \in Sample(8) }
        \cup { [ZeroSecurityListMessage EXCEPT !.legSymbol3 = one] : one \in Sample(22) }
        \cup { [ZeroSecurityListMessage EXCEPT !.legRatioQty3 = one] : one \in Sample(4) }
        \cup { [ZeroSecurityListMessage EXCEPT !.legSide3 = one] : one \in Sample(1) }
        \cup { [ZeroSecurityListMessage EXCEPT !.legPrice3 = one] : one \in Sample(8) }
        \cup { [ZeroSecurityListMessage EXCEPT !.legSymbol4 = one] : one \in Sample(22) }
        \cup { [ZeroSecurityListMessage EXCEPT !.legRatioQty4 = one] : one \in Sample(4) }
        \cup { [ZeroSecurityListMessage EXCEPT !.legSide4 = one] : one \in Sample(1) }
        \cup { [ZeroSecurityListMessage EXCEPT !.legPrice4 = one] : one \in Sample(8) }
        \cup { [ZeroSecurityListMessage EXCEPT !.legSymbol5 = one] : one \in Sample(22) }
        \cup { [ZeroSecurityListMessage EXCEPT !.legRatioQty5 = one] : one \in Sample(4) }
        \cup { [ZeroSecurityListMessage EXCEPT !.legSide5 = one] : one \in Sample(1) }
        \cup { [ZeroSecurityListMessage EXCEPT !.legPrice5 = one] : one \in Sample(8) }

(***************************************************************************)
(* Security List Update Report Message: 713 bytes                          *)
(***************************************************************************)

SecurityListUpdateReportMessage ==
    [ sequenceNumber                  : Sample(4),
      marketId                        : Sample(4),
      marketSegmentId                 : Sample(4),
      securityCode                    : Sample(4),
      symbol                          : Sample(22),
      symbolIsin                      : Sample(12),
      fisn                            : Sample(35),
      issuerLei                       : Sample(20),
      securityGroup                   : Sample(2),
      familyCode                      : Sample(5),
      cfiCode                         : Sample(6),
      securityType                    : Sample(2),
      maturityDate                    : Sample(4),
      issueDate                       : Sample(4),
      contractMultiplier              : Sample(8),
      liSpre                          : Sample(8),
      sstIpre                         : Sample(8),
      liSpost                         : Sample(8),
      sstIpost                        : Sample(8),
      liquidInstrument                : Sample(1),
      admissionRequestedByIssuer      : Sample(1),
      minTradeVol                     : Sample(4),
      roundLot                        : Sample(4),
      currency                        : Sample(3),
      modalityMaskB4                  : Sample(4),
      securityDescription             : Sample(80),
      tradingObligation               : Sample(1),
      secDescription                  : Sample(20),
      underlyingAsset                 : Sample(22),
      securitySubType                 : Sample(12),
      maturityMonthYear               : Sample(8),
      strikePrice                     : Sample(8),
      strikeValue                     : Sample(8),
      optAttribute                    : Sample(1),
      minPriceIncrement               : Sample(8),
      unitOfMeasure                   : Sample(20),
      settlMethod                     : Sample(1),
      exerciseStyle                   : Sample(1),
      putOrCall                       : Sample(1),
      flexibleIndicator               : Sample(1),
      lastTradingDay                  : Sample(4),
      numberOfDecimals                : Sample(1),
      orderNumberOfDecimals           : Sample(1),
      adjustmentsRule                 : Sample(1),
      maximumOrderSize                : Sample(8),
      selfMatchPrevention             : Sample(1),
      commodityDerivativeIndicator    : Sample(1),
      stockWhenUnderlyingIsDividend   : Sample(22),
      baseProduct                     : Sample(4),
      subProduct                      : Sample(4),
      furtherSubProduct               : Sample(4),
      baseCurrency                    : Sample(3),
      quotedCurrency                  : Sample(3),
      maturityMonthYearIncrementUnits : Sample(1),
      startMaturityMonthYear          : Sample(8),
      endMaturityMonthYear            : Sample(8),
      maturityMonthYearIncrement      : Sample(1),
      underlyingSymbol                : Sample(22),
      underlyingIsin                  : Sample(12),
      underlyingCurrency              : Sample(3),
      underlyingSecurityIssuerLei     : Sample(20),
      xRollingClosingType             : Sample(1),
      xRollingReferenceBuyerRate      : Sample(1),
      xRollingBuyerMarkup             : Sample(8),
      xRollingReferenceSellerRate     : Sample(1),
      xRollingSellerMarkup            : Sample(8),
      xRollingDividendPercentage      : Sample(8),
      xRollingDividendPayDateDiff     : Sample(2),
      legSymbol1                      : Sample(22),
      legRatioQty1                    : Sample(4),
      legSide1                        : Sample(1),
      legPrice1                       : Sample(8),
      legSymbol2                      : Sample(22),
      legRatioQty2                    : Sample(4),
      legSide2                        : Sample(1),
      legPrice2                       : Sample(8),
      legSymbol3                      : Sample(22),
      legRatioQty3                    : Sample(4),
      legSide3                        : Sample(1),
      legPrice3                       : Sample(8),
      legSymbol4                      : Sample(22),
      legRatioQty4                    : Sample(4),
      legSide4                        : Sample(1),
      legPrice4                       : Sample(8),
      legSymbol5                      : Sample(22),
      legRatioQty5                    : Sample(4),
      legSide5                        : Sample(1),
      legPrice5                       : Sample(8) ]

EncodeSecurityListUpdateReportMessage(message) ==
    message.sequenceNumber
        \o message.marketId
        \o message.marketSegmentId
        \o message.securityCode
        \o message.symbol
        \o message.symbolIsin
        \o message.fisn
        \o message.issuerLei
        \o message.securityGroup
        \o message.familyCode
        \o message.cfiCode
        \o message.securityType
        \o message.maturityDate
        \o message.issueDate
        \o message.contractMultiplier
        \o message.liSpre
        \o message.sstIpre
        \o message.liSpost
        \o message.sstIpost
        \o message.liquidInstrument
        \o message.admissionRequestedByIssuer
        \o message.minTradeVol
        \o message.roundLot
        \o message.currency
        \o message.modalityMaskB4
        \o message.securityDescription
        \o message.tradingObligation
        \o message.secDescription
        \o message.underlyingAsset
        \o message.securitySubType
        \o message.maturityMonthYear
        \o message.strikePrice
        \o message.strikeValue
        \o message.optAttribute
        \o message.minPriceIncrement
        \o message.unitOfMeasure
        \o message.settlMethod
        \o message.exerciseStyle
        \o message.putOrCall
        \o message.flexibleIndicator
        \o message.lastTradingDay
        \o message.numberOfDecimals
        \o message.orderNumberOfDecimals
        \o message.adjustmentsRule
        \o message.maximumOrderSize
        \o message.selfMatchPrevention
        \o message.commodityDerivativeIndicator
        \o message.stockWhenUnderlyingIsDividend
        \o message.baseProduct
        \o message.subProduct
        \o message.furtherSubProduct
        \o message.baseCurrency
        \o message.quotedCurrency
        \o message.maturityMonthYearIncrementUnits
        \o message.startMaturityMonthYear
        \o message.endMaturityMonthYear
        \o message.maturityMonthYearIncrement
        \o message.underlyingSymbol
        \o message.underlyingIsin
        \o message.underlyingCurrency
        \o message.underlyingSecurityIssuerLei
        \o message.xRollingClosingType
        \o message.xRollingReferenceBuyerRate
        \o message.xRollingBuyerMarkup
        \o message.xRollingReferenceSellerRate
        \o message.xRollingSellerMarkup
        \o message.xRollingDividendPercentage
        \o message.xRollingDividendPayDateDiff
        \o message.legSymbol1
        \o message.legRatioQty1
        \o message.legSide1
        \o message.legPrice1
        \o message.legSymbol2
        \o message.legRatioQty2
        \o message.legSide2
        \o message.legPrice2
        \o message.legSymbol3
        \o message.legRatioQty3
        \o message.legSide3
        \o message.legPrice3
        \o message.legSymbol4
        \o message.legRatioQty4
        \o message.legSide4
        \o message.legPrice4
        \o message.legSymbol5
        \o message.legRatioQty5
        \o message.legSide5
        \o message.legPrice5

DecodeSecurityListUpdateReportMessage(bytes) ==
    LET sequenceNumber == ReadBytes(bytes, 4) IN IF ~sequenceNumber.ok THEN Fail ELSE
    LET marketId == ReadBytes(sequenceNumber.rest, 4) IN IF ~marketId.ok THEN Fail ELSE
    LET marketSegmentId == ReadBytes(marketId.rest, 4) IN IF ~marketSegmentId.ok THEN Fail ELSE
    LET securityCode == ReadBytes(marketSegmentId.rest, 4) IN IF ~securityCode.ok THEN Fail ELSE
    LET symbol == ReadBytes(securityCode.rest, 22) IN IF ~symbol.ok THEN Fail ELSE
    LET symbolIsin == ReadBytes(symbol.rest, 12) IN IF ~symbolIsin.ok THEN Fail ELSE
    LET fisn == ReadBytes(symbolIsin.rest, 35) IN IF ~fisn.ok THEN Fail ELSE
    LET issuerLei == ReadBytes(fisn.rest, 20) IN IF ~issuerLei.ok THEN Fail ELSE
    LET securityGroup == ReadBytes(issuerLei.rest, 2) IN IF ~securityGroup.ok THEN Fail ELSE
    LET familyCode == ReadBytes(securityGroup.rest, 5) IN IF ~familyCode.ok THEN Fail ELSE
    LET cfiCode == ReadBytes(familyCode.rest, 6) IN IF ~cfiCode.ok THEN Fail ELSE
    LET securityType == ReadBytes(cfiCode.rest, 2) IN IF ~securityType.ok THEN Fail ELSE
    LET maturityDate == ReadBytes(securityType.rest, 4) IN IF ~maturityDate.ok THEN Fail ELSE
    LET issueDate == ReadBytes(maturityDate.rest, 4) IN IF ~issueDate.ok THEN Fail ELSE
    LET contractMultiplier == ReadBytes(issueDate.rest, 8) IN IF ~contractMultiplier.ok THEN Fail ELSE
    LET liSpre == ReadBytes(contractMultiplier.rest, 8) IN IF ~liSpre.ok THEN Fail ELSE
    LET sstIpre == ReadBytes(liSpre.rest, 8) IN IF ~sstIpre.ok THEN Fail ELSE
    LET liSpost == ReadBytes(sstIpre.rest, 8) IN IF ~liSpost.ok THEN Fail ELSE
    LET sstIpost == ReadBytes(liSpost.rest, 8) IN IF ~sstIpost.ok THEN Fail ELSE
    LET liquidInstrument == ReadBytes(sstIpost.rest, 1) IN IF ~liquidInstrument.ok THEN Fail ELSE
    LET admissionRequestedByIssuer == ReadBytes(liquidInstrument.rest, 1) IN IF ~admissionRequestedByIssuer.ok THEN Fail ELSE
    LET minTradeVol == ReadBytes(admissionRequestedByIssuer.rest, 4) IN IF ~minTradeVol.ok THEN Fail ELSE
    LET roundLot == ReadBytes(minTradeVol.rest, 4) IN IF ~roundLot.ok THEN Fail ELSE
    LET currency == ReadBytes(roundLot.rest, 3) IN IF ~currency.ok THEN Fail ELSE
    LET modalityMaskB4 == ReadBytes(currency.rest, 4) IN IF ~modalityMaskB4.ok THEN Fail ELSE
    LET securityDescription == ReadBytes(modalityMaskB4.rest, 80) IN IF ~securityDescription.ok THEN Fail ELSE
    LET tradingObligation == ReadBytes(securityDescription.rest, 1) IN IF ~tradingObligation.ok THEN Fail ELSE
    LET secDescription == ReadBytes(tradingObligation.rest, 20) IN IF ~secDescription.ok THEN Fail ELSE
    LET underlyingAsset == ReadBytes(secDescription.rest, 22) IN IF ~underlyingAsset.ok THEN Fail ELSE
    LET securitySubType == ReadBytes(underlyingAsset.rest, 12) IN IF ~securitySubType.ok THEN Fail ELSE
    LET maturityMonthYear == ReadBytes(securitySubType.rest, 8) IN IF ~maturityMonthYear.ok THEN Fail ELSE
    LET strikePrice == ReadBytes(maturityMonthYear.rest, 8) IN IF ~strikePrice.ok THEN Fail ELSE
    LET strikeValue == ReadBytes(strikePrice.rest, 8) IN IF ~strikeValue.ok THEN Fail ELSE
    LET optAttribute == ReadBytes(strikeValue.rest, 1) IN IF ~optAttribute.ok THEN Fail ELSE
    LET minPriceIncrement == ReadBytes(optAttribute.rest, 8) IN IF ~minPriceIncrement.ok THEN Fail ELSE
    LET unitOfMeasure == ReadBytes(minPriceIncrement.rest, 20) IN IF ~unitOfMeasure.ok THEN Fail ELSE
    LET settlMethod == ReadBytes(unitOfMeasure.rest, 1) IN IF ~settlMethod.ok THEN Fail ELSE
    LET exerciseStyle == ReadBytes(settlMethod.rest, 1) IN IF ~exerciseStyle.ok THEN Fail ELSE
    LET putOrCall == ReadBytes(exerciseStyle.rest, 1) IN IF ~putOrCall.ok THEN Fail ELSE
    LET flexibleIndicator == ReadBytes(putOrCall.rest, 1) IN IF ~flexibleIndicator.ok THEN Fail ELSE
    LET lastTradingDay == ReadBytes(flexibleIndicator.rest, 4) IN IF ~lastTradingDay.ok THEN Fail ELSE
    LET numberOfDecimals == ReadBytes(lastTradingDay.rest, 1) IN IF ~numberOfDecimals.ok THEN Fail ELSE
    LET orderNumberOfDecimals == ReadBytes(numberOfDecimals.rest, 1) IN IF ~orderNumberOfDecimals.ok THEN Fail ELSE
    LET adjustmentsRule == ReadBytes(orderNumberOfDecimals.rest, 1) IN IF ~adjustmentsRule.ok THEN Fail ELSE
    LET maximumOrderSize == ReadBytes(adjustmentsRule.rest, 8) IN IF ~maximumOrderSize.ok THEN Fail ELSE
    LET selfMatchPrevention == ReadBytes(maximumOrderSize.rest, 1) IN IF ~selfMatchPrevention.ok THEN Fail ELSE
    LET commodityDerivativeIndicator == ReadBytes(selfMatchPrevention.rest, 1) IN IF ~commodityDerivativeIndicator.ok THEN Fail ELSE
    LET stockWhenUnderlyingIsDividend == ReadBytes(commodityDerivativeIndicator.rest, 22) IN IF ~stockWhenUnderlyingIsDividend.ok THEN Fail ELSE
    LET baseProduct == ReadBytes(stockWhenUnderlyingIsDividend.rest, 4) IN IF ~baseProduct.ok THEN Fail ELSE
    LET subProduct == ReadBytes(baseProduct.rest, 4) IN IF ~subProduct.ok THEN Fail ELSE
    LET furtherSubProduct == ReadBytes(subProduct.rest, 4) IN IF ~furtherSubProduct.ok THEN Fail ELSE
    LET baseCurrency == ReadBytes(furtherSubProduct.rest, 3) IN IF ~baseCurrency.ok THEN Fail ELSE
    LET quotedCurrency == ReadBytes(baseCurrency.rest, 3) IN IF ~quotedCurrency.ok THEN Fail ELSE
    LET maturityMonthYearIncrementUnits == ReadBytes(quotedCurrency.rest, 1) IN IF ~maturityMonthYearIncrementUnits.ok THEN Fail ELSE
    LET startMaturityMonthYear == ReadBytes(maturityMonthYearIncrementUnits.rest, 8) IN IF ~startMaturityMonthYear.ok THEN Fail ELSE
    LET endMaturityMonthYear == ReadBytes(startMaturityMonthYear.rest, 8) IN IF ~endMaturityMonthYear.ok THEN Fail ELSE
    LET maturityMonthYearIncrement == ReadBytes(endMaturityMonthYear.rest, 1) IN IF ~maturityMonthYearIncrement.ok THEN Fail ELSE
    LET underlyingSymbol == ReadBytes(maturityMonthYearIncrement.rest, 22) IN IF ~underlyingSymbol.ok THEN Fail ELSE
    LET underlyingIsin == ReadBytes(underlyingSymbol.rest, 12) IN IF ~underlyingIsin.ok THEN Fail ELSE
    LET underlyingCurrency == ReadBytes(underlyingIsin.rest, 3) IN IF ~underlyingCurrency.ok THEN Fail ELSE
    LET underlyingSecurityIssuerLei == ReadBytes(underlyingCurrency.rest, 20) IN IF ~underlyingSecurityIssuerLei.ok THEN Fail ELSE
    LET xRollingClosingType == ReadBytes(underlyingSecurityIssuerLei.rest, 1) IN IF ~xRollingClosingType.ok THEN Fail ELSE
    LET xRollingReferenceBuyerRate == ReadBytes(xRollingClosingType.rest, 1) IN IF ~xRollingReferenceBuyerRate.ok THEN Fail ELSE
    LET xRollingBuyerMarkup == ReadBytes(xRollingReferenceBuyerRate.rest, 8) IN IF ~xRollingBuyerMarkup.ok THEN Fail ELSE
    LET xRollingReferenceSellerRate == ReadBytes(xRollingBuyerMarkup.rest, 1) IN IF ~xRollingReferenceSellerRate.ok THEN Fail ELSE
    LET xRollingSellerMarkup == ReadBytes(xRollingReferenceSellerRate.rest, 8) IN IF ~xRollingSellerMarkup.ok THEN Fail ELSE
    LET xRollingDividendPercentage == ReadBytes(xRollingSellerMarkup.rest, 8) IN IF ~xRollingDividendPercentage.ok THEN Fail ELSE
    LET xRollingDividendPayDateDiff == ReadBytes(xRollingDividendPercentage.rest, 2) IN IF ~xRollingDividendPayDateDiff.ok THEN Fail ELSE
    LET legSymbol1 == ReadBytes(xRollingDividendPayDateDiff.rest, 22) IN IF ~legSymbol1.ok THEN Fail ELSE
    LET legRatioQty1 == ReadBytes(legSymbol1.rest, 4) IN IF ~legRatioQty1.ok THEN Fail ELSE
    LET legSide1 == ReadBytes(legRatioQty1.rest, 1) IN IF ~legSide1.ok THEN Fail ELSE
    LET legPrice1 == ReadBytes(legSide1.rest, 8) IN IF ~legPrice1.ok THEN Fail ELSE
    LET legSymbol2 == ReadBytes(legPrice1.rest, 22) IN IF ~legSymbol2.ok THEN Fail ELSE
    LET legRatioQty2 == ReadBytes(legSymbol2.rest, 4) IN IF ~legRatioQty2.ok THEN Fail ELSE
    LET legSide2 == ReadBytes(legRatioQty2.rest, 1) IN IF ~legSide2.ok THEN Fail ELSE
    LET legPrice2 == ReadBytes(legSide2.rest, 8) IN IF ~legPrice2.ok THEN Fail ELSE
    LET legSymbol3 == ReadBytes(legPrice2.rest, 22) IN IF ~legSymbol3.ok THEN Fail ELSE
    LET legRatioQty3 == ReadBytes(legSymbol3.rest, 4) IN IF ~legRatioQty3.ok THEN Fail ELSE
    LET legSide3 == ReadBytes(legRatioQty3.rest, 1) IN IF ~legSide3.ok THEN Fail ELSE
    LET legPrice3 == ReadBytes(legSide3.rest, 8) IN IF ~legPrice3.ok THEN Fail ELSE
    LET legSymbol4 == ReadBytes(legPrice3.rest, 22) IN IF ~legSymbol4.ok THEN Fail ELSE
    LET legRatioQty4 == ReadBytes(legSymbol4.rest, 4) IN IF ~legRatioQty4.ok THEN Fail ELSE
    LET legSide4 == ReadBytes(legRatioQty4.rest, 1) IN IF ~legSide4.ok THEN Fail ELSE
    LET legPrice4 == ReadBytes(legSide4.rest, 8) IN IF ~legPrice4.ok THEN Fail ELSE
    LET legSymbol5 == ReadBytes(legPrice4.rest, 22) IN IF ~legSymbol5.ok THEN Fail ELSE
    LET legRatioQty5 == ReadBytes(legSymbol5.rest, 4) IN IF ~legRatioQty5.ok THEN Fail ELSE
    LET legSide5 == ReadBytes(legRatioQty5.rest, 1) IN IF ~legSide5.ok THEN Fail ELSE
    LET legPrice5 == ReadBytes(legSide5.rest, 8) IN IF ~legPrice5.ok THEN Fail ELSE
    Ok([ sequenceNumber                  |-> sequenceNumber.value,
         marketId                        |-> marketId.value,
         marketSegmentId                 |-> marketSegmentId.value,
         securityCode                    |-> securityCode.value,
         symbol                          |-> symbol.value,
         symbolIsin                      |-> symbolIsin.value,
         fisn                            |-> fisn.value,
         issuerLei                       |-> issuerLei.value,
         securityGroup                   |-> securityGroup.value,
         familyCode                      |-> familyCode.value,
         cfiCode                         |-> cfiCode.value,
         securityType                    |-> securityType.value,
         maturityDate                    |-> maturityDate.value,
         issueDate                       |-> issueDate.value,
         contractMultiplier              |-> contractMultiplier.value,
         liSpre                          |-> liSpre.value,
         sstIpre                         |-> sstIpre.value,
         liSpost                         |-> liSpost.value,
         sstIpost                        |-> sstIpost.value,
         liquidInstrument                |-> liquidInstrument.value,
         admissionRequestedByIssuer      |-> admissionRequestedByIssuer.value,
         minTradeVol                     |-> minTradeVol.value,
         roundLot                        |-> roundLot.value,
         currency                        |-> currency.value,
         modalityMaskB4                  |-> modalityMaskB4.value,
         securityDescription             |-> securityDescription.value,
         tradingObligation               |-> tradingObligation.value,
         secDescription                  |-> secDescription.value,
         underlyingAsset                 |-> underlyingAsset.value,
         securitySubType                 |-> securitySubType.value,
         maturityMonthYear               |-> maturityMonthYear.value,
         strikePrice                     |-> strikePrice.value,
         strikeValue                     |-> strikeValue.value,
         optAttribute                    |-> optAttribute.value,
         minPriceIncrement               |-> minPriceIncrement.value,
         unitOfMeasure                   |-> unitOfMeasure.value,
         settlMethod                     |-> settlMethod.value,
         exerciseStyle                   |-> exerciseStyle.value,
         putOrCall                       |-> putOrCall.value,
         flexibleIndicator               |-> flexibleIndicator.value,
         lastTradingDay                  |-> lastTradingDay.value,
         numberOfDecimals                |-> numberOfDecimals.value,
         orderNumberOfDecimals           |-> orderNumberOfDecimals.value,
         adjustmentsRule                 |-> adjustmentsRule.value,
         maximumOrderSize                |-> maximumOrderSize.value,
         selfMatchPrevention             |-> selfMatchPrevention.value,
         commodityDerivativeIndicator    |-> commodityDerivativeIndicator.value,
         stockWhenUnderlyingIsDividend   |-> stockWhenUnderlyingIsDividend.value,
         baseProduct                     |-> baseProduct.value,
         subProduct                      |-> subProduct.value,
         furtherSubProduct               |-> furtherSubProduct.value,
         baseCurrency                    |-> baseCurrency.value,
         quotedCurrency                  |-> quotedCurrency.value,
         maturityMonthYearIncrementUnits |-> maturityMonthYearIncrementUnits.value,
         startMaturityMonthYear          |-> startMaturityMonthYear.value,
         endMaturityMonthYear            |-> endMaturityMonthYear.value,
         maturityMonthYearIncrement      |-> maturityMonthYearIncrement.value,
         underlyingSymbol                |-> underlyingSymbol.value,
         underlyingIsin                  |-> underlyingIsin.value,
         underlyingCurrency              |-> underlyingCurrency.value,
         underlyingSecurityIssuerLei     |-> underlyingSecurityIssuerLei.value,
         xRollingClosingType             |-> xRollingClosingType.value,
         xRollingReferenceBuyerRate      |-> xRollingReferenceBuyerRate.value,
         xRollingBuyerMarkup             |-> xRollingBuyerMarkup.value,
         xRollingReferenceSellerRate     |-> xRollingReferenceSellerRate.value,
         xRollingSellerMarkup            |-> xRollingSellerMarkup.value,
         xRollingDividendPercentage      |-> xRollingDividendPercentage.value,
         xRollingDividendPayDateDiff     |-> xRollingDividendPayDateDiff.value,
         legSymbol1                      |-> legSymbol1.value,
         legRatioQty1                    |-> legRatioQty1.value,
         legSide1                        |-> legSide1.value,
         legPrice1                       |-> legPrice1.value,
         legSymbol2                      |-> legSymbol2.value,
         legRatioQty2                    |-> legRatioQty2.value,
         legSide2                        |-> legSide2.value,
         legPrice2                       |-> legPrice2.value,
         legSymbol3                      |-> legSymbol3.value,
         legRatioQty3                    |-> legRatioQty3.value,
         legSide3                        |-> legSide3.value,
         legPrice3                       |-> legPrice3.value,
         legSymbol4                      |-> legSymbol4.value,
         legRatioQty4                    |-> legRatioQty4.value,
         legSide4                        |-> legSide4.value,
         legPrice4                       |-> legPrice4.value,
         legSymbol5                      |-> legSymbol5.value,
         legRatioQty5                    |-> legRatioQty5.value,
         legSide5                        |-> legSide5.value,
         legPrice5                       |-> legPrice5.value ], legPrice5.rest)

ZeroSecurityListUpdateReportMessage ==
    [ sequenceNumber                  |-> [i \in 1 .. 4 |-> 0],
      marketId                        |-> [i \in 1 .. 4 |-> 0],
      marketSegmentId                 |-> [i \in 1 .. 4 |-> 0],
      securityCode                    |-> [i \in 1 .. 4 |-> 0],
      symbol                          |-> [i \in 1 .. 22 |-> 0],
      symbolIsin                      |-> [i \in 1 .. 12 |-> 0],
      fisn                            |-> [i \in 1 .. 35 |-> 0],
      issuerLei                       |-> [i \in 1 .. 20 |-> 0],
      securityGroup                   |-> [i \in 1 .. 2 |-> 0],
      familyCode                      |-> [i \in 1 .. 5 |-> 0],
      cfiCode                         |-> [i \in 1 .. 6 |-> 0],
      securityType                    |-> [i \in 1 .. 2 |-> 0],
      maturityDate                    |-> [i \in 1 .. 4 |-> 0],
      issueDate                       |-> [i \in 1 .. 4 |-> 0],
      contractMultiplier              |-> [i \in 1 .. 8 |-> 0],
      liSpre                          |-> [i \in 1 .. 8 |-> 0],
      sstIpre                         |-> [i \in 1 .. 8 |-> 0],
      liSpost                         |-> [i \in 1 .. 8 |-> 0],
      sstIpost                        |-> [i \in 1 .. 8 |-> 0],
      liquidInstrument                |-> [i \in 1 .. 1 |-> 0],
      admissionRequestedByIssuer      |-> [i \in 1 .. 1 |-> 0],
      minTradeVol                     |-> [i \in 1 .. 4 |-> 0],
      roundLot                        |-> [i \in 1 .. 4 |-> 0],
      currency                        |-> [i \in 1 .. 3 |-> 0],
      modalityMaskB4                  |-> [i \in 1 .. 4 |-> 0],
      securityDescription             |-> [i \in 1 .. 80 |-> 0],
      tradingObligation               |-> [i \in 1 .. 1 |-> 0],
      secDescription                  |-> [i \in 1 .. 20 |-> 0],
      underlyingAsset                 |-> [i \in 1 .. 22 |-> 0],
      securitySubType                 |-> [i \in 1 .. 12 |-> 0],
      maturityMonthYear               |-> [i \in 1 .. 8 |-> 0],
      strikePrice                     |-> [i \in 1 .. 8 |-> 0],
      strikeValue                     |-> [i \in 1 .. 8 |-> 0],
      optAttribute                    |-> [i \in 1 .. 1 |-> 0],
      minPriceIncrement               |-> [i \in 1 .. 8 |-> 0],
      unitOfMeasure                   |-> [i \in 1 .. 20 |-> 0],
      settlMethod                     |-> [i \in 1 .. 1 |-> 0],
      exerciseStyle                   |-> [i \in 1 .. 1 |-> 0],
      putOrCall                       |-> [i \in 1 .. 1 |-> 0],
      flexibleIndicator               |-> [i \in 1 .. 1 |-> 0],
      lastTradingDay                  |-> [i \in 1 .. 4 |-> 0],
      numberOfDecimals                |-> [i \in 1 .. 1 |-> 0],
      orderNumberOfDecimals           |-> [i \in 1 .. 1 |-> 0],
      adjustmentsRule                 |-> [i \in 1 .. 1 |-> 0],
      maximumOrderSize                |-> [i \in 1 .. 8 |-> 0],
      selfMatchPrevention             |-> [i \in 1 .. 1 |-> 0],
      commodityDerivativeIndicator    |-> [i \in 1 .. 1 |-> 0],
      stockWhenUnderlyingIsDividend   |-> [i \in 1 .. 22 |-> 0],
      baseProduct                     |-> [i \in 1 .. 4 |-> 0],
      subProduct                      |-> [i \in 1 .. 4 |-> 0],
      furtherSubProduct               |-> [i \in 1 .. 4 |-> 0],
      baseCurrency                    |-> [i \in 1 .. 3 |-> 0],
      quotedCurrency                  |-> [i \in 1 .. 3 |-> 0],
      maturityMonthYearIncrementUnits |-> [i \in 1 .. 1 |-> 0],
      startMaturityMonthYear          |-> [i \in 1 .. 8 |-> 0],
      endMaturityMonthYear            |-> [i \in 1 .. 8 |-> 0],
      maturityMonthYearIncrement      |-> [i \in 1 .. 1 |-> 0],
      underlyingSymbol                |-> [i \in 1 .. 22 |-> 0],
      underlyingIsin                  |-> [i \in 1 .. 12 |-> 0],
      underlyingCurrency              |-> [i \in 1 .. 3 |-> 0],
      underlyingSecurityIssuerLei     |-> [i \in 1 .. 20 |-> 0],
      xRollingClosingType             |-> [i \in 1 .. 1 |-> 0],
      xRollingReferenceBuyerRate      |-> [i \in 1 .. 1 |-> 0],
      xRollingBuyerMarkup             |-> [i \in 1 .. 8 |-> 0],
      xRollingReferenceSellerRate     |-> [i \in 1 .. 1 |-> 0],
      xRollingSellerMarkup            |-> [i \in 1 .. 8 |-> 0],
      xRollingDividendPercentage      |-> [i \in 1 .. 8 |-> 0],
      xRollingDividendPayDateDiff     |-> [i \in 1 .. 2 |-> 0],
      legSymbol1                      |-> [i \in 1 .. 22 |-> 0],
      legRatioQty1                    |-> [i \in 1 .. 4 |-> 0],
      legSide1                        |-> [i \in 1 .. 1 |-> 0],
      legPrice1                       |-> [i \in 1 .. 8 |-> 0],
      legSymbol2                      |-> [i \in 1 .. 22 |-> 0],
      legRatioQty2                    |-> [i \in 1 .. 4 |-> 0],
      legSide2                        |-> [i \in 1 .. 1 |-> 0],
      legPrice2                       |-> [i \in 1 .. 8 |-> 0],
      legSymbol3                      |-> [i \in 1 .. 22 |-> 0],
      legRatioQty3                    |-> [i \in 1 .. 4 |-> 0],
      legSide3                        |-> [i \in 1 .. 1 |-> 0],
      legPrice3                       |-> [i \in 1 .. 8 |-> 0],
      legSymbol4                      |-> [i \in 1 .. 22 |-> 0],
      legRatioQty4                    |-> [i \in 1 .. 4 |-> 0],
      legSide4                        |-> [i \in 1 .. 1 |-> 0],
      legPrice4                       |-> [i \in 1 .. 8 |-> 0],
      legSymbol5                      |-> [i \in 1 .. 22 |-> 0],
      legRatioQty5                    |-> [i \in 1 .. 4 |-> 0],
      legSide5                        |-> [i \in 1 .. 1 |-> 0],
      legPrice5                       |-> [i \in 1 .. 8 |-> 0] ]

(* Security List Update Report Message at zero, then each field in turn at the values it is checked at *)
CheckedSecurityListUpdateReportMessage ==
    { ZeroSecurityListUpdateReportMessage }
        \cup { [ZeroSecurityListUpdateReportMessage EXCEPT !.sequenceNumber = one] : one \in Sample(4) }
        \cup { [ZeroSecurityListUpdateReportMessage EXCEPT !.marketId = one] : one \in Sample(4) }
        \cup { [ZeroSecurityListUpdateReportMessage EXCEPT !.marketSegmentId = one] : one \in Sample(4) }
        \cup { [ZeroSecurityListUpdateReportMessage EXCEPT !.securityCode = one] : one \in Sample(4) }
        \cup { [ZeroSecurityListUpdateReportMessage EXCEPT !.symbol = one] : one \in Sample(22) }
        \cup { [ZeroSecurityListUpdateReportMessage EXCEPT !.symbolIsin = one] : one \in Sample(12) }
        \cup { [ZeroSecurityListUpdateReportMessage EXCEPT !.fisn = one] : one \in Sample(35) }
        \cup { [ZeroSecurityListUpdateReportMessage EXCEPT !.issuerLei = one] : one \in Sample(20) }
        \cup { [ZeroSecurityListUpdateReportMessage EXCEPT !.securityGroup = one] : one \in Sample(2) }
        \cup { [ZeroSecurityListUpdateReportMessage EXCEPT !.familyCode = one] : one \in Sample(5) }
        \cup { [ZeroSecurityListUpdateReportMessage EXCEPT !.cfiCode = one] : one \in Sample(6) }
        \cup { [ZeroSecurityListUpdateReportMessage EXCEPT !.securityType = one] : one \in Sample(2) }
        \cup { [ZeroSecurityListUpdateReportMessage EXCEPT !.maturityDate = one] : one \in Sample(4) }
        \cup { [ZeroSecurityListUpdateReportMessage EXCEPT !.issueDate = one] : one \in Sample(4) }
        \cup { [ZeroSecurityListUpdateReportMessage EXCEPT !.contractMultiplier = one] : one \in Sample(8) }
        \cup { [ZeroSecurityListUpdateReportMessage EXCEPT !.liSpre = one] : one \in Sample(8) }
        \cup { [ZeroSecurityListUpdateReportMessage EXCEPT !.sstIpre = one] : one \in Sample(8) }
        \cup { [ZeroSecurityListUpdateReportMessage EXCEPT !.liSpost = one] : one \in Sample(8) }
        \cup { [ZeroSecurityListUpdateReportMessage EXCEPT !.sstIpost = one] : one \in Sample(8) }
        \cup { [ZeroSecurityListUpdateReportMessage EXCEPT !.liquidInstrument = one] : one \in Sample(1) }
        \cup { [ZeroSecurityListUpdateReportMessage EXCEPT !.admissionRequestedByIssuer = one] : one \in Sample(1) }
        \cup { [ZeroSecurityListUpdateReportMessage EXCEPT !.minTradeVol = one] : one \in Sample(4) }
        \cup { [ZeroSecurityListUpdateReportMessage EXCEPT !.roundLot = one] : one \in Sample(4) }
        \cup { [ZeroSecurityListUpdateReportMessage EXCEPT !.currency = one] : one \in Sample(3) }
        \cup { [ZeroSecurityListUpdateReportMessage EXCEPT !.modalityMaskB4 = one] : one \in Sample(4) }
        \cup { [ZeroSecurityListUpdateReportMessage EXCEPT !.securityDescription = one] : one \in Sample(80) }
        \cup { [ZeroSecurityListUpdateReportMessage EXCEPT !.tradingObligation = one] : one \in Sample(1) }
        \cup { [ZeroSecurityListUpdateReportMessage EXCEPT !.secDescription = one] : one \in Sample(20) }
        \cup { [ZeroSecurityListUpdateReportMessage EXCEPT !.underlyingAsset = one] : one \in Sample(22) }
        \cup { [ZeroSecurityListUpdateReportMessage EXCEPT !.securitySubType = one] : one \in Sample(12) }
        \cup { [ZeroSecurityListUpdateReportMessage EXCEPT !.maturityMonthYear = one] : one \in Sample(8) }
        \cup { [ZeroSecurityListUpdateReportMessage EXCEPT !.strikePrice = one] : one \in Sample(8) }
        \cup { [ZeroSecurityListUpdateReportMessage EXCEPT !.strikeValue = one] : one \in Sample(8) }
        \cup { [ZeroSecurityListUpdateReportMessage EXCEPT !.optAttribute = one] : one \in Sample(1) }
        \cup { [ZeroSecurityListUpdateReportMessage EXCEPT !.minPriceIncrement = one] : one \in Sample(8) }
        \cup { [ZeroSecurityListUpdateReportMessage EXCEPT !.unitOfMeasure = one] : one \in Sample(20) }
        \cup { [ZeroSecurityListUpdateReportMessage EXCEPT !.settlMethod = one] : one \in Sample(1) }
        \cup { [ZeroSecurityListUpdateReportMessage EXCEPT !.exerciseStyle = one] : one \in Sample(1) }
        \cup { [ZeroSecurityListUpdateReportMessage EXCEPT !.putOrCall = one] : one \in Sample(1) }
        \cup { [ZeroSecurityListUpdateReportMessage EXCEPT !.flexibleIndicator = one] : one \in Sample(1) }
        \cup { [ZeroSecurityListUpdateReportMessage EXCEPT !.lastTradingDay = one] : one \in Sample(4) }
        \cup { [ZeroSecurityListUpdateReportMessage EXCEPT !.numberOfDecimals = one] : one \in Sample(1) }
        \cup { [ZeroSecurityListUpdateReportMessage EXCEPT !.orderNumberOfDecimals = one] : one \in Sample(1) }
        \cup { [ZeroSecurityListUpdateReportMessage EXCEPT !.adjustmentsRule = one] : one \in Sample(1) }
        \cup { [ZeroSecurityListUpdateReportMessage EXCEPT !.maximumOrderSize = one] : one \in Sample(8) }
        \cup { [ZeroSecurityListUpdateReportMessage EXCEPT !.selfMatchPrevention = one] : one \in Sample(1) }
        \cup { [ZeroSecurityListUpdateReportMessage EXCEPT !.commodityDerivativeIndicator = one] : one \in Sample(1) }
        \cup { [ZeroSecurityListUpdateReportMessage EXCEPT !.stockWhenUnderlyingIsDividend = one] : one \in Sample(22) }
        \cup { [ZeroSecurityListUpdateReportMessage EXCEPT !.baseProduct = one] : one \in Sample(4) }
        \cup { [ZeroSecurityListUpdateReportMessage EXCEPT !.subProduct = one] : one \in Sample(4) }
        \cup { [ZeroSecurityListUpdateReportMessage EXCEPT !.furtherSubProduct = one] : one \in Sample(4) }
        \cup { [ZeroSecurityListUpdateReportMessage EXCEPT !.baseCurrency = one] : one \in Sample(3) }
        \cup { [ZeroSecurityListUpdateReportMessage EXCEPT !.quotedCurrency = one] : one \in Sample(3) }
        \cup { [ZeroSecurityListUpdateReportMessage EXCEPT !.maturityMonthYearIncrementUnits = one] : one \in Sample(1) }
        \cup { [ZeroSecurityListUpdateReportMessage EXCEPT !.startMaturityMonthYear = one] : one \in Sample(8) }
        \cup { [ZeroSecurityListUpdateReportMessage EXCEPT !.endMaturityMonthYear = one] : one \in Sample(8) }
        \cup { [ZeroSecurityListUpdateReportMessage EXCEPT !.maturityMonthYearIncrement = one] : one \in Sample(1) }
        \cup { [ZeroSecurityListUpdateReportMessage EXCEPT !.underlyingSymbol = one] : one \in Sample(22) }
        \cup { [ZeroSecurityListUpdateReportMessage EXCEPT !.underlyingIsin = one] : one \in Sample(12) }
        \cup { [ZeroSecurityListUpdateReportMessage EXCEPT !.underlyingCurrency = one] : one \in Sample(3) }
        \cup { [ZeroSecurityListUpdateReportMessage EXCEPT !.underlyingSecurityIssuerLei = one] : one \in Sample(20) }
        \cup { [ZeroSecurityListUpdateReportMessage EXCEPT !.xRollingClosingType = one] : one \in Sample(1) }
        \cup { [ZeroSecurityListUpdateReportMessage EXCEPT !.xRollingReferenceBuyerRate = one] : one \in Sample(1) }
        \cup { [ZeroSecurityListUpdateReportMessage EXCEPT !.xRollingBuyerMarkup = one] : one \in Sample(8) }
        \cup { [ZeroSecurityListUpdateReportMessage EXCEPT !.xRollingReferenceSellerRate = one] : one \in Sample(1) }
        \cup { [ZeroSecurityListUpdateReportMessage EXCEPT !.xRollingSellerMarkup = one] : one \in Sample(8) }
        \cup { [ZeroSecurityListUpdateReportMessage EXCEPT !.xRollingDividendPercentage = one] : one \in Sample(8) }
        \cup { [ZeroSecurityListUpdateReportMessage EXCEPT !.xRollingDividendPayDateDiff = one] : one \in Sample(2) }
        \cup { [ZeroSecurityListUpdateReportMessage EXCEPT !.legSymbol1 = one] : one \in Sample(22) }
        \cup { [ZeroSecurityListUpdateReportMessage EXCEPT !.legRatioQty1 = one] : one \in Sample(4) }
        \cup { [ZeroSecurityListUpdateReportMessage EXCEPT !.legSide1 = one] : one \in Sample(1) }
        \cup { [ZeroSecurityListUpdateReportMessage EXCEPT !.legPrice1 = one] : one \in Sample(8) }
        \cup { [ZeroSecurityListUpdateReportMessage EXCEPT !.legSymbol2 = one] : one \in Sample(22) }
        \cup { [ZeroSecurityListUpdateReportMessage EXCEPT !.legRatioQty2 = one] : one \in Sample(4) }
        \cup { [ZeroSecurityListUpdateReportMessage EXCEPT !.legSide2 = one] : one \in Sample(1) }
        \cup { [ZeroSecurityListUpdateReportMessage EXCEPT !.legPrice2 = one] : one \in Sample(8) }
        \cup { [ZeroSecurityListUpdateReportMessage EXCEPT !.legSymbol3 = one] : one \in Sample(22) }
        \cup { [ZeroSecurityListUpdateReportMessage EXCEPT !.legRatioQty3 = one] : one \in Sample(4) }
        \cup { [ZeroSecurityListUpdateReportMessage EXCEPT !.legSide3 = one] : one \in Sample(1) }
        \cup { [ZeroSecurityListUpdateReportMessage EXCEPT !.legPrice3 = one] : one \in Sample(8) }
        \cup { [ZeroSecurityListUpdateReportMessage EXCEPT !.legSymbol4 = one] : one \in Sample(22) }
        \cup { [ZeroSecurityListUpdateReportMessage EXCEPT !.legRatioQty4 = one] : one \in Sample(4) }
        \cup { [ZeroSecurityListUpdateReportMessage EXCEPT !.legSide4 = one] : one \in Sample(1) }
        \cup { [ZeroSecurityListUpdateReportMessage EXCEPT !.legPrice4 = one] : one \in Sample(8) }
        \cup { [ZeroSecurityListUpdateReportMessage EXCEPT !.legSymbol5 = one] : one \in Sample(22) }
        \cup { [ZeroSecurityListUpdateReportMessage EXCEPT !.legRatioQty5 = one] : one \in Sample(4) }
        \cup { [ZeroSecurityListUpdateReportMessage EXCEPT !.legSide5 = one] : one \in Sample(1) }
        \cup { [ZeroSecurityListUpdateReportMessage EXCEPT !.legPrice5 = one] : one \in Sample(8) }

(***************************************************************************)
(* Security Status Message: 34 bytes                                       *)
(***************************************************************************)

SecurityStatusMessage ==
    [ sequenceNumber         : Sample(4),
      securityCode           : Sample(4),
      transactionDateAndTime : Sample(8),
      securityTradingStatus  : Sample(1),
      nonAvailabilityReason  : Sample(1),
      highLimitPrice         : Sample(8),
      lowLimitPrice          : Sample(8) ]

EncodeSecurityStatusMessage(message) ==
    message.sequenceNumber
        \o message.securityCode
        \o message.transactionDateAndTime
        \o message.securityTradingStatus
        \o message.nonAvailabilityReason
        \o message.highLimitPrice
        \o message.lowLimitPrice

DecodeSecurityStatusMessage(bytes) ==
    LET sequenceNumber == ReadBytes(bytes, 4) IN IF ~sequenceNumber.ok THEN Fail ELSE
    LET securityCode == ReadBytes(sequenceNumber.rest, 4) IN IF ~securityCode.ok THEN Fail ELSE
    LET transactionDateAndTime == ReadBytes(securityCode.rest, 8) IN IF ~transactionDateAndTime.ok THEN Fail ELSE
    LET securityTradingStatus == ReadBytes(transactionDateAndTime.rest, 1) IN IF ~securityTradingStatus.ok THEN Fail ELSE
    LET nonAvailabilityReason == ReadBytes(securityTradingStatus.rest, 1) IN IF ~nonAvailabilityReason.ok THEN Fail ELSE
    LET highLimitPrice == ReadBytes(nonAvailabilityReason.rest, 8) IN IF ~highLimitPrice.ok THEN Fail ELSE
    LET lowLimitPrice == ReadBytes(highLimitPrice.rest, 8) IN IF ~lowLimitPrice.ok THEN Fail ELSE
    Ok([ sequenceNumber         |-> sequenceNumber.value,
         securityCode           |-> securityCode.value,
         transactionDateAndTime |-> transactionDateAndTime.value,
         securityTradingStatus  |-> securityTradingStatus.value,
         nonAvailabilityReason  |-> nonAvailabilityReason.value,
         highLimitPrice         |-> highLimitPrice.value,
         lowLimitPrice          |-> lowLimitPrice.value ], lowLimitPrice.rest)

ZeroSecurityStatusMessage ==
    [ sequenceNumber         |-> [i \in 1 .. 4 |-> 0],
      securityCode           |-> [i \in 1 .. 4 |-> 0],
      transactionDateAndTime |-> [i \in 1 .. 8 |-> 0],
      securityTradingStatus  |-> [i \in 1 .. 1 |-> 0],
      nonAvailabilityReason  |-> [i \in 1 .. 1 |-> 0],
      highLimitPrice         |-> [i \in 1 .. 8 |-> 0],
      lowLimitPrice          |-> [i \in 1 .. 8 |-> 0] ]

(* Security Status Message at zero, then each field in turn at the values it is checked at *)
CheckedSecurityStatusMessage ==
    { ZeroSecurityStatusMessage }
        \cup { [ZeroSecurityStatusMessage EXCEPT !.sequenceNumber = one] : one \in Sample(4) }
        \cup { [ZeroSecurityStatusMessage EXCEPT !.securityCode = one] : one \in Sample(4) }
        \cup { [ZeroSecurityStatusMessage EXCEPT !.transactionDateAndTime = one] : one \in Sample(8) }
        \cup { [ZeroSecurityStatusMessage EXCEPT !.securityTradingStatus = one] : one \in Sample(1) }
        \cup { [ZeroSecurityStatusMessage EXCEPT !.nonAvailabilityReason = one] : one \in Sample(1) }
        \cup { [ZeroSecurityStatusMessage EXCEPT !.highLimitPrice = one] : one \in Sample(8) }
        \cup { [ZeroSecurityStatusMessage EXCEPT !.lowLimitPrice = one] : one \in Sample(8) }

(***************************************************************************)
(* Family Status Message: 21 bytes                                         *)
(***************************************************************************)

FamilyStatusMessage ==
    [ sequenceNumber         : Sample(4),
      securityGroup          : Sample(2),
      familyCode             : Sample(5),
      transactionDateAndTime : Sample(8),
      securityTradingStatus  : Sample(1),
      nonAvailabilityReason  : Sample(1) ]

EncodeFamilyStatusMessage(message) ==
    message.sequenceNumber
        \o message.securityGroup
        \o message.familyCode
        \o message.transactionDateAndTime
        \o message.securityTradingStatus
        \o message.nonAvailabilityReason

DecodeFamilyStatusMessage(bytes) ==
    LET sequenceNumber == ReadBytes(bytes, 4) IN IF ~sequenceNumber.ok THEN Fail ELSE
    LET securityGroup == ReadBytes(sequenceNumber.rest, 2) IN IF ~securityGroup.ok THEN Fail ELSE
    LET familyCode == ReadBytes(securityGroup.rest, 5) IN IF ~familyCode.ok THEN Fail ELSE
    LET transactionDateAndTime == ReadBytes(familyCode.rest, 8) IN IF ~transactionDateAndTime.ok THEN Fail ELSE
    LET securityTradingStatus == ReadBytes(transactionDateAndTime.rest, 1) IN IF ~securityTradingStatus.ok THEN Fail ELSE
    LET nonAvailabilityReason == ReadBytes(securityTradingStatus.rest, 1) IN IF ~nonAvailabilityReason.ok THEN Fail ELSE
    Ok([ sequenceNumber         |-> sequenceNumber.value,
         securityGroup          |-> securityGroup.value,
         familyCode             |-> familyCode.value,
         transactionDateAndTime |-> transactionDateAndTime.value,
         securityTradingStatus  |-> securityTradingStatus.value,
         nonAvailabilityReason  |-> nonAvailabilityReason.value ], nonAvailabilityReason.rest)

ZeroFamilyStatusMessage ==
    [ sequenceNumber         |-> [i \in 1 .. 4 |-> 0],
      securityGroup          |-> [i \in 1 .. 2 |-> 0],
      familyCode             |-> [i \in 1 .. 5 |-> 0],
      transactionDateAndTime |-> [i \in 1 .. 8 |-> 0],
      securityTradingStatus  |-> [i \in 1 .. 1 |-> 0],
      nonAvailabilityReason  |-> [i \in 1 .. 1 |-> 0] ]

(* Family Status Message at zero, then each field in turn at the values it is checked at *)
CheckedFamilyStatusMessage ==
    { ZeroFamilyStatusMessage }
        \cup { [ZeroFamilyStatusMessage EXCEPT !.sequenceNumber = one] : one \in Sample(4) }
        \cup { [ZeroFamilyStatusMessage EXCEPT !.securityGroup = one] : one \in Sample(2) }
        \cup { [ZeroFamilyStatusMessage EXCEPT !.familyCode = one] : one \in Sample(5) }
        \cup { [ZeroFamilyStatusMessage EXCEPT !.transactionDateAndTime = one] : one \in Sample(8) }
        \cup { [ZeroFamilyStatusMessage EXCEPT !.securityTradingStatus = one] : one \in Sample(1) }
        \cup { [ZeroFamilyStatusMessage EXCEPT !.nonAvailabilityReason = one] : one \in Sample(1) }

(***************************************************************************)
(* Order Book Clear Message: 16 bytes                                      *)
(***************************************************************************)

OrderBookClearMessage ==
    [ sequenceNumber         : Sample(4),
      securityCode           : Sample(4),
      transactionDateAndTime : Sample(8) ]

EncodeOrderBookClearMessage(message) ==
    message.sequenceNumber
        \o message.securityCode
        \o message.transactionDateAndTime

DecodeOrderBookClearMessage(bytes) ==
    LET sequenceNumber == ReadBytes(bytes, 4) IN IF ~sequenceNumber.ok THEN Fail ELSE
    LET securityCode == ReadBytes(sequenceNumber.rest, 4) IN IF ~securityCode.ok THEN Fail ELSE
    LET transactionDateAndTime == ReadBytes(securityCode.rest, 8) IN IF ~transactionDateAndTime.ok THEN Fail ELSE
    Ok([ sequenceNumber         |-> sequenceNumber.value,
         securityCode           |-> securityCode.value,
         transactionDateAndTime |-> transactionDateAndTime.value ], transactionDateAndTime.rest)

ZeroOrderBookClearMessage ==
    [ sequenceNumber         |-> [i \in 1 .. 4 |-> 0],
      securityCode           |-> [i \in 1 .. 4 |-> 0],
      transactionDateAndTime |-> [i \in 1 .. 8 |-> 0] ]

(* Order Book Clear Message at zero, then each field in turn at the values it is checked at *)
CheckedOrderBookClearMessage ==
    { ZeroOrderBookClearMessage }
        \cup { [ZeroOrderBookClearMessage EXCEPT !.sequenceNumber = one] : one \in Sample(4) }
        \cup { [ZeroOrderBookClearMessage EXCEPT !.securityCode = one] : one \in Sample(4) }
        \cup { [ZeroOrderBookClearMessage EXCEPT !.transactionDateAndTime = one] : one \in Sample(8) }

(***************************************************************************)
(* Order Market Pre Transparency Information Message: 42 bytes             *)
(***************************************************************************)

OrderMarketPreTransparencyInformationMessage ==
    [ sequenceNumber         : Sample(4),
      securityCode           : Sample(4),
      transactionDateAndTime : Sample(8),
      secondaryOrderId       : Sample(4),
      entryDate              : Sample(4),
      side                   : Sample(1),
      priority               : Sample(4),
      price                  : Sample(8),
      displayQty             : Sample(4),
      retailClFlag           : Sample(1) ]

EncodeOrderMarketPreTransparencyInformationMessage(message) ==
    message.sequenceNumber
        \o message.securityCode
        \o message.transactionDateAndTime
        \o message.secondaryOrderId
        \o message.entryDate
        \o message.side
        \o message.priority
        \o message.price
        \o message.displayQty
        \o message.retailClFlag

DecodeOrderMarketPreTransparencyInformationMessage(bytes) ==
    LET sequenceNumber == ReadBytes(bytes, 4) IN IF ~sequenceNumber.ok THEN Fail ELSE
    LET securityCode == ReadBytes(sequenceNumber.rest, 4) IN IF ~securityCode.ok THEN Fail ELSE
    LET transactionDateAndTime == ReadBytes(securityCode.rest, 8) IN IF ~transactionDateAndTime.ok THEN Fail ELSE
    LET secondaryOrderId == ReadBytes(transactionDateAndTime.rest, 4) IN IF ~secondaryOrderId.ok THEN Fail ELSE
    LET entryDate == ReadBytes(secondaryOrderId.rest, 4) IN IF ~entryDate.ok THEN Fail ELSE
    LET side == ReadBytes(entryDate.rest, 1) IN IF ~side.ok THEN Fail ELSE
    LET priority == ReadBytes(side.rest, 4) IN IF ~priority.ok THEN Fail ELSE
    LET price == ReadBytes(priority.rest, 8) IN IF ~price.ok THEN Fail ELSE
    LET displayQty == ReadBytes(price.rest, 4) IN IF ~displayQty.ok THEN Fail ELSE
    LET retailClFlag == ReadBytes(displayQty.rest, 1) IN IF ~retailClFlag.ok THEN Fail ELSE
    Ok([ sequenceNumber         |-> sequenceNumber.value,
         securityCode           |-> securityCode.value,
         transactionDateAndTime |-> transactionDateAndTime.value,
         secondaryOrderId       |-> secondaryOrderId.value,
         entryDate              |-> entryDate.value,
         side                   |-> side.value,
         priority               |-> priority.value,
         price                  |-> price.value,
         displayQty             |-> displayQty.value,
         retailClFlag           |-> retailClFlag.value ], retailClFlag.rest)

ZeroOrderMarketPreTransparencyInformationMessage ==
    [ sequenceNumber         |-> [i \in 1 .. 4 |-> 0],
      securityCode           |-> [i \in 1 .. 4 |-> 0],
      transactionDateAndTime |-> [i \in 1 .. 8 |-> 0],
      secondaryOrderId       |-> [i \in 1 .. 4 |-> 0],
      entryDate              |-> [i \in 1 .. 4 |-> 0],
      side                   |-> [i \in 1 .. 1 |-> 0],
      priority               |-> [i \in 1 .. 4 |-> 0],
      price                  |-> [i \in 1 .. 8 |-> 0],
      displayQty             |-> [i \in 1 .. 4 |-> 0],
      retailClFlag           |-> [i \in 1 .. 1 |-> 0] ]

(* Order Market Pre Transparency Information Message at zero, then each field in turn at the values it is checked at *)
CheckedOrderMarketPreTransparencyInformationMessage ==
    { ZeroOrderMarketPreTransparencyInformationMessage }
        \cup { [ZeroOrderMarketPreTransparencyInformationMessage EXCEPT !.sequenceNumber = one] : one \in Sample(4) }
        \cup { [ZeroOrderMarketPreTransparencyInformationMessage EXCEPT !.securityCode = one] : one \in Sample(4) }
        \cup { [ZeroOrderMarketPreTransparencyInformationMessage EXCEPT !.transactionDateAndTime = one] : one \in Sample(8) }
        \cup { [ZeroOrderMarketPreTransparencyInformationMessage EXCEPT !.secondaryOrderId = one] : one \in Sample(4) }
        \cup { [ZeroOrderMarketPreTransparencyInformationMessage EXCEPT !.entryDate = one] : one \in Sample(4) }
        \cup { [ZeroOrderMarketPreTransparencyInformationMessage EXCEPT !.side = one] : one \in Sample(1) }
        \cup { [ZeroOrderMarketPreTransparencyInformationMessage EXCEPT !.priority = one] : one \in Sample(4) }
        \cup { [ZeroOrderMarketPreTransparencyInformationMessage EXCEPT !.price = one] : one \in Sample(8) }
        \cup { [ZeroOrderMarketPreTransparencyInformationMessage EXCEPT !.displayQty = one] : one \in Sample(4) }
        \cup { [ZeroOrderMarketPreTransparencyInformationMessage EXCEPT !.retailClFlag = one] : one \in Sample(1) }

(***************************************************************************)
(* Quote Market Pre Transparency Information Message: 56 bytes             *)
(***************************************************************************)

QuoteMarketPreTransparencyInformationMessage ==
    [ sequenceNumber         : Sample(4),
      securityCode           : Sample(4),
      transactionDateAndTime : Sample(8),
      secondaryOrderId       : Sample(4),
      secondaryOrderId2      : Sample(4),
      priority               : Sample(4),
      price                  : Sample(8),
      displayQty             : Sample(4),
      priority2              : Sample(4),
      price2                 : Sample(8),
      displayQty2            : Sample(4) ]

EncodeQuoteMarketPreTransparencyInformationMessage(message) ==
    message.sequenceNumber
        \o message.securityCode
        \o message.transactionDateAndTime
        \o message.secondaryOrderId
        \o message.secondaryOrderId2
        \o message.priority
        \o message.price
        \o message.displayQty
        \o message.priority2
        \o message.price2
        \o message.displayQty2

DecodeQuoteMarketPreTransparencyInformationMessage(bytes) ==
    LET sequenceNumber == ReadBytes(bytes, 4) IN IF ~sequenceNumber.ok THEN Fail ELSE
    LET securityCode == ReadBytes(sequenceNumber.rest, 4) IN IF ~securityCode.ok THEN Fail ELSE
    LET transactionDateAndTime == ReadBytes(securityCode.rest, 8) IN IF ~transactionDateAndTime.ok THEN Fail ELSE
    LET secondaryOrderId == ReadBytes(transactionDateAndTime.rest, 4) IN IF ~secondaryOrderId.ok THEN Fail ELSE
    LET secondaryOrderId2 == ReadBytes(secondaryOrderId.rest, 4) IN IF ~secondaryOrderId2.ok THEN Fail ELSE
    LET priority == ReadBytes(secondaryOrderId2.rest, 4) IN IF ~priority.ok THEN Fail ELSE
    LET price == ReadBytes(priority.rest, 8) IN IF ~price.ok THEN Fail ELSE
    LET displayQty == ReadBytes(price.rest, 4) IN IF ~displayQty.ok THEN Fail ELSE
    LET priority2 == ReadBytes(displayQty.rest, 4) IN IF ~priority2.ok THEN Fail ELSE
    LET price2 == ReadBytes(priority2.rest, 8) IN IF ~price2.ok THEN Fail ELSE
    LET displayQty2 == ReadBytes(price2.rest, 4) IN IF ~displayQty2.ok THEN Fail ELSE
    Ok([ sequenceNumber         |-> sequenceNumber.value,
         securityCode           |-> securityCode.value,
         transactionDateAndTime |-> transactionDateAndTime.value,
         secondaryOrderId       |-> secondaryOrderId.value,
         secondaryOrderId2      |-> secondaryOrderId2.value,
         priority               |-> priority.value,
         price                  |-> price.value,
         displayQty             |-> displayQty.value,
         priority2              |-> priority2.value,
         price2                 |-> price2.value,
         displayQty2            |-> displayQty2.value ], displayQty2.rest)

ZeroQuoteMarketPreTransparencyInformationMessage ==
    [ sequenceNumber         |-> [i \in 1 .. 4 |-> 0],
      securityCode           |-> [i \in 1 .. 4 |-> 0],
      transactionDateAndTime |-> [i \in 1 .. 8 |-> 0],
      secondaryOrderId       |-> [i \in 1 .. 4 |-> 0],
      secondaryOrderId2      |-> [i \in 1 .. 4 |-> 0],
      priority               |-> [i \in 1 .. 4 |-> 0],
      price                  |-> [i \in 1 .. 8 |-> 0],
      displayQty             |-> [i \in 1 .. 4 |-> 0],
      priority2              |-> [i \in 1 .. 4 |-> 0],
      price2                 |-> [i \in 1 .. 8 |-> 0],
      displayQty2            |-> [i \in 1 .. 4 |-> 0] ]

(* Quote Market Pre Transparency Information Message at zero, then each field in turn at the values it is checked at *)
CheckedQuoteMarketPreTransparencyInformationMessage ==
    { ZeroQuoteMarketPreTransparencyInformationMessage }
        \cup { [ZeroQuoteMarketPreTransparencyInformationMessage EXCEPT !.sequenceNumber = one] : one \in Sample(4) }
        \cup { [ZeroQuoteMarketPreTransparencyInformationMessage EXCEPT !.securityCode = one] : one \in Sample(4) }
        \cup { [ZeroQuoteMarketPreTransparencyInformationMessage EXCEPT !.transactionDateAndTime = one] : one \in Sample(8) }
        \cup { [ZeroQuoteMarketPreTransparencyInformationMessage EXCEPT !.secondaryOrderId = one] : one \in Sample(4) }
        \cup { [ZeroQuoteMarketPreTransparencyInformationMessage EXCEPT !.secondaryOrderId2 = one] : one \in Sample(4) }
        \cup { [ZeroQuoteMarketPreTransparencyInformationMessage EXCEPT !.priority = one] : one \in Sample(4) }
        \cup { [ZeroQuoteMarketPreTransparencyInformationMessage EXCEPT !.price = one] : one \in Sample(8) }
        \cup { [ZeroQuoteMarketPreTransparencyInformationMessage EXCEPT !.displayQty = one] : one \in Sample(4) }
        \cup { [ZeroQuoteMarketPreTransparencyInformationMessage EXCEPT !.priority2 = one] : one \in Sample(4) }
        \cup { [ZeroQuoteMarketPreTransparencyInformationMessage EXCEPT !.price2 = one] : one \in Sample(8) }
        \cup { [ZeroQuoteMarketPreTransparencyInformationMessage EXCEPT !.displayQty2 = one] : one \in Sample(4) }

(***************************************************************************)
(* Order Cancellation Market Member Message: 24 bytes                      *)
(***************************************************************************)

OrderCancellationMarketMemberMessage ==
    [ sequenceNumber         : Sample(4),
      securityCode           : Sample(4),
      transactionDateAndTime : Sample(8),
      secondaryOrderId       : Sample(4),
      entryDate              : Sample(4) ]

EncodeOrderCancellationMarketMemberMessage(message) ==
    message.sequenceNumber
        \o message.securityCode
        \o message.transactionDateAndTime
        \o message.secondaryOrderId
        \o message.entryDate

DecodeOrderCancellationMarketMemberMessage(bytes) ==
    LET sequenceNumber == ReadBytes(bytes, 4) IN IF ~sequenceNumber.ok THEN Fail ELSE
    LET securityCode == ReadBytes(sequenceNumber.rest, 4) IN IF ~securityCode.ok THEN Fail ELSE
    LET transactionDateAndTime == ReadBytes(securityCode.rest, 8) IN IF ~transactionDateAndTime.ok THEN Fail ELSE
    LET secondaryOrderId == ReadBytes(transactionDateAndTime.rest, 4) IN IF ~secondaryOrderId.ok THEN Fail ELSE
    LET entryDate == ReadBytes(secondaryOrderId.rest, 4) IN IF ~entryDate.ok THEN Fail ELSE
    Ok([ sequenceNumber         |-> sequenceNumber.value,
         securityCode           |-> securityCode.value,
         transactionDateAndTime |-> transactionDateAndTime.value,
         secondaryOrderId       |-> secondaryOrderId.value,
         entryDate              |-> entryDate.value ], entryDate.rest)

ZeroOrderCancellationMarketMemberMessage ==
    [ sequenceNumber         |-> [i \in 1 .. 4 |-> 0],
      securityCode           |-> [i \in 1 .. 4 |-> 0],
      transactionDateAndTime |-> [i \in 1 .. 8 |-> 0],
      secondaryOrderId       |-> [i \in 1 .. 4 |-> 0],
      entryDate              |-> [i \in 1 .. 4 |-> 0] ]

(* Order Cancellation Market Member Message at zero, then each field in turn at the values it is checked at *)
CheckedOrderCancellationMarketMemberMessage ==
    { ZeroOrderCancellationMarketMemberMessage }
        \cup { [ZeroOrderCancellationMarketMemberMessage EXCEPT !.sequenceNumber = one] : one \in Sample(4) }
        \cup { [ZeroOrderCancellationMarketMemberMessage EXCEPT !.securityCode = one] : one \in Sample(4) }
        \cup { [ZeroOrderCancellationMarketMemberMessage EXCEPT !.transactionDateAndTime = one] : one \in Sample(8) }
        \cup { [ZeroOrderCancellationMarketMemberMessage EXCEPT !.secondaryOrderId = one] : one \in Sample(4) }
        \cup { [ZeroOrderCancellationMarketMemberMessage EXCEPT !.entryDate = one] : one \in Sample(4) }

(***************************************************************************)
(* Quote Cancellation Market Member Message: 24 bytes                      *)
(***************************************************************************)

QuoteCancellationMarketMemberMessage ==
    [ sequenceNumber         : Sample(4),
      securityCode           : Sample(4),
      transactionDateAndTime : Sample(8),
      secondaryOrderId       : Sample(4),
      secondaryOrderId2      : Sample(4) ]

EncodeQuoteCancellationMarketMemberMessage(message) ==
    message.sequenceNumber
        \o message.securityCode
        \o message.transactionDateAndTime
        \o message.secondaryOrderId
        \o message.secondaryOrderId2

DecodeQuoteCancellationMarketMemberMessage(bytes) ==
    LET sequenceNumber == ReadBytes(bytes, 4) IN IF ~sequenceNumber.ok THEN Fail ELSE
    LET securityCode == ReadBytes(sequenceNumber.rest, 4) IN IF ~securityCode.ok THEN Fail ELSE
    LET transactionDateAndTime == ReadBytes(securityCode.rest, 8) IN IF ~transactionDateAndTime.ok THEN Fail ELSE
    LET secondaryOrderId == ReadBytes(transactionDateAndTime.rest, 4) IN IF ~secondaryOrderId.ok THEN Fail ELSE
    LET secondaryOrderId2 == ReadBytes(secondaryOrderId.rest, 4) IN IF ~secondaryOrderId2.ok THEN Fail ELSE
    Ok([ sequenceNumber         |-> sequenceNumber.value,
         securityCode           |-> securityCode.value,
         transactionDateAndTime |-> transactionDateAndTime.value,
         secondaryOrderId       |-> secondaryOrderId.value,
         secondaryOrderId2      |-> secondaryOrderId2.value ], secondaryOrderId2.rest)

ZeroQuoteCancellationMarketMemberMessage ==
    [ sequenceNumber         |-> [i \in 1 .. 4 |-> 0],
      securityCode           |-> [i \in 1 .. 4 |-> 0],
      transactionDateAndTime |-> [i \in 1 .. 8 |-> 0],
      secondaryOrderId       |-> [i \in 1 .. 4 |-> 0],
      secondaryOrderId2      |-> [i \in 1 .. 4 |-> 0] ]

(* Quote Cancellation Market Member Message at zero, then each field in turn at the values it is checked at *)
CheckedQuoteCancellationMarketMemberMessage ==
    { ZeroQuoteCancellationMarketMemberMessage }
        \cup { [ZeroQuoteCancellationMarketMemberMessage EXCEPT !.sequenceNumber = one] : one \in Sample(4) }
        \cup { [ZeroQuoteCancellationMarketMemberMessage EXCEPT !.securityCode = one] : one \in Sample(4) }
        \cup { [ZeroQuoteCancellationMarketMemberMessage EXCEPT !.transactionDateAndTime = one] : one \in Sample(8) }
        \cup { [ZeroQuoteCancellationMarketMemberMessage EXCEPT !.secondaryOrderId = one] : one \in Sample(4) }
        \cup { [ZeroQuoteCancellationMarketMemberMessage EXCEPT !.secondaryOrderId2 = one] : one \in Sample(4) }

(***************************************************************************)
(* Trade Market Post Transparency Information Top Of Book Message: 54      *)
(* bytes                                                                   *)
(***************************************************************************)

TradeMarketPostTransparencyInformationTopOfBookMessage ==
    [ sequenceNumber         : Sample(4),
      securityCode           : Sample(4),
      transactionDateAndTime : Sample(8),
      marketSegmentId        : Sample(4),
      tradingSessionId       : Sample(1),
      trdMatchId             : Sample(4),
      tradeType              : Sample(1),
      lastPx                 : Sample(8),
      lastQty                : Sample(4),
      grossTradeAmt          : Sample(8),
      designation            : Sample(1),
      marketMechanism        : Sample(1),
      algoFlag               : Sample(1),
      transactionCategory    : Sample(1),
      strategyTrdMatchId     : Sample(4) ]

EncodeTradeMarketPostTransparencyInformationTopOfBookMessage(message) ==
    message.sequenceNumber
        \o message.securityCode
        \o message.transactionDateAndTime
        \o message.marketSegmentId
        \o message.tradingSessionId
        \o message.trdMatchId
        \o message.tradeType
        \o message.lastPx
        \o message.lastQty
        \o message.grossTradeAmt
        \o message.designation
        \o message.marketMechanism
        \o message.algoFlag
        \o message.transactionCategory
        \o message.strategyTrdMatchId

DecodeTradeMarketPostTransparencyInformationTopOfBookMessage(bytes) ==
    LET sequenceNumber == ReadBytes(bytes, 4) IN IF ~sequenceNumber.ok THEN Fail ELSE
    LET securityCode == ReadBytes(sequenceNumber.rest, 4) IN IF ~securityCode.ok THEN Fail ELSE
    LET transactionDateAndTime == ReadBytes(securityCode.rest, 8) IN IF ~transactionDateAndTime.ok THEN Fail ELSE
    LET marketSegmentId == ReadBytes(transactionDateAndTime.rest, 4) IN IF ~marketSegmentId.ok THEN Fail ELSE
    LET tradingSessionId == ReadBytes(marketSegmentId.rest, 1) IN IF ~tradingSessionId.ok THEN Fail ELSE
    LET trdMatchId == ReadBytes(tradingSessionId.rest, 4) IN IF ~trdMatchId.ok THEN Fail ELSE
    LET tradeType == ReadBytes(trdMatchId.rest, 1) IN IF ~tradeType.ok THEN Fail ELSE
    LET lastPx == ReadBytes(tradeType.rest, 8) IN IF ~lastPx.ok THEN Fail ELSE
    LET lastQty == ReadBytes(lastPx.rest, 4) IN IF ~lastQty.ok THEN Fail ELSE
    LET grossTradeAmt == ReadBytes(lastQty.rest, 8) IN IF ~grossTradeAmt.ok THEN Fail ELSE
    LET designation == ReadBytes(grossTradeAmt.rest, 1) IN IF ~designation.ok THEN Fail ELSE
    LET marketMechanism == ReadBytes(designation.rest, 1) IN IF ~marketMechanism.ok THEN Fail ELSE
    LET algoFlag == ReadBytes(marketMechanism.rest, 1) IN IF ~algoFlag.ok THEN Fail ELSE
    LET transactionCategory == ReadBytes(algoFlag.rest, 1) IN IF ~transactionCategory.ok THEN Fail ELSE
    LET strategyTrdMatchId == ReadBytes(transactionCategory.rest, 4) IN IF ~strategyTrdMatchId.ok THEN Fail ELSE
    Ok([ sequenceNumber         |-> sequenceNumber.value,
         securityCode           |-> securityCode.value,
         transactionDateAndTime |-> transactionDateAndTime.value,
         marketSegmentId        |-> marketSegmentId.value,
         tradingSessionId       |-> tradingSessionId.value,
         trdMatchId             |-> trdMatchId.value,
         tradeType              |-> tradeType.value,
         lastPx                 |-> lastPx.value,
         lastQty                |-> lastQty.value,
         grossTradeAmt          |-> grossTradeAmt.value,
         designation            |-> designation.value,
         marketMechanism        |-> marketMechanism.value,
         algoFlag               |-> algoFlag.value,
         transactionCategory    |-> transactionCategory.value,
         strategyTrdMatchId     |-> strategyTrdMatchId.value ], strategyTrdMatchId.rest)

ZeroTradeMarketPostTransparencyInformationTopOfBookMessage ==
    [ sequenceNumber         |-> [i \in 1 .. 4 |-> 0],
      securityCode           |-> [i \in 1 .. 4 |-> 0],
      transactionDateAndTime |-> [i \in 1 .. 8 |-> 0],
      marketSegmentId        |-> [i \in 1 .. 4 |-> 0],
      tradingSessionId       |-> [i \in 1 .. 1 |-> 0],
      trdMatchId             |-> [i \in 1 .. 4 |-> 0],
      tradeType              |-> [i \in 1 .. 1 |-> 0],
      lastPx                 |-> [i \in 1 .. 8 |-> 0],
      lastQty                |-> [i \in 1 .. 4 |-> 0],
      grossTradeAmt          |-> [i \in 1 .. 8 |-> 0],
      designation            |-> [i \in 1 .. 1 |-> 0],
      marketMechanism        |-> [i \in 1 .. 1 |-> 0],
      algoFlag               |-> [i \in 1 .. 1 |-> 0],
      transactionCategory    |-> [i \in 1 .. 1 |-> 0],
      strategyTrdMatchId     |-> [i \in 1 .. 4 |-> 0] ]

(* Trade Market Post Transparency Information Top Of Book Message at zero, then each field in turn at the values it is checked at *)
CheckedTradeMarketPostTransparencyInformationTopOfBookMessage ==
    { ZeroTradeMarketPostTransparencyInformationTopOfBookMessage }
        \cup { [ZeroTradeMarketPostTransparencyInformationTopOfBookMessage EXCEPT !.sequenceNumber = one] : one \in Sample(4) }
        \cup { [ZeroTradeMarketPostTransparencyInformationTopOfBookMessage EXCEPT !.securityCode = one] : one \in Sample(4) }
        \cup { [ZeroTradeMarketPostTransparencyInformationTopOfBookMessage EXCEPT !.transactionDateAndTime = one] : one \in Sample(8) }
        \cup { [ZeroTradeMarketPostTransparencyInformationTopOfBookMessage EXCEPT !.marketSegmentId = one] : one \in Sample(4) }
        \cup { [ZeroTradeMarketPostTransparencyInformationTopOfBookMessage EXCEPT !.tradingSessionId = one] : one \in Sample(1) }
        \cup { [ZeroTradeMarketPostTransparencyInformationTopOfBookMessage EXCEPT !.trdMatchId = one] : one \in Sample(4) }
        \cup { [ZeroTradeMarketPostTransparencyInformationTopOfBookMessage EXCEPT !.tradeType = one] : one \in Sample(1) }
        \cup { [ZeroTradeMarketPostTransparencyInformationTopOfBookMessage EXCEPT !.lastPx = one] : one \in Sample(8) }
        \cup { [ZeroTradeMarketPostTransparencyInformationTopOfBookMessage EXCEPT !.lastQty = one] : one \in Sample(4) }
        \cup { [ZeroTradeMarketPostTransparencyInformationTopOfBookMessage EXCEPT !.grossTradeAmt = one] : one \in Sample(8) }
        \cup { [ZeroTradeMarketPostTransparencyInformationTopOfBookMessage EXCEPT !.designation = one] : one \in Sample(1) }
        \cup { [ZeroTradeMarketPostTransparencyInformationTopOfBookMessage EXCEPT !.marketMechanism = one] : one \in Sample(1) }
        \cup { [ZeroTradeMarketPostTransparencyInformationTopOfBookMessage EXCEPT !.algoFlag = one] : one \in Sample(1) }
        \cup { [ZeroTradeMarketPostTransparencyInformationTopOfBookMessage EXCEPT !.transactionCategory = one] : one \in Sample(1) }
        \cup { [ZeroTradeMarketPostTransparencyInformationTopOfBookMessage EXCEPT !.strategyTrdMatchId = one] : one \in Sample(4) }

(***************************************************************************)
(* Trade Trade Amendment Or Cancellation Message: 89 bytes                 *)
(***************************************************************************)

TradeTradeAmendmentOrCancellationMessage ==
    [ sequenceNumber              : Sample(4),
      securityCode                : Sample(4),
      transactionDateAndTime      : Sample(8),
      marketSegmentId             : Sample(4),
      tradingSessionId            : Sample(1),
      trdMatchId                  : Sample(4),
      tradeType                   : Sample(1),
      lastPx                      : Sample(8),
      lastQty                     : Sample(4),
      grossTradeAmt               : Sample(8),
      designation                 : Sample(1),
      marketMechanism             : Sample(1),
      algoFlag                    : Sample(1),
      transactionCategory         : Sample(1),
      strategyTrdMatchId          : Sample(4),
      lastChangeFlag              : Sample(1),
      bencRfptFlag                : Sample(1),
      tradePriceCondition         : Sample(1),
      preTradeTransparencyWaiver  : Sample(1),
      deferralWaiver              : Sample(1),
      postDeferralPublicationType : Sample(1),
      publishDateAndTime          : Sample(8),
      tradeDate                   : Sample(8),
      tradeSessionDate            : Sample(4),
      amendedTradeType            : Sample(1),
      execRefId                   : Sample(4),
      amendedTradeDate            : Sample(4) ]

EncodeTradeTradeAmendmentOrCancellationMessage(message) ==
    message.sequenceNumber
        \o message.securityCode
        \o message.transactionDateAndTime
        \o message.marketSegmentId
        \o message.tradingSessionId
        \o message.trdMatchId
        \o message.tradeType
        \o message.lastPx
        \o message.lastQty
        \o message.grossTradeAmt
        \o message.designation
        \o message.marketMechanism
        \o message.algoFlag
        \o message.transactionCategory
        \o message.strategyTrdMatchId
        \o message.lastChangeFlag
        \o message.bencRfptFlag
        \o message.tradePriceCondition
        \o message.preTradeTransparencyWaiver
        \o message.deferralWaiver
        \o message.postDeferralPublicationType
        \o message.publishDateAndTime
        \o message.tradeDate
        \o message.tradeSessionDate
        \o message.amendedTradeType
        \o message.execRefId
        \o message.amendedTradeDate

DecodeTradeTradeAmendmentOrCancellationMessage(bytes) ==
    LET sequenceNumber == ReadBytes(bytes, 4) IN IF ~sequenceNumber.ok THEN Fail ELSE
    LET securityCode == ReadBytes(sequenceNumber.rest, 4) IN IF ~securityCode.ok THEN Fail ELSE
    LET transactionDateAndTime == ReadBytes(securityCode.rest, 8) IN IF ~transactionDateAndTime.ok THEN Fail ELSE
    LET marketSegmentId == ReadBytes(transactionDateAndTime.rest, 4) IN IF ~marketSegmentId.ok THEN Fail ELSE
    LET tradingSessionId == ReadBytes(marketSegmentId.rest, 1) IN IF ~tradingSessionId.ok THEN Fail ELSE
    LET trdMatchId == ReadBytes(tradingSessionId.rest, 4) IN IF ~trdMatchId.ok THEN Fail ELSE
    LET tradeType == ReadBytes(trdMatchId.rest, 1) IN IF ~tradeType.ok THEN Fail ELSE
    LET lastPx == ReadBytes(tradeType.rest, 8) IN IF ~lastPx.ok THEN Fail ELSE
    LET lastQty == ReadBytes(lastPx.rest, 4) IN IF ~lastQty.ok THEN Fail ELSE
    LET grossTradeAmt == ReadBytes(lastQty.rest, 8) IN IF ~grossTradeAmt.ok THEN Fail ELSE
    LET designation == ReadBytes(grossTradeAmt.rest, 1) IN IF ~designation.ok THEN Fail ELSE
    LET marketMechanism == ReadBytes(designation.rest, 1) IN IF ~marketMechanism.ok THEN Fail ELSE
    LET algoFlag == ReadBytes(marketMechanism.rest, 1) IN IF ~algoFlag.ok THEN Fail ELSE
    LET transactionCategory == ReadBytes(algoFlag.rest, 1) IN IF ~transactionCategory.ok THEN Fail ELSE
    LET strategyTrdMatchId == ReadBytes(transactionCategory.rest, 4) IN IF ~strategyTrdMatchId.ok THEN Fail ELSE
    LET lastChangeFlag == ReadBytes(strategyTrdMatchId.rest, 1) IN IF ~lastChangeFlag.ok THEN Fail ELSE
    LET bencRfptFlag == ReadBytes(lastChangeFlag.rest, 1) IN IF ~bencRfptFlag.ok THEN Fail ELSE
    LET tradePriceCondition == ReadBytes(bencRfptFlag.rest, 1) IN IF ~tradePriceCondition.ok THEN Fail ELSE
    LET preTradeTransparencyWaiver == ReadBytes(tradePriceCondition.rest, 1) IN IF ~preTradeTransparencyWaiver.ok THEN Fail ELSE
    LET deferralWaiver == ReadBytes(preTradeTransparencyWaiver.rest, 1) IN IF ~deferralWaiver.ok THEN Fail ELSE
    LET postDeferralPublicationType == ReadBytes(deferralWaiver.rest, 1) IN IF ~postDeferralPublicationType.ok THEN Fail ELSE
    LET publishDateAndTime == ReadBytes(postDeferralPublicationType.rest, 8) IN IF ~publishDateAndTime.ok THEN Fail ELSE
    LET tradeDate == ReadBytes(publishDateAndTime.rest, 8) IN IF ~tradeDate.ok THEN Fail ELSE
    LET tradeSessionDate == ReadBytes(tradeDate.rest, 4) IN IF ~tradeSessionDate.ok THEN Fail ELSE
    LET amendedTradeType == ReadBytes(tradeSessionDate.rest, 1) IN IF ~amendedTradeType.ok THEN Fail ELSE
    LET execRefId == ReadBytes(amendedTradeType.rest, 4) IN IF ~execRefId.ok THEN Fail ELSE
    LET amendedTradeDate == ReadBytes(execRefId.rest, 4) IN IF ~amendedTradeDate.ok THEN Fail ELSE
    Ok([ sequenceNumber              |-> sequenceNumber.value,
         securityCode                |-> securityCode.value,
         transactionDateAndTime      |-> transactionDateAndTime.value,
         marketSegmentId             |-> marketSegmentId.value,
         tradingSessionId            |-> tradingSessionId.value,
         trdMatchId                  |-> trdMatchId.value,
         tradeType                   |-> tradeType.value,
         lastPx                      |-> lastPx.value,
         lastQty                     |-> lastQty.value,
         grossTradeAmt               |-> grossTradeAmt.value,
         designation                 |-> designation.value,
         marketMechanism             |-> marketMechanism.value,
         algoFlag                    |-> algoFlag.value,
         transactionCategory         |-> transactionCategory.value,
         strategyTrdMatchId          |-> strategyTrdMatchId.value,
         lastChangeFlag              |-> lastChangeFlag.value,
         bencRfptFlag                |-> bencRfptFlag.value,
         tradePriceCondition         |-> tradePriceCondition.value,
         preTradeTransparencyWaiver  |-> preTradeTransparencyWaiver.value,
         deferralWaiver              |-> deferralWaiver.value,
         postDeferralPublicationType |-> postDeferralPublicationType.value,
         publishDateAndTime          |-> publishDateAndTime.value,
         tradeDate                   |-> tradeDate.value,
         tradeSessionDate            |-> tradeSessionDate.value,
         amendedTradeType            |-> amendedTradeType.value,
         execRefId                   |-> execRefId.value,
         amendedTradeDate            |-> amendedTradeDate.value ], amendedTradeDate.rest)

ZeroTradeTradeAmendmentOrCancellationMessage ==
    [ sequenceNumber              |-> [i \in 1 .. 4 |-> 0],
      securityCode                |-> [i \in 1 .. 4 |-> 0],
      transactionDateAndTime      |-> [i \in 1 .. 8 |-> 0],
      marketSegmentId             |-> [i \in 1 .. 4 |-> 0],
      tradingSessionId            |-> [i \in 1 .. 1 |-> 0],
      trdMatchId                  |-> [i \in 1 .. 4 |-> 0],
      tradeType                   |-> [i \in 1 .. 1 |-> 0],
      lastPx                      |-> [i \in 1 .. 8 |-> 0],
      lastQty                     |-> [i \in 1 .. 4 |-> 0],
      grossTradeAmt               |-> [i \in 1 .. 8 |-> 0],
      designation                 |-> [i \in 1 .. 1 |-> 0],
      marketMechanism             |-> [i \in 1 .. 1 |-> 0],
      algoFlag                    |-> [i \in 1 .. 1 |-> 0],
      transactionCategory         |-> [i \in 1 .. 1 |-> 0],
      strategyTrdMatchId          |-> [i \in 1 .. 4 |-> 0],
      lastChangeFlag              |-> [i \in 1 .. 1 |-> 0],
      bencRfptFlag                |-> [i \in 1 .. 1 |-> 0],
      tradePriceCondition         |-> [i \in 1 .. 1 |-> 0],
      preTradeTransparencyWaiver  |-> [i \in 1 .. 1 |-> 0],
      deferralWaiver              |-> [i \in 1 .. 1 |-> 0],
      postDeferralPublicationType |-> [i \in 1 .. 1 |-> 0],
      publishDateAndTime          |-> [i \in 1 .. 8 |-> 0],
      tradeDate                   |-> [i \in 1 .. 8 |-> 0],
      tradeSessionDate            |-> [i \in 1 .. 4 |-> 0],
      amendedTradeType            |-> [i \in 1 .. 1 |-> 0],
      execRefId                   |-> [i \in 1 .. 4 |-> 0],
      amendedTradeDate            |-> [i \in 1 .. 4 |-> 0] ]

(* Trade Trade Amendment Or Cancellation Message at zero, then each field in turn at the values it is checked at *)
CheckedTradeTradeAmendmentOrCancellationMessage ==
    { ZeroTradeTradeAmendmentOrCancellationMessage }
        \cup { [ZeroTradeTradeAmendmentOrCancellationMessage EXCEPT !.sequenceNumber = one] : one \in Sample(4) }
        \cup { [ZeroTradeTradeAmendmentOrCancellationMessage EXCEPT !.securityCode = one] : one \in Sample(4) }
        \cup { [ZeroTradeTradeAmendmentOrCancellationMessage EXCEPT !.transactionDateAndTime = one] : one \in Sample(8) }
        \cup { [ZeroTradeTradeAmendmentOrCancellationMessage EXCEPT !.marketSegmentId = one] : one \in Sample(4) }
        \cup { [ZeroTradeTradeAmendmentOrCancellationMessage EXCEPT !.tradingSessionId = one] : one \in Sample(1) }
        \cup { [ZeroTradeTradeAmendmentOrCancellationMessage EXCEPT !.trdMatchId = one] : one \in Sample(4) }
        \cup { [ZeroTradeTradeAmendmentOrCancellationMessage EXCEPT !.tradeType = one] : one \in Sample(1) }
        \cup { [ZeroTradeTradeAmendmentOrCancellationMessage EXCEPT !.lastPx = one] : one \in Sample(8) }
        \cup { [ZeroTradeTradeAmendmentOrCancellationMessage EXCEPT !.lastQty = one] : one \in Sample(4) }
        \cup { [ZeroTradeTradeAmendmentOrCancellationMessage EXCEPT !.grossTradeAmt = one] : one \in Sample(8) }
        \cup { [ZeroTradeTradeAmendmentOrCancellationMessage EXCEPT !.designation = one] : one \in Sample(1) }
        \cup { [ZeroTradeTradeAmendmentOrCancellationMessage EXCEPT !.marketMechanism = one] : one \in Sample(1) }
        \cup { [ZeroTradeTradeAmendmentOrCancellationMessage EXCEPT !.algoFlag = one] : one \in Sample(1) }
        \cup { [ZeroTradeTradeAmendmentOrCancellationMessage EXCEPT !.transactionCategory = one] : one \in Sample(1) }
        \cup { [ZeroTradeTradeAmendmentOrCancellationMessage EXCEPT !.strategyTrdMatchId = one] : one \in Sample(4) }
        \cup { [ZeroTradeTradeAmendmentOrCancellationMessage EXCEPT !.lastChangeFlag = one] : one \in Sample(1) }
        \cup { [ZeroTradeTradeAmendmentOrCancellationMessage EXCEPT !.bencRfptFlag = one] : one \in Sample(1) }
        \cup { [ZeroTradeTradeAmendmentOrCancellationMessage EXCEPT !.tradePriceCondition = one] : one \in Sample(1) }
        \cup { [ZeroTradeTradeAmendmentOrCancellationMessage EXCEPT !.preTradeTransparencyWaiver = one] : one \in Sample(1) }
        \cup { [ZeroTradeTradeAmendmentOrCancellationMessage EXCEPT !.deferralWaiver = one] : one \in Sample(1) }
        \cup { [ZeroTradeTradeAmendmentOrCancellationMessage EXCEPT !.postDeferralPublicationType = one] : one \in Sample(1) }
        \cup { [ZeroTradeTradeAmendmentOrCancellationMessage EXCEPT !.publishDateAndTime = one] : one \in Sample(8) }
        \cup { [ZeroTradeTradeAmendmentOrCancellationMessage EXCEPT !.tradeDate = one] : one \in Sample(8) }
        \cup { [ZeroTradeTradeAmendmentOrCancellationMessage EXCEPT !.tradeSessionDate = one] : one \in Sample(4) }
        \cup { [ZeroTradeTradeAmendmentOrCancellationMessage EXCEPT !.amendedTradeType = one] : one \in Sample(1) }
        \cup { [ZeroTradeTradeAmendmentOrCancellationMessage EXCEPT !.execRefId = one] : one \in Sample(4) }
        \cup { [ZeroTradeTradeAmendmentOrCancellationMessage EXCEPT !.amendedTradeDate = one] : one \in Sample(4) }

(***************************************************************************)
(* Trade Market Post Transparency Information Full Depth Message: 104      *)
(* bytes                                                                   *)
(***************************************************************************)

TradeMarketPostTransparencyInformationFullDepthMessage ==
    [ sequenceNumber         : Sample(4),
      securityCode           : Sample(4),
      transactionDateAndTime : Sample(8),
      marketSegmentId        : Sample(4),
      tradingSessionId       : Sample(1),
      trdMatchId             : Sample(4),
      tradeType              : Sample(1),
      lastPx                 : Sample(8),
      lastQty                : Sample(4),
      grossTradeAmt          : Sample(8),
      designation            : Sample(1),
      marketMechanism        : Sample(1),
      algoFlag               : Sample(1),
      transactionCategory    : Sample(1),
      strategyTrdMatchId     : Sample(4),
      secondaryOrderId       : Sample(4),
      entryDate              : Sample(4),
      priority               : Sample(4),
      price                  : Sample(8),
      displayQty             : Sample(4),
      retailClFlag           : Sample(1),
      secondaryOrderId2      : Sample(4),
      entryDate2             : Sample(4),
      priority2              : Sample(4),
      price2                 : Sample(8),
      displayQty2            : Sample(4),
      retailClFlag2          : Sample(1) ]

EncodeTradeMarketPostTransparencyInformationFullDepthMessage(message) ==
    message.sequenceNumber
        \o message.securityCode
        \o message.transactionDateAndTime
        \o message.marketSegmentId
        \o message.tradingSessionId
        \o message.trdMatchId
        \o message.tradeType
        \o message.lastPx
        \o message.lastQty
        \o message.grossTradeAmt
        \o message.designation
        \o message.marketMechanism
        \o message.algoFlag
        \o message.transactionCategory
        \o message.strategyTrdMatchId
        \o message.secondaryOrderId
        \o message.entryDate
        \o message.priority
        \o message.price
        \o message.displayQty
        \o message.retailClFlag
        \o message.secondaryOrderId2
        \o message.entryDate2
        \o message.priority2
        \o message.price2
        \o message.displayQty2
        \o message.retailClFlag2

DecodeTradeMarketPostTransparencyInformationFullDepthMessage(bytes) ==
    LET sequenceNumber == ReadBytes(bytes, 4) IN IF ~sequenceNumber.ok THEN Fail ELSE
    LET securityCode == ReadBytes(sequenceNumber.rest, 4) IN IF ~securityCode.ok THEN Fail ELSE
    LET transactionDateAndTime == ReadBytes(securityCode.rest, 8) IN IF ~transactionDateAndTime.ok THEN Fail ELSE
    LET marketSegmentId == ReadBytes(transactionDateAndTime.rest, 4) IN IF ~marketSegmentId.ok THEN Fail ELSE
    LET tradingSessionId == ReadBytes(marketSegmentId.rest, 1) IN IF ~tradingSessionId.ok THEN Fail ELSE
    LET trdMatchId == ReadBytes(tradingSessionId.rest, 4) IN IF ~trdMatchId.ok THEN Fail ELSE
    LET tradeType == ReadBytes(trdMatchId.rest, 1) IN IF ~tradeType.ok THEN Fail ELSE
    LET lastPx == ReadBytes(tradeType.rest, 8) IN IF ~lastPx.ok THEN Fail ELSE
    LET lastQty == ReadBytes(lastPx.rest, 4) IN IF ~lastQty.ok THEN Fail ELSE
    LET grossTradeAmt == ReadBytes(lastQty.rest, 8) IN IF ~grossTradeAmt.ok THEN Fail ELSE
    LET designation == ReadBytes(grossTradeAmt.rest, 1) IN IF ~designation.ok THEN Fail ELSE
    LET marketMechanism == ReadBytes(designation.rest, 1) IN IF ~marketMechanism.ok THEN Fail ELSE
    LET algoFlag == ReadBytes(marketMechanism.rest, 1) IN IF ~algoFlag.ok THEN Fail ELSE
    LET transactionCategory == ReadBytes(algoFlag.rest, 1) IN IF ~transactionCategory.ok THEN Fail ELSE
    LET strategyTrdMatchId == ReadBytes(transactionCategory.rest, 4) IN IF ~strategyTrdMatchId.ok THEN Fail ELSE
    LET secondaryOrderId == ReadBytes(strategyTrdMatchId.rest, 4) IN IF ~secondaryOrderId.ok THEN Fail ELSE
    LET entryDate == ReadBytes(secondaryOrderId.rest, 4) IN IF ~entryDate.ok THEN Fail ELSE
    LET priority == ReadBytes(entryDate.rest, 4) IN IF ~priority.ok THEN Fail ELSE
    LET price == ReadBytes(priority.rest, 8) IN IF ~price.ok THEN Fail ELSE
    LET displayQty == ReadBytes(price.rest, 4) IN IF ~displayQty.ok THEN Fail ELSE
    LET retailClFlag == ReadBytes(displayQty.rest, 1) IN IF ~retailClFlag.ok THEN Fail ELSE
    LET secondaryOrderId2 == ReadBytes(retailClFlag.rest, 4) IN IF ~secondaryOrderId2.ok THEN Fail ELSE
    LET entryDate2 == ReadBytes(secondaryOrderId2.rest, 4) IN IF ~entryDate2.ok THEN Fail ELSE
    LET priority2 == ReadBytes(entryDate2.rest, 4) IN IF ~priority2.ok THEN Fail ELSE
    LET price2 == ReadBytes(priority2.rest, 8) IN IF ~price2.ok THEN Fail ELSE
    LET displayQty2 == ReadBytes(price2.rest, 4) IN IF ~displayQty2.ok THEN Fail ELSE
    LET retailClFlag2 == ReadBytes(displayQty2.rest, 1) IN IF ~retailClFlag2.ok THEN Fail ELSE
    Ok([ sequenceNumber         |-> sequenceNumber.value,
         securityCode           |-> securityCode.value,
         transactionDateAndTime |-> transactionDateAndTime.value,
         marketSegmentId        |-> marketSegmentId.value,
         tradingSessionId       |-> tradingSessionId.value,
         trdMatchId             |-> trdMatchId.value,
         tradeType              |-> tradeType.value,
         lastPx                 |-> lastPx.value,
         lastQty                |-> lastQty.value,
         grossTradeAmt          |-> grossTradeAmt.value,
         designation            |-> designation.value,
         marketMechanism        |-> marketMechanism.value,
         algoFlag               |-> algoFlag.value,
         transactionCategory    |-> transactionCategory.value,
         strategyTrdMatchId     |-> strategyTrdMatchId.value,
         secondaryOrderId       |-> secondaryOrderId.value,
         entryDate              |-> entryDate.value,
         priority               |-> priority.value,
         price                  |-> price.value,
         displayQty             |-> displayQty.value,
         retailClFlag           |-> retailClFlag.value,
         secondaryOrderId2      |-> secondaryOrderId2.value,
         entryDate2             |-> entryDate2.value,
         priority2              |-> priority2.value,
         price2                 |-> price2.value,
         displayQty2            |-> displayQty2.value,
         retailClFlag2          |-> retailClFlag2.value ], retailClFlag2.rest)

ZeroTradeMarketPostTransparencyInformationFullDepthMessage ==
    [ sequenceNumber         |-> [i \in 1 .. 4 |-> 0],
      securityCode           |-> [i \in 1 .. 4 |-> 0],
      transactionDateAndTime |-> [i \in 1 .. 8 |-> 0],
      marketSegmentId        |-> [i \in 1 .. 4 |-> 0],
      tradingSessionId       |-> [i \in 1 .. 1 |-> 0],
      trdMatchId             |-> [i \in 1 .. 4 |-> 0],
      tradeType              |-> [i \in 1 .. 1 |-> 0],
      lastPx                 |-> [i \in 1 .. 8 |-> 0],
      lastQty                |-> [i \in 1 .. 4 |-> 0],
      grossTradeAmt          |-> [i \in 1 .. 8 |-> 0],
      designation            |-> [i \in 1 .. 1 |-> 0],
      marketMechanism        |-> [i \in 1 .. 1 |-> 0],
      algoFlag               |-> [i \in 1 .. 1 |-> 0],
      transactionCategory    |-> [i \in 1 .. 1 |-> 0],
      strategyTrdMatchId     |-> [i \in 1 .. 4 |-> 0],
      secondaryOrderId       |-> [i \in 1 .. 4 |-> 0],
      entryDate              |-> [i \in 1 .. 4 |-> 0],
      priority               |-> [i \in 1 .. 4 |-> 0],
      price                  |-> [i \in 1 .. 8 |-> 0],
      displayQty             |-> [i \in 1 .. 4 |-> 0],
      retailClFlag           |-> [i \in 1 .. 1 |-> 0],
      secondaryOrderId2      |-> [i \in 1 .. 4 |-> 0],
      entryDate2             |-> [i \in 1 .. 4 |-> 0],
      priority2              |-> [i \in 1 .. 4 |-> 0],
      price2                 |-> [i \in 1 .. 8 |-> 0],
      displayQty2            |-> [i \in 1 .. 4 |-> 0],
      retailClFlag2          |-> [i \in 1 .. 1 |-> 0] ]

(* Trade Market Post Transparency Information Full Depth Message at zero, then each field in turn at the values it is checked at *)
CheckedTradeMarketPostTransparencyInformationFullDepthMessage ==
    { ZeroTradeMarketPostTransparencyInformationFullDepthMessage }
        \cup { [ZeroTradeMarketPostTransparencyInformationFullDepthMessage EXCEPT !.sequenceNumber = one] : one \in Sample(4) }
        \cup { [ZeroTradeMarketPostTransparencyInformationFullDepthMessage EXCEPT !.securityCode = one] : one \in Sample(4) }
        \cup { [ZeroTradeMarketPostTransparencyInformationFullDepthMessage EXCEPT !.transactionDateAndTime = one] : one \in Sample(8) }
        \cup { [ZeroTradeMarketPostTransparencyInformationFullDepthMessage EXCEPT !.marketSegmentId = one] : one \in Sample(4) }
        \cup { [ZeroTradeMarketPostTransparencyInformationFullDepthMessage EXCEPT !.tradingSessionId = one] : one \in Sample(1) }
        \cup { [ZeroTradeMarketPostTransparencyInformationFullDepthMessage EXCEPT !.trdMatchId = one] : one \in Sample(4) }
        \cup { [ZeroTradeMarketPostTransparencyInformationFullDepthMessage EXCEPT !.tradeType = one] : one \in Sample(1) }
        \cup { [ZeroTradeMarketPostTransparencyInformationFullDepthMessage EXCEPT !.lastPx = one] : one \in Sample(8) }
        \cup { [ZeroTradeMarketPostTransparencyInformationFullDepthMessage EXCEPT !.lastQty = one] : one \in Sample(4) }
        \cup { [ZeroTradeMarketPostTransparencyInformationFullDepthMessage EXCEPT !.grossTradeAmt = one] : one \in Sample(8) }
        \cup { [ZeroTradeMarketPostTransparencyInformationFullDepthMessage EXCEPT !.designation = one] : one \in Sample(1) }
        \cup { [ZeroTradeMarketPostTransparencyInformationFullDepthMessage EXCEPT !.marketMechanism = one] : one \in Sample(1) }
        \cup { [ZeroTradeMarketPostTransparencyInformationFullDepthMessage EXCEPT !.algoFlag = one] : one \in Sample(1) }
        \cup { [ZeroTradeMarketPostTransparencyInformationFullDepthMessage EXCEPT !.transactionCategory = one] : one \in Sample(1) }
        \cup { [ZeroTradeMarketPostTransparencyInformationFullDepthMessage EXCEPT !.strategyTrdMatchId = one] : one \in Sample(4) }
        \cup { [ZeroTradeMarketPostTransparencyInformationFullDepthMessage EXCEPT !.secondaryOrderId = one] : one \in Sample(4) }
        \cup { [ZeroTradeMarketPostTransparencyInformationFullDepthMessage EXCEPT !.entryDate = one] : one \in Sample(4) }
        \cup { [ZeroTradeMarketPostTransparencyInformationFullDepthMessage EXCEPT !.priority = one] : one \in Sample(4) }
        \cup { [ZeroTradeMarketPostTransparencyInformationFullDepthMessage EXCEPT !.price = one] : one \in Sample(8) }
        \cup { [ZeroTradeMarketPostTransparencyInformationFullDepthMessage EXCEPT !.displayQty = one] : one \in Sample(4) }
        \cup { [ZeroTradeMarketPostTransparencyInformationFullDepthMessage EXCEPT !.retailClFlag = one] : one \in Sample(1) }
        \cup { [ZeroTradeMarketPostTransparencyInformationFullDepthMessage EXCEPT !.secondaryOrderId2 = one] : one \in Sample(4) }
        \cup { [ZeroTradeMarketPostTransparencyInformationFullDepthMessage EXCEPT !.entryDate2 = one] : one \in Sample(4) }
        \cup { [ZeroTradeMarketPostTransparencyInformationFullDepthMessage EXCEPT !.priority2 = one] : one \in Sample(4) }
        \cup { [ZeroTradeMarketPostTransparencyInformationFullDepthMessage EXCEPT !.price2 = one] : one \in Sample(8) }
        \cup { [ZeroTradeMarketPostTransparencyInformationFullDepthMessage EXCEPT !.displayQty2 = one] : one \in Sample(4) }
        \cup { [ZeroTradeMarketPostTransparencyInformationFullDepthMessage EXCEPT !.retailClFlag2 = one] : one \in Sample(1) }

(***************************************************************************)
(* Indication Of Interest Message: 36 bytes                                *)
(***************************************************************************)

IndicationOfInterestMessage ==
    [ sequenceNumber         : Sample(4),
      securityCode           : Sample(4),
      transactionDateAndTime : Sample(8),
      ioiid                  : Sample(4),
      ioiTransType           : Sample(1),
      side                   : Sample(1),
      ioiQty                 : Sample(4),
      ioiPrice               : Sample(8),
      ioiQltyInd             : Sample(1),
      tradingSessionId       : Sample(1) ]

EncodeIndicationOfInterestMessage(message) ==
    message.sequenceNumber
        \o message.securityCode
        \o message.transactionDateAndTime
        \o message.ioiid
        \o message.ioiTransType
        \o message.side
        \o message.ioiQty
        \o message.ioiPrice
        \o message.ioiQltyInd
        \o message.tradingSessionId

DecodeIndicationOfInterestMessage(bytes) ==
    LET sequenceNumber == ReadBytes(bytes, 4) IN IF ~sequenceNumber.ok THEN Fail ELSE
    LET securityCode == ReadBytes(sequenceNumber.rest, 4) IN IF ~securityCode.ok THEN Fail ELSE
    LET transactionDateAndTime == ReadBytes(securityCode.rest, 8) IN IF ~transactionDateAndTime.ok THEN Fail ELSE
    LET ioiid == ReadBytes(transactionDateAndTime.rest, 4) IN IF ~ioiid.ok THEN Fail ELSE
    LET ioiTransType == ReadBytes(ioiid.rest, 1) IN IF ~ioiTransType.ok THEN Fail ELSE
    LET side == ReadBytes(ioiTransType.rest, 1) IN IF ~side.ok THEN Fail ELSE
    LET ioiQty == ReadBytes(side.rest, 4) IN IF ~ioiQty.ok THEN Fail ELSE
    LET ioiPrice == ReadBytes(ioiQty.rest, 8) IN IF ~ioiPrice.ok THEN Fail ELSE
    LET ioiQltyInd == ReadBytes(ioiPrice.rest, 1) IN IF ~ioiQltyInd.ok THEN Fail ELSE
    LET tradingSessionId == ReadBytes(ioiQltyInd.rest, 1) IN IF ~tradingSessionId.ok THEN Fail ELSE
    Ok([ sequenceNumber         |-> sequenceNumber.value,
         securityCode           |-> securityCode.value,
         transactionDateAndTime |-> transactionDateAndTime.value,
         ioiid                  |-> ioiid.value,
         ioiTransType           |-> ioiTransType.value,
         side                   |-> side.value,
         ioiQty                 |-> ioiQty.value,
         ioiPrice               |-> ioiPrice.value,
         ioiQltyInd             |-> ioiQltyInd.value,
         tradingSessionId       |-> tradingSessionId.value ], tradingSessionId.rest)

ZeroIndicationOfInterestMessage ==
    [ sequenceNumber         |-> [i \in 1 .. 4 |-> 0],
      securityCode           |-> [i \in 1 .. 4 |-> 0],
      transactionDateAndTime |-> [i \in 1 .. 8 |-> 0],
      ioiid                  |-> [i \in 1 .. 4 |-> 0],
      ioiTransType           |-> [i \in 1 .. 1 |-> 0],
      side                   |-> [i \in 1 .. 1 |-> 0],
      ioiQty                 |-> [i \in 1 .. 4 |-> 0],
      ioiPrice               |-> [i \in 1 .. 8 |-> 0],
      ioiQltyInd             |-> [i \in 1 .. 1 |-> 0],
      tradingSessionId       |-> [i \in 1 .. 1 |-> 0] ]

(* Indication Of Interest Message at zero, then each field in turn at the values it is checked at *)
CheckedIndicationOfInterestMessage ==
    { ZeroIndicationOfInterestMessage }
        \cup { [ZeroIndicationOfInterestMessage EXCEPT !.sequenceNumber = one] : one \in Sample(4) }
        \cup { [ZeroIndicationOfInterestMessage EXCEPT !.securityCode = one] : one \in Sample(4) }
        \cup { [ZeroIndicationOfInterestMessage EXCEPT !.transactionDateAndTime = one] : one \in Sample(8) }
        \cup { [ZeroIndicationOfInterestMessage EXCEPT !.ioiid = one] : one \in Sample(4) }
        \cup { [ZeroIndicationOfInterestMessage EXCEPT !.ioiTransType = one] : one \in Sample(1) }
        \cup { [ZeroIndicationOfInterestMessage EXCEPT !.side = one] : one \in Sample(1) }
        \cup { [ZeroIndicationOfInterestMessage EXCEPT !.ioiQty = one] : one \in Sample(4) }
        \cup { [ZeroIndicationOfInterestMessage EXCEPT !.ioiPrice = one] : one \in Sample(8) }
        \cup { [ZeroIndicationOfInterestMessage EXCEPT !.ioiQltyInd = one] : one \in Sample(1) }
        \cup { [ZeroIndicationOfInterestMessage EXCEPT !.tradingSessionId = one] : one \in Sample(1) }

(***************************************************************************)
(* Rfq Market Pre Transparency Information Message: 189 bytes              *)
(***************************************************************************)

RfqMarketPreTransparencyInformationMessage ==
    [ sequenceNumber         : Sample(4),
      rfqid                  : Sample(4),
      tradingSessionId       : Sample(1),
      securityCode           : Sample(4),
      transactionDateAndTime : Sample(8),
      midBuyPrice            : Sample(8),
      midBuyVolume           : Sample(4),
      buyRfQsNumber          : Sample(2),
      midSellPrice           : Sample(8),
      midSellVolume          : Sample(4),
      sellRfQsNumber         : Sample(2),
      bidOrders1             : Sample(2),
      bidSize1               : Sample(4),
      bidPx1                 : Sample(8),
      askOrders1             : Sample(2),
      askSize1               : Sample(4),
      askPx1                 : Sample(8),
      bidOrders2             : Sample(2),
      bidSize2               : Sample(4),
      bidPx2                 : Sample(8),
      askOrders2             : Sample(2),
      askSize2               : Sample(4),
      askPx2                 : Sample(8),
      bidOrders3             : Sample(2),
      bidSize3               : Sample(4),
      bidPx3                 : Sample(8),
      askOrders3             : Sample(2),
      askSize3               : Sample(4),
      askPx3                 : Sample(8),
      bidOrders4             : Sample(2),
      bidSize4               : Sample(4),
      bidPx4                 : Sample(8),
      askOrders4             : Sample(2),
      askSize4               : Sample(4),
      askPx4                 : Sample(8),
      bidOrders5             : Sample(2),
      bidSize5               : Sample(4),
      bidPx5                 : Sample(8),
      askOrders5             : Sample(2),
      askSize5               : Sample(4),
      askPx5                 : Sample(8) ]

EncodeRfqMarketPreTransparencyInformationMessage(message) ==
    message.sequenceNumber
        \o message.rfqid
        \o message.tradingSessionId
        \o message.securityCode
        \o message.transactionDateAndTime
        \o message.midBuyPrice
        \o message.midBuyVolume
        \o message.buyRfQsNumber
        \o message.midSellPrice
        \o message.midSellVolume
        \o message.sellRfQsNumber
        \o message.bidOrders1
        \o message.bidSize1
        \o message.bidPx1
        \o message.askOrders1
        \o message.askSize1
        \o message.askPx1
        \o message.bidOrders2
        \o message.bidSize2
        \o message.bidPx2
        \o message.askOrders2
        \o message.askSize2
        \o message.askPx2
        \o message.bidOrders3
        \o message.bidSize3
        \o message.bidPx3
        \o message.askOrders3
        \o message.askSize3
        \o message.askPx3
        \o message.bidOrders4
        \o message.bidSize4
        \o message.bidPx4
        \o message.askOrders4
        \o message.askSize4
        \o message.askPx4
        \o message.bidOrders5
        \o message.bidSize5
        \o message.bidPx5
        \o message.askOrders5
        \o message.askSize5
        \o message.askPx5

DecodeRfqMarketPreTransparencyInformationMessage(bytes) ==
    LET sequenceNumber == ReadBytes(bytes, 4) IN IF ~sequenceNumber.ok THEN Fail ELSE
    LET rfqid == ReadBytes(sequenceNumber.rest, 4) IN IF ~rfqid.ok THEN Fail ELSE
    LET tradingSessionId == ReadBytes(rfqid.rest, 1) IN IF ~tradingSessionId.ok THEN Fail ELSE
    LET securityCode == ReadBytes(tradingSessionId.rest, 4) IN IF ~securityCode.ok THEN Fail ELSE
    LET transactionDateAndTime == ReadBytes(securityCode.rest, 8) IN IF ~transactionDateAndTime.ok THEN Fail ELSE
    LET midBuyPrice == ReadBytes(transactionDateAndTime.rest, 8) IN IF ~midBuyPrice.ok THEN Fail ELSE
    LET midBuyVolume == ReadBytes(midBuyPrice.rest, 4) IN IF ~midBuyVolume.ok THEN Fail ELSE
    LET buyRfQsNumber == ReadBytes(midBuyVolume.rest, 2) IN IF ~buyRfQsNumber.ok THEN Fail ELSE
    LET midSellPrice == ReadBytes(buyRfQsNumber.rest, 8) IN IF ~midSellPrice.ok THEN Fail ELSE
    LET midSellVolume == ReadBytes(midSellPrice.rest, 4) IN IF ~midSellVolume.ok THEN Fail ELSE
    LET sellRfQsNumber == ReadBytes(midSellVolume.rest, 2) IN IF ~sellRfQsNumber.ok THEN Fail ELSE
    LET bidOrders1 == ReadBytes(sellRfQsNumber.rest, 2) IN IF ~bidOrders1.ok THEN Fail ELSE
    LET bidSize1 == ReadBytes(bidOrders1.rest, 4) IN IF ~bidSize1.ok THEN Fail ELSE
    LET bidPx1 == ReadBytes(bidSize1.rest, 8) IN IF ~bidPx1.ok THEN Fail ELSE
    LET askOrders1 == ReadBytes(bidPx1.rest, 2) IN IF ~askOrders1.ok THEN Fail ELSE
    LET askSize1 == ReadBytes(askOrders1.rest, 4) IN IF ~askSize1.ok THEN Fail ELSE
    LET askPx1 == ReadBytes(askSize1.rest, 8) IN IF ~askPx1.ok THEN Fail ELSE
    LET bidOrders2 == ReadBytes(askPx1.rest, 2) IN IF ~bidOrders2.ok THEN Fail ELSE
    LET bidSize2 == ReadBytes(bidOrders2.rest, 4) IN IF ~bidSize2.ok THEN Fail ELSE
    LET bidPx2 == ReadBytes(bidSize2.rest, 8) IN IF ~bidPx2.ok THEN Fail ELSE
    LET askOrders2 == ReadBytes(bidPx2.rest, 2) IN IF ~askOrders2.ok THEN Fail ELSE
    LET askSize2 == ReadBytes(askOrders2.rest, 4) IN IF ~askSize2.ok THEN Fail ELSE
    LET askPx2 == ReadBytes(askSize2.rest, 8) IN IF ~askPx2.ok THEN Fail ELSE
    LET bidOrders3 == ReadBytes(askPx2.rest, 2) IN IF ~bidOrders3.ok THEN Fail ELSE
    LET bidSize3 == ReadBytes(bidOrders3.rest, 4) IN IF ~bidSize3.ok THEN Fail ELSE
    LET bidPx3 == ReadBytes(bidSize3.rest, 8) IN IF ~bidPx3.ok THEN Fail ELSE
    LET askOrders3 == ReadBytes(bidPx3.rest, 2) IN IF ~askOrders3.ok THEN Fail ELSE
    LET askSize3 == ReadBytes(askOrders3.rest, 4) IN IF ~askSize3.ok THEN Fail ELSE
    LET askPx3 == ReadBytes(askSize3.rest, 8) IN IF ~askPx3.ok THEN Fail ELSE
    LET bidOrders4 == ReadBytes(askPx3.rest, 2) IN IF ~bidOrders4.ok THEN Fail ELSE
    LET bidSize4 == ReadBytes(bidOrders4.rest, 4) IN IF ~bidSize4.ok THEN Fail ELSE
    LET bidPx4 == ReadBytes(bidSize4.rest, 8) IN IF ~bidPx4.ok THEN Fail ELSE
    LET askOrders4 == ReadBytes(bidPx4.rest, 2) IN IF ~askOrders4.ok THEN Fail ELSE
    LET askSize4 == ReadBytes(askOrders4.rest, 4) IN IF ~askSize4.ok THEN Fail ELSE
    LET askPx4 == ReadBytes(askSize4.rest, 8) IN IF ~askPx4.ok THEN Fail ELSE
    LET bidOrders5 == ReadBytes(askPx4.rest, 2) IN IF ~bidOrders5.ok THEN Fail ELSE
    LET bidSize5 == ReadBytes(bidOrders5.rest, 4) IN IF ~bidSize5.ok THEN Fail ELSE
    LET bidPx5 == ReadBytes(bidSize5.rest, 8) IN IF ~bidPx5.ok THEN Fail ELSE
    LET askOrders5 == ReadBytes(bidPx5.rest, 2) IN IF ~askOrders5.ok THEN Fail ELSE
    LET askSize5 == ReadBytes(askOrders5.rest, 4) IN IF ~askSize5.ok THEN Fail ELSE
    LET askPx5 == ReadBytes(askSize5.rest, 8) IN IF ~askPx5.ok THEN Fail ELSE
    Ok([ sequenceNumber         |-> sequenceNumber.value,
         rfqid                  |-> rfqid.value,
         tradingSessionId       |-> tradingSessionId.value,
         securityCode           |-> securityCode.value,
         transactionDateAndTime |-> transactionDateAndTime.value,
         midBuyPrice            |-> midBuyPrice.value,
         midBuyVolume           |-> midBuyVolume.value,
         buyRfQsNumber          |-> buyRfQsNumber.value,
         midSellPrice           |-> midSellPrice.value,
         midSellVolume          |-> midSellVolume.value,
         sellRfQsNumber         |-> sellRfQsNumber.value,
         bidOrders1             |-> bidOrders1.value,
         bidSize1               |-> bidSize1.value,
         bidPx1                 |-> bidPx1.value,
         askOrders1             |-> askOrders1.value,
         askSize1               |-> askSize1.value,
         askPx1                 |-> askPx1.value,
         bidOrders2             |-> bidOrders2.value,
         bidSize2               |-> bidSize2.value,
         bidPx2                 |-> bidPx2.value,
         askOrders2             |-> askOrders2.value,
         askSize2               |-> askSize2.value,
         askPx2                 |-> askPx2.value,
         bidOrders3             |-> bidOrders3.value,
         bidSize3               |-> bidSize3.value,
         bidPx3                 |-> bidPx3.value,
         askOrders3             |-> askOrders3.value,
         askSize3               |-> askSize3.value,
         askPx3                 |-> askPx3.value,
         bidOrders4             |-> bidOrders4.value,
         bidSize4               |-> bidSize4.value,
         bidPx4                 |-> bidPx4.value,
         askOrders4             |-> askOrders4.value,
         askSize4               |-> askSize4.value,
         askPx4                 |-> askPx4.value,
         bidOrders5             |-> bidOrders5.value,
         bidSize5               |-> bidSize5.value,
         bidPx5                 |-> bidPx5.value,
         askOrders5             |-> askOrders5.value,
         askSize5               |-> askSize5.value,
         askPx5                 |-> askPx5.value ], askPx5.rest)

ZeroRfqMarketPreTransparencyInformationMessage ==
    [ sequenceNumber         |-> [i \in 1 .. 4 |-> 0],
      rfqid                  |-> [i \in 1 .. 4 |-> 0],
      tradingSessionId       |-> [i \in 1 .. 1 |-> 0],
      securityCode           |-> [i \in 1 .. 4 |-> 0],
      transactionDateAndTime |-> [i \in 1 .. 8 |-> 0],
      midBuyPrice            |-> [i \in 1 .. 8 |-> 0],
      midBuyVolume           |-> [i \in 1 .. 4 |-> 0],
      buyRfQsNumber          |-> [i \in 1 .. 2 |-> 0],
      midSellPrice           |-> [i \in 1 .. 8 |-> 0],
      midSellVolume          |-> [i \in 1 .. 4 |-> 0],
      sellRfQsNumber         |-> [i \in 1 .. 2 |-> 0],
      bidOrders1             |-> [i \in 1 .. 2 |-> 0],
      bidSize1               |-> [i \in 1 .. 4 |-> 0],
      bidPx1                 |-> [i \in 1 .. 8 |-> 0],
      askOrders1             |-> [i \in 1 .. 2 |-> 0],
      askSize1               |-> [i \in 1 .. 4 |-> 0],
      askPx1                 |-> [i \in 1 .. 8 |-> 0],
      bidOrders2             |-> [i \in 1 .. 2 |-> 0],
      bidSize2               |-> [i \in 1 .. 4 |-> 0],
      bidPx2                 |-> [i \in 1 .. 8 |-> 0],
      askOrders2             |-> [i \in 1 .. 2 |-> 0],
      askSize2               |-> [i \in 1 .. 4 |-> 0],
      askPx2                 |-> [i \in 1 .. 8 |-> 0],
      bidOrders3             |-> [i \in 1 .. 2 |-> 0],
      bidSize3               |-> [i \in 1 .. 4 |-> 0],
      bidPx3                 |-> [i \in 1 .. 8 |-> 0],
      askOrders3             |-> [i \in 1 .. 2 |-> 0],
      askSize3               |-> [i \in 1 .. 4 |-> 0],
      askPx3                 |-> [i \in 1 .. 8 |-> 0],
      bidOrders4             |-> [i \in 1 .. 2 |-> 0],
      bidSize4               |-> [i \in 1 .. 4 |-> 0],
      bidPx4                 |-> [i \in 1 .. 8 |-> 0],
      askOrders4             |-> [i \in 1 .. 2 |-> 0],
      askSize4               |-> [i \in 1 .. 4 |-> 0],
      askPx4                 |-> [i \in 1 .. 8 |-> 0],
      bidOrders5             |-> [i \in 1 .. 2 |-> 0],
      bidSize5               |-> [i \in 1 .. 4 |-> 0],
      bidPx5                 |-> [i \in 1 .. 8 |-> 0],
      askOrders5             |-> [i \in 1 .. 2 |-> 0],
      askSize5               |-> [i \in 1 .. 4 |-> 0],
      askPx5                 |-> [i \in 1 .. 8 |-> 0] ]

(* Rfq Market Pre Transparency Information Message at zero, then each field in turn at the values it is checked at *)
CheckedRfqMarketPreTransparencyInformationMessage ==
    { ZeroRfqMarketPreTransparencyInformationMessage }
        \cup { [ZeroRfqMarketPreTransparencyInformationMessage EXCEPT !.sequenceNumber = one] : one \in Sample(4) }
        \cup { [ZeroRfqMarketPreTransparencyInformationMessage EXCEPT !.rfqid = one] : one \in Sample(4) }
        \cup { [ZeroRfqMarketPreTransparencyInformationMessage EXCEPT !.tradingSessionId = one] : one \in Sample(1) }
        \cup { [ZeroRfqMarketPreTransparencyInformationMessage EXCEPT !.securityCode = one] : one \in Sample(4) }
        \cup { [ZeroRfqMarketPreTransparencyInformationMessage EXCEPT !.transactionDateAndTime = one] : one \in Sample(8) }
        \cup { [ZeroRfqMarketPreTransparencyInformationMessage EXCEPT !.midBuyPrice = one] : one \in Sample(8) }
        \cup { [ZeroRfqMarketPreTransparencyInformationMessage EXCEPT !.midBuyVolume = one] : one \in Sample(4) }
        \cup { [ZeroRfqMarketPreTransparencyInformationMessage EXCEPT !.buyRfQsNumber = one] : one \in Sample(2) }
        \cup { [ZeroRfqMarketPreTransparencyInformationMessage EXCEPT !.midSellPrice = one] : one \in Sample(8) }
        \cup { [ZeroRfqMarketPreTransparencyInformationMessage EXCEPT !.midSellVolume = one] : one \in Sample(4) }
        \cup { [ZeroRfqMarketPreTransparencyInformationMessage EXCEPT !.sellRfQsNumber = one] : one \in Sample(2) }
        \cup { [ZeroRfqMarketPreTransparencyInformationMessage EXCEPT !.bidOrders1 = one] : one \in Sample(2) }
        \cup { [ZeroRfqMarketPreTransparencyInformationMessage EXCEPT !.bidSize1 = one] : one \in Sample(4) }
        \cup { [ZeroRfqMarketPreTransparencyInformationMessage EXCEPT !.bidPx1 = one] : one \in Sample(8) }
        \cup { [ZeroRfqMarketPreTransparencyInformationMessage EXCEPT !.askOrders1 = one] : one \in Sample(2) }
        \cup { [ZeroRfqMarketPreTransparencyInformationMessage EXCEPT !.askSize1 = one] : one \in Sample(4) }
        \cup { [ZeroRfqMarketPreTransparencyInformationMessage EXCEPT !.askPx1 = one] : one \in Sample(8) }
        \cup { [ZeroRfqMarketPreTransparencyInformationMessage EXCEPT !.bidOrders2 = one] : one \in Sample(2) }
        \cup { [ZeroRfqMarketPreTransparencyInformationMessage EXCEPT !.bidSize2 = one] : one \in Sample(4) }
        \cup { [ZeroRfqMarketPreTransparencyInformationMessage EXCEPT !.bidPx2 = one] : one \in Sample(8) }
        \cup { [ZeroRfqMarketPreTransparencyInformationMessage EXCEPT !.askOrders2 = one] : one \in Sample(2) }
        \cup { [ZeroRfqMarketPreTransparencyInformationMessage EXCEPT !.askSize2 = one] : one \in Sample(4) }
        \cup { [ZeroRfqMarketPreTransparencyInformationMessage EXCEPT !.askPx2 = one] : one \in Sample(8) }
        \cup { [ZeroRfqMarketPreTransparencyInformationMessage EXCEPT !.bidOrders3 = one] : one \in Sample(2) }
        \cup { [ZeroRfqMarketPreTransparencyInformationMessage EXCEPT !.bidSize3 = one] : one \in Sample(4) }
        \cup { [ZeroRfqMarketPreTransparencyInformationMessage EXCEPT !.bidPx3 = one] : one \in Sample(8) }
        \cup { [ZeroRfqMarketPreTransparencyInformationMessage EXCEPT !.askOrders3 = one] : one \in Sample(2) }
        \cup { [ZeroRfqMarketPreTransparencyInformationMessage EXCEPT !.askSize3 = one] : one \in Sample(4) }
        \cup { [ZeroRfqMarketPreTransparencyInformationMessage EXCEPT !.askPx3 = one] : one \in Sample(8) }
        \cup { [ZeroRfqMarketPreTransparencyInformationMessage EXCEPT !.bidOrders4 = one] : one \in Sample(2) }
        \cup { [ZeroRfqMarketPreTransparencyInformationMessage EXCEPT !.bidSize4 = one] : one \in Sample(4) }
        \cup { [ZeroRfqMarketPreTransparencyInformationMessage EXCEPT !.bidPx4 = one] : one \in Sample(8) }
        \cup { [ZeroRfqMarketPreTransparencyInformationMessage EXCEPT !.askOrders4 = one] : one \in Sample(2) }
        \cup { [ZeroRfqMarketPreTransparencyInformationMessage EXCEPT !.askSize4 = one] : one \in Sample(4) }
        \cup { [ZeroRfqMarketPreTransparencyInformationMessage EXCEPT !.askPx4 = one] : one \in Sample(8) }
        \cup { [ZeroRfqMarketPreTransparencyInformationMessage EXCEPT !.bidOrders5 = one] : one \in Sample(2) }
        \cup { [ZeroRfqMarketPreTransparencyInformationMessage EXCEPT !.bidSize5 = one] : one \in Sample(4) }
        \cup { [ZeroRfqMarketPreTransparencyInformationMessage EXCEPT !.bidPx5 = one] : one \in Sample(8) }
        \cup { [ZeroRfqMarketPreTransparencyInformationMessage EXCEPT !.askOrders5 = one] : one \in Sample(2) }
        \cup { [ZeroRfqMarketPreTransparencyInformationMessage EXCEPT !.askSize5 = one] : one \in Sample(4) }
        \cup { [ZeroRfqMarketPreTransparencyInformationMessage EXCEPT !.askPx5 = one] : one \in Sample(8) }

(***************************************************************************)
(* Top Of Book Message: 46 bytes                                           *)
(***************************************************************************)

TopOfBookMessage ==
    [ sequenceNumber         : Sample(4),
      securityCode           : Sample(4),
      transactionDateAndTime : Sample(8),
      bidOrders1             : Sample(2),
      bidSize1               : Sample(4),
      bidPx1                 : Sample(8),
      retailClBidFlag1       : Sample(1),
      askOrders1             : Sample(2),
      askSize1               : Sample(4),
      askPx1                 : Sample(8),
      retailClAskFlag1       : Sample(1) ]

EncodeTopOfBookMessage(message) ==
    message.sequenceNumber
        \o message.securityCode
        \o message.transactionDateAndTime
        \o message.bidOrders1
        \o message.bidSize1
        \o message.bidPx1
        \o message.retailClBidFlag1
        \o message.askOrders1
        \o message.askSize1
        \o message.askPx1
        \o message.retailClAskFlag1

DecodeTopOfBookMessage(bytes) ==
    LET sequenceNumber == ReadBytes(bytes, 4) IN IF ~sequenceNumber.ok THEN Fail ELSE
    LET securityCode == ReadBytes(sequenceNumber.rest, 4) IN IF ~securityCode.ok THEN Fail ELSE
    LET transactionDateAndTime == ReadBytes(securityCode.rest, 8) IN IF ~transactionDateAndTime.ok THEN Fail ELSE
    LET bidOrders1 == ReadBytes(transactionDateAndTime.rest, 2) IN IF ~bidOrders1.ok THEN Fail ELSE
    LET bidSize1 == ReadBytes(bidOrders1.rest, 4) IN IF ~bidSize1.ok THEN Fail ELSE
    LET bidPx1 == ReadBytes(bidSize1.rest, 8) IN IF ~bidPx1.ok THEN Fail ELSE
    LET retailClBidFlag1 == ReadBytes(bidPx1.rest, 1) IN IF ~retailClBidFlag1.ok THEN Fail ELSE
    LET askOrders1 == ReadBytes(retailClBidFlag1.rest, 2) IN IF ~askOrders1.ok THEN Fail ELSE
    LET askSize1 == ReadBytes(askOrders1.rest, 4) IN IF ~askSize1.ok THEN Fail ELSE
    LET askPx1 == ReadBytes(askSize1.rest, 8) IN IF ~askPx1.ok THEN Fail ELSE
    LET retailClAskFlag1 == ReadBytes(askPx1.rest, 1) IN IF ~retailClAskFlag1.ok THEN Fail ELSE
    Ok([ sequenceNumber         |-> sequenceNumber.value,
         securityCode           |-> securityCode.value,
         transactionDateAndTime |-> transactionDateAndTime.value,
         bidOrders1             |-> bidOrders1.value,
         bidSize1               |-> bidSize1.value,
         bidPx1                 |-> bidPx1.value,
         retailClBidFlag1       |-> retailClBidFlag1.value,
         askOrders1             |-> askOrders1.value,
         askSize1               |-> askSize1.value,
         askPx1                 |-> askPx1.value,
         retailClAskFlag1       |-> retailClAskFlag1.value ], retailClAskFlag1.rest)

ZeroTopOfBookMessage ==
    [ sequenceNumber         |-> [i \in 1 .. 4 |-> 0],
      securityCode           |-> [i \in 1 .. 4 |-> 0],
      transactionDateAndTime |-> [i \in 1 .. 8 |-> 0],
      bidOrders1             |-> [i \in 1 .. 2 |-> 0],
      bidSize1               |-> [i \in 1 .. 4 |-> 0],
      bidPx1                 |-> [i \in 1 .. 8 |-> 0],
      retailClBidFlag1       |-> [i \in 1 .. 1 |-> 0],
      askOrders1             |-> [i \in 1 .. 2 |-> 0],
      askSize1               |-> [i \in 1 .. 4 |-> 0],
      askPx1                 |-> [i \in 1 .. 8 |-> 0],
      retailClAskFlag1       |-> [i \in 1 .. 1 |-> 0] ]

(* Top Of Book Message at zero, then each field in turn at the values it is checked at *)
CheckedTopOfBookMessage ==
    { ZeroTopOfBookMessage }
        \cup { [ZeroTopOfBookMessage EXCEPT !.sequenceNumber = one] : one \in Sample(4) }
        \cup { [ZeroTopOfBookMessage EXCEPT !.securityCode = one] : one \in Sample(4) }
        \cup { [ZeroTopOfBookMessage EXCEPT !.transactionDateAndTime = one] : one \in Sample(8) }
        \cup { [ZeroTopOfBookMessage EXCEPT !.bidOrders1 = one] : one \in Sample(2) }
        \cup { [ZeroTopOfBookMessage EXCEPT !.bidSize1 = one] : one \in Sample(4) }
        \cup { [ZeroTopOfBookMessage EXCEPT !.bidPx1 = one] : one \in Sample(8) }
        \cup { [ZeroTopOfBookMessage EXCEPT !.retailClBidFlag1 = one] : one \in Sample(1) }
        \cup { [ZeroTopOfBookMessage EXCEPT !.askOrders1 = one] : one \in Sample(2) }
        \cup { [ZeroTopOfBookMessage EXCEPT !.askSize1 = one] : one \in Sample(4) }
        \cup { [ZeroTopOfBookMessage EXCEPT !.askPx1 = one] : one \in Sample(8) }
        \cup { [ZeroTopOfBookMessage EXCEPT !.retailClAskFlag1 = one] : one \in Sample(1) }

(***************************************************************************)
(* Order And Quote Client Data Message: 78 bytes                           *)
(***************************************************************************)

OrderAndQuoteClientDataMessage ==
    [ requestId                  : Sample(4),
      clientDataId               : Sample(2),
      algorithmicTradeIndicator  : Sample(1),
      clientId                   : Sample(4),
      account                    : Sample(5),
      deaFlag                    : Sample(1),
      decisorId                  : Sample(4),
      executorId                 : Sample(4),
      liquidityProvisionActivity : Sample(1),
      giveInMember               : Sample(4),
      firmMnemonic               : Sample(10),
      allocText                  : Sample(18),
      lastCapacity               : Sample(1),
      selfMatchPreventionId      : Sample(2),
      persistence                : Sample(1),
      selfMatchPreventionType    : Sample(1),
      clientDataReference        : Sample(15) ]

EncodeOrderAndQuoteClientDataMessage(message) ==
    message.requestId
        \o message.clientDataId
        \o message.algorithmicTradeIndicator
        \o message.clientId
        \o message.account
        \o message.deaFlag
        \o message.decisorId
        \o message.executorId
        \o message.liquidityProvisionActivity
        \o message.giveInMember
        \o message.firmMnemonic
        \o message.allocText
        \o message.lastCapacity
        \o message.selfMatchPreventionId
        \o message.persistence
        \o message.selfMatchPreventionType
        \o message.clientDataReference

DecodeOrderAndQuoteClientDataMessage(bytes) ==
    LET requestId == ReadBytes(bytes, 4) IN IF ~requestId.ok THEN Fail ELSE
    LET clientDataId == ReadBytes(requestId.rest, 2) IN IF ~clientDataId.ok THEN Fail ELSE
    LET algorithmicTradeIndicator == ReadBytes(clientDataId.rest, 1) IN IF ~algorithmicTradeIndicator.ok THEN Fail ELSE
    LET clientId == ReadBytes(algorithmicTradeIndicator.rest, 4) IN IF ~clientId.ok THEN Fail ELSE
    LET account == ReadBytes(clientId.rest, 5) IN IF ~account.ok THEN Fail ELSE
    LET deaFlag == ReadBytes(account.rest, 1) IN IF ~deaFlag.ok THEN Fail ELSE
    LET decisorId == ReadBytes(deaFlag.rest, 4) IN IF ~decisorId.ok THEN Fail ELSE
    LET executorId == ReadBytes(decisorId.rest, 4) IN IF ~executorId.ok THEN Fail ELSE
    LET liquidityProvisionActivity == ReadBytes(executorId.rest, 1) IN IF ~liquidityProvisionActivity.ok THEN Fail ELSE
    LET giveInMember == ReadBytes(liquidityProvisionActivity.rest, 4) IN IF ~giveInMember.ok THEN Fail ELSE
    LET firmMnemonic == ReadBytes(giveInMember.rest, 10) IN IF ~firmMnemonic.ok THEN Fail ELSE
    LET allocText == ReadBytes(firmMnemonic.rest, 18) IN IF ~allocText.ok THEN Fail ELSE
    LET lastCapacity == ReadBytes(allocText.rest, 1) IN IF ~lastCapacity.ok THEN Fail ELSE
    LET selfMatchPreventionId == ReadBytes(lastCapacity.rest, 2) IN IF ~selfMatchPreventionId.ok THEN Fail ELSE
    LET persistence == ReadBytes(selfMatchPreventionId.rest, 1) IN IF ~persistence.ok THEN Fail ELSE
    LET selfMatchPreventionType == ReadBytes(persistence.rest, 1) IN IF ~selfMatchPreventionType.ok THEN Fail ELSE
    LET clientDataReference == ReadBytes(selfMatchPreventionType.rest, 15) IN IF ~clientDataReference.ok THEN Fail ELSE
    Ok([ requestId                  |-> requestId.value,
         clientDataId               |-> clientDataId.value,
         algorithmicTradeIndicator  |-> algorithmicTradeIndicator.value,
         clientId                   |-> clientId.value,
         account                    |-> account.value,
         deaFlag                    |-> deaFlag.value,
         decisorId                  |-> decisorId.value,
         executorId                 |-> executorId.value,
         liquidityProvisionActivity |-> liquidityProvisionActivity.value,
         giveInMember               |-> giveInMember.value,
         firmMnemonic               |-> firmMnemonic.value,
         allocText                  |-> allocText.value,
         lastCapacity               |-> lastCapacity.value,
         selfMatchPreventionId      |-> selfMatchPreventionId.value,
         persistence                |-> persistence.value,
         selfMatchPreventionType    |-> selfMatchPreventionType.value,
         clientDataReference        |-> clientDataReference.value ], clientDataReference.rest)

ZeroOrderAndQuoteClientDataMessage ==
    [ requestId                  |-> [i \in 1 .. 4 |-> 0],
      clientDataId               |-> [i \in 1 .. 2 |-> 0],
      algorithmicTradeIndicator  |-> [i \in 1 .. 1 |-> 0],
      clientId                   |-> [i \in 1 .. 4 |-> 0],
      account                    |-> [i \in 1 .. 5 |-> 0],
      deaFlag                    |-> [i \in 1 .. 1 |-> 0],
      decisorId                  |-> [i \in 1 .. 4 |-> 0],
      executorId                 |-> [i \in 1 .. 4 |-> 0],
      liquidityProvisionActivity |-> [i \in 1 .. 1 |-> 0],
      giveInMember               |-> [i \in 1 .. 4 |-> 0],
      firmMnemonic               |-> [i \in 1 .. 10 |-> 0],
      allocText                  |-> [i \in 1 .. 18 |-> 0],
      lastCapacity               |-> [i \in 1 .. 1 |-> 0],
      selfMatchPreventionId      |-> [i \in 1 .. 2 |-> 0],
      persistence                |-> [i \in 1 .. 1 |-> 0],
      selfMatchPreventionType    |-> [i \in 1 .. 1 |-> 0],
      clientDataReference        |-> [i \in 1 .. 15 |-> 0] ]

(* Order And Quote Client Data Message at zero, then each field in turn at the values it is checked at *)
CheckedOrderAndQuoteClientDataMessage ==
    { ZeroOrderAndQuoteClientDataMessage }
        \cup { [ZeroOrderAndQuoteClientDataMessage EXCEPT !.requestId = one] : one \in Sample(4) }
        \cup { [ZeroOrderAndQuoteClientDataMessage EXCEPT !.clientDataId = one] : one \in Sample(2) }
        \cup { [ZeroOrderAndQuoteClientDataMessage EXCEPT !.algorithmicTradeIndicator = one] : one \in Sample(1) }
        \cup { [ZeroOrderAndQuoteClientDataMessage EXCEPT !.clientId = one] : one \in Sample(4) }
        \cup { [ZeroOrderAndQuoteClientDataMessage EXCEPT !.account = one] : one \in Sample(5) }
        \cup { [ZeroOrderAndQuoteClientDataMessage EXCEPT !.deaFlag = one] : one \in Sample(1) }
        \cup { [ZeroOrderAndQuoteClientDataMessage EXCEPT !.decisorId = one] : one \in Sample(4) }
        \cup { [ZeroOrderAndQuoteClientDataMessage EXCEPT !.executorId = one] : one \in Sample(4) }
        \cup { [ZeroOrderAndQuoteClientDataMessage EXCEPT !.liquidityProvisionActivity = one] : one \in Sample(1) }
        \cup { [ZeroOrderAndQuoteClientDataMessage EXCEPT !.giveInMember = one] : one \in Sample(4) }
        \cup { [ZeroOrderAndQuoteClientDataMessage EXCEPT !.firmMnemonic = one] : one \in Sample(10) }
        \cup { [ZeroOrderAndQuoteClientDataMessage EXCEPT !.allocText = one] : one \in Sample(18) }
        \cup { [ZeroOrderAndQuoteClientDataMessage EXCEPT !.lastCapacity = one] : one \in Sample(1) }
        \cup { [ZeroOrderAndQuoteClientDataMessage EXCEPT !.selfMatchPreventionId = one] : one \in Sample(2) }
        \cup { [ZeroOrderAndQuoteClientDataMessage EXCEPT !.persistence = one] : one \in Sample(1) }
        \cup { [ZeroOrderAndQuoteClientDataMessage EXCEPT !.selfMatchPreventionType = one] : one \in Sample(1) }
        \cup { [ZeroOrderAndQuoteClientDataMessage EXCEPT !.clientDataReference = one] : one \in Sample(15) }

(***************************************************************************)
(* Delta Protection Parameters Message: 12 bytes                           *)
(***************************************************************************)

DeltaProtectionParametersMessage ==
    [ requestId             : Sample(4),
      securityGroup         : Sample(2),
      productType           : Sample(1),
      deltaProtectionTime   : Sample(1),
      deltaProtectionVolume : Sample(4) ]

EncodeDeltaProtectionParametersMessage(message) ==
    message.requestId
        \o message.securityGroup
        \o message.productType
        \o message.deltaProtectionTime
        \o message.deltaProtectionVolume

DecodeDeltaProtectionParametersMessage(bytes) ==
    LET requestId == ReadBytes(bytes, 4) IN IF ~requestId.ok THEN Fail ELSE
    LET securityGroup == ReadBytes(requestId.rest, 2) IN IF ~securityGroup.ok THEN Fail ELSE
    LET productType == ReadBytes(securityGroup.rest, 1) IN IF ~productType.ok THEN Fail ELSE
    LET deltaProtectionTime == ReadBytes(productType.rest, 1) IN IF ~deltaProtectionTime.ok THEN Fail ELSE
    LET deltaProtectionVolume == ReadBytes(deltaProtectionTime.rest, 4) IN IF ~deltaProtectionVolume.ok THEN Fail ELSE
    Ok([ requestId             |-> requestId.value,
         securityGroup         |-> securityGroup.value,
         productType           |-> productType.value,
         deltaProtectionTime   |-> deltaProtectionTime.value,
         deltaProtectionVolume |-> deltaProtectionVolume.value ], deltaProtectionVolume.rest)

ZeroDeltaProtectionParametersMessage ==
    [ requestId             |-> [i \in 1 .. 4 |-> 0],
      securityGroup         |-> [i \in 1 .. 2 |-> 0],
      productType           |-> [i \in 1 .. 1 |-> 0],
      deltaProtectionTime   |-> [i \in 1 .. 1 |-> 0],
      deltaProtectionVolume |-> [i \in 1 .. 4 |-> 0] ]

(* Delta Protection Parameters Message at zero, then each field in turn at the values it is checked at *)
CheckedDeltaProtectionParametersMessage ==
    { ZeroDeltaProtectionParametersMessage }
        \cup { [ZeroDeltaProtectionParametersMessage EXCEPT !.requestId = one] : one \in Sample(4) }
        \cup { [ZeroDeltaProtectionParametersMessage EXCEPT !.securityGroup = one] : one \in Sample(2) }
        \cup { [ZeroDeltaProtectionParametersMessage EXCEPT !.productType = one] : one \in Sample(1) }
        \cup { [ZeroDeltaProtectionParametersMessage EXCEPT !.deltaProtectionTime = one] : one \in Sample(1) }
        \cup { [ZeroDeltaProtectionParametersMessage EXCEPT !.deltaProtectionVolume = one] : one \in Sample(4) }

(***************************************************************************)
(* Simple New Order Message: 28 bytes                                      *)
(***************************************************************************)

SimpleNewOrderMessage ==
    [ requestId    : Sample(4),
      securityCode : Sample(4),
      clientDataId : Sample(2),
      orderId      : Sample(4),
      side         : Sample(1),
      price        : Sample(8),
      orderQty     : Sample(4),
      timeInForce  : Sample(1) ]

EncodeSimpleNewOrderMessage(message) ==
    message.requestId
        \o message.securityCode
        \o message.clientDataId
        \o message.orderId
        \o message.side
        \o message.price
        \o message.orderQty
        \o message.timeInForce

DecodeSimpleNewOrderMessage(bytes) ==
    LET requestId == ReadBytes(bytes, 4) IN IF ~requestId.ok THEN Fail ELSE
    LET securityCode == ReadBytes(requestId.rest, 4) IN IF ~securityCode.ok THEN Fail ELSE
    LET clientDataId == ReadBytes(securityCode.rest, 2) IN IF ~clientDataId.ok THEN Fail ELSE
    LET orderId == ReadBytes(clientDataId.rest, 4) IN IF ~orderId.ok THEN Fail ELSE
    LET side == ReadBytes(orderId.rest, 1) IN IF ~side.ok THEN Fail ELSE
    LET price == ReadBytes(side.rest, 8) IN IF ~price.ok THEN Fail ELSE
    LET orderQty == ReadBytes(price.rest, 4) IN IF ~orderQty.ok THEN Fail ELSE
    LET timeInForce == ReadBytes(orderQty.rest, 1) IN IF ~timeInForce.ok THEN Fail ELSE
    Ok([ requestId    |-> requestId.value,
         securityCode |-> securityCode.value,
         clientDataId |-> clientDataId.value,
         orderId      |-> orderId.value,
         side         |-> side.value,
         price        |-> price.value,
         orderQty     |-> orderQty.value,
         timeInForce  |-> timeInForce.value ], timeInForce.rest)

ZeroSimpleNewOrderMessage ==
    [ requestId    |-> [i \in 1 .. 4 |-> 0],
      securityCode |-> [i \in 1 .. 4 |-> 0],
      clientDataId |-> [i \in 1 .. 2 |-> 0],
      orderId      |-> [i \in 1 .. 4 |-> 0],
      side         |-> [i \in 1 .. 1 |-> 0],
      price        |-> [i \in 1 .. 8 |-> 0],
      orderQty     |-> [i \in 1 .. 4 |-> 0],
      timeInForce  |-> [i \in 1 .. 1 |-> 0] ]

(* Simple New Order Message at zero, then each field in turn at the values it is checked at *)
CheckedSimpleNewOrderMessage ==
    { ZeroSimpleNewOrderMessage }
        \cup { [ZeroSimpleNewOrderMessage EXCEPT !.requestId = one] : one \in Sample(4) }
        \cup { [ZeroSimpleNewOrderMessage EXCEPT !.securityCode = one] : one \in Sample(4) }
        \cup { [ZeroSimpleNewOrderMessage EXCEPT !.clientDataId = one] : one \in Sample(2) }
        \cup { [ZeroSimpleNewOrderMessage EXCEPT !.orderId = one] : one \in Sample(4) }
        \cup { [ZeroSimpleNewOrderMessage EXCEPT !.side = one] : one \in Sample(1) }
        \cup { [ZeroSimpleNewOrderMessage EXCEPT !.price = one] : one \in Sample(8) }
        \cup { [ZeroSimpleNewOrderMessage EXCEPT !.orderQty = one] : one \in Sample(4) }
        \cup { [ZeroSimpleNewOrderMessage EXCEPT !.timeInForce = one] : one \in Sample(1) }

(***************************************************************************)
(* Simple New Order With Client Data Message: 98 bytes                     *)
(***************************************************************************)

SimpleNewOrderWithClientDataMessage ==
    [ requestId                  : Sample(4),
      securityCode               : Sample(4),
      orderId                    : Sample(4),
      side                       : Sample(1),
      price                      : Sample(8),
      orderQty                   : Sample(4),
      timeInForce                : Sample(1),
      algorithmicTradeIndicator  : Sample(1),
      clientId                   : Sample(4),
      account                    : Sample(5),
      deaFlag                    : Sample(1),
      decisorId                  : Sample(4),
      executorId                 : Sample(4),
      liquidityProvisionActivity : Sample(1),
      giveInMember               : Sample(4),
      firmMnemonic               : Sample(10),
      allocText                  : Sample(18),
      lastCapacity               : Sample(1),
      selfMatchPreventionId      : Sample(2),
      persistence                : Sample(1),
      selfMatchPreventionType    : Sample(1),
      clientDataReference        : Sample(15) ]

EncodeSimpleNewOrderWithClientDataMessage(message) ==
    message.requestId
        \o message.securityCode
        \o message.orderId
        \o message.side
        \o message.price
        \o message.orderQty
        \o message.timeInForce
        \o message.algorithmicTradeIndicator
        \o message.clientId
        \o message.account
        \o message.deaFlag
        \o message.decisorId
        \o message.executorId
        \o message.liquidityProvisionActivity
        \o message.giveInMember
        \o message.firmMnemonic
        \o message.allocText
        \o message.lastCapacity
        \o message.selfMatchPreventionId
        \o message.persistence
        \o message.selfMatchPreventionType
        \o message.clientDataReference

DecodeSimpleNewOrderWithClientDataMessage(bytes) ==
    LET requestId == ReadBytes(bytes, 4) IN IF ~requestId.ok THEN Fail ELSE
    LET securityCode == ReadBytes(requestId.rest, 4) IN IF ~securityCode.ok THEN Fail ELSE
    LET orderId == ReadBytes(securityCode.rest, 4) IN IF ~orderId.ok THEN Fail ELSE
    LET side == ReadBytes(orderId.rest, 1) IN IF ~side.ok THEN Fail ELSE
    LET price == ReadBytes(side.rest, 8) IN IF ~price.ok THEN Fail ELSE
    LET orderQty == ReadBytes(price.rest, 4) IN IF ~orderQty.ok THEN Fail ELSE
    LET timeInForce == ReadBytes(orderQty.rest, 1) IN IF ~timeInForce.ok THEN Fail ELSE
    LET algorithmicTradeIndicator == ReadBytes(timeInForce.rest, 1) IN IF ~algorithmicTradeIndicator.ok THEN Fail ELSE
    LET clientId == ReadBytes(algorithmicTradeIndicator.rest, 4) IN IF ~clientId.ok THEN Fail ELSE
    LET account == ReadBytes(clientId.rest, 5) IN IF ~account.ok THEN Fail ELSE
    LET deaFlag == ReadBytes(account.rest, 1) IN IF ~deaFlag.ok THEN Fail ELSE
    LET decisorId == ReadBytes(deaFlag.rest, 4) IN IF ~decisorId.ok THEN Fail ELSE
    LET executorId == ReadBytes(decisorId.rest, 4) IN IF ~executorId.ok THEN Fail ELSE
    LET liquidityProvisionActivity == ReadBytes(executorId.rest, 1) IN IF ~liquidityProvisionActivity.ok THEN Fail ELSE
    LET giveInMember == ReadBytes(liquidityProvisionActivity.rest, 4) IN IF ~giveInMember.ok THEN Fail ELSE
    LET firmMnemonic == ReadBytes(giveInMember.rest, 10) IN IF ~firmMnemonic.ok THEN Fail ELSE
    LET allocText == ReadBytes(firmMnemonic.rest, 18) IN IF ~allocText.ok THEN Fail ELSE
    LET lastCapacity == ReadBytes(allocText.rest, 1) IN IF ~lastCapacity.ok THEN Fail ELSE
    LET selfMatchPreventionId == ReadBytes(lastCapacity.rest, 2) IN IF ~selfMatchPreventionId.ok THEN Fail ELSE
    LET persistence == ReadBytes(selfMatchPreventionId.rest, 1) IN IF ~persistence.ok THEN Fail ELSE
    LET selfMatchPreventionType == ReadBytes(persistence.rest, 1) IN IF ~selfMatchPreventionType.ok THEN Fail ELSE
    LET clientDataReference == ReadBytes(selfMatchPreventionType.rest, 15) IN IF ~clientDataReference.ok THEN Fail ELSE
    Ok([ requestId                  |-> requestId.value,
         securityCode               |-> securityCode.value,
         orderId                    |-> orderId.value,
         side                       |-> side.value,
         price                      |-> price.value,
         orderQty                   |-> orderQty.value,
         timeInForce                |-> timeInForce.value,
         algorithmicTradeIndicator  |-> algorithmicTradeIndicator.value,
         clientId                   |-> clientId.value,
         account                    |-> account.value,
         deaFlag                    |-> deaFlag.value,
         decisorId                  |-> decisorId.value,
         executorId                 |-> executorId.value,
         liquidityProvisionActivity |-> liquidityProvisionActivity.value,
         giveInMember               |-> giveInMember.value,
         firmMnemonic               |-> firmMnemonic.value,
         allocText                  |-> allocText.value,
         lastCapacity               |-> lastCapacity.value,
         selfMatchPreventionId      |-> selfMatchPreventionId.value,
         persistence                |-> persistence.value,
         selfMatchPreventionType    |-> selfMatchPreventionType.value,
         clientDataReference        |-> clientDataReference.value ], clientDataReference.rest)

ZeroSimpleNewOrderWithClientDataMessage ==
    [ requestId                  |-> [i \in 1 .. 4 |-> 0],
      securityCode               |-> [i \in 1 .. 4 |-> 0],
      orderId                    |-> [i \in 1 .. 4 |-> 0],
      side                       |-> [i \in 1 .. 1 |-> 0],
      price                      |-> [i \in 1 .. 8 |-> 0],
      orderQty                   |-> [i \in 1 .. 4 |-> 0],
      timeInForce                |-> [i \in 1 .. 1 |-> 0],
      algorithmicTradeIndicator  |-> [i \in 1 .. 1 |-> 0],
      clientId                   |-> [i \in 1 .. 4 |-> 0],
      account                    |-> [i \in 1 .. 5 |-> 0],
      deaFlag                    |-> [i \in 1 .. 1 |-> 0],
      decisorId                  |-> [i \in 1 .. 4 |-> 0],
      executorId                 |-> [i \in 1 .. 4 |-> 0],
      liquidityProvisionActivity |-> [i \in 1 .. 1 |-> 0],
      giveInMember               |-> [i \in 1 .. 4 |-> 0],
      firmMnemonic               |-> [i \in 1 .. 10 |-> 0],
      allocText                  |-> [i \in 1 .. 18 |-> 0],
      lastCapacity               |-> [i \in 1 .. 1 |-> 0],
      selfMatchPreventionId      |-> [i \in 1 .. 2 |-> 0],
      persistence                |-> [i \in 1 .. 1 |-> 0],
      selfMatchPreventionType    |-> [i \in 1 .. 1 |-> 0],
      clientDataReference        |-> [i \in 1 .. 15 |-> 0] ]

(* Simple New Order With Client Data Message at zero, then each field in turn at the values it is checked at *)
CheckedSimpleNewOrderWithClientDataMessage ==
    { ZeroSimpleNewOrderWithClientDataMessage }
        \cup { [ZeroSimpleNewOrderWithClientDataMessage EXCEPT !.requestId = one] : one \in Sample(4) }
        \cup { [ZeroSimpleNewOrderWithClientDataMessage EXCEPT !.securityCode = one] : one \in Sample(4) }
        \cup { [ZeroSimpleNewOrderWithClientDataMessage EXCEPT !.orderId = one] : one \in Sample(4) }
        \cup { [ZeroSimpleNewOrderWithClientDataMessage EXCEPT !.side = one] : one \in Sample(1) }
        \cup { [ZeroSimpleNewOrderWithClientDataMessage EXCEPT !.price = one] : one \in Sample(8) }
        \cup { [ZeroSimpleNewOrderWithClientDataMessage EXCEPT !.orderQty = one] : one \in Sample(4) }
        \cup { [ZeroSimpleNewOrderWithClientDataMessage EXCEPT !.timeInForce = one] : one \in Sample(1) }
        \cup { [ZeroSimpleNewOrderWithClientDataMessage EXCEPT !.algorithmicTradeIndicator = one] : one \in Sample(1) }
        \cup { [ZeroSimpleNewOrderWithClientDataMessage EXCEPT !.clientId = one] : one \in Sample(4) }
        \cup { [ZeroSimpleNewOrderWithClientDataMessage EXCEPT !.account = one] : one \in Sample(5) }
        \cup { [ZeroSimpleNewOrderWithClientDataMessage EXCEPT !.deaFlag = one] : one \in Sample(1) }
        \cup { [ZeroSimpleNewOrderWithClientDataMessage EXCEPT !.decisorId = one] : one \in Sample(4) }
        \cup { [ZeroSimpleNewOrderWithClientDataMessage EXCEPT !.executorId = one] : one \in Sample(4) }
        \cup { [ZeroSimpleNewOrderWithClientDataMessage EXCEPT !.liquidityProvisionActivity = one] : one \in Sample(1) }
        \cup { [ZeroSimpleNewOrderWithClientDataMessage EXCEPT !.giveInMember = one] : one \in Sample(4) }
        \cup { [ZeroSimpleNewOrderWithClientDataMessage EXCEPT !.firmMnemonic = one] : one \in Sample(10) }
        \cup { [ZeroSimpleNewOrderWithClientDataMessage EXCEPT !.allocText = one] : one \in Sample(18) }
        \cup { [ZeroSimpleNewOrderWithClientDataMessage EXCEPT !.lastCapacity = one] : one \in Sample(1) }
        \cup { [ZeroSimpleNewOrderWithClientDataMessage EXCEPT !.selfMatchPreventionId = one] : one \in Sample(2) }
        \cup { [ZeroSimpleNewOrderWithClientDataMessage EXCEPT !.persistence = one] : one \in Sample(1) }
        \cup { [ZeroSimpleNewOrderWithClientDataMessage EXCEPT !.selfMatchPreventionType = one] : one \in Sample(1) }
        \cup { [ZeroSimpleNewOrderWithClientDataMessage EXCEPT !.clientDataReference = one] : one \in Sample(15) }

(***************************************************************************)
(* Simple Order Modification Message: 27 bytes                             *)
(***************************************************************************)

SimpleOrderModificationMessage ==
    [ requestId    : Sample(4),
      securityCode : Sample(4),
      orderId      : Sample(4),
      side         : Sample(1),
      price        : Sample(8),
      orderQty     : Sample(4),
      clientDataId : Sample(2) ]

EncodeSimpleOrderModificationMessage(message) ==
    message.requestId
        \o message.securityCode
        \o message.orderId
        \o message.side
        \o message.price
        \o message.orderQty
        \o message.clientDataId

DecodeSimpleOrderModificationMessage(bytes) ==
    LET requestId == ReadBytes(bytes, 4) IN IF ~requestId.ok THEN Fail ELSE
    LET securityCode == ReadBytes(requestId.rest, 4) IN IF ~securityCode.ok THEN Fail ELSE
    LET orderId == ReadBytes(securityCode.rest, 4) IN IF ~orderId.ok THEN Fail ELSE
    LET side == ReadBytes(orderId.rest, 1) IN IF ~side.ok THEN Fail ELSE
    LET price == ReadBytes(side.rest, 8) IN IF ~price.ok THEN Fail ELSE
    LET orderQty == ReadBytes(price.rest, 4) IN IF ~orderQty.ok THEN Fail ELSE
    LET clientDataId == ReadBytes(orderQty.rest, 2) IN IF ~clientDataId.ok THEN Fail ELSE
    Ok([ requestId    |-> requestId.value,
         securityCode |-> securityCode.value,
         orderId      |-> orderId.value,
         side         |-> side.value,
         price        |-> price.value,
         orderQty     |-> orderQty.value,
         clientDataId |-> clientDataId.value ], clientDataId.rest)

ZeroSimpleOrderModificationMessage ==
    [ requestId    |-> [i \in 1 .. 4 |-> 0],
      securityCode |-> [i \in 1 .. 4 |-> 0],
      orderId      |-> [i \in 1 .. 4 |-> 0],
      side         |-> [i \in 1 .. 1 |-> 0],
      price        |-> [i \in 1 .. 8 |-> 0],
      orderQty     |-> [i \in 1 .. 4 |-> 0],
      clientDataId |-> [i \in 1 .. 2 |-> 0] ]

(* Simple Order Modification Message at zero, then each field in turn at the values it is checked at *)
CheckedSimpleOrderModificationMessage ==
    { ZeroSimpleOrderModificationMessage }
        \cup { [ZeroSimpleOrderModificationMessage EXCEPT !.requestId = one] : one \in Sample(4) }
        \cup { [ZeroSimpleOrderModificationMessage EXCEPT !.securityCode = one] : one \in Sample(4) }
        \cup { [ZeroSimpleOrderModificationMessage EXCEPT !.orderId = one] : one \in Sample(4) }
        \cup { [ZeroSimpleOrderModificationMessage EXCEPT !.side = one] : one \in Sample(1) }
        \cup { [ZeroSimpleOrderModificationMessage EXCEPT !.price = one] : one \in Sample(8) }
        \cup { [ZeroSimpleOrderModificationMessage EXCEPT !.orderQty = one] : one \in Sample(4) }
        \cup { [ZeroSimpleOrderModificationMessage EXCEPT !.clientDataId = one] : one \in Sample(2) }

(***************************************************************************)
(* Simple Order Modification With Client Data Message: 97 bytes            *)
(***************************************************************************)

SimpleOrderModificationWithClientDataMessage ==
    [ requestId                  : Sample(4),
      securityCode               : Sample(4),
      orderId                    : Sample(4),
      side                       : Sample(1),
      price                      : Sample(8),
      orderQty                   : Sample(4),
      algorithmicTradeIndicator  : Sample(1),
      clientId                   : Sample(4),
      account                    : Sample(5),
      deaFlag                    : Sample(1),
      decisorId                  : Sample(4),
      executorId                 : Sample(4),
      liquidityProvisionActivity : Sample(1),
      giveInMember               : Sample(4),
      firmMnemonic               : Sample(10),
      allocText                  : Sample(18),
      lastCapacity               : Sample(1),
      selfMatchPreventionId      : Sample(2),
      persistence                : Sample(1),
      selfMatchPreventionType    : Sample(1),
      clientDataReference        : Sample(15) ]

EncodeSimpleOrderModificationWithClientDataMessage(message) ==
    message.requestId
        \o message.securityCode
        \o message.orderId
        \o message.side
        \o message.price
        \o message.orderQty
        \o message.algorithmicTradeIndicator
        \o message.clientId
        \o message.account
        \o message.deaFlag
        \o message.decisorId
        \o message.executorId
        \o message.liquidityProvisionActivity
        \o message.giveInMember
        \o message.firmMnemonic
        \o message.allocText
        \o message.lastCapacity
        \o message.selfMatchPreventionId
        \o message.persistence
        \o message.selfMatchPreventionType
        \o message.clientDataReference

DecodeSimpleOrderModificationWithClientDataMessage(bytes) ==
    LET requestId == ReadBytes(bytes, 4) IN IF ~requestId.ok THEN Fail ELSE
    LET securityCode == ReadBytes(requestId.rest, 4) IN IF ~securityCode.ok THEN Fail ELSE
    LET orderId == ReadBytes(securityCode.rest, 4) IN IF ~orderId.ok THEN Fail ELSE
    LET side == ReadBytes(orderId.rest, 1) IN IF ~side.ok THEN Fail ELSE
    LET price == ReadBytes(side.rest, 8) IN IF ~price.ok THEN Fail ELSE
    LET orderQty == ReadBytes(price.rest, 4) IN IF ~orderQty.ok THEN Fail ELSE
    LET algorithmicTradeIndicator == ReadBytes(orderQty.rest, 1) IN IF ~algorithmicTradeIndicator.ok THEN Fail ELSE
    LET clientId == ReadBytes(algorithmicTradeIndicator.rest, 4) IN IF ~clientId.ok THEN Fail ELSE
    LET account == ReadBytes(clientId.rest, 5) IN IF ~account.ok THEN Fail ELSE
    LET deaFlag == ReadBytes(account.rest, 1) IN IF ~deaFlag.ok THEN Fail ELSE
    LET decisorId == ReadBytes(deaFlag.rest, 4) IN IF ~decisorId.ok THEN Fail ELSE
    LET executorId == ReadBytes(decisorId.rest, 4) IN IF ~executorId.ok THEN Fail ELSE
    LET liquidityProvisionActivity == ReadBytes(executorId.rest, 1) IN IF ~liquidityProvisionActivity.ok THEN Fail ELSE
    LET giveInMember == ReadBytes(liquidityProvisionActivity.rest, 4) IN IF ~giveInMember.ok THEN Fail ELSE
    LET firmMnemonic == ReadBytes(giveInMember.rest, 10) IN IF ~firmMnemonic.ok THEN Fail ELSE
    LET allocText == ReadBytes(firmMnemonic.rest, 18) IN IF ~allocText.ok THEN Fail ELSE
    LET lastCapacity == ReadBytes(allocText.rest, 1) IN IF ~lastCapacity.ok THEN Fail ELSE
    LET selfMatchPreventionId == ReadBytes(lastCapacity.rest, 2) IN IF ~selfMatchPreventionId.ok THEN Fail ELSE
    LET persistence == ReadBytes(selfMatchPreventionId.rest, 1) IN IF ~persistence.ok THEN Fail ELSE
    LET selfMatchPreventionType == ReadBytes(persistence.rest, 1) IN IF ~selfMatchPreventionType.ok THEN Fail ELSE
    LET clientDataReference == ReadBytes(selfMatchPreventionType.rest, 15) IN IF ~clientDataReference.ok THEN Fail ELSE
    Ok([ requestId                  |-> requestId.value,
         securityCode               |-> securityCode.value,
         orderId                    |-> orderId.value,
         side                       |-> side.value,
         price                      |-> price.value,
         orderQty                   |-> orderQty.value,
         algorithmicTradeIndicator  |-> algorithmicTradeIndicator.value,
         clientId                   |-> clientId.value,
         account                    |-> account.value,
         deaFlag                    |-> deaFlag.value,
         decisorId                  |-> decisorId.value,
         executorId                 |-> executorId.value,
         liquidityProvisionActivity |-> liquidityProvisionActivity.value,
         giveInMember               |-> giveInMember.value,
         firmMnemonic               |-> firmMnemonic.value,
         allocText                  |-> allocText.value,
         lastCapacity               |-> lastCapacity.value,
         selfMatchPreventionId      |-> selfMatchPreventionId.value,
         persistence                |-> persistence.value,
         selfMatchPreventionType    |-> selfMatchPreventionType.value,
         clientDataReference        |-> clientDataReference.value ], clientDataReference.rest)

ZeroSimpleOrderModificationWithClientDataMessage ==
    [ requestId                  |-> [i \in 1 .. 4 |-> 0],
      securityCode               |-> [i \in 1 .. 4 |-> 0],
      orderId                    |-> [i \in 1 .. 4 |-> 0],
      side                       |-> [i \in 1 .. 1 |-> 0],
      price                      |-> [i \in 1 .. 8 |-> 0],
      orderQty                   |-> [i \in 1 .. 4 |-> 0],
      algorithmicTradeIndicator  |-> [i \in 1 .. 1 |-> 0],
      clientId                   |-> [i \in 1 .. 4 |-> 0],
      account                    |-> [i \in 1 .. 5 |-> 0],
      deaFlag                    |-> [i \in 1 .. 1 |-> 0],
      decisorId                  |-> [i \in 1 .. 4 |-> 0],
      executorId                 |-> [i \in 1 .. 4 |-> 0],
      liquidityProvisionActivity |-> [i \in 1 .. 1 |-> 0],
      giveInMember               |-> [i \in 1 .. 4 |-> 0],
      firmMnemonic               |-> [i \in 1 .. 10 |-> 0],
      allocText                  |-> [i \in 1 .. 18 |-> 0],
      lastCapacity               |-> [i \in 1 .. 1 |-> 0],
      selfMatchPreventionId      |-> [i \in 1 .. 2 |-> 0],
      persistence                |-> [i \in 1 .. 1 |-> 0],
      selfMatchPreventionType    |-> [i \in 1 .. 1 |-> 0],
      clientDataReference        |-> [i \in 1 .. 15 |-> 0] ]

(* Simple Order Modification With Client Data Message at zero, then each field in turn at the values it is checked at *)
CheckedSimpleOrderModificationWithClientDataMessage ==
    { ZeroSimpleOrderModificationWithClientDataMessage }
        \cup { [ZeroSimpleOrderModificationWithClientDataMessage EXCEPT !.requestId = one] : one \in Sample(4) }
        \cup { [ZeroSimpleOrderModificationWithClientDataMessage EXCEPT !.securityCode = one] : one \in Sample(4) }
        \cup { [ZeroSimpleOrderModificationWithClientDataMessage EXCEPT !.orderId = one] : one \in Sample(4) }
        \cup { [ZeroSimpleOrderModificationWithClientDataMessage EXCEPT !.side = one] : one \in Sample(1) }
        \cup { [ZeroSimpleOrderModificationWithClientDataMessage EXCEPT !.price = one] : one \in Sample(8) }
        \cup { [ZeroSimpleOrderModificationWithClientDataMessage EXCEPT !.orderQty = one] : one \in Sample(4) }
        \cup { [ZeroSimpleOrderModificationWithClientDataMessage EXCEPT !.algorithmicTradeIndicator = one] : one \in Sample(1) }
        \cup { [ZeroSimpleOrderModificationWithClientDataMessage EXCEPT !.clientId = one] : one \in Sample(4) }
        \cup { [ZeroSimpleOrderModificationWithClientDataMessage EXCEPT !.account = one] : one \in Sample(5) }
        \cup { [ZeroSimpleOrderModificationWithClientDataMessage EXCEPT !.deaFlag = one] : one \in Sample(1) }
        \cup { [ZeroSimpleOrderModificationWithClientDataMessage EXCEPT !.decisorId = one] : one \in Sample(4) }
        \cup { [ZeroSimpleOrderModificationWithClientDataMessage EXCEPT !.executorId = one] : one \in Sample(4) }
        \cup { [ZeroSimpleOrderModificationWithClientDataMessage EXCEPT !.liquidityProvisionActivity = one] : one \in Sample(1) }
        \cup { [ZeroSimpleOrderModificationWithClientDataMessage EXCEPT !.giveInMember = one] : one \in Sample(4) }
        \cup { [ZeroSimpleOrderModificationWithClientDataMessage EXCEPT !.firmMnemonic = one] : one \in Sample(10) }
        \cup { [ZeroSimpleOrderModificationWithClientDataMessage EXCEPT !.allocText = one] : one \in Sample(18) }
        \cup { [ZeroSimpleOrderModificationWithClientDataMessage EXCEPT !.lastCapacity = one] : one \in Sample(1) }
        \cup { [ZeroSimpleOrderModificationWithClientDataMessage EXCEPT !.selfMatchPreventionId = one] : one \in Sample(2) }
        \cup { [ZeroSimpleOrderModificationWithClientDataMessage EXCEPT !.persistence = one] : one \in Sample(1) }
        \cup { [ZeroSimpleOrderModificationWithClientDataMessage EXCEPT !.selfMatchPreventionType = one] : one \in Sample(1) }
        \cup { [ZeroSimpleOrderModificationWithClientDataMessage EXCEPT !.clientDataReference = one] : one \in Sample(15) }

(***************************************************************************)
(* Order Cancellation Request Message: 12 bytes                            *)
(***************************************************************************)

OrderCancellationRequestMessage ==
    [ requestId    : Sample(4),
      securityCode : Sample(4),
      orderId      : Sample(4) ]

EncodeOrderCancellationRequestMessage(message) ==
    message.requestId
        \o message.securityCode
        \o message.orderId

DecodeOrderCancellationRequestMessage(bytes) ==
    LET requestId == ReadBytes(bytes, 4) IN IF ~requestId.ok THEN Fail ELSE
    LET securityCode == ReadBytes(requestId.rest, 4) IN IF ~securityCode.ok THEN Fail ELSE
    LET orderId == ReadBytes(securityCode.rest, 4) IN IF ~orderId.ok THEN Fail ELSE
    Ok([ requestId    |-> requestId.value,
         securityCode |-> securityCode.value,
         orderId      |-> orderId.value ], orderId.rest)

ZeroOrderCancellationRequestMessage ==
    [ requestId    |-> [i \in 1 .. 4 |-> 0],
      securityCode |-> [i \in 1 .. 4 |-> 0],
      orderId      |-> [i \in 1 .. 4 |-> 0] ]

(* Order Cancellation Request Message at zero, then each field in turn at the values it is checked at *)
CheckedOrderCancellationRequestMessage ==
    { ZeroOrderCancellationRequestMessage }
        \cup { [ZeroOrderCancellationRequestMessage EXCEPT !.requestId = one] : one \in Sample(4) }
        \cup { [ZeroOrderCancellationRequestMessage EXCEPT !.securityCode = one] : one \in Sample(4) }
        \cup { [ZeroOrderCancellationRequestMessage EXCEPT !.orderId = one] : one \in Sample(4) }

(***************************************************************************)
(* New Quote Message: 34 bytes                                             *)
(***************************************************************************)

NewQuoteMessage ==
    [ requestId    : Sample(4),
      securityCode : Sample(4),
      clientDataId : Sample(2),
      bidSize1     : Sample(4),
      bidPx1       : Sample(8),
      askSize1     : Sample(4),
      askPx1       : Sample(8) ]

EncodeNewQuoteMessage(message) ==
    message.requestId
        \o message.securityCode
        \o message.clientDataId
        \o message.bidSize1
        \o message.bidPx1
        \o message.askSize1
        \o message.askPx1

DecodeNewQuoteMessage(bytes) ==
    LET requestId == ReadBytes(bytes, 4) IN IF ~requestId.ok THEN Fail ELSE
    LET securityCode == ReadBytes(requestId.rest, 4) IN IF ~securityCode.ok THEN Fail ELSE
    LET clientDataId == ReadBytes(securityCode.rest, 2) IN IF ~clientDataId.ok THEN Fail ELSE
    LET bidSize1 == ReadBytes(clientDataId.rest, 4) IN IF ~bidSize1.ok THEN Fail ELSE
    LET bidPx1 == ReadBytes(bidSize1.rest, 8) IN IF ~bidPx1.ok THEN Fail ELSE
    LET askSize1 == ReadBytes(bidPx1.rest, 4) IN IF ~askSize1.ok THEN Fail ELSE
    LET askPx1 == ReadBytes(askSize1.rest, 8) IN IF ~askPx1.ok THEN Fail ELSE
    Ok([ requestId    |-> requestId.value,
         securityCode |-> securityCode.value,
         clientDataId |-> clientDataId.value,
         bidSize1     |-> bidSize1.value,
         bidPx1       |-> bidPx1.value,
         askSize1     |-> askSize1.value,
         askPx1       |-> askPx1.value ], askPx1.rest)

ZeroNewQuoteMessage ==
    [ requestId    |-> [i \in 1 .. 4 |-> 0],
      securityCode |-> [i \in 1 .. 4 |-> 0],
      clientDataId |-> [i \in 1 .. 2 |-> 0],
      bidSize1     |-> [i \in 1 .. 4 |-> 0],
      bidPx1       |-> [i \in 1 .. 8 |-> 0],
      askSize1     |-> [i \in 1 .. 4 |-> 0],
      askPx1       |-> [i \in 1 .. 8 |-> 0] ]

(* New Quote Message at zero, then each field in turn at the values it is checked at *)
CheckedNewQuoteMessage ==
    { ZeroNewQuoteMessage }
        \cup { [ZeroNewQuoteMessage EXCEPT !.requestId = one] : one \in Sample(4) }
        \cup { [ZeroNewQuoteMessage EXCEPT !.securityCode = one] : one \in Sample(4) }
        \cup { [ZeroNewQuoteMessage EXCEPT !.clientDataId = one] : one \in Sample(2) }
        \cup { [ZeroNewQuoteMessage EXCEPT !.bidSize1 = one] : one \in Sample(4) }
        \cup { [ZeroNewQuoteMessage EXCEPT !.bidPx1 = one] : one \in Sample(8) }
        \cup { [ZeroNewQuoteMessage EXCEPT !.askSize1 = one] : one \in Sample(4) }
        \cup { [ZeroNewQuoteMessage EXCEPT !.askPx1 = one] : one \in Sample(8) }

(***************************************************************************)
(* Quote Modification Request Message: 26 bytes                            *)
(***************************************************************************)

QuoteModificationRequestMessage ==
    [ requestId    : Sample(4),
      securityCode : Sample(4),
      clientDataId : Sample(2),
      bidPx1       : Sample(8),
      askPx1       : Sample(8) ]

EncodeQuoteModificationRequestMessage(message) ==
    message.requestId
        \o message.securityCode
        \o message.clientDataId
        \o message.bidPx1
        \o message.askPx1

DecodeQuoteModificationRequestMessage(bytes) ==
    LET requestId == ReadBytes(bytes, 4) IN IF ~requestId.ok THEN Fail ELSE
    LET securityCode == ReadBytes(requestId.rest, 4) IN IF ~securityCode.ok THEN Fail ELSE
    LET clientDataId == ReadBytes(securityCode.rest, 2) IN IF ~clientDataId.ok THEN Fail ELSE
    LET bidPx1 == ReadBytes(clientDataId.rest, 8) IN IF ~bidPx1.ok THEN Fail ELSE
    LET askPx1 == ReadBytes(bidPx1.rest, 8) IN IF ~askPx1.ok THEN Fail ELSE
    Ok([ requestId    |-> requestId.value,
         securityCode |-> securityCode.value,
         clientDataId |-> clientDataId.value,
         bidPx1       |-> bidPx1.value,
         askPx1       |-> askPx1.value ], askPx1.rest)

ZeroQuoteModificationRequestMessage ==
    [ requestId    |-> [i \in 1 .. 4 |-> 0],
      securityCode |-> [i \in 1 .. 4 |-> 0],
      clientDataId |-> [i \in 1 .. 2 |-> 0],
      bidPx1       |-> [i \in 1 .. 8 |-> 0],
      askPx1       |-> [i \in 1 .. 8 |-> 0] ]

(* Quote Modification Request Message at zero, then each field in turn at the values it is checked at *)
CheckedQuoteModificationRequestMessage ==
    { ZeroQuoteModificationRequestMessage }
        \cup { [ZeroQuoteModificationRequestMessage EXCEPT !.requestId = one] : one \in Sample(4) }
        \cup { [ZeroQuoteModificationRequestMessage EXCEPT !.securityCode = one] : one \in Sample(4) }
        \cup { [ZeroQuoteModificationRequestMessage EXCEPT !.clientDataId = one] : one \in Sample(2) }
        \cup { [ZeroQuoteModificationRequestMessage EXCEPT !.bidPx1 = one] : one \in Sample(8) }
        \cup { [ZeroQuoteModificationRequestMessage EXCEPT !.askPx1 = one] : one \in Sample(8) }

(***************************************************************************)
(* Quote Cancellation Request Message: 10 bytes                            *)
(***************************************************************************)

QuoteCancellationRequestMessage ==
    [ requestId    : Sample(4),
      securityCode : Sample(4),
      clientDataId : Sample(2) ]

EncodeQuoteCancellationRequestMessage(message) ==
    message.requestId
        \o message.securityCode
        \o message.clientDataId

DecodeQuoteCancellationRequestMessage(bytes) ==
    LET requestId == ReadBytes(bytes, 4) IN IF ~requestId.ok THEN Fail ELSE
    LET securityCode == ReadBytes(requestId.rest, 4) IN IF ~securityCode.ok THEN Fail ELSE
    LET clientDataId == ReadBytes(securityCode.rest, 2) IN IF ~clientDataId.ok THEN Fail ELSE
    Ok([ requestId    |-> requestId.value,
         securityCode |-> securityCode.value,
         clientDataId |-> clientDataId.value ], clientDataId.rest)

ZeroQuoteCancellationRequestMessage ==
    [ requestId    |-> [i \in 1 .. 4 |-> 0],
      securityCode |-> [i \in 1 .. 4 |-> 0],
      clientDataId |-> [i \in 1 .. 2 |-> 0] ]

(* Quote Cancellation Request Message at zero, then each field in turn at the values it is checked at *)
CheckedQuoteCancellationRequestMessage ==
    { ZeroQuoteCancellationRequestMessage }
        \cup { [ZeroQuoteCancellationRequestMessage EXCEPT !.requestId = one] : one \in Sample(4) }
        \cup { [ZeroQuoteCancellationRequestMessage EXCEPT !.securityCode = one] : one \in Sample(4) }
        \cup { [ZeroQuoteCancellationRequestMessage EXCEPT !.clientDataId = one] : one \in Sample(2) }

(***************************************************************************)
(* Mass Orderquote Cancellation Message: 18 bytes                          *)
(***************************************************************************)

MassOrderquoteCancellationMessage ==
    [ requestId          : Sample(4),
      account            : Sample(5),
      securityGroup      : Sample(2),
      securityCode       : Sample(4),
      productType        : Sample(1),
      side               : Sample(1),
      orderOrQuoteCancel : Sample(1) ]

EncodeMassOrderquoteCancellationMessage(message) ==
    message.requestId
        \o message.account
        \o message.securityGroup
        \o message.securityCode
        \o message.productType
        \o message.side
        \o message.orderOrQuoteCancel

DecodeMassOrderquoteCancellationMessage(bytes) ==
    LET requestId == ReadBytes(bytes, 4) IN IF ~requestId.ok THEN Fail ELSE
    LET account == ReadBytes(requestId.rest, 5) IN IF ~account.ok THEN Fail ELSE
    LET securityGroup == ReadBytes(account.rest, 2) IN IF ~securityGroup.ok THEN Fail ELSE
    LET securityCode == ReadBytes(securityGroup.rest, 4) IN IF ~securityCode.ok THEN Fail ELSE
    LET productType == ReadBytes(securityCode.rest, 1) IN IF ~productType.ok THEN Fail ELSE
    LET side == ReadBytes(productType.rest, 1) IN IF ~side.ok THEN Fail ELSE
    LET orderOrQuoteCancel == ReadBytes(side.rest, 1) IN IF ~orderOrQuoteCancel.ok THEN Fail ELSE
    Ok([ requestId          |-> requestId.value,
         account            |-> account.value,
         securityGroup      |-> securityGroup.value,
         securityCode       |-> securityCode.value,
         productType        |-> productType.value,
         side               |-> side.value,
         orderOrQuoteCancel |-> orderOrQuoteCancel.value ], orderOrQuoteCancel.rest)

ZeroMassOrderquoteCancellationMessage ==
    [ requestId          |-> [i \in 1 .. 4 |-> 0],
      account            |-> [i \in 1 .. 5 |-> 0],
      securityGroup      |-> [i \in 1 .. 2 |-> 0],
      securityCode       |-> [i \in 1 .. 4 |-> 0],
      productType        |-> [i \in 1 .. 1 |-> 0],
      side               |-> [i \in 1 .. 1 |-> 0],
      orderOrQuoteCancel |-> [i \in 1 .. 1 |-> 0] ]

(* Mass Orderquote Cancellation Message at zero, then each field in turn at the values it is checked at *)
CheckedMassOrderquoteCancellationMessage ==
    { ZeroMassOrderquoteCancellationMessage }
        \cup { [ZeroMassOrderquoteCancellationMessage EXCEPT !.requestId = one] : one \in Sample(4) }
        \cup { [ZeroMassOrderquoteCancellationMessage EXCEPT !.account = one] : one \in Sample(5) }
        \cup { [ZeroMassOrderquoteCancellationMessage EXCEPT !.securityGroup = one] : one \in Sample(2) }
        \cup { [ZeroMassOrderquoteCancellationMessage EXCEPT !.securityCode = one] : one \in Sample(4) }
        \cup { [ZeroMassOrderquoteCancellationMessage EXCEPT !.productType = one] : one \in Sample(1) }
        \cup { [ZeroMassOrderquoteCancellationMessage EXCEPT !.side = one] : one \in Sample(1) }
        \cup { [ZeroMassOrderquoteCancellationMessage EXCEPT !.orderOrQuoteCancel = one] : one \in Sample(1) }

(***************************************************************************)
(* Order And Quote Client Data Parameters Ack Nack Message: 83 bytes       *)
(***************************************************************************)

OrderAndQuoteClientDataParametersAckNackMessage ==
    [ sequenceNumber             : Sample(4),
      requestId                  : Sample(4),
      status                     : Sample(1),
      clientDataId               : Sample(2),
      algorithmicTradeIndicator  : Sample(1),
      clientId                   : Sample(4),
      account                    : Sample(5),
      deaFlag                    : Sample(1),
      decisorId                  : Sample(4),
      executorId                 : Sample(4),
      liquidityProvisionActivity : Sample(1),
      giveInMember               : Sample(4),
      firmMnemonic               : Sample(10),
      allocText                  : Sample(18),
      lastCapacity               : Sample(1),
      selfMatchPreventionId      : Sample(2),
      persistence                : Sample(1),
      selfMatchPreventionType    : Sample(1),
      clientDataReference        : Sample(15) ]

EncodeOrderAndQuoteClientDataParametersAckNackMessage(message) ==
    message.sequenceNumber
        \o message.requestId
        \o message.status
        \o message.clientDataId
        \o message.algorithmicTradeIndicator
        \o message.clientId
        \o message.account
        \o message.deaFlag
        \o message.decisorId
        \o message.executorId
        \o message.liquidityProvisionActivity
        \o message.giveInMember
        \o message.firmMnemonic
        \o message.allocText
        \o message.lastCapacity
        \o message.selfMatchPreventionId
        \o message.persistence
        \o message.selfMatchPreventionType
        \o message.clientDataReference

DecodeOrderAndQuoteClientDataParametersAckNackMessage(bytes) ==
    LET sequenceNumber == ReadBytes(bytes, 4) IN IF ~sequenceNumber.ok THEN Fail ELSE
    LET requestId == ReadBytes(sequenceNumber.rest, 4) IN IF ~requestId.ok THEN Fail ELSE
    LET status == ReadBytes(requestId.rest, 1) IN IF ~status.ok THEN Fail ELSE
    LET clientDataId == ReadBytes(status.rest, 2) IN IF ~clientDataId.ok THEN Fail ELSE
    LET algorithmicTradeIndicator == ReadBytes(clientDataId.rest, 1) IN IF ~algorithmicTradeIndicator.ok THEN Fail ELSE
    LET clientId == ReadBytes(algorithmicTradeIndicator.rest, 4) IN IF ~clientId.ok THEN Fail ELSE
    LET account == ReadBytes(clientId.rest, 5) IN IF ~account.ok THEN Fail ELSE
    LET deaFlag == ReadBytes(account.rest, 1) IN IF ~deaFlag.ok THEN Fail ELSE
    LET decisorId == ReadBytes(deaFlag.rest, 4) IN IF ~decisorId.ok THEN Fail ELSE
    LET executorId == ReadBytes(decisorId.rest, 4) IN IF ~executorId.ok THEN Fail ELSE
    LET liquidityProvisionActivity == ReadBytes(executorId.rest, 1) IN IF ~liquidityProvisionActivity.ok THEN Fail ELSE
    LET giveInMember == ReadBytes(liquidityProvisionActivity.rest, 4) IN IF ~giveInMember.ok THEN Fail ELSE
    LET firmMnemonic == ReadBytes(giveInMember.rest, 10) IN IF ~firmMnemonic.ok THEN Fail ELSE
    LET allocText == ReadBytes(firmMnemonic.rest, 18) IN IF ~allocText.ok THEN Fail ELSE
    LET lastCapacity == ReadBytes(allocText.rest, 1) IN IF ~lastCapacity.ok THEN Fail ELSE
    LET selfMatchPreventionId == ReadBytes(lastCapacity.rest, 2) IN IF ~selfMatchPreventionId.ok THEN Fail ELSE
    LET persistence == ReadBytes(selfMatchPreventionId.rest, 1) IN IF ~persistence.ok THEN Fail ELSE
    LET selfMatchPreventionType == ReadBytes(persistence.rest, 1) IN IF ~selfMatchPreventionType.ok THEN Fail ELSE
    LET clientDataReference == ReadBytes(selfMatchPreventionType.rest, 15) IN IF ~clientDataReference.ok THEN Fail ELSE
    Ok([ sequenceNumber             |-> sequenceNumber.value,
         requestId                  |-> requestId.value,
         status                     |-> status.value,
         clientDataId               |-> clientDataId.value,
         algorithmicTradeIndicator  |-> algorithmicTradeIndicator.value,
         clientId                   |-> clientId.value,
         account                    |-> account.value,
         deaFlag                    |-> deaFlag.value,
         decisorId                  |-> decisorId.value,
         executorId                 |-> executorId.value,
         liquidityProvisionActivity |-> liquidityProvisionActivity.value,
         giveInMember               |-> giveInMember.value,
         firmMnemonic               |-> firmMnemonic.value,
         allocText                  |-> allocText.value,
         lastCapacity               |-> lastCapacity.value,
         selfMatchPreventionId      |-> selfMatchPreventionId.value,
         persistence                |-> persistence.value,
         selfMatchPreventionType    |-> selfMatchPreventionType.value,
         clientDataReference        |-> clientDataReference.value ], clientDataReference.rest)

ZeroOrderAndQuoteClientDataParametersAckNackMessage ==
    [ sequenceNumber             |-> [i \in 1 .. 4 |-> 0],
      requestId                  |-> [i \in 1 .. 4 |-> 0],
      status                     |-> [i \in 1 .. 1 |-> 0],
      clientDataId               |-> [i \in 1 .. 2 |-> 0],
      algorithmicTradeIndicator  |-> [i \in 1 .. 1 |-> 0],
      clientId                   |-> [i \in 1 .. 4 |-> 0],
      account                    |-> [i \in 1 .. 5 |-> 0],
      deaFlag                    |-> [i \in 1 .. 1 |-> 0],
      decisorId                  |-> [i \in 1 .. 4 |-> 0],
      executorId                 |-> [i \in 1 .. 4 |-> 0],
      liquidityProvisionActivity |-> [i \in 1 .. 1 |-> 0],
      giveInMember               |-> [i \in 1 .. 4 |-> 0],
      firmMnemonic               |-> [i \in 1 .. 10 |-> 0],
      allocText                  |-> [i \in 1 .. 18 |-> 0],
      lastCapacity               |-> [i \in 1 .. 1 |-> 0],
      selfMatchPreventionId      |-> [i \in 1 .. 2 |-> 0],
      persistence                |-> [i \in 1 .. 1 |-> 0],
      selfMatchPreventionType    |-> [i \in 1 .. 1 |-> 0],
      clientDataReference        |-> [i \in 1 .. 15 |-> 0] ]

(* Order And Quote Client Data Parameters Ack Nack Message at zero, then each field in turn at the values it is checked at *)
CheckedOrderAndQuoteClientDataParametersAckNackMessage ==
    { ZeroOrderAndQuoteClientDataParametersAckNackMessage }
        \cup { [ZeroOrderAndQuoteClientDataParametersAckNackMessage EXCEPT !.sequenceNumber = one] : one \in Sample(4) }
        \cup { [ZeroOrderAndQuoteClientDataParametersAckNackMessage EXCEPT !.requestId = one] : one \in Sample(4) }
        \cup { [ZeroOrderAndQuoteClientDataParametersAckNackMessage EXCEPT !.status = one] : one \in Sample(1) }
        \cup { [ZeroOrderAndQuoteClientDataParametersAckNackMessage EXCEPT !.clientDataId = one] : one \in Sample(2) }
        \cup { [ZeroOrderAndQuoteClientDataParametersAckNackMessage EXCEPT !.algorithmicTradeIndicator = one] : one \in Sample(1) }
        \cup { [ZeroOrderAndQuoteClientDataParametersAckNackMessage EXCEPT !.clientId = one] : one \in Sample(4) }
        \cup { [ZeroOrderAndQuoteClientDataParametersAckNackMessage EXCEPT !.account = one] : one \in Sample(5) }
        \cup { [ZeroOrderAndQuoteClientDataParametersAckNackMessage EXCEPT !.deaFlag = one] : one \in Sample(1) }
        \cup { [ZeroOrderAndQuoteClientDataParametersAckNackMessage EXCEPT !.decisorId = one] : one \in Sample(4) }
        \cup { [ZeroOrderAndQuoteClientDataParametersAckNackMessage EXCEPT !.executorId = one] : one \in Sample(4) }
        \cup { [ZeroOrderAndQuoteClientDataParametersAckNackMessage EXCEPT !.liquidityProvisionActivity = one] : one \in Sample(1) }
        \cup { [ZeroOrderAndQuoteClientDataParametersAckNackMessage EXCEPT !.giveInMember = one] : one \in Sample(4) }
        \cup { [ZeroOrderAndQuoteClientDataParametersAckNackMessage EXCEPT !.firmMnemonic = one] : one \in Sample(10) }
        \cup { [ZeroOrderAndQuoteClientDataParametersAckNackMessage EXCEPT !.allocText = one] : one \in Sample(18) }
        \cup { [ZeroOrderAndQuoteClientDataParametersAckNackMessage EXCEPT !.lastCapacity = one] : one \in Sample(1) }
        \cup { [ZeroOrderAndQuoteClientDataParametersAckNackMessage EXCEPT !.selfMatchPreventionId = one] : one \in Sample(2) }
        \cup { [ZeroOrderAndQuoteClientDataParametersAckNackMessage EXCEPT !.persistence = one] : one \in Sample(1) }
        \cup { [ZeroOrderAndQuoteClientDataParametersAckNackMessage EXCEPT !.selfMatchPreventionType = one] : one \in Sample(1) }
        \cup { [ZeroOrderAndQuoteClientDataParametersAckNackMessage EXCEPT !.clientDataReference = one] : one \in Sample(15) }

(***************************************************************************)
(* Delta Protection Parameters Ack Nack Message: 17 bytes                  *)
(***************************************************************************)

DeltaProtectionParametersAckNackMessage ==
    [ sequenceNumber        : Sample(4),
      requestId             : Sample(4),
      status                : Sample(1),
      securityGroup         : Sample(2),
      productType           : Sample(1),
      deltaProtectionTime   : Sample(1),
      deltaProtectionVolume : Sample(4) ]

EncodeDeltaProtectionParametersAckNackMessage(message) ==
    message.sequenceNumber
        \o message.requestId
        \o message.status
        \o message.securityGroup
        \o message.productType
        \o message.deltaProtectionTime
        \o message.deltaProtectionVolume

DecodeDeltaProtectionParametersAckNackMessage(bytes) ==
    LET sequenceNumber == ReadBytes(bytes, 4) IN IF ~sequenceNumber.ok THEN Fail ELSE
    LET requestId == ReadBytes(sequenceNumber.rest, 4) IN IF ~requestId.ok THEN Fail ELSE
    LET status == ReadBytes(requestId.rest, 1) IN IF ~status.ok THEN Fail ELSE
    LET securityGroup == ReadBytes(status.rest, 2) IN IF ~securityGroup.ok THEN Fail ELSE
    LET productType == ReadBytes(securityGroup.rest, 1) IN IF ~productType.ok THEN Fail ELSE
    LET deltaProtectionTime == ReadBytes(productType.rest, 1) IN IF ~deltaProtectionTime.ok THEN Fail ELSE
    LET deltaProtectionVolume == ReadBytes(deltaProtectionTime.rest, 4) IN IF ~deltaProtectionVolume.ok THEN Fail ELSE
    Ok([ sequenceNumber        |-> sequenceNumber.value,
         requestId             |-> requestId.value,
         status                |-> status.value,
         securityGroup         |-> securityGroup.value,
         productType           |-> productType.value,
         deltaProtectionTime   |-> deltaProtectionTime.value,
         deltaProtectionVolume |-> deltaProtectionVolume.value ], deltaProtectionVolume.rest)

ZeroDeltaProtectionParametersAckNackMessage ==
    [ sequenceNumber        |-> [i \in 1 .. 4 |-> 0],
      requestId             |-> [i \in 1 .. 4 |-> 0],
      status                |-> [i \in 1 .. 1 |-> 0],
      securityGroup         |-> [i \in 1 .. 2 |-> 0],
      productType           |-> [i \in 1 .. 1 |-> 0],
      deltaProtectionTime   |-> [i \in 1 .. 1 |-> 0],
      deltaProtectionVolume |-> [i \in 1 .. 4 |-> 0] ]

(* Delta Protection Parameters Ack Nack Message at zero, then each field in turn at the values it is checked at *)
CheckedDeltaProtectionParametersAckNackMessage ==
    { ZeroDeltaProtectionParametersAckNackMessage }
        \cup { [ZeroDeltaProtectionParametersAckNackMessage EXCEPT !.sequenceNumber = one] : one \in Sample(4) }
        \cup { [ZeroDeltaProtectionParametersAckNackMessage EXCEPT !.requestId = one] : one \in Sample(4) }
        \cup { [ZeroDeltaProtectionParametersAckNackMessage EXCEPT !.status = one] : one \in Sample(1) }
        \cup { [ZeroDeltaProtectionParametersAckNackMessage EXCEPT !.securityGroup = one] : one \in Sample(2) }
        \cup { [ZeroDeltaProtectionParametersAckNackMessage EXCEPT !.productType = one] : one \in Sample(1) }
        \cup { [ZeroDeltaProtectionParametersAckNackMessage EXCEPT !.deltaProtectionTime = one] : one \in Sample(1) }
        \cup { [ZeroDeltaProtectionParametersAckNackMessage EXCEPT !.deltaProtectionVolume = one] : one \in Sample(4) }

(***************************************************************************)
(* Simple Order Status Message: 62 bytes                                   *)
(***************************************************************************)

SimpleOrderStatusMessage ==
    [ sequenceNumber         : Sample(4),
      securityCode           : Sample(4),
      transactionDateAndTime : Sample(8),
      secondaryOrderId       : Sample(4),
      entryDate              : Sample(4),
      side                   : Sample(1),
      priority               : Sample(4),
      price                  : Sample(8),
      displayQty             : Sample(4),
      orderId                : Sample(4),
      secondaryExecId        : Sample(4),
      orderQty               : Sample(4),
      ordStatus              : Sample(1),
      ordRejReason           : Sample(1),
      execType               : Sample(1),
      requestId              : Sample(4),
      clientDataId           : Sample(2) ]

EncodeSimpleOrderStatusMessage(message) ==
    message.sequenceNumber
        \o message.securityCode
        \o message.transactionDateAndTime
        \o message.secondaryOrderId
        \o message.entryDate
        \o message.side
        \o message.priority
        \o message.price
        \o message.displayQty
        \o message.orderId
        \o message.secondaryExecId
        \o message.orderQty
        \o message.ordStatus
        \o message.ordRejReason
        \o message.execType
        \o message.requestId
        \o message.clientDataId

DecodeSimpleOrderStatusMessage(bytes) ==
    LET sequenceNumber == ReadBytes(bytes, 4) IN IF ~sequenceNumber.ok THEN Fail ELSE
    LET securityCode == ReadBytes(sequenceNumber.rest, 4) IN IF ~securityCode.ok THEN Fail ELSE
    LET transactionDateAndTime == ReadBytes(securityCode.rest, 8) IN IF ~transactionDateAndTime.ok THEN Fail ELSE
    LET secondaryOrderId == ReadBytes(transactionDateAndTime.rest, 4) IN IF ~secondaryOrderId.ok THEN Fail ELSE
    LET entryDate == ReadBytes(secondaryOrderId.rest, 4) IN IF ~entryDate.ok THEN Fail ELSE
    LET side == ReadBytes(entryDate.rest, 1) IN IF ~side.ok THEN Fail ELSE
    LET priority == ReadBytes(side.rest, 4) IN IF ~priority.ok THEN Fail ELSE
    LET price == ReadBytes(priority.rest, 8) IN IF ~price.ok THEN Fail ELSE
    LET displayQty == ReadBytes(price.rest, 4) IN IF ~displayQty.ok THEN Fail ELSE
    LET orderId == ReadBytes(displayQty.rest, 4) IN IF ~orderId.ok THEN Fail ELSE
    LET secondaryExecId == ReadBytes(orderId.rest, 4) IN IF ~secondaryExecId.ok THEN Fail ELSE
    LET orderQty == ReadBytes(secondaryExecId.rest, 4) IN IF ~orderQty.ok THEN Fail ELSE
    LET ordStatus == ReadBytes(orderQty.rest, 1) IN IF ~ordStatus.ok THEN Fail ELSE
    LET ordRejReason == ReadBytes(ordStatus.rest, 1) IN IF ~ordRejReason.ok THEN Fail ELSE
    LET execType == ReadBytes(ordRejReason.rest, 1) IN IF ~execType.ok THEN Fail ELSE
    LET requestId == ReadBytes(execType.rest, 4) IN IF ~requestId.ok THEN Fail ELSE
    LET clientDataId == ReadBytes(requestId.rest, 2) IN IF ~clientDataId.ok THEN Fail ELSE
    Ok([ sequenceNumber         |-> sequenceNumber.value,
         securityCode           |-> securityCode.value,
         transactionDateAndTime |-> transactionDateAndTime.value,
         secondaryOrderId       |-> secondaryOrderId.value,
         entryDate              |-> entryDate.value,
         side                   |-> side.value,
         priority               |-> priority.value,
         price                  |-> price.value,
         displayQty             |-> displayQty.value,
         orderId                |-> orderId.value,
         secondaryExecId        |-> secondaryExecId.value,
         orderQty               |-> orderQty.value,
         ordStatus              |-> ordStatus.value,
         ordRejReason           |-> ordRejReason.value,
         execType               |-> execType.value,
         requestId              |-> requestId.value,
         clientDataId           |-> clientDataId.value ], clientDataId.rest)

ZeroSimpleOrderStatusMessage ==
    [ sequenceNumber         |-> [i \in 1 .. 4 |-> 0],
      securityCode           |-> [i \in 1 .. 4 |-> 0],
      transactionDateAndTime |-> [i \in 1 .. 8 |-> 0],
      secondaryOrderId       |-> [i \in 1 .. 4 |-> 0],
      entryDate              |-> [i \in 1 .. 4 |-> 0],
      side                   |-> [i \in 1 .. 1 |-> 0],
      priority               |-> [i \in 1 .. 4 |-> 0],
      price                  |-> [i \in 1 .. 8 |-> 0],
      displayQty             |-> [i \in 1 .. 4 |-> 0],
      orderId                |-> [i \in 1 .. 4 |-> 0],
      secondaryExecId        |-> [i \in 1 .. 4 |-> 0],
      orderQty               |-> [i \in 1 .. 4 |-> 0],
      ordStatus              |-> [i \in 1 .. 1 |-> 0],
      ordRejReason           |-> [i \in 1 .. 1 |-> 0],
      execType               |-> [i \in 1 .. 1 |-> 0],
      requestId              |-> [i \in 1 .. 4 |-> 0],
      clientDataId           |-> [i \in 1 .. 2 |-> 0] ]

(* Simple Order Status Message at zero, then each field in turn at the values it is checked at *)
CheckedSimpleOrderStatusMessage ==
    { ZeroSimpleOrderStatusMessage }
        \cup { [ZeroSimpleOrderStatusMessage EXCEPT !.sequenceNumber = one] : one \in Sample(4) }
        \cup { [ZeroSimpleOrderStatusMessage EXCEPT !.securityCode = one] : one \in Sample(4) }
        \cup { [ZeroSimpleOrderStatusMessage EXCEPT !.transactionDateAndTime = one] : one \in Sample(8) }
        \cup { [ZeroSimpleOrderStatusMessage EXCEPT !.secondaryOrderId = one] : one \in Sample(4) }
        \cup { [ZeroSimpleOrderStatusMessage EXCEPT !.entryDate = one] : one \in Sample(4) }
        \cup { [ZeroSimpleOrderStatusMessage EXCEPT !.side = one] : one \in Sample(1) }
        \cup { [ZeroSimpleOrderStatusMessage EXCEPT !.priority = one] : one \in Sample(4) }
        \cup { [ZeroSimpleOrderStatusMessage EXCEPT !.price = one] : one \in Sample(8) }
        \cup { [ZeroSimpleOrderStatusMessage EXCEPT !.displayQty = one] : one \in Sample(4) }
        \cup { [ZeroSimpleOrderStatusMessage EXCEPT !.orderId = one] : one \in Sample(4) }
        \cup { [ZeroSimpleOrderStatusMessage EXCEPT !.secondaryExecId = one] : one \in Sample(4) }
        \cup { [ZeroSimpleOrderStatusMessage EXCEPT !.orderQty = one] : one \in Sample(4) }
        \cup { [ZeroSimpleOrderStatusMessage EXCEPT !.ordStatus = one] : one \in Sample(1) }
        \cup { [ZeroSimpleOrderStatusMessage EXCEPT !.ordRejReason = one] : one \in Sample(1) }
        \cup { [ZeroSimpleOrderStatusMessage EXCEPT !.execType = one] : one \in Sample(1) }
        \cup { [ZeroSimpleOrderStatusMessage EXCEPT !.requestId = one] : one \in Sample(4) }
        \cup { [ZeroSimpleOrderStatusMessage EXCEPT !.clientDataId = one] : one \in Sample(2) }

(***************************************************************************)
(* Quote Status Message: 92 bytes                                          *)
(***************************************************************************)

QuoteStatusMessage ==
    [ sequenceNumber         : Sample(4),
      securityCode           : Sample(4),
      transactionDateAndTime : Sample(8),
      secondaryOrderId       : Sample(4),
      secondaryOrderId2      : Sample(4),
      priority               : Sample(4),
      price                  : Sample(8),
      displayQty             : Sample(4),
      priority2              : Sample(4),
      price2                 : Sample(8),
      displayQty2            : Sample(4),
      orderId                : Sample(4),
      secondaryExecId        : Sample(4),
      orderQty               : Sample(4),
      ordStatus              : Sample(1),
      ordRejReason           : Sample(1),
      execType               : Sample(1),
      orderId2               : Sample(4),
      secondaryExecId2       : Sample(4),
      orderQty2              : Sample(4),
      ordStatus2             : Sample(1),
      ordRejReason2          : Sample(1),
      execType2              : Sample(1),
      requestId              : Sample(4),
      clientDataId           : Sample(2) ]

EncodeQuoteStatusMessage(message) ==
    message.sequenceNumber
        \o message.securityCode
        \o message.transactionDateAndTime
        \o message.secondaryOrderId
        \o message.secondaryOrderId2
        \o message.priority
        \o message.price
        \o message.displayQty
        \o message.priority2
        \o message.price2
        \o message.displayQty2
        \o message.orderId
        \o message.secondaryExecId
        \o message.orderQty
        \o message.ordStatus
        \o message.ordRejReason
        \o message.execType
        \o message.orderId2
        \o message.secondaryExecId2
        \o message.orderQty2
        \o message.ordStatus2
        \o message.ordRejReason2
        \o message.execType2
        \o message.requestId
        \o message.clientDataId

DecodeQuoteStatusMessage(bytes) ==
    LET sequenceNumber == ReadBytes(bytes, 4) IN IF ~sequenceNumber.ok THEN Fail ELSE
    LET securityCode == ReadBytes(sequenceNumber.rest, 4) IN IF ~securityCode.ok THEN Fail ELSE
    LET transactionDateAndTime == ReadBytes(securityCode.rest, 8) IN IF ~transactionDateAndTime.ok THEN Fail ELSE
    LET secondaryOrderId == ReadBytes(transactionDateAndTime.rest, 4) IN IF ~secondaryOrderId.ok THEN Fail ELSE
    LET secondaryOrderId2 == ReadBytes(secondaryOrderId.rest, 4) IN IF ~secondaryOrderId2.ok THEN Fail ELSE
    LET priority == ReadBytes(secondaryOrderId2.rest, 4) IN IF ~priority.ok THEN Fail ELSE
    LET price == ReadBytes(priority.rest, 8) IN IF ~price.ok THEN Fail ELSE
    LET displayQty == ReadBytes(price.rest, 4) IN IF ~displayQty.ok THEN Fail ELSE
    LET priority2 == ReadBytes(displayQty.rest, 4) IN IF ~priority2.ok THEN Fail ELSE
    LET price2 == ReadBytes(priority2.rest, 8) IN IF ~price2.ok THEN Fail ELSE
    LET displayQty2 == ReadBytes(price2.rest, 4) IN IF ~displayQty2.ok THEN Fail ELSE
    LET orderId == ReadBytes(displayQty2.rest, 4) IN IF ~orderId.ok THEN Fail ELSE
    LET secondaryExecId == ReadBytes(orderId.rest, 4) IN IF ~secondaryExecId.ok THEN Fail ELSE
    LET orderQty == ReadBytes(secondaryExecId.rest, 4) IN IF ~orderQty.ok THEN Fail ELSE
    LET ordStatus == ReadBytes(orderQty.rest, 1) IN IF ~ordStatus.ok THEN Fail ELSE
    LET ordRejReason == ReadBytes(ordStatus.rest, 1) IN IF ~ordRejReason.ok THEN Fail ELSE
    LET execType == ReadBytes(ordRejReason.rest, 1) IN IF ~execType.ok THEN Fail ELSE
    LET orderId2 == ReadBytes(execType.rest, 4) IN IF ~orderId2.ok THEN Fail ELSE
    LET secondaryExecId2 == ReadBytes(orderId2.rest, 4) IN IF ~secondaryExecId2.ok THEN Fail ELSE
    LET orderQty2 == ReadBytes(secondaryExecId2.rest, 4) IN IF ~orderQty2.ok THEN Fail ELSE
    LET ordStatus2 == ReadBytes(orderQty2.rest, 1) IN IF ~ordStatus2.ok THEN Fail ELSE
    LET ordRejReason2 == ReadBytes(ordStatus2.rest, 1) IN IF ~ordRejReason2.ok THEN Fail ELSE
    LET execType2 == ReadBytes(ordRejReason2.rest, 1) IN IF ~execType2.ok THEN Fail ELSE
    LET requestId == ReadBytes(execType2.rest, 4) IN IF ~requestId.ok THEN Fail ELSE
    LET clientDataId == ReadBytes(requestId.rest, 2) IN IF ~clientDataId.ok THEN Fail ELSE
    Ok([ sequenceNumber         |-> sequenceNumber.value,
         securityCode           |-> securityCode.value,
         transactionDateAndTime |-> transactionDateAndTime.value,
         secondaryOrderId       |-> secondaryOrderId.value,
         secondaryOrderId2      |-> secondaryOrderId2.value,
         priority               |-> priority.value,
         price                  |-> price.value,
         displayQty             |-> displayQty.value,
         priority2              |-> priority2.value,
         price2                 |-> price2.value,
         displayQty2            |-> displayQty2.value,
         orderId                |-> orderId.value,
         secondaryExecId        |-> secondaryExecId.value,
         orderQty               |-> orderQty.value,
         ordStatus              |-> ordStatus.value,
         ordRejReason           |-> ordRejReason.value,
         execType               |-> execType.value,
         orderId2               |-> orderId2.value,
         secondaryExecId2       |-> secondaryExecId2.value,
         orderQty2              |-> orderQty2.value,
         ordStatus2             |-> ordStatus2.value,
         ordRejReason2          |-> ordRejReason2.value,
         execType2              |-> execType2.value,
         requestId              |-> requestId.value,
         clientDataId           |-> clientDataId.value ], clientDataId.rest)

ZeroQuoteStatusMessage ==
    [ sequenceNumber         |-> [i \in 1 .. 4 |-> 0],
      securityCode           |-> [i \in 1 .. 4 |-> 0],
      transactionDateAndTime |-> [i \in 1 .. 8 |-> 0],
      secondaryOrderId       |-> [i \in 1 .. 4 |-> 0],
      secondaryOrderId2      |-> [i \in 1 .. 4 |-> 0],
      priority               |-> [i \in 1 .. 4 |-> 0],
      price                  |-> [i \in 1 .. 8 |-> 0],
      displayQty             |-> [i \in 1 .. 4 |-> 0],
      priority2              |-> [i \in 1 .. 4 |-> 0],
      price2                 |-> [i \in 1 .. 8 |-> 0],
      displayQty2            |-> [i \in 1 .. 4 |-> 0],
      orderId                |-> [i \in 1 .. 4 |-> 0],
      secondaryExecId        |-> [i \in 1 .. 4 |-> 0],
      orderQty               |-> [i \in 1 .. 4 |-> 0],
      ordStatus              |-> [i \in 1 .. 1 |-> 0],
      ordRejReason           |-> [i \in 1 .. 1 |-> 0],
      execType               |-> [i \in 1 .. 1 |-> 0],
      orderId2               |-> [i \in 1 .. 4 |-> 0],
      secondaryExecId2       |-> [i \in 1 .. 4 |-> 0],
      orderQty2              |-> [i \in 1 .. 4 |-> 0],
      ordStatus2             |-> [i \in 1 .. 1 |-> 0],
      ordRejReason2          |-> [i \in 1 .. 1 |-> 0],
      execType2              |-> [i \in 1 .. 1 |-> 0],
      requestId              |-> [i \in 1 .. 4 |-> 0],
      clientDataId           |-> [i \in 1 .. 2 |-> 0] ]

(* Quote Status Message at zero, then each field in turn at the values it is checked at *)
CheckedQuoteStatusMessage ==
    { ZeroQuoteStatusMessage }
        \cup { [ZeroQuoteStatusMessage EXCEPT !.sequenceNumber = one] : one \in Sample(4) }
        \cup { [ZeroQuoteStatusMessage EXCEPT !.securityCode = one] : one \in Sample(4) }
        \cup { [ZeroQuoteStatusMessage EXCEPT !.transactionDateAndTime = one] : one \in Sample(8) }
        \cup { [ZeroQuoteStatusMessage EXCEPT !.secondaryOrderId = one] : one \in Sample(4) }
        \cup { [ZeroQuoteStatusMessage EXCEPT !.secondaryOrderId2 = one] : one \in Sample(4) }
        \cup { [ZeroQuoteStatusMessage EXCEPT !.priority = one] : one \in Sample(4) }
        \cup { [ZeroQuoteStatusMessage EXCEPT !.price = one] : one \in Sample(8) }
        \cup { [ZeroQuoteStatusMessage EXCEPT !.displayQty = one] : one \in Sample(4) }
        \cup { [ZeroQuoteStatusMessage EXCEPT !.priority2 = one] : one \in Sample(4) }
        \cup { [ZeroQuoteStatusMessage EXCEPT !.price2 = one] : one \in Sample(8) }
        \cup { [ZeroQuoteStatusMessage EXCEPT !.displayQty2 = one] : one \in Sample(4) }
        \cup { [ZeroQuoteStatusMessage EXCEPT !.orderId = one] : one \in Sample(4) }
        \cup { [ZeroQuoteStatusMessage EXCEPT !.secondaryExecId = one] : one \in Sample(4) }
        \cup { [ZeroQuoteStatusMessage EXCEPT !.orderQty = one] : one \in Sample(4) }
        \cup { [ZeroQuoteStatusMessage EXCEPT !.ordStatus = one] : one \in Sample(1) }
        \cup { [ZeroQuoteStatusMessage EXCEPT !.ordRejReason = one] : one \in Sample(1) }
        \cup { [ZeroQuoteStatusMessage EXCEPT !.execType = one] : one \in Sample(1) }
        \cup { [ZeroQuoteStatusMessage EXCEPT !.orderId2 = one] : one \in Sample(4) }
        \cup { [ZeroQuoteStatusMessage EXCEPT !.secondaryExecId2 = one] : one \in Sample(4) }
        \cup { [ZeroQuoteStatusMessage EXCEPT !.orderQty2 = one] : one \in Sample(4) }
        \cup { [ZeroQuoteStatusMessage EXCEPT !.ordStatus2 = one] : one \in Sample(1) }
        \cup { [ZeroQuoteStatusMessage EXCEPT !.ordRejReason2 = one] : one \in Sample(1) }
        \cup { [ZeroQuoteStatusMessage EXCEPT !.execType2 = one] : one \in Sample(1) }
        \cup { [ZeroQuoteStatusMessage EXCEPT !.requestId = one] : one \in Sample(4) }
        \cup { [ZeroQuoteStatusMessage EXCEPT !.clientDataId = one] : one \in Sample(2) }

(***************************************************************************)
(* Order Cancel Reject Message: 23 bytes                                   *)
(***************************************************************************)

OrderCancelRejectMessage ==
    [ sequenceNumber         : Sample(4),
      transactionDateAndTime : Sample(8),
      orderId                : Sample(4),
      ordStatus              : Sample(1),
      cxlRejResponseTo       : Sample(1),
      cxlRejReason           : Sample(1),
      requestId              : Sample(4) ]

EncodeOrderCancelRejectMessage(message) ==
    message.sequenceNumber
        \o message.transactionDateAndTime
        \o message.orderId
        \o message.ordStatus
        \o message.cxlRejResponseTo
        \o message.cxlRejReason
        \o message.requestId

DecodeOrderCancelRejectMessage(bytes) ==
    LET sequenceNumber == ReadBytes(bytes, 4) IN IF ~sequenceNumber.ok THEN Fail ELSE
    LET transactionDateAndTime == ReadBytes(sequenceNumber.rest, 8) IN IF ~transactionDateAndTime.ok THEN Fail ELSE
    LET orderId == ReadBytes(transactionDateAndTime.rest, 4) IN IF ~orderId.ok THEN Fail ELSE
    LET ordStatus == ReadBytes(orderId.rest, 1) IN IF ~ordStatus.ok THEN Fail ELSE
    LET cxlRejResponseTo == ReadBytes(ordStatus.rest, 1) IN IF ~cxlRejResponseTo.ok THEN Fail ELSE
    LET cxlRejReason == ReadBytes(cxlRejResponseTo.rest, 1) IN IF ~cxlRejReason.ok THEN Fail ELSE
    LET requestId == ReadBytes(cxlRejReason.rest, 4) IN IF ~requestId.ok THEN Fail ELSE
    Ok([ sequenceNumber         |-> sequenceNumber.value,
         transactionDateAndTime |-> transactionDateAndTime.value,
         orderId                |-> orderId.value,
         ordStatus              |-> ordStatus.value,
         cxlRejResponseTo       |-> cxlRejResponseTo.value,
         cxlRejReason           |-> cxlRejReason.value,
         requestId              |-> requestId.value ], requestId.rest)

ZeroOrderCancelRejectMessage ==
    [ sequenceNumber         |-> [i \in 1 .. 4 |-> 0],
      transactionDateAndTime |-> [i \in 1 .. 8 |-> 0],
      orderId                |-> [i \in 1 .. 4 |-> 0],
      ordStatus              |-> [i \in 1 .. 1 |-> 0],
      cxlRejResponseTo       |-> [i \in 1 .. 1 |-> 0],
      cxlRejReason           |-> [i \in 1 .. 1 |-> 0],
      requestId              |-> [i \in 1 .. 4 |-> 0] ]

(* Order Cancel Reject Message at zero, then each field in turn at the values it is checked at *)
CheckedOrderCancelRejectMessage ==
    { ZeroOrderCancelRejectMessage }
        \cup { [ZeroOrderCancelRejectMessage EXCEPT !.sequenceNumber = one] : one \in Sample(4) }
        \cup { [ZeroOrderCancelRejectMessage EXCEPT !.transactionDateAndTime = one] : one \in Sample(8) }
        \cup { [ZeroOrderCancelRejectMessage EXCEPT !.orderId = one] : one \in Sample(4) }
        \cup { [ZeroOrderCancelRejectMessage EXCEPT !.ordStatus = one] : one \in Sample(1) }
        \cup { [ZeroOrderCancelRejectMessage EXCEPT !.cxlRejResponseTo = one] : one \in Sample(1) }
        \cup { [ZeroOrderCancelRejectMessage EXCEPT !.cxlRejReason = one] : one \in Sample(1) }
        \cup { [ZeroOrderCancelRejectMessage EXCEPT !.requestId = one] : one \in Sample(4) }

(***************************************************************************)
(* Mass Orderquote Cancellation Completion Message: 18 bytes               *)
(***************************************************************************)

MassOrderquoteCancellationCompletionMessage ==
    [ sequenceNumber         : Sample(4),
      transactionDateAndTime : Sample(8),
      tradingUnit            : Sample(1),
      orderOrQuoteCancel     : Sample(1),
      requestId              : Sample(4) ]

EncodeMassOrderquoteCancellationCompletionMessage(message) ==
    message.sequenceNumber
        \o message.transactionDateAndTime
        \o message.tradingUnit
        \o message.orderOrQuoteCancel
        \o message.requestId

DecodeMassOrderquoteCancellationCompletionMessage(bytes) ==
    LET sequenceNumber == ReadBytes(bytes, 4) IN IF ~sequenceNumber.ok THEN Fail ELSE
    LET transactionDateAndTime == ReadBytes(sequenceNumber.rest, 8) IN IF ~transactionDateAndTime.ok THEN Fail ELSE
    LET tradingUnit == ReadBytes(transactionDateAndTime.rest, 1) IN IF ~tradingUnit.ok THEN Fail ELSE
    LET orderOrQuoteCancel == ReadBytes(tradingUnit.rest, 1) IN IF ~orderOrQuoteCancel.ok THEN Fail ELSE
    LET requestId == ReadBytes(orderOrQuoteCancel.rest, 4) IN IF ~requestId.ok THEN Fail ELSE
    Ok([ sequenceNumber         |-> sequenceNumber.value,
         transactionDateAndTime |-> transactionDateAndTime.value,
         tradingUnit            |-> tradingUnit.value,
         orderOrQuoteCancel     |-> orderOrQuoteCancel.value,
         requestId              |-> requestId.value ], requestId.rest)

ZeroMassOrderquoteCancellationCompletionMessage ==
    [ sequenceNumber         |-> [i \in 1 .. 4 |-> 0],
      transactionDateAndTime |-> [i \in 1 .. 8 |-> 0],
      tradingUnit            |-> [i \in 1 .. 1 |-> 0],
      orderOrQuoteCancel     |-> [i \in 1 .. 1 |-> 0],
      requestId              |-> [i \in 1 .. 4 |-> 0] ]

(* Mass Orderquote Cancellation Completion Message at zero, then each field in turn at the values it is checked at *)
CheckedMassOrderquoteCancellationCompletionMessage ==
    { ZeroMassOrderquoteCancellationCompletionMessage }
        \cup { [ZeroMassOrderquoteCancellationCompletionMessage EXCEPT !.sequenceNumber = one] : one \in Sample(4) }
        \cup { [ZeroMassOrderquoteCancellationCompletionMessage EXCEPT !.transactionDateAndTime = one] : one \in Sample(8) }
        \cup { [ZeroMassOrderquoteCancellationCompletionMessage EXCEPT !.tradingUnit = one] : one \in Sample(1) }
        \cup { [ZeroMassOrderquoteCancellationCompletionMessage EXCEPT !.orderOrQuoteCancel = one] : one \in Sample(1) }
        \cup { [ZeroMassOrderquoteCancellationCompletionMessage EXCEPT !.requestId = one] : one \in Sample(4) }

(***************************************************************************)
(* Mass Orderquote Cancellation Reject Message: 14 bytes                   *)
(***************************************************************************)

MassOrderquoteCancellationRejectMessage ==
    [ sequenceNumber         : Sample(4),
      transactionDateAndTime : Sample(8),
      tradingUnit            : Sample(1),
      massCancelRejectReason : Sample(1) ]

EncodeMassOrderquoteCancellationRejectMessage(message) ==
    message.sequenceNumber
        \o message.transactionDateAndTime
        \o message.tradingUnit
        \o message.massCancelRejectReason

DecodeMassOrderquoteCancellationRejectMessage(bytes) ==
    LET sequenceNumber == ReadBytes(bytes, 4) IN IF ~sequenceNumber.ok THEN Fail ELSE
    LET transactionDateAndTime == ReadBytes(sequenceNumber.rest, 8) IN IF ~transactionDateAndTime.ok THEN Fail ELSE
    LET tradingUnit == ReadBytes(transactionDateAndTime.rest, 1) IN IF ~tradingUnit.ok THEN Fail ELSE
    LET massCancelRejectReason == ReadBytes(tradingUnit.rest, 1) IN IF ~massCancelRejectReason.ok THEN Fail ELSE
    Ok([ sequenceNumber         |-> sequenceNumber.value,
         transactionDateAndTime |-> transactionDateAndTime.value,
         tradingUnit            |-> tradingUnit.value,
         massCancelRejectReason |-> massCancelRejectReason.value ], massCancelRejectReason.rest)

ZeroMassOrderquoteCancellationRejectMessage ==
    [ sequenceNumber         |-> [i \in 1 .. 4 |-> 0],
      transactionDateAndTime |-> [i \in 1 .. 8 |-> 0],
      tradingUnit            |-> [i \in 1 .. 1 |-> 0],
      massCancelRejectReason |-> [i \in 1 .. 1 |-> 0] ]

(* Mass Orderquote Cancellation Reject Message at zero, then each field in turn at the values it is checked at *)
CheckedMassOrderquoteCancellationRejectMessage ==
    { ZeroMassOrderquoteCancellationRejectMessage }
        \cup { [ZeroMassOrderquoteCancellationRejectMessage EXCEPT !.sequenceNumber = one] : one \in Sample(4) }
        \cup { [ZeroMassOrderquoteCancellationRejectMessage EXCEPT !.transactionDateAndTime = one] : one \in Sample(8) }
        \cup { [ZeroMassOrderquoteCancellationRejectMessage EXCEPT !.tradingUnit = one] : one \in Sample(1) }
        \cup { [ZeroMassOrderquoteCancellationRejectMessage EXCEPT !.massCancelRejectReason = one] : one \in Sample(1) }

(***************************************************************************)
(* Business Message Reject Message: 83 bytes                               *)
(***************************************************************************)

BusinessMessageRejectMessage ==
    [ sequenceNumber         : Sample(4),
      transactionDateAndTime : Sample(8),
      refMsgType             : Sample(1),
      businessRejectReason   : Sample(1),
      textC65                : Sample(65),
      requestId              : Sample(4) ]

EncodeBusinessMessageRejectMessage(message) ==
    message.sequenceNumber
        \o message.transactionDateAndTime
        \o message.refMsgType
        \o message.businessRejectReason
        \o message.textC65
        \o message.requestId

DecodeBusinessMessageRejectMessage(bytes) ==
    LET sequenceNumber == ReadBytes(bytes, 4) IN IF ~sequenceNumber.ok THEN Fail ELSE
    LET transactionDateAndTime == ReadBytes(sequenceNumber.rest, 8) IN IF ~transactionDateAndTime.ok THEN Fail ELSE
    LET refMsgType == ReadBytes(transactionDateAndTime.rest, 1) IN IF ~refMsgType.ok THEN Fail ELSE
    LET businessRejectReason == ReadBytes(refMsgType.rest, 1) IN IF ~businessRejectReason.ok THEN Fail ELSE
    LET textC65 == ReadBytes(businessRejectReason.rest, 65) IN IF ~textC65.ok THEN Fail ELSE
    LET requestId == ReadBytes(textC65.rest, 4) IN IF ~requestId.ok THEN Fail ELSE
    Ok([ sequenceNumber         |-> sequenceNumber.value,
         transactionDateAndTime |-> transactionDateAndTime.value,
         refMsgType             |-> refMsgType.value,
         businessRejectReason   |-> businessRejectReason.value,
         textC65                |-> textC65.value,
         requestId              |-> requestId.value ], requestId.rest)

ZeroBusinessMessageRejectMessage ==
    [ sequenceNumber         |-> [i \in 1 .. 4 |-> 0],
      transactionDateAndTime |-> [i \in 1 .. 8 |-> 0],
      refMsgType             |-> [i \in 1 .. 1 |-> 0],
      businessRejectReason   |-> [i \in 1 .. 1 |-> 0],
      textC65                |-> [i \in 1 .. 65 |-> 0],
      requestId              |-> [i \in 1 .. 4 |-> 0] ]

(* Business Message Reject Message at zero, then each field in turn at the values it is checked at *)
CheckedBusinessMessageRejectMessage ==
    { ZeroBusinessMessageRejectMessage }
        \cup { [ZeroBusinessMessageRejectMessage EXCEPT !.sequenceNumber = one] : one \in Sample(4) }
        \cup { [ZeroBusinessMessageRejectMessage EXCEPT !.transactionDateAndTime = one] : one \in Sample(8) }
        \cup { [ZeroBusinessMessageRejectMessage EXCEPT !.refMsgType = one] : one \in Sample(1) }
        \cup { [ZeroBusinessMessageRejectMessage EXCEPT !.businessRejectReason = one] : one \in Sample(1) }
        \cup { [ZeroBusinessMessageRejectMessage EXCEPT !.textC65 = one] : one \in Sample(65) }
        \cup { [ZeroBusinessMessageRejectMessage EXCEPT !.requestId = one] : one \in Sample(4) }

(***************************************************************************)
(* Execution Private Information 2 Legs Message: 144 bytes                 *)
(***************************************************************************)

ExecutionPrivateInformation2LegsMessage ==
    [ sequenceNumber         : Sample(4),
      securityCode           : Sample(4),
      transactionDateAndTime : Sample(8),
      marketSegmentId        : Sample(4),
      tradingSessionId       : Sample(1),
      trdMatchId             : Sample(4),
      tradeType              : Sample(1),
      lastPx                 : Sample(8),
      lastQty                : Sample(4),
      grossTradeAmt          : Sample(8),
      designation            : Sample(1),
      marketMechanism        : Sample(1),
      algoFlag               : Sample(1),
      transactionCategory    : Sample(1),
      strategyTrdMatchId     : Sample(4),
      secondaryOrderId       : Sample(4),
      entryDate              : Sample(4),
      priority               : Sample(4),
      price                  : Sample(8),
      displayQty             : Sample(4),
      orderId                : Sample(4),
      secondaryExecId        : Sample(4),
      orderQty               : Sample(4),
      ordStatus              : Sample(1),
      ccpCode                : Sample(1),
      aggressorIndicator     : Sample(1),
      requestId              : Sample(4),
      clientDataId           : Sample(2),
      secondaryOrderId2      : Sample(4),
      entryDate2             : Sample(4),
      priority2              : Sample(4),
      price2                 : Sample(8),
      displayQty2            : Sample(4),
      orderId2               : Sample(4),
      secondaryExecId2       : Sample(4),
      orderQty2              : Sample(4),
      ordStatus2             : Sample(1),
      ccpCode2               : Sample(1),
      aggressorIndicator2    : Sample(1),
      requestId2             : Sample(4),
      clientDataId2          : Sample(2) ]

EncodeExecutionPrivateInformation2LegsMessage(message) ==
    message.sequenceNumber
        \o message.securityCode
        \o message.transactionDateAndTime
        \o message.marketSegmentId
        \o message.tradingSessionId
        \o message.trdMatchId
        \o message.tradeType
        \o message.lastPx
        \o message.lastQty
        \o message.grossTradeAmt
        \o message.designation
        \o message.marketMechanism
        \o message.algoFlag
        \o message.transactionCategory
        \o message.strategyTrdMatchId
        \o message.secondaryOrderId
        \o message.entryDate
        \o message.priority
        \o message.price
        \o message.displayQty
        \o message.orderId
        \o message.secondaryExecId
        \o message.orderQty
        \o message.ordStatus
        \o message.ccpCode
        \o message.aggressorIndicator
        \o message.requestId
        \o message.clientDataId
        \o message.secondaryOrderId2
        \o message.entryDate2
        \o message.priority2
        \o message.price2
        \o message.displayQty2
        \o message.orderId2
        \o message.secondaryExecId2
        \o message.orderQty2
        \o message.ordStatus2
        \o message.ccpCode2
        \o message.aggressorIndicator2
        \o message.requestId2
        \o message.clientDataId2

DecodeExecutionPrivateInformation2LegsMessage(bytes) ==
    LET sequenceNumber == ReadBytes(bytes, 4) IN IF ~sequenceNumber.ok THEN Fail ELSE
    LET securityCode == ReadBytes(sequenceNumber.rest, 4) IN IF ~securityCode.ok THEN Fail ELSE
    LET transactionDateAndTime == ReadBytes(securityCode.rest, 8) IN IF ~transactionDateAndTime.ok THEN Fail ELSE
    LET marketSegmentId == ReadBytes(transactionDateAndTime.rest, 4) IN IF ~marketSegmentId.ok THEN Fail ELSE
    LET tradingSessionId == ReadBytes(marketSegmentId.rest, 1) IN IF ~tradingSessionId.ok THEN Fail ELSE
    LET trdMatchId == ReadBytes(tradingSessionId.rest, 4) IN IF ~trdMatchId.ok THEN Fail ELSE
    LET tradeType == ReadBytes(trdMatchId.rest, 1) IN IF ~tradeType.ok THEN Fail ELSE
    LET lastPx == ReadBytes(tradeType.rest, 8) IN IF ~lastPx.ok THEN Fail ELSE
    LET lastQty == ReadBytes(lastPx.rest, 4) IN IF ~lastQty.ok THEN Fail ELSE
    LET grossTradeAmt == ReadBytes(lastQty.rest, 8) IN IF ~grossTradeAmt.ok THEN Fail ELSE
    LET designation == ReadBytes(grossTradeAmt.rest, 1) IN IF ~designation.ok THEN Fail ELSE
    LET marketMechanism == ReadBytes(designation.rest, 1) IN IF ~marketMechanism.ok THEN Fail ELSE
    LET algoFlag == ReadBytes(marketMechanism.rest, 1) IN IF ~algoFlag.ok THEN Fail ELSE
    LET transactionCategory == ReadBytes(algoFlag.rest, 1) IN IF ~transactionCategory.ok THEN Fail ELSE
    LET strategyTrdMatchId == ReadBytes(transactionCategory.rest, 4) IN IF ~strategyTrdMatchId.ok THEN Fail ELSE
    LET secondaryOrderId == ReadBytes(strategyTrdMatchId.rest, 4) IN IF ~secondaryOrderId.ok THEN Fail ELSE
    LET entryDate == ReadBytes(secondaryOrderId.rest, 4) IN IF ~entryDate.ok THEN Fail ELSE
    LET priority == ReadBytes(entryDate.rest, 4) IN IF ~priority.ok THEN Fail ELSE
    LET price == ReadBytes(priority.rest, 8) IN IF ~price.ok THEN Fail ELSE
    LET displayQty == ReadBytes(price.rest, 4) IN IF ~displayQty.ok THEN Fail ELSE
    LET orderId == ReadBytes(displayQty.rest, 4) IN IF ~orderId.ok THEN Fail ELSE
    LET secondaryExecId == ReadBytes(orderId.rest, 4) IN IF ~secondaryExecId.ok THEN Fail ELSE
    LET orderQty == ReadBytes(secondaryExecId.rest, 4) IN IF ~orderQty.ok THEN Fail ELSE
    LET ordStatus == ReadBytes(orderQty.rest, 1) IN IF ~ordStatus.ok THEN Fail ELSE
    LET ccpCode == ReadBytes(ordStatus.rest, 1) IN IF ~ccpCode.ok THEN Fail ELSE
    LET aggressorIndicator == ReadBytes(ccpCode.rest, 1) IN IF ~aggressorIndicator.ok THEN Fail ELSE
    LET requestId == ReadBytes(aggressorIndicator.rest, 4) IN IF ~requestId.ok THEN Fail ELSE
    LET clientDataId == ReadBytes(requestId.rest, 2) IN IF ~clientDataId.ok THEN Fail ELSE
    LET secondaryOrderId2 == ReadBytes(clientDataId.rest, 4) IN IF ~secondaryOrderId2.ok THEN Fail ELSE
    LET entryDate2 == ReadBytes(secondaryOrderId2.rest, 4) IN IF ~entryDate2.ok THEN Fail ELSE
    LET priority2 == ReadBytes(entryDate2.rest, 4) IN IF ~priority2.ok THEN Fail ELSE
    LET price2 == ReadBytes(priority2.rest, 8) IN IF ~price2.ok THEN Fail ELSE
    LET displayQty2 == ReadBytes(price2.rest, 4) IN IF ~displayQty2.ok THEN Fail ELSE
    LET orderId2 == ReadBytes(displayQty2.rest, 4) IN IF ~orderId2.ok THEN Fail ELSE
    LET secondaryExecId2 == ReadBytes(orderId2.rest, 4) IN IF ~secondaryExecId2.ok THEN Fail ELSE
    LET orderQty2 == ReadBytes(secondaryExecId2.rest, 4) IN IF ~orderQty2.ok THEN Fail ELSE
    LET ordStatus2 == ReadBytes(orderQty2.rest, 1) IN IF ~ordStatus2.ok THEN Fail ELSE
    LET ccpCode2 == ReadBytes(ordStatus2.rest, 1) IN IF ~ccpCode2.ok THEN Fail ELSE
    LET aggressorIndicator2 == ReadBytes(ccpCode2.rest, 1) IN IF ~aggressorIndicator2.ok THEN Fail ELSE
    LET requestId2 == ReadBytes(aggressorIndicator2.rest, 4) IN IF ~requestId2.ok THEN Fail ELSE
    LET clientDataId2 == ReadBytes(requestId2.rest, 2) IN IF ~clientDataId2.ok THEN Fail ELSE
    Ok([ sequenceNumber         |-> sequenceNumber.value,
         securityCode           |-> securityCode.value,
         transactionDateAndTime |-> transactionDateAndTime.value,
         marketSegmentId        |-> marketSegmentId.value,
         tradingSessionId       |-> tradingSessionId.value,
         trdMatchId             |-> trdMatchId.value,
         tradeType              |-> tradeType.value,
         lastPx                 |-> lastPx.value,
         lastQty                |-> lastQty.value,
         grossTradeAmt          |-> grossTradeAmt.value,
         designation            |-> designation.value,
         marketMechanism        |-> marketMechanism.value,
         algoFlag               |-> algoFlag.value,
         transactionCategory    |-> transactionCategory.value,
         strategyTrdMatchId     |-> strategyTrdMatchId.value,
         secondaryOrderId       |-> secondaryOrderId.value,
         entryDate              |-> entryDate.value,
         priority               |-> priority.value,
         price                  |-> price.value,
         displayQty             |-> displayQty.value,
         orderId                |-> orderId.value,
         secondaryExecId        |-> secondaryExecId.value,
         orderQty               |-> orderQty.value,
         ordStatus              |-> ordStatus.value,
         ccpCode                |-> ccpCode.value,
         aggressorIndicator     |-> aggressorIndicator.value,
         requestId              |-> requestId.value,
         clientDataId           |-> clientDataId.value,
         secondaryOrderId2      |-> secondaryOrderId2.value,
         entryDate2             |-> entryDate2.value,
         priority2              |-> priority2.value,
         price2                 |-> price2.value,
         displayQty2            |-> displayQty2.value,
         orderId2               |-> orderId2.value,
         secondaryExecId2       |-> secondaryExecId2.value,
         orderQty2              |-> orderQty2.value,
         ordStatus2             |-> ordStatus2.value,
         ccpCode2               |-> ccpCode2.value,
         aggressorIndicator2    |-> aggressorIndicator2.value,
         requestId2             |-> requestId2.value,
         clientDataId2          |-> clientDataId2.value ], clientDataId2.rest)

ZeroExecutionPrivateInformation2LegsMessage ==
    [ sequenceNumber         |-> [i \in 1 .. 4 |-> 0],
      securityCode           |-> [i \in 1 .. 4 |-> 0],
      transactionDateAndTime |-> [i \in 1 .. 8 |-> 0],
      marketSegmentId        |-> [i \in 1 .. 4 |-> 0],
      tradingSessionId       |-> [i \in 1 .. 1 |-> 0],
      trdMatchId             |-> [i \in 1 .. 4 |-> 0],
      tradeType              |-> [i \in 1 .. 1 |-> 0],
      lastPx                 |-> [i \in 1 .. 8 |-> 0],
      lastQty                |-> [i \in 1 .. 4 |-> 0],
      grossTradeAmt          |-> [i \in 1 .. 8 |-> 0],
      designation            |-> [i \in 1 .. 1 |-> 0],
      marketMechanism        |-> [i \in 1 .. 1 |-> 0],
      algoFlag               |-> [i \in 1 .. 1 |-> 0],
      transactionCategory    |-> [i \in 1 .. 1 |-> 0],
      strategyTrdMatchId     |-> [i \in 1 .. 4 |-> 0],
      secondaryOrderId       |-> [i \in 1 .. 4 |-> 0],
      entryDate              |-> [i \in 1 .. 4 |-> 0],
      priority               |-> [i \in 1 .. 4 |-> 0],
      price                  |-> [i \in 1 .. 8 |-> 0],
      displayQty             |-> [i \in 1 .. 4 |-> 0],
      orderId                |-> [i \in 1 .. 4 |-> 0],
      secondaryExecId        |-> [i \in 1 .. 4 |-> 0],
      orderQty               |-> [i \in 1 .. 4 |-> 0],
      ordStatus              |-> [i \in 1 .. 1 |-> 0],
      ccpCode                |-> [i \in 1 .. 1 |-> 0],
      aggressorIndicator     |-> [i \in 1 .. 1 |-> 0],
      requestId              |-> [i \in 1 .. 4 |-> 0],
      clientDataId           |-> [i \in 1 .. 2 |-> 0],
      secondaryOrderId2      |-> [i \in 1 .. 4 |-> 0],
      entryDate2             |-> [i \in 1 .. 4 |-> 0],
      priority2              |-> [i \in 1 .. 4 |-> 0],
      price2                 |-> [i \in 1 .. 8 |-> 0],
      displayQty2            |-> [i \in 1 .. 4 |-> 0],
      orderId2               |-> [i \in 1 .. 4 |-> 0],
      secondaryExecId2       |-> [i \in 1 .. 4 |-> 0],
      orderQty2              |-> [i \in 1 .. 4 |-> 0],
      ordStatus2             |-> [i \in 1 .. 1 |-> 0],
      ccpCode2               |-> [i \in 1 .. 1 |-> 0],
      aggressorIndicator2    |-> [i \in 1 .. 1 |-> 0],
      requestId2             |-> [i \in 1 .. 4 |-> 0],
      clientDataId2          |-> [i \in 1 .. 2 |-> 0] ]

(* Execution Private Information 2 Legs Message at zero, then each field in turn at the values it is checked at *)
CheckedExecutionPrivateInformation2LegsMessage ==
    { ZeroExecutionPrivateInformation2LegsMessage }
        \cup { [ZeroExecutionPrivateInformation2LegsMessage EXCEPT !.sequenceNumber = one] : one \in Sample(4) }
        \cup { [ZeroExecutionPrivateInformation2LegsMessage EXCEPT !.securityCode = one] : one \in Sample(4) }
        \cup { [ZeroExecutionPrivateInformation2LegsMessage EXCEPT !.transactionDateAndTime = one] : one \in Sample(8) }
        \cup { [ZeroExecutionPrivateInformation2LegsMessage EXCEPT !.marketSegmentId = one] : one \in Sample(4) }
        \cup { [ZeroExecutionPrivateInformation2LegsMessage EXCEPT !.tradingSessionId = one] : one \in Sample(1) }
        \cup { [ZeroExecutionPrivateInformation2LegsMessage EXCEPT !.trdMatchId = one] : one \in Sample(4) }
        \cup { [ZeroExecutionPrivateInformation2LegsMessage EXCEPT !.tradeType = one] : one \in Sample(1) }
        \cup { [ZeroExecutionPrivateInformation2LegsMessage EXCEPT !.lastPx = one] : one \in Sample(8) }
        \cup { [ZeroExecutionPrivateInformation2LegsMessage EXCEPT !.lastQty = one] : one \in Sample(4) }
        \cup { [ZeroExecutionPrivateInformation2LegsMessage EXCEPT !.grossTradeAmt = one] : one \in Sample(8) }
        \cup { [ZeroExecutionPrivateInformation2LegsMessage EXCEPT !.designation = one] : one \in Sample(1) }
        \cup { [ZeroExecutionPrivateInformation2LegsMessage EXCEPT !.marketMechanism = one] : one \in Sample(1) }
        \cup { [ZeroExecutionPrivateInformation2LegsMessage EXCEPT !.algoFlag = one] : one \in Sample(1) }
        \cup { [ZeroExecutionPrivateInformation2LegsMessage EXCEPT !.transactionCategory = one] : one \in Sample(1) }
        \cup { [ZeroExecutionPrivateInformation2LegsMessage EXCEPT !.strategyTrdMatchId = one] : one \in Sample(4) }
        \cup { [ZeroExecutionPrivateInformation2LegsMessage EXCEPT !.secondaryOrderId = one] : one \in Sample(4) }
        \cup { [ZeroExecutionPrivateInformation2LegsMessage EXCEPT !.entryDate = one] : one \in Sample(4) }
        \cup { [ZeroExecutionPrivateInformation2LegsMessage EXCEPT !.priority = one] : one \in Sample(4) }
        \cup { [ZeroExecutionPrivateInformation2LegsMessage EXCEPT !.price = one] : one \in Sample(8) }
        \cup { [ZeroExecutionPrivateInformation2LegsMessage EXCEPT !.displayQty = one] : one \in Sample(4) }
        \cup { [ZeroExecutionPrivateInformation2LegsMessage EXCEPT !.orderId = one] : one \in Sample(4) }
        \cup { [ZeroExecutionPrivateInformation2LegsMessage EXCEPT !.secondaryExecId = one] : one \in Sample(4) }
        \cup { [ZeroExecutionPrivateInformation2LegsMessage EXCEPT !.orderQty = one] : one \in Sample(4) }
        \cup { [ZeroExecutionPrivateInformation2LegsMessage EXCEPT !.ordStatus = one] : one \in Sample(1) }
        \cup { [ZeroExecutionPrivateInformation2LegsMessage EXCEPT !.ccpCode = one] : one \in Sample(1) }
        \cup { [ZeroExecutionPrivateInformation2LegsMessage EXCEPT !.aggressorIndicator = one] : one \in Sample(1) }
        \cup { [ZeroExecutionPrivateInformation2LegsMessage EXCEPT !.requestId = one] : one \in Sample(4) }
        \cup { [ZeroExecutionPrivateInformation2LegsMessage EXCEPT !.clientDataId = one] : one \in Sample(2) }
        \cup { [ZeroExecutionPrivateInformation2LegsMessage EXCEPT !.secondaryOrderId2 = one] : one \in Sample(4) }
        \cup { [ZeroExecutionPrivateInformation2LegsMessage EXCEPT !.entryDate2 = one] : one \in Sample(4) }
        \cup { [ZeroExecutionPrivateInformation2LegsMessage EXCEPT !.priority2 = one] : one \in Sample(4) }
        \cup { [ZeroExecutionPrivateInformation2LegsMessage EXCEPT !.price2 = one] : one \in Sample(8) }
        \cup { [ZeroExecutionPrivateInformation2LegsMessage EXCEPT !.displayQty2 = one] : one \in Sample(4) }
        \cup { [ZeroExecutionPrivateInformation2LegsMessage EXCEPT !.orderId2 = one] : one \in Sample(4) }
        \cup { [ZeroExecutionPrivateInformation2LegsMessage EXCEPT !.secondaryExecId2 = one] : one \in Sample(4) }
        \cup { [ZeroExecutionPrivateInformation2LegsMessage EXCEPT !.orderQty2 = one] : one \in Sample(4) }
        \cup { [ZeroExecutionPrivateInformation2LegsMessage EXCEPT !.ordStatus2 = one] : one \in Sample(1) }
        \cup { [ZeroExecutionPrivateInformation2LegsMessage EXCEPT !.ccpCode2 = one] : one \in Sample(1) }
        \cup { [ZeroExecutionPrivateInformation2LegsMessage EXCEPT !.aggressorIndicator2 = one] : one \in Sample(1) }
        \cup { [ZeroExecutionPrivateInformation2LegsMessage EXCEPT !.requestId2 = one] : one \in Sample(4) }
        \cup { [ZeroExecutionPrivateInformation2LegsMessage EXCEPT !.clientDataId2 = one] : one \in Sample(2) }

(***************************************************************************)
(* Trade Trade Amendment Or Cancellation 1 Leg Buy Private Information     *)
(* Message: 255 bytes                                                      *)
(***************************************************************************)

TradeTradeAmendmentOrCancellation1LegBuyPrivateInformationMessage ==
    [ sequenceNumber              : Sample(4),
      securityCode                : Sample(4),
      transactionDateAndTime      : Sample(8),
      marketSegmentId             : Sample(4),
      tradingSessionId            : Sample(1),
      trdMatchId                  : Sample(4),
      tradeType                   : Sample(1),
      lastPx                      : Sample(8),
      lastQty                     : Sample(4),
      grossTradeAmt               : Sample(8),
      designation                 : Sample(1),
      marketMechanism             : Sample(1),
      algoFlag                    : Sample(1),
      transactionCategory         : Sample(1),
      strategyTrdMatchId          : Sample(4),
      lastChangeFlag              : Sample(1),
      bencRfptFlag                : Sample(1),
      tradePriceCondition         : Sample(1),
      preTradeTransparencyWaiver  : Sample(1),
      deferralWaiver              : Sample(1),
      postDeferralPublicationType : Sample(1),
      publishDateAndTime          : Sample(8),
      tradeDate                   : Sample(8),
      tradeSessionDate            : Sample(4),
      amendedTradeType            : Sample(1),
      execRefId                   : Sample(4),
      amendedTradeDate            : Sample(4),
      broker                      : Sample(4),
      brokerTrader                : Sample(3),
      brokerText                  : Sample(15),
      cancelPreAmendment          : Sample(1),
      secondaryOrderId            : Sample(4),
      entryDate                   : Sample(4),
      priority                    : Sample(4),
      price                       : Sample(8),
      displayQty                  : Sample(4),
      orderId                     : Sample(4),
      secondaryExecId             : Sample(4),
      orderQty                    : Sample(4),
      ordStatus                   : Sample(1),
      ccpCode                     : Sample(1),
      aggressorIndicator          : Sample(1),
      requestId                   : Sample(4),
      clientDataId                : Sample(2),
      algorithmicTradeIndicator   : Sample(1),
      clientId                    : Sample(4),
      account                     : Sample(5),
      deaFlag                     : Sample(1),
      decisorId                   : Sample(4),
      executorId                  : Sample(4),
      liquidityProvisionActivity  : Sample(1),
      giveInMember                : Sample(4),
      firmMnemonic                : Sample(10),
      allocText                   : Sample(18),
      lastCapacity                : Sample(1),
      selfMatchPreventionId       : Sample(2),
      persistence                 : Sample(1),
      selfMatchPreventionType     : Sample(1),
      member                      : Sample(4),
      trader                      : Sample(3),
      subMember                   : Sample(1),
      crossId                     : Sample(4),
      ccv                         : Sample(20),
      orderSecurityCode           : Sample(4),
      externalMember              : Sample(4),
      riskReduction               : Sample(1) ]

EncodeTradeTradeAmendmentOrCancellation1LegBuyPrivateInformationMessage(message) ==
    message.sequenceNumber
        \o message.securityCode
        \o message.transactionDateAndTime
        \o message.marketSegmentId
        \o message.tradingSessionId
        \o message.trdMatchId
        \o message.tradeType
        \o message.lastPx
        \o message.lastQty
        \o message.grossTradeAmt
        \o message.designation
        \o message.marketMechanism
        \o message.algoFlag
        \o message.transactionCategory
        \o message.strategyTrdMatchId
        \o message.lastChangeFlag
        \o message.bencRfptFlag
        \o message.tradePriceCondition
        \o message.preTradeTransparencyWaiver
        \o message.deferralWaiver
        \o message.postDeferralPublicationType
        \o message.publishDateAndTime
        \o message.tradeDate
        \o message.tradeSessionDate
        \o message.amendedTradeType
        \o message.execRefId
        \o message.amendedTradeDate
        \o message.broker
        \o message.brokerTrader
        \o message.brokerText
        \o message.cancelPreAmendment
        \o message.secondaryOrderId
        \o message.entryDate
        \o message.priority
        \o message.price
        \o message.displayQty
        \o message.orderId
        \o message.secondaryExecId
        \o message.orderQty
        \o message.ordStatus
        \o message.ccpCode
        \o message.aggressorIndicator
        \o message.requestId
        \o message.clientDataId
        \o message.algorithmicTradeIndicator
        \o message.clientId
        \o message.account
        \o message.deaFlag
        \o message.decisorId
        \o message.executorId
        \o message.liquidityProvisionActivity
        \o message.giveInMember
        \o message.firmMnemonic
        \o message.allocText
        \o message.lastCapacity
        \o message.selfMatchPreventionId
        \o message.persistence
        \o message.selfMatchPreventionType
        \o message.member
        \o message.trader
        \o message.subMember
        \o message.crossId
        \o message.ccv
        \o message.orderSecurityCode
        \o message.externalMember
        \o message.riskReduction

DecodeTradeTradeAmendmentOrCancellation1LegBuyPrivateInformationMessage(bytes) ==
    LET sequenceNumber == ReadBytes(bytes, 4) IN IF ~sequenceNumber.ok THEN Fail ELSE
    LET securityCode == ReadBytes(sequenceNumber.rest, 4) IN IF ~securityCode.ok THEN Fail ELSE
    LET transactionDateAndTime == ReadBytes(securityCode.rest, 8) IN IF ~transactionDateAndTime.ok THEN Fail ELSE
    LET marketSegmentId == ReadBytes(transactionDateAndTime.rest, 4) IN IF ~marketSegmentId.ok THEN Fail ELSE
    LET tradingSessionId == ReadBytes(marketSegmentId.rest, 1) IN IF ~tradingSessionId.ok THEN Fail ELSE
    LET trdMatchId == ReadBytes(tradingSessionId.rest, 4) IN IF ~trdMatchId.ok THEN Fail ELSE
    LET tradeType == ReadBytes(trdMatchId.rest, 1) IN IF ~tradeType.ok THEN Fail ELSE
    LET lastPx == ReadBytes(tradeType.rest, 8) IN IF ~lastPx.ok THEN Fail ELSE
    LET lastQty == ReadBytes(lastPx.rest, 4) IN IF ~lastQty.ok THEN Fail ELSE
    LET grossTradeAmt == ReadBytes(lastQty.rest, 8) IN IF ~grossTradeAmt.ok THEN Fail ELSE
    LET designation == ReadBytes(grossTradeAmt.rest, 1) IN IF ~designation.ok THEN Fail ELSE
    LET marketMechanism == ReadBytes(designation.rest, 1) IN IF ~marketMechanism.ok THEN Fail ELSE
    LET algoFlag == ReadBytes(marketMechanism.rest, 1) IN IF ~algoFlag.ok THEN Fail ELSE
    LET transactionCategory == ReadBytes(algoFlag.rest, 1) IN IF ~transactionCategory.ok THEN Fail ELSE
    LET strategyTrdMatchId == ReadBytes(transactionCategory.rest, 4) IN IF ~strategyTrdMatchId.ok THEN Fail ELSE
    LET lastChangeFlag == ReadBytes(strategyTrdMatchId.rest, 1) IN IF ~lastChangeFlag.ok THEN Fail ELSE
    LET bencRfptFlag == ReadBytes(lastChangeFlag.rest, 1) IN IF ~bencRfptFlag.ok THEN Fail ELSE
    LET tradePriceCondition == ReadBytes(bencRfptFlag.rest, 1) IN IF ~tradePriceCondition.ok THEN Fail ELSE
    LET preTradeTransparencyWaiver == ReadBytes(tradePriceCondition.rest, 1) IN IF ~preTradeTransparencyWaiver.ok THEN Fail ELSE
    LET deferralWaiver == ReadBytes(preTradeTransparencyWaiver.rest, 1) IN IF ~deferralWaiver.ok THEN Fail ELSE
    LET postDeferralPublicationType == ReadBytes(deferralWaiver.rest, 1) IN IF ~postDeferralPublicationType.ok THEN Fail ELSE
    LET publishDateAndTime == ReadBytes(postDeferralPublicationType.rest, 8) IN IF ~publishDateAndTime.ok THEN Fail ELSE
    LET tradeDate == ReadBytes(publishDateAndTime.rest, 8) IN IF ~tradeDate.ok THEN Fail ELSE
    LET tradeSessionDate == ReadBytes(tradeDate.rest, 4) IN IF ~tradeSessionDate.ok THEN Fail ELSE
    LET amendedTradeType == ReadBytes(tradeSessionDate.rest, 1) IN IF ~amendedTradeType.ok THEN Fail ELSE
    LET execRefId == ReadBytes(amendedTradeType.rest, 4) IN IF ~execRefId.ok THEN Fail ELSE
    LET amendedTradeDate == ReadBytes(execRefId.rest, 4) IN IF ~amendedTradeDate.ok THEN Fail ELSE
    LET broker == ReadBytes(amendedTradeDate.rest, 4) IN IF ~broker.ok THEN Fail ELSE
    LET brokerTrader == ReadBytes(broker.rest, 3) IN IF ~brokerTrader.ok THEN Fail ELSE
    LET brokerText == ReadBytes(brokerTrader.rest, 15) IN IF ~brokerText.ok THEN Fail ELSE
    LET cancelPreAmendment == ReadBytes(brokerText.rest, 1) IN IF ~cancelPreAmendment.ok THEN Fail ELSE
    LET secondaryOrderId == ReadBytes(cancelPreAmendment.rest, 4) IN IF ~secondaryOrderId.ok THEN Fail ELSE
    LET entryDate == ReadBytes(secondaryOrderId.rest, 4) IN IF ~entryDate.ok THEN Fail ELSE
    LET priority == ReadBytes(entryDate.rest, 4) IN IF ~priority.ok THEN Fail ELSE
    LET price == ReadBytes(priority.rest, 8) IN IF ~price.ok THEN Fail ELSE
    LET displayQty == ReadBytes(price.rest, 4) IN IF ~displayQty.ok THEN Fail ELSE
    LET orderId == ReadBytes(displayQty.rest, 4) IN IF ~orderId.ok THEN Fail ELSE
    LET secondaryExecId == ReadBytes(orderId.rest, 4) IN IF ~secondaryExecId.ok THEN Fail ELSE
    LET orderQty == ReadBytes(secondaryExecId.rest, 4) IN IF ~orderQty.ok THEN Fail ELSE
    LET ordStatus == ReadBytes(orderQty.rest, 1) IN IF ~ordStatus.ok THEN Fail ELSE
    LET ccpCode == ReadBytes(ordStatus.rest, 1) IN IF ~ccpCode.ok THEN Fail ELSE
    LET aggressorIndicator == ReadBytes(ccpCode.rest, 1) IN IF ~aggressorIndicator.ok THEN Fail ELSE
    LET requestId == ReadBytes(aggressorIndicator.rest, 4) IN IF ~requestId.ok THEN Fail ELSE
    LET clientDataId == ReadBytes(requestId.rest, 2) IN IF ~clientDataId.ok THEN Fail ELSE
    LET algorithmicTradeIndicator == ReadBytes(clientDataId.rest, 1) IN IF ~algorithmicTradeIndicator.ok THEN Fail ELSE
    LET clientId == ReadBytes(algorithmicTradeIndicator.rest, 4) IN IF ~clientId.ok THEN Fail ELSE
    LET account == ReadBytes(clientId.rest, 5) IN IF ~account.ok THEN Fail ELSE
    LET deaFlag == ReadBytes(account.rest, 1) IN IF ~deaFlag.ok THEN Fail ELSE
    LET decisorId == ReadBytes(deaFlag.rest, 4) IN IF ~decisorId.ok THEN Fail ELSE
    LET executorId == ReadBytes(decisorId.rest, 4) IN IF ~executorId.ok THEN Fail ELSE
    LET liquidityProvisionActivity == ReadBytes(executorId.rest, 1) IN IF ~liquidityProvisionActivity.ok THEN Fail ELSE
    LET giveInMember == ReadBytes(liquidityProvisionActivity.rest, 4) IN IF ~giveInMember.ok THEN Fail ELSE
    LET firmMnemonic == ReadBytes(giveInMember.rest, 10) IN IF ~firmMnemonic.ok THEN Fail ELSE
    LET allocText == ReadBytes(firmMnemonic.rest, 18) IN IF ~allocText.ok THEN Fail ELSE
    LET lastCapacity == ReadBytes(allocText.rest, 1) IN IF ~lastCapacity.ok THEN Fail ELSE
    LET selfMatchPreventionId == ReadBytes(lastCapacity.rest, 2) IN IF ~selfMatchPreventionId.ok THEN Fail ELSE
    LET persistence == ReadBytes(selfMatchPreventionId.rest, 1) IN IF ~persistence.ok THEN Fail ELSE
    LET selfMatchPreventionType == ReadBytes(persistence.rest, 1) IN IF ~selfMatchPreventionType.ok THEN Fail ELSE
    LET member == ReadBytes(selfMatchPreventionType.rest, 4) IN IF ~member.ok THEN Fail ELSE
    LET trader == ReadBytes(member.rest, 3) IN IF ~trader.ok THEN Fail ELSE
    LET subMember == ReadBytes(trader.rest, 1) IN IF ~subMember.ok THEN Fail ELSE
    LET crossId == ReadBytes(subMember.rest, 4) IN IF ~crossId.ok THEN Fail ELSE
    LET ccv == ReadBytes(crossId.rest, 20) IN IF ~ccv.ok THEN Fail ELSE
    LET orderSecurityCode == ReadBytes(ccv.rest, 4) IN IF ~orderSecurityCode.ok THEN Fail ELSE
    LET externalMember == ReadBytes(orderSecurityCode.rest, 4) IN IF ~externalMember.ok THEN Fail ELSE
    LET riskReduction == ReadBytes(externalMember.rest, 1) IN IF ~riskReduction.ok THEN Fail ELSE
    Ok([ sequenceNumber              |-> sequenceNumber.value,
         securityCode                |-> securityCode.value,
         transactionDateAndTime      |-> transactionDateAndTime.value,
         marketSegmentId             |-> marketSegmentId.value,
         tradingSessionId            |-> tradingSessionId.value,
         trdMatchId                  |-> trdMatchId.value,
         tradeType                   |-> tradeType.value,
         lastPx                      |-> lastPx.value,
         lastQty                     |-> lastQty.value,
         grossTradeAmt               |-> grossTradeAmt.value,
         designation                 |-> designation.value,
         marketMechanism             |-> marketMechanism.value,
         algoFlag                    |-> algoFlag.value,
         transactionCategory         |-> transactionCategory.value,
         strategyTrdMatchId          |-> strategyTrdMatchId.value,
         lastChangeFlag              |-> lastChangeFlag.value,
         bencRfptFlag                |-> bencRfptFlag.value,
         tradePriceCondition         |-> tradePriceCondition.value,
         preTradeTransparencyWaiver  |-> preTradeTransparencyWaiver.value,
         deferralWaiver              |-> deferralWaiver.value,
         postDeferralPublicationType |-> postDeferralPublicationType.value,
         publishDateAndTime          |-> publishDateAndTime.value,
         tradeDate                   |-> tradeDate.value,
         tradeSessionDate            |-> tradeSessionDate.value,
         amendedTradeType            |-> amendedTradeType.value,
         execRefId                   |-> execRefId.value,
         amendedTradeDate            |-> amendedTradeDate.value,
         broker                      |-> broker.value,
         brokerTrader                |-> brokerTrader.value,
         brokerText                  |-> brokerText.value,
         cancelPreAmendment          |-> cancelPreAmendment.value,
         secondaryOrderId            |-> secondaryOrderId.value,
         entryDate                   |-> entryDate.value,
         priority                    |-> priority.value,
         price                       |-> price.value,
         displayQty                  |-> displayQty.value,
         orderId                     |-> orderId.value,
         secondaryExecId             |-> secondaryExecId.value,
         orderQty                    |-> orderQty.value,
         ordStatus                   |-> ordStatus.value,
         ccpCode                     |-> ccpCode.value,
         aggressorIndicator          |-> aggressorIndicator.value,
         requestId                   |-> requestId.value,
         clientDataId                |-> clientDataId.value,
         algorithmicTradeIndicator   |-> algorithmicTradeIndicator.value,
         clientId                    |-> clientId.value,
         account                     |-> account.value,
         deaFlag                     |-> deaFlag.value,
         decisorId                   |-> decisorId.value,
         executorId                  |-> executorId.value,
         liquidityProvisionActivity  |-> liquidityProvisionActivity.value,
         giveInMember                |-> giveInMember.value,
         firmMnemonic                |-> firmMnemonic.value,
         allocText                   |-> allocText.value,
         lastCapacity                |-> lastCapacity.value,
         selfMatchPreventionId       |-> selfMatchPreventionId.value,
         persistence                 |-> persistence.value,
         selfMatchPreventionType     |-> selfMatchPreventionType.value,
         member                      |-> member.value,
         trader                      |-> trader.value,
         subMember                   |-> subMember.value,
         crossId                     |-> crossId.value,
         ccv                         |-> ccv.value,
         orderSecurityCode           |-> orderSecurityCode.value,
         externalMember              |-> externalMember.value,
         riskReduction               |-> riskReduction.value ], riskReduction.rest)

ZeroTradeTradeAmendmentOrCancellation1LegBuyPrivateInformationMessage ==
    [ sequenceNumber              |-> [i \in 1 .. 4 |-> 0],
      securityCode                |-> [i \in 1 .. 4 |-> 0],
      transactionDateAndTime      |-> [i \in 1 .. 8 |-> 0],
      marketSegmentId             |-> [i \in 1 .. 4 |-> 0],
      tradingSessionId            |-> [i \in 1 .. 1 |-> 0],
      trdMatchId                  |-> [i \in 1 .. 4 |-> 0],
      tradeType                   |-> [i \in 1 .. 1 |-> 0],
      lastPx                      |-> [i \in 1 .. 8 |-> 0],
      lastQty                     |-> [i \in 1 .. 4 |-> 0],
      grossTradeAmt               |-> [i \in 1 .. 8 |-> 0],
      designation                 |-> [i \in 1 .. 1 |-> 0],
      marketMechanism             |-> [i \in 1 .. 1 |-> 0],
      algoFlag                    |-> [i \in 1 .. 1 |-> 0],
      transactionCategory         |-> [i \in 1 .. 1 |-> 0],
      strategyTrdMatchId          |-> [i \in 1 .. 4 |-> 0],
      lastChangeFlag              |-> [i \in 1 .. 1 |-> 0],
      bencRfptFlag                |-> [i \in 1 .. 1 |-> 0],
      tradePriceCondition         |-> [i \in 1 .. 1 |-> 0],
      preTradeTransparencyWaiver  |-> [i \in 1 .. 1 |-> 0],
      deferralWaiver              |-> [i \in 1 .. 1 |-> 0],
      postDeferralPublicationType |-> [i \in 1 .. 1 |-> 0],
      publishDateAndTime          |-> [i \in 1 .. 8 |-> 0],
      tradeDate                   |-> [i \in 1 .. 8 |-> 0],
      tradeSessionDate            |-> [i \in 1 .. 4 |-> 0],
      amendedTradeType            |-> [i \in 1 .. 1 |-> 0],
      execRefId                   |-> [i \in 1 .. 4 |-> 0],
      amendedTradeDate            |-> [i \in 1 .. 4 |-> 0],
      broker                      |-> [i \in 1 .. 4 |-> 0],
      brokerTrader                |-> [i \in 1 .. 3 |-> 0],
      brokerText                  |-> [i \in 1 .. 15 |-> 0],
      cancelPreAmendment          |-> [i \in 1 .. 1 |-> 0],
      secondaryOrderId            |-> [i \in 1 .. 4 |-> 0],
      entryDate                   |-> [i \in 1 .. 4 |-> 0],
      priority                    |-> [i \in 1 .. 4 |-> 0],
      price                       |-> [i \in 1 .. 8 |-> 0],
      displayQty                  |-> [i \in 1 .. 4 |-> 0],
      orderId                     |-> [i \in 1 .. 4 |-> 0],
      secondaryExecId             |-> [i \in 1 .. 4 |-> 0],
      orderQty                    |-> [i \in 1 .. 4 |-> 0],
      ordStatus                   |-> [i \in 1 .. 1 |-> 0],
      ccpCode                     |-> [i \in 1 .. 1 |-> 0],
      aggressorIndicator          |-> [i \in 1 .. 1 |-> 0],
      requestId                   |-> [i \in 1 .. 4 |-> 0],
      clientDataId                |-> [i \in 1 .. 2 |-> 0],
      algorithmicTradeIndicator   |-> [i \in 1 .. 1 |-> 0],
      clientId                    |-> [i \in 1 .. 4 |-> 0],
      account                     |-> [i \in 1 .. 5 |-> 0],
      deaFlag                     |-> [i \in 1 .. 1 |-> 0],
      decisorId                   |-> [i \in 1 .. 4 |-> 0],
      executorId                  |-> [i \in 1 .. 4 |-> 0],
      liquidityProvisionActivity  |-> [i \in 1 .. 1 |-> 0],
      giveInMember                |-> [i \in 1 .. 4 |-> 0],
      firmMnemonic                |-> [i \in 1 .. 10 |-> 0],
      allocText                   |-> [i \in 1 .. 18 |-> 0],
      lastCapacity                |-> [i \in 1 .. 1 |-> 0],
      selfMatchPreventionId       |-> [i \in 1 .. 2 |-> 0],
      persistence                 |-> [i \in 1 .. 1 |-> 0],
      selfMatchPreventionType     |-> [i \in 1 .. 1 |-> 0],
      member                      |-> [i \in 1 .. 4 |-> 0],
      trader                      |-> [i \in 1 .. 3 |-> 0],
      subMember                   |-> [i \in 1 .. 1 |-> 0],
      crossId                     |-> [i \in 1 .. 4 |-> 0],
      ccv                         |-> [i \in 1 .. 20 |-> 0],
      orderSecurityCode           |-> [i \in 1 .. 4 |-> 0],
      externalMember              |-> [i \in 1 .. 4 |-> 0],
      riskReduction               |-> [i \in 1 .. 1 |-> 0] ]

(* Trade Trade Amendment Or Cancellation 1 Leg Buy Private Information Message at zero, then each field in turn at the values it is checked at *)
CheckedTradeTradeAmendmentOrCancellation1LegBuyPrivateInformationMessage ==
    { ZeroTradeTradeAmendmentOrCancellation1LegBuyPrivateInformationMessage }
        \cup { [ZeroTradeTradeAmendmentOrCancellation1LegBuyPrivateInformationMessage EXCEPT !.sequenceNumber = one] : one \in Sample(4) }
        \cup { [ZeroTradeTradeAmendmentOrCancellation1LegBuyPrivateInformationMessage EXCEPT !.securityCode = one] : one \in Sample(4) }
        \cup { [ZeroTradeTradeAmendmentOrCancellation1LegBuyPrivateInformationMessage EXCEPT !.transactionDateAndTime = one] : one \in Sample(8) }
        \cup { [ZeroTradeTradeAmendmentOrCancellation1LegBuyPrivateInformationMessage EXCEPT !.marketSegmentId = one] : one \in Sample(4) }
        \cup { [ZeroTradeTradeAmendmentOrCancellation1LegBuyPrivateInformationMessage EXCEPT !.tradingSessionId = one] : one \in Sample(1) }
        \cup { [ZeroTradeTradeAmendmentOrCancellation1LegBuyPrivateInformationMessage EXCEPT !.trdMatchId = one] : one \in Sample(4) }
        \cup { [ZeroTradeTradeAmendmentOrCancellation1LegBuyPrivateInformationMessage EXCEPT !.tradeType = one] : one \in Sample(1) }
        \cup { [ZeroTradeTradeAmendmentOrCancellation1LegBuyPrivateInformationMessage EXCEPT !.lastPx = one] : one \in Sample(8) }
        \cup { [ZeroTradeTradeAmendmentOrCancellation1LegBuyPrivateInformationMessage EXCEPT !.lastQty = one] : one \in Sample(4) }
        \cup { [ZeroTradeTradeAmendmentOrCancellation1LegBuyPrivateInformationMessage EXCEPT !.grossTradeAmt = one] : one \in Sample(8) }
        \cup { [ZeroTradeTradeAmendmentOrCancellation1LegBuyPrivateInformationMessage EXCEPT !.designation = one] : one \in Sample(1) }
        \cup { [ZeroTradeTradeAmendmentOrCancellation1LegBuyPrivateInformationMessage EXCEPT !.marketMechanism = one] : one \in Sample(1) }
        \cup { [ZeroTradeTradeAmendmentOrCancellation1LegBuyPrivateInformationMessage EXCEPT !.algoFlag = one] : one \in Sample(1) }
        \cup { [ZeroTradeTradeAmendmentOrCancellation1LegBuyPrivateInformationMessage EXCEPT !.transactionCategory = one] : one \in Sample(1) }
        \cup { [ZeroTradeTradeAmendmentOrCancellation1LegBuyPrivateInformationMessage EXCEPT !.strategyTrdMatchId = one] : one \in Sample(4) }
        \cup { [ZeroTradeTradeAmendmentOrCancellation1LegBuyPrivateInformationMessage EXCEPT !.lastChangeFlag = one] : one \in Sample(1) }
        \cup { [ZeroTradeTradeAmendmentOrCancellation1LegBuyPrivateInformationMessage EXCEPT !.bencRfptFlag = one] : one \in Sample(1) }
        \cup { [ZeroTradeTradeAmendmentOrCancellation1LegBuyPrivateInformationMessage EXCEPT !.tradePriceCondition = one] : one \in Sample(1) }
        \cup { [ZeroTradeTradeAmendmentOrCancellation1LegBuyPrivateInformationMessage EXCEPT !.preTradeTransparencyWaiver = one] : one \in Sample(1) }
        \cup { [ZeroTradeTradeAmendmentOrCancellation1LegBuyPrivateInformationMessage EXCEPT !.deferralWaiver = one] : one \in Sample(1) }
        \cup { [ZeroTradeTradeAmendmentOrCancellation1LegBuyPrivateInformationMessage EXCEPT !.postDeferralPublicationType = one] : one \in Sample(1) }
        \cup { [ZeroTradeTradeAmendmentOrCancellation1LegBuyPrivateInformationMessage EXCEPT !.publishDateAndTime = one] : one \in Sample(8) }
        \cup { [ZeroTradeTradeAmendmentOrCancellation1LegBuyPrivateInformationMessage EXCEPT !.tradeDate = one] : one \in Sample(8) }
        \cup { [ZeroTradeTradeAmendmentOrCancellation1LegBuyPrivateInformationMessage EXCEPT !.tradeSessionDate = one] : one \in Sample(4) }
        \cup { [ZeroTradeTradeAmendmentOrCancellation1LegBuyPrivateInformationMessage EXCEPT !.amendedTradeType = one] : one \in Sample(1) }
        \cup { [ZeroTradeTradeAmendmentOrCancellation1LegBuyPrivateInformationMessage EXCEPT !.execRefId = one] : one \in Sample(4) }
        \cup { [ZeroTradeTradeAmendmentOrCancellation1LegBuyPrivateInformationMessage EXCEPT !.amendedTradeDate = one] : one \in Sample(4) }
        \cup { [ZeroTradeTradeAmendmentOrCancellation1LegBuyPrivateInformationMessage EXCEPT !.broker = one] : one \in Sample(4) }
        \cup { [ZeroTradeTradeAmendmentOrCancellation1LegBuyPrivateInformationMessage EXCEPT !.brokerTrader = one] : one \in Sample(3) }
        \cup { [ZeroTradeTradeAmendmentOrCancellation1LegBuyPrivateInformationMessage EXCEPT !.brokerText = one] : one \in Sample(15) }
        \cup { [ZeroTradeTradeAmendmentOrCancellation1LegBuyPrivateInformationMessage EXCEPT !.cancelPreAmendment = one] : one \in Sample(1) }
        \cup { [ZeroTradeTradeAmendmentOrCancellation1LegBuyPrivateInformationMessage EXCEPT !.secondaryOrderId = one] : one \in Sample(4) }
        \cup { [ZeroTradeTradeAmendmentOrCancellation1LegBuyPrivateInformationMessage EXCEPT !.entryDate = one] : one \in Sample(4) }
        \cup { [ZeroTradeTradeAmendmentOrCancellation1LegBuyPrivateInformationMessage EXCEPT !.priority = one] : one \in Sample(4) }
        \cup { [ZeroTradeTradeAmendmentOrCancellation1LegBuyPrivateInformationMessage EXCEPT !.price = one] : one \in Sample(8) }
        \cup { [ZeroTradeTradeAmendmentOrCancellation1LegBuyPrivateInformationMessage EXCEPT !.displayQty = one] : one \in Sample(4) }
        \cup { [ZeroTradeTradeAmendmentOrCancellation1LegBuyPrivateInformationMessage EXCEPT !.orderId = one] : one \in Sample(4) }
        \cup { [ZeroTradeTradeAmendmentOrCancellation1LegBuyPrivateInformationMessage EXCEPT !.secondaryExecId = one] : one \in Sample(4) }
        \cup { [ZeroTradeTradeAmendmentOrCancellation1LegBuyPrivateInformationMessage EXCEPT !.orderQty = one] : one \in Sample(4) }
        \cup { [ZeroTradeTradeAmendmentOrCancellation1LegBuyPrivateInformationMessage EXCEPT !.ordStatus = one] : one \in Sample(1) }
        \cup { [ZeroTradeTradeAmendmentOrCancellation1LegBuyPrivateInformationMessage EXCEPT !.ccpCode = one] : one \in Sample(1) }
        \cup { [ZeroTradeTradeAmendmentOrCancellation1LegBuyPrivateInformationMessage EXCEPT !.aggressorIndicator = one] : one \in Sample(1) }
        \cup { [ZeroTradeTradeAmendmentOrCancellation1LegBuyPrivateInformationMessage EXCEPT !.requestId = one] : one \in Sample(4) }
        \cup { [ZeroTradeTradeAmendmentOrCancellation1LegBuyPrivateInformationMessage EXCEPT !.clientDataId = one] : one \in Sample(2) }
        \cup { [ZeroTradeTradeAmendmentOrCancellation1LegBuyPrivateInformationMessage EXCEPT !.algorithmicTradeIndicator = one] : one \in Sample(1) }
        \cup { [ZeroTradeTradeAmendmentOrCancellation1LegBuyPrivateInformationMessage EXCEPT !.clientId = one] : one \in Sample(4) }
        \cup { [ZeroTradeTradeAmendmentOrCancellation1LegBuyPrivateInformationMessage EXCEPT !.account = one] : one \in Sample(5) }
        \cup { [ZeroTradeTradeAmendmentOrCancellation1LegBuyPrivateInformationMessage EXCEPT !.deaFlag = one] : one \in Sample(1) }
        \cup { [ZeroTradeTradeAmendmentOrCancellation1LegBuyPrivateInformationMessage EXCEPT !.decisorId = one] : one \in Sample(4) }
        \cup { [ZeroTradeTradeAmendmentOrCancellation1LegBuyPrivateInformationMessage EXCEPT !.executorId = one] : one \in Sample(4) }
        \cup { [ZeroTradeTradeAmendmentOrCancellation1LegBuyPrivateInformationMessage EXCEPT !.liquidityProvisionActivity = one] : one \in Sample(1) }
        \cup { [ZeroTradeTradeAmendmentOrCancellation1LegBuyPrivateInformationMessage EXCEPT !.giveInMember = one] : one \in Sample(4) }
        \cup { [ZeroTradeTradeAmendmentOrCancellation1LegBuyPrivateInformationMessage EXCEPT !.firmMnemonic = one] : one \in Sample(10) }
        \cup { [ZeroTradeTradeAmendmentOrCancellation1LegBuyPrivateInformationMessage EXCEPT !.allocText = one] : one \in Sample(18) }
        \cup { [ZeroTradeTradeAmendmentOrCancellation1LegBuyPrivateInformationMessage EXCEPT !.lastCapacity = one] : one \in Sample(1) }
        \cup { [ZeroTradeTradeAmendmentOrCancellation1LegBuyPrivateInformationMessage EXCEPT !.selfMatchPreventionId = one] : one \in Sample(2) }
        \cup { [ZeroTradeTradeAmendmentOrCancellation1LegBuyPrivateInformationMessage EXCEPT !.persistence = one] : one \in Sample(1) }
        \cup { [ZeroTradeTradeAmendmentOrCancellation1LegBuyPrivateInformationMessage EXCEPT !.selfMatchPreventionType = one] : one \in Sample(1) }
        \cup { [ZeroTradeTradeAmendmentOrCancellation1LegBuyPrivateInformationMessage EXCEPT !.member = one] : one \in Sample(4) }
        \cup { [ZeroTradeTradeAmendmentOrCancellation1LegBuyPrivateInformationMessage EXCEPT !.trader = one] : one \in Sample(3) }
        \cup { [ZeroTradeTradeAmendmentOrCancellation1LegBuyPrivateInformationMessage EXCEPT !.subMember = one] : one \in Sample(1) }
        \cup { [ZeroTradeTradeAmendmentOrCancellation1LegBuyPrivateInformationMessage EXCEPT !.crossId = one] : one \in Sample(4) }
        \cup { [ZeroTradeTradeAmendmentOrCancellation1LegBuyPrivateInformationMessage EXCEPT !.ccv = one] : one \in Sample(20) }
        \cup { [ZeroTradeTradeAmendmentOrCancellation1LegBuyPrivateInformationMessage EXCEPT !.orderSecurityCode = one] : one \in Sample(4) }
        \cup { [ZeroTradeTradeAmendmentOrCancellation1LegBuyPrivateInformationMessage EXCEPT !.externalMember = one] : one \in Sample(4) }
        \cup { [ZeroTradeTradeAmendmentOrCancellation1LegBuyPrivateInformationMessage EXCEPT !.riskReduction = one] : one \in Sample(1) }

(***************************************************************************)
(* Trade Trade Amendment Or Cancellation 1 Leg Sell Private Information    *)
(* Message: 255 bytes                                                      *)
(***************************************************************************)

TradeTradeAmendmentOrCancellation1LegSellPrivateInformationMessage ==
    [ sequenceNumber              : Sample(4),
      securityCode                : Sample(4),
      transactionDateAndTime      : Sample(8),
      marketSegmentId             : Sample(4),
      tradingSessionId            : Sample(1),
      trdMatchId                  : Sample(4),
      tradeType                   : Sample(1),
      lastPx                      : Sample(8),
      lastQty                     : Sample(4),
      grossTradeAmt               : Sample(8),
      designation                 : Sample(1),
      marketMechanism             : Sample(1),
      algoFlag                    : Sample(1),
      transactionCategory         : Sample(1),
      strategyTrdMatchId          : Sample(4),
      lastChangeFlag              : Sample(1),
      bencRfptFlag                : Sample(1),
      tradePriceCondition         : Sample(1),
      preTradeTransparencyWaiver  : Sample(1),
      deferralWaiver              : Sample(1),
      postDeferralPublicationType : Sample(1),
      publishDateAndTime          : Sample(8),
      tradeDate                   : Sample(8),
      tradeSessionDate            : Sample(4),
      amendedTradeType            : Sample(1),
      execRefId                   : Sample(4),
      amendedTradeDate            : Sample(4),
      broker                      : Sample(4),
      brokerTrader                : Sample(3),
      brokerText                  : Sample(15),
      cancelPreAmendment          : Sample(1),
      secondaryOrderId            : Sample(4),
      entryDate                   : Sample(4),
      priority                    : Sample(4),
      price                       : Sample(8),
      displayQty                  : Sample(4),
      orderId                     : Sample(4),
      secondaryExecId             : Sample(4),
      orderQty                    : Sample(4),
      ordStatus                   : Sample(1),
      ccpCode                     : Sample(1),
      aggressorIndicator          : Sample(1),
      requestId                   : Sample(4),
      clientDataId                : Sample(2),
      algorithmicTradeIndicator   : Sample(1),
      clientId                    : Sample(4),
      account                     : Sample(5),
      deaFlag                     : Sample(1),
      decisorId                   : Sample(4),
      executorId                  : Sample(4),
      liquidityProvisionActivity  : Sample(1),
      giveInMember                : Sample(4),
      firmMnemonic                : Sample(10),
      allocText                   : Sample(18),
      lastCapacity                : Sample(1),
      selfMatchPreventionId       : Sample(2),
      persistence                 : Sample(1),
      selfMatchPreventionType     : Sample(1),
      member                      : Sample(4),
      trader                      : Sample(3),
      subMember                   : Sample(1),
      crossId                     : Sample(4),
      ccv                         : Sample(20),
      orderSecurityCode           : Sample(4),
      externalMember              : Sample(4),
      riskReduction               : Sample(1) ]

EncodeTradeTradeAmendmentOrCancellation1LegSellPrivateInformationMessage(message) ==
    message.sequenceNumber
        \o message.securityCode
        \o message.transactionDateAndTime
        \o message.marketSegmentId
        \o message.tradingSessionId
        \o message.trdMatchId
        \o message.tradeType
        \o message.lastPx
        \o message.lastQty
        \o message.grossTradeAmt
        \o message.designation
        \o message.marketMechanism
        \o message.algoFlag
        \o message.transactionCategory
        \o message.strategyTrdMatchId
        \o message.lastChangeFlag
        \o message.bencRfptFlag
        \o message.tradePriceCondition
        \o message.preTradeTransparencyWaiver
        \o message.deferralWaiver
        \o message.postDeferralPublicationType
        \o message.publishDateAndTime
        \o message.tradeDate
        \o message.tradeSessionDate
        \o message.amendedTradeType
        \o message.execRefId
        \o message.amendedTradeDate
        \o message.broker
        \o message.brokerTrader
        \o message.brokerText
        \o message.cancelPreAmendment
        \o message.secondaryOrderId
        \o message.entryDate
        \o message.priority
        \o message.price
        \o message.displayQty
        \o message.orderId
        \o message.secondaryExecId
        \o message.orderQty
        \o message.ordStatus
        \o message.ccpCode
        \o message.aggressorIndicator
        \o message.requestId
        \o message.clientDataId
        \o message.algorithmicTradeIndicator
        \o message.clientId
        \o message.account
        \o message.deaFlag
        \o message.decisorId
        \o message.executorId
        \o message.liquidityProvisionActivity
        \o message.giveInMember
        \o message.firmMnemonic
        \o message.allocText
        \o message.lastCapacity
        \o message.selfMatchPreventionId
        \o message.persistence
        \o message.selfMatchPreventionType
        \o message.member
        \o message.trader
        \o message.subMember
        \o message.crossId
        \o message.ccv
        \o message.orderSecurityCode
        \o message.externalMember
        \o message.riskReduction

DecodeTradeTradeAmendmentOrCancellation1LegSellPrivateInformationMessage(bytes) ==
    LET sequenceNumber == ReadBytes(bytes, 4) IN IF ~sequenceNumber.ok THEN Fail ELSE
    LET securityCode == ReadBytes(sequenceNumber.rest, 4) IN IF ~securityCode.ok THEN Fail ELSE
    LET transactionDateAndTime == ReadBytes(securityCode.rest, 8) IN IF ~transactionDateAndTime.ok THEN Fail ELSE
    LET marketSegmentId == ReadBytes(transactionDateAndTime.rest, 4) IN IF ~marketSegmentId.ok THEN Fail ELSE
    LET tradingSessionId == ReadBytes(marketSegmentId.rest, 1) IN IF ~tradingSessionId.ok THEN Fail ELSE
    LET trdMatchId == ReadBytes(tradingSessionId.rest, 4) IN IF ~trdMatchId.ok THEN Fail ELSE
    LET tradeType == ReadBytes(trdMatchId.rest, 1) IN IF ~tradeType.ok THEN Fail ELSE
    LET lastPx == ReadBytes(tradeType.rest, 8) IN IF ~lastPx.ok THEN Fail ELSE
    LET lastQty == ReadBytes(lastPx.rest, 4) IN IF ~lastQty.ok THEN Fail ELSE
    LET grossTradeAmt == ReadBytes(lastQty.rest, 8) IN IF ~grossTradeAmt.ok THEN Fail ELSE
    LET designation == ReadBytes(grossTradeAmt.rest, 1) IN IF ~designation.ok THEN Fail ELSE
    LET marketMechanism == ReadBytes(designation.rest, 1) IN IF ~marketMechanism.ok THEN Fail ELSE
    LET algoFlag == ReadBytes(marketMechanism.rest, 1) IN IF ~algoFlag.ok THEN Fail ELSE
    LET transactionCategory == ReadBytes(algoFlag.rest, 1) IN IF ~transactionCategory.ok THEN Fail ELSE
    LET strategyTrdMatchId == ReadBytes(transactionCategory.rest, 4) IN IF ~strategyTrdMatchId.ok THEN Fail ELSE
    LET lastChangeFlag == ReadBytes(strategyTrdMatchId.rest, 1) IN IF ~lastChangeFlag.ok THEN Fail ELSE
    LET bencRfptFlag == ReadBytes(lastChangeFlag.rest, 1) IN IF ~bencRfptFlag.ok THEN Fail ELSE
    LET tradePriceCondition == ReadBytes(bencRfptFlag.rest, 1) IN IF ~tradePriceCondition.ok THEN Fail ELSE
    LET preTradeTransparencyWaiver == ReadBytes(tradePriceCondition.rest, 1) IN IF ~preTradeTransparencyWaiver.ok THEN Fail ELSE
    LET deferralWaiver == ReadBytes(preTradeTransparencyWaiver.rest, 1) IN IF ~deferralWaiver.ok THEN Fail ELSE
    LET postDeferralPublicationType == ReadBytes(deferralWaiver.rest, 1) IN IF ~postDeferralPublicationType.ok THEN Fail ELSE
    LET publishDateAndTime == ReadBytes(postDeferralPublicationType.rest, 8) IN IF ~publishDateAndTime.ok THEN Fail ELSE
    LET tradeDate == ReadBytes(publishDateAndTime.rest, 8) IN IF ~tradeDate.ok THEN Fail ELSE
    LET tradeSessionDate == ReadBytes(tradeDate.rest, 4) IN IF ~tradeSessionDate.ok THEN Fail ELSE
    LET amendedTradeType == ReadBytes(tradeSessionDate.rest, 1) IN IF ~amendedTradeType.ok THEN Fail ELSE
    LET execRefId == ReadBytes(amendedTradeType.rest, 4) IN IF ~execRefId.ok THEN Fail ELSE
    LET amendedTradeDate == ReadBytes(execRefId.rest, 4) IN IF ~amendedTradeDate.ok THEN Fail ELSE
    LET broker == ReadBytes(amendedTradeDate.rest, 4) IN IF ~broker.ok THEN Fail ELSE
    LET brokerTrader == ReadBytes(broker.rest, 3) IN IF ~brokerTrader.ok THEN Fail ELSE
    LET brokerText == ReadBytes(brokerTrader.rest, 15) IN IF ~brokerText.ok THEN Fail ELSE
    LET cancelPreAmendment == ReadBytes(brokerText.rest, 1) IN IF ~cancelPreAmendment.ok THEN Fail ELSE
    LET secondaryOrderId == ReadBytes(cancelPreAmendment.rest, 4) IN IF ~secondaryOrderId.ok THEN Fail ELSE
    LET entryDate == ReadBytes(secondaryOrderId.rest, 4) IN IF ~entryDate.ok THEN Fail ELSE
    LET priority == ReadBytes(entryDate.rest, 4) IN IF ~priority.ok THEN Fail ELSE
    LET price == ReadBytes(priority.rest, 8) IN IF ~price.ok THEN Fail ELSE
    LET displayQty == ReadBytes(price.rest, 4) IN IF ~displayQty.ok THEN Fail ELSE
    LET orderId == ReadBytes(displayQty.rest, 4) IN IF ~orderId.ok THEN Fail ELSE
    LET secondaryExecId == ReadBytes(orderId.rest, 4) IN IF ~secondaryExecId.ok THEN Fail ELSE
    LET orderQty == ReadBytes(secondaryExecId.rest, 4) IN IF ~orderQty.ok THEN Fail ELSE
    LET ordStatus == ReadBytes(orderQty.rest, 1) IN IF ~ordStatus.ok THEN Fail ELSE
    LET ccpCode == ReadBytes(ordStatus.rest, 1) IN IF ~ccpCode.ok THEN Fail ELSE
    LET aggressorIndicator == ReadBytes(ccpCode.rest, 1) IN IF ~aggressorIndicator.ok THEN Fail ELSE
    LET requestId == ReadBytes(aggressorIndicator.rest, 4) IN IF ~requestId.ok THEN Fail ELSE
    LET clientDataId == ReadBytes(requestId.rest, 2) IN IF ~clientDataId.ok THEN Fail ELSE
    LET algorithmicTradeIndicator == ReadBytes(clientDataId.rest, 1) IN IF ~algorithmicTradeIndicator.ok THEN Fail ELSE
    LET clientId == ReadBytes(algorithmicTradeIndicator.rest, 4) IN IF ~clientId.ok THEN Fail ELSE
    LET account == ReadBytes(clientId.rest, 5) IN IF ~account.ok THEN Fail ELSE
    LET deaFlag == ReadBytes(account.rest, 1) IN IF ~deaFlag.ok THEN Fail ELSE
    LET decisorId == ReadBytes(deaFlag.rest, 4) IN IF ~decisorId.ok THEN Fail ELSE
    LET executorId == ReadBytes(decisorId.rest, 4) IN IF ~executorId.ok THEN Fail ELSE
    LET liquidityProvisionActivity == ReadBytes(executorId.rest, 1) IN IF ~liquidityProvisionActivity.ok THEN Fail ELSE
    LET giveInMember == ReadBytes(liquidityProvisionActivity.rest, 4) IN IF ~giveInMember.ok THEN Fail ELSE
    LET firmMnemonic == ReadBytes(giveInMember.rest, 10) IN IF ~firmMnemonic.ok THEN Fail ELSE
    LET allocText == ReadBytes(firmMnemonic.rest, 18) IN IF ~allocText.ok THEN Fail ELSE
    LET lastCapacity == ReadBytes(allocText.rest, 1) IN IF ~lastCapacity.ok THEN Fail ELSE
    LET selfMatchPreventionId == ReadBytes(lastCapacity.rest, 2) IN IF ~selfMatchPreventionId.ok THEN Fail ELSE
    LET persistence == ReadBytes(selfMatchPreventionId.rest, 1) IN IF ~persistence.ok THEN Fail ELSE
    LET selfMatchPreventionType == ReadBytes(persistence.rest, 1) IN IF ~selfMatchPreventionType.ok THEN Fail ELSE
    LET member == ReadBytes(selfMatchPreventionType.rest, 4) IN IF ~member.ok THEN Fail ELSE
    LET trader == ReadBytes(member.rest, 3) IN IF ~trader.ok THEN Fail ELSE
    LET subMember == ReadBytes(trader.rest, 1) IN IF ~subMember.ok THEN Fail ELSE
    LET crossId == ReadBytes(subMember.rest, 4) IN IF ~crossId.ok THEN Fail ELSE
    LET ccv == ReadBytes(crossId.rest, 20) IN IF ~ccv.ok THEN Fail ELSE
    LET orderSecurityCode == ReadBytes(ccv.rest, 4) IN IF ~orderSecurityCode.ok THEN Fail ELSE
    LET externalMember == ReadBytes(orderSecurityCode.rest, 4) IN IF ~externalMember.ok THEN Fail ELSE
    LET riskReduction == ReadBytes(externalMember.rest, 1) IN IF ~riskReduction.ok THEN Fail ELSE
    Ok([ sequenceNumber              |-> sequenceNumber.value,
         securityCode                |-> securityCode.value,
         transactionDateAndTime      |-> transactionDateAndTime.value,
         marketSegmentId             |-> marketSegmentId.value,
         tradingSessionId            |-> tradingSessionId.value,
         trdMatchId                  |-> trdMatchId.value,
         tradeType                   |-> tradeType.value,
         lastPx                      |-> lastPx.value,
         lastQty                     |-> lastQty.value,
         grossTradeAmt               |-> grossTradeAmt.value,
         designation                 |-> designation.value,
         marketMechanism             |-> marketMechanism.value,
         algoFlag                    |-> algoFlag.value,
         transactionCategory         |-> transactionCategory.value,
         strategyTrdMatchId          |-> strategyTrdMatchId.value,
         lastChangeFlag              |-> lastChangeFlag.value,
         bencRfptFlag                |-> bencRfptFlag.value,
         tradePriceCondition         |-> tradePriceCondition.value,
         preTradeTransparencyWaiver  |-> preTradeTransparencyWaiver.value,
         deferralWaiver              |-> deferralWaiver.value,
         postDeferralPublicationType |-> postDeferralPublicationType.value,
         publishDateAndTime          |-> publishDateAndTime.value,
         tradeDate                   |-> tradeDate.value,
         tradeSessionDate            |-> tradeSessionDate.value,
         amendedTradeType            |-> amendedTradeType.value,
         execRefId                   |-> execRefId.value,
         amendedTradeDate            |-> amendedTradeDate.value,
         broker                      |-> broker.value,
         brokerTrader                |-> brokerTrader.value,
         brokerText                  |-> brokerText.value,
         cancelPreAmendment          |-> cancelPreAmendment.value,
         secondaryOrderId            |-> secondaryOrderId.value,
         entryDate                   |-> entryDate.value,
         priority                    |-> priority.value,
         price                       |-> price.value,
         displayQty                  |-> displayQty.value,
         orderId                     |-> orderId.value,
         secondaryExecId             |-> secondaryExecId.value,
         orderQty                    |-> orderQty.value,
         ordStatus                   |-> ordStatus.value,
         ccpCode                     |-> ccpCode.value,
         aggressorIndicator          |-> aggressorIndicator.value,
         requestId                   |-> requestId.value,
         clientDataId                |-> clientDataId.value,
         algorithmicTradeIndicator   |-> algorithmicTradeIndicator.value,
         clientId                    |-> clientId.value,
         account                     |-> account.value,
         deaFlag                     |-> deaFlag.value,
         decisorId                   |-> decisorId.value,
         executorId                  |-> executorId.value,
         liquidityProvisionActivity  |-> liquidityProvisionActivity.value,
         giveInMember                |-> giveInMember.value,
         firmMnemonic                |-> firmMnemonic.value,
         allocText                   |-> allocText.value,
         lastCapacity                |-> lastCapacity.value,
         selfMatchPreventionId       |-> selfMatchPreventionId.value,
         persistence                 |-> persistence.value,
         selfMatchPreventionType     |-> selfMatchPreventionType.value,
         member                      |-> member.value,
         trader                      |-> trader.value,
         subMember                   |-> subMember.value,
         crossId                     |-> crossId.value,
         ccv                         |-> ccv.value,
         orderSecurityCode           |-> orderSecurityCode.value,
         externalMember              |-> externalMember.value,
         riskReduction               |-> riskReduction.value ], riskReduction.rest)

ZeroTradeTradeAmendmentOrCancellation1LegSellPrivateInformationMessage ==
    [ sequenceNumber              |-> [i \in 1 .. 4 |-> 0],
      securityCode                |-> [i \in 1 .. 4 |-> 0],
      transactionDateAndTime      |-> [i \in 1 .. 8 |-> 0],
      marketSegmentId             |-> [i \in 1 .. 4 |-> 0],
      tradingSessionId            |-> [i \in 1 .. 1 |-> 0],
      trdMatchId                  |-> [i \in 1 .. 4 |-> 0],
      tradeType                   |-> [i \in 1 .. 1 |-> 0],
      lastPx                      |-> [i \in 1 .. 8 |-> 0],
      lastQty                     |-> [i \in 1 .. 4 |-> 0],
      grossTradeAmt               |-> [i \in 1 .. 8 |-> 0],
      designation                 |-> [i \in 1 .. 1 |-> 0],
      marketMechanism             |-> [i \in 1 .. 1 |-> 0],
      algoFlag                    |-> [i \in 1 .. 1 |-> 0],
      transactionCategory         |-> [i \in 1 .. 1 |-> 0],
      strategyTrdMatchId          |-> [i \in 1 .. 4 |-> 0],
      lastChangeFlag              |-> [i \in 1 .. 1 |-> 0],
      bencRfptFlag                |-> [i \in 1 .. 1 |-> 0],
      tradePriceCondition         |-> [i \in 1 .. 1 |-> 0],
      preTradeTransparencyWaiver  |-> [i \in 1 .. 1 |-> 0],
      deferralWaiver              |-> [i \in 1 .. 1 |-> 0],
      postDeferralPublicationType |-> [i \in 1 .. 1 |-> 0],
      publishDateAndTime          |-> [i \in 1 .. 8 |-> 0],
      tradeDate                   |-> [i \in 1 .. 8 |-> 0],
      tradeSessionDate            |-> [i \in 1 .. 4 |-> 0],
      amendedTradeType            |-> [i \in 1 .. 1 |-> 0],
      execRefId                   |-> [i \in 1 .. 4 |-> 0],
      amendedTradeDate            |-> [i \in 1 .. 4 |-> 0],
      broker                      |-> [i \in 1 .. 4 |-> 0],
      brokerTrader                |-> [i \in 1 .. 3 |-> 0],
      brokerText                  |-> [i \in 1 .. 15 |-> 0],
      cancelPreAmendment          |-> [i \in 1 .. 1 |-> 0],
      secondaryOrderId            |-> [i \in 1 .. 4 |-> 0],
      entryDate                   |-> [i \in 1 .. 4 |-> 0],
      priority                    |-> [i \in 1 .. 4 |-> 0],
      price                       |-> [i \in 1 .. 8 |-> 0],
      displayQty                  |-> [i \in 1 .. 4 |-> 0],
      orderId                     |-> [i \in 1 .. 4 |-> 0],
      secondaryExecId             |-> [i \in 1 .. 4 |-> 0],
      orderQty                    |-> [i \in 1 .. 4 |-> 0],
      ordStatus                   |-> [i \in 1 .. 1 |-> 0],
      ccpCode                     |-> [i \in 1 .. 1 |-> 0],
      aggressorIndicator          |-> [i \in 1 .. 1 |-> 0],
      requestId                   |-> [i \in 1 .. 4 |-> 0],
      clientDataId                |-> [i \in 1 .. 2 |-> 0],
      algorithmicTradeIndicator   |-> [i \in 1 .. 1 |-> 0],
      clientId                    |-> [i \in 1 .. 4 |-> 0],
      account                     |-> [i \in 1 .. 5 |-> 0],
      deaFlag                     |-> [i \in 1 .. 1 |-> 0],
      decisorId                   |-> [i \in 1 .. 4 |-> 0],
      executorId                  |-> [i \in 1 .. 4 |-> 0],
      liquidityProvisionActivity  |-> [i \in 1 .. 1 |-> 0],
      giveInMember                |-> [i \in 1 .. 4 |-> 0],
      firmMnemonic                |-> [i \in 1 .. 10 |-> 0],
      allocText                   |-> [i \in 1 .. 18 |-> 0],
      lastCapacity                |-> [i \in 1 .. 1 |-> 0],
      selfMatchPreventionId       |-> [i \in 1 .. 2 |-> 0],
      persistence                 |-> [i \in 1 .. 1 |-> 0],
      selfMatchPreventionType     |-> [i \in 1 .. 1 |-> 0],
      member                      |-> [i \in 1 .. 4 |-> 0],
      trader                      |-> [i \in 1 .. 3 |-> 0],
      subMember                   |-> [i \in 1 .. 1 |-> 0],
      crossId                     |-> [i \in 1 .. 4 |-> 0],
      ccv                         |-> [i \in 1 .. 20 |-> 0],
      orderSecurityCode           |-> [i \in 1 .. 4 |-> 0],
      externalMember              |-> [i \in 1 .. 4 |-> 0],
      riskReduction               |-> [i \in 1 .. 1 |-> 0] ]

(* Trade Trade Amendment Or Cancellation 1 Leg Sell Private Information Message at zero, then each field in turn at the values it is checked at *)
CheckedTradeTradeAmendmentOrCancellation1LegSellPrivateInformationMessage ==
    { ZeroTradeTradeAmendmentOrCancellation1LegSellPrivateInformationMessage }
        \cup { [ZeroTradeTradeAmendmentOrCancellation1LegSellPrivateInformationMessage EXCEPT !.sequenceNumber = one] : one \in Sample(4) }
        \cup { [ZeroTradeTradeAmendmentOrCancellation1LegSellPrivateInformationMessage EXCEPT !.securityCode = one] : one \in Sample(4) }
        \cup { [ZeroTradeTradeAmendmentOrCancellation1LegSellPrivateInformationMessage EXCEPT !.transactionDateAndTime = one] : one \in Sample(8) }
        \cup { [ZeroTradeTradeAmendmentOrCancellation1LegSellPrivateInformationMessage EXCEPT !.marketSegmentId = one] : one \in Sample(4) }
        \cup { [ZeroTradeTradeAmendmentOrCancellation1LegSellPrivateInformationMessage EXCEPT !.tradingSessionId = one] : one \in Sample(1) }
        \cup { [ZeroTradeTradeAmendmentOrCancellation1LegSellPrivateInformationMessage EXCEPT !.trdMatchId = one] : one \in Sample(4) }
        \cup { [ZeroTradeTradeAmendmentOrCancellation1LegSellPrivateInformationMessage EXCEPT !.tradeType = one] : one \in Sample(1) }
        \cup { [ZeroTradeTradeAmendmentOrCancellation1LegSellPrivateInformationMessage EXCEPT !.lastPx = one] : one \in Sample(8) }
        \cup { [ZeroTradeTradeAmendmentOrCancellation1LegSellPrivateInformationMessage EXCEPT !.lastQty = one] : one \in Sample(4) }
        \cup { [ZeroTradeTradeAmendmentOrCancellation1LegSellPrivateInformationMessage EXCEPT !.grossTradeAmt = one] : one \in Sample(8) }
        \cup { [ZeroTradeTradeAmendmentOrCancellation1LegSellPrivateInformationMessage EXCEPT !.designation = one] : one \in Sample(1) }
        \cup { [ZeroTradeTradeAmendmentOrCancellation1LegSellPrivateInformationMessage EXCEPT !.marketMechanism = one] : one \in Sample(1) }
        \cup { [ZeroTradeTradeAmendmentOrCancellation1LegSellPrivateInformationMessage EXCEPT !.algoFlag = one] : one \in Sample(1) }
        \cup { [ZeroTradeTradeAmendmentOrCancellation1LegSellPrivateInformationMessage EXCEPT !.transactionCategory = one] : one \in Sample(1) }
        \cup { [ZeroTradeTradeAmendmentOrCancellation1LegSellPrivateInformationMessage EXCEPT !.strategyTrdMatchId = one] : one \in Sample(4) }
        \cup { [ZeroTradeTradeAmendmentOrCancellation1LegSellPrivateInformationMessage EXCEPT !.lastChangeFlag = one] : one \in Sample(1) }
        \cup { [ZeroTradeTradeAmendmentOrCancellation1LegSellPrivateInformationMessage EXCEPT !.bencRfptFlag = one] : one \in Sample(1) }
        \cup { [ZeroTradeTradeAmendmentOrCancellation1LegSellPrivateInformationMessage EXCEPT !.tradePriceCondition = one] : one \in Sample(1) }
        \cup { [ZeroTradeTradeAmendmentOrCancellation1LegSellPrivateInformationMessage EXCEPT !.preTradeTransparencyWaiver = one] : one \in Sample(1) }
        \cup { [ZeroTradeTradeAmendmentOrCancellation1LegSellPrivateInformationMessage EXCEPT !.deferralWaiver = one] : one \in Sample(1) }
        \cup { [ZeroTradeTradeAmendmentOrCancellation1LegSellPrivateInformationMessage EXCEPT !.postDeferralPublicationType = one] : one \in Sample(1) }
        \cup { [ZeroTradeTradeAmendmentOrCancellation1LegSellPrivateInformationMessage EXCEPT !.publishDateAndTime = one] : one \in Sample(8) }
        \cup { [ZeroTradeTradeAmendmentOrCancellation1LegSellPrivateInformationMessage EXCEPT !.tradeDate = one] : one \in Sample(8) }
        \cup { [ZeroTradeTradeAmendmentOrCancellation1LegSellPrivateInformationMessage EXCEPT !.tradeSessionDate = one] : one \in Sample(4) }
        \cup { [ZeroTradeTradeAmendmentOrCancellation1LegSellPrivateInformationMessage EXCEPT !.amendedTradeType = one] : one \in Sample(1) }
        \cup { [ZeroTradeTradeAmendmentOrCancellation1LegSellPrivateInformationMessage EXCEPT !.execRefId = one] : one \in Sample(4) }
        \cup { [ZeroTradeTradeAmendmentOrCancellation1LegSellPrivateInformationMessage EXCEPT !.amendedTradeDate = one] : one \in Sample(4) }
        \cup { [ZeroTradeTradeAmendmentOrCancellation1LegSellPrivateInformationMessage EXCEPT !.broker = one] : one \in Sample(4) }
        \cup { [ZeroTradeTradeAmendmentOrCancellation1LegSellPrivateInformationMessage EXCEPT !.brokerTrader = one] : one \in Sample(3) }
        \cup { [ZeroTradeTradeAmendmentOrCancellation1LegSellPrivateInformationMessage EXCEPT !.brokerText = one] : one \in Sample(15) }
        \cup { [ZeroTradeTradeAmendmentOrCancellation1LegSellPrivateInformationMessage EXCEPT !.cancelPreAmendment = one] : one \in Sample(1) }
        \cup { [ZeroTradeTradeAmendmentOrCancellation1LegSellPrivateInformationMessage EXCEPT !.secondaryOrderId = one] : one \in Sample(4) }
        \cup { [ZeroTradeTradeAmendmentOrCancellation1LegSellPrivateInformationMessage EXCEPT !.entryDate = one] : one \in Sample(4) }
        \cup { [ZeroTradeTradeAmendmentOrCancellation1LegSellPrivateInformationMessage EXCEPT !.priority = one] : one \in Sample(4) }
        \cup { [ZeroTradeTradeAmendmentOrCancellation1LegSellPrivateInformationMessage EXCEPT !.price = one] : one \in Sample(8) }
        \cup { [ZeroTradeTradeAmendmentOrCancellation1LegSellPrivateInformationMessage EXCEPT !.displayQty = one] : one \in Sample(4) }
        \cup { [ZeroTradeTradeAmendmentOrCancellation1LegSellPrivateInformationMessage EXCEPT !.orderId = one] : one \in Sample(4) }
        \cup { [ZeroTradeTradeAmendmentOrCancellation1LegSellPrivateInformationMessage EXCEPT !.secondaryExecId = one] : one \in Sample(4) }
        \cup { [ZeroTradeTradeAmendmentOrCancellation1LegSellPrivateInformationMessage EXCEPT !.orderQty = one] : one \in Sample(4) }
        \cup { [ZeroTradeTradeAmendmentOrCancellation1LegSellPrivateInformationMessage EXCEPT !.ordStatus = one] : one \in Sample(1) }
        \cup { [ZeroTradeTradeAmendmentOrCancellation1LegSellPrivateInformationMessage EXCEPT !.ccpCode = one] : one \in Sample(1) }
        \cup { [ZeroTradeTradeAmendmentOrCancellation1LegSellPrivateInformationMessage EXCEPT !.aggressorIndicator = one] : one \in Sample(1) }
        \cup { [ZeroTradeTradeAmendmentOrCancellation1LegSellPrivateInformationMessage EXCEPT !.requestId = one] : one \in Sample(4) }
        \cup { [ZeroTradeTradeAmendmentOrCancellation1LegSellPrivateInformationMessage EXCEPT !.clientDataId = one] : one \in Sample(2) }
        \cup { [ZeroTradeTradeAmendmentOrCancellation1LegSellPrivateInformationMessage EXCEPT !.algorithmicTradeIndicator = one] : one \in Sample(1) }
        \cup { [ZeroTradeTradeAmendmentOrCancellation1LegSellPrivateInformationMessage EXCEPT !.clientId = one] : one \in Sample(4) }
        \cup { [ZeroTradeTradeAmendmentOrCancellation1LegSellPrivateInformationMessage EXCEPT !.account = one] : one \in Sample(5) }
        \cup { [ZeroTradeTradeAmendmentOrCancellation1LegSellPrivateInformationMessage EXCEPT !.deaFlag = one] : one \in Sample(1) }
        \cup { [ZeroTradeTradeAmendmentOrCancellation1LegSellPrivateInformationMessage EXCEPT !.decisorId = one] : one \in Sample(4) }
        \cup { [ZeroTradeTradeAmendmentOrCancellation1LegSellPrivateInformationMessage EXCEPT !.executorId = one] : one \in Sample(4) }
        \cup { [ZeroTradeTradeAmendmentOrCancellation1LegSellPrivateInformationMessage EXCEPT !.liquidityProvisionActivity = one] : one \in Sample(1) }
        \cup { [ZeroTradeTradeAmendmentOrCancellation1LegSellPrivateInformationMessage EXCEPT !.giveInMember = one] : one \in Sample(4) }
        \cup { [ZeroTradeTradeAmendmentOrCancellation1LegSellPrivateInformationMessage EXCEPT !.firmMnemonic = one] : one \in Sample(10) }
        \cup { [ZeroTradeTradeAmendmentOrCancellation1LegSellPrivateInformationMessage EXCEPT !.allocText = one] : one \in Sample(18) }
        \cup { [ZeroTradeTradeAmendmentOrCancellation1LegSellPrivateInformationMessage EXCEPT !.lastCapacity = one] : one \in Sample(1) }
        \cup { [ZeroTradeTradeAmendmentOrCancellation1LegSellPrivateInformationMessage EXCEPT !.selfMatchPreventionId = one] : one \in Sample(2) }
        \cup { [ZeroTradeTradeAmendmentOrCancellation1LegSellPrivateInformationMessage EXCEPT !.persistence = one] : one \in Sample(1) }
        \cup { [ZeroTradeTradeAmendmentOrCancellation1LegSellPrivateInformationMessage EXCEPT !.selfMatchPreventionType = one] : one \in Sample(1) }
        \cup { [ZeroTradeTradeAmendmentOrCancellation1LegSellPrivateInformationMessage EXCEPT !.member = one] : one \in Sample(4) }
        \cup { [ZeroTradeTradeAmendmentOrCancellation1LegSellPrivateInformationMessage EXCEPT !.trader = one] : one \in Sample(3) }
        \cup { [ZeroTradeTradeAmendmentOrCancellation1LegSellPrivateInformationMessage EXCEPT !.subMember = one] : one \in Sample(1) }
        \cup { [ZeroTradeTradeAmendmentOrCancellation1LegSellPrivateInformationMessage EXCEPT !.crossId = one] : one \in Sample(4) }
        \cup { [ZeroTradeTradeAmendmentOrCancellation1LegSellPrivateInformationMessage EXCEPT !.ccv = one] : one \in Sample(20) }
        \cup { [ZeroTradeTradeAmendmentOrCancellation1LegSellPrivateInformationMessage EXCEPT !.orderSecurityCode = one] : one \in Sample(4) }
        \cup { [ZeroTradeTradeAmendmentOrCancellation1LegSellPrivateInformationMessage EXCEPT !.externalMember = one] : one \in Sample(4) }
        \cup { [ZeroTradeTradeAmendmentOrCancellation1LegSellPrivateInformationMessage EXCEPT !.riskReduction = one] : one \in Sample(1) }

(***************************************************************************)
(* Trade Trade Amendment Or Cancellation 2 Legs Private Information        *)
(* Message: 398 bytes                                                      *)
(***************************************************************************)

TradeTradeAmendmentOrCancellation2LegsPrivateInformationMessage ==
    [ sequenceNumber              : Sample(4),
      securityCode                : Sample(4),
      transactionDateAndTime      : Sample(8),
      marketSegmentId             : Sample(4),
      tradingSessionId            : Sample(1),
      trdMatchId                  : Sample(4),
      tradeType                   : Sample(1),
      lastPx                      : Sample(8),
      lastQty                     : Sample(4),
      grossTradeAmt               : Sample(8),
      designation                 : Sample(1),
      marketMechanism             : Sample(1),
      algoFlag                    : Sample(1),
      transactionCategory         : Sample(1),
      strategyTrdMatchId          : Sample(4),
      lastChangeFlag              : Sample(1),
      bencRfptFlag                : Sample(1),
      tradePriceCondition         : Sample(1),
      preTradeTransparencyWaiver  : Sample(1),
      deferralWaiver              : Sample(1),
      postDeferralPublicationType : Sample(1),
      publishDateAndTime          : Sample(8),
      tradeDate                   : Sample(8),
      tradeSessionDate            : Sample(4),
      amendedTradeType            : Sample(1),
      execRefId                   : Sample(4),
      amendedTradeDate            : Sample(4),
      broker                      : Sample(4),
      brokerTrader                : Sample(3),
      brokerText                  : Sample(15),
      cancelPreAmendment          : Sample(1),
      secondaryOrderId            : Sample(4),
      entryDate                   : Sample(4),
      priority                    : Sample(4),
      price                       : Sample(8),
      displayQty                  : Sample(4),
      orderId                     : Sample(4),
      secondaryExecId             : Sample(4),
      orderQty                    : Sample(4),
      ordStatus                   : Sample(1),
      ccpCode                     : Sample(1),
      aggressorIndicator          : Sample(1),
      requestId                   : Sample(4),
      clientDataId                : Sample(2),
      algorithmicTradeIndicator   : Sample(1),
      clientId                    : Sample(4),
      account                     : Sample(5),
      deaFlag                     : Sample(1),
      decisorId                   : Sample(4),
      executorId                  : Sample(4),
      liquidityProvisionActivity  : Sample(1),
      giveInMember                : Sample(4),
      firmMnemonic                : Sample(10),
      allocText                   : Sample(18),
      lastCapacity                : Sample(1),
      selfMatchPreventionId       : Sample(2),
      persistence                 : Sample(1),
      selfMatchPreventionType     : Sample(1),
      member                      : Sample(4),
      trader                      : Sample(3),
      subMember                   : Sample(1),
      crossId                     : Sample(4),
      ccv                         : Sample(20),
      orderSecurityCode           : Sample(4),
      externalMember              : Sample(4),
      riskReduction               : Sample(1),
      secondaryOrderId2           : Sample(4),
      entryDate2                  : Sample(4),
      priority2                   : Sample(4),
      price2                      : Sample(8),
      displayQty2                 : Sample(4),
      orderId2                    : Sample(4),
      secondaryExecId2            : Sample(4),
      orderQty2                   : Sample(4),
      ordStatus2                  : Sample(1),
      ccpCode2                    : Sample(1),
      aggressorIndicator2         : Sample(1),
      requestId2                  : Sample(4),
      clientDataId2               : Sample(2),
      algorithmicTradeIndicator2  : Sample(1),
      clientId2                   : Sample(4),
      account2                    : Sample(5),
      deaFlag2                    : Sample(1),
      decisorId2                  : Sample(4),
      executorId2                 : Sample(4),
      liquidityProvisionActivity2 : Sample(1),
      giveInMember2               : Sample(4),
      firmMnemonic2               : Sample(10),
      allocText2                  : Sample(18),
      lastCapacity2               : Sample(1),
      selfMatchPreventionId2      : Sample(2),
      persistence2                : Sample(1),
      selfMatchPreventionType2    : Sample(1),
      member2                     : Sample(4),
      trader2                     : Sample(3),
      subMember2                  : Sample(1),
      crossId2                    : Sample(4),
      ccv2                        : Sample(20),
      orderSecurityCode2          : Sample(4),
      externalMember2             : Sample(4),
      riskReduction2              : Sample(1) ]

EncodeTradeTradeAmendmentOrCancellation2LegsPrivateInformationMessage(message) ==
    message.sequenceNumber
        \o message.securityCode
        \o message.transactionDateAndTime
        \o message.marketSegmentId
        \o message.tradingSessionId
        \o message.trdMatchId
        \o message.tradeType
        \o message.lastPx
        \o message.lastQty
        \o message.grossTradeAmt
        \o message.designation
        \o message.marketMechanism
        \o message.algoFlag
        \o message.transactionCategory
        \o message.strategyTrdMatchId
        \o message.lastChangeFlag
        \o message.bencRfptFlag
        \o message.tradePriceCondition
        \o message.preTradeTransparencyWaiver
        \o message.deferralWaiver
        \o message.postDeferralPublicationType
        \o message.publishDateAndTime
        \o message.tradeDate
        \o message.tradeSessionDate
        \o message.amendedTradeType
        \o message.execRefId
        \o message.amendedTradeDate
        \o message.broker
        \o message.brokerTrader
        \o message.brokerText
        \o message.cancelPreAmendment
        \o message.secondaryOrderId
        \o message.entryDate
        \o message.priority
        \o message.price
        \o message.displayQty
        \o message.orderId
        \o message.secondaryExecId
        \o message.orderQty
        \o message.ordStatus
        \o message.ccpCode
        \o message.aggressorIndicator
        \o message.requestId
        \o message.clientDataId
        \o message.algorithmicTradeIndicator
        \o message.clientId
        \o message.account
        \o message.deaFlag
        \o message.decisorId
        \o message.executorId
        \o message.liquidityProvisionActivity
        \o message.giveInMember
        \o message.firmMnemonic
        \o message.allocText
        \o message.lastCapacity
        \o message.selfMatchPreventionId
        \o message.persistence
        \o message.selfMatchPreventionType
        \o message.member
        \o message.trader
        \o message.subMember
        \o message.crossId
        \o message.ccv
        \o message.orderSecurityCode
        \o message.externalMember
        \o message.riskReduction
        \o message.secondaryOrderId2
        \o message.entryDate2
        \o message.priority2
        \o message.price2
        \o message.displayQty2
        \o message.orderId2
        \o message.secondaryExecId2
        \o message.orderQty2
        \o message.ordStatus2
        \o message.ccpCode2
        \o message.aggressorIndicator2
        \o message.requestId2
        \o message.clientDataId2
        \o message.algorithmicTradeIndicator2
        \o message.clientId2
        \o message.account2
        \o message.deaFlag2
        \o message.decisorId2
        \o message.executorId2
        \o message.liquidityProvisionActivity2
        \o message.giveInMember2
        \o message.firmMnemonic2
        \o message.allocText2
        \o message.lastCapacity2
        \o message.selfMatchPreventionId2
        \o message.persistence2
        \o message.selfMatchPreventionType2
        \o message.member2
        \o message.trader2
        \o message.subMember2
        \o message.crossId2
        \o message.ccv2
        \o message.orderSecurityCode2
        \o message.externalMember2
        \o message.riskReduction2

DecodeTradeTradeAmendmentOrCancellation2LegsPrivateInformationMessage(bytes) ==
    LET sequenceNumber == ReadBytes(bytes, 4) IN IF ~sequenceNumber.ok THEN Fail ELSE
    LET securityCode == ReadBytes(sequenceNumber.rest, 4) IN IF ~securityCode.ok THEN Fail ELSE
    LET transactionDateAndTime == ReadBytes(securityCode.rest, 8) IN IF ~transactionDateAndTime.ok THEN Fail ELSE
    LET marketSegmentId == ReadBytes(transactionDateAndTime.rest, 4) IN IF ~marketSegmentId.ok THEN Fail ELSE
    LET tradingSessionId == ReadBytes(marketSegmentId.rest, 1) IN IF ~tradingSessionId.ok THEN Fail ELSE
    LET trdMatchId == ReadBytes(tradingSessionId.rest, 4) IN IF ~trdMatchId.ok THEN Fail ELSE
    LET tradeType == ReadBytes(trdMatchId.rest, 1) IN IF ~tradeType.ok THEN Fail ELSE
    LET lastPx == ReadBytes(tradeType.rest, 8) IN IF ~lastPx.ok THEN Fail ELSE
    LET lastQty == ReadBytes(lastPx.rest, 4) IN IF ~lastQty.ok THEN Fail ELSE
    LET grossTradeAmt == ReadBytes(lastQty.rest, 8) IN IF ~grossTradeAmt.ok THEN Fail ELSE
    LET designation == ReadBytes(grossTradeAmt.rest, 1) IN IF ~designation.ok THEN Fail ELSE
    LET marketMechanism == ReadBytes(designation.rest, 1) IN IF ~marketMechanism.ok THEN Fail ELSE
    LET algoFlag == ReadBytes(marketMechanism.rest, 1) IN IF ~algoFlag.ok THEN Fail ELSE
    LET transactionCategory == ReadBytes(algoFlag.rest, 1) IN IF ~transactionCategory.ok THEN Fail ELSE
    LET strategyTrdMatchId == ReadBytes(transactionCategory.rest, 4) IN IF ~strategyTrdMatchId.ok THEN Fail ELSE
    LET lastChangeFlag == ReadBytes(strategyTrdMatchId.rest, 1) IN IF ~lastChangeFlag.ok THEN Fail ELSE
    LET bencRfptFlag == ReadBytes(lastChangeFlag.rest, 1) IN IF ~bencRfptFlag.ok THEN Fail ELSE
    LET tradePriceCondition == ReadBytes(bencRfptFlag.rest, 1) IN IF ~tradePriceCondition.ok THEN Fail ELSE
    LET preTradeTransparencyWaiver == ReadBytes(tradePriceCondition.rest, 1) IN IF ~preTradeTransparencyWaiver.ok THEN Fail ELSE
    LET deferralWaiver == ReadBytes(preTradeTransparencyWaiver.rest, 1) IN IF ~deferralWaiver.ok THEN Fail ELSE
    LET postDeferralPublicationType == ReadBytes(deferralWaiver.rest, 1) IN IF ~postDeferralPublicationType.ok THEN Fail ELSE
    LET publishDateAndTime == ReadBytes(postDeferralPublicationType.rest, 8) IN IF ~publishDateAndTime.ok THEN Fail ELSE
    LET tradeDate == ReadBytes(publishDateAndTime.rest, 8) IN IF ~tradeDate.ok THEN Fail ELSE
    LET tradeSessionDate == ReadBytes(tradeDate.rest, 4) IN IF ~tradeSessionDate.ok THEN Fail ELSE
    LET amendedTradeType == ReadBytes(tradeSessionDate.rest, 1) IN IF ~amendedTradeType.ok THEN Fail ELSE
    LET execRefId == ReadBytes(amendedTradeType.rest, 4) IN IF ~execRefId.ok THEN Fail ELSE
    LET amendedTradeDate == ReadBytes(execRefId.rest, 4) IN IF ~amendedTradeDate.ok THEN Fail ELSE
    LET broker == ReadBytes(amendedTradeDate.rest, 4) IN IF ~broker.ok THEN Fail ELSE
    LET brokerTrader == ReadBytes(broker.rest, 3) IN IF ~brokerTrader.ok THEN Fail ELSE
    LET brokerText == ReadBytes(brokerTrader.rest, 15) IN IF ~brokerText.ok THEN Fail ELSE
    LET cancelPreAmendment == ReadBytes(brokerText.rest, 1) IN IF ~cancelPreAmendment.ok THEN Fail ELSE
    LET secondaryOrderId == ReadBytes(cancelPreAmendment.rest, 4) IN IF ~secondaryOrderId.ok THEN Fail ELSE
    LET entryDate == ReadBytes(secondaryOrderId.rest, 4) IN IF ~entryDate.ok THEN Fail ELSE
    LET priority == ReadBytes(entryDate.rest, 4) IN IF ~priority.ok THEN Fail ELSE
    LET price == ReadBytes(priority.rest, 8) IN IF ~price.ok THEN Fail ELSE
    LET displayQty == ReadBytes(price.rest, 4) IN IF ~displayQty.ok THEN Fail ELSE
    LET orderId == ReadBytes(displayQty.rest, 4) IN IF ~orderId.ok THEN Fail ELSE
    LET secondaryExecId == ReadBytes(orderId.rest, 4) IN IF ~secondaryExecId.ok THEN Fail ELSE
    LET orderQty == ReadBytes(secondaryExecId.rest, 4) IN IF ~orderQty.ok THEN Fail ELSE
    LET ordStatus == ReadBytes(orderQty.rest, 1) IN IF ~ordStatus.ok THEN Fail ELSE
    LET ccpCode == ReadBytes(ordStatus.rest, 1) IN IF ~ccpCode.ok THEN Fail ELSE
    LET aggressorIndicator == ReadBytes(ccpCode.rest, 1) IN IF ~aggressorIndicator.ok THEN Fail ELSE
    LET requestId == ReadBytes(aggressorIndicator.rest, 4) IN IF ~requestId.ok THEN Fail ELSE
    LET clientDataId == ReadBytes(requestId.rest, 2) IN IF ~clientDataId.ok THEN Fail ELSE
    LET algorithmicTradeIndicator == ReadBytes(clientDataId.rest, 1) IN IF ~algorithmicTradeIndicator.ok THEN Fail ELSE
    LET clientId == ReadBytes(algorithmicTradeIndicator.rest, 4) IN IF ~clientId.ok THEN Fail ELSE
    LET account == ReadBytes(clientId.rest, 5) IN IF ~account.ok THEN Fail ELSE
    LET deaFlag == ReadBytes(account.rest, 1) IN IF ~deaFlag.ok THEN Fail ELSE
    LET decisorId == ReadBytes(deaFlag.rest, 4) IN IF ~decisorId.ok THEN Fail ELSE
    LET executorId == ReadBytes(decisorId.rest, 4) IN IF ~executorId.ok THEN Fail ELSE
    LET liquidityProvisionActivity == ReadBytes(executorId.rest, 1) IN IF ~liquidityProvisionActivity.ok THEN Fail ELSE
    LET giveInMember == ReadBytes(liquidityProvisionActivity.rest, 4) IN IF ~giveInMember.ok THEN Fail ELSE
    LET firmMnemonic == ReadBytes(giveInMember.rest, 10) IN IF ~firmMnemonic.ok THEN Fail ELSE
    LET allocText == ReadBytes(firmMnemonic.rest, 18) IN IF ~allocText.ok THEN Fail ELSE
    LET lastCapacity == ReadBytes(allocText.rest, 1) IN IF ~lastCapacity.ok THEN Fail ELSE
    LET selfMatchPreventionId == ReadBytes(lastCapacity.rest, 2) IN IF ~selfMatchPreventionId.ok THEN Fail ELSE
    LET persistence == ReadBytes(selfMatchPreventionId.rest, 1) IN IF ~persistence.ok THEN Fail ELSE
    LET selfMatchPreventionType == ReadBytes(persistence.rest, 1) IN IF ~selfMatchPreventionType.ok THEN Fail ELSE
    LET member == ReadBytes(selfMatchPreventionType.rest, 4) IN IF ~member.ok THEN Fail ELSE
    LET trader == ReadBytes(member.rest, 3) IN IF ~trader.ok THEN Fail ELSE
    LET subMember == ReadBytes(trader.rest, 1) IN IF ~subMember.ok THEN Fail ELSE
    LET crossId == ReadBytes(subMember.rest, 4) IN IF ~crossId.ok THEN Fail ELSE
    LET ccv == ReadBytes(crossId.rest, 20) IN IF ~ccv.ok THEN Fail ELSE
    LET orderSecurityCode == ReadBytes(ccv.rest, 4) IN IF ~orderSecurityCode.ok THEN Fail ELSE
    LET externalMember == ReadBytes(orderSecurityCode.rest, 4) IN IF ~externalMember.ok THEN Fail ELSE
    LET riskReduction == ReadBytes(externalMember.rest, 1) IN IF ~riskReduction.ok THEN Fail ELSE
    LET secondaryOrderId2 == ReadBytes(riskReduction.rest, 4) IN IF ~secondaryOrderId2.ok THEN Fail ELSE
    LET entryDate2 == ReadBytes(secondaryOrderId2.rest, 4) IN IF ~entryDate2.ok THEN Fail ELSE
    LET priority2 == ReadBytes(entryDate2.rest, 4) IN IF ~priority2.ok THEN Fail ELSE
    LET price2 == ReadBytes(priority2.rest, 8) IN IF ~price2.ok THEN Fail ELSE
    LET displayQty2 == ReadBytes(price2.rest, 4) IN IF ~displayQty2.ok THEN Fail ELSE
    LET orderId2 == ReadBytes(displayQty2.rest, 4) IN IF ~orderId2.ok THEN Fail ELSE
    LET secondaryExecId2 == ReadBytes(orderId2.rest, 4) IN IF ~secondaryExecId2.ok THEN Fail ELSE
    LET orderQty2 == ReadBytes(secondaryExecId2.rest, 4) IN IF ~orderQty2.ok THEN Fail ELSE
    LET ordStatus2 == ReadBytes(orderQty2.rest, 1) IN IF ~ordStatus2.ok THEN Fail ELSE
    LET ccpCode2 == ReadBytes(ordStatus2.rest, 1) IN IF ~ccpCode2.ok THEN Fail ELSE
    LET aggressorIndicator2 == ReadBytes(ccpCode2.rest, 1) IN IF ~aggressorIndicator2.ok THEN Fail ELSE
    LET requestId2 == ReadBytes(aggressorIndicator2.rest, 4) IN IF ~requestId2.ok THEN Fail ELSE
    LET clientDataId2 == ReadBytes(requestId2.rest, 2) IN IF ~clientDataId2.ok THEN Fail ELSE
    LET algorithmicTradeIndicator2 == ReadBytes(clientDataId2.rest, 1) IN IF ~algorithmicTradeIndicator2.ok THEN Fail ELSE
    LET clientId2 == ReadBytes(algorithmicTradeIndicator2.rest, 4) IN IF ~clientId2.ok THEN Fail ELSE
    LET account2 == ReadBytes(clientId2.rest, 5) IN IF ~account2.ok THEN Fail ELSE
    LET deaFlag2 == ReadBytes(account2.rest, 1) IN IF ~deaFlag2.ok THEN Fail ELSE
    LET decisorId2 == ReadBytes(deaFlag2.rest, 4) IN IF ~decisorId2.ok THEN Fail ELSE
    LET executorId2 == ReadBytes(decisorId2.rest, 4) IN IF ~executorId2.ok THEN Fail ELSE
    LET liquidityProvisionActivity2 == ReadBytes(executorId2.rest, 1) IN IF ~liquidityProvisionActivity2.ok THEN Fail ELSE
    LET giveInMember2 == ReadBytes(liquidityProvisionActivity2.rest, 4) IN IF ~giveInMember2.ok THEN Fail ELSE
    LET firmMnemonic2 == ReadBytes(giveInMember2.rest, 10) IN IF ~firmMnemonic2.ok THEN Fail ELSE
    LET allocText2 == ReadBytes(firmMnemonic2.rest, 18) IN IF ~allocText2.ok THEN Fail ELSE
    LET lastCapacity2 == ReadBytes(allocText2.rest, 1) IN IF ~lastCapacity2.ok THEN Fail ELSE
    LET selfMatchPreventionId2 == ReadBytes(lastCapacity2.rest, 2) IN IF ~selfMatchPreventionId2.ok THEN Fail ELSE
    LET persistence2 == ReadBytes(selfMatchPreventionId2.rest, 1) IN IF ~persistence2.ok THEN Fail ELSE
    LET selfMatchPreventionType2 == ReadBytes(persistence2.rest, 1) IN IF ~selfMatchPreventionType2.ok THEN Fail ELSE
    LET member2 == ReadBytes(selfMatchPreventionType2.rest, 4) IN IF ~member2.ok THEN Fail ELSE
    LET trader2 == ReadBytes(member2.rest, 3) IN IF ~trader2.ok THEN Fail ELSE
    LET subMember2 == ReadBytes(trader2.rest, 1) IN IF ~subMember2.ok THEN Fail ELSE
    LET crossId2 == ReadBytes(subMember2.rest, 4) IN IF ~crossId2.ok THEN Fail ELSE
    LET ccv2 == ReadBytes(crossId2.rest, 20) IN IF ~ccv2.ok THEN Fail ELSE
    LET orderSecurityCode2 == ReadBytes(ccv2.rest, 4) IN IF ~orderSecurityCode2.ok THEN Fail ELSE
    LET externalMember2 == ReadBytes(orderSecurityCode2.rest, 4) IN IF ~externalMember2.ok THEN Fail ELSE
    LET riskReduction2 == ReadBytes(externalMember2.rest, 1) IN IF ~riskReduction2.ok THEN Fail ELSE
    Ok([ sequenceNumber              |-> sequenceNumber.value,
         securityCode                |-> securityCode.value,
         transactionDateAndTime      |-> transactionDateAndTime.value,
         marketSegmentId             |-> marketSegmentId.value,
         tradingSessionId            |-> tradingSessionId.value,
         trdMatchId                  |-> trdMatchId.value,
         tradeType                   |-> tradeType.value,
         lastPx                      |-> lastPx.value,
         lastQty                     |-> lastQty.value,
         grossTradeAmt               |-> grossTradeAmt.value,
         designation                 |-> designation.value,
         marketMechanism             |-> marketMechanism.value,
         algoFlag                    |-> algoFlag.value,
         transactionCategory         |-> transactionCategory.value,
         strategyTrdMatchId          |-> strategyTrdMatchId.value,
         lastChangeFlag              |-> lastChangeFlag.value,
         bencRfptFlag                |-> bencRfptFlag.value,
         tradePriceCondition         |-> tradePriceCondition.value,
         preTradeTransparencyWaiver  |-> preTradeTransparencyWaiver.value,
         deferralWaiver              |-> deferralWaiver.value,
         postDeferralPublicationType |-> postDeferralPublicationType.value,
         publishDateAndTime          |-> publishDateAndTime.value,
         tradeDate                   |-> tradeDate.value,
         tradeSessionDate            |-> tradeSessionDate.value,
         amendedTradeType            |-> amendedTradeType.value,
         execRefId                   |-> execRefId.value,
         amendedTradeDate            |-> amendedTradeDate.value,
         broker                      |-> broker.value,
         brokerTrader                |-> brokerTrader.value,
         brokerText                  |-> brokerText.value,
         cancelPreAmendment          |-> cancelPreAmendment.value,
         secondaryOrderId            |-> secondaryOrderId.value,
         entryDate                   |-> entryDate.value,
         priority                    |-> priority.value,
         price                       |-> price.value,
         displayQty                  |-> displayQty.value,
         orderId                     |-> orderId.value,
         secondaryExecId             |-> secondaryExecId.value,
         orderQty                    |-> orderQty.value,
         ordStatus                   |-> ordStatus.value,
         ccpCode                     |-> ccpCode.value,
         aggressorIndicator          |-> aggressorIndicator.value,
         requestId                   |-> requestId.value,
         clientDataId                |-> clientDataId.value,
         algorithmicTradeIndicator   |-> algorithmicTradeIndicator.value,
         clientId                    |-> clientId.value,
         account                     |-> account.value,
         deaFlag                     |-> deaFlag.value,
         decisorId                   |-> decisorId.value,
         executorId                  |-> executorId.value,
         liquidityProvisionActivity  |-> liquidityProvisionActivity.value,
         giveInMember                |-> giveInMember.value,
         firmMnemonic                |-> firmMnemonic.value,
         allocText                   |-> allocText.value,
         lastCapacity                |-> lastCapacity.value,
         selfMatchPreventionId       |-> selfMatchPreventionId.value,
         persistence                 |-> persistence.value,
         selfMatchPreventionType     |-> selfMatchPreventionType.value,
         member                      |-> member.value,
         trader                      |-> trader.value,
         subMember                   |-> subMember.value,
         crossId                     |-> crossId.value,
         ccv                         |-> ccv.value,
         orderSecurityCode           |-> orderSecurityCode.value,
         externalMember              |-> externalMember.value,
         riskReduction               |-> riskReduction.value,
         secondaryOrderId2           |-> secondaryOrderId2.value,
         entryDate2                  |-> entryDate2.value,
         priority2                   |-> priority2.value,
         price2                      |-> price2.value,
         displayQty2                 |-> displayQty2.value,
         orderId2                    |-> orderId2.value,
         secondaryExecId2            |-> secondaryExecId2.value,
         orderQty2                   |-> orderQty2.value,
         ordStatus2                  |-> ordStatus2.value,
         ccpCode2                    |-> ccpCode2.value,
         aggressorIndicator2         |-> aggressorIndicator2.value,
         requestId2                  |-> requestId2.value,
         clientDataId2               |-> clientDataId2.value,
         algorithmicTradeIndicator2  |-> algorithmicTradeIndicator2.value,
         clientId2                   |-> clientId2.value,
         account2                    |-> account2.value,
         deaFlag2                    |-> deaFlag2.value,
         decisorId2                  |-> decisorId2.value,
         executorId2                 |-> executorId2.value,
         liquidityProvisionActivity2 |-> liquidityProvisionActivity2.value,
         giveInMember2               |-> giveInMember2.value,
         firmMnemonic2               |-> firmMnemonic2.value,
         allocText2                  |-> allocText2.value,
         lastCapacity2               |-> lastCapacity2.value,
         selfMatchPreventionId2      |-> selfMatchPreventionId2.value,
         persistence2                |-> persistence2.value,
         selfMatchPreventionType2    |-> selfMatchPreventionType2.value,
         member2                     |-> member2.value,
         trader2                     |-> trader2.value,
         subMember2                  |-> subMember2.value,
         crossId2                    |-> crossId2.value,
         ccv2                        |-> ccv2.value,
         orderSecurityCode2          |-> orderSecurityCode2.value,
         externalMember2             |-> externalMember2.value,
         riskReduction2              |-> riskReduction2.value ], riskReduction2.rest)

ZeroTradeTradeAmendmentOrCancellation2LegsPrivateInformationMessage ==
    [ sequenceNumber              |-> [i \in 1 .. 4 |-> 0],
      securityCode                |-> [i \in 1 .. 4 |-> 0],
      transactionDateAndTime      |-> [i \in 1 .. 8 |-> 0],
      marketSegmentId             |-> [i \in 1 .. 4 |-> 0],
      tradingSessionId            |-> [i \in 1 .. 1 |-> 0],
      trdMatchId                  |-> [i \in 1 .. 4 |-> 0],
      tradeType                   |-> [i \in 1 .. 1 |-> 0],
      lastPx                      |-> [i \in 1 .. 8 |-> 0],
      lastQty                     |-> [i \in 1 .. 4 |-> 0],
      grossTradeAmt               |-> [i \in 1 .. 8 |-> 0],
      designation                 |-> [i \in 1 .. 1 |-> 0],
      marketMechanism             |-> [i \in 1 .. 1 |-> 0],
      algoFlag                    |-> [i \in 1 .. 1 |-> 0],
      transactionCategory         |-> [i \in 1 .. 1 |-> 0],
      strategyTrdMatchId          |-> [i \in 1 .. 4 |-> 0],
      lastChangeFlag              |-> [i \in 1 .. 1 |-> 0],
      bencRfptFlag                |-> [i \in 1 .. 1 |-> 0],
      tradePriceCondition         |-> [i \in 1 .. 1 |-> 0],
      preTradeTransparencyWaiver  |-> [i \in 1 .. 1 |-> 0],
      deferralWaiver              |-> [i \in 1 .. 1 |-> 0],
      postDeferralPublicationType |-> [i \in 1 .. 1 |-> 0],
      publishDateAndTime          |-> [i \in 1 .. 8 |-> 0],
      tradeDate                   |-> [i \in 1 .. 8 |-> 0],
      tradeSessionDate            |-> [i \in 1 .. 4 |-> 0],
      amendedTradeType            |-> [i \in 1 .. 1 |-> 0],
      execRefId                   |-> [i \in 1 .. 4 |-> 0],
      amendedTradeDate            |-> [i \in 1 .. 4 |-> 0],
      broker                      |-> [i \in 1 .. 4 |-> 0],
      brokerTrader                |-> [i \in 1 .. 3 |-> 0],
      brokerText                  |-> [i \in 1 .. 15 |-> 0],
      cancelPreAmendment          |-> [i \in 1 .. 1 |-> 0],
      secondaryOrderId            |-> [i \in 1 .. 4 |-> 0],
      entryDate                   |-> [i \in 1 .. 4 |-> 0],
      priority                    |-> [i \in 1 .. 4 |-> 0],
      price                       |-> [i \in 1 .. 8 |-> 0],
      displayQty                  |-> [i \in 1 .. 4 |-> 0],
      orderId                     |-> [i \in 1 .. 4 |-> 0],
      secondaryExecId             |-> [i \in 1 .. 4 |-> 0],
      orderQty                    |-> [i \in 1 .. 4 |-> 0],
      ordStatus                   |-> [i \in 1 .. 1 |-> 0],
      ccpCode                     |-> [i \in 1 .. 1 |-> 0],
      aggressorIndicator          |-> [i \in 1 .. 1 |-> 0],
      requestId                   |-> [i \in 1 .. 4 |-> 0],
      clientDataId                |-> [i \in 1 .. 2 |-> 0],
      algorithmicTradeIndicator   |-> [i \in 1 .. 1 |-> 0],
      clientId                    |-> [i \in 1 .. 4 |-> 0],
      account                     |-> [i \in 1 .. 5 |-> 0],
      deaFlag                     |-> [i \in 1 .. 1 |-> 0],
      decisorId                   |-> [i \in 1 .. 4 |-> 0],
      executorId                  |-> [i \in 1 .. 4 |-> 0],
      liquidityProvisionActivity  |-> [i \in 1 .. 1 |-> 0],
      giveInMember                |-> [i \in 1 .. 4 |-> 0],
      firmMnemonic                |-> [i \in 1 .. 10 |-> 0],
      allocText                   |-> [i \in 1 .. 18 |-> 0],
      lastCapacity                |-> [i \in 1 .. 1 |-> 0],
      selfMatchPreventionId       |-> [i \in 1 .. 2 |-> 0],
      persistence                 |-> [i \in 1 .. 1 |-> 0],
      selfMatchPreventionType     |-> [i \in 1 .. 1 |-> 0],
      member                      |-> [i \in 1 .. 4 |-> 0],
      trader                      |-> [i \in 1 .. 3 |-> 0],
      subMember                   |-> [i \in 1 .. 1 |-> 0],
      crossId                     |-> [i \in 1 .. 4 |-> 0],
      ccv                         |-> [i \in 1 .. 20 |-> 0],
      orderSecurityCode           |-> [i \in 1 .. 4 |-> 0],
      externalMember              |-> [i \in 1 .. 4 |-> 0],
      riskReduction               |-> [i \in 1 .. 1 |-> 0],
      secondaryOrderId2           |-> [i \in 1 .. 4 |-> 0],
      entryDate2                  |-> [i \in 1 .. 4 |-> 0],
      priority2                   |-> [i \in 1 .. 4 |-> 0],
      price2                      |-> [i \in 1 .. 8 |-> 0],
      displayQty2                 |-> [i \in 1 .. 4 |-> 0],
      orderId2                    |-> [i \in 1 .. 4 |-> 0],
      secondaryExecId2            |-> [i \in 1 .. 4 |-> 0],
      orderQty2                   |-> [i \in 1 .. 4 |-> 0],
      ordStatus2                  |-> [i \in 1 .. 1 |-> 0],
      ccpCode2                    |-> [i \in 1 .. 1 |-> 0],
      aggressorIndicator2         |-> [i \in 1 .. 1 |-> 0],
      requestId2                  |-> [i \in 1 .. 4 |-> 0],
      clientDataId2               |-> [i \in 1 .. 2 |-> 0],
      algorithmicTradeIndicator2  |-> [i \in 1 .. 1 |-> 0],
      clientId2                   |-> [i \in 1 .. 4 |-> 0],
      account2                    |-> [i \in 1 .. 5 |-> 0],
      deaFlag2                    |-> [i \in 1 .. 1 |-> 0],
      decisorId2                  |-> [i \in 1 .. 4 |-> 0],
      executorId2                 |-> [i \in 1 .. 4 |-> 0],
      liquidityProvisionActivity2 |-> [i \in 1 .. 1 |-> 0],
      giveInMember2               |-> [i \in 1 .. 4 |-> 0],
      firmMnemonic2               |-> [i \in 1 .. 10 |-> 0],
      allocText2                  |-> [i \in 1 .. 18 |-> 0],
      lastCapacity2               |-> [i \in 1 .. 1 |-> 0],
      selfMatchPreventionId2      |-> [i \in 1 .. 2 |-> 0],
      persistence2                |-> [i \in 1 .. 1 |-> 0],
      selfMatchPreventionType2    |-> [i \in 1 .. 1 |-> 0],
      member2                     |-> [i \in 1 .. 4 |-> 0],
      trader2                     |-> [i \in 1 .. 3 |-> 0],
      subMember2                  |-> [i \in 1 .. 1 |-> 0],
      crossId2                    |-> [i \in 1 .. 4 |-> 0],
      ccv2                        |-> [i \in 1 .. 20 |-> 0],
      orderSecurityCode2          |-> [i \in 1 .. 4 |-> 0],
      externalMember2             |-> [i \in 1 .. 4 |-> 0],
      riskReduction2              |-> [i \in 1 .. 1 |-> 0] ]

(* Trade Trade Amendment Or Cancellation 2 Legs Private Information Message at zero, then each field in turn at the values it is checked at *)
CheckedTradeTradeAmendmentOrCancellation2LegsPrivateInformationMessage ==
    { ZeroTradeTradeAmendmentOrCancellation2LegsPrivateInformationMessage }
        \cup { [ZeroTradeTradeAmendmentOrCancellation2LegsPrivateInformationMessage EXCEPT !.sequenceNumber = one] : one \in Sample(4) }
        \cup { [ZeroTradeTradeAmendmentOrCancellation2LegsPrivateInformationMessage EXCEPT !.securityCode = one] : one \in Sample(4) }
        \cup { [ZeroTradeTradeAmendmentOrCancellation2LegsPrivateInformationMessage EXCEPT !.transactionDateAndTime = one] : one \in Sample(8) }
        \cup { [ZeroTradeTradeAmendmentOrCancellation2LegsPrivateInformationMessage EXCEPT !.marketSegmentId = one] : one \in Sample(4) }
        \cup { [ZeroTradeTradeAmendmentOrCancellation2LegsPrivateInformationMessage EXCEPT !.tradingSessionId = one] : one \in Sample(1) }
        \cup { [ZeroTradeTradeAmendmentOrCancellation2LegsPrivateInformationMessage EXCEPT !.trdMatchId = one] : one \in Sample(4) }
        \cup { [ZeroTradeTradeAmendmentOrCancellation2LegsPrivateInformationMessage EXCEPT !.tradeType = one] : one \in Sample(1) }
        \cup { [ZeroTradeTradeAmendmentOrCancellation2LegsPrivateInformationMessage EXCEPT !.lastPx = one] : one \in Sample(8) }
        \cup { [ZeroTradeTradeAmendmentOrCancellation2LegsPrivateInformationMessage EXCEPT !.lastQty = one] : one \in Sample(4) }
        \cup { [ZeroTradeTradeAmendmentOrCancellation2LegsPrivateInformationMessage EXCEPT !.grossTradeAmt = one] : one \in Sample(8) }
        \cup { [ZeroTradeTradeAmendmentOrCancellation2LegsPrivateInformationMessage EXCEPT !.designation = one] : one \in Sample(1) }
        \cup { [ZeroTradeTradeAmendmentOrCancellation2LegsPrivateInformationMessage EXCEPT !.marketMechanism = one] : one \in Sample(1) }
        \cup { [ZeroTradeTradeAmendmentOrCancellation2LegsPrivateInformationMessage EXCEPT !.algoFlag = one] : one \in Sample(1) }
        \cup { [ZeroTradeTradeAmendmentOrCancellation2LegsPrivateInformationMessage EXCEPT !.transactionCategory = one] : one \in Sample(1) }
        \cup { [ZeroTradeTradeAmendmentOrCancellation2LegsPrivateInformationMessage EXCEPT !.strategyTrdMatchId = one] : one \in Sample(4) }
        \cup { [ZeroTradeTradeAmendmentOrCancellation2LegsPrivateInformationMessage EXCEPT !.lastChangeFlag = one] : one \in Sample(1) }
        \cup { [ZeroTradeTradeAmendmentOrCancellation2LegsPrivateInformationMessage EXCEPT !.bencRfptFlag = one] : one \in Sample(1) }
        \cup { [ZeroTradeTradeAmendmentOrCancellation2LegsPrivateInformationMessage EXCEPT !.tradePriceCondition = one] : one \in Sample(1) }
        \cup { [ZeroTradeTradeAmendmentOrCancellation2LegsPrivateInformationMessage EXCEPT !.preTradeTransparencyWaiver = one] : one \in Sample(1) }
        \cup { [ZeroTradeTradeAmendmentOrCancellation2LegsPrivateInformationMessage EXCEPT !.deferralWaiver = one] : one \in Sample(1) }
        \cup { [ZeroTradeTradeAmendmentOrCancellation2LegsPrivateInformationMessage EXCEPT !.postDeferralPublicationType = one] : one \in Sample(1) }
        \cup { [ZeroTradeTradeAmendmentOrCancellation2LegsPrivateInformationMessage EXCEPT !.publishDateAndTime = one] : one \in Sample(8) }
        \cup { [ZeroTradeTradeAmendmentOrCancellation2LegsPrivateInformationMessage EXCEPT !.tradeDate = one] : one \in Sample(8) }
        \cup { [ZeroTradeTradeAmendmentOrCancellation2LegsPrivateInformationMessage EXCEPT !.tradeSessionDate = one] : one \in Sample(4) }
        \cup { [ZeroTradeTradeAmendmentOrCancellation2LegsPrivateInformationMessage EXCEPT !.amendedTradeType = one] : one \in Sample(1) }
        \cup { [ZeroTradeTradeAmendmentOrCancellation2LegsPrivateInformationMessage EXCEPT !.execRefId = one] : one \in Sample(4) }
        \cup { [ZeroTradeTradeAmendmentOrCancellation2LegsPrivateInformationMessage EXCEPT !.amendedTradeDate = one] : one \in Sample(4) }
        \cup { [ZeroTradeTradeAmendmentOrCancellation2LegsPrivateInformationMessage EXCEPT !.broker = one] : one \in Sample(4) }
        \cup { [ZeroTradeTradeAmendmentOrCancellation2LegsPrivateInformationMessage EXCEPT !.brokerTrader = one] : one \in Sample(3) }
        \cup { [ZeroTradeTradeAmendmentOrCancellation2LegsPrivateInformationMessage EXCEPT !.brokerText = one] : one \in Sample(15) }
        \cup { [ZeroTradeTradeAmendmentOrCancellation2LegsPrivateInformationMessage EXCEPT !.cancelPreAmendment = one] : one \in Sample(1) }
        \cup { [ZeroTradeTradeAmendmentOrCancellation2LegsPrivateInformationMessage EXCEPT !.secondaryOrderId = one] : one \in Sample(4) }
        \cup { [ZeroTradeTradeAmendmentOrCancellation2LegsPrivateInformationMessage EXCEPT !.entryDate = one] : one \in Sample(4) }
        \cup { [ZeroTradeTradeAmendmentOrCancellation2LegsPrivateInformationMessage EXCEPT !.priority = one] : one \in Sample(4) }
        \cup { [ZeroTradeTradeAmendmentOrCancellation2LegsPrivateInformationMessage EXCEPT !.price = one] : one \in Sample(8) }
        \cup { [ZeroTradeTradeAmendmentOrCancellation2LegsPrivateInformationMessage EXCEPT !.displayQty = one] : one \in Sample(4) }
        \cup { [ZeroTradeTradeAmendmentOrCancellation2LegsPrivateInformationMessage EXCEPT !.orderId = one] : one \in Sample(4) }
        \cup { [ZeroTradeTradeAmendmentOrCancellation2LegsPrivateInformationMessage EXCEPT !.secondaryExecId = one] : one \in Sample(4) }
        \cup { [ZeroTradeTradeAmendmentOrCancellation2LegsPrivateInformationMessage EXCEPT !.orderQty = one] : one \in Sample(4) }
        \cup { [ZeroTradeTradeAmendmentOrCancellation2LegsPrivateInformationMessage EXCEPT !.ordStatus = one] : one \in Sample(1) }
        \cup { [ZeroTradeTradeAmendmentOrCancellation2LegsPrivateInformationMessage EXCEPT !.ccpCode = one] : one \in Sample(1) }
        \cup { [ZeroTradeTradeAmendmentOrCancellation2LegsPrivateInformationMessage EXCEPT !.aggressorIndicator = one] : one \in Sample(1) }
        \cup { [ZeroTradeTradeAmendmentOrCancellation2LegsPrivateInformationMessage EXCEPT !.requestId = one] : one \in Sample(4) }
        \cup { [ZeroTradeTradeAmendmentOrCancellation2LegsPrivateInformationMessage EXCEPT !.clientDataId = one] : one \in Sample(2) }
        \cup { [ZeroTradeTradeAmendmentOrCancellation2LegsPrivateInformationMessage EXCEPT !.algorithmicTradeIndicator = one] : one \in Sample(1) }
        \cup { [ZeroTradeTradeAmendmentOrCancellation2LegsPrivateInformationMessage EXCEPT !.clientId = one] : one \in Sample(4) }
        \cup { [ZeroTradeTradeAmendmentOrCancellation2LegsPrivateInformationMessage EXCEPT !.account = one] : one \in Sample(5) }
        \cup { [ZeroTradeTradeAmendmentOrCancellation2LegsPrivateInformationMessage EXCEPT !.deaFlag = one] : one \in Sample(1) }
        \cup { [ZeroTradeTradeAmendmentOrCancellation2LegsPrivateInformationMessage EXCEPT !.decisorId = one] : one \in Sample(4) }
        \cup { [ZeroTradeTradeAmendmentOrCancellation2LegsPrivateInformationMessage EXCEPT !.executorId = one] : one \in Sample(4) }
        \cup { [ZeroTradeTradeAmendmentOrCancellation2LegsPrivateInformationMessage EXCEPT !.liquidityProvisionActivity = one] : one \in Sample(1) }
        \cup { [ZeroTradeTradeAmendmentOrCancellation2LegsPrivateInformationMessage EXCEPT !.giveInMember = one] : one \in Sample(4) }
        \cup { [ZeroTradeTradeAmendmentOrCancellation2LegsPrivateInformationMessage EXCEPT !.firmMnemonic = one] : one \in Sample(10) }
        \cup { [ZeroTradeTradeAmendmentOrCancellation2LegsPrivateInformationMessage EXCEPT !.allocText = one] : one \in Sample(18) }
        \cup { [ZeroTradeTradeAmendmentOrCancellation2LegsPrivateInformationMessage EXCEPT !.lastCapacity = one] : one \in Sample(1) }
        \cup { [ZeroTradeTradeAmendmentOrCancellation2LegsPrivateInformationMessage EXCEPT !.selfMatchPreventionId = one] : one \in Sample(2) }
        \cup { [ZeroTradeTradeAmendmentOrCancellation2LegsPrivateInformationMessage EXCEPT !.persistence = one] : one \in Sample(1) }
        \cup { [ZeroTradeTradeAmendmentOrCancellation2LegsPrivateInformationMessage EXCEPT !.selfMatchPreventionType = one] : one \in Sample(1) }
        \cup { [ZeroTradeTradeAmendmentOrCancellation2LegsPrivateInformationMessage EXCEPT !.member = one] : one \in Sample(4) }
        \cup { [ZeroTradeTradeAmendmentOrCancellation2LegsPrivateInformationMessage EXCEPT !.trader = one] : one \in Sample(3) }
        \cup { [ZeroTradeTradeAmendmentOrCancellation2LegsPrivateInformationMessage EXCEPT !.subMember = one] : one \in Sample(1) }
        \cup { [ZeroTradeTradeAmendmentOrCancellation2LegsPrivateInformationMessage EXCEPT !.crossId = one] : one \in Sample(4) }
        \cup { [ZeroTradeTradeAmendmentOrCancellation2LegsPrivateInformationMessage EXCEPT !.ccv = one] : one \in Sample(20) }
        \cup { [ZeroTradeTradeAmendmentOrCancellation2LegsPrivateInformationMessage EXCEPT !.orderSecurityCode = one] : one \in Sample(4) }
        \cup { [ZeroTradeTradeAmendmentOrCancellation2LegsPrivateInformationMessage EXCEPT !.externalMember = one] : one \in Sample(4) }
        \cup { [ZeroTradeTradeAmendmentOrCancellation2LegsPrivateInformationMessage EXCEPT !.riskReduction = one] : one \in Sample(1) }
        \cup { [ZeroTradeTradeAmendmentOrCancellation2LegsPrivateInformationMessage EXCEPT !.secondaryOrderId2 = one] : one \in Sample(4) }
        \cup { [ZeroTradeTradeAmendmentOrCancellation2LegsPrivateInformationMessage EXCEPT !.entryDate2 = one] : one \in Sample(4) }
        \cup { [ZeroTradeTradeAmendmentOrCancellation2LegsPrivateInformationMessage EXCEPT !.priority2 = one] : one \in Sample(4) }
        \cup { [ZeroTradeTradeAmendmentOrCancellation2LegsPrivateInformationMessage EXCEPT !.price2 = one] : one \in Sample(8) }
        \cup { [ZeroTradeTradeAmendmentOrCancellation2LegsPrivateInformationMessage EXCEPT !.displayQty2 = one] : one \in Sample(4) }
        \cup { [ZeroTradeTradeAmendmentOrCancellation2LegsPrivateInformationMessage EXCEPT !.orderId2 = one] : one \in Sample(4) }
        \cup { [ZeroTradeTradeAmendmentOrCancellation2LegsPrivateInformationMessage EXCEPT !.secondaryExecId2 = one] : one \in Sample(4) }
        \cup { [ZeroTradeTradeAmendmentOrCancellation2LegsPrivateInformationMessage EXCEPT !.orderQty2 = one] : one \in Sample(4) }
        \cup { [ZeroTradeTradeAmendmentOrCancellation2LegsPrivateInformationMessage EXCEPT !.ordStatus2 = one] : one \in Sample(1) }
        \cup { [ZeroTradeTradeAmendmentOrCancellation2LegsPrivateInformationMessage EXCEPT !.ccpCode2 = one] : one \in Sample(1) }
        \cup { [ZeroTradeTradeAmendmentOrCancellation2LegsPrivateInformationMessage EXCEPT !.aggressorIndicator2 = one] : one \in Sample(1) }
        \cup { [ZeroTradeTradeAmendmentOrCancellation2LegsPrivateInformationMessage EXCEPT !.requestId2 = one] : one \in Sample(4) }
        \cup { [ZeroTradeTradeAmendmentOrCancellation2LegsPrivateInformationMessage EXCEPT !.clientDataId2 = one] : one \in Sample(2) }
        \cup { [ZeroTradeTradeAmendmentOrCancellation2LegsPrivateInformationMessage EXCEPT !.algorithmicTradeIndicator2 = one] : one \in Sample(1) }
        \cup { [ZeroTradeTradeAmendmentOrCancellation2LegsPrivateInformationMessage EXCEPT !.clientId2 = one] : one \in Sample(4) }
        \cup { [ZeroTradeTradeAmendmentOrCancellation2LegsPrivateInformationMessage EXCEPT !.account2 = one] : one \in Sample(5) }
        \cup { [ZeroTradeTradeAmendmentOrCancellation2LegsPrivateInformationMessage EXCEPT !.deaFlag2 = one] : one \in Sample(1) }
        \cup { [ZeroTradeTradeAmendmentOrCancellation2LegsPrivateInformationMessage EXCEPT !.decisorId2 = one] : one \in Sample(4) }
        \cup { [ZeroTradeTradeAmendmentOrCancellation2LegsPrivateInformationMessage EXCEPT !.executorId2 = one] : one \in Sample(4) }
        \cup { [ZeroTradeTradeAmendmentOrCancellation2LegsPrivateInformationMessage EXCEPT !.liquidityProvisionActivity2 = one] : one \in Sample(1) }
        \cup { [ZeroTradeTradeAmendmentOrCancellation2LegsPrivateInformationMessage EXCEPT !.giveInMember2 = one] : one \in Sample(4) }
        \cup { [ZeroTradeTradeAmendmentOrCancellation2LegsPrivateInformationMessage EXCEPT !.firmMnemonic2 = one] : one \in Sample(10) }
        \cup { [ZeroTradeTradeAmendmentOrCancellation2LegsPrivateInformationMessage EXCEPT !.allocText2 = one] : one \in Sample(18) }
        \cup { [ZeroTradeTradeAmendmentOrCancellation2LegsPrivateInformationMessage EXCEPT !.lastCapacity2 = one] : one \in Sample(1) }
        \cup { [ZeroTradeTradeAmendmentOrCancellation2LegsPrivateInformationMessage EXCEPT !.selfMatchPreventionId2 = one] : one \in Sample(2) }
        \cup { [ZeroTradeTradeAmendmentOrCancellation2LegsPrivateInformationMessage EXCEPT !.persistence2 = one] : one \in Sample(1) }
        \cup { [ZeroTradeTradeAmendmentOrCancellation2LegsPrivateInformationMessage EXCEPT !.selfMatchPreventionType2 = one] : one \in Sample(1) }
        \cup { [ZeroTradeTradeAmendmentOrCancellation2LegsPrivateInformationMessage EXCEPT !.member2 = one] : one \in Sample(4) }
        \cup { [ZeroTradeTradeAmendmentOrCancellation2LegsPrivateInformationMessage EXCEPT !.trader2 = one] : one \in Sample(3) }
        \cup { [ZeroTradeTradeAmendmentOrCancellation2LegsPrivateInformationMessage EXCEPT !.subMember2 = one] : one \in Sample(1) }
        \cup { [ZeroTradeTradeAmendmentOrCancellation2LegsPrivateInformationMessage EXCEPT !.crossId2 = one] : one \in Sample(4) }
        \cup { [ZeroTradeTradeAmendmentOrCancellation2LegsPrivateInformationMessage EXCEPT !.ccv2 = one] : one \in Sample(20) }
        \cup { [ZeroTradeTradeAmendmentOrCancellation2LegsPrivateInformationMessage EXCEPT !.orderSecurityCode2 = one] : one \in Sample(4) }
        \cup { [ZeroTradeTradeAmendmentOrCancellation2LegsPrivateInformationMessage EXCEPT !.externalMember2 = one] : one \in Sample(4) }
        \cup { [ZeroTradeTradeAmendmentOrCancellation2LegsPrivateInformationMessage EXCEPT !.riskReduction2 = one] : one \in Sample(1) }

(***************************************************************************)
(* Execution Private Information 1 Leg Buy Market Order Message: 124 bytes *)
(***************************************************************************)

ExecutionPrivateInformation1LegBuyMarketOrderMessage ==
    [ sequenceNumber         : Sample(4),
      securityCode           : Sample(4),
      transactionDateAndTime : Sample(8),
      marketSegmentId        : Sample(4),
      tradingSessionId       : Sample(1),
      trdMatchId             : Sample(4),
      tradeType              : Sample(1),
      lastPx                 : Sample(8),
      lastQty                : Sample(4),
      grossTradeAmt          : Sample(8),
      designation            : Sample(1),
      marketMechanism        : Sample(1),
      algoFlag               : Sample(1),
      transactionCategory    : Sample(1),
      strategyTrdMatchId     : Sample(4),
      secondaryOrderId       : Sample(4),
      entryDate              : Sample(4),
      priority               : Sample(4),
      price                  : Sample(8),
      displayQty             : Sample(4),
      orderId                : Sample(4),
      secondaryExecId        : Sample(4),
      orderQty               : Sample(4),
      ordStatus              : Sample(1),
      ccpCode                : Sample(1),
      aggressorIndicator     : Sample(1),
      requestId              : Sample(4),
      clientDataId           : Sample(2),
      secondaryOrderId2      : Sample(4),
      entryDate2             : Sample(4),
      priority2              : Sample(4),
      price2                 : Sample(8),
      displayQty2            : Sample(4),
      retailClFlag2          : Sample(1) ]

EncodeExecutionPrivateInformation1LegBuyMarketOrderMessage(message) ==
    message.sequenceNumber
        \o message.securityCode
        \o message.transactionDateAndTime
        \o message.marketSegmentId
        \o message.tradingSessionId
        \o message.trdMatchId
        \o message.tradeType
        \o message.lastPx
        \o message.lastQty
        \o message.grossTradeAmt
        \o message.designation
        \o message.marketMechanism
        \o message.algoFlag
        \o message.transactionCategory
        \o message.strategyTrdMatchId
        \o message.secondaryOrderId
        \o message.entryDate
        \o message.priority
        \o message.price
        \o message.displayQty
        \o message.orderId
        \o message.secondaryExecId
        \o message.orderQty
        \o message.ordStatus
        \o message.ccpCode
        \o message.aggressorIndicator
        \o message.requestId
        \o message.clientDataId
        \o message.secondaryOrderId2
        \o message.entryDate2
        \o message.priority2
        \o message.price2
        \o message.displayQty2
        \o message.retailClFlag2

DecodeExecutionPrivateInformation1LegBuyMarketOrderMessage(bytes) ==
    LET sequenceNumber == ReadBytes(bytes, 4) IN IF ~sequenceNumber.ok THEN Fail ELSE
    LET securityCode == ReadBytes(sequenceNumber.rest, 4) IN IF ~securityCode.ok THEN Fail ELSE
    LET transactionDateAndTime == ReadBytes(securityCode.rest, 8) IN IF ~transactionDateAndTime.ok THEN Fail ELSE
    LET marketSegmentId == ReadBytes(transactionDateAndTime.rest, 4) IN IF ~marketSegmentId.ok THEN Fail ELSE
    LET tradingSessionId == ReadBytes(marketSegmentId.rest, 1) IN IF ~tradingSessionId.ok THEN Fail ELSE
    LET trdMatchId == ReadBytes(tradingSessionId.rest, 4) IN IF ~trdMatchId.ok THEN Fail ELSE
    LET tradeType == ReadBytes(trdMatchId.rest, 1) IN IF ~tradeType.ok THEN Fail ELSE
    LET lastPx == ReadBytes(tradeType.rest, 8) IN IF ~lastPx.ok THEN Fail ELSE
    LET lastQty == ReadBytes(lastPx.rest, 4) IN IF ~lastQty.ok THEN Fail ELSE
    LET grossTradeAmt == ReadBytes(lastQty.rest, 8) IN IF ~grossTradeAmt.ok THEN Fail ELSE
    LET designation == ReadBytes(grossTradeAmt.rest, 1) IN IF ~designation.ok THEN Fail ELSE
    LET marketMechanism == ReadBytes(designation.rest, 1) IN IF ~marketMechanism.ok THEN Fail ELSE
    LET algoFlag == ReadBytes(marketMechanism.rest, 1) IN IF ~algoFlag.ok THEN Fail ELSE
    LET transactionCategory == ReadBytes(algoFlag.rest, 1) IN IF ~transactionCategory.ok THEN Fail ELSE
    LET strategyTrdMatchId == ReadBytes(transactionCategory.rest, 4) IN IF ~strategyTrdMatchId.ok THEN Fail ELSE
    LET secondaryOrderId == ReadBytes(strategyTrdMatchId.rest, 4) IN IF ~secondaryOrderId.ok THEN Fail ELSE
    LET entryDate == ReadBytes(secondaryOrderId.rest, 4) IN IF ~entryDate.ok THEN Fail ELSE
    LET priority == ReadBytes(entryDate.rest, 4) IN IF ~priority.ok THEN Fail ELSE
    LET price == ReadBytes(priority.rest, 8) IN IF ~price.ok THEN Fail ELSE
    LET displayQty == ReadBytes(price.rest, 4) IN IF ~displayQty.ok THEN Fail ELSE
    LET orderId == ReadBytes(displayQty.rest, 4) IN IF ~orderId.ok THEN Fail ELSE
    LET secondaryExecId == ReadBytes(orderId.rest, 4) IN IF ~secondaryExecId.ok THEN Fail ELSE
    LET orderQty == ReadBytes(secondaryExecId.rest, 4) IN IF ~orderQty.ok THEN Fail ELSE
    LET ordStatus == ReadBytes(orderQty.rest, 1) IN IF ~ordStatus.ok THEN Fail ELSE
    LET ccpCode == ReadBytes(ordStatus.rest, 1) IN IF ~ccpCode.ok THEN Fail ELSE
    LET aggressorIndicator == ReadBytes(ccpCode.rest, 1) IN IF ~aggressorIndicator.ok THEN Fail ELSE
    LET requestId == ReadBytes(aggressorIndicator.rest, 4) IN IF ~requestId.ok THEN Fail ELSE
    LET clientDataId == ReadBytes(requestId.rest, 2) IN IF ~clientDataId.ok THEN Fail ELSE
    LET secondaryOrderId2 == ReadBytes(clientDataId.rest, 4) IN IF ~secondaryOrderId2.ok THEN Fail ELSE
    LET entryDate2 == ReadBytes(secondaryOrderId2.rest, 4) IN IF ~entryDate2.ok THEN Fail ELSE
    LET priority2 == ReadBytes(entryDate2.rest, 4) IN IF ~priority2.ok THEN Fail ELSE
    LET price2 == ReadBytes(priority2.rest, 8) IN IF ~price2.ok THEN Fail ELSE
    LET displayQty2 == ReadBytes(price2.rest, 4) IN IF ~displayQty2.ok THEN Fail ELSE
    LET retailClFlag2 == ReadBytes(displayQty2.rest, 1) IN IF ~retailClFlag2.ok THEN Fail ELSE
    Ok([ sequenceNumber         |-> sequenceNumber.value,
         securityCode           |-> securityCode.value,
         transactionDateAndTime |-> transactionDateAndTime.value,
         marketSegmentId        |-> marketSegmentId.value,
         tradingSessionId       |-> tradingSessionId.value,
         trdMatchId             |-> trdMatchId.value,
         tradeType              |-> tradeType.value,
         lastPx                 |-> lastPx.value,
         lastQty                |-> lastQty.value,
         grossTradeAmt          |-> grossTradeAmt.value,
         designation            |-> designation.value,
         marketMechanism        |-> marketMechanism.value,
         algoFlag               |-> algoFlag.value,
         transactionCategory    |-> transactionCategory.value,
         strategyTrdMatchId     |-> strategyTrdMatchId.value,
         secondaryOrderId       |-> secondaryOrderId.value,
         entryDate              |-> entryDate.value,
         priority               |-> priority.value,
         price                  |-> price.value,
         displayQty             |-> displayQty.value,
         orderId                |-> orderId.value,
         secondaryExecId        |-> secondaryExecId.value,
         orderQty               |-> orderQty.value,
         ordStatus              |-> ordStatus.value,
         ccpCode                |-> ccpCode.value,
         aggressorIndicator     |-> aggressorIndicator.value,
         requestId              |-> requestId.value,
         clientDataId           |-> clientDataId.value,
         secondaryOrderId2      |-> secondaryOrderId2.value,
         entryDate2             |-> entryDate2.value,
         priority2              |-> priority2.value,
         price2                 |-> price2.value,
         displayQty2            |-> displayQty2.value,
         retailClFlag2          |-> retailClFlag2.value ], retailClFlag2.rest)

ZeroExecutionPrivateInformation1LegBuyMarketOrderMessage ==
    [ sequenceNumber         |-> [i \in 1 .. 4 |-> 0],
      securityCode           |-> [i \in 1 .. 4 |-> 0],
      transactionDateAndTime |-> [i \in 1 .. 8 |-> 0],
      marketSegmentId        |-> [i \in 1 .. 4 |-> 0],
      tradingSessionId       |-> [i \in 1 .. 1 |-> 0],
      trdMatchId             |-> [i \in 1 .. 4 |-> 0],
      tradeType              |-> [i \in 1 .. 1 |-> 0],
      lastPx                 |-> [i \in 1 .. 8 |-> 0],
      lastQty                |-> [i \in 1 .. 4 |-> 0],
      grossTradeAmt          |-> [i \in 1 .. 8 |-> 0],
      designation            |-> [i \in 1 .. 1 |-> 0],
      marketMechanism        |-> [i \in 1 .. 1 |-> 0],
      algoFlag               |-> [i \in 1 .. 1 |-> 0],
      transactionCategory    |-> [i \in 1 .. 1 |-> 0],
      strategyTrdMatchId     |-> [i \in 1 .. 4 |-> 0],
      secondaryOrderId       |-> [i \in 1 .. 4 |-> 0],
      entryDate              |-> [i \in 1 .. 4 |-> 0],
      priority               |-> [i \in 1 .. 4 |-> 0],
      price                  |-> [i \in 1 .. 8 |-> 0],
      displayQty             |-> [i \in 1 .. 4 |-> 0],
      orderId                |-> [i \in 1 .. 4 |-> 0],
      secondaryExecId        |-> [i \in 1 .. 4 |-> 0],
      orderQty               |-> [i \in 1 .. 4 |-> 0],
      ordStatus              |-> [i \in 1 .. 1 |-> 0],
      ccpCode                |-> [i \in 1 .. 1 |-> 0],
      aggressorIndicator     |-> [i \in 1 .. 1 |-> 0],
      requestId              |-> [i \in 1 .. 4 |-> 0],
      clientDataId           |-> [i \in 1 .. 2 |-> 0],
      secondaryOrderId2      |-> [i \in 1 .. 4 |-> 0],
      entryDate2             |-> [i \in 1 .. 4 |-> 0],
      priority2              |-> [i \in 1 .. 4 |-> 0],
      price2                 |-> [i \in 1 .. 8 |-> 0],
      displayQty2            |-> [i \in 1 .. 4 |-> 0],
      retailClFlag2          |-> [i \in 1 .. 1 |-> 0] ]

(* Execution Private Information 1 Leg Buy Market Order Message at zero, then each field in turn at the values it is checked at *)
CheckedExecutionPrivateInformation1LegBuyMarketOrderMessage ==
    { ZeroExecutionPrivateInformation1LegBuyMarketOrderMessage }
        \cup { [ZeroExecutionPrivateInformation1LegBuyMarketOrderMessage EXCEPT !.sequenceNumber = one] : one \in Sample(4) }
        \cup { [ZeroExecutionPrivateInformation1LegBuyMarketOrderMessage EXCEPT !.securityCode = one] : one \in Sample(4) }
        \cup { [ZeroExecutionPrivateInformation1LegBuyMarketOrderMessage EXCEPT !.transactionDateAndTime = one] : one \in Sample(8) }
        \cup { [ZeroExecutionPrivateInformation1LegBuyMarketOrderMessage EXCEPT !.marketSegmentId = one] : one \in Sample(4) }
        \cup { [ZeroExecutionPrivateInformation1LegBuyMarketOrderMessage EXCEPT !.tradingSessionId = one] : one \in Sample(1) }
        \cup { [ZeroExecutionPrivateInformation1LegBuyMarketOrderMessage EXCEPT !.trdMatchId = one] : one \in Sample(4) }
        \cup { [ZeroExecutionPrivateInformation1LegBuyMarketOrderMessage EXCEPT !.tradeType = one] : one \in Sample(1) }
        \cup { [ZeroExecutionPrivateInformation1LegBuyMarketOrderMessage EXCEPT !.lastPx = one] : one \in Sample(8) }
        \cup { [ZeroExecutionPrivateInformation1LegBuyMarketOrderMessage EXCEPT !.lastQty = one] : one \in Sample(4) }
        \cup { [ZeroExecutionPrivateInformation1LegBuyMarketOrderMessage EXCEPT !.grossTradeAmt = one] : one \in Sample(8) }
        \cup { [ZeroExecutionPrivateInformation1LegBuyMarketOrderMessage EXCEPT !.designation = one] : one \in Sample(1) }
        \cup { [ZeroExecutionPrivateInformation1LegBuyMarketOrderMessage EXCEPT !.marketMechanism = one] : one \in Sample(1) }
        \cup { [ZeroExecutionPrivateInformation1LegBuyMarketOrderMessage EXCEPT !.algoFlag = one] : one \in Sample(1) }
        \cup { [ZeroExecutionPrivateInformation1LegBuyMarketOrderMessage EXCEPT !.transactionCategory = one] : one \in Sample(1) }
        \cup { [ZeroExecutionPrivateInformation1LegBuyMarketOrderMessage EXCEPT !.strategyTrdMatchId = one] : one \in Sample(4) }
        \cup { [ZeroExecutionPrivateInformation1LegBuyMarketOrderMessage EXCEPT !.secondaryOrderId = one] : one \in Sample(4) }
        \cup { [ZeroExecutionPrivateInformation1LegBuyMarketOrderMessage EXCEPT !.entryDate = one] : one \in Sample(4) }
        \cup { [ZeroExecutionPrivateInformation1LegBuyMarketOrderMessage EXCEPT !.priority = one] : one \in Sample(4) }
        \cup { [ZeroExecutionPrivateInformation1LegBuyMarketOrderMessage EXCEPT !.price = one] : one \in Sample(8) }
        \cup { [ZeroExecutionPrivateInformation1LegBuyMarketOrderMessage EXCEPT !.displayQty = one] : one \in Sample(4) }
        \cup { [ZeroExecutionPrivateInformation1LegBuyMarketOrderMessage EXCEPT !.orderId = one] : one \in Sample(4) }
        \cup { [ZeroExecutionPrivateInformation1LegBuyMarketOrderMessage EXCEPT !.secondaryExecId = one] : one \in Sample(4) }
        \cup { [ZeroExecutionPrivateInformation1LegBuyMarketOrderMessage EXCEPT !.orderQty = one] : one \in Sample(4) }
        \cup { [ZeroExecutionPrivateInformation1LegBuyMarketOrderMessage EXCEPT !.ordStatus = one] : one \in Sample(1) }
        \cup { [ZeroExecutionPrivateInformation1LegBuyMarketOrderMessage EXCEPT !.ccpCode = one] : one \in Sample(1) }
        \cup { [ZeroExecutionPrivateInformation1LegBuyMarketOrderMessage EXCEPT !.aggressorIndicator = one] : one \in Sample(1) }
        \cup { [ZeroExecutionPrivateInformation1LegBuyMarketOrderMessage EXCEPT !.requestId = one] : one \in Sample(4) }
        \cup { [ZeroExecutionPrivateInformation1LegBuyMarketOrderMessage EXCEPT !.clientDataId = one] : one \in Sample(2) }
        \cup { [ZeroExecutionPrivateInformation1LegBuyMarketOrderMessage EXCEPT !.secondaryOrderId2 = one] : one \in Sample(4) }
        \cup { [ZeroExecutionPrivateInformation1LegBuyMarketOrderMessage EXCEPT !.entryDate2 = one] : one \in Sample(4) }
        \cup { [ZeroExecutionPrivateInformation1LegBuyMarketOrderMessage EXCEPT !.priority2 = one] : one \in Sample(4) }
        \cup { [ZeroExecutionPrivateInformation1LegBuyMarketOrderMessage EXCEPT !.price2 = one] : one \in Sample(8) }
        \cup { [ZeroExecutionPrivateInformation1LegBuyMarketOrderMessage EXCEPT !.displayQty2 = one] : one \in Sample(4) }
        \cup { [ZeroExecutionPrivateInformation1LegBuyMarketOrderMessage EXCEPT !.retailClFlag2 = one] : one \in Sample(1) }

(***************************************************************************)
(* Execution Private Information 1 Leg Sell Market Order Message: 124      *)
(* bytes                                                                   *)
(***************************************************************************)

ExecutionPrivateInformation1LegSellMarketOrderMessage ==
    [ sequenceNumber         : Sample(4),
      securityCode           : Sample(4),
      transactionDateAndTime : Sample(8),
      marketSegmentId        : Sample(4),
      tradingSessionId       : Sample(1),
      trdMatchId             : Sample(4),
      tradeType              : Sample(1),
      lastPx                 : Sample(8),
      lastQty                : Sample(4),
      grossTradeAmt          : Sample(8),
      designation            : Sample(1),
      marketMechanism        : Sample(1),
      algoFlag               : Sample(1),
      transactionCategory    : Sample(1),
      strategyTrdMatchId     : Sample(4),
      secondaryOrderId       : Sample(4),
      entryDate              : Sample(4),
      priority               : Sample(4),
      price                  : Sample(8),
      displayQty             : Sample(4),
      retailClFlag           : Sample(1),
      secondaryOrderId2      : Sample(4),
      entryDate2             : Sample(4),
      priority2              : Sample(4),
      price2                 : Sample(8),
      displayQty2            : Sample(4),
      orderId2               : Sample(4),
      secondaryExecId2       : Sample(4),
      orderQty2              : Sample(4),
      ordStatus2             : Sample(1),
      ccpCode2               : Sample(1),
      aggressorIndicator2    : Sample(1),
      requestId2             : Sample(4),
      clientDataId2          : Sample(2) ]

EncodeExecutionPrivateInformation1LegSellMarketOrderMessage(message) ==
    message.sequenceNumber
        \o message.securityCode
        \o message.transactionDateAndTime
        \o message.marketSegmentId
        \o message.tradingSessionId
        \o message.trdMatchId
        \o message.tradeType
        \o message.lastPx
        \o message.lastQty
        \o message.grossTradeAmt
        \o message.designation
        \o message.marketMechanism
        \o message.algoFlag
        \o message.transactionCategory
        \o message.strategyTrdMatchId
        \o message.secondaryOrderId
        \o message.entryDate
        \o message.priority
        \o message.price
        \o message.displayQty
        \o message.retailClFlag
        \o message.secondaryOrderId2
        \o message.entryDate2
        \o message.priority2
        \o message.price2
        \o message.displayQty2
        \o message.orderId2
        \o message.secondaryExecId2
        \o message.orderQty2
        \o message.ordStatus2
        \o message.ccpCode2
        \o message.aggressorIndicator2
        \o message.requestId2
        \o message.clientDataId2

DecodeExecutionPrivateInformation1LegSellMarketOrderMessage(bytes) ==
    LET sequenceNumber == ReadBytes(bytes, 4) IN IF ~sequenceNumber.ok THEN Fail ELSE
    LET securityCode == ReadBytes(sequenceNumber.rest, 4) IN IF ~securityCode.ok THEN Fail ELSE
    LET transactionDateAndTime == ReadBytes(securityCode.rest, 8) IN IF ~transactionDateAndTime.ok THEN Fail ELSE
    LET marketSegmentId == ReadBytes(transactionDateAndTime.rest, 4) IN IF ~marketSegmentId.ok THEN Fail ELSE
    LET tradingSessionId == ReadBytes(marketSegmentId.rest, 1) IN IF ~tradingSessionId.ok THEN Fail ELSE
    LET trdMatchId == ReadBytes(tradingSessionId.rest, 4) IN IF ~trdMatchId.ok THEN Fail ELSE
    LET tradeType == ReadBytes(trdMatchId.rest, 1) IN IF ~tradeType.ok THEN Fail ELSE
    LET lastPx == ReadBytes(tradeType.rest, 8) IN IF ~lastPx.ok THEN Fail ELSE
    LET lastQty == ReadBytes(lastPx.rest, 4) IN IF ~lastQty.ok THEN Fail ELSE
    LET grossTradeAmt == ReadBytes(lastQty.rest, 8) IN IF ~grossTradeAmt.ok THEN Fail ELSE
    LET designation == ReadBytes(grossTradeAmt.rest, 1) IN IF ~designation.ok THEN Fail ELSE
    LET marketMechanism == ReadBytes(designation.rest, 1) IN IF ~marketMechanism.ok THEN Fail ELSE
    LET algoFlag == ReadBytes(marketMechanism.rest, 1) IN IF ~algoFlag.ok THEN Fail ELSE
    LET transactionCategory == ReadBytes(algoFlag.rest, 1) IN IF ~transactionCategory.ok THEN Fail ELSE
    LET strategyTrdMatchId == ReadBytes(transactionCategory.rest, 4) IN IF ~strategyTrdMatchId.ok THEN Fail ELSE
    LET secondaryOrderId == ReadBytes(strategyTrdMatchId.rest, 4) IN IF ~secondaryOrderId.ok THEN Fail ELSE
    LET entryDate == ReadBytes(secondaryOrderId.rest, 4) IN IF ~entryDate.ok THEN Fail ELSE
    LET priority == ReadBytes(entryDate.rest, 4) IN IF ~priority.ok THEN Fail ELSE
    LET price == ReadBytes(priority.rest, 8) IN IF ~price.ok THEN Fail ELSE
    LET displayQty == ReadBytes(price.rest, 4) IN IF ~displayQty.ok THEN Fail ELSE
    LET retailClFlag == ReadBytes(displayQty.rest, 1) IN IF ~retailClFlag.ok THEN Fail ELSE
    LET secondaryOrderId2 == ReadBytes(retailClFlag.rest, 4) IN IF ~secondaryOrderId2.ok THEN Fail ELSE
    LET entryDate2 == ReadBytes(secondaryOrderId2.rest, 4) IN IF ~entryDate2.ok THEN Fail ELSE
    LET priority2 == ReadBytes(entryDate2.rest, 4) IN IF ~priority2.ok THEN Fail ELSE
    LET price2 == ReadBytes(priority2.rest, 8) IN IF ~price2.ok THEN Fail ELSE
    LET displayQty2 == ReadBytes(price2.rest, 4) IN IF ~displayQty2.ok THEN Fail ELSE
    LET orderId2 == ReadBytes(displayQty2.rest, 4) IN IF ~orderId2.ok THEN Fail ELSE
    LET secondaryExecId2 == ReadBytes(orderId2.rest, 4) IN IF ~secondaryExecId2.ok THEN Fail ELSE
    LET orderQty2 == ReadBytes(secondaryExecId2.rest, 4) IN IF ~orderQty2.ok THEN Fail ELSE
    LET ordStatus2 == ReadBytes(orderQty2.rest, 1) IN IF ~ordStatus2.ok THEN Fail ELSE
    LET ccpCode2 == ReadBytes(ordStatus2.rest, 1) IN IF ~ccpCode2.ok THEN Fail ELSE
    LET aggressorIndicator2 == ReadBytes(ccpCode2.rest, 1) IN IF ~aggressorIndicator2.ok THEN Fail ELSE
    LET requestId2 == ReadBytes(aggressorIndicator2.rest, 4) IN IF ~requestId2.ok THEN Fail ELSE
    LET clientDataId2 == ReadBytes(requestId2.rest, 2) IN IF ~clientDataId2.ok THEN Fail ELSE
    Ok([ sequenceNumber         |-> sequenceNumber.value,
         securityCode           |-> securityCode.value,
         transactionDateAndTime |-> transactionDateAndTime.value,
         marketSegmentId        |-> marketSegmentId.value,
         tradingSessionId       |-> tradingSessionId.value,
         trdMatchId             |-> trdMatchId.value,
         tradeType              |-> tradeType.value,
         lastPx                 |-> lastPx.value,
         lastQty                |-> lastQty.value,
         grossTradeAmt          |-> grossTradeAmt.value,
         designation            |-> designation.value,
         marketMechanism        |-> marketMechanism.value,
         algoFlag               |-> algoFlag.value,
         transactionCategory    |-> transactionCategory.value,
         strategyTrdMatchId     |-> strategyTrdMatchId.value,
         secondaryOrderId       |-> secondaryOrderId.value,
         entryDate              |-> entryDate.value,
         priority               |-> priority.value,
         price                  |-> price.value,
         displayQty             |-> displayQty.value,
         retailClFlag           |-> retailClFlag.value,
         secondaryOrderId2      |-> secondaryOrderId2.value,
         entryDate2             |-> entryDate2.value,
         priority2              |-> priority2.value,
         price2                 |-> price2.value,
         displayQty2            |-> displayQty2.value,
         orderId2               |-> orderId2.value,
         secondaryExecId2       |-> secondaryExecId2.value,
         orderQty2              |-> orderQty2.value,
         ordStatus2             |-> ordStatus2.value,
         ccpCode2               |-> ccpCode2.value,
         aggressorIndicator2    |-> aggressorIndicator2.value,
         requestId2             |-> requestId2.value,
         clientDataId2          |-> clientDataId2.value ], clientDataId2.rest)

ZeroExecutionPrivateInformation1LegSellMarketOrderMessage ==
    [ sequenceNumber         |-> [i \in 1 .. 4 |-> 0],
      securityCode           |-> [i \in 1 .. 4 |-> 0],
      transactionDateAndTime |-> [i \in 1 .. 8 |-> 0],
      marketSegmentId        |-> [i \in 1 .. 4 |-> 0],
      tradingSessionId       |-> [i \in 1 .. 1 |-> 0],
      trdMatchId             |-> [i \in 1 .. 4 |-> 0],
      tradeType              |-> [i \in 1 .. 1 |-> 0],
      lastPx                 |-> [i \in 1 .. 8 |-> 0],
      lastQty                |-> [i \in 1 .. 4 |-> 0],
      grossTradeAmt          |-> [i \in 1 .. 8 |-> 0],
      designation            |-> [i \in 1 .. 1 |-> 0],
      marketMechanism        |-> [i \in 1 .. 1 |-> 0],
      algoFlag               |-> [i \in 1 .. 1 |-> 0],
      transactionCategory    |-> [i \in 1 .. 1 |-> 0],
      strategyTrdMatchId     |-> [i \in 1 .. 4 |-> 0],
      secondaryOrderId       |-> [i \in 1 .. 4 |-> 0],
      entryDate              |-> [i \in 1 .. 4 |-> 0],
      priority               |-> [i \in 1 .. 4 |-> 0],
      price                  |-> [i \in 1 .. 8 |-> 0],
      displayQty             |-> [i \in 1 .. 4 |-> 0],
      retailClFlag           |-> [i \in 1 .. 1 |-> 0],
      secondaryOrderId2      |-> [i \in 1 .. 4 |-> 0],
      entryDate2             |-> [i \in 1 .. 4 |-> 0],
      priority2              |-> [i \in 1 .. 4 |-> 0],
      price2                 |-> [i \in 1 .. 8 |-> 0],
      displayQty2            |-> [i \in 1 .. 4 |-> 0],
      orderId2               |-> [i \in 1 .. 4 |-> 0],
      secondaryExecId2       |-> [i \in 1 .. 4 |-> 0],
      orderQty2              |-> [i \in 1 .. 4 |-> 0],
      ordStatus2             |-> [i \in 1 .. 1 |-> 0],
      ccpCode2               |-> [i \in 1 .. 1 |-> 0],
      aggressorIndicator2    |-> [i \in 1 .. 1 |-> 0],
      requestId2             |-> [i \in 1 .. 4 |-> 0],
      clientDataId2          |-> [i \in 1 .. 2 |-> 0] ]

(* Execution Private Information 1 Leg Sell Market Order Message at zero, then each field in turn at the values it is checked at *)
CheckedExecutionPrivateInformation1LegSellMarketOrderMessage ==
    { ZeroExecutionPrivateInformation1LegSellMarketOrderMessage }
        \cup { [ZeroExecutionPrivateInformation1LegSellMarketOrderMessage EXCEPT !.sequenceNumber = one] : one \in Sample(4) }
        \cup { [ZeroExecutionPrivateInformation1LegSellMarketOrderMessage EXCEPT !.securityCode = one] : one \in Sample(4) }
        \cup { [ZeroExecutionPrivateInformation1LegSellMarketOrderMessage EXCEPT !.transactionDateAndTime = one] : one \in Sample(8) }
        \cup { [ZeroExecutionPrivateInformation1LegSellMarketOrderMessage EXCEPT !.marketSegmentId = one] : one \in Sample(4) }
        \cup { [ZeroExecutionPrivateInformation1LegSellMarketOrderMessage EXCEPT !.tradingSessionId = one] : one \in Sample(1) }
        \cup { [ZeroExecutionPrivateInformation1LegSellMarketOrderMessage EXCEPT !.trdMatchId = one] : one \in Sample(4) }
        \cup { [ZeroExecutionPrivateInformation1LegSellMarketOrderMessage EXCEPT !.tradeType = one] : one \in Sample(1) }
        \cup { [ZeroExecutionPrivateInformation1LegSellMarketOrderMessage EXCEPT !.lastPx = one] : one \in Sample(8) }
        \cup { [ZeroExecutionPrivateInformation1LegSellMarketOrderMessage EXCEPT !.lastQty = one] : one \in Sample(4) }
        \cup { [ZeroExecutionPrivateInformation1LegSellMarketOrderMessage EXCEPT !.grossTradeAmt = one] : one \in Sample(8) }
        \cup { [ZeroExecutionPrivateInformation1LegSellMarketOrderMessage EXCEPT !.designation = one] : one \in Sample(1) }
        \cup { [ZeroExecutionPrivateInformation1LegSellMarketOrderMessage EXCEPT !.marketMechanism = one] : one \in Sample(1) }
        \cup { [ZeroExecutionPrivateInformation1LegSellMarketOrderMessage EXCEPT !.algoFlag = one] : one \in Sample(1) }
        \cup { [ZeroExecutionPrivateInformation1LegSellMarketOrderMessage EXCEPT !.transactionCategory = one] : one \in Sample(1) }
        \cup { [ZeroExecutionPrivateInformation1LegSellMarketOrderMessage EXCEPT !.strategyTrdMatchId = one] : one \in Sample(4) }
        \cup { [ZeroExecutionPrivateInformation1LegSellMarketOrderMessage EXCEPT !.secondaryOrderId = one] : one \in Sample(4) }
        \cup { [ZeroExecutionPrivateInformation1LegSellMarketOrderMessage EXCEPT !.entryDate = one] : one \in Sample(4) }
        \cup { [ZeroExecutionPrivateInformation1LegSellMarketOrderMessage EXCEPT !.priority = one] : one \in Sample(4) }
        \cup { [ZeroExecutionPrivateInformation1LegSellMarketOrderMessage EXCEPT !.price = one] : one \in Sample(8) }
        \cup { [ZeroExecutionPrivateInformation1LegSellMarketOrderMessage EXCEPT !.displayQty = one] : one \in Sample(4) }
        \cup { [ZeroExecutionPrivateInformation1LegSellMarketOrderMessage EXCEPT !.retailClFlag = one] : one \in Sample(1) }
        \cup { [ZeroExecutionPrivateInformation1LegSellMarketOrderMessage EXCEPT !.secondaryOrderId2 = one] : one \in Sample(4) }
        \cup { [ZeroExecutionPrivateInformation1LegSellMarketOrderMessage EXCEPT !.entryDate2 = one] : one \in Sample(4) }
        \cup { [ZeroExecutionPrivateInformation1LegSellMarketOrderMessage EXCEPT !.priority2 = one] : one \in Sample(4) }
        \cup { [ZeroExecutionPrivateInformation1LegSellMarketOrderMessage EXCEPT !.price2 = one] : one \in Sample(8) }
        \cup { [ZeroExecutionPrivateInformation1LegSellMarketOrderMessage EXCEPT !.displayQty2 = one] : one \in Sample(4) }
        \cup { [ZeroExecutionPrivateInformation1LegSellMarketOrderMessage EXCEPT !.orderId2 = one] : one \in Sample(4) }
        \cup { [ZeroExecutionPrivateInformation1LegSellMarketOrderMessage EXCEPT !.secondaryExecId2 = one] : one \in Sample(4) }
        \cup { [ZeroExecutionPrivateInformation1LegSellMarketOrderMessage EXCEPT !.orderQty2 = one] : one \in Sample(4) }
        \cup { [ZeroExecutionPrivateInformation1LegSellMarketOrderMessage EXCEPT !.ordStatus2 = one] : one \in Sample(1) }
        \cup { [ZeroExecutionPrivateInformation1LegSellMarketOrderMessage EXCEPT !.ccpCode2 = one] : one \in Sample(1) }
        \cup { [ZeroExecutionPrivateInformation1LegSellMarketOrderMessage EXCEPT !.aggressorIndicator2 = one] : one \in Sample(1) }
        \cup { [ZeroExecutionPrivateInformation1LegSellMarketOrderMessage EXCEPT !.requestId2 = one] : one \in Sample(4) }
        \cup { [ZeroExecutionPrivateInformation1LegSellMarketOrderMessage EXCEPT !.clientDataId2 = one] : one \in Sample(2) }

(***************************************************************************)
(* Payload, selected by Message Type                                       *)
(***************************************************************************)

LogonResponseMessageCode == 8  \* 0x08
LogoutResponseMessageCode == 11  \* 0x0b
HeartbeatMessageCode == 48  \* 0x30
NetworkStatusMessageCode == 10  \* 0x0a
LogonMessageCode == 65  \* 0x41
LogoutMessageCode == 53  \* 0x35
RejectMessageCode == 13  \* 0x0d
TradingSessionStatusMessageCode == 104  \* 0x68
NewsMessageCode == 66  \* 0x42
SecurityListCancellationReportMessageCode == 120  \* 0x78
StatisticsMessageCode == 132  \* 0x84
SecurityListMessageCode == 121  \* 0x79
SecurityListUpdateReportMessageCode == 128  \* 0x80
SecurityStatusMessageCode == 102  \* 0x66
FamilyStatusMessageCode == 137  \* 0x89
OrderBookClearMessageCode == 129  \* 0x81
OrderMarketPreTransparencyInformationMessageCode == 3  \* 0x03
QuoteMarketPreTransparencyInformationMessageCode == 7  \* 0x07
OrderCancellationMarketMemberMessageCode == 1  \* 0x01
QuoteCancellationMarketMemberMessageCode == 5  \* 0x05
TradeMarketPostTransparencyInformationTopOfBookMessageCode == 16  \* 0x10
TradeTradeAmendmentOrCancellationMessageCode == 24  \* 0x18
TradeMarketPostTransparencyInformationFullDepthMessageCode == 17  \* 0x11
IndicationOfInterestMessageCode == 54  \* 0x36
RfqMarketPreTransparencyInformationMessageCode == 133  \* 0x85
TopOfBookMessageCode == 130  \* 0x82
OrderAndQuoteClientDataMessageCode == 111  \* 0x6f
DeltaProtectionParametersMessageCode == 134  \* 0x86
SimpleNewOrderMessageCode == 68  \* 0x44
SimpleNewOrderWithClientDataMessageCode == 69  \* 0x45
SimpleOrderModificationMessageCode == 71  \* 0x47
SimpleOrderModificationWithClientDataMessageCode == 72  \* 0x48
OrderCancellationRequestMessageCode == 70  \* 0x46
NewQuoteMessageCode == 83  \* 0x53
QuoteModificationRequestMessageCode == 97  \* 0x61
QuoteCancellationRequestMessageCode == 90  \* 0x5a
MassOrderquoteCancellationMessageCode == 113  \* 0x71
OrderAndQuoteClientDataParametersAckNackMessageCode == 135  \* 0x87
DeltaProtectionParametersAckNackMessageCode == 136  \* 0x88
SimpleOrderStatusMessageCode == 2  \* 0x02
QuoteStatusMessageCode == 6  \* 0x06
OrderCancelRejectMessageCode == 57  \* 0x39
MassOrderquoteCancellationCompletionMessageCode == 114  \* 0x72
MassOrderquoteCancellationRejectMessageCode == 115  \* 0x73
BusinessMessageRejectMessageCode == 106  \* 0x6a
ExecutionPrivateInformation2LegsMessageCode == 23  \* 0x17
TradeTradeAmendmentOrCancellation1LegBuyPrivateInformationMessageCode == 26  \* 0x1a
TradeTradeAmendmentOrCancellation1LegSellPrivateInformationMessageCode == 28  \* 0x1c
TradeTradeAmendmentOrCancellation2LegsPrivateInformationMessageCode == 30  \* 0x1e
ExecutionPrivateInformation1LegBuyMarketOrderMessageCode == 19  \* 0x13
ExecutionPrivateInformation1LegSellMarketOrderMessageCode == 21  \* 0x15

Payload ==
    [ tag : {LogonResponseMessageCode}, body : LogonResponseMessage ]
        \cup [ tag : {LogoutResponseMessageCode}, body : LogoutResponseMessage ]
        \cup [ tag : {HeartbeatMessageCode}, body : HeartbeatMessage ]
        \cup [ tag : {NetworkStatusMessageCode}, body : NetworkStatusMessage ]
        \cup [ tag : {LogonMessageCode}, body : LogonMessage ]
        \cup [ tag : {LogoutMessageCode}, body : {[empty |-> 0]} ]
        \cup [ tag : {RejectMessageCode}, body : RejectMessage ]
        \cup [ tag : {TradingSessionStatusMessageCode}, body : TradingSessionStatusMessage ]
        \cup [ tag : {NewsMessageCode}, body : NewsMessage ]
        \cup [ tag : {SecurityListCancellationReportMessageCode}, body : SecurityListCancellationReportMessage ]
        \cup [ tag : {StatisticsMessageCode}, body : StatisticsMessage ]
        \cup [ tag : {SecurityListMessageCode}, body : SecurityListMessage ]
        \cup [ tag : {SecurityListUpdateReportMessageCode}, body : SecurityListUpdateReportMessage ]
        \cup [ tag : {SecurityStatusMessageCode}, body : SecurityStatusMessage ]
        \cup [ tag : {FamilyStatusMessageCode}, body : FamilyStatusMessage ]
        \cup [ tag : {OrderBookClearMessageCode}, body : OrderBookClearMessage ]
        \cup [ tag : {OrderMarketPreTransparencyInformationMessageCode}, body : OrderMarketPreTransparencyInformationMessage ]
        \cup [ tag : {QuoteMarketPreTransparencyInformationMessageCode}, body : QuoteMarketPreTransparencyInformationMessage ]
        \cup [ tag : {OrderCancellationMarketMemberMessageCode}, body : OrderCancellationMarketMemberMessage ]
        \cup [ tag : {QuoteCancellationMarketMemberMessageCode}, body : QuoteCancellationMarketMemberMessage ]
        \cup [ tag : {TradeMarketPostTransparencyInformationTopOfBookMessageCode}, body : TradeMarketPostTransparencyInformationTopOfBookMessage ]
        \cup [ tag : {TradeTradeAmendmentOrCancellationMessageCode}, body : TradeTradeAmendmentOrCancellationMessage ]
        \cup [ tag : {TradeMarketPostTransparencyInformationFullDepthMessageCode}, body : TradeMarketPostTransparencyInformationFullDepthMessage ]
        \cup [ tag : {IndicationOfInterestMessageCode}, body : IndicationOfInterestMessage ]
        \cup [ tag : {RfqMarketPreTransparencyInformationMessageCode}, body : RfqMarketPreTransparencyInformationMessage ]
        \cup [ tag : {TopOfBookMessageCode}, body : TopOfBookMessage ]
        \cup [ tag : {OrderAndQuoteClientDataMessageCode}, body : OrderAndQuoteClientDataMessage ]
        \cup [ tag : {DeltaProtectionParametersMessageCode}, body : DeltaProtectionParametersMessage ]
        \cup [ tag : {SimpleNewOrderMessageCode}, body : SimpleNewOrderMessage ]
        \cup [ tag : {SimpleNewOrderWithClientDataMessageCode}, body : SimpleNewOrderWithClientDataMessage ]
        \cup [ tag : {SimpleOrderModificationMessageCode}, body : SimpleOrderModificationMessage ]
        \cup [ tag : {SimpleOrderModificationWithClientDataMessageCode}, body : SimpleOrderModificationWithClientDataMessage ]
        \cup [ tag : {OrderCancellationRequestMessageCode}, body : OrderCancellationRequestMessage ]
        \cup [ tag : {NewQuoteMessageCode}, body : NewQuoteMessage ]
        \cup [ tag : {QuoteModificationRequestMessageCode}, body : QuoteModificationRequestMessage ]
        \cup [ tag : {QuoteCancellationRequestMessageCode}, body : QuoteCancellationRequestMessage ]
        \cup [ tag : {MassOrderquoteCancellationMessageCode}, body : MassOrderquoteCancellationMessage ]
        \cup [ tag : {OrderAndQuoteClientDataParametersAckNackMessageCode}, body : OrderAndQuoteClientDataParametersAckNackMessage ]
        \cup [ tag : {DeltaProtectionParametersAckNackMessageCode}, body : DeltaProtectionParametersAckNackMessage ]
        \cup [ tag : {SimpleOrderStatusMessageCode}, body : SimpleOrderStatusMessage ]
        \cup [ tag : {QuoteStatusMessageCode}, body : QuoteStatusMessage ]
        \cup [ tag : {OrderCancelRejectMessageCode}, body : OrderCancelRejectMessage ]
        \cup [ tag : {MassOrderquoteCancellationCompletionMessageCode}, body : MassOrderquoteCancellationCompletionMessage ]
        \cup [ tag : {MassOrderquoteCancellationRejectMessageCode}, body : MassOrderquoteCancellationRejectMessage ]
        \cup [ tag : {BusinessMessageRejectMessageCode}, body : BusinessMessageRejectMessage ]
        \cup [ tag : {ExecutionPrivateInformation2LegsMessageCode}, body : ExecutionPrivateInformation2LegsMessage ]
        \cup [ tag : {TradeTradeAmendmentOrCancellation1LegBuyPrivateInformationMessageCode}, body : TradeTradeAmendmentOrCancellation1LegBuyPrivateInformationMessage ]
        \cup [ tag : {TradeTradeAmendmentOrCancellation1LegSellPrivateInformationMessageCode}, body : TradeTradeAmendmentOrCancellation1LegSellPrivateInformationMessage ]
        \cup [ tag : {TradeTradeAmendmentOrCancellation2LegsPrivateInformationMessageCode}, body : TradeTradeAmendmentOrCancellation2LegsPrivateInformationMessage ]
        \cup [ tag : {ExecutionPrivateInformation1LegBuyMarketOrderMessageCode}, body : ExecutionPrivateInformation1LegBuyMarketOrderMessage ]
        \cup [ tag : {ExecutionPrivateInformation1LegSellMarketOrderMessageCode}, body : ExecutionPrivateInformation1LegSellMarketOrderMessage ]

EncodePayload(message) ==
    CASE message.tag = LogonResponseMessageCode -> EncodeLogonResponseMessage(message.body)
      [] message.tag = LogoutResponseMessageCode -> EncodeLogoutResponseMessage(message.body)
      [] message.tag = HeartbeatMessageCode -> EncodeHeartbeatMessage(message.body)
      [] message.tag = NetworkStatusMessageCode -> EncodeNetworkStatusMessage(message.body)
      [] message.tag = LogonMessageCode -> EncodeLogonMessage(message.body)
      [] message.tag = LogoutMessageCode -> << >>
      [] message.tag = RejectMessageCode -> EncodeRejectMessage(message.body)
      [] message.tag = TradingSessionStatusMessageCode -> EncodeTradingSessionStatusMessage(message.body)
      [] message.tag = NewsMessageCode -> EncodeNewsMessage(message.body)
      [] message.tag = SecurityListCancellationReportMessageCode -> EncodeSecurityListCancellationReportMessage(message.body)
      [] message.tag = StatisticsMessageCode -> EncodeStatisticsMessage(message.body)
      [] message.tag = SecurityListMessageCode -> EncodeSecurityListMessage(message.body)
      [] message.tag = SecurityListUpdateReportMessageCode -> EncodeSecurityListUpdateReportMessage(message.body)
      [] message.tag = SecurityStatusMessageCode -> EncodeSecurityStatusMessage(message.body)
      [] message.tag = FamilyStatusMessageCode -> EncodeFamilyStatusMessage(message.body)
      [] message.tag = OrderBookClearMessageCode -> EncodeOrderBookClearMessage(message.body)
      [] message.tag = OrderMarketPreTransparencyInformationMessageCode -> EncodeOrderMarketPreTransparencyInformationMessage(message.body)
      [] message.tag = QuoteMarketPreTransparencyInformationMessageCode -> EncodeQuoteMarketPreTransparencyInformationMessage(message.body)
      [] message.tag = OrderCancellationMarketMemberMessageCode -> EncodeOrderCancellationMarketMemberMessage(message.body)
      [] message.tag = QuoteCancellationMarketMemberMessageCode -> EncodeQuoteCancellationMarketMemberMessage(message.body)
      [] message.tag = TradeMarketPostTransparencyInformationTopOfBookMessageCode -> EncodeTradeMarketPostTransparencyInformationTopOfBookMessage(message.body)
      [] message.tag = TradeTradeAmendmentOrCancellationMessageCode -> EncodeTradeTradeAmendmentOrCancellationMessage(message.body)
      [] message.tag = TradeMarketPostTransparencyInformationFullDepthMessageCode -> EncodeTradeMarketPostTransparencyInformationFullDepthMessage(message.body)
      [] message.tag = IndicationOfInterestMessageCode -> EncodeIndicationOfInterestMessage(message.body)
      [] message.tag = RfqMarketPreTransparencyInformationMessageCode -> EncodeRfqMarketPreTransparencyInformationMessage(message.body)
      [] message.tag = TopOfBookMessageCode -> EncodeTopOfBookMessage(message.body)
      [] message.tag = OrderAndQuoteClientDataMessageCode -> EncodeOrderAndQuoteClientDataMessage(message.body)
      [] message.tag = DeltaProtectionParametersMessageCode -> EncodeDeltaProtectionParametersMessage(message.body)
      [] message.tag = SimpleNewOrderMessageCode -> EncodeSimpleNewOrderMessage(message.body)
      [] message.tag = SimpleNewOrderWithClientDataMessageCode -> EncodeSimpleNewOrderWithClientDataMessage(message.body)
      [] message.tag = SimpleOrderModificationMessageCode -> EncodeSimpleOrderModificationMessage(message.body)
      [] message.tag = SimpleOrderModificationWithClientDataMessageCode -> EncodeSimpleOrderModificationWithClientDataMessage(message.body)
      [] message.tag = OrderCancellationRequestMessageCode -> EncodeOrderCancellationRequestMessage(message.body)
      [] message.tag = NewQuoteMessageCode -> EncodeNewQuoteMessage(message.body)
      [] message.tag = QuoteModificationRequestMessageCode -> EncodeQuoteModificationRequestMessage(message.body)
      [] message.tag = QuoteCancellationRequestMessageCode -> EncodeQuoteCancellationRequestMessage(message.body)
      [] message.tag = MassOrderquoteCancellationMessageCode -> EncodeMassOrderquoteCancellationMessage(message.body)
      [] message.tag = OrderAndQuoteClientDataParametersAckNackMessageCode -> EncodeOrderAndQuoteClientDataParametersAckNackMessage(message.body)
      [] message.tag = DeltaProtectionParametersAckNackMessageCode -> EncodeDeltaProtectionParametersAckNackMessage(message.body)
      [] message.tag = SimpleOrderStatusMessageCode -> EncodeSimpleOrderStatusMessage(message.body)
      [] message.tag = QuoteStatusMessageCode -> EncodeQuoteStatusMessage(message.body)
      [] message.tag = OrderCancelRejectMessageCode -> EncodeOrderCancelRejectMessage(message.body)
      [] message.tag = MassOrderquoteCancellationCompletionMessageCode -> EncodeMassOrderquoteCancellationCompletionMessage(message.body)
      [] message.tag = MassOrderquoteCancellationRejectMessageCode -> EncodeMassOrderquoteCancellationRejectMessage(message.body)
      [] message.tag = BusinessMessageRejectMessageCode -> EncodeBusinessMessageRejectMessage(message.body)
      [] message.tag = ExecutionPrivateInformation2LegsMessageCode -> EncodeExecutionPrivateInformation2LegsMessage(message.body)
      [] message.tag = TradeTradeAmendmentOrCancellation1LegBuyPrivateInformationMessageCode -> EncodeTradeTradeAmendmentOrCancellation1LegBuyPrivateInformationMessage(message.body)
      [] message.tag = TradeTradeAmendmentOrCancellation1LegSellPrivateInformationMessageCode -> EncodeTradeTradeAmendmentOrCancellation1LegSellPrivateInformationMessage(message.body)
      [] message.tag = TradeTradeAmendmentOrCancellation2LegsPrivateInformationMessageCode -> EncodeTradeTradeAmendmentOrCancellation2LegsPrivateInformationMessage(message.body)
      [] message.tag = ExecutionPrivateInformation1LegBuyMarketOrderMessageCode -> EncodeExecutionPrivateInformation1LegBuyMarketOrderMessage(message.body)
      [] message.tag = ExecutionPrivateInformation1LegSellMarketOrderMessageCode -> EncodeExecutionPrivateInformation1LegSellMarketOrderMessage(message.body)

DecodePayload(tag, bytes) ==
    LET read ==
            CASE tag = LogonResponseMessageCode -> DecodeLogonResponseMessage(bytes)
              [] tag = LogoutResponseMessageCode -> DecodeLogoutResponseMessage(bytes)
              [] tag = HeartbeatMessageCode -> DecodeHeartbeatMessage(bytes)
              [] tag = NetworkStatusMessageCode -> DecodeNetworkStatusMessage(bytes)
              [] tag = LogonMessageCode -> DecodeLogonMessage(bytes)
              [] tag = LogoutMessageCode -> Ok([empty |-> 0], bytes)
              [] tag = RejectMessageCode -> DecodeRejectMessage(bytes)
              [] tag = TradingSessionStatusMessageCode -> DecodeTradingSessionStatusMessage(bytes)
              [] tag = NewsMessageCode -> DecodeNewsMessage(bytes)
              [] tag = SecurityListCancellationReportMessageCode -> DecodeSecurityListCancellationReportMessage(bytes)
              [] tag = StatisticsMessageCode -> DecodeStatisticsMessage(bytes)
              [] tag = SecurityListMessageCode -> DecodeSecurityListMessage(bytes)
              [] tag = SecurityListUpdateReportMessageCode -> DecodeSecurityListUpdateReportMessage(bytes)
              [] tag = SecurityStatusMessageCode -> DecodeSecurityStatusMessage(bytes)
              [] tag = FamilyStatusMessageCode -> DecodeFamilyStatusMessage(bytes)
              [] tag = OrderBookClearMessageCode -> DecodeOrderBookClearMessage(bytes)
              [] tag = OrderMarketPreTransparencyInformationMessageCode -> DecodeOrderMarketPreTransparencyInformationMessage(bytes)
              [] tag = QuoteMarketPreTransparencyInformationMessageCode -> DecodeQuoteMarketPreTransparencyInformationMessage(bytes)
              [] tag = OrderCancellationMarketMemberMessageCode -> DecodeOrderCancellationMarketMemberMessage(bytes)
              [] tag = QuoteCancellationMarketMemberMessageCode -> DecodeQuoteCancellationMarketMemberMessage(bytes)
              [] tag = TradeMarketPostTransparencyInformationTopOfBookMessageCode -> DecodeTradeMarketPostTransparencyInformationTopOfBookMessage(bytes)
              [] tag = TradeTradeAmendmentOrCancellationMessageCode -> DecodeTradeTradeAmendmentOrCancellationMessage(bytes)
              [] tag = TradeMarketPostTransparencyInformationFullDepthMessageCode -> DecodeTradeMarketPostTransparencyInformationFullDepthMessage(bytes)
              [] tag = IndicationOfInterestMessageCode -> DecodeIndicationOfInterestMessage(bytes)
              [] tag = RfqMarketPreTransparencyInformationMessageCode -> DecodeRfqMarketPreTransparencyInformationMessage(bytes)
              [] tag = TopOfBookMessageCode -> DecodeTopOfBookMessage(bytes)
              [] tag = OrderAndQuoteClientDataMessageCode -> DecodeOrderAndQuoteClientDataMessage(bytes)
              [] tag = DeltaProtectionParametersMessageCode -> DecodeDeltaProtectionParametersMessage(bytes)
              [] tag = SimpleNewOrderMessageCode -> DecodeSimpleNewOrderMessage(bytes)
              [] tag = SimpleNewOrderWithClientDataMessageCode -> DecodeSimpleNewOrderWithClientDataMessage(bytes)
              [] tag = SimpleOrderModificationMessageCode -> DecodeSimpleOrderModificationMessage(bytes)
              [] tag = SimpleOrderModificationWithClientDataMessageCode -> DecodeSimpleOrderModificationWithClientDataMessage(bytes)
              [] tag = OrderCancellationRequestMessageCode -> DecodeOrderCancellationRequestMessage(bytes)
              [] tag = NewQuoteMessageCode -> DecodeNewQuoteMessage(bytes)
              [] tag = QuoteModificationRequestMessageCode -> DecodeQuoteModificationRequestMessage(bytes)
              [] tag = QuoteCancellationRequestMessageCode -> DecodeQuoteCancellationRequestMessage(bytes)
              [] tag = MassOrderquoteCancellationMessageCode -> DecodeMassOrderquoteCancellationMessage(bytes)
              [] tag = OrderAndQuoteClientDataParametersAckNackMessageCode -> DecodeOrderAndQuoteClientDataParametersAckNackMessage(bytes)
              [] tag = DeltaProtectionParametersAckNackMessageCode -> DecodeDeltaProtectionParametersAckNackMessage(bytes)
              [] tag = SimpleOrderStatusMessageCode -> DecodeSimpleOrderStatusMessage(bytes)
              [] tag = QuoteStatusMessageCode -> DecodeQuoteStatusMessage(bytes)
              [] tag = OrderCancelRejectMessageCode -> DecodeOrderCancelRejectMessage(bytes)
              [] tag = MassOrderquoteCancellationCompletionMessageCode -> DecodeMassOrderquoteCancellationCompletionMessage(bytes)
              [] tag = MassOrderquoteCancellationRejectMessageCode -> DecodeMassOrderquoteCancellationRejectMessage(bytes)
              [] tag = BusinessMessageRejectMessageCode -> DecodeBusinessMessageRejectMessage(bytes)
              [] tag = ExecutionPrivateInformation2LegsMessageCode -> DecodeExecutionPrivateInformation2LegsMessage(bytes)
              [] tag = TradeTradeAmendmentOrCancellation1LegBuyPrivateInformationMessageCode -> DecodeTradeTradeAmendmentOrCancellation1LegBuyPrivateInformationMessage(bytes)
              [] tag = TradeTradeAmendmentOrCancellation1LegSellPrivateInformationMessageCode -> DecodeTradeTradeAmendmentOrCancellation1LegSellPrivateInformationMessage(bytes)
              [] tag = TradeTradeAmendmentOrCancellation2LegsPrivateInformationMessageCode -> DecodeTradeTradeAmendmentOrCancellation2LegsPrivateInformationMessage(bytes)
              [] tag = ExecutionPrivateInformation1LegBuyMarketOrderMessageCode -> DecodeExecutionPrivateInformation1LegBuyMarketOrderMessage(bytes)
              [] tag = ExecutionPrivateInformation1LegSellMarketOrderMessageCode -> DecodeExecutionPrivateInformation1LegSellMarketOrderMessage(bytes)
              [] OTHER -> Fail
    IN  IF ~read.ok THEN Fail ELSE Ok([tag |-> tag, body |-> read.value], read.rest)

ZeroPayload == [tag |-> LogonResponseMessageCode, body |-> ZeroLogonResponseMessage]

(* Each Payload in turn, at the values the message it names is checked at *)
CheckedPayload ==
    { [tag |-> LogonResponseMessageCode, body |-> one] : one \in CheckedLogonResponseMessage }
        \cup { [tag |-> LogoutResponseMessageCode, body |-> one] : one \in CheckedLogoutResponseMessage }
        \cup { [tag |-> HeartbeatMessageCode, body |-> one] : one \in CheckedHeartbeatMessage }
        \cup { [tag |-> NetworkStatusMessageCode, body |-> one] : one \in CheckedNetworkStatusMessage }
        \cup { [tag |-> LogonMessageCode, body |-> one] : one \in CheckedLogonMessage }
        \cup { [tag |-> LogoutMessageCode, body |-> [empty |-> 0]] }
        \cup { [tag |-> RejectMessageCode, body |-> one] : one \in CheckedRejectMessage }
        \cup { [tag |-> TradingSessionStatusMessageCode, body |-> one] : one \in CheckedTradingSessionStatusMessage }
        \cup { [tag |-> NewsMessageCode, body |-> one] : one \in CheckedNewsMessage }
        \cup { [tag |-> SecurityListCancellationReportMessageCode, body |-> one] : one \in CheckedSecurityListCancellationReportMessage }
        \cup { [tag |-> StatisticsMessageCode, body |-> one] : one \in CheckedStatisticsMessage }
        \cup { [tag |-> SecurityListMessageCode, body |-> one] : one \in CheckedSecurityListMessage }
        \cup { [tag |-> SecurityListUpdateReportMessageCode, body |-> one] : one \in CheckedSecurityListUpdateReportMessage }
        \cup { [tag |-> SecurityStatusMessageCode, body |-> one] : one \in CheckedSecurityStatusMessage }
        \cup { [tag |-> FamilyStatusMessageCode, body |-> one] : one \in CheckedFamilyStatusMessage }
        \cup { [tag |-> OrderBookClearMessageCode, body |-> one] : one \in CheckedOrderBookClearMessage }
        \cup { [tag |-> OrderMarketPreTransparencyInformationMessageCode, body |-> one] : one \in CheckedOrderMarketPreTransparencyInformationMessage }
        \cup { [tag |-> QuoteMarketPreTransparencyInformationMessageCode, body |-> one] : one \in CheckedQuoteMarketPreTransparencyInformationMessage }
        \cup { [tag |-> OrderCancellationMarketMemberMessageCode, body |-> one] : one \in CheckedOrderCancellationMarketMemberMessage }
        \cup { [tag |-> QuoteCancellationMarketMemberMessageCode, body |-> one] : one \in CheckedQuoteCancellationMarketMemberMessage }
        \cup { [tag |-> TradeMarketPostTransparencyInformationTopOfBookMessageCode, body |-> one] : one \in CheckedTradeMarketPostTransparencyInformationTopOfBookMessage }
        \cup { [tag |-> TradeTradeAmendmentOrCancellationMessageCode, body |-> one] : one \in CheckedTradeTradeAmendmentOrCancellationMessage }
        \cup { [tag |-> TradeMarketPostTransparencyInformationFullDepthMessageCode, body |-> one] : one \in CheckedTradeMarketPostTransparencyInformationFullDepthMessage }
        \cup { [tag |-> IndicationOfInterestMessageCode, body |-> one] : one \in CheckedIndicationOfInterestMessage }
        \cup { [tag |-> RfqMarketPreTransparencyInformationMessageCode, body |-> one] : one \in CheckedRfqMarketPreTransparencyInformationMessage }
        \cup { [tag |-> TopOfBookMessageCode, body |-> one] : one \in CheckedTopOfBookMessage }
        \cup { [tag |-> OrderAndQuoteClientDataMessageCode, body |-> one] : one \in CheckedOrderAndQuoteClientDataMessage }
        \cup { [tag |-> DeltaProtectionParametersMessageCode, body |-> one] : one \in CheckedDeltaProtectionParametersMessage }
        \cup { [tag |-> SimpleNewOrderMessageCode, body |-> one] : one \in CheckedSimpleNewOrderMessage }
        \cup { [tag |-> SimpleNewOrderWithClientDataMessageCode, body |-> one] : one \in CheckedSimpleNewOrderWithClientDataMessage }
        \cup { [tag |-> SimpleOrderModificationMessageCode, body |-> one] : one \in CheckedSimpleOrderModificationMessage }
        \cup { [tag |-> SimpleOrderModificationWithClientDataMessageCode, body |-> one] : one \in CheckedSimpleOrderModificationWithClientDataMessage }
        \cup { [tag |-> OrderCancellationRequestMessageCode, body |-> one] : one \in CheckedOrderCancellationRequestMessage }
        \cup { [tag |-> NewQuoteMessageCode, body |-> one] : one \in CheckedNewQuoteMessage }
        \cup { [tag |-> QuoteModificationRequestMessageCode, body |-> one] : one \in CheckedQuoteModificationRequestMessage }
        \cup { [tag |-> QuoteCancellationRequestMessageCode, body |-> one] : one \in CheckedQuoteCancellationRequestMessage }
        \cup { [tag |-> MassOrderquoteCancellationMessageCode, body |-> one] : one \in CheckedMassOrderquoteCancellationMessage }
        \cup { [tag |-> OrderAndQuoteClientDataParametersAckNackMessageCode, body |-> one] : one \in CheckedOrderAndQuoteClientDataParametersAckNackMessage }
        \cup { [tag |-> DeltaProtectionParametersAckNackMessageCode, body |-> one] : one \in CheckedDeltaProtectionParametersAckNackMessage }
        \cup { [tag |-> SimpleOrderStatusMessageCode, body |-> one] : one \in CheckedSimpleOrderStatusMessage }
        \cup { [tag |-> QuoteStatusMessageCode, body |-> one] : one \in CheckedQuoteStatusMessage }
        \cup { [tag |-> OrderCancelRejectMessageCode, body |-> one] : one \in CheckedOrderCancelRejectMessage }
        \cup { [tag |-> MassOrderquoteCancellationCompletionMessageCode, body |-> one] : one \in CheckedMassOrderquoteCancellationCompletionMessage }
        \cup { [tag |-> MassOrderquoteCancellationRejectMessageCode, body |-> one] : one \in CheckedMassOrderquoteCancellationRejectMessage }
        \cup { [tag |-> BusinessMessageRejectMessageCode, body |-> one] : one \in CheckedBusinessMessageRejectMessage }
        \cup { [tag |-> ExecutionPrivateInformation2LegsMessageCode, body |-> one] : one \in CheckedExecutionPrivateInformation2LegsMessage }
        \cup { [tag |-> TradeTradeAmendmentOrCancellation1LegBuyPrivateInformationMessageCode, body |-> one] : one \in CheckedTradeTradeAmendmentOrCancellation1LegBuyPrivateInformationMessage }
        \cup { [tag |-> TradeTradeAmendmentOrCancellation1LegSellPrivateInformationMessageCode, body |-> one] : one \in CheckedTradeTradeAmendmentOrCancellation1LegSellPrivateInformationMessage }
        \cup { [tag |-> TradeTradeAmendmentOrCancellation2LegsPrivateInformationMessageCode, body |-> one] : one \in CheckedTradeTradeAmendmentOrCancellation2LegsPrivateInformationMessage }
        \cup { [tag |-> ExecutionPrivateInformation1LegBuyMarketOrderMessageCode, body |-> one] : one \in CheckedExecutionPrivateInformation1LegBuyMarketOrderMessage }
        \cup { [tag |-> ExecutionPrivateInformation1LegSellMarketOrderMessageCode, body |-> one] : one \in CheckedExecutionPrivateInformation1LegSellMarketOrderMessage }

(***************************************************************************)
(* Message, framed by Message Size                                         *)
(***************************************************************************)

Message ==
    [ payload : Payload ]

EncodeMessageBody(message) ==
    EncodeUIntBE(message.payload.tag, 1)
        \o EncodePayload(message.payload)

(* Message Size counts the bytes it frames, so it is written from them *)
EncodeMessage(message) ==
    LET body == EncodeMessageBody(message)
    IN  EncodeUIntLE(Len(body) + 2, 2) \o body

DecodeMessageBody(bytes) ==
    LET messageType == ReadUIntBE(bytes, 1) IN IF ~messageType.ok THEN Fail ELSE
    LET payload == DecodePayload(messageType.value, messageType.rest) IN IF ~payload.ok THEN Fail ELSE
    Ok([ payload |-> payload.value ], payload.rest)

DecodeMessage(bytes) ==
    LET length == ReadUIntLE(bytes, 2) IN IF ~length.ok THEN Fail ELSE
    LET size == length.value - 2 IN
    IF size < 0 \/ Len(length.rest) < size THEN Fail ELSE
    LET framed == SubSeq(length.rest, 1, size)
        beyond == SubSeq(length.rest, size + 1, Len(length.rest))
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

(* As many Message as the bytes hold, which is what its payload rule states. *)
(* Each one takes bytes off the reader, so the run ends where the data does. *)
RECURSIVE ReadMessageAll(_)
ReadMessageAll(bytes) ==
    IF bytes = << >>
    THEN Ok(<< >>, << >>)
    ELSE LET one == DecodeMessage(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadMessageAll(one.rest)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Message of each kind, for the lists that carry them *)
OneMessage ==
    { [ZeroMessage EXCEPT !.payload = [tag |-> LogonResponseMessageCode, body |-> ZeroLogonResponseMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> LogoutResponseMessageCode, body |-> ZeroLogoutResponseMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> HeartbeatMessageCode, body |-> ZeroHeartbeatMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> NetworkStatusMessageCode, body |-> ZeroNetworkStatusMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> LogonMessageCode, body |-> ZeroLogonMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> LogoutMessageCode, body |-> [empty |-> 0]]],
      [ZeroMessage EXCEPT !.payload = [tag |-> RejectMessageCode, body |-> ZeroRejectMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> TradingSessionStatusMessageCode, body |-> ZeroTradingSessionStatusMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> NewsMessageCode, body |-> ZeroNewsMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> SecurityListCancellationReportMessageCode, body |-> ZeroSecurityListCancellationReportMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> StatisticsMessageCode, body |-> ZeroStatisticsMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> SecurityListMessageCode, body |-> ZeroSecurityListMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> SecurityListUpdateReportMessageCode, body |-> ZeroSecurityListUpdateReportMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> SecurityStatusMessageCode, body |-> ZeroSecurityStatusMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> FamilyStatusMessageCode, body |-> ZeroFamilyStatusMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> OrderBookClearMessageCode, body |-> ZeroOrderBookClearMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> OrderMarketPreTransparencyInformationMessageCode, body |-> ZeroOrderMarketPreTransparencyInformationMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> QuoteMarketPreTransparencyInformationMessageCode, body |-> ZeroQuoteMarketPreTransparencyInformationMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> OrderCancellationMarketMemberMessageCode, body |-> ZeroOrderCancellationMarketMemberMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> QuoteCancellationMarketMemberMessageCode, body |-> ZeroQuoteCancellationMarketMemberMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> TradeMarketPostTransparencyInformationTopOfBookMessageCode, body |-> ZeroTradeMarketPostTransparencyInformationTopOfBookMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> TradeTradeAmendmentOrCancellationMessageCode, body |-> ZeroTradeTradeAmendmentOrCancellationMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> TradeMarketPostTransparencyInformationFullDepthMessageCode, body |-> ZeroTradeMarketPostTransparencyInformationFullDepthMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> IndicationOfInterestMessageCode, body |-> ZeroIndicationOfInterestMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> RfqMarketPreTransparencyInformationMessageCode, body |-> ZeroRfqMarketPreTransparencyInformationMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> TopOfBookMessageCode, body |-> ZeroTopOfBookMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> OrderAndQuoteClientDataMessageCode, body |-> ZeroOrderAndQuoteClientDataMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> DeltaProtectionParametersMessageCode, body |-> ZeroDeltaProtectionParametersMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> SimpleNewOrderMessageCode, body |-> ZeroSimpleNewOrderMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> SimpleNewOrderWithClientDataMessageCode, body |-> ZeroSimpleNewOrderWithClientDataMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> SimpleOrderModificationMessageCode, body |-> ZeroSimpleOrderModificationMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> SimpleOrderModificationWithClientDataMessageCode, body |-> ZeroSimpleOrderModificationWithClientDataMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> OrderCancellationRequestMessageCode, body |-> ZeroOrderCancellationRequestMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> NewQuoteMessageCode, body |-> ZeroNewQuoteMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> QuoteModificationRequestMessageCode, body |-> ZeroQuoteModificationRequestMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> QuoteCancellationRequestMessageCode, body |-> ZeroQuoteCancellationRequestMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> MassOrderquoteCancellationMessageCode, body |-> ZeroMassOrderquoteCancellationMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> OrderAndQuoteClientDataParametersAckNackMessageCode, body |-> ZeroOrderAndQuoteClientDataParametersAckNackMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> DeltaProtectionParametersAckNackMessageCode, body |-> ZeroDeltaProtectionParametersAckNackMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> SimpleOrderStatusMessageCode, body |-> ZeroSimpleOrderStatusMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> QuoteStatusMessageCode, body |-> ZeroQuoteStatusMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> OrderCancelRejectMessageCode, body |-> ZeroOrderCancelRejectMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> MassOrderquoteCancellationCompletionMessageCode, body |-> ZeroMassOrderquoteCancellationCompletionMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> MassOrderquoteCancellationRejectMessageCode, body |-> ZeroMassOrderquoteCancellationRejectMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> BusinessMessageRejectMessageCode, body |-> ZeroBusinessMessageRejectMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> ExecutionPrivateInformation2LegsMessageCode, body |-> ZeroExecutionPrivateInformation2LegsMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> TradeTradeAmendmentOrCancellation1LegBuyPrivateInformationMessageCode, body |-> ZeroTradeTradeAmendmentOrCancellation1LegBuyPrivateInformationMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> TradeTradeAmendmentOrCancellation1LegSellPrivateInformationMessageCode, body |-> ZeroTradeTradeAmendmentOrCancellation1LegSellPrivateInformationMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> TradeTradeAmendmentOrCancellation2LegsPrivateInformationMessageCode, body |-> ZeroTradeTradeAmendmentOrCancellation2LegsPrivateInformationMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> ExecutionPrivateInformation1LegBuyMarketOrderMessageCode, body |-> ZeroExecutionPrivateInformation1LegBuyMarketOrderMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> ExecutionPrivateInformation1LegSellMarketOrderMessageCode, body |-> ZeroExecutionPrivateInformation1LegSellMarketOrderMessage]] }

(***************************************************************************)
(* Packet                                                                  *)
(***************************************************************************)

Packet ==
    [ message : SampleLists(OneMessage) ]

EncodePacket(message) ==
    EncodeMessageList(message.message)

DecodePacket(bytes) ==
    LET message == ReadMessageAll(bytes) IN IF ~message.ok THEN Fail ELSE
    Ok([ message |-> message.value ], message.rest)

ZeroPacket ==
    [ message |-> << >> ]

(* Packet at zero, then each field in turn at the values it is checked at *)
CheckedPacket ==
    { ZeroPacket }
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

(* Every Logon Response Message decodes back to what was encoded, and leaves nothing over *)
RoundTripLogonResponseMessage ==
    \A message \in CheckedLogonResponseMessage :
        LET read == DecodeLogonResponseMessage(EncodeLogonResponseMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Logout Response Message decodes back to what was encoded, and leaves nothing over *)
RoundTripLogoutResponseMessage ==
    \A message \in CheckedLogoutResponseMessage :
        LET read == DecodeLogoutResponseMessage(EncodeLogoutResponseMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Heartbeat Message decodes back to what was encoded, and leaves nothing over *)
RoundTripHeartbeatMessage ==
    \A message \in CheckedHeartbeatMessage :
        LET read == DecodeHeartbeatMessage(EncodeHeartbeatMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Network Status Message decodes back to what was encoded, and leaves nothing over *)
RoundTripNetworkStatusMessage ==
    \A message \in CheckedNetworkStatusMessage :
        LET read == DecodeNetworkStatusMessage(EncodeNetworkStatusMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Logon Message decodes back to what was encoded, and leaves nothing over *)
RoundTripLogonMessage ==
    \A message \in CheckedLogonMessage :
        LET read == DecodeLogonMessage(EncodeLogonMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Reject Message decodes back to what was encoded, and leaves nothing over *)
RoundTripRejectMessage ==
    \A message \in CheckedRejectMessage :
        LET read == DecodeRejectMessage(EncodeRejectMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Trading Session Status Message decodes back to what was encoded, and leaves nothing over *)
RoundTripTradingSessionStatusMessage ==
    \A message \in CheckedTradingSessionStatusMessage :
        LET read == DecodeTradingSessionStatusMessage(EncodeTradingSessionStatusMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every News Message decodes back to what was encoded, and leaves nothing over *)
RoundTripNewsMessage ==
    \A message \in CheckedNewsMessage :
        LET read == DecodeNewsMessage(EncodeNewsMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Security List Cancellation Report Message decodes back to what was encoded, and leaves nothing over *)
RoundTripSecurityListCancellationReportMessage ==
    \A message \in CheckedSecurityListCancellationReportMessage :
        LET read == DecodeSecurityListCancellationReportMessage(EncodeSecurityListCancellationReportMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Statistics Repeating Group decodes back to what was encoded, and leaves nothing over *)
RoundTripStatisticsRepeatingGroup ==
    \A message \in CheckedStatisticsRepeatingGroup :
        LET read == DecodeStatisticsRepeatingGroup(EncodeStatisticsRepeatingGroup(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Statistics Message decodes back to what was encoded, and leaves nothing over *)
RoundTripStatisticsMessage ==
    \A message \in CheckedStatisticsMessage :
        LET read == DecodeStatisticsMessage(EncodeStatisticsMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Security List Message decodes back to what was encoded, and leaves nothing over *)
RoundTripSecurityListMessage ==
    \A message \in CheckedSecurityListMessage :
        LET read == DecodeSecurityListMessage(EncodeSecurityListMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Security List Update Report Message decodes back to what was encoded, and leaves nothing over *)
RoundTripSecurityListUpdateReportMessage ==
    \A message \in CheckedSecurityListUpdateReportMessage :
        LET read == DecodeSecurityListUpdateReportMessage(EncodeSecurityListUpdateReportMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Security Status Message decodes back to what was encoded, and leaves nothing over *)
RoundTripSecurityStatusMessage ==
    \A message \in CheckedSecurityStatusMessage :
        LET read == DecodeSecurityStatusMessage(EncodeSecurityStatusMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Family Status Message decodes back to what was encoded, and leaves nothing over *)
RoundTripFamilyStatusMessage ==
    \A message \in CheckedFamilyStatusMessage :
        LET read == DecodeFamilyStatusMessage(EncodeFamilyStatusMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Order Book Clear Message decodes back to what was encoded, and leaves nothing over *)
RoundTripOrderBookClearMessage ==
    \A message \in CheckedOrderBookClearMessage :
        LET read == DecodeOrderBookClearMessage(EncodeOrderBookClearMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Order Market Pre Transparency Information Message decodes back to what was encoded, and leaves nothing over *)
RoundTripOrderMarketPreTransparencyInformationMessage ==
    \A message \in CheckedOrderMarketPreTransparencyInformationMessage :
        LET read == DecodeOrderMarketPreTransparencyInformationMessage(EncodeOrderMarketPreTransparencyInformationMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Quote Market Pre Transparency Information Message decodes back to what was encoded, and leaves nothing over *)
RoundTripQuoteMarketPreTransparencyInformationMessage ==
    \A message \in CheckedQuoteMarketPreTransparencyInformationMessage :
        LET read == DecodeQuoteMarketPreTransparencyInformationMessage(EncodeQuoteMarketPreTransparencyInformationMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Order Cancellation Market Member Message decodes back to what was encoded, and leaves nothing over *)
RoundTripOrderCancellationMarketMemberMessage ==
    \A message \in CheckedOrderCancellationMarketMemberMessage :
        LET read == DecodeOrderCancellationMarketMemberMessage(EncodeOrderCancellationMarketMemberMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Quote Cancellation Market Member Message decodes back to what was encoded, and leaves nothing over *)
RoundTripQuoteCancellationMarketMemberMessage ==
    \A message \in CheckedQuoteCancellationMarketMemberMessage :
        LET read == DecodeQuoteCancellationMarketMemberMessage(EncodeQuoteCancellationMarketMemberMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Trade Market Post Transparency Information Top Of Book Message decodes back to what was encoded, and leaves nothing over *)
RoundTripTradeMarketPostTransparencyInformationTopOfBookMessage ==
    \A message \in CheckedTradeMarketPostTransparencyInformationTopOfBookMessage :
        LET read == DecodeTradeMarketPostTransparencyInformationTopOfBookMessage(EncodeTradeMarketPostTransparencyInformationTopOfBookMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Trade Trade Amendment Or Cancellation Message decodes back to what was encoded, and leaves nothing over *)
RoundTripTradeTradeAmendmentOrCancellationMessage ==
    \A message \in CheckedTradeTradeAmendmentOrCancellationMessage :
        LET read == DecodeTradeTradeAmendmentOrCancellationMessage(EncodeTradeTradeAmendmentOrCancellationMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Trade Market Post Transparency Information Full Depth Message decodes back to what was encoded, and leaves nothing over *)
RoundTripTradeMarketPostTransparencyInformationFullDepthMessage ==
    \A message \in CheckedTradeMarketPostTransparencyInformationFullDepthMessage :
        LET read == DecodeTradeMarketPostTransparencyInformationFullDepthMessage(EncodeTradeMarketPostTransparencyInformationFullDepthMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Indication Of Interest Message decodes back to what was encoded, and leaves nothing over *)
RoundTripIndicationOfInterestMessage ==
    \A message \in CheckedIndicationOfInterestMessage :
        LET read == DecodeIndicationOfInterestMessage(EncodeIndicationOfInterestMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Rfq Market Pre Transparency Information Message decodes back to what was encoded, and leaves nothing over *)
RoundTripRfqMarketPreTransparencyInformationMessage ==
    \A message \in CheckedRfqMarketPreTransparencyInformationMessage :
        LET read == DecodeRfqMarketPreTransparencyInformationMessage(EncodeRfqMarketPreTransparencyInformationMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Top Of Book Message decodes back to what was encoded, and leaves nothing over *)
RoundTripTopOfBookMessage ==
    \A message \in CheckedTopOfBookMessage :
        LET read == DecodeTopOfBookMessage(EncodeTopOfBookMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Order And Quote Client Data Message decodes back to what was encoded, and leaves nothing over *)
RoundTripOrderAndQuoteClientDataMessage ==
    \A message \in CheckedOrderAndQuoteClientDataMessage :
        LET read == DecodeOrderAndQuoteClientDataMessage(EncodeOrderAndQuoteClientDataMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Delta Protection Parameters Message decodes back to what was encoded, and leaves nothing over *)
RoundTripDeltaProtectionParametersMessage ==
    \A message \in CheckedDeltaProtectionParametersMessage :
        LET read == DecodeDeltaProtectionParametersMessage(EncodeDeltaProtectionParametersMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Simple New Order Message decodes back to what was encoded, and leaves nothing over *)
RoundTripSimpleNewOrderMessage ==
    \A message \in CheckedSimpleNewOrderMessage :
        LET read == DecodeSimpleNewOrderMessage(EncodeSimpleNewOrderMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Simple New Order With Client Data Message decodes back to what was encoded, and leaves nothing over *)
RoundTripSimpleNewOrderWithClientDataMessage ==
    \A message \in CheckedSimpleNewOrderWithClientDataMessage :
        LET read == DecodeSimpleNewOrderWithClientDataMessage(EncodeSimpleNewOrderWithClientDataMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Simple Order Modification Message decodes back to what was encoded, and leaves nothing over *)
RoundTripSimpleOrderModificationMessage ==
    \A message \in CheckedSimpleOrderModificationMessage :
        LET read == DecodeSimpleOrderModificationMessage(EncodeSimpleOrderModificationMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Simple Order Modification With Client Data Message decodes back to what was encoded, and leaves nothing over *)
RoundTripSimpleOrderModificationWithClientDataMessage ==
    \A message \in CheckedSimpleOrderModificationWithClientDataMessage :
        LET read == DecodeSimpleOrderModificationWithClientDataMessage(EncodeSimpleOrderModificationWithClientDataMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Order Cancellation Request Message decodes back to what was encoded, and leaves nothing over *)
RoundTripOrderCancellationRequestMessage ==
    \A message \in CheckedOrderCancellationRequestMessage :
        LET read == DecodeOrderCancellationRequestMessage(EncodeOrderCancellationRequestMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every New Quote Message decodes back to what was encoded, and leaves nothing over *)
RoundTripNewQuoteMessage ==
    \A message \in CheckedNewQuoteMessage :
        LET read == DecodeNewQuoteMessage(EncodeNewQuoteMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Quote Modification Request Message decodes back to what was encoded, and leaves nothing over *)
RoundTripQuoteModificationRequestMessage ==
    \A message \in CheckedQuoteModificationRequestMessage :
        LET read == DecodeQuoteModificationRequestMessage(EncodeQuoteModificationRequestMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Quote Cancellation Request Message decodes back to what was encoded, and leaves nothing over *)
RoundTripQuoteCancellationRequestMessage ==
    \A message \in CheckedQuoteCancellationRequestMessage :
        LET read == DecodeQuoteCancellationRequestMessage(EncodeQuoteCancellationRequestMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Mass Orderquote Cancellation Message decodes back to what was encoded, and leaves nothing over *)
RoundTripMassOrderquoteCancellationMessage ==
    \A message \in CheckedMassOrderquoteCancellationMessage :
        LET read == DecodeMassOrderquoteCancellationMessage(EncodeMassOrderquoteCancellationMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Order And Quote Client Data Parameters Ack Nack Message decodes back to what was encoded, and leaves nothing over *)
RoundTripOrderAndQuoteClientDataParametersAckNackMessage ==
    \A message \in CheckedOrderAndQuoteClientDataParametersAckNackMessage :
        LET read == DecodeOrderAndQuoteClientDataParametersAckNackMessage(EncodeOrderAndQuoteClientDataParametersAckNackMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Delta Protection Parameters Ack Nack Message decodes back to what was encoded, and leaves nothing over *)
RoundTripDeltaProtectionParametersAckNackMessage ==
    \A message \in CheckedDeltaProtectionParametersAckNackMessage :
        LET read == DecodeDeltaProtectionParametersAckNackMessage(EncodeDeltaProtectionParametersAckNackMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Simple Order Status Message decodes back to what was encoded, and leaves nothing over *)
RoundTripSimpleOrderStatusMessage ==
    \A message \in CheckedSimpleOrderStatusMessage :
        LET read == DecodeSimpleOrderStatusMessage(EncodeSimpleOrderStatusMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Quote Status Message decodes back to what was encoded, and leaves nothing over *)
RoundTripQuoteStatusMessage ==
    \A message \in CheckedQuoteStatusMessage :
        LET read == DecodeQuoteStatusMessage(EncodeQuoteStatusMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Order Cancel Reject Message decodes back to what was encoded, and leaves nothing over *)
RoundTripOrderCancelRejectMessage ==
    \A message \in CheckedOrderCancelRejectMessage :
        LET read == DecodeOrderCancelRejectMessage(EncodeOrderCancelRejectMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Mass Orderquote Cancellation Completion Message decodes back to what was encoded, and leaves nothing over *)
RoundTripMassOrderquoteCancellationCompletionMessage ==
    \A message \in CheckedMassOrderquoteCancellationCompletionMessage :
        LET read == DecodeMassOrderquoteCancellationCompletionMessage(EncodeMassOrderquoteCancellationCompletionMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Mass Orderquote Cancellation Reject Message decodes back to what was encoded, and leaves nothing over *)
RoundTripMassOrderquoteCancellationRejectMessage ==
    \A message \in CheckedMassOrderquoteCancellationRejectMessage :
        LET read == DecodeMassOrderquoteCancellationRejectMessage(EncodeMassOrderquoteCancellationRejectMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Business Message Reject Message decodes back to what was encoded, and leaves nothing over *)
RoundTripBusinessMessageRejectMessage ==
    \A message \in CheckedBusinessMessageRejectMessage :
        LET read == DecodeBusinessMessageRejectMessage(EncodeBusinessMessageRejectMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Execution Private Information 2 Legs Message decodes back to what was encoded, and leaves nothing over *)
RoundTripExecutionPrivateInformation2LegsMessage ==
    \A message \in CheckedExecutionPrivateInformation2LegsMessage :
        LET read == DecodeExecutionPrivateInformation2LegsMessage(EncodeExecutionPrivateInformation2LegsMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Trade Trade Amendment Or Cancellation 1 Leg Buy Private Information Message decodes back to what was encoded, and leaves nothing over *)
RoundTripTradeTradeAmendmentOrCancellation1LegBuyPrivateInformationMessage ==
    \A message \in CheckedTradeTradeAmendmentOrCancellation1LegBuyPrivateInformationMessage :
        LET read == DecodeTradeTradeAmendmentOrCancellation1LegBuyPrivateInformationMessage(EncodeTradeTradeAmendmentOrCancellation1LegBuyPrivateInformationMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Trade Trade Amendment Or Cancellation 1 Leg Sell Private Information Message decodes back to what was encoded, and leaves nothing over *)
RoundTripTradeTradeAmendmentOrCancellation1LegSellPrivateInformationMessage ==
    \A message \in CheckedTradeTradeAmendmentOrCancellation1LegSellPrivateInformationMessage :
        LET read == DecodeTradeTradeAmendmentOrCancellation1LegSellPrivateInformationMessage(EncodeTradeTradeAmendmentOrCancellation1LegSellPrivateInformationMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Trade Trade Amendment Or Cancellation 2 Legs Private Information Message decodes back to what was encoded, and leaves nothing over *)
RoundTripTradeTradeAmendmentOrCancellation2LegsPrivateInformationMessage ==
    \A message \in CheckedTradeTradeAmendmentOrCancellation2LegsPrivateInformationMessage :
        LET read == DecodeTradeTradeAmendmentOrCancellation2LegsPrivateInformationMessage(EncodeTradeTradeAmendmentOrCancellation2LegsPrivateInformationMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Execution Private Information 1 Leg Buy Market Order Message decodes back to what was encoded, and leaves nothing over *)
RoundTripExecutionPrivateInformation1LegBuyMarketOrderMessage ==
    \A message \in CheckedExecutionPrivateInformation1LegBuyMarketOrderMessage :
        LET read == DecodeExecutionPrivateInformation1LegBuyMarketOrderMessage(EncodeExecutionPrivateInformation1LegBuyMarketOrderMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Execution Private Information 1 Leg Sell Market Order Message decodes back to what was encoded, and leaves nothing over *)
RoundTripExecutionPrivateInformation1LegSellMarketOrderMessage ==
    \A message \in CheckedExecutionPrivateInformation1LegSellMarketOrderMessage :
        LET read == DecodeExecutionPrivateInformation1LegSellMarketOrderMessage(EncodeExecutionPrivateInformation1LegSellMarketOrderMessage(message))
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

(* A Payload is selected by the Message Type it is written under *)
SelectsPayload ==
    \A message \in CheckedPayload :
        LET sent == EncodePayload(message)
            read == DecodePayload(message.tag, sent)
        IN  read.ok /\ read.value.tag = message.tag

(* Message Size is written from the bytes it frames *)
FramesMessage ==
    \A message \in CheckedMessage :
        LET bytes == EncodeMessage(message)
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

(* Logon Response Message laid out: what each field holds, and the bytes the model sends it as *)
LaidLogonResponseMessage ==
    << [ value |-> [ sequenceNumber         |-> Placed(1, 4),
                     heartBtInt             |-> Placed(5, 1),
                     protocolVersion        |-> Placed(6, 6),
                     testProductionInd      |-> Placed(12, 1),
                     environmentCode        |-> Placed(13, 2),
                     sessionDate            |-> Placed(15, 4),
                     expectedSequenceNumber |-> Placed(19, 4),
                     sequenceNumberTo       |-> Placed(23, 4) ],
         sent  |-> Placed(1, 26) ] >>

(* Logon Response Message writes every byte where the model places it, and reads it from there *)
LayoutLogonResponseMessage ==
    \A at \in DOMAIN LaidLogonResponseMessage :
        LET laid == LaidLogonResponseMessage[at]
            read == DecodeLogonResponseMessage(laid.sent)
        IN  /\ EncodeLogonResponseMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Logout Response Message laid out: what each field holds, and the bytes the model sends it as *)
LaidLogoutResponseMessage ==
    << [ value |-> [ sequenceNumber |-> Placed(1, 4),
                     logoutReason   |-> Placed(5, 1) ],
         sent  |-> Placed(1, 5) ] >>

(* Logout Response Message writes every byte where the model places it, and reads it from there *)
LayoutLogoutResponseMessage ==
    \A at \in DOMAIN LaidLogoutResponseMessage :
        LET laid == LaidLogoutResponseMessage[at]
            read == DecodeLogoutResponseMessage(laid.sent)
        IN  /\ EncodeLogoutResponseMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Heartbeat Message laid out: what each field holds, and the bytes the model sends it as *)
LaidHeartbeatMessage ==
    << [ value |-> [ sequenceNumber |-> Placed(1, 4) ],
         sent  |-> Placed(1, 4) ] >>

(* Heartbeat Message writes every byte where the model places it, and reads it from there *)
LayoutHeartbeatMessage ==
    \A at \in DOMAIN LaidHeartbeatMessage :
        LET laid == LaidHeartbeatMessage[at]
            read == DecodeHeartbeatMessage(laid.sent)
        IN  /\ EncodeHeartbeatMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Network Status Message laid out: what each field holds, and the bytes the model sends it as *)
LaidNetworkStatusMessage ==
    << [ value |-> [ sequenceNumber     |-> Placed(1, 4),
                     networkStatusValue |-> Placed(5, 1) ],
         sent  |-> Placed(1, 5) ] >>

(* Network Status Message writes every byte where the model places it, and reads it from there *)
LayoutNetworkStatusMessage ==
    \A at \in DOMAIN LaidNetworkStatusMessage :
        LET laid == LaidNetworkStatusMessage[at]
            read == DecodeNetworkStatusMessage(laid.sent)
        IN  /\ EncodeNetworkStatusMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Logon Message laid out: what each field holds, and the bytes the model sends it as *)
LaidLogonMessage ==
    << [ value |-> [ username               |-> Placed(1, 7),
                     password               |-> Placed(8, 10),
                     softwareName           |-> Placed(18, 25),
                     expectedSequenceNumber |-> Placed(43, 4),
                     subscriptions          |-> Placed(47, 1),
                     protocolVersion        |-> Placed(48, 6) ],
         sent  |-> Placed(1, 53) ] >>

(* Logon Message writes every byte where the model places it, and reads it from there *)
LayoutLogonMessage ==
    \A at \in DOMAIN LaidLogonMessage :
        LET laid == LaidLogonMessage[at]
            read == DecodeLogonMessage(laid.sent)
        IN  /\ EncodeLogonMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Reject Message laid out: what each field holds, and the bytes the model sends it as *)
LaidRejectMessage ==
    << [ value |-> [ sequenceNumber       |-> Placed(1, 4),
                     sessionRejectReason  |-> Placed(5, 1),
                     textC58              |-> Placed(6, 58),
                     msgRejectedReference |-> Placed(64, 7) ],
         sent  |-> Placed(1, 70) ] >>

(* Reject Message writes every byte where the model places it, and reads it from there *)
LayoutRejectMessage ==
    \A at \in DOMAIN LaidRejectMessage :
        LET laid == LaidRejectMessage[at]
            read == DecodeRejectMessage(laid.sent)
        IN  /\ EncodeRejectMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Trading Session Status Message laid out: what each field holds, and the bytes the model sends it as *)
LaidTradingSessionStatusMessage ==
    << [ value |-> [ sequenceNumber         |-> Placed(1, 4),
                     tradingSessionId       |-> Placed(5, 1),
                     tradingSessionSubId    |-> Placed(6, 1),
                     tradSesStatus          |-> Placed(7, 1),
                     transactionDateAndTime |-> Placed(8, 8) ],
         sent  |-> Placed(1, 15) ] >>

(* Trading Session Status Message writes every byte where the model places it, and reads it from there *)
LayoutTradingSessionStatusMessage ==
    \A at \in DOMAIN LaidTradingSessionStatusMessage :
        LET laid == LaidTradingSessionStatusMessage[at]
            read == DecodeTradingSessionStatusMessage(laid.sent)
        IN  /\ EncodeTradingSessionStatusMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* News Message laid out: what each field holds, and the bytes the model sends it as *)
LaidNewsMessage ==
    << [ value |-> [ sequenceNumber |-> Placed(1, 4),
                     newsText       |-> Placed(5, 78) ],
         sent  |-> Placed(1, 82) ] >>

(* News Message writes every byte where the model places it, and reads it from there *)
LayoutNewsMessage ==
    \A at \in DOMAIN LaidNewsMessage :
        LET laid == LaidNewsMessage[at]
            read == DecodeNewsMessage(laid.sent)
        IN  /\ EncodeNewsMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Security List Cancellation Report Message laid out: what each field holds, and the bytes the model sends it as *)
LaidSecurityListCancellationReportMessage ==
    << [ value |-> [ sequenceNumber  |-> Placed(1, 4),
                     marketId        |-> Placed(5, 4),
                     marketSegmentId |-> Placed(9, 4),
                     securityCode    |-> Placed(13, 4),
                     symbol          |-> Placed(17, 22),
                     symbolIsin      |-> Placed(39, 12) ],
         sent  |-> Placed(1, 50) ] >>

(* Security List Cancellation Report Message writes every byte where the model places it, and reads it from there *)
LayoutSecurityListCancellationReportMessage ==
    \A at \in DOMAIN LaidSecurityListCancellationReportMessage :
        LET laid == LaidSecurityListCancellationReportMessage[at]
            read == DecodeSecurityListCancellationReportMessage(laid.sent)
        IN  /\ EncodeSecurityListCancellationReportMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Statistics Repeating Group laid out: what each field holds, and the bytes the model sends it as *)
LaidStatisticsRepeatingGroup ==
    << [ value |-> [ dataCode  |-> Placed(1, 1),
                     dataValue |-> Placed(2, 8) ],
         sent  |-> Placed(1, 9) ] >>

(* Statistics Repeating Group writes every byte where the model places it, and reads it from there *)
LayoutStatisticsRepeatingGroup ==
    \A at \in DOMAIN LaidStatisticsRepeatingGroup :
        LET laid == LaidStatisticsRepeatingGroup[at]
            read == DecodeStatisticsRepeatingGroup(laid.sent)
        IN  /\ EncodeStatisticsRepeatingGroup(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Statistics Message laid out: what each field holds, and the bytes the model sends it as *)
LaidStatisticsMessage ==
    << [ value |-> [ sequenceNumber           |-> Placed(1, 4),
                     securityCode             |-> Placed(5, 4),
                     transactionDateAndTime   |-> Placed(9, 8),
                     statisticsRepeatingGroup |-> <<LaidStatisticsRepeatingGroup[1].value, LaidStatisticsRepeatingGroup[1].value>> ],
         sent  |-> Placed(1, 16) \o <<2>> \o LaidStatisticsRepeatingGroup[1].sent \o LaidStatisticsRepeatingGroup[1].sent ] >>

(* Statistics Message writes every byte where the model places it, and reads it from there *)
LayoutStatisticsMessage ==
    \A at \in DOMAIN LaidStatisticsMessage :
        LET laid == LaidStatisticsMessage[at]
            read == DecodeStatisticsMessage(laid.sent)
        IN  /\ EncodeStatisticsMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Security List Message laid out: what each field holds, and the bytes the model sends it as *)
LaidSecurityListMessage ==
    LET first ==
            [ sequenceNumber                  |-> Placed(1, 4),
              marketId                        |-> Placed(5, 4),
              marketSegmentId                 |-> Placed(9, 4),
              securityCode                    |-> Placed(13, 4),
              symbol                          |-> Placed(17, 22),
              symbolIsin                      |-> Placed(39, 12),
              fisn                            |-> Placed(51, 35),
              issuerLei                       |-> Placed(86, 20),
              securityGroup                   |-> Placed(106, 2),
              familyCode                      |-> Placed(108, 5),
              cfiCode                         |-> Placed(113, 6),
              securityType                    |-> Placed(119, 2),
              maturityDate                    |-> Placed(121, 4),
              issueDate                       |-> Placed(125, 4),
              contractMultiplier              |-> Placed(129, 8),
              liSpre                          |-> Placed(137, 8),
              sstIpre                         |-> Placed(145, 8),
              liSpost                         |-> Placed(153, 8),
              sstIpost                        |-> Placed(161, 8),
              liquidInstrument                |-> Placed(169, 1),
              admissionRequestedByIssuer      |-> Placed(170, 1),
              minTradeVol                     |-> Placed(171, 4),
              roundLot                        |-> Placed(175, 4),
              currency                        |-> Placed(179, 3),
              modalityMaskB4                  |-> Placed(182, 4),
              securityDescription             |-> Placed(186, 80),
              tradingObligation               |-> Placed(266, 1),
              secDescription                  |-> Placed(267, 20),
              underlyingAsset                 |-> Placed(287, 22),
              securitySubType                 |-> Placed(309, 12),
              maturityMonthYear               |-> Placed(321, 8),
              strikePrice                     |-> Placed(329, 8),
              strikeValue                     |-> Placed(337, 8),
              optAttribute                    |-> Placed(345, 1),
              minPriceIncrement               |-> Placed(346, 8),
              unitOfMeasure                   |-> Placed(354, 20),
              settlMethod                     |-> Placed(374, 1),
              exerciseStyle                   |-> Placed(375, 1),
              putOrCall                       |-> Placed(376, 1),
              flexibleIndicator               |-> Placed(377, 1),
              lastTradingDay                  |-> Placed(378, 4),
              numberOfDecimals                |-> Placed(382, 1),
              orderNumberOfDecimals           |-> Placed(383, 1),
              adjustmentsRule                 |-> Placed(384, 1),
              maximumOrderSize                |-> Placed(385, 8),
              selfMatchPrevention             |-> Placed(393, 1),
              commodityDerivativeIndicator    |-> Placed(394, 1),
              stockWhenUnderlyingIsDividend   |-> Placed(395, 22),
              baseProduct                     |-> Placed(417, 4),
              subProduct                      |-> Placed(421, 4),
              furtherSubProduct               |-> Placed(425, 4),
              baseCurrency                    |-> Placed(429, 3),
              quotedCurrency                  |-> Placed(432, 3),
              maturityMonthYearIncrementUnits |-> Placed(435, 1),
              startMaturityMonthYear          |-> Placed(436, 8),
              endMaturityMonthYear            |-> Placed(444, 8),
              maturityMonthYearIncrement      |-> Placed(452, 1),
              underlyingSymbol                |-> Placed(453, 22),
              underlyingIsin                  |-> Placed(475, 12),
              underlyingCurrency              |-> Placed(487, 3),
              underlyingSecurityIssuerLei     |-> Placed(490, 20),
              xRollingClosingType             |-> Placed(510, 1),
              xRollingReferenceBuyerRate      |-> Placed(511, 1),
              xRollingBuyerMarkup             |-> Placed(512, 8),
              xRollingReferenceSellerRate     |-> Placed(520, 1),
              xRollingSellerMarkup            |-> Placed(521, 8),
              xRollingDividendPercentage      |-> Placed(529, 8),
              xRollingDividendPayDateDiff     |-> Placed(537, 2),
              legSymbol1                      |-> Placed(539, 22),
              legRatioQty1                    |-> Placed(561, 4),
              legSide1                        |-> Placed(565, 1),
              legPrice1                       |-> Placed(566, 8),
              legSymbol2                      |-> Placed(574, 22),
              legRatioQty2                    |-> Placed(596, 4),
              legSide2                        |-> Placed(600, 1),
              legPrice2                       |-> Placed(601, 8),
              legSymbol3                      |-> Placed(609, 22),
              legRatioQty3                    |-> Placed(631, 4),
              legSide3                        |-> Placed(635, 1),
              legPrice3                       |-> Placed(636, 8),
              legSymbol4                      |-> Placed(644, 22),
              legRatioQty4                    |-> Placed(666, 4),
              legSide4                        |-> Placed(670, 1),
              legPrice4                       |-> Placed(671, 8),
              legSymbol5                      |-> Placed(679, 22),
              legRatioQty5                    |-> Placed(701, 4),
              legSide5                        |-> Placed(705, 1),
              legPrice5                       |-> Placed(706, 8) ]
    IN
    << [ value |-> first,
         sent  |-> Placed(1, 713) ],
       [ value |-> [first EXCEPT !.sequenceNumber = Paged(1, 4), !.marketId = Paged(5, 4), !.marketSegmentId = Paged(9, 4), !.securityCode = Paged(13, 4), !.symbol = Paged(17, 22), !.symbolIsin = Paged(39, 12), !.fisn = Paged(51, 35), !.issuerLei = Paged(86, 20), !.securityGroup = Paged(106, 2), !.familyCode = Paged(108, 5), !.cfiCode = Paged(113, 6), !.securityType = Paged(119, 2), !.maturityDate = Paged(121, 4), !.issueDate = Paged(125, 4), !.contractMultiplier = Paged(129, 8), !.liSpre = Paged(137, 8), !.sstIpre = Paged(145, 8), !.liSpost = Paged(153, 8), !.sstIpost = Paged(161, 8), !.liquidInstrument = Paged(169, 1), !.admissionRequestedByIssuer = Paged(170, 1), !.minTradeVol = Paged(171, 4), !.roundLot = Paged(175, 4), !.currency = Paged(179, 3), !.modalityMaskB4 = Paged(182, 4), !.securityDescription = Paged(186, 80), !.tradingObligation = Paged(266, 1), !.secDescription = Paged(267, 20), !.underlyingAsset = Paged(287, 22), !.securitySubType = Paged(309, 12), !.maturityMonthYear = Paged(321, 8), !.strikePrice = Paged(329, 8), !.strikeValue = Paged(337, 8), !.optAttribute = Paged(345, 1), !.minPriceIncrement = Paged(346, 8), !.unitOfMeasure = Paged(354, 20), !.settlMethod = Paged(374, 1), !.exerciseStyle = Paged(375, 1), !.putOrCall = Paged(376, 1), !.flexibleIndicator = Paged(377, 1), !.lastTradingDay = Paged(378, 4), !.numberOfDecimals = Paged(382, 1), !.orderNumberOfDecimals = Paged(383, 1), !.adjustmentsRule = Paged(384, 1), !.maximumOrderSize = Paged(385, 8), !.selfMatchPrevention = Paged(393, 1), !.commodityDerivativeIndicator = Paged(394, 1), !.stockWhenUnderlyingIsDividend = Paged(395, 22), !.baseProduct = Paged(417, 4), !.subProduct = Paged(421, 4), !.furtherSubProduct = Paged(425, 4), !.baseCurrency = Paged(429, 3), !.quotedCurrency = Paged(432, 3), !.maturityMonthYearIncrementUnits = Paged(435, 1), !.startMaturityMonthYear = Paged(436, 8), !.endMaturityMonthYear = Paged(444, 8), !.maturityMonthYearIncrement = Paged(452, 1), !.underlyingSymbol = Paged(453, 22), !.underlyingIsin = Paged(475, 12), !.underlyingCurrency = Paged(487, 3), !.underlyingSecurityIssuerLei = Paged(490, 20), !.xRollingClosingType = Paged(510, 1), !.xRollingReferenceBuyerRate = Paged(511, 1), !.xRollingBuyerMarkup = Paged(512, 8), !.xRollingReferenceSellerRate = Paged(520, 1), !.xRollingSellerMarkup = Paged(521, 8), !.xRollingDividendPercentage = Paged(529, 8), !.xRollingDividendPayDateDiff = Paged(537, 2), !.legSymbol1 = Paged(539, 22), !.legRatioQty1 = Paged(561, 4), !.legSide1 = Paged(565, 1), !.legPrice1 = Paged(566, 8), !.legSymbol2 = Paged(574, 22), !.legRatioQty2 = Paged(596, 4), !.legSide2 = Paged(600, 1), !.legPrice2 = Paged(601, 8), !.legSymbol3 = Paged(609, 22), !.legRatioQty3 = Paged(631, 4), !.legSide3 = Paged(635, 1), !.legPrice3 = Paged(636, 8), !.legSymbol4 = Paged(644, 22), !.legRatioQty4 = Paged(666, 4), !.legSide4 = Paged(670, 1), !.legPrice4 = Paged(671, 8), !.legSymbol5 = Paged(679, 22), !.legRatioQty5 = Paged(701, 4), !.legSide5 = Paged(705, 1), !.legPrice5 = Paged(706, 8)],
         sent  |-> Paged(1, 713) ] >>

(* Security List Message writes every byte where the model places it, and reads it from there *)
LayoutSecurityListMessage ==
    \A at \in DOMAIN LaidSecurityListMessage :
        LET laid == LaidSecurityListMessage[at]
            read == DecodeSecurityListMessage(laid.sent)
        IN  /\ EncodeSecurityListMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Security List Update Report Message laid out: what each field holds, and the bytes the model sends it as *)
LaidSecurityListUpdateReportMessage ==
    LET first ==
            [ sequenceNumber                  |-> Placed(1, 4),
              marketId                        |-> Placed(5, 4),
              marketSegmentId                 |-> Placed(9, 4),
              securityCode                    |-> Placed(13, 4),
              symbol                          |-> Placed(17, 22),
              symbolIsin                      |-> Placed(39, 12),
              fisn                            |-> Placed(51, 35),
              issuerLei                       |-> Placed(86, 20),
              securityGroup                   |-> Placed(106, 2),
              familyCode                      |-> Placed(108, 5),
              cfiCode                         |-> Placed(113, 6),
              securityType                    |-> Placed(119, 2),
              maturityDate                    |-> Placed(121, 4),
              issueDate                       |-> Placed(125, 4),
              contractMultiplier              |-> Placed(129, 8),
              liSpre                          |-> Placed(137, 8),
              sstIpre                         |-> Placed(145, 8),
              liSpost                         |-> Placed(153, 8),
              sstIpost                        |-> Placed(161, 8),
              liquidInstrument                |-> Placed(169, 1),
              admissionRequestedByIssuer      |-> Placed(170, 1),
              minTradeVol                     |-> Placed(171, 4),
              roundLot                        |-> Placed(175, 4),
              currency                        |-> Placed(179, 3),
              modalityMaskB4                  |-> Placed(182, 4),
              securityDescription             |-> Placed(186, 80),
              tradingObligation               |-> Placed(266, 1),
              secDescription                  |-> Placed(267, 20),
              underlyingAsset                 |-> Placed(287, 22),
              securitySubType                 |-> Placed(309, 12),
              maturityMonthYear               |-> Placed(321, 8),
              strikePrice                     |-> Placed(329, 8),
              strikeValue                     |-> Placed(337, 8),
              optAttribute                    |-> Placed(345, 1),
              minPriceIncrement               |-> Placed(346, 8),
              unitOfMeasure                   |-> Placed(354, 20),
              settlMethod                     |-> Placed(374, 1),
              exerciseStyle                   |-> Placed(375, 1),
              putOrCall                       |-> Placed(376, 1),
              flexibleIndicator               |-> Placed(377, 1),
              lastTradingDay                  |-> Placed(378, 4),
              numberOfDecimals                |-> Placed(382, 1),
              orderNumberOfDecimals           |-> Placed(383, 1),
              adjustmentsRule                 |-> Placed(384, 1),
              maximumOrderSize                |-> Placed(385, 8),
              selfMatchPrevention             |-> Placed(393, 1),
              commodityDerivativeIndicator    |-> Placed(394, 1),
              stockWhenUnderlyingIsDividend   |-> Placed(395, 22),
              baseProduct                     |-> Placed(417, 4),
              subProduct                      |-> Placed(421, 4),
              furtherSubProduct               |-> Placed(425, 4),
              baseCurrency                    |-> Placed(429, 3),
              quotedCurrency                  |-> Placed(432, 3),
              maturityMonthYearIncrementUnits |-> Placed(435, 1),
              startMaturityMonthYear          |-> Placed(436, 8),
              endMaturityMonthYear            |-> Placed(444, 8),
              maturityMonthYearIncrement      |-> Placed(452, 1),
              underlyingSymbol                |-> Placed(453, 22),
              underlyingIsin                  |-> Placed(475, 12),
              underlyingCurrency              |-> Placed(487, 3),
              underlyingSecurityIssuerLei     |-> Placed(490, 20),
              xRollingClosingType             |-> Placed(510, 1),
              xRollingReferenceBuyerRate      |-> Placed(511, 1),
              xRollingBuyerMarkup             |-> Placed(512, 8),
              xRollingReferenceSellerRate     |-> Placed(520, 1),
              xRollingSellerMarkup            |-> Placed(521, 8),
              xRollingDividendPercentage      |-> Placed(529, 8),
              xRollingDividendPayDateDiff     |-> Placed(537, 2),
              legSymbol1                      |-> Placed(539, 22),
              legRatioQty1                    |-> Placed(561, 4),
              legSide1                        |-> Placed(565, 1),
              legPrice1                       |-> Placed(566, 8),
              legSymbol2                      |-> Placed(574, 22),
              legRatioQty2                    |-> Placed(596, 4),
              legSide2                        |-> Placed(600, 1),
              legPrice2                       |-> Placed(601, 8),
              legSymbol3                      |-> Placed(609, 22),
              legRatioQty3                    |-> Placed(631, 4),
              legSide3                        |-> Placed(635, 1),
              legPrice3                       |-> Placed(636, 8),
              legSymbol4                      |-> Placed(644, 22),
              legRatioQty4                    |-> Placed(666, 4),
              legSide4                        |-> Placed(670, 1),
              legPrice4                       |-> Placed(671, 8),
              legSymbol5                      |-> Placed(679, 22),
              legRatioQty5                    |-> Placed(701, 4),
              legSide5                        |-> Placed(705, 1),
              legPrice5                       |-> Placed(706, 8) ]
    IN
    << [ value |-> first,
         sent  |-> Placed(1, 713) ],
       [ value |-> [first EXCEPT !.sequenceNumber = Paged(1, 4), !.marketId = Paged(5, 4), !.marketSegmentId = Paged(9, 4), !.securityCode = Paged(13, 4), !.symbol = Paged(17, 22), !.symbolIsin = Paged(39, 12), !.fisn = Paged(51, 35), !.issuerLei = Paged(86, 20), !.securityGroup = Paged(106, 2), !.familyCode = Paged(108, 5), !.cfiCode = Paged(113, 6), !.securityType = Paged(119, 2), !.maturityDate = Paged(121, 4), !.issueDate = Paged(125, 4), !.contractMultiplier = Paged(129, 8), !.liSpre = Paged(137, 8), !.sstIpre = Paged(145, 8), !.liSpost = Paged(153, 8), !.sstIpost = Paged(161, 8), !.liquidInstrument = Paged(169, 1), !.admissionRequestedByIssuer = Paged(170, 1), !.minTradeVol = Paged(171, 4), !.roundLot = Paged(175, 4), !.currency = Paged(179, 3), !.modalityMaskB4 = Paged(182, 4), !.securityDescription = Paged(186, 80), !.tradingObligation = Paged(266, 1), !.secDescription = Paged(267, 20), !.underlyingAsset = Paged(287, 22), !.securitySubType = Paged(309, 12), !.maturityMonthYear = Paged(321, 8), !.strikePrice = Paged(329, 8), !.strikeValue = Paged(337, 8), !.optAttribute = Paged(345, 1), !.minPriceIncrement = Paged(346, 8), !.unitOfMeasure = Paged(354, 20), !.settlMethod = Paged(374, 1), !.exerciseStyle = Paged(375, 1), !.putOrCall = Paged(376, 1), !.flexibleIndicator = Paged(377, 1), !.lastTradingDay = Paged(378, 4), !.numberOfDecimals = Paged(382, 1), !.orderNumberOfDecimals = Paged(383, 1), !.adjustmentsRule = Paged(384, 1), !.maximumOrderSize = Paged(385, 8), !.selfMatchPrevention = Paged(393, 1), !.commodityDerivativeIndicator = Paged(394, 1), !.stockWhenUnderlyingIsDividend = Paged(395, 22), !.baseProduct = Paged(417, 4), !.subProduct = Paged(421, 4), !.furtherSubProduct = Paged(425, 4), !.baseCurrency = Paged(429, 3), !.quotedCurrency = Paged(432, 3), !.maturityMonthYearIncrementUnits = Paged(435, 1), !.startMaturityMonthYear = Paged(436, 8), !.endMaturityMonthYear = Paged(444, 8), !.maturityMonthYearIncrement = Paged(452, 1), !.underlyingSymbol = Paged(453, 22), !.underlyingIsin = Paged(475, 12), !.underlyingCurrency = Paged(487, 3), !.underlyingSecurityIssuerLei = Paged(490, 20), !.xRollingClosingType = Paged(510, 1), !.xRollingReferenceBuyerRate = Paged(511, 1), !.xRollingBuyerMarkup = Paged(512, 8), !.xRollingReferenceSellerRate = Paged(520, 1), !.xRollingSellerMarkup = Paged(521, 8), !.xRollingDividendPercentage = Paged(529, 8), !.xRollingDividendPayDateDiff = Paged(537, 2), !.legSymbol1 = Paged(539, 22), !.legRatioQty1 = Paged(561, 4), !.legSide1 = Paged(565, 1), !.legPrice1 = Paged(566, 8), !.legSymbol2 = Paged(574, 22), !.legRatioQty2 = Paged(596, 4), !.legSide2 = Paged(600, 1), !.legPrice2 = Paged(601, 8), !.legSymbol3 = Paged(609, 22), !.legRatioQty3 = Paged(631, 4), !.legSide3 = Paged(635, 1), !.legPrice3 = Paged(636, 8), !.legSymbol4 = Paged(644, 22), !.legRatioQty4 = Paged(666, 4), !.legSide4 = Paged(670, 1), !.legPrice4 = Paged(671, 8), !.legSymbol5 = Paged(679, 22), !.legRatioQty5 = Paged(701, 4), !.legSide5 = Paged(705, 1), !.legPrice5 = Paged(706, 8)],
         sent  |-> Paged(1, 713) ] >>

(* Security List Update Report Message writes every byte where the model places it, and reads it from there *)
LayoutSecurityListUpdateReportMessage ==
    \A at \in DOMAIN LaidSecurityListUpdateReportMessage :
        LET laid == LaidSecurityListUpdateReportMessage[at]
            read == DecodeSecurityListUpdateReportMessage(laid.sent)
        IN  /\ EncodeSecurityListUpdateReportMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Security Status Message laid out: what each field holds, and the bytes the model sends it as *)
LaidSecurityStatusMessage ==
    << [ value |-> [ sequenceNumber         |-> Placed(1, 4),
                     securityCode           |-> Placed(5, 4),
                     transactionDateAndTime |-> Placed(9, 8),
                     securityTradingStatus  |-> Placed(17, 1),
                     nonAvailabilityReason  |-> Placed(18, 1),
                     highLimitPrice         |-> Placed(19, 8),
                     lowLimitPrice          |-> Placed(27, 8) ],
         sent  |-> Placed(1, 34) ] >>

(* Security Status Message writes every byte where the model places it, and reads it from there *)
LayoutSecurityStatusMessage ==
    \A at \in DOMAIN LaidSecurityStatusMessage :
        LET laid == LaidSecurityStatusMessage[at]
            read == DecodeSecurityStatusMessage(laid.sent)
        IN  /\ EncodeSecurityStatusMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Family Status Message laid out: what each field holds, and the bytes the model sends it as *)
LaidFamilyStatusMessage ==
    << [ value |-> [ sequenceNumber         |-> Placed(1, 4),
                     securityGroup          |-> Placed(5, 2),
                     familyCode             |-> Placed(7, 5),
                     transactionDateAndTime |-> Placed(12, 8),
                     securityTradingStatus  |-> Placed(20, 1),
                     nonAvailabilityReason  |-> Placed(21, 1) ],
         sent  |-> Placed(1, 21) ] >>

(* Family Status Message writes every byte where the model places it, and reads it from there *)
LayoutFamilyStatusMessage ==
    \A at \in DOMAIN LaidFamilyStatusMessage :
        LET laid == LaidFamilyStatusMessage[at]
            read == DecodeFamilyStatusMessage(laid.sent)
        IN  /\ EncodeFamilyStatusMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Order Book Clear Message laid out: what each field holds, and the bytes the model sends it as *)
LaidOrderBookClearMessage ==
    << [ value |-> [ sequenceNumber         |-> Placed(1, 4),
                     securityCode           |-> Placed(5, 4),
                     transactionDateAndTime |-> Placed(9, 8) ],
         sent  |-> Placed(1, 16) ] >>

(* Order Book Clear Message writes every byte where the model places it, and reads it from there *)
LayoutOrderBookClearMessage ==
    \A at \in DOMAIN LaidOrderBookClearMessage :
        LET laid == LaidOrderBookClearMessage[at]
            read == DecodeOrderBookClearMessage(laid.sent)
        IN  /\ EncodeOrderBookClearMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Order Market Pre Transparency Information Message laid out: what each field holds, and the bytes the model sends it as *)
LaidOrderMarketPreTransparencyInformationMessage ==
    << [ value |-> [ sequenceNumber         |-> Placed(1, 4),
                     securityCode           |-> Placed(5, 4),
                     transactionDateAndTime |-> Placed(9, 8),
                     secondaryOrderId       |-> Placed(17, 4),
                     entryDate              |-> Placed(21, 4),
                     side                   |-> Placed(25, 1),
                     priority               |-> Placed(26, 4),
                     price                  |-> Placed(30, 8),
                     displayQty             |-> Placed(38, 4),
                     retailClFlag           |-> Placed(42, 1) ],
         sent  |-> Placed(1, 42) ] >>

(* Order Market Pre Transparency Information Message writes every byte where the model places it, and reads it from there *)
LayoutOrderMarketPreTransparencyInformationMessage ==
    \A at \in DOMAIN LaidOrderMarketPreTransparencyInformationMessage :
        LET laid == LaidOrderMarketPreTransparencyInformationMessage[at]
            read == DecodeOrderMarketPreTransparencyInformationMessage(laid.sent)
        IN  /\ EncodeOrderMarketPreTransparencyInformationMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Quote Market Pre Transparency Information Message laid out: what each field holds, and the bytes the model sends it as *)
LaidQuoteMarketPreTransparencyInformationMessage ==
    << [ value |-> [ sequenceNumber         |-> Placed(1, 4),
                     securityCode           |-> Placed(5, 4),
                     transactionDateAndTime |-> Placed(9, 8),
                     secondaryOrderId       |-> Placed(17, 4),
                     secondaryOrderId2      |-> Placed(21, 4),
                     priority               |-> Placed(25, 4),
                     price                  |-> Placed(29, 8),
                     displayQty             |-> Placed(37, 4),
                     priority2              |-> Placed(41, 4),
                     price2                 |-> Placed(45, 8),
                     displayQty2            |-> Placed(53, 4) ],
         sent  |-> Placed(1, 56) ] >>

(* Quote Market Pre Transparency Information Message writes every byte where the model places it, and reads it from there *)
LayoutQuoteMarketPreTransparencyInformationMessage ==
    \A at \in DOMAIN LaidQuoteMarketPreTransparencyInformationMessage :
        LET laid == LaidQuoteMarketPreTransparencyInformationMessage[at]
            read == DecodeQuoteMarketPreTransparencyInformationMessage(laid.sent)
        IN  /\ EncodeQuoteMarketPreTransparencyInformationMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Order Cancellation Market Member Message laid out: what each field holds, and the bytes the model sends it as *)
LaidOrderCancellationMarketMemberMessage ==
    << [ value |-> [ sequenceNumber         |-> Placed(1, 4),
                     securityCode           |-> Placed(5, 4),
                     transactionDateAndTime |-> Placed(9, 8),
                     secondaryOrderId       |-> Placed(17, 4),
                     entryDate              |-> Placed(21, 4) ],
         sent  |-> Placed(1, 24) ] >>

(* Order Cancellation Market Member Message writes every byte where the model places it, and reads it from there *)
LayoutOrderCancellationMarketMemberMessage ==
    \A at \in DOMAIN LaidOrderCancellationMarketMemberMessage :
        LET laid == LaidOrderCancellationMarketMemberMessage[at]
            read == DecodeOrderCancellationMarketMemberMessage(laid.sent)
        IN  /\ EncodeOrderCancellationMarketMemberMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Quote Cancellation Market Member Message laid out: what each field holds, and the bytes the model sends it as *)
LaidQuoteCancellationMarketMemberMessage ==
    << [ value |-> [ sequenceNumber         |-> Placed(1, 4),
                     securityCode           |-> Placed(5, 4),
                     transactionDateAndTime |-> Placed(9, 8),
                     secondaryOrderId       |-> Placed(17, 4),
                     secondaryOrderId2      |-> Placed(21, 4) ],
         sent  |-> Placed(1, 24) ] >>

(* Quote Cancellation Market Member Message writes every byte where the model places it, and reads it from there *)
LayoutQuoteCancellationMarketMemberMessage ==
    \A at \in DOMAIN LaidQuoteCancellationMarketMemberMessage :
        LET laid == LaidQuoteCancellationMarketMemberMessage[at]
            read == DecodeQuoteCancellationMarketMemberMessage(laid.sent)
        IN  /\ EncodeQuoteCancellationMarketMemberMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Trade Market Post Transparency Information Top Of Book Message laid out: what each field holds, and the bytes the model sends it as *)
LaidTradeMarketPostTransparencyInformationTopOfBookMessage ==
    << [ value |-> [ sequenceNumber         |-> Placed(1, 4),
                     securityCode           |-> Placed(5, 4),
                     transactionDateAndTime |-> Placed(9, 8),
                     marketSegmentId        |-> Placed(17, 4),
                     tradingSessionId       |-> Placed(21, 1),
                     trdMatchId             |-> Placed(22, 4),
                     tradeType              |-> Placed(26, 1),
                     lastPx                 |-> Placed(27, 8),
                     lastQty                |-> Placed(35, 4),
                     grossTradeAmt          |-> Placed(39, 8),
                     designation            |-> Placed(47, 1),
                     marketMechanism        |-> Placed(48, 1),
                     algoFlag               |-> Placed(49, 1),
                     transactionCategory    |-> Placed(50, 1),
                     strategyTrdMatchId     |-> Placed(51, 4) ],
         sent  |-> Placed(1, 54) ] >>

(* Trade Market Post Transparency Information Top Of Book Message writes every byte where the model places it, and reads it from there *)
LayoutTradeMarketPostTransparencyInformationTopOfBookMessage ==
    \A at \in DOMAIN LaidTradeMarketPostTransparencyInformationTopOfBookMessage :
        LET laid == LaidTradeMarketPostTransparencyInformationTopOfBookMessage[at]
            read == DecodeTradeMarketPostTransparencyInformationTopOfBookMessage(laid.sent)
        IN  /\ EncodeTradeMarketPostTransparencyInformationTopOfBookMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Trade Trade Amendment Or Cancellation Message laid out: what each field holds, and the bytes the model sends it as *)
LaidTradeTradeAmendmentOrCancellationMessage ==
    << [ value |-> [ sequenceNumber              |-> Placed(1, 4),
                     securityCode                |-> Placed(5, 4),
                     transactionDateAndTime      |-> Placed(9, 8),
                     marketSegmentId             |-> Placed(17, 4),
                     tradingSessionId            |-> Placed(21, 1),
                     trdMatchId                  |-> Placed(22, 4),
                     tradeType                   |-> Placed(26, 1),
                     lastPx                      |-> Placed(27, 8),
                     lastQty                     |-> Placed(35, 4),
                     grossTradeAmt               |-> Placed(39, 8),
                     designation                 |-> Placed(47, 1),
                     marketMechanism             |-> Placed(48, 1),
                     algoFlag                    |-> Placed(49, 1),
                     transactionCategory         |-> Placed(50, 1),
                     strategyTrdMatchId          |-> Placed(51, 4),
                     lastChangeFlag              |-> Placed(55, 1),
                     bencRfptFlag                |-> Placed(56, 1),
                     tradePriceCondition         |-> Placed(57, 1),
                     preTradeTransparencyWaiver  |-> Placed(58, 1),
                     deferralWaiver              |-> Placed(59, 1),
                     postDeferralPublicationType |-> Placed(60, 1),
                     publishDateAndTime          |-> Placed(61, 8),
                     tradeDate                   |-> Placed(69, 8),
                     tradeSessionDate            |-> Placed(77, 4),
                     amendedTradeType            |-> Placed(81, 1),
                     execRefId                   |-> Placed(82, 4),
                     amendedTradeDate            |-> Placed(86, 4) ],
         sent  |-> Placed(1, 89) ] >>

(* Trade Trade Amendment Or Cancellation Message writes every byte where the model places it, and reads it from there *)
LayoutTradeTradeAmendmentOrCancellationMessage ==
    \A at \in DOMAIN LaidTradeTradeAmendmentOrCancellationMessage :
        LET laid == LaidTradeTradeAmendmentOrCancellationMessage[at]
            read == DecodeTradeTradeAmendmentOrCancellationMessage(laid.sent)
        IN  /\ EncodeTradeTradeAmendmentOrCancellationMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Trade Market Post Transparency Information Full Depth Message laid out: what each field holds, and the bytes the model sends it as *)
LaidTradeMarketPostTransparencyInformationFullDepthMessage ==
    << [ value |-> [ sequenceNumber         |-> Placed(1, 4),
                     securityCode           |-> Placed(5, 4),
                     transactionDateAndTime |-> Placed(9, 8),
                     marketSegmentId        |-> Placed(17, 4),
                     tradingSessionId       |-> Placed(21, 1),
                     trdMatchId             |-> Placed(22, 4),
                     tradeType              |-> Placed(26, 1),
                     lastPx                 |-> Placed(27, 8),
                     lastQty                |-> Placed(35, 4),
                     grossTradeAmt          |-> Placed(39, 8),
                     designation            |-> Placed(47, 1),
                     marketMechanism        |-> Placed(48, 1),
                     algoFlag               |-> Placed(49, 1),
                     transactionCategory    |-> Placed(50, 1),
                     strategyTrdMatchId     |-> Placed(51, 4),
                     secondaryOrderId       |-> Placed(55, 4),
                     entryDate              |-> Placed(59, 4),
                     priority               |-> Placed(63, 4),
                     price                  |-> Placed(67, 8),
                     displayQty             |-> Placed(75, 4),
                     retailClFlag           |-> Placed(79, 1),
                     secondaryOrderId2      |-> Placed(80, 4),
                     entryDate2             |-> Placed(84, 4),
                     priority2              |-> Placed(88, 4),
                     price2                 |-> Placed(92, 8),
                     displayQty2            |-> Placed(100, 4),
                     retailClFlag2          |-> Placed(104, 1) ],
         sent  |-> Placed(1, 104) ] >>

(* Trade Market Post Transparency Information Full Depth Message writes every byte where the model places it, and reads it from there *)
LayoutTradeMarketPostTransparencyInformationFullDepthMessage ==
    \A at \in DOMAIN LaidTradeMarketPostTransparencyInformationFullDepthMessage :
        LET laid == LaidTradeMarketPostTransparencyInformationFullDepthMessage[at]
            read == DecodeTradeMarketPostTransparencyInformationFullDepthMessage(laid.sent)
        IN  /\ EncodeTradeMarketPostTransparencyInformationFullDepthMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Indication Of Interest Message laid out: what each field holds, and the bytes the model sends it as *)
LaidIndicationOfInterestMessage ==
    << [ value |-> [ sequenceNumber         |-> Placed(1, 4),
                     securityCode           |-> Placed(5, 4),
                     transactionDateAndTime |-> Placed(9, 8),
                     ioiid                  |-> Placed(17, 4),
                     ioiTransType           |-> Placed(21, 1),
                     side                   |-> Placed(22, 1),
                     ioiQty                 |-> Placed(23, 4),
                     ioiPrice               |-> Placed(27, 8),
                     ioiQltyInd             |-> Placed(35, 1),
                     tradingSessionId       |-> Placed(36, 1) ],
         sent  |-> Placed(1, 36) ] >>

(* Indication Of Interest Message writes every byte where the model places it, and reads it from there *)
LayoutIndicationOfInterestMessage ==
    \A at \in DOMAIN LaidIndicationOfInterestMessage :
        LET laid == LaidIndicationOfInterestMessage[at]
            read == DecodeIndicationOfInterestMessage(laid.sent)
        IN  /\ EncodeIndicationOfInterestMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Rfq Market Pre Transparency Information Message laid out: what each field holds, and the bytes the model sends it as *)
LaidRfqMarketPreTransparencyInformationMessage ==
    << [ value |-> [ sequenceNumber         |-> Placed(1, 4),
                     rfqid                  |-> Placed(5, 4),
                     tradingSessionId       |-> Placed(9, 1),
                     securityCode           |-> Placed(10, 4),
                     transactionDateAndTime |-> Placed(14, 8),
                     midBuyPrice            |-> Placed(22, 8),
                     midBuyVolume           |-> Placed(30, 4),
                     buyRfQsNumber          |-> Placed(34, 2),
                     midSellPrice           |-> Placed(36, 8),
                     midSellVolume          |-> Placed(44, 4),
                     sellRfQsNumber         |-> Placed(48, 2),
                     bidOrders1             |-> Placed(50, 2),
                     bidSize1               |-> Placed(52, 4),
                     bidPx1                 |-> Placed(56, 8),
                     askOrders1             |-> Placed(64, 2),
                     askSize1               |-> Placed(66, 4),
                     askPx1                 |-> Placed(70, 8),
                     bidOrders2             |-> Placed(78, 2),
                     bidSize2               |-> Placed(80, 4),
                     bidPx2                 |-> Placed(84, 8),
                     askOrders2             |-> Placed(92, 2),
                     askSize2               |-> Placed(94, 4),
                     askPx2                 |-> Placed(98, 8),
                     bidOrders3             |-> Placed(106, 2),
                     bidSize3               |-> Placed(108, 4),
                     bidPx3                 |-> Placed(112, 8),
                     askOrders3             |-> Placed(120, 2),
                     askSize3               |-> Placed(122, 4),
                     askPx3                 |-> Placed(126, 8),
                     bidOrders4             |-> Placed(134, 2),
                     bidSize4               |-> Placed(136, 4),
                     bidPx4                 |-> Placed(140, 8),
                     askOrders4             |-> Placed(148, 2),
                     askSize4               |-> Placed(150, 4),
                     askPx4                 |-> Placed(154, 8),
                     bidOrders5             |-> Placed(162, 2),
                     bidSize5               |-> Placed(164, 4),
                     bidPx5                 |-> Placed(168, 8),
                     askOrders5             |-> Placed(176, 2),
                     askSize5               |-> Placed(178, 4),
                     askPx5                 |-> Placed(182, 8) ],
         sent  |-> Placed(1, 189) ] >>

(* Rfq Market Pre Transparency Information Message writes every byte where the model places it, and reads it from there *)
LayoutRfqMarketPreTransparencyInformationMessage ==
    \A at \in DOMAIN LaidRfqMarketPreTransparencyInformationMessage :
        LET laid == LaidRfqMarketPreTransparencyInformationMessage[at]
            read == DecodeRfqMarketPreTransparencyInformationMessage(laid.sent)
        IN  /\ EncodeRfqMarketPreTransparencyInformationMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Top Of Book Message laid out: what each field holds, and the bytes the model sends it as *)
LaidTopOfBookMessage ==
    << [ value |-> [ sequenceNumber         |-> Placed(1, 4),
                     securityCode           |-> Placed(5, 4),
                     transactionDateAndTime |-> Placed(9, 8),
                     bidOrders1             |-> Placed(17, 2),
                     bidSize1               |-> Placed(19, 4),
                     bidPx1                 |-> Placed(23, 8),
                     retailClBidFlag1       |-> Placed(31, 1),
                     askOrders1             |-> Placed(32, 2),
                     askSize1               |-> Placed(34, 4),
                     askPx1                 |-> Placed(38, 8),
                     retailClAskFlag1       |-> Placed(46, 1) ],
         sent  |-> Placed(1, 46) ] >>

(* Top Of Book Message writes every byte where the model places it, and reads it from there *)
LayoutTopOfBookMessage ==
    \A at \in DOMAIN LaidTopOfBookMessage :
        LET laid == LaidTopOfBookMessage[at]
            read == DecodeTopOfBookMessage(laid.sent)
        IN  /\ EncodeTopOfBookMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Order And Quote Client Data Message laid out: what each field holds, and the bytes the model sends it as *)
LaidOrderAndQuoteClientDataMessage ==
    << [ value |-> [ requestId                  |-> Placed(1, 4),
                     clientDataId               |-> Placed(5, 2),
                     algorithmicTradeIndicator  |-> Placed(7, 1),
                     clientId                   |-> Placed(8, 4),
                     account                    |-> Placed(12, 5),
                     deaFlag                    |-> Placed(17, 1),
                     decisorId                  |-> Placed(18, 4),
                     executorId                 |-> Placed(22, 4),
                     liquidityProvisionActivity |-> Placed(26, 1),
                     giveInMember               |-> Placed(27, 4),
                     firmMnemonic               |-> Placed(31, 10),
                     allocText                  |-> Placed(41, 18),
                     lastCapacity               |-> Placed(59, 1),
                     selfMatchPreventionId      |-> Placed(60, 2),
                     persistence                |-> Placed(62, 1),
                     selfMatchPreventionType    |-> Placed(63, 1),
                     clientDataReference        |-> Placed(64, 15) ],
         sent  |-> Placed(1, 78) ] >>

(* Order And Quote Client Data Message writes every byte where the model places it, and reads it from there *)
LayoutOrderAndQuoteClientDataMessage ==
    \A at \in DOMAIN LaidOrderAndQuoteClientDataMessage :
        LET laid == LaidOrderAndQuoteClientDataMessage[at]
            read == DecodeOrderAndQuoteClientDataMessage(laid.sent)
        IN  /\ EncodeOrderAndQuoteClientDataMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Delta Protection Parameters Message laid out: what each field holds, and the bytes the model sends it as *)
LaidDeltaProtectionParametersMessage ==
    << [ value |-> [ requestId             |-> Placed(1, 4),
                     securityGroup         |-> Placed(5, 2),
                     productType           |-> Placed(7, 1),
                     deltaProtectionTime   |-> Placed(8, 1),
                     deltaProtectionVolume |-> Placed(9, 4) ],
         sent  |-> Placed(1, 12) ] >>

(* Delta Protection Parameters Message writes every byte where the model places it, and reads it from there *)
LayoutDeltaProtectionParametersMessage ==
    \A at \in DOMAIN LaidDeltaProtectionParametersMessage :
        LET laid == LaidDeltaProtectionParametersMessage[at]
            read == DecodeDeltaProtectionParametersMessage(laid.sent)
        IN  /\ EncodeDeltaProtectionParametersMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Simple New Order Message laid out: what each field holds, and the bytes the model sends it as *)
LaidSimpleNewOrderMessage ==
    << [ value |-> [ requestId    |-> Placed(1, 4),
                     securityCode |-> Placed(5, 4),
                     clientDataId |-> Placed(9, 2),
                     orderId      |-> Placed(11, 4),
                     side         |-> Placed(15, 1),
                     price        |-> Placed(16, 8),
                     orderQty     |-> Placed(24, 4),
                     timeInForce  |-> Placed(28, 1) ],
         sent  |-> Placed(1, 28) ] >>

(* Simple New Order Message writes every byte where the model places it, and reads it from there *)
LayoutSimpleNewOrderMessage ==
    \A at \in DOMAIN LaidSimpleNewOrderMessage :
        LET laid == LaidSimpleNewOrderMessage[at]
            read == DecodeSimpleNewOrderMessage(laid.sent)
        IN  /\ EncodeSimpleNewOrderMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Simple New Order With Client Data Message laid out: what each field holds, and the bytes the model sends it as *)
LaidSimpleNewOrderWithClientDataMessage ==
    << [ value |-> [ requestId                  |-> Placed(1, 4),
                     securityCode               |-> Placed(5, 4),
                     orderId                    |-> Placed(9, 4),
                     side                       |-> Placed(13, 1),
                     price                      |-> Placed(14, 8),
                     orderQty                   |-> Placed(22, 4),
                     timeInForce                |-> Placed(26, 1),
                     algorithmicTradeIndicator  |-> Placed(27, 1),
                     clientId                   |-> Placed(28, 4),
                     account                    |-> Placed(32, 5),
                     deaFlag                    |-> Placed(37, 1),
                     decisorId                  |-> Placed(38, 4),
                     executorId                 |-> Placed(42, 4),
                     liquidityProvisionActivity |-> Placed(46, 1),
                     giveInMember               |-> Placed(47, 4),
                     firmMnemonic               |-> Placed(51, 10),
                     allocText                  |-> Placed(61, 18),
                     lastCapacity               |-> Placed(79, 1),
                     selfMatchPreventionId      |-> Placed(80, 2),
                     persistence                |-> Placed(82, 1),
                     selfMatchPreventionType    |-> Placed(83, 1),
                     clientDataReference        |-> Placed(84, 15) ],
         sent  |-> Placed(1, 98) ] >>

(* Simple New Order With Client Data Message writes every byte where the model places it, and reads it from there *)
LayoutSimpleNewOrderWithClientDataMessage ==
    \A at \in DOMAIN LaidSimpleNewOrderWithClientDataMessage :
        LET laid == LaidSimpleNewOrderWithClientDataMessage[at]
            read == DecodeSimpleNewOrderWithClientDataMessage(laid.sent)
        IN  /\ EncodeSimpleNewOrderWithClientDataMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Simple Order Modification Message laid out: what each field holds, and the bytes the model sends it as *)
LaidSimpleOrderModificationMessage ==
    << [ value |-> [ requestId    |-> Placed(1, 4),
                     securityCode |-> Placed(5, 4),
                     orderId      |-> Placed(9, 4),
                     side         |-> Placed(13, 1),
                     price        |-> Placed(14, 8),
                     orderQty     |-> Placed(22, 4),
                     clientDataId |-> Placed(26, 2) ],
         sent  |-> Placed(1, 27) ] >>

(* Simple Order Modification Message writes every byte where the model places it, and reads it from there *)
LayoutSimpleOrderModificationMessage ==
    \A at \in DOMAIN LaidSimpleOrderModificationMessage :
        LET laid == LaidSimpleOrderModificationMessage[at]
            read == DecodeSimpleOrderModificationMessage(laid.sent)
        IN  /\ EncodeSimpleOrderModificationMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Simple Order Modification With Client Data Message laid out: what each field holds, and the bytes the model sends it as *)
LaidSimpleOrderModificationWithClientDataMessage ==
    << [ value |-> [ requestId                  |-> Placed(1, 4),
                     securityCode               |-> Placed(5, 4),
                     orderId                    |-> Placed(9, 4),
                     side                       |-> Placed(13, 1),
                     price                      |-> Placed(14, 8),
                     orderQty                   |-> Placed(22, 4),
                     algorithmicTradeIndicator  |-> Placed(26, 1),
                     clientId                   |-> Placed(27, 4),
                     account                    |-> Placed(31, 5),
                     deaFlag                    |-> Placed(36, 1),
                     decisorId                  |-> Placed(37, 4),
                     executorId                 |-> Placed(41, 4),
                     liquidityProvisionActivity |-> Placed(45, 1),
                     giveInMember               |-> Placed(46, 4),
                     firmMnemonic               |-> Placed(50, 10),
                     allocText                  |-> Placed(60, 18),
                     lastCapacity               |-> Placed(78, 1),
                     selfMatchPreventionId      |-> Placed(79, 2),
                     persistence                |-> Placed(81, 1),
                     selfMatchPreventionType    |-> Placed(82, 1),
                     clientDataReference        |-> Placed(83, 15) ],
         sent  |-> Placed(1, 97) ] >>

(* Simple Order Modification With Client Data Message writes every byte where the model places it, and reads it from there *)
LayoutSimpleOrderModificationWithClientDataMessage ==
    \A at \in DOMAIN LaidSimpleOrderModificationWithClientDataMessage :
        LET laid == LaidSimpleOrderModificationWithClientDataMessage[at]
            read == DecodeSimpleOrderModificationWithClientDataMessage(laid.sent)
        IN  /\ EncodeSimpleOrderModificationWithClientDataMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Order Cancellation Request Message laid out: what each field holds, and the bytes the model sends it as *)
LaidOrderCancellationRequestMessage ==
    << [ value |-> [ requestId    |-> Placed(1, 4),
                     securityCode |-> Placed(5, 4),
                     orderId      |-> Placed(9, 4) ],
         sent  |-> Placed(1, 12) ] >>

(* Order Cancellation Request Message writes every byte where the model places it, and reads it from there *)
LayoutOrderCancellationRequestMessage ==
    \A at \in DOMAIN LaidOrderCancellationRequestMessage :
        LET laid == LaidOrderCancellationRequestMessage[at]
            read == DecodeOrderCancellationRequestMessage(laid.sent)
        IN  /\ EncodeOrderCancellationRequestMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* New Quote Message laid out: what each field holds, and the bytes the model sends it as *)
LaidNewQuoteMessage ==
    << [ value |-> [ requestId    |-> Placed(1, 4),
                     securityCode |-> Placed(5, 4),
                     clientDataId |-> Placed(9, 2),
                     bidSize1     |-> Placed(11, 4),
                     bidPx1       |-> Placed(15, 8),
                     askSize1     |-> Placed(23, 4),
                     askPx1       |-> Placed(27, 8) ],
         sent  |-> Placed(1, 34) ] >>

(* New Quote Message writes every byte where the model places it, and reads it from there *)
LayoutNewQuoteMessage ==
    \A at \in DOMAIN LaidNewQuoteMessage :
        LET laid == LaidNewQuoteMessage[at]
            read == DecodeNewQuoteMessage(laid.sent)
        IN  /\ EncodeNewQuoteMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Quote Modification Request Message laid out: what each field holds, and the bytes the model sends it as *)
LaidQuoteModificationRequestMessage ==
    << [ value |-> [ requestId    |-> Placed(1, 4),
                     securityCode |-> Placed(5, 4),
                     clientDataId |-> Placed(9, 2),
                     bidPx1       |-> Placed(11, 8),
                     askPx1       |-> Placed(19, 8) ],
         sent  |-> Placed(1, 26) ] >>

(* Quote Modification Request Message writes every byte where the model places it, and reads it from there *)
LayoutQuoteModificationRequestMessage ==
    \A at \in DOMAIN LaidQuoteModificationRequestMessage :
        LET laid == LaidQuoteModificationRequestMessage[at]
            read == DecodeQuoteModificationRequestMessage(laid.sent)
        IN  /\ EncodeQuoteModificationRequestMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Quote Cancellation Request Message laid out: what each field holds, and the bytes the model sends it as *)
LaidQuoteCancellationRequestMessage ==
    << [ value |-> [ requestId    |-> Placed(1, 4),
                     securityCode |-> Placed(5, 4),
                     clientDataId |-> Placed(9, 2) ],
         sent  |-> Placed(1, 10) ] >>

(* Quote Cancellation Request Message writes every byte where the model places it, and reads it from there *)
LayoutQuoteCancellationRequestMessage ==
    \A at \in DOMAIN LaidQuoteCancellationRequestMessage :
        LET laid == LaidQuoteCancellationRequestMessage[at]
            read == DecodeQuoteCancellationRequestMessage(laid.sent)
        IN  /\ EncodeQuoteCancellationRequestMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Mass Orderquote Cancellation Message laid out: what each field holds, and the bytes the model sends it as *)
LaidMassOrderquoteCancellationMessage ==
    << [ value |-> [ requestId          |-> Placed(1, 4),
                     account            |-> Placed(5, 5),
                     securityGroup      |-> Placed(10, 2),
                     securityCode       |-> Placed(12, 4),
                     productType        |-> Placed(16, 1),
                     side               |-> Placed(17, 1),
                     orderOrQuoteCancel |-> Placed(18, 1) ],
         sent  |-> Placed(1, 18) ] >>

(* Mass Orderquote Cancellation Message writes every byte where the model places it, and reads it from there *)
LayoutMassOrderquoteCancellationMessage ==
    \A at \in DOMAIN LaidMassOrderquoteCancellationMessage :
        LET laid == LaidMassOrderquoteCancellationMessage[at]
            read == DecodeMassOrderquoteCancellationMessage(laid.sent)
        IN  /\ EncodeMassOrderquoteCancellationMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Order And Quote Client Data Parameters Ack Nack Message laid out: what each field holds, and the bytes the model sends it as *)
LaidOrderAndQuoteClientDataParametersAckNackMessage ==
    << [ value |-> [ sequenceNumber             |-> Placed(1, 4),
                     requestId                  |-> Placed(5, 4),
                     status                     |-> Placed(9, 1),
                     clientDataId               |-> Placed(10, 2),
                     algorithmicTradeIndicator  |-> Placed(12, 1),
                     clientId                   |-> Placed(13, 4),
                     account                    |-> Placed(17, 5),
                     deaFlag                    |-> Placed(22, 1),
                     decisorId                  |-> Placed(23, 4),
                     executorId                 |-> Placed(27, 4),
                     liquidityProvisionActivity |-> Placed(31, 1),
                     giveInMember               |-> Placed(32, 4),
                     firmMnemonic               |-> Placed(36, 10),
                     allocText                  |-> Placed(46, 18),
                     lastCapacity               |-> Placed(64, 1),
                     selfMatchPreventionId      |-> Placed(65, 2),
                     persistence                |-> Placed(67, 1),
                     selfMatchPreventionType    |-> Placed(68, 1),
                     clientDataReference        |-> Placed(69, 15) ],
         sent  |-> Placed(1, 83) ] >>

(* Order And Quote Client Data Parameters Ack Nack Message writes every byte where the model places it, and reads it from there *)
LayoutOrderAndQuoteClientDataParametersAckNackMessage ==
    \A at \in DOMAIN LaidOrderAndQuoteClientDataParametersAckNackMessage :
        LET laid == LaidOrderAndQuoteClientDataParametersAckNackMessage[at]
            read == DecodeOrderAndQuoteClientDataParametersAckNackMessage(laid.sent)
        IN  /\ EncodeOrderAndQuoteClientDataParametersAckNackMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Delta Protection Parameters Ack Nack Message laid out: what each field holds, and the bytes the model sends it as *)
LaidDeltaProtectionParametersAckNackMessage ==
    << [ value |-> [ sequenceNumber        |-> Placed(1, 4),
                     requestId             |-> Placed(5, 4),
                     status                |-> Placed(9, 1),
                     securityGroup         |-> Placed(10, 2),
                     productType           |-> Placed(12, 1),
                     deltaProtectionTime   |-> Placed(13, 1),
                     deltaProtectionVolume |-> Placed(14, 4) ],
         sent  |-> Placed(1, 17) ] >>

(* Delta Protection Parameters Ack Nack Message writes every byte where the model places it, and reads it from there *)
LayoutDeltaProtectionParametersAckNackMessage ==
    \A at \in DOMAIN LaidDeltaProtectionParametersAckNackMessage :
        LET laid == LaidDeltaProtectionParametersAckNackMessage[at]
            read == DecodeDeltaProtectionParametersAckNackMessage(laid.sent)
        IN  /\ EncodeDeltaProtectionParametersAckNackMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Simple Order Status Message laid out: what each field holds, and the bytes the model sends it as *)
LaidSimpleOrderStatusMessage ==
    << [ value |-> [ sequenceNumber         |-> Placed(1, 4),
                     securityCode           |-> Placed(5, 4),
                     transactionDateAndTime |-> Placed(9, 8),
                     secondaryOrderId       |-> Placed(17, 4),
                     entryDate              |-> Placed(21, 4),
                     side                   |-> Placed(25, 1),
                     priority               |-> Placed(26, 4),
                     price                  |-> Placed(30, 8),
                     displayQty             |-> Placed(38, 4),
                     orderId                |-> Placed(42, 4),
                     secondaryExecId        |-> Placed(46, 4),
                     orderQty               |-> Placed(50, 4),
                     ordStatus              |-> Placed(54, 1),
                     ordRejReason           |-> Placed(55, 1),
                     execType               |-> Placed(56, 1),
                     requestId              |-> Placed(57, 4),
                     clientDataId           |-> Placed(61, 2) ],
         sent  |-> Placed(1, 62) ] >>

(* Simple Order Status Message writes every byte where the model places it, and reads it from there *)
LayoutSimpleOrderStatusMessage ==
    \A at \in DOMAIN LaidSimpleOrderStatusMessage :
        LET laid == LaidSimpleOrderStatusMessage[at]
            read == DecodeSimpleOrderStatusMessage(laid.sent)
        IN  /\ EncodeSimpleOrderStatusMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Quote Status Message laid out: what each field holds, and the bytes the model sends it as *)
LaidQuoteStatusMessage ==
    << [ value |-> [ sequenceNumber         |-> Placed(1, 4),
                     securityCode           |-> Placed(5, 4),
                     transactionDateAndTime |-> Placed(9, 8),
                     secondaryOrderId       |-> Placed(17, 4),
                     secondaryOrderId2      |-> Placed(21, 4),
                     priority               |-> Placed(25, 4),
                     price                  |-> Placed(29, 8),
                     displayQty             |-> Placed(37, 4),
                     priority2              |-> Placed(41, 4),
                     price2                 |-> Placed(45, 8),
                     displayQty2            |-> Placed(53, 4),
                     orderId                |-> Placed(57, 4),
                     secondaryExecId        |-> Placed(61, 4),
                     orderQty               |-> Placed(65, 4),
                     ordStatus              |-> Placed(69, 1),
                     ordRejReason           |-> Placed(70, 1),
                     execType               |-> Placed(71, 1),
                     orderId2               |-> Placed(72, 4),
                     secondaryExecId2       |-> Placed(76, 4),
                     orderQty2              |-> Placed(80, 4),
                     ordStatus2             |-> Placed(84, 1),
                     ordRejReason2          |-> Placed(85, 1),
                     execType2              |-> Placed(86, 1),
                     requestId              |-> Placed(87, 4),
                     clientDataId           |-> Placed(91, 2) ],
         sent  |-> Placed(1, 92) ] >>

(* Quote Status Message writes every byte where the model places it, and reads it from there *)
LayoutQuoteStatusMessage ==
    \A at \in DOMAIN LaidQuoteStatusMessage :
        LET laid == LaidQuoteStatusMessage[at]
            read == DecodeQuoteStatusMessage(laid.sent)
        IN  /\ EncodeQuoteStatusMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Order Cancel Reject Message laid out: what each field holds, and the bytes the model sends it as *)
LaidOrderCancelRejectMessage ==
    << [ value |-> [ sequenceNumber         |-> Placed(1, 4),
                     transactionDateAndTime |-> Placed(5, 8),
                     orderId                |-> Placed(13, 4),
                     ordStatus              |-> Placed(17, 1),
                     cxlRejResponseTo       |-> Placed(18, 1),
                     cxlRejReason           |-> Placed(19, 1),
                     requestId              |-> Placed(20, 4) ],
         sent  |-> Placed(1, 23) ] >>

(* Order Cancel Reject Message writes every byte where the model places it, and reads it from there *)
LayoutOrderCancelRejectMessage ==
    \A at \in DOMAIN LaidOrderCancelRejectMessage :
        LET laid == LaidOrderCancelRejectMessage[at]
            read == DecodeOrderCancelRejectMessage(laid.sent)
        IN  /\ EncodeOrderCancelRejectMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Mass Orderquote Cancellation Completion Message laid out: what each field holds, and the bytes the model sends it as *)
LaidMassOrderquoteCancellationCompletionMessage ==
    << [ value |-> [ sequenceNumber         |-> Placed(1, 4),
                     transactionDateAndTime |-> Placed(5, 8),
                     tradingUnit            |-> Placed(13, 1),
                     orderOrQuoteCancel     |-> Placed(14, 1),
                     requestId              |-> Placed(15, 4) ],
         sent  |-> Placed(1, 18) ] >>

(* Mass Orderquote Cancellation Completion Message writes every byte where the model places it, and reads it from there *)
LayoutMassOrderquoteCancellationCompletionMessage ==
    \A at \in DOMAIN LaidMassOrderquoteCancellationCompletionMessage :
        LET laid == LaidMassOrderquoteCancellationCompletionMessage[at]
            read == DecodeMassOrderquoteCancellationCompletionMessage(laid.sent)
        IN  /\ EncodeMassOrderquoteCancellationCompletionMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Mass Orderquote Cancellation Reject Message laid out: what each field holds, and the bytes the model sends it as *)
LaidMassOrderquoteCancellationRejectMessage ==
    << [ value |-> [ sequenceNumber         |-> Placed(1, 4),
                     transactionDateAndTime |-> Placed(5, 8),
                     tradingUnit            |-> Placed(13, 1),
                     massCancelRejectReason |-> Placed(14, 1) ],
         sent  |-> Placed(1, 14) ] >>

(* Mass Orderquote Cancellation Reject Message writes every byte where the model places it, and reads it from there *)
LayoutMassOrderquoteCancellationRejectMessage ==
    \A at \in DOMAIN LaidMassOrderquoteCancellationRejectMessage :
        LET laid == LaidMassOrderquoteCancellationRejectMessage[at]
            read == DecodeMassOrderquoteCancellationRejectMessage(laid.sent)
        IN  /\ EncodeMassOrderquoteCancellationRejectMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Business Message Reject Message laid out: what each field holds, and the bytes the model sends it as *)
LaidBusinessMessageRejectMessage ==
    << [ value |-> [ sequenceNumber         |-> Placed(1, 4),
                     transactionDateAndTime |-> Placed(5, 8),
                     refMsgType             |-> Placed(13, 1),
                     businessRejectReason   |-> Placed(14, 1),
                     textC65                |-> Placed(15, 65),
                     requestId              |-> Placed(80, 4) ],
         sent  |-> Placed(1, 83) ] >>

(* Business Message Reject Message writes every byte where the model places it, and reads it from there *)
LayoutBusinessMessageRejectMessage ==
    \A at \in DOMAIN LaidBusinessMessageRejectMessage :
        LET laid == LaidBusinessMessageRejectMessage[at]
            read == DecodeBusinessMessageRejectMessage(laid.sent)
        IN  /\ EncodeBusinessMessageRejectMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Execution Private Information 2 Legs Message laid out: what each field holds, and the bytes the model sends it as *)
LaidExecutionPrivateInformation2LegsMessage ==
    << [ value |-> [ sequenceNumber         |-> Placed(1, 4),
                     securityCode           |-> Placed(5, 4),
                     transactionDateAndTime |-> Placed(9, 8),
                     marketSegmentId        |-> Placed(17, 4),
                     tradingSessionId       |-> Placed(21, 1),
                     trdMatchId             |-> Placed(22, 4),
                     tradeType              |-> Placed(26, 1),
                     lastPx                 |-> Placed(27, 8),
                     lastQty                |-> Placed(35, 4),
                     grossTradeAmt          |-> Placed(39, 8),
                     designation            |-> Placed(47, 1),
                     marketMechanism        |-> Placed(48, 1),
                     algoFlag               |-> Placed(49, 1),
                     transactionCategory    |-> Placed(50, 1),
                     strategyTrdMatchId     |-> Placed(51, 4),
                     secondaryOrderId       |-> Placed(55, 4),
                     entryDate              |-> Placed(59, 4),
                     priority               |-> Placed(63, 4),
                     price                  |-> Placed(67, 8),
                     displayQty             |-> Placed(75, 4),
                     orderId                |-> Placed(79, 4),
                     secondaryExecId        |-> Placed(83, 4),
                     orderQty               |-> Placed(87, 4),
                     ordStatus              |-> Placed(91, 1),
                     ccpCode                |-> Placed(92, 1),
                     aggressorIndicator     |-> Placed(93, 1),
                     requestId              |-> Placed(94, 4),
                     clientDataId           |-> Placed(98, 2),
                     secondaryOrderId2      |-> Placed(100, 4),
                     entryDate2             |-> Placed(104, 4),
                     priority2              |-> Placed(108, 4),
                     price2                 |-> Placed(112, 8),
                     displayQty2            |-> Placed(120, 4),
                     orderId2               |-> Placed(124, 4),
                     secondaryExecId2       |-> Placed(128, 4),
                     orderQty2              |-> Placed(132, 4),
                     ordStatus2             |-> Placed(136, 1),
                     ccpCode2               |-> Placed(137, 1),
                     aggressorIndicator2    |-> Placed(138, 1),
                     requestId2             |-> Placed(139, 4),
                     clientDataId2          |-> Placed(143, 2) ],
         sent  |-> Placed(1, 144) ] >>

(* Execution Private Information 2 Legs Message writes every byte where the model places it, and reads it from there *)
LayoutExecutionPrivateInformation2LegsMessage ==
    \A at \in DOMAIN LaidExecutionPrivateInformation2LegsMessage :
        LET laid == LaidExecutionPrivateInformation2LegsMessage[at]
            read == DecodeExecutionPrivateInformation2LegsMessage(laid.sent)
        IN  /\ EncodeExecutionPrivateInformation2LegsMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Trade Trade Amendment Or Cancellation 1 Leg Buy Private Information Message laid out: what each field holds, and the bytes the model sends it as *)
LaidTradeTradeAmendmentOrCancellation1LegBuyPrivateInformationMessage ==
    << [ value |-> [ sequenceNumber              |-> Placed(1, 4),
                     securityCode                |-> Placed(5, 4),
                     transactionDateAndTime      |-> Placed(9, 8),
                     marketSegmentId             |-> Placed(17, 4),
                     tradingSessionId            |-> Placed(21, 1),
                     trdMatchId                  |-> Placed(22, 4),
                     tradeType                   |-> Placed(26, 1),
                     lastPx                      |-> Placed(27, 8),
                     lastQty                     |-> Placed(35, 4),
                     grossTradeAmt               |-> Placed(39, 8),
                     designation                 |-> Placed(47, 1),
                     marketMechanism             |-> Placed(48, 1),
                     algoFlag                    |-> Placed(49, 1),
                     transactionCategory         |-> Placed(50, 1),
                     strategyTrdMatchId          |-> Placed(51, 4),
                     lastChangeFlag              |-> Placed(55, 1),
                     bencRfptFlag                |-> Placed(56, 1),
                     tradePriceCondition         |-> Placed(57, 1),
                     preTradeTransparencyWaiver  |-> Placed(58, 1),
                     deferralWaiver              |-> Placed(59, 1),
                     postDeferralPublicationType |-> Placed(60, 1),
                     publishDateAndTime          |-> Placed(61, 8),
                     tradeDate                   |-> Placed(69, 8),
                     tradeSessionDate            |-> Placed(77, 4),
                     amendedTradeType            |-> Placed(81, 1),
                     execRefId                   |-> Placed(82, 4),
                     amendedTradeDate            |-> Placed(86, 4),
                     broker                      |-> Placed(90, 4),
                     brokerTrader                |-> Placed(94, 3),
                     brokerText                  |-> Placed(97, 15),
                     cancelPreAmendment          |-> Placed(112, 1),
                     secondaryOrderId            |-> Placed(113, 4),
                     entryDate                   |-> Placed(117, 4),
                     priority                    |-> Placed(121, 4),
                     price                       |-> Placed(125, 8),
                     displayQty                  |-> Placed(133, 4),
                     orderId                     |-> Placed(137, 4),
                     secondaryExecId             |-> Placed(141, 4),
                     orderQty                    |-> Placed(145, 4),
                     ordStatus                   |-> Placed(149, 1),
                     ccpCode                     |-> Placed(150, 1),
                     aggressorIndicator          |-> Placed(151, 1),
                     requestId                   |-> Placed(152, 4),
                     clientDataId                |-> Placed(156, 2),
                     algorithmicTradeIndicator   |-> Placed(158, 1),
                     clientId                    |-> Placed(159, 4),
                     account                     |-> Placed(163, 5),
                     deaFlag                     |-> Placed(168, 1),
                     decisorId                   |-> Placed(169, 4),
                     executorId                  |-> Placed(173, 4),
                     liquidityProvisionActivity  |-> Placed(177, 1),
                     giveInMember                |-> Placed(178, 4),
                     firmMnemonic                |-> Placed(182, 10),
                     allocText                   |-> Placed(192, 18),
                     lastCapacity                |-> Placed(210, 1),
                     selfMatchPreventionId       |-> Placed(211, 2),
                     persistence                 |-> Placed(213, 1),
                     selfMatchPreventionType     |-> Placed(214, 1),
                     member                      |-> Placed(215, 4),
                     trader                      |-> Placed(219, 3),
                     subMember                   |-> Placed(222, 1),
                     crossId                     |-> Placed(223, 4),
                     ccv                         |-> Placed(227, 20),
                     orderSecurityCode           |-> Placed(247, 4),
                     externalMember              |-> Placed(251, 4),
                     riskReduction               |-> Placed(255, 1) ],
         sent  |-> Placed(1, 255) ] >>

(* Trade Trade Amendment Or Cancellation 1 Leg Buy Private Information Message writes every byte where the model places it, and reads it from there *)
LayoutTradeTradeAmendmentOrCancellation1LegBuyPrivateInformationMessage ==
    \A at \in DOMAIN LaidTradeTradeAmendmentOrCancellation1LegBuyPrivateInformationMessage :
        LET laid == LaidTradeTradeAmendmentOrCancellation1LegBuyPrivateInformationMessage[at]
            read == DecodeTradeTradeAmendmentOrCancellation1LegBuyPrivateInformationMessage(laid.sent)
        IN  /\ EncodeTradeTradeAmendmentOrCancellation1LegBuyPrivateInformationMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Trade Trade Amendment Or Cancellation 1 Leg Sell Private Information Message laid out: what each field holds, and the bytes the model sends it as *)
LaidTradeTradeAmendmentOrCancellation1LegSellPrivateInformationMessage ==
    << [ value |-> [ sequenceNumber              |-> Placed(1, 4),
                     securityCode                |-> Placed(5, 4),
                     transactionDateAndTime      |-> Placed(9, 8),
                     marketSegmentId             |-> Placed(17, 4),
                     tradingSessionId            |-> Placed(21, 1),
                     trdMatchId                  |-> Placed(22, 4),
                     tradeType                   |-> Placed(26, 1),
                     lastPx                      |-> Placed(27, 8),
                     lastQty                     |-> Placed(35, 4),
                     grossTradeAmt               |-> Placed(39, 8),
                     designation                 |-> Placed(47, 1),
                     marketMechanism             |-> Placed(48, 1),
                     algoFlag                    |-> Placed(49, 1),
                     transactionCategory         |-> Placed(50, 1),
                     strategyTrdMatchId          |-> Placed(51, 4),
                     lastChangeFlag              |-> Placed(55, 1),
                     bencRfptFlag                |-> Placed(56, 1),
                     tradePriceCondition         |-> Placed(57, 1),
                     preTradeTransparencyWaiver  |-> Placed(58, 1),
                     deferralWaiver              |-> Placed(59, 1),
                     postDeferralPublicationType |-> Placed(60, 1),
                     publishDateAndTime          |-> Placed(61, 8),
                     tradeDate                   |-> Placed(69, 8),
                     tradeSessionDate            |-> Placed(77, 4),
                     amendedTradeType            |-> Placed(81, 1),
                     execRefId                   |-> Placed(82, 4),
                     amendedTradeDate            |-> Placed(86, 4),
                     broker                      |-> Placed(90, 4),
                     brokerTrader                |-> Placed(94, 3),
                     brokerText                  |-> Placed(97, 15),
                     cancelPreAmendment          |-> Placed(112, 1),
                     secondaryOrderId            |-> Placed(113, 4),
                     entryDate                   |-> Placed(117, 4),
                     priority                    |-> Placed(121, 4),
                     price                       |-> Placed(125, 8),
                     displayQty                  |-> Placed(133, 4),
                     orderId                     |-> Placed(137, 4),
                     secondaryExecId             |-> Placed(141, 4),
                     orderQty                    |-> Placed(145, 4),
                     ordStatus                   |-> Placed(149, 1),
                     ccpCode                     |-> Placed(150, 1),
                     aggressorIndicator          |-> Placed(151, 1),
                     requestId                   |-> Placed(152, 4),
                     clientDataId                |-> Placed(156, 2),
                     algorithmicTradeIndicator   |-> Placed(158, 1),
                     clientId                    |-> Placed(159, 4),
                     account                     |-> Placed(163, 5),
                     deaFlag                     |-> Placed(168, 1),
                     decisorId                   |-> Placed(169, 4),
                     executorId                  |-> Placed(173, 4),
                     liquidityProvisionActivity  |-> Placed(177, 1),
                     giveInMember                |-> Placed(178, 4),
                     firmMnemonic                |-> Placed(182, 10),
                     allocText                   |-> Placed(192, 18),
                     lastCapacity                |-> Placed(210, 1),
                     selfMatchPreventionId       |-> Placed(211, 2),
                     persistence                 |-> Placed(213, 1),
                     selfMatchPreventionType     |-> Placed(214, 1),
                     member                      |-> Placed(215, 4),
                     trader                      |-> Placed(219, 3),
                     subMember                   |-> Placed(222, 1),
                     crossId                     |-> Placed(223, 4),
                     ccv                         |-> Placed(227, 20),
                     orderSecurityCode           |-> Placed(247, 4),
                     externalMember              |-> Placed(251, 4),
                     riskReduction               |-> Placed(255, 1) ],
         sent  |-> Placed(1, 255) ] >>

(* Trade Trade Amendment Or Cancellation 1 Leg Sell Private Information Message writes every byte where the model places it, and reads it from there *)
LayoutTradeTradeAmendmentOrCancellation1LegSellPrivateInformationMessage ==
    \A at \in DOMAIN LaidTradeTradeAmendmentOrCancellation1LegSellPrivateInformationMessage :
        LET laid == LaidTradeTradeAmendmentOrCancellation1LegSellPrivateInformationMessage[at]
            read == DecodeTradeTradeAmendmentOrCancellation1LegSellPrivateInformationMessage(laid.sent)
        IN  /\ EncodeTradeTradeAmendmentOrCancellation1LegSellPrivateInformationMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Trade Trade Amendment Or Cancellation 2 Legs Private Information Message laid out: what each field holds, and the bytes the model sends it as *)
LaidTradeTradeAmendmentOrCancellation2LegsPrivateInformationMessage ==
    LET first ==
            [ sequenceNumber              |-> Placed(1, 4),
              securityCode                |-> Placed(5, 4),
              transactionDateAndTime      |-> Placed(9, 8),
              marketSegmentId             |-> Placed(17, 4),
              tradingSessionId            |-> Placed(21, 1),
              trdMatchId                  |-> Placed(22, 4),
              tradeType                   |-> Placed(26, 1),
              lastPx                      |-> Placed(27, 8),
              lastQty                     |-> Placed(35, 4),
              grossTradeAmt               |-> Placed(39, 8),
              designation                 |-> Placed(47, 1),
              marketMechanism             |-> Placed(48, 1),
              algoFlag                    |-> Placed(49, 1),
              transactionCategory         |-> Placed(50, 1),
              strategyTrdMatchId          |-> Placed(51, 4),
              lastChangeFlag              |-> Placed(55, 1),
              bencRfptFlag                |-> Placed(56, 1),
              tradePriceCondition         |-> Placed(57, 1),
              preTradeTransparencyWaiver  |-> Placed(58, 1),
              deferralWaiver              |-> Placed(59, 1),
              postDeferralPublicationType |-> Placed(60, 1),
              publishDateAndTime          |-> Placed(61, 8),
              tradeDate                   |-> Placed(69, 8),
              tradeSessionDate            |-> Placed(77, 4),
              amendedTradeType            |-> Placed(81, 1),
              execRefId                   |-> Placed(82, 4),
              amendedTradeDate            |-> Placed(86, 4),
              broker                      |-> Placed(90, 4),
              brokerTrader                |-> Placed(94, 3),
              brokerText                  |-> Placed(97, 15),
              cancelPreAmendment          |-> Placed(112, 1),
              secondaryOrderId            |-> Placed(113, 4),
              entryDate                   |-> Placed(117, 4),
              priority                    |-> Placed(121, 4),
              price                       |-> Placed(125, 8),
              displayQty                  |-> Placed(133, 4),
              orderId                     |-> Placed(137, 4),
              secondaryExecId             |-> Placed(141, 4),
              orderQty                    |-> Placed(145, 4),
              ordStatus                   |-> Placed(149, 1),
              ccpCode                     |-> Placed(150, 1),
              aggressorIndicator          |-> Placed(151, 1),
              requestId                   |-> Placed(152, 4),
              clientDataId                |-> Placed(156, 2),
              algorithmicTradeIndicator   |-> Placed(158, 1),
              clientId                    |-> Placed(159, 4),
              account                     |-> Placed(163, 5),
              deaFlag                     |-> Placed(168, 1),
              decisorId                   |-> Placed(169, 4),
              executorId                  |-> Placed(173, 4),
              liquidityProvisionActivity  |-> Placed(177, 1),
              giveInMember                |-> Placed(178, 4),
              firmMnemonic                |-> Placed(182, 10),
              allocText                   |-> Placed(192, 18),
              lastCapacity                |-> Placed(210, 1),
              selfMatchPreventionId       |-> Placed(211, 2),
              persistence                 |-> Placed(213, 1),
              selfMatchPreventionType     |-> Placed(214, 1),
              member                      |-> Placed(215, 4),
              trader                      |-> Placed(219, 3),
              subMember                   |-> Placed(222, 1),
              crossId                     |-> Placed(223, 4),
              ccv                         |-> Placed(227, 20),
              orderSecurityCode           |-> Placed(247, 4),
              externalMember              |-> Placed(251, 4),
              riskReduction               |-> Placed(255, 1),
              secondaryOrderId2           |-> Placed(256, 4),
              entryDate2                  |-> Placed(260, 4),
              priority2                   |-> Placed(264, 4),
              price2                      |-> Placed(268, 8),
              displayQty2                 |-> Placed(276, 4),
              orderId2                    |-> Placed(280, 4),
              secondaryExecId2            |-> Placed(284, 4),
              orderQty2                   |-> Placed(288, 4),
              ordStatus2                  |-> Placed(292, 1),
              ccpCode2                    |-> Placed(293, 1),
              aggressorIndicator2         |-> Placed(294, 1),
              requestId2                  |-> Placed(295, 4),
              clientDataId2               |-> Placed(299, 2),
              algorithmicTradeIndicator2  |-> Placed(301, 1),
              clientId2                   |-> Placed(302, 4),
              account2                    |-> Placed(306, 5),
              deaFlag2                    |-> Placed(311, 1),
              decisorId2                  |-> Placed(312, 4),
              executorId2                 |-> Placed(316, 4),
              liquidityProvisionActivity2 |-> Placed(320, 1),
              giveInMember2               |-> Placed(321, 4),
              firmMnemonic2               |-> Placed(325, 10),
              allocText2                  |-> Placed(335, 18),
              lastCapacity2               |-> Placed(353, 1),
              selfMatchPreventionId2      |-> Placed(354, 2),
              persistence2                |-> Placed(356, 1),
              selfMatchPreventionType2    |-> Placed(357, 1),
              member2                     |-> Placed(358, 4),
              trader2                     |-> Placed(362, 3),
              subMember2                  |-> Placed(365, 1),
              crossId2                    |-> Placed(366, 4),
              ccv2                        |-> Placed(370, 20),
              orderSecurityCode2          |-> Placed(390, 4),
              externalMember2             |-> Placed(394, 4),
              riskReduction2              |-> Placed(398, 1) ]
    IN
    << [ value |-> first,
         sent  |-> Placed(1, 398) ],
       [ value |-> [first EXCEPT !.sequenceNumber = Paged(1, 4), !.securityCode = Paged(5, 4), !.transactionDateAndTime = Paged(9, 8), !.marketSegmentId = Paged(17, 4), !.tradingSessionId = Paged(21, 1), !.trdMatchId = Paged(22, 4), !.tradeType = Paged(26, 1), !.lastPx = Paged(27, 8), !.lastQty = Paged(35, 4), !.grossTradeAmt = Paged(39, 8), !.designation = Paged(47, 1), !.marketMechanism = Paged(48, 1), !.algoFlag = Paged(49, 1), !.transactionCategory = Paged(50, 1), !.strategyTrdMatchId = Paged(51, 4), !.lastChangeFlag = Paged(55, 1), !.bencRfptFlag = Paged(56, 1), !.tradePriceCondition = Paged(57, 1), !.preTradeTransparencyWaiver = Paged(58, 1), !.deferralWaiver = Paged(59, 1), !.postDeferralPublicationType = Paged(60, 1), !.publishDateAndTime = Paged(61, 8), !.tradeDate = Paged(69, 8), !.tradeSessionDate = Paged(77, 4), !.amendedTradeType = Paged(81, 1), !.execRefId = Paged(82, 4), !.amendedTradeDate = Paged(86, 4), !.broker = Paged(90, 4), !.brokerTrader = Paged(94, 3), !.brokerText = Paged(97, 15), !.cancelPreAmendment = Paged(112, 1), !.secondaryOrderId = Paged(113, 4), !.entryDate = Paged(117, 4), !.priority = Paged(121, 4), !.price = Paged(125, 8), !.displayQty = Paged(133, 4), !.orderId = Paged(137, 4), !.secondaryExecId = Paged(141, 4), !.orderQty = Paged(145, 4), !.ordStatus = Paged(149, 1), !.ccpCode = Paged(150, 1), !.aggressorIndicator = Paged(151, 1), !.requestId = Paged(152, 4), !.clientDataId = Paged(156, 2), !.algorithmicTradeIndicator = Paged(158, 1), !.clientId = Paged(159, 4), !.account = Paged(163, 5), !.deaFlag = Paged(168, 1), !.decisorId = Paged(169, 4), !.executorId = Paged(173, 4), !.liquidityProvisionActivity = Paged(177, 1), !.giveInMember = Paged(178, 4), !.firmMnemonic = Paged(182, 10), !.allocText = Paged(192, 18), !.lastCapacity = Paged(210, 1), !.selfMatchPreventionId = Paged(211, 2), !.persistence = Paged(213, 1), !.selfMatchPreventionType = Paged(214, 1), !.member = Paged(215, 4), !.trader = Paged(219, 3), !.subMember = Paged(222, 1), !.crossId = Paged(223, 4), !.ccv = Paged(227, 20), !.orderSecurityCode = Paged(247, 4), !.externalMember = Paged(251, 4), !.riskReduction = Paged(255, 1), !.secondaryOrderId2 = Paged(256, 4), !.entryDate2 = Paged(260, 4), !.priority2 = Paged(264, 4), !.price2 = Paged(268, 8), !.displayQty2 = Paged(276, 4), !.orderId2 = Paged(280, 4), !.secondaryExecId2 = Paged(284, 4), !.orderQty2 = Paged(288, 4), !.ordStatus2 = Paged(292, 1), !.ccpCode2 = Paged(293, 1), !.aggressorIndicator2 = Paged(294, 1), !.requestId2 = Paged(295, 4), !.clientDataId2 = Paged(299, 2), !.algorithmicTradeIndicator2 = Paged(301, 1), !.clientId2 = Paged(302, 4), !.account2 = Paged(306, 5), !.deaFlag2 = Paged(311, 1), !.decisorId2 = Paged(312, 4), !.executorId2 = Paged(316, 4), !.liquidityProvisionActivity2 = Paged(320, 1), !.giveInMember2 = Paged(321, 4), !.firmMnemonic2 = Paged(325, 10), !.allocText2 = Paged(335, 18), !.lastCapacity2 = Paged(353, 1), !.selfMatchPreventionId2 = Paged(354, 2), !.persistence2 = Paged(356, 1), !.selfMatchPreventionType2 = Paged(357, 1), !.member2 = Paged(358, 4), !.trader2 = Paged(362, 3), !.subMember2 = Paged(365, 1), !.crossId2 = Paged(366, 4), !.ccv2 = Paged(370, 20), !.orderSecurityCode2 = Paged(390, 4), !.externalMember2 = Paged(394, 4), !.riskReduction2 = Paged(398, 1)],
         sent  |-> Paged(1, 398) ] >>

(* Trade Trade Amendment Or Cancellation 2 Legs Private Information Message writes every byte where the model places it, and reads it from there *)
LayoutTradeTradeAmendmentOrCancellation2LegsPrivateInformationMessage ==
    \A at \in DOMAIN LaidTradeTradeAmendmentOrCancellation2LegsPrivateInformationMessage :
        LET laid == LaidTradeTradeAmendmentOrCancellation2LegsPrivateInformationMessage[at]
            read == DecodeTradeTradeAmendmentOrCancellation2LegsPrivateInformationMessage(laid.sent)
        IN  /\ EncodeTradeTradeAmendmentOrCancellation2LegsPrivateInformationMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Execution Private Information 1 Leg Buy Market Order Message laid out: what each field holds, and the bytes the model sends it as *)
LaidExecutionPrivateInformation1LegBuyMarketOrderMessage ==
    << [ value |-> [ sequenceNumber         |-> Placed(1, 4),
                     securityCode           |-> Placed(5, 4),
                     transactionDateAndTime |-> Placed(9, 8),
                     marketSegmentId        |-> Placed(17, 4),
                     tradingSessionId       |-> Placed(21, 1),
                     trdMatchId             |-> Placed(22, 4),
                     tradeType              |-> Placed(26, 1),
                     lastPx                 |-> Placed(27, 8),
                     lastQty                |-> Placed(35, 4),
                     grossTradeAmt          |-> Placed(39, 8),
                     designation            |-> Placed(47, 1),
                     marketMechanism        |-> Placed(48, 1),
                     algoFlag               |-> Placed(49, 1),
                     transactionCategory    |-> Placed(50, 1),
                     strategyTrdMatchId     |-> Placed(51, 4),
                     secondaryOrderId       |-> Placed(55, 4),
                     entryDate              |-> Placed(59, 4),
                     priority               |-> Placed(63, 4),
                     price                  |-> Placed(67, 8),
                     displayQty             |-> Placed(75, 4),
                     orderId                |-> Placed(79, 4),
                     secondaryExecId        |-> Placed(83, 4),
                     orderQty               |-> Placed(87, 4),
                     ordStatus              |-> Placed(91, 1),
                     ccpCode                |-> Placed(92, 1),
                     aggressorIndicator     |-> Placed(93, 1),
                     requestId              |-> Placed(94, 4),
                     clientDataId           |-> Placed(98, 2),
                     secondaryOrderId2      |-> Placed(100, 4),
                     entryDate2             |-> Placed(104, 4),
                     priority2              |-> Placed(108, 4),
                     price2                 |-> Placed(112, 8),
                     displayQty2            |-> Placed(120, 4),
                     retailClFlag2          |-> Placed(124, 1) ],
         sent  |-> Placed(1, 124) ] >>

(* Execution Private Information 1 Leg Buy Market Order Message writes every byte where the model places it, and reads it from there *)
LayoutExecutionPrivateInformation1LegBuyMarketOrderMessage ==
    \A at \in DOMAIN LaidExecutionPrivateInformation1LegBuyMarketOrderMessage :
        LET laid == LaidExecutionPrivateInformation1LegBuyMarketOrderMessage[at]
            read == DecodeExecutionPrivateInformation1LegBuyMarketOrderMessage(laid.sent)
        IN  /\ EncodeExecutionPrivateInformation1LegBuyMarketOrderMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Execution Private Information 1 Leg Sell Market Order Message laid out: what each field holds, and the bytes the model sends it as *)
LaidExecutionPrivateInformation1LegSellMarketOrderMessage ==
    << [ value |-> [ sequenceNumber         |-> Placed(1, 4),
                     securityCode           |-> Placed(5, 4),
                     transactionDateAndTime |-> Placed(9, 8),
                     marketSegmentId        |-> Placed(17, 4),
                     tradingSessionId       |-> Placed(21, 1),
                     trdMatchId             |-> Placed(22, 4),
                     tradeType              |-> Placed(26, 1),
                     lastPx                 |-> Placed(27, 8),
                     lastQty                |-> Placed(35, 4),
                     grossTradeAmt          |-> Placed(39, 8),
                     designation            |-> Placed(47, 1),
                     marketMechanism        |-> Placed(48, 1),
                     algoFlag               |-> Placed(49, 1),
                     transactionCategory    |-> Placed(50, 1),
                     strategyTrdMatchId     |-> Placed(51, 4),
                     secondaryOrderId       |-> Placed(55, 4),
                     entryDate              |-> Placed(59, 4),
                     priority               |-> Placed(63, 4),
                     price                  |-> Placed(67, 8),
                     displayQty             |-> Placed(75, 4),
                     retailClFlag           |-> Placed(79, 1),
                     secondaryOrderId2      |-> Placed(80, 4),
                     entryDate2             |-> Placed(84, 4),
                     priority2              |-> Placed(88, 4),
                     price2                 |-> Placed(92, 8),
                     displayQty2            |-> Placed(100, 4),
                     orderId2               |-> Placed(104, 4),
                     secondaryExecId2       |-> Placed(108, 4),
                     orderQty2              |-> Placed(112, 4),
                     ordStatus2             |-> Placed(116, 1),
                     ccpCode2               |-> Placed(117, 1),
                     aggressorIndicator2    |-> Placed(118, 1),
                     requestId2             |-> Placed(119, 4),
                     clientDataId2          |-> Placed(123, 2) ],
         sent  |-> Placed(1, 124) ] >>

(* Execution Private Information 1 Leg Sell Market Order Message writes every byte where the model places it, and reads it from there *)
LayoutExecutionPrivateInformation1LegSellMarketOrderMessage ==
    \A at \in DOMAIN LaidExecutionPrivateInformation1LegSellMarketOrderMessage :
        LET laid == LaidExecutionPrivateInformation1LegSellMarketOrderMessage[at]
            read == DecodeExecutionPrivateInformation1LegSellMarketOrderMessage(laid.sent)
        IN  /\ EncodeExecutionPrivateInformation1LegSellMarketOrderMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Message laid out: what each field holds, and the bytes the model sends it as *)
LaidMessage ==
    << [ value |-> [ payload |-> [tag |-> LogonResponseMessageCode, body |-> LaidLogonResponseMessage[1].value] ],
         sent  |-> <<29, 0, 8>> \o LaidLogonResponseMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> LogoutResponseMessageCode, body |-> LaidLogoutResponseMessage[1].value] ],
         sent  |-> <<8, 0, 11>> \o LaidLogoutResponseMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> HeartbeatMessageCode, body |-> LaidHeartbeatMessage[1].value] ],
         sent  |-> <<7, 0, 48>> \o LaidHeartbeatMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> NetworkStatusMessageCode, body |-> LaidNetworkStatusMessage[1].value] ],
         sent  |-> <<8, 0, 10>> \o LaidNetworkStatusMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> LogonMessageCode, body |-> LaidLogonMessage[1].value] ],
         sent  |-> <<56, 0, 65>> \o LaidLogonMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> LogoutMessageCode, body |-> [empty |-> 0]] ],
         sent  |-> <<3, 0, 53>> ],
       [ value |-> [ payload |-> [tag |-> RejectMessageCode, body |-> LaidRejectMessage[1].value] ],
         sent  |-> <<73, 0, 13>> \o LaidRejectMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> TradingSessionStatusMessageCode, body |-> LaidTradingSessionStatusMessage[1].value] ],
         sent  |-> <<18, 0, 104>> \o LaidTradingSessionStatusMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> NewsMessageCode, body |-> LaidNewsMessage[1].value] ],
         sent  |-> <<85, 0, 66>> \o LaidNewsMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> SecurityListCancellationReportMessageCode, body |-> LaidSecurityListCancellationReportMessage[1].value] ],
         sent  |-> <<53, 0, 120>> \o LaidSecurityListCancellationReportMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> StatisticsMessageCode, body |-> LaidStatisticsMessage[1].value] ],
         sent  |-> <<38, 0, 132>> \o LaidStatisticsMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> SecurityListMessageCode, body |-> LaidSecurityListMessage[1].value] ],
         sent  |-> <<204, 2, 121>> \o LaidSecurityListMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> SecurityListUpdateReportMessageCode, body |-> LaidSecurityListUpdateReportMessage[1].value] ],
         sent  |-> <<204, 2, 128>> \o LaidSecurityListUpdateReportMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> SecurityStatusMessageCode, body |-> LaidSecurityStatusMessage[1].value] ],
         sent  |-> <<37, 0, 102>> \o LaidSecurityStatusMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> FamilyStatusMessageCode, body |-> LaidFamilyStatusMessage[1].value] ],
         sent  |-> <<24, 0, 137>> \o LaidFamilyStatusMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> OrderBookClearMessageCode, body |-> LaidOrderBookClearMessage[1].value] ],
         sent  |-> <<19, 0, 129>> \o LaidOrderBookClearMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> OrderMarketPreTransparencyInformationMessageCode, body |-> LaidOrderMarketPreTransparencyInformationMessage[1].value] ],
         sent  |-> <<45, 0, 3>> \o LaidOrderMarketPreTransparencyInformationMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> QuoteMarketPreTransparencyInformationMessageCode, body |-> LaidQuoteMarketPreTransparencyInformationMessage[1].value] ],
         sent  |-> <<59, 0, 7>> \o LaidQuoteMarketPreTransparencyInformationMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> OrderCancellationMarketMemberMessageCode, body |-> LaidOrderCancellationMarketMemberMessage[1].value] ],
         sent  |-> <<27, 0, 1>> \o LaidOrderCancellationMarketMemberMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> QuoteCancellationMarketMemberMessageCode, body |-> LaidQuoteCancellationMarketMemberMessage[1].value] ],
         sent  |-> <<27, 0, 5>> \o LaidQuoteCancellationMarketMemberMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> TradeMarketPostTransparencyInformationTopOfBookMessageCode, body |-> LaidTradeMarketPostTransparencyInformationTopOfBookMessage[1].value] ],
         sent  |-> <<57, 0, 16>> \o LaidTradeMarketPostTransparencyInformationTopOfBookMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> TradeTradeAmendmentOrCancellationMessageCode, body |-> LaidTradeTradeAmendmentOrCancellationMessage[1].value] ],
         sent  |-> <<92, 0, 24>> \o LaidTradeTradeAmendmentOrCancellationMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> TradeMarketPostTransparencyInformationFullDepthMessageCode, body |-> LaidTradeMarketPostTransparencyInformationFullDepthMessage[1].value] ],
         sent  |-> <<107, 0, 17>> \o LaidTradeMarketPostTransparencyInformationFullDepthMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> IndicationOfInterestMessageCode, body |-> LaidIndicationOfInterestMessage[1].value] ],
         sent  |-> <<39, 0, 54>> \o LaidIndicationOfInterestMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> RfqMarketPreTransparencyInformationMessageCode, body |-> LaidRfqMarketPreTransparencyInformationMessage[1].value] ],
         sent  |-> <<192, 0, 133>> \o LaidRfqMarketPreTransparencyInformationMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> TopOfBookMessageCode, body |-> LaidTopOfBookMessage[1].value] ],
         sent  |-> <<49, 0, 130>> \o LaidTopOfBookMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> OrderAndQuoteClientDataMessageCode, body |-> LaidOrderAndQuoteClientDataMessage[1].value] ],
         sent  |-> <<81, 0, 111>> \o LaidOrderAndQuoteClientDataMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> DeltaProtectionParametersMessageCode, body |-> LaidDeltaProtectionParametersMessage[1].value] ],
         sent  |-> <<15, 0, 134>> \o LaidDeltaProtectionParametersMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> SimpleNewOrderMessageCode, body |-> LaidSimpleNewOrderMessage[1].value] ],
         sent  |-> <<31, 0, 68>> \o LaidSimpleNewOrderMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> SimpleNewOrderWithClientDataMessageCode, body |-> LaidSimpleNewOrderWithClientDataMessage[1].value] ],
         sent  |-> <<101, 0, 69>> \o LaidSimpleNewOrderWithClientDataMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> SimpleOrderModificationMessageCode, body |-> LaidSimpleOrderModificationMessage[1].value] ],
         sent  |-> <<30, 0, 71>> \o LaidSimpleOrderModificationMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> SimpleOrderModificationWithClientDataMessageCode, body |-> LaidSimpleOrderModificationWithClientDataMessage[1].value] ],
         sent  |-> <<100, 0, 72>> \o LaidSimpleOrderModificationWithClientDataMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> OrderCancellationRequestMessageCode, body |-> LaidOrderCancellationRequestMessage[1].value] ],
         sent  |-> <<15, 0, 70>> \o LaidOrderCancellationRequestMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> NewQuoteMessageCode, body |-> LaidNewQuoteMessage[1].value] ],
         sent  |-> <<37, 0, 83>> \o LaidNewQuoteMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> QuoteModificationRequestMessageCode, body |-> LaidQuoteModificationRequestMessage[1].value] ],
         sent  |-> <<29, 0, 97>> \o LaidQuoteModificationRequestMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> QuoteCancellationRequestMessageCode, body |-> LaidQuoteCancellationRequestMessage[1].value] ],
         sent  |-> <<13, 0, 90>> \o LaidQuoteCancellationRequestMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> MassOrderquoteCancellationMessageCode, body |-> LaidMassOrderquoteCancellationMessage[1].value] ],
         sent  |-> <<21, 0, 113>> \o LaidMassOrderquoteCancellationMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> OrderAndQuoteClientDataParametersAckNackMessageCode, body |-> LaidOrderAndQuoteClientDataParametersAckNackMessage[1].value] ],
         sent  |-> <<86, 0, 135>> \o LaidOrderAndQuoteClientDataParametersAckNackMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> DeltaProtectionParametersAckNackMessageCode, body |-> LaidDeltaProtectionParametersAckNackMessage[1].value] ],
         sent  |-> <<20, 0, 136>> \o LaidDeltaProtectionParametersAckNackMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> SimpleOrderStatusMessageCode, body |-> LaidSimpleOrderStatusMessage[1].value] ],
         sent  |-> <<65, 0, 2>> \o LaidSimpleOrderStatusMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> QuoteStatusMessageCode, body |-> LaidQuoteStatusMessage[1].value] ],
         sent  |-> <<95, 0, 6>> \o LaidQuoteStatusMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> OrderCancelRejectMessageCode, body |-> LaidOrderCancelRejectMessage[1].value] ],
         sent  |-> <<26, 0, 57>> \o LaidOrderCancelRejectMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> MassOrderquoteCancellationCompletionMessageCode, body |-> LaidMassOrderquoteCancellationCompletionMessage[1].value] ],
         sent  |-> <<21, 0, 114>> \o LaidMassOrderquoteCancellationCompletionMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> MassOrderquoteCancellationRejectMessageCode, body |-> LaidMassOrderquoteCancellationRejectMessage[1].value] ],
         sent  |-> <<17, 0, 115>> \o LaidMassOrderquoteCancellationRejectMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> BusinessMessageRejectMessageCode, body |-> LaidBusinessMessageRejectMessage[1].value] ],
         sent  |-> <<86, 0, 106>> \o LaidBusinessMessageRejectMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> ExecutionPrivateInformation2LegsMessageCode, body |-> LaidExecutionPrivateInformation2LegsMessage[1].value] ],
         sent  |-> <<147, 0, 23>> \o LaidExecutionPrivateInformation2LegsMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> TradeTradeAmendmentOrCancellation1LegBuyPrivateInformationMessageCode, body |-> LaidTradeTradeAmendmentOrCancellation1LegBuyPrivateInformationMessage[1].value] ],
         sent  |-> <<2, 1, 26>> \o LaidTradeTradeAmendmentOrCancellation1LegBuyPrivateInformationMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> TradeTradeAmendmentOrCancellation1LegSellPrivateInformationMessageCode, body |-> LaidTradeTradeAmendmentOrCancellation1LegSellPrivateInformationMessage[1].value] ],
         sent  |-> <<2, 1, 28>> \o LaidTradeTradeAmendmentOrCancellation1LegSellPrivateInformationMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> TradeTradeAmendmentOrCancellation2LegsPrivateInformationMessageCode, body |-> LaidTradeTradeAmendmentOrCancellation2LegsPrivateInformationMessage[1].value] ],
         sent  |-> <<145, 1, 30>> \o LaidTradeTradeAmendmentOrCancellation2LegsPrivateInformationMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> ExecutionPrivateInformation1LegBuyMarketOrderMessageCode, body |-> LaidExecutionPrivateInformation1LegBuyMarketOrderMessage[1].value] ],
         sent  |-> <<127, 0, 19>> \o LaidExecutionPrivateInformation1LegBuyMarketOrderMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> ExecutionPrivateInformation1LegSellMarketOrderMessageCode, body |-> LaidExecutionPrivateInformation1LegSellMarketOrderMessage[1].value] ],
         sent  |-> <<127, 0, 21>> \o LaidExecutionPrivateInformation1LegSellMarketOrderMessage[1].sent ] >>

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
    << [ value |-> [ message |-> <<LaidMessage[1].value, LaidMessage[2].value>> ],
         sent  |-> LaidMessage[1].sent \o LaidMessage[2].sent ] >>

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

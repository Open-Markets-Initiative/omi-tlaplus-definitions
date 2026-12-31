----------------- MODULE NseIx_OrderEntry_Nnf_v1_12_Client -----------------
(***************************************************************************)
(* National Stock Exchange of India Ltd Order Entry v1.12                  *)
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
(* Note: Ms Spd Leg Info is written as 2 slots, however many of them the   *)
(* count beside it says are in use.                                        *)
(*                                                                         *)
(* Note: Branch Limits is written as 2 slots, however many of them the     *)
(* count beside it says are in use.                                        *)
(*                                                                         *)
(* Note: User Limits is written as 2 slots, however many of them the count *)
(* beside it says are in use.                                              *)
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
(* Sign On Request In Message: 174 bytes                                   *)
(***************************************************************************)

SignOnRequestInMessage ==
    [ userId                    : Sample(4),
      password                  : Sample(8),
      newPassword               : Sample(8),
      traderName                : Sample(26),
      lastPasswordChangeDate    : Sample(4),
      brokerId                  : Sample(5),
      reserved1                 : Sample(1),
      branchId                  : Sample(2),
      versionNumber             : Sample(4),
      batch2StartTime           : Sample(4),
      hostSwitchContext         : Sample(1),
      colour                    : Sample(50),
      secondReserved1           : Sample(1),
      userType                  : Sample(2),
      sequenceNumber            : Sample(8),
      wsClassName               : Sample(14),
      brokerStatus              : Sample(1),
      thirdReserved1            : Sample(1),
      stBrokerEligibilityPerMkt : Sample(2),
      memberType                : Sample(2),
      clearingStatus            : Sample(1),
      brokerName                : Sample(25) ]

EncodeSignOnRequestInMessage(message) ==
    message.userId
        \o message.password
        \o message.newPassword
        \o message.traderName
        \o message.lastPasswordChangeDate
        \o message.brokerId
        \o message.reserved1
        \o message.branchId
        \o message.versionNumber
        \o message.batch2StartTime
        \o message.hostSwitchContext
        \o message.colour
        \o message.secondReserved1
        \o message.userType
        \o message.sequenceNumber
        \o message.wsClassName
        \o message.brokerStatus
        \o message.thirdReserved1
        \o message.stBrokerEligibilityPerMkt
        \o message.memberType
        \o message.clearingStatus
        \o message.brokerName

DecodeSignOnRequestInMessage(bytes) ==
    LET userId == ReadBytes(bytes, 4) IN IF ~userId.ok THEN Fail ELSE
    LET password == ReadBytes(userId.rest, 8) IN IF ~password.ok THEN Fail ELSE
    LET newPassword == ReadBytes(password.rest, 8) IN IF ~newPassword.ok THEN Fail ELSE
    LET traderName == ReadBytes(newPassword.rest, 26) IN IF ~traderName.ok THEN Fail ELSE
    LET lastPasswordChangeDate == ReadBytes(traderName.rest, 4) IN IF ~lastPasswordChangeDate.ok THEN Fail ELSE
    LET brokerId == ReadBytes(lastPasswordChangeDate.rest, 5) IN IF ~brokerId.ok THEN Fail ELSE
    LET reserved1 == ReadBytes(brokerId.rest, 1) IN IF ~reserved1.ok THEN Fail ELSE
    LET branchId == ReadBytes(reserved1.rest, 2) IN IF ~branchId.ok THEN Fail ELSE
    LET versionNumber == ReadBytes(branchId.rest, 4) IN IF ~versionNumber.ok THEN Fail ELSE
    LET batch2StartTime == ReadBytes(versionNumber.rest, 4) IN IF ~batch2StartTime.ok THEN Fail ELSE
    LET hostSwitchContext == ReadBytes(batch2StartTime.rest, 1) IN IF ~hostSwitchContext.ok THEN Fail ELSE
    LET colour == ReadBytes(hostSwitchContext.rest, 50) IN IF ~colour.ok THEN Fail ELSE
    LET secondReserved1 == ReadBytes(colour.rest, 1) IN IF ~secondReserved1.ok THEN Fail ELSE
    LET userType == ReadBytes(secondReserved1.rest, 2) IN IF ~userType.ok THEN Fail ELSE
    LET sequenceNumber == ReadBytes(userType.rest, 8) IN IF ~sequenceNumber.ok THEN Fail ELSE
    LET wsClassName == ReadBytes(sequenceNumber.rest, 14) IN IF ~wsClassName.ok THEN Fail ELSE
    LET brokerStatus == ReadBytes(wsClassName.rest, 1) IN IF ~brokerStatus.ok THEN Fail ELSE
    LET thirdReserved1 == ReadBytes(brokerStatus.rest, 1) IN IF ~thirdReserved1.ok THEN Fail ELSE
    LET stBrokerEligibilityPerMkt == ReadBytes(thirdReserved1.rest, 2) IN IF ~stBrokerEligibilityPerMkt.ok THEN Fail ELSE
    LET memberType == ReadBytes(stBrokerEligibilityPerMkt.rest, 2) IN IF ~memberType.ok THEN Fail ELSE
    LET clearingStatus == ReadBytes(memberType.rest, 1) IN IF ~clearingStatus.ok THEN Fail ELSE
    LET brokerName == ReadBytes(clearingStatus.rest, 25) IN IF ~brokerName.ok THEN Fail ELSE
    Ok([ userId                    |-> userId.value,
         password                  |-> password.value,
         newPassword               |-> newPassword.value,
         traderName                |-> traderName.value,
         lastPasswordChangeDate    |-> lastPasswordChangeDate.value,
         brokerId                  |-> brokerId.value,
         reserved1                 |-> reserved1.value,
         branchId                  |-> branchId.value,
         versionNumber             |-> versionNumber.value,
         batch2StartTime           |-> batch2StartTime.value,
         hostSwitchContext         |-> hostSwitchContext.value,
         colour                    |-> colour.value,
         secondReserved1           |-> secondReserved1.value,
         userType                  |-> userType.value,
         sequenceNumber            |-> sequenceNumber.value,
         wsClassName               |-> wsClassName.value,
         brokerStatus              |-> brokerStatus.value,
         thirdReserved1            |-> thirdReserved1.value,
         stBrokerEligibilityPerMkt |-> stBrokerEligibilityPerMkt.value,
         memberType                |-> memberType.value,
         clearingStatus            |-> clearingStatus.value,
         brokerName                |-> brokerName.value ], brokerName.rest)

ZeroSignOnRequestInMessage ==
    [ userId                    |-> [i \in 1 .. 4 |-> 0],
      password                  |-> [i \in 1 .. 8 |-> 0],
      newPassword               |-> [i \in 1 .. 8 |-> 0],
      traderName                |-> [i \in 1 .. 26 |-> 0],
      lastPasswordChangeDate    |-> [i \in 1 .. 4 |-> 0],
      brokerId                  |-> [i \in 1 .. 5 |-> 0],
      reserved1                 |-> [i \in 1 .. 1 |-> 0],
      branchId                  |-> [i \in 1 .. 2 |-> 0],
      versionNumber             |-> [i \in 1 .. 4 |-> 0],
      batch2StartTime           |-> [i \in 1 .. 4 |-> 0],
      hostSwitchContext         |-> [i \in 1 .. 1 |-> 0],
      colour                    |-> [i \in 1 .. 50 |-> 0],
      secondReserved1           |-> [i \in 1 .. 1 |-> 0],
      userType                  |-> [i \in 1 .. 2 |-> 0],
      sequenceNumber            |-> [i \in 1 .. 8 |-> 0],
      wsClassName               |-> [i \in 1 .. 14 |-> 0],
      brokerStatus              |-> [i \in 1 .. 1 |-> 0],
      thirdReserved1            |-> [i \in 1 .. 1 |-> 0],
      stBrokerEligibilityPerMkt |-> [i \in 1 .. 2 |-> 0],
      memberType                |-> [i \in 1 .. 2 |-> 0],
      clearingStatus            |-> [i \in 1 .. 1 |-> 0],
      brokerName                |-> [i \in 1 .. 25 |-> 0] ]

(* Sign On Request In Message at zero, then each field in turn at the values it is checked at *)
CheckedSignOnRequestInMessage ==
    { ZeroSignOnRequestInMessage }
        \cup { [ZeroSignOnRequestInMessage EXCEPT !.userId = one] : one \in Sample(4) }
        \cup { [ZeroSignOnRequestInMessage EXCEPT !.password = one] : one \in Sample(8) }
        \cup { [ZeroSignOnRequestInMessage EXCEPT !.newPassword = one] : one \in Sample(8) }
        \cup { [ZeroSignOnRequestInMessage EXCEPT !.traderName = one] : one \in Sample(26) }
        \cup { [ZeroSignOnRequestInMessage EXCEPT !.lastPasswordChangeDate = one] : one \in Sample(4) }
        \cup { [ZeroSignOnRequestInMessage EXCEPT !.brokerId = one] : one \in Sample(5) }
        \cup { [ZeroSignOnRequestInMessage EXCEPT !.reserved1 = one] : one \in Sample(1) }
        \cup { [ZeroSignOnRequestInMessage EXCEPT !.branchId = one] : one \in Sample(2) }
        \cup { [ZeroSignOnRequestInMessage EXCEPT !.versionNumber = one] : one \in Sample(4) }
        \cup { [ZeroSignOnRequestInMessage EXCEPT !.batch2StartTime = one] : one \in Sample(4) }
        \cup { [ZeroSignOnRequestInMessage EXCEPT !.hostSwitchContext = one] : one \in Sample(1) }
        \cup { [ZeroSignOnRequestInMessage EXCEPT !.colour = one] : one \in Sample(50) }
        \cup { [ZeroSignOnRequestInMessage EXCEPT !.secondReserved1 = one] : one \in Sample(1) }
        \cup { [ZeroSignOnRequestInMessage EXCEPT !.userType = one] : one \in Sample(2) }
        \cup { [ZeroSignOnRequestInMessage EXCEPT !.sequenceNumber = one] : one \in Sample(8) }
        \cup { [ZeroSignOnRequestInMessage EXCEPT !.wsClassName = one] : one \in Sample(14) }
        \cup { [ZeroSignOnRequestInMessage EXCEPT !.brokerStatus = one] : one \in Sample(1) }
        \cup { [ZeroSignOnRequestInMessage EXCEPT !.thirdReserved1 = one] : one \in Sample(1) }
        \cup { [ZeroSignOnRequestInMessage EXCEPT !.stBrokerEligibilityPerMkt = one] : one \in Sample(2) }
        \cup { [ZeroSignOnRequestInMessage EXCEPT !.memberType = one] : one \in Sample(2) }
        \cup { [ZeroSignOnRequestInMessage EXCEPT !.clearingStatus = one] : one \in Sample(1) }
        \cup { [ZeroSignOnRequestInMessage EXCEPT !.brokerName = one] : one \in Sample(25) }

(***************************************************************************)
(* System Information In Message: 4 bytes                                  *)
(***************************************************************************)

SystemInformationInMessage ==
    [ lastUpdatePortfolioTime : Sample(4) ]

EncodeSystemInformationInMessage(message) ==
    message.lastUpdatePortfolioTime

DecodeSystemInformationInMessage(bytes) ==
    LET lastUpdatePortfolioTime == ReadBytes(bytes, 4) IN IF ~lastUpdatePortfolioTime.ok THEN Fail ELSE
    Ok([ lastUpdatePortfolioTime |-> lastUpdatePortfolioTime.value ], lastUpdatePortfolioTime.rest)

ZeroSystemInformationInMessage ==
    [ lastUpdatePortfolioTime |-> [i \in 1 .. 4 |-> 0] ]

(* System Information In Message at zero, then each field in turn at the values it is checked at *)
CheckedSystemInformationInMessage ==
    { ZeroSystemInformationInMessage }
        \cup { [ZeroSystemInformationInMessage EXCEPT !.lastUpdatePortfolioTime = one] : one \in Sample(4) }

(***************************************************************************)
(* St Market Status: 8 bytes                                               *)
(***************************************************************************)

StMarketStatus ==
    [ normal  : Sample(2),
      oddlot  : Sample(2),
      spot    : Sample(2),
      auction : Sample(2) ]

EncodeStMarketStatus(message) ==
    message.normal
        \o message.oddlot
        \o message.spot
        \o message.auction

DecodeStMarketStatus(bytes) ==
    LET normal == ReadBytes(bytes, 2) IN IF ~normal.ok THEN Fail ELSE
    LET oddlot == ReadBytes(normal.rest, 2) IN IF ~oddlot.ok THEN Fail ELSE
    LET spot == ReadBytes(oddlot.rest, 2) IN IF ~spot.ok THEN Fail ELSE
    LET auction == ReadBytes(spot.rest, 2) IN IF ~auction.ok THEN Fail ELSE
    Ok([ normal  |-> normal.value,
         oddlot  |-> oddlot.value,
         spot    |-> spot.value,
         auction |-> auction.value ], auction.rest)

ZeroStMarketStatus ==
    [ normal  |-> [i \in 1 .. 2 |-> 0],
      oddlot  |-> [i \in 1 .. 2 |-> 0],
      spot    |-> [i \in 1 .. 2 |-> 0],
      auction |-> [i \in 1 .. 2 |-> 0] ]

(* St Market Status at zero, then each field in turn at the values it is checked at *)
CheckedStMarketStatus ==
    { ZeroStMarketStatus }
        \cup { [ZeroStMarketStatus EXCEPT !.normal = one] : one \in Sample(2) }
        \cup { [ZeroStMarketStatus EXCEPT !.oddlot = one] : one \in Sample(2) }
        \cup { [ZeroStMarketStatus EXCEPT !.spot = one] : one \in Sample(2) }
        \cup { [ZeroStMarketStatus EXCEPT !.auction = one] : one \in Sample(2) }

(***************************************************************************)
(* St Ex Market Status: 8 bytes                                            *)
(***************************************************************************)

StExMarketStatus ==
    [ normal  : Sample(2),
      oddlot  : Sample(2),
      spot    : Sample(2),
      auction : Sample(2) ]

EncodeStExMarketStatus(message) ==
    message.normal
        \o message.oddlot
        \o message.spot
        \o message.auction

DecodeStExMarketStatus(bytes) ==
    LET normal == ReadBytes(bytes, 2) IN IF ~normal.ok THEN Fail ELSE
    LET oddlot == ReadBytes(normal.rest, 2) IN IF ~oddlot.ok THEN Fail ELSE
    LET spot == ReadBytes(oddlot.rest, 2) IN IF ~spot.ok THEN Fail ELSE
    LET auction == ReadBytes(spot.rest, 2) IN IF ~auction.ok THEN Fail ELSE
    Ok([ normal  |-> normal.value,
         oddlot  |-> oddlot.value,
         spot    |-> spot.value,
         auction |-> auction.value ], auction.rest)

ZeroStExMarketStatus ==
    [ normal  |-> [i \in 1 .. 2 |-> 0],
      oddlot  |-> [i \in 1 .. 2 |-> 0],
      spot    |-> [i \in 1 .. 2 |-> 0],
      auction |-> [i \in 1 .. 2 |-> 0] ]

(* St Ex Market Status at zero, then each field in turn at the values it is checked at *)
CheckedStExMarketStatus ==
    { ZeroStExMarketStatus }
        \cup { [ZeroStExMarketStatus EXCEPT !.normal = one] : one \in Sample(2) }
        \cup { [ZeroStExMarketStatus EXCEPT !.oddlot = one] : one \in Sample(2) }
        \cup { [ZeroStExMarketStatus EXCEPT !.spot = one] : one \in Sample(2) }
        \cup { [ZeroStExMarketStatus EXCEPT !.auction = one] : one \in Sample(2) }

(***************************************************************************)
(* St Pl Market Status: 8 bytes                                            *)
(***************************************************************************)

StPlMarketStatus ==
    [ normal  : Sample(2),
      oddlot  : Sample(2),
      spot    : Sample(2),
      auction : Sample(2) ]

EncodeStPlMarketStatus(message) ==
    message.normal
        \o message.oddlot
        \o message.spot
        \o message.auction

DecodeStPlMarketStatus(bytes) ==
    LET normal == ReadBytes(bytes, 2) IN IF ~normal.ok THEN Fail ELSE
    LET oddlot == ReadBytes(normal.rest, 2) IN IF ~oddlot.ok THEN Fail ELSE
    LET spot == ReadBytes(oddlot.rest, 2) IN IF ~spot.ok THEN Fail ELSE
    LET auction == ReadBytes(spot.rest, 2) IN IF ~auction.ok THEN Fail ELSE
    Ok([ normal  |-> normal.value,
         oddlot  |-> oddlot.value,
         spot    |-> spot.value,
         auction |-> auction.value ], auction.rest)

ZeroStPlMarketStatus ==
    [ normal  |-> [i \in 1 .. 2 |-> 0],
      oddlot  |-> [i \in 1 .. 2 |-> 0],
      spot    |-> [i \in 1 .. 2 |-> 0],
      auction |-> [i \in 1 .. 2 |-> 0] ]

(* St Pl Market Status at zero, then each field in turn at the values it is checked at *)
CheckedStPlMarketStatus ==
    { ZeroStPlMarketStatus }
        \cup { [ZeroStPlMarketStatus EXCEPT !.normal = one] : one \in Sample(2) }
        \cup { [ZeroStPlMarketStatus EXCEPT !.oddlot = one] : one \in Sample(2) }
        \cup { [ZeroStPlMarketStatus EXCEPT !.spot = one] : one \in Sample(2) }
        \cup { [ZeroStPlMarketStatus EXCEPT !.auction = one] : one \in Sample(2) }

(***************************************************************************)
(* Update Local Database In Message: 42 bytes                              *)
(***************************************************************************)

UpdateLocalDatabaseInMessage ==
    [ lastUpdateSecurityTime    : Sample(4),
      lastUpdateParticipantTime : Sample(4),
      lastUpdateInstrumentTime  : Sample(4),
      lastUpdateIndexTime       : Sample(4),
      requestForOpenOrders      : Sample(1),
      cFiller                   : Sample(1),
      stMarketStatus            : StMarketStatus,
      stExMarketStatus          : StExMarketStatus,
      stPlMarketStatus          : StPlMarketStatus ]

EncodeUpdateLocalDatabaseInMessage(message) ==
    message.lastUpdateSecurityTime
        \o message.lastUpdateParticipantTime
        \o message.lastUpdateInstrumentTime
        \o message.lastUpdateIndexTime
        \o message.requestForOpenOrders
        \o message.cFiller
        \o EncodeStMarketStatus(message.stMarketStatus)
        \o EncodeStExMarketStatus(message.stExMarketStatus)
        \o EncodeStPlMarketStatus(message.stPlMarketStatus)

DecodeUpdateLocalDatabaseInMessage(bytes) ==
    LET lastUpdateSecurityTime == ReadBytes(bytes, 4) IN IF ~lastUpdateSecurityTime.ok THEN Fail ELSE
    LET lastUpdateParticipantTime == ReadBytes(lastUpdateSecurityTime.rest, 4) IN IF ~lastUpdateParticipantTime.ok THEN Fail ELSE
    LET lastUpdateInstrumentTime == ReadBytes(lastUpdateParticipantTime.rest, 4) IN IF ~lastUpdateInstrumentTime.ok THEN Fail ELSE
    LET lastUpdateIndexTime == ReadBytes(lastUpdateInstrumentTime.rest, 4) IN IF ~lastUpdateIndexTime.ok THEN Fail ELSE
    LET requestForOpenOrders == ReadBytes(lastUpdateIndexTime.rest, 1) IN IF ~requestForOpenOrders.ok THEN Fail ELSE
    LET cFiller == ReadBytes(requestForOpenOrders.rest, 1) IN IF ~cFiller.ok THEN Fail ELSE
    LET stMarketStatus == DecodeStMarketStatus(cFiller.rest) IN IF ~stMarketStatus.ok THEN Fail ELSE
    LET stExMarketStatus == DecodeStExMarketStatus(stMarketStatus.rest) IN IF ~stExMarketStatus.ok THEN Fail ELSE
    LET stPlMarketStatus == DecodeStPlMarketStatus(stExMarketStatus.rest) IN IF ~stPlMarketStatus.ok THEN Fail ELSE
    Ok([ lastUpdateSecurityTime    |-> lastUpdateSecurityTime.value,
         lastUpdateParticipantTime |-> lastUpdateParticipantTime.value,
         lastUpdateInstrumentTime  |-> lastUpdateInstrumentTime.value,
         lastUpdateIndexTime       |-> lastUpdateIndexTime.value,
         requestForOpenOrders      |-> requestForOpenOrders.value,
         cFiller                   |-> cFiller.value,
         stMarketStatus            |-> stMarketStatus.value,
         stExMarketStatus          |-> stExMarketStatus.value,
         stPlMarketStatus          |-> stPlMarketStatus.value ], stPlMarketStatus.rest)

ZeroUpdateLocalDatabaseInMessage ==
    [ lastUpdateSecurityTime    |-> [i \in 1 .. 4 |-> 0],
      lastUpdateParticipantTime |-> [i \in 1 .. 4 |-> 0],
      lastUpdateInstrumentTime  |-> [i \in 1 .. 4 |-> 0],
      lastUpdateIndexTime       |-> [i \in 1 .. 4 |-> 0],
      requestForOpenOrders      |-> [i \in 1 .. 1 |-> 0],
      cFiller                   |-> [i \in 1 .. 1 |-> 0],
      stMarketStatus            |-> ZeroStMarketStatus,
      stExMarketStatus          |-> ZeroStExMarketStatus,
      stPlMarketStatus          |-> ZeroStPlMarketStatus ]

(* Update Local Database In Message at zero, then each field in turn at the values it is checked at *)
CheckedUpdateLocalDatabaseInMessage ==
    { ZeroUpdateLocalDatabaseInMessage }
        \cup { [ZeroUpdateLocalDatabaseInMessage EXCEPT !.lastUpdateSecurityTime = one] : one \in Sample(4) }
        \cup { [ZeroUpdateLocalDatabaseInMessage EXCEPT !.lastUpdateParticipantTime = one] : one \in Sample(4) }
        \cup { [ZeroUpdateLocalDatabaseInMessage EXCEPT !.lastUpdateInstrumentTime = one] : one \in Sample(4) }
        \cup { [ZeroUpdateLocalDatabaseInMessage EXCEPT !.lastUpdateIndexTime = one] : one \in Sample(4) }
        \cup { [ZeroUpdateLocalDatabaseInMessage EXCEPT !.requestForOpenOrders = one] : one \in Sample(1) }
        \cup { [ZeroUpdateLocalDatabaseInMessage EXCEPT !.cFiller = one] : one \in Sample(1) }
        \cup { [ZeroUpdateLocalDatabaseInMessage EXCEPT !.stMarketStatus = one] : one \in CheckedStMarketStatus }
        \cup { [ZeroUpdateLocalDatabaseInMessage EXCEPT !.stExMarketStatus = one] : one \in CheckedStExMarketStatus }
        \cup { [ZeroUpdateLocalDatabaseInMessage EXCEPT !.stPlMarketStatus = one] : one \in CheckedStPlMarketStatus }

(***************************************************************************)
(* Download Request Message: 8 bytes                                       *)
(***************************************************************************)

DownloadRequestMessage ==
    [ sequenceNumber : Sample(8) ]

EncodeDownloadRequestMessage(message) ==
    message.sequenceNumber

DecodeDownloadRequestMessage(bytes) ==
    LET sequenceNumber == ReadBytes(bytes, 8) IN IF ~sequenceNumber.ok THEN Fail ELSE
    Ok([ sequenceNumber |-> sequenceNumber.value ], sequenceNumber.rest)

ZeroDownloadRequestMessage ==
    [ sequenceNumber |-> [i \in 1 .. 8 |-> 0] ]

(* Download Request Message at zero, then each field in turn at the values it is checked at *)
CheckedDownloadRequestMessage ==
    { ZeroDownloadRequestMessage }
        \cup { [ZeroDownloadRequestMessage EXCEPT !.sequenceNumber = one] : one \in Sample(8) }

(***************************************************************************)
(* Contract Desc: 28 bytes                                                 *)
(***************************************************************************)

ContractDesc ==
    [ instrumentName : Sample(6),
      symbol         : Sample(10),
      expiryDate     : Sample(4),
      strikePrice    : Sample(4),
      optionType     : Sample(2),
      caLevel        : Sample(2) ]

EncodeContractDesc(message) ==
    message.instrumentName
        \o message.symbol
        \o message.expiryDate
        \o message.strikePrice
        \o message.optionType
        \o message.caLevel

DecodeContractDesc(bytes) ==
    LET instrumentName == ReadBytes(bytes, 6) IN IF ~instrumentName.ok THEN Fail ELSE
    LET symbol == ReadBytes(instrumentName.rest, 10) IN IF ~symbol.ok THEN Fail ELSE
    LET expiryDate == ReadBytes(symbol.rest, 4) IN IF ~expiryDate.ok THEN Fail ELSE
    LET strikePrice == ReadBytes(expiryDate.rest, 4) IN IF ~strikePrice.ok THEN Fail ELSE
    LET optionType == ReadBytes(strikePrice.rest, 2) IN IF ~optionType.ok THEN Fail ELSE
    LET caLevel == ReadBytes(optionType.rest, 2) IN IF ~caLevel.ok THEN Fail ELSE
    Ok([ instrumentName |-> instrumentName.value,
         symbol         |-> symbol.value,
         expiryDate     |-> expiryDate.value,
         strikePrice    |-> strikePrice.value,
         optionType     |-> optionType.value,
         caLevel        |-> caLevel.value ], caLevel.rest)

ZeroContractDesc ==
    [ instrumentName |-> [i \in 1 .. 6 |-> 0],
      symbol         |-> [i \in 1 .. 10 |-> 0],
      expiryDate     |-> [i \in 1 .. 4 |-> 0],
      strikePrice    |-> [i \in 1 .. 4 |-> 0],
      optionType     |-> [i \in 1 .. 2 |-> 0],
      caLevel        |-> [i \in 1 .. 2 |-> 0] ]

(* Contract Desc at zero, then each field in turn at the values it is checked at *)
CheckedContractDesc ==
    { ZeroContractDesc }
        \cup { [ZeroContractDesc EXCEPT !.instrumentName = one] : one \in Sample(6) }
        \cup { [ZeroContractDesc EXCEPT !.symbol = one] : one \in Sample(10) }
        \cup { [ZeroContractDesc EXCEPT !.expiryDate = one] : one \in Sample(4) }
        \cup { [ZeroContractDesc EXCEPT !.strikePrice = one] : one \in Sample(4) }
        \cup { [ZeroContractDesc EXCEPT !.optionType = one] : one \in Sample(2) }
        \cup { [ZeroContractDesc EXCEPT !.caLevel = one] : one \in Sample(2) }

(***************************************************************************)
(* Order Entry Body: 276 bytes                                             *)
(***************************************************************************)

OrderEntryBody ==
    [ participantType          : Sample(1),
      reserved1                : Sample(1),
      competitorPeriod         : Sample(2),
      solicitorPeriod          : Sample(2),
      modifiedCancelledBy      : Sample(1),
      secondReserved1          : Sample(1),
      reasonCode               : Sample(2),
      reserved4                : Sample(4),
      tokenNo                  : Sample(4),
      contractDesc             : ContractDesc,
      counterPartyBrokerId     : Sample(5),
      thirdReserved1           : Sample(1),
      reserved2                : Sample(2),
      closeoutFlag             : Sample(1),
      fourthReserved1          : Sample(1),
      orderType                : Sample(2),
      orderNumber              : Sample(8),
      accountNumber            : Sample(10),
      bookType                 : Sample(2),
      buySellIndicator         : Sample(2),
      disclosedVolume          : Sample(4),
      disclosedVolumeRemaining : Sample(4),
      totalVolumeRemaining     : Sample(4),
      volume                   : Sample(4),
      volumeFilledToday        : Sample(4),
      price                    : Sample(4),
      triggerPrice             : Sample(4),
      goodTillDate             : Sample(4),
      entryDateTime            : Sample(4),
      minimumFillAonVolume     : Sample(4),
      lastModified             : Sample(4),
      stOrderFlags             : Sample(2),
      branchId                 : Sample(2),
      traderId                 : Sample(4),
      brokerId                 : Sample(5),
      cOrdFiller               : Sample(24),
      openClose                : Sample(1),
      settlor                  : Sample(12),
      proClientIndicator       : Sample(2),
      settlementPeriod         : Sample(2),
      additionalOrderFlags     : Sample(1),
      giveupFlag               : Sample(1),
      reference                : Sample(4),
      nnfField                 : Sample(8),
      mktReplay                : Sample(8),
      echoBack                 : Sample(16),
      lastActivityReference    : Sample(8),
      reserved52               : Sample(52) ]

EncodeOrderEntryBody(message) ==
    message.participantType
        \o message.reserved1
        \o message.competitorPeriod
        \o message.solicitorPeriod
        \o message.modifiedCancelledBy
        \o message.secondReserved1
        \o message.reasonCode
        \o message.reserved4
        \o message.tokenNo
        \o EncodeContractDesc(message.contractDesc)
        \o message.counterPartyBrokerId
        \o message.thirdReserved1
        \o message.reserved2
        \o message.closeoutFlag
        \o message.fourthReserved1
        \o message.orderType
        \o message.orderNumber
        \o message.accountNumber
        \o message.bookType
        \o message.buySellIndicator
        \o message.disclosedVolume
        \o message.disclosedVolumeRemaining
        \o message.totalVolumeRemaining
        \o message.volume
        \o message.volumeFilledToday
        \o message.price
        \o message.triggerPrice
        \o message.goodTillDate
        \o message.entryDateTime
        \o message.minimumFillAonVolume
        \o message.lastModified
        \o message.stOrderFlags
        \o message.branchId
        \o message.traderId
        \o message.brokerId
        \o message.cOrdFiller
        \o message.openClose
        \o message.settlor
        \o message.proClientIndicator
        \o message.settlementPeriod
        \o message.additionalOrderFlags
        \o message.giveupFlag
        \o message.reference
        \o message.nnfField
        \o message.mktReplay
        \o message.echoBack
        \o message.lastActivityReference
        \o message.reserved52

DecodeOrderEntryBody(bytes) ==
    LET participantType == ReadBytes(bytes, 1) IN IF ~participantType.ok THEN Fail ELSE
    LET reserved1 == ReadBytes(participantType.rest, 1) IN IF ~reserved1.ok THEN Fail ELSE
    LET competitorPeriod == ReadBytes(reserved1.rest, 2) IN IF ~competitorPeriod.ok THEN Fail ELSE
    LET solicitorPeriod == ReadBytes(competitorPeriod.rest, 2) IN IF ~solicitorPeriod.ok THEN Fail ELSE
    LET modifiedCancelledBy == ReadBytes(solicitorPeriod.rest, 1) IN IF ~modifiedCancelledBy.ok THEN Fail ELSE
    LET secondReserved1 == ReadBytes(modifiedCancelledBy.rest, 1) IN IF ~secondReserved1.ok THEN Fail ELSE
    LET reasonCode == ReadBytes(secondReserved1.rest, 2) IN IF ~reasonCode.ok THEN Fail ELSE
    LET reserved4 == ReadBytes(reasonCode.rest, 4) IN IF ~reserved4.ok THEN Fail ELSE
    LET tokenNo == ReadBytes(reserved4.rest, 4) IN IF ~tokenNo.ok THEN Fail ELSE
    LET contractDesc == DecodeContractDesc(tokenNo.rest) IN IF ~contractDesc.ok THEN Fail ELSE
    LET counterPartyBrokerId == ReadBytes(contractDesc.rest, 5) IN IF ~counterPartyBrokerId.ok THEN Fail ELSE
    LET thirdReserved1 == ReadBytes(counterPartyBrokerId.rest, 1) IN IF ~thirdReserved1.ok THEN Fail ELSE
    LET reserved2 == ReadBytes(thirdReserved1.rest, 2) IN IF ~reserved2.ok THEN Fail ELSE
    LET closeoutFlag == ReadBytes(reserved2.rest, 1) IN IF ~closeoutFlag.ok THEN Fail ELSE
    LET fourthReserved1 == ReadBytes(closeoutFlag.rest, 1) IN IF ~fourthReserved1.ok THEN Fail ELSE
    LET orderType == ReadBytes(fourthReserved1.rest, 2) IN IF ~orderType.ok THEN Fail ELSE
    LET orderNumber == ReadBytes(orderType.rest, 8) IN IF ~orderNumber.ok THEN Fail ELSE
    LET accountNumber == ReadBytes(orderNumber.rest, 10) IN IF ~accountNumber.ok THEN Fail ELSE
    LET bookType == ReadBytes(accountNumber.rest, 2) IN IF ~bookType.ok THEN Fail ELSE
    LET buySellIndicator == ReadBytes(bookType.rest, 2) IN IF ~buySellIndicator.ok THEN Fail ELSE
    LET disclosedVolume == ReadBytes(buySellIndicator.rest, 4) IN IF ~disclosedVolume.ok THEN Fail ELSE
    LET disclosedVolumeRemaining == ReadBytes(disclosedVolume.rest, 4) IN IF ~disclosedVolumeRemaining.ok THEN Fail ELSE
    LET totalVolumeRemaining == ReadBytes(disclosedVolumeRemaining.rest, 4) IN IF ~totalVolumeRemaining.ok THEN Fail ELSE
    LET volume == ReadBytes(totalVolumeRemaining.rest, 4) IN IF ~volume.ok THEN Fail ELSE
    LET volumeFilledToday == ReadBytes(volume.rest, 4) IN IF ~volumeFilledToday.ok THEN Fail ELSE
    LET price == ReadBytes(volumeFilledToday.rest, 4) IN IF ~price.ok THEN Fail ELSE
    LET triggerPrice == ReadBytes(price.rest, 4) IN IF ~triggerPrice.ok THEN Fail ELSE
    LET goodTillDate == ReadBytes(triggerPrice.rest, 4) IN IF ~goodTillDate.ok THEN Fail ELSE
    LET entryDateTime == ReadBytes(goodTillDate.rest, 4) IN IF ~entryDateTime.ok THEN Fail ELSE
    LET minimumFillAonVolume == ReadBytes(entryDateTime.rest, 4) IN IF ~minimumFillAonVolume.ok THEN Fail ELSE
    LET lastModified == ReadBytes(minimumFillAonVolume.rest, 4) IN IF ~lastModified.ok THEN Fail ELSE
    LET stOrderFlags == ReadBytes(lastModified.rest, 2) IN IF ~stOrderFlags.ok THEN Fail ELSE
    LET branchId == ReadBytes(stOrderFlags.rest, 2) IN IF ~branchId.ok THEN Fail ELSE
    LET traderId == ReadBytes(branchId.rest, 4) IN IF ~traderId.ok THEN Fail ELSE
    LET brokerId == ReadBytes(traderId.rest, 5) IN IF ~brokerId.ok THEN Fail ELSE
    LET cOrdFiller == ReadBytes(brokerId.rest, 24) IN IF ~cOrdFiller.ok THEN Fail ELSE
    LET openClose == ReadBytes(cOrdFiller.rest, 1) IN IF ~openClose.ok THEN Fail ELSE
    LET settlor == ReadBytes(openClose.rest, 12) IN IF ~settlor.ok THEN Fail ELSE
    LET proClientIndicator == ReadBytes(settlor.rest, 2) IN IF ~proClientIndicator.ok THEN Fail ELSE
    LET settlementPeriod == ReadBytes(proClientIndicator.rest, 2) IN IF ~settlementPeriod.ok THEN Fail ELSE
    LET additionalOrderFlags == ReadBytes(settlementPeriod.rest, 1) IN IF ~additionalOrderFlags.ok THEN Fail ELSE
    LET giveupFlag == ReadBytes(additionalOrderFlags.rest, 1) IN IF ~giveupFlag.ok THEN Fail ELSE
    LET reference == ReadBytes(giveupFlag.rest, 4) IN IF ~reference.ok THEN Fail ELSE
    LET nnfField == ReadBytes(reference.rest, 8) IN IF ~nnfField.ok THEN Fail ELSE
    LET mktReplay == ReadBytes(nnfField.rest, 8) IN IF ~mktReplay.ok THEN Fail ELSE
    LET echoBack == ReadBytes(mktReplay.rest, 16) IN IF ~echoBack.ok THEN Fail ELSE
    LET lastActivityReference == ReadBytes(echoBack.rest, 8) IN IF ~lastActivityReference.ok THEN Fail ELSE
    LET reserved52 == ReadBytes(lastActivityReference.rest, 52) IN IF ~reserved52.ok THEN Fail ELSE
    Ok([ participantType          |-> participantType.value,
         reserved1                |-> reserved1.value,
         competitorPeriod         |-> competitorPeriod.value,
         solicitorPeriod          |-> solicitorPeriod.value,
         modifiedCancelledBy      |-> modifiedCancelledBy.value,
         secondReserved1          |-> secondReserved1.value,
         reasonCode               |-> reasonCode.value,
         reserved4                |-> reserved4.value,
         tokenNo                  |-> tokenNo.value,
         contractDesc             |-> contractDesc.value,
         counterPartyBrokerId     |-> counterPartyBrokerId.value,
         thirdReserved1           |-> thirdReserved1.value,
         reserved2                |-> reserved2.value,
         closeoutFlag             |-> closeoutFlag.value,
         fourthReserved1          |-> fourthReserved1.value,
         orderType                |-> orderType.value,
         orderNumber              |-> orderNumber.value,
         accountNumber            |-> accountNumber.value,
         bookType                 |-> bookType.value,
         buySellIndicator         |-> buySellIndicator.value,
         disclosedVolume          |-> disclosedVolume.value,
         disclosedVolumeRemaining |-> disclosedVolumeRemaining.value,
         totalVolumeRemaining     |-> totalVolumeRemaining.value,
         volume                   |-> volume.value,
         volumeFilledToday        |-> volumeFilledToday.value,
         price                    |-> price.value,
         triggerPrice             |-> triggerPrice.value,
         goodTillDate             |-> goodTillDate.value,
         entryDateTime            |-> entryDateTime.value,
         minimumFillAonVolume     |-> minimumFillAonVolume.value,
         lastModified             |-> lastModified.value,
         stOrderFlags             |-> stOrderFlags.value,
         branchId                 |-> branchId.value,
         traderId                 |-> traderId.value,
         brokerId                 |-> brokerId.value,
         cOrdFiller               |-> cOrdFiller.value,
         openClose                |-> openClose.value,
         settlor                  |-> settlor.value,
         proClientIndicator       |-> proClientIndicator.value,
         settlementPeriod         |-> settlementPeriod.value,
         additionalOrderFlags     |-> additionalOrderFlags.value,
         giveupFlag               |-> giveupFlag.value,
         reference                |-> reference.value,
         nnfField                 |-> nnfField.value,
         mktReplay                |-> mktReplay.value,
         echoBack                 |-> echoBack.value,
         lastActivityReference    |-> lastActivityReference.value,
         reserved52               |-> reserved52.value ], reserved52.rest)

ZeroOrderEntryBody ==
    [ participantType          |-> [i \in 1 .. 1 |-> 0],
      reserved1                |-> [i \in 1 .. 1 |-> 0],
      competitorPeriod         |-> [i \in 1 .. 2 |-> 0],
      solicitorPeriod          |-> [i \in 1 .. 2 |-> 0],
      modifiedCancelledBy      |-> [i \in 1 .. 1 |-> 0],
      secondReserved1          |-> [i \in 1 .. 1 |-> 0],
      reasonCode               |-> [i \in 1 .. 2 |-> 0],
      reserved4                |-> [i \in 1 .. 4 |-> 0],
      tokenNo                  |-> [i \in 1 .. 4 |-> 0],
      contractDesc             |-> ZeroContractDesc,
      counterPartyBrokerId     |-> [i \in 1 .. 5 |-> 0],
      thirdReserved1           |-> [i \in 1 .. 1 |-> 0],
      reserved2                |-> [i \in 1 .. 2 |-> 0],
      closeoutFlag             |-> [i \in 1 .. 1 |-> 0],
      fourthReserved1          |-> [i \in 1 .. 1 |-> 0],
      orderType                |-> [i \in 1 .. 2 |-> 0],
      orderNumber              |-> [i \in 1 .. 8 |-> 0],
      accountNumber            |-> [i \in 1 .. 10 |-> 0],
      bookType                 |-> [i \in 1 .. 2 |-> 0],
      buySellIndicator         |-> [i \in 1 .. 2 |-> 0],
      disclosedVolume          |-> [i \in 1 .. 4 |-> 0],
      disclosedVolumeRemaining |-> [i \in 1 .. 4 |-> 0],
      totalVolumeRemaining     |-> [i \in 1 .. 4 |-> 0],
      volume                   |-> [i \in 1 .. 4 |-> 0],
      volumeFilledToday        |-> [i \in 1 .. 4 |-> 0],
      price                    |-> [i \in 1 .. 4 |-> 0],
      triggerPrice             |-> [i \in 1 .. 4 |-> 0],
      goodTillDate             |-> [i \in 1 .. 4 |-> 0],
      entryDateTime            |-> [i \in 1 .. 4 |-> 0],
      minimumFillAonVolume     |-> [i \in 1 .. 4 |-> 0],
      lastModified             |-> [i \in 1 .. 4 |-> 0],
      stOrderFlags             |-> [i \in 1 .. 2 |-> 0],
      branchId                 |-> [i \in 1 .. 2 |-> 0],
      traderId                 |-> [i \in 1 .. 4 |-> 0],
      brokerId                 |-> [i \in 1 .. 5 |-> 0],
      cOrdFiller               |-> [i \in 1 .. 24 |-> 0],
      openClose                |-> [i \in 1 .. 1 |-> 0],
      settlor                  |-> [i \in 1 .. 12 |-> 0],
      proClientIndicator       |-> [i \in 1 .. 2 |-> 0],
      settlementPeriod         |-> [i \in 1 .. 2 |-> 0],
      additionalOrderFlags     |-> [i \in 1 .. 1 |-> 0],
      giveupFlag               |-> [i \in 1 .. 1 |-> 0],
      reference                |-> [i \in 1 .. 4 |-> 0],
      nnfField                 |-> [i \in 1 .. 8 |-> 0],
      mktReplay                |-> [i \in 1 .. 8 |-> 0],
      echoBack                 |-> [i \in 1 .. 16 |-> 0],
      lastActivityReference    |-> [i \in 1 .. 8 |-> 0],
      reserved52               |-> [i \in 1 .. 52 |-> 0] ]

(* Order Entry Body at zero, then each field in turn at the values it is checked at *)
CheckedOrderEntryBody ==
    { ZeroOrderEntryBody }
        \cup { [ZeroOrderEntryBody EXCEPT !.participantType = one] : one \in Sample(1) }
        \cup { [ZeroOrderEntryBody EXCEPT !.reserved1 = one] : one \in Sample(1) }
        \cup { [ZeroOrderEntryBody EXCEPT !.competitorPeriod = one] : one \in Sample(2) }
        \cup { [ZeroOrderEntryBody EXCEPT !.solicitorPeriod = one] : one \in Sample(2) }
        \cup { [ZeroOrderEntryBody EXCEPT !.modifiedCancelledBy = one] : one \in Sample(1) }
        \cup { [ZeroOrderEntryBody EXCEPT !.secondReserved1 = one] : one \in Sample(1) }
        \cup { [ZeroOrderEntryBody EXCEPT !.reasonCode = one] : one \in Sample(2) }
        \cup { [ZeroOrderEntryBody EXCEPT !.reserved4 = one] : one \in Sample(4) }
        \cup { [ZeroOrderEntryBody EXCEPT !.tokenNo = one] : one \in Sample(4) }
        \cup { [ZeroOrderEntryBody EXCEPT !.contractDesc = one] : one \in CheckedContractDesc }
        \cup { [ZeroOrderEntryBody EXCEPT !.counterPartyBrokerId = one] : one \in Sample(5) }
        \cup { [ZeroOrderEntryBody EXCEPT !.thirdReserved1 = one] : one \in Sample(1) }
        \cup { [ZeroOrderEntryBody EXCEPT !.reserved2 = one] : one \in Sample(2) }
        \cup { [ZeroOrderEntryBody EXCEPT !.closeoutFlag = one] : one \in Sample(1) }
        \cup { [ZeroOrderEntryBody EXCEPT !.fourthReserved1 = one] : one \in Sample(1) }
        \cup { [ZeroOrderEntryBody EXCEPT !.orderType = one] : one \in Sample(2) }
        \cup { [ZeroOrderEntryBody EXCEPT !.orderNumber = one] : one \in Sample(8) }
        \cup { [ZeroOrderEntryBody EXCEPT !.accountNumber = one] : one \in Sample(10) }
        \cup { [ZeroOrderEntryBody EXCEPT !.bookType = one] : one \in Sample(2) }
        \cup { [ZeroOrderEntryBody EXCEPT !.buySellIndicator = one] : one \in Sample(2) }
        \cup { [ZeroOrderEntryBody EXCEPT !.disclosedVolume = one] : one \in Sample(4) }
        \cup { [ZeroOrderEntryBody EXCEPT !.disclosedVolumeRemaining = one] : one \in Sample(4) }
        \cup { [ZeroOrderEntryBody EXCEPT !.totalVolumeRemaining = one] : one \in Sample(4) }
        \cup { [ZeroOrderEntryBody EXCEPT !.volume = one] : one \in Sample(4) }
        \cup { [ZeroOrderEntryBody EXCEPT !.volumeFilledToday = one] : one \in Sample(4) }
        \cup { [ZeroOrderEntryBody EXCEPT !.price = one] : one \in Sample(4) }
        \cup { [ZeroOrderEntryBody EXCEPT !.triggerPrice = one] : one \in Sample(4) }
        \cup { [ZeroOrderEntryBody EXCEPT !.goodTillDate = one] : one \in Sample(4) }
        \cup { [ZeroOrderEntryBody EXCEPT !.entryDateTime = one] : one \in Sample(4) }
        \cup { [ZeroOrderEntryBody EXCEPT !.minimumFillAonVolume = one] : one \in Sample(4) }
        \cup { [ZeroOrderEntryBody EXCEPT !.lastModified = one] : one \in Sample(4) }
        \cup { [ZeroOrderEntryBody EXCEPT !.stOrderFlags = one] : one \in Sample(2) }
        \cup { [ZeroOrderEntryBody EXCEPT !.branchId = one] : one \in Sample(2) }
        \cup { [ZeroOrderEntryBody EXCEPT !.traderId = one] : one \in Sample(4) }
        \cup { [ZeroOrderEntryBody EXCEPT !.brokerId = one] : one \in Sample(5) }
        \cup { [ZeroOrderEntryBody EXCEPT !.cOrdFiller = one] : one \in Sample(24) }
        \cup { [ZeroOrderEntryBody EXCEPT !.openClose = one] : one \in Sample(1) }
        \cup { [ZeroOrderEntryBody EXCEPT !.settlor = one] : one \in Sample(12) }
        \cup { [ZeroOrderEntryBody EXCEPT !.proClientIndicator = one] : one \in Sample(2) }
        \cup { [ZeroOrderEntryBody EXCEPT !.settlementPeriod = one] : one \in Sample(2) }
        \cup { [ZeroOrderEntryBody EXCEPT !.additionalOrderFlags = one] : one \in Sample(1) }
        \cup { [ZeroOrderEntryBody EXCEPT !.giveupFlag = one] : one \in Sample(1) }
        \cup { [ZeroOrderEntryBody EXCEPT !.reference = one] : one \in Sample(4) }
        \cup { [ZeroOrderEntryBody EXCEPT !.nnfField = one] : one \in Sample(8) }
        \cup { [ZeroOrderEntryBody EXCEPT !.mktReplay = one] : one \in Sample(8) }
        \cup { [ZeroOrderEntryBody EXCEPT !.echoBack = one] : one \in Sample(16) }
        \cup { [ZeroOrderEntryBody EXCEPT !.lastActivityReference = one] : one \in Sample(8) }
        \cup { [ZeroOrderEntryBody EXCEPT !.reserved52 = one] : one \in Sample(52) }

(***************************************************************************)
(* Order Entry Request Message: 276 bytes                                  *)
(***************************************************************************)

OrderEntryRequestMessage ==
    [ orderEntryBody : OrderEntryBody ]

EncodeOrderEntryRequestMessage(message) ==
    EncodeOrderEntryBody(message.orderEntryBody)

DecodeOrderEntryRequestMessage(bytes) ==
    LET orderEntryBody == DecodeOrderEntryBody(bytes) IN IF ~orderEntryBody.ok THEN Fail ELSE
    Ok([ orderEntryBody |-> orderEntryBody.value ], orderEntryBody.rest)

ZeroOrderEntryRequestMessage ==
    [ orderEntryBody |-> ZeroOrderEntryBody ]

(* Order Entry Request Message at zero, then each field in turn at the values it is checked at *)
CheckedOrderEntryRequestMessage ==
    { ZeroOrderEntryRequestMessage }
        \cup { [ZeroOrderEntryRequestMessage EXCEPT !.orderEntryBody = one] : one \in CheckedOrderEntryBody }

(***************************************************************************)
(* Contract Desc: 28 bytes                                                 *)
(***************************************************************************)

ContractDesc2 ==
    [ instrumentName : Sample(6),
      symbol         : Sample(10),
      expiryDate     : Sample(4),
      strikePrice    : Sample(4),
      optionType     : Sample(2),
      caLevel        : Sample(2) ]

EncodeContractDesc2(message) ==
    message.instrumentName
        \o message.symbol
        \o message.expiryDate
        \o message.strikePrice
        \o message.optionType
        \o message.caLevel

DecodeContractDesc2(bytes) ==
    LET instrumentName == ReadBytes(bytes, 6) IN IF ~instrumentName.ok THEN Fail ELSE
    LET symbol == ReadBytes(instrumentName.rest, 10) IN IF ~symbol.ok THEN Fail ELSE
    LET expiryDate == ReadBytes(symbol.rest, 4) IN IF ~expiryDate.ok THEN Fail ELSE
    LET strikePrice == ReadBytes(expiryDate.rest, 4) IN IF ~strikePrice.ok THEN Fail ELSE
    LET optionType == ReadBytes(strikePrice.rest, 2) IN IF ~optionType.ok THEN Fail ELSE
    LET caLevel == ReadBytes(optionType.rest, 2) IN IF ~caLevel.ok THEN Fail ELSE
    Ok([ instrumentName |-> instrumentName.value,
         symbol         |-> symbol.value,
         expiryDate     |-> expiryDate.value,
         strikePrice    |-> strikePrice.value,
         optionType     |-> optionType.value,
         caLevel        |-> caLevel.value ], caLevel.rest)

ZeroContractDesc2 ==
    [ instrumentName |-> [i \in 1 .. 6 |-> 0],
      symbol         |-> [i \in 1 .. 10 |-> 0],
      expiryDate     |-> [i \in 1 .. 4 |-> 0],
      strikePrice    |-> [i \in 1 .. 4 |-> 0],
      optionType     |-> [i \in 1 .. 2 |-> 0],
      caLevel        |-> [i \in 1 .. 2 |-> 0] ]

(* Contract Desc at zero, then each field in turn at the values it is checked at *)
CheckedContractDesc2 ==
    { ZeroContractDesc2 }
        \cup { [ZeroContractDesc2 EXCEPT !.instrumentName = one] : one \in Sample(6) }
        \cup { [ZeroContractDesc2 EXCEPT !.symbol = one] : one \in Sample(10) }
        \cup { [ZeroContractDesc2 EXCEPT !.expiryDate = one] : one \in Sample(4) }
        \cup { [ZeroContractDesc2 EXCEPT !.strikePrice = one] : one \in Sample(4) }
        \cup { [ZeroContractDesc2 EXCEPT !.optionType = one] : one \in Sample(2) }
        \cup { [ZeroContractDesc2 EXCEPT !.caLevel = one] : one \in Sample(2) }

(***************************************************************************)
(* Order Entry Body: 276 bytes                                             *)
(***************************************************************************)

OrderEntryBody2 ==
    [ participantType          : Sample(1),
      reserved1                : Sample(1),
      competitorPeriod         : Sample(2),
      solicitorPeriod          : Sample(2),
      modifiedCancelledBy      : Sample(1),
      secondReserved1          : Sample(1),
      reasonCode               : Sample(2),
      reserved4                : Sample(4),
      tokenNo                  : Sample(4),
      contractDesc             : ContractDesc2,
      counterPartyBrokerId     : Sample(5),
      thirdReserved1           : Sample(1),
      reserved2                : Sample(2),
      closeoutFlag             : Sample(1),
      fourthReserved1          : Sample(1),
      orderType                : Sample(2),
      orderNumber              : Sample(8),
      accountNumber            : Sample(10),
      bookType                 : Sample(2),
      buySellIndicator         : Sample(2),
      disclosedVolume          : Sample(4),
      disclosedVolumeRemaining : Sample(4),
      totalVolumeRemaining     : Sample(4),
      volume                   : Sample(4),
      volumeFilledToday        : Sample(4),
      price                    : Sample(4),
      triggerPrice             : Sample(4),
      goodTillDate             : Sample(4),
      entryDateTime            : Sample(4),
      minimumFillAonVolume     : Sample(4),
      lastModified             : Sample(4),
      stOrderFlags             : Sample(2),
      branchId                 : Sample(2),
      traderId                 : Sample(4),
      brokerId                 : Sample(5),
      cOrdFiller               : Sample(24),
      openClose                : Sample(1),
      settlor                  : Sample(12),
      proClientIndicator       : Sample(2),
      settlementPeriod         : Sample(2),
      additionalOrderFlags     : Sample(1),
      giveupFlag               : Sample(1),
      reference                : Sample(4),
      nnfField                 : Sample(8),
      mktReplay                : Sample(8),
      echoBack                 : Sample(16),
      lastActivityReference    : Sample(8),
      reserved52               : Sample(52) ]

EncodeOrderEntryBody2(message) ==
    message.participantType
        \o message.reserved1
        \o message.competitorPeriod
        \o message.solicitorPeriod
        \o message.modifiedCancelledBy
        \o message.secondReserved1
        \o message.reasonCode
        \o message.reserved4
        \o message.tokenNo
        \o EncodeContractDesc2(message.contractDesc)
        \o message.counterPartyBrokerId
        \o message.thirdReserved1
        \o message.reserved2
        \o message.closeoutFlag
        \o message.fourthReserved1
        \o message.orderType
        \o message.orderNumber
        \o message.accountNumber
        \o message.bookType
        \o message.buySellIndicator
        \o message.disclosedVolume
        \o message.disclosedVolumeRemaining
        \o message.totalVolumeRemaining
        \o message.volume
        \o message.volumeFilledToday
        \o message.price
        \o message.triggerPrice
        \o message.goodTillDate
        \o message.entryDateTime
        \o message.minimumFillAonVolume
        \o message.lastModified
        \o message.stOrderFlags
        \o message.branchId
        \o message.traderId
        \o message.brokerId
        \o message.cOrdFiller
        \o message.openClose
        \o message.settlor
        \o message.proClientIndicator
        \o message.settlementPeriod
        \o message.additionalOrderFlags
        \o message.giveupFlag
        \o message.reference
        \o message.nnfField
        \o message.mktReplay
        \o message.echoBack
        \o message.lastActivityReference
        \o message.reserved52

DecodeOrderEntryBody2(bytes) ==
    LET participantType == ReadBytes(bytes, 1) IN IF ~participantType.ok THEN Fail ELSE
    LET reserved1 == ReadBytes(participantType.rest, 1) IN IF ~reserved1.ok THEN Fail ELSE
    LET competitorPeriod == ReadBytes(reserved1.rest, 2) IN IF ~competitorPeriod.ok THEN Fail ELSE
    LET solicitorPeriod == ReadBytes(competitorPeriod.rest, 2) IN IF ~solicitorPeriod.ok THEN Fail ELSE
    LET modifiedCancelledBy == ReadBytes(solicitorPeriod.rest, 1) IN IF ~modifiedCancelledBy.ok THEN Fail ELSE
    LET secondReserved1 == ReadBytes(modifiedCancelledBy.rest, 1) IN IF ~secondReserved1.ok THEN Fail ELSE
    LET reasonCode == ReadBytes(secondReserved1.rest, 2) IN IF ~reasonCode.ok THEN Fail ELSE
    LET reserved4 == ReadBytes(reasonCode.rest, 4) IN IF ~reserved4.ok THEN Fail ELSE
    LET tokenNo == ReadBytes(reserved4.rest, 4) IN IF ~tokenNo.ok THEN Fail ELSE
    LET contractDesc == DecodeContractDesc2(tokenNo.rest) IN IF ~contractDesc.ok THEN Fail ELSE
    LET counterPartyBrokerId == ReadBytes(contractDesc.rest, 5) IN IF ~counterPartyBrokerId.ok THEN Fail ELSE
    LET thirdReserved1 == ReadBytes(counterPartyBrokerId.rest, 1) IN IF ~thirdReserved1.ok THEN Fail ELSE
    LET reserved2 == ReadBytes(thirdReserved1.rest, 2) IN IF ~reserved2.ok THEN Fail ELSE
    LET closeoutFlag == ReadBytes(reserved2.rest, 1) IN IF ~closeoutFlag.ok THEN Fail ELSE
    LET fourthReserved1 == ReadBytes(closeoutFlag.rest, 1) IN IF ~fourthReserved1.ok THEN Fail ELSE
    LET orderType == ReadBytes(fourthReserved1.rest, 2) IN IF ~orderType.ok THEN Fail ELSE
    LET orderNumber == ReadBytes(orderType.rest, 8) IN IF ~orderNumber.ok THEN Fail ELSE
    LET accountNumber == ReadBytes(orderNumber.rest, 10) IN IF ~accountNumber.ok THEN Fail ELSE
    LET bookType == ReadBytes(accountNumber.rest, 2) IN IF ~bookType.ok THEN Fail ELSE
    LET buySellIndicator == ReadBytes(bookType.rest, 2) IN IF ~buySellIndicator.ok THEN Fail ELSE
    LET disclosedVolume == ReadBytes(buySellIndicator.rest, 4) IN IF ~disclosedVolume.ok THEN Fail ELSE
    LET disclosedVolumeRemaining == ReadBytes(disclosedVolume.rest, 4) IN IF ~disclosedVolumeRemaining.ok THEN Fail ELSE
    LET totalVolumeRemaining == ReadBytes(disclosedVolumeRemaining.rest, 4) IN IF ~totalVolumeRemaining.ok THEN Fail ELSE
    LET volume == ReadBytes(totalVolumeRemaining.rest, 4) IN IF ~volume.ok THEN Fail ELSE
    LET volumeFilledToday == ReadBytes(volume.rest, 4) IN IF ~volumeFilledToday.ok THEN Fail ELSE
    LET price == ReadBytes(volumeFilledToday.rest, 4) IN IF ~price.ok THEN Fail ELSE
    LET triggerPrice == ReadBytes(price.rest, 4) IN IF ~triggerPrice.ok THEN Fail ELSE
    LET goodTillDate == ReadBytes(triggerPrice.rest, 4) IN IF ~goodTillDate.ok THEN Fail ELSE
    LET entryDateTime == ReadBytes(goodTillDate.rest, 4) IN IF ~entryDateTime.ok THEN Fail ELSE
    LET minimumFillAonVolume == ReadBytes(entryDateTime.rest, 4) IN IF ~minimumFillAonVolume.ok THEN Fail ELSE
    LET lastModified == ReadBytes(minimumFillAonVolume.rest, 4) IN IF ~lastModified.ok THEN Fail ELSE
    LET stOrderFlags == ReadBytes(lastModified.rest, 2) IN IF ~stOrderFlags.ok THEN Fail ELSE
    LET branchId == ReadBytes(stOrderFlags.rest, 2) IN IF ~branchId.ok THEN Fail ELSE
    LET traderId == ReadBytes(branchId.rest, 4) IN IF ~traderId.ok THEN Fail ELSE
    LET brokerId == ReadBytes(traderId.rest, 5) IN IF ~brokerId.ok THEN Fail ELSE
    LET cOrdFiller == ReadBytes(brokerId.rest, 24) IN IF ~cOrdFiller.ok THEN Fail ELSE
    LET openClose == ReadBytes(cOrdFiller.rest, 1) IN IF ~openClose.ok THEN Fail ELSE
    LET settlor == ReadBytes(openClose.rest, 12) IN IF ~settlor.ok THEN Fail ELSE
    LET proClientIndicator == ReadBytes(settlor.rest, 2) IN IF ~proClientIndicator.ok THEN Fail ELSE
    LET settlementPeriod == ReadBytes(proClientIndicator.rest, 2) IN IF ~settlementPeriod.ok THEN Fail ELSE
    LET additionalOrderFlags == ReadBytes(settlementPeriod.rest, 1) IN IF ~additionalOrderFlags.ok THEN Fail ELSE
    LET giveupFlag == ReadBytes(additionalOrderFlags.rest, 1) IN IF ~giveupFlag.ok THEN Fail ELSE
    LET reference == ReadBytes(giveupFlag.rest, 4) IN IF ~reference.ok THEN Fail ELSE
    LET nnfField == ReadBytes(reference.rest, 8) IN IF ~nnfField.ok THEN Fail ELSE
    LET mktReplay == ReadBytes(nnfField.rest, 8) IN IF ~mktReplay.ok THEN Fail ELSE
    LET echoBack == ReadBytes(mktReplay.rest, 16) IN IF ~echoBack.ok THEN Fail ELSE
    LET lastActivityReference == ReadBytes(echoBack.rest, 8) IN IF ~lastActivityReference.ok THEN Fail ELSE
    LET reserved52 == ReadBytes(lastActivityReference.rest, 52) IN IF ~reserved52.ok THEN Fail ELSE
    Ok([ participantType          |-> participantType.value,
         reserved1                |-> reserved1.value,
         competitorPeriod         |-> competitorPeriod.value,
         solicitorPeriod          |-> solicitorPeriod.value,
         modifiedCancelledBy      |-> modifiedCancelledBy.value,
         secondReserved1          |-> secondReserved1.value,
         reasonCode               |-> reasonCode.value,
         reserved4                |-> reserved4.value,
         tokenNo                  |-> tokenNo.value,
         contractDesc             |-> contractDesc.value,
         counterPartyBrokerId     |-> counterPartyBrokerId.value,
         thirdReserved1           |-> thirdReserved1.value,
         reserved2                |-> reserved2.value,
         closeoutFlag             |-> closeoutFlag.value,
         fourthReserved1          |-> fourthReserved1.value,
         orderType                |-> orderType.value,
         orderNumber              |-> orderNumber.value,
         accountNumber            |-> accountNumber.value,
         bookType                 |-> bookType.value,
         buySellIndicator         |-> buySellIndicator.value,
         disclosedVolume          |-> disclosedVolume.value,
         disclosedVolumeRemaining |-> disclosedVolumeRemaining.value,
         totalVolumeRemaining     |-> totalVolumeRemaining.value,
         volume                   |-> volume.value,
         volumeFilledToday        |-> volumeFilledToday.value,
         price                    |-> price.value,
         triggerPrice             |-> triggerPrice.value,
         goodTillDate             |-> goodTillDate.value,
         entryDateTime            |-> entryDateTime.value,
         minimumFillAonVolume     |-> minimumFillAonVolume.value,
         lastModified             |-> lastModified.value,
         stOrderFlags             |-> stOrderFlags.value,
         branchId                 |-> branchId.value,
         traderId                 |-> traderId.value,
         brokerId                 |-> brokerId.value,
         cOrdFiller               |-> cOrdFiller.value,
         openClose                |-> openClose.value,
         settlor                  |-> settlor.value,
         proClientIndicator       |-> proClientIndicator.value,
         settlementPeriod         |-> settlementPeriod.value,
         additionalOrderFlags     |-> additionalOrderFlags.value,
         giveupFlag               |-> giveupFlag.value,
         reference                |-> reference.value,
         nnfField                 |-> nnfField.value,
         mktReplay                |-> mktReplay.value,
         echoBack                 |-> echoBack.value,
         lastActivityReference    |-> lastActivityReference.value,
         reserved52               |-> reserved52.value ], reserved52.rest)

ZeroOrderEntryBody2 ==
    [ participantType          |-> [i \in 1 .. 1 |-> 0],
      reserved1                |-> [i \in 1 .. 1 |-> 0],
      competitorPeriod         |-> [i \in 1 .. 2 |-> 0],
      solicitorPeriod          |-> [i \in 1 .. 2 |-> 0],
      modifiedCancelledBy      |-> [i \in 1 .. 1 |-> 0],
      secondReserved1          |-> [i \in 1 .. 1 |-> 0],
      reasonCode               |-> [i \in 1 .. 2 |-> 0],
      reserved4                |-> [i \in 1 .. 4 |-> 0],
      tokenNo                  |-> [i \in 1 .. 4 |-> 0],
      contractDesc             |-> ZeroContractDesc2,
      counterPartyBrokerId     |-> [i \in 1 .. 5 |-> 0],
      thirdReserved1           |-> [i \in 1 .. 1 |-> 0],
      reserved2                |-> [i \in 1 .. 2 |-> 0],
      closeoutFlag             |-> [i \in 1 .. 1 |-> 0],
      fourthReserved1          |-> [i \in 1 .. 1 |-> 0],
      orderType                |-> [i \in 1 .. 2 |-> 0],
      orderNumber              |-> [i \in 1 .. 8 |-> 0],
      accountNumber            |-> [i \in 1 .. 10 |-> 0],
      bookType                 |-> [i \in 1 .. 2 |-> 0],
      buySellIndicator         |-> [i \in 1 .. 2 |-> 0],
      disclosedVolume          |-> [i \in 1 .. 4 |-> 0],
      disclosedVolumeRemaining |-> [i \in 1 .. 4 |-> 0],
      totalVolumeRemaining     |-> [i \in 1 .. 4 |-> 0],
      volume                   |-> [i \in 1 .. 4 |-> 0],
      volumeFilledToday        |-> [i \in 1 .. 4 |-> 0],
      price                    |-> [i \in 1 .. 4 |-> 0],
      triggerPrice             |-> [i \in 1 .. 4 |-> 0],
      goodTillDate             |-> [i \in 1 .. 4 |-> 0],
      entryDateTime            |-> [i \in 1 .. 4 |-> 0],
      minimumFillAonVolume     |-> [i \in 1 .. 4 |-> 0],
      lastModified             |-> [i \in 1 .. 4 |-> 0],
      stOrderFlags             |-> [i \in 1 .. 2 |-> 0],
      branchId                 |-> [i \in 1 .. 2 |-> 0],
      traderId                 |-> [i \in 1 .. 4 |-> 0],
      brokerId                 |-> [i \in 1 .. 5 |-> 0],
      cOrdFiller               |-> [i \in 1 .. 24 |-> 0],
      openClose                |-> [i \in 1 .. 1 |-> 0],
      settlor                  |-> [i \in 1 .. 12 |-> 0],
      proClientIndicator       |-> [i \in 1 .. 2 |-> 0],
      settlementPeriod         |-> [i \in 1 .. 2 |-> 0],
      additionalOrderFlags     |-> [i \in 1 .. 1 |-> 0],
      giveupFlag               |-> [i \in 1 .. 1 |-> 0],
      reference                |-> [i \in 1 .. 4 |-> 0],
      nnfField                 |-> [i \in 1 .. 8 |-> 0],
      mktReplay                |-> [i \in 1 .. 8 |-> 0],
      echoBack                 |-> [i \in 1 .. 16 |-> 0],
      lastActivityReference    |-> [i \in 1 .. 8 |-> 0],
      reserved52               |-> [i \in 1 .. 52 |-> 0] ]

(* Order Entry Body at zero, then each field in turn at the values it is checked at *)
CheckedOrderEntryBody2 ==
    { ZeroOrderEntryBody2 }
        \cup { [ZeroOrderEntryBody2 EXCEPT !.participantType = one] : one \in Sample(1) }
        \cup { [ZeroOrderEntryBody2 EXCEPT !.reserved1 = one] : one \in Sample(1) }
        \cup { [ZeroOrderEntryBody2 EXCEPT !.competitorPeriod = one] : one \in Sample(2) }
        \cup { [ZeroOrderEntryBody2 EXCEPT !.solicitorPeriod = one] : one \in Sample(2) }
        \cup { [ZeroOrderEntryBody2 EXCEPT !.modifiedCancelledBy = one] : one \in Sample(1) }
        \cup { [ZeroOrderEntryBody2 EXCEPT !.secondReserved1 = one] : one \in Sample(1) }
        \cup { [ZeroOrderEntryBody2 EXCEPT !.reasonCode = one] : one \in Sample(2) }
        \cup { [ZeroOrderEntryBody2 EXCEPT !.reserved4 = one] : one \in Sample(4) }
        \cup { [ZeroOrderEntryBody2 EXCEPT !.tokenNo = one] : one \in Sample(4) }
        \cup { [ZeroOrderEntryBody2 EXCEPT !.contractDesc = one] : one \in CheckedContractDesc2 }
        \cup { [ZeroOrderEntryBody2 EXCEPT !.counterPartyBrokerId = one] : one \in Sample(5) }
        \cup { [ZeroOrderEntryBody2 EXCEPT !.thirdReserved1 = one] : one \in Sample(1) }
        \cup { [ZeroOrderEntryBody2 EXCEPT !.reserved2 = one] : one \in Sample(2) }
        \cup { [ZeroOrderEntryBody2 EXCEPT !.closeoutFlag = one] : one \in Sample(1) }
        \cup { [ZeroOrderEntryBody2 EXCEPT !.fourthReserved1 = one] : one \in Sample(1) }
        \cup { [ZeroOrderEntryBody2 EXCEPT !.orderType = one] : one \in Sample(2) }
        \cup { [ZeroOrderEntryBody2 EXCEPT !.orderNumber = one] : one \in Sample(8) }
        \cup { [ZeroOrderEntryBody2 EXCEPT !.accountNumber = one] : one \in Sample(10) }
        \cup { [ZeroOrderEntryBody2 EXCEPT !.bookType = one] : one \in Sample(2) }
        \cup { [ZeroOrderEntryBody2 EXCEPT !.buySellIndicator = one] : one \in Sample(2) }
        \cup { [ZeroOrderEntryBody2 EXCEPT !.disclosedVolume = one] : one \in Sample(4) }
        \cup { [ZeroOrderEntryBody2 EXCEPT !.disclosedVolumeRemaining = one] : one \in Sample(4) }
        \cup { [ZeroOrderEntryBody2 EXCEPT !.totalVolumeRemaining = one] : one \in Sample(4) }
        \cup { [ZeroOrderEntryBody2 EXCEPT !.volume = one] : one \in Sample(4) }
        \cup { [ZeroOrderEntryBody2 EXCEPT !.volumeFilledToday = one] : one \in Sample(4) }
        \cup { [ZeroOrderEntryBody2 EXCEPT !.price = one] : one \in Sample(4) }
        \cup { [ZeroOrderEntryBody2 EXCEPT !.triggerPrice = one] : one \in Sample(4) }
        \cup { [ZeroOrderEntryBody2 EXCEPT !.goodTillDate = one] : one \in Sample(4) }
        \cup { [ZeroOrderEntryBody2 EXCEPT !.entryDateTime = one] : one \in Sample(4) }
        \cup { [ZeroOrderEntryBody2 EXCEPT !.minimumFillAonVolume = one] : one \in Sample(4) }
        \cup { [ZeroOrderEntryBody2 EXCEPT !.lastModified = one] : one \in Sample(4) }
        \cup { [ZeroOrderEntryBody2 EXCEPT !.stOrderFlags = one] : one \in Sample(2) }
        \cup { [ZeroOrderEntryBody2 EXCEPT !.branchId = one] : one \in Sample(2) }
        \cup { [ZeroOrderEntryBody2 EXCEPT !.traderId = one] : one \in Sample(4) }
        \cup { [ZeroOrderEntryBody2 EXCEPT !.brokerId = one] : one \in Sample(5) }
        \cup { [ZeroOrderEntryBody2 EXCEPT !.cOrdFiller = one] : one \in Sample(24) }
        \cup { [ZeroOrderEntryBody2 EXCEPT !.openClose = one] : one \in Sample(1) }
        \cup { [ZeroOrderEntryBody2 EXCEPT !.settlor = one] : one \in Sample(12) }
        \cup { [ZeroOrderEntryBody2 EXCEPT !.proClientIndicator = one] : one \in Sample(2) }
        \cup { [ZeroOrderEntryBody2 EXCEPT !.settlementPeriod = one] : one \in Sample(2) }
        \cup { [ZeroOrderEntryBody2 EXCEPT !.additionalOrderFlags = one] : one \in Sample(1) }
        \cup { [ZeroOrderEntryBody2 EXCEPT !.giveupFlag = one] : one \in Sample(1) }
        \cup { [ZeroOrderEntryBody2 EXCEPT !.reference = one] : one \in Sample(4) }
        \cup { [ZeroOrderEntryBody2 EXCEPT !.nnfField = one] : one \in Sample(8) }
        \cup { [ZeroOrderEntryBody2 EXCEPT !.mktReplay = one] : one \in Sample(8) }
        \cup { [ZeroOrderEntryBody2 EXCEPT !.echoBack = one] : one \in Sample(16) }
        \cup { [ZeroOrderEntryBody2 EXCEPT !.lastActivityReference = one] : one \in Sample(8) }
        \cup { [ZeroOrderEntryBody2 EXCEPT !.reserved52 = one] : one \in Sample(52) }

(***************************************************************************)
(* Order Modification Request Message: 276 bytes                           *)
(***************************************************************************)

OrderModificationRequestMessage ==
    [ orderEntryBody : OrderEntryBody2 ]

EncodeOrderModificationRequestMessage(message) ==
    EncodeOrderEntryBody2(message.orderEntryBody)

DecodeOrderModificationRequestMessage(bytes) ==
    LET orderEntryBody == DecodeOrderEntryBody2(bytes) IN IF ~orderEntryBody.ok THEN Fail ELSE
    Ok([ orderEntryBody |-> orderEntryBody.value ], orderEntryBody.rest)

ZeroOrderModificationRequestMessage ==
    [ orderEntryBody |-> ZeroOrderEntryBody2 ]

(* Order Modification Request Message at zero, then each field in turn at the values it is checked at *)
CheckedOrderModificationRequestMessage ==
    { ZeroOrderModificationRequestMessage }
        \cup { [ZeroOrderModificationRequestMessage EXCEPT !.orderEntryBody = one] : one \in CheckedOrderEntryBody2 }

(***************************************************************************)
(* Contract Desc: 28 bytes                                                 *)
(***************************************************************************)

ContractDesc3 ==
    [ instrumentName : Sample(6),
      symbol         : Sample(10),
      expiryDate     : Sample(4),
      strikePrice    : Sample(4),
      optionType     : Sample(2),
      caLevel        : Sample(2) ]

EncodeContractDesc3(message) ==
    message.instrumentName
        \o message.symbol
        \o message.expiryDate
        \o message.strikePrice
        \o message.optionType
        \o message.caLevel

DecodeContractDesc3(bytes) ==
    LET instrumentName == ReadBytes(bytes, 6) IN IF ~instrumentName.ok THEN Fail ELSE
    LET symbol == ReadBytes(instrumentName.rest, 10) IN IF ~symbol.ok THEN Fail ELSE
    LET expiryDate == ReadBytes(symbol.rest, 4) IN IF ~expiryDate.ok THEN Fail ELSE
    LET strikePrice == ReadBytes(expiryDate.rest, 4) IN IF ~strikePrice.ok THEN Fail ELSE
    LET optionType == ReadBytes(strikePrice.rest, 2) IN IF ~optionType.ok THEN Fail ELSE
    LET caLevel == ReadBytes(optionType.rest, 2) IN IF ~caLevel.ok THEN Fail ELSE
    Ok([ instrumentName |-> instrumentName.value,
         symbol         |-> symbol.value,
         expiryDate     |-> expiryDate.value,
         strikePrice    |-> strikePrice.value,
         optionType     |-> optionType.value,
         caLevel        |-> caLevel.value ], caLevel.rest)

ZeroContractDesc3 ==
    [ instrumentName |-> [i \in 1 .. 6 |-> 0],
      symbol         |-> [i \in 1 .. 10 |-> 0],
      expiryDate     |-> [i \in 1 .. 4 |-> 0],
      strikePrice    |-> [i \in 1 .. 4 |-> 0],
      optionType     |-> [i \in 1 .. 2 |-> 0],
      caLevel        |-> [i \in 1 .. 2 |-> 0] ]

(* Contract Desc at zero, then each field in turn at the values it is checked at *)
CheckedContractDesc3 ==
    { ZeroContractDesc3 }
        \cup { [ZeroContractDesc3 EXCEPT !.instrumentName = one] : one \in Sample(6) }
        \cup { [ZeroContractDesc3 EXCEPT !.symbol = one] : one \in Sample(10) }
        \cup { [ZeroContractDesc3 EXCEPT !.expiryDate = one] : one \in Sample(4) }
        \cup { [ZeroContractDesc3 EXCEPT !.strikePrice = one] : one \in Sample(4) }
        \cup { [ZeroContractDesc3 EXCEPT !.optionType = one] : one \in Sample(2) }
        \cup { [ZeroContractDesc3 EXCEPT !.caLevel = one] : one \in Sample(2) }

(***************************************************************************)
(* Order Entry Body: 276 bytes                                             *)
(***************************************************************************)

OrderEntryBody3 ==
    [ participantType          : Sample(1),
      reserved1                : Sample(1),
      competitorPeriod         : Sample(2),
      solicitorPeriod          : Sample(2),
      modifiedCancelledBy      : Sample(1),
      secondReserved1          : Sample(1),
      reasonCode               : Sample(2),
      reserved4                : Sample(4),
      tokenNo                  : Sample(4),
      contractDesc             : ContractDesc3,
      counterPartyBrokerId     : Sample(5),
      thirdReserved1           : Sample(1),
      reserved2                : Sample(2),
      closeoutFlag             : Sample(1),
      fourthReserved1          : Sample(1),
      orderType                : Sample(2),
      orderNumber              : Sample(8),
      accountNumber            : Sample(10),
      bookType                 : Sample(2),
      buySellIndicator         : Sample(2),
      disclosedVolume          : Sample(4),
      disclosedVolumeRemaining : Sample(4),
      totalVolumeRemaining     : Sample(4),
      volume                   : Sample(4),
      volumeFilledToday        : Sample(4),
      price                    : Sample(4),
      triggerPrice             : Sample(4),
      goodTillDate             : Sample(4),
      entryDateTime            : Sample(4),
      minimumFillAonVolume     : Sample(4),
      lastModified             : Sample(4),
      stOrderFlags             : Sample(2),
      branchId                 : Sample(2),
      traderId                 : Sample(4),
      brokerId                 : Sample(5),
      cOrdFiller               : Sample(24),
      openClose                : Sample(1),
      settlor                  : Sample(12),
      proClientIndicator       : Sample(2),
      settlementPeriod         : Sample(2),
      additionalOrderFlags     : Sample(1),
      giveupFlag               : Sample(1),
      reference                : Sample(4),
      nnfField                 : Sample(8),
      mktReplay                : Sample(8),
      echoBack                 : Sample(16),
      lastActivityReference    : Sample(8),
      reserved52               : Sample(52) ]

EncodeOrderEntryBody3(message) ==
    message.participantType
        \o message.reserved1
        \o message.competitorPeriod
        \o message.solicitorPeriod
        \o message.modifiedCancelledBy
        \o message.secondReserved1
        \o message.reasonCode
        \o message.reserved4
        \o message.tokenNo
        \o EncodeContractDesc3(message.contractDesc)
        \o message.counterPartyBrokerId
        \o message.thirdReserved1
        \o message.reserved2
        \o message.closeoutFlag
        \o message.fourthReserved1
        \o message.orderType
        \o message.orderNumber
        \o message.accountNumber
        \o message.bookType
        \o message.buySellIndicator
        \o message.disclosedVolume
        \o message.disclosedVolumeRemaining
        \o message.totalVolumeRemaining
        \o message.volume
        \o message.volumeFilledToday
        \o message.price
        \o message.triggerPrice
        \o message.goodTillDate
        \o message.entryDateTime
        \o message.minimumFillAonVolume
        \o message.lastModified
        \o message.stOrderFlags
        \o message.branchId
        \o message.traderId
        \o message.brokerId
        \o message.cOrdFiller
        \o message.openClose
        \o message.settlor
        \o message.proClientIndicator
        \o message.settlementPeriod
        \o message.additionalOrderFlags
        \o message.giveupFlag
        \o message.reference
        \o message.nnfField
        \o message.mktReplay
        \o message.echoBack
        \o message.lastActivityReference
        \o message.reserved52

DecodeOrderEntryBody3(bytes) ==
    LET participantType == ReadBytes(bytes, 1) IN IF ~participantType.ok THEN Fail ELSE
    LET reserved1 == ReadBytes(participantType.rest, 1) IN IF ~reserved1.ok THEN Fail ELSE
    LET competitorPeriod == ReadBytes(reserved1.rest, 2) IN IF ~competitorPeriod.ok THEN Fail ELSE
    LET solicitorPeriod == ReadBytes(competitorPeriod.rest, 2) IN IF ~solicitorPeriod.ok THEN Fail ELSE
    LET modifiedCancelledBy == ReadBytes(solicitorPeriod.rest, 1) IN IF ~modifiedCancelledBy.ok THEN Fail ELSE
    LET secondReserved1 == ReadBytes(modifiedCancelledBy.rest, 1) IN IF ~secondReserved1.ok THEN Fail ELSE
    LET reasonCode == ReadBytes(secondReserved1.rest, 2) IN IF ~reasonCode.ok THEN Fail ELSE
    LET reserved4 == ReadBytes(reasonCode.rest, 4) IN IF ~reserved4.ok THEN Fail ELSE
    LET tokenNo == ReadBytes(reserved4.rest, 4) IN IF ~tokenNo.ok THEN Fail ELSE
    LET contractDesc == DecodeContractDesc3(tokenNo.rest) IN IF ~contractDesc.ok THEN Fail ELSE
    LET counterPartyBrokerId == ReadBytes(contractDesc.rest, 5) IN IF ~counterPartyBrokerId.ok THEN Fail ELSE
    LET thirdReserved1 == ReadBytes(counterPartyBrokerId.rest, 1) IN IF ~thirdReserved1.ok THEN Fail ELSE
    LET reserved2 == ReadBytes(thirdReserved1.rest, 2) IN IF ~reserved2.ok THEN Fail ELSE
    LET closeoutFlag == ReadBytes(reserved2.rest, 1) IN IF ~closeoutFlag.ok THEN Fail ELSE
    LET fourthReserved1 == ReadBytes(closeoutFlag.rest, 1) IN IF ~fourthReserved1.ok THEN Fail ELSE
    LET orderType == ReadBytes(fourthReserved1.rest, 2) IN IF ~orderType.ok THEN Fail ELSE
    LET orderNumber == ReadBytes(orderType.rest, 8) IN IF ~orderNumber.ok THEN Fail ELSE
    LET accountNumber == ReadBytes(orderNumber.rest, 10) IN IF ~accountNumber.ok THEN Fail ELSE
    LET bookType == ReadBytes(accountNumber.rest, 2) IN IF ~bookType.ok THEN Fail ELSE
    LET buySellIndicator == ReadBytes(bookType.rest, 2) IN IF ~buySellIndicator.ok THEN Fail ELSE
    LET disclosedVolume == ReadBytes(buySellIndicator.rest, 4) IN IF ~disclosedVolume.ok THEN Fail ELSE
    LET disclosedVolumeRemaining == ReadBytes(disclosedVolume.rest, 4) IN IF ~disclosedVolumeRemaining.ok THEN Fail ELSE
    LET totalVolumeRemaining == ReadBytes(disclosedVolumeRemaining.rest, 4) IN IF ~totalVolumeRemaining.ok THEN Fail ELSE
    LET volume == ReadBytes(totalVolumeRemaining.rest, 4) IN IF ~volume.ok THEN Fail ELSE
    LET volumeFilledToday == ReadBytes(volume.rest, 4) IN IF ~volumeFilledToday.ok THEN Fail ELSE
    LET price == ReadBytes(volumeFilledToday.rest, 4) IN IF ~price.ok THEN Fail ELSE
    LET triggerPrice == ReadBytes(price.rest, 4) IN IF ~triggerPrice.ok THEN Fail ELSE
    LET goodTillDate == ReadBytes(triggerPrice.rest, 4) IN IF ~goodTillDate.ok THEN Fail ELSE
    LET entryDateTime == ReadBytes(goodTillDate.rest, 4) IN IF ~entryDateTime.ok THEN Fail ELSE
    LET minimumFillAonVolume == ReadBytes(entryDateTime.rest, 4) IN IF ~minimumFillAonVolume.ok THEN Fail ELSE
    LET lastModified == ReadBytes(minimumFillAonVolume.rest, 4) IN IF ~lastModified.ok THEN Fail ELSE
    LET stOrderFlags == ReadBytes(lastModified.rest, 2) IN IF ~stOrderFlags.ok THEN Fail ELSE
    LET branchId == ReadBytes(stOrderFlags.rest, 2) IN IF ~branchId.ok THEN Fail ELSE
    LET traderId == ReadBytes(branchId.rest, 4) IN IF ~traderId.ok THEN Fail ELSE
    LET brokerId == ReadBytes(traderId.rest, 5) IN IF ~brokerId.ok THEN Fail ELSE
    LET cOrdFiller == ReadBytes(brokerId.rest, 24) IN IF ~cOrdFiller.ok THEN Fail ELSE
    LET openClose == ReadBytes(cOrdFiller.rest, 1) IN IF ~openClose.ok THEN Fail ELSE
    LET settlor == ReadBytes(openClose.rest, 12) IN IF ~settlor.ok THEN Fail ELSE
    LET proClientIndicator == ReadBytes(settlor.rest, 2) IN IF ~proClientIndicator.ok THEN Fail ELSE
    LET settlementPeriod == ReadBytes(proClientIndicator.rest, 2) IN IF ~settlementPeriod.ok THEN Fail ELSE
    LET additionalOrderFlags == ReadBytes(settlementPeriod.rest, 1) IN IF ~additionalOrderFlags.ok THEN Fail ELSE
    LET giveupFlag == ReadBytes(additionalOrderFlags.rest, 1) IN IF ~giveupFlag.ok THEN Fail ELSE
    LET reference == ReadBytes(giveupFlag.rest, 4) IN IF ~reference.ok THEN Fail ELSE
    LET nnfField == ReadBytes(reference.rest, 8) IN IF ~nnfField.ok THEN Fail ELSE
    LET mktReplay == ReadBytes(nnfField.rest, 8) IN IF ~mktReplay.ok THEN Fail ELSE
    LET echoBack == ReadBytes(mktReplay.rest, 16) IN IF ~echoBack.ok THEN Fail ELSE
    LET lastActivityReference == ReadBytes(echoBack.rest, 8) IN IF ~lastActivityReference.ok THEN Fail ELSE
    LET reserved52 == ReadBytes(lastActivityReference.rest, 52) IN IF ~reserved52.ok THEN Fail ELSE
    Ok([ participantType          |-> participantType.value,
         reserved1                |-> reserved1.value,
         competitorPeriod         |-> competitorPeriod.value,
         solicitorPeriod          |-> solicitorPeriod.value,
         modifiedCancelledBy      |-> modifiedCancelledBy.value,
         secondReserved1          |-> secondReserved1.value,
         reasonCode               |-> reasonCode.value,
         reserved4                |-> reserved4.value,
         tokenNo                  |-> tokenNo.value,
         contractDesc             |-> contractDesc.value,
         counterPartyBrokerId     |-> counterPartyBrokerId.value,
         thirdReserved1           |-> thirdReserved1.value,
         reserved2                |-> reserved2.value,
         closeoutFlag             |-> closeoutFlag.value,
         fourthReserved1          |-> fourthReserved1.value,
         orderType                |-> orderType.value,
         orderNumber              |-> orderNumber.value,
         accountNumber            |-> accountNumber.value,
         bookType                 |-> bookType.value,
         buySellIndicator         |-> buySellIndicator.value,
         disclosedVolume          |-> disclosedVolume.value,
         disclosedVolumeRemaining |-> disclosedVolumeRemaining.value,
         totalVolumeRemaining     |-> totalVolumeRemaining.value,
         volume                   |-> volume.value,
         volumeFilledToday        |-> volumeFilledToday.value,
         price                    |-> price.value,
         triggerPrice             |-> triggerPrice.value,
         goodTillDate             |-> goodTillDate.value,
         entryDateTime            |-> entryDateTime.value,
         minimumFillAonVolume     |-> minimumFillAonVolume.value,
         lastModified             |-> lastModified.value,
         stOrderFlags             |-> stOrderFlags.value,
         branchId                 |-> branchId.value,
         traderId                 |-> traderId.value,
         brokerId                 |-> brokerId.value,
         cOrdFiller               |-> cOrdFiller.value,
         openClose                |-> openClose.value,
         settlor                  |-> settlor.value,
         proClientIndicator       |-> proClientIndicator.value,
         settlementPeriod         |-> settlementPeriod.value,
         additionalOrderFlags     |-> additionalOrderFlags.value,
         giveupFlag               |-> giveupFlag.value,
         reference                |-> reference.value,
         nnfField                 |-> nnfField.value,
         mktReplay                |-> mktReplay.value,
         echoBack                 |-> echoBack.value,
         lastActivityReference    |-> lastActivityReference.value,
         reserved52               |-> reserved52.value ], reserved52.rest)

ZeroOrderEntryBody3 ==
    [ participantType          |-> [i \in 1 .. 1 |-> 0],
      reserved1                |-> [i \in 1 .. 1 |-> 0],
      competitorPeriod         |-> [i \in 1 .. 2 |-> 0],
      solicitorPeriod          |-> [i \in 1 .. 2 |-> 0],
      modifiedCancelledBy      |-> [i \in 1 .. 1 |-> 0],
      secondReserved1          |-> [i \in 1 .. 1 |-> 0],
      reasonCode               |-> [i \in 1 .. 2 |-> 0],
      reserved4                |-> [i \in 1 .. 4 |-> 0],
      tokenNo                  |-> [i \in 1 .. 4 |-> 0],
      contractDesc             |-> ZeroContractDesc3,
      counterPartyBrokerId     |-> [i \in 1 .. 5 |-> 0],
      thirdReserved1           |-> [i \in 1 .. 1 |-> 0],
      reserved2                |-> [i \in 1 .. 2 |-> 0],
      closeoutFlag             |-> [i \in 1 .. 1 |-> 0],
      fourthReserved1          |-> [i \in 1 .. 1 |-> 0],
      orderType                |-> [i \in 1 .. 2 |-> 0],
      orderNumber              |-> [i \in 1 .. 8 |-> 0],
      accountNumber            |-> [i \in 1 .. 10 |-> 0],
      bookType                 |-> [i \in 1 .. 2 |-> 0],
      buySellIndicator         |-> [i \in 1 .. 2 |-> 0],
      disclosedVolume          |-> [i \in 1 .. 4 |-> 0],
      disclosedVolumeRemaining |-> [i \in 1 .. 4 |-> 0],
      totalVolumeRemaining     |-> [i \in 1 .. 4 |-> 0],
      volume                   |-> [i \in 1 .. 4 |-> 0],
      volumeFilledToday        |-> [i \in 1 .. 4 |-> 0],
      price                    |-> [i \in 1 .. 4 |-> 0],
      triggerPrice             |-> [i \in 1 .. 4 |-> 0],
      goodTillDate             |-> [i \in 1 .. 4 |-> 0],
      entryDateTime            |-> [i \in 1 .. 4 |-> 0],
      minimumFillAonVolume     |-> [i \in 1 .. 4 |-> 0],
      lastModified             |-> [i \in 1 .. 4 |-> 0],
      stOrderFlags             |-> [i \in 1 .. 2 |-> 0],
      branchId                 |-> [i \in 1 .. 2 |-> 0],
      traderId                 |-> [i \in 1 .. 4 |-> 0],
      brokerId                 |-> [i \in 1 .. 5 |-> 0],
      cOrdFiller               |-> [i \in 1 .. 24 |-> 0],
      openClose                |-> [i \in 1 .. 1 |-> 0],
      settlor                  |-> [i \in 1 .. 12 |-> 0],
      proClientIndicator       |-> [i \in 1 .. 2 |-> 0],
      settlementPeriod         |-> [i \in 1 .. 2 |-> 0],
      additionalOrderFlags     |-> [i \in 1 .. 1 |-> 0],
      giveupFlag               |-> [i \in 1 .. 1 |-> 0],
      reference                |-> [i \in 1 .. 4 |-> 0],
      nnfField                 |-> [i \in 1 .. 8 |-> 0],
      mktReplay                |-> [i \in 1 .. 8 |-> 0],
      echoBack                 |-> [i \in 1 .. 16 |-> 0],
      lastActivityReference    |-> [i \in 1 .. 8 |-> 0],
      reserved52               |-> [i \in 1 .. 52 |-> 0] ]

(* Order Entry Body at zero, then each field in turn at the values it is checked at *)
CheckedOrderEntryBody3 ==
    { ZeroOrderEntryBody3 }
        \cup { [ZeroOrderEntryBody3 EXCEPT !.participantType = one] : one \in Sample(1) }
        \cup { [ZeroOrderEntryBody3 EXCEPT !.reserved1 = one] : one \in Sample(1) }
        \cup { [ZeroOrderEntryBody3 EXCEPT !.competitorPeriod = one] : one \in Sample(2) }
        \cup { [ZeroOrderEntryBody3 EXCEPT !.solicitorPeriod = one] : one \in Sample(2) }
        \cup { [ZeroOrderEntryBody3 EXCEPT !.modifiedCancelledBy = one] : one \in Sample(1) }
        \cup { [ZeroOrderEntryBody3 EXCEPT !.secondReserved1 = one] : one \in Sample(1) }
        \cup { [ZeroOrderEntryBody3 EXCEPT !.reasonCode = one] : one \in Sample(2) }
        \cup { [ZeroOrderEntryBody3 EXCEPT !.reserved4 = one] : one \in Sample(4) }
        \cup { [ZeroOrderEntryBody3 EXCEPT !.tokenNo = one] : one \in Sample(4) }
        \cup { [ZeroOrderEntryBody3 EXCEPT !.contractDesc = one] : one \in CheckedContractDesc3 }
        \cup { [ZeroOrderEntryBody3 EXCEPT !.counterPartyBrokerId = one] : one \in Sample(5) }
        \cup { [ZeroOrderEntryBody3 EXCEPT !.thirdReserved1 = one] : one \in Sample(1) }
        \cup { [ZeroOrderEntryBody3 EXCEPT !.reserved2 = one] : one \in Sample(2) }
        \cup { [ZeroOrderEntryBody3 EXCEPT !.closeoutFlag = one] : one \in Sample(1) }
        \cup { [ZeroOrderEntryBody3 EXCEPT !.fourthReserved1 = one] : one \in Sample(1) }
        \cup { [ZeroOrderEntryBody3 EXCEPT !.orderType = one] : one \in Sample(2) }
        \cup { [ZeroOrderEntryBody3 EXCEPT !.orderNumber = one] : one \in Sample(8) }
        \cup { [ZeroOrderEntryBody3 EXCEPT !.accountNumber = one] : one \in Sample(10) }
        \cup { [ZeroOrderEntryBody3 EXCEPT !.bookType = one] : one \in Sample(2) }
        \cup { [ZeroOrderEntryBody3 EXCEPT !.buySellIndicator = one] : one \in Sample(2) }
        \cup { [ZeroOrderEntryBody3 EXCEPT !.disclosedVolume = one] : one \in Sample(4) }
        \cup { [ZeroOrderEntryBody3 EXCEPT !.disclosedVolumeRemaining = one] : one \in Sample(4) }
        \cup { [ZeroOrderEntryBody3 EXCEPT !.totalVolumeRemaining = one] : one \in Sample(4) }
        \cup { [ZeroOrderEntryBody3 EXCEPT !.volume = one] : one \in Sample(4) }
        \cup { [ZeroOrderEntryBody3 EXCEPT !.volumeFilledToday = one] : one \in Sample(4) }
        \cup { [ZeroOrderEntryBody3 EXCEPT !.price = one] : one \in Sample(4) }
        \cup { [ZeroOrderEntryBody3 EXCEPT !.triggerPrice = one] : one \in Sample(4) }
        \cup { [ZeroOrderEntryBody3 EXCEPT !.goodTillDate = one] : one \in Sample(4) }
        \cup { [ZeroOrderEntryBody3 EXCEPT !.entryDateTime = one] : one \in Sample(4) }
        \cup { [ZeroOrderEntryBody3 EXCEPT !.minimumFillAonVolume = one] : one \in Sample(4) }
        \cup { [ZeroOrderEntryBody3 EXCEPT !.lastModified = one] : one \in Sample(4) }
        \cup { [ZeroOrderEntryBody3 EXCEPT !.stOrderFlags = one] : one \in Sample(2) }
        \cup { [ZeroOrderEntryBody3 EXCEPT !.branchId = one] : one \in Sample(2) }
        \cup { [ZeroOrderEntryBody3 EXCEPT !.traderId = one] : one \in Sample(4) }
        \cup { [ZeroOrderEntryBody3 EXCEPT !.brokerId = one] : one \in Sample(5) }
        \cup { [ZeroOrderEntryBody3 EXCEPT !.cOrdFiller = one] : one \in Sample(24) }
        \cup { [ZeroOrderEntryBody3 EXCEPT !.openClose = one] : one \in Sample(1) }
        \cup { [ZeroOrderEntryBody3 EXCEPT !.settlor = one] : one \in Sample(12) }
        \cup { [ZeroOrderEntryBody3 EXCEPT !.proClientIndicator = one] : one \in Sample(2) }
        \cup { [ZeroOrderEntryBody3 EXCEPT !.settlementPeriod = one] : one \in Sample(2) }
        \cup { [ZeroOrderEntryBody3 EXCEPT !.additionalOrderFlags = one] : one \in Sample(1) }
        \cup { [ZeroOrderEntryBody3 EXCEPT !.giveupFlag = one] : one \in Sample(1) }
        \cup { [ZeroOrderEntryBody3 EXCEPT !.reference = one] : one \in Sample(4) }
        \cup { [ZeroOrderEntryBody3 EXCEPT !.nnfField = one] : one \in Sample(8) }
        \cup { [ZeroOrderEntryBody3 EXCEPT !.mktReplay = one] : one \in Sample(8) }
        \cup { [ZeroOrderEntryBody3 EXCEPT !.echoBack = one] : one \in Sample(16) }
        \cup { [ZeroOrderEntryBody3 EXCEPT !.lastActivityReference = one] : one \in Sample(8) }
        \cup { [ZeroOrderEntryBody3 EXCEPT !.reserved52 = one] : one \in Sample(52) }

(***************************************************************************)
(* Order Cancellation Request Message: 276 bytes                           *)
(***************************************************************************)

OrderCancellationRequestMessage ==
    [ orderEntryBody : OrderEntryBody3 ]

EncodeOrderCancellationRequestMessage(message) ==
    EncodeOrderEntryBody3(message.orderEntryBody)

DecodeOrderCancellationRequestMessage(bytes) ==
    LET orderEntryBody == DecodeOrderEntryBody3(bytes) IN IF ~orderEntryBody.ok THEN Fail ELSE
    Ok([ orderEntryBody |-> orderEntryBody.value ], orderEntryBody.rest)

ZeroOrderCancellationRequestMessage ==
    [ orderEntryBody |-> ZeroOrderEntryBody3 ]

(* Order Cancellation Request Message at zero, then each field in turn at the values it is checked at *)
CheckedOrderCancellationRequestMessage ==
    { ZeroOrderCancellationRequestMessage }
        \cup { [ZeroOrderCancellationRequestMessage EXCEPT !.orderEntryBody = one] : one \in CheckedOrderEntryBody3 }

(***************************************************************************)
(* Contract Desc: 28 bytes                                                 *)
(***************************************************************************)

ContractDesc4 ==
    [ instrumentName : Sample(6),
      symbol         : Sample(10),
      expiryDate     : Sample(4),
      strikePrice    : Sample(4),
      optionType     : Sample(2),
      caLevel        : Sample(2) ]

EncodeContractDesc4(message) ==
    message.instrumentName
        \o message.symbol
        \o message.expiryDate
        \o message.strikePrice
        \o message.optionType
        \o message.caLevel

DecodeContractDesc4(bytes) ==
    LET instrumentName == ReadBytes(bytes, 6) IN IF ~instrumentName.ok THEN Fail ELSE
    LET symbol == ReadBytes(instrumentName.rest, 10) IN IF ~symbol.ok THEN Fail ELSE
    LET expiryDate == ReadBytes(symbol.rest, 4) IN IF ~expiryDate.ok THEN Fail ELSE
    LET strikePrice == ReadBytes(expiryDate.rest, 4) IN IF ~strikePrice.ok THEN Fail ELSE
    LET optionType == ReadBytes(strikePrice.rest, 2) IN IF ~optionType.ok THEN Fail ELSE
    LET caLevel == ReadBytes(optionType.rest, 2) IN IF ~caLevel.ok THEN Fail ELSE
    Ok([ instrumentName |-> instrumentName.value,
         symbol         |-> symbol.value,
         expiryDate     |-> expiryDate.value,
         strikePrice    |-> strikePrice.value,
         optionType     |-> optionType.value,
         caLevel        |-> caLevel.value ], caLevel.rest)

ZeroContractDesc4 ==
    [ instrumentName |-> [i \in 1 .. 6 |-> 0],
      symbol         |-> [i \in 1 .. 10 |-> 0],
      expiryDate     |-> [i \in 1 .. 4 |-> 0],
      strikePrice    |-> [i \in 1 .. 4 |-> 0],
      optionType     |-> [i \in 1 .. 2 |-> 0],
      caLevel        |-> [i \in 1 .. 2 |-> 0] ]

(* Contract Desc at zero, then each field in turn at the values it is checked at *)
CheckedContractDesc4 ==
    { ZeroContractDesc4 }
        \cup { [ZeroContractDesc4 EXCEPT !.instrumentName = one] : one \in Sample(6) }
        \cup { [ZeroContractDesc4 EXCEPT !.symbol = one] : one \in Sample(10) }
        \cup { [ZeroContractDesc4 EXCEPT !.expiryDate = one] : one \in Sample(4) }
        \cup { [ZeroContractDesc4 EXCEPT !.strikePrice = one] : one \in Sample(4) }
        \cup { [ZeroContractDesc4 EXCEPT !.optionType = one] : one \in Sample(2) }
        \cup { [ZeroContractDesc4 EXCEPT !.caLevel = one] : one \in Sample(2) }

(***************************************************************************)
(* Order Entry Body: 276 bytes                                             *)
(***************************************************************************)

OrderEntryBody4 ==
    [ participantType          : Sample(1),
      reserved1                : Sample(1),
      competitorPeriod         : Sample(2),
      solicitorPeriod          : Sample(2),
      modifiedCancelledBy      : Sample(1),
      secondReserved1          : Sample(1),
      reasonCode               : Sample(2),
      reserved4                : Sample(4),
      tokenNo                  : Sample(4),
      contractDesc             : ContractDesc4,
      counterPartyBrokerId     : Sample(5),
      thirdReserved1           : Sample(1),
      reserved2                : Sample(2),
      closeoutFlag             : Sample(1),
      fourthReserved1          : Sample(1),
      orderType                : Sample(2),
      orderNumber              : Sample(8),
      accountNumber            : Sample(10),
      bookType                 : Sample(2),
      buySellIndicator         : Sample(2),
      disclosedVolume          : Sample(4),
      disclosedVolumeRemaining : Sample(4),
      totalVolumeRemaining     : Sample(4),
      volume                   : Sample(4),
      volumeFilledToday        : Sample(4),
      price                    : Sample(4),
      triggerPrice             : Sample(4),
      goodTillDate             : Sample(4),
      entryDateTime            : Sample(4),
      minimumFillAonVolume     : Sample(4),
      lastModified             : Sample(4),
      stOrderFlags             : Sample(2),
      branchId                 : Sample(2),
      traderId                 : Sample(4),
      brokerId                 : Sample(5),
      cOrdFiller               : Sample(24),
      openClose                : Sample(1),
      settlor                  : Sample(12),
      proClientIndicator       : Sample(2),
      settlementPeriod         : Sample(2),
      additionalOrderFlags     : Sample(1),
      giveupFlag               : Sample(1),
      reference                : Sample(4),
      nnfField                 : Sample(8),
      mktReplay                : Sample(8),
      echoBack                 : Sample(16),
      lastActivityReference    : Sample(8),
      reserved52               : Sample(52) ]

EncodeOrderEntryBody4(message) ==
    message.participantType
        \o message.reserved1
        \o message.competitorPeriod
        \o message.solicitorPeriod
        \o message.modifiedCancelledBy
        \o message.secondReserved1
        \o message.reasonCode
        \o message.reserved4
        \o message.tokenNo
        \o EncodeContractDesc4(message.contractDesc)
        \o message.counterPartyBrokerId
        \o message.thirdReserved1
        \o message.reserved2
        \o message.closeoutFlag
        \o message.fourthReserved1
        \o message.orderType
        \o message.orderNumber
        \o message.accountNumber
        \o message.bookType
        \o message.buySellIndicator
        \o message.disclosedVolume
        \o message.disclosedVolumeRemaining
        \o message.totalVolumeRemaining
        \o message.volume
        \o message.volumeFilledToday
        \o message.price
        \o message.triggerPrice
        \o message.goodTillDate
        \o message.entryDateTime
        \o message.minimumFillAonVolume
        \o message.lastModified
        \o message.stOrderFlags
        \o message.branchId
        \o message.traderId
        \o message.brokerId
        \o message.cOrdFiller
        \o message.openClose
        \o message.settlor
        \o message.proClientIndicator
        \o message.settlementPeriod
        \o message.additionalOrderFlags
        \o message.giveupFlag
        \o message.reference
        \o message.nnfField
        \o message.mktReplay
        \o message.echoBack
        \o message.lastActivityReference
        \o message.reserved52

DecodeOrderEntryBody4(bytes) ==
    LET participantType == ReadBytes(bytes, 1) IN IF ~participantType.ok THEN Fail ELSE
    LET reserved1 == ReadBytes(participantType.rest, 1) IN IF ~reserved1.ok THEN Fail ELSE
    LET competitorPeriod == ReadBytes(reserved1.rest, 2) IN IF ~competitorPeriod.ok THEN Fail ELSE
    LET solicitorPeriod == ReadBytes(competitorPeriod.rest, 2) IN IF ~solicitorPeriod.ok THEN Fail ELSE
    LET modifiedCancelledBy == ReadBytes(solicitorPeriod.rest, 1) IN IF ~modifiedCancelledBy.ok THEN Fail ELSE
    LET secondReserved1 == ReadBytes(modifiedCancelledBy.rest, 1) IN IF ~secondReserved1.ok THEN Fail ELSE
    LET reasonCode == ReadBytes(secondReserved1.rest, 2) IN IF ~reasonCode.ok THEN Fail ELSE
    LET reserved4 == ReadBytes(reasonCode.rest, 4) IN IF ~reserved4.ok THEN Fail ELSE
    LET tokenNo == ReadBytes(reserved4.rest, 4) IN IF ~tokenNo.ok THEN Fail ELSE
    LET contractDesc == DecodeContractDesc4(tokenNo.rest) IN IF ~contractDesc.ok THEN Fail ELSE
    LET counterPartyBrokerId == ReadBytes(contractDesc.rest, 5) IN IF ~counterPartyBrokerId.ok THEN Fail ELSE
    LET thirdReserved1 == ReadBytes(counterPartyBrokerId.rest, 1) IN IF ~thirdReserved1.ok THEN Fail ELSE
    LET reserved2 == ReadBytes(thirdReserved1.rest, 2) IN IF ~reserved2.ok THEN Fail ELSE
    LET closeoutFlag == ReadBytes(reserved2.rest, 1) IN IF ~closeoutFlag.ok THEN Fail ELSE
    LET fourthReserved1 == ReadBytes(closeoutFlag.rest, 1) IN IF ~fourthReserved1.ok THEN Fail ELSE
    LET orderType == ReadBytes(fourthReserved1.rest, 2) IN IF ~orderType.ok THEN Fail ELSE
    LET orderNumber == ReadBytes(orderType.rest, 8) IN IF ~orderNumber.ok THEN Fail ELSE
    LET accountNumber == ReadBytes(orderNumber.rest, 10) IN IF ~accountNumber.ok THEN Fail ELSE
    LET bookType == ReadBytes(accountNumber.rest, 2) IN IF ~bookType.ok THEN Fail ELSE
    LET buySellIndicator == ReadBytes(bookType.rest, 2) IN IF ~buySellIndicator.ok THEN Fail ELSE
    LET disclosedVolume == ReadBytes(buySellIndicator.rest, 4) IN IF ~disclosedVolume.ok THEN Fail ELSE
    LET disclosedVolumeRemaining == ReadBytes(disclosedVolume.rest, 4) IN IF ~disclosedVolumeRemaining.ok THEN Fail ELSE
    LET totalVolumeRemaining == ReadBytes(disclosedVolumeRemaining.rest, 4) IN IF ~totalVolumeRemaining.ok THEN Fail ELSE
    LET volume == ReadBytes(totalVolumeRemaining.rest, 4) IN IF ~volume.ok THEN Fail ELSE
    LET volumeFilledToday == ReadBytes(volume.rest, 4) IN IF ~volumeFilledToday.ok THEN Fail ELSE
    LET price == ReadBytes(volumeFilledToday.rest, 4) IN IF ~price.ok THEN Fail ELSE
    LET triggerPrice == ReadBytes(price.rest, 4) IN IF ~triggerPrice.ok THEN Fail ELSE
    LET goodTillDate == ReadBytes(triggerPrice.rest, 4) IN IF ~goodTillDate.ok THEN Fail ELSE
    LET entryDateTime == ReadBytes(goodTillDate.rest, 4) IN IF ~entryDateTime.ok THEN Fail ELSE
    LET minimumFillAonVolume == ReadBytes(entryDateTime.rest, 4) IN IF ~minimumFillAonVolume.ok THEN Fail ELSE
    LET lastModified == ReadBytes(minimumFillAonVolume.rest, 4) IN IF ~lastModified.ok THEN Fail ELSE
    LET stOrderFlags == ReadBytes(lastModified.rest, 2) IN IF ~stOrderFlags.ok THEN Fail ELSE
    LET branchId == ReadBytes(stOrderFlags.rest, 2) IN IF ~branchId.ok THEN Fail ELSE
    LET traderId == ReadBytes(branchId.rest, 4) IN IF ~traderId.ok THEN Fail ELSE
    LET brokerId == ReadBytes(traderId.rest, 5) IN IF ~brokerId.ok THEN Fail ELSE
    LET cOrdFiller == ReadBytes(brokerId.rest, 24) IN IF ~cOrdFiller.ok THEN Fail ELSE
    LET openClose == ReadBytes(cOrdFiller.rest, 1) IN IF ~openClose.ok THEN Fail ELSE
    LET settlor == ReadBytes(openClose.rest, 12) IN IF ~settlor.ok THEN Fail ELSE
    LET proClientIndicator == ReadBytes(settlor.rest, 2) IN IF ~proClientIndicator.ok THEN Fail ELSE
    LET settlementPeriod == ReadBytes(proClientIndicator.rest, 2) IN IF ~settlementPeriod.ok THEN Fail ELSE
    LET additionalOrderFlags == ReadBytes(settlementPeriod.rest, 1) IN IF ~additionalOrderFlags.ok THEN Fail ELSE
    LET giveupFlag == ReadBytes(additionalOrderFlags.rest, 1) IN IF ~giveupFlag.ok THEN Fail ELSE
    LET reference == ReadBytes(giveupFlag.rest, 4) IN IF ~reference.ok THEN Fail ELSE
    LET nnfField == ReadBytes(reference.rest, 8) IN IF ~nnfField.ok THEN Fail ELSE
    LET mktReplay == ReadBytes(nnfField.rest, 8) IN IF ~mktReplay.ok THEN Fail ELSE
    LET echoBack == ReadBytes(mktReplay.rest, 16) IN IF ~echoBack.ok THEN Fail ELSE
    LET lastActivityReference == ReadBytes(echoBack.rest, 8) IN IF ~lastActivityReference.ok THEN Fail ELSE
    LET reserved52 == ReadBytes(lastActivityReference.rest, 52) IN IF ~reserved52.ok THEN Fail ELSE
    Ok([ participantType          |-> participantType.value,
         reserved1                |-> reserved1.value,
         competitorPeriod         |-> competitorPeriod.value,
         solicitorPeriod          |-> solicitorPeriod.value,
         modifiedCancelledBy      |-> modifiedCancelledBy.value,
         secondReserved1          |-> secondReserved1.value,
         reasonCode               |-> reasonCode.value,
         reserved4                |-> reserved4.value,
         tokenNo                  |-> tokenNo.value,
         contractDesc             |-> contractDesc.value,
         counterPartyBrokerId     |-> counterPartyBrokerId.value,
         thirdReserved1           |-> thirdReserved1.value,
         reserved2                |-> reserved2.value,
         closeoutFlag             |-> closeoutFlag.value,
         fourthReserved1          |-> fourthReserved1.value,
         orderType                |-> orderType.value,
         orderNumber              |-> orderNumber.value,
         accountNumber            |-> accountNumber.value,
         bookType                 |-> bookType.value,
         buySellIndicator         |-> buySellIndicator.value,
         disclosedVolume          |-> disclosedVolume.value,
         disclosedVolumeRemaining |-> disclosedVolumeRemaining.value,
         totalVolumeRemaining     |-> totalVolumeRemaining.value,
         volume                   |-> volume.value,
         volumeFilledToday        |-> volumeFilledToday.value,
         price                    |-> price.value,
         triggerPrice             |-> triggerPrice.value,
         goodTillDate             |-> goodTillDate.value,
         entryDateTime            |-> entryDateTime.value,
         minimumFillAonVolume     |-> minimumFillAonVolume.value,
         lastModified             |-> lastModified.value,
         stOrderFlags             |-> stOrderFlags.value,
         branchId                 |-> branchId.value,
         traderId                 |-> traderId.value,
         brokerId                 |-> brokerId.value,
         cOrdFiller               |-> cOrdFiller.value,
         openClose                |-> openClose.value,
         settlor                  |-> settlor.value,
         proClientIndicator       |-> proClientIndicator.value,
         settlementPeriod         |-> settlementPeriod.value,
         additionalOrderFlags     |-> additionalOrderFlags.value,
         giveupFlag               |-> giveupFlag.value,
         reference                |-> reference.value,
         nnfField                 |-> nnfField.value,
         mktReplay                |-> mktReplay.value,
         echoBack                 |-> echoBack.value,
         lastActivityReference    |-> lastActivityReference.value,
         reserved52               |-> reserved52.value ], reserved52.rest)

ZeroOrderEntryBody4 ==
    [ participantType          |-> [i \in 1 .. 1 |-> 0],
      reserved1                |-> [i \in 1 .. 1 |-> 0],
      competitorPeriod         |-> [i \in 1 .. 2 |-> 0],
      solicitorPeriod          |-> [i \in 1 .. 2 |-> 0],
      modifiedCancelledBy      |-> [i \in 1 .. 1 |-> 0],
      secondReserved1          |-> [i \in 1 .. 1 |-> 0],
      reasonCode               |-> [i \in 1 .. 2 |-> 0],
      reserved4                |-> [i \in 1 .. 4 |-> 0],
      tokenNo                  |-> [i \in 1 .. 4 |-> 0],
      contractDesc             |-> ZeroContractDesc4,
      counterPartyBrokerId     |-> [i \in 1 .. 5 |-> 0],
      thirdReserved1           |-> [i \in 1 .. 1 |-> 0],
      reserved2                |-> [i \in 1 .. 2 |-> 0],
      closeoutFlag             |-> [i \in 1 .. 1 |-> 0],
      fourthReserved1          |-> [i \in 1 .. 1 |-> 0],
      orderType                |-> [i \in 1 .. 2 |-> 0],
      orderNumber              |-> [i \in 1 .. 8 |-> 0],
      accountNumber            |-> [i \in 1 .. 10 |-> 0],
      bookType                 |-> [i \in 1 .. 2 |-> 0],
      buySellIndicator         |-> [i \in 1 .. 2 |-> 0],
      disclosedVolume          |-> [i \in 1 .. 4 |-> 0],
      disclosedVolumeRemaining |-> [i \in 1 .. 4 |-> 0],
      totalVolumeRemaining     |-> [i \in 1 .. 4 |-> 0],
      volume                   |-> [i \in 1 .. 4 |-> 0],
      volumeFilledToday        |-> [i \in 1 .. 4 |-> 0],
      price                    |-> [i \in 1 .. 4 |-> 0],
      triggerPrice             |-> [i \in 1 .. 4 |-> 0],
      goodTillDate             |-> [i \in 1 .. 4 |-> 0],
      entryDateTime            |-> [i \in 1 .. 4 |-> 0],
      minimumFillAonVolume     |-> [i \in 1 .. 4 |-> 0],
      lastModified             |-> [i \in 1 .. 4 |-> 0],
      stOrderFlags             |-> [i \in 1 .. 2 |-> 0],
      branchId                 |-> [i \in 1 .. 2 |-> 0],
      traderId                 |-> [i \in 1 .. 4 |-> 0],
      brokerId                 |-> [i \in 1 .. 5 |-> 0],
      cOrdFiller               |-> [i \in 1 .. 24 |-> 0],
      openClose                |-> [i \in 1 .. 1 |-> 0],
      settlor                  |-> [i \in 1 .. 12 |-> 0],
      proClientIndicator       |-> [i \in 1 .. 2 |-> 0],
      settlementPeriod         |-> [i \in 1 .. 2 |-> 0],
      additionalOrderFlags     |-> [i \in 1 .. 1 |-> 0],
      giveupFlag               |-> [i \in 1 .. 1 |-> 0],
      reference                |-> [i \in 1 .. 4 |-> 0],
      nnfField                 |-> [i \in 1 .. 8 |-> 0],
      mktReplay                |-> [i \in 1 .. 8 |-> 0],
      echoBack                 |-> [i \in 1 .. 16 |-> 0],
      lastActivityReference    |-> [i \in 1 .. 8 |-> 0],
      reserved52               |-> [i \in 1 .. 52 |-> 0] ]

(* Order Entry Body at zero, then each field in turn at the values it is checked at *)
CheckedOrderEntryBody4 ==
    { ZeroOrderEntryBody4 }
        \cup { [ZeroOrderEntryBody4 EXCEPT !.participantType = one] : one \in Sample(1) }
        \cup { [ZeroOrderEntryBody4 EXCEPT !.reserved1 = one] : one \in Sample(1) }
        \cup { [ZeroOrderEntryBody4 EXCEPT !.competitorPeriod = one] : one \in Sample(2) }
        \cup { [ZeroOrderEntryBody4 EXCEPT !.solicitorPeriod = one] : one \in Sample(2) }
        \cup { [ZeroOrderEntryBody4 EXCEPT !.modifiedCancelledBy = one] : one \in Sample(1) }
        \cup { [ZeroOrderEntryBody4 EXCEPT !.secondReserved1 = one] : one \in Sample(1) }
        \cup { [ZeroOrderEntryBody4 EXCEPT !.reasonCode = one] : one \in Sample(2) }
        \cup { [ZeroOrderEntryBody4 EXCEPT !.reserved4 = one] : one \in Sample(4) }
        \cup { [ZeroOrderEntryBody4 EXCEPT !.tokenNo = one] : one \in Sample(4) }
        \cup { [ZeroOrderEntryBody4 EXCEPT !.contractDesc = one] : one \in CheckedContractDesc4 }
        \cup { [ZeroOrderEntryBody4 EXCEPT !.counterPartyBrokerId = one] : one \in Sample(5) }
        \cup { [ZeroOrderEntryBody4 EXCEPT !.thirdReserved1 = one] : one \in Sample(1) }
        \cup { [ZeroOrderEntryBody4 EXCEPT !.reserved2 = one] : one \in Sample(2) }
        \cup { [ZeroOrderEntryBody4 EXCEPT !.closeoutFlag = one] : one \in Sample(1) }
        \cup { [ZeroOrderEntryBody4 EXCEPT !.fourthReserved1 = one] : one \in Sample(1) }
        \cup { [ZeroOrderEntryBody4 EXCEPT !.orderType = one] : one \in Sample(2) }
        \cup { [ZeroOrderEntryBody4 EXCEPT !.orderNumber = one] : one \in Sample(8) }
        \cup { [ZeroOrderEntryBody4 EXCEPT !.accountNumber = one] : one \in Sample(10) }
        \cup { [ZeroOrderEntryBody4 EXCEPT !.bookType = one] : one \in Sample(2) }
        \cup { [ZeroOrderEntryBody4 EXCEPT !.buySellIndicator = one] : one \in Sample(2) }
        \cup { [ZeroOrderEntryBody4 EXCEPT !.disclosedVolume = one] : one \in Sample(4) }
        \cup { [ZeroOrderEntryBody4 EXCEPT !.disclosedVolumeRemaining = one] : one \in Sample(4) }
        \cup { [ZeroOrderEntryBody4 EXCEPT !.totalVolumeRemaining = one] : one \in Sample(4) }
        \cup { [ZeroOrderEntryBody4 EXCEPT !.volume = one] : one \in Sample(4) }
        \cup { [ZeroOrderEntryBody4 EXCEPT !.volumeFilledToday = one] : one \in Sample(4) }
        \cup { [ZeroOrderEntryBody4 EXCEPT !.price = one] : one \in Sample(4) }
        \cup { [ZeroOrderEntryBody4 EXCEPT !.triggerPrice = one] : one \in Sample(4) }
        \cup { [ZeroOrderEntryBody4 EXCEPT !.goodTillDate = one] : one \in Sample(4) }
        \cup { [ZeroOrderEntryBody4 EXCEPT !.entryDateTime = one] : one \in Sample(4) }
        \cup { [ZeroOrderEntryBody4 EXCEPT !.minimumFillAonVolume = one] : one \in Sample(4) }
        \cup { [ZeroOrderEntryBody4 EXCEPT !.lastModified = one] : one \in Sample(4) }
        \cup { [ZeroOrderEntryBody4 EXCEPT !.stOrderFlags = one] : one \in Sample(2) }
        \cup { [ZeroOrderEntryBody4 EXCEPT !.branchId = one] : one \in Sample(2) }
        \cup { [ZeroOrderEntryBody4 EXCEPT !.traderId = one] : one \in Sample(4) }
        \cup { [ZeroOrderEntryBody4 EXCEPT !.brokerId = one] : one \in Sample(5) }
        \cup { [ZeroOrderEntryBody4 EXCEPT !.cOrdFiller = one] : one \in Sample(24) }
        \cup { [ZeroOrderEntryBody4 EXCEPT !.openClose = one] : one \in Sample(1) }
        \cup { [ZeroOrderEntryBody4 EXCEPT !.settlor = one] : one \in Sample(12) }
        \cup { [ZeroOrderEntryBody4 EXCEPT !.proClientIndicator = one] : one \in Sample(2) }
        \cup { [ZeroOrderEntryBody4 EXCEPT !.settlementPeriod = one] : one \in Sample(2) }
        \cup { [ZeroOrderEntryBody4 EXCEPT !.additionalOrderFlags = one] : one \in Sample(1) }
        \cup { [ZeroOrderEntryBody4 EXCEPT !.giveupFlag = one] : one \in Sample(1) }
        \cup { [ZeroOrderEntryBody4 EXCEPT !.reference = one] : one \in Sample(4) }
        \cup { [ZeroOrderEntryBody4 EXCEPT !.nnfField = one] : one \in Sample(8) }
        \cup { [ZeroOrderEntryBody4 EXCEPT !.mktReplay = one] : one \in Sample(8) }
        \cup { [ZeroOrderEntryBody4 EXCEPT !.echoBack = one] : one \in Sample(16) }
        \cup { [ZeroOrderEntryBody4 EXCEPT !.lastActivityReference = one] : one \in Sample(8) }
        \cup { [ZeroOrderEntryBody4 EXCEPT !.reserved52 = one] : one \in Sample(52) }

(***************************************************************************)
(* Kill Switch Request Message: 276 bytes                                  *)
(***************************************************************************)

KillSwitchRequestMessage ==
    [ orderEntryBody : OrderEntryBody4 ]

EncodeKillSwitchRequestMessage(message) ==
    EncodeOrderEntryBody4(message.orderEntryBody)

DecodeKillSwitchRequestMessage(bytes) ==
    LET orderEntryBody == DecodeOrderEntryBody4(bytes) IN IF ~orderEntryBody.ok THEN Fail ELSE
    Ok([ orderEntryBody |-> orderEntryBody.value ], orderEntryBody.rest)

ZeroKillSwitchRequestMessage ==
    [ orderEntryBody |-> ZeroOrderEntryBody4 ]

(* Kill Switch Request Message at zero, then each field in turn at the values it is checked at *)
CheckedKillSwitchRequestMessage ==
    { ZeroKillSwitchRequestMessage }
        \cup { [ZeroKillSwitchRequestMessage EXCEPT !.orderEntryBody = one] : one \in CheckedOrderEntryBody4 }

(***************************************************************************)
(* Price Modification Message: 66 bytes                                    *)
(***************************************************************************)

PriceModificationMessage ==
    [ tokenNo               : Sample(4),
      traderId              : Sample(4),
      orderNumber           : Sample(8),
      buySell               : Sample(2),
      price                 : Sample(4),
      volume                : Sample(4),
      lastModified          : Sample(4),
      reference             : Sample(4),
      lastActivityReference : Sample(8),
      reserved24            : Sample(24) ]

EncodePriceModificationMessage(message) ==
    message.tokenNo
        \o message.traderId
        \o message.orderNumber
        \o message.buySell
        \o message.price
        \o message.volume
        \o message.lastModified
        \o message.reference
        \o message.lastActivityReference
        \o message.reserved24

DecodePriceModificationMessage(bytes) ==
    LET tokenNo == ReadBytes(bytes, 4) IN IF ~tokenNo.ok THEN Fail ELSE
    LET traderId == ReadBytes(tokenNo.rest, 4) IN IF ~traderId.ok THEN Fail ELSE
    LET orderNumber == ReadBytes(traderId.rest, 8) IN IF ~orderNumber.ok THEN Fail ELSE
    LET buySell == ReadBytes(orderNumber.rest, 2) IN IF ~buySell.ok THEN Fail ELSE
    LET price == ReadBytes(buySell.rest, 4) IN IF ~price.ok THEN Fail ELSE
    LET volume == ReadBytes(price.rest, 4) IN IF ~volume.ok THEN Fail ELSE
    LET lastModified == ReadBytes(volume.rest, 4) IN IF ~lastModified.ok THEN Fail ELSE
    LET reference == ReadBytes(lastModified.rest, 4) IN IF ~reference.ok THEN Fail ELSE
    LET lastActivityReference == ReadBytes(reference.rest, 8) IN IF ~lastActivityReference.ok THEN Fail ELSE
    LET reserved24 == ReadBytes(lastActivityReference.rest, 24) IN IF ~reserved24.ok THEN Fail ELSE
    Ok([ tokenNo               |-> tokenNo.value,
         traderId              |-> traderId.value,
         orderNumber           |-> orderNumber.value,
         buySell               |-> buySell.value,
         price                 |-> price.value,
         volume                |-> volume.value,
         lastModified          |-> lastModified.value,
         reference             |-> reference.value,
         lastActivityReference |-> lastActivityReference.value,
         reserved24            |-> reserved24.value ], reserved24.rest)

ZeroPriceModificationMessage ==
    [ tokenNo               |-> [i \in 1 .. 4 |-> 0],
      traderId              |-> [i \in 1 .. 4 |-> 0],
      orderNumber           |-> [i \in 1 .. 8 |-> 0],
      buySell               |-> [i \in 1 .. 2 |-> 0],
      price                 |-> [i \in 1 .. 4 |-> 0],
      volume                |-> [i \in 1 .. 4 |-> 0],
      lastModified          |-> [i \in 1 .. 4 |-> 0],
      reference             |-> [i \in 1 .. 4 |-> 0],
      lastActivityReference |-> [i \in 1 .. 8 |-> 0],
      reserved24            |-> [i \in 1 .. 24 |-> 0] ]

(* Price Modification Message at zero, then each field in turn at the values it is checked at *)
CheckedPriceModificationMessage ==
    { ZeroPriceModificationMessage }
        \cup { [ZeroPriceModificationMessage EXCEPT !.tokenNo = one] : one \in Sample(4) }
        \cup { [ZeroPriceModificationMessage EXCEPT !.traderId = one] : one \in Sample(4) }
        \cup { [ZeroPriceModificationMessage EXCEPT !.orderNumber = one] : one \in Sample(8) }
        \cup { [ZeroPriceModificationMessage EXCEPT !.buySell = one] : one \in Sample(2) }
        \cup { [ZeroPriceModificationMessage EXCEPT !.price = one] : one \in Sample(4) }
        \cup { [ZeroPriceModificationMessage EXCEPT !.volume = one] : one \in Sample(4) }
        \cup { [ZeroPriceModificationMessage EXCEPT !.lastModified = one] : one \in Sample(4) }
        \cup { [ZeroPriceModificationMessage EXCEPT !.reference = one] : one \in Sample(4) }
        \cup { [ZeroPriceModificationMessage EXCEPT !.lastActivityReference = one] : one \in Sample(8) }
        \cup { [ZeroPriceModificationMessage EXCEPT !.reserved24 = one] : one \in Sample(24) }

(***************************************************************************)
(* Contract Desc: 28 bytes                                                 *)
(***************************************************************************)

ContractDesc5 ==
    [ instrumentName : Sample(6),
      symbol         : Sample(10),
      expiryDate     : Sample(4),
      strikePrice    : Sample(4),
      optionType     : Sample(2),
      caLevel        : Sample(2) ]

EncodeContractDesc5(message) ==
    message.instrumentName
        \o message.symbol
        \o message.expiryDate
        \o message.strikePrice
        \o message.optionType
        \o message.caLevel

DecodeContractDesc5(bytes) ==
    LET instrumentName == ReadBytes(bytes, 6) IN IF ~instrumentName.ok THEN Fail ELSE
    LET symbol == ReadBytes(instrumentName.rest, 10) IN IF ~symbol.ok THEN Fail ELSE
    LET expiryDate == ReadBytes(symbol.rest, 4) IN IF ~expiryDate.ok THEN Fail ELSE
    LET strikePrice == ReadBytes(expiryDate.rest, 4) IN IF ~strikePrice.ok THEN Fail ELSE
    LET optionType == ReadBytes(strikePrice.rest, 2) IN IF ~optionType.ok THEN Fail ELSE
    LET caLevel == ReadBytes(optionType.rest, 2) IN IF ~caLevel.ok THEN Fail ELSE
    Ok([ instrumentName |-> instrumentName.value,
         symbol         |-> symbol.value,
         expiryDate     |-> expiryDate.value,
         strikePrice    |-> strikePrice.value,
         optionType     |-> optionType.value,
         caLevel        |-> caLevel.value ], caLevel.rest)

ZeroContractDesc5 ==
    [ instrumentName |-> [i \in 1 .. 6 |-> 0],
      symbol         |-> [i \in 1 .. 10 |-> 0],
      expiryDate     |-> [i \in 1 .. 4 |-> 0],
      strikePrice    |-> [i \in 1 .. 4 |-> 0],
      optionType     |-> [i \in 1 .. 2 |-> 0],
      caLevel        |-> [i \in 1 .. 2 |-> 0] ]

(* Contract Desc at zero, then each field in turn at the values it is checked at *)
CheckedContractDesc5 ==
    { ZeroContractDesc5 }
        \cup { [ZeroContractDesc5 EXCEPT !.instrumentName = one] : one \in Sample(6) }
        \cup { [ZeroContractDesc5 EXCEPT !.symbol = one] : one \in Sample(10) }
        \cup { [ZeroContractDesc5 EXCEPT !.expiryDate = one] : one \in Sample(4) }
        \cup { [ZeroContractDesc5 EXCEPT !.strikePrice = one] : one \in Sample(4) }
        \cup { [ZeroContractDesc5 EXCEPT !.optionType = one] : one \in Sample(2) }
        \cup { [ZeroContractDesc5 EXCEPT !.caLevel = one] : one \in Sample(2) }

(***************************************************************************)
(* Trade Inquiry Body: 194 bytes                                           *)
(***************************************************************************)

TradeInquiryBody ==
    [ tokenNo           : Sample(4),
      contractDesc      : ContractDesc5,
      fillNumber        : Sample(4),
      fillQuantity      : Sample(4),
      fillPrice         : Sample(4),
      mktType           : Sample(1),
      buyOpenClose      : Sample(1),
      newVolume         : Sample(4),
      buyBrokerId       : Sample(5),
      sellBrokerId      : Sample(5),
      traderId          : Sample(4),
      requestedBy       : Sample(1),
      sellOpenClose     : Sample(1),
      buyAccountNumber  : Sample(10),
      sellAccountNumber : Sample(10),
      buyParticipant    : Sample(12),
      sellParticipant   : Sample(12),
      reserved2         : Sample(2),
      buyGiveupFlag     : Sample(1),
      sellGiveupFlag    : Sample(1),
      reserved80        : Sample(80) ]

EncodeTradeInquiryBody(message) ==
    message.tokenNo
        \o EncodeContractDesc5(message.contractDesc)
        \o message.fillNumber
        \o message.fillQuantity
        \o message.fillPrice
        \o message.mktType
        \o message.buyOpenClose
        \o message.newVolume
        \o message.buyBrokerId
        \o message.sellBrokerId
        \o message.traderId
        \o message.requestedBy
        \o message.sellOpenClose
        \o message.buyAccountNumber
        \o message.sellAccountNumber
        \o message.buyParticipant
        \o message.sellParticipant
        \o message.reserved2
        \o message.buyGiveupFlag
        \o message.sellGiveupFlag
        \o message.reserved80

DecodeTradeInquiryBody(bytes) ==
    LET tokenNo == ReadBytes(bytes, 4) IN IF ~tokenNo.ok THEN Fail ELSE
    LET contractDesc == DecodeContractDesc5(tokenNo.rest) IN IF ~contractDesc.ok THEN Fail ELSE
    LET fillNumber == ReadBytes(contractDesc.rest, 4) IN IF ~fillNumber.ok THEN Fail ELSE
    LET fillQuantity == ReadBytes(fillNumber.rest, 4) IN IF ~fillQuantity.ok THEN Fail ELSE
    LET fillPrice == ReadBytes(fillQuantity.rest, 4) IN IF ~fillPrice.ok THEN Fail ELSE
    LET mktType == ReadBytes(fillPrice.rest, 1) IN IF ~mktType.ok THEN Fail ELSE
    LET buyOpenClose == ReadBytes(mktType.rest, 1) IN IF ~buyOpenClose.ok THEN Fail ELSE
    LET newVolume == ReadBytes(buyOpenClose.rest, 4) IN IF ~newVolume.ok THEN Fail ELSE
    LET buyBrokerId == ReadBytes(newVolume.rest, 5) IN IF ~buyBrokerId.ok THEN Fail ELSE
    LET sellBrokerId == ReadBytes(buyBrokerId.rest, 5) IN IF ~sellBrokerId.ok THEN Fail ELSE
    LET traderId == ReadBytes(sellBrokerId.rest, 4) IN IF ~traderId.ok THEN Fail ELSE
    LET requestedBy == ReadBytes(traderId.rest, 1) IN IF ~requestedBy.ok THEN Fail ELSE
    LET sellOpenClose == ReadBytes(requestedBy.rest, 1) IN IF ~sellOpenClose.ok THEN Fail ELSE
    LET buyAccountNumber == ReadBytes(sellOpenClose.rest, 10) IN IF ~buyAccountNumber.ok THEN Fail ELSE
    LET sellAccountNumber == ReadBytes(buyAccountNumber.rest, 10) IN IF ~sellAccountNumber.ok THEN Fail ELSE
    LET buyParticipant == ReadBytes(sellAccountNumber.rest, 12) IN IF ~buyParticipant.ok THEN Fail ELSE
    LET sellParticipant == ReadBytes(buyParticipant.rest, 12) IN IF ~sellParticipant.ok THEN Fail ELSE
    LET reserved2 == ReadBytes(sellParticipant.rest, 2) IN IF ~reserved2.ok THEN Fail ELSE
    LET buyGiveupFlag == ReadBytes(reserved2.rest, 1) IN IF ~buyGiveupFlag.ok THEN Fail ELSE
    LET sellGiveupFlag == ReadBytes(buyGiveupFlag.rest, 1) IN IF ~sellGiveupFlag.ok THEN Fail ELSE
    LET reserved80 == ReadBytes(sellGiveupFlag.rest, 80) IN IF ~reserved80.ok THEN Fail ELSE
    Ok([ tokenNo           |-> tokenNo.value,
         contractDesc      |-> contractDesc.value,
         fillNumber        |-> fillNumber.value,
         fillQuantity      |-> fillQuantity.value,
         fillPrice         |-> fillPrice.value,
         mktType           |-> mktType.value,
         buyOpenClose      |-> buyOpenClose.value,
         newVolume         |-> newVolume.value,
         buyBrokerId       |-> buyBrokerId.value,
         sellBrokerId      |-> sellBrokerId.value,
         traderId          |-> traderId.value,
         requestedBy       |-> requestedBy.value,
         sellOpenClose     |-> sellOpenClose.value,
         buyAccountNumber  |-> buyAccountNumber.value,
         sellAccountNumber |-> sellAccountNumber.value,
         buyParticipant    |-> buyParticipant.value,
         sellParticipant   |-> sellParticipant.value,
         reserved2         |-> reserved2.value,
         buyGiveupFlag     |-> buyGiveupFlag.value,
         sellGiveupFlag    |-> sellGiveupFlag.value,
         reserved80        |-> reserved80.value ], reserved80.rest)

ZeroTradeInquiryBody ==
    [ tokenNo           |-> [i \in 1 .. 4 |-> 0],
      contractDesc      |-> ZeroContractDesc5,
      fillNumber        |-> [i \in 1 .. 4 |-> 0],
      fillQuantity      |-> [i \in 1 .. 4 |-> 0],
      fillPrice         |-> [i \in 1 .. 4 |-> 0],
      mktType           |-> [i \in 1 .. 1 |-> 0],
      buyOpenClose      |-> [i \in 1 .. 1 |-> 0],
      newVolume         |-> [i \in 1 .. 4 |-> 0],
      buyBrokerId       |-> [i \in 1 .. 5 |-> 0],
      sellBrokerId      |-> [i \in 1 .. 5 |-> 0],
      traderId          |-> [i \in 1 .. 4 |-> 0],
      requestedBy       |-> [i \in 1 .. 1 |-> 0],
      sellOpenClose     |-> [i \in 1 .. 1 |-> 0],
      buyAccountNumber  |-> [i \in 1 .. 10 |-> 0],
      sellAccountNumber |-> [i \in 1 .. 10 |-> 0],
      buyParticipant    |-> [i \in 1 .. 12 |-> 0],
      sellParticipant   |-> [i \in 1 .. 12 |-> 0],
      reserved2         |-> [i \in 1 .. 2 |-> 0],
      buyGiveupFlag     |-> [i \in 1 .. 1 |-> 0],
      sellGiveupFlag    |-> [i \in 1 .. 1 |-> 0],
      reserved80        |-> [i \in 1 .. 80 |-> 0] ]

(* Trade Inquiry Body at zero, then each field in turn at the values it is checked at *)
CheckedTradeInquiryBody ==
    { ZeroTradeInquiryBody }
        \cup { [ZeroTradeInquiryBody EXCEPT !.tokenNo = one] : one \in Sample(4) }
        \cup { [ZeroTradeInquiryBody EXCEPT !.contractDesc = one] : one \in CheckedContractDesc5 }
        \cup { [ZeroTradeInquiryBody EXCEPT !.fillNumber = one] : one \in Sample(4) }
        \cup { [ZeroTradeInquiryBody EXCEPT !.fillQuantity = one] : one \in Sample(4) }
        \cup { [ZeroTradeInquiryBody EXCEPT !.fillPrice = one] : one \in Sample(4) }
        \cup { [ZeroTradeInquiryBody EXCEPT !.mktType = one] : one \in Sample(1) }
        \cup { [ZeroTradeInquiryBody EXCEPT !.buyOpenClose = one] : one \in Sample(1) }
        \cup { [ZeroTradeInquiryBody EXCEPT !.newVolume = one] : one \in Sample(4) }
        \cup { [ZeroTradeInquiryBody EXCEPT !.buyBrokerId = one] : one \in Sample(5) }
        \cup { [ZeroTradeInquiryBody EXCEPT !.sellBrokerId = one] : one \in Sample(5) }
        \cup { [ZeroTradeInquiryBody EXCEPT !.traderId = one] : one \in Sample(4) }
        \cup { [ZeroTradeInquiryBody EXCEPT !.requestedBy = one] : one \in Sample(1) }
        \cup { [ZeroTradeInquiryBody EXCEPT !.sellOpenClose = one] : one \in Sample(1) }
        \cup { [ZeroTradeInquiryBody EXCEPT !.buyAccountNumber = one] : one \in Sample(10) }
        \cup { [ZeroTradeInquiryBody EXCEPT !.sellAccountNumber = one] : one \in Sample(10) }
        \cup { [ZeroTradeInquiryBody EXCEPT !.buyParticipant = one] : one \in Sample(12) }
        \cup { [ZeroTradeInquiryBody EXCEPT !.sellParticipant = one] : one \in Sample(12) }
        \cup { [ZeroTradeInquiryBody EXCEPT !.reserved2 = one] : one \in Sample(2) }
        \cup { [ZeroTradeInquiryBody EXCEPT !.buyGiveupFlag = one] : one \in Sample(1) }
        \cup { [ZeroTradeInquiryBody EXCEPT !.sellGiveupFlag = one] : one \in Sample(1) }
        \cup { [ZeroTradeInquiryBody EXCEPT !.reserved80 = one] : one \in Sample(80) }

(***************************************************************************)
(* Trade Inquiry Message: 194 bytes                                        *)
(***************************************************************************)

TradeInquiryMessage ==
    [ tradeInquiryBody : TradeInquiryBody ]

EncodeTradeInquiryMessage(message) ==
    EncodeTradeInquiryBody(message.tradeInquiryBody)

DecodeTradeInquiryMessage(bytes) ==
    LET tradeInquiryBody == DecodeTradeInquiryBody(bytes) IN IF ~tradeInquiryBody.ok THEN Fail ELSE
    Ok([ tradeInquiryBody |-> tradeInquiryBody.value ], tradeInquiryBody.rest)

ZeroTradeInquiryMessage ==
    [ tradeInquiryBody |-> ZeroTradeInquiryBody ]

(* Trade Inquiry Message at zero, then each field in turn at the values it is checked at *)
CheckedTradeInquiryMessage ==
    { ZeroTradeInquiryMessage }
        \cup { [ZeroTradeInquiryMessage EXCEPT !.tradeInquiryBody = one] : one \in CheckedTradeInquiryBody }

(***************************************************************************)
(* Contract Desc: 28 bytes                                                 *)
(***************************************************************************)

ContractDesc6 ==
    [ instrumentName : Sample(6),
      symbol         : Sample(10),
      expiryDate     : Sample(4),
      strikePrice    : Sample(4),
      optionType     : Sample(2),
      caLevel        : Sample(2) ]

EncodeContractDesc6(message) ==
    message.instrumentName
        \o message.symbol
        \o message.expiryDate
        \o message.strikePrice
        \o message.optionType
        \o message.caLevel

DecodeContractDesc6(bytes) ==
    LET instrumentName == ReadBytes(bytes, 6) IN IF ~instrumentName.ok THEN Fail ELSE
    LET symbol == ReadBytes(instrumentName.rest, 10) IN IF ~symbol.ok THEN Fail ELSE
    LET expiryDate == ReadBytes(symbol.rest, 4) IN IF ~expiryDate.ok THEN Fail ELSE
    LET strikePrice == ReadBytes(expiryDate.rest, 4) IN IF ~strikePrice.ok THEN Fail ELSE
    LET optionType == ReadBytes(strikePrice.rest, 2) IN IF ~optionType.ok THEN Fail ELSE
    LET caLevel == ReadBytes(optionType.rest, 2) IN IF ~caLevel.ok THEN Fail ELSE
    Ok([ instrumentName |-> instrumentName.value,
         symbol         |-> symbol.value,
         expiryDate     |-> expiryDate.value,
         strikePrice    |-> strikePrice.value,
         optionType     |-> optionType.value,
         caLevel        |-> caLevel.value ], caLevel.rest)

ZeroContractDesc6 ==
    [ instrumentName |-> [i \in 1 .. 6 |-> 0],
      symbol         |-> [i \in 1 .. 10 |-> 0],
      expiryDate     |-> [i \in 1 .. 4 |-> 0],
      strikePrice    |-> [i \in 1 .. 4 |-> 0],
      optionType     |-> [i \in 1 .. 2 |-> 0],
      caLevel        |-> [i \in 1 .. 2 |-> 0] ]

(* Contract Desc at zero, then each field in turn at the values it is checked at *)
CheckedContractDesc6 ==
    { ZeroContractDesc6 }
        \cup { [ZeroContractDesc6 EXCEPT !.instrumentName = one] : one \in Sample(6) }
        \cup { [ZeroContractDesc6 EXCEPT !.symbol = one] : one \in Sample(10) }
        \cup { [ZeroContractDesc6 EXCEPT !.expiryDate = one] : one \in Sample(4) }
        \cup { [ZeroContractDesc6 EXCEPT !.strikePrice = one] : one \in Sample(4) }
        \cup { [ZeroContractDesc6 EXCEPT !.optionType = one] : one \in Sample(2) }
        \cup { [ZeroContractDesc6 EXCEPT !.caLevel = one] : one \in Sample(2) }

(***************************************************************************)
(* Contract Desc: 28 bytes                                                 *)
(***************************************************************************)

ContractDesc7 ==
    [ instrumentName : Sample(6),
      symbol         : Sample(10),
      expiryDate     : Sample(4),
      strikePrice    : Sample(4),
      optionType     : Sample(2),
      caLevel        : Sample(2) ]

EncodeContractDesc7(message) ==
    message.instrumentName
        \o message.symbol
        \o message.expiryDate
        \o message.strikePrice
        \o message.optionType
        \o message.caLevel

DecodeContractDesc7(bytes) ==
    LET instrumentName == ReadBytes(bytes, 6) IN IF ~instrumentName.ok THEN Fail ELSE
    LET symbol == ReadBytes(instrumentName.rest, 10) IN IF ~symbol.ok THEN Fail ELSE
    LET expiryDate == ReadBytes(symbol.rest, 4) IN IF ~expiryDate.ok THEN Fail ELSE
    LET strikePrice == ReadBytes(expiryDate.rest, 4) IN IF ~strikePrice.ok THEN Fail ELSE
    LET optionType == ReadBytes(strikePrice.rest, 2) IN IF ~optionType.ok THEN Fail ELSE
    LET caLevel == ReadBytes(optionType.rest, 2) IN IF ~caLevel.ok THEN Fail ELSE
    Ok([ instrumentName |-> instrumentName.value,
         symbol         |-> symbol.value,
         expiryDate     |-> expiryDate.value,
         strikePrice    |-> strikePrice.value,
         optionType     |-> optionType.value,
         caLevel        |-> caLevel.value ], caLevel.rest)

ZeroContractDesc7 ==
    [ instrumentName |-> [i \in 1 .. 6 |-> 0],
      symbol         |-> [i \in 1 .. 10 |-> 0],
      expiryDate     |-> [i \in 1 .. 4 |-> 0],
      strikePrice    |-> [i \in 1 .. 4 |-> 0],
      optionType     |-> [i \in 1 .. 2 |-> 0],
      caLevel        |-> [i \in 1 .. 2 |-> 0] ]

(* Contract Desc at zero, then each field in turn at the values it is checked at *)
CheckedContractDesc7 ==
    { ZeroContractDesc7 }
        \cup { [ZeroContractDesc7 EXCEPT !.instrumentName = one] : one \in Sample(6) }
        \cup { [ZeroContractDesc7 EXCEPT !.symbol = one] : one \in Sample(10) }
        \cup { [ZeroContractDesc7 EXCEPT !.expiryDate = one] : one \in Sample(4) }
        \cup { [ZeroContractDesc7 EXCEPT !.strikePrice = one] : one \in Sample(4) }
        \cup { [ZeroContractDesc7 EXCEPT !.optionType = one] : one \in Sample(2) }
        \cup { [ZeroContractDesc7 EXCEPT !.caLevel = one] : one \in Sample(2) }

(***************************************************************************)
(* Ms Spd Leg Info: 80 bytes                                               *)
(***************************************************************************)

MsSpdLegInfo ==
    [ token2                 : Sample(4),
      contractDesc           : ContractDesc7,
      opBrokerId2            : Sample(5),
      fillerx2               : Sample(1),
      orderType2             : Sample(2),
      buySell2               : Sample(2),
      disclosedVol2          : Sample(4),
      disclosedVolRemaining2 : Sample(4),
      totalVolRemaining2     : Sample(4),
      volume2                : Sample(4),
      volumeFilledToday2     : Sample(4),
      price2                 : Sample(4),
      triggerPrice2          : Sample(4),
      minFillAon2            : Sample(4),
      stOrderFlags           : Sample(2),
      openClose2             : Sample(1),
      additionalOrderFlags   : Sample(1),
      giveupFlag2            : Sample(1),
      fillerY                : Sample(1) ]

EncodeMsSpdLegInfo(message) ==
    message.token2
        \o EncodeContractDesc7(message.contractDesc)
        \o message.opBrokerId2
        \o message.fillerx2
        \o message.orderType2
        \o message.buySell2
        \o message.disclosedVol2
        \o message.disclosedVolRemaining2
        \o message.totalVolRemaining2
        \o message.volume2
        \o message.volumeFilledToday2
        \o message.price2
        \o message.triggerPrice2
        \o message.minFillAon2
        \o message.stOrderFlags
        \o message.openClose2
        \o message.additionalOrderFlags
        \o message.giveupFlag2
        \o message.fillerY

DecodeMsSpdLegInfo(bytes) ==
    LET token2 == ReadBytes(bytes, 4) IN IF ~token2.ok THEN Fail ELSE
    LET contractDesc == DecodeContractDesc7(token2.rest) IN IF ~contractDesc.ok THEN Fail ELSE
    LET opBrokerId2 == ReadBytes(contractDesc.rest, 5) IN IF ~opBrokerId2.ok THEN Fail ELSE
    LET fillerx2 == ReadBytes(opBrokerId2.rest, 1) IN IF ~fillerx2.ok THEN Fail ELSE
    LET orderType2 == ReadBytes(fillerx2.rest, 2) IN IF ~orderType2.ok THEN Fail ELSE
    LET buySell2 == ReadBytes(orderType2.rest, 2) IN IF ~buySell2.ok THEN Fail ELSE
    LET disclosedVol2 == ReadBytes(buySell2.rest, 4) IN IF ~disclosedVol2.ok THEN Fail ELSE
    LET disclosedVolRemaining2 == ReadBytes(disclosedVol2.rest, 4) IN IF ~disclosedVolRemaining2.ok THEN Fail ELSE
    LET totalVolRemaining2 == ReadBytes(disclosedVolRemaining2.rest, 4) IN IF ~totalVolRemaining2.ok THEN Fail ELSE
    LET volume2 == ReadBytes(totalVolRemaining2.rest, 4) IN IF ~volume2.ok THEN Fail ELSE
    LET volumeFilledToday2 == ReadBytes(volume2.rest, 4) IN IF ~volumeFilledToday2.ok THEN Fail ELSE
    LET price2 == ReadBytes(volumeFilledToday2.rest, 4) IN IF ~price2.ok THEN Fail ELSE
    LET triggerPrice2 == ReadBytes(price2.rest, 4) IN IF ~triggerPrice2.ok THEN Fail ELSE
    LET minFillAon2 == ReadBytes(triggerPrice2.rest, 4) IN IF ~minFillAon2.ok THEN Fail ELSE
    LET stOrderFlags == ReadBytes(minFillAon2.rest, 2) IN IF ~stOrderFlags.ok THEN Fail ELSE
    LET openClose2 == ReadBytes(stOrderFlags.rest, 1) IN IF ~openClose2.ok THEN Fail ELSE
    LET additionalOrderFlags == ReadBytes(openClose2.rest, 1) IN IF ~additionalOrderFlags.ok THEN Fail ELSE
    LET giveupFlag2 == ReadBytes(additionalOrderFlags.rest, 1) IN IF ~giveupFlag2.ok THEN Fail ELSE
    LET fillerY == ReadBytes(giveupFlag2.rest, 1) IN IF ~fillerY.ok THEN Fail ELSE
    Ok([ token2                 |-> token2.value,
         contractDesc           |-> contractDesc.value,
         opBrokerId2            |-> opBrokerId2.value,
         fillerx2               |-> fillerx2.value,
         orderType2             |-> orderType2.value,
         buySell2               |-> buySell2.value,
         disclosedVol2          |-> disclosedVol2.value,
         disclosedVolRemaining2 |-> disclosedVolRemaining2.value,
         totalVolRemaining2     |-> totalVolRemaining2.value,
         volume2                |-> volume2.value,
         volumeFilledToday2     |-> volumeFilledToday2.value,
         price2                 |-> price2.value,
         triggerPrice2          |-> triggerPrice2.value,
         minFillAon2            |-> minFillAon2.value,
         stOrderFlags           |-> stOrderFlags.value,
         openClose2             |-> openClose2.value,
         additionalOrderFlags   |-> additionalOrderFlags.value,
         giveupFlag2            |-> giveupFlag2.value,
         fillerY                |-> fillerY.value ], fillerY.rest)

ZeroMsSpdLegInfo ==
    [ token2                 |-> [i \in 1 .. 4 |-> 0],
      contractDesc           |-> ZeroContractDesc7,
      opBrokerId2            |-> [i \in 1 .. 5 |-> 0],
      fillerx2               |-> [i \in 1 .. 1 |-> 0],
      orderType2             |-> [i \in 1 .. 2 |-> 0],
      buySell2               |-> [i \in 1 .. 2 |-> 0],
      disclosedVol2          |-> [i \in 1 .. 4 |-> 0],
      disclosedVolRemaining2 |-> [i \in 1 .. 4 |-> 0],
      totalVolRemaining2     |-> [i \in 1 .. 4 |-> 0],
      volume2                |-> [i \in 1 .. 4 |-> 0],
      volumeFilledToday2     |-> [i \in 1 .. 4 |-> 0],
      price2                 |-> [i \in 1 .. 4 |-> 0],
      triggerPrice2          |-> [i \in 1 .. 4 |-> 0],
      minFillAon2            |-> [i \in 1 .. 4 |-> 0],
      stOrderFlags           |-> [i \in 1 .. 2 |-> 0],
      openClose2             |-> [i \in 1 .. 1 |-> 0],
      additionalOrderFlags   |-> [i \in 1 .. 1 |-> 0],
      giveupFlag2            |-> [i \in 1 .. 1 |-> 0],
      fillerY                |-> [i \in 1 .. 1 |-> 0] ]

(* Ms Spd Leg Info at zero, then each field in turn at the values it is checked at *)
CheckedMsSpdLegInfo ==
    { ZeroMsSpdLegInfo }
        \cup { [ZeroMsSpdLegInfo EXCEPT !.token2 = one] : one \in Sample(4) }
        \cup { [ZeroMsSpdLegInfo EXCEPT !.contractDesc = one] : one \in CheckedContractDesc7 }
        \cup { [ZeroMsSpdLegInfo EXCEPT !.opBrokerId2 = one] : one \in Sample(5) }
        \cup { [ZeroMsSpdLegInfo EXCEPT !.fillerx2 = one] : one \in Sample(1) }
        \cup { [ZeroMsSpdLegInfo EXCEPT !.orderType2 = one] : one \in Sample(2) }
        \cup { [ZeroMsSpdLegInfo EXCEPT !.buySell2 = one] : one \in Sample(2) }
        \cup { [ZeroMsSpdLegInfo EXCEPT !.disclosedVol2 = one] : one \in Sample(4) }
        \cup { [ZeroMsSpdLegInfo EXCEPT !.disclosedVolRemaining2 = one] : one \in Sample(4) }
        \cup { [ZeroMsSpdLegInfo EXCEPT !.totalVolRemaining2 = one] : one \in Sample(4) }
        \cup { [ZeroMsSpdLegInfo EXCEPT !.volume2 = one] : one \in Sample(4) }
        \cup { [ZeroMsSpdLegInfo EXCEPT !.volumeFilledToday2 = one] : one \in Sample(4) }
        \cup { [ZeroMsSpdLegInfo EXCEPT !.price2 = one] : one \in Sample(4) }
        \cup { [ZeroMsSpdLegInfo EXCEPT !.triggerPrice2 = one] : one \in Sample(4) }
        \cup { [ZeroMsSpdLegInfo EXCEPT !.minFillAon2 = one] : one \in Sample(4) }
        \cup { [ZeroMsSpdLegInfo EXCEPT !.stOrderFlags = one] : one \in Sample(2) }
        \cup { [ZeroMsSpdLegInfo EXCEPT !.openClose2 = one] : one \in Sample(1) }
        \cup { [ZeroMsSpdLegInfo EXCEPT !.additionalOrderFlags = one] : one \in Sample(1) }
        \cup { [ZeroMsSpdLegInfo EXCEPT !.giveupFlag2 = one] : one \in Sample(1) }
        \cup { [ZeroMsSpdLegInfo EXCEPT !.fillerY = one] : one \in Sample(1) }

(* A run of Ms Spd Leg Info, written one after another *)
RECURSIVE EncodeMsSpdLegInfoList(_)
EncodeMsSpdLegInfoList(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeMsSpdLegInfo(Head(messages)) \o EncodeMsSpdLegInfoList(Tail(messages))

(* As many Ms Spd Leg Info as the field that counts them says *)
RECURSIVE ReadMsSpdLegInfoList(_, _)
ReadMsSpdLegInfoList(bytes, count) ==
    IF count = 0
    THEN Ok(<< >>, bytes)
    ELSE LET one == DecodeMsSpdLegInfo(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadMsSpdLegInfoList(one.rest, count - 1)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Ms Spd Leg Info of each kind, for the lists that carry them *)
OneMsSpdLegInfo == { ZeroMsSpdLegInfo }

(* The 2 slots a run of Ms Spd Leg Info is written as, whatever the field beside it says are in use *)
SlotsMsSpdLegInfo == { [i \in 1 .. 2 |-> one] : one \in OneMsSpdLegInfo }

(***************************************************************************)
(* Spread Order Body                                                       *)
(***************************************************************************)

SpreadOrderBody ==
    [ participantType1       : Sample(1),
      filler1                : Sample(1),
      competitorPeriod1      : Sample(2),
      solicitorPeriod1       : Sample(2),
      modCxlBy1              : Sample(1),
      filler9                : Sample(1),
      reasonCode1            : Sample(2),
      startAlpha1            : Sample(2),
      endAlpha1              : Sample(2),
      token1                 : Sample(4),
      contractDesc           : ContractDesc6,
      opBrokerId1            : Sample(5),
      fillerx1               : Sample(1),
      fillerOptions1         : Sample(3),
      fillery1               : Sample(1),
      orderType1             : Sample(2),
      orderNumber1           : Sample(8),
      accountNumber1         : Sample(10),
      bookType1              : Sample(2),
      buySell1               : Sample(2),
      disclosedVol1          : Sample(4),
      disclosedVolRemaining1 : Sample(4),
      totalVolRemaining1     : Sample(4),
      volume1                : Sample(4),
      volumeFilledToday1     : Sample(4),
      price1                 : Sample(4),
      triggerPrice1          : Sample(4),
      goodTillDate1          : Sample(4),
      entryDateTime1         : Sample(4),
      minFillAon1            : Sample(4),
      lastModified1          : Sample(4),
      stOrderFlags           : Sample(2),
      branchId1              : Sample(2),
      traderId1              : Sample(4),
      brokerId1              : Sample(5),
      cOrdFiller             : Sample(24),
      openClose1             : Sample(1),
      settlor1               : Sample(12),
      proClient1             : Sample(2),
      settlementPeriod1      : Sample(2),
      additionalOrderFlags   : Sample(1),
      giveupFlag1            : Sample(1),
      filler116              : Sample(2),
      filler17               : Sample(1),
      filler18               : Sample(1),
      nnfField               : Sample(8),
      mktReplay              : Sample(8),
      echoBack               : Sample(16),
      lastActivityReference  : Sample(8),
      reserved52             : Sample(52),
      priceDiff              : Sample(4),
      msSpdLegInfo           : SlotsMsSpdLegInfo ]

EncodeSpreadOrderBody(message) ==
    message.participantType1
        \o message.filler1
        \o message.competitorPeriod1
        \o message.solicitorPeriod1
        \o message.modCxlBy1
        \o message.filler9
        \o message.reasonCode1
        \o message.startAlpha1
        \o message.endAlpha1
        \o message.token1
        \o EncodeContractDesc6(message.contractDesc)
        \o message.opBrokerId1
        \o message.fillerx1
        \o message.fillerOptions1
        \o message.fillery1
        \o message.orderType1
        \o message.orderNumber1
        \o message.accountNumber1
        \o message.bookType1
        \o message.buySell1
        \o message.disclosedVol1
        \o message.disclosedVolRemaining1
        \o message.totalVolRemaining1
        \o message.volume1
        \o message.volumeFilledToday1
        \o message.price1
        \o message.triggerPrice1
        \o message.goodTillDate1
        \o message.entryDateTime1
        \o message.minFillAon1
        \o message.lastModified1
        \o message.stOrderFlags
        \o message.branchId1
        \o message.traderId1
        \o message.brokerId1
        \o message.cOrdFiller
        \o message.openClose1
        \o message.settlor1
        \o message.proClient1
        \o message.settlementPeriod1
        \o message.additionalOrderFlags
        \o message.giveupFlag1
        \o message.filler116
        \o message.filler17
        \o message.filler18
        \o message.nnfField
        \o message.mktReplay
        \o message.echoBack
        \o message.lastActivityReference
        \o message.reserved52
        \o message.priceDiff
        \o EncodeMsSpdLegInfoList(message.msSpdLegInfo)

DecodeSpreadOrderBody(bytes) ==
    LET participantType1 == ReadBytes(bytes, 1) IN IF ~participantType1.ok THEN Fail ELSE
    LET filler1 == ReadBytes(participantType1.rest, 1) IN IF ~filler1.ok THEN Fail ELSE
    LET competitorPeriod1 == ReadBytes(filler1.rest, 2) IN IF ~competitorPeriod1.ok THEN Fail ELSE
    LET solicitorPeriod1 == ReadBytes(competitorPeriod1.rest, 2) IN IF ~solicitorPeriod1.ok THEN Fail ELSE
    LET modCxlBy1 == ReadBytes(solicitorPeriod1.rest, 1) IN IF ~modCxlBy1.ok THEN Fail ELSE
    LET filler9 == ReadBytes(modCxlBy1.rest, 1) IN IF ~filler9.ok THEN Fail ELSE
    LET reasonCode1 == ReadBytes(filler9.rest, 2) IN IF ~reasonCode1.ok THEN Fail ELSE
    LET startAlpha1 == ReadBytes(reasonCode1.rest, 2) IN IF ~startAlpha1.ok THEN Fail ELSE
    LET endAlpha1 == ReadBytes(startAlpha1.rest, 2) IN IF ~endAlpha1.ok THEN Fail ELSE
    LET token1 == ReadBytes(endAlpha1.rest, 4) IN IF ~token1.ok THEN Fail ELSE
    LET contractDesc == DecodeContractDesc6(token1.rest) IN IF ~contractDesc.ok THEN Fail ELSE
    LET opBrokerId1 == ReadBytes(contractDesc.rest, 5) IN IF ~opBrokerId1.ok THEN Fail ELSE
    LET fillerx1 == ReadBytes(opBrokerId1.rest, 1) IN IF ~fillerx1.ok THEN Fail ELSE
    LET fillerOptions1 == ReadBytes(fillerx1.rest, 3) IN IF ~fillerOptions1.ok THEN Fail ELSE
    LET fillery1 == ReadBytes(fillerOptions1.rest, 1) IN IF ~fillery1.ok THEN Fail ELSE
    LET orderType1 == ReadBytes(fillery1.rest, 2) IN IF ~orderType1.ok THEN Fail ELSE
    LET orderNumber1 == ReadBytes(orderType1.rest, 8) IN IF ~orderNumber1.ok THEN Fail ELSE
    LET accountNumber1 == ReadBytes(orderNumber1.rest, 10) IN IF ~accountNumber1.ok THEN Fail ELSE
    LET bookType1 == ReadBytes(accountNumber1.rest, 2) IN IF ~bookType1.ok THEN Fail ELSE
    LET buySell1 == ReadBytes(bookType1.rest, 2) IN IF ~buySell1.ok THEN Fail ELSE
    LET disclosedVol1 == ReadBytes(buySell1.rest, 4) IN IF ~disclosedVol1.ok THEN Fail ELSE
    LET disclosedVolRemaining1 == ReadBytes(disclosedVol1.rest, 4) IN IF ~disclosedVolRemaining1.ok THEN Fail ELSE
    LET totalVolRemaining1 == ReadBytes(disclosedVolRemaining1.rest, 4) IN IF ~totalVolRemaining1.ok THEN Fail ELSE
    LET volume1 == ReadBytes(totalVolRemaining1.rest, 4) IN IF ~volume1.ok THEN Fail ELSE
    LET volumeFilledToday1 == ReadBytes(volume1.rest, 4) IN IF ~volumeFilledToday1.ok THEN Fail ELSE
    LET price1 == ReadBytes(volumeFilledToday1.rest, 4) IN IF ~price1.ok THEN Fail ELSE
    LET triggerPrice1 == ReadBytes(price1.rest, 4) IN IF ~triggerPrice1.ok THEN Fail ELSE
    LET goodTillDate1 == ReadBytes(triggerPrice1.rest, 4) IN IF ~goodTillDate1.ok THEN Fail ELSE
    LET entryDateTime1 == ReadBytes(goodTillDate1.rest, 4) IN IF ~entryDateTime1.ok THEN Fail ELSE
    LET minFillAon1 == ReadBytes(entryDateTime1.rest, 4) IN IF ~minFillAon1.ok THEN Fail ELSE
    LET lastModified1 == ReadBytes(minFillAon1.rest, 4) IN IF ~lastModified1.ok THEN Fail ELSE
    LET stOrderFlags == ReadBytes(lastModified1.rest, 2) IN IF ~stOrderFlags.ok THEN Fail ELSE
    LET branchId1 == ReadBytes(stOrderFlags.rest, 2) IN IF ~branchId1.ok THEN Fail ELSE
    LET traderId1 == ReadBytes(branchId1.rest, 4) IN IF ~traderId1.ok THEN Fail ELSE
    LET brokerId1 == ReadBytes(traderId1.rest, 5) IN IF ~brokerId1.ok THEN Fail ELSE
    LET cOrdFiller == ReadBytes(brokerId1.rest, 24) IN IF ~cOrdFiller.ok THEN Fail ELSE
    LET openClose1 == ReadBytes(cOrdFiller.rest, 1) IN IF ~openClose1.ok THEN Fail ELSE
    LET settlor1 == ReadBytes(openClose1.rest, 12) IN IF ~settlor1.ok THEN Fail ELSE
    LET proClient1 == ReadBytes(settlor1.rest, 2) IN IF ~proClient1.ok THEN Fail ELSE
    LET settlementPeriod1 == ReadBytes(proClient1.rest, 2) IN IF ~settlementPeriod1.ok THEN Fail ELSE
    LET additionalOrderFlags == ReadBytes(settlementPeriod1.rest, 1) IN IF ~additionalOrderFlags.ok THEN Fail ELSE
    LET giveupFlag1 == ReadBytes(additionalOrderFlags.rest, 1) IN IF ~giveupFlag1.ok THEN Fail ELSE
    LET filler116 == ReadBytes(giveupFlag1.rest, 2) IN IF ~filler116.ok THEN Fail ELSE
    LET filler17 == ReadBytes(filler116.rest, 1) IN IF ~filler17.ok THEN Fail ELSE
    LET filler18 == ReadBytes(filler17.rest, 1) IN IF ~filler18.ok THEN Fail ELSE
    LET nnfField == ReadBytes(filler18.rest, 8) IN IF ~nnfField.ok THEN Fail ELSE
    LET mktReplay == ReadBytes(nnfField.rest, 8) IN IF ~mktReplay.ok THEN Fail ELSE
    LET echoBack == ReadBytes(mktReplay.rest, 16) IN IF ~echoBack.ok THEN Fail ELSE
    LET lastActivityReference == ReadBytes(echoBack.rest, 8) IN IF ~lastActivityReference.ok THEN Fail ELSE
    LET reserved52 == ReadBytes(lastActivityReference.rest, 52) IN IF ~reserved52.ok THEN Fail ELSE
    LET priceDiff == ReadBytes(reserved52.rest, 4) IN IF ~priceDiff.ok THEN Fail ELSE
    LET msSpdLegInfo == ReadMsSpdLegInfoList(priceDiff.rest, 2) IN IF ~msSpdLegInfo.ok THEN Fail ELSE
    Ok([ participantType1       |-> participantType1.value,
         filler1                |-> filler1.value,
         competitorPeriod1      |-> competitorPeriod1.value,
         solicitorPeriod1       |-> solicitorPeriod1.value,
         modCxlBy1              |-> modCxlBy1.value,
         filler9                |-> filler9.value,
         reasonCode1            |-> reasonCode1.value,
         startAlpha1            |-> startAlpha1.value,
         endAlpha1              |-> endAlpha1.value,
         token1                 |-> token1.value,
         contractDesc           |-> contractDesc.value,
         opBrokerId1            |-> opBrokerId1.value,
         fillerx1               |-> fillerx1.value,
         fillerOptions1         |-> fillerOptions1.value,
         fillery1               |-> fillery1.value,
         orderType1             |-> orderType1.value,
         orderNumber1           |-> orderNumber1.value,
         accountNumber1         |-> accountNumber1.value,
         bookType1              |-> bookType1.value,
         buySell1               |-> buySell1.value,
         disclosedVol1          |-> disclosedVol1.value,
         disclosedVolRemaining1 |-> disclosedVolRemaining1.value,
         totalVolRemaining1     |-> totalVolRemaining1.value,
         volume1                |-> volume1.value,
         volumeFilledToday1     |-> volumeFilledToday1.value,
         price1                 |-> price1.value,
         triggerPrice1          |-> triggerPrice1.value,
         goodTillDate1          |-> goodTillDate1.value,
         entryDateTime1         |-> entryDateTime1.value,
         minFillAon1            |-> minFillAon1.value,
         lastModified1          |-> lastModified1.value,
         stOrderFlags           |-> stOrderFlags.value,
         branchId1              |-> branchId1.value,
         traderId1              |-> traderId1.value,
         brokerId1              |-> brokerId1.value,
         cOrdFiller             |-> cOrdFiller.value,
         openClose1             |-> openClose1.value,
         settlor1               |-> settlor1.value,
         proClient1             |-> proClient1.value,
         settlementPeriod1      |-> settlementPeriod1.value,
         additionalOrderFlags   |-> additionalOrderFlags.value,
         giveupFlag1            |-> giveupFlag1.value,
         filler116              |-> filler116.value,
         filler17               |-> filler17.value,
         filler18               |-> filler18.value,
         nnfField               |-> nnfField.value,
         mktReplay              |-> mktReplay.value,
         echoBack               |-> echoBack.value,
         lastActivityReference  |-> lastActivityReference.value,
         reserved52             |-> reserved52.value,
         priceDiff              |-> priceDiff.value,
         msSpdLegInfo           |-> msSpdLegInfo.value ], msSpdLegInfo.rest)

ZeroSpreadOrderBody ==
    [ participantType1       |-> [i \in 1 .. 1 |-> 0],
      filler1                |-> [i \in 1 .. 1 |-> 0],
      competitorPeriod1      |-> [i \in 1 .. 2 |-> 0],
      solicitorPeriod1       |-> [i \in 1 .. 2 |-> 0],
      modCxlBy1              |-> [i \in 1 .. 1 |-> 0],
      filler9                |-> [i \in 1 .. 1 |-> 0],
      reasonCode1            |-> [i \in 1 .. 2 |-> 0],
      startAlpha1            |-> [i \in 1 .. 2 |-> 0],
      endAlpha1              |-> [i \in 1 .. 2 |-> 0],
      token1                 |-> [i \in 1 .. 4 |-> 0],
      contractDesc           |-> ZeroContractDesc6,
      opBrokerId1            |-> [i \in 1 .. 5 |-> 0],
      fillerx1               |-> [i \in 1 .. 1 |-> 0],
      fillerOptions1         |-> [i \in 1 .. 3 |-> 0],
      fillery1               |-> [i \in 1 .. 1 |-> 0],
      orderType1             |-> [i \in 1 .. 2 |-> 0],
      orderNumber1           |-> [i \in 1 .. 8 |-> 0],
      accountNumber1         |-> [i \in 1 .. 10 |-> 0],
      bookType1              |-> [i \in 1 .. 2 |-> 0],
      buySell1               |-> [i \in 1 .. 2 |-> 0],
      disclosedVol1          |-> [i \in 1 .. 4 |-> 0],
      disclosedVolRemaining1 |-> [i \in 1 .. 4 |-> 0],
      totalVolRemaining1     |-> [i \in 1 .. 4 |-> 0],
      volume1                |-> [i \in 1 .. 4 |-> 0],
      volumeFilledToday1     |-> [i \in 1 .. 4 |-> 0],
      price1                 |-> [i \in 1 .. 4 |-> 0],
      triggerPrice1          |-> [i \in 1 .. 4 |-> 0],
      goodTillDate1          |-> [i \in 1 .. 4 |-> 0],
      entryDateTime1         |-> [i \in 1 .. 4 |-> 0],
      minFillAon1            |-> [i \in 1 .. 4 |-> 0],
      lastModified1          |-> [i \in 1 .. 4 |-> 0],
      stOrderFlags           |-> [i \in 1 .. 2 |-> 0],
      branchId1              |-> [i \in 1 .. 2 |-> 0],
      traderId1              |-> [i \in 1 .. 4 |-> 0],
      brokerId1              |-> [i \in 1 .. 5 |-> 0],
      cOrdFiller             |-> [i \in 1 .. 24 |-> 0],
      openClose1             |-> [i \in 1 .. 1 |-> 0],
      settlor1               |-> [i \in 1 .. 12 |-> 0],
      proClient1             |-> [i \in 1 .. 2 |-> 0],
      settlementPeriod1      |-> [i \in 1 .. 2 |-> 0],
      additionalOrderFlags   |-> [i \in 1 .. 1 |-> 0],
      giveupFlag1            |-> [i \in 1 .. 1 |-> 0],
      filler116              |-> [i \in 1 .. 2 |-> 0],
      filler17               |-> [i \in 1 .. 1 |-> 0],
      filler18               |-> [i \in 1 .. 1 |-> 0],
      nnfField               |-> [i \in 1 .. 8 |-> 0],
      mktReplay              |-> [i \in 1 .. 8 |-> 0],
      echoBack               |-> [i \in 1 .. 16 |-> 0],
      lastActivityReference  |-> [i \in 1 .. 8 |-> 0],
      reserved52             |-> [i \in 1 .. 52 |-> 0],
      priceDiff              |-> [i \in 1 .. 4 |-> 0],
      msSpdLegInfo           |-> [i \in 1 .. 2 |-> ZeroMsSpdLegInfo] ]

(* Spread Order Body at zero, then each field in turn at the values it is checked at *)
CheckedSpreadOrderBody ==
    { ZeroSpreadOrderBody }
        \cup { [ZeroSpreadOrderBody EXCEPT !.participantType1 = one] : one \in Sample(1) }
        \cup { [ZeroSpreadOrderBody EXCEPT !.filler1 = one] : one \in Sample(1) }
        \cup { [ZeroSpreadOrderBody EXCEPT !.competitorPeriod1 = one] : one \in Sample(2) }
        \cup { [ZeroSpreadOrderBody EXCEPT !.solicitorPeriod1 = one] : one \in Sample(2) }
        \cup { [ZeroSpreadOrderBody EXCEPT !.modCxlBy1 = one] : one \in Sample(1) }
        \cup { [ZeroSpreadOrderBody EXCEPT !.filler9 = one] : one \in Sample(1) }
        \cup { [ZeroSpreadOrderBody EXCEPT !.reasonCode1 = one] : one \in Sample(2) }
        \cup { [ZeroSpreadOrderBody EXCEPT !.startAlpha1 = one] : one \in Sample(2) }
        \cup { [ZeroSpreadOrderBody EXCEPT !.endAlpha1 = one] : one \in Sample(2) }
        \cup { [ZeroSpreadOrderBody EXCEPT !.token1 = one] : one \in Sample(4) }
        \cup { [ZeroSpreadOrderBody EXCEPT !.contractDesc = one] : one \in CheckedContractDesc6 }
        \cup { [ZeroSpreadOrderBody EXCEPT !.opBrokerId1 = one] : one \in Sample(5) }
        \cup { [ZeroSpreadOrderBody EXCEPT !.fillerx1 = one] : one \in Sample(1) }
        \cup { [ZeroSpreadOrderBody EXCEPT !.fillerOptions1 = one] : one \in Sample(3) }
        \cup { [ZeroSpreadOrderBody EXCEPT !.fillery1 = one] : one \in Sample(1) }
        \cup { [ZeroSpreadOrderBody EXCEPT !.orderType1 = one] : one \in Sample(2) }
        \cup { [ZeroSpreadOrderBody EXCEPT !.orderNumber1 = one] : one \in Sample(8) }
        \cup { [ZeroSpreadOrderBody EXCEPT !.accountNumber1 = one] : one \in Sample(10) }
        \cup { [ZeroSpreadOrderBody EXCEPT !.bookType1 = one] : one \in Sample(2) }
        \cup { [ZeroSpreadOrderBody EXCEPT !.buySell1 = one] : one \in Sample(2) }
        \cup { [ZeroSpreadOrderBody EXCEPT !.disclosedVol1 = one] : one \in Sample(4) }
        \cup { [ZeroSpreadOrderBody EXCEPT !.disclosedVolRemaining1 = one] : one \in Sample(4) }
        \cup { [ZeroSpreadOrderBody EXCEPT !.totalVolRemaining1 = one] : one \in Sample(4) }
        \cup { [ZeroSpreadOrderBody EXCEPT !.volume1 = one] : one \in Sample(4) }
        \cup { [ZeroSpreadOrderBody EXCEPT !.volumeFilledToday1 = one] : one \in Sample(4) }
        \cup { [ZeroSpreadOrderBody EXCEPT !.price1 = one] : one \in Sample(4) }
        \cup { [ZeroSpreadOrderBody EXCEPT !.triggerPrice1 = one] : one \in Sample(4) }
        \cup { [ZeroSpreadOrderBody EXCEPT !.goodTillDate1 = one] : one \in Sample(4) }
        \cup { [ZeroSpreadOrderBody EXCEPT !.entryDateTime1 = one] : one \in Sample(4) }
        \cup { [ZeroSpreadOrderBody EXCEPT !.minFillAon1 = one] : one \in Sample(4) }
        \cup { [ZeroSpreadOrderBody EXCEPT !.lastModified1 = one] : one \in Sample(4) }
        \cup { [ZeroSpreadOrderBody EXCEPT !.stOrderFlags = one] : one \in Sample(2) }
        \cup { [ZeroSpreadOrderBody EXCEPT !.branchId1 = one] : one \in Sample(2) }
        \cup { [ZeroSpreadOrderBody EXCEPT !.traderId1 = one] : one \in Sample(4) }
        \cup { [ZeroSpreadOrderBody EXCEPT !.brokerId1 = one] : one \in Sample(5) }
        \cup { [ZeroSpreadOrderBody EXCEPT !.cOrdFiller = one] : one \in Sample(24) }
        \cup { [ZeroSpreadOrderBody EXCEPT !.openClose1 = one] : one \in Sample(1) }
        \cup { [ZeroSpreadOrderBody EXCEPT !.settlor1 = one] : one \in Sample(12) }
        \cup { [ZeroSpreadOrderBody EXCEPT !.proClient1 = one] : one \in Sample(2) }
        \cup { [ZeroSpreadOrderBody EXCEPT !.settlementPeriod1 = one] : one \in Sample(2) }
        \cup { [ZeroSpreadOrderBody EXCEPT !.additionalOrderFlags = one] : one \in Sample(1) }
        \cup { [ZeroSpreadOrderBody EXCEPT !.giveupFlag1 = one] : one \in Sample(1) }
        \cup { [ZeroSpreadOrderBody EXCEPT !.filler116 = one] : one \in Sample(2) }
        \cup { [ZeroSpreadOrderBody EXCEPT !.filler17 = one] : one \in Sample(1) }
        \cup { [ZeroSpreadOrderBody EXCEPT !.filler18 = one] : one \in Sample(1) }
        \cup { [ZeroSpreadOrderBody EXCEPT !.nnfField = one] : one \in Sample(8) }
        \cup { [ZeroSpreadOrderBody EXCEPT !.mktReplay = one] : one \in Sample(8) }
        \cup { [ZeroSpreadOrderBody EXCEPT !.echoBack = one] : one \in Sample(16) }
        \cup { [ZeroSpreadOrderBody EXCEPT !.lastActivityReference = one] : one \in Sample(8) }
        \cup { [ZeroSpreadOrderBody EXCEPT !.reserved52 = one] : one \in Sample(52) }
        \cup { [ZeroSpreadOrderBody EXCEPT !.priceDiff = one] : one \in Sample(4) }
        \cup { [ZeroSpreadOrderBody EXCEPT !.msSpdLegInfo = one] : one \in SlotsMsSpdLegInfo }

(***************************************************************************)
(* Spread Order Entry Request Message                                      *)
(***************************************************************************)

SpreadOrderEntryRequestMessage ==
    [ spreadOrderBody : SpreadOrderBody ]

EncodeSpreadOrderEntryRequestMessage(message) ==
    EncodeSpreadOrderBody(message.spreadOrderBody)

DecodeSpreadOrderEntryRequestMessage(bytes) ==
    LET spreadOrderBody == DecodeSpreadOrderBody(bytes) IN IF ~spreadOrderBody.ok THEN Fail ELSE
    Ok([ spreadOrderBody |-> spreadOrderBody.value ], spreadOrderBody.rest)

ZeroSpreadOrderEntryRequestMessage ==
    [ spreadOrderBody |-> ZeroSpreadOrderBody ]

(* Spread Order Entry Request Message at zero, then each field in turn at the values it is checked at *)
CheckedSpreadOrderEntryRequestMessage ==
    { ZeroSpreadOrderEntryRequestMessage }
        \cup { [ZeroSpreadOrderEntryRequestMessage EXCEPT !.spreadOrderBody = one] : one \in CheckedSpreadOrderBody }

(***************************************************************************)
(* Mba Inquiry Definition: 16 bytes                                        *)
(***************************************************************************)

MbaInquiryDefinition ==
    [ cumulativeQuantity : Sample(4),
      totalValue         : Sample(8),
      wap                : Sample(4) ]

EncodeMbaInquiryDefinition(message) ==
    message.cumulativeQuantity
        \o message.totalValue
        \o message.wap

DecodeMbaInquiryDefinition(bytes) ==
    LET cumulativeQuantity == ReadBytes(bytes, 4) IN IF ~cumulativeQuantity.ok THEN Fail ELSE
    LET totalValue == ReadBytes(cumulativeQuantity.rest, 8) IN IF ~totalValue.ok THEN Fail ELSE
    LET wap == ReadBytes(totalValue.rest, 4) IN IF ~wap.ok THEN Fail ELSE
    Ok([ cumulativeQuantity |-> cumulativeQuantity.value,
         totalValue         |-> totalValue.value,
         wap                |-> wap.value ], wap.rest)

ZeroMbaInquiryDefinition ==
    [ cumulativeQuantity |-> [i \in 1 .. 4 |-> 0],
      totalValue         |-> [i \in 1 .. 8 |-> 0],
      wap                |-> [i \in 1 .. 4 |-> 0] ]

(* Mba Inquiry Definition at zero, then each field in turn at the values it is checked at *)
CheckedMbaInquiryDefinition ==
    { ZeroMbaInquiryDefinition }
        \cup { [ZeroMbaInquiryDefinition EXCEPT !.cumulativeQuantity = one] : one \in Sample(4) }
        \cup { [ZeroMbaInquiryDefinition EXCEPT !.totalValue = one] : one \in Sample(8) }
        \cup { [ZeroMbaInquiryDefinition EXCEPT !.wap = one] : one \in Sample(4) }

(***************************************************************************)
(* Mba Inquiry Request Message: 24 bytes                                   *)
(***************************************************************************)

MbaInquiryRequestMessage ==
    [ token                : Sample(4),
      book                 : Sample(2),
      buySell              : Sample(2),
      mbaInquiryDefinition : MbaInquiryDefinition ]

EncodeMbaInquiryRequestMessage(message) ==
    message.token
        \o message.book
        \o message.buySell
        \o EncodeMbaInquiryDefinition(message.mbaInquiryDefinition)

DecodeMbaInquiryRequestMessage(bytes) ==
    LET token == ReadBytes(bytes, 4) IN IF ~token.ok THEN Fail ELSE
    LET book == ReadBytes(token.rest, 2) IN IF ~book.ok THEN Fail ELSE
    LET buySell == ReadBytes(book.rest, 2) IN IF ~buySell.ok THEN Fail ELSE
    LET mbaInquiryDefinition == DecodeMbaInquiryDefinition(buySell.rest) IN IF ~mbaInquiryDefinition.ok THEN Fail ELSE
    Ok([ token                |-> token.value,
         book                 |-> book.value,
         buySell              |-> buySell.value,
         mbaInquiryDefinition |-> mbaInquiryDefinition.value ], mbaInquiryDefinition.rest)

ZeroMbaInquiryRequestMessage ==
    [ token                |-> [i \in 1 .. 4 |-> 0],
      book                 |-> [i \in 1 .. 2 |-> 0],
      buySell              |-> [i \in 1 .. 2 |-> 0],
      mbaInquiryDefinition |-> ZeroMbaInquiryDefinition ]

(* Mba Inquiry Request Message at zero, then each field in turn at the values it is checked at *)
CheckedMbaInquiryRequestMessage ==
    { ZeroMbaInquiryRequestMessage }
        \cup { [ZeroMbaInquiryRequestMessage EXCEPT !.token = one] : one \in Sample(4) }
        \cup { [ZeroMbaInquiryRequestMessage EXCEPT !.book = one] : one \in Sample(2) }
        \cup { [ZeroMbaInquiryRequestMessage EXCEPT !.buySell = one] : one \in Sample(2) }
        \cup { [ZeroMbaInquiryRequestMessage EXCEPT !.mbaInquiryDefinition = one] : one \in CheckedMbaInquiryDefinition }

(***************************************************************************)
(* Gateway Router Request Message: 8 bytes                                 *)
(***************************************************************************)

GatewayRouterRequestMessage ==
    [ boxId    : Sample(2),
      brokerId : Sample(5),
      filler   : Sample(1) ]

EncodeGatewayRouterRequestMessage(message) ==
    message.boxId
        \o message.brokerId
        \o message.filler

DecodeGatewayRouterRequestMessage(bytes) ==
    LET boxId == ReadBytes(bytes, 2) IN IF ~boxId.ok THEN Fail ELSE
    LET brokerId == ReadBytes(boxId.rest, 5) IN IF ~brokerId.ok THEN Fail ELSE
    LET filler == ReadBytes(brokerId.rest, 1) IN IF ~filler.ok THEN Fail ELSE
    Ok([ boxId    |-> boxId.value,
         brokerId |-> brokerId.value,
         filler   |-> filler.value ], filler.rest)

ZeroGatewayRouterRequestMessage ==
    [ boxId    |-> [i \in 1 .. 2 |-> 0],
      brokerId |-> [i \in 1 .. 5 |-> 0],
      filler   |-> [i \in 1 .. 1 |-> 0] ]

(* Gateway Router Request Message at zero, then each field in turn at the values it is checked at *)
CheckedGatewayRouterRequestMessage ==
    { ZeroGatewayRouterRequestMessage }
        \cup { [ZeroGatewayRouterRequestMessage EXCEPT !.boxId = one] : one \in Sample(2) }
        \cup { [ZeroGatewayRouterRequestMessage EXCEPT !.brokerId = one] : one \in Sample(5) }
        \cup { [ZeroGatewayRouterRequestMessage EXCEPT !.filler = one] : one \in Sample(1) }

(***************************************************************************)
(* Secure Box Registration Request In Message: 2 bytes                     *)
(***************************************************************************)

SecureBoxRegistrationRequestInMessage ==
    [ boxId : Sample(2) ]

EncodeSecureBoxRegistrationRequestInMessage(message) ==
    message.boxId

DecodeSecureBoxRegistrationRequestInMessage(bytes) ==
    LET boxId == ReadBytes(bytes, 2) IN IF ~boxId.ok THEN Fail ELSE
    Ok([ boxId |-> boxId.value ], boxId.rest)

ZeroSecureBoxRegistrationRequestInMessage ==
    [ boxId |-> [i \in 1 .. 2 |-> 0] ]

(* Secure Box Registration Request In Message at zero, then each field in turn at the values it is checked at *)
CheckedSecureBoxRegistrationRequestInMessage ==
    { ZeroSecureBoxRegistrationRequestInMessage }
        \cup { [ZeroSecureBoxRegistrationRequestInMessage EXCEPT !.boxId = one] : one \in Sample(2) }

(***************************************************************************)
(* Box Sign On Request In Message: 20 bytes                                *)
(***************************************************************************)

BoxSignOnRequestInMessage ==
    [ boxId      : Sample(2),
      brokerId   : Sample(5),
      reserved5  : Sample(5),
      sessionKey : Sample(8) ]

EncodeBoxSignOnRequestInMessage(message) ==
    message.boxId
        \o message.brokerId
        \o message.reserved5
        \o message.sessionKey

DecodeBoxSignOnRequestInMessage(bytes) ==
    LET boxId == ReadBytes(bytes, 2) IN IF ~boxId.ok THEN Fail ELSE
    LET brokerId == ReadBytes(boxId.rest, 5) IN IF ~brokerId.ok THEN Fail ELSE
    LET reserved5 == ReadBytes(brokerId.rest, 5) IN IF ~reserved5.ok THEN Fail ELSE
    LET sessionKey == ReadBytes(reserved5.rest, 8) IN IF ~sessionKey.ok THEN Fail ELSE
    Ok([ boxId      |-> boxId.value,
         brokerId   |-> brokerId.value,
         reserved5  |-> reserved5.value,
         sessionKey |-> sessionKey.value ], sessionKey.rest)

ZeroBoxSignOnRequestInMessage ==
    [ boxId      |-> [i \in 1 .. 2 |-> 0],
      brokerId   |-> [i \in 1 .. 5 |-> 0],
      reserved5  |-> [i \in 1 .. 5 |-> 0],
      sessionKey |-> [i \in 1 .. 8 |-> 0] ]

(* Box Sign On Request In Message at zero, then each field in turn at the values it is checked at *)
CheckedBoxSignOnRequestInMessage ==
    { ZeroBoxSignOnRequestInMessage }
        \cup { [ZeroBoxSignOnRequestInMessage EXCEPT !.boxId = one] : one \in Sample(2) }
        \cup { [ZeroBoxSignOnRequestInMessage EXCEPT !.brokerId = one] : one \in Sample(5) }
        \cup { [ZeroBoxSignOnRequestInMessage EXCEPT !.reserved5 = one] : one \in Sample(5) }
        \cup { [ZeroBoxSignOnRequestInMessage EXCEPT !.sessionKey = one] : one \in Sample(8) }

(***************************************************************************)
(* Branch Limits: 32 bytes                                                 *)
(***************************************************************************)

BranchLimits ==
    [ branchBuyValueLimit  : Sample(8),
      branchSellValueLimit : Sample(8),
      reserved16           : Sample(16) ]

EncodeBranchLimits(message) ==
    message.branchBuyValueLimit
        \o message.branchSellValueLimit
        \o message.reserved16

DecodeBranchLimits(bytes) ==
    LET branchBuyValueLimit == ReadBytes(bytes, 8) IN IF ~branchBuyValueLimit.ok THEN Fail ELSE
    LET branchSellValueLimit == ReadBytes(branchBuyValueLimit.rest, 8) IN IF ~branchSellValueLimit.ok THEN Fail ELSE
    LET reserved16 == ReadBytes(branchSellValueLimit.rest, 16) IN IF ~reserved16.ok THEN Fail ELSE
    Ok([ branchBuyValueLimit  |-> branchBuyValueLimit.value,
         branchSellValueLimit |-> branchSellValueLimit.value,
         reserved16           |-> reserved16.value ], reserved16.rest)

ZeroBranchLimits ==
    [ branchBuyValueLimit  |-> [i \in 1 .. 8 |-> 0],
      branchSellValueLimit |-> [i \in 1 .. 8 |-> 0],
      reserved16           |-> [i \in 1 .. 16 |-> 0] ]

(* Branch Limits at zero, then each field in turn at the values it is checked at *)
CheckedBranchLimits ==
    { ZeroBranchLimits }
        \cup { [ZeroBranchLimits EXCEPT !.branchBuyValueLimit = one] : one \in Sample(8) }
        \cup { [ZeroBranchLimits EXCEPT !.branchSellValueLimit = one] : one \in Sample(8) }
        \cup { [ZeroBranchLimits EXCEPT !.reserved16 = one] : one \in Sample(16) }

(* A run of Branch Limits, written one after another *)
RECURSIVE EncodeBranchLimitsList(_)
EncodeBranchLimitsList(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeBranchLimits(Head(messages)) \o EncodeBranchLimitsList(Tail(messages))

(* As many Branch Limits as the field that counts them says *)
RECURSIVE ReadBranchLimitsList(_, _)
ReadBranchLimitsList(bytes, count) ==
    IF count = 0
    THEN Ok(<< >>, bytes)
    ELSE LET one == DecodeBranchLimits(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadBranchLimitsList(one.rest, count - 1)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Branch Limits of each kind, for the lists that carry them *)
OneBranchLimits == { ZeroBranchLimits }

(* The 2 slots a run of Branch Limits is written as, whatever the field beside it says are in use *)
SlotsBranchLimits == { [i \in 1 .. 2 |-> one] : one \in OneBranchLimits }

(***************************************************************************)
(* Branch Order Value Limit Body                                           *)
(***************************************************************************)

BranchOrderValueLimitBody ==
    [ brokerId     : Sample(5),
      reserved25   : Sample(25),
      branchId     : Sample(2),
      branchLimits : SlotsBranchLimits ]

EncodeBranchOrderValueLimitBody(message) ==
    message.brokerId
        \o message.reserved25
        \o message.branchId
        \o EncodeBranchLimitsList(message.branchLimits)

DecodeBranchOrderValueLimitBody(bytes) ==
    LET brokerId == ReadBytes(bytes, 5) IN IF ~brokerId.ok THEN Fail ELSE
    LET reserved25 == ReadBytes(brokerId.rest, 25) IN IF ~reserved25.ok THEN Fail ELSE
    LET branchId == ReadBytes(reserved25.rest, 2) IN IF ~branchId.ok THEN Fail ELSE
    LET branchLimits == ReadBranchLimitsList(branchId.rest, 2) IN IF ~branchLimits.ok THEN Fail ELSE
    Ok([ brokerId     |-> brokerId.value,
         reserved25   |-> reserved25.value,
         branchId     |-> branchId.value,
         branchLimits |-> branchLimits.value ], branchLimits.rest)

ZeroBranchOrderValueLimitBody ==
    [ brokerId     |-> [i \in 1 .. 5 |-> 0],
      reserved25   |-> [i \in 1 .. 25 |-> 0],
      branchId     |-> [i \in 1 .. 2 |-> 0],
      branchLimits |-> [i \in 1 .. 2 |-> ZeroBranchLimits] ]

(* Branch Order Value Limit Body at zero, then each field in turn at the values it is checked at *)
CheckedBranchOrderValueLimitBody ==
    { ZeroBranchOrderValueLimitBody }
        \cup { [ZeroBranchOrderValueLimitBody EXCEPT !.brokerId = one] : one \in Sample(5) }
        \cup { [ZeroBranchOrderValueLimitBody EXCEPT !.reserved25 = one] : one \in Sample(25) }
        \cup { [ZeroBranchOrderValueLimitBody EXCEPT !.branchId = one] : one \in Sample(2) }
        \cup { [ZeroBranchOrderValueLimitBody EXCEPT !.branchLimits = one] : one \in SlotsBranchLimits }

(***************************************************************************)
(* Branch Order Value Limit Update Request Message                         *)
(***************************************************************************)

BranchOrderValueLimitUpdateRequestMessage ==
    [ branchOrderValueLimitBody : BranchOrderValueLimitBody ]

EncodeBranchOrderValueLimitUpdateRequestMessage(message) ==
    EncodeBranchOrderValueLimitBody(message.branchOrderValueLimitBody)

DecodeBranchOrderValueLimitUpdateRequestMessage(bytes) ==
    LET branchOrderValueLimitBody == DecodeBranchOrderValueLimitBody(bytes) IN IF ~branchOrderValueLimitBody.ok THEN Fail ELSE
    Ok([ branchOrderValueLimitBody |-> branchOrderValueLimitBody.value ], branchOrderValueLimitBody.rest)

ZeroBranchOrderValueLimitUpdateRequestMessage ==
    [ branchOrderValueLimitBody |-> ZeroBranchOrderValueLimitBody ]

(* Branch Order Value Limit Update Request Message at zero, then each field in turn at the values it is checked at *)
CheckedBranchOrderValueLimitUpdateRequestMessage ==
    { ZeroBranchOrderValueLimitUpdateRequestMessage }
        \cup { [ZeroBranchOrderValueLimitUpdateRequestMessage EXCEPT !.branchOrderValueLimitBody = one] : one \in CheckedBranchOrderValueLimitBody }

(***************************************************************************)
(* User Limits: 64 bytes                                                   *)
(***************************************************************************)

UserLimits ==
    [ reserved32              : Sample(32),
      userOrderBuyValueLimit  : Sample(8),
      userOrderSellValueLimit : Sample(8),
      reserved16              : Sample(16) ]

EncodeUserLimits(message) ==
    message.reserved32
        \o message.userOrderBuyValueLimit
        \o message.userOrderSellValueLimit
        \o message.reserved16

DecodeUserLimits(bytes) ==
    LET reserved32 == ReadBytes(bytes, 32) IN IF ~reserved32.ok THEN Fail ELSE
    LET userOrderBuyValueLimit == ReadBytes(reserved32.rest, 8) IN IF ~userOrderBuyValueLimit.ok THEN Fail ELSE
    LET userOrderSellValueLimit == ReadBytes(userOrderBuyValueLimit.rest, 8) IN IF ~userOrderSellValueLimit.ok THEN Fail ELSE
    LET reserved16 == ReadBytes(userOrderSellValueLimit.rest, 16) IN IF ~reserved16.ok THEN Fail ELSE
    Ok([ reserved32              |-> reserved32.value,
         userOrderBuyValueLimit  |-> userOrderBuyValueLimit.value,
         userOrderSellValueLimit |-> userOrderSellValueLimit.value,
         reserved16              |-> reserved16.value ], reserved16.rest)

ZeroUserLimits ==
    [ reserved32              |-> [i \in 1 .. 32 |-> 0],
      userOrderBuyValueLimit  |-> [i \in 1 .. 8 |-> 0],
      userOrderSellValueLimit |-> [i \in 1 .. 8 |-> 0],
      reserved16              |-> [i \in 1 .. 16 |-> 0] ]

(* User Limits at zero, then each field in turn at the values it is checked at *)
CheckedUserLimits ==
    { ZeroUserLimits }
        \cup { [ZeroUserLimits EXCEPT !.reserved32 = one] : one \in Sample(32) }
        \cup { [ZeroUserLimits EXCEPT !.userOrderBuyValueLimit = one] : one \in Sample(8) }
        \cup { [ZeroUserLimits EXCEPT !.userOrderSellValueLimit = one] : one \in Sample(8) }
        \cup { [ZeroUserLimits EXCEPT !.reserved16 = one] : one \in Sample(16) }

(* A run of User Limits, written one after another *)
RECURSIVE EncodeUserLimitsList(_)
EncodeUserLimitsList(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeUserLimits(Head(messages)) \o EncodeUserLimitsList(Tail(messages))

(* As many User Limits as the field that counts them says *)
RECURSIVE ReadUserLimitsList(_, _)
ReadUserLimitsList(bytes, count) ==
    IF count = 0
    THEN Ok(<< >>, bytes)
    ELSE LET one == DecodeUserLimits(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadUserLimitsList(one.rest, count - 1)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One User Limits of each kind, for the lists that carry them *)
OneUserLimits == { ZeroUserLimits }

(* The 2 slots a run of User Limits is written as, whatever the field beside it says are in use *)
SlotsUserLimits == { [i \in 1 .. 2 |-> one] : one \in OneUserLimits }

(***************************************************************************)
(* User Order Value Limit Body                                             *)
(***************************************************************************)

UserOrderValueLimitBody ==
    [ brokerId   : Sample(5),
      reserved1  : Sample(1),
      branchId   : Sample(2),
      reserved26 : Sample(26),
      userId     : Sample(4),
      reserved2  : Sample(2),
      userLimits : SlotsUserLimits ]

EncodeUserOrderValueLimitBody(message) ==
    message.brokerId
        \o message.reserved1
        \o message.branchId
        \o message.reserved26
        \o message.userId
        \o message.reserved2
        \o EncodeUserLimitsList(message.userLimits)

DecodeUserOrderValueLimitBody(bytes) ==
    LET brokerId == ReadBytes(bytes, 5) IN IF ~brokerId.ok THEN Fail ELSE
    LET reserved1 == ReadBytes(brokerId.rest, 1) IN IF ~reserved1.ok THEN Fail ELSE
    LET branchId == ReadBytes(reserved1.rest, 2) IN IF ~branchId.ok THEN Fail ELSE
    LET reserved26 == ReadBytes(branchId.rest, 26) IN IF ~reserved26.ok THEN Fail ELSE
    LET userId == ReadBytes(reserved26.rest, 4) IN IF ~userId.ok THEN Fail ELSE
    LET reserved2 == ReadBytes(userId.rest, 2) IN IF ~reserved2.ok THEN Fail ELSE
    LET userLimits == ReadUserLimitsList(reserved2.rest, 2) IN IF ~userLimits.ok THEN Fail ELSE
    Ok([ brokerId   |-> brokerId.value,
         reserved1  |-> reserved1.value,
         branchId   |-> branchId.value,
         reserved26 |-> reserved26.value,
         userId     |-> userId.value,
         reserved2  |-> reserved2.value,
         userLimits |-> userLimits.value ], userLimits.rest)

ZeroUserOrderValueLimitBody ==
    [ brokerId   |-> [i \in 1 .. 5 |-> 0],
      reserved1  |-> [i \in 1 .. 1 |-> 0],
      branchId   |-> [i \in 1 .. 2 |-> 0],
      reserved26 |-> [i \in 1 .. 26 |-> 0],
      userId     |-> [i \in 1 .. 4 |-> 0],
      reserved2  |-> [i \in 1 .. 2 |-> 0],
      userLimits |-> [i \in 1 .. 2 |-> ZeroUserLimits] ]

(* User Order Value Limit Body at zero, then each field in turn at the values it is checked at *)
CheckedUserOrderValueLimitBody ==
    { ZeroUserOrderValueLimitBody }
        \cup { [ZeroUserOrderValueLimitBody EXCEPT !.brokerId = one] : one \in Sample(5) }
        \cup { [ZeroUserOrderValueLimitBody EXCEPT !.reserved1 = one] : one \in Sample(1) }
        \cup { [ZeroUserOrderValueLimitBody EXCEPT !.branchId = one] : one \in Sample(2) }
        \cup { [ZeroUserOrderValueLimitBody EXCEPT !.reserved26 = one] : one \in Sample(26) }
        \cup { [ZeroUserOrderValueLimitBody EXCEPT !.userId = one] : one \in Sample(4) }
        \cup { [ZeroUserOrderValueLimitBody EXCEPT !.reserved2 = one] : one \in Sample(2) }
        \cup { [ZeroUserOrderValueLimitBody EXCEPT !.userLimits = one] : one \in SlotsUserLimits }

(***************************************************************************)
(* User Order Value Limit Update Message                                   *)
(***************************************************************************)

UserOrderValueLimitUpdateMessage ==
    [ userOrderValueLimitBody : UserOrderValueLimitBody ]

EncodeUserOrderValueLimitUpdateMessage(message) ==
    EncodeUserOrderValueLimitBody(message.userOrderValueLimitBody)

DecodeUserOrderValueLimitUpdateMessage(bytes) ==
    LET userOrderValueLimitBody == DecodeUserOrderValueLimitBody(bytes) IN IF ~userOrderValueLimitBody.ok THEN Fail ELSE
    Ok([ userOrderValueLimitBody |-> userOrderValueLimitBody.value ], userOrderValueLimitBody.rest)

ZeroUserOrderValueLimitUpdateMessage ==
    [ userOrderValueLimitBody |-> ZeroUserOrderValueLimitBody ]

(* User Order Value Limit Update Message at zero, then each field in turn at the values it is checked at *)
CheckedUserOrderValueLimitUpdateMessage ==
    { ZeroUserOrderValueLimitUpdateMessage }
        \cup { [ZeroUserOrderValueLimitUpdateMessage EXCEPT !.userOrderValueLimitBody = one] : one \in CheckedUserOrderValueLimitBody }

(***************************************************************************)
(* Normal Order Limit Update Message: 26 bytes                             *)
(***************************************************************************)

NormalOrderLimitUpdateMessage ==
    [ brokerId      : Sample(5),
      reserved1     : Sample(1),
      userId        : Sample(4),
      orderQtyLimit : Sample(8),
      orderValLimit : Sample(8) ]

EncodeNormalOrderLimitUpdateMessage(message) ==
    message.brokerId
        \o message.reserved1
        \o message.userId
        \o message.orderQtyLimit
        \o message.orderValLimit

DecodeNormalOrderLimitUpdateMessage(bytes) ==
    LET brokerId == ReadBytes(bytes, 5) IN IF ~brokerId.ok THEN Fail ELSE
    LET reserved1 == ReadBytes(brokerId.rest, 1) IN IF ~reserved1.ok THEN Fail ELSE
    LET userId == ReadBytes(reserved1.rest, 4) IN IF ~userId.ok THEN Fail ELSE
    LET orderQtyLimit == ReadBytes(userId.rest, 8) IN IF ~orderQtyLimit.ok THEN Fail ELSE
    LET orderValLimit == ReadBytes(orderQtyLimit.rest, 8) IN IF ~orderValLimit.ok THEN Fail ELSE
    Ok([ brokerId      |-> brokerId.value,
         reserved1     |-> reserved1.value,
         userId        |-> userId.value,
         orderQtyLimit |-> orderQtyLimit.value,
         orderValLimit |-> orderValLimit.value ], orderValLimit.rest)

ZeroNormalOrderLimitUpdateMessage ==
    [ brokerId      |-> [i \in 1 .. 5 |-> 0],
      reserved1     |-> [i \in 1 .. 1 |-> 0],
      userId        |-> [i \in 1 .. 4 |-> 0],
      orderQtyLimit |-> [i \in 1 .. 8 |-> 0],
      orderValLimit |-> [i \in 1 .. 8 |-> 0] ]

(* Normal Order Limit Update Message at zero, then each field in turn at the values it is checked at *)
CheckedNormalOrderLimitUpdateMessage ==
    { ZeroNormalOrderLimitUpdateMessage }
        \cup { [ZeroNormalOrderLimitUpdateMessage EXCEPT !.brokerId = one] : one \in Sample(5) }
        \cup { [ZeroNormalOrderLimitUpdateMessage EXCEPT !.reserved1 = one] : one \in Sample(1) }
        \cup { [ZeroNormalOrderLimitUpdateMessage EXCEPT !.userId = one] : one \in Sample(4) }
        \cup { [ZeroNormalOrderLimitUpdateMessage EXCEPT !.orderQtyLimit = one] : one \in Sample(8) }
        \cup { [ZeroNormalOrderLimitUpdateMessage EXCEPT !.orderValLimit = one] : one \in Sample(8) }

(***************************************************************************)
(* Reset User Password Message: 18 bytes                                   *)
(***************************************************************************)

ResetUserPasswordMessage ==
    [ userId     : Sample(4),
      reserved14 : Sample(14) ]

EncodeResetUserPasswordMessage(message) ==
    message.userId
        \o message.reserved14

DecodeResetUserPasswordMessage(bytes) ==
    LET userId == ReadBytes(bytes, 4) IN IF ~userId.ok THEN Fail ELSE
    LET reserved14 == ReadBytes(userId.rest, 14) IN IF ~reserved14.ok THEN Fail ELSE
    Ok([ userId     |-> userId.value,
         reserved14 |-> reserved14.value ], reserved14.rest)

ZeroResetUserPasswordMessage ==
    [ userId     |-> [i \in 1 .. 4 |-> 0],
      reserved14 |-> [i \in 1 .. 14 |-> 0] ]

(* Reset User Password Message at zero, then each field in turn at the values it is checked at *)
CheckedResetUserPasswordMessage ==
    { ZeroResetUserPasswordMessage }
        \cup { [ZeroResetUserPasswordMessage EXCEPT !.userId = one] : one \in Sample(4) }
        \cup { [ZeroResetUserPasswordMessage EXCEPT !.reserved14 = one] : one \in Sample(14) }

(***************************************************************************)
(* Collateral User Status Change Request Message: 12 bytes                 *)
(***************************************************************************)

CollateralUserStatusChangeRequestMessage ==
    [ userId     : Sample(4),
      colUserBit : Sample(1),
      reserved7  : Sample(7) ]

EncodeCollateralUserStatusChangeRequestMessage(message) ==
    message.userId
        \o message.colUserBit
        \o message.reserved7

DecodeCollateralUserStatusChangeRequestMessage(bytes) ==
    LET userId == ReadBytes(bytes, 4) IN IF ~userId.ok THEN Fail ELSE
    LET colUserBit == ReadBytes(userId.rest, 1) IN IF ~colUserBit.ok THEN Fail ELSE
    LET reserved7 == ReadBytes(colUserBit.rest, 7) IN IF ~reserved7.ok THEN Fail ELSE
    Ok([ userId     |-> userId.value,
         colUserBit |-> colUserBit.value,
         reserved7  |-> reserved7.value ], reserved7.rest)

ZeroCollateralUserStatusChangeRequestMessage ==
    [ userId     |-> [i \in 1 .. 4 |-> 0],
      colUserBit |-> [i \in 1 .. 1 |-> 0],
      reserved7  |-> [i \in 1 .. 7 |-> 0] ]

(* Collateral User Status Change Request Message at zero, then each field in turn at the values it is checked at *)
CheckedCollateralUserStatusChangeRequestMessage ==
    { ZeroCollateralUserStatusChangeRequestMessage }
        \cup { [ZeroCollateralUserStatusChangeRequestMessage EXCEPT !.userId = one] : one \in Sample(4) }
        \cup { [ZeroCollateralUserStatusChangeRequestMessage EXCEPT !.colUserBit = one] : one \in Sample(1) }
        \cup { [ZeroCollateralUserStatusChangeRequestMessage EXCEPT !.reserved7 = one] : one \in Sample(7) }

(***************************************************************************)
(* User Trade Modify Cancel Status Change Request Message: 12 bytes        *)
(***************************************************************************)

UserTradeModifyCancelStatusChangeRequestMessage ==
    [ userId       : Sample(4),
      trdModCxlBit : Sample(1),
      reserved7    : Sample(7) ]

EncodeUserTradeModifyCancelStatusChangeRequestMessage(message) ==
    message.userId
        \o message.trdModCxlBit
        \o message.reserved7

DecodeUserTradeModifyCancelStatusChangeRequestMessage(bytes) ==
    LET userId == ReadBytes(bytes, 4) IN IF ~userId.ok THEN Fail ELSE
    LET trdModCxlBit == ReadBytes(userId.rest, 1) IN IF ~trdModCxlBit.ok THEN Fail ELSE
    LET reserved7 == ReadBytes(trdModCxlBit.rest, 7) IN IF ~reserved7.ok THEN Fail ELSE
    Ok([ userId       |-> userId.value,
         trdModCxlBit |-> trdModCxlBit.value,
         reserved7    |-> reserved7.value ], reserved7.rest)

ZeroUserTradeModifyCancelStatusChangeRequestMessage ==
    [ userId       |-> [i \in 1 .. 4 |-> 0],
      trdModCxlBit |-> [i \in 1 .. 1 |-> 0],
      reserved7    |-> [i \in 1 .. 7 |-> 0] ]

(* User Trade Modify Cancel Status Change Request Message at zero, then each field in turn at the values it is checked at *)
CheckedUserTradeModifyCancelStatusChangeRequestMessage ==
    { ZeroUserTradeModifyCancelStatusChangeRequestMessage }
        \cup { [ZeroUserTradeModifyCancelStatusChangeRequestMessage EXCEPT !.userId = one] : one \in Sample(4) }
        \cup { [ZeroUserTradeModifyCancelStatusChangeRequestMessage EXCEPT !.trdModCxlBit = one] : one \in Sample(1) }
        \cup { [ZeroUserTradeModifyCancelStatusChangeRequestMessage EXCEPT !.reserved7 = one] : one \in Sample(7) }

(***************************************************************************)
(* User Address Unlock Request Message: 74 bytes                           *)
(***************************************************************************)

UserAddressUnlockRequestMessage ==
    [ userId     : Sample(4),
      reserved70 : Sample(70) ]

EncodeUserAddressUnlockRequestMessage(message) ==
    message.userId
        \o message.reserved70

DecodeUserAddressUnlockRequestMessage(bytes) ==
    LET userId == ReadBytes(bytes, 4) IN IF ~userId.ok THEN Fail ELSE
    LET reserved70 == ReadBytes(userId.rest, 70) IN IF ~reserved70.ok THEN Fail ELSE
    Ok([ userId     |-> userId.value,
         reserved70 |-> reserved70.value ], reserved70.rest)

ZeroUserAddressUnlockRequestMessage ==
    [ userId     |-> [i \in 1 .. 4 |-> 0],
      reserved70 |-> [i \in 1 .. 70 |-> 0] ]

(* User Address Unlock Request Message at zero, then each field in turn at the values it is checked at *)
CheckedUserAddressUnlockRequestMessage ==
    { ZeroUserAddressUnlockRequestMessage }
        \cup { [ZeroUserAddressUnlockRequestMessage EXCEPT !.userId = one] : one \in Sample(4) }
        \cup { [ZeroUserAddressUnlockRequestMessage EXCEPT !.reserved70 = one] : one \in Sample(70) }

(***************************************************************************)
(* Nlt Order Inquiry Request Message: 6 bytes                              *)
(***************************************************************************)

NltOrderInquiryRequestMessage ==
    [ brokerId  : Sample(5),
      reserved1 : Sample(1) ]

EncodeNltOrderInquiryRequestMessage(message) ==
    message.brokerId
        \o message.reserved1

DecodeNltOrderInquiryRequestMessage(bytes) ==
    LET brokerId == ReadBytes(bytes, 5) IN IF ~brokerId.ok THEN Fail ELSE
    LET reserved1 == ReadBytes(brokerId.rest, 1) IN IF ~reserved1.ok THEN Fail ELSE
    Ok([ brokerId  |-> brokerId.value,
         reserved1 |-> reserved1.value ], reserved1.rest)

ZeroNltOrderInquiryRequestMessage ==
    [ brokerId  |-> [i \in 1 .. 5 |-> 0],
      reserved1 |-> [i \in 1 .. 1 |-> 0] ]

(* Nlt Order Inquiry Request Message at zero, then each field in turn at the values it is checked at *)
CheckedNltOrderInquiryRequestMessage ==
    { ZeroNltOrderInquiryRequestMessage }
        \cup { [ZeroNltOrderInquiryRequestMessage EXCEPT !.brokerId = one] : one \in Sample(5) }
        \cup { [ZeroNltOrderInquiryRequestMessage EXCEPT !.reserved1 = one] : one \in Sample(1) }

(***************************************************************************)
(* Client Message Payload, selected by Transaction Code                    *)
(***************************************************************************)

SignOnRequestInMessageCode == 2300  \* 0x8fc
SignOnRequestInMessageCode2 == 5584  \* 0x15d0
SignOffRequestInMessageCode == 2320  \* 0x910
SystemInformationInMessageCode == 1600  \* 0x640
UpdateLocalDatabaseInMessageCode == 7300  \* 0x1c84
DownloadRequestMessageCode == 7000  \* 0x1b58
OrderEntryRequestMessageCode == 2000  \* 0x7d0
OrderEntryRequestMessageCode2 == 2082  \* 0x822
OrderModificationRequestMessageCode == 2040  \* 0x7f8
OrderModificationRequestMessageCode2 == 2084  \* 0x824
OrderCancellationRequestMessageCode == 2070  \* 0x816
OrderCancellationRequestMessageCode2 == 2086  \* 0x826
KillSwitchRequestMessageCode == 2062  \* 0x80e
PriceModificationMessageCode == 2013  \* 0x7dd
TradeInquiryMessageCode == 5440  \* 0x1540
TradeInquiryMessageCode2 == 5445  \* 0x1545
TradeInquiryMessageCode3 == 5448  \* 0x1548
TradeInquiryMessageCode4 == 5451  \* 0x154b
SpreadOrderEntryRequestMessageCode == 2100  \* 0x834
SpreadOrderEntryRequestMessageCode2 == 2102  \* 0x836
SpreadOrderEntryRequestMessageCode3 == 2104  \* 0x838
SpreadOrderEntryRequestMessageCode4 == 2106  \* 0x83a
SpreadOrderEntryRequestMessageCode5 == 2118  \* 0x846
MbaInquiryRequestMessageCode == 1684  \* 0x694
MbaInquiryRequestMessageCode2 == 1686  \* 0x696
MbaInquiryRequestMessageCode3 == 1688  \* 0x698
GatewayRouterRequestMessageCode == 2400  \* 0x960
SecureBoxRegistrationRequestInMessageCode == 23008  \* 0x59e0
BoxSignOnRequestInMessageCode == 23000  \* 0x59d8
HeartbeatMessageCode == 23506  \* 0x5bd2
BranchOrderValueLimitUpdateRequestMessageCode == 5716  \* 0x1654
UserOrderValueLimitUpdateMessageCode == 5730  \* 0x1662
NormalOrderLimitUpdateMessageCode == 5732  \* 0x1664
NormalOrderLimitUpdateMessageCode2 == 5771  \* 0x168b
ResetUserPasswordMessageCode == 5740  \* 0x166c
CollateralUserStatusChangeRequestMessageCode == 5744  \* 0x1670
UserTradeModifyCancelStatusChangeRequestMessageCode == 5738  \* 0x166a
UserAddressUnlockRequestMessageCode == 5427  \* 0x1533
NltOrderInquiryRequestMessageCode == 1242  \* 0x4da

ClientMessagePayload ==
    [ tag : {SignOnRequestInMessageCode}, body : SignOnRequestInMessage ]
        \cup [ tag : {SignOnRequestInMessageCode2}, body : SignOnRequestInMessage ]
        \cup [ tag : {SignOffRequestInMessageCode}, body : {[empty |-> 0]} ]
        \cup [ tag : {SystemInformationInMessageCode}, body : SystemInformationInMessage ]
        \cup [ tag : {UpdateLocalDatabaseInMessageCode}, body : UpdateLocalDatabaseInMessage ]
        \cup [ tag : {DownloadRequestMessageCode}, body : DownloadRequestMessage ]
        \cup [ tag : {OrderEntryRequestMessageCode}, body : OrderEntryRequestMessage ]
        \cup [ tag : {OrderEntryRequestMessageCode2}, body : OrderEntryRequestMessage ]
        \cup [ tag : {OrderModificationRequestMessageCode}, body : OrderModificationRequestMessage ]
        \cup [ tag : {OrderModificationRequestMessageCode2}, body : OrderModificationRequestMessage ]
        \cup [ tag : {OrderCancellationRequestMessageCode}, body : OrderCancellationRequestMessage ]
        \cup [ tag : {OrderCancellationRequestMessageCode2}, body : OrderCancellationRequestMessage ]
        \cup [ tag : {KillSwitchRequestMessageCode}, body : KillSwitchRequestMessage ]
        \cup [ tag : {PriceModificationMessageCode}, body : PriceModificationMessage ]
        \cup [ tag : {TradeInquiryMessageCode}, body : TradeInquiryMessage ]
        \cup [ tag : {TradeInquiryMessageCode2}, body : TradeInquiryMessage ]
        \cup [ tag : {TradeInquiryMessageCode3}, body : TradeInquiryMessage ]
        \cup [ tag : {TradeInquiryMessageCode4}, body : TradeInquiryMessage ]
        \cup [ tag : {SpreadOrderEntryRequestMessageCode}, body : SpreadOrderEntryRequestMessage ]
        \cup [ tag : {SpreadOrderEntryRequestMessageCode2}, body : SpreadOrderEntryRequestMessage ]
        \cup [ tag : {SpreadOrderEntryRequestMessageCode3}, body : SpreadOrderEntryRequestMessage ]
        \cup [ tag : {SpreadOrderEntryRequestMessageCode4}, body : SpreadOrderEntryRequestMessage ]
        \cup [ tag : {SpreadOrderEntryRequestMessageCode5}, body : SpreadOrderEntryRequestMessage ]
        \cup [ tag : {MbaInquiryRequestMessageCode}, body : MbaInquiryRequestMessage ]
        \cup [ tag : {MbaInquiryRequestMessageCode2}, body : MbaInquiryRequestMessage ]
        \cup [ tag : {MbaInquiryRequestMessageCode3}, body : MbaInquiryRequestMessage ]
        \cup [ tag : {GatewayRouterRequestMessageCode}, body : GatewayRouterRequestMessage ]
        \cup [ tag : {SecureBoxRegistrationRequestInMessageCode}, body : SecureBoxRegistrationRequestInMessage ]
        \cup [ tag : {BoxSignOnRequestInMessageCode}, body : BoxSignOnRequestInMessage ]
        \cup [ tag : {HeartbeatMessageCode}, body : {[empty |-> 0]} ]
        \cup [ tag : {BranchOrderValueLimitUpdateRequestMessageCode}, body : BranchOrderValueLimitUpdateRequestMessage ]
        \cup [ tag : {UserOrderValueLimitUpdateMessageCode}, body : UserOrderValueLimitUpdateMessage ]
        \cup [ tag : {NormalOrderLimitUpdateMessageCode}, body : NormalOrderLimitUpdateMessage ]
        \cup [ tag : {NormalOrderLimitUpdateMessageCode2}, body : NormalOrderLimitUpdateMessage ]
        \cup [ tag : {ResetUserPasswordMessageCode}, body : ResetUserPasswordMessage ]
        \cup [ tag : {CollateralUserStatusChangeRequestMessageCode}, body : CollateralUserStatusChangeRequestMessage ]
        \cup [ tag : {UserTradeModifyCancelStatusChangeRequestMessageCode}, body : UserTradeModifyCancelStatusChangeRequestMessage ]
        \cup [ tag : {UserAddressUnlockRequestMessageCode}, body : UserAddressUnlockRequestMessage ]
        \cup [ tag : {NltOrderInquiryRequestMessageCode}, body : NltOrderInquiryRequestMessage ]

EncodeClientMessagePayload(message) ==
    CASE message.tag = SignOnRequestInMessageCode -> EncodeSignOnRequestInMessage(message.body)
      [] message.tag = SignOnRequestInMessageCode2 -> EncodeSignOnRequestInMessage(message.body)
      [] message.tag = SignOffRequestInMessageCode -> << >>
      [] message.tag = SystemInformationInMessageCode -> EncodeSystemInformationInMessage(message.body)
      [] message.tag = UpdateLocalDatabaseInMessageCode -> EncodeUpdateLocalDatabaseInMessage(message.body)
      [] message.tag = DownloadRequestMessageCode -> EncodeDownloadRequestMessage(message.body)
      [] message.tag = OrderEntryRequestMessageCode -> EncodeOrderEntryRequestMessage(message.body)
      [] message.tag = OrderEntryRequestMessageCode2 -> EncodeOrderEntryRequestMessage(message.body)
      [] message.tag = OrderModificationRequestMessageCode -> EncodeOrderModificationRequestMessage(message.body)
      [] message.tag = OrderModificationRequestMessageCode2 -> EncodeOrderModificationRequestMessage(message.body)
      [] message.tag = OrderCancellationRequestMessageCode -> EncodeOrderCancellationRequestMessage(message.body)
      [] message.tag = OrderCancellationRequestMessageCode2 -> EncodeOrderCancellationRequestMessage(message.body)
      [] message.tag = KillSwitchRequestMessageCode -> EncodeKillSwitchRequestMessage(message.body)
      [] message.tag = PriceModificationMessageCode -> EncodePriceModificationMessage(message.body)
      [] message.tag = TradeInquiryMessageCode -> EncodeTradeInquiryMessage(message.body)
      [] message.tag = TradeInquiryMessageCode2 -> EncodeTradeInquiryMessage(message.body)
      [] message.tag = TradeInquiryMessageCode3 -> EncodeTradeInquiryMessage(message.body)
      [] message.tag = TradeInquiryMessageCode4 -> EncodeTradeInquiryMessage(message.body)
      [] message.tag = SpreadOrderEntryRequestMessageCode -> EncodeSpreadOrderEntryRequestMessage(message.body)
      [] message.tag = SpreadOrderEntryRequestMessageCode2 -> EncodeSpreadOrderEntryRequestMessage(message.body)
      [] message.tag = SpreadOrderEntryRequestMessageCode3 -> EncodeSpreadOrderEntryRequestMessage(message.body)
      [] message.tag = SpreadOrderEntryRequestMessageCode4 -> EncodeSpreadOrderEntryRequestMessage(message.body)
      [] message.tag = SpreadOrderEntryRequestMessageCode5 -> EncodeSpreadOrderEntryRequestMessage(message.body)
      [] message.tag = MbaInquiryRequestMessageCode -> EncodeMbaInquiryRequestMessage(message.body)
      [] message.tag = MbaInquiryRequestMessageCode2 -> EncodeMbaInquiryRequestMessage(message.body)
      [] message.tag = MbaInquiryRequestMessageCode3 -> EncodeMbaInquiryRequestMessage(message.body)
      [] message.tag = GatewayRouterRequestMessageCode -> EncodeGatewayRouterRequestMessage(message.body)
      [] message.tag = SecureBoxRegistrationRequestInMessageCode -> EncodeSecureBoxRegistrationRequestInMessage(message.body)
      [] message.tag = BoxSignOnRequestInMessageCode -> EncodeBoxSignOnRequestInMessage(message.body)
      [] message.tag = HeartbeatMessageCode -> << >>
      [] message.tag = BranchOrderValueLimitUpdateRequestMessageCode -> EncodeBranchOrderValueLimitUpdateRequestMessage(message.body)
      [] message.tag = UserOrderValueLimitUpdateMessageCode -> EncodeUserOrderValueLimitUpdateMessage(message.body)
      [] message.tag = NormalOrderLimitUpdateMessageCode -> EncodeNormalOrderLimitUpdateMessage(message.body)
      [] message.tag = NormalOrderLimitUpdateMessageCode2 -> EncodeNormalOrderLimitUpdateMessage(message.body)
      [] message.tag = ResetUserPasswordMessageCode -> EncodeResetUserPasswordMessage(message.body)
      [] message.tag = CollateralUserStatusChangeRequestMessageCode -> EncodeCollateralUserStatusChangeRequestMessage(message.body)
      [] message.tag = UserTradeModifyCancelStatusChangeRequestMessageCode -> EncodeUserTradeModifyCancelStatusChangeRequestMessage(message.body)
      [] message.tag = UserAddressUnlockRequestMessageCode -> EncodeUserAddressUnlockRequestMessage(message.body)
      [] message.tag = NltOrderInquiryRequestMessageCode -> EncodeNltOrderInquiryRequestMessage(message.body)

DecodeClientMessagePayload(tag, bytes) ==
    LET read ==
            CASE tag = SignOnRequestInMessageCode -> DecodeSignOnRequestInMessage(bytes)
              [] tag = SignOnRequestInMessageCode2 -> DecodeSignOnRequestInMessage(bytes)
              [] tag = SignOffRequestInMessageCode -> Ok([empty |-> 0], bytes)
              [] tag = SystemInformationInMessageCode -> DecodeSystemInformationInMessage(bytes)
              [] tag = UpdateLocalDatabaseInMessageCode -> DecodeUpdateLocalDatabaseInMessage(bytes)
              [] tag = DownloadRequestMessageCode -> DecodeDownloadRequestMessage(bytes)
              [] tag = OrderEntryRequestMessageCode -> DecodeOrderEntryRequestMessage(bytes)
              [] tag = OrderEntryRequestMessageCode2 -> DecodeOrderEntryRequestMessage(bytes)
              [] tag = OrderModificationRequestMessageCode -> DecodeOrderModificationRequestMessage(bytes)
              [] tag = OrderModificationRequestMessageCode2 -> DecodeOrderModificationRequestMessage(bytes)
              [] tag = OrderCancellationRequestMessageCode -> DecodeOrderCancellationRequestMessage(bytes)
              [] tag = OrderCancellationRequestMessageCode2 -> DecodeOrderCancellationRequestMessage(bytes)
              [] tag = KillSwitchRequestMessageCode -> DecodeKillSwitchRequestMessage(bytes)
              [] tag = PriceModificationMessageCode -> DecodePriceModificationMessage(bytes)
              [] tag = TradeInquiryMessageCode -> DecodeTradeInquiryMessage(bytes)
              [] tag = TradeInquiryMessageCode2 -> DecodeTradeInquiryMessage(bytes)
              [] tag = TradeInquiryMessageCode3 -> DecodeTradeInquiryMessage(bytes)
              [] tag = TradeInquiryMessageCode4 -> DecodeTradeInquiryMessage(bytes)
              [] tag = SpreadOrderEntryRequestMessageCode -> DecodeSpreadOrderEntryRequestMessage(bytes)
              [] tag = SpreadOrderEntryRequestMessageCode2 -> DecodeSpreadOrderEntryRequestMessage(bytes)
              [] tag = SpreadOrderEntryRequestMessageCode3 -> DecodeSpreadOrderEntryRequestMessage(bytes)
              [] tag = SpreadOrderEntryRequestMessageCode4 -> DecodeSpreadOrderEntryRequestMessage(bytes)
              [] tag = SpreadOrderEntryRequestMessageCode5 -> DecodeSpreadOrderEntryRequestMessage(bytes)
              [] tag = MbaInquiryRequestMessageCode -> DecodeMbaInquiryRequestMessage(bytes)
              [] tag = MbaInquiryRequestMessageCode2 -> DecodeMbaInquiryRequestMessage(bytes)
              [] tag = MbaInquiryRequestMessageCode3 -> DecodeMbaInquiryRequestMessage(bytes)
              [] tag = GatewayRouterRequestMessageCode -> DecodeGatewayRouterRequestMessage(bytes)
              [] tag = SecureBoxRegistrationRequestInMessageCode -> DecodeSecureBoxRegistrationRequestInMessage(bytes)
              [] tag = BoxSignOnRequestInMessageCode -> DecodeBoxSignOnRequestInMessage(bytes)
              [] tag = HeartbeatMessageCode -> Ok([empty |-> 0], bytes)
              [] tag = BranchOrderValueLimitUpdateRequestMessageCode -> DecodeBranchOrderValueLimitUpdateRequestMessage(bytes)
              [] tag = UserOrderValueLimitUpdateMessageCode -> DecodeUserOrderValueLimitUpdateMessage(bytes)
              [] tag = NormalOrderLimitUpdateMessageCode -> DecodeNormalOrderLimitUpdateMessage(bytes)
              [] tag = NormalOrderLimitUpdateMessageCode2 -> DecodeNormalOrderLimitUpdateMessage(bytes)
              [] tag = ResetUserPasswordMessageCode -> DecodeResetUserPasswordMessage(bytes)
              [] tag = CollateralUserStatusChangeRequestMessageCode -> DecodeCollateralUserStatusChangeRequestMessage(bytes)
              [] tag = UserTradeModifyCancelStatusChangeRequestMessageCode -> DecodeUserTradeModifyCancelStatusChangeRequestMessage(bytes)
              [] tag = UserAddressUnlockRequestMessageCode -> DecodeUserAddressUnlockRequestMessage(bytes)
              [] tag = NltOrderInquiryRequestMessageCode -> DecodeNltOrderInquiryRequestMessage(bytes)
              [] OTHER -> Fail
    IN  IF ~read.ok THEN Fail ELSE Ok([tag |-> tag, body |-> read.value], read.rest)

ZeroClientMessagePayload == [tag |-> SignOnRequestInMessageCode, body |-> ZeroSignOnRequestInMessage]

(* Each Client Message Payload in turn, at the values the message it names is checked at *)
CheckedClientMessagePayload ==
    { [tag |-> SignOnRequestInMessageCode, body |-> one] : one \in CheckedSignOnRequestInMessage }
        \cup { [tag |-> SignOnRequestInMessageCode2, body |-> one] : one \in CheckedSignOnRequestInMessage }
        \cup { [tag |-> SignOffRequestInMessageCode, body |-> [empty |-> 0]] }
        \cup { [tag |-> SystemInformationInMessageCode, body |-> one] : one \in CheckedSystemInformationInMessage }
        \cup { [tag |-> UpdateLocalDatabaseInMessageCode, body |-> one] : one \in CheckedUpdateLocalDatabaseInMessage }
        \cup { [tag |-> DownloadRequestMessageCode, body |-> one] : one \in CheckedDownloadRequestMessage }
        \cup { [tag |-> OrderEntryRequestMessageCode, body |-> one] : one \in CheckedOrderEntryRequestMessage }
        \cup { [tag |-> OrderEntryRequestMessageCode2, body |-> one] : one \in CheckedOrderEntryRequestMessage }
        \cup { [tag |-> OrderModificationRequestMessageCode, body |-> one] : one \in CheckedOrderModificationRequestMessage }
        \cup { [tag |-> OrderModificationRequestMessageCode2, body |-> one] : one \in CheckedOrderModificationRequestMessage }
        \cup { [tag |-> OrderCancellationRequestMessageCode, body |-> one] : one \in CheckedOrderCancellationRequestMessage }
        \cup { [tag |-> OrderCancellationRequestMessageCode2, body |-> one] : one \in CheckedOrderCancellationRequestMessage }
        \cup { [tag |-> KillSwitchRequestMessageCode, body |-> one] : one \in CheckedKillSwitchRequestMessage }
        \cup { [tag |-> PriceModificationMessageCode, body |-> one] : one \in CheckedPriceModificationMessage }
        \cup { [tag |-> TradeInquiryMessageCode, body |-> one] : one \in CheckedTradeInquiryMessage }
        \cup { [tag |-> TradeInquiryMessageCode2, body |-> one] : one \in CheckedTradeInquiryMessage }
        \cup { [tag |-> TradeInquiryMessageCode3, body |-> one] : one \in CheckedTradeInquiryMessage }
        \cup { [tag |-> TradeInquiryMessageCode4, body |-> one] : one \in CheckedTradeInquiryMessage }
        \cup { [tag |-> SpreadOrderEntryRequestMessageCode, body |-> one] : one \in CheckedSpreadOrderEntryRequestMessage }
        \cup { [tag |-> SpreadOrderEntryRequestMessageCode2, body |-> one] : one \in CheckedSpreadOrderEntryRequestMessage }
        \cup { [tag |-> SpreadOrderEntryRequestMessageCode3, body |-> one] : one \in CheckedSpreadOrderEntryRequestMessage }
        \cup { [tag |-> SpreadOrderEntryRequestMessageCode4, body |-> one] : one \in CheckedSpreadOrderEntryRequestMessage }
        \cup { [tag |-> SpreadOrderEntryRequestMessageCode5, body |-> one] : one \in CheckedSpreadOrderEntryRequestMessage }
        \cup { [tag |-> MbaInquiryRequestMessageCode, body |-> one] : one \in CheckedMbaInquiryRequestMessage }
        \cup { [tag |-> MbaInquiryRequestMessageCode2, body |-> one] : one \in CheckedMbaInquiryRequestMessage }
        \cup { [tag |-> MbaInquiryRequestMessageCode3, body |-> one] : one \in CheckedMbaInquiryRequestMessage }
        \cup { [tag |-> GatewayRouterRequestMessageCode, body |-> one] : one \in CheckedGatewayRouterRequestMessage }
        \cup { [tag |-> SecureBoxRegistrationRequestInMessageCode, body |-> one] : one \in CheckedSecureBoxRegistrationRequestInMessage }
        \cup { [tag |-> BoxSignOnRequestInMessageCode, body |-> one] : one \in CheckedBoxSignOnRequestInMessage }
        \cup { [tag |-> HeartbeatMessageCode, body |-> [empty |-> 0]] }
        \cup { [tag |-> BranchOrderValueLimitUpdateRequestMessageCode, body |-> one] : one \in CheckedBranchOrderValueLimitUpdateRequestMessage }
        \cup { [tag |-> UserOrderValueLimitUpdateMessageCode, body |-> one] : one \in CheckedUserOrderValueLimitUpdateMessage }
        \cup { [tag |-> NormalOrderLimitUpdateMessageCode, body |-> one] : one \in CheckedNormalOrderLimitUpdateMessage }
        \cup { [tag |-> NormalOrderLimitUpdateMessageCode2, body |-> one] : one \in CheckedNormalOrderLimitUpdateMessage }
        \cup { [tag |-> ResetUserPasswordMessageCode, body |-> one] : one \in CheckedResetUserPasswordMessage }
        \cup { [tag |-> CollateralUserStatusChangeRequestMessageCode, body |-> one] : one \in CheckedCollateralUserStatusChangeRequestMessage }
        \cup { [tag |-> UserTradeModifyCancelStatusChangeRequestMessageCode, body |-> one] : one \in CheckedUserTradeModifyCancelStatusChangeRequestMessage }
        \cup { [tag |-> UserAddressUnlockRequestMessageCode, body |-> one] : one \in CheckedUserAddressUnlockRequestMessage }
        \cup { [tag |-> NltOrderInquiryRequestMessageCode, body |-> one] : one \in CheckedNltOrderInquiryRequestMessage }

(***************************************************************************)
(* Client Message, framed by Message Length                                *)
(***************************************************************************)

ClientMessage ==
    [ logTime              : Sample(4),
      alphaChar            : Sample(2),
      traderId             : Sample(4),
      errorCode            : Sample(2),
      headerTimestamp      : Sample(8),
      timeStamp1           : Sample(8),
      timeStamp2           : Sample(8),
      clientMessagePayload : ClientMessagePayload ]

EncodeClientMessageBody(message) ==
    EncodeClientMessagePayload(message.clientMessagePayload)

(* Message Length counts the bytes it frames, so it is written from them *)
EncodeClientMessage(message) ==
    LET body == EncodeClientMessageBody(message)
    IN  EncodeUIntBE(message.clientMessagePayload.tag, 2) \o message.logTime \o message.alphaChar \o message.traderId \o message.errorCode \o message.headerTimestamp \o message.timeStamp1 \o message.timeStamp2 \o EncodeUIntBE(Len(body) + 40, 2) \o body

DecodeClientMessage(bytes) ==
    LET transactionCode == ReadUIntBE(bytes, 2) IN IF ~transactionCode.ok THEN Fail ELSE
    LET logTime == ReadBytes(transactionCode.rest, 4) IN IF ~logTime.ok THEN Fail ELSE
    LET alphaChar == ReadBytes(logTime.rest, 2) IN IF ~alphaChar.ok THEN Fail ELSE
    LET traderId == ReadBytes(alphaChar.rest, 4) IN IF ~traderId.ok THEN Fail ELSE
    LET errorCode == ReadBytes(traderId.rest, 2) IN IF ~errorCode.ok THEN Fail ELSE
    LET headerTimestamp == ReadBytes(errorCode.rest, 8) IN IF ~headerTimestamp.ok THEN Fail ELSE
    LET timeStamp1 == ReadBytes(headerTimestamp.rest, 8) IN IF ~timeStamp1.ok THEN Fail ELSE
    LET timeStamp2 == ReadBytes(timeStamp1.rest, 8) IN IF ~timeStamp2.ok THEN Fail ELSE
    LET length == ReadUIntBE(timeStamp2.rest, 2) IN IF ~length.ok THEN Fail ELSE
    LET size == length.value - 40 IN
    IF size < 0 \/ Len(length.rest) < size THEN Fail ELSE
    LET framed == SubSeq(length.rest, 1, size)
        beyond == SubSeq(length.rest, size + 1, Len(length.rest))
    IN
    LET clientMessagePayload == DecodeClientMessagePayload(transactionCode.value, framed) IN IF ~clientMessagePayload.ok THEN Fail ELSE
    IF clientMessagePayload.rest # << >> THEN Fail ELSE
    Ok([ logTime              |-> logTime.value,
         alphaChar            |-> alphaChar.value,
         traderId             |-> traderId.value,
         errorCode            |-> errorCode.value,
         headerTimestamp      |-> headerTimestamp.value,
         timeStamp1           |-> timeStamp1.value,
         timeStamp2           |-> timeStamp2.value,
         clientMessagePayload |-> clientMessagePayload.value ], beyond)

ZeroClientMessage ==
    [ logTime              |-> [i \in 1 .. 4 |-> 0],
      alphaChar            |-> [i \in 1 .. 2 |-> 0],
      traderId             |-> [i \in 1 .. 4 |-> 0],
      errorCode            |-> [i \in 1 .. 2 |-> 0],
      headerTimestamp      |-> [i \in 1 .. 8 |-> 0],
      timeStamp1           |-> [i \in 1 .. 8 |-> 0],
      timeStamp2           |-> [i \in 1 .. 8 |-> 0],
      clientMessagePayload |-> ZeroClientMessagePayload ]

(* Client Message at zero, then each field in turn at the values it is checked at *)
CheckedClientMessage ==
    { ZeroClientMessage }
        \cup { [ZeroClientMessage EXCEPT !.logTime = one] : one \in Sample(4) }
        \cup { [ZeroClientMessage EXCEPT !.alphaChar = one] : one \in Sample(2) }
        \cup { [ZeroClientMessage EXCEPT !.traderId = one] : one \in Sample(4) }
        \cup { [ZeroClientMessage EXCEPT !.errorCode = one] : one \in Sample(2) }
        \cup { [ZeroClientMessage EXCEPT !.headerTimestamp = one] : one \in Sample(8) }
        \cup { [ZeroClientMessage EXCEPT !.timeStamp1 = one] : one \in Sample(8) }
        \cup { [ZeroClientMessage EXCEPT !.timeStamp2 = one] : one \in Sample(8) }
        \cup { [ZeroClientMessage EXCEPT !.clientMessagePayload = one] : one \in CheckedClientMessagePayload }

(* A run of Client Message, written one after another *)
RECURSIVE EncodeClientMessageList(_)
EncodeClientMessageList(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeClientMessage(Head(messages)) \o EncodeClientMessageList(Tail(messages))

(* As many Client Message as the bytes hold, which is what its payload rule states. *)
(* Each one takes bytes off the reader, so the run ends where the data does. *)
RECURSIVE ReadClientMessageAll(_)
ReadClientMessageAll(bytes) ==
    IF bytes = << >>
    THEN Ok(<< >>, << >>)
    ELSE LET one == DecodeClientMessage(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadClientMessageAll(one.rest)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Client Message of each kind, for the lists that carry them *)
OneClientMessage ==
    { [ZeroClientMessage EXCEPT !.clientMessagePayload = [tag |-> SignOnRequestInMessageCode, body |-> ZeroSignOnRequestInMessage]],
      [ZeroClientMessage EXCEPT !.clientMessagePayload = [tag |-> SignOnRequestInMessageCode2, body |-> ZeroSignOnRequestInMessage]],
      [ZeroClientMessage EXCEPT !.clientMessagePayload = [tag |-> SignOffRequestInMessageCode, body |-> [empty |-> 0]]],
      [ZeroClientMessage EXCEPT !.clientMessagePayload = [tag |-> SystemInformationInMessageCode, body |-> ZeroSystemInformationInMessage]],
      [ZeroClientMessage EXCEPT !.clientMessagePayload = [tag |-> UpdateLocalDatabaseInMessageCode, body |-> ZeroUpdateLocalDatabaseInMessage]],
      [ZeroClientMessage EXCEPT !.clientMessagePayload = [tag |-> DownloadRequestMessageCode, body |-> ZeroDownloadRequestMessage]],
      [ZeroClientMessage EXCEPT !.clientMessagePayload = [tag |-> OrderEntryRequestMessageCode, body |-> ZeroOrderEntryRequestMessage]],
      [ZeroClientMessage EXCEPT !.clientMessagePayload = [tag |-> OrderEntryRequestMessageCode2, body |-> ZeroOrderEntryRequestMessage]],
      [ZeroClientMessage EXCEPT !.clientMessagePayload = [tag |-> OrderModificationRequestMessageCode, body |-> ZeroOrderModificationRequestMessage]],
      [ZeroClientMessage EXCEPT !.clientMessagePayload = [tag |-> OrderModificationRequestMessageCode2, body |-> ZeroOrderModificationRequestMessage]],
      [ZeroClientMessage EXCEPT !.clientMessagePayload = [tag |-> OrderCancellationRequestMessageCode, body |-> ZeroOrderCancellationRequestMessage]],
      [ZeroClientMessage EXCEPT !.clientMessagePayload = [tag |-> OrderCancellationRequestMessageCode2, body |-> ZeroOrderCancellationRequestMessage]],
      [ZeroClientMessage EXCEPT !.clientMessagePayload = [tag |-> KillSwitchRequestMessageCode, body |-> ZeroKillSwitchRequestMessage]],
      [ZeroClientMessage EXCEPT !.clientMessagePayload = [tag |-> PriceModificationMessageCode, body |-> ZeroPriceModificationMessage]],
      [ZeroClientMessage EXCEPT !.clientMessagePayload = [tag |-> TradeInquiryMessageCode, body |-> ZeroTradeInquiryMessage]],
      [ZeroClientMessage EXCEPT !.clientMessagePayload = [tag |-> TradeInquiryMessageCode2, body |-> ZeroTradeInquiryMessage]],
      [ZeroClientMessage EXCEPT !.clientMessagePayload = [tag |-> TradeInquiryMessageCode3, body |-> ZeroTradeInquiryMessage]],
      [ZeroClientMessage EXCEPT !.clientMessagePayload = [tag |-> TradeInquiryMessageCode4, body |-> ZeroTradeInquiryMessage]],
      [ZeroClientMessage EXCEPT !.clientMessagePayload = [tag |-> SpreadOrderEntryRequestMessageCode, body |-> ZeroSpreadOrderEntryRequestMessage]],
      [ZeroClientMessage EXCEPT !.clientMessagePayload = [tag |-> SpreadOrderEntryRequestMessageCode2, body |-> ZeroSpreadOrderEntryRequestMessage]],
      [ZeroClientMessage EXCEPT !.clientMessagePayload = [tag |-> SpreadOrderEntryRequestMessageCode3, body |-> ZeroSpreadOrderEntryRequestMessage]],
      [ZeroClientMessage EXCEPT !.clientMessagePayload = [tag |-> SpreadOrderEntryRequestMessageCode4, body |-> ZeroSpreadOrderEntryRequestMessage]],
      [ZeroClientMessage EXCEPT !.clientMessagePayload = [tag |-> SpreadOrderEntryRequestMessageCode5, body |-> ZeroSpreadOrderEntryRequestMessage]],
      [ZeroClientMessage EXCEPT !.clientMessagePayload = [tag |-> MbaInquiryRequestMessageCode, body |-> ZeroMbaInquiryRequestMessage]],
      [ZeroClientMessage EXCEPT !.clientMessagePayload = [tag |-> MbaInquiryRequestMessageCode2, body |-> ZeroMbaInquiryRequestMessage]],
      [ZeroClientMessage EXCEPT !.clientMessagePayload = [tag |-> MbaInquiryRequestMessageCode3, body |-> ZeroMbaInquiryRequestMessage]],
      [ZeroClientMessage EXCEPT !.clientMessagePayload = [tag |-> GatewayRouterRequestMessageCode, body |-> ZeroGatewayRouterRequestMessage]],
      [ZeroClientMessage EXCEPT !.clientMessagePayload = [tag |-> SecureBoxRegistrationRequestInMessageCode, body |-> ZeroSecureBoxRegistrationRequestInMessage]],
      [ZeroClientMessage EXCEPT !.clientMessagePayload = [tag |-> BoxSignOnRequestInMessageCode, body |-> ZeroBoxSignOnRequestInMessage]],
      [ZeroClientMessage EXCEPT !.clientMessagePayload = [tag |-> HeartbeatMessageCode, body |-> [empty |-> 0]]],
      [ZeroClientMessage EXCEPT !.clientMessagePayload = [tag |-> BranchOrderValueLimitUpdateRequestMessageCode, body |-> ZeroBranchOrderValueLimitUpdateRequestMessage]],
      [ZeroClientMessage EXCEPT !.clientMessagePayload = [tag |-> UserOrderValueLimitUpdateMessageCode, body |-> ZeroUserOrderValueLimitUpdateMessage]],
      [ZeroClientMessage EXCEPT !.clientMessagePayload = [tag |-> NormalOrderLimitUpdateMessageCode, body |-> ZeroNormalOrderLimitUpdateMessage]],
      [ZeroClientMessage EXCEPT !.clientMessagePayload = [tag |-> NormalOrderLimitUpdateMessageCode2, body |-> ZeroNormalOrderLimitUpdateMessage]],
      [ZeroClientMessage EXCEPT !.clientMessagePayload = [tag |-> ResetUserPasswordMessageCode, body |-> ZeroResetUserPasswordMessage]],
      [ZeroClientMessage EXCEPT !.clientMessagePayload = [tag |-> CollateralUserStatusChangeRequestMessageCode, body |-> ZeroCollateralUserStatusChangeRequestMessage]],
      [ZeroClientMessage EXCEPT !.clientMessagePayload = [tag |-> UserTradeModifyCancelStatusChangeRequestMessageCode, body |-> ZeroUserTradeModifyCancelStatusChangeRequestMessage]],
      [ZeroClientMessage EXCEPT !.clientMessagePayload = [tag |-> UserAddressUnlockRequestMessageCode, body |-> ZeroUserAddressUnlockRequestMessage]],
      [ZeroClientMessage EXCEPT !.clientMessagePayload = [tag |-> NltOrderInquiryRequestMessageCode, body |-> ZeroNltOrderInquiryRequestMessage]] }

(***************************************************************************)
(* Client Packet                                                           *)
(***************************************************************************)

ClientPacket ==
    [ clientMessage : SampleLists(OneClientMessage) ]

EncodeClientPacket(message) ==
    EncodeClientMessageList(message.clientMessage)

DecodeClientPacket(bytes) ==
    LET clientMessage == ReadClientMessageAll(bytes) IN IF ~clientMessage.ok THEN Fail ELSE
    Ok([ clientMessage |-> clientMessage.value ], clientMessage.rest)

ZeroClientPacket ==
    [ clientMessage |-> << >> ]

(* Client Packet at zero, then each field in turn at the values it is checked at *)
CheckedClientPacket ==
    { ZeroClientPacket }
        \cup { [ZeroClientPacket EXCEPT !.clientMessage = one] : one \in SampleLists(OneClientMessage) }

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

(* Every Sign On Request In Message decodes back to what was encoded, and leaves nothing over *)
RoundTripSignOnRequestInMessage ==
    \A message \in CheckedSignOnRequestInMessage :
        LET read == DecodeSignOnRequestInMessage(EncodeSignOnRequestInMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every System Information In Message decodes back to what was encoded, and leaves nothing over *)
RoundTripSystemInformationInMessage ==
    \A message \in CheckedSystemInformationInMessage :
        LET read == DecodeSystemInformationInMessage(EncodeSystemInformationInMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every St Market Status decodes back to what was encoded, and leaves nothing over *)
RoundTripStMarketStatus ==
    \A message \in CheckedStMarketStatus :
        LET read == DecodeStMarketStatus(EncodeStMarketStatus(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every St Ex Market Status decodes back to what was encoded, and leaves nothing over *)
RoundTripStExMarketStatus ==
    \A message \in CheckedStExMarketStatus :
        LET read == DecodeStExMarketStatus(EncodeStExMarketStatus(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every St Pl Market Status decodes back to what was encoded, and leaves nothing over *)
RoundTripStPlMarketStatus ==
    \A message \in CheckedStPlMarketStatus :
        LET read == DecodeStPlMarketStatus(EncodeStPlMarketStatus(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Update Local Database In Message decodes back to what was encoded, and leaves nothing over *)
RoundTripUpdateLocalDatabaseInMessage ==
    \A message \in CheckedUpdateLocalDatabaseInMessage :
        LET read == DecodeUpdateLocalDatabaseInMessage(EncodeUpdateLocalDatabaseInMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Download Request Message decodes back to what was encoded, and leaves nothing over *)
RoundTripDownloadRequestMessage ==
    \A message \in CheckedDownloadRequestMessage :
        LET read == DecodeDownloadRequestMessage(EncodeDownloadRequestMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Contract Desc decodes back to what was encoded, and leaves nothing over *)
RoundTripContractDesc ==
    \A message \in CheckedContractDesc :
        LET read == DecodeContractDesc(EncodeContractDesc(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Order Entry Body decodes back to what was encoded, and leaves nothing over *)
RoundTripOrderEntryBody ==
    \A message \in CheckedOrderEntryBody :
        LET read == DecodeOrderEntryBody(EncodeOrderEntryBody(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Order Entry Request Message decodes back to what was encoded, and leaves nothing over *)
RoundTripOrderEntryRequestMessage ==
    \A message \in CheckedOrderEntryRequestMessage :
        LET read == DecodeOrderEntryRequestMessage(EncodeOrderEntryRequestMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Contract Desc decodes back to what was encoded, and leaves nothing over *)
RoundTripContractDesc2 ==
    \A message \in CheckedContractDesc2 :
        LET read == DecodeContractDesc2(EncodeContractDesc2(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Order Entry Body decodes back to what was encoded, and leaves nothing over *)
RoundTripOrderEntryBody2 ==
    \A message \in CheckedOrderEntryBody2 :
        LET read == DecodeOrderEntryBody2(EncodeOrderEntryBody2(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Order Modification Request Message decodes back to what was encoded, and leaves nothing over *)
RoundTripOrderModificationRequestMessage ==
    \A message \in CheckedOrderModificationRequestMessage :
        LET read == DecodeOrderModificationRequestMessage(EncodeOrderModificationRequestMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Contract Desc decodes back to what was encoded, and leaves nothing over *)
RoundTripContractDesc3 ==
    \A message \in CheckedContractDesc3 :
        LET read == DecodeContractDesc3(EncodeContractDesc3(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Order Entry Body decodes back to what was encoded, and leaves nothing over *)
RoundTripOrderEntryBody3 ==
    \A message \in CheckedOrderEntryBody3 :
        LET read == DecodeOrderEntryBody3(EncodeOrderEntryBody3(message))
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

(* Every Contract Desc decodes back to what was encoded, and leaves nothing over *)
RoundTripContractDesc4 ==
    \A message \in CheckedContractDesc4 :
        LET read == DecodeContractDesc4(EncodeContractDesc4(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Order Entry Body decodes back to what was encoded, and leaves nothing over *)
RoundTripOrderEntryBody4 ==
    \A message \in CheckedOrderEntryBody4 :
        LET read == DecodeOrderEntryBody4(EncodeOrderEntryBody4(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Kill Switch Request Message decodes back to what was encoded, and leaves nothing over *)
RoundTripKillSwitchRequestMessage ==
    \A message \in CheckedKillSwitchRequestMessage :
        LET read == DecodeKillSwitchRequestMessage(EncodeKillSwitchRequestMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Price Modification Message decodes back to what was encoded, and leaves nothing over *)
RoundTripPriceModificationMessage ==
    \A message \in CheckedPriceModificationMessage :
        LET read == DecodePriceModificationMessage(EncodePriceModificationMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Contract Desc decodes back to what was encoded, and leaves nothing over *)
RoundTripContractDesc5 ==
    \A message \in CheckedContractDesc5 :
        LET read == DecodeContractDesc5(EncodeContractDesc5(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Trade Inquiry Body decodes back to what was encoded, and leaves nothing over *)
RoundTripTradeInquiryBody ==
    \A message \in CheckedTradeInquiryBody :
        LET read == DecodeTradeInquiryBody(EncodeTradeInquiryBody(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Trade Inquiry Message decodes back to what was encoded, and leaves nothing over *)
RoundTripTradeInquiryMessage ==
    \A message \in CheckedTradeInquiryMessage :
        LET read == DecodeTradeInquiryMessage(EncodeTradeInquiryMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Contract Desc decodes back to what was encoded, and leaves nothing over *)
RoundTripContractDesc6 ==
    \A message \in CheckedContractDesc6 :
        LET read == DecodeContractDesc6(EncodeContractDesc6(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Contract Desc decodes back to what was encoded, and leaves nothing over *)
RoundTripContractDesc7 ==
    \A message \in CheckedContractDesc7 :
        LET read == DecodeContractDesc7(EncodeContractDesc7(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Ms Spd Leg Info decodes back to what was encoded, and leaves nothing over *)
RoundTripMsSpdLegInfo ==
    \A message \in CheckedMsSpdLegInfo :
        LET read == DecodeMsSpdLegInfo(EncodeMsSpdLegInfo(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Spread Order Body decodes back to what was encoded, and leaves nothing over *)
RoundTripSpreadOrderBody ==
    \A message \in CheckedSpreadOrderBody :
        LET read == DecodeSpreadOrderBody(EncodeSpreadOrderBody(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Spread Order Entry Request Message decodes back to what was encoded, and leaves nothing over *)
RoundTripSpreadOrderEntryRequestMessage ==
    \A message \in CheckedSpreadOrderEntryRequestMessage :
        LET read == DecodeSpreadOrderEntryRequestMessage(EncodeSpreadOrderEntryRequestMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Mba Inquiry Definition decodes back to what was encoded, and leaves nothing over *)
RoundTripMbaInquiryDefinition ==
    \A message \in CheckedMbaInquiryDefinition :
        LET read == DecodeMbaInquiryDefinition(EncodeMbaInquiryDefinition(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Mba Inquiry Request Message decodes back to what was encoded, and leaves nothing over *)
RoundTripMbaInquiryRequestMessage ==
    \A message \in CheckedMbaInquiryRequestMessage :
        LET read == DecodeMbaInquiryRequestMessage(EncodeMbaInquiryRequestMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Gateway Router Request Message decodes back to what was encoded, and leaves nothing over *)
RoundTripGatewayRouterRequestMessage ==
    \A message \in CheckedGatewayRouterRequestMessage :
        LET read == DecodeGatewayRouterRequestMessage(EncodeGatewayRouterRequestMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Secure Box Registration Request In Message decodes back to what was encoded, and leaves nothing over *)
RoundTripSecureBoxRegistrationRequestInMessage ==
    \A message \in CheckedSecureBoxRegistrationRequestInMessage :
        LET read == DecodeSecureBoxRegistrationRequestInMessage(EncodeSecureBoxRegistrationRequestInMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Box Sign On Request In Message decodes back to what was encoded, and leaves nothing over *)
RoundTripBoxSignOnRequestInMessage ==
    \A message \in CheckedBoxSignOnRequestInMessage :
        LET read == DecodeBoxSignOnRequestInMessage(EncodeBoxSignOnRequestInMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Branch Limits decodes back to what was encoded, and leaves nothing over *)
RoundTripBranchLimits ==
    \A message \in CheckedBranchLimits :
        LET read == DecodeBranchLimits(EncodeBranchLimits(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Branch Order Value Limit Body decodes back to what was encoded, and leaves nothing over *)
RoundTripBranchOrderValueLimitBody ==
    \A message \in CheckedBranchOrderValueLimitBody :
        LET read == DecodeBranchOrderValueLimitBody(EncodeBranchOrderValueLimitBody(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Branch Order Value Limit Update Request Message decodes back to what was encoded, and leaves nothing over *)
RoundTripBranchOrderValueLimitUpdateRequestMessage ==
    \A message \in CheckedBranchOrderValueLimitUpdateRequestMessage :
        LET read == DecodeBranchOrderValueLimitUpdateRequestMessage(EncodeBranchOrderValueLimitUpdateRequestMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every User Limits decodes back to what was encoded, and leaves nothing over *)
RoundTripUserLimits ==
    \A message \in CheckedUserLimits :
        LET read == DecodeUserLimits(EncodeUserLimits(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every User Order Value Limit Body decodes back to what was encoded, and leaves nothing over *)
RoundTripUserOrderValueLimitBody ==
    \A message \in CheckedUserOrderValueLimitBody :
        LET read == DecodeUserOrderValueLimitBody(EncodeUserOrderValueLimitBody(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every User Order Value Limit Update Message decodes back to what was encoded, and leaves nothing over *)
RoundTripUserOrderValueLimitUpdateMessage ==
    \A message \in CheckedUserOrderValueLimitUpdateMessage :
        LET read == DecodeUserOrderValueLimitUpdateMessage(EncodeUserOrderValueLimitUpdateMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Normal Order Limit Update Message decodes back to what was encoded, and leaves nothing over *)
RoundTripNormalOrderLimitUpdateMessage ==
    \A message \in CheckedNormalOrderLimitUpdateMessage :
        LET read == DecodeNormalOrderLimitUpdateMessage(EncodeNormalOrderLimitUpdateMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Reset User Password Message decodes back to what was encoded, and leaves nothing over *)
RoundTripResetUserPasswordMessage ==
    \A message \in CheckedResetUserPasswordMessage :
        LET read == DecodeResetUserPasswordMessage(EncodeResetUserPasswordMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Collateral User Status Change Request Message decodes back to what was encoded, and leaves nothing over *)
RoundTripCollateralUserStatusChangeRequestMessage ==
    \A message \in CheckedCollateralUserStatusChangeRequestMessage :
        LET read == DecodeCollateralUserStatusChangeRequestMessage(EncodeCollateralUserStatusChangeRequestMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every User Trade Modify Cancel Status Change Request Message decodes back to what was encoded, and leaves nothing over *)
RoundTripUserTradeModifyCancelStatusChangeRequestMessage ==
    \A message \in CheckedUserTradeModifyCancelStatusChangeRequestMessage :
        LET read == DecodeUserTradeModifyCancelStatusChangeRequestMessage(EncodeUserTradeModifyCancelStatusChangeRequestMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every User Address Unlock Request Message decodes back to what was encoded, and leaves nothing over *)
RoundTripUserAddressUnlockRequestMessage ==
    \A message \in CheckedUserAddressUnlockRequestMessage :
        LET read == DecodeUserAddressUnlockRequestMessage(EncodeUserAddressUnlockRequestMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Nlt Order Inquiry Request Message decodes back to what was encoded, and leaves nothing over *)
RoundTripNltOrderInquiryRequestMessage ==
    \A message \in CheckedNltOrderInquiryRequestMessage :
        LET read == DecodeNltOrderInquiryRequestMessage(EncodeNltOrderInquiryRequestMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Client Message decodes back to what was encoded, and leaves nothing over *)
RoundTripClientMessage ==
    \A message \in CheckedClientMessage :
        LET read == DecodeClientMessage(EncodeClientMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Client Packet decodes back to what was encoded, and leaves nothing over *)
RoundTripClientPacket ==
    \A message \in CheckedClientPacket :
        LET read == DecodeClientPacket(EncodeClientPacket(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* A Client Message Payload is selected by the Transaction Code it is written under *)
SelectsClientMessagePayload ==
    \A message \in CheckedClientMessagePayload :
        LET sent == EncodeClientMessagePayload(message)
            read == DecodeClientMessagePayload(message.tag, sent)
        IN  read.ok /\ read.value.tag = message.tag

(* Message Length is written from the bytes it frames *)
FramesClientMessage ==
    \A message \in CheckedClientMessage :
        LET bytes == EncodeClientMessage(message)
        IN  DecodeUIntBE(SubSeq(bytes, 39, 40)) = Len(bytes) - 0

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

(* Sign On Request In Message laid out: what each field holds, and the bytes the model sends it as *)
LaidSignOnRequestInMessage ==
    << [ value |-> [ userId                    |-> Placed(1, 4),
                     password                  |-> Placed(5, 8),
                     newPassword               |-> Placed(13, 8),
                     traderName                |-> Placed(21, 26),
                     lastPasswordChangeDate    |-> Placed(47, 4),
                     brokerId                  |-> Placed(51, 5),
                     reserved1                 |-> Placed(56, 1),
                     branchId                  |-> Placed(57, 2),
                     versionNumber             |-> Placed(59, 4),
                     batch2StartTime           |-> Placed(63, 4),
                     hostSwitchContext         |-> Placed(67, 1),
                     colour                    |-> Placed(68, 50),
                     secondReserved1           |-> Placed(118, 1),
                     userType                  |-> Placed(119, 2),
                     sequenceNumber            |-> Placed(121, 8),
                     wsClassName               |-> Placed(129, 14),
                     brokerStatus              |-> Placed(143, 1),
                     thirdReserved1            |-> Placed(144, 1),
                     stBrokerEligibilityPerMkt |-> Placed(145, 2),
                     memberType                |-> Placed(147, 2),
                     clearingStatus            |-> Placed(149, 1),
                     brokerName                |-> Placed(150, 25) ],
         sent  |-> Placed(1, 174) ] >>

(* Sign On Request In Message writes every byte where the model places it, and reads it from there *)
LayoutSignOnRequestInMessage ==
    \A at \in DOMAIN LaidSignOnRequestInMessage :
        LET laid == LaidSignOnRequestInMessage[at]
            read == DecodeSignOnRequestInMessage(laid.sent)
        IN  /\ EncodeSignOnRequestInMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* System Information In Message laid out: what each field holds, and the bytes the model sends it as *)
LaidSystemInformationInMessage ==
    << [ value |-> [ lastUpdatePortfolioTime |-> Placed(1, 4) ],
         sent  |-> Placed(1, 4) ] >>

(* System Information In Message writes every byte where the model places it, and reads it from there *)
LayoutSystemInformationInMessage ==
    \A at \in DOMAIN LaidSystemInformationInMessage :
        LET laid == LaidSystemInformationInMessage[at]
            read == DecodeSystemInformationInMessage(laid.sent)
        IN  /\ EncodeSystemInformationInMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* St Market Status laid out: what each field holds, and the bytes the model sends it as *)
LaidStMarketStatus ==
    << [ value |-> [ normal  |-> Placed(1, 2),
                     oddlot  |-> Placed(3, 2),
                     spot    |-> Placed(5, 2),
                     auction |-> Placed(7, 2) ],
         sent  |-> Placed(1, 8) ] >>

(* St Market Status writes every byte where the model places it, and reads it from there *)
LayoutStMarketStatus ==
    \A at \in DOMAIN LaidStMarketStatus :
        LET laid == LaidStMarketStatus[at]
            read == DecodeStMarketStatus(laid.sent)
        IN  /\ EncodeStMarketStatus(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* St Ex Market Status laid out: what each field holds, and the bytes the model sends it as *)
LaidStExMarketStatus ==
    << [ value |-> [ normal  |-> Placed(1, 2),
                     oddlot  |-> Placed(3, 2),
                     spot    |-> Placed(5, 2),
                     auction |-> Placed(7, 2) ],
         sent  |-> Placed(1, 8) ] >>

(* St Ex Market Status writes every byte where the model places it, and reads it from there *)
LayoutStExMarketStatus ==
    \A at \in DOMAIN LaidStExMarketStatus :
        LET laid == LaidStExMarketStatus[at]
            read == DecodeStExMarketStatus(laid.sent)
        IN  /\ EncodeStExMarketStatus(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* St Pl Market Status laid out: what each field holds, and the bytes the model sends it as *)
LaidStPlMarketStatus ==
    << [ value |-> [ normal  |-> Placed(1, 2),
                     oddlot  |-> Placed(3, 2),
                     spot    |-> Placed(5, 2),
                     auction |-> Placed(7, 2) ],
         sent  |-> Placed(1, 8) ] >>

(* St Pl Market Status writes every byte where the model places it, and reads it from there *)
LayoutStPlMarketStatus ==
    \A at \in DOMAIN LaidStPlMarketStatus :
        LET laid == LaidStPlMarketStatus[at]
            read == DecodeStPlMarketStatus(laid.sent)
        IN  /\ EncodeStPlMarketStatus(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Update Local Database In Message laid out: what each field holds, and the bytes the model sends it as *)
LaidUpdateLocalDatabaseInMessage ==
    << [ value |-> [ lastUpdateSecurityTime    |-> Placed(1, 4),
                     lastUpdateParticipantTime |-> Placed(5, 4),
                     lastUpdateInstrumentTime  |-> Placed(9, 4),
                     lastUpdateIndexTime       |-> Placed(13, 4),
                     requestForOpenOrders      |-> Placed(17, 1),
                     cFiller                   |-> Placed(18, 1),
                     stMarketStatus            |-> LaidStMarketStatus[1].value,
                     stExMarketStatus          |-> LaidStExMarketStatus[1].value,
                     stPlMarketStatus          |-> LaidStPlMarketStatus[1].value ],
         sent  |-> Placed(1, 18) \o LaidStMarketStatus[1].sent \o LaidStExMarketStatus[1].sent \o LaidStPlMarketStatus[1].sent ] >>

(* Update Local Database In Message writes every byte where the model places it, and reads it from there *)
LayoutUpdateLocalDatabaseInMessage ==
    \A at \in DOMAIN LaidUpdateLocalDatabaseInMessage :
        LET laid == LaidUpdateLocalDatabaseInMessage[at]
            read == DecodeUpdateLocalDatabaseInMessage(laid.sent)
        IN  /\ EncodeUpdateLocalDatabaseInMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Download Request Message laid out: what each field holds, and the bytes the model sends it as *)
LaidDownloadRequestMessage ==
    << [ value |-> [ sequenceNumber |-> Placed(1, 8) ],
         sent  |-> Placed(1, 8) ] >>

(* Download Request Message writes every byte where the model places it, and reads it from there *)
LayoutDownloadRequestMessage ==
    \A at \in DOMAIN LaidDownloadRequestMessage :
        LET laid == LaidDownloadRequestMessage[at]
            read == DecodeDownloadRequestMessage(laid.sent)
        IN  /\ EncodeDownloadRequestMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Contract Desc laid out: what each field holds, and the bytes the model sends it as *)
LaidContractDesc ==
    << [ value |-> [ instrumentName |-> Placed(1, 6),
                     symbol         |-> Placed(7, 10),
                     expiryDate     |-> Placed(17, 4),
                     strikePrice    |-> Placed(21, 4),
                     optionType     |-> Placed(25, 2),
                     caLevel        |-> Placed(27, 2) ],
         sent  |-> Placed(1, 28) ] >>

(* Contract Desc writes every byte where the model places it, and reads it from there *)
LayoutContractDesc ==
    \A at \in DOMAIN LaidContractDesc :
        LET laid == LaidContractDesc[at]
            read == DecodeContractDesc(laid.sent)
        IN  /\ EncodeContractDesc(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Order Entry Body laid out: what each field holds, and the bytes the model sends it as *)
LaidOrderEntryBody ==
    LET first ==
            [ participantType          |-> Placed(1, 1),
              reserved1                |-> Placed(2, 1),
              competitorPeriod         |-> Placed(3, 2),
              solicitorPeriod          |-> Placed(5, 2),
              modifiedCancelledBy      |-> Placed(7, 1),
              secondReserved1          |-> Placed(8, 1),
              reasonCode               |-> Placed(9, 2),
              reserved4                |-> Placed(11, 4),
              tokenNo                  |-> Placed(15, 4),
              contractDesc             |-> LaidContractDesc[1].value,
              counterPartyBrokerId     |-> Placed(47, 5),
              thirdReserved1           |-> Placed(52, 1),
              reserved2                |-> Placed(53, 2),
              closeoutFlag             |-> Placed(55, 1),
              fourthReserved1          |-> Placed(56, 1),
              orderType                |-> Placed(57, 2),
              orderNumber              |-> Placed(59, 8),
              accountNumber            |-> Placed(67, 10),
              bookType                 |-> Placed(77, 2),
              buySellIndicator         |-> Placed(79, 2),
              disclosedVolume          |-> Placed(81, 4),
              disclosedVolumeRemaining |-> Placed(85, 4),
              totalVolumeRemaining     |-> Placed(89, 4),
              volume                   |-> Placed(93, 4),
              volumeFilledToday        |-> Placed(97, 4),
              price                    |-> Placed(101, 4),
              triggerPrice             |-> Placed(105, 4),
              goodTillDate             |-> Placed(109, 4),
              entryDateTime            |-> Placed(113, 4),
              minimumFillAonVolume     |-> Placed(117, 4),
              lastModified             |-> Placed(121, 4),
              stOrderFlags             |-> Placed(125, 2),
              branchId                 |-> Placed(127, 2),
              traderId                 |-> Placed(129, 4),
              brokerId                 |-> Placed(133, 5),
              cOrdFiller               |-> Placed(138, 24),
              openClose                |-> Placed(162, 1),
              settlor                  |-> Placed(163, 12),
              proClientIndicator       |-> Placed(175, 2),
              settlementPeriod         |-> Placed(177, 2),
              additionalOrderFlags     |-> Placed(179, 1),
              giveupFlag               |-> Placed(180, 1),
              reference                |-> Placed(181, 4),
              nnfField                 |-> Placed(185, 8),
              mktReplay                |-> Placed(193, 8),
              echoBack                 |-> Placed(201, 16),
              lastActivityReference    |-> Placed(217, 8),
              reserved52               |-> Placed(225, 52) ]
    IN
    << [ value |-> first,
         sent  |-> Placed(1, 18) \o LaidContractDesc[1].sent \o Placed(47, 230) ],
       [ value |-> [first EXCEPT !.participantType = Paged(1, 1), !.reserved1 = Paged(2, 1), !.competitorPeriod = Paged(3, 2), !.solicitorPeriod = Paged(5, 2), !.modifiedCancelledBy = Paged(7, 1), !.secondReserved1 = Paged(8, 1), !.reasonCode = Paged(9, 2), !.reserved4 = Paged(11, 4), !.tokenNo = Paged(15, 4), !.counterPartyBrokerId = Paged(47, 5), !.thirdReserved1 = Paged(52, 1), !.reserved2 = Paged(53, 2), !.closeoutFlag = Paged(55, 1), !.fourthReserved1 = Paged(56, 1), !.orderType = Paged(57, 2), !.orderNumber = Paged(59, 8), !.accountNumber = Paged(67, 10), !.bookType = Paged(77, 2), !.buySellIndicator = Paged(79, 2), !.disclosedVolume = Paged(81, 4), !.disclosedVolumeRemaining = Paged(85, 4), !.totalVolumeRemaining = Paged(89, 4), !.volume = Paged(93, 4), !.volumeFilledToday = Paged(97, 4), !.price = Paged(101, 4), !.triggerPrice = Paged(105, 4), !.goodTillDate = Paged(109, 4), !.entryDateTime = Paged(113, 4), !.minimumFillAonVolume = Paged(117, 4), !.lastModified = Paged(121, 4), !.stOrderFlags = Paged(125, 2), !.branchId = Paged(127, 2), !.traderId = Paged(129, 4), !.brokerId = Paged(133, 5), !.cOrdFiller = Paged(138, 24), !.openClose = Paged(162, 1), !.settlor = Paged(163, 12), !.proClientIndicator = Paged(175, 2), !.settlementPeriod = Paged(177, 2), !.additionalOrderFlags = Paged(179, 1), !.giveupFlag = Paged(180, 1), !.reference = Paged(181, 4), !.nnfField = Paged(185, 8), !.mktReplay = Paged(193, 8), !.echoBack = Paged(201, 16), !.lastActivityReference = Paged(217, 8), !.reserved52 = Paged(225, 52)],
         sent  |-> Paged(1, 18) \o LaidContractDesc[1].sent \o Paged(47, 230) ] >>

(* Order Entry Body writes every byte where the model places it, and reads it from there *)
LayoutOrderEntryBody ==
    \A at \in DOMAIN LaidOrderEntryBody :
        LET laid == LaidOrderEntryBody[at]
            read == DecodeOrderEntryBody(laid.sent)
        IN  /\ EncodeOrderEntryBody(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Order Entry Request Message laid out: what each field holds, and the bytes the model sends it as *)
LaidOrderEntryRequestMessage ==
    << [ value |-> [ orderEntryBody |-> LaidOrderEntryBody[1].value ],
         sent  |-> LaidOrderEntryBody[1].sent ] >>

(* Order Entry Request Message writes every byte where the model places it, and reads it from there *)
LayoutOrderEntryRequestMessage ==
    \A at \in DOMAIN LaidOrderEntryRequestMessage :
        LET laid == LaidOrderEntryRequestMessage[at]
            read == DecodeOrderEntryRequestMessage(laid.sent)
        IN  /\ EncodeOrderEntryRequestMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Contract Desc laid out: what each field holds, and the bytes the model sends it as *)
LaidContractDesc2 ==
    << [ value |-> [ instrumentName |-> Placed(1, 6),
                     symbol         |-> Placed(7, 10),
                     expiryDate     |-> Placed(17, 4),
                     strikePrice    |-> Placed(21, 4),
                     optionType     |-> Placed(25, 2),
                     caLevel        |-> Placed(27, 2) ],
         sent  |-> Placed(1, 28) ] >>

(* Contract Desc writes every byte where the model places it, and reads it from there *)
LayoutContractDesc2 ==
    \A at \in DOMAIN LaidContractDesc2 :
        LET laid == LaidContractDesc2[at]
            read == DecodeContractDesc2(laid.sent)
        IN  /\ EncodeContractDesc2(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Order Entry Body laid out: what each field holds, and the bytes the model sends it as *)
LaidOrderEntryBody2 ==
    LET first ==
            [ participantType          |-> Placed(1, 1),
              reserved1                |-> Placed(2, 1),
              competitorPeriod         |-> Placed(3, 2),
              solicitorPeriod          |-> Placed(5, 2),
              modifiedCancelledBy      |-> Placed(7, 1),
              secondReserved1          |-> Placed(8, 1),
              reasonCode               |-> Placed(9, 2),
              reserved4                |-> Placed(11, 4),
              tokenNo                  |-> Placed(15, 4),
              contractDesc             |-> LaidContractDesc2[1].value,
              counterPartyBrokerId     |-> Placed(47, 5),
              thirdReserved1           |-> Placed(52, 1),
              reserved2                |-> Placed(53, 2),
              closeoutFlag             |-> Placed(55, 1),
              fourthReserved1          |-> Placed(56, 1),
              orderType                |-> Placed(57, 2),
              orderNumber              |-> Placed(59, 8),
              accountNumber            |-> Placed(67, 10),
              bookType                 |-> Placed(77, 2),
              buySellIndicator         |-> Placed(79, 2),
              disclosedVolume          |-> Placed(81, 4),
              disclosedVolumeRemaining |-> Placed(85, 4),
              totalVolumeRemaining     |-> Placed(89, 4),
              volume                   |-> Placed(93, 4),
              volumeFilledToday        |-> Placed(97, 4),
              price                    |-> Placed(101, 4),
              triggerPrice             |-> Placed(105, 4),
              goodTillDate             |-> Placed(109, 4),
              entryDateTime            |-> Placed(113, 4),
              minimumFillAonVolume     |-> Placed(117, 4),
              lastModified             |-> Placed(121, 4),
              stOrderFlags             |-> Placed(125, 2),
              branchId                 |-> Placed(127, 2),
              traderId                 |-> Placed(129, 4),
              brokerId                 |-> Placed(133, 5),
              cOrdFiller               |-> Placed(138, 24),
              openClose                |-> Placed(162, 1),
              settlor                  |-> Placed(163, 12),
              proClientIndicator       |-> Placed(175, 2),
              settlementPeriod         |-> Placed(177, 2),
              additionalOrderFlags     |-> Placed(179, 1),
              giveupFlag               |-> Placed(180, 1),
              reference                |-> Placed(181, 4),
              nnfField                 |-> Placed(185, 8),
              mktReplay                |-> Placed(193, 8),
              echoBack                 |-> Placed(201, 16),
              lastActivityReference    |-> Placed(217, 8),
              reserved52               |-> Placed(225, 52) ]
    IN
    << [ value |-> first,
         sent  |-> Placed(1, 18) \o LaidContractDesc2[1].sent \o Placed(47, 230) ],
       [ value |-> [first EXCEPT !.participantType = Paged(1, 1), !.reserved1 = Paged(2, 1), !.competitorPeriod = Paged(3, 2), !.solicitorPeriod = Paged(5, 2), !.modifiedCancelledBy = Paged(7, 1), !.secondReserved1 = Paged(8, 1), !.reasonCode = Paged(9, 2), !.reserved4 = Paged(11, 4), !.tokenNo = Paged(15, 4), !.counterPartyBrokerId = Paged(47, 5), !.thirdReserved1 = Paged(52, 1), !.reserved2 = Paged(53, 2), !.closeoutFlag = Paged(55, 1), !.fourthReserved1 = Paged(56, 1), !.orderType = Paged(57, 2), !.orderNumber = Paged(59, 8), !.accountNumber = Paged(67, 10), !.bookType = Paged(77, 2), !.buySellIndicator = Paged(79, 2), !.disclosedVolume = Paged(81, 4), !.disclosedVolumeRemaining = Paged(85, 4), !.totalVolumeRemaining = Paged(89, 4), !.volume = Paged(93, 4), !.volumeFilledToday = Paged(97, 4), !.price = Paged(101, 4), !.triggerPrice = Paged(105, 4), !.goodTillDate = Paged(109, 4), !.entryDateTime = Paged(113, 4), !.minimumFillAonVolume = Paged(117, 4), !.lastModified = Paged(121, 4), !.stOrderFlags = Paged(125, 2), !.branchId = Paged(127, 2), !.traderId = Paged(129, 4), !.brokerId = Paged(133, 5), !.cOrdFiller = Paged(138, 24), !.openClose = Paged(162, 1), !.settlor = Paged(163, 12), !.proClientIndicator = Paged(175, 2), !.settlementPeriod = Paged(177, 2), !.additionalOrderFlags = Paged(179, 1), !.giveupFlag = Paged(180, 1), !.reference = Paged(181, 4), !.nnfField = Paged(185, 8), !.mktReplay = Paged(193, 8), !.echoBack = Paged(201, 16), !.lastActivityReference = Paged(217, 8), !.reserved52 = Paged(225, 52)],
         sent  |-> Paged(1, 18) \o LaidContractDesc2[1].sent \o Paged(47, 230) ] >>

(* Order Entry Body writes every byte where the model places it, and reads it from there *)
LayoutOrderEntryBody2 ==
    \A at \in DOMAIN LaidOrderEntryBody2 :
        LET laid == LaidOrderEntryBody2[at]
            read == DecodeOrderEntryBody2(laid.sent)
        IN  /\ EncodeOrderEntryBody2(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Order Modification Request Message laid out: what each field holds, and the bytes the model sends it as *)
LaidOrderModificationRequestMessage ==
    << [ value |-> [ orderEntryBody |-> LaidOrderEntryBody2[1].value ],
         sent  |-> LaidOrderEntryBody2[1].sent ] >>

(* Order Modification Request Message writes every byte where the model places it, and reads it from there *)
LayoutOrderModificationRequestMessage ==
    \A at \in DOMAIN LaidOrderModificationRequestMessage :
        LET laid == LaidOrderModificationRequestMessage[at]
            read == DecodeOrderModificationRequestMessage(laid.sent)
        IN  /\ EncodeOrderModificationRequestMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Contract Desc laid out: what each field holds, and the bytes the model sends it as *)
LaidContractDesc3 ==
    << [ value |-> [ instrumentName |-> Placed(1, 6),
                     symbol         |-> Placed(7, 10),
                     expiryDate     |-> Placed(17, 4),
                     strikePrice    |-> Placed(21, 4),
                     optionType     |-> Placed(25, 2),
                     caLevel        |-> Placed(27, 2) ],
         sent  |-> Placed(1, 28) ] >>

(* Contract Desc writes every byte where the model places it, and reads it from there *)
LayoutContractDesc3 ==
    \A at \in DOMAIN LaidContractDesc3 :
        LET laid == LaidContractDesc3[at]
            read == DecodeContractDesc3(laid.sent)
        IN  /\ EncodeContractDesc3(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Order Entry Body laid out: what each field holds, and the bytes the model sends it as *)
LaidOrderEntryBody3 ==
    LET first ==
            [ participantType          |-> Placed(1, 1),
              reserved1                |-> Placed(2, 1),
              competitorPeriod         |-> Placed(3, 2),
              solicitorPeriod          |-> Placed(5, 2),
              modifiedCancelledBy      |-> Placed(7, 1),
              secondReserved1          |-> Placed(8, 1),
              reasonCode               |-> Placed(9, 2),
              reserved4                |-> Placed(11, 4),
              tokenNo                  |-> Placed(15, 4),
              contractDesc             |-> LaidContractDesc3[1].value,
              counterPartyBrokerId     |-> Placed(47, 5),
              thirdReserved1           |-> Placed(52, 1),
              reserved2                |-> Placed(53, 2),
              closeoutFlag             |-> Placed(55, 1),
              fourthReserved1          |-> Placed(56, 1),
              orderType                |-> Placed(57, 2),
              orderNumber              |-> Placed(59, 8),
              accountNumber            |-> Placed(67, 10),
              bookType                 |-> Placed(77, 2),
              buySellIndicator         |-> Placed(79, 2),
              disclosedVolume          |-> Placed(81, 4),
              disclosedVolumeRemaining |-> Placed(85, 4),
              totalVolumeRemaining     |-> Placed(89, 4),
              volume                   |-> Placed(93, 4),
              volumeFilledToday        |-> Placed(97, 4),
              price                    |-> Placed(101, 4),
              triggerPrice             |-> Placed(105, 4),
              goodTillDate             |-> Placed(109, 4),
              entryDateTime            |-> Placed(113, 4),
              minimumFillAonVolume     |-> Placed(117, 4),
              lastModified             |-> Placed(121, 4),
              stOrderFlags             |-> Placed(125, 2),
              branchId                 |-> Placed(127, 2),
              traderId                 |-> Placed(129, 4),
              brokerId                 |-> Placed(133, 5),
              cOrdFiller               |-> Placed(138, 24),
              openClose                |-> Placed(162, 1),
              settlor                  |-> Placed(163, 12),
              proClientIndicator       |-> Placed(175, 2),
              settlementPeriod         |-> Placed(177, 2),
              additionalOrderFlags     |-> Placed(179, 1),
              giveupFlag               |-> Placed(180, 1),
              reference                |-> Placed(181, 4),
              nnfField                 |-> Placed(185, 8),
              mktReplay                |-> Placed(193, 8),
              echoBack                 |-> Placed(201, 16),
              lastActivityReference    |-> Placed(217, 8),
              reserved52               |-> Placed(225, 52) ]
    IN
    << [ value |-> first,
         sent  |-> Placed(1, 18) \o LaidContractDesc3[1].sent \o Placed(47, 230) ],
       [ value |-> [first EXCEPT !.participantType = Paged(1, 1), !.reserved1 = Paged(2, 1), !.competitorPeriod = Paged(3, 2), !.solicitorPeriod = Paged(5, 2), !.modifiedCancelledBy = Paged(7, 1), !.secondReserved1 = Paged(8, 1), !.reasonCode = Paged(9, 2), !.reserved4 = Paged(11, 4), !.tokenNo = Paged(15, 4), !.counterPartyBrokerId = Paged(47, 5), !.thirdReserved1 = Paged(52, 1), !.reserved2 = Paged(53, 2), !.closeoutFlag = Paged(55, 1), !.fourthReserved1 = Paged(56, 1), !.orderType = Paged(57, 2), !.orderNumber = Paged(59, 8), !.accountNumber = Paged(67, 10), !.bookType = Paged(77, 2), !.buySellIndicator = Paged(79, 2), !.disclosedVolume = Paged(81, 4), !.disclosedVolumeRemaining = Paged(85, 4), !.totalVolumeRemaining = Paged(89, 4), !.volume = Paged(93, 4), !.volumeFilledToday = Paged(97, 4), !.price = Paged(101, 4), !.triggerPrice = Paged(105, 4), !.goodTillDate = Paged(109, 4), !.entryDateTime = Paged(113, 4), !.minimumFillAonVolume = Paged(117, 4), !.lastModified = Paged(121, 4), !.stOrderFlags = Paged(125, 2), !.branchId = Paged(127, 2), !.traderId = Paged(129, 4), !.brokerId = Paged(133, 5), !.cOrdFiller = Paged(138, 24), !.openClose = Paged(162, 1), !.settlor = Paged(163, 12), !.proClientIndicator = Paged(175, 2), !.settlementPeriod = Paged(177, 2), !.additionalOrderFlags = Paged(179, 1), !.giveupFlag = Paged(180, 1), !.reference = Paged(181, 4), !.nnfField = Paged(185, 8), !.mktReplay = Paged(193, 8), !.echoBack = Paged(201, 16), !.lastActivityReference = Paged(217, 8), !.reserved52 = Paged(225, 52)],
         sent  |-> Paged(1, 18) \o LaidContractDesc3[1].sent \o Paged(47, 230) ] >>

(* Order Entry Body writes every byte where the model places it, and reads it from there *)
LayoutOrderEntryBody3 ==
    \A at \in DOMAIN LaidOrderEntryBody3 :
        LET laid == LaidOrderEntryBody3[at]
            read == DecodeOrderEntryBody3(laid.sent)
        IN  /\ EncodeOrderEntryBody3(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Order Cancellation Request Message laid out: what each field holds, and the bytes the model sends it as *)
LaidOrderCancellationRequestMessage ==
    << [ value |-> [ orderEntryBody |-> LaidOrderEntryBody3[1].value ],
         sent  |-> LaidOrderEntryBody3[1].sent ] >>

(* Order Cancellation Request Message writes every byte where the model places it, and reads it from there *)
LayoutOrderCancellationRequestMessage ==
    \A at \in DOMAIN LaidOrderCancellationRequestMessage :
        LET laid == LaidOrderCancellationRequestMessage[at]
            read == DecodeOrderCancellationRequestMessage(laid.sent)
        IN  /\ EncodeOrderCancellationRequestMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Contract Desc laid out: what each field holds, and the bytes the model sends it as *)
LaidContractDesc4 ==
    << [ value |-> [ instrumentName |-> Placed(1, 6),
                     symbol         |-> Placed(7, 10),
                     expiryDate     |-> Placed(17, 4),
                     strikePrice    |-> Placed(21, 4),
                     optionType     |-> Placed(25, 2),
                     caLevel        |-> Placed(27, 2) ],
         sent  |-> Placed(1, 28) ] >>

(* Contract Desc writes every byte where the model places it, and reads it from there *)
LayoutContractDesc4 ==
    \A at \in DOMAIN LaidContractDesc4 :
        LET laid == LaidContractDesc4[at]
            read == DecodeContractDesc4(laid.sent)
        IN  /\ EncodeContractDesc4(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Order Entry Body laid out: what each field holds, and the bytes the model sends it as *)
LaidOrderEntryBody4 ==
    LET first ==
            [ participantType          |-> Placed(1, 1),
              reserved1                |-> Placed(2, 1),
              competitorPeriod         |-> Placed(3, 2),
              solicitorPeriod          |-> Placed(5, 2),
              modifiedCancelledBy      |-> Placed(7, 1),
              secondReserved1          |-> Placed(8, 1),
              reasonCode               |-> Placed(9, 2),
              reserved4                |-> Placed(11, 4),
              tokenNo                  |-> Placed(15, 4),
              contractDesc             |-> LaidContractDesc4[1].value,
              counterPartyBrokerId     |-> Placed(47, 5),
              thirdReserved1           |-> Placed(52, 1),
              reserved2                |-> Placed(53, 2),
              closeoutFlag             |-> Placed(55, 1),
              fourthReserved1          |-> Placed(56, 1),
              orderType                |-> Placed(57, 2),
              orderNumber              |-> Placed(59, 8),
              accountNumber            |-> Placed(67, 10),
              bookType                 |-> Placed(77, 2),
              buySellIndicator         |-> Placed(79, 2),
              disclosedVolume          |-> Placed(81, 4),
              disclosedVolumeRemaining |-> Placed(85, 4),
              totalVolumeRemaining     |-> Placed(89, 4),
              volume                   |-> Placed(93, 4),
              volumeFilledToday        |-> Placed(97, 4),
              price                    |-> Placed(101, 4),
              triggerPrice             |-> Placed(105, 4),
              goodTillDate             |-> Placed(109, 4),
              entryDateTime            |-> Placed(113, 4),
              minimumFillAonVolume     |-> Placed(117, 4),
              lastModified             |-> Placed(121, 4),
              stOrderFlags             |-> Placed(125, 2),
              branchId                 |-> Placed(127, 2),
              traderId                 |-> Placed(129, 4),
              brokerId                 |-> Placed(133, 5),
              cOrdFiller               |-> Placed(138, 24),
              openClose                |-> Placed(162, 1),
              settlor                  |-> Placed(163, 12),
              proClientIndicator       |-> Placed(175, 2),
              settlementPeriod         |-> Placed(177, 2),
              additionalOrderFlags     |-> Placed(179, 1),
              giveupFlag               |-> Placed(180, 1),
              reference                |-> Placed(181, 4),
              nnfField                 |-> Placed(185, 8),
              mktReplay                |-> Placed(193, 8),
              echoBack                 |-> Placed(201, 16),
              lastActivityReference    |-> Placed(217, 8),
              reserved52               |-> Placed(225, 52) ]
    IN
    << [ value |-> first,
         sent  |-> Placed(1, 18) \o LaidContractDesc4[1].sent \o Placed(47, 230) ],
       [ value |-> [first EXCEPT !.participantType = Paged(1, 1), !.reserved1 = Paged(2, 1), !.competitorPeriod = Paged(3, 2), !.solicitorPeriod = Paged(5, 2), !.modifiedCancelledBy = Paged(7, 1), !.secondReserved1 = Paged(8, 1), !.reasonCode = Paged(9, 2), !.reserved4 = Paged(11, 4), !.tokenNo = Paged(15, 4), !.counterPartyBrokerId = Paged(47, 5), !.thirdReserved1 = Paged(52, 1), !.reserved2 = Paged(53, 2), !.closeoutFlag = Paged(55, 1), !.fourthReserved1 = Paged(56, 1), !.orderType = Paged(57, 2), !.orderNumber = Paged(59, 8), !.accountNumber = Paged(67, 10), !.bookType = Paged(77, 2), !.buySellIndicator = Paged(79, 2), !.disclosedVolume = Paged(81, 4), !.disclosedVolumeRemaining = Paged(85, 4), !.totalVolumeRemaining = Paged(89, 4), !.volume = Paged(93, 4), !.volumeFilledToday = Paged(97, 4), !.price = Paged(101, 4), !.triggerPrice = Paged(105, 4), !.goodTillDate = Paged(109, 4), !.entryDateTime = Paged(113, 4), !.minimumFillAonVolume = Paged(117, 4), !.lastModified = Paged(121, 4), !.stOrderFlags = Paged(125, 2), !.branchId = Paged(127, 2), !.traderId = Paged(129, 4), !.brokerId = Paged(133, 5), !.cOrdFiller = Paged(138, 24), !.openClose = Paged(162, 1), !.settlor = Paged(163, 12), !.proClientIndicator = Paged(175, 2), !.settlementPeriod = Paged(177, 2), !.additionalOrderFlags = Paged(179, 1), !.giveupFlag = Paged(180, 1), !.reference = Paged(181, 4), !.nnfField = Paged(185, 8), !.mktReplay = Paged(193, 8), !.echoBack = Paged(201, 16), !.lastActivityReference = Paged(217, 8), !.reserved52 = Paged(225, 52)],
         sent  |-> Paged(1, 18) \o LaidContractDesc4[1].sent \o Paged(47, 230) ] >>

(* Order Entry Body writes every byte where the model places it, and reads it from there *)
LayoutOrderEntryBody4 ==
    \A at \in DOMAIN LaidOrderEntryBody4 :
        LET laid == LaidOrderEntryBody4[at]
            read == DecodeOrderEntryBody4(laid.sent)
        IN  /\ EncodeOrderEntryBody4(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Kill Switch Request Message laid out: what each field holds, and the bytes the model sends it as *)
LaidKillSwitchRequestMessage ==
    << [ value |-> [ orderEntryBody |-> LaidOrderEntryBody4[1].value ],
         sent  |-> LaidOrderEntryBody4[1].sent ] >>

(* Kill Switch Request Message writes every byte where the model places it, and reads it from there *)
LayoutKillSwitchRequestMessage ==
    \A at \in DOMAIN LaidKillSwitchRequestMessage :
        LET laid == LaidKillSwitchRequestMessage[at]
            read == DecodeKillSwitchRequestMessage(laid.sent)
        IN  /\ EncodeKillSwitchRequestMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Price Modification Message laid out: what each field holds, and the bytes the model sends it as *)
LaidPriceModificationMessage ==
    << [ value |-> [ tokenNo               |-> Placed(1, 4),
                     traderId              |-> Placed(5, 4),
                     orderNumber           |-> Placed(9, 8),
                     buySell               |-> Placed(17, 2),
                     price                 |-> Placed(19, 4),
                     volume                |-> Placed(23, 4),
                     lastModified          |-> Placed(27, 4),
                     reference             |-> Placed(31, 4),
                     lastActivityReference |-> Placed(35, 8),
                     reserved24            |-> Placed(43, 24) ],
         sent  |-> Placed(1, 66) ] >>

(* Price Modification Message writes every byte where the model places it, and reads it from there *)
LayoutPriceModificationMessage ==
    \A at \in DOMAIN LaidPriceModificationMessage :
        LET laid == LaidPriceModificationMessage[at]
            read == DecodePriceModificationMessage(laid.sent)
        IN  /\ EncodePriceModificationMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Contract Desc laid out: what each field holds, and the bytes the model sends it as *)
LaidContractDesc5 ==
    << [ value |-> [ instrumentName |-> Placed(1, 6),
                     symbol         |-> Placed(7, 10),
                     expiryDate     |-> Placed(17, 4),
                     strikePrice    |-> Placed(21, 4),
                     optionType     |-> Placed(25, 2),
                     caLevel        |-> Placed(27, 2) ],
         sent  |-> Placed(1, 28) ] >>

(* Contract Desc writes every byte where the model places it, and reads it from there *)
LayoutContractDesc5 ==
    \A at \in DOMAIN LaidContractDesc5 :
        LET laid == LaidContractDesc5[at]
            read == DecodeContractDesc5(laid.sent)
        IN  /\ EncodeContractDesc5(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Trade Inquiry Body laid out: what each field holds, and the bytes the model sends it as *)
LaidTradeInquiryBody ==
    << [ value |-> [ tokenNo           |-> Placed(1, 4),
                     contractDesc      |-> LaidContractDesc5[1].value,
                     fillNumber        |-> Placed(33, 4),
                     fillQuantity      |-> Placed(37, 4),
                     fillPrice         |-> Placed(41, 4),
                     mktType           |-> Placed(45, 1),
                     buyOpenClose      |-> Placed(46, 1),
                     newVolume         |-> Placed(47, 4),
                     buyBrokerId       |-> Placed(51, 5),
                     sellBrokerId      |-> Placed(56, 5),
                     traderId          |-> Placed(61, 4),
                     requestedBy       |-> Placed(65, 1),
                     sellOpenClose     |-> Placed(66, 1),
                     buyAccountNumber  |-> Placed(67, 10),
                     sellAccountNumber |-> Placed(77, 10),
                     buyParticipant    |-> Placed(87, 12),
                     sellParticipant   |-> Placed(99, 12),
                     reserved2         |-> Placed(111, 2),
                     buyGiveupFlag     |-> Placed(113, 1),
                     sellGiveupFlag    |-> Placed(114, 1),
                     reserved80        |-> Placed(115, 80) ],
         sent  |-> Placed(1, 4) \o LaidContractDesc5[1].sent \o Placed(33, 162) ] >>

(* Trade Inquiry Body writes every byte where the model places it, and reads it from there *)
LayoutTradeInquiryBody ==
    \A at \in DOMAIN LaidTradeInquiryBody :
        LET laid == LaidTradeInquiryBody[at]
            read == DecodeTradeInquiryBody(laid.sent)
        IN  /\ EncodeTradeInquiryBody(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Trade Inquiry Message laid out: what each field holds, and the bytes the model sends it as *)
LaidTradeInquiryMessage ==
    << [ value |-> [ tradeInquiryBody |-> LaidTradeInquiryBody[1].value ],
         sent  |-> LaidTradeInquiryBody[1].sent ] >>

(* Trade Inquiry Message writes every byte where the model places it, and reads it from there *)
LayoutTradeInquiryMessage ==
    \A at \in DOMAIN LaidTradeInquiryMessage :
        LET laid == LaidTradeInquiryMessage[at]
            read == DecodeTradeInquiryMessage(laid.sent)
        IN  /\ EncodeTradeInquiryMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Contract Desc laid out: what each field holds, and the bytes the model sends it as *)
LaidContractDesc6 ==
    << [ value |-> [ instrumentName |-> Placed(1, 6),
                     symbol         |-> Placed(7, 10),
                     expiryDate     |-> Placed(17, 4),
                     strikePrice    |-> Placed(21, 4),
                     optionType     |-> Placed(25, 2),
                     caLevel        |-> Placed(27, 2) ],
         sent  |-> Placed(1, 28) ] >>

(* Contract Desc writes every byte where the model places it, and reads it from there *)
LayoutContractDesc6 ==
    \A at \in DOMAIN LaidContractDesc6 :
        LET laid == LaidContractDesc6[at]
            read == DecodeContractDesc6(laid.sent)
        IN  /\ EncodeContractDesc6(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Contract Desc laid out: what each field holds, and the bytes the model sends it as *)
LaidContractDesc7 ==
    << [ value |-> [ instrumentName |-> Placed(1, 6),
                     symbol         |-> Placed(7, 10),
                     expiryDate     |-> Placed(17, 4),
                     strikePrice    |-> Placed(21, 4),
                     optionType     |-> Placed(25, 2),
                     caLevel        |-> Placed(27, 2) ],
         sent  |-> Placed(1, 28) ] >>

(* Contract Desc writes every byte where the model places it, and reads it from there *)
LayoutContractDesc7 ==
    \A at \in DOMAIN LaidContractDesc7 :
        LET laid == LaidContractDesc7[at]
            read == DecodeContractDesc7(laid.sent)
        IN  /\ EncodeContractDesc7(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Ms Spd Leg Info laid out: what each field holds, and the bytes the model sends it as *)
LaidMsSpdLegInfo ==
    << [ value |-> [ token2                 |-> Placed(1, 4),
                     contractDesc           |-> LaidContractDesc7[1].value,
                     opBrokerId2            |-> Placed(33, 5),
                     fillerx2               |-> Placed(38, 1),
                     orderType2             |-> Placed(39, 2),
                     buySell2               |-> Placed(41, 2),
                     disclosedVol2          |-> Placed(43, 4),
                     disclosedVolRemaining2 |-> Placed(47, 4),
                     totalVolRemaining2     |-> Placed(51, 4),
                     volume2                |-> Placed(55, 4),
                     volumeFilledToday2     |-> Placed(59, 4),
                     price2                 |-> Placed(63, 4),
                     triggerPrice2          |-> Placed(67, 4),
                     minFillAon2            |-> Placed(71, 4),
                     stOrderFlags           |-> Placed(75, 2),
                     openClose2             |-> Placed(77, 1),
                     additionalOrderFlags   |-> Placed(78, 1),
                     giveupFlag2            |-> Placed(79, 1),
                     fillerY                |-> Placed(80, 1) ],
         sent  |-> Placed(1, 4) \o LaidContractDesc7[1].sent \o Placed(33, 48) ] >>

(* Ms Spd Leg Info writes every byte where the model places it, and reads it from there *)
LayoutMsSpdLegInfo ==
    \A at \in DOMAIN LaidMsSpdLegInfo :
        LET laid == LaidMsSpdLegInfo[at]
            read == DecodeMsSpdLegInfo(laid.sent)
        IN  /\ EncodeMsSpdLegInfo(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Spread Order Body laid out: what each field holds, and the bytes the model sends it as *)
LaidSpreadOrderBody ==
    LET first ==
            [ participantType1       |-> Placed(1, 1),
              filler1                |-> Placed(2, 1),
              competitorPeriod1      |-> Placed(3, 2),
              solicitorPeriod1       |-> Placed(5, 2),
              modCxlBy1              |-> Placed(7, 1),
              filler9                |-> Placed(8, 1),
              reasonCode1            |-> Placed(9, 2),
              startAlpha1            |-> Placed(11, 2),
              endAlpha1              |-> Placed(13, 2),
              token1                 |-> Placed(15, 4),
              contractDesc           |-> LaidContractDesc6[1].value,
              opBrokerId1            |-> Placed(47, 5),
              fillerx1               |-> Placed(52, 1),
              fillerOptions1         |-> Placed(53, 3),
              fillery1               |-> Placed(56, 1),
              orderType1             |-> Placed(57, 2),
              orderNumber1           |-> Placed(59, 8),
              accountNumber1         |-> Placed(67, 10),
              bookType1              |-> Placed(77, 2),
              buySell1               |-> Placed(79, 2),
              disclosedVol1          |-> Placed(81, 4),
              disclosedVolRemaining1 |-> Placed(85, 4),
              totalVolRemaining1     |-> Placed(89, 4),
              volume1                |-> Placed(93, 4),
              volumeFilledToday1     |-> Placed(97, 4),
              price1                 |-> Placed(101, 4),
              triggerPrice1          |-> Placed(105, 4),
              goodTillDate1          |-> Placed(109, 4),
              entryDateTime1         |-> Placed(113, 4),
              minFillAon1            |-> Placed(117, 4),
              lastModified1          |-> Placed(121, 4),
              stOrderFlags           |-> Placed(125, 2),
              branchId1              |-> Placed(127, 2),
              traderId1              |-> Placed(129, 4),
              brokerId1              |-> Placed(133, 5),
              cOrdFiller             |-> Placed(138, 24),
              openClose1             |-> Placed(162, 1),
              settlor1               |-> Placed(163, 12),
              proClient1             |-> Placed(175, 2),
              settlementPeriod1      |-> Placed(177, 2),
              additionalOrderFlags   |-> Placed(179, 1),
              giveupFlag1            |-> Placed(180, 1),
              filler116              |-> Placed(181, 2),
              filler17               |-> Placed(183, 1),
              filler18               |-> Placed(184, 1),
              nnfField               |-> Placed(185, 8),
              mktReplay              |-> Placed(193, 8),
              echoBack               |-> Placed(201, 16),
              lastActivityReference  |-> Placed(217, 8),
              reserved52             |-> Placed(225, 52),
              priceDiff              |-> Placed(277, 4),
              msSpdLegInfo           |-> <<LaidMsSpdLegInfo[1].value, LaidMsSpdLegInfo[1].value>> ]
    IN
    << [ value |-> first,
         sent  |-> Placed(1, 18) \o LaidContractDesc6[1].sent \o Placed(47, 234) \o LaidMsSpdLegInfo[1].sent \o LaidMsSpdLegInfo[1].sent ],
       [ value |-> [first EXCEPT !.participantType1 = Paged(1, 1), !.filler1 = Paged(2, 1), !.competitorPeriod1 = Paged(3, 2), !.solicitorPeriod1 = Paged(5, 2), !.modCxlBy1 = Paged(7, 1), !.filler9 = Paged(8, 1), !.reasonCode1 = Paged(9, 2), !.startAlpha1 = Paged(11, 2), !.endAlpha1 = Paged(13, 2), !.token1 = Paged(15, 4), !.opBrokerId1 = Paged(47, 5), !.fillerx1 = Paged(52, 1), !.fillerOptions1 = Paged(53, 3), !.fillery1 = Paged(56, 1), !.orderType1 = Paged(57, 2), !.orderNumber1 = Paged(59, 8), !.accountNumber1 = Paged(67, 10), !.bookType1 = Paged(77, 2), !.buySell1 = Paged(79, 2), !.disclosedVol1 = Paged(81, 4), !.disclosedVolRemaining1 = Paged(85, 4), !.totalVolRemaining1 = Paged(89, 4), !.volume1 = Paged(93, 4), !.volumeFilledToday1 = Paged(97, 4), !.price1 = Paged(101, 4), !.triggerPrice1 = Paged(105, 4), !.goodTillDate1 = Paged(109, 4), !.entryDateTime1 = Paged(113, 4), !.minFillAon1 = Paged(117, 4), !.lastModified1 = Paged(121, 4), !.stOrderFlags = Paged(125, 2), !.branchId1 = Paged(127, 2), !.traderId1 = Paged(129, 4), !.brokerId1 = Paged(133, 5), !.cOrdFiller = Paged(138, 24), !.openClose1 = Paged(162, 1), !.settlor1 = Paged(163, 12), !.proClient1 = Paged(175, 2), !.settlementPeriod1 = Paged(177, 2), !.additionalOrderFlags = Paged(179, 1), !.giveupFlag1 = Paged(180, 1), !.filler116 = Paged(181, 2), !.filler17 = Paged(183, 1), !.filler18 = Paged(184, 1), !.nnfField = Paged(185, 8), !.mktReplay = Paged(193, 8), !.echoBack = Paged(201, 16), !.lastActivityReference = Paged(217, 8), !.reserved52 = Paged(225, 52), !.priceDiff = Paged(277, 4)],
         sent  |-> Paged(1, 18) \o LaidContractDesc6[1].sent \o Paged(47, 234) \o LaidMsSpdLegInfo[1].sent \o LaidMsSpdLegInfo[1].sent ] >>

(* Spread Order Body writes every byte where the model places it, and reads it from there *)
LayoutSpreadOrderBody ==
    \A at \in DOMAIN LaidSpreadOrderBody :
        LET laid == LaidSpreadOrderBody[at]
            read == DecodeSpreadOrderBody(laid.sent)
        IN  /\ EncodeSpreadOrderBody(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Spread Order Entry Request Message laid out: what each field holds, and the bytes the model sends it as *)
LaidSpreadOrderEntryRequestMessage ==
    << [ value |-> [ spreadOrderBody |-> LaidSpreadOrderBody[1].value ],
         sent  |-> LaidSpreadOrderBody[1].sent ] >>

(* Spread Order Entry Request Message writes every byte where the model places it, and reads it from there *)
LayoutSpreadOrderEntryRequestMessage ==
    \A at \in DOMAIN LaidSpreadOrderEntryRequestMessage :
        LET laid == LaidSpreadOrderEntryRequestMessage[at]
            read == DecodeSpreadOrderEntryRequestMessage(laid.sent)
        IN  /\ EncodeSpreadOrderEntryRequestMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Mba Inquiry Definition laid out: what each field holds, and the bytes the model sends it as *)
LaidMbaInquiryDefinition ==
    << [ value |-> [ cumulativeQuantity |-> Placed(1, 4),
                     totalValue         |-> Placed(5, 8),
                     wap                |-> Placed(13, 4) ],
         sent  |-> Placed(1, 16) ] >>

(* Mba Inquiry Definition writes every byte where the model places it, and reads it from there *)
LayoutMbaInquiryDefinition ==
    \A at \in DOMAIN LaidMbaInquiryDefinition :
        LET laid == LaidMbaInquiryDefinition[at]
            read == DecodeMbaInquiryDefinition(laid.sent)
        IN  /\ EncodeMbaInquiryDefinition(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Mba Inquiry Request Message laid out: what each field holds, and the bytes the model sends it as *)
LaidMbaInquiryRequestMessage ==
    << [ value |-> [ token                |-> Placed(1, 4),
                     book                 |-> Placed(5, 2),
                     buySell              |-> Placed(7, 2),
                     mbaInquiryDefinition |-> LaidMbaInquiryDefinition[1].value ],
         sent  |-> Placed(1, 8) \o LaidMbaInquiryDefinition[1].sent ] >>

(* Mba Inquiry Request Message writes every byte where the model places it, and reads it from there *)
LayoutMbaInquiryRequestMessage ==
    \A at \in DOMAIN LaidMbaInquiryRequestMessage :
        LET laid == LaidMbaInquiryRequestMessage[at]
            read == DecodeMbaInquiryRequestMessage(laid.sent)
        IN  /\ EncodeMbaInquiryRequestMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Gateway Router Request Message laid out: what each field holds, and the bytes the model sends it as *)
LaidGatewayRouterRequestMessage ==
    << [ value |-> [ boxId    |-> Placed(1, 2),
                     brokerId |-> Placed(3, 5),
                     filler   |-> Placed(8, 1) ],
         sent  |-> Placed(1, 8) ] >>

(* Gateway Router Request Message writes every byte where the model places it, and reads it from there *)
LayoutGatewayRouterRequestMessage ==
    \A at \in DOMAIN LaidGatewayRouterRequestMessage :
        LET laid == LaidGatewayRouterRequestMessage[at]
            read == DecodeGatewayRouterRequestMessage(laid.sent)
        IN  /\ EncodeGatewayRouterRequestMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Secure Box Registration Request In Message laid out: what each field holds, and the bytes the model sends it as *)
LaidSecureBoxRegistrationRequestInMessage ==
    << [ value |-> [ boxId |-> Placed(1, 2) ],
         sent  |-> Placed(1, 2) ] >>

(* Secure Box Registration Request In Message writes every byte where the model places it, and reads it from there *)
LayoutSecureBoxRegistrationRequestInMessage ==
    \A at \in DOMAIN LaidSecureBoxRegistrationRequestInMessage :
        LET laid == LaidSecureBoxRegistrationRequestInMessage[at]
            read == DecodeSecureBoxRegistrationRequestInMessage(laid.sent)
        IN  /\ EncodeSecureBoxRegistrationRequestInMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Box Sign On Request In Message laid out: what each field holds, and the bytes the model sends it as *)
LaidBoxSignOnRequestInMessage ==
    << [ value |-> [ boxId      |-> Placed(1, 2),
                     brokerId   |-> Placed(3, 5),
                     reserved5  |-> Placed(8, 5),
                     sessionKey |-> Placed(13, 8) ],
         sent  |-> Placed(1, 20) ] >>

(* Box Sign On Request In Message writes every byte where the model places it, and reads it from there *)
LayoutBoxSignOnRequestInMessage ==
    \A at \in DOMAIN LaidBoxSignOnRequestInMessage :
        LET laid == LaidBoxSignOnRequestInMessage[at]
            read == DecodeBoxSignOnRequestInMessage(laid.sent)
        IN  /\ EncodeBoxSignOnRequestInMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Branch Limits laid out: what each field holds, and the bytes the model sends it as *)
LaidBranchLimits ==
    << [ value |-> [ branchBuyValueLimit  |-> Placed(1, 8),
                     branchSellValueLimit |-> Placed(9, 8),
                     reserved16           |-> Placed(17, 16) ],
         sent  |-> Placed(1, 32) ] >>

(* Branch Limits writes every byte where the model places it, and reads it from there *)
LayoutBranchLimits ==
    \A at \in DOMAIN LaidBranchLimits :
        LET laid == LaidBranchLimits[at]
            read == DecodeBranchLimits(laid.sent)
        IN  /\ EncodeBranchLimits(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Branch Order Value Limit Body laid out: what each field holds, and the bytes the model sends it as *)
LaidBranchOrderValueLimitBody ==
    << [ value |-> [ brokerId     |-> Placed(1, 5),
                     reserved25   |-> Placed(6, 25),
                     branchId     |-> Placed(31, 2),
                     branchLimits |-> <<LaidBranchLimits[1].value, LaidBranchLimits[1].value>> ],
         sent  |-> Placed(1, 32) \o LaidBranchLimits[1].sent \o LaidBranchLimits[1].sent ] >>

(* Branch Order Value Limit Body writes every byte where the model places it, and reads it from there *)
LayoutBranchOrderValueLimitBody ==
    \A at \in DOMAIN LaidBranchOrderValueLimitBody :
        LET laid == LaidBranchOrderValueLimitBody[at]
            read == DecodeBranchOrderValueLimitBody(laid.sent)
        IN  /\ EncodeBranchOrderValueLimitBody(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Branch Order Value Limit Update Request Message laid out: what each field holds, and the bytes the model sends it as *)
LaidBranchOrderValueLimitUpdateRequestMessage ==
    << [ value |-> [ branchOrderValueLimitBody |-> LaidBranchOrderValueLimitBody[1].value ],
         sent  |-> LaidBranchOrderValueLimitBody[1].sent ] >>

(* Branch Order Value Limit Update Request Message writes every byte where the model places it, and reads it from there *)
LayoutBranchOrderValueLimitUpdateRequestMessage ==
    \A at \in DOMAIN LaidBranchOrderValueLimitUpdateRequestMessage :
        LET laid == LaidBranchOrderValueLimitUpdateRequestMessage[at]
            read == DecodeBranchOrderValueLimitUpdateRequestMessage(laid.sent)
        IN  /\ EncodeBranchOrderValueLimitUpdateRequestMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* User Limits laid out: what each field holds, and the bytes the model sends it as *)
LaidUserLimits ==
    << [ value |-> [ reserved32              |-> Placed(1, 32),
                     userOrderBuyValueLimit  |-> Placed(33, 8),
                     userOrderSellValueLimit |-> Placed(41, 8),
                     reserved16              |-> Placed(49, 16) ],
         sent  |-> Placed(1, 64) ] >>

(* User Limits writes every byte where the model places it, and reads it from there *)
LayoutUserLimits ==
    \A at \in DOMAIN LaidUserLimits :
        LET laid == LaidUserLimits[at]
            read == DecodeUserLimits(laid.sent)
        IN  /\ EncodeUserLimits(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* User Order Value Limit Body laid out: what each field holds, and the bytes the model sends it as *)
LaidUserOrderValueLimitBody ==
    << [ value |-> [ brokerId   |-> Placed(1, 5),
                     reserved1  |-> Placed(6, 1),
                     branchId   |-> Placed(7, 2),
                     reserved26 |-> Placed(9, 26),
                     userId     |-> Placed(35, 4),
                     reserved2  |-> Placed(39, 2),
                     userLimits |-> <<LaidUserLimits[1].value, LaidUserLimits[1].value>> ],
         sent  |-> Placed(1, 40) \o LaidUserLimits[1].sent \o LaidUserLimits[1].sent ] >>

(* User Order Value Limit Body writes every byte where the model places it, and reads it from there *)
LayoutUserOrderValueLimitBody ==
    \A at \in DOMAIN LaidUserOrderValueLimitBody :
        LET laid == LaidUserOrderValueLimitBody[at]
            read == DecodeUserOrderValueLimitBody(laid.sent)
        IN  /\ EncodeUserOrderValueLimitBody(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* User Order Value Limit Update Message laid out: what each field holds, and the bytes the model sends it as *)
LaidUserOrderValueLimitUpdateMessage ==
    << [ value |-> [ userOrderValueLimitBody |-> LaidUserOrderValueLimitBody[1].value ],
         sent  |-> LaidUserOrderValueLimitBody[1].sent ] >>

(* User Order Value Limit Update Message writes every byte where the model places it, and reads it from there *)
LayoutUserOrderValueLimitUpdateMessage ==
    \A at \in DOMAIN LaidUserOrderValueLimitUpdateMessage :
        LET laid == LaidUserOrderValueLimitUpdateMessage[at]
            read == DecodeUserOrderValueLimitUpdateMessage(laid.sent)
        IN  /\ EncodeUserOrderValueLimitUpdateMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Normal Order Limit Update Message laid out: what each field holds, and the bytes the model sends it as *)
LaidNormalOrderLimitUpdateMessage ==
    << [ value |-> [ brokerId      |-> Placed(1, 5),
                     reserved1     |-> Placed(6, 1),
                     userId        |-> Placed(7, 4),
                     orderQtyLimit |-> Placed(11, 8),
                     orderValLimit |-> Placed(19, 8) ],
         sent  |-> Placed(1, 26) ] >>

(* Normal Order Limit Update Message writes every byte where the model places it, and reads it from there *)
LayoutNormalOrderLimitUpdateMessage ==
    \A at \in DOMAIN LaidNormalOrderLimitUpdateMessage :
        LET laid == LaidNormalOrderLimitUpdateMessage[at]
            read == DecodeNormalOrderLimitUpdateMessage(laid.sent)
        IN  /\ EncodeNormalOrderLimitUpdateMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Reset User Password Message laid out: what each field holds, and the bytes the model sends it as *)
LaidResetUserPasswordMessage ==
    << [ value |-> [ userId     |-> Placed(1, 4),
                     reserved14 |-> Placed(5, 14) ],
         sent  |-> Placed(1, 18) ] >>

(* Reset User Password Message writes every byte where the model places it, and reads it from there *)
LayoutResetUserPasswordMessage ==
    \A at \in DOMAIN LaidResetUserPasswordMessage :
        LET laid == LaidResetUserPasswordMessage[at]
            read == DecodeResetUserPasswordMessage(laid.sent)
        IN  /\ EncodeResetUserPasswordMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Collateral User Status Change Request Message laid out: what each field holds, and the bytes the model sends it as *)
LaidCollateralUserStatusChangeRequestMessage ==
    << [ value |-> [ userId     |-> Placed(1, 4),
                     colUserBit |-> Placed(5, 1),
                     reserved7  |-> Placed(6, 7) ],
         sent  |-> Placed(1, 12) ] >>

(* Collateral User Status Change Request Message writes every byte where the model places it, and reads it from there *)
LayoutCollateralUserStatusChangeRequestMessage ==
    \A at \in DOMAIN LaidCollateralUserStatusChangeRequestMessage :
        LET laid == LaidCollateralUserStatusChangeRequestMessage[at]
            read == DecodeCollateralUserStatusChangeRequestMessage(laid.sent)
        IN  /\ EncodeCollateralUserStatusChangeRequestMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* User Trade Modify Cancel Status Change Request Message laid out: what each field holds, and the bytes the model sends it as *)
LaidUserTradeModifyCancelStatusChangeRequestMessage ==
    << [ value |-> [ userId       |-> Placed(1, 4),
                     trdModCxlBit |-> Placed(5, 1),
                     reserved7    |-> Placed(6, 7) ],
         sent  |-> Placed(1, 12) ] >>

(* User Trade Modify Cancel Status Change Request Message writes every byte where the model places it, and reads it from there *)
LayoutUserTradeModifyCancelStatusChangeRequestMessage ==
    \A at \in DOMAIN LaidUserTradeModifyCancelStatusChangeRequestMessage :
        LET laid == LaidUserTradeModifyCancelStatusChangeRequestMessage[at]
            read == DecodeUserTradeModifyCancelStatusChangeRequestMessage(laid.sent)
        IN  /\ EncodeUserTradeModifyCancelStatusChangeRequestMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* User Address Unlock Request Message laid out: what each field holds, and the bytes the model sends it as *)
LaidUserAddressUnlockRequestMessage ==
    << [ value |-> [ userId     |-> Placed(1, 4),
                     reserved70 |-> Placed(5, 70) ],
         sent  |-> Placed(1, 74) ] >>

(* User Address Unlock Request Message writes every byte where the model places it, and reads it from there *)
LayoutUserAddressUnlockRequestMessage ==
    \A at \in DOMAIN LaidUserAddressUnlockRequestMessage :
        LET laid == LaidUserAddressUnlockRequestMessage[at]
            read == DecodeUserAddressUnlockRequestMessage(laid.sent)
        IN  /\ EncodeUserAddressUnlockRequestMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Nlt Order Inquiry Request Message laid out: what each field holds, and the bytes the model sends it as *)
LaidNltOrderInquiryRequestMessage ==
    << [ value |-> [ brokerId  |-> Placed(1, 5),
                     reserved1 |-> Placed(6, 1) ],
         sent  |-> Placed(1, 6) ] >>

(* Nlt Order Inquiry Request Message writes every byte where the model places it, and reads it from there *)
LayoutNltOrderInquiryRequestMessage ==
    \A at \in DOMAIN LaidNltOrderInquiryRequestMessage :
        LET laid == LaidNltOrderInquiryRequestMessage[at]
            read == DecodeNltOrderInquiryRequestMessage(laid.sent)
        IN  /\ EncodeNltOrderInquiryRequestMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Client Message laid out: what each field holds, and the bytes the model sends it as *)
LaidClientMessage ==
    LET first ==
            [ logTime              |-> Placed(3, 4),
              alphaChar            |-> Placed(7, 2),
              traderId             |-> Placed(9, 4),
              errorCode            |-> Placed(13, 2),
              headerTimestamp      |-> Placed(15, 8),
              timeStamp1           |-> Placed(23, 8),
              timeStamp2           |-> Placed(31, 8),
              clientMessagePayload |-> [tag |-> SignOnRequestInMessageCode, body |-> LaidSignOnRequestInMessage[1].value] ]
    IN
    << [ value |-> first,
         sent  |-> <<8, 252>> \o Placed(3, 36) \o <<0, 214>> \o LaidSignOnRequestInMessage[1].sent ],
       [ value |-> [first EXCEPT !.clientMessagePayload = [tag |-> SignOnRequestInMessageCode2, body |-> LaidSignOnRequestInMessage[1].value]],
         sent  |-> <<21, 208>> \o Placed(3, 36) \o <<0, 214>> \o LaidSignOnRequestInMessage[1].sent ],
       [ value |-> [first EXCEPT !.clientMessagePayload = [tag |-> SignOffRequestInMessageCode, body |-> [empty |-> 0]]],
         sent  |-> <<9, 16>> \o Placed(3, 36) \o <<0, 40>> ],
       [ value |-> [first EXCEPT !.clientMessagePayload = [tag |-> SystemInformationInMessageCode, body |-> LaidSystemInformationInMessage[1].value]],
         sent  |-> <<6, 64>> \o Placed(3, 36) \o <<0, 44>> \o LaidSystemInformationInMessage[1].sent ],
       [ value |-> [first EXCEPT !.clientMessagePayload = [tag |-> UpdateLocalDatabaseInMessageCode, body |-> LaidUpdateLocalDatabaseInMessage[1].value]],
         sent  |-> <<28, 132>> \o Placed(3, 36) \o <<0, 82>> \o LaidUpdateLocalDatabaseInMessage[1].sent ],
       [ value |-> [first EXCEPT !.clientMessagePayload = [tag |-> DownloadRequestMessageCode, body |-> LaidDownloadRequestMessage[1].value]],
         sent  |-> <<27, 88>> \o Placed(3, 36) \o <<0, 48>> \o LaidDownloadRequestMessage[1].sent ],
       [ value |-> [first EXCEPT !.clientMessagePayload = [tag |-> OrderEntryRequestMessageCode, body |-> LaidOrderEntryRequestMessage[1].value]],
         sent  |-> <<7, 208>> \o Placed(3, 36) \o <<1, 60>> \o LaidOrderEntryRequestMessage[1].sent ],
       [ value |-> [first EXCEPT !.clientMessagePayload = [tag |-> OrderEntryRequestMessageCode2, body |-> LaidOrderEntryRequestMessage[1].value]],
         sent  |-> <<8, 34>> \o Placed(3, 36) \o <<1, 60>> \o LaidOrderEntryRequestMessage[1].sent ],
       [ value |-> [first EXCEPT !.clientMessagePayload = [tag |-> OrderModificationRequestMessageCode, body |-> LaidOrderModificationRequestMessage[1].value]],
         sent  |-> <<7, 248>> \o Placed(3, 36) \o <<1, 60>> \o LaidOrderModificationRequestMessage[1].sent ],
       [ value |-> [first EXCEPT !.clientMessagePayload = [tag |-> OrderModificationRequestMessageCode2, body |-> LaidOrderModificationRequestMessage[1].value]],
         sent  |-> <<8, 36>> \o Placed(3, 36) \o <<1, 60>> \o LaidOrderModificationRequestMessage[1].sent ],
       [ value |-> [first EXCEPT !.clientMessagePayload = [tag |-> OrderCancellationRequestMessageCode, body |-> LaidOrderCancellationRequestMessage[1].value]],
         sent  |-> <<8, 22>> \o Placed(3, 36) \o <<1, 60>> \o LaidOrderCancellationRequestMessage[1].sent ],
       [ value |-> [first EXCEPT !.clientMessagePayload = [tag |-> OrderCancellationRequestMessageCode2, body |-> LaidOrderCancellationRequestMessage[1].value]],
         sent  |-> <<8, 38>> \o Placed(3, 36) \o <<1, 60>> \o LaidOrderCancellationRequestMessage[1].sent ],
       [ value |-> [first EXCEPT !.clientMessagePayload = [tag |-> KillSwitchRequestMessageCode, body |-> LaidKillSwitchRequestMessage[1].value]],
         sent  |-> <<8, 14>> \o Placed(3, 36) \o <<1, 60>> \o LaidKillSwitchRequestMessage[1].sent ],
       [ value |-> [first EXCEPT !.clientMessagePayload = [tag |-> PriceModificationMessageCode, body |-> LaidPriceModificationMessage[1].value]],
         sent  |-> <<7, 221>> \o Placed(3, 36) \o <<0, 106>> \o LaidPriceModificationMessage[1].sent ],
       [ value |-> [first EXCEPT !.clientMessagePayload = [tag |-> TradeInquiryMessageCode, body |-> LaidTradeInquiryMessage[1].value]],
         sent  |-> <<21, 64>> \o Placed(3, 36) \o <<0, 234>> \o LaidTradeInquiryMessage[1].sent ],
       [ value |-> [first EXCEPT !.clientMessagePayload = [tag |-> TradeInquiryMessageCode2, body |-> LaidTradeInquiryMessage[1].value]],
         sent  |-> <<21, 69>> \o Placed(3, 36) \o <<0, 234>> \o LaidTradeInquiryMessage[1].sent ],
       [ value |-> [first EXCEPT !.clientMessagePayload = [tag |-> TradeInquiryMessageCode3, body |-> LaidTradeInquiryMessage[1].value]],
         sent  |-> <<21, 72>> \o Placed(3, 36) \o <<0, 234>> \o LaidTradeInquiryMessage[1].sent ],
       [ value |-> [first EXCEPT !.clientMessagePayload = [tag |-> TradeInquiryMessageCode4, body |-> LaidTradeInquiryMessage[1].value]],
         sent  |-> <<21, 75>> \o Placed(3, 36) \o <<0, 234>> \o LaidTradeInquiryMessage[1].sent ],
       [ value |-> [first EXCEPT !.clientMessagePayload = [tag |-> SpreadOrderEntryRequestMessageCode, body |-> LaidSpreadOrderEntryRequestMessage[1].value]],
         sent  |-> <<8, 52>> \o Placed(3, 36) \o <<1, 224>> \o LaidSpreadOrderEntryRequestMessage[1].sent ],
       [ value |-> [first EXCEPT !.clientMessagePayload = [tag |-> SpreadOrderEntryRequestMessageCode2, body |-> LaidSpreadOrderEntryRequestMessage[1].value]],
         sent  |-> <<8, 54>> \o Placed(3, 36) \o <<1, 224>> \o LaidSpreadOrderEntryRequestMessage[1].sent ],
       [ value |-> [first EXCEPT !.clientMessagePayload = [tag |-> SpreadOrderEntryRequestMessageCode3, body |-> LaidSpreadOrderEntryRequestMessage[1].value]],
         sent  |-> <<8, 56>> \o Placed(3, 36) \o <<1, 224>> \o LaidSpreadOrderEntryRequestMessage[1].sent ],
       [ value |-> [first EXCEPT !.clientMessagePayload = [tag |-> SpreadOrderEntryRequestMessageCode4, body |-> LaidSpreadOrderEntryRequestMessage[1].value]],
         sent  |-> <<8, 58>> \o Placed(3, 36) \o <<1, 224>> \o LaidSpreadOrderEntryRequestMessage[1].sent ],
       [ value |-> [first EXCEPT !.clientMessagePayload = [tag |-> SpreadOrderEntryRequestMessageCode5, body |-> LaidSpreadOrderEntryRequestMessage[1].value]],
         sent  |-> <<8, 70>> \o Placed(3, 36) \o <<1, 224>> \o LaidSpreadOrderEntryRequestMessage[1].sent ],
       [ value |-> [first EXCEPT !.clientMessagePayload = [tag |-> MbaInquiryRequestMessageCode, body |-> LaidMbaInquiryRequestMessage[1].value]],
         sent  |-> <<6, 148>> \o Placed(3, 36) \o <<0, 64>> \o LaidMbaInquiryRequestMessage[1].sent ],
       [ value |-> [first EXCEPT !.clientMessagePayload = [tag |-> MbaInquiryRequestMessageCode2, body |-> LaidMbaInquiryRequestMessage[1].value]],
         sent  |-> <<6, 150>> \o Placed(3, 36) \o <<0, 64>> \o LaidMbaInquiryRequestMessage[1].sent ],
       [ value |-> [first EXCEPT !.clientMessagePayload = [tag |-> MbaInquiryRequestMessageCode3, body |-> LaidMbaInquiryRequestMessage[1].value]],
         sent  |-> <<6, 152>> \o Placed(3, 36) \o <<0, 64>> \o LaidMbaInquiryRequestMessage[1].sent ],
       [ value |-> [first EXCEPT !.clientMessagePayload = [tag |-> GatewayRouterRequestMessageCode, body |-> LaidGatewayRouterRequestMessage[1].value]],
         sent  |-> <<9, 96>> \o Placed(3, 36) \o <<0, 48>> \o LaidGatewayRouterRequestMessage[1].sent ],
       [ value |-> [first EXCEPT !.clientMessagePayload = [tag |-> SecureBoxRegistrationRequestInMessageCode, body |-> LaidSecureBoxRegistrationRequestInMessage[1].value]],
         sent  |-> <<89, 224>> \o Placed(3, 36) \o <<0, 42>> \o LaidSecureBoxRegistrationRequestInMessage[1].sent ],
       [ value |-> [first EXCEPT !.clientMessagePayload = [tag |-> BoxSignOnRequestInMessageCode, body |-> LaidBoxSignOnRequestInMessage[1].value]],
         sent  |-> <<89, 216>> \o Placed(3, 36) \o <<0, 60>> \o LaidBoxSignOnRequestInMessage[1].sent ],
       [ value |-> [first EXCEPT !.clientMessagePayload = [tag |-> HeartbeatMessageCode, body |-> [empty |-> 0]]],
         sent  |-> <<91, 210>> \o Placed(3, 36) \o <<0, 40>> ],
       [ value |-> [first EXCEPT !.clientMessagePayload = [tag |-> BranchOrderValueLimitUpdateRequestMessageCode, body |-> LaidBranchOrderValueLimitUpdateRequestMessage[1].value]],
         sent  |-> <<22, 84>> \o Placed(3, 36) \o <<0, 136>> \o LaidBranchOrderValueLimitUpdateRequestMessage[1].sent ],
       [ value |-> [first EXCEPT !.clientMessagePayload = [tag |-> UserOrderValueLimitUpdateMessageCode, body |-> LaidUserOrderValueLimitUpdateMessage[1].value]],
         sent  |-> <<22, 98>> \o Placed(3, 36) \o <<0, 208>> \o LaidUserOrderValueLimitUpdateMessage[1].sent ],
       [ value |-> [first EXCEPT !.clientMessagePayload = [tag |-> NormalOrderLimitUpdateMessageCode, body |-> LaidNormalOrderLimitUpdateMessage[1].value]],
         sent  |-> <<22, 100>> \o Placed(3, 36) \o <<0, 66>> \o LaidNormalOrderLimitUpdateMessage[1].sent ],
       [ value |-> [first EXCEPT !.clientMessagePayload = [tag |-> NormalOrderLimitUpdateMessageCode2, body |-> LaidNormalOrderLimitUpdateMessage[1].value]],
         sent  |-> <<22, 139>> \o Placed(3, 36) \o <<0, 66>> \o LaidNormalOrderLimitUpdateMessage[1].sent ],
       [ value |-> [first EXCEPT !.clientMessagePayload = [tag |-> ResetUserPasswordMessageCode, body |-> LaidResetUserPasswordMessage[1].value]],
         sent  |-> <<22, 108>> \o Placed(3, 36) \o <<0, 58>> \o LaidResetUserPasswordMessage[1].sent ],
       [ value |-> [first EXCEPT !.clientMessagePayload = [tag |-> CollateralUserStatusChangeRequestMessageCode, body |-> LaidCollateralUserStatusChangeRequestMessage[1].value]],
         sent  |-> <<22, 112>> \o Placed(3, 36) \o <<0, 52>> \o LaidCollateralUserStatusChangeRequestMessage[1].sent ],
       [ value |-> [first EXCEPT !.clientMessagePayload = [tag |-> UserTradeModifyCancelStatusChangeRequestMessageCode, body |-> LaidUserTradeModifyCancelStatusChangeRequestMessage[1].value]],
         sent  |-> <<22, 106>> \o Placed(3, 36) \o <<0, 52>> \o LaidUserTradeModifyCancelStatusChangeRequestMessage[1].sent ],
       [ value |-> [first EXCEPT !.clientMessagePayload = [tag |-> UserAddressUnlockRequestMessageCode, body |-> LaidUserAddressUnlockRequestMessage[1].value]],
         sent  |-> <<21, 51>> \o Placed(3, 36) \o <<0, 114>> \o LaidUserAddressUnlockRequestMessage[1].sent ],
       [ value |-> [first EXCEPT !.clientMessagePayload = [tag |-> NltOrderInquiryRequestMessageCode, body |-> LaidNltOrderInquiryRequestMessage[1].value]],
         sent  |-> <<4, 218>> \o Placed(3, 36) \o <<0, 46>> \o LaidNltOrderInquiryRequestMessage[1].sent ] >>

(* Client Message writes every byte where the model places it, and reads it from there *)
LayoutClientMessage ==
    \A at \in DOMAIN LaidClientMessage :
        LET laid == LaidClientMessage[at]
            read == DecodeClientMessage(laid.sent)
        IN  /\ EncodeClientMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Client Packet laid out: what each field holds, and the bytes the model sends it as *)
LaidClientPacket ==
    << [ value |-> [ clientMessage |-> <<LaidClientMessage[1].value, LaidClientMessage[2].value>> ],
         sent  |-> LaidClientMessage[1].sent \o LaidClientMessage[2].sent ] >>

(* Client Packet writes every byte where the model places it, and reads it from there *)
LayoutClientPacket ==
    \A at \in DOMAIN LaidClientPacket :
        LET laid == LaidClientPacket[at]
            read == DecodeClientPacket(laid.sent)
        IN  /\ EncodeClientPacket(laid.value) = laid.sent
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

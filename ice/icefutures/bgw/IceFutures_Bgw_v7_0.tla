------------------------ MODULE IceFutures_Bgw_v7_0 ------------------------
(***************************************************************************)
(* Intercontinental Exchange Binary Order Gateway v7.0                     *)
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
(* Framing Header: 4 bytes                                                 *)
(***************************************************************************)

FramingHeader ==
    [ messageLength : Sample(2),
      encodingType  : Sample(2) ]

EncodeFramingHeader(message) ==
    message.messageLength
        \o message.encodingType

DecodeFramingHeader(bytes) ==
    LET messageLength == ReadBytes(bytes, 2) IN IF ~messageLength.ok THEN Fail ELSE
    LET encodingType == ReadBytes(messageLength.rest, 2) IN IF ~encodingType.ok THEN Fail ELSE
    Ok([ messageLength |-> messageLength.value,
         encodingType  |-> encodingType.value ], encodingType.rest)

ZeroFramingHeader ==
    [ messageLength |-> [i \in 1 .. 2 |-> 0],
      encodingType  |-> [i \in 1 .. 2 |-> 0] ]

(* Framing Header at zero, then each field in turn at the values it is checked at *)
CheckedFramingHeader ==
    { ZeroFramingHeader }
        \cup { [ZeroFramingHeader EXCEPT !.messageLength = one] : one \in Sample(2) }
        \cup { [ZeroFramingHeader EXCEPT !.encodingType = one] : one \in Sample(2) }

(***************************************************************************)
(* Simple Open Framing Header Message: 4 bytes                             *)
(***************************************************************************)

SimpleOpenFramingHeaderMessage ==
    [ framingHeader : FramingHeader ]

EncodeSimpleOpenFramingHeaderMessage(message) ==
    EncodeFramingHeader(message.framingHeader)

DecodeSimpleOpenFramingHeaderMessage(bytes) ==
    LET framingHeader == DecodeFramingHeader(bytes) IN IF ~framingHeader.ok THEN Fail ELSE
    Ok([ framingHeader |-> framingHeader.value ], framingHeader.rest)

ZeroSimpleOpenFramingHeaderMessage ==
    [ framingHeader |-> ZeroFramingHeader ]

(* Simple Open Framing Header Message at zero, then each field in turn at the values it is checked at *)
CheckedSimpleOpenFramingHeaderMessage ==
    { ZeroSimpleOpenFramingHeaderMessage }
        \cup { [ZeroSimpleOpenFramingHeaderMessage EXCEPT !.framingHeader = one] : one \in CheckedFramingHeader }

(***************************************************************************)
(* Logon Request Message: 236 bytes                                        *)
(***************************************************************************)

LogonRequestMessage ==
    [ userId             : Sample(20),
      clientId           : Sample(4),
      heartBeatInterval  : Sample(2),
      applicationName    : Sample(30),
      applicationVersion : Sample(50),
      applicationVendor  : Sample(30),
      rawData            : Sample(50),
      ipSessionToken     : Sample(50) ]

EncodeLogonRequestMessage(message) ==
    message.userId
        \o message.clientId
        \o message.heartBeatInterval
        \o message.applicationName
        \o message.applicationVersion
        \o message.applicationVendor
        \o message.rawData
        \o message.ipSessionToken

DecodeLogonRequestMessage(bytes) ==
    LET userId == ReadBytes(bytes, 20) IN IF ~userId.ok THEN Fail ELSE
    LET clientId == ReadBytes(userId.rest, 4) IN IF ~clientId.ok THEN Fail ELSE
    LET heartBeatInterval == ReadBytes(clientId.rest, 2) IN IF ~heartBeatInterval.ok THEN Fail ELSE
    LET applicationName == ReadBytes(heartBeatInterval.rest, 30) IN IF ~applicationName.ok THEN Fail ELSE
    LET applicationVersion == ReadBytes(applicationName.rest, 50) IN IF ~applicationVersion.ok THEN Fail ELSE
    LET applicationVendor == ReadBytes(applicationVersion.rest, 30) IN IF ~applicationVendor.ok THEN Fail ELSE
    LET rawData == ReadBytes(applicationVendor.rest, 50) IN IF ~rawData.ok THEN Fail ELSE
    LET ipSessionToken == ReadBytes(rawData.rest, 50) IN IF ~ipSessionToken.ok THEN Fail ELSE
    Ok([ userId             |-> userId.value,
         clientId           |-> clientId.value,
         heartBeatInterval  |-> heartBeatInterval.value,
         applicationName    |-> applicationName.value,
         applicationVersion |-> applicationVersion.value,
         applicationVendor  |-> applicationVendor.value,
         rawData            |-> rawData.value,
         ipSessionToken     |-> ipSessionToken.value ], ipSessionToken.rest)

ZeroLogonRequestMessage ==
    [ userId             |-> [i \in 1 .. 20 |-> 0],
      clientId           |-> [i \in 1 .. 4 |-> 0],
      heartBeatInterval  |-> [i \in 1 .. 2 |-> 0],
      applicationName    |-> [i \in 1 .. 30 |-> 0],
      applicationVersion |-> [i \in 1 .. 50 |-> 0],
      applicationVendor  |-> [i \in 1 .. 30 |-> 0],
      rawData            |-> [i \in 1 .. 50 |-> 0],
      ipSessionToken     |-> [i \in 1 .. 50 |-> 0] ]

(* Logon Request Message at zero, then each field in turn at the values it is checked at *)
CheckedLogonRequestMessage ==
    { ZeroLogonRequestMessage }
        \cup { [ZeroLogonRequestMessage EXCEPT !.userId = one] : one \in Sample(20) }
        \cup { [ZeroLogonRequestMessage EXCEPT !.clientId = one] : one \in Sample(4) }
        \cup { [ZeroLogonRequestMessage EXCEPT !.heartBeatInterval = one] : one \in Sample(2) }
        \cup { [ZeroLogonRequestMessage EXCEPT !.applicationName = one] : one \in Sample(30) }
        \cup { [ZeroLogonRequestMessage EXCEPT !.applicationVersion = one] : one \in Sample(50) }
        \cup { [ZeroLogonRequestMessage EXCEPT !.applicationVendor = one] : one \in Sample(30) }
        \cup { [ZeroLogonRequestMessage EXCEPT !.rawData = one] : one \in Sample(50) }
        \cup { [ZeroLogonRequestMessage EXCEPT !.ipSessionToken = one] : one \in Sample(50) }

(***************************************************************************)
(* Logon Report Message: 127 bytes                                         *)
(***************************************************************************)

LogonReportMessage ==
    [ userId            : Sample(20),
      heartBeatInterval : Sample(2),
      severityLevel     : Sample(1),
      exchangeCode      : Sample(4),
      text              : Sample(100) ]

EncodeLogonReportMessage(message) ==
    message.userId
        \o message.heartBeatInterval
        \o message.severityLevel
        \o message.exchangeCode
        \o message.text

DecodeLogonReportMessage(bytes) ==
    LET userId == ReadBytes(bytes, 20) IN IF ~userId.ok THEN Fail ELSE
    LET heartBeatInterval == ReadBytes(userId.rest, 2) IN IF ~heartBeatInterval.ok THEN Fail ELSE
    LET severityLevel == ReadBytes(heartBeatInterval.rest, 1) IN IF ~severityLevel.ok THEN Fail ELSE
    LET exchangeCode == ReadBytes(severityLevel.rest, 4) IN IF ~exchangeCode.ok THEN Fail ELSE
    LET text == ReadBytes(exchangeCode.rest, 100) IN IF ~text.ok THEN Fail ELSE
    Ok([ userId            |-> userId.value,
         heartBeatInterval |-> heartBeatInterval.value,
         severityLevel     |-> severityLevel.value,
         exchangeCode      |-> exchangeCode.value,
         text              |-> text.value ], text.rest)

ZeroLogonReportMessage ==
    [ userId            |-> [i \in 1 .. 20 |-> 0],
      heartBeatInterval |-> [i \in 1 .. 2 |-> 0],
      severityLevel     |-> [i \in 1 .. 1 |-> 0],
      exchangeCode      |-> [i \in 1 .. 4 |-> 0],
      text              |-> [i \in 1 .. 100 |-> 0] ]

(* Logon Report Message at zero, then each field in turn at the values it is checked at *)
CheckedLogonReportMessage ==
    { ZeroLogonReportMessage }
        \cup { [ZeroLogonReportMessage EXCEPT !.userId = one] : one \in Sample(20) }
        \cup { [ZeroLogonReportMessage EXCEPT !.heartBeatInterval = one] : one \in Sample(2) }
        \cup { [ZeroLogonReportMessage EXCEPT !.severityLevel = one] : one \in Sample(1) }
        \cup { [ZeroLogonReportMessage EXCEPT !.exchangeCode = one] : one \in Sample(4) }
        \cup { [ZeroLogonReportMessage EXCEPT !.text = one] : one \in Sample(100) }

(***************************************************************************)
(* Logout Request Message: 20 bytes                                        *)
(***************************************************************************)

LogoutRequestMessage ==
    [ userId : Sample(20) ]

EncodeLogoutRequestMessage(message) ==
    message.userId

DecodeLogoutRequestMessage(bytes) ==
    LET userId == ReadBytes(bytes, 20) IN IF ~userId.ok THEN Fail ELSE
    Ok([ userId |-> userId.value ], userId.rest)

ZeroLogoutRequestMessage ==
    [ userId |-> [i \in 1 .. 20 |-> 0] ]

(* Logout Request Message at zero, then each field in turn at the values it is checked at *)
CheckedLogoutRequestMessage ==
    { ZeroLogoutRequestMessage }
        \cup { [ZeroLogoutRequestMessage EXCEPT !.userId = one] : one \in Sample(20) }

(***************************************************************************)
(* Logout Report Message: 124 bytes                                        *)
(***************************************************************************)

LogoutReportMessage ==
    [ userId       : Sample(20),
      exchangeCode : Sample(4),
      text         : Sample(100) ]

EncodeLogoutReportMessage(message) ==
    message.userId
        \o message.exchangeCode
        \o message.text

DecodeLogoutReportMessage(bytes) ==
    LET userId == ReadBytes(bytes, 20) IN IF ~userId.ok THEN Fail ELSE
    LET exchangeCode == ReadBytes(userId.rest, 4) IN IF ~exchangeCode.ok THEN Fail ELSE
    LET text == ReadBytes(exchangeCode.rest, 100) IN IF ~text.ok THEN Fail ELSE
    Ok([ userId       |-> userId.value,
         exchangeCode |-> exchangeCode.value,
         text         |-> text.value ], text.rest)

ZeroLogoutReportMessage ==
    [ userId       |-> [i \in 1 .. 20 |-> 0],
      exchangeCode |-> [i \in 1 .. 4 |-> 0],
      text         |-> [i \in 1 .. 100 |-> 0] ]

(* Logout Report Message at zero, then each field in turn at the values it is checked at *)
CheckedLogoutReportMessage ==
    { ZeroLogoutReportMessage }
        \cup { [ZeroLogoutReportMessage EXCEPT !.userId = one] : one \in Sample(20) }
        \cup { [ZeroLogoutReportMessage EXCEPT !.exchangeCode = one] : one \in Sample(4) }
        \cup { [ZeroLogoutReportMessage EXCEPT !.text = one] : one \in Sample(100) }

(***************************************************************************)
(* Error Message: 129 bytes                                                *)
(***************************************************************************)

ErrorMessage ==
    [ refSequenceId          : Sample(4),
      severityLevel          : Sample(1),
      supportedSchemaVersion : Sample(20),
      exchangeCode           : Sample(4),
      text                   : Sample(100) ]

EncodeErrorMessage(message) ==
    message.refSequenceId
        \o message.severityLevel
        \o message.supportedSchemaVersion
        \o message.exchangeCode
        \o message.text

DecodeErrorMessage(bytes) ==
    LET refSequenceId == ReadBytes(bytes, 4) IN IF ~refSequenceId.ok THEN Fail ELSE
    LET severityLevel == ReadBytes(refSequenceId.rest, 1) IN IF ~severityLevel.ok THEN Fail ELSE
    LET supportedSchemaVersion == ReadBytes(severityLevel.rest, 20) IN IF ~supportedSchemaVersion.ok THEN Fail ELSE
    LET exchangeCode == ReadBytes(supportedSchemaVersion.rest, 4) IN IF ~exchangeCode.ok THEN Fail ELSE
    LET text == ReadBytes(exchangeCode.rest, 100) IN IF ~text.ok THEN Fail ELSE
    Ok([ refSequenceId          |-> refSequenceId.value,
         severityLevel          |-> severityLevel.value,
         supportedSchemaVersion |-> supportedSchemaVersion.value,
         exchangeCode           |-> exchangeCode.value,
         text                   |-> text.value ], text.rest)

ZeroErrorMessage ==
    [ refSequenceId          |-> [i \in 1 .. 4 |-> 0],
      severityLevel          |-> [i \in 1 .. 1 |-> 0],
      supportedSchemaVersion |-> [i \in 1 .. 20 |-> 0],
      exchangeCode           |-> [i \in 1 .. 4 |-> 0],
      text                   |-> [i \in 1 .. 100 |-> 0] ]

(* Error Message at zero, then each field in turn at the values it is checked at *)
CheckedErrorMessage ==
    { ZeroErrorMessage }
        \cup { [ZeroErrorMessage EXCEPT !.refSequenceId = one] : one \in Sample(4) }
        \cup { [ZeroErrorMessage EXCEPT !.severityLevel = one] : one \in Sample(1) }
        \cup { [ZeroErrorMessage EXCEPT !.supportedSchemaVersion = one] : one \in Sample(20) }
        \cup { [ZeroErrorMessage EXCEPT !.exchangeCode = one] : one \in Sample(4) }
        \cup { [ZeroErrorMessage EXCEPT !.text = one] : one \in Sample(100) }

(***************************************************************************)
(* Text var String 16 Null                                                 *)
(***************************************************************************)

TextVarString16Null ==
    [ textData : SampleBytes ]

EncodeTextVarString16Null(message) ==
    EncodeUIntLE(Len(message.textData), 2)
        \o message.textData

DecodeTextVarString16Null(bytes) ==
    LET textLength == ReadUIntLE(bytes, 2) IN IF ~textLength.ok THEN Fail ELSE
    LET textData == ReadBytes(textLength.rest, textLength.value) IN IF ~textData.ok THEN Fail ELSE
    Ok([ textData |-> textData.value ], textData.rest)

ZeroTextVarString16Null ==
    [ textData |-> << >> ]

(* Text var String 16 Null at zero, then each field in turn at the values it is checked at *)
CheckedTextVarString16Null ==
    { ZeroTextVarString16Null }
        \cup { [ZeroTextVarString16Null EXCEPT !.textData = one] : one \in SampleBytes }

(***************************************************************************)
(* News Message                                                            *)
(***************************************************************************)

NewsMessage ==
    [ userId              : Sample(20),
      exchangeCode        : Sample(4),
      textVarString16Null : TextVarString16Null ]

EncodeNewsMessage(message) ==
    message.userId
        \o message.exchangeCode
        \o EncodeTextVarString16Null(message.textVarString16Null)

DecodeNewsMessage(bytes) ==
    LET userId == ReadBytes(bytes, 20) IN IF ~userId.ok THEN Fail ELSE
    LET exchangeCode == ReadBytes(userId.rest, 4) IN IF ~exchangeCode.ok THEN Fail ELSE
    LET textVarString16Null == DecodeTextVarString16Null(exchangeCode.rest) IN IF ~textVarString16Null.ok THEN Fail ELSE
    Ok([ userId              |-> userId.value,
         exchangeCode        |-> exchangeCode.value,
         textVarString16Null |-> textVarString16Null.value ], textVarString16Null.rest)

ZeroNewsMessage ==
    [ userId              |-> [i \in 1 .. 20 |-> 0],
      exchangeCode        |-> [i \in 1 .. 4 |-> 0],
      textVarString16Null |-> ZeroTextVarString16Null ]

(* News Message at zero, then each field in turn at the values it is checked at *)
CheckedNewsMessage ==
    { ZeroNewsMessage }
        \cup { [ZeroNewsMessage EXCEPT !.userId = one] : one \in Sample(20) }
        \cup { [ZeroNewsMessage EXCEPT !.exchangeCode = one] : one \in Sample(4) }
        \cup { [ZeroNewsMessage EXCEPT !.textVarString16Null = one] : one \in CheckedTextVarString16Null }

(***************************************************************************)
(* Block Details Group: 12 bytes                                           *)
(***************************************************************************)

BlockDetailsGroup ==
    [ blockDetailsBlockType : Sample(1),
      blockDetailsTradeType : Sample(3),
      blockDetailsMinQty    : Sample(8) ]

EncodeBlockDetailsGroup(message) ==
    message.blockDetailsBlockType
        \o message.blockDetailsTradeType
        \o message.blockDetailsMinQty

DecodeBlockDetailsGroup(bytes) ==
    LET blockDetailsBlockType == ReadBytes(bytes, 1) IN IF ~blockDetailsBlockType.ok THEN Fail ELSE
    LET blockDetailsTradeType == ReadBytes(blockDetailsBlockType.rest, 3) IN IF ~blockDetailsTradeType.ok THEN Fail ELSE
    LET blockDetailsMinQty == ReadBytes(blockDetailsTradeType.rest, 8) IN IF ~blockDetailsMinQty.ok THEN Fail ELSE
    Ok([ blockDetailsBlockType |-> blockDetailsBlockType.value,
         blockDetailsTradeType |-> blockDetailsTradeType.value,
         blockDetailsMinQty    |-> blockDetailsMinQty.value ], blockDetailsMinQty.rest)

ZeroBlockDetailsGroup ==
    [ blockDetailsBlockType |-> [i \in 1 .. 1 |-> 0],
      blockDetailsTradeType |-> [i \in 1 .. 3 |-> 0],
      blockDetailsMinQty    |-> [i \in 1 .. 8 |-> 0] ]

(* Block Details Group at zero, then each field in turn at the values it is checked at *)
CheckedBlockDetailsGroup ==
    { ZeroBlockDetailsGroup }
        \cup { [ZeroBlockDetailsGroup EXCEPT !.blockDetailsBlockType = one] : one \in Sample(1) }
        \cup { [ZeroBlockDetailsGroup EXCEPT !.blockDetailsTradeType = one] : one \in Sample(3) }
        \cup { [ZeroBlockDetailsGroup EXCEPT !.blockDetailsMinQty = one] : one \in Sample(8) }

(* A run of Block Details Group, written one after another *)
RECURSIVE EncodeBlockDetailsGroupList(_)
EncodeBlockDetailsGroupList(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeBlockDetailsGroup(Head(messages)) \o EncodeBlockDetailsGroupList(Tail(messages))

(* As many Block Details Group as the field that counts them says *)
RECURSIVE ReadBlockDetailsGroupList(_, _)
ReadBlockDetailsGroupList(bytes, count) ==
    IF count = 0
    THEN Ok(<< >>, bytes)
    ELSE LET one == DecodeBlockDetailsGroup(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadBlockDetailsGroupList(one.rest, count - 1)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Block Details Group of each kind, for the lists that carry them *)
OneBlockDetailsGroup == { ZeroBlockDetailsGroup }

(***************************************************************************)
(* Block Details Groups                                                    *)
(***************************************************************************)

BlockDetailsGroups ==
    [ blockLength       : Sample(2),
      blockDetailsGroup : SampleLists(OneBlockDetailsGroup) ]

EncodeBlockDetailsGroups(message) ==
    message.blockLength
        \o EncodeUIntLE(Len(message.blockDetailsGroup), 2)
        \o EncodeBlockDetailsGroupList(message.blockDetailsGroup)

DecodeBlockDetailsGroups(bytes) ==
    LET blockLength == ReadBytes(bytes, 2) IN IF ~blockLength.ok THEN Fail ELSE
    LET numInGroup == ReadUIntLE(blockLength.rest, 2) IN IF ~numInGroup.ok THEN Fail ELSE
    LET blockDetailsGroup == ReadBlockDetailsGroupList(numInGroup.rest, numInGroup.value) IN IF ~blockDetailsGroup.ok THEN Fail ELSE
    Ok([ blockLength       |-> blockLength.value,
         blockDetailsGroup |-> blockDetailsGroup.value ], blockDetailsGroup.rest)

ZeroBlockDetailsGroups ==
    [ blockLength       |-> [i \in 1 .. 2 |-> 0],
      blockDetailsGroup |-> << >> ]

(* Block Details Groups at zero, then each field in turn at the values it is checked at *)
CheckedBlockDetailsGroups ==
    { ZeroBlockDetailsGroups }
        \cup { [ZeroBlockDetailsGroups EXCEPT !.blockLength = one] : one \in Sample(2) }
        \cup { [ZeroBlockDetailsGroups EXCEPT !.blockDetailsGroup = one] : one \in SampleLists(OneBlockDetailsGroup) }

(***************************************************************************)
(* Security Alt Id Group: 33 bytes                                         *)
(***************************************************************************)

SecurityAltIdGroup ==
    [ securityAltId       : Sample(30),
      securityAltIdSource : Sample(3) ]

EncodeSecurityAltIdGroup(message) ==
    message.securityAltId
        \o message.securityAltIdSource

DecodeSecurityAltIdGroup(bytes) ==
    LET securityAltId == ReadBytes(bytes, 30) IN IF ~securityAltId.ok THEN Fail ELSE
    LET securityAltIdSource == ReadBytes(securityAltId.rest, 3) IN IF ~securityAltIdSource.ok THEN Fail ELSE
    Ok([ securityAltId       |-> securityAltId.value,
         securityAltIdSource |-> securityAltIdSource.value ], securityAltIdSource.rest)

ZeroSecurityAltIdGroup ==
    [ securityAltId       |-> [i \in 1 .. 30 |-> 0],
      securityAltIdSource |-> [i \in 1 .. 3 |-> 0] ]

(* Security Alt Id Group at zero, then each field in turn at the values it is checked at *)
CheckedSecurityAltIdGroup ==
    { ZeroSecurityAltIdGroup }
        \cup { [ZeroSecurityAltIdGroup EXCEPT !.securityAltId = one] : one \in Sample(30) }
        \cup { [ZeroSecurityAltIdGroup EXCEPT !.securityAltIdSource = one] : one \in Sample(3) }

(* A run of Security Alt Id Group, written one after another *)
RECURSIVE EncodeSecurityAltIdGroupList(_)
EncodeSecurityAltIdGroupList(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeSecurityAltIdGroup(Head(messages)) \o EncodeSecurityAltIdGroupList(Tail(messages))

(* As many Security Alt Id Group as the field that counts them says *)
RECURSIVE ReadSecurityAltIdGroupList(_, _)
ReadSecurityAltIdGroupList(bytes, count) ==
    IF count = 0
    THEN Ok(<< >>, bytes)
    ELSE LET one == DecodeSecurityAltIdGroup(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadSecurityAltIdGroupList(one.rest, count - 1)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Security Alt Id Group of each kind, for the lists that carry them *)
OneSecurityAltIdGroup == { ZeroSecurityAltIdGroup }

(***************************************************************************)
(* Security Alt Id Groups                                                  *)
(***************************************************************************)

SecurityAltIdGroups ==
    [ blockLength        : Sample(2),
      securityAltIdGroup : SampleLists(OneSecurityAltIdGroup) ]

EncodeSecurityAltIdGroups(message) ==
    message.blockLength
        \o EncodeUIntLE(Len(message.securityAltIdGroup), 2)
        \o EncodeSecurityAltIdGroupList(message.securityAltIdGroup)

DecodeSecurityAltIdGroups(bytes) ==
    LET blockLength == ReadBytes(bytes, 2) IN IF ~blockLength.ok THEN Fail ELSE
    LET numInGroup == ReadUIntLE(blockLength.rest, 2) IN IF ~numInGroup.ok THEN Fail ELSE
    LET securityAltIdGroup == ReadSecurityAltIdGroupList(numInGroup.rest, numInGroup.value) IN IF ~securityAltIdGroup.ok THEN Fail ELSE
    Ok([ blockLength        |-> blockLength.value,
         securityAltIdGroup |-> securityAltIdGroup.value ], securityAltIdGroup.rest)

ZeroSecurityAltIdGroups ==
    [ blockLength        |-> [i \in 1 .. 2 |-> 0],
      securityAltIdGroup |-> << >> ]

(* Security Alt Id Groups at zero, then each field in turn at the values it is checked at *)
CheckedSecurityAltIdGroups ==
    { ZeroSecurityAltIdGroups }
        \cup { [ZeroSecurityAltIdGroups EXCEPT !.blockLength = one] : one \in Sample(2) }
        \cup { [ZeroSecurityAltIdGroups EXCEPT !.securityAltIdGroup = one] : one \in SampleLists(OneSecurityAltIdGroup) }

(***************************************************************************)
(* Report Strategy Legs Group: 28 bytes                                    *)
(***************************************************************************)

ReportStrategyLegsGroup ==
    [ legSymbol                : Sample(4),
      legSecurityType          : Sample(1),
      legSecuritySubType       : Sample(2),
      legSide                  : Sample(1),
      legPrice                 : Sample(8),
      legOptionDelta           : Sample(4),
      legRatioQtyDenominator   : Sample(2),
      legRatioQtyNumerator     : Sample(2),
      legRatioPriceDenominator : Sample(2),
      legRatioPriceNumerator   : Sample(2) ]

EncodeReportStrategyLegsGroup(message) ==
    message.legSymbol
        \o message.legSecurityType
        \o message.legSecuritySubType
        \o message.legSide
        \o message.legPrice
        \o message.legOptionDelta
        \o message.legRatioQtyDenominator
        \o message.legRatioQtyNumerator
        \o message.legRatioPriceDenominator
        \o message.legRatioPriceNumerator

DecodeReportStrategyLegsGroup(bytes) ==
    LET legSymbol == ReadBytes(bytes, 4) IN IF ~legSymbol.ok THEN Fail ELSE
    LET legSecurityType == ReadBytes(legSymbol.rest, 1) IN IF ~legSecurityType.ok THEN Fail ELSE
    LET legSecuritySubType == ReadBytes(legSecurityType.rest, 2) IN IF ~legSecuritySubType.ok THEN Fail ELSE
    LET legSide == ReadBytes(legSecuritySubType.rest, 1) IN IF ~legSide.ok THEN Fail ELSE
    LET legPrice == ReadBytes(legSide.rest, 8) IN IF ~legPrice.ok THEN Fail ELSE
    LET legOptionDelta == ReadBytes(legPrice.rest, 4) IN IF ~legOptionDelta.ok THEN Fail ELSE
    LET legRatioQtyDenominator == ReadBytes(legOptionDelta.rest, 2) IN IF ~legRatioQtyDenominator.ok THEN Fail ELSE
    LET legRatioQtyNumerator == ReadBytes(legRatioQtyDenominator.rest, 2) IN IF ~legRatioQtyNumerator.ok THEN Fail ELSE
    LET legRatioPriceDenominator == ReadBytes(legRatioQtyNumerator.rest, 2) IN IF ~legRatioPriceDenominator.ok THEN Fail ELSE
    LET legRatioPriceNumerator == ReadBytes(legRatioPriceDenominator.rest, 2) IN IF ~legRatioPriceNumerator.ok THEN Fail ELSE
    Ok([ legSymbol                |-> legSymbol.value,
         legSecurityType          |-> legSecurityType.value,
         legSecuritySubType       |-> legSecuritySubType.value,
         legSide                  |-> legSide.value,
         legPrice                 |-> legPrice.value,
         legOptionDelta           |-> legOptionDelta.value,
         legRatioQtyDenominator   |-> legRatioQtyDenominator.value,
         legRatioQtyNumerator     |-> legRatioQtyNumerator.value,
         legRatioPriceDenominator |-> legRatioPriceDenominator.value,
         legRatioPriceNumerator   |-> legRatioPriceNumerator.value ], legRatioPriceNumerator.rest)

ZeroReportStrategyLegsGroup ==
    [ legSymbol                |-> [i \in 1 .. 4 |-> 0],
      legSecurityType          |-> [i \in 1 .. 1 |-> 0],
      legSecuritySubType       |-> [i \in 1 .. 2 |-> 0],
      legSide                  |-> [i \in 1 .. 1 |-> 0],
      legPrice                 |-> [i \in 1 .. 8 |-> 0],
      legOptionDelta           |-> [i \in 1 .. 4 |-> 0],
      legRatioQtyDenominator   |-> [i \in 1 .. 2 |-> 0],
      legRatioQtyNumerator     |-> [i \in 1 .. 2 |-> 0],
      legRatioPriceDenominator |-> [i \in 1 .. 2 |-> 0],
      legRatioPriceNumerator   |-> [i \in 1 .. 2 |-> 0] ]

(* Report Strategy Legs Group at zero, then each field in turn at the values it is checked at *)
CheckedReportStrategyLegsGroup ==
    { ZeroReportStrategyLegsGroup }
        \cup { [ZeroReportStrategyLegsGroup EXCEPT !.legSymbol = one] : one \in Sample(4) }
        \cup { [ZeroReportStrategyLegsGroup EXCEPT !.legSecurityType = one] : one \in Sample(1) }
        \cup { [ZeroReportStrategyLegsGroup EXCEPT !.legSecuritySubType = one] : one \in Sample(2) }
        \cup { [ZeroReportStrategyLegsGroup EXCEPT !.legSide = one] : one \in Sample(1) }
        \cup { [ZeroReportStrategyLegsGroup EXCEPT !.legPrice = one] : one \in Sample(8) }
        \cup { [ZeroReportStrategyLegsGroup EXCEPT !.legOptionDelta = one] : one \in Sample(4) }
        \cup { [ZeroReportStrategyLegsGroup EXCEPT !.legRatioQtyDenominator = one] : one \in Sample(2) }
        \cup { [ZeroReportStrategyLegsGroup EXCEPT !.legRatioQtyNumerator = one] : one \in Sample(2) }
        \cup { [ZeroReportStrategyLegsGroup EXCEPT !.legRatioPriceDenominator = one] : one \in Sample(2) }
        \cup { [ZeroReportStrategyLegsGroup EXCEPT !.legRatioPriceNumerator = one] : one \in Sample(2) }

(* A run of Report Strategy Legs Group, written one after another *)
RECURSIVE EncodeReportStrategyLegsGroupList(_)
EncodeReportStrategyLegsGroupList(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeReportStrategyLegsGroup(Head(messages)) \o EncodeReportStrategyLegsGroupList(Tail(messages))

(* As many Report Strategy Legs Group as the field that counts them says *)
RECURSIVE ReadReportStrategyLegsGroupList(_, _)
ReadReportStrategyLegsGroupList(bytes, count) ==
    IF count = 0
    THEN Ok(<< >>, bytes)
    ELSE LET one == DecodeReportStrategyLegsGroup(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadReportStrategyLegsGroupList(one.rest, count - 1)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Report Strategy Legs Group of each kind, for the lists that carry them *)
OneReportStrategyLegsGroup == { ZeroReportStrategyLegsGroup }

(***************************************************************************)
(* Report Strategy Legs Groups                                             *)
(***************************************************************************)

ReportStrategyLegsGroups ==
    [ blockLength             : Sample(2),
      reportStrategyLegsGroup : SampleLists(OneReportStrategyLegsGroup) ]

EncodeReportStrategyLegsGroups(message) ==
    message.blockLength
        \o EncodeUIntLE(Len(message.reportStrategyLegsGroup), 2)
        \o EncodeReportStrategyLegsGroupList(message.reportStrategyLegsGroup)

DecodeReportStrategyLegsGroups(bytes) ==
    LET blockLength == ReadBytes(bytes, 2) IN IF ~blockLength.ok THEN Fail ELSE
    LET numInGroup == ReadUIntLE(blockLength.rest, 2) IN IF ~numInGroup.ok THEN Fail ELSE
    LET reportStrategyLegsGroup == ReadReportStrategyLegsGroupList(numInGroup.rest, numInGroup.value) IN IF ~reportStrategyLegsGroup.ok THEN Fail ELSE
    Ok([ blockLength             |-> blockLength.value,
         reportStrategyLegsGroup |-> reportStrategyLegsGroup.value ], reportStrategyLegsGroup.rest)

ZeroReportStrategyLegsGroups ==
    [ blockLength             |-> [i \in 1 .. 2 |-> 0],
      reportStrategyLegsGroup |-> << >> ]

(* Report Strategy Legs Groups at zero, then each field in turn at the values it is checked at *)
CheckedReportStrategyLegsGroups ==
    { ZeroReportStrategyLegsGroups }
        \cup { [ZeroReportStrategyLegsGroups EXCEPT !.blockLength = one] : one \in Sample(2) }
        \cup { [ZeroReportStrategyLegsGroups EXCEPT !.reportStrategyLegsGroup = one] : one \in SampleLists(OneReportStrategyLegsGroup) }

(***************************************************************************)
(* Security Id                                                             *)
(***************************************************************************)

SecurityId ==
    [ securityIdData : SampleBytes ]

EncodeSecurityId(message) ==
    EncodeUIntLE(Len(message.securityIdData), 2)
        \o message.securityIdData

DecodeSecurityId(bytes) ==
    LET securityIdLength == ReadUIntLE(bytes, 2) IN IF ~securityIdLength.ok THEN Fail ELSE
    LET securityIdData == ReadBytes(securityIdLength.rest, securityIdLength.value) IN IF ~securityIdData.ok THEN Fail ELSE
    Ok([ securityIdData |-> securityIdData.value ], securityIdData.rest)

ZeroSecurityId ==
    [ securityIdData |-> << >> ]

(* Security Id at zero, then each field in turn at the values it is checked at *)
CheckedSecurityId ==
    { ZeroSecurityId }
        \cup { [ZeroSecurityId EXCEPT !.securityIdData = one] : one \in SampleBytes }

(***************************************************************************)
(* Unit Of Measure                                                         *)
(***************************************************************************)

UnitOfMeasure ==
    [ unitOfMeasureData : SampleBytes ]

EncodeUnitOfMeasure(message) ==
    EncodeUIntLE(Len(message.unitOfMeasureData), 2)
        \o message.unitOfMeasureData

DecodeUnitOfMeasure(bytes) ==
    LET unitOfMeasureLength == ReadUIntLE(bytes, 2) IN IF ~unitOfMeasureLength.ok THEN Fail ELSE
    LET unitOfMeasureData == ReadBytes(unitOfMeasureLength.rest, unitOfMeasureLength.value) IN IF ~unitOfMeasureData.ok THEN Fail ELSE
    Ok([ unitOfMeasureData |-> unitOfMeasureData.value ], unitOfMeasureData.rest)

ZeroUnitOfMeasure ==
    [ unitOfMeasureData |-> << >> ]

(* Unit Of Measure at zero, then each field in turn at the values it is checked at *)
CheckedUnitOfMeasure ==
    { ZeroUnitOfMeasure }
        \cup { [ZeroUnitOfMeasure EXCEPT !.unitOfMeasureData = one] : one \in SampleBytes }

(***************************************************************************)
(* Price Denomination                                                      *)
(***************************************************************************)

PriceDenomination ==
    [ priceDenominationData : SampleBytes ]

EncodePriceDenomination(message) ==
    EncodeUIntLE(Len(message.priceDenominationData), 2)
        \o message.priceDenominationData

DecodePriceDenomination(bytes) ==
    LET priceDenominationLength == ReadUIntLE(bytes, 2) IN IF ~priceDenominationLength.ok THEN Fail ELSE
    LET priceDenominationData == ReadBytes(priceDenominationLength.rest, priceDenominationLength.value) IN IF ~priceDenominationData.ok THEN Fail ELSE
    Ok([ priceDenominationData |-> priceDenominationData.value ], priceDenominationData.rest)

ZeroPriceDenomination ==
    [ priceDenominationData |-> << >> ]

(* Price Denomination at zero, then each field in turn at the values it is checked at *)
CheckedPriceDenomination ==
    { ZeroPriceDenomination }
        \cup { [ZeroPriceDenomination EXCEPT !.priceDenominationData = one] : one \in SampleBytes }

(***************************************************************************)
(* Cleared Alias                                                           *)
(***************************************************************************)

ClearedAlias ==
    [ clearedAliasData : SampleBytes ]

EncodeClearedAlias(message) ==
    EncodeUIntLE(Len(message.clearedAliasData), 2)
        \o message.clearedAliasData

DecodeClearedAlias(bytes) ==
    LET clearedAliasLength == ReadUIntLE(bytes, 2) IN IF ~clearedAliasLength.ok THEN Fail ELSE
    LET clearedAliasData == ReadBytes(clearedAliasLength.rest, clearedAliasLength.value) IN IF ~clearedAliasData.ok THEN Fail ELSE
    Ok([ clearedAliasData |-> clearedAliasData.value ], clearedAliasData.rest)

ZeroClearedAlias ==
    [ clearedAliasData |-> << >> ]

(* Cleared Alias at zero, then each field in turn at the values it is checked at *)
CheckedClearedAlias ==
    { ZeroClearedAlias }
        \cup { [ZeroClearedAlias EXCEPT !.clearedAliasData = one] : one \in SampleBytes }

(***************************************************************************)
(* Security Desc                                                           *)
(***************************************************************************)

SecurityDesc ==
    [ securityDescData : SampleBytes ]

EncodeSecurityDesc(message) ==
    EncodeUIntLE(Len(message.securityDescData), 2)
        \o message.securityDescData

DecodeSecurityDesc(bytes) ==
    LET securityDescLength == ReadUIntLE(bytes, 2) IN IF ~securityDescLength.ok THEN Fail ELSE
    LET securityDescData == ReadBytes(securityDescLength.rest, securityDescLength.value) IN IF ~securityDescData.ok THEN Fail ELSE
    Ok([ securityDescData |-> securityDescData.value ], securityDescData.rest)

ZeroSecurityDesc ==
    [ securityDescData |-> << >> ]

(* Security Desc at zero, then each field in turn at the values it is checked at *)
CheckedSecurityDesc ==
    { ZeroSecurityDesc }
        \cup { [ZeroSecurityDesc EXCEPT !.securityDescData = one] : one \in SampleBytes }

(***************************************************************************)
(* Price Unit                                                              *)
(***************************************************************************)

PriceUnit ==
    [ priceUnitData : SampleBytes ]

EncodePriceUnit(message) ==
    EncodeUIntLE(Len(message.priceUnitData), 2)
        \o message.priceUnitData

DecodePriceUnit(bytes) ==
    LET priceUnitLength == ReadUIntLE(bytes, 2) IN IF ~priceUnitLength.ok THEN Fail ELSE
    LET priceUnitData == ReadBytes(priceUnitLength.rest, priceUnitLength.value) IN IF ~priceUnitData.ok THEN Fail ELSE
    Ok([ priceUnitData |-> priceUnitData.value ], priceUnitData.rest)

ZeroPriceUnit ==
    [ priceUnitData |-> << >> ]

(* Price Unit at zero, then each field in turn at the values it is checked at *)
CheckedPriceUnit ==
    { ZeroPriceUnit }
        \cup { [ZeroPriceUnit EXCEPT !.priceUnitData = one] : one \in SampleBytes }

(***************************************************************************)
(* Strip Name                                                              *)
(***************************************************************************)

StripName ==
    [ stripNameData : SampleBytes ]

EncodeStripName(message) ==
    EncodeUIntLE(Len(message.stripNameData), 2)
        \o message.stripNameData

DecodeStripName(bytes) ==
    LET stripNameLength == ReadUIntLE(bytes, 2) IN IF ~stripNameLength.ok THEN Fail ELSE
    LET stripNameData == ReadBytes(stripNameLength.rest, stripNameLength.value) IN IF ~stripNameData.ok THEN Fail ELSE
    Ok([ stripNameData |-> stripNameData.value ], stripNameData.rest)

ZeroStripName ==
    [ stripNameData |-> << >> ]

(* Strip Name at zero, then each field in turn at the values it is checked at *)
CheckedStripName ==
    { ZeroStripName }
        \cup { [ZeroStripName EXCEPT !.stripNameData = one] : one \in SampleBytes }

(***************************************************************************)
(* Hub Name                                                                *)
(***************************************************************************)

HubName ==
    [ hubNameData : SampleBytes ]

EncodeHubName(message) ==
    EncodeUIntLE(Len(message.hubNameData), 2)
        \o message.hubNameData

DecodeHubName(bytes) ==
    LET hubNameLength == ReadUIntLE(bytes, 2) IN IF ~hubNameLength.ok THEN Fail ELSE
    LET hubNameData == ReadBytes(hubNameLength.rest, hubNameLength.value) IN IF ~hubNameData.ok THEN Fail ELSE
    Ok([ hubNameData |-> hubNameData.value ], hubNameData.rest)

ZeroHubName ==
    [ hubNameData |-> << >> ]

(* Hub Name at zero, then each field in turn at the values it is checked at *)
CheckedHubName ==
    { ZeroHubName }
        \cup { [ZeroHubName EXCEPT !.hubNameData = one] : one \in SampleBytes }

(***************************************************************************)
(* Hub Alias                                                               *)
(***************************************************************************)

HubAlias ==
    [ hubAliasData : SampleBytes ]

EncodeHubAlias(message) ==
    EncodeUIntLE(Len(message.hubAliasData), 2)
        \o message.hubAliasData

DecodeHubAlias(bytes) ==
    LET hubAliasLength == ReadUIntLE(bytes, 2) IN IF ~hubAliasLength.ok THEN Fail ELSE
    LET hubAliasData == ReadBytes(hubAliasLength.rest, hubAliasLength.value) IN IF ~hubAliasData.ok THEN Fail ELSE
    Ok([ hubAliasData |-> hubAliasData.value ], hubAliasData.rest)

ZeroHubAlias ==
    [ hubAliasData |-> << >> ]

(* Hub Alias at zero, then each field in turn at the values it is checked at *)
CheckedHubAlias ==
    { ZeroHubAlias }
        \cup { [ZeroHubAlias EXCEPT !.hubAliasData = one] : one \in SampleBytes }

(***************************************************************************)
(* Security Exchange                                                       *)
(***************************************************************************)

SecurityExchange ==
    [ securityExchangeData : SampleBytes ]

EncodeSecurityExchange(message) ==
    EncodeUIntLE(Len(message.securityExchangeData), 2)
        \o message.securityExchangeData

DecodeSecurityExchange(bytes) ==
    LET securityExchangeLength == ReadUIntLE(bytes, 2) IN IF ~securityExchangeLength.ok THEN Fail ELSE
    LET securityExchangeData == ReadBytes(securityExchangeLength.rest, securityExchangeLength.value) IN IF ~securityExchangeData.ok THEN Fail ELSE
    Ok([ securityExchangeData |-> securityExchangeData.value ], securityExchangeData.rest)

ZeroSecurityExchange ==
    [ securityExchangeData |-> << >> ]

(* Security Exchange at zero, then each field in turn at the values it is checked at *)
CheckedSecurityExchange ==
    { ZeroSecurityExchange }
        \cup { [ZeroSecurityExchange EXCEPT !.securityExchangeData = one] : one \in SampleBytes }

(***************************************************************************)
(* Strategy Security Id                                                    *)
(***************************************************************************)

StrategySecurityId ==
    [ strategySecurityIdData : SampleBytes ]

EncodeStrategySecurityId(message) ==
    EncodeUIntLE(Len(message.strategySecurityIdData), 2)
        \o message.strategySecurityIdData

DecodeStrategySecurityId(bytes) ==
    LET strategySecurityIdLength == ReadUIntLE(bytes, 2) IN IF ~strategySecurityIdLength.ok THEN Fail ELSE
    LET strategySecurityIdData == ReadBytes(strategySecurityIdLength.rest, strategySecurityIdLength.value) IN IF ~strategySecurityIdData.ok THEN Fail ELSE
    Ok([ strategySecurityIdData |-> strategySecurityIdData.value ], strategySecurityIdData.rest)

ZeroStrategySecurityId ==
    [ strategySecurityIdData |-> << >> ]

(* Strategy Security Id at zero, then each field in turn at the values it is checked at *)
CheckedStrategySecurityId ==
    { ZeroStrategySecurityId }
        \cup { [ZeroStrategySecurityId EXCEPT !.strategySecurityIdData = one] : one \in SampleBytes }

(***************************************************************************)
(* Physical Code                                                           *)
(***************************************************************************)

PhysicalCode ==
    [ physicalCodeData : SampleBytes ]

EncodePhysicalCode(message) ==
    EncodeUIntLE(Len(message.physicalCodeData), 2)
        \o message.physicalCodeData

DecodePhysicalCode(bytes) ==
    LET physicalCodeLength == ReadUIntLE(bytes, 2) IN IF ~physicalCodeLength.ok THEN Fail ELSE
    LET physicalCodeData == ReadBytes(physicalCodeLength.rest, physicalCodeLength.value) IN IF ~physicalCodeData.ok THEN Fail ELSE
    Ok([ physicalCodeData |-> physicalCodeData.value ], physicalCodeData.rest)

ZeroPhysicalCode ==
    [ physicalCodeData |-> << >> ]

(* Physical Code at zero, then each field in turn at the values it is checked at *)
CheckedPhysicalCode ==
    { ZeroPhysicalCode }
        \cup { [ZeroPhysicalCode EXCEPT !.physicalCodeData = one] : one \in SampleBytes }

(***************************************************************************)
(* Security Definition Report Strategy Message                             *)
(***************************************************************************)

SecurityDefinitionReportStrategyMessage ==
    [ securityReqId                     : Sample(4),
      securityResponseType              : Sample(1),
      securityResponseId                : Sample(4),
      marketTypeId                      : Sample(4),
      noRpts                            : Sample(4),
      listSeqNo                         : Sample(4),
      symbol                            : Sample(4),
      underlyingStrategySymbol          : Sample(4),
      maturityDate                      : Sample(2),
      securityTradingStatus             : Sample(1),
      securitySubType                   : Sample(2),
      exchangeSilo                      : Sample(1),
      transactTime                      : Sample(8),
      legDealsSuppressed                : Sample(1),
      incrementPrice                    : Sample(8),
      incrementQty                      : Sample(8),
      minPrice                          : Sample(8),
      maxPrice                          : Sample(8),
      numOfDecimalPrice                 : Sample(1),
      numOfDecimalQty                   : Sample(1),
      productId                         : Sample(4),
      baseNumLots                       : Sample(4),
      denominator                       : Sample(4),
      impliedType                       : Sample(1),
      offExchangeIncrementPriceOptional : Sample(8),
      offExchangeIncrementQtyOptional   : Sample(8),
      numOfDecimalStrikePrice           : Sample(1),
      numOfCyclesOptional               : Sample(2),
      lotSizeMultiplierOptional         : Sample(8),
      blockOnly                         : Sample(1),
      flexAllowed                       : Sample(1),
      gtAllowed                         : Sample(1),
      mifidRegulatedMarket              : Sample(1),
      stripType                         : Sample(2),
      hubId                             : Sample(4),
      overrideBlockMin                  : Sample(1),
      testMarketIndicator               : Sample(1),
      screenTickValue                   : Sample(8),
      blockTickValue                    : Sample(8),
      blockDetailsGroups                : BlockDetailsGroups,
      securityAltIdGroups               : SecurityAltIdGroups,
      reportStrategyLegsGroups          : ReportStrategyLegsGroups,
      securityId                        : SecurityId,
      unitOfMeasure                     : UnitOfMeasure,
      priceDenomination                 : PriceDenomination,
      clearedAlias                      : ClearedAlias,
      securityDesc                      : SecurityDesc,
      priceUnit                         : PriceUnit,
      stripName                         : StripName,
      hubName                           : HubName,
      hubAlias                          : HubAlias,
      securityExchange                  : SecurityExchange,
      strategySecurityId                : StrategySecurityId,
      physicalCode                      : PhysicalCode ]

EncodeSecurityDefinitionReportStrategyMessage(message) ==
    message.securityReqId
        \o message.securityResponseType
        \o message.securityResponseId
        \o message.marketTypeId
        \o message.noRpts
        \o message.listSeqNo
        \o message.symbol
        \o message.underlyingStrategySymbol
        \o message.maturityDate
        \o message.securityTradingStatus
        \o message.securitySubType
        \o message.exchangeSilo
        \o message.transactTime
        \o message.legDealsSuppressed
        \o message.incrementPrice
        \o message.incrementQty
        \o message.minPrice
        \o message.maxPrice
        \o message.numOfDecimalPrice
        \o message.numOfDecimalQty
        \o message.productId
        \o message.baseNumLots
        \o message.denominator
        \o message.impliedType
        \o message.offExchangeIncrementPriceOptional
        \o message.offExchangeIncrementQtyOptional
        \o message.numOfDecimalStrikePrice
        \o message.numOfCyclesOptional
        \o message.lotSizeMultiplierOptional
        \o message.blockOnly
        \o message.flexAllowed
        \o message.gtAllowed
        \o message.mifidRegulatedMarket
        \o message.stripType
        \o message.hubId
        \o message.overrideBlockMin
        \o message.testMarketIndicator
        \o message.screenTickValue
        \o message.blockTickValue
        \o EncodeBlockDetailsGroups(message.blockDetailsGroups)
        \o EncodeSecurityAltIdGroups(message.securityAltIdGroups)
        \o EncodeReportStrategyLegsGroups(message.reportStrategyLegsGroups)
        \o EncodeSecurityId(message.securityId)
        \o EncodeUnitOfMeasure(message.unitOfMeasure)
        \o EncodePriceDenomination(message.priceDenomination)
        \o EncodeClearedAlias(message.clearedAlias)
        \o EncodeSecurityDesc(message.securityDesc)
        \o EncodePriceUnit(message.priceUnit)
        \o EncodeStripName(message.stripName)
        \o EncodeHubName(message.hubName)
        \o EncodeHubAlias(message.hubAlias)
        \o EncodeSecurityExchange(message.securityExchange)
        \o EncodeStrategySecurityId(message.strategySecurityId)
        \o EncodePhysicalCode(message.physicalCode)

DecodeSecurityDefinitionReportStrategyMessage(bytes) ==
    LET securityReqId == ReadBytes(bytes, 4) IN IF ~securityReqId.ok THEN Fail ELSE
    LET securityResponseType == ReadBytes(securityReqId.rest, 1) IN IF ~securityResponseType.ok THEN Fail ELSE
    LET securityResponseId == ReadBytes(securityResponseType.rest, 4) IN IF ~securityResponseId.ok THEN Fail ELSE
    LET marketTypeId == ReadBytes(securityResponseId.rest, 4) IN IF ~marketTypeId.ok THEN Fail ELSE
    LET noRpts == ReadBytes(marketTypeId.rest, 4) IN IF ~noRpts.ok THEN Fail ELSE
    LET listSeqNo == ReadBytes(noRpts.rest, 4) IN IF ~listSeqNo.ok THEN Fail ELSE
    LET symbol == ReadBytes(listSeqNo.rest, 4) IN IF ~symbol.ok THEN Fail ELSE
    LET underlyingStrategySymbol == ReadBytes(symbol.rest, 4) IN IF ~underlyingStrategySymbol.ok THEN Fail ELSE
    LET maturityDate == ReadBytes(underlyingStrategySymbol.rest, 2) IN IF ~maturityDate.ok THEN Fail ELSE
    LET securityTradingStatus == ReadBytes(maturityDate.rest, 1) IN IF ~securityTradingStatus.ok THEN Fail ELSE
    LET securitySubType == ReadBytes(securityTradingStatus.rest, 2) IN IF ~securitySubType.ok THEN Fail ELSE
    LET exchangeSilo == ReadBytes(securitySubType.rest, 1) IN IF ~exchangeSilo.ok THEN Fail ELSE
    LET transactTime == ReadBytes(exchangeSilo.rest, 8) IN IF ~transactTime.ok THEN Fail ELSE
    LET legDealsSuppressed == ReadBytes(transactTime.rest, 1) IN IF ~legDealsSuppressed.ok THEN Fail ELSE
    LET incrementPrice == ReadBytes(legDealsSuppressed.rest, 8) IN IF ~incrementPrice.ok THEN Fail ELSE
    LET incrementQty == ReadBytes(incrementPrice.rest, 8) IN IF ~incrementQty.ok THEN Fail ELSE
    LET minPrice == ReadBytes(incrementQty.rest, 8) IN IF ~minPrice.ok THEN Fail ELSE
    LET maxPrice == ReadBytes(minPrice.rest, 8) IN IF ~maxPrice.ok THEN Fail ELSE
    LET numOfDecimalPrice == ReadBytes(maxPrice.rest, 1) IN IF ~numOfDecimalPrice.ok THEN Fail ELSE
    LET numOfDecimalQty == ReadBytes(numOfDecimalPrice.rest, 1) IN IF ~numOfDecimalQty.ok THEN Fail ELSE
    LET productId == ReadBytes(numOfDecimalQty.rest, 4) IN IF ~productId.ok THEN Fail ELSE
    LET baseNumLots == ReadBytes(productId.rest, 4) IN IF ~baseNumLots.ok THEN Fail ELSE
    LET denominator == ReadBytes(baseNumLots.rest, 4) IN IF ~denominator.ok THEN Fail ELSE
    LET impliedType == ReadBytes(denominator.rest, 1) IN IF ~impliedType.ok THEN Fail ELSE
    LET offExchangeIncrementPriceOptional == ReadBytes(impliedType.rest, 8) IN IF ~offExchangeIncrementPriceOptional.ok THEN Fail ELSE
    LET offExchangeIncrementQtyOptional == ReadBytes(offExchangeIncrementPriceOptional.rest, 8) IN IF ~offExchangeIncrementQtyOptional.ok THEN Fail ELSE
    LET numOfDecimalStrikePrice == ReadBytes(offExchangeIncrementQtyOptional.rest, 1) IN IF ~numOfDecimalStrikePrice.ok THEN Fail ELSE
    LET numOfCyclesOptional == ReadBytes(numOfDecimalStrikePrice.rest, 2) IN IF ~numOfCyclesOptional.ok THEN Fail ELSE
    LET lotSizeMultiplierOptional == ReadBytes(numOfCyclesOptional.rest, 8) IN IF ~lotSizeMultiplierOptional.ok THEN Fail ELSE
    LET blockOnly == ReadBytes(lotSizeMultiplierOptional.rest, 1) IN IF ~blockOnly.ok THEN Fail ELSE
    LET flexAllowed == ReadBytes(blockOnly.rest, 1) IN IF ~flexAllowed.ok THEN Fail ELSE
    LET gtAllowed == ReadBytes(flexAllowed.rest, 1) IN IF ~gtAllowed.ok THEN Fail ELSE
    LET mifidRegulatedMarket == ReadBytes(gtAllowed.rest, 1) IN IF ~mifidRegulatedMarket.ok THEN Fail ELSE
    LET stripType == ReadBytes(mifidRegulatedMarket.rest, 2) IN IF ~stripType.ok THEN Fail ELSE
    LET hubId == ReadBytes(stripType.rest, 4) IN IF ~hubId.ok THEN Fail ELSE
    LET overrideBlockMin == ReadBytes(hubId.rest, 1) IN IF ~overrideBlockMin.ok THEN Fail ELSE
    LET testMarketIndicator == ReadBytes(overrideBlockMin.rest, 1) IN IF ~testMarketIndicator.ok THEN Fail ELSE
    LET screenTickValue == ReadBytes(testMarketIndicator.rest, 8) IN IF ~screenTickValue.ok THEN Fail ELSE
    LET blockTickValue == ReadBytes(screenTickValue.rest, 8) IN IF ~blockTickValue.ok THEN Fail ELSE
    LET blockDetailsGroups == DecodeBlockDetailsGroups(blockTickValue.rest) IN IF ~blockDetailsGroups.ok THEN Fail ELSE
    LET securityAltIdGroups == DecodeSecurityAltIdGroups(blockDetailsGroups.rest) IN IF ~securityAltIdGroups.ok THEN Fail ELSE
    LET reportStrategyLegsGroups == DecodeReportStrategyLegsGroups(securityAltIdGroups.rest) IN IF ~reportStrategyLegsGroups.ok THEN Fail ELSE
    LET securityId == DecodeSecurityId(reportStrategyLegsGroups.rest) IN IF ~securityId.ok THEN Fail ELSE
    LET unitOfMeasure == DecodeUnitOfMeasure(securityId.rest) IN IF ~unitOfMeasure.ok THEN Fail ELSE
    LET priceDenomination == DecodePriceDenomination(unitOfMeasure.rest) IN IF ~priceDenomination.ok THEN Fail ELSE
    LET clearedAlias == DecodeClearedAlias(priceDenomination.rest) IN IF ~clearedAlias.ok THEN Fail ELSE
    LET securityDesc == DecodeSecurityDesc(clearedAlias.rest) IN IF ~securityDesc.ok THEN Fail ELSE
    LET priceUnit == DecodePriceUnit(securityDesc.rest) IN IF ~priceUnit.ok THEN Fail ELSE
    LET stripName == DecodeStripName(priceUnit.rest) IN IF ~stripName.ok THEN Fail ELSE
    LET hubName == DecodeHubName(stripName.rest) IN IF ~hubName.ok THEN Fail ELSE
    LET hubAlias == DecodeHubAlias(hubName.rest) IN IF ~hubAlias.ok THEN Fail ELSE
    LET securityExchange == DecodeSecurityExchange(hubAlias.rest) IN IF ~securityExchange.ok THEN Fail ELSE
    LET strategySecurityId == DecodeStrategySecurityId(securityExchange.rest) IN IF ~strategySecurityId.ok THEN Fail ELSE
    LET physicalCode == DecodePhysicalCode(strategySecurityId.rest) IN IF ~physicalCode.ok THEN Fail ELSE
    Ok([ securityReqId                     |-> securityReqId.value,
         securityResponseType              |-> securityResponseType.value,
         securityResponseId                |-> securityResponseId.value,
         marketTypeId                      |-> marketTypeId.value,
         noRpts                            |-> noRpts.value,
         listSeqNo                         |-> listSeqNo.value,
         symbol                            |-> symbol.value,
         underlyingStrategySymbol          |-> underlyingStrategySymbol.value,
         maturityDate                      |-> maturityDate.value,
         securityTradingStatus             |-> securityTradingStatus.value,
         securitySubType                   |-> securitySubType.value,
         exchangeSilo                      |-> exchangeSilo.value,
         transactTime                      |-> transactTime.value,
         legDealsSuppressed                |-> legDealsSuppressed.value,
         incrementPrice                    |-> incrementPrice.value,
         incrementQty                      |-> incrementQty.value,
         minPrice                          |-> minPrice.value,
         maxPrice                          |-> maxPrice.value,
         numOfDecimalPrice                 |-> numOfDecimalPrice.value,
         numOfDecimalQty                   |-> numOfDecimalQty.value,
         productId                         |-> productId.value,
         baseNumLots                       |-> baseNumLots.value,
         denominator                       |-> denominator.value,
         impliedType                       |-> impliedType.value,
         offExchangeIncrementPriceOptional |-> offExchangeIncrementPriceOptional.value,
         offExchangeIncrementQtyOptional   |-> offExchangeIncrementQtyOptional.value,
         numOfDecimalStrikePrice           |-> numOfDecimalStrikePrice.value,
         numOfCyclesOptional               |-> numOfCyclesOptional.value,
         lotSizeMultiplierOptional         |-> lotSizeMultiplierOptional.value,
         blockOnly                         |-> blockOnly.value,
         flexAllowed                       |-> flexAllowed.value,
         gtAllowed                         |-> gtAllowed.value,
         mifidRegulatedMarket              |-> mifidRegulatedMarket.value,
         stripType                         |-> stripType.value,
         hubId                             |-> hubId.value,
         overrideBlockMin                  |-> overrideBlockMin.value,
         testMarketIndicator               |-> testMarketIndicator.value,
         screenTickValue                   |-> screenTickValue.value,
         blockTickValue                    |-> blockTickValue.value,
         blockDetailsGroups                |-> blockDetailsGroups.value,
         securityAltIdGroups               |-> securityAltIdGroups.value,
         reportStrategyLegsGroups          |-> reportStrategyLegsGroups.value,
         securityId                        |-> securityId.value,
         unitOfMeasure                     |-> unitOfMeasure.value,
         priceDenomination                 |-> priceDenomination.value,
         clearedAlias                      |-> clearedAlias.value,
         securityDesc                      |-> securityDesc.value,
         priceUnit                         |-> priceUnit.value,
         stripName                         |-> stripName.value,
         hubName                           |-> hubName.value,
         hubAlias                          |-> hubAlias.value,
         securityExchange                  |-> securityExchange.value,
         strategySecurityId                |-> strategySecurityId.value,
         physicalCode                      |-> physicalCode.value ], physicalCode.rest)

ZeroSecurityDefinitionReportStrategyMessage ==
    [ securityReqId                     |-> [i \in 1 .. 4 |-> 0],
      securityResponseType              |-> [i \in 1 .. 1 |-> 0],
      securityResponseId                |-> [i \in 1 .. 4 |-> 0],
      marketTypeId                      |-> [i \in 1 .. 4 |-> 0],
      noRpts                            |-> [i \in 1 .. 4 |-> 0],
      listSeqNo                         |-> [i \in 1 .. 4 |-> 0],
      symbol                            |-> [i \in 1 .. 4 |-> 0],
      underlyingStrategySymbol          |-> [i \in 1 .. 4 |-> 0],
      maturityDate                      |-> [i \in 1 .. 2 |-> 0],
      securityTradingStatus             |-> [i \in 1 .. 1 |-> 0],
      securitySubType                   |-> [i \in 1 .. 2 |-> 0],
      exchangeSilo                      |-> [i \in 1 .. 1 |-> 0],
      transactTime                      |-> [i \in 1 .. 8 |-> 0],
      legDealsSuppressed                |-> [i \in 1 .. 1 |-> 0],
      incrementPrice                    |-> [i \in 1 .. 8 |-> 0],
      incrementQty                      |-> [i \in 1 .. 8 |-> 0],
      minPrice                          |-> [i \in 1 .. 8 |-> 0],
      maxPrice                          |-> [i \in 1 .. 8 |-> 0],
      numOfDecimalPrice                 |-> [i \in 1 .. 1 |-> 0],
      numOfDecimalQty                   |-> [i \in 1 .. 1 |-> 0],
      productId                         |-> [i \in 1 .. 4 |-> 0],
      baseNumLots                       |-> [i \in 1 .. 4 |-> 0],
      denominator                       |-> [i \in 1 .. 4 |-> 0],
      impliedType                       |-> [i \in 1 .. 1 |-> 0],
      offExchangeIncrementPriceOptional |-> [i \in 1 .. 8 |-> 0],
      offExchangeIncrementQtyOptional   |-> [i \in 1 .. 8 |-> 0],
      numOfDecimalStrikePrice           |-> [i \in 1 .. 1 |-> 0],
      numOfCyclesOptional               |-> [i \in 1 .. 2 |-> 0],
      lotSizeMultiplierOptional         |-> [i \in 1 .. 8 |-> 0],
      blockOnly                         |-> [i \in 1 .. 1 |-> 0],
      flexAllowed                       |-> [i \in 1 .. 1 |-> 0],
      gtAllowed                         |-> [i \in 1 .. 1 |-> 0],
      mifidRegulatedMarket              |-> [i \in 1 .. 1 |-> 0],
      stripType                         |-> [i \in 1 .. 2 |-> 0],
      hubId                             |-> [i \in 1 .. 4 |-> 0],
      overrideBlockMin                  |-> [i \in 1 .. 1 |-> 0],
      testMarketIndicator               |-> [i \in 1 .. 1 |-> 0],
      screenTickValue                   |-> [i \in 1 .. 8 |-> 0],
      blockTickValue                    |-> [i \in 1 .. 8 |-> 0],
      blockDetailsGroups                |-> ZeroBlockDetailsGroups,
      securityAltIdGroups               |-> ZeroSecurityAltIdGroups,
      reportStrategyLegsGroups          |-> ZeroReportStrategyLegsGroups,
      securityId                        |-> ZeroSecurityId,
      unitOfMeasure                     |-> ZeroUnitOfMeasure,
      priceDenomination                 |-> ZeroPriceDenomination,
      clearedAlias                      |-> ZeroClearedAlias,
      securityDesc                      |-> ZeroSecurityDesc,
      priceUnit                         |-> ZeroPriceUnit,
      stripName                         |-> ZeroStripName,
      hubName                           |-> ZeroHubName,
      hubAlias                          |-> ZeroHubAlias,
      securityExchange                  |-> ZeroSecurityExchange,
      strategySecurityId                |-> ZeroStrategySecurityId,
      physicalCode                      |-> ZeroPhysicalCode ]

(* Security Definition Report Strategy Message at zero, then each field in turn at the values it is checked at *)
CheckedSecurityDefinitionReportStrategyMessage ==
    { ZeroSecurityDefinitionReportStrategyMessage }
        \cup { [ZeroSecurityDefinitionReportStrategyMessage EXCEPT !.securityReqId = one] : one \in Sample(4) }
        \cup { [ZeroSecurityDefinitionReportStrategyMessage EXCEPT !.securityResponseType = one] : one \in Sample(1) }
        \cup { [ZeroSecurityDefinitionReportStrategyMessage EXCEPT !.securityResponseId = one] : one \in Sample(4) }
        \cup { [ZeroSecurityDefinitionReportStrategyMessage EXCEPT !.marketTypeId = one] : one \in Sample(4) }
        \cup { [ZeroSecurityDefinitionReportStrategyMessage EXCEPT !.noRpts = one] : one \in Sample(4) }
        \cup { [ZeroSecurityDefinitionReportStrategyMessage EXCEPT !.listSeqNo = one] : one \in Sample(4) }
        \cup { [ZeroSecurityDefinitionReportStrategyMessage EXCEPT !.symbol = one] : one \in Sample(4) }
        \cup { [ZeroSecurityDefinitionReportStrategyMessage EXCEPT !.underlyingStrategySymbol = one] : one \in Sample(4) }
        \cup { [ZeroSecurityDefinitionReportStrategyMessage EXCEPT !.maturityDate = one] : one \in Sample(2) }
        \cup { [ZeroSecurityDefinitionReportStrategyMessage EXCEPT !.securityTradingStatus = one] : one \in Sample(1) }
        \cup { [ZeroSecurityDefinitionReportStrategyMessage EXCEPT !.securitySubType = one] : one \in Sample(2) }
        \cup { [ZeroSecurityDefinitionReportStrategyMessage EXCEPT !.exchangeSilo = one] : one \in Sample(1) }
        \cup { [ZeroSecurityDefinitionReportStrategyMessage EXCEPT !.transactTime = one] : one \in Sample(8) }
        \cup { [ZeroSecurityDefinitionReportStrategyMessage EXCEPT !.legDealsSuppressed = one] : one \in Sample(1) }
        \cup { [ZeroSecurityDefinitionReportStrategyMessage EXCEPT !.incrementPrice = one] : one \in Sample(8) }
        \cup { [ZeroSecurityDefinitionReportStrategyMessage EXCEPT !.incrementQty = one] : one \in Sample(8) }
        \cup { [ZeroSecurityDefinitionReportStrategyMessage EXCEPT !.minPrice = one] : one \in Sample(8) }
        \cup { [ZeroSecurityDefinitionReportStrategyMessage EXCEPT !.maxPrice = one] : one \in Sample(8) }
        \cup { [ZeroSecurityDefinitionReportStrategyMessage EXCEPT !.numOfDecimalPrice = one] : one \in Sample(1) }
        \cup { [ZeroSecurityDefinitionReportStrategyMessage EXCEPT !.numOfDecimalQty = one] : one \in Sample(1) }
        \cup { [ZeroSecurityDefinitionReportStrategyMessage EXCEPT !.productId = one] : one \in Sample(4) }
        \cup { [ZeroSecurityDefinitionReportStrategyMessage EXCEPT !.baseNumLots = one] : one \in Sample(4) }
        \cup { [ZeroSecurityDefinitionReportStrategyMessage EXCEPT !.denominator = one] : one \in Sample(4) }
        \cup { [ZeroSecurityDefinitionReportStrategyMessage EXCEPT !.impliedType = one] : one \in Sample(1) }
        \cup { [ZeroSecurityDefinitionReportStrategyMessage EXCEPT !.offExchangeIncrementPriceOptional = one] : one \in Sample(8) }
        \cup { [ZeroSecurityDefinitionReportStrategyMessage EXCEPT !.offExchangeIncrementQtyOptional = one] : one \in Sample(8) }
        \cup { [ZeroSecurityDefinitionReportStrategyMessage EXCEPT !.numOfDecimalStrikePrice = one] : one \in Sample(1) }
        \cup { [ZeroSecurityDefinitionReportStrategyMessage EXCEPT !.numOfCyclesOptional = one] : one \in Sample(2) }
        \cup { [ZeroSecurityDefinitionReportStrategyMessage EXCEPT !.lotSizeMultiplierOptional = one] : one \in Sample(8) }
        \cup { [ZeroSecurityDefinitionReportStrategyMessage EXCEPT !.blockOnly = one] : one \in Sample(1) }
        \cup { [ZeroSecurityDefinitionReportStrategyMessage EXCEPT !.flexAllowed = one] : one \in Sample(1) }
        \cup { [ZeroSecurityDefinitionReportStrategyMessage EXCEPT !.gtAllowed = one] : one \in Sample(1) }
        \cup { [ZeroSecurityDefinitionReportStrategyMessage EXCEPT !.mifidRegulatedMarket = one] : one \in Sample(1) }
        \cup { [ZeroSecurityDefinitionReportStrategyMessage EXCEPT !.stripType = one] : one \in Sample(2) }
        \cup { [ZeroSecurityDefinitionReportStrategyMessage EXCEPT !.hubId = one] : one \in Sample(4) }
        \cup { [ZeroSecurityDefinitionReportStrategyMessage EXCEPT !.overrideBlockMin = one] : one \in Sample(1) }
        \cup { [ZeroSecurityDefinitionReportStrategyMessage EXCEPT !.testMarketIndicator = one] : one \in Sample(1) }
        \cup { [ZeroSecurityDefinitionReportStrategyMessage EXCEPT !.screenTickValue = one] : one \in Sample(8) }
        \cup { [ZeroSecurityDefinitionReportStrategyMessage EXCEPT !.blockTickValue = one] : one \in Sample(8) }
        \cup { [ZeroSecurityDefinitionReportStrategyMessage EXCEPT !.blockDetailsGroups = one] : one \in CheckedBlockDetailsGroups }
        \cup { [ZeroSecurityDefinitionReportStrategyMessage EXCEPT !.securityAltIdGroups = one] : one \in CheckedSecurityAltIdGroups }
        \cup { [ZeroSecurityDefinitionReportStrategyMessage EXCEPT !.reportStrategyLegsGroups = one] : one \in CheckedReportStrategyLegsGroups }
        \cup { [ZeroSecurityDefinitionReportStrategyMessage EXCEPT !.securityId = one] : one \in CheckedSecurityId }
        \cup { [ZeroSecurityDefinitionReportStrategyMessage EXCEPT !.unitOfMeasure = one] : one \in CheckedUnitOfMeasure }
        \cup { [ZeroSecurityDefinitionReportStrategyMessage EXCEPT !.priceDenomination = one] : one \in CheckedPriceDenomination }
        \cup { [ZeroSecurityDefinitionReportStrategyMessage EXCEPT !.clearedAlias = one] : one \in CheckedClearedAlias }
        \cup { [ZeroSecurityDefinitionReportStrategyMessage EXCEPT !.securityDesc = one] : one \in CheckedSecurityDesc }
        \cup { [ZeroSecurityDefinitionReportStrategyMessage EXCEPT !.priceUnit = one] : one \in CheckedPriceUnit }
        \cup { [ZeroSecurityDefinitionReportStrategyMessage EXCEPT !.stripName = one] : one \in CheckedStripName }
        \cup { [ZeroSecurityDefinitionReportStrategyMessage EXCEPT !.hubName = one] : one \in CheckedHubName }
        \cup { [ZeroSecurityDefinitionReportStrategyMessage EXCEPT !.hubAlias = one] : one \in CheckedHubAlias }
        \cup { [ZeroSecurityDefinitionReportStrategyMessage EXCEPT !.securityExchange = one] : one \in CheckedSecurityExchange }
        \cup { [ZeroSecurityDefinitionReportStrategyMessage EXCEPT !.strategySecurityId = one] : one \in CheckedStrategySecurityId }
        \cup { [ZeroSecurityDefinitionReportStrategyMessage EXCEPT !.physicalCode = one] : one \in CheckedPhysicalCode }

(***************************************************************************)
(* Block Details Group: 12 bytes                                           *)
(***************************************************************************)

BlockDetailsGroup2 ==
    [ blockDetailsBlockType : Sample(1),
      blockDetailsTradeType : Sample(3),
      blockDetailsMinQty    : Sample(8) ]

EncodeBlockDetailsGroup2(message) ==
    message.blockDetailsBlockType
        \o message.blockDetailsTradeType
        \o message.blockDetailsMinQty

DecodeBlockDetailsGroup2(bytes) ==
    LET blockDetailsBlockType == ReadBytes(bytes, 1) IN IF ~blockDetailsBlockType.ok THEN Fail ELSE
    LET blockDetailsTradeType == ReadBytes(blockDetailsBlockType.rest, 3) IN IF ~blockDetailsTradeType.ok THEN Fail ELSE
    LET blockDetailsMinQty == ReadBytes(blockDetailsTradeType.rest, 8) IN IF ~blockDetailsMinQty.ok THEN Fail ELSE
    Ok([ blockDetailsBlockType |-> blockDetailsBlockType.value,
         blockDetailsTradeType |-> blockDetailsTradeType.value,
         blockDetailsMinQty    |-> blockDetailsMinQty.value ], blockDetailsMinQty.rest)

ZeroBlockDetailsGroup2 ==
    [ blockDetailsBlockType |-> [i \in 1 .. 1 |-> 0],
      blockDetailsTradeType |-> [i \in 1 .. 3 |-> 0],
      blockDetailsMinQty    |-> [i \in 1 .. 8 |-> 0] ]

(* Block Details Group at zero, then each field in turn at the values it is checked at *)
CheckedBlockDetailsGroup2 ==
    { ZeroBlockDetailsGroup2 }
        \cup { [ZeroBlockDetailsGroup2 EXCEPT !.blockDetailsBlockType = one] : one \in Sample(1) }
        \cup { [ZeroBlockDetailsGroup2 EXCEPT !.blockDetailsTradeType = one] : one \in Sample(3) }
        \cup { [ZeroBlockDetailsGroup2 EXCEPT !.blockDetailsMinQty = one] : one \in Sample(8) }

(* A run of Block Details Group, written one after another *)
RECURSIVE EncodeBlockDetailsGroup2List(_)
EncodeBlockDetailsGroup2List(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeBlockDetailsGroup2(Head(messages)) \o EncodeBlockDetailsGroup2List(Tail(messages))

(* As many Block Details Group as the field that counts them says *)
RECURSIVE ReadBlockDetailsGroup2List(_, _)
ReadBlockDetailsGroup2List(bytes, count) ==
    IF count = 0
    THEN Ok(<< >>, bytes)
    ELSE LET one == DecodeBlockDetailsGroup2(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadBlockDetailsGroup2List(one.rest, count - 1)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Block Details Group of each kind, for the lists that carry them *)
OneBlockDetailsGroup2 == { ZeroBlockDetailsGroup2 }

(***************************************************************************)
(* Block Details Groups                                                    *)
(***************************************************************************)

BlockDetailsGroups2 ==
    [ blockLength       : Sample(2),
      blockDetailsGroup : SampleLists(OneBlockDetailsGroup2) ]

EncodeBlockDetailsGroups2(message) ==
    message.blockLength
        \o EncodeUIntLE(Len(message.blockDetailsGroup), 2)
        \o EncodeBlockDetailsGroup2List(message.blockDetailsGroup)

DecodeBlockDetailsGroups2(bytes) ==
    LET blockLength == ReadBytes(bytes, 2) IN IF ~blockLength.ok THEN Fail ELSE
    LET numInGroup == ReadUIntLE(blockLength.rest, 2) IN IF ~numInGroup.ok THEN Fail ELSE
    LET blockDetailsGroup == ReadBlockDetailsGroup2List(numInGroup.rest, numInGroup.value) IN IF ~blockDetailsGroup.ok THEN Fail ELSE
    Ok([ blockLength       |-> blockLength.value,
         blockDetailsGroup |-> blockDetailsGroup.value ], blockDetailsGroup.rest)

ZeroBlockDetailsGroups2 ==
    [ blockLength       |-> [i \in 1 .. 2 |-> 0],
      blockDetailsGroup |-> << >> ]

(* Block Details Groups at zero, then each field in turn at the values it is checked at *)
CheckedBlockDetailsGroups2 ==
    { ZeroBlockDetailsGroups2 }
        \cup { [ZeroBlockDetailsGroups2 EXCEPT !.blockLength = one] : one \in Sample(2) }
        \cup { [ZeroBlockDetailsGroups2 EXCEPT !.blockDetailsGroup = one] : one \in SampleLists(OneBlockDetailsGroup2) }

(***************************************************************************)
(* Security Alt Id Group: 33 bytes                                         *)
(***************************************************************************)

SecurityAltIdGroup2 ==
    [ securityAltId       : Sample(30),
      securityAltIdSource : Sample(3) ]

EncodeSecurityAltIdGroup2(message) ==
    message.securityAltId
        \o message.securityAltIdSource

DecodeSecurityAltIdGroup2(bytes) ==
    LET securityAltId == ReadBytes(bytes, 30) IN IF ~securityAltId.ok THEN Fail ELSE
    LET securityAltIdSource == ReadBytes(securityAltId.rest, 3) IN IF ~securityAltIdSource.ok THEN Fail ELSE
    Ok([ securityAltId       |-> securityAltId.value,
         securityAltIdSource |-> securityAltIdSource.value ], securityAltIdSource.rest)

ZeroSecurityAltIdGroup2 ==
    [ securityAltId       |-> [i \in 1 .. 30 |-> 0],
      securityAltIdSource |-> [i \in 1 .. 3 |-> 0] ]

(* Security Alt Id Group at zero, then each field in turn at the values it is checked at *)
CheckedSecurityAltIdGroup2 ==
    { ZeroSecurityAltIdGroup2 }
        \cup { [ZeroSecurityAltIdGroup2 EXCEPT !.securityAltId = one] : one \in Sample(30) }
        \cup { [ZeroSecurityAltIdGroup2 EXCEPT !.securityAltIdSource = one] : one \in Sample(3) }

(* A run of Security Alt Id Group, written one after another *)
RECURSIVE EncodeSecurityAltIdGroup2List(_)
EncodeSecurityAltIdGroup2List(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeSecurityAltIdGroup2(Head(messages)) \o EncodeSecurityAltIdGroup2List(Tail(messages))

(* As many Security Alt Id Group as the field that counts them says *)
RECURSIVE ReadSecurityAltIdGroup2List(_, _)
ReadSecurityAltIdGroup2List(bytes, count) ==
    IF count = 0
    THEN Ok(<< >>, bytes)
    ELSE LET one == DecodeSecurityAltIdGroup2(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadSecurityAltIdGroup2List(one.rest, count - 1)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Security Alt Id Group of each kind, for the lists that carry them *)
OneSecurityAltIdGroup2 == { ZeroSecurityAltIdGroup2 }

(***************************************************************************)
(* Security Alt Id Groups                                                  *)
(***************************************************************************)

SecurityAltIdGroups2 ==
    [ blockLength        : Sample(2),
      securityAltIdGroup : SampleLists(OneSecurityAltIdGroup2) ]

EncodeSecurityAltIdGroups2(message) ==
    message.blockLength
        \o EncodeUIntLE(Len(message.securityAltIdGroup), 2)
        \o EncodeSecurityAltIdGroup2List(message.securityAltIdGroup)

DecodeSecurityAltIdGroups2(bytes) ==
    LET blockLength == ReadBytes(bytes, 2) IN IF ~blockLength.ok THEN Fail ELSE
    LET numInGroup == ReadUIntLE(blockLength.rest, 2) IN IF ~numInGroup.ok THEN Fail ELSE
    LET securityAltIdGroup == ReadSecurityAltIdGroup2List(numInGroup.rest, numInGroup.value) IN IF ~securityAltIdGroup.ok THEN Fail ELSE
    Ok([ blockLength        |-> blockLength.value,
         securityAltIdGroup |-> securityAltIdGroup.value ], securityAltIdGroup.rest)

ZeroSecurityAltIdGroups2 ==
    [ blockLength        |-> [i \in 1 .. 2 |-> 0],
      securityAltIdGroup |-> << >> ]

(* Security Alt Id Groups at zero, then each field in turn at the values it is checked at *)
CheckedSecurityAltIdGroups2 ==
    { ZeroSecurityAltIdGroups2 }
        \cup { [ZeroSecurityAltIdGroups2 EXCEPT !.blockLength = one] : one \in Sample(2) }
        \cup { [ZeroSecurityAltIdGroups2 EXCEPT !.securityAltIdGroup = one] : one \in SampleLists(OneSecurityAltIdGroup2) }

(***************************************************************************)
(* Security Id                                                             *)
(***************************************************************************)

SecurityId2 ==
    [ securityIdData : SampleBytes ]

EncodeSecurityId2(message) ==
    EncodeUIntLE(Len(message.securityIdData), 2)
        \o message.securityIdData

DecodeSecurityId2(bytes) ==
    LET securityIdLength == ReadUIntLE(bytes, 2) IN IF ~securityIdLength.ok THEN Fail ELSE
    LET securityIdData == ReadBytes(securityIdLength.rest, securityIdLength.value) IN IF ~securityIdData.ok THEN Fail ELSE
    Ok([ securityIdData |-> securityIdData.value ], securityIdData.rest)

ZeroSecurityId2 ==
    [ securityIdData |-> << >> ]

(* Security Id at zero, then each field in turn at the values it is checked at *)
CheckedSecurityId2 ==
    { ZeroSecurityId2 }
        \cup { [ZeroSecurityId2 EXCEPT !.securityIdData = one] : one \in SampleBytes }

(***************************************************************************)
(* Unit Of Measure                                                         *)
(***************************************************************************)

UnitOfMeasure2 ==
    [ unitOfMeasureData : SampleBytes ]

EncodeUnitOfMeasure2(message) ==
    EncodeUIntLE(Len(message.unitOfMeasureData), 2)
        \o message.unitOfMeasureData

DecodeUnitOfMeasure2(bytes) ==
    LET unitOfMeasureLength == ReadUIntLE(bytes, 2) IN IF ~unitOfMeasureLength.ok THEN Fail ELSE
    LET unitOfMeasureData == ReadBytes(unitOfMeasureLength.rest, unitOfMeasureLength.value) IN IF ~unitOfMeasureData.ok THEN Fail ELSE
    Ok([ unitOfMeasureData |-> unitOfMeasureData.value ], unitOfMeasureData.rest)

ZeroUnitOfMeasure2 ==
    [ unitOfMeasureData |-> << >> ]

(* Unit Of Measure at zero, then each field in turn at the values it is checked at *)
CheckedUnitOfMeasure2 ==
    { ZeroUnitOfMeasure2 }
        \cup { [ZeroUnitOfMeasure2 EXCEPT !.unitOfMeasureData = one] : one \in SampleBytes }

(***************************************************************************)
(* Price Denomination                                                      *)
(***************************************************************************)

PriceDenomination2 ==
    [ priceDenominationData : SampleBytes ]

EncodePriceDenomination2(message) ==
    EncodeUIntLE(Len(message.priceDenominationData), 2)
        \o message.priceDenominationData

DecodePriceDenomination2(bytes) ==
    LET priceDenominationLength == ReadUIntLE(bytes, 2) IN IF ~priceDenominationLength.ok THEN Fail ELSE
    LET priceDenominationData == ReadBytes(priceDenominationLength.rest, priceDenominationLength.value) IN IF ~priceDenominationData.ok THEN Fail ELSE
    Ok([ priceDenominationData |-> priceDenominationData.value ], priceDenominationData.rest)

ZeroPriceDenomination2 ==
    [ priceDenominationData |-> << >> ]

(* Price Denomination at zero, then each field in turn at the values it is checked at *)
CheckedPriceDenomination2 ==
    { ZeroPriceDenomination2 }
        \cup { [ZeroPriceDenomination2 EXCEPT !.priceDenominationData = one] : one \in SampleBytes }

(***************************************************************************)
(* Cleared Alias                                                           *)
(***************************************************************************)

ClearedAlias2 ==
    [ clearedAliasData : SampleBytes ]

EncodeClearedAlias2(message) ==
    EncodeUIntLE(Len(message.clearedAliasData), 2)
        \o message.clearedAliasData

DecodeClearedAlias2(bytes) ==
    LET clearedAliasLength == ReadUIntLE(bytes, 2) IN IF ~clearedAliasLength.ok THEN Fail ELSE
    LET clearedAliasData == ReadBytes(clearedAliasLength.rest, clearedAliasLength.value) IN IF ~clearedAliasData.ok THEN Fail ELSE
    Ok([ clearedAliasData |-> clearedAliasData.value ], clearedAliasData.rest)

ZeroClearedAlias2 ==
    [ clearedAliasData |-> << >> ]

(* Cleared Alias at zero, then each field in turn at the values it is checked at *)
CheckedClearedAlias2 ==
    { ZeroClearedAlias2 }
        \cup { [ZeroClearedAlias2 EXCEPT !.clearedAliasData = one] : one \in SampleBytes }

(***************************************************************************)
(* Security Desc                                                           *)
(***************************************************************************)

SecurityDesc2 ==
    [ securityDescData : SampleBytes ]

EncodeSecurityDesc2(message) ==
    EncodeUIntLE(Len(message.securityDescData), 2)
        \o message.securityDescData

DecodeSecurityDesc2(bytes) ==
    LET securityDescLength == ReadUIntLE(bytes, 2) IN IF ~securityDescLength.ok THEN Fail ELSE
    LET securityDescData == ReadBytes(securityDescLength.rest, securityDescLength.value) IN IF ~securityDescData.ok THEN Fail ELSE
    Ok([ securityDescData |-> securityDescData.value ], securityDescData.rest)

ZeroSecurityDesc2 ==
    [ securityDescData |-> << >> ]

(* Security Desc at zero, then each field in turn at the values it is checked at *)
CheckedSecurityDesc2 ==
    { ZeroSecurityDesc2 }
        \cup { [ZeroSecurityDesc2 EXCEPT !.securityDescData = one] : one \in SampleBytes }

(***************************************************************************)
(* Price Unit                                                              *)
(***************************************************************************)

PriceUnit2 ==
    [ priceUnitData : SampleBytes ]

EncodePriceUnit2(message) ==
    EncodeUIntLE(Len(message.priceUnitData), 2)
        \o message.priceUnitData

DecodePriceUnit2(bytes) ==
    LET priceUnitLength == ReadUIntLE(bytes, 2) IN IF ~priceUnitLength.ok THEN Fail ELSE
    LET priceUnitData == ReadBytes(priceUnitLength.rest, priceUnitLength.value) IN IF ~priceUnitData.ok THEN Fail ELSE
    Ok([ priceUnitData |-> priceUnitData.value ], priceUnitData.rest)

ZeroPriceUnit2 ==
    [ priceUnitData |-> << >> ]

(* Price Unit at zero, then each field in turn at the values it is checked at *)
CheckedPriceUnit2 ==
    { ZeroPriceUnit2 }
        \cup { [ZeroPriceUnit2 EXCEPT !.priceUnitData = one] : one \in SampleBytes }

(***************************************************************************)
(* Strip Name                                                              *)
(***************************************************************************)

StripName2 ==
    [ stripNameData : SampleBytes ]

EncodeStripName2(message) ==
    EncodeUIntLE(Len(message.stripNameData), 2)
        \o message.stripNameData

DecodeStripName2(bytes) ==
    LET stripNameLength == ReadUIntLE(bytes, 2) IN IF ~stripNameLength.ok THEN Fail ELSE
    LET stripNameData == ReadBytes(stripNameLength.rest, stripNameLength.value) IN IF ~stripNameData.ok THEN Fail ELSE
    Ok([ stripNameData |-> stripNameData.value ], stripNameData.rest)

ZeroStripName2 ==
    [ stripNameData |-> << >> ]

(* Strip Name at zero, then each field in turn at the values it is checked at *)
CheckedStripName2 ==
    { ZeroStripName2 }
        \cup { [ZeroStripName2 EXCEPT !.stripNameData = one] : one \in SampleBytes }

(***************************************************************************)
(* Hub Name                                                                *)
(***************************************************************************)

HubName2 ==
    [ hubNameData : SampleBytes ]

EncodeHubName2(message) ==
    EncodeUIntLE(Len(message.hubNameData), 2)
        \o message.hubNameData

DecodeHubName2(bytes) ==
    LET hubNameLength == ReadUIntLE(bytes, 2) IN IF ~hubNameLength.ok THEN Fail ELSE
    LET hubNameData == ReadBytes(hubNameLength.rest, hubNameLength.value) IN IF ~hubNameData.ok THEN Fail ELSE
    Ok([ hubNameData |-> hubNameData.value ], hubNameData.rest)

ZeroHubName2 ==
    [ hubNameData |-> << >> ]

(* Hub Name at zero, then each field in turn at the values it is checked at *)
CheckedHubName2 ==
    { ZeroHubName2 }
        \cup { [ZeroHubName2 EXCEPT !.hubNameData = one] : one \in SampleBytes }

(***************************************************************************)
(* Hub Alias                                                               *)
(***************************************************************************)

HubAlias2 ==
    [ hubAliasData : SampleBytes ]

EncodeHubAlias2(message) ==
    EncodeUIntLE(Len(message.hubAliasData), 2)
        \o message.hubAliasData

DecodeHubAlias2(bytes) ==
    LET hubAliasLength == ReadUIntLE(bytes, 2) IN IF ~hubAliasLength.ok THEN Fail ELSE
    LET hubAliasData == ReadBytes(hubAliasLength.rest, hubAliasLength.value) IN IF ~hubAliasData.ok THEN Fail ELSE
    Ok([ hubAliasData |-> hubAliasData.value ], hubAliasData.rest)

ZeroHubAlias2 ==
    [ hubAliasData |-> << >> ]

(* Hub Alias at zero, then each field in turn at the values it is checked at *)
CheckedHubAlias2 ==
    { ZeroHubAlias2 }
        \cup { [ZeroHubAlias2 EXCEPT !.hubAliasData = one] : one \in SampleBytes }

(***************************************************************************)
(* Security Exchange                                                       *)
(***************************************************************************)

SecurityExchange2 ==
    [ securityExchangeData : SampleBytes ]

EncodeSecurityExchange2(message) ==
    EncodeUIntLE(Len(message.securityExchangeData), 2)
        \o message.securityExchangeData

DecodeSecurityExchange2(bytes) ==
    LET securityExchangeLength == ReadUIntLE(bytes, 2) IN IF ~securityExchangeLength.ok THEN Fail ELSE
    LET securityExchangeData == ReadBytes(securityExchangeLength.rest, securityExchangeLength.value) IN IF ~securityExchangeData.ok THEN Fail ELSE
    Ok([ securityExchangeData |-> securityExchangeData.value ], securityExchangeData.rest)

ZeroSecurityExchange2 ==
    [ securityExchangeData |-> << >> ]

(* Security Exchange at zero, then each field in turn at the values it is checked at *)
CheckedSecurityExchange2 ==
    { ZeroSecurityExchange2 }
        \cup { [ZeroSecurityExchange2 EXCEPT !.securityExchangeData = one] : one \in SampleBytes }

(***************************************************************************)
(* Physical Code                                                           *)
(***************************************************************************)

PhysicalCode2 ==
    [ physicalCodeData : SampleBytes ]

EncodePhysicalCode2(message) ==
    EncodeUIntLE(Len(message.physicalCodeData), 2)
        \o message.physicalCodeData

DecodePhysicalCode2(bytes) ==
    LET physicalCodeLength == ReadUIntLE(bytes, 2) IN IF ~physicalCodeLength.ok THEN Fail ELSE
    LET physicalCodeData == ReadBytes(physicalCodeLength.rest, physicalCodeLength.value) IN IF ~physicalCodeData.ok THEN Fail ELSE
    Ok([ physicalCodeData |-> physicalCodeData.value ], physicalCodeData.rest)

ZeroPhysicalCode2 ==
    [ physicalCodeData |-> << >> ]

(* Physical Code at zero, then each field in turn at the values it is checked at *)
CheckedPhysicalCode2 ==
    { ZeroPhysicalCode2 }
        \cup { [ZeroPhysicalCode2 EXCEPT !.physicalCodeData = one] : one \in SampleBytes }

(***************************************************************************)
(* Home Exchange                                                           *)
(***************************************************************************)

HomeExchange ==
    [ homeExchangeData : SampleBytes ]

EncodeHomeExchange(message) ==
    EncodeUIntLE(Len(message.homeExchangeData), 2)
        \o message.homeExchangeData

DecodeHomeExchange(bytes) ==
    LET homeExchangeLength == ReadUIntLE(bytes, 2) IN IF ~homeExchangeLength.ok THEN Fail ELSE
    LET homeExchangeData == ReadBytes(homeExchangeLength.rest, homeExchangeLength.value) IN IF ~homeExchangeData.ok THEN Fail ELSE
    Ok([ homeExchangeData |-> homeExchangeData.value ], homeExchangeData.rest)

ZeroHomeExchange ==
    [ homeExchangeData |-> << >> ]

(* Home Exchange at zero, then each field in turn at the values it is checked at *)
CheckedHomeExchange ==
    { ZeroHomeExchange }
        \cup { [ZeroHomeExchange EXCEPT !.homeExchangeData = one] : one \in SampleBytes }

(***************************************************************************)
(* Security Definition Report Message                                      *)
(***************************************************************************)

SecurityDefinitionReportMessage ==
    [ securityReqId                : Sample(4),
      securityResponseType         : Sample(1),
      securityResponseId           : Sample(4),
      marketTypeId                 : Sample(4),
      symbol                       : Sample(4),
      exchangeSilo                 : Sample(1),
      noRpts                       : Sample(4),
      listSeqNo                    : Sample(4),
      underlyingSymbol             : Sample(4),
      cfiCode                      : Sample(12),
      securitySubTypeOptional      : Sample(2),
      maturityDate                 : Sample(2),
      screenLastTradeDate          : Sample(2),
      contractMultiplier           : Sample(4),
      startDate                    : Sample(2),
      endDate                      : Sample(2),
      putOrCall                    : Sample(1),
      strikePrice                  : Sample(8),
      securityTradingStatus        : Sample(1),
      currency                     : Sample(12),
      settlMethod                  : Sample(1),
      strikeExerciseStyle          : Sample(1),
      incrementQty                 : Sample(8),
      incrementPrice               : Sample(8),
      minPrice                     : Sample(8),
      maxPrice                     : Sample(8),
      offExchangeIncrementPrice    : Sample(8),
      offExchangeIncrementQty      : Sample(8),
      screenTickValue              : Sample(8),
      blockTickValue               : Sample(8),
      lotSize                      : Sample(4),
      contractSize                 : Sample(4),
      numOfDecimalPrice            : Sample(1),
      numOfDecimalQty              : Sample(1),
      granularity                  : Sample(12),
      baseNumLots                  : Sample(4),
      tickValue                    : Sample(8),
      productId                    : Sample(4),
      clearable                    : Sample(1),
      hedgeProductId               : Sample(4),
      hedgeMarketId                : Sample(4),
      hedgeOnly                    : Sample(1),
      isDividendAdjusted           : Sample(1),
      denominator                  : Sample(4),
      initialMargin                : Sample(4),
      impliedType                  : Sample(1),
      numOfDecimalStrikePrice      : Sample(1),
      numOfCycles                  : Sample(2),
      lotSizeMultiplier            : Sample(8),
      stripType                    : Sample(2),
      stripId                      : Sample(4),
      blockOnly                    : Sample(1),
      flexAllowed                  : Sample(1),
      gtAllowed                    : Sample(1),
      aonAllowed                   : Sample(1),
      mifidRegulatedMarketOptional : Sample(1),
      flexStrikeAllowed            : Sample(1),
      hubId                        : Sample(4),
      overrideBlockMin             : Sample(1),
      testMarketIndicatorOptional  : Sample(1),
      refSprdProductId             : Sample(4),
      marketTransparencyType       : Sample(1),
      nonCommoditizedMarket        : Sample(1),
      blockDetailsGroups           : BlockDetailsGroups2,
      securityAltIdGroups          : SecurityAltIdGroups2,
      securityId                   : SecurityId2,
      unitOfMeasure                : UnitOfMeasure2,
      priceDenomination            : PriceDenomination2,
      clearedAlias                 : ClearedAlias2,
      securityDesc                 : SecurityDesc2,
      priceUnit                    : PriceUnit2,
      stripName                    : StripName2,
      hubName                      : HubName2,
      hubAlias                     : HubAlias2,
      securityExchange             : SecurityExchange2,
      physicalCode                 : PhysicalCode2,
      homeExchange                 : HomeExchange ]

EncodeSecurityDefinitionReportMessage(message) ==
    message.securityReqId
        \o message.securityResponseType
        \o message.securityResponseId
        \o message.marketTypeId
        \o message.symbol
        \o message.exchangeSilo
        \o message.noRpts
        \o message.listSeqNo
        \o message.underlyingSymbol
        \o message.cfiCode
        \o message.securitySubTypeOptional
        \o message.maturityDate
        \o message.screenLastTradeDate
        \o message.contractMultiplier
        \o message.startDate
        \o message.endDate
        \o message.putOrCall
        \o message.strikePrice
        \o message.securityTradingStatus
        \o message.currency
        \o message.settlMethod
        \o message.strikeExerciseStyle
        \o message.incrementQty
        \o message.incrementPrice
        \o message.minPrice
        \o message.maxPrice
        \o message.offExchangeIncrementPrice
        \o message.offExchangeIncrementQty
        \o message.screenTickValue
        \o message.blockTickValue
        \o message.lotSize
        \o message.contractSize
        \o message.numOfDecimalPrice
        \o message.numOfDecimalQty
        \o message.granularity
        \o message.baseNumLots
        \o message.tickValue
        \o message.productId
        \o message.clearable
        \o message.hedgeProductId
        \o message.hedgeMarketId
        \o message.hedgeOnly
        \o message.isDividendAdjusted
        \o message.denominator
        \o message.initialMargin
        \o message.impliedType
        \o message.numOfDecimalStrikePrice
        \o message.numOfCycles
        \o message.lotSizeMultiplier
        \o message.stripType
        \o message.stripId
        \o message.blockOnly
        \o message.flexAllowed
        \o message.gtAllowed
        \o message.aonAllowed
        \o message.mifidRegulatedMarketOptional
        \o message.flexStrikeAllowed
        \o message.hubId
        \o message.overrideBlockMin
        \o message.testMarketIndicatorOptional
        \o message.refSprdProductId
        \o message.marketTransparencyType
        \o message.nonCommoditizedMarket
        \o EncodeBlockDetailsGroups2(message.blockDetailsGroups)
        \o EncodeSecurityAltIdGroups2(message.securityAltIdGroups)
        \o EncodeSecurityId2(message.securityId)
        \o EncodeUnitOfMeasure2(message.unitOfMeasure)
        \o EncodePriceDenomination2(message.priceDenomination)
        \o EncodeClearedAlias2(message.clearedAlias)
        \o EncodeSecurityDesc2(message.securityDesc)
        \o EncodePriceUnit2(message.priceUnit)
        \o EncodeStripName2(message.stripName)
        \o EncodeHubName2(message.hubName)
        \o EncodeHubAlias2(message.hubAlias)
        \o EncodeSecurityExchange2(message.securityExchange)
        \o EncodePhysicalCode2(message.physicalCode)
        \o EncodeHomeExchange(message.homeExchange)

DecodeSecurityDefinitionReportMessage(bytes) ==
    LET securityReqId == ReadBytes(bytes, 4) IN IF ~securityReqId.ok THEN Fail ELSE
    LET securityResponseType == ReadBytes(securityReqId.rest, 1) IN IF ~securityResponseType.ok THEN Fail ELSE
    LET securityResponseId == ReadBytes(securityResponseType.rest, 4) IN IF ~securityResponseId.ok THEN Fail ELSE
    LET marketTypeId == ReadBytes(securityResponseId.rest, 4) IN IF ~marketTypeId.ok THEN Fail ELSE
    LET symbol == ReadBytes(marketTypeId.rest, 4) IN IF ~symbol.ok THEN Fail ELSE
    LET exchangeSilo == ReadBytes(symbol.rest, 1) IN IF ~exchangeSilo.ok THEN Fail ELSE
    LET noRpts == ReadBytes(exchangeSilo.rest, 4) IN IF ~noRpts.ok THEN Fail ELSE
    LET listSeqNo == ReadBytes(noRpts.rest, 4) IN IF ~listSeqNo.ok THEN Fail ELSE
    LET underlyingSymbol == ReadBytes(listSeqNo.rest, 4) IN IF ~underlyingSymbol.ok THEN Fail ELSE
    LET cfiCode == ReadBytes(underlyingSymbol.rest, 12) IN IF ~cfiCode.ok THEN Fail ELSE
    LET securitySubTypeOptional == ReadBytes(cfiCode.rest, 2) IN IF ~securitySubTypeOptional.ok THEN Fail ELSE
    LET maturityDate == ReadBytes(securitySubTypeOptional.rest, 2) IN IF ~maturityDate.ok THEN Fail ELSE
    LET screenLastTradeDate == ReadBytes(maturityDate.rest, 2) IN IF ~screenLastTradeDate.ok THEN Fail ELSE
    LET contractMultiplier == ReadBytes(screenLastTradeDate.rest, 4) IN IF ~contractMultiplier.ok THEN Fail ELSE
    LET startDate == ReadBytes(contractMultiplier.rest, 2) IN IF ~startDate.ok THEN Fail ELSE
    LET endDate == ReadBytes(startDate.rest, 2) IN IF ~endDate.ok THEN Fail ELSE
    LET putOrCall == ReadBytes(endDate.rest, 1) IN IF ~putOrCall.ok THEN Fail ELSE
    LET strikePrice == ReadBytes(putOrCall.rest, 8) IN IF ~strikePrice.ok THEN Fail ELSE
    LET securityTradingStatus == ReadBytes(strikePrice.rest, 1) IN IF ~securityTradingStatus.ok THEN Fail ELSE
    LET currency == ReadBytes(securityTradingStatus.rest, 12) IN IF ~currency.ok THEN Fail ELSE
    LET settlMethod == ReadBytes(currency.rest, 1) IN IF ~settlMethod.ok THEN Fail ELSE
    LET strikeExerciseStyle == ReadBytes(settlMethod.rest, 1) IN IF ~strikeExerciseStyle.ok THEN Fail ELSE
    LET incrementQty == ReadBytes(strikeExerciseStyle.rest, 8) IN IF ~incrementQty.ok THEN Fail ELSE
    LET incrementPrice == ReadBytes(incrementQty.rest, 8) IN IF ~incrementPrice.ok THEN Fail ELSE
    LET minPrice == ReadBytes(incrementPrice.rest, 8) IN IF ~minPrice.ok THEN Fail ELSE
    LET maxPrice == ReadBytes(minPrice.rest, 8) IN IF ~maxPrice.ok THEN Fail ELSE
    LET offExchangeIncrementPrice == ReadBytes(maxPrice.rest, 8) IN IF ~offExchangeIncrementPrice.ok THEN Fail ELSE
    LET offExchangeIncrementQty == ReadBytes(offExchangeIncrementPrice.rest, 8) IN IF ~offExchangeIncrementQty.ok THEN Fail ELSE
    LET screenTickValue == ReadBytes(offExchangeIncrementQty.rest, 8) IN IF ~screenTickValue.ok THEN Fail ELSE
    LET blockTickValue == ReadBytes(screenTickValue.rest, 8) IN IF ~blockTickValue.ok THEN Fail ELSE
    LET lotSize == ReadBytes(blockTickValue.rest, 4) IN IF ~lotSize.ok THEN Fail ELSE
    LET contractSize == ReadBytes(lotSize.rest, 4) IN IF ~contractSize.ok THEN Fail ELSE
    LET numOfDecimalPrice == ReadBytes(contractSize.rest, 1) IN IF ~numOfDecimalPrice.ok THEN Fail ELSE
    LET numOfDecimalQty == ReadBytes(numOfDecimalPrice.rest, 1) IN IF ~numOfDecimalQty.ok THEN Fail ELSE
    LET granularity == ReadBytes(numOfDecimalQty.rest, 12) IN IF ~granularity.ok THEN Fail ELSE
    LET baseNumLots == ReadBytes(granularity.rest, 4) IN IF ~baseNumLots.ok THEN Fail ELSE
    LET tickValue == ReadBytes(baseNumLots.rest, 8) IN IF ~tickValue.ok THEN Fail ELSE
    LET productId == ReadBytes(tickValue.rest, 4) IN IF ~productId.ok THEN Fail ELSE
    LET clearable == ReadBytes(productId.rest, 1) IN IF ~clearable.ok THEN Fail ELSE
    LET hedgeProductId == ReadBytes(clearable.rest, 4) IN IF ~hedgeProductId.ok THEN Fail ELSE
    LET hedgeMarketId == ReadBytes(hedgeProductId.rest, 4) IN IF ~hedgeMarketId.ok THEN Fail ELSE
    LET hedgeOnly == ReadBytes(hedgeMarketId.rest, 1) IN IF ~hedgeOnly.ok THEN Fail ELSE
    LET isDividendAdjusted == ReadBytes(hedgeOnly.rest, 1) IN IF ~isDividendAdjusted.ok THEN Fail ELSE
    LET denominator == ReadBytes(isDividendAdjusted.rest, 4) IN IF ~denominator.ok THEN Fail ELSE
    LET initialMargin == ReadBytes(denominator.rest, 4) IN IF ~initialMargin.ok THEN Fail ELSE
    LET impliedType == ReadBytes(initialMargin.rest, 1) IN IF ~impliedType.ok THEN Fail ELSE
    LET numOfDecimalStrikePrice == ReadBytes(impliedType.rest, 1) IN IF ~numOfDecimalStrikePrice.ok THEN Fail ELSE
    LET numOfCycles == ReadBytes(numOfDecimalStrikePrice.rest, 2) IN IF ~numOfCycles.ok THEN Fail ELSE
    LET lotSizeMultiplier == ReadBytes(numOfCycles.rest, 8) IN IF ~lotSizeMultiplier.ok THEN Fail ELSE
    LET stripType == ReadBytes(lotSizeMultiplier.rest, 2) IN IF ~stripType.ok THEN Fail ELSE
    LET stripId == ReadBytes(stripType.rest, 4) IN IF ~stripId.ok THEN Fail ELSE
    LET blockOnly == ReadBytes(stripId.rest, 1) IN IF ~blockOnly.ok THEN Fail ELSE
    LET flexAllowed == ReadBytes(blockOnly.rest, 1) IN IF ~flexAllowed.ok THEN Fail ELSE
    LET gtAllowed == ReadBytes(flexAllowed.rest, 1) IN IF ~gtAllowed.ok THEN Fail ELSE
    LET aonAllowed == ReadBytes(gtAllowed.rest, 1) IN IF ~aonAllowed.ok THEN Fail ELSE
    LET mifidRegulatedMarketOptional == ReadBytes(aonAllowed.rest, 1) IN IF ~mifidRegulatedMarketOptional.ok THEN Fail ELSE
    LET flexStrikeAllowed == ReadBytes(mifidRegulatedMarketOptional.rest, 1) IN IF ~flexStrikeAllowed.ok THEN Fail ELSE
    LET hubId == ReadBytes(flexStrikeAllowed.rest, 4) IN IF ~hubId.ok THEN Fail ELSE
    LET overrideBlockMin == ReadBytes(hubId.rest, 1) IN IF ~overrideBlockMin.ok THEN Fail ELSE
    LET testMarketIndicatorOptional == ReadBytes(overrideBlockMin.rest, 1) IN IF ~testMarketIndicatorOptional.ok THEN Fail ELSE
    LET refSprdProductId == ReadBytes(testMarketIndicatorOptional.rest, 4) IN IF ~refSprdProductId.ok THEN Fail ELSE
    LET marketTransparencyType == ReadBytes(refSprdProductId.rest, 1) IN IF ~marketTransparencyType.ok THEN Fail ELSE
    LET nonCommoditizedMarket == ReadBytes(marketTransparencyType.rest, 1) IN IF ~nonCommoditizedMarket.ok THEN Fail ELSE
    LET blockDetailsGroups == DecodeBlockDetailsGroups2(nonCommoditizedMarket.rest) IN IF ~blockDetailsGroups.ok THEN Fail ELSE
    LET securityAltIdGroups == DecodeSecurityAltIdGroups2(blockDetailsGroups.rest) IN IF ~securityAltIdGroups.ok THEN Fail ELSE
    LET securityId == DecodeSecurityId2(securityAltIdGroups.rest) IN IF ~securityId.ok THEN Fail ELSE
    LET unitOfMeasure == DecodeUnitOfMeasure2(securityId.rest) IN IF ~unitOfMeasure.ok THEN Fail ELSE
    LET priceDenomination == DecodePriceDenomination2(unitOfMeasure.rest) IN IF ~priceDenomination.ok THEN Fail ELSE
    LET clearedAlias == DecodeClearedAlias2(priceDenomination.rest) IN IF ~clearedAlias.ok THEN Fail ELSE
    LET securityDesc == DecodeSecurityDesc2(clearedAlias.rest) IN IF ~securityDesc.ok THEN Fail ELSE
    LET priceUnit == DecodePriceUnit2(securityDesc.rest) IN IF ~priceUnit.ok THEN Fail ELSE
    LET stripName == DecodeStripName2(priceUnit.rest) IN IF ~stripName.ok THEN Fail ELSE
    LET hubName == DecodeHubName2(stripName.rest) IN IF ~hubName.ok THEN Fail ELSE
    LET hubAlias == DecodeHubAlias2(hubName.rest) IN IF ~hubAlias.ok THEN Fail ELSE
    LET securityExchange == DecodeSecurityExchange2(hubAlias.rest) IN IF ~securityExchange.ok THEN Fail ELSE
    LET physicalCode == DecodePhysicalCode2(securityExchange.rest) IN IF ~physicalCode.ok THEN Fail ELSE
    LET homeExchange == DecodeHomeExchange(physicalCode.rest) IN IF ~homeExchange.ok THEN Fail ELSE
    Ok([ securityReqId                |-> securityReqId.value,
         securityResponseType         |-> securityResponseType.value,
         securityResponseId           |-> securityResponseId.value,
         marketTypeId                 |-> marketTypeId.value,
         symbol                       |-> symbol.value,
         exchangeSilo                 |-> exchangeSilo.value,
         noRpts                       |-> noRpts.value,
         listSeqNo                    |-> listSeqNo.value,
         underlyingSymbol             |-> underlyingSymbol.value,
         cfiCode                      |-> cfiCode.value,
         securitySubTypeOptional      |-> securitySubTypeOptional.value,
         maturityDate                 |-> maturityDate.value,
         screenLastTradeDate          |-> screenLastTradeDate.value,
         contractMultiplier           |-> contractMultiplier.value,
         startDate                    |-> startDate.value,
         endDate                      |-> endDate.value,
         putOrCall                    |-> putOrCall.value,
         strikePrice                  |-> strikePrice.value,
         securityTradingStatus        |-> securityTradingStatus.value,
         currency                     |-> currency.value,
         settlMethod                  |-> settlMethod.value,
         strikeExerciseStyle          |-> strikeExerciseStyle.value,
         incrementQty                 |-> incrementQty.value,
         incrementPrice               |-> incrementPrice.value,
         minPrice                     |-> minPrice.value,
         maxPrice                     |-> maxPrice.value,
         offExchangeIncrementPrice    |-> offExchangeIncrementPrice.value,
         offExchangeIncrementQty      |-> offExchangeIncrementQty.value,
         screenTickValue              |-> screenTickValue.value,
         blockTickValue               |-> blockTickValue.value,
         lotSize                      |-> lotSize.value,
         contractSize                 |-> contractSize.value,
         numOfDecimalPrice            |-> numOfDecimalPrice.value,
         numOfDecimalQty              |-> numOfDecimalQty.value,
         granularity                  |-> granularity.value,
         baseNumLots                  |-> baseNumLots.value,
         tickValue                    |-> tickValue.value,
         productId                    |-> productId.value,
         clearable                    |-> clearable.value,
         hedgeProductId               |-> hedgeProductId.value,
         hedgeMarketId                |-> hedgeMarketId.value,
         hedgeOnly                    |-> hedgeOnly.value,
         isDividendAdjusted           |-> isDividendAdjusted.value,
         denominator                  |-> denominator.value,
         initialMargin                |-> initialMargin.value,
         impliedType                  |-> impliedType.value,
         numOfDecimalStrikePrice      |-> numOfDecimalStrikePrice.value,
         numOfCycles                  |-> numOfCycles.value,
         lotSizeMultiplier            |-> lotSizeMultiplier.value,
         stripType                    |-> stripType.value,
         stripId                      |-> stripId.value,
         blockOnly                    |-> blockOnly.value,
         flexAllowed                  |-> flexAllowed.value,
         gtAllowed                    |-> gtAllowed.value,
         aonAllowed                   |-> aonAllowed.value,
         mifidRegulatedMarketOptional |-> mifidRegulatedMarketOptional.value,
         flexStrikeAllowed            |-> flexStrikeAllowed.value,
         hubId                        |-> hubId.value,
         overrideBlockMin             |-> overrideBlockMin.value,
         testMarketIndicatorOptional  |-> testMarketIndicatorOptional.value,
         refSprdProductId             |-> refSprdProductId.value,
         marketTransparencyType       |-> marketTransparencyType.value,
         nonCommoditizedMarket        |-> nonCommoditizedMarket.value,
         blockDetailsGroups           |-> blockDetailsGroups.value,
         securityAltIdGroups          |-> securityAltIdGroups.value,
         securityId                   |-> securityId.value,
         unitOfMeasure                |-> unitOfMeasure.value,
         priceDenomination            |-> priceDenomination.value,
         clearedAlias                 |-> clearedAlias.value,
         securityDesc                 |-> securityDesc.value,
         priceUnit                    |-> priceUnit.value,
         stripName                    |-> stripName.value,
         hubName                      |-> hubName.value,
         hubAlias                     |-> hubAlias.value,
         securityExchange             |-> securityExchange.value,
         physicalCode                 |-> physicalCode.value,
         homeExchange                 |-> homeExchange.value ], homeExchange.rest)

ZeroSecurityDefinitionReportMessage ==
    [ securityReqId                |-> [i \in 1 .. 4 |-> 0],
      securityResponseType         |-> [i \in 1 .. 1 |-> 0],
      securityResponseId           |-> [i \in 1 .. 4 |-> 0],
      marketTypeId                 |-> [i \in 1 .. 4 |-> 0],
      symbol                       |-> [i \in 1 .. 4 |-> 0],
      exchangeSilo                 |-> [i \in 1 .. 1 |-> 0],
      noRpts                       |-> [i \in 1 .. 4 |-> 0],
      listSeqNo                    |-> [i \in 1 .. 4 |-> 0],
      underlyingSymbol             |-> [i \in 1 .. 4 |-> 0],
      cfiCode                      |-> [i \in 1 .. 12 |-> 0],
      securitySubTypeOptional      |-> [i \in 1 .. 2 |-> 0],
      maturityDate                 |-> [i \in 1 .. 2 |-> 0],
      screenLastTradeDate          |-> [i \in 1 .. 2 |-> 0],
      contractMultiplier           |-> [i \in 1 .. 4 |-> 0],
      startDate                    |-> [i \in 1 .. 2 |-> 0],
      endDate                      |-> [i \in 1 .. 2 |-> 0],
      putOrCall                    |-> [i \in 1 .. 1 |-> 0],
      strikePrice                  |-> [i \in 1 .. 8 |-> 0],
      securityTradingStatus        |-> [i \in 1 .. 1 |-> 0],
      currency                     |-> [i \in 1 .. 12 |-> 0],
      settlMethod                  |-> [i \in 1 .. 1 |-> 0],
      strikeExerciseStyle          |-> [i \in 1 .. 1 |-> 0],
      incrementQty                 |-> [i \in 1 .. 8 |-> 0],
      incrementPrice               |-> [i \in 1 .. 8 |-> 0],
      minPrice                     |-> [i \in 1 .. 8 |-> 0],
      maxPrice                     |-> [i \in 1 .. 8 |-> 0],
      offExchangeIncrementPrice    |-> [i \in 1 .. 8 |-> 0],
      offExchangeIncrementQty      |-> [i \in 1 .. 8 |-> 0],
      screenTickValue              |-> [i \in 1 .. 8 |-> 0],
      blockTickValue               |-> [i \in 1 .. 8 |-> 0],
      lotSize                      |-> [i \in 1 .. 4 |-> 0],
      contractSize                 |-> [i \in 1 .. 4 |-> 0],
      numOfDecimalPrice            |-> [i \in 1 .. 1 |-> 0],
      numOfDecimalQty              |-> [i \in 1 .. 1 |-> 0],
      granularity                  |-> [i \in 1 .. 12 |-> 0],
      baseNumLots                  |-> [i \in 1 .. 4 |-> 0],
      tickValue                    |-> [i \in 1 .. 8 |-> 0],
      productId                    |-> [i \in 1 .. 4 |-> 0],
      clearable                    |-> [i \in 1 .. 1 |-> 0],
      hedgeProductId               |-> [i \in 1 .. 4 |-> 0],
      hedgeMarketId                |-> [i \in 1 .. 4 |-> 0],
      hedgeOnly                    |-> [i \in 1 .. 1 |-> 0],
      isDividendAdjusted           |-> [i \in 1 .. 1 |-> 0],
      denominator                  |-> [i \in 1 .. 4 |-> 0],
      initialMargin                |-> [i \in 1 .. 4 |-> 0],
      impliedType                  |-> [i \in 1 .. 1 |-> 0],
      numOfDecimalStrikePrice      |-> [i \in 1 .. 1 |-> 0],
      numOfCycles                  |-> [i \in 1 .. 2 |-> 0],
      lotSizeMultiplier            |-> [i \in 1 .. 8 |-> 0],
      stripType                    |-> [i \in 1 .. 2 |-> 0],
      stripId                      |-> [i \in 1 .. 4 |-> 0],
      blockOnly                    |-> [i \in 1 .. 1 |-> 0],
      flexAllowed                  |-> [i \in 1 .. 1 |-> 0],
      gtAllowed                    |-> [i \in 1 .. 1 |-> 0],
      aonAllowed                   |-> [i \in 1 .. 1 |-> 0],
      mifidRegulatedMarketOptional |-> [i \in 1 .. 1 |-> 0],
      flexStrikeAllowed            |-> [i \in 1 .. 1 |-> 0],
      hubId                        |-> [i \in 1 .. 4 |-> 0],
      overrideBlockMin             |-> [i \in 1 .. 1 |-> 0],
      testMarketIndicatorOptional  |-> [i \in 1 .. 1 |-> 0],
      refSprdProductId             |-> [i \in 1 .. 4 |-> 0],
      marketTransparencyType       |-> [i \in 1 .. 1 |-> 0],
      nonCommoditizedMarket        |-> [i \in 1 .. 1 |-> 0],
      blockDetailsGroups           |-> ZeroBlockDetailsGroups2,
      securityAltIdGroups          |-> ZeroSecurityAltIdGroups2,
      securityId                   |-> ZeroSecurityId2,
      unitOfMeasure                |-> ZeroUnitOfMeasure2,
      priceDenomination            |-> ZeroPriceDenomination2,
      clearedAlias                 |-> ZeroClearedAlias2,
      securityDesc                 |-> ZeroSecurityDesc2,
      priceUnit                    |-> ZeroPriceUnit2,
      stripName                    |-> ZeroStripName2,
      hubName                      |-> ZeroHubName2,
      hubAlias                     |-> ZeroHubAlias2,
      securityExchange             |-> ZeroSecurityExchange2,
      physicalCode                 |-> ZeroPhysicalCode2,
      homeExchange                 |-> ZeroHomeExchange ]

(* Security Definition Report Message at zero, then each field in turn at the values it is checked at *)
CheckedSecurityDefinitionReportMessage ==
    { ZeroSecurityDefinitionReportMessage }
        \cup { [ZeroSecurityDefinitionReportMessage EXCEPT !.securityReqId = one] : one \in Sample(4) }
        \cup { [ZeroSecurityDefinitionReportMessage EXCEPT !.securityResponseType = one] : one \in Sample(1) }
        \cup { [ZeroSecurityDefinitionReportMessage EXCEPT !.securityResponseId = one] : one \in Sample(4) }
        \cup { [ZeroSecurityDefinitionReportMessage EXCEPT !.marketTypeId = one] : one \in Sample(4) }
        \cup { [ZeroSecurityDefinitionReportMessage EXCEPT !.symbol = one] : one \in Sample(4) }
        \cup { [ZeroSecurityDefinitionReportMessage EXCEPT !.exchangeSilo = one] : one \in Sample(1) }
        \cup { [ZeroSecurityDefinitionReportMessage EXCEPT !.noRpts = one] : one \in Sample(4) }
        \cup { [ZeroSecurityDefinitionReportMessage EXCEPT !.listSeqNo = one] : one \in Sample(4) }
        \cup { [ZeroSecurityDefinitionReportMessage EXCEPT !.underlyingSymbol = one] : one \in Sample(4) }
        \cup { [ZeroSecurityDefinitionReportMessage EXCEPT !.cfiCode = one] : one \in Sample(12) }
        \cup { [ZeroSecurityDefinitionReportMessage EXCEPT !.securitySubTypeOptional = one] : one \in Sample(2) }
        \cup { [ZeroSecurityDefinitionReportMessage EXCEPT !.maturityDate = one] : one \in Sample(2) }
        \cup { [ZeroSecurityDefinitionReportMessage EXCEPT !.screenLastTradeDate = one] : one \in Sample(2) }
        \cup { [ZeroSecurityDefinitionReportMessage EXCEPT !.contractMultiplier = one] : one \in Sample(4) }
        \cup { [ZeroSecurityDefinitionReportMessage EXCEPT !.startDate = one] : one \in Sample(2) }
        \cup { [ZeroSecurityDefinitionReportMessage EXCEPT !.endDate = one] : one \in Sample(2) }
        \cup { [ZeroSecurityDefinitionReportMessage EXCEPT !.putOrCall = one] : one \in Sample(1) }
        \cup { [ZeroSecurityDefinitionReportMessage EXCEPT !.strikePrice = one] : one \in Sample(8) }
        \cup { [ZeroSecurityDefinitionReportMessage EXCEPT !.securityTradingStatus = one] : one \in Sample(1) }
        \cup { [ZeroSecurityDefinitionReportMessage EXCEPT !.currency = one] : one \in Sample(12) }
        \cup { [ZeroSecurityDefinitionReportMessage EXCEPT !.settlMethod = one] : one \in Sample(1) }
        \cup { [ZeroSecurityDefinitionReportMessage EXCEPT !.strikeExerciseStyle = one] : one \in Sample(1) }
        \cup { [ZeroSecurityDefinitionReportMessage EXCEPT !.incrementQty = one] : one \in Sample(8) }
        \cup { [ZeroSecurityDefinitionReportMessage EXCEPT !.incrementPrice = one] : one \in Sample(8) }
        \cup { [ZeroSecurityDefinitionReportMessage EXCEPT !.minPrice = one] : one \in Sample(8) }
        \cup { [ZeroSecurityDefinitionReportMessage EXCEPT !.maxPrice = one] : one \in Sample(8) }
        \cup { [ZeroSecurityDefinitionReportMessage EXCEPT !.offExchangeIncrementPrice = one] : one \in Sample(8) }
        \cup { [ZeroSecurityDefinitionReportMessage EXCEPT !.offExchangeIncrementQty = one] : one \in Sample(8) }
        \cup { [ZeroSecurityDefinitionReportMessage EXCEPT !.screenTickValue = one] : one \in Sample(8) }
        \cup { [ZeroSecurityDefinitionReportMessage EXCEPT !.blockTickValue = one] : one \in Sample(8) }
        \cup { [ZeroSecurityDefinitionReportMessage EXCEPT !.lotSize = one] : one \in Sample(4) }
        \cup { [ZeroSecurityDefinitionReportMessage EXCEPT !.contractSize = one] : one \in Sample(4) }
        \cup { [ZeroSecurityDefinitionReportMessage EXCEPT !.numOfDecimalPrice = one] : one \in Sample(1) }
        \cup { [ZeroSecurityDefinitionReportMessage EXCEPT !.numOfDecimalQty = one] : one \in Sample(1) }
        \cup { [ZeroSecurityDefinitionReportMessage EXCEPT !.granularity = one] : one \in Sample(12) }
        \cup { [ZeroSecurityDefinitionReportMessage EXCEPT !.baseNumLots = one] : one \in Sample(4) }
        \cup { [ZeroSecurityDefinitionReportMessage EXCEPT !.tickValue = one] : one \in Sample(8) }
        \cup { [ZeroSecurityDefinitionReportMessage EXCEPT !.productId = one] : one \in Sample(4) }
        \cup { [ZeroSecurityDefinitionReportMessage EXCEPT !.clearable = one] : one \in Sample(1) }
        \cup { [ZeroSecurityDefinitionReportMessage EXCEPT !.hedgeProductId = one] : one \in Sample(4) }
        \cup { [ZeroSecurityDefinitionReportMessage EXCEPT !.hedgeMarketId = one] : one \in Sample(4) }
        \cup { [ZeroSecurityDefinitionReportMessage EXCEPT !.hedgeOnly = one] : one \in Sample(1) }
        \cup { [ZeroSecurityDefinitionReportMessage EXCEPT !.isDividendAdjusted = one] : one \in Sample(1) }
        \cup { [ZeroSecurityDefinitionReportMessage EXCEPT !.denominator = one] : one \in Sample(4) }
        \cup { [ZeroSecurityDefinitionReportMessage EXCEPT !.initialMargin = one] : one \in Sample(4) }
        \cup { [ZeroSecurityDefinitionReportMessage EXCEPT !.impliedType = one] : one \in Sample(1) }
        \cup { [ZeroSecurityDefinitionReportMessage EXCEPT !.numOfDecimalStrikePrice = one] : one \in Sample(1) }
        \cup { [ZeroSecurityDefinitionReportMessage EXCEPT !.numOfCycles = one] : one \in Sample(2) }
        \cup { [ZeroSecurityDefinitionReportMessage EXCEPT !.lotSizeMultiplier = one] : one \in Sample(8) }
        \cup { [ZeroSecurityDefinitionReportMessage EXCEPT !.stripType = one] : one \in Sample(2) }
        \cup { [ZeroSecurityDefinitionReportMessage EXCEPT !.stripId = one] : one \in Sample(4) }
        \cup { [ZeroSecurityDefinitionReportMessage EXCEPT !.blockOnly = one] : one \in Sample(1) }
        \cup { [ZeroSecurityDefinitionReportMessage EXCEPT !.flexAllowed = one] : one \in Sample(1) }
        \cup { [ZeroSecurityDefinitionReportMessage EXCEPT !.gtAllowed = one] : one \in Sample(1) }
        \cup { [ZeroSecurityDefinitionReportMessage EXCEPT !.aonAllowed = one] : one \in Sample(1) }
        \cup { [ZeroSecurityDefinitionReportMessage EXCEPT !.mifidRegulatedMarketOptional = one] : one \in Sample(1) }
        \cup { [ZeroSecurityDefinitionReportMessage EXCEPT !.flexStrikeAllowed = one] : one \in Sample(1) }
        \cup { [ZeroSecurityDefinitionReportMessage EXCEPT !.hubId = one] : one \in Sample(4) }
        \cup { [ZeroSecurityDefinitionReportMessage EXCEPT !.overrideBlockMin = one] : one \in Sample(1) }
        \cup { [ZeroSecurityDefinitionReportMessage EXCEPT !.testMarketIndicatorOptional = one] : one \in Sample(1) }
        \cup { [ZeroSecurityDefinitionReportMessage EXCEPT !.refSprdProductId = one] : one \in Sample(4) }
        \cup { [ZeroSecurityDefinitionReportMessage EXCEPT !.marketTransparencyType = one] : one \in Sample(1) }
        \cup { [ZeroSecurityDefinitionReportMessage EXCEPT !.nonCommoditizedMarket = one] : one \in Sample(1) }
        \cup { [ZeroSecurityDefinitionReportMessage EXCEPT !.blockDetailsGroups = one] : one \in CheckedBlockDetailsGroups2 }
        \cup { [ZeroSecurityDefinitionReportMessage EXCEPT !.securityAltIdGroups = one] : one \in CheckedSecurityAltIdGroups2 }
        \cup { [ZeroSecurityDefinitionReportMessage EXCEPT !.securityId = one] : one \in CheckedSecurityId2 }
        \cup { [ZeroSecurityDefinitionReportMessage EXCEPT !.unitOfMeasure = one] : one \in CheckedUnitOfMeasure2 }
        \cup { [ZeroSecurityDefinitionReportMessage EXCEPT !.priceDenomination = one] : one \in CheckedPriceDenomination2 }
        \cup { [ZeroSecurityDefinitionReportMessage EXCEPT !.clearedAlias = one] : one \in CheckedClearedAlias2 }
        \cup { [ZeroSecurityDefinitionReportMessage EXCEPT !.securityDesc = one] : one \in CheckedSecurityDesc2 }
        \cup { [ZeroSecurityDefinitionReportMessage EXCEPT !.priceUnit = one] : one \in CheckedPriceUnit2 }
        \cup { [ZeroSecurityDefinitionReportMessage EXCEPT !.stripName = one] : one \in CheckedStripName2 }
        \cup { [ZeroSecurityDefinitionReportMessage EXCEPT !.hubName = one] : one \in CheckedHubName2 }
        \cup { [ZeroSecurityDefinitionReportMessage EXCEPT !.hubAlias = one] : one \in CheckedHubAlias2 }
        \cup { [ZeroSecurityDefinitionReportMessage EXCEPT !.securityExchange = one] : one \in CheckedSecurityExchange2 }
        \cup { [ZeroSecurityDefinitionReportMessage EXCEPT !.physicalCode = one] : one \in CheckedPhysicalCode2 }
        \cup { [ZeroSecurityDefinitionReportMessage EXCEPT !.homeExchange = one] : one \in CheckedHomeExchange }

(***************************************************************************)
(* Security Definition Reject Message: 115 bytes                           *)
(***************************************************************************)

SecurityDefinitionRejectMessage ==
    [ securityReqId        : Sample(4),
      securityResponseType : Sample(1),
      securityRequestType  : Sample(1),
      marketTypeId         : Sample(4),
      securityTypeOptional : Sample(1),
      exchangeCode         : Sample(4),
      text                 : Sample(100) ]

EncodeSecurityDefinitionRejectMessage(message) ==
    message.securityReqId
        \o message.securityResponseType
        \o message.securityRequestType
        \o message.marketTypeId
        \o message.securityTypeOptional
        \o message.exchangeCode
        \o message.text

DecodeSecurityDefinitionRejectMessage(bytes) ==
    LET securityReqId == ReadBytes(bytes, 4) IN IF ~securityReqId.ok THEN Fail ELSE
    LET securityResponseType == ReadBytes(securityReqId.rest, 1) IN IF ~securityResponseType.ok THEN Fail ELSE
    LET securityRequestType == ReadBytes(securityResponseType.rest, 1) IN IF ~securityRequestType.ok THEN Fail ELSE
    LET marketTypeId == ReadBytes(securityRequestType.rest, 4) IN IF ~marketTypeId.ok THEN Fail ELSE
    LET securityTypeOptional == ReadBytes(marketTypeId.rest, 1) IN IF ~securityTypeOptional.ok THEN Fail ELSE
    LET exchangeCode == ReadBytes(securityTypeOptional.rest, 4) IN IF ~exchangeCode.ok THEN Fail ELSE
    LET text == ReadBytes(exchangeCode.rest, 100) IN IF ~text.ok THEN Fail ELSE
    Ok([ securityReqId        |-> securityReqId.value,
         securityResponseType |-> securityResponseType.value,
         securityRequestType  |-> securityRequestType.value,
         marketTypeId         |-> marketTypeId.value,
         securityTypeOptional |-> securityTypeOptional.value,
         exchangeCode         |-> exchangeCode.value,
         text                 |-> text.value ], text.rest)

ZeroSecurityDefinitionRejectMessage ==
    [ securityReqId        |-> [i \in 1 .. 4 |-> 0],
      securityResponseType |-> [i \in 1 .. 1 |-> 0],
      securityRequestType  |-> [i \in 1 .. 1 |-> 0],
      marketTypeId         |-> [i \in 1 .. 4 |-> 0],
      securityTypeOptional |-> [i \in 1 .. 1 |-> 0],
      exchangeCode         |-> [i \in 1 .. 4 |-> 0],
      text                 |-> [i \in 1 .. 100 |-> 0] ]

(* Security Definition Reject Message at zero, then each field in turn at the values it is checked at *)
CheckedSecurityDefinitionRejectMessage ==
    { ZeroSecurityDefinitionRejectMessage }
        \cup { [ZeroSecurityDefinitionRejectMessage EXCEPT !.securityReqId = one] : one \in Sample(4) }
        \cup { [ZeroSecurityDefinitionRejectMessage EXCEPT !.securityResponseType = one] : one \in Sample(1) }
        \cup { [ZeroSecurityDefinitionRejectMessage EXCEPT !.securityRequestType = one] : one \in Sample(1) }
        \cup { [ZeroSecurityDefinitionRejectMessage EXCEPT !.marketTypeId = one] : one \in Sample(4) }
        \cup { [ZeroSecurityDefinitionRejectMessage EXCEPT !.securityTypeOptional = one] : one \in Sample(1) }
        \cup { [ZeroSecurityDefinitionRejectMessage EXCEPT !.exchangeCode = one] : one \in Sample(4) }
        \cup { [ZeroSecurityDefinitionRejectMessage EXCEPT !.text = one] : one \in Sample(100) }

(***************************************************************************)
(* Security Definition Request Message: 9 bytes                            *)
(***************************************************************************)

SecurityDefinitionRequestMessage ==
    [ securityReqId       : Sample(4),
      securityRequestType : Sample(1),
      marketTypeId        : Sample(4) ]

EncodeSecurityDefinitionRequestMessage(message) ==
    message.securityReqId
        \o message.securityRequestType
        \o message.marketTypeId

DecodeSecurityDefinitionRequestMessage(bytes) ==
    LET securityReqId == ReadBytes(bytes, 4) IN IF ~securityReqId.ok THEN Fail ELSE
    LET securityRequestType == ReadBytes(securityReqId.rest, 1) IN IF ~securityRequestType.ok THEN Fail ELSE
    LET marketTypeId == ReadBytes(securityRequestType.rest, 4) IN IF ~marketTypeId.ok THEN Fail ELSE
    Ok([ securityReqId       |-> securityReqId.value,
         securityRequestType |-> securityRequestType.value,
         marketTypeId        |-> marketTypeId.value ], marketTypeId.rest)

ZeroSecurityDefinitionRequestMessage ==
    [ securityReqId       |-> [i \in 1 .. 4 |-> 0],
      securityRequestType |-> [i \in 1 .. 1 |-> 0],
      marketTypeId        |-> [i \in 1 .. 4 |-> 0] ]

(* Security Definition Request Message at zero, then each field in turn at the values it is checked at *)
CheckedSecurityDefinitionRequestMessage ==
    { ZeroSecurityDefinitionRequestMessage }
        \cup { [ZeroSecurityDefinitionRequestMessage EXCEPT !.securityReqId = one] : one \in Sample(4) }
        \cup { [ZeroSecurityDefinitionRequestMessage EXCEPT !.securityRequestType = one] : one \in Sample(1) }
        \cup { [ZeroSecurityDefinitionRequestMessage EXCEPT !.marketTypeId = one] : one \in Sample(4) }

(***************************************************************************)
(* Product Name                                                            *)
(***************************************************************************)

ProductName ==
    [ productNameData : SampleBytes ]

EncodeProductName(message) ==
    EncodeUIntLE(Len(message.productNameData), 2)
        \o message.productNameData

DecodeProductName(bytes) ==
    LET productNameLength == ReadUIntLE(bytes, 2) IN IF ~productNameLength.ok THEN Fail ELSE
    LET productNameData == ReadBytes(productNameLength.rest, productNameLength.value) IN IF ~productNameData.ok THEN Fail ELSE
    Ok([ productNameData |-> productNameData.value ], productNameData.rest)

ZeroProductName ==
    [ productNameData |-> << >> ]

(* Product Name at zero, then each field in turn at the values it is checked at *)
CheckedProductName ==
    { ZeroProductName }
        \cup { [ZeroProductName EXCEPT !.productNameData = one] : one \in SampleBytes }

(***************************************************************************)
(* Product Desc                                                            *)
(***************************************************************************)

ProductDesc ==
    [ productDescData : SampleBytes ]

EncodeProductDesc(message) ==
    EncodeUIntLE(Len(message.productDescData), 2)
        \o message.productDescData

DecodeProductDesc(bytes) ==
    LET productDescLength == ReadUIntLE(bytes, 2) IN IF ~productDescLength.ok THEN Fail ELSE
    LET productDescData == ReadBytes(productDescLength.rest, productDescLength.value) IN IF ~productDescData.ok THEN Fail ELSE
    Ok([ productDescData |-> productDescData.value ], productDescData.rest)

ZeroProductDesc ==
    [ productDescData |-> << >> ]

(* Product Desc at zero, then each field in turn at the values it is checked at *)
CheckedProductDesc ==
    { ZeroProductDesc }
        \cup { [ZeroProductDesc EXCEPT !.productDescData = one] : one \in SampleBytes }

(***************************************************************************)
(* Product Group                                                           *)
(***************************************************************************)

ProductGroup ==
    [ productGroupData : SampleBytes ]

EncodeProductGroup(message) ==
    EncodeUIntLE(Len(message.productGroupData), 2)
        \o message.productGroupData

DecodeProductGroup(bytes) ==
    LET productGroupLength == ReadUIntLE(bytes, 2) IN IF ~productGroupLength.ok THEN Fail ELSE
    LET productGroupData == ReadBytes(productGroupLength.rest, productGroupLength.value) IN IF ~productGroupData.ok THEN Fail ELSE
    Ok([ productGroupData |-> productGroupData.value ], productGroupData.rest)

ZeroProductGroup ==
    [ productGroupData |-> << >> ]

(* Product Group at zero, then each field in turn at the values it is checked at *)
CheckedProductGroup ==
    { ZeroProductGroup }
        \cup { [ZeroProductGroup EXCEPT !.productGroupData = one] : one \in SampleBytes }

(***************************************************************************)
(* Security Definition Report Product Message                              *)
(***************************************************************************)

SecurityDefinitionReportProductMessage ==
    [ securityReqId               : Sample(4),
      securityResponseType        : Sample(1),
      securityResponseId          : Sample(4),
      marketTypeId                : Sample(4),
      noRpts                      : Sample(4),
      listSeqNo                   : Sample(4),
      productId                   : Sample(4),
      productType                 : Sample(12),
      mifidRegulatedMarket        : Sample(1),
      testMarketIndicator         : Sample(1),
      stopsAllowed                : Sample(1),
      optionsAllowed              : Sample(1),
      udsOptionsAllowed           : Sample(1),
      udsFuturesAllowed           : Sample(1),
      massQuotesAllowed           : Sample(1),
      rfqFuturesAllowed           : Sample(1),
      rfqOptionsAllowed           : Sample(1),
      crossingOrderFuturesAllowed : Sample(1),
      crossingOrderOptionsAllowed : Sample(1),
      selfBlockAllowed            : Sample(1),
      productName                 : ProductName,
      productDesc                 : ProductDesc,
      productGroup                : ProductGroup ]

EncodeSecurityDefinitionReportProductMessage(message) ==
    message.securityReqId
        \o message.securityResponseType
        \o message.securityResponseId
        \o message.marketTypeId
        \o message.noRpts
        \o message.listSeqNo
        \o message.productId
        \o message.productType
        \o message.mifidRegulatedMarket
        \o message.testMarketIndicator
        \o message.stopsAllowed
        \o message.optionsAllowed
        \o message.udsOptionsAllowed
        \o message.udsFuturesAllowed
        \o message.massQuotesAllowed
        \o message.rfqFuturesAllowed
        \o message.rfqOptionsAllowed
        \o message.crossingOrderFuturesAllowed
        \o message.crossingOrderOptionsAllowed
        \o message.selfBlockAllowed
        \o EncodeProductName(message.productName)
        \o EncodeProductDesc(message.productDesc)
        \o EncodeProductGroup(message.productGroup)

DecodeSecurityDefinitionReportProductMessage(bytes) ==
    LET securityReqId == ReadBytes(bytes, 4) IN IF ~securityReqId.ok THEN Fail ELSE
    LET securityResponseType == ReadBytes(securityReqId.rest, 1) IN IF ~securityResponseType.ok THEN Fail ELSE
    LET securityResponseId == ReadBytes(securityResponseType.rest, 4) IN IF ~securityResponseId.ok THEN Fail ELSE
    LET marketTypeId == ReadBytes(securityResponseId.rest, 4) IN IF ~marketTypeId.ok THEN Fail ELSE
    LET noRpts == ReadBytes(marketTypeId.rest, 4) IN IF ~noRpts.ok THEN Fail ELSE
    LET listSeqNo == ReadBytes(noRpts.rest, 4) IN IF ~listSeqNo.ok THEN Fail ELSE
    LET productId == ReadBytes(listSeqNo.rest, 4) IN IF ~productId.ok THEN Fail ELSE
    LET productType == ReadBytes(productId.rest, 12) IN IF ~productType.ok THEN Fail ELSE
    LET mifidRegulatedMarket == ReadBytes(productType.rest, 1) IN IF ~mifidRegulatedMarket.ok THEN Fail ELSE
    LET testMarketIndicator == ReadBytes(mifidRegulatedMarket.rest, 1) IN IF ~testMarketIndicator.ok THEN Fail ELSE
    LET stopsAllowed == ReadBytes(testMarketIndicator.rest, 1) IN IF ~stopsAllowed.ok THEN Fail ELSE
    LET optionsAllowed == ReadBytes(stopsAllowed.rest, 1) IN IF ~optionsAllowed.ok THEN Fail ELSE
    LET udsOptionsAllowed == ReadBytes(optionsAllowed.rest, 1) IN IF ~udsOptionsAllowed.ok THEN Fail ELSE
    LET udsFuturesAllowed == ReadBytes(udsOptionsAllowed.rest, 1) IN IF ~udsFuturesAllowed.ok THEN Fail ELSE
    LET massQuotesAllowed == ReadBytes(udsFuturesAllowed.rest, 1) IN IF ~massQuotesAllowed.ok THEN Fail ELSE
    LET rfqFuturesAllowed == ReadBytes(massQuotesAllowed.rest, 1) IN IF ~rfqFuturesAllowed.ok THEN Fail ELSE
    LET rfqOptionsAllowed == ReadBytes(rfqFuturesAllowed.rest, 1) IN IF ~rfqOptionsAllowed.ok THEN Fail ELSE
    LET crossingOrderFuturesAllowed == ReadBytes(rfqOptionsAllowed.rest, 1) IN IF ~crossingOrderFuturesAllowed.ok THEN Fail ELSE
    LET crossingOrderOptionsAllowed == ReadBytes(crossingOrderFuturesAllowed.rest, 1) IN IF ~crossingOrderOptionsAllowed.ok THEN Fail ELSE
    LET selfBlockAllowed == ReadBytes(crossingOrderOptionsAllowed.rest, 1) IN IF ~selfBlockAllowed.ok THEN Fail ELSE
    LET productName == DecodeProductName(selfBlockAllowed.rest) IN IF ~productName.ok THEN Fail ELSE
    LET productDesc == DecodeProductDesc(productName.rest) IN IF ~productDesc.ok THEN Fail ELSE
    LET productGroup == DecodeProductGroup(productDesc.rest) IN IF ~productGroup.ok THEN Fail ELSE
    Ok([ securityReqId               |-> securityReqId.value,
         securityResponseType        |-> securityResponseType.value,
         securityResponseId          |-> securityResponseId.value,
         marketTypeId                |-> marketTypeId.value,
         noRpts                      |-> noRpts.value,
         listSeqNo                   |-> listSeqNo.value,
         productId                   |-> productId.value,
         productType                 |-> productType.value,
         mifidRegulatedMarket        |-> mifidRegulatedMarket.value,
         testMarketIndicator         |-> testMarketIndicator.value,
         stopsAllowed                |-> stopsAllowed.value,
         optionsAllowed              |-> optionsAllowed.value,
         udsOptionsAllowed           |-> udsOptionsAllowed.value,
         udsFuturesAllowed           |-> udsFuturesAllowed.value,
         massQuotesAllowed           |-> massQuotesAllowed.value,
         rfqFuturesAllowed           |-> rfqFuturesAllowed.value,
         rfqOptionsAllowed           |-> rfqOptionsAllowed.value,
         crossingOrderFuturesAllowed |-> crossingOrderFuturesAllowed.value,
         crossingOrderOptionsAllowed |-> crossingOrderOptionsAllowed.value,
         selfBlockAllowed            |-> selfBlockAllowed.value,
         productName                 |-> productName.value,
         productDesc                 |-> productDesc.value,
         productGroup                |-> productGroup.value ], productGroup.rest)

ZeroSecurityDefinitionReportProductMessage ==
    [ securityReqId               |-> [i \in 1 .. 4 |-> 0],
      securityResponseType        |-> [i \in 1 .. 1 |-> 0],
      securityResponseId          |-> [i \in 1 .. 4 |-> 0],
      marketTypeId                |-> [i \in 1 .. 4 |-> 0],
      noRpts                      |-> [i \in 1 .. 4 |-> 0],
      listSeqNo                   |-> [i \in 1 .. 4 |-> 0],
      productId                   |-> [i \in 1 .. 4 |-> 0],
      productType                 |-> [i \in 1 .. 12 |-> 0],
      mifidRegulatedMarket        |-> [i \in 1 .. 1 |-> 0],
      testMarketIndicator         |-> [i \in 1 .. 1 |-> 0],
      stopsAllowed                |-> [i \in 1 .. 1 |-> 0],
      optionsAllowed              |-> [i \in 1 .. 1 |-> 0],
      udsOptionsAllowed           |-> [i \in 1 .. 1 |-> 0],
      udsFuturesAllowed           |-> [i \in 1 .. 1 |-> 0],
      massQuotesAllowed           |-> [i \in 1 .. 1 |-> 0],
      rfqFuturesAllowed           |-> [i \in 1 .. 1 |-> 0],
      rfqOptionsAllowed           |-> [i \in 1 .. 1 |-> 0],
      crossingOrderFuturesAllowed |-> [i \in 1 .. 1 |-> 0],
      crossingOrderOptionsAllowed |-> [i \in 1 .. 1 |-> 0],
      selfBlockAllowed            |-> [i \in 1 .. 1 |-> 0],
      productName                 |-> ZeroProductName,
      productDesc                 |-> ZeroProductDesc,
      productGroup                |-> ZeroProductGroup ]

(* Security Definition Report Product Message at zero, then each field in turn at the values it is checked at *)
CheckedSecurityDefinitionReportProductMessage ==
    { ZeroSecurityDefinitionReportProductMessage }
        \cup { [ZeroSecurityDefinitionReportProductMessage EXCEPT !.securityReqId = one] : one \in Sample(4) }
        \cup { [ZeroSecurityDefinitionReportProductMessage EXCEPT !.securityResponseType = one] : one \in Sample(1) }
        \cup { [ZeroSecurityDefinitionReportProductMessage EXCEPT !.securityResponseId = one] : one \in Sample(4) }
        \cup { [ZeroSecurityDefinitionReportProductMessage EXCEPT !.marketTypeId = one] : one \in Sample(4) }
        \cup { [ZeroSecurityDefinitionReportProductMessage EXCEPT !.noRpts = one] : one \in Sample(4) }
        \cup { [ZeroSecurityDefinitionReportProductMessage EXCEPT !.listSeqNo = one] : one \in Sample(4) }
        \cup { [ZeroSecurityDefinitionReportProductMessage EXCEPT !.productId = one] : one \in Sample(4) }
        \cup { [ZeroSecurityDefinitionReportProductMessage EXCEPT !.productType = one] : one \in Sample(12) }
        \cup { [ZeroSecurityDefinitionReportProductMessage EXCEPT !.mifidRegulatedMarket = one] : one \in Sample(1) }
        \cup { [ZeroSecurityDefinitionReportProductMessage EXCEPT !.testMarketIndicator = one] : one \in Sample(1) }
        \cup { [ZeroSecurityDefinitionReportProductMessage EXCEPT !.stopsAllowed = one] : one \in Sample(1) }
        \cup { [ZeroSecurityDefinitionReportProductMessage EXCEPT !.optionsAllowed = one] : one \in Sample(1) }
        \cup { [ZeroSecurityDefinitionReportProductMessage EXCEPT !.udsOptionsAllowed = one] : one \in Sample(1) }
        \cup { [ZeroSecurityDefinitionReportProductMessage EXCEPT !.udsFuturesAllowed = one] : one \in Sample(1) }
        \cup { [ZeroSecurityDefinitionReportProductMessage EXCEPT !.massQuotesAllowed = one] : one \in Sample(1) }
        \cup { [ZeroSecurityDefinitionReportProductMessage EXCEPT !.rfqFuturesAllowed = one] : one \in Sample(1) }
        \cup { [ZeroSecurityDefinitionReportProductMessage EXCEPT !.rfqOptionsAllowed = one] : one \in Sample(1) }
        \cup { [ZeroSecurityDefinitionReportProductMessage EXCEPT !.crossingOrderFuturesAllowed = one] : one \in Sample(1) }
        \cup { [ZeroSecurityDefinitionReportProductMessage EXCEPT !.crossingOrderOptionsAllowed = one] : one \in Sample(1) }
        \cup { [ZeroSecurityDefinitionReportProductMessage EXCEPT !.selfBlockAllowed = one] : one \in Sample(1) }
        \cup { [ZeroSecurityDefinitionReportProductMessage EXCEPT !.productName = one] : one \in CheckedProductName }
        \cup { [ZeroSecurityDefinitionReportProductMessage EXCEPT !.productDesc = one] : one \in CheckedProductDesc }
        \cup { [ZeroSecurityDefinitionReportProductMessage EXCEPT !.productGroup = one] : one \in CheckedProductGroup }

(***************************************************************************)
(* Ip Request Users Group: 20 bytes                                        *)
(***************************************************************************)

IpRequestUsersGroup ==
    [ userId : Sample(20) ]

EncodeIpRequestUsersGroup(message) ==
    message.userId

DecodeIpRequestUsersGroup(bytes) ==
    LET userId == ReadBytes(bytes, 20) IN IF ~userId.ok THEN Fail ELSE
    Ok([ userId |-> userId.value ], userId.rest)

ZeroIpRequestUsersGroup ==
    [ userId |-> [i \in 1 .. 20 |-> 0] ]

(* Ip Request Users Group at zero, then each field in turn at the values it is checked at *)
CheckedIpRequestUsersGroup ==
    { ZeroIpRequestUsersGroup }
        \cup { [ZeroIpRequestUsersGroup EXCEPT !.userId = one] : one \in Sample(20) }

(* A run of Ip Request Users Group, written one after another *)
RECURSIVE EncodeIpRequestUsersGroupList(_)
EncodeIpRequestUsersGroupList(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeIpRequestUsersGroup(Head(messages)) \o EncodeIpRequestUsersGroupList(Tail(messages))

(* As many Ip Request Users Group as the field that counts them says *)
RECURSIVE ReadIpRequestUsersGroupList(_, _)
ReadIpRequestUsersGroupList(bytes, count) ==
    IF count = 0
    THEN Ok(<< >>, bytes)
    ELSE LET one == DecodeIpRequestUsersGroup(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadIpRequestUsersGroupList(one.rest, count - 1)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Ip Request Users Group of each kind, for the lists that carry them *)
OneIpRequestUsersGroup == { ZeroIpRequestUsersGroup }

(***************************************************************************)
(* Ip Request Users Groups                                                 *)
(***************************************************************************)

IpRequestUsersGroups ==
    [ blockLength         : Sample(2),
      ipRequestUsersGroup : SampleLists(OneIpRequestUsersGroup) ]

EncodeIpRequestUsersGroups(message) ==
    message.blockLength
        \o EncodeUIntLE(Len(message.ipRequestUsersGroup), 2)
        \o EncodeIpRequestUsersGroupList(message.ipRequestUsersGroup)

DecodeIpRequestUsersGroups(bytes) ==
    LET blockLength == ReadBytes(bytes, 2) IN IF ~blockLength.ok THEN Fail ELSE
    LET numInGroup == ReadUIntLE(blockLength.rest, 2) IN IF ~numInGroup.ok THEN Fail ELSE
    LET ipRequestUsersGroup == ReadIpRequestUsersGroupList(numInGroup.rest, numInGroup.value) IN IF ~ipRequestUsersGroup.ok THEN Fail ELSE
    Ok([ blockLength         |-> blockLength.value,
         ipRequestUsersGroup |-> ipRequestUsersGroup.value ], ipRequestUsersGroup.rest)

ZeroIpRequestUsersGroups ==
    [ blockLength         |-> [i \in 1 .. 2 |-> 0],
      ipRequestUsersGroup |-> << >> ]

(* Ip Request Users Groups at zero, then each field in turn at the values it is checked at *)
CheckedIpRequestUsersGroups ==
    { ZeroIpRequestUsersGroups }
        \cup { [ZeroIpRequestUsersGroups EXCEPT !.blockLength = one] : one \in Sample(2) }
        \cup { [ZeroIpRequestUsersGroups EXCEPT !.ipRequestUsersGroup = one] : one \in SampleLists(OneIpRequestUsersGroup) }

(***************************************************************************)
(* Ip Request Message                                                      *)
(***************************************************************************)

IpRequestMessage ==
    [ clientId             : Sample(4),
      ipRequestUsersGroups : IpRequestUsersGroups ]

EncodeIpRequestMessage(message) ==
    message.clientId
        \o EncodeIpRequestUsersGroups(message.ipRequestUsersGroups)

DecodeIpRequestMessage(bytes) ==
    LET clientId == ReadBytes(bytes, 4) IN IF ~clientId.ok THEN Fail ELSE
    LET ipRequestUsersGroups == DecodeIpRequestUsersGroups(clientId.rest) IN IF ~ipRequestUsersGroups.ok THEN Fail ELSE
    Ok([ clientId             |-> clientId.value,
         ipRequestUsersGroups |-> ipRequestUsersGroups.value ], ipRequestUsersGroups.rest)

ZeroIpRequestMessage ==
    [ clientId             |-> [i \in 1 .. 4 |-> 0],
      ipRequestUsersGroups |-> ZeroIpRequestUsersGroups ]

(* Ip Request Message at zero, then each field in turn at the values it is checked at *)
CheckedIpRequestMessage ==
    { ZeroIpRequestMessage }
        \cup { [ZeroIpRequestMessage EXCEPT !.clientId = one] : one \in Sample(4) }
        \cup { [ZeroIpRequestMessage EXCEPT !.ipRequestUsersGroups = one] : one \in CheckedIpRequestUsersGroups }

(***************************************************************************)
(* Ip Report Users Group: 88 bytes                                         *)
(***************************************************************************)

IpReportUsersGroup ==
    [ userId         : Sample(20),
      success        : Sample(1),
      ipAddress      : Sample(15),
      port           : Sample(2),
      ipSessionToken : Sample(50) ]

EncodeIpReportUsersGroup(message) ==
    message.userId
        \o message.success
        \o message.ipAddress
        \o message.port
        \o message.ipSessionToken

DecodeIpReportUsersGroup(bytes) ==
    LET userId == ReadBytes(bytes, 20) IN IF ~userId.ok THEN Fail ELSE
    LET success == ReadBytes(userId.rest, 1) IN IF ~success.ok THEN Fail ELSE
    LET ipAddress == ReadBytes(success.rest, 15) IN IF ~ipAddress.ok THEN Fail ELSE
    LET port == ReadBytes(ipAddress.rest, 2) IN IF ~port.ok THEN Fail ELSE
    LET ipSessionToken == ReadBytes(port.rest, 50) IN IF ~ipSessionToken.ok THEN Fail ELSE
    Ok([ userId         |-> userId.value,
         success        |-> success.value,
         ipAddress      |-> ipAddress.value,
         port           |-> port.value,
         ipSessionToken |-> ipSessionToken.value ], ipSessionToken.rest)

ZeroIpReportUsersGroup ==
    [ userId         |-> [i \in 1 .. 20 |-> 0],
      success        |-> [i \in 1 .. 1 |-> 0],
      ipAddress      |-> [i \in 1 .. 15 |-> 0],
      port           |-> [i \in 1 .. 2 |-> 0],
      ipSessionToken |-> [i \in 1 .. 50 |-> 0] ]

(* Ip Report Users Group at zero, then each field in turn at the values it is checked at *)
CheckedIpReportUsersGroup ==
    { ZeroIpReportUsersGroup }
        \cup { [ZeroIpReportUsersGroup EXCEPT !.userId = one] : one \in Sample(20) }
        \cup { [ZeroIpReportUsersGroup EXCEPT !.success = one] : one \in Sample(1) }
        \cup { [ZeroIpReportUsersGroup EXCEPT !.ipAddress = one] : one \in Sample(15) }
        \cup { [ZeroIpReportUsersGroup EXCEPT !.port = one] : one \in Sample(2) }
        \cup { [ZeroIpReportUsersGroup EXCEPT !.ipSessionToken = one] : one \in Sample(50) }

(* A run of Ip Report Users Group, written one after another *)
RECURSIVE EncodeIpReportUsersGroupList(_)
EncodeIpReportUsersGroupList(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeIpReportUsersGroup(Head(messages)) \o EncodeIpReportUsersGroupList(Tail(messages))

(* As many Ip Report Users Group as the field that counts them says *)
RECURSIVE ReadIpReportUsersGroupList(_, _)
ReadIpReportUsersGroupList(bytes, count) ==
    IF count = 0
    THEN Ok(<< >>, bytes)
    ELSE LET one == DecodeIpReportUsersGroup(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadIpReportUsersGroupList(one.rest, count - 1)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Ip Report Users Group of each kind, for the lists that carry them *)
OneIpReportUsersGroup == { ZeroIpReportUsersGroup }

(***************************************************************************)
(* Ip Report Users Groups                                                  *)
(***************************************************************************)

IpReportUsersGroups ==
    [ blockLength        : Sample(2),
      ipReportUsersGroup : SampleLists(OneIpReportUsersGroup) ]

EncodeIpReportUsersGroups(message) ==
    message.blockLength
        \o EncodeUIntLE(Len(message.ipReportUsersGroup), 2)
        \o EncodeIpReportUsersGroupList(message.ipReportUsersGroup)

DecodeIpReportUsersGroups(bytes) ==
    LET blockLength == ReadBytes(bytes, 2) IN IF ~blockLength.ok THEN Fail ELSE
    LET numInGroup == ReadUIntLE(blockLength.rest, 2) IN IF ~numInGroup.ok THEN Fail ELSE
    LET ipReportUsersGroup == ReadIpReportUsersGroupList(numInGroup.rest, numInGroup.value) IN IF ~ipReportUsersGroup.ok THEN Fail ELSE
    Ok([ blockLength        |-> blockLength.value,
         ipReportUsersGroup |-> ipReportUsersGroup.value ], ipReportUsersGroup.rest)

ZeroIpReportUsersGroups ==
    [ blockLength        |-> [i \in 1 .. 2 |-> 0],
      ipReportUsersGroup |-> << >> ]

(* Ip Report Users Groups at zero, then each field in turn at the values it is checked at *)
CheckedIpReportUsersGroups ==
    { ZeroIpReportUsersGroups }
        \cup { [ZeroIpReportUsersGroups EXCEPT !.blockLength = one] : one \in Sample(2) }
        \cup { [ZeroIpReportUsersGroups EXCEPT !.ipReportUsersGroup = one] : one \in SampleLists(OneIpReportUsersGroup) }

(***************************************************************************)
(* Ip Report Message                                                       *)
(***************************************************************************)

IpReportMessage ==
    [ exchangeCode        : Sample(4),
      text                : Sample(100),
      ipReportUsersGroups : IpReportUsersGroups ]

EncodeIpReportMessage(message) ==
    message.exchangeCode
        \o message.text
        \o EncodeIpReportUsersGroups(message.ipReportUsersGroups)

DecodeIpReportMessage(bytes) ==
    LET exchangeCode == ReadBytes(bytes, 4) IN IF ~exchangeCode.ok THEN Fail ELSE
    LET text == ReadBytes(exchangeCode.rest, 100) IN IF ~text.ok THEN Fail ELSE
    LET ipReportUsersGroups == DecodeIpReportUsersGroups(text.rest) IN IF ~ipReportUsersGroups.ok THEN Fail ELSE
    Ok([ exchangeCode        |-> exchangeCode.value,
         text                |-> text.value,
         ipReportUsersGroups |-> ipReportUsersGroups.value ], ipReportUsersGroups.rest)

ZeroIpReportMessage ==
    [ exchangeCode        |-> [i \in 1 .. 4 |-> 0],
      text                |-> [i \in 1 .. 100 |-> 0],
      ipReportUsersGroups |-> ZeroIpReportUsersGroups ]

(* Ip Report Message at zero, then each field in turn at the values it is checked at *)
CheckedIpReportMessage ==
    { ZeroIpReportMessage }
        \cup { [ZeroIpReportMessage EXCEPT !.exchangeCode = one] : one \in Sample(4) }
        \cup { [ZeroIpReportMessage EXCEPT !.text = one] : one \in Sample(100) }
        \cup { [ZeroIpReportMessage EXCEPT !.ipReportUsersGroups = one] : one \in CheckedIpReportUsersGroups }

(***************************************************************************)
(* Trader Logon Request Message: 106 bytes                                 *)
(***************************************************************************)

TraderLogonRequestMessage ==
    [ originatorUserId        : Sample(20),
      directElectronicAccess  : Sample(1),
      tradingCapacity         : Sample(1),
      liquidityProvision      : Sample(1),
      commodityDerivIndicator : Sample(1),
      investmentDecision      : Sample(8),
      executionDecision       : Sample(8),
      clientIdCode            : Sample(8),
      mifidId                 : Sample(8),
      rawData                 : Sample(50) ]

EncodeTraderLogonRequestMessage(message) ==
    message.originatorUserId
        \o message.directElectronicAccess
        \o message.tradingCapacity
        \o message.liquidityProvision
        \o message.commodityDerivIndicator
        \o message.investmentDecision
        \o message.executionDecision
        \o message.clientIdCode
        \o message.mifidId
        \o message.rawData

DecodeTraderLogonRequestMessage(bytes) ==
    LET originatorUserId == ReadBytes(bytes, 20) IN IF ~originatorUserId.ok THEN Fail ELSE
    LET directElectronicAccess == ReadBytes(originatorUserId.rest, 1) IN IF ~directElectronicAccess.ok THEN Fail ELSE
    LET tradingCapacity == ReadBytes(directElectronicAccess.rest, 1) IN IF ~tradingCapacity.ok THEN Fail ELSE
    LET liquidityProvision == ReadBytes(tradingCapacity.rest, 1) IN IF ~liquidityProvision.ok THEN Fail ELSE
    LET commodityDerivIndicator == ReadBytes(liquidityProvision.rest, 1) IN IF ~commodityDerivIndicator.ok THEN Fail ELSE
    LET investmentDecision == ReadBytes(commodityDerivIndicator.rest, 8) IN IF ~investmentDecision.ok THEN Fail ELSE
    LET executionDecision == ReadBytes(investmentDecision.rest, 8) IN IF ~executionDecision.ok THEN Fail ELSE
    LET clientIdCode == ReadBytes(executionDecision.rest, 8) IN IF ~clientIdCode.ok THEN Fail ELSE
    LET mifidId == ReadBytes(clientIdCode.rest, 8) IN IF ~mifidId.ok THEN Fail ELSE
    LET rawData == ReadBytes(mifidId.rest, 50) IN IF ~rawData.ok THEN Fail ELSE
    Ok([ originatorUserId        |-> originatorUserId.value,
         directElectronicAccess  |-> directElectronicAccess.value,
         tradingCapacity         |-> tradingCapacity.value,
         liquidityProvision      |-> liquidityProvision.value,
         commodityDerivIndicator |-> commodityDerivIndicator.value,
         investmentDecision      |-> investmentDecision.value,
         executionDecision       |-> executionDecision.value,
         clientIdCode            |-> clientIdCode.value,
         mifidId                 |-> mifidId.value,
         rawData                 |-> rawData.value ], rawData.rest)

ZeroTraderLogonRequestMessage ==
    [ originatorUserId        |-> [i \in 1 .. 20 |-> 0],
      directElectronicAccess  |-> [i \in 1 .. 1 |-> 0],
      tradingCapacity         |-> [i \in 1 .. 1 |-> 0],
      liquidityProvision      |-> [i \in 1 .. 1 |-> 0],
      commodityDerivIndicator |-> [i \in 1 .. 1 |-> 0],
      investmentDecision      |-> [i \in 1 .. 8 |-> 0],
      executionDecision       |-> [i \in 1 .. 8 |-> 0],
      clientIdCode            |-> [i \in 1 .. 8 |-> 0],
      mifidId                 |-> [i \in 1 .. 8 |-> 0],
      rawData                 |-> [i \in 1 .. 50 |-> 0] ]

(* Trader Logon Request Message at zero, then each field in turn at the values it is checked at *)
CheckedTraderLogonRequestMessage ==
    { ZeroTraderLogonRequestMessage }
        \cup { [ZeroTraderLogonRequestMessage EXCEPT !.originatorUserId = one] : one \in Sample(20) }
        \cup { [ZeroTraderLogonRequestMessage EXCEPT !.directElectronicAccess = one] : one \in Sample(1) }
        \cup { [ZeroTraderLogonRequestMessage EXCEPT !.tradingCapacity = one] : one \in Sample(1) }
        \cup { [ZeroTraderLogonRequestMessage EXCEPT !.liquidityProvision = one] : one \in Sample(1) }
        \cup { [ZeroTraderLogonRequestMessage EXCEPT !.commodityDerivIndicator = one] : one \in Sample(1) }
        \cup { [ZeroTraderLogonRequestMessage EXCEPT !.investmentDecision = one] : one \in Sample(8) }
        \cup { [ZeroTraderLogonRequestMessage EXCEPT !.executionDecision = one] : one \in Sample(8) }
        \cup { [ZeroTraderLogonRequestMessage EXCEPT !.clientIdCode = one] : one \in Sample(8) }
        \cup { [ZeroTraderLogonRequestMessage EXCEPT !.mifidId = one] : one \in Sample(8) }
        \cup { [ZeroTraderLogonRequestMessage EXCEPT !.rawData = one] : one \in Sample(50) }

(***************************************************************************)
(* Trader Logon Report Message: 128 bytes                                  *)
(***************************************************************************)

TraderLogonReportMessage ==
    [ originatorUserId : Sample(20),
      clientId         : Sample(4),
      exchangeCode     : Sample(4),
      text             : Sample(100) ]

EncodeTraderLogonReportMessage(message) ==
    message.originatorUserId
        \o message.clientId
        \o message.exchangeCode
        \o message.text

DecodeTraderLogonReportMessage(bytes) ==
    LET originatorUserId == ReadBytes(bytes, 20) IN IF ~originatorUserId.ok THEN Fail ELSE
    LET clientId == ReadBytes(originatorUserId.rest, 4) IN IF ~clientId.ok THEN Fail ELSE
    LET exchangeCode == ReadBytes(clientId.rest, 4) IN IF ~exchangeCode.ok THEN Fail ELSE
    LET text == ReadBytes(exchangeCode.rest, 100) IN IF ~text.ok THEN Fail ELSE
    Ok([ originatorUserId |-> originatorUserId.value,
         clientId         |-> clientId.value,
         exchangeCode     |-> exchangeCode.value,
         text             |-> text.value ], text.rest)

ZeroTraderLogonReportMessage ==
    [ originatorUserId |-> [i \in 1 .. 20 |-> 0],
      clientId         |-> [i \in 1 .. 4 |-> 0],
      exchangeCode     |-> [i \in 1 .. 4 |-> 0],
      text             |-> [i \in 1 .. 100 |-> 0] ]

(* Trader Logon Report Message at zero, then each field in turn at the values it is checked at *)
CheckedTraderLogonReportMessage ==
    { ZeroTraderLogonReportMessage }
        \cup { [ZeroTraderLogonReportMessage EXCEPT !.originatorUserId = one] : one \in Sample(20) }
        \cup { [ZeroTraderLogonReportMessage EXCEPT !.clientId = one] : one \in Sample(4) }
        \cup { [ZeroTraderLogonReportMessage EXCEPT !.exchangeCode = one] : one \in Sample(4) }
        \cup { [ZeroTraderLogonReportMessage EXCEPT !.text = one] : one \in Sample(100) }

(***************************************************************************)
(* Trader Logout Request Message: 20 bytes                                 *)
(***************************************************************************)

TraderLogoutRequestMessage ==
    [ originatorUserId : Sample(20) ]

EncodeTraderLogoutRequestMessage(message) ==
    message.originatorUserId

DecodeTraderLogoutRequestMessage(bytes) ==
    LET originatorUserId == ReadBytes(bytes, 20) IN IF ~originatorUserId.ok THEN Fail ELSE
    Ok([ originatorUserId |-> originatorUserId.value ], originatorUserId.rest)

ZeroTraderLogoutRequestMessage ==
    [ originatorUserId |-> [i \in 1 .. 20 |-> 0] ]

(* Trader Logout Request Message at zero, then each field in turn at the values it is checked at *)
CheckedTraderLogoutRequestMessage ==
    { ZeroTraderLogoutRequestMessage }
        \cup { [ZeroTraderLogoutRequestMessage EXCEPT !.originatorUserId = one] : one \in Sample(20) }

(***************************************************************************)
(* Trader Logout Report Message: 124 bytes                                 *)
(***************************************************************************)

TraderLogoutReportMessage ==
    [ originatorUserId : Sample(20),
      exchangeCode     : Sample(4),
      text             : Sample(100) ]

EncodeTraderLogoutReportMessage(message) ==
    message.originatorUserId
        \o message.exchangeCode
        \o message.text

DecodeTraderLogoutReportMessage(bytes) ==
    LET originatorUserId == ReadBytes(bytes, 20) IN IF ~originatorUserId.ok THEN Fail ELSE
    LET exchangeCode == ReadBytes(originatorUserId.rest, 4) IN IF ~exchangeCode.ok THEN Fail ELSE
    LET text == ReadBytes(exchangeCode.rest, 100) IN IF ~text.ok THEN Fail ELSE
    Ok([ originatorUserId |-> originatorUserId.value,
         exchangeCode     |-> exchangeCode.value,
         text             |-> text.value ], text.rest)

ZeroTraderLogoutReportMessage ==
    [ originatorUserId |-> [i \in 1 .. 20 |-> 0],
      exchangeCode     |-> [i \in 1 .. 4 |-> 0],
      text             |-> [i \in 1 .. 100 |-> 0] ]

(* Trader Logout Report Message at zero, then each field in turn at the values it is checked at *)
CheckedTraderLogoutReportMessage ==
    { ZeroTraderLogoutReportMessage }
        \cup { [ZeroTraderLogoutReportMessage EXCEPT !.originatorUserId = one] : one \in Sample(20) }
        \cup { [ZeroTraderLogoutReportMessage EXCEPT !.exchangeCode = one] : one \in Sample(4) }
        \cup { [ZeroTraderLogoutReportMessage EXCEPT !.text = one] : one \in Sample(100) }

(***************************************************************************)
(* New Order Request Message: 327 bytes                                    *)
(***************************************************************************)

NewOrderRequestMessage ==
    [ priceOptional                  : Sample(8),
      orderQty                       : Sample(8),
      symbol                         : Sample(4),
      timeInForce                    : Sample(1),
      side                           : Sample(1),
      originatorUserId               : Sample(20),
      ordType                        : Sample(1),
      manualOrderIndicator           : Sample(1),
      clOrdId                        : Sample(8),
      maxShow                        : Sample(8),
      stopPx                         : Sample(8),
      giveUpClearingFirm             : Sample(4),
      clearingFirm                   : Sample(4),
      selfMatchPreventionId          : Sample(8),
      expireDate                     : Sample(2),
      selfMatchPreventionInstruction : Sample(1),
      execInst                       : Sample(1),
      directElectronicAccess         : Sample(1),
      tradingCapacity                : Sample(1),
      liquidityProvision             : Sample(1),
      commodityDerivIndicator        : Sample(1),
      investmentDecision             : Sample(8),
      executionDecision              : Sample(8),
      clientIdCode                   : Sample(8),
      mifidId                        : Sample(8),
      custOrderHandlingInst          : Sample(1),
      positionEffect                 : Sample(1),
      allocHandlInst                 : Sample(1),
      priceType                      : Sample(1),
      clearingAccount                : Sample(14),
      customerAccountRefId           : Sample(12),
      memo                           : Sample(30),
      allocationAccount              : Sample(20),
      onBehalfOfCompId               : Sample(41),
      onBehalfOfSubId                : Sample(41),
      onBehalfOfLocationId           : Sample(41) ]

EncodeNewOrderRequestMessage(message) ==
    message.priceOptional
        \o message.orderQty
        \o message.symbol
        \o message.timeInForce
        \o message.side
        \o message.originatorUserId
        \o message.ordType
        \o message.manualOrderIndicator
        \o message.clOrdId
        \o message.maxShow
        \o message.stopPx
        \o message.giveUpClearingFirm
        \o message.clearingFirm
        \o message.selfMatchPreventionId
        \o message.expireDate
        \o message.selfMatchPreventionInstruction
        \o message.execInst
        \o message.directElectronicAccess
        \o message.tradingCapacity
        \o message.liquidityProvision
        \o message.commodityDerivIndicator
        \o message.investmentDecision
        \o message.executionDecision
        \o message.clientIdCode
        \o message.mifidId
        \o message.custOrderHandlingInst
        \o message.positionEffect
        \o message.allocHandlInst
        \o message.priceType
        \o message.clearingAccount
        \o message.customerAccountRefId
        \o message.memo
        \o message.allocationAccount
        \o message.onBehalfOfCompId
        \o message.onBehalfOfSubId
        \o message.onBehalfOfLocationId

DecodeNewOrderRequestMessage(bytes) ==
    LET priceOptional == ReadBytes(bytes, 8) IN IF ~priceOptional.ok THEN Fail ELSE
    LET orderQty == ReadBytes(priceOptional.rest, 8) IN IF ~orderQty.ok THEN Fail ELSE
    LET symbol == ReadBytes(orderQty.rest, 4) IN IF ~symbol.ok THEN Fail ELSE
    LET timeInForce == ReadBytes(symbol.rest, 1) IN IF ~timeInForce.ok THEN Fail ELSE
    LET side == ReadBytes(timeInForce.rest, 1) IN IF ~side.ok THEN Fail ELSE
    LET originatorUserId == ReadBytes(side.rest, 20) IN IF ~originatorUserId.ok THEN Fail ELSE
    LET ordType == ReadBytes(originatorUserId.rest, 1) IN IF ~ordType.ok THEN Fail ELSE
    LET manualOrderIndicator == ReadBytes(ordType.rest, 1) IN IF ~manualOrderIndicator.ok THEN Fail ELSE
    LET clOrdId == ReadBytes(manualOrderIndicator.rest, 8) IN IF ~clOrdId.ok THEN Fail ELSE
    LET maxShow == ReadBytes(clOrdId.rest, 8) IN IF ~maxShow.ok THEN Fail ELSE
    LET stopPx == ReadBytes(maxShow.rest, 8) IN IF ~stopPx.ok THEN Fail ELSE
    LET giveUpClearingFirm == ReadBytes(stopPx.rest, 4) IN IF ~giveUpClearingFirm.ok THEN Fail ELSE
    LET clearingFirm == ReadBytes(giveUpClearingFirm.rest, 4) IN IF ~clearingFirm.ok THEN Fail ELSE
    LET selfMatchPreventionId == ReadBytes(clearingFirm.rest, 8) IN IF ~selfMatchPreventionId.ok THEN Fail ELSE
    LET expireDate == ReadBytes(selfMatchPreventionId.rest, 2) IN IF ~expireDate.ok THEN Fail ELSE
    LET selfMatchPreventionInstruction == ReadBytes(expireDate.rest, 1) IN IF ~selfMatchPreventionInstruction.ok THEN Fail ELSE
    LET execInst == ReadBytes(selfMatchPreventionInstruction.rest, 1) IN IF ~execInst.ok THEN Fail ELSE
    LET directElectronicAccess == ReadBytes(execInst.rest, 1) IN IF ~directElectronicAccess.ok THEN Fail ELSE
    LET tradingCapacity == ReadBytes(directElectronicAccess.rest, 1) IN IF ~tradingCapacity.ok THEN Fail ELSE
    LET liquidityProvision == ReadBytes(tradingCapacity.rest, 1) IN IF ~liquidityProvision.ok THEN Fail ELSE
    LET commodityDerivIndicator == ReadBytes(liquidityProvision.rest, 1) IN IF ~commodityDerivIndicator.ok THEN Fail ELSE
    LET investmentDecision == ReadBytes(commodityDerivIndicator.rest, 8) IN IF ~investmentDecision.ok THEN Fail ELSE
    LET executionDecision == ReadBytes(investmentDecision.rest, 8) IN IF ~executionDecision.ok THEN Fail ELSE
    LET clientIdCode == ReadBytes(executionDecision.rest, 8) IN IF ~clientIdCode.ok THEN Fail ELSE
    LET mifidId == ReadBytes(clientIdCode.rest, 8) IN IF ~mifidId.ok THEN Fail ELSE
    LET custOrderHandlingInst == ReadBytes(mifidId.rest, 1) IN IF ~custOrderHandlingInst.ok THEN Fail ELSE
    LET positionEffect == ReadBytes(custOrderHandlingInst.rest, 1) IN IF ~positionEffect.ok THEN Fail ELSE
    LET allocHandlInst == ReadBytes(positionEffect.rest, 1) IN IF ~allocHandlInst.ok THEN Fail ELSE
    LET priceType == ReadBytes(allocHandlInst.rest, 1) IN IF ~priceType.ok THEN Fail ELSE
    LET clearingAccount == ReadBytes(priceType.rest, 14) IN IF ~clearingAccount.ok THEN Fail ELSE
    LET customerAccountRefId == ReadBytes(clearingAccount.rest, 12) IN IF ~customerAccountRefId.ok THEN Fail ELSE
    LET memo == ReadBytes(customerAccountRefId.rest, 30) IN IF ~memo.ok THEN Fail ELSE
    LET allocationAccount == ReadBytes(memo.rest, 20) IN IF ~allocationAccount.ok THEN Fail ELSE
    LET onBehalfOfCompId == ReadBytes(allocationAccount.rest, 41) IN IF ~onBehalfOfCompId.ok THEN Fail ELSE
    LET onBehalfOfSubId == ReadBytes(onBehalfOfCompId.rest, 41) IN IF ~onBehalfOfSubId.ok THEN Fail ELSE
    LET onBehalfOfLocationId == ReadBytes(onBehalfOfSubId.rest, 41) IN IF ~onBehalfOfLocationId.ok THEN Fail ELSE
    Ok([ priceOptional                  |-> priceOptional.value,
         orderQty                       |-> orderQty.value,
         symbol                         |-> symbol.value,
         timeInForce                    |-> timeInForce.value,
         side                           |-> side.value,
         originatorUserId               |-> originatorUserId.value,
         ordType                        |-> ordType.value,
         manualOrderIndicator           |-> manualOrderIndicator.value,
         clOrdId                        |-> clOrdId.value,
         maxShow                        |-> maxShow.value,
         stopPx                         |-> stopPx.value,
         giveUpClearingFirm             |-> giveUpClearingFirm.value,
         clearingFirm                   |-> clearingFirm.value,
         selfMatchPreventionId          |-> selfMatchPreventionId.value,
         expireDate                     |-> expireDate.value,
         selfMatchPreventionInstruction |-> selfMatchPreventionInstruction.value,
         execInst                       |-> execInst.value,
         directElectronicAccess         |-> directElectronicAccess.value,
         tradingCapacity                |-> tradingCapacity.value,
         liquidityProvision             |-> liquidityProvision.value,
         commodityDerivIndicator        |-> commodityDerivIndicator.value,
         investmentDecision             |-> investmentDecision.value,
         executionDecision              |-> executionDecision.value,
         clientIdCode                   |-> clientIdCode.value,
         mifidId                        |-> mifidId.value,
         custOrderHandlingInst          |-> custOrderHandlingInst.value,
         positionEffect                 |-> positionEffect.value,
         allocHandlInst                 |-> allocHandlInst.value,
         priceType                      |-> priceType.value,
         clearingAccount                |-> clearingAccount.value,
         customerAccountRefId           |-> customerAccountRefId.value,
         memo                           |-> memo.value,
         allocationAccount              |-> allocationAccount.value,
         onBehalfOfCompId               |-> onBehalfOfCompId.value,
         onBehalfOfSubId                |-> onBehalfOfSubId.value,
         onBehalfOfLocationId           |-> onBehalfOfLocationId.value ], onBehalfOfLocationId.rest)

ZeroNewOrderRequestMessage ==
    [ priceOptional                  |-> [i \in 1 .. 8 |-> 0],
      orderQty                       |-> [i \in 1 .. 8 |-> 0],
      symbol                         |-> [i \in 1 .. 4 |-> 0],
      timeInForce                    |-> [i \in 1 .. 1 |-> 0],
      side                           |-> [i \in 1 .. 1 |-> 0],
      originatorUserId               |-> [i \in 1 .. 20 |-> 0],
      ordType                        |-> [i \in 1 .. 1 |-> 0],
      manualOrderIndicator           |-> [i \in 1 .. 1 |-> 0],
      clOrdId                        |-> [i \in 1 .. 8 |-> 0],
      maxShow                        |-> [i \in 1 .. 8 |-> 0],
      stopPx                         |-> [i \in 1 .. 8 |-> 0],
      giveUpClearingFirm             |-> [i \in 1 .. 4 |-> 0],
      clearingFirm                   |-> [i \in 1 .. 4 |-> 0],
      selfMatchPreventionId          |-> [i \in 1 .. 8 |-> 0],
      expireDate                     |-> [i \in 1 .. 2 |-> 0],
      selfMatchPreventionInstruction |-> [i \in 1 .. 1 |-> 0],
      execInst                       |-> [i \in 1 .. 1 |-> 0],
      directElectronicAccess         |-> [i \in 1 .. 1 |-> 0],
      tradingCapacity                |-> [i \in 1 .. 1 |-> 0],
      liquidityProvision             |-> [i \in 1 .. 1 |-> 0],
      commodityDerivIndicator        |-> [i \in 1 .. 1 |-> 0],
      investmentDecision             |-> [i \in 1 .. 8 |-> 0],
      executionDecision              |-> [i \in 1 .. 8 |-> 0],
      clientIdCode                   |-> [i \in 1 .. 8 |-> 0],
      mifidId                        |-> [i \in 1 .. 8 |-> 0],
      custOrderHandlingInst          |-> [i \in 1 .. 1 |-> 0],
      positionEffect                 |-> [i \in 1 .. 1 |-> 0],
      allocHandlInst                 |-> [i \in 1 .. 1 |-> 0],
      priceType                      |-> [i \in 1 .. 1 |-> 0],
      clearingAccount                |-> [i \in 1 .. 14 |-> 0],
      customerAccountRefId           |-> [i \in 1 .. 12 |-> 0],
      memo                           |-> [i \in 1 .. 30 |-> 0],
      allocationAccount              |-> [i \in 1 .. 20 |-> 0],
      onBehalfOfCompId               |-> [i \in 1 .. 41 |-> 0],
      onBehalfOfSubId                |-> [i \in 1 .. 41 |-> 0],
      onBehalfOfLocationId           |-> [i \in 1 .. 41 |-> 0] ]

(* New Order Request Message at zero, then each field in turn at the values it is checked at *)
CheckedNewOrderRequestMessage ==
    { ZeroNewOrderRequestMessage }
        \cup { [ZeroNewOrderRequestMessage EXCEPT !.priceOptional = one] : one \in Sample(8) }
        \cup { [ZeroNewOrderRequestMessage EXCEPT !.orderQty = one] : one \in Sample(8) }
        \cup { [ZeroNewOrderRequestMessage EXCEPT !.symbol = one] : one \in Sample(4) }
        \cup { [ZeroNewOrderRequestMessage EXCEPT !.timeInForce = one] : one \in Sample(1) }
        \cup { [ZeroNewOrderRequestMessage EXCEPT !.side = one] : one \in Sample(1) }
        \cup { [ZeroNewOrderRequestMessage EXCEPT !.originatorUserId = one] : one \in Sample(20) }
        \cup { [ZeroNewOrderRequestMessage EXCEPT !.ordType = one] : one \in Sample(1) }
        \cup { [ZeroNewOrderRequestMessage EXCEPT !.manualOrderIndicator = one] : one \in Sample(1) }
        \cup { [ZeroNewOrderRequestMessage EXCEPT !.clOrdId = one] : one \in Sample(8) }
        \cup { [ZeroNewOrderRequestMessage EXCEPT !.maxShow = one] : one \in Sample(8) }
        \cup { [ZeroNewOrderRequestMessage EXCEPT !.stopPx = one] : one \in Sample(8) }
        \cup { [ZeroNewOrderRequestMessage EXCEPT !.giveUpClearingFirm = one] : one \in Sample(4) }
        \cup { [ZeroNewOrderRequestMessage EXCEPT !.clearingFirm = one] : one \in Sample(4) }
        \cup { [ZeroNewOrderRequestMessage EXCEPT !.selfMatchPreventionId = one] : one \in Sample(8) }
        \cup { [ZeroNewOrderRequestMessage EXCEPT !.expireDate = one] : one \in Sample(2) }
        \cup { [ZeroNewOrderRequestMessage EXCEPT !.selfMatchPreventionInstruction = one] : one \in Sample(1) }
        \cup { [ZeroNewOrderRequestMessage EXCEPT !.execInst = one] : one \in Sample(1) }
        \cup { [ZeroNewOrderRequestMessage EXCEPT !.directElectronicAccess = one] : one \in Sample(1) }
        \cup { [ZeroNewOrderRequestMessage EXCEPT !.tradingCapacity = one] : one \in Sample(1) }
        \cup { [ZeroNewOrderRequestMessage EXCEPT !.liquidityProvision = one] : one \in Sample(1) }
        \cup { [ZeroNewOrderRequestMessage EXCEPT !.commodityDerivIndicator = one] : one \in Sample(1) }
        \cup { [ZeroNewOrderRequestMessage EXCEPT !.investmentDecision = one] : one \in Sample(8) }
        \cup { [ZeroNewOrderRequestMessage EXCEPT !.executionDecision = one] : one \in Sample(8) }
        \cup { [ZeroNewOrderRequestMessage EXCEPT !.clientIdCode = one] : one \in Sample(8) }
        \cup { [ZeroNewOrderRequestMessage EXCEPT !.mifidId = one] : one \in Sample(8) }
        \cup { [ZeroNewOrderRequestMessage EXCEPT !.custOrderHandlingInst = one] : one \in Sample(1) }
        \cup { [ZeroNewOrderRequestMessage EXCEPT !.positionEffect = one] : one \in Sample(1) }
        \cup { [ZeroNewOrderRequestMessage EXCEPT !.allocHandlInst = one] : one \in Sample(1) }
        \cup { [ZeroNewOrderRequestMessage EXCEPT !.priceType = one] : one \in Sample(1) }
        \cup { [ZeroNewOrderRequestMessage EXCEPT !.clearingAccount = one] : one \in Sample(14) }
        \cup { [ZeroNewOrderRequestMessage EXCEPT !.customerAccountRefId = one] : one \in Sample(12) }
        \cup { [ZeroNewOrderRequestMessage EXCEPT !.memo = one] : one \in Sample(30) }
        \cup { [ZeroNewOrderRequestMessage EXCEPT !.allocationAccount = one] : one \in Sample(20) }
        \cup { [ZeroNewOrderRequestMessage EXCEPT !.onBehalfOfCompId = one] : one \in Sample(41) }
        \cup { [ZeroNewOrderRequestMessage EXCEPT !.onBehalfOfSubId = one] : one \in Sample(41) }
        \cup { [ZeroNewOrderRequestMessage EXCEPT !.onBehalfOfLocationId = one] : one \in Sample(41) }

(***************************************************************************)
(* Cancel Replace Request Message: 333 bytes                               *)
(***************************************************************************)

CancelReplaceRequestMessage ==
    [ priceOptional                  : Sample(8),
      orderQty                       : Sample(8),
      symbol                         : Sample(4),
      timeInForce                    : Sample(1),
      side                           : Sample(1),
      originatorUserId               : Sample(20),
      ordType                        : Sample(1),
      manualOrderIndicator           : Sample(1),
      clOrdId                        : Sample(8),
      origClOrdId                    : Sample(8),
      maxShow                        : Sample(8),
      stopPx                         : Sample(8),
      giveUpClearingFirm             : Sample(4),
      clearingFirm                   : Sample(4),
      selfMatchPreventionId          : Sample(8),
      expireDate                     : Sample(2),
      selfMatchPreventionInstruction : Sample(1),
      execInst                       : Sample(1),
      directElectronicAccess         : Sample(1),
      tradingCapacity                : Sample(1),
      liquidityProvision             : Sample(1),
      commodityDerivIndicator        : Sample(1),
      investmentDecision             : Sample(8),
      executionDecision              : Sample(8),
      clientIdCode                   : Sample(8),
      mifidId                        : Sample(8),
      allocHandlInst                 : Sample(1),
      priceType                      : Sample(1),
      clearingAccount                : Sample(14),
      customerAccountRefId           : Sample(12),
      memo                           : Sample(30),
      allocationAccount              : Sample(20),
      onBehalfOfCompId               : Sample(41),
      onBehalfOfSubId                : Sample(41),
      onBehalfOfLocationId           : Sample(41) ]

EncodeCancelReplaceRequestMessage(message) ==
    message.priceOptional
        \o message.orderQty
        \o message.symbol
        \o message.timeInForce
        \o message.side
        \o message.originatorUserId
        \o message.ordType
        \o message.manualOrderIndicator
        \o message.clOrdId
        \o message.origClOrdId
        \o message.maxShow
        \o message.stopPx
        \o message.giveUpClearingFirm
        \o message.clearingFirm
        \o message.selfMatchPreventionId
        \o message.expireDate
        \o message.selfMatchPreventionInstruction
        \o message.execInst
        \o message.directElectronicAccess
        \o message.tradingCapacity
        \o message.liquidityProvision
        \o message.commodityDerivIndicator
        \o message.investmentDecision
        \o message.executionDecision
        \o message.clientIdCode
        \o message.mifidId
        \o message.allocHandlInst
        \o message.priceType
        \o message.clearingAccount
        \o message.customerAccountRefId
        \o message.memo
        \o message.allocationAccount
        \o message.onBehalfOfCompId
        \o message.onBehalfOfSubId
        \o message.onBehalfOfLocationId

DecodeCancelReplaceRequestMessage(bytes) ==
    LET priceOptional == ReadBytes(bytes, 8) IN IF ~priceOptional.ok THEN Fail ELSE
    LET orderQty == ReadBytes(priceOptional.rest, 8) IN IF ~orderQty.ok THEN Fail ELSE
    LET symbol == ReadBytes(orderQty.rest, 4) IN IF ~symbol.ok THEN Fail ELSE
    LET timeInForce == ReadBytes(symbol.rest, 1) IN IF ~timeInForce.ok THEN Fail ELSE
    LET side == ReadBytes(timeInForce.rest, 1) IN IF ~side.ok THEN Fail ELSE
    LET originatorUserId == ReadBytes(side.rest, 20) IN IF ~originatorUserId.ok THEN Fail ELSE
    LET ordType == ReadBytes(originatorUserId.rest, 1) IN IF ~ordType.ok THEN Fail ELSE
    LET manualOrderIndicator == ReadBytes(ordType.rest, 1) IN IF ~manualOrderIndicator.ok THEN Fail ELSE
    LET clOrdId == ReadBytes(manualOrderIndicator.rest, 8) IN IF ~clOrdId.ok THEN Fail ELSE
    LET origClOrdId == ReadBytes(clOrdId.rest, 8) IN IF ~origClOrdId.ok THEN Fail ELSE
    LET maxShow == ReadBytes(origClOrdId.rest, 8) IN IF ~maxShow.ok THEN Fail ELSE
    LET stopPx == ReadBytes(maxShow.rest, 8) IN IF ~stopPx.ok THEN Fail ELSE
    LET giveUpClearingFirm == ReadBytes(stopPx.rest, 4) IN IF ~giveUpClearingFirm.ok THEN Fail ELSE
    LET clearingFirm == ReadBytes(giveUpClearingFirm.rest, 4) IN IF ~clearingFirm.ok THEN Fail ELSE
    LET selfMatchPreventionId == ReadBytes(clearingFirm.rest, 8) IN IF ~selfMatchPreventionId.ok THEN Fail ELSE
    LET expireDate == ReadBytes(selfMatchPreventionId.rest, 2) IN IF ~expireDate.ok THEN Fail ELSE
    LET selfMatchPreventionInstruction == ReadBytes(expireDate.rest, 1) IN IF ~selfMatchPreventionInstruction.ok THEN Fail ELSE
    LET execInst == ReadBytes(selfMatchPreventionInstruction.rest, 1) IN IF ~execInst.ok THEN Fail ELSE
    LET directElectronicAccess == ReadBytes(execInst.rest, 1) IN IF ~directElectronicAccess.ok THEN Fail ELSE
    LET tradingCapacity == ReadBytes(directElectronicAccess.rest, 1) IN IF ~tradingCapacity.ok THEN Fail ELSE
    LET liquidityProvision == ReadBytes(tradingCapacity.rest, 1) IN IF ~liquidityProvision.ok THEN Fail ELSE
    LET commodityDerivIndicator == ReadBytes(liquidityProvision.rest, 1) IN IF ~commodityDerivIndicator.ok THEN Fail ELSE
    LET investmentDecision == ReadBytes(commodityDerivIndicator.rest, 8) IN IF ~investmentDecision.ok THEN Fail ELSE
    LET executionDecision == ReadBytes(investmentDecision.rest, 8) IN IF ~executionDecision.ok THEN Fail ELSE
    LET clientIdCode == ReadBytes(executionDecision.rest, 8) IN IF ~clientIdCode.ok THEN Fail ELSE
    LET mifidId == ReadBytes(clientIdCode.rest, 8) IN IF ~mifidId.ok THEN Fail ELSE
    LET allocHandlInst == ReadBytes(mifidId.rest, 1) IN IF ~allocHandlInst.ok THEN Fail ELSE
    LET priceType == ReadBytes(allocHandlInst.rest, 1) IN IF ~priceType.ok THEN Fail ELSE
    LET clearingAccount == ReadBytes(priceType.rest, 14) IN IF ~clearingAccount.ok THEN Fail ELSE
    LET customerAccountRefId == ReadBytes(clearingAccount.rest, 12) IN IF ~customerAccountRefId.ok THEN Fail ELSE
    LET memo == ReadBytes(customerAccountRefId.rest, 30) IN IF ~memo.ok THEN Fail ELSE
    LET allocationAccount == ReadBytes(memo.rest, 20) IN IF ~allocationAccount.ok THEN Fail ELSE
    LET onBehalfOfCompId == ReadBytes(allocationAccount.rest, 41) IN IF ~onBehalfOfCompId.ok THEN Fail ELSE
    LET onBehalfOfSubId == ReadBytes(onBehalfOfCompId.rest, 41) IN IF ~onBehalfOfSubId.ok THEN Fail ELSE
    LET onBehalfOfLocationId == ReadBytes(onBehalfOfSubId.rest, 41) IN IF ~onBehalfOfLocationId.ok THEN Fail ELSE
    Ok([ priceOptional                  |-> priceOptional.value,
         orderQty                       |-> orderQty.value,
         symbol                         |-> symbol.value,
         timeInForce                    |-> timeInForce.value,
         side                           |-> side.value,
         originatorUserId               |-> originatorUserId.value,
         ordType                        |-> ordType.value,
         manualOrderIndicator           |-> manualOrderIndicator.value,
         clOrdId                        |-> clOrdId.value,
         origClOrdId                    |-> origClOrdId.value,
         maxShow                        |-> maxShow.value,
         stopPx                         |-> stopPx.value,
         giveUpClearingFirm             |-> giveUpClearingFirm.value,
         clearingFirm                   |-> clearingFirm.value,
         selfMatchPreventionId          |-> selfMatchPreventionId.value,
         expireDate                     |-> expireDate.value,
         selfMatchPreventionInstruction |-> selfMatchPreventionInstruction.value,
         execInst                       |-> execInst.value,
         directElectronicAccess         |-> directElectronicAccess.value,
         tradingCapacity                |-> tradingCapacity.value,
         liquidityProvision             |-> liquidityProvision.value,
         commodityDerivIndicator        |-> commodityDerivIndicator.value,
         investmentDecision             |-> investmentDecision.value,
         executionDecision              |-> executionDecision.value,
         clientIdCode                   |-> clientIdCode.value,
         mifidId                        |-> mifidId.value,
         allocHandlInst                 |-> allocHandlInst.value,
         priceType                      |-> priceType.value,
         clearingAccount                |-> clearingAccount.value,
         customerAccountRefId           |-> customerAccountRefId.value,
         memo                           |-> memo.value,
         allocationAccount              |-> allocationAccount.value,
         onBehalfOfCompId               |-> onBehalfOfCompId.value,
         onBehalfOfSubId                |-> onBehalfOfSubId.value,
         onBehalfOfLocationId           |-> onBehalfOfLocationId.value ], onBehalfOfLocationId.rest)

ZeroCancelReplaceRequestMessage ==
    [ priceOptional                  |-> [i \in 1 .. 8 |-> 0],
      orderQty                       |-> [i \in 1 .. 8 |-> 0],
      symbol                         |-> [i \in 1 .. 4 |-> 0],
      timeInForce                    |-> [i \in 1 .. 1 |-> 0],
      side                           |-> [i \in 1 .. 1 |-> 0],
      originatorUserId               |-> [i \in 1 .. 20 |-> 0],
      ordType                        |-> [i \in 1 .. 1 |-> 0],
      manualOrderIndicator           |-> [i \in 1 .. 1 |-> 0],
      clOrdId                        |-> [i \in 1 .. 8 |-> 0],
      origClOrdId                    |-> [i \in 1 .. 8 |-> 0],
      maxShow                        |-> [i \in 1 .. 8 |-> 0],
      stopPx                         |-> [i \in 1 .. 8 |-> 0],
      giveUpClearingFirm             |-> [i \in 1 .. 4 |-> 0],
      clearingFirm                   |-> [i \in 1 .. 4 |-> 0],
      selfMatchPreventionId          |-> [i \in 1 .. 8 |-> 0],
      expireDate                     |-> [i \in 1 .. 2 |-> 0],
      selfMatchPreventionInstruction |-> [i \in 1 .. 1 |-> 0],
      execInst                       |-> [i \in 1 .. 1 |-> 0],
      directElectronicAccess         |-> [i \in 1 .. 1 |-> 0],
      tradingCapacity                |-> [i \in 1 .. 1 |-> 0],
      liquidityProvision             |-> [i \in 1 .. 1 |-> 0],
      commodityDerivIndicator        |-> [i \in 1 .. 1 |-> 0],
      investmentDecision             |-> [i \in 1 .. 8 |-> 0],
      executionDecision              |-> [i \in 1 .. 8 |-> 0],
      clientIdCode                   |-> [i \in 1 .. 8 |-> 0],
      mifidId                        |-> [i \in 1 .. 8 |-> 0],
      allocHandlInst                 |-> [i \in 1 .. 1 |-> 0],
      priceType                      |-> [i \in 1 .. 1 |-> 0],
      clearingAccount                |-> [i \in 1 .. 14 |-> 0],
      customerAccountRefId           |-> [i \in 1 .. 12 |-> 0],
      memo                           |-> [i \in 1 .. 30 |-> 0],
      allocationAccount              |-> [i \in 1 .. 20 |-> 0],
      onBehalfOfCompId               |-> [i \in 1 .. 41 |-> 0],
      onBehalfOfSubId                |-> [i \in 1 .. 41 |-> 0],
      onBehalfOfLocationId           |-> [i \in 1 .. 41 |-> 0] ]

(* Cancel Replace Request Message at zero, then each field in turn at the values it is checked at *)
CheckedCancelReplaceRequestMessage ==
    { ZeroCancelReplaceRequestMessage }
        \cup { [ZeroCancelReplaceRequestMessage EXCEPT !.priceOptional = one] : one \in Sample(8) }
        \cup { [ZeroCancelReplaceRequestMessage EXCEPT !.orderQty = one] : one \in Sample(8) }
        \cup { [ZeroCancelReplaceRequestMessage EXCEPT !.symbol = one] : one \in Sample(4) }
        \cup { [ZeroCancelReplaceRequestMessage EXCEPT !.timeInForce = one] : one \in Sample(1) }
        \cup { [ZeroCancelReplaceRequestMessage EXCEPT !.side = one] : one \in Sample(1) }
        \cup { [ZeroCancelReplaceRequestMessage EXCEPT !.originatorUserId = one] : one \in Sample(20) }
        \cup { [ZeroCancelReplaceRequestMessage EXCEPT !.ordType = one] : one \in Sample(1) }
        \cup { [ZeroCancelReplaceRequestMessage EXCEPT !.manualOrderIndicator = one] : one \in Sample(1) }
        \cup { [ZeroCancelReplaceRequestMessage EXCEPT !.clOrdId = one] : one \in Sample(8) }
        \cup { [ZeroCancelReplaceRequestMessage EXCEPT !.origClOrdId = one] : one \in Sample(8) }
        \cup { [ZeroCancelReplaceRequestMessage EXCEPT !.maxShow = one] : one \in Sample(8) }
        \cup { [ZeroCancelReplaceRequestMessage EXCEPT !.stopPx = one] : one \in Sample(8) }
        \cup { [ZeroCancelReplaceRequestMessage EXCEPT !.giveUpClearingFirm = one] : one \in Sample(4) }
        \cup { [ZeroCancelReplaceRequestMessage EXCEPT !.clearingFirm = one] : one \in Sample(4) }
        \cup { [ZeroCancelReplaceRequestMessage EXCEPT !.selfMatchPreventionId = one] : one \in Sample(8) }
        \cup { [ZeroCancelReplaceRequestMessage EXCEPT !.expireDate = one] : one \in Sample(2) }
        \cup { [ZeroCancelReplaceRequestMessage EXCEPT !.selfMatchPreventionInstruction = one] : one \in Sample(1) }
        \cup { [ZeroCancelReplaceRequestMessage EXCEPT !.execInst = one] : one \in Sample(1) }
        \cup { [ZeroCancelReplaceRequestMessage EXCEPT !.directElectronicAccess = one] : one \in Sample(1) }
        \cup { [ZeroCancelReplaceRequestMessage EXCEPT !.tradingCapacity = one] : one \in Sample(1) }
        \cup { [ZeroCancelReplaceRequestMessage EXCEPT !.liquidityProvision = one] : one \in Sample(1) }
        \cup { [ZeroCancelReplaceRequestMessage EXCEPT !.commodityDerivIndicator = one] : one \in Sample(1) }
        \cup { [ZeroCancelReplaceRequestMessage EXCEPT !.investmentDecision = one] : one \in Sample(8) }
        \cup { [ZeroCancelReplaceRequestMessage EXCEPT !.executionDecision = one] : one \in Sample(8) }
        \cup { [ZeroCancelReplaceRequestMessage EXCEPT !.clientIdCode = one] : one \in Sample(8) }
        \cup { [ZeroCancelReplaceRequestMessage EXCEPT !.mifidId = one] : one \in Sample(8) }
        \cup { [ZeroCancelReplaceRequestMessage EXCEPT !.allocHandlInst = one] : one \in Sample(1) }
        \cup { [ZeroCancelReplaceRequestMessage EXCEPT !.priceType = one] : one \in Sample(1) }
        \cup { [ZeroCancelReplaceRequestMessage EXCEPT !.clearingAccount = one] : one \in Sample(14) }
        \cup { [ZeroCancelReplaceRequestMessage EXCEPT !.customerAccountRefId = one] : one \in Sample(12) }
        \cup { [ZeroCancelReplaceRequestMessage EXCEPT !.memo = one] : one \in Sample(30) }
        \cup { [ZeroCancelReplaceRequestMessage EXCEPT !.allocationAccount = one] : one \in Sample(20) }
        \cup { [ZeroCancelReplaceRequestMessage EXCEPT !.onBehalfOfCompId = one] : one \in Sample(41) }
        \cup { [ZeroCancelReplaceRequestMessage EXCEPT !.onBehalfOfSubId = one] : one \in Sample(41) }
        \cup { [ZeroCancelReplaceRequestMessage EXCEPT !.onBehalfOfLocationId = one] : one \in Sample(41) }

(***************************************************************************)
(* Cancel Request Message: 41 bytes                                        *)
(***************************************************************************)

CancelRequestMessage ==
    [ symbol           : Sample(4),
      originatorUserId : Sample(20),
      clOrdId          : Sample(8),
      origClOrdId      : Sample(8),
      side             : Sample(1) ]

EncodeCancelRequestMessage(message) ==
    message.symbol
        \o message.originatorUserId
        \o message.clOrdId
        \o message.origClOrdId
        \o message.side

DecodeCancelRequestMessage(bytes) ==
    LET symbol == ReadBytes(bytes, 4) IN IF ~symbol.ok THEN Fail ELSE
    LET originatorUserId == ReadBytes(symbol.rest, 20) IN IF ~originatorUserId.ok THEN Fail ELSE
    LET clOrdId == ReadBytes(originatorUserId.rest, 8) IN IF ~clOrdId.ok THEN Fail ELSE
    LET origClOrdId == ReadBytes(clOrdId.rest, 8) IN IF ~origClOrdId.ok THEN Fail ELSE
    LET side == ReadBytes(origClOrdId.rest, 1) IN IF ~side.ok THEN Fail ELSE
    Ok([ symbol           |-> symbol.value,
         originatorUserId |-> originatorUserId.value,
         clOrdId          |-> clOrdId.value,
         origClOrdId      |-> origClOrdId.value,
         side             |-> side.value ], side.rest)

ZeroCancelRequestMessage ==
    [ symbol           |-> [i \in 1 .. 4 |-> 0],
      originatorUserId |-> [i \in 1 .. 20 |-> 0],
      clOrdId          |-> [i \in 1 .. 8 |-> 0],
      origClOrdId      |-> [i \in 1 .. 8 |-> 0],
      side             |-> [i \in 1 .. 1 |-> 0] ]

(* Cancel Request Message at zero, then each field in turn at the values it is checked at *)
CheckedCancelRequestMessage ==
    { ZeroCancelRequestMessage }
        \cup { [ZeroCancelRequestMessage EXCEPT !.symbol = one] : one \in Sample(4) }
        \cup { [ZeroCancelRequestMessage EXCEPT !.originatorUserId = one] : one \in Sample(20) }
        \cup { [ZeroCancelRequestMessage EXCEPT !.clOrdId = one] : one \in Sample(8) }
        \cup { [ZeroCancelRequestMessage EXCEPT !.origClOrdId = one] : one \in Sample(8) }
        \cup { [ZeroCancelRequestMessage EXCEPT !.side = one] : one \in Sample(1) }

(***************************************************************************)
(* Quote Request Message: 182 bytes                                        *)
(***************************************************************************)

QuoteRequestMessage ==
    [ originatorUserId        : Sample(20),
      sideOptional            : Sample(1),
      orderQtyOptional        : Sample(8),
      rfqReqId                : Sample(8),
      symbol                  : Sample(4),
      clearingFirmOptional    : Sample(4),
      clearingAccountOptional : Sample(14),
      onBehalfOfCompId        : Sample(41),
      onBehalfOfSubId         : Sample(41),
      onBehalfOfLocationId    : Sample(41) ]

EncodeQuoteRequestMessage(message) ==
    message.originatorUserId
        \o message.sideOptional
        \o message.orderQtyOptional
        \o message.rfqReqId
        \o message.symbol
        \o message.clearingFirmOptional
        \o message.clearingAccountOptional
        \o message.onBehalfOfCompId
        \o message.onBehalfOfSubId
        \o message.onBehalfOfLocationId

DecodeQuoteRequestMessage(bytes) ==
    LET originatorUserId == ReadBytes(bytes, 20) IN IF ~originatorUserId.ok THEN Fail ELSE
    LET sideOptional == ReadBytes(originatorUserId.rest, 1) IN IF ~sideOptional.ok THEN Fail ELSE
    LET orderQtyOptional == ReadBytes(sideOptional.rest, 8) IN IF ~orderQtyOptional.ok THEN Fail ELSE
    LET rfqReqId == ReadBytes(orderQtyOptional.rest, 8) IN IF ~rfqReqId.ok THEN Fail ELSE
    LET symbol == ReadBytes(rfqReqId.rest, 4) IN IF ~symbol.ok THEN Fail ELSE
    LET clearingFirmOptional == ReadBytes(symbol.rest, 4) IN IF ~clearingFirmOptional.ok THEN Fail ELSE
    LET clearingAccountOptional == ReadBytes(clearingFirmOptional.rest, 14) IN IF ~clearingAccountOptional.ok THEN Fail ELSE
    LET onBehalfOfCompId == ReadBytes(clearingAccountOptional.rest, 41) IN IF ~onBehalfOfCompId.ok THEN Fail ELSE
    LET onBehalfOfSubId == ReadBytes(onBehalfOfCompId.rest, 41) IN IF ~onBehalfOfSubId.ok THEN Fail ELSE
    LET onBehalfOfLocationId == ReadBytes(onBehalfOfSubId.rest, 41) IN IF ~onBehalfOfLocationId.ok THEN Fail ELSE
    Ok([ originatorUserId        |-> originatorUserId.value,
         sideOptional            |-> sideOptional.value,
         orderQtyOptional        |-> orderQtyOptional.value,
         rfqReqId                |-> rfqReqId.value,
         symbol                  |-> symbol.value,
         clearingFirmOptional    |-> clearingFirmOptional.value,
         clearingAccountOptional |-> clearingAccountOptional.value,
         onBehalfOfCompId        |-> onBehalfOfCompId.value,
         onBehalfOfSubId         |-> onBehalfOfSubId.value,
         onBehalfOfLocationId    |-> onBehalfOfLocationId.value ], onBehalfOfLocationId.rest)

ZeroQuoteRequestMessage ==
    [ originatorUserId        |-> [i \in 1 .. 20 |-> 0],
      sideOptional            |-> [i \in 1 .. 1 |-> 0],
      orderQtyOptional        |-> [i \in 1 .. 8 |-> 0],
      rfqReqId                |-> [i \in 1 .. 8 |-> 0],
      symbol                  |-> [i \in 1 .. 4 |-> 0],
      clearingFirmOptional    |-> [i \in 1 .. 4 |-> 0],
      clearingAccountOptional |-> [i \in 1 .. 14 |-> 0],
      onBehalfOfCompId        |-> [i \in 1 .. 41 |-> 0],
      onBehalfOfSubId         |-> [i \in 1 .. 41 |-> 0],
      onBehalfOfLocationId    |-> [i \in 1 .. 41 |-> 0] ]

(* Quote Request Message at zero, then each field in turn at the values it is checked at *)
CheckedQuoteRequestMessage ==
    { ZeroQuoteRequestMessage }
        \cup { [ZeroQuoteRequestMessage EXCEPT !.originatorUserId = one] : one \in Sample(20) }
        \cup { [ZeroQuoteRequestMessage EXCEPT !.sideOptional = one] : one \in Sample(1) }
        \cup { [ZeroQuoteRequestMessage EXCEPT !.orderQtyOptional = one] : one \in Sample(8) }
        \cup { [ZeroQuoteRequestMessage EXCEPT !.rfqReqId = one] : one \in Sample(8) }
        \cup { [ZeroQuoteRequestMessage EXCEPT !.symbol = one] : one \in Sample(4) }
        \cup { [ZeroQuoteRequestMessage EXCEPT !.clearingFirmOptional = one] : one \in Sample(4) }
        \cup { [ZeroQuoteRequestMessage EXCEPT !.clearingAccountOptional = one] : one \in Sample(14) }
        \cup { [ZeroQuoteRequestMessage EXCEPT !.onBehalfOfCompId = one] : one \in Sample(41) }
        \cup { [ZeroQuoteRequestMessage EXCEPT !.onBehalfOfSubId = one] : one \in Sample(41) }
        \cup { [ZeroQuoteRequestMessage EXCEPT !.onBehalfOfLocationId = one] : one \in Sample(41) }

(***************************************************************************)
(* Cross Sides Group: 265 bytes                                            *)
(***************************************************************************)

CrossSidesGroup ==
    [ side                           : Sample(1),
      clOrdId                        : Sample(8),
      giveUpClearingFirm             : Sample(4),
      clearingFirm                   : Sample(4),
      directElectronicAccess         : Sample(1),
      tradingCapacity                : Sample(1),
      liquidityProvision             : Sample(1),
      commodityDerivIndicator        : Sample(1),
      investmentDecision             : Sample(8),
      executionDecision              : Sample(8),
      clientIdCode                   : Sample(8),
      mifidId                        : Sample(8),
      selfMatchPreventionId          : Sample(8),
      selfMatchPreventionInstruction : Sample(1),
      manualOrderIndicator           : Sample(1),
      custOrderHandlingInst          : Sample(1),
      positionEffect                 : Sample(1),
      allocHandlInst                 : Sample(1),
      clearingAccount                : Sample(14),
      customerAccountRefId           : Sample(12),
      memo                           : Sample(30),
      allocationAccount              : Sample(20),
      onBehalfOfCompId               : Sample(41),
      onBehalfOfSubId                : Sample(41),
      onBehalfOfLocationId           : Sample(41) ]

EncodeCrossSidesGroup(message) ==
    message.side
        \o message.clOrdId
        \o message.giveUpClearingFirm
        \o message.clearingFirm
        \o message.directElectronicAccess
        \o message.tradingCapacity
        \o message.liquidityProvision
        \o message.commodityDerivIndicator
        \o message.investmentDecision
        \o message.executionDecision
        \o message.clientIdCode
        \o message.mifidId
        \o message.selfMatchPreventionId
        \o message.selfMatchPreventionInstruction
        \o message.manualOrderIndicator
        \o message.custOrderHandlingInst
        \o message.positionEffect
        \o message.allocHandlInst
        \o message.clearingAccount
        \o message.customerAccountRefId
        \o message.memo
        \o message.allocationAccount
        \o message.onBehalfOfCompId
        \o message.onBehalfOfSubId
        \o message.onBehalfOfLocationId

DecodeCrossSidesGroup(bytes) ==
    LET side == ReadBytes(bytes, 1) IN IF ~side.ok THEN Fail ELSE
    LET clOrdId == ReadBytes(side.rest, 8) IN IF ~clOrdId.ok THEN Fail ELSE
    LET giveUpClearingFirm == ReadBytes(clOrdId.rest, 4) IN IF ~giveUpClearingFirm.ok THEN Fail ELSE
    LET clearingFirm == ReadBytes(giveUpClearingFirm.rest, 4) IN IF ~clearingFirm.ok THEN Fail ELSE
    LET directElectronicAccess == ReadBytes(clearingFirm.rest, 1) IN IF ~directElectronicAccess.ok THEN Fail ELSE
    LET tradingCapacity == ReadBytes(directElectronicAccess.rest, 1) IN IF ~tradingCapacity.ok THEN Fail ELSE
    LET liquidityProvision == ReadBytes(tradingCapacity.rest, 1) IN IF ~liquidityProvision.ok THEN Fail ELSE
    LET commodityDerivIndicator == ReadBytes(liquidityProvision.rest, 1) IN IF ~commodityDerivIndicator.ok THEN Fail ELSE
    LET investmentDecision == ReadBytes(commodityDerivIndicator.rest, 8) IN IF ~investmentDecision.ok THEN Fail ELSE
    LET executionDecision == ReadBytes(investmentDecision.rest, 8) IN IF ~executionDecision.ok THEN Fail ELSE
    LET clientIdCode == ReadBytes(executionDecision.rest, 8) IN IF ~clientIdCode.ok THEN Fail ELSE
    LET mifidId == ReadBytes(clientIdCode.rest, 8) IN IF ~mifidId.ok THEN Fail ELSE
    LET selfMatchPreventionId == ReadBytes(mifidId.rest, 8) IN IF ~selfMatchPreventionId.ok THEN Fail ELSE
    LET selfMatchPreventionInstruction == ReadBytes(selfMatchPreventionId.rest, 1) IN IF ~selfMatchPreventionInstruction.ok THEN Fail ELSE
    LET manualOrderIndicator == ReadBytes(selfMatchPreventionInstruction.rest, 1) IN IF ~manualOrderIndicator.ok THEN Fail ELSE
    LET custOrderHandlingInst == ReadBytes(manualOrderIndicator.rest, 1) IN IF ~custOrderHandlingInst.ok THEN Fail ELSE
    LET positionEffect == ReadBytes(custOrderHandlingInst.rest, 1) IN IF ~positionEffect.ok THEN Fail ELSE
    LET allocHandlInst == ReadBytes(positionEffect.rest, 1) IN IF ~allocHandlInst.ok THEN Fail ELSE
    LET clearingAccount == ReadBytes(allocHandlInst.rest, 14) IN IF ~clearingAccount.ok THEN Fail ELSE
    LET customerAccountRefId == ReadBytes(clearingAccount.rest, 12) IN IF ~customerAccountRefId.ok THEN Fail ELSE
    LET memo == ReadBytes(customerAccountRefId.rest, 30) IN IF ~memo.ok THEN Fail ELSE
    LET allocationAccount == ReadBytes(memo.rest, 20) IN IF ~allocationAccount.ok THEN Fail ELSE
    LET onBehalfOfCompId == ReadBytes(allocationAccount.rest, 41) IN IF ~onBehalfOfCompId.ok THEN Fail ELSE
    LET onBehalfOfSubId == ReadBytes(onBehalfOfCompId.rest, 41) IN IF ~onBehalfOfSubId.ok THEN Fail ELSE
    LET onBehalfOfLocationId == ReadBytes(onBehalfOfSubId.rest, 41) IN IF ~onBehalfOfLocationId.ok THEN Fail ELSE
    Ok([ side                           |-> side.value,
         clOrdId                        |-> clOrdId.value,
         giveUpClearingFirm             |-> giveUpClearingFirm.value,
         clearingFirm                   |-> clearingFirm.value,
         directElectronicAccess         |-> directElectronicAccess.value,
         tradingCapacity                |-> tradingCapacity.value,
         liquidityProvision             |-> liquidityProvision.value,
         commodityDerivIndicator        |-> commodityDerivIndicator.value,
         investmentDecision             |-> investmentDecision.value,
         executionDecision              |-> executionDecision.value,
         clientIdCode                   |-> clientIdCode.value,
         mifidId                        |-> mifidId.value,
         selfMatchPreventionId          |-> selfMatchPreventionId.value,
         selfMatchPreventionInstruction |-> selfMatchPreventionInstruction.value,
         manualOrderIndicator           |-> manualOrderIndicator.value,
         custOrderHandlingInst          |-> custOrderHandlingInst.value,
         positionEffect                 |-> positionEffect.value,
         allocHandlInst                 |-> allocHandlInst.value,
         clearingAccount                |-> clearingAccount.value,
         customerAccountRefId           |-> customerAccountRefId.value,
         memo                           |-> memo.value,
         allocationAccount              |-> allocationAccount.value,
         onBehalfOfCompId               |-> onBehalfOfCompId.value,
         onBehalfOfSubId                |-> onBehalfOfSubId.value,
         onBehalfOfLocationId           |-> onBehalfOfLocationId.value ], onBehalfOfLocationId.rest)

ZeroCrossSidesGroup ==
    [ side                           |-> [i \in 1 .. 1 |-> 0],
      clOrdId                        |-> [i \in 1 .. 8 |-> 0],
      giveUpClearingFirm             |-> [i \in 1 .. 4 |-> 0],
      clearingFirm                   |-> [i \in 1 .. 4 |-> 0],
      directElectronicAccess         |-> [i \in 1 .. 1 |-> 0],
      tradingCapacity                |-> [i \in 1 .. 1 |-> 0],
      liquidityProvision             |-> [i \in 1 .. 1 |-> 0],
      commodityDerivIndicator        |-> [i \in 1 .. 1 |-> 0],
      investmentDecision             |-> [i \in 1 .. 8 |-> 0],
      executionDecision              |-> [i \in 1 .. 8 |-> 0],
      clientIdCode                   |-> [i \in 1 .. 8 |-> 0],
      mifidId                        |-> [i \in 1 .. 8 |-> 0],
      selfMatchPreventionId          |-> [i \in 1 .. 8 |-> 0],
      selfMatchPreventionInstruction |-> [i \in 1 .. 1 |-> 0],
      manualOrderIndicator           |-> [i \in 1 .. 1 |-> 0],
      custOrderHandlingInst          |-> [i \in 1 .. 1 |-> 0],
      positionEffect                 |-> [i \in 1 .. 1 |-> 0],
      allocHandlInst                 |-> [i \in 1 .. 1 |-> 0],
      clearingAccount                |-> [i \in 1 .. 14 |-> 0],
      customerAccountRefId           |-> [i \in 1 .. 12 |-> 0],
      memo                           |-> [i \in 1 .. 30 |-> 0],
      allocationAccount              |-> [i \in 1 .. 20 |-> 0],
      onBehalfOfCompId               |-> [i \in 1 .. 41 |-> 0],
      onBehalfOfSubId                |-> [i \in 1 .. 41 |-> 0],
      onBehalfOfLocationId           |-> [i \in 1 .. 41 |-> 0] ]

(* Cross Sides Group at zero, then each field in turn at the values it is checked at *)
CheckedCrossSidesGroup ==
    { ZeroCrossSidesGroup }
        \cup { [ZeroCrossSidesGroup EXCEPT !.side = one] : one \in Sample(1) }
        \cup { [ZeroCrossSidesGroup EXCEPT !.clOrdId = one] : one \in Sample(8) }
        \cup { [ZeroCrossSidesGroup EXCEPT !.giveUpClearingFirm = one] : one \in Sample(4) }
        \cup { [ZeroCrossSidesGroup EXCEPT !.clearingFirm = one] : one \in Sample(4) }
        \cup { [ZeroCrossSidesGroup EXCEPT !.directElectronicAccess = one] : one \in Sample(1) }
        \cup { [ZeroCrossSidesGroup EXCEPT !.tradingCapacity = one] : one \in Sample(1) }
        \cup { [ZeroCrossSidesGroup EXCEPT !.liquidityProvision = one] : one \in Sample(1) }
        \cup { [ZeroCrossSidesGroup EXCEPT !.commodityDerivIndicator = one] : one \in Sample(1) }
        \cup { [ZeroCrossSidesGroup EXCEPT !.investmentDecision = one] : one \in Sample(8) }
        \cup { [ZeroCrossSidesGroup EXCEPT !.executionDecision = one] : one \in Sample(8) }
        \cup { [ZeroCrossSidesGroup EXCEPT !.clientIdCode = one] : one \in Sample(8) }
        \cup { [ZeroCrossSidesGroup EXCEPT !.mifidId = one] : one \in Sample(8) }
        \cup { [ZeroCrossSidesGroup EXCEPT !.selfMatchPreventionId = one] : one \in Sample(8) }
        \cup { [ZeroCrossSidesGroup EXCEPT !.selfMatchPreventionInstruction = one] : one \in Sample(1) }
        \cup { [ZeroCrossSidesGroup EXCEPT !.manualOrderIndicator = one] : one \in Sample(1) }
        \cup { [ZeroCrossSidesGroup EXCEPT !.custOrderHandlingInst = one] : one \in Sample(1) }
        \cup { [ZeroCrossSidesGroup EXCEPT !.positionEffect = one] : one \in Sample(1) }
        \cup { [ZeroCrossSidesGroup EXCEPT !.allocHandlInst = one] : one \in Sample(1) }
        \cup { [ZeroCrossSidesGroup EXCEPT !.clearingAccount = one] : one \in Sample(14) }
        \cup { [ZeroCrossSidesGroup EXCEPT !.customerAccountRefId = one] : one \in Sample(12) }
        \cup { [ZeroCrossSidesGroup EXCEPT !.memo = one] : one \in Sample(30) }
        \cup { [ZeroCrossSidesGroup EXCEPT !.allocationAccount = one] : one \in Sample(20) }
        \cup { [ZeroCrossSidesGroup EXCEPT !.onBehalfOfCompId = one] : one \in Sample(41) }
        \cup { [ZeroCrossSidesGroup EXCEPT !.onBehalfOfSubId = one] : one \in Sample(41) }
        \cup { [ZeroCrossSidesGroup EXCEPT !.onBehalfOfLocationId = one] : one \in Sample(41) }

(* A run of Cross Sides Group, written one after another *)
RECURSIVE EncodeCrossSidesGroupList(_)
EncodeCrossSidesGroupList(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeCrossSidesGroup(Head(messages)) \o EncodeCrossSidesGroupList(Tail(messages))

(* As many Cross Sides Group as the field that counts them says *)
RECURSIVE ReadCrossSidesGroupList(_, _)
ReadCrossSidesGroupList(bytes, count) ==
    IF count = 0
    THEN Ok(<< >>, bytes)
    ELSE LET one == DecodeCrossSidesGroup(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadCrossSidesGroupList(one.rest, count - 1)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Cross Sides Group of each kind, for the lists that carry them *)
OneCrossSidesGroup == { ZeroCrossSidesGroup }

(***************************************************************************)
(* Cross Sides Groups                                                      *)
(***************************************************************************)

CrossSidesGroups ==
    [ blockLength     : Sample(2),
      crossSidesGroup : SampleLists(OneCrossSidesGroup) ]

EncodeCrossSidesGroups(message) ==
    message.blockLength
        \o EncodeUIntLE(Len(message.crossSidesGroup), 2)
        \o EncodeCrossSidesGroupList(message.crossSidesGroup)

DecodeCrossSidesGroups(bytes) ==
    LET blockLength == ReadBytes(bytes, 2) IN IF ~blockLength.ok THEN Fail ELSE
    LET numInGroup == ReadUIntLE(blockLength.rest, 2) IN IF ~numInGroup.ok THEN Fail ELSE
    LET crossSidesGroup == ReadCrossSidesGroupList(numInGroup.rest, numInGroup.value) IN IF ~crossSidesGroup.ok THEN Fail ELSE
    Ok([ blockLength     |-> blockLength.value,
         crossSidesGroup |-> crossSidesGroup.value ], crossSidesGroup.rest)

ZeroCrossSidesGroups ==
    [ blockLength     |-> [i \in 1 .. 2 |-> 0],
      crossSidesGroup |-> << >> ]

(* Cross Sides Groups at zero, then each field in turn at the values it is checked at *)
CheckedCrossSidesGroups ==
    { ZeroCrossSidesGroups }
        \cup { [ZeroCrossSidesGroups EXCEPT !.blockLength = one] : one \in Sample(2) }
        \cup { [ZeroCrossSidesGroups EXCEPT !.crossSidesGroup = one] : one \in SampleLists(OneCrossSidesGroup) }

(***************************************************************************)
(* Cross Legs Group: 113 bytes                                             *)
(***************************************************************************)

CrossLegsGroup ==
    [ legSymbolOptional   : Sample(4),
      legSecurityIdSource : Sample(1),
      legOptAttribute     : Sample(4),
      legQty              : Sample(8),
      legPrice            : Sample(8),
      legSecurityType     : Sample(1),
      legMemoField        : Sample(12),
      legSecurityId       : Sample(75) ]

EncodeCrossLegsGroup(message) ==
    message.legSymbolOptional
        \o message.legSecurityIdSource
        \o message.legOptAttribute
        \o message.legQty
        \o message.legPrice
        \o message.legSecurityType
        \o message.legMemoField
        \o message.legSecurityId

DecodeCrossLegsGroup(bytes) ==
    LET legSymbolOptional == ReadBytes(bytes, 4) IN IF ~legSymbolOptional.ok THEN Fail ELSE
    LET legSecurityIdSource == ReadBytes(legSymbolOptional.rest, 1) IN IF ~legSecurityIdSource.ok THEN Fail ELSE
    LET legOptAttribute == ReadBytes(legSecurityIdSource.rest, 4) IN IF ~legOptAttribute.ok THEN Fail ELSE
    LET legQty == ReadBytes(legOptAttribute.rest, 8) IN IF ~legQty.ok THEN Fail ELSE
    LET legPrice == ReadBytes(legQty.rest, 8) IN IF ~legPrice.ok THEN Fail ELSE
    LET legSecurityType == ReadBytes(legPrice.rest, 1) IN IF ~legSecurityType.ok THEN Fail ELSE
    LET legMemoField == ReadBytes(legSecurityType.rest, 12) IN IF ~legMemoField.ok THEN Fail ELSE
    LET legSecurityId == ReadBytes(legMemoField.rest, 75) IN IF ~legSecurityId.ok THEN Fail ELSE
    Ok([ legSymbolOptional   |-> legSymbolOptional.value,
         legSecurityIdSource |-> legSecurityIdSource.value,
         legOptAttribute     |-> legOptAttribute.value,
         legQty              |-> legQty.value,
         legPrice            |-> legPrice.value,
         legSecurityType     |-> legSecurityType.value,
         legMemoField        |-> legMemoField.value,
         legSecurityId       |-> legSecurityId.value ], legSecurityId.rest)

ZeroCrossLegsGroup ==
    [ legSymbolOptional   |-> [i \in 1 .. 4 |-> 0],
      legSecurityIdSource |-> [i \in 1 .. 1 |-> 0],
      legOptAttribute     |-> [i \in 1 .. 4 |-> 0],
      legQty              |-> [i \in 1 .. 8 |-> 0],
      legPrice            |-> [i \in 1 .. 8 |-> 0],
      legSecurityType     |-> [i \in 1 .. 1 |-> 0],
      legMemoField        |-> [i \in 1 .. 12 |-> 0],
      legSecurityId       |-> [i \in 1 .. 75 |-> 0] ]

(* Cross Legs Group at zero, then each field in turn at the values it is checked at *)
CheckedCrossLegsGroup ==
    { ZeroCrossLegsGroup }
        \cup { [ZeroCrossLegsGroup EXCEPT !.legSymbolOptional = one] : one \in Sample(4) }
        \cup { [ZeroCrossLegsGroup EXCEPT !.legSecurityIdSource = one] : one \in Sample(1) }
        \cup { [ZeroCrossLegsGroup EXCEPT !.legOptAttribute = one] : one \in Sample(4) }
        \cup { [ZeroCrossLegsGroup EXCEPT !.legQty = one] : one \in Sample(8) }
        \cup { [ZeroCrossLegsGroup EXCEPT !.legPrice = one] : one \in Sample(8) }
        \cup { [ZeroCrossLegsGroup EXCEPT !.legSecurityType = one] : one \in Sample(1) }
        \cup { [ZeroCrossLegsGroup EXCEPT !.legMemoField = one] : one \in Sample(12) }
        \cup { [ZeroCrossLegsGroup EXCEPT !.legSecurityId = one] : one \in Sample(75) }

(* A run of Cross Legs Group, written one after another *)
RECURSIVE EncodeCrossLegsGroupList(_)
EncodeCrossLegsGroupList(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeCrossLegsGroup(Head(messages)) \o EncodeCrossLegsGroupList(Tail(messages))

(* As many Cross Legs Group as the field that counts them says *)
RECURSIVE ReadCrossLegsGroupList(_, _)
ReadCrossLegsGroupList(bytes, count) ==
    IF count = 0
    THEN Ok(<< >>, bytes)
    ELSE LET one == DecodeCrossLegsGroup(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadCrossLegsGroupList(one.rest, count - 1)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Cross Legs Group of each kind, for the lists that carry them *)
OneCrossLegsGroup == { ZeroCrossLegsGroup }

(***************************************************************************)
(* Cross Legs Groups                                                       *)
(***************************************************************************)

CrossLegsGroups ==
    [ blockLength    : Sample(2),
      crossLegsGroup : SampleLists(OneCrossLegsGroup) ]

EncodeCrossLegsGroups(message) ==
    message.blockLength
        \o EncodeUIntLE(Len(message.crossLegsGroup), 2)
        \o EncodeCrossLegsGroupList(message.crossLegsGroup)

DecodeCrossLegsGroups(bytes) ==
    LET blockLength == ReadBytes(bytes, 2) IN IF ~blockLength.ok THEN Fail ELSE
    LET numInGroup == ReadUIntLE(blockLength.rest, 2) IN IF ~numInGroup.ok THEN Fail ELSE
    LET crossLegsGroup == ReadCrossLegsGroupList(numInGroup.rest, numInGroup.value) IN IF ~crossLegsGroup.ok THEN Fail ELSE
    Ok([ blockLength    |-> blockLength.value,
         crossLegsGroup |-> crossLegsGroup.value ], crossLegsGroup.rest)

ZeroCrossLegsGroups ==
    [ blockLength    |-> [i \in 1 .. 2 |-> 0],
      crossLegsGroup |-> << >> ]

(* Cross Legs Groups at zero, then each field in turn at the values it is checked at *)
CheckedCrossLegsGroups ==
    { ZeroCrossLegsGroups }
        \cup { [ZeroCrossLegsGroups EXCEPT !.blockLength = one] : one \in Sample(2) }
        \cup { [ZeroCrossLegsGroups EXCEPT !.crossLegsGroup = one] : one \in SampleLists(OneCrossLegsGroup) }

(***************************************************************************)
(* New Order Cross Request Message                                         *)
(***************************************************************************)

NewOrderCrossRequestMessage ==
    [ price              : Sample(8),
      orderQty           : Sample(8),
      symbol             : Sample(4),
      originatorUserId   : Sample(20),
      ordType            : Sample(1),
      crossId            : Sample(8),
      crossType          : Sample(1),
      tradeType          : Sample(3),
      execInst           : Sample(1),
      priceType          : Sample(1),
      bypassMqr          : Sample(1),
      hedgeOnly          : Sample(1),
      benchmarkPrice     : Sample(8),
      benchMarkPriceType : Sample(1),
      timeInForce        : Sample(1),
      transactDetails    : Sample(100),
      transactTime       : Sample(8),
      crossSidesGroups   : CrossSidesGroups,
      crossLegsGroups    : CrossLegsGroups ]

EncodeNewOrderCrossRequestMessage(message) ==
    message.price
        \o message.orderQty
        \o message.symbol
        \o message.originatorUserId
        \o message.ordType
        \o message.crossId
        \o message.crossType
        \o message.tradeType
        \o message.execInst
        \o message.priceType
        \o message.bypassMqr
        \o message.hedgeOnly
        \o message.benchmarkPrice
        \o message.benchMarkPriceType
        \o message.timeInForce
        \o message.transactDetails
        \o message.transactTime
        \o EncodeCrossSidesGroups(message.crossSidesGroups)
        \o EncodeCrossLegsGroups(message.crossLegsGroups)

DecodeNewOrderCrossRequestMessage(bytes) ==
    LET price == ReadBytes(bytes, 8) IN IF ~price.ok THEN Fail ELSE
    LET orderQty == ReadBytes(price.rest, 8) IN IF ~orderQty.ok THEN Fail ELSE
    LET symbol == ReadBytes(orderQty.rest, 4) IN IF ~symbol.ok THEN Fail ELSE
    LET originatorUserId == ReadBytes(symbol.rest, 20) IN IF ~originatorUserId.ok THEN Fail ELSE
    LET ordType == ReadBytes(originatorUserId.rest, 1) IN IF ~ordType.ok THEN Fail ELSE
    LET crossId == ReadBytes(ordType.rest, 8) IN IF ~crossId.ok THEN Fail ELSE
    LET crossType == ReadBytes(crossId.rest, 1) IN IF ~crossType.ok THEN Fail ELSE
    LET tradeType == ReadBytes(crossType.rest, 3) IN IF ~tradeType.ok THEN Fail ELSE
    LET execInst == ReadBytes(tradeType.rest, 1) IN IF ~execInst.ok THEN Fail ELSE
    LET priceType == ReadBytes(execInst.rest, 1) IN IF ~priceType.ok THEN Fail ELSE
    LET bypassMqr == ReadBytes(priceType.rest, 1) IN IF ~bypassMqr.ok THEN Fail ELSE
    LET hedgeOnly == ReadBytes(bypassMqr.rest, 1) IN IF ~hedgeOnly.ok THEN Fail ELSE
    LET benchmarkPrice == ReadBytes(hedgeOnly.rest, 8) IN IF ~benchmarkPrice.ok THEN Fail ELSE
    LET benchMarkPriceType == ReadBytes(benchmarkPrice.rest, 1) IN IF ~benchMarkPriceType.ok THEN Fail ELSE
    LET timeInForce == ReadBytes(benchMarkPriceType.rest, 1) IN IF ~timeInForce.ok THEN Fail ELSE
    LET transactDetails == ReadBytes(timeInForce.rest, 100) IN IF ~transactDetails.ok THEN Fail ELSE
    LET transactTime == ReadBytes(transactDetails.rest, 8) IN IF ~transactTime.ok THEN Fail ELSE
    LET crossSidesGroups == DecodeCrossSidesGroups(transactTime.rest) IN IF ~crossSidesGroups.ok THEN Fail ELSE
    LET crossLegsGroups == DecodeCrossLegsGroups(crossSidesGroups.rest) IN IF ~crossLegsGroups.ok THEN Fail ELSE
    Ok([ price              |-> price.value,
         orderQty           |-> orderQty.value,
         symbol             |-> symbol.value,
         originatorUserId   |-> originatorUserId.value,
         ordType            |-> ordType.value,
         crossId            |-> crossId.value,
         crossType          |-> crossType.value,
         tradeType          |-> tradeType.value,
         execInst           |-> execInst.value,
         priceType          |-> priceType.value,
         bypassMqr          |-> bypassMqr.value,
         hedgeOnly          |-> hedgeOnly.value,
         benchmarkPrice     |-> benchmarkPrice.value,
         benchMarkPriceType |-> benchMarkPriceType.value,
         timeInForce        |-> timeInForce.value,
         transactDetails    |-> transactDetails.value,
         transactTime       |-> transactTime.value,
         crossSidesGroups   |-> crossSidesGroups.value,
         crossLegsGroups    |-> crossLegsGroups.value ], crossLegsGroups.rest)

ZeroNewOrderCrossRequestMessage ==
    [ price              |-> [i \in 1 .. 8 |-> 0],
      orderQty           |-> [i \in 1 .. 8 |-> 0],
      symbol             |-> [i \in 1 .. 4 |-> 0],
      originatorUserId   |-> [i \in 1 .. 20 |-> 0],
      ordType            |-> [i \in 1 .. 1 |-> 0],
      crossId            |-> [i \in 1 .. 8 |-> 0],
      crossType          |-> [i \in 1 .. 1 |-> 0],
      tradeType          |-> [i \in 1 .. 3 |-> 0],
      execInst           |-> [i \in 1 .. 1 |-> 0],
      priceType          |-> [i \in 1 .. 1 |-> 0],
      bypassMqr          |-> [i \in 1 .. 1 |-> 0],
      hedgeOnly          |-> [i \in 1 .. 1 |-> 0],
      benchmarkPrice     |-> [i \in 1 .. 8 |-> 0],
      benchMarkPriceType |-> [i \in 1 .. 1 |-> 0],
      timeInForce        |-> [i \in 1 .. 1 |-> 0],
      transactDetails    |-> [i \in 1 .. 100 |-> 0],
      transactTime       |-> [i \in 1 .. 8 |-> 0],
      crossSidesGroups   |-> ZeroCrossSidesGroups,
      crossLegsGroups    |-> ZeroCrossLegsGroups ]

(* New Order Cross Request Message at zero, then each field in turn at the values it is checked at *)
CheckedNewOrderCrossRequestMessage ==
    { ZeroNewOrderCrossRequestMessage }
        \cup { [ZeroNewOrderCrossRequestMessage EXCEPT !.price = one] : one \in Sample(8) }
        \cup { [ZeroNewOrderCrossRequestMessage EXCEPT !.orderQty = one] : one \in Sample(8) }
        \cup { [ZeroNewOrderCrossRequestMessage EXCEPT !.symbol = one] : one \in Sample(4) }
        \cup { [ZeroNewOrderCrossRequestMessage EXCEPT !.originatorUserId = one] : one \in Sample(20) }
        \cup { [ZeroNewOrderCrossRequestMessage EXCEPT !.ordType = one] : one \in Sample(1) }
        \cup { [ZeroNewOrderCrossRequestMessage EXCEPT !.crossId = one] : one \in Sample(8) }
        \cup { [ZeroNewOrderCrossRequestMessage EXCEPT !.crossType = one] : one \in Sample(1) }
        \cup { [ZeroNewOrderCrossRequestMessage EXCEPT !.tradeType = one] : one \in Sample(3) }
        \cup { [ZeroNewOrderCrossRequestMessage EXCEPT !.execInst = one] : one \in Sample(1) }
        \cup { [ZeroNewOrderCrossRequestMessage EXCEPT !.priceType = one] : one \in Sample(1) }
        \cup { [ZeroNewOrderCrossRequestMessage EXCEPT !.bypassMqr = one] : one \in Sample(1) }
        \cup { [ZeroNewOrderCrossRequestMessage EXCEPT !.hedgeOnly = one] : one \in Sample(1) }
        \cup { [ZeroNewOrderCrossRequestMessage EXCEPT !.benchmarkPrice = one] : one \in Sample(8) }
        \cup { [ZeroNewOrderCrossRequestMessage EXCEPT !.benchMarkPriceType = one] : one \in Sample(1) }
        \cup { [ZeroNewOrderCrossRequestMessage EXCEPT !.timeInForce = one] : one \in Sample(1) }
        \cup { [ZeroNewOrderCrossRequestMessage EXCEPT !.transactDetails = one] : one \in Sample(100) }
        \cup { [ZeroNewOrderCrossRequestMessage EXCEPT !.transactTime = one] : one \in Sample(8) }
        \cup { [ZeroNewOrderCrossRequestMessage EXCEPT !.crossSidesGroups = one] : one \in CheckedCrossSidesGroups }
        \cup { [ZeroNewOrderCrossRequestMessage EXCEPT !.crossLegsGroups = one] : one \in CheckedCrossLegsGroups }

(***************************************************************************)
(* Order Mass Cancel Request Message: 89 bytes                             *)
(***************************************************************************)

OrderMassCancelRequestMessage ==
    [ originatorUserId        : Sample(20),
      ordTypeOptional         : Sample(1),
      sideOptional            : Sample(1),
      symbolOptional          : Sample(4),
      clOrdId                 : Sample(8),
      marketTypeIdOptional    : Sample(4),
      priceOptional           : Sample(8),
      massCancelRequestType   : Sample(1),
      timeInForceOptional     : Sample(1),
      onBehalfOfSubIdOptional : Sample(41) ]

EncodeOrderMassCancelRequestMessage(message) ==
    message.originatorUserId
        \o message.ordTypeOptional
        \o message.sideOptional
        \o message.symbolOptional
        \o message.clOrdId
        \o message.marketTypeIdOptional
        \o message.priceOptional
        \o message.massCancelRequestType
        \o message.timeInForceOptional
        \o message.onBehalfOfSubIdOptional

DecodeOrderMassCancelRequestMessage(bytes) ==
    LET originatorUserId == ReadBytes(bytes, 20) IN IF ~originatorUserId.ok THEN Fail ELSE
    LET ordTypeOptional == ReadBytes(originatorUserId.rest, 1) IN IF ~ordTypeOptional.ok THEN Fail ELSE
    LET sideOptional == ReadBytes(ordTypeOptional.rest, 1) IN IF ~sideOptional.ok THEN Fail ELSE
    LET symbolOptional == ReadBytes(sideOptional.rest, 4) IN IF ~symbolOptional.ok THEN Fail ELSE
    LET clOrdId == ReadBytes(symbolOptional.rest, 8) IN IF ~clOrdId.ok THEN Fail ELSE
    LET marketTypeIdOptional == ReadBytes(clOrdId.rest, 4) IN IF ~marketTypeIdOptional.ok THEN Fail ELSE
    LET priceOptional == ReadBytes(marketTypeIdOptional.rest, 8) IN IF ~priceOptional.ok THEN Fail ELSE
    LET massCancelRequestType == ReadBytes(priceOptional.rest, 1) IN IF ~massCancelRequestType.ok THEN Fail ELSE
    LET timeInForceOptional == ReadBytes(massCancelRequestType.rest, 1) IN IF ~timeInForceOptional.ok THEN Fail ELSE
    LET onBehalfOfSubIdOptional == ReadBytes(timeInForceOptional.rest, 41) IN IF ~onBehalfOfSubIdOptional.ok THEN Fail ELSE
    Ok([ originatorUserId        |-> originatorUserId.value,
         ordTypeOptional         |-> ordTypeOptional.value,
         sideOptional            |-> sideOptional.value,
         symbolOptional          |-> symbolOptional.value,
         clOrdId                 |-> clOrdId.value,
         marketTypeIdOptional    |-> marketTypeIdOptional.value,
         priceOptional           |-> priceOptional.value,
         massCancelRequestType   |-> massCancelRequestType.value,
         timeInForceOptional     |-> timeInForceOptional.value,
         onBehalfOfSubIdOptional |-> onBehalfOfSubIdOptional.value ], onBehalfOfSubIdOptional.rest)

ZeroOrderMassCancelRequestMessage ==
    [ originatorUserId        |-> [i \in 1 .. 20 |-> 0],
      ordTypeOptional         |-> [i \in 1 .. 1 |-> 0],
      sideOptional            |-> [i \in 1 .. 1 |-> 0],
      symbolOptional          |-> [i \in 1 .. 4 |-> 0],
      clOrdId                 |-> [i \in 1 .. 8 |-> 0],
      marketTypeIdOptional    |-> [i \in 1 .. 4 |-> 0],
      priceOptional           |-> [i \in 1 .. 8 |-> 0],
      massCancelRequestType   |-> [i \in 1 .. 1 |-> 0],
      timeInForceOptional     |-> [i \in 1 .. 1 |-> 0],
      onBehalfOfSubIdOptional |-> [i \in 1 .. 41 |-> 0] ]

(* Order Mass Cancel Request Message at zero, then each field in turn at the values it is checked at *)
CheckedOrderMassCancelRequestMessage ==
    { ZeroOrderMassCancelRequestMessage }
        \cup { [ZeroOrderMassCancelRequestMessage EXCEPT !.originatorUserId = one] : one \in Sample(20) }
        \cup { [ZeroOrderMassCancelRequestMessage EXCEPT !.ordTypeOptional = one] : one \in Sample(1) }
        \cup { [ZeroOrderMassCancelRequestMessage EXCEPT !.sideOptional = one] : one \in Sample(1) }
        \cup { [ZeroOrderMassCancelRequestMessage EXCEPT !.symbolOptional = one] : one \in Sample(4) }
        \cup { [ZeroOrderMassCancelRequestMessage EXCEPT !.clOrdId = one] : one \in Sample(8) }
        \cup { [ZeroOrderMassCancelRequestMessage EXCEPT !.marketTypeIdOptional = one] : one \in Sample(4) }
        \cup { [ZeroOrderMassCancelRequestMessage EXCEPT !.priceOptional = one] : one \in Sample(8) }
        \cup { [ZeroOrderMassCancelRequestMessage EXCEPT !.massCancelRequestType = one] : one \in Sample(1) }
        \cup { [ZeroOrderMassCancelRequestMessage EXCEPT !.timeInForceOptional = one] : one \in Sample(1) }
        \cup { [ZeroOrderMassCancelRequestMessage EXCEPT !.onBehalfOfSubIdOptional = one] : one \in Sample(41) }

(***************************************************************************)
(* Request Quote Sets Group: 48 bytes                                      *)
(***************************************************************************)

RequestQuoteSetsGroup ==
    [ quoteSetId       : Sample(4),
      underlyingSymbol : Sample(4),
      quoteEntryId     : Sample(4),
      symbol           : Sample(4),
      bidPx            : Sample(8),
      offerPx          : Sample(8),
      bidSz            : Sample(8),
      offerSz          : Sample(8) ]

EncodeRequestQuoteSetsGroup(message) ==
    message.quoteSetId
        \o message.underlyingSymbol
        \o message.quoteEntryId
        \o message.symbol
        \o message.bidPx
        \o message.offerPx
        \o message.bidSz
        \o message.offerSz

DecodeRequestQuoteSetsGroup(bytes) ==
    LET quoteSetId == ReadBytes(bytes, 4) IN IF ~quoteSetId.ok THEN Fail ELSE
    LET underlyingSymbol == ReadBytes(quoteSetId.rest, 4) IN IF ~underlyingSymbol.ok THEN Fail ELSE
    LET quoteEntryId == ReadBytes(underlyingSymbol.rest, 4) IN IF ~quoteEntryId.ok THEN Fail ELSE
    LET symbol == ReadBytes(quoteEntryId.rest, 4) IN IF ~symbol.ok THEN Fail ELSE
    LET bidPx == ReadBytes(symbol.rest, 8) IN IF ~bidPx.ok THEN Fail ELSE
    LET offerPx == ReadBytes(bidPx.rest, 8) IN IF ~offerPx.ok THEN Fail ELSE
    LET bidSz == ReadBytes(offerPx.rest, 8) IN IF ~bidSz.ok THEN Fail ELSE
    LET offerSz == ReadBytes(bidSz.rest, 8) IN IF ~offerSz.ok THEN Fail ELSE
    Ok([ quoteSetId       |-> quoteSetId.value,
         underlyingSymbol |-> underlyingSymbol.value,
         quoteEntryId     |-> quoteEntryId.value,
         symbol           |-> symbol.value,
         bidPx            |-> bidPx.value,
         offerPx          |-> offerPx.value,
         bidSz            |-> bidSz.value,
         offerSz          |-> offerSz.value ], offerSz.rest)

ZeroRequestQuoteSetsGroup ==
    [ quoteSetId       |-> [i \in 1 .. 4 |-> 0],
      underlyingSymbol |-> [i \in 1 .. 4 |-> 0],
      quoteEntryId     |-> [i \in 1 .. 4 |-> 0],
      symbol           |-> [i \in 1 .. 4 |-> 0],
      bidPx            |-> [i \in 1 .. 8 |-> 0],
      offerPx          |-> [i \in 1 .. 8 |-> 0],
      bidSz            |-> [i \in 1 .. 8 |-> 0],
      offerSz          |-> [i \in 1 .. 8 |-> 0] ]

(* Request Quote Sets Group at zero, then each field in turn at the values it is checked at *)
CheckedRequestQuoteSetsGroup ==
    { ZeroRequestQuoteSetsGroup }
        \cup { [ZeroRequestQuoteSetsGroup EXCEPT !.quoteSetId = one] : one \in Sample(4) }
        \cup { [ZeroRequestQuoteSetsGroup EXCEPT !.underlyingSymbol = one] : one \in Sample(4) }
        \cup { [ZeroRequestQuoteSetsGroup EXCEPT !.quoteEntryId = one] : one \in Sample(4) }
        \cup { [ZeroRequestQuoteSetsGroup EXCEPT !.symbol = one] : one \in Sample(4) }
        \cup { [ZeroRequestQuoteSetsGroup EXCEPT !.bidPx = one] : one \in Sample(8) }
        \cup { [ZeroRequestQuoteSetsGroup EXCEPT !.offerPx = one] : one \in Sample(8) }
        \cup { [ZeroRequestQuoteSetsGroup EXCEPT !.bidSz = one] : one \in Sample(8) }
        \cup { [ZeroRequestQuoteSetsGroup EXCEPT !.offerSz = one] : one \in Sample(8) }

(* A run of Request Quote Sets Group, written one after another *)
RECURSIVE EncodeRequestQuoteSetsGroupList(_)
EncodeRequestQuoteSetsGroupList(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeRequestQuoteSetsGroup(Head(messages)) \o EncodeRequestQuoteSetsGroupList(Tail(messages))

(* As many Request Quote Sets Group as the field that counts them says *)
RECURSIVE ReadRequestQuoteSetsGroupList(_, _)
ReadRequestQuoteSetsGroupList(bytes, count) ==
    IF count = 0
    THEN Ok(<< >>, bytes)
    ELSE LET one == DecodeRequestQuoteSetsGroup(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadRequestQuoteSetsGroupList(one.rest, count - 1)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Request Quote Sets Group of each kind, for the lists that carry them *)
OneRequestQuoteSetsGroup == { ZeroRequestQuoteSetsGroup }

(***************************************************************************)
(* Request Quote Sets Groups                                               *)
(***************************************************************************)

RequestQuoteSetsGroups ==
    [ blockLength           : Sample(2),
      requestQuoteSetsGroup : SampleLists(OneRequestQuoteSetsGroup) ]

EncodeRequestQuoteSetsGroups(message) ==
    message.blockLength
        \o EncodeUIntLE(Len(message.requestQuoteSetsGroup), 2)
        \o EncodeRequestQuoteSetsGroupList(message.requestQuoteSetsGroup)

DecodeRequestQuoteSetsGroups(bytes) ==
    LET blockLength == ReadBytes(bytes, 2) IN IF ~blockLength.ok THEN Fail ELSE
    LET numInGroup == ReadUIntLE(blockLength.rest, 2) IN IF ~numInGroup.ok THEN Fail ELSE
    LET requestQuoteSetsGroup == ReadRequestQuoteSetsGroupList(numInGroup.rest, numInGroup.value) IN IF ~requestQuoteSetsGroup.ok THEN Fail ELSE
    Ok([ blockLength           |-> blockLength.value,
         requestQuoteSetsGroup |-> requestQuoteSetsGroup.value ], requestQuoteSetsGroup.rest)

ZeroRequestQuoteSetsGroups ==
    [ blockLength           |-> [i \in 1 .. 2 |-> 0],
      requestQuoteSetsGroup |-> << >> ]

(* Request Quote Sets Groups at zero, then each field in turn at the values it is checked at *)
CheckedRequestQuoteSetsGroups ==
    { ZeroRequestQuoteSetsGroups }
        \cup { [ZeroRequestQuoteSetsGroups EXCEPT !.blockLength = one] : one \in Sample(2) }
        \cup { [ZeroRequestQuoteSetsGroups EXCEPT !.requestQuoteSetsGroup = one] : one \in SampleLists(OneRequestQuoteSetsGroup) }

(***************************************************************************)
(* Mass Quote Request Message                                              *)
(***************************************************************************)

MassQuoteRequestMessage ==
    [ quoteId                        : Sample(8),
      riskProtectionReset            : Sample(1),
      selfMatchPreventionId          : Sample(8),
      selfMatchPreventionInstruction : Sample(1),
      originatorUserId               : Sample(20),
      directElectronicAccess         : Sample(1),
      tradingCapacity                : Sample(1),
      liquidityProvision             : Sample(1),
      commodityDerivIndicator        : Sample(1),
      investmentDecision             : Sample(8),
      executionDecision              : Sample(8),
      clientIdCode                   : Sample(8),
      mifidId                        : Sample(8),
      requestQuoteSetsGroups         : RequestQuoteSetsGroups ]

EncodeMassQuoteRequestMessage(message) ==
    message.quoteId
        \o message.riskProtectionReset
        \o message.selfMatchPreventionId
        \o message.selfMatchPreventionInstruction
        \o message.originatorUserId
        \o message.directElectronicAccess
        \o message.tradingCapacity
        \o message.liquidityProvision
        \o message.commodityDerivIndicator
        \o message.investmentDecision
        \o message.executionDecision
        \o message.clientIdCode
        \o message.mifidId
        \o EncodeRequestQuoteSetsGroups(message.requestQuoteSetsGroups)

DecodeMassQuoteRequestMessage(bytes) ==
    LET quoteId == ReadBytes(bytes, 8) IN IF ~quoteId.ok THEN Fail ELSE
    LET riskProtectionReset == ReadBytes(quoteId.rest, 1) IN IF ~riskProtectionReset.ok THEN Fail ELSE
    LET selfMatchPreventionId == ReadBytes(riskProtectionReset.rest, 8) IN IF ~selfMatchPreventionId.ok THEN Fail ELSE
    LET selfMatchPreventionInstruction == ReadBytes(selfMatchPreventionId.rest, 1) IN IF ~selfMatchPreventionInstruction.ok THEN Fail ELSE
    LET originatorUserId == ReadBytes(selfMatchPreventionInstruction.rest, 20) IN IF ~originatorUserId.ok THEN Fail ELSE
    LET directElectronicAccess == ReadBytes(originatorUserId.rest, 1) IN IF ~directElectronicAccess.ok THEN Fail ELSE
    LET tradingCapacity == ReadBytes(directElectronicAccess.rest, 1) IN IF ~tradingCapacity.ok THEN Fail ELSE
    LET liquidityProvision == ReadBytes(tradingCapacity.rest, 1) IN IF ~liquidityProvision.ok THEN Fail ELSE
    LET commodityDerivIndicator == ReadBytes(liquidityProvision.rest, 1) IN IF ~commodityDerivIndicator.ok THEN Fail ELSE
    LET investmentDecision == ReadBytes(commodityDerivIndicator.rest, 8) IN IF ~investmentDecision.ok THEN Fail ELSE
    LET executionDecision == ReadBytes(investmentDecision.rest, 8) IN IF ~executionDecision.ok THEN Fail ELSE
    LET clientIdCode == ReadBytes(executionDecision.rest, 8) IN IF ~clientIdCode.ok THEN Fail ELSE
    LET mifidId == ReadBytes(clientIdCode.rest, 8) IN IF ~mifidId.ok THEN Fail ELSE
    LET requestQuoteSetsGroups == DecodeRequestQuoteSetsGroups(mifidId.rest) IN IF ~requestQuoteSetsGroups.ok THEN Fail ELSE
    Ok([ quoteId                        |-> quoteId.value,
         riskProtectionReset            |-> riskProtectionReset.value,
         selfMatchPreventionId          |-> selfMatchPreventionId.value,
         selfMatchPreventionInstruction |-> selfMatchPreventionInstruction.value,
         originatorUserId               |-> originatorUserId.value,
         directElectronicAccess         |-> directElectronicAccess.value,
         tradingCapacity                |-> tradingCapacity.value,
         liquidityProvision             |-> liquidityProvision.value,
         commodityDerivIndicator        |-> commodityDerivIndicator.value,
         investmentDecision             |-> investmentDecision.value,
         executionDecision              |-> executionDecision.value,
         clientIdCode                   |-> clientIdCode.value,
         mifidId                        |-> mifidId.value,
         requestQuoteSetsGroups         |-> requestQuoteSetsGroups.value ], requestQuoteSetsGroups.rest)

ZeroMassQuoteRequestMessage ==
    [ quoteId                        |-> [i \in 1 .. 8 |-> 0],
      riskProtectionReset            |-> [i \in 1 .. 1 |-> 0],
      selfMatchPreventionId          |-> [i \in 1 .. 8 |-> 0],
      selfMatchPreventionInstruction |-> [i \in 1 .. 1 |-> 0],
      originatorUserId               |-> [i \in 1 .. 20 |-> 0],
      directElectronicAccess         |-> [i \in 1 .. 1 |-> 0],
      tradingCapacity                |-> [i \in 1 .. 1 |-> 0],
      liquidityProvision             |-> [i \in 1 .. 1 |-> 0],
      commodityDerivIndicator        |-> [i \in 1 .. 1 |-> 0],
      investmentDecision             |-> [i \in 1 .. 8 |-> 0],
      executionDecision              |-> [i \in 1 .. 8 |-> 0],
      clientIdCode                   |-> [i \in 1 .. 8 |-> 0],
      mifidId                        |-> [i \in 1 .. 8 |-> 0],
      requestQuoteSetsGroups         |-> ZeroRequestQuoteSetsGroups ]

(* Mass Quote Request Message at zero, then each field in turn at the values it is checked at *)
CheckedMassQuoteRequestMessage ==
    { ZeroMassQuoteRequestMessage }
        \cup { [ZeroMassQuoteRequestMessage EXCEPT !.quoteId = one] : one \in Sample(8) }
        \cup { [ZeroMassQuoteRequestMessage EXCEPT !.riskProtectionReset = one] : one \in Sample(1) }
        \cup { [ZeroMassQuoteRequestMessage EXCEPT !.selfMatchPreventionId = one] : one \in Sample(8) }
        \cup { [ZeroMassQuoteRequestMessage EXCEPT !.selfMatchPreventionInstruction = one] : one \in Sample(1) }
        \cup { [ZeroMassQuoteRequestMessage EXCEPT !.originatorUserId = one] : one \in Sample(20) }
        \cup { [ZeroMassQuoteRequestMessage EXCEPT !.directElectronicAccess = one] : one \in Sample(1) }
        \cup { [ZeroMassQuoteRequestMessage EXCEPT !.tradingCapacity = one] : one \in Sample(1) }
        \cup { [ZeroMassQuoteRequestMessage EXCEPT !.liquidityProvision = one] : one \in Sample(1) }
        \cup { [ZeroMassQuoteRequestMessage EXCEPT !.commodityDerivIndicator = one] : one \in Sample(1) }
        \cup { [ZeroMassQuoteRequestMessage EXCEPT !.investmentDecision = one] : one \in Sample(8) }
        \cup { [ZeroMassQuoteRequestMessage EXCEPT !.executionDecision = one] : one \in Sample(8) }
        \cup { [ZeroMassQuoteRequestMessage EXCEPT !.clientIdCode = one] : one \in Sample(8) }
        \cup { [ZeroMassQuoteRequestMessage EXCEPT !.mifidId = one] : one \in Sample(8) }
        \cup { [ZeroMassQuoteRequestMessage EXCEPT !.requestQuoteSetsGroups = one] : one \in CheckedRequestQuoteSetsGroups }

(***************************************************************************)
(* Quote Entries Group: 12 bytes                                           *)
(***************************************************************************)

QuoteEntriesGroup ==
    [ underlyingSymbolOptional : Sample(4),
      underlyingSecurityId     : Sample(4),
      underlyingProduct        : Sample(4) ]

EncodeQuoteEntriesGroup(message) ==
    message.underlyingSymbolOptional
        \o message.underlyingSecurityId
        \o message.underlyingProduct

DecodeQuoteEntriesGroup(bytes) ==
    LET underlyingSymbolOptional == ReadBytes(bytes, 4) IN IF ~underlyingSymbolOptional.ok THEN Fail ELSE
    LET underlyingSecurityId == ReadBytes(underlyingSymbolOptional.rest, 4) IN IF ~underlyingSecurityId.ok THEN Fail ELSE
    LET underlyingProduct == ReadBytes(underlyingSecurityId.rest, 4) IN IF ~underlyingProduct.ok THEN Fail ELSE
    Ok([ underlyingSymbolOptional |-> underlyingSymbolOptional.value,
         underlyingSecurityId     |-> underlyingSecurityId.value,
         underlyingProduct        |-> underlyingProduct.value ], underlyingProduct.rest)

ZeroQuoteEntriesGroup ==
    [ underlyingSymbolOptional |-> [i \in 1 .. 4 |-> 0],
      underlyingSecurityId     |-> [i \in 1 .. 4 |-> 0],
      underlyingProduct        |-> [i \in 1 .. 4 |-> 0] ]

(* Quote Entries Group at zero, then each field in turn at the values it is checked at *)
CheckedQuoteEntriesGroup ==
    { ZeroQuoteEntriesGroup }
        \cup { [ZeroQuoteEntriesGroup EXCEPT !.underlyingSymbolOptional = one] : one \in Sample(4) }
        \cup { [ZeroQuoteEntriesGroup EXCEPT !.underlyingSecurityId = one] : one \in Sample(4) }
        \cup { [ZeroQuoteEntriesGroup EXCEPT !.underlyingProduct = one] : one \in Sample(4) }

(* A run of Quote Entries Group, written one after another *)
RECURSIVE EncodeQuoteEntriesGroupList(_)
EncodeQuoteEntriesGroupList(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeQuoteEntriesGroup(Head(messages)) \o EncodeQuoteEntriesGroupList(Tail(messages))

(* As many Quote Entries Group as the field that counts them says *)
RECURSIVE ReadQuoteEntriesGroupList(_, _)
ReadQuoteEntriesGroupList(bytes, count) ==
    IF count = 0
    THEN Ok(<< >>, bytes)
    ELSE LET one == DecodeQuoteEntriesGroup(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadQuoteEntriesGroupList(one.rest, count - 1)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Quote Entries Group of each kind, for the lists that carry them *)
OneQuoteEntriesGroup == { ZeroQuoteEntriesGroup }

(***************************************************************************)
(* Quote Entries Groups                                                    *)
(***************************************************************************)

QuoteEntriesGroups ==
    [ blockLength       : Sample(2),
      quoteEntriesGroup : SampleLists(OneQuoteEntriesGroup) ]

EncodeQuoteEntriesGroups(message) ==
    message.blockLength
        \o EncodeUIntLE(Len(message.quoteEntriesGroup), 2)
        \o EncodeQuoteEntriesGroupList(message.quoteEntriesGroup)

DecodeQuoteEntriesGroups(bytes) ==
    LET blockLength == ReadBytes(bytes, 2) IN IF ~blockLength.ok THEN Fail ELSE
    LET numInGroup == ReadUIntLE(blockLength.rest, 2) IN IF ~numInGroup.ok THEN Fail ELSE
    LET quoteEntriesGroup == ReadQuoteEntriesGroupList(numInGroup.rest, numInGroup.value) IN IF ~quoteEntriesGroup.ok THEN Fail ELSE
    Ok([ blockLength       |-> blockLength.value,
         quoteEntriesGroup |-> quoteEntriesGroup.value ], quoteEntriesGroup.rest)

ZeroQuoteEntriesGroups ==
    [ blockLength       |-> [i \in 1 .. 2 |-> 0],
      quoteEntriesGroup |-> << >> ]

(* Quote Entries Groups at zero, then each field in turn at the values it is checked at *)
CheckedQuoteEntriesGroups ==
    { ZeroQuoteEntriesGroups }
        \cup { [ZeroQuoteEntriesGroups EXCEPT !.blockLength = one] : one \in Sample(2) }
        \cup { [ZeroQuoteEntriesGroups EXCEPT !.quoteEntriesGroup = one] : one \in SampleLists(OneQuoteEntriesGroup) }

(***************************************************************************)
(* Quote Cancel Request Message                                            *)
(***************************************************************************)

QuoteCancelRequestMessage ==
    [ quoteId            : Sample(8),
      quoteCancelType    : Sample(1),
      originatorUserId   : Sample(20),
      quoteEntriesGroups : QuoteEntriesGroups ]

EncodeQuoteCancelRequestMessage(message) ==
    message.quoteId
        \o message.quoteCancelType
        \o message.originatorUserId
        \o EncodeQuoteEntriesGroups(message.quoteEntriesGroups)

DecodeQuoteCancelRequestMessage(bytes) ==
    LET quoteId == ReadBytes(bytes, 8) IN IF ~quoteId.ok THEN Fail ELSE
    LET quoteCancelType == ReadBytes(quoteId.rest, 1) IN IF ~quoteCancelType.ok THEN Fail ELSE
    LET originatorUserId == ReadBytes(quoteCancelType.rest, 20) IN IF ~originatorUserId.ok THEN Fail ELSE
    LET quoteEntriesGroups == DecodeQuoteEntriesGroups(originatorUserId.rest) IN IF ~quoteEntriesGroups.ok THEN Fail ELSE
    Ok([ quoteId            |-> quoteId.value,
         quoteCancelType    |-> quoteCancelType.value,
         originatorUserId   |-> originatorUserId.value,
         quoteEntriesGroups |-> quoteEntriesGroups.value ], quoteEntriesGroups.rest)

ZeroQuoteCancelRequestMessage ==
    [ quoteId            |-> [i \in 1 .. 8 |-> 0],
      quoteCancelType    |-> [i \in 1 .. 1 |-> 0],
      originatorUserId   |-> [i \in 1 .. 20 |-> 0],
      quoteEntriesGroups |-> ZeroQuoteEntriesGroups ]

(* Quote Cancel Request Message at zero, then each field in turn at the values it is checked at *)
CheckedQuoteCancelRequestMessage ==
    { ZeroQuoteCancelRequestMessage }
        \cup { [ZeroQuoteCancelRequestMessage EXCEPT !.quoteId = one] : one \in Sample(8) }
        \cup { [ZeroQuoteCancelRequestMessage EXCEPT !.quoteCancelType = one] : one \in Sample(1) }
        \cup { [ZeroQuoteCancelRequestMessage EXCEPT !.originatorUserId = one] : one \in Sample(20) }
        \cup { [ZeroQuoteCancelRequestMessage EXCEPT !.quoteEntriesGroups = one] : one \in CheckedQuoteEntriesGroups }

(***************************************************************************)
(* Create Strategy Legs Group: 22 bytes                                    *)
(***************************************************************************)

CreateStrategyLegsGroup ==
    [ legSymbol                      : Sample(4),
      legSecurityType                : Sample(1),
      legSide                        : Sample(1),
      legRatioQtyDenominatorOptional : Sample(2),
      legRatioQtyNumeratorOptional   : Sample(2),
      legPrice                       : Sample(8),
      legOptionDelta                 : Sample(4) ]

EncodeCreateStrategyLegsGroup(message) ==
    message.legSymbol
        \o message.legSecurityType
        \o message.legSide
        \o message.legRatioQtyDenominatorOptional
        \o message.legRatioQtyNumeratorOptional
        \o message.legPrice
        \o message.legOptionDelta

DecodeCreateStrategyLegsGroup(bytes) ==
    LET legSymbol == ReadBytes(bytes, 4) IN IF ~legSymbol.ok THEN Fail ELSE
    LET legSecurityType == ReadBytes(legSymbol.rest, 1) IN IF ~legSecurityType.ok THEN Fail ELSE
    LET legSide == ReadBytes(legSecurityType.rest, 1) IN IF ~legSide.ok THEN Fail ELSE
    LET legRatioQtyDenominatorOptional == ReadBytes(legSide.rest, 2) IN IF ~legRatioQtyDenominatorOptional.ok THEN Fail ELSE
    LET legRatioQtyNumeratorOptional == ReadBytes(legRatioQtyDenominatorOptional.rest, 2) IN IF ~legRatioQtyNumeratorOptional.ok THEN Fail ELSE
    LET legPrice == ReadBytes(legRatioQtyNumeratorOptional.rest, 8) IN IF ~legPrice.ok THEN Fail ELSE
    LET legOptionDelta == ReadBytes(legPrice.rest, 4) IN IF ~legOptionDelta.ok THEN Fail ELSE
    Ok([ legSymbol                      |-> legSymbol.value,
         legSecurityType                |-> legSecurityType.value,
         legSide                        |-> legSide.value,
         legRatioQtyDenominatorOptional |-> legRatioQtyDenominatorOptional.value,
         legRatioQtyNumeratorOptional   |-> legRatioQtyNumeratorOptional.value,
         legPrice                       |-> legPrice.value,
         legOptionDelta                 |-> legOptionDelta.value ], legOptionDelta.rest)

ZeroCreateStrategyLegsGroup ==
    [ legSymbol                      |-> [i \in 1 .. 4 |-> 0],
      legSecurityType                |-> [i \in 1 .. 1 |-> 0],
      legSide                        |-> [i \in 1 .. 1 |-> 0],
      legRatioQtyDenominatorOptional |-> [i \in 1 .. 2 |-> 0],
      legRatioQtyNumeratorOptional   |-> [i \in 1 .. 2 |-> 0],
      legPrice                       |-> [i \in 1 .. 8 |-> 0],
      legOptionDelta                 |-> [i \in 1 .. 4 |-> 0] ]

(* Create Strategy Legs Group at zero, then each field in turn at the values it is checked at *)
CheckedCreateStrategyLegsGroup ==
    { ZeroCreateStrategyLegsGroup }
        \cup { [ZeroCreateStrategyLegsGroup EXCEPT !.legSymbol = one] : one \in Sample(4) }
        \cup { [ZeroCreateStrategyLegsGroup EXCEPT !.legSecurityType = one] : one \in Sample(1) }
        \cup { [ZeroCreateStrategyLegsGroup EXCEPT !.legSide = one] : one \in Sample(1) }
        \cup { [ZeroCreateStrategyLegsGroup EXCEPT !.legRatioQtyDenominatorOptional = one] : one \in Sample(2) }
        \cup { [ZeroCreateStrategyLegsGroup EXCEPT !.legRatioQtyNumeratorOptional = one] : one \in Sample(2) }
        \cup { [ZeroCreateStrategyLegsGroup EXCEPT !.legPrice = one] : one \in Sample(8) }
        \cup { [ZeroCreateStrategyLegsGroup EXCEPT !.legOptionDelta = one] : one \in Sample(4) }

(* A run of Create Strategy Legs Group, written one after another *)
RECURSIVE EncodeCreateStrategyLegsGroupList(_)
EncodeCreateStrategyLegsGroupList(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeCreateStrategyLegsGroup(Head(messages)) \o EncodeCreateStrategyLegsGroupList(Tail(messages))

(* As many Create Strategy Legs Group as the field that counts them says *)
RECURSIVE ReadCreateStrategyLegsGroupList(_, _)
ReadCreateStrategyLegsGroupList(bytes, count) ==
    IF count = 0
    THEN Ok(<< >>, bytes)
    ELSE LET one == DecodeCreateStrategyLegsGroup(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadCreateStrategyLegsGroupList(one.rest, count - 1)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Create Strategy Legs Group of each kind, for the lists that carry them *)
OneCreateStrategyLegsGroup == { ZeroCreateStrategyLegsGroup }

(***************************************************************************)
(* Create Strategy Legs Groups                                             *)
(***************************************************************************)

CreateStrategyLegsGroups ==
    [ blockLength             : Sample(2),
      createStrategyLegsGroup : SampleLists(OneCreateStrategyLegsGroup) ]

EncodeCreateStrategyLegsGroups(message) ==
    message.blockLength
        \o EncodeUIntLE(Len(message.createStrategyLegsGroup), 2)
        \o EncodeCreateStrategyLegsGroupList(message.createStrategyLegsGroup)

DecodeCreateStrategyLegsGroups(bytes) ==
    LET blockLength == ReadBytes(bytes, 2) IN IF ~blockLength.ok THEN Fail ELSE
    LET numInGroup == ReadUIntLE(blockLength.rest, 2) IN IF ~numInGroup.ok THEN Fail ELSE
    LET createStrategyLegsGroup == ReadCreateStrategyLegsGroupList(numInGroup.rest, numInGroup.value) IN IF ~createStrategyLegsGroup.ok THEN Fail ELSE
    Ok([ blockLength             |-> blockLength.value,
         createStrategyLegsGroup |-> createStrategyLegsGroup.value ], createStrategyLegsGroup.rest)

ZeroCreateStrategyLegsGroups ==
    [ blockLength             |-> [i \in 1 .. 2 |-> 0],
      createStrategyLegsGroup |-> << >> ]

(* Create Strategy Legs Groups at zero, then each field in turn at the values it is checked at *)
CheckedCreateStrategyLegsGroups ==
    { ZeroCreateStrategyLegsGroups }
        \cup { [ZeroCreateStrategyLegsGroups EXCEPT !.blockLength = one] : one \in Sample(2) }
        \cup { [ZeroCreateStrategyLegsGroups EXCEPT !.createStrategyLegsGroup = one] : one \in SampleLists(OneCreateStrategyLegsGroup) }

(***************************************************************************)
(* Security Definition Request Create Strategy Message                     *)
(***************************************************************************)

SecurityDefinitionRequestCreateStrategyMessage ==
    [ securityReqId            : Sample(4),
      securityRequestType      : Sample(1),
      marketTypeId             : Sample(4),
      securitySubTypeOptional  : Sample(2),
      productIdOptional        : Sample(4),
      startDate                : Sample(2),
      endDate                  : Sample(2),
      securityType             : Sample(1),
      createStrategyLegsGroups : CreateStrategyLegsGroups ]

EncodeSecurityDefinitionRequestCreateStrategyMessage(message) ==
    message.securityReqId
        \o message.securityRequestType
        \o message.marketTypeId
        \o message.securitySubTypeOptional
        \o message.productIdOptional
        \o message.startDate
        \o message.endDate
        \o message.securityType
        \o EncodeCreateStrategyLegsGroups(message.createStrategyLegsGroups)

DecodeSecurityDefinitionRequestCreateStrategyMessage(bytes) ==
    LET securityReqId == ReadBytes(bytes, 4) IN IF ~securityReqId.ok THEN Fail ELSE
    LET securityRequestType == ReadBytes(securityReqId.rest, 1) IN IF ~securityRequestType.ok THEN Fail ELSE
    LET marketTypeId == ReadBytes(securityRequestType.rest, 4) IN IF ~marketTypeId.ok THEN Fail ELSE
    LET securitySubTypeOptional == ReadBytes(marketTypeId.rest, 2) IN IF ~securitySubTypeOptional.ok THEN Fail ELSE
    LET productIdOptional == ReadBytes(securitySubTypeOptional.rest, 4) IN IF ~productIdOptional.ok THEN Fail ELSE
    LET startDate == ReadBytes(productIdOptional.rest, 2) IN IF ~startDate.ok THEN Fail ELSE
    LET endDate == ReadBytes(startDate.rest, 2) IN IF ~endDate.ok THEN Fail ELSE
    LET securityType == ReadBytes(endDate.rest, 1) IN IF ~securityType.ok THEN Fail ELSE
    LET createStrategyLegsGroups == DecodeCreateStrategyLegsGroups(securityType.rest) IN IF ~createStrategyLegsGroups.ok THEN Fail ELSE
    Ok([ securityReqId            |-> securityReqId.value,
         securityRequestType      |-> securityRequestType.value,
         marketTypeId             |-> marketTypeId.value,
         securitySubTypeOptional  |-> securitySubTypeOptional.value,
         productIdOptional        |-> productIdOptional.value,
         startDate                |-> startDate.value,
         endDate                  |-> endDate.value,
         securityType             |-> securityType.value,
         createStrategyLegsGroups |-> createStrategyLegsGroups.value ], createStrategyLegsGroups.rest)

ZeroSecurityDefinitionRequestCreateStrategyMessage ==
    [ securityReqId            |-> [i \in 1 .. 4 |-> 0],
      securityRequestType      |-> [i \in 1 .. 1 |-> 0],
      marketTypeId             |-> [i \in 1 .. 4 |-> 0],
      securitySubTypeOptional  |-> [i \in 1 .. 2 |-> 0],
      productIdOptional        |-> [i \in 1 .. 4 |-> 0],
      startDate                |-> [i \in 1 .. 2 |-> 0],
      endDate                  |-> [i \in 1 .. 2 |-> 0],
      securityType             |-> [i \in 1 .. 1 |-> 0],
      createStrategyLegsGroups |-> ZeroCreateStrategyLegsGroups ]

(* Security Definition Request Create Strategy Message at zero, then each field in turn at the values it is checked at *)
CheckedSecurityDefinitionRequestCreateStrategyMessage ==
    { ZeroSecurityDefinitionRequestCreateStrategyMessage }
        \cup { [ZeroSecurityDefinitionRequestCreateStrategyMessage EXCEPT !.securityReqId = one] : one \in Sample(4) }
        \cup { [ZeroSecurityDefinitionRequestCreateStrategyMessage EXCEPT !.securityRequestType = one] : one \in Sample(1) }
        \cup { [ZeroSecurityDefinitionRequestCreateStrategyMessage EXCEPT !.marketTypeId = one] : one \in Sample(4) }
        \cup { [ZeroSecurityDefinitionRequestCreateStrategyMessage EXCEPT !.securitySubTypeOptional = one] : one \in Sample(2) }
        \cup { [ZeroSecurityDefinitionRequestCreateStrategyMessage EXCEPT !.productIdOptional = one] : one \in Sample(4) }
        \cup { [ZeroSecurityDefinitionRequestCreateStrategyMessage EXCEPT !.startDate = one] : one \in Sample(2) }
        \cup { [ZeroSecurityDefinitionRequestCreateStrategyMessage EXCEPT !.endDate = one] : one \in Sample(2) }
        \cup { [ZeroSecurityDefinitionRequestCreateStrategyMessage EXCEPT !.securityType = one] : one \in Sample(1) }
        \cup { [ZeroSecurityDefinitionRequestCreateStrategyMessage EXCEPT !.createStrategyLegsGroups = one] : one \in CheckedCreateStrategyLegsGroups }

(***************************************************************************)
(* Security Definition Request Create Flex Message: 28 bytes               *)
(***************************************************************************)

SecurityDefinitionRequestCreateFlexMessage ==
    [ securityReqId       : Sample(4),
      securityRequestType : Sample(1),
      marketTypeId        : Sample(4),
      securityType        : Sample(1),
      maturityDate        : Sample(2),
      productIdOptional   : Sample(4),
      symbolOptional      : Sample(4),
      strikePrice         : Sample(8) ]

EncodeSecurityDefinitionRequestCreateFlexMessage(message) ==
    message.securityReqId
        \o message.securityRequestType
        \o message.marketTypeId
        \o message.securityType
        \o message.maturityDate
        \o message.productIdOptional
        \o message.symbolOptional
        \o message.strikePrice

DecodeSecurityDefinitionRequestCreateFlexMessage(bytes) ==
    LET securityReqId == ReadBytes(bytes, 4) IN IF ~securityReqId.ok THEN Fail ELSE
    LET securityRequestType == ReadBytes(securityReqId.rest, 1) IN IF ~securityRequestType.ok THEN Fail ELSE
    LET marketTypeId == ReadBytes(securityRequestType.rest, 4) IN IF ~marketTypeId.ok THEN Fail ELSE
    LET securityType == ReadBytes(marketTypeId.rest, 1) IN IF ~securityType.ok THEN Fail ELSE
    LET maturityDate == ReadBytes(securityType.rest, 2) IN IF ~maturityDate.ok THEN Fail ELSE
    LET productIdOptional == ReadBytes(maturityDate.rest, 4) IN IF ~productIdOptional.ok THEN Fail ELSE
    LET symbolOptional == ReadBytes(productIdOptional.rest, 4) IN IF ~symbolOptional.ok THEN Fail ELSE
    LET strikePrice == ReadBytes(symbolOptional.rest, 8) IN IF ~strikePrice.ok THEN Fail ELSE
    Ok([ securityReqId       |-> securityReqId.value,
         securityRequestType |-> securityRequestType.value,
         marketTypeId        |-> marketTypeId.value,
         securityType        |-> securityType.value,
         maturityDate        |-> maturityDate.value,
         productIdOptional   |-> productIdOptional.value,
         symbolOptional      |-> symbolOptional.value,
         strikePrice         |-> strikePrice.value ], strikePrice.rest)

ZeroSecurityDefinitionRequestCreateFlexMessage ==
    [ securityReqId       |-> [i \in 1 .. 4 |-> 0],
      securityRequestType |-> [i \in 1 .. 1 |-> 0],
      marketTypeId        |-> [i \in 1 .. 4 |-> 0],
      securityType        |-> [i \in 1 .. 1 |-> 0],
      maturityDate        |-> [i \in 1 .. 2 |-> 0],
      productIdOptional   |-> [i \in 1 .. 4 |-> 0],
      symbolOptional      |-> [i \in 1 .. 4 |-> 0],
      strikePrice         |-> [i \in 1 .. 8 |-> 0] ]

(* Security Definition Request Create Flex Message at zero, then each field in turn at the values it is checked at *)
CheckedSecurityDefinitionRequestCreateFlexMessage ==
    { ZeroSecurityDefinitionRequestCreateFlexMessage }
        \cup { [ZeroSecurityDefinitionRequestCreateFlexMessage EXCEPT !.securityReqId = one] : one \in Sample(4) }
        \cup { [ZeroSecurityDefinitionRequestCreateFlexMessage EXCEPT !.securityRequestType = one] : one \in Sample(1) }
        \cup { [ZeroSecurityDefinitionRequestCreateFlexMessage EXCEPT !.marketTypeId = one] : one \in Sample(4) }
        \cup { [ZeroSecurityDefinitionRequestCreateFlexMessage EXCEPT !.securityType = one] : one \in Sample(1) }
        \cup { [ZeroSecurityDefinitionRequestCreateFlexMessage EXCEPT !.maturityDate = one] : one \in Sample(2) }
        \cup { [ZeroSecurityDefinitionRequestCreateFlexMessage EXCEPT !.productIdOptional = one] : one \in Sample(4) }
        \cup { [ZeroSecurityDefinitionRequestCreateFlexMessage EXCEPT !.symbolOptional = one] : one \in Sample(4) }
        \cup { [ZeroSecurityDefinitionRequestCreateFlexMessage EXCEPT !.strikePrice = one] : one \in Sample(8) }

(***************************************************************************)
(* Exec Id order Exec Id: 20 bytes                                         *)
(***************************************************************************)

ExecIdOrderExecId ==
    [ systemId                 : Sample(8),
      systemSequenceId         : Sample(4),
      transactTimeUtcTimestamp : Sample(8) ]

EncodeExecIdOrderExecId(message) ==
    message.systemId
        \o message.systemSequenceId
        \o message.transactTimeUtcTimestamp

DecodeExecIdOrderExecId(bytes) ==
    LET systemId == ReadBytes(bytes, 8) IN IF ~systemId.ok THEN Fail ELSE
    LET systemSequenceId == ReadBytes(systemId.rest, 4) IN IF ~systemSequenceId.ok THEN Fail ELSE
    LET transactTimeUtcTimestamp == ReadBytes(systemSequenceId.rest, 8) IN IF ~transactTimeUtcTimestamp.ok THEN Fail ELSE
    Ok([ systemId                 |-> systemId.value,
         systemSequenceId         |-> systemSequenceId.value,
         transactTimeUtcTimestamp |-> transactTimeUtcTimestamp.value ], transactTimeUtcTimestamp.rest)

ZeroExecIdOrderExecId ==
    [ systemId                 |-> [i \in 1 .. 8 |-> 0],
      systemSequenceId         |-> [i \in 1 .. 4 |-> 0],
      transactTimeUtcTimestamp |-> [i \in 1 .. 8 |-> 0] ]

(* Exec Id order Exec Id at zero, then each field in turn at the values it is checked at *)
CheckedExecIdOrderExecId ==
    { ZeroExecIdOrderExecId }
        \cup { [ZeroExecIdOrderExecId EXCEPT !.systemId = one] : one \in Sample(8) }
        \cup { [ZeroExecIdOrderExecId EXCEPT !.systemSequenceId = one] : one \in Sample(4) }
        \cup { [ZeroExecIdOrderExecId EXCEPT !.transactTimeUtcTimestamp = one] : one \in Sample(8) }

(***************************************************************************)
(* Orig Order Id: 16 bytes                                                 *)
(***************************************************************************)

OrigOrderId ==
    [ originalSystemId          : Sample(8),
      originalCreationTimestamp : Sample(8) ]

EncodeOrigOrderId(message) ==
    message.originalSystemId
        \o message.originalCreationTimestamp

DecodeOrigOrderId(bytes) ==
    LET originalSystemId == ReadBytes(bytes, 8) IN IF ~originalSystemId.ok THEN Fail ELSE
    LET originalCreationTimestamp == ReadBytes(originalSystemId.rest, 8) IN IF ~originalCreationTimestamp.ok THEN Fail ELSE
    Ok([ originalSystemId          |-> originalSystemId.value,
         originalCreationTimestamp |-> originalCreationTimestamp.value ], originalCreationTimestamp.rest)

ZeroOrigOrderId ==
    [ originalSystemId          |-> [i \in 1 .. 8 |-> 0],
      originalCreationTimestamp |-> [i \in 1 .. 8 |-> 0] ]

(* Orig Order Id at zero, then each field in turn at the values it is checked at *)
CheckedOrigOrderId ==
    { ZeroOrigOrderId }
        \cup { [ZeroOrigOrderId EXCEPT !.originalSystemId = one] : one \in Sample(8) }
        \cup { [ZeroOrigOrderId EXCEPT !.originalCreationTimestamp = one] : one \in Sample(8) }

(***************************************************************************)
(* Execution Report New Message: 133 bytes                                 *)
(***************************************************************************)

ExecutionReportNewMessage ==
    [ originatorUserId  : Sample(20),
      execIdOrderExecId : ExecIdOrderExecId,
      clOrdId           : Sample(8),
      symbol            : Sample(4),
      ordType           : Sample(1),
      side              : Sample(1),
      origOrderId       : OrigOrderId,
      leavesQty         : Sample(8),
      priceOptional     : Sample(8),
      meAcceptanceTime  : Sample(8),
      timePriority      : Sample(8),
      orderStatus       : Sample(1),
      memo              : Sample(30) ]

EncodeExecutionReportNewMessage(message) ==
    message.originatorUserId
        \o EncodeExecIdOrderExecId(message.execIdOrderExecId)
        \o message.clOrdId
        \o message.symbol
        \o message.ordType
        \o message.side
        \o EncodeOrigOrderId(message.origOrderId)
        \o message.leavesQty
        \o message.priceOptional
        \o message.meAcceptanceTime
        \o message.timePriority
        \o message.orderStatus
        \o message.memo

DecodeExecutionReportNewMessage(bytes) ==
    LET originatorUserId == ReadBytes(bytes, 20) IN IF ~originatorUserId.ok THEN Fail ELSE
    LET execIdOrderExecId == DecodeExecIdOrderExecId(originatorUserId.rest) IN IF ~execIdOrderExecId.ok THEN Fail ELSE
    LET clOrdId == ReadBytes(execIdOrderExecId.rest, 8) IN IF ~clOrdId.ok THEN Fail ELSE
    LET symbol == ReadBytes(clOrdId.rest, 4) IN IF ~symbol.ok THEN Fail ELSE
    LET ordType == ReadBytes(symbol.rest, 1) IN IF ~ordType.ok THEN Fail ELSE
    LET side == ReadBytes(ordType.rest, 1) IN IF ~side.ok THEN Fail ELSE
    LET origOrderId == DecodeOrigOrderId(side.rest) IN IF ~origOrderId.ok THEN Fail ELSE
    LET leavesQty == ReadBytes(origOrderId.rest, 8) IN IF ~leavesQty.ok THEN Fail ELSE
    LET priceOptional == ReadBytes(leavesQty.rest, 8) IN IF ~priceOptional.ok THEN Fail ELSE
    LET meAcceptanceTime == ReadBytes(priceOptional.rest, 8) IN IF ~meAcceptanceTime.ok THEN Fail ELSE
    LET timePriority == ReadBytes(meAcceptanceTime.rest, 8) IN IF ~timePriority.ok THEN Fail ELSE
    LET orderStatus == ReadBytes(timePriority.rest, 1) IN IF ~orderStatus.ok THEN Fail ELSE
    LET memo == ReadBytes(orderStatus.rest, 30) IN IF ~memo.ok THEN Fail ELSE
    Ok([ originatorUserId  |-> originatorUserId.value,
         execIdOrderExecId |-> execIdOrderExecId.value,
         clOrdId           |-> clOrdId.value,
         symbol            |-> symbol.value,
         ordType           |-> ordType.value,
         side              |-> side.value,
         origOrderId       |-> origOrderId.value,
         leavesQty         |-> leavesQty.value,
         priceOptional     |-> priceOptional.value,
         meAcceptanceTime  |-> meAcceptanceTime.value,
         timePriority      |-> timePriority.value,
         orderStatus       |-> orderStatus.value,
         memo              |-> memo.value ], memo.rest)

ZeroExecutionReportNewMessage ==
    [ originatorUserId  |-> [i \in 1 .. 20 |-> 0],
      execIdOrderExecId |-> ZeroExecIdOrderExecId,
      clOrdId           |-> [i \in 1 .. 8 |-> 0],
      symbol            |-> [i \in 1 .. 4 |-> 0],
      ordType           |-> [i \in 1 .. 1 |-> 0],
      side              |-> [i \in 1 .. 1 |-> 0],
      origOrderId       |-> ZeroOrigOrderId,
      leavesQty         |-> [i \in 1 .. 8 |-> 0],
      priceOptional     |-> [i \in 1 .. 8 |-> 0],
      meAcceptanceTime  |-> [i \in 1 .. 8 |-> 0],
      timePriority      |-> [i \in 1 .. 8 |-> 0],
      orderStatus       |-> [i \in 1 .. 1 |-> 0],
      memo              |-> [i \in 1 .. 30 |-> 0] ]

(* Execution Report New Message at zero, then each field in turn at the values it is checked at *)
CheckedExecutionReportNewMessage ==
    { ZeroExecutionReportNewMessage }
        \cup { [ZeroExecutionReportNewMessage EXCEPT !.originatorUserId = one] : one \in Sample(20) }
        \cup { [ZeroExecutionReportNewMessage EXCEPT !.execIdOrderExecId = one] : one \in CheckedExecIdOrderExecId }
        \cup { [ZeroExecutionReportNewMessage EXCEPT !.clOrdId = one] : one \in Sample(8) }
        \cup { [ZeroExecutionReportNewMessage EXCEPT !.symbol = one] : one \in Sample(4) }
        \cup { [ZeroExecutionReportNewMessage EXCEPT !.ordType = one] : one \in Sample(1) }
        \cup { [ZeroExecutionReportNewMessage EXCEPT !.side = one] : one \in Sample(1) }
        \cup { [ZeroExecutionReportNewMessage EXCEPT !.origOrderId = one] : one \in CheckedOrigOrderId }
        \cup { [ZeroExecutionReportNewMessage EXCEPT !.leavesQty = one] : one \in Sample(8) }
        \cup { [ZeroExecutionReportNewMessage EXCEPT !.priceOptional = one] : one \in Sample(8) }
        \cup { [ZeroExecutionReportNewMessage EXCEPT !.meAcceptanceTime = one] : one \in Sample(8) }
        \cup { [ZeroExecutionReportNewMessage EXCEPT !.timePriority = one] : one \in Sample(8) }
        \cup { [ZeroExecutionReportNewMessage EXCEPT !.orderStatus = one] : one \in Sample(1) }
        \cup { [ZeroExecutionReportNewMessage EXCEPT !.memo = one] : one \in Sample(30) }

(***************************************************************************)
(* Exec Id order Exec Id: 20 bytes                                         *)
(***************************************************************************)

ExecIdOrderExecId2 ==
    [ systemId                 : Sample(8),
      systemSequenceId         : Sample(4),
      transactTimeUtcTimestamp : Sample(8) ]

EncodeExecIdOrderExecId2(message) ==
    message.systemId
        \o message.systemSequenceId
        \o message.transactTimeUtcTimestamp

DecodeExecIdOrderExecId2(bytes) ==
    LET systemId == ReadBytes(bytes, 8) IN IF ~systemId.ok THEN Fail ELSE
    LET systemSequenceId == ReadBytes(systemId.rest, 4) IN IF ~systemSequenceId.ok THEN Fail ELSE
    LET transactTimeUtcTimestamp == ReadBytes(systemSequenceId.rest, 8) IN IF ~transactTimeUtcTimestamp.ok THEN Fail ELSE
    Ok([ systemId                 |-> systemId.value,
         systemSequenceId         |-> systemSequenceId.value,
         transactTimeUtcTimestamp |-> transactTimeUtcTimestamp.value ], transactTimeUtcTimestamp.rest)

ZeroExecIdOrderExecId2 ==
    [ systemId                 |-> [i \in 1 .. 8 |-> 0],
      systemSequenceId         |-> [i \in 1 .. 4 |-> 0],
      transactTimeUtcTimestamp |-> [i \in 1 .. 8 |-> 0] ]

(* Exec Id order Exec Id at zero, then each field in turn at the values it is checked at *)
CheckedExecIdOrderExecId2 ==
    { ZeroExecIdOrderExecId2 }
        \cup { [ZeroExecIdOrderExecId2 EXCEPT !.systemId = one] : one \in Sample(8) }
        \cup { [ZeroExecIdOrderExecId2 EXCEPT !.systemSequenceId = one] : one \in Sample(4) }
        \cup { [ZeroExecIdOrderExecId2 EXCEPT !.transactTimeUtcTimestamp = one] : one \in Sample(8) }

(***************************************************************************)
(* Orig Order Id: 16 bytes                                                 *)
(***************************************************************************)

OrigOrderId2 ==
    [ originalSystemId          : Sample(8),
      originalCreationTimestamp : Sample(8) ]

EncodeOrigOrderId2(message) ==
    message.originalSystemId
        \o message.originalCreationTimestamp

DecodeOrigOrderId2(bytes) ==
    LET originalSystemId == ReadBytes(bytes, 8) IN IF ~originalSystemId.ok THEN Fail ELSE
    LET originalCreationTimestamp == ReadBytes(originalSystemId.rest, 8) IN IF ~originalCreationTimestamp.ok THEN Fail ELSE
    Ok([ originalSystemId          |-> originalSystemId.value,
         originalCreationTimestamp |-> originalCreationTimestamp.value ], originalCreationTimestamp.rest)

ZeroOrigOrderId2 ==
    [ originalSystemId          |-> [i \in 1 .. 8 |-> 0],
      originalCreationTimestamp |-> [i \in 1 .. 8 |-> 0] ]

(* Orig Order Id at zero, then each field in turn at the values it is checked at *)
CheckedOrigOrderId2 ==
    { ZeroOrigOrderId2 }
        \cup { [ZeroOrigOrderId2 EXCEPT !.originalSystemId = one] : one \in Sample(8) }
        \cup { [ZeroOrigOrderId2 EXCEPT !.originalCreationTimestamp = one] : one \in Sample(8) }

(***************************************************************************)
(* Execution Report Modify Message: 153 bytes                              *)
(***************************************************************************)

ExecutionReportModifyMessage ==
    [ originatorUserId       : Sample(20),
      execIdOrderExecId      : ExecIdOrderExecId2,
      clOrdId                : Sample(8),
      symbol                 : Sample(4),
      ordType                : Sample(1),
      side                   : Sample(1),
      origOrderId            : OrigOrderId2,
      origClOrdIdOptional    : Sample(8),
      leavesQty              : Sample(8),
      cumQty                 : Sample(8),
      priceOptional          : Sample(8),
      meAcceptanceTime       : Sample(8),
      timePriority           : Sample(8),
      execType               : Sample(1),
      orderStatus            : Sample(1),
      orderState             : Sample(1),
      execRestatementReason  : Sample(1),
      orderModificationFlags : Sample(1),
      memo                   : Sample(30) ]

EncodeExecutionReportModifyMessage(message) ==
    message.originatorUserId
        \o EncodeExecIdOrderExecId2(message.execIdOrderExecId)
        \o message.clOrdId
        \o message.symbol
        \o message.ordType
        \o message.side
        \o EncodeOrigOrderId2(message.origOrderId)
        \o message.origClOrdIdOptional
        \o message.leavesQty
        \o message.cumQty
        \o message.priceOptional
        \o message.meAcceptanceTime
        \o message.timePriority
        \o message.execType
        \o message.orderStatus
        \o message.orderState
        \o message.execRestatementReason
        \o message.orderModificationFlags
        \o message.memo

DecodeExecutionReportModifyMessage(bytes) ==
    LET originatorUserId == ReadBytes(bytes, 20) IN IF ~originatorUserId.ok THEN Fail ELSE
    LET execIdOrderExecId == DecodeExecIdOrderExecId2(originatorUserId.rest) IN IF ~execIdOrderExecId.ok THEN Fail ELSE
    LET clOrdId == ReadBytes(execIdOrderExecId.rest, 8) IN IF ~clOrdId.ok THEN Fail ELSE
    LET symbol == ReadBytes(clOrdId.rest, 4) IN IF ~symbol.ok THEN Fail ELSE
    LET ordType == ReadBytes(symbol.rest, 1) IN IF ~ordType.ok THEN Fail ELSE
    LET side == ReadBytes(ordType.rest, 1) IN IF ~side.ok THEN Fail ELSE
    LET origOrderId == DecodeOrigOrderId2(side.rest) IN IF ~origOrderId.ok THEN Fail ELSE
    LET origClOrdIdOptional == ReadBytes(origOrderId.rest, 8) IN IF ~origClOrdIdOptional.ok THEN Fail ELSE
    LET leavesQty == ReadBytes(origClOrdIdOptional.rest, 8) IN IF ~leavesQty.ok THEN Fail ELSE
    LET cumQty == ReadBytes(leavesQty.rest, 8) IN IF ~cumQty.ok THEN Fail ELSE
    LET priceOptional == ReadBytes(cumQty.rest, 8) IN IF ~priceOptional.ok THEN Fail ELSE
    LET meAcceptanceTime == ReadBytes(priceOptional.rest, 8) IN IF ~meAcceptanceTime.ok THEN Fail ELSE
    LET timePriority == ReadBytes(meAcceptanceTime.rest, 8) IN IF ~timePriority.ok THEN Fail ELSE
    LET execType == ReadBytes(timePriority.rest, 1) IN IF ~execType.ok THEN Fail ELSE
    LET orderStatus == ReadBytes(execType.rest, 1) IN IF ~orderStatus.ok THEN Fail ELSE
    LET orderState == ReadBytes(orderStatus.rest, 1) IN IF ~orderState.ok THEN Fail ELSE
    LET execRestatementReason == ReadBytes(orderState.rest, 1) IN IF ~execRestatementReason.ok THEN Fail ELSE
    LET orderModificationFlags == ReadBytes(execRestatementReason.rest, 1) IN IF ~orderModificationFlags.ok THEN Fail ELSE
    LET memo == ReadBytes(orderModificationFlags.rest, 30) IN IF ~memo.ok THEN Fail ELSE
    Ok([ originatorUserId       |-> originatorUserId.value,
         execIdOrderExecId      |-> execIdOrderExecId.value,
         clOrdId                |-> clOrdId.value,
         symbol                 |-> symbol.value,
         ordType                |-> ordType.value,
         side                   |-> side.value,
         origOrderId            |-> origOrderId.value,
         origClOrdIdOptional    |-> origClOrdIdOptional.value,
         leavesQty              |-> leavesQty.value,
         cumQty                 |-> cumQty.value,
         priceOptional          |-> priceOptional.value,
         meAcceptanceTime       |-> meAcceptanceTime.value,
         timePriority           |-> timePriority.value,
         execType               |-> execType.value,
         orderStatus            |-> orderStatus.value,
         orderState             |-> orderState.value,
         execRestatementReason  |-> execRestatementReason.value,
         orderModificationFlags |-> orderModificationFlags.value,
         memo                   |-> memo.value ], memo.rest)

ZeroExecutionReportModifyMessage ==
    [ originatorUserId       |-> [i \in 1 .. 20 |-> 0],
      execIdOrderExecId      |-> ZeroExecIdOrderExecId2,
      clOrdId                |-> [i \in 1 .. 8 |-> 0],
      symbol                 |-> [i \in 1 .. 4 |-> 0],
      ordType                |-> [i \in 1 .. 1 |-> 0],
      side                   |-> [i \in 1 .. 1 |-> 0],
      origOrderId            |-> ZeroOrigOrderId2,
      origClOrdIdOptional    |-> [i \in 1 .. 8 |-> 0],
      leavesQty              |-> [i \in 1 .. 8 |-> 0],
      cumQty                 |-> [i \in 1 .. 8 |-> 0],
      priceOptional          |-> [i \in 1 .. 8 |-> 0],
      meAcceptanceTime       |-> [i \in 1 .. 8 |-> 0],
      timePriority           |-> [i \in 1 .. 8 |-> 0],
      execType               |-> [i \in 1 .. 1 |-> 0],
      orderStatus            |-> [i \in 1 .. 1 |-> 0],
      orderState             |-> [i \in 1 .. 1 |-> 0],
      execRestatementReason  |-> [i \in 1 .. 1 |-> 0],
      orderModificationFlags |-> [i \in 1 .. 1 |-> 0],
      memo                   |-> [i \in 1 .. 30 |-> 0] ]

(* Execution Report Modify Message at zero, then each field in turn at the values it is checked at *)
CheckedExecutionReportModifyMessage ==
    { ZeroExecutionReportModifyMessage }
        \cup { [ZeroExecutionReportModifyMessage EXCEPT !.originatorUserId = one] : one \in Sample(20) }
        \cup { [ZeroExecutionReportModifyMessage EXCEPT !.execIdOrderExecId = one] : one \in CheckedExecIdOrderExecId2 }
        \cup { [ZeroExecutionReportModifyMessage EXCEPT !.clOrdId = one] : one \in Sample(8) }
        \cup { [ZeroExecutionReportModifyMessage EXCEPT !.symbol = one] : one \in Sample(4) }
        \cup { [ZeroExecutionReportModifyMessage EXCEPT !.ordType = one] : one \in Sample(1) }
        \cup { [ZeroExecutionReportModifyMessage EXCEPT !.side = one] : one \in Sample(1) }
        \cup { [ZeroExecutionReportModifyMessage EXCEPT !.origOrderId = one] : one \in CheckedOrigOrderId2 }
        \cup { [ZeroExecutionReportModifyMessage EXCEPT !.origClOrdIdOptional = one] : one \in Sample(8) }
        \cup { [ZeroExecutionReportModifyMessage EXCEPT !.leavesQty = one] : one \in Sample(8) }
        \cup { [ZeroExecutionReportModifyMessage EXCEPT !.cumQty = one] : one \in Sample(8) }
        \cup { [ZeroExecutionReportModifyMessage EXCEPT !.priceOptional = one] : one \in Sample(8) }
        \cup { [ZeroExecutionReportModifyMessage EXCEPT !.meAcceptanceTime = one] : one \in Sample(8) }
        \cup { [ZeroExecutionReportModifyMessage EXCEPT !.timePriority = one] : one \in Sample(8) }
        \cup { [ZeroExecutionReportModifyMessage EXCEPT !.execType = one] : one \in Sample(1) }
        \cup { [ZeroExecutionReportModifyMessage EXCEPT !.orderStatus = one] : one \in Sample(1) }
        \cup { [ZeroExecutionReportModifyMessage EXCEPT !.orderState = one] : one \in Sample(1) }
        \cup { [ZeroExecutionReportModifyMessage EXCEPT !.execRestatementReason = one] : one \in Sample(1) }
        \cup { [ZeroExecutionReportModifyMessage EXCEPT !.orderModificationFlags = one] : one \in Sample(1) }
        \cup { [ZeroExecutionReportModifyMessage EXCEPT !.memo = one] : one \in Sample(30) }

(***************************************************************************)
(* Exec Id order Exec Id: 20 bytes                                         *)
(***************************************************************************)

ExecIdOrderExecId3 ==
    [ systemId                 : Sample(8),
      systemSequenceId         : Sample(4),
      transactTimeUtcTimestamp : Sample(8) ]

EncodeExecIdOrderExecId3(message) ==
    message.systemId
        \o message.systemSequenceId
        \o message.transactTimeUtcTimestamp

DecodeExecIdOrderExecId3(bytes) ==
    LET systemId == ReadBytes(bytes, 8) IN IF ~systemId.ok THEN Fail ELSE
    LET systemSequenceId == ReadBytes(systemId.rest, 4) IN IF ~systemSequenceId.ok THEN Fail ELSE
    LET transactTimeUtcTimestamp == ReadBytes(systemSequenceId.rest, 8) IN IF ~transactTimeUtcTimestamp.ok THEN Fail ELSE
    Ok([ systemId                 |-> systemId.value,
         systemSequenceId         |-> systemSequenceId.value,
         transactTimeUtcTimestamp |-> transactTimeUtcTimestamp.value ], transactTimeUtcTimestamp.rest)

ZeroExecIdOrderExecId3 ==
    [ systemId                 |-> [i \in 1 .. 8 |-> 0],
      systemSequenceId         |-> [i \in 1 .. 4 |-> 0],
      transactTimeUtcTimestamp |-> [i \in 1 .. 8 |-> 0] ]

(* Exec Id order Exec Id at zero, then each field in turn at the values it is checked at *)
CheckedExecIdOrderExecId3 ==
    { ZeroExecIdOrderExecId3 }
        \cup { [ZeroExecIdOrderExecId3 EXCEPT !.systemId = one] : one \in Sample(8) }
        \cup { [ZeroExecIdOrderExecId3 EXCEPT !.systemSequenceId = one] : one \in Sample(4) }
        \cup { [ZeroExecIdOrderExecId3 EXCEPT !.transactTimeUtcTimestamp = one] : one \in Sample(8) }

(***************************************************************************)
(* Orig Order Id: 16 bytes                                                 *)
(***************************************************************************)

OrigOrderId3 ==
    [ originalSystemId          : Sample(8),
      originalCreationTimestamp : Sample(8) ]

EncodeOrigOrderId3(message) ==
    message.originalSystemId
        \o message.originalCreationTimestamp

DecodeOrigOrderId3(bytes) ==
    LET originalSystemId == ReadBytes(bytes, 8) IN IF ~originalSystemId.ok THEN Fail ELSE
    LET originalCreationTimestamp == ReadBytes(originalSystemId.rest, 8) IN IF ~originalCreationTimestamp.ok THEN Fail ELSE
    Ok([ originalSystemId          |-> originalSystemId.value,
         originalCreationTimestamp |-> originalCreationTimestamp.value ], originalCreationTimestamp.rest)

ZeroOrigOrderId3 ==
    [ originalSystemId          |-> [i \in 1 .. 8 |-> 0],
      originalCreationTimestamp |-> [i \in 1 .. 8 |-> 0] ]

(* Orig Order Id at zero, then each field in turn at the values it is checked at *)
CheckedOrigOrderId3 ==
    { ZeroOrigOrderId3 }
        \cup { [ZeroOrigOrderId3 EXCEPT !.originalSystemId = one] : one \in Sample(8) }
        \cup { [ZeroOrigOrderId3 EXCEPT !.originalCreationTimestamp = one] : one \in Sample(8) }

(***************************************************************************)
(* Execution Report Cancel Message: 199 bytes                              *)
(***************************************************************************)

ExecutionReportCancelMessage ==
    [ originatorUserId    : Sample(20),
      execIdOrderExecId   : ExecIdOrderExecId3,
      clOrdId             : Sample(8),
      symbol              : Sample(4),
      ordType             : Sample(1),
      side                : Sample(1),
      origOrderId         : OrigOrderId3,
      origClOrdIdOptional : Sample(8),
      meAcceptanceTime    : Sample(8),
      exchangeCode        : Sample(4),
      cancelReason        : Sample(1),
      crossIdOptional     : Sample(8),
      text                : Sample(100) ]

EncodeExecutionReportCancelMessage(message) ==
    message.originatorUserId
        \o EncodeExecIdOrderExecId3(message.execIdOrderExecId)
        \o message.clOrdId
        \o message.symbol
        \o message.ordType
        \o message.side
        \o EncodeOrigOrderId3(message.origOrderId)
        \o message.origClOrdIdOptional
        \o message.meAcceptanceTime
        \o message.exchangeCode
        \o message.cancelReason
        \o message.crossIdOptional
        \o message.text

DecodeExecutionReportCancelMessage(bytes) ==
    LET originatorUserId == ReadBytes(bytes, 20) IN IF ~originatorUserId.ok THEN Fail ELSE
    LET execIdOrderExecId == DecodeExecIdOrderExecId3(originatorUserId.rest) IN IF ~execIdOrderExecId.ok THEN Fail ELSE
    LET clOrdId == ReadBytes(execIdOrderExecId.rest, 8) IN IF ~clOrdId.ok THEN Fail ELSE
    LET symbol == ReadBytes(clOrdId.rest, 4) IN IF ~symbol.ok THEN Fail ELSE
    LET ordType == ReadBytes(symbol.rest, 1) IN IF ~ordType.ok THEN Fail ELSE
    LET side == ReadBytes(ordType.rest, 1) IN IF ~side.ok THEN Fail ELSE
    LET origOrderId == DecodeOrigOrderId3(side.rest) IN IF ~origOrderId.ok THEN Fail ELSE
    LET origClOrdIdOptional == ReadBytes(origOrderId.rest, 8) IN IF ~origClOrdIdOptional.ok THEN Fail ELSE
    LET meAcceptanceTime == ReadBytes(origClOrdIdOptional.rest, 8) IN IF ~meAcceptanceTime.ok THEN Fail ELSE
    LET exchangeCode == ReadBytes(meAcceptanceTime.rest, 4) IN IF ~exchangeCode.ok THEN Fail ELSE
    LET cancelReason == ReadBytes(exchangeCode.rest, 1) IN IF ~cancelReason.ok THEN Fail ELSE
    LET crossIdOptional == ReadBytes(cancelReason.rest, 8) IN IF ~crossIdOptional.ok THEN Fail ELSE
    LET text == ReadBytes(crossIdOptional.rest, 100) IN IF ~text.ok THEN Fail ELSE
    Ok([ originatorUserId    |-> originatorUserId.value,
         execIdOrderExecId   |-> execIdOrderExecId.value,
         clOrdId             |-> clOrdId.value,
         symbol              |-> symbol.value,
         ordType             |-> ordType.value,
         side                |-> side.value,
         origOrderId         |-> origOrderId.value,
         origClOrdIdOptional |-> origClOrdIdOptional.value,
         meAcceptanceTime    |-> meAcceptanceTime.value,
         exchangeCode        |-> exchangeCode.value,
         cancelReason        |-> cancelReason.value,
         crossIdOptional     |-> crossIdOptional.value,
         text                |-> text.value ], text.rest)

ZeroExecutionReportCancelMessage ==
    [ originatorUserId    |-> [i \in 1 .. 20 |-> 0],
      execIdOrderExecId   |-> ZeroExecIdOrderExecId3,
      clOrdId             |-> [i \in 1 .. 8 |-> 0],
      symbol              |-> [i \in 1 .. 4 |-> 0],
      ordType             |-> [i \in 1 .. 1 |-> 0],
      side                |-> [i \in 1 .. 1 |-> 0],
      origOrderId         |-> ZeroOrigOrderId3,
      origClOrdIdOptional |-> [i \in 1 .. 8 |-> 0],
      meAcceptanceTime    |-> [i \in 1 .. 8 |-> 0],
      exchangeCode        |-> [i \in 1 .. 4 |-> 0],
      cancelReason        |-> [i \in 1 .. 1 |-> 0],
      crossIdOptional     |-> [i \in 1 .. 8 |-> 0],
      text                |-> [i \in 1 .. 100 |-> 0] ]

(* Execution Report Cancel Message at zero, then each field in turn at the values it is checked at *)
CheckedExecutionReportCancelMessage ==
    { ZeroExecutionReportCancelMessage }
        \cup { [ZeroExecutionReportCancelMessage EXCEPT !.originatorUserId = one] : one \in Sample(20) }
        \cup { [ZeroExecutionReportCancelMessage EXCEPT !.execIdOrderExecId = one] : one \in CheckedExecIdOrderExecId3 }
        \cup { [ZeroExecutionReportCancelMessage EXCEPT !.clOrdId = one] : one \in Sample(8) }
        \cup { [ZeroExecutionReportCancelMessage EXCEPT !.symbol = one] : one \in Sample(4) }
        \cup { [ZeroExecutionReportCancelMessage EXCEPT !.ordType = one] : one \in Sample(1) }
        \cup { [ZeroExecutionReportCancelMessage EXCEPT !.side = one] : one \in Sample(1) }
        \cup { [ZeroExecutionReportCancelMessage EXCEPT !.origOrderId = one] : one \in CheckedOrigOrderId3 }
        \cup { [ZeroExecutionReportCancelMessage EXCEPT !.origClOrdIdOptional = one] : one \in Sample(8) }
        \cup { [ZeroExecutionReportCancelMessage EXCEPT !.meAcceptanceTime = one] : one \in Sample(8) }
        \cup { [ZeroExecutionReportCancelMessage EXCEPT !.exchangeCode = one] : one \in Sample(4) }
        \cup { [ZeroExecutionReportCancelMessage EXCEPT !.cancelReason = one] : one \in Sample(1) }
        \cup { [ZeroExecutionReportCancelMessage EXCEPT !.crossIdOptional = one] : one \in Sample(8) }
        \cup { [ZeroExecutionReportCancelMessage EXCEPT !.text = one] : one \in Sample(100) }

(***************************************************************************)
(* Exec Id order Exec Id: 20 bytes                                         *)
(***************************************************************************)

ExecIdOrderExecId4 ==
    [ systemId                 : Sample(8),
      systemSequenceId         : Sample(4),
      transactTimeUtcTimestamp : Sample(8) ]

EncodeExecIdOrderExecId4(message) ==
    message.systemId
        \o message.systemSequenceId
        \o message.transactTimeUtcTimestamp

DecodeExecIdOrderExecId4(bytes) ==
    LET systemId == ReadBytes(bytes, 8) IN IF ~systemId.ok THEN Fail ELSE
    LET systemSequenceId == ReadBytes(systemId.rest, 4) IN IF ~systemSequenceId.ok THEN Fail ELSE
    LET transactTimeUtcTimestamp == ReadBytes(systemSequenceId.rest, 8) IN IF ~transactTimeUtcTimestamp.ok THEN Fail ELSE
    Ok([ systemId                 |-> systemId.value,
         systemSequenceId         |-> systemSequenceId.value,
         transactTimeUtcTimestamp |-> transactTimeUtcTimestamp.value ], transactTimeUtcTimestamp.rest)

ZeroExecIdOrderExecId4 ==
    [ systemId                 |-> [i \in 1 .. 8 |-> 0],
      systemSequenceId         |-> [i \in 1 .. 4 |-> 0],
      transactTimeUtcTimestamp |-> [i \in 1 .. 8 |-> 0] ]

(* Exec Id order Exec Id at zero, then each field in turn at the values it is checked at *)
CheckedExecIdOrderExecId4 ==
    { ZeroExecIdOrderExecId4 }
        \cup { [ZeroExecIdOrderExecId4 EXCEPT !.systemId = one] : one \in Sample(8) }
        \cup { [ZeroExecIdOrderExecId4 EXCEPT !.systemSequenceId = one] : one \in Sample(4) }
        \cup { [ZeroExecIdOrderExecId4 EXCEPT !.transactTimeUtcTimestamp = one] : one \in Sample(8) }

(***************************************************************************)
(* Orig Order Id: 16 bytes                                                 *)
(***************************************************************************)

OrigOrderId4 ==
    [ originalSystemId          : Sample(8),
      originalCreationTimestamp : Sample(8) ]

EncodeOrigOrderId4(message) ==
    message.originalSystemId
        \o message.originalCreationTimestamp

DecodeOrigOrderId4(bytes) ==
    LET originalSystemId == ReadBytes(bytes, 8) IN IF ~originalSystemId.ok THEN Fail ELSE
    LET originalCreationTimestamp == ReadBytes(originalSystemId.rest, 8) IN IF ~originalCreationTimestamp.ok THEN Fail ELSE
    Ok([ originalSystemId          |-> originalSystemId.value,
         originalCreationTimestamp |-> originalCreationTimestamp.value ], originalCreationTimestamp.rest)

ZeroOrigOrderId4 ==
    [ originalSystemId          |-> [i \in 1 .. 8 |-> 0],
      originalCreationTimestamp |-> [i \in 1 .. 8 |-> 0] ]

(* Orig Order Id at zero, then each field in turn at the values it is checked at *)
CheckedOrigOrderId4 ==
    { ZeroOrigOrderId4 }
        \cup { [ZeroOrigOrderId4 EXCEPT !.originalSystemId = one] : one \in Sample(8) }
        \cup { [ZeroOrigOrderId4 EXCEPT !.originalCreationTimestamp = one] : one \in Sample(8) }

(***************************************************************************)
(* Execution Report Reject Message: 215 bytes                              *)
(***************************************************************************)

ExecutionReportRejectMessage ==
    [ originatorUserId    : Sample(20),
      execIdOrderExecId   : ExecIdOrderExecId4,
      clOrdId             : Sample(8),
      symbol              : Sample(4),
      ordTypeOptional     : Sample(1),
      side                : Sample(1),
      origOrderId         : OrigOrderId4,
      origClOrdIdOptional : Sample(8),
      orderStatus         : Sample(1),
      rejectResponseTo    : Sample(1),
      rejectReason        : Sample(1),
      exchangeCode        : Sample(4),
      memo                : Sample(30),
      text                : Sample(100) ]

EncodeExecutionReportRejectMessage(message) ==
    message.originatorUserId
        \o EncodeExecIdOrderExecId4(message.execIdOrderExecId)
        \o message.clOrdId
        \o message.symbol
        \o message.ordTypeOptional
        \o message.side
        \o EncodeOrigOrderId4(message.origOrderId)
        \o message.origClOrdIdOptional
        \o message.orderStatus
        \o message.rejectResponseTo
        \o message.rejectReason
        \o message.exchangeCode
        \o message.memo
        \o message.text

DecodeExecutionReportRejectMessage(bytes) ==
    LET originatorUserId == ReadBytes(bytes, 20) IN IF ~originatorUserId.ok THEN Fail ELSE
    LET execIdOrderExecId == DecodeExecIdOrderExecId4(originatorUserId.rest) IN IF ~execIdOrderExecId.ok THEN Fail ELSE
    LET clOrdId == ReadBytes(execIdOrderExecId.rest, 8) IN IF ~clOrdId.ok THEN Fail ELSE
    LET symbol == ReadBytes(clOrdId.rest, 4) IN IF ~symbol.ok THEN Fail ELSE
    LET ordTypeOptional == ReadBytes(symbol.rest, 1) IN IF ~ordTypeOptional.ok THEN Fail ELSE
    LET side == ReadBytes(ordTypeOptional.rest, 1) IN IF ~side.ok THEN Fail ELSE
    LET origOrderId == DecodeOrigOrderId4(side.rest) IN IF ~origOrderId.ok THEN Fail ELSE
    LET origClOrdIdOptional == ReadBytes(origOrderId.rest, 8) IN IF ~origClOrdIdOptional.ok THEN Fail ELSE
    LET orderStatus == ReadBytes(origClOrdIdOptional.rest, 1) IN IF ~orderStatus.ok THEN Fail ELSE
    LET rejectResponseTo == ReadBytes(orderStatus.rest, 1) IN IF ~rejectResponseTo.ok THEN Fail ELSE
    LET rejectReason == ReadBytes(rejectResponseTo.rest, 1) IN IF ~rejectReason.ok THEN Fail ELSE
    LET exchangeCode == ReadBytes(rejectReason.rest, 4) IN IF ~exchangeCode.ok THEN Fail ELSE
    LET memo == ReadBytes(exchangeCode.rest, 30) IN IF ~memo.ok THEN Fail ELSE
    LET text == ReadBytes(memo.rest, 100) IN IF ~text.ok THEN Fail ELSE
    Ok([ originatorUserId    |-> originatorUserId.value,
         execIdOrderExecId   |-> execIdOrderExecId.value,
         clOrdId             |-> clOrdId.value,
         symbol              |-> symbol.value,
         ordTypeOptional     |-> ordTypeOptional.value,
         side                |-> side.value,
         origOrderId         |-> origOrderId.value,
         origClOrdIdOptional |-> origClOrdIdOptional.value,
         orderStatus         |-> orderStatus.value,
         rejectResponseTo    |-> rejectResponseTo.value,
         rejectReason        |-> rejectReason.value,
         exchangeCode        |-> exchangeCode.value,
         memo                |-> memo.value,
         text                |-> text.value ], text.rest)

ZeroExecutionReportRejectMessage ==
    [ originatorUserId    |-> [i \in 1 .. 20 |-> 0],
      execIdOrderExecId   |-> ZeroExecIdOrderExecId4,
      clOrdId             |-> [i \in 1 .. 8 |-> 0],
      symbol              |-> [i \in 1 .. 4 |-> 0],
      ordTypeOptional     |-> [i \in 1 .. 1 |-> 0],
      side                |-> [i \in 1 .. 1 |-> 0],
      origOrderId         |-> ZeroOrigOrderId4,
      origClOrdIdOptional |-> [i \in 1 .. 8 |-> 0],
      orderStatus         |-> [i \in 1 .. 1 |-> 0],
      rejectResponseTo    |-> [i \in 1 .. 1 |-> 0],
      rejectReason        |-> [i \in 1 .. 1 |-> 0],
      exchangeCode        |-> [i \in 1 .. 4 |-> 0],
      memo                |-> [i \in 1 .. 30 |-> 0],
      text                |-> [i \in 1 .. 100 |-> 0] ]

(* Execution Report Reject Message at zero, then each field in turn at the values it is checked at *)
CheckedExecutionReportRejectMessage ==
    { ZeroExecutionReportRejectMessage }
        \cup { [ZeroExecutionReportRejectMessage EXCEPT !.originatorUserId = one] : one \in Sample(20) }
        \cup { [ZeroExecutionReportRejectMessage EXCEPT !.execIdOrderExecId = one] : one \in CheckedExecIdOrderExecId4 }
        \cup { [ZeroExecutionReportRejectMessage EXCEPT !.clOrdId = one] : one \in Sample(8) }
        \cup { [ZeroExecutionReportRejectMessage EXCEPT !.symbol = one] : one \in Sample(4) }
        \cup { [ZeroExecutionReportRejectMessage EXCEPT !.ordTypeOptional = one] : one \in Sample(1) }
        \cup { [ZeroExecutionReportRejectMessage EXCEPT !.side = one] : one \in Sample(1) }
        \cup { [ZeroExecutionReportRejectMessage EXCEPT !.origOrderId = one] : one \in CheckedOrigOrderId4 }
        \cup { [ZeroExecutionReportRejectMessage EXCEPT !.origClOrdIdOptional = one] : one \in Sample(8) }
        \cup { [ZeroExecutionReportRejectMessage EXCEPT !.orderStatus = one] : one \in Sample(1) }
        \cup { [ZeroExecutionReportRejectMessage EXCEPT !.rejectResponseTo = one] : one \in Sample(1) }
        \cup { [ZeroExecutionReportRejectMessage EXCEPT !.rejectReason = one] : one \in Sample(1) }
        \cup { [ZeroExecutionReportRejectMessage EXCEPT !.exchangeCode = one] : one \in Sample(4) }
        \cup { [ZeroExecutionReportRejectMessage EXCEPT !.memo = one] : one \in Sample(30) }
        \cup { [ZeroExecutionReportRejectMessage EXCEPT !.text = one] : one \in Sample(100) }

(***************************************************************************)
(* Exec Id order Exec Id: 20 bytes                                         *)
(***************************************************************************)

ExecIdOrderExecId5 ==
    [ systemId                 : Sample(8),
      systemSequenceId         : Sample(4),
      transactTimeUtcTimestamp : Sample(8) ]

EncodeExecIdOrderExecId5(message) ==
    message.systemId
        \o message.systemSequenceId
        \o message.transactTimeUtcTimestamp

DecodeExecIdOrderExecId5(bytes) ==
    LET systemId == ReadBytes(bytes, 8) IN IF ~systemId.ok THEN Fail ELSE
    LET systemSequenceId == ReadBytes(systemId.rest, 4) IN IF ~systemSequenceId.ok THEN Fail ELSE
    LET transactTimeUtcTimestamp == ReadBytes(systemSequenceId.rest, 8) IN IF ~transactTimeUtcTimestamp.ok THEN Fail ELSE
    Ok([ systemId                 |-> systemId.value,
         systemSequenceId         |-> systemSequenceId.value,
         transactTimeUtcTimestamp |-> transactTimeUtcTimestamp.value ], transactTimeUtcTimestamp.rest)

ZeroExecIdOrderExecId5 ==
    [ systemId                 |-> [i \in 1 .. 8 |-> 0],
      systemSequenceId         |-> [i \in 1 .. 4 |-> 0],
      transactTimeUtcTimestamp |-> [i \in 1 .. 8 |-> 0] ]

(* Exec Id order Exec Id at zero, then each field in turn at the values it is checked at *)
CheckedExecIdOrderExecId5 ==
    { ZeroExecIdOrderExecId5 }
        \cup { [ZeroExecIdOrderExecId5 EXCEPT !.systemId = one] : one \in Sample(8) }
        \cup { [ZeroExecIdOrderExecId5 EXCEPT !.systemSequenceId = one] : one \in Sample(4) }
        \cup { [ZeroExecIdOrderExecId5 EXCEPT !.transactTimeUtcTimestamp = one] : one \in Sample(8) }

(***************************************************************************)
(* Orig Order Id: 16 bytes                                                 *)
(***************************************************************************)

OrigOrderId5 ==
    [ originalSystemId          : Sample(8),
      originalCreationTimestamp : Sample(8) ]

EncodeOrigOrderId5(message) ==
    message.originalSystemId
        \o message.originalCreationTimestamp

DecodeOrigOrderId5(bytes) ==
    LET originalSystemId == ReadBytes(bytes, 8) IN IF ~originalSystemId.ok THEN Fail ELSE
    LET originalCreationTimestamp == ReadBytes(originalSystemId.rest, 8) IN IF ~originalCreationTimestamp.ok THEN Fail ELSE
    Ok([ originalSystemId          |-> originalSystemId.value,
         originalCreationTimestamp |-> originalCreationTimestamp.value ], originalCreationTimestamp.rest)

ZeroOrigOrderId5 ==
    [ originalSystemId          |-> [i \in 1 .. 8 |-> 0],
      originalCreationTimestamp |-> [i \in 1 .. 8 |-> 0] ]

(* Orig Order Id at zero, then each field in turn at the values it is checked at *)
CheckedOrigOrderId5 ==
    { ZeroOrigOrderId5 }
        \cup { [ZeroOrigOrderId5 EXCEPT !.originalSystemId = one] : one \in Sample(8) }
        \cup { [ZeroOrigOrderId5 EXCEPT !.originalCreationTimestamp = one] : one \in Sample(8) }

(***************************************************************************)
(* Execution Report Snapshot Message: 380 bytes                            *)
(***************************************************************************)

ExecutionReportSnapshotMessage ==
    [ originatorUserId               : Sample(20),
      execIdOrderExecId              : ExecIdOrderExecId5,
      clOrdId                        : Sample(8),
      symbol                         : Sample(4),
      ordType                        : Sample(1),
      side                           : Sample(1),
      origOrderId                    : OrigOrderId5,
      maxShow                        : Sample(8),
      leavesQty                      : Sample(8),
      cumQty                         : Sample(8),
      priceOptional                  : Sample(8),
      stopPx                         : Sample(8),
      expireDate                     : Sample(2),
      timePriority                   : Sample(8),
      timeInForce                    : Sample(1),
      orderStatus                    : Sample(1),
      orderState                     : Sample(1),
      giveUpClearingFirm             : Sample(4),
      clearingFirmOptional           : Sample(4),
      directElectronicAccess         : Sample(1),
      tradingCapacity                : Sample(1),
      liquidityProvision             : Sample(1),
      commodityDerivIndicator        : Sample(1),
      investmentDecision             : Sample(8),
      executionDecision              : Sample(8),
      clientIdCode                   : Sample(8),
      mifidId                        : Sample(8),
      selfMatchPreventionId          : Sample(8),
      selfMatchPreventionInstruction : Sample(1),
      manualOrderIndicator           : Sample(1),
      execInst                       : Sample(1),
      custOrderHandlingInst          : Sample(1),
      positionEffect                 : Sample(1),
      allocHandlInst                 : Sample(1),
      clearingAccountOptional        : Sample(14),
      customerAccountRefId           : Sample(12),
      memo                           : Sample(30),
      allocationAccount              : Sample(20),
      onBehalfOfCompId               : Sample(41),
      onBehalfOfSubIdOptional        : Sample(41),
      onBehalfOfLocationIdOptional   : Sample(41) ]

EncodeExecutionReportSnapshotMessage(message) ==
    message.originatorUserId
        \o EncodeExecIdOrderExecId5(message.execIdOrderExecId)
        \o message.clOrdId
        \o message.symbol
        \o message.ordType
        \o message.side
        \o EncodeOrigOrderId5(message.origOrderId)
        \o message.maxShow
        \o message.leavesQty
        \o message.cumQty
        \o message.priceOptional
        \o message.stopPx
        \o message.expireDate
        \o message.timePriority
        \o message.timeInForce
        \o message.orderStatus
        \o message.orderState
        \o message.giveUpClearingFirm
        \o message.clearingFirmOptional
        \o message.directElectronicAccess
        \o message.tradingCapacity
        \o message.liquidityProvision
        \o message.commodityDerivIndicator
        \o message.investmentDecision
        \o message.executionDecision
        \o message.clientIdCode
        \o message.mifidId
        \o message.selfMatchPreventionId
        \o message.selfMatchPreventionInstruction
        \o message.manualOrderIndicator
        \o message.execInst
        \o message.custOrderHandlingInst
        \o message.positionEffect
        \o message.allocHandlInst
        \o message.clearingAccountOptional
        \o message.customerAccountRefId
        \o message.memo
        \o message.allocationAccount
        \o message.onBehalfOfCompId
        \o message.onBehalfOfSubIdOptional
        \o message.onBehalfOfLocationIdOptional

DecodeExecutionReportSnapshotMessage(bytes) ==
    LET originatorUserId == ReadBytes(bytes, 20) IN IF ~originatorUserId.ok THEN Fail ELSE
    LET execIdOrderExecId == DecodeExecIdOrderExecId5(originatorUserId.rest) IN IF ~execIdOrderExecId.ok THEN Fail ELSE
    LET clOrdId == ReadBytes(execIdOrderExecId.rest, 8) IN IF ~clOrdId.ok THEN Fail ELSE
    LET symbol == ReadBytes(clOrdId.rest, 4) IN IF ~symbol.ok THEN Fail ELSE
    LET ordType == ReadBytes(symbol.rest, 1) IN IF ~ordType.ok THEN Fail ELSE
    LET side == ReadBytes(ordType.rest, 1) IN IF ~side.ok THEN Fail ELSE
    LET origOrderId == DecodeOrigOrderId5(side.rest) IN IF ~origOrderId.ok THEN Fail ELSE
    LET maxShow == ReadBytes(origOrderId.rest, 8) IN IF ~maxShow.ok THEN Fail ELSE
    LET leavesQty == ReadBytes(maxShow.rest, 8) IN IF ~leavesQty.ok THEN Fail ELSE
    LET cumQty == ReadBytes(leavesQty.rest, 8) IN IF ~cumQty.ok THEN Fail ELSE
    LET priceOptional == ReadBytes(cumQty.rest, 8) IN IF ~priceOptional.ok THEN Fail ELSE
    LET stopPx == ReadBytes(priceOptional.rest, 8) IN IF ~stopPx.ok THEN Fail ELSE
    LET expireDate == ReadBytes(stopPx.rest, 2) IN IF ~expireDate.ok THEN Fail ELSE
    LET timePriority == ReadBytes(expireDate.rest, 8) IN IF ~timePriority.ok THEN Fail ELSE
    LET timeInForce == ReadBytes(timePriority.rest, 1) IN IF ~timeInForce.ok THEN Fail ELSE
    LET orderStatus == ReadBytes(timeInForce.rest, 1) IN IF ~orderStatus.ok THEN Fail ELSE
    LET orderState == ReadBytes(orderStatus.rest, 1) IN IF ~orderState.ok THEN Fail ELSE
    LET giveUpClearingFirm == ReadBytes(orderState.rest, 4) IN IF ~giveUpClearingFirm.ok THEN Fail ELSE
    LET clearingFirmOptional == ReadBytes(giveUpClearingFirm.rest, 4) IN IF ~clearingFirmOptional.ok THEN Fail ELSE
    LET directElectronicAccess == ReadBytes(clearingFirmOptional.rest, 1) IN IF ~directElectronicAccess.ok THEN Fail ELSE
    LET tradingCapacity == ReadBytes(directElectronicAccess.rest, 1) IN IF ~tradingCapacity.ok THEN Fail ELSE
    LET liquidityProvision == ReadBytes(tradingCapacity.rest, 1) IN IF ~liquidityProvision.ok THEN Fail ELSE
    LET commodityDerivIndicator == ReadBytes(liquidityProvision.rest, 1) IN IF ~commodityDerivIndicator.ok THEN Fail ELSE
    LET investmentDecision == ReadBytes(commodityDerivIndicator.rest, 8) IN IF ~investmentDecision.ok THEN Fail ELSE
    LET executionDecision == ReadBytes(investmentDecision.rest, 8) IN IF ~executionDecision.ok THEN Fail ELSE
    LET clientIdCode == ReadBytes(executionDecision.rest, 8) IN IF ~clientIdCode.ok THEN Fail ELSE
    LET mifidId == ReadBytes(clientIdCode.rest, 8) IN IF ~mifidId.ok THEN Fail ELSE
    LET selfMatchPreventionId == ReadBytes(mifidId.rest, 8) IN IF ~selfMatchPreventionId.ok THEN Fail ELSE
    LET selfMatchPreventionInstruction == ReadBytes(selfMatchPreventionId.rest, 1) IN IF ~selfMatchPreventionInstruction.ok THEN Fail ELSE
    LET manualOrderIndicator == ReadBytes(selfMatchPreventionInstruction.rest, 1) IN IF ~manualOrderIndicator.ok THEN Fail ELSE
    LET execInst == ReadBytes(manualOrderIndicator.rest, 1) IN IF ~execInst.ok THEN Fail ELSE
    LET custOrderHandlingInst == ReadBytes(execInst.rest, 1) IN IF ~custOrderHandlingInst.ok THEN Fail ELSE
    LET positionEffect == ReadBytes(custOrderHandlingInst.rest, 1) IN IF ~positionEffect.ok THEN Fail ELSE
    LET allocHandlInst == ReadBytes(positionEffect.rest, 1) IN IF ~allocHandlInst.ok THEN Fail ELSE
    LET clearingAccountOptional == ReadBytes(allocHandlInst.rest, 14) IN IF ~clearingAccountOptional.ok THEN Fail ELSE
    LET customerAccountRefId == ReadBytes(clearingAccountOptional.rest, 12) IN IF ~customerAccountRefId.ok THEN Fail ELSE
    LET memo == ReadBytes(customerAccountRefId.rest, 30) IN IF ~memo.ok THEN Fail ELSE
    LET allocationAccount == ReadBytes(memo.rest, 20) IN IF ~allocationAccount.ok THEN Fail ELSE
    LET onBehalfOfCompId == ReadBytes(allocationAccount.rest, 41) IN IF ~onBehalfOfCompId.ok THEN Fail ELSE
    LET onBehalfOfSubIdOptional == ReadBytes(onBehalfOfCompId.rest, 41) IN IF ~onBehalfOfSubIdOptional.ok THEN Fail ELSE
    LET onBehalfOfLocationIdOptional == ReadBytes(onBehalfOfSubIdOptional.rest, 41) IN IF ~onBehalfOfLocationIdOptional.ok THEN Fail ELSE
    Ok([ originatorUserId               |-> originatorUserId.value,
         execIdOrderExecId              |-> execIdOrderExecId.value,
         clOrdId                        |-> clOrdId.value,
         symbol                         |-> symbol.value,
         ordType                        |-> ordType.value,
         side                           |-> side.value,
         origOrderId                    |-> origOrderId.value,
         maxShow                        |-> maxShow.value,
         leavesQty                      |-> leavesQty.value,
         cumQty                         |-> cumQty.value,
         priceOptional                  |-> priceOptional.value,
         stopPx                         |-> stopPx.value,
         expireDate                     |-> expireDate.value,
         timePriority                   |-> timePriority.value,
         timeInForce                    |-> timeInForce.value,
         orderStatus                    |-> orderStatus.value,
         orderState                     |-> orderState.value,
         giveUpClearingFirm             |-> giveUpClearingFirm.value,
         clearingFirmOptional           |-> clearingFirmOptional.value,
         directElectronicAccess         |-> directElectronicAccess.value,
         tradingCapacity                |-> tradingCapacity.value,
         liquidityProvision             |-> liquidityProvision.value,
         commodityDerivIndicator        |-> commodityDerivIndicator.value,
         investmentDecision             |-> investmentDecision.value,
         executionDecision              |-> executionDecision.value,
         clientIdCode                   |-> clientIdCode.value,
         mifidId                        |-> mifidId.value,
         selfMatchPreventionId          |-> selfMatchPreventionId.value,
         selfMatchPreventionInstruction |-> selfMatchPreventionInstruction.value,
         manualOrderIndicator           |-> manualOrderIndicator.value,
         execInst                       |-> execInst.value,
         custOrderHandlingInst          |-> custOrderHandlingInst.value,
         positionEffect                 |-> positionEffect.value,
         allocHandlInst                 |-> allocHandlInst.value,
         clearingAccountOptional        |-> clearingAccountOptional.value,
         customerAccountRefId           |-> customerAccountRefId.value,
         memo                           |-> memo.value,
         allocationAccount              |-> allocationAccount.value,
         onBehalfOfCompId               |-> onBehalfOfCompId.value,
         onBehalfOfSubIdOptional        |-> onBehalfOfSubIdOptional.value,
         onBehalfOfLocationIdOptional   |-> onBehalfOfLocationIdOptional.value ], onBehalfOfLocationIdOptional.rest)

ZeroExecutionReportSnapshotMessage ==
    [ originatorUserId               |-> [i \in 1 .. 20 |-> 0],
      execIdOrderExecId              |-> ZeroExecIdOrderExecId5,
      clOrdId                        |-> [i \in 1 .. 8 |-> 0],
      symbol                         |-> [i \in 1 .. 4 |-> 0],
      ordType                        |-> [i \in 1 .. 1 |-> 0],
      side                           |-> [i \in 1 .. 1 |-> 0],
      origOrderId                    |-> ZeroOrigOrderId5,
      maxShow                        |-> [i \in 1 .. 8 |-> 0],
      leavesQty                      |-> [i \in 1 .. 8 |-> 0],
      cumQty                         |-> [i \in 1 .. 8 |-> 0],
      priceOptional                  |-> [i \in 1 .. 8 |-> 0],
      stopPx                         |-> [i \in 1 .. 8 |-> 0],
      expireDate                     |-> [i \in 1 .. 2 |-> 0],
      timePriority                   |-> [i \in 1 .. 8 |-> 0],
      timeInForce                    |-> [i \in 1 .. 1 |-> 0],
      orderStatus                    |-> [i \in 1 .. 1 |-> 0],
      orderState                     |-> [i \in 1 .. 1 |-> 0],
      giveUpClearingFirm             |-> [i \in 1 .. 4 |-> 0],
      clearingFirmOptional           |-> [i \in 1 .. 4 |-> 0],
      directElectronicAccess         |-> [i \in 1 .. 1 |-> 0],
      tradingCapacity                |-> [i \in 1 .. 1 |-> 0],
      liquidityProvision             |-> [i \in 1 .. 1 |-> 0],
      commodityDerivIndicator        |-> [i \in 1 .. 1 |-> 0],
      investmentDecision             |-> [i \in 1 .. 8 |-> 0],
      executionDecision              |-> [i \in 1 .. 8 |-> 0],
      clientIdCode                   |-> [i \in 1 .. 8 |-> 0],
      mifidId                        |-> [i \in 1 .. 8 |-> 0],
      selfMatchPreventionId          |-> [i \in 1 .. 8 |-> 0],
      selfMatchPreventionInstruction |-> [i \in 1 .. 1 |-> 0],
      manualOrderIndicator           |-> [i \in 1 .. 1 |-> 0],
      execInst                       |-> [i \in 1 .. 1 |-> 0],
      custOrderHandlingInst          |-> [i \in 1 .. 1 |-> 0],
      positionEffect                 |-> [i \in 1 .. 1 |-> 0],
      allocHandlInst                 |-> [i \in 1 .. 1 |-> 0],
      clearingAccountOptional        |-> [i \in 1 .. 14 |-> 0],
      customerAccountRefId           |-> [i \in 1 .. 12 |-> 0],
      memo                           |-> [i \in 1 .. 30 |-> 0],
      allocationAccount              |-> [i \in 1 .. 20 |-> 0],
      onBehalfOfCompId               |-> [i \in 1 .. 41 |-> 0],
      onBehalfOfSubIdOptional        |-> [i \in 1 .. 41 |-> 0],
      onBehalfOfLocationIdOptional   |-> [i \in 1 .. 41 |-> 0] ]

(* Execution Report Snapshot Message at zero, then each field in turn at the values it is checked at *)
CheckedExecutionReportSnapshotMessage ==
    { ZeroExecutionReportSnapshotMessage }
        \cup { [ZeroExecutionReportSnapshotMessage EXCEPT !.originatorUserId = one] : one \in Sample(20) }
        \cup { [ZeroExecutionReportSnapshotMessage EXCEPT !.execIdOrderExecId = one] : one \in CheckedExecIdOrderExecId5 }
        \cup { [ZeroExecutionReportSnapshotMessage EXCEPT !.clOrdId = one] : one \in Sample(8) }
        \cup { [ZeroExecutionReportSnapshotMessage EXCEPT !.symbol = one] : one \in Sample(4) }
        \cup { [ZeroExecutionReportSnapshotMessage EXCEPT !.ordType = one] : one \in Sample(1) }
        \cup { [ZeroExecutionReportSnapshotMessage EXCEPT !.side = one] : one \in Sample(1) }
        \cup { [ZeroExecutionReportSnapshotMessage EXCEPT !.origOrderId = one] : one \in CheckedOrigOrderId5 }
        \cup { [ZeroExecutionReportSnapshotMessage EXCEPT !.maxShow = one] : one \in Sample(8) }
        \cup { [ZeroExecutionReportSnapshotMessage EXCEPT !.leavesQty = one] : one \in Sample(8) }
        \cup { [ZeroExecutionReportSnapshotMessage EXCEPT !.cumQty = one] : one \in Sample(8) }
        \cup { [ZeroExecutionReportSnapshotMessage EXCEPT !.priceOptional = one] : one \in Sample(8) }
        \cup { [ZeroExecutionReportSnapshotMessage EXCEPT !.stopPx = one] : one \in Sample(8) }
        \cup { [ZeroExecutionReportSnapshotMessage EXCEPT !.expireDate = one] : one \in Sample(2) }
        \cup { [ZeroExecutionReportSnapshotMessage EXCEPT !.timePriority = one] : one \in Sample(8) }
        \cup { [ZeroExecutionReportSnapshotMessage EXCEPT !.timeInForce = one] : one \in Sample(1) }
        \cup { [ZeroExecutionReportSnapshotMessage EXCEPT !.orderStatus = one] : one \in Sample(1) }
        \cup { [ZeroExecutionReportSnapshotMessage EXCEPT !.orderState = one] : one \in Sample(1) }
        \cup { [ZeroExecutionReportSnapshotMessage EXCEPT !.giveUpClearingFirm = one] : one \in Sample(4) }
        \cup { [ZeroExecutionReportSnapshotMessage EXCEPT !.clearingFirmOptional = one] : one \in Sample(4) }
        \cup { [ZeroExecutionReportSnapshotMessage EXCEPT !.directElectronicAccess = one] : one \in Sample(1) }
        \cup { [ZeroExecutionReportSnapshotMessage EXCEPT !.tradingCapacity = one] : one \in Sample(1) }
        \cup { [ZeroExecutionReportSnapshotMessage EXCEPT !.liquidityProvision = one] : one \in Sample(1) }
        \cup { [ZeroExecutionReportSnapshotMessage EXCEPT !.commodityDerivIndicator = one] : one \in Sample(1) }
        \cup { [ZeroExecutionReportSnapshotMessage EXCEPT !.investmentDecision = one] : one \in Sample(8) }
        \cup { [ZeroExecutionReportSnapshotMessage EXCEPT !.executionDecision = one] : one \in Sample(8) }
        \cup { [ZeroExecutionReportSnapshotMessage EXCEPT !.clientIdCode = one] : one \in Sample(8) }
        \cup { [ZeroExecutionReportSnapshotMessage EXCEPT !.mifidId = one] : one \in Sample(8) }
        \cup { [ZeroExecutionReportSnapshotMessage EXCEPT !.selfMatchPreventionId = one] : one \in Sample(8) }
        \cup { [ZeroExecutionReportSnapshotMessage EXCEPT !.selfMatchPreventionInstruction = one] : one \in Sample(1) }
        \cup { [ZeroExecutionReportSnapshotMessage EXCEPT !.manualOrderIndicator = one] : one \in Sample(1) }
        \cup { [ZeroExecutionReportSnapshotMessage EXCEPT !.execInst = one] : one \in Sample(1) }
        \cup { [ZeroExecutionReportSnapshotMessage EXCEPT !.custOrderHandlingInst = one] : one \in Sample(1) }
        \cup { [ZeroExecutionReportSnapshotMessage EXCEPT !.positionEffect = one] : one \in Sample(1) }
        \cup { [ZeroExecutionReportSnapshotMessage EXCEPT !.allocHandlInst = one] : one \in Sample(1) }
        \cup { [ZeroExecutionReportSnapshotMessage EXCEPT !.clearingAccountOptional = one] : one \in Sample(14) }
        \cup { [ZeroExecutionReportSnapshotMessage EXCEPT !.customerAccountRefId = one] : one \in Sample(12) }
        \cup { [ZeroExecutionReportSnapshotMessage EXCEPT !.memo = one] : one \in Sample(30) }
        \cup { [ZeroExecutionReportSnapshotMessage EXCEPT !.allocationAccount = one] : one \in Sample(20) }
        \cup { [ZeroExecutionReportSnapshotMessage EXCEPT !.onBehalfOfCompId = one] : one \in Sample(41) }
        \cup { [ZeroExecutionReportSnapshotMessage EXCEPT !.onBehalfOfSubIdOptional = one] : one \in Sample(41) }
        \cup { [ZeroExecutionReportSnapshotMessage EXCEPT !.onBehalfOfLocationIdOptional = one] : one \in Sample(41) }

(***************************************************************************)
(* Orig Order Id: 16 bytes                                                 *)
(***************************************************************************)

OrigOrderId6 ==
    [ originalSystemId          : Sample(8),
      originalCreationTimestamp : Sample(8) ]

EncodeOrigOrderId6(message) ==
    message.originalSystemId
        \o message.originalCreationTimestamp

DecodeOrigOrderId6(bytes) ==
    LET originalSystemId == ReadBytes(bytes, 8) IN IF ~originalSystemId.ok THEN Fail ELSE
    LET originalCreationTimestamp == ReadBytes(originalSystemId.rest, 8) IN IF ~originalCreationTimestamp.ok THEN Fail ELSE
    Ok([ originalSystemId          |-> originalSystemId.value,
         originalCreationTimestamp |-> originalCreationTimestamp.value ], originalCreationTimestamp.rest)

ZeroOrigOrderId6 ==
    [ originalSystemId          |-> [i \in 1 .. 8 |-> 0],
      originalCreationTimestamp |-> [i \in 1 .. 8 |-> 0] ]

(* Orig Order Id at zero, then each field in turn at the values it is checked at *)
CheckedOrigOrderId6 ==
    { ZeroOrigOrderId6 }
        \cup { [ZeroOrigOrderId6 EXCEPT !.originalSystemId = one] : one \in Sample(8) }
        \cup { [ZeroOrigOrderId6 EXCEPT !.originalCreationTimestamp = one] : one \in Sample(8) }

(***************************************************************************)
(* Execution Report Trade Message: 227 bytes                               *)
(***************************************************************************)

ExecutionReportTradeMessage ==
    [ originatorUserId        : Sample(20),
      execIdInt64             : Sample(8),
      clOrdId                 : Sample(8),
      symbol                  : Sample(4),
      ordType                 : Sample(1),
      side                    : Sample(1),
      orderId                 : Sample(8),
      origOrderId             : OrigOrderId6,
      leavesQty               : Sample(8),
      cumQty                  : Sample(8),
      lastPx                  : Sample(8),
      lastShares              : Sample(8),
      transactTime            : Sample(8),
      numOfLots               : Sample(8),
      execType                : Sample(1),
      tradeFlags              : Sample(1),
      clearingFirmOptional    : Sample(4),
      clearingAccountOptional : Sample(14),
      memo                    : Sample(30),
      execRefId               : Sample(8),
      noLegExecutions         : Sample(2),
      secondaryExecId         : Sample(8),
      linkExecId              : Sample(8),
      lastParPx               : Sample(8),
      deliveryStartDate       : Sample(8),
      deliveryEndDate         : Sample(8),
      crossIdOptional         : Sample(8),
      crossTypeOptional       : Sample(1),
      waiverIndicator         : Sample(1),
      tradeType               : Sample(3) ]

EncodeExecutionReportTradeMessage(message) ==
    message.originatorUserId
        \o message.execIdInt64
        \o message.clOrdId
        \o message.symbol
        \o message.ordType
        \o message.side
        \o message.orderId
        \o EncodeOrigOrderId6(message.origOrderId)
        \o message.leavesQty
        \o message.cumQty
        \o message.lastPx
        \o message.lastShares
        \o message.transactTime
        \o message.numOfLots
        \o message.execType
        \o message.tradeFlags
        \o message.clearingFirmOptional
        \o message.clearingAccountOptional
        \o message.memo
        \o message.execRefId
        \o message.noLegExecutions
        \o message.secondaryExecId
        \o message.linkExecId
        \o message.lastParPx
        \o message.deliveryStartDate
        \o message.deliveryEndDate
        \o message.crossIdOptional
        \o message.crossTypeOptional
        \o message.waiverIndicator
        \o message.tradeType

DecodeExecutionReportTradeMessage(bytes) ==
    LET originatorUserId == ReadBytes(bytes, 20) IN IF ~originatorUserId.ok THEN Fail ELSE
    LET execIdInt64 == ReadBytes(originatorUserId.rest, 8) IN IF ~execIdInt64.ok THEN Fail ELSE
    LET clOrdId == ReadBytes(execIdInt64.rest, 8) IN IF ~clOrdId.ok THEN Fail ELSE
    LET symbol == ReadBytes(clOrdId.rest, 4) IN IF ~symbol.ok THEN Fail ELSE
    LET ordType == ReadBytes(symbol.rest, 1) IN IF ~ordType.ok THEN Fail ELSE
    LET side == ReadBytes(ordType.rest, 1) IN IF ~side.ok THEN Fail ELSE
    LET orderId == ReadBytes(side.rest, 8) IN IF ~orderId.ok THEN Fail ELSE
    LET origOrderId == DecodeOrigOrderId6(orderId.rest) IN IF ~origOrderId.ok THEN Fail ELSE
    LET leavesQty == ReadBytes(origOrderId.rest, 8) IN IF ~leavesQty.ok THEN Fail ELSE
    LET cumQty == ReadBytes(leavesQty.rest, 8) IN IF ~cumQty.ok THEN Fail ELSE
    LET lastPx == ReadBytes(cumQty.rest, 8) IN IF ~lastPx.ok THEN Fail ELSE
    LET lastShares == ReadBytes(lastPx.rest, 8) IN IF ~lastShares.ok THEN Fail ELSE
    LET transactTime == ReadBytes(lastShares.rest, 8) IN IF ~transactTime.ok THEN Fail ELSE
    LET numOfLots == ReadBytes(transactTime.rest, 8) IN IF ~numOfLots.ok THEN Fail ELSE
    LET execType == ReadBytes(numOfLots.rest, 1) IN IF ~execType.ok THEN Fail ELSE
    LET tradeFlags == ReadBytes(execType.rest, 1) IN IF ~tradeFlags.ok THEN Fail ELSE
    LET clearingFirmOptional == ReadBytes(tradeFlags.rest, 4) IN IF ~clearingFirmOptional.ok THEN Fail ELSE
    LET clearingAccountOptional == ReadBytes(clearingFirmOptional.rest, 14) IN IF ~clearingAccountOptional.ok THEN Fail ELSE
    LET memo == ReadBytes(clearingAccountOptional.rest, 30) IN IF ~memo.ok THEN Fail ELSE
    LET execRefId == ReadBytes(memo.rest, 8) IN IF ~execRefId.ok THEN Fail ELSE
    LET noLegExecutions == ReadBytes(execRefId.rest, 2) IN IF ~noLegExecutions.ok THEN Fail ELSE
    LET secondaryExecId == ReadBytes(noLegExecutions.rest, 8) IN IF ~secondaryExecId.ok THEN Fail ELSE
    LET linkExecId == ReadBytes(secondaryExecId.rest, 8) IN IF ~linkExecId.ok THEN Fail ELSE
    LET lastParPx == ReadBytes(linkExecId.rest, 8) IN IF ~lastParPx.ok THEN Fail ELSE
    LET deliveryStartDate == ReadBytes(lastParPx.rest, 8) IN IF ~deliveryStartDate.ok THEN Fail ELSE
    LET deliveryEndDate == ReadBytes(deliveryStartDate.rest, 8) IN IF ~deliveryEndDate.ok THEN Fail ELSE
    LET crossIdOptional == ReadBytes(deliveryEndDate.rest, 8) IN IF ~crossIdOptional.ok THEN Fail ELSE
    LET crossTypeOptional == ReadBytes(crossIdOptional.rest, 1) IN IF ~crossTypeOptional.ok THEN Fail ELSE
    LET waiverIndicator == ReadBytes(crossTypeOptional.rest, 1) IN IF ~waiverIndicator.ok THEN Fail ELSE
    LET tradeType == ReadBytes(waiverIndicator.rest, 3) IN IF ~tradeType.ok THEN Fail ELSE
    Ok([ originatorUserId        |-> originatorUserId.value,
         execIdInt64             |-> execIdInt64.value,
         clOrdId                 |-> clOrdId.value,
         symbol                  |-> symbol.value,
         ordType                 |-> ordType.value,
         side                    |-> side.value,
         orderId                 |-> orderId.value,
         origOrderId             |-> origOrderId.value,
         leavesQty               |-> leavesQty.value,
         cumQty                  |-> cumQty.value,
         lastPx                  |-> lastPx.value,
         lastShares              |-> lastShares.value,
         transactTime            |-> transactTime.value,
         numOfLots               |-> numOfLots.value,
         execType                |-> execType.value,
         tradeFlags              |-> tradeFlags.value,
         clearingFirmOptional    |-> clearingFirmOptional.value,
         clearingAccountOptional |-> clearingAccountOptional.value,
         memo                    |-> memo.value,
         execRefId               |-> execRefId.value,
         noLegExecutions         |-> noLegExecutions.value,
         secondaryExecId         |-> secondaryExecId.value,
         linkExecId              |-> linkExecId.value,
         lastParPx               |-> lastParPx.value,
         deliveryStartDate       |-> deliveryStartDate.value,
         deliveryEndDate         |-> deliveryEndDate.value,
         crossIdOptional         |-> crossIdOptional.value,
         crossTypeOptional       |-> crossTypeOptional.value,
         waiverIndicator         |-> waiverIndicator.value,
         tradeType               |-> tradeType.value ], tradeType.rest)

ZeroExecutionReportTradeMessage ==
    [ originatorUserId        |-> [i \in 1 .. 20 |-> 0],
      execIdInt64             |-> [i \in 1 .. 8 |-> 0],
      clOrdId                 |-> [i \in 1 .. 8 |-> 0],
      symbol                  |-> [i \in 1 .. 4 |-> 0],
      ordType                 |-> [i \in 1 .. 1 |-> 0],
      side                    |-> [i \in 1 .. 1 |-> 0],
      orderId                 |-> [i \in 1 .. 8 |-> 0],
      origOrderId             |-> ZeroOrigOrderId6,
      leavesQty               |-> [i \in 1 .. 8 |-> 0],
      cumQty                  |-> [i \in 1 .. 8 |-> 0],
      lastPx                  |-> [i \in 1 .. 8 |-> 0],
      lastShares              |-> [i \in 1 .. 8 |-> 0],
      transactTime            |-> [i \in 1 .. 8 |-> 0],
      numOfLots               |-> [i \in 1 .. 8 |-> 0],
      execType                |-> [i \in 1 .. 1 |-> 0],
      tradeFlags              |-> [i \in 1 .. 1 |-> 0],
      clearingFirmOptional    |-> [i \in 1 .. 4 |-> 0],
      clearingAccountOptional |-> [i \in 1 .. 14 |-> 0],
      memo                    |-> [i \in 1 .. 30 |-> 0],
      execRefId               |-> [i \in 1 .. 8 |-> 0],
      noLegExecutions         |-> [i \in 1 .. 2 |-> 0],
      secondaryExecId         |-> [i \in 1 .. 8 |-> 0],
      linkExecId              |-> [i \in 1 .. 8 |-> 0],
      lastParPx               |-> [i \in 1 .. 8 |-> 0],
      deliveryStartDate       |-> [i \in 1 .. 8 |-> 0],
      deliveryEndDate         |-> [i \in 1 .. 8 |-> 0],
      crossIdOptional         |-> [i \in 1 .. 8 |-> 0],
      crossTypeOptional       |-> [i \in 1 .. 1 |-> 0],
      waiverIndicator         |-> [i \in 1 .. 1 |-> 0],
      tradeType               |-> [i \in 1 .. 3 |-> 0] ]

(* Execution Report Trade Message at zero, then each field in turn at the values it is checked at *)
CheckedExecutionReportTradeMessage ==
    { ZeroExecutionReportTradeMessage }
        \cup { [ZeroExecutionReportTradeMessage EXCEPT !.originatorUserId = one] : one \in Sample(20) }
        \cup { [ZeroExecutionReportTradeMessage EXCEPT !.execIdInt64 = one] : one \in Sample(8) }
        \cup { [ZeroExecutionReportTradeMessage EXCEPT !.clOrdId = one] : one \in Sample(8) }
        \cup { [ZeroExecutionReportTradeMessage EXCEPT !.symbol = one] : one \in Sample(4) }
        \cup { [ZeroExecutionReportTradeMessage EXCEPT !.ordType = one] : one \in Sample(1) }
        \cup { [ZeroExecutionReportTradeMessage EXCEPT !.side = one] : one \in Sample(1) }
        \cup { [ZeroExecutionReportTradeMessage EXCEPT !.orderId = one] : one \in Sample(8) }
        \cup { [ZeroExecutionReportTradeMessage EXCEPT !.origOrderId = one] : one \in CheckedOrigOrderId6 }
        \cup { [ZeroExecutionReportTradeMessage EXCEPT !.leavesQty = one] : one \in Sample(8) }
        \cup { [ZeroExecutionReportTradeMessage EXCEPT !.cumQty = one] : one \in Sample(8) }
        \cup { [ZeroExecutionReportTradeMessage EXCEPT !.lastPx = one] : one \in Sample(8) }
        \cup { [ZeroExecutionReportTradeMessage EXCEPT !.lastShares = one] : one \in Sample(8) }
        \cup { [ZeroExecutionReportTradeMessage EXCEPT !.transactTime = one] : one \in Sample(8) }
        \cup { [ZeroExecutionReportTradeMessage EXCEPT !.numOfLots = one] : one \in Sample(8) }
        \cup { [ZeroExecutionReportTradeMessage EXCEPT !.execType = one] : one \in Sample(1) }
        \cup { [ZeroExecutionReportTradeMessage EXCEPT !.tradeFlags = one] : one \in Sample(1) }
        \cup { [ZeroExecutionReportTradeMessage EXCEPT !.clearingFirmOptional = one] : one \in Sample(4) }
        \cup { [ZeroExecutionReportTradeMessage EXCEPT !.clearingAccountOptional = one] : one \in Sample(14) }
        \cup { [ZeroExecutionReportTradeMessage EXCEPT !.memo = one] : one \in Sample(30) }
        \cup { [ZeroExecutionReportTradeMessage EXCEPT !.execRefId = one] : one \in Sample(8) }
        \cup { [ZeroExecutionReportTradeMessage EXCEPT !.noLegExecutions = one] : one \in Sample(2) }
        \cup { [ZeroExecutionReportTradeMessage EXCEPT !.secondaryExecId = one] : one \in Sample(8) }
        \cup { [ZeroExecutionReportTradeMessage EXCEPT !.linkExecId = one] : one \in Sample(8) }
        \cup { [ZeroExecutionReportTradeMessage EXCEPT !.lastParPx = one] : one \in Sample(8) }
        \cup { [ZeroExecutionReportTradeMessage EXCEPT !.deliveryStartDate = one] : one \in Sample(8) }
        \cup { [ZeroExecutionReportTradeMessage EXCEPT !.deliveryEndDate = one] : one \in Sample(8) }
        \cup { [ZeroExecutionReportTradeMessage EXCEPT !.crossIdOptional = one] : one \in Sample(8) }
        \cup { [ZeroExecutionReportTradeMessage EXCEPT !.crossTypeOptional = one] : one \in Sample(1) }
        \cup { [ZeroExecutionReportTradeMessage EXCEPT !.waiverIndicator = one] : one \in Sample(1) }
        \cup { [ZeroExecutionReportTradeMessage EXCEPT !.tradeType = one] : one \in Sample(3) }

(***************************************************************************)
(* Quote Report Message: 60 bytes                                          *)
(***************************************************************************)

QuoteReportMessage ==
    [ originatorUserId  : Sample(20),
      sideOptional      : Sample(1),
      symbol            : Sample(4),
      rfqReqId          : Sample(8),
      rfqSystemId       : Sample(8),
      transactTime      : Sample(8),
      orderQtyOptional  : Sample(8),
      quoteAckStatus    : Sample(2),
      quoteRejectReason : Sample(1) ]

EncodeQuoteReportMessage(message) ==
    message.originatorUserId
        \o message.sideOptional
        \o message.symbol
        \o message.rfqReqId
        \o message.rfqSystemId
        \o message.transactTime
        \o message.orderQtyOptional
        \o message.quoteAckStatus
        \o message.quoteRejectReason

DecodeQuoteReportMessage(bytes) ==
    LET originatorUserId == ReadBytes(bytes, 20) IN IF ~originatorUserId.ok THEN Fail ELSE
    LET sideOptional == ReadBytes(originatorUserId.rest, 1) IN IF ~sideOptional.ok THEN Fail ELSE
    LET symbol == ReadBytes(sideOptional.rest, 4) IN IF ~symbol.ok THEN Fail ELSE
    LET rfqReqId == ReadBytes(symbol.rest, 8) IN IF ~rfqReqId.ok THEN Fail ELSE
    LET rfqSystemId == ReadBytes(rfqReqId.rest, 8) IN IF ~rfqSystemId.ok THEN Fail ELSE
    LET transactTime == ReadBytes(rfqSystemId.rest, 8) IN IF ~transactTime.ok THEN Fail ELSE
    LET orderQtyOptional == ReadBytes(transactTime.rest, 8) IN IF ~orderQtyOptional.ok THEN Fail ELSE
    LET quoteAckStatus == ReadBytes(orderQtyOptional.rest, 2) IN IF ~quoteAckStatus.ok THEN Fail ELSE
    LET quoteRejectReason == ReadBytes(quoteAckStatus.rest, 1) IN IF ~quoteRejectReason.ok THEN Fail ELSE
    Ok([ originatorUserId  |-> originatorUserId.value,
         sideOptional      |-> sideOptional.value,
         symbol            |-> symbol.value,
         rfqReqId          |-> rfqReqId.value,
         rfqSystemId       |-> rfqSystemId.value,
         transactTime      |-> transactTime.value,
         orderQtyOptional  |-> orderQtyOptional.value,
         quoteAckStatus    |-> quoteAckStatus.value,
         quoteRejectReason |-> quoteRejectReason.value ], quoteRejectReason.rest)

ZeroQuoteReportMessage ==
    [ originatorUserId  |-> [i \in 1 .. 20 |-> 0],
      sideOptional      |-> [i \in 1 .. 1 |-> 0],
      symbol            |-> [i \in 1 .. 4 |-> 0],
      rfqReqId          |-> [i \in 1 .. 8 |-> 0],
      rfqSystemId       |-> [i \in 1 .. 8 |-> 0],
      transactTime      |-> [i \in 1 .. 8 |-> 0],
      orderQtyOptional  |-> [i \in 1 .. 8 |-> 0],
      quoteAckStatus    |-> [i \in 1 .. 2 |-> 0],
      quoteRejectReason |-> [i \in 1 .. 1 |-> 0] ]

(* Quote Report Message at zero, then each field in turn at the values it is checked at *)
CheckedQuoteReportMessage ==
    { ZeroQuoteReportMessage }
        \cup { [ZeroQuoteReportMessage EXCEPT !.originatorUserId = one] : one \in Sample(20) }
        \cup { [ZeroQuoteReportMessage EXCEPT !.sideOptional = one] : one \in Sample(1) }
        \cup { [ZeroQuoteReportMessage EXCEPT !.symbol = one] : one \in Sample(4) }
        \cup { [ZeroQuoteReportMessage EXCEPT !.rfqReqId = one] : one \in Sample(8) }
        \cup { [ZeroQuoteReportMessage EXCEPT !.rfqSystemId = one] : one \in Sample(8) }
        \cup { [ZeroQuoteReportMessage EXCEPT !.transactTime = one] : one \in Sample(8) }
        \cup { [ZeroQuoteReportMessage EXCEPT !.orderQtyOptional = one] : one \in Sample(8) }
        \cup { [ZeroQuoteReportMessage EXCEPT !.quoteAckStatus = one] : one \in Sample(2) }
        \cup { [ZeroQuoteReportMessage EXCEPT !.quoteRejectReason = one] : one \in Sample(1) }

(***************************************************************************)
(* New Order Cross Report Message: 145 bytes                               *)
(***************************************************************************)

NewOrderCrossReportMessage ==
    [ originatorUserId : Sample(20),
      symbol           : Sample(4),
      crossId          : Sample(8),
      transactTime     : Sample(8),
      rfcStatus        : Sample(1),
      exchangeCode     : Sample(4),
      text             : Sample(100) ]

EncodeNewOrderCrossReportMessage(message) ==
    message.originatorUserId
        \o message.symbol
        \o message.crossId
        \o message.transactTime
        \o message.rfcStatus
        \o message.exchangeCode
        \o message.text

DecodeNewOrderCrossReportMessage(bytes) ==
    LET originatorUserId == ReadBytes(bytes, 20) IN IF ~originatorUserId.ok THEN Fail ELSE
    LET symbol == ReadBytes(originatorUserId.rest, 4) IN IF ~symbol.ok THEN Fail ELSE
    LET crossId == ReadBytes(symbol.rest, 8) IN IF ~crossId.ok THEN Fail ELSE
    LET transactTime == ReadBytes(crossId.rest, 8) IN IF ~transactTime.ok THEN Fail ELSE
    LET rfcStatus == ReadBytes(transactTime.rest, 1) IN IF ~rfcStatus.ok THEN Fail ELSE
    LET exchangeCode == ReadBytes(rfcStatus.rest, 4) IN IF ~exchangeCode.ok THEN Fail ELSE
    LET text == ReadBytes(exchangeCode.rest, 100) IN IF ~text.ok THEN Fail ELSE
    Ok([ originatorUserId |-> originatorUserId.value,
         symbol           |-> symbol.value,
         crossId          |-> crossId.value,
         transactTime     |-> transactTime.value,
         rfcStatus        |-> rfcStatus.value,
         exchangeCode     |-> exchangeCode.value,
         text             |-> text.value ], text.rest)

ZeroNewOrderCrossReportMessage ==
    [ originatorUserId |-> [i \in 1 .. 20 |-> 0],
      symbol           |-> [i \in 1 .. 4 |-> 0],
      crossId          |-> [i \in 1 .. 8 |-> 0],
      transactTime     |-> [i \in 1 .. 8 |-> 0],
      rfcStatus        |-> [i \in 1 .. 1 |-> 0],
      exchangeCode     |-> [i \in 1 .. 4 |-> 0],
      text             |-> [i \in 1 .. 100 |-> 0] ]

(* New Order Cross Report Message at zero, then each field in turn at the values it is checked at *)
CheckedNewOrderCrossReportMessage ==
    { ZeroNewOrderCrossReportMessage }
        \cup { [ZeroNewOrderCrossReportMessage EXCEPT !.originatorUserId = one] : one \in Sample(20) }
        \cup { [ZeroNewOrderCrossReportMessage EXCEPT !.symbol = one] : one \in Sample(4) }
        \cup { [ZeroNewOrderCrossReportMessage EXCEPT !.crossId = one] : one \in Sample(8) }
        \cup { [ZeroNewOrderCrossReportMessage EXCEPT !.transactTime = one] : one \in Sample(8) }
        \cup { [ZeroNewOrderCrossReportMessage EXCEPT !.rfcStatus = one] : one \in Sample(1) }
        \cup { [ZeroNewOrderCrossReportMessage EXCEPT !.exchangeCode = one] : one \in Sample(4) }
        \cup { [ZeroNewOrderCrossReportMessage EXCEPT !.text = one] : one \in Sample(100) }

(***************************************************************************)
(* Order Mass Cancel Report Message: 151 bytes                             *)
(***************************************************************************)

OrderMassCancelReportMessage ==
    [ originatorUserId       : Sample(20),
      symbolOptional         : Sample(4),
      clOrdId                : Sample(8),
      transactTime           : Sample(8),
      marketTypeIdOptional   : Sample(4),
      massCancelRequestType  : Sample(1),
      massCancelResponse     : Sample(1),
      massCancelRejectReason : Sample(1),
      exchangeCode           : Sample(4),
      text                   : Sample(100) ]

EncodeOrderMassCancelReportMessage(message) ==
    message.originatorUserId
        \o message.symbolOptional
        \o message.clOrdId
        \o message.transactTime
        \o message.marketTypeIdOptional
        \o message.massCancelRequestType
        \o message.massCancelResponse
        \o message.massCancelRejectReason
        \o message.exchangeCode
        \o message.text

DecodeOrderMassCancelReportMessage(bytes) ==
    LET originatorUserId == ReadBytes(bytes, 20) IN IF ~originatorUserId.ok THEN Fail ELSE
    LET symbolOptional == ReadBytes(originatorUserId.rest, 4) IN IF ~symbolOptional.ok THEN Fail ELSE
    LET clOrdId == ReadBytes(symbolOptional.rest, 8) IN IF ~clOrdId.ok THEN Fail ELSE
    LET transactTime == ReadBytes(clOrdId.rest, 8) IN IF ~transactTime.ok THEN Fail ELSE
    LET marketTypeIdOptional == ReadBytes(transactTime.rest, 4) IN IF ~marketTypeIdOptional.ok THEN Fail ELSE
    LET massCancelRequestType == ReadBytes(marketTypeIdOptional.rest, 1) IN IF ~massCancelRequestType.ok THEN Fail ELSE
    LET massCancelResponse == ReadBytes(massCancelRequestType.rest, 1) IN IF ~massCancelResponse.ok THEN Fail ELSE
    LET massCancelRejectReason == ReadBytes(massCancelResponse.rest, 1) IN IF ~massCancelRejectReason.ok THEN Fail ELSE
    LET exchangeCode == ReadBytes(massCancelRejectReason.rest, 4) IN IF ~exchangeCode.ok THEN Fail ELSE
    LET text == ReadBytes(exchangeCode.rest, 100) IN IF ~text.ok THEN Fail ELSE
    Ok([ originatorUserId       |-> originatorUserId.value,
         symbolOptional         |-> symbolOptional.value,
         clOrdId                |-> clOrdId.value,
         transactTime           |-> transactTime.value,
         marketTypeIdOptional   |-> marketTypeIdOptional.value,
         massCancelRequestType  |-> massCancelRequestType.value,
         massCancelResponse     |-> massCancelResponse.value,
         massCancelRejectReason |-> massCancelRejectReason.value,
         exchangeCode           |-> exchangeCode.value,
         text                   |-> text.value ], text.rest)

ZeroOrderMassCancelReportMessage ==
    [ originatorUserId       |-> [i \in 1 .. 20 |-> 0],
      symbolOptional         |-> [i \in 1 .. 4 |-> 0],
      clOrdId                |-> [i \in 1 .. 8 |-> 0],
      transactTime           |-> [i \in 1 .. 8 |-> 0],
      marketTypeIdOptional   |-> [i \in 1 .. 4 |-> 0],
      massCancelRequestType  |-> [i \in 1 .. 1 |-> 0],
      massCancelResponse     |-> [i \in 1 .. 1 |-> 0],
      massCancelRejectReason |-> [i \in 1 .. 1 |-> 0],
      exchangeCode           |-> [i \in 1 .. 4 |-> 0],
      text                   |-> [i \in 1 .. 100 |-> 0] ]

(* Order Mass Cancel Report Message at zero, then each field in turn at the values it is checked at *)
CheckedOrderMassCancelReportMessage ==
    { ZeroOrderMassCancelReportMessage }
        \cup { [ZeroOrderMassCancelReportMessage EXCEPT !.originatorUserId = one] : one \in Sample(20) }
        \cup { [ZeroOrderMassCancelReportMessage EXCEPT !.symbolOptional = one] : one \in Sample(4) }
        \cup { [ZeroOrderMassCancelReportMessage EXCEPT !.clOrdId = one] : one \in Sample(8) }
        \cup { [ZeroOrderMassCancelReportMessage EXCEPT !.transactTime = one] : one \in Sample(8) }
        \cup { [ZeroOrderMassCancelReportMessage EXCEPT !.marketTypeIdOptional = one] : one \in Sample(4) }
        \cup { [ZeroOrderMassCancelReportMessage EXCEPT !.massCancelRequestType = one] : one \in Sample(1) }
        \cup { [ZeroOrderMassCancelReportMessage EXCEPT !.massCancelResponse = one] : one \in Sample(1) }
        \cup { [ZeroOrderMassCancelReportMessage EXCEPT !.massCancelRejectReason = one] : one \in Sample(1) }
        \cup { [ZeroOrderMassCancelReportMessage EXCEPT !.exchangeCode = one] : one \in Sample(4) }
        \cup { [ZeroOrderMassCancelReportMessage EXCEPT !.text = one] : one \in Sample(100) }

(***************************************************************************)
(* Report Quote Sets Group: 121 bytes                                      *)
(***************************************************************************)

ReportQuoteSetsGroup ==
    [ quoteSetId                 : Sample(4),
      underlyingSymbol           : Sample(4),
      quoteEntryId               : Sample(4),
      symbol                     : Sample(4),
      quoteEntryRejectReason     : Sample(1),
      quoteEntryExchangeCode     : Sample(4),
      quoteEntryRejectReasonText : Sample(100) ]

EncodeReportQuoteSetsGroup(message) ==
    message.quoteSetId
        \o message.underlyingSymbol
        \o message.quoteEntryId
        \o message.symbol
        \o message.quoteEntryRejectReason
        \o message.quoteEntryExchangeCode
        \o message.quoteEntryRejectReasonText

DecodeReportQuoteSetsGroup(bytes) ==
    LET quoteSetId == ReadBytes(bytes, 4) IN IF ~quoteSetId.ok THEN Fail ELSE
    LET underlyingSymbol == ReadBytes(quoteSetId.rest, 4) IN IF ~underlyingSymbol.ok THEN Fail ELSE
    LET quoteEntryId == ReadBytes(underlyingSymbol.rest, 4) IN IF ~quoteEntryId.ok THEN Fail ELSE
    LET symbol == ReadBytes(quoteEntryId.rest, 4) IN IF ~symbol.ok THEN Fail ELSE
    LET quoteEntryRejectReason == ReadBytes(symbol.rest, 1) IN IF ~quoteEntryRejectReason.ok THEN Fail ELSE
    LET quoteEntryExchangeCode == ReadBytes(quoteEntryRejectReason.rest, 4) IN IF ~quoteEntryExchangeCode.ok THEN Fail ELSE
    LET quoteEntryRejectReasonText == ReadBytes(quoteEntryExchangeCode.rest, 100) IN IF ~quoteEntryRejectReasonText.ok THEN Fail ELSE
    Ok([ quoteSetId                 |-> quoteSetId.value,
         underlyingSymbol           |-> underlyingSymbol.value,
         quoteEntryId               |-> quoteEntryId.value,
         symbol                     |-> symbol.value,
         quoteEntryRejectReason     |-> quoteEntryRejectReason.value,
         quoteEntryExchangeCode     |-> quoteEntryExchangeCode.value,
         quoteEntryRejectReasonText |-> quoteEntryRejectReasonText.value ], quoteEntryRejectReasonText.rest)

ZeroReportQuoteSetsGroup ==
    [ quoteSetId                 |-> [i \in 1 .. 4 |-> 0],
      underlyingSymbol           |-> [i \in 1 .. 4 |-> 0],
      quoteEntryId               |-> [i \in 1 .. 4 |-> 0],
      symbol                     |-> [i \in 1 .. 4 |-> 0],
      quoteEntryRejectReason     |-> [i \in 1 .. 1 |-> 0],
      quoteEntryExchangeCode     |-> [i \in 1 .. 4 |-> 0],
      quoteEntryRejectReasonText |-> [i \in 1 .. 100 |-> 0] ]

(* Report Quote Sets Group at zero, then each field in turn at the values it is checked at *)
CheckedReportQuoteSetsGroup ==
    { ZeroReportQuoteSetsGroup }
        \cup { [ZeroReportQuoteSetsGroup EXCEPT !.quoteSetId = one] : one \in Sample(4) }
        \cup { [ZeroReportQuoteSetsGroup EXCEPT !.underlyingSymbol = one] : one \in Sample(4) }
        \cup { [ZeroReportQuoteSetsGroup EXCEPT !.quoteEntryId = one] : one \in Sample(4) }
        \cup { [ZeroReportQuoteSetsGroup EXCEPT !.symbol = one] : one \in Sample(4) }
        \cup { [ZeroReportQuoteSetsGroup EXCEPT !.quoteEntryRejectReason = one] : one \in Sample(1) }
        \cup { [ZeroReportQuoteSetsGroup EXCEPT !.quoteEntryExchangeCode = one] : one \in Sample(4) }
        \cup { [ZeroReportQuoteSetsGroup EXCEPT !.quoteEntryRejectReasonText = one] : one \in Sample(100) }

(* A run of Report Quote Sets Group, written one after another *)
RECURSIVE EncodeReportQuoteSetsGroupList(_)
EncodeReportQuoteSetsGroupList(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeReportQuoteSetsGroup(Head(messages)) \o EncodeReportQuoteSetsGroupList(Tail(messages))

(* As many Report Quote Sets Group as the field that counts them says *)
RECURSIVE ReadReportQuoteSetsGroupList(_, _)
ReadReportQuoteSetsGroupList(bytes, count) ==
    IF count = 0
    THEN Ok(<< >>, bytes)
    ELSE LET one == DecodeReportQuoteSetsGroup(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadReportQuoteSetsGroupList(one.rest, count - 1)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Report Quote Sets Group of each kind, for the lists that carry them *)
OneReportQuoteSetsGroup == { ZeroReportQuoteSetsGroup }

(***************************************************************************)
(* Report Quote Sets Groups                                                *)
(***************************************************************************)

ReportQuoteSetsGroups ==
    [ blockLength          : Sample(2),
      reportQuoteSetsGroup : SampleLists(OneReportQuoteSetsGroup) ]

EncodeReportQuoteSetsGroups(message) ==
    message.blockLength
        \o EncodeUIntLE(Len(message.reportQuoteSetsGroup), 2)
        \o EncodeReportQuoteSetsGroupList(message.reportQuoteSetsGroup)

DecodeReportQuoteSetsGroups(bytes) ==
    LET blockLength == ReadBytes(bytes, 2) IN IF ~blockLength.ok THEN Fail ELSE
    LET numInGroup == ReadUIntLE(blockLength.rest, 2) IN IF ~numInGroup.ok THEN Fail ELSE
    LET reportQuoteSetsGroup == ReadReportQuoteSetsGroupList(numInGroup.rest, numInGroup.value) IN IF ~reportQuoteSetsGroup.ok THEN Fail ELSE
    Ok([ blockLength          |-> blockLength.value,
         reportQuoteSetsGroup |-> reportQuoteSetsGroup.value ], reportQuoteSetsGroup.rest)

ZeroReportQuoteSetsGroups ==
    [ blockLength          |-> [i \in 1 .. 2 |-> 0],
      reportQuoteSetsGroup |-> << >> ]

(* Report Quote Sets Groups at zero, then each field in turn at the values it is checked at *)
CheckedReportQuoteSetsGroups ==
    { ZeroReportQuoteSetsGroups }
        \cup { [ZeroReportQuoteSetsGroups EXCEPT !.blockLength = one] : one \in Sample(2) }
        \cup { [ZeroReportQuoteSetsGroups EXCEPT !.reportQuoteSetsGroup = one] : one \in SampleLists(OneReportQuoteSetsGroup) }

(***************************************************************************)
(* Mass Quote Report Message                                               *)
(***************************************************************************)

MassQuoteReportMessage ==
    [ quoteId                  : Sample(8),
      originatorUserId         : Sample(20),
      riskProtectionReset      : Sample(1),
      quoteAckStatus           : Sample(2),
      quoteRejectReason        : Sample(1),
      transactTimeOptional     : Sample(8),
      meAcceptanceTimeOptional : Sample(8),
      exchangeCode             : Sample(4),
      text                     : Sample(100),
      reportQuoteSetsGroups    : ReportQuoteSetsGroups ]

EncodeMassQuoteReportMessage(message) ==
    message.quoteId
        \o message.originatorUserId
        \o message.riskProtectionReset
        \o message.quoteAckStatus
        \o message.quoteRejectReason
        \o message.transactTimeOptional
        \o message.meAcceptanceTimeOptional
        \o message.exchangeCode
        \o message.text
        \o EncodeReportQuoteSetsGroups(message.reportQuoteSetsGroups)

DecodeMassQuoteReportMessage(bytes) ==
    LET quoteId == ReadBytes(bytes, 8) IN IF ~quoteId.ok THEN Fail ELSE
    LET originatorUserId == ReadBytes(quoteId.rest, 20) IN IF ~originatorUserId.ok THEN Fail ELSE
    LET riskProtectionReset == ReadBytes(originatorUserId.rest, 1) IN IF ~riskProtectionReset.ok THEN Fail ELSE
    LET quoteAckStatus == ReadBytes(riskProtectionReset.rest, 2) IN IF ~quoteAckStatus.ok THEN Fail ELSE
    LET quoteRejectReason == ReadBytes(quoteAckStatus.rest, 1) IN IF ~quoteRejectReason.ok THEN Fail ELSE
    LET transactTimeOptional == ReadBytes(quoteRejectReason.rest, 8) IN IF ~transactTimeOptional.ok THEN Fail ELSE
    LET meAcceptanceTimeOptional == ReadBytes(transactTimeOptional.rest, 8) IN IF ~meAcceptanceTimeOptional.ok THEN Fail ELSE
    LET exchangeCode == ReadBytes(meAcceptanceTimeOptional.rest, 4) IN IF ~exchangeCode.ok THEN Fail ELSE
    LET text == ReadBytes(exchangeCode.rest, 100) IN IF ~text.ok THEN Fail ELSE
    LET reportQuoteSetsGroups == DecodeReportQuoteSetsGroups(text.rest) IN IF ~reportQuoteSetsGroups.ok THEN Fail ELSE
    Ok([ quoteId                  |-> quoteId.value,
         originatorUserId         |-> originatorUserId.value,
         riskProtectionReset      |-> riskProtectionReset.value,
         quoteAckStatus           |-> quoteAckStatus.value,
         quoteRejectReason        |-> quoteRejectReason.value,
         transactTimeOptional     |-> transactTimeOptional.value,
         meAcceptanceTimeOptional |-> meAcceptanceTimeOptional.value,
         exchangeCode             |-> exchangeCode.value,
         text                     |-> text.value,
         reportQuoteSetsGroups    |-> reportQuoteSetsGroups.value ], reportQuoteSetsGroups.rest)

ZeroMassQuoteReportMessage ==
    [ quoteId                  |-> [i \in 1 .. 8 |-> 0],
      originatorUserId         |-> [i \in 1 .. 20 |-> 0],
      riskProtectionReset      |-> [i \in 1 .. 1 |-> 0],
      quoteAckStatus           |-> [i \in 1 .. 2 |-> 0],
      quoteRejectReason        |-> [i \in 1 .. 1 |-> 0],
      transactTimeOptional     |-> [i \in 1 .. 8 |-> 0],
      meAcceptanceTimeOptional |-> [i \in 1 .. 8 |-> 0],
      exchangeCode             |-> [i \in 1 .. 4 |-> 0],
      text                     |-> [i \in 1 .. 100 |-> 0],
      reportQuoteSetsGroups    |-> ZeroReportQuoteSetsGroups ]

(* Mass Quote Report Message at zero, then each field in turn at the values it is checked at *)
CheckedMassQuoteReportMessage ==
    { ZeroMassQuoteReportMessage }
        \cup { [ZeroMassQuoteReportMessage EXCEPT !.quoteId = one] : one \in Sample(8) }
        \cup { [ZeroMassQuoteReportMessage EXCEPT !.originatorUserId = one] : one \in Sample(20) }
        \cup { [ZeroMassQuoteReportMessage EXCEPT !.riskProtectionReset = one] : one \in Sample(1) }
        \cup { [ZeroMassQuoteReportMessage EXCEPT !.quoteAckStatus = one] : one \in Sample(2) }
        \cup { [ZeroMassQuoteReportMessage EXCEPT !.quoteRejectReason = one] : one \in Sample(1) }
        \cup { [ZeroMassQuoteReportMessage EXCEPT !.transactTimeOptional = one] : one \in Sample(8) }
        \cup { [ZeroMassQuoteReportMessage EXCEPT !.meAcceptanceTimeOptional = one] : one \in Sample(8) }
        \cup { [ZeroMassQuoteReportMessage EXCEPT !.exchangeCode = one] : one \in Sample(4) }
        \cup { [ZeroMassQuoteReportMessage EXCEPT !.text = one] : one \in Sample(100) }
        \cup { [ZeroMassQuoteReportMessage EXCEPT !.reportQuoteSetsGroups = one] : one \in CheckedReportQuoteSetsGroups }

(***************************************************************************)
(* Resend Request Message: 8 bytes                                         *)
(***************************************************************************)

ResendRequestMessage ==
    [ beginSeqNo : Sample(4),
      endSeqNo   : Sample(4) ]

EncodeResendRequestMessage(message) ==
    message.beginSeqNo
        \o message.endSeqNo

DecodeResendRequestMessage(bytes) ==
    LET beginSeqNo == ReadBytes(bytes, 4) IN IF ~beginSeqNo.ok THEN Fail ELSE
    LET endSeqNo == ReadBytes(beginSeqNo.rest, 4) IN IF ~endSeqNo.ok THEN Fail ELSE
    Ok([ beginSeqNo |-> beginSeqNo.value,
         endSeqNo   |-> endSeqNo.value ], endSeqNo.rest)

ZeroResendRequestMessage ==
    [ beginSeqNo |-> [i \in 1 .. 4 |-> 0],
      endSeqNo   |-> [i \in 1 .. 4 |-> 0] ]

(* Resend Request Message at zero, then each field in turn at the values it is checked at *)
CheckedResendRequestMessage ==
    { ZeroResendRequestMessage }
        \cup { [ZeroResendRequestMessage EXCEPT !.beginSeqNo = one] : one \in Sample(4) }
        \cup { [ZeroResendRequestMessage EXCEPT !.endSeqNo = one] : one \in Sample(4) }

(***************************************************************************)
(* Resend Report Message: 113 bytes                                        *)
(***************************************************************************)

ResendReportMessage ==
    [ beginSeqNo   : Sample(4),
      endSeqNo     : Sample(4),
      status       : Sample(1),
      exchangeCode : Sample(4),
      text         : Sample(100) ]

EncodeResendReportMessage(message) ==
    message.beginSeqNo
        \o message.endSeqNo
        \o message.status
        \o message.exchangeCode
        \o message.text

DecodeResendReportMessage(bytes) ==
    LET beginSeqNo == ReadBytes(bytes, 4) IN IF ~beginSeqNo.ok THEN Fail ELSE
    LET endSeqNo == ReadBytes(beginSeqNo.rest, 4) IN IF ~endSeqNo.ok THEN Fail ELSE
    LET status == ReadBytes(endSeqNo.rest, 1) IN IF ~status.ok THEN Fail ELSE
    LET exchangeCode == ReadBytes(status.rest, 4) IN IF ~exchangeCode.ok THEN Fail ELSE
    LET text == ReadBytes(exchangeCode.rest, 100) IN IF ~text.ok THEN Fail ELSE
    Ok([ beginSeqNo   |-> beginSeqNo.value,
         endSeqNo     |-> endSeqNo.value,
         status       |-> status.value,
         exchangeCode |-> exchangeCode.value,
         text         |-> text.value ], text.rest)

ZeroResendReportMessage ==
    [ beginSeqNo   |-> [i \in 1 .. 4 |-> 0],
      endSeqNo     |-> [i \in 1 .. 4 |-> 0],
      status       |-> [i \in 1 .. 1 |-> 0],
      exchangeCode |-> [i \in 1 .. 4 |-> 0],
      text         |-> [i \in 1 .. 100 |-> 0] ]

(* Resend Report Message at zero, then each field in turn at the values it is checked at *)
CheckedResendReportMessage ==
    { ZeroResendReportMessage }
        \cup { [ZeroResendReportMessage EXCEPT !.beginSeqNo = one] : one \in Sample(4) }
        \cup { [ZeroResendReportMessage EXCEPT !.endSeqNo = one] : one \in Sample(4) }
        \cup { [ZeroResendReportMessage EXCEPT !.status = one] : one \in Sample(1) }
        \cup { [ZeroResendReportMessage EXCEPT !.exchangeCode = one] : one \in Sample(4) }
        \cup { [ZeroResendReportMessage EXCEPT !.text = one] : one \in Sample(100) }

(***************************************************************************)
(* Sequence Reset Message: 5 bytes                                         *)
(***************************************************************************)

SequenceResetMessage ==
    [ newSeqNo    : Sample(4),
      gapFillFlag : Sample(1) ]

EncodeSequenceResetMessage(message) ==
    message.newSeqNo
        \o message.gapFillFlag

DecodeSequenceResetMessage(bytes) ==
    LET newSeqNo == ReadBytes(bytes, 4) IN IF ~newSeqNo.ok THEN Fail ELSE
    LET gapFillFlag == ReadBytes(newSeqNo.rest, 1) IN IF ~gapFillFlag.ok THEN Fail ELSE
    Ok([ newSeqNo    |-> newSeqNo.value,
         gapFillFlag |-> gapFillFlag.value ], gapFillFlag.rest)

ZeroSequenceResetMessage ==
    [ newSeqNo    |-> [i \in 1 .. 4 |-> 0],
      gapFillFlag |-> [i \in 1 .. 1 |-> 0] ]

(* Sequence Reset Message at zero, then each field in turn at the values it is checked at *)
CheckedSequenceResetMessage ==
    { ZeroSequenceResetMessage }
        \cup { [ZeroSequenceResetMessage EXCEPT !.newSeqNo = one] : one \in Sample(4) }
        \cup { [ZeroSequenceResetMessage EXCEPT !.gapFillFlag = one] : one \in Sample(1) }

(***************************************************************************)
(* Payload, selected by Template Id                                        *)
(***************************************************************************)

SimpleOpenFramingHeaderMessageCode == 0  \* 0x00
LogonRequestMessageCode == 1  \* 0x01
LogonReportMessageCode == 101  \* 0x65
LogoutRequestMessageCode == 13  \* 0x0d
LogoutReportMessageCode == 113  \* 0x71
HeartBeatMessageCode == 51  \* 0x33
ErrorMessageCode == 114  \* 0x72
NewsMessageCode == 116  \* 0x74
SecurityDefinitionReportStrategyMessageCode == 112  \* 0x70
SecurityDefinitionReportMessageCode == 115  \* 0x73
SecurityDefinitionRejectMessageCode == 155  \* 0x9b
SecurityDefinitionRequestMessageCode == 15  \* 0x0f
SecurityDefinitionReportProductMessageCode == 154  \* 0x9a
IpRequestMessageCode == 2001  \* 0x7d1
IpReportMessageCode == 2002  \* 0x7d2
TraderLogonRequestMessageCode == 2  \* 0x02
TraderLogonReportMessageCode == 102  \* 0x66
TraderLogoutRequestMessageCode == 3  \* 0x03
TraderLogoutReportMessageCode == 103  \* 0x67
NewOrderRequestMessageCode == 4  \* 0x04
CancelReplaceRequestMessageCode == 5  \* 0x05
CancelRequestMessageCode == 6  \* 0x06
QuoteRequestMessageCode == 7  \* 0x07
NewOrderCrossRequestMessageCode == 8  \* 0x08
OrderMassCancelRequestMessageCode == 9  \* 0x09
MassQuoteRequestMessageCode == 10  \* 0x0a
QuoteCancelRequestMessageCode == 11  \* 0x0b
SecurityDefinitionRequestCreateStrategyMessageCode == 12  \* 0x0c
SecurityDefinitionRequestCreateFlexMessageCode == 14  \* 0x0e
ExecutionReportNewMessageCode == 104  \* 0x68
ExecutionReportModifyMessageCode == 105  \* 0x69
ExecutionReportCancelMessageCode == 106  \* 0x6a
ExecutionReportRejectMessageCode == 151  \* 0x97
ExecutionReportSnapshotMessageCode == 152  \* 0x98
ExecutionReportTradeMessageCode == 153  \* 0x99
QuoteReportMessageCode == 107  \* 0x6b
NewOrderCrossReportMessageCode == 108  \* 0x6c
OrderMassCancelReportMessageCode == 109  \* 0x6d
MassQuoteReportMessageCode == 110  \* 0x6e
ResendRequestMessageCode == 16  \* 0x10
ResendReportMessageCode == 117  \* 0x75
SequenceResetMessageCode == 111  \* 0x6f

Payload ==
    [ tag : {SimpleOpenFramingHeaderMessageCode}, body : SimpleOpenFramingHeaderMessage ]
        \cup [ tag : {LogonRequestMessageCode}, body : LogonRequestMessage ]
        \cup [ tag : {LogonReportMessageCode}, body : LogonReportMessage ]
        \cup [ tag : {LogoutRequestMessageCode}, body : LogoutRequestMessage ]
        \cup [ tag : {LogoutReportMessageCode}, body : LogoutReportMessage ]
        \cup [ tag : {HeartBeatMessageCode}, body : {[empty |-> 0]} ]
        \cup [ tag : {ErrorMessageCode}, body : ErrorMessage ]
        \cup [ tag : {NewsMessageCode}, body : NewsMessage ]
        \cup [ tag : {SecurityDefinitionReportStrategyMessageCode}, body : SecurityDefinitionReportStrategyMessage ]
        \cup [ tag : {SecurityDefinitionReportMessageCode}, body : SecurityDefinitionReportMessage ]
        \cup [ tag : {SecurityDefinitionRejectMessageCode}, body : SecurityDefinitionRejectMessage ]
        \cup [ tag : {SecurityDefinitionRequestMessageCode}, body : SecurityDefinitionRequestMessage ]
        \cup [ tag : {SecurityDefinitionReportProductMessageCode}, body : SecurityDefinitionReportProductMessage ]
        \cup [ tag : {IpRequestMessageCode}, body : IpRequestMessage ]
        \cup [ tag : {IpReportMessageCode}, body : IpReportMessage ]
        \cup [ tag : {TraderLogonRequestMessageCode}, body : TraderLogonRequestMessage ]
        \cup [ tag : {TraderLogonReportMessageCode}, body : TraderLogonReportMessage ]
        \cup [ tag : {TraderLogoutRequestMessageCode}, body : TraderLogoutRequestMessage ]
        \cup [ tag : {TraderLogoutReportMessageCode}, body : TraderLogoutReportMessage ]
        \cup [ tag : {NewOrderRequestMessageCode}, body : NewOrderRequestMessage ]
        \cup [ tag : {CancelReplaceRequestMessageCode}, body : CancelReplaceRequestMessage ]
        \cup [ tag : {CancelRequestMessageCode}, body : CancelRequestMessage ]
        \cup [ tag : {QuoteRequestMessageCode}, body : QuoteRequestMessage ]
        \cup [ tag : {NewOrderCrossRequestMessageCode}, body : NewOrderCrossRequestMessage ]
        \cup [ tag : {OrderMassCancelRequestMessageCode}, body : OrderMassCancelRequestMessage ]
        \cup [ tag : {MassQuoteRequestMessageCode}, body : MassQuoteRequestMessage ]
        \cup [ tag : {QuoteCancelRequestMessageCode}, body : QuoteCancelRequestMessage ]
        \cup [ tag : {SecurityDefinitionRequestCreateStrategyMessageCode}, body : SecurityDefinitionRequestCreateStrategyMessage ]
        \cup [ tag : {SecurityDefinitionRequestCreateFlexMessageCode}, body : SecurityDefinitionRequestCreateFlexMessage ]
        \cup [ tag : {ExecutionReportNewMessageCode}, body : ExecutionReportNewMessage ]
        \cup [ tag : {ExecutionReportModifyMessageCode}, body : ExecutionReportModifyMessage ]
        \cup [ tag : {ExecutionReportCancelMessageCode}, body : ExecutionReportCancelMessage ]
        \cup [ tag : {ExecutionReportRejectMessageCode}, body : ExecutionReportRejectMessage ]
        \cup [ tag : {ExecutionReportSnapshotMessageCode}, body : ExecutionReportSnapshotMessage ]
        \cup [ tag : {ExecutionReportTradeMessageCode}, body : ExecutionReportTradeMessage ]
        \cup [ tag : {QuoteReportMessageCode}, body : QuoteReportMessage ]
        \cup [ tag : {NewOrderCrossReportMessageCode}, body : NewOrderCrossReportMessage ]
        \cup [ tag : {OrderMassCancelReportMessageCode}, body : OrderMassCancelReportMessage ]
        \cup [ tag : {MassQuoteReportMessageCode}, body : MassQuoteReportMessage ]
        \cup [ tag : {ResendRequestMessageCode}, body : ResendRequestMessage ]
        \cup [ tag : {ResendReportMessageCode}, body : ResendReportMessage ]
        \cup [ tag : {SequenceResetMessageCode}, body : SequenceResetMessage ]

EncodePayload(message) ==
    CASE message.tag = SimpleOpenFramingHeaderMessageCode -> EncodeSimpleOpenFramingHeaderMessage(message.body)
      [] message.tag = LogonRequestMessageCode -> EncodeLogonRequestMessage(message.body)
      [] message.tag = LogonReportMessageCode -> EncodeLogonReportMessage(message.body)
      [] message.tag = LogoutRequestMessageCode -> EncodeLogoutRequestMessage(message.body)
      [] message.tag = LogoutReportMessageCode -> EncodeLogoutReportMessage(message.body)
      [] message.tag = HeartBeatMessageCode -> << >>
      [] message.tag = ErrorMessageCode -> EncodeErrorMessage(message.body)
      [] message.tag = NewsMessageCode -> EncodeNewsMessage(message.body)
      [] message.tag = SecurityDefinitionReportStrategyMessageCode -> EncodeSecurityDefinitionReportStrategyMessage(message.body)
      [] message.tag = SecurityDefinitionReportMessageCode -> EncodeSecurityDefinitionReportMessage(message.body)
      [] message.tag = SecurityDefinitionRejectMessageCode -> EncodeSecurityDefinitionRejectMessage(message.body)
      [] message.tag = SecurityDefinitionRequestMessageCode -> EncodeSecurityDefinitionRequestMessage(message.body)
      [] message.tag = SecurityDefinitionReportProductMessageCode -> EncodeSecurityDefinitionReportProductMessage(message.body)
      [] message.tag = IpRequestMessageCode -> EncodeIpRequestMessage(message.body)
      [] message.tag = IpReportMessageCode -> EncodeIpReportMessage(message.body)
      [] message.tag = TraderLogonRequestMessageCode -> EncodeTraderLogonRequestMessage(message.body)
      [] message.tag = TraderLogonReportMessageCode -> EncodeTraderLogonReportMessage(message.body)
      [] message.tag = TraderLogoutRequestMessageCode -> EncodeTraderLogoutRequestMessage(message.body)
      [] message.tag = TraderLogoutReportMessageCode -> EncodeTraderLogoutReportMessage(message.body)
      [] message.tag = NewOrderRequestMessageCode -> EncodeNewOrderRequestMessage(message.body)
      [] message.tag = CancelReplaceRequestMessageCode -> EncodeCancelReplaceRequestMessage(message.body)
      [] message.tag = CancelRequestMessageCode -> EncodeCancelRequestMessage(message.body)
      [] message.tag = QuoteRequestMessageCode -> EncodeQuoteRequestMessage(message.body)
      [] message.tag = NewOrderCrossRequestMessageCode -> EncodeNewOrderCrossRequestMessage(message.body)
      [] message.tag = OrderMassCancelRequestMessageCode -> EncodeOrderMassCancelRequestMessage(message.body)
      [] message.tag = MassQuoteRequestMessageCode -> EncodeMassQuoteRequestMessage(message.body)
      [] message.tag = QuoteCancelRequestMessageCode -> EncodeQuoteCancelRequestMessage(message.body)
      [] message.tag = SecurityDefinitionRequestCreateStrategyMessageCode -> EncodeSecurityDefinitionRequestCreateStrategyMessage(message.body)
      [] message.tag = SecurityDefinitionRequestCreateFlexMessageCode -> EncodeSecurityDefinitionRequestCreateFlexMessage(message.body)
      [] message.tag = ExecutionReportNewMessageCode -> EncodeExecutionReportNewMessage(message.body)
      [] message.tag = ExecutionReportModifyMessageCode -> EncodeExecutionReportModifyMessage(message.body)
      [] message.tag = ExecutionReportCancelMessageCode -> EncodeExecutionReportCancelMessage(message.body)
      [] message.tag = ExecutionReportRejectMessageCode -> EncodeExecutionReportRejectMessage(message.body)
      [] message.tag = ExecutionReportSnapshotMessageCode -> EncodeExecutionReportSnapshotMessage(message.body)
      [] message.tag = ExecutionReportTradeMessageCode -> EncodeExecutionReportTradeMessage(message.body)
      [] message.tag = QuoteReportMessageCode -> EncodeQuoteReportMessage(message.body)
      [] message.tag = NewOrderCrossReportMessageCode -> EncodeNewOrderCrossReportMessage(message.body)
      [] message.tag = OrderMassCancelReportMessageCode -> EncodeOrderMassCancelReportMessage(message.body)
      [] message.tag = MassQuoteReportMessageCode -> EncodeMassQuoteReportMessage(message.body)
      [] message.tag = ResendRequestMessageCode -> EncodeResendRequestMessage(message.body)
      [] message.tag = ResendReportMessageCode -> EncodeResendReportMessage(message.body)
      [] message.tag = SequenceResetMessageCode -> EncodeSequenceResetMessage(message.body)

DecodePayload(tag, bytes) ==
    LET read ==
            CASE tag = SimpleOpenFramingHeaderMessageCode -> DecodeSimpleOpenFramingHeaderMessage(bytes)
              [] tag = LogonRequestMessageCode -> DecodeLogonRequestMessage(bytes)
              [] tag = LogonReportMessageCode -> DecodeLogonReportMessage(bytes)
              [] tag = LogoutRequestMessageCode -> DecodeLogoutRequestMessage(bytes)
              [] tag = LogoutReportMessageCode -> DecodeLogoutReportMessage(bytes)
              [] tag = HeartBeatMessageCode -> Ok([empty |-> 0], bytes)
              [] tag = ErrorMessageCode -> DecodeErrorMessage(bytes)
              [] tag = NewsMessageCode -> DecodeNewsMessage(bytes)
              [] tag = SecurityDefinitionReportStrategyMessageCode -> DecodeSecurityDefinitionReportStrategyMessage(bytes)
              [] tag = SecurityDefinitionReportMessageCode -> DecodeSecurityDefinitionReportMessage(bytes)
              [] tag = SecurityDefinitionRejectMessageCode -> DecodeSecurityDefinitionRejectMessage(bytes)
              [] tag = SecurityDefinitionRequestMessageCode -> DecodeSecurityDefinitionRequestMessage(bytes)
              [] tag = SecurityDefinitionReportProductMessageCode -> DecodeSecurityDefinitionReportProductMessage(bytes)
              [] tag = IpRequestMessageCode -> DecodeIpRequestMessage(bytes)
              [] tag = IpReportMessageCode -> DecodeIpReportMessage(bytes)
              [] tag = TraderLogonRequestMessageCode -> DecodeTraderLogonRequestMessage(bytes)
              [] tag = TraderLogonReportMessageCode -> DecodeTraderLogonReportMessage(bytes)
              [] tag = TraderLogoutRequestMessageCode -> DecodeTraderLogoutRequestMessage(bytes)
              [] tag = TraderLogoutReportMessageCode -> DecodeTraderLogoutReportMessage(bytes)
              [] tag = NewOrderRequestMessageCode -> DecodeNewOrderRequestMessage(bytes)
              [] tag = CancelReplaceRequestMessageCode -> DecodeCancelReplaceRequestMessage(bytes)
              [] tag = CancelRequestMessageCode -> DecodeCancelRequestMessage(bytes)
              [] tag = QuoteRequestMessageCode -> DecodeQuoteRequestMessage(bytes)
              [] tag = NewOrderCrossRequestMessageCode -> DecodeNewOrderCrossRequestMessage(bytes)
              [] tag = OrderMassCancelRequestMessageCode -> DecodeOrderMassCancelRequestMessage(bytes)
              [] tag = MassQuoteRequestMessageCode -> DecodeMassQuoteRequestMessage(bytes)
              [] tag = QuoteCancelRequestMessageCode -> DecodeQuoteCancelRequestMessage(bytes)
              [] tag = SecurityDefinitionRequestCreateStrategyMessageCode -> DecodeSecurityDefinitionRequestCreateStrategyMessage(bytes)
              [] tag = SecurityDefinitionRequestCreateFlexMessageCode -> DecodeSecurityDefinitionRequestCreateFlexMessage(bytes)
              [] tag = ExecutionReportNewMessageCode -> DecodeExecutionReportNewMessage(bytes)
              [] tag = ExecutionReportModifyMessageCode -> DecodeExecutionReportModifyMessage(bytes)
              [] tag = ExecutionReportCancelMessageCode -> DecodeExecutionReportCancelMessage(bytes)
              [] tag = ExecutionReportRejectMessageCode -> DecodeExecutionReportRejectMessage(bytes)
              [] tag = ExecutionReportSnapshotMessageCode -> DecodeExecutionReportSnapshotMessage(bytes)
              [] tag = ExecutionReportTradeMessageCode -> DecodeExecutionReportTradeMessage(bytes)
              [] tag = QuoteReportMessageCode -> DecodeQuoteReportMessage(bytes)
              [] tag = NewOrderCrossReportMessageCode -> DecodeNewOrderCrossReportMessage(bytes)
              [] tag = OrderMassCancelReportMessageCode -> DecodeOrderMassCancelReportMessage(bytes)
              [] tag = MassQuoteReportMessageCode -> DecodeMassQuoteReportMessage(bytes)
              [] tag = ResendRequestMessageCode -> DecodeResendRequestMessage(bytes)
              [] tag = ResendReportMessageCode -> DecodeResendReportMessage(bytes)
              [] tag = SequenceResetMessageCode -> DecodeSequenceResetMessage(bytes)
              [] OTHER -> Fail
    IN  IF ~read.ok THEN Fail ELSE Ok([tag |-> tag, body |-> read.value], read.rest)

ZeroPayload == [tag |-> SimpleOpenFramingHeaderMessageCode, body |-> ZeroSimpleOpenFramingHeaderMessage]

(* Each Payload in turn, at the values the message it names is checked at *)
CheckedPayload ==
    { [tag |-> SimpleOpenFramingHeaderMessageCode, body |-> one] : one \in CheckedSimpleOpenFramingHeaderMessage }
        \cup { [tag |-> LogonRequestMessageCode, body |-> one] : one \in CheckedLogonRequestMessage }
        \cup { [tag |-> LogonReportMessageCode, body |-> one] : one \in CheckedLogonReportMessage }
        \cup { [tag |-> LogoutRequestMessageCode, body |-> one] : one \in CheckedLogoutRequestMessage }
        \cup { [tag |-> LogoutReportMessageCode, body |-> one] : one \in CheckedLogoutReportMessage }
        \cup { [tag |-> HeartBeatMessageCode, body |-> [empty |-> 0]] }
        \cup { [tag |-> ErrorMessageCode, body |-> one] : one \in CheckedErrorMessage }
        \cup { [tag |-> NewsMessageCode, body |-> one] : one \in CheckedNewsMessage }
        \cup { [tag |-> SecurityDefinitionReportStrategyMessageCode, body |-> one] : one \in CheckedSecurityDefinitionReportStrategyMessage }
        \cup { [tag |-> SecurityDefinitionReportMessageCode, body |-> one] : one \in CheckedSecurityDefinitionReportMessage }
        \cup { [tag |-> SecurityDefinitionRejectMessageCode, body |-> one] : one \in CheckedSecurityDefinitionRejectMessage }
        \cup { [tag |-> SecurityDefinitionRequestMessageCode, body |-> one] : one \in CheckedSecurityDefinitionRequestMessage }
        \cup { [tag |-> SecurityDefinitionReportProductMessageCode, body |-> one] : one \in CheckedSecurityDefinitionReportProductMessage }
        \cup { [tag |-> IpRequestMessageCode, body |-> one] : one \in CheckedIpRequestMessage }
        \cup { [tag |-> IpReportMessageCode, body |-> one] : one \in CheckedIpReportMessage }
        \cup { [tag |-> TraderLogonRequestMessageCode, body |-> one] : one \in CheckedTraderLogonRequestMessage }
        \cup { [tag |-> TraderLogonReportMessageCode, body |-> one] : one \in CheckedTraderLogonReportMessage }
        \cup { [tag |-> TraderLogoutRequestMessageCode, body |-> one] : one \in CheckedTraderLogoutRequestMessage }
        \cup { [tag |-> TraderLogoutReportMessageCode, body |-> one] : one \in CheckedTraderLogoutReportMessage }
        \cup { [tag |-> NewOrderRequestMessageCode, body |-> one] : one \in CheckedNewOrderRequestMessage }
        \cup { [tag |-> CancelReplaceRequestMessageCode, body |-> one] : one \in CheckedCancelReplaceRequestMessage }
        \cup { [tag |-> CancelRequestMessageCode, body |-> one] : one \in CheckedCancelRequestMessage }
        \cup { [tag |-> QuoteRequestMessageCode, body |-> one] : one \in CheckedQuoteRequestMessage }
        \cup { [tag |-> NewOrderCrossRequestMessageCode, body |-> one] : one \in CheckedNewOrderCrossRequestMessage }
        \cup { [tag |-> OrderMassCancelRequestMessageCode, body |-> one] : one \in CheckedOrderMassCancelRequestMessage }
        \cup { [tag |-> MassQuoteRequestMessageCode, body |-> one] : one \in CheckedMassQuoteRequestMessage }
        \cup { [tag |-> QuoteCancelRequestMessageCode, body |-> one] : one \in CheckedQuoteCancelRequestMessage }
        \cup { [tag |-> SecurityDefinitionRequestCreateStrategyMessageCode, body |-> one] : one \in CheckedSecurityDefinitionRequestCreateStrategyMessage }
        \cup { [tag |-> SecurityDefinitionRequestCreateFlexMessageCode, body |-> one] : one \in CheckedSecurityDefinitionRequestCreateFlexMessage }
        \cup { [tag |-> ExecutionReportNewMessageCode, body |-> one] : one \in CheckedExecutionReportNewMessage }
        \cup { [tag |-> ExecutionReportModifyMessageCode, body |-> one] : one \in CheckedExecutionReportModifyMessage }
        \cup { [tag |-> ExecutionReportCancelMessageCode, body |-> one] : one \in CheckedExecutionReportCancelMessage }
        \cup { [tag |-> ExecutionReportRejectMessageCode, body |-> one] : one \in CheckedExecutionReportRejectMessage }
        \cup { [tag |-> ExecutionReportSnapshotMessageCode, body |-> one] : one \in CheckedExecutionReportSnapshotMessage }
        \cup { [tag |-> ExecutionReportTradeMessageCode, body |-> one] : one \in CheckedExecutionReportTradeMessage }
        \cup { [tag |-> QuoteReportMessageCode, body |-> one] : one \in CheckedQuoteReportMessage }
        \cup { [tag |-> NewOrderCrossReportMessageCode, body |-> one] : one \in CheckedNewOrderCrossReportMessage }
        \cup { [tag |-> OrderMassCancelReportMessageCode, body |-> one] : one \in CheckedOrderMassCancelReportMessage }
        \cup { [tag |-> MassQuoteReportMessageCode, body |-> one] : one \in CheckedMassQuoteReportMessage }
        \cup { [tag |-> ResendRequestMessageCode, body |-> one] : one \in CheckedResendRequestMessage }
        \cup { [tag |-> ResendReportMessageCode, body |-> one] : one \in CheckedResendReportMessage }
        \cup { [tag |-> SequenceResetMessageCode, body |-> one] : one \in CheckedSequenceResetMessage }

(***************************************************************************)
(* Simple Open Frame, framed by Message Length                             *)
(***************************************************************************)

SimpleOpenFrame ==
    [ encodingType : Sample(2),
      blockLength  : Sample(2),
      schemaId     : Sample(2),
      version      : Sample(2),
      sequenceId   : Sample(4),
      sendTime     : Sample(8),
      headerFlags  : Sample(1),
      payload      : Payload ]

EncodeSimpleOpenFrameBody(message) ==
    message.encodingType
        \o message.blockLength
        \o EncodeUIntLE(message.payload.tag, 2)
        \o message.schemaId
        \o message.version
        \o message.sequenceId
        \o message.sendTime
        \o message.headerFlags
        \o EncodePayload(message.payload)

(* Message Length counts the bytes it frames, so it is written from them *)
EncodeSimpleOpenFrame(message) ==
    LET body == EncodeSimpleOpenFrameBody(message)
    IN  EncodeUIntLE(Len(body) + 2, 2) \o body

DecodeSimpleOpenFrameBody(bytes) ==
    LET encodingType == ReadBytes(bytes, 2) IN IF ~encodingType.ok THEN Fail ELSE
    LET blockLength == ReadBytes(encodingType.rest, 2) IN IF ~blockLength.ok THEN Fail ELSE
    LET templateId == ReadUIntLE(blockLength.rest, 2) IN IF ~templateId.ok THEN Fail ELSE
    LET schemaId == ReadBytes(templateId.rest, 2) IN IF ~schemaId.ok THEN Fail ELSE
    LET version == ReadBytes(schemaId.rest, 2) IN IF ~version.ok THEN Fail ELSE
    LET sequenceId == ReadBytes(version.rest, 4) IN IF ~sequenceId.ok THEN Fail ELSE
    LET sendTime == ReadBytes(sequenceId.rest, 8) IN IF ~sendTime.ok THEN Fail ELSE
    LET headerFlags == ReadBytes(sendTime.rest, 1) IN IF ~headerFlags.ok THEN Fail ELSE
    LET payload == DecodePayload(templateId.value, headerFlags.rest) IN IF ~payload.ok THEN Fail ELSE
    Ok([ encodingType |-> encodingType.value,
         blockLength  |-> blockLength.value,
         schemaId     |-> schemaId.value,
         version      |-> version.value,
         sequenceId   |-> sequenceId.value,
         sendTime     |-> sendTime.value,
         headerFlags  |-> headerFlags.value,
         payload      |-> payload.value ], payload.rest)

DecodeSimpleOpenFrame(bytes) ==
    LET length == ReadUIntLE(bytes, 2) IN IF ~length.ok THEN Fail ELSE
    LET size == length.value - 2 IN
    IF size < 0 \/ Len(length.rest) < size THEN Fail ELSE
    LET framed == SubSeq(length.rest, 1, size)
        beyond == SubSeq(length.rest, size + 1, Len(length.rest))
        body   == DecodeSimpleOpenFrameBody(framed)
    IN  IF ~body.ok \/ body.rest # << >> THEN Fail ELSE
    Ok(body.value, beyond)

ZeroSimpleOpenFrame ==
    [ encodingType |-> [i \in 1 .. 2 |-> 0],
      blockLength  |-> [i \in 1 .. 2 |-> 0],
      schemaId     |-> [i \in 1 .. 2 |-> 0],
      version      |-> [i \in 1 .. 2 |-> 0],
      sequenceId   |-> [i \in 1 .. 4 |-> 0],
      sendTime     |-> [i \in 1 .. 8 |-> 0],
      headerFlags  |-> [i \in 1 .. 1 |-> 0],
      payload      |-> ZeroPayload ]

(* Simple Open Frame at zero, then each field in turn at the values it is checked at *)
CheckedSimpleOpenFrame ==
    { ZeroSimpleOpenFrame }
        \cup { [ZeroSimpleOpenFrame EXCEPT !.encodingType = one] : one \in Sample(2) }
        \cup { [ZeroSimpleOpenFrame EXCEPT !.blockLength = one] : one \in Sample(2) }
        \cup { [ZeroSimpleOpenFrame EXCEPT !.schemaId = one] : one \in Sample(2) }
        \cup { [ZeroSimpleOpenFrame EXCEPT !.version = one] : one \in Sample(2) }
        \cup { [ZeroSimpleOpenFrame EXCEPT !.sequenceId = one] : one \in Sample(4) }
        \cup { [ZeroSimpleOpenFrame EXCEPT !.sendTime = one] : one \in Sample(8) }
        \cup { [ZeroSimpleOpenFrame EXCEPT !.headerFlags = one] : one \in Sample(1) }
        \cup { [ZeroSimpleOpenFrame EXCEPT !.payload = one] : one \in CheckedPayload }

(* A run of Simple Open Frame, written one after another *)
RECURSIVE EncodeSimpleOpenFrameList(_)
EncodeSimpleOpenFrameList(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeSimpleOpenFrame(Head(messages)) \o EncodeSimpleOpenFrameList(Tail(messages))

(* As many Simple Open Frame as the bytes hold, which is what its payload rule states. *)
(* Each one takes bytes off the reader, so the run ends where the data does. *)
RECURSIVE ReadSimpleOpenFrameAll(_)
ReadSimpleOpenFrameAll(bytes) ==
    IF bytes = << >>
    THEN Ok(<< >>, << >>)
    ELSE LET one == DecodeSimpleOpenFrame(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadSimpleOpenFrameAll(one.rest)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Simple Open Frame of each kind, for the lists that carry them *)
OneSimpleOpenFrame ==
    { [ZeroSimpleOpenFrame EXCEPT !.payload = [tag |-> SimpleOpenFramingHeaderMessageCode, body |-> ZeroSimpleOpenFramingHeaderMessage]],
      [ZeroSimpleOpenFrame EXCEPT !.payload = [tag |-> LogonRequestMessageCode, body |-> ZeroLogonRequestMessage]],
      [ZeroSimpleOpenFrame EXCEPT !.payload = [tag |-> LogonReportMessageCode, body |-> ZeroLogonReportMessage]],
      [ZeroSimpleOpenFrame EXCEPT !.payload = [tag |-> LogoutRequestMessageCode, body |-> ZeroLogoutRequestMessage]],
      [ZeroSimpleOpenFrame EXCEPT !.payload = [tag |-> LogoutReportMessageCode, body |-> ZeroLogoutReportMessage]],
      [ZeroSimpleOpenFrame EXCEPT !.payload = [tag |-> HeartBeatMessageCode, body |-> [empty |-> 0]]],
      [ZeroSimpleOpenFrame EXCEPT !.payload = [tag |-> ErrorMessageCode, body |-> ZeroErrorMessage]],
      [ZeroSimpleOpenFrame EXCEPT !.payload = [tag |-> NewsMessageCode, body |-> ZeroNewsMessage]],
      [ZeroSimpleOpenFrame EXCEPT !.payload = [tag |-> SecurityDefinitionReportStrategyMessageCode, body |-> ZeroSecurityDefinitionReportStrategyMessage]],
      [ZeroSimpleOpenFrame EXCEPT !.payload = [tag |-> SecurityDefinitionReportMessageCode, body |-> ZeroSecurityDefinitionReportMessage]],
      [ZeroSimpleOpenFrame EXCEPT !.payload = [tag |-> SecurityDefinitionRejectMessageCode, body |-> ZeroSecurityDefinitionRejectMessage]],
      [ZeroSimpleOpenFrame EXCEPT !.payload = [tag |-> SecurityDefinitionRequestMessageCode, body |-> ZeroSecurityDefinitionRequestMessage]],
      [ZeroSimpleOpenFrame EXCEPT !.payload = [tag |-> SecurityDefinitionReportProductMessageCode, body |-> ZeroSecurityDefinitionReportProductMessage]],
      [ZeroSimpleOpenFrame EXCEPT !.payload = [tag |-> IpRequestMessageCode, body |-> ZeroIpRequestMessage]],
      [ZeroSimpleOpenFrame EXCEPT !.payload = [tag |-> IpReportMessageCode, body |-> ZeroIpReportMessage]],
      [ZeroSimpleOpenFrame EXCEPT !.payload = [tag |-> TraderLogonRequestMessageCode, body |-> ZeroTraderLogonRequestMessage]],
      [ZeroSimpleOpenFrame EXCEPT !.payload = [tag |-> TraderLogonReportMessageCode, body |-> ZeroTraderLogonReportMessage]],
      [ZeroSimpleOpenFrame EXCEPT !.payload = [tag |-> TraderLogoutRequestMessageCode, body |-> ZeroTraderLogoutRequestMessage]],
      [ZeroSimpleOpenFrame EXCEPT !.payload = [tag |-> TraderLogoutReportMessageCode, body |-> ZeroTraderLogoutReportMessage]],
      [ZeroSimpleOpenFrame EXCEPT !.payload = [tag |-> NewOrderRequestMessageCode, body |-> ZeroNewOrderRequestMessage]],
      [ZeroSimpleOpenFrame EXCEPT !.payload = [tag |-> CancelReplaceRequestMessageCode, body |-> ZeroCancelReplaceRequestMessage]],
      [ZeroSimpleOpenFrame EXCEPT !.payload = [tag |-> CancelRequestMessageCode, body |-> ZeroCancelRequestMessage]],
      [ZeroSimpleOpenFrame EXCEPT !.payload = [tag |-> QuoteRequestMessageCode, body |-> ZeroQuoteRequestMessage]],
      [ZeroSimpleOpenFrame EXCEPT !.payload = [tag |-> NewOrderCrossRequestMessageCode, body |-> ZeroNewOrderCrossRequestMessage]],
      [ZeroSimpleOpenFrame EXCEPT !.payload = [tag |-> OrderMassCancelRequestMessageCode, body |-> ZeroOrderMassCancelRequestMessage]],
      [ZeroSimpleOpenFrame EXCEPT !.payload = [tag |-> MassQuoteRequestMessageCode, body |-> ZeroMassQuoteRequestMessage]],
      [ZeroSimpleOpenFrame EXCEPT !.payload = [tag |-> QuoteCancelRequestMessageCode, body |-> ZeroQuoteCancelRequestMessage]],
      [ZeroSimpleOpenFrame EXCEPT !.payload = [tag |-> SecurityDefinitionRequestCreateStrategyMessageCode, body |-> ZeroSecurityDefinitionRequestCreateStrategyMessage]],
      [ZeroSimpleOpenFrame EXCEPT !.payload = [tag |-> SecurityDefinitionRequestCreateFlexMessageCode, body |-> ZeroSecurityDefinitionRequestCreateFlexMessage]],
      [ZeroSimpleOpenFrame EXCEPT !.payload = [tag |-> ExecutionReportNewMessageCode, body |-> ZeroExecutionReportNewMessage]],
      [ZeroSimpleOpenFrame EXCEPT !.payload = [tag |-> ExecutionReportModifyMessageCode, body |-> ZeroExecutionReportModifyMessage]],
      [ZeroSimpleOpenFrame EXCEPT !.payload = [tag |-> ExecutionReportCancelMessageCode, body |-> ZeroExecutionReportCancelMessage]],
      [ZeroSimpleOpenFrame EXCEPT !.payload = [tag |-> ExecutionReportRejectMessageCode, body |-> ZeroExecutionReportRejectMessage]],
      [ZeroSimpleOpenFrame EXCEPT !.payload = [tag |-> ExecutionReportSnapshotMessageCode, body |-> ZeroExecutionReportSnapshotMessage]],
      [ZeroSimpleOpenFrame EXCEPT !.payload = [tag |-> ExecutionReportTradeMessageCode, body |-> ZeroExecutionReportTradeMessage]],
      [ZeroSimpleOpenFrame EXCEPT !.payload = [tag |-> QuoteReportMessageCode, body |-> ZeroQuoteReportMessage]],
      [ZeroSimpleOpenFrame EXCEPT !.payload = [tag |-> NewOrderCrossReportMessageCode, body |-> ZeroNewOrderCrossReportMessage]],
      [ZeroSimpleOpenFrame EXCEPT !.payload = [tag |-> OrderMassCancelReportMessageCode, body |-> ZeroOrderMassCancelReportMessage]],
      [ZeroSimpleOpenFrame EXCEPT !.payload = [tag |-> MassQuoteReportMessageCode, body |-> ZeroMassQuoteReportMessage]],
      [ZeroSimpleOpenFrame EXCEPT !.payload = [tag |-> ResendRequestMessageCode, body |-> ZeroResendRequestMessage]],
      [ZeroSimpleOpenFrame EXCEPT !.payload = [tag |-> ResendReportMessageCode, body |-> ZeroResendReportMessage]],
      [ZeroSimpleOpenFrame EXCEPT !.payload = [tag |-> SequenceResetMessageCode, body |-> ZeroSequenceResetMessage]] }

(***************************************************************************)
(* Packet                                                                  *)
(***************************************************************************)

Packet ==
    [ simpleOpenFrame : SampleLists(OneSimpleOpenFrame) ]

EncodePacket(message) ==
    EncodeSimpleOpenFrameList(message.simpleOpenFrame)

DecodePacket(bytes) ==
    LET simpleOpenFrame == ReadSimpleOpenFrameAll(bytes) IN IF ~simpleOpenFrame.ok THEN Fail ELSE
    Ok([ simpleOpenFrame |-> simpleOpenFrame.value ], simpleOpenFrame.rest)

ZeroPacket ==
    [ simpleOpenFrame |-> << >> ]

(* Packet at zero, then each field in turn at the values it is checked at *)
CheckedPacket ==
    { ZeroPacket }
        \cup { [ZeroPacket EXCEPT !.simpleOpenFrame = one] : one \in SampleLists(OneSimpleOpenFrame) }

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

(* Every Framing Header decodes back to what was encoded, and leaves nothing over *)
RoundTripFramingHeader ==
    \A message \in CheckedFramingHeader :
        LET read == DecodeFramingHeader(EncodeFramingHeader(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Simple Open Framing Header Message decodes back to what was encoded, and leaves nothing over *)
RoundTripSimpleOpenFramingHeaderMessage ==
    \A message \in CheckedSimpleOpenFramingHeaderMessage :
        LET read == DecodeSimpleOpenFramingHeaderMessage(EncodeSimpleOpenFramingHeaderMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Logon Request Message decodes back to what was encoded, and leaves nothing over *)
RoundTripLogonRequestMessage ==
    \A message \in CheckedLogonRequestMessage :
        LET read == DecodeLogonRequestMessage(EncodeLogonRequestMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Logon Report Message decodes back to what was encoded, and leaves nothing over *)
RoundTripLogonReportMessage ==
    \A message \in CheckedLogonReportMessage :
        LET read == DecodeLogonReportMessage(EncodeLogonReportMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Logout Request Message decodes back to what was encoded, and leaves nothing over *)
RoundTripLogoutRequestMessage ==
    \A message \in CheckedLogoutRequestMessage :
        LET read == DecodeLogoutRequestMessage(EncodeLogoutRequestMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Logout Report Message decodes back to what was encoded, and leaves nothing over *)
RoundTripLogoutReportMessage ==
    \A message \in CheckedLogoutReportMessage :
        LET read == DecodeLogoutReportMessage(EncodeLogoutReportMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Error Message decodes back to what was encoded, and leaves nothing over *)
RoundTripErrorMessage ==
    \A message \in CheckedErrorMessage :
        LET read == DecodeErrorMessage(EncodeErrorMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Text var String 16 Null decodes back to what was encoded, and leaves nothing over *)
RoundTripTextVarString16Null ==
    \A message \in CheckedTextVarString16Null :
        LET read == DecodeTextVarString16Null(EncodeTextVarString16Null(message))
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

(* Every Block Details Group decodes back to what was encoded, and leaves nothing over *)
RoundTripBlockDetailsGroup ==
    \A message \in CheckedBlockDetailsGroup :
        LET read == DecodeBlockDetailsGroup(EncodeBlockDetailsGroup(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Block Details Groups decodes back to what was encoded, and leaves nothing over *)
RoundTripBlockDetailsGroups ==
    \A message \in CheckedBlockDetailsGroups :
        LET read == DecodeBlockDetailsGroups(EncodeBlockDetailsGroups(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Security Alt Id Group decodes back to what was encoded, and leaves nothing over *)
RoundTripSecurityAltIdGroup ==
    \A message \in CheckedSecurityAltIdGroup :
        LET read == DecodeSecurityAltIdGroup(EncodeSecurityAltIdGroup(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Security Alt Id Groups decodes back to what was encoded, and leaves nothing over *)
RoundTripSecurityAltIdGroups ==
    \A message \in CheckedSecurityAltIdGroups :
        LET read == DecodeSecurityAltIdGroups(EncodeSecurityAltIdGroups(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Report Strategy Legs Group decodes back to what was encoded, and leaves nothing over *)
RoundTripReportStrategyLegsGroup ==
    \A message \in CheckedReportStrategyLegsGroup :
        LET read == DecodeReportStrategyLegsGroup(EncodeReportStrategyLegsGroup(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Report Strategy Legs Groups decodes back to what was encoded, and leaves nothing over *)
RoundTripReportStrategyLegsGroups ==
    \A message \in CheckedReportStrategyLegsGroups :
        LET read == DecodeReportStrategyLegsGroups(EncodeReportStrategyLegsGroups(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Security Id decodes back to what was encoded, and leaves nothing over *)
RoundTripSecurityId ==
    \A message \in CheckedSecurityId :
        LET read == DecodeSecurityId(EncodeSecurityId(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Unit Of Measure decodes back to what was encoded, and leaves nothing over *)
RoundTripUnitOfMeasure ==
    \A message \in CheckedUnitOfMeasure :
        LET read == DecodeUnitOfMeasure(EncodeUnitOfMeasure(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Price Denomination decodes back to what was encoded, and leaves nothing over *)
RoundTripPriceDenomination ==
    \A message \in CheckedPriceDenomination :
        LET read == DecodePriceDenomination(EncodePriceDenomination(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Cleared Alias decodes back to what was encoded, and leaves nothing over *)
RoundTripClearedAlias ==
    \A message \in CheckedClearedAlias :
        LET read == DecodeClearedAlias(EncodeClearedAlias(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Security Desc decodes back to what was encoded, and leaves nothing over *)
RoundTripSecurityDesc ==
    \A message \in CheckedSecurityDesc :
        LET read == DecodeSecurityDesc(EncodeSecurityDesc(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Price Unit decodes back to what was encoded, and leaves nothing over *)
RoundTripPriceUnit ==
    \A message \in CheckedPriceUnit :
        LET read == DecodePriceUnit(EncodePriceUnit(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Strip Name decodes back to what was encoded, and leaves nothing over *)
RoundTripStripName ==
    \A message \in CheckedStripName :
        LET read == DecodeStripName(EncodeStripName(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Hub Name decodes back to what was encoded, and leaves nothing over *)
RoundTripHubName ==
    \A message \in CheckedHubName :
        LET read == DecodeHubName(EncodeHubName(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Hub Alias decodes back to what was encoded, and leaves nothing over *)
RoundTripHubAlias ==
    \A message \in CheckedHubAlias :
        LET read == DecodeHubAlias(EncodeHubAlias(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Security Exchange decodes back to what was encoded, and leaves nothing over *)
RoundTripSecurityExchange ==
    \A message \in CheckedSecurityExchange :
        LET read == DecodeSecurityExchange(EncodeSecurityExchange(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Strategy Security Id decodes back to what was encoded, and leaves nothing over *)
RoundTripStrategySecurityId ==
    \A message \in CheckedStrategySecurityId :
        LET read == DecodeStrategySecurityId(EncodeStrategySecurityId(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Physical Code decodes back to what was encoded, and leaves nothing over *)
RoundTripPhysicalCode ==
    \A message \in CheckedPhysicalCode :
        LET read == DecodePhysicalCode(EncodePhysicalCode(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Security Definition Report Strategy Message decodes back to what was encoded, and leaves nothing over *)
RoundTripSecurityDefinitionReportStrategyMessage ==
    \A message \in CheckedSecurityDefinitionReportStrategyMessage :
        LET read == DecodeSecurityDefinitionReportStrategyMessage(EncodeSecurityDefinitionReportStrategyMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Block Details Group decodes back to what was encoded, and leaves nothing over *)
RoundTripBlockDetailsGroup2 ==
    \A message \in CheckedBlockDetailsGroup2 :
        LET read == DecodeBlockDetailsGroup2(EncodeBlockDetailsGroup2(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Block Details Groups decodes back to what was encoded, and leaves nothing over *)
RoundTripBlockDetailsGroups2 ==
    \A message \in CheckedBlockDetailsGroups2 :
        LET read == DecodeBlockDetailsGroups2(EncodeBlockDetailsGroups2(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Security Alt Id Group decodes back to what was encoded, and leaves nothing over *)
RoundTripSecurityAltIdGroup2 ==
    \A message \in CheckedSecurityAltIdGroup2 :
        LET read == DecodeSecurityAltIdGroup2(EncodeSecurityAltIdGroup2(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Security Alt Id Groups decodes back to what was encoded, and leaves nothing over *)
RoundTripSecurityAltIdGroups2 ==
    \A message \in CheckedSecurityAltIdGroups2 :
        LET read == DecodeSecurityAltIdGroups2(EncodeSecurityAltIdGroups2(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Security Id decodes back to what was encoded, and leaves nothing over *)
RoundTripSecurityId2 ==
    \A message \in CheckedSecurityId2 :
        LET read == DecodeSecurityId2(EncodeSecurityId2(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Unit Of Measure decodes back to what was encoded, and leaves nothing over *)
RoundTripUnitOfMeasure2 ==
    \A message \in CheckedUnitOfMeasure2 :
        LET read == DecodeUnitOfMeasure2(EncodeUnitOfMeasure2(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Price Denomination decodes back to what was encoded, and leaves nothing over *)
RoundTripPriceDenomination2 ==
    \A message \in CheckedPriceDenomination2 :
        LET read == DecodePriceDenomination2(EncodePriceDenomination2(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Cleared Alias decodes back to what was encoded, and leaves nothing over *)
RoundTripClearedAlias2 ==
    \A message \in CheckedClearedAlias2 :
        LET read == DecodeClearedAlias2(EncodeClearedAlias2(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Security Desc decodes back to what was encoded, and leaves nothing over *)
RoundTripSecurityDesc2 ==
    \A message \in CheckedSecurityDesc2 :
        LET read == DecodeSecurityDesc2(EncodeSecurityDesc2(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Price Unit decodes back to what was encoded, and leaves nothing over *)
RoundTripPriceUnit2 ==
    \A message \in CheckedPriceUnit2 :
        LET read == DecodePriceUnit2(EncodePriceUnit2(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Strip Name decodes back to what was encoded, and leaves nothing over *)
RoundTripStripName2 ==
    \A message \in CheckedStripName2 :
        LET read == DecodeStripName2(EncodeStripName2(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Hub Name decodes back to what was encoded, and leaves nothing over *)
RoundTripHubName2 ==
    \A message \in CheckedHubName2 :
        LET read == DecodeHubName2(EncodeHubName2(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Hub Alias decodes back to what was encoded, and leaves nothing over *)
RoundTripHubAlias2 ==
    \A message \in CheckedHubAlias2 :
        LET read == DecodeHubAlias2(EncodeHubAlias2(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Security Exchange decodes back to what was encoded, and leaves nothing over *)
RoundTripSecurityExchange2 ==
    \A message \in CheckedSecurityExchange2 :
        LET read == DecodeSecurityExchange2(EncodeSecurityExchange2(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Physical Code decodes back to what was encoded, and leaves nothing over *)
RoundTripPhysicalCode2 ==
    \A message \in CheckedPhysicalCode2 :
        LET read == DecodePhysicalCode2(EncodePhysicalCode2(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Home Exchange decodes back to what was encoded, and leaves nothing over *)
RoundTripHomeExchange ==
    \A message \in CheckedHomeExchange :
        LET read == DecodeHomeExchange(EncodeHomeExchange(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Security Definition Report Message decodes back to what was encoded, and leaves nothing over *)
RoundTripSecurityDefinitionReportMessage ==
    \A message \in CheckedSecurityDefinitionReportMessage :
        LET read == DecodeSecurityDefinitionReportMessage(EncodeSecurityDefinitionReportMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Security Definition Reject Message decodes back to what was encoded, and leaves nothing over *)
RoundTripSecurityDefinitionRejectMessage ==
    \A message \in CheckedSecurityDefinitionRejectMessage :
        LET read == DecodeSecurityDefinitionRejectMessage(EncodeSecurityDefinitionRejectMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Security Definition Request Message decodes back to what was encoded, and leaves nothing over *)
RoundTripSecurityDefinitionRequestMessage ==
    \A message \in CheckedSecurityDefinitionRequestMessage :
        LET read == DecodeSecurityDefinitionRequestMessage(EncodeSecurityDefinitionRequestMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Product Name decodes back to what was encoded, and leaves nothing over *)
RoundTripProductName ==
    \A message \in CheckedProductName :
        LET read == DecodeProductName(EncodeProductName(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Product Desc decodes back to what was encoded, and leaves nothing over *)
RoundTripProductDesc ==
    \A message \in CheckedProductDesc :
        LET read == DecodeProductDesc(EncodeProductDesc(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Product Group decodes back to what was encoded, and leaves nothing over *)
RoundTripProductGroup ==
    \A message \in CheckedProductGroup :
        LET read == DecodeProductGroup(EncodeProductGroup(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Security Definition Report Product Message decodes back to what was encoded, and leaves nothing over *)
RoundTripSecurityDefinitionReportProductMessage ==
    \A message \in CheckedSecurityDefinitionReportProductMessage :
        LET read == DecodeSecurityDefinitionReportProductMessage(EncodeSecurityDefinitionReportProductMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Ip Request Users Group decodes back to what was encoded, and leaves nothing over *)
RoundTripIpRequestUsersGroup ==
    \A message \in CheckedIpRequestUsersGroup :
        LET read == DecodeIpRequestUsersGroup(EncodeIpRequestUsersGroup(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Ip Request Users Groups decodes back to what was encoded, and leaves nothing over *)
RoundTripIpRequestUsersGroups ==
    \A message \in CheckedIpRequestUsersGroups :
        LET read == DecodeIpRequestUsersGroups(EncodeIpRequestUsersGroups(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Ip Request Message decodes back to what was encoded, and leaves nothing over *)
RoundTripIpRequestMessage ==
    \A message \in CheckedIpRequestMessage :
        LET read == DecodeIpRequestMessage(EncodeIpRequestMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Ip Report Users Group decodes back to what was encoded, and leaves nothing over *)
RoundTripIpReportUsersGroup ==
    \A message \in CheckedIpReportUsersGroup :
        LET read == DecodeIpReportUsersGroup(EncodeIpReportUsersGroup(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Ip Report Users Groups decodes back to what was encoded, and leaves nothing over *)
RoundTripIpReportUsersGroups ==
    \A message \in CheckedIpReportUsersGroups :
        LET read == DecodeIpReportUsersGroups(EncodeIpReportUsersGroups(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Ip Report Message decodes back to what was encoded, and leaves nothing over *)
RoundTripIpReportMessage ==
    \A message \in CheckedIpReportMessage :
        LET read == DecodeIpReportMessage(EncodeIpReportMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Trader Logon Request Message decodes back to what was encoded, and leaves nothing over *)
RoundTripTraderLogonRequestMessage ==
    \A message \in CheckedTraderLogonRequestMessage :
        LET read == DecodeTraderLogonRequestMessage(EncodeTraderLogonRequestMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Trader Logon Report Message decodes back to what was encoded, and leaves nothing over *)
RoundTripTraderLogonReportMessage ==
    \A message \in CheckedTraderLogonReportMessage :
        LET read == DecodeTraderLogonReportMessage(EncodeTraderLogonReportMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Trader Logout Request Message decodes back to what was encoded, and leaves nothing over *)
RoundTripTraderLogoutRequestMessage ==
    \A message \in CheckedTraderLogoutRequestMessage :
        LET read == DecodeTraderLogoutRequestMessage(EncodeTraderLogoutRequestMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Trader Logout Report Message decodes back to what was encoded, and leaves nothing over *)
RoundTripTraderLogoutReportMessage ==
    \A message \in CheckedTraderLogoutReportMessage :
        LET read == DecodeTraderLogoutReportMessage(EncodeTraderLogoutReportMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every New Order Request Message decodes back to what was encoded, and leaves nothing over *)
RoundTripNewOrderRequestMessage ==
    \A message \in CheckedNewOrderRequestMessage :
        LET read == DecodeNewOrderRequestMessage(EncodeNewOrderRequestMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Cancel Replace Request Message decodes back to what was encoded, and leaves nothing over *)
RoundTripCancelReplaceRequestMessage ==
    \A message \in CheckedCancelReplaceRequestMessage :
        LET read == DecodeCancelReplaceRequestMessage(EncodeCancelReplaceRequestMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Cancel Request Message decodes back to what was encoded, and leaves nothing over *)
RoundTripCancelRequestMessage ==
    \A message \in CheckedCancelRequestMessage :
        LET read == DecodeCancelRequestMessage(EncodeCancelRequestMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Quote Request Message decodes back to what was encoded, and leaves nothing over *)
RoundTripQuoteRequestMessage ==
    \A message \in CheckedQuoteRequestMessage :
        LET read == DecodeQuoteRequestMessage(EncodeQuoteRequestMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Cross Sides Group decodes back to what was encoded, and leaves nothing over *)
RoundTripCrossSidesGroup ==
    \A message \in CheckedCrossSidesGroup :
        LET read == DecodeCrossSidesGroup(EncodeCrossSidesGroup(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Cross Sides Groups decodes back to what was encoded, and leaves nothing over *)
RoundTripCrossSidesGroups ==
    \A message \in CheckedCrossSidesGroups :
        LET read == DecodeCrossSidesGroups(EncodeCrossSidesGroups(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Cross Legs Group decodes back to what was encoded, and leaves nothing over *)
RoundTripCrossLegsGroup ==
    \A message \in CheckedCrossLegsGroup :
        LET read == DecodeCrossLegsGroup(EncodeCrossLegsGroup(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Cross Legs Groups decodes back to what was encoded, and leaves nothing over *)
RoundTripCrossLegsGroups ==
    \A message \in CheckedCrossLegsGroups :
        LET read == DecodeCrossLegsGroups(EncodeCrossLegsGroups(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every New Order Cross Request Message decodes back to what was encoded, and leaves nothing over *)
RoundTripNewOrderCrossRequestMessage ==
    \A message \in CheckedNewOrderCrossRequestMessage :
        LET read == DecodeNewOrderCrossRequestMessage(EncodeNewOrderCrossRequestMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Order Mass Cancel Request Message decodes back to what was encoded, and leaves nothing over *)
RoundTripOrderMassCancelRequestMessage ==
    \A message \in CheckedOrderMassCancelRequestMessage :
        LET read == DecodeOrderMassCancelRequestMessage(EncodeOrderMassCancelRequestMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Request Quote Sets Group decodes back to what was encoded, and leaves nothing over *)
RoundTripRequestQuoteSetsGroup ==
    \A message \in CheckedRequestQuoteSetsGroup :
        LET read == DecodeRequestQuoteSetsGroup(EncodeRequestQuoteSetsGroup(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Request Quote Sets Groups decodes back to what was encoded, and leaves nothing over *)
RoundTripRequestQuoteSetsGroups ==
    \A message \in CheckedRequestQuoteSetsGroups :
        LET read == DecodeRequestQuoteSetsGroups(EncodeRequestQuoteSetsGroups(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Mass Quote Request Message decodes back to what was encoded, and leaves nothing over *)
RoundTripMassQuoteRequestMessage ==
    \A message \in CheckedMassQuoteRequestMessage :
        LET read == DecodeMassQuoteRequestMessage(EncodeMassQuoteRequestMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Quote Entries Group decodes back to what was encoded, and leaves nothing over *)
RoundTripQuoteEntriesGroup ==
    \A message \in CheckedQuoteEntriesGroup :
        LET read == DecodeQuoteEntriesGroup(EncodeQuoteEntriesGroup(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Quote Entries Groups decodes back to what was encoded, and leaves nothing over *)
RoundTripQuoteEntriesGroups ==
    \A message \in CheckedQuoteEntriesGroups :
        LET read == DecodeQuoteEntriesGroups(EncodeQuoteEntriesGroups(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Quote Cancel Request Message decodes back to what was encoded, and leaves nothing over *)
RoundTripQuoteCancelRequestMessage ==
    \A message \in CheckedQuoteCancelRequestMessage :
        LET read == DecodeQuoteCancelRequestMessage(EncodeQuoteCancelRequestMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Create Strategy Legs Group decodes back to what was encoded, and leaves nothing over *)
RoundTripCreateStrategyLegsGroup ==
    \A message \in CheckedCreateStrategyLegsGroup :
        LET read == DecodeCreateStrategyLegsGroup(EncodeCreateStrategyLegsGroup(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Create Strategy Legs Groups decodes back to what was encoded, and leaves nothing over *)
RoundTripCreateStrategyLegsGroups ==
    \A message \in CheckedCreateStrategyLegsGroups :
        LET read == DecodeCreateStrategyLegsGroups(EncodeCreateStrategyLegsGroups(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Security Definition Request Create Strategy Message decodes back to what was encoded, and leaves nothing over *)
RoundTripSecurityDefinitionRequestCreateStrategyMessage ==
    \A message \in CheckedSecurityDefinitionRequestCreateStrategyMessage :
        LET read == DecodeSecurityDefinitionRequestCreateStrategyMessage(EncodeSecurityDefinitionRequestCreateStrategyMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Security Definition Request Create Flex Message decodes back to what was encoded, and leaves nothing over *)
RoundTripSecurityDefinitionRequestCreateFlexMessage ==
    \A message \in CheckedSecurityDefinitionRequestCreateFlexMessage :
        LET read == DecodeSecurityDefinitionRequestCreateFlexMessage(EncodeSecurityDefinitionRequestCreateFlexMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Exec Id order Exec Id decodes back to what was encoded, and leaves nothing over *)
RoundTripExecIdOrderExecId ==
    \A message \in CheckedExecIdOrderExecId :
        LET read == DecodeExecIdOrderExecId(EncodeExecIdOrderExecId(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Orig Order Id decodes back to what was encoded, and leaves nothing over *)
RoundTripOrigOrderId ==
    \A message \in CheckedOrigOrderId :
        LET read == DecodeOrigOrderId(EncodeOrigOrderId(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Execution Report New Message decodes back to what was encoded, and leaves nothing over *)
RoundTripExecutionReportNewMessage ==
    \A message \in CheckedExecutionReportNewMessage :
        LET read == DecodeExecutionReportNewMessage(EncodeExecutionReportNewMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Exec Id order Exec Id decodes back to what was encoded, and leaves nothing over *)
RoundTripExecIdOrderExecId2 ==
    \A message \in CheckedExecIdOrderExecId2 :
        LET read == DecodeExecIdOrderExecId2(EncodeExecIdOrderExecId2(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Orig Order Id decodes back to what was encoded, and leaves nothing over *)
RoundTripOrigOrderId2 ==
    \A message \in CheckedOrigOrderId2 :
        LET read == DecodeOrigOrderId2(EncodeOrigOrderId2(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Execution Report Modify Message decodes back to what was encoded, and leaves nothing over *)
RoundTripExecutionReportModifyMessage ==
    \A message \in CheckedExecutionReportModifyMessage :
        LET read == DecodeExecutionReportModifyMessage(EncodeExecutionReportModifyMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Exec Id order Exec Id decodes back to what was encoded, and leaves nothing over *)
RoundTripExecIdOrderExecId3 ==
    \A message \in CheckedExecIdOrderExecId3 :
        LET read == DecodeExecIdOrderExecId3(EncodeExecIdOrderExecId3(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Orig Order Id decodes back to what was encoded, and leaves nothing over *)
RoundTripOrigOrderId3 ==
    \A message \in CheckedOrigOrderId3 :
        LET read == DecodeOrigOrderId3(EncodeOrigOrderId3(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Execution Report Cancel Message decodes back to what was encoded, and leaves nothing over *)
RoundTripExecutionReportCancelMessage ==
    \A message \in CheckedExecutionReportCancelMessage :
        LET read == DecodeExecutionReportCancelMessage(EncodeExecutionReportCancelMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Exec Id order Exec Id decodes back to what was encoded, and leaves nothing over *)
RoundTripExecIdOrderExecId4 ==
    \A message \in CheckedExecIdOrderExecId4 :
        LET read == DecodeExecIdOrderExecId4(EncodeExecIdOrderExecId4(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Orig Order Id decodes back to what was encoded, and leaves nothing over *)
RoundTripOrigOrderId4 ==
    \A message \in CheckedOrigOrderId4 :
        LET read == DecodeOrigOrderId4(EncodeOrigOrderId4(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Execution Report Reject Message decodes back to what was encoded, and leaves nothing over *)
RoundTripExecutionReportRejectMessage ==
    \A message \in CheckedExecutionReportRejectMessage :
        LET read == DecodeExecutionReportRejectMessage(EncodeExecutionReportRejectMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Exec Id order Exec Id decodes back to what was encoded, and leaves nothing over *)
RoundTripExecIdOrderExecId5 ==
    \A message \in CheckedExecIdOrderExecId5 :
        LET read == DecodeExecIdOrderExecId5(EncodeExecIdOrderExecId5(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Orig Order Id decodes back to what was encoded, and leaves nothing over *)
RoundTripOrigOrderId5 ==
    \A message \in CheckedOrigOrderId5 :
        LET read == DecodeOrigOrderId5(EncodeOrigOrderId5(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Execution Report Snapshot Message decodes back to what was encoded, and leaves nothing over *)
RoundTripExecutionReportSnapshotMessage ==
    \A message \in CheckedExecutionReportSnapshotMessage :
        LET read == DecodeExecutionReportSnapshotMessage(EncodeExecutionReportSnapshotMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Orig Order Id decodes back to what was encoded, and leaves nothing over *)
RoundTripOrigOrderId6 ==
    \A message \in CheckedOrigOrderId6 :
        LET read == DecodeOrigOrderId6(EncodeOrigOrderId6(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Execution Report Trade Message decodes back to what was encoded, and leaves nothing over *)
RoundTripExecutionReportTradeMessage ==
    \A message \in CheckedExecutionReportTradeMessage :
        LET read == DecodeExecutionReportTradeMessage(EncodeExecutionReportTradeMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Quote Report Message decodes back to what was encoded, and leaves nothing over *)
RoundTripQuoteReportMessage ==
    \A message \in CheckedQuoteReportMessage :
        LET read == DecodeQuoteReportMessage(EncodeQuoteReportMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every New Order Cross Report Message decodes back to what was encoded, and leaves nothing over *)
RoundTripNewOrderCrossReportMessage ==
    \A message \in CheckedNewOrderCrossReportMessage :
        LET read == DecodeNewOrderCrossReportMessage(EncodeNewOrderCrossReportMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Order Mass Cancel Report Message decodes back to what was encoded, and leaves nothing over *)
RoundTripOrderMassCancelReportMessage ==
    \A message \in CheckedOrderMassCancelReportMessage :
        LET read == DecodeOrderMassCancelReportMessage(EncodeOrderMassCancelReportMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Report Quote Sets Group decodes back to what was encoded, and leaves nothing over *)
RoundTripReportQuoteSetsGroup ==
    \A message \in CheckedReportQuoteSetsGroup :
        LET read == DecodeReportQuoteSetsGroup(EncodeReportQuoteSetsGroup(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Report Quote Sets Groups decodes back to what was encoded, and leaves nothing over *)
RoundTripReportQuoteSetsGroups ==
    \A message \in CheckedReportQuoteSetsGroups :
        LET read == DecodeReportQuoteSetsGroups(EncodeReportQuoteSetsGroups(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Mass Quote Report Message decodes back to what was encoded, and leaves nothing over *)
RoundTripMassQuoteReportMessage ==
    \A message \in CheckedMassQuoteReportMessage :
        LET read == DecodeMassQuoteReportMessage(EncodeMassQuoteReportMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Resend Request Message decodes back to what was encoded, and leaves nothing over *)
RoundTripResendRequestMessage ==
    \A message \in CheckedResendRequestMessage :
        LET read == DecodeResendRequestMessage(EncodeResendRequestMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Resend Report Message decodes back to what was encoded, and leaves nothing over *)
RoundTripResendReportMessage ==
    \A message \in CheckedResendReportMessage :
        LET read == DecodeResendReportMessage(EncodeResendReportMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Sequence Reset Message decodes back to what was encoded, and leaves nothing over *)
RoundTripSequenceResetMessage ==
    \A message \in CheckedSequenceResetMessage :
        LET read == DecodeSequenceResetMessage(EncodeSequenceResetMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Simple Open Frame decodes back to what was encoded, and leaves nothing over *)
RoundTripSimpleOpenFrame ==
    \A message \in CheckedSimpleOpenFrame :
        LET read == DecodeSimpleOpenFrame(EncodeSimpleOpenFrame(message))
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

(* A Payload is selected by the Template Id it is written under *)
SelectsPayload ==
    \A message \in CheckedPayload :
        LET sent == EncodePayload(message)
            read == DecodePayload(message.tag, sent)
        IN  read.ok /\ read.value.tag = message.tag

(* Message Length is written from the bytes it frames *)
FramesSimpleOpenFrame ==
    \A message \in CheckedSimpleOpenFrame :
        LET bytes == EncodeSimpleOpenFrame(message)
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

(* Framing Header laid out: what each field holds, and the bytes the model sends it as *)
LaidFramingHeader ==
    << [ value |-> [ messageLength |-> Placed(1, 2),
                     encodingType  |-> Placed(3, 2) ],
         sent  |-> Placed(1, 4) ] >>

(* Framing Header writes every byte where the model places it, and reads it from there *)
LayoutFramingHeader ==
    \A at \in DOMAIN LaidFramingHeader :
        LET laid == LaidFramingHeader[at]
            read == DecodeFramingHeader(laid.sent)
        IN  /\ EncodeFramingHeader(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Simple Open Framing Header Message laid out: what each field holds, and the bytes the model sends it as *)
LaidSimpleOpenFramingHeaderMessage ==
    << [ value |-> [ framingHeader |-> LaidFramingHeader[1].value ],
         sent  |-> LaidFramingHeader[1].sent ] >>

(* Simple Open Framing Header Message writes every byte where the model places it, and reads it from there *)
LayoutSimpleOpenFramingHeaderMessage ==
    \A at \in DOMAIN LaidSimpleOpenFramingHeaderMessage :
        LET laid == LaidSimpleOpenFramingHeaderMessage[at]
            read == DecodeSimpleOpenFramingHeaderMessage(laid.sent)
        IN  /\ EncodeSimpleOpenFramingHeaderMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Logon Request Message laid out: what each field holds, and the bytes the model sends it as *)
LaidLogonRequestMessage ==
    << [ value |-> [ userId             |-> Placed(1, 20),
                     clientId           |-> Placed(21, 4),
                     heartBeatInterval  |-> Placed(25, 2),
                     applicationName    |-> Placed(27, 30),
                     applicationVersion |-> Placed(57, 50),
                     applicationVendor  |-> Placed(107, 30),
                     rawData            |-> Placed(137, 50),
                     ipSessionToken     |-> Placed(187, 50) ],
         sent  |-> Placed(1, 236) ] >>

(* Logon Request Message writes every byte where the model places it, and reads it from there *)
LayoutLogonRequestMessage ==
    \A at \in DOMAIN LaidLogonRequestMessage :
        LET laid == LaidLogonRequestMessage[at]
            read == DecodeLogonRequestMessage(laid.sent)
        IN  /\ EncodeLogonRequestMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Logon Report Message laid out: what each field holds, and the bytes the model sends it as *)
LaidLogonReportMessage ==
    << [ value |-> [ userId            |-> Placed(1, 20),
                     heartBeatInterval |-> Placed(21, 2),
                     severityLevel     |-> Placed(23, 1),
                     exchangeCode      |-> Placed(24, 4),
                     text              |-> Placed(28, 100) ],
         sent  |-> Placed(1, 127) ] >>

(* Logon Report Message writes every byte where the model places it, and reads it from there *)
LayoutLogonReportMessage ==
    \A at \in DOMAIN LaidLogonReportMessage :
        LET laid == LaidLogonReportMessage[at]
            read == DecodeLogonReportMessage(laid.sent)
        IN  /\ EncodeLogonReportMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Logout Request Message laid out: what each field holds, and the bytes the model sends it as *)
LaidLogoutRequestMessage ==
    << [ value |-> [ userId |-> Placed(1, 20) ],
         sent  |-> Placed(1, 20) ] >>

(* Logout Request Message writes every byte where the model places it, and reads it from there *)
LayoutLogoutRequestMessage ==
    \A at \in DOMAIN LaidLogoutRequestMessage :
        LET laid == LaidLogoutRequestMessage[at]
            read == DecodeLogoutRequestMessage(laid.sent)
        IN  /\ EncodeLogoutRequestMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Logout Report Message laid out: what each field holds, and the bytes the model sends it as *)
LaidLogoutReportMessage ==
    << [ value |-> [ userId       |-> Placed(1, 20),
                     exchangeCode |-> Placed(21, 4),
                     text         |-> Placed(25, 100) ],
         sent  |-> Placed(1, 124) ] >>

(* Logout Report Message writes every byte where the model places it, and reads it from there *)
LayoutLogoutReportMessage ==
    \A at \in DOMAIN LaidLogoutReportMessage :
        LET laid == LaidLogoutReportMessage[at]
            read == DecodeLogoutReportMessage(laid.sent)
        IN  /\ EncodeLogoutReportMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Error Message laid out: what each field holds, and the bytes the model sends it as *)
LaidErrorMessage ==
    << [ value |-> [ refSequenceId          |-> Placed(1, 4),
                     severityLevel          |-> Placed(5, 1),
                     supportedSchemaVersion |-> Placed(6, 20),
                     exchangeCode           |-> Placed(26, 4),
                     text                   |-> Placed(30, 100) ],
         sent  |-> Placed(1, 129) ] >>

(* Error Message writes every byte where the model places it, and reads it from there *)
LayoutErrorMessage ==
    \A at \in DOMAIN LaidErrorMessage :
        LET laid == LaidErrorMessage[at]
            read == DecodeErrorMessage(laid.sent)
        IN  /\ EncodeErrorMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Text var String 16 Null laid out: what each field holds, and the bytes the model sends it as *)
LaidTextVarString16Null ==
    << [ value |-> [ textData |-> Placed(3, 3) ],
         sent  |-> <<3, 0>> \o Placed(3, 3) ] >>

(* Text var String 16 Null writes every byte where the model places it, and reads it from there *)
LayoutTextVarString16Null ==
    \A at \in DOMAIN LaidTextVarString16Null :
        LET laid == LaidTextVarString16Null[at]
            read == DecodeTextVarString16Null(laid.sent)
        IN  /\ EncodeTextVarString16Null(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* News Message laid out: what each field holds, and the bytes the model sends it as *)
LaidNewsMessage ==
    << [ value |-> [ userId              |-> Placed(1, 20),
                     exchangeCode        |-> Placed(21, 4),
                     textVarString16Null |-> LaidTextVarString16Null[1].value ],
         sent  |-> Placed(1, 24) \o LaidTextVarString16Null[1].sent ] >>

(* News Message writes every byte where the model places it, and reads it from there *)
LayoutNewsMessage ==
    \A at \in DOMAIN LaidNewsMessage :
        LET laid == LaidNewsMessage[at]
            read == DecodeNewsMessage(laid.sent)
        IN  /\ EncodeNewsMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Block Details Group laid out: what each field holds, and the bytes the model sends it as *)
LaidBlockDetailsGroup ==
    << [ value |-> [ blockDetailsBlockType |-> Placed(1, 1),
                     blockDetailsTradeType |-> Placed(2, 3),
                     blockDetailsMinQty    |-> Placed(5, 8) ],
         sent  |-> Placed(1, 12) ] >>

(* Block Details Group writes every byte where the model places it, and reads it from there *)
LayoutBlockDetailsGroup ==
    \A at \in DOMAIN LaidBlockDetailsGroup :
        LET laid == LaidBlockDetailsGroup[at]
            read == DecodeBlockDetailsGroup(laid.sent)
        IN  /\ EncodeBlockDetailsGroup(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Block Details Groups laid out: what each field holds, and the bytes the model sends it as *)
LaidBlockDetailsGroups ==
    << [ value |-> [ blockLength       |-> Placed(1, 2),
                     blockDetailsGroup |-> <<LaidBlockDetailsGroup[1].value, LaidBlockDetailsGroup[1].value>> ],
         sent  |-> Placed(1, 2) \o <<2, 0>> \o LaidBlockDetailsGroup[1].sent \o LaidBlockDetailsGroup[1].sent ] >>

(* Block Details Groups writes every byte where the model places it, and reads it from there *)
LayoutBlockDetailsGroups ==
    \A at \in DOMAIN LaidBlockDetailsGroups :
        LET laid == LaidBlockDetailsGroups[at]
            read == DecodeBlockDetailsGroups(laid.sent)
        IN  /\ EncodeBlockDetailsGroups(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Security Alt Id Group laid out: what each field holds, and the bytes the model sends it as *)
LaidSecurityAltIdGroup ==
    << [ value |-> [ securityAltId       |-> Placed(1, 30),
                     securityAltIdSource |-> Placed(31, 3) ],
         sent  |-> Placed(1, 33) ] >>

(* Security Alt Id Group writes every byte where the model places it, and reads it from there *)
LayoutSecurityAltIdGroup ==
    \A at \in DOMAIN LaidSecurityAltIdGroup :
        LET laid == LaidSecurityAltIdGroup[at]
            read == DecodeSecurityAltIdGroup(laid.sent)
        IN  /\ EncodeSecurityAltIdGroup(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Security Alt Id Groups laid out: what each field holds, and the bytes the model sends it as *)
LaidSecurityAltIdGroups ==
    << [ value |-> [ blockLength        |-> Placed(1, 2),
                     securityAltIdGroup |-> <<LaidSecurityAltIdGroup[1].value, LaidSecurityAltIdGroup[1].value>> ],
         sent  |-> Placed(1, 2) \o <<2, 0>> \o LaidSecurityAltIdGroup[1].sent \o LaidSecurityAltIdGroup[1].sent ] >>

(* Security Alt Id Groups writes every byte where the model places it, and reads it from there *)
LayoutSecurityAltIdGroups ==
    \A at \in DOMAIN LaidSecurityAltIdGroups :
        LET laid == LaidSecurityAltIdGroups[at]
            read == DecodeSecurityAltIdGroups(laid.sent)
        IN  /\ EncodeSecurityAltIdGroups(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Report Strategy Legs Group laid out: what each field holds, and the bytes the model sends it as *)
LaidReportStrategyLegsGroup ==
    << [ value |-> [ legSymbol                |-> Placed(1, 4),
                     legSecurityType          |-> Placed(5, 1),
                     legSecuritySubType       |-> Placed(6, 2),
                     legSide                  |-> Placed(8, 1),
                     legPrice                 |-> Placed(9, 8),
                     legOptionDelta           |-> Placed(17, 4),
                     legRatioQtyDenominator   |-> Placed(21, 2),
                     legRatioQtyNumerator     |-> Placed(23, 2),
                     legRatioPriceDenominator |-> Placed(25, 2),
                     legRatioPriceNumerator   |-> Placed(27, 2) ],
         sent  |-> Placed(1, 28) ] >>

(* Report Strategy Legs Group writes every byte where the model places it, and reads it from there *)
LayoutReportStrategyLegsGroup ==
    \A at \in DOMAIN LaidReportStrategyLegsGroup :
        LET laid == LaidReportStrategyLegsGroup[at]
            read == DecodeReportStrategyLegsGroup(laid.sent)
        IN  /\ EncodeReportStrategyLegsGroup(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Report Strategy Legs Groups laid out: what each field holds, and the bytes the model sends it as *)
LaidReportStrategyLegsGroups ==
    << [ value |-> [ blockLength             |-> Placed(1, 2),
                     reportStrategyLegsGroup |-> <<LaidReportStrategyLegsGroup[1].value, LaidReportStrategyLegsGroup[1].value>> ],
         sent  |-> Placed(1, 2) \o <<2, 0>> \o LaidReportStrategyLegsGroup[1].sent \o LaidReportStrategyLegsGroup[1].sent ] >>

(* Report Strategy Legs Groups writes every byte where the model places it, and reads it from there *)
LayoutReportStrategyLegsGroups ==
    \A at \in DOMAIN LaidReportStrategyLegsGroups :
        LET laid == LaidReportStrategyLegsGroups[at]
            read == DecodeReportStrategyLegsGroups(laid.sent)
        IN  /\ EncodeReportStrategyLegsGroups(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Security Id laid out: what each field holds, and the bytes the model sends it as *)
LaidSecurityId ==
    << [ value |-> [ securityIdData |-> Placed(3, 3) ],
         sent  |-> <<3, 0>> \o Placed(3, 3) ] >>

(* Security Id writes every byte where the model places it, and reads it from there *)
LayoutSecurityId ==
    \A at \in DOMAIN LaidSecurityId :
        LET laid == LaidSecurityId[at]
            read == DecodeSecurityId(laid.sent)
        IN  /\ EncodeSecurityId(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Unit Of Measure laid out: what each field holds, and the bytes the model sends it as *)
LaidUnitOfMeasure ==
    << [ value |-> [ unitOfMeasureData |-> Placed(3, 3) ],
         sent  |-> <<3, 0>> \o Placed(3, 3) ] >>

(* Unit Of Measure writes every byte where the model places it, and reads it from there *)
LayoutUnitOfMeasure ==
    \A at \in DOMAIN LaidUnitOfMeasure :
        LET laid == LaidUnitOfMeasure[at]
            read == DecodeUnitOfMeasure(laid.sent)
        IN  /\ EncodeUnitOfMeasure(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Price Denomination laid out: what each field holds, and the bytes the model sends it as *)
LaidPriceDenomination ==
    << [ value |-> [ priceDenominationData |-> Placed(3, 3) ],
         sent  |-> <<3, 0>> \o Placed(3, 3) ] >>

(* Price Denomination writes every byte where the model places it, and reads it from there *)
LayoutPriceDenomination ==
    \A at \in DOMAIN LaidPriceDenomination :
        LET laid == LaidPriceDenomination[at]
            read == DecodePriceDenomination(laid.sent)
        IN  /\ EncodePriceDenomination(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Cleared Alias laid out: what each field holds, and the bytes the model sends it as *)
LaidClearedAlias ==
    << [ value |-> [ clearedAliasData |-> Placed(3, 3) ],
         sent  |-> <<3, 0>> \o Placed(3, 3) ] >>

(* Cleared Alias writes every byte where the model places it, and reads it from there *)
LayoutClearedAlias ==
    \A at \in DOMAIN LaidClearedAlias :
        LET laid == LaidClearedAlias[at]
            read == DecodeClearedAlias(laid.sent)
        IN  /\ EncodeClearedAlias(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Security Desc laid out: what each field holds, and the bytes the model sends it as *)
LaidSecurityDesc ==
    << [ value |-> [ securityDescData |-> Placed(3, 3) ],
         sent  |-> <<3, 0>> \o Placed(3, 3) ] >>

(* Security Desc writes every byte where the model places it, and reads it from there *)
LayoutSecurityDesc ==
    \A at \in DOMAIN LaidSecurityDesc :
        LET laid == LaidSecurityDesc[at]
            read == DecodeSecurityDesc(laid.sent)
        IN  /\ EncodeSecurityDesc(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Price Unit laid out: what each field holds, and the bytes the model sends it as *)
LaidPriceUnit ==
    << [ value |-> [ priceUnitData |-> Placed(3, 3) ],
         sent  |-> <<3, 0>> \o Placed(3, 3) ] >>

(* Price Unit writes every byte where the model places it, and reads it from there *)
LayoutPriceUnit ==
    \A at \in DOMAIN LaidPriceUnit :
        LET laid == LaidPriceUnit[at]
            read == DecodePriceUnit(laid.sent)
        IN  /\ EncodePriceUnit(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Strip Name laid out: what each field holds, and the bytes the model sends it as *)
LaidStripName ==
    << [ value |-> [ stripNameData |-> Placed(3, 3) ],
         sent  |-> <<3, 0>> \o Placed(3, 3) ] >>

(* Strip Name writes every byte where the model places it, and reads it from there *)
LayoutStripName ==
    \A at \in DOMAIN LaidStripName :
        LET laid == LaidStripName[at]
            read == DecodeStripName(laid.sent)
        IN  /\ EncodeStripName(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Hub Name laid out: what each field holds, and the bytes the model sends it as *)
LaidHubName ==
    << [ value |-> [ hubNameData |-> Placed(3, 3) ],
         sent  |-> <<3, 0>> \o Placed(3, 3) ] >>

(* Hub Name writes every byte where the model places it, and reads it from there *)
LayoutHubName ==
    \A at \in DOMAIN LaidHubName :
        LET laid == LaidHubName[at]
            read == DecodeHubName(laid.sent)
        IN  /\ EncodeHubName(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Hub Alias laid out: what each field holds, and the bytes the model sends it as *)
LaidHubAlias ==
    << [ value |-> [ hubAliasData |-> Placed(3, 3) ],
         sent  |-> <<3, 0>> \o Placed(3, 3) ] >>

(* Hub Alias writes every byte where the model places it, and reads it from there *)
LayoutHubAlias ==
    \A at \in DOMAIN LaidHubAlias :
        LET laid == LaidHubAlias[at]
            read == DecodeHubAlias(laid.sent)
        IN  /\ EncodeHubAlias(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Security Exchange laid out: what each field holds, and the bytes the model sends it as *)
LaidSecurityExchange ==
    << [ value |-> [ securityExchangeData |-> Placed(3, 3) ],
         sent  |-> <<3, 0>> \o Placed(3, 3) ] >>

(* Security Exchange writes every byte where the model places it, and reads it from there *)
LayoutSecurityExchange ==
    \A at \in DOMAIN LaidSecurityExchange :
        LET laid == LaidSecurityExchange[at]
            read == DecodeSecurityExchange(laid.sent)
        IN  /\ EncodeSecurityExchange(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Strategy Security Id laid out: what each field holds, and the bytes the model sends it as *)
LaidStrategySecurityId ==
    << [ value |-> [ strategySecurityIdData |-> Placed(3, 3) ],
         sent  |-> <<3, 0>> \o Placed(3, 3) ] >>

(* Strategy Security Id writes every byte where the model places it, and reads it from there *)
LayoutStrategySecurityId ==
    \A at \in DOMAIN LaidStrategySecurityId :
        LET laid == LaidStrategySecurityId[at]
            read == DecodeStrategySecurityId(laid.sent)
        IN  /\ EncodeStrategySecurityId(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Physical Code laid out: what each field holds, and the bytes the model sends it as *)
LaidPhysicalCode ==
    << [ value |-> [ physicalCodeData |-> Placed(3, 3) ],
         sent  |-> <<3, 0>> \o Placed(3, 3) ] >>

(* Physical Code writes every byte where the model places it, and reads it from there *)
LayoutPhysicalCode ==
    \A at \in DOMAIN LaidPhysicalCode :
        LET laid == LaidPhysicalCode[at]
            read == DecodePhysicalCode(laid.sent)
        IN  /\ EncodePhysicalCode(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Security Definition Report Strategy Message laid out: what each field holds, and the bytes the model sends it as *)
LaidSecurityDefinitionReportStrategyMessage ==
    << [ value |-> [ securityReqId                     |-> Placed(1, 4),
                     securityResponseType              |-> Placed(5, 1),
                     securityResponseId                |-> Placed(6, 4),
                     marketTypeId                      |-> Placed(10, 4),
                     noRpts                            |-> Placed(14, 4),
                     listSeqNo                         |-> Placed(18, 4),
                     symbol                            |-> Placed(22, 4),
                     underlyingStrategySymbol          |-> Placed(26, 4),
                     maturityDate                      |-> Placed(30, 2),
                     securityTradingStatus             |-> Placed(32, 1),
                     securitySubType                   |-> Placed(33, 2),
                     exchangeSilo                      |-> Placed(35, 1),
                     transactTime                      |-> Placed(36, 8),
                     legDealsSuppressed                |-> Placed(44, 1),
                     incrementPrice                    |-> Placed(45, 8),
                     incrementQty                      |-> Placed(53, 8),
                     minPrice                          |-> Placed(61, 8),
                     maxPrice                          |-> Placed(69, 8),
                     numOfDecimalPrice                 |-> Placed(77, 1),
                     numOfDecimalQty                   |-> Placed(78, 1),
                     productId                         |-> Placed(79, 4),
                     baseNumLots                       |-> Placed(83, 4),
                     denominator                       |-> Placed(87, 4),
                     impliedType                       |-> Placed(91, 1),
                     offExchangeIncrementPriceOptional |-> Placed(92, 8),
                     offExchangeIncrementQtyOptional   |-> Placed(100, 8),
                     numOfDecimalStrikePrice           |-> Placed(108, 1),
                     numOfCyclesOptional               |-> Placed(109, 2),
                     lotSizeMultiplierOptional         |-> Placed(111, 8),
                     blockOnly                         |-> Placed(119, 1),
                     flexAllowed                       |-> Placed(120, 1),
                     gtAllowed                         |-> Placed(121, 1),
                     mifidRegulatedMarket              |-> Placed(122, 1),
                     stripType                         |-> Placed(123, 2),
                     hubId                             |-> Placed(125, 4),
                     overrideBlockMin                  |-> Placed(129, 1),
                     testMarketIndicator               |-> Placed(130, 1),
                     screenTickValue                   |-> Placed(131, 8),
                     blockTickValue                    |-> Placed(139, 8),
                     blockDetailsGroups                |-> LaidBlockDetailsGroups[1].value,
                     securityAltIdGroups               |-> LaidSecurityAltIdGroups[1].value,
                     reportStrategyLegsGroups          |-> LaidReportStrategyLegsGroups[1].value,
                     securityId                        |-> LaidSecurityId[1].value,
                     unitOfMeasure                     |-> LaidUnitOfMeasure[1].value,
                     priceDenomination                 |-> LaidPriceDenomination[1].value,
                     clearedAlias                      |-> LaidClearedAlias[1].value,
                     securityDesc                      |-> LaidSecurityDesc[1].value,
                     priceUnit                         |-> LaidPriceUnit[1].value,
                     stripName                         |-> LaidStripName[1].value,
                     hubName                           |-> LaidHubName[1].value,
                     hubAlias                          |-> LaidHubAlias[1].value,
                     securityExchange                  |-> LaidSecurityExchange[1].value,
                     strategySecurityId                |-> LaidStrategySecurityId[1].value,
                     physicalCode                      |-> LaidPhysicalCode[1].value ],
         sent  |-> Placed(1, 146) \o LaidBlockDetailsGroups[1].sent \o LaidSecurityAltIdGroups[1].sent \o LaidReportStrategyLegsGroups[1].sent \o LaidSecurityId[1].sent \o LaidUnitOfMeasure[1].sent \o LaidPriceDenomination[1].sent \o LaidClearedAlias[1].sent \o LaidSecurityDesc[1].sent \o LaidPriceUnit[1].sent \o LaidStripName[1].sent \o LaidHubName[1].sent \o LaidHubAlias[1].sent \o LaidSecurityExchange[1].sent \o LaidStrategySecurityId[1].sent \o LaidPhysicalCode[1].sent ] >>

(* Security Definition Report Strategy Message writes every byte where the model places it, and reads it from there *)
LayoutSecurityDefinitionReportStrategyMessage ==
    \A at \in DOMAIN LaidSecurityDefinitionReportStrategyMessage :
        LET laid == LaidSecurityDefinitionReportStrategyMessage[at]
            read == DecodeSecurityDefinitionReportStrategyMessage(laid.sent)
        IN  /\ EncodeSecurityDefinitionReportStrategyMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Block Details Group laid out: what each field holds, and the bytes the model sends it as *)
LaidBlockDetailsGroup2 ==
    << [ value |-> [ blockDetailsBlockType |-> Placed(1, 1),
                     blockDetailsTradeType |-> Placed(2, 3),
                     blockDetailsMinQty    |-> Placed(5, 8) ],
         sent  |-> Placed(1, 12) ] >>

(* Block Details Group writes every byte where the model places it, and reads it from there *)
LayoutBlockDetailsGroup2 ==
    \A at \in DOMAIN LaidBlockDetailsGroup2 :
        LET laid == LaidBlockDetailsGroup2[at]
            read == DecodeBlockDetailsGroup2(laid.sent)
        IN  /\ EncodeBlockDetailsGroup2(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Block Details Groups laid out: what each field holds, and the bytes the model sends it as *)
LaidBlockDetailsGroups2 ==
    << [ value |-> [ blockLength       |-> Placed(1, 2),
                     blockDetailsGroup |-> <<LaidBlockDetailsGroup2[1].value, LaidBlockDetailsGroup2[1].value>> ],
         sent  |-> Placed(1, 2) \o <<2, 0>> \o LaidBlockDetailsGroup2[1].sent \o LaidBlockDetailsGroup2[1].sent ] >>

(* Block Details Groups writes every byte where the model places it, and reads it from there *)
LayoutBlockDetailsGroups2 ==
    \A at \in DOMAIN LaidBlockDetailsGroups2 :
        LET laid == LaidBlockDetailsGroups2[at]
            read == DecodeBlockDetailsGroups2(laid.sent)
        IN  /\ EncodeBlockDetailsGroups2(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Security Alt Id Group laid out: what each field holds, and the bytes the model sends it as *)
LaidSecurityAltIdGroup2 ==
    << [ value |-> [ securityAltId       |-> Placed(1, 30),
                     securityAltIdSource |-> Placed(31, 3) ],
         sent  |-> Placed(1, 33) ] >>

(* Security Alt Id Group writes every byte where the model places it, and reads it from there *)
LayoutSecurityAltIdGroup2 ==
    \A at \in DOMAIN LaidSecurityAltIdGroup2 :
        LET laid == LaidSecurityAltIdGroup2[at]
            read == DecodeSecurityAltIdGroup2(laid.sent)
        IN  /\ EncodeSecurityAltIdGroup2(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Security Alt Id Groups laid out: what each field holds, and the bytes the model sends it as *)
LaidSecurityAltIdGroups2 ==
    << [ value |-> [ blockLength        |-> Placed(1, 2),
                     securityAltIdGroup |-> <<LaidSecurityAltIdGroup2[1].value, LaidSecurityAltIdGroup2[1].value>> ],
         sent  |-> Placed(1, 2) \o <<2, 0>> \o LaidSecurityAltIdGroup2[1].sent \o LaidSecurityAltIdGroup2[1].sent ] >>

(* Security Alt Id Groups writes every byte where the model places it, and reads it from there *)
LayoutSecurityAltIdGroups2 ==
    \A at \in DOMAIN LaidSecurityAltIdGroups2 :
        LET laid == LaidSecurityAltIdGroups2[at]
            read == DecodeSecurityAltIdGroups2(laid.sent)
        IN  /\ EncodeSecurityAltIdGroups2(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Security Id laid out: what each field holds, and the bytes the model sends it as *)
LaidSecurityId2 ==
    << [ value |-> [ securityIdData |-> Placed(3, 3) ],
         sent  |-> <<3, 0>> \o Placed(3, 3) ] >>

(* Security Id writes every byte where the model places it, and reads it from there *)
LayoutSecurityId2 ==
    \A at \in DOMAIN LaidSecurityId2 :
        LET laid == LaidSecurityId2[at]
            read == DecodeSecurityId2(laid.sent)
        IN  /\ EncodeSecurityId2(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Unit Of Measure laid out: what each field holds, and the bytes the model sends it as *)
LaidUnitOfMeasure2 ==
    << [ value |-> [ unitOfMeasureData |-> Placed(3, 3) ],
         sent  |-> <<3, 0>> \o Placed(3, 3) ] >>

(* Unit Of Measure writes every byte where the model places it, and reads it from there *)
LayoutUnitOfMeasure2 ==
    \A at \in DOMAIN LaidUnitOfMeasure2 :
        LET laid == LaidUnitOfMeasure2[at]
            read == DecodeUnitOfMeasure2(laid.sent)
        IN  /\ EncodeUnitOfMeasure2(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Price Denomination laid out: what each field holds, and the bytes the model sends it as *)
LaidPriceDenomination2 ==
    << [ value |-> [ priceDenominationData |-> Placed(3, 3) ],
         sent  |-> <<3, 0>> \o Placed(3, 3) ] >>

(* Price Denomination writes every byte where the model places it, and reads it from there *)
LayoutPriceDenomination2 ==
    \A at \in DOMAIN LaidPriceDenomination2 :
        LET laid == LaidPriceDenomination2[at]
            read == DecodePriceDenomination2(laid.sent)
        IN  /\ EncodePriceDenomination2(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Cleared Alias laid out: what each field holds, and the bytes the model sends it as *)
LaidClearedAlias2 ==
    << [ value |-> [ clearedAliasData |-> Placed(3, 3) ],
         sent  |-> <<3, 0>> \o Placed(3, 3) ] >>

(* Cleared Alias writes every byte where the model places it, and reads it from there *)
LayoutClearedAlias2 ==
    \A at \in DOMAIN LaidClearedAlias2 :
        LET laid == LaidClearedAlias2[at]
            read == DecodeClearedAlias2(laid.sent)
        IN  /\ EncodeClearedAlias2(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Security Desc laid out: what each field holds, and the bytes the model sends it as *)
LaidSecurityDesc2 ==
    << [ value |-> [ securityDescData |-> Placed(3, 3) ],
         sent  |-> <<3, 0>> \o Placed(3, 3) ] >>

(* Security Desc writes every byte where the model places it, and reads it from there *)
LayoutSecurityDesc2 ==
    \A at \in DOMAIN LaidSecurityDesc2 :
        LET laid == LaidSecurityDesc2[at]
            read == DecodeSecurityDesc2(laid.sent)
        IN  /\ EncodeSecurityDesc2(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Price Unit laid out: what each field holds, and the bytes the model sends it as *)
LaidPriceUnit2 ==
    << [ value |-> [ priceUnitData |-> Placed(3, 3) ],
         sent  |-> <<3, 0>> \o Placed(3, 3) ] >>

(* Price Unit writes every byte where the model places it, and reads it from there *)
LayoutPriceUnit2 ==
    \A at \in DOMAIN LaidPriceUnit2 :
        LET laid == LaidPriceUnit2[at]
            read == DecodePriceUnit2(laid.sent)
        IN  /\ EncodePriceUnit2(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Strip Name laid out: what each field holds, and the bytes the model sends it as *)
LaidStripName2 ==
    << [ value |-> [ stripNameData |-> Placed(3, 3) ],
         sent  |-> <<3, 0>> \o Placed(3, 3) ] >>

(* Strip Name writes every byte where the model places it, and reads it from there *)
LayoutStripName2 ==
    \A at \in DOMAIN LaidStripName2 :
        LET laid == LaidStripName2[at]
            read == DecodeStripName2(laid.sent)
        IN  /\ EncodeStripName2(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Hub Name laid out: what each field holds, and the bytes the model sends it as *)
LaidHubName2 ==
    << [ value |-> [ hubNameData |-> Placed(3, 3) ],
         sent  |-> <<3, 0>> \o Placed(3, 3) ] >>

(* Hub Name writes every byte where the model places it, and reads it from there *)
LayoutHubName2 ==
    \A at \in DOMAIN LaidHubName2 :
        LET laid == LaidHubName2[at]
            read == DecodeHubName2(laid.sent)
        IN  /\ EncodeHubName2(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Hub Alias laid out: what each field holds, and the bytes the model sends it as *)
LaidHubAlias2 ==
    << [ value |-> [ hubAliasData |-> Placed(3, 3) ],
         sent  |-> <<3, 0>> \o Placed(3, 3) ] >>

(* Hub Alias writes every byte where the model places it, and reads it from there *)
LayoutHubAlias2 ==
    \A at \in DOMAIN LaidHubAlias2 :
        LET laid == LaidHubAlias2[at]
            read == DecodeHubAlias2(laid.sent)
        IN  /\ EncodeHubAlias2(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Security Exchange laid out: what each field holds, and the bytes the model sends it as *)
LaidSecurityExchange2 ==
    << [ value |-> [ securityExchangeData |-> Placed(3, 3) ],
         sent  |-> <<3, 0>> \o Placed(3, 3) ] >>

(* Security Exchange writes every byte where the model places it, and reads it from there *)
LayoutSecurityExchange2 ==
    \A at \in DOMAIN LaidSecurityExchange2 :
        LET laid == LaidSecurityExchange2[at]
            read == DecodeSecurityExchange2(laid.sent)
        IN  /\ EncodeSecurityExchange2(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Physical Code laid out: what each field holds, and the bytes the model sends it as *)
LaidPhysicalCode2 ==
    << [ value |-> [ physicalCodeData |-> Placed(3, 3) ],
         sent  |-> <<3, 0>> \o Placed(3, 3) ] >>

(* Physical Code writes every byte where the model places it, and reads it from there *)
LayoutPhysicalCode2 ==
    \A at \in DOMAIN LaidPhysicalCode2 :
        LET laid == LaidPhysicalCode2[at]
            read == DecodePhysicalCode2(laid.sent)
        IN  /\ EncodePhysicalCode2(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Home Exchange laid out: what each field holds, and the bytes the model sends it as *)
LaidHomeExchange ==
    << [ value |-> [ homeExchangeData |-> Placed(3, 3) ],
         sent  |-> <<3, 0>> \o Placed(3, 3) ] >>

(* Home Exchange writes every byte where the model places it, and reads it from there *)
LayoutHomeExchange ==
    \A at \in DOMAIN LaidHomeExchange :
        LET laid == LaidHomeExchange[at]
            read == DecodeHomeExchange(laid.sent)
        IN  /\ EncodeHomeExchange(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Security Definition Report Message laid out: what each field holds, and the bytes the model sends it as *)
LaidSecurityDefinitionReportMessage ==
    << [ value |-> [ securityReqId                |-> Placed(1, 4),
                     securityResponseType         |-> Placed(5, 1),
                     securityResponseId           |-> Placed(6, 4),
                     marketTypeId                 |-> Placed(10, 4),
                     symbol                       |-> Placed(14, 4),
                     exchangeSilo                 |-> Placed(18, 1),
                     noRpts                       |-> Placed(19, 4),
                     listSeqNo                    |-> Placed(23, 4),
                     underlyingSymbol             |-> Placed(27, 4),
                     cfiCode                      |-> Placed(31, 12),
                     securitySubTypeOptional      |-> Placed(43, 2),
                     maturityDate                 |-> Placed(45, 2),
                     screenLastTradeDate          |-> Placed(47, 2),
                     contractMultiplier           |-> Placed(49, 4),
                     startDate                    |-> Placed(53, 2),
                     endDate                      |-> Placed(55, 2),
                     putOrCall                    |-> Placed(57, 1),
                     strikePrice                  |-> Placed(58, 8),
                     securityTradingStatus        |-> Placed(66, 1),
                     currency                     |-> Placed(67, 12),
                     settlMethod                  |-> Placed(79, 1),
                     strikeExerciseStyle          |-> Placed(80, 1),
                     incrementQty                 |-> Placed(81, 8),
                     incrementPrice               |-> Placed(89, 8),
                     minPrice                     |-> Placed(97, 8),
                     maxPrice                     |-> Placed(105, 8),
                     offExchangeIncrementPrice    |-> Placed(113, 8),
                     offExchangeIncrementQty      |-> Placed(121, 8),
                     screenTickValue              |-> Placed(129, 8),
                     blockTickValue               |-> Placed(137, 8),
                     lotSize                      |-> Placed(145, 4),
                     contractSize                 |-> Placed(149, 4),
                     numOfDecimalPrice            |-> Placed(153, 1),
                     numOfDecimalQty              |-> Placed(154, 1),
                     granularity                  |-> Placed(155, 12),
                     baseNumLots                  |-> Placed(167, 4),
                     tickValue                    |-> Placed(171, 8),
                     productId                    |-> Placed(179, 4),
                     clearable                    |-> Placed(183, 1),
                     hedgeProductId               |-> Placed(184, 4),
                     hedgeMarketId                |-> Placed(188, 4),
                     hedgeOnly                    |-> Placed(192, 1),
                     isDividendAdjusted           |-> Placed(193, 1),
                     denominator                  |-> Placed(194, 4),
                     initialMargin                |-> Placed(198, 4),
                     impliedType                  |-> Placed(202, 1),
                     numOfDecimalStrikePrice      |-> Placed(203, 1),
                     numOfCycles                  |-> Placed(204, 2),
                     lotSizeMultiplier            |-> Placed(206, 8),
                     stripType                    |-> Placed(214, 2),
                     stripId                      |-> Placed(216, 4),
                     blockOnly                    |-> Placed(220, 1),
                     flexAllowed                  |-> Placed(221, 1),
                     gtAllowed                    |-> Placed(222, 1),
                     aonAllowed                   |-> Placed(223, 1),
                     mifidRegulatedMarketOptional |-> Placed(224, 1),
                     flexStrikeAllowed            |-> Placed(225, 1),
                     hubId                        |-> Placed(226, 4),
                     overrideBlockMin             |-> Placed(230, 1),
                     testMarketIndicatorOptional  |-> Placed(231, 1),
                     refSprdProductId             |-> Placed(232, 4),
                     marketTransparencyType       |-> Placed(236, 1),
                     nonCommoditizedMarket        |-> Placed(237, 1),
                     blockDetailsGroups           |-> LaidBlockDetailsGroups2[1].value,
                     securityAltIdGroups          |-> LaidSecurityAltIdGroups2[1].value,
                     securityId                   |-> LaidSecurityId2[1].value,
                     unitOfMeasure                |-> LaidUnitOfMeasure2[1].value,
                     priceDenomination            |-> LaidPriceDenomination2[1].value,
                     clearedAlias                 |-> LaidClearedAlias2[1].value,
                     securityDesc                 |-> LaidSecurityDesc2[1].value,
                     priceUnit                    |-> LaidPriceUnit2[1].value,
                     stripName                    |-> LaidStripName2[1].value,
                     hubName                      |-> LaidHubName2[1].value,
                     hubAlias                     |-> LaidHubAlias2[1].value,
                     securityExchange             |-> LaidSecurityExchange2[1].value,
                     physicalCode                 |-> LaidPhysicalCode2[1].value,
                     homeExchange                 |-> LaidHomeExchange[1].value ],
         sent  |-> Placed(1, 237) \o LaidBlockDetailsGroups2[1].sent \o LaidSecurityAltIdGroups2[1].sent \o LaidSecurityId2[1].sent \o LaidUnitOfMeasure2[1].sent \o LaidPriceDenomination2[1].sent \o LaidClearedAlias2[1].sent \o LaidSecurityDesc2[1].sent \o LaidPriceUnit2[1].sent \o LaidStripName2[1].sent \o LaidHubName2[1].sent \o LaidHubAlias2[1].sent \o LaidSecurityExchange2[1].sent \o LaidPhysicalCode2[1].sent \o LaidHomeExchange[1].sent ] >>

(* Security Definition Report Message writes every byte where the model places it, and reads it from there *)
LayoutSecurityDefinitionReportMessage ==
    \A at \in DOMAIN LaidSecurityDefinitionReportMessage :
        LET laid == LaidSecurityDefinitionReportMessage[at]
            read == DecodeSecurityDefinitionReportMessage(laid.sent)
        IN  /\ EncodeSecurityDefinitionReportMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Security Definition Reject Message laid out: what each field holds, and the bytes the model sends it as *)
LaidSecurityDefinitionRejectMessage ==
    << [ value |-> [ securityReqId        |-> Placed(1, 4),
                     securityResponseType |-> Placed(5, 1),
                     securityRequestType  |-> Placed(6, 1),
                     marketTypeId         |-> Placed(7, 4),
                     securityTypeOptional |-> Placed(11, 1),
                     exchangeCode         |-> Placed(12, 4),
                     text                 |-> Placed(16, 100) ],
         sent  |-> Placed(1, 115) ] >>

(* Security Definition Reject Message writes every byte where the model places it, and reads it from there *)
LayoutSecurityDefinitionRejectMessage ==
    \A at \in DOMAIN LaidSecurityDefinitionRejectMessage :
        LET laid == LaidSecurityDefinitionRejectMessage[at]
            read == DecodeSecurityDefinitionRejectMessage(laid.sent)
        IN  /\ EncodeSecurityDefinitionRejectMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Security Definition Request Message laid out: what each field holds, and the bytes the model sends it as *)
LaidSecurityDefinitionRequestMessage ==
    << [ value |-> [ securityReqId       |-> Placed(1, 4),
                     securityRequestType |-> Placed(5, 1),
                     marketTypeId        |-> Placed(6, 4) ],
         sent  |-> Placed(1, 9) ] >>

(* Security Definition Request Message writes every byte where the model places it, and reads it from there *)
LayoutSecurityDefinitionRequestMessage ==
    \A at \in DOMAIN LaidSecurityDefinitionRequestMessage :
        LET laid == LaidSecurityDefinitionRequestMessage[at]
            read == DecodeSecurityDefinitionRequestMessage(laid.sent)
        IN  /\ EncodeSecurityDefinitionRequestMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Product Name laid out: what each field holds, and the bytes the model sends it as *)
LaidProductName ==
    << [ value |-> [ productNameData |-> Placed(3, 3) ],
         sent  |-> <<3, 0>> \o Placed(3, 3) ] >>

(* Product Name writes every byte where the model places it, and reads it from there *)
LayoutProductName ==
    \A at \in DOMAIN LaidProductName :
        LET laid == LaidProductName[at]
            read == DecodeProductName(laid.sent)
        IN  /\ EncodeProductName(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Product Desc laid out: what each field holds, and the bytes the model sends it as *)
LaidProductDesc ==
    << [ value |-> [ productDescData |-> Placed(3, 3) ],
         sent  |-> <<3, 0>> \o Placed(3, 3) ] >>

(* Product Desc writes every byte where the model places it, and reads it from there *)
LayoutProductDesc ==
    \A at \in DOMAIN LaidProductDesc :
        LET laid == LaidProductDesc[at]
            read == DecodeProductDesc(laid.sent)
        IN  /\ EncodeProductDesc(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Product Group laid out: what each field holds, and the bytes the model sends it as *)
LaidProductGroup ==
    << [ value |-> [ productGroupData |-> Placed(3, 3) ],
         sent  |-> <<3, 0>> \o Placed(3, 3) ] >>

(* Product Group writes every byte where the model places it, and reads it from there *)
LayoutProductGroup ==
    \A at \in DOMAIN LaidProductGroup :
        LET laid == LaidProductGroup[at]
            read == DecodeProductGroup(laid.sent)
        IN  /\ EncodeProductGroup(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Security Definition Report Product Message laid out: what each field holds, and the bytes the model sends it as *)
LaidSecurityDefinitionReportProductMessage ==
    << [ value |-> [ securityReqId               |-> Placed(1, 4),
                     securityResponseType        |-> Placed(5, 1),
                     securityResponseId          |-> Placed(6, 4),
                     marketTypeId                |-> Placed(10, 4),
                     noRpts                      |-> Placed(14, 4),
                     listSeqNo                   |-> Placed(18, 4),
                     productId                   |-> Placed(22, 4),
                     productType                 |-> Placed(26, 12),
                     mifidRegulatedMarket        |-> Placed(38, 1),
                     testMarketIndicator         |-> Placed(39, 1),
                     stopsAllowed                |-> Placed(40, 1),
                     optionsAllowed              |-> Placed(41, 1),
                     udsOptionsAllowed           |-> Placed(42, 1),
                     udsFuturesAllowed           |-> Placed(43, 1),
                     massQuotesAllowed           |-> Placed(44, 1),
                     rfqFuturesAllowed           |-> Placed(45, 1),
                     rfqOptionsAllowed           |-> Placed(46, 1),
                     crossingOrderFuturesAllowed |-> Placed(47, 1),
                     crossingOrderOptionsAllowed |-> Placed(48, 1),
                     selfBlockAllowed            |-> Placed(49, 1),
                     productName                 |-> LaidProductName[1].value,
                     productDesc                 |-> LaidProductDesc[1].value,
                     productGroup                |-> LaidProductGroup[1].value ],
         sent  |-> Placed(1, 49) \o LaidProductName[1].sent \o LaidProductDesc[1].sent \o LaidProductGroup[1].sent ] >>

(* Security Definition Report Product Message writes every byte where the model places it, and reads it from there *)
LayoutSecurityDefinitionReportProductMessage ==
    \A at \in DOMAIN LaidSecurityDefinitionReportProductMessage :
        LET laid == LaidSecurityDefinitionReportProductMessage[at]
            read == DecodeSecurityDefinitionReportProductMessage(laid.sent)
        IN  /\ EncodeSecurityDefinitionReportProductMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Ip Request Users Group laid out: what each field holds, and the bytes the model sends it as *)
LaidIpRequestUsersGroup ==
    << [ value |-> [ userId |-> Placed(1, 20) ],
         sent  |-> Placed(1, 20) ] >>

(* Ip Request Users Group writes every byte where the model places it, and reads it from there *)
LayoutIpRequestUsersGroup ==
    \A at \in DOMAIN LaidIpRequestUsersGroup :
        LET laid == LaidIpRequestUsersGroup[at]
            read == DecodeIpRequestUsersGroup(laid.sent)
        IN  /\ EncodeIpRequestUsersGroup(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Ip Request Users Groups laid out: what each field holds, and the bytes the model sends it as *)
LaidIpRequestUsersGroups ==
    << [ value |-> [ blockLength         |-> Placed(1, 2),
                     ipRequestUsersGroup |-> <<LaidIpRequestUsersGroup[1].value, LaidIpRequestUsersGroup[1].value>> ],
         sent  |-> Placed(1, 2) \o <<2, 0>> \o LaidIpRequestUsersGroup[1].sent \o LaidIpRequestUsersGroup[1].sent ] >>

(* Ip Request Users Groups writes every byte where the model places it, and reads it from there *)
LayoutIpRequestUsersGroups ==
    \A at \in DOMAIN LaidIpRequestUsersGroups :
        LET laid == LaidIpRequestUsersGroups[at]
            read == DecodeIpRequestUsersGroups(laid.sent)
        IN  /\ EncodeIpRequestUsersGroups(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Ip Request Message laid out: what each field holds, and the bytes the model sends it as *)
LaidIpRequestMessage ==
    << [ value |-> [ clientId             |-> Placed(1, 4),
                     ipRequestUsersGroups |-> LaidIpRequestUsersGroups[1].value ],
         sent  |-> Placed(1, 4) \o LaidIpRequestUsersGroups[1].sent ] >>

(* Ip Request Message writes every byte where the model places it, and reads it from there *)
LayoutIpRequestMessage ==
    \A at \in DOMAIN LaidIpRequestMessage :
        LET laid == LaidIpRequestMessage[at]
            read == DecodeIpRequestMessage(laid.sent)
        IN  /\ EncodeIpRequestMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Ip Report Users Group laid out: what each field holds, and the bytes the model sends it as *)
LaidIpReportUsersGroup ==
    << [ value |-> [ userId         |-> Placed(1, 20),
                     success        |-> Placed(21, 1),
                     ipAddress      |-> Placed(22, 15),
                     port           |-> Placed(37, 2),
                     ipSessionToken |-> Placed(39, 50) ],
         sent  |-> Placed(1, 88) ] >>

(* Ip Report Users Group writes every byte where the model places it, and reads it from there *)
LayoutIpReportUsersGroup ==
    \A at \in DOMAIN LaidIpReportUsersGroup :
        LET laid == LaidIpReportUsersGroup[at]
            read == DecodeIpReportUsersGroup(laid.sent)
        IN  /\ EncodeIpReportUsersGroup(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Ip Report Users Groups laid out: what each field holds, and the bytes the model sends it as *)
LaidIpReportUsersGroups ==
    << [ value |-> [ blockLength        |-> Placed(1, 2),
                     ipReportUsersGroup |-> <<LaidIpReportUsersGroup[1].value, LaidIpReportUsersGroup[1].value>> ],
         sent  |-> Placed(1, 2) \o <<2, 0>> \o LaidIpReportUsersGroup[1].sent \o LaidIpReportUsersGroup[1].sent ] >>

(* Ip Report Users Groups writes every byte where the model places it, and reads it from there *)
LayoutIpReportUsersGroups ==
    \A at \in DOMAIN LaidIpReportUsersGroups :
        LET laid == LaidIpReportUsersGroups[at]
            read == DecodeIpReportUsersGroups(laid.sent)
        IN  /\ EncodeIpReportUsersGroups(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Ip Report Message laid out: what each field holds, and the bytes the model sends it as *)
LaidIpReportMessage ==
    << [ value |-> [ exchangeCode        |-> Placed(1, 4),
                     text                |-> Placed(5, 100),
                     ipReportUsersGroups |-> LaidIpReportUsersGroups[1].value ],
         sent  |-> Placed(1, 104) \o LaidIpReportUsersGroups[1].sent ] >>

(* Ip Report Message writes every byte where the model places it, and reads it from there *)
LayoutIpReportMessage ==
    \A at \in DOMAIN LaidIpReportMessage :
        LET laid == LaidIpReportMessage[at]
            read == DecodeIpReportMessage(laid.sent)
        IN  /\ EncodeIpReportMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Trader Logon Request Message laid out: what each field holds, and the bytes the model sends it as *)
LaidTraderLogonRequestMessage ==
    << [ value |-> [ originatorUserId        |-> Placed(1, 20),
                     directElectronicAccess  |-> Placed(21, 1),
                     tradingCapacity         |-> Placed(22, 1),
                     liquidityProvision      |-> Placed(23, 1),
                     commodityDerivIndicator |-> Placed(24, 1),
                     investmentDecision      |-> Placed(25, 8),
                     executionDecision       |-> Placed(33, 8),
                     clientIdCode            |-> Placed(41, 8),
                     mifidId                 |-> Placed(49, 8),
                     rawData                 |-> Placed(57, 50) ],
         sent  |-> Placed(1, 106) ] >>

(* Trader Logon Request Message writes every byte where the model places it, and reads it from there *)
LayoutTraderLogonRequestMessage ==
    \A at \in DOMAIN LaidTraderLogonRequestMessage :
        LET laid == LaidTraderLogonRequestMessage[at]
            read == DecodeTraderLogonRequestMessage(laid.sent)
        IN  /\ EncodeTraderLogonRequestMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Trader Logon Report Message laid out: what each field holds, and the bytes the model sends it as *)
LaidTraderLogonReportMessage ==
    << [ value |-> [ originatorUserId |-> Placed(1, 20),
                     clientId         |-> Placed(21, 4),
                     exchangeCode     |-> Placed(25, 4),
                     text             |-> Placed(29, 100) ],
         sent  |-> Placed(1, 128) ] >>

(* Trader Logon Report Message writes every byte where the model places it, and reads it from there *)
LayoutTraderLogonReportMessage ==
    \A at \in DOMAIN LaidTraderLogonReportMessage :
        LET laid == LaidTraderLogonReportMessage[at]
            read == DecodeTraderLogonReportMessage(laid.sent)
        IN  /\ EncodeTraderLogonReportMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Trader Logout Request Message laid out: what each field holds, and the bytes the model sends it as *)
LaidTraderLogoutRequestMessage ==
    << [ value |-> [ originatorUserId |-> Placed(1, 20) ],
         sent  |-> Placed(1, 20) ] >>

(* Trader Logout Request Message writes every byte where the model places it, and reads it from there *)
LayoutTraderLogoutRequestMessage ==
    \A at \in DOMAIN LaidTraderLogoutRequestMessage :
        LET laid == LaidTraderLogoutRequestMessage[at]
            read == DecodeTraderLogoutRequestMessage(laid.sent)
        IN  /\ EncodeTraderLogoutRequestMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Trader Logout Report Message laid out: what each field holds, and the bytes the model sends it as *)
LaidTraderLogoutReportMessage ==
    << [ value |-> [ originatorUserId |-> Placed(1, 20),
                     exchangeCode     |-> Placed(21, 4),
                     text             |-> Placed(25, 100) ],
         sent  |-> Placed(1, 124) ] >>

(* Trader Logout Report Message writes every byte where the model places it, and reads it from there *)
LayoutTraderLogoutReportMessage ==
    \A at \in DOMAIN LaidTraderLogoutReportMessage :
        LET laid == LaidTraderLogoutReportMessage[at]
            read == DecodeTraderLogoutReportMessage(laid.sent)
        IN  /\ EncodeTraderLogoutReportMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* New Order Request Message laid out: what each field holds, and the bytes the model sends it as *)
LaidNewOrderRequestMessage ==
    LET first ==
            [ priceOptional                  |-> Placed(1, 8),
              orderQty                       |-> Placed(9, 8),
              symbol                         |-> Placed(17, 4),
              timeInForce                    |-> Placed(21, 1),
              side                           |-> Placed(22, 1),
              originatorUserId               |-> Placed(23, 20),
              ordType                        |-> Placed(43, 1),
              manualOrderIndicator           |-> Placed(44, 1),
              clOrdId                        |-> Placed(45, 8),
              maxShow                        |-> Placed(53, 8),
              stopPx                         |-> Placed(61, 8),
              giveUpClearingFirm             |-> Placed(69, 4),
              clearingFirm                   |-> Placed(73, 4),
              selfMatchPreventionId          |-> Placed(77, 8),
              expireDate                     |-> Placed(85, 2),
              selfMatchPreventionInstruction |-> Placed(87, 1),
              execInst                       |-> Placed(88, 1),
              directElectronicAccess         |-> Placed(89, 1),
              tradingCapacity                |-> Placed(90, 1),
              liquidityProvision             |-> Placed(91, 1),
              commodityDerivIndicator        |-> Placed(92, 1),
              investmentDecision             |-> Placed(93, 8),
              executionDecision              |-> Placed(101, 8),
              clientIdCode                   |-> Placed(109, 8),
              mifidId                        |-> Placed(117, 8),
              custOrderHandlingInst          |-> Placed(125, 1),
              positionEffect                 |-> Placed(126, 1),
              allocHandlInst                 |-> Placed(127, 1),
              priceType                      |-> Placed(128, 1),
              clearingAccount                |-> Placed(129, 14),
              customerAccountRefId           |-> Placed(143, 12),
              memo                           |-> Placed(155, 30),
              allocationAccount              |-> Placed(185, 20),
              onBehalfOfCompId               |-> Placed(205, 41),
              onBehalfOfSubId                |-> Placed(246, 41),
              onBehalfOfLocationId           |-> Placed(287, 41) ]
    IN
    << [ value |-> first,
         sent  |-> Placed(1, 327) ],
       [ value |-> [first EXCEPT !.priceOptional = Paged(1, 8), !.orderQty = Paged(9, 8), !.symbol = Paged(17, 4), !.timeInForce = Paged(21, 1), !.side = Paged(22, 1), !.originatorUserId = Paged(23, 20), !.ordType = Paged(43, 1), !.manualOrderIndicator = Paged(44, 1), !.clOrdId = Paged(45, 8), !.maxShow = Paged(53, 8), !.stopPx = Paged(61, 8), !.giveUpClearingFirm = Paged(69, 4), !.clearingFirm = Paged(73, 4), !.selfMatchPreventionId = Paged(77, 8), !.expireDate = Paged(85, 2), !.selfMatchPreventionInstruction = Paged(87, 1), !.execInst = Paged(88, 1), !.directElectronicAccess = Paged(89, 1), !.tradingCapacity = Paged(90, 1), !.liquidityProvision = Paged(91, 1), !.commodityDerivIndicator = Paged(92, 1), !.investmentDecision = Paged(93, 8), !.executionDecision = Paged(101, 8), !.clientIdCode = Paged(109, 8), !.mifidId = Paged(117, 8), !.custOrderHandlingInst = Paged(125, 1), !.positionEffect = Paged(126, 1), !.allocHandlInst = Paged(127, 1), !.priceType = Paged(128, 1), !.clearingAccount = Paged(129, 14), !.customerAccountRefId = Paged(143, 12), !.memo = Paged(155, 30), !.allocationAccount = Paged(185, 20), !.onBehalfOfCompId = Paged(205, 41), !.onBehalfOfSubId = Paged(246, 41), !.onBehalfOfLocationId = Paged(287, 41)],
         sent  |-> Paged(1, 327) ] >>

(* New Order Request Message writes every byte where the model places it, and reads it from there *)
LayoutNewOrderRequestMessage ==
    \A at \in DOMAIN LaidNewOrderRequestMessage :
        LET laid == LaidNewOrderRequestMessage[at]
            read == DecodeNewOrderRequestMessage(laid.sent)
        IN  /\ EncodeNewOrderRequestMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Cancel Replace Request Message laid out: what each field holds, and the bytes the model sends it as *)
LaidCancelReplaceRequestMessage ==
    LET first ==
            [ priceOptional                  |-> Placed(1, 8),
              orderQty                       |-> Placed(9, 8),
              symbol                         |-> Placed(17, 4),
              timeInForce                    |-> Placed(21, 1),
              side                           |-> Placed(22, 1),
              originatorUserId               |-> Placed(23, 20),
              ordType                        |-> Placed(43, 1),
              manualOrderIndicator           |-> Placed(44, 1),
              clOrdId                        |-> Placed(45, 8),
              origClOrdId                    |-> Placed(53, 8),
              maxShow                        |-> Placed(61, 8),
              stopPx                         |-> Placed(69, 8),
              giveUpClearingFirm             |-> Placed(77, 4),
              clearingFirm                   |-> Placed(81, 4),
              selfMatchPreventionId          |-> Placed(85, 8),
              expireDate                     |-> Placed(93, 2),
              selfMatchPreventionInstruction |-> Placed(95, 1),
              execInst                       |-> Placed(96, 1),
              directElectronicAccess         |-> Placed(97, 1),
              tradingCapacity                |-> Placed(98, 1),
              liquidityProvision             |-> Placed(99, 1),
              commodityDerivIndicator        |-> Placed(100, 1),
              investmentDecision             |-> Placed(101, 8),
              executionDecision              |-> Placed(109, 8),
              clientIdCode                   |-> Placed(117, 8),
              mifidId                        |-> Placed(125, 8),
              allocHandlInst                 |-> Placed(133, 1),
              priceType                      |-> Placed(134, 1),
              clearingAccount                |-> Placed(135, 14),
              customerAccountRefId           |-> Placed(149, 12),
              memo                           |-> Placed(161, 30),
              allocationAccount              |-> Placed(191, 20),
              onBehalfOfCompId               |-> Placed(211, 41),
              onBehalfOfSubId                |-> Placed(252, 41),
              onBehalfOfLocationId           |-> Placed(293, 41) ]
    IN
    << [ value |-> first,
         sent  |-> Placed(1, 333) ],
       [ value |-> [first EXCEPT !.priceOptional = Paged(1, 8), !.orderQty = Paged(9, 8), !.symbol = Paged(17, 4), !.timeInForce = Paged(21, 1), !.side = Paged(22, 1), !.originatorUserId = Paged(23, 20), !.ordType = Paged(43, 1), !.manualOrderIndicator = Paged(44, 1), !.clOrdId = Paged(45, 8), !.origClOrdId = Paged(53, 8), !.maxShow = Paged(61, 8), !.stopPx = Paged(69, 8), !.giveUpClearingFirm = Paged(77, 4), !.clearingFirm = Paged(81, 4), !.selfMatchPreventionId = Paged(85, 8), !.expireDate = Paged(93, 2), !.selfMatchPreventionInstruction = Paged(95, 1), !.execInst = Paged(96, 1), !.directElectronicAccess = Paged(97, 1), !.tradingCapacity = Paged(98, 1), !.liquidityProvision = Paged(99, 1), !.commodityDerivIndicator = Paged(100, 1), !.investmentDecision = Paged(101, 8), !.executionDecision = Paged(109, 8), !.clientIdCode = Paged(117, 8), !.mifidId = Paged(125, 8), !.allocHandlInst = Paged(133, 1), !.priceType = Paged(134, 1), !.clearingAccount = Paged(135, 14), !.customerAccountRefId = Paged(149, 12), !.memo = Paged(161, 30), !.allocationAccount = Paged(191, 20), !.onBehalfOfCompId = Paged(211, 41), !.onBehalfOfSubId = Paged(252, 41), !.onBehalfOfLocationId = Paged(293, 41)],
         sent  |-> Paged(1, 333) ] >>

(* Cancel Replace Request Message writes every byte where the model places it, and reads it from there *)
LayoutCancelReplaceRequestMessage ==
    \A at \in DOMAIN LaidCancelReplaceRequestMessage :
        LET laid == LaidCancelReplaceRequestMessage[at]
            read == DecodeCancelReplaceRequestMessage(laid.sent)
        IN  /\ EncodeCancelReplaceRequestMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Cancel Request Message laid out: what each field holds, and the bytes the model sends it as *)
LaidCancelRequestMessage ==
    << [ value |-> [ symbol           |-> Placed(1, 4),
                     originatorUserId |-> Placed(5, 20),
                     clOrdId          |-> Placed(25, 8),
                     origClOrdId      |-> Placed(33, 8),
                     side             |-> Placed(41, 1) ],
         sent  |-> Placed(1, 41) ] >>

(* Cancel Request Message writes every byte where the model places it, and reads it from there *)
LayoutCancelRequestMessage ==
    \A at \in DOMAIN LaidCancelRequestMessage :
        LET laid == LaidCancelRequestMessage[at]
            read == DecodeCancelRequestMessage(laid.sent)
        IN  /\ EncodeCancelRequestMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Quote Request Message laid out: what each field holds, and the bytes the model sends it as *)
LaidQuoteRequestMessage ==
    << [ value |-> [ originatorUserId        |-> Placed(1, 20),
                     sideOptional            |-> Placed(21, 1),
                     orderQtyOptional        |-> Placed(22, 8),
                     rfqReqId                |-> Placed(30, 8),
                     symbol                  |-> Placed(38, 4),
                     clearingFirmOptional    |-> Placed(42, 4),
                     clearingAccountOptional |-> Placed(46, 14),
                     onBehalfOfCompId        |-> Placed(60, 41),
                     onBehalfOfSubId         |-> Placed(101, 41),
                     onBehalfOfLocationId    |-> Placed(142, 41) ],
         sent  |-> Placed(1, 182) ] >>

(* Quote Request Message writes every byte where the model places it, and reads it from there *)
LayoutQuoteRequestMessage ==
    \A at \in DOMAIN LaidQuoteRequestMessage :
        LET laid == LaidQuoteRequestMessage[at]
            read == DecodeQuoteRequestMessage(laid.sent)
        IN  /\ EncodeQuoteRequestMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Cross Sides Group laid out: what each field holds, and the bytes the model sends it as *)
LaidCrossSidesGroup ==
    LET first ==
            [ side                           |-> Placed(1, 1),
              clOrdId                        |-> Placed(2, 8),
              giveUpClearingFirm             |-> Placed(10, 4),
              clearingFirm                   |-> Placed(14, 4),
              directElectronicAccess         |-> Placed(18, 1),
              tradingCapacity                |-> Placed(19, 1),
              liquidityProvision             |-> Placed(20, 1),
              commodityDerivIndicator        |-> Placed(21, 1),
              investmentDecision             |-> Placed(22, 8),
              executionDecision              |-> Placed(30, 8),
              clientIdCode                   |-> Placed(38, 8),
              mifidId                        |-> Placed(46, 8),
              selfMatchPreventionId          |-> Placed(54, 8),
              selfMatchPreventionInstruction |-> Placed(62, 1),
              manualOrderIndicator           |-> Placed(63, 1),
              custOrderHandlingInst          |-> Placed(64, 1),
              positionEffect                 |-> Placed(65, 1),
              allocHandlInst                 |-> Placed(66, 1),
              clearingAccount                |-> Placed(67, 14),
              customerAccountRefId           |-> Placed(81, 12),
              memo                           |-> Placed(93, 30),
              allocationAccount              |-> Placed(123, 20),
              onBehalfOfCompId               |-> Placed(143, 41),
              onBehalfOfSubId                |-> Placed(184, 41),
              onBehalfOfLocationId           |-> Placed(225, 41) ]
    IN
    << [ value |-> first,
         sent  |-> Placed(1, 265) ],
       [ value |-> [first EXCEPT !.side = Paged(1, 1), !.clOrdId = Paged(2, 8), !.giveUpClearingFirm = Paged(10, 4), !.clearingFirm = Paged(14, 4), !.directElectronicAccess = Paged(18, 1), !.tradingCapacity = Paged(19, 1), !.liquidityProvision = Paged(20, 1), !.commodityDerivIndicator = Paged(21, 1), !.investmentDecision = Paged(22, 8), !.executionDecision = Paged(30, 8), !.clientIdCode = Paged(38, 8), !.mifidId = Paged(46, 8), !.selfMatchPreventionId = Paged(54, 8), !.selfMatchPreventionInstruction = Paged(62, 1), !.manualOrderIndicator = Paged(63, 1), !.custOrderHandlingInst = Paged(64, 1), !.positionEffect = Paged(65, 1), !.allocHandlInst = Paged(66, 1), !.clearingAccount = Paged(67, 14), !.customerAccountRefId = Paged(81, 12), !.memo = Paged(93, 30), !.allocationAccount = Paged(123, 20), !.onBehalfOfCompId = Paged(143, 41), !.onBehalfOfSubId = Paged(184, 41), !.onBehalfOfLocationId = Paged(225, 41)],
         sent  |-> Paged(1, 265) ] >>

(* Cross Sides Group writes every byte where the model places it, and reads it from there *)
LayoutCrossSidesGroup ==
    \A at \in DOMAIN LaidCrossSidesGroup :
        LET laid == LaidCrossSidesGroup[at]
            read == DecodeCrossSidesGroup(laid.sent)
        IN  /\ EncodeCrossSidesGroup(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Cross Sides Groups laid out: what each field holds, and the bytes the model sends it as *)
LaidCrossSidesGroups ==
    << [ value |-> [ blockLength     |-> Placed(1, 2),
                     crossSidesGroup |-> <<LaidCrossSidesGroup[1].value, LaidCrossSidesGroup[1].value>> ],
         sent  |-> Placed(1, 2) \o <<2, 0>> \o LaidCrossSidesGroup[1].sent \o LaidCrossSidesGroup[1].sent ] >>

(* Cross Sides Groups writes every byte where the model places it, and reads it from there *)
LayoutCrossSidesGroups ==
    \A at \in DOMAIN LaidCrossSidesGroups :
        LET laid == LaidCrossSidesGroups[at]
            read == DecodeCrossSidesGroups(laid.sent)
        IN  /\ EncodeCrossSidesGroups(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Cross Legs Group laid out: what each field holds, and the bytes the model sends it as *)
LaidCrossLegsGroup ==
    << [ value |-> [ legSymbolOptional   |-> Placed(1, 4),
                     legSecurityIdSource |-> Placed(5, 1),
                     legOptAttribute     |-> Placed(6, 4),
                     legQty              |-> Placed(10, 8),
                     legPrice            |-> Placed(18, 8),
                     legSecurityType     |-> Placed(26, 1),
                     legMemoField        |-> Placed(27, 12),
                     legSecurityId       |-> Placed(39, 75) ],
         sent  |-> Placed(1, 113) ] >>

(* Cross Legs Group writes every byte where the model places it, and reads it from there *)
LayoutCrossLegsGroup ==
    \A at \in DOMAIN LaidCrossLegsGroup :
        LET laid == LaidCrossLegsGroup[at]
            read == DecodeCrossLegsGroup(laid.sent)
        IN  /\ EncodeCrossLegsGroup(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Cross Legs Groups laid out: what each field holds, and the bytes the model sends it as *)
LaidCrossLegsGroups ==
    << [ value |-> [ blockLength    |-> Placed(1, 2),
                     crossLegsGroup |-> <<LaidCrossLegsGroup[1].value, LaidCrossLegsGroup[1].value>> ],
         sent  |-> Placed(1, 2) \o <<2, 0>> \o LaidCrossLegsGroup[1].sent \o LaidCrossLegsGroup[1].sent ] >>

(* Cross Legs Groups writes every byte where the model places it, and reads it from there *)
LayoutCrossLegsGroups ==
    \A at \in DOMAIN LaidCrossLegsGroups :
        LET laid == LaidCrossLegsGroups[at]
            read == DecodeCrossLegsGroups(laid.sent)
        IN  /\ EncodeCrossLegsGroups(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* New Order Cross Request Message laid out: what each field holds, and the bytes the model sends it as *)
LaidNewOrderCrossRequestMessage ==
    << [ value |-> [ price              |-> Placed(1, 8),
                     orderQty           |-> Placed(9, 8),
                     symbol             |-> Placed(17, 4),
                     originatorUserId   |-> Placed(21, 20),
                     ordType            |-> Placed(41, 1),
                     crossId            |-> Placed(42, 8),
                     crossType          |-> Placed(50, 1),
                     tradeType          |-> Placed(51, 3),
                     execInst           |-> Placed(54, 1),
                     priceType          |-> Placed(55, 1),
                     bypassMqr          |-> Placed(56, 1),
                     hedgeOnly          |-> Placed(57, 1),
                     benchmarkPrice     |-> Placed(58, 8),
                     benchMarkPriceType |-> Placed(66, 1),
                     timeInForce        |-> Placed(67, 1),
                     transactDetails    |-> Placed(68, 100),
                     transactTime       |-> Placed(168, 8),
                     crossSidesGroups   |-> LaidCrossSidesGroups[1].value,
                     crossLegsGroups    |-> LaidCrossLegsGroups[1].value ],
         sent  |-> Placed(1, 175) \o LaidCrossSidesGroups[1].sent \o LaidCrossLegsGroups[1].sent ] >>

(* New Order Cross Request Message writes every byte where the model places it, and reads it from there *)
LayoutNewOrderCrossRequestMessage ==
    \A at \in DOMAIN LaidNewOrderCrossRequestMessage :
        LET laid == LaidNewOrderCrossRequestMessage[at]
            read == DecodeNewOrderCrossRequestMessage(laid.sent)
        IN  /\ EncodeNewOrderCrossRequestMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Order Mass Cancel Request Message laid out: what each field holds, and the bytes the model sends it as *)
LaidOrderMassCancelRequestMessage ==
    << [ value |-> [ originatorUserId        |-> Placed(1, 20),
                     ordTypeOptional         |-> Placed(21, 1),
                     sideOptional            |-> Placed(22, 1),
                     symbolOptional          |-> Placed(23, 4),
                     clOrdId                 |-> Placed(27, 8),
                     marketTypeIdOptional    |-> Placed(35, 4),
                     priceOptional           |-> Placed(39, 8),
                     massCancelRequestType   |-> Placed(47, 1),
                     timeInForceOptional     |-> Placed(48, 1),
                     onBehalfOfSubIdOptional |-> Placed(49, 41) ],
         sent  |-> Placed(1, 89) ] >>

(* Order Mass Cancel Request Message writes every byte where the model places it, and reads it from there *)
LayoutOrderMassCancelRequestMessage ==
    \A at \in DOMAIN LaidOrderMassCancelRequestMessage :
        LET laid == LaidOrderMassCancelRequestMessage[at]
            read == DecodeOrderMassCancelRequestMessage(laid.sent)
        IN  /\ EncodeOrderMassCancelRequestMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Request Quote Sets Group laid out: what each field holds, and the bytes the model sends it as *)
LaidRequestQuoteSetsGroup ==
    << [ value |-> [ quoteSetId       |-> Placed(1, 4),
                     underlyingSymbol |-> Placed(5, 4),
                     quoteEntryId     |-> Placed(9, 4),
                     symbol           |-> Placed(13, 4),
                     bidPx            |-> Placed(17, 8),
                     offerPx          |-> Placed(25, 8),
                     bidSz            |-> Placed(33, 8),
                     offerSz          |-> Placed(41, 8) ],
         sent  |-> Placed(1, 48) ] >>

(* Request Quote Sets Group writes every byte where the model places it, and reads it from there *)
LayoutRequestQuoteSetsGroup ==
    \A at \in DOMAIN LaidRequestQuoteSetsGroup :
        LET laid == LaidRequestQuoteSetsGroup[at]
            read == DecodeRequestQuoteSetsGroup(laid.sent)
        IN  /\ EncodeRequestQuoteSetsGroup(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Request Quote Sets Groups laid out: what each field holds, and the bytes the model sends it as *)
LaidRequestQuoteSetsGroups ==
    << [ value |-> [ blockLength           |-> Placed(1, 2),
                     requestQuoteSetsGroup |-> <<LaidRequestQuoteSetsGroup[1].value, LaidRequestQuoteSetsGroup[1].value>> ],
         sent  |-> Placed(1, 2) \o <<2, 0>> \o LaidRequestQuoteSetsGroup[1].sent \o LaidRequestQuoteSetsGroup[1].sent ] >>

(* Request Quote Sets Groups writes every byte where the model places it, and reads it from there *)
LayoutRequestQuoteSetsGroups ==
    \A at \in DOMAIN LaidRequestQuoteSetsGroups :
        LET laid == LaidRequestQuoteSetsGroups[at]
            read == DecodeRequestQuoteSetsGroups(laid.sent)
        IN  /\ EncodeRequestQuoteSetsGroups(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Mass Quote Request Message laid out: what each field holds, and the bytes the model sends it as *)
LaidMassQuoteRequestMessage ==
    << [ value |-> [ quoteId                        |-> Placed(1, 8),
                     riskProtectionReset            |-> Placed(9, 1),
                     selfMatchPreventionId          |-> Placed(10, 8),
                     selfMatchPreventionInstruction |-> Placed(18, 1),
                     originatorUserId               |-> Placed(19, 20),
                     directElectronicAccess         |-> Placed(39, 1),
                     tradingCapacity                |-> Placed(40, 1),
                     liquidityProvision             |-> Placed(41, 1),
                     commodityDerivIndicator        |-> Placed(42, 1),
                     investmentDecision             |-> Placed(43, 8),
                     executionDecision              |-> Placed(51, 8),
                     clientIdCode                   |-> Placed(59, 8),
                     mifidId                        |-> Placed(67, 8),
                     requestQuoteSetsGroups         |-> LaidRequestQuoteSetsGroups[1].value ],
         sent  |-> Placed(1, 74) \o LaidRequestQuoteSetsGroups[1].sent ] >>

(* Mass Quote Request Message writes every byte where the model places it, and reads it from there *)
LayoutMassQuoteRequestMessage ==
    \A at \in DOMAIN LaidMassQuoteRequestMessage :
        LET laid == LaidMassQuoteRequestMessage[at]
            read == DecodeMassQuoteRequestMessage(laid.sent)
        IN  /\ EncodeMassQuoteRequestMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Quote Entries Group laid out: what each field holds, and the bytes the model sends it as *)
LaidQuoteEntriesGroup ==
    << [ value |-> [ underlyingSymbolOptional |-> Placed(1, 4),
                     underlyingSecurityId     |-> Placed(5, 4),
                     underlyingProduct        |-> Placed(9, 4) ],
         sent  |-> Placed(1, 12) ] >>

(* Quote Entries Group writes every byte where the model places it, and reads it from there *)
LayoutQuoteEntriesGroup ==
    \A at \in DOMAIN LaidQuoteEntriesGroup :
        LET laid == LaidQuoteEntriesGroup[at]
            read == DecodeQuoteEntriesGroup(laid.sent)
        IN  /\ EncodeQuoteEntriesGroup(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Quote Entries Groups laid out: what each field holds, and the bytes the model sends it as *)
LaidQuoteEntriesGroups ==
    << [ value |-> [ blockLength       |-> Placed(1, 2),
                     quoteEntriesGroup |-> <<LaidQuoteEntriesGroup[1].value, LaidQuoteEntriesGroup[1].value>> ],
         sent  |-> Placed(1, 2) \o <<2, 0>> \o LaidQuoteEntriesGroup[1].sent \o LaidQuoteEntriesGroup[1].sent ] >>

(* Quote Entries Groups writes every byte where the model places it, and reads it from there *)
LayoutQuoteEntriesGroups ==
    \A at \in DOMAIN LaidQuoteEntriesGroups :
        LET laid == LaidQuoteEntriesGroups[at]
            read == DecodeQuoteEntriesGroups(laid.sent)
        IN  /\ EncodeQuoteEntriesGroups(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Quote Cancel Request Message laid out: what each field holds, and the bytes the model sends it as *)
LaidQuoteCancelRequestMessage ==
    << [ value |-> [ quoteId            |-> Placed(1, 8),
                     quoteCancelType    |-> Placed(9, 1),
                     originatorUserId   |-> Placed(10, 20),
                     quoteEntriesGroups |-> LaidQuoteEntriesGroups[1].value ],
         sent  |-> Placed(1, 29) \o LaidQuoteEntriesGroups[1].sent ] >>

(* Quote Cancel Request Message writes every byte where the model places it, and reads it from there *)
LayoutQuoteCancelRequestMessage ==
    \A at \in DOMAIN LaidQuoteCancelRequestMessage :
        LET laid == LaidQuoteCancelRequestMessage[at]
            read == DecodeQuoteCancelRequestMessage(laid.sent)
        IN  /\ EncodeQuoteCancelRequestMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Create Strategy Legs Group laid out: what each field holds, and the bytes the model sends it as *)
LaidCreateStrategyLegsGroup ==
    << [ value |-> [ legSymbol                      |-> Placed(1, 4),
                     legSecurityType                |-> Placed(5, 1),
                     legSide                        |-> Placed(6, 1),
                     legRatioQtyDenominatorOptional |-> Placed(7, 2),
                     legRatioQtyNumeratorOptional   |-> Placed(9, 2),
                     legPrice                       |-> Placed(11, 8),
                     legOptionDelta                 |-> Placed(19, 4) ],
         sent  |-> Placed(1, 22) ] >>

(* Create Strategy Legs Group writes every byte where the model places it, and reads it from there *)
LayoutCreateStrategyLegsGroup ==
    \A at \in DOMAIN LaidCreateStrategyLegsGroup :
        LET laid == LaidCreateStrategyLegsGroup[at]
            read == DecodeCreateStrategyLegsGroup(laid.sent)
        IN  /\ EncodeCreateStrategyLegsGroup(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Create Strategy Legs Groups laid out: what each field holds, and the bytes the model sends it as *)
LaidCreateStrategyLegsGroups ==
    << [ value |-> [ blockLength             |-> Placed(1, 2),
                     createStrategyLegsGroup |-> <<LaidCreateStrategyLegsGroup[1].value, LaidCreateStrategyLegsGroup[1].value>> ],
         sent  |-> Placed(1, 2) \o <<2, 0>> \o LaidCreateStrategyLegsGroup[1].sent \o LaidCreateStrategyLegsGroup[1].sent ] >>

(* Create Strategy Legs Groups writes every byte where the model places it, and reads it from there *)
LayoutCreateStrategyLegsGroups ==
    \A at \in DOMAIN LaidCreateStrategyLegsGroups :
        LET laid == LaidCreateStrategyLegsGroups[at]
            read == DecodeCreateStrategyLegsGroups(laid.sent)
        IN  /\ EncodeCreateStrategyLegsGroups(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Security Definition Request Create Strategy Message laid out: what each field holds, and the bytes the model sends it as *)
LaidSecurityDefinitionRequestCreateStrategyMessage ==
    << [ value |-> [ securityReqId            |-> Placed(1, 4),
                     securityRequestType      |-> Placed(5, 1),
                     marketTypeId             |-> Placed(6, 4),
                     securitySubTypeOptional  |-> Placed(10, 2),
                     productIdOptional        |-> Placed(12, 4),
                     startDate                |-> Placed(16, 2),
                     endDate                  |-> Placed(18, 2),
                     securityType             |-> Placed(20, 1),
                     createStrategyLegsGroups |-> LaidCreateStrategyLegsGroups[1].value ],
         sent  |-> Placed(1, 20) \o LaidCreateStrategyLegsGroups[1].sent ] >>

(* Security Definition Request Create Strategy Message writes every byte where the model places it, and reads it from there *)
LayoutSecurityDefinitionRequestCreateStrategyMessage ==
    \A at \in DOMAIN LaidSecurityDefinitionRequestCreateStrategyMessage :
        LET laid == LaidSecurityDefinitionRequestCreateStrategyMessage[at]
            read == DecodeSecurityDefinitionRequestCreateStrategyMessage(laid.sent)
        IN  /\ EncodeSecurityDefinitionRequestCreateStrategyMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Security Definition Request Create Flex Message laid out: what each field holds, and the bytes the model sends it as *)
LaidSecurityDefinitionRequestCreateFlexMessage ==
    << [ value |-> [ securityReqId       |-> Placed(1, 4),
                     securityRequestType |-> Placed(5, 1),
                     marketTypeId        |-> Placed(6, 4),
                     securityType        |-> Placed(10, 1),
                     maturityDate        |-> Placed(11, 2),
                     productIdOptional   |-> Placed(13, 4),
                     symbolOptional      |-> Placed(17, 4),
                     strikePrice         |-> Placed(21, 8) ],
         sent  |-> Placed(1, 28) ] >>

(* Security Definition Request Create Flex Message writes every byte where the model places it, and reads it from there *)
LayoutSecurityDefinitionRequestCreateFlexMessage ==
    \A at \in DOMAIN LaidSecurityDefinitionRequestCreateFlexMessage :
        LET laid == LaidSecurityDefinitionRequestCreateFlexMessage[at]
            read == DecodeSecurityDefinitionRequestCreateFlexMessage(laid.sent)
        IN  /\ EncodeSecurityDefinitionRequestCreateFlexMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Exec Id order Exec Id laid out: what each field holds, and the bytes the model sends it as *)
LaidExecIdOrderExecId ==
    << [ value |-> [ systemId                 |-> Placed(1, 8),
                     systemSequenceId         |-> Placed(9, 4),
                     transactTimeUtcTimestamp |-> Placed(13, 8) ],
         sent  |-> Placed(1, 20) ] >>

(* Exec Id order Exec Id writes every byte where the model places it, and reads it from there *)
LayoutExecIdOrderExecId ==
    \A at \in DOMAIN LaidExecIdOrderExecId :
        LET laid == LaidExecIdOrderExecId[at]
            read == DecodeExecIdOrderExecId(laid.sent)
        IN  /\ EncodeExecIdOrderExecId(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Orig Order Id laid out: what each field holds, and the bytes the model sends it as *)
LaidOrigOrderId ==
    << [ value |-> [ originalSystemId          |-> Placed(1, 8),
                     originalCreationTimestamp |-> Placed(9, 8) ],
         sent  |-> Placed(1, 16) ] >>

(* Orig Order Id writes every byte where the model places it, and reads it from there *)
LayoutOrigOrderId ==
    \A at \in DOMAIN LaidOrigOrderId :
        LET laid == LaidOrigOrderId[at]
            read == DecodeOrigOrderId(laid.sent)
        IN  /\ EncodeOrigOrderId(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Execution Report New Message laid out: what each field holds, and the bytes the model sends it as *)
LaidExecutionReportNewMessage ==
    << [ value |-> [ originatorUserId  |-> Placed(1, 20),
                     execIdOrderExecId |-> LaidExecIdOrderExecId[1].value,
                     clOrdId           |-> Placed(41, 8),
                     symbol            |-> Placed(49, 4),
                     ordType           |-> Placed(53, 1),
                     side              |-> Placed(54, 1),
                     origOrderId       |-> LaidOrigOrderId[1].value,
                     leavesQty         |-> Placed(71, 8),
                     priceOptional     |-> Placed(79, 8),
                     meAcceptanceTime  |-> Placed(87, 8),
                     timePriority      |-> Placed(95, 8),
                     orderStatus       |-> Placed(103, 1),
                     memo              |-> Placed(104, 30) ],
         sent  |-> Placed(1, 20) \o LaidExecIdOrderExecId[1].sent \o Placed(41, 14) \o LaidOrigOrderId[1].sent \o Placed(71, 63) ] >>

(* Execution Report New Message writes every byte where the model places it, and reads it from there *)
LayoutExecutionReportNewMessage ==
    \A at \in DOMAIN LaidExecutionReportNewMessage :
        LET laid == LaidExecutionReportNewMessage[at]
            read == DecodeExecutionReportNewMessage(laid.sent)
        IN  /\ EncodeExecutionReportNewMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Exec Id order Exec Id laid out: what each field holds, and the bytes the model sends it as *)
LaidExecIdOrderExecId2 ==
    << [ value |-> [ systemId                 |-> Placed(1, 8),
                     systemSequenceId         |-> Placed(9, 4),
                     transactTimeUtcTimestamp |-> Placed(13, 8) ],
         sent  |-> Placed(1, 20) ] >>

(* Exec Id order Exec Id writes every byte where the model places it, and reads it from there *)
LayoutExecIdOrderExecId2 ==
    \A at \in DOMAIN LaidExecIdOrderExecId2 :
        LET laid == LaidExecIdOrderExecId2[at]
            read == DecodeExecIdOrderExecId2(laid.sent)
        IN  /\ EncodeExecIdOrderExecId2(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Orig Order Id laid out: what each field holds, and the bytes the model sends it as *)
LaidOrigOrderId2 ==
    << [ value |-> [ originalSystemId          |-> Placed(1, 8),
                     originalCreationTimestamp |-> Placed(9, 8) ],
         sent  |-> Placed(1, 16) ] >>

(* Orig Order Id writes every byte where the model places it, and reads it from there *)
LayoutOrigOrderId2 ==
    \A at \in DOMAIN LaidOrigOrderId2 :
        LET laid == LaidOrigOrderId2[at]
            read == DecodeOrigOrderId2(laid.sent)
        IN  /\ EncodeOrigOrderId2(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Execution Report Modify Message laid out: what each field holds, and the bytes the model sends it as *)
LaidExecutionReportModifyMessage ==
    << [ value |-> [ originatorUserId       |-> Placed(1, 20),
                     execIdOrderExecId      |-> LaidExecIdOrderExecId2[1].value,
                     clOrdId                |-> Placed(41, 8),
                     symbol                 |-> Placed(49, 4),
                     ordType                |-> Placed(53, 1),
                     side                   |-> Placed(54, 1),
                     origOrderId            |-> LaidOrigOrderId2[1].value,
                     origClOrdIdOptional    |-> Placed(71, 8),
                     leavesQty              |-> Placed(79, 8),
                     cumQty                 |-> Placed(87, 8),
                     priceOptional          |-> Placed(95, 8),
                     meAcceptanceTime       |-> Placed(103, 8),
                     timePriority           |-> Placed(111, 8),
                     execType               |-> Placed(119, 1),
                     orderStatus            |-> Placed(120, 1),
                     orderState             |-> Placed(121, 1),
                     execRestatementReason  |-> Placed(122, 1),
                     orderModificationFlags |-> Placed(123, 1),
                     memo                   |-> Placed(124, 30) ],
         sent  |-> Placed(1, 20) \o LaidExecIdOrderExecId2[1].sent \o Placed(41, 14) \o LaidOrigOrderId2[1].sent \o Placed(71, 83) ] >>

(* Execution Report Modify Message writes every byte where the model places it, and reads it from there *)
LayoutExecutionReportModifyMessage ==
    \A at \in DOMAIN LaidExecutionReportModifyMessage :
        LET laid == LaidExecutionReportModifyMessage[at]
            read == DecodeExecutionReportModifyMessage(laid.sent)
        IN  /\ EncodeExecutionReportModifyMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Exec Id order Exec Id laid out: what each field holds, and the bytes the model sends it as *)
LaidExecIdOrderExecId3 ==
    << [ value |-> [ systemId                 |-> Placed(1, 8),
                     systemSequenceId         |-> Placed(9, 4),
                     transactTimeUtcTimestamp |-> Placed(13, 8) ],
         sent  |-> Placed(1, 20) ] >>

(* Exec Id order Exec Id writes every byte where the model places it, and reads it from there *)
LayoutExecIdOrderExecId3 ==
    \A at \in DOMAIN LaidExecIdOrderExecId3 :
        LET laid == LaidExecIdOrderExecId3[at]
            read == DecodeExecIdOrderExecId3(laid.sent)
        IN  /\ EncodeExecIdOrderExecId3(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Orig Order Id laid out: what each field holds, and the bytes the model sends it as *)
LaidOrigOrderId3 ==
    << [ value |-> [ originalSystemId          |-> Placed(1, 8),
                     originalCreationTimestamp |-> Placed(9, 8) ],
         sent  |-> Placed(1, 16) ] >>

(* Orig Order Id writes every byte where the model places it, and reads it from there *)
LayoutOrigOrderId3 ==
    \A at \in DOMAIN LaidOrigOrderId3 :
        LET laid == LaidOrigOrderId3[at]
            read == DecodeOrigOrderId3(laid.sent)
        IN  /\ EncodeOrigOrderId3(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Execution Report Cancel Message laid out: what each field holds, and the bytes the model sends it as *)
LaidExecutionReportCancelMessage ==
    << [ value |-> [ originatorUserId    |-> Placed(1, 20),
                     execIdOrderExecId   |-> LaidExecIdOrderExecId3[1].value,
                     clOrdId             |-> Placed(41, 8),
                     symbol              |-> Placed(49, 4),
                     ordType             |-> Placed(53, 1),
                     side                |-> Placed(54, 1),
                     origOrderId         |-> LaidOrigOrderId3[1].value,
                     origClOrdIdOptional |-> Placed(71, 8),
                     meAcceptanceTime    |-> Placed(79, 8),
                     exchangeCode        |-> Placed(87, 4),
                     cancelReason        |-> Placed(91, 1),
                     crossIdOptional     |-> Placed(92, 8),
                     text                |-> Placed(100, 100) ],
         sent  |-> Placed(1, 20) \o LaidExecIdOrderExecId3[1].sent \o Placed(41, 14) \o LaidOrigOrderId3[1].sent \o Placed(71, 129) ] >>

(* Execution Report Cancel Message writes every byte where the model places it, and reads it from there *)
LayoutExecutionReportCancelMessage ==
    \A at \in DOMAIN LaidExecutionReportCancelMessage :
        LET laid == LaidExecutionReportCancelMessage[at]
            read == DecodeExecutionReportCancelMessage(laid.sent)
        IN  /\ EncodeExecutionReportCancelMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Exec Id order Exec Id laid out: what each field holds, and the bytes the model sends it as *)
LaidExecIdOrderExecId4 ==
    << [ value |-> [ systemId                 |-> Placed(1, 8),
                     systemSequenceId         |-> Placed(9, 4),
                     transactTimeUtcTimestamp |-> Placed(13, 8) ],
         sent  |-> Placed(1, 20) ] >>

(* Exec Id order Exec Id writes every byte where the model places it, and reads it from there *)
LayoutExecIdOrderExecId4 ==
    \A at \in DOMAIN LaidExecIdOrderExecId4 :
        LET laid == LaidExecIdOrderExecId4[at]
            read == DecodeExecIdOrderExecId4(laid.sent)
        IN  /\ EncodeExecIdOrderExecId4(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Orig Order Id laid out: what each field holds, and the bytes the model sends it as *)
LaidOrigOrderId4 ==
    << [ value |-> [ originalSystemId          |-> Placed(1, 8),
                     originalCreationTimestamp |-> Placed(9, 8) ],
         sent  |-> Placed(1, 16) ] >>

(* Orig Order Id writes every byte where the model places it, and reads it from there *)
LayoutOrigOrderId4 ==
    \A at \in DOMAIN LaidOrigOrderId4 :
        LET laid == LaidOrigOrderId4[at]
            read == DecodeOrigOrderId4(laid.sent)
        IN  /\ EncodeOrigOrderId4(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Execution Report Reject Message laid out: what each field holds, and the bytes the model sends it as *)
LaidExecutionReportRejectMessage ==
    << [ value |-> [ originatorUserId    |-> Placed(1, 20),
                     execIdOrderExecId   |-> LaidExecIdOrderExecId4[1].value,
                     clOrdId             |-> Placed(41, 8),
                     symbol              |-> Placed(49, 4),
                     ordTypeOptional     |-> Placed(53, 1),
                     side                |-> Placed(54, 1),
                     origOrderId         |-> LaidOrigOrderId4[1].value,
                     origClOrdIdOptional |-> Placed(71, 8),
                     orderStatus         |-> Placed(79, 1),
                     rejectResponseTo    |-> Placed(80, 1),
                     rejectReason        |-> Placed(81, 1),
                     exchangeCode        |-> Placed(82, 4),
                     memo                |-> Placed(86, 30),
                     text                |-> Placed(116, 100) ],
         sent  |-> Placed(1, 20) \o LaidExecIdOrderExecId4[1].sent \o Placed(41, 14) \o LaidOrigOrderId4[1].sent \o Placed(71, 145) ] >>

(* Execution Report Reject Message writes every byte where the model places it, and reads it from there *)
LayoutExecutionReportRejectMessage ==
    \A at \in DOMAIN LaidExecutionReportRejectMessage :
        LET laid == LaidExecutionReportRejectMessage[at]
            read == DecodeExecutionReportRejectMessage(laid.sent)
        IN  /\ EncodeExecutionReportRejectMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Exec Id order Exec Id laid out: what each field holds, and the bytes the model sends it as *)
LaidExecIdOrderExecId5 ==
    << [ value |-> [ systemId                 |-> Placed(1, 8),
                     systemSequenceId         |-> Placed(9, 4),
                     transactTimeUtcTimestamp |-> Placed(13, 8) ],
         sent  |-> Placed(1, 20) ] >>

(* Exec Id order Exec Id writes every byte where the model places it, and reads it from there *)
LayoutExecIdOrderExecId5 ==
    \A at \in DOMAIN LaidExecIdOrderExecId5 :
        LET laid == LaidExecIdOrderExecId5[at]
            read == DecodeExecIdOrderExecId5(laid.sent)
        IN  /\ EncodeExecIdOrderExecId5(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Orig Order Id laid out: what each field holds, and the bytes the model sends it as *)
LaidOrigOrderId5 ==
    << [ value |-> [ originalSystemId          |-> Placed(1, 8),
                     originalCreationTimestamp |-> Placed(9, 8) ],
         sent  |-> Placed(1, 16) ] >>

(* Orig Order Id writes every byte where the model places it, and reads it from there *)
LayoutOrigOrderId5 ==
    \A at \in DOMAIN LaidOrigOrderId5 :
        LET laid == LaidOrigOrderId5[at]
            read == DecodeOrigOrderId5(laid.sent)
        IN  /\ EncodeOrigOrderId5(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Execution Report Snapshot Message laid out: what each field holds, and the bytes the model sends it as *)
LaidExecutionReportSnapshotMessage ==
    LET first ==
            [ originatorUserId               |-> Placed(1, 20),
              execIdOrderExecId              |-> LaidExecIdOrderExecId5[1].value,
              clOrdId                        |-> Placed(41, 8),
              symbol                         |-> Placed(49, 4),
              ordType                        |-> Placed(53, 1),
              side                           |-> Placed(54, 1),
              origOrderId                    |-> LaidOrigOrderId5[1].value,
              maxShow                        |-> Placed(71, 8),
              leavesQty                      |-> Placed(79, 8),
              cumQty                         |-> Placed(87, 8),
              priceOptional                  |-> Placed(95, 8),
              stopPx                         |-> Placed(103, 8),
              expireDate                     |-> Placed(111, 2),
              timePriority                   |-> Placed(113, 8),
              timeInForce                    |-> Placed(121, 1),
              orderStatus                    |-> Placed(122, 1),
              orderState                     |-> Placed(123, 1),
              giveUpClearingFirm             |-> Placed(124, 4),
              clearingFirmOptional           |-> Placed(128, 4),
              directElectronicAccess         |-> Placed(132, 1),
              tradingCapacity                |-> Placed(133, 1),
              liquidityProvision             |-> Placed(134, 1),
              commodityDerivIndicator        |-> Placed(135, 1),
              investmentDecision             |-> Placed(136, 8),
              executionDecision              |-> Placed(144, 8),
              clientIdCode                   |-> Placed(152, 8),
              mifidId                        |-> Placed(160, 8),
              selfMatchPreventionId          |-> Placed(168, 8),
              selfMatchPreventionInstruction |-> Placed(176, 1),
              manualOrderIndicator           |-> Placed(177, 1),
              execInst                       |-> Placed(178, 1),
              custOrderHandlingInst          |-> Placed(179, 1),
              positionEffect                 |-> Placed(180, 1),
              allocHandlInst                 |-> Placed(181, 1),
              clearingAccountOptional        |-> Placed(182, 14),
              customerAccountRefId           |-> Placed(196, 12),
              memo                           |-> Placed(208, 30),
              allocationAccount              |-> Placed(238, 20),
              onBehalfOfCompId               |-> Placed(258, 41),
              onBehalfOfSubIdOptional        |-> Placed(299, 41),
              onBehalfOfLocationIdOptional   |-> Placed(340, 41) ]
    IN
    << [ value |-> first,
         sent  |-> Placed(1, 20) \o LaidExecIdOrderExecId5[1].sent \o Placed(41, 14) \o LaidOrigOrderId5[1].sent \o Placed(71, 310) ],
       [ value |-> [first EXCEPT !.originatorUserId = Paged(1, 20), !.clOrdId = Paged(41, 8), !.symbol = Paged(49, 4), !.ordType = Paged(53, 1), !.side = Paged(54, 1), !.maxShow = Paged(71, 8), !.leavesQty = Paged(79, 8), !.cumQty = Paged(87, 8), !.priceOptional = Paged(95, 8), !.stopPx = Paged(103, 8), !.expireDate = Paged(111, 2), !.timePriority = Paged(113, 8), !.timeInForce = Paged(121, 1), !.orderStatus = Paged(122, 1), !.orderState = Paged(123, 1), !.giveUpClearingFirm = Paged(124, 4), !.clearingFirmOptional = Paged(128, 4), !.directElectronicAccess = Paged(132, 1), !.tradingCapacity = Paged(133, 1), !.liquidityProvision = Paged(134, 1), !.commodityDerivIndicator = Paged(135, 1), !.investmentDecision = Paged(136, 8), !.executionDecision = Paged(144, 8), !.clientIdCode = Paged(152, 8), !.mifidId = Paged(160, 8), !.selfMatchPreventionId = Paged(168, 8), !.selfMatchPreventionInstruction = Paged(176, 1), !.manualOrderIndicator = Paged(177, 1), !.execInst = Paged(178, 1), !.custOrderHandlingInst = Paged(179, 1), !.positionEffect = Paged(180, 1), !.allocHandlInst = Paged(181, 1), !.clearingAccountOptional = Paged(182, 14), !.customerAccountRefId = Paged(196, 12), !.memo = Paged(208, 30), !.allocationAccount = Paged(238, 20), !.onBehalfOfCompId = Paged(258, 41), !.onBehalfOfSubIdOptional = Paged(299, 41), !.onBehalfOfLocationIdOptional = Paged(340, 41)],
         sent  |-> Paged(1, 20) \o LaidExecIdOrderExecId5[1].sent \o Paged(41, 14) \o LaidOrigOrderId5[1].sent \o Paged(71, 310) ] >>

(* Execution Report Snapshot Message writes every byte where the model places it, and reads it from there *)
LayoutExecutionReportSnapshotMessage ==
    \A at \in DOMAIN LaidExecutionReportSnapshotMessage :
        LET laid == LaidExecutionReportSnapshotMessage[at]
            read == DecodeExecutionReportSnapshotMessage(laid.sent)
        IN  /\ EncodeExecutionReportSnapshotMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Orig Order Id laid out: what each field holds, and the bytes the model sends it as *)
LaidOrigOrderId6 ==
    << [ value |-> [ originalSystemId          |-> Placed(1, 8),
                     originalCreationTimestamp |-> Placed(9, 8) ],
         sent  |-> Placed(1, 16) ] >>

(* Orig Order Id writes every byte where the model places it, and reads it from there *)
LayoutOrigOrderId6 ==
    \A at \in DOMAIN LaidOrigOrderId6 :
        LET laid == LaidOrigOrderId6[at]
            read == DecodeOrigOrderId6(laid.sent)
        IN  /\ EncodeOrigOrderId6(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Execution Report Trade Message laid out: what each field holds, and the bytes the model sends it as *)
LaidExecutionReportTradeMessage ==
    << [ value |-> [ originatorUserId        |-> Placed(1, 20),
                     execIdInt64             |-> Placed(21, 8),
                     clOrdId                 |-> Placed(29, 8),
                     symbol                  |-> Placed(37, 4),
                     ordType                 |-> Placed(41, 1),
                     side                    |-> Placed(42, 1),
                     orderId                 |-> Placed(43, 8),
                     origOrderId             |-> LaidOrigOrderId6[1].value,
                     leavesQty               |-> Placed(67, 8),
                     cumQty                  |-> Placed(75, 8),
                     lastPx                  |-> Placed(83, 8),
                     lastShares              |-> Placed(91, 8),
                     transactTime            |-> Placed(99, 8),
                     numOfLots               |-> Placed(107, 8),
                     execType                |-> Placed(115, 1),
                     tradeFlags              |-> Placed(116, 1),
                     clearingFirmOptional    |-> Placed(117, 4),
                     clearingAccountOptional |-> Placed(121, 14),
                     memo                    |-> Placed(135, 30),
                     execRefId               |-> Placed(165, 8),
                     noLegExecutions         |-> Placed(173, 2),
                     secondaryExecId         |-> Placed(175, 8),
                     linkExecId              |-> Placed(183, 8),
                     lastParPx               |-> Placed(191, 8),
                     deliveryStartDate       |-> Placed(199, 8),
                     deliveryEndDate         |-> Placed(207, 8),
                     crossIdOptional         |-> Placed(215, 8),
                     crossTypeOptional       |-> Placed(223, 1),
                     waiverIndicator         |-> Placed(224, 1),
                     tradeType               |-> Placed(225, 3) ],
         sent  |-> Placed(1, 50) \o LaidOrigOrderId6[1].sent \o Placed(67, 161) ] >>

(* Execution Report Trade Message writes every byte where the model places it, and reads it from there *)
LayoutExecutionReportTradeMessage ==
    \A at \in DOMAIN LaidExecutionReportTradeMessage :
        LET laid == LaidExecutionReportTradeMessage[at]
            read == DecodeExecutionReportTradeMessage(laid.sent)
        IN  /\ EncodeExecutionReportTradeMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Quote Report Message laid out: what each field holds, and the bytes the model sends it as *)
LaidQuoteReportMessage ==
    << [ value |-> [ originatorUserId  |-> Placed(1, 20),
                     sideOptional      |-> Placed(21, 1),
                     symbol            |-> Placed(22, 4),
                     rfqReqId          |-> Placed(26, 8),
                     rfqSystemId       |-> Placed(34, 8),
                     transactTime      |-> Placed(42, 8),
                     orderQtyOptional  |-> Placed(50, 8),
                     quoteAckStatus    |-> Placed(58, 2),
                     quoteRejectReason |-> Placed(60, 1) ],
         sent  |-> Placed(1, 60) ] >>

(* Quote Report Message writes every byte where the model places it, and reads it from there *)
LayoutQuoteReportMessage ==
    \A at \in DOMAIN LaidQuoteReportMessage :
        LET laid == LaidQuoteReportMessage[at]
            read == DecodeQuoteReportMessage(laid.sent)
        IN  /\ EncodeQuoteReportMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* New Order Cross Report Message laid out: what each field holds, and the bytes the model sends it as *)
LaidNewOrderCrossReportMessage ==
    << [ value |-> [ originatorUserId |-> Placed(1, 20),
                     symbol           |-> Placed(21, 4),
                     crossId          |-> Placed(25, 8),
                     transactTime     |-> Placed(33, 8),
                     rfcStatus        |-> Placed(41, 1),
                     exchangeCode     |-> Placed(42, 4),
                     text             |-> Placed(46, 100) ],
         sent  |-> Placed(1, 145) ] >>

(* New Order Cross Report Message writes every byte where the model places it, and reads it from there *)
LayoutNewOrderCrossReportMessage ==
    \A at \in DOMAIN LaidNewOrderCrossReportMessage :
        LET laid == LaidNewOrderCrossReportMessage[at]
            read == DecodeNewOrderCrossReportMessage(laid.sent)
        IN  /\ EncodeNewOrderCrossReportMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Order Mass Cancel Report Message laid out: what each field holds, and the bytes the model sends it as *)
LaidOrderMassCancelReportMessage ==
    << [ value |-> [ originatorUserId       |-> Placed(1, 20),
                     symbolOptional         |-> Placed(21, 4),
                     clOrdId                |-> Placed(25, 8),
                     transactTime           |-> Placed(33, 8),
                     marketTypeIdOptional   |-> Placed(41, 4),
                     massCancelRequestType  |-> Placed(45, 1),
                     massCancelResponse     |-> Placed(46, 1),
                     massCancelRejectReason |-> Placed(47, 1),
                     exchangeCode           |-> Placed(48, 4),
                     text                   |-> Placed(52, 100) ],
         sent  |-> Placed(1, 151) ] >>

(* Order Mass Cancel Report Message writes every byte where the model places it, and reads it from there *)
LayoutOrderMassCancelReportMessage ==
    \A at \in DOMAIN LaidOrderMassCancelReportMessage :
        LET laid == LaidOrderMassCancelReportMessage[at]
            read == DecodeOrderMassCancelReportMessage(laid.sent)
        IN  /\ EncodeOrderMassCancelReportMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Report Quote Sets Group laid out: what each field holds, and the bytes the model sends it as *)
LaidReportQuoteSetsGroup ==
    << [ value |-> [ quoteSetId                 |-> Placed(1, 4),
                     underlyingSymbol           |-> Placed(5, 4),
                     quoteEntryId               |-> Placed(9, 4),
                     symbol                     |-> Placed(13, 4),
                     quoteEntryRejectReason     |-> Placed(17, 1),
                     quoteEntryExchangeCode     |-> Placed(18, 4),
                     quoteEntryRejectReasonText |-> Placed(22, 100) ],
         sent  |-> Placed(1, 121) ] >>

(* Report Quote Sets Group writes every byte where the model places it, and reads it from there *)
LayoutReportQuoteSetsGroup ==
    \A at \in DOMAIN LaidReportQuoteSetsGroup :
        LET laid == LaidReportQuoteSetsGroup[at]
            read == DecodeReportQuoteSetsGroup(laid.sent)
        IN  /\ EncodeReportQuoteSetsGroup(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Report Quote Sets Groups laid out: what each field holds, and the bytes the model sends it as *)
LaidReportQuoteSetsGroups ==
    << [ value |-> [ blockLength          |-> Placed(1, 2),
                     reportQuoteSetsGroup |-> <<LaidReportQuoteSetsGroup[1].value, LaidReportQuoteSetsGroup[1].value>> ],
         sent  |-> Placed(1, 2) \o <<2, 0>> \o LaidReportQuoteSetsGroup[1].sent \o LaidReportQuoteSetsGroup[1].sent ] >>

(* Report Quote Sets Groups writes every byte where the model places it, and reads it from there *)
LayoutReportQuoteSetsGroups ==
    \A at \in DOMAIN LaidReportQuoteSetsGroups :
        LET laid == LaidReportQuoteSetsGroups[at]
            read == DecodeReportQuoteSetsGroups(laid.sent)
        IN  /\ EncodeReportQuoteSetsGroups(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Mass Quote Report Message laid out: what each field holds, and the bytes the model sends it as *)
LaidMassQuoteReportMessage ==
    << [ value |-> [ quoteId                  |-> Placed(1, 8),
                     originatorUserId         |-> Placed(9, 20),
                     riskProtectionReset      |-> Placed(29, 1),
                     quoteAckStatus           |-> Placed(30, 2),
                     quoteRejectReason        |-> Placed(32, 1),
                     transactTimeOptional     |-> Placed(33, 8),
                     meAcceptanceTimeOptional |-> Placed(41, 8),
                     exchangeCode             |-> Placed(49, 4),
                     text                     |-> Placed(53, 100),
                     reportQuoteSetsGroups    |-> LaidReportQuoteSetsGroups[1].value ],
         sent  |-> Placed(1, 152) \o LaidReportQuoteSetsGroups[1].sent ] >>

(* Mass Quote Report Message writes every byte where the model places it, and reads it from there *)
LayoutMassQuoteReportMessage ==
    \A at \in DOMAIN LaidMassQuoteReportMessage :
        LET laid == LaidMassQuoteReportMessage[at]
            read == DecodeMassQuoteReportMessage(laid.sent)
        IN  /\ EncodeMassQuoteReportMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Resend Request Message laid out: what each field holds, and the bytes the model sends it as *)
LaidResendRequestMessage ==
    << [ value |-> [ beginSeqNo |-> Placed(1, 4),
                     endSeqNo   |-> Placed(5, 4) ],
         sent  |-> Placed(1, 8) ] >>

(* Resend Request Message writes every byte where the model places it, and reads it from there *)
LayoutResendRequestMessage ==
    \A at \in DOMAIN LaidResendRequestMessage :
        LET laid == LaidResendRequestMessage[at]
            read == DecodeResendRequestMessage(laid.sent)
        IN  /\ EncodeResendRequestMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Resend Report Message laid out: what each field holds, and the bytes the model sends it as *)
LaidResendReportMessage ==
    << [ value |-> [ beginSeqNo   |-> Placed(1, 4),
                     endSeqNo     |-> Placed(5, 4),
                     status       |-> Placed(9, 1),
                     exchangeCode |-> Placed(10, 4),
                     text         |-> Placed(14, 100) ],
         sent  |-> Placed(1, 113) ] >>

(* Resend Report Message writes every byte where the model places it, and reads it from there *)
LayoutResendReportMessage ==
    \A at \in DOMAIN LaidResendReportMessage :
        LET laid == LaidResendReportMessage[at]
            read == DecodeResendReportMessage(laid.sent)
        IN  /\ EncodeResendReportMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Sequence Reset Message laid out: what each field holds, and the bytes the model sends it as *)
LaidSequenceResetMessage ==
    << [ value |-> [ newSeqNo    |-> Placed(1, 4),
                     gapFillFlag |-> Placed(5, 1) ],
         sent  |-> Placed(1, 5) ] >>

(* Sequence Reset Message writes every byte where the model places it, and reads it from there *)
LayoutSequenceResetMessage ==
    \A at \in DOMAIN LaidSequenceResetMessage :
        LET laid == LaidSequenceResetMessage[at]
            read == DecodeSequenceResetMessage(laid.sent)
        IN  /\ EncodeSequenceResetMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Simple Open Frame laid out: what each field holds, and the bytes the model sends it as *)
LaidSimpleOpenFrame ==
    LET first ==
            [ encodingType |-> Placed(3, 2),
              blockLength  |-> Placed(5, 2),
              schemaId     |-> Placed(9, 2),
              version      |-> Placed(11, 2),
              sequenceId   |-> Placed(13, 4),
              sendTime     |-> Placed(17, 8),
              headerFlags  |-> Placed(25, 1),
              payload      |-> [tag |-> SimpleOpenFramingHeaderMessageCode, body |-> LaidSimpleOpenFramingHeaderMessage[1].value] ]
    IN
    << [ value |-> first,
         sent  |-> <<29, 0>> \o Placed(3, 4) \o <<0, 0>> \o Placed(9, 17) \o LaidSimpleOpenFramingHeaderMessage[1].sent ],
       [ value |-> [first EXCEPT !.payload = [tag |-> LogonRequestMessageCode, body |-> LaidLogonRequestMessage[1].value]],
         sent  |-> <<5, 1>> \o Placed(3, 4) \o <<1, 0>> \o Placed(9, 17) \o LaidLogonRequestMessage[1].sent ],
       [ value |-> [first EXCEPT !.payload = [tag |-> LogonReportMessageCode, body |-> LaidLogonReportMessage[1].value]],
         sent  |-> <<152, 0>> \o Placed(3, 4) \o <<101, 0>> \o Placed(9, 17) \o LaidLogonReportMessage[1].sent ],
       [ value |-> [first EXCEPT !.payload = [tag |-> LogoutRequestMessageCode, body |-> LaidLogoutRequestMessage[1].value]],
         sent  |-> <<45, 0>> \o Placed(3, 4) \o <<13, 0>> \o Placed(9, 17) \o LaidLogoutRequestMessage[1].sent ],
       [ value |-> [first EXCEPT !.payload = [tag |-> LogoutReportMessageCode, body |-> LaidLogoutReportMessage[1].value]],
         sent  |-> <<149, 0>> \o Placed(3, 4) \o <<113, 0>> \o Placed(9, 17) \o LaidLogoutReportMessage[1].sent ],
       [ value |-> [first EXCEPT !.payload = [tag |-> HeartBeatMessageCode, body |-> [empty |-> 0]]],
         sent  |-> <<25, 0>> \o Placed(3, 4) \o <<51, 0>> \o Placed(9, 17) ],
       [ value |-> [first EXCEPT !.payload = [tag |-> ErrorMessageCode, body |-> LaidErrorMessage[1].value]],
         sent  |-> <<154, 0>> \o Placed(3, 4) \o <<114, 0>> \o Placed(9, 17) \o LaidErrorMessage[1].sent ],
       [ value |-> [first EXCEPT !.payload = [tag |-> NewsMessageCode, body |-> LaidNewsMessage[1].value]],
         sent  |-> <<54, 0>> \o Placed(3, 4) \o <<116, 0>> \o Placed(9, 17) \o LaidNewsMessage[1].sent ],
       [ value |-> [first EXCEPT !.payload = [tag |-> SecurityDefinitionReportStrategyMessageCode, body |-> LaidSecurityDefinitionReportStrategyMessage[1].value]],
         sent  |-> <<133, 1>> \o Placed(3, 4) \o <<112, 0>> \o Placed(9, 17) \o LaidSecurityDefinitionReportStrategyMessage[1].sent ],
       [ value |-> [first EXCEPT !.payload = [tag |-> SecurityDefinitionReportMessageCode, body |-> LaidSecurityDefinitionReportMessage[1].value]],
         sent  |-> <<164, 1>> \o Placed(3, 4) \o <<115, 0>> \o Placed(9, 17) \o LaidSecurityDefinitionReportMessage[1].sent ],
       [ value |-> [first EXCEPT !.payload = [tag |-> SecurityDefinitionRejectMessageCode, body |-> LaidSecurityDefinitionRejectMessage[1].value]],
         sent  |-> <<140, 0>> \o Placed(3, 4) \o <<155, 0>> \o Placed(9, 17) \o LaidSecurityDefinitionRejectMessage[1].sent ],
       [ value |-> [first EXCEPT !.payload = [tag |-> SecurityDefinitionRequestMessageCode, body |-> LaidSecurityDefinitionRequestMessage[1].value]],
         sent  |-> <<34, 0>> \o Placed(3, 4) \o <<15, 0>> \o Placed(9, 17) \o LaidSecurityDefinitionRequestMessage[1].sent ],
       [ value |-> [first EXCEPT !.payload = [tag |-> SecurityDefinitionReportProductMessageCode, body |-> LaidSecurityDefinitionReportProductMessage[1].value]],
         sent  |-> <<89, 0>> \o Placed(3, 4) \o <<154, 0>> \o Placed(9, 17) \o LaidSecurityDefinitionReportProductMessage[1].sent ],
       [ value |-> [first EXCEPT !.payload = [tag |-> IpRequestMessageCode, body |-> LaidIpRequestMessage[1].value]],
         sent  |-> <<73, 0>> \o Placed(3, 4) \o <<209, 7>> \o Placed(9, 17) \o LaidIpRequestMessage[1].sent ],
       [ value |-> [first EXCEPT !.payload = [tag |-> IpReportMessageCode, body |-> LaidIpReportMessage[1].value]],
         sent  |-> <<53, 1>> \o Placed(3, 4) \o <<210, 7>> \o Placed(9, 17) \o LaidIpReportMessage[1].sent ],
       [ value |-> [first EXCEPT !.payload = [tag |-> TraderLogonRequestMessageCode, body |-> LaidTraderLogonRequestMessage[1].value]],
         sent  |-> <<131, 0>> \o Placed(3, 4) \o <<2, 0>> \o Placed(9, 17) \o LaidTraderLogonRequestMessage[1].sent ],
       [ value |-> [first EXCEPT !.payload = [tag |-> TraderLogonReportMessageCode, body |-> LaidTraderLogonReportMessage[1].value]],
         sent  |-> <<153, 0>> \o Placed(3, 4) \o <<102, 0>> \o Placed(9, 17) \o LaidTraderLogonReportMessage[1].sent ],
       [ value |-> [first EXCEPT !.payload = [tag |-> TraderLogoutRequestMessageCode, body |-> LaidTraderLogoutRequestMessage[1].value]],
         sent  |-> <<45, 0>> \o Placed(3, 4) \o <<3, 0>> \o Placed(9, 17) \o LaidTraderLogoutRequestMessage[1].sent ],
       [ value |-> [first EXCEPT !.payload = [tag |-> TraderLogoutReportMessageCode, body |-> LaidTraderLogoutReportMessage[1].value]],
         sent  |-> <<149, 0>> \o Placed(3, 4) \o <<103, 0>> \o Placed(9, 17) \o LaidTraderLogoutReportMessage[1].sent ],
       [ value |-> [first EXCEPT !.payload = [tag |-> NewOrderRequestMessageCode, body |-> LaidNewOrderRequestMessage[1].value]],
         sent  |-> <<96, 1>> \o Placed(3, 4) \o <<4, 0>> \o Placed(9, 17) \o LaidNewOrderRequestMessage[1].sent ],
       [ value |-> [first EXCEPT !.payload = [tag |-> CancelReplaceRequestMessageCode, body |-> LaidCancelReplaceRequestMessage[1].value]],
         sent  |-> <<102, 1>> \o Placed(3, 4) \o <<5, 0>> \o Placed(9, 17) \o LaidCancelReplaceRequestMessage[1].sent ],
       [ value |-> [first EXCEPT !.payload = [tag |-> CancelRequestMessageCode, body |-> LaidCancelRequestMessage[1].value]],
         sent  |-> <<66, 0>> \o Placed(3, 4) \o <<6, 0>> \o Placed(9, 17) \o LaidCancelRequestMessage[1].sent ],
       [ value |-> [first EXCEPT !.payload = [tag |-> QuoteRequestMessageCode, body |-> LaidQuoteRequestMessage[1].value]],
         sent  |-> <<207, 0>> \o Placed(3, 4) \o <<7, 0>> \o Placed(9, 17) \o LaidQuoteRequestMessage[1].sent ],
       [ value |-> [first EXCEPT !.payload = [tag |-> NewOrderCrossRequestMessageCode, body |-> LaidNewOrderCrossRequestMessage[1].value]],
         sent  |-> <<196, 3>> \o Placed(3, 4) \o <<8, 0>> \o Placed(9, 17) \o LaidNewOrderCrossRequestMessage[1].sent ],
       [ value |-> [first EXCEPT !.payload = [tag |-> OrderMassCancelRequestMessageCode, body |-> LaidOrderMassCancelRequestMessage[1].value]],
         sent  |-> <<114, 0>> \o Placed(3, 4) \o <<9, 0>> \o Placed(9, 17) \o LaidOrderMassCancelRequestMessage[1].sent ],
       [ value |-> [first EXCEPT !.payload = [tag |-> MassQuoteRequestMessageCode, body |-> LaidMassQuoteRequestMessage[1].value]],
         sent  |-> <<199, 0>> \o Placed(3, 4) \o <<10, 0>> \o Placed(9, 17) \o LaidMassQuoteRequestMessage[1].sent ],
       [ value |-> [first EXCEPT !.payload = [tag |-> QuoteCancelRequestMessageCode, body |-> LaidQuoteCancelRequestMessage[1].value]],
         sent  |-> <<82, 0>> \o Placed(3, 4) \o <<11, 0>> \o Placed(9, 17) \o LaidQuoteCancelRequestMessage[1].sent ],
       [ value |-> [first EXCEPT !.payload = [tag |-> SecurityDefinitionRequestCreateStrategyMessageCode, body |-> LaidSecurityDefinitionRequestCreateStrategyMessage[1].value]],
         sent  |-> <<93, 0>> \o Placed(3, 4) \o <<12, 0>> \o Placed(9, 17) \o LaidSecurityDefinitionRequestCreateStrategyMessage[1].sent ],
       [ value |-> [first EXCEPT !.payload = [tag |-> SecurityDefinitionRequestCreateFlexMessageCode, body |-> LaidSecurityDefinitionRequestCreateFlexMessage[1].value]],
         sent  |-> <<53, 0>> \o Placed(3, 4) \o <<14, 0>> \o Placed(9, 17) \o LaidSecurityDefinitionRequestCreateFlexMessage[1].sent ],
       [ value |-> [first EXCEPT !.payload = [tag |-> ExecutionReportNewMessageCode, body |-> LaidExecutionReportNewMessage[1].value]],
         sent  |-> <<158, 0>> \o Placed(3, 4) \o <<104, 0>> \o Placed(9, 17) \o LaidExecutionReportNewMessage[1].sent ],
       [ value |-> [first EXCEPT !.payload = [tag |-> ExecutionReportModifyMessageCode, body |-> LaidExecutionReportModifyMessage[1].value]],
         sent  |-> <<178, 0>> \o Placed(3, 4) \o <<105, 0>> \o Placed(9, 17) \o LaidExecutionReportModifyMessage[1].sent ],
       [ value |-> [first EXCEPT !.payload = [tag |-> ExecutionReportCancelMessageCode, body |-> LaidExecutionReportCancelMessage[1].value]],
         sent  |-> <<224, 0>> \o Placed(3, 4) \o <<106, 0>> \o Placed(9, 17) \o LaidExecutionReportCancelMessage[1].sent ],
       [ value |-> [first EXCEPT !.payload = [tag |-> ExecutionReportRejectMessageCode, body |-> LaidExecutionReportRejectMessage[1].value]],
         sent  |-> <<240, 0>> \o Placed(3, 4) \o <<151, 0>> \o Placed(9, 17) \o LaidExecutionReportRejectMessage[1].sent ],
       [ value |-> [first EXCEPT !.payload = [tag |-> ExecutionReportSnapshotMessageCode, body |-> LaidExecutionReportSnapshotMessage[1].value]],
         sent  |-> <<149, 1>> \o Placed(3, 4) \o <<152, 0>> \o Placed(9, 17) \o LaidExecutionReportSnapshotMessage[1].sent ],
       [ value |-> [first EXCEPT !.payload = [tag |-> ExecutionReportTradeMessageCode, body |-> LaidExecutionReportTradeMessage[1].value]],
         sent  |-> <<252, 0>> \o Placed(3, 4) \o <<153, 0>> \o Placed(9, 17) \o LaidExecutionReportTradeMessage[1].sent ],
       [ value |-> [first EXCEPT !.payload = [tag |-> QuoteReportMessageCode, body |-> LaidQuoteReportMessage[1].value]],
         sent  |-> <<85, 0>> \o Placed(3, 4) \o <<107, 0>> \o Placed(9, 17) \o LaidQuoteReportMessage[1].sent ],
       [ value |-> [first EXCEPT !.payload = [tag |-> NewOrderCrossReportMessageCode, body |-> LaidNewOrderCrossReportMessage[1].value]],
         sent  |-> <<170, 0>> \o Placed(3, 4) \o <<108, 0>> \o Placed(9, 17) \o LaidNewOrderCrossReportMessage[1].sent ],
       [ value |-> [first EXCEPT !.payload = [tag |-> OrderMassCancelReportMessageCode, body |-> LaidOrderMassCancelReportMessage[1].value]],
         sent  |-> <<176, 0>> \o Placed(3, 4) \o <<109, 0>> \o Placed(9, 17) \o LaidOrderMassCancelReportMessage[1].sent ],
       [ value |-> [first EXCEPT !.payload = [tag |-> MassQuoteReportMessageCode, body |-> LaidMassQuoteReportMessage[1].value]],
         sent  |-> <<167, 1>> \o Placed(3, 4) \o <<110, 0>> \o Placed(9, 17) \o LaidMassQuoteReportMessage[1].sent ],
       [ value |-> [first EXCEPT !.payload = [tag |-> ResendRequestMessageCode, body |-> LaidResendRequestMessage[1].value]],
         sent  |-> <<33, 0>> \o Placed(3, 4) \o <<16, 0>> \o Placed(9, 17) \o LaidResendRequestMessage[1].sent ],
       [ value |-> [first EXCEPT !.payload = [tag |-> ResendReportMessageCode, body |-> LaidResendReportMessage[1].value]],
         sent  |-> <<138, 0>> \o Placed(3, 4) \o <<117, 0>> \o Placed(9, 17) \o LaidResendReportMessage[1].sent ],
       [ value |-> [first EXCEPT !.payload = [tag |-> SequenceResetMessageCode, body |-> LaidSequenceResetMessage[1].value]],
         sent  |-> <<30, 0>> \o Placed(3, 4) \o <<111, 0>> \o Placed(9, 17) \o LaidSequenceResetMessage[1].sent ] >>

(* Simple Open Frame writes every byte where the model places it, and reads it from there *)
LayoutSimpleOpenFrame ==
    \A at \in DOMAIN LaidSimpleOpenFrame :
        LET laid == LaidSimpleOpenFrame[at]
            read == DecodeSimpleOpenFrame(laid.sent)
        IN  /\ EncodeSimpleOpenFrame(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Packet laid out: what each field holds, and the bytes the model sends it as *)
LaidPacket ==
    << [ value |-> [ simpleOpenFrame |-> <<LaidSimpleOpenFrame[1].value, LaidSimpleOpenFrame[2].value>> ],
         sent  |-> LaidSimpleOpenFrame[1].sent \o LaidSimpleOpenFrame[2].sent ] >>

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

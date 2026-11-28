---------------------- MODULE BinanceSpot_FixApi_v1_2 ----------------------
(***************************************************************************)
(* Binance Fix Api v1.2                                                    *)
(*                                                                         *)
(* Generated from the binary model. A field is the bytes it occupies; an   *)
(* integer is read only where a rule depends on one - a length, a count, a *)
(* message type - which are the dependencies the parse rules run on.       *)
(*                                                                         *)
(* TLC checks that every record decodes back to what was encoded, that a   *)
(* dispatch selects the message its type names, and that a derived length  *)
(* or count is written from what it describes.                             *)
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
(* Test Req Id                                                             *)
(***************************************************************************)

TestReqId ==
    [ testReqIdData : SampleBytes ]

EncodeTestReqId(message) ==
    EncodeUIntBE(Len(message.testReqIdData), 1)
        \o message.testReqIdData

DecodeTestReqId(bytes) ==
    LET testReqIdLength == ReadUIntBE(bytes, 1) IN IF ~testReqIdLength.ok THEN Fail ELSE
    LET testReqIdData == ReadBytes(testReqIdLength.rest, testReqIdLength.value) IN IF ~testReqIdData.ok THEN Fail ELSE
    Ok([ testReqIdData |-> testReqIdData.value ], testReqIdData.rest)

ZeroTestReqId ==
    [ testReqIdData |-> << >> ]

(* Test Req Id at zero, then each field in turn at the values it is checked at *)
CheckedTestReqId ==
    { ZeroTestReqId }
        \cup { [ZeroTestReqId EXCEPT !.testReqIdData = one] : one \in SampleBytes }

(***************************************************************************)
(* Heartbeat Message                                                       *)
(***************************************************************************)

HeartbeatMessage ==
    [ testReqId : TestReqId ]

EncodeHeartbeatMessage(message) ==
    EncodeTestReqId(message.testReqId)

DecodeHeartbeatMessage(bytes) ==
    LET testReqId == DecodeTestReqId(bytes) IN IF ~testReqId.ok THEN Fail ELSE
    Ok([ testReqId |-> testReqId.value ], testReqId.rest)

ZeroHeartbeatMessage ==
    [ testReqId |-> ZeroTestReqId ]

(* Heartbeat Message at zero, then each field in turn at the values it is checked at *)
CheckedHeartbeatMessage ==
    { ZeroHeartbeatMessage }
        \cup { [ZeroHeartbeatMessage EXCEPT !.testReqId = one] : one \in CheckedTestReqId }

(***************************************************************************)
(* Test Req Id                                                             *)
(***************************************************************************)

TestReqId2 ==
    [ testReqIdData : SampleBytes ]

EncodeTestReqId2(message) ==
    EncodeUIntBE(Len(message.testReqIdData), 1)
        \o message.testReqIdData

DecodeTestReqId2(bytes) ==
    LET testReqIdLength == ReadUIntBE(bytes, 1) IN IF ~testReqIdLength.ok THEN Fail ELSE
    LET testReqIdData == ReadBytes(testReqIdLength.rest, testReqIdLength.value) IN IF ~testReqIdData.ok THEN Fail ELSE
    Ok([ testReqIdData |-> testReqIdData.value ], testReqIdData.rest)

ZeroTestReqId2 ==
    [ testReqIdData |-> << >> ]

(* Test Req Id at zero, then each field in turn at the values it is checked at *)
CheckedTestReqId2 ==
    { ZeroTestReqId2 }
        \cup { [ZeroTestReqId2 EXCEPT !.testReqIdData = one] : one \in SampleBytes }

(***************************************************************************)
(* Test Request Message                                                    *)
(***************************************************************************)

TestRequestMessage ==
    [ testReqId : TestReqId2 ]

EncodeTestRequestMessage(message) ==
    EncodeTestReqId2(message.testReqId)

DecodeTestRequestMessage(bytes) ==
    LET testReqId == DecodeTestReqId2(bytes) IN IF ~testReqId.ok THEN Fail ELSE
    Ok([ testReqId |-> testReqId.value ], testReqId.rest)

ZeroTestRequestMessage ==
    [ testReqId |-> ZeroTestReqId2 ]

(* Test Request Message at zero, then each field in turn at the values it is checked at *)
CheckedTestRequestMessage ==
    { ZeroTestRequestMessage }
        \cup { [ZeroTestRequestMessage EXCEPT !.testReqId = one] : one \in CheckedTestReqId2 }

(***************************************************************************)
(* Ref Msg Type                                                            *)
(***************************************************************************)

RefMsgType ==
    [ refMsgTypeData : SampleBytes ]

EncodeRefMsgType(message) ==
    EncodeUIntBE(Len(message.refMsgTypeData), 1)
        \o message.refMsgTypeData

DecodeRefMsgType(bytes) ==
    LET refMsgTypeLength == ReadUIntBE(bytes, 1) IN IF ~refMsgTypeLength.ok THEN Fail ELSE
    LET refMsgTypeData == ReadBytes(refMsgTypeLength.rest, refMsgTypeLength.value) IN IF ~refMsgTypeData.ok THEN Fail ELSE
    Ok([ refMsgTypeData |-> refMsgTypeData.value ], refMsgTypeData.rest)

ZeroRefMsgType ==
    [ refMsgTypeData |-> << >> ]

(* Ref Msg Type at zero, then each field in turn at the values it is checked at *)
CheckedRefMsgType ==
    { ZeroRefMsgType }
        \cup { [ZeroRefMsgType EXCEPT !.refMsgTypeData = one] : one \in SampleBytes }

(***************************************************************************)
(* Text                                                                    *)
(***************************************************************************)

Text ==
    [ textData : SampleBytes ]

EncodeText(message) ==
    EncodeUIntLE(Len(message.textData), 2)
        \o message.textData

DecodeText(bytes) ==
    LET textLength == ReadUIntLE(bytes, 2) IN IF ~textLength.ok THEN Fail ELSE
    LET textData == ReadBytes(textLength.rest, textLength.value) IN IF ~textData.ok THEN Fail ELSE
    Ok([ textData |-> textData.value ], textData.rest)

ZeroText ==
    [ textData |-> << >> ]

(* Text at zero, then each field in turn at the values it is checked at *)
CheckedText ==
    { ZeroText }
        \cup { [ZeroText EXCEPT !.textData = one] : one \in SampleBytes }

(***************************************************************************)
(* Reject Message                                                          *)
(***************************************************************************)

RejectMessage ==
    [ refSeqNum           : Sample(4),
      refTagId            : Sample(4),
      sessionRejectReason : Sample(1),
      errorCodeOptional   : Sample(4),
      refMsgType          : RefMsgType,
      text                : Text ]

EncodeRejectMessage(message) ==
    message.refSeqNum
        \o message.refTagId
        \o message.sessionRejectReason
        \o message.errorCodeOptional
        \o EncodeRefMsgType(message.refMsgType)
        \o EncodeText(message.text)

DecodeRejectMessage(bytes) ==
    LET refSeqNum == ReadBytes(bytes, 4) IN IF ~refSeqNum.ok THEN Fail ELSE
    LET refTagId == ReadBytes(refSeqNum.rest, 4) IN IF ~refTagId.ok THEN Fail ELSE
    LET sessionRejectReason == ReadBytes(refTagId.rest, 1) IN IF ~sessionRejectReason.ok THEN Fail ELSE
    LET errorCodeOptional == ReadBytes(sessionRejectReason.rest, 4) IN IF ~errorCodeOptional.ok THEN Fail ELSE
    LET refMsgType == DecodeRefMsgType(errorCodeOptional.rest) IN IF ~refMsgType.ok THEN Fail ELSE
    LET text == DecodeText(refMsgType.rest) IN IF ~text.ok THEN Fail ELSE
    Ok([ refSeqNum           |-> refSeqNum.value,
         refTagId            |-> refTagId.value,
         sessionRejectReason |-> sessionRejectReason.value,
         errorCodeOptional   |-> errorCodeOptional.value,
         refMsgType          |-> refMsgType.value,
         text                |-> text.value ], text.rest)

ZeroRejectMessage ==
    [ refSeqNum           |-> [i \in 1 .. 4 |-> 0],
      refTagId            |-> [i \in 1 .. 4 |-> 0],
      sessionRejectReason |-> [i \in 1 .. 1 |-> 0],
      errorCodeOptional   |-> [i \in 1 .. 4 |-> 0],
      refMsgType          |-> ZeroRefMsgType,
      text                |-> ZeroText ]

(* Reject Message at zero, then each field in turn at the values it is checked at *)
CheckedRejectMessage ==
    { ZeroRejectMessage }
        \cup { [ZeroRejectMessage EXCEPT !.refSeqNum = one] : one \in Sample(4) }
        \cup { [ZeroRejectMessage EXCEPT !.refTagId = one] : one \in Sample(4) }
        \cup { [ZeroRejectMessage EXCEPT !.sessionRejectReason = one] : one \in Sample(1) }
        \cup { [ZeroRejectMessage EXCEPT !.errorCodeOptional = one] : one \in Sample(4) }
        \cup { [ZeroRejectMessage EXCEPT !.refMsgType = one] : one \in CheckedRefMsgType }
        \cup { [ZeroRejectMessage EXCEPT !.text = one] : one \in CheckedText }

(***************************************************************************)
(* Text                                                                    *)
(***************************************************************************)

Text2 ==
    [ textData : SampleBytes ]

EncodeText2(message) ==
    EncodeUIntLE(Len(message.textData), 2)
        \o message.textData

DecodeText2(bytes) ==
    LET textLength == ReadUIntLE(bytes, 2) IN IF ~textLength.ok THEN Fail ELSE
    LET textData == ReadBytes(textLength.rest, textLength.value) IN IF ~textData.ok THEN Fail ELSE
    Ok([ textData |-> textData.value ], textData.rest)

ZeroText2 ==
    [ textData |-> << >> ]

(* Text at zero, then each field in turn at the values it is checked at *)
CheckedText2 ==
    { ZeroText2 }
        \cup { [ZeroText2 EXCEPT !.textData = one] : one \in SampleBytes }

(***************************************************************************)
(* Logout Message                                                          *)
(***************************************************************************)

LogoutMessage ==
    [ text : Text2 ]

EncodeLogoutMessage(message) ==
    EncodeText2(message.text)

DecodeLogoutMessage(bytes) ==
    LET text == DecodeText2(bytes) IN IF ~text.ok THEN Fail ELSE
    Ok([ text |-> text.value ], text.rest)

ZeroLogoutMessage ==
    [ text |-> ZeroText2 ]

(* Logout Message at zero, then each field in turn at the values it is checked at *)
CheckedLogoutMessage ==
    { ZeroLogoutMessage }
        \cup { [ZeroLogoutMessage EXCEPT !.text = one] : one \in CheckedText2 }

(***************************************************************************)
(* Cl Ord Id                                                               *)
(***************************************************************************)

ClOrdId ==
    [ clOrdIdData : SampleBytes ]

EncodeClOrdId(message) ==
    EncodeUIntBE(Len(message.clOrdIdData), 1)
        \o message.clOrdIdData

DecodeClOrdId(bytes) ==
    LET clOrdIdLength == ReadUIntBE(bytes, 1) IN IF ~clOrdIdLength.ok THEN Fail ELSE
    LET clOrdIdData == ReadBytes(clOrdIdLength.rest, clOrdIdLength.value) IN IF ~clOrdIdData.ok THEN Fail ELSE
    Ok([ clOrdIdData |-> clOrdIdData.value ], clOrdIdData.rest)

ZeroClOrdId ==
    [ clOrdIdData |-> << >> ]

(* Cl Ord Id at zero, then each field in turn at the values it is checked at *)
CheckedClOrdId ==
    { ZeroClOrdId }
        \cup { [ZeroClOrdId EXCEPT !.clOrdIdData = one] : one \in SampleBytes }

(***************************************************************************)
(* Symbol                                                                  *)
(***************************************************************************)

Symbol ==
    [ symbolData : SampleBytes ]

EncodeSymbol(message) ==
    EncodeUIntBE(Len(message.symbolData), 1)
        \o message.symbolData

DecodeSymbol(bytes) ==
    LET symbolLength == ReadUIntBE(bytes, 1) IN IF ~symbolLength.ok THEN Fail ELSE
    LET symbolData == ReadBytes(symbolLength.rest, symbolLength.value) IN IF ~symbolData.ok THEN Fail ELSE
    Ok([ symbolData |-> symbolData.value ], symbolData.rest)

ZeroSymbol ==
    [ symbolData |-> << >> ]

(* Symbol at zero, then each field in turn at the values it is checked at *)
CheckedSymbol ==
    { ZeroSymbol }
        \cup { [ZeroSymbol EXCEPT !.symbolData = one] : one \in SampleBytes }

(***************************************************************************)
(* Error Text                                                              *)
(***************************************************************************)

ErrorText ==
    [ errorTextData : SampleBytes ]

EncodeErrorText(message) ==
    EncodeUIntLE(Len(message.errorTextData), 2)
        \o message.errorTextData

DecodeErrorText(bytes) ==
    LET errorTextLength == ReadUIntLE(bytes, 2) IN IF ~errorTextLength.ok THEN Fail ELSE
    LET errorTextData == ReadBytes(errorTextLength.rest, errorTextLength.value) IN IF ~errorTextData.ok THEN Fail ELSE
    Ok([ errorTextData |-> errorTextData.value ], errorTextData.rest)

ZeroErrorText ==
    [ errorTextData |-> << >> ]

(* Error Text at zero, then each field in turn at the values it is checked at *)
CheckedErrorText ==
    { ZeroErrorText }
        \cup { [ZeroErrorText EXCEPT !.errorTextData = one] : one \in SampleBytes }

(***************************************************************************)
(* Execution Report Ack Message                                            *)
(***************************************************************************)

ExecutionReportAckMessage ==
    [ orderId              : Sample(8),
      listId               : Sample(8),
      transactTimeOptional : Sample(8),
      execType             : Sample(1),
      ordStatus            : Sample(1),
      ordRejReason         : Sample(1),
      errorCodeOptional    : Sample(4),
      clOrdId              : ClOrdId,
      symbol               : Symbol,
      errorText            : ErrorText ]

EncodeExecutionReportAckMessage(message) ==
    message.orderId
        \o message.listId
        \o message.transactTimeOptional
        \o message.execType
        \o message.ordStatus
        \o message.ordRejReason
        \o message.errorCodeOptional
        \o EncodeClOrdId(message.clOrdId)
        \o EncodeSymbol(message.symbol)
        \o EncodeErrorText(message.errorText)

DecodeExecutionReportAckMessage(bytes) ==
    LET orderId == ReadBytes(bytes, 8) IN IF ~orderId.ok THEN Fail ELSE
    LET listId == ReadBytes(orderId.rest, 8) IN IF ~listId.ok THEN Fail ELSE
    LET transactTimeOptional == ReadBytes(listId.rest, 8) IN IF ~transactTimeOptional.ok THEN Fail ELSE
    LET execType == ReadBytes(transactTimeOptional.rest, 1) IN IF ~execType.ok THEN Fail ELSE
    LET ordStatus == ReadBytes(execType.rest, 1) IN IF ~ordStatus.ok THEN Fail ELSE
    LET ordRejReason == ReadBytes(ordStatus.rest, 1) IN IF ~ordRejReason.ok THEN Fail ELSE
    LET errorCodeOptional == ReadBytes(ordRejReason.rest, 4) IN IF ~errorCodeOptional.ok THEN Fail ELSE
    LET clOrdId == DecodeClOrdId(errorCodeOptional.rest) IN IF ~clOrdId.ok THEN Fail ELSE
    LET symbol == DecodeSymbol(clOrdId.rest) IN IF ~symbol.ok THEN Fail ELSE
    LET errorText == DecodeErrorText(symbol.rest) IN IF ~errorText.ok THEN Fail ELSE
    Ok([ orderId              |-> orderId.value,
         listId               |-> listId.value,
         transactTimeOptional |-> transactTimeOptional.value,
         execType             |-> execType.value,
         ordStatus            |-> ordStatus.value,
         ordRejReason         |-> ordRejReason.value,
         errorCodeOptional    |-> errorCodeOptional.value,
         clOrdId              |-> clOrdId.value,
         symbol               |-> symbol.value,
         errorText            |-> errorText.value ], errorText.rest)

ZeroExecutionReportAckMessage ==
    [ orderId              |-> [i \in 1 .. 8 |-> 0],
      listId               |-> [i \in 1 .. 8 |-> 0],
      transactTimeOptional |-> [i \in 1 .. 8 |-> 0],
      execType             |-> [i \in 1 .. 1 |-> 0],
      ordStatus            |-> [i \in 1 .. 1 |-> 0],
      ordRejReason         |-> [i \in 1 .. 1 |-> 0],
      errorCodeOptional    |-> [i \in 1 .. 4 |-> 0],
      clOrdId              |-> ZeroClOrdId,
      symbol               |-> ZeroSymbol,
      errorText            |-> ZeroErrorText ]

(* Execution Report Ack Message at zero, then each field in turn at the values it is checked at *)
CheckedExecutionReportAckMessage ==
    { ZeroExecutionReportAckMessage }
        \cup { [ZeroExecutionReportAckMessage EXCEPT !.orderId = one] : one \in Sample(8) }
        \cup { [ZeroExecutionReportAckMessage EXCEPT !.listId = one] : one \in Sample(8) }
        \cup { [ZeroExecutionReportAckMessage EXCEPT !.transactTimeOptional = one] : one \in Sample(8) }
        \cup { [ZeroExecutionReportAckMessage EXCEPT !.execType = one] : one \in Sample(1) }
        \cup { [ZeroExecutionReportAckMessage EXCEPT !.ordStatus = one] : one \in Sample(1) }
        \cup { [ZeroExecutionReportAckMessage EXCEPT !.ordRejReason = one] : one \in Sample(1) }
        \cup { [ZeroExecutionReportAckMessage EXCEPT !.errorCodeOptional = one] : one \in Sample(4) }
        \cup { [ZeroExecutionReportAckMessage EXCEPT !.clOrdId = one] : one \in CheckedClOrdId }
        \cup { [ZeroExecutionReportAckMessage EXCEPT !.symbol = one] : one \in CheckedSymbol }
        \cup { [ZeroExecutionReportAckMessage EXCEPT !.errorText = one] : one \in CheckedErrorText }

(***************************************************************************)
(* Misc Fee Curr                                                           *)
(***************************************************************************)

MiscFeeCurr ==
    [ miscFeeCurrData : SampleBytes ]

EncodeMiscFeeCurr(message) ==
    EncodeUIntBE(Len(message.miscFeeCurrData), 1)
        \o message.miscFeeCurrData

DecodeMiscFeeCurr(bytes) ==
    LET miscFeeCurrLength == ReadUIntBE(bytes, 1) IN IF ~miscFeeCurrLength.ok THEN Fail ELSE
    LET miscFeeCurrData == ReadBytes(miscFeeCurrLength.rest, miscFeeCurrLength.value) IN IF ~miscFeeCurrData.ok THEN Fail ELSE
    Ok([ miscFeeCurrData |-> miscFeeCurrData.value ], miscFeeCurrData.rest)

ZeroMiscFeeCurr ==
    [ miscFeeCurrData |-> << >> ]

(* Misc Fee Curr at zero, then each field in turn at the values it is checked at *)
CheckedMiscFeeCurr ==
    { ZeroMiscFeeCurr }
        \cup { [ZeroMiscFeeCurr EXCEPT !.miscFeeCurrData = one] : one \in SampleBytes }

(***************************************************************************)
(* Execution Report Message Misc Fees Group                                *)
(***************************************************************************)

ExecutionReportMessageMiscFeesGroup ==
    [ exponent    : Sample(1),
      miscFeeAmt  : Sample(8),
      miscFeeType : Sample(1),
      miscFeeCurr : MiscFeeCurr ]

EncodeExecutionReportMessageMiscFeesGroup(message) ==
    message.exponent
        \o message.miscFeeAmt
        \o message.miscFeeType
        \o EncodeMiscFeeCurr(message.miscFeeCurr)

DecodeExecutionReportMessageMiscFeesGroup(bytes) ==
    LET exponent == ReadBytes(bytes, 1) IN IF ~exponent.ok THEN Fail ELSE
    LET miscFeeAmt == ReadBytes(exponent.rest, 8) IN IF ~miscFeeAmt.ok THEN Fail ELSE
    LET miscFeeType == ReadBytes(miscFeeAmt.rest, 1) IN IF ~miscFeeType.ok THEN Fail ELSE
    LET miscFeeCurr == DecodeMiscFeeCurr(miscFeeType.rest) IN IF ~miscFeeCurr.ok THEN Fail ELSE
    Ok([ exponent    |-> exponent.value,
         miscFeeAmt  |-> miscFeeAmt.value,
         miscFeeType |-> miscFeeType.value,
         miscFeeCurr |-> miscFeeCurr.value ], miscFeeCurr.rest)

ZeroExecutionReportMessageMiscFeesGroup ==
    [ exponent    |-> [i \in 1 .. 1 |-> 0],
      miscFeeAmt  |-> [i \in 1 .. 8 |-> 0],
      miscFeeType |-> [i \in 1 .. 1 |-> 0],
      miscFeeCurr |-> ZeroMiscFeeCurr ]

(* Execution Report Message Misc Fees Group at zero, then each field in turn at the values it is checked at *)
CheckedExecutionReportMessageMiscFeesGroup ==
    { ZeroExecutionReportMessageMiscFeesGroup }
        \cup { [ZeroExecutionReportMessageMiscFeesGroup EXCEPT !.exponent = one] : one \in Sample(1) }
        \cup { [ZeroExecutionReportMessageMiscFeesGroup EXCEPT !.miscFeeAmt = one] : one \in Sample(8) }
        \cup { [ZeroExecutionReportMessageMiscFeesGroup EXCEPT !.miscFeeType = one] : one \in Sample(1) }
        \cup { [ZeroExecutionReportMessageMiscFeesGroup EXCEPT !.miscFeeCurr = one] : one \in CheckedMiscFeeCurr }

(* A run of Execution Report Message Misc Fees Group, written one after another *)
RECURSIVE EncodeExecutionReportMessageMiscFeesGroupList(_)
EncodeExecutionReportMessageMiscFeesGroupList(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeExecutionReportMessageMiscFeesGroup(Head(messages)) \o EncodeExecutionReportMessageMiscFeesGroupList(Tail(messages))

(* As many Execution Report Message Misc Fees Group as the field that counts them says *)
RECURSIVE ReadExecutionReportMessageMiscFeesGroupList(_, _)
ReadExecutionReportMessageMiscFeesGroupList(bytes, count) ==
    IF count = 0
    THEN Ok(<< >>, bytes)
    ELSE LET one == DecodeExecutionReportMessageMiscFeesGroup(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadExecutionReportMessageMiscFeesGroupList(one.rest, count - 1)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Execution Report Message Misc Fees Group of each kind, for the lists that carry them *)
OneExecutionReportMessageMiscFeesGroup == { ZeroExecutionReportMessageMiscFeesGroup }

(***************************************************************************)
(* Execution Report Message Misc Fees Groups                               *)
(***************************************************************************)

ExecutionReportMessageMiscFeesGroups ==
    [ blockLengthUint8                    : Sample(1),
      executionReportMessageMiscFeesGroup : SampleLists(OneExecutionReportMessageMiscFeesGroup) ]

EncodeExecutionReportMessageMiscFeesGroups(message) ==
    message.blockLengthUint8
        \o EncodeUIntLE(Len(message.executionReportMessageMiscFeesGroup), 2)
        \o EncodeExecutionReportMessageMiscFeesGroupList(message.executionReportMessageMiscFeesGroup)

DecodeExecutionReportMessageMiscFeesGroups(bytes) ==
    LET blockLengthUint8 == ReadBytes(bytes, 1) IN IF ~blockLengthUint8.ok THEN Fail ELSE
    LET numInGroupUint16 == ReadUIntLE(blockLengthUint8.rest, 2) IN IF ~numInGroupUint16.ok THEN Fail ELSE
    LET executionReportMessageMiscFeesGroup == ReadExecutionReportMessageMiscFeesGroupList(numInGroupUint16.rest, numInGroupUint16.value) IN IF ~executionReportMessageMiscFeesGroup.ok THEN Fail ELSE
    Ok([ blockLengthUint8                    |-> blockLengthUint8.value,
         executionReportMessageMiscFeesGroup |-> executionReportMessageMiscFeesGroup.value ], executionReportMessageMiscFeesGroup.rest)

ZeroExecutionReportMessageMiscFeesGroups ==
    [ blockLengthUint8                    |-> [i \in 1 .. 1 |-> 0],
      executionReportMessageMiscFeesGroup |-> << >> ]

(* Execution Report Message Misc Fees Groups at zero, then each field in turn at the values it is checked at *)
CheckedExecutionReportMessageMiscFeesGroups ==
    { ZeroExecutionReportMessageMiscFeesGroups }
        \cup { [ZeroExecutionReportMessageMiscFeesGroups EXCEPT !.blockLengthUint8 = one] : one \in Sample(1) }
        \cup { [ZeroExecutionReportMessageMiscFeesGroups EXCEPT !.executionReportMessageMiscFeesGroup = one] : one \in SampleLists(OneExecutionReportMessageMiscFeesGroup) }

(***************************************************************************)
(* Cl Ord Id                                                               *)
(***************************************************************************)

ClOrdId2 ==
    [ clOrdIdData : SampleBytes ]

EncodeClOrdId2(message) ==
    EncodeUIntBE(Len(message.clOrdIdData), 1)
        \o message.clOrdIdData

DecodeClOrdId2(bytes) ==
    LET clOrdIdLength == ReadUIntBE(bytes, 1) IN IF ~clOrdIdLength.ok THEN Fail ELSE
    LET clOrdIdData == ReadBytes(clOrdIdLength.rest, clOrdIdLength.value) IN IF ~clOrdIdData.ok THEN Fail ELSE
    Ok([ clOrdIdData |-> clOrdIdData.value ], clOrdIdData.rest)

ZeroClOrdId2 ==
    [ clOrdIdData |-> << >> ]

(* Cl Ord Id at zero, then each field in turn at the values it is checked at *)
CheckedClOrdId2 ==
    { ZeroClOrdId2 }
        \cup { [ZeroClOrdId2 EXCEPT !.clOrdIdData = one] : one \in SampleBytes }

(***************************************************************************)
(* Orig Cl Ord Id                                                          *)
(***************************************************************************)

OrigClOrdId ==
    [ origClOrdIdData : SampleBytes ]

EncodeOrigClOrdId(message) ==
    EncodeUIntBE(Len(message.origClOrdIdData), 1)
        \o message.origClOrdIdData

DecodeOrigClOrdId(bytes) ==
    LET origClOrdIdLength == ReadUIntBE(bytes, 1) IN IF ~origClOrdIdLength.ok THEN Fail ELSE
    LET origClOrdIdData == ReadBytes(origClOrdIdLength.rest, origClOrdIdLength.value) IN IF ~origClOrdIdData.ok THEN Fail ELSE
    Ok([ origClOrdIdData |-> origClOrdIdData.value ], origClOrdIdData.rest)

ZeroOrigClOrdId ==
    [ origClOrdIdData |-> << >> ]

(* Orig Cl Ord Id at zero, then each field in turn at the values it is checked at *)
CheckedOrigClOrdId ==
    { ZeroOrigClOrdId }
        \cup { [ZeroOrigClOrdId EXCEPT !.origClOrdIdData = one] : one \in SampleBytes }

(***************************************************************************)
(* Symbol                                                                  *)
(***************************************************************************)

Symbol2 ==
    [ symbolData : SampleBytes ]

EncodeSymbol2(message) ==
    EncodeUIntBE(Len(message.symbolData), 1)
        \o message.symbolData

DecodeSymbol2(bytes) ==
    LET symbolLength == ReadUIntBE(bytes, 1) IN IF ~symbolLength.ok THEN Fail ELSE
    LET symbolData == ReadBytes(symbolLength.rest, symbolLength.value) IN IF ~symbolData.ok THEN Fail ELSE
    Ok([ symbolData |-> symbolData.value ], symbolData.rest)

ZeroSymbol2 ==
    [ symbolData |-> << >> ]

(* Symbol at zero, then each field in turn at the values it is checked at *)
CheckedSymbol2 ==
    { ZeroSymbol2 }
        \cup { [ZeroSymbol2 EXCEPT !.symbolData = one] : one \in SampleBytes }

(***************************************************************************)
(* Secondary Symbol                                                        *)
(***************************************************************************)

SecondarySymbol ==
    [ secondarySymbolData : SampleBytes ]

EncodeSecondarySymbol(message) ==
    EncodeUIntBE(Len(message.secondarySymbolData), 1)
        \o message.secondarySymbolData

DecodeSecondarySymbol(bytes) ==
    LET secondarySymbolLength == ReadUIntBE(bytes, 1) IN IF ~secondarySymbolLength.ok THEN Fail ELSE
    LET secondarySymbolData == ReadBytes(secondarySymbolLength.rest, secondarySymbolLength.value) IN IF ~secondarySymbolData.ok THEN Fail ELSE
    Ok([ secondarySymbolData |-> secondarySymbolData.value ], secondarySymbolData.rest)

ZeroSecondarySymbol ==
    [ secondarySymbolData |-> << >> ]

(* Secondary Symbol at zero, then each field in turn at the values it is checked at *)
CheckedSecondarySymbol ==
    { ZeroSecondarySymbol }
        \cup { [ZeroSecondarySymbol EXCEPT !.secondarySymbolData = one] : one \in SampleBytes }

(***************************************************************************)
(* Counter Symbol                                                          *)
(***************************************************************************)

CounterSymbol ==
    [ counterSymbolData : SampleBytes ]

EncodeCounterSymbol(message) ==
    EncodeUIntBE(Len(message.counterSymbolData), 1)
        \o message.counterSymbolData

DecodeCounterSymbol(bytes) ==
    LET counterSymbolLength == ReadUIntBE(bytes, 1) IN IF ~counterSymbolLength.ok THEN Fail ELSE
    LET counterSymbolData == ReadBytes(counterSymbolLength.rest, counterSymbolLength.value) IN IF ~counterSymbolData.ok THEN Fail ELSE
    Ok([ counterSymbolData |-> counterSymbolData.value ], counterSymbolData.rest)

ZeroCounterSymbol ==
    [ counterSymbolData |-> << >> ]

(* Counter Symbol at zero, then each field in turn at the values it is checked at *)
CheckedCounterSymbol ==
    { ZeroCounterSymbol }
        \cup { [ZeroCounterSymbol EXCEPT !.counterSymbolData = one] : one \in SampleBytes }

(***************************************************************************)
(* Error Text                                                              *)
(***************************************************************************)

ErrorText2 ==
    [ errorTextData : SampleBytes ]

EncodeErrorText2(message) ==
    EncodeUIntLE(Len(message.errorTextData), 2)
        \o message.errorTextData

DecodeErrorText2(bytes) ==
    LET errorTextLength == ReadUIntLE(bytes, 2) IN IF ~errorTextLength.ok THEN Fail ELSE
    LET errorTextData == ReadBytes(errorTextLength.rest, errorTextLength.value) IN IF ~errorTextData.ok THEN Fail ELSE
    Ok([ errorTextData |-> errorTextData.value ], errorTextData.rest)

ZeroErrorText2 ==
    [ errorTextData |-> << >> ]

(* Error Text at zero, then each field in turn at the values it is checked at *)
CheckedErrorText2 ==
    { ZeroErrorText2 }
        \cup { [ZeroErrorText2 EXCEPT !.errorTextData = one] : one \in SampleBytes }

(***************************************************************************)
(* Execution Report Message                                                *)
(***************************************************************************)

ExecutionReportMessage ==
    [ priceExponent                        : Sample(1),
      qtyExponent                          : Sample(1),
      execId                               : Sample(8),
      orderId                              : Sample(8),
      orderQtyOptional                     : Sample(8),
      ordType                              : Sample(1),
      side                                 : Sample(1),
      execInst                             : Sample(1),
      price                                : Sample(8),
      triggerType                          : Sample(1),
      triggerAction                        : Sample(1),
      triggerPrice                         : Sample(8),
      triggerPriceType                     : Sample(1),
      triggerPriceDirection                : Sample(1),
      triggerTrailingDeltaBips             : Sample(8),
      pegOffsetValue                       : Sample(1),
      pegPriceType                         : Sample(1),
      pegMoveType                          : Sample(1),
      pegOffsetType                        : Sample(1),
      peggedPrice                          : Sample(8),
      timeInForce                          : Sample(1),
      transactTimeOptional                 : Sample(8),
      orderCreationTime                    : Sample(8),
      maxFloor                             : Sample(8),
      listId                               : Sample(8),
      cashOrderQty                         : Sample(8),
      targetStrategy                       : Sample(4),
      strategyId                           : Sample(8),
      orderCapacity                        : Sample(1),
      selfTradePreventionMode              : Sample(1),
      execType                             : Sample(1),
      cumQty                               : Sample(8),
      leavesQty                            : Sample(8),
      cumQuoteQty                          : Sample(8),
      aggressorIndicator                   : Sample(1),
      tradeIdOptional                      : Sample(8),
      lastPx                               : Sample(8),
      lastQty                              : Sample(8),
      ordStatus                            : Sample(1),
      secondaryOrderId                     : Sample(8),
      secondaryExternalAccountId           : Sample(8),
      allocId                              : Sample(8),
      matchType                            : Sample(1),
      workingFloor                         : Sample(1),
      workingIndicator                     : Sample(1),
      workingTime                          : Sample(8),
      trailingTime                         : Sample(8),
      preventedMatchId                     : Sample(8),
      preventedExecutionPrice              : Sample(8),
      preventedExecutionQty                : Sample(8),
      tradeGroupId                         : Sample(8),
      counterOrderId                       : Sample(8),
      preventedQty                         : Sample(8),
      lastPreventedQty                     : Sample(8),
      sor                                  : Sample(1),
      ordRejReason                         : Sample(1),
      errorCodeOptional                    : Sample(4),
      expiryReason                         : Sample(1),
      quoteNotionalLimit                   : Sample(8),
      effectiveSelfTradePreventionMode     : Sample(1),
      executionReportMessageMiscFeesGroups : ExecutionReportMessageMiscFeesGroups,
      clOrdId                              : ClOrdId2,
      origClOrdId                          : OrigClOrdId,
      symbol                               : Symbol2,
      secondarySymbol                      : SecondarySymbol,
      counterSymbol                        : CounterSymbol,
      errorText                            : ErrorText2 ]

EncodeExecutionReportMessage(message) ==
    message.priceExponent
        \o message.qtyExponent
        \o message.execId
        \o message.orderId
        \o message.orderQtyOptional
        \o message.ordType
        \o message.side
        \o message.execInst
        \o message.price
        \o message.triggerType
        \o message.triggerAction
        \o message.triggerPrice
        \o message.triggerPriceType
        \o message.triggerPriceDirection
        \o message.triggerTrailingDeltaBips
        \o message.pegOffsetValue
        \o message.pegPriceType
        \o message.pegMoveType
        \o message.pegOffsetType
        \o message.peggedPrice
        \o message.timeInForce
        \o message.transactTimeOptional
        \o message.orderCreationTime
        \o message.maxFloor
        \o message.listId
        \o message.cashOrderQty
        \o message.targetStrategy
        \o message.strategyId
        \o message.orderCapacity
        \o message.selfTradePreventionMode
        \o message.execType
        \o message.cumQty
        \o message.leavesQty
        \o message.cumQuoteQty
        \o message.aggressorIndicator
        \o message.tradeIdOptional
        \o message.lastPx
        \o message.lastQty
        \o message.ordStatus
        \o message.secondaryOrderId
        \o message.secondaryExternalAccountId
        \o message.allocId
        \o message.matchType
        \o message.workingFloor
        \o message.workingIndicator
        \o message.workingTime
        \o message.trailingTime
        \o message.preventedMatchId
        \o message.preventedExecutionPrice
        \o message.preventedExecutionQty
        \o message.tradeGroupId
        \o message.counterOrderId
        \o message.preventedQty
        \o message.lastPreventedQty
        \o message.sor
        \o message.ordRejReason
        \o message.errorCodeOptional
        \o message.expiryReason
        \o message.quoteNotionalLimit
        \o message.effectiveSelfTradePreventionMode
        \o EncodeExecutionReportMessageMiscFeesGroups(message.executionReportMessageMiscFeesGroups)
        \o EncodeClOrdId2(message.clOrdId)
        \o EncodeOrigClOrdId(message.origClOrdId)
        \o EncodeSymbol2(message.symbol)
        \o EncodeSecondarySymbol(message.secondarySymbol)
        \o EncodeCounterSymbol(message.counterSymbol)
        \o EncodeErrorText2(message.errorText)

DecodeExecutionReportMessage(bytes) ==
    LET priceExponent == ReadBytes(bytes, 1) IN IF ~priceExponent.ok THEN Fail ELSE
    LET qtyExponent == ReadBytes(priceExponent.rest, 1) IN IF ~qtyExponent.ok THEN Fail ELSE
    LET execId == ReadBytes(qtyExponent.rest, 8) IN IF ~execId.ok THEN Fail ELSE
    LET orderId == ReadBytes(execId.rest, 8) IN IF ~orderId.ok THEN Fail ELSE
    LET orderQtyOptional == ReadBytes(orderId.rest, 8) IN IF ~orderQtyOptional.ok THEN Fail ELSE
    LET ordType == ReadBytes(orderQtyOptional.rest, 1) IN IF ~ordType.ok THEN Fail ELSE
    LET side == ReadBytes(ordType.rest, 1) IN IF ~side.ok THEN Fail ELSE
    LET execInst == ReadBytes(side.rest, 1) IN IF ~execInst.ok THEN Fail ELSE
    LET price == ReadBytes(execInst.rest, 8) IN IF ~price.ok THEN Fail ELSE
    LET triggerType == ReadBytes(price.rest, 1) IN IF ~triggerType.ok THEN Fail ELSE
    LET triggerAction == ReadBytes(triggerType.rest, 1) IN IF ~triggerAction.ok THEN Fail ELSE
    LET triggerPrice == ReadBytes(triggerAction.rest, 8) IN IF ~triggerPrice.ok THEN Fail ELSE
    LET triggerPriceType == ReadBytes(triggerPrice.rest, 1) IN IF ~triggerPriceType.ok THEN Fail ELSE
    LET triggerPriceDirection == ReadBytes(triggerPriceType.rest, 1) IN IF ~triggerPriceDirection.ok THEN Fail ELSE
    LET triggerTrailingDeltaBips == ReadBytes(triggerPriceDirection.rest, 8) IN IF ~triggerTrailingDeltaBips.ok THEN Fail ELSE
    LET pegOffsetValue == ReadBytes(triggerTrailingDeltaBips.rest, 1) IN IF ~pegOffsetValue.ok THEN Fail ELSE
    LET pegPriceType == ReadBytes(pegOffsetValue.rest, 1) IN IF ~pegPriceType.ok THEN Fail ELSE
    LET pegMoveType == ReadBytes(pegPriceType.rest, 1) IN IF ~pegMoveType.ok THEN Fail ELSE
    LET pegOffsetType == ReadBytes(pegMoveType.rest, 1) IN IF ~pegOffsetType.ok THEN Fail ELSE
    LET peggedPrice == ReadBytes(pegOffsetType.rest, 8) IN IF ~peggedPrice.ok THEN Fail ELSE
    LET timeInForce == ReadBytes(peggedPrice.rest, 1) IN IF ~timeInForce.ok THEN Fail ELSE
    LET transactTimeOptional == ReadBytes(timeInForce.rest, 8) IN IF ~transactTimeOptional.ok THEN Fail ELSE
    LET orderCreationTime == ReadBytes(transactTimeOptional.rest, 8) IN IF ~orderCreationTime.ok THEN Fail ELSE
    LET maxFloor == ReadBytes(orderCreationTime.rest, 8) IN IF ~maxFloor.ok THEN Fail ELSE
    LET listId == ReadBytes(maxFloor.rest, 8) IN IF ~listId.ok THEN Fail ELSE
    LET cashOrderQty == ReadBytes(listId.rest, 8) IN IF ~cashOrderQty.ok THEN Fail ELSE
    LET targetStrategy == ReadBytes(cashOrderQty.rest, 4) IN IF ~targetStrategy.ok THEN Fail ELSE
    LET strategyId == ReadBytes(targetStrategy.rest, 8) IN IF ~strategyId.ok THEN Fail ELSE
    LET orderCapacity == ReadBytes(strategyId.rest, 1) IN IF ~orderCapacity.ok THEN Fail ELSE
    LET selfTradePreventionMode == ReadBytes(orderCapacity.rest, 1) IN IF ~selfTradePreventionMode.ok THEN Fail ELSE
    LET execType == ReadBytes(selfTradePreventionMode.rest, 1) IN IF ~execType.ok THEN Fail ELSE
    LET cumQty == ReadBytes(execType.rest, 8) IN IF ~cumQty.ok THEN Fail ELSE
    LET leavesQty == ReadBytes(cumQty.rest, 8) IN IF ~leavesQty.ok THEN Fail ELSE
    LET cumQuoteQty == ReadBytes(leavesQty.rest, 8) IN IF ~cumQuoteQty.ok THEN Fail ELSE
    LET aggressorIndicator == ReadBytes(cumQuoteQty.rest, 1) IN IF ~aggressorIndicator.ok THEN Fail ELSE
    LET tradeIdOptional == ReadBytes(aggressorIndicator.rest, 8) IN IF ~tradeIdOptional.ok THEN Fail ELSE
    LET lastPx == ReadBytes(tradeIdOptional.rest, 8) IN IF ~lastPx.ok THEN Fail ELSE
    LET lastQty == ReadBytes(lastPx.rest, 8) IN IF ~lastQty.ok THEN Fail ELSE
    LET ordStatus == ReadBytes(lastQty.rest, 1) IN IF ~ordStatus.ok THEN Fail ELSE
    LET secondaryOrderId == ReadBytes(ordStatus.rest, 8) IN IF ~secondaryOrderId.ok THEN Fail ELSE
    LET secondaryExternalAccountId == ReadBytes(secondaryOrderId.rest, 8) IN IF ~secondaryExternalAccountId.ok THEN Fail ELSE
    LET allocId == ReadBytes(secondaryExternalAccountId.rest, 8) IN IF ~allocId.ok THEN Fail ELSE
    LET matchType == ReadBytes(allocId.rest, 1) IN IF ~matchType.ok THEN Fail ELSE
    LET workingFloor == ReadBytes(matchType.rest, 1) IN IF ~workingFloor.ok THEN Fail ELSE
    LET workingIndicator == ReadBytes(workingFloor.rest, 1) IN IF ~workingIndicator.ok THEN Fail ELSE
    LET workingTime == ReadBytes(workingIndicator.rest, 8) IN IF ~workingTime.ok THEN Fail ELSE
    LET trailingTime == ReadBytes(workingTime.rest, 8) IN IF ~trailingTime.ok THEN Fail ELSE
    LET preventedMatchId == ReadBytes(trailingTime.rest, 8) IN IF ~preventedMatchId.ok THEN Fail ELSE
    LET preventedExecutionPrice == ReadBytes(preventedMatchId.rest, 8) IN IF ~preventedExecutionPrice.ok THEN Fail ELSE
    LET preventedExecutionQty == ReadBytes(preventedExecutionPrice.rest, 8) IN IF ~preventedExecutionQty.ok THEN Fail ELSE
    LET tradeGroupId == ReadBytes(preventedExecutionQty.rest, 8) IN IF ~tradeGroupId.ok THEN Fail ELSE
    LET counterOrderId == ReadBytes(tradeGroupId.rest, 8) IN IF ~counterOrderId.ok THEN Fail ELSE
    LET preventedQty == ReadBytes(counterOrderId.rest, 8) IN IF ~preventedQty.ok THEN Fail ELSE
    LET lastPreventedQty == ReadBytes(preventedQty.rest, 8) IN IF ~lastPreventedQty.ok THEN Fail ELSE
    LET sor == ReadBytes(lastPreventedQty.rest, 1) IN IF ~sor.ok THEN Fail ELSE
    LET ordRejReason == ReadBytes(sor.rest, 1) IN IF ~ordRejReason.ok THEN Fail ELSE
    LET errorCodeOptional == ReadBytes(ordRejReason.rest, 4) IN IF ~errorCodeOptional.ok THEN Fail ELSE
    LET expiryReason == ReadBytes(errorCodeOptional.rest, 1) IN IF ~expiryReason.ok THEN Fail ELSE
    LET quoteNotionalLimit == ReadBytes(expiryReason.rest, 8) IN IF ~quoteNotionalLimit.ok THEN Fail ELSE
    LET effectiveSelfTradePreventionMode == ReadBytes(quoteNotionalLimit.rest, 1) IN IF ~effectiveSelfTradePreventionMode.ok THEN Fail ELSE
    LET executionReportMessageMiscFeesGroups == DecodeExecutionReportMessageMiscFeesGroups(effectiveSelfTradePreventionMode.rest) IN IF ~executionReportMessageMiscFeesGroups.ok THEN Fail ELSE
    LET clOrdId == DecodeClOrdId2(executionReportMessageMiscFeesGroups.rest) IN IF ~clOrdId.ok THEN Fail ELSE
    LET origClOrdId == DecodeOrigClOrdId(clOrdId.rest) IN IF ~origClOrdId.ok THEN Fail ELSE
    LET symbol == DecodeSymbol2(origClOrdId.rest) IN IF ~symbol.ok THEN Fail ELSE
    LET secondarySymbol == DecodeSecondarySymbol(symbol.rest) IN IF ~secondarySymbol.ok THEN Fail ELSE
    LET counterSymbol == DecodeCounterSymbol(secondarySymbol.rest) IN IF ~counterSymbol.ok THEN Fail ELSE
    LET errorText == DecodeErrorText2(counterSymbol.rest) IN IF ~errorText.ok THEN Fail ELSE
    Ok([ priceExponent                        |-> priceExponent.value,
         qtyExponent                          |-> qtyExponent.value,
         execId                               |-> execId.value,
         orderId                              |-> orderId.value,
         orderQtyOptional                     |-> orderQtyOptional.value,
         ordType                              |-> ordType.value,
         side                                 |-> side.value,
         execInst                             |-> execInst.value,
         price                                |-> price.value,
         triggerType                          |-> triggerType.value,
         triggerAction                        |-> triggerAction.value,
         triggerPrice                         |-> triggerPrice.value,
         triggerPriceType                     |-> triggerPriceType.value,
         triggerPriceDirection                |-> triggerPriceDirection.value,
         triggerTrailingDeltaBips             |-> triggerTrailingDeltaBips.value,
         pegOffsetValue                       |-> pegOffsetValue.value,
         pegPriceType                         |-> pegPriceType.value,
         pegMoveType                          |-> pegMoveType.value,
         pegOffsetType                        |-> pegOffsetType.value,
         peggedPrice                          |-> peggedPrice.value,
         timeInForce                          |-> timeInForce.value,
         transactTimeOptional                 |-> transactTimeOptional.value,
         orderCreationTime                    |-> orderCreationTime.value,
         maxFloor                             |-> maxFloor.value,
         listId                               |-> listId.value,
         cashOrderQty                         |-> cashOrderQty.value,
         targetStrategy                       |-> targetStrategy.value,
         strategyId                           |-> strategyId.value,
         orderCapacity                        |-> orderCapacity.value,
         selfTradePreventionMode              |-> selfTradePreventionMode.value,
         execType                             |-> execType.value,
         cumQty                               |-> cumQty.value,
         leavesQty                            |-> leavesQty.value,
         cumQuoteQty                          |-> cumQuoteQty.value,
         aggressorIndicator                   |-> aggressorIndicator.value,
         tradeIdOptional                      |-> tradeIdOptional.value,
         lastPx                               |-> lastPx.value,
         lastQty                              |-> lastQty.value,
         ordStatus                            |-> ordStatus.value,
         secondaryOrderId                     |-> secondaryOrderId.value,
         secondaryExternalAccountId           |-> secondaryExternalAccountId.value,
         allocId                              |-> allocId.value,
         matchType                            |-> matchType.value,
         workingFloor                         |-> workingFloor.value,
         workingIndicator                     |-> workingIndicator.value,
         workingTime                          |-> workingTime.value,
         trailingTime                         |-> trailingTime.value,
         preventedMatchId                     |-> preventedMatchId.value,
         preventedExecutionPrice              |-> preventedExecutionPrice.value,
         preventedExecutionQty                |-> preventedExecutionQty.value,
         tradeGroupId                         |-> tradeGroupId.value,
         counterOrderId                       |-> counterOrderId.value,
         preventedQty                         |-> preventedQty.value,
         lastPreventedQty                     |-> lastPreventedQty.value,
         sor                                  |-> sor.value,
         ordRejReason                         |-> ordRejReason.value,
         errorCodeOptional                    |-> errorCodeOptional.value,
         expiryReason                         |-> expiryReason.value,
         quoteNotionalLimit                   |-> quoteNotionalLimit.value,
         effectiveSelfTradePreventionMode     |-> effectiveSelfTradePreventionMode.value,
         executionReportMessageMiscFeesGroups |-> executionReportMessageMiscFeesGroups.value,
         clOrdId                              |-> clOrdId.value,
         origClOrdId                          |-> origClOrdId.value,
         symbol                               |-> symbol.value,
         secondarySymbol                      |-> secondarySymbol.value,
         counterSymbol                        |-> counterSymbol.value,
         errorText                            |-> errorText.value ], errorText.rest)

ZeroExecutionReportMessage ==
    [ priceExponent                        |-> [i \in 1 .. 1 |-> 0],
      qtyExponent                          |-> [i \in 1 .. 1 |-> 0],
      execId                               |-> [i \in 1 .. 8 |-> 0],
      orderId                              |-> [i \in 1 .. 8 |-> 0],
      orderQtyOptional                     |-> [i \in 1 .. 8 |-> 0],
      ordType                              |-> [i \in 1 .. 1 |-> 0],
      side                                 |-> [i \in 1 .. 1 |-> 0],
      execInst                             |-> [i \in 1 .. 1 |-> 0],
      price                                |-> [i \in 1 .. 8 |-> 0],
      triggerType                          |-> [i \in 1 .. 1 |-> 0],
      triggerAction                        |-> [i \in 1 .. 1 |-> 0],
      triggerPrice                         |-> [i \in 1 .. 8 |-> 0],
      triggerPriceType                     |-> [i \in 1 .. 1 |-> 0],
      triggerPriceDirection                |-> [i \in 1 .. 1 |-> 0],
      triggerTrailingDeltaBips             |-> [i \in 1 .. 8 |-> 0],
      pegOffsetValue                       |-> [i \in 1 .. 1 |-> 0],
      pegPriceType                         |-> [i \in 1 .. 1 |-> 0],
      pegMoveType                          |-> [i \in 1 .. 1 |-> 0],
      pegOffsetType                        |-> [i \in 1 .. 1 |-> 0],
      peggedPrice                          |-> [i \in 1 .. 8 |-> 0],
      timeInForce                          |-> [i \in 1 .. 1 |-> 0],
      transactTimeOptional                 |-> [i \in 1 .. 8 |-> 0],
      orderCreationTime                    |-> [i \in 1 .. 8 |-> 0],
      maxFloor                             |-> [i \in 1 .. 8 |-> 0],
      listId                               |-> [i \in 1 .. 8 |-> 0],
      cashOrderQty                         |-> [i \in 1 .. 8 |-> 0],
      targetStrategy                       |-> [i \in 1 .. 4 |-> 0],
      strategyId                           |-> [i \in 1 .. 8 |-> 0],
      orderCapacity                        |-> [i \in 1 .. 1 |-> 0],
      selfTradePreventionMode              |-> [i \in 1 .. 1 |-> 0],
      execType                             |-> [i \in 1 .. 1 |-> 0],
      cumQty                               |-> [i \in 1 .. 8 |-> 0],
      leavesQty                            |-> [i \in 1 .. 8 |-> 0],
      cumQuoteQty                          |-> [i \in 1 .. 8 |-> 0],
      aggressorIndicator                   |-> [i \in 1 .. 1 |-> 0],
      tradeIdOptional                      |-> [i \in 1 .. 8 |-> 0],
      lastPx                               |-> [i \in 1 .. 8 |-> 0],
      lastQty                              |-> [i \in 1 .. 8 |-> 0],
      ordStatus                            |-> [i \in 1 .. 1 |-> 0],
      secondaryOrderId                     |-> [i \in 1 .. 8 |-> 0],
      secondaryExternalAccountId           |-> [i \in 1 .. 8 |-> 0],
      allocId                              |-> [i \in 1 .. 8 |-> 0],
      matchType                            |-> [i \in 1 .. 1 |-> 0],
      workingFloor                         |-> [i \in 1 .. 1 |-> 0],
      workingIndicator                     |-> [i \in 1 .. 1 |-> 0],
      workingTime                          |-> [i \in 1 .. 8 |-> 0],
      trailingTime                         |-> [i \in 1 .. 8 |-> 0],
      preventedMatchId                     |-> [i \in 1 .. 8 |-> 0],
      preventedExecutionPrice              |-> [i \in 1 .. 8 |-> 0],
      preventedExecutionQty                |-> [i \in 1 .. 8 |-> 0],
      tradeGroupId                         |-> [i \in 1 .. 8 |-> 0],
      counterOrderId                       |-> [i \in 1 .. 8 |-> 0],
      preventedQty                         |-> [i \in 1 .. 8 |-> 0],
      lastPreventedQty                     |-> [i \in 1 .. 8 |-> 0],
      sor                                  |-> [i \in 1 .. 1 |-> 0],
      ordRejReason                         |-> [i \in 1 .. 1 |-> 0],
      errorCodeOptional                    |-> [i \in 1 .. 4 |-> 0],
      expiryReason                         |-> [i \in 1 .. 1 |-> 0],
      quoteNotionalLimit                   |-> [i \in 1 .. 8 |-> 0],
      effectiveSelfTradePreventionMode     |-> [i \in 1 .. 1 |-> 0],
      executionReportMessageMiscFeesGroups |-> ZeroExecutionReportMessageMiscFeesGroups,
      clOrdId                              |-> ZeroClOrdId2,
      origClOrdId                          |-> ZeroOrigClOrdId,
      symbol                               |-> ZeroSymbol2,
      secondarySymbol                      |-> ZeroSecondarySymbol,
      counterSymbol                        |-> ZeroCounterSymbol,
      errorText                            |-> ZeroErrorText2 ]

(* Execution Report Message at zero, then each field in turn at the values it is checked at *)
CheckedExecutionReportMessage ==
    { ZeroExecutionReportMessage }
        \cup { [ZeroExecutionReportMessage EXCEPT !.priceExponent = one] : one \in Sample(1) }
        \cup { [ZeroExecutionReportMessage EXCEPT !.qtyExponent = one] : one \in Sample(1) }
        \cup { [ZeroExecutionReportMessage EXCEPT !.execId = one] : one \in Sample(8) }
        \cup { [ZeroExecutionReportMessage EXCEPT !.orderId = one] : one \in Sample(8) }
        \cup { [ZeroExecutionReportMessage EXCEPT !.orderQtyOptional = one] : one \in Sample(8) }
        \cup { [ZeroExecutionReportMessage EXCEPT !.ordType = one] : one \in Sample(1) }
        \cup { [ZeroExecutionReportMessage EXCEPT !.side = one] : one \in Sample(1) }
        \cup { [ZeroExecutionReportMessage EXCEPT !.execInst = one] : one \in Sample(1) }
        \cup { [ZeroExecutionReportMessage EXCEPT !.price = one] : one \in Sample(8) }
        \cup { [ZeroExecutionReportMessage EXCEPT !.triggerType = one] : one \in Sample(1) }
        \cup { [ZeroExecutionReportMessage EXCEPT !.triggerAction = one] : one \in Sample(1) }
        \cup { [ZeroExecutionReportMessage EXCEPT !.triggerPrice = one] : one \in Sample(8) }
        \cup { [ZeroExecutionReportMessage EXCEPT !.triggerPriceType = one] : one \in Sample(1) }
        \cup { [ZeroExecutionReportMessage EXCEPT !.triggerPriceDirection = one] : one \in Sample(1) }
        \cup { [ZeroExecutionReportMessage EXCEPT !.triggerTrailingDeltaBips = one] : one \in Sample(8) }
        \cup { [ZeroExecutionReportMessage EXCEPT !.pegOffsetValue = one] : one \in Sample(1) }
        \cup { [ZeroExecutionReportMessage EXCEPT !.pegPriceType = one] : one \in Sample(1) }
        \cup { [ZeroExecutionReportMessage EXCEPT !.pegMoveType = one] : one \in Sample(1) }
        \cup { [ZeroExecutionReportMessage EXCEPT !.pegOffsetType = one] : one \in Sample(1) }
        \cup { [ZeroExecutionReportMessage EXCEPT !.peggedPrice = one] : one \in Sample(8) }
        \cup { [ZeroExecutionReportMessage EXCEPT !.timeInForce = one] : one \in Sample(1) }
        \cup { [ZeroExecutionReportMessage EXCEPT !.transactTimeOptional = one] : one \in Sample(8) }
        \cup { [ZeroExecutionReportMessage EXCEPT !.orderCreationTime = one] : one \in Sample(8) }
        \cup { [ZeroExecutionReportMessage EXCEPT !.maxFloor = one] : one \in Sample(8) }
        \cup { [ZeroExecutionReportMessage EXCEPT !.listId = one] : one \in Sample(8) }
        \cup { [ZeroExecutionReportMessage EXCEPT !.cashOrderQty = one] : one \in Sample(8) }
        \cup { [ZeroExecutionReportMessage EXCEPT !.targetStrategy = one] : one \in Sample(4) }
        \cup { [ZeroExecutionReportMessage EXCEPT !.strategyId = one] : one \in Sample(8) }
        \cup { [ZeroExecutionReportMessage EXCEPT !.orderCapacity = one] : one \in Sample(1) }
        \cup { [ZeroExecutionReportMessage EXCEPT !.selfTradePreventionMode = one] : one \in Sample(1) }
        \cup { [ZeroExecutionReportMessage EXCEPT !.execType = one] : one \in Sample(1) }
        \cup { [ZeroExecutionReportMessage EXCEPT !.cumQty = one] : one \in Sample(8) }
        \cup { [ZeroExecutionReportMessage EXCEPT !.leavesQty = one] : one \in Sample(8) }
        \cup { [ZeroExecutionReportMessage EXCEPT !.cumQuoteQty = one] : one \in Sample(8) }
        \cup { [ZeroExecutionReportMessage EXCEPT !.aggressorIndicator = one] : one \in Sample(1) }
        \cup { [ZeroExecutionReportMessage EXCEPT !.tradeIdOptional = one] : one \in Sample(8) }
        \cup { [ZeroExecutionReportMessage EXCEPT !.lastPx = one] : one \in Sample(8) }
        \cup { [ZeroExecutionReportMessage EXCEPT !.lastQty = one] : one \in Sample(8) }
        \cup { [ZeroExecutionReportMessage EXCEPT !.ordStatus = one] : one \in Sample(1) }
        \cup { [ZeroExecutionReportMessage EXCEPT !.secondaryOrderId = one] : one \in Sample(8) }
        \cup { [ZeroExecutionReportMessage EXCEPT !.secondaryExternalAccountId = one] : one \in Sample(8) }
        \cup { [ZeroExecutionReportMessage EXCEPT !.allocId = one] : one \in Sample(8) }
        \cup { [ZeroExecutionReportMessage EXCEPT !.matchType = one] : one \in Sample(1) }
        \cup { [ZeroExecutionReportMessage EXCEPT !.workingFloor = one] : one \in Sample(1) }
        \cup { [ZeroExecutionReportMessage EXCEPT !.workingIndicator = one] : one \in Sample(1) }
        \cup { [ZeroExecutionReportMessage EXCEPT !.workingTime = one] : one \in Sample(8) }
        \cup { [ZeroExecutionReportMessage EXCEPT !.trailingTime = one] : one \in Sample(8) }
        \cup { [ZeroExecutionReportMessage EXCEPT !.preventedMatchId = one] : one \in Sample(8) }
        \cup { [ZeroExecutionReportMessage EXCEPT !.preventedExecutionPrice = one] : one \in Sample(8) }
        \cup { [ZeroExecutionReportMessage EXCEPT !.preventedExecutionQty = one] : one \in Sample(8) }
        \cup { [ZeroExecutionReportMessage EXCEPT !.tradeGroupId = one] : one \in Sample(8) }
        \cup { [ZeroExecutionReportMessage EXCEPT !.counterOrderId = one] : one \in Sample(8) }
        \cup { [ZeroExecutionReportMessage EXCEPT !.preventedQty = one] : one \in Sample(8) }
        \cup { [ZeroExecutionReportMessage EXCEPT !.lastPreventedQty = one] : one \in Sample(8) }
        \cup { [ZeroExecutionReportMessage EXCEPT !.sor = one] : one \in Sample(1) }
        \cup { [ZeroExecutionReportMessage EXCEPT !.ordRejReason = one] : one \in Sample(1) }
        \cup { [ZeroExecutionReportMessage EXCEPT !.errorCodeOptional = one] : one \in Sample(4) }
        \cup { [ZeroExecutionReportMessage EXCEPT !.expiryReason = one] : one \in Sample(1) }
        \cup { [ZeroExecutionReportMessage EXCEPT !.quoteNotionalLimit = one] : one \in Sample(8) }
        \cup { [ZeroExecutionReportMessage EXCEPT !.effectiveSelfTradePreventionMode = one] : one \in Sample(1) }
        \cup { [ZeroExecutionReportMessage EXCEPT !.executionReportMessageMiscFeesGroups = one] : one \in CheckedExecutionReportMessageMiscFeesGroups }
        \cup { [ZeroExecutionReportMessage EXCEPT !.clOrdId = one] : one \in CheckedClOrdId2 }
        \cup { [ZeroExecutionReportMessage EXCEPT !.origClOrdId = one] : one \in CheckedOrigClOrdId }
        \cup { [ZeroExecutionReportMessage EXCEPT !.symbol = one] : one \in CheckedSymbol2 }
        \cup { [ZeroExecutionReportMessage EXCEPT !.secondarySymbol = one] : one \in CheckedSecondarySymbol }
        \cup { [ZeroExecutionReportMessage EXCEPT !.counterSymbol = one] : one \in CheckedCounterSymbol }
        \cup { [ZeroExecutionReportMessage EXCEPT !.errorText = one] : one \in CheckedErrorText2 }

(***************************************************************************)
(* Cl Ord Id                                                               *)
(***************************************************************************)

ClOrdId3 ==
    [ clOrdIdData : SampleBytes ]

EncodeClOrdId3(message) ==
    EncodeUIntBE(Len(message.clOrdIdData), 1)
        \o message.clOrdIdData

DecodeClOrdId3(bytes) ==
    LET clOrdIdLength == ReadUIntBE(bytes, 1) IN IF ~clOrdIdLength.ok THEN Fail ELSE
    LET clOrdIdData == ReadBytes(clOrdIdLength.rest, clOrdIdLength.value) IN IF ~clOrdIdData.ok THEN Fail ELSE
    Ok([ clOrdIdData |-> clOrdIdData.value ], clOrdIdData.rest)

ZeroClOrdId3 ==
    [ clOrdIdData |-> << >> ]

(* Cl Ord Id at zero, then each field in turn at the values it is checked at *)
CheckedClOrdId3 ==
    { ZeroClOrdId3 }
        \cup { [ZeroClOrdId3 EXCEPT !.clOrdIdData = one] : one \in SampleBytes }

(***************************************************************************)
(* Orig Cl Ord Id                                                          *)
(***************************************************************************)

OrigClOrdId2 ==
    [ origClOrdIdData : SampleBytes ]

EncodeOrigClOrdId2(message) ==
    EncodeUIntBE(Len(message.origClOrdIdData), 1)
        \o message.origClOrdIdData

DecodeOrigClOrdId2(bytes) ==
    LET origClOrdIdLength == ReadUIntBE(bytes, 1) IN IF ~origClOrdIdLength.ok THEN Fail ELSE
    LET origClOrdIdData == ReadBytes(origClOrdIdLength.rest, origClOrdIdLength.value) IN IF ~origClOrdIdData.ok THEN Fail ELSE
    Ok([ origClOrdIdData |-> origClOrdIdData.value ], origClOrdIdData.rest)

ZeroOrigClOrdId2 ==
    [ origClOrdIdData |-> << >> ]

(* Orig Cl Ord Id at zero, then each field in turn at the values it is checked at *)
CheckedOrigClOrdId2 ==
    { ZeroOrigClOrdId2 }
        \cup { [ZeroOrigClOrdId2 EXCEPT !.origClOrdIdData = one] : one \in SampleBytes }

(***************************************************************************)
(* Orig Cl List Id                                                         *)
(***************************************************************************)

OrigClListId ==
    [ origClListIdData : SampleBytes ]

EncodeOrigClListId(message) ==
    EncodeUIntBE(Len(message.origClListIdData), 1)
        \o message.origClListIdData

DecodeOrigClListId(bytes) ==
    LET origClListIdLength == ReadUIntBE(bytes, 1) IN IF ~origClListIdLength.ok THEN Fail ELSE
    LET origClListIdData == ReadBytes(origClListIdLength.rest, origClListIdLength.value) IN IF ~origClListIdData.ok THEN Fail ELSE
    Ok([ origClListIdData |-> origClListIdData.value ], origClListIdData.rest)

ZeroOrigClListId ==
    [ origClListIdData |-> << >> ]

(* Orig Cl List Id at zero, then each field in turn at the values it is checked at *)
CheckedOrigClListId ==
    { ZeroOrigClListId }
        \cup { [ZeroOrigClListId EXCEPT !.origClListIdData = one] : one \in SampleBytes }

(***************************************************************************)
(* Symbol                                                                  *)
(***************************************************************************)

Symbol3 ==
    [ symbolData : SampleBytes ]

EncodeSymbol3(message) ==
    EncodeUIntBE(Len(message.symbolData), 1)
        \o message.symbolData

DecodeSymbol3(bytes) ==
    LET symbolLength == ReadUIntBE(bytes, 1) IN IF ~symbolLength.ok THEN Fail ELSE
    LET symbolData == ReadBytes(symbolLength.rest, symbolLength.value) IN IF ~symbolData.ok THEN Fail ELSE
    Ok([ symbolData |-> symbolData.value ], symbolData.rest)

ZeroSymbol3 ==
    [ symbolData |-> << >> ]

(* Symbol at zero, then each field in turn at the values it is checked at *)
CheckedSymbol3 ==
    { ZeroSymbol3 }
        \cup { [ZeroSymbol3 EXCEPT !.symbolData = one] : one \in SampleBytes }

(***************************************************************************)
(* Error Text                                                              *)
(***************************************************************************)

ErrorText3 ==
    [ errorTextData : SampleBytes ]

EncodeErrorText3(message) ==
    EncodeUIntLE(Len(message.errorTextData), 2)
        \o message.errorTextData

DecodeErrorText3(bytes) ==
    LET errorTextLength == ReadUIntLE(bytes, 2) IN IF ~errorTextLength.ok THEN Fail ELSE
    LET errorTextData == ReadBytes(errorTextLength.rest, errorTextLength.value) IN IF ~errorTextData.ok THEN Fail ELSE
    Ok([ errorTextData |-> errorTextData.value ], errorTextData.rest)

ZeroErrorText3 ==
    [ errorTextData |-> << >> ]

(* Error Text at zero, then each field in turn at the values it is checked at *)
CheckedErrorText3 ==
    { ZeroErrorText3 }
        \cup { [ZeroErrorText3 EXCEPT !.errorTextData = one] : one \in SampleBytes }

(***************************************************************************)
(* Order Cancel Reject Message                                             *)
(***************************************************************************)

OrderCancelRejectMessage ==
    [ orderId            : Sample(8),
      listId             : Sample(8),
      cancelRestrictions : Sample(1),
      cxlRejResponseTo   : Sample(1),
      errorCode          : Sample(4),
      clOrdId            : ClOrdId3,
      origClOrdId        : OrigClOrdId2,
      origClListId       : OrigClListId,
      symbol             : Symbol3,
      errorText          : ErrorText3 ]

EncodeOrderCancelRejectMessage(message) ==
    message.orderId
        \o message.listId
        \o message.cancelRestrictions
        \o message.cxlRejResponseTo
        \o message.errorCode
        \o EncodeClOrdId3(message.clOrdId)
        \o EncodeOrigClOrdId2(message.origClOrdId)
        \o EncodeOrigClListId(message.origClListId)
        \o EncodeSymbol3(message.symbol)
        \o EncodeErrorText3(message.errorText)

DecodeOrderCancelRejectMessage(bytes) ==
    LET orderId == ReadBytes(bytes, 8) IN IF ~orderId.ok THEN Fail ELSE
    LET listId == ReadBytes(orderId.rest, 8) IN IF ~listId.ok THEN Fail ELSE
    LET cancelRestrictions == ReadBytes(listId.rest, 1) IN IF ~cancelRestrictions.ok THEN Fail ELSE
    LET cxlRejResponseTo == ReadBytes(cancelRestrictions.rest, 1) IN IF ~cxlRejResponseTo.ok THEN Fail ELSE
    LET errorCode == ReadBytes(cxlRejResponseTo.rest, 4) IN IF ~errorCode.ok THEN Fail ELSE
    LET clOrdId == DecodeClOrdId3(errorCode.rest) IN IF ~clOrdId.ok THEN Fail ELSE
    LET origClOrdId == DecodeOrigClOrdId2(clOrdId.rest) IN IF ~origClOrdId.ok THEN Fail ELSE
    LET origClListId == DecodeOrigClListId(origClOrdId.rest) IN IF ~origClListId.ok THEN Fail ELSE
    LET symbol == DecodeSymbol3(origClListId.rest) IN IF ~symbol.ok THEN Fail ELSE
    LET errorText == DecodeErrorText3(symbol.rest) IN IF ~errorText.ok THEN Fail ELSE
    Ok([ orderId            |-> orderId.value,
         listId             |-> listId.value,
         cancelRestrictions |-> cancelRestrictions.value,
         cxlRejResponseTo   |-> cxlRejResponseTo.value,
         errorCode          |-> errorCode.value,
         clOrdId            |-> clOrdId.value,
         origClOrdId        |-> origClOrdId.value,
         origClListId       |-> origClListId.value,
         symbol             |-> symbol.value,
         errorText          |-> errorText.value ], errorText.rest)

ZeroOrderCancelRejectMessage ==
    [ orderId            |-> [i \in 1 .. 8 |-> 0],
      listId             |-> [i \in 1 .. 8 |-> 0],
      cancelRestrictions |-> [i \in 1 .. 1 |-> 0],
      cxlRejResponseTo   |-> [i \in 1 .. 1 |-> 0],
      errorCode          |-> [i \in 1 .. 4 |-> 0],
      clOrdId            |-> ZeroClOrdId3,
      origClOrdId        |-> ZeroOrigClOrdId2,
      origClListId       |-> ZeroOrigClListId,
      symbol             |-> ZeroSymbol3,
      errorText          |-> ZeroErrorText3 ]

(* Order Cancel Reject Message at zero, then each field in turn at the values it is checked at *)
CheckedOrderCancelRejectMessage ==
    { ZeroOrderCancelRejectMessage }
        \cup { [ZeroOrderCancelRejectMessage EXCEPT !.orderId = one] : one \in Sample(8) }
        \cup { [ZeroOrderCancelRejectMessage EXCEPT !.listId = one] : one \in Sample(8) }
        \cup { [ZeroOrderCancelRejectMessage EXCEPT !.cancelRestrictions = one] : one \in Sample(1) }
        \cup { [ZeroOrderCancelRejectMessage EXCEPT !.cxlRejResponseTo = one] : one \in Sample(1) }
        \cup { [ZeroOrderCancelRejectMessage EXCEPT !.errorCode = one] : one \in Sample(4) }
        \cup { [ZeroOrderCancelRejectMessage EXCEPT !.clOrdId = one] : one \in CheckedClOrdId3 }
        \cup { [ZeroOrderCancelRejectMessage EXCEPT !.origClOrdId = one] : one \in CheckedOrigClOrdId2 }
        \cup { [ZeroOrderCancelRejectMessage EXCEPT !.origClListId = one] : one \in CheckedOrigClListId }
        \cup { [ZeroOrderCancelRejectMessage EXCEPT !.symbol = one] : one \in CheckedSymbol3 }
        \cup { [ZeroOrderCancelRejectMessage EXCEPT !.errorText = one] : one \in CheckedErrorText3 }

(***************************************************************************)
(* Cancel Cl Ord Id                                                        *)
(***************************************************************************)

CancelClOrdId ==
    [ cancelClOrdIdData : SampleBytes ]

EncodeCancelClOrdId(message) ==
    EncodeUIntBE(Len(message.cancelClOrdIdData), 1)
        \o message.cancelClOrdIdData

DecodeCancelClOrdId(bytes) ==
    LET cancelClOrdIdLength == ReadUIntBE(bytes, 1) IN IF ~cancelClOrdIdLength.ok THEN Fail ELSE
    LET cancelClOrdIdData == ReadBytes(cancelClOrdIdLength.rest, cancelClOrdIdLength.value) IN IF ~cancelClOrdIdData.ok THEN Fail ELSE
    Ok([ cancelClOrdIdData |-> cancelClOrdIdData.value ], cancelClOrdIdData.rest)

ZeroCancelClOrdId ==
    [ cancelClOrdIdData |-> << >> ]

(* Cancel Cl Ord Id at zero, then each field in turn at the values it is checked at *)
CheckedCancelClOrdId ==
    { ZeroCancelClOrdId }
        \cup { [ZeroCancelClOrdId EXCEPT !.cancelClOrdIdData = one] : one \in SampleBytes }

(***************************************************************************)
(* Orig Cl Ord Id                                                          *)
(***************************************************************************)

OrigClOrdId3 ==
    [ origClOrdIdData : SampleBytes ]

EncodeOrigClOrdId3(message) ==
    EncodeUIntBE(Len(message.origClOrdIdData), 1)
        \o message.origClOrdIdData

DecodeOrigClOrdId3(bytes) ==
    LET origClOrdIdLength == ReadUIntBE(bytes, 1) IN IF ~origClOrdIdLength.ok THEN Fail ELSE
    LET origClOrdIdData == ReadBytes(origClOrdIdLength.rest, origClOrdIdLength.value) IN IF ~origClOrdIdData.ok THEN Fail ELSE
    Ok([ origClOrdIdData |-> origClOrdIdData.value ], origClOrdIdData.rest)

ZeroOrigClOrdId3 ==
    [ origClOrdIdData |-> << >> ]

(* Orig Cl Ord Id at zero, then each field in turn at the values it is checked at *)
CheckedOrigClOrdId3 ==
    { ZeroOrigClOrdId3 }
        \cup { [ZeroOrigClOrdId3 EXCEPT !.origClOrdIdData = one] : one \in SampleBytes }

(***************************************************************************)
(* Cl Ord Id                                                               *)
(***************************************************************************)

ClOrdId4 ==
    [ clOrdIdData : SampleBytes ]

EncodeClOrdId4(message) ==
    EncodeUIntBE(Len(message.clOrdIdData), 1)
        \o message.clOrdIdData

DecodeClOrdId4(bytes) ==
    LET clOrdIdLength == ReadUIntBE(bytes, 1) IN IF ~clOrdIdLength.ok THEN Fail ELSE
    LET clOrdIdData == ReadBytes(clOrdIdLength.rest, clOrdIdLength.value) IN IF ~clOrdIdData.ok THEN Fail ELSE
    Ok([ clOrdIdData |-> clOrdIdData.value ], clOrdIdData.rest)

ZeroClOrdId4 ==
    [ clOrdIdData |-> << >> ]

(* Cl Ord Id at zero, then each field in turn at the values it is checked at *)
CheckedClOrdId4 ==
    { ZeroClOrdId4 }
        \cup { [ZeroClOrdId4 EXCEPT !.clOrdIdData = one] : one \in SampleBytes }

(***************************************************************************)
(* Symbol                                                                  *)
(***************************************************************************)

Symbol4 ==
    [ symbolData : SampleBytes ]

EncodeSymbol4(message) ==
    EncodeUIntBE(Len(message.symbolData), 1)
        \o message.symbolData

DecodeSymbol4(bytes) ==
    LET symbolLength == ReadUIntBE(bytes, 1) IN IF ~symbolLength.ok THEN Fail ELSE
    LET symbolData == ReadBytes(symbolLength.rest, symbolLength.value) IN IF ~symbolData.ok THEN Fail ELSE
    Ok([ symbolData |-> symbolData.value ], symbolData.rest)

ZeroSymbol4 ==
    [ symbolData |-> << >> ]

(* Symbol at zero, then each field in turn at the values it is checked at *)
CheckedSymbol4 ==
    { ZeroSymbol4 }
        \cup { [ZeroSymbol4 EXCEPT !.symbolData = one] : one \in SampleBytes }

(***************************************************************************)
(* Order Cancel Request And New Order Single Message                       *)
(***************************************************************************)

OrderCancelRequestAndNewOrderSingleMessage ==
    [ orderCancelRequestAndNewOrderSingleMode : Sample(1),
      orderRateLimitExceededMode              : Sample(1),
      orderId                                 : Sample(8),
      cancelRestrictions                      : Sample(1),
      priceExponent                           : Sample(1),
      qtyExponent                             : Sample(1),
      orderQtyOptional                        : Sample(8),
      ordType                                 : Sample(1),
      execInst                                : Sample(1),
      price                                   : Sample(8),
      triggerType                             : Sample(1),
      triggerAction                           : Sample(1),
      triggerPrice                            : Sample(8),
      triggerPriceType                        : Sample(1),
      triggerPriceDirection                   : Sample(1),
      triggerTrailingDeltaBips                : Sample(8),
      pegOffsetValue                          : Sample(1),
      pegPriceType                            : Sample(1),
      pegMoveType                             : Sample(1),
      pegOffsetType                           : Sample(1),
      side                                    : Sample(1),
      timeInForce                             : Sample(1),
      maxFloor                                : Sample(8),
      cashOrderQty                            : Sample(8),
      targetStrategy                          : Sample(4),
      strategyId                              : Sample(8),
      selfTradePreventionMode                 : Sample(1),
      quoteNotionalLimit                      : Sample(8),
      cancelClOrdId                           : CancelClOrdId,
      origClOrdId                             : OrigClOrdId3,
      clOrdId                                 : ClOrdId4,
      symbol                                  : Symbol4 ]

EncodeOrderCancelRequestAndNewOrderSingleMessage(message) ==
    message.orderCancelRequestAndNewOrderSingleMode
        \o message.orderRateLimitExceededMode
        \o message.orderId
        \o message.cancelRestrictions
        \o message.priceExponent
        \o message.qtyExponent
        \o message.orderQtyOptional
        \o message.ordType
        \o message.execInst
        \o message.price
        \o message.triggerType
        \o message.triggerAction
        \o message.triggerPrice
        \o message.triggerPriceType
        \o message.triggerPriceDirection
        \o message.triggerTrailingDeltaBips
        \o message.pegOffsetValue
        \o message.pegPriceType
        \o message.pegMoveType
        \o message.pegOffsetType
        \o message.side
        \o message.timeInForce
        \o message.maxFloor
        \o message.cashOrderQty
        \o message.targetStrategy
        \o message.strategyId
        \o message.selfTradePreventionMode
        \o message.quoteNotionalLimit
        \o EncodeCancelClOrdId(message.cancelClOrdId)
        \o EncodeOrigClOrdId3(message.origClOrdId)
        \o EncodeClOrdId4(message.clOrdId)
        \o EncodeSymbol4(message.symbol)

DecodeOrderCancelRequestAndNewOrderSingleMessage(bytes) ==
    LET orderCancelRequestAndNewOrderSingleMode == ReadBytes(bytes, 1) IN IF ~orderCancelRequestAndNewOrderSingleMode.ok THEN Fail ELSE
    LET orderRateLimitExceededMode == ReadBytes(orderCancelRequestAndNewOrderSingleMode.rest, 1) IN IF ~orderRateLimitExceededMode.ok THEN Fail ELSE
    LET orderId == ReadBytes(orderRateLimitExceededMode.rest, 8) IN IF ~orderId.ok THEN Fail ELSE
    LET cancelRestrictions == ReadBytes(orderId.rest, 1) IN IF ~cancelRestrictions.ok THEN Fail ELSE
    LET priceExponent == ReadBytes(cancelRestrictions.rest, 1) IN IF ~priceExponent.ok THEN Fail ELSE
    LET qtyExponent == ReadBytes(priceExponent.rest, 1) IN IF ~qtyExponent.ok THEN Fail ELSE
    LET orderQtyOptional == ReadBytes(qtyExponent.rest, 8) IN IF ~orderQtyOptional.ok THEN Fail ELSE
    LET ordType == ReadBytes(orderQtyOptional.rest, 1) IN IF ~ordType.ok THEN Fail ELSE
    LET execInst == ReadBytes(ordType.rest, 1) IN IF ~execInst.ok THEN Fail ELSE
    LET price == ReadBytes(execInst.rest, 8) IN IF ~price.ok THEN Fail ELSE
    LET triggerType == ReadBytes(price.rest, 1) IN IF ~triggerType.ok THEN Fail ELSE
    LET triggerAction == ReadBytes(triggerType.rest, 1) IN IF ~triggerAction.ok THEN Fail ELSE
    LET triggerPrice == ReadBytes(triggerAction.rest, 8) IN IF ~triggerPrice.ok THEN Fail ELSE
    LET triggerPriceType == ReadBytes(triggerPrice.rest, 1) IN IF ~triggerPriceType.ok THEN Fail ELSE
    LET triggerPriceDirection == ReadBytes(triggerPriceType.rest, 1) IN IF ~triggerPriceDirection.ok THEN Fail ELSE
    LET triggerTrailingDeltaBips == ReadBytes(triggerPriceDirection.rest, 8) IN IF ~triggerTrailingDeltaBips.ok THEN Fail ELSE
    LET pegOffsetValue == ReadBytes(triggerTrailingDeltaBips.rest, 1) IN IF ~pegOffsetValue.ok THEN Fail ELSE
    LET pegPriceType == ReadBytes(pegOffsetValue.rest, 1) IN IF ~pegPriceType.ok THEN Fail ELSE
    LET pegMoveType == ReadBytes(pegPriceType.rest, 1) IN IF ~pegMoveType.ok THEN Fail ELSE
    LET pegOffsetType == ReadBytes(pegMoveType.rest, 1) IN IF ~pegOffsetType.ok THEN Fail ELSE
    LET side == ReadBytes(pegOffsetType.rest, 1) IN IF ~side.ok THEN Fail ELSE
    LET timeInForce == ReadBytes(side.rest, 1) IN IF ~timeInForce.ok THEN Fail ELSE
    LET maxFloor == ReadBytes(timeInForce.rest, 8) IN IF ~maxFloor.ok THEN Fail ELSE
    LET cashOrderQty == ReadBytes(maxFloor.rest, 8) IN IF ~cashOrderQty.ok THEN Fail ELSE
    LET targetStrategy == ReadBytes(cashOrderQty.rest, 4) IN IF ~targetStrategy.ok THEN Fail ELSE
    LET strategyId == ReadBytes(targetStrategy.rest, 8) IN IF ~strategyId.ok THEN Fail ELSE
    LET selfTradePreventionMode == ReadBytes(strategyId.rest, 1) IN IF ~selfTradePreventionMode.ok THEN Fail ELSE
    LET quoteNotionalLimit == ReadBytes(selfTradePreventionMode.rest, 8) IN IF ~quoteNotionalLimit.ok THEN Fail ELSE
    LET cancelClOrdId == DecodeCancelClOrdId(quoteNotionalLimit.rest) IN IF ~cancelClOrdId.ok THEN Fail ELSE
    LET origClOrdId == DecodeOrigClOrdId3(cancelClOrdId.rest) IN IF ~origClOrdId.ok THEN Fail ELSE
    LET clOrdId == DecodeClOrdId4(origClOrdId.rest) IN IF ~clOrdId.ok THEN Fail ELSE
    LET symbol == DecodeSymbol4(clOrdId.rest) IN IF ~symbol.ok THEN Fail ELSE
    Ok([ orderCancelRequestAndNewOrderSingleMode |-> orderCancelRequestAndNewOrderSingleMode.value,
         orderRateLimitExceededMode              |-> orderRateLimitExceededMode.value,
         orderId                                 |-> orderId.value,
         cancelRestrictions                      |-> cancelRestrictions.value,
         priceExponent                           |-> priceExponent.value,
         qtyExponent                             |-> qtyExponent.value,
         orderQtyOptional                        |-> orderQtyOptional.value,
         ordType                                 |-> ordType.value,
         execInst                                |-> execInst.value,
         price                                   |-> price.value,
         triggerType                             |-> triggerType.value,
         triggerAction                           |-> triggerAction.value,
         triggerPrice                            |-> triggerPrice.value,
         triggerPriceType                        |-> triggerPriceType.value,
         triggerPriceDirection                   |-> triggerPriceDirection.value,
         triggerTrailingDeltaBips                |-> triggerTrailingDeltaBips.value,
         pegOffsetValue                          |-> pegOffsetValue.value,
         pegPriceType                            |-> pegPriceType.value,
         pegMoveType                             |-> pegMoveType.value,
         pegOffsetType                           |-> pegOffsetType.value,
         side                                    |-> side.value,
         timeInForce                             |-> timeInForce.value,
         maxFloor                                |-> maxFloor.value,
         cashOrderQty                            |-> cashOrderQty.value,
         targetStrategy                          |-> targetStrategy.value,
         strategyId                              |-> strategyId.value,
         selfTradePreventionMode                 |-> selfTradePreventionMode.value,
         quoteNotionalLimit                      |-> quoteNotionalLimit.value,
         cancelClOrdId                           |-> cancelClOrdId.value,
         origClOrdId                             |-> origClOrdId.value,
         clOrdId                                 |-> clOrdId.value,
         symbol                                  |-> symbol.value ], symbol.rest)

ZeroOrderCancelRequestAndNewOrderSingleMessage ==
    [ orderCancelRequestAndNewOrderSingleMode |-> [i \in 1 .. 1 |-> 0],
      orderRateLimitExceededMode              |-> [i \in 1 .. 1 |-> 0],
      orderId                                 |-> [i \in 1 .. 8 |-> 0],
      cancelRestrictions                      |-> [i \in 1 .. 1 |-> 0],
      priceExponent                           |-> [i \in 1 .. 1 |-> 0],
      qtyExponent                             |-> [i \in 1 .. 1 |-> 0],
      orderQtyOptional                        |-> [i \in 1 .. 8 |-> 0],
      ordType                                 |-> [i \in 1 .. 1 |-> 0],
      execInst                                |-> [i \in 1 .. 1 |-> 0],
      price                                   |-> [i \in 1 .. 8 |-> 0],
      triggerType                             |-> [i \in 1 .. 1 |-> 0],
      triggerAction                           |-> [i \in 1 .. 1 |-> 0],
      triggerPrice                            |-> [i \in 1 .. 8 |-> 0],
      triggerPriceType                        |-> [i \in 1 .. 1 |-> 0],
      triggerPriceDirection                   |-> [i \in 1 .. 1 |-> 0],
      triggerTrailingDeltaBips                |-> [i \in 1 .. 8 |-> 0],
      pegOffsetValue                          |-> [i \in 1 .. 1 |-> 0],
      pegPriceType                            |-> [i \in 1 .. 1 |-> 0],
      pegMoveType                             |-> [i \in 1 .. 1 |-> 0],
      pegOffsetType                           |-> [i \in 1 .. 1 |-> 0],
      side                                    |-> [i \in 1 .. 1 |-> 0],
      timeInForce                             |-> [i \in 1 .. 1 |-> 0],
      maxFloor                                |-> [i \in 1 .. 8 |-> 0],
      cashOrderQty                            |-> [i \in 1 .. 8 |-> 0],
      targetStrategy                          |-> [i \in 1 .. 4 |-> 0],
      strategyId                              |-> [i \in 1 .. 8 |-> 0],
      selfTradePreventionMode                 |-> [i \in 1 .. 1 |-> 0],
      quoteNotionalLimit                      |-> [i \in 1 .. 8 |-> 0],
      cancelClOrdId                           |-> ZeroCancelClOrdId,
      origClOrdId                             |-> ZeroOrigClOrdId3,
      clOrdId                                 |-> ZeroClOrdId4,
      symbol                                  |-> ZeroSymbol4 ]

(* Order Cancel Request And New Order Single Message at zero, then each field in turn at the values it is checked at *)
CheckedOrderCancelRequestAndNewOrderSingleMessage ==
    { ZeroOrderCancelRequestAndNewOrderSingleMessage }
        \cup { [ZeroOrderCancelRequestAndNewOrderSingleMessage EXCEPT !.orderCancelRequestAndNewOrderSingleMode = one] : one \in Sample(1) }
        \cup { [ZeroOrderCancelRequestAndNewOrderSingleMessage EXCEPT !.orderRateLimitExceededMode = one] : one \in Sample(1) }
        \cup { [ZeroOrderCancelRequestAndNewOrderSingleMessage EXCEPT !.orderId = one] : one \in Sample(8) }
        \cup { [ZeroOrderCancelRequestAndNewOrderSingleMessage EXCEPT !.cancelRestrictions = one] : one \in Sample(1) }
        \cup { [ZeroOrderCancelRequestAndNewOrderSingleMessage EXCEPT !.priceExponent = one] : one \in Sample(1) }
        \cup { [ZeroOrderCancelRequestAndNewOrderSingleMessage EXCEPT !.qtyExponent = one] : one \in Sample(1) }
        \cup { [ZeroOrderCancelRequestAndNewOrderSingleMessage EXCEPT !.orderQtyOptional = one] : one \in Sample(8) }
        \cup { [ZeroOrderCancelRequestAndNewOrderSingleMessage EXCEPT !.ordType = one] : one \in Sample(1) }
        \cup { [ZeroOrderCancelRequestAndNewOrderSingleMessage EXCEPT !.execInst = one] : one \in Sample(1) }
        \cup { [ZeroOrderCancelRequestAndNewOrderSingleMessage EXCEPT !.price = one] : one \in Sample(8) }
        \cup { [ZeroOrderCancelRequestAndNewOrderSingleMessage EXCEPT !.triggerType = one] : one \in Sample(1) }
        \cup { [ZeroOrderCancelRequestAndNewOrderSingleMessage EXCEPT !.triggerAction = one] : one \in Sample(1) }
        \cup { [ZeroOrderCancelRequestAndNewOrderSingleMessage EXCEPT !.triggerPrice = one] : one \in Sample(8) }
        \cup { [ZeroOrderCancelRequestAndNewOrderSingleMessage EXCEPT !.triggerPriceType = one] : one \in Sample(1) }
        \cup { [ZeroOrderCancelRequestAndNewOrderSingleMessage EXCEPT !.triggerPriceDirection = one] : one \in Sample(1) }
        \cup { [ZeroOrderCancelRequestAndNewOrderSingleMessage EXCEPT !.triggerTrailingDeltaBips = one] : one \in Sample(8) }
        \cup { [ZeroOrderCancelRequestAndNewOrderSingleMessage EXCEPT !.pegOffsetValue = one] : one \in Sample(1) }
        \cup { [ZeroOrderCancelRequestAndNewOrderSingleMessage EXCEPT !.pegPriceType = one] : one \in Sample(1) }
        \cup { [ZeroOrderCancelRequestAndNewOrderSingleMessage EXCEPT !.pegMoveType = one] : one \in Sample(1) }
        \cup { [ZeroOrderCancelRequestAndNewOrderSingleMessage EXCEPT !.pegOffsetType = one] : one \in Sample(1) }
        \cup { [ZeroOrderCancelRequestAndNewOrderSingleMessage EXCEPT !.side = one] : one \in Sample(1) }
        \cup { [ZeroOrderCancelRequestAndNewOrderSingleMessage EXCEPT !.timeInForce = one] : one \in Sample(1) }
        \cup { [ZeroOrderCancelRequestAndNewOrderSingleMessage EXCEPT !.maxFloor = one] : one \in Sample(8) }
        \cup { [ZeroOrderCancelRequestAndNewOrderSingleMessage EXCEPT !.cashOrderQty = one] : one \in Sample(8) }
        \cup { [ZeroOrderCancelRequestAndNewOrderSingleMessage EXCEPT !.targetStrategy = one] : one \in Sample(4) }
        \cup { [ZeroOrderCancelRequestAndNewOrderSingleMessage EXCEPT !.strategyId = one] : one \in Sample(8) }
        \cup { [ZeroOrderCancelRequestAndNewOrderSingleMessage EXCEPT !.selfTradePreventionMode = one] : one \in Sample(1) }
        \cup { [ZeroOrderCancelRequestAndNewOrderSingleMessage EXCEPT !.quoteNotionalLimit = one] : one \in Sample(8) }
        \cup { [ZeroOrderCancelRequestAndNewOrderSingleMessage EXCEPT !.cancelClOrdId = one] : one \in CheckedCancelClOrdId }
        \cup { [ZeroOrderCancelRequestAndNewOrderSingleMessage EXCEPT !.origClOrdId = one] : one \in CheckedOrigClOrdId3 }
        \cup { [ZeroOrderCancelRequestAndNewOrderSingleMessage EXCEPT !.clOrdId = one] : one \in CheckedClOrdId4 }
        \cup { [ZeroOrderCancelRequestAndNewOrderSingleMessage EXCEPT !.symbol = one] : one \in CheckedSymbol4 }

(***************************************************************************)
(* Sender Comp Id                                                          *)
(***************************************************************************)

SenderCompId ==
    [ senderCompIdData : SampleBytes ]

EncodeSenderCompId(message) ==
    EncodeUIntBE(Len(message.senderCompIdData), 1)
        \o message.senderCompIdData

DecodeSenderCompId(bytes) ==
    LET senderCompIdLength == ReadUIntBE(bytes, 1) IN IF ~senderCompIdLength.ok THEN Fail ELSE
    LET senderCompIdData == ReadBytes(senderCompIdLength.rest, senderCompIdLength.value) IN IF ~senderCompIdData.ok THEN Fail ELSE
    Ok([ senderCompIdData |-> senderCompIdData.value ], senderCompIdData.rest)

ZeroSenderCompId ==
    [ senderCompIdData |-> << >> ]

(* Sender Comp Id at zero, then each field in turn at the values it is checked at *)
CheckedSenderCompId ==
    { ZeroSenderCompId }
        \cup { [ZeroSenderCompId EXCEPT !.senderCompIdData = one] : one \in SampleBytes }

(***************************************************************************)
(* Target Comp Id                                                          *)
(***************************************************************************)

TargetCompId ==
    [ targetCompIdData : SampleBytes ]

EncodeTargetCompId(message) ==
    EncodeUIntBE(Len(message.targetCompIdData), 1)
        \o message.targetCompIdData

DecodeTargetCompId(bytes) ==
    LET targetCompIdLength == ReadUIntBE(bytes, 1) IN IF ~targetCompIdLength.ok THEN Fail ELSE
    LET targetCompIdData == ReadBytes(targetCompIdLength.rest, targetCompIdLength.value) IN IF ~targetCompIdData.ok THEN Fail ELSE
    Ok([ targetCompIdData |-> targetCompIdData.value ], targetCompIdData.rest)

ZeroTargetCompId ==
    [ targetCompIdData |-> << >> ]

(* Target Comp Id at zero, then each field in turn at the values it is checked at *)
CheckedTargetCompId ==
    { ZeroTargetCompId }
        \cup { [ZeroTargetCompId EXCEPT !.targetCompIdData = one] : one \in SampleBytes }

(***************************************************************************)
(* Raw Data                                                                *)
(***************************************************************************)

RawData ==
    [ rawDataData : SampleBytes ]

EncodeRawData(message) ==
    EncodeUIntLE(Len(message.rawDataData), 2)
        \o message.rawDataData

DecodeRawData(bytes) ==
    LET rawDataLength == ReadUIntLE(bytes, 2) IN IF ~rawDataLength.ok THEN Fail ELSE
    LET rawDataData == ReadBytes(rawDataLength.rest, rawDataLength.value) IN IF ~rawDataData.ok THEN Fail ELSE
    Ok([ rawDataData |-> rawDataData.value ], rawDataData.rest)

ZeroRawData ==
    [ rawDataData |-> << >> ]

(* Raw Data at zero, then each field in turn at the values it is checked at *)
CheckedRawData ==
    { ZeroRawData }
        \cup { [ZeroRawData EXCEPT !.rawDataData = one] : one \in SampleBytes }

(***************************************************************************)
(* Username                                                                *)
(***************************************************************************)

Username ==
    [ usernameData : SampleBytes ]

EncodeUsername(message) ==
    EncodeUIntLE(Len(message.usernameData), 2)
        \o message.usernameData

DecodeUsername(bytes) ==
    LET usernameLength == ReadUIntLE(bytes, 2) IN IF ~usernameLength.ok THEN Fail ELSE
    LET usernameData == ReadBytes(usernameLength.rest, usernameLength.value) IN IF ~usernameData.ok THEN Fail ELSE
    Ok([ usernameData |-> usernameData.value ], usernameData.rest)

ZeroUsername ==
    [ usernameData |-> << >> ]

(* Username at zero, then each field in turn at the values it is checked at *)
CheckedUsername ==
    { ZeroUsername }
        \cup { [ZeroUsername EXCEPT !.usernameData = one] : one \in SampleBytes }

(***************************************************************************)
(* Logon Message                                                           *)
(***************************************************************************)

LogonMessage ==
    [ encryptMethod       : Sample(1),
      heartBtInt          : Sample(4),
      resetSeqNumFlag     : Sample(1),
      messageHandling     : Sample(1),
      responseMode        : Sample(1),
      executionReportType : Sample(1),
      dropCopyFlag        : Sample(1),
      recvWindow          : Sample(4),
      senderCompId        : SenderCompId,
      targetCompId        : TargetCompId,
      rawData             : RawData,
      username            : Username ]

EncodeLogonMessage(message) ==
    message.encryptMethod
        \o message.heartBtInt
        \o message.resetSeqNumFlag
        \o message.messageHandling
        \o message.responseMode
        \o message.executionReportType
        \o message.dropCopyFlag
        \o message.recvWindow
        \o EncodeSenderCompId(message.senderCompId)
        \o EncodeTargetCompId(message.targetCompId)
        \o EncodeRawData(message.rawData)
        \o EncodeUsername(message.username)

DecodeLogonMessage(bytes) ==
    LET encryptMethod == ReadBytes(bytes, 1) IN IF ~encryptMethod.ok THEN Fail ELSE
    LET heartBtInt == ReadBytes(encryptMethod.rest, 4) IN IF ~heartBtInt.ok THEN Fail ELSE
    LET resetSeqNumFlag == ReadBytes(heartBtInt.rest, 1) IN IF ~resetSeqNumFlag.ok THEN Fail ELSE
    LET messageHandling == ReadBytes(resetSeqNumFlag.rest, 1) IN IF ~messageHandling.ok THEN Fail ELSE
    LET responseMode == ReadBytes(messageHandling.rest, 1) IN IF ~responseMode.ok THEN Fail ELSE
    LET executionReportType == ReadBytes(responseMode.rest, 1) IN IF ~executionReportType.ok THEN Fail ELSE
    LET dropCopyFlag == ReadBytes(executionReportType.rest, 1) IN IF ~dropCopyFlag.ok THEN Fail ELSE
    LET recvWindow == ReadBytes(dropCopyFlag.rest, 4) IN IF ~recvWindow.ok THEN Fail ELSE
    LET senderCompId == DecodeSenderCompId(recvWindow.rest) IN IF ~senderCompId.ok THEN Fail ELSE
    LET targetCompId == DecodeTargetCompId(senderCompId.rest) IN IF ~targetCompId.ok THEN Fail ELSE
    LET rawData == DecodeRawData(targetCompId.rest) IN IF ~rawData.ok THEN Fail ELSE
    LET username == DecodeUsername(rawData.rest) IN IF ~username.ok THEN Fail ELSE
    Ok([ encryptMethod       |-> encryptMethod.value,
         heartBtInt          |-> heartBtInt.value,
         resetSeqNumFlag     |-> resetSeqNumFlag.value,
         messageHandling     |-> messageHandling.value,
         responseMode        |-> responseMode.value,
         executionReportType |-> executionReportType.value,
         dropCopyFlag        |-> dropCopyFlag.value,
         recvWindow          |-> recvWindow.value,
         senderCompId        |-> senderCompId.value,
         targetCompId        |-> targetCompId.value,
         rawData             |-> rawData.value,
         username            |-> username.value ], username.rest)

ZeroLogonMessage ==
    [ encryptMethod       |-> [i \in 1 .. 1 |-> 0],
      heartBtInt          |-> [i \in 1 .. 4 |-> 0],
      resetSeqNumFlag     |-> [i \in 1 .. 1 |-> 0],
      messageHandling     |-> [i \in 1 .. 1 |-> 0],
      responseMode        |-> [i \in 1 .. 1 |-> 0],
      executionReportType |-> [i \in 1 .. 1 |-> 0],
      dropCopyFlag        |-> [i \in 1 .. 1 |-> 0],
      recvWindow          |-> [i \in 1 .. 4 |-> 0],
      senderCompId        |-> ZeroSenderCompId,
      targetCompId        |-> ZeroTargetCompId,
      rawData             |-> ZeroRawData,
      username            |-> ZeroUsername ]

(* Logon Message at zero, then each field in turn at the values it is checked at *)
CheckedLogonMessage ==
    { ZeroLogonMessage }
        \cup { [ZeroLogonMessage EXCEPT !.encryptMethod = one] : one \in Sample(1) }
        \cup { [ZeroLogonMessage EXCEPT !.heartBtInt = one] : one \in Sample(4) }
        \cup { [ZeroLogonMessage EXCEPT !.resetSeqNumFlag = one] : one \in Sample(1) }
        \cup { [ZeroLogonMessage EXCEPT !.messageHandling = one] : one \in Sample(1) }
        \cup { [ZeroLogonMessage EXCEPT !.responseMode = one] : one \in Sample(1) }
        \cup { [ZeroLogonMessage EXCEPT !.executionReportType = one] : one \in Sample(1) }
        \cup { [ZeroLogonMessage EXCEPT !.dropCopyFlag = one] : one \in Sample(1) }
        \cup { [ZeroLogonMessage EXCEPT !.recvWindow = one] : one \in Sample(4) }
        \cup { [ZeroLogonMessage EXCEPT !.senderCompId = one] : one \in CheckedSenderCompId }
        \cup { [ZeroLogonMessage EXCEPT !.targetCompId = one] : one \in CheckedTargetCompId }
        \cup { [ZeroLogonMessage EXCEPT !.rawData = one] : one \in CheckedRawData }
        \cup { [ZeroLogonMessage EXCEPT !.username = one] : one \in CheckedUsername }

(***************************************************************************)
(* Uuid                                                                    *)
(***************************************************************************)

Uuid ==
    [ uuidData : SampleBytes ]

EncodeUuid(message) ==
    EncodeUIntBE(Len(message.uuidData), 1)
        \o message.uuidData

DecodeUuid(bytes) ==
    LET uuidLength == ReadUIntBE(bytes, 1) IN IF ~uuidLength.ok THEN Fail ELSE
    LET uuidData == ReadBytes(uuidLength.rest, uuidLength.value) IN IF ~uuidData.ok THEN Fail ELSE
    Ok([ uuidData |-> uuidData.value ], uuidData.rest)

ZeroUuid ==
    [ uuidData |-> << >> ]

(* Uuid at zero, then each field in turn at the values it is checked at *)
CheckedUuid ==
    { ZeroUuid }
        \cup { [ZeroUuid EXCEPT !.uuidData = one] : one \in SampleBytes }

(***************************************************************************)
(* Logon Ack Message                                                       *)
(***************************************************************************)

LogonAckMessage ==
    [ encryptMethod                : Sample(1),
      heartBtInt                   : Sample(4),
      sbeSchemaIdVersionDeprecated : Sample(1),
      uuid                         : Uuid ]

EncodeLogonAckMessage(message) ==
    message.encryptMethod
        \o message.heartBtInt
        \o message.sbeSchemaIdVersionDeprecated
        \o EncodeUuid(message.uuid)

DecodeLogonAckMessage(bytes) ==
    LET encryptMethod == ReadBytes(bytes, 1) IN IF ~encryptMethod.ok THEN Fail ELSE
    LET heartBtInt == ReadBytes(encryptMethod.rest, 4) IN IF ~heartBtInt.ok THEN Fail ELSE
    LET sbeSchemaIdVersionDeprecated == ReadBytes(heartBtInt.rest, 1) IN IF ~sbeSchemaIdVersionDeprecated.ok THEN Fail ELSE
    LET uuid == DecodeUuid(sbeSchemaIdVersionDeprecated.rest) IN IF ~uuid.ok THEN Fail ELSE
    Ok([ encryptMethod                |-> encryptMethod.value,
         heartBtInt                   |-> heartBtInt.value,
         sbeSchemaIdVersionDeprecated |-> sbeSchemaIdVersionDeprecated.value,
         uuid                         |-> uuid.value ], uuid.rest)

ZeroLogonAckMessage ==
    [ encryptMethod                |-> [i \in 1 .. 1 |-> 0],
      heartBtInt                   |-> [i \in 1 .. 4 |-> 0],
      sbeSchemaIdVersionDeprecated |-> [i \in 1 .. 1 |-> 0],
      uuid                         |-> ZeroUuid ]

(* Logon Ack Message at zero, then each field in turn at the values it is checked at *)
CheckedLogonAckMessage ==
    { ZeroLogonAckMessage }
        \cup { [ZeroLogonAckMessage EXCEPT !.encryptMethod = one] : one \in Sample(1) }
        \cup { [ZeroLogonAckMessage EXCEPT !.heartBtInt = one] : one \in Sample(4) }
        \cup { [ZeroLogonAckMessage EXCEPT !.sbeSchemaIdVersionDeprecated = one] : one \in Sample(1) }
        \cup { [ZeroLogonAckMessage EXCEPT !.uuid = one] : one \in CheckedUuid }

(***************************************************************************)
(* Cl Ord Id                                                               *)
(***************************************************************************)

ClOrdId5 ==
    [ clOrdIdData : SampleBytes ]

EncodeClOrdId5(message) ==
    EncodeUIntBE(Len(message.clOrdIdData), 1)
        \o message.clOrdIdData

DecodeClOrdId5(bytes) ==
    LET clOrdIdLength == ReadUIntBE(bytes, 1) IN IF ~clOrdIdLength.ok THEN Fail ELSE
    LET clOrdIdData == ReadBytes(clOrdIdLength.rest, clOrdIdLength.value) IN IF ~clOrdIdData.ok THEN Fail ELSE
    Ok([ clOrdIdData |-> clOrdIdData.value ], clOrdIdData.rest)

ZeroClOrdId5 ==
    [ clOrdIdData |-> << >> ]

(* Cl Ord Id at zero, then each field in turn at the values it is checked at *)
CheckedClOrdId5 ==
    { ZeroClOrdId5 }
        \cup { [ZeroClOrdId5 EXCEPT !.clOrdIdData = one] : one \in SampleBytes }

(***************************************************************************)
(* Symbol                                                                  *)
(***************************************************************************)

Symbol5 ==
    [ symbolData : SampleBytes ]

EncodeSymbol5(message) ==
    EncodeUIntBE(Len(message.symbolData), 1)
        \o message.symbolData

DecodeSymbol5(bytes) ==
    LET symbolLength == ReadUIntBE(bytes, 1) IN IF ~symbolLength.ok THEN Fail ELSE
    LET symbolData == ReadBytes(symbolLength.rest, symbolLength.value) IN IF ~symbolData.ok THEN Fail ELSE
    Ok([ symbolData |-> symbolData.value ], symbolData.rest)

ZeroSymbol5 ==
    [ symbolData |-> << >> ]

(* Symbol at zero, then each field in turn at the values it is checked at *)
CheckedSymbol5 ==
    { ZeroSymbol5 }
        \cup { [ZeroSymbol5 EXCEPT !.symbolData = one] : one \in SampleBytes }

(***************************************************************************)
(* New Order Single Message                                                *)
(***************************************************************************)

NewOrderSingleMessage ==
    [ priceExponent            : Sample(1),
      qtyExponent              : Sample(1),
      orderQtyOptional         : Sample(8),
      ordType                  : Sample(1),
      execInst                 : Sample(1),
      price                    : Sample(8),
      triggerType              : Sample(1),
      triggerAction            : Sample(1),
      triggerPrice             : Sample(8),
      triggerPriceType         : Sample(1),
      triggerPriceDirection    : Sample(1),
      triggerTrailingDeltaBips : Sample(8),
      pegOffsetValue           : Sample(1),
      pegPriceType             : Sample(1),
      pegMoveType              : Sample(1),
      pegOffsetType            : Sample(1),
      side                     : Sample(1),
      timeInForce              : Sample(1),
      maxFloor                 : Sample(8),
      cashOrderQty             : Sample(8),
      targetStrategy           : Sample(4),
      strategyId               : Sample(8),
      selfTradePreventionMode  : Sample(1),
      sor                      : Sample(1),
      quoteNotionalLimit       : Sample(8),
      clOrdId                  : ClOrdId5,
      symbol                   : Symbol5 ]

EncodeNewOrderSingleMessage(message) ==
    message.priceExponent
        \o message.qtyExponent
        \o message.orderQtyOptional
        \o message.ordType
        \o message.execInst
        \o message.price
        \o message.triggerType
        \o message.triggerAction
        \o message.triggerPrice
        \o message.triggerPriceType
        \o message.triggerPriceDirection
        \o message.triggerTrailingDeltaBips
        \o message.pegOffsetValue
        \o message.pegPriceType
        \o message.pegMoveType
        \o message.pegOffsetType
        \o message.side
        \o message.timeInForce
        \o message.maxFloor
        \o message.cashOrderQty
        \o message.targetStrategy
        \o message.strategyId
        \o message.selfTradePreventionMode
        \o message.sor
        \o message.quoteNotionalLimit
        \o EncodeClOrdId5(message.clOrdId)
        \o EncodeSymbol5(message.symbol)

DecodeNewOrderSingleMessage(bytes) ==
    LET priceExponent == ReadBytes(bytes, 1) IN IF ~priceExponent.ok THEN Fail ELSE
    LET qtyExponent == ReadBytes(priceExponent.rest, 1) IN IF ~qtyExponent.ok THEN Fail ELSE
    LET orderQtyOptional == ReadBytes(qtyExponent.rest, 8) IN IF ~orderQtyOptional.ok THEN Fail ELSE
    LET ordType == ReadBytes(orderQtyOptional.rest, 1) IN IF ~ordType.ok THEN Fail ELSE
    LET execInst == ReadBytes(ordType.rest, 1) IN IF ~execInst.ok THEN Fail ELSE
    LET price == ReadBytes(execInst.rest, 8) IN IF ~price.ok THEN Fail ELSE
    LET triggerType == ReadBytes(price.rest, 1) IN IF ~triggerType.ok THEN Fail ELSE
    LET triggerAction == ReadBytes(triggerType.rest, 1) IN IF ~triggerAction.ok THEN Fail ELSE
    LET triggerPrice == ReadBytes(triggerAction.rest, 8) IN IF ~triggerPrice.ok THEN Fail ELSE
    LET triggerPriceType == ReadBytes(triggerPrice.rest, 1) IN IF ~triggerPriceType.ok THEN Fail ELSE
    LET triggerPriceDirection == ReadBytes(triggerPriceType.rest, 1) IN IF ~triggerPriceDirection.ok THEN Fail ELSE
    LET triggerTrailingDeltaBips == ReadBytes(triggerPriceDirection.rest, 8) IN IF ~triggerTrailingDeltaBips.ok THEN Fail ELSE
    LET pegOffsetValue == ReadBytes(triggerTrailingDeltaBips.rest, 1) IN IF ~pegOffsetValue.ok THEN Fail ELSE
    LET pegPriceType == ReadBytes(pegOffsetValue.rest, 1) IN IF ~pegPriceType.ok THEN Fail ELSE
    LET pegMoveType == ReadBytes(pegPriceType.rest, 1) IN IF ~pegMoveType.ok THEN Fail ELSE
    LET pegOffsetType == ReadBytes(pegMoveType.rest, 1) IN IF ~pegOffsetType.ok THEN Fail ELSE
    LET side == ReadBytes(pegOffsetType.rest, 1) IN IF ~side.ok THEN Fail ELSE
    LET timeInForce == ReadBytes(side.rest, 1) IN IF ~timeInForce.ok THEN Fail ELSE
    LET maxFloor == ReadBytes(timeInForce.rest, 8) IN IF ~maxFloor.ok THEN Fail ELSE
    LET cashOrderQty == ReadBytes(maxFloor.rest, 8) IN IF ~cashOrderQty.ok THEN Fail ELSE
    LET targetStrategy == ReadBytes(cashOrderQty.rest, 4) IN IF ~targetStrategy.ok THEN Fail ELSE
    LET strategyId == ReadBytes(targetStrategy.rest, 8) IN IF ~strategyId.ok THEN Fail ELSE
    LET selfTradePreventionMode == ReadBytes(strategyId.rest, 1) IN IF ~selfTradePreventionMode.ok THEN Fail ELSE
    LET sor == ReadBytes(selfTradePreventionMode.rest, 1) IN IF ~sor.ok THEN Fail ELSE
    LET quoteNotionalLimit == ReadBytes(sor.rest, 8) IN IF ~quoteNotionalLimit.ok THEN Fail ELSE
    LET clOrdId == DecodeClOrdId5(quoteNotionalLimit.rest) IN IF ~clOrdId.ok THEN Fail ELSE
    LET symbol == DecodeSymbol5(clOrdId.rest) IN IF ~symbol.ok THEN Fail ELSE
    Ok([ priceExponent            |-> priceExponent.value,
         qtyExponent              |-> qtyExponent.value,
         orderQtyOptional         |-> orderQtyOptional.value,
         ordType                  |-> ordType.value,
         execInst                 |-> execInst.value,
         price                    |-> price.value,
         triggerType              |-> triggerType.value,
         triggerAction            |-> triggerAction.value,
         triggerPrice             |-> triggerPrice.value,
         triggerPriceType         |-> triggerPriceType.value,
         triggerPriceDirection    |-> triggerPriceDirection.value,
         triggerTrailingDeltaBips |-> triggerTrailingDeltaBips.value,
         pegOffsetValue           |-> pegOffsetValue.value,
         pegPriceType             |-> pegPriceType.value,
         pegMoveType              |-> pegMoveType.value,
         pegOffsetType            |-> pegOffsetType.value,
         side                     |-> side.value,
         timeInForce              |-> timeInForce.value,
         maxFloor                 |-> maxFloor.value,
         cashOrderQty             |-> cashOrderQty.value,
         targetStrategy           |-> targetStrategy.value,
         strategyId               |-> strategyId.value,
         selfTradePreventionMode  |-> selfTradePreventionMode.value,
         sor                      |-> sor.value,
         quoteNotionalLimit       |-> quoteNotionalLimit.value,
         clOrdId                  |-> clOrdId.value,
         symbol                   |-> symbol.value ], symbol.rest)

ZeroNewOrderSingleMessage ==
    [ priceExponent            |-> [i \in 1 .. 1 |-> 0],
      qtyExponent              |-> [i \in 1 .. 1 |-> 0],
      orderQtyOptional         |-> [i \in 1 .. 8 |-> 0],
      ordType                  |-> [i \in 1 .. 1 |-> 0],
      execInst                 |-> [i \in 1 .. 1 |-> 0],
      price                    |-> [i \in 1 .. 8 |-> 0],
      triggerType              |-> [i \in 1 .. 1 |-> 0],
      triggerAction            |-> [i \in 1 .. 1 |-> 0],
      triggerPrice             |-> [i \in 1 .. 8 |-> 0],
      triggerPriceType         |-> [i \in 1 .. 1 |-> 0],
      triggerPriceDirection    |-> [i \in 1 .. 1 |-> 0],
      triggerTrailingDeltaBips |-> [i \in 1 .. 8 |-> 0],
      pegOffsetValue           |-> [i \in 1 .. 1 |-> 0],
      pegPriceType             |-> [i \in 1 .. 1 |-> 0],
      pegMoveType              |-> [i \in 1 .. 1 |-> 0],
      pegOffsetType            |-> [i \in 1 .. 1 |-> 0],
      side                     |-> [i \in 1 .. 1 |-> 0],
      timeInForce              |-> [i \in 1 .. 1 |-> 0],
      maxFloor                 |-> [i \in 1 .. 8 |-> 0],
      cashOrderQty             |-> [i \in 1 .. 8 |-> 0],
      targetStrategy           |-> [i \in 1 .. 4 |-> 0],
      strategyId               |-> [i \in 1 .. 8 |-> 0],
      selfTradePreventionMode  |-> [i \in 1 .. 1 |-> 0],
      sor                      |-> [i \in 1 .. 1 |-> 0],
      quoteNotionalLimit       |-> [i \in 1 .. 8 |-> 0],
      clOrdId                  |-> ZeroClOrdId5,
      symbol                   |-> ZeroSymbol5 ]

(* New Order Single Message at zero, then each field in turn at the values it is checked at *)
CheckedNewOrderSingleMessage ==
    { ZeroNewOrderSingleMessage }
        \cup { [ZeroNewOrderSingleMessage EXCEPT !.priceExponent = one] : one \in Sample(1) }
        \cup { [ZeroNewOrderSingleMessage EXCEPT !.qtyExponent = one] : one \in Sample(1) }
        \cup { [ZeroNewOrderSingleMessage EXCEPT !.orderQtyOptional = one] : one \in Sample(8) }
        \cup { [ZeroNewOrderSingleMessage EXCEPT !.ordType = one] : one \in Sample(1) }
        \cup { [ZeroNewOrderSingleMessage EXCEPT !.execInst = one] : one \in Sample(1) }
        \cup { [ZeroNewOrderSingleMessage EXCEPT !.price = one] : one \in Sample(8) }
        \cup { [ZeroNewOrderSingleMessage EXCEPT !.triggerType = one] : one \in Sample(1) }
        \cup { [ZeroNewOrderSingleMessage EXCEPT !.triggerAction = one] : one \in Sample(1) }
        \cup { [ZeroNewOrderSingleMessage EXCEPT !.triggerPrice = one] : one \in Sample(8) }
        \cup { [ZeroNewOrderSingleMessage EXCEPT !.triggerPriceType = one] : one \in Sample(1) }
        \cup { [ZeroNewOrderSingleMessage EXCEPT !.triggerPriceDirection = one] : one \in Sample(1) }
        \cup { [ZeroNewOrderSingleMessage EXCEPT !.triggerTrailingDeltaBips = one] : one \in Sample(8) }
        \cup { [ZeroNewOrderSingleMessage EXCEPT !.pegOffsetValue = one] : one \in Sample(1) }
        \cup { [ZeroNewOrderSingleMessage EXCEPT !.pegPriceType = one] : one \in Sample(1) }
        \cup { [ZeroNewOrderSingleMessage EXCEPT !.pegMoveType = one] : one \in Sample(1) }
        \cup { [ZeroNewOrderSingleMessage EXCEPT !.pegOffsetType = one] : one \in Sample(1) }
        \cup { [ZeroNewOrderSingleMessage EXCEPT !.side = one] : one \in Sample(1) }
        \cup { [ZeroNewOrderSingleMessage EXCEPT !.timeInForce = one] : one \in Sample(1) }
        \cup { [ZeroNewOrderSingleMessage EXCEPT !.maxFloor = one] : one \in Sample(8) }
        \cup { [ZeroNewOrderSingleMessage EXCEPT !.cashOrderQty = one] : one \in Sample(8) }
        \cup { [ZeroNewOrderSingleMessage EXCEPT !.targetStrategy = one] : one \in Sample(4) }
        \cup { [ZeroNewOrderSingleMessage EXCEPT !.strategyId = one] : one \in Sample(8) }
        \cup { [ZeroNewOrderSingleMessage EXCEPT !.selfTradePreventionMode = one] : one \in Sample(1) }
        \cup { [ZeroNewOrderSingleMessage EXCEPT !.sor = one] : one \in Sample(1) }
        \cup { [ZeroNewOrderSingleMessage EXCEPT !.quoteNotionalLimit = one] : one \in Sample(8) }
        \cup { [ZeroNewOrderSingleMessage EXCEPT !.clOrdId = one] : one \in CheckedClOrdId5 }
        \cup { [ZeroNewOrderSingleMessage EXCEPT !.symbol = one] : one \in CheckedSymbol5 }

(***************************************************************************)
(* New Order List Message List Triggering Instructions Group: 3 bytes      *)
(***************************************************************************)

NewOrderListMessageListTriggeringInstructionsGroup ==
    [ listTriggerType         : Sample(1),
      listTriggerTriggerIndex : Sample(1),
      listTriggerAction       : Sample(1) ]

EncodeNewOrderListMessageListTriggeringInstructionsGroup(message) ==
    message.listTriggerType
        \o message.listTriggerTriggerIndex
        \o message.listTriggerAction

DecodeNewOrderListMessageListTriggeringInstructionsGroup(bytes) ==
    LET listTriggerType == ReadBytes(bytes, 1) IN IF ~listTriggerType.ok THEN Fail ELSE
    LET listTriggerTriggerIndex == ReadBytes(listTriggerType.rest, 1) IN IF ~listTriggerTriggerIndex.ok THEN Fail ELSE
    LET listTriggerAction == ReadBytes(listTriggerTriggerIndex.rest, 1) IN IF ~listTriggerAction.ok THEN Fail ELSE
    Ok([ listTriggerType         |-> listTriggerType.value,
         listTriggerTriggerIndex |-> listTriggerTriggerIndex.value,
         listTriggerAction       |-> listTriggerAction.value ], listTriggerAction.rest)

ZeroNewOrderListMessageListTriggeringInstructionsGroup ==
    [ listTriggerType         |-> [i \in 1 .. 1 |-> 0],
      listTriggerTriggerIndex |-> [i \in 1 .. 1 |-> 0],
      listTriggerAction       |-> [i \in 1 .. 1 |-> 0] ]

(* New Order List Message List Triggering Instructions Group at zero, then each field in turn at the values it is checked at *)
CheckedNewOrderListMessageListTriggeringInstructionsGroup ==
    { ZeroNewOrderListMessageListTriggeringInstructionsGroup }
        \cup { [ZeroNewOrderListMessageListTriggeringInstructionsGroup EXCEPT !.listTriggerType = one] : one \in Sample(1) }
        \cup { [ZeroNewOrderListMessageListTriggeringInstructionsGroup EXCEPT !.listTriggerTriggerIndex = one] : one \in Sample(1) }
        \cup { [ZeroNewOrderListMessageListTriggeringInstructionsGroup EXCEPT !.listTriggerAction = one] : one \in Sample(1) }

(* A run of New Order List Message List Triggering Instructions Group, written one after another *)
RECURSIVE EncodeNewOrderListMessageListTriggeringInstructionsGroupList(_)
EncodeNewOrderListMessageListTriggeringInstructionsGroupList(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeNewOrderListMessageListTriggeringInstructionsGroup(Head(messages)) \o EncodeNewOrderListMessageListTriggeringInstructionsGroupList(Tail(messages))

(* As many New Order List Message List Triggering Instructions Group as the field that counts them says *)
RECURSIVE ReadNewOrderListMessageListTriggeringInstructionsGroupList(_, _)
ReadNewOrderListMessageListTriggeringInstructionsGroupList(bytes, count) ==
    IF count = 0
    THEN Ok(<< >>, bytes)
    ELSE LET one == DecodeNewOrderListMessageListTriggeringInstructionsGroup(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadNewOrderListMessageListTriggeringInstructionsGroupList(one.rest, count - 1)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One New Order List Message List Triggering Instructions Group of each kind, for the lists that carry them *)
OneNewOrderListMessageListTriggeringInstructionsGroup == { ZeroNewOrderListMessageListTriggeringInstructionsGroup }

(***************************************************************************)
(* New Order List Message List Triggering Instructions Groups              *)
(***************************************************************************)

NewOrderListMessageListTriggeringInstructionsGroups ==
    [ blockLengthUint8                                   : Sample(1),
      newOrderListMessageListTriggeringInstructionsGroup : SampleLists(OneNewOrderListMessageListTriggeringInstructionsGroup) ]

EncodeNewOrderListMessageListTriggeringInstructionsGroups(message) ==
    message.blockLengthUint8
        \o EncodeUIntBE(Len(message.newOrderListMessageListTriggeringInstructionsGroup), 1)
        \o EncodeNewOrderListMessageListTriggeringInstructionsGroupList(message.newOrderListMessageListTriggeringInstructionsGroup)

DecodeNewOrderListMessageListTriggeringInstructionsGroups(bytes) ==
    LET blockLengthUint8 == ReadBytes(bytes, 1) IN IF ~blockLengthUint8.ok THEN Fail ELSE
    LET numInGroupUint8 == ReadUIntBE(blockLengthUint8.rest, 1) IN IF ~numInGroupUint8.ok THEN Fail ELSE
    LET newOrderListMessageListTriggeringInstructionsGroup == ReadNewOrderListMessageListTriggeringInstructionsGroupList(numInGroupUint8.rest, numInGroupUint8.value) IN IF ~newOrderListMessageListTriggeringInstructionsGroup.ok THEN Fail ELSE
    Ok([ blockLengthUint8                                   |-> blockLengthUint8.value,
         newOrderListMessageListTriggeringInstructionsGroup |-> newOrderListMessageListTriggeringInstructionsGroup.value ], newOrderListMessageListTriggeringInstructionsGroup.rest)

ZeroNewOrderListMessageListTriggeringInstructionsGroups ==
    [ blockLengthUint8                                   |-> [i \in 1 .. 1 |-> 0],
      newOrderListMessageListTriggeringInstructionsGroup |-> << >> ]

(* New Order List Message List Triggering Instructions Groups at zero, then each field in turn at the values it is checked at *)
CheckedNewOrderListMessageListTriggeringInstructionsGroups ==
    { ZeroNewOrderListMessageListTriggeringInstructionsGroups }
        \cup { [ZeroNewOrderListMessageListTriggeringInstructionsGroups EXCEPT !.blockLengthUint8 = one] : one \in Sample(1) }
        \cup { [ZeroNewOrderListMessageListTriggeringInstructionsGroups EXCEPT !.newOrderListMessageListTriggeringInstructionsGroup = one] : one \in SampleLists(OneNewOrderListMessageListTriggeringInstructionsGroup) }

(***************************************************************************)
(* Cl Ord Id                                                               *)
(***************************************************************************)

ClOrdId6 ==
    [ clOrdIdData : SampleBytes ]

EncodeClOrdId6(message) ==
    EncodeUIntBE(Len(message.clOrdIdData), 1)
        \o message.clOrdIdData

DecodeClOrdId6(bytes) ==
    LET clOrdIdLength == ReadUIntBE(bytes, 1) IN IF ~clOrdIdLength.ok THEN Fail ELSE
    LET clOrdIdData == ReadBytes(clOrdIdLength.rest, clOrdIdLength.value) IN IF ~clOrdIdData.ok THEN Fail ELSE
    Ok([ clOrdIdData |-> clOrdIdData.value ], clOrdIdData.rest)

ZeroClOrdId6 ==
    [ clOrdIdData |-> << >> ]

(* Cl Ord Id at zero, then each field in turn at the values it is checked at *)
CheckedClOrdId6 ==
    { ZeroClOrdId6 }
        \cup { [ZeroClOrdId6 EXCEPT !.clOrdIdData = one] : one \in SampleBytes }

(***************************************************************************)
(* Symbol                                                                  *)
(***************************************************************************)

Symbol6 ==
    [ symbolData : SampleBytes ]

EncodeSymbol6(message) ==
    EncodeUIntBE(Len(message.symbolData), 1)
        \o message.symbolData

DecodeSymbol6(bytes) ==
    LET symbolLength == ReadUIntBE(bytes, 1) IN IF ~symbolLength.ok THEN Fail ELSE
    LET symbolData == ReadBytes(symbolLength.rest, symbolLength.value) IN IF ~symbolData.ok THEN Fail ELSE
    Ok([ symbolData |-> symbolData.value ], symbolData.rest)

ZeroSymbol6 ==
    [ symbolData |-> << >> ]

(* Symbol at zero, then each field in turn at the values it is checked at *)
CheckedSymbol6 ==
    { ZeroSymbol6 }
        \cup { [ZeroSymbol6 EXCEPT !.symbolData = one] : one \in SampleBytes }

(***************************************************************************)
(* New Order List Message Orders Group                                     *)
(***************************************************************************)

NewOrderListMessageOrdersGroup ==
    [ priceExponent                                       : Sample(1),
      qtyExponent                                         : Sample(1),
      orderQtyOptional                                    : Sample(8),
      ordType                                             : Sample(1),
      execInst                                            : Sample(1),
      price                                               : Sample(8),
      triggerType                                         : Sample(1),
      triggerAction                                       : Sample(1),
      triggerPrice                                        : Sample(8),
      triggerPriceType                                    : Sample(1),
      triggerPriceDirection                               : Sample(1),
      triggerTrailingDeltaBips                            : Sample(8),
      pegOffsetValue                                      : Sample(1),
      pegPriceType                                        : Sample(1),
      pegMoveType                                         : Sample(1),
      pegOffsetType                                       : Sample(1),
      side                                                : Sample(1),
      timeInForce                                         : Sample(1),
      maxFloor                                            : Sample(8),
      cashOrderQty                                        : Sample(8),
      targetStrategy                                      : Sample(4),
      strategyId                                          : Sample(8),
      selfTradePreventionMode                             : Sample(1),
      quoteNotionalLimit                                  : Sample(8),
      newOrderListMessageListTriggeringInstructionsGroups : NewOrderListMessageListTriggeringInstructionsGroups,
      clOrdId                                             : ClOrdId6,
      symbol                                              : Symbol6 ]

EncodeNewOrderListMessageOrdersGroup(message) ==
    message.priceExponent
        \o message.qtyExponent
        \o message.orderQtyOptional
        \o message.ordType
        \o message.execInst
        \o message.price
        \o message.triggerType
        \o message.triggerAction
        \o message.triggerPrice
        \o message.triggerPriceType
        \o message.triggerPriceDirection
        \o message.triggerTrailingDeltaBips
        \o message.pegOffsetValue
        \o message.pegPriceType
        \o message.pegMoveType
        \o message.pegOffsetType
        \o message.side
        \o message.timeInForce
        \o message.maxFloor
        \o message.cashOrderQty
        \o message.targetStrategy
        \o message.strategyId
        \o message.selfTradePreventionMode
        \o message.quoteNotionalLimit
        \o EncodeNewOrderListMessageListTriggeringInstructionsGroups(message.newOrderListMessageListTriggeringInstructionsGroups)
        \o EncodeClOrdId6(message.clOrdId)
        \o EncodeSymbol6(message.symbol)

DecodeNewOrderListMessageOrdersGroup(bytes) ==
    LET priceExponent == ReadBytes(bytes, 1) IN IF ~priceExponent.ok THEN Fail ELSE
    LET qtyExponent == ReadBytes(priceExponent.rest, 1) IN IF ~qtyExponent.ok THEN Fail ELSE
    LET orderQtyOptional == ReadBytes(qtyExponent.rest, 8) IN IF ~orderQtyOptional.ok THEN Fail ELSE
    LET ordType == ReadBytes(orderQtyOptional.rest, 1) IN IF ~ordType.ok THEN Fail ELSE
    LET execInst == ReadBytes(ordType.rest, 1) IN IF ~execInst.ok THEN Fail ELSE
    LET price == ReadBytes(execInst.rest, 8) IN IF ~price.ok THEN Fail ELSE
    LET triggerType == ReadBytes(price.rest, 1) IN IF ~triggerType.ok THEN Fail ELSE
    LET triggerAction == ReadBytes(triggerType.rest, 1) IN IF ~triggerAction.ok THEN Fail ELSE
    LET triggerPrice == ReadBytes(triggerAction.rest, 8) IN IF ~triggerPrice.ok THEN Fail ELSE
    LET triggerPriceType == ReadBytes(triggerPrice.rest, 1) IN IF ~triggerPriceType.ok THEN Fail ELSE
    LET triggerPriceDirection == ReadBytes(triggerPriceType.rest, 1) IN IF ~triggerPriceDirection.ok THEN Fail ELSE
    LET triggerTrailingDeltaBips == ReadBytes(triggerPriceDirection.rest, 8) IN IF ~triggerTrailingDeltaBips.ok THEN Fail ELSE
    LET pegOffsetValue == ReadBytes(triggerTrailingDeltaBips.rest, 1) IN IF ~pegOffsetValue.ok THEN Fail ELSE
    LET pegPriceType == ReadBytes(pegOffsetValue.rest, 1) IN IF ~pegPriceType.ok THEN Fail ELSE
    LET pegMoveType == ReadBytes(pegPriceType.rest, 1) IN IF ~pegMoveType.ok THEN Fail ELSE
    LET pegOffsetType == ReadBytes(pegMoveType.rest, 1) IN IF ~pegOffsetType.ok THEN Fail ELSE
    LET side == ReadBytes(pegOffsetType.rest, 1) IN IF ~side.ok THEN Fail ELSE
    LET timeInForce == ReadBytes(side.rest, 1) IN IF ~timeInForce.ok THEN Fail ELSE
    LET maxFloor == ReadBytes(timeInForce.rest, 8) IN IF ~maxFloor.ok THEN Fail ELSE
    LET cashOrderQty == ReadBytes(maxFloor.rest, 8) IN IF ~cashOrderQty.ok THEN Fail ELSE
    LET targetStrategy == ReadBytes(cashOrderQty.rest, 4) IN IF ~targetStrategy.ok THEN Fail ELSE
    LET strategyId == ReadBytes(targetStrategy.rest, 8) IN IF ~strategyId.ok THEN Fail ELSE
    LET selfTradePreventionMode == ReadBytes(strategyId.rest, 1) IN IF ~selfTradePreventionMode.ok THEN Fail ELSE
    LET quoteNotionalLimit == ReadBytes(selfTradePreventionMode.rest, 8) IN IF ~quoteNotionalLimit.ok THEN Fail ELSE
    LET newOrderListMessageListTriggeringInstructionsGroups == DecodeNewOrderListMessageListTriggeringInstructionsGroups(quoteNotionalLimit.rest) IN IF ~newOrderListMessageListTriggeringInstructionsGroups.ok THEN Fail ELSE
    LET clOrdId == DecodeClOrdId6(newOrderListMessageListTriggeringInstructionsGroups.rest) IN IF ~clOrdId.ok THEN Fail ELSE
    LET symbol == DecodeSymbol6(clOrdId.rest) IN IF ~symbol.ok THEN Fail ELSE
    Ok([ priceExponent                                       |-> priceExponent.value,
         qtyExponent                                         |-> qtyExponent.value,
         orderQtyOptional                                    |-> orderQtyOptional.value,
         ordType                                             |-> ordType.value,
         execInst                                            |-> execInst.value,
         price                                               |-> price.value,
         triggerType                                         |-> triggerType.value,
         triggerAction                                       |-> triggerAction.value,
         triggerPrice                                        |-> triggerPrice.value,
         triggerPriceType                                    |-> triggerPriceType.value,
         triggerPriceDirection                               |-> triggerPriceDirection.value,
         triggerTrailingDeltaBips                            |-> triggerTrailingDeltaBips.value,
         pegOffsetValue                                      |-> pegOffsetValue.value,
         pegPriceType                                        |-> pegPriceType.value,
         pegMoveType                                         |-> pegMoveType.value,
         pegOffsetType                                       |-> pegOffsetType.value,
         side                                                |-> side.value,
         timeInForce                                         |-> timeInForce.value,
         maxFloor                                            |-> maxFloor.value,
         cashOrderQty                                        |-> cashOrderQty.value,
         targetStrategy                                      |-> targetStrategy.value,
         strategyId                                          |-> strategyId.value,
         selfTradePreventionMode                             |-> selfTradePreventionMode.value,
         quoteNotionalLimit                                  |-> quoteNotionalLimit.value,
         newOrderListMessageListTriggeringInstructionsGroups |-> newOrderListMessageListTriggeringInstructionsGroups.value,
         clOrdId                                             |-> clOrdId.value,
         symbol                                              |-> symbol.value ], symbol.rest)

ZeroNewOrderListMessageOrdersGroup ==
    [ priceExponent                                       |-> [i \in 1 .. 1 |-> 0],
      qtyExponent                                         |-> [i \in 1 .. 1 |-> 0],
      orderQtyOptional                                    |-> [i \in 1 .. 8 |-> 0],
      ordType                                             |-> [i \in 1 .. 1 |-> 0],
      execInst                                            |-> [i \in 1 .. 1 |-> 0],
      price                                               |-> [i \in 1 .. 8 |-> 0],
      triggerType                                         |-> [i \in 1 .. 1 |-> 0],
      triggerAction                                       |-> [i \in 1 .. 1 |-> 0],
      triggerPrice                                        |-> [i \in 1 .. 8 |-> 0],
      triggerPriceType                                    |-> [i \in 1 .. 1 |-> 0],
      triggerPriceDirection                               |-> [i \in 1 .. 1 |-> 0],
      triggerTrailingDeltaBips                            |-> [i \in 1 .. 8 |-> 0],
      pegOffsetValue                                      |-> [i \in 1 .. 1 |-> 0],
      pegPriceType                                        |-> [i \in 1 .. 1 |-> 0],
      pegMoveType                                         |-> [i \in 1 .. 1 |-> 0],
      pegOffsetType                                       |-> [i \in 1 .. 1 |-> 0],
      side                                                |-> [i \in 1 .. 1 |-> 0],
      timeInForce                                         |-> [i \in 1 .. 1 |-> 0],
      maxFloor                                            |-> [i \in 1 .. 8 |-> 0],
      cashOrderQty                                        |-> [i \in 1 .. 8 |-> 0],
      targetStrategy                                      |-> [i \in 1 .. 4 |-> 0],
      strategyId                                          |-> [i \in 1 .. 8 |-> 0],
      selfTradePreventionMode                             |-> [i \in 1 .. 1 |-> 0],
      quoteNotionalLimit                                  |-> [i \in 1 .. 8 |-> 0],
      newOrderListMessageListTriggeringInstructionsGroups |-> ZeroNewOrderListMessageListTriggeringInstructionsGroups,
      clOrdId                                             |-> ZeroClOrdId6,
      symbol                                              |-> ZeroSymbol6 ]

(* New Order List Message Orders Group at zero, then each field in turn at the values it is checked at *)
CheckedNewOrderListMessageOrdersGroup ==
    { ZeroNewOrderListMessageOrdersGroup }
        \cup { [ZeroNewOrderListMessageOrdersGroup EXCEPT !.priceExponent = one] : one \in Sample(1) }
        \cup { [ZeroNewOrderListMessageOrdersGroup EXCEPT !.qtyExponent = one] : one \in Sample(1) }
        \cup { [ZeroNewOrderListMessageOrdersGroup EXCEPT !.orderQtyOptional = one] : one \in Sample(8) }
        \cup { [ZeroNewOrderListMessageOrdersGroup EXCEPT !.ordType = one] : one \in Sample(1) }
        \cup { [ZeroNewOrderListMessageOrdersGroup EXCEPT !.execInst = one] : one \in Sample(1) }
        \cup { [ZeroNewOrderListMessageOrdersGroup EXCEPT !.price = one] : one \in Sample(8) }
        \cup { [ZeroNewOrderListMessageOrdersGroup EXCEPT !.triggerType = one] : one \in Sample(1) }
        \cup { [ZeroNewOrderListMessageOrdersGroup EXCEPT !.triggerAction = one] : one \in Sample(1) }
        \cup { [ZeroNewOrderListMessageOrdersGroup EXCEPT !.triggerPrice = one] : one \in Sample(8) }
        \cup { [ZeroNewOrderListMessageOrdersGroup EXCEPT !.triggerPriceType = one] : one \in Sample(1) }
        \cup { [ZeroNewOrderListMessageOrdersGroup EXCEPT !.triggerPriceDirection = one] : one \in Sample(1) }
        \cup { [ZeroNewOrderListMessageOrdersGroup EXCEPT !.triggerTrailingDeltaBips = one] : one \in Sample(8) }
        \cup { [ZeroNewOrderListMessageOrdersGroup EXCEPT !.pegOffsetValue = one] : one \in Sample(1) }
        \cup { [ZeroNewOrderListMessageOrdersGroup EXCEPT !.pegPriceType = one] : one \in Sample(1) }
        \cup { [ZeroNewOrderListMessageOrdersGroup EXCEPT !.pegMoveType = one] : one \in Sample(1) }
        \cup { [ZeroNewOrderListMessageOrdersGroup EXCEPT !.pegOffsetType = one] : one \in Sample(1) }
        \cup { [ZeroNewOrderListMessageOrdersGroup EXCEPT !.side = one] : one \in Sample(1) }
        \cup { [ZeroNewOrderListMessageOrdersGroup EXCEPT !.timeInForce = one] : one \in Sample(1) }
        \cup { [ZeroNewOrderListMessageOrdersGroup EXCEPT !.maxFloor = one] : one \in Sample(8) }
        \cup { [ZeroNewOrderListMessageOrdersGroup EXCEPT !.cashOrderQty = one] : one \in Sample(8) }
        \cup { [ZeroNewOrderListMessageOrdersGroup EXCEPT !.targetStrategy = one] : one \in Sample(4) }
        \cup { [ZeroNewOrderListMessageOrdersGroup EXCEPT !.strategyId = one] : one \in Sample(8) }
        \cup { [ZeroNewOrderListMessageOrdersGroup EXCEPT !.selfTradePreventionMode = one] : one \in Sample(1) }
        \cup { [ZeroNewOrderListMessageOrdersGroup EXCEPT !.quoteNotionalLimit = one] : one \in Sample(8) }
        \cup { [ZeroNewOrderListMessageOrdersGroup EXCEPT !.newOrderListMessageListTriggeringInstructionsGroups = one] : one \in CheckedNewOrderListMessageListTriggeringInstructionsGroups }
        \cup { [ZeroNewOrderListMessageOrdersGroup EXCEPT !.clOrdId = one] : one \in CheckedClOrdId6 }
        \cup { [ZeroNewOrderListMessageOrdersGroup EXCEPT !.symbol = one] : one \in CheckedSymbol6 }

(* A run of New Order List Message Orders Group, written one after another *)
RECURSIVE EncodeNewOrderListMessageOrdersGroupList(_)
EncodeNewOrderListMessageOrdersGroupList(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeNewOrderListMessageOrdersGroup(Head(messages)) \o EncodeNewOrderListMessageOrdersGroupList(Tail(messages))

(* As many New Order List Message Orders Group as the field that counts them says *)
RECURSIVE ReadNewOrderListMessageOrdersGroupList(_, _)
ReadNewOrderListMessageOrdersGroupList(bytes, count) ==
    IF count = 0
    THEN Ok(<< >>, bytes)
    ELSE LET one == DecodeNewOrderListMessageOrdersGroup(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadNewOrderListMessageOrdersGroupList(one.rest, count - 1)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One New Order List Message Orders Group of each kind, for the lists that carry them *)
OneNewOrderListMessageOrdersGroup == { ZeroNewOrderListMessageOrdersGroup }

(***************************************************************************)
(* New Order List Message Orders Groups                                    *)
(***************************************************************************)

NewOrderListMessageOrdersGroups ==
    [ blockLengthUint16              : Sample(2),
      newOrderListMessageOrdersGroup : SampleLists(OneNewOrderListMessageOrdersGroup) ]

EncodeNewOrderListMessageOrdersGroups(message) ==
    message.blockLengthUint16
        \o EncodeUIntBE(Len(message.newOrderListMessageOrdersGroup), 1)
        \o EncodeNewOrderListMessageOrdersGroupList(message.newOrderListMessageOrdersGroup)

DecodeNewOrderListMessageOrdersGroups(bytes) ==
    LET blockLengthUint16 == ReadBytes(bytes, 2) IN IF ~blockLengthUint16.ok THEN Fail ELSE
    LET numInGroupUint8 == ReadUIntBE(blockLengthUint16.rest, 1) IN IF ~numInGroupUint8.ok THEN Fail ELSE
    LET newOrderListMessageOrdersGroup == ReadNewOrderListMessageOrdersGroupList(numInGroupUint8.rest, numInGroupUint8.value) IN IF ~newOrderListMessageOrdersGroup.ok THEN Fail ELSE
    Ok([ blockLengthUint16              |-> blockLengthUint16.value,
         newOrderListMessageOrdersGroup |-> newOrderListMessageOrdersGroup.value ], newOrderListMessageOrdersGroup.rest)

ZeroNewOrderListMessageOrdersGroups ==
    [ blockLengthUint16              |-> [i \in 1 .. 2 |-> 0],
      newOrderListMessageOrdersGroup |-> << >> ]

(* New Order List Message Orders Groups at zero, then each field in turn at the values it is checked at *)
CheckedNewOrderListMessageOrdersGroups ==
    { ZeroNewOrderListMessageOrdersGroups }
        \cup { [ZeroNewOrderListMessageOrdersGroups EXCEPT !.blockLengthUint16 = one] : one \in Sample(2) }
        \cup { [ZeroNewOrderListMessageOrdersGroups EXCEPT !.newOrderListMessageOrdersGroup = one] : one \in SampleLists(OneNewOrderListMessageOrdersGroup) }

(***************************************************************************)
(* Cl List Id                                                              *)
(***************************************************************************)

ClListId ==
    [ clListIdData : SampleBytes ]

EncodeClListId(message) ==
    EncodeUIntBE(Len(message.clListIdData), 1)
        \o message.clListIdData

DecodeClListId(bytes) ==
    LET clListIdLength == ReadUIntBE(bytes, 1) IN IF ~clListIdLength.ok THEN Fail ELSE
    LET clListIdData == ReadBytes(clListIdLength.rest, clListIdLength.value) IN IF ~clListIdData.ok THEN Fail ELSE
    Ok([ clListIdData |-> clListIdData.value ], clListIdData.rest)

ZeroClListId ==
    [ clListIdData |-> << >> ]

(* Cl List Id at zero, then each field in turn at the values it is checked at *)
CheckedClListId ==
    { ZeroClListId }
        \cup { [ZeroClListId EXCEPT !.clListIdData = one] : one \in SampleBytes }

(***************************************************************************)
(* New Order List Message                                                  *)
(***************************************************************************)

NewOrderListMessage ==
    [ contingencyType                 : Sample(1),
      opo                             : Sample(1),
      newOrderListMessageOrdersGroups : NewOrderListMessageOrdersGroups,
      clListId                        : ClListId ]

EncodeNewOrderListMessage(message) ==
    message.contingencyType
        \o message.opo
        \o EncodeNewOrderListMessageOrdersGroups(message.newOrderListMessageOrdersGroups)
        \o EncodeClListId(message.clListId)

DecodeNewOrderListMessage(bytes) ==
    LET contingencyType == ReadBytes(bytes, 1) IN IF ~contingencyType.ok THEN Fail ELSE
    LET opo == ReadBytes(contingencyType.rest, 1) IN IF ~opo.ok THEN Fail ELSE
    LET newOrderListMessageOrdersGroups == DecodeNewOrderListMessageOrdersGroups(opo.rest) IN IF ~newOrderListMessageOrdersGroups.ok THEN Fail ELSE
    LET clListId == DecodeClListId(newOrderListMessageOrdersGroups.rest) IN IF ~clListId.ok THEN Fail ELSE
    Ok([ contingencyType                 |-> contingencyType.value,
         opo                             |-> opo.value,
         newOrderListMessageOrdersGroups |-> newOrderListMessageOrdersGroups.value,
         clListId                        |-> clListId.value ], clListId.rest)

ZeroNewOrderListMessage ==
    [ contingencyType                 |-> [i \in 1 .. 1 |-> 0],
      opo                             |-> [i \in 1 .. 1 |-> 0],
      newOrderListMessageOrdersGroups |-> ZeroNewOrderListMessageOrdersGroups,
      clListId                        |-> ZeroClListId ]

(* New Order List Message at zero, then each field in turn at the values it is checked at *)
CheckedNewOrderListMessage ==
    { ZeroNewOrderListMessage }
        \cup { [ZeroNewOrderListMessage EXCEPT !.contingencyType = one] : one \in Sample(1) }
        \cup { [ZeroNewOrderListMessage EXCEPT !.opo = one] : one \in Sample(1) }
        \cup { [ZeroNewOrderListMessage EXCEPT !.newOrderListMessageOrdersGroups = one] : one \in CheckedNewOrderListMessageOrdersGroups }
        \cup { [ZeroNewOrderListMessage EXCEPT !.clListId = one] : one \in CheckedClListId }

(***************************************************************************)
(* Cl Ord Id                                                               *)
(***************************************************************************)

ClOrdId7 ==
    [ clOrdIdData : SampleBytes ]

EncodeClOrdId7(message) ==
    EncodeUIntBE(Len(message.clOrdIdData), 1)
        \o message.clOrdIdData

DecodeClOrdId7(bytes) ==
    LET clOrdIdLength == ReadUIntBE(bytes, 1) IN IF ~clOrdIdLength.ok THEN Fail ELSE
    LET clOrdIdData == ReadBytes(clOrdIdLength.rest, clOrdIdLength.value) IN IF ~clOrdIdData.ok THEN Fail ELSE
    Ok([ clOrdIdData |-> clOrdIdData.value ], clOrdIdData.rest)

ZeroClOrdId7 ==
    [ clOrdIdData |-> << >> ]

(* Cl Ord Id at zero, then each field in turn at the values it is checked at *)
CheckedClOrdId7 ==
    { ZeroClOrdId7 }
        \cup { [ZeroClOrdId7 EXCEPT !.clOrdIdData = one] : one \in SampleBytes }

(***************************************************************************)
(* Orig Cl Ord Id                                                          *)
(***************************************************************************)

OrigClOrdId4 ==
    [ origClOrdIdData : SampleBytes ]

EncodeOrigClOrdId4(message) ==
    EncodeUIntBE(Len(message.origClOrdIdData), 1)
        \o message.origClOrdIdData

DecodeOrigClOrdId4(bytes) ==
    LET origClOrdIdLength == ReadUIntBE(bytes, 1) IN IF ~origClOrdIdLength.ok THEN Fail ELSE
    LET origClOrdIdData == ReadBytes(origClOrdIdLength.rest, origClOrdIdLength.value) IN IF ~origClOrdIdData.ok THEN Fail ELSE
    Ok([ origClOrdIdData |-> origClOrdIdData.value ], origClOrdIdData.rest)

ZeroOrigClOrdId4 ==
    [ origClOrdIdData |-> << >> ]

(* Orig Cl Ord Id at zero, then each field in turn at the values it is checked at *)
CheckedOrigClOrdId4 ==
    { ZeroOrigClOrdId4 }
        \cup { [ZeroOrigClOrdId4 EXCEPT !.origClOrdIdData = one] : one \in SampleBytes }

(***************************************************************************)
(* Orig Cl List Id                                                         *)
(***************************************************************************)

OrigClListId2 ==
    [ origClListIdData : SampleBytes ]

EncodeOrigClListId2(message) ==
    EncodeUIntBE(Len(message.origClListIdData), 1)
        \o message.origClListIdData

DecodeOrigClListId2(bytes) ==
    LET origClListIdLength == ReadUIntBE(bytes, 1) IN IF ~origClListIdLength.ok THEN Fail ELSE
    LET origClListIdData == ReadBytes(origClListIdLength.rest, origClListIdLength.value) IN IF ~origClListIdData.ok THEN Fail ELSE
    Ok([ origClListIdData |-> origClListIdData.value ], origClListIdData.rest)

ZeroOrigClListId2 ==
    [ origClListIdData |-> << >> ]

(* Orig Cl List Id at zero, then each field in turn at the values it is checked at *)
CheckedOrigClListId2 ==
    { ZeroOrigClListId2 }
        \cup { [ZeroOrigClListId2 EXCEPT !.origClListIdData = one] : one \in SampleBytes }

(***************************************************************************)
(* Symbol                                                                  *)
(***************************************************************************)

Symbol7 ==
    [ symbolData : SampleBytes ]

EncodeSymbol7(message) ==
    EncodeUIntBE(Len(message.symbolData), 1)
        \o message.symbolData

DecodeSymbol7(bytes) ==
    LET symbolLength == ReadUIntBE(bytes, 1) IN IF ~symbolLength.ok THEN Fail ELSE
    LET symbolData == ReadBytes(symbolLength.rest, symbolLength.value) IN IF ~symbolData.ok THEN Fail ELSE
    Ok([ symbolData |-> symbolData.value ], symbolData.rest)

ZeroSymbol7 ==
    [ symbolData |-> << >> ]

(* Symbol at zero, then each field in turn at the values it is checked at *)
CheckedSymbol7 ==
    { ZeroSymbol7 }
        \cup { [ZeroSymbol7 EXCEPT !.symbolData = one] : one \in SampleBytes }

(***************************************************************************)
(* Order Cancel Request Message                                            *)
(***************************************************************************)

OrderCancelRequestMessage ==
    [ orderId            : Sample(8),
      listId             : Sample(8),
      cancelRestrictions : Sample(1),
      clOrdId            : ClOrdId7,
      origClOrdId        : OrigClOrdId4,
      origClListId       : OrigClListId2,
      symbol             : Symbol7 ]

EncodeOrderCancelRequestMessage(message) ==
    message.orderId
        \o message.listId
        \o message.cancelRestrictions
        \o EncodeClOrdId7(message.clOrdId)
        \o EncodeOrigClOrdId4(message.origClOrdId)
        \o EncodeOrigClListId2(message.origClListId)
        \o EncodeSymbol7(message.symbol)

DecodeOrderCancelRequestMessage(bytes) ==
    LET orderId == ReadBytes(bytes, 8) IN IF ~orderId.ok THEN Fail ELSE
    LET listId == ReadBytes(orderId.rest, 8) IN IF ~listId.ok THEN Fail ELSE
    LET cancelRestrictions == ReadBytes(listId.rest, 1) IN IF ~cancelRestrictions.ok THEN Fail ELSE
    LET clOrdId == DecodeClOrdId7(cancelRestrictions.rest) IN IF ~clOrdId.ok THEN Fail ELSE
    LET origClOrdId == DecodeOrigClOrdId4(clOrdId.rest) IN IF ~origClOrdId.ok THEN Fail ELSE
    LET origClListId == DecodeOrigClListId2(origClOrdId.rest) IN IF ~origClListId.ok THEN Fail ELSE
    LET symbol == DecodeSymbol7(origClListId.rest) IN IF ~symbol.ok THEN Fail ELSE
    Ok([ orderId            |-> orderId.value,
         listId             |-> listId.value,
         cancelRestrictions |-> cancelRestrictions.value,
         clOrdId            |-> clOrdId.value,
         origClOrdId        |-> origClOrdId.value,
         origClListId       |-> origClListId.value,
         symbol             |-> symbol.value ], symbol.rest)

ZeroOrderCancelRequestMessage ==
    [ orderId            |-> [i \in 1 .. 8 |-> 0],
      listId             |-> [i \in 1 .. 8 |-> 0],
      cancelRestrictions |-> [i \in 1 .. 1 |-> 0],
      clOrdId            |-> ZeroClOrdId7,
      origClOrdId        |-> ZeroOrigClOrdId4,
      origClListId       |-> ZeroOrigClListId2,
      symbol             |-> ZeroSymbol7 ]

(* Order Cancel Request Message at zero, then each field in turn at the values it is checked at *)
CheckedOrderCancelRequestMessage ==
    { ZeroOrderCancelRequestMessage }
        \cup { [ZeroOrderCancelRequestMessage EXCEPT !.orderId = one] : one \in Sample(8) }
        \cup { [ZeroOrderCancelRequestMessage EXCEPT !.listId = one] : one \in Sample(8) }
        \cup { [ZeroOrderCancelRequestMessage EXCEPT !.cancelRestrictions = one] : one \in Sample(1) }
        \cup { [ZeroOrderCancelRequestMessage EXCEPT !.clOrdId = one] : one \in CheckedClOrdId7 }
        \cup { [ZeroOrderCancelRequestMessage EXCEPT !.origClOrdId = one] : one \in CheckedOrigClOrdId4 }
        \cup { [ZeroOrderCancelRequestMessage EXCEPT !.origClListId = one] : one \in CheckedOrigClListId2 }
        \cup { [ZeroOrderCancelRequestMessage EXCEPT !.symbol = one] : one \in CheckedSymbol7 }

(***************************************************************************)
(* List Status Message List Triggering Instructions Group: 3 bytes         *)
(***************************************************************************)

ListStatusMessageListTriggeringInstructionsGroup ==
    [ listTriggerType         : Sample(1),
      listTriggerTriggerIndex : Sample(1),
      listTriggerAction       : Sample(1) ]

EncodeListStatusMessageListTriggeringInstructionsGroup(message) ==
    message.listTriggerType
        \o message.listTriggerTriggerIndex
        \o message.listTriggerAction

DecodeListStatusMessageListTriggeringInstructionsGroup(bytes) ==
    LET listTriggerType == ReadBytes(bytes, 1) IN IF ~listTriggerType.ok THEN Fail ELSE
    LET listTriggerTriggerIndex == ReadBytes(listTriggerType.rest, 1) IN IF ~listTriggerTriggerIndex.ok THEN Fail ELSE
    LET listTriggerAction == ReadBytes(listTriggerTriggerIndex.rest, 1) IN IF ~listTriggerAction.ok THEN Fail ELSE
    Ok([ listTriggerType         |-> listTriggerType.value,
         listTriggerTriggerIndex |-> listTriggerTriggerIndex.value,
         listTriggerAction       |-> listTriggerAction.value ], listTriggerAction.rest)

ZeroListStatusMessageListTriggeringInstructionsGroup ==
    [ listTriggerType         |-> [i \in 1 .. 1 |-> 0],
      listTriggerTriggerIndex |-> [i \in 1 .. 1 |-> 0],
      listTriggerAction       |-> [i \in 1 .. 1 |-> 0] ]

(* List Status Message List Triggering Instructions Group at zero, then each field in turn at the values it is checked at *)
CheckedListStatusMessageListTriggeringInstructionsGroup ==
    { ZeroListStatusMessageListTriggeringInstructionsGroup }
        \cup { [ZeroListStatusMessageListTriggeringInstructionsGroup EXCEPT !.listTriggerType = one] : one \in Sample(1) }
        \cup { [ZeroListStatusMessageListTriggeringInstructionsGroup EXCEPT !.listTriggerTriggerIndex = one] : one \in Sample(1) }
        \cup { [ZeroListStatusMessageListTriggeringInstructionsGroup EXCEPT !.listTriggerAction = one] : one \in Sample(1) }

(* A run of List Status Message List Triggering Instructions Group, written one after another *)
RECURSIVE EncodeListStatusMessageListTriggeringInstructionsGroupList(_)
EncodeListStatusMessageListTriggeringInstructionsGroupList(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeListStatusMessageListTriggeringInstructionsGroup(Head(messages)) \o EncodeListStatusMessageListTriggeringInstructionsGroupList(Tail(messages))

(* As many List Status Message List Triggering Instructions Group as the field that counts them says *)
RECURSIVE ReadListStatusMessageListTriggeringInstructionsGroupList(_, _)
ReadListStatusMessageListTriggeringInstructionsGroupList(bytes, count) ==
    IF count = 0
    THEN Ok(<< >>, bytes)
    ELSE LET one == DecodeListStatusMessageListTriggeringInstructionsGroup(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadListStatusMessageListTriggeringInstructionsGroupList(one.rest, count - 1)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One List Status Message List Triggering Instructions Group of each kind, for the lists that carry them *)
OneListStatusMessageListTriggeringInstructionsGroup == { ZeroListStatusMessageListTriggeringInstructionsGroup }

(***************************************************************************)
(* List Status Message List Triggering Instructions Groups                 *)
(***************************************************************************)

ListStatusMessageListTriggeringInstructionsGroups ==
    [ blockLengthUint8                                 : Sample(1),
      listStatusMessageListTriggeringInstructionsGroup : SampleLists(OneListStatusMessageListTriggeringInstructionsGroup) ]

EncodeListStatusMessageListTriggeringInstructionsGroups(message) ==
    message.blockLengthUint8
        \o EncodeUIntBE(Len(message.listStatusMessageListTriggeringInstructionsGroup), 1)
        \o EncodeListStatusMessageListTriggeringInstructionsGroupList(message.listStatusMessageListTriggeringInstructionsGroup)

DecodeListStatusMessageListTriggeringInstructionsGroups(bytes) ==
    LET blockLengthUint8 == ReadBytes(bytes, 1) IN IF ~blockLengthUint8.ok THEN Fail ELSE
    LET numInGroupUint8 == ReadUIntBE(blockLengthUint8.rest, 1) IN IF ~numInGroupUint8.ok THEN Fail ELSE
    LET listStatusMessageListTriggeringInstructionsGroup == ReadListStatusMessageListTriggeringInstructionsGroupList(numInGroupUint8.rest, numInGroupUint8.value) IN IF ~listStatusMessageListTriggeringInstructionsGroup.ok THEN Fail ELSE
    Ok([ blockLengthUint8                                 |-> blockLengthUint8.value,
         listStatusMessageListTriggeringInstructionsGroup |-> listStatusMessageListTriggeringInstructionsGroup.value ], listStatusMessageListTriggeringInstructionsGroup.rest)

ZeroListStatusMessageListTriggeringInstructionsGroups ==
    [ blockLengthUint8                                 |-> [i \in 1 .. 1 |-> 0],
      listStatusMessageListTriggeringInstructionsGroup |-> << >> ]

(* List Status Message List Triggering Instructions Groups at zero, then each field in turn at the values it is checked at *)
CheckedListStatusMessageListTriggeringInstructionsGroups ==
    { ZeroListStatusMessageListTriggeringInstructionsGroups }
        \cup { [ZeroListStatusMessageListTriggeringInstructionsGroups EXCEPT !.blockLengthUint8 = one] : one \in Sample(1) }
        \cup { [ZeroListStatusMessageListTriggeringInstructionsGroups EXCEPT !.listStatusMessageListTriggeringInstructionsGroup = one] : one \in SampleLists(OneListStatusMessageListTriggeringInstructionsGroup) }

(***************************************************************************)
(* Cl Ord Id                                                               *)
(***************************************************************************)

ClOrdId8 ==
    [ clOrdIdData : SampleBytes ]

EncodeClOrdId8(message) ==
    EncodeUIntBE(Len(message.clOrdIdData), 1)
        \o message.clOrdIdData

DecodeClOrdId8(bytes) ==
    LET clOrdIdLength == ReadUIntBE(bytes, 1) IN IF ~clOrdIdLength.ok THEN Fail ELSE
    LET clOrdIdData == ReadBytes(clOrdIdLength.rest, clOrdIdLength.value) IN IF ~clOrdIdData.ok THEN Fail ELSE
    Ok([ clOrdIdData |-> clOrdIdData.value ], clOrdIdData.rest)

ZeroClOrdId8 ==
    [ clOrdIdData |-> << >> ]

(* Cl Ord Id at zero, then each field in turn at the values it is checked at *)
CheckedClOrdId8 ==
    { ZeroClOrdId8 }
        \cup { [ZeroClOrdId8 EXCEPT !.clOrdIdData = one] : one \in SampleBytes }

(***************************************************************************)
(* Symbol                                                                  *)
(***************************************************************************)

Symbol8 ==
    [ symbolData : SampleBytes ]

EncodeSymbol8(message) ==
    EncodeUIntBE(Len(message.symbolData), 1)
        \o message.symbolData

DecodeSymbol8(bytes) ==
    LET symbolLength == ReadUIntBE(bytes, 1) IN IF ~symbolLength.ok THEN Fail ELSE
    LET symbolData == ReadBytes(symbolLength.rest, symbolLength.value) IN IF ~symbolData.ok THEN Fail ELSE
    Ok([ symbolData |-> symbolData.value ], symbolData.rest)

ZeroSymbol8 ==
    [ symbolData |-> << >> ]

(* Symbol at zero, then each field in turn at the values it is checked at *)
CheckedSymbol8 ==
    { ZeroSymbol8 }
        \cup { [ZeroSymbol8 EXCEPT !.symbolData = one] : one \in SampleBytes }

(***************************************************************************)
(* Error Text                                                              *)
(***************************************************************************)

ErrorText4 ==
    [ errorTextData : SampleBytes ]

EncodeErrorText4(message) ==
    EncodeUIntLE(Len(message.errorTextData), 2)
        \o message.errorTextData

DecodeErrorText4(bytes) ==
    LET errorTextLength == ReadUIntLE(bytes, 2) IN IF ~errorTextLength.ok THEN Fail ELSE
    LET errorTextData == ReadBytes(errorTextLength.rest, errorTextLength.value) IN IF ~errorTextData.ok THEN Fail ELSE
    Ok([ errorTextData |-> errorTextData.value ], errorTextData.rest)

ZeroErrorText4 ==
    [ errorTextData |-> << >> ]

(* Error Text at zero, then each field in turn at the values it is checked at *)
CheckedErrorText4 ==
    { ZeroErrorText4 }
        \cup { [ZeroErrorText4 EXCEPT !.errorTextData = one] : one \in SampleBytes }

(***************************************************************************)
(* List Status Message Orders Group                                        *)
(***************************************************************************)

ListStatusMessageOrdersGroup ==
    [ orderId                                           : Sample(8),
      ordRejReason                                      : Sample(1),
      errorCodeOptional                                 : Sample(4),
      listStatusMessageListTriggeringInstructionsGroups : ListStatusMessageListTriggeringInstructionsGroups,
      clOrdId                                           : ClOrdId8,
      symbol                                            : Symbol8,
      errorText                                         : ErrorText4 ]

EncodeListStatusMessageOrdersGroup(message) ==
    message.orderId
        \o message.ordRejReason
        \o message.errorCodeOptional
        \o EncodeListStatusMessageListTriggeringInstructionsGroups(message.listStatusMessageListTriggeringInstructionsGroups)
        \o EncodeClOrdId8(message.clOrdId)
        \o EncodeSymbol8(message.symbol)
        \o EncodeErrorText4(message.errorText)

DecodeListStatusMessageOrdersGroup(bytes) ==
    LET orderId == ReadBytes(bytes, 8) IN IF ~orderId.ok THEN Fail ELSE
    LET ordRejReason == ReadBytes(orderId.rest, 1) IN IF ~ordRejReason.ok THEN Fail ELSE
    LET errorCodeOptional == ReadBytes(ordRejReason.rest, 4) IN IF ~errorCodeOptional.ok THEN Fail ELSE
    LET listStatusMessageListTriggeringInstructionsGroups == DecodeListStatusMessageListTriggeringInstructionsGroups(errorCodeOptional.rest) IN IF ~listStatusMessageListTriggeringInstructionsGroups.ok THEN Fail ELSE
    LET clOrdId == DecodeClOrdId8(listStatusMessageListTriggeringInstructionsGroups.rest) IN IF ~clOrdId.ok THEN Fail ELSE
    LET symbol == DecodeSymbol8(clOrdId.rest) IN IF ~symbol.ok THEN Fail ELSE
    LET errorText == DecodeErrorText4(symbol.rest) IN IF ~errorText.ok THEN Fail ELSE
    Ok([ orderId                                           |-> orderId.value,
         ordRejReason                                      |-> ordRejReason.value,
         errorCodeOptional                                 |-> errorCodeOptional.value,
         listStatusMessageListTriggeringInstructionsGroups |-> listStatusMessageListTriggeringInstructionsGroups.value,
         clOrdId                                           |-> clOrdId.value,
         symbol                                            |-> symbol.value,
         errorText                                         |-> errorText.value ], errorText.rest)

ZeroListStatusMessageOrdersGroup ==
    [ orderId                                           |-> [i \in 1 .. 8 |-> 0],
      ordRejReason                                      |-> [i \in 1 .. 1 |-> 0],
      errorCodeOptional                                 |-> [i \in 1 .. 4 |-> 0],
      listStatusMessageListTriggeringInstructionsGroups |-> ZeroListStatusMessageListTriggeringInstructionsGroups,
      clOrdId                                           |-> ZeroClOrdId8,
      symbol                                            |-> ZeroSymbol8,
      errorText                                         |-> ZeroErrorText4 ]

(* List Status Message Orders Group at zero, then each field in turn at the values it is checked at *)
CheckedListStatusMessageOrdersGroup ==
    { ZeroListStatusMessageOrdersGroup }
        \cup { [ZeroListStatusMessageOrdersGroup EXCEPT !.orderId = one] : one \in Sample(8) }
        \cup { [ZeroListStatusMessageOrdersGroup EXCEPT !.ordRejReason = one] : one \in Sample(1) }
        \cup { [ZeroListStatusMessageOrdersGroup EXCEPT !.errorCodeOptional = one] : one \in Sample(4) }
        \cup { [ZeroListStatusMessageOrdersGroup EXCEPT !.listStatusMessageListTriggeringInstructionsGroups = one] : one \in CheckedListStatusMessageListTriggeringInstructionsGroups }
        \cup { [ZeroListStatusMessageOrdersGroup EXCEPT !.clOrdId = one] : one \in CheckedClOrdId8 }
        \cup { [ZeroListStatusMessageOrdersGroup EXCEPT !.symbol = one] : one \in CheckedSymbol8 }
        \cup { [ZeroListStatusMessageOrdersGroup EXCEPT !.errorText = one] : one \in CheckedErrorText4 }

(* A run of List Status Message Orders Group, written one after another *)
RECURSIVE EncodeListStatusMessageOrdersGroupList(_)
EncodeListStatusMessageOrdersGroupList(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeListStatusMessageOrdersGroup(Head(messages)) \o EncodeListStatusMessageOrdersGroupList(Tail(messages))

(* As many List Status Message Orders Group as the field that counts them says *)
RECURSIVE ReadListStatusMessageOrdersGroupList(_, _)
ReadListStatusMessageOrdersGroupList(bytes, count) ==
    IF count = 0
    THEN Ok(<< >>, bytes)
    ELSE LET one == DecodeListStatusMessageOrdersGroup(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadListStatusMessageOrdersGroupList(one.rest, count - 1)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One List Status Message Orders Group of each kind, for the lists that carry them *)
OneListStatusMessageOrdersGroup == { ZeroListStatusMessageOrdersGroup }

(***************************************************************************)
(* List Status Message Orders Groups                                       *)
(***************************************************************************)

ListStatusMessageOrdersGroups ==
    [ blockLengthUint8             : Sample(1),
      listStatusMessageOrdersGroup : SampleLists(OneListStatusMessageOrdersGroup) ]

EncodeListStatusMessageOrdersGroups(message) ==
    message.blockLengthUint8
        \o EncodeUIntBE(Len(message.listStatusMessageOrdersGroup), 1)
        \o EncodeListStatusMessageOrdersGroupList(message.listStatusMessageOrdersGroup)

DecodeListStatusMessageOrdersGroups(bytes) ==
    LET blockLengthUint8 == ReadBytes(bytes, 1) IN IF ~blockLengthUint8.ok THEN Fail ELSE
    LET numInGroupUint8 == ReadUIntBE(blockLengthUint8.rest, 1) IN IF ~numInGroupUint8.ok THEN Fail ELSE
    LET listStatusMessageOrdersGroup == ReadListStatusMessageOrdersGroupList(numInGroupUint8.rest, numInGroupUint8.value) IN IF ~listStatusMessageOrdersGroup.ok THEN Fail ELSE
    Ok([ blockLengthUint8             |-> blockLengthUint8.value,
         listStatusMessageOrdersGroup |-> listStatusMessageOrdersGroup.value ], listStatusMessageOrdersGroup.rest)

ZeroListStatusMessageOrdersGroups ==
    [ blockLengthUint8             |-> [i \in 1 .. 1 |-> 0],
      listStatusMessageOrdersGroup |-> << >> ]

(* List Status Message Orders Groups at zero, then each field in turn at the values it is checked at *)
CheckedListStatusMessageOrdersGroups ==
    { ZeroListStatusMessageOrdersGroups }
        \cup { [ZeroListStatusMessageOrdersGroups EXCEPT !.blockLengthUint8 = one] : one \in Sample(1) }
        \cup { [ZeroListStatusMessageOrdersGroups EXCEPT !.listStatusMessageOrdersGroup = one] : one \in SampleLists(OneListStatusMessageOrdersGroup) }

(***************************************************************************)
(* Cl List Id                                                              *)
(***************************************************************************)

ClListId2 ==
    [ clListIdData : SampleBytes ]

EncodeClListId2(message) ==
    EncodeUIntBE(Len(message.clListIdData), 1)
        \o message.clListIdData

DecodeClListId2(bytes) ==
    LET clListIdLength == ReadUIntBE(bytes, 1) IN IF ~clListIdLength.ok THEN Fail ELSE
    LET clListIdData == ReadBytes(clListIdLength.rest, clListIdLength.value) IN IF ~clListIdData.ok THEN Fail ELSE
    Ok([ clListIdData |-> clListIdData.value ], clListIdData.rest)

ZeroClListId2 ==
    [ clListIdData |-> << >> ]

(* Cl List Id at zero, then each field in turn at the values it is checked at *)
CheckedClListId2 ==
    { ZeroClListId2 }
        \cup { [ZeroClListId2 EXCEPT !.clListIdData = one] : one \in SampleBytes }

(***************************************************************************)
(* Orig Cl List Id                                                         *)
(***************************************************************************)

OrigClListId3 ==
    [ origClListIdData : SampleBytes ]

EncodeOrigClListId3(message) ==
    EncodeUIntBE(Len(message.origClListIdData), 1)
        \o message.origClListIdData

DecodeOrigClListId3(bytes) ==
    LET origClListIdLength == ReadUIntBE(bytes, 1) IN IF ~origClListIdLength.ok THEN Fail ELSE
    LET origClListIdData == ReadBytes(origClListIdLength.rest, origClListIdLength.value) IN IF ~origClListIdData.ok THEN Fail ELSE
    Ok([ origClListIdData |-> origClListIdData.value ], origClListIdData.rest)

ZeroOrigClListId3 ==
    [ origClListIdData |-> << >> ]

(* Orig Cl List Id at zero, then each field in turn at the values it is checked at *)
CheckedOrigClListId3 ==
    { ZeroOrigClListId3 }
        \cup { [ZeroOrigClListId3 EXCEPT !.origClListIdData = one] : one \in SampleBytes }

(***************************************************************************)
(* List Status Message                                                     *)
(***************************************************************************)

ListStatusMessage ==
    [ listId                        : Sample(8),
      contingencyTypeOptional       : Sample(1),
      listStatusType                : Sample(1),
      listOrderStatus               : Sample(1),
      listRejectReason              : Sample(1),
      transactTimeOptional          : Sample(8),
      listStatusMessageOrdersGroups : ListStatusMessageOrdersGroups,
      clListId                      : ClListId2,
      origClListId                  : OrigClListId3 ]

EncodeListStatusMessage(message) ==
    message.listId
        \o message.contingencyTypeOptional
        \o message.listStatusType
        \o message.listOrderStatus
        \o message.listRejectReason
        \o message.transactTimeOptional
        \o EncodeListStatusMessageOrdersGroups(message.listStatusMessageOrdersGroups)
        \o EncodeClListId2(message.clListId)
        \o EncodeOrigClListId3(message.origClListId)

DecodeListStatusMessage(bytes) ==
    LET listId == ReadBytes(bytes, 8) IN IF ~listId.ok THEN Fail ELSE
    LET contingencyTypeOptional == ReadBytes(listId.rest, 1) IN IF ~contingencyTypeOptional.ok THEN Fail ELSE
    LET listStatusType == ReadBytes(contingencyTypeOptional.rest, 1) IN IF ~listStatusType.ok THEN Fail ELSE
    LET listOrderStatus == ReadBytes(listStatusType.rest, 1) IN IF ~listOrderStatus.ok THEN Fail ELSE
    LET listRejectReason == ReadBytes(listOrderStatus.rest, 1) IN IF ~listRejectReason.ok THEN Fail ELSE
    LET transactTimeOptional == ReadBytes(listRejectReason.rest, 8) IN IF ~transactTimeOptional.ok THEN Fail ELSE
    LET listStatusMessageOrdersGroups == DecodeListStatusMessageOrdersGroups(transactTimeOptional.rest) IN IF ~listStatusMessageOrdersGroups.ok THEN Fail ELSE
    LET clListId == DecodeClListId2(listStatusMessageOrdersGroups.rest) IN IF ~clListId.ok THEN Fail ELSE
    LET origClListId == DecodeOrigClListId3(clListId.rest) IN IF ~origClListId.ok THEN Fail ELSE
    Ok([ listId                        |-> listId.value,
         contingencyTypeOptional       |-> contingencyTypeOptional.value,
         listStatusType                |-> listStatusType.value,
         listOrderStatus               |-> listOrderStatus.value,
         listRejectReason              |-> listRejectReason.value,
         transactTimeOptional          |-> transactTimeOptional.value,
         listStatusMessageOrdersGroups |-> listStatusMessageOrdersGroups.value,
         clListId                      |-> clListId.value,
         origClListId                  |-> origClListId.value ], origClListId.rest)

ZeroListStatusMessage ==
    [ listId                        |-> [i \in 1 .. 8 |-> 0],
      contingencyTypeOptional       |-> [i \in 1 .. 1 |-> 0],
      listStatusType                |-> [i \in 1 .. 1 |-> 0],
      listOrderStatus               |-> [i \in 1 .. 1 |-> 0],
      listRejectReason              |-> [i \in 1 .. 1 |-> 0],
      transactTimeOptional          |-> [i \in 1 .. 8 |-> 0],
      listStatusMessageOrdersGroups |-> ZeroListStatusMessageOrdersGroups,
      clListId                      |-> ZeroClListId2,
      origClListId                  |-> ZeroOrigClListId3 ]

(* List Status Message at zero, then each field in turn at the values it is checked at *)
CheckedListStatusMessage ==
    { ZeroListStatusMessage }
        \cup { [ZeroListStatusMessage EXCEPT !.listId = one] : one \in Sample(8) }
        \cup { [ZeroListStatusMessage EXCEPT !.contingencyTypeOptional = one] : one \in Sample(1) }
        \cup { [ZeroListStatusMessage EXCEPT !.listStatusType = one] : one \in Sample(1) }
        \cup { [ZeroListStatusMessage EXCEPT !.listOrderStatus = one] : one \in Sample(1) }
        \cup { [ZeroListStatusMessage EXCEPT !.listRejectReason = one] : one \in Sample(1) }
        \cup { [ZeroListStatusMessage EXCEPT !.transactTimeOptional = one] : one \in Sample(8) }
        \cup { [ZeroListStatusMessage EXCEPT !.listStatusMessageOrdersGroups = one] : one \in CheckedListStatusMessageOrdersGroups }
        \cup { [ZeroListStatusMessage EXCEPT !.clListId = one] : one \in CheckedClListId2 }
        \cup { [ZeroListStatusMessage EXCEPT !.origClListId = one] : one \in CheckedOrigClListId3 }

(***************************************************************************)
(* Symbol                                                                  *)
(***************************************************************************)

Symbol9 ==
    [ symbolData : SampleBytes ]

EncodeSymbol9(message) ==
    EncodeUIntBE(Len(message.symbolData), 1)
        \o message.symbolData

DecodeSymbol9(bytes) ==
    LET symbolLength == ReadUIntBE(bytes, 1) IN IF ~symbolLength.ok THEN Fail ELSE
    LET symbolData == ReadBytes(symbolLength.rest, symbolLength.value) IN IF ~symbolData.ok THEN Fail ELSE
    Ok([ symbolData |-> symbolData.value ], symbolData.rest)

ZeroSymbol9 ==
    [ symbolData |-> << >> ]

(* Symbol at zero, then each field in turn at the values it is checked at *)
CheckedSymbol9 ==
    { ZeroSymbol9 }
        \cup { [ZeroSymbol9 EXCEPT !.symbolData = one] : one \in SampleBytes }

(***************************************************************************)
(* Cl Ord Id                                                               *)
(***************************************************************************)

ClOrdId9 ==
    [ clOrdIdData : SampleBytes ]

EncodeClOrdId9(message) ==
    EncodeUIntBE(Len(message.clOrdIdData), 1)
        \o message.clOrdIdData

DecodeClOrdId9(bytes) ==
    LET clOrdIdLength == ReadUIntBE(bytes, 1) IN IF ~clOrdIdLength.ok THEN Fail ELSE
    LET clOrdIdData == ReadBytes(clOrdIdLength.rest, clOrdIdLength.value) IN IF ~clOrdIdData.ok THEN Fail ELSE
    Ok([ clOrdIdData |-> clOrdIdData.value ], clOrdIdData.rest)

ZeroClOrdId9 ==
    [ clOrdIdData |-> << >> ]

(* Cl Ord Id at zero, then each field in turn at the values it is checked at *)
CheckedClOrdId9 ==
    { ZeroClOrdId9 }
        \cup { [ZeroClOrdId9 EXCEPT !.clOrdIdData = one] : one \in SampleBytes }

(***************************************************************************)
(* Order Mass Cancel Request Message                                       *)
(***************************************************************************)

OrderMassCancelRequestMessage ==
    [ massCancelRequestType : Sample(1),
      symbol                : Symbol9,
      clOrdId               : ClOrdId9 ]

EncodeOrderMassCancelRequestMessage(message) ==
    message.massCancelRequestType
        \o EncodeSymbol9(message.symbol)
        \o EncodeClOrdId9(message.clOrdId)

DecodeOrderMassCancelRequestMessage(bytes) ==
    LET massCancelRequestType == ReadBytes(bytes, 1) IN IF ~massCancelRequestType.ok THEN Fail ELSE
    LET symbol == DecodeSymbol9(massCancelRequestType.rest) IN IF ~symbol.ok THEN Fail ELSE
    LET clOrdId == DecodeClOrdId9(symbol.rest) IN IF ~clOrdId.ok THEN Fail ELSE
    Ok([ massCancelRequestType |-> massCancelRequestType.value,
         symbol                |-> symbol.value,
         clOrdId               |-> clOrdId.value ], clOrdId.rest)

ZeroOrderMassCancelRequestMessage ==
    [ massCancelRequestType |-> [i \in 1 .. 1 |-> 0],
      symbol                |-> ZeroSymbol9,
      clOrdId               |-> ZeroClOrdId9 ]

(* Order Mass Cancel Request Message at zero, then each field in turn at the values it is checked at *)
CheckedOrderMassCancelRequestMessage ==
    { ZeroOrderMassCancelRequestMessage }
        \cup { [ZeroOrderMassCancelRequestMessage EXCEPT !.massCancelRequestType = one] : one \in Sample(1) }
        \cup { [ZeroOrderMassCancelRequestMessage EXCEPT !.symbol = one] : one \in CheckedSymbol9 }
        \cup { [ZeroOrderMassCancelRequestMessage EXCEPT !.clOrdId = one] : one \in CheckedClOrdId9 }

(***************************************************************************)
(* Symbol                                                                  *)
(***************************************************************************)

Symbol10 ==
    [ symbolData : SampleBytes ]

EncodeSymbol10(message) ==
    EncodeUIntBE(Len(message.symbolData), 1)
        \o message.symbolData

DecodeSymbol10(bytes) ==
    LET symbolLength == ReadUIntBE(bytes, 1) IN IF ~symbolLength.ok THEN Fail ELSE
    LET symbolData == ReadBytes(symbolLength.rest, symbolLength.value) IN IF ~symbolData.ok THEN Fail ELSE
    Ok([ symbolData |-> symbolData.value ], symbolData.rest)

ZeroSymbol10 ==
    [ symbolData |-> << >> ]

(* Symbol at zero, then each field in turn at the values it is checked at *)
CheckedSymbol10 ==
    { ZeroSymbol10 }
        \cup { [ZeroSymbol10 EXCEPT !.symbolData = one] : one \in SampleBytes }

(***************************************************************************)
(* Cl Ord Id                                                               *)
(***************************************************************************)

ClOrdId10 ==
    [ clOrdIdData : SampleBytes ]

EncodeClOrdId10(message) ==
    EncodeUIntBE(Len(message.clOrdIdData), 1)
        \o message.clOrdIdData

DecodeClOrdId10(bytes) ==
    LET clOrdIdLength == ReadUIntBE(bytes, 1) IN IF ~clOrdIdLength.ok THEN Fail ELSE
    LET clOrdIdData == ReadBytes(clOrdIdLength.rest, clOrdIdLength.value) IN IF ~clOrdIdData.ok THEN Fail ELSE
    Ok([ clOrdIdData |-> clOrdIdData.value ], clOrdIdData.rest)

ZeroClOrdId10 ==
    [ clOrdIdData |-> << >> ]

(* Cl Ord Id at zero, then each field in turn at the values it is checked at *)
CheckedClOrdId10 ==
    { ZeroClOrdId10 }
        \cup { [ZeroClOrdId10 EXCEPT !.clOrdIdData = one] : one \in SampleBytes }

(***************************************************************************)
(* Error Text                                                              *)
(***************************************************************************)

ErrorText5 ==
    [ errorTextData : SampleBytes ]

EncodeErrorText5(message) ==
    EncodeUIntLE(Len(message.errorTextData), 2)
        \o message.errorTextData

DecodeErrorText5(bytes) ==
    LET errorTextLength == ReadUIntLE(bytes, 2) IN IF ~errorTextLength.ok THEN Fail ELSE
    LET errorTextData == ReadBytes(errorTextLength.rest, errorTextLength.value) IN IF ~errorTextData.ok THEN Fail ELSE
    Ok([ errorTextData |-> errorTextData.value ], errorTextData.rest)

ZeroErrorText5 ==
    [ errorTextData |-> << >> ]

(* Error Text at zero, then each field in turn at the values it is checked at *)
CheckedErrorText5 ==
    { ZeroErrorText5 }
        \cup { [ZeroErrorText5 EXCEPT !.errorTextData = one] : one \in SampleBytes }

(***************************************************************************)
(* Order Mass Cancel Report Message                                        *)
(***************************************************************************)

OrderMassCancelReportMessage ==
    [ massCancelRequestType  : Sample(1),
      massCancelResponse     : Sample(1),
      massCancelRejectReason : Sample(1),
      totalAffectedOrders    : Sample(8),
      errorCodeOptional      : Sample(4),
      symbol                 : Symbol10,
      clOrdId                : ClOrdId10,
      errorText              : ErrorText5 ]

EncodeOrderMassCancelReportMessage(message) ==
    message.massCancelRequestType
        \o message.massCancelResponse
        \o message.massCancelRejectReason
        \o message.totalAffectedOrders
        \o message.errorCodeOptional
        \o EncodeSymbol10(message.symbol)
        \o EncodeClOrdId10(message.clOrdId)
        \o EncodeErrorText5(message.errorText)

DecodeOrderMassCancelReportMessage(bytes) ==
    LET massCancelRequestType == ReadBytes(bytes, 1) IN IF ~massCancelRequestType.ok THEN Fail ELSE
    LET massCancelResponse == ReadBytes(massCancelRequestType.rest, 1) IN IF ~massCancelResponse.ok THEN Fail ELSE
    LET massCancelRejectReason == ReadBytes(massCancelResponse.rest, 1) IN IF ~massCancelRejectReason.ok THEN Fail ELSE
    LET totalAffectedOrders == ReadBytes(massCancelRejectReason.rest, 8) IN IF ~totalAffectedOrders.ok THEN Fail ELSE
    LET errorCodeOptional == ReadBytes(totalAffectedOrders.rest, 4) IN IF ~errorCodeOptional.ok THEN Fail ELSE
    LET symbol == DecodeSymbol10(errorCodeOptional.rest) IN IF ~symbol.ok THEN Fail ELSE
    LET clOrdId == DecodeClOrdId10(symbol.rest) IN IF ~clOrdId.ok THEN Fail ELSE
    LET errorText == DecodeErrorText5(clOrdId.rest) IN IF ~errorText.ok THEN Fail ELSE
    Ok([ massCancelRequestType  |-> massCancelRequestType.value,
         massCancelResponse     |-> massCancelResponse.value,
         massCancelRejectReason |-> massCancelRejectReason.value,
         totalAffectedOrders    |-> totalAffectedOrders.value,
         errorCodeOptional      |-> errorCodeOptional.value,
         symbol                 |-> symbol.value,
         clOrdId                |-> clOrdId.value,
         errorText              |-> errorText.value ], errorText.rest)

ZeroOrderMassCancelReportMessage ==
    [ massCancelRequestType  |-> [i \in 1 .. 1 |-> 0],
      massCancelResponse     |-> [i \in 1 .. 1 |-> 0],
      massCancelRejectReason |-> [i \in 1 .. 1 |-> 0],
      totalAffectedOrders    |-> [i \in 1 .. 8 |-> 0],
      errorCodeOptional      |-> [i \in 1 .. 4 |-> 0],
      symbol                 |-> ZeroSymbol10,
      clOrdId                |-> ZeroClOrdId10,
      errorText              |-> ZeroErrorText5 ]

(* Order Mass Cancel Report Message at zero, then each field in turn at the values it is checked at *)
CheckedOrderMassCancelReportMessage ==
    { ZeroOrderMassCancelReportMessage }
        \cup { [ZeroOrderMassCancelReportMessage EXCEPT !.massCancelRequestType = one] : one \in Sample(1) }
        \cup { [ZeroOrderMassCancelReportMessage EXCEPT !.massCancelResponse = one] : one \in Sample(1) }
        \cup { [ZeroOrderMassCancelReportMessage EXCEPT !.massCancelRejectReason = one] : one \in Sample(1) }
        \cup { [ZeroOrderMassCancelReportMessage EXCEPT !.totalAffectedOrders = one] : one \in Sample(8) }
        \cup { [ZeroOrderMassCancelReportMessage EXCEPT !.errorCodeOptional = one] : one \in Sample(4) }
        \cup { [ZeroOrderMassCancelReportMessage EXCEPT !.symbol = one] : one \in CheckedSymbol10 }
        \cup { [ZeroOrderMassCancelReportMessage EXCEPT !.clOrdId = one] : one \in CheckedClOrdId10 }
        \cup { [ZeroOrderMassCancelReportMessage EXCEPT !.errorText = one] : one \in CheckedErrorText5 }

(***************************************************************************)
(* Cl Ord Id                                                               *)
(***************************************************************************)

ClOrdId11 ==
    [ clOrdIdData : SampleBytes ]

EncodeClOrdId11(message) ==
    EncodeUIntBE(Len(message.clOrdIdData), 1)
        \o message.clOrdIdData

DecodeClOrdId11(bytes) ==
    LET clOrdIdLength == ReadUIntBE(bytes, 1) IN IF ~clOrdIdLength.ok THEN Fail ELSE
    LET clOrdIdData == ReadBytes(clOrdIdLength.rest, clOrdIdLength.value) IN IF ~clOrdIdData.ok THEN Fail ELSE
    Ok([ clOrdIdData |-> clOrdIdData.value ], clOrdIdData.rest)

ZeroClOrdId11 ==
    [ clOrdIdData |-> << >> ]

(* Cl Ord Id at zero, then each field in turn at the values it is checked at *)
CheckedClOrdId11 ==
    { ZeroClOrdId11 }
        \cup { [ZeroClOrdId11 EXCEPT !.clOrdIdData = one] : one \in SampleBytes }

(***************************************************************************)
(* Orig Cl Ord Id                                                          *)
(***************************************************************************)

OrigClOrdId5 ==
    [ origClOrdIdData : SampleBytes ]

EncodeOrigClOrdId5(message) ==
    EncodeUIntBE(Len(message.origClOrdIdData), 1)
        \o message.origClOrdIdData

DecodeOrigClOrdId5(bytes) ==
    LET origClOrdIdLength == ReadUIntBE(bytes, 1) IN IF ~origClOrdIdLength.ok THEN Fail ELSE
    LET origClOrdIdData == ReadBytes(origClOrdIdLength.rest, origClOrdIdLength.value) IN IF ~origClOrdIdData.ok THEN Fail ELSE
    Ok([ origClOrdIdData |-> origClOrdIdData.value ], origClOrdIdData.rest)

ZeroOrigClOrdId5 ==
    [ origClOrdIdData |-> << >> ]

(* Orig Cl Ord Id at zero, then each field in turn at the values it is checked at *)
CheckedOrigClOrdId5 ==
    { ZeroOrigClOrdId5 }
        \cup { [ZeroOrigClOrdId5 EXCEPT !.origClOrdIdData = one] : one \in SampleBytes }

(***************************************************************************)
(* Symbol                                                                  *)
(***************************************************************************)

Symbol11 ==
    [ symbolData : SampleBytes ]

EncodeSymbol11(message) ==
    EncodeUIntBE(Len(message.symbolData), 1)
        \o message.symbolData

DecodeSymbol11(bytes) ==
    LET symbolLength == ReadUIntBE(bytes, 1) IN IF ~symbolLength.ok THEN Fail ELSE
    LET symbolData == ReadBytes(symbolLength.rest, symbolLength.value) IN IF ~symbolData.ok THEN Fail ELSE
    Ok([ symbolData |-> symbolData.value ], symbolData.rest)

ZeroSymbol11 ==
    [ symbolData |-> << >> ]

(* Symbol at zero, then each field in turn at the values it is checked at *)
CheckedSymbol11 ==
    { ZeroSymbol11 }
        \cup { [ZeroSymbol11 EXCEPT !.symbolData = one] : one \in SampleBytes }

(***************************************************************************)
(* Order Amend Keep Priority Request Message                               *)
(***************************************************************************)

OrderAmendKeepPriorityRequestMessage ==
    [ orderId     : Sample(8),
      qtyExponent : Sample(1),
      orderQty    : Sample(8),
      clOrdId     : ClOrdId11,
      origClOrdId : OrigClOrdId5,
      symbol      : Symbol11 ]

EncodeOrderAmendKeepPriorityRequestMessage(message) ==
    message.orderId
        \o message.qtyExponent
        \o message.orderQty
        \o EncodeClOrdId11(message.clOrdId)
        \o EncodeOrigClOrdId5(message.origClOrdId)
        \o EncodeSymbol11(message.symbol)

DecodeOrderAmendKeepPriorityRequestMessage(bytes) ==
    LET orderId == ReadBytes(bytes, 8) IN IF ~orderId.ok THEN Fail ELSE
    LET qtyExponent == ReadBytes(orderId.rest, 1) IN IF ~qtyExponent.ok THEN Fail ELSE
    LET orderQty == ReadBytes(qtyExponent.rest, 8) IN IF ~orderQty.ok THEN Fail ELSE
    LET clOrdId == DecodeClOrdId11(orderQty.rest) IN IF ~clOrdId.ok THEN Fail ELSE
    LET origClOrdId == DecodeOrigClOrdId5(clOrdId.rest) IN IF ~origClOrdId.ok THEN Fail ELSE
    LET symbol == DecodeSymbol11(origClOrdId.rest) IN IF ~symbol.ok THEN Fail ELSE
    Ok([ orderId     |-> orderId.value,
         qtyExponent |-> qtyExponent.value,
         orderQty    |-> orderQty.value,
         clOrdId     |-> clOrdId.value,
         origClOrdId |-> origClOrdId.value,
         symbol      |-> symbol.value ], symbol.rest)

ZeroOrderAmendKeepPriorityRequestMessage ==
    [ orderId     |-> [i \in 1 .. 8 |-> 0],
      qtyExponent |-> [i \in 1 .. 1 |-> 0],
      orderQty    |-> [i \in 1 .. 8 |-> 0],
      clOrdId     |-> ZeroClOrdId11,
      origClOrdId |-> ZeroOrigClOrdId5,
      symbol      |-> ZeroSymbol11 ]

(* Order Amend Keep Priority Request Message at zero, then each field in turn at the values it is checked at *)
CheckedOrderAmendKeepPriorityRequestMessage ==
    { ZeroOrderAmendKeepPriorityRequestMessage }
        \cup { [ZeroOrderAmendKeepPriorityRequestMessage EXCEPT !.orderId = one] : one \in Sample(8) }
        \cup { [ZeroOrderAmendKeepPriorityRequestMessage EXCEPT !.qtyExponent = one] : one \in Sample(1) }
        \cup { [ZeroOrderAmendKeepPriorityRequestMessage EXCEPT !.orderQty = one] : one \in Sample(8) }
        \cup { [ZeroOrderAmendKeepPriorityRequestMessage EXCEPT !.clOrdId = one] : one \in CheckedClOrdId11 }
        \cup { [ZeroOrderAmendKeepPriorityRequestMessage EXCEPT !.origClOrdId = one] : one \in CheckedOrigClOrdId5 }
        \cup { [ZeroOrderAmendKeepPriorityRequestMessage EXCEPT !.symbol = one] : one \in CheckedSymbol11 }

(***************************************************************************)
(* Cl Ord Id                                                               *)
(***************************************************************************)

ClOrdId12 ==
    [ clOrdIdData : SampleBytes ]

EncodeClOrdId12(message) ==
    EncodeUIntBE(Len(message.clOrdIdData), 1)
        \o message.clOrdIdData

DecodeClOrdId12(bytes) ==
    LET clOrdIdLength == ReadUIntBE(bytes, 1) IN IF ~clOrdIdLength.ok THEN Fail ELSE
    LET clOrdIdData == ReadBytes(clOrdIdLength.rest, clOrdIdLength.value) IN IF ~clOrdIdData.ok THEN Fail ELSE
    Ok([ clOrdIdData |-> clOrdIdData.value ], clOrdIdData.rest)

ZeroClOrdId12 ==
    [ clOrdIdData |-> << >> ]

(* Cl Ord Id at zero, then each field in turn at the values it is checked at *)
CheckedClOrdId12 ==
    { ZeroClOrdId12 }
        \cup { [ZeroClOrdId12 EXCEPT !.clOrdIdData = one] : one \in SampleBytes }

(***************************************************************************)
(* Orig Cl Ord Id                                                          *)
(***************************************************************************)

OrigClOrdId6 ==
    [ origClOrdIdData : SampleBytes ]

EncodeOrigClOrdId6(message) ==
    EncodeUIntBE(Len(message.origClOrdIdData), 1)
        \o message.origClOrdIdData

DecodeOrigClOrdId6(bytes) ==
    LET origClOrdIdLength == ReadUIntBE(bytes, 1) IN IF ~origClOrdIdLength.ok THEN Fail ELSE
    LET origClOrdIdData == ReadBytes(origClOrdIdLength.rest, origClOrdIdLength.value) IN IF ~origClOrdIdData.ok THEN Fail ELSE
    Ok([ origClOrdIdData |-> origClOrdIdData.value ], origClOrdIdData.rest)

ZeroOrigClOrdId6 ==
    [ origClOrdIdData |-> << >> ]

(* Orig Cl Ord Id at zero, then each field in turn at the values it is checked at *)
CheckedOrigClOrdId6 ==
    { ZeroOrigClOrdId6 }
        \cup { [ZeroOrigClOrdId6 EXCEPT !.origClOrdIdData = one] : one \in SampleBytes }

(***************************************************************************)
(* Symbol                                                                  *)
(***************************************************************************)

Symbol12 ==
    [ symbolData : SampleBytes ]

EncodeSymbol12(message) ==
    EncodeUIntBE(Len(message.symbolData), 1)
        \o message.symbolData

DecodeSymbol12(bytes) ==
    LET symbolLength == ReadUIntBE(bytes, 1) IN IF ~symbolLength.ok THEN Fail ELSE
    LET symbolData == ReadBytes(symbolLength.rest, symbolLength.value) IN IF ~symbolData.ok THEN Fail ELSE
    Ok([ symbolData |-> symbolData.value ], symbolData.rest)

ZeroSymbol12 ==
    [ symbolData |-> << >> ]

(* Symbol at zero, then each field in turn at the values it is checked at *)
CheckedSymbol12 ==
    { ZeroSymbol12 }
        \cup { [ZeroSymbol12 EXCEPT !.symbolData = one] : one \in SampleBytes }

(***************************************************************************)
(* Error Text                                                              *)
(***************************************************************************)

ErrorText6 ==
    [ errorTextData : SampleBytes ]

EncodeErrorText6(message) ==
    EncodeUIntLE(Len(message.errorTextData), 2)
        \o message.errorTextData

DecodeErrorText6(bytes) ==
    LET errorTextLength == ReadUIntLE(bytes, 2) IN IF ~errorTextLength.ok THEN Fail ELSE
    LET errorTextData == ReadBytes(errorTextLength.rest, errorTextLength.value) IN IF ~errorTextData.ok THEN Fail ELSE
    Ok([ errorTextData |-> errorTextData.value ], errorTextData.rest)

ZeroErrorText6 ==
    [ errorTextData |-> << >> ]

(* Error Text at zero, then each field in turn at the values it is checked at *)
CheckedErrorText6 ==
    { ZeroErrorText6 }
        \cup { [ZeroErrorText6 EXCEPT !.errorTextData = one] : one \in SampleBytes }

(***************************************************************************)
(* Order Amend Reject Message                                              *)
(***************************************************************************)

OrderAmendRejectMessage ==
    [ orderId     : Sample(8),
      qtyExponent : Sample(1),
      orderQty    : Sample(8),
      errorCode   : Sample(4),
      clOrdId     : ClOrdId12,
      origClOrdId : OrigClOrdId6,
      symbol      : Symbol12,
      errorText   : ErrorText6 ]

EncodeOrderAmendRejectMessage(message) ==
    message.orderId
        \o message.qtyExponent
        \o message.orderQty
        \o message.errorCode
        \o EncodeClOrdId12(message.clOrdId)
        \o EncodeOrigClOrdId6(message.origClOrdId)
        \o EncodeSymbol12(message.symbol)
        \o EncodeErrorText6(message.errorText)

DecodeOrderAmendRejectMessage(bytes) ==
    LET orderId == ReadBytes(bytes, 8) IN IF ~orderId.ok THEN Fail ELSE
    LET qtyExponent == ReadBytes(orderId.rest, 1) IN IF ~qtyExponent.ok THEN Fail ELSE
    LET orderQty == ReadBytes(qtyExponent.rest, 8) IN IF ~orderQty.ok THEN Fail ELSE
    LET errorCode == ReadBytes(orderQty.rest, 4) IN IF ~errorCode.ok THEN Fail ELSE
    LET clOrdId == DecodeClOrdId12(errorCode.rest) IN IF ~clOrdId.ok THEN Fail ELSE
    LET origClOrdId == DecodeOrigClOrdId6(clOrdId.rest) IN IF ~origClOrdId.ok THEN Fail ELSE
    LET symbol == DecodeSymbol12(origClOrdId.rest) IN IF ~symbol.ok THEN Fail ELSE
    LET errorText == DecodeErrorText6(symbol.rest) IN IF ~errorText.ok THEN Fail ELSE
    Ok([ orderId     |-> orderId.value,
         qtyExponent |-> qtyExponent.value,
         orderQty    |-> orderQty.value,
         errorCode   |-> errorCode.value,
         clOrdId     |-> clOrdId.value,
         origClOrdId |-> origClOrdId.value,
         symbol      |-> symbol.value,
         errorText   |-> errorText.value ], errorText.rest)

ZeroOrderAmendRejectMessage ==
    [ orderId     |-> [i \in 1 .. 8 |-> 0],
      qtyExponent |-> [i \in 1 .. 1 |-> 0],
      orderQty    |-> [i \in 1 .. 8 |-> 0],
      errorCode   |-> [i \in 1 .. 4 |-> 0],
      clOrdId     |-> ZeroClOrdId12,
      origClOrdId |-> ZeroOrigClOrdId6,
      symbol      |-> ZeroSymbol12,
      errorText   |-> ZeroErrorText6 ]

(* Order Amend Reject Message at zero, then each field in turn at the values it is checked at *)
CheckedOrderAmendRejectMessage ==
    { ZeroOrderAmendRejectMessage }
        \cup { [ZeroOrderAmendRejectMessage EXCEPT !.orderId = one] : one \in Sample(8) }
        \cup { [ZeroOrderAmendRejectMessage EXCEPT !.qtyExponent = one] : one \in Sample(1) }
        \cup { [ZeroOrderAmendRejectMessage EXCEPT !.orderQty = one] : one \in Sample(8) }
        \cup { [ZeroOrderAmendRejectMessage EXCEPT !.errorCode = one] : one \in Sample(4) }
        \cup { [ZeroOrderAmendRejectMessage EXCEPT !.clOrdId = one] : one \in CheckedClOrdId12 }
        \cup { [ZeroOrderAmendRejectMessage EXCEPT !.origClOrdId = one] : one \in CheckedOrigClOrdId6 }
        \cup { [ZeroOrderAmendRejectMessage EXCEPT !.symbol = one] : one \in CheckedSymbol12 }
        \cup { [ZeroOrderAmendRejectMessage EXCEPT !.errorText = one] : one \in CheckedErrorText6 }

(***************************************************************************)
(* Req Id                                                                  *)
(***************************************************************************)

ReqId ==
    [ reqIdData : SampleBytes ]

EncodeReqId(message) ==
    EncodeUIntBE(Len(message.reqIdData), 1)
        \o message.reqIdData

DecodeReqId(bytes) ==
    LET reqIdLength == ReadUIntBE(bytes, 1) IN IF ~reqIdLength.ok THEN Fail ELSE
    LET reqIdData == ReadBytes(reqIdLength.rest, reqIdLength.value) IN IF ~reqIdData.ok THEN Fail ELSE
    Ok([ reqIdData |-> reqIdData.value ], reqIdData.rest)

ZeroReqId ==
    [ reqIdData |-> << >> ]

(* Req Id at zero, then each field in turn at the values it is checked at *)
CheckedReqId ==
    { ZeroReqId }
        \cup { [ZeroReqId EXCEPT !.reqIdData = one] : one \in SampleBytes }

(***************************************************************************)
(* Limit Query Message                                                     *)
(***************************************************************************)

LimitQueryMessage ==
    [ reqId : ReqId ]

EncodeLimitQueryMessage(message) ==
    EncodeReqId(message.reqId)

DecodeLimitQueryMessage(bytes) ==
    LET reqId == DecodeReqId(bytes) IN IF ~reqId.ok THEN Fail ELSE
    Ok([ reqId |-> reqId.value ], reqId.rest)

ZeroLimitQueryMessage ==
    [ reqId |-> ZeroReqId ]

(* Limit Query Message at zero, then each field in turn at the values it is checked at *)
CheckedLimitQueryMessage ==
    { ZeroLimitQueryMessage }
        \cup { [ZeroLimitQueryMessage EXCEPT !.reqId = one] : one \in CheckedReqId }

(***************************************************************************)
(* Limit Response Message Limit Indicators Group: 22 bytes                 *)
(***************************************************************************)

LimitResponseMessageLimitIndicatorsGroup ==
    [ limitType                    : Sample(1),
      limitCount                   : Sample(8),
      limitMax                     : Sample(8),
      limitResetInterval           : Sample(4),
      limitResetIntervalResolution : Sample(1) ]

EncodeLimitResponseMessageLimitIndicatorsGroup(message) ==
    message.limitType
        \o message.limitCount
        \o message.limitMax
        \o message.limitResetInterval
        \o message.limitResetIntervalResolution

DecodeLimitResponseMessageLimitIndicatorsGroup(bytes) ==
    LET limitType == ReadBytes(bytes, 1) IN IF ~limitType.ok THEN Fail ELSE
    LET limitCount == ReadBytes(limitType.rest, 8) IN IF ~limitCount.ok THEN Fail ELSE
    LET limitMax == ReadBytes(limitCount.rest, 8) IN IF ~limitMax.ok THEN Fail ELSE
    LET limitResetInterval == ReadBytes(limitMax.rest, 4) IN IF ~limitResetInterval.ok THEN Fail ELSE
    LET limitResetIntervalResolution == ReadBytes(limitResetInterval.rest, 1) IN IF ~limitResetIntervalResolution.ok THEN Fail ELSE
    Ok([ limitType                    |-> limitType.value,
         limitCount                   |-> limitCount.value,
         limitMax                     |-> limitMax.value,
         limitResetInterval           |-> limitResetInterval.value,
         limitResetIntervalResolution |-> limitResetIntervalResolution.value ], limitResetIntervalResolution.rest)

ZeroLimitResponseMessageLimitIndicatorsGroup ==
    [ limitType                    |-> [i \in 1 .. 1 |-> 0],
      limitCount                   |-> [i \in 1 .. 8 |-> 0],
      limitMax                     |-> [i \in 1 .. 8 |-> 0],
      limitResetInterval           |-> [i \in 1 .. 4 |-> 0],
      limitResetIntervalResolution |-> [i \in 1 .. 1 |-> 0] ]

(* Limit Response Message Limit Indicators Group at zero, then each field in turn at the values it is checked at *)
CheckedLimitResponseMessageLimitIndicatorsGroup ==
    { ZeroLimitResponseMessageLimitIndicatorsGroup }
        \cup { [ZeroLimitResponseMessageLimitIndicatorsGroup EXCEPT !.limitType = one] : one \in Sample(1) }
        \cup { [ZeroLimitResponseMessageLimitIndicatorsGroup EXCEPT !.limitCount = one] : one \in Sample(8) }
        \cup { [ZeroLimitResponseMessageLimitIndicatorsGroup EXCEPT !.limitMax = one] : one \in Sample(8) }
        \cup { [ZeroLimitResponseMessageLimitIndicatorsGroup EXCEPT !.limitResetInterval = one] : one \in Sample(4) }
        \cup { [ZeroLimitResponseMessageLimitIndicatorsGroup EXCEPT !.limitResetIntervalResolution = one] : one \in Sample(1) }

(* A run of Limit Response Message Limit Indicators Group, written one after another *)
RECURSIVE EncodeLimitResponseMessageLimitIndicatorsGroupList(_)
EncodeLimitResponseMessageLimitIndicatorsGroupList(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeLimitResponseMessageLimitIndicatorsGroup(Head(messages)) \o EncodeLimitResponseMessageLimitIndicatorsGroupList(Tail(messages))

(* As many Limit Response Message Limit Indicators Group as the field that counts them says *)
RECURSIVE ReadLimitResponseMessageLimitIndicatorsGroupList(_, _)
ReadLimitResponseMessageLimitIndicatorsGroupList(bytes, count) ==
    IF count = 0
    THEN Ok(<< >>, bytes)
    ELSE LET one == DecodeLimitResponseMessageLimitIndicatorsGroup(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadLimitResponseMessageLimitIndicatorsGroupList(one.rest, count - 1)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Limit Response Message Limit Indicators Group of each kind, for the lists that carry them *)
OneLimitResponseMessageLimitIndicatorsGroup == { ZeroLimitResponseMessageLimitIndicatorsGroup }

(***************************************************************************)
(* Limit Response Message Limit Indicators Groups                          *)
(***************************************************************************)

LimitResponseMessageLimitIndicatorsGroups ==
    [ blockLengthUint8                         : Sample(1),
      limitResponseMessageLimitIndicatorsGroup : SampleLists(OneLimitResponseMessageLimitIndicatorsGroup) ]

EncodeLimitResponseMessageLimitIndicatorsGroups(message) ==
    message.blockLengthUint8
        \o EncodeUIntBE(Len(message.limitResponseMessageLimitIndicatorsGroup), 1)
        \o EncodeLimitResponseMessageLimitIndicatorsGroupList(message.limitResponseMessageLimitIndicatorsGroup)

DecodeLimitResponseMessageLimitIndicatorsGroups(bytes) ==
    LET blockLengthUint8 == ReadBytes(bytes, 1) IN IF ~blockLengthUint8.ok THEN Fail ELSE
    LET numInGroupUint8 == ReadUIntBE(blockLengthUint8.rest, 1) IN IF ~numInGroupUint8.ok THEN Fail ELSE
    LET limitResponseMessageLimitIndicatorsGroup == ReadLimitResponseMessageLimitIndicatorsGroupList(numInGroupUint8.rest, numInGroupUint8.value) IN IF ~limitResponseMessageLimitIndicatorsGroup.ok THEN Fail ELSE
    Ok([ blockLengthUint8                         |-> blockLengthUint8.value,
         limitResponseMessageLimitIndicatorsGroup |-> limitResponseMessageLimitIndicatorsGroup.value ], limitResponseMessageLimitIndicatorsGroup.rest)

ZeroLimitResponseMessageLimitIndicatorsGroups ==
    [ blockLengthUint8                         |-> [i \in 1 .. 1 |-> 0],
      limitResponseMessageLimitIndicatorsGroup |-> << >> ]

(* Limit Response Message Limit Indicators Groups at zero, then each field in turn at the values it is checked at *)
CheckedLimitResponseMessageLimitIndicatorsGroups ==
    { ZeroLimitResponseMessageLimitIndicatorsGroups }
        \cup { [ZeroLimitResponseMessageLimitIndicatorsGroups EXCEPT !.blockLengthUint8 = one] : one \in Sample(1) }
        \cup { [ZeroLimitResponseMessageLimitIndicatorsGroups EXCEPT !.limitResponseMessageLimitIndicatorsGroup = one] : one \in SampleLists(OneLimitResponseMessageLimitIndicatorsGroup) }

(***************************************************************************)
(* Req Id                                                                  *)
(***************************************************************************)

ReqId2 ==
    [ reqIdData : SampleBytes ]

EncodeReqId2(message) ==
    EncodeUIntBE(Len(message.reqIdData), 1)
        \o message.reqIdData

DecodeReqId2(bytes) ==
    LET reqIdLength == ReadUIntBE(bytes, 1) IN IF ~reqIdLength.ok THEN Fail ELSE
    LET reqIdData == ReadBytes(reqIdLength.rest, reqIdLength.value) IN IF ~reqIdData.ok THEN Fail ELSE
    Ok([ reqIdData |-> reqIdData.value ], reqIdData.rest)

ZeroReqId2 ==
    [ reqIdData |-> << >> ]

(* Req Id at zero, then each field in turn at the values it is checked at *)
CheckedReqId2 ==
    { ZeroReqId2 }
        \cup { [ZeroReqId2 EXCEPT !.reqIdData = one] : one \in SampleBytes }

(***************************************************************************)
(* Limit Response Message                                                  *)
(***************************************************************************)

LimitResponseMessage ==
    [ limitResponseMessageLimitIndicatorsGroups : LimitResponseMessageLimitIndicatorsGroups,
      reqId                                     : ReqId2 ]

EncodeLimitResponseMessage(message) ==
    EncodeLimitResponseMessageLimitIndicatorsGroups(message.limitResponseMessageLimitIndicatorsGroups)
        \o EncodeReqId2(message.reqId)

DecodeLimitResponseMessage(bytes) ==
    LET limitResponseMessageLimitIndicatorsGroups == DecodeLimitResponseMessageLimitIndicatorsGroups(bytes) IN IF ~limitResponseMessageLimitIndicatorsGroups.ok THEN Fail ELSE
    LET reqId == DecodeReqId2(limitResponseMessageLimitIndicatorsGroups.rest) IN IF ~reqId.ok THEN Fail ELSE
    Ok([ limitResponseMessageLimitIndicatorsGroups |-> limitResponseMessageLimitIndicatorsGroups.value,
         reqId                                     |-> reqId.value ], reqId.rest)

ZeroLimitResponseMessage ==
    [ limitResponseMessageLimitIndicatorsGroups |-> ZeroLimitResponseMessageLimitIndicatorsGroups,
      reqId                                     |-> ZeroReqId2 ]

(* Limit Response Message at zero, then each field in turn at the values it is checked at *)
CheckedLimitResponseMessage ==
    { ZeroLimitResponseMessage }
        \cup { [ZeroLimitResponseMessage EXCEPT !.limitResponseMessageLimitIndicatorsGroups = one] : one \in CheckedLimitResponseMessageLimitIndicatorsGroups }
        \cup { [ZeroLimitResponseMessage EXCEPT !.reqId = one] : one \in CheckedReqId2 }

(***************************************************************************)
(* Instrument Req Id                                                       *)
(***************************************************************************)

InstrumentReqId ==
    [ instrumentReqIdData : SampleBytes ]

EncodeInstrumentReqId(message) ==
    EncodeUIntBE(Len(message.instrumentReqIdData), 1)
        \o message.instrumentReqIdData

DecodeInstrumentReqId(bytes) ==
    LET instrumentReqIdLength == ReadUIntBE(bytes, 1) IN IF ~instrumentReqIdLength.ok THEN Fail ELSE
    LET instrumentReqIdData == ReadBytes(instrumentReqIdLength.rest, instrumentReqIdLength.value) IN IF ~instrumentReqIdData.ok THEN Fail ELSE
    Ok([ instrumentReqIdData |-> instrumentReqIdData.value ], instrumentReqIdData.rest)

ZeroInstrumentReqId ==
    [ instrumentReqIdData |-> << >> ]

(* Instrument Req Id at zero, then each field in turn at the values it is checked at *)
CheckedInstrumentReqId ==
    { ZeroInstrumentReqId }
        \cup { [ZeroInstrumentReqId EXCEPT !.instrumentReqIdData = one] : one \in SampleBytes }

(***************************************************************************)
(* Symbol                                                                  *)
(***************************************************************************)

Symbol13 ==
    [ symbolData : SampleBytes ]

EncodeSymbol13(message) ==
    EncodeUIntBE(Len(message.symbolData), 1)
        \o message.symbolData

DecodeSymbol13(bytes) ==
    LET symbolLength == ReadUIntBE(bytes, 1) IN IF ~symbolLength.ok THEN Fail ELSE
    LET symbolData == ReadBytes(symbolLength.rest, symbolLength.value) IN IF ~symbolData.ok THEN Fail ELSE
    Ok([ symbolData |-> symbolData.value ], symbolData.rest)

ZeroSymbol13 ==
    [ symbolData |-> << >> ]

(* Symbol at zero, then each field in turn at the values it is checked at *)
CheckedSymbol13 ==
    { ZeroSymbol13 }
        \cup { [ZeroSymbol13 EXCEPT !.symbolData = one] : one \in SampleBytes }

(***************************************************************************)
(* Instrument List Request Message                                         *)
(***************************************************************************)

InstrumentListRequestMessage ==
    [ instrumentListRequestType : Sample(1),
      instrumentReqId           : InstrumentReqId,
      symbol                    : Symbol13 ]

EncodeInstrumentListRequestMessage(message) ==
    message.instrumentListRequestType
        \o EncodeInstrumentReqId(message.instrumentReqId)
        \o EncodeSymbol13(message.symbol)

DecodeInstrumentListRequestMessage(bytes) ==
    LET instrumentListRequestType == ReadBytes(bytes, 1) IN IF ~instrumentListRequestType.ok THEN Fail ELSE
    LET instrumentReqId == DecodeInstrumentReqId(instrumentListRequestType.rest) IN IF ~instrumentReqId.ok THEN Fail ELSE
    LET symbol == DecodeSymbol13(instrumentReqId.rest) IN IF ~symbol.ok THEN Fail ELSE
    Ok([ instrumentListRequestType |-> instrumentListRequestType.value,
         instrumentReqId           |-> instrumentReqId.value,
         symbol                    |-> symbol.value ], symbol.rest)

ZeroInstrumentListRequestMessage ==
    [ instrumentListRequestType |-> [i \in 1 .. 1 |-> 0],
      instrumentReqId           |-> ZeroInstrumentReqId,
      symbol                    |-> ZeroSymbol13 ]

(* Instrument List Request Message at zero, then each field in turn at the values it is checked at *)
CheckedInstrumentListRequestMessage ==
    { ZeroInstrumentListRequestMessage }
        \cup { [ZeroInstrumentListRequestMessage EXCEPT !.instrumentListRequestType = one] : one \in Sample(1) }
        \cup { [ZeroInstrumentListRequestMessage EXCEPT !.instrumentReqId = one] : one \in CheckedInstrumentReqId }
        \cup { [ZeroInstrumentListRequestMessage EXCEPT !.symbol = one] : one \in CheckedSymbol13 }

(***************************************************************************)
(* Symbol                                                                  *)
(***************************************************************************)

Symbol14 ==
    [ symbolData : SampleBytes ]

EncodeSymbol14(message) ==
    EncodeUIntBE(Len(message.symbolData), 1)
        \o message.symbolData

DecodeSymbol14(bytes) ==
    LET symbolLength == ReadUIntBE(bytes, 1) IN IF ~symbolLength.ok THEN Fail ELSE
    LET symbolData == ReadBytes(symbolLength.rest, symbolLength.value) IN IF ~symbolData.ok THEN Fail ELSE
    Ok([ symbolData |-> symbolData.value ], symbolData.rest)

ZeroSymbol14 ==
    [ symbolData |-> << >> ]

(* Symbol at zero, then each field in turn at the values it is checked at *)
CheckedSymbol14 ==
    { ZeroSymbol14 }
        \cup { [ZeroSymbol14 EXCEPT !.symbolData = one] : one \in SampleBytes }

(***************************************************************************)
(* Currency                                                                *)
(***************************************************************************)

Currency ==
    [ currencyData : SampleBytes ]

EncodeCurrency(message) ==
    EncodeUIntBE(Len(message.currencyData), 1)
        \o message.currencyData

DecodeCurrency(bytes) ==
    LET currencyLength == ReadUIntBE(bytes, 1) IN IF ~currencyLength.ok THEN Fail ELSE
    LET currencyData == ReadBytes(currencyLength.rest, currencyLength.value) IN IF ~currencyData.ok THEN Fail ELSE
    Ok([ currencyData |-> currencyData.value ], currencyData.rest)

ZeroCurrency ==
    [ currencyData |-> << >> ]

(* Currency at zero, then each field in turn at the values it is checked at *)
CheckedCurrency ==
    { ZeroCurrency }
        \cup { [ZeroCurrency EXCEPT !.currencyData = one] : one \in SampleBytes }

(***************************************************************************)
(* Instrument List Message Related Sym Group                               *)
(***************************************************************************)

InstrumentListMessageRelatedSymGroup ==
    [ priceExponent         : Sample(1),
      qtyExponent           : Sample(1),
      minTradeVol           : Sample(8),
      maxTradeVol           : Sample(8),
      minQtyIncrement       : Sample(8),
      marketMinTradeVol     : Sample(8),
      marketMaxTradeVol     : Sample(8),
      marketMinQtyIncrement : Sample(8),
      startPriceRange       : Sample(8),
      endPriceRange         : Sample(8),
      minPriceIncrement     : Sample(8),
      symbol                : Symbol14,
      currency              : Currency ]

EncodeInstrumentListMessageRelatedSymGroup(message) ==
    message.priceExponent
        \o message.qtyExponent
        \o message.minTradeVol
        \o message.maxTradeVol
        \o message.minQtyIncrement
        \o message.marketMinTradeVol
        \o message.marketMaxTradeVol
        \o message.marketMinQtyIncrement
        \o message.startPriceRange
        \o message.endPriceRange
        \o message.minPriceIncrement
        \o EncodeSymbol14(message.symbol)
        \o EncodeCurrency(message.currency)

DecodeInstrumentListMessageRelatedSymGroup(bytes) ==
    LET priceExponent == ReadBytes(bytes, 1) IN IF ~priceExponent.ok THEN Fail ELSE
    LET qtyExponent == ReadBytes(priceExponent.rest, 1) IN IF ~qtyExponent.ok THEN Fail ELSE
    LET minTradeVol == ReadBytes(qtyExponent.rest, 8) IN IF ~minTradeVol.ok THEN Fail ELSE
    LET maxTradeVol == ReadBytes(minTradeVol.rest, 8) IN IF ~maxTradeVol.ok THEN Fail ELSE
    LET minQtyIncrement == ReadBytes(maxTradeVol.rest, 8) IN IF ~minQtyIncrement.ok THEN Fail ELSE
    LET marketMinTradeVol == ReadBytes(minQtyIncrement.rest, 8) IN IF ~marketMinTradeVol.ok THEN Fail ELSE
    LET marketMaxTradeVol == ReadBytes(marketMinTradeVol.rest, 8) IN IF ~marketMaxTradeVol.ok THEN Fail ELSE
    LET marketMinQtyIncrement == ReadBytes(marketMaxTradeVol.rest, 8) IN IF ~marketMinQtyIncrement.ok THEN Fail ELSE
    LET startPriceRange == ReadBytes(marketMinQtyIncrement.rest, 8) IN IF ~startPriceRange.ok THEN Fail ELSE
    LET endPriceRange == ReadBytes(startPriceRange.rest, 8) IN IF ~endPriceRange.ok THEN Fail ELSE
    LET minPriceIncrement == ReadBytes(endPriceRange.rest, 8) IN IF ~minPriceIncrement.ok THEN Fail ELSE
    LET symbol == DecodeSymbol14(minPriceIncrement.rest) IN IF ~symbol.ok THEN Fail ELSE
    LET currency == DecodeCurrency(symbol.rest) IN IF ~currency.ok THEN Fail ELSE
    Ok([ priceExponent         |-> priceExponent.value,
         qtyExponent           |-> qtyExponent.value,
         minTradeVol           |-> minTradeVol.value,
         maxTradeVol           |-> maxTradeVol.value,
         minQtyIncrement       |-> minQtyIncrement.value,
         marketMinTradeVol     |-> marketMinTradeVol.value,
         marketMaxTradeVol     |-> marketMaxTradeVol.value,
         marketMinQtyIncrement |-> marketMinQtyIncrement.value,
         startPriceRange       |-> startPriceRange.value,
         endPriceRange         |-> endPriceRange.value,
         minPriceIncrement     |-> minPriceIncrement.value,
         symbol                |-> symbol.value,
         currency              |-> currency.value ], currency.rest)

ZeroInstrumentListMessageRelatedSymGroup ==
    [ priceExponent         |-> [i \in 1 .. 1 |-> 0],
      qtyExponent           |-> [i \in 1 .. 1 |-> 0],
      minTradeVol           |-> [i \in 1 .. 8 |-> 0],
      maxTradeVol           |-> [i \in 1 .. 8 |-> 0],
      minQtyIncrement       |-> [i \in 1 .. 8 |-> 0],
      marketMinTradeVol     |-> [i \in 1 .. 8 |-> 0],
      marketMaxTradeVol     |-> [i \in 1 .. 8 |-> 0],
      marketMinQtyIncrement |-> [i \in 1 .. 8 |-> 0],
      startPriceRange       |-> [i \in 1 .. 8 |-> 0],
      endPriceRange         |-> [i \in 1 .. 8 |-> 0],
      minPriceIncrement     |-> [i \in 1 .. 8 |-> 0],
      symbol                |-> ZeroSymbol14,
      currency              |-> ZeroCurrency ]

(* Instrument List Message Related Sym Group at zero, then each field in turn at the values it is checked at *)
CheckedInstrumentListMessageRelatedSymGroup ==
    { ZeroInstrumentListMessageRelatedSymGroup }
        \cup { [ZeroInstrumentListMessageRelatedSymGroup EXCEPT !.priceExponent = one] : one \in Sample(1) }
        \cup { [ZeroInstrumentListMessageRelatedSymGroup EXCEPT !.qtyExponent = one] : one \in Sample(1) }
        \cup { [ZeroInstrumentListMessageRelatedSymGroup EXCEPT !.minTradeVol = one] : one \in Sample(8) }
        \cup { [ZeroInstrumentListMessageRelatedSymGroup EXCEPT !.maxTradeVol = one] : one \in Sample(8) }
        \cup { [ZeroInstrumentListMessageRelatedSymGroup EXCEPT !.minQtyIncrement = one] : one \in Sample(8) }
        \cup { [ZeroInstrumentListMessageRelatedSymGroup EXCEPT !.marketMinTradeVol = one] : one \in Sample(8) }
        \cup { [ZeroInstrumentListMessageRelatedSymGroup EXCEPT !.marketMaxTradeVol = one] : one \in Sample(8) }
        \cup { [ZeroInstrumentListMessageRelatedSymGroup EXCEPT !.marketMinQtyIncrement = one] : one \in Sample(8) }
        \cup { [ZeroInstrumentListMessageRelatedSymGroup EXCEPT !.startPriceRange = one] : one \in Sample(8) }
        \cup { [ZeroInstrumentListMessageRelatedSymGroup EXCEPT !.endPriceRange = one] : one \in Sample(8) }
        \cup { [ZeroInstrumentListMessageRelatedSymGroup EXCEPT !.minPriceIncrement = one] : one \in Sample(8) }
        \cup { [ZeroInstrumentListMessageRelatedSymGroup EXCEPT !.symbol = one] : one \in CheckedSymbol14 }
        \cup { [ZeroInstrumentListMessageRelatedSymGroup EXCEPT !.currency = one] : one \in CheckedCurrency }

(* A run of Instrument List Message Related Sym Group, written one after another *)
RECURSIVE EncodeInstrumentListMessageRelatedSymGroupList(_)
EncodeInstrumentListMessageRelatedSymGroupList(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeInstrumentListMessageRelatedSymGroup(Head(messages)) \o EncodeInstrumentListMessageRelatedSymGroupList(Tail(messages))

(* As many Instrument List Message Related Sym Group as the field that counts them says *)
RECURSIVE ReadInstrumentListMessageRelatedSymGroupList(_, _)
ReadInstrumentListMessageRelatedSymGroupList(bytes, count) ==
    IF count = 0
    THEN Ok(<< >>, bytes)
    ELSE LET one == DecodeInstrumentListMessageRelatedSymGroup(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadInstrumentListMessageRelatedSymGroupList(one.rest, count - 1)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Instrument List Message Related Sym Group of each kind, for the lists that carry them *)
OneInstrumentListMessageRelatedSymGroup == { ZeroInstrumentListMessageRelatedSymGroup }

(***************************************************************************)
(* Instrument List Message Related Sym Groups                              *)
(***************************************************************************)

InstrumentListMessageRelatedSymGroups ==
    [ blockLengthUint16                    : Sample(2),
      instrumentListMessageRelatedSymGroup : SampleLists(OneInstrumentListMessageRelatedSymGroup) ]

EncodeInstrumentListMessageRelatedSymGroups(message) ==
    message.blockLengthUint16
        \o EncodeUIntLE(Len(message.instrumentListMessageRelatedSymGroup), 2)
        \o EncodeInstrumentListMessageRelatedSymGroupList(message.instrumentListMessageRelatedSymGroup)

DecodeInstrumentListMessageRelatedSymGroups(bytes) ==
    LET blockLengthUint16 == ReadBytes(bytes, 2) IN IF ~blockLengthUint16.ok THEN Fail ELSE
    LET numInGroupUint16 == ReadUIntLE(blockLengthUint16.rest, 2) IN IF ~numInGroupUint16.ok THEN Fail ELSE
    LET instrumentListMessageRelatedSymGroup == ReadInstrumentListMessageRelatedSymGroupList(numInGroupUint16.rest, numInGroupUint16.value) IN IF ~instrumentListMessageRelatedSymGroup.ok THEN Fail ELSE
    Ok([ blockLengthUint16                    |-> blockLengthUint16.value,
         instrumentListMessageRelatedSymGroup |-> instrumentListMessageRelatedSymGroup.value ], instrumentListMessageRelatedSymGroup.rest)

ZeroInstrumentListMessageRelatedSymGroups ==
    [ blockLengthUint16                    |-> [i \in 1 .. 2 |-> 0],
      instrumentListMessageRelatedSymGroup |-> << >> ]

(* Instrument List Message Related Sym Groups at zero, then each field in turn at the values it is checked at *)
CheckedInstrumentListMessageRelatedSymGroups ==
    { ZeroInstrumentListMessageRelatedSymGroups }
        \cup { [ZeroInstrumentListMessageRelatedSymGroups EXCEPT !.blockLengthUint16 = one] : one \in Sample(2) }
        \cup { [ZeroInstrumentListMessageRelatedSymGroups EXCEPT !.instrumentListMessageRelatedSymGroup = one] : one \in SampleLists(OneInstrumentListMessageRelatedSymGroup) }

(***************************************************************************)
(* Instrument Req Id                                                       *)
(***************************************************************************)

InstrumentReqId2 ==
    [ instrumentReqIdData : SampleBytes ]

EncodeInstrumentReqId2(message) ==
    EncodeUIntBE(Len(message.instrumentReqIdData), 1)
        \o message.instrumentReqIdData

DecodeInstrumentReqId2(bytes) ==
    LET instrumentReqIdLength == ReadUIntBE(bytes, 1) IN IF ~instrumentReqIdLength.ok THEN Fail ELSE
    LET instrumentReqIdData == ReadBytes(instrumentReqIdLength.rest, instrumentReqIdLength.value) IN IF ~instrumentReqIdData.ok THEN Fail ELSE
    Ok([ instrumentReqIdData |-> instrumentReqIdData.value ], instrumentReqIdData.rest)

ZeroInstrumentReqId2 ==
    [ instrumentReqIdData |-> << >> ]

(* Instrument Req Id at zero, then each field in turn at the values it is checked at *)
CheckedInstrumentReqId2 ==
    { ZeroInstrumentReqId2 }
        \cup { [ZeroInstrumentReqId2 EXCEPT !.instrumentReqIdData = one] : one \in SampleBytes }

(***************************************************************************)
(* Instrument List Message                                                 *)
(***************************************************************************)

InstrumentListMessage ==
    [ instrumentListMessageRelatedSymGroups : InstrumentListMessageRelatedSymGroups,
      instrumentReqId                       : InstrumentReqId2 ]

EncodeInstrumentListMessage(message) ==
    EncodeInstrumentListMessageRelatedSymGroups(message.instrumentListMessageRelatedSymGroups)
        \o EncodeInstrumentReqId2(message.instrumentReqId)

DecodeInstrumentListMessage(bytes) ==
    LET instrumentListMessageRelatedSymGroups == DecodeInstrumentListMessageRelatedSymGroups(bytes) IN IF ~instrumentListMessageRelatedSymGroups.ok THEN Fail ELSE
    LET instrumentReqId == DecodeInstrumentReqId2(instrumentListMessageRelatedSymGroups.rest) IN IF ~instrumentReqId.ok THEN Fail ELSE
    Ok([ instrumentListMessageRelatedSymGroups |-> instrumentListMessageRelatedSymGroups.value,
         instrumentReqId                       |-> instrumentReqId.value ], instrumentReqId.rest)

ZeroInstrumentListMessage ==
    [ instrumentListMessageRelatedSymGroups |-> ZeroInstrumentListMessageRelatedSymGroups,
      instrumentReqId                       |-> ZeroInstrumentReqId2 ]

(* Instrument List Message at zero, then each field in turn at the values it is checked at *)
CheckedInstrumentListMessage ==
    { ZeroInstrumentListMessage }
        \cup { [ZeroInstrumentListMessage EXCEPT !.instrumentListMessageRelatedSymGroups = one] : one \in CheckedInstrumentListMessageRelatedSymGroups }
        \cup { [ZeroInstrumentListMessage EXCEPT !.instrumentReqId = one] : one \in CheckedInstrumentReqId2 }

(***************************************************************************)
(* Symbol                                                                  *)
(***************************************************************************)

Symbol15 ==
    [ symbolData : SampleBytes ]

EncodeSymbol15(message) ==
    EncodeUIntBE(Len(message.symbolData), 1)
        \o message.symbolData

DecodeSymbol15(bytes) ==
    LET symbolLength == ReadUIntBE(bytes, 1) IN IF ~symbolLength.ok THEN Fail ELSE
    LET symbolData == ReadBytes(symbolLength.rest, symbolLength.value) IN IF ~symbolData.ok THEN Fail ELSE
    Ok([ symbolData |-> symbolData.value ], symbolData.rest)

ZeroSymbol15 ==
    [ symbolData |-> << >> ]

(* Symbol at zero, then each field in turn at the values it is checked at *)
CheckedSymbol15 ==
    { ZeroSymbol15 }
        \cup { [ZeroSymbol15 EXCEPT !.symbolData = one] : one \in SampleBytes }

(***************************************************************************)
(* Market Data Request Message Related Sym Group                           *)
(***************************************************************************)

MarketDataRequestMessageRelatedSymGroup ==
    [ symbol : Symbol15 ]

EncodeMarketDataRequestMessageRelatedSymGroup(message) ==
    EncodeSymbol15(message.symbol)

DecodeMarketDataRequestMessageRelatedSymGroup(bytes) ==
    LET symbol == DecodeSymbol15(bytes) IN IF ~symbol.ok THEN Fail ELSE
    Ok([ symbol |-> symbol.value ], symbol.rest)

ZeroMarketDataRequestMessageRelatedSymGroup ==
    [ symbol |-> ZeroSymbol15 ]

(* Market Data Request Message Related Sym Group at zero, then each field in turn at the values it is checked at *)
CheckedMarketDataRequestMessageRelatedSymGroup ==
    { ZeroMarketDataRequestMessageRelatedSymGroup }
        \cup { [ZeroMarketDataRequestMessageRelatedSymGroup EXCEPT !.symbol = one] : one \in CheckedSymbol15 }

(* A run of Market Data Request Message Related Sym Group, written one after another *)
RECURSIVE EncodeMarketDataRequestMessageRelatedSymGroupList(_)
EncodeMarketDataRequestMessageRelatedSymGroupList(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeMarketDataRequestMessageRelatedSymGroup(Head(messages)) \o EncodeMarketDataRequestMessageRelatedSymGroupList(Tail(messages))

(* As many Market Data Request Message Related Sym Group as the field that counts them says *)
RECURSIVE ReadMarketDataRequestMessageRelatedSymGroupList(_, _)
ReadMarketDataRequestMessageRelatedSymGroupList(bytes, count) ==
    IF count = 0
    THEN Ok(<< >>, bytes)
    ELSE LET one == DecodeMarketDataRequestMessageRelatedSymGroup(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadMarketDataRequestMessageRelatedSymGroupList(one.rest, count - 1)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Market Data Request Message Related Sym Group of each kind, for the lists that carry them *)
OneMarketDataRequestMessageRelatedSymGroup == { ZeroMarketDataRequestMessageRelatedSymGroup }

(***************************************************************************)
(* Market Data Request Message Related Sym Groups                          *)
(***************************************************************************)

MarketDataRequestMessageRelatedSymGroups ==
    [ blockLengthUint16                       : Sample(2),
      marketDataRequestMessageRelatedSymGroup : SampleLists(OneMarketDataRequestMessageRelatedSymGroup) ]

EncodeMarketDataRequestMessageRelatedSymGroups(message) ==
    message.blockLengthUint16
        \o EncodeUIntLE(Len(message.marketDataRequestMessageRelatedSymGroup), 2)
        \o EncodeMarketDataRequestMessageRelatedSymGroupList(message.marketDataRequestMessageRelatedSymGroup)

DecodeMarketDataRequestMessageRelatedSymGroups(bytes) ==
    LET blockLengthUint16 == ReadBytes(bytes, 2) IN IF ~blockLengthUint16.ok THEN Fail ELSE
    LET numInGroupUint16 == ReadUIntLE(blockLengthUint16.rest, 2) IN IF ~numInGroupUint16.ok THEN Fail ELSE
    LET marketDataRequestMessageRelatedSymGroup == ReadMarketDataRequestMessageRelatedSymGroupList(numInGroupUint16.rest, numInGroupUint16.value) IN IF ~marketDataRequestMessageRelatedSymGroup.ok THEN Fail ELSE
    Ok([ blockLengthUint16                       |-> blockLengthUint16.value,
         marketDataRequestMessageRelatedSymGroup |-> marketDataRequestMessageRelatedSymGroup.value ], marketDataRequestMessageRelatedSymGroup.rest)

ZeroMarketDataRequestMessageRelatedSymGroups ==
    [ blockLengthUint16                       |-> [i \in 1 .. 2 |-> 0],
      marketDataRequestMessageRelatedSymGroup |-> << >> ]

(* Market Data Request Message Related Sym Groups at zero, then each field in turn at the values it is checked at *)
CheckedMarketDataRequestMessageRelatedSymGroups ==
    { ZeroMarketDataRequestMessageRelatedSymGroups }
        \cup { [ZeroMarketDataRequestMessageRelatedSymGroups EXCEPT !.blockLengthUint16 = one] : one \in Sample(2) }
        \cup { [ZeroMarketDataRequestMessageRelatedSymGroups EXCEPT !.marketDataRequestMessageRelatedSymGroup = one] : one \in SampleLists(OneMarketDataRequestMessageRelatedSymGroup) }

(***************************************************************************)
(* Market Data Request Message M D Entry Types Group: 1 bytes              *)
(***************************************************************************)

MarketDataRequestMessageMDEntryTypesGroup ==
    [ mdEntryType : Sample(1) ]

EncodeMarketDataRequestMessageMDEntryTypesGroup(message) ==
    message.mdEntryType

DecodeMarketDataRequestMessageMDEntryTypesGroup(bytes) ==
    LET mdEntryType == ReadBytes(bytes, 1) IN IF ~mdEntryType.ok THEN Fail ELSE
    Ok([ mdEntryType |-> mdEntryType.value ], mdEntryType.rest)

ZeroMarketDataRequestMessageMDEntryTypesGroup ==
    [ mdEntryType |-> [i \in 1 .. 1 |-> 0] ]

(* Market Data Request Message M D Entry Types Group at zero, then each field in turn at the values it is checked at *)
CheckedMarketDataRequestMessageMDEntryTypesGroup ==
    { ZeroMarketDataRequestMessageMDEntryTypesGroup }
        \cup { [ZeroMarketDataRequestMessageMDEntryTypesGroup EXCEPT !.mdEntryType = one] : one \in Sample(1) }

(* A run of Market Data Request Message M D Entry Types Group, written one after another *)
RECURSIVE EncodeMarketDataRequestMessageMDEntryTypesGroupList(_)
EncodeMarketDataRequestMessageMDEntryTypesGroupList(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeMarketDataRequestMessageMDEntryTypesGroup(Head(messages)) \o EncodeMarketDataRequestMessageMDEntryTypesGroupList(Tail(messages))

(* As many Market Data Request Message M D Entry Types Group as the field that counts them says *)
RECURSIVE ReadMarketDataRequestMessageMDEntryTypesGroupList(_, _)
ReadMarketDataRequestMessageMDEntryTypesGroupList(bytes, count) ==
    IF count = 0
    THEN Ok(<< >>, bytes)
    ELSE LET one == DecodeMarketDataRequestMessageMDEntryTypesGroup(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadMarketDataRequestMessageMDEntryTypesGroupList(one.rest, count - 1)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Market Data Request Message M D Entry Types Group of each kind, for the lists that carry them *)
OneMarketDataRequestMessageMDEntryTypesGroup == { ZeroMarketDataRequestMessageMDEntryTypesGroup }

(***************************************************************************)
(* Market Data Request Message M D Entry Types Groups                      *)
(***************************************************************************)

MarketDataRequestMessageMDEntryTypesGroups ==
    [ blockLengthUint8                          : Sample(1),
      marketDataRequestMessageMDEntryTypesGroup : SampleLists(OneMarketDataRequestMessageMDEntryTypesGroup) ]

EncodeMarketDataRequestMessageMDEntryTypesGroups(message) ==
    message.blockLengthUint8
        \o EncodeUIntBE(Len(message.marketDataRequestMessageMDEntryTypesGroup), 1)
        \o EncodeMarketDataRequestMessageMDEntryTypesGroupList(message.marketDataRequestMessageMDEntryTypesGroup)

DecodeMarketDataRequestMessageMDEntryTypesGroups(bytes) ==
    LET blockLengthUint8 == ReadBytes(bytes, 1) IN IF ~blockLengthUint8.ok THEN Fail ELSE
    LET numInGroupUint8 == ReadUIntBE(blockLengthUint8.rest, 1) IN IF ~numInGroupUint8.ok THEN Fail ELSE
    LET marketDataRequestMessageMDEntryTypesGroup == ReadMarketDataRequestMessageMDEntryTypesGroupList(numInGroupUint8.rest, numInGroupUint8.value) IN IF ~marketDataRequestMessageMDEntryTypesGroup.ok THEN Fail ELSE
    Ok([ blockLengthUint8                          |-> blockLengthUint8.value,
         marketDataRequestMessageMDEntryTypesGroup |-> marketDataRequestMessageMDEntryTypesGroup.value ], marketDataRequestMessageMDEntryTypesGroup.rest)

ZeroMarketDataRequestMessageMDEntryTypesGroups ==
    [ blockLengthUint8                          |-> [i \in 1 .. 1 |-> 0],
      marketDataRequestMessageMDEntryTypesGroup |-> << >> ]

(* Market Data Request Message M D Entry Types Groups at zero, then each field in turn at the values it is checked at *)
CheckedMarketDataRequestMessageMDEntryTypesGroups ==
    { ZeroMarketDataRequestMessageMDEntryTypesGroups }
        \cup { [ZeroMarketDataRequestMessageMDEntryTypesGroups EXCEPT !.blockLengthUint8 = one] : one \in Sample(1) }
        \cup { [ZeroMarketDataRequestMessageMDEntryTypesGroups EXCEPT !.marketDataRequestMessageMDEntryTypesGroup = one] : one \in SampleLists(OneMarketDataRequestMessageMDEntryTypesGroup) }

(***************************************************************************)
(* Md Req Id                                                               *)
(***************************************************************************)

MdReqId ==
    [ mdReqIdData : SampleBytes ]

EncodeMdReqId(message) ==
    EncodeUIntBE(Len(message.mdReqIdData), 1)
        \o message.mdReqIdData

DecodeMdReqId(bytes) ==
    LET mdReqIdLength == ReadUIntBE(bytes, 1) IN IF ~mdReqIdLength.ok THEN Fail ELSE
    LET mdReqIdData == ReadBytes(mdReqIdLength.rest, mdReqIdLength.value) IN IF ~mdReqIdData.ok THEN Fail ELSE
    Ok([ mdReqIdData |-> mdReqIdData.value ], mdReqIdData.rest)

ZeroMdReqId ==
    [ mdReqIdData |-> << >> ]

(* Md Req Id at zero, then each field in turn at the values it is checked at *)
CheckedMdReqId ==
    { ZeroMdReqId }
        \cup { [ZeroMdReqId EXCEPT !.mdReqIdData = one] : one \in SampleBytes }

(***************************************************************************)
(* Market Data Request Message                                             *)
(***************************************************************************)

MarketDataRequestMessage ==
    [ subscriptionRequestType                    : Sample(1),
      marketDepth                                : Sample(2),
      aggregatedBook                             : Sample(1),
      marketDataRequestMessageRelatedSymGroups   : MarketDataRequestMessageRelatedSymGroups,
      marketDataRequestMessageMDEntryTypesGroups : MarketDataRequestMessageMDEntryTypesGroups,
      mdReqId                                    : MdReqId ]

EncodeMarketDataRequestMessage(message) ==
    message.subscriptionRequestType
        \o message.marketDepth
        \o message.aggregatedBook
        \o EncodeMarketDataRequestMessageRelatedSymGroups(message.marketDataRequestMessageRelatedSymGroups)
        \o EncodeMarketDataRequestMessageMDEntryTypesGroups(message.marketDataRequestMessageMDEntryTypesGroups)
        \o EncodeMdReqId(message.mdReqId)

DecodeMarketDataRequestMessage(bytes) ==
    LET subscriptionRequestType == ReadBytes(bytes, 1) IN IF ~subscriptionRequestType.ok THEN Fail ELSE
    LET marketDepth == ReadBytes(subscriptionRequestType.rest, 2) IN IF ~marketDepth.ok THEN Fail ELSE
    LET aggregatedBook == ReadBytes(marketDepth.rest, 1) IN IF ~aggregatedBook.ok THEN Fail ELSE
    LET marketDataRequestMessageRelatedSymGroups == DecodeMarketDataRequestMessageRelatedSymGroups(aggregatedBook.rest) IN IF ~marketDataRequestMessageRelatedSymGroups.ok THEN Fail ELSE
    LET marketDataRequestMessageMDEntryTypesGroups == DecodeMarketDataRequestMessageMDEntryTypesGroups(marketDataRequestMessageRelatedSymGroups.rest) IN IF ~marketDataRequestMessageMDEntryTypesGroups.ok THEN Fail ELSE
    LET mdReqId == DecodeMdReqId(marketDataRequestMessageMDEntryTypesGroups.rest) IN IF ~mdReqId.ok THEN Fail ELSE
    Ok([ subscriptionRequestType                    |-> subscriptionRequestType.value,
         marketDepth                                |-> marketDepth.value,
         aggregatedBook                             |-> aggregatedBook.value,
         marketDataRequestMessageRelatedSymGroups   |-> marketDataRequestMessageRelatedSymGroups.value,
         marketDataRequestMessageMDEntryTypesGroups |-> marketDataRequestMessageMDEntryTypesGroups.value,
         mdReqId                                    |-> mdReqId.value ], mdReqId.rest)

ZeroMarketDataRequestMessage ==
    [ subscriptionRequestType                    |-> [i \in 1 .. 1 |-> 0],
      marketDepth                                |-> [i \in 1 .. 2 |-> 0],
      aggregatedBook                             |-> [i \in 1 .. 1 |-> 0],
      marketDataRequestMessageRelatedSymGroups   |-> ZeroMarketDataRequestMessageRelatedSymGroups,
      marketDataRequestMessageMDEntryTypesGroups |-> ZeroMarketDataRequestMessageMDEntryTypesGroups,
      mdReqId                                    |-> ZeroMdReqId ]

(* Market Data Request Message at zero, then each field in turn at the values it is checked at *)
CheckedMarketDataRequestMessage ==
    { ZeroMarketDataRequestMessage }
        \cup { [ZeroMarketDataRequestMessage EXCEPT !.subscriptionRequestType = one] : one \in Sample(1) }
        \cup { [ZeroMarketDataRequestMessage EXCEPT !.marketDepth = one] : one \in Sample(2) }
        \cup { [ZeroMarketDataRequestMessage EXCEPT !.aggregatedBook = one] : one \in Sample(1) }
        \cup { [ZeroMarketDataRequestMessage EXCEPT !.marketDataRequestMessageRelatedSymGroups = one] : one \in CheckedMarketDataRequestMessageRelatedSymGroups }
        \cup { [ZeroMarketDataRequestMessage EXCEPT !.marketDataRequestMessageMDEntryTypesGroups = one] : one \in CheckedMarketDataRequestMessageMDEntryTypesGroups }
        \cup { [ZeroMarketDataRequestMessage EXCEPT !.mdReqId = one] : one \in CheckedMdReqId }

(***************************************************************************)
(* Md Req Id                                                               *)
(***************************************************************************)

MdReqId2 ==
    [ mdReqIdData : SampleBytes ]

EncodeMdReqId2(message) ==
    EncodeUIntBE(Len(message.mdReqIdData), 1)
        \o message.mdReqIdData

DecodeMdReqId2(bytes) ==
    LET mdReqIdLength == ReadUIntBE(bytes, 1) IN IF ~mdReqIdLength.ok THEN Fail ELSE
    LET mdReqIdData == ReadBytes(mdReqIdLength.rest, mdReqIdLength.value) IN IF ~mdReqIdData.ok THEN Fail ELSE
    Ok([ mdReqIdData |-> mdReqIdData.value ], mdReqIdData.rest)

ZeroMdReqId2 ==
    [ mdReqIdData |-> << >> ]

(* Md Req Id at zero, then each field in turn at the values it is checked at *)
CheckedMdReqId2 ==
    { ZeroMdReqId2 }
        \cup { [ZeroMdReqId2 EXCEPT !.mdReqIdData = one] : one \in SampleBytes }

(***************************************************************************)
(* Text                                                                    *)
(***************************************************************************)

Text3 ==
    [ textData : SampleBytes ]

EncodeText3(message) ==
    EncodeUIntLE(Len(message.textData), 2)
        \o message.textData

DecodeText3(bytes) ==
    LET textLength == ReadUIntLE(bytes, 2) IN IF ~textLength.ok THEN Fail ELSE
    LET textData == ReadBytes(textLength.rest, textLength.value) IN IF ~textData.ok THEN Fail ELSE
    Ok([ textData |-> textData.value ], textData.rest)

ZeroText3 ==
    [ textData |-> << >> ]

(* Text at zero, then each field in turn at the values it is checked at *)
CheckedText3 ==
    { ZeroText3 }
        \cup { [ZeroText3 EXCEPT !.textData = one] : one \in SampleBytes }

(***************************************************************************)
(* Market Data Request Reject Message                                      *)
(***************************************************************************)

MarketDataRequestRejectMessage ==
    [ mdReqRejReason    : Sample(1),
      errorCodeOptional : Sample(4),
      mdReqId           : MdReqId2,
      text              : Text3 ]

EncodeMarketDataRequestRejectMessage(message) ==
    message.mdReqRejReason
        \o message.errorCodeOptional
        \o EncodeMdReqId2(message.mdReqId)
        \o EncodeText3(message.text)

DecodeMarketDataRequestRejectMessage(bytes) ==
    LET mdReqRejReason == ReadBytes(bytes, 1) IN IF ~mdReqRejReason.ok THEN Fail ELSE
    LET errorCodeOptional == ReadBytes(mdReqRejReason.rest, 4) IN IF ~errorCodeOptional.ok THEN Fail ELSE
    LET mdReqId == DecodeMdReqId2(errorCodeOptional.rest) IN IF ~mdReqId.ok THEN Fail ELSE
    LET text == DecodeText3(mdReqId.rest) IN IF ~text.ok THEN Fail ELSE
    Ok([ mdReqRejReason    |-> mdReqRejReason.value,
         errorCodeOptional |-> errorCodeOptional.value,
         mdReqId           |-> mdReqId.value,
         text              |-> text.value ], text.rest)

ZeroMarketDataRequestRejectMessage ==
    [ mdReqRejReason    |-> [i \in 1 .. 1 |-> 0],
      errorCodeOptional |-> [i \in 1 .. 4 |-> 0],
      mdReqId           |-> ZeroMdReqId2,
      text              |-> ZeroText3 ]

(* Market Data Request Reject Message at zero, then each field in turn at the values it is checked at *)
CheckedMarketDataRequestRejectMessage ==
    { ZeroMarketDataRequestRejectMessage }
        \cup { [ZeroMarketDataRequestRejectMessage EXCEPT !.mdReqRejReason = one] : one \in Sample(1) }
        \cup { [ZeroMarketDataRequestRejectMessage EXCEPT !.errorCodeOptional = one] : one \in Sample(4) }
        \cup { [ZeroMarketDataRequestRejectMessage EXCEPT !.mdReqId = one] : one \in CheckedMdReqId2 }
        \cup { [ZeroMarketDataRequestRejectMessage EXCEPT !.text = one] : one \in CheckedText3 }

(***************************************************************************)
(* Market Data Snapshot Message M D Entries Bids Group: 16 bytes           *)
(***************************************************************************)

MarketDataSnapshotMessageMDEntriesBidsGroup ==
    [ mdEntryPx   : Sample(8),
      mdEntrySize : Sample(8) ]

EncodeMarketDataSnapshotMessageMDEntriesBidsGroup(message) ==
    message.mdEntryPx
        \o message.mdEntrySize

DecodeMarketDataSnapshotMessageMDEntriesBidsGroup(bytes) ==
    LET mdEntryPx == ReadBytes(bytes, 8) IN IF ~mdEntryPx.ok THEN Fail ELSE
    LET mdEntrySize == ReadBytes(mdEntryPx.rest, 8) IN IF ~mdEntrySize.ok THEN Fail ELSE
    Ok([ mdEntryPx   |-> mdEntryPx.value,
         mdEntrySize |-> mdEntrySize.value ], mdEntrySize.rest)

ZeroMarketDataSnapshotMessageMDEntriesBidsGroup ==
    [ mdEntryPx   |-> [i \in 1 .. 8 |-> 0],
      mdEntrySize |-> [i \in 1 .. 8 |-> 0] ]

(* Market Data Snapshot Message M D Entries Bids Group at zero, then each field in turn at the values it is checked at *)
CheckedMarketDataSnapshotMessageMDEntriesBidsGroup ==
    { ZeroMarketDataSnapshotMessageMDEntriesBidsGroup }
        \cup { [ZeroMarketDataSnapshotMessageMDEntriesBidsGroup EXCEPT !.mdEntryPx = one] : one \in Sample(8) }
        \cup { [ZeroMarketDataSnapshotMessageMDEntriesBidsGroup EXCEPT !.mdEntrySize = one] : one \in Sample(8) }

(* A run of Market Data Snapshot Message M D Entries Bids Group, written one after another *)
RECURSIVE EncodeMarketDataSnapshotMessageMDEntriesBidsGroupList(_)
EncodeMarketDataSnapshotMessageMDEntriesBidsGroupList(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeMarketDataSnapshotMessageMDEntriesBidsGroup(Head(messages)) \o EncodeMarketDataSnapshotMessageMDEntriesBidsGroupList(Tail(messages))

(* As many Market Data Snapshot Message M D Entries Bids Group as the field that counts them says *)
RECURSIVE ReadMarketDataSnapshotMessageMDEntriesBidsGroupList(_, _)
ReadMarketDataSnapshotMessageMDEntriesBidsGroupList(bytes, count) ==
    IF count = 0
    THEN Ok(<< >>, bytes)
    ELSE LET one == DecodeMarketDataSnapshotMessageMDEntriesBidsGroup(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadMarketDataSnapshotMessageMDEntriesBidsGroupList(one.rest, count - 1)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Market Data Snapshot Message M D Entries Bids Group of each kind, for the lists that carry them *)
OneMarketDataSnapshotMessageMDEntriesBidsGroup == { ZeroMarketDataSnapshotMessageMDEntriesBidsGroup }

(***************************************************************************)
(* Market Data Snapshot Message M D Entries Bids Groups                    *)
(***************************************************************************)

MarketDataSnapshotMessageMDEntriesBidsGroups ==
    [ blockLengthUint8                            : Sample(1),
      marketDataSnapshotMessageMDEntriesBidsGroup : SampleLists(OneMarketDataSnapshotMessageMDEntriesBidsGroup) ]

EncodeMarketDataSnapshotMessageMDEntriesBidsGroups(message) ==
    message.blockLengthUint8
        \o EncodeUIntLE(Len(message.marketDataSnapshotMessageMDEntriesBidsGroup), 2)
        \o EncodeMarketDataSnapshotMessageMDEntriesBidsGroupList(message.marketDataSnapshotMessageMDEntriesBidsGroup)

DecodeMarketDataSnapshotMessageMDEntriesBidsGroups(bytes) ==
    LET blockLengthUint8 == ReadBytes(bytes, 1) IN IF ~blockLengthUint8.ok THEN Fail ELSE
    LET numInGroupUint16 == ReadUIntLE(blockLengthUint8.rest, 2) IN IF ~numInGroupUint16.ok THEN Fail ELSE
    LET marketDataSnapshotMessageMDEntriesBidsGroup == ReadMarketDataSnapshotMessageMDEntriesBidsGroupList(numInGroupUint16.rest, numInGroupUint16.value) IN IF ~marketDataSnapshotMessageMDEntriesBidsGroup.ok THEN Fail ELSE
    Ok([ blockLengthUint8                            |-> blockLengthUint8.value,
         marketDataSnapshotMessageMDEntriesBidsGroup |-> marketDataSnapshotMessageMDEntriesBidsGroup.value ], marketDataSnapshotMessageMDEntriesBidsGroup.rest)

ZeroMarketDataSnapshotMessageMDEntriesBidsGroups ==
    [ blockLengthUint8                            |-> [i \in 1 .. 1 |-> 0],
      marketDataSnapshotMessageMDEntriesBidsGroup |-> << >> ]

(* Market Data Snapshot Message M D Entries Bids Groups at zero, then each field in turn at the values it is checked at *)
CheckedMarketDataSnapshotMessageMDEntriesBidsGroups ==
    { ZeroMarketDataSnapshotMessageMDEntriesBidsGroups }
        \cup { [ZeroMarketDataSnapshotMessageMDEntriesBidsGroups EXCEPT !.blockLengthUint8 = one] : one \in Sample(1) }
        \cup { [ZeroMarketDataSnapshotMessageMDEntriesBidsGroups EXCEPT !.marketDataSnapshotMessageMDEntriesBidsGroup = one] : one \in SampleLists(OneMarketDataSnapshotMessageMDEntriesBidsGroup) }

(***************************************************************************)
(* Market Data Snapshot Message M D Entries Asks Group: 16 bytes           *)
(***************************************************************************)

MarketDataSnapshotMessageMDEntriesAsksGroup ==
    [ mdEntryPx   : Sample(8),
      mdEntrySize : Sample(8) ]

EncodeMarketDataSnapshotMessageMDEntriesAsksGroup(message) ==
    message.mdEntryPx
        \o message.mdEntrySize

DecodeMarketDataSnapshotMessageMDEntriesAsksGroup(bytes) ==
    LET mdEntryPx == ReadBytes(bytes, 8) IN IF ~mdEntryPx.ok THEN Fail ELSE
    LET mdEntrySize == ReadBytes(mdEntryPx.rest, 8) IN IF ~mdEntrySize.ok THEN Fail ELSE
    Ok([ mdEntryPx   |-> mdEntryPx.value,
         mdEntrySize |-> mdEntrySize.value ], mdEntrySize.rest)

ZeroMarketDataSnapshotMessageMDEntriesAsksGroup ==
    [ mdEntryPx   |-> [i \in 1 .. 8 |-> 0],
      mdEntrySize |-> [i \in 1 .. 8 |-> 0] ]

(* Market Data Snapshot Message M D Entries Asks Group at zero, then each field in turn at the values it is checked at *)
CheckedMarketDataSnapshotMessageMDEntriesAsksGroup ==
    { ZeroMarketDataSnapshotMessageMDEntriesAsksGroup }
        \cup { [ZeroMarketDataSnapshotMessageMDEntriesAsksGroup EXCEPT !.mdEntryPx = one] : one \in Sample(8) }
        \cup { [ZeroMarketDataSnapshotMessageMDEntriesAsksGroup EXCEPT !.mdEntrySize = one] : one \in Sample(8) }

(* A run of Market Data Snapshot Message M D Entries Asks Group, written one after another *)
RECURSIVE EncodeMarketDataSnapshotMessageMDEntriesAsksGroupList(_)
EncodeMarketDataSnapshotMessageMDEntriesAsksGroupList(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeMarketDataSnapshotMessageMDEntriesAsksGroup(Head(messages)) \o EncodeMarketDataSnapshotMessageMDEntriesAsksGroupList(Tail(messages))

(* As many Market Data Snapshot Message M D Entries Asks Group as the field that counts them says *)
RECURSIVE ReadMarketDataSnapshotMessageMDEntriesAsksGroupList(_, _)
ReadMarketDataSnapshotMessageMDEntriesAsksGroupList(bytes, count) ==
    IF count = 0
    THEN Ok(<< >>, bytes)
    ELSE LET one == DecodeMarketDataSnapshotMessageMDEntriesAsksGroup(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadMarketDataSnapshotMessageMDEntriesAsksGroupList(one.rest, count - 1)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Market Data Snapshot Message M D Entries Asks Group of each kind, for the lists that carry them *)
OneMarketDataSnapshotMessageMDEntriesAsksGroup == { ZeroMarketDataSnapshotMessageMDEntriesAsksGroup }

(***************************************************************************)
(* Market Data Snapshot Message M D Entries Asks Groups                    *)
(***************************************************************************)

MarketDataSnapshotMessageMDEntriesAsksGroups ==
    [ blockLengthUint8                            : Sample(1),
      marketDataSnapshotMessageMDEntriesAsksGroup : SampleLists(OneMarketDataSnapshotMessageMDEntriesAsksGroup) ]

EncodeMarketDataSnapshotMessageMDEntriesAsksGroups(message) ==
    message.blockLengthUint8
        \o EncodeUIntLE(Len(message.marketDataSnapshotMessageMDEntriesAsksGroup), 2)
        \o EncodeMarketDataSnapshotMessageMDEntriesAsksGroupList(message.marketDataSnapshotMessageMDEntriesAsksGroup)

DecodeMarketDataSnapshotMessageMDEntriesAsksGroups(bytes) ==
    LET blockLengthUint8 == ReadBytes(bytes, 1) IN IF ~blockLengthUint8.ok THEN Fail ELSE
    LET numInGroupUint16 == ReadUIntLE(blockLengthUint8.rest, 2) IN IF ~numInGroupUint16.ok THEN Fail ELSE
    LET marketDataSnapshotMessageMDEntriesAsksGroup == ReadMarketDataSnapshotMessageMDEntriesAsksGroupList(numInGroupUint16.rest, numInGroupUint16.value) IN IF ~marketDataSnapshotMessageMDEntriesAsksGroup.ok THEN Fail ELSE
    Ok([ blockLengthUint8                            |-> blockLengthUint8.value,
         marketDataSnapshotMessageMDEntriesAsksGroup |-> marketDataSnapshotMessageMDEntriesAsksGroup.value ], marketDataSnapshotMessageMDEntriesAsksGroup.rest)

ZeroMarketDataSnapshotMessageMDEntriesAsksGroups ==
    [ blockLengthUint8                            |-> [i \in 1 .. 1 |-> 0],
      marketDataSnapshotMessageMDEntriesAsksGroup |-> << >> ]

(* Market Data Snapshot Message M D Entries Asks Groups at zero, then each field in turn at the values it is checked at *)
CheckedMarketDataSnapshotMessageMDEntriesAsksGroups ==
    { ZeroMarketDataSnapshotMessageMDEntriesAsksGroups }
        \cup { [ZeroMarketDataSnapshotMessageMDEntriesAsksGroups EXCEPT !.blockLengthUint8 = one] : one \in Sample(1) }
        \cup { [ZeroMarketDataSnapshotMessageMDEntriesAsksGroups EXCEPT !.marketDataSnapshotMessageMDEntriesAsksGroup = one] : one \in SampleLists(OneMarketDataSnapshotMessageMDEntriesAsksGroup) }

(***************************************************************************)
(* Symbol                                                                  *)
(***************************************************************************)

Symbol16 ==
    [ symbolData : SampleBytes ]

EncodeSymbol16(message) ==
    EncodeUIntBE(Len(message.symbolData), 1)
        \o message.symbolData

DecodeSymbol16(bytes) ==
    LET symbolLength == ReadUIntBE(bytes, 1) IN IF ~symbolLength.ok THEN Fail ELSE
    LET symbolData == ReadBytes(symbolLength.rest, symbolLength.value) IN IF ~symbolData.ok THEN Fail ELSE
    Ok([ symbolData |-> symbolData.value ], symbolData.rest)

ZeroSymbol16 ==
    [ symbolData |-> << >> ]

(* Symbol at zero, then each field in turn at the values it is checked at *)
CheckedSymbol16 ==
    { ZeroSymbol16 }
        \cup { [ZeroSymbol16 EXCEPT !.symbolData = one] : one \in SampleBytes }

(***************************************************************************)
(* Market Data Snapshot Message                                            *)
(***************************************************************************)

MarketDataSnapshotMessage ==
    [ lastBookUpdateIdOptional                     : Sample(8),
      priceExponent                                : Sample(1),
      qtyExponent                                  : Sample(1),
      marketDataSnapshotMessageMDEntriesBidsGroups : MarketDataSnapshotMessageMDEntriesBidsGroups,
      marketDataSnapshotMessageMDEntriesAsksGroups : MarketDataSnapshotMessageMDEntriesAsksGroups,
      symbol                                       : Symbol16 ]

EncodeMarketDataSnapshotMessage(message) ==
    message.lastBookUpdateIdOptional
        \o message.priceExponent
        \o message.qtyExponent
        \o EncodeMarketDataSnapshotMessageMDEntriesBidsGroups(message.marketDataSnapshotMessageMDEntriesBidsGroups)
        \o EncodeMarketDataSnapshotMessageMDEntriesAsksGroups(message.marketDataSnapshotMessageMDEntriesAsksGroups)
        \o EncodeSymbol16(message.symbol)

DecodeMarketDataSnapshotMessage(bytes) ==
    LET lastBookUpdateIdOptional == ReadBytes(bytes, 8) IN IF ~lastBookUpdateIdOptional.ok THEN Fail ELSE
    LET priceExponent == ReadBytes(lastBookUpdateIdOptional.rest, 1) IN IF ~priceExponent.ok THEN Fail ELSE
    LET qtyExponent == ReadBytes(priceExponent.rest, 1) IN IF ~qtyExponent.ok THEN Fail ELSE
    LET marketDataSnapshotMessageMDEntriesBidsGroups == DecodeMarketDataSnapshotMessageMDEntriesBidsGroups(qtyExponent.rest) IN IF ~marketDataSnapshotMessageMDEntriesBidsGroups.ok THEN Fail ELSE
    LET marketDataSnapshotMessageMDEntriesAsksGroups == DecodeMarketDataSnapshotMessageMDEntriesAsksGroups(marketDataSnapshotMessageMDEntriesBidsGroups.rest) IN IF ~marketDataSnapshotMessageMDEntriesAsksGroups.ok THEN Fail ELSE
    LET symbol == DecodeSymbol16(marketDataSnapshotMessageMDEntriesAsksGroups.rest) IN IF ~symbol.ok THEN Fail ELSE
    Ok([ lastBookUpdateIdOptional                     |-> lastBookUpdateIdOptional.value,
         priceExponent                                |-> priceExponent.value,
         qtyExponent                                  |-> qtyExponent.value,
         marketDataSnapshotMessageMDEntriesBidsGroups |-> marketDataSnapshotMessageMDEntriesBidsGroups.value,
         marketDataSnapshotMessageMDEntriesAsksGroups |-> marketDataSnapshotMessageMDEntriesAsksGroups.value,
         symbol                                       |-> symbol.value ], symbol.rest)

ZeroMarketDataSnapshotMessage ==
    [ lastBookUpdateIdOptional                     |-> [i \in 1 .. 8 |-> 0],
      priceExponent                                |-> [i \in 1 .. 1 |-> 0],
      qtyExponent                                  |-> [i \in 1 .. 1 |-> 0],
      marketDataSnapshotMessageMDEntriesBidsGroups |-> ZeroMarketDataSnapshotMessageMDEntriesBidsGroups,
      marketDataSnapshotMessageMDEntriesAsksGroups |-> ZeroMarketDataSnapshotMessageMDEntriesAsksGroups,
      symbol                                       |-> ZeroSymbol16 ]

(* Market Data Snapshot Message at zero, then each field in turn at the values it is checked at *)
CheckedMarketDataSnapshotMessage ==
    { ZeroMarketDataSnapshotMessage }
        \cup { [ZeroMarketDataSnapshotMessage EXCEPT !.lastBookUpdateIdOptional = one] : one \in Sample(8) }
        \cup { [ZeroMarketDataSnapshotMessage EXCEPT !.priceExponent = one] : one \in Sample(1) }
        \cup { [ZeroMarketDataSnapshotMessage EXCEPT !.qtyExponent = one] : one \in Sample(1) }
        \cup { [ZeroMarketDataSnapshotMessage EXCEPT !.marketDataSnapshotMessageMDEntriesBidsGroups = one] : one \in CheckedMarketDataSnapshotMessageMDEntriesBidsGroups }
        \cup { [ZeroMarketDataSnapshotMessage EXCEPT !.marketDataSnapshotMessageMDEntriesAsksGroups = one] : one \in CheckedMarketDataSnapshotMessageMDEntriesAsksGroups }
        \cup { [ZeroMarketDataSnapshotMessage EXCEPT !.symbol = one] : one \in CheckedSymbol16 }

(***************************************************************************)
(* Market Data Incremental Trade Message M D Entries Group: 25 bytes       *)
(***************************************************************************)

MarketDataIncrementalTradeMessageMDEntriesGroup ==
    [ tradeId       : Sample(8),
      mdEntryPx     : Sample(8),
      mdEntrySize   : Sample(8),
      aggressorSide : Sample(1) ]

EncodeMarketDataIncrementalTradeMessageMDEntriesGroup(message) ==
    message.tradeId
        \o message.mdEntryPx
        \o message.mdEntrySize
        \o message.aggressorSide

DecodeMarketDataIncrementalTradeMessageMDEntriesGroup(bytes) ==
    LET tradeId == ReadBytes(bytes, 8) IN IF ~tradeId.ok THEN Fail ELSE
    LET mdEntryPx == ReadBytes(tradeId.rest, 8) IN IF ~mdEntryPx.ok THEN Fail ELSE
    LET mdEntrySize == ReadBytes(mdEntryPx.rest, 8) IN IF ~mdEntrySize.ok THEN Fail ELSE
    LET aggressorSide == ReadBytes(mdEntrySize.rest, 1) IN IF ~aggressorSide.ok THEN Fail ELSE
    Ok([ tradeId       |-> tradeId.value,
         mdEntryPx     |-> mdEntryPx.value,
         mdEntrySize   |-> mdEntrySize.value,
         aggressorSide |-> aggressorSide.value ], aggressorSide.rest)

ZeroMarketDataIncrementalTradeMessageMDEntriesGroup ==
    [ tradeId       |-> [i \in 1 .. 8 |-> 0],
      mdEntryPx     |-> [i \in 1 .. 8 |-> 0],
      mdEntrySize   |-> [i \in 1 .. 8 |-> 0],
      aggressorSide |-> [i \in 1 .. 1 |-> 0] ]

(* Market Data Incremental Trade Message M D Entries Group at zero, then each field in turn at the values it is checked at *)
CheckedMarketDataIncrementalTradeMessageMDEntriesGroup ==
    { ZeroMarketDataIncrementalTradeMessageMDEntriesGroup }
        \cup { [ZeroMarketDataIncrementalTradeMessageMDEntriesGroup EXCEPT !.tradeId = one] : one \in Sample(8) }
        \cup { [ZeroMarketDataIncrementalTradeMessageMDEntriesGroup EXCEPT !.mdEntryPx = one] : one \in Sample(8) }
        \cup { [ZeroMarketDataIncrementalTradeMessageMDEntriesGroup EXCEPT !.mdEntrySize = one] : one \in Sample(8) }
        \cup { [ZeroMarketDataIncrementalTradeMessageMDEntriesGroup EXCEPT !.aggressorSide = one] : one \in Sample(1) }

(* A run of Market Data Incremental Trade Message M D Entries Group, written one after another *)
RECURSIVE EncodeMarketDataIncrementalTradeMessageMDEntriesGroupList(_)
EncodeMarketDataIncrementalTradeMessageMDEntriesGroupList(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeMarketDataIncrementalTradeMessageMDEntriesGroup(Head(messages)) \o EncodeMarketDataIncrementalTradeMessageMDEntriesGroupList(Tail(messages))

(* As many Market Data Incremental Trade Message M D Entries Group as the field that counts them says *)
RECURSIVE ReadMarketDataIncrementalTradeMessageMDEntriesGroupList(_, _)
ReadMarketDataIncrementalTradeMessageMDEntriesGroupList(bytes, count) ==
    IF count = 0
    THEN Ok(<< >>, bytes)
    ELSE LET one == DecodeMarketDataIncrementalTradeMessageMDEntriesGroup(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadMarketDataIncrementalTradeMessageMDEntriesGroupList(one.rest, count - 1)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Market Data Incremental Trade Message M D Entries Group of each kind, for the lists that carry them *)
OneMarketDataIncrementalTradeMessageMDEntriesGroup == { ZeroMarketDataIncrementalTradeMessageMDEntriesGroup }

(***************************************************************************)
(* Market Data Incremental Trade Message M D Entries Groups                *)
(***************************************************************************)

MarketDataIncrementalTradeMessageMDEntriesGroups ==
    [ blockLengthUint16                               : Sample(2),
      marketDataIncrementalTradeMessageMDEntriesGroup : SampleLists(OneMarketDataIncrementalTradeMessageMDEntriesGroup) ]

EncodeMarketDataIncrementalTradeMessageMDEntriesGroups(message) ==
    message.blockLengthUint16
        \o EncodeUIntLE(Len(message.marketDataIncrementalTradeMessageMDEntriesGroup), 4)
        \o EncodeMarketDataIncrementalTradeMessageMDEntriesGroupList(message.marketDataIncrementalTradeMessageMDEntriesGroup)

DecodeMarketDataIncrementalTradeMessageMDEntriesGroups(bytes) ==
    LET blockLengthUint16 == ReadBytes(bytes, 2) IN IF ~blockLengthUint16.ok THEN Fail ELSE
    LET numInGroupUint32 == ReadUIntLE(blockLengthUint16.rest, 4) IN IF ~numInGroupUint32.ok THEN Fail ELSE
    LET marketDataIncrementalTradeMessageMDEntriesGroup == ReadMarketDataIncrementalTradeMessageMDEntriesGroupList(numInGroupUint32.rest, numInGroupUint32.value) IN IF ~marketDataIncrementalTradeMessageMDEntriesGroup.ok THEN Fail ELSE
    Ok([ blockLengthUint16                               |-> blockLengthUint16.value,
         marketDataIncrementalTradeMessageMDEntriesGroup |-> marketDataIncrementalTradeMessageMDEntriesGroup.value ], marketDataIncrementalTradeMessageMDEntriesGroup.rest)

ZeroMarketDataIncrementalTradeMessageMDEntriesGroups ==
    [ blockLengthUint16                               |-> [i \in 1 .. 2 |-> 0],
      marketDataIncrementalTradeMessageMDEntriesGroup |-> << >> ]

(* Market Data Incremental Trade Message M D Entries Groups at zero, then each field in turn at the values it is checked at *)
CheckedMarketDataIncrementalTradeMessageMDEntriesGroups ==
    { ZeroMarketDataIncrementalTradeMessageMDEntriesGroups }
        \cup { [ZeroMarketDataIncrementalTradeMessageMDEntriesGroups EXCEPT !.blockLengthUint16 = one] : one \in Sample(2) }
        \cup { [ZeroMarketDataIncrementalTradeMessageMDEntriesGroups EXCEPT !.marketDataIncrementalTradeMessageMDEntriesGroup = one] : one \in SampleLists(OneMarketDataIncrementalTradeMessageMDEntriesGroup) }

(***************************************************************************)
(* Symbol                                                                  *)
(***************************************************************************)

Symbol17 ==
    [ symbolData : SampleBytes ]

EncodeSymbol17(message) ==
    EncodeUIntBE(Len(message.symbolData), 1)
        \o message.symbolData

DecodeSymbol17(bytes) ==
    LET symbolLength == ReadUIntBE(bytes, 1) IN IF ~symbolLength.ok THEN Fail ELSE
    LET symbolData == ReadBytes(symbolLength.rest, symbolLength.value) IN IF ~symbolData.ok THEN Fail ELSE
    Ok([ symbolData |-> symbolData.value ], symbolData.rest)

ZeroSymbol17 ==
    [ symbolData |-> << >> ]

(* Symbol at zero, then each field in turn at the values it is checked at *)
CheckedSymbol17 ==
    { ZeroSymbol17 }
        \cup { [ZeroSymbol17 EXCEPT !.symbolData = one] : one \in SampleBytes }

(***************************************************************************)
(* Market Data Incremental Trade Message                                   *)
(***************************************************************************)

MarketDataIncrementalTradeMessage ==
    [ transactTime                                     : Sample(8),
      priceExponent                                    : Sample(1),
      qtyExponent                                      : Sample(1),
      marketDataIncrementalTradeMessageMDEntriesGroups : MarketDataIncrementalTradeMessageMDEntriesGroups,
      symbol                                           : Symbol17 ]

EncodeMarketDataIncrementalTradeMessage(message) ==
    message.transactTime
        \o message.priceExponent
        \o message.qtyExponent
        \o EncodeMarketDataIncrementalTradeMessageMDEntriesGroups(message.marketDataIncrementalTradeMessageMDEntriesGroups)
        \o EncodeSymbol17(message.symbol)

DecodeMarketDataIncrementalTradeMessage(bytes) ==
    LET transactTime == ReadBytes(bytes, 8) IN IF ~transactTime.ok THEN Fail ELSE
    LET priceExponent == ReadBytes(transactTime.rest, 1) IN IF ~priceExponent.ok THEN Fail ELSE
    LET qtyExponent == ReadBytes(priceExponent.rest, 1) IN IF ~qtyExponent.ok THEN Fail ELSE
    LET marketDataIncrementalTradeMessageMDEntriesGroups == DecodeMarketDataIncrementalTradeMessageMDEntriesGroups(qtyExponent.rest) IN IF ~marketDataIncrementalTradeMessageMDEntriesGroups.ok THEN Fail ELSE
    LET symbol == DecodeSymbol17(marketDataIncrementalTradeMessageMDEntriesGroups.rest) IN IF ~symbol.ok THEN Fail ELSE
    Ok([ transactTime                                     |-> transactTime.value,
         priceExponent                                    |-> priceExponent.value,
         qtyExponent                                      |-> qtyExponent.value,
         marketDataIncrementalTradeMessageMDEntriesGroups |-> marketDataIncrementalTradeMessageMDEntriesGroups.value,
         symbol                                           |-> symbol.value ], symbol.rest)

ZeroMarketDataIncrementalTradeMessage ==
    [ transactTime                                     |-> [i \in 1 .. 8 |-> 0],
      priceExponent                                    |-> [i \in 1 .. 1 |-> 0],
      qtyExponent                                      |-> [i \in 1 .. 1 |-> 0],
      marketDataIncrementalTradeMessageMDEntriesGroups |-> ZeroMarketDataIncrementalTradeMessageMDEntriesGroups,
      symbol                                           |-> ZeroSymbol17 ]

(* Market Data Incremental Trade Message at zero, then each field in turn at the values it is checked at *)
CheckedMarketDataIncrementalTradeMessage ==
    { ZeroMarketDataIncrementalTradeMessage }
        \cup { [ZeroMarketDataIncrementalTradeMessage EXCEPT !.transactTime = one] : one \in Sample(8) }
        \cup { [ZeroMarketDataIncrementalTradeMessage EXCEPT !.priceExponent = one] : one \in Sample(1) }
        \cup { [ZeroMarketDataIncrementalTradeMessage EXCEPT !.qtyExponent = one] : one \in Sample(1) }
        \cup { [ZeroMarketDataIncrementalTradeMessage EXCEPT !.marketDataIncrementalTradeMessageMDEntriesGroups = one] : one \in CheckedMarketDataIncrementalTradeMessageMDEntriesGroups }
        \cup { [ZeroMarketDataIncrementalTradeMessage EXCEPT !.symbol = one] : one \in CheckedSymbol17 }

(***************************************************************************)
(* Market Data Incremental Book Ticker Message M D Entries Bids Group: 16  *)
(* bytes                                                                   *)
(***************************************************************************)

MarketDataIncrementalBookTickerMessageMDEntriesBidsGroup ==
    [ mdEntryPx           : Sample(8),
      mdEntrySizeOptional : Sample(8) ]

EncodeMarketDataIncrementalBookTickerMessageMDEntriesBidsGroup(message) ==
    message.mdEntryPx
        \o message.mdEntrySizeOptional

DecodeMarketDataIncrementalBookTickerMessageMDEntriesBidsGroup(bytes) ==
    LET mdEntryPx == ReadBytes(bytes, 8) IN IF ~mdEntryPx.ok THEN Fail ELSE
    LET mdEntrySizeOptional == ReadBytes(mdEntryPx.rest, 8) IN IF ~mdEntrySizeOptional.ok THEN Fail ELSE
    Ok([ mdEntryPx           |-> mdEntryPx.value,
         mdEntrySizeOptional |-> mdEntrySizeOptional.value ], mdEntrySizeOptional.rest)

ZeroMarketDataIncrementalBookTickerMessageMDEntriesBidsGroup ==
    [ mdEntryPx           |-> [i \in 1 .. 8 |-> 0],
      mdEntrySizeOptional |-> [i \in 1 .. 8 |-> 0] ]

(* Market Data Incremental Book Ticker Message M D Entries Bids Group at zero, then each field in turn at the values it is checked at *)
CheckedMarketDataIncrementalBookTickerMessageMDEntriesBidsGroup ==
    { ZeroMarketDataIncrementalBookTickerMessageMDEntriesBidsGroup }
        \cup { [ZeroMarketDataIncrementalBookTickerMessageMDEntriesBidsGroup EXCEPT !.mdEntryPx = one] : one \in Sample(8) }
        \cup { [ZeroMarketDataIncrementalBookTickerMessageMDEntriesBidsGroup EXCEPT !.mdEntrySizeOptional = one] : one \in Sample(8) }

(* A run of Market Data Incremental Book Ticker Message M D Entries Bids Group, written one after another *)
RECURSIVE EncodeMarketDataIncrementalBookTickerMessageMDEntriesBidsGroupList(_)
EncodeMarketDataIncrementalBookTickerMessageMDEntriesBidsGroupList(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeMarketDataIncrementalBookTickerMessageMDEntriesBidsGroup(Head(messages)) \o EncodeMarketDataIncrementalBookTickerMessageMDEntriesBidsGroupList(Tail(messages))

(* As many Market Data Incremental Book Ticker Message M D Entries Bids Group as the field that counts them says *)
RECURSIVE ReadMarketDataIncrementalBookTickerMessageMDEntriesBidsGroupList(_, _)
ReadMarketDataIncrementalBookTickerMessageMDEntriesBidsGroupList(bytes, count) ==
    IF count = 0
    THEN Ok(<< >>, bytes)
    ELSE LET one == DecodeMarketDataIncrementalBookTickerMessageMDEntriesBidsGroup(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadMarketDataIncrementalBookTickerMessageMDEntriesBidsGroupList(one.rest, count - 1)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Market Data Incremental Book Ticker Message M D Entries Bids Group of each kind, for the lists that carry them *)
OneMarketDataIncrementalBookTickerMessageMDEntriesBidsGroup == { ZeroMarketDataIncrementalBookTickerMessageMDEntriesBidsGroup }

(***************************************************************************)
(* Market Data Incremental Book Ticker Message M D Entries Bids Groups     *)
(***************************************************************************)

MarketDataIncrementalBookTickerMessageMDEntriesBidsGroups ==
    [ blockLengthUint8                                         : Sample(1),
      marketDataIncrementalBookTickerMessageMDEntriesBidsGroup : SampleLists(OneMarketDataIncrementalBookTickerMessageMDEntriesBidsGroup) ]

EncodeMarketDataIncrementalBookTickerMessageMDEntriesBidsGroups(message) ==
    message.blockLengthUint8
        \o EncodeUIntBE(Len(message.marketDataIncrementalBookTickerMessageMDEntriesBidsGroup), 1)
        \o EncodeMarketDataIncrementalBookTickerMessageMDEntriesBidsGroupList(message.marketDataIncrementalBookTickerMessageMDEntriesBidsGroup)

DecodeMarketDataIncrementalBookTickerMessageMDEntriesBidsGroups(bytes) ==
    LET blockLengthUint8 == ReadBytes(bytes, 1) IN IF ~blockLengthUint8.ok THEN Fail ELSE
    LET numInGroupUint8 == ReadUIntBE(blockLengthUint8.rest, 1) IN IF ~numInGroupUint8.ok THEN Fail ELSE
    LET marketDataIncrementalBookTickerMessageMDEntriesBidsGroup == ReadMarketDataIncrementalBookTickerMessageMDEntriesBidsGroupList(numInGroupUint8.rest, numInGroupUint8.value) IN IF ~marketDataIncrementalBookTickerMessageMDEntriesBidsGroup.ok THEN Fail ELSE
    Ok([ blockLengthUint8                                         |-> blockLengthUint8.value,
         marketDataIncrementalBookTickerMessageMDEntriesBidsGroup |-> marketDataIncrementalBookTickerMessageMDEntriesBidsGroup.value ], marketDataIncrementalBookTickerMessageMDEntriesBidsGroup.rest)

ZeroMarketDataIncrementalBookTickerMessageMDEntriesBidsGroups ==
    [ blockLengthUint8                                         |-> [i \in 1 .. 1 |-> 0],
      marketDataIncrementalBookTickerMessageMDEntriesBidsGroup |-> << >> ]

(* Market Data Incremental Book Ticker Message M D Entries Bids Groups at zero, then each field in turn at the values it is checked at *)
CheckedMarketDataIncrementalBookTickerMessageMDEntriesBidsGroups ==
    { ZeroMarketDataIncrementalBookTickerMessageMDEntriesBidsGroups }
        \cup { [ZeroMarketDataIncrementalBookTickerMessageMDEntriesBidsGroups EXCEPT !.blockLengthUint8 = one] : one \in Sample(1) }
        \cup { [ZeroMarketDataIncrementalBookTickerMessageMDEntriesBidsGroups EXCEPT !.marketDataIncrementalBookTickerMessageMDEntriesBidsGroup = one] : one \in SampleLists(OneMarketDataIncrementalBookTickerMessageMDEntriesBidsGroup) }

(***************************************************************************)
(* Market Data Incremental Book Ticker Message M D Entries Asks Group: 16  *)
(* bytes                                                                   *)
(***************************************************************************)

MarketDataIncrementalBookTickerMessageMDEntriesAsksGroup ==
    [ mdEntryPx           : Sample(8),
      mdEntrySizeOptional : Sample(8) ]

EncodeMarketDataIncrementalBookTickerMessageMDEntriesAsksGroup(message) ==
    message.mdEntryPx
        \o message.mdEntrySizeOptional

DecodeMarketDataIncrementalBookTickerMessageMDEntriesAsksGroup(bytes) ==
    LET mdEntryPx == ReadBytes(bytes, 8) IN IF ~mdEntryPx.ok THEN Fail ELSE
    LET mdEntrySizeOptional == ReadBytes(mdEntryPx.rest, 8) IN IF ~mdEntrySizeOptional.ok THEN Fail ELSE
    Ok([ mdEntryPx           |-> mdEntryPx.value,
         mdEntrySizeOptional |-> mdEntrySizeOptional.value ], mdEntrySizeOptional.rest)

ZeroMarketDataIncrementalBookTickerMessageMDEntriesAsksGroup ==
    [ mdEntryPx           |-> [i \in 1 .. 8 |-> 0],
      mdEntrySizeOptional |-> [i \in 1 .. 8 |-> 0] ]

(* Market Data Incremental Book Ticker Message M D Entries Asks Group at zero, then each field in turn at the values it is checked at *)
CheckedMarketDataIncrementalBookTickerMessageMDEntriesAsksGroup ==
    { ZeroMarketDataIncrementalBookTickerMessageMDEntriesAsksGroup }
        \cup { [ZeroMarketDataIncrementalBookTickerMessageMDEntriesAsksGroup EXCEPT !.mdEntryPx = one] : one \in Sample(8) }
        \cup { [ZeroMarketDataIncrementalBookTickerMessageMDEntriesAsksGroup EXCEPT !.mdEntrySizeOptional = one] : one \in Sample(8) }

(* A run of Market Data Incremental Book Ticker Message M D Entries Asks Group, written one after another *)
RECURSIVE EncodeMarketDataIncrementalBookTickerMessageMDEntriesAsksGroupList(_)
EncodeMarketDataIncrementalBookTickerMessageMDEntriesAsksGroupList(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeMarketDataIncrementalBookTickerMessageMDEntriesAsksGroup(Head(messages)) \o EncodeMarketDataIncrementalBookTickerMessageMDEntriesAsksGroupList(Tail(messages))

(* As many Market Data Incremental Book Ticker Message M D Entries Asks Group as the field that counts them says *)
RECURSIVE ReadMarketDataIncrementalBookTickerMessageMDEntriesAsksGroupList(_, _)
ReadMarketDataIncrementalBookTickerMessageMDEntriesAsksGroupList(bytes, count) ==
    IF count = 0
    THEN Ok(<< >>, bytes)
    ELSE LET one == DecodeMarketDataIncrementalBookTickerMessageMDEntriesAsksGroup(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadMarketDataIncrementalBookTickerMessageMDEntriesAsksGroupList(one.rest, count - 1)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Market Data Incremental Book Ticker Message M D Entries Asks Group of each kind, for the lists that carry them *)
OneMarketDataIncrementalBookTickerMessageMDEntriesAsksGroup == { ZeroMarketDataIncrementalBookTickerMessageMDEntriesAsksGroup }

(***************************************************************************)
(* Market Data Incremental Book Ticker Message M D Entries Asks Groups     *)
(***************************************************************************)

MarketDataIncrementalBookTickerMessageMDEntriesAsksGroups ==
    [ blockLengthUint8                                         : Sample(1),
      marketDataIncrementalBookTickerMessageMDEntriesAsksGroup : SampleLists(OneMarketDataIncrementalBookTickerMessageMDEntriesAsksGroup) ]

EncodeMarketDataIncrementalBookTickerMessageMDEntriesAsksGroups(message) ==
    message.blockLengthUint8
        \o EncodeUIntBE(Len(message.marketDataIncrementalBookTickerMessageMDEntriesAsksGroup), 1)
        \o EncodeMarketDataIncrementalBookTickerMessageMDEntriesAsksGroupList(message.marketDataIncrementalBookTickerMessageMDEntriesAsksGroup)

DecodeMarketDataIncrementalBookTickerMessageMDEntriesAsksGroups(bytes) ==
    LET blockLengthUint8 == ReadBytes(bytes, 1) IN IF ~blockLengthUint8.ok THEN Fail ELSE
    LET numInGroupUint8 == ReadUIntBE(blockLengthUint8.rest, 1) IN IF ~numInGroupUint8.ok THEN Fail ELSE
    LET marketDataIncrementalBookTickerMessageMDEntriesAsksGroup == ReadMarketDataIncrementalBookTickerMessageMDEntriesAsksGroupList(numInGroupUint8.rest, numInGroupUint8.value) IN IF ~marketDataIncrementalBookTickerMessageMDEntriesAsksGroup.ok THEN Fail ELSE
    Ok([ blockLengthUint8                                         |-> blockLengthUint8.value,
         marketDataIncrementalBookTickerMessageMDEntriesAsksGroup |-> marketDataIncrementalBookTickerMessageMDEntriesAsksGroup.value ], marketDataIncrementalBookTickerMessageMDEntriesAsksGroup.rest)

ZeroMarketDataIncrementalBookTickerMessageMDEntriesAsksGroups ==
    [ blockLengthUint8                                         |-> [i \in 1 .. 1 |-> 0],
      marketDataIncrementalBookTickerMessageMDEntriesAsksGroup |-> << >> ]

(* Market Data Incremental Book Ticker Message M D Entries Asks Groups at zero, then each field in turn at the values it is checked at *)
CheckedMarketDataIncrementalBookTickerMessageMDEntriesAsksGroups ==
    { ZeroMarketDataIncrementalBookTickerMessageMDEntriesAsksGroups }
        \cup { [ZeroMarketDataIncrementalBookTickerMessageMDEntriesAsksGroups EXCEPT !.blockLengthUint8 = one] : one \in Sample(1) }
        \cup { [ZeroMarketDataIncrementalBookTickerMessageMDEntriesAsksGroups EXCEPT !.marketDataIncrementalBookTickerMessageMDEntriesAsksGroup = one] : one \in SampleLists(OneMarketDataIncrementalBookTickerMessageMDEntriesAsksGroup) }

(***************************************************************************)
(* Symbol                                                                  *)
(***************************************************************************)

Symbol18 ==
    [ symbolData : SampleBytes ]

EncodeSymbol18(message) ==
    EncodeUIntBE(Len(message.symbolData), 1)
        \o message.symbolData

DecodeSymbol18(bytes) ==
    LET symbolLength == ReadUIntBE(bytes, 1) IN IF ~symbolLength.ok THEN Fail ELSE
    LET symbolData == ReadBytes(symbolLength.rest, symbolLength.value) IN IF ~symbolData.ok THEN Fail ELSE
    Ok([ symbolData |-> symbolData.value ], symbolData.rest)

ZeroSymbol18 ==
    [ symbolData |-> << >> ]

(* Symbol at zero, then each field in turn at the values it is checked at *)
CheckedSymbol18 ==
    { ZeroSymbol18 }
        \cup { [ZeroSymbol18 EXCEPT !.symbolData = one] : one \in SampleBytes }

(***************************************************************************)
(* Market Data Incremental Book Ticker Message                             *)
(***************************************************************************)

MarketDataIncrementalBookTickerMessage ==
    [ lastBookUpdateId                                          : Sample(8),
      priceExponent                                             : Sample(1),
      qtyExponent                                               : Sample(1),
      marketDataIncrementalBookTickerMessageMDEntriesBidsGroups : MarketDataIncrementalBookTickerMessageMDEntriesBidsGroups,
      marketDataIncrementalBookTickerMessageMDEntriesAsksGroups : MarketDataIncrementalBookTickerMessageMDEntriesAsksGroups,
      symbol                                                    : Symbol18 ]

EncodeMarketDataIncrementalBookTickerMessage(message) ==
    message.lastBookUpdateId
        \o message.priceExponent
        \o message.qtyExponent
        \o EncodeMarketDataIncrementalBookTickerMessageMDEntriesBidsGroups(message.marketDataIncrementalBookTickerMessageMDEntriesBidsGroups)
        \o EncodeMarketDataIncrementalBookTickerMessageMDEntriesAsksGroups(message.marketDataIncrementalBookTickerMessageMDEntriesAsksGroups)
        \o EncodeSymbol18(message.symbol)

DecodeMarketDataIncrementalBookTickerMessage(bytes) ==
    LET lastBookUpdateId == ReadBytes(bytes, 8) IN IF ~lastBookUpdateId.ok THEN Fail ELSE
    LET priceExponent == ReadBytes(lastBookUpdateId.rest, 1) IN IF ~priceExponent.ok THEN Fail ELSE
    LET qtyExponent == ReadBytes(priceExponent.rest, 1) IN IF ~qtyExponent.ok THEN Fail ELSE
    LET marketDataIncrementalBookTickerMessageMDEntriesBidsGroups == DecodeMarketDataIncrementalBookTickerMessageMDEntriesBidsGroups(qtyExponent.rest) IN IF ~marketDataIncrementalBookTickerMessageMDEntriesBidsGroups.ok THEN Fail ELSE
    LET marketDataIncrementalBookTickerMessageMDEntriesAsksGroups == DecodeMarketDataIncrementalBookTickerMessageMDEntriesAsksGroups(marketDataIncrementalBookTickerMessageMDEntriesBidsGroups.rest) IN IF ~marketDataIncrementalBookTickerMessageMDEntriesAsksGroups.ok THEN Fail ELSE
    LET symbol == DecodeSymbol18(marketDataIncrementalBookTickerMessageMDEntriesAsksGroups.rest) IN IF ~symbol.ok THEN Fail ELSE
    Ok([ lastBookUpdateId                                          |-> lastBookUpdateId.value,
         priceExponent                                             |-> priceExponent.value,
         qtyExponent                                               |-> qtyExponent.value,
         marketDataIncrementalBookTickerMessageMDEntriesBidsGroups |-> marketDataIncrementalBookTickerMessageMDEntriesBidsGroups.value,
         marketDataIncrementalBookTickerMessageMDEntriesAsksGroups |-> marketDataIncrementalBookTickerMessageMDEntriesAsksGroups.value,
         symbol                                                    |-> symbol.value ], symbol.rest)

ZeroMarketDataIncrementalBookTickerMessage ==
    [ lastBookUpdateId                                          |-> [i \in 1 .. 8 |-> 0],
      priceExponent                                             |-> [i \in 1 .. 1 |-> 0],
      qtyExponent                                               |-> [i \in 1 .. 1 |-> 0],
      marketDataIncrementalBookTickerMessageMDEntriesBidsGroups |-> ZeroMarketDataIncrementalBookTickerMessageMDEntriesBidsGroups,
      marketDataIncrementalBookTickerMessageMDEntriesAsksGroups |-> ZeroMarketDataIncrementalBookTickerMessageMDEntriesAsksGroups,
      symbol                                                    |-> ZeroSymbol18 ]

(* Market Data Incremental Book Ticker Message at zero, then each field in turn at the values it is checked at *)
CheckedMarketDataIncrementalBookTickerMessage ==
    { ZeroMarketDataIncrementalBookTickerMessage }
        \cup { [ZeroMarketDataIncrementalBookTickerMessage EXCEPT !.lastBookUpdateId = one] : one \in Sample(8) }
        \cup { [ZeroMarketDataIncrementalBookTickerMessage EXCEPT !.priceExponent = one] : one \in Sample(1) }
        \cup { [ZeroMarketDataIncrementalBookTickerMessage EXCEPT !.qtyExponent = one] : one \in Sample(1) }
        \cup { [ZeroMarketDataIncrementalBookTickerMessage EXCEPT !.marketDataIncrementalBookTickerMessageMDEntriesBidsGroups = one] : one \in CheckedMarketDataIncrementalBookTickerMessageMDEntriesBidsGroups }
        \cup { [ZeroMarketDataIncrementalBookTickerMessage EXCEPT !.marketDataIncrementalBookTickerMessageMDEntriesAsksGroups = one] : one \in CheckedMarketDataIncrementalBookTickerMessageMDEntriesAsksGroups }
        \cup { [ZeroMarketDataIncrementalBookTickerMessage EXCEPT !.symbol = one] : one \in CheckedSymbol18 }

(***************************************************************************)
(* Market Data Incremental Depth Message M D Entries Bids Group: 16 bytes  *)
(***************************************************************************)

MarketDataIncrementalDepthMessageMDEntriesBidsGroup ==
    [ mdEntryPx           : Sample(8),
      mdEntrySizeOptional : Sample(8) ]

EncodeMarketDataIncrementalDepthMessageMDEntriesBidsGroup(message) ==
    message.mdEntryPx
        \o message.mdEntrySizeOptional

DecodeMarketDataIncrementalDepthMessageMDEntriesBidsGroup(bytes) ==
    LET mdEntryPx == ReadBytes(bytes, 8) IN IF ~mdEntryPx.ok THEN Fail ELSE
    LET mdEntrySizeOptional == ReadBytes(mdEntryPx.rest, 8) IN IF ~mdEntrySizeOptional.ok THEN Fail ELSE
    Ok([ mdEntryPx           |-> mdEntryPx.value,
         mdEntrySizeOptional |-> mdEntrySizeOptional.value ], mdEntrySizeOptional.rest)

ZeroMarketDataIncrementalDepthMessageMDEntriesBidsGroup ==
    [ mdEntryPx           |-> [i \in 1 .. 8 |-> 0],
      mdEntrySizeOptional |-> [i \in 1 .. 8 |-> 0] ]

(* Market Data Incremental Depth Message M D Entries Bids Group at zero, then each field in turn at the values it is checked at *)
CheckedMarketDataIncrementalDepthMessageMDEntriesBidsGroup ==
    { ZeroMarketDataIncrementalDepthMessageMDEntriesBidsGroup }
        \cup { [ZeroMarketDataIncrementalDepthMessageMDEntriesBidsGroup EXCEPT !.mdEntryPx = one] : one \in Sample(8) }
        \cup { [ZeroMarketDataIncrementalDepthMessageMDEntriesBidsGroup EXCEPT !.mdEntrySizeOptional = one] : one \in Sample(8) }

(* A run of Market Data Incremental Depth Message M D Entries Bids Group, written one after another *)
RECURSIVE EncodeMarketDataIncrementalDepthMessageMDEntriesBidsGroupList(_)
EncodeMarketDataIncrementalDepthMessageMDEntriesBidsGroupList(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeMarketDataIncrementalDepthMessageMDEntriesBidsGroup(Head(messages)) \o EncodeMarketDataIncrementalDepthMessageMDEntriesBidsGroupList(Tail(messages))

(* As many Market Data Incremental Depth Message M D Entries Bids Group as the field that counts them says *)
RECURSIVE ReadMarketDataIncrementalDepthMessageMDEntriesBidsGroupList(_, _)
ReadMarketDataIncrementalDepthMessageMDEntriesBidsGroupList(bytes, count) ==
    IF count = 0
    THEN Ok(<< >>, bytes)
    ELSE LET one == DecodeMarketDataIncrementalDepthMessageMDEntriesBidsGroup(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadMarketDataIncrementalDepthMessageMDEntriesBidsGroupList(one.rest, count - 1)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Market Data Incremental Depth Message M D Entries Bids Group of each kind, for the lists that carry them *)
OneMarketDataIncrementalDepthMessageMDEntriesBidsGroup == { ZeroMarketDataIncrementalDepthMessageMDEntriesBidsGroup }

(***************************************************************************)
(* Market Data Incremental Depth Message M D Entries Bids Groups           *)
(***************************************************************************)

MarketDataIncrementalDepthMessageMDEntriesBidsGroups ==
    [ blockLengthUint8                                    : Sample(1),
      marketDataIncrementalDepthMessageMDEntriesBidsGroup : SampleLists(OneMarketDataIncrementalDepthMessageMDEntriesBidsGroup) ]

EncodeMarketDataIncrementalDepthMessageMDEntriesBidsGroups(message) ==
    message.blockLengthUint8
        \o EncodeUIntLE(Len(message.marketDataIncrementalDepthMessageMDEntriesBidsGroup), 2)
        \o EncodeMarketDataIncrementalDepthMessageMDEntriesBidsGroupList(message.marketDataIncrementalDepthMessageMDEntriesBidsGroup)

DecodeMarketDataIncrementalDepthMessageMDEntriesBidsGroups(bytes) ==
    LET blockLengthUint8 == ReadBytes(bytes, 1) IN IF ~blockLengthUint8.ok THEN Fail ELSE
    LET numInGroupUint16 == ReadUIntLE(blockLengthUint8.rest, 2) IN IF ~numInGroupUint16.ok THEN Fail ELSE
    LET marketDataIncrementalDepthMessageMDEntriesBidsGroup == ReadMarketDataIncrementalDepthMessageMDEntriesBidsGroupList(numInGroupUint16.rest, numInGroupUint16.value) IN IF ~marketDataIncrementalDepthMessageMDEntriesBidsGroup.ok THEN Fail ELSE
    Ok([ blockLengthUint8                                    |-> blockLengthUint8.value,
         marketDataIncrementalDepthMessageMDEntriesBidsGroup |-> marketDataIncrementalDepthMessageMDEntriesBidsGroup.value ], marketDataIncrementalDepthMessageMDEntriesBidsGroup.rest)

ZeroMarketDataIncrementalDepthMessageMDEntriesBidsGroups ==
    [ blockLengthUint8                                    |-> [i \in 1 .. 1 |-> 0],
      marketDataIncrementalDepthMessageMDEntriesBidsGroup |-> << >> ]

(* Market Data Incremental Depth Message M D Entries Bids Groups at zero, then each field in turn at the values it is checked at *)
CheckedMarketDataIncrementalDepthMessageMDEntriesBidsGroups ==
    { ZeroMarketDataIncrementalDepthMessageMDEntriesBidsGroups }
        \cup { [ZeroMarketDataIncrementalDepthMessageMDEntriesBidsGroups EXCEPT !.blockLengthUint8 = one] : one \in Sample(1) }
        \cup { [ZeroMarketDataIncrementalDepthMessageMDEntriesBidsGroups EXCEPT !.marketDataIncrementalDepthMessageMDEntriesBidsGroup = one] : one \in SampleLists(OneMarketDataIncrementalDepthMessageMDEntriesBidsGroup) }

(***************************************************************************)
(* Market Data Incremental Depth Message M D Entries Asks Group: 16 bytes  *)
(***************************************************************************)

MarketDataIncrementalDepthMessageMDEntriesAsksGroup ==
    [ mdEntryPx           : Sample(8),
      mdEntrySizeOptional : Sample(8) ]

EncodeMarketDataIncrementalDepthMessageMDEntriesAsksGroup(message) ==
    message.mdEntryPx
        \o message.mdEntrySizeOptional

DecodeMarketDataIncrementalDepthMessageMDEntriesAsksGroup(bytes) ==
    LET mdEntryPx == ReadBytes(bytes, 8) IN IF ~mdEntryPx.ok THEN Fail ELSE
    LET mdEntrySizeOptional == ReadBytes(mdEntryPx.rest, 8) IN IF ~mdEntrySizeOptional.ok THEN Fail ELSE
    Ok([ mdEntryPx           |-> mdEntryPx.value,
         mdEntrySizeOptional |-> mdEntrySizeOptional.value ], mdEntrySizeOptional.rest)

ZeroMarketDataIncrementalDepthMessageMDEntriesAsksGroup ==
    [ mdEntryPx           |-> [i \in 1 .. 8 |-> 0],
      mdEntrySizeOptional |-> [i \in 1 .. 8 |-> 0] ]

(* Market Data Incremental Depth Message M D Entries Asks Group at zero, then each field in turn at the values it is checked at *)
CheckedMarketDataIncrementalDepthMessageMDEntriesAsksGroup ==
    { ZeroMarketDataIncrementalDepthMessageMDEntriesAsksGroup }
        \cup { [ZeroMarketDataIncrementalDepthMessageMDEntriesAsksGroup EXCEPT !.mdEntryPx = one] : one \in Sample(8) }
        \cup { [ZeroMarketDataIncrementalDepthMessageMDEntriesAsksGroup EXCEPT !.mdEntrySizeOptional = one] : one \in Sample(8) }

(* A run of Market Data Incremental Depth Message M D Entries Asks Group, written one after another *)
RECURSIVE EncodeMarketDataIncrementalDepthMessageMDEntriesAsksGroupList(_)
EncodeMarketDataIncrementalDepthMessageMDEntriesAsksGroupList(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeMarketDataIncrementalDepthMessageMDEntriesAsksGroup(Head(messages)) \o EncodeMarketDataIncrementalDepthMessageMDEntriesAsksGroupList(Tail(messages))

(* As many Market Data Incremental Depth Message M D Entries Asks Group as the field that counts them says *)
RECURSIVE ReadMarketDataIncrementalDepthMessageMDEntriesAsksGroupList(_, _)
ReadMarketDataIncrementalDepthMessageMDEntriesAsksGroupList(bytes, count) ==
    IF count = 0
    THEN Ok(<< >>, bytes)
    ELSE LET one == DecodeMarketDataIncrementalDepthMessageMDEntriesAsksGroup(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadMarketDataIncrementalDepthMessageMDEntriesAsksGroupList(one.rest, count - 1)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Market Data Incremental Depth Message M D Entries Asks Group of each kind, for the lists that carry them *)
OneMarketDataIncrementalDepthMessageMDEntriesAsksGroup == { ZeroMarketDataIncrementalDepthMessageMDEntriesAsksGroup }

(***************************************************************************)
(* Market Data Incremental Depth Message M D Entries Asks Groups           *)
(***************************************************************************)

MarketDataIncrementalDepthMessageMDEntriesAsksGroups ==
    [ blockLengthUint8                                    : Sample(1),
      marketDataIncrementalDepthMessageMDEntriesAsksGroup : SampleLists(OneMarketDataIncrementalDepthMessageMDEntriesAsksGroup) ]

EncodeMarketDataIncrementalDepthMessageMDEntriesAsksGroups(message) ==
    message.blockLengthUint8
        \o EncodeUIntLE(Len(message.marketDataIncrementalDepthMessageMDEntriesAsksGroup), 2)
        \o EncodeMarketDataIncrementalDepthMessageMDEntriesAsksGroupList(message.marketDataIncrementalDepthMessageMDEntriesAsksGroup)

DecodeMarketDataIncrementalDepthMessageMDEntriesAsksGroups(bytes) ==
    LET blockLengthUint8 == ReadBytes(bytes, 1) IN IF ~blockLengthUint8.ok THEN Fail ELSE
    LET numInGroupUint16 == ReadUIntLE(blockLengthUint8.rest, 2) IN IF ~numInGroupUint16.ok THEN Fail ELSE
    LET marketDataIncrementalDepthMessageMDEntriesAsksGroup == ReadMarketDataIncrementalDepthMessageMDEntriesAsksGroupList(numInGroupUint16.rest, numInGroupUint16.value) IN IF ~marketDataIncrementalDepthMessageMDEntriesAsksGroup.ok THEN Fail ELSE
    Ok([ blockLengthUint8                                    |-> blockLengthUint8.value,
         marketDataIncrementalDepthMessageMDEntriesAsksGroup |-> marketDataIncrementalDepthMessageMDEntriesAsksGroup.value ], marketDataIncrementalDepthMessageMDEntriesAsksGroup.rest)

ZeroMarketDataIncrementalDepthMessageMDEntriesAsksGroups ==
    [ blockLengthUint8                                    |-> [i \in 1 .. 1 |-> 0],
      marketDataIncrementalDepthMessageMDEntriesAsksGroup |-> << >> ]

(* Market Data Incremental Depth Message M D Entries Asks Groups at zero, then each field in turn at the values it is checked at *)
CheckedMarketDataIncrementalDepthMessageMDEntriesAsksGroups ==
    { ZeroMarketDataIncrementalDepthMessageMDEntriesAsksGroups }
        \cup { [ZeroMarketDataIncrementalDepthMessageMDEntriesAsksGroups EXCEPT !.blockLengthUint8 = one] : one \in Sample(1) }
        \cup { [ZeroMarketDataIncrementalDepthMessageMDEntriesAsksGroups EXCEPT !.marketDataIncrementalDepthMessageMDEntriesAsksGroup = one] : one \in SampleLists(OneMarketDataIncrementalDepthMessageMDEntriesAsksGroup) }

(***************************************************************************)
(* Symbol                                                                  *)
(***************************************************************************)

Symbol19 ==
    [ symbolData : SampleBytes ]

EncodeSymbol19(message) ==
    EncodeUIntBE(Len(message.symbolData), 1)
        \o message.symbolData

DecodeSymbol19(bytes) ==
    LET symbolLength == ReadUIntBE(bytes, 1) IN IF ~symbolLength.ok THEN Fail ELSE
    LET symbolData == ReadBytes(symbolLength.rest, symbolLength.value) IN IF ~symbolData.ok THEN Fail ELSE
    Ok([ symbolData |-> symbolData.value ], symbolData.rest)

ZeroSymbol19 ==
    [ symbolData |-> << >> ]

(* Symbol at zero, then each field in turn at the values it is checked at *)
CheckedSymbol19 ==
    { ZeroSymbol19 }
        \cup { [ZeroSymbol19 EXCEPT !.symbolData = one] : one \in SampleBytes }

(***************************************************************************)
(* Market Data Incremental Depth Message                                   *)
(***************************************************************************)

MarketDataIncrementalDepthMessage ==
    [ firstBookUpdateId                                    : Sample(8),
      lastBookUpdateId                                     : Sample(8),
      priceExponent                                        : Sample(1),
      qtyExponent                                          : Sample(1),
      marketDataIncrementalDepthMessageMDEntriesBidsGroups : MarketDataIncrementalDepthMessageMDEntriesBidsGroups,
      marketDataIncrementalDepthMessageMDEntriesAsksGroups : MarketDataIncrementalDepthMessageMDEntriesAsksGroups,
      symbol                                               : Symbol19 ]

EncodeMarketDataIncrementalDepthMessage(message) ==
    message.firstBookUpdateId
        \o message.lastBookUpdateId
        \o message.priceExponent
        \o message.qtyExponent
        \o EncodeMarketDataIncrementalDepthMessageMDEntriesBidsGroups(message.marketDataIncrementalDepthMessageMDEntriesBidsGroups)
        \o EncodeMarketDataIncrementalDepthMessageMDEntriesAsksGroups(message.marketDataIncrementalDepthMessageMDEntriesAsksGroups)
        \o EncodeSymbol19(message.symbol)

DecodeMarketDataIncrementalDepthMessage(bytes) ==
    LET firstBookUpdateId == ReadBytes(bytes, 8) IN IF ~firstBookUpdateId.ok THEN Fail ELSE
    LET lastBookUpdateId == ReadBytes(firstBookUpdateId.rest, 8) IN IF ~lastBookUpdateId.ok THEN Fail ELSE
    LET priceExponent == ReadBytes(lastBookUpdateId.rest, 1) IN IF ~priceExponent.ok THEN Fail ELSE
    LET qtyExponent == ReadBytes(priceExponent.rest, 1) IN IF ~qtyExponent.ok THEN Fail ELSE
    LET marketDataIncrementalDepthMessageMDEntriesBidsGroups == DecodeMarketDataIncrementalDepthMessageMDEntriesBidsGroups(qtyExponent.rest) IN IF ~marketDataIncrementalDepthMessageMDEntriesBidsGroups.ok THEN Fail ELSE
    LET marketDataIncrementalDepthMessageMDEntriesAsksGroups == DecodeMarketDataIncrementalDepthMessageMDEntriesAsksGroups(marketDataIncrementalDepthMessageMDEntriesBidsGroups.rest) IN IF ~marketDataIncrementalDepthMessageMDEntriesAsksGroups.ok THEN Fail ELSE
    LET symbol == DecodeSymbol19(marketDataIncrementalDepthMessageMDEntriesAsksGroups.rest) IN IF ~symbol.ok THEN Fail ELSE
    Ok([ firstBookUpdateId                                    |-> firstBookUpdateId.value,
         lastBookUpdateId                                     |-> lastBookUpdateId.value,
         priceExponent                                        |-> priceExponent.value,
         qtyExponent                                          |-> qtyExponent.value,
         marketDataIncrementalDepthMessageMDEntriesBidsGroups |-> marketDataIncrementalDepthMessageMDEntriesBidsGroups.value,
         marketDataIncrementalDepthMessageMDEntriesAsksGroups |-> marketDataIncrementalDepthMessageMDEntriesAsksGroups.value,
         symbol                                               |-> symbol.value ], symbol.rest)

ZeroMarketDataIncrementalDepthMessage ==
    [ firstBookUpdateId                                    |-> [i \in 1 .. 8 |-> 0],
      lastBookUpdateId                                     |-> [i \in 1 .. 8 |-> 0],
      priceExponent                                        |-> [i \in 1 .. 1 |-> 0],
      qtyExponent                                          |-> [i \in 1 .. 1 |-> 0],
      marketDataIncrementalDepthMessageMDEntriesBidsGroups |-> ZeroMarketDataIncrementalDepthMessageMDEntriesBidsGroups,
      marketDataIncrementalDepthMessageMDEntriesAsksGroups |-> ZeroMarketDataIncrementalDepthMessageMDEntriesAsksGroups,
      symbol                                               |-> ZeroSymbol19 ]

(* Market Data Incremental Depth Message at zero, then each field in turn at the values it is checked at *)
CheckedMarketDataIncrementalDepthMessage ==
    { ZeroMarketDataIncrementalDepthMessage }
        \cup { [ZeroMarketDataIncrementalDepthMessage EXCEPT !.firstBookUpdateId = one] : one \in Sample(8) }
        \cup { [ZeroMarketDataIncrementalDepthMessage EXCEPT !.lastBookUpdateId = one] : one \in Sample(8) }
        \cup { [ZeroMarketDataIncrementalDepthMessage EXCEPT !.priceExponent = one] : one \in Sample(1) }
        \cup { [ZeroMarketDataIncrementalDepthMessage EXCEPT !.qtyExponent = one] : one \in Sample(1) }
        \cup { [ZeroMarketDataIncrementalDepthMessage EXCEPT !.marketDataIncrementalDepthMessageMDEntriesBidsGroups = one] : one \in CheckedMarketDataIncrementalDepthMessageMDEntriesBidsGroups }
        \cup { [ZeroMarketDataIncrementalDepthMessage EXCEPT !.marketDataIncrementalDepthMessageMDEntriesAsksGroups = one] : one \in CheckedMarketDataIncrementalDepthMessageMDEntriesAsksGroups }
        \cup { [ZeroMarketDataIncrementalDepthMessage EXCEPT !.symbol = one] : one \in CheckedSymbol19 }

(***************************************************************************)
(* Headline                                                                *)
(***************************************************************************)

Headline ==
    [ headlineData : SampleBytes ]

EncodeHeadline(message) ==
    EncodeUIntLE(Len(message.headlineData), 2)
        \o message.headlineData

DecodeHeadline(bytes) ==
    LET headlineLength == ReadUIntLE(bytes, 2) IN IF ~headlineLength.ok THEN Fail ELSE
    LET headlineData == ReadBytes(headlineLength.rest, headlineLength.value) IN IF ~headlineData.ok THEN Fail ELSE
    Ok([ headlineData |-> headlineData.value ], headlineData.rest)

ZeroHeadline ==
    [ headlineData |-> << >> ]

(* Headline at zero, then each field in turn at the values it is checked at *)
CheckedHeadline ==
    { ZeroHeadline }
        \cup { [ZeroHeadline EXCEPT !.headlineData = one] : one \in SampleBytes }

(***************************************************************************)
(* News Message                                                            *)
(***************************************************************************)

NewsMessage ==
    [ headline : Headline ]

EncodeNewsMessage(message) ==
    EncodeHeadline(message.headline)

DecodeNewsMessage(bytes) ==
    LET headline == DecodeHeadline(bytes) IN IF ~headline.ok THEN Fail ELSE
    Ok([ headline |-> headline.value ], headline.rest)

ZeroNewsMessage ==
    [ headline |-> ZeroHeadline ]

(* News Message at zero, then each field in turn at the values it is checked at *)
CheckedNewsMessage ==
    { ZeroNewsMessage }
        \cup { [ZeroNewsMessage EXCEPT !.headline = one] : one \in CheckedHeadline }

(***************************************************************************)
(* Payload, selected by Template Id                                        *)
(***************************************************************************)

HeartbeatMessageCode == 20001  \* 0x4e21
TestRequestMessageCode == 20002  \* 0x4e22
RejectMessageCode == 20003  \* 0x4e23
LogoutMessageCode == 20004  \* 0x4e24
ExecutionReportAckMessageCode == 198  \* 0xc6
ExecutionReportMessageCode == 98  \* 0x62
OrderCancelRejectMessageCode == 96  \* 0x60
OrderCancelRequestAndNewOrderSingleMessageCode == 97  \* 0x61
LogonMessageCode == 20008  \* 0x4e28
LogonAckMessageCode == 20009  \* 0x4e29
NewOrderSingleMessageCode == 99  \* 0x63
NewOrderListMessageCode == 100  \* 0x64
OrderCancelRequestMessageCode == 101  \* 0x65
ListStatusMessageCode == 102  \* 0x66
OrderMassCancelRequestMessageCode == 103  \* 0x67
OrderMassCancelReportMessageCode == 104  \* 0x68
OrderAmendKeepPriorityRequestMessageCode == 105  \* 0x69
OrderAmendRejectMessageCode == 106  \* 0x6a
LimitQueryMessageCode == 120  \* 0x78
LimitResponseMessageCode == 121  \* 0x79
InstrumentListRequestMessageCode == 200  \* 0xc8
InstrumentListMessageCode == 201  \* 0xc9
MarketDataRequestMessageCode == 202  \* 0xca
MarketDataRequestRejectMessageCode == 203  \* 0xcb
MarketDataSnapshotMessageCode == 204  \* 0xcc
MarketDataIncrementalTradeMessageCode == 205  \* 0xcd
MarketDataIncrementalBookTickerMessageCode == 206  \* 0xce
MarketDataIncrementalDepthMessageCode == 207  \* 0xcf
NewsMessageCode == 20100  \* 0x4e84

Payload ==
    [ tag : {HeartbeatMessageCode}, body : HeartbeatMessage ]
        \cup [ tag : {TestRequestMessageCode}, body : TestRequestMessage ]
        \cup [ tag : {RejectMessageCode}, body : RejectMessage ]
        \cup [ tag : {LogoutMessageCode}, body : LogoutMessage ]
        \cup [ tag : {ExecutionReportAckMessageCode}, body : ExecutionReportAckMessage ]
        \cup [ tag : {ExecutionReportMessageCode}, body : ExecutionReportMessage ]
        \cup [ tag : {OrderCancelRejectMessageCode}, body : OrderCancelRejectMessage ]
        \cup [ tag : {OrderCancelRequestAndNewOrderSingleMessageCode}, body : OrderCancelRequestAndNewOrderSingleMessage ]
        \cup [ tag : {LogonMessageCode}, body : LogonMessage ]
        \cup [ tag : {LogonAckMessageCode}, body : LogonAckMessage ]
        \cup [ tag : {NewOrderSingleMessageCode}, body : NewOrderSingleMessage ]
        \cup [ tag : {NewOrderListMessageCode}, body : NewOrderListMessage ]
        \cup [ tag : {OrderCancelRequestMessageCode}, body : OrderCancelRequestMessage ]
        \cup [ tag : {ListStatusMessageCode}, body : ListStatusMessage ]
        \cup [ tag : {OrderMassCancelRequestMessageCode}, body : OrderMassCancelRequestMessage ]
        \cup [ tag : {OrderMassCancelReportMessageCode}, body : OrderMassCancelReportMessage ]
        \cup [ tag : {OrderAmendKeepPriorityRequestMessageCode}, body : OrderAmendKeepPriorityRequestMessage ]
        \cup [ tag : {OrderAmendRejectMessageCode}, body : OrderAmendRejectMessage ]
        \cup [ tag : {LimitQueryMessageCode}, body : LimitQueryMessage ]
        \cup [ tag : {LimitResponseMessageCode}, body : LimitResponseMessage ]
        \cup [ tag : {InstrumentListRequestMessageCode}, body : InstrumentListRequestMessage ]
        \cup [ tag : {InstrumentListMessageCode}, body : InstrumentListMessage ]
        \cup [ tag : {MarketDataRequestMessageCode}, body : MarketDataRequestMessage ]
        \cup [ tag : {MarketDataRequestRejectMessageCode}, body : MarketDataRequestRejectMessage ]
        \cup [ tag : {MarketDataSnapshotMessageCode}, body : MarketDataSnapshotMessage ]
        \cup [ tag : {MarketDataIncrementalTradeMessageCode}, body : MarketDataIncrementalTradeMessage ]
        \cup [ tag : {MarketDataIncrementalBookTickerMessageCode}, body : MarketDataIncrementalBookTickerMessage ]
        \cup [ tag : {MarketDataIncrementalDepthMessageCode}, body : MarketDataIncrementalDepthMessage ]
        \cup [ tag : {NewsMessageCode}, body : NewsMessage ]

EncodePayload(message) ==
    CASE message.tag = HeartbeatMessageCode -> EncodeHeartbeatMessage(message.body)
      [] message.tag = TestRequestMessageCode -> EncodeTestRequestMessage(message.body)
      [] message.tag = RejectMessageCode -> EncodeRejectMessage(message.body)
      [] message.tag = LogoutMessageCode -> EncodeLogoutMessage(message.body)
      [] message.tag = ExecutionReportAckMessageCode -> EncodeExecutionReportAckMessage(message.body)
      [] message.tag = ExecutionReportMessageCode -> EncodeExecutionReportMessage(message.body)
      [] message.tag = OrderCancelRejectMessageCode -> EncodeOrderCancelRejectMessage(message.body)
      [] message.tag = OrderCancelRequestAndNewOrderSingleMessageCode -> EncodeOrderCancelRequestAndNewOrderSingleMessage(message.body)
      [] message.tag = LogonMessageCode -> EncodeLogonMessage(message.body)
      [] message.tag = LogonAckMessageCode -> EncodeLogonAckMessage(message.body)
      [] message.tag = NewOrderSingleMessageCode -> EncodeNewOrderSingleMessage(message.body)
      [] message.tag = NewOrderListMessageCode -> EncodeNewOrderListMessage(message.body)
      [] message.tag = OrderCancelRequestMessageCode -> EncodeOrderCancelRequestMessage(message.body)
      [] message.tag = ListStatusMessageCode -> EncodeListStatusMessage(message.body)
      [] message.tag = OrderMassCancelRequestMessageCode -> EncodeOrderMassCancelRequestMessage(message.body)
      [] message.tag = OrderMassCancelReportMessageCode -> EncodeOrderMassCancelReportMessage(message.body)
      [] message.tag = OrderAmendKeepPriorityRequestMessageCode -> EncodeOrderAmendKeepPriorityRequestMessage(message.body)
      [] message.tag = OrderAmendRejectMessageCode -> EncodeOrderAmendRejectMessage(message.body)
      [] message.tag = LimitQueryMessageCode -> EncodeLimitQueryMessage(message.body)
      [] message.tag = LimitResponseMessageCode -> EncodeLimitResponseMessage(message.body)
      [] message.tag = InstrumentListRequestMessageCode -> EncodeInstrumentListRequestMessage(message.body)
      [] message.tag = InstrumentListMessageCode -> EncodeInstrumentListMessage(message.body)
      [] message.tag = MarketDataRequestMessageCode -> EncodeMarketDataRequestMessage(message.body)
      [] message.tag = MarketDataRequestRejectMessageCode -> EncodeMarketDataRequestRejectMessage(message.body)
      [] message.tag = MarketDataSnapshotMessageCode -> EncodeMarketDataSnapshotMessage(message.body)
      [] message.tag = MarketDataIncrementalTradeMessageCode -> EncodeMarketDataIncrementalTradeMessage(message.body)
      [] message.tag = MarketDataIncrementalBookTickerMessageCode -> EncodeMarketDataIncrementalBookTickerMessage(message.body)
      [] message.tag = MarketDataIncrementalDepthMessageCode -> EncodeMarketDataIncrementalDepthMessage(message.body)
      [] message.tag = NewsMessageCode -> EncodeNewsMessage(message.body)

DecodePayload(tag, bytes) ==
    LET read ==
            CASE tag = HeartbeatMessageCode -> DecodeHeartbeatMessage(bytes)
              [] tag = TestRequestMessageCode -> DecodeTestRequestMessage(bytes)
              [] tag = RejectMessageCode -> DecodeRejectMessage(bytes)
              [] tag = LogoutMessageCode -> DecodeLogoutMessage(bytes)
              [] tag = ExecutionReportAckMessageCode -> DecodeExecutionReportAckMessage(bytes)
              [] tag = ExecutionReportMessageCode -> DecodeExecutionReportMessage(bytes)
              [] tag = OrderCancelRejectMessageCode -> DecodeOrderCancelRejectMessage(bytes)
              [] tag = OrderCancelRequestAndNewOrderSingleMessageCode -> DecodeOrderCancelRequestAndNewOrderSingleMessage(bytes)
              [] tag = LogonMessageCode -> DecodeLogonMessage(bytes)
              [] tag = LogonAckMessageCode -> DecodeLogonAckMessage(bytes)
              [] tag = NewOrderSingleMessageCode -> DecodeNewOrderSingleMessage(bytes)
              [] tag = NewOrderListMessageCode -> DecodeNewOrderListMessage(bytes)
              [] tag = OrderCancelRequestMessageCode -> DecodeOrderCancelRequestMessage(bytes)
              [] tag = ListStatusMessageCode -> DecodeListStatusMessage(bytes)
              [] tag = OrderMassCancelRequestMessageCode -> DecodeOrderMassCancelRequestMessage(bytes)
              [] tag = OrderMassCancelReportMessageCode -> DecodeOrderMassCancelReportMessage(bytes)
              [] tag = OrderAmendKeepPriorityRequestMessageCode -> DecodeOrderAmendKeepPriorityRequestMessage(bytes)
              [] tag = OrderAmendRejectMessageCode -> DecodeOrderAmendRejectMessage(bytes)
              [] tag = LimitQueryMessageCode -> DecodeLimitQueryMessage(bytes)
              [] tag = LimitResponseMessageCode -> DecodeLimitResponseMessage(bytes)
              [] tag = InstrumentListRequestMessageCode -> DecodeInstrumentListRequestMessage(bytes)
              [] tag = InstrumentListMessageCode -> DecodeInstrumentListMessage(bytes)
              [] tag = MarketDataRequestMessageCode -> DecodeMarketDataRequestMessage(bytes)
              [] tag = MarketDataRequestRejectMessageCode -> DecodeMarketDataRequestRejectMessage(bytes)
              [] tag = MarketDataSnapshotMessageCode -> DecodeMarketDataSnapshotMessage(bytes)
              [] tag = MarketDataIncrementalTradeMessageCode -> DecodeMarketDataIncrementalTradeMessage(bytes)
              [] tag = MarketDataIncrementalBookTickerMessageCode -> DecodeMarketDataIncrementalBookTickerMessage(bytes)
              [] tag = MarketDataIncrementalDepthMessageCode -> DecodeMarketDataIncrementalDepthMessage(bytes)
              [] tag = NewsMessageCode -> DecodeNewsMessage(bytes)
              [] OTHER -> Fail
    IN  IF ~read.ok THEN Fail ELSE Ok([tag |-> tag, body |-> read.value], read.rest)

ZeroPayload == [tag |-> HeartbeatMessageCode, body |-> ZeroHeartbeatMessage]

(* Each Payload in turn, at the values the message it names is checked at *)
CheckedPayload ==
    { [tag |-> HeartbeatMessageCode, body |-> one] : one \in CheckedHeartbeatMessage }
        \cup { [tag |-> TestRequestMessageCode, body |-> one] : one \in CheckedTestRequestMessage }
        \cup { [tag |-> RejectMessageCode, body |-> one] : one \in CheckedRejectMessage }
        \cup { [tag |-> LogoutMessageCode, body |-> one] : one \in CheckedLogoutMessage }
        \cup { [tag |-> ExecutionReportAckMessageCode, body |-> one] : one \in CheckedExecutionReportAckMessage }
        \cup { [tag |-> ExecutionReportMessageCode, body |-> one] : one \in CheckedExecutionReportMessage }
        \cup { [tag |-> OrderCancelRejectMessageCode, body |-> one] : one \in CheckedOrderCancelRejectMessage }
        \cup { [tag |-> OrderCancelRequestAndNewOrderSingleMessageCode, body |-> one] : one \in CheckedOrderCancelRequestAndNewOrderSingleMessage }
        \cup { [tag |-> LogonMessageCode, body |-> one] : one \in CheckedLogonMessage }
        \cup { [tag |-> LogonAckMessageCode, body |-> one] : one \in CheckedLogonAckMessage }
        \cup { [tag |-> NewOrderSingleMessageCode, body |-> one] : one \in CheckedNewOrderSingleMessage }
        \cup { [tag |-> NewOrderListMessageCode, body |-> one] : one \in CheckedNewOrderListMessage }
        \cup { [tag |-> OrderCancelRequestMessageCode, body |-> one] : one \in CheckedOrderCancelRequestMessage }
        \cup { [tag |-> ListStatusMessageCode, body |-> one] : one \in CheckedListStatusMessage }
        \cup { [tag |-> OrderMassCancelRequestMessageCode, body |-> one] : one \in CheckedOrderMassCancelRequestMessage }
        \cup { [tag |-> OrderMassCancelReportMessageCode, body |-> one] : one \in CheckedOrderMassCancelReportMessage }
        \cup { [tag |-> OrderAmendKeepPriorityRequestMessageCode, body |-> one] : one \in CheckedOrderAmendKeepPriorityRequestMessage }
        \cup { [tag |-> OrderAmendRejectMessageCode, body |-> one] : one \in CheckedOrderAmendRejectMessage }
        \cup { [tag |-> LimitQueryMessageCode, body |-> one] : one \in CheckedLimitQueryMessage }
        \cup { [tag |-> LimitResponseMessageCode, body |-> one] : one \in CheckedLimitResponseMessage }
        \cup { [tag |-> InstrumentListRequestMessageCode, body |-> one] : one \in CheckedInstrumentListRequestMessage }
        \cup { [tag |-> InstrumentListMessageCode, body |-> one] : one \in CheckedInstrumentListMessage }
        \cup { [tag |-> MarketDataRequestMessageCode, body |-> one] : one \in CheckedMarketDataRequestMessage }
        \cup { [tag |-> MarketDataRequestRejectMessageCode, body |-> one] : one \in CheckedMarketDataRequestRejectMessage }
        \cup { [tag |-> MarketDataSnapshotMessageCode, body |-> one] : one \in CheckedMarketDataSnapshotMessage }
        \cup { [tag |-> MarketDataIncrementalTradeMessageCode, body |-> one] : one \in CheckedMarketDataIncrementalTradeMessage }
        \cup { [tag |-> MarketDataIncrementalBookTickerMessageCode, body |-> one] : one \in CheckedMarketDataIncrementalBookTickerMessage }
        \cup { [tag |-> MarketDataIncrementalDepthMessageCode, body |-> one] : one \in CheckedMarketDataIncrementalDepthMessage }
        \cup { [tag |-> NewsMessageCode, body |-> one] : one \in CheckedNewsMessage }

(***************************************************************************)
(* Message, framed by Message Length                                       *)
(***************************************************************************)

Message ==
    [ encodingType : Sample(2),
      blockLength  : Sample(2),
      schemaId     : Sample(2),
      version      : Sample(2),
      seqNum       : Sample(4),
      sendingTime  : Sample(8),
      payload      : Payload ]

EncodeMessageBody(message) ==
    message.encodingType
        \o message.blockLength
        \o EncodeUIntLE(message.payload.tag, 2)
        \o message.schemaId
        \o message.version
        \o message.seqNum
        \o message.sendingTime
        \o EncodePayload(message.payload)

(* Message Length counts the bytes it frames, so it is written from them *)
EncodeMessage(message) ==
    LET body == EncodeMessageBody(message)
    IN  EncodeUIntLE(Len(body) + 4, 4) \o body

DecodeMessageBody(bytes) ==
    LET encodingType == ReadBytes(bytes, 2) IN IF ~encodingType.ok THEN Fail ELSE
    LET blockLength == ReadBytes(encodingType.rest, 2) IN IF ~blockLength.ok THEN Fail ELSE
    LET templateId == ReadUIntLE(blockLength.rest, 2) IN IF ~templateId.ok THEN Fail ELSE
    LET schemaId == ReadBytes(templateId.rest, 2) IN IF ~schemaId.ok THEN Fail ELSE
    LET version == ReadBytes(schemaId.rest, 2) IN IF ~version.ok THEN Fail ELSE
    LET seqNum == ReadBytes(version.rest, 4) IN IF ~seqNum.ok THEN Fail ELSE
    LET sendingTime == ReadBytes(seqNum.rest, 8) IN IF ~sendingTime.ok THEN Fail ELSE
    LET payload == DecodePayload(templateId.value, sendingTime.rest) IN IF ~payload.ok THEN Fail ELSE
    Ok([ encodingType |-> encodingType.value,
         blockLength  |-> blockLength.value,
         schemaId     |-> schemaId.value,
         version      |-> version.value,
         seqNum       |-> seqNum.value,
         sendingTime  |-> sendingTime.value,
         payload      |-> payload.value ], payload.rest)

DecodeMessage(bytes) ==
    LET length == ReadUIntLE(bytes, 4) IN IF ~length.ok THEN Fail ELSE
    LET size == length.value - 4 IN
    IF size < 0 \/ Len(length.rest) < size THEN Fail ELSE
    LET framed == SubSeq(length.rest, 1, size)
        beyond == SubSeq(length.rest, size + 1, Len(length.rest))
        body   == DecodeMessageBody(framed)
    IN  IF ~body.ok \/ body.rest # << >> THEN Fail ELSE
    Ok(body.value, beyond)

ZeroMessage ==
    [ encodingType |-> [i \in 1 .. 2 |-> 0],
      blockLength  |-> [i \in 1 .. 2 |-> 0],
      schemaId     |-> [i \in 1 .. 2 |-> 0],
      version      |-> [i \in 1 .. 2 |-> 0],
      seqNum       |-> [i \in 1 .. 4 |-> 0],
      sendingTime  |-> [i \in 1 .. 8 |-> 0],
      payload      |-> ZeroPayload ]

(* Message at zero, then each field in turn at the values it is checked at *)
CheckedMessage ==
    { ZeroMessage }
        \cup { [ZeroMessage EXCEPT !.encodingType = one] : one \in Sample(2) }
        \cup { [ZeroMessage EXCEPT !.blockLength = one] : one \in Sample(2) }
        \cup { [ZeroMessage EXCEPT !.schemaId = one] : one \in Sample(2) }
        \cup { [ZeroMessage EXCEPT !.version = one] : one \in Sample(2) }
        \cup { [ZeroMessage EXCEPT !.seqNum = one] : one \in Sample(4) }
        \cup { [ZeroMessage EXCEPT !.sendingTime = one] : one \in Sample(8) }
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
    { [ZeroMessage EXCEPT !.payload = [tag |-> HeartbeatMessageCode, body |-> ZeroHeartbeatMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> TestRequestMessageCode, body |-> ZeroTestRequestMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> RejectMessageCode, body |-> ZeroRejectMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> LogoutMessageCode, body |-> ZeroLogoutMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> ExecutionReportAckMessageCode, body |-> ZeroExecutionReportAckMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> ExecutionReportMessageCode, body |-> ZeroExecutionReportMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> OrderCancelRejectMessageCode, body |-> ZeroOrderCancelRejectMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> OrderCancelRequestAndNewOrderSingleMessageCode, body |-> ZeroOrderCancelRequestAndNewOrderSingleMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> LogonMessageCode, body |-> ZeroLogonMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> LogonAckMessageCode, body |-> ZeroLogonAckMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> NewOrderSingleMessageCode, body |-> ZeroNewOrderSingleMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> NewOrderListMessageCode, body |-> ZeroNewOrderListMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> OrderCancelRequestMessageCode, body |-> ZeroOrderCancelRequestMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> ListStatusMessageCode, body |-> ZeroListStatusMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> OrderMassCancelRequestMessageCode, body |-> ZeroOrderMassCancelRequestMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> OrderMassCancelReportMessageCode, body |-> ZeroOrderMassCancelReportMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> OrderAmendKeepPriorityRequestMessageCode, body |-> ZeroOrderAmendKeepPriorityRequestMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> OrderAmendRejectMessageCode, body |-> ZeroOrderAmendRejectMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> LimitQueryMessageCode, body |-> ZeroLimitQueryMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> LimitResponseMessageCode, body |-> ZeroLimitResponseMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> InstrumentListRequestMessageCode, body |-> ZeroInstrumentListRequestMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> InstrumentListMessageCode, body |-> ZeroInstrumentListMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> MarketDataRequestMessageCode, body |-> ZeroMarketDataRequestMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> MarketDataRequestRejectMessageCode, body |-> ZeroMarketDataRequestRejectMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> MarketDataSnapshotMessageCode, body |-> ZeroMarketDataSnapshotMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> MarketDataIncrementalTradeMessageCode, body |-> ZeroMarketDataIncrementalTradeMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> MarketDataIncrementalBookTickerMessageCode, body |-> ZeroMarketDataIncrementalBookTickerMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> MarketDataIncrementalDepthMessageCode, body |-> ZeroMarketDataIncrementalDepthMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> NewsMessageCode, body |-> ZeroNewsMessage]] }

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

(* Every Test Req Id decodes back to what was encoded, and leaves nothing over *)
RoundTripTestReqId ==
    \A message \in CheckedTestReqId :
        LET read == DecodeTestReqId(EncodeTestReqId(message))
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

(* Every Test Req Id decodes back to what was encoded, and leaves nothing over *)
RoundTripTestReqId2 ==
    \A message \in CheckedTestReqId2 :
        LET read == DecodeTestReqId2(EncodeTestReqId2(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Test Request Message decodes back to what was encoded, and leaves nothing over *)
RoundTripTestRequestMessage ==
    \A message \in CheckedTestRequestMessage :
        LET read == DecodeTestRequestMessage(EncodeTestRequestMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Ref Msg Type decodes back to what was encoded, and leaves nothing over *)
RoundTripRefMsgType ==
    \A message \in CheckedRefMsgType :
        LET read == DecodeRefMsgType(EncodeRefMsgType(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Text decodes back to what was encoded, and leaves nothing over *)
RoundTripText ==
    \A message \in CheckedText :
        LET read == DecodeText(EncodeText(message))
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

(* Every Text decodes back to what was encoded, and leaves nothing over *)
RoundTripText2 ==
    \A message \in CheckedText2 :
        LET read == DecodeText2(EncodeText2(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Logout Message decodes back to what was encoded, and leaves nothing over *)
RoundTripLogoutMessage ==
    \A message \in CheckedLogoutMessage :
        LET read == DecodeLogoutMessage(EncodeLogoutMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Cl Ord Id decodes back to what was encoded, and leaves nothing over *)
RoundTripClOrdId ==
    \A message \in CheckedClOrdId :
        LET read == DecodeClOrdId(EncodeClOrdId(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Symbol decodes back to what was encoded, and leaves nothing over *)
RoundTripSymbol ==
    \A message \in CheckedSymbol :
        LET read == DecodeSymbol(EncodeSymbol(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Error Text decodes back to what was encoded, and leaves nothing over *)
RoundTripErrorText ==
    \A message \in CheckedErrorText :
        LET read == DecodeErrorText(EncodeErrorText(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Execution Report Ack Message decodes back to what was encoded, and leaves nothing over *)
RoundTripExecutionReportAckMessage ==
    \A message \in CheckedExecutionReportAckMessage :
        LET read == DecodeExecutionReportAckMessage(EncodeExecutionReportAckMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Misc Fee Curr decodes back to what was encoded, and leaves nothing over *)
RoundTripMiscFeeCurr ==
    \A message \in CheckedMiscFeeCurr :
        LET read == DecodeMiscFeeCurr(EncodeMiscFeeCurr(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Execution Report Message Misc Fees Group decodes back to what was encoded, and leaves nothing over *)
RoundTripExecutionReportMessageMiscFeesGroup ==
    \A message \in CheckedExecutionReportMessageMiscFeesGroup :
        LET read == DecodeExecutionReportMessageMiscFeesGroup(EncodeExecutionReportMessageMiscFeesGroup(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Execution Report Message Misc Fees Groups decodes back to what was encoded, and leaves nothing over *)
RoundTripExecutionReportMessageMiscFeesGroups ==
    \A message \in CheckedExecutionReportMessageMiscFeesGroups :
        LET read == DecodeExecutionReportMessageMiscFeesGroups(EncodeExecutionReportMessageMiscFeesGroups(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Cl Ord Id decodes back to what was encoded, and leaves nothing over *)
RoundTripClOrdId2 ==
    \A message \in CheckedClOrdId2 :
        LET read == DecodeClOrdId2(EncodeClOrdId2(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Orig Cl Ord Id decodes back to what was encoded, and leaves nothing over *)
RoundTripOrigClOrdId ==
    \A message \in CheckedOrigClOrdId :
        LET read == DecodeOrigClOrdId(EncodeOrigClOrdId(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Symbol decodes back to what was encoded, and leaves nothing over *)
RoundTripSymbol2 ==
    \A message \in CheckedSymbol2 :
        LET read == DecodeSymbol2(EncodeSymbol2(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Secondary Symbol decodes back to what was encoded, and leaves nothing over *)
RoundTripSecondarySymbol ==
    \A message \in CheckedSecondarySymbol :
        LET read == DecodeSecondarySymbol(EncodeSecondarySymbol(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Counter Symbol decodes back to what was encoded, and leaves nothing over *)
RoundTripCounterSymbol ==
    \A message \in CheckedCounterSymbol :
        LET read == DecodeCounterSymbol(EncodeCounterSymbol(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Error Text decodes back to what was encoded, and leaves nothing over *)
RoundTripErrorText2 ==
    \A message \in CheckedErrorText2 :
        LET read == DecodeErrorText2(EncodeErrorText2(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Execution Report Message decodes back to what was encoded, and leaves nothing over *)
RoundTripExecutionReportMessage ==
    \A message \in CheckedExecutionReportMessage :
        LET read == DecodeExecutionReportMessage(EncodeExecutionReportMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Cl Ord Id decodes back to what was encoded, and leaves nothing over *)
RoundTripClOrdId3 ==
    \A message \in CheckedClOrdId3 :
        LET read == DecodeClOrdId3(EncodeClOrdId3(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Orig Cl Ord Id decodes back to what was encoded, and leaves nothing over *)
RoundTripOrigClOrdId2 ==
    \A message \in CheckedOrigClOrdId2 :
        LET read == DecodeOrigClOrdId2(EncodeOrigClOrdId2(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Orig Cl List Id decodes back to what was encoded, and leaves nothing over *)
RoundTripOrigClListId ==
    \A message \in CheckedOrigClListId :
        LET read == DecodeOrigClListId(EncodeOrigClListId(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Symbol decodes back to what was encoded, and leaves nothing over *)
RoundTripSymbol3 ==
    \A message \in CheckedSymbol3 :
        LET read == DecodeSymbol3(EncodeSymbol3(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Error Text decodes back to what was encoded, and leaves nothing over *)
RoundTripErrorText3 ==
    \A message \in CheckedErrorText3 :
        LET read == DecodeErrorText3(EncodeErrorText3(message))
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

(* Every Cancel Cl Ord Id decodes back to what was encoded, and leaves nothing over *)
RoundTripCancelClOrdId ==
    \A message \in CheckedCancelClOrdId :
        LET read == DecodeCancelClOrdId(EncodeCancelClOrdId(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Orig Cl Ord Id decodes back to what was encoded, and leaves nothing over *)
RoundTripOrigClOrdId3 ==
    \A message \in CheckedOrigClOrdId3 :
        LET read == DecodeOrigClOrdId3(EncodeOrigClOrdId3(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Cl Ord Id decodes back to what was encoded, and leaves nothing over *)
RoundTripClOrdId4 ==
    \A message \in CheckedClOrdId4 :
        LET read == DecodeClOrdId4(EncodeClOrdId4(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Symbol decodes back to what was encoded, and leaves nothing over *)
RoundTripSymbol4 ==
    \A message \in CheckedSymbol4 :
        LET read == DecodeSymbol4(EncodeSymbol4(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Order Cancel Request And New Order Single Message decodes back to what was encoded, and leaves nothing over *)
RoundTripOrderCancelRequestAndNewOrderSingleMessage ==
    \A message \in CheckedOrderCancelRequestAndNewOrderSingleMessage :
        LET read == DecodeOrderCancelRequestAndNewOrderSingleMessage(EncodeOrderCancelRequestAndNewOrderSingleMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Sender Comp Id decodes back to what was encoded, and leaves nothing over *)
RoundTripSenderCompId ==
    \A message \in CheckedSenderCompId :
        LET read == DecodeSenderCompId(EncodeSenderCompId(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Target Comp Id decodes back to what was encoded, and leaves nothing over *)
RoundTripTargetCompId ==
    \A message \in CheckedTargetCompId :
        LET read == DecodeTargetCompId(EncodeTargetCompId(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Raw Data decodes back to what was encoded, and leaves nothing over *)
RoundTripRawData ==
    \A message \in CheckedRawData :
        LET read == DecodeRawData(EncodeRawData(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Username decodes back to what was encoded, and leaves nothing over *)
RoundTripUsername ==
    \A message \in CheckedUsername :
        LET read == DecodeUsername(EncodeUsername(message))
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

(* Every Uuid decodes back to what was encoded, and leaves nothing over *)
RoundTripUuid ==
    \A message \in CheckedUuid :
        LET read == DecodeUuid(EncodeUuid(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Logon Ack Message decodes back to what was encoded, and leaves nothing over *)
RoundTripLogonAckMessage ==
    \A message \in CheckedLogonAckMessage :
        LET read == DecodeLogonAckMessage(EncodeLogonAckMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Cl Ord Id decodes back to what was encoded, and leaves nothing over *)
RoundTripClOrdId5 ==
    \A message \in CheckedClOrdId5 :
        LET read == DecodeClOrdId5(EncodeClOrdId5(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Symbol decodes back to what was encoded, and leaves nothing over *)
RoundTripSymbol5 ==
    \A message \in CheckedSymbol5 :
        LET read == DecodeSymbol5(EncodeSymbol5(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every New Order Single Message decodes back to what was encoded, and leaves nothing over *)
RoundTripNewOrderSingleMessage ==
    \A message \in CheckedNewOrderSingleMessage :
        LET read == DecodeNewOrderSingleMessage(EncodeNewOrderSingleMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every New Order List Message List Triggering Instructions Group decodes back to what was encoded, and leaves nothing over *)
RoundTripNewOrderListMessageListTriggeringInstructionsGroup ==
    \A message \in CheckedNewOrderListMessageListTriggeringInstructionsGroup :
        LET read == DecodeNewOrderListMessageListTriggeringInstructionsGroup(EncodeNewOrderListMessageListTriggeringInstructionsGroup(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every New Order List Message List Triggering Instructions Groups decodes back to what was encoded, and leaves nothing over *)
RoundTripNewOrderListMessageListTriggeringInstructionsGroups ==
    \A message \in CheckedNewOrderListMessageListTriggeringInstructionsGroups :
        LET read == DecodeNewOrderListMessageListTriggeringInstructionsGroups(EncodeNewOrderListMessageListTriggeringInstructionsGroups(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Cl Ord Id decodes back to what was encoded, and leaves nothing over *)
RoundTripClOrdId6 ==
    \A message \in CheckedClOrdId6 :
        LET read == DecodeClOrdId6(EncodeClOrdId6(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Symbol decodes back to what was encoded, and leaves nothing over *)
RoundTripSymbol6 ==
    \A message \in CheckedSymbol6 :
        LET read == DecodeSymbol6(EncodeSymbol6(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every New Order List Message Orders Group decodes back to what was encoded, and leaves nothing over *)
RoundTripNewOrderListMessageOrdersGroup ==
    \A message \in CheckedNewOrderListMessageOrdersGroup :
        LET read == DecodeNewOrderListMessageOrdersGroup(EncodeNewOrderListMessageOrdersGroup(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every New Order List Message Orders Groups decodes back to what was encoded, and leaves nothing over *)
RoundTripNewOrderListMessageOrdersGroups ==
    \A message \in CheckedNewOrderListMessageOrdersGroups :
        LET read == DecodeNewOrderListMessageOrdersGroups(EncodeNewOrderListMessageOrdersGroups(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Cl List Id decodes back to what was encoded, and leaves nothing over *)
RoundTripClListId ==
    \A message \in CheckedClListId :
        LET read == DecodeClListId(EncodeClListId(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every New Order List Message decodes back to what was encoded, and leaves nothing over *)
RoundTripNewOrderListMessage ==
    \A message \in CheckedNewOrderListMessage :
        LET read == DecodeNewOrderListMessage(EncodeNewOrderListMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Cl Ord Id decodes back to what was encoded, and leaves nothing over *)
RoundTripClOrdId7 ==
    \A message \in CheckedClOrdId7 :
        LET read == DecodeClOrdId7(EncodeClOrdId7(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Orig Cl Ord Id decodes back to what was encoded, and leaves nothing over *)
RoundTripOrigClOrdId4 ==
    \A message \in CheckedOrigClOrdId4 :
        LET read == DecodeOrigClOrdId4(EncodeOrigClOrdId4(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Orig Cl List Id decodes back to what was encoded, and leaves nothing over *)
RoundTripOrigClListId2 ==
    \A message \in CheckedOrigClListId2 :
        LET read == DecodeOrigClListId2(EncodeOrigClListId2(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Symbol decodes back to what was encoded, and leaves nothing over *)
RoundTripSymbol7 ==
    \A message \in CheckedSymbol7 :
        LET read == DecodeSymbol7(EncodeSymbol7(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Order Cancel Request Message decodes back to what was encoded, and leaves nothing over *)
RoundTripOrderCancelRequestMessage ==
    \A message \in CheckedOrderCancelRequestMessage :
        LET read == DecodeOrderCancelRequestMessage(EncodeOrderCancelRequestMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every List Status Message List Triggering Instructions Group decodes back to what was encoded, and leaves nothing over *)
RoundTripListStatusMessageListTriggeringInstructionsGroup ==
    \A message \in CheckedListStatusMessageListTriggeringInstructionsGroup :
        LET read == DecodeListStatusMessageListTriggeringInstructionsGroup(EncodeListStatusMessageListTriggeringInstructionsGroup(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every List Status Message List Triggering Instructions Groups decodes back to what was encoded, and leaves nothing over *)
RoundTripListStatusMessageListTriggeringInstructionsGroups ==
    \A message \in CheckedListStatusMessageListTriggeringInstructionsGroups :
        LET read == DecodeListStatusMessageListTriggeringInstructionsGroups(EncodeListStatusMessageListTriggeringInstructionsGroups(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Cl Ord Id decodes back to what was encoded, and leaves nothing over *)
RoundTripClOrdId8 ==
    \A message \in CheckedClOrdId8 :
        LET read == DecodeClOrdId8(EncodeClOrdId8(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Symbol decodes back to what was encoded, and leaves nothing over *)
RoundTripSymbol8 ==
    \A message \in CheckedSymbol8 :
        LET read == DecodeSymbol8(EncodeSymbol8(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Error Text decodes back to what was encoded, and leaves nothing over *)
RoundTripErrorText4 ==
    \A message \in CheckedErrorText4 :
        LET read == DecodeErrorText4(EncodeErrorText4(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every List Status Message Orders Group decodes back to what was encoded, and leaves nothing over *)
RoundTripListStatusMessageOrdersGroup ==
    \A message \in CheckedListStatusMessageOrdersGroup :
        LET read == DecodeListStatusMessageOrdersGroup(EncodeListStatusMessageOrdersGroup(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every List Status Message Orders Groups decodes back to what was encoded, and leaves nothing over *)
RoundTripListStatusMessageOrdersGroups ==
    \A message \in CheckedListStatusMessageOrdersGroups :
        LET read == DecodeListStatusMessageOrdersGroups(EncodeListStatusMessageOrdersGroups(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Cl List Id decodes back to what was encoded, and leaves nothing over *)
RoundTripClListId2 ==
    \A message \in CheckedClListId2 :
        LET read == DecodeClListId2(EncodeClListId2(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Orig Cl List Id decodes back to what was encoded, and leaves nothing over *)
RoundTripOrigClListId3 ==
    \A message \in CheckedOrigClListId3 :
        LET read == DecodeOrigClListId3(EncodeOrigClListId3(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every List Status Message decodes back to what was encoded, and leaves nothing over *)
RoundTripListStatusMessage ==
    \A message \in CheckedListStatusMessage :
        LET read == DecodeListStatusMessage(EncodeListStatusMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Symbol decodes back to what was encoded, and leaves nothing over *)
RoundTripSymbol9 ==
    \A message \in CheckedSymbol9 :
        LET read == DecodeSymbol9(EncodeSymbol9(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Cl Ord Id decodes back to what was encoded, and leaves nothing over *)
RoundTripClOrdId9 ==
    \A message \in CheckedClOrdId9 :
        LET read == DecodeClOrdId9(EncodeClOrdId9(message))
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

(* Every Symbol decodes back to what was encoded, and leaves nothing over *)
RoundTripSymbol10 ==
    \A message \in CheckedSymbol10 :
        LET read == DecodeSymbol10(EncodeSymbol10(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Cl Ord Id decodes back to what was encoded, and leaves nothing over *)
RoundTripClOrdId10 ==
    \A message \in CheckedClOrdId10 :
        LET read == DecodeClOrdId10(EncodeClOrdId10(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Error Text decodes back to what was encoded, and leaves nothing over *)
RoundTripErrorText5 ==
    \A message \in CheckedErrorText5 :
        LET read == DecodeErrorText5(EncodeErrorText5(message))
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

(* Every Cl Ord Id decodes back to what was encoded, and leaves nothing over *)
RoundTripClOrdId11 ==
    \A message \in CheckedClOrdId11 :
        LET read == DecodeClOrdId11(EncodeClOrdId11(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Orig Cl Ord Id decodes back to what was encoded, and leaves nothing over *)
RoundTripOrigClOrdId5 ==
    \A message \in CheckedOrigClOrdId5 :
        LET read == DecodeOrigClOrdId5(EncodeOrigClOrdId5(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Symbol decodes back to what was encoded, and leaves nothing over *)
RoundTripSymbol11 ==
    \A message \in CheckedSymbol11 :
        LET read == DecodeSymbol11(EncodeSymbol11(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Order Amend Keep Priority Request Message decodes back to what was encoded, and leaves nothing over *)
RoundTripOrderAmendKeepPriorityRequestMessage ==
    \A message \in CheckedOrderAmendKeepPriorityRequestMessage :
        LET read == DecodeOrderAmendKeepPriorityRequestMessage(EncodeOrderAmendKeepPriorityRequestMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Cl Ord Id decodes back to what was encoded, and leaves nothing over *)
RoundTripClOrdId12 ==
    \A message \in CheckedClOrdId12 :
        LET read == DecodeClOrdId12(EncodeClOrdId12(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Orig Cl Ord Id decodes back to what was encoded, and leaves nothing over *)
RoundTripOrigClOrdId6 ==
    \A message \in CheckedOrigClOrdId6 :
        LET read == DecodeOrigClOrdId6(EncodeOrigClOrdId6(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Symbol decodes back to what was encoded, and leaves nothing over *)
RoundTripSymbol12 ==
    \A message \in CheckedSymbol12 :
        LET read == DecodeSymbol12(EncodeSymbol12(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Error Text decodes back to what was encoded, and leaves nothing over *)
RoundTripErrorText6 ==
    \A message \in CheckedErrorText6 :
        LET read == DecodeErrorText6(EncodeErrorText6(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Order Amend Reject Message decodes back to what was encoded, and leaves nothing over *)
RoundTripOrderAmendRejectMessage ==
    \A message \in CheckedOrderAmendRejectMessage :
        LET read == DecodeOrderAmendRejectMessage(EncodeOrderAmendRejectMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Req Id decodes back to what was encoded, and leaves nothing over *)
RoundTripReqId ==
    \A message \in CheckedReqId :
        LET read == DecodeReqId(EncodeReqId(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Limit Query Message decodes back to what was encoded, and leaves nothing over *)
RoundTripLimitQueryMessage ==
    \A message \in CheckedLimitQueryMessage :
        LET read == DecodeLimitQueryMessage(EncodeLimitQueryMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Limit Response Message Limit Indicators Group decodes back to what was encoded, and leaves nothing over *)
RoundTripLimitResponseMessageLimitIndicatorsGroup ==
    \A message \in CheckedLimitResponseMessageLimitIndicatorsGroup :
        LET read == DecodeLimitResponseMessageLimitIndicatorsGroup(EncodeLimitResponseMessageLimitIndicatorsGroup(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Limit Response Message Limit Indicators Groups decodes back to what was encoded, and leaves nothing over *)
RoundTripLimitResponseMessageLimitIndicatorsGroups ==
    \A message \in CheckedLimitResponseMessageLimitIndicatorsGroups :
        LET read == DecodeLimitResponseMessageLimitIndicatorsGroups(EncodeLimitResponseMessageLimitIndicatorsGroups(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Req Id decodes back to what was encoded, and leaves nothing over *)
RoundTripReqId2 ==
    \A message \in CheckedReqId2 :
        LET read == DecodeReqId2(EncodeReqId2(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Limit Response Message decodes back to what was encoded, and leaves nothing over *)
RoundTripLimitResponseMessage ==
    \A message \in CheckedLimitResponseMessage :
        LET read == DecodeLimitResponseMessage(EncodeLimitResponseMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Instrument Req Id decodes back to what was encoded, and leaves nothing over *)
RoundTripInstrumentReqId ==
    \A message \in CheckedInstrumentReqId :
        LET read == DecodeInstrumentReqId(EncodeInstrumentReqId(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Symbol decodes back to what was encoded, and leaves nothing over *)
RoundTripSymbol13 ==
    \A message \in CheckedSymbol13 :
        LET read == DecodeSymbol13(EncodeSymbol13(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Instrument List Request Message decodes back to what was encoded, and leaves nothing over *)
RoundTripInstrumentListRequestMessage ==
    \A message \in CheckedInstrumentListRequestMessage :
        LET read == DecodeInstrumentListRequestMessage(EncodeInstrumentListRequestMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Symbol decodes back to what was encoded, and leaves nothing over *)
RoundTripSymbol14 ==
    \A message \in CheckedSymbol14 :
        LET read == DecodeSymbol14(EncodeSymbol14(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Currency decodes back to what was encoded, and leaves nothing over *)
RoundTripCurrency ==
    \A message \in CheckedCurrency :
        LET read == DecodeCurrency(EncodeCurrency(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Instrument List Message Related Sym Group decodes back to what was encoded, and leaves nothing over *)
RoundTripInstrumentListMessageRelatedSymGroup ==
    \A message \in CheckedInstrumentListMessageRelatedSymGroup :
        LET read == DecodeInstrumentListMessageRelatedSymGroup(EncodeInstrumentListMessageRelatedSymGroup(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Instrument List Message Related Sym Groups decodes back to what was encoded, and leaves nothing over *)
RoundTripInstrumentListMessageRelatedSymGroups ==
    \A message \in CheckedInstrumentListMessageRelatedSymGroups :
        LET read == DecodeInstrumentListMessageRelatedSymGroups(EncodeInstrumentListMessageRelatedSymGroups(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Instrument Req Id decodes back to what was encoded, and leaves nothing over *)
RoundTripInstrumentReqId2 ==
    \A message \in CheckedInstrumentReqId2 :
        LET read == DecodeInstrumentReqId2(EncodeInstrumentReqId2(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Instrument List Message decodes back to what was encoded, and leaves nothing over *)
RoundTripInstrumentListMessage ==
    \A message \in CheckedInstrumentListMessage :
        LET read == DecodeInstrumentListMessage(EncodeInstrumentListMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Symbol decodes back to what was encoded, and leaves nothing over *)
RoundTripSymbol15 ==
    \A message \in CheckedSymbol15 :
        LET read == DecodeSymbol15(EncodeSymbol15(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Market Data Request Message Related Sym Group decodes back to what was encoded, and leaves nothing over *)
RoundTripMarketDataRequestMessageRelatedSymGroup ==
    \A message \in CheckedMarketDataRequestMessageRelatedSymGroup :
        LET read == DecodeMarketDataRequestMessageRelatedSymGroup(EncodeMarketDataRequestMessageRelatedSymGroup(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Market Data Request Message Related Sym Groups decodes back to what was encoded, and leaves nothing over *)
RoundTripMarketDataRequestMessageRelatedSymGroups ==
    \A message \in CheckedMarketDataRequestMessageRelatedSymGroups :
        LET read == DecodeMarketDataRequestMessageRelatedSymGroups(EncodeMarketDataRequestMessageRelatedSymGroups(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Market Data Request Message M D Entry Types Group decodes back to what was encoded, and leaves nothing over *)
RoundTripMarketDataRequestMessageMDEntryTypesGroup ==
    \A message \in CheckedMarketDataRequestMessageMDEntryTypesGroup :
        LET read == DecodeMarketDataRequestMessageMDEntryTypesGroup(EncodeMarketDataRequestMessageMDEntryTypesGroup(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Market Data Request Message M D Entry Types Groups decodes back to what was encoded, and leaves nothing over *)
RoundTripMarketDataRequestMessageMDEntryTypesGroups ==
    \A message \in CheckedMarketDataRequestMessageMDEntryTypesGroups :
        LET read == DecodeMarketDataRequestMessageMDEntryTypesGroups(EncodeMarketDataRequestMessageMDEntryTypesGroups(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Md Req Id decodes back to what was encoded, and leaves nothing over *)
RoundTripMdReqId ==
    \A message \in CheckedMdReqId :
        LET read == DecodeMdReqId(EncodeMdReqId(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Market Data Request Message decodes back to what was encoded, and leaves nothing over *)
RoundTripMarketDataRequestMessage ==
    \A message \in CheckedMarketDataRequestMessage :
        LET read == DecodeMarketDataRequestMessage(EncodeMarketDataRequestMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Md Req Id decodes back to what was encoded, and leaves nothing over *)
RoundTripMdReqId2 ==
    \A message \in CheckedMdReqId2 :
        LET read == DecodeMdReqId2(EncodeMdReqId2(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Text decodes back to what was encoded, and leaves nothing over *)
RoundTripText3 ==
    \A message \in CheckedText3 :
        LET read == DecodeText3(EncodeText3(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Market Data Request Reject Message decodes back to what was encoded, and leaves nothing over *)
RoundTripMarketDataRequestRejectMessage ==
    \A message \in CheckedMarketDataRequestRejectMessage :
        LET read == DecodeMarketDataRequestRejectMessage(EncodeMarketDataRequestRejectMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Market Data Snapshot Message M D Entries Bids Group decodes back to what was encoded, and leaves nothing over *)
RoundTripMarketDataSnapshotMessageMDEntriesBidsGroup ==
    \A message \in CheckedMarketDataSnapshotMessageMDEntriesBidsGroup :
        LET read == DecodeMarketDataSnapshotMessageMDEntriesBidsGroup(EncodeMarketDataSnapshotMessageMDEntriesBidsGroup(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Market Data Snapshot Message M D Entries Bids Groups decodes back to what was encoded, and leaves nothing over *)
RoundTripMarketDataSnapshotMessageMDEntriesBidsGroups ==
    \A message \in CheckedMarketDataSnapshotMessageMDEntriesBidsGroups :
        LET read == DecodeMarketDataSnapshotMessageMDEntriesBidsGroups(EncodeMarketDataSnapshotMessageMDEntriesBidsGroups(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Market Data Snapshot Message M D Entries Asks Group decodes back to what was encoded, and leaves nothing over *)
RoundTripMarketDataSnapshotMessageMDEntriesAsksGroup ==
    \A message \in CheckedMarketDataSnapshotMessageMDEntriesAsksGroup :
        LET read == DecodeMarketDataSnapshotMessageMDEntriesAsksGroup(EncodeMarketDataSnapshotMessageMDEntriesAsksGroup(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Market Data Snapshot Message M D Entries Asks Groups decodes back to what was encoded, and leaves nothing over *)
RoundTripMarketDataSnapshotMessageMDEntriesAsksGroups ==
    \A message \in CheckedMarketDataSnapshotMessageMDEntriesAsksGroups :
        LET read == DecodeMarketDataSnapshotMessageMDEntriesAsksGroups(EncodeMarketDataSnapshotMessageMDEntriesAsksGroups(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Symbol decodes back to what was encoded, and leaves nothing over *)
RoundTripSymbol16 ==
    \A message \in CheckedSymbol16 :
        LET read == DecodeSymbol16(EncodeSymbol16(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Market Data Snapshot Message decodes back to what was encoded, and leaves nothing over *)
RoundTripMarketDataSnapshotMessage ==
    \A message \in CheckedMarketDataSnapshotMessage :
        LET read == DecodeMarketDataSnapshotMessage(EncodeMarketDataSnapshotMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Market Data Incremental Trade Message M D Entries Group decodes back to what was encoded, and leaves nothing over *)
RoundTripMarketDataIncrementalTradeMessageMDEntriesGroup ==
    \A message \in CheckedMarketDataIncrementalTradeMessageMDEntriesGroup :
        LET read == DecodeMarketDataIncrementalTradeMessageMDEntriesGroup(EncodeMarketDataIncrementalTradeMessageMDEntriesGroup(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Market Data Incremental Trade Message M D Entries Groups decodes back to what was encoded, and leaves nothing over *)
RoundTripMarketDataIncrementalTradeMessageMDEntriesGroups ==
    \A message \in CheckedMarketDataIncrementalTradeMessageMDEntriesGroups :
        LET read == DecodeMarketDataIncrementalTradeMessageMDEntriesGroups(EncodeMarketDataIncrementalTradeMessageMDEntriesGroups(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Symbol decodes back to what was encoded, and leaves nothing over *)
RoundTripSymbol17 ==
    \A message \in CheckedSymbol17 :
        LET read == DecodeSymbol17(EncodeSymbol17(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Market Data Incremental Trade Message decodes back to what was encoded, and leaves nothing over *)
RoundTripMarketDataIncrementalTradeMessage ==
    \A message \in CheckedMarketDataIncrementalTradeMessage :
        LET read == DecodeMarketDataIncrementalTradeMessage(EncodeMarketDataIncrementalTradeMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Market Data Incremental Book Ticker Message M D Entries Bids Group decodes back to what was encoded, and leaves nothing over *)
RoundTripMarketDataIncrementalBookTickerMessageMDEntriesBidsGroup ==
    \A message \in CheckedMarketDataIncrementalBookTickerMessageMDEntriesBidsGroup :
        LET read == DecodeMarketDataIncrementalBookTickerMessageMDEntriesBidsGroup(EncodeMarketDataIncrementalBookTickerMessageMDEntriesBidsGroup(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Market Data Incremental Book Ticker Message M D Entries Bids Groups decodes back to what was encoded, and leaves nothing over *)
RoundTripMarketDataIncrementalBookTickerMessageMDEntriesBidsGroups ==
    \A message \in CheckedMarketDataIncrementalBookTickerMessageMDEntriesBidsGroups :
        LET read == DecodeMarketDataIncrementalBookTickerMessageMDEntriesBidsGroups(EncodeMarketDataIncrementalBookTickerMessageMDEntriesBidsGroups(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Market Data Incremental Book Ticker Message M D Entries Asks Group decodes back to what was encoded, and leaves nothing over *)
RoundTripMarketDataIncrementalBookTickerMessageMDEntriesAsksGroup ==
    \A message \in CheckedMarketDataIncrementalBookTickerMessageMDEntriesAsksGroup :
        LET read == DecodeMarketDataIncrementalBookTickerMessageMDEntriesAsksGroup(EncodeMarketDataIncrementalBookTickerMessageMDEntriesAsksGroup(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Market Data Incremental Book Ticker Message M D Entries Asks Groups decodes back to what was encoded, and leaves nothing over *)
RoundTripMarketDataIncrementalBookTickerMessageMDEntriesAsksGroups ==
    \A message \in CheckedMarketDataIncrementalBookTickerMessageMDEntriesAsksGroups :
        LET read == DecodeMarketDataIncrementalBookTickerMessageMDEntriesAsksGroups(EncodeMarketDataIncrementalBookTickerMessageMDEntriesAsksGroups(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Symbol decodes back to what was encoded, and leaves nothing over *)
RoundTripSymbol18 ==
    \A message \in CheckedSymbol18 :
        LET read == DecodeSymbol18(EncodeSymbol18(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Market Data Incremental Book Ticker Message decodes back to what was encoded, and leaves nothing over *)
RoundTripMarketDataIncrementalBookTickerMessage ==
    \A message \in CheckedMarketDataIncrementalBookTickerMessage :
        LET read == DecodeMarketDataIncrementalBookTickerMessage(EncodeMarketDataIncrementalBookTickerMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Market Data Incremental Depth Message M D Entries Bids Group decodes back to what was encoded, and leaves nothing over *)
RoundTripMarketDataIncrementalDepthMessageMDEntriesBidsGroup ==
    \A message \in CheckedMarketDataIncrementalDepthMessageMDEntriesBidsGroup :
        LET read == DecodeMarketDataIncrementalDepthMessageMDEntriesBidsGroup(EncodeMarketDataIncrementalDepthMessageMDEntriesBidsGroup(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Market Data Incremental Depth Message M D Entries Bids Groups decodes back to what was encoded, and leaves nothing over *)
RoundTripMarketDataIncrementalDepthMessageMDEntriesBidsGroups ==
    \A message \in CheckedMarketDataIncrementalDepthMessageMDEntriesBidsGroups :
        LET read == DecodeMarketDataIncrementalDepthMessageMDEntriesBidsGroups(EncodeMarketDataIncrementalDepthMessageMDEntriesBidsGroups(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Market Data Incremental Depth Message M D Entries Asks Group decodes back to what was encoded, and leaves nothing over *)
RoundTripMarketDataIncrementalDepthMessageMDEntriesAsksGroup ==
    \A message \in CheckedMarketDataIncrementalDepthMessageMDEntriesAsksGroup :
        LET read == DecodeMarketDataIncrementalDepthMessageMDEntriesAsksGroup(EncodeMarketDataIncrementalDepthMessageMDEntriesAsksGroup(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Market Data Incremental Depth Message M D Entries Asks Groups decodes back to what was encoded, and leaves nothing over *)
RoundTripMarketDataIncrementalDepthMessageMDEntriesAsksGroups ==
    \A message \in CheckedMarketDataIncrementalDepthMessageMDEntriesAsksGroups :
        LET read == DecodeMarketDataIncrementalDepthMessageMDEntriesAsksGroups(EncodeMarketDataIncrementalDepthMessageMDEntriesAsksGroups(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Symbol decodes back to what was encoded, and leaves nothing over *)
RoundTripSymbol19 ==
    \A message \in CheckedSymbol19 :
        LET read == DecodeSymbol19(EncodeSymbol19(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Market Data Incremental Depth Message decodes back to what was encoded, and leaves nothing over *)
RoundTripMarketDataIncrementalDepthMessage ==
    \A message \in CheckedMarketDataIncrementalDepthMessage :
        LET read == DecodeMarketDataIncrementalDepthMessage(EncodeMarketDataIncrementalDepthMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Headline decodes back to what was encoded, and leaves nothing over *)
RoundTripHeadline ==
    \A message \in CheckedHeadline :
        LET read == DecodeHeadline(EncodeHeadline(message))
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

(* A Payload is selected by the Template Id it is written under *)
SelectsPayload ==
    \A message \in CheckedPayload :
        LET sent == EncodePayload(message)
            read == DecodePayload(message.tag, sent)
        IN  read.ok /\ read.value.tag = message.tag

(* Message Length is written from the bytes it frames *)
FramesMessage ==
    \A message \in CheckedMessage :
        LET bytes == EncodeMessage(message)
        IN  DecodeUIntLE(SubSeq(bytes, 1, 4)) = Len(bytes) - 0

-----------------------------------------------------------------------------
(* The state the session machine will run over. It stands still until there are *)
(* transitions to take. *)

VARIABLE parsed

Init == parsed = << >>
Next == UNCHANGED parsed
Spec == Init /\ [][Next]_parsed

=============================================================================

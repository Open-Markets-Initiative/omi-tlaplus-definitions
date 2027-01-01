---------------------- MODULE BinanceSpot_FixApi_v1_2 ----------------------
(***************************************************************************)
(* Binance Fix Api v1.2                                                    *)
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
(* Misc Fees Group                                                         *)
(***************************************************************************)

MiscFeesGroup ==
    [ exponent    : Sample(1),
      miscFeeAmt  : Sample(8),
      miscFeeType : Sample(1),
      miscFeeCurr : MiscFeeCurr ]

EncodeMiscFeesGroup(message) ==
    message.exponent
        \o message.miscFeeAmt
        \o message.miscFeeType
        \o EncodeMiscFeeCurr(message.miscFeeCurr)

DecodeMiscFeesGroup(bytes) ==
    LET exponent == ReadBytes(bytes, 1) IN IF ~exponent.ok THEN Fail ELSE
    LET miscFeeAmt == ReadBytes(exponent.rest, 8) IN IF ~miscFeeAmt.ok THEN Fail ELSE
    LET miscFeeType == ReadBytes(miscFeeAmt.rest, 1) IN IF ~miscFeeType.ok THEN Fail ELSE
    LET miscFeeCurr == DecodeMiscFeeCurr(miscFeeType.rest) IN IF ~miscFeeCurr.ok THEN Fail ELSE
    Ok([ exponent    |-> exponent.value,
         miscFeeAmt  |-> miscFeeAmt.value,
         miscFeeType |-> miscFeeType.value,
         miscFeeCurr |-> miscFeeCurr.value ], miscFeeCurr.rest)

ZeroMiscFeesGroup ==
    [ exponent    |-> [i \in 1 .. 1 |-> 0],
      miscFeeAmt  |-> [i \in 1 .. 8 |-> 0],
      miscFeeType |-> [i \in 1 .. 1 |-> 0],
      miscFeeCurr |-> ZeroMiscFeeCurr ]

(* Misc Fees Group at zero, then each field in turn at the values it is checked at *)
CheckedMiscFeesGroup ==
    { ZeroMiscFeesGroup }
        \cup { [ZeroMiscFeesGroup EXCEPT !.exponent = one] : one \in Sample(1) }
        \cup { [ZeroMiscFeesGroup EXCEPT !.miscFeeAmt = one] : one \in Sample(8) }
        \cup { [ZeroMiscFeesGroup EXCEPT !.miscFeeType = one] : one \in Sample(1) }
        \cup { [ZeroMiscFeesGroup EXCEPT !.miscFeeCurr = one] : one \in CheckedMiscFeeCurr }

(* A run of Misc Fees Group, written one after another *)
RECURSIVE EncodeMiscFeesGroupList(_)
EncodeMiscFeesGroupList(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeMiscFeesGroup(Head(messages)) \o EncodeMiscFeesGroupList(Tail(messages))

(* As many Misc Fees Group as the field that counts them says *)
RECURSIVE ReadMiscFeesGroupList(_, _)
ReadMiscFeesGroupList(bytes, count) ==
    IF count = 0
    THEN Ok(<< >>, bytes)
    ELSE LET one == DecodeMiscFeesGroup(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadMiscFeesGroupList(one.rest, count - 1)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Misc Fees Group of each kind, for the lists that carry them *)
OneMiscFeesGroup == { ZeroMiscFeesGroup }

(***************************************************************************)
(* Misc Fees Groups                                                        *)
(***************************************************************************)

MiscFeesGroups ==
    [ blockLengthUint8 : Sample(1),
      miscFeesGroup    : SampleLists(OneMiscFeesGroup) ]

EncodeMiscFeesGroups(message) ==
    message.blockLengthUint8
        \o EncodeUIntLE(Len(message.miscFeesGroup), 2)
        \o EncodeMiscFeesGroupList(message.miscFeesGroup)

DecodeMiscFeesGroups(bytes) ==
    LET blockLengthUint8 == ReadBytes(bytes, 1) IN IF ~blockLengthUint8.ok THEN Fail ELSE
    LET numInGroupUint16 == ReadUIntLE(blockLengthUint8.rest, 2) IN IF ~numInGroupUint16.ok THEN Fail ELSE
    LET miscFeesGroup == ReadMiscFeesGroupList(numInGroupUint16.rest, numInGroupUint16.value) IN IF ~miscFeesGroup.ok THEN Fail ELSE
    Ok([ blockLengthUint8 |-> blockLengthUint8.value,
         miscFeesGroup    |-> miscFeesGroup.value ], miscFeesGroup.rest)

ZeroMiscFeesGroups ==
    [ blockLengthUint8 |-> [i \in 1 .. 1 |-> 0],
      miscFeesGroup    |-> << >> ]

(* Misc Fees Groups at zero, then each field in turn at the values it is checked at *)
CheckedMiscFeesGroups ==
    { ZeroMiscFeesGroups }
        \cup { [ZeroMiscFeesGroups EXCEPT !.blockLengthUint8 = one] : one \in Sample(1) }
        \cup { [ZeroMiscFeesGroups EXCEPT !.miscFeesGroup = one] : one \in SampleLists(OneMiscFeesGroup) }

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
    [ priceExponent                    : Sample(1),
      qtyExponent                      : Sample(1),
      execId                           : Sample(8),
      orderId                          : Sample(8),
      orderQtyOptional                 : Sample(8),
      ordType                          : Sample(1),
      side                             : Sample(1),
      execInst                         : Sample(1),
      price                            : Sample(8),
      triggerType                      : Sample(1),
      triggerAction                    : Sample(1),
      triggerPrice                     : Sample(8),
      triggerPriceType                 : Sample(1),
      triggerPriceDirection            : Sample(1),
      triggerTrailingDeltaBips         : Sample(8),
      pegOffsetValue                   : Sample(1),
      pegPriceType                     : Sample(1),
      pegMoveType                      : Sample(1),
      pegOffsetType                    : Sample(1),
      peggedPrice                      : Sample(8),
      timeInForce                      : Sample(1),
      transactTimeOptional             : Sample(8),
      orderCreationTime                : Sample(8),
      maxFloor                         : Sample(8),
      listId                           : Sample(8),
      cashOrderQty                     : Sample(8),
      targetStrategy                   : Sample(4),
      strategyId                       : Sample(8),
      orderCapacity                    : Sample(1),
      selfTradePreventionMode          : Sample(1),
      execType                         : Sample(1),
      cumQty                           : Sample(8),
      leavesQty                        : Sample(8),
      cumQuoteQty                      : Sample(8),
      aggressorIndicator               : Sample(1),
      tradeIdOptional                  : Sample(8),
      lastPx                           : Sample(8),
      lastQty                          : Sample(8),
      ordStatus                        : Sample(1),
      secondaryOrderId                 : Sample(8),
      secondaryExternalAccountId       : Sample(8),
      allocId                          : Sample(8),
      matchType                        : Sample(1),
      workingFloor                     : Sample(1),
      workingIndicator                 : Sample(1),
      workingTime                      : Sample(8),
      trailingTime                     : Sample(8),
      preventedMatchId                 : Sample(8),
      preventedExecutionPrice          : Sample(8),
      preventedExecutionQty            : Sample(8),
      tradeGroupId                     : Sample(8),
      counterOrderId                   : Sample(8),
      preventedQty                     : Sample(8),
      lastPreventedQty                 : Sample(8),
      sor                              : Sample(1),
      ordRejReason                     : Sample(1),
      errorCodeOptional                : Sample(4),
      expiryReason                     : Sample(1),
      quoteNotionalLimit               : Sample(8),
      effectiveSelfTradePreventionMode : Sample(1),
      miscFeesGroups                   : MiscFeesGroups,
      clOrdId                          : ClOrdId2,
      origClOrdId                      : OrigClOrdId,
      symbol                           : Symbol2,
      secondarySymbol                  : SecondarySymbol,
      counterSymbol                    : CounterSymbol,
      errorText                        : ErrorText2 ]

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
        \o EncodeMiscFeesGroups(message.miscFeesGroups)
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
    LET miscFeesGroups == DecodeMiscFeesGroups(effectiveSelfTradePreventionMode.rest) IN IF ~miscFeesGroups.ok THEN Fail ELSE
    LET clOrdId == DecodeClOrdId2(miscFeesGroups.rest) IN IF ~clOrdId.ok THEN Fail ELSE
    LET origClOrdId == DecodeOrigClOrdId(clOrdId.rest) IN IF ~origClOrdId.ok THEN Fail ELSE
    LET symbol == DecodeSymbol2(origClOrdId.rest) IN IF ~symbol.ok THEN Fail ELSE
    LET secondarySymbol == DecodeSecondarySymbol(symbol.rest) IN IF ~secondarySymbol.ok THEN Fail ELSE
    LET counterSymbol == DecodeCounterSymbol(secondarySymbol.rest) IN IF ~counterSymbol.ok THEN Fail ELSE
    LET errorText == DecodeErrorText2(counterSymbol.rest) IN IF ~errorText.ok THEN Fail ELSE
    Ok([ priceExponent                    |-> priceExponent.value,
         qtyExponent                      |-> qtyExponent.value,
         execId                           |-> execId.value,
         orderId                          |-> orderId.value,
         orderQtyOptional                 |-> orderQtyOptional.value,
         ordType                          |-> ordType.value,
         side                             |-> side.value,
         execInst                         |-> execInst.value,
         price                            |-> price.value,
         triggerType                      |-> triggerType.value,
         triggerAction                    |-> triggerAction.value,
         triggerPrice                     |-> triggerPrice.value,
         triggerPriceType                 |-> triggerPriceType.value,
         triggerPriceDirection            |-> triggerPriceDirection.value,
         triggerTrailingDeltaBips         |-> triggerTrailingDeltaBips.value,
         pegOffsetValue                   |-> pegOffsetValue.value,
         pegPriceType                     |-> pegPriceType.value,
         pegMoveType                      |-> pegMoveType.value,
         pegOffsetType                    |-> pegOffsetType.value,
         peggedPrice                      |-> peggedPrice.value,
         timeInForce                      |-> timeInForce.value,
         transactTimeOptional             |-> transactTimeOptional.value,
         orderCreationTime                |-> orderCreationTime.value,
         maxFloor                         |-> maxFloor.value,
         listId                           |-> listId.value,
         cashOrderQty                     |-> cashOrderQty.value,
         targetStrategy                   |-> targetStrategy.value,
         strategyId                       |-> strategyId.value,
         orderCapacity                    |-> orderCapacity.value,
         selfTradePreventionMode          |-> selfTradePreventionMode.value,
         execType                         |-> execType.value,
         cumQty                           |-> cumQty.value,
         leavesQty                        |-> leavesQty.value,
         cumQuoteQty                      |-> cumQuoteQty.value,
         aggressorIndicator               |-> aggressorIndicator.value,
         tradeIdOptional                  |-> tradeIdOptional.value,
         lastPx                           |-> lastPx.value,
         lastQty                          |-> lastQty.value,
         ordStatus                        |-> ordStatus.value,
         secondaryOrderId                 |-> secondaryOrderId.value,
         secondaryExternalAccountId       |-> secondaryExternalAccountId.value,
         allocId                          |-> allocId.value,
         matchType                        |-> matchType.value,
         workingFloor                     |-> workingFloor.value,
         workingIndicator                 |-> workingIndicator.value,
         workingTime                      |-> workingTime.value,
         trailingTime                     |-> trailingTime.value,
         preventedMatchId                 |-> preventedMatchId.value,
         preventedExecutionPrice          |-> preventedExecutionPrice.value,
         preventedExecutionQty            |-> preventedExecutionQty.value,
         tradeGroupId                     |-> tradeGroupId.value,
         counterOrderId                   |-> counterOrderId.value,
         preventedQty                     |-> preventedQty.value,
         lastPreventedQty                 |-> lastPreventedQty.value,
         sor                              |-> sor.value,
         ordRejReason                     |-> ordRejReason.value,
         errorCodeOptional                |-> errorCodeOptional.value,
         expiryReason                     |-> expiryReason.value,
         quoteNotionalLimit               |-> quoteNotionalLimit.value,
         effectiveSelfTradePreventionMode |-> effectiveSelfTradePreventionMode.value,
         miscFeesGroups                   |-> miscFeesGroups.value,
         clOrdId                          |-> clOrdId.value,
         origClOrdId                      |-> origClOrdId.value,
         symbol                           |-> symbol.value,
         secondarySymbol                  |-> secondarySymbol.value,
         counterSymbol                    |-> counterSymbol.value,
         errorText                        |-> errorText.value ], errorText.rest)

ZeroExecutionReportMessage ==
    [ priceExponent                    |-> [i \in 1 .. 1 |-> 0],
      qtyExponent                      |-> [i \in 1 .. 1 |-> 0],
      execId                           |-> [i \in 1 .. 8 |-> 0],
      orderId                          |-> [i \in 1 .. 8 |-> 0],
      orderQtyOptional                 |-> [i \in 1 .. 8 |-> 0],
      ordType                          |-> [i \in 1 .. 1 |-> 0],
      side                             |-> [i \in 1 .. 1 |-> 0],
      execInst                         |-> [i \in 1 .. 1 |-> 0],
      price                            |-> [i \in 1 .. 8 |-> 0],
      triggerType                      |-> [i \in 1 .. 1 |-> 0],
      triggerAction                    |-> [i \in 1 .. 1 |-> 0],
      triggerPrice                     |-> [i \in 1 .. 8 |-> 0],
      triggerPriceType                 |-> [i \in 1 .. 1 |-> 0],
      triggerPriceDirection            |-> [i \in 1 .. 1 |-> 0],
      triggerTrailingDeltaBips         |-> [i \in 1 .. 8 |-> 0],
      pegOffsetValue                   |-> [i \in 1 .. 1 |-> 0],
      pegPriceType                     |-> [i \in 1 .. 1 |-> 0],
      pegMoveType                      |-> [i \in 1 .. 1 |-> 0],
      pegOffsetType                    |-> [i \in 1 .. 1 |-> 0],
      peggedPrice                      |-> [i \in 1 .. 8 |-> 0],
      timeInForce                      |-> [i \in 1 .. 1 |-> 0],
      transactTimeOptional             |-> [i \in 1 .. 8 |-> 0],
      orderCreationTime                |-> [i \in 1 .. 8 |-> 0],
      maxFloor                         |-> [i \in 1 .. 8 |-> 0],
      listId                           |-> [i \in 1 .. 8 |-> 0],
      cashOrderQty                     |-> [i \in 1 .. 8 |-> 0],
      targetStrategy                   |-> [i \in 1 .. 4 |-> 0],
      strategyId                       |-> [i \in 1 .. 8 |-> 0],
      orderCapacity                    |-> [i \in 1 .. 1 |-> 0],
      selfTradePreventionMode          |-> [i \in 1 .. 1 |-> 0],
      execType                         |-> [i \in 1 .. 1 |-> 0],
      cumQty                           |-> [i \in 1 .. 8 |-> 0],
      leavesQty                        |-> [i \in 1 .. 8 |-> 0],
      cumQuoteQty                      |-> [i \in 1 .. 8 |-> 0],
      aggressorIndicator               |-> [i \in 1 .. 1 |-> 0],
      tradeIdOptional                  |-> [i \in 1 .. 8 |-> 0],
      lastPx                           |-> [i \in 1 .. 8 |-> 0],
      lastQty                          |-> [i \in 1 .. 8 |-> 0],
      ordStatus                        |-> [i \in 1 .. 1 |-> 0],
      secondaryOrderId                 |-> [i \in 1 .. 8 |-> 0],
      secondaryExternalAccountId       |-> [i \in 1 .. 8 |-> 0],
      allocId                          |-> [i \in 1 .. 8 |-> 0],
      matchType                        |-> [i \in 1 .. 1 |-> 0],
      workingFloor                     |-> [i \in 1 .. 1 |-> 0],
      workingIndicator                 |-> [i \in 1 .. 1 |-> 0],
      workingTime                      |-> [i \in 1 .. 8 |-> 0],
      trailingTime                     |-> [i \in 1 .. 8 |-> 0],
      preventedMatchId                 |-> [i \in 1 .. 8 |-> 0],
      preventedExecutionPrice          |-> [i \in 1 .. 8 |-> 0],
      preventedExecutionQty            |-> [i \in 1 .. 8 |-> 0],
      tradeGroupId                     |-> [i \in 1 .. 8 |-> 0],
      counterOrderId                   |-> [i \in 1 .. 8 |-> 0],
      preventedQty                     |-> [i \in 1 .. 8 |-> 0],
      lastPreventedQty                 |-> [i \in 1 .. 8 |-> 0],
      sor                              |-> [i \in 1 .. 1 |-> 0],
      ordRejReason                     |-> [i \in 1 .. 1 |-> 0],
      errorCodeOptional                |-> [i \in 1 .. 4 |-> 0],
      expiryReason                     |-> [i \in 1 .. 1 |-> 0],
      quoteNotionalLimit               |-> [i \in 1 .. 8 |-> 0],
      effectiveSelfTradePreventionMode |-> [i \in 1 .. 1 |-> 0],
      miscFeesGroups                   |-> ZeroMiscFeesGroups,
      clOrdId                          |-> ZeroClOrdId2,
      origClOrdId                      |-> ZeroOrigClOrdId,
      symbol                           |-> ZeroSymbol2,
      secondarySymbol                  |-> ZeroSecondarySymbol,
      counterSymbol                    |-> ZeroCounterSymbol,
      errorText                        |-> ZeroErrorText2 ]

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
        \cup { [ZeroExecutionReportMessage EXCEPT !.miscFeesGroups = one] : one \in CheckedMiscFeesGroups }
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
(* List Triggering Instructions Group: 3 bytes                             *)
(***************************************************************************)

ListTriggeringInstructionsGroup ==
    [ listTriggerType         : Sample(1),
      listTriggerTriggerIndex : Sample(1),
      listTriggerAction       : Sample(1) ]

EncodeListTriggeringInstructionsGroup(message) ==
    message.listTriggerType
        \o message.listTriggerTriggerIndex
        \o message.listTriggerAction

DecodeListTriggeringInstructionsGroup(bytes) ==
    LET listTriggerType == ReadBytes(bytes, 1) IN IF ~listTriggerType.ok THEN Fail ELSE
    LET listTriggerTriggerIndex == ReadBytes(listTriggerType.rest, 1) IN IF ~listTriggerTriggerIndex.ok THEN Fail ELSE
    LET listTriggerAction == ReadBytes(listTriggerTriggerIndex.rest, 1) IN IF ~listTriggerAction.ok THEN Fail ELSE
    Ok([ listTriggerType         |-> listTriggerType.value,
         listTriggerTriggerIndex |-> listTriggerTriggerIndex.value,
         listTriggerAction       |-> listTriggerAction.value ], listTriggerAction.rest)

ZeroListTriggeringInstructionsGroup ==
    [ listTriggerType         |-> [i \in 1 .. 1 |-> 0],
      listTriggerTriggerIndex |-> [i \in 1 .. 1 |-> 0],
      listTriggerAction       |-> [i \in 1 .. 1 |-> 0] ]

(* List Triggering Instructions Group at zero, then each field in turn at the values it is checked at *)
CheckedListTriggeringInstructionsGroup ==
    { ZeroListTriggeringInstructionsGroup }
        \cup { [ZeroListTriggeringInstructionsGroup EXCEPT !.listTriggerType = one] : one \in Sample(1) }
        \cup { [ZeroListTriggeringInstructionsGroup EXCEPT !.listTriggerTriggerIndex = one] : one \in Sample(1) }
        \cup { [ZeroListTriggeringInstructionsGroup EXCEPT !.listTriggerAction = one] : one \in Sample(1) }

(* A run of List Triggering Instructions Group, written one after another *)
RECURSIVE EncodeListTriggeringInstructionsGroupList(_)
EncodeListTriggeringInstructionsGroupList(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeListTriggeringInstructionsGroup(Head(messages)) \o EncodeListTriggeringInstructionsGroupList(Tail(messages))

(* As many List Triggering Instructions Group as the field that counts them says *)
RECURSIVE ReadListTriggeringInstructionsGroupList(_, _)
ReadListTriggeringInstructionsGroupList(bytes, count) ==
    IF count = 0
    THEN Ok(<< >>, bytes)
    ELSE LET one == DecodeListTriggeringInstructionsGroup(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadListTriggeringInstructionsGroupList(one.rest, count - 1)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One List Triggering Instructions Group of each kind, for the lists that carry them *)
OneListTriggeringInstructionsGroup == { ZeroListTriggeringInstructionsGroup }

(***************************************************************************)
(* List Triggering Instructions Groups                                     *)
(***************************************************************************)

ListTriggeringInstructionsGroups ==
    [ blockLengthUint8                : Sample(1),
      listTriggeringInstructionsGroup : SampleLists(OneListTriggeringInstructionsGroup) ]

EncodeListTriggeringInstructionsGroups(message) ==
    message.blockLengthUint8
        \o EncodeUIntBE(Len(message.listTriggeringInstructionsGroup), 1)
        \o EncodeListTriggeringInstructionsGroupList(message.listTriggeringInstructionsGroup)

DecodeListTriggeringInstructionsGroups(bytes) ==
    LET blockLengthUint8 == ReadBytes(bytes, 1) IN IF ~blockLengthUint8.ok THEN Fail ELSE
    LET numInGroupUint8 == ReadUIntBE(blockLengthUint8.rest, 1) IN IF ~numInGroupUint8.ok THEN Fail ELSE
    LET listTriggeringInstructionsGroup == ReadListTriggeringInstructionsGroupList(numInGroupUint8.rest, numInGroupUint8.value) IN IF ~listTriggeringInstructionsGroup.ok THEN Fail ELSE
    Ok([ blockLengthUint8                |-> blockLengthUint8.value,
         listTriggeringInstructionsGroup |-> listTriggeringInstructionsGroup.value ], listTriggeringInstructionsGroup.rest)

ZeroListTriggeringInstructionsGroups ==
    [ blockLengthUint8                |-> [i \in 1 .. 1 |-> 0],
      listTriggeringInstructionsGroup |-> << >> ]

(* List Triggering Instructions Groups at zero, then each field in turn at the values it is checked at *)
CheckedListTriggeringInstructionsGroups ==
    { ZeroListTriggeringInstructionsGroups }
        \cup { [ZeroListTriggeringInstructionsGroups EXCEPT !.blockLengthUint8 = one] : one \in Sample(1) }
        \cup { [ZeroListTriggeringInstructionsGroups EXCEPT !.listTriggeringInstructionsGroup = one] : one \in SampleLists(OneListTriggeringInstructionsGroup) }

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
(* New Order List Orders Group                                             *)
(***************************************************************************)

NewOrderListOrdersGroup ==
    [ priceExponent                    : Sample(1),
      qtyExponent                      : Sample(1),
      orderQtyOptional                 : Sample(8),
      ordType                          : Sample(1),
      execInst                         : Sample(1),
      price                            : Sample(8),
      triggerType                      : Sample(1),
      triggerAction                    : Sample(1),
      triggerPrice                     : Sample(8),
      triggerPriceType                 : Sample(1),
      triggerPriceDirection            : Sample(1),
      triggerTrailingDeltaBips         : Sample(8),
      pegOffsetValue                   : Sample(1),
      pegPriceType                     : Sample(1),
      pegMoveType                      : Sample(1),
      pegOffsetType                    : Sample(1),
      side                             : Sample(1),
      timeInForce                      : Sample(1),
      maxFloor                         : Sample(8),
      cashOrderQty                     : Sample(8),
      targetStrategy                   : Sample(4),
      strategyId                       : Sample(8),
      selfTradePreventionMode          : Sample(1),
      quoteNotionalLimit               : Sample(8),
      listTriggeringInstructionsGroups : ListTriggeringInstructionsGroups,
      clOrdId                          : ClOrdId6,
      symbol                           : Symbol6 ]

EncodeNewOrderListOrdersGroup(message) ==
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
        \o EncodeListTriggeringInstructionsGroups(message.listTriggeringInstructionsGroups)
        \o EncodeClOrdId6(message.clOrdId)
        \o EncodeSymbol6(message.symbol)

DecodeNewOrderListOrdersGroup(bytes) ==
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
    LET listTriggeringInstructionsGroups == DecodeListTriggeringInstructionsGroups(quoteNotionalLimit.rest) IN IF ~listTriggeringInstructionsGroups.ok THEN Fail ELSE
    LET clOrdId == DecodeClOrdId6(listTriggeringInstructionsGroups.rest) IN IF ~clOrdId.ok THEN Fail ELSE
    LET symbol == DecodeSymbol6(clOrdId.rest) IN IF ~symbol.ok THEN Fail ELSE
    Ok([ priceExponent                    |-> priceExponent.value,
         qtyExponent                      |-> qtyExponent.value,
         orderQtyOptional                 |-> orderQtyOptional.value,
         ordType                          |-> ordType.value,
         execInst                         |-> execInst.value,
         price                            |-> price.value,
         triggerType                      |-> triggerType.value,
         triggerAction                    |-> triggerAction.value,
         triggerPrice                     |-> triggerPrice.value,
         triggerPriceType                 |-> triggerPriceType.value,
         triggerPriceDirection            |-> triggerPriceDirection.value,
         triggerTrailingDeltaBips         |-> triggerTrailingDeltaBips.value,
         pegOffsetValue                   |-> pegOffsetValue.value,
         pegPriceType                     |-> pegPriceType.value,
         pegMoveType                      |-> pegMoveType.value,
         pegOffsetType                    |-> pegOffsetType.value,
         side                             |-> side.value,
         timeInForce                      |-> timeInForce.value,
         maxFloor                         |-> maxFloor.value,
         cashOrderQty                     |-> cashOrderQty.value,
         targetStrategy                   |-> targetStrategy.value,
         strategyId                       |-> strategyId.value,
         selfTradePreventionMode          |-> selfTradePreventionMode.value,
         quoteNotionalLimit               |-> quoteNotionalLimit.value,
         listTriggeringInstructionsGroups |-> listTriggeringInstructionsGroups.value,
         clOrdId                          |-> clOrdId.value,
         symbol                           |-> symbol.value ], symbol.rest)

ZeroNewOrderListOrdersGroup ==
    [ priceExponent                    |-> [i \in 1 .. 1 |-> 0],
      qtyExponent                      |-> [i \in 1 .. 1 |-> 0],
      orderQtyOptional                 |-> [i \in 1 .. 8 |-> 0],
      ordType                          |-> [i \in 1 .. 1 |-> 0],
      execInst                         |-> [i \in 1 .. 1 |-> 0],
      price                            |-> [i \in 1 .. 8 |-> 0],
      triggerType                      |-> [i \in 1 .. 1 |-> 0],
      triggerAction                    |-> [i \in 1 .. 1 |-> 0],
      triggerPrice                     |-> [i \in 1 .. 8 |-> 0],
      triggerPriceType                 |-> [i \in 1 .. 1 |-> 0],
      triggerPriceDirection            |-> [i \in 1 .. 1 |-> 0],
      triggerTrailingDeltaBips         |-> [i \in 1 .. 8 |-> 0],
      pegOffsetValue                   |-> [i \in 1 .. 1 |-> 0],
      pegPriceType                     |-> [i \in 1 .. 1 |-> 0],
      pegMoveType                      |-> [i \in 1 .. 1 |-> 0],
      pegOffsetType                    |-> [i \in 1 .. 1 |-> 0],
      side                             |-> [i \in 1 .. 1 |-> 0],
      timeInForce                      |-> [i \in 1 .. 1 |-> 0],
      maxFloor                         |-> [i \in 1 .. 8 |-> 0],
      cashOrderQty                     |-> [i \in 1 .. 8 |-> 0],
      targetStrategy                   |-> [i \in 1 .. 4 |-> 0],
      strategyId                       |-> [i \in 1 .. 8 |-> 0],
      selfTradePreventionMode          |-> [i \in 1 .. 1 |-> 0],
      quoteNotionalLimit               |-> [i \in 1 .. 8 |-> 0],
      listTriggeringInstructionsGroups |-> ZeroListTriggeringInstructionsGroups,
      clOrdId                          |-> ZeroClOrdId6,
      symbol                           |-> ZeroSymbol6 ]

(* New Order List Orders Group at zero, then each field in turn at the values it is checked at *)
CheckedNewOrderListOrdersGroup ==
    { ZeroNewOrderListOrdersGroup }
        \cup { [ZeroNewOrderListOrdersGroup EXCEPT !.priceExponent = one] : one \in Sample(1) }
        \cup { [ZeroNewOrderListOrdersGroup EXCEPT !.qtyExponent = one] : one \in Sample(1) }
        \cup { [ZeroNewOrderListOrdersGroup EXCEPT !.orderQtyOptional = one] : one \in Sample(8) }
        \cup { [ZeroNewOrderListOrdersGroup EXCEPT !.ordType = one] : one \in Sample(1) }
        \cup { [ZeroNewOrderListOrdersGroup EXCEPT !.execInst = one] : one \in Sample(1) }
        \cup { [ZeroNewOrderListOrdersGroup EXCEPT !.price = one] : one \in Sample(8) }
        \cup { [ZeroNewOrderListOrdersGroup EXCEPT !.triggerType = one] : one \in Sample(1) }
        \cup { [ZeroNewOrderListOrdersGroup EXCEPT !.triggerAction = one] : one \in Sample(1) }
        \cup { [ZeroNewOrderListOrdersGroup EXCEPT !.triggerPrice = one] : one \in Sample(8) }
        \cup { [ZeroNewOrderListOrdersGroup EXCEPT !.triggerPriceType = one] : one \in Sample(1) }
        \cup { [ZeroNewOrderListOrdersGroup EXCEPT !.triggerPriceDirection = one] : one \in Sample(1) }
        \cup { [ZeroNewOrderListOrdersGroup EXCEPT !.triggerTrailingDeltaBips = one] : one \in Sample(8) }
        \cup { [ZeroNewOrderListOrdersGroup EXCEPT !.pegOffsetValue = one] : one \in Sample(1) }
        \cup { [ZeroNewOrderListOrdersGroup EXCEPT !.pegPriceType = one] : one \in Sample(1) }
        \cup { [ZeroNewOrderListOrdersGroup EXCEPT !.pegMoveType = one] : one \in Sample(1) }
        \cup { [ZeroNewOrderListOrdersGroup EXCEPT !.pegOffsetType = one] : one \in Sample(1) }
        \cup { [ZeroNewOrderListOrdersGroup EXCEPT !.side = one] : one \in Sample(1) }
        \cup { [ZeroNewOrderListOrdersGroup EXCEPT !.timeInForce = one] : one \in Sample(1) }
        \cup { [ZeroNewOrderListOrdersGroup EXCEPT !.maxFloor = one] : one \in Sample(8) }
        \cup { [ZeroNewOrderListOrdersGroup EXCEPT !.cashOrderQty = one] : one \in Sample(8) }
        \cup { [ZeroNewOrderListOrdersGroup EXCEPT !.targetStrategy = one] : one \in Sample(4) }
        \cup { [ZeroNewOrderListOrdersGroup EXCEPT !.strategyId = one] : one \in Sample(8) }
        \cup { [ZeroNewOrderListOrdersGroup EXCEPT !.selfTradePreventionMode = one] : one \in Sample(1) }
        \cup { [ZeroNewOrderListOrdersGroup EXCEPT !.quoteNotionalLimit = one] : one \in Sample(8) }
        \cup { [ZeroNewOrderListOrdersGroup EXCEPT !.listTriggeringInstructionsGroups = one] : one \in CheckedListTriggeringInstructionsGroups }
        \cup { [ZeroNewOrderListOrdersGroup EXCEPT !.clOrdId = one] : one \in CheckedClOrdId6 }
        \cup { [ZeroNewOrderListOrdersGroup EXCEPT !.symbol = one] : one \in CheckedSymbol6 }

(* A run of New Order List Orders Group, written one after another *)
RECURSIVE EncodeNewOrderListOrdersGroupList(_)
EncodeNewOrderListOrdersGroupList(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeNewOrderListOrdersGroup(Head(messages)) \o EncodeNewOrderListOrdersGroupList(Tail(messages))

(* As many New Order List Orders Group as the field that counts them says *)
RECURSIVE ReadNewOrderListOrdersGroupList(_, _)
ReadNewOrderListOrdersGroupList(bytes, count) ==
    IF count = 0
    THEN Ok(<< >>, bytes)
    ELSE LET one == DecodeNewOrderListOrdersGroup(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadNewOrderListOrdersGroupList(one.rest, count - 1)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One New Order List Orders Group of each kind, for the lists that carry them *)
OneNewOrderListOrdersGroup == { ZeroNewOrderListOrdersGroup }

(***************************************************************************)
(* New Order List Orders Groups                                            *)
(***************************************************************************)

NewOrderListOrdersGroups ==
    [ blockLengthUint16       : Sample(2),
      newOrderListOrdersGroup : SampleLists(OneNewOrderListOrdersGroup) ]

EncodeNewOrderListOrdersGroups(message) ==
    message.blockLengthUint16
        \o EncodeUIntBE(Len(message.newOrderListOrdersGroup), 1)
        \o EncodeNewOrderListOrdersGroupList(message.newOrderListOrdersGroup)

DecodeNewOrderListOrdersGroups(bytes) ==
    LET blockLengthUint16 == ReadBytes(bytes, 2) IN IF ~blockLengthUint16.ok THEN Fail ELSE
    LET numInGroupUint8 == ReadUIntBE(blockLengthUint16.rest, 1) IN IF ~numInGroupUint8.ok THEN Fail ELSE
    LET newOrderListOrdersGroup == ReadNewOrderListOrdersGroupList(numInGroupUint8.rest, numInGroupUint8.value) IN IF ~newOrderListOrdersGroup.ok THEN Fail ELSE
    Ok([ blockLengthUint16       |-> blockLengthUint16.value,
         newOrderListOrdersGroup |-> newOrderListOrdersGroup.value ], newOrderListOrdersGroup.rest)

ZeroNewOrderListOrdersGroups ==
    [ blockLengthUint16       |-> [i \in 1 .. 2 |-> 0],
      newOrderListOrdersGroup |-> << >> ]

(* New Order List Orders Groups at zero, then each field in turn at the values it is checked at *)
CheckedNewOrderListOrdersGroups ==
    { ZeroNewOrderListOrdersGroups }
        \cup { [ZeroNewOrderListOrdersGroups EXCEPT !.blockLengthUint16 = one] : one \in Sample(2) }
        \cup { [ZeroNewOrderListOrdersGroups EXCEPT !.newOrderListOrdersGroup = one] : one \in SampleLists(OneNewOrderListOrdersGroup) }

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
    [ contingencyType          : Sample(1),
      opo                      : Sample(1),
      newOrderListOrdersGroups : NewOrderListOrdersGroups,
      clListId                 : ClListId ]

EncodeNewOrderListMessage(message) ==
    message.contingencyType
        \o message.opo
        \o EncodeNewOrderListOrdersGroups(message.newOrderListOrdersGroups)
        \o EncodeClListId(message.clListId)

DecodeNewOrderListMessage(bytes) ==
    LET contingencyType == ReadBytes(bytes, 1) IN IF ~contingencyType.ok THEN Fail ELSE
    LET opo == ReadBytes(contingencyType.rest, 1) IN IF ~opo.ok THEN Fail ELSE
    LET newOrderListOrdersGroups == DecodeNewOrderListOrdersGroups(opo.rest) IN IF ~newOrderListOrdersGroups.ok THEN Fail ELSE
    LET clListId == DecodeClListId(newOrderListOrdersGroups.rest) IN IF ~clListId.ok THEN Fail ELSE
    Ok([ contingencyType          |-> contingencyType.value,
         opo                      |-> opo.value,
         newOrderListOrdersGroups |-> newOrderListOrdersGroups.value,
         clListId                 |-> clListId.value ], clListId.rest)

ZeroNewOrderListMessage ==
    [ contingencyType          |-> [i \in 1 .. 1 |-> 0],
      opo                      |-> [i \in 1 .. 1 |-> 0],
      newOrderListOrdersGroups |-> ZeroNewOrderListOrdersGroups,
      clListId                 |-> ZeroClListId ]

(* New Order List Message at zero, then each field in turn at the values it is checked at *)
CheckedNewOrderListMessage ==
    { ZeroNewOrderListMessage }
        \cup { [ZeroNewOrderListMessage EXCEPT !.contingencyType = one] : one \in Sample(1) }
        \cup { [ZeroNewOrderListMessage EXCEPT !.opo = one] : one \in Sample(1) }
        \cup { [ZeroNewOrderListMessage EXCEPT !.newOrderListOrdersGroups = one] : one \in CheckedNewOrderListOrdersGroups }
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
(* List Triggering Instructions Group: 3 bytes                             *)
(***************************************************************************)

ListTriggeringInstructionsGroup2 ==
    [ listTriggerType         : Sample(1),
      listTriggerTriggerIndex : Sample(1),
      listTriggerAction       : Sample(1) ]

EncodeListTriggeringInstructionsGroup2(message) ==
    message.listTriggerType
        \o message.listTriggerTriggerIndex
        \o message.listTriggerAction

DecodeListTriggeringInstructionsGroup2(bytes) ==
    LET listTriggerType == ReadBytes(bytes, 1) IN IF ~listTriggerType.ok THEN Fail ELSE
    LET listTriggerTriggerIndex == ReadBytes(listTriggerType.rest, 1) IN IF ~listTriggerTriggerIndex.ok THEN Fail ELSE
    LET listTriggerAction == ReadBytes(listTriggerTriggerIndex.rest, 1) IN IF ~listTriggerAction.ok THEN Fail ELSE
    Ok([ listTriggerType         |-> listTriggerType.value,
         listTriggerTriggerIndex |-> listTriggerTriggerIndex.value,
         listTriggerAction       |-> listTriggerAction.value ], listTriggerAction.rest)

ZeroListTriggeringInstructionsGroup2 ==
    [ listTriggerType         |-> [i \in 1 .. 1 |-> 0],
      listTriggerTriggerIndex |-> [i \in 1 .. 1 |-> 0],
      listTriggerAction       |-> [i \in 1 .. 1 |-> 0] ]

(* List Triggering Instructions Group at zero, then each field in turn at the values it is checked at *)
CheckedListTriggeringInstructionsGroup2 ==
    { ZeroListTriggeringInstructionsGroup2 }
        \cup { [ZeroListTriggeringInstructionsGroup2 EXCEPT !.listTriggerType = one] : one \in Sample(1) }
        \cup { [ZeroListTriggeringInstructionsGroup2 EXCEPT !.listTriggerTriggerIndex = one] : one \in Sample(1) }
        \cup { [ZeroListTriggeringInstructionsGroup2 EXCEPT !.listTriggerAction = one] : one \in Sample(1) }

(* A run of List Triggering Instructions Group, written one after another *)
RECURSIVE EncodeListTriggeringInstructionsGroup2List(_)
EncodeListTriggeringInstructionsGroup2List(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeListTriggeringInstructionsGroup2(Head(messages)) \o EncodeListTriggeringInstructionsGroup2List(Tail(messages))

(* As many List Triggering Instructions Group as the field that counts them says *)
RECURSIVE ReadListTriggeringInstructionsGroup2List(_, _)
ReadListTriggeringInstructionsGroup2List(bytes, count) ==
    IF count = 0
    THEN Ok(<< >>, bytes)
    ELSE LET one == DecodeListTriggeringInstructionsGroup2(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadListTriggeringInstructionsGroup2List(one.rest, count - 1)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One List Triggering Instructions Group of each kind, for the lists that carry them *)
OneListTriggeringInstructionsGroup2 == { ZeroListTriggeringInstructionsGroup2 }

(***************************************************************************)
(* List Triggering Instructions Groups                                     *)
(***************************************************************************)

ListTriggeringInstructionsGroups2 ==
    [ blockLengthUint8                : Sample(1),
      listTriggeringInstructionsGroup : SampleLists(OneListTriggeringInstructionsGroup2) ]

EncodeListTriggeringInstructionsGroups2(message) ==
    message.blockLengthUint8
        \o EncodeUIntBE(Len(message.listTriggeringInstructionsGroup), 1)
        \o EncodeListTriggeringInstructionsGroup2List(message.listTriggeringInstructionsGroup)

DecodeListTriggeringInstructionsGroups2(bytes) ==
    LET blockLengthUint8 == ReadBytes(bytes, 1) IN IF ~blockLengthUint8.ok THEN Fail ELSE
    LET numInGroupUint8 == ReadUIntBE(blockLengthUint8.rest, 1) IN IF ~numInGroupUint8.ok THEN Fail ELSE
    LET listTriggeringInstructionsGroup == ReadListTriggeringInstructionsGroup2List(numInGroupUint8.rest, numInGroupUint8.value) IN IF ~listTriggeringInstructionsGroup.ok THEN Fail ELSE
    Ok([ blockLengthUint8                |-> blockLengthUint8.value,
         listTriggeringInstructionsGroup |-> listTriggeringInstructionsGroup.value ], listTriggeringInstructionsGroup.rest)

ZeroListTriggeringInstructionsGroups2 ==
    [ blockLengthUint8                |-> [i \in 1 .. 1 |-> 0],
      listTriggeringInstructionsGroup |-> << >> ]

(* List Triggering Instructions Groups at zero, then each field in turn at the values it is checked at *)
CheckedListTriggeringInstructionsGroups2 ==
    { ZeroListTriggeringInstructionsGroups2 }
        \cup { [ZeroListTriggeringInstructionsGroups2 EXCEPT !.blockLengthUint8 = one] : one \in Sample(1) }
        \cup { [ZeroListTriggeringInstructionsGroups2 EXCEPT !.listTriggeringInstructionsGroup = one] : one \in SampleLists(OneListTriggeringInstructionsGroup2) }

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
(* List Status Orders Group                                                *)
(***************************************************************************)

ListStatusOrdersGroup ==
    [ orderId                          : Sample(8),
      ordRejReason                     : Sample(1),
      errorCodeOptional                : Sample(4),
      listTriggeringInstructionsGroups : ListTriggeringInstructionsGroups2,
      clOrdId                          : ClOrdId8,
      symbol                           : Symbol8,
      errorText                        : ErrorText4 ]

EncodeListStatusOrdersGroup(message) ==
    message.orderId
        \o message.ordRejReason
        \o message.errorCodeOptional
        \o EncodeListTriggeringInstructionsGroups2(message.listTriggeringInstructionsGroups)
        \o EncodeClOrdId8(message.clOrdId)
        \o EncodeSymbol8(message.symbol)
        \o EncodeErrorText4(message.errorText)

DecodeListStatusOrdersGroup(bytes) ==
    LET orderId == ReadBytes(bytes, 8) IN IF ~orderId.ok THEN Fail ELSE
    LET ordRejReason == ReadBytes(orderId.rest, 1) IN IF ~ordRejReason.ok THEN Fail ELSE
    LET errorCodeOptional == ReadBytes(ordRejReason.rest, 4) IN IF ~errorCodeOptional.ok THEN Fail ELSE
    LET listTriggeringInstructionsGroups == DecodeListTriggeringInstructionsGroups2(errorCodeOptional.rest) IN IF ~listTriggeringInstructionsGroups.ok THEN Fail ELSE
    LET clOrdId == DecodeClOrdId8(listTriggeringInstructionsGroups.rest) IN IF ~clOrdId.ok THEN Fail ELSE
    LET symbol == DecodeSymbol8(clOrdId.rest) IN IF ~symbol.ok THEN Fail ELSE
    LET errorText == DecodeErrorText4(symbol.rest) IN IF ~errorText.ok THEN Fail ELSE
    Ok([ orderId                          |-> orderId.value,
         ordRejReason                     |-> ordRejReason.value,
         errorCodeOptional                |-> errorCodeOptional.value,
         listTriggeringInstructionsGroups |-> listTriggeringInstructionsGroups.value,
         clOrdId                          |-> clOrdId.value,
         symbol                           |-> symbol.value,
         errorText                        |-> errorText.value ], errorText.rest)

ZeroListStatusOrdersGroup ==
    [ orderId                          |-> [i \in 1 .. 8 |-> 0],
      ordRejReason                     |-> [i \in 1 .. 1 |-> 0],
      errorCodeOptional                |-> [i \in 1 .. 4 |-> 0],
      listTriggeringInstructionsGroups |-> ZeroListTriggeringInstructionsGroups2,
      clOrdId                          |-> ZeroClOrdId8,
      symbol                           |-> ZeroSymbol8,
      errorText                        |-> ZeroErrorText4 ]

(* List Status Orders Group at zero, then each field in turn at the values it is checked at *)
CheckedListStatusOrdersGroup ==
    { ZeroListStatusOrdersGroup }
        \cup { [ZeroListStatusOrdersGroup EXCEPT !.orderId = one] : one \in Sample(8) }
        \cup { [ZeroListStatusOrdersGroup EXCEPT !.ordRejReason = one] : one \in Sample(1) }
        \cup { [ZeroListStatusOrdersGroup EXCEPT !.errorCodeOptional = one] : one \in Sample(4) }
        \cup { [ZeroListStatusOrdersGroup EXCEPT !.listTriggeringInstructionsGroups = one] : one \in CheckedListTriggeringInstructionsGroups2 }
        \cup { [ZeroListStatusOrdersGroup EXCEPT !.clOrdId = one] : one \in CheckedClOrdId8 }
        \cup { [ZeroListStatusOrdersGroup EXCEPT !.symbol = one] : one \in CheckedSymbol8 }
        \cup { [ZeroListStatusOrdersGroup EXCEPT !.errorText = one] : one \in CheckedErrorText4 }

(* A run of List Status Orders Group, written one after another *)
RECURSIVE EncodeListStatusOrdersGroupList(_)
EncodeListStatusOrdersGroupList(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeListStatusOrdersGroup(Head(messages)) \o EncodeListStatusOrdersGroupList(Tail(messages))

(* As many List Status Orders Group as the field that counts them says *)
RECURSIVE ReadListStatusOrdersGroupList(_, _)
ReadListStatusOrdersGroupList(bytes, count) ==
    IF count = 0
    THEN Ok(<< >>, bytes)
    ELSE LET one == DecodeListStatusOrdersGroup(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadListStatusOrdersGroupList(one.rest, count - 1)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One List Status Orders Group of each kind, for the lists that carry them *)
OneListStatusOrdersGroup == { ZeroListStatusOrdersGroup }

(***************************************************************************)
(* List Status Orders Groups                                               *)
(***************************************************************************)

ListStatusOrdersGroups ==
    [ blockLengthUint8      : Sample(1),
      listStatusOrdersGroup : SampleLists(OneListStatusOrdersGroup) ]

EncodeListStatusOrdersGroups(message) ==
    message.blockLengthUint8
        \o EncodeUIntBE(Len(message.listStatusOrdersGroup), 1)
        \o EncodeListStatusOrdersGroupList(message.listStatusOrdersGroup)

DecodeListStatusOrdersGroups(bytes) ==
    LET blockLengthUint8 == ReadBytes(bytes, 1) IN IF ~blockLengthUint8.ok THEN Fail ELSE
    LET numInGroupUint8 == ReadUIntBE(blockLengthUint8.rest, 1) IN IF ~numInGroupUint8.ok THEN Fail ELSE
    LET listStatusOrdersGroup == ReadListStatusOrdersGroupList(numInGroupUint8.rest, numInGroupUint8.value) IN IF ~listStatusOrdersGroup.ok THEN Fail ELSE
    Ok([ blockLengthUint8      |-> blockLengthUint8.value,
         listStatusOrdersGroup |-> listStatusOrdersGroup.value ], listStatusOrdersGroup.rest)

ZeroListStatusOrdersGroups ==
    [ blockLengthUint8      |-> [i \in 1 .. 1 |-> 0],
      listStatusOrdersGroup |-> << >> ]

(* List Status Orders Groups at zero, then each field in turn at the values it is checked at *)
CheckedListStatusOrdersGroups ==
    { ZeroListStatusOrdersGroups }
        \cup { [ZeroListStatusOrdersGroups EXCEPT !.blockLengthUint8 = one] : one \in Sample(1) }
        \cup { [ZeroListStatusOrdersGroups EXCEPT !.listStatusOrdersGroup = one] : one \in SampleLists(OneListStatusOrdersGroup) }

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
    [ listId                  : Sample(8),
      contingencyTypeOptional : Sample(1),
      listStatusType          : Sample(1),
      listOrderStatus         : Sample(1),
      listRejectReason        : Sample(1),
      transactTimeOptional    : Sample(8),
      listStatusOrdersGroups  : ListStatusOrdersGroups,
      clListId                : ClListId2,
      origClListId            : OrigClListId3 ]

EncodeListStatusMessage(message) ==
    message.listId
        \o message.contingencyTypeOptional
        \o message.listStatusType
        \o message.listOrderStatus
        \o message.listRejectReason
        \o message.transactTimeOptional
        \o EncodeListStatusOrdersGroups(message.listStatusOrdersGroups)
        \o EncodeClListId2(message.clListId)
        \o EncodeOrigClListId3(message.origClListId)

DecodeListStatusMessage(bytes) ==
    LET listId == ReadBytes(bytes, 8) IN IF ~listId.ok THEN Fail ELSE
    LET contingencyTypeOptional == ReadBytes(listId.rest, 1) IN IF ~contingencyTypeOptional.ok THEN Fail ELSE
    LET listStatusType == ReadBytes(contingencyTypeOptional.rest, 1) IN IF ~listStatusType.ok THEN Fail ELSE
    LET listOrderStatus == ReadBytes(listStatusType.rest, 1) IN IF ~listOrderStatus.ok THEN Fail ELSE
    LET listRejectReason == ReadBytes(listOrderStatus.rest, 1) IN IF ~listRejectReason.ok THEN Fail ELSE
    LET transactTimeOptional == ReadBytes(listRejectReason.rest, 8) IN IF ~transactTimeOptional.ok THEN Fail ELSE
    LET listStatusOrdersGroups == DecodeListStatusOrdersGroups(transactTimeOptional.rest) IN IF ~listStatusOrdersGroups.ok THEN Fail ELSE
    LET clListId == DecodeClListId2(listStatusOrdersGroups.rest) IN IF ~clListId.ok THEN Fail ELSE
    LET origClListId == DecodeOrigClListId3(clListId.rest) IN IF ~origClListId.ok THEN Fail ELSE
    Ok([ listId                  |-> listId.value,
         contingencyTypeOptional |-> contingencyTypeOptional.value,
         listStatusType          |-> listStatusType.value,
         listOrderStatus         |-> listOrderStatus.value,
         listRejectReason        |-> listRejectReason.value,
         transactTimeOptional    |-> transactTimeOptional.value,
         listStatusOrdersGroups  |-> listStatusOrdersGroups.value,
         clListId                |-> clListId.value,
         origClListId            |-> origClListId.value ], origClListId.rest)

ZeroListStatusMessage ==
    [ listId                  |-> [i \in 1 .. 8 |-> 0],
      contingencyTypeOptional |-> [i \in 1 .. 1 |-> 0],
      listStatusType          |-> [i \in 1 .. 1 |-> 0],
      listOrderStatus         |-> [i \in 1 .. 1 |-> 0],
      listRejectReason        |-> [i \in 1 .. 1 |-> 0],
      transactTimeOptional    |-> [i \in 1 .. 8 |-> 0],
      listStatusOrdersGroups  |-> ZeroListStatusOrdersGroups,
      clListId                |-> ZeroClListId2,
      origClListId            |-> ZeroOrigClListId3 ]

(* List Status Message at zero, then each field in turn at the values it is checked at *)
CheckedListStatusMessage ==
    { ZeroListStatusMessage }
        \cup { [ZeroListStatusMessage EXCEPT !.listId = one] : one \in Sample(8) }
        \cup { [ZeroListStatusMessage EXCEPT !.contingencyTypeOptional = one] : one \in Sample(1) }
        \cup { [ZeroListStatusMessage EXCEPT !.listStatusType = one] : one \in Sample(1) }
        \cup { [ZeroListStatusMessage EXCEPT !.listOrderStatus = one] : one \in Sample(1) }
        \cup { [ZeroListStatusMessage EXCEPT !.listRejectReason = one] : one \in Sample(1) }
        \cup { [ZeroListStatusMessage EXCEPT !.transactTimeOptional = one] : one \in Sample(8) }
        \cup { [ZeroListStatusMessage EXCEPT !.listStatusOrdersGroups = one] : one \in CheckedListStatusOrdersGroups }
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
(* Limit Indicators Group: 22 bytes                                        *)
(***************************************************************************)

LimitIndicatorsGroup ==
    [ limitType                    : Sample(1),
      limitCount                   : Sample(8),
      limitMax                     : Sample(8),
      limitResetInterval           : Sample(4),
      limitResetIntervalResolution : Sample(1) ]

EncodeLimitIndicatorsGroup(message) ==
    message.limitType
        \o message.limitCount
        \o message.limitMax
        \o message.limitResetInterval
        \o message.limitResetIntervalResolution

DecodeLimitIndicatorsGroup(bytes) ==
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

ZeroLimitIndicatorsGroup ==
    [ limitType                    |-> [i \in 1 .. 1 |-> 0],
      limitCount                   |-> [i \in 1 .. 8 |-> 0],
      limitMax                     |-> [i \in 1 .. 8 |-> 0],
      limitResetInterval           |-> [i \in 1 .. 4 |-> 0],
      limitResetIntervalResolution |-> [i \in 1 .. 1 |-> 0] ]

(* Limit Indicators Group at zero, then each field in turn at the values it is checked at *)
CheckedLimitIndicatorsGroup ==
    { ZeroLimitIndicatorsGroup }
        \cup { [ZeroLimitIndicatorsGroup EXCEPT !.limitType = one] : one \in Sample(1) }
        \cup { [ZeroLimitIndicatorsGroup EXCEPT !.limitCount = one] : one \in Sample(8) }
        \cup { [ZeroLimitIndicatorsGroup EXCEPT !.limitMax = one] : one \in Sample(8) }
        \cup { [ZeroLimitIndicatorsGroup EXCEPT !.limitResetInterval = one] : one \in Sample(4) }
        \cup { [ZeroLimitIndicatorsGroup EXCEPT !.limitResetIntervalResolution = one] : one \in Sample(1) }

(* A run of Limit Indicators Group, written one after another *)
RECURSIVE EncodeLimitIndicatorsGroupList(_)
EncodeLimitIndicatorsGroupList(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeLimitIndicatorsGroup(Head(messages)) \o EncodeLimitIndicatorsGroupList(Tail(messages))

(* As many Limit Indicators Group as the field that counts them says *)
RECURSIVE ReadLimitIndicatorsGroupList(_, _)
ReadLimitIndicatorsGroupList(bytes, count) ==
    IF count = 0
    THEN Ok(<< >>, bytes)
    ELSE LET one == DecodeLimitIndicatorsGroup(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadLimitIndicatorsGroupList(one.rest, count - 1)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Limit Indicators Group of each kind, for the lists that carry them *)
OneLimitIndicatorsGroup == { ZeroLimitIndicatorsGroup }

(***************************************************************************)
(* Limit Indicators Groups                                                 *)
(***************************************************************************)

LimitIndicatorsGroups ==
    [ blockLengthUint8     : Sample(1),
      limitIndicatorsGroup : SampleLists(OneLimitIndicatorsGroup) ]

EncodeLimitIndicatorsGroups(message) ==
    message.blockLengthUint8
        \o EncodeUIntBE(Len(message.limitIndicatorsGroup), 1)
        \o EncodeLimitIndicatorsGroupList(message.limitIndicatorsGroup)

DecodeLimitIndicatorsGroups(bytes) ==
    LET blockLengthUint8 == ReadBytes(bytes, 1) IN IF ~blockLengthUint8.ok THEN Fail ELSE
    LET numInGroupUint8 == ReadUIntBE(blockLengthUint8.rest, 1) IN IF ~numInGroupUint8.ok THEN Fail ELSE
    LET limitIndicatorsGroup == ReadLimitIndicatorsGroupList(numInGroupUint8.rest, numInGroupUint8.value) IN IF ~limitIndicatorsGroup.ok THEN Fail ELSE
    Ok([ blockLengthUint8     |-> blockLengthUint8.value,
         limitIndicatorsGroup |-> limitIndicatorsGroup.value ], limitIndicatorsGroup.rest)

ZeroLimitIndicatorsGroups ==
    [ blockLengthUint8     |-> [i \in 1 .. 1 |-> 0],
      limitIndicatorsGroup |-> << >> ]

(* Limit Indicators Groups at zero, then each field in turn at the values it is checked at *)
CheckedLimitIndicatorsGroups ==
    { ZeroLimitIndicatorsGroups }
        \cup { [ZeroLimitIndicatorsGroups EXCEPT !.blockLengthUint8 = one] : one \in Sample(1) }
        \cup { [ZeroLimitIndicatorsGroups EXCEPT !.limitIndicatorsGroup = one] : one \in SampleLists(OneLimitIndicatorsGroup) }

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
    [ limitIndicatorsGroups : LimitIndicatorsGroups,
      reqId                 : ReqId2 ]

EncodeLimitResponseMessage(message) ==
    EncodeLimitIndicatorsGroups(message.limitIndicatorsGroups)
        \o EncodeReqId2(message.reqId)

DecodeLimitResponseMessage(bytes) ==
    LET limitIndicatorsGroups == DecodeLimitIndicatorsGroups(bytes) IN IF ~limitIndicatorsGroups.ok THEN Fail ELSE
    LET reqId == DecodeReqId2(limitIndicatorsGroups.rest) IN IF ~reqId.ok THEN Fail ELSE
    Ok([ limitIndicatorsGroups |-> limitIndicatorsGroups.value,
         reqId                 |-> reqId.value ], reqId.rest)

ZeroLimitResponseMessage ==
    [ limitIndicatorsGroups |-> ZeroLimitIndicatorsGroups,
      reqId                 |-> ZeroReqId2 ]

(* Limit Response Message at zero, then each field in turn at the values it is checked at *)
CheckedLimitResponseMessage ==
    { ZeroLimitResponseMessage }
        \cup { [ZeroLimitResponseMessage EXCEPT !.limitIndicatorsGroups = one] : one \in CheckedLimitIndicatorsGroups }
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
(* Instrument List Related Sym Group                                       *)
(***************************************************************************)

InstrumentListRelatedSymGroup ==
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

EncodeInstrumentListRelatedSymGroup(message) ==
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

DecodeInstrumentListRelatedSymGroup(bytes) ==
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

ZeroInstrumentListRelatedSymGroup ==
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

(* Instrument List Related Sym Group at zero, then each field in turn at the values it is checked at *)
CheckedInstrumentListRelatedSymGroup ==
    { ZeroInstrumentListRelatedSymGroup }
        \cup { [ZeroInstrumentListRelatedSymGroup EXCEPT !.priceExponent = one] : one \in Sample(1) }
        \cup { [ZeroInstrumentListRelatedSymGroup EXCEPT !.qtyExponent = one] : one \in Sample(1) }
        \cup { [ZeroInstrumentListRelatedSymGroup EXCEPT !.minTradeVol = one] : one \in Sample(8) }
        \cup { [ZeroInstrumentListRelatedSymGroup EXCEPT !.maxTradeVol = one] : one \in Sample(8) }
        \cup { [ZeroInstrumentListRelatedSymGroup EXCEPT !.minQtyIncrement = one] : one \in Sample(8) }
        \cup { [ZeroInstrumentListRelatedSymGroup EXCEPT !.marketMinTradeVol = one] : one \in Sample(8) }
        \cup { [ZeroInstrumentListRelatedSymGroup EXCEPT !.marketMaxTradeVol = one] : one \in Sample(8) }
        \cup { [ZeroInstrumentListRelatedSymGroup EXCEPT !.marketMinQtyIncrement = one] : one \in Sample(8) }
        \cup { [ZeroInstrumentListRelatedSymGroup EXCEPT !.startPriceRange = one] : one \in Sample(8) }
        \cup { [ZeroInstrumentListRelatedSymGroup EXCEPT !.endPriceRange = one] : one \in Sample(8) }
        \cup { [ZeroInstrumentListRelatedSymGroup EXCEPT !.minPriceIncrement = one] : one \in Sample(8) }
        \cup { [ZeroInstrumentListRelatedSymGroup EXCEPT !.symbol = one] : one \in CheckedSymbol14 }
        \cup { [ZeroInstrumentListRelatedSymGroup EXCEPT !.currency = one] : one \in CheckedCurrency }

(* A run of Instrument List Related Sym Group, written one after another *)
RECURSIVE EncodeInstrumentListRelatedSymGroupList(_)
EncodeInstrumentListRelatedSymGroupList(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeInstrumentListRelatedSymGroup(Head(messages)) \o EncodeInstrumentListRelatedSymGroupList(Tail(messages))

(* As many Instrument List Related Sym Group as the field that counts them says *)
RECURSIVE ReadInstrumentListRelatedSymGroupList(_, _)
ReadInstrumentListRelatedSymGroupList(bytes, count) ==
    IF count = 0
    THEN Ok(<< >>, bytes)
    ELSE LET one == DecodeInstrumentListRelatedSymGroup(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadInstrumentListRelatedSymGroupList(one.rest, count - 1)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Instrument List Related Sym Group of each kind, for the lists that carry them *)
OneInstrumentListRelatedSymGroup == { ZeroInstrumentListRelatedSymGroup }

(***************************************************************************)
(* Instrument List Related Sym Groups                                      *)
(***************************************************************************)

InstrumentListRelatedSymGroups ==
    [ blockLengthUint16             : Sample(2),
      instrumentListRelatedSymGroup : SampleLists(OneInstrumentListRelatedSymGroup) ]

EncodeInstrumentListRelatedSymGroups(message) ==
    message.blockLengthUint16
        \o EncodeUIntLE(Len(message.instrumentListRelatedSymGroup), 2)
        \o EncodeInstrumentListRelatedSymGroupList(message.instrumentListRelatedSymGroup)

DecodeInstrumentListRelatedSymGroups(bytes) ==
    LET blockLengthUint16 == ReadBytes(bytes, 2) IN IF ~blockLengthUint16.ok THEN Fail ELSE
    LET numInGroupUint16 == ReadUIntLE(blockLengthUint16.rest, 2) IN IF ~numInGroupUint16.ok THEN Fail ELSE
    LET instrumentListRelatedSymGroup == ReadInstrumentListRelatedSymGroupList(numInGroupUint16.rest, numInGroupUint16.value) IN IF ~instrumentListRelatedSymGroup.ok THEN Fail ELSE
    Ok([ blockLengthUint16             |-> blockLengthUint16.value,
         instrumentListRelatedSymGroup |-> instrumentListRelatedSymGroup.value ], instrumentListRelatedSymGroup.rest)

ZeroInstrumentListRelatedSymGroups ==
    [ blockLengthUint16             |-> [i \in 1 .. 2 |-> 0],
      instrumentListRelatedSymGroup |-> << >> ]

(* Instrument List Related Sym Groups at zero, then each field in turn at the values it is checked at *)
CheckedInstrumentListRelatedSymGroups ==
    { ZeroInstrumentListRelatedSymGroups }
        \cup { [ZeroInstrumentListRelatedSymGroups EXCEPT !.blockLengthUint16 = one] : one \in Sample(2) }
        \cup { [ZeroInstrumentListRelatedSymGroups EXCEPT !.instrumentListRelatedSymGroup = one] : one \in SampleLists(OneInstrumentListRelatedSymGroup) }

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
    [ instrumentListRelatedSymGroups : InstrumentListRelatedSymGroups,
      instrumentReqId                : InstrumentReqId2 ]

EncodeInstrumentListMessage(message) ==
    EncodeInstrumentListRelatedSymGroups(message.instrumentListRelatedSymGroups)
        \o EncodeInstrumentReqId2(message.instrumentReqId)

DecodeInstrumentListMessage(bytes) ==
    LET instrumentListRelatedSymGroups == DecodeInstrumentListRelatedSymGroups(bytes) IN IF ~instrumentListRelatedSymGroups.ok THEN Fail ELSE
    LET instrumentReqId == DecodeInstrumentReqId2(instrumentListRelatedSymGroups.rest) IN IF ~instrumentReqId.ok THEN Fail ELSE
    Ok([ instrumentListRelatedSymGroups |-> instrumentListRelatedSymGroups.value,
         instrumentReqId                |-> instrumentReqId.value ], instrumentReqId.rest)

ZeroInstrumentListMessage ==
    [ instrumentListRelatedSymGroups |-> ZeroInstrumentListRelatedSymGroups,
      instrumentReqId                |-> ZeroInstrumentReqId2 ]

(* Instrument List Message at zero, then each field in turn at the values it is checked at *)
CheckedInstrumentListMessage ==
    { ZeroInstrumentListMessage }
        \cup { [ZeroInstrumentListMessage EXCEPT !.instrumentListRelatedSymGroups = one] : one \in CheckedInstrumentListRelatedSymGroups }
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
(* Market Data Request Related Sym Group                                   *)
(***************************************************************************)

MarketDataRequestRelatedSymGroup ==
    [ symbol : Symbol15 ]

EncodeMarketDataRequestRelatedSymGroup(message) ==
    EncodeSymbol15(message.symbol)

DecodeMarketDataRequestRelatedSymGroup(bytes) ==
    LET symbol == DecodeSymbol15(bytes) IN IF ~symbol.ok THEN Fail ELSE
    Ok([ symbol |-> symbol.value ], symbol.rest)

ZeroMarketDataRequestRelatedSymGroup ==
    [ symbol |-> ZeroSymbol15 ]

(* Market Data Request Related Sym Group at zero, then each field in turn at the values it is checked at *)
CheckedMarketDataRequestRelatedSymGroup ==
    { ZeroMarketDataRequestRelatedSymGroup }
        \cup { [ZeroMarketDataRequestRelatedSymGroup EXCEPT !.symbol = one] : one \in CheckedSymbol15 }

(* A run of Market Data Request Related Sym Group, written one after another *)
RECURSIVE EncodeMarketDataRequestRelatedSymGroupList(_)
EncodeMarketDataRequestRelatedSymGroupList(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeMarketDataRequestRelatedSymGroup(Head(messages)) \o EncodeMarketDataRequestRelatedSymGroupList(Tail(messages))

(* As many Market Data Request Related Sym Group as the field that counts them says *)
RECURSIVE ReadMarketDataRequestRelatedSymGroupList(_, _)
ReadMarketDataRequestRelatedSymGroupList(bytes, count) ==
    IF count = 0
    THEN Ok(<< >>, bytes)
    ELSE LET one == DecodeMarketDataRequestRelatedSymGroup(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadMarketDataRequestRelatedSymGroupList(one.rest, count - 1)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Market Data Request Related Sym Group of each kind, for the lists that carry them *)
OneMarketDataRequestRelatedSymGroup == { ZeroMarketDataRequestRelatedSymGroup }

(***************************************************************************)
(* Market Data Request Related Sym Groups                                  *)
(***************************************************************************)

MarketDataRequestRelatedSymGroups ==
    [ blockLengthUint16                : Sample(2),
      marketDataRequestRelatedSymGroup : SampleLists(OneMarketDataRequestRelatedSymGroup) ]

EncodeMarketDataRequestRelatedSymGroups(message) ==
    message.blockLengthUint16
        \o EncodeUIntLE(Len(message.marketDataRequestRelatedSymGroup), 2)
        \o EncodeMarketDataRequestRelatedSymGroupList(message.marketDataRequestRelatedSymGroup)

DecodeMarketDataRequestRelatedSymGroups(bytes) ==
    LET blockLengthUint16 == ReadBytes(bytes, 2) IN IF ~blockLengthUint16.ok THEN Fail ELSE
    LET numInGroupUint16 == ReadUIntLE(blockLengthUint16.rest, 2) IN IF ~numInGroupUint16.ok THEN Fail ELSE
    LET marketDataRequestRelatedSymGroup == ReadMarketDataRequestRelatedSymGroupList(numInGroupUint16.rest, numInGroupUint16.value) IN IF ~marketDataRequestRelatedSymGroup.ok THEN Fail ELSE
    Ok([ blockLengthUint16                |-> blockLengthUint16.value,
         marketDataRequestRelatedSymGroup |-> marketDataRequestRelatedSymGroup.value ], marketDataRequestRelatedSymGroup.rest)

ZeroMarketDataRequestRelatedSymGroups ==
    [ blockLengthUint16                |-> [i \in 1 .. 2 |-> 0],
      marketDataRequestRelatedSymGroup |-> << >> ]

(* Market Data Request Related Sym Groups at zero, then each field in turn at the values it is checked at *)
CheckedMarketDataRequestRelatedSymGroups ==
    { ZeroMarketDataRequestRelatedSymGroups }
        \cup { [ZeroMarketDataRequestRelatedSymGroups EXCEPT !.blockLengthUint16 = one] : one \in Sample(2) }
        \cup { [ZeroMarketDataRequestRelatedSymGroups EXCEPT !.marketDataRequestRelatedSymGroup = one] : one \in SampleLists(OneMarketDataRequestRelatedSymGroup) }

(***************************************************************************)
(* Md Entry Types Group: 1 bytes                                           *)
(***************************************************************************)

MdEntryTypesGroup ==
    [ mdEntryType : Sample(1) ]

EncodeMdEntryTypesGroup(message) ==
    message.mdEntryType

DecodeMdEntryTypesGroup(bytes) ==
    LET mdEntryType == ReadBytes(bytes, 1) IN IF ~mdEntryType.ok THEN Fail ELSE
    Ok([ mdEntryType |-> mdEntryType.value ], mdEntryType.rest)

ZeroMdEntryTypesGroup ==
    [ mdEntryType |-> [i \in 1 .. 1 |-> 0] ]

(* Md Entry Types Group at zero, then each field in turn at the values it is checked at *)
CheckedMdEntryTypesGroup ==
    { ZeroMdEntryTypesGroup }
        \cup { [ZeroMdEntryTypesGroup EXCEPT !.mdEntryType = one] : one \in Sample(1) }

(* A run of Md Entry Types Group, written one after another *)
RECURSIVE EncodeMdEntryTypesGroupList(_)
EncodeMdEntryTypesGroupList(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeMdEntryTypesGroup(Head(messages)) \o EncodeMdEntryTypesGroupList(Tail(messages))

(* As many Md Entry Types Group as the field that counts them says *)
RECURSIVE ReadMdEntryTypesGroupList(_, _)
ReadMdEntryTypesGroupList(bytes, count) ==
    IF count = 0
    THEN Ok(<< >>, bytes)
    ELSE LET one == DecodeMdEntryTypesGroup(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadMdEntryTypesGroupList(one.rest, count - 1)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Md Entry Types Group of each kind, for the lists that carry them *)
OneMdEntryTypesGroup == { ZeroMdEntryTypesGroup }

(***************************************************************************)
(* Md Entry Types Groups                                                   *)
(***************************************************************************)

MdEntryTypesGroups ==
    [ blockLengthUint8  : Sample(1),
      mdEntryTypesGroup : SampleLists(OneMdEntryTypesGroup) ]

EncodeMdEntryTypesGroups(message) ==
    message.blockLengthUint8
        \o EncodeUIntBE(Len(message.mdEntryTypesGroup), 1)
        \o EncodeMdEntryTypesGroupList(message.mdEntryTypesGroup)

DecodeMdEntryTypesGroups(bytes) ==
    LET blockLengthUint8 == ReadBytes(bytes, 1) IN IF ~blockLengthUint8.ok THEN Fail ELSE
    LET numInGroupUint8 == ReadUIntBE(blockLengthUint8.rest, 1) IN IF ~numInGroupUint8.ok THEN Fail ELSE
    LET mdEntryTypesGroup == ReadMdEntryTypesGroupList(numInGroupUint8.rest, numInGroupUint8.value) IN IF ~mdEntryTypesGroup.ok THEN Fail ELSE
    Ok([ blockLengthUint8  |-> blockLengthUint8.value,
         mdEntryTypesGroup |-> mdEntryTypesGroup.value ], mdEntryTypesGroup.rest)

ZeroMdEntryTypesGroups ==
    [ blockLengthUint8  |-> [i \in 1 .. 1 |-> 0],
      mdEntryTypesGroup |-> << >> ]

(* Md Entry Types Groups at zero, then each field in turn at the values it is checked at *)
CheckedMdEntryTypesGroups ==
    { ZeroMdEntryTypesGroups }
        \cup { [ZeroMdEntryTypesGroups EXCEPT !.blockLengthUint8 = one] : one \in Sample(1) }
        \cup { [ZeroMdEntryTypesGroups EXCEPT !.mdEntryTypesGroup = one] : one \in SampleLists(OneMdEntryTypesGroup) }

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
    [ subscriptionRequestType           : Sample(1),
      marketDepth                       : Sample(2),
      aggregatedBook                    : Sample(1),
      marketDataRequestRelatedSymGroups : MarketDataRequestRelatedSymGroups,
      mdEntryTypesGroups                : MdEntryTypesGroups,
      mdReqId                           : MdReqId ]

EncodeMarketDataRequestMessage(message) ==
    message.subscriptionRequestType
        \o message.marketDepth
        \o message.aggregatedBook
        \o EncodeMarketDataRequestRelatedSymGroups(message.marketDataRequestRelatedSymGroups)
        \o EncodeMdEntryTypesGroups(message.mdEntryTypesGroups)
        \o EncodeMdReqId(message.mdReqId)

DecodeMarketDataRequestMessage(bytes) ==
    LET subscriptionRequestType == ReadBytes(bytes, 1) IN IF ~subscriptionRequestType.ok THEN Fail ELSE
    LET marketDepth == ReadBytes(subscriptionRequestType.rest, 2) IN IF ~marketDepth.ok THEN Fail ELSE
    LET aggregatedBook == ReadBytes(marketDepth.rest, 1) IN IF ~aggregatedBook.ok THEN Fail ELSE
    LET marketDataRequestRelatedSymGroups == DecodeMarketDataRequestRelatedSymGroups(aggregatedBook.rest) IN IF ~marketDataRequestRelatedSymGroups.ok THEN Fail ELSE
    LET mdEntryTypesGroups == DecodeMdEntryTypesGroups(marketDataRequestRelatedSymGroups.rest) IN IF ~mdEntryTypesGroups.ok THEN Fail ELSE
    LET mdReqId == DecodeMdReqId(mdEntryTypesGroups.rest) IN IF ~mdReqId.ok THEN Fail ELSE
    Ok([ subscriptionRequestType           |-> subscriptionRequestType.value,
         marketDepth                       |-> marketDepth.value,
         aggregatedBook                    |-> aggregatedBook.value,
         marketDataRequestRelatedSymGroups |-> marketDataRequestRelatedSymGroups.value,
         mdEntryTypesGroups                |-> mdEntryTypesGroups.value,
         mdReqId                           |-> mdReqId.value ], mdReqId.rest)

ZeroMarketDataRequestMessage ==
    [ subscriptionRequestType           |-> [i \in 1 .. 1 |-> 0],
      marketDepth                       |-> [i \in 1 .. 2 |-> 0],
      aggregatedBook                    |-> [i \in 1 .. 1 |-> 0],
      marketDataRequestRelatedSymGroups |-> ZeroMarketDataRequestRelatedSymGroups,
      mdEntryTypesGroups                |-> ZeroMdEntryTypesGroups,
      mdReqId                           |-> ZeroMdReqId ]

(* Market Data Request Message at zero, then each field in turn at the values it is checked at *)
CheckedMarketDataRequestMessage ==
    { ZeroMarketDataRequestMessage }
        \cup { [ZeroMarketDataRequestMessage EXCEPT !.subscriptionRequestType = one] : one \in Sample(1) }
        \cup { [ZeroMarketDataRequestMessage EXCEPT !.marketDepth = one] : one \in Sample(2) }
        \cup { [ZeroMarketDataRequestMessage EXCEPT !.aggregatedBook = one] : one \in Sample(1) }
        \cup { [ZeroMarketDataRequestMessage EXCEPT !.marketDataRequestRelatedSymGroups = one] : one \in CheckedMarketDataRequestRelatedSymGroups }
        \cup { [ZeroMarketDataRequestMessage EXCEPT !.mdEntryTypesGroups = one] : one \in CheckedMdEntryTypesGroups }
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
(* Snapshot Md Entries Bids Group: 16 bytes                                *)
(***************************************************************************)

SnapshotMdEntriesBidsGroup ==
    [ mdEntryPx   : Sample(8),
      mdEntrySize : Sample(8) ]

EncodeSnapshotMdEntriesBidsGroup(message) ==
    message.mdEntryPx
        \o message.mdEntrySize

DecodeSnapshotMdEntriesBidsGroup(bytes) ==
    LET mdEntryPx == ReadBytes(bytes, 8) IN IF ~mdEntryPx.ok THEN Fail ELSE
    LET mdEntrySize == ReadBytes(mdEntryPx.rest, 8) IN IF ~mdEntrySize.ok THEN Fail ELSE
    Ok([ mdEntryPx   |-> mdEntryPx.value,
         mdEntrySize |-> mdEntrySize.value ], mdEntrySize.rest)

ZeroSnapshotMdEntriesBidsGroup ==
    [ mdEntryPx   |-> [i \in 1 .. 8 |-> 0],
      mdEntrySize |-> [i \in 1 .. 8 |-> 0] ]

(* Snapshot Md Entries Bids Group at zero, then each field in turn at the values it is checked at *)
CheckedSnapshotMdEntriesBidsGroup ==
    { ZeroSnapshotMdEntriesBidsGroup }
        \cup { [ZeroSnapshotMdEntriesBidsGroup EXCEPT !.mdEntryPx = one] : one \in Sample(8) }
        \cup { [ZeroSnapshotMdEntriesBidsGroup EXCEPT !.mdEntrySize = one] : one \in Sample(8) }

(* A run of Snapshot Md Entries Bids Group, written one after another *)
RECURSIVE EncodeSnapshotMdEntriesBidsGroupList(_)
EncodeSnapshotMdEntriesBidsGroupList(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeSnapshotMdEntriesBidsGroup(Head(messages)) \o EncodeSnapshotMdEntriesBidsGroupList(Tail(messages))

(* As many Snapshot Md Entries Bids Group as the field that counts them says *)
RECURSIVE ReadSnapshotMdEntriesBidsGroupList(_, _)
ReadSnapshotMdEntriesBidsGroupList(bytes, count) ==
    IF count = 0
    THEN Ok(<< >>, bytes)
    ELSE LET one == DecodeSnapshotMdEntriesBidsGroup(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadSnapshotMdEntriesBidsGroupList(one.rest, count - 1)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Snapshot Md Entries Bids Group of each kind, for the lists that carry them *)
OneSnapshotMdEntriesBidsGroup == { ZeroSnapshotMdEntriesBidsGroup }

(***************************************************************************)
(* Snapshot Md Entries Bids Groups                                         *)
(***************************************************************************)

SnapshotMdEntriesBidsGroups ==
    [ blockLengthUint8           : Sample(1),
      snapshotMdEntriesBidsGroup : SampleLists(OneSnapshotMdEntriesBidsGroup) ]

EncodeSnapshotMdEntriesBidsGroups(message) ==
    message.blockLengthUint8
        \o EncodeUIntLE(Len(message.snapshotMdEntriesBidsGroup), 2)
        \o EncodeSnapshotMdEntriesBidsGroupList(message.snapshotMdEntriesBidsGroup)

DecodeSnapshotMdEntriesBidsGroups(bytes) ==
    LET blockLengthUint8 == ReadBytes(bytes, 1) IN IF ~blockLengthUint8.ok THEN Fail ELSE
    LET numInGroupUint16 == ReadUIntLE(blockLengthUint8.rest, 2) IN IF ~numInGroupUint16.ok THEN Fail ELSE
    LET snapshotMdEntriesBidsGroup == ReadSnapshotMdEntriesBidsGroupList(numInGroupUint16.rest, numInGroupUint16.value) IN IF ~snapshotMdEntriesBidsGroup.ok THEN Fail ELSE
    Ok([ blockLengthUint8           |-> blockLengthUint8.value,
         snapshotMdEntriesBidsGroup |-> snapshotMdEntriesBidsGroup.value ], snapshotMdEntriesBidsGroup.rest)

ZeroSnapshotMdEntriesBidsGroups ==
    [ blockLengthUint8           |-> [i \in 1 .. 1 |-> 0],
      snapshotMdEntriesBidsGroup |-> << >> ]

(* Snapshot Md Entries Bids Groups at zero, then each field in turn at the values it is checked at *)
CheckedSnapshotMdEntriesBidsGroups ==
    { ZeroSnapshotMdEntriesBidsGroups }
        \cup { [ZeroSnapshotMdEntriesBidsGroups EXCEPT !.blockLengthUint8 = one] : one \in Sample(1) }
        \cup { [ZeroSnapshotMdEntriesBidsGroups EXCEPT !.snapshotMdEntriesBidsGroup = one] : one \in SampleLists(OneSnapshotMdEntriesBidsGroup) }

(***************************************************************************)
(* Snapshot Md Entries Asks Group: 16 bytes                                *)
(***************************************************************************)

SnapshotMdEntriesAsksGroup ==
    [ mdEntryPx   : Sample(8),
      mdEntrySize : Sample(8) ]

EncodeSnapshotMdEntriesAsksGroup(message) ==
    message.mdEntryPx
        \o message.mdEntrySize

DecodeSnapshotMdEntriesAsksGroup(bytes) ==
    LET mdEntryPx == ReadBytes(bytes, 8) IN IF ~mdEntryPx.ok THEN Fail ELSE
    LET mdEntrySize == ReadBytes(mdEntryPx.rest, 8) IN IF ~mdEntrySize.ok THEN Fail ELSE
    Ok([ mdEntryPx   |-> mdEntryPx.value,
         mdEntrySize |-> mdEntrySize.value ], mdEntrySize.rest)

ZeroSnapshotMdEntriesAsksGroup ==
    [ mdEntryPx   |-> [i \in 1 .. 8 |-> 0],
      mdEntrySize |-> [i \in 1 .. 8 |-> 0] ]

(* Snapshot Md Entries Asks Group at zero, then each field in turn at the values it is checked at *)
CheckedSnapshotMdEntriesAsksGroup ==
    { ZeroSnapshotMdEntriesAsksGroup }
        \cup { [ZeroSnapshotMdEntriesAsksGroup EXCEPT !.mdEntryPx = one] : one \in Sample(8) }
        \cup { [ZeroSnapshotMdEntriesAsksGroup EXCEPT !.mdEntrySize = one] : one \in Sample(8) }

(* A run of Snapshot Md Entries Asks Group, written one after another *)
RECURSIVE EncodeSnapshotMdEntriesAsksGroupList(_)
EncodeSnapshotMdEntriesAsksGroupList(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeSnapshotMdEntriesAsksGroup(Head(messages)) \o EncodeSnapshotMdEntriesAsksGroupList(Tail(messages))

(* As many Snapshot Md Entries Asks Group as the field that counts them says *)
RECURSIVE ReadSnapshotMdEntriesAsksGroupList(_, _)
ReadSnapshotMdEntriesAsksGroupList(bytes, count) ==
    IF count = 0
    THEN Ok(<< >>, bytes)
    ELSE LET one == DecodeSnapshotMdEntriesAsksGroup(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadSnapshotMdEntriesAsksGroupList(one.rest, count - 1)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Snapshot Md Entries Asks Group of each kind, for the lists that carry them *)
OneSnapshotMdEntriesAsksGroup == { ZeroSnapshotMdEntriesAsksGroup }

(***************************************************************************)
(* Snapshot Md Entries Asks Groups                                         *)
(***************************************************************************)

SnapshotMdEntriesAsksGroups ==
    [ blockLengthUint8           : Sample(1),
      snapshotMdEntriesAsksGroup : SampleLists(OneSnapshotMdEntriesAsksGroup) ]

EncodeSnapshotMdEntriesAsksGroups(message) ==
    message.blockLengthUint8
        \o EncodeUIntLE(Len(message.snapshotMdEntriesAsksGroup), 2)
        \o EncodeSnapshotMdEntriesAsksGroupList(message.snapshotMdEntriesAsksGroup)

DecodeSnapshotMdEntriesAsksGroups(bytes) ==
    LET blockLengthUint8 == ReadBytes(bytes, 1) IN IF ~blockLengthUint8.ok THEN Fail ELSE
    LET numInGroupUint16 == ReadUIntLE(blockLengthUint8.rest, 2) IN IF ~numInGroupUint16.ok THEN Fail ELSE
    LET snapshotMdEntriesAsksGroup == ReadSnapshotMdEntriesAsksGroupList(numInGroupUint16.rest, numInGroupUint16.value) IN IF ~snapshotMdEntriesAsksGroup.ok THEN Fail ELSE
    Ok([ blockLengthUint8           |-> blockLengthUint8.value,
         snapshotMdEntriesAsksGroup |-> snapshotMdEntriesAsksGroup.value ], snapshotMdEntriesAsksGroup.rest)

ZeroSnapshotMdEntriesAsksGroups ==
    [ blockLengthUint8           |-> [i \in 1 .. 1 |-> 0],
      snapshotMdEntriesAsksGroup |-> << >> ]

(* Snapshot Md Entries Asks Groups at zero, then each field in turn at the values it is checked at *)
CheckedSnapshotMdEntriesAsksGroups ==
    { ZeroSnapshotMdEntriesAsksGroups }
        \cup { [ZeroSnapshotMdEntriesAsksGroups EXCEPT !.blockLengthUint8 = one] : one \in Sample(1) }
        \cup { [ZeroSnapshotMdEntriesAsksGroups EXCEPT !.snapshotMdEntriesAsksGroup = one] : one \in SampleLists(OneSnapshotMdEntriesAsksGroup) }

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
    [ lastBookUpdateIdOptional    : Sample(8),
      priceExponent               : Sample(1),
      qtyExponent                 : Sample(1),
      snapshotMdEntriesBidsGroups : SnapshotMdEntriesBidsGroups,
      snapshotMdEntriesAsksGroups : SnapshotMdEntriesAsksGroups,
      symbol                      : Symbol16 ]

EncodeMarketDataSnapshotMessage(message) ==
    message.lastBookUpdateIdOptional
        \o message.priceExponent
        \o message.qtyExponent
        \o EncodeSnapshotMdEntriesBidsGroups(message.snapshotMdEntriesBidsGroups)
        \o EncodeSnapshotMdEntriesAsksGroups(message.snapshotMdEntriesAsksGroups)
        \o EncodeSymbol16(message.symbol)

DecodeMarketDataSnapshotMessage(bytes) ==
    LET lastBookUpdateIdOptional == ReadBytes(bytes, 8) IN IF ~lastBookUpdateIdOptional.ok THEN Fail ELSE
    LET priceExponent == ReadBytes(lastBookUpdateIdOptional.rest, 1) IN IF ~priceExponent.ok THEN Fail ELSE
    LET qtyExponent == ReadBytes(priceExponent.rest, 1) IN IF ~qtyExponent.ok THEN Fail ELSE
    LET snapshotMdEntriesBidsGroups == DecodeSnapshotMdEntriesBidsGroups(qtyExponent.rest) IN IF ~snapshotMdEntriesBidsGroups.ok THEN Fail ELSE
    LET snapshotMdEntriesAsksGroups == DecodeSnapshotMdEntriesAsksGroups(snapshotMdEntriesBidsGroups.rest) IN IF ~snapshotMdEntriesAsksGroups.ok THEN Fail ELSE
    LET symbol == DecodeSymbol16(snapshotMdEntriesAsksGroups.rest) IN IF ~symbol.ok THEN Fail ELSE
    Ok([ lastBookUpdateIdOptional    |-> lastBookUpdateIdOptional.value,
         priceExponent               |-> priceExponent.value,
         qtyExponent                 |-> qtyExponent.value,
         snapshotMdEntriesBidsGroups |-> snapshotMdEntriesBidsGroups.value,
         snapshotMdEntriesAsksGroups |-> snapshotMdEntriesAsksGroups.value,
         symbol                      |-> symbol.value ], symbol.rest)

ZeroMarketDataSnapshotMessage ==
    [ lastBookUpdateIdOptional    |-> [i \in 1 .. 8 |-> 0],
      priceExponent               |-> [i \in 1 .. 1 |-> 0],
      qtyExponent                 |-> [i \in 1 .. 1 |-> 0],
      snapshotMdEntriesBidsGroups |-> ZeroSnapshotMdEntriesBidsGroups,
      snapshotMdEntriesAsksGroups |-> ZeroSnapshotMdEntriesAsksGroups,
      symbol                      |-> ZeroSymbol16 ]

(* Market Data Snapshot Message at zero, then each field in turn at the values it is checked at *)
CheckedMarketDataSnapshotMessage ==
    { ZeroMarketDataSnapshotMessage }
        \cup { [ZeroMarketDataSnapshotMessage EXCEPT !.lastBookUpdateIdOptional = one] : one \in Sample(8) }
        \cup { [ZeroMarketDataSnapshotMessage EXCEPT !.priceExponent = one] : one \in Sample(1) }
        \cup { [ZeroMarketDataSnapshotMessage EXCEPT !.qtyExponent = one] : one \in Sample(1) }
        \cup { [ZeroMarketDataSnapshotMessage EXCEPT !.snapshotMdEntriesBidsGroups = one] : one \in CheckedSnapshotMdEntriesBidsGroups }
        \cup { [ZeroMarketDataSnapshotMessage EXCEPT !.snapshotMdEntriesAsksGroups = one] : one \in CheckedSnapshotMdEntriesAsksGroups }
        \cup { [ZeroMarketDataSnapshotMessage EXCEPT !.symbol = one] : one \in CheckedSymbol16 }

(***************************************************************************)
(* Trade Md Entries Group: 25 bytes                                        *)
(***************************************************************************)

TradeMdEntriesGroup ==
    [ tradeId       : Sample(8),
      mdEntryPx     : Sample(8),
      mdEntrySize   : Sample(8),
      aggressorSide : Sample(1) ]

EncodeTradeMdEntriesGroup(message) ==
    message.tradeId
        \o message.mdEntryPx
        \o message.mdEntrySize
        \o message.aggressorSide

DecodeTradeMdEntriesGroup(bytes) ==
    LET tradeId == ReadBytes(bytes, 8) IN IF ~tradeId.ok THEN Fail ELSE
    LET mdEntryPx == ReadBytes(tradeId.rest, 8) IN IF ~mdEntryPx.ok THEN Fail ELSE
    LET mdEntrySize == ReadBytes(mdEntryPx.rest, 8) IN IF ~mdEntrySize.ok THEN Fail ELSE
    LET aggressorSide == ReadBytes(mdEntrySize.rest, 1) IN IF ~aggressorSide.ok THEN Fail ELSE
    Ok([ tradeId       |-> tradeId.value,
         mdEntryPx     |-> mdEntryPx.value,
         mdEntrySize   |-> mdEntrySize.value,
         aggressorSide |-> aggressorSide.value ], aggressorSide.rest)

ZeroTradeMdEntriesGroup ==
    [ tradeId       |-> [i \in 1 .. 8 |-> 0],
      mdEntryPx     |-> [i \in 1 .. 8 |-> 0],
      mdEntrySize   |-> [i \in 1 .. 8 |-> 0],
      aggressorSide |-> [i \in 1 .. 1 |-> 0] ]

(* Trade Md Entries Group at zero, then each field in turn at the values it is checked at *)
CheckedTradeMdEntriesGroup ==
    { ZeroTradeMdEntriesGroup }
        \cup { [ZeroTradeMdEntriesGroup EXCEPT !.tradeId = one] : one \in Sample(8) }
        \cup { [ZeroTradeMdEntriesGroup EXCEPT !.mdEntryPx = one] : one \in Sample(8) }
        \cup { [ZeroTradeMdEntriesGroup EXCEPT !.mdEntrySize = one] : one \in Sample(8) }
        \cup { [ZeroTradeMdEntriesGroup EXCEPT !.aggressorSide = one] : one \in Sample(1) }

(* A run of Trade Md Entries Group, written one after another *)
RECURSIVE EncodeTradeMdEntriesGroupList(_)
EncodeTradeMdEntriesGroupList(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeTradeMdEntriesGroup(Head(messages)) \o EncodeTradeMdEntriesGroupList(Tail(messages))

(* As many Trade Md Entries Group as the field that counts them says *)
RECURSIVE ReadTradeMdEntriesGroupList(_, _)
ReadTradeMdEntriesGroupList(bytes, count) ==
    IF count = 0
    THEN Ok(<< >>, bytes)
    ELSE LET one == DecodeTradeMdEntriesGroup(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadTradeMdEntriesGroupList(one.rest, count - 1)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Trade Md Entries Group of each kind, for the lists that carry them *)
OneTradeMdEntriesGroup == { ZeroTradeMdEntriesGroup }

(***************************************************************************)
(* Trade Md Entries Groups                                                 *)
(***************************************************************************)

TradeMdEntriesGroups ==
    [ blockLengthUint16   : Sample(2),
      tradeMdEntriesGroup : SampleLists(OneTradeMdEntriesGroup) ]

EncodeTradeMdEntriesGroups(message) ==
    message.blockLengthUint16
        \o EncodeUIntLE(Len(message.tradeMdEntriesGroup), 4)
        \o EncodeTradeMdEntriesGroupList(message.tradeMdEntriesGroup)

DecodeTradeMdEntriesGroups(bytes) ==
    LET blockLengthUint16 == ReadBytes(bytes, 2) IN IF ~blockLengthUint16.ok THEN Fail ELSE
    LET numInGroupUint32 == ReadUIntLE(blockLengthUint16.rest, 4) IN IF ~numInGroupUint32.ok THEN Fail ELSE
    LET tradeMdEntriesGroup == ReadTradeMdEntriesGroupList(numInGroupUint32.rest, numInGroupUint32.value) IN IF ~tradeMdEntriesGroup.ok THEN Fail ELSE
    Ok([ blockLengthUint16   |-> blockLengthUint16.value,
         tradeMdEntriesGroup |-> tradeMdEntriesGroup.value ], tradeMdEntriesGroup.rest)

ZeroTradeMdEntriesGroups ==
    [ blockLengthUint16   |-> [i \in 1 .. 2 |-> 0],
      tradeMdEntriesGroup |-> << >> ]

(* Trade Md Entries Groups at zero, then each field in turn at the values it is checked at *)
CheckedTradeMdEntriesGroups ==
    { ZeroTradeMdEntriesGroups }
        \cup { [ZeroTradeMdEntriesGroups EXCEPT !.blockLengthUint16 = one] : one \in Sample(2) }
        \cup { [ZeroTradeMdEntriesGroups EXCEPT !.tradeMdEntriesGroup = one] : one \in SampleLists(OneTradeMdEntriesGroup) }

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
    [ transactTime         : Sample(8),
      priceExponent        : Sample(1),
      qtyExponent          : Sample(1),
      tradeMdEntriesGroups : TradeMdEntriesGroups,
      symbol               : Symbol17 ]

EncodeMarketDataIncrementalTradeMessage(message) ==
    message.transactTime
        \o message.priceExponent
        \o message.qtyExponent
        \o EncodeTradeMdEntriesGroups(message.tradeMdEntriesGroups)
        \o EncodeSymbol17(message.symbol)

DecodeMarketDataIncrementalTradeMessage(bytes) ==
    LET transactTime == ReadBytes(bytes, 8) IN IF ~transactTime.ok THEN Fail ELSE
    LET priceExponent == ReadBytes(transactTime.rest, 1) IN IF ~priceExponent.ok THEN Fail ELSE
    LET qtyExponent == ReadBytes(priceExponent.rest, 1) IN IF ~qtyExponent.ok THEN Fail ELSE
    LET tradeMdEntriesGroups == DecodeTradeMdEntriesGroups(qtyExponent.rest) IN IF ~tradeMdEntriesGroups.ok THEN Fail ELSE
    LET symbol == DecodeSymbol17(tradeMdEntriesGroups.rest) IN IF ~symbol.ok THEN Fail ELSE
    Ok([ transactTime         |-> transactTime.value,
         priceExponent        |-> priceExponent.value,
         qtyExponent          |-> qtyExponent.value,
         tradeMdEntriesGroups |-> tradeMdEntriesGroups.value,
         symbol               |-> symbol.value ], symbol.rest)

ZeroMarketDataIncrementalTradeMessage ==
    [ transactTime         |-> [i \in 1 .. 8 |-> 0],
      priceExponent        |-> [i \in 1 .. 1 |-> 0],
      qtyExponent          |-> [i \in 1 .. 1 |-> 0],
      tradeMdEntriesGroups |-> ZeroTradeMdEntriesGroups,
      symbol               |-> ZeroSymbol17 ]

(* Market Data Incremental Trade Message at zero, then each field in turn at the values it is checked at *)
CheckedMarketDataIncrementalTradeMessage ==
    { ZeroMarketDataIncrementalTradeMessage }
        \cup { [ZeroMarketDataIncrementalTradeMessage EXCEPT !.transactTime = one] : one \in Sample(8) }
        \cup { [ZeroMarketDataIncrementalTradeMessage EXCEPT !.priceExponent = one] : one \in Sample(1) }
        \cup { [ZeroMarketDataIncrementalTradeMessage EXCEPT !.qtyExponent = one] : one \in Sample(1) }
        \cup { [ZeroMarketDataIncrementalTradeMessage EXCEPT !.tradeMdEntriesGroups = one] : one \in CheckedTradeMdEntriesGroups }
        \cup { [ZeroMarketDataIncrementalTradeMessage EXCEPT !.symbol = one] : one \in CheckedSymbol17 }

(***************************************************************************)
(* Book Ticker Md Entries Bids Group: 16 bytes                             *)
(***************************************************************************)

BookTickerMdEntriesBidsGroup ==
    [ mdEntryPx           : Sample(8),
      mdEntrySizeOptional : Sample(8) ]

EncodeBookTickerMdEntriesBidsGroup(message) ==
    message.mdEntryPx
        \o message.mdEntrySizeOptional

DecodeBookTickerMdEntriesBidsGroup(bytes) ==
    LET mdEntryPx == ReadBytes(bytes, 8) IN IF ~mdEntryPx.ok THEN Fail ELSE
    LET mdEntrySizeOptional == ReadBytes(mdEntryPx.rest, 8) IN IF ~mdEntrySizeOptional.ok THEN Fail ELSE
    Ok([ mdEntryPx           |-> mdEntryPx.value,
         mdEntrySizeOptional |-> mdEntrySizeOptional.value ], mdEntrySizeOptional.rest)

ZeroBookTickerMdEntriesBidsGroup ==
    [ mdEntryPx           |-> [i \in 1 .. 8 |-> 0],
      mdEntrySizeOptional |-> [i \in 1 .. 8 |-> 0] ]

(* Book Ticker Md Entries Bids Group at zero, then each field in turn at the values it is checked at *)
CheckedBookTickerMdEntriesBidsGroup ==
    { ZeroBookTickerMdEntriesBidsGroup }
        \cup { [ZeroBookTickerMdEntriesBidsGroup EXCEPT !.mdEntryPx = one] : one \in Sample(8) }
        \cup { [ZeroBookTickerMdEntriesBidsGroup EXCEPT !.mdEntrySizeOptional = one] : one \in Sample(8) }

(* A run of Book Ticker Md Entries Bids Group, written one after another *)
RECURSIVE EncodeBookTickerMdEntriesBidsGroupList(_)
EncodeBookTickerMdEntriesBidsGroupList(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeBookTickerMdEntriesBidsGroup(Head(messages)) \o EncodeBookTickerMdEntriesBidsGroupList(Tail(messages))

(* As many Book Ticker Md Entries Bids Group as the field that counts them says *)
RECURSIVE ReadBookTickerMdEntriesBidsGroupList(_, _)
ReadBookTickerMdEntriesBidsGroupList(bytes, count) ==
    IF count = 0
    THEN Ok(<< >>, bytes)
    ELSE LET one == DecodeBookTickerMdEntriesBidsGroup(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadBookTickerMdEntriesBidsGroupList(one.rest, count - 1)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Book Ticker Md Entries Bids Group of each kind, for the lists that carry them *)
OneBookTickerMdEntriesBidsGroup == { ZeroBookTickerMdEntriesBidsGroup }

(***************************************************************************)
(* Book Ticker Md Entries Bids Groups                                      *)
(***************************************************************************)

BookTickerMdEntriesBidsGroups ==
    [ blockLengthUint8             : Sample(1),
      bookTickerMdEntriesBidsGroup : SampleLists(OneBookTickerMdEntriesBidsGroup) ]

EncodeBookTickerMdEntriesBidsGroups(message) ==
    message.blockLengthUint8
        \o EncodeUIntBE(Len(message.bookTickerMdEntriesBidsGroup), 1)
        \o EncodeBookTickerMdEntriesBidsGroupList(message.bookTickerMdEntriesBidsGroup)

DecodeBookTickerMdEntriesBidsGroups(bytes) ==
    LET blockLengthUint8 == ReadBytes(bytes, 1) IN IF ~blockLengthUint8.ok THEN Fail ELSE
    LET numInGroupUint8 == ReadUIntBE(blockLengthUint8.rest, 1) IN IF ~numInGroupUint8.ok THEN Fail ELSE
    LET bookTickerMdEntriesBidsGroup == ReadBookTickerMdEntriesBidsGroupList(numInGroupUint8.rest, numInGroupUint8.value) IN IF ~bookTickerMdEntriesBidsGroup.ok THEN Fail ELSE
    Ok([ blockLengthUint8             |-> blockLengthUint8.value,
         bookTickerMdEntriesBidsGroup |-> bookTickerMdEntriesBidsGroup.value ], bookTickerMdEntriesBidsGroup.rest)

ZeroBookTickerMdEntriesBidsGroups ==
    [ blockLengthUint8             |-> [i \in 1 .. 1 |-> 0],
      bookTickerMdEntriesBidsGroup |-> << >> ]

(* Book Ticker Md Entries Bids Groups at zero, then each field in turn at the values it is checked at *)
CheckedBookTickerMdEntriesBidsGroups ==
    { ZeroBookTickerMdEntriesBidsGroups }
        \cup { [ZeroBookTickerMdEntriesBidsGroups EXCEPT !.blockLengthUint8 = one] : one \in Sample(1) }
        \cup { [ZeroBookTickerMdEntriesBidsGroups EXCEPT !.bookTickerMdEntriesBidsGroup = one] : one \in SampleLists(OneBookTickerMdEntriesBidsGroup) }

(***************************************************************************)
(* Book Ticker Md Entries Asks Group: 16 bytes                             *)
(***************************************************************************)

BookTickerMdEntriesAsksGroup ==
    [ mdEntryPx           : Sample(8),
      mdEntrySizeOptional : Sample(8) ]

EncodeBookTickerMdEntriesAsksGroup(message) ==
    message.mdEntryPx
        \o message.mdEntrySizeOptional

DecodeBookTickerMdEntriesAsksGroup(bytes) ==
    LET mdEntryPx == ReadBytes(bytes, 8) IN IF ~mdEntryPx.ok THEN Fail ELSE
    LET mdEntrySizeOptional == ReadBytes(mdEntryPx.rest, 8) IN IF ~mdEntrySizeOptional.ok THEN Fail ELSE
    Ok([ mdEntryPx           |-> mdEntryPx.value,
         mdEntrySizeOptional |-> mdEntrySizeOptional.value ], mdEntrySizeOptional.rest)

ZeroBookTickerMdEntriesAsksGroup ==
    [ mdEntryPx           |-> [i \in 1 .. 8 |-> 0],
      mdEntrySizeOptional |-> [i \in 1 .. 8 |-> 0] ]

(* Book Ticker Md Entries Asks Group at zero, then each field in turn at the values it is checked at *)
CheckedBookTickerMdEntriesAsksGroup ==
    { ZeroBookTickerMdEntriesAsksGroup }
        \cup { [ZeroBookTickerMdEntriesAsksGroup EXCEPT !.mdEntryPx = one] : one \in Sample(8) }
        \cup { [ZeroBookTickerMdEntriesAsksGroup EXCEPT !.mdEntrySizeOptional = one] : one \in Sample(8) }

(* A run of Book Ticker Md Entries Asks Group, written one after another *)
RECURSIVE EncodeBookTickerMdEntriesAsksGroupList(_)
EncodeBookTickerMdEntriesAsksGroupList(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeBookTickerMdEntriesAsksGroup(Head(messages)) \o EncodeBookTickerMdEntriesAsksGroupList(Tail(messages))

(* As many Book Ticker Md Entries Asks Group as the field that counts them says *)
RECURSIVE ReadBookTickerMdEntriesAsksGroupList(_, _)
ReadBookTickerMdEntriesAsksGroupList(bytes, count) ==
    IF count = 0
    THEN Ok(<< >>, bytes)
    ELSE LET one == DecodeBookTickerMdEntriesAsksGroup(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadBookTickerMdEntriesAsksGroupList(one.rest, count - 1)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Book Ticker Md Entries Asks Group of each kind, for the lists that carry them *)
OneBookTickerMdEntriesAsksGroup == { ZeroBookTickerMdEntriesAsksGroup }

(***************************************************************************)
(* Book Ticker Md Entries Asks Groups                                      *)
(***************************************************************************)

BookTickerMdEntriesAsksGroups ==
    [ blockLengthUint8             : Sample(1),
      bookTickerMdEntriesAsksGroup : SampleLists(OneBookTickerMdEntriesAsksGroup) ]

EncodeBookTickerMdEntriesAsksGroups(message) ==
    message.blockLengthUint8
        \o EncodeUIntBE(Len(message.bookTickerMdEntriesAsksGroup), 1)
        \o EncodeBookTickerMdEntriesAsksGroupList(message.bookTickerMdEntriesAsksGroup)

DecodeBookTickerMdEntriesAsksGroups(bytes) ==
    LET blockLengthUint8 == ReadBytes(bytes, 1) IN IF ~blockLengthUint8.ok THEN Fail ELSE
    LET numInGroupUint8 == ReadUIntBE(blockLengthUint8.rest, 1) IN IF ~numInGroupUint8.ok THEN Fail ELSE
    LET bookTickerMdEntriesAsksGroup == ReadBookTickerMdEntriesAsksGroupList(numInGroupUint8.rest, numInGroupUint8.value) IN IF ~bookTickerMdEntriesAsksGroup.ok THEN Fail ELSE
    Ok([ blockLengthUint8             |-> blockLengthUint8.value,
         bookTickerMdEntriesAsksGroup |-> bookTickerMdEntriesAsksGroup.value ], bookTickerMdEntriesAsksGroup.rest)

ZeroBookTickerMdEntriesAsksGroups ==
    [ blockLengthUint8             |-> [i \in 1 .. 1 |-> 0],
      bookTickerMdEntriesAsksGroup |-> << >> ]

(* Book Ticker Md Entries Asks Groups at zero, then each field in turn at the values it is checked at *)
CheckedBookTickerMdEntriesAsksGroups ==
    { ZeroBookTickerMdEntriesAsksGroups }
        \cup { [ZeroBookTickerMdEntriesAsksGroups EXCEPT !.blockLengthUint8 = one] : one \in Sample(1) }
        \cup { [ZeroBookTickerMdEntriesAsksGroups EXCEPT !.bookTickerMdEntriesAsksGroup = one] : one \in SampleLists(OneBookTickerMdEntriesAsksGroup) }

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
    [ lastBookUpdateId              : Sample(8),
      priceExponent                 : Sample(1),
      qtyExponent                   : Sample(1),
      bookTickerMdEntriesBidsGroups : BookTickerMdEntriesBidsGroups,
      bookTickerMdEntriesAsksGroups : BookTickerMdEntriesAsksGroups,
      symbol                        : Symbol18 ]

EncodeMarketDataIncrementalBookTickerMessage(message) ==
    message.lastBookUpdateId
        \o message.priceExponent
        \o message.qtyExponent
        \o EncodeBookTickerMdEntriesBidsGroups(message.bookTickerMdEntriesBidsGroups)
        \o EncodeBookTickerMdEntriesAsksGroups(message.bookTickerMdEntriesAsksGroups)
        \o EncodeSymbol18(message.symbol)

DecodeMarketDataIncrementalBookTickerMessage(bytes) ==
    LET lastBookUpdateId == ReadBytes(bytes, 8) IN IF ~lastBookUpdateId.ok THEN Fail ELSE
    LET priceExponent == ReadBytes(lastBookUpdateId.rest, 1) IN IF ~priceExponent.ok THEN Fail ELSE
    LET qtyExponent == ReadBytes(priceExponent.rest, 1) IN IF ~qtyExponent.ok THEN Fail ELSE
    LET bookTickerMdEntriesBidsGroups == DecodeBookTickerMdEntriesBidsGroups(qtyExponent.rest) IN IF ~bookTickerMdEntriesBidsGroups.ok THEN Fail ELSE
    LET bookTickerMdEntriesAsksGroups == DecodeBookTickerMdEntriesAsksGroups(bookTickerMdEntriesBidsGroups.rest) IN IF ~bookTickerMdEntriesAsksGroups.ok THEN Fail ELSE
    LET symbol == DecodeSymbol18(bookTickerMdEntriesAsksGroups.rest) IN IF ~symbol.ok THEN Fail ELSE
    Ok([ lastBookUpdateId              |-> lastBookUpdateId.value,
         priceExponent                 |-> priceExponent.value,
         qtyExponent                   |-> qtyExponent.value,
         bookTickerMdEntriesBidsGroups |-> bookTickerMdEntriesBidsGroups.value,
         bookTickerMdEntriesAsksGroups |-> bookTickerMdEntriesAsksGroups.value,
         symbol                        |-> symbol.value ], symbol.rest)

ZeroMarketDataIncrementalBookTickerMessage ==
    [ lastBookUpdateId              |-> [i \in 1 .. 8 |-> 0],
      priceExponent                 |-> [i \in 1 .. 1 |-> 0],
      qtyExponent                   |-> [i \in 1 .. 1 |-> 0],
      bookTickerMdEntriesBidsGroups |-> ZeroBookTickerMdEntriesBidsGroups,
      bookTickerMdEntriesAsksGroups |-> ZeroBookTickerMdEntriesAsksGroups,
      symbol                        |-> ZeroSymbol18 ]

(* Market Data Incremental Book Ticker Message at zero, then each field in turn at the values it is checked at *)
CheckedMarketDataIncrementalBookTickerMessage ==
    { ZeroMarketDataIncrementalBookTickerMessage }
        \cup { [ZeroMarketDataIncrementalBookTickerMessage EXCEPT !.lastBookUpdateId = one] : one \in Sample(8) }
        \cup { [ZeroMarketDataIncrementalBookTickerMessage EXCEPT !.priceExponent = one] : one \in Sample(1) }
        \cup { [ZeroMarketDataIncrementalBookTickerMessage EXCEPT !.qtyExponent = one] : one \in Sample(1) }
        \cup { [ZeroMarketDataIncrementalBookTickerMessage EXCEPT !.bookTickerMdEntriesBidsGroups = one] : one \in CheckedBookTickerMdEntriesBidsGroups }
        \cup { [ZeroMarketDataIncrementalBookTickerMessage EXCEPT !.bookTickerMdEntriesAsksGroups = one] : one \in CheckedBookTickerMdEntriesAsksGroups }
        \cup { [ZeroMarketDataIncrementalBookTickerMessage EXCEPT !.symbol = one] : one \in CheckedSymbol18 }

(***************************************************************************)
(* Depth Md Entries Bids Group: 16 bytes                                   *)
(***************************************************************************)

DepthMdEntriesBidsGroup ==
    [ mdEntryPx           : Sample(8),
      mdEntrySizeOptional : Sample(8) ]

EncodeDepthMdEntriesBidsGroup(message) ==
    message.mdEntryPx
        \o message.mdEntrySizeOptional

DecodeDepthMdEntriesBidsGroup(bytes) ==
    LET mdEntryPx == ReadBytes(bytes, 8) IN IF ~mdEntryPx.ok THEN Fail ELSE
    LET mdEntrySizeOptional == ReadBytes(mdEntryPx.rest, 8) IN IF ~mdEntrySizeOptional.ok THEN Fail ELSE
    Ok([ mdEntryPx           |-> mdEntryPx.value,
         mdEntrySizeOptional |-> mdEntrySizeOptional.value ], mdEntrySizeOptional.rest)

ZeroDepthMdEntriesBidsGroup ==
    [ mdEntryPx           |-> [i \in 1 .. 8 |-> 0],
      mdEntrySizeOptional |-> [i \in 1 .. 8 |-> 0] ]

(* Depth Md Entries Bids Group at zero, then each field in turn at the values it is checked at *)
CheckedDepthMdEntriesBidsGroup ==
    { ZeroDepthMdEntriesBidsGroup }
        \cup { [ZeroDepthMdEntriesBidsGroup EXCEPT !.mdEntryPx = one] : one \in Sample(8) }
        \cup { [ZeroDepthMdEntriesBidsGroup EXCEPT !.mdEntrySizeOptional = one] : one \in Sample(8) }

(* A run of Depth Md Entries Bids Group, written one after another *)
RECURSIVE EncodeDepthMdEntriesBidsGroupList(_)
EncodeDepthMdEntriesBidsGroupList(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeDepthMdEntriesBidsGroup(Head(messages)) \o EncodeDepthMdEntriesBidsGroupList(Tail(messages))

(* As many Depth Md Entries Bids Group as the field that counts them says *)
RECURSIVE ReadDepthMdEntriesBidsGroupList(_, _)
ReadDepthMdEntriesBidsGroupList(bytes, count) ==
    IF count = 0
    THEN Ok(<< >>, bytes)
    ELSE LET one == DecodeDepthMdEntriesBidsGroup(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadDepthMdEntriesBidsGroupList(one.rest, count - 1)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Depth Md Entries Bids Group of each kind, for the lists that carry them *)
OneDepthMdEntriesBidsGroup == { ZeroDepthMdEntriesBidsGroup }

(***************************************************************************)
(* Depth Md Entries Bids Groups                                            *)
(***************************************************************************)

DepthMdEntriesBidsGroups ==
    [ blockLengthUint8        : Sample(1),
      depthMdEntriesBidsGroup : SampleLists(OneDepthMdEntriesBidsGroup) ]

EncodeDepthMdEntriesBidsGroups(message) ==
    message.blockLengthUint8
        \o EncodeUIntLE(Len(message.depthMdEntriesBidsGroup), 2)
        \o EncodeDepthMdEntriesBidsGroupList(message.depthMdEntriesBidsGroup)

DecodeDepthMdEntriesBidsGroups(bytes) ==
    LET blockLengthUint8 == ReadBytes(bytes, 1) IN IF ~blockLengthUint8.ok THEN Fail ELSE
    LET numInGroupUint16 == ReadUIntLE(blockLengthUint8.rest, 2) IN IF ~numInGroupUint16.ok THEN Fail ELSE
    LET depthMdEntriesBidsGroup == ReadDepthMdEntriesBidsGroupList(numInGroupUint16.rest, numInGroupUint16.value) IN IF ~depthMdEntriesBidsGroup.ok THEN Fail ELSE
    Ok([ blockLengthUint8        |-> blockLengthUint8.value,
         depthMdEntriesBidsGroup |-> depthMdEntriesBidsGroup.value ], depthMdEntriesBidsGroup.rest)

ZeroDepthMdEntriesBidsGroups ==
    [ blockLengthUint8        |-> [i \in 1 .. 1 |-> 0],
      depthMdEntriesBidsGroup |-> << >> ]

(* Depth Md Entries Bids Groups at zero, then each field in turn at the values it is checked at *)
CheckedDepthMdEntriesBidsGroups ==
    { ZeroDepthMdEntriesBidsGroups }
        \cup { [ZeroDepthMdEntriesBidsGroups EXCEPT !.blockLengthUint8 = one] : one \in Sample(1) }
        \cup { [ZeroDepthMdEntriesBidsGroups EXCEPT !.depthMdEntriesBidsGroup = one] : one \in SampleLists(OneDepthMdEntriesBidsGroup) }

(***************************************************************************)
(* Depth Md Entries Asks Group: 16 bytes                                   *)
(***************************************************************************)

DepthMdEntriesAsksGroup ==
    [ mdEntryPx           : Sample(8),
      mdEntrySizeOptional : Sample(8) ]

EncodeDepthMdEntriesAsksGroup(message) ==
    message.mdEntryPx
        \o message.mdEntrySizeOptional

DecodeDepthMdEntriesAsksGroup(bytes) ==
    LET mdEntryPx == ReadBytes(bytes, 8) IN IF ~mdEntryPx.ok THEN Fail ELSE
    LET mdEntrySizeOptional == ReadBytes(mdEntryPx.rest, 8) IN IF ~mdEntrySizeOptional.ok THEN Fail ELSE
    Ok([ mdEntryPx           |-> mdEntryPx.value,
         mdEntrySizeOptional |-> mdEntrySizeOptional.value ], mdEntrySizeOptional.rest)

ZeroDepthMdEntriesAsksGroup ==
    [ mdEntryPx           |-> [i \in 1 .. 8 |-> 0],
      mdEntrySizeOptional |-> [i \in 1 .. 8 |-> 0] ]

(* Depth Md Entries Asks Group at zero, then each field in turn at the values it is checked at *)
CheckedDepthMdEntriesAsksGroup ==
    { ZeroDepthMdEntriesAsksGroup }
        \cup { [ZeroDepthMdEntriesAsksGroup EXCEPT !.mdEntryPx = one] : one \in Sample(8) }
        \cup { [ZeroDepthMdEntriesAsksGroup EXCEPT !.mdEntrySizeOptional = one] : one \in Sample(8) }

(* A run of Depth Md Entries Asks Group, written one after another *)
RECURSIVE EncodeDepthMdEntriesAsksGroupList(_)
EncodeDepthMdEntriesAsksGroupList(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeDepthMdEntriesAsksGroup(Head(messages)) \o EncodeDepthMdEntriesAsksGroupList(Tail(messages))

(* As many Depth Md Entries Asks Group as the field that counts them says *)
RECURSIVE ReadDepthMdEntriesAsksGroupList(_, _)
ReadDepthMdEntriesAsksGroupList(bytes, count) ==
    IF count = 0
    THEN Ok(<< >>, bytes)
    ELSE LET one == DecodeDepthMdEntriesAsksGroup(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadDepthMdEntriesAsksGroupList(one.rest, count - 1)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Depth Md Entries Asks Group of each kind, for the lists that carry them *)
OneDepthMdEntriesAsksGroup == { ZeroDepthMdEntriesAsksGroup }

(***************************************************************************)
(* Depth Md Entries Asks Groups                                            *)
(***************************************************************************)

DepthMdEntriesAsksGroups ==
    [ blockLengthUint8        : Sample(1),
      depthMdEntriesAsksGroup : SampleLists(OneDepthMdEntriesAsksGroup) ]

EncodeDepthMdEntriesAsksGroups(message) ==
    message.blockLengthUint8
        \o EncodeUIntLE(Len(message.depthMdEntriesAsksGroup), 2)
        \o EncodeDepthMdEntriesAsksGroupList(message.depthMdEntriesAsksGroup)

DecodeDepthMdEntriesAsksGroups(bytes) ==
    LET blockLengthUint8 == ReadBytes(bytes, 1) IN IF ~blockLengthUint8.ok THEN Fail ELSE
    LET numInGroupUint16 == ReadUIntLE(blockLengthUint8.rest, 2) IN IF ~numInGroupUint16.ok THEN Fail ELSE
    LET depthMdEntriesAsksGroup == ReadDepthMdEntriesAsksGroupList(numInGroupUint16.rest, numInGroupUint16.value) IN IF ~depthMdEntriesAsksGroup.ok THEN Fail ELSE
    Ok([ blockLengthUint8        |-> blockLengthUint8.value,
         depthMdEntriesAsksGroup |-> depthMdEntriesAsksGroup.value ], depthMdEntriesAsksGroup.rest)

ZeroDepthMdEntriesAsksGroups ==
    [ blockLengthUint8        |-> [i \in 1 .. 1 |-> 0],
      depthMdEntriesAsksGroup |-> << >> ]

(* Depth Md Entries Asks Groups at zero, then each field in turn at the values it is checked at *)
CheckedDepthMdEntriesAsksGroups ==
    { ZeroDepthMdEntriesAsksGroups }
        \cup { [ZeroDepthMdEntriesAsksGroups EXCEPT !.blockLengthUint8 = one] : one \in Sample(1) }
        \cup { [ZeroDepthMdEntriesAsksGroups EXCEPT !.depthMdEntriesAsksGroup = one] : one \in SampleLists(OneDepthMdEntriesAsksGroup) }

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
    [ firstBookUpdateId        : Sample(8),
      lastBookUpdateId         : Sample(8),
      priceExponent            : Sample(1),
      qtyExponent              : Sample(1),
      depthMdEntriesBidsGroups : DepthMdEntriesBidsGroups,
      depthMdEntriesAsksGroups : DepthMdEntriesAsksGroups,
      symbol                   : Symbol19 ]

EncodeMarketDataIncrementalDepthMessage(message) ==
    message.firstBookUpdateId
        \o message.lastBookUpdateId
        \o message.priceExponent
        \o message.qtyExponent
        \o EncodeDepthMdEntriesBidsGroups(message.depthMdEntriesBidsGroups)
        \o EncodeDepthMdEntriesAsksGroups(message.depthMdEntriesAsksGroups)
        \o EncodeSymbol19(message.symbol)

DecodeMarketDataIncrementalDepthMessage(bytes) ==
    LET firstBookUpdateId == ReadBytes(bytes, 8) IN IF ~firstBookUpdateId.ok THEN Fail ELSE
    LET lastBookUpdateId == ReadBytes(firstBookUpdateId.rest, 8) IN IF ~lastBookUpdateId.ok THEN Fail ELSE
    LET priceExponent == ReadBytes(lastBookUpdateId.rest, 1) IN IF ~priceExponent.ok THEN Fail ELSE
    LET qtyExponent == ReadBytes(priceExponent.rest, 1) IN IF ~qtyExponent.ok THEN Fail ELSE
    LET depthMdEntriesBidsGroups == DecodeDepthMdEntriesBidsGroups(qtyExponent.rest) IN IF ~depthMdEntriesBidsGroups.ok THEN Fail ELSE
    LET depthMdEntriesAsksGroups == DecodeDepthMdEntriesAsksGroups(depthMdEntriesBidsGroups.rest) IN IF ~depthMdEntriesAsksGroups.ok THEN Fail ELSE
    LET symbol == DecodeSymbol19(depthMdEntriesAsksGroups.rest) IN IF ~symbol.ok THEN Fail ELSE
    Ok([ firstBookUpdateId        |-> firstBookUpdateId.value,
         lastBookUpdateId         |-> lastBookUpdateId.value,
         priceExponent            |-> priceExponent.value,
         qtyExponent              |-> qtyExponent.value,
         depthMdEntriesBidsGroups |-> depthMdEntriesBidsGroups.value,
         depthMdEntriesAsksGroups |-> depthMdEntriesAsksGroups.value,
         symbol                   |-> symbol.value ], symbol.rest)

ZeroMarketDataIncrementalDepthMessage ==
    [ firstBookUpdateId        |-> [i \in 1 .. 8 |-> 0],
      lastBookUpdateId         |-> [i \in 1 .. 8 |-> 0],
      priceExponent            |-> [i \in 1 .. 1 |-> 0],
      qtyExponent              |-> [i \in 1 .. 1 |-> 0],
      depthMdEntriesBidsGroups |-> ZeroDepthMdEntriesBidsGroups,
      depthMdEntriesAsksGroups |-> ZeroDepthMdEntriesAsksGroups,
      symbol                   |-> ZeroSymbol19 ]

(* Market Data Incremental Depth Message at zero, then each field in turn at the values it is checked at *)
CheckedMarketDataIncrementalDepthMessage ==
    { ZeroMarketDataIncrementalDepthMessage }
        \cup { [ZeroMarketDataIncrementalDepthMessage EXCEPT !.firstBookUpdateId = one] : one \in Sample(8) }
        \cup { [ZeroMarketDataIncrementalDepthMessage EXCEPT !.lastBookUpdateId = one] : one \in Sample(8) }
        \cup { [ZeroMarketDataIncrementalDepthMessage EXCEPT !.priceExponent = one] : one \in Sample(1) }
        \cup { [ZeroMarketDataIncrementalDepthMessage EXCEPT !.qtyExponent = one] : one \in Sample(1) }
        \cup { [ZeroMarketDataIncrementalDepthMessage EXCEPT !.depthMdEntriesBidsGroups = one] : one \in CheckedDepthMdEntriesBidsGroups }
        \cup { [ZeroMarketDataIncrementalDepthMessage EXCEPT !.depthMdEntriesAsksGroups = one] : one \in CheckedDepthMdEntriesAsksGroups }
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

(* Every Misc Fees Group decodes back to what was encoded, and leaves nothing over *)
RoundTripMiscFeesGroup ==
    \A message \in CheckedMiscFeesGroup :
        LET read == DecodeMiscFeesGroup(EncodeMiscFeesGroup(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Misc Fees Groups decodes back to what was encoded, and leaves nothing over *)
RoundTripMiscFeesGroups ==
    \A message \in CheckedMiscFeesGroups :
        LET read == DecodeMiscFeesGroups(EncodeMiscFeesGroups(message))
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

(* Every List Triggering Instructions Group decodes back to what was encoded, and leaves nothing over *)
RoundTripListTriggeringInstructionsGroup ==
    \A message \in CheckedListTriggeringInstructionsGroup :
        LET read == DecodeListTriggeringInstructionsGroup(EncodeListTriggeringInstructionsGroup(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every List Triggering Instructions Groups decodes back to what was encoded, and leaves nothing over *)
RoundTripListTriggeringInstructionsGroups ==
    \A message \in CheckedListTriggeringInstructionsGroups :
        LET read == DecodeListTriggeringInstructionsGroups(EncodeListTriggeringInstructionsGroups(message))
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

(* Every New Order List Orders Group decodes back to what was encoded, and leaves nothing over *)
RoundTripNewOrderListOrdersGroup ==
    \A message \in CheckedNewOrderListOrdersGroup :
        LET read == DecodeNewOrderListOrdersGroup(EncodeNewOrderListOrdersGroup(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every New Order List Orders Groups decodes back to what was encoded, and leaves nothing over *)
RoundTripNewOrderListOrdersGroups ==
    \A message \in CheckedNewOrderListOrdersGroups :
        LET read == DecodeNewOrderListOrdersGroups(EncodeNewOrderListOrdersGroups(message))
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

(* Every List Triggering Instructions Group decodes back to what was encoded, and leaves nothing over *)
RoundTripListTriggeringInstructionsGroup2 ==
    \A message \in CheckedListTriggeringInstructionsGroup2 :
        LET read == DecodeListTriggeringInstructionsGroup2(EncodeListTriggeringInstructionsGroup2(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every List Triggering Instructions Groups decodes back to what was encoded, and leaves nothing over *)
RoundTripListTriggeringInstructionsGroups2 ==
    \A message \in CheckedListTriggeringInstructionsGroups2 :
        LET read == DecodeListTriggeringInstructionsGroups2(EncodeListTriggeringInstructionsGroups2(message))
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

(* Every List Status Orders Group decodes back to what was encoded, and leaves nothing over *)
RoundTripListStatusOrdersGroup ==
    \A message \in CheckedListStatusOrdersGroup :
        LET read == DecodeListStatusOrdersGroup(EncodeListStatusOrdersGroup(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every List Status Orders Groups decodes back to what was encoded, and leaves nothing over *)
RoundTripListStatusOrdersGroups ==
    \A message \in CheckedListStatusOrdersGroups :
        LET read == DecodeListStatusOrdersGroups(EncodeListStatusOrdersGroups(message))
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

(* Every Limit Indicators Group decodes back to what was encoded, and leaves nothing over *)
RoundTripLimitIndicatorsGroup ==
    \A message \in CheckedLimitIndicatorsGroup :
        LET read == DecodeLimitIndicatorsGroup(EncodeLimitIndicatorsGroup(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Limit Indicators Groups decodes back to what was encoded, and leaves nothing over *)
RoundTripLimitIndicatorsGroups ==
    \A message \in CheckedLimitIndicatorsGroups :
        LET read == DecodeLimitIndicatorsGroups(EncodeLimitIndicatorsGroups(message))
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

(* Every Instrument List Related Sym Group decodes back to what was encoded, and leaves nothing over *)
RoundTripInstrumentListRelatedSymGroup ==
    \A message \in CheckedInstrumentListRelatedSymGroup :
        LET read == DecodeInstrumentListRelatedSymGroup(EncodeInstrumentListRelatedSymGroup(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Instrument List Related Sym Groups decodes back to what was encoded, and leaves nothing over *)
RoundTripInstrumentListRelatedSymGroups ==
    \A message \in CheckedInstrumentListRelatedSymGroups :
        LET read == DecodeInstrumentListRelatedSymGroups(EncodeInstrumentListRelatedSymGroups(message))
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

(* Every Market Data Request Related Sym Group decodes back to what was encoded, and leaves nothing over *)
RoundTripMarketDataRequestRelatedSymGroup ==
    \A message \in CheckedMarketDataRequestRelatedSymGroup :
        LET read == DecodeMarketDataRequestRelatedSymGroup(EncodeMarketDataRequestRelatedSymGroup(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Market Data Request Related Sym Groups decodes back to what was encoded, and leaves nothing over *)
RoundTripMarketDataRequestRelatedSymGroups ==
    \A message \in CheckedMarketDataRequestRelatedSymGroups :
        LET read == DecodeMarketDataRequestRelatedSymGroups(EncodeMarketDataRequestRelatedSymGroups(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Md Entry Types Group decodes back to what was encoded, and leaves nothing over *)
RoundTripMdEntryTypesGroup ==
    \A message \in CheckedMdEntryTypesGroup :
        LET read == DecodeMdEntryTypesGroup(EncodeMdEntryTypesGroup(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Md Entry Types Groups decodes back to what was encoded, and leaves nothing over *)
RoundTripMdEntryTypesGroups ==
    \A message \in CheckedMdEntryTypesGroups :
        LET read == DecodeMdEntryTypesGroups(EncodeMdEntryTypesGroups(message))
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

(* Every Snapshot Md Entries Bids Group decodes back to what was encoded, and leaves nothing over *)
RoundTripSnapshotMdEntriesBidsGroup ==
    \A message \in CheckedSnapshotMdEntriesBidsGroup :
        LET read == DecodeSnapshotMdEntriesBidsGroup(EncodeSnapshotMdEntriesBidsGroup(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Snapshot Md Entries Bids Groups decodes back to what was encoded, and leaves nothing over *)
RoundTripSnapshotMdEntriesBidsGroups ==
    \A message \in CheckedSnapshotMdEntriesBidsGroups :
        LET read == DecodeSnapshotMdEntriesBidsGroups(EncodeSnapshotMdEntriesBidsGroups(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Snapshot Md Entries Asks Group decodes back to what was encoded, and leaves nothing over *)
RoundTripSnapshotMdEntriesAsksGroup ==
    \A message \in CheckedSnapshotMdEntriesAsksGroup :
        LET read == DecodeSnapshotMdEntriesAsksGroup(EncodeSnapshotMdEntriesAsksGroup(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Snapshot Md Entries Asks Groups decodes back to what was encoded, and leaves nothing over *)
RoundTripSnapshotMdEntriesAsksGroups ==
    \A message \in CheckedSnapshotMdEntriesAsksGroups :
        LET read == DecodeSnapshotMdEntriesAsksGroups(EncodeSnapshotMdEntriesAsksGroups(message))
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

(* Every Trade Md Entries Group decodes back to what was encoded, and leaves nothing over *)
RoundTripTradeMdEntriesGroup ==
    \A message \in CheckedTradeMdEntriesGroup :
        LET read == DecodeTradeMdEntriesGroup(EncodeTradeMdEntriesGroup(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Trade Md Entries Groups decodes back to what was encoded, and leaves nothing over *)
RoundTripTradeMdEntriesGroups ==
    \A message \in CheckedTradeMdEntriesGroups :
        LET read == DecodeTradeMdEntriesGroups(EncodeTradeMdEntriesGroups(message))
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

(* Every Book Ticker Md Entries Bids Group decodes back to what was encoded, and leaves nothing over *)
RoundTripBookTickerMdEntriesBidsGroup ==
    \A message \in CheckedBookTickerMdEntriesBidsGroup :
        LET read == DecodeBookTickerMdEntriesBidsGroup(EncodeBookTickerMdEntriesBidsGroup(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Book Ticker Md Entries Bids Groups decodes back to what was encoded, and leaves nothing over *)
RoundTripBookTickerMdEntriesBidsGroups ==
    \A message \in CheckedBookTickerMdEntriesBidsGroups :
        LET read == DecodeBookTickerMdEntriesBidsGroups(EncodeBookTickerMdEntriesBidsGroups(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Book Ticker Md Entries Asks Group decodes back to what was encoded, and leaves nothing over *)
RoundTripBookTickerMdEntriesAsksGroup ==
    \A message \in CheckedBookTickerMdEntriesAsksGroup :
        LET read == DecodeBookTickerMdEntriesAsksGroup(EncodeBookTickerMdEntriesAsksGroup(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Book Ticker Md Entries Asks Groups decodes back to what was encoded, and leaves nothing over *)
RoundTripBookTickerMdEntriesAsksGroups ==
    \A message \in CheckedBookTickerMdEntriesAsksGroups :
        LET read == DecodeBookTickerMdEntriesAsksGroups(EncodeBookTickerMdEntriesAsksGroups(message))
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

(* Every Depth Md Entries Bids Group decodes back to what was encoded, and leaves nothing over *)
RoundTripDepthMdEntriesBidsGroup ==
    \A message \in CheckedDepthMdEntriesBidsGroup :
        LET read == DecodeDepthMdEntriesBidsGroup(EncodeDepthMdEntriesBidsGroup(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Depth Md Entries Bids Groups decodes back to what was encoded, and leaves nothing over *)
RoundTripDepthMdEntriesBidsGroups ==
    \A message \in CheckedDepthMdEntriesBidsGroups :
        LET read == DecodeDepthMdEntriesBidsGroups(EncodeDepthMdEntriesBidsGroups(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Depth Md Entries Asks Group decodes back to what was encoded, and leaves nothing over *)
RoundTripDepthMdEntriesAsksGroup ==
    \A message \in CheckedDepthMdEntriesAsksGroup :
        LET read == DecodeDepthMdEntriesAsksGroup(EncodeDepthMdEntriesAsksGroup(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Depth Md Entries Asks Groups decodes back to what was encoded, and leaves nothing over *)
RoundTripDepthMdEntriesAsksGroups ==
    \A message \in CheckedDepthMdEntriesAsksGroups :
        LET read == DecodeDepthMdEntriesAsksGroups(EncodeDepthMdEntriesAsksGroups(message))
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

(* Test Req Id laid out: what each field holds, and the bytes the model sends it as *)
LaidTestReqId ==
    << [ value |-> [ testReqIdData |-> Placed(2, 3) ],
         sent  |-> <<3>> \o Placed(2, 3) ] >>

(* Test Req Id writes every byte where the model places it, and reads it from there *)
LayoutTestReqId ==
    \A at \in DOMAIN LaidTestReqId :
        LET laid == LaidTestReqId[at]
            read == DecodeTestReqId(laid.sent)
        IN  /\ EncodeTestReqId(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Heartbeat Message laid out: what each field holds, and the bytes the model sends it as *)
LaidHeartbeatMessage ==
    << [ value |-> [ testReqId |-> LaidTestReqId[1].value ],
         sent  |-> LaidTestReqId[1].sent ] >>

(* Heartbeat Message writes every byte where the model places it, and reads it from there *)
LayoutHeartbeatMessage ==
    \A at \in DOMAIN LaidHeartbeatMessage :
        LET laid == LaidHeartbeatMessage[at]
            read == DecodeHeartbeatMessage(laid.sent)
        IN  /\ EncodeHeartbeatMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Test Req Id laid out: what each field holds, and the bytes the model sends it as *)
LaidTestReqId2 ==
    << [ value |-> [ testReqIdData |-> Placed(2, 3) ],
         sent  |-> <<3>> \o Placed(2, 3) ] >>

(* Test Req Id writes every byte where the model places it, and reads it from there *)
LayoutTestReqId2 ==
    \A at \in DOMAIN LaidTestReqId2 :
        LET laid == LaidTestReqId2[at]
            read == DecodeTestReqId2(laid.sent)
        IN  /\ EncodeTestReqId2(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Test Request Message laid out: what each field holds, and the bytes the model sends it as *)
LaidTestRequestMessage ==
    << [ value |-> [ testReqId |-> LaidTestReqId2[1].value ],
         sent  |-> LaidTestReqId2[1].sent ] >>

(* Test Request Message writes every byte where the model places it, and reads it from there *)
LayoutTestRequestMessage ==
    \A at \in DOMAIN LaidTestRequestMessage :
        LET laid == LaidTestRequestMessage[at]
            read == DecodeTestRequestMessage(laid.sent)
        IN  /\ EncodeTestRequestMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Ref Msg Type laid out: what each field holds, and the bytes the model sends it as *)
LaidRefMsgType ==
    << [ value |-> [ refMsgTypeData |-> Placed(2, 3) ],
         sent  |-> <<3>> \o Placed(2, 3) ] >>

(* Ref Msg Type writes every byte where the model places it, and reads it from there *)
LayoutRefMsgType ==
    \A at \in DOMAIN LaidRefMsgType :
        LET laid == LaidRefMsgType[at]
            read == DecodeRefMsgType(laid.sent)
        IN  /\ EncodeRefMsgType(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Text laid out: what each field holds, and the bytes the model sends it as *)
LaidText ==
    << [ value |-> [ textData |-> Placed(3, 3) ],
         sent  |-> <<3, 0>> \o Placed(3, 3) ] >>

(* Text writes every byte where the model places it, and reads it from there *)
LayoutText ==
    \A at \in DOMAIN LaidText :
        LET laid == LaidText[at]
            read == DecodeText(laid.sent)
        IN  /\ EncodeText(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Reject Message laid out: what each field holds, and the bytes the model sends it as *)
LaidRejectMessage ==
    << [ value |-> [ refSeqNum           |-> Placed(1, 4),
                     refTagId            |-> Placed(5, 4),
                     sessionRejectReason |-> Placed(9, 1),
                     errorCodeOptional   |-> Placed(10, 4),
                     refMsgType          |-> LaidRefMsgType[1].value,
                     text                |-> LaidText[1].value ],
         sent  |-> Placed(1, 13) \o LaidRefMsgType[1].sent \o LaidText[1].sent ] >>

(* Reject Message writes every byte where the model places it, and reads it from there *)
LayoutRejectMessage ==
    \A at \in DOMAIN LaidRejectMessage :
        LET laid == LaidRejectMessage[at]
            read == DecodeRejectMessage(laid.sent)
        IN  /\ EncodeRejectMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Text laid out: what each field holds, and the bytes the model sends it as *)
LaidText2 ==
    << [ value |-> [ textData |-> Placed(3, 3) ],
         sent  |-> <<3, 0>> \o Placed(3, 3) ] >>

(* Text writes every byte where the model places it, and reads it from there *)
LayoutText2 ==
    \A at \in DOMAIN LaidText2 :
        LET laid == LaidText2[at]
            read == DecodeText2(laid.sent)
        IN  /\ EncodeText2(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Logout Message laid out: what each field holds, and the bytes the model sends it as *)
LaidLogoutMessage ==
    << [ value |-> [ text |-> LaidText2[1].value ],
         sent  |-> LaidText2[1].sent ] >>

(* Logout Message writes every byte where the model places it, and reads it from there *)
LayoutLogoutMessage ==
    \A at \in DOMAIN LaidLogoutMessage :
        LET laid == LaidLogoutMessage[at]
            read == DecodeLogoutMessage(laid.sent)
        IN  /\ EncodeLogoutMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Cl Ord Id laid out: what each field holds, and the bytes the model sends it as *)
LaidClOrdId ==
    << [ value |-> [ clOrdIdData |-> Placed(2, 3) ],
         sent  |-> <<3>> \o Placed(2, 3) ] >>

(* Cl Ord Id writes every byte where the model places it, and reads it from there *)
LayoutClOrdId ==
    \A at \in DOMAIN LaidClOrdId :
        LET laid == LaidClOrdId[at]
            read == DecodeClOrdId(laid.sent)
        IN  /\ EncodeClOrdId(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Symbol laid out: what each field holds, and the bytes the model sends it as *)
LaidSymbol ==
    << [ value |-> [ symbolData |-> Placed(2, 3) ],
         sent  |-> <<3>> \o Placed(2, 3) ] >>

(* Symbol writes every byte where the model places it, and reads it from there *)
LayoutSymbol ==
    \A at \in DOMAIN LaidSymbol :
        LET laid == LaidSymbol[at]
            read == DecodeSymbol(laid.sent)
        IN  /\ EncodeSymbol(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Error Text laid out: what each field holds, and the bytes the model sends it as *)
LaidErrorText ==
    << [ value |-> [ errorTextData |-> Placed(3, 3) ],
         sent  |-> <<3, 0>> \o Placed(3, 3) ] >>

(* Error Text writes every byte where the model places it, and reads it from there *)
LayoutErrorText ==
    \A at \in DOMAIN LaidErrorText :
        LET laid == LaidErrorText[at]
            read == DecodeErrorText(laid.sent)
        IN  /\ EncodeErrorText(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Execution Report Ack Message laid out: what each field holds, and the bytes the model sends it as *)
LaidExecutionReportAckMessage ==
    << [ value |-> [ orderId              |-> Placed(1, 8),
                     listId               |-> Placed(9, 8),
                     transactTimeOptional |-> Placed(17, 8),
                     execType             |-> Placed(25, 1),
                     ordStatus            |-> Placed(26, 1),
                     ordRejReason         |-> Placed(27, 1),
                     errorCodeOptional    |-> Placed(28, 4),
                     clOrdId              |-> LaidClOrdId[1].value,
                     symbol               |-> LaidSymbol[1].value,
                     errorText            |-> LaidErrorText[1].value ],
         sent  |-> Placed(1, 31) \o LaidClOrdId[1].sent \o LaidSymbol[1].sent \o LaidErrorText[1].sent ] >>

(* Execution Report Ack Message writes every byte where the model places it, and reads it from there *)
LayoutExecutionReportAckMessage ==
    \A at \in DOMAIN LaidExecutionReportAckMessage :
        LET laid == LaidExecutionReportAckMessage[at]
            read == DecodeExecutionReportAckMessage(laid.sent)
        IN  /\ EncodeExecutionReportAckMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Misc Fee Curr laid out: what each field holds, and the bytes the model sends it as *)
LaidMiscFeeCurr ==
    << [ value |-> [ miscFeeCurrData |-> Placed(2, 3) ],
         sent  |-> <<3>> \o Placed(2, 3) ] >>

(* Misc Fee Curr writes every byte where the model places it, and reads it from there *)
LayoutMiscFeeCurr ==
    \A at \in DOMAIN LaidMiscFeeCurr :
        LET laid == LaidMiscFeeCurr[at]
            read == DecodeMiscFeeCurr(laid.sent)
        IN  /\ EncodeMiscFeeCurr(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Misc Fees Group laid out: what each field holds, and the bytes the model sends it as *)
LaidMiscFeesGroup ==
    << [ value |-> [ exponent    |-> Placed(1, 1),
                     miscFeeAmt  |-> Placed(2, 8),
                     miscFeeType |-> Placed(10, 1),
                     miscFeeCurr |-> LaidMiscFeeCurr[1].value ],
         sent  |-> Placed(1, 10) \o LaidMiscFeeCurr[1].sent ] >>

(* Misc Fees Group writes every byte where the model places it, and reads it from there *)
LayoutMiscFeesGroup ==
    \A at \in DOMAIN LaidMiscFeesGroup :
        LET laid == LaidMiscFeesGroup[at]
            read == DecodeMiscFeesGroup(laid.sent)
        IN  /\ EncodeMiscFeesGroup(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Misc Fees Groups laid out: what each field holds, and the bytes the model sends it as *)
LaidMiscFeesGroups ==
    << [ value |-> [ blockLengthUint8 |-> Placed(1, 1),
                     miscFeesGroup    |-> <<LaidMiscFeesGroup[1].value, LaidMiscFeesGroup[1].value>> ],
         sent  |-> Placed(1, 1) \o <<2, 0>> \o LaidMiscFeesGroup[1].sent \o LaidMiscFeesGroup[1].sent ] >>

(* Misc Fees Groups writes every byte where the model places it, and reads it from there *)
LayoutMiscFeesGroups ==
    \A at \in DOMAIN LaidMiscFeesGroups :
        LET laid == LaidMiscFeesGroups[at]
            read == DecodeMiscFeesGroups(laid.sent)
        IN  /\ EncodeMiscFeesGroups(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Cl Ord Id laid out: what each field holds, and the bytes the model sends it as *)
LaidClOrdId2 ==
    << [ value |-> [ clOrdIdData |-> Placed(2, 3) ],
         sent  |-> <<3>> \o Placed(2, 3) ] >>

(* Cl Ord Id writes every byte where the model places it, and reads it from there *)
LayoutClOrdId2 ==
    \A at \in DOMAIN LaidClOrdId2 :
        LET laid == LaidClOrdId2[at]
            read == DecodeClOrdId2(laid.sent)
        IN  /\ EncodeClOrdId2(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Orig Cl Ord Id laid out: what each field holds, and the bytes the model sends it as *)
LaidOrigClOrdId ==
    << [ value |-> [ origClOrdIdData |-> Placed(2, 3) ],
         sent  |-> <<3>> \o Placed(2, 3) ] >>

(* Orig Cl Ord Id writes every byte where the model places it, and reads it from there *)
LayoutOrigClOrdId ==
    \A at \in DOMAIN LaidOrigClOrdId :
        LET laid == LaidOrigClOrdId[at]
            read == DecodeOrigClOrdId(laid.sent)
        IN  /\ EncodeOrigClOrdId(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Symbol laid out: what each field holds, and the bytes the model sends it as *)
LaidSymbol2 ==
    << [ value |-> [ symbolData |-> Placed(2, 3) ],
         sent  |-> <<3>> \o Placed(2, 3) ] >>

(* Symbol writes every byte where the model places it, and reads it from there *)
LayoutSymbol2 ==
    \A at \in DOMAIN LaidSymbol2 :
        LET laid == LaidSymbol2[at]
            read == DecodeSymbol2(laid.sent)
        IN  /\ EncodeSymbol2(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Secondary Symbol laid out: what each field holds, and the bytes the model sends it as *)
LaidSecondarySymbol ==
    << [ value |-> [ secondarySymbolData |-> Placed(2, 3) ],
         sent  |-> <<3>> \o Placed(2, 3) ] >>

(* Secondary Symbol writes every byte where the model places it, and reads it from there *)
LayoutSecondarySymbol ==
    \A at \in DOMAIN LaidSecondarySymbol :
        LET laid == LaidSecondarySymbol[at]
            read == DecodeSecondarySymbol(laid.sent)
        IN  /\ EncodeSecondarySymbol(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Counter Symbol laid out: what each field holds, and the bytes the model sends it as *)
LaidCounterSymbol ==
    << [ value |-> [ counterSymbolData |-> Placed(2, 3) ],
         sent  |-> <<3>> \o Placed(2, 3) ] >>

(* Counter Symbol writes every byte where the model places it, and reads it from there *)
LayoutCounterSymbol ==
    \A at \in DOMAIN LaidCounterSymbol :
        LET laid == LaidCounterSymbol[at]
            read == DecodeCounterSymbol(laid.sent)
        IN  /\ EncodeCounterSymbol(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Error Text laid out: what each field holds, and the bytes the model sends it as *)
LaidErrorText2 ==
    << [ value |-> [ errorTextData |-> Placed(3, 3) ],
         sent  |-> <<3, 0>> \o Placed(3, 3) ] >>

(* Error Text writes every byte where the model places it, and reads it from there *)
LayoutErrorText2 ==
    \A at \in DOMAIN LaidErrorText2 :
        LET laid == LaidErrorText2[at]
            read == DecodeErrorText2(laid.sent)
        IN  /\ EncodeErrorText2(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Execution Report Message laid out: what each field holds, and the bytes the model sends it as *)
LaidExecutionReportMessage ==
    LET first ==
            [ priceExponent                    |-> Placed(1, 1),
              qtyExponent                      |-> Placed(2, 1),
              execId                           |-> Placed(3, 8),
              orderId                          |-> Placed(11, 8),
              orderQtyOptional                 |-> Placed(19, 8),
              ordType                          |-> Placed(27, 1),
              side                             |-> Placed(28, 1),
              execInst                         |-> Placed(29, 1),
              price                            |-> Placed(30, 8),
              triggerType                      |-> Placed(38, 1),
              triggerAction                    |-> Placed(39, 1),
              triggerPrice                     |-> Placed(40, 8),
              triggerPriceType                 |-> Placed(48, 1),
              triggerPriceDirection            |-> Placed(49, 1),
              triggerTrailingDeltaBips         |-> Placed(50, 8),
              pegOffsetValue                   |-> Placed(58, 1),
              pegPriceType                     |-> Placed(59, 1),
              pegMoveType                      |-> Placed(60, 1),
              pegOffsetType                    |-> Placed(61, 1),
              peggedPrice                      |-> Placed(62, 8),
              timeInForce                      |-> Placed(70, 1),
              transactTimeOptional             |-> Placed(71, 8),
              orderCreationTime                |-> Placed(79, 8),
              maxFloor                         |-> Placed(87, 8),
              listId                           |-> Placed(95, 8),
              cashOrderQty                     |-> Placed(103, 8),
              targetStrategy                   |-> Placed(111, 4),
              strategyId                       |-> Placed(115, 8),
              orderCapacity                    |-> Placed(123, 1),
              selfTradePreventionMode          |-> Placed(124, 1),
              execType                         |-> Placed(125, 1),
              cumQty                           |-> Placed(126, 8),
              leavesQty                        |-> Placed(134, 8),
              cumQuoteQty                      |-> Placed(142, 8),
              aggressorIndicator               |-> Placed(150, 1),
              tradeIdOptional                  |-> Placed(151, 8),
              lastPx                           |-> Placed(159, 8),
              lastQty                          |-> Placed(167, 8),
              ordStatus                        |-> Placed(175, 1),
              secondaryOrderId                 |-> Placed(176, 8),
              secondaryExternalAccountId       |-> Placed(184, 8),
              allocId                          |-> Placed(192, 8),
              matchType                        |-> Placed(200, 1),
              workingFloor                     |-> Placed(201, 1),
              workingIndicator                 |-> Placed(202, 1),
              workingTime                      |-> Placed(203, 8),
              trailingTime                     |-> Placed(211, 8),
              preventedMatchId                 |-> Placed(219, 8),
              preventedExecutionPrice          |-> Placed(227, 8),
              preventedExecutionQty            |-> Placed(235, 8),
              tradeGroupId                     |-> Placed(243, 8),
              counterOrderId                   |-> Placed(251, 8),
              preventedQty                     |-> Placed(259, 8),
              lastPreventedQty                 |-> Placed(267, 8),
              sor                              |-> Placed(275, 1),
              ordRejReason                     |-> Placed(276, 1),
              errorCodeOptional                |-> Placed(277, 4),
              expiryReason                     |-> Placed(281, 1),
              quoteNotionalLimit               |-> Placed(282, 8),
              effectiveSelfTradePreventionMode |-> Placed(290, 1),
              miscFeesGroups                   |-> LaidMiscFeesGroups[1].value,
              clOrdId                          |-> LaidClOrdId2[1].value,
              origClOrdId                      |-> LaidOrigClOrdId[1].value,
              symbol                           |-> LaidSymbol2[1].value,
              secondarySymbol                  |-> LaidSecondarySymbol[1].value,
              counterSymbol                    |-> LaidCounterSymbol[1].value,
              errorText                        |-> LaidErrorText2[1].value ]
    IN
    << [ value |-> first,
         sent  |-> Placed(1, 290) \o LaidMiscFeesGroups[1].sent \o LaidClOrdId2[1].sent \o LaidOrigClOrdId[1].sent \o LaidSymbol2[1].sent \o LaidSecondarySymbol[1].sent \o LaidCounterSymbol[1].sent \o LaidErrorText2[1].sent ],
       [ value |-> [first EXCEPT !.priceExponent = Paged(1, 1), !.qtyExponent = Paged(2, 1), !.execId = Paged(3, 8), !.orderId = Paged(11, 8), !.orderQtyOptional = Paged(19, 8), !.ordType = Paged(27, 1), !.side = Paged(28, 1), !.execInst = Paged(29, 1), !.price = Paged(30, 8), !.triggerType = Paged(38, 1), !.triggerAction = Paged(39, 1), !.triggerPrice = Paged(40, 8), !.triggerPriceType = Paged(48, 1), !.triggerPriceDirection = Paged(49, 1), !.triggerTrailingDeltaBips = Paged(50, 8), !.pegOffsetValue = Paged(58, 1), !.pegPriceType = Paged(59, 1), !.pegMoveType = Paged(60, 1), !.pegOffsetType = Paged(61, 1), !.peggedPrice = Paged(62, 8), !.timeInForce = Paged(70, 1), !.transactTimeOptional = Paged(71, 8), !.orderCreationTime = Paged(79, 8), !.maxFloor = Paged(87, 8), !.listId = Paged(95, 8), !.cashOrderQty = Paged(103, 8), !.targetStrategy = Paged(111, 4), !.strategyId = Paged(115, 8), !.orderCapacity = Paged(123, 1), !.selfTradePreventionMode = Paged(124, 1), !.execType = Paged(125, 1), !.cumQty = Paged(126, 8), !.leavesQty = Paged(134, 8), !.cumQuoteQty = Paged(142, 8), !.aggressorIndicator = Paged(150, 1), !.tradeIdOptional = Paged(151, 8), !.lastPx = Paged(159, 8), !.lastQty = Paged(167, 8), !.ordStatus = Paged(175, 1), !.secondaryOrderId = Paged(176, 8), !.secondaryExternalAccountId = Paged(184, 8), !.allocId = Paged(192, 8), !.matchType = Paged(200, 1), !.workingFloor = Paged(201, 1), !.workingIndicator = Paged(202, 1), !.workingTime = Paged(203, 8), !.trailingTime = Paged(211, 8), !.preventedMatchId = Paged(219, 8), !.preventedExecutionPrice = Paged(227, 8), !.preventedExecutionQty = Paged(235, 8), !.tradeGroupId = Paged(243, 8), !.counterOrderId = Paged(251, 8), !.preventedQty = Paged(259, 8), !.lastPreventedQty = Paged(267, 8), !.sor = Paged(275, 1), !.ordRejReason = Paged(276, 1), !.errorCodeOptional = Paged(277, 4), !.expiryReason = Paged(281, 1), !.quoteNotionalLimit = Paged(282, 8), !.effectiveSelfTradePreventionMode = Paged(290, 1)],
         sent  |-> Paged(1, 290) \o LaidMiscFeesGroups[1].sent \o LaidClOrdId2[1].sent \o LaidOrigClOrdId[1].sent \o LaidSymbol2[1].sent \o LaidSecondarySymbol[1].sent \o LaidCounterSymbol[1].sent \o LaidErrorText2[1].sent ] >>

(* Execution Report Message writes every byte where the model places it, and reads it from there *)
LayoutExecutionReportMessage ==
    \A at \in DOMAIN LaidExecutionReportMessage :
        LET laid == LaidExecutionReportMessage[at]
            read == DecodeExecutionReportMessage(laid.sent)
        IN  /\ EncodeExecutionReportMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Cl Ord Id laid out: what each field holds, and the bytes the model sends it as *)
LaidClOrdId3 ==
    << [ value |-> [ clOrdIdData |-> Placed(2, 3) ],
         sent  |-> <<3>> \o Placed(2, 3) ] >>

(* Cl Ord Id writes every byte where the model places it, and reads it from there *)
LayoutClOrdId3 ==
    \A at \in DOMAIN LaidClOrdId3 :
        LET laid == LaidClOrdId3[at]
            read == DecodeClOrdId3(laid.sent)
        IN  /\ EncodeClOrdId3(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Orig Cl Ord Id laid out: what each field holds, and the bytes the model sends it as *)
LaidOrigClOrdId2 ==
    << [ value |-> [ origClOrdIdData |-> Placed(2, 3) ],
         sent  |-> <<3>> \o Placed(2, 3) ] >>

(* Orig Cl Ord Id writes every byte where the model places it, and reads it from there *)
LayoutOrigClOrdId2 ==
    \A at \in DOMAIN LaidOrigClOrdId2 :
        LET laid == LaidOrigClOrdId2[at]
            read == DecodeOrigClOrdId2(laid.sent)
        IN  /\ EncodeOrigClOrdId2(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Orig Cl List Id laid out: what each field holds, and the bytes the model sends it as *)
LaidOrigClListId ==
    << [ value |-> [ origClListIdData |-> Placed(2, 3) ],
         sent  |-> <<3>> \o Placed(2, 3) ] >>

(* Orig Cl List Id writes every byte where the model places it, and reads it from there *)
LayoutOrigClListId ==
    \A at \in DOMAIN LaidOrigClListId :
        LET laid == LaidOrigClListId[at]
            read == DecodeOrigClListId(laid.sent)
        IN  /\ EncodeOrigClListId(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Symbol laid out: what each field holds, and the bytes the model sends it as *)
LaidSymbol3 ==
    << [ value |-> [ symbolData |-> Placed(2, 3) ],
         sent  |-> <<3>> \o Placed(2, 3) ] >>

(* Symbol writes every byte where the model places it, and reads it from there *)
LayoutSymbol3 ==
    \A at \in DOMAIN LaidSymbol3 :
        LET laid == LaidSymbol3[at]
            read == DecodeSymbol3(laid.sent)
        IN  /\ EncodeSymbol3(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Error Text laid out: what each field holds, and the bytes the model sends it as *)
LaidErrorText3 ==
    << [ value |-> [ errorTextData |-> Placed(3, 3) ],
         sent  |-> <<3, 0>> \o Placed(3, 3) ] >>

(* Error Text writes every byte where the model places it, and reads it from there *)
LayoutErrorText3 ==
    \A at \in DOMAIN LaidErrorText3 :
        LET laid == LaidErrorText3[at]
            read == DecodeErrorText3(laid.sent)
        IN  /\ EncodeErrorText3(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Order Cancel Reject Message laid out: what each field holds, and the bytes the model sends it as *)
LaidOrderCancelRejectMessage ==
    << [ value |-> [ orderId            |-> Placed(1, 8),
                     listId             |-> Placed(9, 8),
                     cancelRestrictions |-> Placed(17, 1),
                     cxlRejResponseTo   |-> Placed(18, 1),
                     errorCode          |-> Placed(19, 4),
                     clOrdId            |-> LaidClOrdId3[1].value,
                     origClOrdId        |-> LaidOrigClOrdId2[1].value,
                     origClListId       |-> LaidOrigClListId[1].value,
                     symbol             |-> LaidSymbol3[1].value,
                     errorText          |-> LaidErrorText3[1].value ],
         sent  |-> Placed(1, 22) \o LaidClOrdId3[1].sent \o LaidOrigClOrdId2[1].sent \o LaidOrigClListId[1].sent \o LaidSymbol3[1].sent \o LaidErrorText3[1].sent ] >>

(* Order Cancel Reject Message writes every byte where the model places it, and reads it from there *)
LayoutOrderCancelRejectMessage ==
    \A at \in DOMAIN LaidOrderCancelRejectMessage :
        LET laid == LaidOrderCancelRejectMessage[at]
            read == DecodeOrderCancelRejectMessage(laid.sent)
        IN  /\ EncodeOrderCancelRejectMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Cancel Cl Ord Id laid out: what each field holds, and the bytes the model sends it as *)
LaidCancelClOrdId ==
    << [ value |-> [ cancelClOrdIdData |-> Placed(2, 3) ],
         sent  |-> <<3>> \o Placed(2, 3) ] >>

(* Cancel Cl Ord Id writes every byte where the model places it, and reads it from there *)
LayoutCancelClOrdId ==
    \A at \in DOMAIN LaidCancelClOrdId :
        LET laid == LaidCancelClOrdId[at]
            read == DecodeCancelClOrdId(laid.sent)
        IN  /\ EncodeCancelClOrdId(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Orig Cl Ord Id laid out: what each field holds, and the bytes the model sends it as *)
LaidOrigClOrdId3 ==
    << [ value |-> [ origClOrdIdData |-> Placed(2, 3) ],
         sent  |-> <<3>> \o Placed(2, 3) ] >>

(* Orig Cl Ord Id writes every byte where the model places it, and reads it from there *)
LayoutOrigClOrdId3 ==
    \A at \in DOMAIN LaidOrigClOrdId3 :
        LET laid == LaidOrigClOrdId3[at]
            read == DecodeOrigClOrdId3(laid.sent)
        IN  /\ EncodeOrigClOrdId3(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Cl Ord Id laid out: what each field holds, and the bytes the model sends it as *)
LaidClOrdId4 ==
    << [ value |-> [ clOrdIdData |-> Placed(2, 3) ],
         sent  |-> <<3>> \o Placed(2, 3) ] >>

(* Cl Ord Id writes every byte where the model places it, and reads it from there *)
LayoutClOrdId4 ==
    \A at \in DOMAIN LaidClOrdId4 :
        LET laid == LaidClOrdId4[at]
            read == DecodeClOrdId4(laid.sent)
        IN  /\ EncodeClOrdId4(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Symbol laid out: what each field holds, and the bytes the model sends it as *)
LaidSymbol4 ==
    << [ value |-> [ symbolData |-> Placed(2, 3) ],
         sent  |-> <<3>> \o Placed(2, 3) ] >>

(* Symbol writes every byte where the model places it, and reads it from there *)
LayoutSymbol4 ==
    \A at \in DOMAIN LaidSymbol4 :
        LET laid == LaidSymbol4[at]
            read == DecodeSymbol4(laid.sent)
        IN  /\ EncodeSymbol4(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Order Cancel Request And New Order Single Message laid out: what each field holds, and the bytes the model sends it as *)
LaidOrderCancelRequestAndNewOrderSingleMessage ==
    << [ value |-> [ orderCancelRequestAndNewOrderSingleMode |-> Placed(1, 1),
                     orderRateLimitExceededMode              |-> Placed(2, 1),
                     orderId                                 |-> Placed(3, 8),
                     cancelRestrictions                      |-> Placed(11, 1),
                     priceExponent                           |-> Placed(12, 1),
                     qtyExponent                             |-> Placed(13, 1),
                     orderQtyOptional                        |-> Placed(14, 8),
                     ordType                                 |-> Placed(22, 1),
                     execInst                                |-> Placed(23, 1),
                     price                                   |-> Placed(24, 8),
                     triggerType                             |-> Placed(32, 1),
                     triggerAction                           |-> Placed(33, 1),
                     triggerPrice                            |-> Placed(34, 8),
                     triggerPriceType                        |-> Placed(42, 1),
                     triggerPriceDirection                   |-> Placed(43, 1),
                     triggerTrailingDeltaBips                |-> Placed(44, 8),
                     pegOffsetValue                          |-> Placed(52, 1),
                     pegPriceType                            |-> Placed(53, 1),
                     pegMoveType                             |-> Placed(54, 1),
                     pegOffsetType                           |-> Placed(55, 1),
                     side                                    |-> Placed(56, 1),
                     timeInForce                             |-> Placed(57, 1),
                     maxFloor                                |-> Placed(58, 8),
                     cashOrderQty                            |-> Placed(66, 8),
                     targetStrategy                          |-> Placed(74, 4),
                     strategyId                              |-> Placed(78, 8),
                     selfTradePreventionMode                 |-> Placed(86, 1),
                     quoteNotionalLimit                      |-> Placed(87, 8),
                     cancelClOrdId                           |-> LaidCancelClOrdId[1].value,
                     origClOrdId                             |-> LaidOrigClOrdId3[1].value,
                     clOrdId                                 |-> LaidClOrdId4[1].value,
                     symbol                                  |-> LaidSymbol4[1].value ],
         sent  |-> Placed(1, 94) \o LaidCancelClOrdId[1].sent \o LaidOrigClOrdId3[1].sent \o LaidClOrdId4[1].sent \o LaidSymbol4[1].sent ] >>

(* Order Cancel Request And New Order Single Message writes every byte where the model places it, and reads it from there *)
LayoutOrderCancelRequestAndNewOrderSingleMessage ==
    \A at \in DOMAIN LaidOrderCancelRequestAndNewOrderSingleMessage :
        LET laid == LaidOrderCancelRequestAndNewOrderSingleMessage[at]
            read == DecodeOrderCancelRequestAndNewOrderSingleMessage(laid.sent)
        IN  /\ EncodeOrderCancelRequestAndNewOrderSingleMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Sender Comp Id laid out: what each field holds, and the bytes the model sends it as *)
LaidSenderCompId ==
    << [ value |-> [ senderCompIdData |-> Placed(2, 3) ],
         sent  |-> <<3>> \o Placed(2, 3) ] >>

(* Sender Comp Id writes every byte where the model places it, and reads it from there *)
LayoutSenderCompId ==
    \A at \in DOMAIN LaidSenderCompId :
        LET laid == LaidSenderCompId[at]
            read == DecodeSenderCompId(laid.sent)
        IN  /\ EncodeSenderCompId(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Target Comp Id laid out: what each field holds, and the bytes the model sends it as *)
LaidTargetCompId ==
    << [ value |-> [ targetCompIdData |-> Placed(2, 3) ],
         sent  |-> <<3>> \o Placed(2, 3) ] >>

(* Target Comp Id writes every byte where the model places it, and reads it from there *)
LayoutTargetCompId ==
    \A at \in DOMAIN LaidTargetCompId :
        LET laid == LaidTargetCompId[at]
            read == DecodeTargetCompId(laid.sent)
        IN  /\ EncodeTargetCompId(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Raw Data laid out: what each field holds, and the bytes the model sends it as *)
LaidRawData ==
    << [ value |-> [ rawDataData |-> Placed(3, 3) ],
         sent  |-> <<3, 0>> \o Placed(3, 3) ] >>

(* Raw Data writes every byte where the model places it, and reads it from there *)
LayoutRawData ==
    \A at \in DOMAIN LaidRawData :
        LET laid == LaidRawData[at]
            read == DecodeRawData(laid.sent)
        IN  /\ EncodeRawData(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Username laid out: what each field holds, and the bytes the model sends it as *)
LaidUsername ==
    << [ value |-> [ usernameData |-> Placed(3, 3) ],
         sent  |-> <<3, 0>> \o Placed(3, 3) ] >>

(* Username writes every byte where the model places it, and reads it from there *)
LayoutUsername ==
    \A at \in DOMAIN LaidUsername :
        LET laid == LaidUsername[at]
            read == DecodeUsername(laid.sent)
        IN  /\ EncodeUsername(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Logon Message laid out: what each field holds, and the bytes the model sends it as *)
LaidLogonMessage ==
    << [ value |-> [ encryptMethod       |-> Placed(1, 1),
                     heartBtInt          |-> Placed(2, 4),
                     resetSeqNumFlag     |-> Placed(6, 1),
                     messageHandling     |-> Placed(7, 1),
                     responseMode        |-> Placed(8, 1),
                     executionReportType |-> Placed(9, 1),
                     dropCopyFlag        |-> Placed(10, 1),
                     recvWindow          |-> Placed(11, 4),
                     senderCompId        |-> LaidSenderCompId[1].value,
                     targetCompId        |-> LaidTargetCompId[1].value,
                     rawData             |-> LaidRawData[1].value,
                     username            |-> LaidUsername[1].value ],
         sent  |-> Placed(1, 14) \o LaidSenderCompId[1].sent \o LaidTargetCompId[1].sent \o LaidRawData[1].sent \o LaidUsername[1].sent ] >>

(* Logon Message writes every byte where the model places it, and reads it from there *)
LayoutLogonMessage ==
    \A at \in DOMAIN LaidLogonMessage :
        LET laid == LaidLogonMessage[at]
            read == DecodeLogonMessage(laid.sent)
        IN  /\ EncodeLogonMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Uuid laid out: what each field holds, and the bytes the model sends it as *)
LaidUuid ==
    << [ value |-> [ uuidData |-> Placed(2, 3) ],
         sent  |-> <<3>> \o Placed(2, 3) ] >>

(* Uuid writes every byte where the model places it, and reads it from there *)
LayoutUuid ==
    \A at \in DOMAIN LaidUuid :
        LET laid == LaidUuid[at]
            read == DecodeUuid(laid.sent)
        IN  /\ EncodeUuid(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Logon Ack Message laid out: what each field holds, and the bytes the model sends it as *)
LaidLogonAckMessage ==
    << [ value |-> [ encryptMethod                |-> Placed(1, 1),
                     heartBtInt                   |-> Placed(2, 4),
                     sbeSchemaIdVersionDeprecated |-> Placed(6, 1),
                     uuid                         |-> LaidUuid[1].value ],
         sent  |-> Placed(1, 6) \o LaidUuid[1].sent ] >>

(* Logon Ack Message writes every byte where the model places it, and reads it from there *)
LayoutLogonAckMessage ==
    \A at \in DOMAIN LaidLogonAckMessage :
        LET laid == LaidLogonAckMessage[at]
            read == DecodeLogonAckMessage(laid.sent)
        IN  /\ EncodeLogonAckMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Cl Ord Id laid out: what each field holds, and the bytes the model sends it as *)
LaidClOrdId5 ==
    << [ value |-> [ clOrdIdData |-> Placed(2, 3) ],
         sent  |-> <<3>> \o Placed(2, 3) ] >>

(* Cl Ord Id writes every byte where the model places it, and reads it from there *)
LayoutClOrdId5 ==
    \A at \in DOMAIN LaidClOrdId5 :
        LET laid == LaidClOrdId5[at]
            read == DecodeClOrdId5(laid.sent)
        IN  /\ EncodeClOrdId5(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Symbol laid out: what each field holds, and the bytes the model sends it as *)
LaidSymbol5 ==
    << [ value |-> [ symbolData |-> Placed(2, 3) ],
         sent  |-> <<3>> \o Placed(2, 3) ] >>

(* Symbol writes every byte where the model places it, and reads it from there *)
LayoutSymbol5 ==
    \A at \in DOMAIN LaidSymbol5 :
        LET laid == LaidSymbol5[at]
            read == DecodeSymbol5(laid.sent)
        IN  /\ EncodeSymbol5(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* New Order Single Message laid out: what each field holds, and the bytes the model sends it as *)
LaidNewOrderSingleMessage ==
    << [ value |-> [ priceExponent            |-> Placed(1, 1),
                     qtyExponent              |-> Placed(2, 1),
                     orderQtyOptional         |-> Placed(3, 8),
                     ordType                  |-> Placed(11, 1),
                     execInst                 |-> Placed(12, 1),
                     price                    |-> Placed(13, 8),
                     triggerType              |-> Placed(21, 1),
                     triggerAction            |-> Placed(22, 1),
                     triggerPrice             |-> Placed(23, 8),
                     triggerPriceType         |-> Placed(31, 1),
                     triggerPriceDirection    |-> Placed(32, 1),
                     triggerTrailingDeltaBips |-> Placed(33, 8),
                     pegOffsetValue           |-> Placed(41, 1),
                     pegPriceType             |-> Placed(42, 1),
                     pegMoveType              |-> Placed(43, 1),
                     pegOffsetType            |-> Placed(44, 1),
                     side                     |-> Placed(45, 1),
                     timeInForce              |-> Placed(46, 1),
                     maxFloor                 |-> Placed(47, 8),
                     cashOrderQty             |-> Placed(55, 8),
                     targetStrategy           |-> Placed(63, 4),
                     strategyId               |-> Placed(67, 8),
                     selfTradePreventionMode  |-> Placed(75, 1),
                     sor                      |-> Placed(76, 1),
                     quoteNotionalLimit       |-> Placed(77, 8),
                     clOrdId                  |-> LaidClOrdId5[1].value,
                     symbol                   |-> LaidSymbol5[1].value ],
         sent  |-> Placed(1, 84) \o LaidClOrdId5[1].sent \o LaidSymbol5[1].sent ] >>

(* New Order Single Message writes every byte where the model places it, and reads it from there *)
LayoutNewOrderSingleMessage ==
    \A at \in DOMAIN LaidNewOrderSingleMessage :
        LET laid == LaidNewOrderSingleMessage[at]
            read == DecodeNewOrderSingleMessage(laid.sent)
        IN  /\ EncodeNewOrderSingleMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* List Triggering Instructions Group laid out: what each field holds, and the bytes the model sends it as *)
LaidListTriggeringInstructionsGroup ==
    << [ value |-> [ listTriggerType         |-> Placed(1, 1),
                     listTriggerTriggerIndex |-> Placed(2, 1),
                     listTriggerAction       |-> Placed(3, 1) ],
         sent  |-> Placed(1, 3) ] >>

(* List Triggering Instructions Group writes every byte where the model places it, and reads it from there *)
LayoutListTriggeringInstructionsGroup ==
    \A at \in DOMAIN LaidListTriggeringInstructionsGroup :
        LET laid == LaidListTriggeringInstructionsGroup[at]
            read == DecodeListTriggeringInstructionsGroup(laid.sent)
        IN  /\ EncodeListTriggeringInstructionsGroup(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* List Triggering Instructions Groups laid out: what each field holds, and the bytes the model sends it as *)
LaidListTriggeringInstructionsGroups ==
    << [ value |-> [ blockLengthUint8                |-> Placed(1, 1),
                     listTriggeringInstructionsGroup |-> <<LaidListTriggeringInstructionsGroup[1].value, LaidListTriggeringInstructionsGroup[1].value>> ],
         sent  |-> Placed(1, 1) \o <<2>> \o LaidListTriggeringInstructionsGroup[1].sent \o LaidListTriggeringInstructionsGroup[1].sent ] >>

(* List Triggering Instructions Groups writes every byte where the model places it, and reads it from there *)
LayoutListTriggeringInstructionsGroups ==
    \A at \in DOMAIN LaidListTriggeringInstructionsGroups :
        LET laid == LaidListTriggeringInstructionsGroups[at]
            read == DecodeListTriggeringInstructionsGroups(laid.sent)
        IN  /\ EncodeListTriggeringInstructionsGroups(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Cl Ord Id laid out: what each field holds, and the bytes the model sends it as *)
LaidClOrdId6 ==
    << [ value |-> [ clOrdIdData |-> Placed(2, 3) ],
         sent  |-> <<3>> \o Placed(2, 3) ] >>

(* Cl Ord Id writes every byte where the model places it, and reads it from there *)
LayoutClOrdId6 ==
    \A at \in DOMAIN LaidClOrdId6 :
        LET laid == LaidClOrdId6[at]
            read == DecodeClOrdId6(laid.sent)
        IN  /\ EncodeClOrdId6(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Symbol laid out: what each field holds, and the bytes the model sends it as *)
LaidSymbol6 ==
    << [ value |-> [ symbolData |-> Placed(2, 3) ],
         sent  |-> <<3>> \o Placed(2, 3) ] >>

(* Symbol writes every byte where the model places it, and reads it from there *)
LayoutSymbol6 ==
    \A at \in DOMAIN LaidSymbol6 :
        LET laid == LaidSymbol6[at]
            read == DecodeSymbol6(laid.sent)
        IN  /\ EncodeSymbol6(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* New Order List Orders Group laid out: what each field holds, and the bytes the model sends it as *)
LaidNewOrderListOrdersGroup ==
    << [ value |-> [ priceExponent                    |-> Placed(1, 1),
                     qtyExponent                      |-> Placed(2, 1),
                     orderQtyOptional                 |-> Placed(3, 8),
                     ordType                          |-> Placed(11, 1),
                     execInst                         |-> Placed(12, 1),
                     price                            |-> Placed(13, 8),
                     triggerType                      |-> Placed(21, 1),
                     triggerAction                    |-> Placed(22, 1),
                     triggerPrice                     |-> Placed(23, 8),
                     triggerPriceType                 |-> Placed(31, 1),
                     triggerPriceDirection            |-> Placed(32, 1),
                     triggerTrailingDeltaBips         |-> Placed(33, 8),
                     pegOffsetValue                   |-> Placed(41, 1),
                     pegPriceType                     |-> Placed(42, 1),
                     pegMoveType                      |-> Placed(43, 1),
                     pegOffsetType                    |-> Placed(44, 1),
                     side                             |-> Placed(45, 1),
                     timeInForce                      |-> Placed(46, 1),
                     maxFloor                         |-> Placed(47, 8),
                     cashOrderQty                     |-> Placed(55, 8),
                     targetStrategy                   |-> Placed(63, 4),
                     strategyId                       |-> Placed(67, 8),
                     selfTradePreventionMode          |-> Placed(75, 1),
                     quoteNotionalLimit               |-> Placed(76, 8),
                     listTriggeringInstructionsGroups |-> LaidListTriggeringInstructionsGroups[1].value,
                     clOrdId                          |-> LaidClOrdId6[1].value,
                     symbol                           |-> LaidSymbol6[1].value ],
         sent  |-> Placed(1, 83) \o LaidListTriggeringInstructionsGroups[1].sent \o LaidClOrdId6[1].sent \o LaidSymbol6[1].sent ] >>

(* New Order List Orders Group writes every byte where the model places it, and reads it from there *)
LayoutNewOrderListOrdersGroup ==
    \A at \in DOMAIN LaidNewOrderListOrdersGroup :
        LET laid == LaidNewOrderListOrdersGroup[at]
            read == DecodeNewOrderListOrdersGroup(laid.sent)
        IN  /\ EncodeNewOrderListOrdersGroup(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* New Order List Orders Groups laid out: what each field holds, and the bytes the model sends it as *)
LaidNewOrderListOrdersGroups ==
    << [ value |-> [ blockLengthUint16       |-> Placed(1, 2),
                     newOrderListOrdersGroup |-> <<LaidNewOrderListOrdersGroup[1].value, LaidNewOrderListOrdersGroup[1].value>> ],
         sent  |-> Placed(1, 2) \o <<2>> \o LaidNewOrderListOrdersGroup[1].sent \o LaidNewOrderListOrdersGroup[1].sent ] >>

(* New Order List Orders Groups writes every byte where the model places it, and reads it from there *)
LayoutNewOrderListOrdersGroups ==
    \A at \in DOMAIN LaidNewOrderListOrdersGroups :
        LET laid == LaidNewOrderListOrdersGroups[at]
            read == DecodeNewOrderListOrdersGroups(laid.sent)
        IN  /\ EncodeNewOrderListOrdersGroups(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Cl List Id laid out: what each field holds, and the bytes the model sends it as *)
LaidClListId ==
    << [ value |-> [ clListIdData |-> Placed(2, 3) ],
         sent  |-> <<3>> \o Placed(2, 3) ] >>

(* Cl List Id writes every byte where the model places it, and reads it from there *)
LayoutClListId ==
    \A at \in DOMAIN LaidClListId :
        LET laid == LaidClListId[at]
            read == DecodeClListId(laid.sent)
        IN  /\ EncodeClListId(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* New Order List Message laid out: what each field holds, and the bytes the model sends it as *)
LaidNewOrderListMessage ==
    << [ value |-> [ contingencyType          |-> Placed(1, 1),
                     opo                      |-> Placed(2, 1),
                     newOrderListOrdersGroups |-> LaidNewOrderListOrdersGroups[1].value,
                     clListId                 |-> LaidClListId[1].value ],
         sent  |-> Placed(1, 2) \o LaidNewOrderListOrdersGroups[1].sent \o LaidClListId[1].sent ] >>

(* New Order List Message writes every byte where the model places it, and reads it from there *)
LayoutNewOrderListMessage ==
    \A at \in DOMAIN LaidNewOrderListMessage :
        LET laid == LaidNewOrderListMessage[at]
            read == DecodeNewOrderListMessage(laid.sent)
        IN  /\ EncodeNewOrderListMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Cl Ord Id laid out: what each field holds, and the bytes the model sends it as *)
LaidClOrdId7 ==
    << [ value |-> [ clOrdIdData |-> Placed(2, 3) ],
         sent  |-> <<3>> \o Placed(2, 3) ] >>

(* Cl Ord Id writes every byte where the model places it, and reads it from there *)
LayoutClOrdId7 ==
    \A at \in DOMAIN LaidClOrdId7 :
        LET laid == LaidClOrdId7[at]
            read == DecodeClOrdId7(laid.sent)
        IN  /\ EncodeClOrdId7(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Orig Cl Ord Id laid out: what each field holds, and the bytes the model sends it as *)
LaidOrigClOrdId4 ==
    << [ value |-> [ origClOrdIdData |-> Placed(2, 3) ],
         sent  |-> <<3>> \o Placed(2, 3) ] >>

(* Orig Cl Ord Id writes every byte where the model places it, and reads it from there *)
LayoutOrigClOrdId4 ==
    \A at \in DOMAIN LaidOrigClOrdId4 :
        LET laid == LaidOrigClOrdId4[at]
            read == DecodeOrigClOrdId4(laid.sent)
        IN  /\ EncodeOrigClOrdId4(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Orig Cl List Id laid out: what each field holds, and the bytes the model sends it as *)
LaidOrigClListId2 ==
    << [ value |-> [ origClListIdData |-> Placed(2, 3) ],
         sent  |-> <<3>> \o Placed(2, 3) ] >>

(* Orig Cl List Id writes every byte where the model places it, and reads it from there *)
LayoutOrigClListId2 ==
    \A at \in DOMAIN LaidOrigClListId2 :
        LET laid == LaidOrigClListId2[at]
            read == DecodeOrigClListId2(laid.sent)
        IN  /\ EncodeOrigClListId2(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Symbol laid out: what each field holds, and the bytes the model sends it as *)
LaidSymbol7 ==
    << [ value |-> [ symbolData |-> Placed(2, 3) ],
         sent  |-> <<3>> \o Placed(2, 3) ] >>

(* Symbol writes every byte where the model places it, and reads it from there *)
LayoutSymbol7 ==
    \A at \in DOMAIN LaidSymbol7 :
        LET laid == LaidSymbol7[at]
            read == DecodeSymbol7(laid.sent)
        IN  /\ EncodeSymbol7(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Order Cancel Request Message laid out: what each field holds, and the bytes the model sends it as *)
LaidOrderCancelRequestMessage ==
    << [ value |-> [ orderId            |-> Placed(1, 8),
                     listId             |-> Placed(9, 8),
                     cancelRestrictions |-> Placed(17, 1),
                     clOrdId            |-> LaidClOrdId7[1].value,
                     origClOrdId        |-> LaidOrigClOrdId4[1].value,
                     origClListId       |-> LaidOrigClListId2[1].value,
                     symbol             |-> LaidSymbol7[1].value ],
         sent  |-> Placed(1, 17) \o LaidClOrdId7[1].sent \o LaidOrigClOrdId4[1].sent \o LaidOrigClListId2[1].sent \o LaidSymbol7[1].sent ] >>

(* Order Cancel Request Message writes every byte where the model places it, and reads it from there *)
LayoutOrderCancelRequestMessage ==
    \A at \in DOMAIN LaidOrderCancelRequestMessage :
        LET laid == LaidOrderCancelRequestMessage[at]
            read == DecodeOrderCancelRequestMessage(laid.sent)
        IN  /\ EncodeOrderCancelRequestMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* List Triggering Instructions Group laid out: what each field holds, and the bytes the model sends it as *)
LaidListTriggeringInstructionsGroup2 ==
    << [ value |-> [ listTriggerType         |-> Placed(1, 1),
                     listTriggerTriggerIndex |-> Placed(2, 1),
                     listTriggerAction       |-> Placed(3, 1) ],
         sent  |-> Placed(1, 3) ] >>

(* List Triggering Instructions Group writes every byte where the model places it, and reads it from there *)
LayoutListTriggeringInstructionsGroup2 ==
    \A at \in DOMAIN LaidListTriggeringInstructionsGroup2 :
        LET laid == LaidListTriggeringInstructionsGroup2[at]
            read == DecodeListTriggeringInstructionsGroup2(laid.sent)
        IN  /\ EncodeListTriggeringInstructionsGroup2(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* List Triggering Instructions Groups laid out: what each field holds, and the bytes the model sends it as *)
LaidListTriggeringInstructionsGroups2 ==
    << [ value |-> [ blockLengthUint8                |-> Placed(1, 1),
                     listTriggeringInstructionsGroup |-> <<LaidListTriggeringInstructionsGroup2[1].value, LaidListTriggeringInstructionsGroup2[1].value>> ],
         sent  |-> Placed(1, 1) \o <<2>> \o LaidListTriggeringInstructionsGroup2[1].sent \o LaidListTriggeringInstructionsGroup2[1].sent ] >>

(* List Triggering Instructions Groups writes every byte where the model places it, and reads it from there *)
LayoutListTriggeringInstructionsGroups2 ==
    \A at \in DOMAIN LaidListTriggeringInstructionsGroups2 :
        LET laid == LaidListTriggeringInstructionsGroups2[at]
            read == DecodeListTriggeringInstructionsGroups2(laid.sent)
        IN  /\ EncodeListTriggeringInstructionsGroups2(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Cl Ord Id laid out: what each field holds, and the bytes the model sends it as *)
LaidClOrdId8 ==
    << [ value |-> [ clOrdIdData |-> Placed(2, 3) ],
         sent  |-> <<3>> \o Placed(2, 3) ] >>

(* Cl Ord Id writes every byte where the model places it, and reads it from there *)
LayoutClOrdId8 ==
    \A at \in DOMAIN LaidClOrdId8 :
        LET laid == LaidClOrdId8[at]
            read == DecodeClOrdId8(laid.sent)
        IN  /\ EncodeClOrdId8(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Symbol laid out: what each field holds, and the bytes the model sends it as *)
LaidSymbol8 ==
    << [ value |-> [ symbolData |-> Placed(2, 3) ],
         sent  |-> <<3>> \o Placed(2, 3) ] >>

(* Symbol writes every byte where the model places it, and reads it from there *)
LayoutSymbol8 ==
    \A at \in DOMAIN LaidSymbol8 :
        LET laid == LaidSymbol8[at]
            read == DecodeSymbol8(laid.sent)
        IN  /\ EncodeSymbol8(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Error Text laid out: what each field holds, and the bytes the model sends it as *)
LaidErrorText4 ==
    << [ value |-> [ errorTextData |-> Placed(3, 3) ],
         sent  |-> <<3, 0>> \o Placed(3, 3) ] >>

(* Error Text writes every byte where the model places it, and reads it from there *)
LayoutErrorText4 ==
    \A at \in DOMAIN LaidErrorText4 :
        LET laid == LaidErrorText4[at]
            read == DecodeErrorText4(laid.sent)
        IN  /\ EncodeErrorText4(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* List Status Orders Group laid out: what each field holds, and the bytes the model sends it as *)
LaidListStatusOrdersGroup ==
    << [ value |-> [ orderId                          |-> Placed(1, 8),
                     ordRejReason                     |-> Placed(9, 1),
                     errorCodeOptional                |-> Placed(10, 4),
                     listTriggeringInstructionsGroups |-> LaidListTriggeringInstructionsGroups2[1].value,
                     clOrdId                          |-> LaidClOrdId8[1].value,
                     symbol                           |-> LaidSymbol8[1].value,
                     errorText                        |-> LaidErrorText4[1].value ],
         sent  |-> Placed(1, 13) \o LaidListTriggeringInstructionsGroups2[1].sent \o LaidClOrdId8[1].sent \o LaidSymbol8[1].sent \o LaidErrorText4[1].sent ] >>

(* List Status Orders Group writes every byte where the model places it, and reads it from there *)
LayoutListStatusOrdersGroup ==
    \A at \in DOMAIN LaidListStatusOrdersGroup :
        LET laid == LaidListStatusOrdersGroup[at]
            read == DecodeListStatusOrdersGroup(laid.sent)
        IN  /\ EncodeListStatusOrdersGroup(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* List Status Orders Groups laid out: what each field holds, and the bytes the model sends it as *)
LaidListStatusOrdersGroups ==
    << [ value |-> [ blockLengthUint8      |-> Placed(1, 1),
                     listStatusOrdersGroup |-> <<LaidListStatusOrdersGroup[1].value, LaidListStatusOrdersGroup[1].value>> ],
         sent  |-> Placed(1, 1) \o <<2>> \o LaidListStatusOrdersGroup[1].sent \o LaidListStatusOrdersGroup[1].sent ] >>

(* List Status Orders Groups writes every byte where the model places it, and reads it from there *)
LayoutListStatusOrdersGroups ==
    \A at \in DOMAIN LaidListStatusOrdersGroups :
        LET laid == LaidListStatusOrdersGroups[at]
            read == DecodeListStatusOrdersGroups(laid.sent)
        IN  /\ EncodeListStatusOrdersGroups(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Cl List Id laid out: what each field holds, and the bytes the model sends it as *)
LaidClListId2 ==
    << [ value |-> [ clListIdData |-> Placed(2, 3) ],
         sent  |-> <<3>> \o Placed(2, 3) ] >>

(* Cl List Id writes every byte where the model places it, and reads it from there *)
LayoutClListId2 ==
    \A at \in DOMAIN LaidClListId2 :
        LET laid == LaidClListId2[at]
            read == DecodeClListId2(laid.sent)
        IN  /\ EncodeClListId2(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Orig Cl List Id laid out: what each field holds, and the bytes the model sends it as *)
LaidOrigClListId3 ==
    << [ value |-> [ origClListIdData |-> Placed(2, 3) ],
         sent  |-> <<3>> \o Placed(2, 3) ] >>

(* Orig Cl List Id writes every byte where the model places it, and reads it from there *)
LayoutOrigClListId3 ==
    \A at \in DOMAIN LaidOrigClListId3 :
        LET laid == LaidOrigClListId3[at]
            read == DecodeOrigClListId3(laid.sent)
        IN  /\ EncodeOrigClListId3(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* List Status Message laid out: what each field holds, and the bytes the model sends it as *)
LaidListStatusMessage ==
    << [ value |-> [ listId                  |-> Placed(1, 8),
                     contingencyTypeOptional |-> Placed(9, 1),
                     listStatusType          |-> Placed(10, 1),
                     listOrderStatus         |-> Placed(11, 1),
                     listRejectReason        |-> Placed(12, 1),
                     transactTimeOptional    |-> Placed(13, 8),
                     listStatusOrdersGroups  |-> LaidListStatusOrdersGroups[1].value,
                     clListId                |-> LaidClListId2[1].value,
                     origClListId            |-> LaidOrigClListId3[1].value ],
         sent  |-> Placed(1, 20) \o LaidListStatusOrdersGroups[1].sent \o LaidClListId2[1].sent \o LaidOrigClListId3[1].sent ] >>

(* List Status Message writes every byte where the model places it, and reads it from there *)
LayoutListStatusMessage ==
    \A at \in DOMAIN LaidListStatusMessage :
        LET laid == LaidListStatusMessage[at]
            read == DecodeListStatusMessage(laid.sent)
        IN  /\ EncodeListStatusMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Symbol laid out: what each field holds, and the bytes the model sends it as *)
LaidSymbol9 ==
    << [ value |-> [ symbolData |-> Placed(2, 3) ],
         sent  |-> <<3>> \o Placed(2, 3) ] >>

(* Symbol writes every byte where the model places it, and reads it from there *)
LayoutSymbol9 ==
    \A at \in DOMAIN LaidSymbol9 :
        LET laid == LaidSymbol9[at]
            read == DecodeSymbol9(laid.sent)
        IN  /\ EncodeSymbol9(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Cl Ord Id laid out: what each field holds, and the bytes the model sends it as *)
LaidClOrdId9 ==
    << [ value |-> [ clOrdIdData |-> Placed(2, 3) ],
         sent  |-> <<3>> \o Placed(2, 3) ] >>

(* Cl Ord Id writes every byte where the model places it, and reads it from there *)
LayoutClOrdId9 ==
    \A at \in DOMAIN LaidClOrdId9 :
        LET laid == LaidClOrdId9[at]
            read == DecodeClOrdId9(laid.sent)
        IN  /\ EncodeClOrdId9(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Order Mass Cancel Request Message laid out: what each field holds, and the bytes the model sends it as *)
LaidOrderMassCancelRequestMessage ==
    << [ value |-> [ massCancelRequestType |-> Placed(1, 1),
                     symbol                |-> LaidSymbol9[1].value,
                     clOrdId               |-> LaidClOrdId9[1].value ],
         sent  |-> Placed(1, 1) \o LaidSymbol9[1].sent \o LaidClOrdId9[1].sent ] >>

(* Order Mass Cancel Request Message writes every byte where the model places it, and reads it from there *)
LayoutOrderMassCancelRequestMessage ==
    \A at \in DOMAIN LaidOrderMassCancelRequestMessage :
        LET laid == LaidOrderMassCancelRequestMessage[at]
            read == DecodeOrderMassCancelRequestMessage(laid.sent)
        IN  /\ EncodeOrderMassCancelRequestMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Symbol laid out: what each field holds, and the bytes the model sends it as *)
LaidSymbol10 ==
    << [ value |-> [ symbolData |-> Placed(2, 3) ],
         sent  |-> <<3>> \o Placed(2, 3) ] >>

(* Symbol writes every byte where the model places it, and reads it from there *)
LayoutSymbol10 ==
    \A at \in DOMAIN LaidSymbol10 :
        LET laid == LaidSymbol10[at]
            read == DecodeSymbol10(laid.sent)
        IN  /\ EncodeSymbol10(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Cl Ord Id laid out: what each field holds, and the bytes the model sends it as *)
LaidClOrdId10 ==
    << [ value |-> [ clOrdIdData |-> Placed(2, 3) ],
         sent  |-> <<3>> \o Placed(2, 3) ] >>

(* Cl Ord Id writes every byte where the model places it, and reads it from there *)
LayoutClOrdId10 ==
    \A at \in DOMAIN LaidClOrdId10 :
        LET laid == LaidClOrdId10[at]
            read == DecodeClOrdId10(laid.sent)
        IN  /\ EncodeClOrdId10(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Error Text laid out: what each field holds, and the bytes the model sends it as *)
LaidErrorText5 ==
    << [ value |-> [ errorTextData |-> Placed(3, 3) ],
         sent  |-> <<3, 0>> \o Placed(3, 3) ] >>

(* Error Text writes every byte where the model places it, and reads it from there *)
LayoutErrorText5 ==
    \A at \in DOMAIN LaidErrorText5 :
        LET laid == LaidErrorText5[at]
            read == DecodeErrorText5(laid.sent)
        IN  /\ EncodeErrorText5(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Order Mass Cancel Report Message laid out: what each field holds, and the bytes the model sends it as *)
LaidOrderMassCancelReportMessage ==
    << [ value |-> [ massCancelRequestType  |-> Placed(1, 1),
                     massCancelResponse     |-> Placed(2, 1),
                     massCancelRejectReason |-> Placed(3, 1),
                     totalAffectedOrders    |-> Placed(4, 8),
                     errorCodeOptional      |-> Placed(12, 4),
                     symbol                 |-> LaidSymbol10[1].value,
                     clOrdId                |-> LaidClOrdId10[1].value,
                     errorText              |-> LaidErrorText5[1].value ],
         sent  |-> Placed(1, 15) \o LaidSymbol10[1].sent \o LaidClOrdId10[1].sent \o LaidErrorText5[1].sent ] >>

(* Order Mass Cancel Report Message writes every byte where the model places it, and reads it from there *)
LayoutOrderMassCancelReportMessage ==
    \A at \in DOMAIN LaidOrderMassCancelReportMessage :
        LET laid == LaidOrderMassCancelReportMessage[at]
            read == DecodeOrderMassCancelReportMessage(laid.sent)
        IN  /\ EncodeOrderMassCancelReportMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Cl Ord Id laid out: what each field holds, and the bytes the model sends it as *)
LaidClOrdId11 ==
    << [ value |-> [ clOrdIdData |-> Placed(2, 3) ],
         sent  |-> <<3>> \o Placed(2, 3) ] >>

(* Cl Ord Id writes every byte where the model places it, and reads it from there *)
LayoutClOrdId11 ==
    \A at \in DOMAIN LaidClOrdId11 :
        LET laid == LaidClOrdId11[at]
            read == DecodeClOrdId11(laid.sent)
        IN  /\ EncodeClOrdId11(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Orig Cl Ord Id laid out: what each field holds, and the bytes the model sends it as *)
LaidOrigClOrdId5 ==
    << [ value |-> [ origClOrdIdData |-> Placed(2, 3) ],
         sent  |-> <<3>> \o Placed(2, 3) ] >>

(* Orig Cl Ord Id writes every byte where the model places it, and reads it from there *)
LayoutOrigClOrdId5 ==
    \A at \in DOMAIN LaidOrigClOrdId5 :
        LET laid == LaidOrigClOrdId5[at]
            read == DecodeOrigClOrdId5(laid.sent)
        IN  /\ EncodeOrigClOrdId5(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Symbol laid out: what each field holds, and the bytes the model sends it as *)
LaidSymbol11 ==
    << [ value |-> [ symbolData |-> Placed(2, 3) ],
         sent  |-> <<3>> \o Placed(2, 3) ] >>

(* Symbol writes every byte where the model places it, and reads it from there *)
LayoutSymbol11 ==
    \A at \in DOMAIN LaidSymbol11 :
        LET laid == LaidSymbol11[at]
            read == DecodeSymbol11(laid.sent)
        IN  /\ EncodeSymbol11(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Order Amend Keep Priority Request Message laid out: what each field holds, and the bytes the model sends it as *)
LaidOrderAmendKeepPriorityRequestMessage ==
    << [ value |-> [ orderId     |-> Placed(1, 8),
                     qtyExponent |-> Placed(9, 1),
                     orderQty    |-> Placed(10, 8),
                     clOrdId     |-> LaidClOrdId11[1].value,
                     origClOrdId |-> LaidOrigClOrdId5[1].value,
                     symbol      |-> LaidSymbol11[1].value ],
         sent  |-> Placed(1, 17) \o LaidClOrdId11[1].sent \o LaidOrigClOrdId5[1].sent \o LaidSymbol11[1].sent ] >>

(* Order Amend Keep Priority Request Message writes every byte where the model places it, and reads it from there *)
LayoutOrderAmendKeepPriorityRequestMessage ==
    \A at \in DOMAIN LaidOrderAmendKeepPriorityRequestMessage :
        LET laid == LaidOrderAmendKeepPriorityRequestMessage[at]
            read == DecodeOrderAmendKeepPriorityRequestMessage(laid.sent)
        IN  /\ EncodeOrderAmendKeepPriorityRequestMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Cl Ord Id laid out: what each field holds, and the bytes the model sends it as *)
LaidClOrdId12 ==
    << [ value |-> [ clOrdIdData |-> Placed(2, 3) ],
         sent  |-> <<3>> \o Placed(2, 3) ] >>

(* Cl Ord Id writes every byte where the model places it, and reads it from there *)
LayoutClOrdId12 ==
    \A at \in DOMAIN LaidClOrdId12 :
        LET laid == LaidClOrdId12[at]
            read == DecodeClOrdId12(laid.sent)
        IN  /\ EncodeClOrdId12(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Orig Cl Ord Id laid out: what each field holds, and the bytes the model sends it as *)
LaidOrigClOrdId6 ==
    << [ value |-> [ origClOrdIdData |-> Placed(2, 3) ],
         sent  |-> <<3>> \o Placed(2, 3) ] >>

(* Orig Cl Ord Id writes every byte where the model places it, and reads it from there *)
LayoutOrigClOrdId6 ==
    \A at \in DOMAIN LaidOrigClOrdId6 :
        LET laid == LaidOrigClOrdId6[at]
            read == DecodeOrigClOrdId6(laid.sent)
        IN  /\ EncodeOrigClOrdId6(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Symbol laid out: what each field holds, and the bytes the model sends it as *)
LaidSymbol12 ==
    << [ value |-> [ symbolData |-> Placed(2, 3) ],
         sent  |-> <<3>> \o Placed(2, 3) ] >>

(* Symbol writes every byte where the model places it, and reads it from there *)
LayoutSymbol12 ==
    \A at \in DOMAIN LaidSymbol12 :
        LET laid == LaidSymbol12[at]
            read == DecodeSymbol12(laid.sent)
        IN  /\ EncodeSymbol12(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Error Text laid out: what each field holds, and the bytes the model sends it as *)
LaidErrorText6 ==
    << [ value |-> [ errorTextData |-> Placed(3, 3) ],
         sent  |-> <<3, 0>> \o Placed(3, 3) ] >>

(* Error Text writes every byte where the model places it, and reads it from there *)
LayoutErrorText6 ==
    \A at \in DOMAIN LaidErrorText6 :
        LET laid == LaidErrorText6[at]
            read == DecodeErrorText6(laid.sent)
        IN  /\ EncodeErrorText6(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Order Amend Reject Message laid out: what each field holds, and the bytes the model sends it as *)
LaidOrderAmendRejectMessage ==
    << [ value |-> [ orderId     |-> Placed(1, 8),
                     qtyExponent |-> Placed(9, 1),
                     orderQty    |-> Placed(10, 8),
                     errorCode   |-> Placed(18, 4),
                     clOrdId     |-> LaidClOrdId12[1].value,
                     origClOrdId |-> LaidOrigClOrdId6[1].value,
                     symbol      |-> LaidSymbol12[1].value,
                     errorText   |-> LaidErrorText6[1].value ],
         sent  |-> Placed(1, 21) \o LaidClOrdId12[1].sent \o LaidOrigClOrdId6[1].sent \o LaidSymbol12[1].sent \o LaidErrorText6[1].sent ] >>

(* Order Amend Reject Message writes every byte where the model places it, and reads it from there *)
LayoutOrderAmendRejectMessage ==
    \A at \in DOMAIN LaidOrderAmendRejectMessage :
        LET laid == LaidOrderAmendRejectMessage[at]
            read == DecodeOrderAmendRejectMessage(laid.sent)
        IN  /\ EncodeOrderAmendRejectMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Req Id laid out: what each field holds, and the bytes the model sends it as *)
LaidReqId ==
    << [ value |-> [ reqIdData |-> Placed(2, 3) ],
         sent  |-> <<3>> \o Placed(2, 3) ] >>

(* Req Id writes every byte where the model places it, and reads it from there *)
LayoutReqId ==
    \A at \in DOMAIN LaidReqId :
        LET laid == LaidReqId[at]
            read == DecodeReqId(laid.sent)
        IN  /\ EncodeReqId(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Limit Query Message laid out: what each field holds, and the bytes the model sends it as *)
LaidLimitQueryMessage ==
    << [ value |-> [ reqId |-> LaidReqId[1].value ],
         sent  |-> LaidReqId[1].sent ] >>

(* Limit Query Message writes every byte where the model places it, and reads it from there *)
LayoutLimitQueryMessage ==
    \A at \in DOMAIN LaidLimitQueryMessage :
        LET laid == LaidLimitQueryMessage[at]
            read == DecodeLimitQueryMessage(laid.sent)
        IN  /\ EncodeLimitQueryMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Limit Indicators Group laid out: what each field holds, and the bytes the model sends it as *)
LaidLimitIndicatorsGroup ==
    << [ value |-> [ limitType                    |-> Placed(1, 1),
                     limitCount                   |-> Placed(2, 8),
                     limitMax                     |-> Placed(10, 8),
                     limitResetInterval           |-> Placed(18, 4),
                     limitResetIntervalResolution |-> Placed(22, 1) ],
         sent  |-> Placed(1, 22) ] >>

(* Limit Indicators Group writes every byte where the model places it, and reads it from there *)
LayoutLimitIndicatorsGroup ==
    \A at \in DOMAIN LaidLimitIndicatorsGroup :
        LET laid == LaidLimitIndicatorsGroup[at]
            read == DecodeLimitIndicatorsGroup(laid.sent)
        IN  /\ EncodeLimitIndicatorsGroup(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Limit Indicators Groups laid out: what each field holds, and the bytes the model sends it as *)
LaidLimitIndicatorsGroups ==
    << [ value |-> [ blockLengthUint8     |-> Placed(1, 1),
                     limitIndicatorsGroup |-> <<LaidLimitIndicatorsGroup[1].value, LaidLimitIndicatorsGroup[1].value>> ],
         sent  |-> Placed(1, 1) \o <<2>> \o LaidLimitIndicatorsGroup[1].sent \o LaidLimitIndicatorsGroup[1].sent ] >>

(* Limit Indicators Groups writes every byte where the model places it, and reads it from there *)
LayoutLimitIndicatorsGroups ==
    \A at \in DOMAIN LaidLimitIndicatorsGroups :
        LET laid == LaidLimitIndicatorsGroups[at]
            read == DecodeLimitIndicatorsGroups(laid.sent)
        IN  /\ EncodeLimitIndicatorsGroups(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Req Id laid out: what each field holds, and the bytes the model sends it as *)
LaidReqId2 ==
    << [ value |-> [ reqIdData |-> Placed(2, 3) ],
         sent  |-> <<3>> \o Placed(2, 3) ] >>

(* Req Id writes every byte where the model places it, and reads it from there *)
LayoutReqId2 ==
    \A at \in DOMAIN LaidReqId2 :
        LET laid == LaidReqId2[at]
            read == DecodeReqId2(laid.sent)
        IN  /\ EncodeReqId2(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Limit Response Message laid out: what each field holds, and the bytes the model sends it as *)
LaidLimitResponseMessage ==
    << [ value |-> [ limitIndicatorsGroups |-> LaidLimitIndicatorsGroups[1].value,
                     reqId                 |-> LaidReqId2[1].value ],
         sent  |-> LaidLimitIndicatorsGroups[1].sent \o LaidReqId2[1].sent ] >>

(* Limit Response Message writes every byte where the model places it, and reads it from there *)
LayoutLimitResponseMessage ==
    \A at \in DOMAIN LaidLimitResponseMessage :
        LET laid == LaidLimitResponseMessage[at]
            read == DecodeLimitResponseMessage(laid.sent)
        IN  /\ EncodeLimitResponseMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Instrument Req Id laid out: what each field holds, and the bytes the model sends it as *)
LaidInstrumentReqId ==
    << [ value |-> [ instrumentReqIdData |-> Placed(2, 3) ],
         sent  |-> <<3>> \o Placed(2, 3) ] >>

(* Instrument Req Id writes every byte where the model places it, and reads it from there *)
LayoutInstrumentReqId ==
    \A at \in DOMAIN LaidInstrumentReqId :
        LET laid == LaidInstrumentReqId[at]
            read == DecodeInstrumentReqId(laid.sent)
        IN  /\ EncodeInstrumentReqId(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Symbol laid out: what each field holds, and the bytes the model sends it as *)
LaidSymbol13 ==
    << [ value |-> [ symbolData |-> Placed(2, 3) ],
         sent  |-> <<3>> \o Placed(2, 3) ] >>

(* Symbol writes every byte where the model places it, and reads it from there *)
LayoutSymbol13 ==
    \A at \in DOMAIN LaidSymbol13 :
        LET laid == LaidSymbol13[at]
            read == DecodeSymbol13(laid.sent)
        IN  /\ EncodeSymbol13(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Instrument List Request Message laid out: what each field holds, and the bytes the model sends it as *)
LaidInstrumentListRequestMessage ==
    << [ value |-> [ instrumentListRequestType |-> Placed(1, 1),
                     instrumentReqId           |-> LaidInstrumentReqId[1].value,
                     symbol                    |-> LaidSymbol13[1].value ],
         sent  |-> Placed(1, 1) \o LaidInstrumentReqId[1].sent \o LaidSymbol13[1].sent ] >>

(* Instrument List Request Message writes every byte where the model places it, and reads it from there *)
LayoutInstrumentListRequestMessage ==
    \A at \in DOMAIN LaidInstrumentListRequestMessage :
        LET laid == LaidInstrumentListRequestMessage[at]
            read == DecodeInstrumentListRequestMessage(laid.sent)
        IN  /\ EncodeInstrumentListRequestMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Symbol laid out: what each field holds, and the bytes the model sends it as *)
LaidSymbol14 ==
    << [ value |-> [ symbolData |-> Placed(2, 3) ],
         sent  |-> <<3>> \o Placed(2, 3) ] >>

(* Symbol writes every byte where the model places it, and reads it from there *)
LayoutSymbol14 ==
    \A at \in DOMAIN LaidSymbol14 :
        LET laid == LaidSymbol14[at]
            read == DecodeSymbol14(laid.sent)
        IN  /\ EncodeSymbol14(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Currency laid out: what each field holds, and the bytes the model sends it as *)
LaidCurrency ==
    << [ value |-> [ currencyData |-> Placed(2, 3) ],
         sent  |-> <<3>> \o Placed(2, 3) ] >>

(* Currency writes every byte where the model places it, and reads it from there *)
LayoutCurrency ==
    \A at \in DOMAIN LaidCurrency :
        LET laid == LaidCurrency[at]
            read == DecodeCurrency(laid.sent)
        IN  /\ EncodeCurrency(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Instrument List Related Sym Group laid out: what each field holds, and the bytes the model sends it as *)
LaidInstrumentListRelatedSymGroup ==
    << [ value |-> [ priceExponent         |-> Placed(1, 1),
                     qtyExponent           |-> Placed(2, 1),
                     minTradeVol           |-> Placed(3, 8),
                     maxTradeVol           |-> Placed(11, 8),
                     minQtyIncrement       |-> Placed(19, 8),
                     marketMinTradeVol     |-> Placed(27, 8),
                     marketMaxTradeVol     |-> Placed(35, 8),
                     marketMinQtyIncrement |-> Placed(43, 8),
                     startPriceRange       |-> Placed(51, 8),
                     endPriceRange         |-> Placed(59, 8),
                     minPriceIncrement     |-> Placed(67, 8),
                     symbol                |-> LaidSymbol14[1].value,
                     currency              |-> LaidCurrency[1].value ],
         sent  |-> Placed(1, 74) \o LaidSymbol14[1].sent \o LaidCurrency[1].sent ] >>

(* Instrument List Related Sym Group writes every byte where the model places it, and reads it from there *)
LayoutInstrumentListRelatedSymGroup ==
    \A at \in DOMAIN LaidInstrumentListRelatedSymGroup :
        LET laid == LaidInstrumentListRelatedSymGroup[at]
            read == DecodeInstrumentListRelatedSymGroup(laid.sent)
        IN  /\ EncodeInstrumentListRelatedSymGroup(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Instrument List Related Sym Groups laid out: what each field holds, and the bytes the model sends it as *)
LaidInstrumentListRelatedSymGroups ==
    << [ value |-> [ blockLengthUint16             |-> Placed(1, 2),
                     instrumentListRelatedSymGroup |-> <<LaidInstrumentListRelatedSymGroup[1].value, LaidInstrumentListRelatedSymGroup[1].value>> ],
         sent  |-> Placed(1, 2) \o <<2, 0>> \o LaidInstrumentListRelatedSymGroup[1].sent \o LaidInstrumentListRelatedSymGroup[1].sent ] >>

(* Instrument List Related Sym Groups writes every byte where the model places it, and reads it from there *)
LayoutInstrumentListRelatedSymGroups ==
    \A at \in DOMAIN LaidInstrumentListRelatedSymGroups :
        LET laid == LaidInstrumentListRelatedSymGroups[at]
            read == DecodeInstrumentListRelatedSymGroups(laid.sent)
        IN  /\ EncodeInstrumentListRelatedSymGroups(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Instrument Req Id laid out: what each field holds, and the bytes the model sends it as *)
LaidInstrumentReqId2 ==
    << [ value |-> [ instrumentReqIdData |-> Placed(2, 3) ],
         sent  |-> <<3>> \o Placed(2, 3) ] >>

(* Instrument Req Id writes every byte where the model places it, and reads it from there *)
LayoutInstrumentReqId2 ==
    \A at \in DOMAIN LaidInstrumentReqId2 :
        LET laid == LaidInstrumentReqId2[at]
            read == DecodeInstrumentReqId2(laid.sent)
        IN  /\ EncodeInstrumentReqId2(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Instrument List Message laid out: what each field holds, and the bytes the model sends it as *)
LaidInstrumentListMessage ==
    << [ value |-> [ instrumentListRelatedSymGroups |-> LaidInstrumentListRelatedSymGroups[1].value,
                     instrumentReqId                |-> LaidInstrumentReqId2[1].value ],
         sent  |-> LaidInstrumentListRelatedSymGroups[1].sent \o LaidInstrumentReqId2[1].sent ] >>

(* Instrument List Message writes every byte where the model places it, and reads it from there *)
LayoutInstrumentListMessage ==
    \A at \in DOMAIN LaidInstrumentListMessage :
        LET laid == LaidInstrumentListMessage[at]
            read == DecodeInstrumentListMessage(laid.sent)
        IN  /\ EncodeInstrumentListMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Symbol laid out: what each field holds, and the bytes the model sends it as *)
LaidSymbol15 ==
    << [ value |-> [ symbolData |-> Placed(2, 3) ],
         sent  |-> <<3>> \o Placed(2, 3) ] >>

(* Symbol writes every byte where the model places it, and reads it from there *)
LayoutSymbol15 ==
    \A at \in DOMAIN LaidSymbol15 :
        LET laid == LaidSymbol15[at]
            read == DecodeSymbol15(laid.sent)
        IN  /\ EncodeSymbol15(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Market Data Request Related Sym Group laid out: what each field holds, and the bytes the model sends it as *)
LaidMarketDataRequestRelatedSymGroup ==
    << [ value |-> [ symbol |-> LaidSymbol15[1].value ],
         sent  |-> LaidSymbol15[1].sent ] >>

(* Market Data Request Related Sym Group writes every byte where the model places it, and reads it from there *)
LayoutMarketDataRequestRelatedSymGroup ==
    \A at \in DOMAIN LaidMarketDataRequestRelatedSymGroup :
        LET laid == LaidMarketDataRequestRelatedSymGroup[at]
            read == DecodeMarketDataRequestRelatedSymGroup(laid.sent)
        IN  /\ EncodeMarketDataRequestRelatedSymGroup(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Market Data Request Related Sym Groups laid out: what each field holds, and the bytes the model sends it as *)
LaidMarketDataRequestRelatedSymGroups ==
    << [ value |-> [ blockLengthUint16                |-> Placed(1, 2),
                     marketDataRequestRelatedSymGroup |-> <<LaidMarketDataRequestRelatedSymGroup[1].value, LaidMarketDataRequestRelatedSymGroup[1].value>> ],
         sent  |-> Placed(1, 2) \o <<2, 0>> \o LaidMarketDataRequestRelatedSymGroup[1].sent \o LaidMarketDataRequestRelatedSymGroup[1].sent ] >>

(* Market Data Request Related Sym Groups writes every byte where the model places it, and reads it from there *)
LayoutMarketDataRequestRelatedSymGroups ==
    \A at \in DOMAIN LaidMarketDataRequestRelatedSymGroups :
        LET laid == LaidMarketDataRequestRelatedSymGroups[at]
            read == DecodeMarketDataRequestRelatedSymGroups(laid.sent)
        IN  /\ EncodeMarketDataRequestRelatedSymGroups(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Md Entry Types Group laid out: what each field holds, and the bytes the model sends it as *)
LaidMdEntryTypesGroup ==
    << [ value |-> [ mdEntryType |-> Placed(1, 1) ],
         sent  |-> Placed(1, 1) ] >>

(* Md Entry Types Group writes every byte where the model places it, and reads it from there *)
LayoutMdEntryTypesGroup ==
    \A at \in DOMAIN LaidMdEntryTypesGroup :
        LET laid == LaidMdEntryTypesGroup[at]
            read == DecodeMdEntryTypesGroup(laid.sent)
        IN  /\ EncodeMdEntryTypesGroup(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Md Entry Types Groups laid out: what each field holds, and the bytes the model sends it as *)
LaidMdEntryTypesGroups ==
    << [ value |-> [ blockLengthUint8  |-> Placed(1, 1),
                     mdEntryTypesGroup |-> <<LaidMdEntryTypesGroup[1].value, LaidMdEntryTypesGroup[1].value>> ],
         sent  |-> Placed(1, 1) \o <<2>> \o LaidMdEntryTypesGroup[1].sent \o LaidMdEntryTypesGroup[1].sent ] >>

(* Md Entry Types Groups writes every byte where the model places it, and reads it from there *)
LayoutMdEntryTypesGroups ==
    \A at \in DOMAIN LaidMdEntryTypesGroups :
        LET laid == LaidMdEntryTypesGroups[at]
            read == DecodeMdEntryTypesGroups(laid.sent)
        IN  /\ EncodeMdEntryTypesGroups(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Md Req Id laid out: what each field holds, and the bytes the model sends it as *)
LaidMdReqId ==
    << [ value |-> [ mdReqIdData |-> Placed(2, 3) ],
         sent  |-> <<3>> \o Placed(2, 3) ] >>

(* Md Req Id writes every byte where the model places it, and reads it from there *)
LayoutMdReqId ==
    \A at \in DOMAIN LaidMdReqId :
        LET laid == LaidMdReqId[at]
            read == DecodeMdReqId(laid.sent)
        IN  /\ EncodeMdReqId(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Market Data Request Message laid out: what each field holds, and the bytes the model sends it as *)
LaidMarketDataRequestMessage ==
    << [ value |-> [ subscriptionRequestType           |-> Placed(1, 1),
                     marketDepth                       |-> Placed(2, 2),
                     aggregatedBook                    |-> Placed(4, 1),
                     marketDataRequestRelatedSymGroups |-> LaidMarketDataRequestRelatedSymGroups[1].value,
                     mdEntryTypesGroups                |-> LaidMdEntryTypesGroups[1].value,
                     mdReqId                           |-> LaidMdReqId[1].value ],
         sent  |-> Placed(1, 4) \o LaidMarketDataRequestRelatedSymGroups[1].sent \o LaidMdEntryTypesGroups[1].sent \o LaidMdReqId[1].sent ] >>

(* Market Data Request Message writes every byte where the model places it, and reads it from there *)
LayoutMarketDataRequestMessage ==
    \A at \in DOMAIN LaidMarketDataRequestMessage :
        LET laid == LaidMarketDataRequestMessage[at]
            read == DecodeMarketDataRequestMessage(laid.sent)
        IN  /\ EncodeMarketDataRequestMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Md Req Id laid out: what each field holds, and the bytes the model sends it as *)
LaidMdReqId2 ==
    << [ value |-> [ mdReqIdData |-> Placed(2, 3) ],
         sent  |-> <<3>> \o Placed(2, 3) ] >>

(* Md Req Id writes every byte where the model places it, and reads it from there *)
LayoutMdReqId2 ==
    \A at \in DOMAIN LaidMdReqId2 :
        LET laid == LaidMdReqId2[at]
            read == DecodeMdReqId2(laid.sent)
        IN  /\ EncodeMdReqId2(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Text laid out: what each field holds, and the bytes the model sends it as *)
LaidText3 ==
    << [ value |-> [ textData |-> Placed(3, 3) ],
         sent  |-> <<3, 0>> \o Placed(3, 3) ] >>

(* Text writes every byte where the model places it, and reads it from there *)
LayoutText3 ==
    \A at \in DOMAIN LaidText3 :
        LET laid == LaidText3[at]
            read == DecodeText3(laid.sent)
        IN  /\ EncodeText3(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Market Data Request Reject Message laid out: what each field holds, and the bytes the model sends it as *)
LaidMarketDataRequestRejectMessage ==
    << [ value |-> [ mdReqRejReason    |-> Placed(1, 1),
                     errorCodeOptional |-> Placed(2, 4),
                     mdReqId           |-> LaidMdReqId2[1].value,
                     text              |-> LaidText3[1].value ],
         sent  |-> Placed(1, 5) \o LaidMdReqId2[1].sent \o LaidText3[1].sent ] >>

(* Market Data Request Reject Message writes every byte where the model places it, and reads it from there *)
LayoutMarketDataRequestRejectMessage ==
    \A at \in DOMAIN LaidMarketDataRequestRejectMessage :
        LET laid == LaidMarketDataRequestRejectMessage[at]
            read == DecodeMarketDataRequestRejectMessage(laid.sent)
        IN  /\ EncodeMarketDataRequestRejectMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Snapshot Md Entries Bids Group laid out: what each field holds, and the bytes the model sends it as *)
LaidSnapshotMdEntriesBidsGroup ==
    << [ value |-> [ mdEntryPx   |-> Placed(1, 8),
                     mdEntrySize |-> Placed(9, 8) ],
         sent  |-> Placed(1, 16) ] >>

(* Snapshot Md Entries Bids Group writes every byte where the model places it, and reads it from there *)
LayoutSnapshotMdEntriesBidsGroup ==
    \A at \in DOMAIN LaidSnapshotMdEntriesBidsGroup :
        LET laid == LaidSnapshotMdEntriesBidsGroup[at]
            read == DecodeSnapshotMdEntriesBidsGroup(laid.sent)
        IN  /\ EncodeSnapshotMdEntriesBidsGroup(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Snapshot Md Entries Bids Groups laid out: what each field holds, and the bytes the model sends it as *)
LaidSnapshotMdEntriesBidsGroups ==
    << [ value |-> [ blockLengthUint8           |-> Placed(1, 1),
                     snapshotMdEntriesBidsGroup |-> <<LaidSnapshotMdEntriesBidsGroup[1].value, LaidSnapshotMdEntriesBidsGroup[1].value>> ],
         sent  |-> Placed(1, 1) \o <<2, 0>> \o LaidSnapshotMdEntriesBidsGroup[1].sent \o LaidSnapshotMdEntriesBidsGroup[1].sent ] >>

(* Snapshot Md Entries Bids Groups writes every byte where the model places it, and reads it from there *)
LayoutSnapshotMdEntriesBidsGroups ==
    \A at \in DOMAIN LaidSnapshotMdEntriesBidsGroups :
        LET laid == LaidSnapshotMdEntriesBidsGroups[at]
            read == DecodeSnapshotMdEntriesBidsGroups(laid.sent)
        IN  /\ EncodeSnapshotMdEntriesBidsGroups(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Snapshot Md Entries Asks Group laid out: what each field holds, and the bytes the model sends it as *)
LaidSnapshotMdEntriesAsksGroup ==
    << [ value |-> [ mdEntryPx   |-> Placed(1, 8),
                     mdEntrySize |-> Placed(9, 8) ],
         sent  |-> Placed(1, 16) ] >>

(* Snapshot Md Entries Asks Group writes every byte where the model places it, and reads it from there *)
LayoutSnapshotMdEntriesAsksGroup ==
    \A at \in DOMAIN LaidSnapshotMdEntriesAsksGroup :
        LET laid == LaidSnapshotMdEntriesAsksGroup[at]
            read == DecodeSnapshotMdEntriesAsksGroup(laid.sent)
        IN  /\ EncodeSnapshotMdEntriesAsksGroup(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Snapshot Md Entries Asks Groups laid out: what each field holds, and the bytes the model sends it as *)
LaidSnapshotMdEntriesAsksGroups ==
    << [ value |-> [ blockLengthUint8           |-> Placed(1, 1),
                     snapshotMdEntriesAsksGroup |-> <<LaidSnapshotMdEntriesAsksGroup[1].value, LaidSnapshotMdEntriesAsksGroup[1].value>> ],
         sent  |-> Placed(1, 1) \o <<2, 0>> \o LaidSnapshotMdEntriesAsksGroup[1].sent \o LaidSnapshotMdEntriesAsksGroup[1].sent ] >>

(* Snapshot Md Entries Asks Groups writes every byte where the model places it, and reads it from there *)
LayoutSnapshotMdEntriesAsksGroups ==
    \A at \in DOMAIN LaidSnapshotMdEntriesAsksGroups :
        LET laid == LaidSnapshotMdEntriesAsksGroups[at]
            read == DecodeSnapshotMdEntriesAsksGroups(laid.sent)
        IN  /\ EncodeSnapshotMdEntriesAsksGroups(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Symbol laid out: what each field holds, and the bytes the model sends it as *)
LaidSymbol16 ==
    << [ value |-> [ symbolData |-> Placed(2, 3) ],
         sent  |-> <<3>> \o Placed(2, 3) ] >>

(* Symbol writes every byte where the model places it, and reads it from there *)
LayoutSymbol16 ==
    \A at \in DOMAIN LaidSymbol16 :
        LET laid == LaidSymbol16[at]
            read == DecodeSymbol16(laid.sent)
        IN  /\ EncodeSymbol16(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Market Data Snapshot Message laid out: what each field holds, and the bytes the model sends it as *)
LaidMarketDataSnapshotMessage ==
    << [ value |-> [ lastBookUpdateIdOptional    |-> Placed(1, 8),
                     priceExponent               |-> Placed(9, 1),
                     qtyExponent                 |-> Placed(10, 1),
                     snapshotMdEntriesBidsGroups |-> LaidSnapshotMdEntriesBidsGroups[1].value,
                     snapshotMdEntriesAsksGroups |-> LaidSnapshotMdEntriesAsksGroups[1].value,
                     symbol                      |-> LaidSymbol16[1].value ],
         sent  |-> Placed(1, 10) \o LaidSnapshotMdEntriesBidsGroups[1].sent \o LaidSnapshotMdEntriesAsksGroups[1].sent \o LaidSymbol16[1].sent ] >>

(* Market Data Snapshot Message writes every byte where the model places it, and reads it from there *)
LayoutMarketDataSnapshotMessage ==
    \A at \in DOMAIN LaidMarketDataSnapshotMessage :
        LET laid == LaidMarketDataSnapshotMessage[at]
            read == DecodeMarketDataSnapshotMessage(laid.sent)
        IN  /\ EncodeMarketDataSnapshotMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Trade Md Entries Group laid out: what each field holds, and the bytes the model sends it as *)
LaidTradeMdEntriesGroup ==
    << [ value |-> [ tradeId       |-> Placed(1, 8),
                     mdEntryPx     |-> Placed(9, 8),
                     mdEntrySize   |-> Placed(17, 8),
                     aggressorSide |-> Placed(25, 1) ],
         sent  |-> Placed(1, 25) ] >>

(* Trade Md Entries Group writes every byte where the model places it, and reads it from there *)
LayoutTradeMdEntriesGroup ==
    \A at \in DOMAIN LaidTradeMdEntriesGroup :
        LET laid == LaidTradeMdEntriesGroup[at]
            read == DecodeTradeMdEntriesGroup(laid.sent)
        IN  /\ EncodeTradeMdEntriesGroup(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Trade Md Entries Groups laid out: what each field holds, and the bytes the model sends it as *)
LaidTradeMdEntriesGroups ==
    << [ value |-> [ blockLengthUint16   |-> Placed(1, 2),
                     tradeMdEntriesGroup |-> <<LaidTradeMdEntriesGroup[1].value, LaidTradeMdEntriesGroup[1].value>> ],
         sent  |-> Placed(1, 2) \o <<2, 0, 0, 0>> \o LaidTradeMdEntriesGroup[1].sent \o LaidTradeMdEntriesGroup[1].sent ] >>

(* Trade Md Entries Groups writes every byte where the model places it, and reads it from there *)
LayoutTradeMdEntriesGroups ==
    \A at \in DOMAIN LaidTradeMdEntriesGroups :
        LET laid == LaidTradeMdEntriesGroups[at]
            read == DecodeTradeMdEntriesGroups(laid.sent)
        IN  /\ EncodeTradeMdEntriesGroups(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Symbol laid out: what each field holds, and the bytes the model sends it as *)
LaidSymbol17 ==
    << [ value |-> [ symbolData |-> Placed(2, 3) ],
         sent  |-> <<3>> \o Placed(2, 3) ] >>

(* Symbol writes every byte where the model places it, and reads it from there *)
LayoutSymbol17 ==
    \A at \in DOMAIN LaidSymbol17 :
        LET laid == LaidSymbol17[at]
            read == DecodeSymbol17(laid.sent)
        IN  /\ EncodeSymbol17(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Market Data Incremental Trade Message laid out: what each field holds, and the bytes the model sends it as *)
LaidMarketDataIncrementalTradeMessage ==
    << [ value |-> [ transactTime         |-> Placed(1, 8),
                     priceExponent        |-> Placed(9, 1),
                     qtyExponent          |-> Placed(10, 1),
                     tradeMdEntriesGroups |-> LaidTradeMdEntriesGroups[1].value,
                     symbol               |-> LaidSymbol17[1].value ],
         sent  |-> Placed(1, 10) \o LaidTradeMdEntriesGroups[1].sent \o LaidSymbol17[1].sent ] >>

(* Market Data Incremental Trade Message writes every byte where the model places it, and reads it from there *)
LayoutMarketDataIncrementalTradeMessage ==
    \A at \in DOMAIN LaidMarketDataIncrementalTradeMessage :
        LET laid == LaidMarketDataIncrementalTradeMessage[at]
            read == DecodeMarketDataIncrementalTradeMessage(laid.sent)
        IN  /\ EncodeMarketDataIncrementalTradeMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Book Ticker Md Entries Bids Group laid out: what each field holds, and the bytes the model sends it as *)
LaidBookTickerMdEntriesBidsGroup ==
    << [ value |-> [ mdEntryPx           |-> Placed(1, 8),
                     mdEntrySizeOptional |-> Placed(9, 8) ],
         sent  |-> Placed(1, 16) ] >>

(* Book Ticker Md Entries Bids Group writes every byte where the model places it, and reads it from there *)
LayoutBookTickerMdEntriesBidsGroup ==
    \A at \in DOMAIN LaidBookTickerMdEntriesBidsGroup :
        LET laid == LaidBookTickerMdEntriesBidsGroup[at]
            read == DecodeBookTickerMdEntriesBidsGroup(laid.sent)
        IN  /\ EncodeBookTickerMdEntriesBidsGroup(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Book Ticker Md Entries Bids Groups laid out: what each field holds, and the bytes the model sends it as *)
LaidBookTickerMdEntriesBidsGroups ==
    << [ value |-> [ blockLengthUint8             |-> Placed(1, 1),
                     bookTickerMdEntriesBidsGroup |-> <<LaidBookTickerMdEntriesBidsGroup[1].value, LaidBookTickerMdEntriesBidsGroup[1].value>> ],
         sent  |-> Placed(1, 1) \o <<2>> \o LaidBookTickerMdEntriesBidsGroup[1].sent \o LaidBookTickerMdEntriesBidsGroup[1].sent ] >>

(* Book Ticker Md Entries Bids Groups writes every byte where the model places it, and reads it from there *)
LayoutBookTickerMdEntriesBidsGroups ==
    \A at \in DOMAIN LaidBookTickerMdEntriesBidsGroups :
        LET laid == LaidBookTickerMdEntriesBidsGroups[at]
            read == DecodeBookTickerMdEntriesBidsGroups(laid.sent)
        IN  /\ EncodeBookTickerMdEntriesBidsGroups(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Book Ticker Md Entries Asks Group laid out: what each field holds, and the bytes the model sends it as *)
LaidBookTickerMdEntriesAsksGroup ==
    << [ value |-> [ mdEntryPx           |-> Placed(1, 8),
                     mdEntrySizeOptional |-> Placed(9, 8) ],
         sent  |-> Placed(1, 16) ] >>

(* Book Ticker Md Entries Asks Group writes every byte where the model places it, and reads it from there *)
LayoutBookTickerMdEntriesAsksGroup ==
    \A at \in DOMAIN LaidBookTickerMdEntriesAsksGroup :
        LET laid == LaidBookTickerMdEntriesAsksGroup[at]
            read == DecodeBookTickerMdEntriesAsksGroup(laid.sent)
        IN  /\ EncodeBookTickerMdEntriesAsksGroup(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Book Ticker Md Entries Asks Groups laid out: what each field holds, and the bytes the model sends it as *)
LaidBookTickerMdEntriesAsksGroups ==
    << [ value |-> [ blockLengthUint8             |-> Placed(1, 1),
                     bookTickerMdEntriesAsksGroup |-> <<LaidBookTickerMdEntriesAsksGroup[1].value, LaidBookTickerMdEntriesAsksGroup[1].value>> ],
         sent  |-> Placed(1, 1) \o <<2>> \o LaidBookTickerMdEntriesAsksGroup[1].sent \o LaidBookTickerMdEntriesAsksGroup[1].sent ] >>

(* Book Ticker Md Entries Asks Groups writes every byte where the model places it, and reads it from there *)
LayoutBookTickerMdEntriesAsksGroups ==
    \A at \in DOMAIN LaidBookTickerMdEntriesAsksGroups :
        LET laid == LaidBookTickerMdEntriesAsksGroups[at]
            read == DecodeBookTickerMdEntriesAsksGroups(laid.sent)
        IN  /\ EncodeBookTickerMdEntriesAsksGroups(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Symbol laid out: what each field holds, and the bytes the model sends it as *)
LaidSymbol18 ==
    << [ value |-> [ symbolData |-> Placed(2, 3) ],
         sent  |-> <<3>> \o Placed(2, 3) ] >>

(* Symbol writes every byte where the model places it, and reads it from there *)
LayoutSymbol18 ==
    \A at \in DOMAIN LaidSymbol18 :
        LET laid == LaidSymbol18[at]
            read == DecodeSymbol18(laid.sent)
        IN  /\ EncodeSymbol18(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Market Data Incremental Book Ticker Message laid out: what each field holds, and the bytes the model sends it as *)
LaidMarketDataIncrementalBookTickerMessage ==
    << [ value |-> [ lastBookUpdateId              |-> Placed(1, 8),
                     priceExponent                 |-> Placed(9, 1),
                     qtyExponent                   |-> Placed(10, 1),
                     bookTickerMdEntriesBidsGroups |-> LaidBookTickerMdEntriesBidsGroups[1].value,
                     bookTickerMdEntriesAsksGroups |-> LaidBookTickerMdEntriesAsksGroups[1].value,
                     symbol                        |-> LaidSymbol18[1].value ],
         sent  |-> Placed(1, 10) \o LaidBookTickerMdEntriesBidsGroups[1].sent \o LaidBookTickerMdEntriesAsksGroups[1].sent \o LaidSymbol18[1].sent ] >>

(* Market Data Incremental Book Ticker Message writes every byte where the model places it, and reads it from there *)
LayoutMarketDataIncrementalBookTickerMessage ==
    \A at \in DOMAIN LaidMarketDataIncrementalBookTickerMessage :
        LET laid == LaidMarketDataIncrementalBookTickerMessage[at]
            read == DecodeMarketDataIncrementalBookTickerMessage(laid.sent)
        IN  /\ EncodeMarketDataIncrementalBookTickerMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Depth Md Entries Bids Group laid out: what each field holds, and the bytes the model sends it as *)
LaidDepthMdEntriesBidsGroup ==
    << [ value |-> [ mdEntryPx           |-> Placed(1, 8),
                     mdEntrySizeOptional |-> Placed(9, 8) ],
         sent  |-> Placed(1, 16) ] >>

(* Depth Md Entries Bids Group writes every byte where the model places it, and reads it from there *)
LayoutDepthMdEntriesBidsGroup ==
    \A at \in DOMAIN LaidDepthMdEntriesBidsGroup :
        LET laid == LaidDepthMdEntriesBidsGroup[at]
            read == DecodeDepthMdEntriesBidsGroup(laid.sent)
        IN  /\ EncodeDepthMdEntriesBidsGroup(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Depth Md Entries Bids Groups laid out: what each field holds, and the bytes the model sends it as *)
LaidDepthMdEntriesBidsGroups ==
    << [ value |-> [ blockLengthUint8        |-> Placed(1, 1),
                     depthMdEntriesBidsGroup |-> <<LaidDepthMdEntriesBidsGroup[1].value, LaidDepthMdEntriesBidsGroup[1].value>> ],
         sent  |-> Placed(1, 1) \o <<2, 0>> \o LaidDepthMdEntriesBidsGroup[1].sent \o LaidDepthMdEntriesBidsGroup[1].sent ] >>

(* Depth Md Entries Bids Groups writes every byte where the model places it, and reads it from there *)
LayoutDepthMdEntriesBidsGroups ==
    \A at \in DOMAIN LaidDepthMdEntriesBidsGroups :
        LET laid == LaidDepthMdEntriesBidsGroups[at]
            read == DecodeDepthMdEntriesBidsGroups(laid.sent)
        IN  /\ EncodeDepthMdEntriesBidsGroups(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Depth Md Entries Asks Group laid out: what each field holds, and the bytes the model sends it as *)
LaidDepthMdEntriesAsksGroup ==
    << [ value |-> [ mdEntryPx           |-> Placed(1, 8),
                     mdEntrySizeOptional |-> Placed(9, 8) ],
         sent  |-> Placed(1, 16) ] >>

(* Depth Md Entries Asks Group writes every byte where the model places it, and reads it from there *)
LayoutDepthMdEntriesAsksGroup ==
    \A at \in DOMAIN LaidDepthMdEntriesAsksGroup :
        LET laid == LaidDepthMdEntriesAsksGroup[at]
            read == DecodeDepthMdEntriesAsksGroup(laid.sent)
        IN  /\ EncodeDepthMdEntriesAsksGroup(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Depth Md Entries Asks Groups laid out: what each field holds, and the bytes the model sends it as *)
LaidDepthMdEntriesAsksGroups ==
    << [ value |-> [ blockLengthUint8        |-> Placed(1, 1),
                     depthMdEntriesAsksGroup |-> <<LaidDepthMdEntriesAsksGroup[1].value, LaidDepthMdEntriesAsksGroup[1].value>> ],
         sent  |-> Placed(1, 1) \o <<2, 0>> \o LaidDepthMdEntriesAsksGroup[1].sent \o LaidDepthMdEntriesAsksGroup[1].sent ] >>

(* Depth Md Entries Asks Groups writes every byte where the model places it, and reads it from there *)
LayoutDepthMdEntriesAsksGroups ==
    \A at \in DOMAIN LaidDepthMdEntriesAsksGroups :
        LET laid == LaidDepthMdEntriesAsksGroups[at]
            read == DecodeDepthMdEntriesAsksGroups(laid.sent)
        IN  /\ EncodeDepthMdEntriesAsksGroups(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Symbol laid out: what each field holds, and the bytes the model sends it as *)
LaidSymbol19 ==
    << [ value |-> [ symbolData |-> Placed(2, 3) ],
         sent  |-> <<3>> \o Placed(2, 3) ] >>

(* Symbol writes every byte where the model places it, and reads it from there *)
LayoutSymbol19 ==
    \A at \in DOMAIN LaidSymbol19 :
        LET laid == LaidSymbol19[at]
            read == DecodeSymbol19(laid.sent)
        IN  /\ EncodeSymbol19(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Market Data Incremental Depth Message laid out: what each field holds, and the bytes the model sends it as *)
LaidMarketDataIncrementalDepthMessage ==
    << [ value |-> [ firstBookUpdateId        |-> Placed(1, 8),
                     lastBookUpdateId         |-> Placed(9, 8),
                     priceExponent            |-> Placed(17, 1),
                     qtyExponent              |-> Placed(18, 1),
                     depthMdEntriesBidsGroups |-> LaidDepthMdEntriesBidsGroups[1].value,
                     depthMdEntriesAsksGroups |-> LaidDepthMdEntriesAsksGroups[1].value,
                     symbol                   |-> LaidSymbol19[1].value ],
         sent  |-> Placed(1, 18) \o LaidDepthMdEntriesBidsGroups[1].sent \o LaidDepthMdEntriesAsksGroups[1].sent \o LaidSymbol19[1].sent ] >>

(* Market Data Incremental Depth Message writes every byte where the model places it, and reads it from there *)
LayoutMarketDataIncrementalDepthMessage ==
    \A at \in DOMAIN LaidMarketDataIncrementalDepthMessage :
        LET laid == LaidMarketDataIncrementalDepthMessage[at]
            read == DecodeMarketDataIncrementalDepthMessage(laid.sent)
        IN  /\ EncodeMarketDataIncrementalDepthMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Headline laid out: what each field holds, and the bytes the model sends it as *)
LaidHeadline ==
    << [ value |-> [ headlineData |-> Placed(3, 3) ],
         sent  |-> <<3, 0>> \o Placed(3, 3) ] >>

(* Headline writes every byte where the model places it, and reads it from there *)
LayoutHeadline ==
    \A at \in DOMAIN LaidHeadline :
        LET laid == LaidHeadline[at]
            read == DecodeHeadline(laid.sent)
        IN  /\ EncodeHeadline(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* News Message laid out: what each field holds, and the bytes the model sends it as *)
LaidNewsMessage ==
    << [ value |-> [ headline |-> LaidHeadline[1].value ],
         sent  |-> LaidHeadline[1].sent ] >>

(* News Message writes every byte where the model places it, and reads it from there *)
LayoutNewsMessage ==
    \A at \in DOMAIN LaidNewsMessage :
        LET laid == LaidNewsMessage[at]
            read == DecodeNewsMessage(laid.sent)
        IN  /\ EncodeNewsMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Message laid out: what each field holds, and the bytes the model sends it as *)
LaidMessage ==
    LET first ==
            [ encodingType |-> Placed(5, 2),
              blockLength  |-> Placed(7, 2),
              schemaId     |-> Placed(11, 2),
              version      |-> Placed(13, 2),
              seqNum       |-> Placed(15, 4),
              sendingTime  |-> Placed(19, 8),
              payload      |-> [tag |-> HeartbeatMessageCode, body |-> LaidHeartbeatMessage[1].value] ]
    IN
    << [ value |-> first,
         sent  |-> <<30, 0, 0, 0>> \o Placed(5, 4) \o <<33, 78>> \o Placed(11, 16) \o LaidHeartbeatMessage[1].sent ],
       [ value |-> [first EXCEPT !.payload = [tag |-> TestRequestMessageCode, body |-> LaidTestRequestMessage[1].value]],
         sent  |-> <<30, 0, 0, 0>> \o Placed(5, 4) \o <<34, 78>> \o Placed(11, 16) \o LaidTestRequestMessage[1].sent ],
       [ value |-> [first EXCEPT !.payload = [tag |-> RejectMessageCode, body |-> LaidRejectMessage[1].value]],
         sent  |-> <<48, 0, 0, 0>> \o Placed(5, 4) \o <<35, 78>> \o Placed(11, 16) \o LaidRejectMessage[1].sent ],
       [ value |-> [first EXCEPT !.payload = [tag |-> LogoutMessageCode, body |-> LaidLogoutMessage[1].value]],
         sent  |-> <<31, 0, 0, 0>> \o Placed(5, 4) \o <<36, 78>> \o Placed(11, 16) \o LaidLogoutMessage[1].sent ],
       [ value |-> [first EXCEPT !.payload = [tag |-> ExecutionReportAckMessageCode, body |-> LaidExecutionReportAckMessage[1].value]],
         sent  |-> <<70, 0, 0, 0>> \o Placed(5, 4) \o <<198, 0>> \o Placed(11, 16) \o LaidExecutionReportAckMessage[1].sent ],
       [ value |-> [first EXCEPT !.payload = [tag |-> ExecutionReportMessageCode, body |-> LaidExecutionReportMessage[1].value]],
         sent  |-> <<116, 1, 0, 0>> \o Placed(5, 4) \o <<98, 0>> \o Placed(11, 16) \o LaidExecutionReportMessage[1].sent ],
       [ value |-> [first EXCEPT !.payload = [tag |-> OrderCancelRejectMessageCode, body |-> LaidOrderCancelRejectMessage[1].value]],
         sent  |-> <<69, 0, 0, 0>> \o Placed(5, 4) \o <<96, 0>> \o Placed(11, 16) \o LaidOrderCancelRejectMessage[1].sent ],
       [ value |-> [first EXCEPT !.payload = [tag |-> OrderCancelRequestAndNewOrderSingleMessageCode, body |-> LaidOrderCancelRequestAndNewOrderSingleMessage[1].value]],
         sent  |-> <<136, 0, 0, 0>> \o Placed(5, 4) \o <<97, 0>> \o Placed(11, 16) \o LaidOrderCancelRequestAndNewOrderSingleMessage[1].sent ],
       [ value |-> [first EXCEPT !.payload = [tag |-> LogonMessageCode, body |-> LaidLogonMessage[1].value]],
         sent  |-> <<58, 0, 0, 0>> \o Placed(5, 4) \o <<40, 78>> \o Placed(11, 16) \o LaidLogonMessage[1].sent ],
       [ value |-> [first EXCEPT !.payload = [tag |-> LogonAckMessageCode, body |-> LaidLogonAckMessage[1].value]],
         sent  |-> <<36, 0, 0, 0>> \o Placed(5, 4) \o <<41, 78>> \o Placed(11, 16) \o LaidLogonAckMessage[1].sent ],
       [ value |-> [first EXCEPT !.payload = [tag |-> NewOrderSingleMessageCode, body |-> LaidNewOrderSingleMessage[1].value]],
         sent  |-> <<118, 0, 0, 0>> \o Placed(5, 4) \o <<99, 0>> \o Placed(11, 16) \o LaidNewOrderSingleMessage[1].sent ],
       [ value |-> [first EXCEPT !.payload = [tag |-> NewOrderListMessageCode, body |-> LaidNewOrderListMessage[1].value]],
         sent  |-> <<233, 0, 0, 0>> \o Placed(5, 4) \o <<100, 0>> \o Placed(11, 16) \o LaidNewOrderListMessage[1].sent ],
       [ value |-> [first EXCEPT !.payload = [tag |-> OrderCancelRequestMessageCode, body |-> LaidOrderCancelRequestMessage[1].value]],
         sent  |-> <<59, 0, 0, 0>> \o Placed(5, 4) \o <<101, 0>> \o Placed(11, 16) \o LaidOrderCancelRequestMessage[1].sent ],
       [ value |-> [first EXCEPT !.payload = [tag |-> ListStatusMessageCode, body |-> LaidListStatusMessage[1].value]],
         sent  |-> <<124, 0, 0, 0>> \o Placed(5, 4) \o <<102, 0>> \o Placed(11, 16) \o LaidListStatusMessage[1].sent ],
       [ value |-> [first EXCEPT !.payload = [tag |-> OrderMassCancelRequestMessageCode, body |-> LaidOrderMassCancelRequestMessage[1].value]],
         sent  |-> <<35, 0, 0, 0>> \o Placed(5, 4) \o <<103, 0>> \o Placed(11, 16) \o LaidOrderMassCancelRequestMessage[1].sent ],
       [ value |-> [first EXCEPT !.payload = [tag |-> OrderMassCancelReportMessageCode, body |-> LaidOrderMassCancelReportMessage[1].value]],
         sent  |-> <<54, 0, 0, 0>> \o Placed(5, 4) \o <<104, 0>> \o Placed(11, 16) \o LaidOrderMassCancelReportMessage[1].sent ],
       [ value |-> [first EXCEPT !.payload = [tag |-> OrderAmendKeepPriorityRequestMessageCode, body |-> LaidOrderAmendKeepPriorityRequestMessage[1].value]],
         sent  |-> <<55, 0, 0, 0>> \o Placed(5, 4) \o <<105, 0>> \o Placed(11, 16) \o LaidOrderAmendKeepPriorityRequestMessage[1].sent ],
       [ value |-> [first EXCEPT !.payload = [tag |-> OrderAmendRejectMessageCode, body |-> LaidOrderAmendRejectMessage[1].value]],
         sent  |-> <<64, 0, 0, 0>> \o Placed(5, 4) \o <<106, 0>> \o Placed(11, 16) \o LaidOrderAmendRejectMessage[1].sent ],
       [ value |-> [first EXCEPT !.payload = [tag |-> LimitQueryMessageCode, body |-> LaidLimitQueryMessage[1].value]],
         sent  |-> <<30, 0, 0, 0>> \o Placed(5, 4) \o <<120, 0>> \o Placed(11, 16) \o LaidLimitQueryMessage[1].sent ],
       [ value |-> [first EXCEPT !.payload = [tag |-> LimitResponseMessageCode, body |-> LaidLimitResponseMessage[1].value]],
         sent  |-> <<76, 0, 0, 0>> \o Placed(5, 4) \o <<121, 0>> \o Placed(11, 16) \o LaidLimitResponseMessage[1].sent ],
       [ value |-> [first EXCEPT !.payload = [tag |-> InstrumentListRequestMessageCode, body |-> LaidInstrumentListRequestMessage[1].value]],
         sent  |-> <<35, 0, 0, 0>> \o Placed(5, 4) \o <<200, 0>> \o Placed(11, 16) \o LaidInstrumentListRequestMessage[1].sent ],
       [ value |-> [first EXCEPT !.payload = [tag |-> InstrumentListMessageCode, body |-> LaidInstrumentListMessage[1].value]],
         sent  |-> <<198, 0, 0, 0>> \o Placed(5, 4) \o <<201, 0>> \o Placed(11, 16) \o LaidInstrumentListMessage[1].sent ],
       [ value |-> [first EXCEPT !.payload = [tag |-> MarketDataRequestMessageCode, body |-> LaidMarketDataRequestMessage[1].value]],
         sent  |-> <<50, 0, 0, 0>> \o Placed(5, 4) \o <<202, 0>> \o Placed(11, 16) \o LaidMarketDataRequestMessage[1].sent ],
       [ value |-> [first EXCEPT !.payload = [tag |-> MarketDataRequestRejectMessageCode, body |-> LaidMarketDataRequestRejectMessage[1].value]],
         sent  |-> <<40, 0, 0, 0>> \o Placed(5, 4) \o <<203, 0>> \o Placed(11, 16) \o LaidMarketDataRequestRejectMessage[1].sent ],
       [ value |-> [first EXCEPT !.payload = [tag |-> MarketDataSnapshotMessageCode, body |-> LaidMarketDataSnapshotMessage[1].value]],
         sent  |-> <<110, 0, 0, 0>> \o Placed(5, 4) \o <<204, 0>> \o Placed(11, 16) \o LaidMarketDataSnapshotMessage[1].sent ],
       [ value |-> [first EXCEPT !.payload = [tag |-> MarketDataIncrementalTradeMessageCode, body |-> LaidMarketDataIncrementalTradeMessage[1].value]],
         sent  |-> <<96, 0, 0, 0>> \o Placed(5, 4) \o <<205, 0>> \o Placed(11, 16) \o LaidMarketDataIncrementalTradeMessage[1].sent ],
       [ value |-> [first EXCEPT !.payload = [tag |-> MarketDataIncrementalBookTickerMessageCode, body |-> LaidMarketDataIncrementalBookTickerMessage[1].value]],
         sent  |-> <<108, 0, 0, 0>> \o Placed(5, 4) \o <<206, 0>> \o Placed(11, 16) \o LaidMarketDataIncrementalBookTickerMessage[1].sent ],
       [ value |-> [first EXCEPT !.payload = [tag |-> MarketDataIncrementalDepthMessageCode, body |-> LaidMarketDataIncrementalDepthMessage[1].value]],
         sent  |-> <<118, 0, 0, 0>> \o Placed(5, 4) \o <<207, 0>> \o Placed(11, 16) \o LaidMarketDataIncrementalDepthMessage[1].sent ],
       [ value |-> [first EXCEPT !.payload = [tag |-> NewsMessageCode, body |-> LaidNewsMessage[1].value]],
         sent  |-> <<31, 0, 0, 0>> \o Placed(5, 4) \o <<132, 78>> \o Placed(11, 16) \o LaidNewsMessage[1].sent ] >>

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

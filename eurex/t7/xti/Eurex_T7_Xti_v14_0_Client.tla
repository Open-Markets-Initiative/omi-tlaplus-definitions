--------------------- MODULE Eurex_T7_Xti_v14_0_Client ---------------------
(***************************************************************************)
(* Eurex Exchange Cash Enhanced Trading Interface v14.0                    *)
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
(* Note: Approve Tes Trade Request fills what is left of the frame Body    *)
(* Len states, which is what it is read from.                              *)
(*                                                                         *)
(* Note: Cross Request fills what is left of the frame Body Len states,    *)
(* which is what it is read from.                                          *)
(*                                                                         *)
(* Note: Delete All Order Request fills what is left of the frame Body Len *)
(* states, which is what it is read from.                                  *)
(*                                                                         *)
(* Note: Delete All Quote Request fills what is left of the frame Body Len *)
(* states, which is what it is read from.                                  *)
(*                                                                         *)
(* Note: Delete Order Single Request fills what is left of the frame Body  *)
(* Len states, which is what it is read from.                              *)
(*                                                                         *)
(* Note: Delete Tes Trade Request fills what is left of the frame Body Len *)
(* states, which is what it is read from.                                  *)
(*                                                                         *)
(* Note: Enter Tes Trade Request fills what is left of the frame Body Len  *)
(* states, which is what it is read from.                                  *)
(*                                                                         *)
(* Note: Heartbeat fills what is left of the frame Body Len states, which  *)
(* is what it is read from.                                                *)
(*                                                                         *)
(* Note: Inquire Enrichment Rule Id List Request fills what is left of the *)
(* frame Body Len states, which is what it is read from.                   *)
(*                                                                         *)
(* Note: Inquire Pre Trade Risk Limits Request fills what is left of the   *)
(* frame Body Len states, which is what it is read from.                   *)
(*                                                                         *)
(* Note: Inquire Session List Request fills what is left of the frame Body *)
(* Len states, which is what it is read from.                              *)
(*                                                                         *)
(* Note: Inquire User Request fills what is left of the frame Body Len     *)
(* states, which is what it is read from.                                  *)
(*                                                                         *)
(* Note: Issuer Security State Change Request fills what is left of the    *)
(* frame Body Len states, which is what it is read from.                   *)
(*                                                                         *)
(* Note: Logon Request fills what is left of the frame Body Len states,    *)
(* which is what it is read from.                                          *)
(*                                                                         *)
(* Note: Logon Request Encrypted fills what is left of the frame Body Len  *)
(* states, which is what it is read from.                                  *)
(*                                                                         *)
(* Note: Logout Request fills what is left of the frame Body Len states,   *)
(* which is what it is read from.                                          *)
(*                                                                         *)
(* Note: Mass Quote Request fills what is left of the frame Body Len       *)
(* states, which is what it is read from.                                  *)
(*                                                                         *)
(* Note: Modify Order Request fills what is left of the frame Body Len     *)
(* states, which is what it is read from.                                  *)
(*                                                                         *)
(* Note: Modify Order Short Request fills what is left of the frame Body   *)
(* Len states, which is what it is read from.                              *)
(*                                                                         *)
(* Note: Modify Order Single Request fills what is left of the frame Body  *)
(* Len states, which is what it is read from.                              *)
(*                                                                         *)
(* Note: Modify Order Single Short Request fills what is left of the frame *)
(* Body Len states, which is what it is read from.                         *)
(*                                                                         *)
(* Note: Modify Tes Trade Request fills what is left of the frame Body Len *)
(* states, which is what it is read from.                                  *)
(*                                                                         *)
(* Note: New Order Request fills what is left of the frame Body Len        *)
(* states, which is what it is read from.                                  *)
(*                                                                         *)
(* Note: New Order Short Request fills what is left of the frame Body Len  *)
(* states, which is what it is read from.                                  *)
(*                                                                         *)
(* Note: New Order Single Request fills what is left of the frame Body Len *)
(* states, which is what it is read from.                                  *)
(*                                                                         *)
(* Note: New Order Single Short Request fills what is left of the frame    *)
(* Body Len states, which is what it is read from.                         *)
(*                                                                         *)
(* Note: Otc Upload Request fills what is left of the frame Body Len       *)
(* states, which is what it is read from.                                  *)
(*                                                                         *)
(* Note: Ping Request fills what is left of the frame Body Len states,     *)
(* which is what it is read from.                                          *)
(*                                                                         *)
(* Note: Pre Trade Risk Limits Definition Request fills what is left of    *)
(* the frame Body Len states, which is what it is read from.               *)
(*                                                                         *)
(* Note: Quote Activation Request fills what is left of the frame Body Len *)
(* states, which is what it is read from.                                  *)
(*                                                                         *)
(* Note: Rfq Request fills what is left of the frame Body Len states,      *)
(* which is what it is read from.                                          *)
(*                                                                         *)
(* Note: Retransmit Me Message Request fills what is left of the frame     *)
(* Body Len states, which is what it is read from.                         *)
(*                                                                         *)
(* Note: Retransmit Request fills what is left of the frame Body Len       *)
(* states, which is what it is read from.                                  *)
(*                                                                         *)
(* Note: Reverse Tes Trade Request fills what is left of the frame Body    *)
(* Len states, which is what it is read from.                              *)
(*                                                                         *)
(* Note: Single Quote Request fills what is left of the frame Body Len     *)
(* states, which is what it is read from.                                  *)
(*                                                                         *)
(* Note: Specialist Rfq Reject Request fills what is left of the frame     *)
(* Body Len states, which is what it is read from.                         *)
(*                                                                         *)
(* Note: Specialist Rfq Reply Request fills what is left of the frame Body *)
(* Len states, which is what it is read from.                              *)
(*                                                                         *)
(* Note: Specialist Security State Change Request fills what is left of    *)
(* the frame Body Len states, which is what it is read from.               *)
(*                                                                         *)
(* Note: Subscribe Request fills what is left of the frame Body Len        *)
(* states, which is what it is read from.                                  *)
(*                                                                         *)
(* Note: Unsubscribe Request fills what is left of the frame Body Len      *)
(* states, which is what it is read from.                                  *)
(*                                                                         *)
(* Note: User Login Request fills what is left of the frame Body Len       *)
(* states, which is what it is read from.                                  *)
(*                                                                         *)
(* Note: User Login Request Encrypted fills what is left of the frame Body *)
(* Len states, which is what it is read from.                              *)
(*                                                                         *)
(* Note: User Logout Request fills what is left of the frame Body Len      *)
(* states, which is what it is read from.                                  *)
(*                                                                         *)
(* Note: Xetra En Light Delete All Quote Request fills what is left of the *)
(* frame Body Len states, which is what it is read from.                   *)
(*                                                                         *)
(* Note: Xetra En Light Enter Quote Request fills what is left of the      *)
(* frame Body Len states, which is what it is read from.                   *)
(*                                                                         *)
(* Note: Xetra En Light Hit Quote Request fills what is left of the frame  *)
(* Body Len states, which is what it is read from.                         *)
(*                                                                         *)
(* Note: Xetra En Light Open Negotiation Request fills what is left of the *)
(* frame Body Len states, which is what it is read from.                   *)
(*                                                                         *)
(* Note: Xetra En Light Quote Snapshot Request fills what is left of the   *)
(* frame Body Len states, which is what it is read from.                   *)
(*                                                                         *)
(* Note: Xetra En Light Quoting Status Request fills what is left of the   *)
(* frame Body Len states, which is what it is read from.                   *)
(*                                                                         *)
(* Note: Xetra En Light Update Negotiation Request fills what is left of   *)
(* the frame Body Len states, which is what it is read from.               *)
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
(* Request Header Comp: 8 bytes                                            *)
(***************************************************************************)

RequestHeaderComp ==
    [ msgSeqNum   : Sample(4),
      senderSubId : Sample(4) ]

EncodeRequestHeaderComp(message) ==
    message.msgSeqNum
        \o message.senderSubId

DecodeRequestHeaderComp(bytes) ==
    LET msgSeqNum == ReadBytes(bytes, 4) IN IF ~msgSeqNum.ok THEN Fail ELSE
    LET senderSubId == ReadBytes(msgSeqNum.rest, 4) IN IF ~senderSubId.ok THEN Fail ELSE
    Ok([ msgSeqNum   |-> msgSeqNum.value,
         senderSubId |-> senderSubId.value ], senderSubId.rest)

ZeroRequestHeaderComp ==
    [ msgSeqNum   |-> [i \in 1 .. 4 |-> 0],
      senderSubId |-> [i \in 1 .. 4 |-> 0] ]

(* Request Header Comp at zero, then each field in turn at the values it is checked at *)
CheckedRequestHeaderComp ==
    { ZeroRequestHeaderComp }
        \cup { [ZeroRequestHeaderComp EXCEPT !.msgSeqNum = one] : one \in Sample(4) }
        \cup { [ZeroRequestHeaderComp EXCEPT !.senderSubId = one] : one \in Sample(4) }

(***************************************************************************)
(* Approve Tes Trade Request: 154 bytes                                    *)
(***************************************************************************)

ApproveTesTradeRequest ==
    [ networkMsgId                            : Sample(8),
      pad2                                    : Sample(2),
      requestHeaderComp                       : RequestHeaderComp,
      partyIdClientId                         : Sample(8),
      partyIdInvestmentDecisionMaker          : Sample(8),
      executingTrader                         : Sample(8),
      allocQty                                : Sample(8),
      packageId                               : Sample(4),
      allocId                                 : Sample(4),
      tesExecId                               : Sample(4),
      marketSegmentId                         : Sample(4),
      trdType                                 : Sample(2),
      tradingCapacity                         : Sample(1),
      tradeReportType                         : Sample(1),
      side                                    : Sample(1),
      valueCheckTypeValue                     : Sample(1),
      valueCheckTypeQuantity                  : Sample(1),
      orderAttributeLiquidityProvision        : Sample(1),
      partyIdInvestmentDecisionMakerQualifier : Sample(1),
      executingTraderQualifier                : Sample(1),
      orderOrigination                        : Sample(1),
      tradeReportId                           : Sample(20),
      partyExecutingFirm                      : Sample(5),
      partyExecutingTrader                    : Sample(6),
      freeText1                               : Sample(12),
      freeText2                               : Sample(12),
      freeText4                               : Sample(16),
      pad6                                    : Sample(6) ]

EncodeApproveTesTradeRequest(message) ==
    message.networkMsgId
        \o message.pad2
        \o EncodeRequestHeaderComp(message.requestHeaderComp)
        \o message.partyIdClientId
        \o message.partyIdInvestmentDecisionMaker
        \o message.executingTrader
        \o message.allocQty
        \o message.packageId
        \o message.allocId
        \o message.tesExecId
        \o message.marketSegmentId
        \o message.trdType
        \o message.tradingCapacity
        \o message.tradeReportType
        \o message.side
        \o message.valueCheckTypeValue
        \o message.valueCheckTypeQuantity
        \o message.orderAttributeLiquidityProvision
        \o message.partyIdInvestmentDecisionMakerQualifier
        \o message.executingTraderQualifier
        \o message.orderOrigination
        \o message.tradeReportId
        \o message.partyExecutingFirm
        \o message.partyExecutingTrader
        \o message.freeText1
        \o message.freeText2
        \o message.freeText4
        \o message.pad6

DecodeApproveTesTradeRequest(bytes) ==
    LET networkMsgId == ReadBytes(bytes, 8) IN IF ~networkMsgId.ok THEN Fail ELSE
    LET pad2 == ReadBytes(networkMsgId.rest, 2) IN IF ~pad2.ok THEN Fail ELSE
    LET requestHeaderComp == DecodeRequestHeaderComp(pad2.rest) IN IF ~requestHeaderComp.ok THEN Fail ELSE
    LET partyIdClientId == ReadBytes(requestHeaderComp.rest, 8) IN IF ~partyIdClientId.ok THEN Fail ELSE
    LET partyIdInvestmentDecisionMaker == ReadBytes(partyIdClientId.rest, 8) IN IF ~partyIdInvestmentDecisionMaker.ok THEN Fail ELSE
    LET executingTrader == ReadBytes(partyIdInvestmentDecisionMaker.rest, 8) IN IF ~executingTrader.ok THEN Fail ELSE
    LET allocQty == ReadBytes(executingTrader.rest, 8) IN IF ~allocQty.ok THEN Fail ELSE
    LET packageId == ReadBytes(allocQty.rest, 4) IN IF ~packageId.ok THEN Fail ELSE
    LET allocId == ReadBytes(packageId.rest, 4) IN IF ~allocId.ok THEN Fail ELSE
    LET tesExecId == ReadBytes(allocId.rest, 4) IN IF ~tesExecId.ok THEN Fail ELSE
    LET marketSegmentId == ReadBytes(tesExecId.rest, 4) IN IF ~marketSegmentId.ok THEN Fail ELSE
    LET trdType == ReadBytes(marketSegmentId.rest, 2) IN IF ~trdType.ok THEN Fail ELSE
    LET tradingCapacity == ReadBytes(trdType.rest, 1) IN IF ~tradingCapacity.ok THEN Fail ELSE
    LET tradeReportType == ReadBytes(tradingCapacity.rest, 1) IN IF ~tradeReportType.ok THEN Fail ELSE
    LET side == ReadBytes(tradeReportType.rest, 1) IN IF ~side.ok THEN Fail ELSE
    LET valueCheckTypeValue == ReadBytes(side.rest, 1) IN IF ~valueCheckTypeValue.ok THEN Fail ELSE
    LET valueCheckTypeQuantity == ReadBytes(valueCheckTypeValue.rest, 1) IN IF ~valueCheckTypeQuantity.ok THEN Fail ELSE
    LET orderAttributeLiquidityProvision == ReadBytes(valueCheckTypeQuantity.rest, 1) IN IF ~orderAttributeLiquidityProvision.ok THEN Fail ELSE
    LET partyIdInvestmentDecisionMakerQualifier == ReadBytes(orderAttributeLiquidityProvision.rest, 1) IN IF ~partyIdInvestmentDecisionMakerQualifier.ok THEN Fail ELSE
    LET executingTraderQualifier == ReadBytes(partyIdInvestmentDecisionMakerQualifier.rest, 1) IN IF ~executingTraderQualifier.ok THEN Fail ELSE
    LET orderOrigination == ReadBytes(executingTraderQualifier.rest, 1) IN IF ~orderOrigination.ok THEN Fail ELSE
    LET tradeReportId == ReadBytes(orderOrigination.rest, 20) IN IF ~tradeReportId.ok THEN Fail ELSE
    LET partyExecutingFirm == ReadBytes(tradeReportId.rest, 5) IN IF ~partyExecutingFirm.ok THEN Fail ELSE
    LET partyExecutingTrader == ReadBytes(partyExecutingFirm.rest, 6) IN IF ~partyExecutingTrader.ok THEN Fail ELSE
    LET freeText1 == ReadBytes(partyExecutingTrader.rest, 12) IN IF ~freeText1.ok THEN Fail ELSE
    LET freeText2 == ReadBytes(freeText1.rest, 12) IN IF ~freeText2.ok THEN Fail ELSE
    LET freeText4 == ReadBytes(freeText2.rest, 16) IN IF ~freeText4.ok THEN Fail ELSE
    LET pad6 == ReadBytes(freeText4.rest, 6) IN IF ~pad6.ok THEN Fail ELSE
    Ok([ networkMsgId                            |-> networkMsgId.value,
         pad2                                    |-> pad2.value,
         requestHeaderComp                       |-> requestHeaderComp.value,
         partyIdClientId                         |-> partyIdClientId.value,
         partyIdInvestmentDecisionMaker          |-> partyIdInvestmentDecisionMaker.value,
         executingTrader                         |-> executingTrader.value,
         allocQty                                |-> allocQty.value,
         packageId                               |-> packageId.value,
         allocId                                 |-> allocId.value,
         tesExecId                               |-> tesExecId.value,
         marketSegmentId                         |-> marketSegmentId.value,
         trdType                                 |-> trdType.value,
         tradingCapacity                         |-> tradingCapacity.value,
         tradeReportType                         |-> tradeReportType.value,
         side                                    |-> side.value,
         valueCheckTypeValue                     |-> valueCheckTypeValue.value,
         valueCheckTypeQuantity                  |-> valueCheckTypeQuantity.value,
         orderAttributeLiquidityProvision        |-> orderAttributeLiquidityProvision.value,
         partyIdInvestmentDecisionMakerQualifier |-> partyIdInvestmentDecisionMakerQualifier.value,
         executingTraderQualifier                |-> executingTraderQualifier.value,
         orderOrigination                        |-> orderOrigination.value,
         tradeReportId                           |-> tradeReportId.value,
         partyExecutingFirm                      |-> partyExecutingFirm.value,
         partyExecutingTrader                    |-> partyExecutingTrader.value,
         freeText1                               |-> freeText1.value,
         freeText2                               |-> freeText2.value,
         freeText4                               |-> freeText4.value,
         pad6                                    |-> pad6.value ], pad6.rest)

ZeroApproveTesTradeRequest ==
    [ networkMsgId                            |-> [i \in 1 .. 8 |-> 0],
      pad2                                    |-> [i \in 1 .. 2 |-> 0],
      requestHeaderComp                       |-> ZeroRequestHeaderComp,
      partyIdClientId                         |-> [i \in 1 .. 8 |-> 0],
      partyIdInvestmentDecisionMaker          |-> [i \in 1 .. 8 |-> 0],
      executingTrader                         |-> [i \in 1 .. 8 |-> 0],
      allocQty                                |-> [i \in 1 .. 8 |-> 0],
      packageId                               |-> [i \in 1 .. 4 |-> 0],
      allocId                                 |-> [i \in 1 .. 4 |-> 0],
      tesExecId                               |-> [i \in 1 .. 4 |-> 0],
      marketSegmentId                         |-> [i \in 1 .. 4 |-> 0],
      trdType                                 |-> [i \in 1 .. 2 |-> 0],
      tradingCapacity                         |-> [i \in 1 .. 1 |-> 0],
      tradeReportType                         |-> [i \in 1 .. 1 |-> 0],
      side                                    |-> [i \in 1 .. 1 |-> 0],
      valueCheckTypeValue                     |-> [i \in 1 .. 1 |-> 0],
      valueCheckTypeQuantity                  |-> [i \in 1 .. 1 |-> 0],
      orderAttributeLiquidityProvision        |-> [i \in 1 .. 1 |-> 0],
      partyIdInvestmentDecisionMakerQualifier |-> [i \in 1 .. 1 |-> 0],
      executingTraderQualifier                |-> [i \in 1 .. 1 |-> 0],
      orderOrigination                        |-> [i \in 1 .. 1 |-> 0],
      tradeReportId                           |-> [i \in 1 .. 20 |-> 0],
      partyExecutingFirm                      |-> [i \in 1 .. 5 |-> 0],
      partyExecutingTrader                    |-> [i \in 1 .. 6 |-> 0],
      freeText1                               |-> [i \in 1 .. 12 |-> 0],
      freeText2                               |-> [i \in 1 .. 12 |-> 0],
      freeText4                               |-> [i \in 1 .. 16 |-> 0],
      pad6                                    |-> [i \in 1 .. 6 |-> 0] ]

(* Approve Tes Trade Request at zero, then each field in turn at the values it is checked at *)
CheckedApproveTesTradeRequest ==
    { ZeroApproveTesTradeRequest }
        \cup { [ZeroApproveTesTradeRequest EXCEPT !.networkMsgId = one] : one \in Sample(8) }
        \cup { [ZeroApproveTesTradeRequest EXCEPT !.pad2 = one] : one \in Sample(2) }
        \cup { [ZeroApproveTesTradeRequest EXCEPT !.requestHeaderComp = one] : one \in CheckedRequestHeaderComp }
        \cup { [ZeroApproveTesTradeRequest EXCEPT !.partyIdClientId = one] : one \in Sample(8) }
        \cup { [ZeroApproveTesTradeRequest EXCEPT !.partyIdInvestmentDecisionMaker = one] : one \in Sample(8) }
        \cup { [ZeroApproveTesTradeRequest EXCEPT !.executingTrader = one] : one \in Sample(8) }
        \cup { [ZeroApproveTesTradeRequest EXCEPT !.allocQty = one] : one \in Sample(8) }
        \cup { [ZeroApproveTesTradeRequest EXCEPT !.packageId = one] : one \in Sample(4) }
        \cup { [ZeroApproveTesTradeRequest EXCEPT !.allocId = one] : one \in Sample(4) }
        \cup { [ZeroApproveTesTradeRequest EXCEPT !.tesExecId = one] : one \in Sample(4) }
        \cup { [ZeroApproveTesTradeRequest EXCEPT !.marketSegmentId = one] : one \in Sample(4) }
        \cup { [ZeroApproveTesTradeRequest EXCEPT !.trdType = one] : one \in Sample(2) }
        \cup { [ZeroApproveTesTradeRequest EXCEPT !.tradingCapacity = one] : one \in Sample(1) }
        \cup { [ZeroApproveTesTradeRequest EXCEPT !.tradeReportType = one] : one \in Sample(1) }
        \cup { [ZeroApproveTesTradeRequest EXCEPT !.side = one] : one \in Sample(1) }
        \cup { [ZeroApproveTesTradeRequest EXCEPT !.valueCheckTypeValue = one] : one \in Sample(1) }
        \cup { [ZeroApproveTesTradeRequest EXCEPT !.valueCheckTypeQuantity = one] : one \in Sample(1) }
        \cup { [ZeroApproveTesTradeRequest EXCEPT !.orderAttributeLiquidityProvision = one] : one \in Sample(1) }
        \cup { [ZeroApproveTesTradeRequest EXCEPT !.partyIdInvestmentDecisionMakerQualifier = one] : one \in Sample(1) }
        \cup { [ZeroApproveTesTradeRequest EXCEPT !.executingTraderQualifier = one] : one \in Sample(1) }
        \cup { [ZeroApproveTesTradeRequest EXCEPT !.orderOrigination = one] : one \in Sample(1) }
        \cup { [ZeroApproveTesTradeRequest EXCEPT !.tradeReportId = one] : one \in Sample(20) }
        \cup { [ZeroApproveTesTradeRequest EXCEPT !.partyExecutingFirm = one] : one \in Sample(5) }
        \cup { [ZeroApproveTesTradeRequest EXCEPT !.partyExecutingTrader = one] : one \in Sample(6) }
        \cup { [ZeroApproveTesTradeRequest EXCEPT !.freeText1 = one] : one \in Sample(12) }
        \cup { [ZeroApproveTesTradeRequest EXCEPT !.freeText2 = one] : one \in Sample(12) }
        \cup { [ZeroApproveTesTradeRequest EXCEPT !.freeText4 = one] : one \in Sample(16) }
        \cup { [ZeroApproveTesTradeRequest EXCEPT !.pad6 = one] : one \in Sample(6) }

(***************************************************************************)
(* Request Header Comp: 8 bytes                                            *)
(***************************************************************************)

RequestHeaderComp2 ==
    [ msgSeqNum   : Sample(4),
      senderSubId : Sample(4) ]

EncodeRequestHeaderComp2(message) ==
    message.msgSeqNum
        \o message.senderSubId

DecodeRequestHeaderComp2(bytes) ==
    LET msgSeqNum == ReadBytes(bytes, 4) IN IF ~msgSeqNum.ok THEN Fail ELSE
    LET senderSubId == ReadBytes(msgSeqNum.rest, 4) IN IF ~senderSubId.ok THEN Fail ELSE
    Ok([ msgSeqNum   |-> msgSeqNum.value,
         senderSubId |-> senderSubId.value ], senderSubId.rest)

ZeroRequestHeaderComp2 ==
    [ msgSeqNum   |-> [i \in 1 .. 4 |-> 0],
      senderSubId |-> [i \in 1 .. 4 |-> 0] ]

(* Request Header Comp at zero, then each field in turn at the values it is checked at *)
CheckedRequestHeaderComp2 ==
    { ZeroRequestHeaderComp2 }
        \cup { [ZeroRequestHeaderComp2 EXCEPT !.msgSeqNum = one] : one \in Sample(4) }
        \cup { [ZeroRequestHeaderComp2 EXCEPT !.senderSubId = one] : one \in Sample(4) }

(***************************************************************************)
(* Cross Request: 42 bytes                                                 *)
(***************************************************************************)

CrossRequest ==
    [ networkMsgId      : Sample(8),
      pad2              : Sample(2),
      requestHeaderComp : RequestHeaderComp2,
      securityId        : Sample(8),
      orderQty          : Sample(8),
      marketSegmentId   : Sample(4),
      pad4              : Sample(4) ]

EncodeCrossRequest(message) ==
    message.networkMsgId
        \o message.pad2
        \o EncodeRequestHeaderComp2(message.requestHeaderComp)
        \o message.securityId
        \o message.orderQty
        \o message.marketSegmentId
        \o message.pad4

DecodeCrossRequest(bytes) ==
    LET networkMsgId == ReadBytes(bytes, 8) IN IF ~networkMsgId.ok THEN Fail ELSE
    LET pad2 == ReadBytes(networkMsgId.rest, 2) IN IF ~pad2.ok THEN Fail ELSE
    LET requestHeaderComp == DecodeRequestHeaderComp2(pad2.rest) IN IF ~requestHeaderComp.ok THEN Fail ELSE
    LET securityId == ReadBytes(requestHeaderComp.rest, 8) IN IF ~securityId.ok THEN Fail ELSE
    LET orderQty == ReadBytes(securityId.rest, 8) IN IF ~orderQty.ok THEN Fail ELSE
    LET marketSegmentId == ReadBytes(orderQty.rest, 4) IN IF ~marketSegmentId.ok THEN Fail ELSE
    LET pad4 == ReadBytes(marketSegmentId.rest, 4) IN IF ~pad4.ok THEN Fail ELSE
    Ok([ networkMsgId      |-> networkMsgId.value,
         pad2              |-> pad2.value,
         requestHeaderComp |-> requestHeaderComp.value,
         securityId        |-> securityId.value,
         orderQty          |-> orderQty.value,
         marketSegmentId   |-> marketSegmentId.value,
         pad4              |-> pad4.value ], pad4.rest)

ZeroCrossRequest ==
    [ networkMsgId      |-> [i \in 1 .. 8 |-> 0],
      pad2              |-> [i \in 1 .. 2 |-> 0],
      requestHeaderComp |-> ZeroRequestHeaderComp2,
      securityId        |-> [i \in 1 .. 8 |-> 0],
      orderQty          |-> [i \in 1 .. 8 |-> 0],
      marketSegmentId   |-> [i \in 1 .. 4 |-> 0],
      pad4              |-> [i \in 1 .. 4 |-> 0] ]

(* Cross Request at zero, then each field in turn at the values it is checked at *)
CheckedCrossRequest ==
    { ZeroCrossRequest }
        \cup { [ZeroCrossRequest EXCEPT !.networkMsgId = one] : one \in Sample(8) }
        \cup { [ZeroCrossRequest EXCEPT !.pad2 = one] : one \in Sample(2) }
        \cup { [ZeroCrossRequest EXCEPT !.requestHeaderComp = one] : one \in CheckedRequestHeaderComp2 }
        \cup { [ZeroCrossRequest EXCEPT !.securityId = one] : one \in Sample(8) }
        \cup { [ZeroCrossRequest EXCEPT !.orderQty = one] : one \in Sample(8) }
        \cup { [ZeroCrossRequest EXCEPT !.marketSegmentId = one] : one \in Sample(4) }
        \cup { [ZeroCrossRequest EXCEPT !.pad4 = one] : one \in Sample(4) }

(***************************************************************************)
(* Request Header Comp: 8 bytes                                            *)
(***************************************************************************)

RequestHeaderComp3 ==
    [ msgSeqNum   : Sample(4),
      senderSubId : Sample(4) ]

EncodeRequestHeaderComp3(message) ==
    message.msgSeqNum
        \o message.senderSubId

DecodeRequestHeaderComp3(bytes) ==
    LET msgSeqNum == ReadBytes(bytes, 4) IN IF ~msgSeqNum.ok THEN Fail ELSE
    LET senderSubId == ReadBytes(msgSeqNum.rest, 4) IN IF ~senderSubId.ok THEN Fail ELSE
    Ok([ msgSeqNum   |-> msgSeqNum.value,
         senderSubId |-> senderSubId.value ], senderSubId.rest)

ZeroRequestHeaderComp3 ==
    [ msgSeqNum   |-> [i \in 1 .. 4 |-> 0],
      senderSubId |-> [i \in 1 .. 4 |-> 0] ]

(* Request Header Comp at zero, then each field in turn at the values it is checked at *)
CheckedRequestHeaderComp3 ==
    { ZeroRequestHeaderComp3 }
        \cup { [ZeroRequestHeaderComp3 EXCEPT !.msgSeqNum = one] : one \in Sample(4) }
        \cup { [ZeroRequestHeaderComp3 EXCEPT !.senderSubId = one] : one \in Sample(4) }

(***************************************************************************)
(* Delete All Order Request: 66 bytes                                      *)
(***************************************************************************)

DeleteAllOrderRequest ==
    [ networkMsgId                            : Sample(8),
      pad2                                    : Sample(2),
      requestHeaderComp                       : RequestHeaderComp3,
      securityId                              : Sample(8),
      price                                   : Sample(8),
      partyIdInvestmentDecisionMaker          : Sample(8),
      executingTrader                         : Sample(8),
      marketSegmentId                         : Sample(4),
      targetPartyIdSessionId                  : Sample(4),
      targetPartyIdExecutingTrader            : Sample(4),
      side                                    : Sample(1),
      orderOrigination                        : Sample(1),
      partyIdInvestmentDecisionMakerQualifier : Sample(1),
      executingTraderQualifier                : Sample(1) ]

EncodeDeleteAllOrderRequest(message) ==
    message.networkMsgId
        \o message.pad2
        \o EncodeRequestHeaderComp3(message.requestHeaderComp)
        \o message.securityId
        \o message.price
        \o message.partyIdInvestmentDecisionMaker
        \o message.executingTrader
        \o message.marketSegmentId
        \o message.targetPartyIdSessionId
        \o message.targetPartyIdExecutingTrader
        \o message.side
        \o message.orderOrigination
        \o message.partyIdInvestmentDecisionMakerQualifier
        \o message.executingTraderQualifier

DecodeDeleteAllOrderRequest(bytes) ==
    LET networkMsgId == ReadBytes(bytes, 8) IN IF ~networkMsgId.ok THEN Fail ELSE
    LET pad2 == ReadBytes(networkMsgId.rest, 2) IN IF ~pad2.ok THEN Fail ELSE
    LET requestHeaderComp == DecodeRequestHeaderComp3(pad2.rest) IN IF ~requestHeaderComp.ok THEN Fail ELSE
    LET securityId == ReadBytes(requestHeaderComp.rest, 8) IN IF ~securityId.ok THEN Fail ELSE
    LET price == ReadBytes(securityId.rest, 8) IN IF ~price.ok THEN Fail ELSE
    LET partyIdInvestmentDecisionMaker == ReadBytes(price.rest, 8) IN IF ~partyIdInvestmentDecisionMaker.ok THEN Fail ELSE
    LET executingTrader == ReadBytes(partyIdInvestmentDecisionMaker.rest, 8) IN IF ~executingTrader.ok THEN Fail ELSE
    LET marketSegmentId == ReadBytes(executingTrader.rest, 4) IN IF ~marketSegmentId.ok THEN Fail ELSE
    LET targetPartyIdSessionId == ReadBytes(marketSegmentId.rest, 4) IN IF ~targetPartyIdSessionId.ok THEN Fail ELSE
    LET targetPartyIdExecutingTrader == ReadBytes(targetPartyIdSessionId.rest, 4) IN IF ~targetPartyIdExecutingTrader.ok THEN Fail ELSE
    LET side == ReadBytes(targetPartyIdExecutingTrader.rest, 1) IN IF ~side.ok THEN Fail ELSE
    LET orderOrigination == ReadBytes(side.rest, 1) IN IF ~orderOrigination.ok THEN Fail ELSE
    LET partyIdInvestmentDecisionMakerQualifier == ReadBytes(orderOrigination.rest, 1) IN IF ~partyIdInvestmentDecisionMakerQualifier.ok THEN Fail ELSE
    LET executingTraderQualifier == ReadBytes(partyIdInvestmentDecisionMakerQualifier.rest, 1) IN IF ~executingTraderQualifier.ok THEN Fail ELSE
    Ok([ networkMsgId                            |-> networkMsgId.value,
         pad2                                    |-> pad2.value,
         requestHeaderComp                       |-> requestHeaderComp.value,
         securityId                              |-> securityId.value,
         price                                   |-> price.value,
         partyIdInvestmentDecisionMaker          |-> partyIdInvestmentDecisionMaker.value,
         executingTrader                         |-> executingTrader.value,
         marketSegmentId                         |-> marketSegmentId.value,
         targetPartyIdSessionId                  |-> targetPartyIdSessionId.value,
         targetPartyIdExecutingTrader            |-> targetPartyIdExecutingTrader.value,
         side                                    |-> side.value,
         orderOrigination                        |-> orderOrigination.value,
         partyIdInvestmentDecisionMakerQualifier |-> partyIdInvestmentDecisionMakerQualifier.value,
         executingTraderQualifier                |-> executingTraderQualifier.value ], executingTraderQualifier.rest)

ZeroDeleteAllOrderRequest ==
    [ networkMsgId                            |-> [i \in 1 .. 8 |-> 0],
      pad2                                    |-> [i \in 1 .. 2 |-> 0],
      requestHeaderComp                       |-> ZeroRequestHeaderComp3,
      securityId                              |-> [i \in 1 .. 8 |-> 0],
      price                                   |-> [i \in 1 .. 8 |-> 0],
      partyIdInvestmentDecisionMaker          |-> [i \in 1 .. 8 |-> 0],
      executingTrader                         |-> [i \in 1 .. 8 |-> 0],
      marketSegmentId                         |-> [i \in 1 .. 4 |-> 0],
      targetPartyIdSessionId                  |-> [i \in 1 .. 4 |-> 0],
      targetPartyIdExecutingTrader            |-> [i \in 1 .. 4 |-> 0],
      side                                    |-> [i \in 1 .. 1 |-> 0],
      orderOrigination                        |-> [i \in 1 .. 1 |-> 0],
      partyIdInvestmentDecisionMakerQualifier |-> [i \in 1 .. 1 |-> 0],
      executingTraderQualifier                |-> [i \in 1 .. 1 |-> 0] ]

(* Delete All Order Request at zero, then each field in turn at the values it is checked at *)
CheckedDeleteAllOrderRequest ==
    { ZeroDeleteAllOrderRequest }
        \cup { [ZeroDeleteAllOrderRequest EXCEPT !.networkMsgId = one] : one \in Sample(8) }
        \cup { [ZeroDeleteAllOrderRequest EXCEPT !.pad2 = one] : one \in Sample(2) }
        \cup { [ZeroDeleteAllOrderRequest EXCEPT !.requestHeaderComp = one] : one \in CheckedRequestHeaderComp3 }
        \cup { [ZeroDeleteAllOrderRequest EXCEPT !.securityId = one] : one \in Sample(8) }
        \cup { [ZeroDeleteAllOrderRequest EXCEPT !.price = one] : one \in Sample(8) }
        \cup { [ZeroDeleteAllOrderRequest EXCEPT !.partyIdInvestmentDecisionMaker = one] : one \in Sample(8) }
        \cup { [ZeroDeleteAllOrderRequest EXCEPT !.executingTrader = one] : one \in Sample(8) }
        \cup { [ZeroDeleteAllOrderRequest EXCEPT !.marketSegmentId = one] : one \in Sample(4) }
        \cup { [ZeroDeleteAllOrderRequest EXCEPT !.targetPartyIdSessionId = one] : one \in Sample(4) }
        \cup { [ZeroDeleteAllOrderRequest EXCEPT !.targetPartyIdExecutingTrader = one] : one \in Sample(4) }
        \cup { [ZeroDeleteAllOrderRequest EXCEPT !.side = one] : one \in Sample(1) }
        \cup { [ZeroDeleteAllOrderRequest EXCEPT !.orderOrigination = one] : one \in Sample(1) }
        \cup { [ZeroDeleteAllOrderRequest EXCEPT !.partyIdInvestmentDecisionMakerQualifier = one] : one \in Sample(1) }
        \cup { [ZeroDeleteAllOrderRequest EXCEPT !.executingTraderQualifier = one] : one \in Sample(1) }

(***************************************************************************)
(* Request Header Comp: 8 bytes                                            *)
(***************************************************************************)

RequestHeaderComp4 ==
    [ msgSeqNum   : Sample(4),
      senderSubId : Sample(4) ]

EncodeRequestHeaderComp4(message) ==
    message.msgSeqNum
        \o message.senderSubId

DecodeRequestHeaderComp4(bytes) ==
    LET msgSeqNum == ReadBytes(bytes, 4) IN IF ~msgSeqNum.ok THEN Fail ELSE
    LET senderSubId == ReadBytes(msgSeqNum.rest, 4) IN IF ~senderSubId.ok THEN Fail ELSE
    Ok([ msgSeqNum   |-> msgSeqNum.value,
         senderSubId |-> senderSubId.value ], senderSubId.rest)

ZeroRequestHeaderComp4 ==
    [ msgSeqNum   |-> [i \in 1 .. 4 |-> 0],
      senderSubId |-> [i \in 1 .. 4 |-> 0] ]

(* Request Header Comp at zero, then each field in turn at the values it is checked at *)
CheckedRequestHeaderComp4 ==
    { ZeroRequestHeaderComp4 }
        \cup { [ZeroRequestHeaderComp4 EXCEPT !.msgSeqNum = one] : one \in Sample(4) }
        \cup { [ZeroRequestHeaderComp4 EXCEPT !.senderSubId = one] : one \in Sample(4) }

(***************************************************************************)
(* Delete All Quote Request: 50 bytes                                      *)
(***************************************************************************)

DeleteAllQuoteRequest ==
    [ networkMsgId                            : Sample(8),
      pad2                                    : Sample(2),
      requestHeaderComp                       : RequestHeaderComp4,
      partyIdInvestmentDecisionMaker          : Sample(8),
      executingTrader                         : Sample(8),
      marketSegmentId                         : Sample(4),
      targetPartyIdSessionId                  : Sample(4),
      partyIdInvestmentDecisionMakerQualifier : Sample(1),
      executingTraderQualifier                : Sample(1),
      pad6                                    : Sample(6) ]

EncodeDeleteAllQuoteRequest(message) ==
    message.networkMsgId
        \o message.pad2
        \o EncodeRequestHeaderComp4(message.requestHeaderComp)
        \o message.partyIdInvestmentDecisionMaker
        \o message.executingTrader
        \o message.marketSegmentId
        \o message.targetPartyIdSessionId
        \o message.partyIdInvestmentDecisionMakerQualifier
        \o message.executingTraderQualifier
        \o message.pad6

DecodeDeleteAllQuoteRequest(bytes) ==
    LET networkMsgId == ReadBytes(bytes, 8) IN IF ~networkMsgId.ok THEN Fail ELSE
    LET pad2 == ReadBytes(networkMsgId.rest, 2) IN IF ~pad2.ok THEN Fail ELSE
    LET requestHeaderComp == DecodeRequestHeaderComp4(pad2.rest) IN IF ~requestHeaderComp.ok THEN Fail ELSE
    LET partyIdInvestmentDecisionMaker == ReadBytes(requestHeaderComp.rest, 8) IN IF ~partyIdInvestmentDecisionMaker.ok THEN Fail ELSE
    LET executingTrader == ReadBytes(partyIdInvestmentDecisionMaker.rest, 8) IN IF ~executingTrader.ok THEN Fail ELSE
    LET marketSegmentId == ReadBytes(executingTrader.rest, 4) IN IF ~marketSegmentId.ok THEN Fail ELSE
    LET targetPartyIdSessionId == ReadBytes(marketSegmentId.rest, 4) IN IF ~targetPartyIdSessionId.ok THEN Fail ELSE
    LET partyIdInvestmentDecisionMakerQualifier == ReadBytes(targetPartyIdSessionId.rest, 1) IN IF ~partyIdInvestmentDecisionMakerQualifier.ok THEN Fail ELSE
    LET executingTraderQualifier == ReadBytes(partyIdInvestmentDecisionMakerQualifier.rest, 1) IN IF ~executingTraderQualifier.ok THEN Fail ELSE
    LET pad6 == ReadBytes(executingTraderQualifier.rest, 6) IN IF ~pad6.ok THEN Fail ELSE
    Ok([ networkMsgId                            |-> networkMsgId.value,
         pad2                                    |-> pad2.value,
         requestHeaderComp                       |-> requestHeaderComp.value,
         partyIdInvestmentDecisionMaker          |-> partyIdInvestmentDecisionMaker.value,
         executingTrader                         |-> executingTrader.value,
         marketSegmentId                         |-> marketSegmentId.value,
         targetPartyIdSessionId                  |-> targetPartyIdSessionId.value,
         partyIdInvestmentDecisionMakerQualifier |-> partyIdInvestmentDecisionMakerQualifier.value,
         executingTraderQualifier                |-> executingTraderQualifier.value,
         pad6                                    |-> pad6.value ], pad6.rest)

ZeroDeleteAllQuoteRequest ==
    [ networkMsgId                            |-> [i \in 1 .. 8 |-> 0],
      pad2                                    |-> [i \in 1 .. 2 |-> 0],
      requestHeaderComp                       |-> ZeroRequestHeaderComp4,
      partyIdInvestmentDecisionMaker          |-> [i \in 1 .. 8 |-> 0],
      executingTrader                         |-> [i \in 1 .. 8 |-> 0],
      marketSegmentId                         |-> [i \in 1 .. 4 |-> 0],
      targetPartyIdSessionId                  |-> [i \in 1 .. 4 |-> 0],
      partyIdInvestmentDecisionMakerQualifier |-> [i \in 1 .. 1 |-> 0],
      executingTraderQualifier                |-> [i \in 1 .. 1 |-> 0],
      pad6                                    |-> [i \in 1 .. 6 |-> 0] ]

(* Delete All Quote Request at zero, then each field in turn at the values it is checked at *)
CheckedDeleteAllQuoteRequest ==
    { ZeroDeleteAllQuoteRequest }
        \cup { [ZeroDeleteAllQuoteRequest EXCEPT !.networkMsgId = one] : one \in Sample(8) }
        \cup { [ZeroDeleteAllQuoteRequest EXCEPT !.pad2 = one] : one \in Sample(2) }
        \cup { [ZeroDeleteAllQuoteRequest EXCEPT !.requestHeaderComp = one] : one \in CheckedRequestHeaderComp4 }
        \cup { [ZeroDeleteAllQuoteRequest EXCEPT !.partyIdInvestmentDecisionMaker = one] : one \in Sample(8) }
        \cup { [ZeroDeleteAllQuoteRequest EXCEPT !.executingTrader = one] : one \in Sample(8) }
        \cup { [ZeroDeleteAllQuoteRequest EXCEPT !.marketSegmentId = one] : one \in Sample(4) }
        \cup { [ZeroDeleteAllQuoteRequest EXCEPT !.targetPartyIdSessionId = one] : one \in Sample(4) }
        \cup { [ZeroDeleteAllQuoteRequest EXCEPT !.partyIdInvestmentDecisionMakerQualifier = one] : one \in Sample(1) }
        \cup { [ZeroDeleteAllQuoteRequest EXCEPT !.executingTraderQualifier = one] : one \in Sample(1) }
        \cup { [ZeroDeleteAllQuoteRequest EXCEPT !.pad6 = one] : one \in Sample(6) }

(***************************************************************************)
(* Request Header Comp: 8 bytes                                            *)
(***************************************************************************)

RequestHeaderComp5 ==
    [ msgSeqNum   : Sample(4),
      senderSubId : Sample(4) ]

EncodeRequestHeaderComp5(message) ==
    message.msgSeqNum
        \o message.senderSubId

DecodeRequestHeaderComp5(bytes) ==
    LET msgSeqNum == ReadBytes(bytes, 4) IN IF ~msgSeqNum.ok THEN Fail ELSE
    LET senderSubId == ReadBytes(msgSeqNum.rest, 4) IN IF ~senderSubId.ok THEN Fail ELSE
    Ok([ msgSeqNum   |-> msgSeqNum.value,
         senderSubId |-> senderSubId.value ], senderSubId.rest)

ZeroRequestHeaderComp5 ==
    [ msgSeqNum   |-> [i \in 1 .. 4 |-> 0],
      senderSubId |-> [i \in 1 .. 4 |-> 0] ]

(* Request Header Comp at zero, then each field in turn at the values it is checked at *)
CheckedRequestHeaderComp5 ==
    { ZeroRequestHeaderComp5 }
        \cup { [ZeroRequestHeaderComp5 EXCEPT !.msgSeqNum = one] : one \in Sample(4) }
        \cup { [ZeroRequestHeaderComp5 EXCEPT !.senderSubId = one] : one \in Sample(4) }

(***************************************************************************)
(* Delete Order Single Request: 114 bytes                                  *)
(***************************************************************************)

DeleteOrderSingleRequest ==
    [ networkMsgId                            : Sample(8),
      pad2                                    : Sample(2),
      requestHeaderComp                       : RequestHeaderComp5,
      orderId                                 : Sample(8),
      clOrdId                                 : Sample(8),
      origClOrdId                             : Sample(8),
      securityId                              : Sample(8),
      partyIdInvestmentDecisionMaker          : Sample(8),
      executingTrader                         : Sample(8),
      marketSegmentId                         : Sample(4),
      targetPartyIdSessionId                  : Sample(4),
      orderOrigination                        : Sample(1),
      partyIdInvestmentDecisionMakerQualifier : Sample(1),
      executingTraderQualifier                : Sample(1),
      fixClOrdId                              : Sample(20),
      partyExecutingFirm                      : Sample(5),
      partyExecutingTrader                    : Sample(6),
      pad6                                    : Sample(6) ]

EncodeDeleteOrderSingleRequest(message) ==
    message.networkMsgId
        \o message.pad2
        \o EncodeRequestHeaderComp5(message.requestHeaderComp)
        \o message.orderId
        \o message.clOrdId
        \o message.origClOrdId
        \o message.securityId
        \o message.partyIdInvestmentDecisionMaker
        \o message.executingTrader
        \o message.marketSegmentId
        \o message.targetPartyIdSessionId
        \o message.orderOrigination
        \o message.partyIdInvestmentDecisionMakerQualifier
        \o message.executingTraderQualifier
        \o message.fixClOrdId
        \o message.partyExecutingFirm
        \o message.partyExecutingTrader
        \o message.pad6

DecodeDeleteOrderSingleRequest(bytes) ==
    LET networkMsgId == ReadBytes(bytes, 8) IN IF ~networkMsgId.ok THEN Fail ELSE
    LET pad2 == ReadBytes(networkMsgId.rest, 2) IN IF ~pad2.ok THEN Fail ELSE
    LET requestHeaderComp == DecodeRequestHeaderComp5(pad2.rest) IN IF ~requestHeaderComp.ok THEN Fail ELSE
    LET orderId == ReadBytes(requestHeaderComp.rest, 8) IN IF ~orderId.ok THEN Fail ELSE
    LET clOrdId == ReadBytes(orderId.rest, 8) IN IF ~clOrdId.ok THEN Fail ELSE
    LET origClOrdId == ReadBytes(clOrdId.rest, 8) IN IF ~origClOrdId.ok THEN Fail ELSE
    LET securityId == ReadBytes(origClOrdId.rest, 8) IN IF ~securityId.ok THEN Fail ELSE
    LET partyIdInvestmentDecisionMaker == ReadBytes(securityId.rest, 8) IN IF ~partyIdInvestmentDecisionMaker.ok THEN Fail ELSE
    LET executingTrader == ReadBytes(partyIdInvestmentDecisionMaker.rest, 8) IN IF ~executingTrader.ok THEN Fail ELSE
    LET marketSegmentId == ReadBytes(executingTrader.rest, 4) IN IF ~marketSegmentId.ok THEN Fail ELSE
    LET targetPartyIdSessionId == ReadBytes(marketSegmentId.rest, 4) IN IF ~targetPartyIdSessionId.ok THEN Fail ELSE
    LET orderOrigination == ReadBytes(targetPartyIdSessionId.rest, 1) IN IF ~orderOrigination.ok THEN Fail ELSE
    LET partyIdInvestmentDecisionMakerQualifier == ReadBytes(orderOrigination.rest, 1) IN IF ~partyIdInvestmentDecisionMakerQualifier.ok THEN Fail ELSE
    LET executingTraderQualifier == ReadBytes(partyIdInvestmentDecisionMakerQualifier.rest, 1) IN IF ~executingTraderQualifier.ok THEN Fail ELSE
    LET fixClOrdId == ReadBytes(executingTraderQualifier.rest, 20) IN IF ~fixClOrdId.ok THEN Fail ELSE
    LET partyExecutingFirm == ReadBytes(fixClOrdId.rest, 5) IN IF ~partyExecutingFirm.ok THEN Fail ELSE
    LET partyExecutingTrader == ReadBytes(partyExecutingFirm.rest, 6) IN IF ~partyExecutingTrader.ok THEN Fail ELSE
    LET pad6 == ReadBytes(partyExecutingTrader.rest, 6) IN IF ~pad6.ok THEN Fail ELSE
    Ok([ networkMsgId                            |-> networkMsgId.value,
         pad2                                    |-> pad2.value,
         requestHeaderComp                       |-> requestHeaderComp.value,
         orderId                                 |-> orderId.value,
         clOrdId                                 |-> clOrdId.value,
         origClOrdId                             |-> origClOrdId.value,
         securityId                              |-> securityId.value,
         partyIdInvestmentDecisionMaker          |-> partyIdInvestmentDecisionMaker.value,
         executingTrader                         |-> executingTrader.value,
         marketSegmentId                         |-> marketSegmentId.value,
         targetPartyIdSessionId                  |-> targetPartyIdSessionId.value,
         orderOrigination                        |-> orderOrigination.value,
         partyIdInvestmentDecisionMakerQualifier |-> partyIdInvestmentDecisionMakerQualifier.value,
         executingTraderQualifier                |-> executingTraderQualifier.value,
         fixClOrdId                              |-> fixClOrdId.value,
         partyExecutingFirm                      |-> partyExecutingFirm.value,
         partyExecutingTrader                    |-> partyExecutingTrader.value,
         pad6                                    |-> pad6.value ], pad6.rest)

ZeroDeleteOrderSingleRequest ==
    [ networkMsgId                            |-> [i \in 1 .. 8 |-> 0],
      pad2                                    |-> [i \in 1 .. 2 |-> 0],
      requestHeaderComp                       |-> ZeroRequestHeaderComp5,
      orderId                                 |-> [i \in 1 .. 8 |-> 0],
      clOrdId                                 |-> [i \in 1 .. 8 |-> 0],
      origClOrdId                             |-> [i \in 1 .. 8 |-> 0],
      securityId                              |-> [i \in 1 .. 8 |-> 0],
      partyIdInvestmentDecisionMaker          |-> [i \in 1 .. 8 |-> 0],
      executingTrader                         |-> [i \in 1 .. 8 |-> 0],
      marketSegmentId                         |-> [i \in 1 .. 4 |-> 0],
      targetPartyIdSessionId                  |-> [i \in 1 .. 4 |-> 0],
      orderOrigination                        |-> [i \in 1 .. 1 |-> 0],
      partyIdInvestmentDecisionMakerQualifier |-> [i \in 1 .. 1 |-> 0],
      executingTraderQualifier                |-> [i \in 1 .. 1 |-> 0],
      fixClOrdId                              |-> [i \in 1 .. 20 |-> 0],
      partyExecutingFirm                      |-> [i \in 1 .. 5 |-> 0],
      partyExecutingTrader                    |-> [i \in 1 .. 6 |-> 0],
      pad6                                    |-> [i \in 1 .. 6 |-> 0] ]

(* Delete Order Single Request at zero, then each field in turn at the values it is checked at *)
CheckedDeleteOrderSingleRequest ==
    { ZeroDeleteOrderSingleRequest }
        \cup { [ZeroDeleteOrderSingleRequest EXCEPT !.networkMsgId = one] : one \in Sample(8) }
        \cup { [ZeroDeleteOrderSingleRequest EXCEPT !.pad2 = one] : one \in Sample(2) }
        \cup { [ZeroDeleteOrderSingleRequest EXCEPT !.requestHeaderComp = one] : one \in CheckedRequestHeaderComp5 }
        \cup { [ZeroDeleteOrderSingleRequest EXCEPT !.orderId = one] : one \in Sample(8) }
        \cup { [ZeroDeleteOrderSingleRequest EXCEPT !.clOrdId = one] : one \in Sample(8) }
        \cup { [ZeroDeleteOrderSingleRequest EXCEPT !.origClOrdId = one] : one \in Sample(8) }
        \cup { [ZeroDeleteOrderSingleRequest EXCEPT !.securityId = one] : one \in Sample(8) }
        \cup { [ZeroDeleteOrderSingleRequest EXCEPT !.partyIdInvestmentDecisionMaker = one] : one \in Sample(8) }
        \cup { [ZeroDeleteOrderSingleRequest EXCEPT !.executingTrader = one] : one \in Sample(8) }
        \cup { [ZeroDeleteOrderSingleRequest EXCEPT !.marketSegmentId = one] : one \in Sample(4) }
        \cup { [ZeroDeleteOrderSingleRequest EXCEPT !.targetPartyIdSessionId = one] : one \in Sample(4) }
        \cup { [ZeroDeleteOrderSingleRequest EXCEPT !.orderOrigination = one] : one \in Sample(1) }
        \cup { [ZeroDeleteOrderSingleRequest EXCEPT !.partyIdInvestmentDecisionMakerQualifier = one] : one \in Sample(1) }
        \cup { [ZeroDeleteOrderSingleRequest EXCEPT !.executingTraderQualifier = one] : one \in Sample(1) }
        \cup { [ZeroDeleteOrderSingleRequest EXCEPT !.fixClOrdId = one] : one \in Sample(20) }
        \cup { [ZeroDeleteOrderSingleRequest EXCEPT !.partyExecutingFirm = one] : one \in Sample(5) }
        \cup { [ZeroDeleteOrderSingleRequest EXCEPT !.partyExecutingTrader = one] : one \in Sample(6) }
        \cup { [ZeroDeleteOrderSingleRequest EXCEPT !.pad6 = one] : one \in Sample(6) }

(***************************************************************************)
(* Request Header Comp: 8 bytes                                            *)
(***************************************************************************)

RequestHeaderComp6 ==
    [ msgSeqNum   : Sample(4),
      senderSubId : Sample(4) ]

EncodeRequestHeaderComp6(message) ==
    message.msgSeqNum
        \o message.senderSubId

DecodeRequestHeaderComp6(bytes) ==
    LET msgSeqNum == ReadBytes(bytes, 4) IN IF ~msgSeqNum.ok THEN Fail ELSE
    LET senderSubId == ReadBytes(msgSeqNum.rest, 4) IN IF ~senderSubId.ok THEN Fail ELSE
    Ok([ msgSeqNum   |-> msgSeqNum.value,
         senderSubId |-> senderSubId.value ], senderSubId.rest)

ZeroRequestHeaderComp6 ==
    [ msgSeqNum   |-> [i \in 1 .. 4 |-> 0],
      senderSubId |-> [i \in 1 .. 4 |-> 0] ]

(* Request Header Comp at zero, then each field in turn at the values it is checked at *)
CheckedRequestHeaderComp6 ==
    { ZeroRequestHeaderComp6 }
        \cup { [ZeroRequestHeaderComp6 EXCEPT !.msgSeqNum = one] : one \in Sample(4) }
        \cup { [ZeroRequestHeaderComp6 EXCEPT !.senderSubId = one] : one \in Sample(4) }

(***************************************************************************)
(* Delete Tes Trade Request: 58 bytes                                      *)
(***************************************************************************)

DeleteTesTradeRequest ==
    [ networkMsgId      : Sample(8),
      pad2              : Sample(2),
      requestHeaderComp : RequestHeaderComp6,
      packageId         : Sample(4),
      marketSegmentId   : Sample(4),
      tesExecId         : Sample(4),
      trdType           : Sample(2),
      tradeReportType   : Sample(1),
      tradeReportId     : Sample(20),
      pad5              : Sample(5) ]

EncodeDeleteTesTradeRequest(message) ==
    message.networkMsgId
        \o message.pad2
        \o EncodeRequestHeaderComp6(message.requestHeaderComp)
        \o message.packageId
        \o message.marketSegmentId
        \o message.tesExecId
        \o message.trdType
        \o message.tradeReportType
        \o message.tradeReportId
        \o message.pad5

DecodeDeleteTesTradeRequest(bytes) ==
    LET networkMsgId == ReadBytes(bytes, 8) IN IF ~networkMsgId.ok THEN Fail ELSE
    LET pad2 == ReadBytes(networkMsgId.rest, 2) IN IF ~pad2.ok THEN Fail ELSE
    LET requestHeaderComp == DecodeRequestHeaderComp6(pad2.rest) IN IF ~requestHeaderComp.ok THEN Fail ELSE
    LET packageId == ReadBytes(requestHeaderComp.rest, 4) IN IF ~packageId.ok THEN Fail ELSE
    LET marketSegmentId == ReadBytes(packageId.rest, 4) IN IF ~marketSegmentId.ok THEN Fail ELSE
    LET tesExecId == ReadBytes(marketSegmentId.rest, 4) IN IF ~tesExecId.ok THEN Fail ELSE
    LET trdType == ReadBytes(tesExecId.rest, 2) IN IF ~trdType.ok THEN Fail ELSE
    LET tradeReportType == ReadBytes(trdType.rest, 1) IN IF ~tradeReportType.ok THEN Fail ELSE
    LET tradeReportId == ReadBytes(tradeReportType.rest, 20) IN IF ~tradeReportId.ok THEN Fail ELSE
    LET pad5 == ReadBytes(tradeReportId.rest, 5) IN IF ~pad5.ok THEN Fail ELSE
    Ok([ networkMsgId      |-> networkMsgId.value,
         pad2              |-> pad2.value,
         requestHeaderComp |-> requestHeaderComp.value,
         packageId         |-> packageId.value,
         marketSegmentId   |-> marketSegmentId.value,
         tesExecId         |-> tesExecId.value,
         trdType           |-> trdType.value,
         tradeReportType   |-> tradeReportType.value,
         tradeReportId     |-> tradeReportId.value,
         pad5              |-> pad5.value ], pad5.rest)

ZeroDeleteTesTradeRequest ==
    [ networkMsgId      |-> [i \in 1 .. 8 |-> 0],
      pad2              |-> [i \in 1 .. 2 |-> 0],
      requestHeaderComp |-> ZeroRequestHeaderComp6,
      packageId         |-> [i \in 1 .. 4 |-> 0],
      marketSegmentId   |-> [i \in 1 .. 4 |-> 0],
      tesExecId         |-> [i \in 1 .. 4 |-> 0],
      trdType           |-> [i \in 1 .. 2 |-> 0],
      tradeReportType   |-> [i \in 1 .. 1 |-> 0],
      tradeReportId     |-> [i \in 1 .. 20 |-> 0],
      pad5              |-> [i \in 1 .. 5 |-> 0] ]

(* Delete Tes Trade Request at zero, then each field in turn at the values it is checked at *)
CheckedDeleteTesTradeRequest ==
    { ZeroDeleteTesTradeRequest }
        \cup { [ZeroDeleteTesTradeRequest EXCEPT !.networkMsgId = one] : one \in Sample(8) }
        \cup { [ZeroDeleteTesTradeRequest EXCEPT !.pad2 = one] : one \in Sample(2) }
        \cup { [ZeroDeleteTesTradeRequest EXCEPT !.requestHeaderComp = one] : one \in CheckedRequestHeaderComp6 }
        \cup { [ZeroDeleteTesTradeRequest EXCEPT !.packageId = one] : one \in Sample(4) }
        \cup { [ZeroDeleteTesTradeRequest EXCEPT !.marketSegmentId = one] : one \in Sample(4) }
        \cup { [ZeroDeleteTesTradeRequest EXCEPT !.tesExecId = one] : one \in Sample(4) }
        \cup { [ZeroDeleteTesTradeRequest EXCEPT !.trdType = one] : one \in Sample(2) }
        \cup { [ZeroDeleteTesTradeRequest EXCEPT !.tradeReportType = one] : one \in Sample(1) }
        \cup { [ZeroDeleteTesTradeRequest EXCEPT !.tradeReportId = one] : one \in Sample(20) }
        \cup { [ZeroDeleteTesTradeRequest EXCEPT !.pad5 = one] : one \in Sample(5) }

(***************************************************************************)
(* Request Header Comp: 8 bytes                                            *)
(***************************************************************************)

RequestHeaderComp7 ==
    [ msgSeqNum   : Sample(4),
      senderSubId : Sample(4) ]

EncodeRequestHeaderComp7(message) ==
    message.msgSeqNum
        \o message.senderSubId

DecodeRequestHeaderComp7(bytes) ==
    LET msgSeqNum == ReadBytes(bytes, 4) IN IF ~msgSeqNum.ok THEN Fail ELSE
    LET senderSubId == ReadBytes(msgSeqNum.rest, 4) IN IF ~senderSubId.ok THEN Fail ELSE
    Ok([ msgSeqNum   |-> msgSeqNum.value,
         senderSubId |-> senderSubId.value ], senderSubId.rest)

ZeroRequestHeaderComp7 ==
    [ msgSeqNum   |-> [i \in 1 .. 4 |-> 0],
      senderSubId |-> [i \in 1 .. 4 |-> 0] ]

(* Request Header Comp at zero, then each field in turn at the values it is checked at *)
CheckedRequestHeaderComp7 ==
    { ZeroRequestHeaderComp7 }
        \cup { [ZeroRequestHeaderComp7 EXCEPT !.msgSeqNum = one] : one \in Sample(4) }
        \cup { [ZeroRequestHeaderComp7 EXCEPT !.senderSubId = one] : one \in Sample(4) }

(***************************************************************************)
(* Side Alloc Grp Comp: 32 bytes                                           *)
(***************************************************************************)

SideAllocGrpComp ==
    [ allocQty             : Sample(8),
      individualAllocId    : Sample(4),
      tesEnrichmentRuleId  : Sample(4),
      side                 : Sample(1),
      partyExecutingFirm   : Sample(5),
      partyExecutingTrader : Sample(6),
      pad4                 : Sample(4) ]

EncodeSideAllocGrpComp(message) ==
    message.allocQty
        \o message.individualAllocId
        \o message.tesEnrichmentRuleId
        \o message.side
        \o message.partyExecutingFirm
        \o message.partyExecutingTrader
        \o message.pad4

DecodeSideAllocGrpComp(bytes) ==
    LET allocQty == ReadBytes(bytes, 8) IN IF ~allocQty.ok THEN Fail ELSE
    LET individualAllocId == ReadBytes(allocQty.rest, 4) IN IF ~individualAllocId.ok THEN Fail ELSE
    LET tesEnrichmentRuleId == ReadBytes(individualAllocId.rest, 4) IN IF ~tesEnrichmentRuleId.ok THEN Fail ELSE
    LET side == ReadBytes(tesEnrichmentRuleId.rest, 1) IN IF ~side.ok THEN Fail ELSE
    LET partyExecutingFirm == ReadBytes(side.rest, 5) IN IF ~partyExecutingFirm.ok THEN Fail ELSE
    LET partyExecutingTrader == ReadBytes(partyExecutingFirm.rest, 6) IN IF ~partyExecutingTrader.ok THEN Fail ELSE
    LET pad4 == ReadBytes(partyExecutingTrader.rest, 4) IN IF ~pad4.ok THEN Fail ELSE
    Ok([ allocQty             |-> allocQty.value,
         individualAllocId    |-> individualAllocId.value,
         tesEnrichmentRuleId  |-> tesEnrichmentRuleId.value,
         side                 |-> side.value,
         partyExecutingFirm   |-> partyExecutingFirm.value,
         partyExecutingTrader |-> partyExecutingTrader.value,
         pad4                 |-> pad4.value ], pad4.rest)

ZeroSideAllocGrpComp ==
    [ allocQty             |-> [i \in 1 .. 8 |-> 0],
      individualAllocId    |-> [i \in 1 .. 4 |-> 0],
      tesEnrichmentRuleId  |-> [i \in 1 .. 4 |-> 0],
      side                 |-> [i \in 1 .. 1 |-> 0],
      partyExecutingFirm   |-> [i \in 1 .. 5 |-> 0],
      partyExecutingTrader |-> [i \in 1 .. 6 |-> 0],
      pad4                 |-> [i \in 1 .. 4 |-> 0] ]

(* Side Alloc Grp Comp at zero, then each field in turn at the values it is checked at *)
CheckedSideAllocGrpComp ==
    { ZeroSideAllocGrpComp }
        \cup { [ZeroSideAllocGrpComp EXCEPT !.allocQty = one] : one \in Sample(8) }
        \cup { [ZeroSideAllocGrpComp EXCEPT !.individualAllocId = one] : one \in Sample(4) }
        \cup { [ZeroSideAllocGrpComp EXCEPT !.tesEnrichmentRuleId = one] : one \in Sample(4) }
        \cup { [ZeroSideAllocGrpComp EXCEPT !.side = one] : one \in Sample(1) }
        \cup { [ZeroSideAllocGrpComp EXCEPT !.partyExecutingFirm = one] : one \in Sample(5) }
        \cup { [ZeroSideAllocGrpComp EXCEPT !.partyExecutingTrader = one] : one \in Sample(6) }
        \cup { [ZeroSideAllocGrpComp EXCEPT !.pad4 = one] : one \in Sample(4) }

(* A run of Side Alloc Grp Comp, written one after another *)
RECURSIVE EncodeSideAllocGrpCompList(_)
EncodeSideAllocGrpCompList(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeSideAllocGrpComp(Head(messages)) \o EncodeSideAllocGrpCompList(Tail(messages))

(* As many Side Alloc Grp Comp as the field that counts them says *)
RECURSIVE ReadSideAllocGrpCompList(_, _)
ReadSideAllocGrpCompList(bytes, count) ==
    IF count = 0
    THEN Ok(<< >>, bytes)
    ELSE LET one == DecodeSideAllocGrpComp(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadSideAllocGrpCompList(one.rest, count - 1)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Side Alloc Grp Comp of each kind, for the lists that carry them *)
OneSideAllocGrpComp == { ZeroSideAllocGrpComp }

(***************************************************************************)
(* Enter Tes Trade Request                                                 *)
(***************************************************************************)

EnterTesTradeRequest ==
    [ networkMsgId          : Sample(8),
      pad2                  : Sample(2),
      requestHeaderComp     : RequestHeaderComp7,
      securityId            : Sample(8),
      lastPx                : Sample(8),
      transBkdTime          : Sample(8),
      settlCurrFxRate       : Sample(8),
      marketSegmentId       : Sample(4),
      settlDate             : Sample(4),
      trdType               : Sample(2),
      tradeReportType       : Sample(1),
      tradePublishIndicator : Sample(1),
      tradeReportText       : Sample(20),
      tradeReportId         : Sample(20),
      pad3                  : Sample(3),
      sideAllocGrpComp      : SampleLists(OneSideAllocGrpComp) ]

EncodeEnterTesTradeRequest(message) ==
    message.networkMsgId
        \o message.pad2
        \o EncodeRequestHeaderComp7(message.requestHeaderComp)
        \o message.securityId
        \o message.lastPx
        \o message.transBkdTime
        \o message.settlCurrFxRate
        \o message.marketSegmentId
        \o message.settlDate
        \o message.trdType
        \o message.tradeReportType
        \o message.tradePublishIndicator
        \o EncodeUIntBE(Len(message.sideAllocGrpComp), 1)
        \o message.tradeReportText
        \o message.tradeReportId
        \o message.pad3
        \o EncodeSideAllocGrpCompList(message.sideAllocGrpComp)

DecodeEnterTesTradeRequest(bytes) ==
    LET networkMsgId == ReadBytes(bytes, 8) IN IF ~networkMsgId.ok THEN Fail ELSE
    LET pad2 == ReadBytes(networkMsgId.rest, 2) IN IF ~pad2.ok THEN Fail ELSE
    LET requestHeaderComp == DecodeRequestHeaderComp7(pad2.rest) IN IF ~requestHeaderComp.ok THEN Fail ELSE
    LET securityId == ReadBytes(requestHeaderComp.rest, 8) IN IF ~securityId.ok THEN Fail ELSE
    LET lastPx == ReadBytes(securityId.rest, 8) IN IF ~lastPx.ok THEN Fail ELSE
    LET transBkdTime == ReadBytes(lastPx.rest, 8) IN IF ~transBkdTime.ok THEN Fail ELSE
    LET settlCurrFxRate == ReadBytes(transBkdTime.rest, 8) IN IF ~settlCurrFxRate.ok THEN Fail ELSE
    LET marketSegmentId == ReadBytes(settlCurrFxRate.rest, 4) IN IF ~marketSegmentId.ok THEN Fail ELSE
    LET settlDate == ReadBytes(marketSegmentId.rest, 4) IN IF ~settlDate.ok THEN Fail ELSE
    LET trdType == ReadBytes(settlDate.rest, 2) IN IF ~trdType.ok THEN Fail ELSE
    LET tradeReportType == ReadBytes(trdType.rest, 1) IN IF ~tradeReportType.ok THEN Fail ELSE
    LET tradePublishIndicator == ReadBytes(tradeReportType.rest, 1) IN IF ~tradePublishIndicator.ok THEN Fail ELSE
    LET noSideAllocs == ReadUIntBE(tradePublishIndicator.rest, 1) IN IF ~noSideAllocs.ok THEN Fail ELSE
    LET tradeReportText == ReadBytes(noSideAllocs.rest, 20) IN IF ~tradeReportText.ok THEN Fail ELSE
    LET tradeReportId == ReadBytes(tradeReportText.rest, 20) IN IF ~tradeReportId.ok THEN Fail ELSE
    LET pad3 == ReadBytes(tradeReportId.rest, 3) IN IF ~pad3.ok THEN Fail ELSE
    LET sideAllocGrpComp == ReadSideAllocGrpCompList(pad3.rest, noSideAllocs.value) IN IF ~sideAllocGrpComp.ok THEN Fail ELSE
    Ok([ networkMsgId          |-> networkMsgId.value,
         pad2                  |-> pad2.value,
         requestHeaderComp     |-> requestHeaderComp.value,
         securityId            |-> securityId.value,
         lastPx                |-> lastPx.value,
         transBkdTime          |-> transBkdTime.value,
         settlCurrFxRate       |-> settlCurrFxRate.value,
         marketSegmentId       |-> marketSegmentId.value,
         settlDate             |-> settlDate.value,
         trdType               |-> trdType.value,
         tradeReportType       |-> tradeReportType.value,
         tradePublishIndicator |-> tradePublishIndicator.value,
         tradeReportText       |-> tradeReportText.value,
         tradeReportId         |-> tradeReportId.value,
         pad3                  |-> pad3.value,
         sideAllocGrpComp      |-> sideAllocGrpComp.value ], sideAllocGrpComp.rest)

ZeroEnterTesTradeRequest ==
    [ networkMsgId          |-> [i \in 1 .. 8 |-> 0],
      pad2                  |-> [i \in 1 .. 2 |-> 0],
      requestHeaderComp     |-> ZeroRequestHeaderComp7,
      securityId            |-> [i \in 1 .. 8 |-> 0],
      lastPx                |-> [i \in 1 .. 8 |-> 0],
      transBkdTime          |-> [i \in 1 .. 8 |-> 0],
      settlCurrFxRate       |-> [i \in 1 .. 8 |-> 0],
      marketSegmentId       |-> [i \in 1 .. 4 |-> 0],
      settlDate             |-> [i \in 1 .. 4 |-> 0],
      trdType               |-> [i \in 1 .. 2 |-> 0],
      tradeReportType       |-> [i \in 1 .. 1 |-> 0],
      tradePublishIndicator |-> [i \in 1 .. 1 |-> 0],
      tradeReportText       |-> [i \in 1 .. 20 |-> 0],
      tradeReportId         |-> [i \in 1 .. 20 |-> 0],
      pad3                  |-> [i \in 1 .. 3 |-> 0],
      sideAllocGrpComp      |-> << >> ]

(* Enter Tes Trade Request at zero, then each field in turn at the values it is checked at *)
CheckedEnterTesTradeRequest ==
    { ZeroEnterTesTradeRequest }
        \cup { [ZeroEnterTesTradeRequest EXCEPT !.networkMsgId = one] : one \in Sample(8) }
        \cup { [ZeroEnterTesTradeRequest EXCEPT !.pad2 = one] : one \in Sample(2) }
        \cup { [ZeroEnterTesTradeRequest EXCEPT !.requestHeaderComp = one] : one \in CheckedRequestHeaderComp7 }
        \cup { [ZeroEnterTesTradeRequest EXCEPT !.securityId = one] : one \in Sample(8) }
        \cup { [ZeroEnterTesTradeRequest EXCEPT !.lastPx = one] : one \in Sample(8) }
        \cup { [ZeroEnterTesTradeRequest EXCEPT !.transBkdTime = one] : one \in Sample(8) }
        \cup { [ZeroEnterTesTradeRequest EXCEPT !.settlCurrFxRate = one] : one \in Sample(8) }
        \cup { [ZeroEnterTesTradeRequest EXCEPT !.marketSegmentId = one] : one \in Sample(4) }
        \cup { [ZeroEnterTesTradeRequest EXCEPT !.settlDate = one] : one \in Sample(4) }
        \cup { [ZeroEnterTesTradeRequest EXCEPT !.trdType = one] : one \in Sample(2) }
        \cup { [ZeroEnterTesTradeRequest EXCEPT !.tradeReportType = one] : one \in Sample(1) }
        \cup { [ZeroEnterTesTradeRequest EXCEPT !.tradePublishIndicator = one] : one \in Sample(1) }
        \cup { [ZeroEnterTesTradeRequest EXCEPT !.tradeReportText = one] : one \in Sample(20) }
        \cup { [ZeroEnterTesTradeRequest EXCEPT !.tradeReportId = one] : one \in Sample(20) }
        \cup { [ZeroEnterTesTradeRequest EXCEPT !.pad3 = one] : one \in Sample(3) }
        \cup { [ZeroEnterTesTradeRequest EXCEPT !.sideAllocGrpComp = one] : one \in SampleLists(OneSideAllocGrpComp) }

(***************************************************************************)
(* Heartbeat: 10 bytes                                                     *)
(***************************************************************************)

Heartbeat ==
    [ networkMsgId : Sample(8),
      pad2         : Sample(2) ]

EncodeHeartbeat(message) ==
    message.networkMsgId
        \o message.pad2

DecodeHeartbeat(bytes) ==
    LET networkMsgId == ReadBytes(bytes, 8) IN IF ~networkMsgId.ok THEN Fail ELSE
    LET pad2 == ReadBytes(networkMsgId.rest, 2) IN IF ~pad2.ok THEN Fail ELSE
    Ok([ networkMsgId |-> networkMsgId.value,
         pad2         |-> pad2.value ], pad2.rest)

ZeroHeartbeat ==
    [ networkMsgId |-> [i \in 1 .. 8 |-> 0],
      pad2         |-> [i \in 1 .. 2 |-> 0] ]

(* Heartbeat at zero, then each field in turn at the values it is checked at *)
CheckedHeartbeat ==
    { ZeroHeartbeat }
        \cup { [ZeroHeartbeat EXCEPT !.networkMsgId = one] : one \in Sample(8) }
        \cup { [ZeroHeartbeat EXCEPT !.pad2 = one] : one \in Sample(2) }

(***************************************************************************)
(* Request Header Comp: 8 bytes                                            *)
(***************************************************************************)

RequestHeaderComp8 ==
    [ msgSeqNum   : Sample(4),
      senderSubId : Sample(4) ]

EncodeRequestHeaderComp8(message) ==
    message.msgSeqNum
        \o message.senderSubId

DecodeRequestHeaderComp8(bytes) ==
    LET msgSeqNum == ReadBytes(bytes, 4) IN IF ~msgSeqNum.ok THEN Fail ELSE
    LET senderSubId == ReadBytes(msgSeqNum.rest, 4) IN IF ~senderSubId.ok THEN Fail ELSE
    Ok([ msgSeqNum   |-> msgSeqNum.value,
         senderSubId |-> senderSubId.value ], senderSubId.rest)

ZeroRequestHeaderComp8 ==
    [ msgSeqNum   |-> [i \in 1 .. 4 |-> 0],
      senderSubId |-> [i \in 1 .. 4 |-> 0] ]

(* Request Header Comp at zero, then each field in turn at the values it is checked at *)
CheckedRequestHeaderComp8 ==
    { ZeroRequestHeaderComp8 }
        \cup { [ZeroRequestHeaderComp8 EXCEPT !.msgSeqNum = one] : one \in Sample(4) }
        \cup { [ZeroRequestHeaderComp8 EXCEPT !.senderSubId = one] : one \in Sample(4) }

(***************************************************************************)
(* Inquire Enrichment Rule Id List Request: 34 bytes                       *)
(***************************************************************************)

InquireEnrichmentRuleIdListRequest ==
    [ networkMsgId        : Sample(8),
      pad2                : Sample(2),
      requestHeaderComp   : RequestHeaderComp8,
      lastEntityProcessed : Sample(16) ]

EncodeInquireEnrichmentRuleIdListRequest(message) ==
    message.networkMsgId
        \o message.pad2
        \o EncodeRequestHeaderComp8(message.requestHeaderComp)
        \o message.lastEntityProcessed

DecodeInquireEnrichmentRuleIdListRequest(bytes) ==
    LET networkMsgId == ReadBytes(bytes, 8) IN IF ~networkMsgId.ok THEN Fail ELSE
    LET pad2 == ReadBytes(networkMsgId.rest, 2) IN IF ~pad2.ok THEN Fail ELSE
    LET requestHeaderComp == DecodeRequestHeaderComp8(pad2.rest) IN IF ~requestHeaderComp.ok THEN Fail ELSE
    LET lastEntityProcessed == ReadBytes(requestHeaderComp.rest, 16) IN IF ~lastEntityProcessed.ok THEN Fail ELSE
    Ok([ networkMsgId        |-> networkMsgId.value,
         pad2                |-> pad2.value,
         requestHeaderComp   |-> requestHeaderComp.value,
         lastEntityProcessed |-> lastEntityProcessed.value ], lastEntityProcessed.rest)

ZeroInquireEnrichmentRuleIdListRequest ==
    [ networkMsgId        |-> [i \in 1 .. 8 |-> 0],
      pad2                |-> [i \in 1 .. 2 |-> 0],
      requestHeaderComp   |-> ZeroRequestHeaderComp8,
      lastEntityProcessed |-> [i \in 1 .. 16 |-> 0] ]

(* Inquire Enrichment Rule Id List Request at zero, then each field in turn at the values it is checked at *)
CheckedInquireEnrichmentRuleIdListRequest ==
    { ZeroInquireEnrichmentRuleIdListRequest }
        \cup { [ZeroInquireEnrichmentRuleIdListRequest EXCEPT !.networkMsgId = one] : one \in Sample(8) }
        \cup { [ZeroInquireEnrichmentRuleIdListRequest EXCEPT !.pad2 = one] : one \in Sample(2) }
        \cup { [ZeroInquireEnrichmentRuleIdListRequest EXCEPT !.requestHeaderComp = one] : one \in CheckedRequestHeaderComp8 }
        \cup { [ZeroInquireEnrichmentRuleIdListRequest EXCEPT !.lastEntityProcessed = one] : one \in Sample(16) }

(***************************************************************************)
(* Request Header Comp: 8 bytes                                            *)
(***************************************************************************)

RequestHeaderComp9 ==
    [ msgSeqNum   : Sample(4),
      senderSubId : Sample(4) ]

EncodeRequestHeaderComp9(message) ==
    message.msgSeqNum
        \o message.senderSubId

DecodeRequestHeaderComp9(bytes) ==
    LET msgSeqNum == ReadBytes(bytes, 4) IN IF ~msgSeqNum.ok THEN Fail ELSE
    LET senderSubId == ReadBytes(msgSeqNum.rest, 4) IN IF ~senderSubId.ok THEN Fail ELSE
    Ok([ msgSeqNum   |-> msgSeqNum.value,
         senderSubId |-> senderSubId.value ], senderSubId.rest)

ZeroRequestHeaderComp9 ==
    [ msgSeqNum   |-> [i \in 1 .. 4 |-> 0],
      senderSubId |-> [i \in 1 .. 4 |-> 0] ]

(* Request Header Comp at zero, then each field in turn at the values it is checked at *)
CheckedRequestHeaderComp9 ==
    { ZeroRequestHeaderComp9 }
        \cup { [ZeroRequestHeaderComp9 EXCEPT !.msgSeqNum = one] : one \in Sample(4) }
        \cup { [ZeroRequestHeaderComp9 EXCEPT !.senderSubId = one] : one \in Sample(4) }

(***************************************************************************)
(* Inquire Pre Trade Risk Limits Request: 34 bytes                         *)
(***************************************************************************)

InquirePreTradeRiskLimitsRequest ==
    [ networkMsgId       : Sample(8),
      pad2               : Sample(2),
      requestHeaderComp  : RequestHeaderComp9,
      marketSegmentId    : Sample(4),
      partyExecutingUnit : Sample(5),
      riskLimitGroup     : Sample(3),
      pad4               : Sample(4) ]

EncodeInquirePreTradeRiskLimitsRequest(message) ==
    message.networkMsgId
        \o message.pad2
        \o EncodeRequestHeaderComp9(message.requestHeaderComp)
        \o message.marketSegmentId
        \o message.partyExecutingUnit
        \o message.riskLimitGroup
        \o message.pad4

DecodeInquirePreTradeRiskLimitsRequest(bytes) ==
    LET networkMsgId == ReadBytes(bytes, 8) IN IF ~networkMsgId.ok THEN Fail ELSE
    LET pad2 == ReadBytes(networkMsgId.rest, 2) IN IF ~pad2.ok THEN Fail ELSE
    LET requestHeaderComp == DecodeRequestHeaderComp9(pad2.rest) IN IF ~requestHeaderComp.ok THEN Fail ELSE
    LET marketSegmentId == ReadBytes(requestHeaderComp.rest, 4) IN IF ~marketSegmentId.ok THEN Fail ELSE
    LET partyExecutingUnit == ReadBytes(marketSegmentId.rest, 5) IN IF ~partyExecutingUnit.ok THEN Fail ELSE
    LET riskLimitGroup == ReadBytes(partyExecutingUnit.rest, 3) IN IF ~riskLimitGroup.ok THEN Fail ELSE
    LET pad4 == ReadBytes(riskLimitGroup.rest, 4) IN IF ~pad4.ok THEN Fail ELSE
    Ok([ networkMsgId       |-> networkMsgId.value,
         pad2               |-> pad2.value,
         requestHeaderComp  |-> requestHeaderComp.value,
         marketSegmentId    |-> marketSegmentId.value,
         partyExecutingUnit |-> partyExecutingUnit.value,
         riskLimitGroup     |-> riskLimitGroup.value,
         pad4               |-> pad4.value ], pad4.rest)

ZeroInquirePreTradeRiskLimitsRequest ==
    [ networkMsgId       |-> [i \in 1 .. 8 |-> 0],
      pad2               |-> [i \in 1 .. 2 |-> 0],
      requestHeaderComp  |-> ZeroRequestHeaderComp9,
      marketSegmentId    |-> [i \in 1 .. 4 |-> 0],
      partyExecutingUnit |-> [i \in 1 .. 5 |-> 0],
      riskLimitGroup     |-> [i \in 1 .. 3 |-> 0],
      pad4               |-> [i \in 1 .. 4 |-> 0] ]

(* Inquire Pre Trade Risk Limits Request at zero, then each field in turn at the values it is checked at *)
CheckedInquirePreTradeRiskLimitsRequest ==
    { ZeroInquirePreTradeRiskLimitsRequest }
        \cup { [ZeroInquirePreTradeRiskLimitsRequest EXCEPT !.networkMsgId = one] : one \in Sample(8) }
        \cup { [ZeroInquirePreTradeRiskLimitsRequest EXCEPT !.pad2 = one] : one \in Sample(2) }
        \cup { [ZeroInquirePreTradeRiskLimitsRequest EXCEPT !.requestHeaderComp = one] : one \in CheckedRequestHeaderComp9 }
        \cup { [ZeroInquirePreTradeRiskLimitsRequest EXCEPT !.marketSegmentId = one] : one \in Sample(4) }
        \cup { [ZeroInquirePreTradeRiskLimitsRequest EXCEPT !.partyExecutingUnit = one] : one \in Sample(5) }
        \cup { [ZeroInquirePreTradeRiskLimitsRequest EXCEPT !.riskLimitGroup = one] : one \in Sample(3) }
        \cup { [ZeroInquirePreTradeRiskLimitsRequest EXCEPT !.pad4 = one] : one \in Sample(4) }

(***************************************************************************)
(* Request Header Comp: 8 bytes                                            *)
(***************************************************************************)

RequestHeaderComp10 ==
    [ msgSeqNum   : Sample(4),
      senderSubId : Sample(4) ]

EncodeRequestHeaderComp10(message) ==
    message.msgSeqNum
        \o message.senderSubId

DecodeRequestHeaderComp10(bytes) ==
    LET msgSeqNum == ReadBytes(bytes, 4) IN IF ~msgSeqNum.ok THEN Fail ELSE
    LET senderSubId == ReadBytes(msgSeqNum.rest, 4) IN IF ~senderSubId.ok THEN Fail ELSE
    Ok([ msgSeqNum   |-> msgSeqNum.value,
         senderSubId |-> senderSubId.value ], senderSubId.rest)

ZeroRequestHeaderComp10 ==
    [ msgSeqNum   |-> [i \in 1 .. 4 |-> 0],
      senderSubId |-> [i \in 1 .. 4 |-> 0] ]

(* Request Header Comp at zero, then each field in turn at the values it is checked at *)
CheckedRequestHeaderComp10 ==
    { ZeroRequestHeaderComp10 }
        \cup { [ZeroRequestHeaderComp10 EXCEPT !.msgSeqNum = one] : one \in Sample(4) }
        \cup { [ZeroRequestHeaderComp10 EXCEPT !.senderSubId = one] : one \in Sample(4) }

(***************************************************************************)
(* Inquire Session List Request: 18 bytes                                  *)
(***************************************************************************)

InquireSessionListRequest ==
    [ networkMsgId      : Sample(8),
      pad2              : Sample(2),
      requestHeaderComp : RequestHeaderComp10 ]

EncodeInquireSessionListRequest(message) ==
    message.networkMsgId
        \o message.pad2
        \o EncodeRequestHeaderComp10(message.requestHeaderComp)

DecodeInquireSessionListRequest(bytes) ==
    LET networkMsgId == ReadBytes(bytes, 8) IN IF ~networkMsgId.ok THEN Fail ELSE
    LET pad2 == ReadBytes(networkMsgId.rest, 2) IN IF ~pad2.ok THEN Fail ELSE
    LET requestHeaderComp == DecodeRequestHeaderComp10(pad2.rest) IN IF ~requestHeaderComp.ok THEN Fail ELSE
    Ok([ networkMsgId      |-> networkMsgId.value,
         pad2              |-> pad2.value,
         requestHeaderComp |-> requestHeaderComp.value ], requestHeaderComp.rest)

ZeroInquireSessionListRequest ==
    [ networkMsgId      |-> [i \in 1 .. 8 |-> 0],
      pad2              |-> [i \in 1 .. 2 |-> 0],
      requestHeaderComp |-> ZeroRequestHeaderComp10 ]

(* Inquire Session List Request at zero, then each field in turn at the values it is checked at *)
CheckedInquireSessionListRequest ==
    { ZeroInquireSessionListRequest }
        \cup { [ZeroInquireSessionListRequest EXCEPT !.networkMsgId = one] : one \in Sample(8) }
        \cup { [ZeroInquireSessionListRequest EXCEPT !.pad2 = one] : one \in Sample(2) }
        \cup { [ZeroInquireSessionListRequest EXCEPT !.requestHeaderComp = one] : one \in CheckedRequestHeaderComp10 }

(***************************************************************************)
(* Request Header Comp: 8 bytes                                            *)
(***************************************************************************)

RequestHeaderComp11 ==
    [ msgSeqNum   : Sample(4),
      senderSubId : Sample(4) ]

EncodeRequestHeaderComp11(message) ==
    message.msgSeqNum
        \o message.senderSubId

DecodeRequestHeaderComp11(bytes) ==
    LET msgSeqNum == ReadBytes(bytes, 4) IN IF ~msgSeqNum.ok THEN Fail ELSE
    LET senderSubId == ReadBytes(msgSeqNum.rest, 4) IN IF ~senderSubId.ok THEN Fail ELSE
    Ok([ msgSeqNum   |-> msgSeqNum.value,
         senderSubId |-> senderSubId.value ], senderSubId.rest)

ZeroRequestHeaderComp11 ==
    [ msgSeqNum   |-> [i \in 1 .. 4 |-> 0],
      senderSubId |-> [i \in 1 .. 4 |-> 0] ]

(* Request Header Comp at zero, then each field in turn at the values it is checked at *)
CheckedRequestHeaderComp11 ==
    { ZeroRequestHeaderComp11 }
        \cup { [ZeroRequestHeaderComp11 EXCEPT !.msgSeqNum = one] : one \in Sample(4) }
        \cup { [ZeroRequestHeaderComp11 EXCEPT !.senderSubId = one] : one \in Sample(4) }

(***************************************************************************)
(* Inquire User Request: 34 bytes                                          *)
(***************************************************************************)

InquireUserRequest ==
    [ networkMsgId        : Sample(8),
      pad2                : Sample(2),
      requestHeaderComp   : RequestHeaderComp11,
      lastEntityProcessed : Sample(16) ]

EncodeInquireUserRequest(message) ==
    message.networkMsgId
        \o message.pad2
        \o EncodeRequestHeaderComp11(message.requestHeaderComp)
        \o message.lastEntityProcessed

DecodeInquireUserRequest(bytes) ==
    LET networkMsgId == ReadBytes(bytes, 8) IN IF ~networkMsgId.ok THEN Fail ELSE
    LET pad2 == ReadBytes(networkMsgId.rest, 2) IN IF ~pad2.ok THEN Fail ELSE
    LET requestHeaderComp == DecodeRequestHeaderComp11(pad2.rest) IN IF ~requestHeaderComp.ok THEN Fail ELSE
    LET lastEntityProcessed == ReadBytes(requestHeaderComp.rest, 16) IN IF ~lastEntityProcessed.ok THEN Fail ELSE
    Ok([ networkMsgId        |-> networkMsgId.value,
         pad2                |-> pad2.value,
         requestHeaderComp   |-> requestHeaderComp.value,
         lastEntityProcessed |-> lastEntityProcessed.value ], lastEntityProcessed.rest)

ZeroInquireUserRequest ==
    [ networkMsgId        |-> [i \in 1 .. 8 |-> 0],
      pad2                |-> [i \in 1 .. 2 |-> 0],
      requestHeaderComp   |-> ZeroRequestHeaderComp11,
      lastEntityProcessed |-> [i \in 1 .. 16 |-> 0] ]

(* Inquire User Request at zero, then each field in turn at the values it is checked at *)
CheckedInquireUserRequest ==
    { ZeroInquireUserRequest }
        \cup { [ZeroInquireUserRequest EXCEPT !.networkMsgId = one] : one \in Sample(8) }
        \cup { [ZeroInquireUserRequest EXCEPT !.pad2 = one] : one \in Sample(2) }
        \cup { [ZeroInquireUserRequest EXCEPT !.requestHeaderComp = one] : one \in CheckedRequestHeaderComp11 }
        \cup { [ZeroInquireUserRequest EXCEPT !.lastEntityProcessed = one] : one \in Sample(16) }

(***************************************************************************)
(* Request Header Comp: 8 bytes                                            *)
(***************************************************************************)

RequestHeaderComp12 ==
    [ msgSeqNum   : Sample(4),
      senderSubId : Sample(4) ]

EncodeRequestHeaderComp12(message) ==
    message.msgSeqNum
        \o message.senderSubId

DecodeRequestHeaderComp12(bytes) ==
    LET msgSeqNum == ReadBytes(bytes, 4) IN IF ~msgSeqNum.ok THEN Fail ELSE
    LET senderSubId == ReadBytes(msgSeqNum.rest, 4) IN IF ~senderSubId.ok THEN Fail ELSE
    Ok([ msgSeqNum   |-> msgSeqNum.value,
         senderSubId |-> senderSubId.value ], senderSubId.rest)

ZeroRequestHeaderComp12 ==
    [ msgSeqNum   |-> [i \in 1 .. 4 |-> 0],
      senderSubId |-> [i \in 1 .. 4 |-> 0] ]

(* Request Header Comp at zero, then each field in turn at the values it is checked at *)
CheckedRequestHeaderComp12 ==
    { ZeroRequestHeaderComp12 }
        \cup { [ZeroRequestHeaderComp12 EXCEPT !.msgSeqNum = one] : one \in Sample(4) }
        \cup { [ZeroRequestHeaderComp12 EXCEPT !.senderSubId = one] : one \in Sample(4) }

(***************************************************************************)
(* Security Status Event Grp Comp: 16 bytes                                *)
(***************************************************************************)

SecurityStatusEventGrpComp ==
    [ eventPx   : Sample(8),
      eventDate : Sample(4),
      eventType : Sample(1),
      pad3      : Sample(3) ]

EncodeSecurityStatusEventGrpComp(message) ==
    message.eventPx
        \o message.eventDate
        \o message.eventType
        \o message.pad3

DecodeSecurityStatusEventGrpComp(bytes) ==
    LET eventPx == ReadBytes(bytes, 8) IN IF ~eventPx.ok THEN Fail ELSE
    LET eventDate == ReadBytes(eventPx.rest, 4) IN IF ~eventDate.ok THEN Fail ELSE
    LET eventType == ReadBytes(eventDate.rest, 1) IN IF ~eventType.ok THEN Fail ELSE
    LET pad3 == ReadBytes(eventType.rest, 3) IN IF ~pad3.ok THEN Fail ELSE
    Ok([ eventPx   |-> eventPx.value,
         eventDate |-> eventDate.value,
         eventType |-> eventType.value,
         pad3      |-> pad3.value ], pad3.rest)

ZeroSecurityStatusEventGrpComp ==
    [ eventPx   |-> [i \in 1 .. 8 |-> 0],
      eventDate |-> [i \in 1 .. 4 |-> 0],
      eventType |-> [i \in 1 .. 1 |-> 0],
      pad3      |-> [i \in 1 .. 3 |-> 0] ]

(* Security Status Event Grp Comp at zero, then each field in turn at the values it is checked at *)
CheckedSecurityStatusEventGrpComp ==
    { ZeroSecurityStatusEventGrpComp }
        \cup { [ZeroSecurityStatusEventGrpComp EXCEPT !.eventPx = one] : one \in Sample(8) }
        \cup { [ZeroSecurityStatusEventGrpComp EXCEPT !.eventDate = one] : one \in Sample(4) }
        \cup { [ZeroSecurityStatusEventGrpComp EXCEPT !.eventType = one] : one \in Sample(1) }
        \cup { [ZeroSecurityStatusEventGrpComp EXCEPT !.pad3 = one] : one \in Sample(3) }

(* A run of Security Status Event Grp Comp, written one after another *)
RECURSIVE EncodeSecurityStatusEventGrpCompList(_)
EncodeSecurityStatusEventGrpCompList(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeSecurityStatusEventGrpComp(Head(messages)) \o EncodeSecurityStatusEventGrpCompList(Tail(messages))

(* As many Security Status Event Grp Comp as the field that counts them says *)
RECURSIVE ReadSecurityStatusEventGrpCompList(_, _)
ReadSecurityStatusEventGrpCompList(bytes, count) ==
    IF count = 0
    THEN Ok(<< >>, bytes)
    ELSE LET one == DecodeSecurityStatusEventGrpComp(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadSecurityStatusEventGrpCompList(one.rest, count - 1)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Security Status Event Grp Comp of each kind, for the lists that carry them *)
OneSecurityStatusEventGrpComp == { ZeroSecurityStatusEventGrpComp }

(***************************************************************************)
(* Issuer Security State Change Request                                    *)
(***************************************************************************)

IssuerSecurityStateChangeRequest ==
    [ networkMsgId               : Sample(8),
      pad2                       : Sample(2),
      requestHeaderComp          : RequestHeaderComp12,
      securityId                 : Sample(8),
      transactTime               : Sample(8),
      marketSegmentId            : Sample(4),
      securityStatus             : Sample(1),
      soldOutIndicator           : Sample(1),
      pad1                       : Sample(1),
      securityStatusEventGrpComp : SampleLists(OneSecurityStatusEventGrpComp) ]

EncodeIssuerSecurityStateChangeRequest(message) ==
    message.networkMsgId
        \o message.pad2
        \o EncodeRequestHeaderComp12(message.requestHeaderComp)
        \o message.securityId
        \o message.transactTime
        \o message.marketSegmentId
        \o EncodeUIntBE(Len(message.securityStatusEventGrpComp), 1)
        \o message.securityStatus
        \o message.soldOutIndicator
        \o message.pad1
        \o EncodeSecurityStatusEventGrpCompList(message.securityStatusEventGrpComp)

DecodeIssuerSecurityStateChangeRequest(bytes) ==
    LET networkMsgId == ReadBytes(bytes, 8) IN IF ~networkMsgId.ok THEN Fail ELSE
    LET pad2 == ReadBytes(networkMsgId.rest, 2) IN IF ~pad2.ok THEN Fail ELSE
    LET requestHeaderComp == DecodeRequestHeaderComp12(pad2.rest) IN IF ~requestHeaderComp.ok THEN Fail ELSE
    LET securityId == ReadBytes(requestHeaderComp.rest, 8) IN IF ~securityId.ok THEN Fail ELSE
    LET transactTime == ReadBytes(securityId.rest, 8) IN IF ~transactTime.ok THEN Fail ELSE
    LET marketSegmentId == ReadBytes(transactTime.rest, 4) IN IF ~marketSegmentId.ok THEN Fail ELSE
    LET noEvents == ReadUIntBE(marketSegmentId.rest, 1) IN IF ~noEvents.ok THEN Fail ELSE
    LET securityStatus == ReadBytes(noEvents.rest, 1) IN IF ~securityStatus.ok THEN Fail ELSE
    LET soldOutIndicator == ReadBytes(securityStatus.rest, 1) IN IF ~soldOutIndicator.ok THEN Fail ELSE
    LET pad1 == ReadBytes(soldOutIndicator.rest, 1) IN IF ~pad1.ok THEN Fail ELSE
    LET securityStatusEventGrpComp == ReadSecurityStatusEventGrpCompList(pad1.rest, noEvents.value) IN IF ~securityStatusEventGrpComp.ok THEN Fail ELSE
    Ok([ networkMsgId               |-> networkMsgId.value,
         pad2                       |-> pad2.value,
         requestHeaderComp          |-> requestHeaderComp.value,
         securityId                 |-> securityId.value,
         transactTime               |-> transactTime.value,
         marketSegmentId            |-> marketSegmentId.value,
         securityStatus             |-> securityStatus.value,
         soldOutIndicator           |-> soldOutIndicator.value,
         pad1                       |-> pad1.value,
         securityStatusEventGrpComp |-> securityStatusEventGrpComp.value ], securityStatusEventGrpComp.rest)

ZeroIssuerSecurityStateChangeRequest ==
    [ networkMsgId               |-> [i \in 1 .. 8 |-> 0],
      pad2                       |-> [i \in 1 .. 2 |-> 0],
      requestHeaderComp          |-> ZeroRequestHeaderComp12,
      securityId                 |-> [i \in 1 .. 8 |-> 0],
      transactTime               |-> [i \in 1 .. 8 |-> 0],
      marketSegmentId            |-> [i \in 1 .. 4 |-> 0],
      securityStatus             |-> [i \in 1 .. 1 |-> 0],
      soldOutIndicator           |-> [i \in 1 .. 1 |-> 0],
      pad1                       |-> [i \in 1 .. 1 |-> 0],
      securityStatusEventGrpComp |-> << >> ]

(* Issuer Security State Change Request at zero, then each field in turn at the values it is checked at *)
CheckedIssuerSecurityStateChangeRequest ==
    { ZeroIssuerSecurityStateChangeRequest }
        \cup { [ZeroIssuerSecurityStateChangeRequest EXCEPT !.networkMsgId = one] : one \in Sample(8) }
        \cup { [ZeroIssuerSecurityStateChangeRequest EXCEPT !.pad2 = one] : one \in Sample(2) }
        \cup { [ZeroIssuerSecurityStateChangeRequest EXCEPT !.requestHeaderComp = one] : one \in CheckedRequestHeaderComp12 }
        \cup { [ZeroIssuerSecurityStateChangeRequest EXCEPT !.securityId = one] : one \in Sample(8) }
        \cup { [ZeroIssuerSecurityStateChangeRequest EXCEPT !.transactTime = one] : one \in Sample(8) }
        \cup { [ZeroIssuerSecurityStateChangeRequest EXCEPT !.marketSegmentId = one] : one \in Sample(4) }
        \cup { [ZeroIssuerSecurityStateChangeRequest EXCEPT !.securityStatus = one] : one \in Sample(1) }
        \cup { [ZeroIssuerSecurityStateChangeRequest EXCEPT !.soldOutIndicator = one] : one \in Sample(1) }
        \cup { [ZeroIssuerSecurityStateChangeRequest EXCEPT !.pad1 = one] : one \in Sample(1) }
        \cup { [ZeroIssuerSecurityStateChangeRequest EXCEPT !.securityStatusEventGrpComp = one] : one \in SampleLists(OneSecurityStatusEventGrpComp) }

(***************************************************************************)
(* Request Header Comp: 8 bytes                                            *)
(***************************************************************************)

RequestHeaderComp13 ==
    [ msgSeqNum   : Sample(4),
      senderSubId : Sample(4) ]

EncodeRequestHeaderComp13(message) ==
    message.msgSeqNum
        \o message.senderSubId

DecodeRequestHeaderComp13(bytes) ==
    LET msgSeqNum == ReadBytes(bytes, 4) IN IF ~msgSeqNum.ok THEN Fail ELSE
    LET senderSubId == ReadBytes(msgSeqNum.rest, 4) IN IF ~senderSubId.ok THEN Fail ELSE
    Ok([ msgSeqNum   |-> msgSeqNum.value,
         senderSubId |-> senderSubId.value ], senderSubId.rest)

ZeroRequestHeaderComp13 ==
    [ msgSeqNum   |-> [i \in 1 .. 4 |-> 0],
      senderSubId |-> [i \in 1 .. 4 |-> 0] ]

(* Request Header Comp at zero, then each field in turn at the values it is checked at *)
CheckedRequestHeaderComp13 ==
    { ZeroRequestHeaderComp13 }
        \cup { [ZeroRequestHeaderComp13 EXCEPT !.msgSeqNum = one] : one \in Sample(4) }
        \cup { [ZeroRequestHeaderComp13 EXCEPT !.senderSubId = one] : one \in Sample(4) }

(***************************************************************************)
(* Logon Request: 274 bytes                                                *)
(***************************************************************************)

LogonRequest ==
    [ networkMsgId             : Sample(8),
      pad2                     : Sample(2),
      requestHeaderComp        : RequestHeaderComp13,
      heartBtInt               : Sample(4),
      partyIdSessionId         : Sample(4),
      defaultCstmApplVerId     : Sample(30),
      password                 : Sample(32),
      applUsageOrders          : Sample(1),
      applUsageQuotes          : Sample(1),
      orderRoutingIndicator    : Sample(1),
      fixEngineName            : Sample(30),
      fixEngineVersion         : Sample(30),
      fixEngineVendor          : Sample(30),
      applicationSystemName    : Sample(30),
      applicationSystemVersion : Sample(30),
      applicationSystemVendor  : Sample(30),
      pad3                     : Sample(3) ]

EncodeLogonRequest(message) ==
    message.networkMsgId
        \o message.pad2
        \o EncodeRequestHeaderComp13(message.requestHeaderComp)
        \o message.heartBtInt
        \o message.partyIdSessionId
        \o message.defaultCstmApplVerId
        \o message.password
        \o message.applUsageOrders
        \o message.applUsageQuotes
        \o message.orderRoutingIndicator
        \o message.fixEngineName
        \o message.fixEngineVersion
        \o message.fixEngineVendor
        \o message.applicationSystemName
        \o message.applicationSystemVersion
        \o message.applicationSystemVendor
        \o message.pad3

DecodeLogonRequest(bytes) ==
    LET networkMsgId == ReadBytes(bytes, 8) IN IF ~networkMsgId.ok THEN Fail ELSE
    LET pad2 == ReadBytes(networkMsgId.rest, 2) IN IF ~pad2.ok THEN Fail ELSE
    LET requestHeaderComp == DecodeRequestHeaderComp13(pad2.rest) IN IF ~requestHeaderComp.ok THEN Fail ELSE
    LET heartBtInt == ReadBytes(requestHeaderComp.rest, 4) IN IF ~heartBtInt.ok THEN Fail ELSE
    LET partyIdSessionId == ReadBytes(heartBtInt.rest, 4) IN IF ~partyIdSessionId.ok THEN Fail ELSE
    LET defaultCstmApplVerId == ReadBytes(partyIdSessionId.rest, 30) IN IF ~defaultCstmApplVerId.ok THEN Fail ELSE
    LET password == ReadBytes(defaultCstmApplVerId.rest, 32) IN IF ~password.ok THEN Fail ELSE
    LET applUsageOrders == ReadBytes(password.rest, 1) IN IF ~applUsageOrders.ok THEN Fail ELSE
    LET applUsageQuotes == ReadBytes(applUsageOrders.rest, 1) IN IF ~applUsageQuotes.ok THEN Fail ELSE
    LET orderRoutingIndicator == ReadBytes(applUsageQuotes.rest, 1) IN IF ~orderRoutingIndicator.ok THEN Fail ELSE
    LET fixEngineName == ReadBytes(orderRoutingIndicator.rest, 30) IN IF ~fixEngineName.ok THEN Fail ELSE
    LET fixEngineVersion == ReadBytes(fixEngineName.rest, 30) IN IF ~fixEngineVersion.ok THEN Fail ELSE
    LET fixEngineVendor == ReadBytes(fixEngineVersion.rest, 30) IN IF ~fixEngineVendor.ok THEN Fail ELSE
    LET applicationSystemName == ReadBytes(fixEngineVendor.rest, 30) IN IF ~applicationSystemName.ok THEN Fail ELSE
    LET applicationSystemVersion == ReadBytes(applicationSystemName.rest, 30) IN IF ~applicationSystemVersion.ok THEN Fail ELSE
    LET applicationSystemVendor == ReadBytes(applicationSystemVersion.rest, 30) IN IF ~applicationSystemVendor.ok THEN Fail ELSE
    LET pad3 == ReadBytes(applicationSystemVendor.rest, 3) IN IF ~pad3.ok THEN Fail ELSE
    Ok([ networkMsgId             |-> networkMsgId.value,
         pad2                     |-> pad2.value,
         requestHeaderComp        |-> requestHeaderComp.value,
         heartBtInt               |-> heartBtInt.value,
         partyIdSessionId         |-> partyIdSessionId.value,
         defaultCstmApplVerId     |-> defaultCstmApplVerId.value,
         password                 |-> password.value,
         applUsageOrders          |-> applUsageOrders.value,
         applUsageQuotes          |-> applUsageQuotes.value,
         orderRoutingIndicator    |-> orderRoutingIndicator.value,
         fixEngineName            |-> fixEngineName.value,
         fixEngineVersion         |-> fixEngineVersion.value,
         fixEngineVendor          |-> fixEngineVendor.value,
         applicationSystemName    |-> applicationSystemName.value,
         applicationSystemVersion |-> applicationSystemVersion.value,
         applicationSystemVendor  |-> applicationSystemVendor.value,
         pad3                     |-> pad3.value ], pad3.rest)

ZeroLogonRequest ==
    [ networkMsgId             |-> [i \in 1 .. 8 |-> 0],
      pad2                     |-> [i \in 1 .. 2 |-> 0],
      requestHeaderComp        |-> ZeroRequestHeaderComp13,
      heartBtInt               |-> [i \in 1 .. 4 |-> 0],
      partyIdSessionId         |-> [i \in 1 .. 4 |-> 0],
      defaultCstmApplVerId     |-> [i \in 1 .. 30 |-> 0],
      password                 |-> [i \in 1 .. 32 |-> 0],
      applUsageOrders          |-> [i \in 1 .. 1 |-> 0],
      applUsageQuotes          |-> [i \in 1 .. 1 |-> 0],
      orderRoutingIndicator    |-> [i \in 1 .. 1 |-> 0],
      fixEngineName            |-> [i \in 1 .. 30 |-> 0],
      fixEngineVersion         |-> [i \in 1 .. 30 |-> 0],
      fixEngineVendor          |-> [i \in 1 .. 30 |-> 0],
      applicationSystemName    |-> [i \in 1 .. 30 |-> 0],
      applicationSystemVersion |-> [i \in 1 .. 30 |-> 0],
      applicationSystemVendor  |-> [i \in 1 .. 30 |-> 0],
      pad3                     |-> [i \in 1 .. 3 |-> 0] ]

(* Logon Request at zero, then each field in turn at the values it is checked at *)
CheckedLogonRequest ==
    { ZeroLogonRequest }
        \cup { [ZeroLogonRequest EXCEPT !.networkMsgId = one] : one \in Sample(8) }
        \cup { [ZeroLogonRequest EXCEPT !.pad2 = one] : one \in Sample(2) }
        \cup { [ZeroLogonRequest EXCEPT !.requestHeaderComp = one] : one \in CheckedRequestHeaderComp13 }
        \cup { [ZeroLogonRequest EXCEPT !.heartBtInt = one] : one \in Sample(4) }
        \cup { [ZeroLogonRequest EXCEPT !.partyIdSessionId = one] : one \in Sample(4) }
        \cup { [ZeroLogonRequest EXCEPT !.defaultCstmApplVerId = one] : one \in Sample(30) }
        \cup { [ZeroLogonRequest EXCEPT !.password = one] : one \in Sample(32) }
        \cup { [ZeroLogonRequest EXCEPT !.applUsageOrders = one] : one \in Sample(1) }
        \cup { [ZeroLogonRequest EXCEPT !.applUsageQuotes = one] : one \in Sample(1) }
        \cup { [ZeroLogonRequest EXCEPT !.orderRoutingIndicator = one] : one \in Sample(1) }
        \cup { [ZeroLogonRequest EXCEPT !.fixEngineName = one] : one \in Sample(30) }
        \cup { [ZeroLogonRequest EXCEPT !.fixEngineVersion = one] : one \in Sample(30) }
        \cup { [ZeroLogonRequest EXCEPT !.fixEngineVendor = one] : one \in Sample(30) }
        \cup { [ZeroLogonRequest EXCEPT !.applicationSystemName = one] : one \in Sample(30) }
        \cup { [ZeroLogonRequest EXCEPT !.applicationSystemVersion = one] : one \in Sample(30) }
        \cup { [ZeroLogonRequest EXCEPT !.applicationSystemVendor = one] : one \in Sample(30) }
        \cup { [ZeroLogonRequest EXCEPT !.pad3 = one] : one \in Sample(3) }

(***************************************************************************)
(* Request Header Comp: 8 bytes                                            *)
(***************************************************************************)

RequestHeaderComp14 ==
    [ msgSeqNum   : Sample(4),
      senderSubId : Sample(4) ]

EncodeRequestHeaderComp14(message) ==
    message.msgSeqNum
        \o message.senderSubId

DecodeRequestHeaderComp14(bytes) ==
    LET msgSeqNum == ReadBytes(bytes, 4) IN IF ~msgSeqNum.ok THEN Fail ELSE
    LET senderSubId == ReadBytes(msgSeqNum.rest, 4) IN IF ~senderSubId.ok THEN Fail ELSE
    Ok([ msgSeqNum   |-> msgSeqNum.value,
         senderSubId |-> senderSubId.value ], senderSubId.rest)

ZeroRequestHeaderComp14 ==
    [ msgSeqNum   |-> [i \in 1 .. 4 |-> 0],
      senderSubId |-> [i \in 1 .. 4 |-> 0] ]

(* Request Header Comp at zero, then each field in turn at the values it is checked at *)
CheckedRequestHeaderComp14 ==
    { ZeroRequestHeaderComp14 }
        \cup { [ZeroRequestHeaderComp14 EXCEPT !.msgSeqNum = one] : one \in Sample(4) }
        \cup { [ZeroRequestHeaderComp14 EXCEPT !.senderSubId = one] : one \in Sample(4) }

(***************************************************************************)
(* Logon Request Encrypted: 930 bytes                                      *)
(***************************************************************************)

LogonRequestEncrypted ==
    [ networkMsgId             : Sample(8),
      pad2                     : Sample(2),
      requestHeaderComp        : RequestHeaderComp14,
      heartBtInt               : Sample(4),
      partyIdSessionId         : Sample(4),
      defaultCstmApplVerId     : Sample(30),
      encryptedPassword        : Sample(684),
      applUsageOrders          : Sample(1),
      applUsageQuotes          : Sample(1),
      orderRoutingIndicator    : Sample(1),
      fixEngineName            : Sample(30),
      fixEngineVersion         : Sample(30),
      fixEngineVendor          : Sample(30),
      applicationSystemName    : Sample(30),
      applicationSystemVersion : Sample(30),
      applicationSystemVendor  : Sample(30),
      pad7                     : Sample(7) ]

EncodeLogonRequestEncrypted(message) ==
    message.networkMsgId
        \o message.pad2
        \o EncodeRequestHeaderComp14(message.requestHeaderComp)
        \o message.heartBtInt
        \o message.partyIdSessionId
        \o message.defaultCstmApplVerId
        \o message.encryptedPassword
        \o message.applUsageOrders
        \o message.applUsageQuotes
        \o message.orderRoutingIndicator
        \o message.fixEngineName
        \o message.fixEngineVersion
        \o message.fixEngineVendor
        \o message.applicationSystemName
        \o message.applicationSystemVersion
        \o message.applicationSystemVendor
        \o message.pad7

DecodeLogonRequestEncrypted(bytes) ==
    LET networkMsgId == ReadBytes(bytes, 8) IN IF ~networkMsgId.ok THEN Fail ELSE
    LET pad2 == ReadBytes(networkMsgId.rest, 2) IN IF ~pad2.ok THEN Fail ELSE
    LET requestHeaderComp == DecodeRequestHeaderComp14(pad2.rest) IN IF ~requestHeaderComp.ok THEN Fail ELSE
    LET heartBtInt == ReadBytes(requestHeaderComp.rest, 4) IN IF ~heartBtInt.ok THEN Fail ELSE
    LET partyIdSessionId == ReadBytes(heartBtInt.rest, 4) IN IF ~partyIdSessionId.ok THEN Fail ELSE
    LET defaultCstmApplVerId == ReadBytes(partyIdSessionId.rest, 30) IN IF ~defaultCstmApplVerId.ok THEN Fail ELSE
    LET encryptedPassword == ReadBytes(defaultCstmApplVerId.rest, 684) IN IF ~encryptedPassword.ok THEN Fail ELSE
    LET applUsageOrders == ReadBytes(encryptedPassword.rest, 1) IN IF ~applUsageOrders.ok THEN Fail ELSE
    LET applUsageQuotes == ReadBytes(applUsageOrders.rest, 1) IN IF ~applUsageQuotes.ok THEN Fail ELSE
    LET orderRoutingIndicator == ReadBytes(applUsageQuotes.rest, 1) IN IF ~orderRoutingIndicator.ok THEN Fail ELSE
    LET fixEngineName == ReadBytes(orderRoutingIndicator.rest, 30) IN IF ~fixEngineName.ok THEN Fail ELSE
    LET fixEngineVersion == ReadBytes(fixEngineName.rest, 30) IN IF ~fixEngineVersion.ok THEN Fail ELSE
    LET fixEngineVendor == ReadBytes(fixEngineVersion.rest, 30) IN IF ~fixEngineVendor.ok THEN Fail ELSE
    LET applicationSystemName == ReadBytes(fixEngineVendor.rest, 30) IN IF ~applicationSystemName.ok THEN Fail ELSE
    LET applicationSystemVersion == ReadBytes(applicationSystemName.rest, 30) IN IF ~applicationSystemVersion.ok THEN Fail ELSE
    LET applicationSystemVendor == ReadBytes(applicationSystemVersion.rest, 30) IN IF ~applicationSystemVendor.ok THEN Fail ELSE
    LET pad7 == ReadBytes(applicationSystemVendor.rest, 7) IN IF ~pad7.ok THEN Fail ELSE
    Ok([ networkMsgId             |-> networkMsgId.value,
         pad2                     |-> pad2.value,
         requestHeaderComp        |-> requestHeaderComp.value,
         heartBtInt               |-> heartBtInt.value,
         partyIdSessionId         |-> partyIdSessionId.value,
         defaultCstmApplVerId     |-> defaultCstmApplVerId.value,
         encryptedPassword        |-> encryptedPassword.value,
         applUsageOrders          |-> applUsageOrders.value,
         applUsageQuotes          |-> applUsageQuotes.value,
         orderRoutingIndicator    |-> orderRoutingIndicator.value,
         fixEngineName            |-> fixEngineName.value,
         fixEngineVersion         |-> fixEngineVersion.value,
         fixEngineVendor          |-> fixEngineVendor.value,
         applicationSystemName    |-> applicationSystemName.value,
         applicationSystemVersion |-> applicationSystemVersion.value,
         applicationSystemVendor  |-> applicationSystemVendor.value,
         pad7                     |-> pad7.value ], pad7.rest)

ZeroLogonRequestEncrypted ==
    [ networkMsgId             |-> [i \in 1 .. 8 |-> 0],
      pad2                     |-> [i \in 1 .. 2 |-> 0],
      requestHeaderComp        |-> ZeroRequestHeaderComp14,
      heartBtInt               |-> [i \in 1 .. 4 |-> 0],
      partyIdSessionId         |-> [i \in 1 .. 4 |-> 0],
      defaultCstmApplVerId     |-> [i \in 1 .. 30 |-> 0],
      encryptedPassword        |-> [i \in 1 .. 684 |-> 0],
      applUsageOrders          |-> [i \in 1 .. 1 |-> 0],
      applUsageQuotes          |-> [i \in 1 .. 1 |-> 0],
      orderRoutingIndicator    |-> [i \in 1 .. 1 |-> 0],
      fixEngineName            |-> [i \in 1 .. 30 |-> 0],
      fixEngineVersion         |-> [i \in 1 .. 30 |-> 0],
      fixEngineVendor          |-> [i \in 1 .. 30 |-> 0],
      applicationSystemName    |-> [i \in 1 .. 30 |-> 0],
      applicationSystemVersion |-> [i \in 1 .. 30 |-> 0],
      applicationSystemVendor  |-> [i \in 1 .. 30 |-> 0],
      pad7                     |-> [i \in 1 .. 7 |-> 0] ]

(* Logon Request Encrypted at zero, then each field in turn at the values it is checked at *)
CheckedLogonRequestEncrypted ==
    { ZeroLogonRequestEncrypted }
        \cup { [ZeroLogonRequestEncrypted EXCEPT !.networkMsgId = one] : one \in Sample(8) }
        \cup { [ZeroLogonRequestEncrypted EXCEPT !.pad2 = one] : one \in Sample(2) }
        \cup { [ZeroLogonRequestEncrypted EXCEPT !.requestHeaderComp = one] : one \in CheckedRequestHeaderComp14 }
        \cup { [ZeroLogonRequestEncrypted EXCEPT !.heartBtInt = one] : one \in Sample(4) }
        \cup { [ZeroLogonRequestEncrypted EXCEPT !.partyIdSessionId = one] : one \in Sample(4) }
        \cup { [ZeroLogonRequestEncrypted EXCEPT !.defaultCstmApplVerId = one] : one \in Sample(30) }
        \cup { [ZeroLogonRequestEncrypted EXCEPT !.encryptedPassword = one] : one \in Sample(684) }
        \cup { [ZeroLogonRequestEncrypted EXCEPT !.applUsageOrders = one] : one \in Sample(1) }
        \cup { [ZeroLogonRequestEncrypted EXCEPT !.applUsageQuotes = one] : one \in Sample(1) }
        \cup { [ZeroLogonRequestEncrypted EXCEPT !.orderRoutingIndicator = one] : one \in Sample(1) }
        \cup { [ZeroLogonRequestEncrypted EXCEPT !.fixEngineName = one] : one \in Sample(30) }
        \cup { [ZeroLogonRequestEncrypted EXCEPT !.fixEngineVersion = one] : one \in Sample(30) }
        \cup { [ZeroLogonRequestEncrypted EXCEPT !.fixEngineVendor = one] : one \in Sample(30) }
        \cup { [ZeroLogonRequestEncrypted EXCEPT !.applicationSystemName = one] : one \in Sample(30) }
        \cup { [ZeroLogonRequestEncrypted EXCEPT !.applicationSystemVersion = one] : one \in Sample(30) }
        \cup { [ZeroLogonRequestEncrypted EXCEPT !.applicationSystemVendor = one] : one \in Sample(30) }
        \cup { [ZeroLogonRequestEncrypted EXCEPT !.pad7 = one] : one \in Sample(7) }

(***************************************************************************)
(* Request Header Comp: 8 bytes                                            *)
(***************************************************************************)

RequestHeaderComp15 ==
    [ msgSeqNum   : Sample(4),
      senderSubId : Sample(4) ]

EncodeRequestHeaderComp15(message) ==
    message.msgSeqNum
        \o message.senderSubId

DecodeRequestHeaderComp15(bytes) ==
    LET msgSeqNum == ReadBytes(bytes, 4) IN IF ~msgSeqNum.ok THEN Fail ELSE
    LET senderSubId == ReadBytes(msgSeqNum.rest, 4) IN IF ~senderSubId.ok THEN Fail ELSE
    Ok([ msgSeqNum   |-> msgSeqNum.value,
         senderSubId |-> senderSubId.value ], senderSubId.rest)

ZeroRequestHeaderComp15 ==
    [ msgSeqNum   |-> [i \in 1 .. 4 |-> 0],
      senderSubId |-> [i \in 1 .. 4 |-> 0] ]

(* Request Header Comp at zero, then each field in turn at the values it is checked at *)
CheckedRequestHeaderComp15 ==
    { ZeroRequestHeaderComp15 }
        \cup { [ZeroRequestHeaderComp15 EXCEPT !.msgSeqNum = one] : one \in Sample(4) }
        \cup { [ZeroRequestHeaderComp15 EXCEPT !.senderSubId = one] : one \in Sample(4) }

(***************************************************************************)
(* Logout Request: 18 bytes                                                *)
(***************************************************************************)

LogoutRequest ==
    [ networkMsgId      : Sample(8),
      pad2              : Sample(2),
      requestHeaderComp : RequestHeaderComp15 ]

EncodeLogoutRequest(message) ==
    message.networkMsgId
        \o message.pad2
        \o EncodeRequestHeaderComp15(message.requestHeaderComp)

DecodeLogoutRequest(bytes) ==
    LET networkMsgId == ReadBytes(bytes, 8) IN IF ~networkMsgId.ok THEN Fail ELSE
    LET pad2 == ReadBytes(networkMsgId.rest, 2) IN IF ~pad2.ok THEN Fail ELSE
    LET requestHeaderComp == DecodeRequestHeaderComp15(pad2.rest) IN IF ~requestHeaderComp.ok THEN Fail ELSE
    Ok([ networkMsgId      |-> networkMsgId.value,
         pad2              |-> pad2.value,
         requestHeaderComp |-> requestHeaderComp.value ], requestHeaderComp.rest)

ZeroLogoutRequest ==
    [ networkMsgId      |-> [i \in 1 .. 8 |-> 0],
      pad2              |-> [i \in 1 .. 2 |-> 0],
      requestHeaderComp |-> ZeroRequestHeaderComp15 ]

(* Logout Request at zero, then each field in turn at the values it is checked at *)
CheckedLogoutRequest ==
    { ZeroLogoutRequest }
        \cup { [ZeroLogoutRequest EXCEPT !.networkMsgId = one] : one \in Sample(8) }
        \cup { [ZeroLogoutRequest EXCEPT !.pad2 = one] : one \in Sample(2) }
        \cup { [ZeroLogoutRequest EXCEPT !.requestHeaderComp = one] : one \in CheckedRequestHeaderComp15 }

(***************************************************************************)
(* Request Header Comp: 8 bytes                                            *)
(***************************************************************************)

RequestHeaderComp16 ==
    [ msgSeqNum   : Sample(4),
      senderSubId : Sample(4) ]

EncodeRequestHeaderComp16(message) ==
    message.msgSeqNum
        \o message.senderSubId

DecodeRequestHeaderComp16(bytes) ==
    LET msgSeqNum == ReadBytes(bytes, 4) IN IF ~msgSeqNum.ok THEN Fail ELSE
    LET senderSubId == ReadBytes(msgSeqNum.rest, 4) IN IF ~senderSubId.ok THEN Fail ELSE
    Ok([ msgSeqNum   |-> msgSeqNum.value,
         senderSubId |-> senderSubId.value ], senderSubId.rest)

ZeroRequestHeaderComp16 ==
    [ msgSeqNum   |-> [i \in 1 .. 4 |-> 0],
      senderSubId |-> [i \in 1 .. 4 |-> 0] ]

(* Request Header Comp at zero, then each field in turn at the values it is checked at *)
CheckedRequestHeaderComp16 ==
    { ZeroRequestHeaderComp16 }
        \cup { [ZeroRequestHeaderComp16 EXCEPT !.msgSeqNum = one] : one \in Sample(4) }
        \cup { [ZeroRequestHeaderComp16 EXCEPT !.senderSubId = one] : one \in Sample(4) }

(***************************************************************************)
(* Quote Entry Grp Comp: 40 bytes                                          *)
(***************************************************************************)

QuoteEntryGrpComp ==
    [ securityId : Sample(8),
      bidPx      : Sample(8),
      bidSize    : Sample(8),
      offerPx    : Sample(8),
      offerSize  : Sample(8) ]

EncodeQuoteEntryGrpComp(message) ==
    message.securityId
        \o message.bidPx
        \o message.bidSize
        \o message.offerPx
        \o message.offerSize

DecodeQuoteEntryGrpComp(bytes) ==
    LET securityId == ReadBytes(bytes, 8) IN IF ~securityId.ok THEN Fail ELSE
    LET bidPx == ReadBytes(securityId.rest, 8) IN IF ~bidPx.ok THEN Fail ELSE
    LET bidSize == ReadBytes(bidPx.rest, 8) IN IF ~bidSize.ok THEN Fail ELSE
    LET offerPx == ReadBytes(bidSize.rest, 8) IN IF ~offerPx.ok THEN Fail ELSE
    LET offerSize == ReadBytes(offerPx.rest, 8) IN IF ~offerSize.ok THEN Fail ELSE
    Ok([ securityId |-> securityId.value,
         bidPx      |-> bidPx.value,
         bidSize    |-> bidSize.value,
         offerPx    |-> offerPx.value,
         offerSize  |-> offerSize.value ], offerSize.rest)

ZeroQuoteEntryGrpComp ==
    [ securityId |-> [i \in 1 .. 8 |-> 0],
      bidPx      |-> [i \in 1 .. 8 |-> 0],
      bidSize    |-> [i \in 1 .. 8 |-> 0],
      offerPx    |-> [i \in 1 .. 8 |-> 0],
      offerSize  |-> [i \in 1 .. 8 |-> 0] ]

(* Quote Entry Grp Comp at zero, then each field in turn at the values it is checked at *)
CheckedQuoteEntryGrpComp ==
    { ZeroQuoteEntryGrpComp }
        \cup { [ZeroQuoteEntryGrpComp EXCEPT !.securityId = one] : one \in Sample(8) }
        \cup { [ZeroQuoteEntryGrpComp EXCEPT !.bidPx = one] : one \in Sample(8) }
        \cup { [ZeroQuoteEntryGrpComp EXCEPT !.bidSize = one] : one \in Sample(8) }
        \cup { [ZeroQuoteEntryGrpComp EXCEPT !.offerPx = one] : one \in Sample(8) }
        \cup { [ZeroQuoteEntryGrpComp EXCEPT !.offerSize = one] : one \in Sample(8) }

(* A run of Quote Entry Grp Comp, written one after another *)
RECURSIVE EncodeQuoteEntryGrpCompList(_)
EncodeQuoteEntryGrpCompList(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeQuoteEntryGrpComp(Head(messages)) \o EncodeQuoteEntryGrpCompList(Tail(messages))

(* As many Quote Entry Grp Comp as the field that counts them says *)
RECURSIVE ReadQuoteEntryGrpCompList(_, _)
ReadQuoteEntryGrpCompList(bytes, count) ==
    IF count = 0
    THEN Ok(<< >>, bytes)
    ELSE LET one == DecodeQuoteEntryGrpComp(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadQuoteEntryGrpCompList(one.rest, count - 1)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Quote Entry Grp Comp of each kind, for the lists that carry them *)
OneQuoteEntryGrpComp == { ZeroQuoteEntryGrpComp }

(***************************************************************************)
(* Mass Quote Request                                                      *)
(***************************************************************************)

MassQuoteRequest ==
    [ networkMsgId                            : Sample(8),
      pad2                                    : Sample(2),
      requestHeaderComp                       : RequestHeaderComp16,
      quoteId                                 : Sample(8),
      partyIdInvestmentDecisionMaker          : Sample(8),
      executingTrader                         : Sample(8),
      marketSegmentId                         : Sample(4),
      matchInstCrossId                        : Sample(4),
      enrichmentRuleId                        : Sample(2),
      crossMatchInstruction                   : Sample(1),
      priceValidityCheckType                  : Sample(1),
      valueCheckTypeValue                     : Sample(1),
      valueCheckTypeQuantity                  : Sample(1),
      quoteSizeType                           : Sample(1),
      quoteType                               : Sample(1),
      tradingCapacity                         : Sample(1),
      orderAttributeLiquidityProvision        : Sample(1),
      partyIdInvestmentDecisionMakerQualifier : Sample(1),
      executingTraderQualifier                : Sample(1),
      pad3                                    : Sample(3),
      quoteEntryGrpComp                       : SampleLists(OneQuoteEntryGrpComp) ]

EncodeMassQuoteRequest(message) ==
    message.networkMsgId
        \o message.pad2
        \o EncodeRequestHeaderComp16(message.requestHeaderComp)
        \o message.quoteId
        \o message.partyIdInvestmentDecisionMaker
        \o message.executingTrader
        \o message.marketSegmentId
        \o message.matchInstCrossId
        \o message.enrichmentRuleId
        \o message.crossMatchInstruction
        \o message.priceValidityCheckType
        \o message.valueCheckTypeValue
        \o message.valueCheckTypeQuantity
        \o message.quoteSizeType
        \o message.quoteType
        \o message.tradingCapacity
        \o message.orderAttributeLiquidityProvision
        \o EncodeUIntBE(Len(message.quoteEntryGrpComp), 1)
        \o message.partyIdInvestmentDecisionMakerQualifier
        \o message.executingTraderQualifier
        \o message.pad3
        \o EncodeQuoteEntryGrpCompList(message.quoteEntryGrpComp)

DecodeMassQuoteRequest(bytes) ==
    LET networkMsgId == ReadBytes(bytes, 8) IN IF ~networkMsgId.ok THEN Fail ELSE
    LET pad2 == ReadBytes(networkMsgId.rest, 2) IN IF ~pad2.ok THEN Fail ELSE
    LET requestHeaderComp == DecodeRequestHeaderComp16(pad2.rest) IN IF ~requestHeaderComp.ok THEN Fail ELSE
    LET quoteId == ReadBytes(requestHeaderComp.rest, 8) IN IF ~quoteId.ok THEN Fail ELSE
    LET partyIdInvestmentDecisionMaker == ReadBytes(quoteId.rest, 8) IN IF ~partyIdInvestmentDecisionMaker.ok THEN Fail ELSE
    LET executingTrader == ReadBytes(partyIdInvestmentDecisionMaker.rest, 8) IN IF ~executingTrader.ok THEN Fail ELSE
    LET marketSegmentId == ReadBytes(executingTrader.rest, 4) IN IF ~marketSegmentId.ok THEN Fail ELSE
    LET matchInstCrossId == ReadBytes(marketSegmentId.rest, 4) IN IF ~matchInstCrossId.ok THEN Fail ELSE
    LET enrichmentRuleId == ReadBytes(matchInstCrossId.rest, 2) IN IF ~enrichmentRuleId.ok THEN Fail ELSE
    LET crossMatchInstruction == ReadBytes(enrichmentRuleId.rest, 1) IN IF ~crossMatchInstruction.ok THEN Fail ELSE
    LET priceValidityCheckType == ReadBytes(crossMatchInstruction.rest, 1) IN IF ~priceValidityCheckType.ok THEN Fail ELSE
    LET valueCheckTypeValue == ReadBytes(priceValidityCheckType.rest, 1) IN IF ~valueCheckTypeValue.ok THEN Fail ELSE
    LET valueCheckTypeQuantity == ReadBytes(valueCheckTypeValue.rest, 1) IN IF ~valueCheckTypeQuantity.ok THEN Fail ELSE
    LET quoteSizeType == ReadBytes(valueCheckTypeQuantity.rest, 1) IN IF ~quoteSizeType.ok THEN Fail ELSE
    LET quoteType == ReadBytes(quoteSizeType.rest, 1) IN IF ~quoteType.ok THEN Fail ELSE
    LET tradingCapacity == ReadBytes(quoteType.rest, 1) IN IF ~tradingCapacity.ok THEN Fail ELSE
    LET orderAttributeLiquidityProvision == ReadBytes(tradingCapacity.rest, 1) IN IF ~orderAttributeLiquidityProvision.ok THEN Fail ELSE
    LET noQuoteEntries == ReadUIntBE(orderAttributeLiquidityProvision.rest, 1) IN IF ~noQuoteEntries.ok THEN Fail ELSE
    LET partyIdInvestmentDecisionMakerQualifier == ReadBytes(noQuoteEntries.rest, 1) IN IF ~partyIdInvestmentDecisionMakerQualifier.ok THEN Fail ELSE
    LET executingTraderQualifier == ReadBytes(partyIdInvestmentDecisionMakerQualifier.rest, 1) IN IF ~executingTraderQualifier.ok THEN Fail ELSE
    LET pad3 == ReadBytes(executingTraderQualifier.rest, 3) IN IF ~pad3.ok THEN Fail ELSE
    LET quoteEntryGrpComp == ReadQuoteEntryGrpCompList(pad3.rest, noQuoteEntries.value) IN IF ~quoteEntryGrpComp.ok THEN Fail ELSE
    Ok([ networkMsgId                            |-> networkMsgId.value,
         pad2                                    |-> pad2.value,
         requestHeaderComp                       |-> requestHeaderComp.value,
         quoteId                                 |-> quoteId.value,
         partyIdInvestmentDecisionMaker          |-> partyIdInvestmentDecisionMaker.value,
         executingTrader                         |-> executingTrader.value,
         marketSegmentId                         |-> marketSegmentId.value,
         matchInstCrossId                        |-> matchInstCrossId.value,
         enrichmentRuleId                        |-> enrichmentRuleId.value,
         crossMatchInstruction                   |-> crossMatchInstruction.value,
         priceValidityCheckType                  |-> priceValidityCheckType.value,
         valueCheckTypeValue                     |-> valueCheckTypeValue.value,
         valueCheckTypeQuantity                  |-> valueCheckTypeQuantity.value,
         quoteSizeType                           |-> quoteSizeType.value,
         quoteType                               |-> quoteType.value,
         tradingCapacity                         |-> tradingCapacity.value,
         orderAttributeLiquidityProvision        |-> orderAttributeLiquidityProvision.value,
         partyIdInvestmentDecisionMakerQualifier |-> partyIdInvestmentDecisionMakerQualifier.value,
         executingTraderQualifier                |-> executingTraderQualifier.value,
         pad3                                    |-> pad3.value,
         quoteEntryGrpComp                       |-> quoteEntryGrpComp.value ], quoteEntryGrpComp.rest)

ZeroMassQuoteRequest ==
    [ networkMsgId                            |-> [i \in 1 .. 8 |-> 0],
      pad2                                    |-> [i \in 1 .. 2 |-> 0],
      requestHeaderComp                       |-> ZeroRequestHeaderComp16,
      quoteId                                 |-> [i \in 1 .. 8 |-> 0],
      partyIdInvestmentDecisionMaker          |-> [i \in 1 .. 8 |-> 0],
      executingTrader                         |-> [i \in 1 .. 8 |-> 0],
      marketSegmentId                         |-> [i \in 1 .. 4 |-> 0],
      matchInstCrossId                        |-> [i \in 1 .. 4 |-> 0],
      enrichmentRuleId                        |-> [i \in 1 .. 2 |-> 0],
      crossMatchInstruction                   |-> [i \in 1 .. 1 |-> 0],
      priceValidityCheckType                  |-> [i \in 1 .. 1 |-> 0],
      valueCheckTypeValue                     |-> [i \in 1 .. 1 |-> 0],
      valueCheckTypeQuantity                  |-> [i \in 1 .. 1 |-> 0],
      quoteSizeType                           |-> [i \in 1 .. 1 |-> 0],
      quoteType                               |-> [i \in 1 .. 1 |-> 0],
      tradingCapacity                         |-> [i \in 1 .. 1 |-> 0],
      orderAttributeLiquidityProvision        |-> [i \in 1 .. 1 |-> 0],
      partyIdInvestmentDecisionMakerQualifier |-> [i \in 1 .. 1 |-> 0],
      executingTraderQualifier                |-> [i \in 1 .. 1 |-> 0],
      pad3                                    |-> [i \in 1 .. 3 |-> 0],
      quoteEntryGrpComp                       |-> << >> ]

(* Mass Quote Request at zero, then each field in turn at the values it is checked at *)
CheckedMassQuoteRequest ==
    { ZeroMassQuoteRequest }
        \cup { [ZeroMassQuoteRequest EXCEPT !.networkMsgId = one] : one \in Sample(8) }
        \cup { [ZeroMassQuoteRequest EXCEPT !.pad2 = one] : one \in Sample(2) }
        \cup { [ZeroMassQuoteRequest EXCEPT !.requestHeaderComp = one] : one \in CheckedRequestHeaderComp16 }
        \cup { [ZeroMassQuoteRequest EXCEPT !.quoteId = one] : one \in Sample(8) }
        \cup { [ZeroMassQuoteRequest EXCEPT !.partyIdInvestmentDecisionMaker = one] : one \in Sample(8) }
        \cup { [ZeroMassQuoteRequest EXCEPT !.executingTrader = one] : one \in Sample(8) }
        \cup { [ZeroMassQuoteRequest EXCEPT !.marketSegmentId = one] : one \in Sample(4) }
        \cup { [ZeroMassQuoteRequest EXCEPT !.matchInstCrossId = one] : one \in Sample(4) }
        \cup { [ZeroMassQuoteRequest EXCEPT !.enrichmentRuleId = one] : one \in Sample(2) }
        \cup { [ZeroMassQuoteRequest EXCEPT !.crossMatchInstruction = one] : one \in Sample(1) }
        \cup { [ZeroMassQuoteRequest EXCEPT !.priceValidityCheckType = one] : one \in Sample(1) }
        \cup { [ZeroMassQuoteRequest EXCEPT !.valueCheckTypeValue = one] : one \in Sample(1) }
        \cup { [ZeroMassQuoteRequest EXCEPT !.valueCheckTypeQuantity = one] : one \in Sample(1) }
        \cup { [ZeroMassQuoteRequest EXCEPT !.quoteSizeType = one] : one \in Sample(1) }
        \cup { [ZeroMassQuoteRequest EXCEPT !.quoteType = one] : one \in Sample(1) }
        \cup { [ZeroMassQuoteRequest EXCEPT !.tradingCapacity = one] : one \in Sample(1) }
        \cup { [ZeroMassQuoteRequest EXCEPT !.orderAttributeLiquidityProvision = one] : one \in Sample(1) }
        \cup { [ZeroMassQuoteRequest EXCEPT !.partyIdInvestmentDecisionMakerQualifier = one] : one \in Sample(1) }
        \cup { [ZeroMassQuoteRequest EXCEPT !.executingTraderQualifier = one] : one \in Sample(1) }
        \cup { [ZeroMassQuoteRequest EXCEPT !.pad3 = one] : one \in Sample(3) }
        \cup { [ZeroMassQuoteRequest EXCEPT !.quoteEntryGrpComp = one] : one \in SampleLists(OneQuoteEntryGrpComp) }

(***************************************************************************)
(* Request Header Comp: 8 bytes                                            *)
(***************************************************************************)

RequestHeaderComp17 ==
    [ msgSeqNum   : Sample(4),
      senderSubId : Sample(4) ]

EncodeRequestHeaderComp17(message) ==
    message.msgSeqNum
        \o message.senderSubId

DecodeRequestHeaderComp17(bytes) ==
    LET msgSeqNum == ReadBytes(bytes, 4) IN IF ~msgSeqNum.ok THEN Fail ELSE
    LET senderSubId == ReadBytes(msgSeqNum.rest, 4) IN IF ~senderSubId.ok THEN Fail ELSE
    Ok([ msgSeqNum   |-> msgSeqNum.value,
         senderSubId |-> senderSubId.value ], senderSubId.rest)

ZeroRequestHeaderComp17 ==
    [ msgSeqNum   |-> [i \in 1 .. 4 |-> 0],
      senderSubId |-> [i \in 1 .. 4 |-> 0] ]

(* Request Header Comp at zero, then each field in turn at the values it is checked at *)
CheckedRequestHeaderComp17 ==
    { ZeroRequestHeaderComp17 }
        \cup { [ZeroRequestHeaderComp17 EXCEPT !.msgSeqNum = one] : one \in Sample(4) }
        \cup { [ZeroRequestHeaderComp17 EXCEPT !.senderSubId = one] : one \in Sample(4) }

(***************************************************************************)
(* Modify Order Request: 258 bytes                                         *)
(***************************************************************************)

ModifyOrderRequest ==
    [ networkMsgId                            : Sample(8),
      pad2                                    : Sample(2),
      requestHeaderComp                       : RequestHeaderComp17,
      orderId                                 : Sample(8),
      displayQty                              : Sample(8),
      displayLowQty                           : Sample(8),
      displayHighQty                          : Sample(8),
      clOrdId                                 : Sample(8),
      origClOrdId                             : Sample(8),
      stopPx                                  : Sample(8),
      pegOffsetValueAbs                       : Sample(8),
      pegOffsetValuePct                       : Sample(8),
      partyIdClientId                         : Sample(8),
      executingTrader                         : Sample(8),
      matchInstCrossId                        : Sample(4),
      expireDate                              : Sample(4),
      targetPartyIdSessionId                  : Sample(4),
      tradingSessionSubId                     : Sample(1),
      stopPxIndicator                         : Sample(1),
      ownershipIndicator                      : Sample(1),
      partyExecutingFirm                      : Sample(5),
      partyExecutingTrader                    : Sample(6),
      applSeqIndicator                        : Sample(1),
      ordType                                 : Sample(1),
      priceValidityCheckType                  : Sample(1),
      valueCheckTypeValue                     : Sample(1),
      valueCheckTypeQuantity                  : Sample(1),
      orderOrigination                        : Sample(1),
      freeText1                               : Sample(12),
      freeText2                               : Sample(12),
      freeText4                               : Sample(16),
      fixClOrdId                              : Sample(20),
      executingTraderQualifier                : Sample(1),
      partyIdInvestmentDecisionMakerQualifier : Sample(1),
      pad2v3                                  : Sample(2),
      partyIdInvestmentDecisionMaker          : Sample(8),
      orderAttributeLiquidityProvision        : Sample(1),
      tradingCapacity                         : Sample(1),
      crossMatchInstruction                   : Sample(1),
      pad1                                    : Sample(1),
      marketSegmentId                         : Sample(4),
      securityId                              : Sample(8),
      minQty                                  : Sample(8),
      orderQty                                : Sample(8),
      price                                   : Sample(8),
      side                                    : Sample(1),
      execInst                                : Sample(1),
      timeInForce                             : Sample(1),
      midPointType                            : Sample(1),
      checkSumCorrection                      : Sample(2),
      pad2v1                                  : Sample(2) ]

EncodeModifyOrderRequest(message) ==
    message.networkMsgId
        \o message.pad2
        \o EncodeRequestHeaderComp17(message.requestHeaderComp)
        \o message.orderId
        \o message.displayQty
        \o message.displayLowQty
        \o message.displayHighQty
        \o message.clOrdId
        \o message.origClOrdId
        \o message.stopPx
        \o message.pegOffsetValueAbs
        \o message.pegOffsetValuePct
        \o message.partyIdClientId
        \o message.executingTrader
        \o message.matchInstCrossId
        \o message.expireDate
        \o message.targetPartyIdSessionId
        \o message.tradingSessionSubId
        \o message.stopPxIndicator
        \o message.ownershipIndicator
        \o message.partyExecutingFirm
        \o message.partyExecutingTrader
        \o message.applSeqIndicator
        \o message.ordType
        \o message.priceValidityCheckType
        \o message.valueCheckTypeValue
        \o message.valueCheckTypeQuantity
        \o message.orderOrigination
        \o message.freeText1
        \o message.freeText2
        \o message.freeText4
        \o message.fixClOrdId
        \o message.executingTraderQualifier
        \o message.partyIdInvestmentDecisionMakerQualifier
        \o message.pad2v3
        \o message.partyIdInvestmentDecisionMaker
        \o message.orderAttributeLiquidityProvision
        \o message.tradingCapacity
        \o message.crossMatchInstruction
        \o message.pad1
        \o message.marketSegmentId
        \o message.securityId
        \o message.minQty
        \o message.orderQty
        \o message.price
        \o message.side
        \o message.execInst
        \o message.timeInForce
        \o message.midPointType
        \o message.checkSumCorrection
        \o message.pad2v1

DecodeModifyOrderRequest(bytes) ==
    LET networkMsgId == ReadBytes(bytes, 8) IN IF ~networkMsgId.ok THEN Fail ELSE
    LET pad2 == ReadBytes(networkMsgId.rest, 2) IN IF ~pad2.ok THEN Fail ELSE
    LET requestHeaderComp == DecodeRequestHeaderComp17(pad2.rest) IN IF ~requestHeaderComp.ok THEN Fail ELSE
    LET orderId == ReadBytes(requestHeaderComp.rest, 8) IN IF ~orderId.ok THEN Fail ELSE
    LET displayQty == ReadBytes(orderId.rest, 8) IN IF ~displayQty.ok THEN Fail ELSE
    LET displayLowQty == ReadBytes(displayQty.rest, 8) IN IF ~displayLowQty.ok THEN Fail ELSE
    LET displayHighQty == ReadBytes(displayLowQty.rest, 8) IN IF ~displayHighQty.ok THEN Fail ELSE
    LET clOrdId == ReadBytes(displayHighQty.rest, 8) IN IF ~clOrdId.ok THEN Fail ELSE
    LET origClOrdId == ReadBytes(clOrdId.rest, 8) IN IF ~origClOrdId.ok THEN Fail ELSE
    LET stopPx == ReadBytes(origClOrdId.rest, 8) IN IF ~stopPx.ok THEN Fail ELSE
    LET pegOffsetValueAbs == ReadBytes(stopPx.rest, 8) IN IF ~pegOffsetValueAbs.ok THEN Fail ELSE
    LET pegOffsetValuePct == ReadBytes(pegOffsetValueAbs.rest, 8) IN IF ~pegOffsetValuePct.ok THEN Fail ELSE
    LET partyIdClientId == ReadBytes(pegOffsetValuePct.rest, 8) IN IF ~partyIdClientId.ok THEN Fail ELSE
    LET executingTrader == ReadBytes(partyIdClientId.rest, 8) IN IF ~executingTrader.ok THEN Fail ELSE
    LET matchInstCrossId == ReadBytes(executingTrader.rest, 4) IN IF ~matchInstCrossId.ok THEN Fail ELSE
    LET expireDate == ReadBytes(matchInstCrossId.rest, 4) IN IF ~expireDate.ok THEN Fail ELSE
    LET targetPartyIdSessionId == ReadBytes(expireDate.rest, 4) IN IF ~targetPartyIdSessionId.ok THEN Fail ELSE
    LET tradingSessionSubId == ReadBytes(targetPartyIdSessionId.rest, 1) IN IF ~tradingSessionSubId.ok THEN Fail ELSE
    LET stopPxIndicator == ReadBytes(tradingSessionSubId.rest, 1) IN IF ~stopPxIndicator.ok THEN Fail ELSE
    LET ownershipIndicator == ReadBytes(stopPxIndicator.rest, 1) IN IF ~ownershipIndicator.ok THEN Fail ELSE
    LET partyExecutingFirm == ReadBytes(ownershipIndicator.rest, 5) IN IF ~partyExecutingFirm.ok THEN Fail ELSE
    LET partyExecutingTrader == ReadBytes(partyExecutingFirm.rest, 6) IN IF ~partyExecutingTrader.ok THEN Fail ELSE
    LET applSeqIndicator == ReadBytes(partyExecutingTrader.rest, 1) IN IF ~applSeqIndicator.ok THEN Fail ELSE
    LET ordType == ReadBytes(applSeqIndicator.rest, 1) IN IF ~ordType.ok THEN Fail ELSE
    LET priceValidityCheckType == ReadBytes(ordType.rest, 1) IN IF ~priceValidityCheckType.ok THEN Fail ELSE
    LET valueCheckTypeValue == ReadBytes(priceValidityCheckType.rest, 1) IN IF ~valueCheckTypeValue.ok THEN Fail ELSE
    LET valueCheckTypeQuantity == ReadBytes(valueCheckTypeValue.rest, 1) IN IF ~valueCheckTypeQuantity.ok THEN Fail ELSE
    LET orderOrigination == ReadBytes(valueCheckTypeQuantity.rest, 1) IN IF ~orderOrigination.ok THEN Fail ELSE
    LET freeText1 == ReadBytes(orderOrigination.rest, 12) IN IF ~freeText1.ok THEN Fail ELSE
    LET freeText2 == ReadBytes(freeText1.rest, 12) IN IF ~freeText2.ok THEN Fail ELSE
    LET freeText4 == ReadBytes(freeText2.rest, 16) IN IF ~freeText4.ok THEN Fail ELSE
    LET fixClOrdId == ReadBytes(freeText4.rest, 20) IN IF ~fixClOrdId.ok THEN Fail ELSE
    LET executingTraderQualifier == ReadBytes(fixClOrdId.rest, 1) IN IF ~executingTraderQualifier.ok THEN Fail ELSE
    LET partyIdInvestmentDecisionMakerQualifier == ReadBytes(executingTraderQualifier.rest, 1) IN IF ~partyIdInvestmentDecisionMakerQualifier.ok THEN Fail ELSE
    LET pad2v3 == ReadBytes(partyIdInvestmentDecisionMakerQualifier.rest, 2) IN IF ~pad2v3.ok THEN Fail ELSE
    LET partyIdInvestmentDecisionMaker == ReadBytes(pad2v3.rest, 8) IN IF ~partyIdInvestmentDecisionMaker.ok THEN Fail ELSE
    LET orderAttributeLiquidityProvision == ReadBytes(partyIdInvestmentDecisionMaker.rest, 1) IN IF ~orderAttributeLiquidityProvision.ok THEN Fail ELSE
    LET tradingCapacity == ReadBytes(orderAttributeLiquidityProvision.rest, 1) IN IF ~tradingCapacity.ok THEN Fail ELSE
    LET crossMatchInstruction == ReadBytes(tradingCapacity.rest, 1) IN IF ~crossMatchInstruction.ok THEN Fail ELSE
    LET pad1 == ReadBytes(crossMatchInstruction.rest, 1) IN IF ~pad1.ok THEN Fail ELSE
    LET marketSegmentId == ReadBytes(pad1.rest, 4) IN IF ~marketSegmentId.ok THEN Fail ELSE
    LET securityId == ReadBytes(marketSegmentId.rest, 8) IN IF ~securityId.ok THEN Fail ELSE
    LET minQty == ReadBytes(securityId.rest, 8) IN IF ~minQty.ok THEN Fail ELSE
    LET orderQty == ReadBytes(minQty.rest, 8) IN IF ~orderQty.ok THEN Fail ELSE
    LET price == ReadBytes(orderQty.rest, 8) IN IF ~price.ok THEN Fail ELSE
    LET side == ReadBytes(price.rest, 1) IN IF ~side.ok THEN Fail ELSE
    LET execInst == ReadBytes(side.rest, 1) IN IF ~execInst.ok THEN Fail ELSE
    LET timeInForce == ReadBytes(execInst.rest, 1) IN IF ~timeInForce.ok THEN Fail ELSE
    LET midPointType == ReadBytes(timeInForce.rest, 1) IN IF ~midPointType.ok THEN Fail ELSE
    LET checkSumCorrection == ReadBytes(midPointType.rest, 2) IN IF ~checkSumCorrection.ok THEN Fail ELSE
    LET pad2v1 == ReadBytes(checkSumCorrection.rest, 2) IN IF ~pad2v1.ok THEN Fail ELSE
    Ok([ networkMsgId                            |-> networkMsgId.value,
         pad2                                    |-> pad2.value,
         requestHeaderComp                       |-> requestHeaderComp.value,
         orderId                                 |-> orderId.value,
         displayQty                              |-> displayQty.value,
         displayLowQty                           |-> displayLowQty.value,
         displayHighQty                          |-> displayHighQty.value,
         clOrdId                                 |-> clOrdId.value,
         origClOrdId                             |-> origClOrdId.value,
         stopPx                                  |-> stopPx.value,
         pegOffsetValueAbs                       |-> pegOffsetValueAbs.value,
         pegOffsetValuePct                       |-> pegOffsetValuePct.value,
         partyIdClientId                         |-> partyIdClientId.value,
         executingTrader                         |-> executingTrader.value,
         matchInstCrossId                        |-> matchInstCrossId.value,
         expireDate                              |-> expireDate.value,
         targetPartyIdSessionId                  |-> targetPartyIdSessionId.value,
         tradingSessionSubId                     |-> tradingSessionSubId.value,
         stopPxIndicator                         |-> stopPxIndicator.value,
         ownershipIndicator                      |-> ownershipIndicator.value,
         partyExecutingFirm                      |-> partyExecutingFirm.value,
         partyExecutingTrader                    |-> partyExecutingTrader.value,
         applSeqIndicator                        |-> applSeqIndicator.value,
         ordType                                 |-> ordType.value,
         priceValidityCheckType                  |-> priceValidityCheckType.value,
         valueCheckTypeValue                     |-> valueCheckTypeValue.value,
         valueCheckTypeQuantity                  |-> valueCheckTypeQuantity.value,
         orderOrigination                        |-> orderOrigination.value,
         freeText1                               |-> freeText1.value,
         freeText2                               |-> freeText2.value,
         freeText4                               |-> freeText4.value,
         fixClOrdId                              |-> fixClOrdId.value,
         executingTraderQualifier                |-> executingTraderQualifier.value,
         partyIdInvestmentDecisionMakerQualifier |-> partyIdInvestmentDecisionMakerQualifier.value,
         pad2v3                                  |-> pad2v3.value,
         partyIdInvestmentDecisionMaker          |-> partyIdInvestmentDecisionMaker.value,
         orderAttributeLiquidityProvision        |-> orderAttributeLiquidityProvision.value,
         tradingCapacity                         |-> tradingCapacity.value,
         crossMatchInstruction                   |-> crossMatchInstruction.value,
         pad1                                    |-> pad1.value,
         marketSegmentId                         |-> marketSegmentId.value,
         securityId                              |-> securityId.value,
         minQty                                  |-> minQty.value,
         orderQty                                |-> orderQty.value,
         price                                   |-> price.value,
         side                                    |-> side.value,
         execInst                                |-> execInst.value,
         timeInForce                             |-> timeInForce.value,
         midPointType                            |-> midPointType.value,
         checkSumCorrection                      |-> checkSumCorrection.value,
         pad2v1                                  |-> pad2v1.value ], pad2v1.rest)

ZeroModifyOrderRequest ==
    [ networkMsgId                            |-> [i \in 1 .. 8 |-> 0],
      pad2                                    |-> [i \in 1 .. 2 |-> 0],
      requestHeaderComp                       |-> ZeroRequestHeaderComp17,
      orderId                                 |-> [i \in 1 .. 8 |-> 0],
      displayQty                              |-> [i \in 1 .. 8 |-> 0],
      displayLowQty                           |-> [i \in 1 .. 8 |-> 0],
      displayHighQty                          |-> [i \in 1 .. 8 |-> 0],
      clOrdId                                 |-> [i \in 1 .. 8 |-> 0],
      origClOrdId                             |-> [i \in 1 .. 8 |-> 0],
      stopPx                                  |-> [i \in 1 .. 8 |-> 0],
      pegOffsetValueAbs                       |-> [i \in 1 .. 8 |-> 0],
      pegOffsetValuePct                       |-> [i \in 1 .. 8 |-> 0],
      partyIdClientId                         |-> [i \in 1 .. 8 |-> 0],
      executingTrader                         |-> [i \in 1 .. 8 |-> 0],
      matchInstCrossId                        |-> [i \in 1 .. 4 |-> 0],
      expireDate                              |-> [i \in 1 .. 4 |-> 0],
      targetPartyIdSessionId                  |-> [i \in 1 .. 4 |-> 0],
      tradingSessionSubId                     |-> [i \in 1 .. 1 |-> 0],
      stopPxIndicator                         |-> [i \in 1 .. 1 |-> 0],
      ownershipIndicator                      |-> [i \in 1 .. 1 |-> 0],
      partyExecutingFirm                      |-> [i \in 1 .. 5 |-> 0],
      partyExecutingTrader                    |-> [i \in 1 .. 6 |-> 0],
      applSeqIndicator                        |-> [i \in 1 .. 1 |-> 0],
      ordType                                 |-> [i \in 1 .. 1 |-> 0],
      priceValidityCheckType                  |-> [i \in 1 .. 1 |-> 0],
      valueCheckTypeValue                     |-> [i \in 1 .. 1 |-> 0],
      valueCheckTypeQuantity                  |-> [i \in 1 .. 1 |-> 0],
      orderOrigination                        |-> [i \in 1 .. 1 |-> 0],
      freeText1                               |-> [i \in 1 .. 12 |-> 0],
      freeText2                               |-> [i \in 1 .. 12 |-> 0],
      freeText4                               |-> [i \in 1 .. 16 |-> 0],
      fixClOrdId                              |-> [i \in 1 .. 20 |-> 0],
      executingTraderQualifier                |-> [i \in 1 .. 1 |-> 0],
      partyIdInvestmentDecisionMakerQualifier |-> [i \in 1 .. 1 |-> 0],
      pad2v3                                  |-> [i \in 1 .. 2 |-> 0],
      partyIdInvestmentDecisionMaker          |-> [i \in 1 .. 8 |-> 0],
      orderAttributeLiquidityProvision        |-> [i \in 1 .. 1 |-> 0],
      tradingCapacity                         |-> [i \in 1 .. 1 |-> 0],
      crossMatchInstruction                   |-> [i \in 1 .. 1 |-> 0],
      pad1                                    |-> [i \in 1 .. 1 |-> 0],
      marketSegmentId                         |-> [i \in 1 .. 4 |-> 0],
      securityId                              |-> [i \in 1 .. 8 |-> 0],
      minQty                                  |-> [i \in 1 .. 8 |-> 0],
      orderQty                                |-> [i \in 1 .. 8 |-> 0],
      price                                   |-> [i \in 1 .. 8 |-> 0],
      side                                    |-> [i \in 1 .. 1 |-> 0],
      execInst                                |-> [i \in 1 .. 1 |-> 0],
      timeInForce                             |-> [i \in 1 .. 1 |-> 0],
      midPointType                            |-> [i \in 1 .. 1 |-> 0],
      checkSumCorrection                      |-> [i \in 1 .. 2 |-> 0],
      pad2v1                                  |-> [i \in 1 .. 2 |-> 0] ]

(* Modify Order Request at zero, then each field in turn at the values it is checked at *)
CheckedModifyOrderRequest ==
    { ZeroModifyOrderRequest }
        \cup { [ZeroModifyOrderRequest EXCEPT !.networkMsgId = one] : one \in Sample(8) }
        \cup { [ZeroModifyOrderRequest EXCEPT !.pad2 = one] : one \in Sample(2) }
        \cup { [ZeroModifyOrderRequest EXCEPT !.requestHeaderComp = one] : one \in CheckedRequestHeaderComp17 }
        \cup { [ZeroModifyOrderRequest EXCEPT !.orderId = one] : one \in Sample(8) }
        \cup { [ZeroModifyOrderRequest EXCEPT !.displayQty = one] : one \in Sample(8) }
        \cup { [ZeroModifyOrderRequest EXCEPT !.displayLowQty = one] : one \in Sample(8) }
        \cup { [ZeroModifyOrderRequest EXCEPT !.displayHighQty = one] : one \in Sample(8) }
        \cup { [ZeroModifyOrderRequest EXCEPT !.clOrdId = one] : one \in Sample(8) }
        \cup { [ZeroModifyOrderRequest EXCEPT !.origClOrdId = one] : one \in Sample(8) }
        \cup { [ZeroModifyOrderRequest EXCEPT !.stopPx = one] : one \in Sample(8) }
        \cup { [ZeroModifyOrderRequest EXCEPT !.pegOffsetValueAbs = one] : one \in Sample(8) }
        \cup { [ZeroModifyOrderRequest EXCEPT !.pegOffsetValuePct = one] : one \in Sample(8) }
        \cup { [ZeroModifyOrderRequest EXCEPT !.partyIdClientId = one] : one \in Sample(8) }
        \cup { [ZeroModifyOrderRequest EXCEPT !.executingTrader = one] : one \in Sample(8) }
        \cup { [ZeroModifyOrderRequest EXCEPT !.matchInstCrossId = one] : one \in Sample(4) }
        \cup { [ZeroModifyOrderRequest EXCEPT !.expireDate = one] : one \in Sample(4) }
        \cup { [ZeroModifyOrderRequest EXCEPT !.targetPartyIdSessionId = one] : one \in Sample(4) }
        \cup { [ZeroModifyOrderRequest EXCEPT !.tradingSessionSubId = one] : one \in Sample(1) }
        \cup { [ZeroModifyOrderRequest EXCEPT !.stopPxIndicator = one] : one \in Sample(1) }
        \cup { [ZeroModifyOrderRequest EXCEPT !.ownershipIndicator = one] : one \in Sample(1) }
        \cup { [ZeroModifyOrderRequest EXCEPT !.partyExecutingFirm = one] : one \in Sample(5) }
        \cup { [ZeroModifyOrderRequest EXCEPT !.partyExecutingTrader = one] : one \in Sample(6) }
        \cup { [ZeroModifyOrderRequest EXCEPT !.applSeqIndicator = one] : one \in Sample(1) }
        \cup { [ZeroModifyOrderRequest EXCEPT !.ordType = one] : one \in Sample(1) }
        \cup { [ZeroModifyOrderRequest EXCEPT !.priceValidityCheckType = one] : one \in Sample(1) }
        \cup { [ZeroModifyOrderRequest EXCEPT !.valueCheckTypeValue = one] : one \in Sample(1) }
        \cup { [ZeroModifyOrderRequest EXCEPT !.valueCheckTypeQuantity = one] : one \in Sample(1) }
        \cup { [ZeroModifyOrderRequest EXCEPT !.orderOrigination = one] : one \in Sample(1) }
        \cup { [ZeroModifyOrderRequest EXCEPT !.freeText1 = one] : one \in Sample(12) }
        \cup { [ZeroModifyOrderRequest EXCEPT !.freeText2 = one] : one \in Sample(12) }
        \cup { [ZeroModifyOrderRequest EXCEPT !.freeText4 = one] : one \in Sample(16) }
        \cup { [ZeroModifyOrderRequest EXCEPT !.fixClOrdId = one] : one \in Sample(20) }
        \cup { [ZeroModifyOrderRequest EXCEPT !.executingTraderQualifier = one] : one \in Sample(1) }
        \cup { [ZeroModifyOrderRequest EXCEPT !.partyIdInvestmentDecisionMakerQualifier = one] : one \in Sample(1) }
        \cup { [ZeroModifyOrderRequest EXCEPT !.pad2v3 = one] : one \in Sample(2) }
        \cup { [ZeroModifyOrderRequest EXCEPT !.partyIdInvestmentDecisionMaker = one] : one \in Sample(8) }
        \cup { [ZeroModifyOrderRequest EXCEPT !.orderAttributeLiquidityProvision = one] : one \in Sample(1) }
        \cup { [ZeroModifyOrderRequest EXCEPT !.tradingCapacity = one] : one \in Sample(1) }
        \cup { [ZeroModifyOrderRequest EXCEPT !.crossMatchInstruction = one] : one \in Sample(1) }
        \cup { [ZeroModifyOrderRequest EXCEPT !.pad1 = one] : one \in Sample(1) }
        \cup { [ZeroModifyOrderRequest EXCEPT !.marketSegmentId = one] : one \in Sample(4) }
        \cup { [ZeroModifyOrderRequest EXCEPT !.securityId = one] : one \in Sample(8) }
        \cup { [ZeroModifyOrderRequest EXCEPT !.minQty = one] : one \in Sample(8) }
        \cup { [ZeroModifyOrderRequest EXCEPT !.orderQty = one] : one \in Sample(8) }
        \cup { [ZeroModifyOrderRequest EXCEPT !.price = one] : one \in Sample(8) }
        \cup { [ZeroModifyOrderRequest EXCEPT !.side = one] : one \in Sample(1) }
        \cup { [ZeroModifyOrderRequest EXCEPT !.execInst = one] : one \in Sample(1) }
        \cup { [ZeroModifyOrderRequest EXCEPT !.timeInForce = one] : one \in Sample(1) }
        \cup { [ZeroModifyOrderRequest EXCEPT !.midPointType = one] : one \in Sample(1) }
        \cup { [ZeroModifyOrderRequest EXCEPT !.checkSumCorrection = one] : one \in Sample(2) }
        \cup { [ZeroModifyOrderRequest EXCEPT !.pad2v1 = one] : one \in Sample(2) }

(***************************************************************************)
(* Request Header Comp: 8 bytes                                            *)
(***************************************************************************)

RequestHeaderComp18 ==
    [ msgSeqNum   : Sample(4),
      senderSubId : Sample(4) ]

EncodeRequestHeaderComp18(message) ==
    message.msgSeqNum
        \o message.senderSubId

DecodeRequestHeaderComp18(bytes) ==
    LET msgSeqNum == ReadBytes(bytes, 4) IN IF ~msgSeqNum.ok THEN Fail ELSE
    LET senderSubId == ReadBytes(msgSeqNum.rest, 4) IN IF ~senderSubId.ok THEN Fail ELSE
    Ok([ msgSeqNum   |-> msgSeqNum.value,
         senderSubId |-> senderSubId.value ], senderSubId.rest)

ZeroRequestHeaderComp18 ==
    [ msgSeqNum   |-> [i \in 1 .. 4 |-> 0],
      senderSubId |-> [i \in 1 .. 4 |-> 0] ]

(* Request Header Comp at zero, then each field in turn at the values it is checked at *)
CheckedRequestHeaderComp18 ==
    { ZeroRequestHeaderComp18 }
        \cup { [ZeroRequestHeaderComp18 EXCEPT !.msgSeqNum = one] : one \in Sample(4) }
        \cup { [ZeroRequestHeaderComp18 EXCEPT !.senderSubId = one] : one \in Sample(4) }

(***************************************************************************)
(* Modify Order Short Request: 122 bytes                                   *)
(***************************************************************************)

ModifyOrderShortRequest ==
    [ networkMsgId                            : Sample(8),
      pad2                                    : Sample(2),
      requestHeaderComp                       : RequestHeaderComp18,
      clOrdId                                 : Sample(8),
      origClOrdId                             : Sample(8),
      partyIdClientId                         : Sample(8),
      executingTrader                         : Sample(8),
      matchInstCrossId                        : Sample(4),
      applSeqIndicator                        : Sample(1),
      priceValidityCheckType                  : Sample(1),
      valueCheckTypeValue                     : Sample(1),
      valueCheckTypeQuantity                  : Sample(1),
      tradingCapacity                         : Sample(1),
      orderOrigination                        : Sample(1),
      executingTraderQualifier                : Sample(1),
      partyIdInvestmentDecisionMakerQualifier : Sample(1),
      pad4                                    : Sample(4),
      partyIdInvestmentDecisionMaker          : Sample(8),
      enrichmentRuleId                        : Sample(2),
      orderAttributeLiquidityProvision        : Sample(1),
      crossMatchInstruction                   : Sample(1),
      pad4v1                                  : Sample(4),
      securityId                              : Sample(8),
      minQty                                  : Sample(8),
      orderQty                                : Sample(8),
      price                                   : Sample(8),
      side                                    : Sample(1),
      execInst                                : Sample(1),
      timeInForce                             : Sample(1),
      midPointType                            : Sample(1),
      checkSumCorrection                      : Sample(2),
      pad2v3                                  : Sample(2) ]

EncodeModifyOrderShortRequest(message) ==
    message.networkMsgId
        \o message.pad2
        \o EncodeRequestHeaderComp18(message.requestHeaderComp)
        \o message.clOrdId
        \o message.origClOrdId
        \o message.partyIdClientId
        \o message.executingTrader
        \o message.matchInstCrossId
        \o message.applSeqIndicator
        \o message.priceValidityCheckType
        \o message.valueCheckTypeValue
        \o message.valueCheckTypeQuantity
        \o message.tradingCapacity
        \o message.orderOrigination
        \o message.executingTraderQualifier
        \o message.partyIdInvestmentDecisionMakerQualifier
        \o message.pad4
        \o message.partyIdInvestmentDecisionMaker
        \o message.enrichmentRuleId
        \o message.orderAttributeLiquidityProvision
        \o message.crossMatchInstruction
        \o message.pad4v1
        \o message.securityId
        \o message.minQty
        \o message.orderQty
        \o message.price
        \o message.side
        \o message.execInst
        \o message.timeInForce
        \o message.midPointType
        \o message.checkSumCorrection
        \o message.pad2v3

DecodeModifyOrderShortRequest(bytes) ==
    LET networkMsgId == ReadBytes(bytes, 8) IN IF ~networkMsgId.ok THEN Fail ELSE
    LET pad2 == ReadBytes(networkMsgId.rest, 2) IN IF ~pad2.ok THEN Fail ELSE
    LET requestHeaderComp == DecodeRequestHeaderComp18(pad2.rest) IN IF ~requestHeaderComp.ok THEN Fail ELSE
    LET clOrdId == ReadBytes(requestHeaderComp.rest, 8) IN IF ~clOrdId.ok THEN Fail ELSE
    LET origClOrdId == ReadBytes(clOrdId.rest, 8) IN IF ~origClOrdId.ok THEN Fail ELSE
    LET partyIdClientId == ReadBytes(origClOrdId.rest, 8) IN IF ~partyIdClientId.ok THEN Fail ELSE
    LET executingTrader == ReadBytes(partyIdClientId.rest, 8) IN IF ~executingTrader.ok THEN Fail ELSE
    LET matchInstCrossId == ReadBytes(executingTrader.rest, 4) IN IF ~matchInstCrossId.ok THEN Fail ELSE
    LET applSeqIndicator == ReadBytes(matchInstCrossId.rest, 1) IN IF ~applSeqIndicator.ok THEN Fail ELSE
    LET priceValidityCheckType == ReadBytes(applSeqIndicator.rest, 1) IN IF ~priceValidityCheckType.ok THEN Fail ELSE
    LET valueCheckTypeValue == ReadBytes(priceValidityCheckType.rest, 1) IN IF ~valueCheckTypeValue.ok THEN Fail ELSE
    LET valueCheckTypeQuantity == ReadBytes(valueCheckTypeValue.rest, 1) IN IF ~valueCheckTypeQuantity.ok THEN Fail ELSE
    LET tradingCapacity == ReadBytes(valueCheckTypeQuantity.rest, 1) IN IF ~tradingCapacity.ok THEN Fail ELSE
    LET orderOrigination == ReadBytes(tradingCapacity.rest, 1) IN IF ~orderOrigination.ok THEN Fail ELSE
    LET executingTraderQualifier == ReadBytes(orderOrigination.rest, 1) IN IF ~executingTraderQualifier.ok THEN Fail ELSE
    LET partyIdInvestmentDecisionMakerQualifier == ReadBytes(executingTraderQualifier.rest, 1) IN IF ~partyIdInvestmentDecisionMakerQualifier.ok THEN Fail ELSE
    LET pad4 == ReadBytes(partyIdInvestmentDecisionMakerQualifier.rest, 4) IN IF ~pad4.ok THEN Fail ELSE
    LET partyIdInvestmentDecisionMaker == ReadBytes(pad4.rest, 8) IN IF ~partyIdInvestmentDecisionMaker.ok THEN Fail ELSE
    LET enrichmentRuleId == ReadBytes(partyIdInvestmentDecisionMaker.rest, 2) IN IF ~enrichmentRuleId.ok THEN Fail ELSE
    LET orderAttributeLiquidityProvision == ReadBytes(enrichmentRuleId.rest, 1) IN IF ~orderAttributeLiquidityProvision.ok THEN Fail ELSE
    LET crossMatchInstruction == ReadBytes(orderAttributeLiquidityProvision.rest, 1) IN IF ~crossMatchInstruction.ok THEN Fail ELSE
    LET pad4v1 == ReadBytes(crossMatchInstruction.rest, 4) IN IF ~pad4v1.ok THEN Fail ELSE
    LET securityId == ReadBytes(pad4v1.rest, 8) IN IF ~securityId.ok THEN Fail ELSE
    LET minQty == ReadBytes(securityId.rest, 8) IN IF ~minQty.ok THEN Fail ELSE
    LET orderQty == ReadBytes(minQty.rest, 8) IN IF ~orderQty.ok THEN Fail ELSE
    LET price == ReadBytes(orderQty.rest, 8) IN IF ~price.ok THEN Fail ELSE
    LET side == ReadBytes(price.rest, 1) IN IF ~side.ok THEN Fail ELSE
    LET execInst == ReadBytes(side.rest, 1) IN IF ~execInst.ok THEN Fail ELSE
    LET timeInForce == ReadBytes(execInst.rest, 1) IN IF ~timeInForce.ok THEN Fail ELSE
    LET midPointType == ReadBytes(timeInForce.rest, 1) IN IF ~midPointType.ok THEN Fail ELSE
    LET checkSumCorrection == ReadBytes(midPointType.rest, 2) IN IF ~checkSumCorrection.ok THEN Fail ELSE
    LET pad2v3 == ReadBytes(checkSumCorrection.rest, 2) IN IF ~pad2v3.ok THEN Fail ELSE
    Ok([ networkMsgId                            |-> networkMsgId.value,
         pad2                                    |-> pad2.value,
         requestHeaderComp                       |-> requestHeaderComp.value,
         clOrdId                                 |-> clOrdId.value,
         origClOrdId                             |-> origClOrdId.value,
         partyIdClientId                         |-> partyIdClientId.value,
         executingTrader                         |-> executingTrader.value,
         matchInstCrossId                        |-> matchInstCrossId.value,
         applSeqIndicator                        |-> applSeqIndicator.value,
         priceValidityCheckType                  |-> priceValidityCheckType.value,
         valueCheckTypeValue                     |-> valueCheckTypeValue.value,
         valueCheckTypeQuantity                  |-> valueCheckTypeQuantity.value,
         tradingCapacity                         |-> tradingCapacity.value,
         orderOrigination                        |-> orderOrigination.value,
         executingTraderQualifier                |-> executingTraderQualifier.value,
         partyIdInvestmentDecisionMakerQualifier |-> partyIdInvestmentDecisionMakerQualifier.value,
         pad4                                    |-> pad4.value,
         partyIdInvestmentDecisionMaker          |-> partyIdInvestmentDecisionMaker.value,
         enrichmentRuleId                        |-> enrichmentRuleId.value,
         orderAttributeLiquidityProvision        |-> orderAttributeLiquidityProvision.value,
         crossMatchInstruction                   |-> crossMatchInstruction.value,
         pad4v1                                  |-> pad4v1.value,
         securityId                              |-> securityId.value,
         minQty                                  |-> minQty.value,
         orderQty                                |-> orderQty.value,
         price                                   |-> price.value,
         side                                    |-> side.value,
         execInst                                |-> execInst.value,
         timeInForce                             |-> timeInForce.value,
         midPointType                            |-> midPointType.value,
         checkSumCorrection                      |-> checkSumCorrection.value,
         pad2v3                                  |-> pad2v3.value ], pad2v3.rest)

ZeroModifyOrderShortRequest ==
    [ networkMsgId                            |-> [i \in 1 .. 8 |-> 0],
      pad2                                    |-> [i \in 1 .. 2 |-> 0],
      requestHeaderComp                       |-> ZeroRequestHeaderComp18,
      clOrdId                                 |-> [i \in 1 .. 8 |-> 0],
      origClOrdId                             |-> [i \in 1 .. 8 |-> 0],
      partyIdClientId                         |-> [i \in 1 .. 8 |-> 0],
      executingTrader                         |-> [i \in 1 .. 8 |-> 0],
      matchInstCrossId                        |-> [i \in 1 .. 4 |-> 0],
      applSeqIndicator                        |-> [i \in 1 .. 1 |-> 0],
      priceValidityCheckType                  |-> [i \in 1 .. 1 |-> 0],
      valueCheckTypeValue                     |-> [i \in 1 .. 1 |-> 0],
      valueCheckTypeQuantity                  |-> [i \in 1 .. 1 |-> 0],
      tradingCapacity                         |-> [i \in 1 .. 1 |-> 0],
      orderOrigination                        |-> [i \in 1 .. 1 |-> 0],
      executingTraderQualifier                |-> [i \in 1 .. 1 |-> 0],
      partyIdInvestmentDecisionMakerQualifier |-> [i \in 1 .. 1 |-> 0],
      pad4                                    |-> [i \in 1 .. 4 |-> 0],
      partyIdInvestmentDecisionMaker          |-> [i \in 1 .. 8 |-> 0],
      enrichmentRuleId                        |-> [i \in 1 .. 2 |-> 0],
      orderAttributeLiquidityProvision        |-> [i \in 1 .. 1 |-> 0],
      crossMatchInstruction                   |-> [i \in 1 .. 1 |-> 0],
      pad4v1                                  |-> [i \in 1 .. 4 |-> 0],
      securityId                              |-> [i \in 1 .. 8 |-> 0],
      minQty                                  |-> [i \in 1 .. 8 |-> 0],
      orderQty                                |-> [i \in 1 .. 8 |-> 0],
      price                                   |-> [i \in 1 .. 8 |-> 0],
      side                                    |-> [i \in 1 .. 1 |-> 0],
      execInst                                |-> [i \in 1 .. 1 |-> 0],
      timeInForce                             |-> [i \in 1 .. 1 |-> 0],
      midPointType                            |-> [i \in 1 .. 1 |-> 0],
      checkSumCorrection                      |-> [i \in 1 .. 2 |-> 0],
      pad2v3                                  |-> [i \in 1 .. 2 |-> 0] ]

(* Modify Order Short Request at zero, then each field in turn at the values it is checked at *)
CheckedModifyOrderShortRequest ==
    { ZeroModifyOrderShortRequest }
        \cup { [ZeroModifyOrderShortRequest EXCEPT !.networkMsgId = one] : one \in Sample(8) }
        \cup { [ZeroModifyOrderShortRequest EXCEPT !.pad2 = one] : one \in Sample(2) }
        \cup { [ZeroModifyOrderShortRequest EXCEPT !.requestHeaderComp = one] : one \in CheckedRequestHeaderComp18 }
        \cup { [ZeroModifyOrderShortRequest EXCEPT !.clOrdId = one] : one \in Sample(8) }
        \cup { [ZeroModifyOrderShortRequest EXCEPT !.origClOrdId = one] : one \in Sample(8) }
        \cup { [ZeroModifyOrderShortRequest EXCEPT !.partyIdClientId = one] : one \in Sample(8) }
        \cup { [ZeroModifyOrderShortRequest EXCEPT !.executingTrader = one] : one \in Sample(8) }
        \cup { [ZeroModifyOrderShortRequest EXCEPT !.matchInstCrossId = one] : one \in Sample(4) }
        \cup { [ZeroModifyOrderShortRequest EXCEPT !.applSeqIndicator = one] : one \in Sample(1) }
        \cup { [ZeroModifyOrderShortRequest EXCEPT !.priceValidityCheckType = one] : one \in Sample(1) }
        \cup { [ZeroModifyOrderShortRequest EXCEPT !.valueCheckTypeValue = one] : one \in Sample(1) }
        \cup { [ZeroModifyOrderShortRequest EXCEPT !.valueCheckTypeQuantity = one] : one \in Sample(1) }
        \cup { [ZeroModifyOrderShortRequest EXCEPT !.tradingCapacity = one] : one \in Sample(1) }
        \cup { [ZeroModifyOrderShortRequest EXCEPT !.orderOrigination = one] : one \in Sample(1) }
        \cup { [ZeroModifyOrderShortRequest EXCEPT !.executingTraderQualifier = one] : one \in Sample(1) }
        \cup { [ZeroModifyOrderShortRequest EXCEPT !.partyIdInvestmentDecisionMakerQualifier = one] : one \in Sample(1) }
        \cup { [ZeroModifyOrderShortRequest EXCEPT !.pad4 = one] : one \in Sample(4) }
        \cup { [ZeroModifyOrderShortRequest EXCEPT !.partyIdInvestmentDecisionMaker = one] : one \in Sample(8) }
        \cup { [ZeroModifyOrderShortRequest EXCEPT !.enrichmentRuleId = one] : one \in Sample(2) }
        \cup { [ZeroModifyOrderShortRequest EXCEPT !.orderAttributeLiquidityProvision = one] : one \in Sample(1) }
        \cup { [ZeroModifyOrderShortRequest EXCEPT !.crossMatchInstruction = one] : one \in Sample(1) }
        \cup { [ZeroModifyOrderShortRequest EXCEPT !.pad4v1 = one] : one \in Sample(4) }
        \cup { [ZeroModifyOrderShortRequest EXCEPT !.securityId = one] : one \in Sample(8) }
        \cup { [ZeroModifyOrderShortRequest EXCEPT !.minQty = one] : one \in Sample(8) }
        \cup { [ZeroModifyOrderShortRequest EXCEPT !.orderQty = one] : one \in Sample(8) }
        \cup { [ZeroModifyOrderShortRequest EXCEPT !.price = one] : one \in Sample(8) }
        \cup { [ZeroModifyOrderShortRequest EXCEPT !.side = one] : one \in Sample(1) }
        \cup { [ZeroModifyOrderShortRequest EXCEPT !.execInst = one] : one \in Sample(1) }
        \cup { [ZeroModifyOrderShortRequest EXCEPT !.timeInForce = one] : one \in Sample(1) }
        \cup { [ZeroModifyOrderShortRequest EXCEPT !.midPointType = one] : one \in Sample(1) }
        \cup { [ZeroModifyOrderShortRequest EXCEPT !.checkSumCorrection = one] : one \in Sample(2) }
        \cup { [ZeroModifyOrderShortRequest EXCEPT !.pad2v3 = one] : one \in Sample(2) }

(***************************************************************************)
(* Request Header Comp: 8 bytes                                            *)
(***************************************************************************)

RequestHeaderComp19 ==
    [ msgSeqNum   : Sample(4),
      senderSubId : Sample(4) ]

EncodeRequestHeaderComp19(message) ==
    message.msgSeqNum
        \o message.senderSubId

DecodeRequestHeaderComp19(bytes) ==
    LET msgSeqNum == ReadBytes(bytes, 4) IN IF ~msgSeqNum.ok THEN Fail ELSE
    LET senderSubId == ReadBytes(msgSeqNum.rest, 4) IN IF ~senderSubId.ok THEN Fail ELSE
    Ok([ msgSeqNum   |-> msgSeqNum.value,
         senderSubId |-> senderSubId.value ], senderSubId.rest)

ZeroRequestHeaderComp19 ==
    [ msgSeqNum   |-> [i \in 1 .. 4 |-> 0],
      senderSubId |-> [i \in 1 .. 4 |-> 0] ]

(* Request Header Comp at zero, then each field in turn at the values it is checked at *)
CheckedRequestHeaderComp19 ==
    { ZeroRequestHeaderComp19 }
        \cup { [ZeroRequestHeaderComp19 EXCEPT !.msgSeqNum = one] : one \in Sample(4) }
        \cup { [ZeroRequestHeaderComp19 EXCEPT !.senderSubId = one] : one \in Sample(4) }

(***************************************************************************)
(* Modify Order Single Request: 258 bytes                                  *)
(***************************************************************************)

ModifyOrderSingleRequest ==
    [ networkMsgId                            : Sample(8),
      pad2                                    : Sample(2),
      requestHeaderComp                       : RequestHeaderComp19,
      orderId                                 : Sample(8),
      clOrdId                                 : Sample(8),
      origClOrdId                             : Sample(8),
      securityId                              : Sample(8),
      price                                   : Sample(8),
      orderQty                                : Sample(8),
      displayQty                              : Sample(8),
      displayLowQty                           : Sample(8),
      displayHighQty                          : Sample(8),
      minQty                                  : Sample(8),
      stopPx                                  : Sample(8),
      pegOffsetValueAbs                       : Sample(8),
      pegOffsetValuePct                       : Sample(8),
      partyIdClientId                         : Sample(8),
      partyIdInvestmentDecisionMaker          : Sample(8),
      executingTrader                         : Sample(8),
      expireDate                              : Sample(4),
      marketSegmentId                         : Sample(4),
      matchInstCrossId                        : Sample(4),
      targetPartyIdSessionId                  : Sample(4),
      crossMatchInstruction                   : Sample(1),
      applSeqIndicator                        : Sample(1),
      side                                    : Sample(1),
      ordType                                 : Sample(1),
      priceValidityCheckType                  : Sample(1),
      valueCheckTypeValue                     : Sample(1),
      valueCheckTypeQuantity                  : Sample(1),
      orderAttributeLiquidityProvision        : Sample(1),
      timeInForce                             : Sample(1),
      execInst                                : Sample(1),
      tradingSessionSubId                     : Sample(1),
      stopPxIndicator                         : Sample(1),
      tradingCapacity                         : Sample(1),
      midPointType                            : Sample(1),
      orderOrigination                        : Sample(1),
      partyIdInvestmentDecisionMakerQualifier : Sample(1),
      executingTraderQualifier                : Sample(1),
      ownershipIndicator                      : Sample(1),
      partyExecutingFirm                      : Sample(5),
      partyExecutingTrader                    : Sample(6),
      freeText1                               : Sample(12),
      freeText2                               : Sample(12),
      freeText4                               : Sample(16),
      fixClOrdId                              : Sample(20),
      pad7                                    : Sample(7) ]

EncodeModifyOrderSingleRequest(message) ==
    message.networkMsgId
        \o message.pad2
        \o EncodeRequestHeaderComp19(message.requestHeaderComp)
        \o message.orderId
        \o message.clOrdId
        \o message.origClOrdId
        \o message.securityId
        \o message.price
        \o message.orderQty
        \o message.displayQty
        \o message.displayLowQty
        \o message.displayHighQty
        \o message.minQty
        \o message.stopPx
        \o message.pegOffsetValueAbs
        \o message.pegOffsetValuePct
        \o message.partyIdClientId
        \o message.partyIdInvestmentDecisionMaker
        \o message.executingTrader
        \o message.expireDate
        \o message.marketSegmentId
        \o message.matchInstCrossId
        \o message.targetPartyIdSessionId
        \o message.crossMatchInstruction
        \o message.applSeqIndicator
        \o message.side
        \o message.ordType
        \o message.priceValidityCheckType
        \o message.valueCheckTypeValue
        \o message.valueCheckTypeQuantity
        \o message.orderAttributeLiquidityProvision
        \o message.timeInForce
        \o message.execInst
        \o message.tradingSessionSubId
        \o message.stopPxIndicator
        \o message.tradingCapacity
        \o message.midPointType
        \o message.orderOrigination
        \o message.partyIdInvestmentDecisionMakerQualifier
        \o message.executingTraderQualifier
        \o message.ownershipIndicator
        \o message.partyExecutingFirm
        \o message.partyExecutingTrader
        \o message.freeText1
        \o message.freeText2
        \o message.freeText4
        \o message.fixClOrdId
        \o message.pad7

DecodeModifyOrderSingleRequest(bytes) ==
    LET networkMsgId == ReadBytes(bytes, 8) IN IF ~networkMsgId.ok THEN Fail ELSE
    LET pad2 == ReadBytes(networkMsgId.rest, 2) IN IF ~pad2.ok THEN Fail ELSE
    LET requestHeaderComp == DecodeRequestHeaderComp19(pad2.rest) IN IF ~requestHeaderComp.ok THEN Fail ELSE
    LET orderId == ReadBytes(requestHeaderComp.rest, 8) IN IF ~orderId.ok THEN Fail ELSE
    LET clOrdId == ReadBytes(orderId.rest, 8) IN IF ~clOrdId.ok THEN Fail ELSE
    LET origClOrdId == ReadBytes(clOrdId.rest, 8) IN IF ~origClOrdId.ok THEN Fail ELSE
    LET securityId == ReadBytes(origClOrdId.rest, 8) IN IF ~securityId.ok THEN Fail ELSE
    LET price == ReadBytes(securityId.rest, 8) IN IF ~price.ok THEN Fail ELSE
    LET orderQty == ReadBytes(price.rest, 8) IN IF ~orderQty.ok THEN Fail ELSE
    LET displayQty == ReadBytes(orderQty.rest, 8) IN IF ~displayQty.ok THEN Fail ELSE
    LET displayLowQty == ReadBytes(displayQty.rest, 8) IN IF ~displayLowQty.ok THEN Fail ELSE
    LET displayHighQty == ReadBytes(displayLowQty.rest, 8) IN IF ~displayHighQty.ok THEN Fail ELSE
    LET minQty == ReadBytes(displayHighQty.rest, 8) IN IF ~minQty.ok THEN Fail ELSE
    LET stopPx == ReadBytes(minQty.rest, 8) IN IF ~stopPx.ok THEN Fail ELSE
    LET pegOffsetValueAbs == ReadBytes(stopPx.rest, 8) IN IF ~pegOffsetValueAbs.ok THEN Fail ELSE
    LET pegOffsetValuePct == ReadBytes(pegOffsetValueAbs.rest, 8) IN IF ~pegOffsetValuePct.ok THEN Fail ELSE
    LET partyIdClientId == ReadBytes(pegOffsetValuePct.rest, 8) IN IF ~partyIdClientId.ok THEN Fail ELSE
    LET partyIdInvestmentDecisionMaker == ReadBytes(partyIdClientId.rest, 8) IN IF ~partyIdInvestmentDecisionMaker.ok THEN Fail ELSE
    LET executingTrader == ReadBytes(partyIdInvestmentDecisionMaker.rest, 8) IN IF ~executingTrader.ok THEN Fail ELSE
    LET expireDate == ReadBytes(executingTrader.rest, 4) IN IF ~expireDate.ok THEN Fail ELSE
    LET marketSegmentId == ReadBytes(expireDate.rest, 4) IN IF ~marketSegmentId.ok THEN Fail ELSE
    LET matchInstCrossId == ReadBytes(marketSegmentId.rest, 4) IN IF ~matchInstCrossId.ok THEN Fail ELSE
    LET targetPartyIdSessionId == ReadBytes(matchInstCrossId.rest, 4) IN IF ~targetPartyIdSessionId.ok THEN Fail ELSE
    LET crossMatchInstruction == ReadBytes(targetPartyIdSessionId.rest, 1) IN IF ~crossMatchInstruction.ok THEN Fail ELSE
    LET applSeqIndicator == ReadBytes(crossMatchInstruction.rest, 1) IN IF ~applSeqIndicator.ok THEN Fail ELSE
    LET side == ReadBytes(applSeqIndicator.rest, 1) IN IF ~side.ok THEN Fail ELSE
    LET ordType == ReadBytes(side.rest, 1) IN IF ~ordType.ok THEN Fail ELSE
    LET priceValidityCheckType == ReadBytes(ordType.rest, 1) IN IF ~priceValidityCheckType.ok THEN Fail ELSE
    LET valueCheckTypeValue == ReadBytes(priceValidityCheckType.rest, 1) IN IF ~valueCheckTypeValue.ok THEN Fail ELSE
    LET valueCheckTypeQuantity == ReadBytes(valueCheckTypeValue.rest, 1) IN IF ~valueCheckTypeQuantity.ok THEN Fail ELSE
    LET orderAttributeLiquidityProvision == ReadBytes(valueCheckTypeQuantity.rest, 1) IN IF ~orderAttributeLiquidityProvision.ok THEN Fail ELSE
    LET timeInForce == ReadBytes(orderAttributeLiquidityProvision.rest, 1) IN IF ~timeInForce.ok THEN Fail ELSE
    LET execInst == ReadBytes(timeInForce.rest, 1) IN IF ~execInst.ok THEN Fail ELSE
    LET tradingSessionSubId == ReadBytes(execInst.rest, 1) IN IF ~tradingSessionSubId.ok THEN Fail ELSE
    LET stopPxIndicator == ReadBytes(tradingSessionSubId.rest, 1) IN IF ~stopPxIndicator.ok THEN Fail ELSE
    LET tradingCapacity == ReadBytes(stopPxIndicator.rest, 1) IN IF ~tradingCapacity.ok THEN Fail ELSE
    LET midPointType == ReadBytes(tradingCapacity.rest, 1) IN IF ~midPointType.ok THEN Fail ELSE
    LET orderOrigination == ReadBytes(midPointType.rest, 1) IN IF ~orderOrigination.ok THEN Fail ELSE
    LET partyIdInvestmentDecisionMakerQualifier == ReadBytes(orderOrigination.rest, 1) IN IF ~partyIdInvestmentDecisionMakerQualifier.ok THEN Fail ELSE
    LET executingTraderQualifier == ReadBytes(partyIdInvestmentDecisionMakerQualifier.rest, 1) IN IF ~executingTraderQualifier.ok THEN Fail ELSE
    LET ownershipIndicator == ReadBytes(executingTraderQualifier.rest, 1) IN IF ~ownershipIndicator.ok THEN Fail ELSE
    LET partyExecutingFirm == ReadBytes(ownershipIndicator.rest, 5) IN IF ~partyExecutingFirm.ok THEN Fail ELSE
    LET partyExecutingTrader == ReadBytes(partyExecutingFirm.rest, 6) IN IF ~partyExecutingTrader.ok THEN Fail ELSE
    LET freeText1 == ReadBytes(partyExecutingTrader.rest, 12) IN IF ~freeText1.ok THEN Fail ELSE
    LET freeText2 == ReadBytes(freeText1.rest, 12) IN IF ~freeText2.ok THEN Fail ELSE
    LET freeText4 == ReadBytes(freeText2.rest, 16) IN IF ~freeText4.ok THEN Fail ELSE
    LET fixClOrdId == ReadBytes(freeText4.rest, 20) IN IF ~fixClOrdId.ok THEN Fail ELSE
    LET pad7 == ReadBytes(fixClOrdId.rest, 7) IN IF ~pad7.ok THEN Fail ELSE
    Ok([ networkMsgId                            |-> networkMsgId.value,
         pad2                                    |-> pad2.value,
         requestHeaderComp                       |-> requestHeaderComp.value,
         orderId                                 |-> orderId.value,
         clOrdId                                 |-> clOrdId.value,
         origClOrdId                             |-> origClOrdId.value,
         securityId                              |-> securityId.value,
         price                                   |-> price.value,
         orderQty                                |-> orderQty.value,
         displayQty                              |-> displayQty.value,
         displayLowQty                           |-> displayLowQty.value,
         displayHighQty                          |-> displayHighQty.value,
         minQty                                  |-> minQty.value,
         stopPx                                  |-> stopPx.value,
         pegOffsetValueAbs                       |-> pegOffsetValueAbs.value,
         pegOffsetValuePct                       |-> pegOffsetValuePct.value,
         partyIdClientId                         |-> partyIdClientId.value,
         partyIdInvestmentDecisionMaker          |-> partyIdInvestmentDecisionMaker.value,
         executingTrader                         |-> executingTrader.value,
         expireDate                              |-> expireDate.value,
         marketSegmentId                         |-> marketSegmentId.value,
         matchInstCrossId                        |-> matchInstCrossId.value,
         targetPartyIdSessionId                  |-> targetPartyIdSessionId.value,
         crossMatchInstruction                   |-> crossMatchInstruction.value,
         applSeqIndicator                        |-> applSeqIndicator.value,
         side                                    |-> side.value,
         ordType                                 |-> ordType.value,
         priceValidityCheckType                  |-> priceValidityCheckType.value,
         valueCheckTypeValue                     |-> valueCheckTypeValue.value,
         valueCheckTypeQuantity                  |-> valueCheckTypeQuantity.value,
         orderAttributeLiquidityProvision        |-> orderAttributeLiquidityProvision.value,
         timeInForce                             |-> timeInForce.value,
         execInst                                |-> execInst.value,
         tradingSessionSubId                     |-> tradingSessionSubId.value,
         stopPxIndicator                         |-> stopPxIndicator.value,
         tradingCapacity                         |-> tradingCapacity.value,
         midPointType                            |-> midPointType.value,
         orderOrigination                        |-> orderOrigination.value,
         partyIdInvestmentDecisionMakerQualifier |-> partyIdInvestmentDecisionMakerQualifier.value,
         executingTraderQualifier                |-> executingTraderQualifier.value,
         ownershipIndicator                      |-> ownershipIndicator.value,
         partyExecutingFirm                      |-> partyExecutingFirm.value,
         partyExecutingTrader                    |-> partyExecutingTrader.value,
         freeText1                               |-> freeText1.value,
         freeText2                               |-> freeText2.value,
         freeText4                               |-> freeText4.value,
         fixClOrdId                              |-> fixClOrdId.value,
         pad7                                    |-> pad7.value ], pad7.rest)

ZeroModifyOrderSingleRequest ==
    [ networkMsgId                            |-> [i \in 1 .. 8 |-> 0],
      pad2                                    |-> [i \in 1 .. 2 |-> 0],
      requestHeaderComp                       |-> ZeroRequestHeaderComp19,
      orderId                                 |-> [i \in 1 .. 8 |-> 0],
      clOrdId                                 |-> [i \in 1 .. 8 |-> 0],
      origClOrdId                             |-> [i \in 1 .. 8 |-> 0],
      securityId                              |-> [i \in 1 .. 8 |-> 0],
      price                                   |-> [i \in 1 .. 8 |-> 0],
      orderQty                                |-> [i \in 1 .. 8 |-> 0],
      displayQty                              |-> [i \in 1 .. 8 |-> 0],
      displayLowQty                           |-> [i \in 1 .. 8 |-> 0],
      displayHighQty                          |-> [i \in 1 .. 8 |-> 0],
      minQty                                  |-> [i \in 1 .. 8 |-> 0],
      stopPx                                  |-> [i \in 1 .. 8 |-> 0],
      pegOffsetValueAbs                       |-> [i \in 1 .. 8 |-> 0],
      pegOffsetValuePct                       |-> [i \in 1 .. 8 |-> 0],
      partyIdClientId                         |-> [i \in 1 .. 8 |-> 0],
      partyIdInvestmentDecisionMaker          |-> [i \in 1 .. 8 |-> 0],
      executingTrader                         |-> [i \in 1 .. 8 |-> 0],
      expireDate                              |-> [i \in 1 .. 4 |-> 0],
      marketSegmentId                         |-> [i \in 1 .. 4 |-> 0],
      matchInstCrossId                        |-> [i \in 1 .. 4 |-> 0],
      targetPartyIdSessionId                  |-> [i \in 1 .. 4 |-> 0],
      crossMatchInstruction                   |-> [i \in 1 .. 1 |-> 0],
      applSeqIndicator                        |-> [i \in 1 .. 1 |-> 0],
      side                                    |-> [i \in 1 .. 1 |-> 0],
      ordType                                 |-> [i \in 1 .. 1 |-> 0],
      priceValidityCheckType                  |-> [i \in 1 .. 1 |-> 0],
      valueCheckTypeValue                     |-> [i \in 1 .. 1 |-> 0],
      valueCheckTypeQuantity                  |-> [i \in 1 .. 1 |-> 0],
      orderAttributeLiquidityProvision        |-> [i \in 1 .. 1 |-> 0],
      timeInForce                             |-> [i \in 1 .. 1 |-> 0],
      execInst                                |-> [i \in 1 .. 1 |-> 0],
      tradingSessionSubId                     |-> [i \in 1 .. 1 |-> 0],
      stopPxIndicator                         |-> [i \in 1 .. 1 |-> 0],
      tradingCapacity                         |-> [i \in 1 .. 1 |-> 0],
      midPointType                            |-> [i \in 1 .. 1 |-> 0],
      orderOrigination                        |-> [i \in 1 .. 1 |-> 0],
      partyIdInvestmentDecisionMakerQualifier |-> [i \in 1 .. 1 |-> 0],
      executingTraderQualifier                |-> [i \in 1 .. 1 |-> 0],
      ownershipIndicator                      |-> [i \in 1 .. 1 |-> 0],
      partyExecutingFirm                      |-> [i \in 1 .. 5 |-> 0],
      partyExecutingTrader                    |-> [i \in 1 .. 6 |-> 0],
      freeText1                               |-> [i \in 1 .. 12 |-> 0],
      freeText2                               |-> [i \in 1 .. 12 |-> 0],
      freeText4                               |-> [i \in 1 .. 16 |-> 0],
      fixClOrdId                              |-> [i \in 1 .. 20 |-> 0],
      pad7                                    |-> [i \in 1 .. 7 |-> 0] ]

(* Modify Order Single Request at zero, then each field in turn at the values it is checked at *)
CheckedModifyOrderSingleRequest ==
    { ZeroModifyOrderSingleRequest }
        \cup { [ZeroModifyOrderSingleRequest EXCEPT !.networkMsgId = one] : one \in Sample(8) }
        \cup { [ZeroModifyOrderSingleRequest EXCEPT !.pad2 = one] : one \in Sample(2) }
        \cup { [ZeroModifyOrderSingleRequest EXCEPT !.requestHeaderComp = one] : one \in CheckedRequestHeaderComp19 }
        \cup { [ZeroModifyOrderSingleRequest EXCEPT !.orderId = one] : one \in Sample(8) }
        \cup { [ZeroModifyOrderSingleRequest EXCEPT !.clOrdId = one] : one \in Sample(8) }
        \cup { [ZeroModifyOrderSingleRequest EXCEPT !.origClOrdId = one] : one \in Sample(8) }
        \cup { [ZeroModifyOrderSingleRequest EXCEPT !.securityId = one] : one \in Sample(8) }
        \cup { [ZeroModifyOrderSingleRequest EXCEPT !.price = one] : one \in Sample(8) }
        \cup { [ZeroModifyOrderSingleRequest EXCEPT !.orderQty = one] : one \in Sample(8) }
        \cup { [ZeroModifyOrderSingleRequest EXCEPT !.displayQty = one] : one \in Sample(8) }
        \cup { [ZeroModifyOrderSingleRequest EXCEPT !.displayLowQty = one] : one \in Sample(8) }
        \cup { [ZeroModifyOrderSingleRequest EXCEPT !.displayHighQty = one] : one \in Sample(8) }
        \cup { [ZeroModifyOrderSingleRequest EXCEPT !.minQty = one] : one \in Sample(8) }
        \cup { [ZeroModifyOrderSingleRequest EXCEPT !.stopPx = one] : one \in Sample(8) }
        \cup { [ZeroModifyOrderSingleRequest EXCEPT !.pegOffsetValueAbs = one] : one \in Sample(8) }
        \cup { [ZeroModifyOrderSingleRequest EXCEPT !.pegOffsetValuePct = one] : one \in Sample(8) }
        \cup { [ZeroModifyOrderSingleRequest EXCEPT !.partyIdClientId = one] : one \in Sample(8) }
        \cup { [ZeroModifyOrderSingleRequest EXCEPT !.partyIdInvestmentDecisionMaker = one] : one \in Sample(8) }
        \cup { [ZeroModifyOrderSingleRequest EXCEPT !.executingTrader = one] : one \in Sample(8) }
        \cup { [ZeroModifyOrderSingleRequest EXCEPT !.expireDate = one] : one \in Sample(4) }
        \cup { [ZeroModifyOrderSingleRequest EXCEPT !.marketSegmentId = one] : one \in Sample(4) }
        \cup { [ZeroModifyOrderSingleRequest EXCEPT !.matchInstCrossId = one] : one \in Sample(4) }
        \cup { [ZeroModifyOrderSingleRequest EXCEPT !.targetPartyIdSessionId = one] : one \in Sample(4) }
        \cup { [ZeroModifyOrderSingleRequest EXCEPT !.crossMatchInstruction = one] : one \in Sample(1) }
        \cup { [ZeroModifyOrderSingleRequest EXCEPT !.applSeqIndicator = one] : one \in Sample(1) }
        \cup { [ZeroModifyOrderSingleRequest EXCEPT !.side = one] : one \in Sample(1) }
        \cup { [ZeroModifyOrderSingleRequest EXCEPT !.ordType = one] : one \in Sample(1) }
        \cup { [ZeroModifyOrderSingleRequest EXCEPT !.priceValidityCheckType = one] : one \in Sample(1) }
        \cup { [ZeroModifyOrderSingleRequest EXCEPT !.valueCheckTypeValue = one] : one \in Sample(1) }
        \cup { [ZeroModifyOrderSingleRequest EXCEPT !.valueCheckTypeQuantity = one] : one \in Sample(1) }
        \cup { [ZeroModifyOrderSingleRequest EXCEPT !.orderAttributeLiquidityProvision = one] : one \in Sample(1) }
        \cup { [ZeroModifyOrderSingleRequest EXCEPT !.timeInForce = one] : one \in Sample(1) }
        \cup { [ZeroModifyOrderSingleRequest EXCEPT !.execInst = one] : one \in Sample(1) }
        \cup { [ZeroModifyOrderSingleRequest EXCEPT !.tradingSessionSubId = one] : one \in Sample(1) }
        \cup { [ZeroModifyOrderSingleRequest EXCEPT !.stopPxIndicator = one] : one \in Sample(1) }
        \cup { [ZeroModifyOrderSingleRequest EXCEPT !.tradingCapacity = one] : one \in Sample(1) }
        \cup { [ZeroModifyOrderSingleRequest EXCEPT !.midPointType = one] : one \in Sample(1) }
        \cup { [ZeroModifyOrderSingleRequest EXCEPT !.orderOrigination = one] : one \in Sample(1) }
        \cup { [ZeroModifyOrderSingleRequest EXCEPT !.partyIdInvestmentDecisionMakerQualifier = one] : one \in Sample(1) }
        \cup { [ZeroModifyOrderSingleRequest EXCEPT !.executingTraderQualifier = one] : one \in Sample(1) }
        \cup { [ZeroModifyOrderSingleRequest EXCEPT !.ownershipIndicator = one] : one \in Sample(1) }
        \cup { [ZeroModifyOrderSingleRequest EXCEPT !.partyExecutingFirm = one] : one \in Sample(5) }
        \cup { [ZeroModifyOrderSingleRequest EXCEPT !.partyExecutingTrader = one] : one \in Sample(6) }
        \cup { [ZeroModifyOrderSingleRequest EXCEPT !.freeText1 = one] : one \in Sample(12) }
        \cup { [ZeroModifyOrderSingleRequest EXCEPT !.freeText2 = one] : one \in Sample(12) }
        \cup { [ZeroModifyOrderSingleRequest EXCEPT !.freeText4 = one] : one \in Sample(16) }
        \cup { [ZeroModifyOrderSingleRequest EXCEPT !.fixClOrdId = one] : one \in Sample(20) }
        \cup { [ZeroModifyOrderSingleRequest EXCEPT !.pad7 = one] : one \in Sample(7) }

(***************************************************************************)
(* Request Header Comp: 8 bytes                                            *)
(***************************************************************************)

RequestHeaderComp20 ==
    [ msgSeqNum   : Sample(4),
      senderSubId : Sample(4) ]

EncodeRequestHeaderComp20(message) ==
    message.msgSeqNum
        \o message.senderSubId

DecodeRequestHeaderComp20(bytes) ==
    LET msgSeqNum == ReadBytes(bytes, 4) IN IF ~msgSeqNum.ok THEN Fail ELSE
    LET senderSubId == ReadBytes(msgSeqNum.rest, 4) IN IF ~senderSubId.ok THEN Fail ELSE
    Ok([ msgSeqNum   |-> msgSeqNum.value,
         senderSubId |-> senderSubId.value ], senderSubId.rest)

ZeroRequestHeaderComp20 ==
    [ msgSeqNum   |-> [i \in 1 .. 4 |-> 0],
      senderSubId |-> [i \in 1 .. 4 |-> 0] ]

(* Request Header Comp at zero, then each field in turn at the values it is checked at *)
CheckedRequestHeaderComp20 ==
    { ZeroRequestHeaderComp20 }
        \cup { [ZeroRequestHeaderComp20 EXCEPT !.msgSeqNum = one] : one \in Sample(4) }
        \cup { [ZeroRequestHeaderComp20 EXCEPT !.senderSubId = one] : one \in Sample(4) }

(***************************************************************************)
(* Modify Order Single Short Request: 114 bytes                            *)
(***************************************************************************)

ModifyOrderSingleShortRequest ==
    [ networkMsgId                            : Sample(8),
      pad2                                    : Sample(2),
      requestHeaderComp                       : RequestHeaderComp20,
      clOrdId                                 : Sample(8),
      origClOrdId                             : Sample(8),
      securityId                              : Sample(8),
      price                                   : Sample(8),
      orderQty                                : Sample(8),
      minQty                                  : Sample(8),
      partyIdClientId                         : Sample(8),
      partyIdInvestmentDecisionMaker          : Sample(8),
      executingTrader                         : Sample(8),
      matchInstCrossId                        : Sample(4),
      enrichmentRuleId                        : Sample(2),
      crossMatchInstruction                   : Sample(1),
      side                                    : Sample(1),
      priceValidityCheckType                  : Sample(1),
      valueCheckTypeValue                     : Sample(1),
      valueCheckTypeQuantity                  : Sample(1),
      orderAttributeLiquidityProvision        : Sample(1),
      timeInForce                             : Sample(1),
      applSeqIndicator                        : Sample(1),
      execInst                                : Sample(1),
      tradingCapacity                         : Sample(1),
      midPointType                            : Sample(1),
      orderOrigination                        : Sample(1),
      partyIdInvestmentDecisionMakerQualifier : Sample(1),
      executingTraderQualifier                : Sample(1),
      pad4                                    : Sample(4) ]

EncodeModifyOrderSingleShortRequest(message) ==
    message.networkMsgId
        \o message.pad2
        \o EncodeRequestHeaderComp20(message.requestHeaderComp)
        \o message.clOrdId
        \o message.origClOrdId
        \o message.securityId
        \o message.price
        \o message.orderQty
        \o message.minQty
        \o message.partyIdClientId
        \o message.partyIdInvestmentDecisionMaker
        \o message.executingTrader
        \o message.matchInstCrossId
        \o message.enrichmentRuleId
        \o message.crossMatchInstruction
        \o message.side
        \o message.priceValidityCheckType
        \o message.valueCheckTypeValue
        \o message.valueCheckTypeQuantity
        \o message.orderAttributeLiquidityProvision
        \o message.timeInForce
        \o message.applSeqIndicator
        \o message.execInst
        \o message.tradingCapacity
        \o message.midPointType
        \o message.orderOrigination
        \o message.partyIdInvestmentDecisionMakerQualifier
        \o message.executingTraderQualifier
        \o message.pad4

DecodeModifyOrderSingleShortRequest(bytes) ==
    LET networkMsgId == ReadBytes(bytes, 8) IN IF ~networkMsgId.ok THEN Fail ELSE
    LET pad2 == ReadBytes(networkMsgId.rest, 2) IN IF ~pad2.ok THEN Fail ELSE
    LET requestHeaderComp == DecodeRequestHeaderComp20(pad2.rest) IN IF ~requestHeaderComp.ok THEN Fail ELSE
    LET clOrdId == ReadBytes(requestHeaderComp.rest, 8) IN IF ~clOrdId.ok THEN Fail ELSE
    LET origClOrdId == ReadBytes(clOrdId.rest, 8) IN IF ~origClOrdId.ok THEN Fail ELSE
    LET securityId == ReadBytes(origClOrdId.rest, 8) IN IF ~securityId.ok THEN Fail ELSE
    LET price == ReadBytes(securityId.rest, 8) IN IF ~price.ok THEN Fail ELSE
    LET orderQty == ReadBytes(price.rest, 8) IN IF ~orderQty.ok THEN Fail ELSE
    LET minQty == ReadBytes(orderQty.rest, 8) IN IF ~minQty.ok THEN Fail ELSE
    LET partyIdClientId == ReadBytes(minQty.rest, 8) IN IF ~partyIdClientId.ok THEN Fail ELSE
    LET partyIdInvestmentDecisionMaker == ReadBytes(partyIdClientId.rest, 8) IN IF ~partyIdInvestmentDecisionMaker.ok THEN Fail ELSE
    LET executingTrader == ReadBytes(partyIdInvestmentDecisionMaker.rest, 8) IN IF ~executingTrader.ok THEN Fail ELSE
    LET matchInstCrossId == ReadBytes(executingTrader.rest, 4) IN IF ~matchInstCrossId.ok THEN Fail ELSE
    LET enrichmentRuleId == ReadBytes(matchInstCrossId.rest, 2) IN IF ~enrichmentRuleId.ok THEN Fail ELSE
    LET crossMatchInstruction == ReadBytes(enrichmentRuleId.rest, 1) IN IF ~crossMatchInstruction.ok THEN Fail ELSE
    LET side == ReadBytes(crossMatchInstruction.rest, 1) IN IF ~side.ok THEN Fail ELSE
    LET priceValidityCheckType == ReadBytes(side.rest, 1) IN IF ~priceValidityCheckType.ok THEN Fail ELSE
    LET valueCheckTypeValue == ReadBytes(priceValidityCheckType.rest, 1) IN IF ~valueCheckTypeValue.ok THEN Fail ELSE
    LET valueCheckTypeQuantity == ReadBytes(valueCheckTypeValue.rest, 1) IN IF ~valueCheckTypeQuantity.ok THEN Fail ELSE
    LET orderAttributeLiquidityProvision == ReadBytes(valueCheckTypeQuantity.rest, 1) IN IF ~orderAttributeLiquidityProvision.ok THEN Fail ELSE
    LET timeInForce == ReadBytes(orderAttributeLiquidityProvision.rest, 1) IN IF ~timeInForce.ok THEN Fail ELSE
    LET applSeqIndicator == ReadBytes(timeInForce.rest, 1) IN IF ~applSeqIndicator.ok THEN Fail ELSE
    LET execInst == ReadBytes(applSeqIndicator.rest, 1) IN IF ~execInst.ok THEN Fail ELSE
    LET tradingCapacity == ReadBytes(execInst.rest, 1) IN IF ~tradingCapacity.ok THEN Fail ELSE
    LET midPointType == ReadBytes(tradingCapacity.rest, 1) IN IF ~midPointType.ok THEN Fail ELSE
    LET orderOrigination == ReadBytes(midPointType.rest, 1) IN IF ~orderOrigination.ok THEN Fail ELSE
    LET partyIdInvestmentDecisionMakerQualifier == ReadBytes(orderOrigination.rest, 1) IN IF ~partyIdInvestmentDecisionMakerQualifier.ok THEN Fail ELSE
    LET executingTraderQualifier == ReadBytes(partyIdInvestmentDecisionMakerQualifier.rest, 1) IN IF ~executingTraderQualifier.ok THEN Fail ELSE
    LET pad4 == ReadBytes(executingTraderQualifier.rest, 4) IN IF ~pad4.ok THEN Fail ELSE
    Ok([ networkMsgId                            |-> networkMsgId.value,
         pad2                                    |-> pad2.value,
         requestHeaderComp                       |-> requestHeaderComp.value,
         clOrdId                                 |-> clOrdId.value,
         origClOrdId                             |-> origClOrdId.value,
         securityId                              |-> securityId.value,
         price                                   |-> price.value,
         orderQty                                |-> orderQty.value,
         minQty                                  |-> minQty.value,
         partyIdClientId                         |-> partyIdClientId.value,
         partyIdInvestmentDecisionMaker          |-> partyIdInvestmentDecisionMaker.value,
         executingTrader                         |-> executingTrader.value,
         matchInstCrossId                        |-> matchInstCrossId.value,
         enrichmentRuleId                        |-> enrichmentRuleId.value,
         crossMatchInstruction                   |-> crossMatchInstruction.value,
         side                                    |-> side.value,
         priceValidityCheckType                  |-> priceValidityCheckType.value,
         valueCheckTypeValue                     |-> valueCheckTypeValue.value,
         valueCheckTypeQuantity                  |-> valueCheckTypeQuantity.value,
         orderAttributeLiquidityProvision        |-> orderAttributeLiquidityProvision.value,
         timeInForce                             |-> timeInForce.value,
         applSeqIndicator                        |-> applSeqIndicator.value,
         execInst                                |-> execInst.value,
         tradingCapacity                         |-> tradingCapacity.value,
         midPointType                            |-> midPointType.value,
         orderOrigination                        |-> orderOrigination.value,
         partyIdInvestmentDecisionMakerQualifier |-> partyIdInvestmentDecisionMakerQualifier.value,
         executingTraderQualifier                |-> executingTraderQualifier.value,
         pad4                                    |-> pad4.value ], pad4.rest)

ZeroModifyOrderSingleShortRequest ==
    [ networkMsgId                            |-> [i \in 1 .. 8 |-> 0],
      pad2                                    |-> [i \in 1 .. 2 |-> 0],
      requestHeaderComp                       |-> ZeroRequestHeaderComp20,
      clOrdId                                 |-> [i \in 1 .. 8 |-> 0],
      origClOrdId                             |-> [i \in 1 .. 8 |-> 0],
      securityId                              |-> [i \in 1 .. 8 |-> 0],
      price                                   |-> [i \in 1 .. 8 |-> 0],
      orderQty                                |-> [i \in 1 .. 8 |-> 0],
      minQty                                  |-> [i \in 1 .. 8 |-> 0],
      partyIdClientId                         |-> [i \in 1 .. 8 |-> 0],
      partyIdInvestmentDecisionMaker          |-> [i \in 1 .. 8 |-> 0],
      executingTrader                         |-> [i \in 1 .. 8 |-> 0],
      matchInstCrossId                        |-> [i \in 1 .. 4 |-> 0],
      enrichmentRuleId                        |-> [i \in 1 .. 2 |-> 0],
      crossMatchInstruction                   |-> [i \in 1 .. 1 |-> 0],
      side                                    |-> [i \in 1 .. 1 |-> 0],
      priceValidityCheckType                  |-> [i \in 1 .. 1 |-> 0],
      valueCheckTypeValue                     |-> [i \in 1 .. 1 |-> 0],
      valueCheckTypeQuantity                  |-> [i \in 1 .. 1 |-> 0],
      orderAttributeLiquidityProvision        |-> [i \in 1 .. 1 |-> 0],
      timeInForce                             |-> [i \in 1 .. 1 |-> 0],
      applSeqIndicator                        |-> [i \in 1 .. 1 |-> 0],
      execInst                                |-> [i \in 1 .. 1 |-> 0],
      tradingCapacity                         |-> [i \in 1 .. 1 |-> 0],
      midPointType                            |-> [i \in 1 .. 1 |-> 0],
      orderOrigination                        |-> [i \in 1 .. 1 |-> 0],
      partyIdInvestmentDecisionMakerQualifier |-> [i \in 1 .. 1 |-> 0],
      executingTraderQualifier                |-> [i \in 1 .. 1 |-> 0],
      pad4                                    |-> [i \in 1 .. 4 |-> 0] ]

(* Modify Order Single Short Request at zero, then each field in turn at the values it is checked at *)
CheckedModifyOrderSingleShortRequest ==
    { ZeroModifyOrderSingleShortRequest }
        \cup { [ZeroModifyOrderSingleShortRequest EXCEPT !.networkMsgId = one] : one \in Sample(8) }
        \cup { [ZeroModifyOrderSingleShortRequest EXCEPT !.pad2 = one] : one \in Sample(2) }
        \cup { [ZeroModifyOrderSingleShortRequest EXCEPT !.requestHeaderComp = one] : one \in CheckedRequestHeaderComp20 }
        \cup { [ZeroModifyOrderSingleShortRequest EXCEPT !.clOrdId = one] : one \in Sample(8) }
        \cup { [ZeroModifyOrderSingleShortRequest EXCEPT !.origClOrdId = one] : one \in Sample(8) }
        \cup { [ZeroModifyOrderSingleShortRequest EXCEPT !.securityId = one] : one \in Sample(8) }
        \cup { [ZeroModifyOrderSingleShortRequest EXCEPT !.price = one] : one \in Sample(8) }
        \cup { [ZeroModifyOrderSingleShortRequest EXCEPT !.orderQty = one] : one \in Sample(8) }
        \cup { [ZeroModifyOrderSingleShortRequest EXCEPT !.minQty = one] : one \in Sample(8) }
        \cup { [ZeroModifyOrderSingleShortRequest EXCEPT !.partyIdClientId = one] : one \in Sample(8) }
        \cup { [ZeroModifyOrderSingleShortRequest EXCEPT !.partyIdInvestmentDecisionMaker = one] : one \in Sample(8) }
        \cup { [ZeroModifyOrderSingleShortRequest EXCEPT !.executingTrader = one] : one \in Sample(8) }
        \cup { [ZeroModifyOrderSingleShortRequest EXCEPT !.matchInstCrossId = one] : one \in Sample(4) }
        \cup { [ZeroModifyOrderSingleShortRequest EXCEPT !.enrichmentRuleId = one] : one \in Sample(2) }
        \cup { [ZeroModifyOrderSingleShortRequest EXCEPT !.crossMatchInstruction = one] : one \in Sample(1) }
        \cup { [ZeroModifyOrderSingleShortRequest EXCEPT !.side = one] : one \in Sample(1) }
        \cup { [ZeroModifyOrderSingleShortRequest EXCEPT !.priceValidityCheckType = one] : one \in Sample(1) }
        \cup { [ZeroModifyOrderSingleShortRequest EXCEPT !.valueCheckTypeValue = one] : one \in Sample(1) }
        \cup { [ZeroModifyOrderSingleShortRequest EXCEPT !.valueCheckTypeQuantity = one] : one \in Sample(1) }
        \cup { [ZeroModifyOrderSingleShortRequest EXCEPT !.orderAttributeLiquidityProvision = one] : one \in Sample(1) }
        \cup { [ZeroModifyOrderSingleShortRequest EXCEPT !.timeInForce = one] : one \in Sample(1) }
        \cup { [ZeroModifyOrderSingleShortRequest EXCEPT !.applSeqIndicator = one] : one \in Sample(1) }
        \cup { [ZeroModifyOrderSingleShortRequest EXCEPT !.execInst = one] : one \in Sample(1) }
        \cup { [ZeroModifyOrderSingleShortRequest EXCEPT !.tradingCapacity = one] : one \in Sample(1) }
        \cup { [ZeroModifyOrderSingleShortRequest EXCEPT !.midPointType = one] : one \in Sample(1) }
        \cup { [ZeroModifyOrderSingleShortRequest EXCEPT !.orderOrigination = one] : one \in Sample(1) }
        \cup { [ZeroModifyOrderSingleShortRequest EXCEPT !.partyIdInvestmentDecisionMakerQualifier = one] : one \in Sample(1) }
        \cup { [ZeroModifyOrderSingleShortRequest EXCEPT !.executingTraderQualifier = one] : one \in Sample(1) }
        \cup { [ZeroModifyOrderSingleShortRequest EXCEPT !.pad4 = one] : one \in Sample(4) }

(***************************************************************************)
(* Request Header Comp: 8 bytes                                            *)
(***************************************************************************)

RequestHeaderComp21 ==
    [ msgSeqNum   : Sample(4),
      senderSubId : Sample(4) ]

EncodeRequestHeaderComp21(message) ==
    message.msgSeqNum
        \o message.senderSubId

DecodeRequestHeaderComp21(bytes) ==
    LET msgSeqNum == ReadBytes(bytes, 4) IN IF ~msgSeqNum.ok THEN Fail ELSE
    LET senderSubId == ReadBytes(msgSeqNum.rest, 4) IN IF ~senderSubId.ok THEN Fail ELSE
    Ok([ msgSeqNum   |-> msgSeqNum.value,
         senderSubId |-> senderSubId.value ], senderSubId.rest)

ZeroRequestHeaderComp21 ==
    [ msgSeqNum   |-> [i \in 1 .. 4 |-> 0],
      senderSubId |-> [i \in 1 .. 4 |-> 0] ]

(* Request Header Comp at zero, then each field in turn at the values it is checked at *)
CheckedRequestHeaderComp21 ==
    { ZeroRequestHeaderComp21 }
        \cup { [ZeroRequestHeaderComp21 EXCEPT !.msgSeqNum = one] : one \in Sample(4) }
        \cup { [ZeroRequestHeaderComp21 EXCEPT !.senderSubId = one] : one \in Sample(4) }

(***************************************************************************)
(* Side Alloc Grp Comp: 32 bytes                                           *)
(***************************************************************************)

SideAllocGrpComp2 ==
    [ allocQty             : Sample(8),
      individualAllocId    : Sample(4),
      tesEnrichmentRuleId  : Sample(4),
      side                 : Sample(1),
      partyExecutingFirm   : Sample(5),
      partyExecutingTrader : Sample(6),
      pad4                 : Sample(4) ]

EncodeSideAllocGrpComp2(message) ==
    message.allocQty
        \o message.individualAllocId
        \o message.tesEnrichmentRuleId
        \o message.side
        \o message.partyExecutingFirm
        \o message.partyExecutingTrader
        \o message.pad4

DecodeSideAllocGrpComp2(bytes) ==
    LET allocQty == ReadBytes(bytes, 8) IN IF ~allocQty.ok THEN Fail ELSE
    LET individualAllocId == ReadBytes(allocQty.rest, 4) IN IF ~individualAllocId.ok THEN Fail ELSE
    LET tesEnrichmentRuleId == ReadBytes(individualAllocId.rest, 4) IN IF ~tesEnrichmentRuleId.ok THEN Fail ELSE
    LET side == ReadBytes(tesEnrichmentRuleId.rest, 1) IN IF ~side.ok THEN Fail ELSE
    LET partyExecutingFirm == ReadBytes(side.rest, 5) IN IF ~partyExecutingFirm.ok THEN Fail ELSE
    LET partyExecutingTrader == ReadBytes(partyExecutingFirm.rest, 6) IN IF ~partyExecutingTrader.ok THEN Fail ELSE
    LET pad4 == ReadBytes(partyExecutingTrader.rest, 4) IN IF ~pad4.ok THEN Fail ELSE
    Ok([ allocQty             |-> allocQty.value,
         individualAllocId    |-> individualAllocId.value,
         tesEnrichmentRuleId  |-> tesEnrichmentRuleId.value,
         side                 |-> side.value,
         partyExecutingFirm   |-> partyExecutingFirm.value,
         partyExecutingTrader |-> partyExecutingTrader.value,
         pad4                 |-> pad4.value ], pad4.rest)

ZeroSideAllocGrpComp2 ==
    [ allocQty             |-> [i \in 1 .. 8 |-> 0],
      individualAllocId    |-> [i \in 1 .. 4 |-> 0],
      tesEnrichmentRuleId  |-> [i \in 1 .. 4 |-> 0],
      side                 |-> [i \in 1 .. 1 |-> 0],
      partyExecutingFirm   |-> [i \in 1 .. 5 |-> 0],
      partyExecutingTrader |-> [i \in 1 .. 6 |-> 0],
      pad4                 |-> [i \in 1 .. 4 |-> 0] ]

(* Side Alloc Grp Comp at zero, then each field in turn at the values it is checked at *)
CheckedSideAllocGrpComp2 ==
    { ZeroSideAllocGrpComp2 }
        \cup { [ZeroSideAllocGrpComp2 EXCEPT !.allocQty = one] : one \in Sample(8) }
        \cup { [ZeroSideAllocGrpComp2 EXCEPT !.individualAllocId = one] : one \in Sample(4) }
        \cup { [ZeroSideAllocGrpComp2 EXCEPT !.tesEnrichmentRuleId = one] : one \in Sample(4) }
        \cup { [ZeroSideAllocGrpComp2 EXCEPT !.side = one] : one \in Sample(1) }
        \cup { [ZeroSideAllocGrpComp2 EXCEPT !.partyExecutingFirm = one] : one \in Sample(5) }
        \cup { [ZeroSideAllocGrpComp2 EXCEPT !.partyExecutingTrader = one] : one \in Sample(6) }
        \cup { [ZeroSideAllocGrpComp2 EXCEPT !.pad4 = one] : one \in Sample(4) }

(* A run of Side Alloc Grp Comp, written one after another *)
RECURSIVE EncodeSideAllocGrpComp2List(_)
EncodeSideAllocGrpComp2List(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeSideAllocGrpComp2(Head(messages)) \o EncodeSideAllocGrpComp2List(Tail(messages))

(* As many Side Alloc Grp Comp as the field that counts them says *)
RECURSIVE ReadSideAllocGrpComp2List(_, _)
ReadSideAllocGrpComp2List(bytes, count) ==
    IF count = 0
    THEN Ok(<< >>, bytes)
    ELSE LET one == DecodeSideAllocGrpComp2(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadSideAllocGrpComp2List(one.rest, count - 1)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Side Alloc Grp Comp of each kind, for the lists that carry them *)
OneSideAllocGrpComp2 == { ZeroSideAllocGrpComp2 }

(***************************************************************************)
(* Modify Tes Trade Request                                                *)
(***************************************************************************)

ModifyTesTradeRequest ==
    [ networkMsgId          : Sample(8),
      pad2                  : Sample(2),
      requestHeaderComp     : RequestHeaderComp21,
      lastPx                : Sample(8),
      transBkdTime          : Sample(8),
      marketSegmentId       : Sample(4),
      packageId             : Sample(4),
      tesExecId             : Sample(4),
      settlDate             : Sample(4),
      trdType               : Sample(2),
      tradeReportType       : Sample(1),
      tradePublishIndicator : Sample(1),
      tradeReportText       : Sample(20),
      tradeReportId         : Sample(20),
      pad3                  : Sample(3),
      sideAllocGrpComp      : SampleLists(OneSideAllocGrpComp2) ]

EncodeModifyTesTradeRequest(message) ==
    message.networkMsgId
        \o message.pad2
        \o EncodeRequestHeaderComp21(message.requestHeaderComp)
        \o message.lastPx
        \o message.transBkdTime
        \o message.marketSegmentId
        \o message.packageId
        \o message.tesExecId
        \o message.settlDate
        \o message.trdType
        \o message.tradeReportType
        \o message.tradePublishIndicator
        \o EncodeUIntBE(Len(message.sideAllocGrpComp), 1)
        \o message.tradeReportText
        \o message.tradeReportId
        \o message.pad3
        \o EncodeSideAllocGrpComp2List(message.sideAllocGrpComp)

DecodeModifyTesTradeRequest(bytes) ==
    LET networkMsgId == ReadBytes(bytes, 8) IN IF ~networkMsgId.ok THEN Fail ELSE
    LET pad2 == ReadBytes(networkMsgId.rest, 2) IN IF ~pad2.ok THEN Fail ELSE
    LET requestHeaderComp == DecodeRequestHeaderComp21(pad2.rest) IN IF ~requestHeaderComp.ok THEN Fail ELSE
    LET lastPx == ReadBytes(requestHeaderComp.rest, 8) IN IF ~lastPx.ok THEN Fail ELSE
    LET transBkdTime == ReadBytes(lastPx.rest, 8) IN IF ~transBkdTime.ok THEN Fail ELSE
    LET marketSegmentId == ReadBytes(transBkdTime.rest, 4) IN IF ~marketSegmentId.ok THEN Fail ELSE
    LET packageId == ReadBytes(marketSegmentId.rest, 4) IN IF ~packageId.ok THEN Fail ELSE
    LET tesExecId == ReadBytes(packageId.rest, 4) IN IF ~tesExecId.ok THEN Fail ELSE
    LET settlDate == ReadBytes(tesExecId.rest, 4) IN IF ~settlDate.ok THEN Fail ELSE
    LET trdType == ReadBytes(settlDate.rest, 2) IN IF ~trdType.ok THEN Fail ELSE
    LET tradeReportType == ReadBytes(trdType.rest, 1) IN IF ~tradeReportType.ok THEN Fail ELSE
    LET tradePublishIndicator == ReadBytes(tradeReportType.rest, 1) IN IF ~tradePublishIndicator.ok THEN Fail ELSE
    LET noSideAllocs == ReadUIntBE(tradePublishIndicator.rest, 1) IN IF ~noSideAllocs.ok THEN Fail ELSE
    LET tradeReportText == ReadBytes(noSideAllocs.rest, 20) IN IF ~tradeReportText.ok THEN Fail ELSE
    LET tradeReportId == ReadBytes(tradeReportText.rest, 20) IN IF ~tradeReportId.ok THEN Fail ELSE
    LET pad3 == ReadBytes(tradeReportId.rest, 3) IN IF ~pad3.ok THEN Fail ELSE
    LET sideAllocGrpComp == ReadSideAllocGrpComp2List(pad3.rest, noSideAllocs.value) IN IF ~sideAllocGrpComp.ok THEN Fail ELSE
    Ok([ networkMsgId          |-> networkMsgId.value,
         pad2                  |-> pad2.value,
         requestHeaderComp     |-> requestHeaderComp.value,
         lastPx                |-> lastPx.value,
         transBkdTime          |-> transBkdTime.value,
         marketSegmentId       |-> marketSegmentId.value,
         packageId             |-> packageId.value,
         tesExecId             |-> tesExecId.value,
         settlDate             |-> settlDate.value,
         trdType               |-> trdType.value,
         tradeReportType       |-> tradeReportType.value,
         tradePublishIndicator |-> tradePublishIndicator.value,
         tradeReportText       |-> tradeReportText.value,
         tradeReportId         |-> tradeReportId.value,
         pad3                  |-> pad3.value,
         sideAllocGrpComp      |-> sideAllocGrpComp.value ], sideAllocGrpComp.rest)

ZeroModifyTesTradeRequest ==
    [ networkMsgId          |-> [i \in 1 .. 8 |-> 0],
      pad2                  |-> [i \in 1 .. 2 |-> 0],
      requestHeaderComp     |-> ZeroRequestHeaderComp21,
      lastPx                |-> [i \in 1 .. 8 |-> 0],
      transBkdTime          |-> [i \in 1 .. 8 |-> 0],
      marketSegmentId       |-> [i \in 1 .. 4 |-> 0],
      packageId             |-> [i \in 1 .. 4 |-> 0],
      tesExecId             |-> [i \in 1 .. 4 |-> 0],
      settlDate             |-> [i \in 1 .. 4 |-> 0],
      trdType               |-> [i \in 1 .. 2 |-> 0],
      tradeReportType       |-> [i \in 1 .. 1 |-> 0],
      tradePublishIndicator |-> [i \in 1 .. 1 |-> 0],
      tradeReportText       |-> [i \in 1 .. 20 |-> 0],
      tradeReportId         |-> [i \in 1 .. 20 |-> 0],
      pad3                  |-> [i \in 1 .. 3 |-> 0],
      sideAllocGrpComp      |-> << >> ]

(* Modify Tes Trade Request at zero, then each field in turn at the values it is checked at *)
CheckedModifyTesTradeRequest ==
    { ZeroModifyTesTradeRequest }
        \cup { [ZeroModifyTesTradeRequest EXCEPT !.networkMsgId = one] : one \in Sample(8) }
        \cup { [ZeroModifyTesTradeRequest EXCEPT !.pad2 = one] : one \in Sample(2) }
        \cup { [ZeroModifyTesTradeRequest EXCEPT !.requestHeaderComp = one] : one \in CheckedRequestHeaderComp21 }
        \cup { [ZeroModifyTesTradeRequest EXCEPT !.lastPx = one] : one \in Sample(8) }
        \cup { [ZeroModifyTesTradeRequest EXCEPT !.transBkdTime = one] : one \in Sample(8) }
        \cup { [ZeroModifyTesTradeRequest EXCEPT !.marketSegmentId = one] : one \in Sample(4) }
        \cup { [ZeroModifyTesTradeRequest EXCEPT !.packageId = one] : one \in Sample(4) }
        \cup { [ZeroModifyTesTradeRequest EXCEPT !.tesExecId = one] : one \in Sample(4) }
        \cup { [ZeroModifyTesTradeRequest EXCEPT !.settlDate = one] : one \in Sample(4) }
        \cup { [ZeroModifyTesTradeRequest EXCEPT !.trdType = one] : one \in Sample(2) }
        \cup { [ZeroModifyTesTradeRequest EXCEPT !.tradeReportType = one] : one \in Sample(1) }
        \cup { [ZeroModifyTesTradeRequest EXCEPT !.tradePublishIndicator = one] : one \in Sample(1) }
        \cup { [ZeroModifyTesTradeRequest EXCEPT !.tradeReportText = one] : one \in Sample(20) }
        \cup { [ZeroModifyTesTradeRequest EXCEPT !.tradeReportId = one] : one \in Sample(20) }
        \cup { [ZeroModifyTesTradeRequest EXCEPT !.pad3 = one] : one \in Sample(3) }
        \cup { [ZeroModifyTesTradeRequest EXCEPT !.sideAllocGrpComp = one] : one \in SampleLists(OneSideAllocGrpComp2) }

(***************************************************************************)
(* Request Header Comp: 8 bytes                                            *)
(***************************************************************************)

RequestHeaderComp22 ==
    [ msgSeqNum   : Sample(4),
      senderSubId : Sample(4) ]

EncodeRequestHeaderComp22(message) ==
    message.msgSeqNum
        \o message.senderSubId

DecodeRequestHeaderComp22(bytes) ==
    LET msgSeqNum == ReadBytes(bytes, 4) IN IF ~msgSeqNum.ok THEN Fail ELSE
    LET senderSubId == ReadBytes(msgSeqNum.rest, 4) IN IF ~senderSubId.ok THEN Fail ELSE
    Ok([ msgSeqNum   |-> msgSeqNum.value,
         senderSubId |-> senderSubId.value ], senderSubId.rest)

ZeroRequestHeaderComp22 ==
    [ msgSeqNum   |-> [i \in 1 .. 4 |-> 0],
      senderSubId |-> [i \in 1 .. 4 |-> 0] ]

(* Request Header Comp at zero, then each field in turn at the values it is checked at *)
CheckedRequestHeaderComp22 ==
    { ZeroRequestHeaderComp22 }
        \cup { [ZeroRequestHeaderComp22 EXCEPT !.msgSeqNum = one] : one \in Sample(4) }
        \cup { [ZeroRequestHeaderComp22 EXCEPT !.senderSubId = one] : one \in Sample(4) }

(***************************************************************************)
(* New Order Request: 250 bytes                                            *)
(***************************************************************************)

NewOrderRequest ==
    [ networkMsgId                            : Sample(8),
      pad2                                    : Sample(2),
      requestHeaderComp                       : RequestHeaderComp22,
      clOrdId                                 : Sample(8),
      stopPx                                  : Sample(8),
      displayQty                              : Sample(8),
      displayLowQty                           : Sample(8),
      displayHighQty                          : Sample(8),
      pegOffsetValueAbs                       : Sample(8),
      pegOffsetValuePct                       : Sample(8),
      partyIdClientId                         : Sample(8),
      executingTrader                         : Sample(8),
      quoteId                                 : Sample(8),
      targetPartyIdSessionId                  : Sample(4),
      matchInstCrossId                        : Sample(4),
      expireDate                              : Sample(4),
      tradingSessionSubId                     : Sample(1),
      tradeAtCloseOptIn                       : Sample(1),
      crossMatchInstruction                   : Sample(1),
      applSeqIndicator                        : Sample(1),
      ordType                                 : Sample(1),
      priceValidityCheckType                  : Sample(1),
      valueCheckTypeValue                     : Sample(1),
      valueCheckTypeQuantity                  : Sample(1),
      orderOrigination                        : Sample(1),
      partyExecutingFirm                      : Sample(5),
      partyExecutingTrader                    : Sample(6),
      freeText1                               : Sample(12),
      freeText2                               : Sample(12),
      freeText4                               : Sample(16),
      fixClOrdId                              : Sample(20),
      executingTraderQualifier                : Sample(1),
      partyIdInvestmentDecisionMakerQualifier : Sample(1),
      pad2v3                                  : Sample(2),
      partyIdInvestmentDecisionMaker          : Sample(8),
      orderAttributeLiquidityProvision        : Sample(1),
      tradingCapacity                         : Sample(1),
      pad2v1                                  : Sample(2),
      marketSegmentId                         : Sample(4),
      securityId                              : Sample(8),
      minQty                                  : Sample(8),
      orderQty                                : Sample(8),
      price                                   : Sample(8),
      side                                    : Sample(1),
      execInst                                : Sample(1),
      timeInForce                             : Sample(1),
      midPointType                            : Sample(1),
      checkSumCorrection                      : Sample(2),
      pad2v2                                  : Sample(2) ]

EncodeNewOrderRequest(message) ==
    message.networkMsgId
        \o message.pad2
        \o EncodeRequestHeaderComp22(message.requestHeaderComp)
        \o message.clOrdId
        \o message.stopPx
        \o message.displayQty
        \o message.displayLowQty
        \o message.displayHighQty
        \o message.pegOffsetValueAbs
        \o message.pegOffsetValuePct
        \o message.partyIdClientId
        \o message.executingTrader
        \o message.quoteId
        \o message.targetPartyIdSessionId
        \o message.matchInstCrossId
        \o message.expireDate
        \o message.tradingSessionSubId
        \o message.tradeAtCloseOptIn
        \o message.crossMatchInstruction
        \o message.applSeqIndicator
        \o message.ordType
        \o message.priceValidityCheckType
        \o message.valueCheckTypeValue
        \o message.valueCheckTypeQuantity
        \o message.orderOrigination
        \o message.partyExecutingFirm
        \o message.partyExecutingTrader
        \o message.freeText1
        \o message.freeText2
        \o message.freeText4
        \o message.fixClOrdId
        \o message.executingTraderQualifier
        \o message.partyIdInvestmentDecisionMakerQualifier
        \o message.pad2v3
        \o message.partyIdInvestmentDecisionMaker
        \o message.orderAttributeLiquidityProvision
        \o message.tradingCapacity
        \o message.pad2v1
        \o message.marketSegmentId
        \o message.securityId
        \o message.minQty
        \o message.orderQty
        \o message.price
        \o message.side
        \o message.execInst
        \o message.timeInForce
        \o message.midPointType
        \o message.checkSumCorrection
        \o message.pad2v2

DecodeNewOrderRequest(bytes) ==
    LET networkMsgId == ReadBytes(bytes, 8) IN IF ~networkMsgId.ok THEN Fail ELSE
    LET pad2 == ReadBytes(networkMsgId.rest, 2) IN IF ~pad2.ok THEN Fail ELSE
    LET requestHeaderComp == DecodeRequestHeaderComp22(pad2.rest) IN IF ~requestHeaderComp.ok THEN Fail ELSE
    LET clOrdId == ReadBytes(requestHeaderComp.rest, 8) IN IF ~clOrdId.ok THEN Fail ELSE
    LET stopPx == ReadBytes(clOrdId.rest, 8) IN IF ~stopPx.ok THEN Fail ELSE
    LET displayQty == ReadBytes(stopPx.rest, 8) IN IF ~displayQty.ok THEN Fail ELSE
    LET displayLowQty == ReadBytes(displayQty.rest, 8) IN IF ~displayLowQty.ok THEN Fail ELSE
    LET displayHighQty == ReadBytes(displayLowQty.rest, 8) IN IF ~displayHighQty.ok THEN Fail ELSE
    LET pegOffsetValueAbs == ReadBytes(displayHighQty.rest, 8) IN IF ~pegOffsetValueAbs.ok THEN Fail ELSE
    LET pegOffsetValuePct == ReadBytes(pegOffsetValueAbs.rest, 8) IN IF ~pegOffsetValuePct.ok THEN Fail ELSE
    LET partyIdClientId == ReadBytes(pegOffsetValuePct.rest, 8) IN IF ~partyIdClientId.ok THEN Fail ELSE
    LET executingTrader == ReadBytes(partyIdClientId.rest, 8) IN IF ~executingTrader.ok THEN Fail ELSE
    LET quoteId == ReadBytes(executingTrader.rest, 8) IN IF ~quoteId.ok THEN Fail ELSE
    LET targetPartyIdSessionId == ReadBytes(quoteId.rest, 4) IN IF ~targetPartyIdSessionId.ok THEN Fail ELSE
    LET matchInstCrossId == ReadBytes(targetPartyIdSessionId.rest, 4) IN IF ~matchInstCrossId.ok THEN Fail ELSE
    LET expireDate == ReadBytes(matchInstCrossId.rest, 4) IN IF ~expireDate.ok THEN Fail ELSE
    LET tradingSessionSubId == ReadBytes(expireDate.rest, 1) IN IF ~tradingSessionSubId.ok THEN Fail ELSE
    LET tradeAtCloseOptIn == ReadBytes(tradingSessionSubId.rest, 1) IN IF ~tradeAtCloseOptIn.ok THEN Fail ELSE
    LET crossMatchInstruction == ReadBytes(tradeAtCloseOptIn.rest, 1) IN IF ~crossMatchInstruction.ok THEN Fail ELSE
    LET applSeqIndicator == ReadBytes(crossMatchInstruction.rest, 1) IN IF ~applSeqIndicator.ok THEN Fail ELSE
    LET ordType == ReadBytes(applSeqIndicator.rest, 1) IN IF ~ordType.ok THEN Fail ELSE
    LET priceValidityCheckType == ReadBytes(ordType.rest, 1) IN IF ~priceValidityCheckType.ok THEN Fail ELSE
    LET valueCheckTypeValue == ReadBytes(priceValidityCheckType.rest, 1) IN IF ~valueCheckTypeValue.ok THEN Fail ELSE
    LET valueCheckTypeQuantity == ReadBytes(valueCheckTypeValue.rest, 1) IN IF ~valueCheckTypeQuantity.ok THEN Fail ELSE
    LET orderOrigination == ReadBytes(valueCheckTypeQuantity.rest, 1) IN IF ~orderOrigination.ok THEN Fail ELSE
    LET partyExecutingFirm == ReadBytes(orderOrigination.rest, 5) IN IF ~partyExecutingFirm.ok THEN Fail ELSE
    LET partyExecutingTrader == ReadBytes(partyExecutingFirm.rest, 6) IN IF ~partyExecutingTrader.ok THEN Fail ELSE
    LET freeText1 == ReadBytes(partyExecutingTrader.rest, 12) IN IF ~freeText1.ok THEN Fail ELSE
    LET freeText2 == ReadBytes(freeText1.rest, 12) IN IF ~freeText2.ok THEN Fail ELSE
    LET freeText4 == ReadBytes(freeText2.rest, 16) IN IF ~freeText4.ok THEN Fail ELSE
    LET fixClOrdId == ReadBytes(freeText4.rest, 20) IN IF ~fixClOrdId.ok THEN Fail ELSE
    LET executingTraderQualifier == ReadBytes(fixClOrdId.rest, 1) IN IF ~executingTraderQualifier.ok THEN Fail ELSE
    LET partyIdInvestmentDecisionMakerQualifier == ReadBytes(executingTraderQualifier.rest, 1) IN IF ~partyIdInvestmentDecisionMakerQualifier.ok THEN Fail ELSE
    LET pad2v3 == ReadBytes(partyIdInvestmentDecisionMakerQualifier.rest, 2) IN IF ~pad2v3.ok THEN Fail ELSE
    LET partyIdInvestmentDecisionMaker == ReadBytes(pad2v3.rest, 8) IN IF ~partyIdInvestmentDecisionMaker.ok THEN Fail ELSE
    LET orderAttributeLiquidityProvision == ReadBytes(partyIdInvestmentDecisionMaker.rest, 1) IN IF ~orderAttributeLiquidityProvision.ok THEN Fail ELSE
    LET tradingCapacity == ReadBytes(orderAttributeLiquidityProvision.rest, 1) IN IF ~tradingCapacity.ok THEN Fail ELSE
    LET pad2v1 == ReadBytes(tradingCapacity.rest, 2) IN IF ~pad2v1.ok THEN Fail ELSE
    LET marketSegmentId == ReadBytes(pad2v1.rest, 4) IN IF ~marketSegmentId.ok THEN Fail ELSE
    LET securityId == ReadBytes(marketSegmentId.rest, 8) IN IF ~securityId.ok THEN Fail ELSE
    LET minQty == ReadBytes(securityId.rest, 8) IN IF ~minQty.ok THEN Fail ELSE
    LET orderQty == ReadBytes(minQty.rest, 8) IN IF ~orderQty.ok THEN Fail ELSE
    LET price == ReadBytes(orderQty.rest, 8) IN IF ~price.ok THEN Fail ELSE
    LET side == ReadBytes(price.rest, 1) IN IF ~side.ok THEN Fail ELSE
    LET execInst == ReadBytes(side.rest, 1) IN IF ~execInst.ok THEN Fail ELSE
    LET timeInForce == ReadBytes(execInst.rest, 1) IN IF ~timeInForce.ok THEN Fail ELSE
    LET midPointType == ReadBytes(timeInForce.rest, 1) IN IF ~midPointType.ok THEN Fail ELSE
    LET checkSumCorrection == ReadBytes(midPointType.rest, 2) IN IF ~checkSumCorrection.ok THEN Fail ELSE
    LET pad2v2 == ReadBytes(checkSumCorrection.rest, 2) IN IF ~pad2v2.ok THEN Fail ELSE
    Ok([ networkMsgId                            |-> networkMsgId.value,
         pad2                                    |-> pad2.value,
         requestHeaderComp                       |-> requestHeaderComp.value,
         clOrdId                                 |-> clOrdId.value,
         stopPx                                  |-> stopPx.value,
         displayQty                              |-> displayQty.value,
         displayLowQty                           |-> displayLowQty.value,
         displayHighQty                          |-> displayHighQty.value,
         pegOffsetValueAbs                       |-> pegOffsetValueAbs.value,
         pegOffsetValuePct                       |-> pegOffsetValuePct.value,
         partyIdClientId                         |-> partyIdClientId.value,
         executingTrader                         |-> executingTrader.value,
         quoteId                                 |-> quoteId.value,
         targetPartyIdSessionId                  |-> targetPartyIdSessionId.value,
         matchInstCrossId                        |-> matchInstCrossId.value,
         expireDate                              |-> expireDate.value,
         tradingSessionSubId                     |-> tradingSessionSubId.value,
         tradeAtCloseOptIn                       |-> tradeAtCloseOptIn.value,
         crossMatchInstruction                   |-> crossMatchInstruction.value,
         applSeqIndicator                        |-> applSeqIndicator.value,
         ordType                                 |-> ordType.value,
         priceValidityCheckType                  |-> priceValidityCheckType.value,
         valueCheckTypeValue                     |-> valueCheckTypeValue.value,
         valueCheckTypeQuantity                  |-> valueCheckTypeQuantity.value,
         orderOrigination                        |-> orderOrigination.value,
         partyExecutingFirm                      |-> partyExecutingFirm.value,
         partyExecutingTrader                    |-> partyExecutingTrader.value,
         freeText1                               |-> freeText1.value,
         freeText2                               |-> freeText2.value,
         freeText4                               |-> freeText4.value,
         fixClOrdId                              |-> fixClOrdId.value,
         executingTraderQualifier                |-> executingTraderQualifier.value,
         partyIdInvestmentDecisionMakerQualifier |-> partyIdInvestmentDecisionMakerQualifier.value,
         pad2v3                                  |-> pad2v3.value,
         partyIdInvestmentDecisionMaker          |-> partyIdInvestmentDecisionMaker.value,
         orderAttributeLiquidityProvision        |-> orderAttributeLiquidityProvision.value,
         tradingCapacity                         |-> tradingCapacity.value,
         pad2v1                                  |-> pad2v1.value,
         marketSegmentId                         |-> marketSegmentId.value,
         securityId                              |-> securityId.value,
         minQty                                  |-> minQty.value,
         orderQty                                |-> orderQty.value,
         price                                   |-> price.value,
         side                                    |-> side.value,
         execInst                                |-> execInst.value,
         timeInForce                             |-> timeInForce.value,
         midPointType                            |-> midPointType.value,
         checkSumCorrection                      |-> checkSumCorrection.value,
         pad2v2                                  |-> pad2v2.value ], pad2v2.rest)

ZeroNewOrderRequest ==
    [ networkMsgId                            |-> [i \in 1 .. 8 |-> 0],
      pad2                                    |-> [i \in 1 .. 2 |-> 0],
      requestHeaderComp                       |-> ZeroRequestHeaderComp22,
      clOrdId                                 |-> [i \in 1 .. 8 |-> 0],
      stopPx                                  |-> [i \in 1 .. 8 |-> 0],
      displayQty                              |-> [i \in 1 .. 8 |-> 0],
      displayLowQty                           |-> [i \in 1 .. 8 |-> 0],
      displayHighQty                          |-> [i \in 1 .. 8 |-> 0],
      pegOffsetValueAbs                       |-> [i \in 1 .. 8 |-> 0],
      pegOffsetValuePct                       |-> [i \in 1 .. 8 |-> 0],
      partyIdClientId                         |-> [i \in 1 .. 8 |-> 0],
      executingTrader                         |-> [i \in 1 .. 8 |-> 0],
      quoteId                                 |-> [i \in 1 .. 8 |-> 0],
      targetPartyIdSessionId                  |-> [i \in 1 .. 4 |-> 0],
      matchInstCrossId                        |-> [i \in 1 .. 4 |-> 0],
      expireDate                              |-> [i \in 1 .. 4 |-> 0],
      tradingSessionSubId                     |-> [i \in 1 .. 1 |-> 0],
      tradeAtCloseOptIn                       |-> [i \in 1 .. 1 |-> 0],
      crossMatchInstruction                   |-> [i \in 1 .. 1 |-> 0],
      applSeqIndicator                        |-> [i \in 1 .. 1 |-> 0],
      ordType                                 |-> [i \in 1 .. 1 |-> 0],
      priceValidityCheckType                  |-> [i \in 1 .. 1 |-> 0],
      valueCheckTypeValue                     |-> [i \in 1 .. 1 |-> 0],
      valueCheckTypeQuantity                  |-> [i \in 1 .. 1 |-> 0],
      orderOrigination                        |-> [i \in 1 .. 1 |-> 0],
      partyExecutingFirm                      |-> [i \in 1 .. 5 |-> 0],
      partyExecutingTrader                    |-> [i \in 1 .. 6 |-> 0],
      freeText1                               |-> [i \in 1 .. 12 |-> 0],
      freeText2                               |-> [i \in 1 .. 12 |-> 0],
      freeText4                               |-> [i \in 1 .. 16 |-> 0],
      fixClOrdId                              |-> [i \in 1 .. 20 |-> 0],
      executingTraderQualifier                |-> [i \in 1 .. 1 |-> 0],
      partyIdInvestmentDecisionMakerQualifier |-> [i \in 1 .. 1 |-> 0],
      pad2v3                                  |-> [i \in 1 .. 2 |-> 0],
      partyIdInvestmentDecisionMaker          |-> [i \in 1 .. 8 |-> 0],
      orderAttributeLiquidityProvision        |-> [i \in 1 .. 1 |-> 0],
      tradingCapacity                         |-> [i \in 1 .. 1 |-> 0],
      pad2v1                                  |-> [i \in 1 .. 2 |-> 0],
      marketSegmentId                         |-> [i \in 1 .. 4 |-> 0],
      securityId                              |-> [i \in 1 .. 8 |-> 0],
      minQty                                  |-> [i \in 1 .. 8 |-> 0],
      orderQty                                |-> [i \in 1 .. 8 |-> 0],
      price                                   |-> [i \in 1 .. 8 |-> 0],
      side                                    |-> [i \in 1 .. 1 |-> 0],
      execInst                                |-> [i \in 1 .. 1 |-> 0],
      timeInForce                             |-> [i \in 1 .. 1 |-> 0],
      midPointType                            |-> [i \in 1 .. 1 |-> 0],
      checkSumCorrection                      |-> [i \in 1 .. 2 |-> 0],
      pad2v2                                  |-> [i \in 1 .. 2 |-> 0] ]

(* New Order Request at zero, then each field in turn at the values it is checked at *)
CheckedNewOrderRequest ==
    { ZeroNewOrderRequest }
        \cup { [ZeroNewOrderRequest EXCEPT !.networkMsgId = one] : one \in Sample(8) }
        \cup { [ZeroNewOrderRequest EXCEPT !.pad2 = one] : one \in Sample(2) }
        \cup { [ZeroNewOrderRequest EXCEPT !.requestHeaderComp = one] : one \in CheckedRequestHeaderComp22 }
        \cup { [ZeroNewOrderRequest EXCEPT !.clOrdId = one] : one \in Sample(8) }
        \cup { [ZeroNewOrderRequest EXCEPT !.stopPx = one] : one \in Sample(8) }
        \cup { [ZeroNewOrderRequest EXCEPT !.displayQty = one] : one \in Sample(8) }
        \cup { [ZeroNewOrderRequest EXCEPT !.displayLowQty = one] : one \in Sample(8) }
        \cup { [ZeroNewOrderRequest EXCEPT !.displayHighQty = one] : one \in Sample(8) }
        \cup { [ZeroNewOrderRequest EXCEPT !.pegOffsetValueAbs = one] : one \in Sample(8) }
        \cup { [ZeroNewOrderRequest EXCEPT !.pegOffsetValuePct = one] : one \in Sample(8) }
        \cup { [ZeroNewOrderRequest EXCEPT !.partyIdClientId = one] : one \in Sample(8) }
        \cup { [ZeroNewOrderRequest EXCEPT !.executingTrader = one] : one \in Sample(8) }
        \cup { [ZeroNewOrderRequest EXCEPT !.quoteId = one] : one \in Sample(8) }
        \cup { [ZeroNewOrderRequest EXCEPT !.targetPartyIdSessionId = one] : one \in Sample(4) }
        \cup { [ZeroNewOrderRequest EXCEPT !.matchInstCrossId = one] : one \in Sample(4) }
        \cup { [ZeroNewOrderRequest EXCEPT !.expireDate = one] : one \in Sample(4) }
        \cup { [ZeroNewOrderRequest EXCEPT !.tradingSessionSubId = one] : one \in Sample(1) }
        \cup { [ZeroNewOrderRequest EXCEPT !.tradeAtCloseOptIn = one] : one \in Sample(1) }
        \cup { [ZeroNewOrderRequest EXCEPT !.crossMatchInstruction = one] : one \in Sample(1) }
        \cup { [ZeroNewOrderRequest EXCEPT !.applSeqIndicator = one] : one \in Sample(1) }
        \cup { [ZeroNewOrderRequest EXCEPT !.ordType = one] : one \in Sample(1) }
        \cup { [ZeroNewOrderRequest EXCEPT !.priceValidityCheckType = one] : one \in Sample(1) }
        \cup { [ZeroNewOrderRequest EXCEPT !.valueCheckTypeValue = one] : one \in Sample(1) }
        \cup { [ZeroNewOrderRequest EXCEPT !.valueCheckTypeQuantity = one] : one \in Sample(1) }
        \cup { [ZeroNewOrderRequest EXCEPT !.orderOrigination = one] : one \in Sample(1) }
        \cup { [ZeroNewOrderRequest EXCEPT !.partyExecutingFirm = one] : one \in Sample(5) }
        \cup { [ZeroNewOrderRequest EXCEPT !.partyExecutingTrader = one] : one \in Sample(6) }
        \cup { [ZeroNewOrderRequest EXCEPT !.freeText1 = one] : one \in Sample(12) }
        \cup { [ZeroNewOrderRequest EXCEPT !.freeText2 = one] : one \in Sample(12) }
        \cup { [ZeroNewOrderRequest EXCEPT !.freeText4 = one] : one \in Sample(16) }
        \cup { [ZeroNewOrderRequest EXCEPT !.fixClOrdId = one] : one \in Sample(20) }
        \cup { [ZeroNewOrderRequest EXCEPT !.executingTraderQualifier = one] : one \in Sample(1) }
        \cup { [ZeroNewOrderRequest EXCEPT !.partyIdInvestmentDecisionMakerQualifier = one] : one \in Sample(1) }
        \cup { [ZeroNewOrderRequest EXCEPT !.pad2v3 = one] : one \in Sample(2) }
        \cup { [ZeroNewOrderRequest EXCEPT !.partyIdInvestmentDecisionMaker = one] : one \in Sample(8) }
        \cup { [ZeroNewOrderRequest EXCEPT !.orderAttributeLiquidityProvision = one] : one \in Sample(1) }
        \cup { [ZeroNewOrderRequest EXCEPT !.tradingCapacity = one] : one \in Sample(1) }
        \cup { [ZeroNewOrderRequest EXCEPT !.pad2v1 = one] : one \in Sample(2) }
        \cup { [ZeroNewOrderRequest EXCEPT !.marketSegmentId = one] : one \in Sample(4) }
        \cup { [ZeroNewOrderRequest EXCEPT !.securityId = one] : one \in Sample(8) }
        \cup { [ZeroNewOrderRequest EXCEPT !.minQty = one] : one \in Sample(8) }
        \cup { [ZeroNewOrderRequest EXCEPT !.orderQty = one] : one \in Sample(8) }
        \cup { [ZeroNewOrderRequest EXCEPT !.price = one] : one \in Sample(8) }
        \cup { [ZeroNewOrderRequest EXCEPT !.side = one] : one \in Sample(1) }
        \cup { [ZeroNewOrderRequest EXCEPT !.execInst = one] : one \in Sample(1) }
        \cup { [ZeroNewOrderRequest EXCEPT !.timeInForce = one] : one \in Sample(1) }
        \cup { [ZeroNewOrderRequest EXCEPT !.midPointType = one] : one \in Sample(1) }
        \cup { [ZeroNewOrderRequest EXCEPT !.checkSumCorrection = one] : one \in Sample(2) }
        \cup { [ZeroNewOrderRequest EXCEPT !.pad2v2 = one] : one \in Sample(2) }

(***************************************************************************)
(* Request Header Comp: 8 bytes                                            *)
(***************************************************************************)

RequestHeaderComp23 ==
    [ msgSeqNum   : Sample(4),
      senderSubId : Sample(4) ]

EncodeRequestHeaderComp23(message) ==
    message.msgSeqNum
        \o message.senderSubId

DecodeRequestHeaderComp23(bytes) ==
    LET msgSeqNum == ReadBytes(bytes, 4) IN IF ~msgSeqNum.ok THEN Fail ELSE
    LET senderSubId == ReadBytes(msgSeqNum.rest, 4) IN IF ~senderSubId.ok THEN Fail ELSE
    Ok([ msgSeqNum   |-> msgSeqNum.value,
         senderSubId |-> senderSubId.value ], senderSubId.rest)

ZeroRequestHeaderComp23 ==
    [ msgSeqNum   |-> [i \in 1 .. 4 |-> 0],
      senderSubId |-> [i \in 1 .. 4 |-> 0] ]

(* Request Header Comp at zero, then each field in turn at the values it is checked at *)
CheckedRequestHeaderComp23 ==
    { ZeroRequestHeaderComp23 }
        \cup { [ZeroRequestHeaderComp23 EXCEPT !.msgSeqNum = one] : one \in Sample(4) }
        \cup { [ZeroRequestHeaderComp23 EXCEPT !.senderSubId = one] : one \in Sample(4) }

(***************************************************************************)
(* New Order Short Request: 114 bytes                                      *)
(***************************************************************************)

NewOrderShortRequest ==
    [ networkMsgId                            : Sample(8),
      pad2                                    : Sample(2),
      requestHeaderComp                       : RequestHeaderComp23,
      clOrdId                                 : Sample(8),
      partyIdClientId                         : Sample(8),
      executingTrader                         : Sample(8),
      matchInstCrossId                        : Sample(4),
      applSeqIndicator                        : Sample(1),
      priceValidityCheckType                  : Sample(1),
      valueCheckTypeValue                     : Sample(1),
      valueCheckTypeQuantity                  : Sample(1),
      tradingCapacity                         : Sample(1),
      orderOrigination                        : Sample(1),
      executingTraderQualifier                : Sample(1),
      partyIdInvestmentDecisionMakerQualifier : Sample(1),
      pad4                                    : Sample(4),
      partyIdInvestmentDecisionMaker          : Sample(8),
      enrichmentRuleId                        : Sample(2),
      orderAttributeLiquidityProvision        : Sample(1),
      crossMatchInstruction                   : Sample(1),
      pad4v1                                  : Sample(4),
      securityId                              : Sample(8),
      minQty                                  : Sample(8),
      orderQty                                : Sample(8),
      price                                   : Sample(8),
      side                                    : Sample(1),
      execInst                                : Sample(1),
      timeInForce                             : Sample(1),
      midPointType                            : Sample(1),
      checkSumCorrection                      : Sample(2),
      pad2v3                                  : Sample(2) ]

EncodeNewOrderShortRequest(message) ==
    message.networkMsgId
        \o message.pad2
        \o EncodeRequestHeaderComp23(message.requestHeaderComp)
        \o message.clOrdId
        \o message.partyIdClientId
        \o message.executingTrader
        \o message.matchInstCrossId
        \o message.applSeqIndicator
        \o message.priceValidityCheckType
        \o message.valueCheckTypeValue
        \o message.valueCheckTypeQuantity
        \o message.tradingCapacity
        \o message.orderOrigination
        \o message.executingTraderQualifier
        \o message.partyIdInvestmentDecisionMakerQualifier
        \o message.pad4
        \o message.partyIdInvestmentDecisionMaker
        \o message.enrichmentRuleId
        \o message.orderAttributeLiquidityProvision
        \o message.crossMatchInstruction
        \o message.pad4v1
        \o message.securityId
        \o message.minQty
        \o message.orderQty
        \o message.price
        \o message.side
        \o message.execInst
        \o message.timeInForce
        \o message.midPointType
        \o message.checkSumCorrection
        \o message.pad2v3

DecodeNewOrderShortRequest(bytes) ==
    LET networkMsgId == ReadBytes(bytes, 8) IN IF ~networkMsgId.ok THEN Fail ELSE
    LET pad2 == ReadBytes(networkMsgId.rest, 2) IN IF ~pad2.ok THEN Fail ELSE
    LET requestHeaderComp == DecodeRequestHeaderComp23(pad2.rest) IN IF ~requestHeaderComp.ok THEN Fail ELSE
    LET clOrdId == ReadBytes(requestHeaderComp.rest, 8) IN IF ~clOrdId.ok THEN Fail ELSE
    LET partyIdClientId == ReadBytes(clOrdId.rest, 8) IN IF ~partyIdClientId.ok THEN Fail ELSE
    LET executingTrader == ReadBytes(partyIdClientId.rest, 8) IN IF ~executingTrader.ok THEN Fail ELSE
    LET matchInstCrossId == ReadBytes(executingTrader.rest, 4) IN IF ~matchInstCrossId.ok THEN Fail ELSE
    LET applSeqIndicator == ReadBytes(matchInstCrossId.rest, 1) IN IF ~applSeqIndicator.ok THEN Fail ELSE
    LET priceValidityCheckType == ReadBytes(applSeqIndicator.rest, 1) IN IF ~priceValidityCheckType.ok THEN Fail ELSE
    LET valueCheckTypeValue == ReadBytes(priceValidityCheckType.rest, 1) IN IF ~valueCheckTypeValue.ok THEN Fail ELSE
    LET valueCheckTypeQuantity == ReadBytes(valueCheckTypeValue.rest, 1) IN IF ~valueCheckTypeQuantity.ok THEN Fail ELSE
    LET tradingCapacity == ReadBytes(valueCheckTypeQuantity.rest, 1) IN IF ~tradingCapacity.ok THEN Fail ELSE
    LET orderOrigination == ReadBytes(tradingCapacity.rest, 1) IN IF ~orderOrigination.ok THEN Fail ELSE
    LET executingTraderQualifier == ReadBytes(orderOrigination.rest, 1) IN IF ~executingTraderQualifier.ok THEN Fail ELSE
    LET partyIdInvestmentDecisionMakerQualifier == ReadBytes(executingTraderQualifier.rest, 1) IN IF ~partyIdInvestmentDecisionMakerQualifier.ok THEN Fail ELSE
    LET pad4 == ReadBytes(partyIdInvestmentDecisionMakerQualifier.rest, 4) IN IF ~pad4.ok THEN Fail ELSE
    LET partyIdInvestmentDecisionMaker == ReadBytes(pad4.rest, 8) IN IF ~partyIdInvestmentDecisionMaker.ok THEN Fail ELSE
    LET enrichmentRuleId == ReadBytes(partyIdInvestmentDecisionMaker.rest, 2) IN IF ~enrichmentRuleId.ok THEN Fail ELSE
    LET orderAttributeLiquidityProvision == ReadBytes(enrichmentRuleId.rest, 1) IN IF ~orderAttributeLiquidityProvision.ok THEN Fail ELSE
    LET crossMatchInstruction == ReadBytes(orderAttributeLiquidityProvision.rest, 1) IN IF ~crossMatchInstruction.ok THEN Fail ELSE
    LET pad4v1 == ReadBytes(crossMatchInstruction.rest, 4) IN IF ~pad4v1.ok THEN Fail ELSE
    LET securityId == ReadBytes(pad4v1.rest, 8) IN IF ~securityId.ok THEN Fail ELSE
    LET minQty == ReadBytes(securityId.rest, 8) IN IF ~minQty.ok THEN Fail ELSE
    LET orderQty == ReadBytes(minQty.rest, 8) IN IF ~orderQty.ok THEN Fail ELSE
    LET price == ReadBytes(orderQty.rest, 8) IN IF ~price.ok THEN Fail ELSE
    LET side == ReadBytes(price.rest, 1) IN IF ~side.ok THEN Fail ELSE
    LET execInst == ReadBytes(side.rest, 1) IN IF ~execInst.ok THEN Fail ELSE
    LET timeInForce == ReadBytes(execInst.rest, 1) IN IF ~timeInForce.ok THEN Fail ELSE
    LET midPointType == ReadBytes(timeInForce.rest, 1) IN IF ~midPointType.ok THEN Fail ELSE
    LET checkSumCorrection == ReadBytes(midPointType.rest, 2) IN IF ~checkSumCorrection.ok THEN Fail ELSE
    LET pad2v3 == ReadBytes(checkSumCorrection.rest, 2) IN IF ~pad2v3.ok THEN Fail ELSE
    Ok([ networkMsgId                            |-> networkMsgId.value,
         pad2                                    |-> pad2.value,
         requestHeaderComp                       |-> requestHeaderComp.value,
         clOrdId                                 |-> clOrdId.value,
         partyIdClientId                         |-> partyIdClientId.value,
         executingTrader                         |-> executingTrader.value,
         matchInstCrossId                        |-> matchInstCrossId.value,
         applSeqIndicator                        |-> applSeqIndicator.value,
         priceValidityCheckType                  |-> priceValidityCheckType.value,
         valueCheckTypeValue                     |-> valueCheckTypeValue.value,
         valueCheckTypeQuantity                  |-> valueCheckTypeQuantity.value,
         tradingCapacity                         |-> tradingCapacity.value,
         orderOrigination                        |-> orderOrigination.value,
         executingTraderQualifier                |-> executingTraderQualifier.value,
         partyIdInvestmentDecisionMakerQualifier |-> partyIdInvestmentDecisionMakerQualifier.value,
         pad4                                    |-> pad4.value,
         partyIdInvestmentDecisionMaker          |-> partyIdInvestmentDecisionMaker.value,
         enrichmentRuleId                        |-> enrichmentRuleId.value,
         orderAttributeLiquidityProvision        |-> orderAttributeLiquidityProvision.value,
         crossMatchInstruction                   |-> crossMatchInstruction.value,
         pad4v1                                  |-> pad4v1.value,
         securityId                              |-> securityId.value,
         minQty                                  |-> minQty.value,
         orderQty                                |-> orderQty.value,
         price                                   |-> price.value,
         side                                    |-> side.value,
         execInst                                |-> execInst.value,
         timeInForce                             |-> timeInForce.value,
         midPointType                            |-> midPointType.value,
         checkSumCorrection                      |-> checkSumCorrection.value,
         pad2v3                                  |-> pad2v3.value ], pad2v3.rest)

ZeroNewOrderShortRequest ==
    [ networkMsgId                            |-> [i \in 1 .. 8 |-> 0],
      pad2                                    |-> [i \in 1 .. 2 |-> 0],
      requestHeaderComp                       |-> ZeroRequestHeaderComp23,
      clOrdId                                 |-> [i \in 1 .. 8 |-> 0],
      partyIdClientId                         |-> [i \in 1 .. 8 |-> 0],
      executingTrader                         |-> [i \in 1 .. 8 |-> 0],
      matchInstCrossId                        |-> [i \in 1 .. 4 |-> 0],
      applSeqIndicator                        |-> [i \in 1 .. 1 |-> 0],
      priceValidityCheckType                  |-> [i \in 1 .. 1 |-> 0],
      valueCheckTypeValue                     |-> [i \in 1 .. 1 |-> 0],
      valueCheckTypeQuantity                  |-> [i \in 1 .. 1 |-> 0],
      tradingCapacity                         |-> [i \in 1 .. 1 |-> 0],
      orderOrigination                        |-> [i \in 1 .. 1 |-> 0],
      executingTraderQualifier                |-> [i \in 1 .. 1 |-> 0],
      partyIdInvestmentDecisionMakerQualifier |-> [i \in 1 .. 1 |-> 0],
      pad4                                    |-> [i \in 1 .. 4 |-> 0],
      partyIdInvestmentDecisionMaker          |-> [i \in 1 .. 8 |-> 0],
      enrichmentRuleId                        |-> [i \in 1 .. 2 |-> 0],
      orderAttributeLiquidityProvision        |-> [i \in 1 .. 1 |-> 0],
      crossMatchInstruction                   |-> [i \in 1 .. 1 |-> 0],
      pad4v1                                  |-> [i \in 1 .. 4 |-> 0],
      securityId                              |-> [i \in 1 .. 8 |-> 0],
      minQty                                  |-> [i \in 1 .. 8 |-> 0],
      orderQty                                |-> [i \in 1 .. 8 |-> 0],
      price                                   |-> [i \in 1 .. 8 |-> 0],
      side                                    |-> [i \in 1 .. 1 |-> 0],
      execInst                                |-> [i \in 1 .. 1 |-> 0],
      timeInForce                             |-> [i \in 1 .. 1 |-> 0],
      midPointType                            |-> [i \in 1 .. 1 |-> 0],
      checkSumCorrection                      |-> [i \in 1 .. 2 |-> 0],
      pad2v3                                  |-> [i \in 1 .. 2 |-> 0] ]

(* New Order Short Request at zero, then each field in turn at the values it is checked at *)
CheckedNewOrderShortRequest ==
    { ZeroNewOrderShortRequest }
        \cup { [ZeroNewOrderShortRequest EXCEPT !.networkMsgId = one] : one \in Sample(8) }
        \cup { [ZeroNewOrderShortRequest EXCEPT !.pad2 = one] : one \in Sample(2) }
        \cup { [ZeroNewOrderShortRequest EXCEPT !.requestHeaderComp = one] : one \in CheckedRequestHeaderComp23 }
        \cup { [ZeroNewOrderShortRequest EXCEPT !.clOrdId = one] : one \in Sample(8) }
        \cup { [ZeroNewOrderShortRequest EXCEPT !.partyIdClientId = one] : one \in Sample(8) }
        \cup { [ZeroNewOrderShortRequest EXCEPT !.executingTrader = one] : one \in Sample(8) }
        \cup { [ZeroNewOrderShortRequest EXCEPT !.matchInstCrossId = one] : one \in Sample(4) }
        \cup { [ZeroNewOrderShortRequest EXCEPT !.applSeqIndicator = one] : one \in Sample(1) }
        \cup { [ZeroNewOrderShortRequest EXCEPT !.priceValidityCheckType = one] : one \in Sample(1) }
        \cup { [ZeroNewOrderShortRequest EXCEPT !.valueCheckTypeValue = one] : one \in Sample(1) }
        \cup { [ZeroNewOrderShortRequest EXCEPT !.valueCheckTypeQuantity = one] : one \in Sample(1) }
        \cup { [ZeroNewOrderShortRequest EXCEPT !.tradingCapacity = one] : one \in Sample(1) }
        \cup { [ZeroNewOrderShortRequest EXCEPT !.orderOrigination = one] : one \in Sample(1) }
        \cup { [ZeroNewOrderShortRequest EXCEPT !.executingTraderQualifier = one] : one \in Sample(1) }
        \cup { [ZeroNewOrderShortRequest EXCEPT !.partyIdInvestmentDecisionMakerQualifier = one] : one \in Sample(1) }
        \cup { [ZeroNewOrderShortRequest EXCEPT !.pad4 = one] : one \in Sample(4) }
        \cup { [ZeroNewOrderShortRequest EXCEPT !.partyIdInvestmentDecisionMaker = one] : one \in Sample(8) }
        \cup { [ZeroNewOrderShortRequest EXCEPT !.enrichmentRuleId = one] : one \in Sample(2) }
        \cup { [ZeroNewOrderShortRequest EXCEPT !.orderAttributeLiquidityProvision = one] : one \in Sample(1) }
        \cup { [ZeroNewOrderShortRequest EXCEPT !.crossMatchInstruction = one] : one \in Sample(1) }
        \cup { [ZeroNewOrderShortRequest EXCEPT !.pad4v1 = one] : one \in Sample(4) }
        \cup { [ZeroNewOrderShortRequest EXCEPT !.securityId = one] : one \in Sample(8) }
        \cup { [ZeroNewOrderShortRequest EXCEPT !.minQty = one] : one \in Sample(8) }
        \cup { [ZeroNewOrderShortRequest EXCEPT !.orderQty = one] : one \in Sample(8) }
        \cup { [ZeroNewOrderShortRequest EXCEPT !.price = one] : one \in Sample(8) }
        \cup { [ZeroNewOrderShortRequest EXCEPT !.side = one] : one \in Sample(1) }
        \cup { [ZeroNewOrderShortRequest EXCEPT !.execInst = one] : one \in Sample(1) }
        \cup { [ZeroNewOrderShortRequest EXCEPT !.timeInForce = one] : one \in Sample(1) }
        \cup { [ZeroNewOrderShortRequest EXCEPT !.midPointType = one] : one \in Sample(1) }
        \cup { [ZeroNewOrderShortRequest EXCEPT !.checkSumCorrection = one] : one \in Sample(2) }
        \cup { [ZeroNewOrderShortRequest EXCEPT !.pad2v3 = one] : one \in Sample(2) }

(***************************************************************************)
(* Request Header Comp: 8 bytes                                            *)
(***************************************************************************)

RequestHeaderComp24 ==
    [ msgSeqNum   : Sample(4),
      senderSubId : Sample(4) ]

EncodeRequestHeaderComp24(message) ==
    message.msgSeqNum
        \o message.senderSubId

DecodeRequestHeaderComp24(bytes) ==
    LET msgSeqNum == ReadBytes(bytes, 4) IN IF ~msgSeqNum.ok THEN Fail ELSE
    LET senderSubId == ReadBytes(msgSeqNum.rest, 4) IN IF ~senderSubId.ok THEN Fail ELSE
    Ok([ msgSeqNum   |-> msgSeqNum.value,
         senderSubId |-> senderSubId.value ], senderSubId.rest)

ZeroRequestHeaderComp24 ==
    [ msgSeqNum   |-> [i \in 1 .. 4 |-> 0],
      senderSubId |-> [i \in 1 .. 4 |-> 0] ]

(* Request Header Comp at zero, then each field in turn at the values it is checked at *)
CheckedRequestHeaderComp24 ==
    { ZeroRequestHeaderComp24 }
        \cup { [ZeroRequestHeaderComp24 EXCEPT !.msgSeqNum = one] : one \in Sample(4) }
        \cup { [ZeroRequestHeaderComp24 EXCEPT !.senderSubId = one] : one \in Sample(4) }

(***************************************************************************)
(* New Order Single Request: 242 bytes                                     *)
(***************************************************************************)

NewOrderSingleRequest ==
    [ networkMsgId                            : Sample(8),
      pad2                                    : Sample(2),
      requestHeaderComp                       : RequestHeaderComp24,
      price                                   : Sample(8),
      orderQty                                : Sample(8),
      displayQty                              : Sample(8),
      displayLowQty                           : Sample(8),
      displayHighQty                          : Sample(8),
      minQty                                  : Sample(8),
      stopPx                                  : Sample(8),
      pegOffsetValueAbs                       : Sample(8),
      pegOffsetValuePct                       : Sample(8),
      clOrdId                                 : Sample(8),
      securityId                              : Sample(8),
      partyIdClientId                         : Sample(8),
      partyIdInvestmentDecisionMaker          : Sample(8),
      executingTrader                         : Sample(8),
      quoteId                                 : Sample(8),
      expireDate                              : Sample(4),
      marketSegmentId                         : Sample(4),
      targetPartyIdSessionId                  : Sample(4),
      matchInstCrossId                        : Sample(4),
      crossMatchInstruction                   : Sample(1),
      applSeqIndicator                        : Sample(1),
      side                                    : Sample(1),
      ordType                                 : Sample(1),
      priceValidityCheckType                  : Sample(1),
      valueCheckTypeValue                     : Sample(1),
      valueCheckTypeQuantity                  : Sample(1),
      orderAttributeLiquidityProvision        : Sample(1),
      timeInForce                             : Sample(1),
      execInst                                : Sample(1),
      tradingSessionSubId                     : Sample(1),
      tradeAtCloseOptIn                       : Sample(1),
      tradingCapacity                         : Sample(1),
      midPointType                            : Sample(1),
      orderOrigination                        : Sample(1),
      partyIdInvestmentDecisionMakerQualifier : Sample(1),
      executingTraderQualifier                : Sample(1),
      partyExecutingFirm                      : Sample(5),
      partyExecutingTrader                    : Sample(6),
      freeText1                               : Sample(12),
      freeText2                               : Sample(12),
      freeText4                               : Sample(16),
      fixClOrdId                              : Sample(20) ]

EncodeNewOrderSingleRequest(message) ==
    message.networkMsgId
        \o message.pad2
        \o EncodeRequestHeaderComp24(message.requestHeaderComp)
        \o message.price
        \o message.orderQty
        \o message.displayQty
        \o message.displayLowQty
        \o message.displayHighQty
        \o message.minQty
        \o message.stopPx
        \o message.pegOffsetValueAbs
        \o message.pegOffsetValuePct
        \o message.clOrdId
        \o message.securityId
        \o message.partyIdClientId
        \o message.partyIdInvestmentDecisionMaker
        \o message.executingTrader
        \o message.quoteId
        \o message.expireDate
        \o message.marketSegmentId
        \o message.targetPartyIdSessionId
        \o message.matchInstCrossId
        \o message.crossMatchInstruction
        \o message.applSeqIndicator
        \o message.side
        \o message.ordType
        \o message.priceValidityCheckType
        \o message.valueCheckTypeValue
        \o message.valueCheckTypeQuantity
        \o message.orderAttributeLiquidityProvision
        \o message.timeInForce
        \o message.execInst
        \o message.tradingSessionSubId
        \o message.tradeAtCloseOptIn
        \o message.tradingCapacity
        \o message.midPointType
        \o message.orderOrigination
        \o message.partyIdInvestmentDecisionMakerQualifier
        \o message.executingTraderQualifier
        \o message.partyExecutingFirm
        \o message.partyExecutingTrader
        \o message.freeText1
        \o message.freeText2
        \o message.freeText4
        \o message.fixClOrdId

DecodeNewOrderSingleRequest(bytes) ==
    LET networkMsgId == ReadBytes(bytes, 8) IN IF ~networkMsgId.ok THEN Fail ELSE
    LET pad2 == ReadBytes(networkMsgId.rest, 2) IN IF ~pad2.ok THEN Fail ELSE
    LET requestHeaderComp == DecodeRequestHeaderComp24(pad2.rest) IN IF ~requestHeaderComp.ok THEN Fail ELSE
    LET price == ReadBytes(requestHeaderComp.rest, 8) IN IF ~price.ok THEN Fail ELSE
    LET orderQty == ReadBytes(price.rest, 8) IN IF ~orderQty.ok THEN Fail ELSE
    LET displayQty == ReadBytes(orderQty.rest, 8) IN IF ~displayQty.ok THEN Fail ELSE
    LET displayLowQty == ReadBytes(displayQty.rest, 8) IN IF ~displayLowQty.ok THEN Fail ELSE
    LET displayHighQty == ReadBytes(displayLowQty.rest, 8) IN IF ~displayHighQty.ok THEN Fail ELSE
    LET minQty == ReadBytes(displayHighQty.rest, 8) IN IF ~minQty.ok THEN Fail ELSE
    LET stopPx == ReadBytes(minQty.rest, 8) IN IF ~stopPx.ok THEN Fail ELSE
    LET pegOffsetValueAbs == ReadBytes(stopPx.rest, 8) IN IF ~pegOffsetValueAbs.ok THEN Fail ELSE
    LET pegOffsetValuePct == ReadBytes(pegOffsetValueAbs.rest, 8) IN IF ~pegOffsetValuePct.ok THEN Fail ELSE
    LET clOrdId == ReadBytes(pegOffsetValuePct.rest, 8) IN IF ~clOrdId.ok THEN Fail ELSE
    LET securityId == ReadBytes(clOrdId.rest, 8) IN IF ~securityId.ok THEN Fail ELSE
    LET partyIdClientId == ReadBytes(securityId.rest, 8) IN IF ~partyIdClientId.ok THEN Fail ELSE
    LET partyIdInvestmentDecisionMaker == ReadBytes(partyIdClientId.rest, 8) IN IF ~partyIdInvestmentDecisionMaker.ok THEN Fail ELSE
    LET executingTrader == ReadBytes(partyIdInvestmentDecisionMaker.rest, 8) IN IF ~executingTrader.ok THEN Fail ELSE
    LET quoteId == ReadBytes(executingTrader.rest, 8) IN IF ~quoteId.ok THEN Fail ELSE
    LET expireDate == ReadBytes(quoteId.rest, 4) IN IF ~expireDate.ok THEN Fail ELSE
    LET marketSegmentId == ReadBytes(expireDate.rest, 4) IN IF ~marketSegmentId.ok THEN Fail ELSE
    LET targetPartyIdSessionId == ReadBytes(marketSegmentId.rest, 4) IN IF ~targetPartyIdSessionId.ok THEN Fail ELSE
    LET matchInstCrossId == ReadBytes(targetPartyIdSessionId.rest, 4) IN IF ~matchInstCrossId.ok THEN Fail ELSE
    LET crossMatchInstruction == ReadBytes(matchInstCrossId.rest, 1) IN IF ~crossMatchInstruction.ok THEN Fail ELSE
    LET applSeqIndicator == ReadBytes(crossMatchInstruction.rest, 1) IN IF ~applSeqIndicator.ok THEN Fail ELSE
    LET side == ReadBytes(applSeqIndicator.rest, 1) IN IF ~side.ok THEN Fail ELSE
    LET ordType == ReadBytes(side.rest, 1) IN IF ~ordType.ok THEN Fail ELSE
    LET priceValidityCheckType == ReadBytes(ordType.rest, 1) IN IF ~priceValidityCheckType.ok THEN Fail ELSE
    LET valueCheckTypeValue == ReadBytes(priceValidityCheckType.rest, 1) IN IF ~valueCheckTypeValue.ok THEN Fail ELSE
    LET valueCheckTypeQuantity == ReadBytes(valueCheckTypeValue.rest, 1) IN IF ~valueCheckTypeQuantity.ok THEN Fail ELSE
    LET orderAttributeLiquidityProvision == ReadBytes(valueCheckTypeQuantity.rest, 1) IN IF ~orderAttributeLiquidityProvision.ok THEN Fail ELSE
    LET timeInForce == ReadBytes(orderAttributeLiquidityProvision.rest, 1) IN IF ~timeInForce.ok THEN Fail ELSE
    LET execInst == ReadBytes(timeInForce.rest, 1) IN IF ~execInst.ok THEN Fail ELSE
    LET tradingSessionSubId == ReadBytes(execInst.rest, 1) IN IF ~tradingSessionSubId.ok THEN Fail ELSE
    LET tradeAtCloseOptIn == ReadBytes(tradingSessionSubId.rest, 1) IN IF ~tradeAtCloseOptIn.ok THEN Fail ELSE
    LET tradingCapacity == ReadBytes(tradeAtCloseOptIn.rest, 1) IN IF ~tradingCapacity.ok THEN Fail ELSE
    LET midPointType == ReadBytes(tradingCapacity.rest, 1) IN IF ~midPointType.ok THEN Fail ELSE
    LET orderOrigination == ReadBytes(midPointType.rest, 1) IN IF ~orderOrigination.ok THEN Fail ELSE
    LET partyIdInvestmentDecisionMakerQualifier == ReadBytes(orderOrigination.rest, 1) IN IF ~partyIdInvestmentDecisionMakerQualifier.ok THEN Fail ELSE
    LET executingTraderQualifier == ReadBytes(partyIdInvestmentDecisionMakerQualifier.rest, 1) IN IF ~executingTraderQualifier.ok THEN Fail ELSE
    LET partyExecutingFirm == ReadBytes(executingTraderQualifier.rest, 5) IN IF ~partyExecutingFirm.ok THEN Fail ELSE
    LET partyExecutingTrader == ReadBytes(partyExecutingFirm.rest, 6) IN IF ~partyExecutingTrader.ok THEN Fail ELSE
    LET freeText1 == ReadBytes(partyExecutingTrader.rest, 12) IN IF ~freeText1.ok THEN Fail ELSE
    LET freeText2 == ReadBytes(freeText1.rest, 12) IN IF ~freeText2.ok THEN Fail ELSE
    LET freeText4 == ReadBytes(freeText2.rest, 16) IN IF ~freeText4.ok THEN Fail ELSE
    LET fixClOrdId == ReadBytes(freeText4.rest, 20) IN IF ~fixClOrdId.ok THEN Fail ELSE
    Ok([ networkMsgId                            |-> networkMsgId.value,
         pad2                                    |-> pad2.value,
         requestHeaderComp                       |-> requestHeaderComp.value,
         price                                   |-> price.value,
         orderQty                                |-> orderQty.value,
         displayQty                              |-> displayQty.value,
         displayLowQty                           |-> displayLowQty.value,
         displayHighQty                          |-> displayHighQty.value,
         minQty                                  |-> minQty.value,
         stopPx                                  |-> stopPx.value,
         pegOffsetValueAbs                       |-> pegOffsetValueAbs.value,
         pegOffsetValuePct                       |-> pegOffsetValuePct.value,
         clOrdId                                 |-> clOrdId.value,
         securityId                              |-> securityId.value,
         partyIdClientId                         |-> partyIdClientId.value,
         partyIdInvestmentDecisionMaker          |-> partyIdInvestmentDecisionMaker.value,
         executingTrader                         |-> executingTrader.value,
         quoteId                                 |-> quoteId.value,
         expireDate                              |-> expireDate.value,
         marketSegmentId                         |-> marketSegmentId.value,
         targetPartyIdSessionId                  |-> targetPartyIdSessionId.value,
         matchInstCrossId                        |-> matchInstCrossId.value,
         crossMatchInstruction                   |-> crossMatchInstruction.value,
         applSeqIndicator                        |-> applSeqIndicator.value,
         side                                    |-> side.value,
         ordType                                 |-> ordType.value,
         priceValidityCheckType                  |-> priceValidityCheckType.value,
         valueCheckTypeValue                     |-> valueCheckTypeValue.value,
         valueCheckTypeQuantity                  |-> valueCheckTypeQuantity.value,
         orderAttributeLiquidityProvision        |-> orderAttributeLiquidityProvision.value,
         timeInForce                             |-> timeInForce.value,
         execInst                                |-> execInst.value,
         tradingSessionSubId                     |-> tradingSessionSubId.value,
         tradeAtCloseOptIn                       |-> tradeAtCloseOptIn.value,
         tradingCapacity                         |-> tradingCapacity.value,
         midPointType                            |-> midPointType.value,
         orderOrigination                        |-> orderOrigination.value,
         partyIdInvestmentDecisionMakerQualifier |-> partyIdInvestmentDecisionMakerQualifier.value,
         executingTraderQualifier                |-> executingTraderQualifier.value,
         partyExecutingFirm                      |-> partyExecutingFirm.value,
         partyExecutingTrader                    |-> partyExecutingTrader.value,
         freeText1                               |-> freeText1.value,
         freeText2                               |-> freeText2.value,
         freeText4                               |-> freeText4.value,
         fixClOrdId                              |-> fixClOrdId.value ], fixClOrdId.rest)

ZeroNewOrderSingleRequest ==
    [ networkMsgId                            |-> [i \in 1 .. 8 |-> 0],
      pad2                                    |-> [i \in 1 .. 2 |-> 0],
      requestHeaderComp                       |-> ZeroRequestHeaderComp24,
      price                                   |-> [i \in 1 .. 8 |-> 0],
      orderQty                                |-> [i \in 1 .. 8 |-> 0],
      displayQty                              |-> [i \in 1 .. 8 |-> 0],
      displayLowQty                           |-> [i \in 1 .. 8 |-> 0],
      displayHighQty                          |-> [i \in 1 .. 8 |-> 0],
      minQty                                  |-> [i \in 1 .. 8 |-> 0],
      stopPx                                  |-> [i \in 1 .. 8 |-> 0],
      pegOffsetValueAbs                       |-> [i \in 1 .. 8 |-> 0],
      pegOffsetValuePct                       |-> [i \in 1 .. 8 |-> 0],
      clOrdId                                 |-> [i \in 1 .. 8 |-> 0],
      securityId                              |-> [i \in 1 .. 8 |-> 0],
      partyIdClientId                         |-> [i \in 1 .. 8 |-> 0],
      partyIdInvestmentDecisionMaker          |-> [i \in 1 .. 8 |-> 0],
      executingTrader                         |-> [i \in 1 .. 8 |-> 0],
      quoteId                                 |-> [i \in 1 .. 8 |-> 0],
      expireDate                              |-> [i \in 1 .. 4 |-> 0],
      marketSegmentId                         |-> [i \in 1 .. 4 |-> 0],
      targetPartyIdSessionId                  |-> [i \in 1 .. 4 |-> 0],
      matchInstCrossId                        |-> [i \in 1 .. 4 |-> 0],
      crossMatchInstruction                   |-> [i \in 1 .. 1 |-> 0],
      applSeqIndicator                        |-> [i \in 1 .. 1 |-> 0],
      side                                    |-> [i \in 1 .. 1 |-> 0],
      ordType                                 |-> [i \in 1 .. 1 |-> 0],
      priceValidityCheckType                  |-> [i \in 1 .. 1 |-> 0],
      valueCheckTypeValue                     |-> [i \in 1 .. 1 |-> 0],
      valueCheckTypeQuantity                  |-> [i \in 1 .. 1 |-> 0],
      orderAttributeLiquidityProvision        |-> [i \in 1 .. 1 |-> 0],
      timeInForce                             |-> [i \in 1 .. 1 |-> 0],
      execInst                                |-> [i \in 1 .. 1 |-> 0],
      tradingSessionSubId                     |-> [i \in 1 .. 1 |-> 0],
      tradeAtCloseOptIn                       |-> [i \in 1 .. 1 |-> 0],
      tradingCapacity                         |-> [i \in 1 .. 1 |-> 0],
      midPointType                            |-> [i \in 1 .. 1 |-> 0],
      orderOrigination                        |-> [i \in 1 .. 1 |-> 0],
      partyIdInvestmentDecisionMakerQualifier |-> [i \in 1 .. 1 |-> 0],
      executingTraderQualifier                |-> [i \in 1 .. 1 |-> 0],
      partyExecutingFirm                      |-> [i \in 1 .. 5 |-> 0],
      partyExecutingTrader                    |-> [i \in 1 .. 6 |-> 0],
      freeText1                               |-> [i \in 1 .. 12 |-> 0],
      freeText2                               |-> [i \in 1 .. 12 |-> 0],
      freeText4                               |-> [i \in 1 .. 16 |-> 0],
      fixClOrdId                              |-> [i \in 1 .. 20 |-> 0] ]

(* New Order Single Request at zero, then each field in turn at the values it is checked at *)
CheckedNewOrderSingleRequest ==
    { ZeroNewOrderSingleRequest }
        \cup { [ZeroNewOrderSingleRequest EXCEPT !.networkMsgId = one] : one \in Sample(8) }
        \cup { [ZeroNewOrderSingleRequest EXCEPT !.pad2 = one] : one \in Sample(2) }
        \cup { [ZeroNewOrderSingleRequest EXCEPT !.requestHeaderComp = one] : one \in CheckedRequestHeaderComp24 }
        \cup { [ZeroNewOrderSingleRequest EXCEPT !.price = one] : one \in Sample(8) }
        \cup { [ZeroNewOrderSingleRequest EXCEPT !.orderQty = one] : one \in Sample(8) }
        \cup { [ZeroNewOrderSingleRequest EXCEPT !.displayQty = one] : one \in Sample(8) }
        \cup { [ZeroNewOrderSingleRequest EXCEPT !.displayLowQty = one] : one \in Sample(8) }
        \cup { [ZeroNewOrderSingleRequest EXCEPT !.displayHighQty = one] : one \in Sample(8) }
        \cup { [ZeroNewOrderSingleRequest EXCEPT !.minQty = one] : one \in Sample(8) }
        \cup { [ZeroNewOrderSingleRequest EXCEPT !.stopPx = one] : one \in Sample(8) }
        \cup { [ZeroNewOrderSingleRequest EXCEPT !.pegOffsetValueAbs = one] : one \in Sample(8) }
        \cup { [ZeroNewOrderSingleRequest EXCEPT !.pegOffsetValuePct = one] : one \in Sample(8) }
        \cup { [ZeroNewOrderSingleRequest EXCEPT !.clOrdId = one] : one \in Sample(8) }
        \cup { [ZeroNewOrderSingleRequest EXCEPT !.securityId = one] : one \in Sample(8) }
        \cup { [ZeroNewOrderSingleRequest EXCEPT !.partyIdClientId = one] : one \in Sample(8) }
        \cup { [ZeroNewOrderSingleRequest EXCEPT !.partyIdInvestmentDecisionMaker = one] : one \in Sample(8) }
        \cup { [ZeroNewOrderSingleRequest EXCEPT !.executingTrader = one] : one \in Sample(8) }
        \cup { [ZeroNewOrderSingleRequest EXCEPT !.quoteId = one] : one \in Sample(8) }
        \cup { [ZeroNewOrderSingleRequest EXCEPT !.expireDate = one] : one \in Sample(4) }
        \cup { [ZeroNewOrderSingleRequest EXCEPT !.marketSegmentId = one] : one \in Sample(4) }
        \cup { [ZeroNewOrderSingleRequest EXCEPT !.targetPartyIdSessionId = one] : one \in Sample(4) }
        \cup { [ZeroNewOrderSingleRequest EXCEPT !.matchInstCrossId = one] : one \in Sample(4) }
        \cup { [ZeroNewOrderSingleRequest EXCEPT !.crossMatchInstruction = one] : one \in Sample(1) }
        \cup { [ZeroNewOrderSingleRequest EXCEPT !.applSeqIndicator = one] : one \in Sample(1) }
        \cup { [ZeroNewOrderSingleRequest EXCEPT !.side = one] : one \in Sample(1) }
        \cup { [ZeroNewOrderSingleRequest EXCEPT !.ordType = one] : one \in Sample(1) }
        \cup { [ZeroNewOrderSingleRequest EXCEPT !.priceValidityCheckType = one] : one \in Sample(1) }
        \cup { [ZeroNewOrderSingleRequest EXCEPT !.valueCheckTypeValue = one] : one \in Sample(1) }
        \cup { [ZeroNewOrderSingleRequest EXCEPT !.valueCheckTypeQuantity = one] : one \in Sample(1) }
        \cup { [ZeroNewOrderSingleRequest EXCEPT !.orderAttributeLiquidityProvision = one] : one \in Sample(1) }
        \cup { [ZeroNewOrderSingleRequest EXCEPT !.timeInForce = one] : one \in Sample(1) }
        \cup { [ZeroNewOrderSingleRequest EXCEPT !.execInst = one] : one \in Sample(1) }
        \cup { [ZeroNewOrderSingleRequest EXCEPT !.tradingSessionSubId = one] : one \in Sample(1) }
        \cup { [ZeroNewOrderSingleRequest EXCEPT !.tradeAtCloseOptIn = one] : one \in Sample(1) }
        \cup { [ZeroNewOrderSingleRequest EXCEPT !.tradingCapacity = one] : one \in Sample(1) }
        \cup { [ZeroNewOrderSingleRequest EXCEPT !.midPointType = one] : one \in Sample(1) }
        \cup { [ZeroNewOrderSingleRequest EXCEPT !.orderOrigination = one] : one \in Sample(1) }
        \cup { [ZeroNewOrderSingleRequest EXCEPT !.partyIdInvestmentDecisionMakerQualifier = one] : one \in Sample(1) }
        \cup { [ZeroNewOrderSingleRequest EXCEPT !.executingTraderQualifier = one] : one \in Sample(1) }
        \cup { [ZeroNewOrderSingleRequest EXCEPT !.partyExecutingFirm = one] : one \in Sample(5) }
        \cup { [ZeroNewOrderSingleRequest EXCEPT !.partyExecutingTrader = one] : one \in Sample(6) }
        \cup { [ZeroNewOrderSingleRequest EXCEPT !.freeText1 = one] : one \in Sample(12) }
        \cup { [ZeroNewOrderSingleRequest EXCEPT !.freeText2 = one] : one \in Sample(12) }
        \cup { [ZeroNewOrderSingleRequest EXCEPT !.freeText4 = one] : one \in Sample(16) }
        \cup { [ZeroNewOrderSingleRequest EXCEPT !.fixClOrdId = one] : one \in Sample(20) }

(***************************************************************************)
(* Request Header Comp: 8 bytes                                            *)
(***************************************************************************)

RequestHeaderComp25 ==
    [ msgSeqNum   : Sample(4),
      senderSubId : Sample(4) ]

EncodeRequestHeaderComp25(message) ==
    message.msgSeqNum
        \o message.senderSubId

DecodeRequestHeaderComp25(bytes) ==
    LET msgSeqNum == ReadBytes(bytes, 4) IN IF ~msgSeqNum.ok THEN Fail ELSE
    LET senderSubId == ReadBytes(msgSeqNum.rest, 4) IN IF ~senderSubId.ok THEN Fail ELSE
    Ok([ msgSeqNum   |-> msgSeqNum.value,
         senderSubId |-> senderSubId.value ], senderSubId.rest)

ZeroRequestHeaderComp25 ==
    [ msgSeqNum   |-> [i \in 1 .. 4 |-> 0],
      senderSubId |-> [i \in 1 .. 4 |-> 0] ]

(* Request Header Comp at zero, then each field in turn at the values it is checked at *)
CheckedRequestHeaderComp25 ==
    { ZeroRequestHeaderComp25 }
        \cup { [ZeroRequestHeaderComp25 EXCEPT !.msgSeqNum = one] : one \in Sample(4) }
        \cup { [ZeroRequestHeaderComp25 EXCEPT !.senderSubId = one] : one \in Sample(4) }

(***************************************************************************)
(* New Order Single Short Request: 106 bytes                               *)
(***************************************************************************)

NewOrderSingleShortRequest ==
    [ networkMsgId                            : Sample(8),
      pad2                                    : Sample(2),
      requestHeaderComp                       : RequestHeaderComp25,
      securityId                              : Sample(8),
      price                                   : Sample(8),
      orderQty                                : Sample(8),
      minQty                                  : Sample(8),
      clOrdId                                 : Sample(8),
      partyIdClientId                         : Sample(8),
      partyIdInvestmentDecisionMaker          : Sample(8),
      executingTrader                         : Sample(8),
      matchInstCrossId                        : Sample(4),
      enrichmentRuleId                        : Sample(2),
      crossMatchInstruction                   : Sample(1),
      side                                    : Sample(1),
      applSeqIndicator                        : Sample(1),
      priceValidityCheckType                  : Sample(1),
      valueCheckTypeValue                     : Sample(1),
      valueCheckTypeQuantity                  : Sample(1),
      orderAttributeLiquidityProvision        : Sample(1),
      timeInForce                             : Sample(1),
      execInst                                : Sample(1),
      tradingCapacity                         : Sample(1),
      midPointType                            : Sample(1),
      orderOrigination                        : Sample(1),
      partyIdInvestmentDecisionMakerQualifier : Sample(1),
      executingTraderQualifier                : Sample(1),
      pad4                                    : Sample(4) ]

EncodeNewOrderSingleShortRequest(message) ==
    message.networkMsgId
        \o message.pad2
        \o EncodeRequestHeaderComp25(message.requestHeaderComp)
        \o message.securityId
        \o message.price
        \o message.orderQty
        \o message.minQty
        \o message.clOrdId
        \o message.partyIdClientId
        \o message.partyIdInvestmentDecisionMaker
        \o message.executingTrader
        \o message.matchInstCrossId
        \o message.enrichmentRuleId
        \o message.crossMatchInstruction
        \o message.side
        \o message.applSeqIndicator
        \o message.priceValidityCheckType
        \o message.valueCheckTypeValue
        \o message.valueCheckTypeQuantity
        \o message.orderAttributeLiquidityProvision
        \o message.timeInForce
        \o message.execInst
        \o message.tradingCapacity
        \o message.midPointType
        \o message.orderOrigination
        \o message.partyIdInvestmentDecisionMakerQualifier
        \o message.executingTraderQualifier
        \o message.pad4

DecodeNewOrderSingleShortRequest(bytes) ==
    LET networkMsgId == ReadBytes(bytes, 8) IN IF ~networkMsgId.ok THEN Fail ELSE
    LET pad2 == ReadBytes(networkMsgId.rest, 2) IN IF ~pad2.ok THEN Fail ELSE
    LET requestHeaderComp == DecodeRequestHeaderComp25(pad2.rest) IN IF ~requestHeaderComp.ok THEN Fail ELSE
    LET securityId == ReadBytes(requestHeaderComp.rest, 8) IN IF ~securityId.ok THEN Fail ELSE
    LET price == ReadBytes(securityId.rest, 8) IN IF ~price.ok THEN Fail ELSE
    LET orderQty == ReadBytes(price.rest, 8) IN IF ~orderQty.ok THEN Fail ELSE
    LET minQty == ReadBytes(orderQty.rest, 8) IN IF ~minQty.ok THEN Fail ELSE
    LET clOrdId == ReadBytes(minQty.rest, 8) IN IF ~clOrdId.ok THEN Fail ELSE
    LET partyIdClientId == ReadBytes(clOrdId.rest, 8) IN IF ~partyIdClientId.ok THEN Fail ELSE
    LET partyIdInvestmentDecisionMaker == ReadBytes(partyIdClientId.rest, 8) IN IF ~partyIdInvestmentDecisionMaker.ok THEN Fail ELSE
    LET executingTrader == ReadBytes(partyIdInvestmentDecisionMaker.rest, 8) IN IF ~executingTrader.ok THEN Fail ELSE
    LET matchInstCrossId == ReadBytes(executingTrader.rest, 4) IN IF ~matchInstCrossId.ok THEN Fail ELSE
    LET enrichmentRuleId == ReadBytes(matchInstCrossId.rest, 2) IN IF ~enrichmentRuleId.ok THEN Fail ELSE
    LET crossMatchInstruction == ReadBytes(enrichmentRuleId.rest, 1) IN IF ~crossMatchInstruction.ok THEN Fail ELSE
    LET side == ReadBytes(crossMatchInstruction.rest, 1) IN IF ~side.ok THEN Fail ELSE
    LET applSeqIndicator == ReadBytes(side.rest, 1) IN IF ~applSeqIndicator.ok THEN Fail ELSE
    LET priceValidityCheckType == ReadBytes(applSeqIndicator.rest, 1) IN IF ~priceValidityCheckType.ok THEN Fail ELSE
    LET valueCheckTypeValue == ReadBytes(priceValidityCheckType.rest, 1) IN IF ~valueCheckTypeValue.ok THEN Fail ELSE
    LET valueCheckTypeQuantity == ReadBytes(valueCheckTypeValue.rest, 1) IN IF ~valueCheckTypeQuantity.ok THEN Fail ELSE
    LET orderAttributeLiquidityProvision == ReadBytes(valueCheckTypeQuantity.rest, 1) IN IF ~orderAttributeLiquidityProvision.ok THEN Fail ELSE
    LET timeInForce == ReadBytes(orderAttributeLiquidityProvision.rest, 1) IN IF ~timeInForce.ok THEN Fail ELSE
    LET execInst == ReadBytes(timeInForce.rest, 1) IN IF ~execInst.ok THEN Fail ELSE
    LET tradingCapacity == ReadBytes(execInst.rest, 1) IN IF ~tradingCapacity.ok THEN Fail ELSE
    LET midPointType == ReadBytes(tradingCapacity.rest, 1) IN IF ~midPointType.ok THEN Fail ELSE
    LET orderOrigination == ReadBytes(midPointType.rest, 1) IN IF ~orderOrigination.ok THEN Fail ELSE
    LET partyIdInvestmentDecisionMakerQualifier == ReadBytes(orderOrigination.rest, 1) IN IF ~partyIdInvestmentDecisionMakerQualifier.ok THEN Fail ELSE
    LET executingTraderQualifier == ReadBytes(partyIdInvestmentDecisionMakerQualifier.rest, 1) IN IF ~executingTraderQualifier.ok THEN Fail ELSE
    LET pad4 == ReadBytes(executingTraderQualifier.rest, 4) IN IF ~pad4.ok THEN Fail ELSE
    Ok([ networkMsgId                            |-> networkMsgId.value,
         pad2                                    |-> pad2.value,
         requestHeaderComp                       |-> requestHeaderComp.value,
         securityId                              |-> securityId.value,
         price                                   |-> price.value,
         orderQty                                |-> orderQty.value,
         minQty                                  |-> minQty.value,
         clOrdId                                 |-> clOrdId.value,
         partyIdClientId                         |-> partyIdClientId.value,
         partyIdInvestmentDecisionMaker          |-> partyIdInvestmentDecisionMaker.value,
         executingTrader                         |-> executingTrader.value,
         matchInstCrossId                        |-> matchInstCrossId.value,
         enrichmentRuleId                        |-> enrichmentRuleId.value,
         crossMatchInstruction                   |-> crossMatchInstruction.value,
         side                                    |-> side.value,
         applSeqIndicator                        |-> applSeqIndicator.value,
         priceValidityCheckType                  |-> priceValidityCheckType.value,
         valueCheckTypeValue                     |-> valueCheckTypeValue.value,
         valueCheckTypeQuantity                  |-> valueCheckTypeQuantity.value,
         orderAttributeLiquidityProvision        |-> orderAttributeLiquidityProvision.value,
         timeInForce                             |-> timeInForce.value,
         execInst                                |-> execInst.value,
         tradingCapacity                         |-> tradingCapacity.value,
         midPointType                            |-> midPointType.value,
         orderOrigination                        |-> orderOrigination.value,
         partyIdInvestmentDecisionMakerQualifier |-> partyIdInvestmentDecisionMakerQualifier.value,
         executingTraderQualifier                |-> executingTraderQualifier.value,
         pad4                                    |-> pad4.value ], pad4.rest)

ZeroNewOrderSingleShortRequest ==
    [ networkMsgId                            |-> [i \in 1 .. 8 |-> 0],
      pad2                                    |-> [i \in 1 .. 2 |-> 0],
      requestHeaderComp                       |-> ZeroRequestHeaderComp25,
      securityId                              |-> [i \in 1 .. 8 |-> 0],
      price                                   |-> [i \in 1 .. 8 |-> 0],
      orderQty                                |-> [i \in 1 .. 8 |-> 0],
      minQty                                  |-> [i \in 1 .. 8 |-> 0],
      clOrdId                                 |-> [i \in 1 .. 8 |-> 0],
      partyIdClientId                         |-> [i \in 1 .. 8 |-> 0],
      partyIdInvestmentDecisionMaker          |-> [i \in 1 .. 8 |-> 0],
      executingTrader                         |-> [i \in 1 .. 8 |-> 0],
      matchInstCrossId                        |-> [i \in 1 .. 4 |-> 0],
      enrichmentRuleId                        |-> [i \in 1 .. 2 |-> 0],
      crossMatchInstruction                   |-> [i \in 1 .. 1 |-> 0],
      side                                    |-> [i \in 1 .. 1 |-> 0],
      applSeqIndicator                        |-> [i \in 1 .. 1 |-> 0],
      priceValidityCheckType                  |-> [i \in 1 .. 1 |-> 0],
      valueCheckTypeValue                     |-> [i \in 1 .. 1 |-> 0],
      valueCheckTypeQuantity                  |-> [i \in 1 .. 1 |-> 0],
      orderAttributeLiquidityProvision        |-> [i \in 1 .. 1 |-> 0],
      timeInForce                             |-> [i \in 1 .. 1 |-> 0],
      execInst                                |-> [i \in 1 .. 1 |-> 0],
      tradingCapacity                         |-> [i \in 1 .. 1 |-> 0],
      midPointType                            |-> [i \in 1 .. 1 |-> 0],
      orderOrigination                        |-> [i \in 1 .. 1 |-> 0],
      partyIdInvestmentDecisionMakerQualifier |-> [i \in 1 .. 1 |-> 0],
      executingTraderQualifier                |-> [i \in 1 .. 1 |-> 0],
      pad4                                    |-> [i \in 1 .. 4 |-> 0] ]

(* New Order Single Short Request at zero, then each field in turn at the values it is checked at *)
CheckedNewOrderSingleShortRequest ==
    { ZeroNewOrderSingleShortRequest }
        \cup { [ZeroNewOrderSingleShortRequest EXCEPT !.networkMsgId = one] : one \in Sample(8) }
        \cup { [ZeroNewOrderSingleShortRequest EXCEPT !.pad2 = one] : one \in Sample(2) }
        \cup { [ZeroNewOrderSingleShortRequest EXCEPT !.requestHeaderComp = one] : one \in CheckedRequestHeaderComp25 }
        \cup { [ZeroNewOrderSingleShortRequest EXCEPT !.securityId = one] : one \in Sample(8) }
        \cup { [ZeroNewOrderSingleShortRequest EXCEPT !.price = one] : one \in Sample(8) }
        \cup { [ZeroNewOrderSingleShortRequest EXCEPT !.orderQty = one] : one \in Sample(8) }
        \cup { [ZeroNewOrderSingleShortRequest EXCEPT !.minQty = one] : one \in Sample(8) }
        \cup { [ZeroNewOrderSingleShortRequest EXCEPT !.clOrdId = one] : one \in Sample(8) }
        \cup { [ZeroNewOrderSingleShortRequest EXCEPT !.partyIdClientId = one] : one \in Sample(8) }
        \cup { [ZeroNewOrderSingleShortRequest EXCEPT !.partyIdInvestmentDecisionMaker = one] : one \in Sample(8) }
        \cup { [ZeroNewOrderSingleShortRequest EXCEPT !.executingTrader = one] : one \in Sample(8) }
        \cup { [ZeroNewOrderSingleShortRequest EXCEPT !.matchInstCrossId = one] : one \in Sample(4) }
        \cup { [ZeroNewOrderSingleShortRequest EXCEPT !.enrichmentRuleId = one] : one \in Sample(2) }
        \cup { [ZeroNewOrderSingleShortRequest EXCEPT !.crossMatchInstruction = one] : one \in Sample(1) }
        \cup { [ZeroNewOrderSingleShortRequest EXCEPT !.side = one] : one \in Sample(1) }
        \cup { [ZeroNewOrderSingleShortRequest EXCEPT !.applSeqIndicator = one] : one \in Sample(1) }
        \cup { [ZeroNewOrderSingleShortRequest EXCEPT !.priceValidityCheckType = one] : one \in Sample(1) }
        \cup { [ZeroNewOrderSingleShortRequest EXCEPT !.valueCheckTypeValue = one] : one \in Sample(1) }
        \cup { [ZeroNewOrderSingleShortRequest EXCEPT !.valueCheckTypeQuantity = one] : one \in Sample(1) }
        \cup { [ZeroNewOrderSingleShortRequest EXCEPT !.orderAttributeLiquidityProvision = one] : one \in Sample(1) }
        \cup { [ZeroNewOrderSingleShortRequest EXCEPT !.timeInForce = one] : one \in Sample(1) }
        \cup { [ZeroNewOrderSingleShortRequest EXCEPT !.execInst = one] : one \in Sample(1) }
        \cup { [ZeroNewOrderSingleShortRequest EXCEPT !.tradingCapacity = one] : one \in Sample(1) }
        \cup { [ZeroNewOrderSingleShortRequest EXCEPT !.midPointType = one] : one \in Sample(1) }
        \cup { [ZeroNewOrderSingleShortRequest EXCEPT !.orderOrigination = one] : one \in Sample(1) }
        \cup { [ZeroNewOrderSingleShortRequest EXCEPT !.partyIdInvestmentDecisionMakerQualifier = one] : one \in Sample(1) }
        \cup { [ZeroNewOrderSingleShortRequest EXCEPT !.executingTraderQualifier = one] : one \in Sample(1) }
        \cup { [ZeroNewOrderSingleShortRequest EXCEPT !.pad4 = one] : one \in Sample(4) }

(***************************************************************************)
(* Request Header Comp: 8 bytes                                            *)
(***************************************************************************)

RequestHeaderComp26 ==
    [ msgSeqNum   : Sample(4),
      senderSubId : Sample(4) ]

EncodeRequestHeaderComp26(message) ==
    message.msgSeqNum
        \o message.senderSubId

DecodeRequestHeaderComp26(bytes) ==
    LET msgSeqNum == ReadBytes(bytes, 4) IN IF ~msgSeqNum.ok THEN Fail ELSE
    LET senderSubId == ReadBytes(msgSeqNum.rest, 4) IN IF ~senderSubId.ok THEN Fail ELSE
    Ok([ msgSeqNum   |-> msgSeqNum.value,
         senderSubId |-> senderSubId.value ], senderSubId.rest)

ZeroRequestHeaderComp26 ==
    [ msgSeqNum   |-> [i \in 1 .. 4 |-> 0],
      senderSubId |-> [i \in 1 .. 4 |-> 0] ]

(* Request Header Comp at zero, then each field in turn at the values it is checked at *)
CheckedRequestHeaderComp26 ==
    { ZeroRequestHeaderComp26 }
        \cup { [ZeroRequestHeaderComp26 EXCEPT !.msgSeqNum = one] : one \in Sample(4) }
        \cup { [ZeroRequestHeaderComp26 EXCEPT !.senderSubId = one] : one \in Sample(4) }

(***************************************************************************)
(* Side Alloc Otc Grp Comp: 56 bytes                                       *)
(***************************************************************************)

SideAllocOtcGrpComp ==
    [ side                 : Sample(1),
      tradingCapacity      : Sample(1),
      partyExecutingFirm   : Sample(5),
      partyExecutingTrader : Sample(6),
      freeText1            : Sample(12),
      freeText2            : Sample(12),
      freeText4            : Sample(16),
      pad3                 : Sample(3) ]

EncodeSideAllocOtcGrpComp(message) ==
    message.side
        \o message.tradingCapacity
        \o message.partyExecutingFirm
        \o message.partyExecutingTrader
        \o message.freeText1
        \o message.freeText2
        \o message.freeText4
        \o message.pad3

DecodeSideAllocOtcGrpComp(bytes) ==
    LET side == ReadBytes(bytes, 1) IN IF ~side.ok THEN Fail ELSE
    LET tradingCapacity == ReadBytes(side.rest, 1) IN IF ~tradingCapacity.ok THEN Fail ELSE
    LET partyExecutingFirm == ReadBytes(tradingCapacity.rest, 5) IN IF ~partyExecutingFirm.ok THEN Fail ELSE
    LET partyExecutingTrader == ReadBytes(partyExecutingFirm.rest, 6) IN IF ~partyExecutingTrader.ok THEN Fail ELSE
    LET freeText1 == ReadBytes(partyExecutingTrader.rest, 12) IN IF ~freeText1.ok THEN Fail ELSE
    LET freeText2 == ReadBytes(freeText1.rest, 12) IN IF ~freeText2.ok THEN Fail ELSE
    LET freeText4 == ReadBytes(freeText2.rest, 16) IN IF ~freeText4.ok THEN Fail ELSE
    LET pad3 == ReadBytes(freeText4.rest, 3) IN IF ~pad3.ok THEN Fail ELSE
    Ok([ side                 |-> side.value,
         tradingCapacity      |-> tradingCapacity.value,
         partyExecutingFirm   |-> partyExecutingFirm.value,
         partyExecutingTrader |-> partyExecutingTrader.value,
         freeText1            |-> freeText1.value,
         freeText2            |-> freeText2.value,
         freeText4            |-> freeText4.value,
         pad3                 |-> pad3.value ], pad3.rest)

ZeroSideAllocOtcGrpComp ==
    [ side                 |-> [i \in 1 .. 1 |-> 0],
      tradingCapacity      |-> [i \in 1 .. 1 |-> 0],
      partyExecutingFirm   |-> [i \in 1 .. 5 |-> 0],
      partyExecutingTrader |-> [i \in 1 .. 6 |-> 0],
      freeText1            |-> [i \in 1 .. 12 |-> 0],
      freeText2            |-> [i \in 1 .. 12 |-> 0],
      freeText4            |-> [i \in 1 .. 16 |-> 0],
      pad3                 |-> [i \in 1 .. 3 |-> 0] ]

(* Side Alloc Otc Grp Comp at zero, then each field in turn at the values it is checked at *)
CheckedSideAllocOtcGrpComp ==
    { ZeroSideAllocOtcGrpComp }
        \cup { [ZeroSideAllocOtcGrpComp EXCEPT !.side = one] : one \in Sample(1) }
        \cup { [ZeroSideAllocOtcGrpComp EXCEPT !.tradingCapacity = one] : one \in Sample(1) }
        \cup { [ZeroSideAllocOtcGrpComp EXCEPT !.partyExecutingFirm = one] : one \in Sample(5) }
        \cup { [ZeroSideAllocOtcGrpComp EXCEPT !.partyExecutingTrader = one] : one \in Sample(6) }
        \cup { [ZeroSideAllocOtcGrpComp EXCEPT !.freeText1 = one] : one \in Sample(12) }
        \cup { [ZeroSideAllocOtcGrpComp EXCEPT !.freeText2 = one] : one \in Sample(12) }
        \cup { [ZeroSideAllocOtcGrpComp EXCEPT !.freeText4 = one] : one \in Sample(16) }
        \cup { [ZeroSideAllocOtcGrpComp EXCEPT !.pad3 = one] : one \in Sample(3) }

(* A run of Side Alloc Otc Grp Comp, written one after another *)
RECURSIVE EncodeSideAllocOtcGrpCompList(_)
EncodeSideAllocOtcGrpCompList(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeSideAllocOtcGrpComp(Head(messages)) \o EncodeSideAllocOtcGrpCompList(Tail(messages))

(* As many Side Alloc Otc Grp Comp as the field that counts them says *)
RECURSIVE ReadSideAllocOtcGrpCompList(_, _)
ReadSideAllocOtcGrpCompList(bytes, count) ==
    IF count = 0
    THEN Ok(<< >>, bytes)
    ELSE LET one == DecodeSideAllocOtcGrpComp(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadSideAllocOtcGrpCompList(one.rest, count - 1)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Side Alloc Otc Grp Comp of each kind, for the lists that carry them *)
OneSideAllocOtcGrpComp == { ZeroSideAllocOtcGrpComp }

(***************************************************************************)
(* Otc Upload Request                                                      *)
(***************************************************************************)

OtcUploadRequest ==
    [ networkMsgId        : Sample(8),
      pad2                : Sample(2),
      requestHeaderComp   : RequestHeaderComp26,
      securityId          : Sample(8),
      lastPx              : Sample(8),
      lastQty             : Sample(8),
      settlCurrFxRate     : Sample(8),
      transBkdTime        : Sample(8),
      transactionCostAmt  : Sample(8),
      marketSegmentId     : Sample(4),
      settlDate           : Sample(4),
      tradeReportType     : Sample(1),
      transactionCostCode : Sample(1),
      tradePlatform       : Sample(1),
      settlCurrency       : Sample(3),
      tradeReportId       : Sample(20),
      regulatoryTradeId   : Sample(52),
      pad1                : Sample(1),
      sideAllocOtcGrpComp : SampleLists(OneSideAllocOtcGrpComp) ]

EncodeOtcUploadRequest(message) ==
    message.networkMsgId
        \o message.pad2
        \o EncodeRequestHeaderComp26(message.requestHeaderComp)
        \o message.securityId
        \o message.lastPx
        \o message.lastQty
        \o message.settlCurrFxRate
        \o message.transBkdTime
        \o message.transactionCostAmt
        \o message.marketSegmentId
        \o message.settlDate
        \o message.tradeReportType
        \o EncodeUIntBE(Len(message.sideAllocOtcGrpComp), 1)
        \o message.transactionCostCode
        \o message.tradePlatform
        \o message.settlCurrency
        \o message.tradeReportId
        \o message.regulatoryTradeId
        \o message.pad1
        \o EncodeSideAllocOtcGrpCompList(message.sideAllocOtcGrpComp)

DecodeOtcUploadRequest(bytes) ==
    LET networkMsgId == ReadBytes(bytes, 8) IN IF ~networkMsgId.ok THEN Fail ELSE
    LET pad2 == ReadBytes(networkMsgId.rest, 2) IN IF ~pad2.ok THEN Fail ELSE
    LET requestHeaderComp == DecodeRequestHeaderComp26(pad2.rest) IN IF ~requestHeaderComp.ok THEN Fail ELSE
    LET securityId == ReadBytes(requestHeaderComp.rest, 8) IN IF ~securityId.ok THEN Fail ELSE
    LET lastPx == ReadBytes(securityId.rest, 8) IN IF ~lastPx.ok THEN Fail ELSE
    LET lastQty == ReadBytes(lastPx.rest, 8) IN IF ~lastQty.ok THEN Fail ELSE
    LET settlCurrFxRate == ReadBytes(lastQty.rest, 8) IN IF ~settlCurrFxRate.ok THEN Fail ELSE
    LET transBkdTime == ReadBytes(settlCurrFxRate.rest, 8) IN IF ~transBkdTime.ok THEN Fail ELSE
    LET transactionCostAmt == ReadBytes(transBkdTime.rest, 8) IN IF ~transactionCostAmt.ok THEN Fail ELSE
    LET marketSegmentId == ReadBytes(transactionCostAmt.rest, 4) IN IF ~marketSegmentId.ok THEN Fail ELSE
    LET settlDate == ReadBytes(marketSegmentId.rest, 4) IN IF ~settlDate.ok THEN Fail ELSE
    LET tradeReportType == ReadBytes(settlDate.rest, 1) IN IF ~tradeReportType.ok THEN Fail ELSE
    LET noSideOtcAllocs == ReadUIntBE(tradeReportType.rest, 1) IN IF ~noSideOtcAllocs.ok THEN Fail ELSE
    LET transactionCostCode == ReadBytes(noSideOtcAllocs.rest, 1) IN IF ~transactionCostCode.ok THEN Fail ELSE
    LET tradePlatform == ReadBytes(transactionCostCode.rest, 1) IN IF ~tradePlatform.ok THEN Fail ELSE
    LET settlCurrency == ReadBytes(tradePlatform.rest, 3) IN IF ~settlCurrency.ok THEN Fail ELSE
    LET tradeReportId == ReadBytes(settlCurrency.rest, 20) IN IF ~tradeReportId.ok THEN Fail ELSE
    LET regulatoryTradeId == ReadBytes(tradeReportId.rest, 52) IN IF ~regulatoryTradeId.ok THEN Fail ELSE
    LET pad1 == ReadBytes(regulatoryTradeId.rest, 1) IN IF ~pad1.ok THEN Fail ELSE
    LET sideAllocOtcGrpComp == ReadSideAllocOtcGrpCompList(pad1.rest, noSideOtcAllocs.value) IN IF ~sideAllocOtcGrpComp.ok THEN Fail ELSE
    Ok([ networkMsgId        |-> networkMsgId.value,
         pad2                |-> pad2.value,
         requestHeaderComp   |-> requestHeaderComp.value,
         securityId          |-> securityId.value,
         lastPx              |-> lastPx.value,
         lastQty             |-> lastQty.value,
         settlCurrFxRate     |-> settlCurrFxRate.value,
         transBkdTime        |-> transBkdTime.value,
         transactionCostAmt  |-> transactionCostAmt.value,
         marketSegmentId     |-> marketSegmentId.value,
         settlDate           |-> settlDate.value,
         tradeReportType     |-> tradeReportType.value,
         transactionCostCode |-> transactionCostCode.value,
         tradePlatform       |-> tradePlatform.value,
         settlCurrency       |-> settlCurrency.value,
         tradeReportId       |-> tradeReportId.value,
         regulatoryTradeId   |-> regulatoryTradeId.value,
         pad1                |-> pad1.value,
         sideAllocOtcGrpComp |-> sideAllocOtcGrpComp.value ], sideAllocOtcGrpComp.rest)

ZeroOtcUploadRequest ==
    [ networkMsgId        |-> [i \in 1 .. 8 |-> 0],
      pad2                |-> [i \in 1 .. 2 |-> 0],
      requestHeaderComp   |-> ZeroRequestHeaderComp26,
      securityId          |-> [i \in 1 .. 8 |-> 0],
      lastPx              |-> [i \in 1 .. 8 |-> 0],
      lastQty             |-> [i \in 1 .. 8 |-> 0],
      settlCurrFxRate     |-> [i \in 1 .. 8 |-> 0],
      transBkdTime        |-> [i \in 1 .. 8 |-> 0],
      transactionCostAmt  |-> [i \in 1 .. 8 |-> 0],
      marketSegmentId     |-> [i \in 1 .. 4 |-> 0],
      settlDate           |-> [i \in 1 .. 4 |-> 0],
      tradeReportType     |-> [i \in 1 .. 1 |-> 0],
      transactionCostCode |-> [i \in 1 .. 1 |-> 0],
      tradePlatform       |-> [i \in 1 .. 1 |-> 0],
      settlCurrency       |-> [i \in 1 .. 3 |-> 0],
      tradeReportId       |-> [i \in 1 .. 20 |-> 0],
      regulatoryTradeId   |-> [i \in 1 .. 52 |-> 0],
      pad1                |-> [i \in 1 .. 1 |-> 0],
      sideAllocOtcGrpComp |-> << >> ]

(* Otc Upload Request at zero, then each field in turn at the values it is checked at *)
CheckedOtcUploadRequest ==
    { ZeroOtcUploadRequest }
        \cup { [ZeroOtcUploadRequest EXCEPT !.networkMsgId = one] : one \in Sample(8) }
        \cup { [ZeroOtcUploadRequest EXCEPT !.pad2 = one] : one \in Sample(2) }
        \cup { [ZeroOtcUploadRequest EXCEPT !.requestHeaderComp = one] : one \in CheckedRequestHeaderComp26 }
        \cup { [ZeroOtcUploadRequest EXCEPT !.securityId = one] : one \in Sample(8) }
        \cup { [ZeroOtcUploadRequest EXCEPT !.lastPx = one] : one \in Sample(8) }
        \cup { [ZeroOtcUploadRequest EXCEPT !.lastQty = one] : one \in Sample(8) }
        \cup { [ZeroOtcUploadRequest EXCEPT !.settlCurrFxRate = one] : one \in Sample(8) }
        \cup { [ZeroOtcUploadRequest EXCEPT !.transBkdTime = one] : one \in Sample(8) }
        \cup { [ZeroOtcUploadRequest EXCEPT !.transactionCostAmt = one] : one \in Sample(8) }
        \cup { [ZeroOtcUploadRequest EXCEPT !.marketSegmentId = one] : one \in Sample(4) }
        \cup { [ZeroOtcUploadRequest EXCEPT !.settlDate = one] : one \in Sample(4) }
        \cup { [ZeroOtcUploadRequest EXCEPT !.tradeReportType = one] : one \in Sample(1) }
        \cup { [ZeroOtcUploadRequest EXCEPT !.transactionCostCode = one] : one \in Sample(1) }
        \cup { [ZeroOtcUploadRequest EXCEPT !.tradePlatform = one] : one \in Sample(1) }
        \cup { [ZeroOtcUploadRequest EXCEPT !.settlCurrency = one] : one \in Sample(3) }
        \cup { [ZeroOtcUploadRequest EXCEPT !.tradeReportId = one] : one \in Sample(20) }
        \cup { [ZeroOtcUploadRequest EXCEPT !.regulatoryTradeId = one] : one \in Sample(52) }
        \cup { [ZeroOtcUploadRequest EXCEPT !.pad1 = one] : one \in Sample(1) }
        \cup { [ZeroOtcUploadRequest EXCEPT !.sideAllocOtcGrpComp = one] : one \in SampleLists(OneSideAllocOtcGrpComp) }

(***************************************************************************)
(* Request Header Comp: 8 bytes                                            *)
(***************************************************************************)

RequestHeaderComp27 ==
    [ msgSeqNum   : Sample(4),
      senderSubId : Sample(4) ]

EncodeRequestHeaderComp27(message) ==
    message.msgSeqNum
        \o message.senderSubId

DecodeRequestHeaderComp27(bytes) ==
    LET msgSeqNum == ReadBytes(bytes, 4) IN IF ~msgSeqNum.ok THEN Fail ELSE
    LET senderSubId == ReadBytes(msgSeqNum.rest, 4) IN IF ~senderSubId.ok THEN Fail ELSE
    Ok([ msgSeqNum   |-> msgSeqNum.value,
         senderSubId |-> senderSubId.value ], senderSubId.rest)

ZeroRequestHeaderComp27 ==
    [ msgSeqNum   |-> [i \in 1 .. 4 |-> 0],
      senderSubId |-> [i \in 1 .. 4 |-> 0] ]

(* Request Header Comp at zero, then each field in turn at the values it is checked at *)
CheckedRequestHeaderComp27 ==
    { ZeroRequestHeaderComp27 }
        \cup { [ZeroRequestHeaderComp27 EXCEPT !.msgSeqNum = one] : one \in Sample(4) }
        \cup { [ZeroRequestHeaderComp27 EXCEPT !.senderSubId = one] : one \in Sample(4) }

(***************************************************************************)
(* Ping Request: 26 bytes                                                  *)
(***************************************************************************)

PingRequest ==
    [ networkMsgId      : Sample(8),
      pad2              : Sample(2),
      requestHeaderComp : RequestHeaderComp27,
      partitionId       : Sample(2),
      pad6              : Sample(6) ]

EncodePingRequest(message) ==
    message.networkMsgId
        \o message.pad2
        \o EncodeRequestHeaderComp27(message.requestHeaderComp)
        \o message.partitionId
        \o message.pad6

DecodePingRequest(bytes) ==
    LET networkMsgId == ReadBytes(bytes, 8) IN IF ~networkMsgId.ok THEN Fail ELSE
    LET pad2 == ReadBytes(networkMsgId.rest, 2) IN IF ~pad2.ok THEN Fail ELSE
    LET requestHeaderComp == DecodeRequestHeaderComp27(pad2.rest) IN IF ~requestHeaderComp.ok THEN Fail ELSE
    LET partitionId == ReadBytes(requestHeaderComp.rest, 2) IN IF ~partitionId.ok THEN Fail ELSE
    LET pad6 == ReadBytes(partitionId.rest, 6) IN IF ~pad6.ok THEN Fail ELSE
    Ok([ networkMsgId      |-> networkMsgId.value,
         pad2              |-> pad2.value,
         requestHeaderComp |-> requestHeaderComp.value,
         partitionId       |-> partitionId.value,
         pad6              |-> pad6.value ], pad6.rest)

ZeroPingRequest ==
    [ networkMsgId      |-> [i \in 1 .. 8 |-> 0],
      pad2              |-> [i \in 1 .. 2 |-> 0],
      requestHeaderComp |-> ZeroRequestHeaderComp27,
      partitionId       |-> [i \in 1 .. 2 |-> 0],
      pad6              |-> [i \in 1 .. 6 |-> 0] ]

(* Ping Request at zero, then each field in turn at the values it is checked at *)
CheckedPingRequest ==
    { ZeroPingRequest }
        \cup { [ZeroPingRequest EXCEPT !.networkMsgId = one] : one \in Sample(8) }
        \cup { [ZeroPingRequest EXCEPT !.pad2 = one] : one \in Sample(2) }
        \cup { [ZeroPingRequest EXCEPT !.requestHeaderComp = one] : one \in CheckedRequestHeaderComp27 }
        \cup { [ZeroPingRequest EXCEPT !.partitionId = one] : one \in Sample(2) }
        \cup { [ZeroPingRequest EXCEPT !.pad6 = one] : one \in Sample(6) }

(***************************************************************************)
(* Request Header Comp: 8 bytes                                            *)
(***************************************************************************)

RequestHeaderComp28 ==
    [ msgSeqNum   : Sample(4),
      senderSubId : Sample(4) ]

EncodeRequestHeaderComp28(message) ==
    message.msgSeqNum
        \o message.senderSubId

DecodeRequestHeaderComp28(bytes) ==
    LET msgSeqNum == ReadBytes(bytes, 4) IN IF ~msgSeqNum.ok THEN Fail ELSE
    LET senderSubId == ReadBytes(msgSeqNum.rest, 4) IN IF ~senderSubId.ok THEN Fail ELSE
    Ok([ msgSeqNum   |-> msgSeqNum.value,
         senderSubId |-> senderSubId.value ], senderSubId.rest)

ZeroRequestHeaderComp28 ==
    [ msgSeqNum   |-> [i \in 1 .. 4 |-> 0],
      senderSubId |-> [i \in 1 .. 4 |-> 0] ]

(* Request Header Comp at zero, then each field in turn at the values it is checked at *)
CheckedRequestHeaderComp28 ==
    { ZeroRequestHeaderComp28 }
        \cup { [ZeroRequestHeaderComp28 EXCEPT !.msgSeqNum = one] : one \in Sample(4) }
        \cup { [ZeroRequestHeaderComp28 EXCEPT !.senderSubId = one] : one \in Sample(4) }

(***************************************************************************)
(* Risk Limit Amount Grp Comp: 16 bytes                                    *)
(***************************************************************************)

RiskLimitAmountGrpComp ==
    [ riskLimitAmount : Sample(8),
      riskLimitType   : Sample(1),
      pad7            : Sample(7) ]

EncodeRiskLimitAmountGrpComp(message) ==
    message.riskLimitAmount
        \o message.riskLimitType
        \o message.pad7

DecodeRiskLimitAmountGrpComp(bytes) ==
    LET riskLimitAmount == ReadBytes(bytes, 8) IN IF ~riskLimitAmount.ok THEN Fail ELSE
    LET riskLimitType == ReadBytes(riskLimitAmount.rest, 1) IN IF ~riskLimitType.ok THEN Fail ELSE
    LET pad7 == ReadBytes(riskLimitType.rest, 7) IN IF ~pad7.ok THEN Fail ELSE
    Ok([ riskLimitAmount |-> riskLimitAmount.value,
         riskLimitType   |-> riskLimitType.value,
         pad7            |-> pad7.value ], pad7.rest)

ZeroRiskLimitAmountGrpComp ==
    [ riskLimitAmount |-> [i \in 1 .. 8 |-> 0],
      riskLimitType   |-> [i \in 1 .. 1 |-> 0],
      pad7            |-> [i \in 1 .. 7 |-> 0] ]

(* Risk Limit Amount Grp Comp at zero, then each field in turn at the values it is checked at *)
CheckedRiskLimitAmountGrpComp ==
    { ZeroRiskLimitAmountGrpComp }
        \cup { [ZeroRiskLimitAmountGrpComp EXCEPT !.riskLimitAmount = one] : one \in Sample(8) }
        \cup { [ZeroRiskLimitAmountGrpComp EXCEPT !.riskLimitType = one] : one \in Sample(1) }
        \cup { [ZeroRiskLimitAmountGrpComp EXCEPT !.pad7 = one] : one \in Sample(7) }

(* A run of Risk Limit Amount Grp Comp, written one after another *)
RECURSIVE EncodeRiskLimitAmountGrpCompList(_)
EncodeRiskLimitAmountGrpCompList(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeRiskLimitAmountGrpComp(Head(messages)) \o EncodeRiskLimitAmountGrpCompList(Tail(messages))

(* As many Risk Limit Amount Grp Comp as the field that counts them says *)
RECURSIVE ReadRiskLimitAmountGrpCompList(_, _)
ReadRiskLimitAmountGrpCompList(bytes, count) ==
    IF count = 0
    THEN Ok(<< >>, bytes)
    ELSE LET one == DecodeRiskLimitAmountGrpComp(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadRiskLimitAmountGrpCompList(one.rest, count - 1)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Risk Limit Amount Grp Comp of each kind, for the lists that carry them *)
OneRiskLimitAmountGrpComp == { ZeroRiskLimitAmountGrpComp }

(***************************************************************************)
(* Pre Trade Risk Limits Definition Request                                *)
(***************************************************************************)

PreTradeRiskLimitsDefinitionRequest ==
    [ networkMsgId             : Sample(8),
      pad2                     : Sample(2),
      requestHeaderComp        : RequestHeaderComp28,
      marketSegmentId          : Sample(4),
      partyDetailStatus        : Sample(1),
      riskLimitGroup           : Sample(3),
      partyDetailExecutingUnit : Sample(5),
      pad2v3                   : Sample(2),
      riskLimitAmountGrpComp   : SampleLists(OneRiskLimitAmountGrpComp) ]

EncodePreTradeRiskLimitsDefinitionRequest(message) ==
    message.networkMsgId
        \o message.pad2
        \o EncodeRequestHeaderComp28(message.requestHeaderComp)
        \o message.marketSegmentId
        \o EncodeUIntBE(Len(message.riskLimitAmountGrpComp), 1)
        \o message.partyDetailStatus
        \o message.riskLimitGroup
        \o message.partyDetailExecutingUnit
        \o message.pad2v3
        \o EncodeRiskLimitAmountGrpCompList(message.riskLimitAmountGrpComp)

DecodePreTradeRiskLimitsDefinitionRequest(bytes) ==
    LET networkMsgId == ReadBytes(bytes, 8) IN IF ~networkMsgId.ok THEN Fail ELSE
    LET pad2 == ReadBytes(networkMsgId.rest, 2) IN IF ~pad2.ok THEN Fail ELSE
    LET requestHeaderComp == DecodeRequestHeaderComp28(pad2.rest) IN IF ~requestHeaderComp.ok THEN Fail ELSE
    LET marketSegmentId == ReadBytes(requestHeaderComp.rest, 4) IN IF ~marketSegmentId.ok THEN Fail ELSE
    LET noRiskLimitAmount == ReadUIntBE(marketSegmentId.rest, 1) IN IF ~noRiskLimitAmount.ok THEN Fail ELSE
    LET partyDetailStatus == ReadBytes(noRiskLimitAmount.rest, 1) IN IF ~partyDetailStatus.ok THEN Fail ELSE
    LET riskLimitGroup == ReadBytes(partyDetailStatus.rest, 3) IN IF ~riskLimitGroup.ok THEN Fail ELSE
    LET partyDetailExecutingUnit == ReadBytes(riskLimitGroup.rest, 5) IN IF ~partyDetailExecutingUnit.ok THEN Fail ELSE
    LET pad2v3 == ReadBytes(partyDetailExecutingUnit.rest, 2) IN IF ~pad2v3.ok THEN Fail ELSE
    LET riskLimitAmountGrpComp == ReadRiskLimitAmountGrpCompList(pad2v3.rest, noRiskLimitAmount.value) IN IF ~riskLimitAmountGrpComp.ok THEN Fail ELSE
    Ok([ networkMsgId             |-> networkMsgId.value,
         pad2                     |-> pad2.value,
         requestHeaderComp        |-> requestHeaderComp.value,
         marketSegmentId          |-> marketSegmentId.value,
         partyDetailStatus        |-> partyDetailStatus.value,
         riskLimitGroup           |-> riskLimitGroup.value,
         partyDetailExecutingUnit |-> partyDetailExecutingUnit.value,
         pad2v3                   |-> pad2v3.value,
         riskLimitAmountGrpComp   |-> riskLimitAmountGrpComp.value ], riskLimitAmountGrpComp.rest)

ZeroPreTradeRiskLimitsDefinitionRequest ==
    [ networkMsgId             |-> [i \in 1 .. 8 |-> 0],
      pad2                     |-> [i \in 1 .. 2 |-> 0],
      requestHeaderComp        |-> ZeroRequestHeaderComp28,
      marketSegmentId          |-> [i \in 1 .. 4 |-> 0],
      partyDetailStatus        |-> [i \in 1 .. 1 |-> 0],
      riskLimitGroup           |-> [i \in 1 .. 3 |-> 0],
      partyDetailExecutingUnit |-> [i \in 1 .. 5 |-> 0],
      pad2v3                   |-> [i \in 1 .. 2 |-> 0],
      riskLimitAmountGrpComp   |-> << >> ]

(* Pre Trade Risk Limits Definition Request at zero, then each field in turn at the values it is checked at *)
CheckedPreTradeRiskLimitsDefinitionRequest ==
    { ZeroPreTradeRiskLimitsDefinitionRequest }
        \cup { [ZeroPreTradeRiskLimitsDefinitionRequest EXCEPT !.networkMsgId = one] : one \in Sample(8) }
        \cup { [ZeroPreTradeRiskLimitsDefinitionRequest EXCEPT !.pad2 = one] : one \in Sample(2) }
        \cup { [ZeroPreTradeRiskLimitsDefinitionRequest EXCEPT !.requestHeaderComp = one] : one \in CheckedRequestHeaderComp28 }
        \cup { [ZeroPreTradeRiskLimitsDefinitionRequest EXCEPT !.marketSegmentId = one] : one \in Sample(4) }
        \cup { [ZeroPreTradeRiskLimitsDefinitionRequest EXCEPT !.partyDetailStatus = one] : one \in Sample(1) }
        \cup { [ZeroPreTradeRiskLimitsDefinitionRequest EXCEPT !.riskLimitGroup = one] : one \in Sample(3) }
        \cup { [ZeroPreTradeRiskLimitsDefinitionRequest EXCEPT !.partyDetailExecutingUnit = one] : one \in Sample(5) }
        \cup { [ZeroPreTradeRiskLimitsDefinitionRequest EXCEPT !.pad2v3 = one] : one \in Sample(2) }
        \cup { [ZeroPreTradeRiskLimitsDefinitionRequest EXCEPT !.riskLimitAmountGrpComp = one] : one \in SampleLists(OneRiskLimitAmountGrpComp) }

(***************************************************************************)
(* Request Header Comp: 8 bytes                                            *)
(***************************************************************************)

RequestHeaderComp29 ==
    [ msgSeqNum   : Sample(4),
      senderSubId : Sample(4) ]

EncodeRequestHeaderComp29(message) ==
    message.msgSeqNum
        \o message.senderSubId

DecodeRequestHeaderComp29(bytes) ==
    LET msgSeqNum == ReadBytes(bytes, 4) IN IF ~msgSeqNum.ok THEN Fail ELSE
    LET senderSubId == ReadBytes(msgSeqNum.rest, 4) IN IF ~senderSubId.ok THEN Fail ELSE
    Ok([ msgSeqNum   |-> msgSeqNum.value,
         senderSubId |-> senderSubId.value ], senderSubId.rest)

ZeroRequestHeaderComp29 ==
    [ msgSeqNum   |-> [i \in 1 .. 4 |-> 0],
      senderSubId |-> [i \in 1 .. 4 |-> 0] ]

(* Request Header Comp at zero, then each field in turn at the values it is checked at *)
CheckedRequestHeaderComp29 ==
    { ZeroRequestHeaderComp29 }
        \cup { [ZeroRequestHeaderComp29 EXCEPT !.msgSeqNum = one] : one \in Sample(4) }
        \cup { [ZeroRequestHeaderComp29 EXCEPT !.senderSubId = one] : one \in Sample(4) }

(***************************************************************************)
(* Quote Activation Request: 50 bytes                                      *)
(***************************************************************************)

QuoteActivationRequest ==
    [ networkMsgId                            : Sample(8),
      pad2                                    : Sample(2),
      requestHeaderComp                       : RequestHeaderComp29,
      partyIdInvestmentDecisionMaker          : Sample(8),
      executingTrader                         : Sample(8),
      marketSegmentId                         : Sample(4),
      targetPartyIdSessionId                  : Sample(4),
      massActionType                          : Sample(1),
      partyIdInvestmentDecisionMakerQualifier : Sample(1),
      executingTraderQualifier                : Sample(1),
      pad5                                    : Sample(5) ]

EncodeQuoteActivationRequest(message) ==
    message.networkMsgId
        \o message.pad2
        \o EncodeRequestHeaderComp29(message.requestHeaderComp)
        \o message.partyIdInvestmentDecisionMaker
        \o message.executingTrader
        \o message.marketSegmentId
        \o message.targetPartyIdSessionId
        \o message.massActionType
        \o message.partyIdInvestmentDecisionMakerQualifier
        \o message.executingTraderQualifier
        \o message.pad5

DecodeQuoteActivationRequest(bytes) ==
    LET networkMsgId == ReadBytes(bytes, 8) IN IF ~networkMsgId.ok THEN Fail ELSE
    LET pad2 == ReadBytes(networkMsgId.rest, 2) IN IF ~pad2.ok THEN Fail ELSE
    LET requestHeaderComp == DecodeRequestHeaderComp29(pad2.rest) IN IF ~requestHeaderComp.ok THEN Fail ELSE
    LET partyIdInvestmentDecisionMaker == ReadBytes(requestHeaderComp.rest, 8) IN IF ~partyIdInvestmentDecisionMaker.ok THEN Fail ELSE
    LET executingTrader == ReadBytes(partyIdInvestmentDecisionMaker.rest, 8) IN IF ~executingTrader.ok THEN Fail ELSE
    LET marketSegmentId == ReadBytes(executingTrader.rest, 4) IN IF ~marketSegmentId.ok THEN Fail ELSE
    LET targetPartyIdSessionId == ReadBytes(marketSegmentId.rest, 4) IN IF ~targetPartyIdSessionId.ok THEN Fail ELSE
    LET massActionType == ReadBytes(targetPartyIdSessionId.rest, 1) IN IF ~massActionType.ok THEN Fail ELSE
    LET partyIdInvestmentDecisionMakerQualifier == ReadBytes(massActionType.rest, 1) IN IF ~partyIdInvestmentDecisionMakerQualifier.ok THEN Fail ELSE
    LET executingTraderQualifier == ReadBytes(partyIdInvestmentDecisionMakerQualifier.rest, 1) IN IF ~executingTraderQualifier.ok THEN Fail ELSE
    LET pad5 == ReadBytes(executingTraderQualifier.rest, 5) IN IF ~pad5.ok THEN Fail ELSE
    Ok([ networkMsgId                            |-> networkMsgId.value,
         pad2                                    |-> pad2.value,
         requestHeaderComp                       |-> requestHeaderComp.value,
         partyIdInvestmentDecisionMaker          |-> partyIdInvestmentDecisionMaker.value,
         executingTrader                         |-> executingTrader.value,
         marketSegmentId                         |-> marketSegmentId.value,
         targetPartyIdSessionId                  |-> targetPartyIdSessionId.value,
         massActionType                          |-> massActionType.value,
         partyIdInvestmentDecisionMakerQualifier |-> partyIdInvestmentDecisionMakerQualifier.value,
         executingTraderQualifier                |-> executingTraderQualifier.value,
         pad5                                    |-> pad5.value ], pad5.rest)

ZeroQuoteActivationRequest ==
    [ networkMsgId                            |-> [i \in 1 .. 8 |-> 0],
      pad2                                    |-> [i \in 1 .. 2 |-> 0],
      requestHeaderComp                       |-> ZeroRequestHeaderComp29,
      partyIdInvestmentDecisionMaker          |-> [i \in 1 .. 8 |-> 0],
      executingTrader                         |-> [i \in 1 .. 8 |-> 0],
      marketSegmentId                         |-> [i \in 1 .. 4 |-> 0],
      targetPartyIdSessionId                  |-> [i \in 1 .. 4 |-> 0],
      massActionType                          |-> [i \in 1 .. 1 |-> 0],
      partyIdInvestmentDecisionMakerQualifier |-> [i \in 1 .. 1 |-> 0],
      executingTraderQualifier                |-> [i \in 1 .. 1 |-> 0],
      pad5                                    |-> [i \in 1 .. 5 |-> 0] ]

(* Quote Activation Request at zero, then each field in turn at the values it is checked at *)
CheckedQuoteActivationRequest ==
    { ZeroQuoteActivationRequest }
        \cup { [ZeroQuoteActivationRequest EXCEPT !.networkMsgId = one] : one \in Sample(8) }
        \cup { [ZeroQuoteActivationRequest EXCEPT !.pad2 = one] : one \in Sample(2) }
        \cup { [ZeroQuoteActivationRequest EXCEPT !.requestHeaderComp = one] : one \in CheckedRequestHeaderComp29 }
        \cup { [ZeroQuoteActivationRequest EXCEPT !.partyIdInvestmentDecisionMaker = one] : one \in Sample(8) }
        \cup { [ZeroQuoteActivationRequest EXCEPT !.executingTrader = one] : one \in Sample(8) }
        \cup { [ZeroQuoteActivationRequest EXCEPT !.marketSegmentId = one] : one \in Sample(4) }
        \cup { [ZeroQuoteActivationRequest EXCEPT !.targetPartyIdSessionId = one] : one \in Sample(4) }
        \cup { [ZeroQuoteActivationRequest EXCEPT !.massActionType = one] : one \in Sample(1) }
        \cup { [ZeroQuoteActivationRequest EXCEPT !.partyIdInvestmentDecisionMakerQualifier = one] : one \in Sample(1) }
        \cup { [ZeroQuoteActivationRequest EXCEPT !.executingTraderQualifier = one] : one \in Sample(1) }
        \cup { [ZeroQuoteActivationRequest EXCEPT !.pad5 = one] : one \in Sample(5) }

(***************************************************************************)
(* Request Header Comp: 8 bytes                                            *)
(***************************************************************************)

RequestHeaderComp30 ==
    [ msgSeqNum   : Sample(4),
      senderSubId : Sample(4) ]

EncodeRequestHeaderComp30(message) ==
    message.msgSeqNum
        \o message.senderSubId

DecodeRequestHeaderComp30(bytes) ==
    LET msgSeqNum == ReadBytes(bytes, 4) IN IF ~msgSeqNum.ok THEN Fail ELSE
    LET senderSubId == ReadBytes(msgSeqNum.rest, 4) IN IF ~senderSubId.ok THEN Fail ELSE
    Ok([ msgSeqNum   |-> msgSeqNum.value,
         senderSubId |-> senderSubId.value ], senderSubId.rest)

ZeroRequestHeaderComp30 ==
    [ msgSeqNum   |-> [i \in 1 .. 4 |-> 0],
      senderSubId |-> [i \in 1 .. 4 |-> 0] ]

(* Request Header Comp at zero, then each field in turn at the values it is checked at *)
CheckedRequestHeaderComp30 ==
    { ZeroRequestHeaderComp30 }
        \cup { [ZeroRequestHeaderComp30 EXCEPT !.msgSeqNum = one] : one \in Sample(4) }
        \cup { [ZeroRequestHeaderComp30 EXCEPT !.senderSubId = one] : one \in Sample(4) }

(***************************************************************************)
(* Rfq Request: 50 bytes                                                   *)
(***************************************************************************)

RfqRequest ==
    [ networkMsgId                      : Sample(8),
      pad2                              : Sample(2),
      requestHeaderComp                 : RequestHeaderComp30,
      securityId                        : Sample(8),
      orderQty                          : Sample(8),
      quoteId                           : Sample(8),
      marketSegmentId                   : Sample(4),
      rfqPublishIndicator               : Sample(1),
      rfqRequesterDisclosureInstruction : Sample(1),
      side                              : Sample(1),
      pad1                              : Sample(1) ]

EncodeRfqRequest(message) ==
    message.networkMsgId
        \o message.pad2
        \o EncodeRequestHeaderComp30(message.requestHeaderComp)
        \o message.securityId
        \o message.orderQty
        \o message.quoteId
        \o message.marketSegmentId
        \o message.rfqPublishIndicator
        \o message.rfqRequesterDisclosureInstruction
        \o message.side
        \o message.pad1

DecodeRfqRequest(bytes) ==
    LET networkMsgId == ReadBytes(bytes, 8) IN IF ~networkMsgId.ok THEN Fail ELSE
    LET pad2 == ReadBytes(networkMsgId.rest, 2) IN IF ~pad2.ok THEN Fail ELSE
    LET requestHeaderComp == DecodeRequestHeaderComp30(pad2.rest) IN IF ~requestHeaderComp.ok THEN Fail ELSE
    LET securityId == ReadBytes(requestHeaderComp.rest, 8) IN IF ~securityId.ok THEN Fail ELSE
    LET orderQty == ReadBytes(securityId.rest, 8) IN IF ~orderQty.ok THEN Fail ELSE
    LET quoteId == ReadBytes(orderQty.rest, 8) IN IF ~quoteId.ok THEN Fail ELSE
    LET marketSegmentId == ReadBytes(quoteId.rest, 4) IN IF ~marketSegmentId.ok THEN Fail ELSE
    LET rfqPublishIndicator == ReadBytes(marketSegmentId.rest, 1) IN IF ~rfqPublishIndicator.ok THEN Fail ELSE
    LET rfqRequesterDisclosureInstruction == ReadBytes(rfqPublishIndicator.rest, 1) IN IF ~rfqRequesterDisclosureInstruction.ok THEN Fail ELSE
    LET side == ReadBytes(rfqRequesterDisclosureInstruction.rest, 1) IN IF ~side.ok THEN Fail ELSE
    LET pad1 == ReadBytes(side.rest, 1) IN IF ~pad1.ok THEN Fail ELSE
    Ok([ networkMsgId                      |-> networkMsgId.value,
         pad2                              |-> pad2.value,
         requestHeaderComp                 |-> requestHeaderComp.value,
         securityId                        |-> securityId.value,
         orderQty                          |-> orderQty.value,
         quoteId                           |-> quoteId.value,
         marketSegmentId                   |-> marketSegmentId.value,
         rfqPublishIndicator               |-> rfqPublishIndicator.value,
         rfqRequesterDisclosureInstruction |-> rfqRequesterDisclosureInstruction.value,
         side                              |-> side.value,
         pad1                              |-> pad1.value ], pad1.rest)

ZeroRfqRequest ==
    [ networkMsgId                      |-> [i \in 1 .. 8 |-> 0],
      pad2                              |-> [i \in 1 .. 2 |-> 0],
      requestHeaderComp                 |-> ZeroRequestHeaderComp30,
      securityId                        |-> [i \in 1 .. 8 |-> 0],
      orderQty                          |-> [i \in 1 .. 8 |-> 0],
      quoteId                           |-> [i \in 1 .. 8 |-> 0],
      marketSegmentId                   |-> [i \in 1 .. 4 |-> 0],
      rfqPublishIndicator               |-> [i \in 1 .. 1 |-> 0],
      rfqRequesterDisclosureInstruction |-> [i \in 1 .. 1 |-> 0],
      side                              |-> [i \in 1 .. 1 |-> 0],
      pad1                              |-> [i \in 1 .. 1 |-> 0] ]

(* Rfq Request at zero, then each field in turn at the values it is checked at *)
CheckedRfqRequest ==
    { ZeroRfqRequest }
        \cup { [ZeroRfqRequest EXCEPT !.networkMsgId = one] : one \in Sample(8) }
        \cup { [ZeroRfqRequest EXCEPT !.pad2 = one] : one \in Sample(2) }
        \cup { [ZeroRfqRequest EXCEPT !.requestHeaderComp = one] : one \in CheckedRequestHeaderComp30 }
        \cup { [ZeroRfqRequest EXCEPT !.securityId = one] : one \in Sample(8) }
        \cup { [ZeroRfqRequest EXCEPT !.orderQty = one] : one \in Sample(8) }
        \cup { [ZeroRfqRequest EXCEPT !.quoteId = one] : one \in Sample(8) }
        \cup { [ZeroRfqRequest EXCEPT !.marketSegmentId = one] : one \in Sample(4) }
        \cup { [ZeroRfqRequest EXCEPT !.rfqPublishIndicator = one] : one \in Sample(1) }
        \cup { [ZeroRfqRequest EXCEPT !.rfqRequesterDisclosureInstruction = one] : one \in Sample(1) }
        \cup { [ZeroRfqRequest EXCEPT !.side = one] : one \in Sample(1) }
        \cup { [ZeroRfqRequest EXCEPT !.pad1 = one] : one \in Sample(1) }

(***************************************************************************)
(* Request Header Comp: 8 bytes                                            *)
(***************************************************************************)

RequestHeaderComp31 ==
    [ msgSeqNum   : Sample(4),
      senderSubId : Sample(4) ]

EncodeRequestHeaderComp31(message) ==
    message.msgSeqNum
        \o message.senderSubId

DecodeRequestHeaderComp31(bytes) ==
    LET msgSeqNum == ReadBytes(bytes, 4) IN IF ~msgSeqNum.ok THEN Fail ELSE
    LET senderSubId == ReadBytes(msgSeqNum.rest, 4) IN IF ~senderSubId.ok THEN Fail ELSE
    Ok([ msgSeqNum   |-> msgSeqNum.value,
         senderSubId |-> senderSubId.value ], senderSubId.rest)

ZeroRequestHeaderComp31 ==
    [ msgSeqNum   |-> [i \in 1 .. 4 |-> 0],
      senderSubId |-> [i \in 1 .. 4 |-> 0] ]

(* Request Header Comp at zero, then each field in turn at the values it is checked at *)
CheckedRequestHeaderComp31 ==
    { ZeroRequestHeaderComp31 }
        \cup { [ZeroRequestHeaderComp31 EXCEPT !.msgSeqNum = one] : one \in Sample(4) }
        \cup { [ZeroRequestHeaderComp31 EXCEPT !.senderSubId = one] : one \in Sample(4) }

(***************************************************************************)
(* Retransmit Me Message Request: 58 bytes                                 *)
(***************************************************************************)

RetransmitMeMessageRequest ==
    [ networkMsgId      : Sample(8),
      pad2              : Sample(2),
      requestHeaderComp : RequestHeaderComp31,
      subscriptionScope : Sample(4),
      partitionId       : Sample(2),
      refApplId         : Sample(1),
      applBegMsgId      : Sample(16),
      applEndMsgId      : Sample(16),
      pad1              : Sample(1) ]

EncodeRetransmitMeMessageRequest(message) ==
    message.networkMsgId
        \o message.pad2
        \o EncodeRequestHeaderComp31(message.requestHeaderComp)
        \o message.subscriptionScope
        \o message.partitionId
        \o message.refApplId
        \o message.applBegMsgId
        \o message.applEndMsgId
        \o message.pad1

DecodeRetransmitMeMessageRequest(bytes) ==
    LET networkMsgId == ReadBytes(bytes, 8) IN IF ~networkMsgId.ok THEN Fail ELSE
    LET pad2 == ReadBytes(networkMsgId.rest, 2) IN IF ~pad2.ok THEN Fail ELSE
    LET requestHeaderComp == DecodeRequestHeaderComp31(pad2.rest) IN IF ~requestHeaderComp.ok THEN Fail ELSE
    LET subscriptionScope == ReadBytes(requestHeaderComp.rest, 4) IN IF ~subscriptionScope.ok THEN Fail ELSE
    LET partitionId == ReadBytes(subscriptionScope.rest, 2) IN IF ~partitionId.ok THEN Fail ELSE
    LET refApplId == ReadBytes(partitionId.rest, 1) IN IF ~refApplId.ok THEN Fail ELSE
    LET applBegMsgId == ReadBytes(refApplId.rest, 16) IN IF ~applBegMsgId.ok THEN Fail ELSE
    LET applEndMsgId == ReadBytes(applBegMsgId.rest, 16) IN IF ~applEndMsgId.ok THEN Fail ELSE
    LET pad1 == ReadBytes(applEndMsgId.rest, 1) IN IF ~pad1.ok THEN Fail ELSE
    Ok([ networkMsgId      |-> networkMsgId.value,
         pad2              |-> pad2.value,
         requestHeaderComp |-> requestHeaderComp.value,
         subscriptionScope |-> subscriptionScope.value,
         partitionId       |-> partitionId.value,
         refApplId         |-> refApplId.value,
         applBegMsgId      |-> applBegMsgId.value,
         applEndMsgId      |-> applEndMsgId.value,
         pad1              |-> pad1.value ], pad1.rest)

ZeroRetransmitMeMessageRequest ==
    [ networkMsgId      |-> [i \in 1 .. 8 |-> 0],
      pad2              |-> [i \in 1 .. 2 |-> 0],
      requestHeaderComp |-> ZeroRequestHeaderComp31,
      subscriptionScope |-> [i \in 1 .. 4 |-> 0],
      partitionId       |-> [i \in 1 .. 2 |-> 0],
      refApplId         |-> [i \in 1 .. 1 |-> 0],
      applBegMsgId      |-> [i \in 1 .. 16 |-> 0],
      applEndMsgId      |-> [i \in 1 .. 16 |-> 0],
      pad1              |-> [i \in 1 .. 1 |-> 0] ]

(* Retransmit Me Message Request at zero, then each field in turn at the values it is checked at *)
CheckedRetransmitMeMessageRequest ==
    { ZeroRetransmitMeMessageRequest }
        \cup { [ZeroRetransmitMeMessageRequest EXCEPT !.networkMsgId = one] : one \in Sample(8) }
        \cup { [ZeroRetransmitMeMessageRequest EXCEPT !.pad2 = one] : one \in Sample(2) }
        \cup { [ZeroRetransmitMeMessageRequest EXCEPT !.requestHeaderComp = one] : one \in CheckedRequestHeaderComp31 }
        \cup { [ZeroRetransmitMeMessageRequest EXCEPT !.subscriptionScope = one] : one \in Sample(4) }
        \cup { [ZeroRetransmitMeMessageRequest EXCEPT !.partitionId = one] : one \in Sample(2) }
        \cup { [ZeroRetransmitMeMessageRequest EXCEPT !.refApplId = one] : one \in Sample(1) }
        \cup { [ZeroRetransmitMeMessageRequest EXCEPT !.applBegMsgId = one] : one \in Sample(16) }
        \cup { [ZeroRetransmitMeMessageRequest EXCEPT !.applEndMsgId = one] : one \in Sample(16) }
        \cup { [ZeroRetransmitMeMessageRequest EXCEPT !.pad1 = one] : one \in Sample(1) }

(***************************************************************************)
(* Request Header Comp: 8 bytes                                            *)
(***************************************************************************)

RequestHeaderComp32 ==
    [ msgSeqNum   : Sample(4),
      senderSubId : Sample(4) ]

EncodeRequestHeaderComp32(message) ==
    message.msgSeqNum
        \o message.senderSubId

DecodeRequestHeaderComp32(bytes) ==
    LET msgSeqNum == ReadBytes(bytes, 4) IN IF ~msgSeqNum.ok THEN Fail ELSE
    LET senderSubId == ReadBytes(msgSeqNum.rest, 4) IN IF ~senderSubId.ok THEN Fail ELSE
    Ok([ msgSeqNum   |-> msgSeqNum.value,
         senderSubId |-> senderSubId.value ], senderSubId.rest)

ZeroRequestHeaderComp32 ==
    [ msgSeqNum   |-> [i \in 1 .. 4 |-> 0],
      senderSubId |-> [i \in 1 .. 4 |-> 0] ]

(* Request Header Comp at zero, then each field in turn at the values it is checked at *)
CheckedRequestHeaderComp32 ==
    { ZeroRequestHeaderComp32 }
        \cup { [ZeroRequestHeaderComp32 EXCEPT !.msgSeqNum = one] : one \in Sample(4) }
        \cup { [ZeroRequestHeaderComp32 EXCEPT !.senderSubId = one] : one \in Sample(4) }

(***************************************************************************)
(* Retransmit Request: 42 bytes                                            *)
(***************************************************************************)

RetransmitRequest ==
    [ networkMsgId      : Sample(8),
      pad2              : Sample(2),
      requestHeaderComp : RequestHeaderComp32,
      applBegSeqNum     : Sample(8),
      applEndSeqNum     : Sample(8),
      partitionId       : Sample(2),
      refApplId         : Sample(1),
      pad5              : Sample(5) ]

EncodeRetransmitRequest(message) ==
    message.networkMsgId
        \o message.pad2
        \o EncodeRequestHeaderComp32(message.requestHeaderComp)
        \o message.applBegSeqNum
        \o message.applEndSeqNum
        \o message.partitionId
        \o message.refApplId
        \o message.pad5

DecodeRetransmitRequest(bytes) ==
    LET networkMsgId == ReadBytes(bytes, 8) IN IF ~networkMsgId.ok THEN Fail ELSE
    LET pad2 == ReadBytes(networkMsgId.rest, 2) IN IF ~pad2.ok THEN Fail ELSE
    LET requestHeaderComp == DecodeRequestHeaderComp32(pad2.rest) IN IF ~requestHeaderComp.ok THEN Fail ELSE
    LET applBegSeqNum == ReadBytes(requestHeaderComp.rest, 8) IN IF ~applBegSeqNum.ok THEN Fail ELSE
    LET applEndSeqNum == ReadBytes(applBegSeqNum.rest, 8) IN IF ~applEndSeqNum.ok THEN Fail ELSE
    LET partitionId == ReadBytes(applEndSeqNum.rest, 2) IN IF ~partitionId.ok THEN Fail ELSE
    LET refApplId == ReadBytes(partitionId.rest, 1) IN IF ~refApplId.ok THEN Fail ELSE
    LET pad5 == ReadBytes(refApplId.rest, 5) IN IF ~pad5.ok THEN Fail ELSE
    Ok([ networkMsgId      |-> networkMsgId.value,
         pad2              |-> pad2.value,
         requestHeaderComp |-> requestHeaderComp.value,
         applBegSeqNum     |-> applBegSeqNum.value,
         applEndSeqNum     |-> applEndSeqNum.value,
         partitionId       |-> partitionId.value,
         refApplId         |-> refApplId.value,
         pad5              |-> pad5.value ], pad5.rest)

ZeroRetransmitRequest ==
    [ networkMsgId      |-> [i \in 1 .. 8 |-> 0],
      pad2              |-> [i \in 1 .. 2 |-> 0],
      requestHeaderComp |-> ZeroRequestHeaderComp32,
      applBegSeqNum     |-> [i \in 1 .. 8 |-> 0],
      applEndSeqNum     |-> [i \in 1 .. 8 |-> 0],
      partitionId       |-> [i \in 1 .. 2 |-> 0],
      refApplId         |-> [i \in 1 .. 1 |-> 0],
      pad5              |-> [i \in 1 .. 5 |-> 0] ]

(* Retransmit Request at zero, then each field in turn at the values it is checked at *)
CheckedRetransmitRequest ==
    { ZeroRetransmitRequest }
        \cup { [ZeroRetransmitRequest EXCEPT !.networkMsgId = one] : one \in Sample(8) }
        \cup { [ZeroRetransmitRequest EXCEPT !.pad2 = one] : one \in Sample(2) }
        \cup { [ZeroRetransmitRequest EXCEPT !.requestHeaderComp = one] : one \in CheckedRequestHeaderComp32 }
        \cup { [ZeroRetransmitRequest EXCEPT !.applBegSeqNum = one] : one \in Sample(8) }
        \cup { [ZeroRetransmitRequest EXCEPT !.applEndSeqNum = one] : one \in Sample(8) }
        \cup { [ZeroRetransmitRequest EXCEPT !.partitionId = one] : one \in Sample(2) }
        \cup { [ZeroRetransmitRequest EXCEPT !.refApplId = one] : one \in Sample(1) }
        \cup { [ZeroRetransmitRequest EXCEPT !.pad5 = one] : one \in Sample(5) }

(***************************************************************************)
(* Request Header Comp: 8 bytes                                            *)
(***************************************************************************)

RequestHeaderComp33 ==
    [ msgSeqNum   : Sample(4),
      senderSubId : Sample(4) ]

EncodeRequestHeaderComp33(message) ==
    message.msgSeqNum
        \o message.senderSubId

DecodeRequestHeaderComp33(bytes) ==
    LET msgSeqNum == ReadBytes(bytes, 4) IN IF ~msgSeqNum.ok THEN Fail ELSE
    LET senderSubId == ReadBytes(msgSeqNum.rest, 4) IN IF ~senderSubId.ok THEN Fail ELSE
    Ok([ msgSeqNum   |-> msgSeqNum.value,
         senderSubId |-> senderSubId.value ], senderSubId.rest)

ZeroRequestHeaderComp33 ==
    [ msgSeqNum   |-> [i \in 1 .. 4 |-> 0],
      senderSubId |-> [i \in 1 .. 4 |-> 0] ]

(* Request Header Comp at zero, then each field in turn at the values it is checked at *)
CheckedRequestHeaderComp33 ==
    { ZeroRequestHeaderComp33 }
        \cup { [ZeroRequestHeaderComp33 EXCEPT !.msgSeqNum = one] : one \in Sample(4) }
        \cup { [ZeroRequestHeaderComp33 EXCEPT !.senderSubId = one] : one \in Sample(4) }

(***************************************************************************)
(* Reverse Tes Trade Request: 34 bytes                                     *)
(***************************************************************************)

ReverseTesTradeRequest ==
    [ networkMsgId      : Sample(8),
      pad2              : Sample(2),
      requestHeaderComp : RequestHeaderComp33,
      marketSegmentId   : Sample(4),
      packageId         : Sample(4),
      tesExecId         : Sample(4),
      pad4              : Sample(4) ]

EncodeReverseTesTradeRequest(message) ==
    message.networkMsgId
        \o message.pad2
        \o EncodeRequestHeaderComp33(message.requestHeaderComp)
        \o message.marketSegmentId
        \o message.packageId
        \o message.tesExecId
        \o message.pad4

DecodeReverseTesTradeRequest(bytes) ==
    LET networkMsgId == ReadBytes(bytes, 8) IN IF ~networkMsgId.ok THEN Fail ELSE
    LET pad2 == ReadBytes(networkMsgId.rest, 2) IN IF ~pad2.ok THEN Fail ELSE
    LET requestHeaderComp == DecodeRequestHeaderComp33(pad2.rest) IN IF ~requestHeaderComp.ok THEN Fail ELSE
    LET marketSegmentId == ReadBytes(requestHeaderComp.rest, 4) IN IF ~marketSegmentId.ok THEN Fail ELSE
    LET packageId == ReadBytes(marketSegmentId.rest, 4) IN IF ~packageId.ok THEN Fail ELSE
    LET tesExecId == ReadBytes(packageId.rest, 4) IN IF ~tesExecId.ok THEN Fail ELSE
    LET pad4 == ReadBytes(tesExecId.rest, 4) IN IF ~pad4.ok THEN Fail ELSE
    Ok([ networkMsgId      |-> networkMsgId.value,
         pad2              |-> pad2.value,
         requestHeaderComp |-> requestHeaderComp.value,
         marketSegmentId   |-> marketSegmentId.value,
         packageId         |-> packageId.value,
         tesExecId         |-> tesExecId.value,
         pad4              |-> pad4.value ], pad4.rest)

ZeroReverseTesTradeRequest ==
    [ networkMsgId      |-> [i \in 1 .. 8 |-> 0],
      pad2              |-> [i \in 1 .. 2 |-> 0],
      requestHeaderComp |-> ZeroRequestHeaderComp33,
      marketSegmentId   |-> [i \in 1 .. 4 |-> 0],
      packageId         |-> [i \in 1 .. 4 |-> 0],
      tesExecId         |-> [i \in 1 .. 4 |-> 0],
      pad4              |-> [i \in 1 .. 4 |-> 0] ]

(* Reverse Tes Trade Request at zero, then each field in turn at the values it is checked at *)
CheckedReverseTesTradeRequest ==
    { ZeroReverseTesTradeRequest }
        \cup { [ZeroReverseTesTradeRequest EXCEPT !.networkMsgId = one] : one \in Sample(8) }
        \cup { [ZeroReverseTesTradeRequest EXCEPT !.pad2 = one] : one \in Sample(2) }
        \cup { [ZeroReverseTesTradeRequest EXCEPT !.requestHeaderComp = one] : one \in CheckedRequestHeaderComp33 }
        \cup { [ZeroReverseTesTradeRequest EXCEPT !.marketSegmentId = one] : one \in Sample(4) }
        \cup { [ZeroReverseTesTradeRequest EXCEPT !.packageId = one] : one \in Sample(4) }
        \cup { [ZeroReverseTesTradeRequest EXCEPT !.tesExecId = one] : one \in Sample(4) }
        \cup { [ZeroReverseTesTradeRequest EXCEPT !.pad4 = one] : one \in Sample(4) }

(***************************************************************************)
(* Request Header Comp: 8 bytes                                            *)
(***************************************************************************)

RequestHeaderComp34 ==
    [ msgSeqNum   : Sample(4),
      senderSubId : Sample(4) ]

EncodeRequestHeaderComp34(message) ==
    message.msgSeqNum
        \o message.senderSubId

DecodeRequestHeaderComp34(bytes) ==
    LET msgSeqNum == ReadBytes(bytes, 4) IN IF ~msgSeqNum.ok THEN Fail ELSE
    LET senderSubId == ReadBytes(msgSeqNum.rest, 4) IN IF ~senderSubId.ok THEN Fail ELSE
    Ok([ msgSeqNum   |-> msgSeqNum.value,
         senderSubId |-> senderSubId.value ], senderSubId.rest)

ZeroRequestHeaderComp34 ==
    [ msgSeqNum   |-> [i \in 1 .. 4 |-> 0],
      senderSubId |-> [i \in 1 .. 4 |-> 0] ]

(* Request Header Comp at zero, then each field in turn at the values it is checked at *)
CheckedRequestHeaderComp34 ==
    { ZeroRequestHeaderComp34 }
        \cup { [ZeroRequestHeaderComp34 EXCEPT !.msgSeqNum = one] : one \in Sample(4) }
        \cup { [ZeroRequestHeaderComp34 EXCEPT !.senderSubId = one] : one \in Sample(4) }

(***************************************************************************)
(* Single Quote Request: 154 bytes                                         *)
(***************************************************************************)

SingleQuoteRequest ==
    [ networkMsgId                            : Sample(8),
      pad2                                    : Sample(2),
      requestHeaderComp                       : RequestHeaderComp34,
      quoteId                                 : Sample(8),
      securityId                              : Sample(8),
      partyIdInvestmentDecisionMaker          : Sample(8),
      executingTrader                         : Sample(8),
      bidPx                                   : Sample(8),
      bidSize                                 : Sample(8),
      offerPx                                 : Sample(8),
      offerSize                               : Sample(8),
      settlCurrFxRate                         : Sample(8),
      marketSegmentId                         : Sample(4),
      matchInstCrossId                        : Sample(4),
      crossMatchInstruction                   : Sample(1),
      priceValidityCheckType                  : Sample(1),
      valueCheckTypeValue                     : Sample(1),
      valueCheckTypeQuantity                  : Sample(1),
      quoteSizeType                           : Sample(1),
      quoteType                               : Sample(1),
      tradingCapacity                         : Sample(1),
      orderAttributeLiquidityProvision        : Sample(1),
      executingTraderQualifier                : Sample(1),
      partyIdInvestmentDecisionMakerQualifier : Sample(1),
      freeText1                               : Sample(12),
      freeText2                               : Sample(12),
      freeText4                               : Sample(16),
      pad6                                    : Sample(6) ]

EncodeSingleQuoteRequest(message) ==
    message.networkMsgId
        \o message.pad2
        \o EncodeRequestHeaderComp34(message.requestHeaderComp)
        \o message.quoteId
        \o message.securityId
        \o message.partyIdInvestmentDecisionMaker
        \o message.executingTrader
        \o message.bidPx
        \o message.bidSize
        \o message.offerPx
        \o message.offerSize
        \o message.settlCurrFxRate
        \o message.marketSegmentId
        \o message.matchInstCrossId
        \o message.crossMatchInstruction
        \o message.priceValidityCheckType
        \o message.valueCheckTypeValue
        \o message.valueCheckTypeQuantity
        \o message.quoteSizeType
        \o message.quoteType
        \o message.tradingCapacity
        \o message.orderAttributeLiquidityProvision
        \o message.executingTraderQualifier
        \o message.partyIdInvestmentDecisionMakerQualifier
        \o message.freeText1
        \o message.freeText2
        \o message.freeText4
        \o message.pad6

DecodeSingleQuoteRequest(bytes) ==
    LET networkMsgId == ReadBytes(bytes, 8) IN IF ~networkMsgId.ok THEN Fail ELSE
    LET pad2 == ReadBytes(networkMsgId.rest, 2) IN IF ~pad2.ok THEN Fail ELSE
    LET requestHeaderComp == DecodeRequestHeaderComp34(pad2.rest) IN IF ~requestHeaderComp.ok THEN Fail ELSE
    LET quoteId == ReadBytes(requestHeaderComp.rest, 8) IN IF ~quoteId.ok THEN Fail ELSE
    LET securityId == ReadBytes(quoteId.rest, 8) IN IF ~securityId.ok THEN Fail ELSE
    LET partyIdInvestmentDecisionMaker == ReadBytes(securityId.rest, 8) IN IF ~partyIdInvestmentDecisionMaker.ok THEN Fail ELSE
    LET executingTrader == ReadBytes(partyIdInvestmentDecisionMaker.rest, 8) IN IF ~executingTrader.ok THEN Fail ELSE
    LET bidPx == ReadBytes(executingTrader.rest, 8) IN IF ~bidPx.ok THEN Fail ELSE
    LET bidSize == ReadBytes(bidPx.rest, 8) IN IF ~bidSize.ok THEN Fail ELSE
    LET offerPx == ReadBytes(bidSize.rest, 8) IN IF ~offerPx.ok THEN Fail ELSE
    LET offerSize == ReadBytes(offerPx.rest, 8) IN IF ~offerSize.ok THEN Fail ELSE
    LET settlCurrFxRate == ReadBytes(offerSize.rest, 8) IN IF ~settlCurrFxRate.ok THEN Fail ELSE
    LET marketSegmentId == ReadBytes(settlCurrFxRate.rest, 4) IN IF ~marketSegmentId.ok THEN Fail ELSE
    LET matchInstCrossId == ReadBytes(marketSegmentId.rest, 4) IN IF ~matchInstCrossId.ok THEN Fail ELSE
    LET crossMatchInstruction == ReadBytes(matchInstCrossId.rest, 1) IN IF ~crossMatchInstruction.ok THEN Fail ELSE
    LET priceValidityCheckType == ReadBytes(crossMatchInstruction.rest, 1) IN IF ~priceValidityCheckType.ok THEN Fail ELSE
    LET valueCheckTypeValue == ReadBytes(priceValidityCheckType.rest, 1) IN IF ~valueCheckTypeValue.ok THEN Fail ELSE
    LET valueCheckTypeQuantity == ReadBytes(valueCheckTypeValue.rest, 1) IN IF ~valueCheckTypeQuantity.ok THEN Fail ELSE
    LET quoteSizeType == ReadBytes(valueCheckTypeQuantity.rest, 1) IN IF ~quoteSizeType.ok THEN Fail ELSE
    LET quoteType == ReadBytes(quoteSizeType.rest, 1) IN IF ~quoteType.ok THEN Fail ELSE
    LET tradingCapacity == ReadBytes(quoteType.rest, 1) IN IF ~tradingCapacity.ok THEN Fail ELSE
    LET orderAttributeLiquidityProvision == ReadBytes(tradingCapacity.rest, 1) IN IF ~orderAttributeLiquidityProvision.ok THEN Fail ELSE
    LET executingTraderQualifier == ReadBytes(orderAttributeLiquidityProvision.rest, 1) IN IF ~executingTraderQualifier.ok THEN Fail ELSE
    LET partyIdInvestmentDecisionMakerQualifier == ReadBytes(executingTraderQualifier.rest, 1) IN IF ~partyIdInvestmentDecisionMakerQualifier.ok THEN Fail ELSE
    LET freeText1 == ReadBytes(partyIdInvestmentDecisionMakerQualifier.rest, 12) IN IF ~freeText1.ok THEN Fail ELSE
    LET freeText2 == ReadBytes(freeText1.rest, 12) IN IF ~freeText2.ok THEN Fail ELSE
    LET freeText4 == ReadBytes(freeText2.rest, 16) IN IF ~freeText4.ok THEN Fail ELSE
    LET pad6 == ReadBytes(freeText4.rest, 6) IN IF ~pad6.ok THEN Fail ELSE
    Ok([ networkMsgId                            |-> networkMsgId.value,
         pad2                                    |-> pad2.value,
         requestHeaderComp                       |-> requestHeaderComp.value,
         quoteId                                 |-> quoteId.value,
         securityId                              |-> securityId.value,
         partyIdInvestmentDecisionMaker          |-> partyIdInvestmentDecisionMaker.value,
         executingTrader                         |-> executingTrader.value,
         bidPx                                   |-> bidPx.value,
         bidSize                                 |-> bidSize.value,
         offerPx                                 |-> offerPx.value,
         offerSize                               |-> offerSize.value,
         settlCurrFxRate                         |-> settlCurrFxRate.value,
         marketSegmentId                         |-> marketSegmentId.value,
         matchInstCrossId                        |-> matchInstCrossId.value,
         crossMatchInstruction                   |-> crossMatchInstruction.value,
         priceValidityCheckType                  |-> priceValidityCheckType.value,
         valueCheckTypeValue                     |-> valueCheckTypeValue.value,
         valueCheckTypeQuantity                  |-> valueCheckTypeQuantity.value,
         quoteSizeType                           |-> quoteSizeType.value,
         quoteType                               |-> quoteType.value,
         tradingCapacity                         |-> tradingCapacity.value,
         orderAttributeLiquidityProvision        |-> orderAttributeLiquidityProvision.value,
         executingTraderQualifier                |-> executingTraderQualifier.value,
         partyIdInvestmentDecisionMakerQualifier |-> partyIdInvestmentDecisionMakerQualifier.value,
         freeText1                               |-> freeText1.value,
         freeText2                               |-> freeText2.value,
         freeText4                               |-> freeText4.value,
         pad6                                    |-> pad6.value ], pad6.rest)

ZeroSingleQuoteRequest ==
    [ networkMsgId                            |-> [i \in 1 .. 8 |-> 0],
      pad2                                    |-> [i \in 1 .. 2 |-> 0],
      requestHeaderComp                       |-> ZeroRequestHeaderComp34,
      quoteId                                 |-> [i \in 1 .. 8 |-> 0],
      securityId                              |-> [i \in 1 .. 8 |-> 0],
      partyIdInvestmentDecisionMaker          |-> [i \in 1 .. 8 |-> 0],
      executingTrader                         |-> [i \in 1 .. 8 |-> 0],
      bidPx                                   |-> [i \in 1 .. 8 |-> 0],
      bidSize                                 |-> [i \in 1 .. 8 |-> 0],
      offerPx                                 |-> [i \in 1 .. 8 |-> 0],
      offerSize                               |-> [i \in 1 .. 8 |-> 0],
      settlCurrFxRate                         |-> [i \in 1 .. 8 |-> 0],
      marketSegmentId                         |-> [i \in 1 .. 4 |-> 0],
      matchInstCrossId                        |-> [i \in 1 .. 4 |-> 0],
      crossMatchInstruction                   |-> [i \in 1 .. 1 |-> 0],
      priceValidityCheckType                  |-> [i \in 1 .. 1 |-> 0],
      valueCheckTypeValue                     |-> [i \in 1 .. 1 |-> 0],
      valueCheckTypeQuantity                  |-> [i \in 1 .. 1 |-> 0],
      quoteSizeType                           |-> [i \in 1 .. 1 |-> 0],
      quoteType                               |-> [i \in 1 .. 1 |-> 0],
      tradingCapacity                         |-> [i \in 1 .. 1 |-> 0],
      orderAttributeLiquidityProvision        |-> [i \in 1 .. 1 |-> 0],
      executingTraderQualifier                |-> [i \in 1 .. 1 |-> 0],
      partyIdInvestmentDecisionMakerQualifier |-> [i \in 1 .. 1 |-> 0],
      freeText1                               |-> [i \in 1 .. 12 |-> 0],
      freeText2                               |-> [i \in 1 .. 12 |-> 0],
      freeText4                               |-> [i \in 1 .. 16 |-> 0],
      pad6                                    |-> [i \in 1 .. 6 |-> 0] ]

(* Single Quote Request at zero, then each field in turn at the values it is checked at *)
CheckedSingleQuoteRequest ==
    { ZeroSingleQuoteRequest }
        \cup { [ZeroSingleQuoteRequest EXCEPT !.networkMsgId = one] : one \in Sample(8) }
        \cup { [ZeroSingleQuoteRequest EXCEPT !.pad2 = one] : one \in Sample(2) }
        \cup { [ZeroSingleQuoteRequest EXCEPT !.requestHeaderComp = one] : one \in CheckedRequestHeaderComp34 }
        \cup { [ZeroSingleQuoteRequest EXCEPT !.quoteId = one] : one \in Sample(8) }
        \cup { [ZeroSingleQuoteRequest EXCEPT !.securityId = one] : one \in Sample(8) }
        \cup { [ZeroSingleQuoteRequest EXCEPT !.partyIdInvestmentDecisionMaker = one] : one \in Sample(8) }
        \cup { [ZeroSingleQuoteRequest EXCEPT !.executingTrader = one] : one \in Sample(8) }
        \cup { [ZeroSingleQuoteRequest EXCEPT !.bidPx = one] : one \in Sample(8) }
        \cup { [ZeroSingleQuoteRequest EXCEPT !.bidSize = one] : one \in Sample(8) }
        \cup { [ZeroSingleQuoteRequest EXCEPT !.offerPx = one] : one \in Sample(8) }
        \cup { [ZeroSingleQuoteRequest EXCEPT !.offerSize = one] : one \in Sample(8) }
        \cup { [ZeroSingleQuoteRequest EXCEPT !.settlCurrFxRate = one] : one \in Sample(8) }
        \cup { [ZeroSingleQuoteRequest EXCEPT !.marketSegmentId = one] : one \in Sample(4) }
        \cup { [ZeroSingleQuoteRequest EXCEPT !.matchInstCrossId = one] : one \in Sample(4) }
        \cup { [ZeroSingleQuoteRequest EXCEPT !.crossMatchInstruction = one] : one \in Sample(1) }
        \cup { [ZeroSingleQuoteRequest EXCEPT !.priceValidityCheckType = one] : one \in Sample(1) }
        \cup { [ZeroSingleQuoteRequest EXCEPT !.valueCheckTypeValue = one] : one \in Sample(1) }
        \cup { [ZeroSingleQuoteRequest EXCEPT !.valueCheckTypeQuantity = one] : one \in Sample(1) }
        \cup { [ZeroSingleQuoteRequest EXCEPT !.quoteSizeType = one] : one \in Sample(1) }
        \cup { [ZeroSingleQuoteRequest EXCEPT !.quoteType = one] : one \in Sample(1) }
        \cup { [ZeroSingleQuoteRequest EXCEPT !.tradingCapacity = one] : one \in Sample(1) }
        \cup { [ZeroSingleQuoteRequest EXCEPT !.orderAttributeLiquidityProvision = one] : one \in Sample(1) }
        \cup { [ZeroSingleQuoteRequest EXCEPT !.executingTraderQualifier = one] : one \in Sample(1) }
        \cup { [ZeroSingleQuoteRequest EXCEPT !.partyIdInvestmentDecisionMakerQualifier = one] : one \in Sample(1) }
        \cup { [ZeroSingleQuoteRequest EXCEPT !.freeText1 = one] : one \in Sample(12) }
        \cup { [ZeroSingleQuoteRequest EXCEPT !.freeText2 = one] : one \in Sample(12) }
        \cup { [ZeroSingleQuoteRequest EXCEPT !.freeText4 = one] : one \in Sample(16) }
        \cup { [ZeroSingleQuoteRequest EXCEPT !.pad6 = one] : one \in Sample(6) }

(***************************************************************************)
(* Request Header Comp: 8 bytes                                            *)
(***************************************************************************)

RequestHeaderComp35 ==
    [ msgSeqNum   : Sample(4),
      senderSubId : Sample(4) ]

EncodeRequestHeaderComp35(message) ==
    message.msgSeqNum
        \o message.senderSubId

DecodeRequestHeaderComp35(bytes) ==
    LET msgSeqNum == ReadBytes(bytes, 4) IN IF ~msgSeqNum.ok THEN Fail ELSE
    LET senderSubId == ReadBytes(msgSeqNum.rest, 4) IN IF ~senderSubId.ok THEN Fail ELSE
    Ok([ msgSeqNum   |-> msgSeqNum.value,
         senderSubId |-> senderSubId.value ], senderSubId.rest)

ZeroRequestHeaderComp35 ==
    [ msgSeqNum   |-> [i \in 1 .. 4 |-> 0],
      senderSubId |-> [i \in 1 .. 4 |-> 0] ]

(* Request Header Comp at zero, then each field in turn at the values it is checked at *)
CheckedRequestHeaderComp35 ==
    { ZeroRequestHeaderComp35 }
        \cup { [ZeroRequestHeaderComp35 EXCEPT !.msgSeqNum = one] : one \in Sample(4) }
        \cup { [ZeroRequestHeaderComp35 EXCEPT !.senderSubId = one] : one \in Sample(4) }

(***************************************************************************)
(* Specialist Rfq Reject Request: 50 bytes                                 *)
(***************************************************************************)

SpecialistRfqRejectRequest ==
    [ networkMsgId             : Sample(8),
      pad2                     : Sample(2),
      requestHeaderComp        : RequestHeaderComp35,
      securityId               : Sample(8),
      quoteId                  : Sample(8),
      marketSegmentId          : Sample(4),
      quoteRequestRejectReason : Sample(1),
      partyExecutingFirm       : Sample(5),
      pad6                     : Sample(6) ]

EncodeSpecialistRfqRejectRequest(message) ==
    message.networkMsgId
        \o message.pad2
        \o EncodeRequestHeaderComp35(message.requestHeaderComp)
        \o message.securityId
        \o message.quoteId
        \o message.marketSegmentId
        \o message.quoteRequestRejectReason
        \o message.partyExecutingFirm
        \o message.pad6

DecodeSpecialistRfqRejectRequest(bytes) ==
    LET networkMsgId == ReadBytes(bytes, 8) IN IF ~networkMsgId.ok THEN Fail ELSE
    LET pad2 == ReadBytes(networkMsgId.rest, 2) IN IF ~pad2.ok THEN Fail ELSE
    LET requestHeaderComp == DecodeRequestHeaderComp35(pad2.rest) IN IF ~requestHeaderComp.ok THEN Fail ELSE
    LET securityId == ReadBytes(requestHeaderComp.rest, 8) IN IF ~securityId.ok THEN Fail ELSE
    LET quoteId == ReadBytes(securityId.rest, 8) IN IF ~quoteId.ok THEN Fail ELSE
    LET marketSegmentId == ReadBytes(quoteId.rest, 4) IN IF ~marketSegmentId.ok THEN Fail ELSE
    LET quoteRequestRejectReason == ReadBytes(marketSegmentId.rest, 1) IN IF ~quoteRequestRejectReason.ok THEN Fail ELSE
    LET partyExecutingFirm == ReadBytes(quoteRequestRejectReason.rest, 5) IN IF ~partyExecutingFirm.ok THEN Fail ELSE
    LET pad6 == ReadBytes(partyExecutingFirm.rest, 6) IN IF ~pad6.ok THEN Fail ELSE
    Ok([ networkMsgId             |-> networkMsgId.value,
         pad2                     |-> pad2.value,
         requestHeaderComp        |-> requestHeaderComp.value,
         securityId               |-> securityId.value,
         quoteId                  |-> quoteId.value,
         marketSegmentId          |-> marketSegmentId.value,
         quoteRequestRejectReason |-> quoteRequestRejectReason.value,
         partyExecutingFirm       |-> partyExecutingFirm.value,
         pad6                     |-> pad6.value ], pad6.rest)

ZeroSpecialistRfqRejectRequest ==
    [ networkMsgId             |-> [i \in 1 .. 8 |-> 0],
      pad2                     |-> [i \in 1 .. 2 |-> 0],
      requestHeaderComp        |-> ZeroRequestHeaderComp35,
      securityId               |-> [i \in 1 .. 8 |-> 0],
      quoteId                  |-> [i \in 1 .. 8 |-> 0],
      marketSegmentId          |-> [i \in 1 .. 4 |-> 0],
      quoteRequestRejectReason |-> [i \in 1 .. 1 |-> 0],
      partyExecutingFirm       |-> [i \in 1 .. 5 |-> 0],
      pad6                     |-> [i \in 1 .. 6 |-> 0] ]

(* Specialist Rfq Reject Request at zero, then each field in turn at the values it is checked at *)
CheckedSpecialistRfqRejectRequest ==
    { ZeroSpecialistRfqRejectRequest }
        \cup { [ZeroSpecialistRfqRejectRequest EXCEPT !.networkMsgId = one] : one \in Sample(8) }
        \cup { [ZeroSpecialistRfqRejectRequest EXCEPT !.pad2 = one] : one \in Sample(2) }
        \cup { [ZeroSpecialistRfqRejectRequest EXCEPT !.requestHeaderComp = one] : one \in CheckedRequestHeaderComp35 }
        \cup { [ZeroSpecialistRfqRejectRequest EXCEPT !.securityId = one] : one \in Sample(8) }
        \cup { [ZeroSpecialistRfqRejectRequest EXCEPT !.quoteId = one] : one \in Sample(8) }
        \cup { [ZeroSpecialistRfqRejectRequest EXCEPT !.marketSegmentId = one] : one \in Sample(4) }
        \cup { [ZeroSpecialistRfqRejectRequest EXCEPT !.quoteRequestRejectReason = one] : one \in Sample(1) }
        \cup { [ZeroSpecialistRfqRejectRequest EXCEPT !.partyExecutingFirm = one] : one \in Sample(5) }
        \cup { [ZeroSpecialistRfqRejectRequest EXCEPT !.pad6 = one] : one \in Sample(6) }

(***************************************************************************)
(* Request Header Comp: 8 bytes                                            *)
(***************************************************************************)

RequestHeaderComp36 ==
    [ msgSeqNum   : Sample(4),
      senderSubId : Sample(4) ]

EncodeRequestHeaderComp36(message) ==
    message.msgSeqNum
        \o message.senderSubId

DecodeRequestHeaderComp36(bytes) ==
    LET msgSeqNum == ReadBytes(bytes, 4) IN IF ~msgSeqNum.ok THEN Fail ELSE
    LET senderSubId == ReadBytes(msgSeqNum.rest, 4) IN IF ~senderSubId.ok THEN Fail ELSE
    Ok([ msgSeqNum   |-> msgSeqNum.value,
         senderSubId |-> senderSubId.value ], senderSubId.rest)

ZeroRequestHeaderComp36 ==
    [ msgSeqNum   |-> [i \in 1 .. 4 |-> 0],
      senderSubId |-> [i \in 1 .. 4 |-> 0] ]

(* Request Header Comp at zero, then each field in turn at the values it is checked at *)
CheckedRequestHeaderComp36 ==
    { ZeroRequestHeaderComp36 }
        \cup { [ZeroRequestHeaderComp36 EXCEPT !.msgSeqNum = one] : one \in Sample(4) }
        \cup { [ZeroRequestHeaderComp36 EXCEPT !.senderSubId = one] : one \in Sample(4) }

(***************************************************************************)
(* Specialist Rfq Reply Request: 82 bytes                                  *)
(***************************************************************************)

SpecialistRfqReplyRequest ==
    [ networkMsgId       : Sample(8),
      pad2               : Sample(2),
      requestHeaderComp  : RequestHeaderComp36,
      securityId         : Sample(8),
      quoteId            : Sample(8),
      bidPx              : Sample(8),
      bidSize            : Sample(8),
      offerPx            : Sample(8),
      offerSize          : Sample(8),
      marketSegmentId    : Sample(4),
      partyExecutingFirm : Sample(5),
      pad7               : Sample(7) ]

EncodeSpecialistRfqReplyRequest(message) ==
    message.networkMsgId
        \o message.pad2
        \o EncodeRequestHeaderComp36(message.requestHeaderComp)
        \o message.securityId
        \o message.quoteId
        \o message.bidPx
        \o message.bidSize
        \o message.offerPx
        \o message.offerSize
        \o message.marketSegmentId
        \o message.partyExecutingFirm
        \o message.pad7

DecodeSpecialistRfqReplyRequest(bytes) ==
    LET networkMsgId == ReadBytes(bytes, 8) IN IF ~networkMsgId.ok THEN Fail ELSE
    LET pad2 == ReadBytes(networkMsgId.rest, 2) IN IF ~pad2.ok THEN Fail ELSE
    LET requestHeaderComp == DecodeRequestHeaderComp36(pad2.rest) IN IF ~requestHeaderComp.ok THEN Fail ELSE
    LET securityId == ReadBytes(requestHeaderComp.rest, 8) IN IF ~securityId.ok THEN Fail ELSE
    LET quoteId == ReadBytes(securityId.rest, 8) IN IF ~quoteId.ok THEN Fail ELSE
    LET bidPx == ReadBytes(quoteId.rest, 8) IN IF ~bidPx.ok THEN Fail ELSE
    LET bidSize == ReadBytes(bidPx.rest, 8) IN IF ~bidSize.ok THEN Fail ELSE
    LET offerPx == ReadBytes(bidSize.rest, 8) IN IF ~offerPx.ok THEN Fail ELSE
    LET offerSize == ReadBytes(offerPx.rest, 8) IN IF ~offerSize.ok THEN Fail ELSE
    LET marketSegmentId == ReadBytes(offerSize.rest, 4) IN IF ~marketSegmentId.ok THEN Fail ELSE
    LET partyExecutingFirm == ReadBytes(marketSegmentId.rest, 5) IN IF ~partyExecutingFirm.ok THEN Fail ELSE
    LET pad7 == ReadBytes(partyExecutingFirm.rest, 7) IN IF ~pad7.ok THEN Fail ELSE
    Ok([ networkMsgId       |-> networkMsgId.value,
         pad2               |-> pad2.value,
         requestHeaderComp  |-> requestHeaderComp.value,
         securityId         |-> securityId.value,
         quoteId            |-> quoteId.value,
         bidPx              |-> bidPx.value,
         bidSize            |-> bidSize.value,
         offerPx            |-> offerPx.value,
         offerSize          |-> offerSize.value,
         marketSegmentId    |-> marketSegmentId.value,
         partyExecutingFirm |-> partyExecutingFirm.value,
         pad7               |-> pad7.value ], pad7.rest)

ZeroSpecialistRfqReplyRequest ==
    [ networkMsgId       |-> [i \in 1 .. 8 |-> 0],
      pad2               |-> [i \in 1 .. 2 |-> 0],
      requestHeaderComp  |-> ZeroRequestHeaderComp36,
      securityId         |-> [i \in 1 .. 8 |-> 0],
      quoteId            |-> [i \in 1 .. 8 |-> 0],
      bidPx              |-> [i \in 1 .. 8 |-> 0],
      bidSize            |-> [i \in 1 .. 8 |-> 0],
      offerPx            |-> [i \in 1 .. 8 |-> 0],
      offerSize          |-> [i \in 1 .. 8 |-> 0],
      marketSegmentId    |-> [i \in 1 .. 4 |-> 0],
      partyExecutingFirm |-> [i \in 1 .. 5 |-> 0],
      pad7               |-> [i \in 1 .. 7 |-> 0] ]

(* Specialist Rfq Reply Request at zero, then each field in turn at the values it is checked at *)
CheckedSpecialistRfqReplyRequest ==
    { ZeroSpecialistRfqReplyRequest }
        \cup { [ZeroSpecialistRfqReplyRequest EXCEPT !.networkMsgId = one] : one \in Sample(8) }
        \cup { [ZeroSpecialistRfqReplyRequest EXCEPT !.pad2 = one] : one \in Sample(2) }
        \cup { [ZeroSpecialistRfqReplyRequest EXCEPT !.requestHeaderComp = one] : one \in CheckedRequestHeaderComp36 }
        \cup { [ZeroSpecialistRfqReplyRequest EXCEPT !.securityId = one] : one \in Sample(8) }
        \cup { [ZeroSpecialistRfqReplyRequest EXCEPT !.quoteId = one] : one \in Sample(8) }
        \cup { [ZeroSpecialistRfqReplyRequest EXCEPT !.bidPx = one] : one \in Sample(8) }
        \cup { [ZeroSpecialistRfqReplyRequest EXCEPT !.bidSize = one] : one \in Sample(8) }
        \cup { [ZeroSpecialistRfqReplyRequest EXCEPT !.offerPx = one] : one \in Sample(8) }
        \cup { [ZeroSpecialistRfqReplyRequest EXCEPT !.offerSize = one] : one \in Sample(8) }
        \cup { [ZeroSpecialistRfqReplyRequest EXCEPT !.marketSegmentId = one] : one \in Sample(4) }
        \cup { [ZeroSpecialistRfqReplyRequest EXCEPT !.partyExecutingFirm = one] : one \in Sample(5) }
        \cup { [ZeroSpecialistRfqReplyRequest EXCEPT !.pad7 = one] : one \in Sample(7) }

(***************************************************************************)
(* Request Header Comp: 8 bytes                                            *)
(***************************************************************************)

RequestHeaderComp37 ==
    [ msgSeqNum   : Sample(4),
      senderSubId : Sample(4) ]

EncodeRequestHeaderComp37(message) ==
    message.msgSeqNum
        \o message.senderSubId

DecodeRequestHeaderComp37(bytes) ==
    LET msgSeqNum == ReadBytes(bytes, 4) IN IF ~msgSeqNum.ok THEN Fail ELSE
    LET senderSubId == ReadBytes(msgSeqNum.rest, 4) IN IF ~senderSubId.ok THEN Fail ELSE
    Ok([ msgSeqNum   |-> msgSeqNum.value,
         senderSubId |-> senderSubId.value ], senderSubId.rest)

ZeroRequestHeaderComp37 ==
    [ msgSeqNum   |-> [i \in 1 .. 4 |-> 0],
      senderSubId |-> [i \in 1 .. 4 |-> 0] ]

(* Request Header Comp at zero, then each field in turn at the values it is checked at *)
CheckedRequestHeaderComp37 ==
    { ZeroRequestHeaderComp37 }
        \cup { [ZeroRequestHeaderComp37 EXCEPT !.msgSeqNum = one] : one \in Sample(4) }
        \cup { [ZeroRequestHeaderComp37 EXCEPT !.senderSubId = one] : one \in Sample(4) }

(***************************************************************************)
(* Specialist Security State Change Request: 34 bytes                      *)
(***************************************************************************)

SpecialistSecurityStateChangeRequest ==
    [ networkMsgId      : Sample(8),
      pad2              : Sample(2),
      requestHeaderComp : RequestHeaderComp37,
      securityId        : Sample(8),
      marketSegmentId   : Sample(4),
      eventType         : Sample(1),
      pad3              : Sample(3) ]

EncodeSpecialistSecurityStateChangeRequest(message) ==
    message.networkMsgId
        \o message.pad2
        \o EncodeRequestHeaderComp37(message.requestHeaderComp)
        \o message.securityId
        \o message.marketSegmentId
        \o message.eventType
        \o message.pad3

DecodeSpecialistSecurityStateChangeRequest(bytes) ==
    LET networkMsgId == ReadBytes(bytes, 8) IN IF ~networkMsgId.ok THEN Fail ELSE
    LET pad2 == ReadBytes(networkMsgId.rest, 2) IN IF ~pad2.ok THEN Fail ELSE
    LET requestHeaderComp == DecodeRequestHeaderComp37(pad2.rest) IN IF ~requestHeaderComp.ok THEN Fail ELSE
    LET securityId == ReadBytes(requestHeaderComp.rest, 8) IN IF ~securityId.ok THEN Fail ELSE
    LET marketSegmentId == ReadBytes(securityId.rest, 4) IN IF ~marketSegmentId.ok THEN Fail ELSE
    LET eventType == ReadBytes(marketSegmentId.rest, 1) IN IF ~eventType.ok THEN Fail ELSE
    LET pad3 == ReadBytes(eventType.rest, 3) IN IF ~pad3.ok THEN Fail ELSE
    Ok([ networkMsgId      |-> networkMsgId.value,
         pad2              |-> pad2.value,
         requestHeaderComp |-> requestHeaderComp.value,
         securityId        |-> securityId.value,
         marketSegmentId   |-> marketSegmentId.value,
         eventType         |-> eventType.value,
         pad3              |-> pad3.value ], pad3.rest)

ZeroSpecialistSecurityStateChangeRequest ==
    [ networkMsgId      |-> [i \in 1 .. 8 |-> 0],
      pad2              |-> [i \in 1 .. 2 |-> 0],
      requestHeaderComp |-> ZeroRequestHeaderComp37,
      securityId        |-> [i \in 1 .. 8 |-> 0],
      marketSegmentId   |-> [i \in 1 .. 4 |-> 0],
      eventType         |-> [i \in 1 .. 1 |-> 0],
      pad3              |-> [i \in 1 .. 3 |-> 0] ]

(* Specialist Security State Change Request at zero, then each field in turn at the values it is checked at *)
CheckedSpecialistSecurityStateChangeRequest ==
    { ZeroSpecialistSecurityStateChangeRequest }
        \cup { [ZeroSpecialistSecurityStateChangeRequest EXCEPT !.networkMsgId = one] : one \in Sample(8) }
        \cup { [ZeroSpecialistSecurityStateChangeRequest EXCEPT !.pad2 = one] : one \in Sample(2) }
        \cup { [ZeroSpecialistSecurityStateChangeRequest EXCEPT !.requestHeaderComp = one] : one \in CheckedRequestHeaderComp37 }
        \cup { [ZeroSpecialistSecurityStateChangeRequest EXCEPT !.securityId = one] : one \in Sample(8) }
        \cup { [ZeroSpecialistSecurityStateChangeRequest EXCEPT !.marketSegmentId = one] : one \in Sample(4) }
        \cup { [ZeroSpecialistSecurityStateChangeRequest EXCEPT !.eventType = one] : one \in Sample(1) }
        \cup { [ZeroSpecialistSecurityStateChangeRequest EXCEPT !.pad3 = one] : one \in Sample(3) }

(***************************************************************************)
(* Request Header Comp: 8 bytes                                            *)
(***************************************************************************)

RequestHeaderComp38 ==
    [ msgSeqNum   : Sample(4),
      senderSubId : Sample(4) ]

EncodeRequestHeaderComp38(message) ==
    message.msgSeqNum
        \o message.senderSubId

DecodeRequestHeaderComp38(bytes) ==
    LET msgSeqNum == ReadBytes(bytes, 4) IN IF ~msgSeqNum.ok THEN Fail ELSE
    LET senderSubId == ReadBytes(msgSeqNum.rest, 4) IN IF ~senderSubId.ok THEN Fail ELSE
    Ok([ msgSeqNum   |-> msgSeqNum.value,
         senderSubId |-> senderSubId.value ], senderSubId.rest)

ZeroRequestHeaderComp38 ==
    [ msgSeqNum   |-> [i \in 1 .. 4 |-> 0],
      senderSubId |-> [i \in 1 .. 4 |-> 0] ]

(* Request Header Comp at zero, then each field in turn at the values it is checked at *)
CheckedRequestHeaderComp38 ==
    { ZeroRequestHeaderComp38 }
        \cup { [ZeroRequestHeaderComp38 EXCEPT !.msgSeqNum = one] : one \in Sample(4) }
        \cup { [ZeroRequestHeaderComp38 EXCEPT !.senderSubId = one] : one \in Sample(4) }

(***************************************************************************)
(* Subscribe Request: 26 bytes                                             *)
(***************************************************************************)

SubscribeRequest ==
    [ networkMsgId      : Sample(8),
      pad2              : Sample(2),
      requestHeaderComp : RequestHeaderComp38,
      subscriptionScope : Sample(4),
      refApplId         : Sample(1),
      pad3              : Sample(3) ]

EncodeSubscribeRequest(message) ==
    message.networkMsgId
        \o message.pad2
        \o EncodeRequestHeaderComp38(message.requestHeaderComp)
        \o message.subscriptionScope
        \o message.refApplId
        \o message.pad3

DecodeSubscribeRequest(bytes) ==
    LET networkMsgId == ReadBytes(bytes, 8) IN IF ~networkMsgId.ok THEN Fail ELSE
    LET pad2 == ReadBytes(networkMsgId.rest, 2) IN IF ~pad2.ok THEN Fail ELSE
    LET requestHeaderComp == DecodeRequestHeaderComp38(pad2.rest) IN IF ~requestHeaderComp.ok THEN Fail ELSE
    LET subscriptionScope == ReadBytes(requestHeaderComp.rest, 4) IN IF ~subscriptionScope.ok THEN Fail ELSE
    LET refApplId == ReadBytes(subscriptionScope.rest, 1) IN IF ~refApplId.ok THEN Fail ELSE
    LET pad3 == ReadBytes(refApplId.rest, 3) IN IF ~pad3.ok THEN Fail ELSE
    Ok([ networkMsgId      |-> networkMsgId.value,
         pad2              |-> pad2.value,
         requestHeaderComp |-> requestHeaderComp.value,
         subscriptionScope |-> subscriptionScope.value,
         refApplId         |-> refApplId.value,
         pad3              |-> pad3.value ], pad3.rest)

ZeroSubscribeRequest ==
    [ networkMsgId      |-> [i \in 1 .. 8 |-> 0],
      pad2              |-> [i \in 1 .. 2 |-> 0],
      requestHeaderComp |-> ZeroRequestHeaderComp38,
      subscriptionScope |-> [i \in 1 .. 4 |-> 0],
      refApplId         |-> [i \in 1 .. 1 |-> 0],
      pad3              |-> [i \in 1 .. 3 |-> 0] ]

(* Subscribe Request at zero, then each field in turn at the values it is checked at *)
CheckedSubscribeRequest ==
    { ZeroSubscribeRequest }
        \cup { [ZeroSubscribeRequest EXCEPT !.networkMsgId = one] : one \in Sample(8) }
        \cup { [ZeroSubscribeRequest EXCEPT !.pad2 = one] : one \in Sample(2) }
        \cup { [ZeroSubscribeRequest EXCEPT !.requestHeaderComp = one] : one \in CheckedRequestHeaderComp38 }
        \cup { [ZeroSubscribeRequest EXCEPT !.subscriptionScope = one] : one \in Sample(4) }
        \cup { [ZeroSubscribeRequest EXCEPT !.refApplId = one] : one \in Sample(1) }
        \cup { [ZeroSubscribeRequest EXCEPT !.pad3 = one] : one \in Sample(3) }

(***************************************************************************)
(* Request Header Comp: 8 bytes                                            *)
(***************************************************************************)

RequestHeaderComp39 ==
    [ msgSeqNum   : Sample(4),
      senderSubId : Sample(4) ]

EncodeRequestHeaderComp39(message) ==
    message.msgSeqNum
        \o message.senderSubId

DecodeRequestHeaderComp39(bytes) ==
    LET msgSeqNum == ReadBytes(bytes, 4) IN IF ~msgSeqNum.ok THEN Fail ELSE
    LET senderSubId == ReadBytes(msgSeqNum.rest, 4) IN IF ~senderSubId.ok THEN Fail ELSE
    Ok([ msgSeqNum   |-> msgSeqNum.value,
         senderSubId |-> senderSubId.value ], senderSubId.rest)

ZeroRequestHeaderComp39 ==
    [ msgSeqNum   |-> [i \in 1 .. 4 |-> 0],
      senderSubId |-> [i \in 1 .. 4 |-> 0] ]

(* Request Header Comp at zero, then each field in turn at the values it is checked at *)
CheckedRequestHeaderComp39 ==
    { ZeroRequestHeaderComp39 }
        \cup { [ZeroRequestHeaderComp39 EXCEPT !.msgSeqNum = one] : one \in Sample(4) }
        \cup { [ZeroRequestHeaderComp39 EXCEPT !.senderSubId = one] : one \in Sample(4) }

(***************************************************************************)
(* Unsubscribe Request: 26 bytes                                           *)
(***************************************************************************)

UnsubscribeRequest ==
    [ networkMsgId      : Sample(8),
      pad2              : Sample(2),
      requestHeaderComp : RequestHeaderComp39,
      refApplSubId      : Sample(4),
      pad4              : Sample(4) ]

EncodeUnsubscribeRequest(message) ==
    message.networkMsgId
        \o message.pad2
        \o EncodeRequestHeaderComp39(message.requestHeaderComp)
        \o message.refApplSubId
        \o message.pad4

DecodeUnsubscribeRequest(bytes) ==
    LET networkMsgId == ReadBytes(bytes, 8) IN IF ~networkMsgId.ok THEN Fail ELSE
    LET pad2 == ReadBytes(networkMsgId.rest, 2) IN IF ~pad2.ok THEN Fail ELSE
    LET requestHeaderComp == DecodeRequestHeaderComp39(pad2.rest) IN IF ~requestHeaderComp.ok THEN Fail ELSE
    LET refApplSubId == ReadBytes(requestHeaderComp.rest, 4) IN IF ~refApplSubId.ok THEN Fail ELSE
    LET pad4 == ReadBytes(refApplSubId.rest, 4) IN IF ~pad4.ok THEN Fail ELSE
    Ok([ networkMsgId      |-> networkMsgId.value,
         pad2              |-> pad2.value,
         requestHeaderComp |-> requestHeaderComp.value,
         refApplSubId      |-> refApplSubId.value,
         pad4              |-> pad4.value ], pad4.rest)

ZeroUnsubscribeRequest ==
    [ networkMsgId      |-> [i \in 1 .. 8 |-> 0],
      pad2              |-> [i \in 1 .. 2 |-> 0],
      requestHeaderComp |-> ZeroRequestHeaderComp39,
      refApplSubId      |-> [i \in 1 .. 4 |-> 0],
      pad4              |-> [i \in 1 .. 4 |-> 0] ]

(* Unsubscribe Request at zero, then each field in turn at the values it is checked at *)
CheckedUnsubscribeRequest ==
    { ZeroUnsubscribeRequest }
        \cup { [ZeroUnsubscribeRequest EXCEPT !.networkMsgId = one] : one \in Sample(8) }
        \cup { [ZeroUnsubscribeRequest EXCEPT !.pad2 = one] : one \in Sample(2) }
        \cup { [ZeroUnsubscribeRequest EXCEPT !.requestHeaderComp = one] : one \in CheckedRequestHeaderComp39 }
        \cup { [ZeroUnsubscribeRequest EXCEPT !.refApplSubId = one] : one \in Sample(4) }
        \cup { [ZeroUnsubscribeRequest EXCEPT !.pad4 = one] : one \in Sample(4) }

(***************************************************************************)
(* Request Header Comp: 8 bytes                                            *)
(***************************************************************************)

RequestHeaderComp40 ==
    [ msgSeqNum   : Sample(4),
      senderSubId : Sample(4) ]

EncodeRequestHeaderComp40(message) ==
    message.msgSeqNum
        \o message.senderSubId

DecodeRequestHeaderComp40(bytes) ==
    LET msgSeqNum == ReadBytes(bytes, 4) IN IF ~msgSeqNum.ok THEN Fail ELSE
    LET senderSubId == ReadBytes(msgSeqNum.rest, 4) IN IF ~senderSubId.ok THEN Fail ELSE
    Ok([ msgSeqNum   |-> msgSeqNum.value,
         senderSubId |-> senderSubId.value ], senderSubId.rest)

ZeroRequestHeaderComp40 ==
    [ msgSeqNum   |-> [i \in 1 .. 4 |-> 0],
      senderSubId |-> [i \in 1 .. 4 |-> 0] ]

(* Request Header Comp at zero, then each field in turn at the values it is checked at *)
CheckedRequestHeaderComp40 ==
    { ZeroRequestHeaderComp40 }
        \cup { [ZeroRequestHeaderComp40 EXCEPT !.msgSeqNum = one] : one \in Sample(4) }
        \cup { [ZeroRequestHeaderComp40 EXCEPT !.senderSubId = one] : one \in Sample(4) }

(***************************************************************************)
(* User Login Request: 58 bytes                                            *)
(***************************************************************************)

UserLoginRequest ==
    [ networkMsgId      : Sample(8),
      pad2              : Sample(2),
      requestHeaderComp : RequestHeaderComp40,
      username          : Sample(4),
      password          : Sample(32),
      pad4              : Sample(4) ]

EncodeUserLoginRequest(message) ==
    message.networkMsgId
        \o message.pad2
        \o EncodeRequestHeaderComp40(message.requestHeaderComp)
        \o message.username
        \o message.password
        \o message.pad4

DecodeUserLoginRequest(bytes) ==
    LET networkMsgId == ReadBytes(bytes, 8) IN IF ~networkMsgId.ok THEN Fail ELSE
    LET pad2 == ReadBytes(networkMsgId.rest, 2) IN IF ~pad2.ok THEN Fail ELSE
    LET requestHeaderComp == DecodeRequestHeaderComp40(pad2.rest) IN IF ~requestHeaderComp.ok THEN Fail ELSE
    LET username == ReadBytes(requestHeaderComp.rest, 4) IN IF ~username.ok THEN Fail ELSE
    LET password == ReadBytes(username.rest, 32) IN IF ~password.ok THEN Fail ELSE
    LET pad4 == ReadBytes(password.rest, 4) IN IF ~pad4.ok THEN Fail ELSE
    Ok([ networkMsgId      |-> networkMsgId.value,
         pad2              |-> pad2.value,
         requestHeaderComp |-> requestHeaderComp.value,
         username          |-> username.value,
         password          |-> password.value,
         pad4              |-> pad4.value ], pad4.rest)

ZeroUserLoginRequest ==
    [ networkMsgId      |-> [i \in 1 .. 8 |-> 0],
      pad2              |-> [i \in 1 .. 2 |-> 0],
      requestHeaderComp |-> ZeroRequestHeaderComp40,
      username          |-> [i \in 1 .. 4 |-> 0],
      password          |-> [i \in 1 .. 32 |-> 0],
      pad4              |-> [i \in 1 .. 4 |-> 0] ]

(* User Login Request at zero, then each field in turn at the values it is checked at *)
CheckedUserLoginRequest ==
    { ZeroUserLoginRequest }
        \cup { [ZeroUserLoginRequest EXCEPT !.networkMsgId = one] : one \in Sample(8) }
        \cup { [ZeroUserLoginRequest EXCEPT !.pad2 = one] : one \in Sample(2) }
        \cup { [ZeroUserLoginRequest EXCEPT !.requestHeaderComp = one] : one \in CheckedRequestHeaderComp40 }
        \cup { [ZeroUserLoginRequest EXCEPT !.username = one] : one \in Sample(4) }
        \cup { [ZeroUserLoginRequest EXCEPT !.password = one] : one \in Sample(32) }
        \cup { [ZeroUserLoginRequest EXCEPT !.pad4 = one] : one \in Sample(4) }

(***************************************************************************)
(* Request Header Comp: 8 bytes                                            *)
(***************************************************************************)

RequestHeaderComp41 ==
    [ msgSeqNum   : Sample(4),
      senderSubId : Sample(4) ]

EncodeRequestHeaderComp41(message) ==
    message.msgSeqNum
        \o message.senderSubId

DecodeRequestHeaderComp41(bytes) ==
    LET msgSeqNum == ReadBytes(bytes, 4) IN IF ~msgSeqNum.ok THEN Fail ELSE
    LET senderSubId == ReadBytes(msgSeqNum.rest, 4) IN IF ~senderSubId.ok THEN Fail ELSE
    Ok([ msgSeqNum   |-> msgSeqNum.value,
         senderSubId |-> senderSubId.value ], senderSubId.rest)

ZeroRequestHeaderComp41 ==
    [ msgSeqNum   |-> [i \in 1 .. 4 |-> 0],
      senderSubId |-> [i \in 1 .. 4 |-> 0] ]

(* Request Header Comp at zero, then each field in turn at the values it is checked at *)
CheckedRequestHeaderComp41 ==
    { ZeroRequestHeaderComp41 }
        \cup { [ZeroRequestHeaderComp41 EXCEPT !.msgSeqNum = one] : one \in Sample(4) }
        \cup { [ZeroRequestHeaderComp41 EXCEPT !.senderSubId = one] : one \in Sample(4) }

(***************************************************************************)
(* User Login Request Encrypted: 706 bytes                                 *)
(***************************************************************************)

UserLoginRequestEncrypted ==
    [ networkMsgId      : Sample(8),
      pad2              : Sample(2),
      requestHeaderComp : RequestHeaderComp41,
      username          : Sample(4),
      encryptedPassword : Sample(684) ]

EncodeUserLoginRequestEncrypted(message) ==
    message.networkMsgId
        \o message.pad2
        \o EncodeRequestHeaderComp41(message.requestHeaderComp)
        \o message.username
        \o message.encryptedPassword

DecodeUserLoginRequestEncrypted(bytes) ==
    LET networkMsgId == ReadBytes(bytes, 8) IN IF ~networkMsgId.ok THEN Fail ELSE
    LET pad2 == ReadBytes(networkMsgId.rest, 2) IN IF ~pad2.ok THEN Fail ELSE
    LET requestHeaderComp == DecodeRequestHeaderComp41(pad2.rest) IN IF ~requestHeaderComp.ok THEN Fail ELSE
    LET username == ReadBytes(requestHeaderComp.rest, 4) IN IF ~username.ok THEN Fail ELSE
    LET encryptedPassword == ReadBytes(username.rest, 684) IN IF ~encryptedPassword.ok THEN Fail ELSE
    Ok([ networkMsgId      |-> networkMsgId.value,
         pad2              |-> pad2.value,
         requestHeaderComp |-> requestHeaderComp.value,
         username          |-> username.value,
         encryptedPassword |-> encryptedPassword.value ], encryptedPassword.rest)

ZeroUserLoginRequestEncrypted ==
    [ networkMsgId      |-> [i \in 1 .. 8 |-> 0],
      pad2              |-> [i \in 1 .. 2 |-> 0],
      requestHeaderComp |-> ZeroRequestHeaderComp41,
      username          |-> [i \in 1 .. 4 |-> 0],
      encryptedPassword |-> [i \in 1 .. 684 |-> 0] ]

(* User Login Request Encrypted at zero, then each field in turn at the values it is checked at *)
CheckedUserLoginRequestEncrypted ==
    { ZeroUserLoginRequestEncrypted }
        \cup { [ZeroUserLoginRequestEncrypted EXCEPT !.networkMsgId = one] : one \in Sample(8) }
        \cup { [ZeroUserLoginRequestEncrypted EXCEPT !.pad2 = one] : one \in Sample(2) }
        \cup { [ZeroUserLoginRequestEncrypted EXCEPT !.requestHeaderComp = one] : one \in CheckedRequestHeaderComp41 }
        \cup { [ZeroUserLoginRequestEncrypted EXCEPT !.username = one] : one \in Sample(4) }
        \cup { [ZeroUserLoginRequestEncrypted EXCEPT !.encryptedPassword = one] : one \in Sample(684) }

(***************************************************************************)
(* Request Header Comp: 8 bytes                                            *)
(***************************************************************************)

RequestHeaderComp42 ==
    [ msgSeqNum   : Sample(4),
      senderSubId : Sample(4) ]

EncodeRequestHeaderComp42(message) ==
    message.msgSeqNum
        \o message.senderSubId

DecodeRequestHeaderComp42(bytes) ==
    LET msgSeqNum == ReadBytes(bytes, 4) IN IF ~msgSeqNum.ok THEN Fail ELSE
    LET senderSubId == ReadBytes(msgSeqNum.rest, 4) IN IF ~senderSubId.ok THEN Fail ELSE
    Ok([ msgSeqNum   |-> msgSeqNum.value,
         senderSubId |-> senderSubId.value ], senderSubId.rest)

ZeroRequestHeaderComp42 ==
    [ msgSeqNum   |-> [i \in 1 .. 4 |-> 0],
      senderSubId |-> [i \in 1 .. 4 |-> 0] ]

(* Request Header Comp at zero, then each field in turn at the values it is checked at *)
CheckedRequestHeaderComp42 ==
    { ZeroRequestHeaderComp42 }
        \cup { [ZeroRequestHeaderComp42 EXCEPT !.msgSeqNum = one] : one \in Sample(4) }
        \cup { [ZeroRequestHeaderComp42 EXCEPT !.senderSubId = one] : one \in Sample(4) }

(***************************************************************************)
(* User Logout Request: 26 bytes                                           *)
(***************************************************************************)

UserLogoutRequest ==
    [ networkMsgId      : Sample(8),
      pad2              : Sample(2),
      requestHeaderComp : RequestHeaderComp42,
      username          : Sample(4),
      pad4              : Sample(4) ]

EncodeUserLogoutRequest(message) ==
    message.networkMsgId
        \o message.pad2
        \o EncodeRequestHeaderComp42(message.requestHeaderComp)
        \o message.username
        \o message.pad4

DecodeUserLogoutRequest(bytes) ==
    LET networkMsgId == ReadBytes(bytes, 8) IN IF ~networkMsgId.ok THEN Fail ELSE
    LET pad2 == ReadBytes(networkMsgId.rest, 2) IN IF ~pad2.ok THEN Fail ELSE
    LET requestHeaderComp == DecodeRequestHeaderComp42(pad2.rest) IN IF ~requestHeaderComp.ok THEN Fail ELSE
    LET username == ReadBytes(requestHeaderComp.rest, 4) IN IF ~username.ok THEN Fail ELSE
    LET pad4 == ReadBytes(username.rest, 4) IN IF ~pad4.ok THEN Fail ELSE
    Ok([ networkMsgId      |-> networkMsgId.value,
         pad2              |-> pad2.value,
         requestHeaderComp |-> requestHeaderComp.value,
         username          |-> username.value,
         pad4              |-> pad4.value ], pad4.rest)

ZeroUserLogoutRequest ==
    [ networkMsgId      |-> [i \in 1 .. 8 |-> 0],
      pad2              |-> [i \in 1 .. 2 |-> 0],
      requestHeaderComp |-> ZeroRequestHeaderComp42,
      username          |-> [i \in 1 .. 4 |-> 0],
      pad4              |-> [i \in 1 .. 4 |-> 0] ]

(* User Logout Request at zero, then each field in turn at the values it is checked at *)
CheckedUserLogoutRequest ==
    { ZeroUserLogoutRequest }
        \cup { [ZeroUserLogoutRequest EXCEPT !.networkMsgId = one] : one \in Sample(8) }
        \cup { [ZeroUserLogoutRequest EXCEPT !.pad2 = one] : one \in Sample(2) }
        \cup { [ZeroUserLogoutRequest EXCEPT !.requestHeaderComp = one] : one \in CheckedRequestHeaderComp42 }
        \cup { [ZeroUserLogoutRequest EXCEPT !.username = one] : one \in Sample(4) }
        \cup { [ZeroUserLogoutRequest EXCEPT !.pad4 = one] : one \in Sample(4) }

(***************************************************************************)
(* Request Header Comp: 8 bytes                                            *)
(***************************************************************************)

RequestHeaderComp43 ==
    [ msgSeqNum   : Sample(4),
      senderSubId : Sample(4) ]

EncodeRequestHeaderComp43(message) ==
    message.msgSeqNum
        \o message.senderSubId

DecodeRequestHeaderComp43(bytes) ==
    LET msgSeqNum == ReadBytes(bytes, 4) IN IF ~msgSeqNum.ok THEN Fail ELSE
    LET senderSubId == ReadBytes(msgSeqNum.rest, 4) IN IF ~senderSubId.ok THEN Fail ELSE
    Ok([ msgSeqNum   |-> msgSeqNum.value,
         senderSubId |-> senderSubId.value ], senderSubId.rest)

ZeroRequestHeaderComp43 ==
    [ msgSeqNum   |-> [i \in 1 .. 4 |-> 0],
      senderSubId |-> [i \in 1 .. 4 |-> 0] ]

(* Request Header Comp at zero, then each field in turn at the values it is checked at *)
CheckedRequestHeaderComp43 ==
    { ZeroRequestHeaderComp43 }
        \cup { [ZeroRequestHeaderComp43 EXCEPT !.msgSeqNum = one] : one \in Sample(4) }
        \cup { [ZeroRequestHeaderComp43 EXCEPT !.senderSubId = one] : one \in Sample(4) }

(***************************************************************************)
(* Xetra En Light Delete All Quote Request: 26 bytes                       *)
(***************************************************************************)

XetraEnLightDeleteAllQuoteRequest ==
    [ networkMsgId           : Sample(8),
      pad2                   : Sample(2),
      requestHeaderComp      : RequestHeaderComp43,
      targetPartyIdSessionId : Sample(4),
      pad4                   : Sample(4) ]

EncodeXetraEnLightDeleteAllQuoteRequest(message) ==
    message.networkMsgId
        \o message.pad2
        \o EncodeRequestHeaderComp43(message.requestHeaderComp)
        \o message.targetPartyIdSessionId
        \o message.pad4

DecodeXetraEnLightDeleteAllQuoteRequest(bytes) ==
    LET networkMsgId == ReadBytes(bytes, 8) IN IF ~networkMsgId.ok THEN Fail ELSE
    LET pad2 == ReadBytes(networkMsgId.rest, 2) IN IF ~pad2.ok THEN Fail ELSE
    LET requestHeaderComp == DecodeRequestHeaderComp43(pad2.rest) IN IF ~requestHeaderComp.ok THEN Fail ELSE
    LET targetPartyIdSessionId == ReadBytes(requestHeaderComp.rest, 4) IN IF ~targetPartyIdSessionId.ok THEN Fail ELSE
    LET pad4 == ReadBytes(targetPartyIdSessionId.rest, 4) IN IF ~pad4.ok THEN Fail ELSE
    Ok([ networkMsgId           |-> networkMsgId.value,
         pad2                   |-> pad2.value,
         requestHeaderComp      |-> requestHeaderComp.value,
         targetPartyIdSessionId |-> targetPartyIdSessionId.value,
         pad4                   |-> pad4.value ], pad4.rest)

ZeroXetraEnLightDeleteAllQuoteRequest ==
    [ networkMsgId           |-> [i \in 1 .. 8 |-> 0],
      pad2                   |-> [i \in 1 .. 2 |-> 0],
      requestHeaderComp      |-> ZeroRequestHeaderComp43,
      targetPartyIdSessionId |-> [i \in 1 .. 4 |-> 0],
      pad4                   |-> [i \in 1 .. 4 |-> 0] ]

(* Xetra En Light Delete All Quote Request at zero, then each field in turn at the values it is checked at *)
CheckedXetraEnLightDeleteAllQuoteRequest ==
    { ZeroXetraEnLightDeleteAllQuoteRequest }
        \cup { [ZeroXetraEnLightDeleteAllQuoteRequest EXCEPT !.networkMsgId = one] : one \in Sample(8) }
        \cup { [ZeroXetraEnLightDeleteAllQuoteRequest EXCEPT !.pad2 = one] : one \in Sample(2) }
        \cup { [ZeroXetraEnLightDeleteAllQuoteRequest EXCEPT !.requestHeaderComp = one] : one \in CheckedRequestHeaderComp43 }
        \cup { [ZeroXetraEnLightDeleteAllQuoteRequest EXCEPT !.targetPartyIdSessionId = one] : one \in Sample(4) }
        \cup { [ZeroXetraEnLightDeleteAllQuoteRequest EXCEPT !.pad4 = one] : one \in Sample(4) }

(***************************************************************************)
(* Request Header Comp: 8 bytes                                            *)
(***************************************************************************)

RequestHeaderComp44 ==
    [ msgSeqNum   : Sample(4),
      senderSubId : Sample(4) ]

EncodeRequestHeaderComp44(message) ==
    message.msgSeqNum
        \o message.senderSubId

DecodeRequestHeaderComp44(bytes) ==
    LET msgSeqNum == ReadBytes(bytes, 4) IN IF ~msgSeqNum.ok THEN Fail ELSE
    LET senderSubId == ReadBytes(msgSeqNum.rest, 4) IN IF ~senderSubId.ok THEN Fail ELSE
    Ok([ msgSeqNum   |-> msgSeqNum.value,
         senderSubId |-> senderSubId.value ], senderSubId.rest)

ZeroRequestHeaderComp44 ==
    [ msgSeqNum   |-> [i \in 1 .. 4 |-> 0],
      senderSubId |-> [i \in 1 .. 4 |-> 0] ]

(* Request Header Comp at zero, then each field in turn at the values it is checked at *)
CheckedRequestHeaderComp44 ==
    { ZeroRequestHeaderComp44 }
        \cup { [ZeroRequestHeaderComp44 EXCEPT !.msgSeqNum = one] : one \in Sample(4) }
        \cup { [ZeroRequestHeaderComp44 EXCEPT !.senderSubId = one] : one \in Sample(4) }

(***************************************************************************)
(* Xetra En Light Enter Quote Request: 154 bytes                           *)
(***************************************************************************)

XetraEnLightEnterQuoteRequest ==
    [ networkMsgId                            : Sample(8),
      pad2                                    : Sample(2),
      requestHeaderComp                       : RequestHeaderComp44,
      bidPx                                   : Sample(8),
      offerPx                                 : Sample(8),
      bidSize                                 : Sample(8),
      offerSize                               : Sample(8),
      partyIdClientId                         : Sample(8),
      partyIdInvestmentDecisionMaker          : Sample(8),
      executingTrader                         : Sample(8),
      validUntilTime                          : Sample(8),
      marketSegmentId                         : Sample(4),
      negotiationId                           : Sample(4),
      valueCheckTypeQuantity                  : Sample(1),
      valueCheckTypeValue                     : Sample(1),
      tradingCapacity                         : Sample(1),
      orderAttributeLiquidityProvision        : Sample(1),
      executingTraderQualifier                : Sample(1),
      partyIdInvestmentDecisionMakerQualifier : Sample(1),
      quotingFrequency                        : Sample(1),
      partyExecutingFirm                      : Sample(5),
      partyExecutingTrader                    : Sample(6),
      freeText1                               : Sample(12),
      freeText2                               : Sample(12),
      freeText4                               : Sample(16),
      pad6                                    : Sample(6) ]

EncodeXetraEnLightEnterQuoteRequest(message) ==
    message.networkMsgId
        \o message.pad2
        \o EncodeRequestHeaderComp44(message.requestHeaderComp)
        \o message.bidPx
        \o message.offerPx
        \o message.bidSize
        \o message.offerSize
        \o message.partyIdClientId
        \o message.partyIdInvestmentDecisionMaker
        \o message.executingTrader
        \o message.validUntilTime
        \o message.marketSegmentId
        \o message.negotiationId
        \o message.valueCheckTypeQuantity
        \o message.valueCheckTypeValue
        \o message.tradingCapacity
        \o message.orderAttributeLiquidityProvision
        \o message.executingTraderQualifier
        \o message.partyIdInvestmentDecisionMakerQualifier
        \o message.quotingFrequency
        \o message.partyExecutingFirm
        \o message.partyExecutingTrader
        \o message.freeText1
        \o message.freeText2
        \o message.freeText4
        \o message.pad6

DecodeXetraEnLightEnterQuoteRequest(bytes) ==
    LET networkMsgId == ReadBytes(bytes, 8) IN IF ~networkMsgId.ok THEN Fail ELSE
    LET pad2 == ReadBytes(networkMsgId.rest, 2) IN IF ~pad2.ok THEN Fail ELSE
    LET requestHeaderComp == DecodeRequestHeaderComp44(pad2.rest) IN IF ~requestHeaderComp.ok THEN Fail ELSE
    LET bidPx == ReadBytes(requestHeaderComp.rest, 8) IN IF ~bidPx.ok THEN Fail ELSE
    LET offerPx == ReadBytes(bidPx.rest, 8) IN IF ~offerPx.ok THEN Fail ELSE
    LET bidSize == ReadBytes(offerPx.rest, 8) IN IF ~bidSize.ok THEN Fail ELSE
    LET offerSize == ReadBytes(bidSize.rest, 8) IN IF ~offerSize.ok THEN Fail ELSE
    LET partyIdClientId == ReadBytes(offerSize.rest, 8) IN IF ~partyIdClientId.ok THEN Fail ELSE
    LET partyIdInvestmentDecisionMaker == ReadBytes(partyIdClientId.rest, 8) IN IF ~partyIdInvestmentDecisionMaker.ok THEN Fail ELSE
    LET executingTrader == ReadBytes(partyIdInvestmentDecisionMaker.rest, 8) IN IF ~executingTrader.ok THEN Fail ELSE
    LET validUntilTime == ReadBytes(executingTrader.rest, 8) IN IF ~validUntilTime.ok THEN Fail ELSE
    LET marketSegmentId == ReadBytes(validUntilTime.rest, 4) IN IF ~marketSegmentId.ok THEN Fail ELSE
    LET negotiationId == ReadBytes(marketSegmentId.rest, 4) IN IF ~negotiationId.ok THEN Fail ELSE
    LET valueCheckTypeQuantity == ReadBytes(negotiationId.rest, 1) IN IF ~valueCheckTypeQuantity.ok THEN Fail ELSE
    LET valueCheckTypeValue == ReadBytes(valueCheckTypeQuantity.rest, 1) IN IF ~valueCheckTypeValue.ok THEN Fail ELSE
    LET tradingCapacity == ReadBytes(valueCheckTypeValue.rest, 1) IN IF ~tradingCapacity.ok THEN Fail ELSE
    LET orderAttributeLiquidityProvision == ReadBytes(tradingCapacity.rest, 1) IN IF ~orderAttributeLiquidityProvision.ok THEN Fail ELSE
    LET executingTraderQualifier == ReadBytes(orderAttributeLiquidityProvision.rest, 1) IN IF ~executingTraderQualifier.ok THEN Fail ELSE
    LET partyIdInvestmentDecisionMakerQualifier == ReadBytes(executingTraderQualifier.rest, 1) IN IF ~partyIdInvestmentDecisionMakerQualifier.ok THEN Fail ELSE
    LET quotingFrequency == ReadBytes(partyIdInvestmentDecisionMakerQualifier.rest, 1) IN IF ~quotingFrequency.ok THEN Fail ELSE
    LET partyExecutingFirm == ReadBytes(quotingFrequency.rest, 5) IN IF ~partyExecutingFirm.ok THEN Fail ELSE
    LET partyExecutingTrader == ReadBytes(partyExecutingFirm.rest, 6) IN IF ~partyExecutingTrader.ok THEN Fail ELSE
    LET freeText1 == ReadBytes(partyExecutingTrader.rest, 12) IN IF ~freeText1.ok THEN Fail ELSE
    LET freeText2 == ReadBytes(freeText1.rest, 12) IN IF ~freeText2.ok THEN Fail ELSE
    LET freeText4 == ReadBytes(freeText2.rest, 16) IN IF ~freeText4.ok THEN Fail ELSE
    LET pad6 == ReadBytes(freeText4.rest, 6) IN IF ~pad6.ok THEN Fail ELSE
    Ok([ networkMsgId                            |-> networkMsgId.value,
         pad2                                    |-> pad2.value,
         requestHeaderComp                       |-> requestHeaderComp.value,
         bidPx                                   |-> bidPx.value,
         offerPx                                 |-> offerPx.value,
         bidSize                                 |-> bidSize.value,
         offerSize                               |-> offerSize.value,
         partyIdClientId                         |-> partyIdClientId.value,
         partyIdInvestmentDecisionMaker          |-> partyIdInvestmentDecisionMaker.value,
         executingTrader                         |-> executingTrader.value,
         validUntilTime                          |-> validUntilTime.value,
         marketSegmentId                         |-> marketSegmentId.value,
         negotiationId                           |-> negotiationId.value,
         valueCheckTypeQuantity                  |-> valueCheckTypeQuantity.value,
         valueCheckTypeValue                     |-> valueCheckTypeValue.value,
         tradingCapacity                         |-> tradingCapacity.value,
         orderAttributeLiquidityProvision        |-> orderAttributeLiquidityProvision.value,
         executingTraderQualifier                |-> executingTraderQualifier.value,
         partyIdInvestmentDecisionMakerQualifier |-> partyIdInvestmentDecisionMakerQualifier.value,
         quotingFrequency                        |-> quotingFrequency.value,
         partyExecutingFirm                      |-> partyExecutingFirm.value,
         partyExecutingTrader                    |-> partyExecutingTrader.value,
         freeText1                               |-> freeText1.value,
         freeText2                               |-> freeText2.value,
         freeText4                               |-> freeText4.value,
         pad6                                    |-> pad6.value ], pad6.rest)

ZeroXetraEnLightEnterQuoteRequest ==
    [ networkMsgId                            |-> [i \in 1 .. 8 |-> 0],
      pad2                                    |-> [i \in 1 .. 2 |-> 0],
      requestHeaderComp                       |-> ZeroRequestHeaderComp44,
      bidPx                                   |-> [i \in 1 .. 8 |-> 0],
      offerPx                                 |-> [i \in 1 .. 8 |-> 0],
      bidSize                                 |-> [i \in 1 .. 8 |-> 0],
      offerSize                               |-> [i \in 1 .. 8 |-> 0],
      partyIdClientId                         |-> [i \in 1 .. 8 |-> 0],
      partyIdInvestmentDecisionMaker          |-> [i \in 1 .. 8 |-> 0],
      executingTrader                         |-> [i \in 1 .. 8 |-> 0],
      validUntilTime                          |-> [i \in 1 .. 8 |-> 0],
      marketSegmentId                         |-> [i \in 1 .. 4 |-> 0],
      negotiationId                           |-> [i \in 1 .. 4 |-> 0],
      valueCheckTypeQuantity                  |-> [i \in 1 .. 1 |-> 0],
      valueCheckTypeValue                     |-> [i \in 1 .. 1 |-> 0],
      tradingCapacity                         |-> [i \in 1 .. 1 |-> 0],
      orderAttributeLiquidityProvision        |-> [i \in 1 .. 1 |-> 0],
      executingTraderQualifier                |-> [i \in 1 .. 1 |-> 0],
      partyIdInvestmentDecisionMakerQualifier |-> [i \in 1 .. 1 |-> 0],
      quotingFrequency                        |-> [i \in 1 .. 1 |-> 0],
      partyExecutingFirm                      |-> [i \in 1 .. 5 |-> 0],
      partyExecutingTrader                    |-> [i \in 1 .. 6 |-> 0],
      freeText1                               |-> [i \in 1 .. 12 |-> 0],
      freeText2                               |-> [i \in 1 .. 12 |-> 0],
      freeText4                               |-> [i \in 1 .. 16 |-> 0],
      pad6                                    |-> [i \in 1 .. 6 |-> 0] ]

(* Xetra En Light Enter Quote Request at zero, then each field in turn at the values it is checked at *)
CheckedXetraEnLightEnterQuoteRequest ==
    { ZeroXetraEnLightEnterQuoteRequest }
        \cup { [ZeroXetraEnLightEnterQuoteRequest EXCEPT !.networkMsgId = one] : one \in Sample(8) }
        \cup { [ZeroXetraEnLightEnterQuoteRequest EXCEPT !.pad2 = one] : one \in Sample(2) }
        \cup { [ZeroXetraEnLightEnterQuoteRequest EXCEPT !.requestHeaderComp = one] : one \in CheckedRequestHeaderComp44 }
        \cup { [ZeroXetraEnLightEnterQuoteRequest EXCEPT !.bidPx = one] : one \in Sample(8) }
        \cup { [ZeroXetraEnLightEnterQuoteRequest EXCEPT !.offerPx = one] : one \in Sample(8) }
        \cup { [ZeroXetraEnLightEnterQuoteRequest EXCEPT !.bidSize = one] : one \in Sample(8) }
        \cup { [ZeroXetraEnLightEnterQuoteRequest EXCEPT !.offerSize = one] : one \in Sample(8) }
        \cup { [ZeroXetraEnLightEnterQuoteRequest EXCEPT !.partyIdClientId = one] : one \in Sample(8) }
        \cup { [ZeroXetraEnLightEnterQuoteRequest EXCEPT !.partyIdInvestmentDecisionMaker = one] : one \in Sample(8) }
        \cup { [ZeroXetraEnLightEnterQuoteRequest EXCEPT !.executingTrader = one] : one \in Sample(8) }
        \cup { [ZeroXetraEnLightEnterQuoteRequest EXCEPT !.validUntilTime = one] : one \in Sample(8) }
        \cup { [ZeroXetraEnLightEnterQuoteRequest EXCEPT !.marketSegmentId = one] : one \in Sample(4) }
        \cup { [ZeroXetraEnLightEnterQuoteRequest EXCEPT !.negotiationId = one] : one \in Sample(4) }
        \cup { [ZeroXetraEnLightEnterQuoteRequest EXCEPT !.valueCheckTypeQuantity = one] : one \in Sample(1) }
        \cup { [ZeroXetraEnLightEnterQuoteRequest EXCEPT !.valueCheckTypeValue = one] : one \in Sample(1) }
        \cup { [ZeroXetraEnLightEnterQuoteRequest EXCEPT !.tradingCapacity = one] : one \in Sample(1) }
        \cup { [ZeroXetraEnLightEnterQuoteRequest EXCEPT !.orderAttributeLiquidityProvision = one] : one \in Sample(1) }
        \cup { [ZeroXetraEnLightEnterQuoteRequest EXCEPT !.executingTraderQualifier = one] : one \in Sample(1) }
        \cup { [ZeroXetraEnLightEnterQuoteRequest EXCEPT !.partyIdInvestmentDecisionMakerQualifier = one] : one \in Sample(1) }
        \cup { [ZeroXetraEnLightEnterQuoteRequest EXCEPT !.quotingFrequency = one] : one \in Sample(1) }
        \cup { [ZeroXetraEnLightEnterQuoteRequest EXCEPT !.partyExecutingFirm = one] : one \in Sample(5) }
        \cup { [ZeroXetraEnLightEnterQuoteRequest EXCEPT !.partyExecutingTrader = one] : one \in Sample(6) }
        \cup { [ZeroXetraEnLightEnterQuoteRequest EXCEPT !.freeText1 = one] : one \in Sample(12) }
        \cup { [ZeroXetraEnLightEnterQuoteRequest EXCEPT !.freeText2 = one] : one \in Sample(12) }
        \cup { [ZeroXetraEnLightEnterQuoteRequest EXCEPT !.freeText4 = one] : one \in Sample(16) }
        \cup { [ZeroXetraEnLightEnterQuoteRequest EXCEPT !.pad6 = one] : one \in Sample(6) }

(***************************************************************************)
(* Request Header Comp: 8 bytes                                            *)
(***************************************************************************)

RequestHeaderComp45 ==
    [ msgSeqNum   : Sample(4),
      senderSubId : Sample(4) ]

EncodeRequestHeaderComp45(message) ==
    message.msgSeqNum
        \o message.senderSubId

DecodeRequestHeaderComp45(bytes) ==
    LET msgSeqNum == ReadBytes(bytes, 4) IN IF ~msgSeqNum.ok THEN Fail ELSE
    LET senderSubId == ReadBytes(msgSeqNum.rest, 4) IN IF ~senderSubId.ok THEN Fail ELSE
    Ok([ msgSeqNum   |-> msgSeqNum.value,
         senderSubId |-> senderSubId.value ], senderSubId.rest)

ZeroRequestHeaderComp45 ==
    [ msgSeqNum   |-> [i \in 1 .. 4 |-> 0],
      senderSubId |-> [i \in 1 .. 4 |-> 0] ]

(* Request Header Comp at zero, then each field in turn at the values it is checked at *)
CheckedRequestHeaderComp45 ==
    { ZeroRequestHeaderComp45 }
        \cup { [ZeroRequestHeaderComp45 EXCEPT !.msgSeqNum = one] : one \in Sample(4) }
        \cup { [ZeroRequestHeaderComp45 EXCEPT !.senderSubId = one] : one \in Sample(4) }

(***************************************************************************)
(* Xetra En Light Hit Quote Request: 154 bytes                             *)
(***************************************************************************)

XetraEnLightHitQuoteRequest ==
    [ networkMsgId                            : Sample(8),
      pad2                                    : Sample(2),
      requestHeaderComp                       : RequestHeaderComp45,
      quoteId                                 : Sample(8),
      orderQty                                : Sample(8),
      price                                   : Sample(8),
      partyIdClientId                         : Sample(8),
      partyIdInvestmentDecisionMaker          : Sample(8),
      executingTrader                         : Sample(8),
      marketSegmentId                         : Sample(4),
      negotiationId                           : Sample(4),
      side                                    : Sample(1),
      valueCheckTypeQuantity                  : Sample(1),
      valueCheckTypeValue                     : Sample(1),
      tradingCapacity                         : Sample(1),
      orderAttributeLiquidityProvision        : Sample(1),
      executingTraderQualifier                : Sample(1),
      allocMethod                             : Sample(1),
      partyIdInvestmentDecisionMakerQualifier : Sample(1),
      orderOrigination                        : Sample(1),
      partyExecutingFirm                      : Sample(5),
      partyExecutingTrader                    : Sample(6),
      firmTradeId                             : Sample(20),
      freeText1                               : Sample(12),
      freeText2                               : Sample(12),
      freeText4                               : Sample(16) ]

EncodeXetraEnLightHitQuoteRequest(message) ==
    message.networkMsgId
        \o message.pad2
        \o EncodeRequestHeaderComp45(message.requestHeaderComp)
        \o message.quoteId
        \o message.orderQty
        \o message.price
        \o message.partyIdClientId
        \o message.partyIdInvestmentDecisionMaker
        \o message.executingTrader
        \o message.marketSegmentId
        \o message.negotiationId
        \o message.side
        \o message.valueCheckTypeQuantity
        \o message.valueCheckTypeValue
        \o message.tradingCapacity
        \o message.orderAttributeLiquidityProvision
        \o message.executingTraderQualifier
        \o message.allocMethod
        \o message.partyIdInvestmentDecisionMakerQualifier
        \o message.orderOrigination
        \o message.partyExecutingFirm
        \o message.partyExecutingTrader
        \o message.firmTradeId
        \o message.freeText1
        \o message.freeText2
        \o message.freeText4

DecodeXetraEnLightHitQuoteRequest(bytes) ==
    LET networkMsgId == ReadBytes(bytes, 8) IN IF ~networkMsgId.ok THEN Fail ELSE
    LET pad2 == ReadBytes(networkMsgId.rest, 2) IN IF ~pad2.ok THEN Fail ELSE
    LET requestHeaderComp == DecodeRequestHeaderComp45(pad2.rest) IN IF ~requestHeaderComp.ok THEN Fail ELSE
    LET quoteId == ReadBytes(requestHeaderComp.rest, 8) IN IF ~quoteId.ok THEN Fail ELSE
    LET orderQty == ReadBytes(quoteId.rest, 8) IN IF ~orderQty.ok THEN Fail ELSE
    LET price == ReadBytes(orderQty.rest, 8) IN IF ~price.ok THEN Fail ELSE
    LET partyIdClientId == ReadBytes(price.rest, 8) IN IF ~partyIdClientId.ok THEN Fail ELSE
    LET partyIdInvestmentDecisionMaker == ReadBytes(partyIdClientId.rest, 8) IN IF ~partyIdInvestmentDecisionMaker.ok THEN Fail ELSE
    LET executingTrader == ReadBytes(partyIdInvestmentDecisionMaker.rest, 8) IN IF ~executingTrader.ok THEN Fail ELSE
    LET marketSegmentId == ReadBytes(executingTrader.rest, 4) IN IF ~marketSegmentId.ok THEN Fail ELSE
    LET negotiationId == ReadBytes(marketSegmentId.rest, 4) IN IF ~negotiationId.ok THEN Fail ELSE
    LET side == ReadBytes(negotiationId.rest, 1) IN IF ~side.ok THEN Fail ELSE
    LET valueCheckTypeQuantity == ReadBytes(side.rest, 1) IN IF ~valueCheckTypeQuantity.ok THEN Fail ELSE
    LET valueCheckTypeValue == ReadBytes(valueCheckTypeQuantity.rest, 1) IN IF ~valueCheckTypeValue.ok THEN Fail ELSE
    LET tradingCapacity == ReadBytes(valueCheckTypeValue.rest, 1) IN IF ~tradingCapacity.ok THEN Fail ELSE
    LET orderAttributeLiquidityProvision == ReadBytes(tradingCapacity.rest, 1) IN IF ~orderAttributeLiquidityProvision.ok THEN Fail ELSE
    LET executingTraderQualifier == ReadBytes(orderAttributeLiquidityProvision.rest, 1) IN IF ~executingTraderQualifier.ok THEN Fail ELSE
    LET allocMethod == ReadBytes(executingTraderQualifier.rest, 1) IN IF ~allocMethod.ok THEN Fail ELSE
    LET partyIdInvestmentDecisionMakerQualifier == ReadBytes(allocMethod.rest, 1) IN IF ~partyIdInvestmentDecisionMakerQualifier.ok THEN Fail ELSE
    LET orderOrigination == ReadBytes(partyIdInvestmentDecisionMakerQualifier.rest, 1) IN IF ~orderOrigination.ok THEN Fail ELSE
    LET partyExecutingFirm == ReadBytes(orderOrigination.rest, 5) IN IF ~partyExecutingFirm.ok THEN Fail ELSE
    LET partyExecutingTrader == ReadBytes(partyExecutingFirm.rest, 6) IN IF ~partyExecutingTrader.ok THEN Fail ELSE
    LET firmTradeId == ReadBytes(partyExecutingTrader.rest, 20) IN IF ~firmTradeId.ok THEN Fail ELSE
    LET freeText1 == ReadBytes(firmTradeId.rest, 12) IN IF ~freeText1.ok THEN Fail ELSE
    LET freeText2 == ReadBytes(freeText1.rest, 12) IN IF ~freeText2.ok THEN Fail ELSE
    LET freeText4 == ReadBytes(freeText2.rest, 16) IN IF ~freeText4.ok THEN Fail ELSE
    Ok([ networkMsgId                            |-> networkMsgId.value,
         pad2                                    |-> pad2.value,
         requestHeaderComp                       |-> requestHeaderComp.value,
         quoteId                                 |-> quoteId.value,
         orderQty                                |-> orderQty.value,
         price                                   |-> price.value,
         partyIdClientId                         |-> partyIdClientId.value,
         partyIdInvestmentDecisionMaker          |-> partyIdInvestmentDecisionMaker.value,
         executingTrader                         |-> executingTrader.value,
         marketSegmentId                         |-> marketSegmentId.value,
         negotiationId                           |-> negotiationId.value,
         side                                    |-> side.value,
         valueCheckTypeQuantity                  |-> valueCheckTypeQuantity.value,
         valueCheckTypeValue                     |-> valueCheckTypeValue.value,
         tradingCapacity                         |-> tradingCapacity.value,
         orderAttributeLiquidityProvision        |-> orderAttributeLiquidityProvision.value,
         executingTraderQualifier                |-> executingTraderQualifier.value,
         allocMethod                             |-> allocMethod.value,
         partyIdInvestmentDecisionMakerQualifier |-> partyIdInvestmentDecisionMakerQualifier.value,
         orderOrigination                        |-> orderOrigination.value,
         partyExecutingFirm                      |-> partyExecutingFirm.value,
         partyExecutingTrader                    |-> partyExecutingTrader.value,
         firmTradeId                             |-> firmTradeId.value,
         freeText1                               |-> freeText1.value,
         freeText2                               |-> freeText2.value,
         freeText4                               |-> freeText4.value ], freeText4.rest)

ZeroXetraEnLightHitQuoteRequest ==
    [ networkMsgId                            |-> [i \in 1 .. 8 |-> 0],
      pad2                                    |-> [i \in 1 .. 2 |-> 0],
      requestHeaderComp                       |-> ZeroRequestHeaderComp45,
      quoteId                                 |-> [i \in 1 .. 8 |-> 0],
      orderQty                                |-> [i \in 1 .. 8 |-> 0],
      price                                   |-> [i \in 1 .. 8 |-> 0],
      partyIdClientId                         |-> [i \in 1 .. 8 |-> 0],
      partyIdInvestmentDecisionMaker          |-> [i \in 1 .. 8 |-> 0],
      executingTrader                         |-> [i \in 1 .. 8 |-> 0],
      marketSegmentId                         |-> [i \in 1 .. 4 |-> 0],
      negotiationId                           |-> [i \in 1 .. 4 |-> 0],
      side                                    |-> [i \in 1 .. 1 |-> 0],
      valueCheckTypeQuantity                  |-> [i \in 1 .. 1 |-> 0],
      valueCheckTypeValue                     |-> [i \in 1 .. 1 |-> 0],
      tradingCapacity                         |-> [i \in 1 .. 1 |-> 0],
      orderAttributeLiquidityProvision        |-> [i \in 1 .. 1 |-> 0],
      executingTraderQualifier                |-> [i \in 1 .. 1 |-> 0],
      allocMethod                             |-> [i \in 1 .. 1 |-> 0],
      partyIdInvestmentDecisionMakerQualifier |-> [i \in 1 .. 1 |-> 0],
      orderOrigination                        |-> [i \in 1 .. 1 |-> 0],
      partyExecutingFirm                      |-> [i \in 1 .. 5 |-> 0],
      partyExecutingTrader                    |-> [i \in 1 .. 6 |-> 0],
      firmTradeId                             |-> [i \in 1 .. 20 |-> 0],
      freeText1                               |-> [i \in 1 .. 12 |-> 0],
      freeText2                               |-> [i \in 1 .. 12 |-> 0],
      freeText4                               |-> [i \in 1 .. 16 |-> 0] ]

(* Xetra En Light Hit Quote Request at zero, then each field in turn at the values it is checked at *)
CheckedXetraEnLightHitQuoteRequest ==
    { ZeroXetraEnLightHitQuoteRequest }
        \cup { [ZeroXetraEnLightHitQuoteRequest EXCEPT !.networkMsgId = one] : one \in Sample(8) }
        \cup { [ZeroXetraEnLightHitQuoteRequest EXCEPT !.pad2 = one] : one \in Sample(2) }
        \cup { [ZeroXetraEnLightHitQuoteRequest EXCEPT !.requestHeaderComp = one] : one \in CheckedRequestHeaderComp45 }
        \cup { [ZeroXetraEnLightHitQuoteRequest EXCEPT !.quoteId = one] : one \in Sample(8) }
        \cup { [ZeroXetraEnLightHitQuoteRequest EXCEPT !.orderQty = one] : one \in Sample(8) }
        \cup { [ZeroXetraEnLightHitQuoteRequest EXCEPT !.price = one] : one \in Sample(8) }
        \cup { [ZeroXetraEnLightHitQuoteRequest EXCEPT !.partyIdClientId = one] : one \in Sample(8) }
        \cup { [ZeroXetraEnLightHitQuoteRequest EXCEPT !.partyIdInvestmentDecisionMaker = one] : one \in Sample(8) }
        \cup { [ZeroXetraEnLightHitQuoteRequest EXCEPT !.executingTrader = one] : one \in Sample(8) }
        \cup { [ZeroXetraEnLightHitQuoteRequest EXCEPT !.marketSegmentId = one] : one \in Sample(4) }
        \cup { [ZeroXetraEnLightHitQuoteRequest EXCEPT !.negotiationId = one] : one \in Sample(4) }
        \cup { [ZeroXetraEnLightHitQuoteRequest EXCEPT !.side = one] : one \in Sample(1) }
        \cup { [ZeroXetraEnLightHitQuoteRequest EXCEPT !.valueCheckTypeQuantity = one] : one \in Sample(1) }
        \cup { [ZeroXetraEnLightHitQuoteRequest EXCEPT !.valueCheckTypeValue = one] : one \in Sample(1) }
        \cup { [ZeroXetraEnLightHitQuoteRequest EXCEPT !.tradingCapacity = one] : one \in Sample(1) }
        \cup { [ZeroXetraEnLightHitQuoteRequest EXCEPT !.orderAttributeLiquidityProvision = one] : one \in Sample(1) }
        \cup { [ZeroXetraEnLightHitQuoteRequest EXCEPT !.executingTraderQualifier = one] : one \in Sample(1) }
        \cup { [ZeroXetraEnLightHitQuoteRequest EXCEPT !.allocMethod = one] : one \in Sample(1) }
        \cup { [ZeroXetraEnLightHitQuoteRequest EXCEPT !.partyIdInvestmentDecisionMakerQualifier = one] : one \in Sample(1) }
        \cup { [ZeroXetraEnLightHitQuoteRequest EXCEPT !.orderOrigination = one] : one \in Sample(1) }
        \cup { [ZeroXetraEnLightHitQuoteRequest EXCEPT !.partyExecutingFirm = one] : one \in Sample(5) }
        \cup { [ZeroXetraEnLightHitQuoteRequest EXCEPT !.partyExecutingTrader = one] : one \in Sample(6) }
        \cup { [ZeroXetraEnLightHitQuoteRequest EXCEPT !.firmTradeId = one] : one \in Sample(20) }
        \cup { [ZeroXetraEnLightHitQuoteRequest EXCEPT !.freeText1 = one] : one \in Sample(12) }
        \cup { [ZeroXetraEnLightHitQuoteRequest EXCEPT !.freeText2 = one] : one \in Sample(12) }
        \cup { [ZeroXetraEnLightHitQuoteRequest EXCEPT !.freeText4 = one] : one \in Sample(16) }

(***************************************************************************)
(* Request Header Comp: 8 bytes                                            *)
(***************************************************************************)

RequestHeaderComp46 ==
    [ msgSeqNum   : Sample(4),
      senderSubId : Sample(4) ]

EncodeRequestHeaderComp46(message) ==
    message.msgSeqNum
        \o message.senderSubId

DecodeRequestHeaderComp46(bytes) ==
    LET msgSeqNum == ReadBytes(bytes, 4) IN IF ~msgSeqNum.ok THEN Fail ELSE
    LET senderSubId == ReadBytes(msgSeqNum.rest, 4) IN IF ~senderSubId.ok THEN Fail ELSE
    Ok([ msgSeqNum   |-> msgSeqNum.value,
         senderSubId |-> senderSubId.value ], senderSubId.rest)

ZeroRequestHeaderComp46 ==
    [ msgSeqNum   |-> [i \in 1 .. 4 |-> 0],
      senderSubId |-> [i \in 1 .. 4 |-> 0] ]

(* Request Header Comp at zero, then each field in turn at the values it is checked at *)
CheckedRequestHeaderComp46 ==
    { ZeroRequestHeaderComp46 }
        \cup { [ZeroRequestHeaderComp46 EXCEPT !.msgSeqNum = one] : one \in Sample(4) }
        \cup { [ZeroRequestHeaderComp46 EXCEPT !.senderSubId = one] : one \in Sample(4) }

(***************************************************************************)
(* Xetra En Light Target Parties Comp: 16 bytes                            *)
(***************************************************************************)

XetraEnLightTargetPartiesComp ==
    [ targetPartyIdExecutingTrader : Sample(4),
      targetPartyExecutingFirm     : Sample(5),
      targetPartyExecutingTrader   : Sample(6),
      pad1                         : Sample(1) ]

EncodeXetraEnLightTargetPartiesComp(message) ==
    message.targetPartyIdExecutingTrader
        \o message.targetPartyExecutingFirm
        \o message.targetPartyExecutingTrader
        \o message.pad1

DecodeXetraEnLightTargetPartiesComp(bytes) ==
    LET targetPartyIdExecutingTrader == ReadBytes(bytes, 4) IN IF ~targetPartyIdExecutingTrader.ok THEN Fail ELSE
    LET targetPartyExecutingFirm == ReadBytes(targetPartyIdExecutingTrader.rest, 5) IN IF ~targetPartyExecutingFirm.ok THEN Fail ELSE
    LET targetPartyExecutingTrader == ReadBytes(targetPartyExecutingFirm.rest, 6) IN IF ~targetPartyExecutingTrader.ok THEN Fail ELSE
    LET pad1 == ReadBytes(targetPartyExecutingTrader.rest, 1) IN IF ~pad1.ok THEN Fail ELSE
    Ok([ targetPartyIdExecutingTrader |-> targetPartyIdExecutingTrader.value,
         targetPartyExecutingFirm     |-> targetPartyExecutingFirm.value,
         targetPartyExecutingTrader   |-> targetPartyExecutingTrader.value,
         pad1                         |-> pad1.value ], pad1.rest)

ZeroXetraEnLightTargetPartiesComp ==
    [ targetPartyIdExecutingTrader |-> [i \in 1 .. 4 |-> 0],
      targetPartyExecutingFirm     |-> [i \in 1 .. 5 |-> 0],
      targetPartyExecutingTrader   |-> [i \in 1 .. 6 |-> 0],
      pad1                         |-> [i \in 1 .. 1 |-> 0] ]

(* Xetra En Light Target Parties Comp at zero, then each field in turn at the values it is checked at *)
CheckedXetraEnLightTargetPartiesComp ==
    { ZeroXetraEnLightTargetPartiesComp }
        \cup { [ZeroXetraEnLightTargetPartiesComp EXCEPT !.targetPartyIdExecutingTrader = one] : one \in Sample(4) }
        \cup { [ZeroXetraEnLightTargetPartiesComp EXCEPT !.targetPartyExecutingFirm = one] : one \in Sample(5) }
        \cup { [ZeroXetraEnLightTargetPartiesComp EXCEPT !.targetPartyExecutingTrader = one] : one \in Sample(6) }
        \cup { [ZeroXetraEnLightTargetPartiesComp EXCEPT !.pad1 = one] : one \in Sample(1) }

(* A run of Xetra En Light Target Parties Comp, written one after another *)
RECURSIVE EncodeXetraEnLightTargetPartiesCompList(_)
EncodeXetraEnLightTargetPartiesCompList(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeXetraEnLightTargetPartiesComp(Head(messages)) \o EncodeXetraEnLightTargetPartiesCompList(Tail(messages))

(* As many Xetra En Light Target Parties Comp as the field that counts them says *)
RECURSIVE ReadXetraEnLightTargetPartiesCompList(_, _)
ReadXetraEnLightTargetPartiesCompList(bytes, count) ==
    IF count = 0
    THEN Ok(<< >>, bytes)
    ELSE LET one == DecodeXetraEnLightTargetPartiesComp(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadXetraEnLightTargetPartiesCompList(one.rest, count - 1)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Xetra En Light Target Parties Comp of each kind, for the lists that carry them *)
OneXetraEnLightTargetPartiesComp == { ZeroXetraEnLightTargetPartiesComp }

(***************************************************************************)
(* Xetra En Light Open Negotiation Request                                 *)
(***************************************************************************)

XetraEnLightOpenNegotiationRequest ==
    [ networkMsgId                            : Sample(8),
      pad2                                    : Sample(2),
      requestHeaderComp                       : RequestHeaderComp46,
      securityId                              : Sample(8),
      bidPx                                   : Sample(8),
      offerPx                                 : Sample(8),
      orderQty                                : Sample(8),
      validUntilTime                          : Sample(8),
      autoExecLimitPrice                      : Sample(8),
      partyIdClientId                         : Sample(8),
      partyIdInvestmentDecisionMaker          : Sample(8),
      executingTrader                         : Sample(8),
      marketSegmentId                         : Sample(4),
      settlDate                               : Sample(4),
      autoExecExposureDuration                : Sample(4),
      autoExecReferencePriceOffset            : Sample(4),
      autoExecMinNoOfQuotes                   : Sample(4),
      numberOfRespDisclosureInstruction       : Sample(1),
      side                                    : Sample(1),
      valueCheckTypeValue                     : Sample(1),
      valueCheckTypeQuantity                  : Sample(1),
      respondentType                          : Sample(1),
      bidPxIsLocked                           : Sample(1),
      offerPxIsLocked                         : Sample(1),
      sideIsLocked                            : Sample(1),
      tradingCapacity                         : Sample(1),
      autoExecType                            : Sample(1),
      sideDisclosureInstruction               : Sample(1),
      orderAttributeLiquidityProvision        : Sample(1),
      executingTraderQualifier                : Sample(1),
      partyIdInvestmentDecisionMakerQualifier : Sample(1),
      orderOrigination                        : Sample(1),
      quoteCondition                          : Sample(1),
      partyExecutingFirm                      : Sample(5),
      partyExecutingTrader                    : Sample(6),
      freeText5                               : Sample(132),
      quoteReqId                              : Sample(20),
      freeText1                               : Sample(12),
      freeText2                               : Sample(12),
      freeText4                               : Sample(16),
      xetraEnLightTargetPartiesComp           : SampleLists(OneXetraEnLightTargetPartiesComp) ]

EncodeXetraEnLightOpenNegotiationRequest(message) ==
    message.networkMsgId
        \o message.pad2
        \o EncodeRequestHeaderComp46(message.requestHeaderComp)
        \o message.securityId
        \o message.bidPx
        \o message.offerPx
        \o message.orderQty
        \o message.validUntilTime
        \o message.autoExecLimitPrice
        \o message.partyIdClientId
        \o message.partyIdInvestmentDecisionMaker
        \o message.executingTrader
        \o message.marketSegmentId
        \o message.settlDate
        \o message.autoExecExposureDuration
        \o message.autoExecReferencePriceOffset
        \o message.autoExecMinNoOfQuotes
        \o EncodeUIntBE(Len(message.xetraEnLightTargetPartiesComp), 1)
        \o message.numberOfRespDisclosureInstruction
        \o message.side
        \o message.valueCheckTypeValue
        \o message.valueCheckTypeQuantity
        \o message.respondentType
        \o message.bidPxIsLocked
        \o message.offerPxIsLocked
        \o message.sideIsLocked
        \o message.tradingCapacity
        \o message.autoExecType
        \o message.sideDisclosureInstruction
        \o message.orderAttributeLiquidityProvision
        \o message.executingTraderQualifier
        \o message.partyIdInvestmentDecisionMakerQualifier
        \o message.orderOrigination
        \o message.quoteCondition
        \o message.partyExecutingFirm
        \o message.partyExecutingTrader
        \o message.freeText5
        \o message.quoteReqId
        \o message.freeText1
        \o message.freeText2
        \o message.freeText4
        \o EncodeXetraEnLightTargetPartiesCompList(message.xetraEnLightTargetPartiesComp)

DecodeXetraEnLightOpenNegotiationRequest(bytes) ==
    LET networkMsgId == ReadBytes(bytes, 8) IN IF ~networkMsgId.ok THEN Fail ELSE
    LET pad2 == ReadBytes(networkMsgId.rest, 2) IN IF ~pad2.ok THEN Fail ELSE
    LET requestHeaderComp == DecodeRequestHeaderComp46(pad2.rest) IN IF ~requestHeaderComp.ok THEN Fail ELSE
    LET securityId == ReadBytes(requestHeaderComp.rest, 8) IN IF ~securityId.ok THEN Fail ELSE
    LET bidPx == ReadBytes(securityId.rest, 8) IN IF ~bidPx.ok THEN Fail ELSE
    LET offerPx == ReadBytes(bidPx.rest, 8) IN IF ~offerPx.ok THEN Fail ELSE
    LET orderQty == ReadBytes(offerPx.rest, 8) IN IF ~orderQty.ok THEN Fail ELSE
    LET validUntilTime == ReadBytes(orderQty.rest, 8) IN IF ~validUntilTime.ok THEN Fail ELSE
    LET autoExecLimitPrice == ReadBytes(validUntilTime.rest, 8) IN IF ~autoExecLimitPrice.ok THEN Fail ELSE
    LET partyIdClientId == ReadBytes(autoExecLimitPrice.rest, 8) IN IF ~partyIdClientId.ok THEN Fail ELSE
    LET partyIdInvestmentDecisionMaker == ReadBytes(partyIdClientId.rest, 8) IN IF ~partyIdInvestmentDecisionMaker.ok THEN Fail ELSE
    LET executingTrader == ReadBytes(partyIdInvestmentDecisionMaker.rest, 8) IN IF ~executingTrader.ok THEN Fail ELSE
    LET marketSegmentId == ReadBytes(executingTrader.rest, 4) IN IF ~marketSegmentId.ok THEN Fail ELSE
    LET settlDate == ReadBytes(marketSegmentId.rest, 4) IN IF ~settlDate.ok THEN Fail ELSE
    LET autoExecExposureDuration == ReadBytes(settlDate.rest, 4) IN IF ~autoExecExposureDuration.ok THEN Fail ELSE
    LET autoExecReferencePriceOffset == ReadBytes(autoExecExposureDuration.rest, 4) IN IF ~autoExecReferencePriceOffset.ok THEN Fail ELSE
    LET autoExecMinNoOfQuotes == ReadBytes(autoExecReferencePriceOffset.rest, 4) IN IF ~autoExecMinNoOfQuotes.ok THEN Fail ELSE
    LET noTargetPartyIDs == ReadUIntBE(autoExecMinNoOfQuotes.rest, 1) IN IF ~noTargetPartyIDs.ok THEN Fail ELSE
    LET numberOfRespDisclosureInstruction == ReadBytes(noTargetPartyIDs.rest, 1) IN IF ~numberOfRespDisclosureInstruction.ok THEN Fail ELSE
    LET side == ReadBytes(numberOfRespDisclosureInstruction.rest, 1) IN IF ~side.ok THEN Fail ELSE
    LET valueCheckTypeValue == ReadBytes(side.rest, 1) IN IF ~valueCheckTypeValue.ok THEN Fail ELSE
    LET valueCheckTypeQuantity == ReadBytes(valueCheckTypeValue.rest, 1) IN IF ~valueCheckTypeQuantity.ok THEN Fail ELSE
    LET respondentType == ReadBytes(valueCheckTypeQuantity.rest, 1) IN IF ~respondentType.ok THEN Fail ELSE
    LET bidPxIsLocked == ReadBytes(respondentType.rest, 1) IN IF ~bidPxIsLocked.ok THEN Fail ELSE
    LET offerPxIsLocked == ReadBytes(bidPxIsLocked.rest, 1) IN IF ~offerPxIsLocked.ok THEN Fail ELSE
    LET sideIsLocked == ReadBytes(offerPxIsLocked.rest, 1) IN IF ~sideIsLocked.ok THEN Fail ELSE
    LET tradingCapacity == ReadBytes(sideIsLocked.rest, 1) IN IF ~tradingCapacity.ok THEN Fail ELSE
    LET autoExecType == ReadBytes(tradingCapacity.rest, 1) IN IF ~autoExecType.ok THEN Fail ELSE
    LET sideDisclosureInstruction == ReadBytes(autoExecType.rest, 1) IN IF ~sideDisclosureInstruction.ok THEN Fail ELSE
    LET orderAttributeLiquidityProvision == ReadBytes(sideDisclosureInstruction.rest, 1) IN IF ~orderAttributeLiquidityProvision.ok THEN Fail ELSE
    LET executingTraderQualifier == ReadBytes(orderAttributeLiquidityProvision.rest, 1) IN IF ~executingTraderQualifier.ok THEN Fail ELSE
    LET partyIdInvestmentDecisionMakerQualifier == ReadBytes(executingTraderQualifier.rest, 1) IN IF ~partyIdInvestmentDecisionMakerQualifier.ok THEN Fail ELSE
    LET orderOrigination == ReadBytes(partyIdInvestmentDecisionMakerQualifier.rest, 1) IN IF ~orderOrigination.ok THEN Fail ELSE
    LET quoteCondition == ReadBytes(orderOrigination.rest, 1) IN IF ~quoteCondition.ok THEN Fail ELSE
    LET partyExecutingFirm == ReadBytes(quoteCondition.rest, 5) IN IF ~partyExecutingFirm.ok THEN Fail ELSE
    LET partyExecutingTrader == ReadBytes(partyExecutingFirm.rest, 6) IN IF ~partyExecutingTrader.ok THEN Fail ELSE
    LET freeText5 == ReadBytes(partyExecutingTrader.rest, 132) IN IF ~freeText5.ok THEN Fail ELSE
    LET quoteReqId == ReadBytes(freeText5.rest, 20) IN IF ~quoteReqId.ok THEN Fail ELSE
    LET freeText1 == ReadBytes(quoteReqId.rest, 12) IN IF ~freeText1.ok THEN Fail ELSE
    LET freeText2 == ReadBytes(freeText1.rest, 12) IN IF ~freeText2.ok THEN Fail ELSE
    LET freeText4 == ReadBytes(freeText2.rest, 16) IN IF ~freeText4.ok THEN Fail ELSE
    LET xetraEnLightTargetPartiesComp == ReadXetraEnLightTargetPartiesCompList(freeText4.rest, noTargetPartyIDs.value) IN IF ~xetraEnLightTargetPartiesComp.ok THEN Fail ELSE
    Ok([ networkMsgId                            |-> networkMsgId.value,
         pad2                                    |-> pad2.value,
         requestHeaderComp                       |-> requestHeaderComp.value,
         securityId                              |-> securityId.value,
         bidPx                                   |-> bidPx.value,
         offerPx                                 |-> offerPx.value,
         orderQty                                |-> orderQty.value,
         validUntilTime                          |-> validUntilTime.value,
         autoExecLimitPrice                      |-> autoExecLimitPrice.value,
         partyIdClientId                         |-> partyIdClientId.value,
         partyIdInvestmentDecisionMaker          |-> partyIdInvestmentDecisionMaker.value,
         executingTrader                         |-> executingTrader.value,
         marketSegmentId                         |-> marketSegmentId.value,
         settlDate                               |-> settlDate.value,
         autoExecExposureDuration                |-> autoExecExposureDuration.value,
         autoExecReferencePriceOffset            |-> autoExecReferencePriceOffset.value,
         autoExecMinNoOfQuotes                   |-> autoExecMinNoOfQuotes.value,
         numberOfRespDisclosureInstruction       |-> numberOfRespDisclosureInstruction.value,
         side                                    |-> side.value,
         valueCheckTypeValue                     |-> valueCheckTypeValue.value,
         valueCheckTypeQuantity                  |-> valueCheckTypeQuantity.value,
         respondentType                          |-> respondentType.value,
         bidPxIsLocked                           |-> bidPxIsLocked.value,
         offerPxIsLocked                         |-> offerPxIsLocked.value,
         sideIsLocked                            |-> sideIsLocked.value,
         tradingCapacity                         |-> tradingCapacity.value,
         autoExecType                            |-> autoExecType.value,
         sideDisclosureInstruction               |-> sideDisclosureInstruction.value,
         orderAttributeLiquidityProvision        |-> orderAttributeLiquidityProvision.value,
         executingTraderQualifier                |-> executingTraderQualifier.value,
         partyIdInvestmentDecisionMakerQualifier |-> partyIdInvestmentDecisionMakerQualifier.value,
         orderOrigination                        |-> orderOrigination.value,
         quoteCondition                          |-> quoteCondition.value,
         partyExecutingFirm                      |-> partyExecutingFirm.value,
         partyExecutingTrader                    |-> partyExecutingTrader.value,
         freeText5                               |-> freeText5.value,
         quoteReqId                              |-> quoteReqId.value,
         freeText1                               |-> freeText1.value,
         freeText2                               |-> freeText2.value,
         freeText4                               |-> freeText4.value,
         xetraEnLightTargetPartiesComp           |-> xetraEnLightTargetPartiesComp.value ], xetraEnLightTargetPartiesComp.rest)

ZeroXetraEnLightOpenNegotiationRequest ==
    [ networkMsgId                            |-> [i \in 1 .. 8 |-> 0],
      pad2                                    |-> [i \in 1 .. 2 |-> 0],
      requestHeaderComp                       |-> ZeroRequestHeaderComp46,
      securityId                              |-> [i \in 1 .. 8 |-> 0],
      bidPx                                   |-> [i \in 1 .. 8 |-> 0],
      offerPx                                 |-> [i \in 1 .. 8 |-> 0],
      orderQty                                |-> [i \in 1 .. 8 |-> 0],
      validUntilTime                          |-> [i \in 1 .. 8 |-> 0],
      autoExecLimitPrice                      |-> [i \in 1 .. 8 |-> 0],
      partyIdClientId                         |-> [i \in 1 .. 8 |-> 0],
      partyIdInvestmentDecisionMaker          |-> [i \in 1 .. 8 |-> 0],
      executingTrader                         |-> [i \in 1 .. 8 |-> 0],
      marketSegmentId                         |-> [i \in 1 .. 4 |-> 0],
      settlDate                               |-> [i \in 1 .. 4 |-> 0],
      autoExecExposureDuration                |-> [i \in 1 .. 4 |-> 0],
      autoExecReferencePriceOffset            |-> [i \in 1 .. 4 |-> 0],
      autoExecMinNoOfQuotes                   |-> [i \in 1 .. 4 |-> 0],
      numberOfRespDisclosureInstruction       |-> [i \in 1 .. 1 |-> 0],
      side                                    |-> [i \in 1 .. 1 |-> 0],
      valueCheckTypeValue                     |-> [i \in 1 .. 1 |-> 0],
      valueCheckTypeQuantity                  |-> [i \in 1 .. 1 |-> 0],
      respondentType                          |-> [i \in 1 .. 1 |-> 0],
      bidPxIsLocked                           |-> [i \in 1 .. 1 |-> 0],
      offerPxIsLocked                         |-> [i \in 1 .. 1 |-> 0],
      sideIsLocked                            |-> [i \in 1 .. 1 |-> 0],
      tradingCapacity                         |-> [i \in 1 .. 1 |-> 0],
      autoExecType                            |-> [i \in 1 .. 1 |-> 0],
      sideDisclosureInstruction               |-> [i \in 1 .. 1 |-> 0],
      orderAttributeLiquidityProvision        |-> [i \in 1 .. 1 |-> 0],
      executingTraderQualifier                |-> [i \in 1 .. 1 |-> 0],
      partyIdInvestmentDecisionMakerQualifier |-> [i \in 1 .. 1 |-> 0],
      orderOrigination                        |-> [i \in 1 .. 1 |-> 0],
      quoteCondition                          |-> [i \in 1 .. 1 |-> 0],
      partyExecutingFirm                      |-> [i \in 1 .. 5 |-> 0],
      partyExecutingTrader                    |-> [i \in 1 .. 6 |-> 0],
      freeText5                               |-> [i \in 1 .. 132 |-> 0],
      quoteReqId                              |-> [i \in 1 .. 20 |-> 0],
      freeText1                               |-> [i \in 1 .. 12 |-> 0],
      freeText2                               |-> [i \in 1 .. 12 |-> 0],
      freeText4                               |-> [i \in 1 .. 16 |-> 0],
      xetraEnLightTargetPartiesComp           |-> << >> ]

(* Xetra En Light Open Negotiation Request at zero, then each field in turn at the values it is checked at *)
CheckedXetraEnLightOpenNegotiationRequest ==
    { ZeroXetraEnLightOpenNegotiationRequest }
        \cup { [ZeroXetraEnLightOpenNegotiationRequest EXCEPT !.networkMsgId = one] : one \in Sample(8) }
        \cup { [ZeroXetraEnLightOpenNegotiationRequest EXCEPT !.pad2 = one] : one \in Sample(2) }
        \cup { [ZeroXetraEnLightOpenNegotiationRequest EXCEPT !.requestHeaderComp = one] : one \in CheckedRequestHeaderComp46 }
        \cup { [ZeroXetraEnLightOpenNegotiationRequest EXCEPT !.securityId = one] : one \in Sample(8) }
        \cup { [ZeroXetraEnLightOpenNegotiationRequest EXCEPT !.bidPx = one] : one \in Sample(8) }
        \cup { [ZeroXetraEnLightOpenNegotiationRequest EXCEPT !.offerPx = one] : one \in Sample(8) }
        \cup { [ZeroXetraEnLightOpenNegotiationRequest EXCEPT !.orderQty = one] : one \in Sample(8) }
        \cup { [ZeroXetraEnLightOpenNegotiationRequest EXCEPT !.validUntilTime = one] : one \in Sample(8) }
        \cup { [ZeroXetraEnLightOpenNegotiationRequest EXCEPT !.autoExecLimitPrice = one] : one \in Sample(8) }
        \cup { [ZeroXetraEnLightOpenNegotiationRequest EXCEPT !.partyIdClientId = one] : one \in Sample(8) }
        \cup { [ZeroXetraEnLightOpenNegotiationRequest EXCEPT !.partyIdInvestmentDecisionMaker = one] : one \in Sample(8) }
        \cup { [ZeroXetraEnLightOpenNegotiationRequest EXCEPT !.executingTrader = one] : one \in Sample(8) }
        \cup { [ZeroXetraEnLightOpenNegotiationRequest EXCEPT !.marketSegmentId = one] : one \in Sample(4) }
        \cup { [ZeroXetraEnLightOpenNegotiationRequest EXCEPT !.settlDate = one] : one \in Sample(4) }
        \cup { [ZeroXetraEnLightOpenNegotiationRequest EXCEPT !.autoExecExposureDuration = one] : one \in Sample(4) }
        \cup { [ZeroXetraEnLightOpenNegotiationRequest EXCEPT !.autoExecReferencePriceOffset = one] : one \in Sample(4) }
        \cup { [ZeroXetraEnLightOpenNegotiationRequest EXCEPT !.autoExecMinNoOfQuotes = one] : one \in Sample(4) }
        \cup { [ZeroXetraEnLightOpenNegotiationRequest EXCEPT !.numberOfRespDisclosureInstruction = one] : one \in Sample(1) }
        \cup { [ZeroXetraEnLightOpenNegotiationRequest EXCEPT !.side = one] : one \in Sample(1) }
        \cup { [ZeroXetraEnLightOpenNegotiationRequest EXCEPT !.valueCheckTypeValue = one] : one \in Sample(1) }
        \cup { [ZeroXetraEnLightOpenNegotiationRequest EXCEPT !.valueCheckTypeQuantity = one] : one \in Sample(1) }
        \cup { [ZeroXetraEnLightOpenNegotiationRequest EXCEPT !.respondentType = one] : one \in Sample(1) }
        \cup { [ZeroXetraEnLightOpenNegotiationRequest EXCEPT !.bidPxIsLocked = one] : one \in Sample(1) }
        \cup { [ZeroXetraEnLightOpenNegotiationRequest EXCEPT !.offerPxIsLocked = one] : one \in Sample(1) }
        \cup { [ZeroXetraEnLightOpenNegotiationRequest EXCEPT !.sideIsLocked = one] : one \in Sample(1) }
        \cup { [ZeroXetraEnLightOpenNegotiationRequest EXCEPT !.tradingCapacity = one] : one \in Sample(1) }
        \cup { [ZeroXetraEnLightOpenNegotiationRequest EXCEPT !.autoExecType = one] : one \in Sample(1) }
        \cup { [ZeroXetraEnLightOpenNegotiationRequest EXCEPT !.sideDisclosureInstruction = one] : one \in Sample(1) }
        \cup { [ZeroXetraEnLightOpenNegotiationRequest EXCEPT !.orderAttributeLiquidityProvision = one] : one \in Sample(1) }
        \cup { [ZeroXetraEnLightOpenNegotiationRequest EXCEPT !.executingTraderQualifier = one] : one \in Sample(1) }
        \cup { [ZeroXetraEnLightOpenNegotiationRequest EXCEPT !.partyIdInvestmentDecisionMakerQualifier = one] : one \in Sample(1) }
        \cup { [ZeroXetraEnLightOpenNegotiationRequest EXCEPT !.orderOrigination = one] : one \in Sample(1) }
        \cup { [ZeroXetraEnLightOpenNegotiationRequest EXCEPT !.quoteCondition = one] : one \in Sample(1) }
        \cup { [ZeroXetraEnLightOpenNegotiationRequest EXCEPT !.partyExecutingFirm = one] : one \in Sample(5) }
        \cup { [ZeroXetraEnLightOpenNegotiationRequest EXCEPT !.partyExecutingTrader = one] : one \in Sample(6) }
        \cup { [ZeroXetraEnLightOpenNegotiationRequest EXCEPT !.freeText5 = one] : one \in Sample(132) }
        \cup { [ZeroXetraEnLightOpenNegotiationRequest EXCEPT !.quoteReqId = one] : one \in Sample(20) }
        \cup { [ZeroXetraEnLightOpenNegotiationRequest EXCEPT !.freeText1 = one] : one \in Sample(12) }
        \cup { [ZeroXetraEnLightOpenNegotiationRequest EXCEPT !.freeText2 = one] : one \in Sample(12) }
        \cup { [ZeroXetraEnLightOpenNegotiationRequest EXCEPT !.freeText4 = one] : one \in Sample(16) }
        \cup { [ZeroXetraEnLightOpenNegotiationRequest EXCEPT !.xetraEnLightTargetPartiesComp = one] : one \in SampleLists(OneXetraEnLightTargetPartiesComp) }

(***************************************************************************)
(* Request Header Comp: 8 bytes                                            *)
(***************************************************************************)

RequestHeaderComp47 ==
    [ msgSeqNum   : Sample(4),
      senderSubId : Sample(4) ]

EncodeRequestHeaderComp47(message) ==
    message.msgSeqNum
        \o message.senderSubId

DecodeRequestHeaderComp47(bytes) ==
    LET msgSeqNum == ReadBytes(bytes, 4) IN IF ~msgSeqNum.ok THEN Fail ELSE
    LET senderSubId == ReadBytes(msgSeqNum.rest, 4) IN IF ~senderSubId.ok THEN Fail ELSE
    Ok([ msgSeqNum   |-> msgSeqNum.value,
         senderSubId |-> senderSubId.value ], senderSubId.rest)

ZeroRequestHeaderComp47 ==
    [ msgSeqNum   |-> [i \in 1 .. 4 |-> 0],
      senderSubId |-> [i \in 1 .. 4 |-> 0] ]

(* Request Header Comp at zero, then each field in turn at the values it is checked at *)
CheckedRequestHeaderComp47 ==
    { ZeroRequestHeaderComp47 }
        \cup { [ZeroRequestHeaderComp47 EXCEPT !.msgSeqNum = one] : one \in Sample(4) }
        \cup { [ZeroRequestHeaderComp47 EXCEPT !.senderSubId = one] : one \in Sample(4) }

(***************************************************************************)
(* Xetra En Light Quote Snapshot Request: 18 bytes                         *)
(***************************************************************************)

XetraEnLightQuoteSnapshotRequest ==
    [ networkMsgId      : Sample(8),
      pad2              : Sample(2),
      requestHeaderComp : RequestHeaderComp47 ]

EncodeXetraEnLightQuoteSnapshotRequest(message) ==
    message.networkMsgId
        \o message.pad2
        \o EncodeRequestHeaderComp47(message.requestHeaderComp)

DecodeXetraEnLightQuoteSnapshotRequest(bytes) ==
    LET networkMsgId == ReadBytes(bytes, 8) IN IF ~networkMsgId.ok THEN Fail ELSE
    LET pad2 == ReadBytes(networkMsgId.rest, 2) IN IF ~pad2.ok THEN Fail ELSE
    LET requestHeaderComp == DecodeRequestHeaderComp47(pad2.rest) IN IF ~requestHeaderComp.ok THEN Fail ELSE
    Ok([ networkMsgId      |-> networkMsgId.value,
         pad2              |-> pad2.value,
         requestHeaderComp |-> requestHeaderComp.value ], requestHeaderComp.rest)

ZeroXetraEnLightQuoteSnapshotRequest ==
    [ networkMsgId      |-> [i \in 1 .. 8 |-> 0],
      pad2              |-> [i \in 1 .. 2 |-> 0],
      requestHeaderComp |-> ZeroRequestHeaderComp47 ]

(* Xetra En Light Quote Snapshot Request at zero, then each field in turn at the values it is checked at *)
CheckedXetraEnLightQuoteSnapshotRequest ==
    { ZeroXetraEnLightQuoteSnapshotRequest }
        \cup { [ZeroXetraEnLightQuoteSnapshotRequest EXCEPT !.networkMsgId = one] : one \in Sample(8) }
        \cup { [ZeroXetraEnLightQuoteSnapshotRequest EXCEPT !.pad2 = one] : one \in Sample(2) }
        \cup { [ZeroXetraEnLightQuoteSnapshotRequest EXCEPT !.requestHeaderComp = one] : one \in CheckedRequestHeaderComp47 }

(***************************************************************************)
(* Request Header Comp: 8 bytes                                            *)
(***************************************************************************)

RequestHeaderComp48 ==
    [ msgSeqNum   : Sample(4),
      senderSubId : Sample(4) ]

EncodeRequestHeaderComp48(message) ==
    message.msgSeqNum
        \o message.senderSubId

DecodeRequestHeaderComp48(bytes) ==
    LET msgSeqNum == ReadBytes(bytes, 4) IN IF ~msgSeqNum.ok THEN Fail ELSE
    LET senderSubId == ReadBytes(msgSeqNum.rest, 4) IN IF ~senderSubId.ok THEN Fail ELSE
    Ok([ msgSeqNum   |-> msgSeqNum.value,
         senderSubId |-> senderSubId.value ], senderSubId.rest)

ZeroRequestHeaderComp48 ==
    [ msgSeqNum   |-> [i \in 1 .. 4 |-> 0],
      senderSubId |-> [i \in 1 .. 4 |-> 0] ]

(* Request Header Comp at zero, then each field in turn at the values it is checked at *)
CheckedRequestHeaderComp48 ==
    { ZeroRequestHeaderComp48 }
        \cup { [ZeroRequestHeaderComp48 EXCEPT !.msgSeqNum = one] : one \in Sample(4) }
        \cup { [ZeroRequestHeaderComp48 EXCEPT !.senderSubId = one] : one \in Sample(4) }

(***************************************************************************)
(* Xetra En Light Quoting Status Request: 42 bytes                         *)
(***************************************************************************)

XetraEnLightQuotingStatusRequest ==
    [ networkMsgId         : Sample(8),
      pad2                 : Sample(2),
      requestHeaderComp    : RequestHeaderComp48,
      marketSegmentId      : Sample(4),
      negotiationId        : Sample(4),
      quotingStatus        : Sample(1),
      partyExecutingFirm   : Sample(5),
      partyExecutingTrader : Sample(6),
      pad4                 : Sample(4) ]

EncodeXetraEnLightQuotingStatusRequest(message) ==
    message.networkMsgId
        \o message.pad2
        \o EncodeRequestHeaderComp48(message.requestHeaderComp)
        \o message.marketSegmentId
        \o message.negotiationId
        \o message.quotingStatus
        \o message.partyExecutingFirm
        \o message.partyExecutingTrader
        \o message.pad4

DecodeXetraEnLightQuotingStatusRequest(bytes) ==
    LET networkMsgId == ReadBytes(bytes, 8) IN IF ~networkMsgId.ok THEN Fail ELSE
    LET pad2 == ReadBytes(networkMsgId.rest, 2) IN IF ~pad2.ok THEN Fail ELSE
    LET requestHeaderComp == DecodeRequestHeaderComp48(pad2.rest) IN IF ~requestHeaderComp.ok THEN Fail ELSE
    LET marketSegmentId == ReadBytes(requestHeaderComp.rest, 4) IN IF ~marketSegmentId.ok THEN Fail ELSE
    LET negotiationId == ReadBytes(marketSegmentId.rest, 4) IN IF ~negotiationId.ok THEN Fail ELSE
    LET quotingStatus == ReadBytes(negotiationId.rest, 1) IN IF ~quotingStatus.ok THEN Fail ELSE
    LET partyExecutingFirm == ReadBytes(quotingStatus.rest, 5) IN IF ~partyExecutingFirm.ok THEN Fail ELSE
    LET partyExecutingTrader == ReadBytes(partyExecutingFirm.rest, 6) IN IF ~partyExecutingTrader.ok THEN Fail ELSE
    LET pad4 == ReadBytes(partyExecutingTrader.rest, 4) IN IF ~pad4.ok THEN Fail ELSE
    Ok([ networkMsgId         |-> networkMsgId.value,
         pad2                 |-> pad2.value,
         requestHeaderComp    |-> requestHeaderComp.value,
         marketSegmentId      |-> marketSegmentId.value,
         negotiationId        |-> negotiationId.value,
         quotingStatus        |-> quotingStatus.value,
         partyExecutingFirm   |-> partyExecutingFirm.value,
         partyExecutingTrader |-> partyExecutingTrader.value,
         pad4                 |-> pad4.value ], pad4.rest)

ZeroXetraEnLightQuotingStatusRequest ==
    [ networkMsgId         |-> [i \in 1 .. 8 |-> 0],
      pad2                 |-> [i \in 1 .. 2 |-> 0],
      requestHeaderComp    |-> ZeroRequestHeaderComp48,
      marketSegmentId      |-> [i \in 1 .. 4 |-> 0],
      negotiationId        |-> [i \in 1 .. 4 |-> 0],
      quotingStatus        |-> [i \in 1 .. 1 |-> 0],
      partyExecutingFirm   |-> [i \in 1 .. 5 |-> 0],
      partyExecutingTrader |-> [i \in 1 .. 6 |-> 0],
      pad4                 |-> [i \in 1 .. 4 |-> 0] ]

(* Xetra En Light Quoting Status Request at zero, then each field in turn at the values it is checked at *)
CheckedXetraEnLightQuotingStatusRequest ==
    { ZeroXetraEnLightQuotingStatusRequest }
        \cup { [ZeroXetraEnLightQuotingStatusRequest EXCEPT !.networkMsgId = one] : one \in Sample(8) }
        \cup { [ZeroXetraEnLightQuotingStatusRequest EXCEPT !.pad2 = one] : one \in Sample(2) }
        \cup { [ZeroXetraEnLightQuotingStatusRequest EXCEPT !.requestHeaderComp = one] : one \in CheckedRequestHeaderComp48 }
        \cup { [ZeroXetraEnLightQuotingStatusRequest EXCEPT !.marketSegmentId = one] : one \in Sample(4) }
        \cup { [ZeroXetraEnLightQuotingStatusRequest EXCEPT !.negotiationId = one] : one \in Sample(4) }
        \cup { [ZeroXetraEnLightQuotingStatusRequest EXCEPT !.quotingStatus = one] : one \in Sample(1) }
        \cup { [ZeroXetraEnLightQuotingStatusRequest EXCEPT !.partyExecutingFirm = one] : one \in Sample(5) }
        \cup { [ZeroXetraEnLightQuotingStatusRequest EXCEPT !.partyExecutingTrader = one] : one \in Sample(6) }
        \cup { [ZeroXetraEnLightQuotingStatusRequest EXCEPT !.pad4 = one] : one \in Sample(4) }

(***************************************************************************)
(* Request Header Comp: 8 bytes                                            *)
(***************************************************************************)

RequestHeaderComp49 ==
    [ msgSeqNum   : Sample(4),
      senderSubId : Sample(4) ]

EncodeRequestHeaderComp49(message) ==
    message.msgSeqNum
        \o message.senderSubId

DecodeRequestHeaderComp49(bytes) ==
    LET msgSeqNum == ReadBytes(bytes, 4) IN IF ~msgSeqNum.ok THEN Fail ELSE
    LET senderSubId == ReadBytes(msgSeqNum.rest, 4) IN IF ~senderSubId.ok THEN Fail ELSE
    Ok([ msgSeqNum   |-> msgSeqNum.value,
         senderSubId |-> senderSubId.value ], senderSubId.rest)

ZeroRequestHeaderComp49 ==
    [ msgSeqNum   |-> [i \in 1 .. 4 |-> 0],
      senderSubId |-> [i \in 1 .. 4 |-> 0] ]

(* Request Header Comp at zero, then each field in turn at the values it is checked at *)
CheckedRequestHeaderComp49 ==
    { ZeroRequestHeaderComp49 }
        \cup { [ZeroRequestHeaderComp49 EXCEPT !.msgSeqNum = one] : one \in Sample(4) }
        \cup { [ZeroRequestHeaderComp49 EXCEPT !.senderSubId = one] : one \in Sample(4) }

(***************************************************************************)
(* Xetra En Light Target Parties Comp: 16 bytes                            *)
(***************************************************************************)

XetraEnLightTargetPartiesComp2 ==
    [ targetPartyIdExecutingTrader : Sample(4),
      targetPartyExecutingFirm     : Sample(5),
      targetPartyExecutingTrader   : Sample(6),
      pad1                         : Sample(1) ]

EncodeXetraEnLightTargetPartiesComp2(message) ==
    message.targetPartyIdExecutingTrader
        \o message.targetPartyExecutingFirm
        \o message.targetPartyExecutingTrader
        \o message.pad1

DecodeXetraEnLightTargetPartiesComp2(bytes) ==
    LET targetPartyIdExecutingTrader == ReadBytes(bytes, 4) IN IF ~targetPartyIdExecutingTrader.ok THEN Fail ELSE
    LET targetPartyExecutingFirm == ReadBytes(targetPartyIdExecutingTrader.rest, 5) IN IF ~targetPartyExecutingFirm.ok THEN Fail ELSE
    LET targetPartyExecutingTrader == ReadBytes(targetPartyExecutingFirm.rest, 6) IN IF ~targetPartyExecutingTrader.ok THEN Fail ELSE
    LET pad1 == ReadBytes(targetPartyExecutingTrader.rest, 1) IN IF ~pad1.ok THEN Fail ELSE
    Ok([ targetPartyIdExecutingTrader |-> targetPartyIdExecutingTrader.value,
         targetPartyExecutingFirm     |-> targetPartyExecutingFirm.value,
         targetPartyExecutingTrader   |-> targetPartyExecutingTrader.value,
         pad1                         |-> pad1.value ], pad1.rest)

ZeroXetraEnLightTargetPartiesComp2 ==
    [ targetPartyIdExecutingTrader |-> [i \in 1 .. 4 |-> 0],
      targetPartyExecutingFirm     |-> [i \in 1 .. 5 |-> 0],
      targetPartyExecutingTrader   |-> [i \in 1 .. 6 |-> 0],
      pad1                         |-> [i \in 1 .. 1 |-> 0] ]

(* Xetra En Light Target Parties Comp at zero, then each field in turn at the values it is checked at *)
CheckedXetraEnLightTargetPartiesComp2 ==
    { ZeroXetraEnLightTargetPartiesComp2 }
        \cup { [ZeroXetraEnLightTargetPartiesComp2 EXCEPT !.targetPartyIdExecutingTrader = one] : one \in Sample(4) }
        \cup { [ZeroXetraEnLightTargetPartiesComp2 EXCEPT !.targetPartyExecutingFirm = one] : one \in Sample(5) }
        \cup { [ZeroXetraEnLightTargetPartiesComp2 EXCEPT !.targetPartyExecutingTrader = one] : one \in Sample(6) }
        \cup { [ZeroXetraEnLightTargetPartiesComp2 EXCEPT !.pad1 = one] : one \in Sample(1) }

(* A run of Xetra En Light Target Parties Comp, written one after another *)
RECURSIVE EncodeXetraEnLightTargetPartiesComp2List(_)
EncodeXetraEnLightTargetPartiesComp2List(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeXetraEnLightTargetPartiesComp2(Head(messages)) \o EncodeXetraEnLightTargetPartiesComp2List(Tail(messages))

(* As many Xetra En Light Target Parties Comp as the field that counts them says *)
RECURSIVE ReadXetraEnLightTargetPartiesComp2List(_, _)
ReadXetraEnLightTargetPartiesComp2List(bytes, count) ==
    IF count = 0
    THEN Ok(<< >>, bytes)
    ELSE LET one == DecodeXetraEnLightTargetPartiesComp2(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadXetraEnLightTargetPartiesComp2List(one.rest, count - 1)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Xetra En Light Target Parties Comp of each kind, for the lists that carry them *)
OneXetraEnLightTargetPartiesComp2 == { ZeroXetraEnLightTargetPartiesComp2 }

(***************************************************************************)
(* Xetra En Light Update Negotiation Request                               *)
(***************************************************************************)

XetraEnLightUpdateNegotiationRequest ==
    [ networkMsgId                            : Sample(8),
      pad2                                    : Sample(2),
      requestHeaderComp                       : RequestHeaderComp49,
      bidPx                                   : Sample(8),
      offerPx                                 : Sample(8),
      orderQty                                : Sample(8),
      partyIdClientId                         : Sample(8),
      partyIdInvestmentDecisionMaker          : Sample(8),
      executingTrader                         : Sample(8),
      autoExecLimitPrice                      : Sample(8),
      autoExecReferencePriceOffset            : Sample(4),
      marketSegmentId                         : Sample(4),
      negotiationId                           : Sample(4),
      settlDate                               : Sample(4),
      autoExecExposureDuration                : Sample(4),
      autoExecMinNoOfQuotes                   : Sample(4),
      numberOfRespDisclosureInstruction       : Sample(1),
      side                                    : Sample(1),
      valueCheckTypeValue                     : Sample(1),
      valueCheckTypeQuantity                  : Sample(1),
      respondentType                          : Sample(1),
      tradingCapacity                         : Sample(1),
      autoExecType                            : Sample(1),
      sideDisclosureInstruction               : Sample(1),
      orderAttributeLiquidityProvision        : Sample(1),
      executingTraderQualifier                : Sample(1),
      partyIdInvestmentDecisionMakerQualifier : Sample(1),
      orderOrigination                        : Sample(1),
      quoteCondition                          : Sample(1),
      partyExecutingFirm                      : Sample(5),
      partyExecutingTrader                    : Sample(6),
      freeText1                               : Sample(12),
      freeText2                               : Sample(12),
      freeText4                               : Sample(16),
      freeText5                               : Sample(132),
      pad3                                    : Sample(3),
      xetraEnLightTargetPartiesComp           : SampleLists(OneXetraEnLightTargetPartiesComp2) ]

EncodeXetraEnLightUpdateNegotiationRequest(message) ==
    message.networkMsgId
        \o message.pad2
        \o EncodeRequestHeaderComp49(message.requestHeaderComp)
        \o message.bidPx
        \o message.offerPx
        \o message.orderQty
        \o message.partyIdClientId
        \o message.partyIdInvestmentDecisionMaker
        \o message.executingTrader
        \o message.autoExecLimitPrice
        \o message.autoExecReferencePriceOffset
        \o message.marketSegmentId
        \o message.negotiationId
        \o message.settlDate
        \o message.autoExecExposureDuration
        \o message.autoExecMinNoOfQuotes
        \o EncodeUIntBE(Len(message.xetraEnLightTargetPartiesComp), 1)
        \o message.numberOfRespDisclosureInstruction
        \o message.side
        \o message.valueCheckTypeValue
        \o message.valueCheckTypeQuantity
        \o message.respondentType
        \o message.tradingCapacity
        \o message.autoExecType
        \o message.sideDisclosureInstruction
        \o message.orderAttributeLiquidityProvision
        \o message.executingTraderQualifier
        \o message.partyIdInvestmentDecisionMakerQualifier
        \o message.orderOrigination
        \o message.quoteCondition
        \o message.partyExecutingFirm
        \o message.partyExecutingTrader
        \o message.freeText1
        \o message.freeText2
        \o message.freeText4
        \o message.freeText5
        \o message.pad3
        \o EncodeXetraEnLightTargetPartiesComp2List(message.xetraEnLightTargetPartiesComp)

DecodeXetraEnLightUpdateNegotiationRequest(bytes) ==
    LET networkMsgId == ReadBytes(bytes, 8) IN IF ~networkMsgId.ok THEN Fail ELSE
    LET pad2 == ReadBytes(networkMsgId.rest, 2) IN IF ~pad2.ok THEN Fail ELSE
    LET requestHeaderComp == DecodeRequestHeaderComp49(pad2.rest) IN IF ~requestHeaderComp.ok THEN Fail ELSE
    LET bidPx == ReadBytes(requestHeaderComp.rest, 8) IN IF ~bidPx.ok THEN Fail ELSE
    LET offerPx == ReadBytes(bidPx.rest, 8) IN IF ~offerPx.ok THEN Fail ELSE
    LET orderQty == ReadBytes(offerPx.rest, 8) IN IF ~orderQty.ok THEN Fail ELSE
    LET partyIdClientId == ReadBytes(orderQty.rest, 8) IN IF ~partyIdClientId.ok THEN Fail ELSE
    LET partyIdInvestmentDecisionMaker == ReadBytes(partyIdClientId.rest, 8) IN IF ~partyIdInvestmentDecisionMaker.ok THEN Fail ELSE
    LET executingTrader == ReadBytes(partyIdInvestmentDecisionMaker.rest, 8) IN IF ~executingTrader.ok THEN Fail ELSE
    LET autoExecLimitPrice == ReadBytes(executingTrader.rest, 8) IN IF ~autoExecLimitPrice.ok THEN Fail ELSE
    LET autoExecReferencePriceOffset == ReadBytes(autoExecLimitPrice.rest, 4) IN IF ~autoExecReferencePriceOffset.ok THEN Fail ELSE
    LET marketSegmentId == ReadBytes(autoExecReferencePriceOffset.rest, 4) IN IF ~marketSegmentId.ok THEN Fail ELSE
    LET negotiationId == ReadBytes(marketSegmentId.rest, 4) IN IF ~negotiationId.ok THEN Fail ELSE
    LET settlDate == ReadBytes(negotiationId.rest, 4) IN IF ~settlDate.ok THEN Fail ELSE
    LET autoExecExposureDuration == ReadBytes(settlDate.rest, 4) IN IF ~autoExecExposureDuration.ok THEN Fail ELSE
    LET autoExecMinNoOfQuotes == ReadBytes(autoExecExposureDuration.rest, 4) IN IF ~autoExecMinNoOfQuotes.ok THEN Fail ELSE
    LET noTargetPartyIDs == ReadUIntBE(autoExecMinNoOfQuotes.rest, 1) IN IF ~noTargetPartyIDs.ok THEN Fail ELSE
    LET numberOfRespDisclosureInstruction == ReadBytes(noTargetPartyIDs.rest, 1) IN IF ~numberOfRespDisclosureInstruction.ok THEN Fail ELSE
    LET side == ReadBytes(numberOfRespDisclosureInstruction.rest, 1) IN IF ~side.ok THEN Fail ELSE
    LET valueCheckTypeValue == ReadBytes(side.rest, 1) IN IF ~valueCheckTypeValue.ok THEN Fail ELSE
    LET valueCheckTypeQuantity == ReadBytes(valueCheckTypeValue.rest, 1) IN IF ~valueCheckTypeQuantity.ok THEN Fail ELSE
    LET respondentType == ReadBytes(valueCheckTypeQuantity.rest, 1) IN IF ~respondentType.ok THEN Fail ELSE
    LET tradingCapacity == ReadBytes(respondentType.rest, 1) IN IF ~tradingCapacity.ok THEN Fail ELSE
    LET autoExecType == ReadBytes(tradingCapacity.rest, 1) IN IF ~autoExecType.ok THEN Fail ELSE
    LET sideDisclosureInstruction == ReadBytes(autoExecType.rest, 1) IN IF ~sideDisclosureInstruction.ok THEN Fail ELSE
    LET orderAttributeLiquidityProvision == ReadBytes(sideDisclosureInstruction.rest, 1) IN IF ~orderAttributeLiquidityProvision.ok THEN Fail ELSE
    LET executingTraderQualifier == ReadBytes(orderAttributeLiquidityProvision.rest, 1) IN IF ~executingTraderQualifier.ok THEN Fail ELSE
    LET partyIdInvestmentDecisionMakerQualifier == ReadBytes(executingTraderQualifier.rest, 1) IN IF ~partyIdInvestmentDecisionMakerQualifier.ok THEN Fail ELSE
    LET orderOrigination == ReadBytes(partyIdInvestmentDecisionMakerQualifier.rest, 1) IN IF ~orderOrigination.ok THEN Fail ELSE
    LET quoteCondition == ReadBytes(orderOrigination.rest, 1) IN IF ~quoteCondition.ok THEN Fail ELSE
    LET partyExecutingFirm == ReadBytes(quoteCondition.rest, 5) IN IF ~partyExecutingFirm.ok THEN Fail ELSE
    LET partyExecutingTrader == ReadBytes(partyExecutingFirm.rest, 6) IN IF ~partyExecutingTrader.ok THEN Fail ELSE
    LET freeText1 == ReadBytes(partyExecutingTrader.rest, 12) IN IF ~freeText1.ok THEN Fail ELSE
    LET freeText2 == ReadBytes(freeText1.rest, 12) IN IF ~freeText2.ok THEN Fail ELSE
    LET freeText4 == ReadBytes(freeText2.rest, 16) IN IF ~freeText4.ok THEN Fail ELSE
    LET freeText5 == ReadBytes(freeText4.rest, 132) IN IF ~freeText5.ok THEN Fail ELSE
    LET pad3 == ReadBytes(freeText5.rest, 3) IN IF ~pad3.ok THEN Fail ELSE
    LET xetraEnLightTargetPartiesComp == ReadXetraEnLightTargetPartiesComp2List(pad3.rest, noTargetPartyIDs.value) IN IF ~xetraEnLightTargetPartiesComp.ok THEN Fail ELSE
    Ok([ networkMsgId                            |-> networkMsgId.value,
         pad2                                    |-> pad2.value,
         requestHeaderComp                       |-> requestHeaderComp.value,
         bidPx                                   |-> bidPx.value,
         offerPx                                 |-> offerPx.value,
         orderQty                                |-> orderQty.value,
         partyIdClientId                         |-> partyIdClientId.value,
         partyIdInvestmentDecisionMaker          |-> partyIdInvestmentDecisionMaker.value,
         executingTrader                         |-> executingTrader.value,
         autoExecLimitPrice                      |-> autoExecLimitPrice.value,
         autoExecReferencePriceOffset            |-> autoExecReferencePriceOffset.value,
         marketSegmentId                         |-> marketSegmentId.value,
         negotiationId                           |-> negotiationId.value,
         settlDate                               |-> settlDate.value,
         autoExecExposureDuration                |-> autoExecExposureDuration.value,
         autoExecMinNoOfQuotes                   |-> autoExecMinNoOfQuotes.value,
         numberOfRespDisclosureInstruction       |-> numberOfRespDisclosureInstruction.value,
         side                                    |-> side.value,
         valueCheckTypeValue                     |-> valueCheckTypeValue.value,
         valueCheckTypeQuantity                  |-> valueCheckTypeQuantity.value,
         respondentType                          |-> respondentType.value,
         tradingCapacity                         |-> tradingCapacity.value,
         autoExecType                            |-> autoExecType.value,
         sideDisclosureInstruction               |-> sideDisclosureInstruction.value,
         orderAttributeLiquidityProvision        |-> orderAttributeLiquidityProvision.value,
         executingTraderQualifier                |-> executingTraderQualifier.value,
         partyIdInvestmentDecisionMakerQualifier |-> partyIdInvestmentDecisionMakerQualifier.value,
         orderOrigination                        |-> orderOrigination.value,
         quoteCondition                          |-> quoteCondition.value,
         partyExecutingFirm                      |-> partyExecutingFirm.value,
         partyExecutingTrader                    |-> partyExecutingTrader.value,
         freeText1                               |-> freeText1.value,
         freeText2                               |-> freeText2.value,
         freeText4                               |-> freeText4.value,
         freeText5                               |-> freeText5.value,
         pad3                                    |-> pad3.value,
         xetraEnLightTargetPartiesComp           |-> xetraEnLightTargetPartiesComp.value ], xetraEnLightTargetPartiesComp.rest)

ZeroXetraEnLightUpdateNegotiationRequest ==
    [ networkMsgId                            |-> [i \in 1 .. 8 |-> 0],
      pad2                                    |-> [i \in 1 .. 2 |-> 0],
      requestHeaderComp                       |-> ZeroRequestHeaderComp49,
      bidPx                                   |-> [i \in 1 .. 8 |-> 0],
      offerPx                                 |-> [i \in 1 .. 8 |-> 0],
      orderQty                                |-> [i \in 1 .. 8 |-> 0],
      partyIdClientId                         |-> [i \in 1 .. 8 |-> 0],
      partyIdInvestmentDecisionMaker          |-> [i \in 1 .. 8 |-> 0],
      executingTrader                         |-> [i \in 1 .. 8 |-> 0],
      autoExecLimitPrice                      |-> [i \in 1 .. 8 |-> 0],
      autoExecReferencePriceOffset            |-> [i \in 1 .. 4 |-> 0],
      marketSegmentId                         |-> [i \in 1 .. 4 |-> 0],
      negotiationId                           |-> [i \in 1 .. 4 |-> 0],
      settlDate                               |-> [i \in 1 .. 4 |-> 0],
      autoExecExposureDuration                |-> [i \in 1 .. 4 |-> 0],
      autoExecMinNoOfQuotes                   |-> [i \in 1 .. 4 |-> 0],
      numberOfRespDisclosureInstruction       |-> [i \in 1 .. 1 |-> 0],
      side                                    |-> [i \in 1 .. 1 |-> 0],
      valueCheckTypeValue                     |-> [i \in 1 .. 1 |-> 0],
      valueCheckTypeQuantity                  |-> [i \in 1 .. 1 |-> 0],
      respondentType                          |-> [i \in 1 .. 1 |-> 0],
      tradingCapacity                         |-> [i \in 1 .. 1 |-> 0],
      autoExecType                            |-> [i \in 1 .. 1 |-> 0],
      sideDisclosureInstruction               |-> [i \in 1 .. 1 |-> 0],
      orderAttributeLiquidityProvision        |-> [i \in 1 .. 1 |-> 0],
      executingTraderQualifier                |-> [i \in 1 .. 1 |-> 0],
      partyIdInvestmentDecisionMakerQualifier |-> [i \in 1 .. 1 |-> 0],
      orderOrigination                        |-> [i \in 1 .. 1 |-> 0],
      quoteCondition                          |-> [i \in 1 .. 1 |-> 0],
      partyExecutingFirm                      |-> [i \in 1 .. 5 |-> 0],
      partyExecutingTrader                    |-> [i \in 1 .. 6 |-> 0],
      freeText1                               |-> [i \in 1 .. 12 |-> 0],
      freeText2                               |-> [i \in 1 .. 12 |-> 0],
      freeText4                               |-> [i \in 1 .. 16 |-> 0],
      freeText5                               |-> [i \in 1 .. 132 |-> 0],
      pad3                                    |-> [i \in 1 .. 3 |-> 0],
      xetraEnLightTargetPartiesComp           |-> << >> ]

(* Xetra En Light Update Negotiation Request at zero, then each field in turn at the values it is checked at *)
CheckedXetraEnLightUpdateNegotiationRequest ==
    { ZeroXetraEnLightUpdateNegotiationRequest }
        \cup { [ZeroXetraEnLightUpdateNegotiationRequest EXCEPT !.networkMsgId = one] : one \in Sample(8) }
        \cup { [ZeroXetraEnLightUpdateNegotiationRequest EXCEPT !.pad2 = one] : one \in Sample(2) }
        \cup { [ZeroXetraEnLightUpdateNegotiationRequest EXCEPT !.requestHeaderComp = one] : one \in CheckedRequestHeaderComp49 }
        \cup { [ZeroXetraEnLightUpdateNegotiationRequest EXCEPT !.bidPx = one] : one \in Sample(8) }
        \cup { [ZeroXetraEnLightUpdateNegotiationRequest EXCEPT !.offerPx = one] : one \in Sample(8) }
        \cup { [ZeroXetraEnLightUpdateNegotiationRequest EXCEPT !.orderQty = one] : one \in Sample(8) }
        \cup { [ZeroXetraEnLightUpdateNegotiationRequest EXCEPT !.partyIdClientId = one] : one \in Sample(8) }
        \cup { [ZeroXetraEnLightUpdateNegotiationRequest EXCEPT !.partyIdInvestmentDecisionMaker = one] : one \in Sample(8) }
        \cup { [ZeroXetraEnLightUpdateNegotiationRequest EXCEPT !.executingTrader = one] : one \in Sample(8) }
        \cup { [ZeroXetraEnLightUpdateNegotiationRequest EXCEPT !.autoExecLimitPrice = one] : one \in Sample(8) }
        \cup { [ZeroXetraEnLightUpdateNegotiationRequest EXCEPT !.autoExecReferencePriceOffset = one] : one \in Sample(4) }
        \cup { [ZeroXetraEnLightUpdateNegotiationRequest EXCEPT !.marketSegmentId = one] : one \in Sample(4) }
        \cup { [ZeroXetraEnLightUpdateNegotiationRequest EXCEPT !.negotiationId = one] : one \in Sample(4) }
        \cup { [ZeroXetraEnLightUpdateNegotiationRequest EXCEPT !.settlDate = one] : one \in Sample(4) }
        \cup { [ZeroXetraEnLightUpdateNegotiationRequest EXCEPT !.autoExecExposureDuration = one] : one \in Sample(4) }
        \cup { [ZeroXetraEnLightUpdateNegotiationRequest EXCEPT !.autoExecMinNoOfQuotes = one] : one \in Sample(4) }
        \cup { [ZeroXetraEnLightUpdateNegotiationRequest EXCEPT !.numberOfRespDisclosureInstruction = one] : one \in Sample(1) }
        \cup { [ZeroXetraEnLightUpdateNegotiationRequest EXCEPT !.side = one] : one \in Sample(1) }
        \cup { [ZeroXetraEnLightUpdateNegotiationRequest EXCEPT !.valueCheckTypeValue = one] : one \in Sample(1) }
        \cup { [ZeroXetraEnLightUpdateNegotiationRequest EXCEPT !.valueCheckTypeQuantity = one] : one \in Sample(1) }
        \cup { [ZeroXetraEnLightUpdateNegotiationRequest EXCEPT !.respondentType = one] : one \in Sample(1) }
        \cup { [ZeroXetraEnLightUpdateNegotiationRequest EXCEPT !.tradingCapacity = one] : one \in Sample(1) }
        \cup { [ZeroXetraEnLightUpdateNegotiationRequest EXCEPT !.autoExecType = one] : one \in Sample(1) }
        \cup { [ZeroXetraEnLightUpdateNegotiationRequest EXCEPT !.sideDisclosureInstruction = one] : one \in Sample(1) }
        \cup { [ZeroXetraEnLightUpdateNegotiationRequest EXCEPT !.orderAttributeLiquidityProvision = one] : one \in Sample(1) }
        \cup { [ZeroXetraEnLightUpdateNegotiationRequest EXCEPT !.executingTraderQualifier = one] : one \in Sample(1) }
        \cup { [ZeroXetraEnLightUpdateNegotiationRequest EXCEPT !.partyIdInvestmentDecisionMakerQualifier = one] : one \in Sample(1) }
        \cup { [ZeroXetraEnLightUpdateNegotiationRequest EXCEPT !.orderOrigination = one] : one \in Sample(1) }
        \cup { [ZeroXetraEnLightUpdateNegotiationRequest EXCEPT !.quoteCondition = one] : one \in Sample(1) }
        \cup { [ZeroXetraEnLightUpdateNegotiationRequest EXCEPT !.partyExecutingFirm = one] : one \in Sample(5) }
        \cup { [ZeroXetraEnLightUpdateNegotiationRequest EXCEPT !.partyExecutingTrader = one] : one \in Sample(6) }
        \cup { [ZeroXetraEnLightUpdateNegotiationRequest EXCEPT !.freeText1 = one] : one \in Sample(12) }
        \cup { [ZeroXetraEnLightUpdateNegotiationRequest EXCEPT !.freeText2 = one] : one \in Sample(12) }
        \cup { [ZeroXetraEnLightUpdateNegotiationRequest EXCEPT !.freeText4 = one] : one \in Sample(16) }
        \cup { [ZeroXetraEnLightUpdateNegotiationRequest EXCEPT !.freeText5 = one] : one \in Sample(132) }
        \cup { [ZeroXetraEnLightUpdateNegotiationRequest EXCEPT !.pad3 = one] : one \in Sample(3) }
        \cup { [ZeroXetraEnLightUpdateNegotiationRequest EXCEPT !.xetraEnLightTargetPartiesComp = one] : one \in SampleLists(OneXetraEnLightTargetPartiesComp2) }

(***************************************************************************)
(* Client Payload, selected by Template Id                                 *)
(***************************************************************************)

ApproveTesTradeRequestCode == 10603  \* 0x296b
CrossRequestCode == 10118  \* 0x2786
DeleteAllOrderRequestCode == 10120  \* 0x2788
DeleteAllQuoteRequestCode == 10408  \* 0x28a8
DeleteOrderSingleRequestCode == 10109  \* 0x277d
DeleteTesTradeRequestCode == 10602  \* 0x296a
EnterTesTradeRequestCode == 10600  \* 0x2968
HeartbeatCode == 10011  \* 0x271b
InquireEnrichmentRuleIdListRequestCode == 10040  \* 0x2738
InquirePreTradeRiskLimitsRequestCode == 10311  \* 0x2847
InquireSessionListRequestCode == 10035  \* 0x2733
InquireUserRequestCode == 10038  \* 0x2736
IssuerSecurityStateChangeRequestCode == 10314  \* 0x284a
LogonRequestCode == 10000  \* 0x2710
LogonRequestEncryptedCode == 19000  \* 0x4a38
LogoutRequestCode == 10002  \* 0x2712
MassQuoteRequestCode == 10405  \* 0x28a5
ModifyOrderRequestCode == 10140  \* 0x279c
ModifyOrderShortRequestCode == 10141  \* 0x279d
ModifyOrderSingleRequestCode == 10106  \* 0x277a
ModifyOrderSingleShortRequestCode == 10126  \* 0x278e
ModifyTesTradeRequestCode == 10601  \* 0x2969
NewOrderRequestCode == 10138  \* 0x279a
NewOrderShortRequestCode == 10139  \* 0x279b
NewOrderSingleRequestCode == 10100  \* 0x2774
NewOrderSingleShortRequestCode == 10125  \* 0x278d
OtcUploadRequestCode == 10616  \* 0x2978
PingRequestCode == 10320  \* 0x2850
PreTradeRiskLimitsDefinitionRequestCode == 10312  \* 0x2848
QuoteActivationRequestCode == 10403  \* 0x28a3
RfqRequestCode == 10401  \* 0x28a1
RetransmitMeMessageRequestCode == 10026  \* 0x272a
RetransmitRequestCode == 10008  \* 0x2718
ReverseTesTradeRequestCode == 10630  \* 0x2986
SingleQuoteRequestCode == 10418  \* 0x28b2
SpecialistRfqRejectRequestCode == 10421  \* 0x28b5
SpecialistRfqReplyRequestCode == 10422  \* 0x28b6
SpecialistSecurityStateChangeRequestCode == 10317  \* 0x284d
SubscribeRequestCode == 10025  \* 0x2729
UnsubscribeRequestCode == 10006  \* 0x2716
UserLoginRequestCode == 10018  \* 0x2722
UserLoginRequestEncryptedCode == 19018  \* 0x4a4a
UserLogoutRequestCode == 10029  \* 0x272d
XetraEnLightDeleteAllQuoteRequestCode == 10821  \* 0x2a45
XetraEnLightEnterQuoteRequestCode == 10802  \* 0x2a32
XetraEnLightHitQuoteRequestCode == 10804  \* 0x2a34
XetraEnLightOpenNegotiationRequestCode == 10800  \* 0x2a30
XetraEnLightQuoteSnapshotRequestCode == 10820  \* 0x2a44
XetraEnLightQuotingStatusRequestCode == 10817  \* 0x2a41
XetraEnLightUpdateNegotiationRequestCode == 10801  \* 0x2a31

ClientPayload ==
    [ tag : {ApproveTesTradeRequestCode}, body : ApproveTesTradeRequest ]
        \cup [ tag : {CrossRequestCode}, body : CrossRequest ]
        \cup [ tag : {DeleteAllOrderRequestCode}, body : DeleteAllOrderRequest ]
        \cup [ tag : {DeleteAllQuoteRequestCode}, body : DeleteAllQuoteRequest ]
        \cup [ tag : {DeleteOrderSingleRequestCode}, body : DeleteOrderSingleRequest ]
        \cup [ tag : {DeleteTesTradeRequestCode}, body : DeleteTesTradeRequest ]
        \cup [ tag : {EnterTesTradeRequestCode}, body : EnterTesTradeRequest ]
        \cup [ tag : {HeartbeatCode}, body : Heartbeat ]
        \cup [ tag : {InquireEnrichmentRuleIdListRequestCode}, body : InquireEnrichmentRuleIdListRequest ]
        \cup [ tag : {InquirePreTradeRiskLimitsRequestCode}, body : InquirePreTradeRiskLimitsRequest ]
        \cup [ tag : {InquireSessionListRequestCode}, body : InquireSessionListRequest ]
        \cup [ tag : {InquireUserRequestCode}, body : InquireUserRequest ]
        \cup [ tag : {IssuerSecurityStateChangeRequestCode}, body : IssuerSecurityStateChangeRequest ]
        \cup [ tag : {LogonRequestCode}, body : LogonRequest ]
        \cup [ tag : {LogonRequestEncryptedCode}, body : LogonRequestEncrypted ]
        \cup [ tag : {LogoutRequestCode}, body : LogoutRequest ]
        \cup [ tag : {MassQuoteRequestCode}, body : MassQuoteRequest ]
        \cup [ tag : {ModifyOrderRequestCode}, body : ModifyOrderRequest ]
        \cup [ tag : {ModifyOrderShortRequestCode}, body : ModifyOrderShortRequest ]
        \cup [ tag : {ModifyOrderSingleRequestCode}, body : ModifyOrderSingleRequest ]
        \cup [ tag : {ModifyOrderSingleShortRequestCode}, body : ModifyOrderSingleShortRequest ]
        \cup [ tag : {ModifyTesTradeRequestCode}, body : ModifyTesTradeRequest ]
        \cup [ tag : {NewOrderRequestCode}, body : NewOrderRequest ]
        \cup [ tag : {NewOrderShortRequestCode}, body : NewOrderShortRequest ]
        \cup [ tag : {NewOrderSingleRequestCode}, body : NewOrderSingleRequest ]
        \cup [ tag : {NewOrderSingleShortRequestCode}, body : NewOrderSingleShortRequest ]
        \cup [ tag : {OtcUploadRequestCode}, body : OtcUploadRequest ]
        \cup [ tag : {PingRequestCode}, body : PingRequest ]
        \cup [ tag : {PreTradeRiskLimitsDefinitionRequestCode}, body : PreTradeRiskLimitsDefinitionRequest ]
        \cup [ tag : {QuoteActivationRequestCode}, body : QuoteActivationRequest ]
        \cup [ tag : {RfqRequestCode}, body : RfqRequest ]
        \cup [ tag : {RetransmitMeMessageRequestCode}, body : RetransmitMeMessageRequest ]
        \cup [ tag : {RetransmitRequestCode}, body : RetransmitRequest ]
        \cup [ tag : {ReverseTesTradeRequestCode}, body : ReverseTesTradeRequest ]
        \cup [ tag : {SingleQuoteRequestCode}, body : SingleQuoteRequest ]
        \cup [ tag : {SpecialistRfqRejectRequestCode}, body : SpecialistRfqRejectRequest ]
        \cup [ tag : {SpecialistRfqReplyRequestCode}, body : SpecialistRfqReplyRequest ]
        \cup [ tag : {SpecialistSecurityStateChangeRequestCode}, body : SpecialistSecurityStateChangeRequest ]
        \cup [ tag : {SubscribeRequestCode}, body : SubscribeRequest ]
        \cup [ tag : {UnsubscribeRequestCode}, body : UnsubscribeRequest ]
        \cup [ tag : {UserLoginRequestCode}, body : UserLoginRequest ]
        \cup [ tag : {UserLoginRequestEncryptedCode}, body : UserLoginRequestEncrypted ]
        \cup [ tag : {UserLogoutRequestCode}, body : UserLogoutRequest ]
        \cup [ tag : {XetraEnLightDeleteAllQuoteRequestCode}, body : XetraEnLightDeleteAllQuoteRequest ]
        \cup [ tag : {XetraEnLightEnterQuoteRequestCode}, body : XetraEnLightEnterQuoteRequest ]
        \cup [ tag : {XetraEnLightHitQuoteRequestCode}, body : XetraEnLightHitQuoteRequest ]
        \cup [ tag : {XetraEnLightOpenNegotiationRequestCode}, body : XetraEnLightOpenNegotiationRequest ]
        \cup [ tag : {XetraEnLightQuoteSnapshotRequestCode}, body : XetraEnLightQuoteSnapshotRequest ]
        \cup [ tag : {XetraEnLightQuotingStatusRequestCode}, body : XetraEnLightQuotingStatusRequest ]
        \cup [ tag : {XetraEnLightUpdateNegotiationRequestCode}, body : XetraEnLightUpdateNegotiationRequest ]

EncodeClientPayload(message) ==
    CASE message.tag = ApproveTesTradeRequestCode -> EncodeApproveTesTradeRequest(message.body)
      [] message.tag = CrossRequestCode -> EncodeCrossRequest(message.body)
      [] message.tag = DeleteAllOrderRequestCode -> EncodeDeleteAllOrderRequest(message.body)
      [] message.tag = DeleteAllQuoteRequestCode -> EncodeDeleteAllQuoteRequest(message.body)
      [] message.tag = DeleteOrderSingleRequestCode -> EncodeDeleteOrderSingleRequest(message.body)
      [] message.tag = DeleteTesTradeRequestCode -> EncodeDeleteTesTradeRequest(message.body)
      [] message.tag = EnterTesTradeRequestCode -> EncodeEnterTesTradeRequest(message.body)
      [] message.tag = HeartbeatCode -> EncodeHeartbeat(message.body)
      [] message.tag = InquireEnrichmentRuleIdListRequestCode -> EncodeInquireEnrichmentRuleIdListRequest(message.body)
      [] message.tag = InquirePreTradeRiskLimitsRequestCode -> EncodeInquirePreTradeRiskLimitsRequest(message.body)
      [] message.tag = InquireSessionListRequestCode -> EncodeInquireSessionListRequest(message.body)
      [] message.tag = InquireUserRequestCode -> EncodeInquireUserRequest(message.body)
      [] message.tag = IssuerSecurityStateChangeRequestCode -> EncodeIssuerSecurityStateChangeRequest(message.body)
      [] message.tag = LogonRequestCode -> EncodeLogonRequest(message.body)
      [] message.tag = LogonRequestEncryptedCode -> EncodeLogonRequestEncrypted(message.body)
      [] message.tag = LogoutRequestCode -> EncodeLogoutRequest(message.body)
      [] message.tag = MassQuoteRequestCode -> EncodeMassQuoteRequest(message.body)
      [] message.tag = ModifyOrderRequestCode -> EncodeModifyOrderRequest(message.body)
      [] message.tag = ModifyOrderShortRequestCode -> EncodeModifyOrderShortRequest(message.body)
      [] message.tag = ModifyOrderSingleRequestCode -> EncodeModifyOrderSingleRequest(message.body)
      [] message.tag = ModifyOrderSingleShortRequestCode -> EncodeModifyOrderSingleShortRequest(message.body)
      [] message.tag = ModifyTesTradeRequestCode -> EncodeModifyTesTradeRequest(message.body)
      [] message.tag = NewOrderRequestCode -> EncodeNewOrderRequest(message.body)
      [] message.tag = NewOrderShortRequestCode -> EncodeNewOrderShortRequest(message.body)
      [] message.tag = NewOrderSingleRequestCode -> EncodeNewOrderSingleRequest(message.body)
      [] message.tag = NewOrderSingleShortRequestCode -> EncodeNewOrderSingleShortRequest(message.body)
      [] message.tag = OtcUploadRequestCode -> EncodeOtcUploadRequest(message.body)
      [] message.tag = PingRequestCode -> EncodePingRequest(message.body)
      [] message.tag = PreTradeRiskLimitsDefinitionRequestCode -> EncodePreTradeRiskLimitsDefinitionRequest(message.body)
      [] message.tag = QuoteActivationRequestCode -> EncodeQuoteActivationRequest(message.body)
      [] message.tag = RfqRequestCode -> EncodeRfqRequest(message.body)
      [] message.tag = RetransmitMeMessageRequestCode -> EncodeRetransmitMeMessageRequest(message.body)
      [] message.tag = RetransmitRequestCode -> EncodeRetransmitRequest(message.body)
      [] message.tag = ReverseTesTradeRequestCode -> EncodeReverseTesTradeRequest(message.body)
      [] message.tag = SingleQuoteRequestCode -> EncodeSingleQuoteRequest(message.body)
      [] message.tag = SpecialistRfqRejectRequestCode -> EncodeSpecialistRfqRejectRequest(message.body)
      [] message.tag = SpecialistRfqReplyRequestCode -> EncodeSpecialistRfqReplyRequest(message.body)
      [] message.tag = SpecialistSecurityStateChangeRequestCode -> EncodeSpecialistSecurityStateChangeRequest(message.body)
      [] message.tag = SubscribeRequestCode -> EncodeSubscribeRequest(message.body)
      [] message.tag = UnsubscribeRequestCode -> EncodeUnsubscribeRequest(message.body)
      [] message.tag = UserLoginRequestCode -> EncodeUserLoginRequest(message.body)
      [] message.tag = UserLoginRequestEncryptedCode -> EncodeUserLoginRequestEncrypted(message.body)
      [] message.tag = UserLogoutRequestCode -> EncodeUserLogoutRequest(message.body)
      [] message.tag = XetraEnLightDeleteAllQuoteRequestCode -> EncodeXetraEnLightDeleteAllQuoteRequest(message.body)
      [] message.tag = XetraEnLightEnterQuoteRequestCode -> EncodeXetraEnLightEnterQuoteRequest(message.body)
      [] message.tag = XetraEnLightHitQuoteRequestCode -> EncodeXetraEnLightHitQuoteRequest(message.body)
      [] message.tag = XetraEnLightOpenNegotiationRequestCode -> EncodeXetraEnLightOpenNegotiationRequest(message.body)
      [] message.tag = XetraEnLightQuoteSnapshotRequestCode -> EncodeXetraEnLightQuoteSnapshotRequest(message.body)
      [] message.tag = XetraEnLightQuotingStatusRequestCode -> EncodeXetraEnLightQuotingStatusRequest(message.body)
      [] message.tag = XetraEnLightUpdateNegotiationRequestCode -> EncodeXetraEnLightUpdateNegotiationRequest(message.body)

DecodeClientPayload(tag, bytes) ==
    LET read ==
            CASE tag = ApproveTesTradeRequestCode -> DecodeApproveTesTradeRequest(bytes)
              [] tag = CrossRequestCode -> DecodeCrossRequest(bytes)
              [] tag = DeleteAllOrderRequestCode -> DecodeDeleteAllOrderRequest(bytes)
              [] tag = DeleteAllQuoteRequestCode -> DecodeDeleteAllQuoteRequest(bytes)
              [] tag = DeleteOrderSingleRequestCode -> DecodeDeleteOrderSingleRequest(bytes)
              [] tag = DeleteTesTradeRequestCode -> DecodeDeleteTesTradeRequest(bytes)
              [] tag = EnterTesTradeRequestCode -> DecodeEnterTesTradeRequest(bytes)
              [] tag = HeartbeatCode -> DecodeHeartbeat(bytes)
              [] tag = InquireEnrichmentRuleIdListRequestCode -> DecodeInquireEnrichmentRuleIdListRequest(bytes)
              [] tag = InquirePreTradeRiskLimitsRequestCode -> DecodeInquirePreTradeRiskLimitsRequest(bytes)
              [] tag = InquireSessionListRequestCode -> DecodeInquireSessionListRequest(bytes)
              [] tag = InquireUserRequestCode -> DecodeInquireUserRequest(bytes)
              [] tag = IssuerSecurityStateChangeRequestCode -> DecodeIssuerSecurityStateChangeRequest(bytes)
              [] tag = LogonRequestCode -> DecodeLogonRequest(bytes)
              [] tag = LogonRequestEncryptedCode -> DecodeLogonRequestEncrypted(bytes)
              [] tag = LogoutRequestCode -> DecodeLogoutRequest(bytes)
              [] tag = MassQuoteRequestCode -> DecodeMassQuoteRequest(bytes)
              [] tag = ModifyOrderRequestCode -> DecodeModifyOrderRequest(bytes)
              [] tag = ModifyOrderShortRequestCode -> DecodeModifyOrderShortRequest(bytes)
              [] tag = ModifyOrderSingleRequestCode -> DecodeModifyOrderSingleRequest(bytes)
              [] tag = ModifyOrderSingleShortRequestCode -> DecodeModifyOrderSingleShortRequest(bytes)
              [] tag = ModifyTesTradeRequestCode -> DecodeModifyTesTradeRequest(bytes)
              [] tag = NewOrderRequestCode -> DecodeNewOrderRequest(bytes)
              [] tag = NewOrderShortRequestCode -> DecodeNewOrderShortRequest(bytes)
              [] tag = NewOrderSingleRequestCode -> DecodeNewOrderSingleRequest(bytes)
              [] tag = NewOrderSingleShortRequestCode -> DecodeNewOrderSingleShortRequest(bytes)
              [] tag = OtcUploadRequestCode -> DecodeOtcUploadRequest(bytes)
              [] tag = PingRequestCode -> DecodePingRequest(bytes)
              [] tag = PreTradeRiskLimitsDefinitionRequestCode -> DecodePreTradeRiskLimitsDefinitionRequest(bytes)
              [] tag = QuoteActivationRequestCode -> DecodeQuoteActivationRequest(bytes)
              [] tag = RfqRequestCode -> DecodeRfqRequest(bytes)
              [] tag = RetransmitMeMessageRequestCode -> DecodeRetransmitMeMessageRequest(bytes)
              [] tag = RetransmitRequestCode -> DecodeRetransmitRequest(bytes)
              [] tag = ReverseTesTradeRequestCode -> DecodeReverseTesTradeRequest(bytes)
              [] tag = SingleQuoteRequestCode -> DecodeSingleQuoteRequest(bytes)
              [] tag = SpecialistRfqRejectRequestCode -> DecodeSpecialistRfqRejectRequest(bytes)
              [] tag = SpecialistRfqReplyRequestCode -> DecodeSpecialistRfqReplyRequest(bytes)
              [] tag = SpecialistSecurityStateChangeRequestCode -> DecodeSpecialistSecurityStateChangeRequest(bytes)
              [] tag = SubscribeRequestCode -> DecodeSubscribeRequest(bytes)
              [] tag = UnsubscribeRequestCode -> DecodeUnsubscribeRequest(bytes)
              [] tag = UserLoginRequestCode -> DecodeUserLoginRequest(bytes)
              [] tag = UserLoginRequestEncryptedCode -> DecodeUserLoginRequestEncrypted(bytes)
              [] tag = UserLogoutRequestCode -> DecodeUserLogoutRequest(bytes)
              [] tag = XetraEnLightDeleteAllQuoteRequestCode -> DecodeXetraEnLightDeleteAllQuoteRequest(bytes)
              [] tag = XetraEnLightEnterQuoteRequestCode -> DecodeXetraEnLightEnterQuoteRequest(bytes)
              [] tag = XetraEnLightHitQuoteRequestCode -> DecodeXetraEnLightHitQuoteRequest(bytes)
              [] tag = XetraEnLightOpenNegotiationRequestCode -> DecodeXetraEnLightOpenNegotiationRequest(bytes)
              [] tag = XetraEnLightQuoteSnapshotRequestCode -> DecodeXetraEnLightQuoteSnapshotRequest(bytes)
              [] tag = XetraEnLightQuotingStatusRequestCode -> DecodeXetraEnLightQuotingStatusRequest(bytes)
              [] tag = XetraEnLightUpdateNegotiationRequestCode -> DecodeXetraEnLightUpdateNegotiationRequest(bytes)
              [] OTHER -> Fail
    IN  IF ~read.ok THEN Fail ELSE Ok([tag |-> tag, body |-> read.value], read.rest)

ZeroClientPayload == [tag |-> ApproveTesTradeRequestCode, body |-> ZeroApproveTesTradeRequest]

(* Each Client Payload in turn, at the values the message it names is checked at *)
CheckedClientPayload ==
    { [tag |-> ApproveTesTradeRequestCode, body |-> one] : one \in CheckedApproveTesTradeRequest }
        \cup { [tag |-> CrossRequestCode, body |-> one] : one \in CheckedCrossRequest }
        \cup { [tag |-> DeleteAllOrderRequestCode, body |-> one] : one \in CheckedDeleteAllOrderRequest }
        \cup { [tag |-> DeleteAllQuoteRequestCode, body |-> one] : one \in CheckedDeleteAllQuoteRequest }
        \cup { [tag |-> DeleteOrderSingleRequestCode, body |-> one] : one \in CheckedDeleteOrderSingleRequest }
        \cup { [tag |-> DeleteTesTradeRequestCode, body |-> one] : one \in CheckedDeleteTesTradeRequest }
        \cup { [tag |-> EnterTesTradeRequestCode, body |-> one] : one \in CheckedEnterTesTradeRequest }
        \cup { [tag |-> HeartbeatCode, body |-> one] : one \in CheckedHeartbeat }
        \cup { [tag |-> InquireEnrichmentRuleIdListRequestCode, body |-> one] : one \in CheckedInquireEnrichmentRuleIdListRequest }
        \cup { [tag |-> InquirePreTradeRiskLimitsRequestCode, body |-> one] : one \in CheckedInquirePreTradeRiskLimitsRequest }
        \cup { [tag |-> InquireSessionListRequestCode, body |-> one] : one \in CheckedInquireSessionListRequest }
        \cup { [tag |-> InquireUserRequestCode, body |-> one] : one \in CheckedInquireUserRequest }
        \cup { [tag |-> IssuerSecurityStateChangeRequestCode, body |-> one] : one \in CheckedIssuerSecurityStateChangeRequest }
        \cup { [tag |-> LogonRequestCode, body |-> one] : one \in CheckedLogonRequest }
        \cup { [tag |-> LogonRequestEncryptedCode, body |-> one] : one \in CheckedLogonRequestEncrypted }
        \cup { [tag |-> LogoutRequestCode, body |-> one] : one \in CheckedLogoutRequest }
        \cup { [tag |-> MassQuoteRequestCode, body |-> one] : one \in CheckedMassQuoteRequest }
        \cup { [tag |-> ModifyOrderRequestCode, body |-> one] : one \in CheckedModifyOrderRequest }
        \cup { [tag |-> ModifyOrderShortRequestCode, body |-> one] : one \in CheckedModifyOrderShortRequest }
        \cup { [tag |-> ModifyOrderSingleRequestCode, body |-> one] : one \in CheckedModifyOrderSingleRequest }
        \cup { [tag |-> ModifyOrderSingleShortRequestCode, body |-> one] : one \in CheckedModifyOrderSingleShortRequest }
        \cup { [tag |-> ModifyTesTradeRequestCode, body |-> one] : one \in CheckedModifyTesTradeRequest }
        \cup { [tag |-> NewOrderRequestCode, body |-> one] : one \in CheckedNewOrderRequest }
        \cup { [tag |-> NewOrderShortRequestCode, body |-> one] : one \in CheckedNewOrderShortRequest }
        \cup { [tag |-> NewOrderSingleRequestCode, body |-> one] : one \in CheckedNewOrderSingleRequest }
        \cup { [tag |-> NewOrderSingleShortRequestCode, body |-> one] : one \in CheckedNewOrderSingleShortRequest }
        \cup { [tag |-> OtcUploadRequestCode, body |-> one] : one \in CheckedOtcUploadRequest }
        \cup { [tag |-> PingRequestCode, body |-> one] : one \in CheckedPingRequest }
        \cup { [tag |-> PreTradeRiskLimitsDefinitionRequestCode, body |-> one] : one \in CheckedPreTradeRiskLimitsDefinitionRequest }
        \cup { [tag |-> QuoteActivationRequestCode, body |-> one] : one \in CheckedQuoteActivationRequest }
        \cup { [tag |-> RfqRequestCode, body |-> one] : one \in CheckedRfqRequest }
        \cup { [tag |-> RetransmitMeMessageRequestCode, body |-> one] : one \in CheckedRetransmitMeMessageRequest }
        \cup { [tag |-> RetransmitRequestCode, body |-> one] : one \in CheckedRetransmitRequest }
        \cup { [tag |-> ReverseTesTradeRequestCode, body |-> one] : one \in CheckedReverseTesTradeRequest }
        \cup { [tag |-> SingleQuoteRequestCode, body |-> one] : one \in CheckedSingleQuoteRequest }
        \cup { [tag |-> SpecialistRfqRejectRequestCode, body |-> one] : one \in CheckedSpecialistRfqRejectRequest }
        \cup { [tag |-> SpecialistRfqReplyRequestCode, body |-> one] : one \in CheckedSpecialistRfqReplyRequest }
        \cup { [tag |-> SpecialistSecurityStateChangeRequestCode, body |-> one] : one \in CheckedSpecialistSecurityStateChangeRequest }
        \cup { [tag |-> SubscribeRequestCode, body |-> one] : one \in CheckedSubscribeRequest }
        \cup { [tag |-> UnsubscribeRequestCode, body |-> one] : one \in CheckedUnsubscribeRequest }
        \cup { [tag |-> UserLoginRequestCode, body |-> one] : one \in CheckedUserLoginRequest }
        \cup { [tag |-> UserLoginRequestEncryptedCode, body |-> one] : one \in CheckedUserLoginRequestEncrypted }
        \cup { [tag |-> UserLogoutRequestCode, body |-> one] : one \in CheckedUserLogoutRequest }
        \cup { [tag |-> XetraEnLightDeleteAllQuoteRequestCode, body |-> one] : one \in CheckedXetraEnLightDeleteAllQuoteRequest }
        \cup { [tag |-> XetraEnLightEnterQuoteRequestCode, body |-> one] : one \in CheckedXetraEnLightEnterQuoteRequest }
        \cup { [tag |-> XetraEnLightHitQuoteRequestCode, body |-> one] : one \in CheckedXetraEnLightHitQuoteRequest }
        \cup { [tag |-> XetraEnLightOpenNegotiationRequestCode, body |-> one] : one \in CheckedXetraEnLightOpenNegotiationRequest }
        \cup { [tag |-> XetraEnLightQuoteSnapshotRequestCode, body |-> one] : one \in CheckedXetraEnLightQuoteSnapshotRequest }
        \cup { [tag |-> XetraEnLightQuotingStatusRequestCode, body |-> one] : one \in CheckedXetraEnLightQuotingStatusRequest }
        \cup { [tag |-> XetraEnLightUpdateNegotiationRequestCode, body |-> one] : one \in CheckedXetraEnLightUpdateNegotiationRequest }

(***************************************************************************)
(* Client Message, framed by Body Len                                      *)
(***************************************************************************)

ClientMessage ==
    [ clientPayload : ClientPayload ]

EncodeClientMessageBody(message) ==
    EncodeUIntLE(message.clientPayload.tag, 2)
        \o EncodeClientPayload(message.clientPayload)

(* Body Len counts the bytes it frames, so it is written from them *)
EncodeClientMessage(message) ==
    LET body == EncodeClientMessageBody(message)
    IN  EncodeUIntLE(Len(body) + 4, 4) \o body

DecodeClientMessageBody(bytes) ==
    LET templateId == ReadUIntLE(bytes, 2) IN IF ~templateId.ok THEN Fail ELSE
    LET clientPayload == DecodeClientPayload(templateId.value, templateId.rest) IN IF ~clientPayload.ok THEN Fail ELSE
    Ok([ clientPayload |-> clientPayload.value ], clientPayload.rest)

DecodeClientMessage(bytes) ==
    LET length == ReadUIntLE(bytes, 4) IN IF ~length.ok THEN Fail ELSE
    LET size == length.value - 4 IN
    IF size < 0 \/ Len(length.rest) < size THEN Fail ELSE
    LET framed == SubSeq(length.rest, 1, size)
        beyond == SubSeq(length.rest, size + 1, Len(length.rest))
        body   == DecodeClientMessageBody(framed)
    IN  IF ~body.ok \/ body.rest # << >> THEN Fail ELSE
    Ok(body.value, beyond)

ZeroClientMessage ==
    [ clientPayload |-> ZeroClientPayload ]

(* Client Message at zero, then each field in turn at the values it is checked at *)
CheckedClientMessage ==
    { ZeroClientMessage }
        \cup { [ZeroClientMessage EXCEPT !.clientPayload = one] : one \in CheckedClientPayload }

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
    { [ZeroClientMessage EXCEPT !.clientPayload = [tag |-> ApproveTesTradeRequestCode, body |-> ZeroApproveTesTradeRequest]],
      [ZeroClientMessage EXCEPT !.clientPayload = [tag |-> CrossRequestCode, body |-> ZeroCrossRequest]],
      [ZeroClientMessage EXCEPT !.clientPayload = [tag |-> DeleteAllOrderRequestCode, body |-> ZeroDeleteAllOrderRequest]],
      [ZeroClientMessage EXCEPT !.clientPayload = [tag |-> DeleteAllQuoteRequestCode, body |-> ZeroDeleteAllQuoteRequest]],
      [ZeroClientMessage EXCEPT !.clientPayload = [tag |-> DeleteOrderSingleRequestCode, body |-> ZeroDeleteOrderSingleRequest]],
      [ZeroClientMessage EXCEPT !.clientPayload = [tag |-> DeleteTesTradeRequestCode, body |-> ZeroDeleteTesTradeRequest]],
      [ZeroClientMessage EXCEPT !.clientPayload = [tag |-> EnterTesTradeRequestCode, body |-> ZeroEnterTesTradeRequest]],
      [ZeroClientMessage EXCEPT !.clientPayload = [tag |-> HeartbeatCode, body |-> ZeroHeartbeat]],
      [ZeroClientMessage EXCEPT !.clientPayload = [tag |-> InquireEnrichmentRuleIdListRequestCode, body |-> ZeroInquireEnrichmentRuleIdListRequest]],
      [ZeroClientMessage EXCEPT !.clientPayload = [tag |-> InquirePreTradeRiskLimitsRequestCode, body |-> ZeroInquirePreTradeRiskLimitsRequest]],
      [ZeroClientMessage EXCEPT !.clientPayload = [tag |-> InquireSessionListRequestCode, body |-> ZeroInquireSessionListRequest]],
      [ZeroClientMessage EXCEPT !.clientPayload = [tag |-> InquireUserRequestCode, body |-> ZeroInquireUserRequest]],
      [ZeroClientMessage EXCEPT !.clientPayload = [tag |-> IssuerSecurityStateChangeRequestCode, body |-> ZeroIssuerSecurityStateChangeRequest]],
      [ZeroClientMessage EXCEPT !.clientPayload = [tag |-> LogonRequestCode, body |-> ZeroLogonRequest]],
      [ZeroClientMessage EXCEPT !.clientPayload = [tag |-> LogonRequestEncryptedCode, body |-> ZeroLogonRequestEncrypted]],
      [ZeroClientMessage EXCEPT !.clientPayload = [tag |-> LogoutRequestCode, body |-> ZeroLogoutRequest]],
      [ZeroClientMessage EXCEPT !.clientPayload = [tag |-> MassQuoteRequestCode, body |-> ZeroMassQuoteRequest]],
      [ZeroClientMessage EXCEPT !.clientPayload = [tag |-> ModifyOrderRequestCode, body |-> ZeroModifyOrderRequest]],
      [ZeroClientMessage EXCEPT !.clientPayload = [tag |-> ModifyOrderShortRequestCode, body |-> ZeroModifyOrderShortRequest]],
      [ZeroClientMessage EXCEPT !.clientPayload = [tag |-> ModifyOrderSingleRequestCode, body |-> ZeroModifyOrderSingleRequest]],
      [ZeroClientMessage EXCEPT !.clientPayload = [tag |-> ModifyOrderSingleShortRequestCode, body |-> ZeroModifyOrderSingleShortRequest]],
      [ZeroClientMessage EXCEPT !.clientPayload = [tag |-> ModifyTesTradeRequestCode, body |-> ZeroModifyTesTradeRequest]],
      [ZeroClientMessage EXCEPT !.clientPayload = [tag |-> NewOrderRequestCode, body |-> ZeroNewOrderRequest]],
      [ZeroClientMessage EXCEPT !.clientPayload = [tag |-> NewOrderShortRequestCode, body |-> ZeroNewOrderShortRequest]],
      [ZeroClientMessage EXCEPT !.clientPayload = [tag |-> NewOrderSingleRequestCode, body |-> ZeroNewOrderSingleRequest]],
      [ZeroClientMessage EXCEPT !.clientPayload = [tag |-> NewOrderSingleShortRequestCode, body |-> ZeroNewOrderSingleShortRequest]],
      [ZeroClientMessage EXCEPT !.clientPayload = [tag |-> OtcUploadRequestCode, body |-> ZeroOtcUploadRequest]],
      [ZeroClientMessage EXCEPT !.clientPayload = [tag |-> PingRequestCode, body |-> ZeroPingRequest]],
      [ZeroClientMessage EXCEPT !.clientPayload = [tag |-> PreTradeRiskLimitsDefinitionRequestCode, body |-> ZeroPreTradeRiskLimitsDefinitionRequest]],
      [ZeroClientMessage EXCEPT !.clientPayload = [tag |-> QuoteActivationRequestCode, body |-> ZeroQuoteActivationRequest]],
      [ZeroClientMessage EXCEPT !.clientPayload = [tag |-> RfqRequestCode, body |-> ZeroRfqRequest]],
      [ZeroClientMessage EXCEPT !.clientPayload = [tag |-> RetransmitMeMessageRequestCode, body |-> ZeroRetransmitMeMessageRequest]],
      [ZeroClientMessage EXCEPT !.clientPayload = [tag |-> RetransmitRequestCode, body |-> ZeroRetransmitRequest]],
      [ZeroClientMessage EXCEPT !.clientPayload = [tag |-> ReverseTesTradeRequestCode, body |-> ZeroReverseTesTradeRequest]],
      [ZeroClientMessage EXCEPT !.clientPayload = [tag |-> SingleQuoteRequestCode, body |-> ZeroSingleQuoteRequest]],
      [ZeroClientMessage EXCEPT !.clientPayload = [tag |-> SpecialistRfqRejectRequestCode, body |-> ZeroSpecialistRfqRejectRequest]],
      [ZeroClientMessage EXCEPT !.clientPayload = [tag |-> SpecialistRfqReplyRequestCode, body |-> ZeroSpecialistRfqReplyRequest]],
      [ZeroClientMessage EXCEPT !.clientPayload = [tag |-> SpecialistSecurityStateChangeRequestCode, body |-> ZeroSpecialistSecurityStateChangeRequest]],
      [ZeroClientMessage EXCEPT !.clientPayload = [tag |-> SubscribeRequestCode, body |-> ZeroSubscribeRequest]],
      [ZeroClientMessage EXCEPT !.clientPayload = [tag |-> UnsubscribeRequestCode, body |-> ZeroUnsubscribeRequest]],
      [ZeroClientMessage EXCEPT !.clientPayload = [tag |-> UserLoginRequestCode, body |-> ZeroUserLoginRequest]],
      [ZeroClientMessage EXCEPT !.clientPayload = [tag |-> UserLoginRequestEncryptedCode, body |-> ZeroUserLoginRequestEncrypted]],
      [ZeroClientMessage EXCEPT !.clientPayload = [tag |-> UserLogoutRequestCode, body |-> ZeroUserLogoutRequest]],
      [ZeroClientMessage EXCEPT !.clientPayload = [tag |-> XetraEnLightDeleteAllQuoteRequestCode, body |-> ZeroXetraEnLightDeleteAllQuoteRequest]],
      [ZeroClientMessage EXCEPT !.clientPayload = [tag |-> XetraEnLightEnterQuoteRequestCode, body |-> ZeroXetraEnLightEnterQuoteRequest]],
      [ZeroClientMessage EXCEPT !.clientPayload = [tag |-> XetraEnLightHitQuoteRequestCode, body |-> ZeroXetraEnLightHitQuoteRequest]],
      [ZeroClientMessage EXCEPT !.clientPayload = [tag |-> XetraEnLightOpenNegotiationRequestCode, body |-> ZeroXetraEnLightOpenNegotiationRequest]],
      [ZeroClientMessage EXCEPT !.clientPayload = [tag |-> XetraEnLightQuoteSnapshotRequestCode, body |-> ZeroXetraEnLightQuoteSnapshotRequest]],
      [ZeroClientMessage EXCEPT !.clientPayload = [tag |-> XetraEnLightQuotingStatusRequestCode, body |-> ZeroXetraEnLightQuotingStatusRequest]],
      [ZeroClientMessage EXCEPT !.clientPayload = [tag |-> XetraEnLightUpdateNegotiationRequestCode, body |-> ZeroXetraEnLightUpdateNegotiationRequest]] }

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

(* Every Request Header Comp decodes back to what was encoded, and leaves nothing over *)
RoundTripRequestHeaderComp ==
    \A message \in CheckedRequestHeaderComp :
        LET read == DecodeRequestHeaderComp(EncodeRequestHeaderComp(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Approve Tes Trade Request decodes back to what was encoded, and leaves nothing over *)
RoundTripApproveTesTradeRequest ==
    \A message \in CheckedApproveTesTradeRequest :
        LET read == DecodeApproveTesTradeRequest(EncodeApproveTesTradeRequest(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Request Header Comp decodes back to what was encoded, and leaves nothing over *)
RoundTripRequestHeaderComp2 ==
    \A message \in CheckedRequestHeaderComp2 :
        LET read == DecodeRequestHeaderComp2(EncodeRequestHeaderComp2(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Cross Request decodes back to what was encoded, and leaves nothing over *)
RoundTripCrossRequest ==
    \A message \in CheckedCrossRequest :
        LET read == DecodeCrossRequest(EncodeCrossRequest(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Request Header Comp decodes back to what was encoded, and leaves nothing over *)
RoundTripRequestHeaderComp3 ==
    \A message \in CheckedRequestHeaderComp3 :
        LET read == DecodeRequestHeaderComp3(EncodeRequestHeaderComp3(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Delete All Order Request decodes back to what was encoded, and leaves nothing over *)
RoundTripDeleteAllOrderRequest ==
    \A message \in CheckedDeleteAllOrderRequest :
        LET read == DecodeDeleteAllOrderRequest(EncodeDeleteAllOrderRequest(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Request Header Comp decodes back to what was encoded, and leaves nothing over *)
RoundTripRequestHeaderComp4 ==
    \A message \in CheckedRequestHeaderComp4 :
        LET read == DecodeRequestHeaderComp4(EncodeRequestHeaderComp4(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Delete All Quote Request decodes back to what was encoded, and leaves nothing over *)
RoundTripDeleteAllQuoteRequest ==
    \A message \in CheckedDeleteAllQuoteRequest :
        LET read == DecodeDeleteAllQuoteRequest(EncodeDeleteAllQuoteRequest(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Request Header Comp decodes back to what was encoded, and leaves nothing over *)
RoundTripRequestHeaderComp5 ==
    \A message \in CheckedRequestHeaderComp5 :
        LET read == DecodeRequestHeaderComp5(EncodeRequestHeaderComp5(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Delete Order Single Request decodes back to what was encoded, and leaves nothing over *)
RoundTripDeleteOrderSingleRequest ==
    \A message \in CheckedDeleteOrderSingleRequest :
        LET read == DecodeDeleteOrderSingleRequest(EncodeDeleteOrderSingleRequest(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Request Header Comp decodes back to what was encoded, and leaves nothing over *)
RoundTripRequestHeaderComp6 ==
    \A message \in CheckedRequestHeaderComp6 :
        LET read == DecodeRequestHeaderComp6(EncodeRequestHeaderComp6(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Delete Tes Trade Request decodes back to what was encoded, and leaves nothing over *)
RoundTripDeleteTesTradeRequest ==
    \A message \in CheckedDeleteTesTradeRequest :
        LET read == DecodeDeleteTesTradeRequest(EncodeDeleteTesTradeRequest(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Request Header Comp decodes back to what was encoded, and leaves nothing over *)
RoundTripRequestHeaderComp7 ==
    \A message \in CheckedRequestHeaderComp7 :
        LET read == DecodeRequestHeaderComp7(EncodeRequestHeaderComp7(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Side Alloc Grp Comp decodes back to what was encoded, and leaves nothing over *)
RoundTripSideAllocGrpComp ==
    \A message \in CheckedSideAllocGrpComp :
        LET read == DecodeSideAllocGrpComp(EncodeSideAllocGrpComp(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Enter Tes Trade Request decodes back to what was encoded, and leaves nothing over *)
RoundTripEnterTesTradeRequest ==
    \A message \in CheckedEnterTesTradeRequest :
        LET read == DecodeEnterTesTradeRequest(EncodeEnterTesTradeRequest(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Heartbeat decodes back to what was encoded, and leaves nothing over *)
RoundTripHeartbeat ==
    \A message \in CheckedHeartbeat :
        LET read == DecodeHeartbeat(EncodeHeartbeat(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Request Header Comp decodes back to what was encoded, and leaves nothing over *)
RoundTripRequestHeaderComp8 ==
    \A message \in CheckedRequestHeaderComp8 :
        LET read == DecodeRequestHeaderComp8(EncodeRequestHeaderComp8(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Inquire Enrichment Rule Id List Request decodes back to what was encoded, and leaves nothing over *)
RoundTripInquireEnrichmentRuleIdListRequest ==
    \A message \in CheckedInquireEnrichmentRuleIdListRequest :
        LET read == DecodeInquireEnrichmentRuleIdListRequest(EncodeInquireEnrichmentRuleIdListRequest(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Request Header Comp decodes back to what was encoded, and leaves nothing over *)
RoundTripRequestHeaderComp9 ==
    \A message \in CheckedRequestHeaderComp9 :
        LET read == DecodeRequestHeaderComp9(EncodeRequestHeaderComp9(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Inquire Pre Trade Risk Limits Request decodes back to what was encoded, and leaves nothing over *)
RoundTripInquirePreTradeRiskLimitsRequest ==
    \A message \in CheckedInquirePreTradeRiskLimitsRequest :
        LET read == DecodeInquirePreTradeRiskLimitsRequest(EncodeInquirePreTradeRiskLimitsRequest(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Request Header Comp decodes back to what was encoded, and leaves nothing over *)
RoundTripRequestHeaderComp10 ==
    \A message \in CheckedRequestHeaderComp10 :
        LET read == DecodeRequestHeaderComp10(EncodeRequestHeaderComp10(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Inquire Session List Request decodes back to what was encoded, and leaves nothing over *)
RoundTripInquireSessionListRequest ==
    \A message \in CheckedInquireSessionListRequest :
        LET read == DecodeInquireSessionListRequest(EncodeInquireSessionListRequest(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Request Header Comp decodes back to what was encoded, and leaves nothing over *)
RoundTripRequestHeaderComp11 ==
    \A message \in CheckedRequestHeaderComp11 :
        LET read == DecodeRequestHeaderComp11(EncodeRequestHeaderComp11(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Inquire User Request decodes back to what was encoded, and leaves nothing over *)
RoundTripInquireUserRequest ==
    \A message \in CheckedInquireUserRequest :
        LET read == DecodeInquireUserRequest(EncodeInquireUserRequest(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Request Header Comp decodes back to what was encoded, and leaves nothing over *)
RoundTripRequestHeaderComp12 ==
    \A message \in CheckedRequestHeaderComp12 :
        LET read == DecodeRequestHeaderComp12(EncodeRequestHeaderComp12(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Security Status Event Grp Comp decodes back to what was encoded, and leaves nothing over *)
RoundTripSecurityStatusEventGrpComp ==
    \A message \in CheckedSecurityStatusEventGrpComp :
        LET read == DecodeSecurityStatusEventGrpComp(EncodeSecurityStatusEventGrpComp(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Issuer Security State Change Request decodes back to what was encoded, and leaves nothing over *)
RoundTripIssuerSecurityStateChangeRequest ==
    \A message \in CheckedIssuerSecurityStateChangeRequest :
        LET read == DecodeIssuerSecurityStateChangeRequest(EncodeIssuerSecurityStateChangeRequest(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Request Header Comp decodes back to what was encoded, and leaves nothing over *)
RoundTripRequestHeaderComp13 ==
    \A message \in CheckedRequestHeaderComp13 :
        LET read == DecodeRequestHeaderComp13(EncodeRequestHeaderComp13(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Logon Request decodes back to what was encoded, and leaves nothing over *)
RoundTripLogonRequest ==
    \A message \in CheckedLogonRequest :
        LET read == DecodeLogonRequest(EncodeLogonRequest(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Request Header Comp decodes back to what was encoded, and leaves nothing over *)
RoundTripRequestHeaderComp14 ==
    \A message \in CheckedRequestHeaderComp14 :
        LET read == DecodeRequestHeaderComp14(EncodeRequestHeaderComp14(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Logon Request Encrypted decodes back to what was encoded, and leaves nothing over *)
RoundTripLogonRequestEncrypted ==
    \A message \in CheckedLogonRequestEncrypted :
        LET read == DecodeLogonRequestEncrypted(EncodeLogonRequestEncrypted(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Request Header Comp decodes back to what was encoded, and leaves nothing over *)
RoundTripRequestHeaderComp15 ==
    \A message \in CheckedRequestHeaderComp15 :
        LET read == DecodeRequestHeaderComp15(EncodeRequestHeaderComp15(message))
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

(* Every Request Header Comp decodes back to what was encoded, and leaves nothing over *)
RoundTripRequestHeaderComp16 ==
    \A message \in CheckedRequestHeaderComp16 :
        LET read == DecodeRequestHeaderComp16(EncodeRequestHeaderComp16(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Quote Entry Grp Comp decodes back to what was encoded, and leaves nothing over *)
RoundTripQuoteEntryGrpComp ==
    \A message \in CheckedQuoteEntryGrpComp :
        LET read == DecodeQuoteEntryGrpComp(EncodeQuoteEntryGrpComp(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Mass Quote Request decodes back to what was encoded, and leaves nothing over *)
RoundTripMassQuoteRequest ==
    \A message \in CheckedMassQuoteRequest :
        LET read == DecodeMassQuoteRequest(EncodeMassQuoteRequest(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Request Header Comp decodes back to what was encoded, and leaves nothing over *)
RoundTripRequestHeaderComp17 ==
    \A message \in CheckedRequestHeaderComp17 :
        LET read == DecodeRequestHeaderComp17(EncodeRequestHeaderComp17(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Modify Order Request decodes back to what was encoded, and leaves nothing over *)
RoundTripModifyOrderRequest ==
    \A message \in CheckedModifyOrderRequest :
        LET read == DecodeModifyOrderRequest(EncodeModifyOrderRequest(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Request Header Comp decodes back to what was encoded, and leaves nothing over *)
RoundTripRequestHeaderComp18 ==
    \A message \in CheckedRequestHeaderComp18 :
        LET read == DecodeRequestHeaderComp18(EncodeRequestHeaderComp18(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Modify Order Short Request decodes back to what was encoded, and leaves nothing over *)
RoundTripModifyOrderShortRequest ==
    \A message \in CheckedModifyOrderShortRequest :
        LET read == DecodeModifyOrderShortRequest(EncodeModifyOrderShortRequest(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Request Header Comp decodes back to what was encoded, and leaves nothing over *)
RoundTripRequestHeaderComp19 ==
    \A message \in CheckedRequestHeaderComp19 :
        LET read == DecodeRequestHeaderComp19(EncodeRequestHeaderComp19(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Modify Order Single Request decodes back to what was encoded, and leaves nothing over *)
RoundTripModifyOrderSingleRequest ==
    \A message \in CheckedModifyOrderSingleRequest :
        LET read == DecodeModifyOrderSingleRequest(EncodeModifyOrderSingleRequest(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Request Header Comp decodes back to what was encoded, and leaves nothing over *)
RoundTripRequestHeaderComp20 ==
    \A message \in CheckedRequestHeaderComp20 :
        LET read == DecodeRequestHeaderComp20(EncodeRequestHeaderComp20(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Modify Order Single Short Request decodes back to what was encoded, and leaves nothing over *)
RoundTripModifyOrderSingleShortRequest ==
    \A message \in CheckedModifyOrderSingleShortRequest :
        LET read == DecodeModifyOrderSingleShortRequest(EncodeModifyOrderSingleShortRequest(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Request Header Comp decodes back to what was encoded, and leaves nothing over *)
RoundTripRequestHeaderComp21 ==
    \A message \in CheckedRequestHeaderComp21 :
        LET read == DecodeRequestHeaderComp21(EncodeRequestHeaderComp21(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Side Alloc Grp Comp decodes back to what was encoded, and leaves nothing over *)
RoundTripSideAllocGrpComp2 ==
    \A message \in CheckedSideAllocGrpComp2 :
        LET read == DecodeSideAllocGrpComp2(EncodeSideAllocGrpComp2(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Modify Tes Trade Request decodes back to what was encoded, and leaves nothing over *)
RoundTripModifyTesTradeRequest ==
    \A message \in CheckedModifyTesTradeRequest :
        LET read == DecodeModifyTesTradeRequest(EncodeModifyTesTradeRequest(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Request Header Comp decodes back to what was encoded, and leaves nothing over *)
RoundTripRequestHeaderComp22 ==
    \A message \in CheckedRequestHeaderComp22 :
        LET read == DecodeRequestHeaderComp22(EncodeRequestHeaderComp22(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every New Order Request decodes back to what was encoded, and leaves nothing over *)
RoundTripNewOrderRequest ==
    \A message \in CheckedNewOrderRequest :
        LET read == DecodeNewOrderRequest(EncodeNewOrderRequest(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Request Header Comp decodes back to what was encoded, and leaves nothing over *)
RoundTripRequestHeaderComp23 ==
    \A message \in CheckedRequestHeaderComp23 :
        LET read == DecodeRequestHeaderComp23(EncodeRequestHeaderComp23(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every New Order Short Request decodes back to what was encoded, and leaves nothing over *)
RoundTripNewOrderShortRequest ==
    \A message \in CheckedNewOrderShortRequest :
        LET read == DecodeNewOrderShortRequest(EncodeNewOrderShortRequest(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Request Header Comp decodes back to what was encoded, and leaves nothing over *)
RoundTripRequestHeaderComp24 ==
    \A message \in CheckedRequestHeaderComp24 :
        LET read == DecodeRequestHeaderComp24(EncodeRequestHeaderComp24(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every New Order Single Request decodes back to what was encoded, and leaves nothing over *)
RoundTripNewOrderSingleRequest ==
    \A message \in CheckedNewOrderSingleRequest :
        LET read == DecodeNewOrderSingleRequest(EncodeNewOrderSingleRequest(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Request Header Comp decodes back to what was encoded, and leaves nothing over *)
RoundTripRequestHeaderComp25 ==
    \A message \in CheckedRequestHeaderComp25 :
        LET read == DecodeRequestHeaderComp25(EncodeRequestHeaderComp25(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every New Order Single Short Request decodes back to what was encoded, and leaves nothing over *)
RoundTripNewOrderSingleShortRequest ==
    \A message \in CheckedNewOrderSingleShortRequest :
        LET read == DecodeNewOrderSingleShortRequest(EncodeNewOrderSingleShortRequest(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Request Header Comp decodes back to what was encoded, and leaves nothing over *)
RoundTripRequestHeaderComp26 ==
    \A message \in CheckedRequestHeaderComp26 :
        LET read == DecodeRequestHeaderComp26(EncodeRequestHeaderComp26(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Side Alloc Otc Grp Comp decodes back to what was encoded, and leaves nothing over *)
RoundTripSideAllocOtcGrpComp ==
    \A message \in CheckedSideAllocOtcGrpComp :
        LET read == DecodeSideAllocOtcGrpComp(EncodeSideAllocOtcGrpComp(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Otc Upload Request decodes back to what was encoded, and leaves nothing over *)
RoundTripOtcUploadRequest ==
    \A message \in CheckedOtcUploadRequest :
        LET read == DecodeOtcUploadRequest(EncodeOtcUploadRequest(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Request Header Comp decodes back to what was encoded, and leaves nothing over *)
RoundTripRequestHeaderComp27 ==
    \A message \in CheckedRequestHeaderComp27 :
        LET read == DecodeRequestHeaderComp27(EncodeRequestHeaderComp27(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Ping Request decodes back to what was encoded, and leaves nothing over *)
RoundTripPingRequest ==
    \A message \in CheckedPingRequest :
        LET read == DecodePingRequest(EncodePingRequest(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Request Header Comp decodes back to what was encoded, and leaves nothing over *)
RoundTripRequestHeaderComp28 ==
    \A message \in CheckedRequestHeaderComp28 :
        LET read == DecodeRequestHeaderComp28(EncodeRequestHeaderComp28(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Risk Limit Amount Grp Comp decodes back to what was encoded, and leaves nothing over *)
RoundTripRiskLimitAmountGrpComp ==
    \A message \in CheckedRiskLimitAmountGrpComp :
        LET read == DecodeRiskLimitAmountGrpComp(EncodeRiskLimitAmountGrpComp(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Pre Trade Risk Limits Definition Request decodes back to what was encoded, and leaves nothing over *)
RoundTripPreTradeRiskLimitsDefinitionRequest ==
    \A message \in CheckedPreTradeRiskLimitsDefinitionRequest :
        LET read == DecodePreTradeRiskLimitsDefinitionRequest(EncodePreTradeRiskLimitsDefinitionRequest(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Request Header Comp decodes back to what was encoded, and leaves nothing over *)
RoundTripRequestHeaderComp29 ==
    \A message \in CheckedRequestHeaderComp29 :
        LET read == DecodeRequestHeaderComp29(EncodeRequestHeaderComp29(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Quote Activation Request decodes back to what was encoded, and leaves nothing over *)
RoundTripQuoteActivationRequest ==
    \A message \in CheckedQuoteActivationRequest :
        LET read == DecodeQuoteActivationRequest(EncodeQuoteActivationRequest(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Request Header Comp decodes back to what was encoded, and leaves nothing over *)
RoundTripRequestHeaderComp30 ==
    \A message \in CheckedRequestHeaderComp30 :
        LET read == DecodeRequestHeaderComp30(EncodeRequestHeaderComp30(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Rfq Request decodes back to what was encoded, and leaves nothing over *)
RoundTripRfqRequest ==
    \A message \in CheckedRfqRequest :
        LET read == DecodeRfqRequest(EncodeRfqRequest(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Request Header Comp decodes back to what was encoded, and leaves nothing over *)
RoundTripRequestHeaderComp31 ==
    \A message \in CheckedRequestHeaderComp31 :
        LET read == DecodeRequestHeaderComp31(EncodeRequestHeaderComp31(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Retransmit Me Message Request decodes back to what was encoded, and leaves nothing over *)
RoundTripRetransmitMeMessageRequest ==
    \A message \in CheckedRetransmitMeMessageRequest :
        LET read == DecodeRetransmitMeMessageRequest(EncodeRetransmitMeMessageRequest(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Request Header Comp decodes back to what was encoded, and leaves nothing over *)
RoundTripRequestHeaderComp32 ==
    \A message \in CheckedRequestHeaderComp32 :
        LET read == DecodeRequestHeaderComp32(EncodeRequestHeaderComp32(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Retransmit Request decodes back to what was encoded, and leaves nothing over *)
RoundTripRetransmitRequest ==
    \A message \in CheckedRetransmitRequest :
        LET read == DecodeRetransmitRequest(EncodeRetransmitRequest(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Request Header Comp decodes back to what was encoded, and leaves nothing over *)
RoundTripRequestHeaderComp33 ==
    \A message \in CheckedRequestHeaderComp33 :
        LET read == DecodeRequestHeaderComp33(EncodeRequestHeaderComp33(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Reverse Tes Trade Request decodes back to what was encoded, and leaves nothing over *)
RoundTripReverseTesTradeRequest ==
    \A message \in CheckedReverseTesTradeRequest :
        LET read == DecodeReverseTesTradeRequest(EncodeReverseTesTradeRequest(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Request Header Comp decodes back to what was encoded, and leaves nothing over *)
RoundTripRequestHeaderComp34 ==
    \A message \in CheckedRequestHeaderComp34 :
        LET read == DecodeRequestHeaderComp34(EncodeRequestHeaderComp34(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Single Quote Request decodes back to what was encoded, and leaves nothing over *)
RoundTripSingleQuoteRequest ==
    \A message \in CheckedSingleQuoteRequest :
        LET read == DecodeSingleQuoteRequest(EncodeSingleQuoteRequest(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Request Header Comp decodes back to what was encoded, and leaves nothing over *)
RoundTripRequestHeaderComp35 ==
    \A message \in CheckedRequestHeaderComp35 :
        LET read == DecodeRequestHeaderComp35(EncodeRequestHeaderComp35(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Specialist Rfq Reject Request decodes back to what was encoded, and leaves nothing over *)
RoundTripSpecialistRfqRejectRequest ==
    \A message \in CheckedSpecialistRfqRejectRequest :
        LET read == DecodeSpecialistRfqRejectRequest(EncodeSpecialistRfqRejectRequest(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Request Header Comp decodes back to what was encoded, and leaves nothing over *)
RoundTripRequestHeaderComp36 ==
    \A message \in CheckedRequestHeaderComp36 :
        LET read == DecodeRequestHeaderComp36(EncodeRequestHeaderComp36(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Specialist Rfq Reply Request decodes back to what was encoded, and leaves nothing over *)
RoundTripSpecialistRfqReplyRequest ==
    \A message \in CheckedSpecialistRfqReplyRequest :
        LET read == DecodeSpecialistRfqReplyRequest(EncodeSpecialistRfqReplyRequest(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Request Header Comp decodes back to what was encoded, and leaves nothing over *)
RoundTripRequestHeaderComp37 ==
    \A message \in CheckedRequestHeaderComp37 :
        LET read == DecodeRequestHeaderComp37(EncodeRequestHeaderComp37(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Specialist Security State Change Request decodes back to what was encoded, and leaves nothing over *)
RoundTripSpecialistSecurityStateChangeRequest ==
    \A message \in CheckedSpecialistSecurityStateChangeRequest :
        LET read == DecodeSpecialistSecurityStateChangeRequest(EncodeSpecialistSecurityStateChangeRequest(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Request Header Comp decodes back to what was encoded, and leaves nothing over *)
RoundTripRequestHeaderComp38 ==
    \A message \in CheckedRequestHeaderComp38 :
        LET read == DecodeRequestHeaderComp38(EncodeRequestHeaderComp38(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Subscribe Request decodes back to what was encoded, and leaves nothing over *)
RoundTripSubscribeRequest ==
    \A message \in CheckedSubscribeRequest :
        LET read == DecodeSubscribeRequest(EncodeSubscribeRequest(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Request Header Comp decodes back to what was encoded, and leaves nothing over *)
RoundTripRequestHeaderComp39 ==
    \A message \in CheckedRequestHeaderComp39 :
        LET read == DecodeRequestHeaderComp39(EncodeRequestHeaderComp39(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Unsubscribe Request decodes back to what was encoded, and leaves nothing over *)
RoundTripUnsubscribeRequest ==
    \A message \in CheckedUnsubscribeRequest :
        LET read == DecodeUnsubscribeRequest(EncodeUnsubscribeRequest(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Request Header Comp decodes back to what was encoded, and leaves nothing over *)
RoundTripRequestHeaderComp40 ==
    \A message \in CheckedRequestHeaderComp40 :
        LET read == DecodeRequestHeaderComp40(EncodeRequestHeaderComp40(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every User Login Request decodes back to what was encoded, and leaves nothing over *)
RoundTripUserLoginRequest ==
    \A message \in CheckedUserLoginRequest :
        LET read == DecodeUserLoginRequest(EncodeUserLoginRequest(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Request Header Comp decodes back to what was encoded, and leaves nothing over *)
RoundTripRequestHeaderComp41 ==
    \A message \in CheckedRequestHeaderComp41 :
        LET read == DecodeRequestHeaderComp41(EncodeRequestHeaderComp41(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every User Login Request Encrypted decodes back to what was encoded, and leaves nothing over *)
RoundTripUserLoginRequestEncrypted ==
    \A message \in CheckedUserLoginRequestEncrypted :
        LET read == DecodeUserLoginRequestEncrypted(EncodeUserLoginRequestEncrypted(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Request Header Comp decodes back to what was encoded, and leaves nothing over *)
RoundTripRequestHeaderComp42 ==
    \A message \in CheckedRequestHeaderComp42 :
        LET read == DecodeRequestHeaderComp42(EncodeRequestHeaderComp42(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every User Logout Request decodes back to what was encoded, and leaves nothing over *)
RoundTripUserLogoutRequest ==
    \A message \in CheckedUserLogoutRequest :
        LET read == DecodeUserLogoutRequest(EncodeUserLogoutRequest(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Request Header Comp decodes back to what was encoded, and leaves nothing over *)
RoundTripRequestHeaderComp43 ==
    \A message \in CheckedRequestHeaderComp43 :
        LET read == DecodeRequestHeaderComp43(EncodeRequestHeaderComp43(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Xetra En Light Delete All Quote Request decodes back to what was encoded, and leaves nothing over *)
RoundTripXetraEnLightDeleteAllQuoteRequest ==
    \A message \in CheckedXetraEnLightDeleteAllQuoteRequest :
        LET read == DecodeXetraEnLightDeleteAllQuoteRequest(EncodeXetraEnLightDeleteAllQuoteRequest(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Request Header Comp decodes back to what was encoded, and leaves nothing over *)
RoundTripRequestHeaderComp44 ==
    \A message \in CheckedRequestHeaderComp44 :
        LET read == DecodeRequestHeaderComp44(EncodeRequestHeaderComp44(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Xetra En Light Enter Quote Request decodes back to what was encoded, and leaves nothing over *)
RoundTripXetraEnLightEnterQuoteRequest ==
    \A message \in CheckedXetraEnLightEnterQuoteRequest :
        LET read == DecodeXetraEnLightEnterQuoteRequest(EncodeXetraEnLightEnterQuoteRequest(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Request Header Comp decodes back to what was encoded, and leaves nothing over *)
RoundTripRequestHeaderComp45 ==
    \A message \in CheckedRequestHeaderComp45 :
        LET read == DecodeRequestHeaderComp45(EncodeRequestHeaderComp45(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Xetra En Light Hit Quote Request decodes back to what was encoded, and leaves nothing over *)
RoundTripXetraEnLightHitQuoteRequest ==
    \A message \in CheckedXetraEnLightHitQuoteRequest :
        LET read == DecodeXetraEnLightHitQuoteRequest(EncodeXetraEnLightHitQuoteRequest(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Request Header Comp decodes back to what was encoded, and leaves nothing over *)
RoundTripRequestHeaderComp46 ==
    \A message \in CheckedRequestHeaderComp46 :
        LET read == DecodeRequestHeaderComp46(EncodeRequestHeaderComp46(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Xetra En Light Target Parties Comp decodes back to what was encoded, and leaves nothing over *)
RoundTripXetraEnLightTargetPartiesComp ==
    \A message \in CheckedXetraEnLightTargetPartiesComp :
        LET read == DecodeXetraEnLightTargetPartiesComp(EncodeXetraEnLightTargetPartiesComp(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Xetra En Light Open Negotiation Request decodes back to what was encoded, and leaves nothing over *)
RoundTripXetraEnLightOpenNegotiationRequest ==
    \A message \in CheckedXetraEnLightOpenNegotiationRequest :
        LET read == DecodeXetraEnLightOpenNegotiationRequest(EncodeXetraEnLightOpenNegotiationRequest(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Request Header Comp decodes back to what was encoded, and leaves nothing over *)
RoundTripRequestHeaderComp47 ==
    \A message \in CheckedRequestHeaderComp47 :
        LET read == DecodeRequestHeaderComp47(EncodeRequestHeaderComp47(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Xetra En Light Quote Snapshot Request decodes back to what was encoded, and leaves nothing over *)
RoundTripXetraEnLightQuoteSnapshotRequest ==
    \A message \in CheckedXetraEnLightQuoteSnapshotRequest :
        LET read == DecodeXetraEnLightQuoteSnapshotRequest(EncodeXetraEnLightQuoteSnapshotRequest(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Request Header Comp decodes back to what was encoded, and leaves nothing over *)
RoundTripRequestHeaderComp48 ==
    \A message \in CheckedRequestHeaderComp48 :
        LET read == DecodeRequestHeaderComp48(EncodeRequestHeaderComp48(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Xetra En Light Quoting Status Request decodes back to what was encoded, and leaves nothing over *)
RoundTripXetraEnLightQuotingStatusRequest ==
    \A message \in CheckedXetraEnLightQuotingStatusRequest :
        LET read == DecodeXetraEnLightQuotingStatusRequest(EncodeXetraEnLightQuotingStatusRequest(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Request Header Comp decodes back to what was encoded, and leaves nothing over *)
RoundTripRequestHeaderComp49 ==
    \A message \in CheckedRequestHeaderComp49 :
        LET read == DecodeRequestHeaderComp49(EncodeRequestHeaderComp49(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Xetra En Light Target Parties Comp decodes back to what was encoded, and leaves nothing over *)
RoundTripXetraEnLightTargetPartiesComp2 ==
    \A message \in CheckedXetraEnLightTargetPartiesComp2 :
        LET read == DecodeXetraEnLightTargetPartiesComp2(EncodeXetraEnLightTargetPartiesComp2(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Xetra En Light Update Negotiation Request decodes back to what was encoded, and leaves nothing over *)
RoundTripXetraEnLightUpdateNegotiationRequest ==
    \A message \in CheckedXetraEnLightUpdateNegotiationRequest :
        LET read == DecodeXetraEnLightUpdateNegotiationRequest(EncodeXetraEnLightUpdateNegotiationRequest(message))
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

(* A Client Payload is selected by the Template Id it is written under *)
SelectsClientPayload ==
    \A message \in CheckedClientPayload :
        LET sent == EncodeClientPayload(message)
            read == DecodeClientPayload(message.tag, sent)
        IN  read.ok /\ read.value.tag = message.tag

(* Body Len is written from the bytes it frames *)
FramesClientMessage ==
    \A message \in CheckedClientMessage :
        LET bytes == EncodeClientMessage(message)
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

(* Request Header Comp laid out: what each field holds, and the bytes the model sends it as *)
LaidRequestHeaderComp ==
    << [ value |-> [ msgSeqNum   |-> Placed(1, 4),
                     senderSubId |-> Placed(5, 4) ],
         sent  |-> Placed(1, 8) ] >>

(* Request Header Comp writes every byte where the model places it, and reads it from there *)
LayoutRequestHeaderComp ==
    \A at \in DOMAIN LaidRequestHeaderComp :
        LET laid == LaidRequestHeaderComp[at]
            read == DecodeRequestHeaderComp(laid.sent)
        IN  /\ EncodeRequestHeaderComp(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Approve Tes Trade Request laid out: what each field holds, and the bytes the model sends it as *)
LaidApproveTesTradeRequest ==
    << [ value |-> [ networkMsgId                            |-> Placed(1, 8),
                     pad2                                    |-> Placed(9, 2),
                     requestHeaderComp                       |-> LaidRequestHeaderComp[1].value,
                     partyIdClientId                         |-> Placed(19, 8),
                     partyIdInvestmentDecisionMaker          |-> Placed(27, 8),
                     executingTrader                         |-> Placed(35, 8),
                     allocQty                                |-> Placed(43, 8),
                     packageId                               |-> Placed(51, 4),
                     allocId                                 |-> Placed(55, 4),
                     tesExecId                               |-> Placed(59, 4),
                     marketSegmentId                         |-> Placed(63, 4),
                     trdType                                 |-> Placed(67, 2),
                     tradingCapacity                         |-> Placed(69, 1),
                     tradeReportType                         |-> Placed(70, 1),
                     side                                    |-> Placed(71, 1),
                     valueCheckTypeValue                     |-> Placed(72, 1),
                     valueCheckTypeQuantity                  |-> Placed(73, 1),
                     orderAttributeLiquidityProvision        |-> Placed(74, 1),
                     partyIdInvestmentDecisionMakerQualifier |-> Placed(75, 1),
                     executingTraderQualifier                |-> Placed(76, 1),
                     orderOrigination                        |-> Placed(77, 1),
                     tradeReportId                           |-> Placed(78, 20),
                     partyExecutingFirm                      |-> Placed(98, 5),
                     partyExecutingTrader                    |-> Placed(103, 6),
                     freeText1                               |-> Placed(109, 12),
                     freeText2                               |-> Placed(121, 12),
                     freeText4                               |-> Placed(133, 16),
                     pad6                                    |-> Placed(149, 6) ],
         sent  |-> Placed(1, 10) \o LaidRequestHeaderComp[1].sent \o Placed(19, 136) ] >>

(* Approve Tes Trade Request writes every byte where the model places it, and reads it from there *)
LayoutApproveTesTradeRequest ==
    \A at \in DOMAIN LaidApproveTesTradeRequest :
        LET laid == LaidApproveTesTradeRequest[at]
            read == DecodeApproveTesTradeRequest(laid.sent)
        IN  /\ EncodeApproveTesTradeRequest(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Request Header Comp laid out: what each field holds, and the bytes the model sends it as *)
LaidRequestHeaderComp2 ==
    << [ value |-> [ msgSeqNum   |-> Placed(1, 4),
                     senderSubId |-> Placed(5, 4) ],
         sent  |-> Placed(1, 8) ] >>

(* Request Header Comp writes every byte where the model places it, and reads it from there *)
LayoutRequestHeaderComp2 ==
    \A at \in DOMAIN LaidRequestHeaderComp2 :
        LET laid == LaidRequestHeaderComp2[at]
            read == DecodeRequestHeaderComp2(laid.sent)
        IN  /\ EncodeRequestHeaderComp2(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Cross Request laid out: what each field holds, and the bytes the model sends it as *)
LaidCrossRequest ==
    << [ value |-> [ networkMsgId      |-> Placed(1, 8),
                     pad2              |-> Placed(9, 2),
                     requestHeaderComp |-> LaidRequestHeaderComp2[1].value,
                     securityId        |-> Placed(19, 8),
                     orderQty          |-> Placed(27, 8),
                     marketSegmentId   |-> Placed(35, 4),
                     pad4              |-> Placed(39, 4) ],
         sent  |-> Placed(1, 10) \o LaidRequestHeaderComp2[1].sent \o Placed(19, 24) ] >>

(* Cross Request writes every byte where the model places it, and reads it from there *)
LayoutCrossRequest ==
    \A at \in DOMAIN LaidCrossRequest :
        LET laid == LaidCrossRequest[at]
            read == DecodeCrossRequest(laid.sent)
        IN  /\ EncodeCrossRequest(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Request Header Comp laid out: what each field holds, and the bytes the model sends it as *)
LaidRequestHeaderComp3 ==
    << [ value |-> [ msgSeqNum   |-> Placed(1, 4),
                     senderSubId |-> Placed(5, 4) ],
         sent  |-> Placed(1, 8) ] >>

(* Request Header Comp writes every byte where the model places it, and reads it from there *)
LayoutRequestHeaderComp3 ==
    \A at \in DOMAIN LaidRequestHeaderComp3 :
        LET laid == LaidRequestHeaderComp3[at]
            read == DecodeRequestHeaderComp3(laid.sent)
        IN  /\ EncodeRequestHeaderComp3(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Delete All Order Request laid out: what each field holds, and the bytes the model sends it as *)
LaidDeleteAllOrderRequest ==
    << [ value |-> [ networkMsgId                            |-> Placed(1, 8),
                     pad2                                    |-> Placed(9, 2),
                     requestHeaderComp                       |-> LaidRequestHeaderComp3[1].value,
                     securityId                              |-> Placed(19, 8),
                     price                                   |-> Placed(27, 8),
                     partyIdInvestmentDecisionMaker          |-> Placed(35, 8),
                     executingTrader                         |-> Placed(43, 8),
                     marketSegmentId                         |-> Placed(51, 4),
                     targetPartyIdSessionId                  |-> Placed(55, 4),
                     targetPartyIdExecutingTrader            |-> Placed(59, 4),
                     side                                    |-> Placed(63, 1),
                     orderOrigination                        |-> Placed(64, 1),
                     partyIdInvestmentDecisionMakerQualifier |-> Placed(65, 1),
                     executingTraderQualifier                |-> Placed(66, 1) ],
         sent  |-> Placed(1, 10) \o LaidRequestHeaderComp3[1].sent \o Placed(19, 48) ] >>

(* Delete All Order Request writes every byte where the model places it, and reads it from there *)
LayoutDeleteAllOrderRequest ==
    \A at \in DOMAIN LaidDeleteAllOrderRequest :
        LET laid == LaidDeleteAllOrderRequest[at]
            read == DecodeDeleteAllOrderRequest(laid.sent)
        IN  /\ EncodeDeleteAllOrderRequest(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Request Header Comp laid out: what each field holds, and the bytes the model sends it as *)
LaidRequestHeaderComp4 ==
    << [ value |-> [ msgSeqNum   |-> Placed(1, 4),
                     senderSubId |-> Placed(5, 4) ],
         sent  |-> Placed(1, 8) ] >>

(* Request Header Comp writes every byte where the model places it, and reads it from there *)
LayoutRequestHeaderComp4 ==
    \A at \in DOMAIN LaidRequestHeaderComp4 :
        LET laid == LaidRequestHeaderComp4[at]
            read == DecodeRequestHeaderComp4(laid.sent)
        IN  /\ EncodeRequestHeaderComp4(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Delete All Quote Request laid out: what each field holds, and the bytes the model sends it as *)
LaidDeleteAllQuoteRequest ==
    << [ value |-> [ networkMsgId                            |-> Placed(1, 8),
                     pad2                                    |-> Placed(9, 2),
                     requestHeaderComp                       |-> LaidRequestHeaderComp4[1].value,
                     partyIdInvestmentDecisionMaker          |-> Placed(19, 8),
                     executingTrader                         |-> Placed(27, 8),
                     marketSegmentId                         |-> Placed(35, 4),
                     targetPartyIdSessionId                  |-> Placed(39, 4),
                     partyIdInvestmentDecisionMakerQualifier |-> Placed(43, 1),
                     executingTraderQualifier                |-> Placed(44, 1),
                     pad6                                    |-> Placed(45, 6) ],
         sent  |-> Placed(1, 10) \o LaidRequestHeaderComp4[1].sent \o Placed(19, 32) ] >>

(* Delete All Quote Request writes every byte where the model places it, and reads it from there *)
LayoutDeleteAllQuoteRequest ==
    \A at \in DOMAIN LaidDeleteAllQuoteRequest :
        LET laid == LaidDeleteAllQuoteRequest[at]
            read == DecodeDeleteAllQuoteRequest(laid.sent)
        IN  /\ EncodeDeleteAllQuoteRequest(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Request Header Comp laid out: what each field holds, and the bytes the model sends it as *)
LaidRequestHeaderComp5 ==
    << [ value |-> [ msgSeqNum   |-> Placed(1, 4),
                     senderSubId |-> Placed(5, 4) ],
         sent  |-> Placed(1, 8) ] >>

(* Request Header Comp writes every byte where the model places it, and reads it from there *)
LayoutRequestHeaderComp5 ==
    \A at \in DOMAIN LaidRequestHeaderComp5 :
        LET laid == LaidRequestHeaderComp5[at]
            read == DecodeRequestHeaderComp5(laid.sent)
        IN  /\ EncodeRequestHeaderComp5(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Delete Order Single Request laid out: what each field holds, and the bytes the model sends it as *)
LaidDeleteOrderSingleRequest ==
    << [ value |-> [ networkMsgId                            |-> Placed(1, 8),
                     pad2                                    |-> Placed(9, 2),
                     requestHeaderComp                       |-> LaidRequestHeaderComp5[1].value,
                     orderId                                 |-> Placed(19, 8),
                     clOrdId                                 |-> Placed(27, 8),
                     origClOrdId                             |-> Placed(35, 8),
                     securityId                              |-> Placed(43, 8),
                     partyIdInvestmentDecisionMaker          |-> Placed(51, 8),
                     executingTrader                         |-> Placed(59, 8),
                     marketSegmentId                         |-> Placed(67, 4),
                     targetPartyIdSessionId                  |-> Placed(71, 4),
                     orderOrigination                        |-> Placed(75, 1),
                     partyIdInvestmentDecisionMakerQualifier |-> Placed(76, 1),
                     executingTraderQualifier                |-> Placed(77, 1),
                     fixClOrdId                              |-> Placed(78, 20),
                     partyExecutingFirm                      |-> Placed(98, 5),
                     partyExecutingTrader                    |-> Placed(103, 6),
                     pad6                                    |-> Placed(109, 6) ],
         sent  |-> Placed(1, 10) \o LaidRequestHeaderComp5[1].sent \o Placed(19, 96) ] >>

(* Delete Order Single Request writes every byte where the model places it, and reads it from there *)
LayoutDeleteOrderSingleRequest ==
    \A at \in DOMAIN LaidDeleteOrderSingleRequest :
        LET laid == LaidDeleteOrderSingleRequest[at]
            read == DecodeDeleteOrderSingleRequest(laid.sent)
        IN  /\ EncodeDeleteOrderSingleRequest(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Request Header Comp laid out: what each field holds, and the bytes the model sends it as *)
LaidRequestHeaderComp6 ==
    << [ value |-> [ msgSeqNum   |-> Placed(1, 4),
                     senderSubId |-> Placed(5, 4) ],
         sent  |-> Placed(1, 8) ] >>

(* Request Header Comp writes every byte where the model places it, and reads it from there *)
LayoutRequestHeaderComp6 ==
    \A at \in DOMAIN LaidRequestHeaderComp6 :
        LET laid == LaidRequestHeaderComp6[at]
            read == DecodeRequestHeaderComp6(laid.sent)
        IN  /\ EncodeRequestHeaderComp6(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Delete Tes Trade Request laid out: what each field holds, and the bytes the model sends it as *)
LaidDeleteTesTradeRequest ==
    << [ value |-> [ networkMsgId      |-> Placed(1, 8),
                     pad2              |-> Placed(9, 2),
                     requestHeaderComp |-> LaidRequestHeaderComp6[1].value,
                     packageId         |-> Placed(19, 4),
                     marketSegmentId   |-> Placed(23, 4),
                     tesExecId         |-> Placed(27, 4),
                     trdType           |-> Placed(31, 2),
                     tradeReportType   |-> Placed(33, 1),
                     tradeReportId     |-> Placed(34, 20),
                     pad5              |-> Placed(54, 5) ],
         sent  |-> Placed(1, 10) \o LaidRequestHeaderComp6[1].sent \o Placed(19, 40) ] >>

(* Delete Tes Trade Request writes every byte where the model places it, and reads it from there *)
LayoutDeleteTesTradeRequest ==
    \A at \in DOMAIN LaidDeleteTesTradeRequest :
        LET laid == LaidDeleteTesTradeRequest[at]
            read == DecodeDeleteTesTradeRequest(laid.sent)
        IN  /\ EncodeDeleteTesTradeRequest(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Request Header Comp laid out: what each field holds, and the bytes the model sends it as *)
LaidRequestHeaderComp7 ==
    << [ value |-> [ msgSeqNum   |-> Placed(1, 4),
                     senderSubId |-> Placed(5, 4) ],
         sent  |-> Placed(1, 8) ] >>

(* Request Header Comp writes every byte where the model places it, and reads it from there *)
LayoutRequestHeaderComp7 ==
    \A at \in DOMAIN LaidRequestHeaderComp7 :
        LET laid == LaidRequestHeaderComp7[at]
            read == DecodeRequestHeaderComp7(laid.sent)
        IN  /\ EncodeRequestHeaderComp7(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Side Alloc Grp Comp laid out: what each field holds, and the bytes the model sends it as *)
LaidSideAllocGrpComp ==
    << [ value |-> [ allocQty             |-> Placed(1, 8),
                     individualAllocId    |-> Placed(9, 4),
                     tesEnrichmentRuleId  |-> Placed(13, 4),
                     side                 |-> Placed(17, 1),
                     partyExecutingFirm   |-> Placed(18, 5),
                     partyExecutingTrader |-> Placed(23, 6),
                     pad4                 |-> Placed(29, 4) ],
         sent  |-> Placed(1, 32) ] >>

(* Side Alloc Grp Comp writes every byte where the model places it, and reads it from there *)
LayoutSideAllocGrpComp ==
    \A at \in DOMAIN LaidSideAllocGrpComp :
        LET laid == LaidSideAllocGrpComp[at]
            read == DecodeSideAllocGrpComp(laid.sent)
        IN  /\ EncodeSideAllocGrpComp(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Enter Tes Trade Request laid out: what each field holds, and the bytes the model sends it as *)
LaidEnterTesTradeRequest ==
    << [ value |-> [ networkMsgId          |-> Placed(1, 8),
                     pad2                  |-> Placed(9, 2),
                     requestHeaderComp     |-> LaidRequestHeaderComp7[1].value,
                     securityId            |-> Placed(19, 8),
                     lastPx                |-> Placed(27, 8),
                     transBkdTime          |-> Placed(35, 8),
                     settlCurrFxRate       |-> Placed(43, 8),
                     marketSegmentId       |-> Placed(51, 4),
                     settlDate             |-> Placed(55, 4),
                     trdType               |-> Placed(59, 2),
                     tradeReportType       |-> Placed(61, 1),
                     tradePublishIndicator |-> Placed(62, 1),
                     tradeReportText       |-> Placed(64, 20),
                     tradeReportId         |-> Placed(84, 20),
                     pad3                  |-> Placed(104, 3),
                     sideAllocGrpComp      |-> <<LaidSideAllocGrpComp[1].value, LaidSideAllocGrpComp[1].value>> ],
         sent  |-> Placed(1, 10) \o LaidRequestHeaderComp7[1].sent \o Placed(19, 44) \o <<2>> \o Placed(64, 43) \o LaidSideAllocGrpComp[1].sent \o LaidSideAllocGrpComp[1].sent ] >>

(* Enter Tes Trade Request writes every byte where the model places it, and reads it from there *)
LayoutEnterTesTradeRequest ==
    \A at \in DOMAIN LaidEnterTesTradeRequest :
        LET laid == LaidEnterTesTradeRequest[at]
            read == DecodeEnterTesTradeRequest(laid.sent)
        IN  /\ EncodeEnterTesTradeRequest(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Heartbeat laid out: what each field holds, and the bytes the model sends it as *)
LaidHeartbeat ==
    << [ value |-> [ networkMsgId |-> Placed(1, 8),
                     pad2         |-> Placed(9, 2) ],
         sent  |-> Placed(1, 10) ] >>

(* Heartbeat writes every byte where the model places it, and reads it from there *)
LayoutHeartbeat ==
    \A at \in DOMAIN LaidHeartbeat :
        LET laid == LaidHeartbeat[at]
            read == DecodeHeartbeat(laid.sent)
        IN  /\ EncodeHeartbeat(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Request Header Comp laid out: what each field holds, and the bytes the model sends it as *)
LaidRequestHeaderComp8 ==
    << [ value |-> [ msgSeqNum   |-> Placed(1, 4),
                     senderSubId |-> Placed(5, 4) ],
         sent  |-> Placed(1, 8) ] >>

(* Request Header Comp writes every byte where the model places it, and reads it from there *)
LayoutRequestHeaderComp8 ==
    \A at \in DOMAIN LaidRequestHeaderComp8 :
        LET laid == LaidRequestHeaderComp8[at]
            read == DecodeRequestHeaderComp8(laid.sent)
        IN  /\ EncodeRequestHeaderComp8(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Inquire Enrichment Rule Id List Request laid out: what each field holds, and the bytes the model sends it as *)
LaidInquireEnrichmentRuleIdListRequest ==
    << [ value |-> [ networkMsgId        |-> Placed(1, 8),
                     pad2                |-> Placed(9, 2),
                     requestHeaderComp   |-> LaidRequestHeaderComp8[1].value,
                     lastEntityProcessed |-> Placed(19, 16) ],
         sent  |-> Placed(1, 10) \o LaidRequestHeaderComp8[1].sent \o Placed(19, 16) ] >>

(* Inquire Enrichment Rule Id List Request writes every byte where the model places it, and reads it from there *)
LayoutInquireEnrichmentRuleIdListRequest ==
    \A at \in DOMAIN LaidInquireEnrichmentRuleIdListRequest :
        LET laid == LaidInquireEnrichmentRuleIdListRequest[at]
            read == DecodeInquireEnrichmentRuleIdListRequest(laid.sent)
        IN  /\ EncodeInquireEnrichmentRuleIdListRequest(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Request Header Comp laid out: what each field holds, and the bytes the model sends it as *)
LaidRequestHeaderComp9 ==
    << [ value |-> [ msgSeqNum   |-> Placed(1, 4),
                     senderSubId |-> Placed(5, 4) ],
         sent  |-> Placed(1, 8) ] >>

(* Request Header Comp writes every byte where the model places it, and reads it from there *)
LayoutRequestHeaderComp9 ==
    \A at \in DOMAIN LaidRequestHeaderComp9 :
        LET laid == LaidRequestHeaderComp9[at]
            read == DecodeRequestHeaderComp9(laid.sent)
        IN  /\ EncodeRequestHeaderComp9(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Inquire Pre Trade Risk Limits Request laid out: what each field holds, and the bytes the model sends it as *)
LaidInquirePreTradeRiskLimitsRequest ==
    << [ value |-> [ networkMsgId       |-> Placed(1, 8),
                     pad2               |-> Placed(9, 2),
                     requestHeaderComp  |-> LaidRequestHeaderComp9[1].value,
                     marketSegmentId    |-> Placed(19, 4),
                     partyExecutingUnit |-> Placed(23, 5),
                     riskLimitGroup     |-> Placed(28, 3),
                     pad4               |-> Placed(31, 4) ],
         sent  |-> Placed(1, 10) \o LaidRequestHeaderComp9[1].sent \o Placed(19, 16) ] >>

(* Inquire Pre Trade Risk Limits Request writes every byte where the model places it, and reads it from there *)
LayoutInquirePreTradeRiskLimitsRequest ==
    \A at \in DOMAIN LaidInquirePreTradeRiskLimitsRequest :
        LET laid == LaidInquirePreTradeRiskLimitsRequest[at]
            read == DecodeInquirePreTradeRiskLimitsRequest(laid.sent)
        IN  /\ EncodeInquirePreTradeRiskLimitsRequest(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Request Header Comp laid out: what each field holds, and the bytes the model sends it as *)
LaidRequestHeaderComp10 ==
    << [ value |-> [ msgSeqNum   |-> Placed(1, 4),
                     senderSubId |-> Placed(5, 4) ],
         sent  |-> Placed(1, 8) ] >>

(* Request Header Comp writes every byte where the model places it, and reads it from there *)
LayoutRequestHeaderComp10 ==
    \A at \in DOMAIN LaidRequestHeaderComp10 :
        LET laid == LaidRequestHeaderComp10[at]
            read == DecodeRequestHeaderComp10(laid.sent)
        IN  /\ EncodeRequestHeaderComp10(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Inquire Session List Request laid out: what each field holds, and the bytes the model sends it as *)
LaidInquireSessionListRequest ==
    << [ value |-> [ networkMsgId      |-> Placed(1, 8),
                     pad2              |-> Placed(9, 2),
                     requestHeaderComp |-> LaidRequestHeaderComp10[1].value ],
         sent  |-> Placed(1, 10) \o LaidRequestHeaderComp10[1].sent ] >>

(* Inquire Session List Request writes every byte where the model places it, and reads it from there *)
LayoutInquireSessionListRequest ==
    \A at \in DOMAIN LaidInquireSessionListRequest :
        LET laid == LaidInquireSessionListRequest[at]
            read == DecodeInquireSessionListRequest(laid.sent)
        IN  /\ EncodeInquireSessionListRequest(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Request Header Comp laid out: what each field holds, and the bytes the model sends it as *)
LaidRequestHeaderComp11 ==
    << [ value |-> [ msgSeqNum   |-> Placed(1, 4),
                     senderSubId |-> Placed(5, 4) ],
         sent  |-> Placed(1, 8) ] >>

(* Request Header Comp writes every byte where the model places it, and reads it from there *)
LayoutRequestHeaderComp11 ==
    \A at \in DOMAIN LaidRequestHeaderComp11 :
        LET laid == LaidRequestHeaderComp11[at]
            read == DecodeRequestHeaderComp11(laid.sent)
        IN  /\ EncodeRequestHeaderComp11(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Inquire User Request laid out: what each field holds, and the bytes the model sends it as *)
LaidInquireUserRequest ==
    << [ value |-> [ networkMsgId        |-> Placed(1, 8),
                     pad2                |-> Placed(9, 2),
                     requestHeaderComp   |-> LaidRequestHeaderComp11[1].value,
                     lastEntityProcessed |-> Placed(19, 16) ],
         sent  |-> Placed(1, 10) \o LaidRequestHeaderComp11[1].sent \o Placed(19, 16) ] >>

(* Inquire User Request writes every byte where the model places it, and reads it from there *)
LayoutInquireUserRequest ==
    \A at \in DOMAIN LaidInquireUserRequest :
        LET laid == LaidInquireUserRequest[at]
            read == DecodeInquireUserRequest(laid.sent)
        IN  /\ EncodeInquireUserRequest(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Request Header Comp laid out: what each field holds, and the bytes the model sends it as *)
LaidRequestHeaderComp12 ==
    << [ value |-> [ msgSeqNum   |-> Placed(1, 4),
                     senderSubId |-> Placed(5, 4) ],
         sent  |-> Placed(1, 8) ] >>

(* Request Header Comp writes every byte where the model places it, and reads it from there *)
LayoutRequestHeaderComp12 ==
    \A at \in DOMAIN LaidRequestHeaderComp12 :
        LET laid == LaidRequestHeaderComp12[at]
            read == DecodeRequestHeaderComp12(laid.sent)
        IN  /\ EncodeRequestHeaderComp12(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Security Status Event Grp Comp laid out: what each field holds, and the bytes the model sends it as *)
LaidSecurityStatusEventGrpComp ==
    << [ value |-> [ eventPx   |-> Placed(1, 8),
                     eventDate |-> Placed(9, 4),
                     eventType |-> Placed(13, 1),
                     pad3      |-> Placed(14, 3) ],
         sent  |-> Placed(1, 16) ] >>

(* Security Status Event Grp Comp writes every byte where the model places it, and reads it from there *)
LayoutSecurityStatusEventGrpComp ==
    \A at \in DOMAIN LaidSecurityStatusEventGrpComp :
        LET laid == LaidSecurityStatusEventGrpComp[at]
            read == DecodeSecurityStatusEventGrpComp(laid.sent)
        IN  /\ EncodeSecurityStatusEventGrpComp(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Issuer Security State Change Request laid out: what each field holds, and the bytes the model sends it as *)
LaidIssuerSecurityStateChangeRequest ==
    << [ value |-> [ networkMsgId               |-> Placed(1, 8),
                     pad2                       |-> Placed(9, 2),
                     requestHeaderComp          |-> LaidRequestHeaderComp12[1].value,
                     securityId                 |-> Placed(19, 8),
                     transactTime               |-> Placed(27, 8),
                     marketSegmentId            |-> Placed(35, 4),
                     securityStatus             |-> Placed(40, 1),
                     soldOutIndicator           |-> Placed(41, 1),
                     pad1                       |-> Placed(42, 1),
                     securityStatusEventGrpComp |-> <<LaidSecurityStatusEventGrpComp[1].value, LaidSecurityStatusEventGrpComp[1].value>> ],
         sent  |-> Placed(1, 10) \o LaidRequestHeaderComp12[1].sent \o Placed(19, 20) \o <<2>> \o Placed(40, 3) \o LaidSecurityStatusEventGrpComp[1].sent \o LaidSecurityStatusEventGrpComp[1].sent ] >>

(* Issuer Security State Change Request writes every byte where the model places it, and reads it from there *)
LayoutIssuerSecurityStateChangeRequest ==
    \A at \in DOMAIN LaidIssuerSecurityStateChangeRequest :
        LET laid == LaidIssuerSecurityStateChangeRequest[at]
            read == DecodeIssuerSecurityStateChangeRequest(laid.sent)
        IN  /\ EncodeIssuerSecurityStateChangeRequest(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Request Header Comp laid out: what each field holds, and the bytes the model sends it as *)
LaidRequestHeaderComp13 ==
    << [ value |-> [ msgSeqNum   |-> Placed(1, 4),
                     senderSubId |-> Placed(5, 4) ],
         sent  |-> Placed(1, 8) ] >>

(* Request Header Comp writes every byte where the model places it, and reads it from there *)
LayoutRequestHeaderComp13 ==
    \A at \in DOMAIN LaidRequestHeaderComp13 :
        LET laid == LaidRequestHeaderComp13[at]
            read == DecodeRequestHeaderComp13(laid.sent)
        IN  /\ EncodeRequestHeaderComp13(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Logon Request laid out: what each field holds, and the bytes the model sends it as *)
LaidLogonRequest ==
    LET first ==
            [ networkMsgId             |-> Placed(1, 8),
              pad2                     |-> Placed(9, 2),
              requestHeaderComp        |-> LaidRequestHeaderComp13[1].value,
              heartBtInt               |-> Placed(19, 4),
              partyIdSessionId         |-> Placed(23, 4),
              defaultCstmApplVerId     |-> Placed(27, 30),
              password                 |-> Placed(57, 32),
              applUsageOrders          |-> Placed(89, 1),
              applUsageQuotes          |-> Placed(90, 1),
              orderRoutingIndicator    |-> Placed(91, 1),
              fixEngineName            |-> Placed(92, 30),
              fixEngineVersion         |-> Placed(122, 30),
              fixEngineVendor          |-> Placed(152, 30),
              applicationSystemName    |-> Placed(182, 30),
              applicationSystemVersion |-> Placed(212, 30),
              applicationSystemVendor  |-> Placed(242, 30),
              pad3                     |-> Placed(272, 3) ]
    IN
    << [ value |-> first,
         sent  |-> Placed(1, 10) \o LaidRequestHeaderComp13[1].sent \o Placed(19, 256) ],
       [ value |-> [first EXCEPT !.networkMsgId = Paged(1, 8), !.pad2 = Paged(9, 2), !.heartBtInt = Paged(19, 4), !.partyIdSessionId = Paged(23, 4), !.defaultCstmApplVerId = Paged(27, 30), !.password = Paged(57, 32), !.applUsageOrders = Paged(89, 1), !.applUsageQuotes = Paged(90, 1), !.orderRoutingIndicator = Paged(91, 1), !.fixEngineName = Paged(92, 30), !.fixEngineVersion = Paged(122, 30), !.fixEngineVendor = Paged(152, 30), !.applicationSystemName = Paged(182, 30), !.applicationSystemVersion = Paged(212, 30), !.applicationSystemVendor = Paged(242, 30), !.pad3 = Paged(272, 3)],
         sent  |-> Paged(1, 10) \o LaidRequestHeaderComp13[1].sent \o Paged(19, 256) ] >>

(* Logon Request writes every byte where the model places it, and reads it from there *)
LayoutLogonRequest ==
    \A at \in DOMAIN LaidLogonRequest :
        LET laid == LaidLogonRequest[at]
            read == DecodeLogonRequest(laid.sent)
        IN  /\ EncodeLogonRequest(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Request Header Comp laid out: what each field holds, and the bytes the model sends it as *)
LaidRequestHeaderComp14 ==
    << [ value |-> [ msgSeqNum   |-> Placed(1, 4),
                     senderSubId |-> Placed(5, 4) ],
         sent  |-> Placed(1, 8) ] >>

(* Request Header Comp writes every byte where the model places it, and reads it from there *)
LayoutRequestHeaderComp14 ==
    \A at \in DOMAIN LaidRequestHeaderComp14 :
        LET laid == LaidRequestHeaderComp14[at]
            read == DecodeRequestHeaderComp14(laid.sent)
        IN  /\ EncodeRequestHeaderComp14(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Logon Request Encrypted laid out: what each field holds, and the bytes the model sends it as *)
LaidLogonRequestEncrypted ==
    LET first ==
            [ networkMsgId             |-> Placed(1, 8),
              pad2                     |-> Placed(9, 2),
              requestHeaderComp        |-> LaidRequestHeaderComp14[1].value,
              heartBtInt               |-> Placed(19, 4),
              partyIdSessionId         |-> Placed(23, 4),
              defaultCstmApplVerId     |-> Placed(27, 30),
              encryptedPassword        |-> Placed(57, 684),
              applUsageOrders          |-> Placed(741, 1),
              applUsageQuotes          |-> Placed(742, 1),
              orderRoutingIndicator    |-> Placed(743, 1),
              fixEngineName            |-> Placed(744, 30),
              fixEngineVersion         |-> Placed(774, 30),
              fixEngineVendor          |-> Placed(804, 30),
              applicationSystemName    |-> Placed(834, 30),
              applicationSystemVersion |-> Placed(864, 30),
              applicationSystemVendor  |-> Placed(894, 30),
              pad7                     |-> Placed(924, 7) ]
    IN
    << [ value |-> first,
         sent  |-> Placed(1, 10) \o LaidRequestHeaderComp14[1].sent \o Placed(19, 912) ],
       [ value |-> [first EXCEPT !.networkMsgId = Paged(1, 8), !.pad2 = Paged(9, 2), !.heartBtInt = Paged(19, 4), !.partyIdSessionId = Paged(23, 4), !.defaultCstmApplVerId = Paged(27, 30), !.encryptedPassword = Paged(57, 684), !.applUsageOrders = Paged(741, 1), !.applUsageQuotes = Paged(742, 1), !.orderRoutingIndicator = Paged(743, 1), !.fixEngineName = Paged(744, 30), !.fixEngineVersion = Paged(774, 30), !.fixEngineVendor = Paged(804, 30), !.applicationSystemName = Paged(834, 30), !.applicationSystemVersion = Paged(864, 30), !.applicationSystemVendor = Paged(894, 30), !.pad7 = Paged(924, 7)],
         sent  |-> Paged(1, 10) \o LaidRequestHeaderComp14[1].sent \o Paged(19, 912) ] >>

(* Logon Request Encrypted writes every byte where the model places it, and reads it from there *)
LayoutLogonRequestEncrypted ==
    \A at \in DOMAIN LaidLogonRequestEncrypted :
        LET laid == LaidLogonRequestEncrypted[at]
            read == DecodeLogonRequestEncrypted(laid.sent)
        IN  /\ EncodeLogonRequestEncrypted(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Request Header Comp laid out: what each field holds, and the bytes the model sends it as *)
LaidRequestHeaderComp15 ==
    << [ value |-> [ msgSeqNum   |-> Placed(1, 4),
                     senderSubId |-> Placed(5, 4) ],
         sent  |-> Placed(1, 8) ] >>

(* Request Header Comp writes every byte where the model places it, and reads it from there *)
LayoutRequestHeaderComp15 ==
    \A at \in DOMAIN LaidRequestHeaderComp15 :
        LET laid == LaidRequestHeaderComp15[at]
            read == DecodeRequestHeaderComp15(laid.sent)
        IN  /\ EncodeRequestHeaderComp15(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Logout Request laid out: what each field holds, and the bytes the model sends it as *)
LaidLogoutRequest ==
    << [ value |-> [ networkMsgId      |-> Placed(1, 8),
                     pad2              |-> Placed(9, 2),
                     requestHeaderComp |-> LaidRequestHeaderComp15[1].value ],
         sent  |-> Placed(1, 10) \o LaidRequestHeaderComp15[1].sent ] >>

(* Logout Request writes every byte where the model places it, and reads it from there *)
LayoutLogoutRequest ==
    \A at \in DOMAIN LaidLogoutRequest :
        LET laid == LaidLogoutRequest[at]
            read == DecodeLogoutRequest(laid.sent)
        IN  /\ EncodeLogoutRequest(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Request Header Comp laid out: what each field holds, and the bytes the model sends it as *)
LaidRequestHeaderComp16 ==
    << [ value |-> [ msgSeqNum   |-> Placed(1, 4),
                     senderSubId |-> Placed(5, 4) ],
         sent  |-> Placed(1, 8) ] >>

(* Request Header Comp writes every byte where the model places it, and reads it from there *)
LayoutRequestHeaderComp16 ==
    \A at \in DOMAIN LaidRequestHeaderComp16 :
        LET laid == LaidRequestHeaderComp16[at]
            read == DecodeRequestHeaderComp16(laid.sent)
        IN  /\ EncodeRequestHeaderComp16(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Quote Entry Grp Comp laid out: what each field holds, and the bytes the model sends it as *)
LaidQuoteEntryGrpComp ==
    << [ value |-> [ securityId |-> Placed(1, 8),
                     bidPx      |-> Placed(9, 8),
                     bidSize    |-> Placed(17, 8),
                     offerPx    |-> Placed(25, 8),
                     offerSize  |-> Placed(33, 8) ],
         sent  |-> Placed(1, 40) ] >>

(* Quote Entry Grp Comp writes every byte where the model places it, and reads it from there *)
LayoutQuoteEntryGrpComp ==
    \A at \in DOMAIN LaidQuoteEntryGrpComp :
        LET laid == LaidQuoteEntryGrpComp[at]
            read == DecodeQuoteEntryGrpComp(laid.sent)
        IN  /\ EncodeQuoteEntryGrpComp(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Mass Quote Request laid out: what each field holds, and the bytes the model sends it as *)
LaidMassQuoteRequest ==
    << [ value |-> [ networkMsgId                            |-> Placed(1, 8),
                     pad2                                    |-> Placed(9, 2),
                     requestHeaderComp                       |-> LaidRequestHeaderComp16[1].value,
                     quoteId                                 |-> Placed(19, 8),
                     partyIdInvestmentDecisionMaker          |-> Placed(27, 8),
                     executingTrader                         |-> Placed(35, 8),
                     marketSegmentId                         |-> Placed(43, 4),
                     matchInstCrossId                        |-> Placed(47, 4),
                     enrichmentRuleId                        |-> Placed(51, 2),
                     crossMatchInstruction                   |-> Placed(53, 1),
                     priceValidityCheckType                  |-> Placed(54, 1),
                     valueCheckTypeValue                     |-> Placed(55, 1),
                     valueCheckTypeQuantity                  |-> Placed(56, 1),
                     quoteSizeType                           |-> Placed(57, 1),
                     quoteType                               |-> Placed(58, 1),
                     tradingCapacity                         |-> Placed(59, 1),
                     orderAttributeLiquidityProvision        |-> Placed(60, 1),
                     partyIdInvestmentDecisionMakerQualifier |-> Placed(62, 1),
                     executingTraderQualifier                |-> Placed(63, 1),
                     pad3                                    |-> Placed(64, 3),
                     quoteEntryGrpComp                       |-> <<LaidQuoteEntryGrpComp[1].value, LaidQuoteEntryGrpComp[1].value>> ],
         sent  |-> Placed(1, 10) \o LaidRequestHeaderComp16[1].sent \o Placed(19, 42) \o <<2>> \o Placed(62, 5) \o LaidQuoteEntryGrpComp[1].sent \o LaidQuoteEntryGrpComp[1].sent ] >>

(* Mass Quote Request writes every byte where the model places it, and reads it from there *)
LayoutMassQuoteRequest ==
    \A at \in DOMAIN LaidMassQuoteRequest :
        LET laid == LaidMassQuoteRequest[at]
            read == DecodeMassQuoteRequest(laid.sent)
        IN  /\ EncodeMassQuoteRequest(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Request Header Comp laid out: what each field holds, and the bytes the model sends it as *)
LaidRequestHeaderComp17 ==
    << [ value |-> [ msgSeqNum   |-> Placed(1, 4),
                     senderSubId |-> Placed(5, 4) ],
         sent  |-> Placed(1, 8) ] >>

(* Request Header Comp writes every byte where the model places it, and reads it from there *)
LayoutRequestHeaderComp17 ==
    \A at \in DOMAIN LaidRequestHeaderComp17 :
        LET laid == LaidRequestHeaderComp17[at]
            read == DecodeRequestHeaderComp17(laid.sent)
        IN  /\ EncodeRequestHeaderComp17(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Modify Order Request laid out: what each field holds, and the bytes the model sends it as *)
LaidModifyOrderRequest ==
    LET first ==
            [ networkMsgId                            |-> Placed(1, 8),
              pad2                                    |-> Placed(9, 2),
              requestHeaderComp                       |-> LaidRequestHeaderComp17[1].value,
              orderId                                 |-> Placed(19, 8),
              displayQty                              |-> Placed(27, 8),
              displayLowQty                           |-> Placed(35, 8),
              displayHighQty                          |-> Placed(43, 8),
              clOrdId                                 |-> Placed(51, 8),
              origClOrdId                             |-> Placed(59, 8),
              stopPx                                  |-> Placed(67, 8),
              pegOffsetValueAbs                       |-> Placed(75, 8),
              pegOffsetValuePct                       |-> Placed(83, 8),
              partyIdClientId                         |-> Placed(91, 8),
              executingTrader                         |-> Placed(99, 8),
              matchInstCrossId                        |-> Placed(107, 4),
              expireDate                              |-> Placed(111, 4),
              targetPartyIdSessionId                  |-> Placed(115, 4),
              tradingSessionSubId                     |-> Placed(119, 1),
              stopPxIndicator                         |-> Placed(120, 1),
              ownershipIndicator                      |-> Placed(121, 1),
              partyExecutingFirm                      |-> Placed(122, 5),
              partyExecutingTrader                    |-> Placed(127, 6),
              applSeqIndicator                        |-> Placed(133, 1),
              ordType                                 |-> Placed(134, 1),
              priceValidityCheckType                  |-> Placed(135, 1),
              valueCheckTypeValue                     |-> Placed(136, 1),
              valueCheckTypeQuantity                  |-> Placed(137, 1),
              orderOrigination                        |-> Placed(138, 1),
              freeText1                               |-> Placed(139, 12),
              freeText2                               |-> Placed(151, 12),
              freeText4                               |-> Placed(163, 16),
              fixClOrdId                              |-> Placed(179, 20),
              executingTraderQualifier                |-> Placed(199, 1),
              partyIdInvestmentDecisionMakerQualifier |-> Placed(200, 1),
              pad2v3                                  |-> Placed(201, 2),
              partyIdInvestmentDecisionMaker          |-> Placed(203, 8),
              orderAttributeLiquidityProvision        |-> Placed(211, 1),
              tradingCapacity                         |-> Placed(212, 1),
              crossMatchInstruction                   |-> Placed(213, 1),
              pad1                                    |-> Placed(214, 1),
              marketSegmentId                         |-> Placed(215, 4),
              securityId                              |-> Placed(219, 8),
              minQty                                  |-> Placed(227, 8),
              orderQty                                |-> Placed(235, 8),
              price                                   |-> Placed(243, 8),
              side                                    |-> Placed(251, 1),
              execInst                                |-> Placed(252, 1),
              timeInForce                             |-> Placed(253, 1),
              midPointType                            |-> Placed(254, 1),
              checkSumCorrection                      |-> Placed(255, 2),
              pad2v1                                  |-> Placed(257, 2) ]
    IN
    << [ value |-> first,
         sent  |-> Placed(1, 10) \o LaidRequestHeaderComp17[1].sent \o Placed(19, 240) ],
       [ value |-> [first EXCEPT !.networkMsgId = Paged(1, 8), !.pad2 = Paged(9, 2), !.orderId = Paged(19, 8), !.displayQty = Paged(27, 8), !.displayLowQty = Paged(35, 8), !.displayHighQty = Paged(43, 8), !.clOrdId = Paged(51, 8), !.origClOrdId = Paged(59, 8), !.stopPx = Paged(67, 8), !.pegOffsetValueAbs = Paged(75, 8), !.pegOffsetValuePct = Paged(83, 8), !.partyIdClientId = Paged(91, 8), !.executingTrader = Paged(99, 8), !.matchInstCrossId = Paged(107, 4), !.expireDate = Paged(111, 4), !.targetPartyIdSessionId = Paged(115, 4), !.tradingSessionSubId = Paged(119, 1), !.stopPxIndicator = Paged(120, 1), !.ownershipIndicator = Paged(121, 1), !.partyExecutingFirm = Paged(122, 5), !.partyExecutingTrader = Paged(127, 6), !.applSeqIndicator = Paged(133, 1), !.ordType = Paged(134, 1), !.priceValidityCheckType = Paged(135, 1), !.valueCheckTypeValue = Paged(136, 1), !.valueCheckTypeQuantity = Paged(137, 1), !.orderOrigination = Paged(138, 1), !.freeText1 = Paged(139, 12), !.freeText2 = Paged(151, 12), !.freeText4 = Paged(163, 16), !.fixClOrdId = Paged(179, 20), !.executingTraderQualifier = Paged(199, 1), !.partyIdInvestmentDecisionMakerQualifier = Paged(200, 1), !.pad2v3 = Paged(201, 2), !.partyIdInvestmentDecisionMaker = Paged(203, 8), !.orderAttributeLiquidityProvision = Paged(211, 1), !.tradingCapacity = Paged(212, 1), !.crossMatchInstruction = Paged(213, 1), !.pad1 = Paged(214, 1), !.marketSegmentId = Paged(215, 4), !.securityId = Paged(219, 8), !.minQty = Paged(227, 8), !.orderQty = Paged(235, 8), !.price = Paged(243, 8), !.side = Paged(251, 1), !.execInst = Paged(252, 1), !.timeInForce = Paged(253, 1), !.midPointType = Paged(254, 1), !.checkSumCorrection = Paged(255, 2), !.pad2v1 = Paged(257, 2)],
         sent  |-> Paged(1, 10) \o LaidRequestHeaderComp17[1].sent \o Paged(19, 240) ] >>

(* Modify Order Request writes every byte where the model places it, and reads it from there *)
LayoutModifyOrderRequest ==
    \A at \in DOMAIN LaidModifyOrderRequest :
        LET laid == LaidModifyOrderRequest[at]
            read == DecodeModifyOrderRequest(laid.sent)
        IN  /\ EncodeModifyOrderRequest(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Request Header Comp laid out: what each field holds, and the bytes the model sends it as *)
LaidRequestHeaderComp18 ==
    << [ value |-> [ msgSeqNum   |-> Placed(1, 4),
                     senderSubId |-> Placed(5, 4) ],
         sent  |-> Placed(1, 8) ] >>

(* Request Header Comp writes every byte where the model places it, and reads it from there *)
LayoutRequestHeaderComp18 ==
    \A at \in DOMAIN LaidRequestHeaderComp18 :
        LET laid == LaidRequestHeaderComp18[at]
            read == DecodeRequestHeaderComp18(laid.sent)
        IN  /\ EncodeRequestHeaderComp18(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Modify Order Short Request laid out: what each field holds, and the bytes the model sends it as *)
LaidModifyOrderShortRequest ==
    << [ value |-> [ networkMsgId                            |-> Placed(1, 8),
                     pad2                                    |-> Placed(9, 2),
                     requestHeaderComp                       |-> LaidRequestHeaderComp18[1].value,
                     clOrdId                                 |-> Placed(19, 8),
                     origClOrdId                             |-> Placed(27, 8),
                     partyIdClientId                         |-> Placed(35, 8),
                     executingTrader                         |-> Placed(43, 8),
                     matchInstCrossId                        |-> Placed(51, 4),
                     applSeqIndicator                        |-> Placed(55, 1),
                     priceValidityCheckType                  |-> Placed(56, 1),
                     valueCheckTypeValue                     |-> Placed(57, 1),
                     valueCheckTypeQuantity                  |-> Placed(58, 1),
                     tradingCapacity                         |-> Placed(59, 1),
                     orderOrigination                        |-> Placed(60, 1),
                     executingTraderQualifier                |-> Placed(61, 1),
                     partyIdInvestmentDecisionMakerQualifier |-> Placed(62, 1),
                     pad4                                    |-> Placed(63, 4),
                     partyIdInvestmentDecisionMaker          |-> Placed(67, 8),
                     enrichmentRuleId                        |-> Placed(75, 2),
                     orderAttributeLiquidityProvision        |-> Placed(77, 1),
                     crossMatchInstruction                   |-> Placed(78, 1),
                     pad4v1                                  |-> Placed(79, 4),
                     securityId                              |-> Placed(83, 8),
                     minQty                                  |-> Placed(91, 8),
                     orderQty                                |-> Placed(99, 8),
                     price                                   |-> Placed(107, 8),
                     side                                    |-> Placed(115, 1),
                     execInst                                |-> Placed(116, 1),
                     timeInForce                             |-> Placed(117, 1),
                     midPointType                            |-> Placed(118, 1),
                     checkSumCorrection                      |-> Placed(119, 2),
                     pad2v3                                  |-> Placed(121, 2) ],
         sent  |-> Placed(1, 10) \o LaidRequestHeaderComp18[1].sent \o Placed(19, 104) ] >>

(* Modify Order Short Request writes every byte where the model places it, and reads it from there *)
LayoutModifyOrderShortRequest ==
    \A at \in DOMAIN LaidModifyOrderShortRequest :
        LET laid == LaidModifyOrderShortRequest[at]
            read == DecodeModifyOrderShortRequest(laid.sent)
        IN  /\ EncodeModifyOrderShortRequest(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Request Header Comp laid out: what each field holds, and the bytes the model sends it as *)
LaidRequestHeaderComp19 ==
    << [ value |-> [ msgSeqNum   |-> Placed(1, 4),
                     senderSubId |-> Placed(5, 4) ],
         sent  |-> Placed(1, 8) ] >>

(* Request Header Comp writes every byte where the model places it, and reads it from there *)
LayoutRequestHeaderComp19 ==
    \A at \in DOMAIN LaidRequestHeaderComp19 :
        LET laid == LaidRequestHeaderComp19[at]
            read == DecodeRequestHeaderComp19(laid.sent)
        IN  /\ EncodeRequestHeaderComp19(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Modify Order Single Request laid out: what each field holds, and the bytes the model sends it as *)
LaidModifyOrderSingleRequest ==
    LET first ==
            [ networkMsgId                            |-> Placed(1, 8),
              pad2                                    |-> Placed(9, 2),
              requestHeaderComp                       |-> LaidRequestHeaderComp19[1].value,
              orderId                                 |-> Placed(19, 8),
              clOrdId                                 |-> Placed(27, 8),
              origClOrdId                             |-> Placed(35, 8),
              securityId                              |-> Placed(43, 8),
              price                                   |-> Placed(51, 8),
              orderQty                                |-> Placed(59, 8),
              displayQty                              |-> Placed(67, 8),
              displayLowQty                           |-> Placed(75, 8),
              displayHighQty                          |-> Placed(83, 8),
              minQty                                  |-> Placed(91, 8),
              stopPx                                  |-> Placed(99, 8),
              pegOffsetValueAbs                       |-> Placed(107, 8),
              pegOffsetValuePct                       |-> Placed(115, 8),
              partyIdClientId                         |-> Placed(123, 8),
              partyIdInvestmentDecisionMaker          |-> Placed(131, 8),
              executingTrader                         |-> Placed(139, 8),
              expireDate                              |-> Placed(147, 4),
              marketSegmentId                         |-> Placed(151, 4),
              matchInstCrossId                        |-> Placed(155, 4),
              targetPartyIdSessionId                  |-> Placed(159, 4),
              crossMatchInstruction                   |-> Placed(163, 1),
              applSeqIndicator                        |-> Placed(164, 1),
              side                                    |-> Placed(165, 1),
              ordType                                 |-> Placed(166, 1),
              priceValidityCheckType                  |-> Placed(167, 1),
              valueCheckTypeValue                     |-> Placed(168, 1),
              valueCheckTypeQuantity                  |-> Placed(169, 1),
              orderAttributeLiquidityProvision        |-> Placed(170, 1),
              timeInForce                             |-> Placed(171, 1),
              execInst                                |-> Placed(172, 1),
              tradingSessionSubId                     |-> Placed(173, 1),
              stopPxIndicator                         |-> Placed(174, 1),
              tradingCapacity                         |-> Placed(175, 1),
              midPointType                            |-> Placed(176, 1),
              orderOrigination                        |-> Placed(177, 1),
              partyIdInvestmentDecisionMakerQualifier |-> Placed(178, 1),
              executingTraderQualifier                |-> Placed(179, 1),
              ownershipIndicator                      |-> Placed(180, 1),
              partyExecutingFirm                      |-> Placed(181, 5),
              partyExecutingTrader                    |-> Placed(186, 6),
              freeText1                               |-> Placed(192, 12),
              freeText2                               |-> Placed(204, 12),
              freeText4                               |-> Placed(216, 16),
              fixClOrdId                              |-> Placed(232, 20),
              pad7                                    |-> Placed(252, 7) ]
    IN
    << [ value |-> first,
         sent  |-> Placed(1, 10) \o LaidRequestHeaderComp19[1].sent \o Placed(19, 240) ],
       [ value |-> [first EXCEPT !.networkMsgId = Paged(1, 8), !.pad2 = Paged(9, 2), !.orderId = Paged(19, 8), !.clOrdId = Paged(27, 8), !.origClOrdId = Paged(35, 8), !.securityId = Paged(43, 8), !.price = Paged(51, 8), !.orderQty = Paged(59, 8), !.displayQty = Paged(67, 8), !.displayLowQty = Paged(75, 8), !.displayHighQty = Paged(83, 8), !.minQty = Paged(91, 8), !.stopPx = Paged(99, 8), !.pegOffsetValueAbs = Paged(107, 8), !.pegOffsetValuePct = Paged(115, 8), !.partyIdClientId = Paged(123, 8), !.partyIdInvestmentDecisionMaker = Paged(131, 8), !.executingTrader = Paged(139, 8), !.expireDate = Paged(147, 4), !.marketSegmentId = Paged(151, 4), !.matchInstCrossId = Paged(155, 4), !.targetPartyIdSessionId = Paged(159, 4), !.crossMatchInstruction = Paged(163, 1), !.applSeqIndicator = Paged(164, 1), !.side = Paged(165, 1), !.ordType = Paged(166, 1), !.priceValidityCheckType = Paged(167, 1), !.valueCheckTypeValue = Paged(168, 1), !.valueCheckTypeQuantity = Paged(169, 1), !.orderAttributeLiquidityProvision = Paged(170, 1), !.timeInForce = Paged(171, 1), !.execInst = Paged(172, 1), !.tradingSessionSubId = Paged(173, 1), !.stopPxIndicator = Paged(174, 1), !.tradingCapacity = Paged(175, 1), !.midPointType = Paged(176, 1), !.orderOrigination = Paged(177, 1), !.partyIdInvestmentDecisionMakerQualifier = Paged(178, 1), !.executingTraderQualifier = Paged(179, 1), !.ownershipIndicator = Paged(180, 1), !.partyExecutingFirm = Paged(181, 5), !.partyExecutingTrader = Paged(186, 6), !.freeText1 = Paged(192, 12), !.freeText2 = Paged(204, 12), !.freeText4 = Paged(216, 16), !.fixClOrdId = Paged(232, 20), !.pad7 = Paged(252, 7)],
         sent  |-> Paged(1, 10) \o LaidRequestHeaderComp19[1].sent \o Paged(19, 240) ] >>

(* Modify Order Single Request writes every byte where the model places it, and reads it from there *)
LayoutModifyOrderSingleRequest ==
    \A at \in DOMAIN LaidModifyOrderSingleRequest :
        LET laid == LaidModifyOrderSingleRequest[at]
            read == DecodeModifyOrderSingleRequest(laid.sent)
        IN  /\ EncodeModifyOrderSingleRequest(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Request Header Comp laid out: what each field holds, and the bytes the model sends it as *)
LaidRequestHeaderComp20 ==
    << [ value |-> [ msgSeqNum   |-> Placed(1, 4),
                     senderSubId |-> Placed(5, 4) ],
         sent  |-> Placed(1, 8) ] >>

(* Request Header Comp writes every byte where the model places it, and reads it from there *)
LayoutRequestHeaderComp20 ==
    \A at \in DOMAIN LaidRequestHeaderComp20 :
        LET laid == LaidRequestHeaderComp20[at]
            read == DecodeRequestHeaderComp20(laid.sent)
        IN  /\ EncodeRequestHeaderComp20(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Modify Order Single Short Request laid out: what each field holds, and the bytes the model sends it as *)
LaidModifyOrderSingleShortRequest ==
    << [ value |-> [ networkMsgId                            |-> Placed(1, 8),
                     pad2                                    |-> Placed(9, 2),
                     requestHeaderComp                       |-> LaidRequestHeaderComp20[1].value,
                     clOrdId                                 |-> Placed(19, 8),
                     origClOrdId                             |-> Placed(27, 8),
                     securityId                              |-> Placed(35, 8),
                     price                                   |-> Placed(43, 8),
                     orderQty                                |-> Placed(51, 8),
                     minQty                                  |-> Placed(59, 8),
                     partyIdClientId                         |-> Placed(67, 8),
                     partyIdInvestmentDecisionMaker          |-> Placed(75, 8),
                     executingTrader                         |-> Placed(83, 8),
                     matchInstCrossId                        |-> Placed(91, 4),
                     enrichmentRuleId                        |-> Placed(95, 2),
                     crossMatchInstruction                   |-> Placed(97, 1),
                     side                                    |-> Placed(98, 1),
                     priceValidityCheckType                  |-> Placed(99, 1),
                     valueCheckTypeValue                     |-> Placed(100, 1),
                     valueCheckTypeQuantity                  |-> Placed(101, 1),
                     orderAttributeLiquidityProvision        |-> Placed(102, 1),
                     timeInForce                             |-> Placed(103, 1),
                     applSeqIndicator                        |-> Placed(104, 1),
                     execInst                                |-> Placed(105, 1),
                     tradingCapacity                         |-> Placed(106, 1),
                     midPointType                            |-> Placed(107, 1),
                     orderOrigination                        |-> Placed(108, 1),
                     partyIdInvestmentDecisionMakerQualifier |-> Placed(109, 1),
                     executingTraderQualifier                |-> Placed(110, 1),
                     pad4                                    |-> Placed(111, 4) ],
         sent  |-> Placed(1, 10) \o LaidRequestHeaderComp20[1].sent \o Placed(19, 96) ] >>

(* Modify Order Single Short Request writes every byte where the model places it, and reads it from there *)
LayoutModifyOrderSingleShortRequest ==
    \A at \in DOMAIN LaidModifyOrderSingleShortRequest :
        LET laid == LaidModifyOrderSingleShortRequest[at]
            read == DecodeModifyOrderSingleShortRequest(laid.sent)
        IN  /\ EncodeModifyOrderSingleShortRequest(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Request Header Comp laid out: what each field holds, and the bytes the model sends it as *)
LaidRequestHeaderComp21 ==
    << [ value |-> [ msgSeqNum   |-> Placed(1, 4),
                     senderSubId |-> Placed(5, 4) ],
         sent  |-> Placed(1, 8) ] >>

(* Request Header Comp writes every byte where the model places it, and reads it from there *)
LayoutRequestHeaderComp21 ==
    \A at \in DOMAIN LaidRequestHeaderComp21 :
        LET laid == LaidRequestHeaderComp21[at]
            read == DecodeRequestHeaderComp21(laid.sent)
        IN  /\ EncodeRequestHeaderComp21(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Side Alloc Grp Comp laid out: what each field holds, and the bytes the model sends it as *)
LaidSideAllocGrpComp2 ==
    << [ value |-> [ allocQty             |-> Placed(1, 8),
                     individualAllocId    |-> Placed(9, 4),
                     tesEnrichmentRuleId  |-> Placed(13, 4),
                     side                 |-> Placed(17, 1),
                     partyExecutingFirm   |-> Placed(18, 5),
                     partyExecutingTrader |-> Placed(23, 6),
                     pad4                 |-> Placed(29, 4) ],
         sent  |-> Placed(1, 32) ] >>

(* Side Alloc Grp Comp writes every byte where the model places it, and reads it from there *)
LayoutSideAllocGrpComp2 ==
    \A at \in DOMAIN LaidSideAllocGrpComp2 :
        LET laid == LaidSideAllocGrpComp2[at]
            read == DecodeSideAllocGrpComp2(laid.sent)
        IN  /\ EncodeSideAllocGrpComp2(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Modify Tes Trade Request laid out: what each field holds, and the bytes the model sends it as *)
LaidModifyTesTradeRequest ==
    << [ value |-> [ networkMsgId          |-> Placed(1, 8),
                     pad2                  |-> Placed(9, 2),
                     requestHeaderComp     |-> LaidRequestHeaderComp21[1].value,
                     lastPx                |-> Placed(19, 8),
                     transBkdTime          |-> Placed(27, 8),
                     marketSegmentId       |-> Placed(35, 4),
                     packageId             |-> Placed(39, 4),
                     tesExecId             |-> Placed(43, 4),
                     settlDate             |-> Placed(47, 4),
                     trdType               |-> Placed(51, 2),
                     tradeReportType       |-> Placed(53, 1),
                     tradePublishIndicator |-> Placed(54, 1),
                     tradeReportText       |-> Placed(56, 20),
                     tradeReportId         |-> Placed(76, 20),
                     pad3                  |-> Placed(96, 3),
                     sideAllocGrpComp      |-> <<LaidSideAllocGrpComp2[1].value, LaidSideAllocGrpComp2[1].value>> ],
         sent  |-> Placed(1, 10) \o LaidRequestHeaderComp21[1].sent \o Placed(19, 36) \o <<2>> \o Placed(56, 43) \o LaidSideAllocGrpComp2[1].sent \o LaidSideAllocGrpComp2[1].sent ] >>

(* Modify Tes Trade Request writes every byte where the model places it, and reads it from there *)
LayoutModifyTesTradeRequest ==
    \A at \in DOMAIN LaidModifyTesTradeRequest :
        LET laid == LaidModifyTesTradeRequest[at]
            read == DecodeModifyTesTradeRequest(laid.sent)
        IN  /\ EncodeModifyTesTradeRequest(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Request Header Comp laid out: what each field holds, and the bytes the model sends it as *)
LaidRequestHeaderComp22 ==
    << [ value |-> [ msgSeqNum   |-> Placed(1, 4),
                     senderSubId |-> Placed(5, 4) ],
         sent  |-> Placed(1, 8) ] >>

(* Request Header Comp writes every byte where the model places it, and reads it from there *)
LayoutRequestHeaderComp22 ==
    \A at \in DOMAIN LaidRequestHeaderComp22 :
        LET laid == LaidRequestHeaderComp22[at]
            read == DecodeRequestHeaderComp22(laid.sent)
        IN  /\ EncodeRequestHeaderComp22(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* New Order Request laid out: what each field holds, and the bytes the model sends it as *)
LaidNewOrderRequest ==
    << [ value |-> [ networkMsgId                            |-> Placed(1, 8),
                     pad2                                    |-> Placed(9, 2),
                     requestHeaderComp                       |-> LaidRequestHeaderComp22[1].value,
                     clOrdId                                 |-> Placed(19, 8),
                     stopPx                                  |-> Placed(27, 8),
                     displayQty                              |-> Placed(35, 8),
                     displayLowQty                           |-> Placed(43, 8),
                     displayHighQty                          |-> Placed(51, 8),
                     pegOffsetValueAbs                       |-> Placed(59, 8),
                     pegOffsetValuePct                       |-> Placed(67, 8),
                     partyIdClientId                         |-> Placed(75, 8),
                     executingTrader                         |-> Placed(83, 8),
                     quoteId                                 |-> Placed(91, 8),
                     targetPartyIdSessionId                  |-> Placed(99, 4),
                     matchInstCrossId                        |-> Placed(103, 4),
                     expireDate                              |-> Placed(107, 4),
                     tradingSessionSubId                     |-> Placed(111, 1),
                     tradeAtCloseOptIn                       |-> Placed(112, 1),
                     crossMatchInstruction                   |-> Placed(113, 1),
                     applSeqIndicator                        |-> Placed(114, 1),
                     ordType                                 |-> Placed(115, 1),
                     priceValidityCheckType                  |-> Placed(116, 1),
                     valueCheckTypeValue                     |-> Placed(117, 1),
                     valueCheckTypeQuantity                  |-> Placed(118, 1),
                     orderOrigination                        |-> Placed(119, 1),
                     partyExecutingFirm                      |-> Placed(120, 5),
                     partyExecutingTrader                    |-> Placed(125, 6),
                     freeText1                               |-> Placed(131, 12),
                     freeText2                               |-> Placed(143, 12),
                     freeText4                               |-> Placed(155, 16),
                     fixClOrdId                              |-> Placed(171, 20),
                     executingTraderQualifier                |-> Placed(191, 1),
                     partyIdInvestmentDecisionMakerQualifier |-> Placed(192, 1),
                     pad2v3                                  |-> Placed(193, 2),
                     partyIdInvestmentDecisionMaker          |-> Placed(195, 8),
                     orderAttributeLiquidityProvision        |-> Placed(203, 1),
                     tradingCapacity                         |-> Placed(204, 1),
                     pad2v1                                  |-> Placed(205, 2),
                     marketSegmentId                         |-> Placed(207, 4),
                     securityId                              |-> Placed(211, 8),
                     minQty                                  |-> Placed(219, 8),
                     orderQty                                |-> Placed(227, 8),
                     price                                   |-> Placed(235, 8),
                     side                                    |-> Placed(243, 1),
                     execInst                                |-> Placed(244, 1),
                     timeInForce                             |-> Placed(245, 1),
                     midPointType                            |-> Placed(246, 1),
                     checkSumCorrection                      |-> Placed(247, 2),
                     pad2v2                                  |-> Placed(249, 2) ],
         sent  |-> Placed(1, 10) \o LaidRequestHeaderComp22[1].sent \o Placed(19, 232) ] >>

(* New Order Request writes every byte where the model places it, and reads it from there *)
LayoutNewOrderRequest ==
    \A at \in DOMAIN LaidNewOrderRequest :
        LET laid == LaidNewOrderRequest[at]
            read == DecodeNewOrderRequest(laid.sent)
        IN  /\ EncodeNewOrderRequest(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Request Header Comp laid out: what each field holds, and the bytes the model sends it as *)
LaidRequestHeaderComp23 ==
    << [ value |-> [ msgSeqNum   |-> Placed(1, 4),
                     senderSubId |-> Placed(5, 4) ],
         sent  |-> Placed(1, 8) ] >>

(* Request Header Comp writes every byte where the model places it, and reads it from there *)
LayoutRequestHeaderComp23 ==
    \A at \in DOMAIN LaidRequestHeaderComp23 :
        LET laid == LaidRequestHeaderComp23[at]
            read == DecodeRequestHeaderComp23(laid.sent)
        IN  /\ EncodeRequestHeaderComp23(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* New Order Short Request laid out: what each field holds, and the bytes the model sends it as *)
LaidNewOrderShortRequest ==
    << [ value |-> [ networkMsgId                            |-> Placed(1, 8),
                     pad2                                    |-> Placed(9, 2),
                     requestHeaderComp                       |-> LaidRequestHeaderComp23[1].value,
                     clOrdId                                 |-> Placed(19, 8),
                     partyIdClientId                         |-> Placed(27, 8),
                     executingTrader                         |-> Placed(35, 8),
                     matchInstCrossId                        |-> Placed(43, 4),
                     applSeqIndicator                        |-> Placed(47, 1),
                     priceValidityCheckType                  |-> Placed(48, 1),
                     valueCheckTypeValue                     |-> Placed(49, 1),
                     valueCheckTypeQuantity                  |-> Placed(50, 1),
                     tradingCapacity                         |-> Placed(51, 1),
                     orderOrigination                        |-> Placed(52, 1),
                     executingTraderQualifier                |-> Placed(53, 1),
                     partyIdInvestmentDecisionMakerQualifier |-> Placed(54, 1),
                     pad4                                    |-> Placed(55, 4),
                     partyIdInvestmentDecisionMaker          |-> Placed(59, 8),
                     enrichmentRuleId                        |-> Placed(67, 2),
                     orderAttributeLiquidityProvision        |-> Placed(69, 1),
                     crossMatchInstruction                   |-> Placed(70, 1),
                     pad4v1                                  |-> Placed(71, 4),
                     securityId                              |-> Placed(75, 8),
                     minQty                                  |-> Placed(83, 8),
                     orderQty                                |-> Placed(91, 8),
                     price                                   |-> Placed(99, 8),
                     side                                    |-> Placed(107, 1),
                     execInst                                |-> Placed(108, 1),
                     timeInForce                             |-> Placed(109, 1),
                     midPointType                            |-> Placed(110, 1),
                     checkSumCorrection                      |-> Placed(111, 2),
                     pad2v3                                  |-> Placed(113, 2) ],
         sent  |-> Placed(1, 10) \o LaidRequestHeaderComp23[1].sent \o Placed(19, 96) ] >>

(* New Order Short Request writes every byte where the model places it, and reads it from there *)
LayoutNewOrderShortRequest ==
    \A at \in DOMAIN LaidNewOrderShortRequest :
        LET laid == LaidNewOrderShortRequest[at]
            read == DecodeNewOrderShortRequest(laid.sent)
        IN  /\ EncodeNewOrderShortRequest(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Request Header Comp laid out: what each field holds, and the bytes the model sends it as *)
LaidRequestHeaderComp24 ==
    << [ value |-> [ msgSeqNum   |-> Placed(1, 4),
                     senderSubId |-> Placed(5, 4) ],
         sent  |-> Placed(1, 8) ] >>

(* Request Header Comp writes every byte where the model places it, and reads it from there *)
LayoutRequestHeaderComp24 ==
    \A at \in DOMAIN LaidRequestHeaderComp24 :
        LET laid == LaidRequestHeaderComp24[at]
            read == DecodeRequestHeaderComp24(laid.sent)
        IN  /\ EncodeRequestHeaderComp24(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* New Order Single Request laid out: what each field holds, and the bytes the model sends it as *)
LaidNewOrderSingleRequest ==
    << [ value |-> [ networkMsgId                            |-> Placed(1, 8),
                     pad2                                    |-> Placed(9, 2),
                     requestHeaderComp                       |-> LaidRequestHeaderComp24[1].value,
                     price                                   |-> Placed(19, 8),
                     orderQty                                |-> Placed(27, 8),
                     displayQty                              |-> Placed(35, 8),
                     displayLowQty                           |-> Placed(43, 8),
                     displayHighQty                          |-> Placed(51, 8),
                     minQty                                  |-> Placed(59, 8),
                     stopPx                                  |-> Placed(67, 8),
                     pegOffsetValueAbs                       |-> Placed(75, 8),
                     pegOffsetValuePct                       |-> Placed(83, 8),
                     clOrdId                                 |-> Placed(91, 8),
                     securityId                              |-> Placed(99, 8),
                     partyIdClientId                         |-> Placed(107, 8),
                     partyIdInvestmentDecisionMaker          |-> Placed(115, 8),
                     executingTrader                         |-> Placed(123, 8),
                     quoteId                                 |-> Placed(131, 8),
                     expireDate                              |-> Placed(139, 4),
                     marketSegmentId                         |-> Placed(143, 4),
                     targetPartyIdSessionId                  |-> Placed(147, 4),
                     matchInstCrossId                        |-> Placed(151, 4),
                     crossMatchInstruction                   |-> Placed(155, 1),
                     applSeqIndicator                        |-> Placed(156, 1),
                     side                                    |-> Placed(157, 1),
                     ordType                                 |-> Placed(158, 1),
                     priceValidityCheckType                  |-> Placed(159, 1),
                     valueCheckTypeValue                     |-> Placed(160, 1),
                     valueCheckTypeQuantity                  |-> Placed(161, 1),
                     orderAttributeLiquidityProvision        |-> Placed(162, 1),
                     timeInForce                             |-> Placed(163, 1),
                     execInst                                |-> Placed(164, 1),
                     tradingSessionSubId                     |-> Placed(165, 1),
                     tradeAtCloseOptIn                       |-> Placed(166, 1),
                     tradingCapacity                         |-> Placed(167, 1),
                     midPointType                            |-> Placed(168, 1),
                     orderOrigination                        |-> Placed(169, 1),
                     partyIdInvestmentDecisionMakerQualifier |-> Placed(170, 1),
                     executingTraderQualifier                |-> Placed(171, 1),
                     partyExecutingFirm                      |-> Placed(172, 5),
                     partyExecutingTrader                    |-> Placed(177, 6),
                     freeText1                               |-> Placed(183, 12),
                     freeText2                               |-> Placed(195, 12),
                     freeText4                               |-> Placed(207, 16),
                     fixClOrdId                              |-> Placed(223, 20) ],
         sent  |-> Placed(1, 10) \o LaidRequestHeaderComp24[1].sent \o Placed(19, 224) ] >>

(* New Order Single Request writes every byte where the model places it, and reads it from there *)
LayoutNewOrderSingleRequest ==
    \A at \in DOMAIN LaidNewOrderSingleRequest :
        LET laid == LaidNewOrderSingleRequest[at]
            read == DecodeNewOrderSingleRequest(laid.sent)
        IN  /\ EncodeNewOrderSingleRequest(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Request Header Comp laid out: what each field holds, and the bytes the model sends it as *)
LaidRequestHeaderComp25 ==
    << [ value |-> [ msgSeqNum   |-> Placed(1, 4),
                     senderSubId |-> Placed(5, 4) ],
         sent  |-> Placed(1, 8) ] >>

(* Request Header Comp writes every byte where the model places it, and reads it from there *)
LayoutRequestHeaderComp25 ==
    \A at \in DOMAIN LaidRequestHeaderComp25 :
        LET laid == LaidRequestHeaderComp25[at]
            read == DecodeRequestHeaderComp25(laid.sent)
        IN  /\ EncodeRequestHeaderComp25(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* New Order Single Short Request laid out: what each field holds, and the bytes the model sends it as *)
LaidNewOrderSingleShortRequest ==
    << [ value |-> [ networkMsgId                            |-> Placed(1, 8),
                     pad2                                    |-> Placed(9, 2),
                     requestHeaderComp                       |-> LaidRequestHeaderComp25[1].value,
                     securityId                              |-> Placed(19, 8),
                     price                                   |-> Placed(27, 8),
                     orderQty                                |-> Placed(35, 8),
                     minQty                                  |-> Placed(43, 8),
                     clOrdId                                 |-> Placed(51, 8),
                     partyIdClientId                         |-> Placed(59, 8),
                     partyIdInvestmentDecisionMaker          |-> Placed(67, 8),
                     executingTrader                         |-> Placed(75, 8),
                     matchInstCrossId                        |-> Placed(83, 4),
                     enrichmentRuleId                        |-> Placed(87, 2),
                     crossMatchInstruction                   |-> Placed(89, 1),
                     side                                    |-> Placed(90, 1),
                     applSeqIndicator                        |-> Placed(91, 1),
                     priceValidityCheckType                  |-> Placed(92, 1),
                     valueCheckTypeValue                     |-> Placed(93, 1),
                     valueCheckTypeQuantity                  |-> Placed(94, 1),
                     orderAttributeLiquidityProvision        |-> Placed(95, 1),
                     timeInForce                             |-> Placed(96, 1),
                     execInst                                |-> Placed(97, 1),
                     tradingCapacity                         |-> Placed(98, 1),
                     midPointType                            |-> Placed(99, 1),
                     orderOrigination                        |-> Placed(100, 1),
                     partyIdInvestmentDecisionMakerQualifier |-> Placed(101, 1),
                     executingTraderQualifier                |-> Placed(102, 1),
                     pad4                                    |-> Placed(103, 4) ],
         sent  |-> Placed(1, 10) \o LaidRequestHeaderComp25[1].sent \o Placed(19, 88) ] >>

(* New Order Single Short Request writes every byte where the model places it, and reads it from there *)
LayoutNewOrderSingleShortRequest ==
    \A at \in DOMAIN LaidNewOrderSingleShortRequest :
        LET laid == LaidNewOrderSingleShortRequest[at]
            read == DecodeNewOrderSingleShortRequest(laid.sent)
        IN  /\ EncodeNewOrderSingleShortRequest(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Request Header Comp laid out: what each field holds, and the bytes the model sends it as *)
LaidRequestHeaderComp26 ==
    << [ value |-> [ msgSeqNum   |-> Placed(1, 4),
                     senderSubId |-> Placed(5, 4) ],
         sent  |-> Placed(1, 8) ] >>

(* Request Header Comp writes every byte where the model places it, and reads it from there *)
LayoutRequestHeaderComp26 ==
    \A at \in DOMAIN LaidRequestHeaderComp26 :
        LET laid == LaidRequestHeaderComp26[at]
            read == DecodeRequestHeaderComp26(laid.sent)
        IN  /\ EncodeRequestHeaderComp26(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Side Alloc Otc Grp Comp laid out: what each field holds, and the bytes the model sends it as *)
LaidSideAllocOtcGrpComp ==
    << [ value |-> [ side                 |-> Placed(1, 1),
                     tradingCapacity      |-> Placed(2, 1),
                     partyExecutingFirm   |-> Placed(3, 5),
                     partyExecutingTrader |-> Placed(8, 6),
                     freeText1            |-> Placed(14, 12),
                     freeText2            |-> Placed(26, 12),
                     freeText4            |-> Placed(38, 16),
                     pad3                 |-> Placed(54, 3) ],
         sent  |-> Placed(1, 56) ] >>

(* Side Alloc Otc Grp Comp writes every byte where the model places it, and reads it from there *)
LayoutSideAllocOtcGrpComp ==
    \A at \in DOMAIN LaidSideAllocOtcGrpComp :
        LET laid == LaidSideAllocOtcGrpComp[at]
            read == DecodeSideAllocOtcGrpComp(laid.sent)
        IN  /\ EncodeSideAllocOtcGrpComp(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Otc Upload Request laid out: what each field holds, and the bytes the model sends it as *)
LaidOtcUploadRequest ==
    << [ value |-> [ networkMsgId        |-> Placed(1, 8),
                     pad2                |-> Placed(9, 2),
                     requestHeaderComp   |-> LaidRequestHeaderComp26[1].value,
                     securityId          |-> Placed(19, 8),
                     lastPx              |-> Placed(27, 8),
                     lastQty             |-> Placed(35, 8),
                     settlCurrFxRate     |-> Placed(43, 8),
                     transBkdTime        |-> Placed(51, 8),
                     transactionCostAmt  |-> Placed(59, 8),
                     marketSegmentId     |-> Placed(67, 4),
                     settlDate           |-> Placed(71, 4),
                     tradeReportType     |-> Placed(75, 1),
                     transactionCostCode |-> Placed(77, 1),
                     tradePlatform       |-> Placed(78, 1),
                     settlCurrency       |-> Placed(79, 3),
                     tradeReportId       |-> Placed(82, 20),
                     regulatoryTradeId   |-> Placed(102, 52),
                     pad1                |-> Placed(154, 1),
                     sideAllocOtcGrpComp |-> <<LaidSideAllocOtcGrpComp[1].value, LaidSideAllocOtcGrpComp[1].value>> ],
         sent  |-> Placed(1, 10) \o LaidRequestHeaderComp26[1].sent \o Placed(19, 57) \o <<2>> \o Placed(77, 78) \o LaidSideAllocOtcGrpComp[1].sent \o LaidSideAllocOtcGrpComp[1].sent ] >>

(* Otc Upload Request writes every byte where the model places it, and reads it from there *)
LayoutOtcUploadRequest ==
    \A at \in DOMAIN LaidOtcUploadRequest :
        LET laid == LaidOtcUploadRequest[at]
            read == DecodeOtcUploadRequest(laid.sent)
        IN  /\ EncodeOtcUploadRequest(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Request Header Comp laid out: what each field holds, and the bytes the model sends it as *)
LaidRequestHeaderComp27 ==
    << [ value |-> [ msgSeqNum   |-> Placed(1, 4),
                     senderSubId |-> Placed(5, 4) ],
         sent  |-> Placed(1, 8) ] >>

(* Request Header Comp writes every byte where the model places it, and reads it from there *)
LayoutRequestHeaderComp27 ==
    \A at \in DOMAIN LaidRequestHeaderComp27 :
        LET laid == LaidRequestHeaderComp27[at]
            read == DecodeRequestHeaderComp27(laid.sent)
        IN  /\ EncodeRequestHeaderComp27(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Ping Request laid out: what each field holds, and the bytes the model sends it as *)
LaidPingRequest ==
    << [ value |-> [ networkMsgId      |-> Placed(1, 8),
                     pad2              |-> Placed(9, 2),
                     requestHeaderComp |-> LaidRequestHeaderComp27[1].value,
                     partitionId       |-> Placed(19, 2),
                     pad6              |-> Placed(21, 6) ],
         sent  |-> Placed(1, 10) \o LaidRequestHeaderComp27[1].sent \o Placed(19, 8) ] >>

(* Ping Request writes every byte where the model places it, and reads it from there *)
LayoutPingRequest ==
    \A at \in DOMAIN LaidPingRequest :
        LET laid == LaidPingRequest[at]
            read == DecodePingRequest(laid.sent)
        IN  /\ EncodePingRequest(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Request Header Comp laid out: what each field holds, and the bytes the model sends it as *)
LaidRequestHeaderComp28 ==
    << [ value |-> [ msgSeqNum   |-> Placed(1, 4),
                     senderSubId |-> Placed(5, 4) ],
         sent  |-> Placed(1, 8) ] >>

(* Request Header Comp writes every byte where the model places it, and reads it from there *)
LayoutRequestHeaderComp28 ==
    \A at \in DOMAIN LaidRequestHeaderComp28 :
        LET laid == LaidRequestHeaderComp28[at]
            read == DecodeRequestHeaderComp28(laid.sent)
        IN  /\ EncodeRequestHeaderComp28(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Risk Limit Amount Grp Comp laid out: what each field holds, and the bytes the model sends it as *)
LaidRiskLimitAmountGrpComp ==
    << [ value |-> [ riskLimitAmount |-> Placed(1, 8),
                     riskLimitType   |-> Placed(9, 1),
                     pad7            |-> Placed(10, 7) ],
         sent  |-> Placed(1, 16) ] >>

(* Risk Limit Amount Grp Comp writes every byte where the model places it, and reads it from there *)
LayoutRiskLimitAmountGrpComp ==
    \A at \in DOMAIN LaidRiskLimitAmountGrpComp :
        LET laid == LaidRiskLimitAmountGrpComp[at]
            read == DecodeRiskLimitAmountGrpComp(laid.sent)
        IN  /\ EncodeRiskLimitAmountGrpComp(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Pre Trade Risk Limits Definition Request laid out: what each field holds, and the bytes the model sends it as *)
LaidPreTradeRiskLimitsDefinitionRequest ==
    << [ value |-> [ networkMsgId             |-> Placed(1, 8),
                     pad2                     |-> Placed(9, 2),
                     requestHeaderComp        |-> LaidRequestHeaderComp28[1].value,
                     marketSegmentId          |-> Placed(19, 4),
                     partyDetailStatus        |-> Placed(24, 1),
                     riskLimitGroup           |-> Placed(25, 3),
                     partyDetailExecutingUnit |-> Placed(28, 5),
                     pad2v3                   |-> Placed(33, 2),
                     riskLimitAmountGrpComp   |-> <<LaidRiskLimitAmountGrpComp[1].value, LaidRiskLimitAmountGrpComp[1].value>> ],
         sent  |-> Placed(1, 10) \o LaidRequestHeaderComp28[1].sent \o Placed(19, 4) \o <<2>> \o Placed(24, 11) \o LaidRiskLimitAmountGrpComp[1].sent \o LaidRiskLimitAmountGrpComp[1].sent ] >>

(* Pre Trade Risk Limits Definition Request writes every byte where the model places it, and reads it from there *)
LayoutPreTradeRiskLimitsDefinitionRequest ==
    \A at \in DOMAIN LaidPreTradeRiskLimitsDefinitionRequest :
        LET laid == LaidPreTradeRiskLimitsDefinitionRequest[at]
            read == DecodePreTradeRiskLimitsDefinitionRequest(laid.sent)
        IN  /\ EncodePreTradeRiskLimitsDefinitionRequest(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Request Header Comp laid out: what each field holds, and the bytes the model sends it as *)
LaidRequestHeaderComp29 ==
    << [ value |-> [ msgSeqNum   |-> Placed(1, 4),
                     senderSubId |-> Placed(5, 4) ],
         sent  |-> Placed(1, 8) ] >>

(* Request Header Comp writes every byte where the model places it, and reads it from there *)
LayoutRequestHeaderComp29 ==
    \A at \in DOMAIN LaidRequestHeaderComp29 :
        LET laid == LaidRequestHeaderComp29[at]
            read == DecodeRequestHeaderComp29(laid.sent)
        IN  /\ EncodeRequestHeaderComp29(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Quote Activation Request laid out: what each field holds, and the bytes the model sends it as *)
LaidQuoteActivationRequest ==
    << [ value |-> [ networkMsgId                            |-> Placed(1, 8),
                     pad2                                    |-> Placed(9, 2),
                     requestHeaderComp                       |-> LaidRequestHeaderComp29[1].value,
                     partyIdInvestmentDecisionMaker          |-> Placed(19, 8),
                     executingTrader                         |-> Placed(27, 8),
                     marketSegmentId                         |-> Placed(35, 4),
                     targetPartyIdSessionId                  |-> Placed(39, 4),
                     massActionType                          |-> Placed(43, 1),
                     partyIdInvestmentDecisionMakerQualifier |-> Placed(44, 1),
                     executingTraderQualifier                |-> Placed(45, 1),
                     pad5                                    |-> Placed(46, 5) ],
         sent  |-> Placed(1, 10) \o LaidRequestHeaderComp29[1].sent \o Placed(19, 32) ] >>

(* Quote Activation Request writes every byte where the model places it, and reads it from there *)
LayoutQuoteActivationRequest ==
    \A at \in DOMAIN LaidQuoteActivationRequest :
        LET laid == LaidQuoteActivationRequest[at]
            read == DecodeQuoteActivationRequest(laid.sent)
        IN  /\ EncodeQuoteActivationRequest(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Request Header Comp laid out: what each field holds, and the bytes the model sends it as *)
LaidRequestHeaderComp30 ==
    << [ value |-> [ msgSeqNum   |-> Placed(1, 4),
                     senderSubId |-> Placed(5, 4) ],
         sent  |-> Placed(1, 8) ] >>

(* Request Header Comp writes every byte where the model places it, and reads it from there *)
LayoutRequestHeaderComp30 ==
    \A at \in DOMAIN LaidRequestHeaderComp30 :
        LET laid == LaidRequestHeaderComp30[at]
            read == DecodeRequestHeaderComp30(laid.sent)
        IN  /\ EncodeRequestHeaderComp30(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Rfq Request laid out: what each field holds, and the bytes the model sends it as *)
LaidRfqRequest ==
    << [ value |-> [ networkMsgId                      |-> Placed(1, 8),
                     pad2                              |-> Placed(9, 2),
                     requestHeaderComp                 |-> LaidRequestHeaderComp30[1].value,
                     securityId                        |-> Placed(19, 8),
                     orderQty                          |-> Placed(27, 8),
                     quoteId                           |-> Placed(35, 8),
                     marketSegmentId                   |-> Placed(43, 4),
                     rfqPublishIndicator               |-> Placed(47, 1),
                     rfqRequesterDisclosureInstruction |-> Placed(48, 1),
                     side                              |-> Placed(49, 1),
                     pad1                              |-> Placed(50, 1) ],
         sent  |-> Placed(1, 10) \o LaidRequestHeaderComp30[1].sent \o Placed(19, 32) ] >>

(* Rfq Request writes every byte where the model places it, and reads it from there *)
LayoutRfqRequest ==
    \A at \in DOMAIN LaidRfqRequest :
        LET laid == LaidRfqRequest[at]
            read == DecodeRfqRequest(laid.sent)
        IN  /\ EncodeRfqRequest(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Request Header Comp laid out: what each field holds, and the bytes the model sends it as *)
LaidRequestHeaderComp31 ==
    << [ value |-> [ msgSeqNum   |-> Placed(1, 4),
                     senderSubId |-> Placed(5, 4) ],
         sent  |-> Placed(1, 8) ] >>

(* Request Header Comp writes every byte where the model places it, and reads it from there *)
LayoutRequestHeaderComp31 ==
    \A at \in DOMAIN LaidRequestHeaderComp31 :
        LET laid == LaidRequestHeaderComp31[at]
            read == DecodeRequestHeaderComp31(laid.sent)
        IN  /\ EncodeRequestHeaderComp31(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Retransmit Me Message Request laid out: what each field holds, and the bytes the model sends it as *)
LaidRetransmitMeMessageRequest ==
    << [ value |-> [ networkMsgId      |-> Placed(1, 8),
                     pad2              |-> Placed(9, 2),
                     requestHeaderComp |-> LaidRequestHeaderComp31[1].value,
                     subscriptionScope |-> Placed(19, 4),
                     partitionId       |-> Placed(23, 2),
                     refApplId         |-> Placed(25, 1),
                     applBegMsgId      |-> Placed(26, 16),
                     applEndMsgId      |-> Placed(42, 16),
                     pad1              |-> Placed(58, 1) ],
         sent  |-> Placed(1, 10) \o LaidRequestHeaderComp31[1].sent \o Placed(19, 40) ] >>

(* Retransmit Me Message Request writes every byte where the model places it, and reads it from there *)
LayoutRetransmitMeMessageRequest ==
    \A at \in DOMAIN LaidRetransmitMeMessageRequest :
        LET laid == LaidRetransmitMeMessageRequest[at]
            read == DecodeRetransmitMeMessageRequest(laid.sent)
        IN  /\ EncodeRetransmitMeMessageRequest(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Request Header Comp laid out: what each field holds, and the bytes the model sends it as *)
LaidRequestHeaderComp32 ==
    << [ value |-> [ msgSeqNum   |-> Placed(1, 4),
                     senderSubId |-> Placed(5, 4) ],
         sent  |-> Placed(1, 8) ] >>

(* Request Header Comp writes every byte where the model places it, and reads it from there *)
LayoutRequestHeaderComp32 ==
    \A at \in DOMAIN LaidRequestHeaderComp32 :
        LET laid == LaidRequestHeaderComp32[at]
            read == DecodeRequestHeaderComp32(laid.sent)
        IN  /\ EncodeRequestHeaderComp32(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Retransmit Request laid out: what each field holds, and the bytes the model sends it as *)
LaidRetransmitRequest ==
    << [ value |-> [ networkMsgId      |-> Placed(1, 8),
                     pad2              |-> Placed(9, 2),
                     requestHeaderComp |-> LaidRequestHeaderComp32[1].value,
                     applBegSeqNum     |-> Placed(19, 8),
                     applEndSeqNum     |-> Placed(27, 8),
                     partitionId       |-> Placed(35, 2),
                     refApplId         |-> Placed(37, 1),
                     pad5              |-> Placed(38, 5) ],
         sent  |-> Placed(1, 10) \o LaidRequestHeaderComp32[1].sent \o Placed(19, 24) ] >>

(* Retransmit Request writes every byte where the model places it, and reads it from there *)
LayoutRetransmitRequest ==
    \A at \in DOMAIN LaidRetransmitRequest :
        LET laid == LaidRetransmitRequest[at]
            read == DecodeRetransmitRequest(laid.sent)
        IN  /\ EncodeRetransmitRequest(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Request Header Comp laid out: what each field holds, and the bytes the model sends it as *)
LaidRequestHeaderComp33 ==
    << [ value |-> [ msgSeqNum   |-> Placed(1, 4),
                     senderSubId |-> Placed(5, 4) ],
         sent  |-> Placed(1, 8) ] >>

(* Request Header Comp writes every byte where the model places it, and reads it from there *)
LayoutRequestHeaderComp33 ==
    \A at \in DOMAIN LaidRequestHeaderComp33 :
        LET laid == LaidRequestHeaderComp33[at]
            read == DecodeRequestHeaderComp33(laid.sent)
        IN  /\ EncodeRequestHeaderComp33(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Reverse Tes Trade Request laid out: what each field holds, and the bytes the model sends it as *)
LaidReverseTesTradeRequest ==
    << [ value |-> [ networkMsgId      |-> Placed(1, 8),
                     pad2              |-> Placed(9, 2),
                     requestHeaderComp |-> LaidRequestHeaderComp33[1].value,
                     marketSegmentId   |-> Placed(19, 4),
                     packageId         |-> Placed(23, 4),
                     tesExecId         |-> Placed(27, 4),
                     pad4              |-> Placed(31, 4) ],
         sent  |-> Placed(1, 10) \o LaidRequestHeaderComp33[1].sent \o Placed(19, 16) ] >>

(* Reverse Tes Trade Request writes every byte where the model places it, and reads it from there *)
LayoutReverseTesTradeRequest ==
    \A at \in DOMAIN LaidReverseTesTradeRequest :
        LET laid == LaidReverseTesTradeRequest[at]
            read == DecodeReverseTesTradeRequest(laid.sent)
        IN  /\ EncodeReverseTesTradeRequest(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Request Header Comp laid out: what each field holds, and the bytes the model sends it as *)
LaidRequestHeaderComp34 ==
    << [ value |-> [ msgSeqNum   |-> Placed(1, 4),
                     senderSubId |-> Placed(5, 4) ],
         sent  |-> Placed(1, 8) ] >>

(* Request Header Comp writes every byte where the model places it, and reads it from there *)
LayoutRequestHeaderComp34 ==
    \A at \in DOMAIN LaidRequestHeaderComp34 :
        LET laid == LaidRequestHeaderComp34[at]
            read == DecodeRequestHeaderComp34(laid.sent)
        IN  /\ EncodeRequestHeaderComp34(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Single Quote Request laid out: what each field holds, and the bytes the model sends it as *)
LaidSingleQuoteRequest ==
    << [ value |-> [ networkMsgId                            |-> Placed(1, 8),
                     pad2                                    |-> Placed(9, 2),
                     requestHeaderComp                       |-> LaidRequestHeaderComp34[1].value,
                     quoteId                                 |-> Placed(19, 8),
                     securityId                              |-> Placed(27, 8),
                     partyIdInvestmentDecisionMaker          |-> Placed(35, 8),
                     executingTrader                         |-> Placed(43, 8),
                     bidPx                                   |-> Placed(51, 8),
                     bidSize                                 |-> Placed(59, 8),
                     offerPx                                 |-> Placed(67, 8),
                     offerSize                               |-> Placed(75, 8),
                     settlCurrFxRate                         |-> Placed(83, 8),
                     marketSegmentId                         |-> Placed(91, 4),
                     matchInstCrossId                        |-> Placed(95, 4),
                     crossMatchInstruction                   |-> Placed(99, 1),
                     priceValidityCheckType                  |-> Placed(100, 1),
                     valueCheckTypeValue                     |-> Placed(101, 1),
                     valueCheckTypeQuantity                  |-> Placed(102, 1),
                     quoteSizeType                           |-> Placed(103, 1),
                     quoteType                               |-> Placed(104, 1),
                     tradingCapacity                         |-> Placed(105, 1),
                     orderAttributeLiquidityProvision        |-> Placed(106, 1),
                     executingTraderQualifier                |-> Placed(107, 1),
                     partyIdInvestmentDecisionMakerQualifier |-> Placed(108, 1),
                     freeText1                               |-> Placed(109, 12),
                     freeText2                               |-> Placed(121, 12),
                     freeText4                               |-> Placed(133, 16),
                     pad6                                    |-> Placed(149, 6) ],
         sent  |-> Placed(1, 10) \o LaidRequestHeaderComp34[1].sent \o Placed(19, 136) ] >>

(* Single Quote Request writes every byte where the model places it, and reads it from there *)
LayoutSingleQuoteRequest ==
    \A at \in DOMAIN LaidSingleQuoteRequest :
        LET laid == LaidSingleQuoteRequest[at]
            read == DecodeSingleQuoteRequest(laid.sent)
        IN  /\ EncodeSingleQuoteRequest(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Request Header Comp laid out: what each field holds, and the bytes the model sends it as *)
LaidRequestHeaderComp35 ==
    << [ value |-> [ msgSeqNum   |-> Placed(1, 4),
                     senderSubId |-> Placed(5, 4) ],
         sent  |-> Placed(1, 8) ] >>

(* Request Header Comp writes every byte where the model places it, and reads it from there *)
LayoutRequestHeaderComp35 ==
    \A at \in DOMAIN LaidRequestHeaderComp35 :
        LET laid == LaidRequestHeaderComp35[at]
            read == DecodeRequestHeaderComp35(laid.sent)
        IN  /\ EncodeRequestHeaderComp35(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Specialist Rfq Reject Request laid out: what each field holds, and the bytes the model sends it as *)
LaidSpecialistRfqRejectRequest ==
    << [ value |-> [ networkMsgId             |-> Placed(1, 8),
                     pad2                     |-> Placed(9, 2),
                     requestHeaderComp        |-> LaidRequestHeaderComp35[1].value,
                     securityId               |-> Placed(19, 8),
                     quoteId                  |-> Placed(27, 8),
                     marketSegmentId          |-> Placed(35, 4),
                     quoteRequestRejectReason |-> Placed(39, 1),
                     partyExecutingFirm       |-> Placed(40, 5),
                     pad6                     |-> Placed(45, 6) ],
         sent  |-> Placed(1, 10) \o LaidRequestHeaderComp35[1].sent \o Placed(19, 32) ] >>

(* Specialist Rfq Reject Request writes every byte where the model places it, and reads it from there *)
LayoutSpecialistRfqRejectRequest ==
    \A at \in DOMAIN LaidSpecialistRfqRejectRequest :
        LET laid == LaidSpecialistRfqRejectRequest[at]
            read == DecodeSpecialistRfqRejectRequest(laid.sent)
        IN  /\ EncodeSpecialistRfqRejectRequest(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Request Header Comp laid out: what each field holds, and the bytes the model sends it as *)
LaidRequestHeaderComp36 ==
    << [ value |-> [ msgSeqNum   |-> Placed(1, 4),
                     senderSubId |-> Placed(5, 4) ],
         sent  |-> Placed(1, 8) ] >>

(* Request Header Comp writes every byte where the model places it, and reads it from there *)
LayoutRequestHeaderComp36 ==
    \A at \in DOMAIN LaidRequestHeaderComp36 :
        LET laid == LaidRequestHeaderComp36[at]
            read == DecodeRequestHeaderComp36(laid.sent)
        IN  /\ EncodeRequestHeaderComp36(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Specialist Rfq Reply Request laid out: what each field holds, and the bytes the model sends it as *)
LaidSpecialistRfqReplyRequest ==
    << [ value |-> [ networkMsgId       |-> Placed(1, 8),
                     pad2               |-> Placed(9, 2),
                     requestHeaderComp  |-> LaidRequestHeaderComp36[1].value,
                     securityId         |-> Placed(19, 8),
                     quoteId            |-> Placed(27, 8),
                     bidPx              |-> Placed(35, 8),
                     bidSize            |-> Placed(43, 8),
                     offerPx            |-> Placed(51, 8),
                     offerSize          |-> Placed(59, 8),
                     marketSegmentId    |-> Placed(67, 4),
                     partyExecutingFirm |-> Placed(71, 5),
                     pad7               |-> Placed(76, 7) ],
         sent  |-> Placed(1, 10) \o LaidRequestHeaderComp36[1].sent \o Placed(19, 64) ] >>

(* Specialist Rfq Reply Request writes every byte where the model places it, and reads it from there *)
LayoutSpecialistRfqReplyRequest ==
    \A at \in DOMAIN LaidSpecialistRfqReplyRequest :
        LET laid == LaidSpecialistRfqReplyRequest[at]
            read == DecodeSpecialistRfqReplyRequest(laid.sent)
        IN  /\ EncodeSpecialistRfqReplyRequest(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Request Header Comp laid out: what each field holds, and the bytes the model sends it as *)
LaidRequestHeaderComp37 ==
    << [ value |-> [ msgSeqNum   |-> Placed(1, 4),
                     senderSubId |-> Placed(5, 4) ],
         sent  |-> Placed(1, 8) ] >>

(* Request Header Comp writes every byte where the model places it, and reads it from there *)
LayoutRequestHeaderComp37 ==
    \A at \in DOMAIN LaidRequestHeaderComp37 :
        LET laid == LaidRequestHeaderComp37[at]
            read == DecodeRequestHeaderComp37(laid.sent)
        IN  /\ EncodeRequestHeaderComp37(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Specialist Security State Change Request laid out: what each field holds, and the bytes the model sends it as *)
LaidSpecialistSecurityStateChangeRequest ==
    << [ value |-> [ networkMsgId      |-> Placed(1, 8),
                     pad2              |-> Placed(9, 2),
                     requestHeaderComp |-> LaidRequestHeaderComp37[1].value,
                     securityId        |-> Placed(19, 8),
                     marketSegmentId   |-> Placed(27, 4),
                     eventType         |-> Placed(31, 1),
                     pad3              |-> Placed(32, 3) ],
         sent  |-> Placed(1, 10) \o LaidRequestHeaderComp37[1].sent \o Placed(19, 16) ] >>

(* Specialist Security State Change Request writes every byte where the model places it, and reads it from there *)
LayoutSpecialistSecurityStateChangeRequest ==
    \A at \in DOMAIN LaidSpecialistSecurityStateChangeRequest :
        LET laid == LaidSpecialistSecurityStateChangeRequest[at]
            read == DecodeSpecialistSecurityStateChangeRequest(laid.sent)
        IN  /\ EncodeSpecialistSecurityStateChangeRequest(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Request Header Comp laid out: what each field holds, and the bytes the model sends it as *)
LaidRequestHeaderComp38 ==
    << [ value |-> [ msgSeqNum   |-> Placed(1, 4),
                     senderSubId |-> Placed(5, 4) ],
         sent  |-> Placed(1, 8) ] >>

(* Request Header Comp writes every byte where the model places it, and reads it from there *)
LayoutRequestHeaderComp38 ==
    \A at \in DOMAIN LaidRequestHeaderComp38 :
        LET laid == LaidRequestHeaderComp38[at]
            read == DecodeRequestHeaderComp38(laid.sent)
        IN  /\ EncodeRequestHeaderComp38(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Subscribe Request laid out: what each field holds, and the bytes the model sends it as *)
LaidSubscribeRequest ==
    << [ value |-> [ networkMsgId      |-> Placed(1, 8),
                     pad2              |-> Placed(9, 2),
                     requestHeaderComp |-> LaidRequestHeaderComp38[1].value,
                     subscriptionScope |-> Placed(19, 4),
                     refApplId         |-> Placed(23, 1),
                     pad3              |-> Placed(24, 3) ],
         sent  |-> Placed(1, 10) \o LaidRequestHeaderComp38[1].sent \o Placed(19, 8) ] >>

(* Subscribe Request writes every byte where the model places it, and reads it from there *)
LayoutSubscribeRequest ==
    \A at \in DOMAIN LaidSubscribeRequest :
        LET laid == LaidSubscribeRequest[at]
            read == DecodeSubscribeRequest(laid.sent)
        IN  /\ EncodeSubscribeRequest(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Request Header Comp laid out: what each field holds, and the bytes the model sends it as *)
LaidRequestHeaderComp39 ==
    << [ value |-> [ msgSeqNum   |-> Placed(1, 4),
                     senderSubId |-> Placed(5, 4) ],
         sent  |-> Placed(1, 8) ] >>

(* Request Header Comp writes every byte where the model places it, and reads it from there *)
LayoutRequestHeaderComp39 ==
    \A at \in DOMAIN LaidRequestHeaderComp39 :
        LET laid == LaidRequestHeaderComp39[at]
            read == DecodeRequestHeaderComp39(laid.sent)
        IN  /\ EncodeRequestHeaderComp39(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Unsubscribe Request laid out: what each field holds, and the bytes the model sends it as *)
LaidUnsubscribeRequest ==
    << [ value |-> [ networkMsgId      |-> Placed(1, 8),
                     pad2              |-> Placed(9, 2),
                     requestHeaderComp |-> LaidRequestHeaderComp39[1].value,
                     refApplSubId      |-> Placed(19, 4),
                     pad4              |-> Placed(23, 4) ],
         sent  |-> Placed(1, 10) \o LaidRequestHeaderComp39[1].sent \o Placed(19, 8) ] >>

(* Unsubscribe Request writes every byte where the model places it, and reads it from there *)
LayoutUnsubscribeRequest ==
    \A at \in DOMAIN LaidUnsubscribeRequest :
        LET laid == LaidUnsubscribeRequest[at]
            read == DecodeUnsubscribeRequest(laid.sent)
        IN  /\ EncodeUnsubscribeRequest(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Request Header Comp laid out: what each field holds, and the bytes the model sends it as *)
LaidRequestHeaderComp40 ==
    << [ value |-> [ msgSeqNum   |-> Placed(1, 4),
                     senderSubId |-> Placed(5, 4) ],
         sent  |-> Placed(1, 8) ] >>

(* Request Header Comp writes every byte where the model places it, and reads it from there *)
LayoutRequestHeaderComp40 ==
    \A at \in DOMAIN LaidRequestHeaderComp40 :
        LET laid == LaidRequestHeaderComp40[at]
            read == DecodeRequestHeaderComp40(laid.sent)
        IN  /\ EncodeRequestHeaderComp40(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* User Login Request laid out: what each field holds, and the bytes the model sends it as *)
LaidUserLoginRequest ==
    << [ value |-> [ networkMsgId      |-> Placed(1, 8),
                     pad2              |-> Placed(9, 2),
                     requestHeaderComp |-> LaidRequestHeaderComp40[1].value,
                     username          |-> Placed(19, 4),
                     password          |-> Placed(23, 32),
                     pad4              |-> Placed(55, 4) ],
         sent  |-> Placed(1, 10) \o LaidRequestHeaderComp40[1].sent \o Placed(19, 40) ] >>

(* User Login Request writes every byte where the model places it, and reads it from there *)
LayoutUserLoginRequest ==
    \A at \in DOMAIN LaidUserLoginRequest :
        LET laid == LaidUserLoginRequest[at]
            read == DecodeUserLoginRequest(laid.sent)
        IN  /\ EncodeUserLoginRequest(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Request Header Comp laid out: what each field holds, and the bytes the model sends it as *)
LaidRequestHeaderComp41 ==
    << [ value |-> [ msgSeqNum   |-> Placed(1, 4),
                     senderSubId |-> Placed(5, 4) ],
         sent  |-> Placed(1, 8) ] >>

(* Request Header Comp writes every byte where the model places it, and reads it from there *)
LayoutRequestHeaderComp41 ==
    \A at \in DOMAIN LaidRequestHeaderComp41 :
        LET laid == LaidRequestHeaderComp41[at]
            read == DecodeRequestHeaderComp41(laid.sent)
        IN  /\ EncodeRequestHeaderComp41(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* User Login Request Encrypted laid out: what each field holds, and the bytes the model sends it as *)
LaidUserLoginRequestEncrypted ==
    LET first ==
            [ networkMsgId      |-> Placed(1, 8),
              pad2              |-> Placed(9, 2),
              requestHeaderComp |-> LaidRequestHeaderComp41[1].value,
              username          |-> Placed(19, 4),
              encryptedPassword |-> Placed(23, 684) ]
    IN
    << [ value |-> first,
         sent  |-> Placed(1, 10) \o LaidRequestHeaderComp41[1].sent \o Placed(19, 688) ],
       [ value |-> [first EXCEPT !.networkMsgId = Paged(1, 8), !.pad2 = Paged(9, 2), !.username = Paged(19, 4), !.encryptedPassword = Paged(23, 684)],
         sent  |-> Paged(1, 10) \o LaidRequestHeaderComp41[1].sent \o Paged(19, 688) ] >>

(* User Login Request Encrypted writes every byte where the model places it, and reads it from there *)
LayoutUserLoginRequestEncrypted ==
    \A at \in DOMAIN LaidUserLoginRequestEncrypted :
        LET laid == LaidUserLoginRequestEncrypted[at]
            read == DecodeUserLoginRequestEncrypted(laid.sent)
        IN  /\ EncodeUserLoginRequestEncrypted(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Request Header Comp laid out: what each field holds, and the bytes the model sends it as *)
LaidRequestHeaderComp42 ==
    << [ value |-> [ msgSeqNum   |-> Placed(1, 4),
                     senderSubId |-> Placed(5, 4) ],
         sent  |-> Placed(1, 8) ] >>

(* Request Header Comp writes every byte where the model places it, and reads it from there *)
LayoutRequestHeaderComp42 ==
    \A at \in DOMAIN LaidRequestHeaderComp42 :
        LET laid == LaidRequestHeaderComp42[at]
            read == DecodeRequestHeaderComp42(laid.sent)
        IN  /\ EncodeRequestHeaderComp42(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* User Logout Request laid out: what each field holds, and the bytes the model sends it as *)
LaidUserLogoutRequest ==
    << [ value |-> [ networkMsgId      |-> Placed(1, 8),
                     pad2              |-> Placed(9, 2),
                     requestHeaderComp |-> LaidRequestHeaderComp42[1].value,
                     username          |-> Placed(19, 4),
                     pad4              |-> Placed(23, 4) ],
         sent  |-> Placed(1, 10) \o LaidRequestHeaderComp42[1].sent \o Placed(19, 8) ] >>

(* User Logout Request writes every byte where the model places it, and reads it from there *)
LayoutUserLogoutRequest ==
    \A at \in DOMAIN LaidUserLogoutRequest :
        LET laid == LaidUserLogoutRequest[at]
            read == DecodeUserLogoutRequest(laid.sent)
        IN  /\ EncodeUserLogoutRequest(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Request Header Comp laid out: what each field holds, and the bytes the model sends it as *)
LaidRequestHeaderComp43 ==
    << [ value |-> [ msgSeqNum   |-> Placed(1, 4),
                     senderSubId |-> Placed(5, 4) ],
         sent  |-> Placed(1, 8) ] >>

(* Request Header Comp writes every byte where the model places it, and reads it from there *)
LayoutRequestHeaderComp43 ==
    \A at \in DOMAIN LaidRequestHeaderComp43 :
        LET laid == LaidRequestHeaderComp43[at]
            read == DecodeRequestHeaderComp43(laid.sent)
        IN  /\ EncodeRequestHeaderComp43(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Xetra En Light Delete All Quote Request laid out: what each field holds, and the bytes the model sends it as *)
LaidXetraEnLightDeleteAllQuoteRequest ==
    << [ value |-> [ networkMsgId           |-> Placed(1, 8),
                     pad2                   |-> Placed(9, 2),
                     requestHeaderComp      |-> LaidRequestHeaderComp43[1].value,
                     targetPartyIdSessionId |-> Placed(19, 4),
                     pad4                   |-> Placed(23, 4) ],
         sent  |-> Placed(1, 10) \o LaidRequestHeaderComp43[1].sent \o Placed(19, 8) ] >>

(* Xetra En Light Delete All Quote Request writes every byte where the model places it, and reads it from there *)
LayoutXetraEnLightDeleteAllQuoteRequest ==
    \A at \in DOMAIN LaidXetraEnLightDeleteAllQuoteRequest :
        LET laid == LaidXetraEnLightDeleteAllQuoteRequest[at]
            read == DecodeXetraEnLightDeleteAllQuoteRequest(laid.sent)
        IN  /\ EncodeXetraEnLightDeleteAllQuoteRequest(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Request Header Comp laid out: what each field holds, and the bytes the model sends it as *)
LaidRequestHeaderComp44 ==
    << [ value |-> [ msgSeqNum   |-> Placed(1, 4),
                     senderSubId |-> Placed(5, 4) ],
         sent  |-> Placed(1, 8) ] >>

(* Request Header Comp writes every byte where the model places it, and reads it from there *)
LayoutRequestHeaderComp44 ==
    \A at \in DOMAIN LaidRequestHeaderComp44 :
        LET laid == LaidRequestHeaderComp44[at]
            read == DecodeRequestHeaderComp44(laid.sent)
        IN  /\ EncodeRequestHeaderComp44(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Xetra En Light Enter Quote Request laid out: what each field holds, and the bytes the model sends it as *)
LaidXetraEnLightEnterQuoteRequest ==
    << [ value |-> [ networkMsgId                            |-> Placed(1, 8),
                     pad2                                    |-> Placed(9, 2),
                     requestHeaderComp                       |-> LaidRequestHeaderComp44[1].value,
                     bidPx                                   |-> Placed(19, 8),
                     offerPx                                 |-> Placed(27, 8),
                     bidSize                                 |-> Placed(35, 8),
                     offerSize                               |-> Placed(43, 8),
                     partyIdClientId                         |-> Placed(51, 8),
                     partyIdInvestmentDecisionMaker          |-> Placed(59, 8),
                     executingTrader                         |-> Placed(67, 8),
                     validUntilTime                          |-> Placed(75, 8),
                     marketSegmentId                         |-> Placed(83, 4),
                     negotiationId                           |-> Placed(87, 4),
                     valueCheckTypeQuantity                  |-> Placed(91, 1),
                     valueCheckTypeValue                     |-> Placed(92, 1),
                     tradingCapacity                         |-> Placed(93, 1),
                     orderAttributeLiquidityProvision        |-> Placed(94, 1),
                     executingTraderQualifier                |-> Placed(95, 1),
                     partyIdInvestmentDecisionMakerQualifier |-> Placed(96, 1),
                     quotingFrequency                        |-> Placed(97, 1),
                     partyExecutingFirm                      |-> Placed(98, 5),
                     partyExecutingTrader                    |-> Placed(103, 6),
                     freeText1                               |-> Placed(109, 12),
                     freeText2                               |-> Placed(121, 12),
                     freeText4                               |-> Placed(133, 16),
                     pad6                                    |-> Placed(149, 6) ],
         sent  |-> Placed(1, 10) \o LaidRequestHeaderComp44[1].sent \o Placed(19, 136) ] >>

(* Xetra En Light Enter Quote Request writes every byte where the model places it, and reads it from there *)
LayoutXetraEnLightEnterQuoteRequest ==
    \A at \in DOMAIN LaidXetraEnLightEnterQuoteRequest :
        LET laid == LaidXetraEnLightEnterQuoteRequest[at]
            read == DecodeXetraEnLightEnterQuoteRequest(laid.sent)
        IN  /\ EncodeXetraEnLightEnterQuoteRequest(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Request Header Comp laid out: what each field holds, and the bytes the model sends it as *)
LaidRequestHeaderComp45 ==
    << [ value |-> [ msgSeqNum   |-> Placed(1, 4),
                     senderSubId |-> Placed(5, 4) ],
         sent  |-> Placed(1, 8) ] >>

(* Request Header Comp writes every byte where the model places it, and reads it from there *)
LayoutRequestHeaderComp45 ==
    \A at \in DOMAIN LaidRequestHeaderComp45 :
        LET laid == LaidRequestHeaderComp45[at]
            read == DecodeRequestHeaderComp45(laid.sent)
        IN  /\ EncodeRequestHeaderComp45(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Xetra En Light Hit Quote Request laid out: what each field holds, and the bytes the model sends it as *)
LaidXetraEnLightHitQuoteRequest ==
    << [ value |-> [ networkMsgId                            |-> Placed(1, 8),
                     pad2                                    |-> Placed(9, 2),
                     requestHeaderComp                       |-> LaidRequestHeaderComp45[1].value,
                     quoteId                                 |-> Placed(19, 8),
                     orderQty                                |-> Placed(27, 8),
                     price                                   |-> Placed(35, 8),
                     partyIdClientId                         |-> Placed(43, 8),
                     partyIdInvestmentDecisionMaker          |-> Placed(51, 8),
                     executingTrader                         |-> Placed(59, 8),
                     marketSegmentId                         |-> Placed(67, 4),
                     negotiationId                           |-> Placed(71, 4),
                     side                                    |-> Placed(75, 1),
                     valueCheckTypeQuantity                  |-> Placed(76, 1),
                     valueCheckTypeValue                     |-> Placed(77, 1),
                     tradingCapacity                         |-> Placed(78, 1),
                     orderAttributeLiquidityProvision        |-> Placed(79, 1),
                     executingTraderQualifier                |-> Placed(80, 1),
                     allocMethod                             |-> Placed(81, 1),
                     partyIdInvestmentDecisionMakerQualifier |-> Placed(82, 1),
                     orderOrigination                        |-> Placed(83, 1),
                     partyExecutingFirm                      |-> Placed(84, 5),
                     partyExecutingTrader                    |-> Placed(89, 6),
                     firmTradeId                             |-> Placed(95, 20),
                     freeText1                               |-> Placed(115, 12),
                     freeText2                               |-> Placed(127, 12),
                     freeText4                               |-> Placed(139, 16) ],
         sent  |-> Placed(1, 10) \o LaidRequestHeaderComp45[1].sent \o Placed(19, 136) ] >>

(* Xetra En Light Hit Quote Request writes every byte where the model places it, and reads it from there *)
LayoutXetraEnLightHitQuoteRequest ==
    \A at \in DOMAIN LaidXetraEnLightHitQuoteRequest :
        LET laid == LaidXetraEnLightHitQuoteRequest[at]
            read == DecodeXetraEnLightHitQuoteRequest(laid.sent)
        IN  /\ EncodeXetraEnLightHitQuoteRequest(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Request Header Comp laid out: what each field holds, and the bytes the model sends it as *)
LaidRequestHeaderComp46 ==
    << [ value |-> [ msgSeqNum   |-> Placed(1, 4),
                     senderSubId |-> Placed(5, 4) ],
         sent  |-> Placed(1, 8) ] >>

(* Request Header Comp writes every byte where the model places it, and reads it from there *)
LayoutRequestHeaderComp46 ==
    \A at \in DOMAIN LaidRequestHeaderComp46 :
        LET laid == LaidRequestHeaderComp46[at]
            read == DecodeRequestHeaderComp46(laid.sent)
        IN  /\ EncodeRequestHeaderComp46(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Xetra En Light Target Parties Comp laid out: what each field holds, and the bytes the model sends it as *)
LaidXetraEnLightTargetPartiesComp ==
    << [ value |-> [ targetPartyIdExecutingTrader |-> Placed(1, 4),
                     targetPartyExecutingFirm     |-> Placed(5, 5),
                     targetPartyExecutingTrader   |-> Placed(10, 6),
                     pad1                         |-> Placed(16, 1) ],
         sent  |-> Placed(1, 16) ] >>

(* Xetra En Light Target Parties Comp writes every byte where the model places it, and reads it from there *)
LayoutXetraEnLightTargetPartiesComp ==
    \A at \in DOMAIN LaidXetraEnLightTargetPartiesComp :
        LET laid == LaidXetraEnLightTargetPartiesComp[at]
            read == DecodeXetraEnLightTargetPartiesComp(laid.sent)
        IN  /\ EncodeXetraEnLightTargetPartiesComp(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Xetra En Light Open Negotiation Request laid out: what each field holds, and the bytes the model sends it as *)
LaidXetraEnLightOpenNegotiationRequest ==
    LET first ==
            [ networkMsgId                            |-> Placed(1, 8),
              pad2                                    |-> Placed(9, 2),
              requestHeaderComp                       |-> LaidRequestHeaderComp46[1].value,
              securityId                              |-> Placed(19, 8),
              bidPx                                   |-> Placed(27, 8),
              offerPx                                 |-> Placed(35, 8),
              orderQty                                |-> Placed(43, 8),
              validUntilTime                          |-> Placed(51, 8),
              autoExecLimitPrice                      |-> Placed(59, 8),
              partyIdClientId                         |-> Placed(67, 8),
              partyIdInvestmentDecisionMaker          |-> Placed(75, 8),
              executingTrader                         |-> Placed(83, 8),
              marketSegmentId                         |-> Placed(91, 4),
              settlDate                               |-> Placed(95, 4),
              autoExecExposureDuration                |-> Placed(99, 4),
              autoExecReferencePriceOffset            |-> Placed(103, 4),
              autoExecMinNoOfQuotes                   |-> Placed(107, 4),
              numberOfRespDisclosureInstruction       |-> Placed(112, 1),
              side                                    |-> Placed(113, 1),
              valueCheckTypeValue                     |-> Placed(114, 1),
              valueCheckTypeQuantity                  |-> Placed(115, 1),
              respondentType                          |-> Placed(116, 1),
              bidPxIsLocked                           |-> Placed(117, 1),
              offerPxIsLocked                         |-> Placed(118, 1),
              sideIsLocked                            |-> Placed(119, 1),
              tradingCapacity                         |-> Placed(120, 1),
              autoExecType                            |-> Placed(121, 1),
              sideDisclosureInstruction               |-> Placed(122, 1),
              orderAttributeLiquidityProvision        |-> Placed(123, 1),
              executingTraderQualifier                |-> Placed(124, 1),
              partyIdInvestmentDecisionMakerQualifier |-> Placed(125, 1),
              orderOrigination                        |-> Placed(126, 1),
              quoteCondition                          |-> Placed(127, 1),
              partyExecutingFirm                      |-> Placed(128, 5),
              partyExecutingTrader                    |-> Placed(133, 6),
              freeText5                               |-> Placed(139, 132),
              quoteReqId                              |-> Placed(271, 20),
              freeText1                               |-> Placed(291, 12),
              freeText2                               |-> Placed(303, 12),
              freeText4                               |-> Placed(315, 16),
              xetraEnLightTargetPartiesComp           |-> <<LaidXetraEnLightTargetPartiesComp[1].value, LaidXetraEnLightTargetPartiesComp[1].value>> ]
    IN
    << [ value |-> first,
         sent  |-> Placed(1, 10) \o LaidRequestHeaderComp46[1].sent \o Placed(19, 92) \o <<2>> \o Placed(112, 219) \o LaidXetraEnLightTargetPartiesComp[1].sent \o LaidXetraEnLightTargetPartiesComp[1].sent ],
       [ value |-> [first EXCEPT !.networkMsgId = Paged(1, 8), !.pad2 = Paged(9, 2), !.securityId = Paged(19, 8), !.bidPx = Paged(27, 8), !.offerPx = Paged(35, 8), !.orderQty = Paged(43, 8), !.validUntilTime = Paged(51, 8), !.autoExecLimitPrice = Paged(59, 8), !.partyIdClientId = Paged(67, 8), !.partyIdInvestmentDecisionMaker = Paged(75, 8), !.executingTrader = Paged(83, 8), !.marketSegmentId = Paged(91, 4), !.settlDate = Paged(95, 4), !.autoExecExposureDuration = Paged(99, 4), !.autoExecReferencePriceOffset = Paged(103, 4), !.autoExecMinNoOfQuotes = Paged(107, 4), !.numberOfRespDisclosureInstruction = Paged(112, 1), !.side = Paged(113, 1), !.valueCheckTypeValue = Paged(114, 1), !.valueCheckTypeQuantity = Paged(115, 1), !.respondentType = Paged(116, 1), !.bidPxIsLocked = Paged(117, 1), !.offerPxIsLocked = Paged(118, 1), !.sideIsLocked = Paged(119, 1), !.tradingCapacity = Paged(120, 1), !.autoExecType = Paged(121, 1), !.sideDisclosureInstruction = Paged(122, 1), !.orderAttributeLiquidityProvision = Paged(123, 1), !.executingTraderQualifier = Paged(124, 1), !.partyIdInvestmentDecisionMakerQualifier = Paged(125, 1), !.orderOrigination = Paged(126, 1), !.quoteCondition = Paged(127, 1), !.partyExecutingFirm = Paged(128, 5), !.partyExecutingTrader = Paged(133, 6), !.freeText5 = Paged(139, 132), !.quoteReqId = Paged(271, 20), !.freeText1 = Paged(291, 12), !.freeText2 = Paged(303, 12), !.freeText4 = Paged(315, 16)],
         sent  |-> Paged(1, 10) \o LaidRequestHeaderComp46[1].sent \o Paged(19, 92) \o <<2>> \o Paged(112, 219) \o LaidXetraEnLightTargetPartiesComp[1].sent \o LaidXetraEnLightTargetPartiesComp[1].sent ] >>

(* Xetra En Light Open Negotiation Request writes every byte where the model places it, and reads it from there *)
LayoutXetraEnLightOpenNegotiationRequest ==
    \A at \in DOMAIN LaidXetraEnLightOpenNegotiationRequest :
        LET laid == LaidXetraEnLightOpenNegotiationRequest[at]
            read == DecodeXetraEnLightOpenNegotiationRequest(laid.sent)
        IN  /\ EncodeXetraEnLightOpenNegotiationRequest(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Request Header Comp laid out: what each field holds, and the bytes the model sends it as *)
LaidRequestHeaderComp47 ==
    << [ value |-> [ msgSeqNum   |-> Placed(1, 4),
                     senderSubId |-> Placed(5, 4) ],
         sent  |-> Placed(1, 8) ] >>

(* Request Header Comp writes every byte where the model places it, and reads it from there *)
LayoutRequestHeaderComp47 ==
    \A at \in DOMAIN LaidRequestHeaderComp47 :
        LET laid == LaidRequestHeaderComp47[at]
            read == DecodeRequestHeaderComp47(laid.sent)
        IN  /\ EncodeRequestHeaderComp47(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Xetra En Light Quote Snapshot Request laid out: what each field holds, and the bytes the model sends it as *)
LaidXetraEnLightQuoteSnapshotRequest ==
    << [ value |-> [ networkMsgId      |-> Placed(1, 8),
                     pad2              |-> Placed(9, 2),
                     requestHeaderComp |-> LaidRequestHeaderComp47[1].value ],
         sent  |-> Placed(1, 10) \o LaidRequestHeaderComp47[1].sent ] >>

(* Xetra En Light Quote Snapshot Request writes every byte where the model places it, and reads it from there *)
LayoutXetraEnLightQuoteSnapshotRequest ==
    \A at \in DOMAIN LaidXetraEnLightQuoteSnapshotRequest :
        LET laid == LaidXetraEnLightQuoteSnapshotRequest[at]
            read == DecodeXetraEnLightQuoteSnapshotRequest(laid.sent)
        IN  /\ EncodeXetraEnLightQuoteSnapshotRequest(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Request Header Comp laid out: what each field holds, and the bytes the model sends it as *)
LaidRequestHeaderComp48 ==
    << [ value |-> [ msgSeqNum   |-> Placed(1, 4),
                     senderSubId |-> Placed(5, 4) ],
         sent  |-> Placed(1, 8) ] >>

(* Request Header Comp writes every byte where the model places it, and reads it from there *)
LayoutRequestHeaderComp48 ==
    \A at \in DOMAIN LaidRequestHeaderComp48 :
        LET laid == LaidRequestHeaderComp48[at]
            read == DecodeRequestHeaderComp48(laid.sent)
        IN  /\ EncodeRequestHeaderComp48(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Xetra En Light Quoting Status Request laid out: what each field holds, and the bytes the model sends it as *)
LaidXetraEnLightQuotingStatusRequest ==
    << [ value |-> [ networkMsgId         |-> Placed(1, 8),
                     pad2                 |-> Placed(9, 2),
                     requestHeaderComp    |-> LaidRequestHeaderComp48[1].value,
                     marketSegmentId      |-> Placed(19, 4),
                     negotiationId        |-> Placed(23, 4),
                     quotingStatus        |-> Placed(27, 1),
                     partyExecutingFirm   |-> Placed(28, 5),
                     partyExecutingTrader |-> Placed(33, 6),
                     pad4                 |-> Placed(39, 4) ],
         sent  |-> Placed(1, 10) \o LaidRequestHeaderComp48[1].sent \o Placed(19, 24) ] >>

(* Xetra En Light Quoting Status Request writes every byte where the model places it, and reads it from there *)
LayoutXetraEnLightQuotingStatusRequest ==
    \A at \in DOMAIN LaidXetraEnLightQuotingStatusRequest :
        LET laid == LaidXetraEnLightQuotingStatusRequest[at]
            read == DecodeXetraEnLightQuotingStatusRequest(laid.sent)
        IN  /\ EncodeXetraEnLightQuotingStatusRequest(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Request Header Comp laid out: what each field holds, and the bytes the model sends it as *)
LaidRequestHeaderComp49 ==
    << [ value |-> [ msgSeqNum   |-> Placed(1, 4),
                     senderSubId |-> Placed(5, 4) ],
         sent  |-> Placed(1, 8) ] >>

(* Request Header Comp writes every byte where the model places it, and reads it from there *)
LayoutRequestHeaderComp49 ==
    \A at \in DOMAIN LaidRequestHeaderComp49 :
        LET laid == LaidRequestHeaderComp49[at]
            read == DecodeRequestHeaderComp49(laid.sent)
        IN  /\ EncodeRequestHeaderComp49(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Xetra En Light Target Parties Comp laid out: what each field holds, and the bytes the model sends it as *)
LaidXetraEnLightTargetPartiesComp2 ==
    << [ value |-> [ targetPartyIdExecutingTrader |-> Placed(1, 4),
                     targetPartyExecutingFirm     |-> Placed(5, 5),
                     targetPartyExecutingTrader   |-> Placed(10, 6),
                     pad1                         |-> Placed(16, 1) ],
         sent  |-> Placed(1, 16) ] >>

(* Xetra En Light Target Parties Comp writes every byte where the model places it, and reads it from there *)
LayoutXetraEnLightTargetPartiesComp2 ==
    \A at \in DOMAIN LaidXetraEnLightTargetPartiesComp2 :
        LET laid == LaidXetraEnLightTargetPartiesComp2[at]
            read == DecodeXetraEnLightTargetPartiesComp2(laid.sent)
        IN  /\ EncodeXetraEnLightTargetPartiesComp2(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Xetra En Light Update Negotiation Request laid out: what each field holds, and the bytes the model sends it as *)
LaidXetraEnLightUpdateNegotiationRequest ==
    LET first ==
            [ networkMsgId                            |-> Placed(1, 8),
              pad2                                    |-> Placed(9, 2),
              requestHeaderComp                       |-> LaidRequestHeaderComp49[1].value,
              bidPx                                   |-> Placed(19, 8),
              offerPx                                 |-> Placed(27, 8),
              orderQty                                |-> Placed(35, 8),
              partyIdClientId                         |-> Placed(43, 8),
              partyIdInvestmentDecisionMaker          |-> Placed(51, 8),
              executingTrader                         |-> Placed(59, 8),
              autoExecLimitPrice                      |-> Placed(67, 8),
              autoExecReferencePriceOffset            |-> Placed(75, 4),
              marketSegmentId                         |-> Placed(79, 4),
              negotiationId                           |-> Placed(83, 4),
              settlDate                               |-> Placed(87, 4),
              autoExecExposureDuration                |-> Placed(91, 4),
              autoExecMinNoOfQuotes                   |-> Placed(95, 4),
              numberOfRespDisclosureInstruction       |-> Placed(100, 1),
              side                                    |-> Placed(101, 1),
              valueCheckTypeValue                     |-> Placed(102, 1),
              valueCheckTypeQuantity                  |-> Placed(103, 1),
              respondentType                          |-> Placed(104, 1),
              tradingCapacity                         |-> Placed(105, 1),
              autoExecType                            |-> Placed(106, 1),
              sideDisclosureInstruction               |-> Placed(107, 1),
              orderAttributeLiquidityProvision        |-> Placed(108, 1),
              executingTraderQualifier                |-> Placed(109, 1),
              partyIdInvestmentDecisionMakerQualifier |-> Placed(110, 1),
              orderOrigination                        |-> Placed(111, 1),
              quoteCondition                          |-> Placed(112, 1),
              partyExecutingFirm                      |-> Placed(113, 5),
              partyExecutingTrader                    |-> Placed(118, 6),
              freeText1                               |-> Placed(124, 12),
              freeText2                               |-> Placed(136, 12),
              freeText4                               |-> Placed(148, 16),
              freeText5                               |-> Placed(164, 132),
              pad3                                    |-> Placed(296, 3),
              xetraEnLightTargetPartiesComp           |-> <<LaidXetraEnLightTargetPartiesComp2[1].value, LaidXetraEnLightTargetPartiesComp2[1].value>> ]
    IN
    << [ value |-> first,
         sent  |-> Placed(1, 10) \o LaidRequestHeaderComp49[1].sent \o Placed(19, 80) \o <<2>> \o Placed(100, 199) \o LaidXetraEnLightTargetPartiesComp2[1].sent \o LaidXetraEnLightTargetPartiesComp2[1].sent ],
       [ value |-> [first EXCEPT !.networkMsgId = Paged(1, 8), !.pad2 = Paged(9, 2), !.bidPx = Paged(19, 8), !.offerPx = Paged(27, 8), !.orderQty = Paged(35, 8), !.partyIdClientId = Paged(43, 8), !.partyIdInvestmentDecisionMaker = Paged(51, 8), !.executingTrader = Paged(59, 8), !.autoExecLimitPrice = Paged(67, 8), !.autoExecReferencePriceOffset = Paged(75, 4), !.marketSegmentId = Paged(79, 4), !.negotiationId = Paged(83, 4), !.settlDate = Paged(87, 4), !.autoExecExposureDuration = Paged(91, 4), !.autoExecMinNoOfQuotes = Paged(95, 4), !.numberOfRespDisclosureInstruction = Paged(100, 1), !.side = Paged(101, 1), !.valueCheckTypeValue = Paged(102, 1), !.valueCheckTypeQuantity = Paged(103, 1), !.respondentType = Paged(104, 1), !.tradingCapacity = Paged(105, 1), !.autoExecType = Paged(106, 1), !.sideDisclosureInstruction = Paged(107, 1), !.orderAttributeLiquidityProvision = Paged(108, 1), !.executingTraderQualifier = Paged(109, 1), !.partyIdInvestmentDecisionMakerQualifier = Paged(110, 1), !.orderOrigination = Paged(111, 1), !.quoteCondition = Paged(112, 1), !.partyExecutingFirm = Paged(113, 5), !.partyExecutingTrader = Paged(118, 6), !.freeText1 = Paged(124, 12), !.freeText2 = Paged(136, 12), !.freeText4 = Paged(148, 16), !.freeText5 = Paged(164, 132), !.pad3 = Paged(296, 3)],
         sent  |-> Paged(1, 10) \o LaidRequestHeaderComp49[1].sent \o Paged(19, 80) \o <<2>> \o Paged(100, 199) \o LaidXetraEnLightTargetPartiesComp2[1].sent \o LaidXetraEnLightTargetPartiesComp2[1].sent ] >>

(* Xetra En Light Update Negotiation Request writes every byte where the model places it, and reads it from there *)
LayoutXetraEnLightUpdateNegotiationRequest ==
    \A at \in DOMAIN LaidXetraEnLightUpdateNegotiationRequest :
        LET laid == LaidXetraEnLightUpdateNegotiationRequest[at]
            read == DecodeXetraEnLightUpdateNegotiationRequest(laid.sent)
        IN  /\ EncodeXetraEnLightUpdateNegotiationRequest(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Client Message laid out: what each field holds, and the bytes the model sends it as *)
LaidClientMessage ==
    << [ value |-> [ clientPayload |-> [tag |-> ApproveTesTradeRequestCode, body |-> LaidApproveTesTradeRequest[1].value] ],
         sent  |-> <<160, 0, 0, 0, 107, 41>> \o LaidApproveTesTradeRequest[1].sent ],
       [ value |-> [ clientPayload |-> [tag |-> CrossRequestCode, body |-> LaidCrossRequest[1].value] ],
         sent  |-> <<48, 0, 0, 0, 134, 39>> \o LaidCrossRequest[1].sent ],
       [ value |-> [ clientPayload |-> [tag |-> DeleteAllOrderRequestCode, body |-> LaidDeleteAllOrderRequest[1].value] ],
         sent  |-> <<72, 0, 0, 0, 136, 39>> \o LaidDeleteAllOrderRequest[1].sent ],
       [ value |-> [ clientPayload |-> [tag |-> DeleteAllQuoteRequestCode, body |-> LaidDeleteAllQuoteRequest[1].value] ],
         sent  |-> <<56, 0, 0, 0, 168, 40>> \o LaidDeleteAllQuoteRequest[1].sent ],
       [ value |-> [ clientPayload |-> [tag |-> DeleteOrderSingleRequestCode, body |-> LaidDeleteOrderSingleRequest[1].value] ],
         sent  |-> <<120, 0, 0, 0, 125, 39>> \o LaidDeleteOrderSingleRequest[1].sent ],
       [ value |-> [ clientPayload |-> [tag |-> DeleteTesTradeRequestCode, body |-> LaidDeleteTesTradeRequest[1].value] ],
         sent  |-> <<64, 0, 0, 0, 106, 41>> \o LaidDeleteTesTradeRequest[1].sent ],
       [ value |-> [ clientPayload |-> [tag |-> EnterTesTradeRequestCode, body |-> LaidEnterTesTradeRequest[1].value] ],
         sent  |-> <<176, 0, 0, 0, 104, 41>> \o LaidEnterTesTradeRequest[1].sent ],
       [ value |-> [ clientPayload |-> [tag |-> HeartbeatCode, body |-> LaidHeartbeat[1].value] ],
         sent  |-> <<16, 0, 0, 0, 27, 39>> \o LaidHeartbeat[1].sent ],
       [ value |-> [ clientPayload |-> [tag |-> InquireEnrichmentRuleIdListRequestCode, body |-> LaidInquireEnrichmentRuleIdListRequest[1].value] ],
         sent  |-> <<40, 0, 0, 0, 56, 39>> \o LaidInquireEnrichmentRuleIdListRequest[1].sent ],
       [ value |-> [ clientPayload |-> [tag |-> InquirePreTradeRiskLimitsRequestCode, body |-> LaidInquirePreTradeRiskLimitsRequest[1].value] ],
         sent  |-> <<40, 0, 0, 0, 71, 40>> \o LaidInquirePreTradeRiskLimitsRequest[1].sent ],
       [ value |-> [ clientPayload |-> [tag |-> InquireSessionListRequestCode, body |-> LaidInquireSessionListRequest[1].value] ],
         sent  |-> <<24, 0, 0, 0, 51, 39>> \o LaidInquireSessionListRequest[1].sent ],
       [ value |-> [ clientPayload |-> [tag |-> InquireUserRequestCode, body |-> LaidInquireUserRequest[1].value] ],
         sent  |-> <<40, 0, 0, 0, 54, 39>> \o LaidInquireUserRequest[1].sent ],
       [ value |-> [ clientPayload |-> [tag |-> IssuerSecurityStateChangeRequestCode, body |-> LaidIssuerSecurityStateChangeRequest[1].value] ],
         sent  |-> <<80, 0, 0, 0, 74, 40>> \o LaidIssuerSecurityStateChangeRequest[1].sent ],
       [ value |-> [ clientPayload |-> [tag |-> LogonRequestCode, body |-> LaidLogonRequest[1].value] ],
         sent  |-> <<24, 1, 0, 0, 16, 39>> \o LaidLogonRequest[1].sent ],
       [ value |-> [ clientPayload |-> [tag |-> LogonRequestEncryptedCode, body |-> LaidLogonRequestEncrypted[1].value] ],
         sent  |-> <<168, 3, 0, 0, 56, 74>> \o LaidLogonRequestEncrypted[1].sent ],
       [ value |-> [ clientPayload |-> [tag |-> LogoutRequestCode, body |-> LaidLogoutRequest[1].value] ],
         sent  |-> <<24, 0, 0, 0, 18, 39>> \o LaidLogoutRequest[1].sent ],
       [ value |-> [ clientPayload |-> [tag |-> MassQuoteRequestCode, body |-> LaidMassQuoteRequest[1].value] ],
         sent  |-> <<152, 0, 0, 0, 165, 40>> \o LaidMassQuoteRequest[1].sent ],
       [ value |-> [ clientPayload |-> [tag |-> ModifyOrderRequestCode, body |-> LaidModifyOrderRequest[1].value] ],
         sent  |-> <<8, 1, 0, 0, 156, 39>> \o LaidModifyOrderRequest[1].sent ],
       [ value |-> [ clientPayload |-> [tag |-> ModifyOrderShortRequestCode, body |-> LaidModifyOrderShortRequest[1].value] ],
         sent  |-> <<128, 0, 0, 0, 157, 39>> \o LaidModifyOrderShortRequest[1].sent ],
       [ value |-> [ clientPayload |-> [tag |-> ModifyOrderSingleRequestCode, body |-> LaidModifyOrderSingleRequest[1].value] ],
         sent  |-> <<8, 1, 0, 0, 122, 39>> \o LaidModifyOrderSingleRequest[1].sent ],
       [ value |-> [ clientPayload |-> [tag |-> ModifyOrderSingleShortRequestCode, body |-> LaidModifyOrderSingleShortRequest[1].value] ],
         sent  |-> <<120, 0, 0, 0, 142, 39>> \o LaidModifyOrderSingleShortRequest[1].sent ],
       [ value |-> [ clientPayload |-> [tag |-> ModifyTesTradeRequestCode, body |-> LaidModifyTesTradeRequest[1].value] ],
         sent  |-> <<168, 0, 0, 0, 105, 41>> \o LaidModifyTesTradeRequest[1].sent ],
       [ value |-> [ clientPayload |-> [tag |-> NewOrderRequestCode, body |-> LaidNewOrderRequest[1].value] ],
         sent  |-> <<0, 1, 0, 0, 154, 39>> \o LaidNewOrderRequest[1].sent ],
       [ value |-> [ clientPayload |-> [tag |-> NewOrderShortRequestCode, body |-> LaidNewOrderShortRequest[1].value] ],
         sent  |-> <<120, 0, 0, 0, 155, 39>> \o LaidNewOrderShortRequest[1].sent ],
       [ value |-> [ clientPayload |-> [tag |-> NewOrderSingleRequestCode, body |-> LaidNewOrderSingleRequest[1].value] ],
         sent  |-> <<248, 0, 0, 0, 116, 39>> \o LaidNewOrderSingleRequest[1].sent ],
       [ value |-> [ clientPayload |-> [tag |-> NewOrderSingleShortRequestCode, body |-> LaidNewOrderSingleShortRequest[1].value] ],
         sent  |-> <<112, 0, 0, 0, 141, 39>> \o LaidNewOrderSingleShortRequest[1].sent ],
       [ value |-> [ clientPayload |-> [tag |-> OtcUploadRequestCode, body |-> LaidOtcUploadRequest[1].value] ],
         sent  |-> <<16, 1, 0, 0, 120, 41>> \o LaidOtcUploadRequest[1].sent ],
       [ value |-> [ clientPayload |-> [tag |-> PingRequestCode, body |-> LaidPingRequest[1].value] ],
         sent  |-> <<32, 0, 0, 0, 80, 40>> \o LaidPingRequest[1].sent ],
       [ value |-> [ clientPayload |-> [tag |-> PreTradeRiskLimitsDefinitionRequestCode, body |-> LaidPreTradeRiskLimitsDefinitionRequest[1].value] ],
         sent  |-> <<72, 0, 0, 0, 72, 40>> \o LaidPreTradeRiskLimitsDefinitionRequest[1].sent ],
       [ value |-> [ clientPayload |-> [tag |-> QuoteActivationRequestCode, body |-> LaidQuoteActivationRequest[1].value] ],
         sent  |-> <<56, 0, 0, 0, 163, 40>> \o LaidQuoteActivationRequest[1].sent ],
       [ value |-> [ clientPayload |-> [tag |-> RfqRequestCode, body |-> LaidRfqRequest[1].value] ],
         sent  |-> <<56, 0, 0, 0, 161, 40>> \o LaidRfqRequest[1].sent ],
       [ value |-> [ clientPayload |-> [tag |-> RetransmitMeMessageRequestCode, body |-> LaidRetransmitMeMessageRequest[1].value] ],
         sent  |-> <<64, 0, 0, 0, 42, 39>> \o LaidRetransmitMeMessageRequest[1].sent ],
       [ value |-> [ clientPayload |-> [tag |-> RetransmitRequestCode, body |-> LaidRetransmitRequest[1].value] ],
         sent  |-> <<48, 0, 0, 0, 24, 39>> \o LaidRetransmitRequest[1].sent ],
       [ value |-> [ clientPayload |-> [tag |-> ReverseTesTradeRequestCode, body |-> LaidReverseTesTradeRequest[1].value] ],
         sent  |-> <<40, 0, 0, 0, 134, 41>> \o LaidReverseTesTradeRequest[1].sent ],
       [ value |-> [ clientPayload |-> [tag |-> SingleQuoteRequestCode, body |-> LaidSingleQuoteRequest[1].value] ],
         sent  |-> <<160, 0, 0, 0, 178, 40>> \o LaidSingleQuoteRequest[1].sent ],
       [ value |-> [ clientPayload |-> [tag |-> SpecialistRfqRejectRequestCode, body |-> LaidSpecialistRfqRejectRequest[1].value] ],
         sent  |-> <<56, 0, 0, 0, 181, 40>> \o LaidSpecialistRfqRejectRequest[1].sent ],
       [ value |-> [ clientPayload |-> [tag |-> SpecialistRfqReplyRequestCode, body |-> LaidSpecialistRfqReplyRequest[1].value] ],
         sent  |-> <<88, 0, 0, 0, 182, 40>> \o LaidSpecialistRfqReplyRequest[1].sent ],
       [ value |-> [ clientPayload |-> [tag |-> SpecialistSecurityStateChangeRequestCode, body |-> LaidSpecialistSecurityStateChangeRequest[1].value] ],
         sent  |-> <<40, 0, 0, 0, 77, 40>> \o LaidSpecialistSecurityStateChangeRequest[1].sent ],
       [ value |-> [ clientPayload |-> [tag |-> SubscribeRequestCode, body |-> LaidSubscribeRequest[1].value] ],
         sent  |-> <<32, 0, 0, 0, 41, 39>> \o LaidSubscribeRequest[1].sent ],
       [ value |-> [ clientPayload |-> [tag |-> UnsubscribeRequestCode, body |-> LaidUnsubscribeRequest[1].value] ],
         sent  |-> <<32, 0, 0, 0, 22, 39>> \o LaidUnsubscribeRequest[1].sent ],
       [ value |-> [ clientPayload |-> [tag |-> UserLoginRequestCode, body |-> LaidUserLoginRequest[1].value] ],
         sent  |-> <<64, 0, 0, 0, 34, 39>> \o LaidUserLoginRequest[1].sent ],
       [ value |-> [ clientPayload |-> [tag |-> UserLoginRequestEncryptedCode, body |-> LaidUserLoginRequestEncrypted[1].value] ],
         sent  |-> <<200, 2, 0, 0, 74, 74>> \o LaidUserLoginRequestEncrypted[1].sent ],
       [ value |-> [ clientPayload |-> [tag |-> UserLogoutRequestCode, body |-> LaidUserLogoutRequest[1].value] ],
         sent  |-> <<32, 0, 0, 0, 45, 39>> \o LaidUserLogoutRequest[1].sent ],
       [ value |-> [ clientPayload |-> [tag |-> XetraEnLightDeleteAllQuoteRequestCode, body |-> LaidXetraEnLightDeleteAllQuoteRequest[1].value] ],
         sent  |-> <<32, 0, 0, 0, 69, 42>> \o LaidXetraEnLightDeleteAllQuoteRequest[1].sent ],
       [ value |-> [ clientPayload |-> [tag |-> XetraEnLightEnterQuoteRequestCode, body |-> LaidXetraEnLightEnterQuoteRequest[1].value] ],
         sent  |-> <<160, 0, 0, 0, 50, 42>> \o LaidXetraEnLightEnterQuoteRequest[1].sent ],
       [ value |-> [ clientPayload |-> [tag |-> XetraEnLightHitQuoteRequestCode, body |-> LaidXetraEnLightHitQuoteRequest[1].value] ],
         sent  |-> <<160, 0, 0, 0, 52, 42>> \o LaidXetraEnLightHitQuoteRequest[1].sent ],
       [ value |-> [ clientPayload |-> [tag |-> XetraEnLightOpenNegotiationRequestCode, body |-> LaidXetraEnLightOpenNegotiationRequest[1].value] ],
         sent  |-> <<112, 1, 0, 0, 48, 42>> \o LaidXetraEnLightOpenNegotiationRequest[1].sent ],
       [ value |-> [ clientPayload |-> [tag |-> XetraEnLightQuoteSnapshotRequestCode, body |-> LaidXetraEnLightQuoteSnapshotRequest[1].value] ],
         sent  |-> <<24, 0, 0, 0, 68, 42>> \o LaidXetraEnLightQuoteSnapshotRequest[1].sent ],
       [ value |-> [ clientPayload |-> [tag |-> XetraEnLightQuotingStatusRequestCode, body |-> LaidXetraEnLightQuotingStatusRequest[1].value] ],
         sent  |-> <<48, 0, 0, 0, 65, 42>> \o LaidXetraEnLightQuotingStatusRequest[1].sent ],
       [ value |-> [ clientPayload |-> [tag |-> XetraEnLightUpdateNegotiationRequestCode, body |-> LaidXetraEnLightUpdateNegotiationRequest[1].value] ],
         sent  |-> <<80, 1, 0, 0, 49, 42>> \o LaidXetraEnLightUpdateNegotiationRequest[1].sent ] >>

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

---------------- MODULE Eurex_T7_Eti_v10_0_Server_Captures -----------------
(***************************************************************************)
(* Recorded Eurex Exchange Enhanced Trading Interface v10.0 packets, as    *)
(* the bytes they were captured as. Each one decodes, consumes the whole   *)
(* packet, encodes back to exactly the bytes it was read from, and holds   *)
(* the values another reader of the same model takes from those bytes.     *)
(***************************************************************************)
EXTENDS Eurex_T7_Eti_v10_0_Server

OrderExecResponseCapture ==
    << 16, 1, 0, 0, 119, 39, 80, 0, 88, 146, 239, 99, 225, 71, 66, 23,
       235, 1, 241, 99, 225, 71, 66, 23, 89, 19, 245, 99, 225, 71, 66, 23,
       5, 21, 245, 99, 225, 71, 66, 23, 196, 199, 245, 99, 225, 71, 66, 23,
       3, 0, 0, 0, 1, 0, 4, 23, 66, 64, 6, 132, 168, 140, 31, 0,
       0, 0, 0, 0, 0, 0, 1, 1, 69, 85, 181, 16, 241, 69, 66, 23,
       1, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0,
       2, 0, 0, 0, 163, 2, 0, 1, 186, 192, 241, 99, 225, 71, 66, 23,
       255, 255, 255, 255, 255, 255, 255, 255, 255, 255, 255, 255, 255, 255, 255, 255,
       0, 0, 0, 0, 0, 0, 0, 0, 16, 39, 0, 0, 0, 0, 0, 0,
       0, 0, 0, 0, 0, 0, 0, 0, 163, 2, 0, 0, 2, 0, 101, 0,
       2, 5, 50, 70, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0,
       0, 232, 118, 72, 23, 0, 0, 0, 16, 39, 0, 0, 0, 0, 0, 0,
       2, 0, 0, 5, 144, 1, 0, 5, 2, 0, 0, 0, 0, 0, 0, 0,
       192, 191, 94, 0, 0, 0, 0, 0, 0, 156, 244, 4, 96, 0, 0, 0,
       16, 39, 0, 0, 0, 0, 0, 0, 145, 1, 0, 5, 1, 1, 0, 0,
       67, 73, 99, 0, 0, 0, 0, 0, 0, 180, 125, 188, 72, 0, 0, 0,
       16, 39, 0, 0, 0, 0, 0, 0, 146, 1, 0, 5, 2, 1, 0, 0 >>

Captures == { OrderExecResponseCapture }

(* Every recorded packet reads, reads whole, and writes back unchanged *)
CapturesRoundTrip ==
    \A bytes \in Captures :
        LET read == DecodeServerPacket(bytes)
        IN  /\ read.ok
            /\ read.rest = << >>
            /\ EncodeServerPacket(read.value) = bytes

(* Every recorded packet is bytes *)
CapturesAreBytes == \A bytes \in Captures : \A i \in 1 .. Len(bytes) : bytes[i] \in Byte

(* The model's parser reads no value from these, which are held to the bytes that lie there: Pad2, Pad7 *)

OrderExecResponseCaptureHolds ==
    [ serverMessage |-> << [ serverPayload |-> [ tag |-> 10103,
                                                 body |-> [ pad2 |-> <<80, 0>>,
                                                            responseHeaderMeComp |-> [ requestTime |-> <<88, 146, 239, 99, 225, 71, 66, 23>>,
                                                                                       trdRegTsTimeIn |-> <<235, 1, 241, 99, 225, 71, 66, 23>>,
                                                                                       trdRegTsTimeOut |-> <<89, 19, 245, 99, 225, 71, 66, 23>>,
                                                                                       responseIn |-> <<5, 21, 245, 99, 225, 71, 66, 23>>,
                                                                                       sendingTime |-> <<196, 199, 245, 99, 225, 71, 66, 23>>,
                                                                                       msgSeqNum |-> <<3, 0, 0, 0>>,
                                                                                       partitionId |-> <<1, 0>>,
                                                                                       applId |-> <<4>>,
                                                                                       applMsgId |-> <<23, 66, 64, 6, 132, 168, 140, 31, 0, 0, 0, 0, 0, 0, 0, 1>>,
                                                                                       lastFragment |-> <<1>> ],
                                                            orderId |-> <<69, 85, 181, 16, 241, 69, 66, 23>>,
                                                            clOrdId |-> <<1, 0, 0, 0, 0, 0, 0, 0>>,
                                                            origClOrdId |-> <<1, 0, 0, 0, 0, 0, 0, 0>>,
                                                            securityId |-> <<2, 0, 0, 0, 163, 2, 0, 1>>,
                                                            execId |-> <<186, 192, 241, 99, 225, 71, 66, 23>>,
                                                            trdRegTsEntryTime |-> <<255, 255, 255, 255, 255, 255, 255, 255>>,
                                                            trdRegTsTimePriority |-> <<255, 255, 255, 255, 255, 255, 255, 255>>,
                                                            leavesQty |-> <<0, 0, 0, 0, 0, 0, 0, 0>>,
                                                            cumQty |-> <<16, 39, 0, 0, 0, 0, 0, 0>>,
                                                            cxlQty |-> <<0, 0, 0, 0, 0, 0, 0, 0>>,
                                                            marketSegmentId |-> <<163, 2, 0, 0>>,
                                                            execRestatementReason |-> <<101, 0>>,
                                                            side |-> <<2>>,
                                                            productComplex |-> <<5>>,
                                                            ordStatus |-> <<50>>,
                                                            execType |-> <<70>>,
                                                            triggered |-> <<0>>,
                                                            crossedIndicator |-> <<0>>,
                                                            transactionDelayIndicator |-> <<0>>,
                                                            pad7 |-> <<0, 0, 0, 0, 0, 0, 0>>,
                                                            fillsGrpComp |-> << [ fillPx |-> <<0, 232, 118, 72, 23, 0, 0, 0>>,
                                                                                  fillQty |-> <<16, 39, 0, 0, 0, 0, 0, 0>>,
                                                                                  fillMatchId |-> <<2, 0, 0, 5>>,
                                                                                  fillExecId |-> <<144, 1, 0, 5>>,
                                                                                  fillLiquidityInd |-> <<2>>,
                                                                                  pad7 |-> <<0, 0, 0, 0, 0, 0, 0>> ] >>,
                                                            instrmntLegExecGrpComp |-> << [ legSecurityId |-> <<192, 191, 94, 0, 0, 0, 0, 0>>,
                                                                                            legLastPx |-> <<0, 156, 244, 4, 96, 0, 0, 0>>,
                                                                                            legLastQty |-> <<16, 39, 0, 0, 0, 0, 0, 0>>,
                                                                                            legExecId |-> <<145, 1, 0, 5>>,
                                                                                            legSide |-> <<1>>,
                                                                                            fillRefId |-> <<1>>,
                                                                                            pad2 |-> <<0, 0>> ],
                                                                                          [ legSecurityId |-> <<67, 73, 99, 0, 0, 0, 0, 0>>,
                                                                                            legLastPx |-> <<0, 180, 125, 188, 72, 0, 0, 0>>,
                                                                                            legLastQty |-> <<16, 39, 0, 0, 0, 0, 0, 0>>,
                                                                                            legExecId |-> <<146, 1, 0, 5>>,
                                                                                            legSide |-> <<2>>,
                                                                                            fillRefId |-> <<1>>,
                                                                                            pad2 |-> <<0, 0>> ] >>,
                                                            orderEventGrpComp |-> << >> ] ] ] >> ]

(* Every recorded packet holds what the model's parser reads from it, apart from this module *)
CapturesHoldValues ==
    /\ DecodeServerPacket(OrderExecResponseCapture).value = OrderExecResponseCaptureHolds

=============================================================================

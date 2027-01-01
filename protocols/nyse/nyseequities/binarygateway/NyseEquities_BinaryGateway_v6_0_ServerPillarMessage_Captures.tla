---- MODULE NyseEquities_BinaryGateway_v6_0_ServerPillarMessage_Captures ----
(***************************************************************************)
(* Recorded New York Stock Exchange Binary Gateway v6.0 packets, as the    *)
(* bytes they were captured as. Each one decodes, consumes the whole       *)
(* packet, encodes back to exactly the bytes it was read from, and holds   *)
(* the values another reader of the same model takes from those bytes.     *)
(***************************************************************************)
EXTENDS NyseEquities_BinaryGateway_v6_0_ServerPillarMessage

CloseResponseCapture ==
    << 8, 2, 13, 0, 1, 0, 0, 0, 1, 1, 0, 33, 0 >>

EquitiesSymbolReferenceDataMessageCapture ==
    << 5, 9, 88, 0, 1, 0, 0, 0, 1, 1, 0, 33, 1, 0, 0, 0,
       0, 0, 0, 0, 0, 0, 0, 0, 0, 83, 88, 132, 166, 243, 134, 24,
       50, 2, 56, 0, 0, 83, 88, 132, 166, 243, 134, 24, 233, 3, 0, 0,
       80, 84, 69, 83, 84, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32,
       32, 32, 32, 32, 32, 32, 32, 32, 65, 82, 67, 88, 100, 1, 0, 0,
       0, 0, 0, 0, 0, 2, 0, 1 >>

ExecutionReportMessageCapture ==
    << 5, 9, 116, 0, 1, 0, 0, 0, 1, 1, 0, 13, 12, 0, 0, 0,
       0, 0, 0, 0, 0, 0, 0, 0, 128, 218, 68, 234, 166, 243, 134, 24,
       144, 2, 84, 0, 128, 218, 68, 234, 166, 243, 134, 24, 233, 3, 0, 0,
       84, 69, 83, 84, 162, 187, 13, 0, 0, 0, 0, 0, 234, 3, 0, 0,
       0, 0, 0, 0, 97, 174, 10, 0, 0, 0, 0, 0, 64, 66, 24, 61,
       0, 0, 0, 0, 0, 0, 0, 0, 200, 0, 0, 0, 200, 0, 0, 0,
       82, 0, 0, 0, 0, 0, 0, 0, 0, 1, 128, 0, 0, 0, 0, 0,
       0, 0, 0, 0 >>

HeartbeatCapture ==
    << 4, 2, 4, 0 >>

LoginResponseCapture ==
    << 2, 2, 21, 0, 84, 69, 83, 84, 85, 83, 69, 82, 32, 32, 32, 32,
       32, 32, 32, 32, 0 >>

OpenResponseCapture ==
    << 6, 2, 14, 0, 1, 0, 0, 0, 1, 1, 0, 15, 0, 2 >>

OrderAndCancelReplaceAcknowledgementMessageCapture ==
    << 5, 9, 175, 0, 1, 0, 0, 0, 1, 1, 0, 13, 10, 0, 0, 0,
       0, 0, 0, 0, 0, 0, 0, 0, 128, 16, 170, 174, 166, 243, 134, 24,
       96, 2, 143, 0, 128, 16, 170, 174, 166, 243, 134, 24, 233, 3, 0, 0,
       84, 69, 83, 84, 0, 0, 0, 0, 0, 233, 3, 0, 0, 0, 0, 0,
       0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 64, 224, 64, 17, 0,
       34, 64, 66, 24, 61, 0, 0, 0, 0, 44, 1, 0, 0, 0, 0, 0,
       0, 161, 187, 13, 0, 0, 0, 0, 0, 44, 1, 0, 0, 64, 66, 24,
       61, 0, 0, 0, 0, 0, 53, 0, 0, 0, 127, 0, 1, 0, 0, 0,
       0, 0, 0, 0, 0, 0, 65, 2, 41, 0, 0, 0, 0, 0, 0, 100,
       0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0,
       0, 0, 0, 0, 0, 0, 0, 128, 16, 170, 174, 166, 243, 134, 24 >>

StreamAvailCapture ==
    << 3, 2, 21, 0, 1, 0, 0, 0, 1, 1, 0, 15, 1, 0, 0, 0,
       0, 0, 0, 0, 6 >>

Captures == { CloseResponseCapture, EquitiesSymbolReferenceDataMessageCapture, ExecutionReportMessageCapture, HeartbeatCapture, LoginResponseCapture, OpenResponseCapture, OrderAndCancelReplaceAcknowledgementMessageCapture, StreamAvailCapture }

(* Every recorded packet reads, reads whole, and writes back unchanged *)
CapturesRoundTrip ==
    \A bytes \in Captures :
        LET read == DecodeServerPillarMessage(bytes)
        IN  /\ read.ok
            /\ read.rest = << >>
            /\ EncodeServerPillarMessage(read.value) = bytes

(* Every recorded packet is bytes *)
CapturesAreBytes == \A bytes \in Captures : \A i \in 1 .. Len(bytes) : bytes[i] \in Byte

(* The model's parser reads no value from these, which are held to the bytes that lie there: Reserved 4, Reserved 7, Reserved 3, Reserved 8 *)

CloseResponseCaptureHolds ==
    [ serverMessage |-> [ tag |-> 520,
                          body |-> [ streamId |-> [ sess |-> <<1, 0, 0, 0>>, value |-> <<1, 1, 0, 33>> ], status |-> <<0>> ] ] ]

EquitiesSymbolReferenceDataMessageCaptureHolds ==
    [ serverMessage |-> [ tag |-> 2309,
                          body |-> [ seqMsgId |-> [ streamId |-> [ sess |-> <<1, 0, 0, 0>>, value |-> <<1, 1, 0, 33>> ],
                                                    seq |-> <<1, 0, 0, 0, 0, 0, 0, 0>> ],
                                     reserved4 |-> <<0, 0, 0, 0>>,
                                     timestamp |-> <<0, 83, 88, 132, 166, 243, 134, 24>>,
                                     serverSequencedMessage |-> [ tag |-> 562,
                                                                  body |-> [ transactTime |-> <<0, 83, 88, 132, 166, 243, 134, 24>>,
                                                                             symbolId |-> <<233, 3, 0, 0>>,
                                                                             nyseSymbol |-> <<80, 84, 69, 83, 84, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32>>,
                                                                             listedMic |-> <<65, 82, 67, 88>>,
                                                                             roundLotSize |-> <<100>>,
                                                                             advRiskRangeId |-> <<1>>,
                                                                             reserved7 |-> <<0, 0, 0, 0, 0, 0, 0>>,
                                                                             mpvClassId |-> <<2, 0>>,
                                                                             testSymbolIndicator |-> <<1>> ] ] ] ] ]

ExecutionReportMessageCaptureHolds ==
    [ serverMessage |-> [ tag |-> 2309,
                          body |-> [ seqMsgId |-> [ streamId |-> [ sess |-> <<1, 0, 0, 0>>, value |-> <<1, 1, 0, 13>> ],
                                                    seq |-> <<12, 0, 0, 0, 0, 0, 0, 0>> ],
                                     reserved4 |-> <<0, 0, 0, 0>>,
                                     timestamp |-> <<128, 218, 68, 234, 166, 243, 134, 24>>,
                                     serverSequencedMessage |-> [ tag |-> 656,
                                                                  body |-> [ transactTime |-> <<128, 218, 68, 234, 166, 243, 134, 24>>,
                                                                             symbolId |-> <<233, 3, 0, 0>>,
                                                                             mpid |-> <<84, 69, 83, 84>>,
                                                                             orderId |-> <<162, 187, 13, 0, 0, 0, 0, 0>>,
                                                                             clOrdId |-> <<234, 3, 0, 0, 0, 0, 0, 0>>,
                                                                             dealId |-> <<97, 174, 10, 0, 0, 0, 0, 0>>,
                                                                             lastPx |-> <<64, 66, 24, 61, 0, 0, 0, 0>>,
                                                                             leavesQty |-> <<0, 0, 0, 0>>,
                                                                             cumQty |-> <<200, 0, 0, 0>>,
                                                                             lastQty |-> <<200, 0, 0, 0>>,
                                                                             liquidityIndicator |-> <<82, 0, 0, 0>>,
                                                                             bitfieldExecutionDetails |-> <<0>>,
                                                                             reserved3 |-> <<0, 0, 0>>,
                                                                             locateReqdU81 |-> <<0>>,
                                                                             participantType |-> <<1>>,
                                                                             reasonCode |-> <<128, 0>>,
                                                                             userData |-> <<0, 0, 0, 0, 0, 0, 0, 0>>,
                                                                             seqMsgLengthChoice |-> [ tag |-> 84, body |-> [empty |-> 0] ] ] ] ] ] ]

HeartbeatCaptureHolds ==
    [ serverMessage |-> [ tag |-> 516, body |-> [empty |-> 0] ] ]

LoginResponseCaptureHolds ==
    [ serverMessage |-> [ tag |-> 514,
                          body |-> [ username |-> <<84, 69, 83, 84, 85, 83, 69, 82, 32, 32, 32, 32, 32, 32, 32, 32>>,
                                     status |-> <<0>> ] ] ]

OpenResponseCaptureHolds ==
    [ serverMessage |-> [ tag |-> 518,
                          body |-> [ streamId |-> [ sess |-> <<1, 0, 0, 0>>, value |-> <<1, 1, 0, 15>> ],
                                     status |-> <<0>>,
                                     access |-> <<2>> ] ] ]

OrderAndCancelReplaceAcknowledgementMessageCaptureHolds ==
    [ serverMessage |-> [ tag |-> 2309,
                          body |-> [ seqMsgId |-> [ streamId |-> [ sess |-> <<1, 0, 0, 0>>, value |-> <<1, 1, 0, 13>> ],
                                                    seq |-> <<10, 0, 0, 0, 0, 0, 0, 0>> ],
                                     reserved4 |-> <<0, 0, 0, 0>>,
                                     timestamp |-> <<128, 16, 170, 174, 166, 243, 134, 24>>,
                                     serverSequencedMessage |-> [ tag |-> 608,
                                                                  body |-> [ transactTime |-> <<128, 16, 170, 174, 166, 243, 134, 24>>,
                                                                             symbolId |-> <<233, 3, 0, 0>>,
                                                                             mpid |-> <<84, 69, 83, 84>>,
                                                                             mmid |-> <<0, 0, 0, 0>>,
                                                                             mpsubid1 |-> <<0>>,
                                                                             clOrdId |-> <<233, 3, 0, 0, 0, 0, 0, 0>>,
                                                                             origClOrdId |-> <<0, 0, 0, 0, 0, 0, 0, 0>>,
                                                                             bitfieldOrderInstructions |-> <<0, 0, 64, 224, 64, 17, 0, 34>>,
                                                                             price |-> <<64, 66, 24, 61, 0, 0, 0, 0>>,
                                                                             orderQty |-> <<44, 1, 0, 0>>,
                                                                             minQty |-> <<0, 0, 0, 0>>,
                                                                             orderId |-> <<161, 187, 13, 0, 0, 0, 0, 0>>,
                                                                             leavesQty |-> <<44, 1, 0, 0>>,
                                                                             workingPrice |-> <<64, 66, 24, 61, 0, 0, 0, 0>>,
                                                                             workingAwayFromDisplay |-> <<0>>,
                                                                             preLiquidityIndicator |-> <<53, 0, 0, 0>>,
                                                                             reasonCode |-> <<127, 0>>,
                                                                             ackType |-> <<1>>,
                                                                             bitfieldFlowIndicator |-> <<0>>,
                                                                             userData |-> <<0, 0, 0, 0, 0, 0, 0, 0>>,
                                                                             seqMsgLengthChoice |-> [ tag |-> 143,
                                                                                                      body |-> [ subMsgHeader |-> [ subMsgType |-> <<65, 2>>, subMsgLength |-> <<41, 0>> ],
                                                                                                                 deliverToCompId |-> <<0, 0, 0, 0, 0>>,
                                                                                                                 maxFloor |-> <<100, 0, 0, 0>>,
                                                                                                                 locateBroker |-> <<0, 0, 0, 0>>,
                                                                                                                 reserved8 |-> <<0, 0, 0, 0, 0, 0, 0, 0>>,
                                                                                                                 offsetPrice |-> <<0, 0, 0, 0, 0, 0, 0, 0>>,
                                                                                                                 effectiveTime |-> <<128, 16, 170, 174, 166, 243, 134, 24>> ] ] ] ] ] ] ]

StreamAvailCaptureHolds ==
    [ serverMessage |-> [ tag |-> 515,
                          body |-> [ streamId |-> [ sess |-> <<1, 0, 0, 0>>, value |-> <<1, 1, 0, 15>> ],
                                     nextSeq |-> <<1, 0, 0, 0, 0, 0, 0, 0>>,
                                     access |-> <<6>> ] ] ]

(* Every recorded packet holds what the model's parser reads from it, apart from this module *)
CapturesHoldValues ==
    /\ DecodeServerPillarMessage(CloseResponseCapture).value = CloseResponseCaptureHolds
    /\ DecodeServerPillarMessage(EquitiesSymbolReferenceDataMessageCapture).value = EquitiesSymbolReferenceDataMessageCaptureHolds
    /\ DecodeServerPillarMessage(ExecutionReportMessageCapture).value = ExecutionReportMessageCaptureHolds
    /\ DecodeServerPillarMessage(HeartbeatCapture).value = HeartbeatCaptureHolds
    /\ DecodeServerPillarMessage(LoginResponseCapture).value = LoginResponseCaptureHolds
    /\ DecodeServerPillarMessage(OpenResponseCapture).value = OpenResponseCaptureHolds
    /\ DecodeServerPillarMessage(OrderAndCancelReplaceAcknowledgementMessageCapture).value = OrderAndCancelReplaceAcknowledgementMessageCaptureHolds
    /\ DecodeServerPillarMessage(StreamAvailCapture).value = StreamAvailCaptureHolds

=============================================================================

--------------- MODULE Tsx_QuantumFeedLevel2_v2_10_Captures ----------------
(***************************************************************************)
(* Recorded TMX Group Quantum Feed Level 2 v2.10 packets, as the bytes     *)
(* they were captured as. Each one decodes, consumes the whole packet,     *)
(* encodes back to exactly the bytes it was read from, and holds the       *)
(* values another reader of the same model takes from those bytes.         *)
(***************************************************************************)
EXTENDS Tsx_QuantumFeedLevel2_v2_10

AssignCopOrdersMessageCapture ==
    << 2, 88, 49, 194, 0, 93, 105, 15, 0, 48, 1, 188, 0, 65, 210, 81,
       224, 0, 0, 21, 16, 1, 0, 72, 66, 77, 32, 32, 32, 32, 32, 32,
       96, 5, 184, 0, 0, 0, 0, 0, 83, 124, 0, 4, 110, 199, 131, 199,
       150, 71, 0, 7, 0, 40, 175, 44, 72, 199, 150, 71, 0, 2, 0, 2,
       56, 98, 191, 199, 150, 71, 0, 2, 0, 4, 56, 98, 191, 199, 150, 71,
       0, 79, 0, 13, 56, 98, 191, 199, 150, 71, 0, 0, 0, 0, 0, 0,
       0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0,
       0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0,
       0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0,
       0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0,
       0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0,
       0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 58,
       18, 97, 6, 146, 21, 5, 0 >>

OrderBookedMessageCapture ==
    << 2, 88, 49, 66, 0, 193, 105, 15, 0, 48, 1, 60, 0, 80, 210, 81,
       213, 0, 0, 47, 199, 0, 0, 67, 68, 90, 46, 65, 32, 32, 32, 32,
       9, 0, 66, 178, 56, 98, 191, 199, 150, 71, 0, 64, 0, 145, 1, 0,
       0, 0, 0, 64, 31, 0, 0, 84, 191, 95, 6, 146, 21, 5, 0, 84,
       191, 95, 6, 146, 21, 5, 0 >>

OrderCancelledMessageCapture ==
    << 2, 88, 49, 46, 0, 93, 105, 15, 0, 48, 1, 40, 0, 81, 210, 81,
       213, 0, 0, 46, 199, 0, 0, 67, 68, 90, 46, 65, 32, 32, 32, 32,
       9, 0, 66, 171, 56, 98, 191, 199, 150, 71, 0, 84, 191, 95, 6, 146,
       21, 5, 0 >>

TradeReportMessageCapture ==
    << 2, 88, 49, 85, 0, 193, 105, 15, 0, 48, 1, 79, 0, 83, 210, 81,
       252, 0, 0, 117, 96, 0, 0, 77, 70, 67, 32, 32, 32, 32, 32, 32,
       53, 0, 0, 0, 192, 243, 94, 1, 0, 0, 0, 0, 100, 0, 0, 0,
       9, 0, 2, 56, 98, 191, 199, 150, 71, 0, 120, 5, 0, 0, 9, 0,
       7, 56, 98, 191, 199, 150, 71, 0, 0, 0, 0, 0, 78, 72, 107, 1,
       0, 32, 150, 119, 97, 6, 146, 21, 5, 0 >>

Captures == { AssignCopOrdersMessageCapture, OrderBookedMessageCapture, OrderCancelledMessageCapture, TradeReportMessageCapture }

(* Every recorded packet reads, reads whole, and writes back unchanged *)
CapturesRoundTrip ==
    \A bytes \in Captures :
        LET read == ReadPacketAll(bytes)
        IN  /\ read.ok
            /\ read.rest = << >>
            /\ EncodePacketList(read.value) = bytes

(* Every recorded packet is bytes *)
CapturesAreBytes == \A bytes \in Captures : \A i \in 1 .. Len(bytes) : bytes[i] \in Byte

AssignCopOrdersMessageCaptureHolds ==
    << [ startOfFrame |-> <<2>>,
         protocolName |-> <<88>>,
         protocolVersion |-> <<49>>,
         sessionId |-> <<93, 105, 15, 0>>,
         ackRequiredPossDup |-> <<48>>,
         numBody |-> 1,
         packetTail |-> [ there |-> TRUE,
                          value |-> [ packetBody |-> [ tag |-> 65,
                                                       body |-> [ entries |-> << [ businessHeader |-> [ msgVersion |-> <<210>>,
                                                                                                        sourceId |-> <<81>>,
                                                                                                        streamId |-> <<224, 0>>,
                                                                                                        sequence0 |-> <<0>>,
                                                                                                        sequence1 |-> <<21, 16, 1, 0>> ],
                                                                                   businessMessage |-> [ tag |-> 65,
                                                                                                         body |-> [ symbol |-> <<72, 66, 77, 32, 32, 32, 32, 32, 32>>,
                                                                                                                    calculatedOpeningPrice |-> <<96, 5, 184, 0, 0, 0, 0, 0>>,
                                                                                                                    orderSide |-> <<83>>,
                                                                                                                    copOrder |-> << [ brokerNumber |-> <<124, 0>>, orderId |-> <<4, 110, 199, 131, 199, 150, 71, 0>> ],
                                                                                                                                    [ brokerNumber |-> <<7, 0>>, orderId |-> <<40, 175, 44, 72, 199, 150, 71, 0>> ],
                                                                                                                                    [ brokerNumber |-> <<2, 0>>, orderId |-> <<2, 56, 98, 191, 199, 150, 71, 0>> ],
                                                                                                                                    [ brokerNumber |-> <<2, 0>>, orderId |-> <<4, 56, 98, 191, 199, 150, 71, 0>> ],
                                                                                                                                    [ brokerNumber |-> <<79, 0>>, orderId |-> <<13, 56, 98, 191, 199, 150, 71, 0>> ],
                                                                                                                                    [ brokerNumber |-> <<0, 0>>, orderId |-> <<0, 0, 0, 0, 0, 0, 0, 0>> ],
                                                                                                                                    [ brokerNumber |-> <<0, 0>>, orderId |-> <<0, 0, 0, 0, 0, 0, 0, 0>> ],
                                                                                                                                    [ brokerNumber |-> <<0, 0>>, orderId |-> <<0, 0, 0, 0, 0, 0, 0, 0>> ],
                                                                                                                                    [ brokerNumber |-> <<0, 0>>, orderId |-> <<0, 0, 0, 0, 0, 0, 0, 0>> ],
                                                                                                                                    [ brokerNumber |-> <<0, 0>>, orderId |-> <<0, 0, 0, 0, 0, 0, 0, 0>> ],
                                                                                                                                    [ brokerNumber |-> <<0, 0>>, orderId |-> <<0, 0, 0, 0, 0, 0, 0, 0>> ],
                                                                                                                                    [ brokerNumber |-> <<0, 0>>, orderId |-> <<0, 0, 0, 0, 0, 0, 0, 0>> ],
                                                                                                                                    [ brokerNumber |-> <<0, 0>>, orderId |-> <<0, 0, 0, 0, 0, 0, 0, 0>> ],
                                                                                                                                    [ brokerNumber |-> <<0, 0>>, orderId |-> <<0, 0, 0, 0, 0, 0, 0, 0>> ],
                                                                                                                                    [ brokerNumber |-> <<0, 0>>, orderId |-> <<0, 0, 0, 0, 0, 0, 0, 0>> ] >>,
                                                                                                                    tradingSystemTimeStamp |-> <<58, 18, 97, 6, 146, 21, 5, 0>> ] ] ] >> ] ] ] ] ] >>

OrderBookedMessageCaptureHolds ==
    << [ startOfFrame |-> <<2>>,
         protocolName |-> <<88>>,
         protocolVersion |-> <<49>>,
         sessionId |-> <<193, 105, 15, 0>>,
         ackRequiredPossDup |-> <<48>>,
         numBody |-> 1,
         packetTail |-> [ there |-> TRUE,
                          value |-> [ packetBody |-> [ tag |-> 80,
                                                       body |-> [ entries |-> << [ businessHeader |-> [ msgVersion |-> <<210>>,
                                                                                                        sourceId |-> <<81>>,
                                                                                                        streamId |-> <<213, 0>>,
                                                                                                        sequence0 |-> <<0>>,
                                                                                                        sequence1 |-> <<47, 199, 0, 0>> ],
                                                                                   businessMessage |-> [ tag |-> 80,
                                                                                                         body |-> [ symbol |-> <<67, 68, 90, 46, 65, 32, 32, 32, 32>>,
                                                                                                                    brokerNumber |-> <<9, 0>>,
                                                                                                                    orderSide |-> <<66>>,
                                                                                                                    orderId |-> <<178, 56, 98, 191, 199, 150, 71, 0>>,
                                                                                                                    price |-> <<64, 0, 145, 1, 0, 0, 0, 0>>,
                                                                                                                    volume |-> <<64, 31, 0, 0>>,
                                                                                                                    priorityTimeStamp |-> <<84, 191, 95, 6, 146, 21, 5, 0>>,
                                                                                                                    tradingSystemTimeStamp |-> <<84, 191, 95, 6, 146, 21, 5, 0>> ] ] ] >> ] ] ] ] ] >>

OrderCancelledMessageCaptureHolds ==
    << [ startOfFrame |-> <<2>>,
         protocolName |-> <<88>>,
         protocolVersion |-> <<49>>,
         sessionId |-> <<93, 105, 15, 0>>,
         ackRequiredPossDup |-> <<48>>,
         numBody |-> 1,
         packetTail |-> [ there |-> TRUE,
                          value |-> [ packetBody |-> [ tag |-> 81,
                                                       body |-> [ entries |-> << [ businessHeader |-> [ msgVersion |-> <<210>>,
                                                                                                        sourceId |-> <<81>>,
                                                                                                        streamId |-> <<213, 0>>,
                                                                                                        sequence0 |-> <<0>>,
                                                                                                        sequence1 |-> <<46, 199, 0, 0>> ],
                                                                                   businessMessage |-> [ tag |-> 81,
                                                                                                         body |-> [ symbol |-> <<67, 68, 90, 46, 65, 32, 32, 32, 32>>,
                                                                                                                    brokerNumber |-> <<9, 0>>,
                                                                                                                    orderSide |-> <<66>>,
                                                                                                                    orderId |-> <<171, 56, 98, 191, 199, 150, 71, 0>>,
                                                                                                                    tradingSystemTimeStamp |-> <<84, 191, 95, 6, 146, 21, 5, 0>> ] ] ] >> ] ] ] ] ] >>

TradeReportMessageCaptureHolds ==
    << [ startOfFrame |-> <<2>>,
         protocolName |-> <<88>>,
         protocolVersion |-> <<49>>,
         sessionId |-> <<193, 105, 15, 0>>,
         ackRequiredPossDup |-> <<48>>,
         numBody |-> 1,
         packetTail |-> [ there |-> TRUE,
                          value |-> [ packetBody |-> [ tag |-> 83,
                                                       body |-> [ entries |-> << [ businessHeader |-> [ msgVersion |-> <<210>>,
                                                                                                        sourceId |-> <<81>>,
                                                                                                        streamId |-> <<252, 0>>,
                                                                                                        sequence0 |-> <<0>>,
                                                                                                        sequence1 |-> <<117, 96, 0, 0>> ],
                                                                                   businessMessage |-> [ tag |-> 83,
                                                                                                         body |-> [ symbol |-> <<77, 70, 67, 32, 32, 32, 32, 32, 32>>,
                                                                                                                    tradeNumber |-> <<53, 0, 0, 0>>,
                                                                                                                    price |-> <<192, 243, 94, 1, 0, 0, 0, 0>>,
                                                                                                                    volume |-> <<100, 0, 0, 0>>,
                                                                                                                    buyBrokerNumber |-> <<9, 0>>,
                                                                                                                    buyOrderId |-> <<2, 56, 98, 191, 199, 150, 71, 0>>,
                                                                                                                    buyDisplayVolume |-> <<120, 5, 0, 0>>,
                                                                                                                    sellBrokerNumber |-> <<9, 0>>,
                                                                                                                    sellOrderId |-> <<7, 56, 98, 191, 199, 150, 71, 0>>,
                                                                                                                    sellDisplayVolume |-> <<0, 0, 0, 0>>,
                                                                                                                    bypass |-> <<78>>,
                                                                                                                    tradeTimeStamp |-> <<72, 107, 1, 0>>,
                                                                                                                    crossType |-> <<32>>,
                                                                                                                    tradingSystemTimeStamp |-> <<150, 119, 97, 6, 146, 21, 5, 0>> ] ] ] >> ] ] ] ] ] >>

(* Every recorded packet holds what the model's parser reads from it, apart from this module *)
CapturesHoldValues ==
    /\ ReadPacketAll(AssignCopOrdersMessageCapture).value = AssignCopOrdersMessageCaptureHolds
    /\ ReadPacketAll(OrderBookedMessageCapture).value = OrderBookedMessageCaptureHolds
    /\ ReadPacketAll(OrderCancelledMessageCapture).value = OrderCancelledMessageCaptureHolds
    /\ ReadPacketAll(TradeReportMessageCapture).value = TradeReportMessageCaptureHolds

=============================================================================

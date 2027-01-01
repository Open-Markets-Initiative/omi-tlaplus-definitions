--------------- MODULE ArcaEquities_ArcaBook_v1_9_a_Captures ---------------
(***************************************************************************)
(* Recorded New York Stock Exchange ArcaBook v1.9.a packets, as the bytes  *)
(* they were captured as. Each one decodes, consumes the whole packet,     *)
(* encodes back to exactly the bytes it was read from, and holds the       *)
(* values another reader of the same model takes from those bytes.         *)
(***************************************************************************)
EXTENDS ArcaEquities_ArcaBook_v1_9_a

AddOrderMessageCapture ==
    << 47, 0, 11, 1, 79, 28, 0, 0, 144, 138, 25, 83, 168, 250, 1, 6,
       31, 0, 100, 0, 192, 14, 254, 5, 84, 31, 0, 0, 14, 0, 0, 0,
       152, 6, 0, 0, 48, 236, 1, 0, 200, 0, 0, 0, 66, 0, 7 >>

DeleteOrderMessageCapture ==
    << 39, 0, 11, 1, 139, 24, 0, 0, 144, 138, 25, 83, 0, 153, 173, 19,
       23, 0, 102, 0, 104, 118, 169, 19, 204, 19, 0, 0, 31, 0, 0, 0,
       30, 7, 0, 0, 66, 0, 0 >>

ExecutionMessageCapture ==
    << 81, 0, 11, 2, 253, 120, 0, 0, 149, 138, 25, 83, 48, 231, 32, 54,
       34, 0, 103, 0, 248, 49, 29, 54, 204, 19, 0, 0, 51, 0, 0, 0,
       43, 7, 0, 0, 196, 99, 10, 0, 200, 0, 0, 0, 0, 0, 2, 0,
       0, 0, 31, 0, 101, 0, 248, 49, 29, 54, 204, 19, 0, 0, 52, 0,
       0, 0, 43, 7, 0, 0, 196, 99, 10, 0, 100, 0, 0, 0, 83, 0,
       0 >>

ImbalanceMessageCapture ==
    << 68, 0, 11, 1, 228, 11, 0, 0, 180, 135, 25, 83, 168, 251, 186, 55,
       52, 0, 105, 0, 180, 135, 25, 83, 160, 193, 182, 55, 140, 157, 0, 0,
       3, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0,
       0, 0, 0, 0, 144, 1, 79, 0, 0, 0, 0, 0, 0, 0, 0, 0,
       0, 0, 0, 0 >>

ModifyOrderMessageCapture ==
    << 47, 0, 11, 1, 143, 60, 0, 0, 144, 138, 25, 83, 24, 4, 39, 28,
       31, 0, 101, 0, 224, 203, 35, 28, 64, 28, 0, 0, 101, 0, 0, 0,
       246, 6, 0, 0, 68, 18, 9, 0, 244, 1, 0, 0, 83, 0, 0 >>

SecurityStatusMessageCapture ==
    << 54, 0, 11, 2, 28, 9, 0, 0, 30, 125, 25, 83, 0, 9, 126, 10,
       16, 0, 2, 0, 114, 96, 0, 0, 1, 0, 0, 0, 30, 125, 25, 83,
       22, 0, 34, 0, 30, 125, 25, 83, 24, 23, 10, 8, 114, 96, 0, 0,
       2, 0, 0, 0, 52, 126 >>

SourceTimeReferenceMessageCapture ==
    << 32, 0, 11, 1, 152, 44, 0, 0, 144, 138, 25, 83, 8, 80, 237, 30,
       16, 0, 2, 0, 106, 122, 0, 0, 21, 0, 0, 0, 144, 138, 25, 83 >>

TradingSessionChangeMessageCapture ==
    << 53, 0, 11, 2, 108, 71, 0, 0, 144, 138, 25, 83, 144, 199, 36, 26,
       21, 0, 33, 0, 144, 138, 25, 83, 48, 147, 107, 23, 64, 159, 0, 0,
       2, 0, 0, 0, 1, 16, 0, 2, 0, 64, 159, 0, 0, 3, 0, 0,
       0, 144, 138, 25, 83 >>

Captures == { AddOrderMessageCapture, DeleteOrderMessageCapture, ExecutionMessageCapture, ImbalanceMessageCapture, ModifyOrderMessageCapture, SecurityStatusMessageCapture, SourceTimeReferenceMessageCapture, TradingSessionChangeMessageCapture }

(* Every recorded packet reads, reads whole, and writes back unchanged *)
CapturesRoundTrip ==
    \A bytes \in Captures :
        LET read == DecodePacket(bytes)
        IN  /\ read.ok
            /\ read.rest = << >>
            /\ EncodePacket(read.value) = bytes

(* Every recorded packet is bytes *)
CapturesAreBytes == \A bytes \in Captures : \A i \in 1 .. Len(bytes) : bytes[i] \in Byte

AddOrderMessageCaptureHolds ==
    [ packetSize |-> <<47, 0>>,
      deliveryFlag |-> <<11>>,
      sequenceNumber |-> <<79, 28, 0, 0>>,
      sendTime |-> [ seconds |-> <<144, 138, 25, 83>>, nanoseconds |-> <<168, 250, 1, 6>> ],
      message |-> << [ payload |-> [ tag |-> 100,
                                     body |-> [ sourceTimeNs |-> <<192, 14, 254, 5>>,
                                                symbolIndex |-> <<84, 31, 0, 0>>,
                                                symbolSeqNum |-> <<14, 0, 0, 0>>,
                                                orderId |-> <<152, 6, 0, 0>>,
                                                price |-> <<48, 236, 1, 0>>,
                                                volume |-> <<200, 0, 0, 0>>,
                                                side |-> <<66>>,
                                                orderIdgtcIndicator |-> <<0>>,
                                                tradeSession |-> <<7>> ] ] ] >> ]

DeleteOrderMessageCaptureHolds ==
    [ packetSize |-> <<39, 0>>,
      deliveryFlag |-> <<11>>,
      sequenceNumber |-> <<139, 24, 0, 0>>,
      sendTime |-> [ seconds |-> <<144, 138, 25, 83>>, nanoseconds |-> <<0, 153, 173, 19>> ],
      message |-> << [ payload |-> [ tag |-> 102,
                                     body |-> [ sourceTimeNs |-> <<104, 118, 169, 19>>,
                                                symbolIndex |-> <<204, 19, 0, 0>>,
                                                symbolSeqNum |-> <<31, 0, 0, 0>>,
                                                orderId |-> <<30, 7, 0, 0>>,
                                                side |-> <<66>>,
                                                orderIdgtcIndicator |-> <<0>>,
                                                reasonCode |-> <<0>> ] ] ] >> ]

ExecutionMessageCaptureHolds ==
    [ packetSize |-> <<81, 0>>,
      deliveryFlag |-> <<11>>,
      sequenceNumber |-> <<253, 120, 0, 0>>,
      sendTime |-> [ seconds |-> <<149, 138, 25, 83>>, nanoseconds |-> <<48, 231, 32, 54>> ],
      message |-> << [ payload |-> [ tag |-> 103,
                                     body |-> [ sourceTimeNs |-> <<248, 49, 29, 54>>,
                                                symbolIndex |-> <<204, 19, 0, 0>>,
                                                symbolSeqNum |-> <<51, 0, 0, 0>>,
                                                orderId |-> <<43, 7, 0, 0>>,
                                                price |-> <<196, 99, 10, 0>>,
                                                volume |-> <<200, 0, 0, 0>>,
                                                orderIdgtcIndicator |-> <<0>>,
                                                reasonCode |-> <<0>>,
                                                tradeId |-> <<2, 0, 0, 0>> ] ] ],
                     [ payload |-> [ tag |-> 101,
                                     body |-> [ sourceTimeNs |-> <<248, 49, 29, 54>>,
                                                symbolIndex |-> <<204, 19, 0, 0>>,
                                                symbolSeqNum |-> <<52, 0, 0, 0>>,
                                                orderId |-> <<43, 7, 0, 0>>,
                                                price |-> <<196, 99, 10, 0>>,
                                                volume |-> <<100, 0, 0, 0>>,
                                                side |-> <<83>>,
                                                orderIdgtcIndicator |-> <<0>>,
                                                reasonCode |-> <<0>> ] ] ] >> ]

ImbalanceMessageCaptureHolds ==
    [ packetSize |-> <<68, 0>>,
      deliveryFlag |-> <<11>>,
      sequenceNumber |-> <<228, 11, 0, 0>>,
      sendTime |-> [ seconds |-> <<180, 135, 25, 83>>, nanoseconds |-> <<168, 251, 186, 55>> ],
      message |-> << [ payload |-> [ tag |-> 105,
                                     body |-> [ sourceTime |-> <<180, 135, 25, 83>>,
                                                sourceTimeNs |-> <<160, 193, 182, 55>>,
                                                symbolIndex |-> <<140, 157, 0, 0>>,
                                                symbolSeqNum |-> <<3, 0, 0, 0>>,
                                                referencePrice |-> <<0, 0, 0, 0>>,
                                                pairedQty |-> <<0, 0, 0, 0>>,
                                                totalImbalanceQty |-> <<0, 0, 0, 0>>,
                                                marketImbalanceQty |-> <<0, 0, 0, 0>>,
                                                auctionTime |-> <<144, 1>>,
                                                auctionType |-> <<79>>,
                                                imbalanceSide |-> <<0>>,
                                                continuousBookClearingPrice |-> <<0, 0, 0, 0>>,
                                                closingOnlyClearingPrice |-> <<0, 0, 0, 0>>,
                                                ssrFilingPrice |-> <<0, 0, 0, 0>> ] ] ] >> ]

ModifyOrderMessageCaptureHolds ==
    [ packetSize |-> <<47, 0>>,
      deliveryFlag |-> <<11>>,
      sequenceNumber |-> <<143, 60, 0, 0>>,
      sendTime |-> [ seconds |-> <<144, 138, 25, 83>>, nanoseconds |-> <<24, 4, 39, 28>> ],
      message |-> << [ payload |-> [ tag |-> 101,
                                     body |-> [ sourceTimeNs |-> <<224, 203, 35, 28>>,
                                                symbolIndex |-> <<64, 28, 0, 0>>,
                                                symbolSeqNum |-> <<101, 0, 0, 0>>,
                                                orderId |-> <<246, 6, 0, 0>>,
                                                price |-> <<68, 18, 9, 0>>,
                                                volume |-> <<244, 1, 0, 0>>,
                                                side |-> <<83>>,
                                                orderIdgtcIndicator |-> <<0>>,
                                                reasonCode |-> <<0>> ] ] ] >> ]

SecurityStatusMessageCaptureHolds ==
    [ packetSize |-> <<54, 0>>,
      deliveryFlag |-> <<11>>,
      sequenceNumber |-> <<28, 9, 0, 0>>,
      sendTime |-> [ seconds |-> <<30, 125, 25, 83>>, nanoseconds |-> <<0, 9, 126, 10>> ],
      message |-> << [ payload |-> [ tag |-> 2,
                                     body |-> [ symbolIndex |-> <<114, 96, 0, 0>>,
                                                symbolSeqNum |-> <<1, 0, 0, 0>>,
                                                sourceTime |-> <<30, 125, 25, 83>> ] ] ],
                     [ payload |-> [ tag |-> 34,
                                     body |-> [ sourceTime |-> <<30, 125, 25, 83>>,
                                                sourceTimeNs |-> <<24, 23, 10, 8>>,
                                                symbolIndex |-> <<114, 96, 0, 0>>,
                                                symbolSeqNum |-> <<2, 0, 0, 0>>,
                                                securityStatus |-> <<52>>,
                                                haltCondition |-> <<126>> ] ] ] >> ]

SourceTimeReferenceMessageCaptureHolds ==
    [ packetSize |-> <<32, 0>>,
      deliveryFlag |-> <<11>>,
      sequenceNumber |-> <<152, 44, 0, 0>>,
      sendTime |-> [ seconds |-> <<144, 138, 25, 83>>, nanoseconds |-> <<8, 80, 237, 30>> ],
      message |-> << [ payload |-> [ tag |-> 2,
                                     body |-> [ symbolIndex |-> <<106, 122, 0, 0>>,
                                                symbolSeqNum |-> <<21, 0, 0, 0>>,
                                                sourceTime |-> <<144, 138, 25, 83>> ] ] ] >> ]

TradingSessionChangeMessageCaptureHolds ==
    [ packetSize |-> <<53, 0>>,
      deliveryFlag |-> <<11>>,
      sequenceNumber |-> <<108, 71, 0, 0>>,
      sendTime |-> [ seconds |-> <<144, 138, 25, 83>>, nanoseconds |-> <<144, 199, 36, 26>> ],
      message |-> << [ payload |-> [ tag |-> 33,
                                     body |-> [ sourceTime |-> <<144, 138, 25, 83>>,
                                                sourceTimeNs |-> <<48, 147, 107, 23>>,
                                                symbolIndex |-> <<64, 159, 0, 0>>,
                                                symbolSeqNum |-> <<2, 0, 0, 0>>,
                                                tradingSession |-> <<1>> ] ] ],
                     [ payload |-> [ tag |-> 2,
                                     body |-> [ symbolIndex |-> <<64, 159, 0, 0>>,
                                                symbolSeqNum |-> <<3, 0, 0, 0>>,
                                                sourceTime |-> <<144, 138, 25, 83>> ] ] ] >> ]

(* Every recorded packet holds what the model's parser reads from it, apart from this module *)
CapturesHoldValues ==
    /\ DecodePacket(AddOrderMessageCapture).value = AddOrderMessageCaptureHolds
    /\ DecodePacket(DeleteOrderMessageCapture).value = DeleteOrderMessageCaptureHolds
    /\ DecodePacket(ExecutionMessageCapture).value = ExecutionMessageCaptureHolds
    /\ DecodePacket(ImbalanceMessageCapture).value = ImbalanceMessageCaptureHolds
    /\ DecodePacket(ModifyOrderMessageCapture).value = ModifyOrderMessageCaptureHolds
    /\ DecodePacket(SecurityStatusMessageCapture).value = SecurityStatusMessageCaptureHolds
    /\ DecodePacket(SourceTimeReferenceMessageCapture).value = SourceTimeReferenceMessageCaptureHolds
    /\ DecodePacket(TradingSessionChangeMessageCapture).value = TradingSessionChangeMessageCaptureHolds

=============================================================================

------------ MODULE ArcaEquities_IntegratedFeed_v2_5_g_Captures ------------
(***************************************************************************)
(* Recorded New York Stock Exchange Integrated Feed v2.5.g packets, as the *)
(* bytes they were captured as. Each one decodes, consumes the whole       *)
(* packet, encodes back to exactly the bytes it was read from, and holds   *)
(* the values another reader of the same model takes from those bytes.     *)
(***************************************************************************)
EXTENDS ArcaEquities_IntegratedFeed_v2_5_g

AddOrderMessageCapture ==
    << 55, 0, 11, 1, 135, 252, 16, 0, 87, 184, 228, 100, 0, 179, 151, 59,
       39, 0, 100, 0, 0, 150, 151, 59, 143, 39, 0, 0, 108, 41, 0, 0,
       159, 226, 29, 0, 0, 3, 53, 0, 96, 126, 6, 2, 32, 3, 0, 0,
       83, 32, 32, 32, 32, 32, 0 >>

CrossTradeMessageCapture ==
    << 78, 0, 11, 2, 216, 94, 12, 0, 88, 184, 228, 100, 0, 123, 103, 1,
       29, 0, 111, 0, 0, 25, 103, 1, 225, 73, 0, 0, 47, 4, 0, 0,
       168, 77, 0, 0, 16, 13, 28, 3, 1, 0, 0, 0, 79, 33, 0, 110,
       0, 0, 25, 103, 1, 225, 73, 0, 0, 48, 4, 0, 0, 243, 227, 0,
       0, 16, 13, 28, 3, 1, 0, 0, 0, 0, 64, 79, 32, 73 >>

DeleteOrderMessageCapture ==
    << 41, 0, 11, 1, 3, 35, 17, 0, 87, 184, 228, 100, 0, 202, 151, 59,
       25, 0, 102, 0, 0, 166, 151, 59, 248, 121, 0, 0, 183, 9, 0, 0,
       73, 186, 28, 0, 0, 3, 52, 0, 0 >>

ImbalanceMessageCapture ==
    << 89, 0, 11, 1, 133, 139, 20, 0, 89, 184, 228, 100, 0, 221, 219, 1,
       73, 0, 105, 0, 89, 184, 228, 100, 0, 163, 219, 1, 160, 41, 1, 0,
       22, 0, 0, 0, 0, 45, 49, 1, 0, 0, 0, 0, 244, 1, 0, 0,
       0, 0, 0, 0, 162, 3, 77, 66, 0, 0, 0, 0, 0, 0, 0, 0,
       0, 0, 0, 0, 128, 244, 47, 1, 0, 0, 0, 0, 0, 0, 0, 0,
       0, 0, 0, 0, 0, 0, 0, 32, 32 >>

ModifyOrderMessageCapture ==
    << 51, 0, 11, 1, 138, 87, 18, 0, 88, 184, 228, 100, 0, 144, 16, 0,
       35, 0, 101, 0, 0, 96, 16, 0, 148, 121, 0, 0, 168, 107, 0, 0,
       60, 83, 21, 0, 0, 3, 51, 0, 208, 255, 167, 0, 240, 35, 0, 0,
       0, 66, 0 >>

NonDisplayedTradeMessageCapture ==
    << 49, 0, 11, 1, 143, 95, 8, 0, 88, 184, 228, 100, 0, 155, 15, 0,
       33, 0, 110, 0, 0, 98, 15, 0, 219, 3, 0, 0, 202, 26, 0, 0,
       89, 105, 4, 0, 192, 142, 78, 3, 27, 0, 0, 0, 1, 64, 32, 84,
       73 >>

OrderExecutionMessageCapture ==
    << 58, 0, 11, 1, 117, 68, 15, 0, 87, 184, 228, 100, 0, 196, 154, 59,
       42, 0, 103, 0, 0, 148, 154, 59, 146, 39, 0, 0, 14, 168, 1, 0,
       62, 40, 21, 0, 0, 3, 57, 0, 68, 25, 2, 0, 0, 85, 30, 10,
       25, 0, 0, 0, 1, 0, 64, 70, 84, 73 >>

ReplaceOrderMessageCapture ==
    << 58, 0, 11, 1, 61, 110, 11, 0, 87, 184, 228, 100, 0, 220, 151, 59,
       42, 0, 104, 0, 0, 186, 151, 59, 86, 231, 0, 0, 82, 0, 0, 0,
       87, 98, 27, 0, 0, 3, 62, 0, 201, 146, 27, 0, 0, 3, 62, 0,
       192, 248, 245, 0, 100, 0, 0, 0, 66, 0 >>

RetailPriceImprovementMessageCapture ==
    << 33, 0, 11, 1, 183, 186, 13, 0, 88, 184, 228, 100, 0, 157, 151, 0,
       17, 0, 114, 0, 0, 190, 150, 0, 27, 110, 0, 0, 168, 0, 0, 0,
       67 >>

SecurityStatusMessageCapture ==
    << 62, 0, 11, 1, 162, 90, 12, 0, 88, 184, 228, 100, 0, 18, 115, 0,
       46, 0, 34, 0, 88, 184, 228, 100, 0, 17, 114, 0, 165, 63, 0, 0,
       113, 0, 0, 0, 79, 126, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0,
       0, 0, 32, 0, 0, 0, 0, 0, 0, 0, 0, 126, 79, 0 >>

SourceTimeReferenceMessageCapture ==
    << 71, 0, 11, 2, 35, 95, 17, 0, 88, 184, 228, 100, 0, 43, 0, 0,
       16, 0, 2, 0, 58, 0, 0, 0, 0, 0, 0, 0, 88, 184, 228, 100,
       39, 0, 100, 0, 0, 4, 0, 0, 32, 152, 0, 0, 135, 19, 0, 0,
       58, 139, 31, 0, 0, 3, 58, 0, 0, 12, 99, 4, 44, 1, 0, 0,
       66, 32, 32, 32, 32, 32, 0 >>

Captures == { AddOrderMessageCapture, CrossTradeMessageCapture, DeleteOrderMessageCapture, ImbalanceMessageCapture, ModifyOrderMessageCapture, NonDisplayedTradeMessageCapture, OrderExecutionMessageCapture, ReplaceOrderMessageCapture, RetailPriceImprovementMessageCapture, SecurityStatusMessageCapture, SourceTimeReferenceMessageCapture }

(* Every recorded packet reads, reads whole, and writes back unchanged *)
CapturesRoundTrip ==
    \A bytes \in Captures :
        LET read == DecodePacket(bytes)
        IN  /\ read.ok
            /\ read.rest = << >>
            /\ EncodePacket(read.value) = bytes

(* Every recorded packet is bytes *)
CapturesAreBytes == \A bytes \in Captures : \A i \in 1 .. Len(bytes) : bytes[i] \in Byte

(* The model's parser reads no value from these, which are held to the bytes that lie there: Reserved 1, Reserved 4 *)

AddOrderMessageCaptureHolds ==
    [ pktSize |-> <<55, 0>>,
      deliveryFlag |-> 11,
      seqNum |-> <<135, 252, 16, 0>>,
      sendTime |-> [ seconds |-> <<87, 184, 228, 100>>, nanoseconds |-> <<0, 179, 151, 59>> ],
      message |-> << [ payload |-> [ tag |-> 100,
                                     body |-> [ sourceTimeNs |-> <<0, 150, 151, 59>>,
                                                symbolIndex |-> <<143, 39, 0, 0>>,
                                                symbolSeqNum |-> <<108, 41, 0, 0>>,
                                                orderId |-> <<159, 226, 29, 0, 0, 3, 53, 0>>,
                                                price |-> <<96, 126, 6, 2>>,
                                                volume |-> <<32, 3, 0, 0>>,
                                                side |-> <<83>>,
                                                firmId |-> <<32, 32, 32, 32, 32>>,
                                                reserved1 |-> <<0>> ] ] ] >> ]

CrossTradeMessageCaptureHolds ==
    [ pktSize |-> <<78, 0>>,
      deliveryFlag |-> 11,
      seqNum |-> <<216, 94, 12, 0>>,
      sendTime |-> [ seconds |-> <<88, 184, 228, 100>>, nanoseconds |-> <<0, 123, 103, 1>> ],
      message |-> << [ payload |-> [ tag |-> 111,
                                     body |-> [ sourceTimeNs |-> <<0, 25, 103, 1>>,
                                                symbolIndex |-> <<225, 73, 0, 0>>,
                                                symbolSeqNum |-> <<47, 4, 0, 0>>,
                                                crossId |-> <<168, 77, 0, 0>>,
                                                price |-> <<16, 13, 28, 3>>,
                                                volume |-> <<1, 0, 0, 0>>,
                                                crossType |-> <<79>> ] ] ],
                     [ payload |-> [ tag |-> 110,
                                     body |-> [ sourceTimeNs |-> <<0, 25, 103, 1>>,
                                                symbolIndex |-> <<225, 73, 0, 0>>,
                                                symbolSeqNum |-> <<48, 4, 0, 0>>,
                                                tradeId |-> <<243, 227, 0, 0>>,
                                                price |-> <<16, 13, 28, 3>>,
                                                volume |-> <<1, 0, 0, 0>>,
                                                printableFlag |-> <<0>>,
                                                tradeCond1 |-> <<64>>,
                                                tradeCond2 |-> <<79>>,
                                                tradeCond3 |-> <<32>>,
                                                tradeCond4 |-> <<73>> ] ] ] >> ]

DeleteOrderMessageCaptureHolds ==
    [ pktSize |-> <<41, 0>>,
      deliveryFlag |-> 11,
      seqNum |-> <<3, 35, 17, 0>>,
      sendTime |-> [ seconds |-> <<87, 184, 228, 100>>, nanoseconds |-> <<0, 202, 151, 59>> ],
      message |-> << [ payload |-> [ tag |-> 102,
                                     body |-> [ sourceTimeNs |-> <<0, 166, 151, 59>>,
                                                symbolIndex |-> <<248, 121, 0, 0>>,
                                                symbolSeqNum |-> <<183, 9, 0, 0>>,
                                                orderId |-> <<73, 186, 28, 0, 0, 3, 52, 0>>,
                                                reserved1 |-> <<0>> ] ] ] >> ]

ImbalanceMessageCaptureHolds ==
    [ pktSize |-> <<89, 0>>,
      deliveryFlag |-> 11,
      seqNum |-> <<133, 139, 20, 0>>,
      sendTime |-> [ seconds |-> <<89, 184, 228, 100>>, nanoseconds |-> <<0, 221, 219, 1>> ],
      message |-> << [ payload |-> [ tag |-> 105,
                                     body |-> [ sourceTime |-> <<89, 184, 228, 100>>,
                                                sourceTimeNs |-> <<0, 163, 219, 1>>,
                                                symbolIndex |-> <<160, 41, 1, 0>>,
                                                symbolSeqNum |-> <<22, 0, 0, 0>>,
                                                referencePrice |-> <<0, 45, 49, 1>>,
                                                pairedQty |-> <<0, 0, 0, 0>>,
                                                totalImbalanceQty |-> <<244, 1, 0, 0>>,
                                                marketImbalanceQty |-> <<0, 0, 0, 0>>,
                                                auctionTime |-> <<162, 3>>,
                                                auctionType |-> <<77>>,
                                                imbalanceSide |-> <<66>>,
                                                continuousBookClearingPrice |-> <<0, 0, 0, 0>>,
                                                auctionInterestClearingPrice |-> <<0, 0, 0, 0>>,
                                                ssrFilingPrice |-> <<0, 0, 0, 0>>,
                                                indicativeMatchPrice |-> <<128, 244, 47, 1>>,
                                                upperCollar |-> <<0, 0, 0, 0>>,
                                                lowerCollar |-> <<0, 0, 0, 0>>,
                                                auctionStatus |-> <<0>>,
                                                freezeStatus |-> <<0>>,
                                                numExtensions |-> <<0>>,
                                                unpairedQty |-> <<0, 0, 0, 0>>,
                                                unpairedSide |-> <<32>>,
                                                reserved1 |-> <<32>> ] ] ] >> ]

ModifyOrderMessageCaptureHolds ==
    [ pktSize |-> <<51, 0>>,
      deliveryFlag |-> 11,
      seqNum |-> <<138, 87, 18, 0>>,
      sendTime |-> [ seconds |-> <<88, 184, 228, 100>>, nanoseconds |-> <<0, 144, 16, 0>> ],
      message |-> << [ payload |-> [ tag |-> 101,
                                     body |-> [ sourceTimeNs |-> <<0, 96, 16, 0>>,
                                                symbolIndex |-> <<148, 121, 0, 0>>,
                                                symbolSeqNum |-> <<168, 107, 0, 0>>,
                                                orderId |-> <<60, 83, 21, 0, 0, 3, 51, 0>>,
                                                price |-> <<208, 255, 167, 0>>,
                                                volume |-> <<240, 35, 0, 0>>,
                                                positionChange |-> <<0>>,
                                                side |-> <<66>>,
                                                reserved1 |-> <<0>> ] ] ] >> ]

NonDisplayedTradeMessageCaptureHolds ==
    [ pktSize |-> <<49, 0>>,
      deliveryFlag |-> 11,
      seqNum |-> <<143, 95, 8, 0>>,
      sendTime |-> [ seconds |-> <<88, 184, 228, 100>>, nanoseconds |-> <<0, 155, 15, 0>> ],
      message |-> << [ payload |-> [ tag |-> 110,
                                     body |-> [ sourceTimeNs |-> <<0, 98, 15, 0>>,
                                                symbolIndex |-> <<219, 3, 0, 0>>,
                                                symbolSeqNum |-> <<202, 26, 0, 0>>,
                                                tradeId |-> <<89, 105, 4, 0>>,
                                                price |-> <<192, 142, 78, 3>>,
                                                volume |-> <<27, 0, 0, 0>>,
                                                printableFlag |-> <<1>>,
                                                tradeCond1 |-> <<64>>,
                                                tradeCond2 |-> <<32>>,
                                                tradeCond3 |-> <<84>>,
                                                tradeCond4 |-> <<73>> ] ] ] >> ]

OrderExecutionMessageCaptureHolds ==
    [ pktSize |-> <<58, 0>>,
      deliveryFlag |-> 11,
      seqNum |-> <<117, 68, 15, 0>>,
      sendTime |-> [ seconds |-> <<87, 184, 228, 100>>, nanoseconds |-> <<0, 196, 154, 59>> ],
      message |-> << [ payload |-> [ tag |-> 103,
                                     body |-> [ sourceTimeNs |-> <<0, 148, 154, 59>>,
                                                symbolIndex |-> <<146, 39, 0, 0>>,
                                                symbolSeqNum |-> <<14, 168, 1, 0>>,
                                                orderId |-> <<62, 40, 21, 0, 0, 3, 57, 0>>,
                                                tradeId |-> <<68, 25, 2, 0>>,
                                                price |-> <<0, 85, 30, 10>>,
                                                volume |-> <<25, 0, 0, 0>>,
                                                printableFlag |-> <<1>>,
                                                reserved1 |-> <<0>>,
                                                tradeCond1 |-> <<64>>,
                                                tradeCond2 |-> <<70>>,
                                                tradeCond3 |-> <<84>>,
                                                tradeCond4 |-> <<73>> ] ] ] >> ]

ReplaceOrderMessageCaptureHolds ==
    [ pktSize |-> <<58, 0>>,
      deliveryFlag |-> 11,
      seqNum |-> <<61, 110, 11, 0>>,
      sendTime |-> [ seconds |-> <<87, 184, 228, 100>>, nanoseconds |-> <<0, 220, 151, 59>> ],
      message |-> << [ payload |-> [ tag |-> 104,
                                     body |-> [ sourceTimeNs |-> <<0, 186, 151, 59>>,
                                                symbolIndex |-> <<86, 231, 0, 0>>,
                                                symbolSeqNum |-> <<82, 0, 0, 0>>,
                                                orderId |-> <<87, 98, 27, 0, 0, 3, 62, 0>>,
                                                newOrderId |-> <<201, 146, 27, 0, 0, 3, 62, 0>>,
                                                price |-> <<192, 248, 245, 0>>,
                                                volume |-> <<100, 0, 0, 0>>,
                                                side |-> <<66>>,
                                                reserved1 |-> <<0>> ] ] ] >> ]

RetailPriceImprovementMessageCaptureHolds ==
    [ pktSize |-> <<33, 0>>,
      deliveryFlag |-> 11,
      seqNum |-> <<183, 186, 13, 0>>,
      sendTime |-> [ seconds |-> <<88, 184, 228, 100>>, nanoseconds |-> <<0, 157, 151, 0>> ],
      message |-> << [ payload |-> [ tag |-> 114,
                                     body |-> [ sourceTimeNs |-> <<0, 190, 150, 0>>,
                                                symbolIndex |-> <<27, 110, 0, 0>>,
                                                symbolSeqNum |-> <<168, 0, 0, 0>>,
                                                rpiIndicator |-> <<67>> ] ] ] >> ]

SecurityStatusMessageCaptureHolds ==
    [ pktSize |-> <<62, 0>>,
      deliveryFlag |-> 11,
      seqNum |-> <<162, 90, 12, 0>>,
      sendTime |-> [ seconds |-> <<88, 184, 228, 100>>, nanoseconds |-> <<0, 18, 115, 0>> ],
      message |-> << [ payload |-> [ tag |-> 34,
                                     body |-> [ sourceTime |-> <<88, 184, 228, 100>>,
                                                sourceTimeNs |-> <<0, 17, 114, 0>>,
                                                symbolIndex |-> <<165, 63, 0, 0>>,
                                                symbolSeqNum |-> <<113, 0, 0, 0>>,
                                                securityStatus |-> <<79>>,
                                                haltCondition |-> <<126>>,
                                                reserved4 |-> <<0, 0, 0, 0>>,
                                                price1 |-> <<0, 0, 0, 0>>,
                                                price2 |-> <<0, 0, 0, 0>>,
                                                ssrTriggeringExchangeId |-> <<32>>,
                                                ssrTriggeringVolume |-> <<0, 0, 0, 0>>,
                                                time |-> <<0, 0, 0, 0>>,
                                                ssrState |-> <<126>>,
                                                marketState |-> <<79>>,
                                                sessionState |-> <<0>> ] ] ] >> ]

SourceTimeReferenceMessageCaptureHolds ==
    [ pktSize |-> <<71, 0>>,
      deliveryFlag |-> 11,
      seqNum |-> <<35, 95, 17, 0>>,
      sendTime |-> [ seconds |-> <<88, 184, 228, 100>>, nanoseconds |-> <<0, 43, 0, 0>> ],
      message |-> << [ payload |-> [ tag |-> 2,
                                     body |-> [ id |-> <<58, 0, 0, 0>>,
                                                symbolSeqNum |-> <<0, 0, 0, 0>>,
                                                sourceTime |-> <<88, 184, 228, 100>> ] ] ],
                     [ payload |-> [ tag |-> 100,
                                     body |-> [ sourceTimeNs |-> <<0, 4, 0, 0>>,
                                                symbolIndex |-> <<32, 152, 0, 0>>,
                                                symbolSeqNum |-> <<135, 19, 0, 0>>,
                                                orderId |-> <<58, 139, 31, 0, 0, 3, 58, 0>>,
                                                price |-> <<0, 12, 99, 4>>,
                                                volume |-> <<44, 1, 0, 0>>,
                                                side |-> <<66>>,
                                                firmId |-> <<32, 32, 32, 32, 32>>,
                                                reserved1 |-> <<0>> ] ] ] >> ]

(* Every recorded packet holds what the model's parser reads from it, apart from this module *)
CapturesHoldValues ==
    /\ DecodePacket(AddOrderMessageCapture).value = AddOrderMessageCaptureHolds
    /\ DecodePacket(CrossTradeMessageCapture).value = CrossTradeMessageCaptureHolds
    /\ DecodePacket(DeleteOrderMessageCapture).value = DeleteOrderMessageCaptureHolds
    /\ DecodePacket(ImbalanceMessageCapture).value = ImbalanceMessageCaptureHolds
    /\ DecodePacket(ModifyOrderMessageCapture).value = ModifyOrderMessageCaptureHolds
    /\ DecodePacket(NonDisplayedTradeMessageCapture).value = NonDisplayedTradeMessageCaptureHolds
    /\ DecodePacket(OrderExecutionMessageCapture).value = OrderExecutionMessageCaptureHolds
    /\ DecodePacket(ReplaceOrderMessageCapture).value = ReplaceOrderMessageCaptureHolds
    /\ DecodePacket(RetailPriceImprovementMessageCapture).value = RetailPriceImprovementMessageCaptureHolds
    /\ DecodePacket(SecurityStatusMessageCapture).value = SecurityStatusMessageCaptureHolds
    /\ DecodePacket(SourceTimeReferenceMessageCapture).value = SourceTimeReferenceMessageCaptureHolds

=============================================================================

---------- MODULE NationalEquities_IntegratedFeed_v2_5_g_Captures ----------
(***************************************************************************)
(* Recorded New York Stock Exchange Integrated Feed v2.5.g packets, as the *)
(* bytes they were captured as. Each one decodes, consumes the whole       *)
(* packet, encodes back to exactly the bytes it was read from, and holds   *)
(* the values another reader of the same model takes from those bytes.     *)
(***************************************************************************)
EXTENDS NationalEquities_IntegratedFeed_v2_5_g

AddOrderMessageCapture ==
    << 55, 0, 11, 1, 136, 207, 0, 0, 148, 132, 22, 98, 0, 8, 120, 35,
       39, 0, 100, 0, 0, 195, 119, 35, 124, 23, 1, 0, 12, 0, 0, 0,
       194, 229, 0, 0, 0, 1, 1, 0, 96, 72, 152, 0, 144, 1, 0, 0,
       83, 32, 32, 32, 32, 32, 0 >>

CrossTradeMessageCapture ==
    << 78, 0, 11, 2, 47, 209, 0, 0, 74, 133, 22, 98, 0, 62, 101, 56,
       29, 0, 111, 0, 0, 115, 100, 56, 125, 31, 0, 0, 11, 0, 0, 0,
       206, 184, 1, 0, 112, 111, 152, 0, 100, 0, 0, 0, 54, 33, 0, 110,
       0, 0, 115, 100, 56, 125, 31, 0, 0, 12, 0, 0, 0, 60, 6, 1,
       0, 112, 111, 152, 0, 100, 0, 0, 0, 0, 64, 54, 32, 32 >>

DeleteOrderMessageCapture ==
    << 41, 0, 11, 1, 158, 207, 0, 0, 154, 132, 22, 98, 0, 65, 246, 58,
       25, 0, 102, 0, 0, 236, 245, 58, 229, 190, 0, 0, 17, 0, 0, 0,
       170, 166, 0, 0, 0, 1, 1, 0, 0 >>

ImbalanceMessageCapture ==
    << 89, 0, 11, 1, 123, 207, 0, 0, 137, 132, 22, 98, 0, 104, 59, 12,
       73, 0, 105, 0, 137, 132, 22, 98, 0, 2, 59, 12, 203, 230, 0, 0,
       11, 0, 0, 0, 128, 150, 152, 0, 244, 1, 0, 0, 244, 1, 0, 0,
       0, 0, 0, 0, 131, 5, 67, 66, 0, 0, 0, 0, 0, 0, 0, 0,
       0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0,
       0, 1, 0, 244, 1, 0, 0, 66, 32 >>

ModifyOrderMessageCapture ==
    << 51, 0, 11, 1, 178, 209, 0, 0, 138, 133, 22, 98, 0, 112, 206, 41,
       35, 0, 101, 0, 0, 217, 205, 41, 164, 67, 0, 0, 7, 0, 0, 0,
       65, 172, 0, 0, 0, 1, 1, 0, 112, 28, 145, 0, 176, 4, 0, 0,
       0, 0, 0 >>

NonDisplayedTradeMessageCapture ==
    << 78, 0, 11, 2, 47, 209, 0, 0, 74, 133, 22, 98, 0, 62, 101, 56,
       29, 0, 111, 0, 0, 115, 100, 56, 125, 31, 0, 0, 11, 0, 0, 0,
       206, 184, 1, 0, 112, 111, 152, 0, 100, 0, 0, 0, 54, 33, 0, 110,
       0, 0, 115, 100, 56, 125, 31, 0, 0, 12, 0, 0, 0, 60, 6, 1,
       0, 112, 111, 152, 0, 100, 0, 0, 0, 0, 64, 54, 32, 32 >>

OrderExecutionMessageCapture ==
    << 58, 0, 11, 1, 253, 209, 0, 0, 182, 133, 22, 98, 0, 101, 95, 11,
       42, 0, 103, 0, 0, 160, 94, 11, 186, 160, 0, 0, 10, 0, 0, 0,
       93, 174, 0, 0, 0, 1, 1, 0, 109, 9, 1, 0, 144, 189, 152, 0,
       100, 0, 0, 0, 1, 0, 64, 32, 32, 32 >>

ReplaceOrderMessageCapture ==
    << 58, 0, 11, 1, 101, 208, 0, 0, 0, 133, 22, 98, 0, 187, 204, 20,
       42, 0, 104, 0, 0, 112, 204, 20, 175, 233, 0, 0, 50, 0, 0, 0,
       136, 230, 0, 0, 0, 1, 1, 0, 226, 230, 0, 0, 0, 1, 1, 0,
       192, 241, 255, 127, 200, 0, 0, 0, 0, 0 >>

SecurityStatusMessageCapture ==
    << 62, 0, 11, 1, 130, 207, 0, 0, 145, 132, 22, 98, 0, 225, 245, 8,
       46, 0, 34, 0, 145, 132, 22, 98, 0, 229, 244, 8, 164, 36, 0, 0,
       8, 0, 0, 0, 53, 126, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0,
       0, 0, 32, 0, 0, 0, 0, 0, 0, 0, 0, 126, 80, 0 >>

SourceTimeReferenceMessageCapture ==
    << 71, 0, 11, 2, 121, 207, 0, 0, 136, 132, 22, 98, 0, 123, 133, 59,
       16, 0, 2, 0, 1, 0, 0, 0, 0, 0, 0, 0, 136, 132, 22, 98,
       39, 0, 100, 0, 0, 176, 132, 59, 203, 230, 0, 0, 10, 0, 0, 0,
       140, 229, 0, 0, 0, 1, 1, 0, 160, 228, 152, 0, 144, 1, 0, 0,
       83, 32, 32, 32, 32, 32, 0 >>

Captures == { AddOrderMessageCapture, CrossTradeMessageCapture, DeleteOrderMessageCapture, ImbalanceMessageCapture, ModifyOrderMessageCapture, NonDisplayedTradeMessageCapture, OrderExecutionMessageCapture, ReplaceOrderMessageCapture, SecurityStatusMessageCapture, SourceTimeReferenceMessageCapture }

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
      seqNum |-> <<136, 207, 0, 0>>,
      sendTime |-> [ seconds |-> <<148, 132, 22, 98>>, nanoseconds |-> <<0, 8, 120, 35>> ],
      message |-> << [ payload |-> [ tag |-> 100,
                                     body |-> [ sourceTimeNs |-> <<0, 195, 119, 35>>,
                                                symbolIndex |-> <<124, 23, 1, 0>>,
                                                symbolSeqNum |-> <<12, 0, 0, 0>>,
                                                orderId |-> <<194, 229, 0, 0, 0, 1, 1, 0>>,
                                                price |-> <<96, 72, 152, 0>>,
                                                volume |-> <<144, 1, 0, 0>>,
                                                side |-> <<83>>,
                                                firmId |-> <<32, 32, 32, 32, 32>>,
                                                reserved1 |-> <<0>> ] ] ] >> ]

CrossTradeMessageCaptureHolds ==
    [ pktSize |-> <<78, 0>>,
      deliveryFlag |-> 11,
      seqNum |-> <<47, 209, 0, 0>>,
      sendTime |-> [ seconds |-> <<74, 133, 22, 98>>, nanoseconds |-> <<0, 62, 101, 56>> ],
      message |-> << [ payload |-> [ tag |-> 111,
                                     body |-> [ sourceTimeNs |-> <<0, 115, 100, 56>>,
                                                symbolIndex |-> <<125, 31, 0, 0>>,
                                                symbolSeqNum |-> <<11, 0, 0, 0>>,
                                                crossId |-> <<206, 184, 1, 0>>,
                                                price |-> <<112, 111, 152, 0>>,
                                                volume |-> <<100, 0, 0, 0>>,
                                                crossType |-> <<54>> ] ] ],
                     [ payload |-> [ tag |-> 110,
                                     body |-> [ sourceTimeNs |-> <<0, 115, 100, 56>>,
                                                symbolIndex |-> <<125, 31, 0, 0>>,
                                                symbolSeqNum |-> <<12, 0, 0, 0>>,
                                                tradeId |-> <<60, 6, 1, 0>>,
                                                price |-> <<112, 111, 152, 0>>,
                                                volume |-> <<100, 0, 0, 0>>,
                                                printableFlag |-> <<0>>,
                                                tradeCond1 |-> <<64>>,
                                                tradeCond2 |-> <<54>>,
                                                tradeCond3 |-> <<32>>,
                                                tradeCond4 |-> <<32>> ] ] ] >> ]

DeleteOrderMessageCaptureHolds ==
    [ pktSize |-> <<41, 0>>,
      deliveryFlag |-> 11,
      seqNum |-> <<158, 207, 0, 0>>,
      sendTime |-> [ seconds |-> <<154, 132, 22, 98>>, nanoseconds |-> <<0, 65, 246, 58>> ],
      message |-> << [ payload |-> [ tag |-> 102,
                                     body |-> [ sourceTimeNs |-> <<0, 236, 245, 58>>,
                                                symbolIndex |-> <<229, 190, 0, 0>>,
                                                symbolSeqNum |-> <<17, 0, 0, 0>>,
                                                orderId |-> <<170, 166, 0, 0, 0, 1, 1, 0>>,
                                                reserved1 |-> <<0>> ] ] ] >> ]

ImbalanceMessageCaptureHolds ==
    [ pktSize |-> <<89, 0>>,
      deliveryFlag |-> 11,
      seqNum |-> <<123, 207, 0, 0>>,
      sendTime |-> [ seconds |-> <<137, 132, 22, 98>>, nanoseconds |-> <<0, 104, 59, 12>> ],
      message |-> << [ payload |-> [ tag |-> 105,
                                     body |-> [ sourceTime |-> <<137, 132, 22, 98>>,
                                                sourceTimeNs |-> <<0, 2, 59, 12>>,
                                                symbolIndex |-> <<203, 230, 0, 0>>,
                                                symbolSeqNum |-> <<11, 0, 0, 0>>,
                                                referencePrice |-> <<128, 150, 152, 0>>,
                                                pairedQty |-> <<244, 1, 0, 0>>,
                                                totalImbalanceQty |-> <<244, 1, 0, 0>>,
                                                marketImbalanceQty |-> <<0, 0, 0, 0>>,
                                                auctionTime |-> <<131, 5>>,
                                                auctionType |-> <<67>>,
                                                imbalanceSide |-> <<66>>,
                                                continuousBookClearingPrice |-> <<0, 0, 0, 0>>,
                                                auctionInterestClearingPrice |-> <<0, 0, 0, 0>>,
                                                ssrFilingPrice |-> <<0, 0, 0, 0>>,
                                                indicativeMatchPrice |-> <<0, 0, 0, 0>>,
                                                upperCollar |-> <<0, 0, 0, 0>>,
                                                lowerCollar |-> <<0, 0, 0, 0>>,
                                                auctionStatus |-> <<0>>,
                                                freezeStatus |-> <<1>>,
                                                numExtensions |-> <<0>>,
                                                unpairedQty |-> <<244, 1, 0, 0>>,
                                                unpairedSide |-> <<66>>,
                                                reserved1 |-> <<32>> ] ] ] >> ]

ModifyOrderMessageCaptureHolds ==
    [ pktSize |-> <<51, 0>>,
      deliveryFlag |-> 11,
      seqNum |-> <<178, 209, 0, 0>>,
      sendTime |-> [ seconds |-> <<138, 133, 22, 98>>, nanoseconds |-> <<0, 112, 206, 41>> ],
      message |-> << [ payload |-> [ tag |-> 101,
                                     body |-> [ sourceTimeNs |-> <<0, 217, 205, 41>>,
                                                symbolIndex |-> <<164, 67, 0, 0>>,
                                                symbolSeqNum |-> <<7, 0, 0, 0>>,
                                                orderId |-> <<65, 172, 0, 0, 0, 1, 1, 0>>,
                                                price |-> <<112, 28, 145, 0>>,
                                                volume |-> <<176, 4, 0, 0>>,
                                                positionChange |-> <<0>>,
                                                side |-> <<0>>,
                                                reserved1 |-> <<0>> ] ] ] >> ]

NonDisplayedTradeMessageCaptureHolds ==
    [ pktSize |-> <<78, 0>>,
      deliveryFlag |-> 11,
      seqNum |-> <<47, 209, 0, 0>>,
      sendTime |-> [ seconds |-> <<74, 133, 22, 98>>, nanoseconds |-> <<0, 62, 101, 56>> ],
      message |-> << [ payload |-> [ tag |-> 111,
                                     body |-> [ sourceTimeNs |-> <<0, 115, 100, 56>>,
                                                symbolIndex |-> <<125, 31, 0, 0>>,
                                                symbolSeqNum |-> <<11, 0, 0, 0>>,
                                                crossId |-> <<206, 184, 1, 0>>,
                                                price |-> <<112, 111, 152, 0>>,
                                                volume |-> <<100, 0, 0, 0>>,
                                                crossType |-> <<54>> ] ] ],
                     [ payload |-> [ tag |-> 110,
                                     body |-> [ sourceTimeNs |-> <<0, 115, 100, 56>>,
                                                symbolIndex |-> <<125, 31, 0, 0>>,
                                                symbolSeqNum |-> <<12, 0, 0, 0>>,
                                                tradeId |-> <<60, 6, 1, 0>>,
                                                price |-> <<112, 111, 152, 0>>,
                                                volume |-> <<100, 0, 0, 0>>,
                                                printableFlag |-> <<0>>,
                                                tradeCond1 |-> <<64>>,
                                                tradeCond2 |-> <<54>>,
                                                tradeCond3 |-> <<32>>,
                                                tradeCond4 |-> <<32>> ] ] ] >> ]

OrderExecutionMessageCaptureHolds ==
    [ pktSize |-> <<58, 0>>,
      deliveryFlag |-> 11,
      seqNum |-> <<253, 209, 0, 0>>,
      sendTime |-> [ seconds |-> <<182, 133, 22, 98>>, nanoseconds |-> <<0, 101, 95, 11>> ],
      message |-> << [ payload |-> [ tag |-> 103,
                                     body |-> [ sourceTimeNs |-> <<0, 160, 94, 11>>,
                                                symbolIndex |-> <<186, 160, 0, 0>>,
                                                symbolSeqNum |-> <<10, 0, 0, 0>>,
                                                orderId |-> <<93, 174, 0, 0, 0, 1, 1, 0>>,
                                                tradeId |-> <<109, 9, 1, 0>>,
                                                price |-> <<144, 189, 152, 0>>,
                                                volume |-> <<100, 0, 0, 0>>,
                                                printableFlag |-> <<1>>,
                                                reserved1 |-> <<0>>,
                                                tradeCond1 |-> <<64>>,
                                                tradeCond2 |-> <<32>>,
                                                tradeCond3 |-> <<32>>,
                                                tradeCond4 |-> <<32>> ] ] ] >> ]

ReplaceOrderMessageCaptureHolds ==
    [ pktSize |-> <<58, 0>>,
      deliveryFlag |-> 11,
      seqNum |-> <<101, 208, 0, 0>>,
      sendTime |-> [ seconds |-> <<0, 133, 22, 98>>, nanoseconds |-> <<0, 187, 204, 20>> ],
      message |-> << [ payload |-> [ tag |-> 104,
                                     body |-> [ sourceTimeNs |-> <<0, 112, 204, 20>>,
                                                symbolIndex |-> <<175, 233, 0, 0>>,
                                                symbolSeqNum |-> <<50, 0, 0, 0>>,
                                                orderId |-> <<136, 230, 0, 0, 0, 1, 1, 0>>,
                                                newOrderId |-> <<226, 230, 0, 0, 0, 1, 1, 0>>,
                                                price |-> <<192, 241, 255, 127>>,
                                                volume |-> <<200, 0, 0, 0>>,
                                                side |-> <<0>>,
                                                reserved1 |-> <<0>> ] ] ] >> ]

SecurityStatusMessageCaptureHolds ==
    [ pktSize |-> <<62, 0>>,
      deliveryFlag |-> 11,
      seqNum |-> <<130, 207, 0, 0>>,
      sendTime |-> [ seconds |-> <<145, 132, 22, 98>>, nanoseconds |-> <<0, 225, 245, 8>> ],
      message |-> << [ payload |-> [ tag |-> 34,
                                     body |-> [ sourceTime |-> <<145, 132, 22, 98>>,
                                                sourceTimeNs |-> <<0, 229, 244, 8>>,
                                                symbolIndex |-> <<164, 36, 0, 0>>,
                                                symbolSeqNum |-> <<8, 0, 0, 0>>,
                                                securityStatus |-> <<53>>,
                                                haltCondition |-> <<126>>,
                                                reserved4 |-> <<0, 0, 0, 0>>,
                                                price1 |-> <<0, 0, 0, 0>>,
                                                price2 |-> <<0, 0, 0, 0>>,
                                                ssrTriggeringExchangeId |-> <<32>>,
                                                ssrTriggeringVolume |-> <<0, 0, 0, 0>>,
                                                time |-> <<0, 0, 0, 0>>,
                                                ssrState |-> <<126>>,
                                                marketState |-> <<80>>,
                                                sessionState |-> <<0>> ] ] ] >> ]

SourceTimeReferenceMessageCaptureHolds ==
    [ pktSize |-> <<71, 0>>,
      deliveryFlag |-> 11,
      seqNum |-> <<121, 207, 0, 0>>,
      sendTime |-> [ seconds |-> <<136, 132, 22, 98>>, nanoseconds |-> <<0, 123, 133, 59>> ],
      message |-> << [ payload |-> [ tag |-> 2,
                                     body |-> [ id |-> <<1, 0, 0, 0>>, symbolSeqNum |-> <<0, 0, 0, 0>>, sourceTime |-> <<136, 132, 22, 98>> ] ] ],
                     [ payload |-> [ tag |-> 100,
                                     body |-> [ sourceTimeNs |-> <<0, 176, 132, 59>>,
                                                symbolIndex |-> <<203, 230, 0, 0>>,
                                                symbolSeqNum |-> <<10, 0, 0, 0>>,
                                                orderId |-> <<140, 229, 0, 0, 0, 1, 1, 0>>,
                                                price |-> <<160, 228, 152, 0>>,
                                                volume |-> <<144, 1, 0, 0>>,
                                                side |-> <<83>>,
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
    /\ DecodePacket(SecurityStatusMessageCapture).value = SecurityStatusMessageCaptureHolds
    /\ DecodePacket(SourceTimeReferenceMessageCapture).value = SourceTimeReferenceMessageCaptureHolds

=============================================================================

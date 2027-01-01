-------- MODULE BzxEquities_MulticastDepthOfBook_v2_41_29_Captures ---------
(***************************************************************************)
(* Recorded Chicago Board Options Exchange Multicast Depth Of Book         *)
(* v2.41.29 packets, as the bytes they were captured as. Each one decodes, *)
(* consumes the whole packet, encodes back to exactly the bytes it was     *)
(* read from, and holds the values another reader of the same model takes  *)
(* from those bytes.                                                       *)
(***************************************************************************)
EXTENDS BzxEquities_MulticastDepthOfBook_v2_41_29

AddOrderExpandedMessageCapture ==
    << 49, 0, 1, 6, 174, 111, 0, 0, 41, 47, 56, 246, 126, 2, 242, 125,
       195, 51, 184, 225, 19, 12, 66, 100, 0, 0, 0, 67, 79, 68, 73, 32,
       32, 32, 32, 220, 243, 2, 0, 0, 0, 0, 0, 1, 88, 71, 87, 68,
       32 >>

AddOrderLongMessageCapture ==
    << 42, 0, 1, 11, 113, 183, 1, 0, 34, 33, 0, 45, 55, 0, 119, 14,
       9, 76, 236, 243, 53, 21, 83, 248, 36, 1, 0, 71, 66, 73, 76, 32,
       32, 176, 64, 15, 0, 0, 0, 0, 0, 1 >>

AddOrderShortMessageCapture ==
    << 34, 0, 1, 27, 5, 185, 3, 0, 26, 34, 80, 52, 3, 0, 144, 219,
       200, 49, 205, 199, 111, 50, 66, 100, 0, 85, 66, 82, 32, 32, 32, 106,
       9, 1 >>

AuctionSummaryMessageCapture ==
    << 82, 0, 2, 33, 87, 97, 4, 0, 27, 150, 232, 247, 1, 0, 70, 80,
       65, 71, 32, 32, 32, 32, 79, 80, 177, 3, 0, 0, 0, 0, 0, 100,
       0, 0, 0, 47, 149, 232, 247, 1, 0, 85, 74, 85, 76, 32, 32, 32,
       32, 79, 124, 97, 4, 0, 0, 0, 0, 0, 10, 0, 0, 0, 94, 0,
       0, 0, 236, 95, 4, 0, 0, 0, 0, 0, 36, 95, 4, 0, 0, 0,
       0, 0 >>

AuctionUpdateMessageCapture ==
    << 82, 0, 2, 33, 87, 97, 4, 0, 27, 150, 232, 247, 1, 0, 70, 80,
       65, 71, 32, 32, 32, 32, 79, 80, 177, 3, 0, 0, 0, 0, 0, 100,
       0, 0, 0, 47, 149, 232, 247, 1, 0, 85, 74, 85, 76, 32, 32, 32,
       32, 79, 124, 97, 4, 0, 0, 0, 0, 0, 10, 0, 0, 0, 94, 0,
       0, 0, 236, 95, 4, 0, 0, 0, 0, 0, 36, 95, 4, 0, 0, 0,
       0, 0 >>

DeleteOrderMessageCapture ==
    << 22, 0, 1, 6, 42, 110, 0, 0, 14, 41, 16, 134, 5, 0, 247, 123,
       195, 51, 184, 225, 19, 12 >>

ModifyOrderLongMessageCapture ==
    << 35, 0, 1, 12, 186, 188, 0, 0, 27, 39, 168, 161, 132, 4, 34, 12,
       7, 212, 42, 145, 9, 23, 244, 1, 0, 0, 98, 17, 0, 0, 0, 0,
       0, 0, 1 >>

ModifyOrderShortMessageCapture ==
    << 27, 0, 1, 28, 37, 174, 1, 0, 19, 40, 104, 149, 7, 0, 205, 93,
       198, 185, 11, 101, 67, 52, 100, 0, 236, 166, 1 >>

OrderExecutedAtPriceSizeMessageCapture ==
    << 46, 0, 1, 24, 122, 33, 6, 0, 38, 36, 48, 157, 142, 3, 40, 71,
       20, 24, 17, 240, 244, 44, 100, 0, 0, 0, 44, 1, 0, 0, 3, 5,
       22, 214, 184, 1, 0, 0, 102, 81, 67, 0, 0, 0, 0, 0 >>

OrderExecutedMessageCapture ==
    << 34, 0, 1, 7, 44, 12, 3, 0, 26, 35, 72, 178, 10, 0, 1, 8,
       70, 184, 245, 126, 231, 13, 1, 0, 0, 0, 5, 169, 83, 169, 130, 0,
       0, 0 >>

ReduceSizeLongMessageCapture ==
    << 26, 0, 1, 23, 74, 219, 4, 0, 18, 37, 136, 252, 184, 8, 87, 220,
       204, 17, 211, 82, 33, 43, 96, 3, 1, 0 >>

ReduceSizeShortMessageCapture ==
    << 24, 0, 1, 24, 152, 24, 6, 0, 16, 38, 152, 140, 28, 0, 139, 43,
       20, 24, 17, 240, 244, 44, 100, 0 >>

TimeMessageCapture ==
    << 28, 0, 2, 7, 42, 12, 3, 0, 6, 32, 152, 133, 0, 0, 14, 41,
       184, 130, 1, 0, 167, 8, 70, 184, 245, 126, 231, 13 >>

TradeLongMessageCapture ==
    << 49, 0, 1, 34, 54, 10, 4, 0, 41, 42, 240, 49, 6, 0, 248, 23,
       199, 219, 126, 20, 57, 63, 66, 18, 0, 0, 0, 72, 83, 85, 78, 32,
       32, 194, 252, 4, 0, 0, 0, 0, 0, 86, 100, 208, 97, 57, 33, 0,
       0 >>

TradeShortMessageCapture ==
    << 41, 0, 1, 33, 91, 97, 4, 0, 33, 43, 232, 247, 1, 0, 189, 64,
       134, 213, 64, 119, 101, 61, 66, 84, 0, 85, 74, 85, 76, 32, 32, 51,
       11, 94, 36, 242, 34, 39, 33, 0, 0 >>

TradingStatusMessageCapture ==
    << 26, 0, 1, 24, 77, 39, 6, 0, 18, 49, 0, 165, 249, 6, 83, 79,
       80, 65, 32, 32, 32, 32, 84, 49, 32, 32 >>

Captures == { AddOrderExpandedMessageCapture, AddOrderLongMessageCapture, AddOrderShortMessageCapture, AuctionSummaryMessageCapture, AuctionUpdateMessageCapture, DeleteOrderMessageCapture, ModifyOrderLongMessageCapture, ModifyOrderShortMessageCapture, OrderExecutedAtPriceSizeMessageCapture, OrderExecutedMessageCapture, ReduceSizeLongMessageCapture, ReduceSizeShortMessageCapture, TimeMessageCapture, TradeLongMessageCapture, TradeShortMessageCapture, TradingStatusMessageCapture }

(* Every recorded packet reads, reads whole, and writes back unchanged *)
CapturesRoundTrip ==
    \A bytes \in Captures :
        LET read == DecodePacket(bytes)
        IN  /\ read.ok
            /\ read.rest = << >>
            /\ EncodePacket(read.value) = bytes

(* Every recorded packet is bytes *)
CapturesAreBytes == \A bytes \in Captures : \A i \in 1 .. Len(bytes) : bytes[i] \in Byte

(* The model's parser reads no value from these, which are held to the bytes that lie there: Padding *)

AddOrderExpandedMessageCaptureHolds ==
    [ length |-> <<49, 0>>,
      unit |-> <<6>>,
      sequence |-> <<174, 111, 0, 0>>,
      message |-> << [ payload |-> [ tag |-> 47,
                                     body |-> [ timeOffset |-> <<56, 246, 126, 2>>,
                                                orderId |-> <<242, 125, 195, 51, 184, 225, 19, 12>>,
                                                sideIndicator |-> <<66>>,
                                                quantity |-> <<100, 0, 0, 0>>,
                                                symbolLong |-> <<67, 79, 68, 73, 32, 32, 32, 32>>,
                                                price |-> <<220, 243, 2, 0, 0, 0, 0, 0>>,
                                                addFlags |-> <<1>>,
                                                participantId |-> <<88, 71, 87, 68>>,
                                                customerIndicator |-> <<32>> ] ] ] >> ]

AddOrderLongMessageCaptureHolds ==
    [ length |-> <<42, 0>>,
      unit |-> <<11>>,
      sequence |-> <<113, 183, 1, 0>>,
      message |-> << [ payload |-> [ tag |-> 33,
                                     body |-> [ timeOffset |-> <<0, 45, 55, 0>>,
                                                orderId |-> <<119, 14, 9, 76, 236, 243, 53, 21>>,
                                                sideIndicator |-> <<83>>,
                                                quantity |-> <<248, 36, 1, 0>>,
                                                symbolShort |-> <<71, 66, 73, 76, 32, 32>>,
                                                price |-> <<176, 64, 15, 0, 0, 0, 0, 0>>,
                                                addFlags |-> <<1>> ] ] ] >> ]

AddOrderShortMessageCaptureHolds ==
    [ length |-> <<34, 0>>,
      unit |-> <<27>>,
      sequence |-> <<5, 185, 3, 0>>,
      message |-> << [ payload |-> [ tag |-> 34,
                                     body |-> [ timeOffset |-> <<80, 52, 3, 0>>,
                                                orderId |-> <<144, 219, 200, 49, 205, 199, 111, 50>>,
                                                sideIndicator |-> <<66>>,
                                                quantityShort |-> <<100, 0>>,
                                                symbolShort |-> <<85, 66, 82, 32, 32, 32>>,
                                                priceShort |-> <<106, 9>>,
                                                addFlags |-> <<1>> ] ] ] >> ]

AuctionSummaryMessageCaptureHolds ==
    [ length |-> <<82, 0>>,
      unit |-> <<33>>,
      sequence |-> <<87, 97, 4, 0>>,
      message |-> << [ payload |-> [ tag |-> 150,
                                     body |-> [ timeOffset |-> <<232, 247, 1, 0>>,
                                                symbolLong |-> <<70, 80, 65, 71, 32, 32, 32, 32>>,
                                                auctionOpeningType |-> <<79>>,
                                                price |-> <<80, 177, 3, 0, 0, 0, 0, 0>>,
                                                sharesContracts |-> <<100, 0, 0, 0>> ] ] ],
                     [ payload |-> [ tag |-> 149,
                                     body |-> [ timeOffset |-> <<232, 247, 1, 0>>,
                                                symbolLong |-> <<85, 74, 85, 76, 32, 32, 32, 32>>,
                                                auctionType |-> <<79>>,
                                                referencePrice |-> <<124, 97, 4, 0, 0, 0, 0, 0>>,
                                                buyShares |-> <<10, 0, 0, 0>>,
                                                sellShares |-> <<94, 0, 0, 0>>,
                                                indicativePrice |-> <<236, 95, 4, 0, 0, 0, 0, 0>>,
                                                auctionOnlyPrice |-> <<36, 95, 4, 0, 0, 0, 0, 0>> ] ] ] >> ]

AuctionUpdateMessageCaptureHolds ==
    [ length |-> <<82, 0>>,
      unit |-> <<33>>,
      sequence |-> <<87, 97, 4, 0>>,
      message |-> << [ payload |-> [ tag |-> 150,
                                     body |-> [ timeOffset |-> <<232, 247, 1, 0>>,
                                                symbolLong |-> <<70, 80, 65, 71, 32, 32, 32, 32>>,
                                                auctionOpeningType |-> <<79>>,
                                                price |-> <<80, 177, 3, 0, 0, 0, 0, 0>>,
                                                sharesContracts |-> <<100, 0, 0, 0>> ] ] ],
                     [ payload |-> [ tag |-> 149,
                                     body |-> [ timeOffset |-> <<232, 247, 1, 0>>,
                                                symbolLong |-> <<85, 74, 85, 76, 32, 32, 32, 32>>,
                                                auctionType |-> <<79>>,
                                                referencePrice |-> <<124, 97, 4, 0, 0, 0, 0, 0>>,
                                                buyShares |-> <<10, 0, 0, 0>>,
                                                sellShares |-> <<94, 0, 0, 0>>,
                                                indicativePrice |-> <<236, 95, 4, 0, 0, 0, 0, 0>>,
                                                auctionOnlyPrice |-> <<36, 95, 4, 0, 0, 0, 0, 0>> ] ] ] >> ]

DeleteOrderMessageCaptureHolds ==
    [ length |-> <<22, 0>>,
      unit |-> <<6>>,
      sequence |-> <<42, 110, 0, 0>>,
      message |-> << [ payload |-> [ tag |-> 41,
                                     body |-> [ timeOffset |-> <<16, 134, 5, 0>>, orderId |-> <<247, 123, 195, 51, 184, 225, 19, 12>> ] ] ] >> ]

ModifyOrderLongMessageCaptureHolds ==
    [ length |-> <<35, 0>>,
      unit |-> <<12>>,
      sequence |-> <<186, 188, 0, 0>>,
      message |-> << [ payload |-> [ tag |-> 39,
                                     body |-> [ timeOffset |-> <<168, 161, 132, 4>>,
                                                orderId |-> <<34, 12, 7, 212, 42, 145, 9, 23>>,
                                                quantity |-> <<244, 1, 0, 0>>,
                                                price |-> <<98, 17, 0, 0, 0, 0, 0, 0>>,
                                                modifyFlags |-> <<1>> ] ] ] >> ]

ModifyOrderShortMessageCaptureHolds ==
    [ length |-> <<27, 0>>,
      unit |-> <<28>>,
      sequence |-> <<37, 174, 1, 0>>,
      message |-> << [ payload |-> [ tag |-> 40,
                                     body |-> [ timeOffset |-> <<104, 149, 7, 0>>,
                                                orderId |-> <<205, 93, 198, 185, 11, 101, 67, 52>>,
                                                quantityShort |-> <<100, 0>>,
                                                priceShort |-> <<236, 166>>,
                                                modifyFlags |-> <<1>> ] ] ] >> ]

OrderExecutedAtPriceSizeMessageCaptureHolds ==
    [ length |-> <<46, 0>>,
      unit |-> <<24>>,
      sequence |-> <<122, 33, 6, 0>>,
      message |-> << [ payload |-> [ tag |-> 36,
                                     body |-> [ timeOffset |-> <<48, 157, 142, 3>>,
                                                orderId |-> <<40, 71, 20, 24, 17, 240, 244, 44>>,
                                                executedQuantity |-> <<100, 0, 0, 0>>,
                                                remainingQuantity |-> <<44, 1, 0, 0>>,
                                                executionId |-> <<3, 5, 22, 214, 184, 1, 0, 0>>,
                                                price |-> <<102, 81, 67, 0, 0, 0, 0, 0>> ] ] ] >> ]

OrderExecutedMessageCaptureHolds ==
    [ length |-> <<34, 0>>,
      unit |-> <<7>>,
      sequence |-> <<44, 12, 3, 0>>,
      message |-> << [ payload |-> [ tag |-> 35,
                                     body |-> [ timeOffset |-> <<72, 178, 10, 0>>,
                                                orderId |-> <<1, 8, 70, 184, 245, 126, 231, 13>>,
                                                executedQuantity |-> <<1, 0, 0, 0>>,
                                                executionId |-> <<5, 169, 83, 169, 130, 0, 0, 0>> ] ] ] >> ]

ReduceSizeLongMessageCaptureHolds ==
    [ length |-> <<26, 0>>,
      unit |-> <<23>>,
      sequence |-> <<74, 219, 4, 0>>,
      message |-> << [ payload |-> [ tag |-> 37,
                                     body |-> [ timeOffset |-> <<136, 252, 184, 8>>,
                                                orderId |-> <<87, 220, 204, 17, 211, 82, 33, 43>>,
                                                canceledQuantity |-> <<96, 3, 1, 0>> ] ] ] >> ]

ReduceSizeShortMessageCaptureHolds ==
    [ length |-> <<24, 0>>,
      unit |-> <<24>>,
      sequence |-> <<152, 24, 6, 0>>,
      message |-> << [ payload |-> [ tag |-> 38,
                                     body |-> [ timeOffset |-> <<152, 140, 28, 0>>,
                                                orderId |-> <<139, 43, 20, 24, 17, 240, 244, 44>>,
                                                canceledQuantityShort |-> <<100, 0>> ] ] ] >> ]

TimeMessageCaptureHolds ==
    [ length |-> <<28, 0>>,
      unit |-> <<7>>,
      sequence |-> <<42, 12, 3, 0>>,
      message |-> << [ payload |-> [ tag |-> 32, body |-> [ time |-> <<152, 133, 0, 0>> ] ] ],
                     [ payload |-> [ tag |-> 41,
                                     body |-> [ timeOffset |-> <<184, 130, 1, 0>>, orderId |-> <<167, 8, 70, 184, 245, 126, 231, 13>> ] ] ] >> ]

TradeLongMessageCaptureHolds ==
    [ length |-> <<49, 0>>,
      unit |-> <<34>>,
      sequence |-> <<54, 10, 4, 0>>,
      message |-> << [ payload |-> [ tag |-> 42,
                                     body |-> [ timeOffset |-> <<240, 49, 6, 0>>,
                                                orderId |-> <<248, 23, 199, 219, 126, 20, 57, 63>>,
                                                sideIndicator |-> <<66>>,
                                                quantity |-> <<18, 0, 0, 0>>,
                                                symbolShort |-> <<72, 83, 85, 78, 32, 32>>,
                                                price |-> <<194, 252, 4, 0, 0, 0, 0, 0>>,
                                                executionId |-> <<86, 100, 208, 97, 57, 33, 0, 0>> ] ] ] >> ]

TradeShortMessageCaptureHolds ==
    [ length |-> <<41, 0>>,
      unit |-> <<33>>,
      sequence |-> <<91, 97, 4, 0>>,
      message |-> << [ payload |-> [ tag |-> 43,
                                     body |-> [ timeOffset |-> <<232, 247, 1, 0>>,
                                                orderId |-> <<189, 64, 134, 213, 64, 119, 101, 61>>,
                                                sideIndicator |-> <<66>>,
                                                quantityShort |-> <<84, 0>>,
                                                symbolShort |-> <<85, 74, 85, 76, 32, 32>>,
                                                priceShort |-> <<51, 11>>,
                                                executionId |-> <<94, 36, 242, 34, 39, 33, 0, 0>> ] ] ] >> ]

TradingStatusMessageCaptureHolds ==
    [ length |-> <<26, 0>>,
      unit |-> <<24>>,
      sequence |-> <<77, 39, 6, 0>>,
      message |-> << [ payload |-> [ tag |-> 49,
                                     body |-> [ timeOffset |-> <<0, 165, 249, 6>>,
                                                symbolLong |-> <<83, 79, 80, 65, 32, 32, 32, 32>>,
                                                tradingStatus |-> <<84>>,
                                                regShoAction |-> <<49>>,
                                                padding |-> <<32, 32>> ] ] ] >> ]

(* Every recorded packet holds what the model's parser reads from it, apart from this module *)
CapturesHoldValues ==
    /\ DecodePacket(AddOrderExpandedMessageCapture).value = AddOrderExpandedMessageCaptureHolds
    /\ DecodePacket(AddOrderLongMessageCapture).value = AddOrderLongMessageCaptureHolds
    /\ DecodePacket(AddOrderShortMessageCapture).value = AddOrderShortMessageCaptureHolds
    /\ DecodePacket(AuctionSummaryMessageCapture).value = AuctionSummaryMessageCaptureHolds
    /\ DecodePacket(AuctionUpdateMessageCapture).value = AuctionUpdateMessageCaptureHolds
    /\ DecodePacket(DeleteOrderMessageCapture).value = DeleteOrderMessageCaptureHolds
    /\ DecodePacket(ModifyOrderLongMessageCapture).value = ModifyOrderLongMessageCaptureHolds
    /\ DecodePacket(ModifyOrderShortMessageCapture).value = ModifyOrderShortMessageCaptureHolds
    /\ DecodePacket(OrderExecutedAtPriceSizeMessageCapture).value = OrderExecutedAtPriceSizeMessageCaptureHolds
    /\ DecodePacket(OrderExecutedMessageCapture).value = OrderExecutedMessageCaptureHolds
    /\ DecodePacket(ReduceSizeLongMessageCapture).value = ReduceSizeLongMessageCaptureHolds
    /\ DecodePacket(ReduceSizeShortMessageCapture).value = ReduceSizeShortMessageCaptureHolds
    /\ DecodePacket(TimeMessageCapture).value = TimeMessageCaptureHolds
    /\ DecodePacket(TradeLongMessageCapture).value = TradeLongMessageCaptureHolds
    /\ DecodePacket(TradeShortMessageCapture).value = TradeShortMessageCaptureHolds
    /\ DecodePacket(TradingStatusMessageCapture).value = TradingStatusMessageCaptureHolds

=============================================================================

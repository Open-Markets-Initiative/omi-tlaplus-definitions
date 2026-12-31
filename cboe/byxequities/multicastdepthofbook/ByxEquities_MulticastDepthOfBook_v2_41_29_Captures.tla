-------- MODULE ByxEquities_MulticastDepthOfBook_v2_41_29_Captures ---------
(***************************************************************************)
(* Recorded Chicago Board Options Exchange Multicast Depth Of Book         *)
(* v2.41.29 packets, as the bytes they were captured as. Each one decodes, *)
(* consumes the whole packet, encodes back to exactly the bytes it was     *)
(* read from, and holds the values another reader of the same model takes  *)
(* from those bytes.                                                       *)
(***************************************************************************)
EXTENDS ByxEquities_MulticastDepthOfBook_v2_41_29

AddOrderLongMessageCapture ==
    << 42, 0, 1, 8, 81, 110, 0, 0, 34, 33, 184, 93, 22, 1, 39, 38,
       15, 50, 248, 145, 1, 15, 83, 160, 0, 0, 0, 68, 88, 89, 78, 32,
       32, 71, 38, 0, 0, 0, 0, 0, 0, 1 >>

AddOrderShortMessageCapture1 ==
    << 34, 0, 1, 17, 179, 54, 0, 0, 26, 34, 72, 190, 154, 59, 240, 119,
       79, 106, 38, 25, 114, 31, 66, 144, 1, 77, 65, 84, 32, 32, 32, 18,
       8, 1 >>

AddOrderShortMessageCapture2 ==
    << 40, 0, 2, 15, 74, 186, 0, 0, 6, 32, 152, 133, 0, 0, 26, 34,
       112, 219, 9, 0, 21, 204, 203, 93, 170, 222, 202, 27, 66, 196, 84, 74,
       68, 83, 84, 32, 32, 244, 2, 1 >>

AddOrderShortMessageCapture3 ==
    << 34, 0, 1, 15, 76, 186, 0, 0, 26, 34, 208, 72, 10, 0, 23, 204,
       203, 93, 170, 222, 202, 27, 66, 200, 0, 73, 88, 78, 32, 32, 32, 102,
       23, 1 >>

AddOrderShortMessageCapture4 ==
    << 60, 0, 2, 15, 77, 186, 0, 0, 26, 34, 184, 195, 11, 0, 27, 204,
       203, 93, 170, 222, 202, 27, 83, 100, 0, 73, 87, 79, 32, 32, 32, 230,
       91, 1, 26, 34, 40, 219, 11, 0, 28, 204, 203, 93, 170, 222, 202, 27,
       66, 100, 0, 73, 87, 79, 32, 32, 32, 118, 91, 1 >>

AddOrderShortMessageCapture5 ==
    << 66, 0, 3, 31, 158, 139, 0, 0, 6, 32, 152, 133, 0, 0, 26, 34,
       80, 129, 11, 0, 217, 194, 205, 193, 138, 178, 4, 57, 66, 8, 32, 89,
       65, 78, 71, 32, 32, 109, 4, 1, 26, 34, 160, 199, 11, 0, 218, 194,
       205, 193, 138, 178, 4, 57, 66, 100, 0, 88, 83, 86, 78, 32, 32, 59,
       18, 1 >>

AuctionSummaryMessageCapture ==
    << 82, 0, 2, 24, 241, 25, 3, 0, 47, 149, 24, 208, 125, 8, 83, 79,
       88, 76, 32, 32, 32, 32, 80, 40, 117, 3, 0, 0, 0, 0, 0, 0,
       0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0,
       0, 0, 0, 0, 0, 0, 0, 27, 150, 24, 208, 125, 8, 83, 79, 88,
       76, 32, 32, 32, 32, 80, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0,
       0, 0 >>

AuctionUpdateMessageCapture ==
    << 55, 0, 1, 24, 235, 25, 3, 0, 47, 149, 216, 36, 71, 7, 83, 79,
       88, 76, 32, 32, 32, 32, 80, 40, 117, 3, 0, 0, 0, 0, 0, 0,
       0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0,
       0, 0, 0, 0, 0, 0, 0 >>

DeleteOrderMessageCapture ==
    << 22, 0, 1, 2, 129, 69, 0, 0, 14, 41, 112, 87, 31, 0, 57, 47,
       143, 12, 132, 226, 11, 4 >>

ModifyOrderLongMessageCapture ==
    << 35, 0, 1, 1, 131, 83, 0, 0, 27, 39, 96, 46, 192, 1, 11, 193,
       77, 6, 70, 69, 56, 2, 100, 0, 0, 0, 155, 3, 0, 0, 0, 0,
       0, 0, 1 >>

ModifyOrderShortMessageCapture ==
    << 27, 0, 1, 11, 243, 219, 1, 0, 19, 40, 72, 13, 200, 25, 151, 237,
       204, 68, 178, 105, 124, 20, 100, 0, 227, 10, 1 >>

OrderExecutedAtPriceSizeMessageCapture ==
    << 46, 0, 1, 18, 222, 46, 0, 0, 38, 36, 176, 169, 185, 25, 7, 195,
       143, 112, 100, 182, 69, 33, 100, 0, 0, 0, 0, 0, 0, 0, 176, 157,
       160, 107, 72, 1, 0, 0, 192, 174, 49, 0, 0, 0, 0, 0 >>

OrderExecutedMessageCapture ==
    << 34, 0, 1, 7, 50, 108, 1, 0, 26, 35, 240, 177, 68, 0, 138, 27,
       208, 43, 186, 244, 45, 13, 176, 4, 0, 0, 230, 220, 19, 184, 127, 0,
       0, 0 >>

ReduceSizeShortMessageCapture ==
    << 24, 0, 1, 4, 103, 192, 0, 0, 16, 38, 24, 127, 124, 0, 96, 19,
       15, 25, 0, 29, 179, 7, 208, 7 >>

RetailPriceImprovementMessageCapture ==
    << 23, 0, 1, 15, 82, 186, 0, 0, 15, 152, 160, 50, 15, 0, 73, 87,
       77, 32, 32, 32, 32, 32, 78 >>

TimeMessageCapture ==
    << 40, 0, 2, 15, 74, 186, 0, 0, 6, 32, 152, 133, 0, 0, 26, 34,
       112, 219, 9, 0, 21, 204, 203, 93, 170, 222, 202, 27, 66, 196, 84, 74,
       68, 83, 84, 32, 32, 244, 2, 1 >>

TradeLongMessageCapture ==
    << 49, 0, 1, 26, 68, 244, 1, 0, 41, 42, 248, 113, 187, 12, 221, 117,
       143, 162, 84, 160, 226, 47, 66, 35, 0, 0, 0, 84, 81, 81, 81, 32,
       32, 174, 241, 5, 0, 0, 0, 0, 0, 95, 159, 146, 98, 218, 1, 0,
       0 >>

TradeShortMessageCapture ==
    << 41, 0, 1, 31, 174, 139, 0, 0, 33, 43, 32, 99, 59, 0, 9, 195,
       205, 193, 138, 178, 4, 57, 66, 5, 0, 89, 73, 78, 78, 32, 32, 122,
       11, 157, 217, 233, 156, 53, 2, 0, 0 >>

TradingStatusMessageCapture ==
    << 26, 0, 1, 24, 192, 109, 2, 0, 18, 49, 24, 173, 247, 6, 83, 79,
       80, 65, 32, 32, 32, 32, 84, 49, 32, 32 >>

Captures == { AddOrderLongMessageCapture, AddOrderShortMessageCapture1, AddOrderShortMessageCapture2, AddOrderShortMessageCapture3, AddOrderShortMessageCapture4, AddOrderShortMessageCapture5, AuctionSummaryMessageCapture, AuctionUpdateMessageCapture, DeleteOrderMessageCapture, ModifyOrderLongMessageCapture, ModifyOrderShortMessageCapture, OrderExecutedAtPriceSizeMessageCapture, OrderExecutedMessageCapture, ReduceSizeShortMessageCapture, RetailPriceImprovementMessageCapture, TimeMessageCapture, TradeLongMessageCapture, TradeShortMessageCapture, TradingStatusMessageCapture }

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

AddOrderLongMessageCaptureHolds ==
    [ length |-> <<42, 0>>,
      unit |-> <<8>>,
      sequence |-> <<81, 110, 0, 0>>,
      message |-> << [ payload |-> [ tag |-> 33,
                                     body |-> [ timeOffset |-> <<184, 93, 22, 1>>,
                                                orderId |-> <<39, 38, 15, 50, 248, 145, 1, 15>>,
                                                sideIndicator |-> <<83>>,
                                                quantity |-> <<160, 0, 0, 0>>,
                                                symbolShort |-> <<68, 88, 89, 78, 32, 32>>,
                                                price |-> <<71, 38, 0, 0, 0, 0, 0, 0>>,
                                                addFlags |-> <<1>> ] ] ] >> ]

AddOrderShortMessageCapture1Holds ==
    [ length |-> <<34, 0>>,
      unit |-> <<17>>,
      sequence |-> <<179, 54, 0, 0>>,
      message |-> << [ payload |-> [ tag |-> 34,
                                     body |-> [ timeOffset |-> <<72, 190, 154, 59>>,
                                                orderId |-> <<240, 119, 79, 106, 38, 25, 114, 31>>,
                                                sideIndicator |-> <<66>>,
                                                quantityShort |-> <<144, 1>>,
                                                symbolShort |-> <<77, 65, 84, 32, 32, 32>>,
                                                priceShort |-> <<18, 8>>,
                                                addFlags |-> <<1>> ] ] ] >> ]

AddOrderShortMessageCapture2Holds ==
    [ length |-> <<40, 0>>,
      unit |-> <<15>>,
      sequence |-> <<74, 186, 0, 0>>,
      message |-> << [ payload |-> [ tag |-> 32, body |-> [ time |-> <<152, 133, 0, 0>> ] ] ],
                     [ payload |-> [ tag |-> 34,
                                     body |-> [ timeOffset |-> <<112, 219, 9, 0>>,
                                                orderId |-> <<21, 204, 203, 93, 170, 222, 202, 27>>,
                                                sideIndicator |-> <<66>>,
                                                quantityShort |-> <<196, 84>>,
                                                symbolShort |-> <<74, 68, 83, 84, 32, 32>>,
                                                priceShort |-> <<244, 2>>,
                                                addFlags |-> <<1>> ] ] ] >> ]

AddOrderShortMessageCapture3Holds ==
    [ length |-> <<34, 0>>,
      unit |-> <<15>>,
      sequence |-> <<76, 186, 0, 0>>,
      message |-> << [ payload |-> [ tag |-> 34,
                                     body |-> [ timeOffset |-> <<208, 72, 10, 0>>,
                                                orderId |-> <<23, 204, 203, 93, 170, 222, 202, 27>>,
                                                sideIndicator |-> <<66>>,
                                                quantityShort |-> <<200, 0>>,
                                                symbolShort |-> <<73, 88, 78, 32, 32, 32>>,
                                                priceShort |-> <<102, 23>>,
                                                addFlags |-> <<1>> ] ] ] >> ]

AddOrderShortMessageCapture4Holds ==
    [ length |-> <<60, 0>>,
      unit |-> <<15>>,
      sequence |-> <<77, 186, 0, 0>>,
      message |-> << [ payload |-> [ tag |-> 34,
                                     body |-> [ timeOffset |-> <<184, 195, 11, 0>>,
                                                orderId |-> <<27, 204, 203, 93, 170, 222, 202, 27>>,
                                                sideIndicator |-> <<83>>,
                                                quantityShort |-> <<100, 0>>,
                                                symbolShort |-> <<73, 87, 79, 32, 32, 32>>,
                                                priceShort |-> <<230, 91>>,
                                                addFlags |-> <<1>> ] ] ],
                     [ payload |-> [ tag |-> 34,
                                     body |-> [ timeOffset |-> <<40, 219, 11, 0>>,
                                                orderId |-> <<28, 204, 203, 93, 170, 222, 202, 27>>,
                                                sideIndicator |-> <<66>>,
                                                quantityShort |-> <<100, 0>>,
                                                symbolShort |-> <<73, 87, 79, 32, 32, 32>>,
                                                priceShort |-> <<118, 91>>,
                                                addFlags |-> <<1>> ] ] ] >> ]

AddOrderShortMessageCapture5Holds ==
    [ length |-> <<66, 0>>,
      unit |-> <<31>>,
      sequence |-> <<158, 139, 0, 0>>,
      message |-> << [ payload |-> [ tag |-> 32, body |-> [ time |-> <<152, 133, 0, 0>> ] ] ],
                     [ payload |-> [ tag |-> 34,
                                     body |-> [ timeOffset |-> <<80, 129, 11, 0>>,
                                                orderId |-> <<217, 194, 205, 193, 138, 178, 4, 57>>,
                                                sideIndicator |-> <<66>>,
                                                quantityShort |-> <<8, 32>>,
                                                symbolShort |-> <<89, 65, 78, 71, 32, 32>>,
                                                priceShort |-> <<109, 4>>,
                                                addFlags |-> <<1>> ] ] ],
                     [ payload |-> [ tag |-> 34,
                                     body |-> [ timeOffset |-> <<160, 199, 11, 0>>,
                                                orderId |-> <<218, 194, 205, 193, 138, 178, 4, 57>>,
                                                sideIndicator |-> <<66>>,
                                                quantityShort |-> <<100, 0>>,
                                                symbolShort |-> <<88, 83, 86, 78, 32, 32>>,
                                                priceShort |-> <<59, 18>>,
                                                addFlags |-> <<1>> ] ] ] >> ]

AuctionSummaryMessageCaptureHolds ==
    [ length |-> <<82, 0>>,
      unit |-> <<24>>,
      sequence |-> <<241, 25, 3, 0>>,
      message |-> << [ payload |-> [ tag |-> 149,
                                     body |-> [ timeOffset |-> <<24, 208, 125, 8>>,
                                                symbolLong |-> <<83, 79, 88, 76, 32, 32, 32, 32>>,
                                                auctionType |-> <<80>>,
                                                referencePrice |-> <<40, 117, 3, 0, 0, 0, 0, 0>>,
                                                buyShares |-> <<0, 0, 0, 0>>,
                                                sellShares |-> <<0, 0, 0, 0>>,
                                                indicativePrice |-> <<0, 0, 0, 0, 0, 0, 0, 0>>,
                                                auctionOnlyPrice |-> <<0, 0, 0, 0, 0, 0, 0, 0>> ] ] ],
                     [ payload |-> [ tag |-> 150,
                                     body |-> [ timeOffset |-> <<24, 208, 125, 8>>,
                                                symbolLong |-> <<83, 79, 88, 76, 32, 32, 32, 32>>,
                                                auctionOpeningType |-> <<80>>,
                                                price |-> <<0, 0, 0, 0, 0, 0, 0, 0>>,
                                                sharesContracts |-> <<0, 0, 0, 0>> ] ] ] >> ]

AuctionUpdateMessageCaptureHolds ==
    [ length |-> <<55, 0>>,
      unit |-> <<24>>,
      sequence |-> <<235, 25, 3, 0>>,
      message |-> << [ payload |-> [ tag |-> 149,
                                     body |-> [ timeOffset |-> <<216, 36, 71, 7>>,
                                                symbolLong |-> <<83, 79, 88, 76, 32, 32, 32, 32>>,
                                                auctionType |-> <<80>>,
                                                referencePrice |-> <<40, 117, 3, 0, 0, 0, 0, 0>>,
                                                buyShares |-> <<0, 0, 0, 0>>,
                                                sellShares |-> <<0, 0, 0, 0>>,
                                                indicativePrice |-> <<0, 0, 0, 0, 0, 0, 0, 0>>,
                                                auctionOnlyPrice |-> <<0, 0, 0, 0, 0, 0, 0, 0>> ] ] ] >> ]

DeleteOrderMessageCaptureHolds ==
    [ length |-> <<22, 0>>,
      unit |-> <<2>>,
      sequence |-> <<129, 69, 0, 0>>,
      message |-> << [ payload |-> [ tag |-> 41,
                                     body |-> [ timeOffset |-> <<112, 87, 31, 0>>, orderId |-> <<57, 47, 143, 12, 132, 226, 11, 4>> ] ] ] >> ]

ModifyOrderLongMessageCaptureHolds ==
    [ length |-> <<35, 0>>,
      unit |-> <<1>>,
      sequence |-> <<131, 83, 0, 0>>,
      message |-> << [ payload |-> [ tag |-> 39,
                                     body |-> [ timeOffset |-> <<96, 46, 192, 1>>,
                                                orderId |-> <<11, 193, 77, 6, 70, 69, 56, 2>>,
                                                quantity |-> <<100, 0, 0, 0>>,
                                                price |-> <<155, 3, 0, 0, 0, 0, 0, 0>>,
                                                modifyFlags |-> <<1>> ] ] ] >> ]

ModifyOrderShortMessageCaptureHolds ==
    [ length |-> <<27, 0>>,
      unit |-> <<11>>,
      sequence |-> <<243, 219, 1, 0>>,
      message |-> << [ payload |-> [ tag |-> 40,
                                     body |-> [ timeOffset |-> <<72, 13, 200, 25>>,
                                                orderId |-> <<151, 237, 204, 68, 178, 105, 124, 20>>,
                                                quantityShort |-> <<100, 0>>,
                                                priceShort |-> <<227, 10>>,
                                                modifyFlags |-> <<1>> ] ] ] >> ]

OrderExecutedAtPriceSizeMessageCaptureHolds ==
    [ length |-> <<46, 0>>,
      unit |-> <<18>>,
      sequence |-> <<222, 46, 0, 0>>,
      message |-> << [ payload |-> [ tag |-> 36,
                                     body |-> [ timeOffset |-> <<176, 169, 185, 25>>,
                                                orderId |-> <<7, 195, 143, 112, 100, 182, 69, 33>>,
                                                executedQuantity |-> <<100, 0, 0, 0>>,
                                                remainingQuantity |-> <<0, 0, 0, 0>>,
                                                executionId |-> <<176, 157, 160, 107, 72, 1, 0, 0>>,
                                                price |-> <<192, 174, 49, 0, 0, 0, 0, 0>> ] ] ] >> ]

OrderExecutedMessageCaptureHolds ==
    [ length |-> <<34, 0>>,
      unit |-> <<7>>,
      sequence |-> <<50, 108, 1, 0>>,
      message |-> << [ payload |-> [ tag |-> 35,
                                     body |-> [ timeOffset |-> <<240, 177, 68, 0>>,
                                                orderId |-> <<138, 27, 208, 43, 186, 244, 45, 13>>,
                                                executedQuantity |-> <<176, 4, 0, 0>>,
                                                executionId |-> <<230, 220, 19, 184, 127, 0, 0, 0>> ] ] ] >> ]

ReduceSizeShortMessageCaptureHolds ==
    [ length |-> <<24, 0>>,
      unit |-> <<4>>,
      sequence |-> <<103, 192, 0, 0>>,
      message |-> << [ payload |-> [ tag |-> 38,
                                     body |-> [ timeOffset |-> <<24, 127, 124, 0>>,
                                                orderId |-> <<96, 19, 15, 25, 0, 29, 179, 7>>,
                                                canceledQuantityShort |-> <<208, 7>> ] ] ] >> ]

RetailPriceImprovementMessageCaptureHolds ==
    [ length |-> <<23, 0>>,
      unit |-> <<15>>,
      sequence |-> <<82, 186, 0, 0>>,
      message |-> << [ payload |-> [ tag |-> 152,
                                     body |-> [ timeOffset |-> <<160, 50, 15, 0>>,
                                                symbolLong |-> <<73, 87, 77, 32, 32, 32, 32, 32>>,
                                                retailPriceImprovement |-> <<78>> ] ] ] >> ]

TimeMessageCaptureHolds ==
    [ length |-> <<40, 0>>,
      unit |-> <<15>>,
      sequence |-> <<74, 186, 0, 0>>,
      message |-> << [ payload |-> [ tag |-> 32, body |-> [ time |-> <<152, 133, 0, 0>> ] ] ],
                     [ payload |-> [ tag |-> 34,
                                     body |-> [ timeOffset |-> <<112, 219, 9, 0>>,
                                                orderId |-> <<21, 204, 203, 93, 170, 222, 202, 27>>,
                                                sideIndicator |-> <<66>>,
                                                quantityShort |-> <<196, 84>>,
                                                symbolShort |-> <<74, 68, 83, 84, 32, 32>>,
                                                priceShort |-> <<244, 2>>,
                                                addFlags |-> <<1>> ] ] ] >> ]

TradeLongMessageCaptureHolds ==
    [ length |-> <<49, 0>>,
      unit |-> <<26>>,
      sequence |-> <<68, 244, 1, 0>>,
      message |-> << [ payload |-> [ tag |-> 42,
                                     body |-> [ timeOffset |-> <<248, 113, 187, 12>>,
                                                orderId |-> <<221, 117, 143, 162, 84, 160, 226, 47>>,
                                                sideIndicator |-> <<66>>,
                                                quantity |-> <<35, 0, 0, 0>>,
                                                symbolShort |-> <<84, 81, 81, 81, 32, 32>>,
                                                price |-> <<174, 241, 5, 0, 0, 0, 0, 0>>,
                                                executionId |-> <<95, 159, 146, 98, 218, 1, 0, 0>> ] ] ] >> ]

TradeShortMessageCaptureHolds ==
    [ length |-> <<41, 0>>,
      unit |-> <<31>>,
      sequence |-> <<174, 139, 0, 0>>,
      message |-> << [ payload |-> [ tag |-> 43,
                                     body |-> [ timeOffset |-> <<32, 99, 59, 0>>,
                                                orderId |-> <<9, 195, 205, 193, 138, 178, 4, 57>>,
                                                sideIndicator |-> <<66>>,
                                                quantityShort |-> <<5, 0>>,
                                                symbolShort |-> <<89, 73, 78, 78, 32, 32>>,
                                                priceShort |-> <<122, 11>>,
                                                executionId |-> <<157, 217, 233, 156, 53, 2, 0, 0>> ] ] ] >> ]

TradingStatusMessageCaptureHolds ==
    [ length |-> <<26, 0>>,
      unit |-> <<24>>,
      sequence |-> <<192, 109, 2, 0>>,
      message |-> << [ payload |-> [ tag |-> 49,
                                     body |-> [ timeOffset |-> <<24, 173, 247, 6>>,
                                                symbolLong |-> <<83, 79, 80, 65, 32, 32, 32, 32>>,
                                                tradingStatus |-> <<84>>,
                                                regShoAction |-> <<49>>,
                                                padding |-> <<32, 32>> ] ] ] >> ]

(* Every recorded packet holds what the model's parser reads from it, apart from this module *)
CapturesHoldValues ==
    /\ DecodePacket(AddOrderLongMessageCapture).value = AddOrderLongMessageCaptureHolds
    /\ DecodePacket(AddOrderShortMessageCapture1).value = AddOrderShortMessageCapture1Holds
    /\ DecodePacket(AddOrderShortMessageCapture2).value = AddOrderShortMessageCapture2Holds
    /\ DecodePacket(AddOrderShortMessageCapture3).value = AddOrderShortMessageCapture3Holds
    /\ DecodePacket(AddOrderShortMessageCapture4).value = AddOrderShortMessageCapture4Holds
    /\ DecodePacket(AddOrderShortMessageCapture5).value = AddOrderShortMessageCapture5Holds
    /\ DecodePacket(AuctionSummaryMessageCapture).value = AuctionSummaryMessageCaptureHolds
    /\ DecodePacket(AuctionUpdateMessageCapture).value = AuctionUpdateMessageCaptureHolds
    /\ DecodePacket(DeleteOrderMessageCapture).value = DeleteOrderMessageCaptureHolds
    /\ DecodePacket(ModifyOrderLongMessageCapture).value = ModifyOrderLongMessageCaptureHolds
    /\ DecodePacket(ModifyOrderShortMessageCapture).value = ModifyOrderShortMessageCaptureHolds
    /\ DecodePacket(OrderExecutedAtPriceSizeMessageCapture).value = OrderExecutedAtPriceSizeMessageCaptureHolds
    /\ DecodePacket(OrderExecutedMessageCapture).value = OrderExecutedMessageCaptureHolds
    /\ DecodePacket(ReduceSizeShortMessageCapture).value = ReduceSizeShortMessageCaptureHolds
    /\ DecodePacket(RetailPriceImprovementMessageCapture).value = RetailPriceImprovementMessageCaptureHolds
    /\ DecodePacket(TimeMessageCapture).value = TimeMessageCaptureHolds
    /\ DecodePacket(TradeLongMessageCapture).value = TradeLongMessageCaptureHolds
    /\ DecodePacket(TradeShortMessageCapture).value = TradeShortMessageCaptureHolds
    /\ DecodePacket(TradingStatusMessageCapture).value = TradingStatusMessageCaptureHolds

=============================================================================

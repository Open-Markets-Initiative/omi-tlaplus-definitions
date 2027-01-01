------------- MODULE C1Options_Complex_Pitch_v2_1_18_Captures --------------
(***************************************************************************)
(* Recorded Chicago Board Options Exchange Complex v2.1.18 packets, as the *)
(* bytes they were captured as. Each one decodes, consumes the whole       *)
(* packet, encodes back to exactly the bytes it was read from, and holds   *)
(* the values another reader of the same model takes from those bytes.     *)
(***************************************************************************)
EXTENDS C1Options_Complex_Pitch_v2_1_18

AuctionCancelMessageCapture ==
    << 48, 0, 2, 33, 175, 50, 152, 0, 14, 174, 144, 224, 200, 57, 116, 22,
       177, 208, 46, 213, 152, 60, 26, 34, 144, 224, 200, 57, 115, 22, 177, 208,
       46, 213, 152, 60, 66, 1, 0, 84, 48, 50, 75, 72, 97, 68, 2, 1 >>

AuctionNotificationMessageCapture ==
    << 55, 0, 1, 33, 145, 218, 152, 0, 47, 173, 8, 206, 48, 58, 84, 48,
       50, 75, 69, 67, 242, 234, 29, 209, 46, 213, 152, 60, 67, 66, 0, 0,
       0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 78, 32, 32, 32, 32, 8,
       152, 203, 117, 32, 32, 32, 32 >>

AuctionUpdateMessageCapture ==
    << 72, 0, 1, 33, 193, 231, 6, 0, 64, 209, 104, 93, 241, 32, 84, 48,
       50, 54, 113, 76, 32, 32, 71, 0, 0, 0, 0, 0, 0, 0, 0, 0,
       0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0,
       0, 0, 0, 0, 0, 0, 0, 32, 0, 0, 0, 0, 0, 0, 0, 0,
       0, 0, 0, 0, 0, 0, 0, 0 >>

ComplexInstrumentDefinitionExpandedMessageCapture ==
    << 59, 0, 1, 33, 0, 0, 0, 0, 51, 154, 0, 0, 0, 0, 84, 48,
       49, 117, 86, 106, 83, 80, 88, 32, 32, 32, 32, 32, 79, 32, 32, 32,
       2, 48, 50, 49, 70, 88, 122, 32, 32, 1, 0, 0, 0, 79, 48, 50,
       49, 70, 88, 118, 32, 32, 255, 255, 255, 255, 79 >>

DeleteOrderMessageCapture ==
    << 22, 0, 1, 33, 10, 25, 153, 0, 14, 41, 208, 247, 202, 43, 220, 139,
       126, 209, 46, 213, 152, 60 >>

HeartbeatCapture ==
    << 8, 0, 0, 1, 1, 0, 0, 0 >>

ModifyOrderShortMessageCapture ==
    << 27, 0, 1, 33, 228, 253, 152, 0, 19, 40, 184, 242, 119, 5, 129, 115,
       149, 211, 46, 157, 152, 60, 11, 0, 207, 169, 1 >>

OrderExecutedMessageCapture ==
    << 35, 0, 1, 33, 236, 52, 152, 0, 27, 35, 128, 58, 178, 26, 203, 182,
       173, 208, 46, 213, 152, 60, 1, 0, 0, 0, 220, 206, 20, 232, 90, 2,
       0, 0, 102 >>

SymbolMappingMessageCapture ==
    << 46, 0, 1, 33, 0, 0, 0, 0, 38, 46, 48, 50, 55, 119, 117, 69,
       83, 80, 88, 32, 32, 32, 50, 48, 48, 54, 49, 57, 80, 48, 48, 53,
       48, 48, 48, 48, 48, 78, 83, 80, 88, 32, 32, 32, 32, 32 >>

TimeMessageCapture ==
    << 28, 0, 2, 33, 38, 70, 142, 0, 6, 32, 177, 132, 0, 0, 14, 41,
       40, 110, 150, 25, 199, 82, 189, 207, 46, 213, 152, 60 >>

Captures == { AuctionCancelMessageCapture, AuctionNotificationMessageCapture, AuctionUpdateMessageCapture, ComplexInstrumentDefinitionExpandedMessageCapture, DeleteOrderMessageCapture, HeartbeatCapture, ModifyOrderShortMessageCapture, OrderExecutedMessageCapture, SymbolMappingMessageCapture, TimeMessageCapture }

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

AuctionCancelMessageCaptureHolds ==
    [ length |-> <<48, 0>>,
      unit |-> <<33>>,
      sequence |-> <<175, 50, 152, 0>>,
      message |-> << [ payload |-> [ tag |-> 174,
                                     body |-> [ timeOffset |-> <<144, 224, 200, 57>>, auctionId |-> <<116, 22, 177, 208, 46, 213, 152, 60>> ] ] ],
                     [ payload |-> [ tag |-> 34,
                                     body |-> [ timeOffset |-> <<144, 224, 200, 57>>,
                                                orderId |-> <<115, 22, 177, 208, 46, 213, 152, 60>>,
                                                sideIndicator |-> <<66>>,
                                                quantityShort |-> <<1, 0>>,
                                                complexInstrumentId |-> <<84, 48, 50, 75, 72, 97>>,
                                                priceShort |-> <<68, 2>>,
                                                padding |-> <<1>> ] ] ] >> ]

AuctionNotificationMessageCaptureHolds ==
    [ length |-> <<55, 0>>,
      unit |-> <<33>>,
      sequence |-> <<145, 218, 152, 0>>,
      message |-> << [ payload |-> [ tag |-> 173,
                                     body |-> [ timeOffset |-> <<8, 206, 48, 58>>,
                                                complexInstrumentId |-> <<84, 48, 50, 75, 69, 67>>,
                                                auctionId |-> <<242, 234, 29, 209, 46, 213, 152, 60>>,
                                                auctionType |-> <<67>>,
                                                sideIndicator |-> <<66>>,
                                                price |-> <<0, 0, 0, 0, 0, 0, 0, 0>>,
                                                quantity |-> <<1, 0, 0, 0>>,
                                                customerIndicator |-> <<78>>,
                                                participantId |-> <<32, 32, 32, 32>>,
                                                auctionEndOffset |-> <<8, 152, 203, 117>>,
                                                clientId |-> <<32, 32, 32, 32>> ] ] ] >> ]

AuctionUpdateMessageCaptureHolds ==
    [ length |-> <<72, 0>>,
      unit |-> <<33>>,
      sequence |-> <<193, 231, 6, 0>>,
      message |-> << [ payload |-> [ tag |-> 209,
                                     body |-> [ timeOffset |-> <<104, 93, 241, 32>>,
                                                complexInstrumentId8 |-> <<84, 48, 50, 54, 113, 76, 32, 32>>,
                                                auctionOpeningType |-> <<71>>,
                                                referencePrice |-> <<0, 0, 0, 0, 0, 0, 0, 0>>,
                                                buyContracts |-> <<0, 0, 0, 0>>,
                                                sellContracts |-> <<0, 0, 0, 0>>,
                                                indicativePrice |-> <<0, 0, 0, 0, 0, 0, 0, 0>>,
                                                auctionOnlyPrice |-> <<0, 0, 0, 0, 0, 0, 0, 0>>,
                                                openingCondition |-> <<32>>,
                                                compositeMarketBidPrice |-> <<0, 0, 0, 0, 0, 0, 0, 0>>,
                                                compositeMarketOfferPrice |-> <<0, 0, 0, 0, 0, 0, 0, 0>> ] ] ] >> ]

ComplexInstrumentDefinitionExpandedMessageCaptureHolds ==
    [ length |-> <<59, 0>>,
      unit |-> <<33>>,
      sequence |-> <<0, 0, 0, 0>>,
      message |-> << [ payload |-> [ tag |-> 154,
                                     body |-> [ timeOffset |-> <<0, 0, 0, 0>>,
                                                complexInstrumentId |-> <<84, 48, 49, 117, 86, 106>>,
                                                complexInstrumentUnderlying |-> <<83, 80, 88, 32, 32, 32, 32, 32>>,
                                                complexInstrumentType |-> <<79, 32, 32, 32>>,
                                                complexInstrumentLeg |-> << [ legSymbol |-> <<48, 50, 49, 70, 88, 122, 32, 32>>,
                                                                              legRatio |-> <<1, 0, 0, 0>>,
                                                                              legSecurityType |-> <<79>> ],
                                                                            [ legSymbol |-> <<48, 50, 49, 70, 88, 118, 32, 32>>,
                                                                              legRatio |-> <<255, 255, 255, 255>>,
                                                                              legSecurityType |-> <<79>> ] >> ] ] ] >> ]

DeleteOrderMessageCaptureHolds ==
    [ length |-> <<22, 0>>,
      unit |-> <<33>>,
      sequence |-> <<10, 25, 153, 0>>,
      message |-> << [ payload |-> [ tag |-> 41,
                                     body |-> [ timeOffset |-> <<208, 247, 202, 43>>, orderId |-> <<220, 139, 126, 209, 46, 213, 152, 60>> ] ] ] >> ]

HeartbeatCaptureHolds ==
    [ length |-> <<8, 0>>, unit |-> <<1>>, sequence |-> <<1, 0, 0, 0>>, message |-> << >> ]

ModifyOrderShortMessageCaptureHolds ==
    [ length |-> <<27, 0>>,
      unit |-> <<33>>,
      sequence |-> <<228, 253, 152, 0>>,
      message |-> << [ payload |-> [ tag |-> 40,
                                     body |-> [ timeOffset |-> <<184, 242, 119, 5>>,
                                                orderId |-> <<129, 115, 149, 211, 46, 157, 152, 60>>,
                                                quantityShort |-> <<11, 0>>,
                                                priceShort |-> <<207, 169>>,
                                                padding |-> <<1>> ] ] ] >> ]

OrderExecutedMessageCaptureHolds ==
    [ length |-> <<35, 0>>,
      unit |-> <<33>>,
      sequence |-> <<236, 52, 152, 0>>,
      message |-> << [ payload |-> [ tag |-> 35,
                                     body |-> [ timeOffset |-> <<128, 58, 178, 26>>,
                                                orderId |-> <<203, 182, 173, 208, 46, 213, 152, 60>>,
                                                executedQuantity |-> <<1, 0, 0, 0>>,
                                                executionId |-> <<220, 206, 20, 232, 90, 2, 0, 0>>,
                                                tradeCondition |-> <<102>> ] ] ] >> ]

SymbolMappingMessageCaptureHolds ==
    [ length |-> <<46, 0>>,
      unit |-> <<33>>,
      sequence |-> <<0, 0, 0, 0>>,
      message |-> << [ payload |-> [ tag |-> 46,
                                     body |-> [ feedSymbol |-> <<48, 50, 55, 119, 117, 69>>,
                                                osiSymbol |-> <<83, 80, 88, 32, 32, 32, 50, 48, 48, 54, 49, 57, 80, 48, 48, 53, 48, 48, 48, 48, 48>>,
                                                symbolCondition |-> <<78>>,
                                                underlying |-> <<83, 80, 88, 32, 32, 32, 32, 32>> ] ] ] >> ]

TimeMessageCaptureHolds ==
    [ length |-> <<28, 0>>,
      unit |-> <<33>>,
      sequence |-> <<38, 70, 142, 0>>,
      message |-> << [ payload |-> [ tag |-> 32, body |-> [ time |-> <<177, 132, 0, 0>> ] ] ],
                     [ payload |-> [ tag |-> 41,
                                     body |-> [ timeOffset |-> <<40, 110, 150, 25>>, orderId |-> <<199, 82, 189, 207, 46, 213, 152, 60>> ] ] ] >> ]

(* Every recorded packet holds what the model's parser reads from it, apart from this module *)
CapturesHoldValues ==
    /\ DecodePacket(AuctionCancelMessageCapture).value = AuctionCancelMessageCaptureHolds
    /\ DecodePacket(AuctionNotificationMessageCapture).value = AuctionNotificationMessageCaptureHolds
    /\ DecodePacket(AuctionUpdateMessageCapture).value = AuctionUpdateMessageCaptureHolds
    /\ DecodePacket(ComplexInstrumentDefinitionExpandedMessageCapture).value = ComplexInstrumentDefinitionExpandedMessageCaptureHolds
    /\ DecodePacket(DeleteOrderMessageCapture).value = DeleteOrderMessageCaptureHolds
    /\ DecodePacket(HeartbeatCapture).value = HeartbeatCaptureHolds
    /\ DecodePacket(ModifyOrderShortMessageCapture).value = ModifyOrderShortMessageCaptureHolds
    /\ DecodePacket(OrderExecutedMessageCapture).value = OrderExecutedMessageCaptureHolds
    /\ DecodePacket(SymbolMappingMessageCapture).value = SymbolMappingMessageCaptureHolds
    /\ DecodePacket(TimeMessageCapture).value = TimeMessageCaptureHolds

=============================================================================

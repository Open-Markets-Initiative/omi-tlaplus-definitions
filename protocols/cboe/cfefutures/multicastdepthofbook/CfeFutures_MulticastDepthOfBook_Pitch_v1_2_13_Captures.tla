------ MODULE CfeFutures_MulticastDepthOfBook_Pitch_v1_2_13_Captures -------
(***************************************************************************)
(* Recorded Chicago Board Options Exchange Futures Multicast Depth Of Book *)
(* v1.2.13 packets, as the bytes they were captured as. Each one decodes,  *)
(* consumes the whole packet, encodes back to exactly the bytes it was     *)
(* read from, and holds the values another reader of the same model takes  *)
(* from those bytes.                                                       *)
(***************************************************************************)
EXTENDS CfeFutures_MulticastDepthOfBook_Pitch_v1_2_13

AddOrderShortMessageCapture ==
    << 33, 0, 1, 1, 36, 121, 6, 0, 25, 34, 160, 108, 166, 1, 59, 152,
       89, 7, 126, 222, 67, 2, 66, 8, 0, 48, 48, 48, 102, 82, 57, 138,
       7 >>

DeleteOrderMessageCapture ==
    << 22, 0, 1, 1, 31, 121, 6, 0, 14, 41, 80, 59, 100, 1, 57, 152,
       89, 7, 126, 222, 67, 2 >>

FuturesInstrumentDefinitionMessageCapture ==
    << 73, 0, 1, 1, 0, 0, 0, 0, 65, 187, 136, 167, 152, 40, 48, 48,
       48, 105, 113, 117, 95, 100, 180, 104, 86, 88, 32, 32, 32, 32, 0, 23,
       1, 53, 1, 232, 3, 65, 100, 0, 0, 0, 0, 0, 0, 0, 2, 45,
       0, 0, 0, 0, 0, 255, 255, 255, 255, 48, 48, 48, 105, 113, 108, 1,
       0, 0, 0, 48, 48, 48, 105, 76, 122 >>

FuturesVarianceSymbolMappingMessageCapture ==
    << 48, 0, 1, 2, 0, 0, 0, 0, 40, 250, 104, 172, 207, 32, 95, 100,
       180, 104, 48, 48, 48, 103, 101, 105, 86, 65, 32, 32, 32, 32, 50, 53,
       48, 57, 49, 57, 191, 55, 50, 216, 17, 220, 0, 0, 124, 0, 111, 0 >>

ModifyOrderShortMessageCapture ==
    << 26, 0, 1, 1, 32, 121, 6, 0, 18, 40, 136, 53, 155, 1, 13, 96,
       89, 7, 126, 222, 67, 2, 5, 0, 169, 6 >>

OrderExecutedMessageCapture ==
    << 35, 0, 1, 1, 226, 121, 6, 0, 27, 35, 168, 253, 198, 46, 101, 151,
       89, 7, 126, 222, 67, 2, 2, 0, 0, 0, 128, 139, 33, 22, 163, 2,
       0, 0, 32 >>

ReduceSizeShortMessageCapture ==
    << 24, 0, 1, 1, 164, 121, 6, 0, 16, 38, 176, 155, 103, 46, 151, 150,
       89, 7, 126, 222, 67, 2, 1, 0 >>

TimeMessageCapture ==
    << 43, 0, 2, 1, 29, 121, 6, 0, 10, 32, 136, 119, 0, 0, 216, 159,
       181, 104, 25, 34, 24, 247, 98, 1, 58, 152, 89, 7, 126, 222, 67, 2,
       83, 14, 0, 48, 48, 48, 102, 82, 57, 143, 7 >>

TradeShortMessageCapture ==
    << 103, 0, 3, 1, 19, 122, 6, 0, 34, 43, 56, 143, 151, 25, 156, 152,
       89, 7, 126, 222, 67, 2, 66, 1, 0, 48, 48, 48, 101, 115, 48, 164,
       6, 129, 139, 33, 22, 163, 2, 0, 0, 83, 34, 43, 56, 143, 151, 25,
       156, 152, 89, 7, 126, 222, 67, 2, 66, 1, 0, 48, 48, 48, 102, 82,
       57, 141, 7, 130, 139, 33, 22, 163, 2, 0, 0, 83, 27, 35, 56, 143,
       151, 25, 23, 144, 89, 7, 126, 222, 67, 2, 1, 0, 0, 0, 131, 139,
       33, 22, 163, 2, 0, 0, 32 >>

TransactionBeginMessageCapture ==
    << 68, 0, 3, 1, 248, 144, 6, 0, 6, 188, 64, 182, 208, 41, 27, 35,
       64, 182, 208, 41, 62, 154, 89, 7, 126, 222, 67, 2, 7, 0, 0, 0,
       196, 140, 33, 22, 163, 2, 0, 0, 32, 27, 35, 64, 182, 208, 41, 78,
       154, 89, 7, 126, 222, 67, 2, 1, 0, 0, 0, 197, 140, 33, 22, 163,
       2, 0, 0, 32 >>

TransactionEndMessageCapture ==
    << 14, 0, 1, 1, 246, 123, 6, 0, 6, 189, 168, 109, 33, 15 >>

Captures == { AddOrderShortMessageCapture, DeleteOrderMessageCapture, FuturesInstrumentDefinitionMessageCapture, FuturesVarianceSymbolMappingMessageCapture, ModifyOrderShortMessageCapture, OrderExecutedMessageCapture, ReduceSizeShortMessageCapture, TimeMessageCapture, TradeShortMessageCapture, TransactionBeginMessageCapture, TransactionEndMessageCapture }

(* Every recorded packet reads, reads whole, and writes back unchanged *)
CapturesRoundTrip ==
    \A bytes \in Captures :
        LET read == DecodePacket(bytes)
        IN  /\ read.ok
            /\ read.rest = << >>
            /\ EncodePacket(read.value) = bytes

(* Every recorded packet is bytes *)
CapturesAreBytes == \A bytes \in Captures : \A i \in 1 .. Len(bytes) : bytes[i] \in Byte

AddOrderShortMessageCaptureHolds ==
    [ length |-> <<33, 0>>,
      unit |-> <<1>>,
      sequence |-> <<36, 121, 6, 0>>,
      message |-> << [ payload |-> [ tag |-> 34,
                                     body |-> [ timeOffset |-> <<160, 108, 166, 1>>,
                                                orderId |-> <<59, 152, 89, 7, 126, 222, 67, 2>>,
                                                sideIndicator |-> <<66>>,
                                                quantityShort |-> <<8, 0>>,
                                                symbol |-> <<48, 48, 48, 102, 82, 57>>,
                                                priceShort |-> <<138, 7>> ] ] ] >> ]

DeleteOrderMessageCaptureHolds ==
    [ length |-> <<22, 0>>,
      unit |-> <<1>>,
      sequence |-> <<31, 121, 6, 0>>,
      message |-> << [ payload |-> [ tag |-> 41,
                                     body |-> [ timeOffset |-> <<80, 59, 100, 1>>, orderId |-> <<57, 152, 89, 7, 126, 222, 67, 2>> ] ] ] >> ]

FuturesInstrumentDefinitionMessageCaptureHolds ==
    [ length |-> <<73, 0>>,
      unit |-> <<1>>,
      sequence |-> <<0, 0, 0, 0>>,
      message |-> << [ payload |-> [ tag |-> 187,
                                     body |-> [ timeOffset |-> <<136, 167, 152, 40>>,
                                                symbol |-> <<48, 48, 48, 105, 113, 117>>,
                                                unitTimestamp |-> <<95, 100, 180, 104>>,
                                                reportSymbol |-> <<86, 88, 32, 32, 32, 32>>,
                                                futuresFlags |-> <<0>>,
                                                expirationDate |-> <<23, 1, 53, 1>>,
                                                contractSize |-> <<232, 3>>,
                                                listingState |-> <<65>>,
                                                priceIncrement |-> <<100, 0, 0, 0, 0, 0, 0, 0>>,
                                                legOffset |-> <<45>>,
                                                reserved1 |-> <<0>>,
                                                contractDate |-> <<0, 0, 0, 0>>,
                                                futureLeg |-> << [ legRatio |-> <<255, 255, 255, 255>>, legSymbol |-> <<48, 48, 48, 105, 113, 108>> ],
                                                                 [ legRatio |-> <<1, 0, 0, 0>>, legSymbol |-> <<48, 48, 48, 105, 76, 122>> ] >> ] ] ] >> ]

FuturesVarianceSymbolMappingMessageCaptureHolds ==
    [ length |-> <<48, 0>>,
      unit |-> <<2>>,
      sequence |-> <<0, 0, 0, 0>>,
      message |-> << [ payload |-> [ tag |-> 250,
                                     body |-> [ timeOffset |-> <<104, 172, 207, 32>>,
                                                unitTimestamp |-> <<95, 100, 180, 104>>,
                                                feedSymbol |-> <<48, 48, 48, 103, 101, 105>>,
                                                futuresSymbol |-> <<86, 65, 32, 32, 32, 32, 50, 53, 48, 57, 49, 57>>,
                                                accruedDayVariance |-> <<191, 55, 50, 216, 17, 220, 0, 0>>,
                                                numFinalReturns |-> <<124, 0>>,
                                                numElapsedReturns |-> <<111, 0>> ] ] ] >> ]

ModifyOrderShortMessageCaptureHolds ==
    [ length |-> <<26, 0>>,
      unit |-> <<1>>,
      sequence |-> <<32, 121, 6, 0>>,
      message |-> << [ payload |-> [ tag |-> 40,
                                     body |-> [ timeOffset |-> <<136, 53, 155, 1>>,
                                                orderId |-> <<13, 96, 89, 7, 126, 222, 67, 2>>,
                                                quantityShort |-> <<5, 0>>,
                                                priceShort |-> <<169, 6>> ] ] ] >> ]

OrderExecutedMessageCaptureHolds ==
    [ length |-> <<35, 0>>,
      unit |-> <<1>>,
      sequence |-> <<226, 121, 6, 0>>,
      message |-> << [ payload |-> [ tag |-> 35,
                                     body |-> [ timeOffset |-> <<168, 253, 198, 46>>,
                                                orderId |-> <<101, 151, 89, 7, 126, 222, 67, 2>>,
                                                executedQuantity |-> <<2, 0, 0, 0>>,
                                                executionId |-> <<128, 139, 33, 22, 163, 2, 0, 0>>,
                                                tradeCondition |-> <<32>> ] ] ] >> ]

ReduceSizeShortMessageCaptureHolds ==
    [ length |-> <<24, 0>>,
      unit |-> <<1>>,
      sequence |-> <<164, 121, 6, 0>>,
      message |-> << [ payload |-> [ tag |-> 38,
                                     body |-> [ timeOffset |-> <<176, 155, 103, 46>>,
                                                orderId |-> <<151, 150, 89, 7, 126, 222, 67, 2>>,
                                                canceledQuantityShort |-> <<1, 0>> ] ] ] >> ]

TimeMessageCaptureHolds ==
    [ length |-> <<43, 0>>,
      unit |-> <<1>>,
      sequence |-> <<29, 121, 6, 0>>,
      message |-> << [ payload |-> [ tag |-> 32,
                                     body |-> [ timeReference |-> <<136, 119, 0, 0>>, epochTime |-> <<216, 159, 181, 104>> ] ] ],
                     [ payload |-> [ tag |-> 34,
                                     body |-> [ timeOffset |-> <<24, 247, 98, 1>>,
                                                orderId |-> <<58, 152, 89, 7, 126, 222, 67, 2>>,
                                                sideIndicator |-> <<83>>,
                                                quantityShort |-> <<14, 0>>,
                                                symbol |-> <<48, 48, 48, 102, 82, 57>>,
                                                priceShort |-> <<143, 7>> ] ] ] >> ]

TradeShortMessageCaptureHolds ==
    [ length |-> <<103, 0>>,
      unit |-> <<1>>,
      sequence |-> <<19, 122, 6, 0>>,
      message |-> << [ payload |-> [ tag |-> 43,
                                     body |-> [ timeOffset |-> <<56, 143, 151, 25>>,
                                                orderId |-> <<156, 152, 89, 7, 126, 222, 67, 2>>,
                                                sideIndicator |-> <<66>>,
                                                quantityShort |-> <<1, 0>>,
                                                symbol |-> <<48, 48, 48, 101, 115, 48>>,
                                                priceShort |-> <<164, 6>>,
                                                executionId |-> <<129, 139, 33, 22, 163, 2, 0, 0>>,
                                                tradeCondition |-> <<83>> ] ] ],
                     [ payload |-> [ tag |-> 43,
                                     body |-> [ timeOffset |-> <<56, 143, 151, 25>>,
                                                orderId |-> <<156, 152, 89, 7, 126, 222, 67, 2>>,
                                                sideIndicator |-> <<66>>,
                                                quantityShort |-> <<1, 0>>,
                                                symbol |-> <<48, 48, 48, 102, 82, 57>>,
                                                priceShort |-> <<141, 7>>,
                                                executionId |-> <<130, 139, 33, 22, 163, 2, 0, 0>>,
                                                tradeCondition |-> <<83>> ] ] ],
                     [ payload |-> [ tag |-> 35,
                                     body |-> [ timeOffset |-> <<56, 143, 151, 25>>,
                                                orderId |-> <<23, 144, 89, 7, 126, 222, 67, 2>>,
                                                executedQuantity |-> <<1, 0, 0, 0>>,
                                                executionId |-> <<131, 139, 33, 22, 163, 2, 0, 0>>,
                                                tradeCondition |-> <<32>> ] ] ] >> ]

TransactionBeginMessageCaptureHolds ==
    [ length |-> <<68, 0>>,
      unit |-> <<1>>,
      sequence |-> <<248, 144, 6, 0>>,
      message |-> << [ payload |-> [ tag |-> 188, body |-> [ timeOffset |-> <<64, 182, 208, 41>> ] ] ],
                     [ payload |-> [ tag |-> 35,
                                     body |-> [ timeOffset |-> <<64, 182, 208, 41>>,
                                                orderId |-> <<62, 154, 89, 7, 126, 222, 67, 2>>,
                                                executedQuantity |-> <<7, 0, 0, 0>>,
                                                executionId |-> <<196, 140, 33, 22, 163, 2, 0, 0>>,
                                                tradeCondition |-> <<32>> ] ] ],
                     [ payload |-> [ tag |-> 35,
                                     body |-> [ timeOffset |-> <<64, 182, 208, 41>>,
                                                orderId |-> <<78, 154, 89, 7, 126, 222, 67, 2>>,
                                                executedQuantity |-> <<1, 0, 0, 0>>,
                                                executionId |-> <<197, 140, 33, 22, 163, 2, 0, 0>>,
                                                tradeCondition |-> <<32>> ] ] ] >> ]

TransactionEndMessageCaptureHolds ==
    [ length |-> <<14, 0>>,
      unit |-> <<1>>,
      sequence |-> <<246, 123, 6, 0>>,
      message |-> << [ payload |-> [ tag |-> 189, body |-> [ timeOffset |-> <<168, 109, 33, 15>> ] ] ] >> ]

(* Every recorded packet holds what the model's parser reads from it, apart from this module *)
CapturesHoldValues ==
    /\ DecodePacket(AddOrderShortMessageCapture).value = AddOrderShortMessageCaptureHolds
    /\ DecodePacket(DeleteOrderMessageCapture).value = DeleteOrderMessageCaptureHolds
    /\ DecodePacket(FuturesInstrumentDefinitionMessageCapture).value = FuturesInstrumentDefinitionMessageCaptureHolds
    /\ DecodePacket(FuturesVarianceSymbolMappingMessageCapture).value = FuturesVarianceSymbolMappingMessageCaptureHolds
    /\ DecodePacket(ModifyOrderShortMessageCapture).value = ModifyOrderShortMessageCaptureHolds
    /\ DecodePacket(OrderExecutedMessageCapture).value = OrderExecutedMessageCaptureHolds
    /\ DecodePacket(ReduceSizeShortMessageCapture).value = ReduceSizeShortMessageCaptureHolds
    /\ DecodePacket(TimeMessageCapture).value = TimeMessageCaptureHolds
    /\ DecodePacket(TradeShortMessageCapture).value = TradeShortMessageCaptureHolds
    /\ DecodePacket(TransactionBeginMessageCapture).value = TransactionBeginMessageCaptureHolds
    /\ DecodePacket(TransactionEndMessageCapture).value = TransactionEndMessageCaptureHolds

=============================================================================

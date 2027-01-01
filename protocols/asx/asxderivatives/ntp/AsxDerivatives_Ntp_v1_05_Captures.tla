----------------- MODULE AsxDerivatives_Ntp_v1_05_Captures -----------------
(***************************************************************************)
(* Recorded Australian Securities Exchange New Trading Platform v1.05      *)
(* packets, as the bytes they were captured as. Each one decodes, consumes *)
(* the whole packet, encodes back to exactly the bytes it was read from,   *)
(* and holds the values another reader of the same model takes from those  *)
(* bytes.                                                                  *)
(***************************************************************************)
EXTENDS AsxDerivatives_Ntp_v1_05

AddOrderMessageCapture ==
    << 49, 53, 54, 55, 51, 50, 54, 48, 51, 48, 0, 0, 0, 0, 0, 57,
       157, 26, 0, 1, 0, 40, 65, 28, 207, 183, 152, 70, 223, 0, 1, 231,
       169, 66, 91, 61, 140, 26, 62, 192, 64, 1, 0, 0, 0, 0, 0, 65,
       129, 104, 0, 0, 0, 1, 0, 0, 0, 1, 133, 10, 29, 192 >>

AnomalousOrderThresholdPublishMessageCapture ==
    << 49, 53, 54, 55, 51, 50, 54, 48, 51, 48, 0, 0, 0, 0, 0, 59,
       145, 149, 0, 1, 0, 59, 87, 1, 65, 38, 216, 70, 223, 0, 2, 117,
       235, 0, 0, 0, 1, 121, 198, 52, 128, 0, 0, 0, 1, 125, 43, 244,
       192, 0, 0, 0, 1, 118, 96, 116, 64, 0, 0, 0, 1, 121, 198, 52,
       128, 0, 0, 0, 1, 140, 155, 251, 128, 0, 0, 0, 1, 102, 240, 109,
       128 >>

AuctionOrderExecutedMessageCapture ==
    << 49, 53, 54, 55, 51, 50, 54, 48, 51, 48, 0, 0, 0, 0, 0, 53,
       252, 44, 0, 1, 0, 53, 67, 0, 0, 15, 160, 70, 223, 0, 2, 116,
       149, 66, 91, 61, 125, 127, 44, 64, 64, 1, 0, 0, 0, 19, 108, 91,
       61, 125, 210, 128, 0, 64, 12, 0, 0, 0, 1, 0, 0, 0, 0, 5,
       231, 195, 184, 91, 61, 107, 149, 35, 192, 64, 1 >>

CombinationOrderExecutedMessageCapture ==
    << 49, 53, 54, 55, 51, 50, 54, 48, 51, 48, 0, 0, 0, 0, 0, 56,
       65, 241, 0, 1, 0, 66, 101, 33, 127, 155, 120, 70, 223, 0, 0, 237,
       144, 83, 91, 61, 88, 214, 20, 128, 64, 5, 0, 0, 0, 0, 83, 91,
       61, 134, 251, 198, 128, 64, 3, 0, 0, 0, 10, 0, 0, 0, 0, 5,
       236, 68, 16, 0, 1, 44, 252, 66, 91, 61, 124, 232, 37, 0, 64, 1,
       91, 61, 134, 251, 198, 128, 64, 2 >>

CombinationSymbolDirectoryMessageCapture ==
    << 49, 53, 54, 55, 51, 50, 54, 48, 51, 48, 0, 0, 0, 0, 0, 53,
       2, 122, 0, 1, 0, 222, 77, 5, 244, 43, 128, 70, 223, 0, 1, 64,
       191, 66, 78, 85, 48, 66, 86, 85, 48, 49, 49, 32, 32, 32, 32, 32,
       32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32,
       32, 70, 117, 116, 117, 114, 101, 115, 32, 73, 110, 116, 101, 114, 45, 115,
       112, 114, 101, 97, 100, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32,
       32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32,
       32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 77, 67, 77,
       88, 88, 88, 2, 2, 0, 15, 66, 64, 0, 0, 39, 16, 2, 0, 1,
       62, 92, 66, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0,
       1, 64, 2, 83, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0,
       0, 0, 0, 0, 32, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0,
       0, 0, 0, 0, 0, 32, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0,
       0, 0, 0, 0, 0, 0, 32, 0, 0, 0, 0, 0, 0, 0, 0, 0,
       0, 0, 0, 0, 0, 0, 0, 32, 0, 0, 0, 0, 0, 0, 0, 0,
       0, 0, 0, 0 >>

CombinationTradeExecutedMessageCapture ==
    << 49, 53, 54, 55, 51, 50, 54, 48, 51, 48, 0, 0, 0, 0, 0, 54,
       96, 133, 0, 1, 0, 80, 112, 5, 249, 13, 128, 70, 223, 0, 0, 237,
       134, 82, 91, 61, 126, 216, 81, 0, 64, 3, 0, 0, 0, 1, 0, 0,
       0, 0, 5, 235, 206, 224, 0, 1, 44, 246, 83, 0, 0, 0, 0, 0,
       0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 32, 32, 32, 0, 1,
       44, 246, 66, 91, 61, 124, 234, 25, 0, 64, 1, 91, 61, 126, 216, 81,
       0, 64, 1, 32, 32, 32 >>

EquilibriumPriceMessageCapture ==
    << 49, 53, 54, 55, 51, 50, 54, 48, 51, 48, 0, 0, 0, 0, 0, 53,
       155, 15, 0, 1, 0, 43, 90, 0, 2, 7, 136, 70, 223, 0, 2, 100,
       164, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0,
       0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0,
       0 >>

FutureSymbolDirectoryMessageCapture ==
    << 49, 53, 54, 55, 51, 50, 54, 48, 51, 48, 0, 0, 0, 0, 0, 52,
       234, 22, 0, 1, 0, 180, 102, 5, 244, 43, 128, 70, 223, 0, 2, 126,
       210, 87, 75, 78, 48, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32,
       32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32,
       32, 87, 65, 32, 87, 104, 101, 97, 116, 32, 70, 117, 116, 117, 114, 101,
       115, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32,
       32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32,
       32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32,
       32, 32, 32, 32, 32, 32, 32, 32, 32, 88, 83, 70, 69, 32, 32, 87,
       75, 32, 32, 32, 32, 70, 67, 65, 80, 83, 79, 7, 228, 7, 2, 0,
       15, 66, 64, 0, 1, 134, 160, 95, 15, 11, 224, 0, 0, 0, 0, 18,
       15, 105, 192, 65, 85, 68, 0, 0, 0, 0, 1, 49, 45, 0, 0, 0,
       0, 0, 0, 0, 0, 0, 95, 16, 93, 96 >>

HeartbeatCapture ==
    << 49, 53, 54, 55, 51, 50, 54, 48, 51, 48, 0, 0, 0, 0, 0, 52,
       227, 233, 0, 0 >>

ImpliedOrderAddedMessageCapture ==
    << 49, 53, 54, 55, 51, 50, 54, 48, 51, 48, 0, 0, 0, 0, 0, 53,
       153, 26, 0, 1, 0, 40, 106, 0, 2, 7, 136, 70, 223, 0, 2, 69,
       77, 66, 91, 58, 250, 90, 121, 64, 65, 229, 0, 0, 0, 0, 0, 62,
       155, 43, 0, 0, 0, 50, 255, 255, 255, 255, 255, 149, 48, 64 >>

ImpliedOrderDeletedMessageCapture ==
    << 49, 53, 54, 55, 51, 50, 54, 48, 51, 48, 0, 0, 0, 0, 0, 54,
       82, 43, 0, 1, 0, 20, 107, 30, 218, 65, 32, 70, 223, 0, 2, 131,
       52, 66, 91, 58, 250, 90, 121, 64, 78, 128 >>

ImpliedOrderReplacedMessageCapture ==
    << 49, 53, 54, 55, 51, 50, 54, 48, 51, 48, 0, 0, 0, 0, 0, 57,
       157, 25, 0, 1, 0, 40, 108, 28, 207, 183, 152, 70, 223, 0, 1, 255,
       86, 66, 91, 58, 250, 90, 121, 64, 74, 37, 0, 0, 0, 0, 0, 65,
       128, 190, 0, 0, 0, 27, 0, 0, 0, 1, 131, 216, 240, 192 >>

OpenHighLowLastTradeAdjustmentMessageCapture ==
    << 49, 53, 54, 55, 51, 50, 54, 48, 51, 48, 0, 0, 0, 0, 0, 53,
       86, 144, 0, 1, 0, 55, 116, 7, 177, 131, 80, 70, 223, 0, 2, 55,
       34, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0,
       0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0,
       0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 >>

OptionsSymbolDirectoryMessageCapture ==
    << 49, 53, 54, 55, 51, 50, 54, 48, 51, 48, 0, 0, 0, 0, 0, 52,
       255, 218, 0, 1, 0, 220, 104, 5, 244, 43, 128, 70, 223, 0, 2, 51,
       226, 66, 83, 77, 48, 48, 48, 48, 56, 57, 48, 48, 67, 32, 32, 32,
       32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32,
       32, 83, 65, 32, 66, 97, 115, 101, 32, 76, 111, 97, 100, 32, 81, 117,
       97, 114, 116, 101, 114, 32, 79, 112, 116, 105, 111, 110, 115, 32, 32, 32,
       32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32,
       32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32,
       32, 32, 32, 32, 32, 32, 32, 32, 32, 88, 83, 70, 69, 32, 32, 66,
       83, 32, 32, 32, 32, 79, 67, 69, 70, 80, 83, 7, 228, 6, 67, 0,
       0, 0, 0, 5, 78, 8, 64, 0, 0, 227, 100, 2, 0, 15, 66, 64,
       0, 0, 39, 16, 2, 0, 15, 66, 64, 0, 15, 66, 64, 94, 249, 243,
       224, 0, 0, 0, 0, 0, 108, 8, 64, 0, 0, 0, 0, 1, 201, 195,
       128, 65, 85, 68, 0, 0, 0, 0, 130, 45, 50, 0, 0, 0, 0, 0,
       0, 0, 0, 0, 94, 253, 232, 96, 32, 32, 32, 32, 32, 32, 32, 32,
       32, 32 >>

OrderBookStateMessageCapture ==
    << 49, 53, 54, 55, 51, 50, 54, 48, 51, 48, 0, 0, 0, 0, 0, 53,
       147, 118, 0, 1, 0, 12, 79, 0, 2, 7, 136, 70, 223, 0, 2, 119,
       189, 79 >>

OrderDeletedMessageCapture ==
    << 49, 53, 54, 55, 51, 50, 54, 48, 51, 48, 0, 0, 0, 0, 0, 55,
       176, 35, 0, 1, 0, 20, 68, 39, 129, 118, 224, 70, 223, 0, 1, 231,
       169, 66, 91, 61, 132, 190, 175, 64, 64, 6 >>

OrderExecutedMessageCapture ==
    << 49, 53, 54, 55, 51, 50, 54, 48, 51, 48, 0, 0, 0, 0, 0, 53,
       223, 18, 0, 1, 0, 56, 69, 8, 159, 160, 88, 70, 223, 0, 1, 231,
       169, 66, 91, 61, 125, 16, 83, 128, 64, 1, 0, 0, 0, 0, 84, 91,
       61, 125, 94, 110, 0, 64, 1, 0, 0, 0, 1, 0, 0, 0, 1, 133,
       238, 255, 128, 0, 0, 0, 0, 0, 0, 0, 0, 32, 32, 32 >>

OrderVolumeCancelledMessageCapture ==
    << 49, 53, 54, 55, 51, 50, 54, 48, 51, 48, 0, 0, 0, 0, 0, 53,
       170, 222, 0, 1, 0, 24, 88, 5, 139, 142, 64, 70, 223, 0, 1, 231,
       169, 66, 91, 61, 111, 185, 35, 0, 64, 1, 0, 0, 0, 1 >>

SecondsMessageCapture ==
    << 49, 53, 54, 55, 51, 50, 54, 48, 51, 48, 0, 0, 0, 0, 0, 53,
       198, 220, 0, 2, 0, 5, 84, 93, 110, 17, 117, 0, 40, 65, 1, 73,
       49, 112, 70, 223, 0, 1, 44, 230, 83, 91, 61, 125, 12, 71, 64, 64,
       1, 0, 0, 0, 0, 0, 63, 50, 90, 0, 0, 0, 42, 255, 255, 255,
       255, 255, 254, 121, 96 >>

TextMessageCapture ==
    << 49, 53, 54, 55, 51, 50, 54, 48, 51, 48, 0, 0, 0, 0, 0, 53,
       64, 3, 0, 1, 0, 113, 120, 40, 120, 109, 136, 70, 223, 32, 32, 32,
       32, 32, 32, 69, 70, 80, 32, 82, 101, 103, 100, 32, 64, 32, 49, 54,
       58, 51, 48, 32, 53, 57, 57, 32, 88, 84, 85, 57, 32, 64, 32, 57,
       57, 46, 48, 56, 48, 48, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32,
       32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32,
       32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32,
       32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32,
       32, 32, 32, 32, 32, 32, 32 >>

TradeExecutedMessageCapture ==
    << 49, 53, 54, 55, 51, 50, 54, 48, 51, 48, 0, 0, 0, 0, 0, 57,
       179, 14, 0, 8, 0, 46, 80, 38, 218, 179, 120, 70, 223, 0, 2, 131,
       52, 83, 91, 61, 140, 46, 234, 192, 64, 1, 0, 0, 0, 2, 0, 0,
       0, 0, 0, 3, 130, 112, 91, 61, 140, 46, 234, 192, 64, 1, 32, 32,
       32, 32, 32, 32, 0, 56, 69, 38, 218, 179, 120, 70, 223, 0, 2, 90,
       121, 83, 91, 61, 140, 28, 89, 0, 64, 1, 0, 0, 0, 18, 83, 91,
       61, 140, 46, 234, 192, 64, 2, 0, 0, 0, 74, 0, 0, 0, 0, 5,
       235, 109, 56, 91, 61, 140, 46, 234, 192, 64, 1, 32, 32, 32, 0, 56,
       69, 38, 218, 179, 120, 70, 223, 0, 2, 90, 119, 66, 91, 61, 134, 12,
       250, 192, 64, 18, 0, 0, 0, 27, 83, 91, 61, 140, 46, 234, 192, 64,
       3, 0, 0, 0, 20, 0, 0, 0, 0, 5, 231, 234, 200, 91, 61, 140,
       46, 234, 192, 64, 1, 32, 32, 32, 0, 46, 80, 38, 218, 179, 120, 70,
       223, 0, 2, 131, 52, 83, 91, 61, 140, 46, 234, 192, 64, 4, 0, 0,
       0, 1, 0, 0, 0, 0, 0, 3, 130, 112, 91, 61, 140, 46, 234, 192,
       64, 4, 32, 32, 32, 32, 32, 32, 0, 56, 69, 38, 218, 179, 120, 70,
       223, 0, 2, 90, 121, 83, 91, 61, 140, 28, 89, 0, 64, 1, 0, 0,
       0, 0, 83, 91, 61, 140, 46, 234, 192, 64, 5, 0, 0, 0, 18, 0,
       0, 0, 0, 5, 235, 109, 56, 91, 61, 140, 46, 234, 192, 64, 4, 32,
       32, 32, 0, 56, 69, 38, 218, 179, 120, 70, 223, 0, 2, 90, 121, 83,
       91, 61, 140, 28, 90, 192, 64, 94, 0, 0, 0, 0, 83, 91, 61, 140,
       46, 234, 192, 64, 6, 0, 0, 0, 1, 0, 0, 0, 0, 5, 235, 109,
       56, 91, 61, 140, 46, 234, 192, 64, 4, 32, 32, 32, 0, 56, 69, 38,
       218, 179, 120, 70, 223, 0, 2, 90, 121, 83, 91, 61, 140, 28, 92, 64,
       64, 1, 0, 0, 0, 0, 83, 91, 61, 140, 46, 234, 192, 64, 7, 0,
       0, 0, 7, 0, 0, 0, 0, 5, 235, 109, 56, 91, 61, 140, 46, 234,
       192, 64, 4, 32, 32, 32, 0, 56, 69, 38, 218, 179, 120, 70, 223, 0,
       2, 90, 121, 83, 91, 61, 140, 28, 102, 128, 64, 2, 0, 0, 0, 0,
       83, 91, 61, 140, 46, 234, 192, 64, 8, 0, 0, 0, 4, 0, 0, 0,
       0, 5, 235, 109, 56, 91, 61, 140, 46, 234, 192, 64, 4, 32, 32, 32 >>

Captures == { AddOrderMessageCapture, AnomalousOrderThresholdPublishMessageCapture, AuctionOrderExecutedMessageCapture, CombinationOrderExecutedMessageCapture, CombinationSymbolDirectoryMessageCapture, CombinationTradeExecutedMessageCapture, EquilibriumPriceMessageCapture, FutureSymbolDirectoryMessageCapture, HeartbeatCapture, ImpliedOrderAddedMessageCapture, ImpliedOrderDeletedMessageCapture, ImpliedOrderReplacedMessageCapture, OpenHighLowLastTradeAdjustmentMessageCapture, OptionsSymbolDirectoryMessageCapture, OrderBookStateMessageCapture, OrderDeletedMessageCapture, OrderExecutedMessageCapture, OrderVolumeCancelledMessageCapture, SecondsMessageCapture, TextMessageCapture, TradeExecutedMessageCapture }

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
    [ session |-> <<49, 53, 54, 55, 51, 50, 54, 48, 51, 48>>,
      sequenceNumber |-> <<0, 0, 0, 0, 0, 57, 157, 26>>,
      message |-> << [ payload |-> [ tag |-> 65,
                                     body |-> [ nanoseconds |-> <<28, 207, 183, 152>>,
                                                tradeDate |-> <<70, 223>>,
                                                tradeableInstrumentId |-> <<0, 1, 231, 169>>,
                                                side |-> <<66>>,
                                                orderId |-> <<91, 61, 140, 26, 62, 192, 64, 1>>,
                                                orderBookPriority |-> <<0, 0, 0, 0, 0, 65, 129, 104>>,
                                                quantity |-> <<0, 0, 0, 1>>,
                                                price |-> <<0, 0, 0, 1, 133, 10, 29, 192>> ] ] ] >> ]

AnomalousOrderThresholdPublishMessageCaptureHolds ==
    [ session |-> <<49, 53, 54, 55, 51, 50, 54, 48, 51, 48>>,
      sequenceNumber |-> <<0, 0, 0, 0, 0, 59, 145, 149>>,
      message |-> << [ payload |-> [ tag |-> 87,
                                     body |-> [ nanoseconds |-> <<1, 65, 38, 216>>,
                                                tradeDate |-> <<70, 223>>,
                                                tradeableInstrumentId |-> <<0, 2, 117, 235>>,
                                                aotPrice |-> <<0, 0, 0, 1, 121, 198, 52, 128>>,
                                                aotUpperPrice |-> <<0, 0, 0, 1, 125, 43, 244, 192>>,
                                                aotLowerPrice |-> <<0, 0, 0, 1, 118, 96, 116, 64>>,
                                                etrPrice |-> <<0, 0, 0, 1, 121, 198, 52, 128>>,
                                                etrUpperPrice |-> <<0, 0, 0, 1, 140, 155, 251, 128>>,
                                                etrLowerPrice |-> <<0, 0, 0, 1, 102, 240, 109, 128>> ] ] ] >> ]

AuctionOrderExecutedMessageCaptureHolds ==
    [ session |-> <<49, 53, 54, 55, 51, 50, 54, 48, 51, 48>>,
      sequenceNumber |-> <<0, 0, 0, 0, 0, 53, 252, 44>>,
      message |-> << [ payload |-> [ tag |-> 67,
                                     body |-> [ nanoseconds |-> <<0, 0, 15, 160>>,
                                                tradeDate |-> <<70, 223>>,
                                                tradeableInstrumentId |-> <<0, 2, 116, 149>>,
                                                side |-> <<66>>,
                                                orderId |-> <<91, 61, 125, 127, 44, 64, 64, 1>>,
                                                quantityRemaining |-> <<0, 0, 0, 19>>,
                                                tradeType |-> <<108>>,
                                                tradeId |-> <<91, 61, 125, 210, 128, 0, 64, 12>>,
                                                executedQuantity |-> <<0, 0, 0, 1>>,
                                                tradePrice |-> <<0, 0, 0, 0, 5, 231, 195, 184>>,
                                                oppositeOrderId |-> <<91, 61, 107, 149, 35, 192, 64, 1>> ] ] ] >> ]

CombinationOrderExecutedMessageCaptureHolds ==
    [ session |-> <<49, 53, 54, 55, 51, 50, 54, 48, 51, 48>>,
      sequenceNumber |-> <<0, 0, 0, 0, 0, 56, 65, 241>>,
      message |-> << [ payload |-> [ tag |-> 101,
                                     body |-> [ nanoseconds |-> <<33, 127, 155, 120>>,
                                                tradeDate |-> <<70, 223>>,
                                                tradeableInstrumentId |-> <<0, 0, 237, 144>>,
                                                side |-> <<83>>,
                                                orderId |-> <<91, 61, 88, 214, 20, 128, 64, 5>>,
                                                quantityRemaining |-> <<0, 0, 0, 0>>,
                                                tradeType |-> <<83>>,
                                                tradeId |-> <<91, 61, 134, 251, 198, 128, 64, 3>>,
                                                executedQuantity |-> <<0, 0, 0, 10>>,
                                                tradePrice |-> <<0, 0, 0, 0, 5, 236, 68, 16>>,
                                                oppositeTradeableInstrumentId |-> <<0, 1, 44, 252>>,
                                                oppositeSide |-> <<66>>,
                                                oppositeOrderId |-> <<91, 61, 124, 232, 37, 0, 64, 1>>,
                                                combinationTradeId |-> <<91, 61, 134, 251, 198, 128, 64, 2>> ] ] ] >> ]

CombinationSymbolDirectoryMessageCaptureHolds ==
    [ session |-> <<49, 53, 54, 55, 51, 50, 54, 48, 51, 48>>,
      sequenceNumber |-> <<0, 0, 0, 0, 0, 53, 2, 122>>,
      message |-> << [ payload |-> [ tag |-> 77,
                                     body |-> [ nanoseconds |-> <<5, 244, 43, 128>>,
                                                tradeDate |-> <<70, 223>>,
                                                tradeableInstrumentId |-> <<0, 1, 64, 191>>,
                                                symbolName |-> <<66, 78, 85, 48, 66, 86, 85, 48, 49, 49, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32>>,
                                                longName |-> <<70, 117, 116, 117, 114, 101, 115, 32, 73, 110, 116, 101, 114, 45, 115, 112, 114, 101, 97, 100, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32>>,
                                                cfiCode |-> <<77, 67, 77, 88, 88, 88>>,
                                                priceMethod |-> <<2>>,
                                                priceDisplayDecimals |-> <<2>>,
                                                priceFractionalDenominator |-> <<0, 15, 66, 64>>,
                                                priceMinimumTick |-> <<0, 0, 39, 16>>,
                                                legs |-> 2,
                                                combinationLeg |-> << [ tradeableInstrumentIdLeg |-> <<0, 1, 62, 92>>,
                                                                        sideLeg |-> <<66>>,
                                                                        ratioLeg |-> <<0, 0, 0, 1>>,
                                                                        priceLeg |-> <<0, 0, 0, 0, 0, 0, 0, 0>> ],
                                                                      [ tradeableInstrumentIdLeg |-> <<0, 1, 64, 2>>,
                                                                        sideLeg |-> <<83>>,
                                                                        ratioLeg |-> <<0, 0, 0, 1>>,
                                                                        priceLeg |-> <<0, 0, 0, 0, 0, 0, 0, 0>> ],
                                                                      [ tradeableInstrumentIdLeg |-> <<0, 0, 0, 0>>,
                                                                        sideLeg |-> <<32>>,
                                                                        ratioLeg |-> <<0, 0, 0, 0>>,
                                                                        priceLeg |-> <<0, 0, 0, 0, 0, 0, 0, 0>> ],
                                                                      [ tradeableInstrumentIdLeg |-> <<0, 0, 0, 0>>,
                                                                        sideLeg |-> <<32>>,
                                                                        ratioLeg |-> <<0, 0, 0, 0>>,
                                                                        priceLeg |-> <<0, 0, 0, 0, 0, 0, 0, 0>> ],
                                                                      [ tradeableInstrumentIdLeg |-> <<0, 0, 0, 0>>,
                                                                        sideLeg |-> <<32>>,
                                                                        ratioLeg |-> <<0, 0, 0, 0>>,
                                                                        priceLeg |-> <<0, 0, 0, 0, 0, 0, 0, 0>> ],
                                                                      [ tradeableInstrumentIdLeg |-> <<0, 0, 0, 0>>,
                                                                        sideLeg |-> <<32>>,
                                                                        ratioLeg |-> <<0, 0, 0, 0>>,
                                                                        priceLeg |-> <<0, 0, 0, 0, 0, 0, 0, 0>> ] >> ] ] ] >> ]

CombinationTradeExecutedMessageCaptureHolds ==
    [ session |-> <<49, 53, 54, 55, 51, 50, 54, 48, 51, 48>>,
      sequenceNumber |-> <<0, 0, 0, 0, 0, 54, 96, 133>>,
      message |-> << [ payload |-> [ tag |-> 112,
                                     body |-> [ nanoseconds |-> <<5, 249, 13, 128>>,
                                                tradeDate |-> <<70, 223>>,
                                                tradeableInstrumentId |-> <<0, 0, 237, 134>>,
                                                tradeType |-> <<82>>,
                                                tradeId |-> <<91, 61, 126, 216, 81, 0, 64, 3>>,
                                                executedQuantity |-> <<0, 0, 0, 1>>,
                                                tradePrice |-> <<0, 0, 0, 0, 5, 235, 206, 224>>,
                                                buyerTradeableInstrumentId |-> <<0, 1, 44, 246>>,
                                                buyerSide |-> <<83>>,
                                                buyerOrderId |-> <<0, 0, 0, 0, 0, 0, 0, 0>>,
                                                buyerCombinationTradeId |-> <<0, 0, 0, 0, 0, 0, 0, 0>>,
                                                buyerParticipantId |-> <<32, 32, 32>>,
                                                sellerTradeableInstrumentId |-> <<0, 1, 44, 246>>,
                                                sellerSide |-> <<66>>,
                                                sellerOrderId |-> <<91, 61, 124, 234, 25, 0, 64, 1>>,
                                                sellerCombinationTradeId |-> <<91, 61, 126, 216, 81, 0, 64, 1>>,
                                                sellerParticipantId |-> <<32, 32, 32>> ] ] ] >> ]

EquilibriumPriceMessageCaptureHolds ==
    [ session |-> <<49, 53, 54, 55, 51, 50, 54, 48, 51, 48>>,
      sequenceNumber |-> <<0, 0, 0, 0, 0, 53, 155, 15>>,
      message |-> << [ payload |-> [ tag |-> 90,
                                     body |-> [ nanoseconds |-> <<0, 2, 7, 136>>,
                                                tradeDate |-> <<70, 223>>,
                                                tradeableInstrumentId |-> <<0, 2, 100, 164>>,
                                                equilibriumPrice |-> <<0, 0, 0, 0, 0, 0, 0, 0>>,
                                                matchedQuantity |-> <<0, 0, 0, 0, 0, 0, 0, 0>>,
                                                bidQuantity |-> <<0, 0, 0, 0, 0, 0, 0, 0>>,
                                                askQuantity |-> <<0, 0, 0, 0, 0, 0, 0, 0>> ] ] ] >> ]

FutureSymbolDirectoryMessageCaptureHolds ==
    [ session |-> <<49, 53, 54, 55, 51, 50, 54, 48, 51, 48>>,
      sequenceNumber |-> <<0, 0, 0, 0, 0, 52, 234, 22>>,
      message |-> << [ payload |-> [ tag |-> 102,
                                     body |-> [ nanoseconds |-> <<5, 244, 43, 128>>,
                                                tradeDate |-> <<70, 223>>,
                                                tradeableInstrumentId |-> <<0, 2, 126, 210>>,
                                                symbolName |-> <<87, 75, 78, 48, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32>>,
                                                longName |-> <<87, 65, 32, 87, 104, 101, 97, 116, 32, 70, 117, 116, 117, 114, 101, 115, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32>>,
                                                isin |-> <<32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32>>,
                                                exchange |-> <<88, 83, 70, 69, 32, 32>>,
                                                instrument |-> <<87, 75, 32, 32, 32, 32>>,
                                                cfiCode |-> <<70, 67, 65, 80, 83, 79>>,
                                                expiryYear |-> <<7, 228>>,
                                                expiryMonth |-> <<7>>,
                                                priceDisplayDecimals |-> <<2>>,
                                                priceFractionalDenominator |-> <<0, 15, 66, 64>>,
                                                priceMinimumTick |-> <<0, 1, 134, 160>>,
                                                lastTradingDate |-> <<95, 15, 11, 224>>,
                                                priorDaySettlement |-> <<0, 0, 0, 0, 18, 15, 105, 192>>,
                                                currency |-> <<65, 85, 68>>,
                                                lotSizeOrFaceValue |-> <<0, 0, 0, 0, 1, 49, 45, 0>>,
                                                maturityValue |-> <<0>>,
                                                couponRate |-> <<0, 0>>,
                                                paymentsPerYear |-> <<0>>,
                                                blockLotSize |-> <<0, 0, 0, 0>>,
                                                expiryDate |-> <<95, 16, 93, 96>> ] ] ] >> ]

HeartbeatCaptureHolds ==
    [ session |-> <<49, 53, 54, 55, 51, 50, 54, 48, 51, 48>>,
      sequenceNumber |-> <<0, 0, 0, 0, 0, 52, 227, 233>>,
      message |-> << >> ]

ImpliedOrderAddedMessageCaptureHolds ==
    [ session |-> <<49, 53, 54, 55, 51, 50, 54, 48, 51, 48>>,
      sequenceNumber |-> <<0, 0, 0, 0, 0, 53, 153, 26>>,
      message |-> << [ payload |-> [ tag |-> 106,
                                     body |-> [ nanoseconds |-> <<0, 2, 7, 136>>,
                                                tradeDate |-> <<70, 223>>,
                                                tradeableInstrumentId |-> <<0, 2, 69, 77>>,
                                                side |-> <<66>>,
                                                orderId |-> <<91, 58, 250, 90, 121, 64, 65, 229>>,
                                                orderBookPriority |-> <<0, 0, 0, 0, 0, 62, 155, 43>>,
                                                quantity |-> <<0, 0, 0, 50>>,
                                                price |-> <<255, 255, 255, 255, 255, 149, 48, 64>> ] ] ] >> ]

ImpliedOrderDeletedMessageCaptureHolds ==
    [ session |-> <<49, 53, 54, 55, 51, 50, 54, 48, 51, 48>>,
      sequenceNumber |-> <<0, 0, 0, 0, 0, 54, 82, 43>>,
      message |-> << [ payload |-> [ tag |-> 107,
                                     body |-> [ nanoseconds |-> <<30, 218, 65, 32>>,
                                                tradeDate |-> <<70, 223>>,
                                                tradeableInstrumentId |-> <<0, 2, 131, 52>>,
                                                side |-> <<66>>,
                                                orderId |-> <<91, 58, 250, 90, 121, 64, 78, 128>> ] ] ] >> ]

ImpliedOrderReplacedMessageCaptureHolds ==
    [ session |-> <<49, 53, 54, 55, 51, 50, 54, 48, 51, 48>>,
      sequenceNumber |-> <<0, 0, 0, 0, 0, 57, 157, 25>>,
      message |-> << [ payload |-> [ tag |-> 108,
                                     body |-> [ nanoseconds |-> <<28, 207, 183, 152>>,
                                                tradeDate |-> <<70, 223>>,
                                                tradeableInstrumentId |-> <<0, 1, 255, 86>>,
                                                side |-> <<66>>,
                                                orderId |-> <<91, 58, 250, 90, 121, 64, 74, 37>>,
                                                orderBookPriority |-> <<0, 0, 0, 0, 0, 65, 128, 190>>,
                                                quantity |-> <<0, 0, 0, 27>>,
                                                price |-> <<0, 0, 0, 1, 131, 216, 240, 192>> ] ] ] >> ]

OpenHighLowLastTradeAdjustmentMessageCaptureHolds ==
    [ session |-> <<49, 53, 54, 55, 51, 50, 54, 48, 51, 48>>,
      sequenceNumber |-> <<0, 0, 0, 0, 0, 53, 86, 144>>,
      message |-> << [ payload |-> [ tag |-> 116,
                                     body |-> [ nanoseconds |-> <<7, 177, 131, 80>>,
                                                tradeDate |-> <<70, 223>>,
                                                tradeableInstrumentId |-> <<0, 2, 55, 34>>,
                                                openingTrade |-> <<0, 0, 0, 0, 0, 0, 0, 0>>,
                                                highestTrade |-> <<0, 0, 0, 0, 0, 0, 0, 0>>,
                                                lowestTrade |-> <<0, 0, 0, 0, 0, 0, 0, 0>>,
                                                lastTrade |-> <<0, 0, 0, 0, 0, 0, 0, 0>>,
                                                lastVolume |-> <<0, 0, 0, 0>>,
                                                totalTradedVolume |-> <<0, 0, 0, 0, 0, 0, 0, 0>> ] ] ] >> ]

OptionsSymbolDirectoryMessageCaptureHolds ==
    [ session |-> <<49, 53, 54, 55, 51, 50, 54, 48, 51, 48>>,
      sequenceNumber |-> <<0, 0, 0, 0, 0, 52, 255, 218>>,
      message |-> << [ payload |-> [ tag |-> 104,
                                     body |-> [ nanoseconds |-> <<5, 244, 43, 128>>,
                                                tradeDate |-> <<70, 223>>,
                                                tradeableInstrumentId |-> <<0, 2, 51, 226>>,
                                                symbolName |-> <<66, 83, 77, 48, 48, 48, 48, 56, 57, 48, 48, 67, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32>>,
                                                longName |-> <<83, 65, 32, 66, 97, 115, 101, 32, 76, 111, 97, 100, 32, 81, 117, 97, 114, 116, 101, 114, 32, 79, 112, 116, 105, 111, 110, 115, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32>>,
                                                isin |-> <<32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32>>,
                                                exchange |-> <<88, 83, 70, 69, 32, 32>>,
                                                instrument |-> <<66, 83, 32, 32, 32, 32>>,
                                                cfiCode |-> <<79, 67, 69, 70, 80, 83>>,
                                                expiryYear |-> <<7, 228>>,
                                                expiryMonth |-> <<6>>,
                                                optionType |-> <<67>>,
                                                strike |-> <<0, 0, 0, 0, 5, 78, 8, 64>>,
                                                underlyingTradeableInstrumentId |-> <<0, 0, 227, 100>>,
                                                priceDisplayDecimals |-> <<2>>,
                                                priceFractionalDenominator |-> <<0, 15, 66, 64>>,
                                                priceMinimumTick |-> <<0, 0, 39, 16>>,
                                                strikePriceDecimalPosition |-> <<2>>,
                                                strikePriceFractionalDenominator |-> <<0, 15, 66, 64>>,
                                                strikePriceMinimumTick |-> <<0, 15, 66, 64>>,
                                                lastTradingDate |-> <<94, 249, 243, 224>>,
                                                priorDaySettlement |-> <<0, 0, 0, 0, 0, 108, 8, 64>>,
                                                volatility |-> <<0, 0, 0, 0, 1, 201, 195, 128>>,
                                                currency |-> <<65, 85, 68>>,
                                                lotSizeOrFaceValue |-> <<0, 0, 0, 0, 130, 45, 50, 0>>,
                                                maturityValue |-> <<0>>,
                                                couponRate |-> <<0, 0>>,
                                                paymentsPerYear |-> <<0>>,
                                                blockLotSize |-> <<0, 0, 0, 0>>,
                                                expiryDate |-> <<94, 253, 232, 96>>,
                                                basisOfQuotation |-> <<32, 32, 32, 32, 32, 32, 32, 32, 32, 32>> ] ] ] >> ]

OrderBookStateMessageCaptureHolds ==
    [ session |-> <<49, 53, 54, 55, 51, 50, 54, 48, 51, 48>>,
      sequenceNumber |-> <<0, 0, 0, 0, 0, 53, 147, 118>>,
      message |-> << [ payload |-> [ tag |-> 79,
                                     body |-> [ nanoseconds |-> <<0, 2, 7, 136>>,
                                                tradeDate |-> <<70, 223>>,
                                                tradeableInstrumentId |-> <<0, 2, 119, 189>>,
                                                sessionState |-> <<79>> ] ] ] >> ]

OrderDeletedMessageCaptureHolds ==
    [ session |-> <<49, 53, 54, 55, 51, 50, 54, 48, 51, 48>>,
      sequenceNumber |-> <<0, 0, 0, 0, 0, 55, 176, 35>>,
      message |-> << [ payload |-> [ tag |-> 68,
                                     body |-> [ nanoseconds |-> <<39, 129, 118, 224>>,
                                                tradeDate |-> <<70, 223>>,
                                                tradeableInstrumentId |-> <<0, 1, 231, 169>>,
                                                side |-> <<66>>,
                                                orderId |-> <<91, 61, 132, 190, 175, 64, 64, 6>> ] ] ] >> ]

OrderExecutedMessageCaptureHolds ==
    [ session |-> <<49, 53, 54, 55, 51, 50, 54, 48, 51, 48>>,
      sequenceNumber |-> <<0, 0, 0, 0, 0, 53, 223, 18>>,
      message |-> << [ payload |-> [ tag |-> 69,
                                     body |-> [ nanoseconds |-> <<8, 159, 160, 88>>,
                                                tradeDate |-> <<70, 223>>,
                                                tradeableInstrumentId |-> <<0, 1, 231, 169>>,
                                                side |-> <<66>>,
                                                orderId |-> <<91, 61, 125, 16, 83, 128, 64, 1>>,
                                                quantityRemaining |-> <<0, 0, 0, 0>>,
                                                tradeType |-> <<84>>,
                                                tradeId |-> <<91, 61, 125, 94, 110, 0, 64, 1>>,
                                                executedQuantity |-> <<0, 0, 0, 1>>,
                                                tradePrice |-> <<0, 0, 0, 1, 133, 238, 255, 128>>,
                                                combinationTradeId |-> <<0, 0, 0, 0, 0, 0, 0, 0>>,
                                                counterPartyId |-> <<32, 32, 32>> ] ] ] >> ]

OrderVolumeCancelledMessageCaptureHolds ==
    [ session |-> <<49, 53, 54, 55, 51, 50, 54, 48, 51, 48>>,
      sequenceNumber |-> <<0, 0, 0, 0, 0, 53, 170, 222>>,
      message |-> << [ payload |-> [ tag |-> 88,
                                     body |-> [ nanoseconds |-> <<5, 139, 142, 64>>,
                                                tradeDate |-> <<70, 223>>,
                                                tradeableInstrumentId |-> <<0, 1, 231, 169>>,
                                                side |-> <<66>>,
                                                orderId |-> <<91, 61, 111, 185, 35, 0, 64, 1>>,
                                                quantity |-> <<0, 0, 0, 1>> ] ] ] >> ]

SecondsMessageCaptureHolds ==
    [ session |-> <<49, 53, 54, 55, 51, 50, 54, 48, 51, 48>>,
      sequenceNumber |-> <<0, 0, 0, 0, 0, 53, 198, 220>>,
      message |-> << [ payload |-> [ tag |-> 84, body |-> [ second |-> <<93, 110, 17, 117>> ] ] ],
                     [ payload |-> [ tag |-> 65,
                                     body |-> [ nanoseconds |-> <<1, 73, 49, 112>>,
                                                tradeDate |-> <<70, 223>>,
                                                tradeableInstrumentId |-> <<0, 1, 44, 230>>,
                                                side |-> <<83>>,
                                                orderId |-> <<91, 61, 125, 12, 71, 64, 64, 1>>,
                                                orderBookPriority |-> <<0, 0, 0, 0, 0, 63, 50, 90>>,
                                                quantity |-> <<0, 0, 0, 42>>,
                                                price |-> <<255, 255, 255, 255, 255, 254, 121, 96>> ] ] ] >> ]

TextMessageCaptureHolds ==
    [ session |-> <<49, 53, 54, 55, 51, 50, 54, 48, 51, 48>>,
      sequenceNumber |-> <<0, 0, 0, 0, 0, 53, 64, 3>>,
      message |-> << [ payload |-> [ tag |-> 120,
                                     body |-> [ nanoseconds |-> <<40, 120, 109, 136>>,
                                                tradeDate |-> <<70, 223>>,
                                                sourceId |-> <<32, 32, 32, 32, 32, 32>>,
                                                text |-> <<69, 70, 80, 32, 82, 101, 103, 100, 32, 64, 32, 49, 54, 58, 51, 48, 32, 53, 57, 57, 32, 88, 84, 85, 57, 32, 64, 32, 57, 57, 46, 48, 56, 48, 48, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32>> ] ] ] >> ]

TradeExecutedMessageCaptureHolds ==
    [ session |-> <<49, 53, 54, 55, 51, 50, 54, 48, 51, 48>>,
      sequenceNumber |-> <<0, 0, 0, 0, 0, 57, 179, 14>>,
      message |-> << [ payload |-> [ tag |-> 80,
                                     body |-> [ nanoseconds |-> <<38, 218, 179, 120>>,
                                                tradeDate |-> <<70, 223>>,
                                                tradeableInstrumentId |-> <<0, 2, 131, 52>>,
                                                tradeType |-> <<83>>,
                                                tradeId |-> <<91, 61, 140, 46, 234, 192, 64, 1>>,
                                                executedQuantity |-> <<0, 0, 0, 2>>,
                                                tradePrice |-> <<0, 0, 0, 0, 0, 3, 130, 112>>,
                                                combinationTradeId |-> <<91, 61, 140, 46, 234, 192, 64, 1>>,
                                                participantIdBuyer |-> <<32, 32, 32>>,
                                                participantIdSeller |-> <<32, 32, 32>> ] ] ],
                     [ payload |-> [ tag |-> 69,
                                     body |-> [ nanoseconds |-> <<38, 218, 179, 120>>,
                                                tradeDate |-> <<70, 223>>,
                                                tradeableInstrumentId |-> <<0, 2, 90, 121>>,
                                                side |-> <<83>>,
                                                orderId |-> <<91, 61, 140, 28, 89, 0, 64, 1>>,
                                                quantityRemaining |-> <<0, 0, 0, 18>>,
                                                tradeType |-> <<83>>,
                                                tradeId |-> <<91, 61, 140, 46, 234, 192, 64, 2>>,
                                                executedQuantity |-> <<0, 0, 0, 74>>,
                                                tradePrice |-> <<0, 0, 0, 0, 5, 235, 109, 56>>,
                                                combinationTradeId |-> <<91, 61, 140, 46, 234, 192, 64, 1>>,
                                                counterPartyId |-> <<32, 32, 32>> ] ] ],
                     [ payload |-> [ tag |-> 69,
                                     body |-> [ nanoseconds |-> <<38, 218, 179, 120>>,
                                                tradeDate |-> <<70, 223>>,
                                                tradeableInstrumentId |-> <<0, 2, 90, 119>>,
                                                side |-> <<66>>,
                                                orderId |-> <<91, 61, 134, 12, 250, 192, 64, 18>>,
                                                quantityRemaining |-> <<0, 0, 0, 27>>,
                                                tradeType |-> <<83>>,
                                                tradeId |-> <<91, 61, 140, 46, 234, 192, 64, 3>>,
                                                executedQuantity |-> <<0, 0, 0, 20>>,
                                                tradePrice |-> <<0, 0, 0, 0, 5, 231, 234, 200>>,
                                                combinationTradeId |-> <<91, 61, 140, 46, 234, 192, 64, 1>>,
                                                counterPartyId |-> <<32, 32, 32>> ] ] ],
                     [ payload |-> [ tag |-> 80,
                                     body |-> [ nanoseconds |-> <<38, 218, 179, 120>>,
                                                tradeDate |-> <<70, 223>>,
                                                tradeableInstrumentId |-> <<0, 2, 131, 52>>,
                                                tradeType |-> <<83>>,
                                                tradeId |-> <<91, 61, 140, 46, 234, 192, 64, 4>>,
                                                executedQuantity |-> <<0, 0, 0, 1>>,
                                                tradePrice |-> <<0, 0, 0, 0, 0, 3, 130, 112>>,
                                                combinationTradeId |-> <<91, 61, 140, 46, 234, 192, 64, 4>>,
                                                participantIdBuyer |-> <<32, 32, 32>>,
                                                participantIdSeller |-> <<32, 32, 32>> ] ] ],
                     [ payload |-> [ tag |-> 69,
                                     body |-> [ nanoseconds |-> <<38, 218, 179, 120>>,
                                                tradeDate |-> <<70, 223>>,
                                                tradeableInstrumentId |-> <<0, 2, 90, 121>>,
                                                side |-> <<83>>,
                                                orderId |-> <<91, 61, 140, 28, 89, 0, 64, 1>>,
                                                quantityRemaining |-> <<0, 0, 0, 0>>,
                                                tradeType |-> <<83>>,
                                                tradeId |-> <<91, 61, 140, 46, 234, 192, 64, 5>>,
                                                executedQuantity |-> <<0, 0, 0, 18>>,
                                                tradePrice |-> <<0, 0, 0, 0, 5, 235, 109, 56>>,
                                                combinationTradeId |-> <<91, 61, 140, 46, 234, 192, 64, 4>>,
                                                counterPartyId |-> <<32, 32, 32>> ] ] ],
                     [ payload |-> [ tag |-> 69,
                                     body |-> [ nanoseconds |-> <<38, 218, 179, 120>>,
                                                tradeDate |-> <<70, 223>>,
                                                tradeableInstrumentId |-> <<0, 2, 90, 121>>,
                                                side |-> <<83>>,
                                                orderId |-> <<91, 61, 140, 28, 90, 192, 64, 94>>,
                                                quantityRemaining |-> <<0, 0, 0, 0>>,
                                                tradeType |-> <<83>>,
                                                tradeId |-> <<91, 61, 140, 46, 234, 192, 64, 6>>,
                                                executedQuantity |-> <<0, 0, 0, 1>>,
                                                tradePrice |-> <<0, 0, 0, 0, 5, 235, 109, 56>>,
                                                combinationTradeId |-> <<91, 61, 140, 46, 234, 192, 64, 4>>,
                                                counterPartyId |-> <<32, 32, 32>> ] ] ],
                     [ payload |-> [ tag |-> 69,
                                     body |-> [ nanoseconds |-> <<38, 218, 179, 120>>,
                                                tradeDate |-> <<70, 223>>,
                                                tradeableInstrumentId |-> <<0, 2, 90, 121>>,
                                                side |-> <<83>>,
                                                orderId |-> <<91, 61, 140, 28, 92, 64, 64, 1>>,
                                                quantityRemaining |-> <<0, 0, 0, 0>>,
                                                tradeType |-> <<83>>,
                                                tradeId |-> <<91, 61, 140, 46, 234, 192, 64, 7>>,
                                                executedQuantity |-> <<0, 0, 0, 7>>,
                                                tradePrice |-> <<0, 0, 0, 0, 5, 235, 109, 56>>,
                                                combinationTradeId |-> <<91, 61, 140, 46, 234, 192, 64, 4>>,
                                                counterPartyId |-> <<32, 32, 32>> ] ] ],
                     [ payload |-> [ tag |-> 69,
                                     body |-> [ nanoseconds |-> <<38, 218, 179, 120>>,
                                                tradeDate |-> <<70, 223>>,
                                                tradeableInstrumentId |-> <<0, 2, 90, 121>>,
                                                side |-> <<83>>,
                                                orderId |-> <<91, 61, 140, 28, 102, 128, 64, 2>>,
                                                quantityRemaining |-> <<0, 0, 0, 0>>,
                                                tradeType |-> <<83>>,
                                                tradeId |-> <<91, 61, 140, 46, 234, 192, 64, 8>>,
                                                executedQuantity |-> <<0, 0, 0, 4>>,
                                                tradePrice |-> <<0, 0, 0, 0, 5, 235, 109, 56>>,
                                                combinationTradeId |-> <<91, 61, 140, 46, 234, 192, 64, 4>>,
                                                counterPartyId |-> <<32, 32, 32>> ] ] ] >> ]

(* Every recorded packet holds what the model's parser reads from it, apart from this module *)
CapturesHoldValues ==
    /\ DecodePacket(AddOrderMessageCapture).value = AddOrderMessageCaptureHolds
    /\ DecodePacket(AnomalousOrderThresholdPublishMessageCapture).value = AnomalousOrderThresholdPublishMessageCaptureHolds
    /\ DecodePacket(AuctionOrderExecutedMessageCapture).value = AuctionOrderExecutedMessageCaptureHolds
    /\ DecodePacket(CombinationOrderExecutedMessageCapture).value = CombinationOrderExecutedMessageCaptureHolds
    /\ DecodePacket(CombinationSymbolDirectoryMessageCapture).value = CombinationSymbolDirectoryMessageCaptureHolds
    /\ DecodePacket(CombinationTradeExecutedMessageCapture).value = CombinationTradeExecutedMessageCaptureHolds
    /\ DecodePacket(EquilibriumPriceMessageCapture).value = EquilibriumPriceMessageCaptureHolds
    /\ DecodePacket(FutureSymbolDirectoryMessageCapture).value = FutureSymbolDirectoryMessageCaptureHolds
    /\ DecodePacket(HeartbeatCapture).value = HeartbeatCaptureHolds
    /\ DecodePacket(ImpliedOrderAddedMessageCapture).value = ImpliedOrderAddedMessageCaptureHolds
    /\ DecodePacket(ImpliedOrderDeletedMessageCapture).value = ImpliedOrderDeletedMessageCaptureHolds
    /\ DecodePacket(ImpliedOrderReplacedMessageCapture).value = ImpliedOrderReplacedMessageCaptureHolds
    /\ DecodePacket(OpenHighLowLastTradeAdjustmentMessageCapture).value = OpenHighLowLastTradeAdjustmentMessageCaptureHolds
    /\ DecodePacket(OptionsSymbolDirectoryMessageCapture).value = OptionsSymbolDirectoryMessageCaptureHolds
    /\ DecodePacket(OrderBookStateMessageCapture).value = OrderBookStateMessageCaptureHolds
    /\ DecodePacket(OrderDeletedMessageCapture).value = OrderDeletedMessageCaptureHolds
    /\ DecodePacket(OrderExecutedMessageCapture).value = OrderExecutedMessageCaptureHolds
    /\ DecodePacket(OrderVolumeCancelledMessageCapture).value = OrderVolumeCancelledMessageCaptureHolds
    /\ DecodePacket(SecondsMessageCapture).value = SecondsMessageCaptureHolds
    /\ DecodePacket(TextMessageCapture).value = TextMessageCaptureHolds
    /\ DecodePacket(TradeExecutedMessageCapture).value = TradeExecutedMessageCaptureHolds

=============================================================================

------ MODULE CfeFutures_MulticastDepthOfBook_Pitch_v1_2_13_Captures -------
(***************************************************************************)
(* Recorded Chicago Board Options Exchange Futures Multicast Depth Of Book *)
(* v1.2.13 packets, as the bytes they were captured as. Each one decodes,  *)
(* consumes the whole packet, and encodes back to exactly the bytes it was *)
(* read from.                                                              *)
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

=============================================================================

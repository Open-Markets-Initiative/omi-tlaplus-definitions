---------------- MODULE Deribit_MarketDataApi_v0_1_Captures ----------------
(***************************************************************************)
(* Recorded Coinbase Market Data Api v0.1 packets, as the bytes they were  *)
(* captured as. Each one decodes, consumes the whole packet, encodes back  *)
(* to exactly the bytes it was read from, and holds the values another     *)
(* reader of the same model takes from those bytes.                        *)
(***************************************************************************)
EXTENDS Deribit_MarketDataApi_v0_1

AskDeleteMessageCapture ==
    << 172, 142, 50, 106, 13, 20, 165, 24, 174, 88, 0, 0, 0, 0, 0, 0,
       53, 175, 0, 0, 1, 0, 1, 0, 32, 0, 25, 0, 0, 0, 3, 0,
       253, 216, 49, 106, 13, 20, 165, 24, 0, 0, 0, 204, 128, 102, 86, 2,
       42, 243, 1, 0, 0, 0, 0, 0 >>

AskPutMessageCapture ==
    << 157, 173, 6, 196, 12, 20, 165, 24, 165, 88, 0, 0, 0, 0, 0, 0,
       53, 175, 0, 0, 1, 0, 1, 0, 48, 0, 21, 0, 0, 0, 3, 0,
       151, 1, 6, 196, 12, 20, 165, 24, 0, 0, 128, 162, 193, 95, 86, 2,
       249, 217, 4, 0, 0, 0, 0, 0, 10, 0, 0, 0, 0, 0, 0, 0,
       0, 15, 38, 64, 84, 4, 0, 0 >>

AskQtyReducedMessageCapture ==
    << 164, 8, 141, 12, 13, 20, 165, 24, 172, 88, 0, 0, 0, 0, 0, 0,
       53, 175, 0, 0, 1, 0, 1, 0, 40, 0, 23, 0, 0, 0, 3, 0,
       75, 66, 140, 12, 13, 20, 165, 24, 0, 0, 64, 39, 28, 84, 86, 2,
       249, 217, 4, 0, 0, 0, 0, 0, 48, 117, 0, 0, 0, 0, 0, 0 >>

BidDeleteMessageCapture ==
    << 118, 128, 181, 33, 15, 20, 165, 24, 137, 206, 16, 0, 0, 0, 0, 0,
       54, 175, 0, 0, 1, 0, 1, 0, 32, 0, 24, 0, 0, 0, 3, 0,
       92, 178, 180, 33, 15, 20, 165, 24, 3, 0, 128, 225, 251, 99, 86, 2,
       50, 36, 8, 0, 0, 0, 0, 0 >>

BidPutMessageCapture ==
    << 2, 190, 48, 196, 12, 20, 165, 24, 166, 88, 0, 0, 0, 0, 0, 0,
       53, 175, 0, 0, 1, 0, 1, 0, 48, 0, 20, 0, 0, 0, 3, 0,
       51, 32, 48, 196, 12, 20, 165, 24, 2, 0, 64, 142, 193, 95, 86, 2,
       249, 217, 4, 0, 0, 0, 0, 0, 16, 39, 0, 0, 0, 0, 0, 0,
       0, 229, 86, 200, 81, 4, 0, 0 >>

BidQtyReducedMessageCapture ==
    << 31, 199, 15, 104, 20, 20, 165, 24, 162, 240, 16, 0, 0, 0, 0, 0,
       54, 175, 0, 0, 1, 0, 1, 0, 40, 0, 22, 0, 0, 0, 3, 0,
       43, 29, 15, 104, 20, 20, 165, 24, 4, 0, 64, 8, 255, 102, 86, 2,
       59, 36, 8, 0, 0, 0, 0, 0, 6, 0, 0, 0, 0, 0, 0, 0 >>

EndOfCycleMessageCapture ==
    << 116, 76, 172, 224, 12, 20, 165, 24, 0, 0, 0, 0, 0, 0, 0, 0,
       49, 175, 0, 0, 2, 0, 1, 0, 24, 0, 119, 0, 0, 0, 0, 0,
       0, 0, 0, 0, 0, 0, 0, 0, 106, 0, 0, 0, 0, 0, 0, 0 >>

InstrumentMessageCapture ==
    << 25, 28, 161, 214, 23, 20, 165, 24, 122, 2, 17, 0, 0, 0, 0, 0,
       54, 175, 0, 0, 1, 0, 1, 0, 64, 1, 10, 0, 0, 0, 3, 0,
       12, 211, 157, 214, 23, 20, 165, 24, 107, 171, 8, 0, 0, 0, 0, 0,
       68, 79, 71, 69, 95, 85, 83, 68, 67, 45, 49, 77, 65, 89, 50, 54,
       45, 48, 100, 49, 48, 55, 50, 45, 67, 0, 0, 0, 0, 0, 0, 0,
       0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0,
       0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0,
       68, 79, 71, 69, 95, 85, 83, 68, 67, 45, 49, 77, 65, 89, 50, 54,
       45, 48, 100, 49, 48, 55, 50, 45, 67, 0, 0, 0, 0, 0, 0, 0,
       0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0,
       0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0,
       0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0,
       0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0,
       0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0,
       0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0,
       68, 79, 71, 69, 0, 0, 0, 0, 85, 83, 68, 67, 0, 0, 0, 0,
       188, 0, 0, 0, 0, 0, 0, 0, 160, 134, 1, 0, 0, 0, 0, 0,
       0, 190, 99, 6, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 128,
       0, 0, 0, 0, 0, 0, 0, 128, 0, 0, 0, 0, 0, 0, 0, 128,
       0, 0, 0, 0, 0, 0, 0, 128, 0, 0, 0, 0, 0, 0, 0, 128,
       0, 0, 0, 0, 0, 0, 0, 128, 5, 0, 0, 0, 0, 0, 0, 0,
       0, 0, 0, 0, 1, 0, 4, 0 >>

SnapshotHeaderMessageCapture ==
    << 98, 76, 92, 196, 12, 20, 165, 24, 0, 0, 0, 0, 0, 0, 0, 0,
       49, 175, 0, 0, 2, 0, 3, 0, 40, 0, 100, 0, 0, 0, 0, 0,
       0, 0, 0, 0, 0, 0, 0, 0, 248, 152, 8, 0, 0, 0, 0, 0,
       0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0,
       64, 1, 10, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0,
       248, 152, 8, 0, 0, 0, 0, 0, 66, 84, 67, 45, 70, 83, 45, 50,
       54, 77, 65, 82, 50, 55, 95, 49, 55, 65, 80, 82, 50, 54, 0, 0,
       0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0,
       0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0,
       0, 0, 0, 0, 0, 0, 0, 0, 66, 84, 67, 45, 70, 83, 45, 50,
       54, 77, 65, 82, 50, 55, 95, 49, 55, 65, 80, 82, 50, 54, 0, 0,
       0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0,
       0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0,
       0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0,
       0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0,
       0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0,
       0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0,
       0, 0, 0, 0, 0, 0, 0, 0, 66, 84, 67, 0, 0, 0, 0, 0,
       85, 83, 68, 0, 0, 0, 0, 0, 127, 0, 0, 0, 0, 0, 0, 0,
       0, 101, 205, 29, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 128,
       0, 0, 0, 0, 0, 0, 0, 128, 0, 0, 0, 0, 0, 0, 0, 128,
       0, 0, 0, 0, 0, 0, 0, 128, 0, 0, 0, 0, 0, 0, 0, 128,
       0, 0, 0, 0, 0, 0, 0, 128, 0, 0, 0, 0, 0, 0, 0, 128,
       0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 3, 0, 1, 0,
       40, 0, 101, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0,
       248, 152, 8, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0,
       0, 0, 0, 0, 0, 0, 0, 0 >>

SnapshotTrailerMessageCapture ==
    << 215, 124, 29, 204, 13, 20, 165, 24, 13, 203, 16, 0, 0, 0, 0, 0,
       54, 175, 0, 0, 2, 0, 1, 0, 40, 0, 101, 0, 0, 0, 0, 0,
       0, 0, 0, 0, 0, 0, 0, 0, 46, 36, 8, 0, 0, 0, 0, 0,
       115, 96, 112, 201, 13, 20, 165, 24, 13, 203, 16, 0, 0, 0, 0, 0 >>

TradeMessageCapture ==
    << 65, 122, 204, 167, 23, 20, 165, 24, 62, 0, 17, 0, 0, 0, 0, 0,
       54, 175, 0, 0, 1, 0, 3, 0, 80, 0, 30, 0, 0, 0, 1, 0,
       18, 164, 203, 167, 23, 20, 165, 24, 102, 168, 8, 0, 0, 0, 0, 0,
       0, 0, 192, 246, 17, 103, 86, 2, 10, 0, 0, 0, 0, 0, 0, 0,
       0, 0, 0, 0, 0, 0, 0, 128, 64, 125, 103, 8, 0, 0, 0, 0,
       0, 163, 50, 55, 2, 0, 0, 0, 0, 0, 0, 0, 0, 0, 248, 127,
       1, 0, 0, 0, 0, 0, 0, 0, 64, 0, 31, 0, 0, 0, 0, 0,
       18, 164, 203, 167, 23, 20, 165, 24, 0, 16, 192, 246, 17, 103, 86, 2,
       102, 168, 8, 0, 0, 0, 0, 0, 0, 16, 0, 191, 176, 101, 86, 2,
       10, 0, 0, 0, 0, 0, 0, 0, 128, 191, 118, 8, 0, 0, 0, 0,
       0, 0, 0, 0, 0, 0, 0, 0, 32, 0, 24, 0, 0, 0, 2, 0,
       18, 164, 203, 167, 23, 20, 165, 24, 0, 16, 0, 191, 176, 101, 86, 2,
       102, 168, 8, 0, 0, 0, 0, 0 >>

TradeSummaryMessageCapture ==
    << 19, 14, 109, 202, 19, 20, 165, 24, 60, 235, 16, 0, 0, 0, 0, 0,
       54, 175, 0, 0, 1, 0, 3, 0, 80, 0, 30, 0, 0, 0, 1, 0,
       140, 224, 107, 202, 19, 20, 165, 24, 67, 147, 8, 0, 0, 0, 0, 0,
       0, 0, 0, 193, 1, 103, 86, 2, 10, 0, 0, 0, 0, 0, 0, 0,
       0, 0, 0, 0, 0, 0, 0, 128, 64, 15, 102, 39, 0, 0, 0, 0,
       192, 114, 157, 55, 2, 0, 0, 0, 0, 0, 0, 0, 0, 0, 248, 127,
       1, 0, 0, 0, 0, 0, 0, 0, 64, 0, 31, 0, 0, 0, 0, 0,
       140, 224, 107, 202, 19, 20, 165, 24, 0, 16, 0, 193, 1, 103, 86, 2,
       67, 147, 8, 0, 0, 0, 0, 0, 0, 16, 0, 200, 176, 101, 86, 2,
       10, 0, 0, 0, 0, 0, 0, 0, 0, 205, 86, 39, 0, 0, 0, 0,
       0, 0, 0, 0, 0, 0, 0, 0, 32, 0, 24, 0, 0, 0, 2, 0,
       140, 224, 107, 202, 19, 20, 165, 24, 0, 16, 0, 200, 176, 101, 86, 2,
       67, 147, 8, 0, 0, 0, 0, 0 >>

Captures == { AskDeleteMessageCapture, AskPutMessageCapture, AskQtyReducedMessageCapture, BidDeleteMessageCapture, BidPutMessageCapture, BidQtyReducedMessageCapture, EndOfCycleMessageCapture, InstrumentMessageCapture, SnapshotHeaderMessageCapture, SnapshotTrailerMessageCapture, TradeMessageCapture, TradeSummaryMessageCapture }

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

AskDeleteMessageCaptureHolds ==
    [ sendingTime |-> <<172, 142, 50, 106, 13, 20, 165, 24>>,
      seqNum |-> <<174, 88, 0, 0, 0, 0, 0, 0>>,
      channelId |-> <<53, 175, 0, 0>>,
      packetType |-> <<1, 0>>,
      mdMessage |-> << [ schemaVersion |-> <<0, 0>>,
                         messageFlags |-> <<3, 0>>,
                         transactTime |-> <<253, 216, 49, 106, 13, 20, 165, 24>>,
                         payload |-> [ tag |-> 25,
                                       body |-> [ orderId |-> <<0, 0, 0, 204, 128, 102, 86, 2>>,
                                                  instrumentId |-> <<42, 243, 1, 0, 0, 0, 0, 0>> ] ],
                         padding |-> << >> ] >> ]

AskPutMessageCaptureHolds ==
    [ sendingTime |-> <<157, 173, 6, 196, 12, 20, 165, 24>>,
      seqNum |-> <<165, 88, 0, 0, 0, 0, 0, 0>>,
      channelId |-> <<53, 175, 0, 0>>,
      packetType |-> <<1, 0>>,
      mdMessage |-> << [ schemaVersion |-> <<0, 0>>,
                         messageFlags |-> <<3, 0>>,
                         transactTime |-> <<151, 1, 6, 196, 12, 20, 165, 24>>,
                         payload |-> [ tag |-> 21,
                                       body |-> [ orderId |-> <<0, 0, 128, 162, 193, 95, 86, 2>>,
                                                  instrumentId |-> <<249, 217, 4, 0, 0, 0, 0, 0>>,
                                                  quantityMantissa |-> <<10, 0, 0, 0, 0, 0, 0, 0>>,
                                                  price |-> <<0, 15, 38, 64, 84, 4, 0, 0>> ] ],
                         padding |-> << >> ] >> ]

AskQtyReducedMessageCaptureHolds ==
    [ sendingTime |-> <<164, 8, 141, 12, 13, 20, 165, 24>>,
      seqNum |-> <<172, 88, 0, 0, 0, 0, 0, 0>>,
      channelId |-> <<53, 175, 0, 0>>,
      packetType |-> <<1, 0>>,
      mdMessage |-> << [ schemaVersion |-> <<0, 0>>,
                         messageFlags |-> <<3, 0>>,
                         transactTime |-> <<75, 66, 140, 12, 13, 20, 165, 24>>,
                         payload |-> [ tag |-> 23,
                                       body |-> [ orderId |-> <<0, 0, 64, 39, 28, 84, 86, 2>>,
                                                  instrumentId |-> <<249, 217, 4, 0, 0, 0, 0, 0>>,
                                                  quantityMantissa |-> <<48, 117, 0, 0, 0, 0, 0, 0>> ] ],
                         padding |-> << >> ] >> ]

BidDeleteMessageCaptureHolds ==
    [ sendingTime |-> <<118, 128, 181, 33, 15, 20, 165, 24>>,
      seqNum |-> <<137, 206, 16, 0, 0, 0, 0, 0>>,
      channelId |-> <<54, 175, 0, 0>>,
      packetType |-> <<1, 0>>,
      mdMessage |-> << [ schemaVersion |-> <<0, 0>>,
                         messageFlags |-> <<3, 0>>,
                         transactTime |-> <<92, 178, 180, 33, 15, 20, 165, 24>>,
                         payload |-> [ tag |-> 24,
                                       body |-> [ orderId |-> <<3, 0, 128, 225, 251, 99, 86, 2>>,
                                                  instrumentId |-> <<50, 36, 8, 0, 0, 0, 0, 0>> ] ],
                         padding |-> << >> ] >> ]

BidPutMessageCaptureHolds ==
    [ sendingTime |-> <<2, 190, 48, 196, 12, 20, 165, 24>>,
      seqNum |-> <<166, 88, 0, 0, 0, 0, 0, 0>>,
      channelId |-> <<53, 175, 0, 0>>,
      packetType |-> <<1, 0>>,
      mdMessage |-> << [ schemaVersion |-> <<0, 0>>,
                         messageFlags |-> <<3, 0>>,
                         transactTime |-> <<51, 32, 48, 196, 12, 20, 165, 24>>,
                         payload |-> [ tag |-> 20,
                                       body |-> [ orderId |-> <<2, 0, 64, 142, 193, 95, 86, 2>>,
                                                  instrumentId |-> <<249, 217, 4, 0, 0, 0, 0, 0>>,
                                                  quantityMantissa |-> <<16, 39, 0, 0, 0, 0, 0, 0>>,
                                                  price |-> <<0, 229, 86, 200, 81, 4, 0, 0>> ] ],
                         padding |-> << >> ] >> ]

BidQtyReducedMessageCaptureHolds ==
    [ sendingTime |-> <<31, 199, 15, 104, 20, 20, 165, 24>>,
      seqNum |-> <<162, 240, 16, 0, 0, 0, 0, 0>>,
      channelId |-> <<54, 175, 0, 0>>,
      packetType |-> <<1, 0>>,
      mdMessage |-> << [ schemaVersion |-> <<0, 0>>,
                         messageFlags |-> <<3, 0>>,
                         transactTime |-> <<43, 29, 15, 104, 20, 20, 165, 24>>,
                         payload |-> [ tag |-> 22,
                                       body |-> [ orderId |-> <<4, 0, 64, 8, 255, 102, 86, 2>>,
                                                  instrumentId |-> <<59, 36, 8, 0, 0, 0, 0, 0>>,
                                                  quantityMantissa |-> <<6, 0, 0, 0, 0, 0, 0, 0>> ] ],
                         padding |-> << >> ] >> ]

EndOfCycleMessageCaptureHolds ==
    [ sendingTime |-> <<116, 76, 172, 224, 12, 20, 165, 24>>,
      seqNum |-> <<0, 0, 0, 0, 0, 0, 0, 0>>,
      channelId |-> <<49, 175, 0, 0>>,
      packetType |-> <<2, 0>>,
      mdMessage |-> << [ schemaVersion |-> <<0, 0>>,
                         messageFlags |-> <<0, 0>>,
                         transactTime |-> <<0, 0, 0, 0, 0, 0, 0, 0>>,
                         payload |-> [ tag |-> 119, body |-> [ activeInstrumentCount |-> <<106, 0, 0, 0>> ] ],
                         padding |-> <<0, 0, 0, 0>> ] >> ]

InstrumentMessageCaptureHolds ==
    [ sendingTime |-> <<25, 28, 161, 214, 23, 20, 165, 24>>,
      seqNum |-> <<122, 2, 17, 0, 0, 0, 0, 0>>,
      channelId |-> <<54, 175, 0, 0>>,
      packetType |-> <<1, 0>>,
      mdMessage |-> << [ schemaVersion |-> <<0, 0>>,
                         messageFlags |-> <<3, 0>>,
                         transactTime |-> <<12, 211, 157, 214, 23, 20, 165, 24>>,
                         payload |-> [ tag |-> 10,
                                       body |-> [ instrumentId |-> <<107, 171, 8, 0, 0, 0, 0, 0>>,
                                                  symbol |-> <<68, 79, 71, 69, 95, 85, 83, 68, 67, 45, 49, 77, 65, 89, 50, 54, 45, 48, 100, 49, 48, 55, 50, 45, 67, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0>>,
                                                  name |-> <<68, 79, 71, 69, 95, 85, 83, 68, 67, 45, 49, 77, 65, 89, 50, 54, 45, 48, 100, 49, 48, 55, 50, 45, 67, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0>>,
                                                  baseCurrency |-> <<68, 79, 71, 69, 0, 0, 0, 0>>,
                                                  quoteCurrency |-> <<85, 83, 68, 67, 0, 0, 0, 0>>,
                                                  baseIncrement |-> <<188, 0, 0, 0, 0, 0, 0, 0>>,
                                                  tickSize |-> <<160, 134, 1, 0, 0, 0, 0, 0>>,
                                                  strikePrice |-> <<0, 190, 99, 6, 0, 0, 0, 0>>,
                                                  largeTickSize0 |-> <<0, 0, 0, 0, 0, 0, 0, 128>>,
                                                  largeTickThreshold0 |-> <<0, 0, 0, 0, 0, 0, 0, 128>>,
                                                  largeTickSize1 |-> <<0, 0, 0, 0, 0, 0, 0, 128>>,
                                                  largeTickThreshold1 |-> <<0, 0, 0, 0, 0, 0, 0, 128>>,
                                                  creationTime |-> <<0, 0, 0, 0, 0, 0, 0, 128>>,
                                                  expiryTime |-> <<0, 0, 0, 0, 0, 0, 0, 128>>,
                                                  logicalExpiry |-> [ year |-> <<5, 0>>, month |-> <<0, 0>>, weekOfMonth |-> <<0, 0>>, dayOfMonth |-> <<0, 0>> ],
                                                  flags |-> <<0, 0, 0, 0>>,
                                                  type |-> <<1>>,
                                                  status |-> <<0>>,
                                                  quantityExponent |-> <<4>> ] ],
                         padding |-> <<0>> ] >> ]

SnapshotHeaderMessageCaptureHolds ==
    [ sendingTime |-> <<98, 76, 92, 196, 12, 20, 165, 24>>,
      seqNum |-> <<0, 0, 0, 0, 0, 0, 0, 0>>,
      channelId |-> <<49, 175, 0, 0>>,
      packetType |-> <<2, 0>>,
      mdMessage |-> << [ schemaVersion |-> <<0, 0>>,
                         messageFlags |-> <<0, 0>>,
                         transactTime |-> <<0, 0, 0, 0, 0, 0, 0, 0>>,
                         payload |-> [ tag |-> 100,
                                       body |-> [ instrumentId |-> <<248, 152, 8, 0, 0, 0, 0, 0>>,
                                                  incrementalTimestamp |-> <<0, 0, 0, 0, 0, 0, 0, 0>>,
                                                  incrementalSeqNum |-> <<0, 0, 0, 0, 0, 0, 0, 0>> ] ],
                         padding |-> << >> ],
                       [ schemaVersion |-> <<0, 0>>,
                         messageFlags |-> <<0, 0>>,
                         transactTime |-> <<0, 0, 0, 0, 0, 0, 0, 0>>,
                         payload |-> [ tag |-> 10,
                                       body |-> [ instrumentId |-> <<248, 152, 8, 0, 0, 0, 0, 0>>,
                                                  symbol |-> <<66, 84, 67, 45, 70, 83, 45, 50, 54, 77, 65, 82, 50, 55, 95, 49, 55, 65, 80, 82, 50, 54, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0>>,
                                                  name |-> <<66, 84, 67, 45, 70, 83, 45, 50, 54, 77, 65, 82, 50, 55, 95, 49, 55, 65, 80, 82, 50, 54, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0>>,
                                                  baseCurrency |-> <<66, 84, 67, 0, 0, 0, 0, 0>>,
                                                  quoteCurrency |-> <<85, 83, 68, 0, 0, 0, 0, 0>>,
                                                  baseIncrement |-> <<127, 0, 0, 0, 0, 0, 0, 0>>,
                                                  tickSize |-> <<0, 101, 205, 29, 0, 0, 0, 0>>,
                                                  strikePrice |-> <<0, 0, 0, 0, 0, 0, 0, 128>>,
                                                  largeTickSize0 |-> <<0, 0, 0, 0, 0, 0, 0, 128>>,
                                                  largeTickThreshold0 |-> <<0, 0, 0, 0, 0, 0, 0, 128>>,
                                                  largeTickSize1 |-> <<0, 0, 0, 0, 0, 0, 0, 128>>,
                                                  largeTickThreshold1 |-> <<0, 0, 0, 0, 0, 0, 0, 128>>,
                                                  creationTime |-> <<0, 0, 0, 0, 0, 0, 0, 128>>,
                                                  expiryTime |-> <<0, 0, 0, 0, 0, 0, 0, 128>>,
                                                  logicalExpiry |-> [ year |-> <<0, 0>>, month |-> <<0, 0>>, weekOfMonth |-> <<0, 0>>, dayOfMonth |-> <<0, 0>> ],
                                                  flags |-> <<1, 0, 0, 0>>,
                                                  type |-> <<3>>,
                                                  status |-> <<0>>,
                                                  quantityExponent |-> <<1>> ] ],
                         padding |-> <<0>> ],
                       [ schemaVersion |-> <<0, 0>>,
                         messageFlags |-> <<0, 0>>,
                         transactTime |-> <<0, 0, 0, 0, 0, 0, 0, 0>>,
                         payload |-> [ tag |-> 101,
                                       body |-> [ instrumentId |-> <<248, 152, 8, 0, 0, 0, 0, 0>>,
                                                  timestamp |-> <<0, 0, 0, 0, 0, 0, 0, 0>>,
                                                  incrementSeqNum |-> <<0, 0, 0, 0, 0, 0, 0, 0>> ] ],
                         padding |-> << >> ] >> ]

SnapshotTrailerMessageCaptureHolds ==
    [ sendingTime |-> <<215, 124, 29, 204, 13, 20, 165, 24>>,
      seqNum |-> <<13, 203, 16, 0, 0, 0, 0, 0>>,
      channelId |-> <<54, 175, 0, 0>>,
      packetType |-> <<2, 0>>,
      mdMessage |-> << [ schemaVersion |-> <<0, 0>>,
                         messageFlags |-> <<0, 0>>,
                         transactTime |-> <<0, 0, 0, 0, 0, 0, 0, 0>>,
                         payload |-> [ tag |-> 101,
                                       body |-> [ instrumentId |-> <<46, 36, 8, 0, 0, 0, 0, 0>>,
                                                  timestamp |-> <<115, 96, 112, 201, 13, 20, 165, 24>>,
                                                  incrementSeqNum |-> <<13, 203, 16, 0, 0, 0, 0, 0>> ] ],
                         padding |-> << >> ] >> ]

TradeMessageCaptureHolds ==
    [ sendingTime |-> <<65, 122, 204, 167, 23, 20, 165, 24>>,
      seqNum |-> <<62, 0, 17, 0, 0, 0, 0, 0>>,
      channelId |-> <<54, 175, 0, 0>>,
      packetType |-> <<1, 0>>,
      mdMessage |-> << [ schemaVersion |-> <<0, 0>>,
                         messageFlags |-> <<1, 0>>,
                         transactTime |-> <<18, 164, 203, 167, 23, 20, 165, 24>>,
                         payload |-> [ tag |-> 30,
                                       body |-> [ instrumentId |-> <<102, 168, 8, 0, 0, 0, 0, 0>>,
                                                  takerOrderId |-> <<0, 0, 192, 246, 17, 103, 86, 2>>,
                                                  totalFilledMantissa |-> <<10, 0, 0, 0, 0, 0, 0, 0>>,
                                                  deepestPrice |-> <<0, 0, 0, 0, 0, 0, 0, 128>>,
                                                  markPrice |-> <<64, 125, 103, 8, 0, 0, 0, 0>>,
                                                  indexPrice |-> <<0, 163, 50, 55, 2, 0, 0, 0>>,
                                                  impliedVolatility |-> <<0, 0, 0, 0, 0, 0, 248, 127>>,
                                                  takerFlags |-> <<1, 0, 0, 0>> ] ],
                         padding |-> <<0, 0, 0, 0>> ],
                       [ schemaVersion |-> <<0, 0>>,
                         messageFlags |-> <<0, 0>>,
                         transactTime |-> <<18, 164, 203, 167, 23, 20, 165, 24>>,
                         payload |-> [ tag |-> 31,
                                       body |-> [ matchId |-> <<0, 16, 192, 246, 17, 103, 86, 2>>,
                                                  instrumentId |-> <<102, 168, 8, 0, 0, 0, 0, 0>>,
                                                  makerOrderId |-> <<0, 16, 0, 191, 176, 101, 86, 2>>,
                                                  fillQtyMantissa |-> <<10, 0, 0, 0, 0, 0, 0, 0>>,
                                                  fillPrice |-> <<128, 191, 118, 8, 0, 0, 0, 0>>,
                                                  makerFlags |-> <<0, 0, 0, 0>> ] ],
                         padding |-> <<0, 0, 0, 0>> ],
                       [ schemaVersion |-> <<0, 0>>,
                         messageFlags |-> <<2, 0>>,
                         transactTime |-> <<18, 164, 203, 167, 23, 20, 165, 24>>,
                         payload |-> [ tag |-> 24,
                                       body |-> [ orderId |-> <<0, 16, 0, 191, 176, 101, 86, 2>>,
                                                  instrumentId |-> <<102, 168, 8, 0, 0, 0, 0, 0>> ] ],
                         padding |-> << >> ] >> ]

TradeSummaryMessageCaptureHolds ==
    [ sendingTime |-> <<19, 14, 109, 202, 19, 20, 165, 24>>,
      seqNum |-> <<60, 235, 16, 0, 0, 0, 0, 0>>,
      channelId |-> <<54, 175, 0, 0>>,
      packetType |-> <<1, 0>>,
      mdMessage |-> << [ schemaVersion |-> <<0, 0>>,
                         messageFlags |-> <<1, 0>>,
                         transactTime |-> <<140, 224, 107, 202, 19, 20, 165, 24>>,
                         payload |-> [ tag |-> 30,
                                       body |-> [ instrumentId |-> <<67, 147, 8, 0, 0, 0, 0, 0>>,
                                                  takerOrderId |-> <<0, 0, 0, 193, 1, 103, 86, 2>>,
                                                  totalFilledMantissa |-> <<10, 0, 0, 0, 0, 0, 0, 0>>,
                                                  deepestPrice |-> <<0, 0, 0, 0, 0, 0, 0, 128>>,
                                                  markPrice |-> <<64, 15, 102, 39, 0, 0, 0, 0>>,
                                                  indexPrice |-> <<192, 114, 157, 55, 2, 0, 0, 0>>,
                                                  impliedVolatility |-> <<0, 0, 0, 0, 0, 0, 248, 127>>,
                                                  takerFlags |-> <<1, 0, 0, 0>> ] ],
                         padding |-> <<0, 0, 0, 0>> ],
                       [ schemaVersion |-> <<0, 0>>,
                         messageFlags |-> <<0, 0>>,
                         transactTime |-> <<140, 224, 107, 202, 19, 20, 165, 24>>,
                         payload |-> [ tag |-> 31,
                                       body |-> [ matchId |-> <<0, 16, 0, 193, 1, 103, 86, 2>>,
                                                  instrumentId |-> <<67, 147, 8, 0, 0, 0, 0, 0>>,
                                                  makerOrderId |-> <<0, 16, 0, 200, 176, 101, 86, 2>>,
                                                  fillQtyMantissa |-> <<10, 0, 0, 0, 0, 0, 0, 0>>,
                                                  fillPrice |-> <<0, 205, 86, 39, 0, 0, 0, 0>>,
                                                  makerFlags |-> <<0, 0, 0, 0>> ] ],
                         padding |-> <<0, 0, 0, 0>> ],
                       [ schemaVersion |-> <<0, 0>>,
                         messageFlags |-> <<2, 0>>,
                         transactTime |-> <<140, 224, 107, 202, 19, 20, 165, 24>>,
                         payload |-> [ tag |-> 24,
                                       body |-> [ orderId |-> <<0, 16, 0, 200, 176, 101, 86, 2>>,
                                                  instrumentId |-> <<67, 147, 8, 0, 0, 0, 0, 0>> ] ],
                         padding |-> << >> ] >> ]

(* Every recorded packet holds what the model's parser reads from it, apart from this module *)
CapturesHoldValues ==
    /\ DecodePacket(AskDeleteMessageCapture).value = AskDeleteMessageCaptureHolds
    /\ DecodePacket(AskPutMessageCapture).value = AskPutMessageCaptureHolds
    /\ DecodePacket(AskQtyReducedMessageCapture).value = AskQtyReducedMessageCaptureHolds
    /\ DecodePacket(BidDeleteMessageCapture).value = BidDeleteMessageCaptureHolds
    /\ DecodePacket(BidPutMessageCapture).value = BidPutMessageCaptureHolds
    /\ DecodePacket(BidQtyReducedMessageCapture).value = BidQtyReducedMessageCaptureHolds
    /\ DecodePacket(EndOfCycleMessageCapture).value = EndOfCycleMessageCaptureHolds
    /\ DecodePacket(InstrumentMessageCapture).value = InstrumentMessageCaptureHolds
    /\ DecodePacket(SnapshotHeaderMessageCapture).value = SnapshotHeaderMessageCaptureHolds
    /\ DecodePacket(SnapshotTrailerMessageCapture).value = SnapshotTrailerMessageCaptureHolds
    /\ DecodePacket(TradeMessageCapture).value = TradeMessageCaptureHolds
    /\ DecodePacket(TradeSummaryMessageCapture).value = TradeSummaryMessageCaptureHolds

=============================================================================

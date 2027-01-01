-------------- MODULE HkexSecurities_FullTick_v1_46_Captures ---------------
(***************************************************************************)
(* Recorded Hong Kong Exchanges and Clearing Orion Market Data Cash        *)
(* FullTick v1.46 packets, as the bytes they were captured as. Each one    *)
(* decodes, consumes the whole packet, encodes back to exactly the bytes   *)
(* it was read from, and holds the values another reader of the same model *)
(* takes from those bytes.                                                 *)
(***************************************************************************)
EXTENDS HkexSecurities_FullTick_v1_46

AddOrderMessageCapture ==
    << 48, 0, 1, 0, 12, 237, 86, 1, 128, 164, 169, 7, 162, 251, 225, 24,
       32, 0, 30, 0, 67, 30, 0, 0, 2, 5, 149, 172, 0, 0, 0, 0,
       208, 182, 0, 0, 104, 16, 0, 0, 0, 0, 50, 94, 0, 0, 0, 0 >>

DeleteOrderMessageCapture ==
    << 36, 0, 1, 0, 4, 133, 102, 1, 0, 95, 54, 9, 162, 251, 225, 24,
       20, 0, 32, 0, 68, 10, 0, 0, 3, 106, 232, 181, 0, 0, 0, 0,
       0, 0, 0, 0 >>

ModifyOrderMessageCapture ==
    << 44, 0, 1, 0, 51, 134, 102, 1, 192, 46, 161, 9, 162, 251, 225, 24,
       28, 0, 31, 0, 66, 0, 0, 0, 3, 253, 200, 181, 0, 0, 0, 0,
       244, 1, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0 >>

TradeMessageCapture ==
    << 48, 0, 1, 0, 36, 5, 87, 1, 128, 196, 74, 15, 162, 251, 225, 24,
       32, 0, 50, 0, 28, 5, 0, 0, 159, 4, 0, 0, 154, 186, 0, 0,
       232, 3, 0, 0, 101, 0, 0, 0, 120, 191, 82, 15, 162, 251, 225, 24 >>

TradingSessionStatusMessageCapture ==
    << 48, 0, 1, 0, 38, 0, 0, 0, 0, 32, 139, 7, 162, 251, 225, 24,
       32, 0, 20, 0, 71, 69, 77, 32, 0, 3, 30, 48, 32, 32, 32, 32,
       0, 32, 139, 7, 162, 251, 225, 24, 0, 54, 26, 94, 116, 5, 226, 24 >>

Captures == { AddOrderMessageCapture, DeleteOrderMessageCapture, ModifyOrderMessageCapture, TradeMessageCapture, TradingSessionStatusMessageCapture }

(* Every recorded packet reads, reads whole, and writes back unchanged *)
CapturesRoundTrip ==
    \A bytes \in Captures :
        LET read == DecodePacket(bytes)
        IN  /\ read.ok
            /\ read.rest = << >>
            /\ EncodePacket(read.value) = bytes

(* Every recorded packet is bytes *)
CapturesAreBytes == \A bytes \in Captures : \A i \in 1 .. Len(bytes) : bytes[i] \in Byte

(* The model's parser reads no value from these, which are held to the bytes that lie there: Filler, Filler 1, Filler 2, Filler 4 *)

AddOrderMessageCaptureHolds ==
    [ pktSize |-> <<48, 0>>,
      filler |-> <<0>>,
      seqNum |-> <<12, 237, 86, 1>>,
      sendTime |-> <<128, 164, 169, 7, 162, 251, 225, 24>>,
      message |-> << [ payload |-> [ tag |-> 30,
                                     body |-> [ securityCode |-> <<67, 30, 0, 0>>,
                                                orderId |-> <<2, 5, 149, 172, 0, 0, 0, 0>>,
                                                price |-> <<208, 182, 0, 0>>,
                                                quantity |-> <<104, 16, 0, 0>>,
                                                side |-> <<0, 0>>,
                                                orderType |-> <<50>>,
                                                filler1 |-> <<94>>,
                                                orderBookPosition |-> <<0, 0, 0, 0>> ] ] ] >> ]

DeleteOrderMessageCaptureHolds ==
    [ pktSize |-> <<36, 0>>,
      filler |-> <<0>>,
      seqNum |-> <<4, 133, 102, 1>>,
      sendTime |-> <<0, 95, 54, 9, 162, 251, 225, 24>>,
      message |-> << [ payload |-> [ tag |-> 32,
                                     body |-> [ securityCode |-> <<68, 10, 0, 0>>,
                                                orderId |-> <<3, 106, 232, 181, 0, 0, 0, 0>>,
                                                side |-> <<0, 0>>,
                                                filler2 |-> <<0, 0>> ] ] ] >> ]

ModifyOrderMessageCaptureHolds ==
    [ pktSize |-> <<44, 0>>,
      filler |-> <<0>>,
      seqNum |-> <<51, 134, 102, 1>>,
      sendTime |-> <<192, 46, 161, 9, 162, 251, 225, 24>>,
      message |-> << [ payload |-> [ tag |-> 31,
                                     body |-> [ securityCode |-> <<66, 0, 0, 0>>,
                                                orderId |-> <<3, 253, 200, 181, 0, 0, 0, 0>>,
                                                quantity |-> <<244, 1, 0, 0>>,
                                                side |-> <<1, 0>>,
                                                filler2 |-> <<0, 0>>,
                                                orderBookPosition |-> <<0, 0, 0, 0>> ] ] ] >> ]

TradeMessageCaptureHolds ==
    [ pktSize |-> <<48, 0>>,
      filler |-> <<0>>,
      seqNum |-> <<36, 5, 87, 1>>,
      sendTime |-> <<128, 196, 74, 15, 162, 251, 225, 24>>,
      message |-> << [ payload |-> [ tag |-> 50,
                                     body |-> [ securityCode |-> <<28, 5, 0, 0>>,
                                                tradeId |-> <<159, 4, 0, 0>>,
                                                price |-> <<154, 186, 0, 0>>,
                                                quantity |-> <<232, 3, 0, 0>>,
                                                trdType |-> <<101, 0>>,
                                                filler2 |-> <<0, 0>>,
                                                tradeTime |-> <<120, 191, 82, 15, 162, 251, 225, 24>> ] ] ] >> ]

TradingSessionStatusMessageCaptureHolds ==
    [ pktSize |-> <<48, 0>>,
      filler |-> <<0>>,
      seqNum |-> <<38, 0, 0, 0>>,
      sendTime |-> <<0, 32, 139, 7, 162, 251, 225, 24>>,
      message |-> << [ payload |-> [ tag |-> 20,
                                     body |-> [ marketCode |-> <<71, 69, 77, 32>>,
                                                filler1 |-> <<0>>,
                                                tradingSessionSubId |-> <<3>>,
                                                tradingSesStatus |-> <<30>>,
                                                tradingSesControlFlag |-> <<48>>,
                                                filler4 |-> <<32, 32, 32, 32>>,
                                                startDateTime |-> <<0, 32, 139, 7, 162, 251, 225, 24>>,
                                                endDateTime |-> <<0, 54, 26, 94, 116, 5, 226, 24>> ] ] ] >> ]

(* Every recorded packet holds what the model's parser reads from it, apart from this module *)
CapturesHoldValues ==
    /\ DecodePacket(AddOrderMessageCapture).value = AddOrderMessageCaptureHolds
    /\ DecodePacket(DeleteOrderMessageCapture).value = DeleteOrderMessageCaptureHolds
    /\ DecodePacket(ModifyOrderMessageCapture).value = ModifyOrderMessageCaptureHolds
    /\ DecodePacket(TradeMessageCapture).value = TradeMessageCaptureHolds
    /\ DecodePacket(TradingSessionStatusMessageCapture).value = TradingSessionStatusMessageCaptureHolds

=============================================================================

---------------- MODULE NyseEquities_Trades_v2_5_e_Captures ----------------
(***************************************************************************)
(* Recorded New York Stock Exchange Trades v2.5.e packets, as the bytes    *)
(* they were captured as. Each one decodes, consumes the whole packet,     *)
(* encodes back to exactly the bytes it was read from, and holds the       *)
(* values another reader of the same model takes from those bytes.         *)
(***************************************************************************)
EXTENDS NyseEquities_Trades_v2_5_e

SecurityStatusMessageCapture ==
    << 62, 0, 11, 1, 133, 243, 0, 0, 88, 184, 228, 100, 0, 137, 87, 0,
       46, 0, 34, 0, 88, 184, 228, 100, 0, 2, 87, 0, 208, 39, 0, 0,
       4, 0, 0, 0, 79, 126, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0,
       0, 0, 32, 0, 0, 0, 0, 0, 0, 0, 0, 126, 79, 0 >>

TradeMessageCapture ==
    << 52, 0, 11, 1, 132, 243, 0, 0, 88, 184, 228, 100, 0, 11, 8, 0,
       36, 0, 220, 0, 88, 184, 228, 100, 0, 157, 7, 0, 52, 64, 0, 0,
       4, 0, 0, 0, 136, 84, 0, 0, 32, 245, 112, 1, 176, 4, 0, 0,
       64, 70, 84, 32 >>

TrfTradeMessageCapture ==
    << 52, 0, 11, 1, 13, 45, 2, 0, 88, 184, 228, 100, 1, 176, 195, 0,
       36, 0, 215, 0, 88, 184, 228, 100, 230, 200, 185, 0, 91, 239, 0, 0,
       145, 0, 0, 0, 107, 37, 6, 0, 192, 115, 38, 0, 4, 0, 0, 0,
       32, 32, 32, 73 >>

Captures == { SecurityStatusMessageCapture, TradeMessageCapture, TrfTradeMessageCapture }

(* Every recorded packet reads, reads whole, and writes back unchanged *)
CapturesRoundTrip ==
    \A bytes \in Captures :
        LET read == DecodePacket(bytes)
        IN  /\ read.ok
            /\ read.rest = << >>
            /\ EncodePacket(read.value) = bytes

(* Every recorded packet is bytes *)
CapturesAreBytes == \A bytes \in Captures : \A i \in 1 .. Len(bytes) : bytes[i] \in Byte

(* The model's parser reads no value from these, which are held to the bytes that lie there: Reserved 2 *)

SecurityStatusMessageCaptureHolds ==
    [ packetSize |-> <<62, 0>>,
      deliveryFlag |-> <<11>>,
      sequenceNumber |-> <<133, 243, 0, 0>>,
      sendTime |-> [ seconds |-> <<88, 184, 228, 100>>, nanoseconds |-> <<0, 137, 87, 0>> ],
      message |-> << [ payload |-> [ tag |-> 34,
                                     body |-> [ sourceTime |-> <<88, 184, 228, 100>>,
                                                sourceTimeNs |-> <<0, 2, 87, 0>>,
                                                symbolIndex |-> <<208, 39, 0, 0>>,
                                                symbolSeqNum |-> <<4, 0, 0, 0>>,
                                                securityStatus |-> <<79>>,
                                                haltCondition |-> <<126>>,
                                                marketId |-> <<0, 0>>,
                                                reserved2 |-> <<0, 0>>,
                                                price1 |-> <<0, 0, 0, 0>>,
                                                price2 |-> <<0, 0, 0, 0>>,
                                                ssrTriggeringExchangeId |-> <<32>>,
                                                ssrTriggeringVolume |-> <<0, 0, 0, 0>>,
                                                time |-> <<0, 0, 0, 0>>,
                                                ssrState |-> <<126>>,
                                                marketState |-> <<79>>,
                                                sessionState |-> <<0>> ] ] ] >> ]

TradeMessageCaptureHolds ==
    [ packetSize |-> <<52, 0>>,
      deliveryFlag |-> <<11>>,
      sequenceNumber |-> <<132, 243, 0, 0>>,
      sendTime |-> [ seconds |-> <<88, 184, 228, 100>>, nanoseconds |-> <<0, 11, 8, 0>> ],
      message |-> << [ payload |-> [ tag |-> 220,
                                     body |-> [ sourceTime |-> <<88, 184, 228, 100>>,
                                                sourceTimeNs |-> <<0, 157, 7, 0>>,
                                                symbolIndex |-> <<52, 64, 0, 0>>,
                                                symbolSeqNum |-> <<4, 0, 0, 0>>,
                                                tradeId |-> <<136, 84, 0, 0>>,
                                                price |-> <<32, 245, 112, 1>>,
                                                volume |-> <<176, 4, 0, 0>>,
                                                tradeCond1 |-> <<64>>,
                                                tradeCond2 |-> <<70>>,
                                                tradeCond3 |-> <<84>>,
                                                tradeCond4 |-> <<32>> ] ] ] >> ]

TrfTradeMessageCaptureHolds ==
    [ packetSize |-> <<52, 0>>,
      deliveryFlag |-> <<11>>,
      sequenceNumber |-> <<13, 45, 2, 0>>,
      sendTime |-> [ seconds |-> <<88, 184, 228, 100>>, nanoseconds |-> <<1, 176, 195, 0>> ],
      message |-> << [ payload |-> [ tag |-> 215,
                                     body |-> [ sourceTime |-> <<88, 184, 228, 100>>,
                                                sourceTimeNs |-> <<230, 200, 185, 0>>,
                                                symbolIndex |-> <<91, 239, 0, 0>>,
                                                symbolSeqNum |-> <<145, 0, 0, 0>>,
                                                tradeId |-> <<107, 37, 6, 0>>,
                                                price |-> <<192, 115, 38, 0>>,
                                                volume |-> <<4, 0, 0, 0>>,
                                                tradeCond1 |-> <<32>>,
                                                tradeCond2 |-> <<32>>,
                                                tradeCond3 |-> <<32>>,
                                                tradeCond4 |-> <<73>> ] ] ] >> ]

(* Every recorded packet holds what the model's parser reads from it, apart from this module *)
CapturesHoldValues ==
    /\ DecodePacket(SecurityStatusMessageCapture).value = SecurityStatusMessageCaptureHolds
    /\ DecodePacket(TradeMessageCapture).value = TradeMessageCaptureHolds
    /\ DecodePacket(TrfTradeMessageCapture).value = TrfTradeMessageCaptureHolds

=============================================================================

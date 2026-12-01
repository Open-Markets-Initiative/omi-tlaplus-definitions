---------------- MODULE NyseEquities_Trades_v2_5_e_Captures ----------------
(***************************************************************************)
(* Recorded New York Stock Exchange Trades v2.5.e packets, as the bytes    *)
(* they were captured as. Each one decodes, consumes the whole packet, and *)
(* encodes back to exactly the bytes it was read from.                     *)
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

=============================================================================

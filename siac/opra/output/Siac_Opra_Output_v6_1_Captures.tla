------------------ MODULE Siac_Opra_Output_v6_1_Captures -------------------
(***************************************************************************)
(* Recorded The Securities Industry Automation Corporation Output v6.1     *)
(* packets, as the bytes they were captured as. Each one decodes, consumes *)
(* the whole packet, and encodes back to exactly the bytes it was read     *)
(* from.                                                                   *)
(***************************************************************************)
EXTENDS Siac_Opra_Output_v6_1

ControlMessageCapture ==
    << 6, 0, 34, 79, 32, 0, 21, 57, 215, 47, 1, 100, 228, 198, 108, 30,
       14, 59, 0, 5, 210, 79, 72, 78, 32, 0, 0, 0, 0, 0, 0, 0,
       0, 0 >>

EquityAndIndexLastSaleMessageCapture ==
    << 6, 0, 64, 79, 32, 0, 21, 49, 20, 92, 1, 100, 228, 198, 104, 10,
       45, 18, 0, 10, 53, 69, 97, 97, 32, 30, 0, 114, 22, 10, 40, 196,
       224, 83, 80, 89, 32, 32, 0, 84, 22, 23, 65, 0, 0, 17, 8, 0,
       0, 0, 1, 66, 0, 0, 0, 13, 0, 0, 0, 0, 0, 0, 0, 0 >>

ShortEquityAndIndexQuoteMessageCapture ==
    << 6, 0, 50, 79, 32, 0, 12, 96, 62, 190, 1, 100, 228, 198, 103, 59,
       151, 206, 0, 16, 114, 67, 113, 65, 65, 65, 11, 204, 67, 59, 147, 44,
       200, 83, 80, 89, 32, 67, 15, 24, 17, 198, 6, 240, 0, 207, 6, 254,
       0, 212 >>

Captures == { ControlMessageCapture, EquityAndIndexLastSaleMessageCapture, ShortEquityAndIndexQuoteMessageCapture }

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

---------------- MODULE TseEquities_ToSTNeT_v19_5_Captures -----------------
(***************************************************************************)
(* Recorded Japan Exchange Group ToSTNeT v19.5 packets, as the bytes they  *)
(* were captured as. Each one decodes, consumes the whole packet, and      *)
(* encodes back to exactly the bytes it was read from.                     *)
(***************************************************************************)
EXTENDS TseEquities_ToSTNeT_v19_5

ControlMessageCapture ==
    << 17, 32, 32, 32, 32, 53, 52, 48, 52, 49, 48, 48, 57, 56, 48, 50,
       54, 54, 57, 48, 53, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32,
       32, 32, 32, 32, 32, 32, 32, 32, 18, 76, 67, 32, 32, 49, 32, 49,
       52, 51, 48, 32, 32, 17 >>

ToSTNeTByIssueInformationMessageCapture ==
    << 17, 32, 32, 32, 49, 49, 54, 48, 52, 49, 48, 48, 57, 56, 48, 48,
       55, 52, 49, 48, 48, 49, 48, 48, 48, 49, 49, 49, 32, 32, 32, 32,
       32, 32, 32, 57, 48, 50, 50, 32, 18, 84, 73, 32, 32, 49, 32, 32,
       32, 32, 32, 32, 32, 32, 32, 32, 32, 48, 32, 32, 32, 32, 32, 32,
       51, 57, 48, 56, 48, 48, 48, 48, 43, 49, 52, 51, 48, 48, 48, 48,
       48, 32, 32, 32, 32, 48, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32,
       32, 49, 48, 48, 48, 32, 32, 32, 32, 32, 32, 32, 32, 51, 57, 48,
       56, 48, 48, 17 >>

Captures == { ControlMessageCapture, ToSTNeTByIssueInformationMessageCapture }

(* Every recorded packet reads, reads whole, and writes back unchanged *)
CapturesRoundTrip ==
    \A bytes \in Captures :
        LET read == DecodeUdpPacket(bytes)
        IN  /\ read.ok
            /\ read.rest = << >>
            /\ EncodeUdpPacket(read.value) = bytes

(* Every recorded packet is bytes *)
CapturesAreBytes == \A bytes \in Captures : \A i \in 1 .. Len(bytes) : bytes[i] \in Byte

=============================================================================

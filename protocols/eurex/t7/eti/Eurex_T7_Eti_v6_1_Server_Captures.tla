----------------- MODULE Eurex_T7_Eti_v6_1_Server_Captures -----------------
(***************************************************************************)
(* Recorded Eurex Exchange Enhanced Trading Interface v6.1 packets, as the *)
(* bytes they were captured as. Each one decodes, consumes the whole       *)
(* packet, encodes back to exactly the bytes it was read from, and holds   *)
(* the values another reader of the same model takes from those bytes.     *)
(***************************************************************************)
EXTENDS Eurex_T7_Eti_v6_1_Server

UserLoginResponseCapture ==
    << 32, 0, 0, 0, 35, 39, 0, 0, 53, 101, 20, 87, 157, 62, 97, 21,
       10, 1, 207, 88, 157, 62, 97, 21, 2, 0, 0, 0, 0, 0, 0, 0 >>

Captures == { UserLoginResponseCapture }

(* Every recorded packet reads, reads whole, and writes back unchanged *)
CapturesRoundTrip ==
    \A bytes \in Captures :
        LET read == DecodeServerPacket(bytes)
        IN  /\ read.ok
            /\ read.rest = << >>
            /\ EncodeServerPacket(read.value) = bytes

(* Every recorded packet is bytes *)
CapturesAreBytes == \A bytes \in Captures : \A i \in 1 .. Len(bytes) : bytes[i] \in Byte

(* The model's parser reads no value from these, which are held to the bytes that lie there: Pad2, Pad4 *)

UserLoginResponseCaptureHolds ==
    [ serverMessage |-> << [ serverPayload |-> [ tag |-> 10019,
                                                 body |-> [ pad2 |-> <<0, 0>>,
                                                            responseHeaderComp |-> [ requestTime |-> <<53, 101, 20, 87, 157, 62, 97, 21>>,
                                                                                     sendingTime |-> <<10, 1, 207, 88, 157, 62, 97, 21>>,
                                                                                     msgSeqNum |-> <<2, 0, 0, 0>>,
                                                                                     pad4 |-> <<0, 0, 0, 0>> ] ] ] ] >> ]

(* Every recorded packet holds what the model's parser reads from it, apart from this module *)
CapturesHoldValues ==
    /\ DecodeServerPacket(UserLoginResponseCapture).value = UserLoginResponseCaptureHolds

=============================================================================

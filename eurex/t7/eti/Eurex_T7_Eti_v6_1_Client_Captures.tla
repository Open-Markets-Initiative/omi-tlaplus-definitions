----------------- MODULE Eurex_T7_Eti_v6_1_Client_Captures -----------------
(***************************************************************************)
(* Recorded Eurex Exchange Enhanced Trading Interface v6.1 packets, as the *)
(* bytes they were captured as. Each one decodes, consumes the whole       *)
(* packet, encodes back to exactly the bytes it was read from, and holds   *)
(* the values another reader of the same model takes from those bytes.     *)
(***************************************************************************)
EXTENDS Eurex_T7_Eti_v6_1_Client

HeartbeatCapture ==
    << 16, 0, 0, 0, 27, 39, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 >>

RetransmitMeMessageRequestCapture ==
    << 64, 0, 0, 0, 42, 39, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0,
       3, 0, 0, 0, 225, 25, 0, 0, 255, 255, 255, 255, 2, 0, 4, 0,
       0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0,
       0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 >>

Captures == { HeartbeatCapture, RetransmitMeMessageRequestCapture }

(* Every recorded packet reads, reads whole, and writes back unchanged *)
CapturesRoundTrip ==
    \A bytes \in Captures :
        LET read == DecodeClientPacket(bytes)
        IN  /\ read.ok
            /\ read.rest = << >>
            /\ EncodeClientPacket(read.value) = bytes

(* Every recorded packet is bytes *)
CapturesAreBytes == \A bytes \in Captures : \A i \in 1 .. Len(bytes) : bytes[i] \in Byte

(* The model's parser reads no value from these, which are held to the bytes that lie there: Pad2, Pad1 *)

HeartbeatCaptureHolds ==
    [ clientMessage |-> << [ clientPayload |-> [ tag |-> 10011, body |-> [ networkMsgId |-> <<0, 0, 0, 0, 0, 0, 0, 0>>, pad2 |-> <<0, 0>> ] ] ] >> ]

RetransmitMeMessageRequestCaptureHolds ==
    [ clientMessage |-> << [ clientPayload |-> [ tag |-> 10026,
                                                 body |-> [ networkMsgId |-> <<0, 0, 0, 0, 0, 0, 0, 0>>,
                                                            pad2 |-> <<0, 0>>,
                                                            requestHeaderComp |-> [ msgSeqNum |-> <<3, 0, 0, 0>>, senderSubId |-> <<225, 25, 0, 0>> ],
                                                            subscriptionScope |-> <<255, 255, 255, 255>>,
                                                            partitionId |-> <<2, 0>>,
                                                            refApplId |-> <<4>>,
                                                            applBegMsgId |-> <<0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0>>,
                                                            applEndMsgId |-> <<0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0>>,
                                                            pad1 |-> <<0>> ] ] ] >> ]

(* Every recorded packet holds what the model's parser reads from it, apart from this module *)
CapturesHoldValues ==
    /\ DecodeClientPacket(HeartbeatCapture).value = HeartbeatCaptureHolds
    /\ DecodeClientPacket(RetransmitMeMessageRequestCapture).value = RetransmitMeMessageRequestCaptureHolds

=============================================================================

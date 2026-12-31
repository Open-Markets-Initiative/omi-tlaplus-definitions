-------------- MODULE NsmEquities_Orders_v5_0_Client_Captures --------------
(***************************************************************************)
(* Recorded National Association of Securities Dealers Automated           *)
(* Quotations (Nasdaq) Orders v5.0 packets, as the bytes they were         *)
(* captured as. Each one decodes, consumes the whole packet, encodes back  *)
(* to exactly the bytes it was read from, and holds the values another     *)
(* reader of the same model takes from those bytes.                        *)
(***************************************************************************)
EXTENDS NsmEquities_Orders_v5_0_Client

CancelOrderMessageCapture ==
    << 0, 10, 85, 88, 0, 117, 46, 113, 0, 0, 0, 0 >>

ClientHeartbeatCapture ==
    << 0, 1, 82 >>

EnterOrderMessageCapture ==
    << 0, 54, 85, 79, 0, 0, 0, 113, 84, 0, 0, 0, 225, 67, 86, 76,
       84, 32, 32, 32, 32, 0, 0, 0, 0, 0, 9, 157, 184, 48, 89, 65,
       78, 78, 72, 56, 70, 85, 66, 56, 73, 86, 32, 32, 32, 32, 32, 32,
       0, 6, 5, 2, 76, 73, 77, 69 >>

Captures == { CancelOrderMessageCapture, ClientHeartbeatCapture, EnterOrderMessageCapture }

(* Every recorded packet reads, reads whole, and writes back unchanged *)
CapturesRoundTrip ==
    \A bytes \in Captures :
        LET read == DecodeClientPacket(bytes)
        IN  /\ read.ok
            /\ read.rest = << >>
            /\ EncodeClientPacket(read.value) = bytes

(* Every recorded packet is bytes *)
CapturesAreBytes == \A bytes \in Captures : \A i \in 1 .. Len(bytes) : bytes[i] \in Byte

CancelOrderMessageCaptureHolds ==
    [ clientSoupBinTcpPacket |-> << [ clientPayload |-> [ tag |-> 85,
                                                          body |-> [ unsequencedMessage |-> [ tag |-> 88,
                                                                                              body |-> [ userRefNum |-> <<0, 117, 46, 113>>,
                                                                                                         quantity |-> <<0, 0, 0, 0>>,
                                                                                                         cancelOrderMessageTail |-> WithoutCancelOrderMessageTail ] ] ] ] ] >> ]

ClientHeartbeatCaptureHolds ==
    [ clientSoupBinTcpPacket |-> << [ clientPayload |-> [ tag |-> 82, body |-> [empty |-> 0] ] ] >> ]

EnterOrderMessageCaptureHolds ==
    [ clientSoupBinTcpPacket |-> << [ clientPayload |-> [ tag |-> 85,
                                                          body |-> [ unsequencedMessage |-> [ tag |-> 79,
                                                                                              body |-> [ userRefNum |-> <<0, 0, 0, 113>>,
                                                                                                         side |-> <<84>>,
                                                                                                         quantity |-> <<0, 0, 0, 225>>,
                                                                                                         symbol |-> <<67, 86, 76, 84, 32, 32, 32, 32>>,
                                                                                                         price |-> <<0, 0, 0, 0, 0, 9, 157, 184>>,
                                                                                                         timeInForce |-> <<48>>,
                                                                                                         display |-> <<89>>,
                                                                                                         capacity |-> <<65>>,
                                                                                                         interMarketSweepEligibility |-> <<78>>,
                                                                                                         crossType |-> <<78>>,
                                                                                                         clordid |-> <<72, 56, 70, 85, 66, 56, 73, 86, 32, 32, 32, 32, 32, 32>>,
                                                                                                         enterOrderAppendage |-> << [ enterOrderOptionalValue |-> [ tag |-> 2, body |-> [ firm |-> <<76, 73, 77, 69>> ] ] ] >> ] ] ] ] ] >> ]

(* Every recorded packet holds what the model's parser reads from it, apart from this module *)
CapturesHoldValues ==
    /\ DecodeClientPacket(CancelOrderMessageCapture).value = CancelOrderMessageCaptureHolds
    /\ DecodeClientPacket(ClientHeartbeatCapture).value = ClientHeartbeatCaptureHolds
    /\ DecodeClientPacket(EnterOrderMessageCapture).value = EnterOrderMessageCaptureHolds

=============================================================================

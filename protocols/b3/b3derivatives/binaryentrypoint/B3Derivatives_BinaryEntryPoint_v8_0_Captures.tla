----------- MODULE B3Derivatives_BinaryEntryPoint_v8_0_Captures ------------
(***************************************************************************)
(* Recorded Brasil, Bolsa, Balcão Binary Entry Point v8.0 packets, as the  *)
(* bytes they were captured as. Each one decodes, consumes the whole       *)
(* packet, encodes back to exactly the bytes it was read from, and holds   *)
(* the values another reader of the same model takes from those bytes.     *)
(***************************************************************************)
EXTENDS B3Derivatives_BinaryEntryPoint_v8_0

EstablishAckMessageCapture ==
    << 48, 0, 80, 235, 36, 0, 5, 0, 1, 0, 2, 0, 8, 225, 245, 5,
       167, 18, 159, 46, 143, 1, 0, 0, 64, 233, 197, 80, 242, 13, 203, 23,
       232, 3, 0, 0, 0, 0, 0, 0, 20, 3, 0, 0, 118, 1, 0, 0 >>

EstablishRejectMessageCapture ==
    << 38, 0, 80, 235, 26, 0, 6, 0, 1, 0, 2, 0, 8, 225, 245, 5,
       167, 18, 159, 46, 143, 1, 0, 0, 0, 113, 72, 79, 242, 13, 203, 23,
       9, 0, 118, 1, 0, 0 >>

NegotiateRejectMessageCapture ==
    << 48, 0, 80, 235, 36, 0, 3, 0, 1, 0, 2, 0, 8, 225, 245, 5,
       22, 198, 239, 46, 143, 1, 0, 0, 192, 239, 141, 77, 242, 13, 203, 23,
       45, 0, 0, 0, 3, 0, 0, 0, 167, 18, 159, 46, 143, 1, 0, 0 >>

RetransmissionMessageCapture ==
    << 32, 0, 80, 235, 20, 0, 13, 0, 1, 0, 2, 0, 8, 225, 245, 5,
       64, 60, 111, 215, 93, 16, 203, 23, 140, 4, 0, 0, 5, 0, 0, 0 >>

RetransmitRejectMessageCapture ==
    << 25, 0, 80, 235, 13, 0, 14, 0, 1, 0, 2, 0, 8, 225, 245, 5,
       0, 104, 133, 172, 94, 16, 203, 23, 0 >>

SequenceMessageCapture ==
    << 16, 0, 80, 235, 4, 0, 9, 0, 1, 0, 2, 0, 159, 1, 0, 0 >>

TerminateMessageCapture ==
    << 25, 0, 80, 235, 13, 0, 7, 0, 1, 0, 2, 0, 8, 225, 245, 5,
       22, 198, 239, 46, 143, 1, 0, 0, 2 >>

Captures == { EstablishAckMessageCapture, EstablishRejectMessageCapture, NegotiateRejectMessageCapture, RetransmissionMessageCapture, RetransmitRejectMessageCapture, SequenceMessageCapture, TerminateMessageCapture }

(* Every recorded packet reads, reads whole, and writes back unchanged *)
CapturesRoundTrip ==
    \A bytes \in Captures :
        LET read == DecodePacket(bytes)
        IN  /\ read.ok
            /\ read.rest = << >>
            /\ EncodePacket(read.value) = bytes

(* Every recorded packet is bytes *)
CapturesAreBytes == \A bytes \in Captures : \A i \in 1 .. Len(bytes) : bytes[i] \in Byte

(* The model's parser reads no value from these, which are held to the bytes that lie there: Offset 21 Padding 1, Offset 25 Padding 3 *)

EstablishAckMessageCaptureHolds ==
    [ simpleOpenFrame |-> << [ encodingType |-> <<80, 235>>,
                               blockLength |-> <<36, 0>>,
                               schemaId |-> <<1, 0>>,
                               version |-> <<2, 0>>,
                               payload |-> [ tag |-> 5,
                                             body |-> [ sessionId |-> <<8, 225, 245, 5>>,
                                                        sessionVerId |-> <<167, 18, 159, 46, 143, 1, 0, 0>>,
                                                        requestTimestamp |-> <<64, 233, 197, 80, 242, 13, 203, 23>>,
                                                        keepAliveInterval |-> <<232, 3, 0, 0, 0, 0, 0, 0>>,
                                                        nextSeqNo |-> <<20, 3, 0, 0>>,
                                                        lastIncomingSeqNo |-> <<118, 1, 0, 0>> ] ] ] >> ]

EstablishRejectMessageCaptureHolds ==
    [ simpleOpenFrame |-> << [ encodingType |-> <<80, 235>>,
                               blockLength |-> <<26, 0>>,
                               schemaId |-> <<1, 0>>,
                               version |-> <<2, 0>>,
                               payload |-> [ tag |-> 6,
                                             body |-> [ sessionId |-> <<8, 225, 245, 5>>,
                                                        sessionVerId |-> <<167, 18, 159, 46, 143, 1, 0, 0>>,
                                                        requestTimestamp |-> <<0, 113, 72, 79, 242, 13, 203, 23>>,
                                                        establishmentRejectCode |-> <<9>>,
                                                        offset21Padding1 |-> <<0>>,
                                                        lastIncomingSeqNoOptional |-> <<118, 1, 0, 0>> ] ] ] >> ]

NegotiateRejectMessageCaptureHolds ==
    [ simpleOpenFrame |-> << [ encodingType |-> <<80, 235>>,
                               blockLength |-> <<36, 0>>,
                               schemaId |-> <<1, 0>>,
                               version |-> <<2, 0>>,
                               payload |-> [ tag |-> 3,
                                             body |-> [ sessionId |-> <<8, 225, 245, 5>>,
                                                        sessionVerId |-> <<22, 198, 239, 46, 143, 1, 0, 0>>,
                                                        requestTimestamp |-> <<192, 239, 141, 77, 242, 13, 203, 23>>,
                                                        enteringFirmOptional |-> <<45, 0, 0, 0>>,
                                                        negotiationRejectCode |-> <<3>>,
                                                        offset25Padding3 |-> <<0, 0, 0>>,
                                                        currentSessionVerId |-> <<167, 18, 159, 46, 143, 1, 0, 0>> ] ] ] >> ]

RetransmissionMessageCaptureHolds ==
    [ simpleOpenFrame |-> << [ encodingType |-> <<80, 235>>,
                               blockLength |-> <<20, 0>>,
                               schemaId |-> <<1, 0>>,
                               version |-> <<2, 0>>,
                               payload |-> [ tag |-> 13,
                                             body |-> [ sessionId |-> <<8, 225, 245, 5>>,
                                                        requestTimestamp |-> <<64, 60, 111, 215, 93, 16, 203, 23>>,
                                                        nextSeqNo |-> <<140, 4, 0, 0>>,
                                                        count |-> <<5, 0, 0, 0>> ] ] ] >> ]

RetransmitRejectMessageCaptureHolds ==
    [ simpleOpenFrame |-> << [ encodingType |-> <<80, 235>>,
                               blockLength |-> <<13, 0>>,
                               schemaId |-> <<1, 0>>,
                               version |-> <<2, 0>>,
                               payload |-> [ tag |-> 14,
                                             body |-> [ sessionId |-> <<8, 225, 245, 5>>,
                                                        requestTimestamp |-> <<0, 104, 133, 172, 94, 16, 203, 23>>,
                                                        retransmitRejectCode |-> <<0>> ] ] ] >> ]

SequenceMessageCaptureHolds ==
    [ simpleOpenFrame |-> << [ encodingType |-> <<80, 235>>,
                               blockLength |-> <<4, 0>>,
                               schemaId |-> <<1, 0>>,
                               version |-> <<2, 0>>,
                               payload |-> [ tag |-> 9, body |-> [ nextSeqNo |-> <<159, 1, 0, 0>> ] ] ] >> ]

TerminateMessageCaptureHolds ==
    [ simpleOpenFrame |-> << [ encodingType |-> <<80, 235>>,
                               blockLength |-> <<13, 0>>,
                               schemaId |-> <<1, 0>>,
                               version |-> <<2, 0>>,
                               payload |-> [ tag |-> 7,
                                             body |-> [ sessionId |-> <<8, 225, 245, 5>>,
                                                        sessionVerId |-> <<22, 198, 239, 46, 143, 1, 0, 0>>,
                                                        terminationCode |-> <<2>> ] ] ] >> ]

(* Every recorded packet holds what the model's parser reads from it, apart from this module *)
CapturesHoldValues ==
    /\ DecodePacket(EstablishAckMessageCapture).value = EstablishAckMessageCaptureHolds
    /\ DecodePacket(EstablishRejectMessageCapture).value = EstablishRejectMessageCaptureHolds
    /\ DecodePacket(NegotiateRejectMessageCapture).value = NegotiateRejectMessageCaptureHolds
    /\ DecodePacket(RetransmissionMessageCapture).value = RetransmissionMessageCaptureHolds
    /\ DecodePacket(RetransmitRejectMessageCapture).value = RetransmitRejectMessageCaptureHolds
    /\ DecodePacket(SequenceMessageCapture).value = SequenceMessageCaptureHolds
    /\ DecodePacket(TerminateMessageCapture).value = TerminateMessageCaptureHolds

=============================================================================

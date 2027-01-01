------ MODULE BzxEquities_MulticastDepthOfBook_Spin_v2_20_4_Captures -------
(***************************************************************************)
(* Recorded Chicago Board Options Exchange Multicast Depth Of Book v2.20.4 *)
(* packets, as the bytes they were captured as. Each one decodes, consumes *)
(* the whole packet, encodes back to exactly the bytes it was read from,   *)
(* and holds the values another reader of the same model takes from those  *)
(* bytes.                                                                  *)
(***************************************************************************)
EXTENDS BzxEquities_MulticastDepthOfBook_Spin_v2_20_4

LoginMessageCapture ==
    << 30, 0, 1, 0, 0, 0, 0, 0, 22, 1, 48, 48, 50, 51, 66, 65,
       84, 83, 32, 32, 115, 49, 98, 97, 116, 115, 32, 32, 32, 32 >>

LoginResponseMessageCapture ==
    << 11, 0, 1, 0, 0, 0, 0, 0, 3, 2, 65 >>

SpinFinishedMessageCapture ==
    << 20, 0, 2, 0, 0, 0, 0, 0, 6, 32, 178, 38, 1, 0, 6, 131,
       56, 1, 0, 0 >>

SpinImageAvailableMessageCapture ==
    << 14, 0, 1, 0, 0, 0, 0, 0, 6, 128, 56, 1, 0, 0 >>

SpinRequestMessageCapture ==
    << 14, 0, 1, 0, 0, 0, 0, 0, 6, 129, 56, 1, 0, 0 >>

SpinResponseMessageCapture ==
    << 19, 0, 1, 0, 0, 0, 0, 0, 11, 130, 56, 1, 0, 0, 0, 0,
       0, 0, 65 >>

TimeMessageCapture ==
    << 20, 0, 2, 0, 0, 0, 0, 0, 6, 32, 178, 38, 1, 0, 6, 131,
       56, 1, 0, 0 >>

Captures == { LoginMessageCapture, LoginResponseMessageCapture, SpinFinishedMessageCapture, SpinImageAvailableMessageCapture, SpinRequestMessageCapture, SpinResponseMessageCapture, TimeMessageCapture }

(* Every recorded packet reads, reads whole, and writes back unchanged *)
CapturesRoundTrip ==
    \A bytes \in Captures :
        LET read == DecodePacket(bytes)
        IN  /\ read.ok
            /\ read.rest = << >>
            /\ EncodePacket(read.value) = bytes

(* Every recorded packet is bytes *)
CapturesAreBytes == \A bytes \in Captures : \A i \in 1 .. Len(bytes) : bytes[i] \in Byte

LoginMessageCaptureHolds ==
    [ length |-> <<30, 0>>,
      unit |-> <<0>>,
      sequence |-> <<0, 0, 0, 0>>,
      message |-> << [ payload |-> [ tag |-> 1,
                                     body |-> [ sessionSubId |-> <<48, 48, 50, 51>>,
                                                username |-> <<66, 65, 84, 83>>,
                                                filler |-> <<32, 32>>,
                                                password |-> <<115, 49, 98, 97, 116, 115, 32, 32, 32, 32>> ] ] ] >> ]

LoginResponseMessageCaptureHolds ==
    [ length |-> <<11, 0>>,
      unit |-> <<0>>,
      sequence |-> <<0, 0, 0, 0>>,
      message |-> << [ payload |-> [ tag |-> 2, body |-> [ loginResponseStatus |-> <<65>> ] ] ] >> ]

SpinFinishedMessageCaptureHolds ==
    [ length |-> <<20, 0>>,
      unit |-> <<0>>,
      sequence |-> <<0, 0, 0, 0>>,
      message |-> << [ payload |-> [ tag |-> 32, body |-> [ time |-> <<178, 38, 1, 0>> ] ] ],
                     [ payload |-> [ tag |-> 131, body |-> [ sequence |-> <<56, 1, 0, 0>> ] ] ] >> ]

SpinImageAvailableMessageCaptureHolds ==
    [ length |-> <<14, 0>>,
      unit |-> <<0>>,
      sequence |-> <<0, 0, 0, 0>>,
      message |-> << [ payload |-> [ tag |-> 128, body |-> [ sequence |-> <<56, 1, 0, 0>> ] ] ] >> ]

SpinRequestMessageCaptureHolds ==
    [ length |-> <<14, 0>>,
      unit |-> <<0>>,
      sequence |-> <<0, 0, 0, 0>>,
      message |-> << [ payload |-> [ tag |-> 129, body |-> [ sequence |-> <<56, 1, 0, 0>> ] ] ] >> ]

SpinResponseMessageCaptureHolds ==
    [ length |-> <<19, 0>>,
      unit |-> <<0>>,
      sequence |-> <<0, 0, 0, 0>>,
      message |-> << [ payload |-> [ tag |-> 130,
                                     body |-> [ sequence |-> <<56, 1, 0, 0>>, orderCount |-> <<0, 0, 0, 0>>, spinResponseStatus |-> <<65>> ] ] ] >> ]

TimeMessageCaptureHolds ==
    [ length |-> <<20, 0>>,
      unit |-> <<0>>,
      sequence |-> <<0, 0, 0, 0>>,
      message |-> << [ payload |-> [ tag |-> 32, body |-> [ time |-> <<178, 38, 1, 0>> ] ] ],
                     [ payload |-> [ tag |-> 131, body |-> [ sequence |-> <<56, 1, 0, 0>> ] ] ] >> ]

(* Every recorded packet holds what the model's parser reads from it, apart from this module *)
CapturesHoldValues ==
    /\ DecodePacket(LoginMessageCapture).value = LoginMessageCaptureHolds
    /\ DecodePacket(LoginResponseMessageCapture).value = LoginResponseMessageCaptureHolds
    /\ DecodePacket(SpinFinishedMessageCapture).value = SpinFinishedMessageCaptureHolds
    /\ DecodePacket(SpinImageAvailableMessageCapture).value = SpinImageAvailableMessageCaptureHolds
    /\ DecodePacket(SpinRequestMessageCapture).value = SpinRequestMessageCaptureHolds
    /\ DecodePacket(SpinResponseMessageCapture).value = SpinResponseMessageCaptureHolds
    /\ DecodePacket(TimeMessageCapture).value = TimeMessageCaptureHolds

=============================================================================

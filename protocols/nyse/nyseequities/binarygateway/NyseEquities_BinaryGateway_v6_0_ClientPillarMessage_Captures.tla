---- MODULE NyseEquities_BinaryGateway_v6_0_ClientPillarMessage_Captures ----
(***************************************************************************)
(* Recorded New York Stock Exchange Binary Gateway v6.0 packets, as the    *)
(* bytes they were captured as. Each one decodes, consumes the whole       *)
(* packet, encodes back to exactly the bytes it was read from, and holds   *)
(* the values another reader of the same model takes from those bytes.     *)
(***************************************************************************)
EXTENDS NyseEquities_BinaryGateway_v6_0_ClientPillarMessage

LoginMessageCapture ==
    << 1, 2, 76, 0, 84, 69, 83, 84, 85, 83, 69, 82, 32, 32, 32, 32,
       32, 32, 32, 32, 112, 97, 115, 115, 119, 111, 114, 100, 32, 32, 32, 32,
       32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32,
       32, 32, 32, 32, 65, 82, 67, 88, 49, 46, 49, 32, 32, 32, 32, 32,
       32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32 >>

NewOrderSingleAndCancelReplaceRequestMessageCapture ==
    << 5, 9, 138, 0, 1, 0, 0, 0, 1, 1, 0, 15, 1, 0, 0, 0,
       0, 0, 0, 0, 0, 0, 0, 0, 0, 122, 17, 174, 166, 243, 134, 24,
       64, 2, 106, 0, 233, 3, 0, 0, 84, 69, 83, 84, 0, 0, 0, 0,
       0, 233, 3, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0,
       0, 0, 0, 64, 224, 64, 17, 0, 34, 64, 66, 24, 61, 0, 0, 0,
       0, 44, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0,
       0, 65, 2, 41, 0, 0, 0, 0, 0, 0, 100, 0, 0, 0, 0, 0,
       0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0,
       0, 0, 0, 0, 0, 0, 0, 0, 0, 0 >>

OpenCapture ==
    << 5, 2, 30, 0, 1, 0, 0, 0, 1, 1, 0, 15, 1, 0, 0, 0,
       0, 0, 0, 0, 255, 224, 245, 5, 0, 0, 0, 0, 2, 0 >>

Captures == { LoginMessageCapture, NewOrderSingleAndCancelReplaceRequestMessageCapture, OpenCapture }

(* Every recorded packet reads, reads whole, and writes back unchanged *)
CapturesRoundTrip ==
    \A bytes \in Captures :
        LET read == DecodeClientPillarMessage(bytes)
        IN  /\ read.ok
            /\ read.rest = << >>
            /\ EncodeClientPillarMessage(read.value) = bytes

(* Every recorded packet is bytes *)
CapturesAreBytes == \A bytes \in Captures : \A i \in 1 .. Len(bytes) : bytes[i] \in Byte

(* The model's parser reads no value from these, which are held to the bytes that lie there: Reserved 4, Reserved 8 *)

LoginMessageCaptureHolds ==
    [ clientMessage |-> [ tag |-> 513,
                          body |-> [ username |-> <<84, 69, 83, 84, 85, 83, 69, 82, 32, 32, 32, 32, 32, 32, 32, 32>>,
                                     password |-> <<112, 97, 115, 115, 119, 111, 114, 100, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32>>,
                                     mic |-> <<65, 82, 67, 88>>,
                                     version |-> <<49, 46, 49, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32>> ] ] ]

NewOrderSingleAndCancelReplaceRequestMessageCaptureHolds ==
    [ clientMessage |-> [ tag |-> 2309,
                          body |-> [ seqMsgId |-> [ streamId |-> [ sess |-> <<1, 0, 0, 0>>, value |-> <<1, 1, 0, 15>> ],
                                                    seq |-> <<1, 0, 0, 0, 0, 0, 0, 0>> ],
                                     reserved4 |-> <<0, 0, 0, 0>>,
                                     timestamp |-> <<0, 122, 17, 174, 166, 243, 134, 24>>,
                                     clientSequencedMessage |-> [ tag |-> 576,
                                                                  body |-> [ symbolId |-> <<233, 3, 0, 0>>,
                                                                             mpid |-> <<84, 69, 83, 84>>,
                                                                             mmid |-> <<0, 0, 0, 0>>,
                                                                             mpsubid1 |-> <<0>>,
                                                                             clOrdId |-> <<233, 3, 0, 0, 0, 0, 0, 0>>,
                                                                             origClOrdId |-> <<0, 0, 0, 0, 0, 0, 0, 0>>,
                                                                             bitfieldOrderInstructions |-> <<0, 0, 64, 224, 64, 17, 0, 34>>,
                                                                             price |-> <<64, 66, 24, 61, 0, 0, 0, 0>>,
                                                                             orderQty |-> <<44, 1, 0, 0>>,
                                                                             minQty |-> <<0, 0, 0, 0>>,
                                                                             userData |-> <<0, 0, 0, 0, 0, 0, 0, 0>>,
                                                                             seqMsgLengthChoice |-> [ tag |-> 106,
                                                                                                      body |-> [ subMsgHeader |-> [ subMsgType |-> <<65, 2>>, subMsgLength |-> <<41, 0>> ],
                                                                                                                 deliverToCompId |-> <<0, 0, 0, 0, 0>>,
                                                                                                                 maxFloor |-> <<100, 0, 0, 0>>,
                                                                                                                 locateBroker |-> <<0, 0, 0, 0>>,
                                                                                                                 reserved8 |-> <<0, 0, 0, 0, 0, 0, 0, 0>>,
                                                                                                                 offsetPrice |-> <<0, 0, 0, 0, 0, 0, 0, 0>>,
                                                                                                                 effectiveTime |-> <<0, 0, 0, 0, 0, 0, 0, 0>> ] ] ] ] ] ] ]

OpenCaptureHolds ==
    [ clientMessage |-> [ tag |-> 517,
                          body |-> [ streamId |-> [ sess |-> <<1, 0, 0, 0>>, value |-> <<1, 1, 0, 15>> ],
                                     startSeq |-> <<1, 0, 0, 0, 0, 0, 0, 0>>,
                                     endSeq |-> <<255, 224, 245, 5, 0, 0, 0, 0>>,
                                     access |-> <<2>>,
                                     mode |-> <<0>> ] ] ]

(* Every recorded packet holds what the model's parser reads from it, apart from this module *)
CapturesHoldValues ==
    /\ DecodeClientPillarMessage(LoginMessageCapture).value = LoginMessageCaptureHolds
    /\ DecodeClientPillarMessage(NewOrderSingleAndCancelReplaceRequestMessageCapture).value = NewOrderSingleAndCancelReplaceRequestMessageCaptureHolds
    /\ DecodeClientPillarMessage(OpenCapture).value = OpenCaptureHolds

=============================================================================

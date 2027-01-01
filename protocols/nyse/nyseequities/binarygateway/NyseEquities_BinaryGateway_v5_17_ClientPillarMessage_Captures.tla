---- MODULE NyseEquities_BinaryGateway_v5_17_ClientPillarMessage_Captures ----
(***************************************************************************)
(* Recorded New York Stock Exchange Binary Gateway v5.17 packets, as the   *)
(* bytes they were captured as. Each one decodes, consumes the whole       *)
(* packet, encodes back to exactly the bytes it was read from, and holds   *)
(* the values another reader of the same model takes from those bytes.     *)
(***************************************************************************)
EXTENDS NyseEquities_BinaryGateway_v5_17_ClientPillarMessage

NewOrderSingleAndCancelReplaceRequestMessageCapture ==
    << 5, 9, 97, 0, 81, 5, 0, 66, 71, 87, 104, 129, 116, 129, 6, 0,
       0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0,
       64, 2, 65, 0, 242, 220, 0, 0, 65, 65, 65, 65, 0, 0, 0, 0,
       0, 148, 11, 52, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0,
       0, 0, 0, 64, 32, 97, 0, 0, 50, 192, 13, 145, 110, 0, 0, 0,
       0, 100, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0,
       0 >>

Captures == { NewOrderSingleAndCancelReplaceRequestMessageCapture }

(* Every recorded packet reads, reads whole, and writes back unchanged *)
CapturesRoundTrip ==
    \A bytes \in Captures :
        LET read == DecodeClientPillarMessage(bytes)
        IN  /\ read.ok
            /\ read.rest = << >>
            /\ EncodeClientPillarMessage(read.value) = bytes

(* Every recorded packet is bytes *)
CapturesAreBytes == \A bytes \in Captures : \A i \in 1 .. Len(bytes) : bytes[i] \in Byte

(* The model's parser reads no value from these, which are held to the bytes that lie there: Reserved 4 *)

NewOrderSingleAndCancelReplaceRequestMessageCaptureHolds ==
    [ clientMessage |-> [ tag |-> 2309,
                          body |-> [ seqMsgId |-> [ streamId |-> [ sess |-> <<81, 5, 0, 66>>, value |-> <<71, 87, 104, 129>> ],
                                                    seq |-> <<116, 129, 6, 0, 0, 0, 0, 0>> ],
                                     reserved4 |-> <<0, 0, 0, 0>>,
                                     timestamp |-> <<0, 0, 0, 0, 0, 0, 0, 0>>,
                                     clientSequencedMessage |-> [ tag |-> 576,
                                                                  body |-> [ symbolId |-> <<242, 220, 0, 0>>,
                                                                             mpid |-> <<65, 65, 65, 65>>,
                                                                             mmid |-> <<0, 0, 0, 0>>,
                                                                             mpsubid1 |-> <<0>>,
                                                                             clOrdId |-> <<148, 11, 52, 0, 0, 0, 0, 0>>,
                                                                             origClOrdId |-> <<0, 0, 0, 0, 0, 0, 0, 0>>,
                                                                             bitfieldOrderInstructions |-> <<0, 0, 64, 32, 97, 0, 0, 50>>,
                                                                             price |-> <<192, 13, 145, 110, 0, 0, 0, 0>>,
                                                                             orderQty |-> <<100, 0, 0, 0>>,
                                                                             minQty |-> <<0, 0, 0, 0>>,
                                                                             userData |-> <<0, 0, 0, 0, 0, 0, 0, 0>>,
                                                                             seqMsgLengthChoice |-> [ tag |-> 65, body |-> [empty |-> 0] ] ] ] ] ] ]

(* Every recorded packet holds what the model's parser reads from it, apart from this module *)
CapturesHoldValues ==
    /\ DecodeClientPillarMessage(NewOrderSingleAndCancelReplaceRequestMessageCapture).value = NewOrderSingleAndCancelReplaceRequestMessageCaptureHolds

=============================================================================

-------------- MODULE Cme_Globex_iLink3_v8_5_Client_Captures ---------------
(***************************************************************************)
(* Recorded CME Group iLink 3 v8.5 packets, as the bytes they were         *)
(* captured as. Each one decodes, consumes the whole packet, encodes back  *)
(* to exactly the bytes it was read from, and holds the values another     *)
(* reader of the same model takes from those bytes.                        *)
(***************************************************************************)
EXTENDS Cme_Globex_iLink3_v8_5_Client

QuoteCancelCapture ==
    << 80, 0, 254, 202, 52, 0, 16, 2, 8, 0, 5, 0, 1, 0, 0, 0,
       0, 0, 0, 0, 196, 159, 157, 33, 98, 8, 2, 22, 0, 2, 0, 0,
       0, 84, 83, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0,
       0, 0, 0, 0, 0, 85, 83, 0, 0, 0, 100, 0, 0, 0, 4, 255,
       10, 0, 1, 91, 78, 47, 65, 93, 0, 255, 255, 255, 127, 10, 0, 0 >>

SequenceCapture ==
    << 26, 0, 254, 202, 14, 0, 250, 1, 8, 0, 5, 0, 31, 243, 215, 247,
       79, 162, 5, 0, 3, 0, 0, 0, 1, 0 >>

Captures == { QuoteCancelCapture, SequenceCapture }

(* Every recorded packet reads, reads whole, and writes back unchanged *)
CapturesRoundTrip ==
    \A bytes \in Captures :
        LET read == DecodeClientPacket(bytes)
        IN  /\ read.ok
            /\ read.rest = << >>
            /\ EncodeClientPacket(read.value) = bytes

(* Every recorded packet is bytes *)
CapturesAreBytes == \A bytes \in Captures : \A i \in 1 .. Len(bytes) : bytes[i] \in Byte

QuoteCancelCaptureHolds ==
    [ clientSimpleOpenFrame |-> << [ encodingType |-> <<254, 202>>,
                                     blockLength |-> <<52, 0>>,
                                     schemaId |-> <<8, 0>>,
                                     version |-> <<5, 0>>,
                                     clientPayload |-> [ tag |-> 528,
                                                         body |-> [ partyDetailsListReqId |-> <<1, 0, 0, 0, 0, 0, 0, 0>>,
                                                                    sendingTimeEpoch |-> <<196, 159, 157, 33, 98, 8, 2, 22>>,
                                                                    manualOrderIndicator |-> <<0>>,
                                                                    seqNum |-> <<2, 0, 0, 0>>,
                                                                    senderId |-> <<84, 83, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0>>,
                                                                    location |-> <<85, 83, 0, 0, 0>>,
                                                                    quoteId |-> <<100, 0, 0, 0>>,
                                                                    quoteCancelType |-> <<4>>,
                                                                    liquidityFlag |-> <<255>>,
                                                                    quoteCancelEntriesGroups |-> [ blockLength |-> <<10, 0>>,
                                                                                                   quoteCancelEntriesGroup |-> << [ securityGroup |-> <<91, 78, 47, 65, 93, 0>>, securityIdOptional |-> <<255, 255, 255, 127>> ] >> ],
                                                                    quoteCancelSetsGroups |-> [ blockLength |-> <<10, 0>>, quoteCancelSetsGroup |-> << >> ] ] ] ] >> ]

SequenceCaptureHolds ==
    [ clientSimpleOpenFrame |-> << [ encodingType |-> <<254, 202>>,
                                     blockLength |-> <<14, 0>>,
                                     schemaId |-> <<8, 0>>,
                                     version |-> <<5, 0>>,
                                     clientPayload |-> [ tag |-> 506,
                                                         body |-> [ uuid |-> <<31, 243, 215, 247, 79, 162, 5, 0>>,
                                                                    nextSeqNo |-> <<3, 0, 0, 0>>,
                                                                    faultToleranceIndicator |-> <<1>>,
                                                                    keepAliveIntervalLapsed |-> <<0>> ] ] ] >> ]

(* Every recorded packet holds what the model's parser reads from it, apart from this module *)
CapturesHoldValues ==
    /\ DecodeClientPacket(QuoteCancelCapture).value = QuoteCancelCaptureHolds
    /\ DecodeClientPacket(SequenceCapture).value = SequenceCaptureHolds

=============================================================================

--------- MODULE CfeFutures_MulticastDepthOfBook_v1_1_12_Captures ----------
(***************************************************************************)
(* Recorded Chicago Board Options Exchange Futures Multicast Depth Of Book *)
(* v1.1.12 packets, as the bytes they were captured as. Each one decodes,  *)
(* consumes the whole packet, encodes back to exactly the bytes it was     *)
(* read from, and holds the values another reader of the same model takes  *)
(* from those bytes.                                                       *)
(***************************************************************************)
EXTENDS CfeFutures_MulticastDepthOfBook_v1_1_12

FuturesInstrumentDefinitionMessageCapture ==
    << 73, 0, 1, 2, 0, 0, 0, 0, 65, 187, 232, 93, 157, 13, 48, 48,
       48, 52, 121, 106, 207, 170, 37, 96, 90, 65, 77, 66, 49, 32, 0, 125,
       98, 52, 1, 50, 0, 84, 196, 9, 0, 0, 0, 0, 0, 0, 2, 45,
       0, 0, 0, 0, 0, 255, 255, 255, 255, 48, 48, 48, 52, 82, 57, 1,
       0, 0, 0, 48, 48, 48, 52, 121, 90 >>

Captures == { FuturesInstrumentDefinitionMessageCapture }

(* Every recorded packet reads, reads whole, and writes back unchanged *)
CapturesRoundTrip ==
    \A bytes \in Captures :
        LET read == DecodePacket(bytes)
        IN  /\ read.ok
            /\ read.rest = << >>
            /\ EncodePacket(read.value) = bytes

(* Every recorded packet is bytes *)
CapturesAreBytes == \A bytes \in Captures : \A i \in 1 .. Len(bytes) : bytes[i] \in Byte

FuturesInstrumentDefinitionMessageCaptureHolds ==
    [ length |-> <<73, 0>>,
      unit |-> <<2>>,
      sequence |-> <<0, 0, 0, 0>>,
      message |-> << [ payload |-> [ tag |-> 187,
                                     body |-> [ timeOffset |-> <<232, 93, 157, 13>>,
                                                symbol |-> <<48, 48, 48, 52, 121, 106>>,
                                                unitTimestamp |-> <<207, 170, 37, 96>>,
                                                reportSymbol |-> <<90, 65, 77, 66, 49, 32>>,
                                                expirationDate |-> <<125, 98, 52, 1>>,
                                                contractSize |-> <<50, 0>>,
                                                listingState |-> <<84>>,
                                                priceIncrement |-> <<196, 9, 0, 0, 0, 0, 0, 0>>,
                                                legCount |-> 2,
                                                legOffset |-> <<45>>,
                                                varianceBlockOffset |-> <<0>>,
                                                contractDate |-> <<0, 0, 0, 0>>,
                                                futureBlock |-> [ tag |-> 0,
                                                                  body |-> [ entries |-> << [ legRatio |-> <<255, 255, 255, 255>>, legSymbol |-> <<48, 48, 48, 52, 82, 57>> ],
                                                                                            [ legRatio |-> <<1, 0, 0, 0>>, legSymbol |-> <<48, 48, 48, 52, 121, 90>> ] >> ] ] ] ] ] >> ]

(* Every recorded packet holds what the model's parser reads from it, apart from this module *)
CapturesHoldValues ==
    /\ DecodePacket(FuturesInstrumentDefinitionMessageCapture).value = FuturesInstrumentDefinitionMessageCaptureHolds

=============================================================================

----------------- MODULE Cme_Globex_Mdp3_v1_8_Udp_Captures -----------------
(***************************************************************************)
(* Recorded CME Group Market Data Platform 3 v1.8 packets, as the bytes    *)
(* they were captured as. Each one decodes, consumes the whole packet,     *)
(* encodes back to exactly the bytes it was read from, and holds the       *)
(* values another reader of the same model takes from those bytes.         *)
(***************************************************************************)
EXTENDS Cme_Globex_Mdp3_v1_8_Udp

MdIncrementalRefreshTradeSummaryCapture ==
    << 101, 187, 8, 1, 145, 26, 69, 253, 13, 77, 120, 20, 96, 0, 11, 0,
       42, 0, 1, 0, 8, 0, 111, 194, 64, 253, 13, 77, 120, 20, 1, 0,
       0, 32, 0, 1, 0, 166, 123, 55, 26, 0, 0, 0, 1, 0, 0, 0,
       212, 172, 2, 0, 180, 79, 48, 0, 2, 0, 0, 0, 1, 0, 255, 255,
       255, 255, 0, 0, 16, 0, 0, 0, 0, 0, 0, 2, 0, 0, 0, 0,
       0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0,
       0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 40, 0, 11, 0,
       37, 0, 1, 0, 8, 0, 111, 194, 64, 253, 13, 77, 120, 20, 2, 0,
       0, 16, 0, 1, 35, 0, 0, 0, 212, 172, 2, 0, 181, 79, 48, 0,
       0, 0, 0, 0, 64, 0, 11, 0, 32, 0, 1, 0, 8, 0, 111, 194,
       64, 253, 13, 77, 120, 20, 132, 0, 0, 32, 0, 1, 0, 166, 123, 55,
       26, 0, 0, 0, 26, 0, 0, 0, 212, 172, 2, 0, 182, 79, 48, 0,
       2, 0, 0, 0, 1, 1, 49, 0, 0, 0, 0, 0, 24, 0, 0, 0,
       0, 0, 0, 0 >>

Captures == { MdIncrementalRefreshTradeSummaryCapture }

(* Every recorded packet reads, reads whole, and writes back unchanged *)
CapturesRoundTrip ==
    \A bytes \in Captures :
        LET read == DecodeUdpPacket(bytes)
        IN  /\ read.ok
            /\ read.rest = << >>
            /\ EncodeUdpPacket(read.value) = bytes

(* Every recorded packet is bytes *)
CapturesAreBytes == \A bytes \in Captures : \A i \in 1 .. Len(bytes) : bytes[i] \in Byte

(* The model's parser reads no value from these, which are held to the bytes that lie there: Padding 2, Padding 5, Padding 4, Padding 3 *)

MdIncrementalRefreshTradeSummaryCaptureHolds ==
    [ binaryPacketHeader |-> [ packetSequenceNumber |-> <<101, 187, 8, 1>>,
                               sendingTime |-> <<145, 26, 69, 253, 13, 77, 120, 20>> ],
      mdp3Message |-> << [ blockLength |-> <<11, 0>>,
                           version |-> <<8, 0>>,
                           payload |-> [ tag |-> << 1, 42 >>,
                                         body |-> [ transactTime |-> <<111, 194, 64, 253, 13, 77, 120, 20>>,
                                                    matchEventIndicator |-> <<1>>,
                                                    padding2 |-> <<0, 0>>,
                                                    incrementalRefreshTradeSummaryGroups |-> [ blockLength |-> <<32, 0>>,
                                                                                               incrementalRefreshTradeSummaryGroup |-> << [ mdEntryPx |-> <<0, 166, 123, 55, 26, 0, 0, 0>>,
                                                                                                                                            mdEntrySize |-> <<1, 0, 0, 0>>,
                                                                                                                                            securityId |-> <<212, 172, 2, 0>>,
                                                                                                                                            rptSeq |-> <<180, 79, 48, 0>>,
                                                                                                                                            numberOfOrders |-> <<2, 0, 0, 0>>,
                                                                                                                                            aggressorSide |-> <<1>>,
                                                                                                                                            mdUpdateAction |-> <<0>>,
                                                                                                                                            mdTradeEntryId |-> <<255, 255, 255, 255>>,
                                                                                                                                            padding2 |-> <<0, 0>> ] >> ],
                                                    incrementalRefreshTradeSummaryOrderIdGroups |-> [ blockLength |-> <<16, 0>>,
                                                                                                      padding5 |-> <<0, 0, 0, 0, 0>>,
                                                                                                      incrementalRefreshTradeSummaryOrderIdGroup |-> << [ orderId |-> <<0, 0, 0, 0, 0, 0, 0, 0>>,
                                                                                                                                                          lastQty |-> <<1, 0, 0, 0>>,
                                                                                                                                                          padding4 |-> <<0, 0, 0, 0>> ],
                                                                                                                                                        [ orderId |-> <<0, 0, 0, 0, 0, 0, 0, 0>>,
                                                                                                                                                          lastQty |-> <<1, 0, 0, 0>>,
                                                                                                                                                          padding4 |-> <<0, 0, 0, 0>> ] >> ] ] ] ],
                         [ blockLength |-> <<11, 0>>,
                           version |-> <<8, 0>>,
                           payload |-> [ tag |-> << 1, 37 >>,
                                         body |-> [ transactTime |-> <<111, 194, 64, 253, 13, 77, 120, 20>>,
                                                    matchEventIndicator |-> <<2>>,
                                                    padding2 |-> <<0, 0>>,
                                                    incrementalRefreshVolumeGroups |-> [ blockLength |-> <<16, 0>>,
                                                                                         incrementalRefreshVolumeGroup |-> << [ mdEntrySize |-> <<35, 0, 0, 0>>,
                                                                                                                                securityId |-> <<212, 172, 2, 0>>,
                                                                                                                                rptSeq |-> <<181, 79, 48, 0>>,
                                                                                                                                mdUpdateAction |-> <<0>>,
                                                                                                                                padding3 |-> <<0, 0, 0>> ] >> ] ] ] ],
                         [ blockLength |-> <<11, 0>>,
                           version |-> <<8, 0>>,
                           payload |-> [ tag |-> << 1, 32 >>,
                                         body |-> [ transactTime |-> <<111, 194, 64, 253, 13, 77, 120, 20>>,
                                                    matchEventIndicator |-> <<132>>,
                                                    padding2 |-> <<0, 0>>,
                                                    incrementalRefreshBookGroups |-> [ blockLength |-> <<32, 0>>,
                                                                                       incrementalRefreshBookGroup |-> << [ mdEntryPxOptional |-> <<0, 166, 123, 55, 26, 0, 0, 0>>,
                                                                                                                            mdEntrySizeOptional |-> <<26, 0, 0, 0>>,
                                                                                                                            securityId |-> <<212, 172, 2, 0>>,
                                                                                                                            rptSeq |-> <<182, 79, 48, 0>>,
                                                                                                                            numberOfOrders |-> <<2, 0, 0, 0>>,
                                                                                                                            mdPriceLevel |-> <<1>>,
                                                                                                                            mdUpdateAction |-> <<1>>,
                                                                                                                            mdEntryTypeBook |-> <<49>>,
                                                                                                                            padding5 |-> <<0, 0, 0, 0, 0>> ] >> ],
                                                    incrementalRefreshBookOrderIdGroups |-> [ blockLength |-> <<24, 0>>,
                                                                                              padding5 |-> <<0, 0, 0, 0, 0>>,
                                                                                              incrementalRefreshBookOrderIdGroup |-> << >> ] ] ] ] >> ]

(* Every recorded packet holds what the model's parser reads from it, apart from this module *)
CapturesHoldValues ==
    /\ DecodeUdpPacket(MdIncrementalRefreshTradeSummaryCapture).value = MdIncrementalRefreshTradeSummaryCaptureHolds

=============================================================================

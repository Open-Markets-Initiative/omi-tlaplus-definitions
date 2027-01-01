----------- MODULE Spectra_OrdersLogIncremental_v8_0_0_Captures ------------
(***************************************************************************)
(* Recorded Moscow Exchange SIMBA Spectra Orders Log Incremental v8.0.0    *)
(* packets, as the bytes they were captured as. Each one decodes, consumes *)
(* the whole packet, encodes back to exactly the bytes it was read from,   *)
(* and holds the values another reader of the same model takes from those  *)
(* bytes.                                                                  *)
(***************************************************************************)
EXTENDS Spectra_OrdersLogIncremental_v8_0_0

BestPricesMessageCapture ==
    << 151, 75, 229, 5, 75, 0, 8, 0, 86, 181, 37, 37, 107, 200, 175, 24,
       86, 92, 37, 37, 107, 200, 175, 24, 138, 29, 0, 0, 0, 0, 14, 0,
       68, 77, 8, 0, 36, 0, 1, 176, 138, 111, 0, 0, 0, 0, 0, 152,
       142, 111, 0, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 136,
       0, 0, 0, 0, 0, 0, 0, 199, 49, 40, 0 >>

OrderExecutionMessageCapture ==
    << 204, 151, 229, 5, 110, 0, 9, 0, 148, 145, 138, 117, 109, 200, 175, 24,
       10, 111, 137, 117, 109, 200, 175, 24, 138, 29, 0, 0, 74, 0, 16, 0,
       68, 77, 8, 0, 125, 122, 38, 0, 138, 29, 110, 28, 40, 77, 118, 0,
       0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 40, 77, 118, 0,
       0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 153, 78, 1, 0,
       138, 29, 110, 28, 1, 16, 0, 0, 0, 4, 0, 0, 0, 0, 0, 0,
       0, 0, 0, 0, 125, 98, 111, 0, 25, 137, 51, 0, 2, 49 >>

OrderUpdateMessageCapture ==
    << 145, 72, 229, 5, 86, 0, 9, 0, 183, 120, 152, 16, 107, 200, 175, 24,
       107, 72, 152, 16, 107, 200, 175, 24, 138, 29, 0, 0, 50, 0, 15, 0,
       68, 77, 8, 0, 211, 229, 2, 0, 138, 29, 21, 28, 224, 130, 111, 0,
       0, 0, 0, 0, 100, 0, 0, 0, 0, 0, 0, 0, 1, 16, 32, 0,
       0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 199, 49, 40, 0,
       180, 238, 5, 0, 2, 48 >>

Captures == { BestPricesMessageCapture, OrderExecutionMessageCapture, OrderUpdateMessageCapture }

(* Every recorded packet reads, reads whole, and writes back unchanged *)
CapturesRoundTrip ==
    \A bytes \in Captures :
        LET read == DecodeUdpPacket(bytes)
        IN  /\ read.ok
            /\ read.rest = << >>
            /\ EncodeUdpPacket(read.value) = bytes

(* Every recorded packet is bytes *)
CapturesAreBytes == \A bytes \in Captures : \A i \in 1 .. Len(bytes) : bytes[i] \in Byte

BestPricesMessageCaptureHolds ==
    [ marketDataPacketHeader |-> [ msgSeqNum |-> <<151, 75, 229, 5>>,
                                   msgSize |-> <<75, 0>>,
                                   msgFlags |-> <<8, 0>>,
                                   sendingTime |-> <<86, 181, 37, 37, 107, 200, 175, 24>> ],
      incrementalPacketHeader |-> [ transactTime |-> <<86, 92, 37, 37, 107, 200, 175, 24>>,
                                    exchangeTradingSessionIdOptional |-> <<138, 29, 0, 0>> ],
      message |-> << [ blockLength |-> <<0, 0>>,
                       schemaId |-> <<68, 77>>,
                       version |-> <<8, 0>>,
                       payload |-> [ tag |-> 14,
                                     body |-> [ bestPricesMdEntriesGroups |-> [ blockLength |-> <<36, 0>>,
                                                                                bestPricesMdEntriesGroup |-> << [ mktBidPx |-> <<176, 138, 111, 0, 0, 0, 0, 0>>,
                                                                                                                  mktOfferPx |-> <<152, 142, 111, 0, 0, 0, 0, 0>>,
                                                                                                                  mktBidSize |-> <<7, 0, 0, 0, 0, 0, 0, 0>>,
                                                                                                                  mktOfferSize |-> <<136, 0, 0, 0, 0, 0, 0, 0>>,
                                                                                                                  securityId |-> <<199, 49, 40, 0>> ] >> ] ] ] ] >> ]

OrderExecutionMessageCaptureHolds ==
    [ marketDataPacketHeader |-> [ msgSeqNum |-> <<204, 151, 229, 5>>,
                                   msgSize |-> <<110, 0>>,
                                   msgFlags |-> <<9, 0>>,
                                   sendingTime |-> <<148, 145, 138, 117, 109, 200, 175, 24>> ],
      incrementalPacketHeader |-> [ transactTime |-> <<10, 111, 137, 117, 109, 200, 175, 24>>,
                                    exchangeTradingSessionIdOptional |-> <<138, 29, 0, 0>> ],
      message |-> << [ blockLength |-> <<74, 0>>,
                       schemaId |-> <<68, 77>>,
                       version |-> <<8, 0>>,
                       payload |-> [ tag |-> 16,
                                     body |-> [ mdEntryId |-> <<125, 122, 38, 0, 138, 29, 110, 28>>,
                                                mdEntryPxOptional |-> <<40, 77, 118, 0, 0, 0, 0, 0>>,
                                                mdEntrySizeOptional |-> <<0, 0, 0, 0, 0, 0, 0, 0>>,
                                                lastPx |-> <<40, 77, 118, 0, 0, 0, 0, 0>>,
                                                lastQty |-> <<1, 0, 0, 0, 0, 0, 0, 0>>,
                                                tradeId |-> <<153, 78, 1, 0, 138, 29, 110, 28>>,
                                                mdFlags |-> <<1, 16, 0, 0, 0, 4, 0, 0>>,
                                                mdFlags2 |-> <<0, 0, 0, 0, 0, 0, 0, 0>>,
                                                securityId |-> <<125, 98, 111, 0>>,
                                                rptSeq |-> <<25, 137, 51, 0>>,
                                                mdUpdateAction |-> <<2>>,
                                                mdEntryType |-> <<49>> ] ] ] >> ]

OrderUpdateMessageCaptureHolds ==
    [ marketDataPacketHeader |-> [ msgSeqNum |-> <<145, 72, 229, 5>>,
                                   msgSize |-> <<86, 0>>,
                                   msgFlags |-> <<9, 0>>,
                                   sendingTime |-> <<183, 120, 152, 16, 107, 200, 175, 24>> ],
      incrementalPacketHeader |-> [ transactTime |-> <<107, 72, 152, 16, 107, 200, 175, 24>>,
                                    exchangeTradingSessionIdOptional |-> <<138, 29, 0, 0>> ],
      message |-> << [ blockLength |-> <<50, 0>>,
                       schemaId |-> <<68, 77>>,
                       version |-> <<8, 0>>,
                       payload |-> [ tag |-> 15,
                                     body |-> [ mdEntryId |-> <<211, 229, 2, 0, 138, 29, 21, 28>>,
                                                mdEntryPx |-> <<224, 130, 111, 0, 0, 0, 0, 0>>,
                                                mdEntrySize |-> <<100, 0, 0, 0, 0, 0, 0, 0>>,
                                                mdFlags |-> <<1, 16, 32, 0, 0, 0, 0, 0>>,
                                                mdFlags2 |-> <<0, 0, 0, 0, 0, 0, 0, 0>>,
                                                securityId |-> <<199, 49, 40, 0>>,
                                                rptSeq |-> <<180, 238, 5, 0>>,
                                                mdUpdateAction |-> <<2>>,
                                                mdEntryType |-> <<48>> ] ] ] >> ]

(* Every recorded packet holds what the model's parser reads from it, apart from this module *)
CapturesHoldValues ==
    /\ DecodeUdpPacket(BestPricesMessageCapture).value = BestPricesMessageCaptureHolds
    /\ DecodeUdpPacket(OrderExecutionMessageCapture).value = OrderExecutionMessageCaptureHolds
    /\ DecodeUdpPacket(OrderUpdateMessageCapture).value = OrderUpdateMessageCaptureHolds

=============================================================================

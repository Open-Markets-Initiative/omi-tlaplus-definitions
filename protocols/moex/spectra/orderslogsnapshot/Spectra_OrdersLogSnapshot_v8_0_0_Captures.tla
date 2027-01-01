------------- MODULE Spectra_OrdersLogSnapshot_v8_0_0_Captures -------------
(***************************************************************************)
(* Recorded Moscow Exchange SIMBA Spectra Orders Log Snapshot v8.0.0       *)
(* packets, as the bytes they were captured as. Each one decodes, consumes *)
(* the whole packet, encodes back to exactly the bytes it was read from,   *)
(* and holds the values another reader of the same model takes from those  *)
(* bytes.                                                                  *)
(***************************************************************************)
EXTENDS Spectra_OrdersLogSnapshot_v8_0_0

OrderBookSnapshotMessageCapture ==
    << 83, 42, 0, 0, 157, 0, 6, 0, 191, 245, 160, 16, 107, 200, 175, 24,
       16, 0, 17, 0, 68, 77, 8, 0, 48, 134, 121, 0, 187, 29, 229, 5,
       41, 0, 0, 0, 138, 29, 0, 0, 57, 0, 2, 81, 253, 0, 0, 138,
       29, 238, 27, 120, 177, 88, 1, 132, 171, 175, 24, 92, 43, 0, 0, 0,
       0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0,
       0, 0, 0, 1, 16, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0,
       0, 0, 0, 49, 110, 214, 1, 0, 138, 29, 238, 27, 226, 232, 149, 52,
       21, 174, 175, 24, 88, 2, 0, 0, 0, 0, 0, 0, 18, 0, 0, 0,
       0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 16, 0, 0,
       0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 49 >>

SequenceResetMessageCapture ==
    << 142, 57, 0, 0, 28, 0, 1, 0, 177, 63, 143, 166, 107, 200, 175, 24,
       4, 0, 2, 0, 68, 77, 8, 0, 1, 0, 0, 0 >>

Captures == { OrderBookSnapshotMessageCapture, SequenceResetMessageCapture }

(* Every recorded packet reads, reads whole, and writes back unchanged *)
CapturesRoundTrip ==
    \A bytes \in Captures :
        LET read == DecodeUdpPacket(bytes)
        IN  /\ read.ok
            /\ read.rest = << >>
            /\ EncodeUdpPacket(read.value) = bytes

(* Every recorded packet is bytes *)
CapturesAreBytes == \A bytes \in Captures : \A i \in 1 .. Len(bytes) : bytes[i] \in Byte

OrderBookSnapshotMessageCaptureHolds ==
    [ marketDataPacketHeader |-> [ msgSeqNum |-> <<83, 42, 0, 0>>,
                                   msgSize |-> <<157, 0>>,
                                   msgFlags |-> <<6, 0>>,
                                   sendingTime |-> <<191, 245, 160, 16, 107, 200, 175, 24>> ],
      message |-> << [ blockLength |-> <<16, 0>>,
                       schemaId |-> <<68, 77>>,
                       version |-> <<8, 0>>,
                       payload |-> [ tag |-> 17,
                                     body |-> [ securityId |-> <<48, 134, 121, 0>>,
                                                lastMsgSeqNumProcessed |-> <<187, 29, 229, 5>>,
                                                rptSeq |-> <<41, 0, 0, 0>>,
                                                exchangeTradingSessionId |-> <<138, 29, 0, 0>>,
                                                orderBookSnapshotMdEntriesGroups |-> [ blockLength |-> <<57, 0>>,
                                                                                       orderBookSnapshotMdEntriesGroup |-> << [ mdEntryIdOptional |-> <<81, 253, 0, 0, 138, 29, 238, 27>>,
                                                                                                                                transactTime |-> <<120, 177, 88, 1, 132, 171, 175, 24>>,
                                                                                                                                mdEntryPxOptional |-> <<92, 43, 0, 0, 0, 0, 0, 0>>,
                                                                                                                                mdEntrySizeOptional |-> <<1, 0, 0, 0, 0, 0, 0, 0>>,
                                                                                                                                tradeIdOptional |-> <<0, 0, 0, 0, 0, 0, 0, 0>>,
                                                                                                                                mdFlags |-> <<1, 16, 0, 0, 0, 0, 0, 0>>,
                                                                                                                                mdFlags2 |-> <<0, 0, 0, 0, 0, 0, 0, 0>>,
                                                                                                                                mdEntryType |-> <<49>> ],
                                                                                                                              [ mdEntryIdOptional |-> <<110, 214, 1, 0, 138, 29, 238, 27>>,
                                                                                                                                transactTime |-> <<226, 232, 149, 52, 21, 174, 175, 24>>,
                                                                                                                                mdEntryPxOptional |-> <<88, 2, 0, 0, 0, 0, 0, 0>>,
                                                                                                                                mdEntrySizeOptional |-> <<18, 0, 0, 0, 0, 0, 0, 0>>,
                                                                                                                                tradeIdOptional |-> <<0, 0, 0, 0, 0, 0, 0, 0>>,
                                                                                                                                mdFlags |-> <<1, 16, 0, 0, 0, 0, 0, 0>>,
                                                                                                                                mdFlags2 |-> <<0, 0, 0, 0, 0, 0, 0, 0>>,
                                                                                                                                mdEntryType |-> <<49>> ] >> ] ] ] ] >> ]

SequenceResetMessageCaptureHolds ==
    [ marketDataPacketHeader |-> [ msgSeqNum |-> <<142, 57, 0, 0>>,
                                   msgSize |-> <<28, 0>>,
                                   msgFlags |-> <<1, 0>>,
                                   sendingTime |-> <<177, 63, 143, 166, 107, 200, 175, 24>> ],
      message |-> << [ blockLength |-> <<4, 0>>,
                       schemaId |-> <<68, 77>>,
                       version |-> <<8, 0>>,
                       payload |-> [ tag |-> 2, body |-> [ newSeqNo |-> <<1, 0, 0, 0>> ] ] ] >> ]

(* Every recorded packet holds what the model's parser reads from it, apart from this module *)
CapturesHoldValues ==
    /\ DecodeUdpPacket(OrderBookSnapshotMessageCapture).value = OrderBookSnapshotMessageCaptureHolds
    /\ DecodeUdpPacket(SequenceResetMessageCapture).value = SequenceResetMessageCaptureHolds

=============================================================================

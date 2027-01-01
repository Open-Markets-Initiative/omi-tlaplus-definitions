----------------- MODULE NyseEquities_Bqt_v2_1_a_Captures ------------------
(***************************************************************************)
(* Recorded New York Stock Exchange Best Quote And Trade v2.1.a packets,   *)
(* as the bytes they were captured as. Each one decodes, consumes the      *)
(* whole packet, encodes back to exactly the bytes it was read from, and   *)
(* holds the values another reader of the same model takes from those      *)
(* bytes.                                                                  *)
(***************************************************************************)
EXTENDS NyseEquities_Bqt_v2_1_a

ConsolidatedStockSummaryMessageCapture ==
    << 55, 0, 11, 1, 179, 128, 8, 0, 104, 3, 172, 95, 40, 221, 88, 1,
       39, 0, 229, 0, 103, 3, 172, 95, 192, 224, 56, 53, 19, 10, 1, 0,
       0, 0, 0, 0, 0, 0, 0, 0, 76, 42, 2, 0, 0, 0, 0, 0,
       0, 0, 0, 0, 100, 0, 0 >>

SequenceNumberResetMessageCapture ==
    << 30, 0, 12, 1, 1, 0, 0, 0, 252, 115, 171, 95, 168, 151, 241, 0,
       14, 0, 1, 0, 251, 115, 171, 95, 136, 229, 242, 58, 25, 231 >>

Captures == { ConsolidatedStockSummaryMessageCapture, SequenceNumberResetMessageCapture }

(* Every recorded packet reads, reads whole, and writes back unchanged *)
CapturesRoundTrip ==
    \A bytes \in Captures :
        LET read == DecodePacket(bytes)
        IN  /\ read.ok
            /\ read.rest = << >>
            /\ EncodePacket(read.value) = bytes

(* Every recorded packet is bytes *)
CapturesAreBytes == \A bytes \in Captures : \A i \in 1 .. Len(bytes) : bytes[i] \in Byte

ConsolidatedStockSummaryMessageCaptureHolds ==
    [ packetSize |-> <<55, 0>>,
      deliveryFlag |-> <<11>>,
      sequenceNumber |-> <<179, 128, 8, 0>>,
      sendTime |-> [ seconds |-> <<104, 3, 172, 95>>, nanoseconds |-> <<40, 221, 88, 1>> ],
      message |-> << [ payload |-> [ tag |-> 229,
                                     body |-> [ sourceTime |-> <<103, 3, 172, 95>>,
                                                sourceTimeNs |-> <<192, 224, 56, 53>>,
                                                symbolIndex |-> <<19, 10, 1, 0>>,
                                                highPrice |-> <<0, 0, 0, 0>>,
                                                lowPrice |-> <<0, 0, 0, 0>>,
                                                open |-> <<76, 42, 2, 0>>,
                                                totalVolume |-> <<0, 0, 0, 0>>,
                                                marketIdOfHighPrice |-> <<0, 0>>,
                                                marketIdOfLowPrice |-> <<0, 0>>,
                                                marketIdOfOpenPrice |-> <<100, 0>>,
                                                closePrice |-> << >> ] ] ] >> ]

SequenceNumberResetMessageCaptureHolds ==
    [ packetSize |-> <<30, 0>>,
      deliveryFlag |-> <<12>>,
      sequenceNumber |-> <<1, 0, 0, 0>>,
      sendTime |-> [ seconds |-> <<252, 115, 171, 95>>, nanoseconds |-> <<168, 151, 241, 0>> ],
      message |-> << [ payload |-> [ tag |-> 1,
                                     body |-> [ sourceTime |-> <<251, 115, 171, 95>>,
                                                sourceTimeNs |-> <<136, 229, 242, 58>>,
                                                productId |-> <<25>>,
                                                channelId |-> <<231>> ] ] ] >> ]

(* Every recorded packet holds what the model's parser reads from it, apart from this module *)
CapturesHoldValues ==
    /\ DecodePacket(ConsolidatedStockSummaryMessageCapture).value = ConsolidatedStockSummaryMessageCaptureHolds
    /\ DecodePacket(SequenceNumberResetMessageCapture).value = SequenceNumberResetMessageCaptureHolds

=============================================================================

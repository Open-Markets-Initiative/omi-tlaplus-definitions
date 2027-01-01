--------------- MODULE NationalEquities_Bbo_v2_5_d_Captures ----------------
(***************************************************************************)
(* Recorded New York Stock Exchange Best Bid And Offer v2.5.d packets, as  *)
(* the bytes they were captured as. Each one decodes, consumes the whole   *)
(* packet, encodes back to exactly the bytes it was read from, and holds   *)
(* the values another reader of the same model takes from those bytes.     *)
(***************************************************************************)
EXTENDS NationalEquities_Bbo_v2_5_d

QuoteMessageCapture ==
    << 50, 0, 11, 1, 176, 121, 7, 0, 88, 184, 228, 100, 0, 145, 2, 0,
       34, 0, 140, 0, 0, 2, 2, 0, 40, 175, 0, 0, 25, 0, 0, 0,
       96, 41, 172, 1, 100, 0, 0, 0, 224, 157, 163, 1, 100, 0, 0, 0,
       82, 32 >>

SecurityStatusMessageCapture ==
    << 62, 0, 11, 1, 168, 124, 7, 0, 88, 184, 228, 100, 0, 55, 207, 0,
       46, 0, 34, 0, 88, 184, 228, 100, 0, 186, 206, 0, 68, 39, 0, 0,
       4, 0, 0, 0, 79, 126, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0,
       0, 0, 32, 0, 0, 0, 0, 0, 0, 0, 0, 126, 79, 0 >>

SourceTimeReferenceMessageCapture ==
    << 32, 0, 11, 1, 175, 121, 7, 0, 88, 184, 228, 100, 0, 86, 2, 0,
       16, 0, 2, 0, 54, 0, 0, 0, 0, 0, 0, 0, 88, 184, 228, 100 >>

Captures == { QuoteMessageCapture, SecurityStatusMessageCapture, SourceTimeReferenceMessageCapture }

(* Every recorded packet reads, reads whole, and writes back unchanged *)
CapturesRoundTrip ==
    \A bytes \in Captures :
        LET read == DecodePacket(bytes)
        IN  /\ read.ok
            /\ read.rest = << >>
            /\ EncodePacket(read.value) = bytes

(* Every recorded packet is bytes *)
CapturesAreBytes == \A bytes \in Captures : \A i \in 1 .. Len(bytes) : bytes[i] \in Byte

(* The model's parser reads no value from these, which are held to the bytes that lie there: Reserved 4 *)

QuoteMessageCaptureHolds ==
    [ pktSize |-> <<50, 0>>,
      deliveryFlag |-> 11,
      seqNum |-> <<176, 121, 7, 0>>,
      sendTime |-> [ seconds |-> <<88, 184, 228, 100>>, nanoseconds |-> <<0, 145, 2, 0>> ],
      message |-> << [ payload |-> [ tag |-> 140,
                                     body |-> [ sourceTimeNs |-> <<0, 2, 2, 0>>,
                                                symbolIndex |-> <<40, 175, 0, 0>>,
                                                symbolSeqNum |-> <<25, 0, 0, 0>>,
                                                askPrice |-> <<96, 41, 172, 1>>,
                                                askVolume |-> <<100, 0, 0, 0>>,
                                                bidPrice |-> <<224, 157, 163, 1>>,
                                                bidVolume |-> <<100, 0, 0, 0>>,
                                                quoteCondition |-> <<82>>,
                                                rpiIndicator |-> <<32>> ] ] ] >> ]

SecurityStatusMessageCaptureHolds ==
    [ pktSize |-> <<62, 0>>,
      deliveryFlag |-> 11,
      seqNum |-> <<168, 124, 7, 0>>,
      sendTime |-> [ seconds |-> <<88, 184, 228, 100>>, nanoseconds |-> <<0, 55, 207, 0>> ],
      message |-> << [ payload |-> [ tag |-> 34,
                                     body |-> [ sourceTime |-> <<88, 184, 228, 100>>,
                                                sourceTimeNs |-> <<0, 186, 206, 0>>,
                                                symbolIndex |-> <<68, 39, 0, 0>>,
                                                symbolSeqNum |-> <<4, 0, 0, 0>>,
                                                securityStatus |-> <<79>>,
                                                haltCondition |-> <<126>>,
                                                reserved4 |-> <<0, 0, 0, 0>>,
                                                price1 |-> <<0, 0, 0, 0>>,
                                                price2 |-> <<0, 0, 0, 0>>,
                                                ssrTriggeringExchangeId |-> <<32>>,
                                                ssrTriggeringVolume |-> <<0, 0, 0, 0>>,
                                                time |-> <<0, 0, 0, 0>>,
                                                ssrState |-> <<126>>,
                                                marketState |-> <<79>>,
                                                sessionState |-> <<0>> ] ] ] >> ]

SourceTimeReferenceMessageCaptureHolds ==
    [ pktSize |-> <<32, 0>>,
      deliveryFlag |-> 11,
      seqNum |-> <<175, 121, 7, 0>>,
      sendTime |-> [ seconds |-> <<88, 184, 228, 100>>, nanoseconds |-> <<0, 86, 2, 0>> ],
      message |-> << [ payload |-> [ tag |-> 2,
                                     body |-> [ id |-> <<54, 0, 0, 0>>,
                                                symbolSeqNum |-> <<0, 0, 0, 0>>,
                                                sourceTime |-> <<88, 184, 228, 100>> ] ] ] >> ]

(* Every recorded packet holds what the model's parser reads from it, apart from this module *)
CapturesHoldValues ==
    /\ DecodePacket(QuoteMessageCapture).value = QuoteMessageCaptureHolds
    /\ DecodePacket(SecurityStatusMessageCapture).value = SecurityStatusMessageCaptureHolds
    /\ DecodePacket(SourceTimeReferenceMessageCapture).value = SourceTimeReferenceMessageCaptureHolds

=============================================================================

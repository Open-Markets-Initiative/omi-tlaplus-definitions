---------------- MODULE ArcaOptions_TopFeed_v1_2_c_Captures ----------------
(***************************************************************************)
(* Recorded New York Stock Exchange Top Feed v1.2.c packets, as the bytes  *)
(* they were captured as. Each one decodes, consumes the whole packet,     *)
(* encodes back to exactly the bytes it was read from, and holds the       *)
(* values another reader of the same model takes from those bytes.         *)
(***************************************************************************)
EXTENDS ArcaOptions_TopFeed_v1_2_c

HeartBeatCapture ==
    << 16, 0, 1, 0, 2, 0, 0, 0, 55, 60, 180, 97, 0, 61, 102, 3 >>

OptionsQuoteMessageCapture ==
    << 58, 0, 11, 1, 84, 32, 10, 0, 42, 185, 180, 97, 0, 30, 41, 29,
       42, 0, 84, 1, 0, 202, 40, 29, 213, 190, 210, 1, 5, 0, 0, 0,
       212, 167, 1, 0, 10, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0,
       49, 0, 10, 0, 0, 0, 0, 0, 0, 0 >>

SequenceNumberResetMessageCapture ==
    << 30, 0, 12, 1, 1, 0, 0, 0, 46, 60, 180, 97, 0, 236, 23, 2,
       14, 0, 1, 0, 235, 59, 180, 97, 0, 131, 58, 37, 162, 51 >>

Captures == { HeartBeatCapture, OptionsQuoteMessageCapture, SequenceNumberResetMessageCapture }

(* Every recorded packet reads, reads whole, and writes back unchanged *)
CapturesRoundTrip ==
    \A bytes \in Captures :
        LET read == DecodePacket(bytes)
        IN  /\ read.ok
            /\ read.rest = << >>
            /\ EncodePacket(read.value) = bytes

(* Every recorded packet is bytes *)
CapturesAreBytes == \A bytes \in Captures : \A i \in 1 .. Len(bytes) : bytes[i] \in Byte

(* The model's parser reads no value from these, which are held to the bytes that lie there: Reserved 1 *)

HeartBeatCaptureHolds ==
    [ pktSize |-> <<16, 0>>,
      deliveryFlag |-> 1,
      seqNum |-> <<2, 0, 0, 0>>,
      sendTime |-> [ seconds |-> <<55, 60, 180, 97>>, nanoseconds |-> <<0, 61, 102, 3>> ],
      message |-> << >> ]

OptionsQuoteMessageCaptureHolds ==
    [ pktSize |-> <<58, 0>>,
      deliveryFlag |-> 11,
      seqNum |-> <<84, 32, 10, 0>>,
      sendTime |-> [ seconds |-> <<42, 185, 180, 97>>, nanoseconds |-> <<0, 30, 41, 29>> ],
      message |-> << [ payload |-> [ tag |-> 340,
                                     body |-> [ sourceTimeNs |-> <<0, 202, 40, 29>>,
                                                seriesIndex |-> <<213, 190, 210, 1>>,
                                                seriesSeqNum |-> <<5, 0, 0, 0>>,
                                                askPrice |-> <<212, 167, 1, 0>>,
                                                askVolume |-> <<10, 0, 0, 0>>,
                                                bidPrice |-> <<0, 0, 0, 0>>,
                                                bidVolume |-> <<0, 0, 0, 0>>,
                                                quoteCondition |-> <<49>>,
                                                reserved1 |-> <<0>>,
                                                askCustomerVolume |-> <<10, 0, 0, 0>>,
                                                bidCustomerVolume |-> <<0, 0, 0, 0>> ] ] ] >> ]

SequenceNumberResetMessageCaptureHolds ==
    [ pktSize |-> <<30, 0>>,
      deliveryFlag |-> 12,
      seqNum |-> <<1, 0, 0, 0>>,
      sendTime |-> [ seconds |-> <<46, 60, 180, 97>>, nanoseconds |-> <<0, 236, 23, 2>> ],
      message |-> << [ payload |-> [ tag |-> 1,
                                     body |-> [ sourceTime |-> <<235, 59, 180, 97>>,
                                                sourceTimeNs |-> <<0, 131, 58, 37>>,
                                                productId |-> <<162>>,
                                                channelId |-> <<51>> ] ] ] >> ]

(* Every recorded packet holds what the model's parser reads from it, apart from this module *)
CapturesHoldValues ==
    /\ DecodePacket(HeartBeatCapture).value = HeartBeatCaptureHolds
    /\ DecodePacket(OptionsQuoteMessageCapture).value = OptionsQuoteMessageCaptureHolds
    /\ DecodePacket(SequenceNumberResetMessageCapture).value = SequenceNumberResetMessageCaptureHolds

=============================================================================

----------------- MODULE ArcaEquities_Bbo_v2_4_c_Captures ------------------
(***************************************************************************)
(* Recorded New York Stock Exchange Best Bid And Offer v2.4.c packets, as  *)
(* the bytes they were captured as. Each one decodes, consumes the whole   *)
(* packet, encodes back to exactly the bytes it was read from, and holds   *)
(* the values another reader of the same model takes from those bytes.     *)
(***************************************************************************)
EXTENDS ArcaEquities_Bbo_v2_4_c

QuoteMessageCapture ==
    << 54, 0, 11, 1, 162, 76, 0, 0, 0, 184, 211, 89, 197, 232, 16, 2,
       38, 0, 140, 0, 216, 162, 197, 45, 189, 25, 0, 0, 224, 3, 0, 0,
       120, 149, 1, 0, 100, 0, 0, 0, 32, 147, 1, 0, 44, 1, 0, 0,
       82, 65, 7, 46, 0, 0 >>

SequenceNumberResetMessageCapture ==
    << 30, 0, 12, 1, 1, 0, 0, 0, 252, 183, 211, 89, 118, 221, 150, 6,
       14, 0, 1, 0, 107, 174, 211, 89, 229, 2, 246, 2, 3, 1 >>

SymbolIndexMappingMessageCapture ==
    << 60, 0, 11, 1, 2, 0, 0, 0, 252, 183, 211, 89, 201, 215, 153, 6,
       44, 0, 3, 0, 87, 142, 0, 0, 65, 67, 80, 0, 0, 0, 0, 0,
       0, 0, 0, 65, 1, 0, 5, 78, 4, 80, 100, 0, 168, 216, 1, 0,
       0, 0, 0, 0, 0, 78, 1, 0, 1, 0, 0, 0 >>

Captures == { QuoteMessageCapture, SequenceNumberResetMessageCapture, SymbolIndexMappingMessageCapture }

(* Every recorded packet reads, reads whole, and writes back unchanged *)
CapturesRoundTrip ==
    \A bytes \in Captures :
        LET read == DecodePacket(bytes)
        IN  /\ read.ok
            /\ read.rest = << >>
            /\ EncodePacket(read.value) = bytes

(* Every recorded packet is bytes *)
CapturesAreBytes == \A bytes \in Captures : \A i \in 1 .. Len(bytes) : bytes[i] \in Byte

(* The model's parser reads no value from these, which are held to the bytes that lie there: Reserved 4, Reserved 1, Reserved 2 *)

QuoteMessageCaptureHolds ==
    [ packetSize |-> <<54, 0>>,
      deliveryFlag |-> <<11>>,
      sequenceNumber |-> <<162, 76, 0, 0>>,
      sendTime |-> [ seconds |-> <<0, 184, 211, 89>>, nanoseconds |-> <<197, 232, 16, 2>> ],
      message |-> << [ payload |-> [ tag |-> 140,
                                     body |-> [ sourceTimeNs |-> <<216, 162, 197, 45>>,
                                                symbolIndex |-> <<189, 25, 0, 0>>,
                                                symbolSeqNum |-> <<224, 3, 0, 0>>,
                                                askPrice |-> <<120, 149, 1, 0>>,
                                                askVolume |-> <<100, 0, 0, 0>>,
                                                bidPrice |-> <<32, 147, 1, 0>>,
                                                bidVolume |-> <<44, 1, 0, 0>>,
                                                quoteCondition |-> <<82>>,
                                                rpiIndicator |-> <<65>>,
                                                reserved4 |-> <<7, 46, 0, 0>> ] ] ] >> ]

SequenceNumberResetMessageCaptureHolds ==
    [ packetSize |-> <<30, 0>>,
      deliveryFlag |-> <<12>>,
      sequenceNumber |-> <<1, 0, 0, 0>>,
      sendTime |-> [ seconds |-> <<252, 183, 211, 89>>, nanoseconds |-> <<118, 221, 150, 6>> ],
      message |-> << [ payload |-> [ tag |-> 1,
                                     body |-> [ sourceTime |-> <<107, 174, 211, 89>>,
                                                sourceTimeNs |-> <<229, 2, 246, 2>>,
                                                productId |-> <<3>>,
                                                channelId |-> <<1>> ] ] ] >> ]

SymbolIndexMappingMessageCaptureHolds ==
    [ packetSize |-> <<60, 0>>,
      deliveryFlag |-> <<11>>,
      sequenceNumber |-> <<2, 0, 0, 0>>,
      sendTime |-> [ seconds |-> <<252, 183, 211, 89>>, nanoseconds |-> <<201, 215, 153, 6>> ],
      message |-> << [ payload |-> [ tag |-> 3,
                                     body |-> [ symbolIndex |-> <<87, 142, 0, 0>>,
                                                symbol |-> <<65, 67, 80, 0, 0, 0, 0, 0, 0, 0, 0>>,
                                                reserved1 |-> <<65>>,
                                                marketId |-> <<1, 0>>,
                                                systemId |-> <<5>>,
                                                exchangeCode |-> <<78>>,
                                                priceScaleCode |-> <<4>>,
                                                securityType |-> <<80>>,
                                                lotSize |-> <<100, 0>>,
                                                prevClosePrice |-> <<168, 216, 1, 0>>,
                                                prevCloseVolume |-> <<0, 0, 0, 0>>,
                                                priceResolution |-> <<0>>,
                                                roundLot |-> <<78>>,
                                                mpv |-> <<1, 0>>,
                                                unitOfTrade |-> <<1, 0>>,
                                                reserved2 |-> <<0, 0>> ] ] ] >> ]

(* Every recorded packet holds what the model's parser reads from it, apart from this module *)
CapturesHoldValues ==
    /\ DecodePacket(QuoteMessageCapture).value = QuoteMessageCaptureHolds
    /\ DecodePacket(SequenceNumberResetMessageCapture).value = SequenceNumberResetMessageCaptureHolds
    /\ DecodePacket(SymbolIndexMappingMessageCapture).value = SymbolIndexMappingMessageCaptureHolds

=============================================================================

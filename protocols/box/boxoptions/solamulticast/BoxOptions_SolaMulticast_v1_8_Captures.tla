-------------- MODULE BoxOptions_SolaMulticast_v1_8_Captures ---------------
(***************************************************************************)
(* Recorded Box Options Market Sola Multicast v1.8 packets, as the bytes   *)
(* they were captured as. Each one decodes, consumes the whole packet,     *)
(* encodes back to exactly the bytes it was read from, and holds the       *)
(* values another reader of the same model takes from those bytes.         *)
(***************************************************************************)
EXTENDS BoxOptions_SolaMulticast_v1_8

OptionQuoteMessageCapture ==
    << 2, 48, 57, 52, 57, 56, 57, 55, 53, 48, 70, 32, 81, 65, 68, 73,
       32, 32, 32, 84, 32, 48, 48, 49, 51, 52, 48, 48, 50, 49, 57, 50,
       51, 48, 48, 50, 50, 53, 48, 50, 48, 48, 48, 48, 51, 48, 48, 50,
       55, 51, 48, 50, 48, 48, 48, 48, 49, 32, 84, 48, 48, 48, 48, 48,
       48, 48, 48, 48, 48, 3 >>

Captures == { OptionQuoteMessageCapture }

(* Every recorded packet reads, reads whole, and writes back unchanged *)
CapturesRoundTrip ==
    \A bytes \in Captures :
        LET read == DecodePacket(bytes)
        IN  /\ read.ok
            /\ read.rest = << >>
            /\ EncodePacket(read.value) = bytes

(* Every recorded packet is bytes *)
CapturesAreBytes == \A bytes \in Captures : \A i \in 1 .. Len(bytes) : bytes[i] \in Byte

(* The model's parser reads no value from these, which are held to the bytes that lie there: Filler 1 *)

OptionQuoteMessageCaptureHolds ==
    [ solaFrame |-> << [ solaMessageStart |-> <<2>>,
                         sequenceNumber |-> <<48, 57, 52, 57, 56, 57, 55, 53, 48>>,
                         messageBody |-> [ tag |-> 17952,
                                           body |-> [ exchangeId |-> <<81>>,
                                                      instrumentDescription |-> [ rootSymbol |-> <<65, 68, 73, 32, 32, 32>>,
                                                                                  expiryMonthCode |-> <<84>>,
                                                                                  filler1 |-> <<32>>,
                                                                                  strikePrice |-> <<48, 48, 49, 51, 52, 48, 48>>,
                                                                                  strikePriceFractionIndicator |-> <<50>>,
                                                                                  expiryYear |-> <<49, 57>>,
                                                                                  expiryDay |-> <<50, 51>> ],
                                                      bidPriceQuoteNumeric |-> <<48, 48, 50, 50, 53, 48>>,
                                                      bidPriceFractionIndicator |-> <<50>>,
                                                      bidSize |-> <<48, 48, 48, 48, 51>>,
                                                      askPriceQuoteNumeric |-> <<48, 48, 50, 55, 51, 48>>,
                                                      askPriceFractionIndicator |-> <<50>>,
                                                      askSize |-> <<48, 48, 48, 48, 49>>,
                                                      filler1 |-> <<32>>,
                                                      instrumentStatusMarker |-> <<84>>,
                                                      publicCustomerBidSize |-> <<48, 48, 48, 48, 48>>,
                                                      publicCustomerAskSize |-> <<48, 48, 48, 48, 48>> ] ],
                         solaMessageEnd |-> <<3>> ] >> ]

(* Every recorded packet holds what the model's parser reads from it, apart from this module *)
CapturesHoldValues ==
    /\ DecodePacket(OptionQuoteMessageCapture).value = OptionQuoteMessageCaptureHolds

=============================================================================

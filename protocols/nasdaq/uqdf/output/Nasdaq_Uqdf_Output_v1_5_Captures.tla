----------------- MODULE Nasdaq_Uqdf_Output_v1_5_Captures ------------------
(***************************************************************************)
(* Recorded National Association of Securities Dealers Automated           *)
(* Quotations (Nasdaq) Output v1.5 packets, as the bytes they were         *)
(* captured as. Each one decodes, consumes the whole packet, encodes back  *)
(* to exactly the bytes it was read from, and holds the values another     *)
(* reader of the same model takes from those bytes.                        *)
(***************************************************************************)
EXTENDS Nasdaq_Uqdf_Output_v1_5

LimitUpLimitDownPriceBandMessageCapture ==
    << 48, 48, 48, 48, 48, 55, 53, 50, 55, 81, 0, 0, 0, 0, 1, 48,
       113, 245, 0, 1, 0, 65, 49, 65, 80, 69, 32, 20, 116, 143, 71, 96,
       16, 44, 80, 0, 0, 0, 0, 0, 0, 0, 0, 255, 255, 255, 255, 255,
       255, 255, 255, 65, 78, 68, 65, 32, 32, 32, 32, 32, 32, 32, 67, 20,
       116, 131, 20, 1, 69, 202, 13, 0, 0, 0, 0, 0, 135, 88, 112, 0,
       0, 0, 0, 0, 165, 103, 192 >>

QuoteLongFormMessageCapture ==
    << 48, 48, 48, 48, 48, 55, 53, 50, 55, 81, 0, 0, 0, 0, 1, 48,
       183, 143, 0, 1, 0, 106, 49, 81, 70, 75, 32, 20, 116, 143, 75, 168,
       62, 51, 87, 20, 116, 143, 75, 168, 59, 82, 112, 0, 0, 0, 0, 0,
       0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 65, 77, 90, 78, 32,
       32, 32, 32, 32, 32, 32, 0, 0, 0, 0, 45, 187, 78, 80, 0, 0,
       0, 3, 0, 0, 0, 0, 45, 188, 56, 176, 0, 0, 0, 2, 82, 32,
       32, 32, 51, 65, 32, 82, 75, 0, 0, 0, 0, 45, 187, 78, 80, 0,
       0, 0, 3, 90, 0, 0, 0, 0, 45, 187, 117, 96, 0, 0, 0, 1 >>

QuoteShortFormMessageCapture ==
    << 48, 48, 48, 48, 48, 55, 53, 50, 55, 81, 0, 0, 0, 0, 1, 46,
       107, 77, 0, 1, 0, 48, 49, 81, 69, 75, 32, 20, 116, 143, 48, 211,
       71, 133, 170, 20, 116, 143, 48, 211, 68, 148, 96, 0, 0, 0, 0, 0,
       0, 0, 0, 65, 75, 65, 77, 32, 20, 3, 0, 1, 20, 4, 0, 1,
       82, 32, 32, 32, 48, 65 >>

Captures == { LimitUpLimitDownPriceBandMessageCapture, QuoteLongFormMessageCapture, QuoteShortFormMessageCapture }

(* Every recorded packet reads, reads whole, and writes back unchanged *)
CapturesRoundTrip ==
    \A bytes \in Captures :
        LET read == DecodePacket(bytes)
        IN  /\ read.ok
            /\ read.rest = << >>
            /\ EncodePacket(read.value) = bytes

(* Every recorded packet is bytes *)
CapturesAreBytes == \A bytes \in Captures : \A i \in 1 .. Len(bytes) : bytes[i] \in Byte

LimitUpLimitDownPriceBandMessageCaptureHolds ==
    [ session |-> <<48, 48, 48, 48, 48, 55, 53, 50, 55, 81>>,
      sequenceNumber |-> <<0, 0, 0, 0, 1, 48, 113, 245>>,
      message |-> << [ version |-> <<49>>,
                       payload |-> [ tag |-> 65,
                                     body |-> [ administrativeMessagePayload |-> [ tag |-> 80,
                                                                                   body |-> [ messageInfo |-> [ marketCenterOriginatorId |-> <<69>>,
                                                                                                                subMarketCenterId |-> <<32>>,
                                                                                                                sipTimestamp |-> <<20, 116, 143, 71, 96, 16, 44, 80>>,
                                                                                                                participantTimestamp |-> <<0, 0, 0, 0, 0, 0, 0, 0>>,
                                                                                                                participantToken |-> <<255, 255, 255, 255, 255, 255, 255, 255>> ],
                                                                                              symbolLong |-> <<65, 78, 68, 65, 32, 32, 32, 32, 32, 32, 32>>,
                                                                                              luldPriceBandIndicator |-> <<67>>,
                                                                                              luldTimestamp |-> <<20, 116, 131, 20, 1, 69, 202, 13>>,
                                                                                              limitDownPrice |-> <<0, 0, 0, 0, 0, 135, 88, 112>>,
                                                                                              limitUpPrice |-> <<0, 0, 0, 0, 0, 165, 103, 192>> ] ] ] ] ] >> ]

QuoteLongFormMessageCaptureHolds ==
    [ session |-> <<48, 48, 48, 48, 48, 55, 53, 50, 55, 81>>,
      sequenceNumber |-> <<0, 0, 0, 0, 1, 48, 183, 143>>,
      message |-> << [ version |-> <<49>>,
                       payload |-> [ tag |-> 81,
                                     body |-> [ quoteMessagePayload |-> [ tag |-> 70,
                                                                          body |-> [ messageInfo |-> [ marketCenterOriginatorId |-> <<75>>,
                                                                                                       subMarketCenterId |-> <<32>>,
                                                                                                       sipTimestamp |-> <<20, 116, 143, 75, 168, 62, 51, 87>>,
                                                                                                       participantTimestamp |-> <<20, 116, 143, 75, 168, 59, 82, 112>>,
                                                                                                       participantToken |-> <<0, 0, 0, 0, 0, 0, 0, 0>> ],
                                                                                     finraTimestamp |-> <<0, 0, 0, 0, 0, 0, 0, 0>>,
                                                                                     symbolLong |-> <<65, 77, 90, 78, 32, 32, 32, 32, 32, 32, 32>>,
                                                                                     bidPrice |-> <<0, 0, 0, 0, 45, 187, 78, 80>>,
                                                                                     bidSize |-> <<0, 0, 0, 3>>,
                                                                                     askPrice |-> <<0, 0, 0, 0, 45, 188, 56, 176>>,
                                                                                     askSize |-> <<0, 0, 0, 2>>,
                                                                                     quoteCondition |-> <<82>>,
                                                                                     sipGeneratedUpdate |-> <<32>>,
                                                                                     luldBboIndicator |-> <<32>>,
                                                                                     retailInterestIndicator |-> <<32>>,
                                                                                     luldNationalBboIndicator |-> <<65>>,
                                                                                     nbboAppendageIndicatorChoice |-> [ tag |-> 51,
                                                                                                                        body |-> [ nbboQuoteCondition |-> <<82>>,
                                                                                                                                   bestBidMarketCenter |-> <<75>>,
                                                                                                                                   bestBidPrice |-> <<0, 0, 0, 0, 45, 187, 78, 80>>,
                                                                                                                                   bestBidSize |-> <<0, 0, 0, 3>>,
                                                                                                                                   bestAskMarketCenter |-> <<90>>,
                                                                                                                                   bestAskPrice |-> <<0, 0, 0, 0, 45, 187, 117, 96>>,
                                                                                                                                   bestAskSize |-> <<0, 0, 0, 1>> ] ],
                                                                                     finraAdfMpidAppendageIndicatorChoice |-> [ tag |-> 32, body |-> [empty |-> 0] ] ] ] ] ] ] >> ]

QuoteShortFormMessageCaptureHolds ==
    [ session |-> <<48, 48, 48, 48, 48, 55, 53, 50, 55, 81>>,
      sequenceNumber |-> <<0, 0, 0, 0, 1, 46, 107, 77>>,
      message |-> << [ version |-> <<49>>,
                       payload |-> [ tag |-> 81,
                                     body |-> [ quoteMessagePayload |-> [ tag |-> 69,
                                                                          body |-> [ messageInfo |-> [ marketCenterOriginatorId |-> <<75>>,
                                                                                                       subMarketCenterId |-> <<32>>,
                                                                                                       sipTimestamp |-> <<20, 116, 143, 48, 211, 71, 133, 170>>,
                                                                                                       participantTimestamp |-> <<20, 116, 143, 48, 211, 68, 148, 96>>,
                                                                                                       participantToken |-> <<0, 0, 0, 0, 0, 0, 0, 0>> ],
                                                                                     symbolShort |-> <<65, 75, 65, 77, 32>>,
                                                                                     bidPriceShort |-> <<20, 3>>,
                                                                                     bidSizeShort |-> <<0, 1>>,
                                                                                     askPriceShort |-> <<20, 4>>,
                                                                                     askSizeShort |-> <<0, 1>>,
                                                                                     quoteCondition |-> <<82>>,
                                                                                     sipGeneratedUpdate |-> <<32>>,
                                                                                     luldBboIndicator |-> <<32>>,
                                                                                     retailInterestIndicator |-> <<32>>,
                                                                                     luldNationalBboIndicator |-> <<65>>,
                                                                                     nbboAppendageIndicatorChoice |-> [ tag |-> 48, body |-> [empty |-> 0] ] ] ] ] ] ] >> ]

(* Every recorded packet holds what the model's parser reads from it, apart from this module *)
CapturesHoldValues ==
    /\ DecodePacket(LimitUpLimitDownPriceBandMessageCapture).value = LimitUpLimitDownPriceBandMessageCaptureHolds
    /\ DecodePacket(QuoteLongFormMessageCapture).value = QuoteLongFormMessageCaptureHolds
    /\ DecodePacket(QuoteShortFormMessageCapture).value = QuoteShortFormMessageCaptureHolds

=============================================================================

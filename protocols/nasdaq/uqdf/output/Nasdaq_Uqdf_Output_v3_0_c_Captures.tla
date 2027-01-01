---------------- MODULE Nasdaq_Uqdf_Output_v3_0_c_Captures -----------------
(***************************************************************************)
(* Recorded National Association of Securities Dealers Automated           *)
(* Quotations (Nasdaq) Output v3.0.c packets, as the bytes they were       *)
(* captured as. Each one decodes, consumes the whole packet, encodes back  *)
(* to exactly the bytes it was read from, and holds the values another     *)
(* reader of the same model takes from those bytes.                        *)
(***************************************************************************)
EXTENDS Nasdaq_Uqdf_Output_v3_0_c

CombinedQuoteMessageLongFormMessageCapture ==
    << 48, 48, 48, 48, 49, 49, 49, 56, 53, 81, 0, 0, 0, 0, 0, 87,
       172, 104, 0, 1, 0, 83, 49, 81, 68, 88, 32, 24, 215, 89, 38, 199,
       223, 99, 157, 24, 215, 89, 38, 199, 223, 51, 68, 83, 84, 88, 32, 32,
       32, 32, 32, 0, 0, 0, 0, 0, 0, 0, 0, 83, 84, 88, 32, 32,
       32, 32, 32, 32, 32, 32, 0, 0, 0, 0, 50, 188, 72, 0, 0, 0,
       0, 40, 0, 0, 0, 0, 56, 52, 109, 128, 0, 0, 0, 40, 82, 32,
       32, 32, 48, 32, 32, 49, 48, 0, 0 >>

CombinedQuoteMessageShortFormMessageCapture ==
    << 48, 48, 48, 48, 49, 49, 49, 56, 53, 81, 0, 0, 0, 0, 0, 122,
       254, 166, 0, 1, 0, 52, 49, 81, 67, 81, 32, 24, 215, 89, 38, 199,
       220, 242, 15, 24, 215, 89, 38, 199, 220, 193, 125, 80, 83, 76, 32, 32,
       32, 32, 32, 80, 83, 76, 32, 32, 42, 102, 1, 244, 42, 228, 1, 244,
       82, 32, 32, 32, 52, 32, 48, 48, 0, 0 >>

LimitUpLimitDownPriceBandMessageCapture ==
    << 48, 48, 48, 48, 49, 49, 49, 56, 53, 81, 0, 0, 0, 0, 0, 75,
       67, 61, 0, 2, 0, 65, 49, 65, 80, 69, 32, 24, 215, 89, 38, 200,
       4, 36, 255, 0, 0, 0, 0, 0, 0, 0, 0, 255, 255, 255, 255, 255,
       255, 255, 255, 67, 73, 78, 71, 32, 32, 32, 32, 32, 32, 32, 65, 24,
       215, 89, 38, 199, 255, 121, 240, 0, 0, 0, 0, 0, 72, 83, 160, 0,
       0, 0, 0, 0, 88, 128, 64, 0, 63, 49, 81, 67, 80, 32, 24, 215,
       89, 38, 200, 4, 36, 255, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0,
       0, 0, 0, 0, 0, 0, 67, 73, 78, 71, 32, 1, 254, 35, 240, 2,
       78, 0, 100, 82, 69, 32, 32, 50, 65, 48, 48, 0, 0, 82, 80, 1,
       254, 35, 240, 75, 2, 58, 1, 244 >>

MarketSessionOpenMessageCapture ==
    << 48, 48, 48, 48, 49, 49, 49, 56, 53, 81, 0, 0, 0, 0, 0, 75,
       66, 128, 0, 1, 0, 29, 49, 67, 79, 69, 32, 24, 215, 89, 38, 199,
       223, 129, 174, 0, 0, 0, 0, 0, 0, 0, 0, 255, 255, 255, 255, 255,
       255, 255, 255 >>

OddLotQuoteMessageShortFormMessageCapture ==
    << 48, 48, 48, 48, 49, 49, 49, 56, 53, 81, 0, 0, 0, 0, 0, 122,
       254, 184, 0, 1, 0, 55, 49, 81, 65, 80, 32, 24, 215, 89, 38, 199,
       223, 108, 30, 24, 215, 89, 38, 199, 218, 46, 189, 0, 0, 0, 0, 0,
       4, 9, 225, 81, 78, 68, 88, 32, 32, 50, 50, 0, 1, 80, 9, 162,
       0, 11, 32, 0, 0, 0, 0, 80, 66, 9, 162, 0, 11 >>

RegShoShortSalePriceTestRestrictedIndicatorMessageCapture ==
    << 48, 48, 48, 48, 49, 49, 49, 56, 53, 81, 0, 0, 0, 0, 0, 115,
       226, 234, 0, 2, 0, 41, 49, 65, 86, 81, 32, 24, 215, 89, 38, 200,
       241, 201, 86, 24, 215, 89, 38, 200, 240, 237, 248, 75, 76, 88, 69, 82,
       32, 32, 32, 75, 76, 88, 69, 82, 32, 32, 32, 32, 32, 32, 49, 0,
       52, 49, 81, 67, 89, 32, 24, 215, 89, 38, 200, 241, 224, 57, 24, 215,
       89, 38, 200, 239, 12, 59, 0, 0, 0, 0, 0, 0, 0, 0, 70, 71,
       83, 73, 32, 7, 246, 0, 100, 8, 6, 0, 100, 82, 32, 32, 67, 48,
       32, 49, 48, 0, 0 >>

Captures == { CombinedQuoteMessageLongFormMessageCapture, CombinedQuoteMessageShortFormMessageCapture, LimitUpLimitDownPriceBandMessageCapture, MarketSessionOpenMessageCapture, OddLotQuoteMessageShortFormMessageCapture, RegShoShortSalePriceTestRestrictedIndicatorMessageCapture }

(* Every recorded packet reads, reads whole, and writes back unchanged *)
CapturesRoundTrip ==
    \A bytes \in Captures :
        LET read == DecodePacket(bytes)
        IN  /\ read.ok
            /\ read.rest = << >>
            /\ EncodePacket(read.value) = bytes

(* Every recorded packet is bytes *)
CapturesAreBytes == \A bytes \in Captures : \A i \in 1 .. Len(bytes) : bytes[i] \in Byte

CombinedQuoteMessageLongFormMessageCaptureHolds ==
    [ session |-> <<48, 48, 48, 48, 49, 49, 49, 56, 53, 81>>,
      sequenceNumber |-> <<0, 0, 0, 0, 0, 87, 172, 104>>,
      message |-> << [ messageLength |-> 83,
                       version |-> <<49>>,
                       categoryPayload |-> [ tag |-> 81,
                                             body |-> [ quoteMessagePayload |-> [ tag |-> 68,
                                                                                  body |-> [ marketCenterOriginator |-> <<88>>,
                                                                                             subMarketCenterId |-> <<32>>,
                                                                                             sipTimestamp |-> <<24, 215, 89, 38, 199, 223, 99, 157>>,
                                                                                             timestamp1 |-> <<24, 215, 89, 38, 199, 223, 51, 68>>,
                                                                                             participantToken |-> <<83, 84, 88, 32, 32, 32, 32, 32>>,
                                                                                             adfTimestamp |-> <<0, 0, 0, 0, 0, 0, 0, 0>>,
                                                                                             symbolLong |-> <<83, 84, 88, 32, 32, 32, 32, 32, 32, 32, 32>>,
                                                                                             protectedBidPriceLong |-> <<0, 0, 0, 0, 50, 188, 72, 0>>,
                                                                                             protectedBidSizeLong |-> <<0, 0, 0, 40>>,
                                                                                             protectedAskPriceLong |-> <<0, 0, 0, 0, 56, 52, 109, 128>>,
                                                                                             protectedAskSizeLong |-> <<0, 0, 0, 40>>,
                                                                                             quoteCondition |-> <<82>>,
                                                                                             sipGeneratedUpdateFlag |-> <<32>>,
                                                                                             luldBboIndicator |-> <<32>>,
                                                                                             retailInterestIndicator |-> <<32>>,
                                                                                             luldNationalBboIndicator |-> <<32>>,
                                                                                             oddLotAttachmentCount |-> 0,
                                                                                             nbboAppendageIndicatorChoice |-> [ tag |-> 48, body |-> [empty |-> 0] ],
                                                                                             finraAdfMpidAppendageIndicatorChoice |-> [ tag |-> 32, body |-> [empty |-> 0] ],
                                                                                             boloAppendageIndicatorChoice |-> [ tag |-> 49, body |-> [empty |-> 0] ],
                                                                                             oddLotAttachmentTypeChoice |-> [ tag |-> 48, body |-> [empty |-> 0] ] ] ] ] ] ] >> ]

CombinedQuoteMessageShortFormMessageCaptureHolds ==
    [ session |-> <<48, 48, 48, 48, 49, 49, 49, 56, 53, 81>>,
      sequenceNumber |-> <<0, 0, 0, 0, 0, 122, 254, 166>>,
      message |-> << [ messageLength |-> 52,
                       version |-> <<49>>,
                       categoryPayload |-> [ tag |-> 81,
                                             body |-> [ quoteMessagePayload |-> [ tag |-> 67,
                                                                                  body |-> [ marketCenterOriginator |-> <<81>>,
                                                                                             subMarketCenterId |-> <<32>>,
                                                                                             sipTimestamp |-> <<24, 215, 89, 38, 199, 220, 242, 15>>,
                                                                                             timestamp1 |-> <<24, 215, 89, 38, 199, 220, 193, 125>>,
                                                                                             participantToken |-> <<80, 83, 76, 32, 32, 32, 32, 32>>,
                                                                                             symbolShort |-> <<80, 83, 76, 32, 32>>,
                                                                                             protectedBidPriceShort |-> <<42, 102>>,
                                                                                             protectedBidSizeShort |-> <<1, 244>>,
                                                                                             protectedAskPriceShort |-> <<42, 228>>,
                                                                                             protectedAskSizeShort |-> <<1, 244>>,
                                                                                             quoteCondition |-> <<82>>,
                                                                                             sipGeneratedUpdateFlag |-> <<32>>,
                                                                                             luldBboIndicator |-> <<32>>,
                                                                                             retailInterestIndicator |-> <<32>>,
                                                                                             luldNationalBboIndicator |-> <<32>>,
                                                                                             oddLotAttachmentCount |-> 0,
                                                                                             nbboAppendageIndicatorChoice |-> [ tag |-> 52, body |-> [empty |-> 0] ],
                                                                                             boloAppendageIndicatorChoice |-> [ tag |-> 48, body |-> [empty |-> 0] ],
                                                                                             oddLotAttachmentTypeChoice |-> [ tag |-> 48, body |-> [empty |-> 0] ] ] ] ] ] ] >> ]

LimitUpLimitDownPriceBandMessageCaptureHolds ==
    [ session |-> <<48, 48, 48, 48, 49, 49, 49, 56, 53, 81>>,
      sequenceNumber |-> <<0, 0, 0, 0, 0, 75, 67, 61>>,
      message |-> << [ messageLength |-> 65,
                       version |-> <<49>>,
                       categoryPayload |-> [ tag |-> 65,
                                             body |-> [ administrativeMessagePayload |-> [ tag |-> 80,
                                                                                           body |-> [ marketCenterOriginator |-> <<69>>,
                                                                                                      subMarketCenterId |-> <<32>>,
                                                                                                      sipTimestamp |-> <<24, 215, 89, 38, 200, 4, 36, 255>>,
                                                                                                      timestamp1 |-> <<0, 0, 0, 0, 0, 0, 0, 0>>,
                                                                                                      participantToken |-> <<255, 255, 255, 255, 255, 255, 255, 255>>,
                                                                                                      symbolLong |-> <<67, 73, 78, 71, 32, 32, 32, 32, 32, 32, 32>>,
                                                                                                      luldPriceBandIndicator |-> <<65>>,
                                                                                                      luldPriceBandEffectiveTime |-> <<24, 215, 89, 38, 199, 255, 121, 240>>,
                                                                                                      limitDownPrice |-> <<0, 0, 0, 0, 0, 72, 83, 160>>,
                                                                                                      limitUpPrice |-> <<0, 0, 0, 0, 0, 88, 128, 64>> ] ] ] ] ],
                     [ messageLength |-> 63,
                       version |-> <<49>>,
                       categoryPayload |-> [ tag |-> 81,
                                             body |-> [ quoteMessagePayload |-> [ tag |-> 67,
                                                                                  body |-> [ marketCenterOriginator |-> <<80>>,
                                                                                             subMarketCenterId |-> <<32>>,
                                                                                             sipTimestamp |-> <<24, 215, 89, 38, 200, 4, 36, 255>>,
                                                                                             timestamp1 |-> <<0, 0, 0, 0, 0, 0, 0, 0>>,
                                                                                             participantToken |-> <<0, 0, 0, 0, 0, 0, 0, 0>>,
                                                                                             symbolShort |-> <<67, 73, 78, 71, 32>>,
                                                                                             protectedBidPriceShort |-> <<1, 254>>,
                                                                                             protectedBidSizeShort |-> <<35, 240>>,
                                                                                             protectedAskPriceShort |-> <<2, 78>>,
                                                                                             protectedAskSizeShort |-> <<0, 100>>,
                                                                                             quoteCondition |-> <<82>>,
                                                                                             sipGeneratedUpdateFlag |-> <<69>>,
                                                                                             luldBboIndicator |-> <<32>>,
                                                                                             retailInterestIndicator |-> <<32>>,
                                                                                             luldNationalBboIndicator |-> <<65>>,
                                                                                             oddLotAttachmentCount |-> 0,
                                                                                             nbboAppendageIndicatorChoice |-> [ tag |-> 50,
                                                                                                                                body |-> [ nbboQuoteCondition |-> <<82>>,
                                                                                                                                           nationalBestBidMarketCenter |-> <<80>>,
                                                                                                                                           nationalBestBidPriceShort |-> <<1, 254>>,
                                                                                                                                           nationalBestBidSizeShort |-> <<35, 240>>,
                                                                                                                                           nationalBestAskMarketCenter |-> <<75>>,
                                                                                                                                           nationalBestAskPriceShort |-> <<2, 58>>,
                                                                                                                                           nationalBestAskSizeShort |-> <<1, 244>> ] ],
                                                                                             boloAppendageIndicatorChoice |-> [ tag |-> 48, body |-> [empty |-> 0] ],
                                                                                             oddLotAttachmentTypeChoice |-> [ tag |-> 48, body |-> [empty |-> 0] ] ] ] ] ] ] >> ]

MarketSessionOpenMessageCaptureHolds ==
    [ session |-> <<48, 48, 48, 48, 49, 49, 49, 56, 53, 81>>,
      sequenceNumber |-> <<0, 0, 0, 0, 0, 75, 66, 128>>,
      message |-> << [ messageLength |-> 29,
                       version |-> <<49>>,
                       categoryPayload |-> [ tag |-> 67,
                                             body |-> [ controlMessagePayload |-> [ tag |-> 79,
                                                                                    body |-> [ marketCenterOriginator |-> <<69>>,
                                                                                               subMarketCenterId |-> <<32>>,
                                                                                               sipTimestamp |-> <<24, 215, 89, 38, 199, 223, 129, 174>>,
                                                                                               timestamp1 |-> <<0, 0, 0, 0, 0, 0, 0, 0>>,
                                                                                               participantToken |-> <<255, 255, 255, 255, 255, 255, 255, 255>> ] ] ] ] ] >> ]

OddLotQuoteMessageShortFormMessageCaptureHolds ==
    [ session |-> <<48, 48, 48, 48, 49, 49, 49, 56, 53, 81>>,
      sequenceNumber |-> <<0, 0, 0, 0, 0, 122, 254, 184>>,
      message |-> << [ messageLength |-> 55,
                       version |-> <<49>>,
                       categoryPayload |-> [ tag |-> 81,
                                             body |-> [ quoteMessagePayload |-> [ tag |-> 65,
                                                                                  body |-> [ marketCenterOriginator |-> <<80>>,
                                                                                             subMarketCenterId |-> <<32>>,
                                                                                             sipTimestamp |-> <<24, 215, 89, 38, 199, 223, 108, 30>>,
                                                                                             timestamp1 |-> <<24, 215, 89, 38, 199, 218, 46, 189>>,
                                                                                             participantToken |-> <<0, 0, 0, 0, 0, 4, 9, 225>>,
                                                                                             symbolShort |-> <<81, 78, 68, 88, 32>>,
                                                                                             sipGeneratedUpdateFlag |-> <<32>>,
                                                                                             oddLotAttachmentCount |-> 1,
                                                                                             boloAppendageIndicatorChoice |-> [ tag |-> 50,
                                                                                                                                body |-> [ boloBestBidMarketCenter |-> <<80>>,
                                                                                                                                           boloBidPriceShort |-> <<9, 162>>,
                                                                                                                                           boloBidSize |-> <<0, 11>>,
                                                                                                                                           boloBestAskMarketCenter |-> <<32>>,
                                                                                                                                           boloAskPriceShort |-> <<0, 0>>,
                                                                                                                                           boloAskSize |-> <<0, 0>> ] ],
                                                                                             oddLotAttachmentTypeChoice |-> [ tag |-> 50,
                                                                                                                              body |-> [ marketCenterId |-> <<80>>,
                                                                                                                                         side |-> <<66>>,
                                                                                                                                         oddLotPriceShort |-> <<9, 162>>,
                                                                                                                                         sharesAtOddLotPrice |-> <<0, 11>> ] ] ] ] ] ] ] >> ]

RegShoShortSalePriceTestRestrictedIndicatorMessageCaptureHolds ==
    [ session |-> <<48, 48, 48, 48, 49, 49, 49, 56, 53, 81>>,
      sequenceNumber |-> <<0, 0, 0, 0, 0, 115, 226, 234>>,
      message |-> << [ messageLength |-> 41,
                       version |-> <<49>>,
                       categoryPayload |-> [ tag |-> 65,
                                             body |-> [ administrativeMessagePayload |-> [ tag |-> 86,
                                                                                           body |-> [ marketCenterOriginator |-> <<81>>,
                                                                                                      subMarketCenterId |-> <<32>>,
                                                                                                      sipTimestamp |-> <<24, 215, 89, 38, 200, 241, 201, 86>>,
                                                                                                      timestamp1 |-> <<24, 215, 89, 38, 200, 240, 237, 248>>,
                                                                                                      participantToken |-> <<75, 76, 88, 69, 82, 32, 32, 32>>,
                                                                                                      symbolLong |-> <<75, 76, 88, 69, 82, 32, 32, 32, 32, 32, 32>>,
                                                                                                      regShoAction |-> <<49>> ] ] ] ] ],
                     [ messageLength |-> 52,
                       version |-> <<49>>,
                       categoryPayload |-> [ tag |-> 81,
                                             body |-> [ quoteMessagePayload |-> [ tag |-> 67,
                                                                                  body |-> [ marketCenterOriginator |-> <<89>>,
                                                                                             subMarketCenterId |-> <<32>>,
                                                                                             sipTimestamp |-> <<24, 215, 89, 38, 200, 241, 224, 57>>,
                                                                                             timestamp1 |-> <<24, 215, 89, 38, 200, 239, 12, 59>>,
                                                                                             participantToken |-> <<0, 0, 0, 0, 0, 0, 0, 0>>,
                                                                                             symbolShort |-> <<70, 71, 83, 73, 32>>,
                                                                                             protectedBidPriceShort |-> <<7, 246>>,
                                                                                             protectedBidSizeShort |-> <<0, 100>>,
                                                                                             protectedAskPriceShort |-> <<8, 6>>,
                                                                                             protectedAskSizeShort |-> <<0, 100>>,
                                                                                             quoteCondition |-> <<82>>,
                                                                                             sipGeneratedUpdateFlag |-> <<32>>,
                                                                                             luldBboIndicator |-> <<32>>,
                                                                                             retailInterestIndicator |-> <<67>>,
                                                                                             luldNationalBboIndicator |-> <<32>>,
                                                                                             oddLotAttachmentCount |-> 0,
                                                                                             nbboAppendageIndicatorChoice |-> [ tag |-> 48, body |-> [empty |-> 0] ],
                                                                                             boloAppendageIndicatorChoice |-> [ tag |-> 49, body |-> [empty |-> 0] ],
                                                                                             oddLotAttachmentTypeChoice |-> [ tag |-> 48, body |-> [empty |-> 0] ] ] ] ] ] ] >> ]

(* Every recorded packet holds what the model's parser reads from it, apart from this module *)
CapturesHoldValues ==
    /\ DecodePacket(CombinedQuoteMessageLongFormMessageCapture).value = CombinedQuoteMessageLongFormMessageCaptureHolds
    /\ DecodePacket(CombinedQuoteMessageShortFormMessageCapture).value = CombinedQuoteMessageShortFormMessageCaptureHolds
    /\ DecodePacket(LimitUpLimitDownPriceBandMessageCapture).value = LimitUpLimitDownPriceBandMessageCaptureHolds
    /\ DecodePacket(MarketSessionOpenMessageCapture).value = MarketSessionOpenMessageCaptureHolds
    /\ DecodePacket(OddLotQuoteMessageShortFormMessageCapture).value = OddLotQuoteMessageShortFormMessageCaptureHolds
    /\ DecodePacket(RegShoShortSalePriceTestRestrictedIndicatorMessageCapture).value = RegShoShortSalePriceTestRestrictedIndicatorMessageCaptureHolds

=============================================================================

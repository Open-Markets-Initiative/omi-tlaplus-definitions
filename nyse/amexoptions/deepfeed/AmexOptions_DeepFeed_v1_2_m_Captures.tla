--------------- MODULE AmexOptions_DeepFeed_v1_2_m_Captures ----------------
(***************************************************************************)
(* Recorded New York Stock Exchange Deep Feed v1.2.m packets, as the bytes *)
(* they were captured as. Each one decodes, consumes the whole packet,     *)
(* encodes back to exactly the bytes it was read from, and holds the       *)
(* values another reader of the same model takes from those bytes.         *)
(***************************************************************************)
EXTENDS AmexOptions_DeepFeed_v1_2_m

OptionsAddOrderMessageCapture ==
    << 72, 0, 11, 2, 176, 46, 12, 0, 105, 242, 69, 97, 0, 122, 116, 24,
       16, 0, 2, 0, 51, 0, 0, 0, 0, 0, 0, 0, 105, 242, 69, 97,
       40, 0, 44, 1, 0, 0, 116, 24, 51, 152, 7, 2, 19, 0, 0, 0,
       36, 0, 0, 0, 0, 0, 51, 0, 128, 169, 3, 0, 10, 0, 0, 0,
       83, 32, 32, 32, 32, 32, 0, 78 >>

OptionsDeleteOrderMessageCapture ==
    << 41, 0, 11, 1, 203, 46, 12, 0, 49, 245, 69, 97, 0, 251, 201, 48,
       25, 0, 46, 1, 0, 209, 201, 48, 202, 136, 232, 1, 12, 0, 0, 0,
       177, 0, 0, 0, 0, 0, 51, 0, 0 >>

OptionsImbalanceMessageCapture ==
    << 81, 0, 11, 1, 186, 93, 6, 0, 73, 212, 69, 97, 0, 12, 12, 3,
       65, 0, 49, 1, 73, 212, 69, 97, 0, 233, 11, 3, 125, 192, 246, 1,
       4, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0,
       0, 0, 0, 0, 0, 0, 72, 32, 0, 0, 0, 0, 0, 0, 0, 0,
       0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0,
       0 >>

OptionsStatusMessageCapture ==
    << 39, 0, 11, 1, 78, 13, 0, 0, 22, 115, 69, 97, 0, 132, 53, 23,
       23, 0, 51, 0, 22, 115, 69, 97, 0, 31, 53, 23, 165, 91, 202, 1,
       1, 0, 0, 0, 80, 80, 126 >>

OutrightSeriesIndexMappingMessageCapture ==
    << 114, 0, 11, 3, 83, 0, 0, 0, 22, 115, 69, 97, 0, 57, 60, 19,
       55, 0, 50, 0, 188, 92, 133, 1, 0, 4, 0, 51, 70, 68, 88, 0,
       0, 0, 70, 68, 88, 0, 0, 0, 0, 0, 0, 0, 0, 128, 24, 0,
       0, 4, 100, 0, 50, 49, 49, 50, 49, 55, 1, 49, 48, 48, 0, 0,
       0, 0, 0, 0, 0, 48, 0, 20, 0, 32, 0, 22, 115, 69, 97, 0,
       205, 59, 19, 188, 92, 133, 1, 1, 0, 0, 0, 23, 0, 51, 0, 22,
       115, 69, 97, 0, 205, 59, 19, 188, 92, 133, 1, 1, 0, 0, 0, 80,
       80, 126 >>

SecurityStatusMessageCapture ==
    << 62, 0, 11, 1, 28, 0, 0, 0, 22, 115, 69, 97, 0, 78, 32, 19,
       46, 0, 34, 0, 22, 115, 69, 97, 0, 200, 31, 19, 17, 126, 0, 0,
       1, 0, 0, 0, 80, 126, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0,
       0, 0, 32, 0, 0, 0, 0, 0, 0, 0, 0, 126, 80, 0 >>

SequenceNumberResetMessageCapture ==
    << 30, 0, 12, 1, 1, 0, 0, 0, 109, 114, 69, 97, 0, 35, 190, 48,
       14, 0, 1, 0, 55, 114, 69, 97, 0, 188, 40, 26, 161, 51 >>

SourceTimeReferenceMessageCapture ==
    << 72, 0, 11, 2, 176, 46, 12, 0, 105, 242, 69, 97, 0, 122, 116, 24,
       16, 0, 2, 0, 51, 0, 0, 0, 0, 0, 0, 0, 105, 242, 69, 97,
       40, 0, 44, 1, 0, 0, 116, 24, 51, 152, 7, 2, 19, 0, 0, 0,
       36, 0, 0, 0, 0, 0, 51, 0, 128, 169, 3, 0, 10, 0, 0, 0,
       83, 32, 32, 32, 32, 32, 0, 78 >>

SymbolClearMessageCapture ==
    << 126, 0, 11, 3, 29, 0, 0, 0, 22, 115, 69, 97, 0, 91, 36, 19,
       44, 0, 3, 0, 145, 15, 0, 0, 84, 69, 86, 65, 0, 0, 0, 0,
       0, 0, 0, 0, 4, 0, 51, 78, 6, 72, 100, 0, 48, 45, 137, 0,
       0, 0, 0, 0, 0, 78, 100, 0, 1, 0, 0, 0, 20, 0, 32, 0,
       22, 115, 69, 97, 0, 154, 34, 19, 145, 15, 0, 0, 1, 0, 0, 0,
       46, 0, 34, 0, 22, 115, 69, 97, 0, 154, 34, 19, 145, 15, 0, 0,
       1, 0, 0, 0, 80, 126, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0,
       0, 0, 32, 0, 0, 0, 0, 0, 0, 0, 0, 126, 80, 0 >>

SymbolIndexMappingMessageCapture ==
    << 126, 0, 11, 3, 29, 0, 0, 0, 22, 115, 69, 97, 0, 91, 36, 19,
       44, 0, 3, 0, 145, 15, 0, 0, 84, 69, 86, 65, 0, 0, 0, 0,
       0, 0, 0, 0, 4, 0, 51, 78, 6, 72, 100, 0, 48, 45, 137, 0,
       0, 0, 0, 0, 0, 78, 100, 0, 1, 0, 0, 0, 20, 0, 32, 0,
       22, 115, 69, 97, 0, 154, 34, 19, 145, 15, 0, 0, 1, 0, 0, 0,
       46, 0, 34, 0, 22, 115, 69, 97, 0, 154, 34, 19, 145, 15, 0, 0,
       1, 0, 0, 0, 80, 126, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0,
       0, 0, 32, 0, 0, 0, 0, 0, 0, 0, 0, 126, 80, 0 >>

Captures == { OptionsAddOrderMessageCapture, OptionsDeleteOrderMessageCapture, OptionsImbalanceMessageCapture, OptionsStatusMessageCapture, OutrightSeriesIndexMappingMessageCapture, SecurityStatusMessageCapture, SequenceNumberResetMessageCapture, SourceTimeReferenceMessageCapture, SymbolClearMessageCapture, SymbolIndexMappingMessageCapture }

(* Every recorded packet reads, reads whole, and writes back unchanged *)
CapturesRoundTrip ==
    \A bytes \in Captures :
        LET read == DecodePacket(bytes)
        IN  /\ read.ok
            /\ read.rest = << >>
            /\ EncodePacket(read.value) = bytes

(* Every recorded packet is bytes *)
CapturesAreBytes == \A bytes \in Captures : \A i \in 1 .. Len(bytes) : bytes[i] \in Byte

(* The model's parser reads no value from these, which are held to the bytes that lie there: Reserved 1, Reserved 4, Reserved 2, Second Reserved 4 *)

OptionsAddOrderMessageCaptureHolds ==
    [ pktSize |-> <<72, 0>>,
      deliveryFlag |-> 11,
      seqNum |-> <<176, 46, 12, 0>>,
      sendTime |-> [ seconds |-> <<105, 242, 69, 97>>, nanoseconds |-> <<0, 122, 116, 24>> ],
      message |-> << [ payload |-> [ tag |-> 2,
                                     body |-> [ id |-> <<51, 0, 0, 0>>, symbolSeqNum |-> <<0, 0, 0, 0>>, sourceTime |-> <<105, 242, 69, 97>> ] ] ],
                     [ payload |-> [ tag |-> 300,
                                     body |-> [ sourceTimeNs |-> <<0, 0, 116, 24>>,
                                                seriesIndex |-> <<51, 152, 7, 2>>,
                                                seriesSeqNum |-> <<19, 0, 0, 0>>,
                                                orderId |-> <<36, 0, 0, 0, 0, 0, 51, 0>>,
                                                price |-> <<128, 169, 3, 0>>,
                                                volume |-> <<10, 0, 0, 0>>,
                                                side |-> <<83>>,
                                                firmId |-> <<32, 32, 32, 32, 32>>,
                                                reserved1 |-> <<0>>,
                                                custIndicator |-> <<78>> ] ] ] >> ]

OptionsDeleteOrderMessageCaptureHolds ==
    [ pktSize |-> <<41, 0>>,
      deliveryFlag |-> 11,
      seqNum |-> <<203, 46, 12, 0>>,
      sendTime |-> [ seconds |-> <<49, 245, 69, 97>>, nanoseconds |-> <<0, 251, 201, 48>> ],
      message |-> << [ payload |-> [ tag |-> 302,
                                     body |-> [ sourceTimeNs |-> <<0, 209, 201, 48>>,
                                                seriesIndex |-> <<202, 136, 232, 1>>,
                                                seriesSeqNum |-> <<12, 0, 0, 0>>,
                                                orderId |-> <<177, 0, 0, 0, 0, 0, 51, 0>>,
                                                reserved1 |-> <<0>> ] ] ] >> ]

OptionsImbalanceMessageCaptureHolds ==
    [ pktSize |-> <<81, 0>>,
      deliveryFlag |-> 11,
      seqNum |-> <<186, 93, 6, 0>>,
      sendTime |-> [ seconds |-> <<73, 212, 69, 97>>, nanoseconds |-> <<0, 12, 12, 3>> ],
      message |-> << [ payload |-> [ tag |-> 305,
                                     body |-> [ sourceTime |-> <<73, 212, 69, 97>>,
                                                sourceTimeNs |-> <<0, 233, 11, 3>>,
                                                seriesIndex |-> <<125, 192, 246, 1>>,
                                                seriesSeqNum |-> <<4, 0, 0, 0>>,
                                                reserved4 |-> <<0, 0, 0, 0>>,
                                                pairedQty |-> <<0, 0, 0, 0>>,
                                                totalImbalanceQty |-> <<0, 0, 0, 0>>,
                                                marketImbalanceQty |-> <<0, 0, 0, 0>>,
                                                reserved2 |-> <<0, 0>>,
                                                auctionType |-> <<72>>,
                                                imbalanceSide |-> <<32>>,
                                                continuousBookClearingPrice |-> <<0, 0, 0, 0>>,
                                                auctionInterestClearingPrice |-> <<0, 0, 0, 0>>,
                                                secondReserved4 |-> <<0, 0, 0, 0>>,
                                                indicativeMatchPrice |-> <<0, 0, 0, 0>>,
                                                upperCollar |-> <<0, 0, 0, 0>>,
                                                lowerCollar |-> <<0, 0, 0, 0>>,
                                                auctionStatus |-> <<0>> ] ] ] >> ]

OptionsStatusMessageCaptureHolds ==
    [ pktSize |-> <<39, 0>>,
      deliveryFlag |-> 11,
      seqNum |-> <<78, 13, 0, 0>>,
      sendTime |-> [ seconds |-> <<22, 115, 69, 97>>, nanoseconds |-> <<0, 132, 53, 23>> ],
      message |-> << [ payload |-> [ tag |-> 51,
                                     body |-> [ sourceTime |-> <<22, 115, 69, 97>>,
                                                sourceTimeNs |-> <<0, 31, 53, 23>>,
                                                seriesIndex |-> <<165, 91, 202, 1>>,
                                                seriesSeqNum |-> <<1, 0, 0, 0>>,
                                                seriesStatus |-> <<80>>,
                                                optionsStatusMarketState |-> <<80>>,
                                                optionsStatusHaltCondition |-> <<126>> ] ] ] >> ]

OutrightSeriesIndexMappingMessageCaptureHolds ==
    [ pktSize |-> <<114, 0>>,
      deliveryFlag |-> 11,
      seqNum |-> <<83, 0, 0, 0>>,
      sendTime |-> [ seconds |-> <<22, 115, 69, 97>>, nanoseconds |-> <<0, 57, 60, 19>> ],
      message |-> << [ payload |-> [ tag |-> 50,
                                     body |-> [ seriesIndex |-> <<188, 92, 133, 1>>,
                                                seriesType |-> <<0>>,
                                                marketId |-> <<4, 0>>,
                                                systemId |-> <<51>>,
                                                optionSymbolRoot |-> <<70, 68, 88, 0, 0, 0>>,
                                                underlyingSymbol |-> <<70, 68, 88, 0, 0, 0, 0, 0, 0, 0, 0>>,
                                                underlyingIndex |-> <<128, 24, 0, 0>>,
                                                priceScaleCode |-> <<4>>,
                                                contractMultiplier |-> <<100, 0>>,
                                                maturityDate |-> <<50, 49, 49, 50, 49, 55>>,
                                                putOrCall |-> <<1>>,
                                                strikePrice |-> <<49, 48, 48, 0, 0, 0, 0, 0, 0, 0>>,
                                                closingOnlyIndicator |-> <<48>>,
                                                reserved1 |-> <<0>> ] ] ],
                     [ payload |-> [ tag |-> 32,
                                     body |-> [ sourceTime |-> <<22, 115, 69, 97>>,
                                                sourceTimeNs |-> <<0, 205, 59, 19>>,
                                                symbolIndex |-> <<188, 92, 133, 1>>,
                                                nextSourceSeqNum |-> <<1, 0, 0, 0>> ] ] ],
                     [ payload |-> [ tag |-> 51,
                                     body |-> [ sourceTime |-> <<22, 115, 69, 97>>,
                                                sourceTimeNs |-> <<0, 205, 59, 19>>,
                                                seriesIndex |-> <<188, 92, 133, 1>>,
                                                seriesSeqNum |-> <<1, 0, 0, 0>>,
                                                seriesStatus |-> <<80>>,
                                                optionsStatusMarketState |-> <<80>>,
                                                optionsStatusHaltCondition |-> <<126>> ] ] ] >> ]

SecurityStatusMessageCaptureHolds ==
    [ pktSize |-> <<62, 0>>,
      deliveryFlag |-> 11,
      seqNum |-> <<28, 0, 0, 0>>,
      sendTime |-> [ seconds |-> <<22, 115, 69, 97>>, nanoseconds |-> <<0, 78, 32, 19>> ],
      message |-> << [ payload |-> [ tag |-> 34,
                                     body |-> [ sourceTime |-> <<22, 115, 69, 97>>,
                                                sourceTimeNs |-> <<0, 200, 31, 19>>,
                                                symbolIndex |-> <<17, 126, 0, 0>>,
                                                symbolSeqNum |-> <<1, 0, 0, 0>>,
                                                securityStatus |-> <<80>>,
                                                haltCondition |-> <<126>>,
                                                reserved4 |-> <<0, 0, 0, 0>>,
                                                price1 |-> <<0, 0, 0, 0>>,
                                                price2 |-> <<0, 0, 0, 0>>,
                                                ssrTriggeringExchangeId |-> <<32>>,
                                                ssrTriggeringVolume |-> <<0, 0, 0, 0>>,
                                                time |-> <<0, 0, 0, 0>>,
                                                ssrState |-> <<126>>,
                                                marketState |-> <<80>>,
                                                sessionState |-> <<0>> ] ] ] >> ]

SequenceNumberResetMessageCaptureHolds ==
    [ pktSize |-> <<30, 0>>,
      deliveryFlag |-> 12,
      seqNum |-> <<1, 0, 0, 0>>,
      sendTime |-> [ seconds |-> <<109, 114, 69, 97>>, nanoseconds |-> <<0, 35, 190, 48>> ],
      message |-> << [ payload |-> [ tag |-> 1,
                                     body |-> [ sourceTime |-> <<55, 114, 69, 97>>,
                                                sourceTimeNs |-> <<0, 188, 40, 26>>,
                                                productId |-> <<161>>,
                                                channelId |-> <<51>> ] ] ] >> ]

SourceTimeReferenceMessageCaptureHolds ==
    [ pktSize |-> <<72, 0>>,
      deliveryFlag |-> 11,
      seqNum |-> <<176, 46, 12, 0>>,
      sendTime |-> [ seconds |-> <<105, 242, 69, 97>>, nanoseconds |-> <<0, 122, 116, 24>> ],
      message |-> << [ payload |-> [ tag |-> 2,
                                     body |-> [ id |-> <<51, 0, 0, 0>>, symbolSeqNum |-> <<0, 0, 0, 0>>, sourceTime |-> <<105, 242, 69, 97>> ] ] ],
                     [ payload |-> [ tag |-> 300,
                                     body |-> [ sourceTimeNs |-> <<0, 0, 116, 24>>,
                                                seriesIndex |-> <<51, 152, 7, 2>>,
                                                seriesSeqNum |-> <<19, 0, 0, 0>>,
                                                orderId |-> <<36, 0, 0, 0, 0, 0, 51, 0>>,
                                                price |-> <<128, 169, 3, 0>>,
                                                volume |-> <<10, 0, 0, 0>>,
                                                side |-> <<83>>,
                                                firmId |-> <<32, 32, 32, 32, 32>>,
                                                reserved1 |-> <<0>>,
                                                custIndicator |-> <<78>> ] ] ] >> ]

SymbolClearMessageCaptureHolds ==
    [ pktSize |-> <<126, 0>>,
      deliveryFlag |-> 11,
      seqNum |-> <<29, 0, 0, 0>>,
      sendTime |-> [ seconds |-> <<22, 115, 69, 97>>, nanoseconds |-> <<0, 91, 36, 19>> ],
      message |-> << [ payload |-> [ tag |-> 3,
                                     body |-> [ symbolIndex |-> <<145, 15, 0, 0>>,
                                                symbol |-> <<84, 69, 86, 65, 0, 0, 0, 0, 0, 0, 0>>,
                                                reserved1 |-> <<0>>,
                                                marketId |-> <<4, 0>>,
                                                systemId |-> <<51>>,
                                                exchangeCode |-> <<78>>,
                                                symbolPriceScaleCode |-> <<6>>,
                                                securityType |-> <<72>>,
                                                lotSize |-> <<100, 0>>,
                                                prevClosePrice |-> <<48, 45, 137, 0>>,
                                                prevCloseVolume |-> <<0, 0, 0, 0>>,
                                                priceResolution |-> <<0>>,
                                                roundLot |-> <<78>>,
                                                mpv |-> <<100, 0>>,
                                                unitOfTrade |-> <<1, 0>>,
                                                lateCloseEligible |-> <<0>>,
                                                ethEligible |-> <<0>> ] ] ],
                     [ payload |-> [ tag |-> 32,
                                     body |-> [ sourceTime |-> <<22, 115, 69, 97>>,
                                                sourceTimeNs |-> <<0, 154, 34, 19>>,
                                                symbolIndex |-> <<145, 15, 0, 0>>,
                                                nextSourceSeqNum |-> <<1, 0, 0, 0>> ] ] ],
                     [ payload |-> [ tag |-> 34,
                                     body |-> [ sourceTime |-> <<22, 115, 69, 97>>,
                                                sourceTimeNs |-> <<0, 154, 34, 19>>,
                                                symbolIndex |-> <<145, 15, 0, 0>>,
                                                symbolSeqNum |-> <<1, 0, 0, 0>>,
                                                securityStatus |-> <<80>>,
                                                haltCondition |-> <<126>>,
                                                reserved4 |-> <<0, 0, 0, 0>>,
                                                price1 |-> <<0, 0, 0, 0>>,
                                                price2 |-> <<0, 0, 0, 0>>,
                                                ssrTriggeringExchangeId |-> <<32>>,
                                                ssrTriggeringVolume |-> <<0, 0, 0, 0>>,
                                                time |-> <<0, 0, 0, 0>>,
                                                ssrState |-> <<126>>,
                                                marketState |-> <<80>>,
                                                sessionState |-> <<0>> ] ] ] >> ]

SymbolIndexMappingMessageCaptureHolds ==
    [ pktSize |-> <<126, 0>>,
      deliveryFlag |-> 11,
      seqNum |-> <<29, 0, 0, 0>>,
      sendTime |-> [ seconds |-> <<22, 115, 69, 97>>, nanoseconds |-> <<0, 91, 36, 19>> ],
      message |-> << [ payload |-> [ tag |-> 3,
                                     body |-> [ symbolIndex |-> <<145, 15, 0, 0>>,
                                                symbol |-> <<84, 69, 86, 65, 0, 0, 0, 0, 0, 0, 0>>,
                                                reserved1 |-> <<0>>,
                                                marketId |-> <<4, 0>>,
                                                systemId |-> <<51>>,
                                                exchangeCode |-> <<78>>,
                                                symbolPriceScaleCode |-> <<6>>,
                                                securityType |-> <<72>>,
                                                lotSize |-> <<100, 0>>,
                                                prevClosePrice |-> <<48, 45, 137, 0>>,
                                                prevCloseVolume |-> <<0, 0, 0, 0>>,
                                                priceResolution |-> <<0>>,
                                                roundLot |-> <<78>>,
                                                mpv |-> <<100, 0>>,
                                                unitOfTrade |-> <<1, 0>>,
                                                lateCloseEligible |-> <<0>>,
                                                ethEligible |-> <<0>> ] ] ],
                     [ payload |-> [ tag |-> 32,
                                     body |-> [ sourceTime |-> <<22, 115, 69, 97>>,
                                                sourceTimeNs |-> <<0, 154, 34, 19>>,
                                                symbolIndex |-> <<145, 15, 0, 0>>,
                                                nextSourceSeqNum |-> <<1, 0, 0, 0>> ] ] ],
                     [ payload |-> [ tag |-> 34,
                                     body |-> [ sourceTime |-> <<22, 115, 69, 97>>,
                                                sourceTimeNs |-> <<0, 154, 34, 19>>,
                                                symbolIndex |-> <<145, 15, 0, 0>>,
                                                symbolSeqNum |-> <<1, 0, 0, 0>>,
                                                securityStatus |-> <<80>>,
                                                haltCondition |-> <<126>>,
                                                reserved4 |-> <<0, 0, 0, 0>>,
                                                price1 |-> <<0, 0, 0, 0>>,
                                                price2 |-> <<0, 0, 0, 0>>,
                                                ssrTriggeringExchangeId |-> <<32>>,
                                                ssrTriggeringVolume |-> <<0, 0, 0, 0>>,
                                                time |-> <<0, 0, 0, 0>>,
                                                ssrState |-> <<126>>,
                                                marketState |-> <<80>>,
                                                sessionState |-> <<0>> ] ] ] >> ]

(* Every recorded packet holds what the model's parser reads from it, apart from this module *)
CapturesHoldValues ==
    /\ DecodePacket(OptionsAddOrderMessageCapture).value = OptionsAddOrderMessageCaptureHolds
    /\ DecodePacket(OptionsDeleteOrderMessageCapture).value = OptionsDeleteOrderMessageCaptureHolds
    /\ DecodePacket(OptionsImbalanceMessageCapture).value = OptionsImbalanceMessageCaptureHolds
    /\ DecodePacket(OptionsStatusMessageCapture).value = OptionsStatusMessageCaptureHolds
    /\ DecodePacket(OutrightSeriesIndexMappingMessageCapture).value = OutrightSeriesIndexMappingMessageCaptureHolds
    /\ DecodePacket(SecurityStatusMessageCapture).value = SecurityStatusMessageCaptureHolds
    /\ DecodePacket(SequenceNumberResetMessageCapture).value = SequenceNumberResetMessageCaptureHolds
    /\ DecodePacket(SourceTimeReferenceMessageCapture).value = SourceTimeReferenceMessageCaptureHolds
    /\ DecodePacket(SymbolClearMessageCapture).value = SymbolClearMessageCaptureHolds
    /\ DecodePacket(SymbolIndexMappingMessageCapture).value = SymbolIndexMappingMessageCaptureHolds

=============================================================================

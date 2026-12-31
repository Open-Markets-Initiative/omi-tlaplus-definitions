---------------- MODULE AmexOptions_TopFeed_v1_2_k_Captures ----------------
(***************************************************************************)
(* Recorded New York Stock Exchange Top Feed v1.2.k packets, as the bytes  *)
(* they were captured as. Each one decodes, consumes the whole packet,     *)
(* encodes back to exactly the bytes it was read from, and holds the       *)
(* values another reader of the same model takes from those bytes.         *)
(***************************************************************************)
EXTENDS AmexOptions_TopFeed_v1_2_k

OptionsQuoteMessageCapture ==
    << 58, 0, 11, 1, 175, 94, 6, 0, 15, 234, 69, 97, 0, 178, 153, 17,
       42, 0, 84, 1, 0, 34, 153, 17, 13, 62, 1, 2, 3, 0, 0, 0,
       0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0,
       50, 0, 0, 0, 0, 0, 0, 0, 0, 0 >>

OptionsStatusMessageCapture ==
    << 39, 0, 11, 1, 163, 197, 4, 0, 120, 149, 69, 97, 0, 161, 17, 1,
       23, 0, 51, 0, 120, 149, 69, 97, 0, 111, 17, 1, 244, 184, 136, 1,
       2, 0, 0, 0, 66, 80, 126 >>

OutrightSeriesIndexMappingMessageCapture ==
    << 114, 0, 11, 3, 83, 0, 0, 0, 22, 115, 69, 97, 0, 88, 60, 19,
       55, 0, 50, 0, 188, 92, 133, 1, 0, 4, 0, 51, 70, 68, 88, 0,
       0, 0, 70, 68, 88, 0, 0, 0, 0, 0, 0, 0, 0, 128, 24, 0,
       0, 4, 100, 0, 50, 49, 49, 50, 49, 55, 1, 49, 48, 48, 0, 0,
       0, 0, 0, 0, 0, 48, 0, 20, 0, 32, 0, 22, 115, 69, 97, 0,
       205, 59, 19, 188, 92, 133, 1, 1, 0, 0, 0, 23, 0, 51, 0, 22,
       115, 69, 97, 0, 205, 59, 19, 188, 92, 133, 1, 1, 0, 0, 0, 80,
       80, 126 >>

SecurityStatusMessageCapture ==
    << 62, 0, 11, 1, 154, 197, 4, 0, 24, 115, 69, 97, 0, 250, 184, 13,
       46, 0, 34, 0, 24, 115, 69, 97, 0, 198, 184, 13, 29, 5, 1, 0,
       2, 0, 0, 0, 67, 126, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0,
       0, 0, 32, 0, 0, 0, 0, 0, 0, 0, 0, 69, 80, 0 >>

SequenceNumberResetMessageCapture ==
    << 30, 0, 12, 1, 1, 0, 0, 0, 109, 114, 69, 97, 0, 14, 190, 48,
       14, 0, 1, 0, 55, 114, 69, 97, 0, 188, 40, 26, 162, 51 >>

SourceTimeReferenceMessageCapture ==
    << 74, 0, 11, 2, 219, 94, 6, 0, 59, 234, 69, 97, 0, 113, 86, 33,
       16, 0, 2, 0, 51, 0, 0, 0, 0, 0, 0, 0, 59, 234, 69, 97,
       42, 0, 84, 1, 0, 3, 86, 33, 194, 99, 243, 1, 3, 0, 0, 0,
       0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0,
       50, 0, 0, 0, 0, 0, 0, 0, 0, 0 >>

SymbolClearMessageCapture ==
    << 59, 0, 11, 2, 94, 32, 0, 0, 22, 115, 69, 97, 0, 180, 60, 27,
       20, 0, 32, 0, 22, 115, 69, 97, 0, 59, 60, 27, 67, 147, 234, 1,
       1, 0, 0, 0, 23, 0, 51, 0, 22, 115, 69, 97, 0, 59, 60, 27,
       67, 147, 234, 1, 1, 0, 0, 0, 80, 80, 126 >>

SymbolIndexMappingMessageCapture ==
    << 126, 0, 11, 3, 29, 0, 0, 0, 22, 115, 69, 97, 0, 133, 36, 19,
       44, 0, 3, 0, 145, 15, 0, 0, 84, 69, 86, 65, 0, 0, 0, 0,
       0, 0, 0, 0, 4, 0, 51, 78, 6, 72, 100, 0, 48, 45, 137, 0,
       0, 0, 0, 0, 0, 78, 100, 0, 1, 0, 0, 0, 20, 0, 32, 0,
       22, 115, 69, 97, 0, 154, 34, 19, 145, 15, 0, 0, 1, 0, 0, 0,
       46, 0, 34, 0, 22, 115, 69, 97, 0, 154, 34, 19, 145, 15, 0, 0,
       1, 0, 0, 0, 80, 126, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0,
       0, 0, 32, 0, 0, 0, 0, 0, 0, 0, 0, 126, 80, 0 >>

Captures == { OptionsQuoteMessageCapture, OptionsStatusMessageCapture, OutrightSeriesIndexMappingMessageCapture, SecurityStatusMessageCapture, SequenceNumberResetMessageCapture, SourceTimeReferenceMessageCapture, SymbolClearMessageCapture, SymbolIndexMappingMessageCapture }

(* Every recorded packet reads, reads whole, and writes back unchanged *)
CapturesRoundTrip ==
    \A bytes \in Captures :
        LET read == DecodePacket(bytes)
        IN  /\ read.ok
            /\ read.rest = << >>
            /\ EncodePacket(read.value) = bytes

(* Every recorded packet is bytes *)
CapturesAreBytes == \A bytes \in Captures : \A i \in 1 .. Len(bytes) : bytes[i] \in Byte

(* The model's parser reads no value from these, which are held to the bytes that lie there: Reserved 1, Reserved 4 *)

OptionsQuoteMessageCaptureHolds ==
    [ pktSize |-> <<58, 0>>,
      deliveryFlag |-> 11,
      seqNum |-> <<175, 94, 6, 0>>,
      sendTime |-> [ seconds |-> <<15, 234, 69, 97>>, nanoseconds |-> <<0, 178, 153, 17>> ],
      message |-> << [ payload |-> [ tag |-> 340,
                                     body |-> [ sourceTimeNs |-> <<0, 34, 153, 17>>,
                                                seriesIndex |-> <<13, 62, 1, 2>>,
                                                seriesSeqNum |-> <<3, 0, 0, 0>>,
                                                askPrice |-> <<0, 0, 0, 0>>,
                                                askVolume |-> <<0, 0, 0, 0>>,
                                                bidPrice |-> <<0, 0, 0, 0>>,
                                                bidVolume |-> <<0, 0, 0, 0>>,
                                                quoteCondition |-> <<50>>,
                                                reserved1 |-> <<0>>,
                                                askCustomerVolume |-> <<0, 0, 0, 0>>,
                                                bidCustomerVolume |-> <<0, 0, 0, 0>> ] ] ] >> ]

OptionsStatusMessageCaptureHolds ==
    [ pktSize |-> <<39, 0>>,
      deliveryFlag |-> 11,
      seqNum |-> <<163, 197, 4, 0>>,
      sendTime |-> [ seconds |-> <<120, 149, 69, 97>>, nanoseconds |-> <<0, 161, 17, 1>> ],
      message |-> << [ payload |-> [ tag |-> 51,
                                     body |-> [ sourceTime |-> <<120, 149, 69, 97>>,
                                                sourceTimeNs |-> <<0, 111, 17, 1>>,
                                                seriesIndex |-> <<244, 184, 136, 1>>,
                                                seriesSeqNum |-> <<2, 0, 0, 0>>,
                                                seriesStatus |-> <<66>>,
                                                optionsStatusMarketState |-> <<80>>,
                                                optionsStatusHaltCondition |-> <<126>> ] ] ] >> ]

OutrightSeriesIndexMappingMessageCaptureHolds ==
    [ pktSize |-> <<114, 0>>,
      deliveryFlag |-> 11,
      seqNum |-> <<83, 0, 0, 0>>,
      sendTime |-> [ seconds |-> <<22, 115, 69, 97>>, nanoseconds |-> <<0, 88, 60, 19>> ],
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
      seqNum |-> <<154, 197, 4, 0>>,
      sendTime |-> [ seconds |-> <<24, 115, 69, 97>>, nanoseconds |-> <<0, 250, 184, 13>> ],
      message |-> << [ payload |-> [ tag |-> 34,
                                     body |-> [ sourceTime |-> <<24, 115, 69, 97>>,
                                                sourceTimeNs |-> <<0, 198, 184, 13>>,
                                                symbolIndex |-> <<29, 5, 1, 0>>,
                                                symbolSeqNum |-> <<2, 0, 0, 0>>,
                                                securityStatus |-> <<67>>,
                                                haltCondition |-> <<126>>,
                                                reserved4 |-> <<0, 0, 0, 0>>,
                                                price1 |-> <<0, 0, 0, 0>>,
                                                price2 |-> <<0, 0, 0, 0>>,
                                                ssrTriggeringExchangeId |-> <<32>>,
                                                ssrTriggeringVolume |-> <<0, 0, 0, 0>>,
                                                time |-> <<0, 0, 0, 0>>,
                                                ssrState |-> <<69>>,
                                                marketState |-> <<80>>,
                                                sessionState |-> <<0>> ] ] ] >> ]

SequenceNumberResetMessageCaptureHolds ==
    [ pktSize |-> <<30, 0>>,
      deliveryFlag |-> 12,
      seqNum |-> <<1, 0, 0, 0>>,
      sendTime |-> [ seconds |-> <<109, 114, 69, 97>>, nanoseconds |-> <<0, 14, 190, 48>> ],
      message |-> << [ payload |-> [ tag |-> 1,
                                     body |-> [ sourceTime |-> <<55, 114, 69, 97>>,
                                                sourceTimeNs |-> <<0, 188, 40, 26>>,
                                                productId |-> <<162>>,
                                                channelId |-> <<51>> ] ] ] >> ]

SourceTimeReferenceMessageCaptureHolds ==
    [ pktSize |-> <<74, 0>>,
      deliveryFlag |-> 11,
      seqNum |-> <<219, 94, 6, 0>>,
      sendTime |-> [ seconds |-> <<59, 234, 69, 97>>, nanoseconds |-> <<0, 113, 86, 33>> ],
      message |-> << [ payload |-> [ tag |-> 2,
                                     body |-> [ id |-> <<51, 0, 0, 0>>, symbolSeqNum |-> <<0, 0, 0, 0>>, sourceTime |-> <<59, 234, 69, 97>> ] ] ],
                     [ payload |-> [ tag |-> 340,
                                     body |-> [ sourceTimeNs |-> <<0, 3, 86, 33>>,
                                                seriesIndex |-> <<194, 99, 243, 1>>,
                                                seriesSeqNum |-> <<3, 0, 0, 0>>,
                                                askPrice |-> <<0, 0, 0, 0>>,
                                                askVolume |-> <<0, 0, 0, 0>>,
                                                bidPrice |-> <<0, 0, 0, 0>>,
                                                bidVolume |-> <<0, 0, 0, 0>>,
                                                quoteCondition |-> <<50>>,
                                                reserved1 |-> <<0>>,
                                                askCustomerVolume |-> <<0, 0, 0, 0>>,
                                                bidCustomerVolume |-> <<0, 0, 0, 0>> ] ] ] >> ]

SymbolClearMessageCaptureHolds ==
    [ pktSize |-> <<59, 0>>,
      deliveryFlag |-> 11,
      seqNum |-> <<94, 32, 0, 0>>,
      sendTime |-> [ seconds |-> <<22, 115, 69, 97>>, nanoseconds |-> <<0, 180, 60, 27>> ],
      message |-> << [ payload |-> [ tag |-> 32,
                                     body |-> [ sourceTime |-> <<22, 115, 69, 97>>,
                                                sourceTimeNs |-> <<0, 59, 60, 27>>,
                                                symbolIndex |-> <<67, 147, 234, 1>>,
                                                nextSourceSeqNum |-> <<1, 0, 0, 0>> ] ] ],
                     [ payload |-> [ tag |-> 51,
                                     body |-> [ sourceTime |-> <<22, 115, 69, 97>>,
                                                sourceTimeNs |-> <<0, 59, 60, 27>>,
                                                seriesIndex |-> <<67, 147, 234, 1>>,
                                                seriesSeqNum |-> <<1, 0, 0, 0>>,
                                                seriesStatus |-> <<80>>,
                                                optionsStatusMarketState |-> <<80>>,
                                                optionsStatusHaltCondition |-> <<126>> ] ] ] >> ]

SymbolIndexMappingMessageCaptureHolds ==
    [ pktSize |-> <<126, 0>>,
      deliveryFlag |-> 11,
      seqNum |-> <<29, 0, 0, 0>>,
      sendTime |-> [ seconds |-> <<22, 115, 69, 97>>, nanoseconds |-> <<0, 133, 36, 19>> ],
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
    /\ DecodePacket(OptionsQuoteMessageCapture).value = OptionsQuoteMessageCaptureHolds
    /\ DecodePacket(OptionsStatusMessageCapture).value = OptionsStatusMessageCaptureHolds
    /\ DecodePacket(OutrightSeriesIndexMappingMessageCapture).value = OutrightSeriesIndexMappingMessageCaptureHolds
    /\ DecodePacket(SecurityStatusMessageCapture).value = SecurityStatusMessageCaptureHolds
    /\ DecodePacket(SequenceNumberResetMessageCapture).value = SequenceNumberResetMessageCaptureHolds
    /\ DecodePacket(SourceTimeReferenceMessageCapture).value = SourceTimeReferenceMessageCaptureHolds
    /\ DecodePacket(SymbolClearMessageCapture).value = SymbolClearMessageCaptureHolds
    /\ DecodePacket(SymbolIndexMappingMessageCapture).value = SymbolIndexMappingMessageCaptureHolds

=============================================================================

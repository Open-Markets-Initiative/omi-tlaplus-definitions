--------------- MODULE ArcaOptions_DeepFeed_v1_3_a_Captures ----------------
(***************************************************************************)
(* Recorded New York Stock Exchange Deep Feed v1.3.a packets, as the bytes *)
(* they were captured as. Each one decodes, consumes the whole packet,     *)
(* encodes back to exactly the bytes it was read from, and holds the       *)
(* values another reader of the same model takes from those bytes.         *)
(***************************************************************************)
EXTENDS ArcaOptions_DeepFeed_v1_3_a

OutrightMarketDepthBuyMessageCapture ==
    << 72, 0, 11, 2, 13, 36, 0, 0, 32, 212, 111, 88, 160, 170, 255, 40,
       8, 0, 199, 1, 18, 0, 0, 0, 48, 0, 147, 1, 32, 212, 111, 88,
       96, 3, 236, 40, 8, 175, 147, 3, 3, 0, 0, 0, 80, 195, 0, 0,
       0, 0, 0, 0, 0, 0, 0, 0, 10, 0, 0, 0, 0, 0, 49, 0,
       0, 0, 0, 0, 0, 0, 0, 0 >>

OutrightMarketDepthSellMessageCapture ==
    << 72, 0, 11, 2, 11, 36, 0, 0, 32, 212, 111, 88, 168, 2, 255, 40,
       8, 0, 199, 1, 18, 0, 0, 0, 48, 0, 149, 1, 32, 212, 111, 88,
       96, 3, 236, 40, 8, 175, 147, 3, 2, 0, 0, 0, 216, 214, 0, 0,
       0, 0, 0, 0, 0, 0, 0, 0, 10, 0, 0, 0, 0, 0, 49, 0,
       0, 0, 0, 0, 0, 0, 0, 0 >>

OutrightSeriesStatusMessageCapture ==
    << 48, 0, 11, 2, 217, 19, 0, 0, 101, 211, 111, 88, 232, 56, 250, 2,
       8, 0, 199, 1, 16, 0, 0, 0, 24, 0, 165, 1, 100, 211, 111, 88,
       80, 242, 237, 46, 252, 168, 147, 3, 1, 0, 0, 0, 76, 32, 0, 0 >>

RefreshOutrightMarketDepthBuyMessageCapture ==
    << 72, 0, 3, 2, 219, 36, 0, 0, 160, 212, 111, 88, 144, 80, 83, 18,
       8, 0, 199, 1, 18, 0, 0, 0, 48, 0, 247, 1, 40, 212, 111, 88,
       232, 0, 80, 18, 8, 175, 147, 3, 14, 0, 0, 0, 0, 0, 0, 0,
       0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 49, 0,
       0, 0, 0, 0, 0, 0, 0, 0 >>

RefreshOutrightMarketDepthSellMessageCapture ==
    << 72, 0, 3, 2, 221, 36, 0, 0, 160, 212, 111, 88, 96, 213, 83, 18,
       8, 0, 199, 1, 18, 0, 0, 0, 48, 0, 249, 1, 40, 212, 111, 88,
       232, 0, 80, 18, 8, 175, 147, 3, 14, 0, 0, 0, 0, 0, 0, 0,
       0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 49, 0,
       0, 0, 0, 0, 0, 0, 0, 0 >>

SequenceNumberResetMessageCapture ==
    << 40, 0, 12, 2, 1, 0, 0, 0, 144, 210, 111, 88, 32, 60, 3, 0,
       8, 0, 199, 1, 18, 0, 0, 0, 16, 0, 1, 0, 144, 210, 111, 88,
       56, 56, 3, 0, 2, 28, 0, 0 >>

SeriesIndexMappingMessageCapture ==
    << 84, 0, 11, 2, 5, 0, 0, 0, 144, 210, 111, 88, 208, 126, 112, 44,
       8, 0, 199, 1, 18, 0, 0, 0, 60, 0, 181, 1, 69, 122, 149, 3,
       28, 0, 4, 0, 1, 0, 18, 0, 247, 0, 0, 0, 100, 0, 48, 56,
       48, 49, 49, 57, 0, 56, 53, 0, 0, 0, 0, 0, 0, 0, 0, 4,
       66, 65, 0, 0, 0, 0, 0, 0, 0, 0, 0, 87, 66, 79, 0, 0,
       211, 4, 0, 0 >>

StreamIdMessageCapture ==
    << 24, 0, 1, 1, 1, 0, 0, 0, 135, 210, 111, 88, 184, 1, 61, 4,
       8, 0, 199, 1, 16, 0, 0, 0 >>

UnderlyingIndexMappingMessageCapture ==
    << 52, 0, 11, 2, 3, 0, 0, 0, 144, 210, 111, 88, 16, 194, 106, 44,
       8, 0, 199, 1, 18, 0, 0, 0, 28, 0, 179, 1, 247, 0, 0, 0,
       66, 65, 0, 0, 0, 0, 0, 0, 0, 0, 0, 28, 4, 0, 1, 78,
       4, 67, 5, 0 >>

UnderlyingStatusMessageCapture ==
    << 48, 0, 11, 2, 175, 31, 0, 0, 133, 211, 111, 88, 112, 247, 117, 9,
       8, 0, 199, 1, 18, 0, 0, 0, 24, 0, 163, 1, 133, 211, 111, 88,
       96, 36, 104, 9, 250, 0, 0, 0, 0, 0, 0, 0, 79, 32, 0, 0 >>

Captures == { OutrightMarketDepthBuyMessageCapture, OutrightMarketDepthSellMessageCapture, OutrightSeriesStatusMessageCapture, RefreshOutrightMarketDepthBuyMessageCapture, RefreshOutrightMarketDepthSellMessageCapture, SequenceNumberResetMessageCapture, SeriesIndexMappingMessageCapture, StreamIdMessageCapture, UnderlyingIndexMappingMessageCapture, UnderlyingStatusMessageCapture }

(* Every recorded packet reads, reads whole, and writes back unchanged *)
CapturesRoundTrip ==
    \A bytes \in Captures :
        LET read == DecodePacket(bytes)
        IN  /\ read.ok
            /\ read.rest = << >>
            /\ EncodePacket(read.value) = bytes

(* Every recorded packet is bytes *)
CapturesAreBytes == \A bytes \in Captures : \A i \in 1 .. Len(bytes) : bytes[i] \in Byte

(* The model's parser reads no value from these, which are held to the bytes that lie there: Reserved 2, Reserved 1, Reserved A 1, Reserved B 1 *)

OutrightMarketDepthBuyMessageCaptureHolds ==
    [ packetSize |-> <<72, 0>>,
      deliveryFlag |-> <<11>>,
      sequenceNumber |-> <<13, 36, 0, 0>>,
      sendTime |-> [ seconds |-> <<32, 212, 111, 88>>, nanoseconds |-> <<160, 170, 255, 40>> ],
      message |-> << [ payload |-> [ tag |-> 455, body |-> [ streamId |-> <<18, 0>>, reserved2 |-> <<0, 0>> ] ] ],
                     [ payload |-> [ tag |-> 403,
                                     body |-> [ sourceTime |-> <<32, 212, 111, 88>>,
                                                sourceNs |-> <<96, 3, 236, 40>>,
                                                seriesIndex |-> <<8, 175, 147, 3>>,
                                                symbolSeqNum |-> <<3, 0, 0, 0>>,
                                                firstLevelPrice |-> <<80, 195, 0, 0>>,
                                                secondLevelPrice |-> <<0, 0, 0, 0>>,
                                                thirdLevelPrice |-> <<0, 0, 0, 0>>,
                                                firstLevelVolume |-> <<10, 0>>,
                                                secondLevelVolume |-> <<0, 0>>,
                                                thirdLevelVolume |-> <<0, 0>>,
                                                quoteCondition |-> <<49>>,
                                                reserved1 |-> <<0>>,
                                                firstLevelCustomerVolume |-> <<0, 0>>,
                                                secondLevelCustomerVolume |-> <<0, 0>>,
                                                thirdLevelCustomerVolume |-> <<0, 0>>,
                                                reserved2 |-> <<0, 0>> ] ] ] >> ]

OutrightMarketDepthSellMessageCaptureHolds ==
    [ packetSize |-> <<72, 0>>,
      deliveryFlag |-> <<11>>,
      sequenceNumber |-> <<11, 36, 0, 0>>,
      sendTime |-> [ seconds |-> <<32, 212, 111, 88>>, nanoseconds |-> <<168, 2, 255, 40>> ],
      message |-> << [ payload |-> [ tag |-> 455, body |-> [ streamId |-> <<18, 0>>, reserved2 |-> <<0, 0>> ] ] ],
                     [ payload |-> [ tag |-> 405,
                                     body |-> [ sourceTime |-> <<32, 212, 111, 88>>,
                                                sourceNs |-> <<96, 3, 236, 40>>,
                                                seriesIndex |-> <<8, 175, 147, 3>>,
                                                symbolSeqNum |-> <<2, 0, 0, 0>>,
                                                firstLevelPrice |-> <<216, 214, 0, 0>>,
                                                secondLevelPrice |-> <<0, 0, 0, 0>>,
                                                thirdLevelPrice |-> <<0, 0, 0, 0>>,
                                                firstVolume |-> <<10, 0>>,
                                                secondVolume |-> <<0, 0>>,
                                                thirdVolume |-> <<0, 0>>,
                                                quoteCondition |-> <<49>>,
                                                reserved1 |-> <<0>>,
                                                firstLevelCustomerVolume |-> <<0, 0>>,
                                                secondLevelCustomerVolume |-> <<0, 0>>,
                                                thirdLevelCustomerVolume |-> <<0, 0>>,
                                                reserved2 |-> <<0, 0>> ] ] ] >> ]

OutrightSeriesStatusMessageCaptureHolds ==
    [ packetSize |-> <<48, 0>>,
      deliveryFlag |-> <<11>>,
      sequenceNumber |-> <<217, 19, 0, 0>>,
      sendTime |-> [ seconds |-> <<101, 211, 111, 88>>, nanoseconds |-> <<232, 56, 250, 2>> ],
      message |-> << [ payload |-> [ tag |-> 455, body |-> [ streamId |-> <<16, 0>>, reserved2 |-> <<0, 0>> ] ] ],
                     [ payload |-> [ tag |-> 421,
                                     body |-> [ sourceTime |-> <<100, 211, 111, 88>>,
                                                sourceTimeNs |-> <<80, 242, 237, 46>>,
                                                seriesIndex |-> <<252, 168, 147, 3>>,
                                                symbolSeqNum |-> <<1, 0, 0, 0>>,
                                                securityStatus |-> <<76>>,
                                                haltCondition |-> <<32>>,
                                                reserved2 |-> <<0, 0>> ] ] ] >> ]

RefreshOutrightMarketDepthBuyMessageCaptureHolds ==
    [ packetSize |-> <<72, 0>>,
      deliveryFlag |-> <<3>>,
      sequenceNumber |-> <<219, 36, 0, 0>>,
      sendTime |-> [ seconds |-> <<160, 212, 111, 88>>, nanoseconds |-> <<144, 80, 83, 18>> ],
      message |-> << [ payload |-> [ tag |-> 455, body |-> [ streamId |-> <<18, 0>>, reserved2 |-> <<0, 0>> ] ] ],
                     [ payload |-> [ tag |-> 503,
                                     body |-> [ sourceTime |-> <<40, 212, 111, 88>>,
                                                sourceNs |-> <<232, 0, 80, 18>>,
                                                seriesIndex |-> <<8, 175, 147, 3>>,
                                                symbolSeqNum |-> <<14, 0, 0, 0>>,
                                                firstLevelPrice |-> <<0, 0, 0, 0>>,
                                                secondLevelPrice |-> <<0, 0, 0, 0>>,
                                                thirdLevelPrice |-> <<0, 0, 0, 0>>,
                                                firstVolume |-> <<0, 0>>,
                                                secondVolume |-> <<0, 0>>,
                                                thirdVolume |-> <<0, 0>>,
                                                quoteCondition |-> <<49>>,
                                                reserved1 |-> <<0>>,
                                                firstLevelCustomerVolume |-> <<0, 0>>,
                                                secondLevelCustomerVolume |-> <<0, 0>>,
                                                thirdLevelCustomerVolume |-> <<0, 0>>,
                                                reserved2 |-> <<0, 0>> ] ] ] >> ]

RefreshOutrightMarketDepthSellMessageCaptureHolds ==
    [ packetSize |-> <<72, 0>>,
      deliveryFlag |-> <<3>>,
      sequenceNumber |-> <<221, 36, 0, 0>>,
      sendTime |-> [ seconds |-> <<160, 212, 111, 88>>, nanoseconds |-> <<96, 213, 83, 18>> ],
      message |-> << [ payload |-> [ tag |-> 455, body |-> [ streamId |-> <<18, 0>>, reserved2 |-> <<0, 0>> ] ] ],
                     [ payload |-> [ tag |-> 505,
                                     body |-> [ sourceTime |-> <<40, 212, 111, 88>>,
                                                sourceTimeNs |-> <<232, 0, 80, 18>>,
                                                seriesIndex |-> <<8, 175, 147, 3>>,
                                                symbolSeqNum |-> <<14, 0, 0, 0>>,
                                                firstLevelPrice |-> <<0, 0, 0, 0>>,
                                                secondLevelPrice |-> <<0, 0, 0, 0>>,
                                                thirdLevelPrice |-> <<0, 0, 0, 0>>,
                                                firstVolume |-> <<0, 0>>,
                                                secondVolume |-> <<0, 0>>,
                                                thirdVolume |-> <<0, 0>>,
                                                quoteCondition |-> <<49>>,
                                                reserved1 |-> <<0>>,
                                                firstLevelCustomerVolume |-> <<0, 0>>,
                                                secondLevelCustomerVolume |-> <<0, 0>>,
                                                thirdLevelCustomerVolume |-> <<0, 0>>,
                                                reserved2 |-> <<0, 0>> ] ] ] >> ]

SequenceNumberResetMessageCaptureHolds ==
    [ packetSize |-> <<40, 0>>,
      deliveryFlag |-> <<12>>,
      sequenceNumber |-> <<1, 0, 0, 0>>,
      sendTime |-> [ seconds |-> <<144, 210, 111, 88>>, nanoseconds |-> <<32, 60, 3, 0>> ],
      message |-> << [ payload |-> [ tag |-> 455, body |-> [ streamId |-> <<18, 0>>, reserved2 |-> <<0, 0>> ] ] ],
                     [ payload |-> [ tag |-> 1,
                                     body |-> [ sourceTime |-> <<144, 210, 111, 88>>,
                                                sourceTimeNs |-> <<56, 56, 3, 0>>,
                                                productId |-> <<2>>,
                                                channelId |-> <<28>>,
                                                reserved2 |-> <<0, 0>> ] ] ] >> ]

SeriesIndexMappingMessageCaptureHolds ==
    [ packetSize |-> <<84, 0>>,
      deliveryFlag |-> <<11>>,
      sequenceNumber |-> <<5, 0, 0, 0>>,
      sendTime |-> [ seconds |-> <<144, 210, 111, 88>>, nanoseconds |-> <<208, 126, 112, 44>> ],
      message |-> << [ payload |-> [ tag |-> 455, body |-> [ streamId |-> <<18, 0>>, reserved2 |-> <<0, 0>> ] ] ],
                     [ payload |-> [ tag |-> 437,
                                     body |-> [ seriesIndex |-> <<69, 122, 149, 3>>,
                                                channelId |-> <<28>>,
                                                reservedA1 |-> <<0>>,
                                                marketId |-> <<4, 0>>,
                                                systemId |-> <<1>>,
                                                reservedB1 |-> <<0>>,
                                                streamId |-> <<18, 0>>,
                                                underlyingIndex |-> <<247, 0, 0, 0>>,
                                                contractMultiplier |-> <<100, 0>>,
                                                maturityDate |-> <<48, 56, 48, 49, 49, 57>>,
                                                putOrCall |-> <<0>>,
                                                strikePrice |-> <<56, 53, 0, 0, 0, 0, 0, 0, 0, 0>>,
                                                priceScaleCode |-> <<4>>,
                                                underlyingSymbol |-> <<66, 65, 0, 0, 0, 0, 0, 0, 0, 0, 0>>,
                                                optionSymbolRoot |-> <<87, 66, 79, 0, 0>>,
                                                groupId |-> <<211, 4, 0, 0>> ] ] ] >> ]

StreamIdMessageCaptureHolds ==
    [ packetSize |-> <<24, 0>>,
      deliveryFlag |-> <<1>>,
      sequenceNumber |-> <<1, 0, 0, 0>>,
      sendTime |-> [ seconds |-> <<135, 210, 111, 88>>, nanoseconds |-> <<184, 1, 61, 4>> ],
      message |-> << [ payload |-> [ tag |-> 455, body |-> [ streamId |-> <<16, 0>>, reserved2 |-> <<0, 0>> ] ] ] >> ]

UnderlyingIndexMappingMessageCaptureHolds ==
    [ packetSize |-> <<52, 0>>,
      deliveryFlag |-> <<11>>,
      sequenceNumber |-> <<3, 0, 0, 0>>,
      sendTime |-> [ seconds |-> <<144, 210, 111, 88>>, nanoseconds |-> <<16, 194, 106, 44>> ],
      message |-> << [ payload |-> [ tag |-> 455, body |-> [ streamId |-> <<18, 0>>, reserved2 |-> <<0, 0>> ] ] ],
                     [ payload |-> [ tag |-> 435,
                                     body |-> [ underlyingIndex |-> <<247, 0, 0, 0>>,
                                                underlyingSymbol |-> <<66, 65, 0, 0, 0, 0, 0, 0, 0, 0, 0>>,
                                                channelId |-> <<28>>,
                                                marketId |-> <<4, 0>>,
                                                systemId |-> <<1>>,
                                                exchangeCode |-> <<78>>,
                                                priceScaleCode |-> <<4>>,
                                                securityType |-> <<67>>,
                                                priceResolution |-> <<5>>,
                                                reserved1 |-> <<0>> ] ] ] >> ]

UnderlyingStatusMessageCaptureHolds ==
    [ packetSize |-> <<48, 0>>,
      deliveryFlag |-> <<11>>,
      sequenceNumber |-> <<175, 31, 0, 0>>,
      sendTime |-> [ seconds |-> <<133, 211, 111, 88>>, nanoseconds |-> <<112, 247, 117, 9>> ],
      message |-> << [ payload |-> [ tag |-> 455, body |-> [ streamId |-> <<18, 0>>, reserved2 |-> <<0, 0>> ] ] ],
                     [ payload |-> [ tag |-> 419,
                                     body |-> [ sourceTime |-> <<133, 211, 111, 88>>,
                                                sourceTimeNs |-> <<96, 36, 104, 9>>,
                                                underlyingIndex |-> <<250, 0, 0, 0>>,
                                                underlyingSeqNum |-> <<0, 0, 0, 0>>,
                                                securityStatus |-> <<79>>,
                                                haltCondition |-> <<32>>,
                                                reserved2 |-> <<0, 0>> ] ] ] >> ]

(* Every recorded packet holds what the model's parser reads from it, apart from this module *)
CapturesHoldValues ==
    /\ DecodePacket(OutrightMarketDepthBuyMessageCapture).value = OutrightMarketDepthBuyMessageCaptureHolds
    /\ DecodePacket(OutrightMarketDepthSellMessageCapture).value = OutrightMarketDepthSellMessageCaptureHolds
    /\ DecodePacket(OutrightSeriesStatusMessageCapture).value = OutrightSeriesStatusMessageCaptureHolds
    /\ DecodePacket(RefreshOutrightMarketDepthBuyMessageCapture).value = RefreshOutrightMarketDepthBuyMessageCaptureHolds
    /\ DecodePacket(RefreshOutrightMarketDepthSellMessageCapture).value = RefreshOutrightMarketDepthSellMessageCaptureHolds
    /\ DecodePacket(SequenceNumberResetMessageCapture).value = SequenceNumberResetMessageCaptureHolds
    /\ DecodePacket(SeriesIndexMappingMessageCapture).value = SeriesIndexMappingMessageCaptureHolds
    /\ DecodePacket(StreamIdMessageCapture).value = StreamIdMessageCaptureHolds
    /\ DecodePacket(UnderlyingIndexMappingMessageCapture).value = UnderlyingIndexMappingMessageCaptureHolds
    /\ DecodePacket(UnderlyingStatusMessageCapture).value = UnderlyingStatusMessageCaptureHolds

=============================================================================

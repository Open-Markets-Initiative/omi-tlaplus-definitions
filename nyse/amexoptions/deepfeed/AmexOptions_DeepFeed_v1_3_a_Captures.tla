--------------- MODULE AmexOptions_DeepFeed_v1_3_a_Captures ----------------
(***************************************************************************)
(* Recorded New York Stock Exchange Deep Feed v1.3.a packets, as the bytes *)
(* they were captured as. Each one decodes, consumes the whole packet,     *)
(* encodes back to exactly the bytes it was read from, and holds the       *)
(* values another reader of the same model takes from those bytes.         *)
(***************************************************************************)
EXTENDS AmexOptions_DeepFeed_v1_3_a

OutrightMarketDepthBuyMessageCapture ==
    << 72, 0, 11, 2, 211, 25, 101, 0, 240, 68, 238, 99, 32, 78, 0, 0,
       8, 0, 199, 1, 98, 0, 0, 0, 48, 0, 147, 1, 239, 68, 238, 99,
       40, 112, 154, 59, 211, 60, 135, 15, 152, 12, 0, 0, 36, 113, 1, 0,
       84, 105, 1, 0, 96, 103, 1, 0, 1, 0, 2, 0, 3, 0, 49, 0,
       0, 0, 0, 0, 0, 0, 0, 0 >>

OutrightMarketDepthSellMessageCapture ==
    << 72, 0, 11, 2, 224, 114, 154, 1, 240, 68, 238, 99, 88, 27, 0, 0,
       8, 0, 199, 1, 49, 1, 0, 0, 48, 0, 149, 1, 239, 68, 238, 99,
       144, 53, 154, 59, 11, 110, 141, 15, 223, 75, 0, 0, 56, 193, 1, 0,
       44, 195, 1, 0, 200, 13, 2, 0, 8, 0, 175, 0, 1, 0, 49, 0,
       0, 0, 0, 0, 0, 0, 0, 0 >>

RefreshOutrightMarketDepthBuyMessageCapture ==
    << 72, 0, 3, 2, 28, 215, 59, 1, 240, 68, 238, 99, 128, 169, 3, 0,
       8, 0, 199, 1, 209, 0, 0, 0, 48, 0, 247, 1, 235, 61, 238, 99,
       128, 130, 183, 44, 171, 41, 144, 15, 34, 0, 0, 0, 0, 0, 0, 0,
       0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 49, 0,
       0, 0, 0, 0, 0, 0, 0, 0 >>

RefreshOutrightMarketDepthSellMessageCapture ==
    << 72, 0, 3, 2, 188, 212, 113, 0, 240, 68, 238, 99, 152, 206, 17, 0,
       8, 0, 199, 1, 82, 0, 0, 0, 48, 0, 249, 1, 137, 67, 238, 99,
       144, 148, 177, 56, 161, 206, 133, 15, 18, 0, 0, 0, 148, 17, 0, 0,
       80, 195, 0, 0, 0, 0, 0, 0, 35, 0, 3, 0, 0, 0, 49, 0,
       0, 0, 0, 0, 0, 0, 0, 0 >>

StreamIdMessageCapture ==
    << 72, 0, 11, 2, 224, 114, 154, 1, 240, 68, 238, 99, 88, 27, 0, 0,
       8, 0, 199, 1, 49, 1, 0, 0, 48, 0, 149, 1, 239, 68, 238, 99,
       144, 53, 154, 59, 11, 110, 141, 15, 223, 75, 0, 0, 56, 193, 1, 0,
       44, 195, 1, 0, 200, 13, 2, 0, 8, 0, 175, 0, 1, 0, 49, 0,
       0, 0, 0, 0, 0, 0, 0, 0 >>

Captures == { OutrightMarketDepthBuyMessageCapture, OutrightMarketDepthSellMessageCapture, RefreshOutrightMarketDepthBuyMessageCapture, RefreshOutrightMarketDepthSellMessageCapture, StreamIdMessageCapture }

(* Every recorded packet reads, reads whole, and writes back unchanged *)
CapturesRoundTrip ==
    \A bytes \in Captures :
        LET read == DecodePacket(bytes)
        IN  /\ read.ok
            /\ read.rest = << >>
            /\ EncodePacket(read.value) = bytes

(* Every recorded packet is bytes *)
CapturesAreBytes == \A bytes \in Captures : \A i \in 1 .. Len(bytes) : bytes[i] \in Byte

(* The model's parser reads no value from these, which are held to the bytes that lie there: Reserved 2, Reserved 1 *)

OutrightMarketDepthBuyMessageCaptureHolds ==
    [ packetSize |-> <<72, 0>>,
      deliveryFlag |-> <<11>>,
      sequenceNumber |-> <<211, 25, 101, 0>>,
      sendTime |-> [ seconds |-> <<240, 68, 238, 99>>, nanoseconds |-> <<32, 78, 0, 0>> ],
      message |-> << [ payload |-> [ tag |-> 455, body |-> [ streamId |-> <<98, 0>>, reserved2 |-> <<0, 0>> ] ] ],
                     [ payload |-> [ tag |-> 403,
                                     body |-> [ sourceTime |-> <<239, 68, 238, 99>>,
                                                sourceNs |-> <<40, 112, 154, 59>>,
                                                seriesIndex |-> <<211, 60, 135, 15>>,
                                                symbolSeqNum |-> <<152, 12, 0, 0>>,
                                                firstLevelPrice |-> <<36, 113, 1, 0>>,
                                                secondLevelPrice |-> <<84, 105, 1, 0>>,
                                                thirdLevelPrice |-> <<96, 103, 1, 0>>,
                                                firstLevelVolume |-> <<1, 0>>,
                                                secondLevelVolume |-> <<2, 0>>,
                                                thirdLevelVolume |-> <<3, 0>>,
                                                quoteCondition |-> <<49>>,
                                                reserved1 |-> <<0>>,
                                                firstLevelCustomerVolume |-> <<0, 0>>,
                                                secondLevelCustomerVolume |-> <<0, 0>>,
                                                thirdLevelCustomerVolume |-> <<0, 0>>,
                                                reserved2 |-> <<0, 0>> ] ] ] >> ]

OutrightMarketDepthSellMessageCaptureHolds ==
    [ packetSize |-> <<72, 0>>,
      deliveryFlag |-> <<11>>,
      sequenceNumber |-> <<224, 114, 154, 1>>,
      sendTime |-> [ seconds |-> <<240, 68, 238, 99>>, nanoseconds |-> <<88, 27, 0, 0>> ],
      message |-> << [ payload |-> [ tag |-> 455, body |-> [ streamId |-> <<49, 1>>, reserved2 |-> <<0, 0>> ] ] ],
                     [ payload |-> [ tag |-> 405,
                                     body |-> [ sourceTime |-> <<239, 68, 238, 99>>,
                                                sourceNs |-> <<144, 53, 154, 59>>,
                                                seriesIndex |-> <<11, 110, 141, 15>>,
                                                symbolSeqNum |-> <<223, 75, 0, 0>>,
                                                firstLevelPrice |-> <<56, 193, 1, 0>>,
                                                secondLevelPrice |-> <<44, 195, 1, 0>>,
                                                thirdLevelPrice |-> <<200, 13, 2, 0>>,
                                                firstVolume |-> <<8, 0>>,
                                                secondVolume |-> <<175, 0>>,
                                                thirdVolume |-> <<1, 0>>,
                                                quoteCondition |-> <<49>>,
                                                reserved1 |-> <<0>>,
                                                firstLevelCustomerVolume |-> <<0, 0>>,
                                                secondLevelCustomerVolume |-> <<0, 0>>,
                                                thirdLevelCustomerVolume |-> <<0, 0>>,
                                                reserved2 |-> <<0, 0>> ] ] ] >> ]

RefreshOutrightMarketDepthBuyMessageCaptureHolds ==
    [ packetSize |-> <<72, 0>>,
      deliveryFlag |-> <<3>>,
      sequenceNumber |-> <<28, 215, 59, 1>>,
      sendTime |-> [ seconds |-> <<240, 68, 238, 99>>, nanoseconds |-> <<128, 169, 3, 0>> ],
      message |-> << [ payload |-> [ tag |-> 455, body |-> [ streamId |-> <<209, 0>>, reserved2 |-> <<0, 0>> ] ] ],
                     [ payload |-> [ tag |-> 503,
                                     body |-> [ sourceTime |-> <<235, 61, 238, 99>>,
                                                sourceNs |-> <<128, 130, 183, 44>>,
                                                seriesIndex |-> <<171, 41, 144, 15>>,
                                                symbolSeqNum |-> <<34, 0, 0, 0>>,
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
      sequenceNumber |-> <<188, 212, 113, 0>>,
      sendTime |-> [ seconds |-> <<240, 68, 238, 99>>, nanoseconds |-> <<152, 206, 17, 0>> ],
      message |-> << [ payload |-> [ tag |-> 455, body |-> [ streamId |-> <<82, 0>>, reserved2 |-> <<0, 0>> ] ] ],
                     [ payload |-> [ tag |-> 505,
                                     body |-> [ sourceTime |-> <<137, 67, 238, 99>>,
                                                sourceTimeNs |-> <<144, 148, 177, 56>>,
                                                seriesIndex |-> <<161, 206, 133, 15>>,
                                                symbolSeqNum |-> <<18, 0, 0, 0>>,
                                                firstLevelPrice |-> <<148, 17, 0, 0>>,
                                                secondLevelPrice |-> <<80, 195, 0, 0>>,
                                                thirdLevelPrice |-> <<0, 0, 0, 0>>,
                                                firstVolume |-> <<35, 0>>,
                                                secondVolume |-> <<3, 0>>,
                                                thirdVolume |-> <<0, 0>>,
                                                quoteCondition |-> <<49>>,
                                                reserved1 |-> <<0>>,
                                                firstLevelCustomerVolume |-> <<0, 0>>,
                                                secondLevelCustomerVolume |-> <<0, 0>>,
                                                thirdLevelCustomerVolume |-> <<0, 0>>,
                                                reserved2 |-> <<0, 0>> ] ] ] >> ]

StreamIdMessageCaptureHolds ==
    [ packetSize |-> <<72, 0>>,
      deliveryFlag |-> <<11>>,
      sequenceNumber |-> <<224, 114, 154, 1>>,
      sendTime |-> [ seconds |-> <<240, 68, 238, 99>>, nanoseconds |-> <<88, 27, 0, 0>> ],
      message |-> << [ payload |-> [ tag |-> 455, body |-> [ streamId |-> <<49, 1>>, reserved2 |-> <<0, 0>> ] ] ],
                     [ payload |-> [ tag |-> 405,
                                     body |-> [ sourceTime |-> <<239, 68, 238, 99>>,
                                                sourceNs |-> <<144, 53, 154, 59>>,
                                                seriesIndex |-> <<11, 110, 141, 15>>,
                                                symbolSeqNum |-> <<223, 75, 0, 0>>,
                                                firstLevelPrice |-> <<56, 193, 1, 0>>,
                                                secondLevelPrice |-> <<44, 195, 1, 0>>,
                                                thirdLevelPrice |-> <<200, 13, 2, 0>>,
                                                firstVolume |-> <<8, 0>>,
                                                secondVolume |-> <<175, 0>>,
                                                thirdVolume |-> <<1, 0>>,
                                                quoteCondition |-> <<49>>,
                                                reserved1 |-> <<0>>,
                                                firstLevelCustomerVolume |-> <<0, 0>>,
                                                secondLevelCustomerVolume |-> <<0, 0>>,
                                                thirdLevelCustomerVolume |-> <<0, 0>>,
                                                reserved2 |-> <<0, 0>> ] ] ] >> ]

(* Every recorded packet holds what the model's parser reads from it, apart from this module *)
CapturesHoldValues ==
    /\ DecodePacket(OutrightMarketDepthBuyMessageCapture).value = OutrightMarketDepthBuyMessageCaptureHolds
    /\ DecodePacket(OutrightMarketDepthSellMessageCapture).value = OutrightMarketDepthSellMessageCaptureHolds
    /\ DecodePacket(RefreshOutrightMarketDepthBuyMessageCapture).value = RefreshOutrightMarketDepthBuyMessageCaptureHolds
    /\ DecodePacket(RefreshOutrightMarketDepthSellMessageCapture).value = RefreshOutrightMarketDepthSellMessageCaptureHolds
    /\ DecodePacket(StreamIdMessageCapture).value = StreamIdMessageCaptureHolds

=============================================================================

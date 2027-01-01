--------------- MODULE ArcaOptions_DeepFeed_v1_2_m_Captures ----------------
(***************************************************************************)
(* Recorded New York Stock Exchange Deep Feed v1.2.m packets, as the bytes *)
(* they were captured as. Each one decodes, consumes the whole packet,     *)
(* encodes back to exactly the bytes it was read from, and holds the       *)
(* values another reader of the same model takes from those bytes.         *)
(***************************************************************************)
EXTENDS ArcaOptions_DeepFeed_v1_2_m

OptionsAddOrderMessageCapture ==
    << 56, 0, 11, 1, 208, 80, 8, 0, 202, 175, 180, 97, 0, 252, 103, 38,
       40, 0, 44, 1, 0, 206, 103, 38, 80, 11, 13, 2, 4, 0, 0, 0,
       3, 0, 0, 0, 4, 0, 51, 0, 176, 173, 1, 0, 10, 0, 0, 0,
       83, 32, 32, 32, 32, 32, 0, 78 >>

OptionsCrossTradeMessageCapture ==
    << 129, 0, 11, 3, 218, 20, 9, 0, 151, 182, 180, 97, 0, 154, 53, 32,
       29, 0, 55, 1, 0, 85, 53, 32, 234, 190, 210, 1, 9, 0, 0, 0,
       14, 101, 37, 0, 140, 179, 1, 0, 7, 0, 0, 0, 79, 42, 0, 47,
       1, 0, 85, 53, 32, 234, 190, 210, 1, 10, 0, 0, 0, 220, 92, 0,
       0, 4, 0, 51, 0, 96, 1, 0, 0, 140, 179, 1, 0, 7, 0, 0,
       0, 0, 0, 73, 0, 0, 0, 42, 0, 47, 1, 0, 85, 53, 32, 234,
       190, 210, 1, 11, 0, 0, 0, 194, 49, 0, 0, 4, 0, 51, 0, 96,
       1, 0, 0, 140, 179, 1, 0, 7, 0, 0, 0, 0, 0, 73, 0, 0,
       0 >>

OptionsDeleteOrderMessageCapture ==
    << 41, 0, 11, 1, 205, 80, 8, 0, 201, 175, 180, 97, 0, 162, 72, 32,
       25, 0, 46, 1, 0, 134, 72, 32, 178, 63, 217, 1, 5, 0, 0, 0,
       6, 0, 0, 0, 4, 0, 51, 0, 0 >>

OptionsImbalanceMessageCapture ==
    << 81, 0, 11, 1, 32, 140, 6, 0, 238, 149, 180, 97, 0, 191, 231, 24,
       65, 0, 49, 1, 238, 149, 180, 97, 0, 161, 231, 24, 200, 102, 21, 2,
       4, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0,
       0, 0, 0, 0, 0, 0, 72, 32, 0, 0, 0, 0, 0, 0, 0, 0,
       0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0,
       0 >>

OptionsModifyOrderMessageCapture ==
    << 51, 0, 11, 1, 224, 80, 8, 0, 211, 175, 180, 97, 0, 22, 162, 51,
       35, 0, 45, 1, 0, 245, 161, 51, 109, 113, 35, 2, 5, 0, 0, 0,
       15, 0, 0, 0, 4, 0, 51, 0, 16, 158, 1, 0, 3, 0, 0, 0,
       0, 0, 0 >>

OptionsNonDisplayedTradeMessageCapture ==
    << 50, 0, 11, 1, 233, 55, 9, 0, 151, 182, 180, 97, 0, 142, 243, 45,
       34, 0, 54, 1, 0, 246, 242, 45, 153, 150, 26, 2, 5, 0, 0, 0,
       56, 8, 0, 0, 0, 0, 0, 0, 10, 0, 0, 0, 1, 102, 0, 0,
       0, 0 >>

OptionsOrderExecutionMessageCapture ==
    << 58, 0, 11, 1, 11, 71, 10, 0, 238, 182, 180, 97, 0, 223, 174, 37,
       42, 0, 47, 1, 0, 156, 174, 37, 154, 37, 198, 1, 6, 0, 0, 0,
       84, 99, 0, 0, 4, 0, 51, 0, 187, 15, 0, 0, 76, 148, 1, 0,
       10, 0, 0, 0, 1, 0, 73, 0, 0, 0 >>

OptionsReplaceOrderMessageCapture ==
    << 59, 0, 11, 1, 188, 87, 8, 0, 61, 178, 180, 97, 0, 106, 1, 13,
       43, 0, 48, 1, 0, 61, 1, 13, 135, 182, 243, 1, 5, 0, 0, 0,
       49, 21, 0, 0, 4, 0, 51, 0, 43, 36, 0, 0, 4, 0, 51, 0,
       160, 134, 1, 0, 10, 0, 0, 0, 0, 0, 78 >>

OptionsStatusMessageCapture ==
    << 39, 0, 11, 1, 108, 37, 0, 0, 236, 60, 180, 97, 0, 156, 2, 59,
       23, 0, 51, 0, 236, 60, 180, 97, 0, 55, 2, 59, 60, 100, 229, 1,
       1, 0, 0, 0, 80, 80, 126 >>

OutrightSeriesIndexMappingMessageCapture ==
    << 114, 0, 11, 3, 59, 0, 0, 0, 236, 60, 180, 97, 0, 186, 54, 52,
       55, 0, 50, 0, 248, 159, 136, 1, 0, 4, 0, 51, 84, 66, 84, 0,
       0, 0, 84, 66, 84, 0, 0, 0, 0, 0, 0, 0, 0, 186, 108, 0,
       0, 4, 100, 0, 50, 50, 48, 49, 50, 49, 0, 51, 52, 0, 0, 0,
       0, 0, 0, 0, 0, 48, 0, 20, 0, 32, 0, 236, 60, 180, 97, 0,
       68, 54, 52, 248, 159, 136, 1, 1, 0, 0, 0, 23, 0, 51, 0, 236,
       60, 180, 97, 0, 68, 54, 52, 248, 159, 136, 1, 1, 0, 0, 0, 80,
       80, 126 >>

SecurityStatusMessageCapture ==
    << 62, 0, 11, 1, 7, 0, 0, 0, 236, 60, 180, 97, 0, 97, 25, 52,
       46, 0, 34, 0, 236, 60, 180, 97, 0, 87, 15, 52, 137, 68, 0, 0,
       1, 0, 0, 0, 80, 126, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0,
       0, 0, 32, 0, 0, 0, 0, 0, 0, 0, 0, 126, 80, 0 >>

SequenceNumberResetMessageCapture ==
    << 30, 0, 12, 1, 1, 0, 0, 0, 46, 60, 180, 97, 0, 254, 23, 2,
       14, 0, 1, 0, 235, 59, 180, 97, 0, 131, 58, 37, 161, 51 >>

SourceTimeReferenceMessageCapture ==
    << 72, 0, 11, 2, 199, 80, 8, 0, 198, 175, 180, 97, 0, 183, 201, 49,
       16, 0, 2, 0, 51, 0, 0, 0, 0, 0, 0, 0, 198, 175, 180, 97,
       40, 0, 44, 1, 0, 114, 201, 49, 116, 175, 29, 2, 4, 0, 0, 0,
       2, 0, 0, 0, 4, 0, 51, 0, 112, 11, 2, 0, 10, 0, 0, 0,
       83, 32, 32, 32, 32, 32, 0, 67 >>

SymbolClearMessageCapture ==
    << 126, 0, 11, 3, 8, 0, 0, 0, 236, 60, 180, 97, 0, 253, 25, 52,
       44, 0, 3, 0, 186, 108, 0, 0, 84, 66, 84, 0, 0, 0, 0, 0,
       0, 0, 0, 0, 4, 0, 51, 80, 6, 69, 100, 0, 16, 128, 0, 1,
       0, 0, 0, 0, 0, 78, 100, 0, 1, 0, 0, 0, 20, 0, 32, 0,
       236, 60, 180, 97, 0, 166, 18, 52, 186, 108, 0, 0, 1, 0, 0, 0,
       46, 0, 34, 0, 236, 60, 180, 97, 0, 166, 18, 52, 186, 108, 0, 0,
       1, 0, 0, 0, 80, 126, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0,
       0, 0, 32, 0, 0, 0, 0, 0, 0, 0, 0, 126, 80, 0 >>

SymbolIndexMappingMessageCapture ==
    << 126, 0, 11, 3, 8, 0, 0, 0, 236, 60, 180, 97, 0, 253, 25, 52,
       44, 0, 3, 0, 186, 108, 0, 0, 84, 66, 84, 0, 0, 0, 0, 0,
       0, 0, 0, 0, 4, 0, 51, 80, 6, 69, 100, 0, 16, 128, 0, 1,
       0, 0, 0, 0, 0, 78, 100, 0, 1, 0, 0, 0, 20, 0, 32, 0,
       236, 60, 180, 97, 0, 166, 18, 52, 186, 108, 0, 0, 1, 0, 0, 0,
       46, 0, 34, 0, 236, 60, 180, 97, 0, 166, 18, 52, 186, 108, 0, 0,
       1, 0, 0, 0, 80, 126, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0,
       0, 0, 32, 0, 0, 0, 0, 0, 0, 0, 0, 126, 80, 0 >>

Captures == { OptionsAddOrderMessageCapture, OptionsCrossTradeMessageCapture, OptionsDeleteOrderMessageCapture, OptionsImbalanceMessageCapture, OptionsModifyOrderMessageCapture, OptionsNonDisplayedTradeMessageCapture, OptionsOrderExecutionMessageCapture, OptionsReplaceOrderMessageCapture, OptionsStatusMessageCapture, OutrightSeriesIndexMappingMessageCapture, SecurityStatusMessageCapture, SequenceNumberResetMessageCapture, SourceTimeReferenceMessageCapture, SymbolClearMessageCapture, SymbolIndexMappingMessageCapture }

(* Every recorded packet reads, reads whole, and writes back unchanged *)
CapturesRoundTrip ==
    \A bytes \in Captures :
        LET read == DecodePacket(bytes)
        IN  /\ read.ok
            /\ read.rest = << >>
            /\ EncodePacket(read.value) = bytes

(* Every recorded packet is bytes *)
CapturesAreBytes == \A bytes \in Captures : \A i \in 1 .. Len(bytes) : bytes[i] \in Byte

(* The model's parser reads no value from these, which are held to the bytes that lie there: Reserved 1, Reserved 3, Reserved 4, Reserved 2, Second Reserved 4 *)

OptionsAddOrderMessageCaptureHolds ==
    [ pktSize |-> <<56, 0>>,
      deliveryFlag |-> 11,
      seqNum |-> <<208, 80, 8, 0>>,
      sendTime |-> [ seconds |-> <<202, 175, 180, 97>>, nanoseconds |-> <<0, 252, 103, 38>> ],
      message |-> << [ payload |-> [ tag |-> 300,
                                     body |-> [ sourceTimeNs |-> <<0, 206, 103, 38>>,
                                                seriesIndex |-> <<80, 11, 13, 2>>,
                                                seriesSeqNum |-> <<4, 0, 0, 0>>,
                                                orderId |-> <<3, 0, 0, 0, 4, 0, 51, 0>>,
                                                price |-> <<176, 173, 1, 0>>,
                                                volume |-> <<10, 0, 0, 0>>,
                                                side |-> <<83>>,
                                                firmId |-> <<32, 32, 32, 32, 32>>,
                                                reserved1 |-> <<0>>,
                                                custIndicator |-> <<78>> ] ] ] >> ]

OptionsCrossTradeMessageCaptureHolds ==
    [ pktSize |-> <<129, 0>>,
      deliveryFlag |-> 11,
      seqNum |-> <<218, 20, 9, 0>>,
      sendTime |-> [ seconds |-> <<151, 182, 180, 97>>, nanoseconds |-> <<0, 154, 53, 32>> ],
      message |-> << [ payload |-> [ tag |-> 311,
                                     body |-> [ sourceTimeNs |-> <<0, 85, 53, 32>>,
                                                seriesIndex |-> <<234, 190, 210, 1>>,
                                                seriesSeqNum |-> <<9, 0, 0, 0>>,
                                                crossId |-> <<14, 101, 37, 0>>,
                                                price |-> <<140, 179, 1, 0>>,
                                                volume |-> <<7, 0, 0, 0>>,
                                                crossType |-> <<79>> ] ] ],
                     [ payload |-> [ tag |-> 303,
                                     body |-> [ sourceTimeNs |-> <<0, 85, 53, 32>>,
                                                seriesIndex |-> <<234, 190, 210, 1>>,
                                                seriesSeqNum |-> <<10, 0, 0, 0>>,
                                                orderId |-> <<220, 92, 0, 0, 4, 0, 51, 0>>,
                                                tradeId |-> <<96, 1, 0, 0>>,
                                                price |-> <<140, 179, 1, 0>>,
                                                volume |-> <<7, 0, 0, 0>>,
                                                printableFlag |-> <<0>>,
                                                reserved1 |-> <<0>>,
                                                tradeCond1 |-> <<73>>,
                                                reserved3 |-> <<0, 0, 0>> ] ] ],
                     [ payload |-> [ tag |-> 303,
                                     body |-> [ sourceTimeNs |-> <<0, 85, 53, 32>>,
                                                seriesIndex |-> <<234, 190, 210, 1>>,
                                                seriesSeqNum |-> <<11, 0, 0, 0>>,
                                                orderId |-> <<194, 49, 0, 0, 4, 0, 51, 0>>,
                                                tradeId |-> <<96, 1, 0, 0>>,
                                                price |-> <<140, 179, 1, 0>>,
                                                volume |-> <<7, 0, 0, 0>>,
                                                printableFlag |-> <<0>>,
                                                reserved1 |-> <<0>>,
                                                tradeCond1 |-> <<73>>,
                                                reserved3 |-> <<0, 0, 0>> ] ] ] >> ]

OptionsDeleteOrderMessageCaptureHolds ==
    [ pktSize |-> <<41, 0>>,
      deliveryFlag |-> 11,
      seqNum |-> <<205, 80, 8, 0>>,
      sendTime |-> [ seconds |-> <<201, 175, 180, 97>>, nanoseconds |-> <<0, 162, 72, 32>> ],
      message |-> << [ payload |-> [ tag |-> 302,
                                     body |-> [ sourceTimeNs |-> <<0, 134, 72, 32>>,
                                                seriesIndex |-> <<178, 63, 217, 1>>,
                                                seriesSeqNum |-> <<5, 0, 0, 0>>,
                                                orderId |-> <<6, 0, 0, 0, 4, 0, 51, 0>>,
                                                reserved1 |-> <<0>> ] ] ] >> ]

OptionsImbalanceMessageCaptureHolds ==
    [ pktSize |-> <<81, 0>>,
      deliveryFlag |-> 11,
      seqNum |-> <<32, 140, 6, 0>>,
      sendTime |-> [ seconds |-> <<238, 149, 180, 97>>, nanoseconds |-> <<0, 191, 231, 24>> ],
      message |-> << [ payload |-> [ tag |-> 305,
                                     body |-> [ sourceTime |-> <<238, 149, 180, 97>>,
                                                sourceTimeNs |-> <<0, 161, 231, 24>>,
                                                seriesIndex |-> <<200, 102, 21, 2>>,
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

OptionsModifyOrderMessageCaptureHolds ==
    [ pktSize |-> <<51, 0>>,
      deliveryFlag |-> 11,
      seqNum |-> <<224, 80, 8, 0>>,
      sendTime |-> [ seconds |-> <<211, 175, 180, 97>>, nanoseconds |-> <<0, 22, 162, 51>> ],
      message |-> << [ payload |-> [ tag |-> 301,
                                     body |-> [ sourceTimeNs |-> <<0, 245, 161, 51>>,
                                                seriesIndex |-> <<109, 113, 35, 2>>,
                                                seriesSeqNum |-> <<5, 0, 0, 0>>,
                                                orderId |-> <<15, 0, 0, 0, 4, 0, 51, 0>>,
                                                price |-> <<16, 158, 1, 0>>,
                                                volume |-> <<3, 0, 0, 0>>,
                                                positionChange |-> <<0>>,
                                                side |-> <<0>>,
                                                custIndicator |-> <<0>> ] ] ] >> ]

OptionsNonDisplayedTradeMessageCaptureHolds ==
    [ pktSize |-> <<50, 0>>,
      deliveryFlag |-> 11,
      seqNum |-> <<233, 55, 9, 0>>,
      sendTime |-> [ seconds |-> <<151, 182, 180, 97>>, nanoseconds |-> <<0, 142, 243, 45>> ],
      message |-> << [ payload |-> [ tag |-> 310,
                                     body |-> [ sourceTimeNs |-> <<0, 246, 242, 45>>,
                                                seriesIndex |-> <<153, 150, 26, 2>>,
                                                seriesSeqNum |-> <<5, 0, 0, 0>>,
                                                tradeId |-> <<56, 8, 0, 0>>,
                                                price |-> <<0, 0, 0, 0>>,
                                                volume |-> <<10, 0, 0, 0>>,
                                                printableFlag |-> <<1>>,
                                                nonDisplayedTradeTradeCond1 |-> <<102>>,
                                                reserved3 |-> <<0, 0, 0>>,
                                                priceType |-> <<0>> ] ] ] >> ]

OptionsOrderExecutionMessageCaptureHolds ==
    [ pktSize |-> <<58, 0>>,
      deliveryFlag |-> 11,
      seqNum |-> <<11, 71, 10, 0>>,
      sendTime |-> [ seconds |-> <<238, 182, 180, 97>>, nanoseconds |-> <<0, 223, 174, 37>> ],
      message |-> << [ payload |-> [ tag |-> 303,
                                     body |-> [ sourceTimeNs |-> <<0, 156, 174, 37>>,
                                                seriesIndex |-> <<154, 37, 198, 1>>,
                                                seriesSeqNum |-> <<6, 0, 0, 0>>,
                                                orderId |-> <<84, 99, 0, 0, 4, 0, 51, 0>>,
                                                tradeId |-> <<187, 15, 0, 0>>,
                                                price |-> <<76, 148, 1, 0>>,
                                                volume |-> <<10, 0, 0, 0>>,
                                                printableFlag |-> <<1>>,
                                                reserved1 |-> <<0>>,
                                                tradeCond1 |-> <<73>>,
                                                reserved3 |-> <<0, 0, 0>> ] ] ] >> ]

OptionsReplaceOrderMessageCaptureHolds ==
    [ pktSize |-> <<59, 0>>,
      deliveryFlag |-> 11,
      seqNum |-> <<188, 87, 8, 0>>,
      sendTime |-> [ seconds |-> <<61, 178, 180, 97>>, nanoseconds |-> <<0, 106, 1, 13>> ],
      message |-> << [ payload |-> [ tag |-> 304,
                                     body |-> [ sourceTimeNs |-> <<0, 61, 1, 13>>,
                                                seriesIndex |-> <<135, 182, 243, 1>>,
                                                seriesSeqNum |-> <<5, 0, 0, 0>>,
                                                orderId |-> <<49, 21, 0, 0, 4, 0, 51, 0>>,
                                                newOrderId |-> <<43, 36, 0, 0, 4, 0, 51, 0>>,
                                                price |-> <<160, 134, 1, 0>>,
                                                volume |-> <<10, 0, 0, 0>>,
                                                side |-> <<0>>,
                                                reserved1 |-> <<0>>,
                                                custIndicator |-> <<78>> ] ] ] >> ]

OptionsStatusMessageCaptureHolds ==
    [ pktSize |-> <<39, 0>>,
      deliveryFlag |-> 11,
      seqNum |-> <<108, 37, 0, 0>>,
      sendTime |-> [ seconds |-> <<236, 60, 180, 97>>, nanoseconds |-> <<0, 156, 2, 59>> ],
      message |-> << [ payload |-> [ tag |-> 51,
                                     body |-> [ sourceTime |-> <<236, 60, 180, 97>>,
                                                sourceTimeNs |-> <<0, 55, 2, 59>>,
                                                seriesIndex |-> <<60, 100, 229, 1>>,
                                                seriesSeqNum |-> <<1, 0, 0, 0>>,
                                                seriesStatus |-> <<80>>,
                                                optionsStatusMarketState |-> <<80>>,
                                                optionsStatusHaltCondition |-> <<126>> ] ] ] >> ]

OutrightSeriesIndexMappingMessageCaptureHolds ==
    [ pktSize |-> <<114, 0>>,
      deliveryFlag |-> 11,
      seqNum |-> <<59, 0, 0, 0>>,
      sendTime |-> [ seconds |-> <<236, 60, 180, 97>>, nanoseconds |-> <<0, 186, 54, 52>> ],
      message |-> << [ payload |-> [ tag |-> 50,
                                     body |-> [ seriesIndex |-> <<248, 159, 136, 1>>,
                                                seriesType |-> <<0>>,
                                                marketId |-> <<4, 0>>,
                                                systemId |-> <<51>>,
                                                optionSymbolRoot |-> <<84, 66, 84, 0, 0, 0>>,
                                                underlyingSymbol |-> <<84, 66, 84, 0, 0, 0, 0, 0, 0, 0, 0>>,
                                                underlyingIndex |-> <<186, 108, 0, 0>>,
                                                priceScaleCode |-> <<4>>,
                                                contractMultiplier |-> <<100, 0>>,
                                                maturityDate |-> <<50, 50, 48, 49, 50, 49>>,
                                                putOrCall |-> <<0>>,
                                                strikePrice |-> <<51, 52, 0, 0, 0, 0, 0, 0, 0, 0>>,
                                                closingOnlyIndicator |-> <<48>>,
                                                reserved1 |-> <<0>> ] ] ],
                     [ payload |-> [ tag |-> 32,
                                     body |-> [ sourceTime |-> <<236, 60, 180, 97>>,
                                                sourceTimeNs |-> <<0, 68, 54, 52>>,
                                                symbolIndex |-> <<248, 159, 136, 1>>,
                                                nextSourceSeqNum |-> <<1, 0, 0, 0>> ] ] ],
                     [ payload |-> [ tag |-> 51,
                                     body |-> [ sourceTime |-> <<236, 60, 180, 97>>,
                                                sourceTimeNs |-> <<0, 68, 54, 52>>,
                                                seriesIndex |-> <<248, 159, 136, 1>>,
                                                seriesSeqNum |-> <<1, 0, 0, 0>>,
                                                seriesStatus |-> <<80>>,
                                                optionsStatusMarketState |-> <<80>>,
                                                optionsStatusHaltCondition |-> <<126>> ] ] ] >> ]

SecurityStatusMessageCaptureHolds ==
    [ pktSize |-> <<62, 0>>,
      deliveryFlag |-> 11,
      seqNum |-> <<7, 0, 0, 0>>,
      sendTime |-> [ seconds |-> <<236, 60, 180, 97>>, nanoseconds |-> <<0, 97, 25, 52>> ],
      message |-> << [ payload |-> [ tag |-> 34,
                                     body |-> [ sourceTime |-> <<236, 60, 180, 97>>,
                                                sourceTimeNs |-> <<0, 87, 15, 52>>,
                                                symbolIndex |-> <<137, 68, 0, 0>>,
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
      sendTime |-> [ seconds |-> <<46, 60, 180, 97>>, nanoseconds |-> <<0, 254, 23, 2>> ],
      message |-> << [ payload |-> [ tag |-> 1,
                                     body |-> [ sourceTime |-> <<235, 59, 180, 97>>,
                                                sourceTimeNs |-> <<0, 131, 58, 37>>,
                                                productId |-> <<161>>,
                                                channelId |-> <<51>> ] ] ] >> ]

SourceTimeReferenceMessageCaptureHolds ==
    [ pktSize |-> <<72, 0>>,
      deliveryFlag |-> 11,
      seqNum |-> <<199, 80, 8, 0>>,
      sendTime |-> [ seconds |-> <<198, 175, 180, 97>>, nanoseconds |-> <<0, 183, 201, 49>> ],
      message |-> << [ payload |-> [ tag |-> 2,
                                     body |-> [ id |-> <<51, 0, 0, 0>>,
                                                symbolSeqNum |-> <<0, 0, 0, 0>>,
                                                sourceTime |-> <<198, 175, 180, 97>> ] ] ],
                     [ payload |-> [ tag |-> 300,
                                     body |-> [ sourceTimeNs |-> <<0, 114, 201, 49>>,
                                                seriesIndex |-> <<116, 175, 29, 2>>,
                                                seriesSeqNum |-> <<4, 0, 0, 0>>,
                                                orderId |-> <<2, 0, 0, 0, 4, 0, 51, 0>>,
                                                price |-> <<112, 11, 2, 0>>,
                                                volume |-> <<10, 0, 0, 0>>,
                                                side |-> <<83>>,
                                                firmId |-> <<32, 32, 32, 32, 32>>,
                                                reserved1 |-> <<0>>,
                                                custIndicator |-> <<67>> ] ] ] >> ]

SymbolClearMessageCaptureHolds ==
    [ pktSize |-> <<126, 0>>,
      deliveryFlag |-> 11,
      seqNum |-> <<8, 0, 0, 0>>,
      sendTime |-> [ seconds |-> <<236, 60, 180, 97>>, nanoseconds |-> <<0, 253, 25, 52>> ],
      message |-> << [ payload |-> [ tag |-> 3,
                                     body |-> [ symbolIndex |-> <<186, 108, 0, 0>>,
                                                symbol |-> <<84, 66, 84, 0, 0, 0, 0, 0, 0, 0, 0>>,
                                                reserved1 |-> <<0>>,
                                                marketId |-> <<4, 0>>,
                                                systemId |-> <<51>>,
                                                exchangeCode |-> <<80>>,
                                                symbolPriceScaleCode |-> <<6>>,
                                                securityType |-> <<69>>,
                                                lotSize |-> <<100, 0>>,
                                                prevClosePrice |-> <<16, 128, 0, 1>>,
                                                prevCloseVolume |-> <<0, 0, 0, 0>>,
                                                priceResolution |-> <<0>>,
                                                roundLot |-> <<78>>,
                                                mpv |-> <<100, 0>>,
                                                unitOfTrade |-> <<1, 0>>,
                                                lateCloseEligible |-> <<0>>,
                                                ethEligible |-> <<0>> ] ] ],
                     [ payload |-> [ tag |-> 32,
                                     body |-> [ sourceTime |-> <<236, 60, 180, 97>>,
                                                sourceTimeNs |-> <<0, 166, 18, 52>>,
                                                symbolIndex |-> <<186, 108, 0, 0>>,
                                                nextSourceSeqNum |-> <<1, 0, 0, 0>> ] ] ],
                     [ payload |-> [ tag |-> 34,
                                     body |-> [ sourceTime |-> <<236, 60, 180, 97>>,
                                                sourceTimeNs |-> <<0, 166, 18, 52>>,
                                                symbolIndex |-> <<186, 108, 0, 0>>,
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
      seqNum |-> <<8, 0, 0, 0>>,
      sendTime |-> [ seconds |-> <<236, 60, 180, 97>>, nanoseconds |-> <<0, 253, 25, 52>> ],
      message |-> << [ payload |-> [ tag |-> 3,
                                     body |-> [ symbolIndex |-> <<186, 108, 0, 0>>,
                                                symbol |-> <<84, 66, 84, 0, 0, 0, 0, 0, 0, 0, 0>>,
                                                reserved1 |-> <<0>>,
                                                marketId |-> <<4, 0>>,
                                                systemId |-> <<51>>,
                                                exchangeCode |-> <<80>>,
                                                symbolPriceScaleCode |-> <<6>>,
                                                securityType |-> <<69>>,
                                                lotSize |-> <<100, 0>>,
                                                prevClosePrice |-> <<16, 128, 0, 1>>,
                                                prevCloseVolume |-> <<0, 0, 0, 0>>,
                                                priceResolution |-> <<0>>,
                                                roundLot |-> <<78>>,
                                                mpv |-> <<100, 0>>,
                                                unitOfTrade |-> <<1, 0>>,
                                                lateCloseEligible |-> <<0>>,
                                                ethEligible |-> <<0>> ] ] ],
                     [ payload |-> [ tag |-> 32,
                                     body |-> [ sourceTime |-> <<236, 60, 180, 97>>,
                                                sourceTimeNs |-> <<0, 166, 18, 52>>,
                                                symbolIndex |-> <<186, 108, 0, 0>>,
                                                nextSourceSeqNum |-> <<1, 0, 0, 0>> ] ] ],
                     [ payload |-> [ tag |-> 34,
                                     body |-> [ sourceTime |-> <<236, 60, 180, 97>>,
                                                sourceTimeNs |-> <<0, 166, 18, 52>>,
                                                symbolIndex |-> <<186, 108, 0, 0>>,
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
    /\ DecodePacket(OptionsCrossTradeMessageCapture).value = OptionsCrossTradeMessageCaptureHolds
    /\ DecodePacket(OptionsDeleteOrderMessageCapture).value = OptionsDeleteOrderMessageCaptureHolds
    /\ DecodePacket(OptionsImbalanceMessageCapture).value = OptionsImbalanceMessageCaptureHolds
    /\ DecodePacket(OptionsModifyOrderMessageCapture).value = OptionsModifyOrderMessageCaptureHolds
    /\ DecodePacket(OptionsNonDisplayedTradeMessageCapture).value = OptionsNonDisplayedTradeMessageCaptureHolds
    /\ DecodePacket(OptionsOrderExecutionMessageCapture).value = OptionsOrderExecutionMessageCaptureHolds
    /\ DecodePacket(OptionsReplaceOrderMessageCapture).value = OptionsReplaceOrderMessageCaptureHolds
    /\ DecodePacket(OptionsStatusMessageCapture).value = OptionsStatusMessageCaptureHolds
    /\ DecodePacket(OutrightSeriesIndexMappingMessageCapture).value = OutrightSeriesIndexMappingMessageCaptureHolds
    /\ DecodePacket(SecurityStatusMessageCapture).value = SecurityStatusMessageCaptureHolds
    /\ DecodePacket(SequenceNumberResetMessageCapture).value = SequenceNumberResetMessageCaptureHolds
    /\ DecodePacket(SourceTimeReferenceMessageCapture).value = SourceTimeReferenceMessageCaptureHolds
    /\ DecodePacket(SymbolClearMessageCapture).value = SymbolClearMessageCaptureHolds
    /\ DecodePacket(SymbolIndexMappingMessageCapture).value = SymbolIndexMappingMessageCaptureHolds

=============================================================================

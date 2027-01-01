----- MODULE NyseEquities_IntegratedFeedRetransmission_v2_5_g_Captures -----
(***************************************************************************)
(* Recorded New York Stock Exchange Integrated Feed Retransmission v2.5.g  *)
(* packets, as the bytes they were captured as. Each one decodes, consumes *)
(* the whole packet, encodes back to exactly the bytes it was read from,   *)
(* and holds the values another reader of the same model takes from those  *)
(* bytes.                                                                  *)
(***************************************************************************)
EXTENDS NyseEquities_IntegratedFeedRetransmission_v2_5_g

AddOrderMessageCapture ==
    << 55, 0, 13, 1, 58, 116, 7, 0, 90, 184, 228, 100, 208, 199, 186, 47,
       39, 0, 100, 0, 0, 64, 37, 32, 156, 22, 0, 0, 85, 184, 0, 0,
       130, 221, 9, 0, 0, 1, 53, 0, 32, 177, 16, 5, 107, 0, 0, 0,
       66, 32, 32, 32, 32, 32, 0 >>

CrossTradeMessageCapture ==
    << 45, 0, 15, 1, 232, 213, 5, 0, 89, 184, 228, 100, 240, 208, 131, 6,
       29, 0, 111, 0, 0, 1, 62, 43, 117, 163, 0, 0, 5, 5, 0, 0,
       89, 13, 0, 0, 208, 10, 56, 1, 179, 114, 0, 0, 79 >>

DeleteOrderMessageCapture ==
    << 41, 0, 15, 1, 185, 205, 5, 0, 90, 184, 228, 100, 184, 144, 122, 35,
       25, 0, 102, 0, 0, 5, 250, 43, 161, 23, 0, 0, 40, 2, 0, 0,
       8, 229, 4, 0, 0, 1, 57, 0, 0 >>

ImbalanceMessageCapture ==
    << 89, 0, 13, 1, 169, 66, 7, 0, 104, 184, 228, 100, 128, 172, 27, 48,
       73, 0, 105, 0, 103, 184, 228, 100, 0, 137, 19, 11, 105, 35, 1, 0,
       93, 0, 0, 0, 220, 119, 125, 1, 0, 0, 0, 0, 40, 10, 0, 0,
       0, 0, 0, 0, 162, 3, 77, 66, 112, 237, 125, 1, 0, 0, 0, 0,
       0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0,
       0, 0, 0, 0, 0, 0, 0, 32, 32 >>

MessageUnavailableMessageCapture ==
    << 30, 0, 21, 1, 202, 126, 11, 0, 133, 185, 228, 100, 24, 22, 162, 7,
       14, 0, 31, 0, 202, 126, 11, 0, 202, 126, 11, 0, 11, 55 >>

ModifyOrderMessageCapture ==
    << 51, 0, 13, 1, 27, 49, 7, 0, 90, 184, 228, 100, 168, 150, 230, 47,
       35, 0, 101, 0, 0, 204, 60, 32, 246, 8, 1, 0, 34, 7, 0, 0,
       38, 166, 6, 0, 0, 1, 56, 0, 16, 124, 90, 0, 245, 0, 0, 0,
       0, 66, 0 >>

NonDisplayedTradeMessageCapture ==
    << 49, 0, 13, 1, 53, 51, 7, 0, 90, 184, 228, 100, 88, 93, 40, 54,
       33, 0, 110, 0, 0, 198, 98, 34, 116, 28, 0, 0, 190, 15, 0, 0,
       107, 57, 8, 0, 96, 23, 163, 3, 1, 0, 0, 0, 1, 64, 70, 32,
       73 >>

OrderExecutionMessageCapture ==
    << 58, 0, 13, 1, 91, 218, 6, 0, 90, 184, 228, 100, 112, 58, 197, 53,
       42, 0, 103, 0, 0, 89, 116, 34, 22, 35, 0, 0, 188, 3, 0, 0,
       219, 104, 6, 0, 0, 1, 52, 0, 185, 138, 8, 0, 176, 135, 13, 6,
       1, 0, 0, 0, 1, 0, 64, 70, 32, 73 >>

ReplaceOrderMessageCapture ==
    << 58, 0, 13, 1, 193, 172, 6, 0, 90, 184, 228, 100, 232, 227, 8, 48,
       42, 0, 104, 0, 0, 159, 89, 32, 14, 26, 1, 0, 92, 1, 0, 0,
       139, 84, 10, 0, 0, 1, 54, 0, 109, 105, 10, 0, 0, 1, 54, 0,
       176, 122, 72, 0, 100, 0, 0, 0, 66, 0 >>

RetailPriceImprovementMessageCapture ==
    << 33, 0, 13, 1, 167, 225, 6, 0, 91, 184, 228, 100, 40, 135, 203, 12,
       17, 0, 114, 0, 0, 139, 77, 49, 51, 34, 1, 0, 40, 30, 0, 0,
       65 >>

SecurityStatusMessageCapture ==
    << 62, 0, 15, 1, 52, 4, 0, 0, 22, 80, 228, 100, 144, 111, 129, 6,
       46, 0, 34, 0, 42, 57, 228, 100, 0, 117, 210, 14, 220, 38, 0, 0,
       1, 0, 0, 0, 80, 126, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0,
       0, 0, 32, 0, 0, 0, 0, 0, 0, 0, 0, 126, 80, 0 >>

SequenceNumberResetMessageCapture ==
    << 30, 0, 12, 1, 1, 0, 0, 0, 51, 57, 228, 100, 48, 193, 165, 19,
       14, 0, 1, 0, 169, 56, 228, 100, 0, 142, 111, 43, 11, 52 >>

SourceTimeReferenceMessageCapture ==
    << 32, 0, 15, 1, 210, 228, 6, 0, 91, 184, 228, 100, 24, 42, 45, 19,
       16, 0, 2, 0, 52, 0, 0, 0, 0, 0, 0, 0, 90, 184, 228, 100 >>

SymbolClearMessageCapture ==
    << 36, 0, 15, 1, 3, 0, 0, 0, 20, 80, 228, 100, 208, 114, 120, 43,
       20, 0, 32, 0, 41, 57, 228, 100, 0, 100, 58, 29, 83, 39, 0, 0,
       1, 0, 0, 0 >>

SymbolIndexMappingMessageCapture ==
    << 60, 0, 15, 1, 2, 0, 0, 0, 20, 80, 228, 100, 208, 114, 120, 43,
       44, 0, 3, 0, 83, 39, 0, 0, 87, 87, 87, 0, 0, 0, 0, 0,
       0, 0, 0, 0, 1, 0, 55, 78, 6, 67, 100, 0, 144, 226, 125, 0,
       0, 0, 0, 0, 0, 78, 100, 0, 1, 0, 0, 0 >>

Captures == { AddOrderMessageCapture, CrossTradeMessageCapture, DeleteOrderMessageCapture, ImbalanceMessageCapture, MessageUnavailableMessageCapture, ModifyOrderMessageCapture, NonDisplayedTradeMessageCapture, OrderExecutionMessageCapture, ReplaceOrderMessageCapture, RetailPriceImprovementMessageCapture, SecurityStatusMessageCapture, SequenceNumberResetMessageCapture, SourceTimeReferenceMessageCapture, SymbolClearMessageCapture, SymbolIndexMappingMessageCapture }

(* Every recorded packet reads, reads whole, and writes back unchanged *)
CapturesRoundTrip ==
    \A bytes \in Captures :
        LET read == DecodePacket(bytes)
        IN  /\ read.ok
            /\ read.rest = << >>
            /\ EncodePacket(read.value) = bytes

(* Every recorded packet is bytes *)
CapturesAreBytes == \A bytes \in Captures : \A i \in 1 .. Len(bytes) : bytes[i] \in Byte

(* The model's parser reads no value from these, which are held to the bytes that lie there: Reserved 1, Reserved 4, Reserved 2 *)

AddOrderMessageCaptureHolds ==
    [ pktSize |-> <<55, 0>>,
      deliveryFlag |-> 13,
      seqNum |-> <<58, 116, 7, 0>>,
      sendTime |-> [ seconds |-> <<90, 184, 228, 100>>, nanoseconds |-> <<208, 199, 186, 47>> ],
      message |-> << [ payload |-> [ tag |-> 100,
                                     body |-> [ sourceTimeNs |-> <<0, 64, 37, 32>>,
                                                symbolIndex |-> <<156, 22, 0, 0>>,
                                                symbolSeqNum |-> <<85, 184, 0, 0>>,
                                                orderId |-> <<130, 221, 9, 0, 0, 1, 53, 0>>,
                                                price |-> <<32, 177, 16, 5>>,
                                                volume |-> <<107, 0, 0, 0>>,
                                                side |-> <<66>>,
                                                firmId |-> <<32, 32, 32, 32, 32>>,
                                                reserved1 |-> <<0>> ] ] ] >> ]

CrossTradeMessageCaptureHolds ==
    [ pktSize |-> <<45, 0>>,
      deliveryFlag |-> 15,
      seqNum |-> <<232, 213, 5, 0>>,
      sendTime |-> [ seconds |-> <<89, 184, 228, 100>>, nanoseconds |-> <<240, 208, 131, 6>> ],
      message |-> << [ payload |-> [ tag |-> 111,
                                     body |-> [ sourceTimeNs |-> <<0, 1, 62, 43>>,
                                                symbolIndex |-> <<117, 163, 0, 0>>,
                                                symbolSeqNum |-> <<5, 5, 0, 0>>,
                                                crossId |-> <<89, 13, 0, 0>>,
                                                price |-> <<208, 10, 56, 1>>,
                                                volume |-> <<179, 114, 0, 0>>,
                                                crossType |-> <<79>> ] ] ] >> ]

DeleteOrderMessageCaptureHolds ==
    [ pktSize |-> <<41, 0>>,
      deliveryFlag |-> 15,
      seqNum |-> <<185, 205, 5, 0>>,
      sendTime |-> [ seconds |-> <<90, 184, 228, 100>>, nanoseconds |-> <<184, 144, 122, 35>> ],
      message |-> << [ payload |-> [ tag |-> 102,
                                     body |-> [ sourceTimeNs |-> <<0, 5, 250, 43>>,
                                                symbolIndex |-> <<161, 23, 0, 0>>,
                                                symbolSeqNum |-> <<40, 2, 0, 0>>,
                                                orderId |-> <<8, 229, 4, 0, 0, 1, 57, 0>>,
                                                reserved1 |-> <<0>> ] ] ] >> ]

ImbalanceMessageCaptureHolds ==
    [ pktSize |-> <<89, 0>>,
      deliveryFlag |-> 13,
      seqNum |-> <<169, 66, 7, 0>>,
      sendTime |-> [ seconds |-> <<104, 184, 228, 100>>, nanoseconds |-> <<128, 172, 27, 48>> ],
      message |-> << [ payload |-> [ tag |-> 105,
                                     body |-> [ sourceTime |-> <<103, 184, 228, 100>>,
                                                sourceTimeNs |-> <<0, 137, 19, 11>>,
                                                symbolIndex |-> <<105, 35, 1, 0>>,
                                                symbolSeqNum |-> <<93, 0, 0, 0>>,
                                                referencePrice |-> <<220, 119, 125, 1>>,
                                                pairedQty |-> <<0, 0, 0, 0>>,
                                                totalImbalanceQty |-> <<40, 10, 0, 0>>,
                                                marketImbalanceQty |-> <<0, 0, 0, 0>>,
                                                auctionTime |-> <<162, 3>>,
                                                auctionType |-> <<77>>,
                                                imbalanceSide |-> <<66>>,
                                                continuousBookClearingPrice |-> <<112, 237, 125, 1>>,
                                                auctionInterestClearingPrice |-> <<0, 0, 0, 0>>,
                                                ssrFilingPrice |-> <<0, 0, 0, 0>>,
                                                indicativeMatchPrice |-> <<0, 0, 0, 0>>,
                                                upperCollar |-> <<0, 0, 0, 0>>,
                                                lowerCollar |-> <<0, 0, 0, 0>>,
                                                auctionStatus |-> <<0>>,
                                                freezeStatus |-> <<0>>,
                                                numExtensions |-> <<0>>,
                                                unpairedQty |-> <<0, 0, 0, 0>>,
                                                unpairedSide |-> <<32>>,
                                                reserved1 |-> <<32>> ] ] ] >> ]

MessageUnavailableMessageCaptureHolds ==
    [ pktSize |-> <<30, 0>>,
      deliveryFlag |-> 21,
      seqNum |-> <<202, 126, 11, 0>>,
      sendTime |-> [ seconds |-> <<133, 185, 228, 100>>, nanoseconds |-> <<24, 22, 162, 7>> ],
      message |-> << [ payload |-> [ tag |-> 31,
                                     body |-> [ beginSeqNum |-> <<202, 126, 11, 0>>,
                                                endSeqNum |-> <<202, 126, 11, 0>>,
                                                productId |-> <<11>>,
                                                channelId |-> <<55>> ] ] ] >> ]

ModifyOrderMessageCaptureHolds ==
    [ pktSize |-> <<51, 0>>,
      deliveryFlag |-> 13,
      seqNum |-> <<27, 49, 7, 0>>,
      sendTime |-> [ seconds |-> <<90, 184, 228, 100>>, nanoseconds |-> <<168, 150, 230, 47>> ],
      message |-> << [ payload |-> [ tag |-> 101,
                                     body |-> [ sourceTimeNs |-> <<0, 204, 60, 32>>,
                                                symbolIndex |-> <<246, 8, 1, 0>>,
                                                symbolSeqNum |-> <<34, 7, 0, 0>>,
                                                orderId |-> <<38, 166, 6, 0, 0, 1, 56, 0>>,
                                                price |-> <<16, 124, 90, 0>>,
                                                volume |-> <<245, 0, 0, 0>>,
                                                positionChange |-> <<0>>,
                                                side |-> <<66>>,
                                                reserved1 |-> <<0>> ] ] ] >> ]

NonDisplayedTradeMessageCaptureHolds ==
    [ pktSize |-> <<49, 0>>,
      deliveryFlag |-> 13,
      seqNum |-> <<53, 51, 7, 0>>,
      sendTime |-> [ seconds |-> <<90, 184, 228, 100>>, nanoseconds |-> <<88, 93, 40, 54>> ],
      message |-> << [ payload |-> [ tag |-> 110,
                                     body |-> [ sourceTimeNs |-> <<0, 198, 98, 34>>,
                                                symbolIndex |-> <<116, 28, 0, 0>>,
                                                symbolSeqNum |-> <<190, 15, 0, 0>>,
                                                tradeId |-> <<107, 57, 8, 0>>,
                                                price |-> <<96, 23, 163, 3>>,
                                                volume |-> <<1, 0, 0, 0>>,
                                                printableFlag |-> <<1>>,
                                                tradeCond1 |-> <<64>>,
                                                tradeCond2 |-> <<70>>,
                                                tradeCond3 |-> <<32>>,
                                                tradeCond4 |-> <<73>> ] ] ] >> ]

OrderExecutionMessageCaptureHolds ==
    [ pktSize |-> <<58, 0>>,
      deliveryFlag |-> 13,
      seqNum |-> <<91, 218, 6, 0>>,
      sendTime |-> [ seconds |-> <<90, 184, 228, 100>>, nanoseconds |-> <<112, 58, 197, 53>> ],
      message |-> << [ payload |-> [ tag |-> 103,
                                     body |-> [ sourceTimeNs |-> <<0, 89, 116, 34>>,
                                                symbolIndex |-> <<22, 35, 0, 0>>,
                                                symbolSeqNum |-> <<188, 3, 0, 0>>,
                                                orderId |-> <<219, 104, 6, 0, 0, 1, 52, 0>>,
                                                tradeId |-> <<185, 138, 8, 0>>,
                                                price |-> <<176, 135, 13, 6>>,
                                                volume |-> <<1, 0, 0, 0>>,
                                                printableFlag |-> <<1>>,
                                                reserved1 |-> <<0>>,
                                                tradeCond1 |-> <<64>>,
                                                tradeCond2 |-> <<70>>,
                                                tradeCond3 |-> <<32>>,
                                                tradeCond4 |-> <<73>> ] ] ] >> ]

ReplaceOrderMessageCaptureHolds ==
    [ pktSize |-> <<58, 0>>,
      deliveryFlag |-> 13,
      seqNum |-> <<193, 172, 6, 0>>,
      sendTime |-> [ seconds |-> <<90, 184, 228, 100>>, nanoseconds |-> <<232, 227, 8, 48>> ],
      message |-> << [ payload |-> [ tag |-> 104,
                                     body |-> [ sourceTimeNs |-> <<0, 159, 89, 32>>,
                                                symbolIndex |-> <<14, 26, 1, 0>>,
                                                symbolSeqNum |-> <<92, 1, 0, 0>>,
                                                orderId |-> <<139, 84, 10, 0, 0, 1, 54, 0>>,
                                                newOrderId |-> <<109, 105, 10, 0, 0, 1, 54, 0>>,
                                                price |-> <<176, 122, 72, 0>>,
                                                volume |-> <<100, 0, 0, 0>>,
                                                side |-> <<66>>,
                                                reserved1 |-> <<0>> ] ] ] >> ]

RetailPriceImprovementMessageCaptureHolds ==
    [ pktSize |-> <<33, 0>>,
      deliveryFlag |-> 13,
      seqNum |-> <<167, 225, 6, 0>>,
      sendTime |-> [ seconds |-> <<91, 184, 228, 100>>, nanoseconds |-> <<40, 135, 203, 12>> ],
      message |-> << [ payload |-> [ tag |-> 114,
                                     body |-> [ sourceTimeNs |-> <<0, 139, 77, 49>>,
                                                symbolIndex |-> <<51, 34, 1, 0>>,
                                                symbolSeqNum |-> <<40, 30, 0, 0>>,
                                                rpiIndicator |-> <<65>> ] ] ] >> ]

SecurityStatusMessageCaptureHolds ==
    [ pktSize |-> <<62, 0>>,
      deliveryFlag |-> 15,
      seqNum |-> <<52, 4, 0, 0>>,
      sendTime |-> [ seconds |-> <<22, 80, 228, 100>>, nanoseconds |-> <<144, 111, 129, 6>> ],
      message |-> << [ payload |-> [ tag |-> 34,
                                     body |-> [ sourceTime |-> <<42, 57, 228, 100>>,
                                                sourceTimeNs |-> <<0, 117, 210, 14>>,
                                                symbolIndex |-> <<220, 38, 0, 0>>,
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
      sendTime |-> [ seconds |-> <<51, 57, 228, 100>>, nanoseconds |-> <<48, 193, 165, 19>> ],
      message |-> << [ payload |-> [ tag |-> 1,
                                     body |-> [ sourceTime |-> <<169, 56, 228, 100>>,
                                                sourceTimeNs |-> <<0, 142, 111, 43>>,
                                                productId |-> <<11>>,
                                                channelId |-> <<52>> ] ] ] >> ]

SourceTimeReferenceMessageCaptureHolds ==
    [ pktSize |-> <<32, 0>>,
      deliveryFlag |-> 15,
      seqNum |-> <<210, 228, 6, 0>>,
      sendTime |-> [ seconds |-> <<91, 184, 228, 100>>, nanoseconds |-> <<24, 42, 45, 19>> ],
      message |-> << [ payload |-> [ tag |-> 2,
                                     body |-> [ id |-> <<52, 0, 0, 0>>,
                                                symbolSeqNum |-> <<0, 0, 0, 0>>,
                                                sourceTime |-> <<90, 184, 228, 100>> ] ] ] >> ]

SymbolClearMessageCaptureHolds ==
    [ pktSize |-> <<36, 0>>,
      deliveryFlag |-> 15,
      seqNum |-> <<3, 0, 0, 0>>,
      sendTime |-> [ seconds |-> <<20, 80, 228, 100>>, nanoseconds |-> <<208, 114, 120, 43>> ],
      message |-> << [ payload |-> [ tag |-> 32,
                                     body |-> [ sourceTime |-> <<41, 57, 228, 100>>,
                                                sourceTimeNs |-> <<0, 100, 58, 29>>,
                                                symbolIndex |-> <<83, 39, 0, 0>>,
                                                nextSourceSeqNum |-> <<1, 0, 0, 0>> ] ] ] >> ]

SymbolIndexMappingMessageCaptureHolds ==
    [ pktSize |-> <<60, 0>>,
      deliveryFlag |-> 15,
      seqNum |-> <<2, 0, 0, 0>>,
      sendTime |-> [ seconds |-> <<20, 80, 228, 100>>, nanoseconds |-> <<208, 114, 120, 43>> ],
      message |-> << [ payload |-> [ tag |-> 3,
                                     body |-> [ symbolIndex |-> <<83, 39, 0, 0>>,
                                                symbol |-> <<87, 87, 87, 0, 0, 0, 0, 0, 0, 0, 0>>,
                                                reserved1 |-> <<0>>,
                                                marketId |-> <<1, 0>>,
                                                systemId |-> <<55>>,
                                                exchangeCode |-> <<78>>,
                                                priceScaleCode |-> <<6>>,
                                                securityType |-> <<67>>,
                                                lotSize |-> <<100, 0>>,
                                                prevClosePrice |-> <<144, 226, 125, 0>>,
                                                prevCloseVolume |-> <<0, 0, 0, 0>>,
                                                priceResolution |-> <<0>>,
                                                roundLot |-> <<78>>,
                                                mpv |-> <<100, 0>>,
                                                unitOfTrade |-> <<1, 0>>,
                                                reserved2 |-> <<0, 0>> ] ] ] >> ]

(* Every recorded packet holds what the model's parser reads from it, apart from this module *)
CapturesHoldValues ==
    /\ DecodePacket(AddOrderMessageCapture).value = AddOrderMessageCaptureHolds
    /\ DecodePacket(CrossTradeMessageCapture).value = CrossTradeMessageCaptureHolds
    /\ DecodePacket(DeleteOrderMessageCapture).value = DeleteOrderMessageCaptureHolds
    /\ DecodePacket(ImbalanceMessageCapture).value = ImbalanceMessageCaptureHolds
    /\ DecodePacket(MessageUnavailableMessageCapture).value = MessageUnavailableMessageCaptureHolds
    /\ DecodePacket(ModifyOrderMessageCapture).value = ModifyOrderMessageCaptureHolds
    /\ DecodePacket(NonDisplayedTradeMessageCapture).value = NonDisplayedTradeMessageCaptureHolds
    /\ DecodePacket(OrderExecutionMessageCapture).value = OrderExecutionMessageCaptureHolds
    /\ DecodePacket(ReplaceOrderMessageCapture).value = ReplaceOrderMessageCaptureHolds
    /\ DecodePacket(RetailPriceImprovementMessageCapture).value = RetailPriceImprovementMessageCaptureHolds
    /\ DecodePacket(SecurityStatusMessageCapture).value = SecurityStatusMessageCaptureHolds
    /\ DecodePacket(SequenceNumberResetMessageCapture).value = SequenceNumberResetMessageCaptureHolds
    /\ DecodePacket(SourceTimeReferenceMessageCapture).value = SourceTimeReferenceMessageCaptureHolds
    /\ DecodePacket(SymbolClearMessageCapture).value = SymbolClearMessageCaptureHolds
    /\ DecodePacket(SymbolIndexMappingMessageCapture).value = SymbolIndexMappingMessageCaptureHolds

=============================================================================

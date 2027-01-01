------------ MODULE NyseEquities_IntegratedFeed_v2_1_g_Captures ------------
(***************************************************************************)
(* Recorded New York Stock Exchange Integrated Feed v2.1.g packets, as the *)
(* bytes they were captured as. Each one decodes, consumes the whole       *)
(* packet, encodes back to exactly the bytes it was read from, and holds   *)
(* the values another reader of the same model takes from those bytes.     *)
(***************************************************************************)
EXTENDS NyseEquities_IntegratedFeed_v2_1_g

AddOrderMessageCapture ==
    << 55, 0, 11, 1, 221, 1, 0, 0, 167, 86, 206, 89, 202, 231, 229, 10,
       39, 0, 100, 0, 8, 83, 131, 58, 164, 44, 0, 0, 2, 0, 0, 0,
       1, 0, 0, 0, 0, 0, 0, 0, 244, 39, 2, 0, 100, 0, 0, 0,
       66, 32, 32, 32, 32, 32, 0 >>

CrossTradeMessageCapture ==
    << 45, 0, 11, 1, 182, 85, 1, 0, 184, 86, 206, 89, 31, 133, 242, 34,
       29, 0, 111, 0, 40, 107, 4, 39, 214, 40, 0, 0, 114, 0, 0, 0,
       1, 0, 0, 0, 116, 90, 4, 0, 16, 6, 0, 0, 79 >>

DeleteOrderMessageCapture ==
    << 41, 0, 11, 1, 73, 12, 0, 0, 167, 86, 206, 89, 237, 114, 181, 42,
       25, 0, 102, 0, 136, 147, 90, 37, 208, 35, 0, 0, 15, 0, 0, 0,
       220, 11, 0, 0, 0, 0, 0, 0, 0 >>

ImbalanceMessageCapture ==
    << 83, 0, 11, 1, 223, 126, 0, 0, 173, 86, 206, 89, 12, 142, 214, 34,
       67, 0, 105, 0, 200, 175, 166, 89, 56, 187, 2, 0, 145, 4, 0, 0,
       23, 0, 0, 0, 84, 194, 7, 0, 0, 0, 0, 0, 0, 0, 0, 0,
       0, 0, 0, 0, 162, 3, 77, 66, 0, 0, 0, 0, 0, 0, 0, 0,
       0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0,
       0, 0, 0 >>

ModifyOrderMessageCapture ==
    << 51, 0, 11, 1, 16, 62, 0, 0, 170, 86, 206, 89, 46, 137, 213, 15,
       35, 0, 101, 0, 104, 146, 228, 57, 155, 42, 0, 0, 20, 0, 0, 0,
       169, 59, 0, 0, 0, 0, 0, 0, 24, 72, 4, 0, 44, 1, 0, 0,
       0, 0, 0 >>

NonDisplayedTradeMessageCapture ==
    << 49, 0, 11, 1, 191, 85, 1, 0, 184, 86, 206, 89, 127, 253, 13, 35,
       33, 0, 110, 0, 40, 107, 4, 39, 214, 40, 0, 0, 123, 0, 0, 0,
       7, 0, 0, 0, 116, 90, 4, 0, 144, 1, 0, 0, 0, 1, 0, 0,
       0 >>

OrderExecutionMessageCapture ==
    << 58, 0, 11, 1, 183, 85, 1, 0, 184, 86, 206, 89, 127, 146, 245, 34,
       42, 0, 103, 0, 40, 107, 4, 39, 214, 40, 0, 0, 115, 0, 0, 0,
       108, 16, 1, 0, 0, 0, 0, 0, 2, 0, 0, 0, 116, 90, 4, 0,
       16, 0, 0, 0, 0, 0, 1, 0, 0, 0 >>

ReplaceOrderMessageCapture ==
    << 58, 0, 11, 1, 89, 19, 0, 0, 168, 86, 206, 89, 47, 67, 169, 4,
       42, 0, 104, 0, 216, 10, 62, 37, 34, 9, 0, 0, 28, 0, 0, 0,
       23, 2, 0, 0, 0, 0, 0, 0, 241, 18, 0, 0, 0, 0, 0, 0,
       240, 156, 9, 0, 44, 1, 0, 0, 0, 0 >>

SecurityStatusMessageCapture ==
    << 62, 0, 11, 1, 238, 0, 0, 0, 167, 86, 206, 89, 156, 104, 12, 8,
       46, 0, 34, 0, 43, 68, 166, 89, 16, 214, 180, 45, 145, 4, 0, 0,
       1, 0, 0, 0, 80, 32, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0,
       0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 126, 80, 32 >>

SequenceNumberResetMessageCapture ==
    << 30, 0, 12, 1, 1, 0, 0, 0, 167, 86, 206, 89, 161, 180, 56, 5,
       14, 0, 1, 0, 129, 161, 202, 89, 130, 192, 237, 11, 11, 1 >>

SourceTimeReferenceMessageCapture ==
    << 32, 0, 11, 1, 237, 0, 0, 0, 167, 86, 206, 89, 92, 91, 9, 8,
       16, 0, 2, 0, 7, 0, 0, 0, 0, 0, 0, 0, 43, 68, 166, 89 >>

SymbolIndexMappingMessageCapture ==
    << 60, 0, 11, 1, 2, 0, 0, 0, 167, 86, 206, 89, 187, 168, 59, 5,
       44, 0, 3, 0, 145, 4, 0, 0, 65, 66, 71, 0, 0, 0, 0, 0,
       0, 0, 0, 65, 1, 0, 7, 78, 4, 65, 100, 0, 84, 194, 7, 0,
       0, 0, 0, 0, 0, 78, 244, 1, 1, 0, 0, 0 >>

Captures == { AddOrderMessageCapture, CrossTradeMessageCapture, DeleteOrderMessageCapture, ImbalanceMessageCapture, ModifyOrderMessageCapture, NonDisplayedTradeMessageCapture, OrderExecutionMessageCapture, ReplaceOrderMessageCapture, SecurityStatusMessageCapture, SequenceNumberResetMessageCapture, SourceTimeReferenceMessageCapture, SymbolIndexMappingMessageCapture }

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

AddOrderMessageCaptureHolds ==
    [ packetSize |-> <<55, 0>>,
      deliveryFlag |-> <<11>>,
      sequenceNumber |-> <<221, 1, 0, 0>>,
      sendTime |-> [ seconds |-> <<167, 86, 206, 89>>, nanoseconds |-> <<202, 231, 229, 10>> ],
      message |-> << [ payload |-> [ tag |-> 100,
                                     body |-> [ sourceTimeNs |-> <<8, 83, 131, 58>>,
                                                symbolIndex |-> <<164, 44, 0, 0>>,
                                                symbolSeqNum |-> <<2, 0, 0, 0>>,
                                                orderId |-> <<1, 0, 0, 0, 0, 0, 0, 0>>,
                                                price |-> <<244, 39, 2, 0>>,
                                                volume |-> <<100, 0, 0, 0>>,
                                                side |-> <<66>>,
                                                firmId |-> <<32, 32, 32, 32, 32>>,
                                                numParitySplits |-> <<0>> ] ] ] >> ]

CrossTradeMessageCaptureHolds ==
    [ packetSize |-> <<45, 0>>,
      deliveryFlag |-> <<11>>,
      sequenceNumber |-> <<182, 85, 1, 0>>,
      sendTime |-> [ seconds |-> <<184, 86, 206, 89>>, nanoseconds |-> <<31, 133, 242, 34>> ],
      message |-> << [ payload |-> [ tag |-> 111,
                                     body |-> [ sourceTimeNs |-> <<40, 107, 4, 39>>,
                                                symbolIndex |-> <<214, 40, 0, 0>>,
                                                symbolSeqNum |-> <<114, 0, 0, 0>>,
                                                crossId |-> <<1, 0, 0, 0>>,
                                                price |-> <<116, 90, 4, 0>>,
                                                volume |-> <<16, 6, 0, 0>>,
                                                crossType |-> <<79>> ] ] ] >> ]

DeleteOrderMessageCaptureHolds ==
    [ packetSize |-> <<41, 0>>,
      deliveryFlag |-> <<11>>,
      sequenceNumber |-> <<73, 12, 0, 0>>,
      sendTime |-> [ seconds |-> <<167, 86, 206, 89>>, nanoseconds |-> <<237, 114, 181, 42>> ],
      message |-> << [ payload |-> [ tag |-> 102,
                                     body |-> [ sourceTimeNs |-> <<136, 147, 90, 37>>,
                                                symbolIndex |-> <<208, 35, 0, 0>>,
                                                symbolSeqNum |-> <<15, 0, 0, 0>>,
                                                orderId |-> <<220, 11, 0, 0, 0, 0, 0, 0>>,
                                                numParitySplits |-> <<0>> ] ] ] >> ]

ImbalanceMessageCaptureHolds ==
    [ packetSize |-> <<83, 0>>,
      deliveryFlag |-> <<11>>,
      sequenceNumber |-> <<223, 126, 0, 0>>,
      sendTime |-> [ seconds |-> <<173, 86, 206, 89>>, nanoseconds |-> <<12, 142, 214, 34>> ],
      message |-> << [ payload |-> [ tag |-> 105,
                                     body |-> [ sourceTime |-> <<200, 175, 166, 89>>,
                                                sourceTimeNs |-> <<56, 187, 2, 0>>,
                                                symbolIndex |-> <<145, 4, 0, 0>>,
                                                symbolSeqNum |-> <<23, 0, 0, 0>>,
                                                referencePrice |-> <<84, 194, 7, 0>>,
                                                pairedQty |-> <<0, 0, 0, 0>>,
                                                totalImbalanceQty |-> <<0, 0, 0, 0>>,
                                                marketImbalanceQty |-> <<0, 0, 0, 0>>,
                                                auctionTime |-> <<162, 3>>,
                                                auctionType |-> <<77>>,
                                                imbalanceSide |-> <<66>>,
                                                continuousBookClearingPrice |-> <<0, 0, 0, 0>>,
                                                closingOnlyClearingPrice |-> <<0, 0, 0, 0>>,
                                                ssrFilingPrice |-> <<0, 0, 0, 0>>,
                                                indicativeMatchPrice |-> <<0, 0, 0, 0>>,
                                                upperCollar |-> <<0, 0, 0, 0>>,
                                                lowerCollar |-> <<0, 0, 0, 0>>,
                                                auctionStatus |-> <<0>>,
                                                freezeStatus |-> <<0>>,
                                                numExtensions |-> <<0>> ] ] ] >> ]

ModifyOrderMessageCaptureHolds ==
    [ packetSize |-> <<51, 0>>,
      deliveryFlag |-> <<11>>,
      sequenceNumber |-> <<16, 62, 0, 0>>,
      sendTime |-> [ seconds |-> <<170, 86, 206, 89>>, nanoseconds |-> <<46, 137, 213, 15>> ],
      message |-> << [ payload |-> [ tag |-> 101,
                                     body |-> [ sourceTimeNs |-> <<104, 146, 228, 57>>,
                                                symbolIndex |-> <<155, 42, 0, 0>>,
                                                symbolSeqNum |-> <<20, 0, 0, 0>>,
                                                orderId |-> <<169, 59, 0, 0, 0, 0, 0, 0>>,
                                                price |-> <<24, 72, 4, 0>>,
                                                volume |-> <<44, 1, 0, 0>>,
                                                positionChange |-> <<0>>,
                                                prevPriceParitySplits |-> <<0>>,
                                                newPriceParitySplits |-> <<0>> ] ] ] >> ]

NonDisplayedTradeMessageCaptureHolds ==
    [ packetSize |-> <<49, 0>>,
      deliveryFlag |-> <<11>>,
      sequenceNumber |-> <<191, 85, 1, 0>>,
      sendTime |-> [ seconds |-> <<184, 86, 206, 89>>, nanoseconds |-> <<127, 253, 13, 35>> ],
      message |-> << [ payload |-> [ tag |-> 110,
                                     body |-> [ sourceTimeNs |-> <<40, 107, 4, 39>>,
                                                symbolIndex |-> <<214, 40, 0, 0>>,
                                                symbolSeqNum |-> <<123, 0, 0, 0>>,
                                                tradeId |-> <<7, 0, 0, 0>>,
                                                price |-> <<116, 90, 4, 0>>,
                                                volume |-> <<144, 1, 0, 0>>,
                                                printableFlag |-> <<0>>,
                                                dbExecId |-> <<1, 0, 0, 0>> ] ] ] >> ]

OrderExecutionMessageCaptureHolds ==
    [ packetSize |-> <<58, 0>>,
      deliveryFlag |-> <<11>>,
      sequenceNumber |-> <<183, 85, 1, 0>>,
      sendTime |-> [ seconds |-> <<184, 86, 206, 89>>, nanoseconds |-> <<127, 146, 245, 34>> ],
      message |-> << [ payload |-> [ tag |-> 103,
                                     body |-> [ sourceTimeNs |-> <<40, 107, 4, 39>>,
                                                symbolIndex |-> <<214, 40, 0, 0>>,
                                                symbolSeqNum |-> <<115, 0, 0, 0>>,
                                                orderId |-> <<108, 16, 1, 0, 0, 0, 0, 0>>,
                                                tradeId |-> <<2, 0, 0, 0>>,
                                                price |-> <<116, 90, 4, 0>>,
                                                volume |-> <<16, 0, 0, 0>>,
                                                printableFlag |-> <<0>>,
                                                numParitySplits |-> <<0>>,
                                                dbExecId |-> <<1, 0, 0, 0>> ] ] ] >> ]

ReplaceOrderMessageCaptureHolds ==
    [ packetSize |-> <<58, 0>>,
      deliveryFlag |-> <<11>>,
      sequenceNumber |-> <<89, 19, 0, 0>>,
      sendTime |-> [ seconds |-> <<168, 86, 206, 89>>, nanoseconds |-> <<47, 67, 169, 4>> ],
      message |-> << [ payload |-> [ tag |-> 104,
                                     body |-> [ sourceTimeNs |-> <<216, 10, 62, 37>>,
                                                symbolIndex |-> <<34, 9, 0, 0>>,
                                                symbolSeqNum |-> <<28, 0, 0, 0>>,
                                                orderId |-> <<23, 2, 0, 0, 0, 0, 0, 0>>,
                                                newOrderId |-> <<241, 18, 0, 0, 0, 0, 0, 0>>,
                                                price |-> <<240, 156, 9, 0>>,
                                                volume |-> <<44, 1, 0, 0>>,
                                                prevPriceParitySplits |-> <<0>>,
                                                newPriceParitySplits |-> <<0>> ] ] ] >> ]

SecurityStatusMessageCaptureHolds ==
    [ packetSize |-> <<62, 0>>,
      deliveryFlag |-> <<11>>,
      sequenceNumber |-> <<238, 0, 0, 0>>,
      sendTime |-> [ seconds |-> <<167, 86, 206, 89>>, nanoseconds |-> <<156, 104, 12, 8>> ],
      message |-> << [ payload |-> [ tag |-> 34,
                                     body |-> [ sourceTime |-> <<43, 68, 166, 89>>,
                                                sourceTimeNs |-> <<16, 214, 180, 45>>,
                                                symbolIndex |-> <<145, 4, 0, 0>>,
                                                symbolSeqNum |-> <<1, 0, 0, 0>>,
                                                securityStatus |-> <<80>>,
                                                haltCondition |-> <<32>>,
                                                reserved4 |-> <<0, 0, 0, 0>>,
                                                price1 |-> <<0, 0, 0, 0>>,
                                                price2 |-> <<0, 0, 0, 0>>,
                                                ssrTriggeringExchangeId |-> <<0>>,
                                                ssrTriggeringVolume |-> <<0, 0, 0, 0>>,
                                                time |-> <<0, 0, 0, 0>>,
                                                ssrState |-> <<126>>,
                                                marketState |-> <<80>>,
                                                sessionState |-> <<32>> ] ] ] >> ]

SequenceNumberResetMessageCaptureHolds ==
    [ packetSize |-> <<30, 0>>,
      deliveryFlag |-> <<12>>,
      sequenceNumber |-> <<1, 0, 0, 0>>,
      sendTime |-> [ seconds |-> <<167, 86, 206, 89>>, nanoseconds |-> <<161, 180, 56, 5>> ],
      message |-> << [ payload |-> [ tag |-> 1,
                                     body |-> [ sourceTime |-> <<129, 161, 202, 89>>,
                                                sourceTimeNs |-> <<130, 192, 237, 11>>,
                                                productId |-> <<11>>,
                                                channelId |-> <<1>> ] ] ] >> ]

SourceTimeReferenceMessageCaptureHolds ==
    [ packetSize |-> <<32, 0>>,
      deliveryFlag |-> <<11>>,
      sequenceNumber |-> <<237, 0, 0, 0>>,
      sendTime |-> [ seconds |-> <<167, 86, 206, 89>>, nanoseconds |-> <<92, 91, 9, 8>> ],
      message |-> << [ payload |-> [ tag |-> 2,
                                     body |-> [ id |-> <<7, 0, 0, 0>>, symbolSeqNum |-> <<0, 0, 0, 0>>, sourceTime |-> <<43, 68, 166, 89>> ] ] ] >> ]

SymbolIndexMappingMessageCaptureHolds ==
    [ packetSize |-> <<60, 0>>,
      deliveryFlag |-> <<11>>,
      sequenceNumber |-> <<2, 0, 0, 0>>,
      sendTime |-> [ seconds |-> <<167, 86, 206, 89>>, nanoseconds |-> <<187, 168, 59, 5>> ],
      message |-> << [ payload |-> [ tag |-> 3,
                                     body |-> [ symbolIndex |-> <<145, 4, 0, 0>>,
                                                symbol |-> <<65, 66, 71, 0, 0, 0, 0, 0, 0, 0, 0>>,
                                                reserved1 |-> <<65>>,
                                                marketId |-> <<1, 0>>,
                                                systemId |-> <<7>>,
                                                exchangeCode |-> <<78>>,
                                                priceScaleCode |-> <<4>>,
                                                securityType |-> <<65>>,
                                                lotSize |-> <<100, 0>>,
                                                prevClosePrice |-> <<84, 194, 7, 0>>,
                                                prevCloseVolume |-> <<0, 0, 0, 0>>,
                                                priceResolution |-> <<0>>,
                                                roundLot |-> <<78>>,
                                                mpv |-> <<244, 1>>,
                                                unitOfTrade |-> <<1, 0>>,
                                                reserved2 |-> <<0, 0>> ] ] ] >> ]

(* Every recorded packet holds what the model's parser reads from it, apart from this module *)
CapturesHoldValues ==
    /\ DecodePacket(AddOrderMessageCapture).value = AddOrderMessageCaptureHolds
    /\ DecodePacket(CrossTradeMessageCapture).value = CrossTradeMessageCaptureHolds
    /\ DecodePacket(DeleteOrderMessageCapture).value = DeleteOrderMessageCaptureHolds
    /\ DecodePacket(ImbalanceMessageCapture).value = ImbalanceMessageCaptureHolds
    /\ DecodePacket(ModifyOrderMessageCapture).value = ModifyOrderMessageCaptureHolds
    /\ DecodePacket(NonDisplayedTradeMessageCapture).value = NonDisplayedTradeMessageCaptureHolds
    /\ DecodePacket(OrderExecutionMessageCapture).value = OrderExecutionMessageCaptureHolds
    /\ DecodePacket(ReplaceOrderMessageCapture).value = ReplaceOrderMessageCaptureHolds
    /\ DecodePacket(SecurityStatusMessageCapture).value = SecurityStatusMessageCaptureHolds
    /\ DecodePacket(SequenceNumberResetMessageCapture).value = SequenceNumberResetMessageCaptureHolds
    /\ DecodePacket(SourceTimeReferenceMessageCapture).value = SourceTimeReferenceMessageCaptureHolds
    /\ DecodePacket(SymbolIndexMappingMessageCapture).value = SymbolIndexMappingMessageCaptureHolds

=============================================================================

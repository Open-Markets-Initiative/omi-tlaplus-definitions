------------ MODULE AmexEquities_IntegratedFeed_v2_1_g_Captures ------------
(***************************************************************************)
(* Recorded New York Stock Exchange Integrated Feed v2.1.g packets, as the *)
(* bytes they were captured as. Each one decodes, consumes the whole       *)
(* packet, encodes back to exactly the bytes it was read from, and holds   *)
(* the values another reader of the same model takes from those bytes.     *)
(***************************************************************************)
EXTENDS AmexEquities_IntegratedFeed_v2_1_g

AddOrderMessageCapture ==
    << 55, 0, 11, 1, 126, 247, 18, 0, 159, 87, 206, 89, 95, 86, 134, 45,
       39, 0, 100, 0, 64, 146, 77, 43, 207, 9, 0, 0, 27, 26, 0, 0,
       11, 57, 21, 0, 0, 0, 0, 0, 252, 116, 7, 0, 61, 0, 0, 0,
       66, 32, 32, 32, 32, 32, 0 >>

ImbalanceMessageCapture ==
    << 83, 0, 11, 1, 61, 94, 58, 0, 164, 89, 206, 89, 238, 58, 168, 22,
       67, 0, 105, 0, 64, 25, 167, 89, 0, 98, 43, 4, 107, 5, 0, 0,
       78, 54, 0, 0, 228, 219, 3, 0, 240, 60, 0, 0, 244, 1, 0, 0,
       0, 0, 0, 0, 64, 6, 67, 66, 228, 219, 3, 0, 0, 0, 0, 0,
       0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0,
       0, 0, 0 >>

OrderExecutionMessageCapture ==
    << 58, 0, 11, 1, 154, 248, 36, 0, 139, 88, 206, 89, 151, 74, 184, 49,
       42, 0, 103, 0, 32, 227, 142, 59, 145, 10, 0, 0, 231, 17, 2, 0,
       135, 125, 38, 0, 0, 0, 0, 0, 147, 120, 1, 0, 192, 237, 1, 0,
       100, 0, 0, 0, 1, 0, 168, 10, 0, 0 >>

ReplaceOrderMessageCapture ==
    << 58, 0, 11, 1, 5, 248, 36, 0, 139, 88, 206, 89, 61, 128, 241, 47,
       42, 0, 104, 0, 160, 192, 127, 26, 106, 30, 0, 0, 164, 151, 0, 0,
       170, 99, 39, 0, 0, 0, 0, 0, 3, 100, 39, 0, 0, 0, 0, 0,
       212, 130, 3, 0, 100, 0, 0, 0, 0, 0 >>

SecurityStatusMessageCapture ==
    << 62, 0, 11, 1, 242, 0, 0, 0, 159, 91, 206, 89, 205, 73, 99, 21,
       46, 0, 34, 0, 25, 211, 176, 89, 112, 90, 81, 2, 246, 168, 0, 0,
       1, 0, 0, 0, 80, 32, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0,
       0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 126, 80, 32 >>

SequenceNumberResetMessageCapture ==
    << 30, 0, 12, 1, 1, 0, 0, 0, 167, 86, 206, 89, 161, 180, 56, 5,
       14, 0, 1, 0, 129, 161, 202, 89, 130, 192, 237, 11, 11, 1 >>

SourceTimeReferenceMessageCapture ==
    << 32, 0, 11, 1, 216, 7, 0, 0, 167, 86, 206, 89, 29, 250, 38, 29,
       16, 0, 2, 0, 7, 0, 0, 0, 0, 0, 0, 0, 186, 161, 166, 89 >>

SymbolIndexMappingMessageCapture ==
    << 60, 0, 11, 1, 2, 0, 0, 0, 167, 86, 206, 89, 187, 168, 59, 5,
       44, 0, 3, 0, 145, 4, 0, 0, 65, 66, 71, 0, 0, 0, 0, 0,
       0, 0, 0, 65, 1, 0, 7, 78, 4, 65, 100, 0, 84, 194, 7, 0,
       0, 0, 0, 0, 0, 78, 244, 1, 1, 0, 0, 0 >>

Captures == { AddOrderMessageCapture, ImbalanceMessageCapture, OrderExecutionMessageCapture, ReplaceOrderMessageCapture, SecurityStatusMessageCapture, SequenceNumberResetMessageCapture, SourceTimeReferenceMessageCapture, SymbolIndexMappingMessageCapture }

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
      sequenceNumber |-> <<126, 247, 18, 0>>,
      sendTime |-> [ seconds |-> <<159, 87, 206, 89>>, nanoseconds |-> <<95, 86, 134, 45>> ],
      message |-> << [ payload |-> [ tag |-> 100,
                                     body |-> [ sourceTimeNs |-> <<64, 146, 77, 43>>,
                                                symbolIndex |-> <<207, 9, 0, 0>>,
                                                symbolSeqNum |-> <<27, 26, 0, 0>>,
                                                orderId |-> <<11, 57, 21, 0, 0, 0, 0, 0>>,
                                                price |-> <<252, 116, 7, 0>>,
                                                volume |-> <<61, 0, 0, 0>>,
                                                side |-> <<66>>,
                                                firmId |-> <<32, 32, 32, 32, 32>>,
                                                numParitySplits |-> <<0>> ] ] ] >> ]

ImbalanceMessageCaptureHolds ==
    [ packetSize |-> <<83, 0>>,
      deliveryFlag |-> <<11>>,
      sequenceNumber |-> <<61, 94, 58, 0>>,
      sendTime |-> [ seconds |-> <<164, 89, 206, 89>>, nanoseconds |-> <<238, 58, 168, 22>> ],
      message |-> << [ payload |-> [ tag |-> 105,
                                     body |-> [ sourceTime |-> <<64, 25, 167, 89>>,
                                                sourceTimeNs |-> <<0, 98, 43, 4>>,
                                                symbolIndex |-> <<107, 5, 0, 0>>,
                                                symbolSeqNum |-> <<78, 54, 0, 0>>,
                                                referencePrice |-> <<228, 219, 3, 0>>,
                                                pairedQty |-> <<240, 60, 0, 0>>,
                                                totalImbalanceQty |-> <<244, 1, 0, 0>>,
                                                marketImbalanceQty |-> <<0, 0, 0, 0>>,
                                                auctionTime |-> <<64, 6>>,
                                                auctionType |-> <<67>>,
                                                imbalanceSide |-> <<66>>,
                                                continuousBookClearingPrice |-> <<228, 219, 3, 0>>,
                                                closingOnlyClearingPrice |-> <<0, 0, 0, 0>>,
                                                ssrFilingPrice |-> <<0, 0, 0, 0>>,
                                                indicativeMatchPrice |-> <<0, 0, 0, 0>>,
                                                upperCollar |-> <<0, 0, 0, 0>>,
                                                lowerCollar |-> <<0, 0, 0, 0>>,
                                                auctionStatus |-> <<0>>,
                                                freezeStatus |-> <<0>>,
                                                numExtensions |-> <<0>> ] ] ] >> ]

OrderExecutionMessageCaptureHolds ==
    [ packetSize |-> <<58, 0>>,
      deliveryFlag |-> <<11>>,
      sequenceNumber |-> <<154, 248, 36, 0>>,
      sendTime |-> [ seconds |-> <<139, 88, 206, 89>>, nanoseconds |-> <<151, 74, 184, 49>> ],
      message |-> << [ payload |-> [ tag |-> 103,
                                     body |-> [ sourceTimeNs |-> <<32, 227, 142, 59>>,
                                                symbolIndex |-> <<145, 10, 0, 0>>,
                                                symbolSeqNum |-> <<231, 17, 2, 0>>,
                                                orderId |-> <<135, 125, 38, 0, 0, 0, 0, 0>>,
                                                tradeId |-> <<147, 120, 1, 0>>,
                                                price |-> <<192, 237, 1, 0>>,
                                                volume |-> <<100, 0, 0, 0>>,
                                                printableFlag |-> <<1>>,
                                                numParitySplits |-> <<0>>,
                                                dbExecId |-> <<168, 10, 0, 0>> ] ] ] >> ]

ReplaceOrderMessageCaptureHolds ==
    [ packetSize |-> <<58, 0>>,
      deliveryFlag |-> <<11>>,
      sequenceNumber |-> <<5, 248, 36, 0>>,
      sendTime |-> [ seconds |-> <<139, 88, 206, 89>>, nanoseconds |-> <<61, 128, 241, 47>> ],
      message |-> << [ payload |-> [ tag |-> 104,
                                     body |-> [ sourceTimeNs |-> <<160, 192, 127, 26>>,
                                                symbolIndex |-> <<106, 30, 0, 0>>,
                                                symbolSeqNum |-> <<164, 151, 0, 0>>,
                                                orderId |-> <<170, 99, 39, 0, 0, 0, 0, 0>>,
                                                newOrderId |-> <<3, 100, 39, 0, 0, 0, 0, 0>>,
                                                price |-> <<212, 130, 3, 0>>,
                                                volume |-> <<100, 0, 0, 0>>,
                                                prevPriceParitySplits |-> <<0>>,
                                                newPriceParitySplits |-> <<0>> ] ] ] >> ]

SecurityStatusMessageCaptureHolds ==
    [ packetSize |-> <<62, 0>>,
      deliveryFlag |-> <<11>>,
      sequenceNumber |-> <<242, 0, 0, 0>>,
      sendTime |-> [ seconds |-> <<159, 91, 206, 89>>, nanoseconds |-> <<205, 73, 99, 21>> ],
      message |-> << [ payload |-> [ tag |-> 34,
                                     body |-> [ sourceTime |-> <<25, 211, 176, 89>>,
                                                sourceTimeNs |-> <<112, 90, 81, 2>>,
                                                symbolIndex |-> <<246, 168, 0, 0>>,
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
      sequenceNumber |-> <<216, 7, 0, 0>>,
      sendTime |-> [ seconds |-> <<167, 86, 206, 89>>, nanoseconds |-> <<29, 250, 38, 29>> ],
      message |-> << [ payload |-> [ tag |-> 2,
                                     body |-> [ id |-> <<7, 0, 0, 0>>, symbolSeqNum |-> <<0, 0, 0, 0>>, sourceTime |-> <<186, 161, 166, 89>> ] ] ] >> ]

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
    /\ DecodePacket(ImbalanceMessageCapture).value = ImbalanceMessageCaptureHolds
    /\ DecodePacket(OrderExecutionMessageCapture).value = OrderExecutionMessageCaptureHolds
    /\ DecodePacket(ReplaceOrderMessageCapture).value = ReplaceOrderMessageCaptureHolds
    /\ DecodePacket(SecurityStatusMessageCapture).value = SecurityStatusMessageCaptureHolds
    /\ DecodePacket(SequenceNumberResetMessageCapture).value = SequenceNumberResetMessageCaptureHolds
    /\ DecodePacket(SourceTimeReferenceMessageCapture).value = SourceTimeReferenceMessageCaptureHolds
    /\ DecodePacket(SymbolIndexMappingMessageCapture).value = SymbolIndexMappingMessageCaptureHolds

=============================================================================

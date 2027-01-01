-------- MODULE ArcaEquities_IntegratedFeedRefresh_v2_5_g_Captures ---------
(***************************************************************************)
(* Recorded New York Stock Exchange Integrated Feed Refresh v2.5.g         *)
(* packets, as the bytes they were captured as. Each one decodes, consumes *)
(* the whole packet, encodes back to exactly the bytes it was read from,   *)
(* and holds the values another reader of the same model takes from those  *)
(* bytes.                                                                  *)
(***************************************************************************)
EXTENDS ArcaEquities_IntegratedFeedRefresh_v2_5_g

AddOrderRefreshMessageCapture ==
    << 67, 0, 19, 2, 124, 92, 146, 0, 88, 184, 228, 100, 0, 233, 131, 8,
       8, 0, 35, 0, 3, 0, 3, 0, 43, 0, 106, 0, 88, 184, 228, 100,
       0, 168, 117, 5, 151, 74, 0, 0, 238, 0, 0, 0, 145, 151, 31, 0,
       0, 3, 58, 0, 128, 34, 195, 3, 144, 1, 0, 0, 66, 32, 32, 32,
       32, 32, 0 >>

ImbalanceMessageCapture ==
    << 195, 0, 19, 4, 203, 141, 152, 0, 88, 184, 228, 100, 0, 39, 200, 11,
       16, 0, 35, 0, 1, 0, 1, 0, 16, 221, 13, 0, 6, 0, 0, 0,
       44, 0, 3, 0, 205, 66, 0, 0, 71, 74, 79, 0, 0, 0, 0, 0,
       0, 0, 0, 0, 3, 0, 56, 78, 6, 77, 100, 0, 144, 202, 123, 1,
       0, 0, 0, 0, 0, 78, 100, 0, 1, 0, 0, 0, 73, 0, 105, 0,
       196, 106, 228, 100, 0, 34, 249, 0, 205, 66, 0, 0, 4, 0, 0, 0,
       144, 202, 123, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0,
       144, 1, 79, 32, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0,
       0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0,
       0, 0, 0, 32, 32, 46, 0, 34, 0, 88, 184, 228, 100, 0, 238, 152,
       3, 205, 66, 0, 0, 6, 0, 0, 0, 79, 126, 0, 0, 0, 0, 0,
       0, 0, 0, 0, 0, 0, 0, 32, 0, 0, 0, 0, 0, 0, 0, 0,
       126, 79, 0 >>

RefreshHeaderMessageCapture ==
    << 67, 0, 19, 2, 124, 92, 146, 0, 88, 184, 228, 100, 0, 233, 131, 8,
       8, 0, 35, 0, 3, 0, 3, 0, 43, 0, 106, 0, 88, 184, 228, 100,
       0, 168, 117, 5, 151, 74, 0, 0, 238, 0, 0, 0, 145, 151, 31, 0,
       0, 3, 58, 0, 128, 34, 195, 3, 144, 1, 0, 0, 66, 32, 32, 32,
       32, 32, 0 >>

SecurityStatusMessageCapture ==
    << 122, 0, 19, 3, 217, 96, 254, 0, 88, 184, 228, 100, 0, 164, 48, 18,
       16, 0, 35, 0, 1, 0, 1, 0, 137, 239, 10, 0, 7, 0, 0, 0,
       44, 0, 3, 0, 96, 149, 0, 0, 89, 78, 68, 88, 0, 0, 0, 0,
       0, 0, 0, 0, 3, 0, 61, 81, 6, 79, 100, 0, 96, 0, 33, 1,
       0, 0, 0, 0, 0, 78, 100, 0, 1, 0, 0, 0, 46, 0, 34, 0,
       88, 184, 228, 100, 0, 189, 0, 1, 96, 149, 0, 0, 7, 0, 0, 0,
       79, 80, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 32, 0,
       0, 0, 0, 0, 0, 0, 0, 126, 79, 0 >>

SymbolIndexMappingMessageCapture ==
    << 122, 0, 19, 3, 217, 96, 254, 0, 88, 184, 228, 100, 0, 164, 48, 18,
       16, 0, 35, 0, 1, 0, 1, 0, 137, 239, 10, 0, 7, 0, 0, 0,
       44, 0, 3, 0, 96, 149, 0, 0, 89, 78, 68, 88, 0, 0, 0, 0,
       0, 0, 0, 0, 3, 0, 61, 81, 6, 79, 100, 0, 96, 0, 33, 1,
       0, 0, 0, 0, 0, 78, 100, 0, 1, 0, 0, 0, 46, 0, 34, 0,
       88, 184, 228, 100, 0, 189, 0, 1, 96, 149, 0, 0, 7, 0, 0, 0,
       79, 80, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 32, 0,
       0, 0, 0, 0, 0, 0, 0, 126, 79, 0 >>

Captures == { AddOrderRefreshMessageCapture, ImbalanceMessageCapture, RefreshHeaderMessageCapture, SecurityStatusMessageCapture, SymbolIndexMappingMessageCapture }

(* Every recorded packet reads, reads whole, and writes back unchanged *)
CapturesRoundTrip ==
    \A bytes \in Captures :
        LET read == DecodePacket(bytes)
        IN  /\ read.ok
            /\ read.rest = << >>
            /\ EncodePacket(read.value) = bytes

(* Every recorded packet is bytes *)
CapturesAreBytes == \A bytes \in Captures : \A i \in 1 .. Len(bytes) : bytes[i] \in Byte

(* The model's parser reads no value from these, which are held to the bytes that lie there: Reserved 1, Reserved 2, Reserved 4 *)

AddOrderRefreshMessageCaptureHolds ==
    [ pktSize |-> <<67, 0>>,
      deliveryFlag |-> 19,
      seqNum |-> <<124, 92, 146, 0>>,
      sendTime |-> [ seconds |-> <<88, 184, 228, 100>>, nanoseconds |-> <<0, 233, 131, 8>> ],
      message |-> << [ payload |-> [ tag |-> 35,
                                     body |-> [ totalRefreshPkts |-> <<3, 0>>,
                                                currentRefreshPktChoice |-> [ tag |-> 3, body |-> [empty |-> 0] ] ] ] ],
                     [ payload |-> [ tag |-> 106,
                                     body |-> [ sourceTime |-> <<88, 184, 228, 100>>,
                                                sourceTimeNs |-> <<0, 168, 117, 5>>,
                                                symbolIndex |-> <<151, 74, 0, 0>>,
                                                symbolSeqNum |-> <<238, 0, 0, 0>>,
                                                orderId |-> <<145, 151, 31, 0, 0, 3, 58, 0>>,
                                                price |-> <<128, 34, 195, 3>>,
                                                volume |-> <<144, 1, 0, 0>>,
                                                side |-> <<66>>,
                                                firmId |-> <<32, 32, 32, 32, 32>>,
                                                reserved1 |-> <<0>> ] ] ] >> ]

ImbalanceMessageCaptureHolds ==
    [ pktSize |-> <<195, 0>>,
      deliveryFlag |-> 19,
      seqNum |-> <<203, 141, 152, 0>>,
      sendTime |-> [ seconds |-> <<88, 184, 228, 100>>, nanoseconds |-> <<0, 39, 200, 11>> ],
      message |-> << [ payload |-> [ tag |-> 35,
                                     body |-> [ totalRefreshPkts |-> <<1, 0>>,
                                                currentRefreshPktChoice |-> [ tag |-> 1,
                                                                              body |-> [ lastSeqNum |-> <<16, 221, 13, 0>>, lastSymbolSeqNum |-> <<6, 0, 0, 0>> ] ] ] ] ],
                     [ payload |-> [ tag |-> 3,
                                     body |-> [ symbolIndex |-> <<205, 66, 0, 0>>,
                                                symbol |-> <<71, 74, 79, 0, 0, 0, 0, 0, 0, 0, 0>>,
                                                reserved1 |-> <<0>>,
                                                marketId |-> <<3, 0>>,
                                                systemId |-> <<56>>,
                                                exchangeCode |-> <<78>>,
                                                priceScaleCode |-> <<6>>,
                                                securityType |-> <<77>>,
                                                lotSize |-> <<100, 0>>,
                                                prevClosePrice |-> <<144, 202, 123, 1>>,
                                                prevCloseVolume |-> <<0, 0, 0, 0>>,
                                                priceResolution |-> <<0>>,
                                                roundLot |-> <<78>>,
                                                mpv |-> <<100, 0>>,
                                                unitOfTrade |-> <<1, 0>>,
                                                reserved2 |-> <<0, 0>> ] ] ],
                     [ payload |-> [ tag |-> 105,
                                     body |-> [ sourceTime |-> <<196, 106, 228, 100>>,
                                                sourceTimeNs |-> <<0, 34, 249, 0>>,
                                                symbolIndex |-> <<205, 66, 0, 0>>,
                                                symbolSeqNum |-> <<4, 0, 0, 0>>,
                                                referencePrice |-> <<144, 202, 123, 1>>,
                                                pairedQty |-> <<0, 0, 0, 0>>,
                                                totalImbalanceQty |-> <<0, 0, 0, 0>>,
                                                marketImbalanceQty |-> <<0, 0, 0, 0>>,
                                                auctionTime |-> <<144, 1>>,
                                                auctionType |-> <<79>>,
                                                imbalanceSide |-> <<32>>,
                                                continuousBookClearingPrice |-> <<0, 0, 0, 0>>,
                                                auctionInterestClearingPrice |-> <<0, 0, 0, 0>>,
                                                ssrFilingPrice |-> <<0, 0, 0, 0>>,
                                                indicativeMatchPrice |-> <<0, 0, 0, 0>>,
                                                upperCollar |-> <<0, 0, 0, 0>>,
                                                lowerCollar |-> <<0, 0, 0, 0>>,
                                                auctionStatus |-> <<0>>,
                                                freezeStatus |-> <<1>>,
                                                numExtensions |-> <<0>>,
                                                unpairedQty |-> <<0, 0, 0, 0>>,
                                                unpairedSide |-> <<32>>,
                                                reserved1 |-> <<32>> ] ] ],
                     [ payload |-> [ tag |-> 34,
                                     body |-> [ sourceTime |-> <<88, 184, 228, 100>>,
                                                sourceTimeNs |-> <<0, 238, 152, 3>>,
                                                symbolIndex |-> <<205, 66, 0, 0>>,
                                                symbolSeqNum |-> <<6, 0, 0, 0>>,
                                                securityStatus |-> <<79>>,
                                                haltCondition |-> <<126>>,
                                                reserved4 |-> <<0, 0, 0, 0>>,
                                                price1 |-> <<0, 0, 0, 0>>,
                                                price2 |-> <<0, 0, 0, 0>>,
                                                ssrTriggeringExchangeId |-> <<32>>,
                                                ssrTriggeringVolume |-> <<0, 0, 0, 0>>,
                                                time |-> <<0, 0, 0, 0>>,
                                                ssrState |-> <<126>>,
                                                marketState |-> <<79>>,
                                                sessionState |-> <<0>> ] ] ] >> ]

RefreshHeaderMessageCaptureHolds ==
    [ pktSize |-> <<67, 0>>,
      deliveryFlag |-> 19,
      seqNum |-> <<124, 92, 146, 0>>,
      sendTime |-> [ seconds |-> <<88, 184, 228, 100>>, nanoseconds |-> <<0, 233, 131, 8>> ],
      message |-> << [ payload |-> [ tag |-> 35,
                                     body |-> [ totalRefreshPkts |-> <<3, 0>>,
                                                currentRefreshPktChoice |-> [ tag |-> 3, body |-> [empty |-> 0] ] ] ] ],
                     [ payload |-> [ tag |-> 106,
                                     body |-> [ sourceTime |-> <<88, 184, 228, 100>>,
                                                sourceTimeNs |-> <<0, 168, 117, 5>>,
                                                symbolIndex |-> <<151, 74, 0, 0>>,
                                                symbolSeqNum |-> <<238, 0, 0, 0>>,
                                                orderId |-> <<145, 151, 31, 0, 0, 3, 58, 0>>,
                                                price |-> <<128, 34, 195, 3>>,
                                                volume |-> <<144, 1, 0, 0>>,
                                                side |-> <<66>>,
                                                firmId |-> <<32, 32, 32, 32, 32>>,
                                                reserved1 |-> <<0>> ] ] ] >> ]

SecurityStatusMessageCaptureHolds ==
    [ pktSize |-> <<122, 0>>,
      deliveryFlag |-> 19,
      seqNum |-> <<217, 96, 254, 0>>,
      sendTime |-> [ seconds |-> <<88, 184, 228, 100>>, nanoseconds |-> <<0, 164, 48, 18>> ],
      message |-> << [ payload |-> [ tag |-> 35,
                                     body |-> [ totalRefreshPkts |-> <<1, 0>>,
                                                currentRefreshPktChoice |-> [ tag |-> 1,
                                                                              body |-> [ lastSeqNum |-> <<137, 239, 10, 0>>, lastSymbolSeqNum |-> <<7, 0, 0, 0>> ] ] ] ] ],
                     [ payload |-> [ tag |-> 3,
                                     body |-> [ symbolIndex |-> <<96, 149, 0, 0>>,
                                                symbol |-> <<89, 78, 68, 88, 0, 0, 0, 0, 0, 0, 0>>,
                                                reserved1 |-> <<0>>,
                                                marketId |-> <<3, 0>>,
                                                systemId |-> <<61>>,
                                                exchangeCode |-> <<81>>,
                                                priceScaleCode |-> <<6>>,
                                                securityType |-> <<79>>,
                                                lotSize |-> <<100, 0>>,
                                                prevClosePrice |-> <<96, 0, 33, 1>>,
                                                prevCloseVolume |-> <<0, 0, 0, 0>>,
                                                priceResolution |-> <<0>>,
                                                roundLot |-> <<78>>,
                                                mpv |-> <<100, 0>>,
                                                unitOfTrade |-> <<1, 0>>,
                                                reserved2 |-> <<0, 0>> ] ] ],
                     [ payload |-> [ tag |-> 34,
                                     body |-> [ sourceTime |-> <<88, 184, 228, 100>>,
                                                sourceTimeNs |-> <<0, 189, 0, 1>>,
                                                symbolIndex |-> <<96, 149, 0, 0>>,
                                                symbolSeqNum |-> <<7, 0, 0, 0>>,
                                                securityStatus |-> <<79>>,
                                                haltCondition |-> <<80>>,
                                                reserved4 |-> <<0, 0, 0, 0>>,
                                                price1 |-> <<0, 0, 0, 0>>,
                                                price2 |-> <<0, 0, 0, 0>>,
                                                ssrTriggeringExchangeId |-> <<32>>,
                                                ssrTriggeringVolume |-> <<0, 0, 0, 0>>,
                                                time |-> <<0, 0, 0, 0>>,
                                                ssrState |-> <<126>>,
                                                marketState |-> <<79>>,
                                                sessionState |-> <<0>> ] ] ] >> ]

SymbolIndexMappingMessageCaptureHolds ==
    [ pktSize |-> <<122, 0>>,
      deliveryFlag |-> 19,
      seqNum |-> <<217, 96, 254, 0>>,
      sendTime |-> [ seconds |-> <<88, 184, 228, 100>>, nanoseconds |-> <<0, 164, 48, 18>> ],
      message |-> << [ payload |-> [ tag |-> 35,
                                     body |-> [ totalRefreshPkts |-> <<1, 0>>,
                                                currentRefreshPktChoice |-> [ tag |-> 1,
                                                                              body |-> [ lastSeqNum |-> <<137, 239, 10, 0>>, lastSymbolSeqNum |-> <<7, 0, 0, 0>> ] ] ] ] ],
                     [ payload |-> [ tag |-> 3,
                                     body |-> [ symbolIndex |-> <<96, 149, 0, 0>>,
                                                symbol |-> <<89, 78, 68, 88, 0, 0, 0, 0, 0, 0, 0>>,
                                                reserved1 |-> <<0>>,
                                                marketId |-> <<3, 0>>,
                                                systemId |-> <<61>>,
                                                exchangeCode |-> <<81>>,
                                                priceScaleCode |-> <<6>>,
                                                securityType |-> <<79>>,
                                                lotSize |-> <<100, 0>>,
                                                prevClosePrice |-> <<96, 0, 33, 1>>,
                                                prevCloseVolume |-> <<0, 0, 0, 0>>,
                                                priceResolution |-> <<0>>,
                                                roundLot |-> <<78>>,
                                                mpv |-> <<100, 0>>,
                                                unitOfTrade |-> <<1, 0>>,
                                                reserved2 |-> <<0, 0>> ] ] ],
                     [ payload |-> [ tag |-> 34,
                                     body |-> [ sourceTime |-> <<88, 184, 228, 100>>,
                                                sourceTimeNs |-> <<0, 189, 0, 1>>,
                                                symbolIndex |-> <<96, 149, 0, 0>>,
                                                symbolSeqNum |-> <<7, 0, 0, 0>>,
                                                securityStatus |-> <<79>>,
                                                haltCondition |-> <<80>>,
                                                reserved4 |-> <<0, 0, 0, 0>>,
                                                price1 |-> <<0, 0, 0, 0>>,
                                                price2 |-> <<0, 0, 0, 0>>,
                                                ssrTriggeringExchangeId |-> <<32>>,
                                                ssrTriggeringVolume |-> <<0, 0, 0, 0>>,
                                                time |-> <<0, 0, 0, 0>>,
                                                ssrState |-> <<126>>,
                                                marketState |-> <<79>>,
                                                sessionState |-> <<0>> ] ] ] >> ]

(* Every recorded packet holds what the model's parser reads from it, apart from this module *)
CapturesHoldValues ==
    /\ DecodePacket(AddOrderRefreshMessageCapture).value = AddOrderRefreshMessageCaptureHolds
    /\ DecodePacket(ImbalanceMessageCapture).value = ImbalanceMessageCaptureHolds
    /\ DecodePacket(RefreshHeaderMessageCapture).value = RefreshHeaderMessageCaptureHolds
    /\ DecodePacket(SecurityStatusMessageCapture).value = SecurityStatusMessageCaptureHolds
    /\ DecodePacket(SymbolIndexMappingMessageCapture).value = SymbolIndexMappingMessageCaptureHolds

=============================================================================

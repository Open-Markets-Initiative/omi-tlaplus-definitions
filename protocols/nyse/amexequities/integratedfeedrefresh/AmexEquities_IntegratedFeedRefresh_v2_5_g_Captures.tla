-------- MODULE AmexEquities_IntegratedFeedRefresh_v2_5_g_Captures ---------
(***************************************************************************)
(* Recorded New York Stock Exchange Integrated Feed Refresh v2.5.g         *)
(* packets, as the bytes they were captured as. Each one decodes, consumes *)
(* the whole packet, encodes back to exactly the bytes it was read from,   *)
(* and holds the values another reader of the same model takes from those  *)
(* bytes.                                                                  *)
(***************************************************************************)
EXTENDS AmexEquities_IntegratedFeedRefresh_v2_5_g

AddOrderRefreshMessageCapture ==
    << 67, 0, 19, 2, 117, 195, 13, 0, 97, 184, 228, 100, 99, 202, 169, 53,
       8, 0, 35, 0, 5, 0, 5, 0, 43, 0, 106, 0, 94, 184, 228, 100,
       253, 214, 91, 1, 228, 55, 0, 0, 45, 1, 0, 0, 122, 233, 2, 0,
       0, 9, 53, 0, 0, 138, 102, 0, 100, 0, 0, 0, 83, 32, 32, 32,
       32, 32, 0 >>

ImbalanceMessageCapture ==
    << 195, 0, 19, 4, 168, 209, 13, 0, 97, 184, 228, 100, 140, 65, 47, 55,
       16, 0, 35, 0, 1, 0, 1, 0, 88, 252, 1, 0, 8, 0, 0, 0,
       44, 0, 3, 0, 48, 140, 0, 0, 73, 66, 79, 0, 0, 0, 0, 0,
       0, 0, 0, 0, 9, 0, 53, 65, 6, 84, 100, 0, 32, 10, 40, 23,
       0, 0, 0, 0, 0, 78, 100, 0, 1, 0, 0, 0, 73, 0, 105, 0,
       83, 184, 228, 100, 239, 167, 134, 2, 48, 140, 0, 0, 7, 0, 0, 0,
       32, 10, 40, 23, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0,
       162, 3, 77, 32, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0,
       0, 0, 0, 0, 240, 215, 120, 25, 80, 60, 215, 20, 0, 1, 0, 0,
       0, 0, 0, 32, 32, 46, 0, 34, 0, 88, 184, 228, 100, 236, 16, 37,
       2, 48, 140, 0, 0, 8, 0, 0, 0, 79, 126, 0, 0, 0, 0, 0,
       0, 0, 0, 0, 0, 0, 0, 32, 0, 0, 0, 0, 0, 0, 0, 0,
       126, 79, 0 >>

RefreshHeaderMessageCapture ==
    << 67, 0, 19, 2, 117, 195, 13, 0, 97, 184, 228, 100, 99, 202, 169, 53,
       8, 0, 35, 0, 5, 0, 5, 0, 43, 0, 106, 0, 94, 184, 228, 100,
       253, 214, 91, 1, 228, 55, 0, 0, 45, 1, 0, 0, 122, 233, 2, 0,
       0, 9, 53, 0, 0, 138, 102, 0, 100, 0, 0, 0, 83, 32, 32, 32,
       32, 32, 0 >>

SecurityStatusMessageCapture ==
    << 122, 0, 19, 3, 98, 198, 13, 0, 97, 184, 228, 100, 49, 60, 223, 53,
       16, 0, 35, 0, 1, 0, 1, 0, 88, 252, 1, 0, 10, 0, 0, 0,
       44, 0, 3, 0, 69, 64, 0, 0, 73, 65, 75, 0, 0, 0, 0, 0,
       0, 0, 0, 0, 9, 0, 53, 80, 6, 69, 100, 0, 84, 22, 89, 5,
       0, 0, 0, 0, 0, 78, 100, 0, 1, 0, 0, 0, 46, 0, 34, 0,
       88, 184, 228, 100, 156, 128, 180, 1, 69, 64, 0, 0, 4, 0, 0, 0,
       79, 126, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 32, 0,
       0, 0, 0, 0, 0, 0, 0, 126, 79, 0 >>

SymbolIndexMappingMessageCapture ==
    << 122, 0, 19, 3, 98, 198, 13, 0, 97, 184, 228, 100, 49, 60, 223, 53,
       16, 0, 35, 0, 1, 0, 1, 0, 88, 252, 1, 0, 10, 0, 0, 0,
       44, 0, 3, 0, 69, 64, 0, 0, 73, 65, 75, 0, 0, 0, 0, 0,
       0, 0, 0, 0, 9, 0, 53, 80, 6, 69, 100, 0, 84, 22, 89, 5,
       0, 0, 0, 0, 0, 78, 100, 0, 1, 0, 0, 0, 46, 0, 34, 0,
       88, 184, 228, 100, 156, 128, 180, 1, 69, 64, 0, 0, 4, 0, 0, 0,
       79, 126, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 32, 0,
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
      seqNum |-> <<117, 195, 13, 0>>,
      sendTime |-> [ seconds |-> <<97, 184, 228, 100>>, nanoseconds |-> <<99, 202, 169, 53>> ],
      message |-> << [ payload |-> [ tag |-> 35,
                                     body |-> [ totalRefreshPkts |-> <<5, 0>>,
                                                currentRefreshPktChoice |-> [ tag |-> 5, body |-> [empty |-> 0] ] ] ] ],
                     [ payload |-> [ tag |-> 106,
                                     body |-> [ sourceTime |-> <<94, 184, 228, 100>>,
                                                sourceTimeNs |-> <<253, 214, 91, 1>>,
                                                symbolIndex |-> <<228, 55, 0, 0>>,
                                                symbolSeqNum |-> <<45, 1, 0, 0>>,
                                                orderId |-> <<122, 233, 2, 0, 0, 9, 53, 0>>,
                                                price |-> <<0, 138, 102, 0>>,
                                                volume |-> <<100, 0, 0, 0>>,
                                                side |-> <<83>>,
                                                firmId |-> <<32, 32, 32, 32, 32>>,
                                                reserved1 |-> <<0>> ] ] ] >> ]

ImbalanceMessageCaptureHolds ==
    [ pktSize |-> <<195, 0>>,
      deliveryFlag |-> 19,
      seqNum |-> <<168, 209, 13, 0>>,
      sendTime |-> [ seconds |-> <<97, 184, 228, 100>>, nanoseconds |-> <<140, 65, 47, 55>> ],
      message |-> << [ payload |-> [ tag |-> 35,
                                     body |-> [ totalRefreshPkts |-> <<1, 0>>,
                                                currentRefreshPktChoice |-> [ tag |-> 1,
                                                                              body |-> [ lastSeqNum |-> <<88, 252, 1, 0>>, lastSymbolSeqNum |-> <<8, 0, 0, 0>> ] ] ] ] ],
                     [ payload |-> [ tag |-> 3,
                                     body |-> [ symbolIndex |-> <<48, 140, 0, 0>>,
                                                symbol |-> <<73, 66, 79, 0, 0, 0, 0, 0, 0, 0, 0>>,
                                                reserved1 |-> <<0>>,
                                                marketId |-> <<9, 0>>,
                                                systemId |-> <<53>>,
                                                exchangeCode |-> <<65>>,
                                                priceScaleCode |-> <<6>>,
                                                securityType |-> <<84>>,
                                                lotSize |-> <<100, 0>>,
                                                prevClosePrice |-> <<32, 10, 40, 23>>,
                                                prevCloseVolume |-> <<0, 0, 0, 0>>,
                                                priceResolution |-> <<0>>,
                                                roundLot |-> <<78>>,
                                                mpv |-> <<100, 0>>,
                                                unitOfTrade |-> <<1, 0>>,
                                                reserved2 |-> <<0, 0>> ] ] ],
                     [ payload |-> [ tag |-> 105,
                                     body |-> [ sourceTime |-> <<83, 184, 228, 100>>,
                                                sourceTimeNs |-> <<239, 167, 134, 2>>,
                                                symbolIndex |-> <<48, 140, 0, 0>>,
                                                symbolSeqNum |-> <<7, 0, 0, 0>>,
                                                referencePrice |-> <<32, 10, 40, 23>>,
                                                pairedQty |-> <<0, 0, 0, 0>>,
                                                totalImbalanceQty |-> <<0, 0, 0, 0>>,
                                                marketImbalanceQty |-> <<0, 0, 0, 0>>,
                                                auctionTime |-> <<162, 3>>,
                                                auctionType |-> <<77>>,
                                                imbalanceSide |-> <<32>>,
                                                continuousBookClearingPrice |-> <<0, 0, 0, 0>>,
                                                auctionInterestClearingPrice |-> <<0, 0, 0, 0>>,
                                                ssrFilingPrice |-> <<0, 0, 0, 0>>,
                                                indicativeMatchPrice |-> <<0, 0, 0, 0>>,
                                                upperCollar |-> <<240, 215, 120, 25>>,
                                                lowerCollar |-> <<80, 60, 215, 20>>,
                                                auctionStatus |-> <<0>>,
                                                freezeStatus |-> <<1>>,
                                                numExtensions |-> <<0>>,
                                                unpairedQty |-> <<0, 0, 0, 0>>,
                                                unpairedSide |-> <<32>>,
                                                reserved1 |-> <<32>> ] ] ],
                     [ payload |-> [ tag |-> 34,
                                     body |-> [ sourceTime |-> <<88, 184, 228, 100>>,
                                                sourceTimeNs |-> <<236, 16, 37, 2>>,
                                                symbolIndex |-> <<48, 140, 0, 0>>,
                                                symbolSeqNum |-> <<8, 0, 0, 0>>,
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
      seqNum |-> <<117, 195, 13, 0>>,
      sendTime |-> [ seconds |-> <<97, 184, 228, 100>>, nanoseconds |-> <<99, 202, 169, 53>> ],
      message |-> << [ payload |-> [ tag |-> 35,
                                     body |-> [ totalRefreshPkts |-> <<5, 0>>,
                                                currentRefreshPktChoice |-> [ tag |-> 5, body |-> [empty |-> 0] ] ] ] ],
                     [ payload |-> [ tag |-> 106,
                                     body |-> [ sourceTime |-> <<94, 184, 228, 100>>,
                                                sourceTimeNs |-> <<253, 214, 91, 1>>,
                                                symbolIndex |-> <<228, 55, 0, 0>>,
                                                symbolSeqNum |-> <<45, 1, 0, 0>>,
                                                orderId |-> <<122, 233, 2, 0, 0, 9, 53, 0>>,
                                                price |-> <<0, 138, 102, 0>>,
                                                volume |-> <<100, 0, 0, 0>>,
                                                side |-> <<83>>,
                                                firmId |-> <<32, 32, 32, 32, 32>>,
                                                reserved1 |-> <<0>> ] ] ] >> ]

SecurityStatusMessageCaptureHolds ==
    [ pktSize |-> <<122, 0>>,
      deliveryFlag |-> 19,
      seqNum |-> <<98, 198, 13, 0>>,
      sendTime |-> [ seconds |-> <<97, 184, 228, 100>>, nanoseconds |-> <<49, 60, 223, 53>> ],
      message |-> << [ payload |-> [ tag |-> 35,
                                     body |-> [ totalRefreshPkts |-> <<1, 0>>,
                                                currentRefreshPktChoice |-> [ tag |-> 1,
                                                                              body |-> [ lastSeqNum |-> <<88, 252, 1, 0>>, lastSymbolSeqNum |-> <<10, 0, 0, 0>> ] ] ] ] ],
                     [ payload |-> [ tag |-> 3,
                                     body |-> [ symbolIndex |-> <<69, 64, 0, 0>>,
                                                symbol |-> <<73, 65, 75, 0, 0, 0, 0, 0, 0, 0, 0>>,
                                                reserved1 |-> <<0>>,
                                                marketId |-> <<9, 0>>,
                                                systemId |-> <<53>>,
                                                exchangeCode |-> <<80>>,
                                                priceScaleCode |-> <<6>>,
                                                securityType |-> <<69>>,
                                                lotSize |-> <<100, 0>>,
                                                prevClosePrice |-> <<84, 22, 89, 5>>,
                                                prevCloseVolume |-> <<0, 0, 0, 0>>,
                                                priceResolution |-> <<0>>,
                                                roundLot |-> <<78>>,
                                                mpv |-> <<100, 0>>,
                                                unitOfTrade |-> <<1, 0>>,
                                                reserved2 |-> <<0, 0>> ] ] ],
                     [ payload |-> [ tag |-> 34,
                                     body |-> [ sourceTime |-> <<88, 184, 228, 100>>,
                                                sourceTimeNs |-> <<156, 128, 180, 1>>,
                                                symbolIndex |-> <<69, 64, 0, 0>>,
                                                symbolSeqNum |-> <<4, 0, 0, 0>>,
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

SymbolIndexMappingMessageCaptureHolds ==
    [ pktSize |-> <<122, 0>>,
      deliveryFlag |-> 19,
      seqNum |-> <<98, 198, 13, 0>>,
      sendTime |-> [ seconds |-> <<97, 184, 228, 100>>, nanoseconds |-> <<49, 60, 223, 53>> ],
      message |-> << [ payload |-> [ tag |-> 35,
                                     body |-> [ totalRefreshPkts |-> <<1, 0>>,
                                                currentRefreshPktChoice |-> [ tag |-> 1,
                                                                              body |-> [ lastSeqNum |-> <<88, 252, 1, 0>>, lastSymbolSeqNum |-> <<10, 0, 0, 0>> ] ] ] ] ],
                     [ payload |-> [ tag |-> 3,
                                     body |-> [ symbolIndex |-> <<69, 64, 0, 0>>,
                                                symbol |-> <<73, 65, 75, 0, 0, 0, 0, 0, 0, 0, 0>>,
                                                reserved1 |-> <<0>>,
                                                marketId |-> <<9, 0>>,
                                                systemId |-> <<53>>,
                                                exchangeCode |-> <<80>>,
                                                priceScaleCode |-> <<6>>,
                                                securityType |-> <<69>>,
                                                lotSize |-> <<100, 0>>,
                                                prevClosePrice |-> <<84, 22, 89, 5>>,
                                                prevCloseVolume |-> <<0, 0, 0, 0>>,
                                                priceResolution |-> <<0>>,
                                                roundLot |-> <<78>>,
                                                mpv |-> <<100, 0>>,
                                                unitOfTrade |-> <<1, 0>>,
                                                reserved2 |-> <<0, 0>> ] ] ],
                     [ payload |-> [ tag |-> 34,
                                     body |-> [ sourceTime |-> <<88, 184, 228, 100>>,
                                                sourceTimeNs |-> <<156, 128, 180, 1>>,
                                                symbolIndex |-> <<69, 64, 0, 0>>,
                                                symbolSeqNum |-> <<4, 0, 0, 0>>,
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

(* Every recorded packet holds what the model's parser reads from it, apart from this module *)
CapturesHoldValues ==
    /\ DecodePacket(AddOrderRefreshMessageCapture).value = AddOrderRefreshMessageCaptureHolds
    /\ DecodePacket(ImbalanceMessageCapture).value = ImbalanceMessageCaptureHolds
    /\ DecodePacket(RefreshHeaderMessageCapture).value = RefreshHeaderMessageCaptureHolds
    /\ DecodePacket(SecurityStatusMessageCapture).value = SecurityStatusMessageCaptureHolds
    /\ DecodePacket(SymbolIndexMappingMessageCapture).value = SymbolIndexMappingMessageCaptureHolds

=============================================================================

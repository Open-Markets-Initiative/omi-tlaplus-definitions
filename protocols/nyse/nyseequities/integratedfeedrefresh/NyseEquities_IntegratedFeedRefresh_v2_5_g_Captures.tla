-------- MODULE NyseEquities_IntegratedFeedRefresh_v2_5_g_Captures ---------
(***************************************************************************)
(* Recorded New York Stock Exchange Integrated Feed Refresh v2.5.g         *)
(* packets, as the bytes they were captured as. Each one decodes, consumes *)
(* the whole packet, encodes back to exactly the bytes it was read from,   *)
(* and holds the values another reader of the same model takes from those  *)
(* bytes.                                                                  *)
(***************************************************************************)
EXTENDS NyseEquities_IntegratedFeedRefresh_v2_5_g

AddOrderRefreshMessageCapture ==
    << 59, 0, 18, 1, 53, 131, 57, 2, 91, 184, 228, 100, 0, 244, 155, 24,
       43, 0, 106, 0, 43, 142, 228, 100, 0, 221, 216, 25, 180, 39, 0, 0,
       4, 0, 0, 0, 78, 56, 0, 0, 0, 1, 56, 0, 176, 150, 97, 2,
       5, 0, 0, 0, 66, 32, 32, 32, 32, 32, 0 >>

ImbalanceMessageCapture ==
    << 89, 0, 18, 1, 51, 131, 57, 2, 91, 184, 228, 100, 0, 244, 155, 24,
       73, 0, 105, 0, 87, 184, 228, 100, 0, 208, 197, 40, 180, 39, 0, 0,
       84, 3, 0, 0, 208, 221, 119, 2, 157, 20, 0, 0, 138, 8, 0, 0,
       0, 0, 0, 0, 162, 3, 77, 66, 48, 57, 123, 2, 0, 0, 0, 0,
       0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0,
       0, 0, 0, 0, 0, 0, 0, 32, 32 >>

RefreshHeaderMessageCapture ==
    << 32, 0, 18, 1, 49, 131, 57, 2, 91, 184, 228, 100, 0, 244, 155, 24,
       16, 0, 35, 0, 1, 0, 15, 0, 144, 90, 7, 0, 211, 4, 0, 0 >>

SecurityStatusMessageCapture ==
    << 62, 0, 18, 1, 52, 131, 57, 2, 91, 184, 228, 100, 0, 244, 155, 24,
       46, 0, 34, 0, 88, 184, 228, 100, 0, 231, 162, 38, 180, 39, 0, 0,
       161, 4, 0, 0, 79, 126, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0,
       0, 0, 32, 0, 0, 0, 0, 0, 0, 0, 0, 126, 79, 0 >>

SymbolIndexMappingMessageCapture ==
    << 60, 0, 18, 1, 50, 131, 57, 2, 91, 184, 228, 100, 0, 244, 155, 24,
       44, 0, 3, 0, 180, 39, 0, 0, 67, 85, 66, 69, 0, 0, 0, 0,
       0, 0, 0, 0, 1, 0, 56, 78, 6, 67, 100, 0, 208, 221, 119, 2,
       0, 0, 0, 0, 0, 78, 100, 0, 1, 0, 0, 0 >>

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

(* The model's parser reads no value from these, which are held to the bytes that lie there: Reserved 1, Reserved 4, Reserved 2 *)

AddOrderRefreshMessageCaptureHolds ==
    [ pktSize |-> <<59, 0>>,
      deliveryFlag |-> 18,
      seqNum |-> <<53, 131, 57, 2>>,
      sendTime |-> [ seconds |-> <<91, 184, 228, 100>>, nanoseconds |-> <<0, 244, 155, 24>> ],
      message |-> << [ payload |-> [ tag |-> 106,
                                     body |-> [ sourceTime |-> <<43, 142, 228, 100>>,
                                                sourceTimeNs |-> <<0, 221, 216, 25>>,
                                                symbolIndex |-> <<180, 39, 0, 0>>,
                                                symbolSeqNum |-> <<4, 0, 0, 0>>,
                                                orderId |-> <<78, 56, 0, 0, 0, 1, 56, 0>>,
                                                price |-> <<176, 150, 97, 2>>,
                                                volume |-> <<5, 0, 0, 0>>,
                                                side |-> <<66>>,
                                                firmId |-> <<32, 32, 32, 32, 32>>,
                                                reserved1 |-> <<0>> ] ] ] >> ]

ImbalanceMessageCaptureHolds ==
    [ pktSize |-> <<89, 0>>,
      deliveryFlag |-> 18,
      seqNum |-> <<51, 131, 57, 2>>,
      sendTime |-> [ seconds |-> <<91, 184, 228, 100>>, nanoseconds |-> <<0, 244, 155, 24>> ],
      message |-> << [ payload |-> [ tag |-> 105,
                                     body |-> [ sourceTime |-> <<87, 184, 228, 100>>,
                                                sourceTimeNs |-> <<0, 208, 197, 40>>,
                                                symbolIndex |-> <<180, 39, 0, 0>>,
                                                symbolSeqNum |-> <<84, 3, 0, 0>>,
                                                referencePrice |-> <<208, 221, 119, 2>>,
                                                pairedQty |-> <<157, 20, 0, 0>>,
                                                totalImbalanceQty |-> <<138, 8, 0, 0>>,
                                                marketImbalanceQty |-> <<0, 0, 0, 0>>,
                                                auctionTime |-> <<162, 3>>,
                                                auctionType |-> <<77>>,
                                                imbalanceSide |-> <<66>>,
                                                continuousBookClearingPrice |-> <<48, 57, 123, 2>>,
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

RefreshHeaderMessageCaptureHolds ==
    [ pktSize |-> <<32, 0>>,
      deliveryFlag |-> 18,
      seqNum |-> <<49, 131, 57, 2>>,
      sendTime |-> [ seconds |-> <<91, 184, 228, 100>>, nanoseconds |-> <<0, 244, 155, 24>> ],
      message |-> << [ payload |-> [ tag |-> 35,
                                     body |-> [ totalRefreshPkts |-> <<15, 0>>,
                                                currentRefreshPktChoice |-> [ tag |-> 1,
                                                                              body |-> [ lastSeqNum |-> <<144, 90, 7, 0>>, lastSymbolSeqNum |-> <<211, 4, 0, 0>> ] ] ] ] ] >> ]

SecurityStatusMessageCaptureHolds ==
    [ pktSize |-> <<62, 0>>,
      deliveryFlag |-> 18,
      seqNum |-> <<52, 131, 57, 2>>,
      sendTime |-> [ seconds |-> <<91, 184, 228, 100>>, nanoseconds |-> <<0, 244, 155, 24>> ],
      message |-> << [ payload |-> [ tag |-> 34,
                                     body |-> [ sourceTime |-> <<88, 184, 228, 100>>,
                                                sourceTimeNs |-> <<0, 231, 162, 38>>,
                                                symbolIndex |-> <<180, 39, 0, 0>>,
                                                symbolSeqNum |-> <<161, 4, 0, 0>>,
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
    [ pktSize |-> <<60, 0>>,
      deliveryFlag |-> 18,
      seqNum |-> <<50, 131, 57, 2>>,
      sendTime |-> [ seconds |-> <<91, 184, 228, 100>>, nanoseconds |-> <<0, 244, 155, 24>> ],
      message |-> << [ payload |-> [ tag |-> 3,
                                     body |-> [ symbolIndex |-> <<180, 39, 0, 0>>,
                                                symbol |-> <<67, 85, 66, 69, 0, 0, 0, 0, 0, 0, 0>>,
                                                reserved1 |-> <<0>>,
                                                marketId |-> <<1, 0>>,
                                                systemId |-> <<56>>,
                                                exchangeCode |-> <<78>>,
                                                priceScaleCode |-> <<6>>,
                                                securityType |-> <<67>>,
                                                lotSize |-> <<100, 0>>,
                                                prevClosePrice |-> <<208, 221, 119, 2>>,
                                                prevCloseVolume |-> <<0, 0, 0, 0>>,
                                                priceResolution |-> <<0>>,
                                                roundLot |-> <<78>>,
                                                mpv |-> <<100, 0>>,
                                                unitOfTrade |-> <<1, 0>>,
                                                reserved2 |-> <<0, 0>> ] ] ] >> ]

(* Every recorded packet holds what the model's parser reads from it, apart from this module *)
CapturesHoldValues ==
    /\ DecodePacket(AddOrderRefreshMessageCapture).value = AddOrderRefreshMessageCaptureHolds
    /\ DecodePacket(ImbalanceMessageCapture).value = ImbalanceMessageCaptureHolds
    /\ DecodePacket(RefreshHeaderMessageCapture).value = RefreshHeaderMessageCaptureHolds
    /\ DecodePacket(SecurityStatusMessageCapture).value = SecurityStatusMessageCaptureHolds
    /\ DecodePacket(SymbolIndexMappingMessageCapture).value = SymbolIndexMappingMessageCaptureHolds

=============================================================================

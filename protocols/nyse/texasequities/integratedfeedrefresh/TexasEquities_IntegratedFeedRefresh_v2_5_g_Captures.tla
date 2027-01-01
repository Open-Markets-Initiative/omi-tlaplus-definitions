-------- MODULE TexasEquities_IntegratedFeedRefresh_v2_5_g_Captures --------
(***************************************************************************)
(* Recorded New York Stock Exchange Integrated Feed Refresh v2.5.g         *)
(* packets, as the bytes they were captured as. Each one decodes, consumes *)
(* the whole packet, encodes back to exactly the bytes it was read from,   *)
(* and holds the values another reader of the same model takes from those  *)
(* bytes.                                                                  *)
(***************************************************************************)
EXTENDS TexasEquities_IntegratedFeedRefresh_v2_5_g

AddOrderRefreshMessageCapture ==
    << 165, 0, 19, 4, 23, 5, 26, 0, 121, 184, 228, 100, 0, 231, 3, 20,
       16, 0, 35, 0, 1, 0, 1, 0, 113, 149, 1, 0, 14, 0, 0, 0,
       44, 0, 3, 0, 40, 4, 0, 0, 67, 86, 76, 71, 0, 0, 0, 0,
       0, 0, 0, 0, 11, 0, 56, 81, 6, 67, 100, 0, 224, 22, 242, 2,
       0, 0, 0, 0, 0, 78, 100, 0, 1, 0, 0, 0, 46, 0, 34, 0,
       88, 184, 228, 100, 0, 235, 211, 0, 40, 4, 0, 0, 7, 0, 0, 0,
       79, 126, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 32, 0,
       0, 0, 0, 0, 0, 0, 0, 126, 79, 0, 43, 0, 106, 0, 91, 184,
       228, 100, 0, 232, 118, 24, 40, 4, 0, 0, 11, 0, 0, 0, 58, 158,
       0, 0, 0, 11, 56, 0, 224, 112, 227, 2, 100, 0, 0, 0, 66, 32,
       32, 32, 32, 32, 0 >>

RefreshHeaderMessageCapture ==
    << 122, 0, 19, 3, 245, 4, 26, 0, 121, 184, 228, 100, 0, 160, 247, 19,
       16, 0, 35, 0, 1, 0, 1, 0, 113, 149, 1, 0, 5, 0, 0, 0,
       44, 0, 3, 0, 181, 40, 0, 0, 77, 79, 66, 81, 0, 0, 0, 0,
       0, 0, 0, 0, 11, 0, 56, 81, 6, 67, 100, 0, 80, 105, 15, 0,
       0, 0, 0, 0, 0, 78, 100, 0, 1, 0, 0, 0, 46, 0, 34, 0,
       88, 184, 228, 100, 0, 128, 211, 0, 181, 40, 0, 0, 5, 0, 0, 0,
       79, 126, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 32, 0,
       0, 0, 0, 0, 0, 0, 0, 126, 79, 0 >>

SecurityStatusMessageCapture ==
    << 122, 0, 19, 3, 245, 4, 26, 0, 121, 184, 228, 100, 0, 160, 247, 19,
       16, 0, 35, 0, 1, 0, 1, 0, 113, 149, 1, 0, 5, 0, 0, 0,
       44, 0, 3, 0, 181, 40, 0, 0, 77, 79, 66, 81, 0, 0, 0, 0,
       0, 0, 0, 0, 11, 0, 56, 81, 6, 67, 100, 0, 80, 105, 15, 0,
       0, 0, 0, 0, 0, 78, 100, 0, 1, 0, 0, 0, 46, 0, 34, 0,
       88, 184, 228, 100, 0, 128, 211, 0, 181, 40, 0, 0, 5, 0, 0, 0,
       79, 126, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 32, 0,
       0, 0, 0, 0, 0, 0, 0, 126, 79, 0 >>

SymbolIndexMappingMessageCapture ==
    << 122, 0, 19, 3, 245, 4, 26, 0, 121, 184, 228, 100, 0, 160, 247, 19,
       16, 0, 35, 0, 1, 0, 1, 0, 113, 149, 1, 0, 5, 0, 0, 0,
       44, 0, 3, 0, 181, 40, 0, 0, 77, 79, 66, 81, 0, 0, 0, 0,
       0, 0, 0, 0, 11, 0, 56, 81, 6, 67, 100, 0, 80, 105, 15, 0,
       0, 0, 0, 0, 0, 78, 100, 0, 1, 0, 0, 0, 46, 0, 34, 0,
       88, 184, 228, 100, 0, 128, 211, 0, 181, 40, 0, 0, 5, 0, 0, 0,
       79, 126, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 32, 0,
       0, 0, 0, 0, 0, 0, 0, 126, 79, 0 >>

Captures == { AddOrderRefreshMessageCapture, RefreshHeaderMessageCapture, SecurityStatusMessageCapture, SymbolIndexMappingMessageCapture }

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
    [ pktSize |-> <<165, 0>>,
      deliveryFlag |-> 19,
      seqNum |-> <<23, 5, 26, 0>>,
      sendTime |-> [ seconds |-> <<121, 184, 228, 100>>, nanoseconds |-> <<0, 231, 3, 20>> ],
      message |-> << [ payload |-> [ tag |-> 35,
                                     body |-> [ totalRefreshPkts |-> <<1, 0>>,
                                                currentRefreshPktChoice |-> [ tag |-> 1,
                                                                              body |-> [ lastSeqNum |-> <<113, 149, 1, 0>>, lastSymbolSeqNum |-> <<14, 0, 0, 0>> ] ] ] ] ],
                     [ payload |-> [ tag |-> 3,
                                     body |-> [ symbolIndex |-> <<40, 4, 0, 0>>,
                                                symbol |-> <<67, 86, 76, 71, 0, 0, 0, 0, 0, 0, 0>>,
                                                reserved1 |-> <<0>>,
                                                marketId |-> <<11, 0>>,
                                                systemId |-> <<56>>,
                                                exchangeCode |-> <<81>>,
                                                priceScaleCode |-> <<6>>,
                                                securityType |-> <<67>>,
                                                lotSize |-> <<100, 0>>,
                                                prevClosePrice |-> <<224, 22, 242, 2>>,
                                                prevCloseVolume |-> <<0, 0, 0, 0>>,
                                                priceResolution |-> <<0>>,
                                                roundLot |-> <<78>>,
                                                mpv |-> <<100, 0>>,
                                                unitOfTrade |-> <<1, 0>>,
                                                reserved2 |-> <<0, 0>> ] ] ],
                     [ payload |-> [ tag |-> 34,
                                     body |-> [ sourceTime |-> <<88, 184, 228, 100>>,
                                                sourceTimeNs |-> <<0, 235, 211, 0>>,
                                                symbolIndex |-> <<40, 4, 0, 0>>,
                                                symbolSeqNum |-> <<7, 0, 0, 0>>,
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
                                                sessionState |-> <<0>> ] ] ],
                     [ payload |-> [ tag |-> 106,
                                     body |-> [ sourceTime |-> <<91, 184, 228, 100>>,
                                                sourceTimeNs |-> <<0, 232, 118, 24>>,
                                                symbolIndex |-> <<40, 4, 0, 0>>,
                                                symbolSeqNum |-> <<11, 0, 0, 0>>,
                                                orderId |-> <<58, 158, 0, 0, 0, 11, 56, 0>>,
                                                price |-> <<224, 112, 227, 2>>,
                                                volume |-> <<100, 0, 0, 0>>,
                                                side |-> <<66>>,
                                                firmId |-> <<32, 32, 32, 32, 32>>,
                                                reserved1 |-> <<0>> ] ] ] >> ]

RefreshHeaderMessageCaptureHolds ==
    [ pktSize |-> <<122, 0>>,
      deliveryFlag |-> 19,
      seqNum |-> <<245, 4, 26, 0>>,
      sendTime |-> [ seconds |-> <<121, 184, 228, 100>>, nanoseconds |-> <<0, 160, 247, 19>> ],
      message |-> << [ payload |-> [ tag |-> 35,
                                     body |-> [ totalRefreshPkts |-> <<1, 0>>,
                                                currentRefreshPktChoice |-> [ tag |-> 1,
                                                                              body |-> [ lastSeqNum |-> <<113, 149, 1, 0>>, lastSymbolSeqNum |-> <<5, 0, 0, 0>> ] ] ] ] ],
                     [ payload |-> [ tag |-> 3,
                                     body |-> [ symbolIndex |-> <<181, 40, 0, 0>>,
                                                symbol |-> <<77, 79, 66, 81, 0, 0, 0, 0, 0, 0, 0>>,
                                                reserved1 |-> <<0>>,
                                                marketId |-> <<11, 0>>,
                                                systemId |-> <<56>>,
                                                exchangeCode |-> <<81>>,
                                                priceScaleCode |-> <<6>>,
                                                securityType |-> <<67>>,
                                                lotSize |-> <<100, 0>>,
                                                prevClosePrice |-> <<80, 105, 15, 0>>,
                                                prevCloseVolume |-> <<0, 0, 0, 0>>,
                                                priceResolution |-> <<0>>,
                                                roundLot |-> <<78>>,
                                                mpv |-> <<100, 0>>,
                                                unitOfTrade |-> <<1, 0>>,
                                                reserved2 |-> <<0, 0>> ] ] ],
                     [ payload |-> [ tag |-> 34,
                                     body |-> [ sourceTime |-> <<88, 184, 228, 100>>,
                                                sourceTimeNs |-> <<0, 128, 211, 0>>,
                                                symbolIndex |-> <<181, 40, 0, 0>>,
                                                symbolSeqNum |-> <<5, 0, 0, 0>>,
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

SecurityStatusMessageCaptureHolds ==
    [ pktSize |-> <<122, 0>>,
      deliveryFlag |-> 19,
      seqNum |-> <<245, 4, 26, 0>>,
      sendTime |-> [ seconds |-> <<121, 184, 228, 100>>, nanoseconds |-> <<0, 160, 247, 19>> ],
      message |-> << [ payload |-> [ tag |-> 35,
                                     body |-> [ totalRefreshPkts |-> <<1, 0>>,
                                                currentRefreshPktChoice |-> [ tag |-> 1,
                                                                              body |-> [ lastSeqNum |-> <<113, 149, 1, 0>>, lastSymbolSeqNum |-> <<5, 0, 0, 0>> ] ] ] ] ],
                     [ payload |-> [ tag |-> 3,
                                     body |-> [ symbolIndex |-> <<181, 40, 0, 0>>,
                                                symbol |-> <<77, 79, 66, 81, 0, 0, 0, 0, 0, 0, 0>>,
                                                reserved1 |-> <<0>>,
                                                marketId |-> <<11, 0>>,
                                                systemId |-> <<56>>,
                                                exchangeCode |-> <<81>>,
                                                priceScaleCode |-> <<6>>,
                                                securityType |-> <<67>>,
                                                lotSize |-> <<100, 0>>,
                                                prevClosePrice |-> <<80, 105, 15, 0>>,
                                                prevCloseVolume |-> <<0, 0, 0, 0>>,
                                                priceResolution |-> <<0>>,
                                                roundLot |-> <<78>>,
                                                mpv |-> <<100, 0>>,
                                                unitOfTrade |-> <<1, 0>>,
                                                reserved2 |-> <<0, 0>> ] ] ],
                     [ payload |-> [ tag |-> 34,
                                     body |-> [ sourceTime |-> <<88, 184, 228, 100>>,
                                                sourceTimeNs |-> <<0, 128, 211, 0>>,
                                                symbolIndex |-> <<181, 40, 0, 0>>,
                                                symbolSeqNum |-> <<5, 0, 0, 0>>,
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
      seqNum |-> <<245, 4, 26, 0>>,
      sendTime |-> [ seconds |-> <<121, 184, 228, 100>>, nanoseconds |-> <<0, 160, 247, 19>> ],
      message |-> << [ payload |-> [ tag |-> 35,
                                     body |-> [ totalRefreshPkts |-> <<1, 0>>,
                                                currentRefreshPktChoice |-> [ tag |-> 1,
                                                                              body |-> [ lastSeqNum |-> <<113, 149, 1, 0>>, lastSymbolSeqNum |-> <<5, 0, 0, 0>> ] ] ] ] ],
                     [ payload |-> [ tag |-> 3,
                                     body |-> [ symbolIndex |-> <<181, 40, 0, 0>>,
                                                symbol |-> <<77, 79, 66, 81, 0, 0, 0, 0, 0, 0, 0>>,
                                                reserved1 |-> <<0>>,
                                                marketId |-> <<11, 0>>,
                                                systemId |-> <<56>>,
                                                exchangeCode |-> <<81>>,
                                                priceScaleCode |-> <<6>>,
                                                securityType |-> <<67>>,
                                                lotSize |-> <<100, 0>>,
                                                prevClosePrice |-> <<80, 105, 15, 0>>,
                                                prevCloseVolume |-> <<0, 0, 0, 0>>,
                                                priceResolution |-> <<0>>,
                                                roundLot |-> <<78>>,
                                                mpv |-> <<100, 0>>,
                                                unitOfTrade |-> <<1, 0>>,
                                                reserved2 |-> <<0, 0>> ] ] ],
                     [ payload |-> [ tag |-> 34,
                                     body |-> [ sourceTime |-> <<88, 184, 228, 100>>,
                                                sourceTimeNs |-> <<0, 128, 211, 0>>,
                                                symbolIndex |-> <<181, 40, 0, 0>>,
                                                symbolSeqNum |-> <<5, 0, 0, 0>>,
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
    /\ DecodePacket(RefreshHeaderMessageCapture).value = RefreshHeaderMessageCaptureHolds
    /\ DecodePacket(SecurityStatusMessageCapture).value = SecurityStatusMessageCaptureHolds
    /\ DecodePacket(SymbolIndexMappingMessageCapture).value = SymbolIndexMappingMessageCaptureHolds

=============================================================================

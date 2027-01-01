------------ MODULE NyseEquities_IntegratedFeed_v2_3_a_Captures ------------
(***************************************************************************)
(* Recorded New York Stock Exchange Integrated Feed v2.3.a packets, as the *)
(* bytes they were captured as. Each one decodes, consumes the whole       *)
(* packet, encodes back to exactly the bytes it was read from, and holds   *)
(* the values another reader of the same model takes from those bytes.     *)
(***************************************************************************)
EXTENDS NyseEquities_IntegratedFeed_v2_3_a

AddOrderRefreshMessageCapture ==
    << 165, 0, 19, 4, 221, 132, 1, 0, 196, 53, 114, 93, 60, 209, 182, 31,
       16, 0, 35, 0, 1, 0, 1, 0, 220, 4, 0, 0, 2, 0, 0, 0,
       44, 0, 3, 0, 76, 20, 0, 0, 66, 83, 69, 0, 0, 0, 0, 0,
       0, 0, 0, 0, 1, 0, 51, 78, 6, 67, 100, 0, 240, 63, 212, 0,
       0, 0, 0, 0, 0, 78, 100, 0, 1, 0, 0, 0, 46, 0, 34, 0,
       172, 223, 113, 93, 0, 93, 108, 42, 76, 20, 0, 0, 1, 0, 0, 0,
       80, 126, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 32, 0,
       0, 0, 0, 0, 0, 0, 0, 126, 80, 0, 43, 0, 106, 0, 101, 53,
       114, 93, 0, 219, 222, 19, 76, 20, 0, 0, 2, 0, 0, 0, 218, 0,
       0, 0, 1, 0, 51, 0, 240, 206, 209, 0, 45, 0, 0, 0, 66, 32,
       32, 32, 32, 32, 0 >>

RefreshHeaderMessageCapture ==
    << 122, 0, 18, 3, 146, 69, 0, 0, 56, 4, 114, 93, 0, 187, 189, 10,
       16, 0, 35, 0, 1, 0, 1, 0, 241, 3, 0, 0, 1, 0, 0, 0,
       44, 0, 3, 0, 72, 0, 0, 0, 82, 65, 77, 80, 0, 0, 0, 0,
       0, 0, 0, 0, 1, 0, 51, 78, 6, 67, 100, 0, 224, 117, 122, 2,
       0, 0, 0, 0, 0, 78, 100, 0, 1, 0, 0, 0, 46, 0, 34, 0,
       172, 223, 113, 93, 0, 69, 208, 42, 72, 0, 0, 0, 1, 0, 0, 0,
       80, 126, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 32, 0,
       0, 0, 0, 0, 0, 0, 0, 126, 80, 0 >>

SecurityStatusMessageCapture ==
    << 122, 0, 18, 3, 146, 69, 0, 0, 56, 4, 114, 93, 0, 187, 189, 10,
       16, 0, 35, 0, 1, 0, 1, 0, 241, 3, 0, 0, 1, 0, 0, 0,
       44, 0, 3, 0, 72, 0, 0, 0, 82, 65, 77, 80, 0, 0, 0, 0,
       0, 0, 0, 0, 1, 0, 51, 78, 6, 67, 100, 0, 224, 117, 122, 2,
       0, 0, 0, 0, 0, 78, 100, 0, 1, 0, 0, 0, 46, 0, 34, 0,
       172, 223, 113, 93, 0, 69, 208, 42, 72, 0, 0, 0, 1, 0, 0, 0,
       80, 126, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 32, 0,
       0, 0, 0, 0, 0, 0, 0, 126, 80, 0 >>

SymbolIndexMappingMessageCapture ==
    << 122, 0, 18, 3, 146, 69, 0, 0, 56, 4, 114, 93, 0, 187, 189, 10,
       16, 0, 35, 0, 1, 0, 1, 0, 241, 3, 0, 0, 1, 0, 0, 0,
       44, 0, 3, 0, 72, 0, 0, 0, 82, 65, 77, 80, 0, 0, 0, 0,
       0, 0, 0, 0, 1, 0, 51, 78, 6, 67, 100, 0, 224, 117, 122, 2,
       0, 0, 0, 0, 0, 78, 100, 0, 1, 0, 0, 0, 46, 0, 34, 0,
       172, 223, 113, 93, 0, 69, 208, 42, 72, 0, 0, 0, 1, 0, 0, 0,
       80, 126, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 32, 0,
       0, 0, 0, 0, 0, 0, 0, 126, 80, 0 >>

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
    [ packetSize |-> <<165, 0>>,
      deliveryFlag |-> <<19>>,
      sequenceNumber |-> <<221, 132, 1, 0>>,
      sendTime |-> [ seconds |-> <<196, 53, 114, 93>>, nanoseconds |-> <<60, 209, 182, 31>> ],
      message |-> << [ payload |-> [ tag |-> 35,
                                     body |-> [ totalRefreshPkts |-> <<1, 0>>,
                                                currentRefreshPktChoice |-> [ tag |-> 1, body |-> [ lastSeqNum |-> <<220, 4, 0, 0>>, lastSymbolSeqNum |-> <<2, 0, 0, 0>> ] ] ] ] ],
                     [ payload |-> [ tag |-> 3,
                                     body |-> [ symbolIndex |-> <<76, 20, 0, 0>>,
                                                symbol |-> <<66, 83, 69, 0, 0, 0, 0, 0, 0, 0, 0>>,
                                                reserved1 |-> <<0>>,
                                                marketId |-> <<1, 0>>,
                                                systemId |-> <<51>>,
                                                exchangeCode |-> <<78>>,
                                                priceScaleCode |-> <<6>>,
                                                securityType |-> <<67>>,
                                                lotSize |-> <<100, 0>>,
                                                prevClosePrice |-> <<240, 63, 212, 0>>,
                                                prevCloseVolume |-> <<0, 0, 0, 0>>,
                                                priceResolution |-> <<0>>,
                                                roundLot |-> <<78>>,
                                                mpv |-> <<100, 0>>,
                                                unitOfTrade |-> <<1, 0>>,
                                                reserved2 |-> <<0, 0>> ] ] ],
                     [ payload |-> [ tag |-> 34,
                                     body |-> [ sourceTime |-> <<172, 223, 113, 93>>,
                                                sourceTimeNs |-> <<0, 93, 108, 42>>,
                                                symbolIndex |-> <<76, 20, 0, 0>>,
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
                                                sessionState |-> <<0>> ] ] ],
                     [ payload |-> [ tag |-> 106,
                                     body |-> [ sourceTime |-> <<101, 53, 114, 93>>,
                                                sourceTimeNs |-> <<0, 219, 222, 19>>,
                                                symbolIndex |-> <<76, 20, 0, 0>>,
                                                symbolSeqNum |-> <<2, 0, 0, 0>>,
                                                orderId |-> <<218, 0, 0, 0, 1, 0, 51, 0>>,
                                                price |-> <<240, 206, 209, 0>>,
                                                volume |-> <<45, 0, 0, 0>>,
                                                side |-> <<66>>,
                                                firmId |-> <<32, 32, 32, 32, 32>>,
                                                numParitySplits |-> <<0>> ] ] ] >> ]

RefreshHeaderMessageCaptureHolds ==
    [ packetSize |-> <<122, 0>>,
      deliveryFlag |-> <<18>>,
      sequenceNumber |-> <<146, 69, 0, 0>>,
      sendTime |-> [ seconds |-> <<56, 4, 114, 93>>, nanoseconds |-> <<0, 187, 189, 10>> ],
      message |-> << [ payload |-> [ tag |-> 35,
                                     body |-> [ totalRefreshPkts |-> <<1, 0>>,
                                                currentRefreshPktChoice |-> [ tag |-> 1, body |-> [ lastSeqNum |-> <<241, 3, 0, 0>>, lastSymbolSeqNum |-> <<1, 0, 0, 0>> ] ] ] ] ],
                     [ payload |-> [ tag |-> 3,
                                     body |-> [ symbolIndex |-> <<72, 0, 0, 0>>,
                                                symbol |-> <<82, 65, 77, 80, 0, 0, 0, 0, 0, 0, 0>>,
                                                reserved1 |-> <<0>>,
                                                marketId |-> <<1, 0>>,
                                                systemId |-> <<51>>,
                                                exchangeCode |-> <<78>>,
                                                priceScaleCode |-> <<6>>,
                                                securityType |-> <<67>>,
                                                lotSize |-> <<100, 0>>,
                                                prevClosePrice |-> <<224, 117, 122, 2>>,
                                                prevCloseVolume |-> <<0, 0, 0, 0>>,
                                                priceResolution |-> <<0>>,
                                                roundLot |-> <<78>>,
                                                mpv |-> <<100, 0>>,
                                                unitOfTrade |-> <<1, 0>>,
                                                reserved2 |-> <<0, 0>> ] ] ],
                     [ payload |-> [ tag |-> 34,
                                     body |-> [ sourceTime |-> <<172, 223, 113, 93>>,
                                                sourceTimeNs |-> <<0, 69, 208, 42>>,
                                                symbolIndex |-> <<72, 0, 0, 0>>,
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

SecurityStatusMessageCaptureHolds ==
    [ packetSize |-> <<122, 0>>,
      deliveryFlag |-> <<18>>,
      sequenceNumber |-> <<146, 69, 0, 0>>,
      sendTime |-> [ seconds |-> <<56, 4, 114, 93>>, nanoseconds |-> <<0, 187, 189, 10>> ],
      message |-> << [ payload |-> [ tag |-> 35,
                                     body |-> [ totalRefreshPkts |-> <<1, 0>>,
                                                currentRefreshPktChoice |-> [ tag |-> 1, body |-> [ lastSeqNum |-> <<241, 3, 0, 0>>, lastSymbolSeqNum |-> <<1, 0, 0, 0>> ] ] ] ] ],
                     [ payload |-> [ tag |-> 3,
                                     body |-> [ symbolIndex |-> <<72, 0, 0, 0>>,
                                                symbol |-> <<82, 65, 77, 80, 0, 0, 0, 0, 0, 0, 0>>,
                                                reserved1 |-> <<0>>,
                                                marketId |-> <<1, 0>>,
                                                systemId |-> <<51>>,
                                                exchangeCode |-> <<78>>,
                                                priceScaleCode |-> <<6>>,
                                                securityType |-> <<67>>,
                                                lotSize |-> <<100, 0>>,
                                                prevClosePrice |-> <<224, 117, 122, 2>>,
                                                prevCloseVolume |-> <<0, 0, 0, 0>>,
                                                priceResolution |-> <<0>>,
                                                roundLot |-> <<78>>,
                                                mpv |-> <<100, 0>>,
                                                unitOfTrade |-> <<1, 0>>,
                                                reserved2 |-> <<0, 0>> ] ] ],
                     [ payload |-> [ tag |-> 34,
                                     body |-> [ sourceTime |-> <<172, 223, 113, 93>>,
                                                sourceTimeNs |-> <<0, 69, 208, 42>>,
                                                symbolIndex |-> <<72, 0, 0, 0>>,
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
    [ packetSize |-> <<122, 0>>,
      deliveryFlag |-> <<18>>,
      sequenceNumber |-> <<146, 69, 0, 0>>,
      sendTime |-> [ seconds |-> <<56, 4, 114, 93>>, nanoseconds |-> <<0, 187, 189, 10>> ],
      message |-> << [ payload |-> [ tag |-> 35,
                                     body |-> [ totalRefreshPkts |-> <<1, 0>>,
                                                currentRefreshPktChoice |-> [ tag |-> 1, body |-> [ lastSeqNum |-> <<241, 3, 0, 0>>, lastSymbolSeqNum |-> <<1, 0, 0, 0>> ] ] ] ] ],
                     [ payload |-> [ tag |-> 3,
                                     body |-> [ symbolIndex |-> <<72, 0, 0, 0>>,
                                                symbol |-> <<82, 65, 77, 80, 0, 0, 0, 0, 0, 0, 0>>,
                                                reserved1 |-> <<0>>,
                                                marketId |-> <<1, 0>>,
                                                systemId |-> <<51>>,
                                                exchangeCode |-> <<78>>,
                                                priceScaleCode |-> <<6>>,
                                                securityType |-> <<67>>,
                                                lotSize |-> <<100, 0>>,
                                                prevClosePrice |-> <<224, 117, 122, 2>>,
                                                prevCloseVolume |-> <<0, 0, 0, 0>>,
                                                priceResolution |-> <<0>>,
                                                roundLot |-> <<78>>,
                                                mpv |-> <<100, 0>>,
                                                unitOfTrade |-> <<1, 0>>,
                                                reserved2 |-> <<0, 0>> ] ] ],
                     [ payload |-> [ tag |-> 34,
                                     body |-> [ sourceTime |-> <<172, 223, 113, 93>>,
                                                sourceTimeNs |-> <<0, 69, 208, 42>>,
                                                symbolIndex |-> <<72, 0, 0, 0>>,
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
    /\ DecodePacket(AddOrderRefreshMessageCapture).value = AddOrderRefreshMessageCaptureHolds
    /\ DecodePacket(RefreshHeaderMessageCapture).value = RefreshHeaderMessageCaptureHolds
    /\ DecodePacket(SecurityStatusMessageCapture).value = SecurityStatusMessageCaptureHolds
    /\ DecodePacket(SymbolIndexMappingMessageCapture).value = SymbolIndexMappingMessageCaptureHolds

=============================================================================

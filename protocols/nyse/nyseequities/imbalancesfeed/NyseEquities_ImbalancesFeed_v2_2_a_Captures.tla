------------ MODULE NyseEquities_ImbalancesFeed_v2_2_a_Captures ------------
(***************************************************************************)
(* Recorded New York Stock Exchange Imbalances Feed v2.2.a packets, as the *)
(* bytes they were captured as. Each one decodes, consumes the whole       *)
(* packet, encodes back to exactly the bytes it was read from, and holds   *)
(* the values another reader of the same model takes from those bytes.     *)
(***************************************************************************)
EXTENDS NyseEquities_ImbalancesFeed_v2_2_a

ImbalanceMessageCapture ==
    << 89, 0, 11, 1, 194, 120, 0, 0, 208, 114, 126, 92, 181, 21, 152, 0,
       73, 0, 105, 0, 208, 114, 126, 92, 0, 130, 103, 0, 16, 39, 0, 0,
       2, 0, 0, 0, 64, 60, 135, 1, 0, 0, 0, 0, 0, 0, 0, 0,
       0, 0, 0, 0, 162, 3, 77, 32, 64, 60, 135, 1, 0, 0, 0, 0,
       0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0,
       0, 0, 0, 0, 0, 0, 0, 32, 32 >>

SecurityStatusMessageCapture ==
    << 62, 0, 11, 1, 168, 90, 0, 0, 17, 31, 126, 92, 151, 116, 65, 17,
       46, 0, 34, 0, 247, 30, 126, 92, 248, 81, 227, 34, 191, 17, 0, 0,
       1, 0, 0, 0, 80, 32, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0,
       0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 126, 80, 32 >>

SymbolIndexMappingMessageCapture ==
    << 104, 0, 11, 2, 107, 89, 0, 0, 17, 31, 126, 92, 59, 167, 17, 10,
       44, 0, 3, 0, 191, 17, 0, 0, 65, 65, 0, 0, 0, 0, 0, 0,
       0, 0, 0, 65, 1, 0, 40, 78, 4, 65, 100, 0, 8, 151, 1, 0,
       0, 0, 0, 0, 0, 78, 1, 0, 1, 0, 0, 0, 44, 0, 3, 0,
       22, 63, 0, 0, 65, 66, 0, 0, 0, 0, 0, 0, 0, 0, 0, 65,
       1, 0, 40, 78, 4, 65, 100, 0, 48, 174, 3, 0, 0, 0, 0, 0,
       0, 78, 1, 0, 1, 0, 0, 0 >>

Captures == { ImbalanceMessageCapture, SecurityStatusMessageCapture, SymbolIndexMappingMessageCapture }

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

ImbalanceMessageCaptureHolds ==
    [ packetSize |-> <<89, 0>>,
      deliveryFlag |-> <<11>>,
      sequenceNumber |-> <<194, 120, 0, 0>>,
      sendTime |-> [ seconds |-> <<208, 114, 126, 92>>, nanoseconds |-> <<181, 21, 152, 0>> ],
      message |-> << [ payload |-> [ tag |-> 105,
                                     body |-> [ sourceTime |-> <<208, 114, 126, 92>>,
                                                sourceTimeNs |-> <<0, 130, 103, 0>>,
                                                symbolIndex |-> <<16, 39, 0, 0>>,
                                                symbolSeqNum |-> <<2, 0, 0, 0>>,
                                                referencePrice |-> <<64, 60, 135, 1>>,
                                                pairedQty |-> <<0, 0, 0, 0>>,
                                                totalImbalanceQty |-> <<0, 0, 0, 0>>,
                                                marketImbalanceQty |-> <<0, 0, 0, 0>>,
                                                auctionTime |-> <<162, 3>>,
                                                auctionType |-> <<77>>,
                                                imbalanceSide |-> <<32>>,
                                                continuousBookClearingPrice |-> <<64, 60, 135, 1>>,
                                                closingOnlyClearingPrice |-> <<0, 0, 0, 0>>,
                                                ssrFilingPrice |-> <<0, 0, 0, 0>>,
                                                indicativeMatchPrice |-> <<0, 0, 0, 0>>,
                                                upperCollar |-> <<0, 0, 0, 0>>,
                                                lowerCollar |-> <<0, 0, 0, 0>>,
                                                auctionStatus |-> <<0>>,
                                                freezeStatus |-> <<0>>,
                                                numExtensions |-> <<0>>,
                                                unpairedQty |-> <<0, 0, 0, 0>>,
                                                unpairedSide |-> <<32>>,
                                                significantImbalance |-> <<32>> ] ] ] >> ]

SecurityStatusMessageCaptureHolds ==
    [ packetSize |-> <<62, 0>>,
      deliveryFlag |-> <<11>>,
      sequenceNumber |-> <<168, 90, 0, 0>>,
      sendTime |-> [ seconds |-> <<17, 31, 126, 92>>, nanoseconds |-> <<151, 116, 65, 17>> ],
      message |-> << [ payload |-> [ tag |-> 34,
                                     body |-> [ sourceTime |-> <<247, 30, 126, 92>>,
                                                sourceTimeNs |-> <<248, 81, 227, 34>>,
                                                symbolIndex |-> <<191, 17, 0, 0>>,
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

SymbolIndexMappingMessageCaptureHolds ==
    [ packetSize |-> <<104, 0>>,
      deliveryFlag |-> <<11>>,
      sequenceNumber |-> <<107, 89, 0, 0>>,
      sendTime |-> [ seconds |-> <<17, 31, 126, 92>>, nanoseconds |-> <<59, 167, 17, 10>> ],
      message |-> << [ payload |-> [ tag |-> 3,
                                     body |-> [ symbolIndex |-> <<191, 17, 0, 0>>,
                                                symbol |-> <<65, 65, 0, 0, 0, 0, 0, 0, 0, 0, 0>>,
                                                reserved1 |-> <<65>>,
                                                marketId |-> <<1, 0>>,
                                                systemId |-> <<40>>,
                                                exchangeCode |-> <<78>>,
                                                priceScaleCode |-> <<4>>,
                                                securityType |-> <<65>>,
                                                lotSize |-> <<100, 0>>,
                                                prevClosePrice |-> <<8, 151, 1, 0>>,
                                                prevCloseVolume |-> <<0, 0, 0, 0>>,
                                                priceResolution |-> <<0>>,
                                                roundLot |-> <<78>>,
                                                mpv |-> <<1, 0>>,
                                                unitOfTrade |-> <<1, 0>>,
                                                reserved2 |-> <<0, 0>> ] ] ],
                     [ payload |-> [ tag |-> 3,
                                     body |-> [ symbolIndex |-> <<22, 63, 0, 0>>,
                                                symbol |-> <<65, 66, 0, 0, 0, 0, 0, 0, 0, 0, 0>>,
                                                reserved1 |-> <<65>>,
                                                marketId |-> <<1, 0>>,
                                                systemId |-> <<40>>,
                                                exchangeCode |-> <<78>>,
                                                priceScaleCode |-> <<4>>,
                                                securityType |-> <<65>>,
                                                lotSize |-> <<100, 0>>,
                                                prevClosePrice |-> <<48, 174, 3, 0>>,
                                                prevCloseVolume |-> <<0, 0, 0, 0>>,
                                                priceResolution |-> <<0>>,
                                                roundLot |-> <<78>>,
                                                mpv |-> <<1, 0>>,
                                                unitOfTrade |-> <<1, 0>>,
                                                reserved2 |-> <<0, 0>> ] ] ] >> ]

(* Every recorded packet holds what the model's parser reads from it, apart from this module *)
CapturesHoldValues ==
    /\ DecodePacket(ImbalanceMessageCapture).value = ImbalanceMessageCaptureHolds
    /\ DecodePacket(SecurityStatusMessageCapture).value = SecurityStatusMessageCaptureHolds
    /\ DecodePacket(SymbolIndexMappingMessageCapture).value = SymbolIndexMappingMessageCaptureHolds

=============================================================================

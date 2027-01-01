----------- MODULE NsmEquities_TotalView_v5_0_2017_Udp_Captures ------------
(***************************************************************************)
(* Recorded National Association of Securities Dealers Automated           *)
(* Quotations (Nasdaq) TotalView Itch v5.0.2017 packets, as the bytes they *)
(* were captured as. Each one decodes, consumes the whole packet, encodes  *)
(* back to exactly the bytes it was read from, and holds the values        *)
(* another reader of the same model takes from those bytes.                *)
(***************************************************************************)
EXTENDS NsmEquities_TotalView_v5_0_2017_Udp

AddOrderNoMpidAttributionMessageCapture ==
    << 48, 48, 48, 48, 49, 48, 48, 53, 57, 66, 0, 0, 0, 0, 0, 225,
       47, 89, 0, 1, 0, 36, 65, 21, 152, 0, 0, 31, 26, 206, 216, 83,
       6, 0, 0, 0, 0, 1, 102, 181, 62, 66, 0, 0, 6, 64, 73, 86,
       79, 79, 32, 32, 32, 32, 0, 13, 85, 172 >>

AddOrderWithMpidAttributionMessageCapture ==
    << 48, 48, 48, 48, 49, 48, 48, 53, 57, 66, 0, 0, 0, 0, 0, 97,
       140, 233, 0, 1, 0, 40, 70, 43, 103, 0, 0, 23, 49, 53, 127, 254,
       221, 0, 0, 0, 0, 0, 185, 81, 60, 66, 0, 0, 0, 225, 88, 76,
       69, 32, 32, 32, 32, 32, 0, 10, 88, 12, 83, 84, 70, 76 >>

CrossTradeMessageCapture ==
    << 48, 48, 48, 48, 49, 48, 48, 53, 57, 66, 0, 0, 0, 0, 0, 228,
       63, 133, 0, 1, 0, 40, 81, 0, 78, 0, 1, 31, 26, 216, 184, 143,
       200, 0, 0, 0, 0, 0, 0, 0, 0, 65, 67, 65, 88, 32, 32, 32,
       32, 0, 0, 0, 0, 0, 0, 0, 0, 0, 3, 254, 98, 79 >>

LuldAuctionCollarMessageCapture ==
    << 48, 48, 48, 48, 49, 48, 48, 53, 57, 66, 0, 0, 0, 0, 1, 7,
       134, 66, 0, 1, 0, 35, 74, 44, 56, 0, 0, 31, 30, 154, 138, 209,
       241, 90, 86, 90, 90, 84, 32, 32, 32, 0, 4, 31, 120, 0, 5, 9,
       216, 0, 3, 234, 188, 0, 0, 0, 0 >>

MarketParticipantPositionMessageCapture ==
    << 48, 48, 48, 48, 49, 48, 48, 53, 57, 66, 0, 0, 0, 0, 1, 16,
       141, 102, 0, 1, 0, 26, 76, 14, 147, 0, 0, 31, 32, 130, 218, 248,
       45, 77, 65, 88, 77, 70, 71, 77, 67, 32, 32, 32, 32, 89, 78, 65 >>

MwcbDeclineLevelMessageCapture ==
    << 48, 48, 48, 48, 49, 48, 48, 53, 57, 66, 0, 0, 0, 0, 0, 93,
       70, 175, 0, 1, 0, 35, 86, 0, 0, 0, 0, 22, 236, 185, 120, 12,
       255, 0, 0, 0, 95, 68, 232, 202, 128, 0, 0, 0, 89, 31, 104, 4,
       192, 0, 0, 0, 81, 243, 179, 213, 64 >>

NetOrderImbalanceIndicatorMessageCapture ==
    << 48, 48, 48, 48, 49, 48, 48, 53, 57, 66, 0, 0, 0, 0, 0, 225,
       48, 31, 0, 1, 0, 50, 73, 25, 62, 0, 0, 31, 26, 206, 222, 10,
       178, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0,
       0, 78, 77, 68, 67, 32, 32, 32, 32, 32, 0, 7, 22, 16, 0, 7,
       22, 16, 0, 7, 22, 16, 79, 76 >>

NonCrossTradeMessageCapture ==
    << 48, 48, 48, 48, 49, 48, 48, 53, 57, 66, 0, 0, 0, 0, 0, 4,
       164, 5, 0, 1, 0, 44, 80, 21, 5, 0, 2, 13, 24, 252, 112, 127,
       144, 0, 0, 0, 0, 0, 0, 0, 0, 66, 0, 0, 0, 1, 73, 79,
       78, 81, 32, 32, 32, 32, 0, 2, 59, 24, 0, 0, 0, 0, 0, 0,
       88, 132 >>

OrderCancelMessageCapture ==
    << 48, 48, 48, 48, 49, 48, 48, 53, 57, 66, 0, 0, 0, 0, 0, 4,
       139, 12, 0, 1, 0, 23, 88, 43, 43, 0, 0, 13, 24, 197, 50, 202,
       144, 0, 0, 0, 0, 0, 0, 17, 252, 0, 0, 0, 100 >>

OrderDeleteMessageCapture ==
    << 48, 48, 48, 48, 49, 48, 48, 53, 57, 66, 0, 0, 0, 0, 0, 225,
       47, 90, 0, 1, 0, 19, 68, 13, 189, 0, 0, 31, 26, 206, 216, 90,
       216, 0, 0, 0, 0, 1, 102, 139, 214 >>

OrderExecutedMessageCapture ==
    << 48, 48, 48, 48, 49, 48, 48, 53, 57, 66, 0, 0, 0, 0, 0, 225,
       47, 113, 0, 1, 0, 31, 69, 9, 41, 0, 2, 31, 26, 206, 216, 240,
       97, 0, 0, 0, 0, 1, 102, 146, 154, 0, 0, 0, 25, 0, 0, 0,
       0, 0, 3, 230, 59 >>

OrderExecutedWithPriceMessageCapture ==
    << 48, 48, 48, 48, 49, 48, 48, 53, 57, 66, 0, 0, 0, 0, 0, 225,
       109, 98, 0, 1, 0, 36, 67, 36, 197, 0, 2, 31, 26, 207, 237, 142,
       74, 0, 0, 0, 0, 2, 8, 149, 196, 0, 0, 0, 200, 0, 0, 0,
       0, 0, 3, 234, 3, 89, 0, 3, 119, 28 >>

OrderReplaceMessageCapture ==
    << 48, 48, 48, 48, 49, 48, 48, 53, 57, 66, 0, 0, 0, 0, 0, 225,
       47, 69, 0, 1, 0, 35, 85, 29, 179, 0, 0, 31, 26, 206, 215, 113,
       233, 0, 0, 0, 0, 0, 230, 137, 127, 0, 0, 0, 0, 1, 69, 242,
       199, 0, 0, 0, 100, 0, 16, 54, 200 >>

RegShoShortSalePriceTestRestrictedIndicatorMessageCapture ==
    << 48, 48, 48, 48, 49, 48, 48, 53, 57, 66, 0, 0, 0, 0, 0, 0,
       9, 131, 0, 1, 0, 20, 89, 0, 5, 0, 0, 10, 48, 193, 240, 169,
       77, 65, 65, 67, 32, 32, 32, 32, 32, 48 >>

StockDirectoryMessageCapture ==
    << 48, 48, 48, 48, 49, 48, 48, 53, 57, 66, 0, 0, 0, 0, 0, 0,
       0, 2, 0, 1, 0, 39, 82, 0, 1, 0, 0, 10, 48, 191, 113, 201,
       4, 65, 32, 32, 32, 32, 32, 32, 32, 78, 32, 0, 0, 0, 100, 78,
       67, 90, 32, 80, 78, 32, 49, 78, 0, 0, 0, 0, 78 >>

StockTradingActionMessageCapture ==
    << 48, 48, 48, 48, 49, 48, 48, 53, 57, 66, 0, 0, 0, 0, 2, 9,
       14, 121, 0, 1, 0, 25, 72, 1, 208, 0, 0, 31, 157, 247, 124, 158,
       32, 65, 77, 67, 32, 32, 32, 32, 32, 84, 32, 32, 32, 32, 32 >>

SystemEventMessageCapture ==
    << 48, 48, 48, 48, 49, 48, 48, 53, 56, 66, 0, 0, 0, 0, 24, 55,
       215, 196, 0, 1, 0, 12, 83, 0, 0, 0, 0, 65, 123, 206, 108, 213,
       22, 69 >>

Captures == { AddOrderNoMpidAttributionMessageCapture, AddOrderWithMpidAttributionMessageCapture, CrossTradeMessageCapture, LuldAuctionCollarMessageCapture, MarketParticipantPositionMessageCapture, MwcbDeclineLevelMessageCapture, NetOrderImbalanceIndicatorMessageCapture, NonCrossTradeMessageCapture, OrderCancelMessageCapture, OrderDeleteMessageCapture, OrderExecutedMessageCapture, OrderExecutedWithPriceMessageCapture, OrderReplaceMessageCapture, RegShoShortSalePriceTestRestrictedIndicatorMessageCapture, StockDirectoryMessageCapture, StockTradingActionMessageCapture, SystemEventMessageCapture }

(* Every recorded packet reads, reads whole, and writes back unchanged *)
CapturesRoundTrip ==
    \A bytes \in Captures :
        LET read == DecodePacket(bytes)
        IN  /\ read.ok
            /\ read.rest = << >>
            /\ EncodePacket(read.value) = bytes

(* Every recorded packet is bytes *)
CapturesAreBytes == \A bytes \in Captures : \A i \in 1 .. Len(bytes) : bytes[i] \in Byte

(* The model's parser reads no value from these, which are held to the bytes that lie there: Reserved *)

AddOrderNoMpidAttributionMessageCaptureHolds ==
    [ session |-> <<48, 48, 48, 48, 49, 48, 48, 53, 57, 66>>,
      sequenceNumber |-> <<0, 0, 0, 0, 0, 225, 47, 89>>,
      message |-> << [ payload |-> [ tag |-> 65,
                                     body |-> [ stockLocate |-> <<21, 152>>,
                                                trackingNumber |-> <<0, 0>>,
                                                timestamp |-> <<31, 26, 206, 216, 83, 6>>,
                                                orderReferenceNumber |-> <<0, 0, 0, 0, 1, 102, 181, 62>>,
                                                buySellIndicator |-> <<66>>,
                                                shares |-> <<0, 0, 6, 64>>,
                                                stock |-> <<73, 86, 79, 79, 32, 32, 32, 32>>,
                                                price |-> <<0, 13, 85, 172>> ] ] ] >> ]

AddOrderWithMpidAttributionMessageCaptureHolds ==
    [ session |-> <<48, 48, 48, 48, 49, 48, 48, 53, 57, 66>>,
      sequenceNumber |-> <<0, 0, 0, 0, 0, 97, 140, 233>>,
      message |-> << [ payload |-> [ tag |-> 70,
                                     body |-> [ stockLocate |-> <<43, 103>>,
                                                trackingNumber |-> <<0, 0>>,
                                                timestamp |-> <<23, 49, 53, 127, 254, 221>>,
                                                orderReferenceNumber |-> <<0, 0, 0, 0, 0, 185, 81, 60>>,
                                                buySellIndicator |-> <<66>>,
                                                shares |-> <<0, 0, 0, 225>>,
                                                stock |-> <<88, 76, 69, 32, 32, 32, 32, 32>>,
                                                price |-> <<0, 10, 88, 12>>,
                                                attribution |-> <<83, 84, 70, 76>> ] ] ] >> ]

CrossTradeMessageCaptureHolds ==
    [ session |-> <<48, 48, 48, 48, 49, 48, 48, 53, 57, 66>>,
      sequenceNumber |-> <<0, 0, 0, 0, 0, 228, 63, 133>>,
      message |-> << [ payload |-> [ tag |-> 81,
                                     body |-> [ stockLocate |-> <<0, 78>>,
                                                trackingNumber |-> <<0, 1>>,
                                                timestamp |-> <<31, 26, 216, 184, 143, 200>>,
                                                crossShares |-> <<0, 0, 0, 0, 0, 0, 0, 0>>,
                                                stock |-> <<65, 67, 65, 88, 32, 32, 32, 32>>,
                                                crossPrice |-> <<0, 0, 0, 0>>,
                                                matchNumber |-> <<0, 0, 0, 0, 0, 3, 254, 98>>,
                                                crossType |-> <<79>> ] ] ] >> ]

LuldAuctionCollarMessageCaptureHolds ==
    [ session |-> <<48, 48, 48, 48, 49, 48, 48, 53, 57, 66>>,
      sequenceNumber |-> <<0, 0, 0, 0, 1, 7, 134, 66>>,
      message |-> << [ payload |-> [ tag |-> 74,
                                     body |-> [ stockLocate |-> <<44, 56>>,
                                                trackingNumber |-> <<0, 0>>,
                                                timestamp |-> <<31, 30, 154, 138, 209, 241>>,
                                                stock |-> <<90, 86, 90, 90, 84, 32, 32, 32>>,
                                                auctionCollarReferencePrice |-> <<0, 4, 31, 120>>,
                                                upperAuctionCollarPrice |-> <<0, 5, 9, 216>>,
                                                lowerAuctionCollarPrice |-> <<0, 3, 234, 188>>,
                                                auctionCollarExtension |-> <<0, 0, 0, 0>> ] ] ] >> ]

MarketParticipantPositionMessageCaptureHolds ==
    [ session |-> <<48, 48, 48, 48, 49, 48, 48, 53, 57, 66>>,
      sequenceNumber |-> <<0, 0, 0, 0, 1, 16, 141, 102>>,
      message |-> << [ payload |-> [ tag |-> 76,
                                     body |-> [ stockLocate |-> <<14, 147>>,
                                                trackingNumber |-> <<0, 0>>,
                                                timestamp |-> <<31, 32, 130, 218, 248, 45>>,
                                                mpid |-> <<77, 65, 88, 77>>,
                                                stock |-> <<70, 71, 77, 67, 32, 32, 32, 32>>,
                                                primaryMarketMaker |-> <<89>>,
                                                marketMakerMode |-> <<78>>,
                                                marketParticipantState |-> <<65>> ] ] ] >> ]

MwcbDeclineLevelMessageCaptureHolds ==
    [ session |-> <<48, 48, 48, 48, 49, 48, 48, 53, 57, 66>>,
      sequenceNumber |-> <<0, 0, 0, 0, 0, 93, 70, 175>>,
      message |-> << [ payload |-> [ tag |-> 86,
                                     body |-> [ stockLocate |-> <<0, 0>>,
                                                trackingNumber |-> <<0, 0>>,
                                                timestamp |-> <<22, 236, 185, 120, 12, 255>>,
                                                level1 |-> <<0, 0, 0, 95, 68, 232, 202, 128>>,
                                                level2 |-> <<0, 0, 0, 89, 31, 104, 4, 192>>,
                                                level3 |-> <<0, 0, 0, 81, 243, 179, 213, 64>> ] ] ] >> ]

NetOrderImbalanceIndicatorMessageCaptureHolds ==
    [ session |-> <<48, 48, 48, 48, 49, 48, 48, 53, 57, 66>>,
      sequenceNumber |-> <<0, 0, 0, 0, 0, 225, 48, 31>>,
      message |-> << [ payload |-> [ tag |-> 73,
                                     body |-> [ stockLocate |-> <<25, 62>>,
                                                trackingNumber |-> <<0, 0>>,
                                                timestamp |-> <<31, 26, 206, 222, 10, 178>>,
                                                pairedShares |-> <<0, 0, 0, 0, 0, 0, 0, 1>>,
                                                imbalanceShares |-> <<0, 0, 0, 0, 0, 0, 0, 0>>,
                                                imbalanceDirection |-> <<78>>,
                                                stock |-> <<77, 68, 67, 32, 32, 32, 32, 32>>,
                                                farPrice |-> <<0, 7, 22, 16>>,
                                                nearPrice |-> <<0, 7, 22, 16>>,
                                                currentReferencePrice |-> <<0, 7, 22, 16>>,
                                                crossType |-> <<79>>,
                                                priceVariationIndicator |-> <<76>> ] ] ] >> ]

NonCrossTradeMessageCaptureHolds ==
    [ session |-> <<48, 48, 48, 48, 49, 48, 48, 53, 57, 66>>,
      sequenceNumber |-> <<0, 0, 0, 0, 0, 4, 164, 5>>,
      message |-> << [ payload |-> [ tag |-> 80,
                                     body |-> [ stockLocate |-> <<21, 5>>,
                                                trackingNumber |-> <<0, 2>>,
                                                timestamp |-> <<13, 24, 252, 112, 127, 144>>,
                                                orderReferenceNumber |-> <<0, 0, 0, 0, 0, 0, 0, 0>>,
                                                buySellIndicator |-> <<66>>,
                                                shares |-> <<0, 0, 0, 1>>,
                                                stock |-> <<73, 79, 78, 81, 32, 32, 32, 32>>,
                                                price |-> <<0, 2, 59, 24>>,
                                                matchNumber |-> <<0, 0, 0, 0, 0, 0, 88, 132>> ] ] ] >> ]

OrderCancelMessageCaptureHolds ==
    [ session |-> <<48, 48, 48, 48, 49, 48, 48, 53, 57, 66>>,
      sequenceNumber |-> <<0, 0, 0, 0, 0, 4, 139, 12>>,
      message |-> << [ payload |-> [ tag |-> 88,
                                     body |-> [ stockLocate |-> <<43, 43>>,
                                                trackingNumber |-> <<0, 0>>,
                                                timestamp |-> <<13, 24, 197, 50, 202, 144>>,
                                                orderReferenceNumber |-> <<0, 0, 0, 0, 0, 0, 17, 252>>,
                                                cancelledShares |-> <<0, 0, 0, 100>> ] ] ] >> ]

OrderDeleteMessageCaptureHolds ==
    [ session |-> <<48, 48, 48, 48, 49, 48, 48, 53, 57, 66>>,
      sequenceNumber |-> <<0, 0, 0, 0, 0, 225, 47, 90>>,
      message |-> << [ payload |-> [ tag |-> 68,
                                     body |-> [ stockLocate |-> <<13, 189>>,
                                                trackingNumber |-> <<0, 0>>,
                                                timestamp |-> <<31, 26, 206, 216, 90, 216>>,
                                                orderReferenceNumber |-> <<0, 0, 0, 0, 1, 102, 139, 214>> ] ] ] >> ]

OrderExecutedMessageCaptureHolds ==
    [ session |-> <<48, 48, 48, 48, 49, 48, 48, 53, 57, 66>>,
      sequenceNumber |-> <<0, 0, 0, 0, 0, 225, 47, 113>>,
      message |-> << [ payload |-> [ tag |-> 69,
                                     body |-> [ stockLocate |-> <<9, 41>>,
                                                trackingNumber |-> <<0, 2>>,
                                                timestamp |-> <<31, 26, 206, 216, 240, 97>>,
                                                orderReferenceNumber |-> <<0, 0, 0, 0, 1, 102, 146, 154>>,
                                                executedShares |-> <<0, 0, 0, 25>>,
                                                matchNumber |-> <<0, 0, 0, 0, 0, 3, 230, 59>> ] ] ] >> ]

OrderExecutedWithPriceMessageCaptureHolds ==
    [ session |-> <<48, 48, 48, 48, 49, 48, 48, 53, 57, 66>>,
      sequenceNumber |-> <<0, 0, 0, 0, 0, 225, 109, 98>>,
      message |-> << [ payload |-> [ tag |-> 67,
                                     body |-> [ stockLocate |-> <<36, 197>>,
                                                trackingNumber |-> <<0, 2>>,
                                                timestamp |-> <<31, 26, 207, 237, 142, 74>>,
                                                orderReferenceNumber |-> <<0, 0, 0, 0, 2, 8, 149, 196>>,
                                                executedShares |-> <<0, 0, 0, 200>>,
                                                matchNumber |-> <<0, 0, 0, 0, 0, 3, 234, 3>>,
                                                printable |-> <<89>>,
                                                executionPrice |-> <<0, 3, 119, 28>> ] ] ] >> ]

OrderReplaceMessageCaptureHolds ==
    [ session |-> <<48, 48, 48, 48, 49, 48, 48, 53, 57, 66>>,
      sequenceNumber |-> <<0, 0, 0, 0, 0, 225, 47, 69>>,
      message |-> << [ payload |-> [ tag |-> 85,
                                     body |-> [ stockLocate |-> <<29, 179>>,
                                                trackingNumber |-> <<0, 0>>,
                                                timestamp |-> <<31, 26, 206, 215, 113, 233>>,
                                                originalOrderReferenceNumber |-> <<0, 0, 0, 0, 0, 230, 137, 127>>,
                                                newOrderReferenceNumber |-> <<0, 0, 0, 0, 1, 69, 242, 199>>,
                                                shares |-> <<0, 0, 0, 100>>,
                                                price |-> <<0, 16, 54, 200>> ] ] ] >> ]

RegShoShortSalePriceTestRestrictedIndicatorMessageCaptureHolds ==
    [ session |-> <<48, 48, 48, 48, 49, 48, 48, 53, 57, 66>>,
      sequenceNumber |-> <<0, 0, 0, 0, 0, 0, 9, 131>>,
      message |-> << [ payload |-> [ tag |-> 89,
                                     body |-> [ locateCode |-> <<0, 5>>,
                                                trackingNumber |-> <<0, 0>>,
                                                timestamp |-> <<10, 48, 193, 240, 169, 77>>,
                                                stock |-> <<65, 65, 67, 32, 32, 32, 32, 32>>,
                                                regShoAction |-> <<48>> ] ] ] >> ]

StockDirectoryMessageCaptureHolds ==
    [ session |-> <<48, 48, 48, 48, 49, 48, 48, 53, 57, 66>>,
      sequenceNumber |-> <<0, 0, 0, 0, 0, 0, 0, 2>>,
      message |-> << [ payload |-> [ tag |-> 82,
                                     body |-> [ stockLocate |-> <<0, 1>>,
                                                trackingNumber |-> <<0, 0>>,
                                                timestamp |-> <<10, 48, 191, 113, 201, 4>>,
                                                stock |-> <<65, 32, 32, 32, 32, 32, 32, 32>>,
                                                marketCategory |-> <<78>>,
                                                financialStatusIndicator |-> <<32>>,
                                                roundLotSize |-> <<0, 0, 0, 100>>,
                                                roundLotsOnly |-> <<78>>,
                                                issueClassification |-> <<67>>,
                                                issueSubType |-> <<90, 32>>,
                                                authenticity |-> <<80>>,
                                                shortSaleThresholdIndicator |-> <<78>>,
                                                ipoFlag |-> <<32>>,
                                                luldReferencePriceTier |-> <<49>>,
                                                etpFlag |-> <<78>>,
                                                etpLeverageFactor |-> <<0, 0, 0, 0>>,
                                                inverseIndicator |-> <<78>> ] ] ] >> ]

StockTradingActionMessageCaptureHolds ==
    [ session |-> <<48, 48, 48, 48, 49, 48, 48, 53, 57, 66>>,
      sequenceNumber |-> <<0, 0, 0, 0, 2, 9, 14, 121>>,
      message |-> << [ payload |-> [ tag |-> 72,
                                     body |-> [ stockLocate |-> <<1, 208>>,
                                                trackingNumber |-> <<0, 0>>,
                                                timestamp |-> <<31, 157, 247, 124, 158, 32>>,
                                                stock |-> <<65, 77, 67, 32, 32, 32, 32, 32>>,
                                                tradingState |-> <<84>>,
                                                reserved |-> <<32>>,
                                                reasonCode |-> <<32, 32, 32, 32>> ] ] ] >> ]

SystemEventMessageCaptureHolds ==
    [ session |-> <<48, 48, 48, 48, 49, 48, 48, 53, 56, 66>>,
      sequenceNumber |-> <<0, 0, 0, 0, 24, 55, 215, 196>>,
      message |-> << [ payload |-> [ tag |-> 83,
                                     body |-> [ stockLocate |-> <<0, 0>>,
                                                trackingNumber |-> <<0, 0>>,
                                                timestamp |-> <<65, 123, 206, 108, 213, 22>>,
                                                eventCode |-> <<69>> ] ] ] >> ]

(* Every recorded packet holds what the model's parser reads from it, apart from this module *)
CapturesHoldValues ==
    /\ DecodePacket(AddOrderNoMpidAttributionMessageCapture).value = AddOrderNoMpidAttributionMessageCaptureHolds
    /\ DecodePacket(AddOrderWithMpidAttributionMessageCapture).value = AddOrderWithMpidAttributionMessageCaptureHolds
    /\ DecodePacket(CrossTradeMessageCapture).value = CrossTradeMessageCaptureHolds
    /\ DecodePacket(LuldAuctionCollarMessageCapture).value = LuldAuctionCollarMessageCaptureHolds
    /\ DecodePacket(MarketParticipantPositionMessageCapture).value = MarketParticipantPositionMessageCaptureHolds
    /\ DecodePacket(MwcbDeclineLevelMessageCapture).value = MwcbDeclineLevelMessageCaptureHolds
    /\ DecodePacket(NetOrderImbalanceIndicatorMessageCapture).value = NetOrderImbalanceIndicatorMessageCaptureHolds
    /\ DecodePacket(NonCrossTradeMessageCapture).value = NonCrossTradeMessageCaptureHolds
    /\ DecodePacket(OrderCancelMessageCapture).value = OrderCancelMessageCaptureHolds
    /\ DecodePacket(OrderDeleteMessageCapture).value = OrderDeleteMessageCaptureHolds
    /\ DecodePacket(OrderExecutedMessageCapture).value = OrderExecutedMessageCaptureHolds
    /\ DecodePacket(OrderExecutedWithPriceMessageCapture).value = OrderExecutedWithPriceMessageCaptureHolds
    /\ DecodePacket(OrderReplaceMessageCapture).value = OrderReplaceMessageCaptureHolds
    /\ DecodePacket(RegShoShortSalePriceTestRestrictedIndicatorMessageCapture).value = RegShoShortSalePriceTestRestrictedIndicatorMessageCaptureHolds
    /\ DecodePacket(StockDirectoryMessageCapture).value = StockDirectoryMessageCaptureHolds
    /\ DecodePacket(StockTradingActionMessageCapture).value = StockTradingActionMessageCaptureHolds
    /\ DecodePacket(SystemEventMessageCapture).value = SystemEventMessageCaptureHolds

=============================================================================

--------- MODULE NsmEquities_TotalView_Itch_v5_0_2026_Udp_Captures ---------
(***************************************************************************)
(* Recorded National Association of Securities Dealers Automated           *)
(* Quotations (Nasdaq) TotalView Itch v5.0.2026 packets, as the bytes they *)
(* were captured as. Each one decodes, consumes the whole packet, encodes  *)
(* back to exactly the bytes it was read from, and holds the values        *)
(* another reader of the same model takes from those bytes.                *)
(***************************************************************************)
EXTENDS NsmEquities_TotalView_Itch_v5_0_2026_Udp

AddOrderNoMpidAttributionMessageCapture ==
    << 83, 48, 54, 49, 50, 50, 54, 32, 32, 32, 0, 0, 0, 0, 0, 0,
       0, 1, 0, 1, 0, 36, 65, 36, 52, 0, 0, 13, 24, 194, 232, 255,
       8, 0, 0, 0, 0, 0, 0, 0, 3, 66, 0, 0, 0, 100, 81, 73,
       68, 32, 32, 32, 32, 32, 0, 2, 58, 80 >>

AddOrderWithMpidAttributionMessageCapture ==
    << 83, 48, 54, 49, 50, 50, 54, 32, 32, 32, 0, 0, 0, 0, 0, 0,
       0, 2, 0, 1, 0, 40, 70, 13, 6, 0, 0, 13, 24, 205, 4, 109,
       119, 0, 0, 0, 0, 0, 0, 141, 174, 66, 0, 0, 0, 100, 68, 89,
       78, 70, 32, 32, 32, 32, 0, 8, 156, 176, 79, 80, 84, 71 >>

CrossTradeMessageCapture ==
    << 83, 48, 54, 49, 50, 50, 54, 32, 32, 32, 0, 0, 0, 0, 0, 0,
       0, 15, 0, 1, 0, 40, 81, 49, 77, 0, 2, 29, 119, 182, 139, 78,
       214, 0, 0, 0, 0, 0, 0, 0, 34, 88, 88, 73, 73, 32, 32, 32,
       32, 0, 0, 246, 24, 0, 0, 0, 0, 0, 10, 65, 234, 72 >>

LuldAuctionCollarMessageCapture ==
    << 83, 48, 54, 49, 50, 50, 54, 32, 32, 32, 0, 0, 0, 0, 0, 0,
       0, 16, 0, 1, 0, 35, 74, 0, 234, 0, 0, 29, 49, 221, 29, 233,
       168, 65, 69, 82, 84, 32, 32, 32, 32, 0, 0, 206, 64, 0, 0, 245,
       80, 0, 0, 167, 48, 0, 0, 0, 0 >>

MarketParticipantPositionMessageCapture ==
    << 83, 48, 54, 49, 50, 50, 54, 32, 32, 32, 0, 0, 0, 0, 0, 0,
       0, 3, 0, 1, 0, 26, 76, 24, 231, 0, 0, 10, 25, 6, 71, 16,
       182, 66, 75, 67, 77, 75, 66, 87, 66, 32, 32, 32, 32, 89, 78, 65 >>

NetOrderImbalanceIndicatorMessageCapture ==
    << 83, 48, 54, 49, 50, 50, 54, 32, 32, 32, 0, 0, 0, 0, 0, 0,
       0, 17, 0, 1, 0, 50, 73, 0, 234, 0, 0, 29, 50, 24, 181, 21,
       241, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0,
       0, 79, 65, 69, 82, 84, 32, 32, 32, 32, 0, 0, 0, 0, 0, 0,
       0, 0, 0, 0, 0, 0, 72, 32 >>

NonCrossTradeMessageCapture ==
    << 83, 48, 54, 49, 50, 50, 54, 32, 32, 32, 0, 0, 0, 0, 0, 0,
       0, 4, 0, 1, 0, 44, 80, 3, 39, 0, 2, 13, 24, 196, 130, 199,
       169, 0, 0, 0, 0, 0, 0, 0, 0, 66, 0, 0, 0, 1, 65, 83,
       77, 76, 32, 32, 32, 32, 1, 27, 21, 236, 0, 0, 0, 0, 0, 0,
       100, 4 >>

OrderCancelMessageCapture ==
    << 83, 48, 54, 49, 50, 50, 54, 32, 32, 32, 0, 0, 0, 0, 0, 0,
       0, 5, 0, 1, 0, 23, 88, 22, 213, 0, 0, 13, 24, 195, 187, 3,
       147, 0, 0, 0, 0, 0, 0, 5, 198, 0, 0, 3, 62 >>

OrderDeleteMessageCapture ==
    << 83, 48, 54, 49, 50, 50, 54, 32, 32, 32, 0, 0, 0, 0, 0, 0,
       0, 6, 0, 1, 0, 19, 68, 28, 100, 0, 0, 13, 24, 194, 245, 249,
       58, 0, 0, 0, 0, 0, 0, 0, 175 >>

OrderExecutedMessageCapture ==
    << 83, 48, 54, 49, 50, 50, 54, 32, 32, 32, 0, 0, 0, 0, 0, 0,
       0, 7, 0, 1, 0, 31, 69, 22, 243, 0, 2, 13, 24, 195, 154, 226,
       210, 0, 0, 0, 0, 0, 0, 8, 154, 0, 0, 13, 172, 0, 0, 0,
       0, 0, 0, 99, 253 >>

OrderExecutedWithPriceMessageCapture ==
    << 83, 48, 54, 49, 50, 50, 54, 32, 32, 32, 0, 0, 0, 0, 0, 0,
       0, 18, 0, 1, 0, 36, 67, 49, 77, 0, 1, 29, 119, 182, 139, 78,
       214, 0, 0, 0, 0, 3, 154, 213, 16, 0, 0, 0, 29, 0, 0, 0,
       0, 0, 10, 65, 233, 78, 0, 0, 246, 24 >>

OrderReplaceMessageCapture ==
    << 83, 48, 54, 49, 50, 50, 54, 32, 32, 32, 0, 0, 0, 0, 0, 0,
       0, 8, 0, 1, 0, 35, 85, 44, 36, 0, 0, 13, 24, 195, 127, 122,
       216, 0, 0, 0, 0, 0, 0, 0, 124, 0, 0, 0, 0, 0, 0, 5,
       36, 0, 0, 0, 100, 0, 11, 147, 172 >>

RegShoShortSalePriceTestRestrictedIndicatorMessageCapture ==
    << 83, 48, 54, 49, 50, 50, 54, 32, 32, 32, 0, 0, 0, 0, 0, 0,
       0, 9, 0, 1, 0, 20, 89, 0, 1, 0, 0, 10, 23, 196, 116, 250,
       42, 65, 32, 32, 32, 32, 32, 32, 32, 48 >>

StockDirectoryMessageCapture ==
    << 83, 48, 54, 49, 50, 50, 54, 32, 32, 32, 0, 0, 0, 0, 0, 0,
       0, 14, 0, 1, 0, 39, 82, 0, 25, 0, 0, 10, 23, 196, 105, 239,
       177, 65, 65, 76, 32, 32, 32, 32, 32, 81, 78, 0, 0, 0, 100, 78,
       67, 90, 32, 80, 78, 78, 49, 78, 0, 0, 0, 0, 78 >>

StockTradingActionMessageCapture ==
    << 83, 48, 54, 49, 50, 50, 54, 32, 32, 32, 0, 0, 0, 0, 0, 0,
       0, 11, 0, 1, 0, 25, 72, 0, 1, 0, 0, 10, 23, 196, 116, 95,
       232, 65, 32, 32, 32, 32, 32, 32, 32, 84, 32, 32, 32, 32, 32 >>

SystemEventMessageCapture ==
    << 83, 48, 54, 49, 50, 50, 54, 32, 32, 32, 0, 0, 0, 0, 0, 0,
       0, 12, 0, 1, 0, 12, 83, 0, 0, 0, 0, 9, 231, 254, 83, 113,
       2, 79 >>

Captures == { AddOrderNoMpidAttributionMessageCapture, AddOrderWithMpidAttributionMessageCapture, CrossTradeMessageCapture, LuldAuctionCollarMessageCapture, MarketParticipantPositionMessageCapture, NetOrderImbalanceIndicatorMessageCapture, NonCrossTradeMessageCapture, OrderCancelMessageCapture, OrderDeleteMessageCapture, OrderExecutedMessageCapture, OrderExecutedWithPriceMessageCapture, OrderReplaceMessageCapture, RegShoShortSalePriceTestRestrictedIndicatorMessageCapture, StockDirectoryMessageCapture, StockTradingActionMessageCapture, SystemEventMessageCapture }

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
    [ session |-> <<83, 48, 54, 49, 50, 50, 54, 32, 32, 32>>,
      sequenceNumber |-> <<0, 0, 0, 0, 0, 0, 0, 1>>,
      message |-> << [ payload |-> [ tag |-> 65,
                                     body |-> [ stockLocate |-> <<36, 52>>,
                                                trackingNumber |-> <<0, 0>>,
                                                timestamp |-> <<13, 24, 194, 232, 255, 8>>,
                                                orderReferenceNumber |-> <<0, 0, 0, 0, 0, 0, 0, 3>>,
                                                buySellIndicator |-> <<66>>,
                                                shares |-> <<0, 0, 0, 100>>,
                                                stock |-> <<81, 73, 68, 32, 32, 32, 32, 32>>,
                                                price |-> <<0, 2, 58, 80>> ] ] ] >> ]

AddOrderWithMpidAttributionMessageCaptureHolds ==
    [ session |-> <<83, 48, 54, 49, 50, 50, 54, 32, 32, 32>>,
      sequenceNumber |-> <<0, 0, 0, 0, 0, 0, 0, 2>>,
      message |-> << [ payload |-> [ tag |-> 70,
                                     body |-> [ stockLocate |-> <<13, 6>>,
                                                trackingNumber |-> <<0, 0>>,
                                                timestamp |-> <<13, 24, 205, 4, 109, 119>>,
                                                orderReferenceNumber |-> <<0, 0, 0, 0, 0, 0, 141, 174>>,
                                                buySellIndicator |-> <<66>>,
                                                shares |-> <<0, 0, 0, 100>>,
                                                stock |-> <<68, 89, 78, 70, 32, 32, 32, 32>>,
                                                price |-> <<0, 8, 156, 176>>,
                                                attribution |-> <<79, 80, 84, 71>> ] ] ] >> ]

CrossTradeMessageCaptureHolds ==
    [ session |-> <<83, 48, 54, 49, 50, 50, 54, 32, 32, 32>>,
      sequenceNumber |-> <<0, 0, 0, 0, 0, 0, 0, 15>>,
      message |-> << [ payload |-> [ tag |-> 81,
                                     body |-> [ stockLocate |-> <<49, 77>>,
                                                trackingNumber |-> <<0, 2>>,
                                                timestamp |-> <<29, 119, 182, 139, 78, 214>>,
                                                crossShares |-> <<0, 0, 0, 0, 0, 0, 0, 34>>,
                                                stock |-> <<88, 88, 73, 73, 32, 32, 32, 32>>,
                                                crossPrice |-> <<0, 0, 246, 24>>,
                                                matchNumber |-> <<0, 0, 0, 0, 0, 10, 65, 234>>,
                                                crossType |-> <<72>> ] ] ] >> ]

LuldAuctionCollarMessageCaptureHolds ==
    [ session |-> <<83, 48, 54, 49, 50, 50, 54, 32, 32, 32>>,
      sequenceNumber |-> <<0, 0, 0, 0, 0, 0, 0, 16>>,
      message |-> << [ payload |-> [ tag |-> 74,
                                     body |-> [ stockLocate |-> <<0, 234>>,
                                                trackingNumber |-> <<0, 0>>,
                                                timestamp |-> <<29, 49, 221, 29, 233, 168>>,
                                                stock |-> <<65, 69, 82, 84, 32, 32, 32, 32>>,
                                                auctionCollarReferencePrice |-> <<0, 0, 206, 64>>,
                                                upperAuctionCollarPrice |-> <<0, 0, 245, 80>>,
                                                lowerAuctionCollarPrice |-> <<0, 0, 167, 48>>,
                                                auctionCollarExtension |-> <<0, 0, 0, 0>> ] ] ] >> ]

MarketParticipantPositionMessageCaptureHolds ==
    [ session |-> <<83, 48, 54, 49, 50, 50, 54, 32, 32, 32>>,
      sequenceNumber |-> <<0, 0, 0, 0, 0, 0, 0, 3>>,
      message |-> << [ payload |-> [ tag |-> 76,
                                     body |-> [ stockLocate |-> <<24, 231>>,
                                                trackingNumber |-> <<0, 0>>,
                                                timestamp |-> <<10, 25, 6, 71, 16, 182>>,
                                                mpid |-> <<66, 75, 67, 77>>,
                                                stock |-> <<75, 66, 87, 66, 32, 32, 32, 32>>,
                                                primaryMarketMaker |-> <<89>>,
                                                marketMakerMode |-> <<78>>,
                                                marketParticipantState |-> <<65>> ] ] ] >> ]

NetOrderImbalanceIndicatorMessageCaptureHolds ==
    [ session |-> <<83, 48, 54, 49, 50, 50, 54, 32, 32, 32>>,
      sequenceNumber |-> <<0, 0, 0, 0, 0, 0, 0, 17>>,
      message |-> << [ payload |-> [ tag |-> 73,
                                     body |-> [ stockLocate |-> <<0, 234>>,
                                                trackingNumber |-> <<0, 0>>,
                                                timestamp |-> <<29, 50, 24, 181, 21, 241>>,
                                                pairedShares |-> <<0, 0, 0, 0, 0, 0, 0, 0>>,
                                                imbalanceShares |-> <<0, 0, 0, 0, 0, 0, 0, 0>>,
                                                imbalanceDirection |-> <<79>>,
                                                stock |-> <<65, 69, 82, 84, 32, 32, 32, 32>>,
                                                farPrice |-> <<0, 0, 0, 0>>,
                                                nearPrice |-> <<0, 0, 0, 0>>,
                                                currentReferencePrice |-> <<0, 0, 0, 0>>,
                                                crossType |-> <<72>>,
                                                priceVariationIndicator |-> <<32>> ] ] ] >> ]

NonCrossTradeMessageCaptureHolds ==
    [ session |-> <<83, 48, 54, 49, 50, 50, 54, 32, 32, 32>>,
      sequenceNumber |-> <<0, 0, 0, 0, 0, 0, 0, 4>>,
      message |-> << [ payload |-> [ tag |-> 80,
                                     body |-> [ stockLocate |-> <<3, 39>>,
                                                trackingNumber |-> <<0, 2>>,
                                                timestamp |-> <<13, 24, 196, 130, 199, 169>>,
                                                orderReferenceNumber |-> <<0, 0, 0, 0, 0, 0, 0, 0>>,
                                                buySellIndicator |-> <<66>>,
                                                shares |-> <<0, 0, 0, 1>>,
                                                stock |-> <<65, 83, 77, 76, 32, 32, 32, 32>>,
                                                price |-> <<1, 27, 21, 236>>,
                                                matchNumber |-> <<0, 0, 0, 0, 0, 0, 100, 4>> ] ] ] >> ]

OrderCancelMessageCaptureHolds ==
    [ session |-> <<83, 48, 54, 49, 50, 50, 54, 32, 32, 32>>,
      sequenceNumber |-> <<0, 0, 0, 0, 0, 0, 0, 5>>,
      message |-> << [ payload |-> [ tag |-> 88,
                                     body |-> [ stockLocate |-> <<22, 213>>,
                                                trackingNumber |-> <<0, 0>>,
                                                timestamp |-> <<13, 24, 195, 187, 3, 147>>,
                                                orderReferenceNumber |-> <<0, 0, 0, 0, 0, 0, 5, 198>>,
                                                cancelledShares |-> <<0, 0, 3, 62>> ] ] ] >> ]

OrderDeleteMessageCaptureHolds ==
    [ session |-> <<83, 48, 54, 49, 50, 50, 54, 32, 32, 32>>,
      sequenceNumber |-> <<0, 0, 0, 0, 0, 0, 0, 6>>,
      message |-> << [ payload |-> [ tag |-> 68,
                                     body |-> [ stockLocate |-> <<28, 100>>,
                                                trackingNumber |-> <<0, 0>>,
                                                timestamp |-> <<13, 24, 194, 245, 249, 58>>,
                                                orderReferenceNumber |-> <<0, 0, 0, 0, 0, 0, 0, 175>> ] ] ] >> ]

OrderExecutedMessageCaptureHolds ==
    [ session |-> <<83, 48, 54, 49, 50, 50, 54, 32, 32, 32>>,
      sequenceNumber |-> <<0, 0, 0, 0, 0, 0, 0, 7>>,
      message |-> << [ payload |-> [ tag |-> 69,
                                     body |-> [ stockLocate |-> <<22, 243>>,
                                                trackingNumber |-> <<0, 2>>,
                                                timestamp |-> <<13, 24, 195, 154, 226, 210>>,
                                                orderReferenceNumber |-> <<0, 0, 0, 0, 0, 0, 8, 154>>,
                                                executedShares |-> <<0, 0, 13, 172>>,
                                                matchNumber |-> <<0, 0, 0, 0, 0, 0, 99, 253>> ] ] ] >> ]

OrderExecutedWithPriceMessageCaptureHolds ==
    [ session |-> <<83, 48, 54, 49, 50, 50, 54, 32, 32, 32>>,
      sequenceNumber |-> <<0, 0, 0, 0, 0, 0, 0, 18>>,
      message |-> << [ payload |-> [ tag |-> 67,
                                     body |-> [ stockLocate |-> <<49, 77>>,
                                                trackingNumber |-> <<0, 1>>,
                                                timestamp |-> <<29, 119, 182, 139, 78, 214>>,
                                                orderReferenceNumber |-> <<0, 0, 0, 0, 3, 154, 213, 16>>,
                                                executedShares |-> <<0, 0, 0, 29>>,
                                                matchNumber |-> <<0, 0, 0, 0, 0, 10, 65, 233>>,
                                                printable |-> <<78>>,
                                                executionPrice |-> <<0, 0, 246, 24>> ] ] ] >> ]

OrderReplaceMessageCaptureHolds ==
    [ session |-> <<83, 48, 54, 49, 50, 50, 54, 32, 32, 32>>,
      sequenceNumber |-> <<0, 0, 0, 0, 0, 0, 0, 8>>,
      message |-> << [ payload |-> [ tag |-> 85,
                                     body |-> [ stockLocate |-> <<44, 36>>,
                                                trackingNumber |-> <<0, 0>>,
                                                timestamp |-> <<13, 24, 195, 127, 122, 216>>,
                                                originalOrderReferenceNumber |-> <<0, 0, 0, 0, 0, 0, 0, 124>>,
                                                newOrderReferenceNumber |-> <<0, 0, 0, 0, 0, 0, 5, 36>>,
                                                shares |-> <<0, 0, 0, 100>>,
                                                price |-> <<0, 11, 147, 172>> ] ] ] >> ]

RegShoShortSalePriceTestRestrictedIndicatorMessageCaptureHolds ==
    [ session |-> <<83, 48, 54, 49, 50, 50, 54, 32, 32, 32>>,
      sequenceNumber |-> <<0, 0, 0, 0, 0, 0, 0, 9>>,
      message |-> << [ payload |-> [ tag |-> 89,
                                     body |-> [ locateCode |-> <<0, 1>>,
                                                trackingNumber |-> <<0, 0>>,
                                                timestamp |-> <<10, 23, 196, 116, 250, 42>>,
                                                stock |-> <<65, 32, 32, 32, 32, 32, 32, 32>>,
                                                regShoAction |-> <<48>> ] ] ] >> ]

StockDirectoryMessageCaptureHolds ==
    [ session |-> <<83, 48, 54, 49, 50, 50, 54, 32, 32, 32>>,
      sequenceNumber |-> <<0, 0, 0, 0, 0, 0, 0, 14>>,
      message |-> << [ payload |-> [ tag |-> 82,
                                     body |-> [ stockLocate |-> <<0, 25>>,
                                                trackingNumber |-> <<0, 0>>,
                                                timestamp |-> <<10, 23, 196, 105, 239, 177>>,
                                                stock |-> <<65, 65, 76, 32, 32, 32, 32, 32>>,
                                                marketCategory |-> <<81>>,
                                                financialStatusIndicator |-> <<78>>,
                                                roundLotSize |-> <<0, 0, 0, 100>>,
                                                roundLotsOnly |-> <<78>>,
                                                issueClassification |-> <<67>>,
                                                issueSubType |-> <<90, 32>>,
                                                authenticity |-> <<80>>,
                                                shortSaleThresholdIndicator |-> <<78>>,
                                                ipoFlag |-> <<78>>,
                                                luldReferencePriceTier |-> <<49>>,
                                                etpFlag |-> <<78>>,
                                                etpLeverageFactor |-> <<0, 0, 0, 0>>,
                                                inverseIndicator |-> <<78>> ] ] ] >> ]

StockTradingActionMessageCaptureHolds ==
    [ session |-> <<83, 48, 54, 49, 50, 50, 54, 32, 32, 32>>,
      sequenceNumber |-> <<0, 0, 0, 0, 0, 0, 0, 11>>,
      message |-> << [ payload |-> [ tag |-> 72,
                                     body |-> [ stockLocate |-> <<0, 1>>,
                                                trackingNumber |-> <<0, 0>>,
                                                timestamp |-> <<10, 23, 196, 116, 95, 232>>,
                                                stock |-> <<65, 32, 32, 32, 32, 32, 32, 32>>,
                                                tradingState |-> <<84>>,
                                                reserved |-> <<32>>,
                                                reasonCode |-> <<32, 32, 32, 32>> ] ] ] >> ]

SystemEventMessageCaptureHolds ==
    [ session |-> <<83, 48, 54, 49, 50, 50, 54, 32, 32, 32>>,
      sequenceNumber |-> <<0, 0, 0, 0, 0, 0, 0, 12>>,
      message |-> << [ payload |-> [ tag |-> 83,
                                     body |-> [ stockLocate |-> <<0, 0>>,
                                                trackingNumber |-> <<0, 0>>,
                                                timestamp |-> <<9, 231, 254, 83, 113, 2>>,
                                                eventCode |-> <<79>> ] ] ] >> ]

(* Every recorded packet holds what the model's parser reads from it, apart from this module *)
CapturesHoldValues ==
    /\ DecodePacket(AddOrderNoMpidAttributionMessageCapture).value = AddOrderNoMpidAttributionMessageCaptureHolds
    /\ DecodePacket(AddOrderWithMpidAttributionMessageCapture).value = AddOrderWithMpidAttributionMessageCaptureHolds
    /\ DecodePacket(CrossTradeMessageCapture).value = CrossTradeMessageCaptureHolds
    /\ DecodePacket(LuldAuctionCollarMessageCapture).value = LuldAuctionCollarMessageCaptureHolds
    /\ DecodePacket(MarketParticipantPositionMessageCapture).value = MarketParticipantPositionMessageCaptureHolds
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

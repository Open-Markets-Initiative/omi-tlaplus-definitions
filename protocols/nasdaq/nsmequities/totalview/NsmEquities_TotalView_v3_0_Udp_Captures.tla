-------------- MODULE NsmEquities_TotalView_v3_0_Udp_Captures --------------
(***************************************************************************)
(* Recorded National Association of Securities Dealers Automated           *)
(* Quotations (Nasdaq) TotalView Itch v3.0 packets, as the bytes they were *)
(* captured as. Each one decodes, consumes the whole packet, encodes back  *)
(* to exactly the bytes it was read from, and holds the values another     *)
(* reader of the same model takes from those bytes.                        *)
(***************************************************************************)
EXTENDS NsmEquities_TotalView_v3_0_Udp

AddOrderMessageCapture ==
    << 83, 48, 57, 50, 57, 48, 56, 118, 51, 0, 177, 10, 3, 0, 1, 0,
       33, 0, 65, 32, 32, 32, 32, 32, 53, 55, 54, 55, 83, 32, 32, 49,
       48, 48, 48, 80, 80, 32, 32, 32, 32, 32, 32, 32, 32, 32, 55, 56,
       48, 48, 48 >>

AddOrderWithMpidMessageCapture ==
    << 83, 48, 57, 50, 57, 48, 56, 118, 51, 0, 50, 11, 3, 0, 1, 0,
       37, 0, 70, 32, 32, 32, 32, 49, 51, 49, 56, 55, 83, 32, 32, 49,
       48, 48, 48, 65, 67, 72, 32, 32, 32, 32, 32, 32, 32, 49, 53, 57,
       57, 48, 48, 66, 79, 79, 75 >>

BrokenTradeMessageCapture ==
    << 83, 48, 57, 50, 57, 48, 56, 118, 51, 0, 88, 233, 8, 0, 1, 0,
       10, 0, 66, 32, 32, 32, 32, 32, 32, 54, 57, 52 >>

CrossTradeMessageCapture ==
    << 83, 48, 57, 50, 57, 48, 56, 118, 51, 0, 205, 177, 15, 0, 1, 0,
       36, 0, 81, 32, 32, 32, 32, 32, 32, 32, 32, 48, 76, 70, 85, 83,
       32, 32, 32, 32, 32, 32, 32, 48, 48, 48, 48, 48, 32, 32, 32, 32,
       49, 48, 51, 49, 48, 72 >>

MarketParticipantPositionMessageCapture ==
    << 83, 48, 57, 50, 57, 48, 56, 118, 51, 0, 243, 85, 0, 0, 1, 0,
       14, 0, 76, 65, 66, 76, 69, 65, 65, 80, 76, 32, 32, 89, 78, 65 >>

MillisecondsMessageCapture ==
    << 83, 48, 57, 50, 57, 48, 56, 118, 51, 0, 1, 0, 0, 0, 1, 0,
       4, 0, 77, 52, 56, 48 >>

NetOrderImbalanceIndicatorMessageCapture ==
    << 83, 48, 57, 50, 57, 48, 56, 118, 51, 0, 133, 1, 14, 0, 1, 0,
       58, 0, 73, 32, 32, 32, 32, 32, 32, 32, 32, 48, 32, 32, 32, 32,
       32, 32, 32, 32, 48, 79, 76, 70, 85, 83, 32, 32, 32, 32, 32, 32,
       32, 48, 48, 48, 48, 48, 32, 32, 32, 32, 32, 48, 48, 48, 48, 48,
       32, 32, 32, 32, 32, 48, 48, 48, 48, 48, 72, 32 >>

OrderCancelMessageCapture ==
    << 83, 48, 57, 50, 57, 48, 56, 118, 51, 0, 113, 11, 3, 0, 1, 0,
       16, 0, 88, 32, 32, 32, 32, 32, 53, 57, 54, 55, 32, 32, 32, 50,
       48, 48 >>

OrderDeleteMessageCapture ==
    << 83, 48, 57, 50, 57, 48, 56, 118, 51, 0, 50, 11, 3, 0, 1, 0,
       10, 0, 68, 32, 32, 32, 32, 49, 50, 52, 55, 52 >>

OrderExecutedMessageCapture ==
    << 83, 48, 57, 50, 57, 48, 56, 118, 51, 0, 113, 11, 3, 0, 1, 0,
       25, 0, 69, 32, 32, 32, 32, 49, 56, 54, 48, 49, 32, 32, 32, 49,
       48, 48, 32, 32, 32, 32, 32, 32, 32, 32, 49 >>

OrderExecutedWithPriceMessageCapture ==
    << 83, 48, 57, 50, 57, 48, 56, 118, 51, 0, 156, 227, 103, 0, 1, 0,
       36, 0, 67, 32, 32, 49, 53, 55, 51, 50, 52, 56, 32, 32, 32, 32,
       55, 53, 32, 32, 32, 32, 55, 56, 53, 49, 48, 78, 32, 32, 32, 32,
       32, 52, 54, 53, 48, 48 >>

SecondsMessageCapture ==
    << 83, 48, 57, 50, 57, 48, 56, 118, 51, 0, 1, 0, 0, 0, 1, 0,
       6, 0, 84, 50, 50, 52, 56, 55 >>

StockDirectoryMessageCapture ==
    << 83, 48, 57, 50, 57, 48, 56, 118, 51, 0, 1, 0, 0, 0, 1, 0,
       16, 0, 82, 65, 32, 32, 32, 32, 32, 84, 32, 32, 32, 32, 49, 48,
       48, 78 >>

StockTradingActionMessageCapture ==
    << 83, 48, 57, 50, 57, 48, 56, 118, 51, 0, 1, 0, 0, 0, 1, 0,
       13, 0, 72, 65, 32, 32, 32, 32, 32, 84, 32, 32, 32, 32, 32 >>

SystemEventMessageCapture ==
    << 83, 48, 57, 50, 57, 48, 56, 118, 51, 0, 1, 0, 0, 0, 1, 0,
       2, 0, 83, 79 >>

TradeMessageCapture ==
    << 83, 48, 57, 50, 57, 48, 56, 118, 51, 0, 138, 14, 3, 0, 1, 0,
       42, 0, 80, 32, 32, 32, 32, 51, 48, 48, 50, 52, 66, 32, 32, 32,
       32, 49, 48, 65, 65, 80, 76, 32, 32, 32, 32, 32, 49, 50, 49, 52,
       51, 48, 48, 32, 32, 32, 32, 32, 32, 32, 32, 51 >>

Captures == { AddOrderMessageCapture, AddOrderWithMpidMessageCapture, BrokenTradeMessageCapture, CrossTradeMessageCapture, MarketParticipantPositionMessageCapture, MillisecondsMessageCapture, NetOrderImbalanceIndicatorMessageCapture, OrderCancelMessageCapture, OrderDeleteMessageCapture, OrderExecutedMessageCapture, OrderExecutedWithPriceMessageCapture, SecondsMessageCapture, StockDirectoryMessageCapture, StockTradingActionMessageCapture, SystemEventMessageCapture, TradeMessageCapture }

(* Every recorded packet reads, reads whole, and writes back unchanged *)
CapturesRoundTrip ==
    \A bytes \in Captures :
        LET read == DecodePacket(bytes)
        IN  /\ read.ok
            /\ read.rest = << >>
            /\ EncodePacket(read.value) = bytes

(* Every recorded packet is bytes *)
CapturesAreBytes == \A bytes \in Captures : \A i \in 1 .. Len(bytes) : bytes[i] \in Byte

AddOrderMessageCaptureHolds ==
    [ session |-> <<83, 48, 57, 50, 57, 48, 56, 118, 51, 0>>,
      sequenceNumber |-> <<177, 10, 3, 0>>,
      message |-> << [ messageBody |-> [ tag |-> 33,
                                         body |-> [ payload |-> [ tag |-> 65,
                                                                  body |-> [ orderReferenceNumber |-> <<32, 32, 32, 32, 32, 53, 55, 54, 55>>,
                                                                             side |-> <<83>>,
                                                                             shares |-> <<32, 32, 49, 48, 48, 48>>,
                                                                             stock |-> <<80, 80, 32, 32, 32, 32>>,
                                                                             price |-> <<32, 32, 32, 32, 32, 55, 56, 48, 48, 48>> ] ] ] ] ] >> ]

AddOrderWithMpidMessageCaptureHolds ==
    [ session |-> <<83, 48, 57, 50, 57, 48, 56, 118, 51, 0>>,
      sequenceNumber |-> <<50, 11, 3, 0>>,
      message |-> << [ messageBody |-> [ tag |-> 37,
                                         body |-> [ payload |-> [ tag |-> 70,
                                                                  body |-> [ orderReferenceNumber |-> <<32, 32, 32, 32, 49, 51, 49, 56, 55>>,
                                                                             side |-> <<83>>,
                                                                             shares |-> <<32, 32, 49, 48, 48, 48>>,
                                                                             stock |-> <<65, 67, 72, 32, 32, 32>>,
                                                                             price |-> <<32, 32, 32, 32, 49, 53, 57, 57, 48, 48>>,
                                                                             attribution |-> <<66, 79, 79, 75>> ] ] ] ] ] >> ]

BrokenTradeMessageCaptureHolds ==
    [ session |-> <<83, 48, 57, 50, 57, 48, 56, 118, 51, 0>>,
      sequenceNumber |-> <<88, 233, 8, 0>>,
      message |-> << [ messageBody |-> [ tag |-> 10,
                                         body |-> [ payload |-> [ tag |-> 66, body |-> [ matchNumber |-> <<32, 32, 32, 32, 32, 32, 54, 57, 52>> ] ] ] ] ] >> ]

CrossTradeMessageCaptureHolds ==
    [ session |-> <<83, 48, 57, 50, 57, 48, 56, 118, 51, 0>>,
      sequenceNumber |-> <<205, 177, 15, 0>>,
      message |-> << [ messageBody |-> [ tag |-> 36,
                                         body |-> [ payload |-> [ tag |-> 81,
                                                                  body |-> [ crossShares |-> <<32, 32, 32, 32, 32, 32, 32, 32, 48>>,
                                                                             stock |-> <<76, 70, 85, 83, 32, 32>>,
                                                                             crossPrice |-> <<32, 32, 32, 32, 32, 48, 48, 48, 48, 48>>,
                                                                             matchNumber |-> <<32, 32, 32, 32, 49, 48, 51, 49, 48>>,
                                                                             crossType |-> <<72>> ] ] ] ] ] >> ]

MarketParticipantPositionMessageCaptureHolds ==
    [ session |-> <<83, 48, 57, 50, 57, 48, 56, 118, 51, 0>>,
      sequenceNumber |-> <<243, 85, 0, 0>>,
      message |-> << [ messageBody |-> [ tag |-> 14,
                                         body |-> [ payload |-> [ tag |-> 76,
                                                                  body |-> [ mpid |-> <<65, 66, 76, 69>>,
                                                                             stock |-> <<65, 65, 80, 76, 32, 32>>,
                                                                             primaryMarketMaker |-> <<89>>,
                                                                             marketMakerMode |-> <<78>>,
                                                                             marketParticipantState |-> <<65>> ] ] ] ] ] >> ]

MillisecondsMessageCaptureHolds ==
    [ session |-> <<83, 48, 57, 50, 57, 48, 56, 118, 51, 0>>,
      sequenceNumber |-> <<1, 0, 0, 0>>,
      message |-> << [ messageBody |-> [ tag |-> 4,
                                         body |-> [ payload |-> [ tag |-> 77, body |-> [ millisecond |-> <<52, 56, 48>> ] ] ] ] ] >> ]

NetOrderImbalanceIndicatorMessageCaptureHolds ==
    [ session |-> <<83, 48, 57, 50, 57, 48, 56, 118, 51, 0>>,
      sequenceNumber |-> <<133, 1, 14, 0>>,
      message |-> << [ messageBody |-> [ tag |-> 58,
                                         body |-> [ payload |-> [ tag |-> 73,
                                                                  body |-> [ pairedShares |-> <<32, 32, 32, 32, 32, 32, 32, 32, 48>>,
                                                                             imbalanceShares |-> <<32, 32, 32, 32, 32, 32, 32, 32, 48>>,
                                                                             imbalanceDirection |-> <<79>>,
                                                                             stock |-> <<76, 70, 85, 83, 32, 32>>,
                                                                             farPrice |-> <<32, 32, 32, 32, 32, 48, 48, 48, 48, 48>>,
                                                                             nearPrice |-> <<32, 32, 32, 32, 32, 48, 48, 48, 48, 48>>,
                                                                             currentReferencePrice |-> <<32, 32, 32, 32, 32, 48, 48, 48, 48, 48>>,
                                                                             crossType |-> <<72>>,
                                                                             priceVariationIndicator |-> <<32>> ] ] ] ] ] >> ]

OrderCancelMessageCaptureHolds ==
    [ session |-> <<83, 48, 57, 50, 57, 48, 56, 118, 51, 0>>,
      sequenceNumber |-> <<113, 11, 3, 0>>,
      message |-> << [ messageBody |-> [ tag |-> 16,
                                         body |-> [ payload |-> [ tag |-> 88,
                                                                  body |-> [ orderReferenceNumber |-> <<32, 32, 32, 32, 32, 53, 57, 54, 55>>,
                                                                             canceledShares |-> <<32, 32, 32, 50, 48, 48>> ] ] ] ] ] >> ]

OrderDeleteMessageCaptureHolds ==
    [ session |-> <<83, 48, 57, 50, 57, 48, 56, 118, 51, 0>>,
      sequenceNumber |-> <<50, 11, 3, 0>>,
      message |-> << [ messageBody |-> [ tag |-> 10,
                                         body |-> [ payload |-> [ tag |-> 68, body |-> [ orderReferenceNumber |-> <<32, 32, 32, 32, 49, 50, 52, 55, 52>> ] ] ] ] ] >> ]

OrderExecutedMessageCaptureHolds ==
    [ session |-> <<83, 48, 57, 50, 57, 48, 56, 118, 51, 0>>,
      sequenceNumber |-> <<113, 11, 3, 0>>,
      message |-> << [ messageBody |-> [ tag |-> 25,
                                         body |-> [ payload |-> [ tag |-> 69,
                                                                  body |-> [ orderReferenceNumber |-> <<32, 32, 32, 32, 49, 56, 54, 48, 49>>,
                                                                             executedShares |-> <<32, 32, 32, 49, 48, 48>>,
                                                                             matchNumber |-> <<32, 32, 32, 32, 32, 32, 32, 32, 49>> ] ] ] ] ] >> ]

OrderExecutedWithPriceMessageCaptureHolds ==
    [ session |-> <<83, 48, 57, 50, 57, 48, 56, 118, 51, 0>>,
      sequenceNumber |-> <<156, 227, 103, 0>>,
      message |-> << [ messageBody |-> [ tag |-> 36,
                                         body |-> [ payload |-> [ tag |-> 67,
                                                                  body |-> [ orderReferenceNumber |-> <<32, 32, 49, 53, 55, 51, 50, 52, 56>>,
                                                                             executedShares |-> <<32, 32, 32, 32, 55, 53>>,
                                                                             matchNumber |-> <<32, 32, 32, 32, 55, 56, 53, 49, 48>>,
                                                                             printable |-> <<78>>,
                                                                             executionPrice |-> <<32, 32, 32, 32, 32, 52, 54, 53, 48, 48>> ] ] ] ] ] >> ]

SecondsMessageCaptureHolds ==
    [ session |-> <<83, 48, 57, 50, 57, 48, 56, 118, 51, 0>>,
      sequenceNumber |-> <<1, 0, 0, 0>>,
      message |-> << [ messageBody |-> [ tag |-> 6,
                                         body |-> [ payload |-> [ tag |-> 84, body |-> [ second |-> <<50, 50, 52, 56, 55>> ] ] ] ] ] >> ]

StockDirectoryMessageCaptureHolds ==
    [ session |-> <<83, 48, 57, 50, 57, 48, 56, 118, 51, 0>>,
      sequenceNumber |-> <<1, 0, 0, 0>>,
      message |-> << [ messageBody |-> [ tag |-> 16,
                                         body |-> [ payload |-> [ tag |-> 82,
                                                                  body |-> [ stock |-> <<65, 32, 32, 32, 32, 32>>,
                                                                             marketCategory |-> <<84>>,
                                                                             financialStatusIndicator |-> <<32>>,
                                                                             roundLotSize |-> <<32, 32, 32, 49, 48, 48>>,
                                                                             roundLotsOnly |-> <<78>> ] ] ] ] ] >> ]

StockTradingActionMessageCaptureHolds ==
    [ session |-> <<83, 48, 57, 50, 57, 48, 56, 118, 51, 0>>,
      sequenceNumber |-> <<1, 0, 0, 0>>,
      message |-> << [ messageBody |-> [ tag |-> 13,
                                         body |-> [ payload |-> [ tag |-> 72,
                                                                  body |-> [ stock |-> <<65, 32, 32, 32, 32, 32>>,
                                                                             tradingState |-> <<84>>,
                                                                             reserved1 |-> <<32>>,
                                                                             reason |-> <<32, 32, 32, 32>> ] ] ] ] ] >> ]

SystemEventMessageCaptureHolds ==
    [ session |-> <<83, 48, 57, 50, 57, 48, 56, 118, 51, 0>>,
      sequenceNumber |-> <<1, 0, 0, 0>>,
      message |-> << [ messageBody |-> [ tag |-> 2, body |-> [ payload |-> [ tag |-> 83, body |-> [ eventCode |-> <<79>> ] ] ] ] ] >> ]

TradeMessageCaptureHolds ==
    [ session |-> <<83, 48, 57, 50, 57, 48, 56, 118, 51, 0>>,
      sequenceNumber |-> <<138, 14, 3, 0>>,
      message |-> << [ messageBody |-> [ tag |-> 42,
                                         body |-> [ payload |-> [ tag |-> 80,
                                                                  body |-> [ orderReferenceNumber |-> <<32, 32, 32, 32, 51, 48, 48, 50, 52>>,
                                                                             side |-> <<66>>,
                                                                             shares |-> <<32, 32, 32, 32, 49, 48>>,
                                                                             stock |-> <<65, 65, 80, 76, 32, 32>>,
                                                                             price |-> <<32, 32, 32, 49, 50, 49, 52, 51, 48, 48>>,
                                                                             matchNumber |-> <<32, 32, 32, 32, 32, 32, 32, 32, 51>> ] ] ] ] ] >> ]

(* Every recorded packet holds what the model's parser reads from it, apart from this module *)
CapturesHoldValues ==
    /\ DecodePacket(AddOrderMessageCapture).value = AddOrderMessageCaptureHolds
    /\ DecodePacket(AddOrderWithMpidMessageCapture).value = AddOrderWithMpidMessageCaptureHolds
    /\ DecodePacket(BrokenTradeMessageCapture).value = BrokenTradeMessageCaptureHolds
    /\ DecodePacket(CrossTradeMessageCapture).value = CrossTradeMessageCaptureHolds
    /\ DecodePacket(MarketParticipantPositionMessageCapture).value = MarketParticipantPositionMessageCaptureHolds
    /\ DecodePacket(MillisecondsMessageCapture).value = MillisecondsMessageCaptureHolds
    /\ DecodePacket(NetOrderImbalanceIndicatorMessageCapture).value = NetOrderImbalanceIndicatorMessageCaptureHolds
    /\ DecodePacket(OrderCancelMessageCapture).value = OrderCancelMessageCaptureHolds
    /\ DecodePacket(OrderDeleteMessageCapture).value = OrderDeleteMessageCaptureHolds
    /\ DecodePacket(OrderExecutedMessageCapture).value = OrderExecutedMessageCaptureHolds
    /\ DecodePacket(OrderExecutedWithPriceMessageCapture).value = OrderExecutedWithPriceMessageCaptureHolds
    /\ DecodePacket(SecondsMessageCapture).value = SecondsMessageCaptureHolds
    /\ DecodePacket(StockDirectoryMessageCapture).value = StockDirectoryMessageCaptureHolds
    /\ DecodePacket(StockTradingActionMessageCapture).value = StockTradingActionMessageCaptureHolds
    /\ DecodePacket(SystemEventMessageCapture).value = SystemEventMessageCaptureHolds
    /\ DecodePacket(TradeMessageCapture).value = TradeMessageCaptureHolds

=============================================================================

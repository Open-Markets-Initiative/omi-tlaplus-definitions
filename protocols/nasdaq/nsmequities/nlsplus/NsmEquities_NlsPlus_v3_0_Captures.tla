----------------- MODULE NsmEquities_NlsPlus_v3_0_Captures -----------------
(***************************************************************************)
(* Recorded National Association of Securities Dealers Automated           *)
(* Quotations (Nasdaq) Last Sale Plus v3.0 packets, as the bytes they were *)
(* captured as. Each one decodes, consumes the whole packet, encodes back  *)
(* to exactly the bytes it was read from, and holds the values another     *)
(* reader of the same model takes from those bytes.                        *)
(***************************************************************************)
EXTENDS NsmEquities_NlsPlus_v3_0

LongFormTradeReportMessageCapture ==
    << 48, 48, 48, 48, 49, 48, 53, 48, 48, 80, 0, 0, 0, 0, 0, 37,
       29, 96, 0, 1, 0, 53, 0, 0, 32, 190, 126, 188, 19, 84, 116, 76,
       66, 82, 75, 46, 65, 32, 32, 32, 78, 48, 48, 48, 48, 65, 48, 90,
       66, 87, 86, 0, 0, 0, 1, 140, 103, 186, 90, 0, 0, 0, 1, 64,
       32, 32, 32, 0, 0, 0, 0, 0, 0, 2, 136 >>

RegShoShortSalePriceTestRestrictedIndicatorMessageCapture1 ==
    << 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0,
       0, 0, 0, 1, 0, 18, 0, 0, 31, 26, 207, 142, 107, 119, 89, 72,
       85, 82, 65, 32, 32, 32, 32, 49 >>

RegShoShortSalePriceTestRestrictedIndicatorMessageCapture2 ==
    << 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0,
       0, 0, 0, 1, 0, 18, 0, 0, 31, 26, 219, 19, 3, 13, 89, 70,
       65, 65, 83, 32, 32, 32, 32, 49 >>

RegShoShortSalePriceTestRestrictedIndicatorMessageCapture3 ==
    << 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0,
       0, 0, 0, 1, 0, 18, 0, 0, 31, 26, 220, 112, 244, 46, 89, 67,
       71, 66, 83, 87, 32, 32, 32, 49 >>

RegShoShortSalePriceTestRestrictedIndicatorMessageCapture4 ==
    << 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0,
       0, 0, 0, 1, 0, 18, 0, 0, 31, 26, 228, 234, 49, 119, 89, 84,
       67, 77, 68, 32, 32, 32, 32, 49 >>

RegShoShortSalePriceTestRestrictedIndicatorMessageCapture5 ==
    << 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0,
       0, 0, 0, 1, 0, 18, 0, 0, 31, 26, 238, 41, 210, 60, 89, 87,
       71, 83, 87, 87, 32, 32, 32, 49 >>

StockTradingActionMessageCapture1 ==
    << 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0,
       0, 0, 0, 1, 0, 24, 0, 0, 31, 30, 148, 69, 119, 52, 72, 32,
       90, 86, 90, 90, 84, 32, 32, 32, 81, 80, 76, 85, 68, 80 >>

StockTradingActionMessageCapture2 ==
    << 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0,
       0, 0, 0, 1, 0, 24, 0, 0, 31, 63, 0, 10, 117, 194, 72, 32,
       66, 86, 83, 32, 32, 32, 32, 32, 81, 80, 76, 85, 68, 80 >>

StockTradingActionMessageCapture3 ==
    << 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0,
       0, 0, 0, 1, 0, 24, 0, 0, 31, 93, 207, 118, 37, 81, 72, 32,
       90, 88, 90, 90, 84, 32, 32, 32, 81, 80, 76, 85, 68, 80 >>

StockTradingActionMessageCapture4 ==
    << 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0,
       0, 0, 0, 1, 0, 24, 0, 0, 31, 100, 109, 172, 108, 122, 72, 32,
       90, 86, 90, 90, 84, 32, 32, 32, 81, 84, 32, 32, 32, 32 >>

StockTradingActionMessageCapture5 ==
    << 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0,
       0, 0, 0, 1, 0, 24, 0, 0, 31, 163, 168, 221, 168, 37, 72, 32,
       90, 88, 90, 90, 84, 32, 32, 32, 81, 84, 32, 32, 32, 32 >>

SystemEventMessageCapture1 ==
    << 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0,
       0, 0, 0, 1, 0, 10, 0, 0, 31, 26, 206, 219, 18, 129, 83, 81 >>

SystemEventMessageCapture2 ==
    << 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0,
       0, 0, 0, 1, 0, 10, 0, 0, 31, 26, 206, 219, 18, 129, 83, 81 >>

TradeReportMessageCapture1 ==
    << 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0,
       0, 0, 0, 1, 0, 49, 0, 0, 31, 26, 206, 215, 87, 179, 84, 81,
       76, 65, 66, 68, 32, 32, 32, 32, 80, 32, 32, 32, 32, 51, 56, 51,
       57, 57, 51, 0, 0, 229, 76, 0, 0, 2, 88, 64, 32, 84, 32, 0,
       0, 0, 0, 0, 2, 45, 142 >>

TradeReportMessageCapture2 ==
    << 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0,
       0, 0, 0, 1, 0, 49, 0, 0, 31, 26, 206, 215, 152, 30, 84, 81,
       76, 65, 66, 85, 32, 32, 32, 32, 80, 32, 32, 32, 32, 51, 56, 51,
       57, 57, 52, 0, 19, 33, 68, 0, 0, 0, 32, 64, 32, 84, 111, 0,
       0, 0, 0, 0, 0, 43, 88 >>

TradeReportMessageCapture3 ==
    << 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0,
       0, 0, 0, 1, 0, 49, 0, 0, 31, 26, 206, 216, 228, 174, 84, 81,
       70, 68, 85, 83, 32, 32, 32, 32, 81, 32, 32, 32, 32, 51, 56, 51,
       57, 57, 53, 0, 2, 237, 156, 0, 0, 0, 1, 64, 32, 84, 111, 0,
       0, 0, 0, 0, 0, 0, 17 >>

TradeReportMessageCapture4 ==
    << 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0,
       0, 0, 0, 1, 0, 49, 0, 0, 31, 26, 206, 217, 133, 46, 84, 81,
       65, 75, 66, 65, 32, 32, 32, 32, 81, 32, 32, 32, 32, 51, 56, 51,
       57, 57, 54, 0, 0, 72, 168, 0, 0, 0, 100, 64, 32, 84, 32, 0,
       0, 0, 0, 0, 0, 137, 174 >>

TradeReportMessageCapture5 ==
    << 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0,
       0, 0, 0, 1, 0, 49, 0, 0, 31, 26, 206, 219, 122, 243, 84, 81,
       76, 82, 67, 88, 32, 32, 32, 32, 81, 32, 32, 32, 32, 51, 56, 51,
       57, 57, 55, 0, 11, 91, 108, 0, 0, 0, 31, 64, 70, 84, 111, 0,
       0, 0, 0, 0, 0, 83, 43 >>

Captures == { LongFormTradeReportMessageCapture, RegShoShortSalePriceTestRestrictedIndicatorMessageCapture1, RegShoShortSalePriceTestRestrictedIndicatorMessageCapture2, RegShoShortSalePriceTestRestrictedIndicatorMessageCapture3, RegShoShortSalePriceTestRestrictedIndicatorMessageCapture4, RegShoShortSalePriceTestRestrictedIndicatorMessageCapture5, StockTradingActionMessageCapture1, StockTradingActionMessageCapture2, StockTradingActionMessageCapture3, StockTradingActionMessageCapture4, StockTradingActionMessageCapture5, SystemEventMessageCapture1, SystemEventMessageCapture2, TradeReportMessageCapture1, TradeReportMessageCapture2, TradeReportMessageCapture3, TradeReportMessageCapture4, TradeReportMessageCapture5 }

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

LongFormTradeReportMessageCaptureHolds ==
    [ session |-> <<48, 48, 48, 48, 49, 48, 53, 48, 48, 80>>,
      sequenceNumber |-> <<0, 0, 0, 0, 0, 37, 29, 96>>,
      message |-> << [ trackingNumber |-> <<0, 0>>,
                       timestamp |-> <<32, 190, 126, 188, 19, 84>>,
                       payload |-> [ tag |-> 116,
                                     body |-> [ originatingMarketCenterIdentifier |-> <<76>>,
                                                issueSymbol |-> <<66, 82, 75, 46, 65, 32, 32, 32>>,
                                                securityClass |-> <<78>>,
                                                tradeControlNumber |-> <<48, 48, 48, 48, 65, 48, 90, 66, 87, 86>>,
                                                tradePriceLong |-> <<0, 0, 0, 1, 140, 103, 186, 90>>,
                                                tradeSize |-> <<0, 0, 0, 1>>,
                                                saleConditionModifier |-> [ settlementType |-> <<64>>,
                                                                            tradeThroughExemption |-> <<32>>,
                                                                            extendedHoursOrSoldCode |-> <<32>>,
                                                                            specialSaleCondition |-> <<32>> ],
                                                consolidatedVolume |-> <<0, 0, 0, 0, 0, 0, 2, 136>> ] ] ] >> ]

RegShoShortSalePriceTestRestrictedIndicatorMessageCapture1Holds ==
    [ session |-> <<0, 0, 0, 0, 0, 0, 0, 0, 0, 0>>,
      sequenceNumber |-> <<0, 0, 0, 0, 0, 0, 0, 0>>,
      message |-> << [ trackingNumber |-> <<0, 0>>,
                       timestamp |-> <<31, 26, 207, 142, 107, 119>>,
                       payload |-> [ tag |-> 89,
                                     body |-> [ issueSymbol |-> <<72, 85, 82, 65, 32, 32, 32, 32>>, regShoAction |-> <<49>> ] ] ] >> ]

RegShoShortSalePriceTestRestrictedIndicatorMessageCapture2Holds ==
    [ session |-> <<0, 0, 0, 0, 0, 0, 0, 0, 0, 0>>,
      sequenceNumber |-> <<0, 0, 0, 0, 0, 0, 0, 0>>,
      message |-> << [ trackingNumber |-> <<0, 0>>,
                       timestamp |-> <<31, 26, 219, 19, 3, 13>>,
                       payload |-> [ tag |-> 89,
                                     body |-> [ issueSymbol |-> <<70, 65, 65, 83, 32, 32, 32, 32>>, regShoAction |-> <<49>> ] ] ] >> ]

RegShoShortSalePriceTestRestrictedIndicatorMessageCapture3Holds ==
    [ session |-> <<0, 0, 0, 0, 0, 0, 0, 0, 0, 0>>,
      sequenceNumber |-> <<0, 0, 0, 0, 0, 0, 0, 0>>,
      message |-> << [ trackingNumber |-> <<0, 0>>,
                       timestamp |-> <<31, 26, 220, 112, 244, 46>>,
                       payload |-> [ tag |-> 89,
                                     body |-> [ issueSymbol |-> <<67, 71, 66, 83, 87, 32, 32, 32>>, regShoAction |-> <<49>> ] ] ] >> ]

RegShoShortSalePriceTestRestrictedIndicatorMessageCapture4Holds ==
    [ session |-> <<0, 0, 0, 0, 0, 0, 0, 0, 0, 0>>,
      sequenceNumber |-> <<0, 0, 0, 0, 0, 0, 0, 0>>,
      message |-> << [ trackingNumber |-> <<0, 0>>,
                       timestamp |-> <<31, 26, 228, 234, 49, 119>>,
                       payload |-> [ tag |-> 89,
                                     body |-> [ issueSymbol |-> <<84, 67, 77, 68, 32, 32, 32, 32>>, regShoAction |-> <<49>> ] ] ] >> ]

RegShoShortSalePriceTestRestrictedIndicatorMessageCapture5Holds ==
    [ session |-> <<0, 0, 0, 0, 0, 0, 0, 0, 0, 0>>,
      sequenceNumber |-> <<0, 0, 0, 0, 0, 0, 0, 0>>,
      message |-> << [ trackingNumber |-> <<0, 0>>,
                       timestamp |-> <<31, 26, 238, 41, 210, 60>>,
                       payload |-> [ tag |-> 89,
                                     body |-> [ issueSymbol |-> <<87, 71, 83, 87, 87, 32, 32, 32>>, regShoAction |-> <<49>> ] ] ] >> ]

StockTradingActionMessageCapture1Holds ==
    [ session |-> <<0, 0, 0, 0, 0, 0, 0, 0, 0, 0>>,
      sequenceNumber |-> <<0, 0, 0, 0, 0, 0, 0, 0>>,
      message |-> << [ trackingNumber |-> <<0, 0>>,
                       timestamp |-> <<31, 30, 148, 69, 119, 52>>,
                       payload |-> [ tag |-> 72,
                                     body |-> [ reserved |-> <<32>>,
                                                issueSymbol |-> <<90, 86, 90, 90, 84, 32, 32, 32>>,
                                                securityClass |-> <<81>>,
                                                currentTradingState |-> <<80>>,
                                                reason |-> <<76, 85, 68, 80>> ] ] ] >> ]

StockTradingActionMessageCapture2Holds ==
    [ session |-> <<0, 0, 0, 0, 0, 0, 0, 0, 0, 0>>,
      sequenceNumber |-> <<0, 0, 0, 0, 0, 0, 0, 0>>,
      message |-> << [ trackingNumber |-> <<0, 0>>,
                       timestamp |-> <<31, 63, 0, 10, 117, 194>>,
                       payload |-> [ tag |-> 72,
                                     body |-> [ reserved |-> <<32>>,
                                                issueSymbol |-> <<66, 86, 83, 32, 32, 32, 32, 32>>,
                                                securityClass |-> <<81>>,
                                                currentTradingState |-> <<80>>,
                                                reason |-> <<76, 85, 68, 80>> ] ] ] >> ]

StockTradingActionMessageCapture3Holds ==
    [ session |-> <<0, 0, 0, 0, 0, 0, 0, 0, 0, 0>>,
      sequenceNumber |-> <<0, 0, 0, 0, 0, 0, 0, 0>>,
      message |-> << [ trackingNumber |-> <<0, 0>>,
                       timestamp |-> <<31, 93, 207, 118, 37, 81>>,
                       payload |-> [ tag |-> 72,
                                     body |-> [ reserved |-> <<32>>,
                                                issueSymbol |-> <<90, 88, 90, 90, 84, 32, 32, 32>>,
                                                securityClass |-> <<81>>,
                                                currentTradingState |-> <<80>>,
                                                reason |-> <<76, 85, 68, 80>> ] ] ] >> ]

StockTradingActionMessageCapture4Holds ==
    [ session |-> <<0, 0, 0, 0, 0, 0, 0, 0, 0, 0>>,
      sequenceNumber |-> <<0, 0, 0, 0, 0, 0, 0, 0>>,
      message |-> << [ trackingNumber |-> <<0, 0>>,
                       timestamp |-> <<31, 100, 109, 172, 108, 122>>,
                       payload |-> [ tag |-> 72,
                                     body |-> [ reserved |-> <<32>>,
                                                issueSymbol |-> <<90, 86, 90, 90, 84, 32, 32, 32>>,
                                                securityClass |-> <<81>>,
                                                currentTradingState |-> <<84>>,
                                                reason |-> <<32, 32, 32, 32>> ] ] ] >> ]

StockTradingActionMessageCapture5Holds ==
    [ session |-> <<0, 0, 0, 0, 0, 0, 0, 0, 0, 0>>,
      sequenceNumber |-> <<0, 0, 0, 0, 0, 0, 0, 0>>,
      message |-> << [ trackingNumber |-> <<0, 0>>,
                       timestamp |-> <<31, 163, 168, 221, 168, 37>>,
                       payload |-> [ tag |-> 72,
                                     body |-> [ reserved |-> <<32>>,
                                                issueSymbol |-> <<90, 88, 90, 90, 84, 32, 32, 32>>,
                                                securityClass |-> <<81>>,
                                                currentTradingState |-> <<84>>,
                                                reason |-> <<32, 32, 32, 32>> ] ] ] >> ]

SystemEventMessageCapture1Holds ==
    [ session |-> <<0, 0, 0, 0, 0, 0, 0, 0, 0, 0>>,
      sequenceNumber |-> <<0, 0, 0, 0, 0, 0, 0, 0>>,
      message |-> << [ trackingNumber |-> <<0, 0>>,
                       timestamp |-> <<31, 26, 206, 219, 18, 129>>,
                       payload |-> [ tag |-> 83, body |-> [ eventCode |-> <<81>> ] ] ] >> ]

SystemEventMessageCapture2Holds ==
    [ session |-> <<0, 0, 0, 0, 0, 0, 0, 0, 0, 0>>,
      sequenceNumber |-> <<0, 0, 0, 0, 0, 0, 0, 0>>,
      message |-> << [ trackingNumber |-> <<0, 0>>,
                       timestamp |-> <<31, 26, 206, 219, 18, 129>>,
                       payload |-> [ tag |-> 83, body |-> [ eventCode |-> <<81>> ] ] ] >> ]

TradeReportMessageCapture1Holds ==
    [ session |-> <<0, 0, 0, 0, 0, 0, 0, 0, 0, 0>>,
      sequenceNumber |-> <<0, 0, 0, 0, 0, 0, 0, 0>>,
      message |-> << [ trackingNumber |-> <<0, 0>>,
                       timestamp |-> <<31, 26, 206, 215, 87, 179>>,
                       payload |-> [ tag |-> 84,
                                     body |-> [ originatingMarketCenterIdentifier |-> <<81>>,
                                                issueSymbol |-> <<76, 65, 66, 68, 32, 32, 32, 32>>,
                                                securityClass |-> <<80>>,
                                                tradeControlNumber |-> <<32, 32, 32, 32, 51, 56, 51, 57, 57, 51>>,
                                                tradePrice |-> <<0, 0, 229, 76>>,
                                                tradeSize |-> <<0, 0, 2, 88>>,
                                                saleConditionModifier |-> [ settlementType |-> <<64>>,
                                                                            tradeThroughExemption |-> <<32>>,
                                                                            extendedHoursOrSoldCode |-> <<84>>,
                                                                            specialSaleCondition |-> <<32>> ],
                                                consolidatedVolume |-> <<0, 0, 0, 0, 0, 2, 45, 142>> ] ] ] >> ]

TradeReportMessageCapture2Holds ==
    [ session |-> <<0, 0, 0, 0, 0, 0, 0, 0, 0, 0>>,
      sequenceNumber |-> <<0, 0, 0, 0, 0, 0, 0, 0>>,
      message |-> << [ trackingNumber |-> <<0, 0>>,
                       timestamp |-> <<31, 26, 206, 215, 152, 30>>,
                       payload |-> [ tag |-> 84,
                                     body |-> [ originatingMarketCenterIdentifier |-> <<81>>,
                                                issueSymbol |-> <<76, 65, 66, 85, 32, 32, 32, 32>>,
                                                securityClass |-> <<80>>,
                                                tradeControlNumber |-> <<32, 32, 32, 32, 51, 56, 51, 57, 57, 52>>,
                                                tradePrice |-> <<0, 19, 33, 68>>,
                                                tradeSize |-> <<0, 0, 0, 32>>,
                                                saleConditionModifier |-> [ settlementType |-> <<64>>,
                                                                            tradeThroughExemption |-> <<32>>,
                                                                            extendedHoursOrSoldCode |-> <<84>>,
                                                                            specialSaleCondition |-> <<111>> ],
                                                consolidatedVolume |-> <<0, 0, 0, 0, 0, 0, 43, 88>> ] ] ] >> ]

TradeReportMessageCapture3Holds ==
    [ session |-> <<0, 0, 0, 0, 0, 0, 0, 0, 0, 0>>,
      sequenceNumber |-> <<0, 0, 0, 0, 0, 0, 0, 0>>,
      message |-> << [ trackingNumber |-> <<0, 0>>,
                       timestamp |-> <<31, 26, 206, 216, 228, 174>>,
                       payload |-> [ tag |-> 84,
                                     body |-> [ originatingMarketCenterIdentifier |-> <<81>>,
                                                issueSymbol |-> <<70, 68, 85, 83, 32, 32, 32, 32>>,
                                                securityClass |-> <<81>>,
                                                tradeControlNumber |-> <<32, 32, 32, 32, 51, 56, 51, 57, 57, 53>>,
                                                tradePrice |-> <<0, 2, 237, 156>>,
                                                tradeSize |-> <<0, 0, 0, 1>>,
                                                saleConditionModifier |-> [ settlementType |-> <<64>>,
                                                                            tradeThroughExemption |-> <<32>>,
                                                                            extendedHoursOrSoldCode |-> <<84>>,
                                                                            specialSaleCondition |-> <<111>> ],
                                                consolidatedVolume |-> <<0, 0, 0, 0, 0, 0, 0, 17>> ] ] ] >> ]

TradeReportMessageCapture4Holds ==
    [ session |-> <<0, 0, 0, 0, 0, 0, 0, 0, 0, 0>>,
      sequenceNumber |-> <<0, 0, 0, 0, 0, 0, 0, 0>>,
      message |-> << [ trackingNumber |-> <<0, 0>>,
                       timestamp |-> <<31, 26, 206, 217, 133, 46>>,
                       payload |-> [ tag |-> 84,
                                     body |-> [ originatingMarketCenterIdentifier |-> <<81>>,
                                                issueSymbol |-> <<65, 75, 66, 65, 32, 32, 32, 32>>,
                                                securityClass |-> <<81>>,
                                                tradeControlNumber |-> <<32, 32, 32, 32, 51, 56, 51, 57, 57, 54>>,
                                                tradePrice |-> <<0, 0, 72, 168>>,
                                                tradeSize |-> <<0, 0, 0, 100>>,
                                                saleConditionModifier |-> [ settlementType |-> <<64>>,
                                                                            tradeThroughExemption |-> <<32>>,
                                                                            extendedHoursOrSoldCode |-> <<84>>,
                                                                            specialSaleCondition |-> <<32>> ],
                                                consolidatedVolume |-> <<0, 0, 0, 0, 0, 0, 137, 174>> ] ] ] >> ]

TradeReportMessageCapture5Holds ==
    [ session |-> <<0, 0, 0, 0, 0, 0, 0, 0, 0, 0>>,
      sequenceNumber |-> <<0, 0, 0, 0, 0, 0, 0, 0>>,
      message |-> << [ trackingNumber |-> <<0, 0>>,
                       timestamp |-> <<31, 26, 206, 219, 122, 243>>,
                       payload |-> [ tag |-> 84,
                                     body |-> [ originatingMarketCenterIdentifier |-> <<81>>,
                                                issueSymbol |-> <<76, 82, 67, 88, 32, 32, 32, 32>>,
                                                securityClass |-> <<81>>,
                                                tradeControlNumber |-> <<32, 32, 32, 32, 51, 56, 51, 57, 57, 55>>,
                                                tradePrice |-> <<0, 11, 91, 108>>,
                                                tradeSize |-> <<0, 0, 0, 31>>,
                                                saleConditionModifier |-> [ settlementType |-> <<64>>,
                                                                            tradeThroughExemption |-> <<70>>,
                                                                            extendedHoursOrSoldCode |-> <<84>>,
                                                                            specialSaleCondition |-> <<111>> ],
                                                consolidatedVolume |-> <<0, 0, 0, 0, 0, 0, 83, 43>> ] ] ] >> ]

(* Every recorded packet holds what the model's parser reads from it, apart from this module *)
CapturesHoldValues ==
    /\ DecodePacket(LongFormTradeReportMessageCapture).value = LongFormTradeReportMessageCaptureHolds
    /\ DecodePacket(RegShoShortSalePriceTestRestrictedIndicatorMessageCapture1).value = RegShoShortSalePriceTestRestrictedIndicatorMessageCapture1Holds
    /\ DecodePacket(RegShoShortSalePriceTestRestrictedIndicatorMessageCapture2).value = RegShoShortSalePriceTestRestrictedIndicatorMessageCapture2Holds
    /\ DecodePacket(RegShoShortSalePriceTestRestrictedIndicatorMessageCapture3).value = RegShoShortSalePriceTestRestrictedIndicatorMessageCapture3Holds
    /\ DecodePacket(RegShoShortSalePriceTestRestrictedIndicatorMessageCapture4).value = RegShoShortSalePriceTestRestrictedIndicatorMessageCapture4Holds
    /\ DecodePacket(RegShoShortSalePriceTestRestrictedIndicatorMessageCapture5).value = RegShoShortSalePriceTestRestrictedIndicatorMessageCapture5Holds
    /\ DecodePacket(StockTradingActionMessageCapture1).value = StockTradingActionMessageCapture1Holds
    /\ DecodePacket(StockTradingActionMessageCapture2).value = StockTradingActionMessageCapture2Holds
    /\ DecodePacket(StockTradingActionMessageCapture3).value = StockTradingActionMessageCapture3Holds
    /\ DecodePacket(StockTradingActionMessageCapture4).value = StockTradingActionMessageCapture4Holds
    /\ DecodePacket(StockTradingActionMessageCapture5).value = StockTradingActionMessageCapture5Holds
    /\ DecodePacket(SystemEventMessageCapture1).value = SystemEventMessageCapture1Holds
    /\ DecodePacket(SystemEventMessageCapture2).value = SystemEventMessageCapture2Holds
    /\ DecodePacket(TradeReportMessageCapture1).value = TradeReportMessageCapture1Holds
    /\ DecodePacket(TradeReportMessageCapture2).value = TradeReportMessageCapture2Holds
    /\ DecodePacket(TradeReportMessageCapture3).value = TradeReportMessageCapture3Holds
    /\ DecodePacket(TradeReportMessageCapture4).value = TradeReportMessageCapture4Holds
    /\ DecodePacket(TradeReportMessageCapture5).value = TradeReportMessageCapture5Holds

=============================================================================

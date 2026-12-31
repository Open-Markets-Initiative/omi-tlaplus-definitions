------------------ MODULE NsmEquities_Qbbo_v2_1_Captures -------------------
(***************************************************************************)
(* Recorded National Association of Securities Dealers Automated           *)
(* Quotations (Nasdaq) Best Bid And Offer v2.1 packets, as the bytes they  *)
(* were captured as. Each one decodes, consumes the whole packet, encodes  *)
(* back to exactly the bytes it was read from, and holds the values        *)
(* another reader of the same model takes from those bytes.                *)
(***************************************************************************)
EXTENDS NsmEquities_Qbbo_v2_1

BboQuotationMessageCapture1 ==
    << 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0,
       0, 0, 0, 1, 0, 34, 81, 0, 0, 31, 26, 206, 215, 92, 236, 73,
       88, 74, 32, 32, 32, 32, 32, 80, 0, 14, 32, 104, 0, 0, 1, 144,
       0, 14, 48, 208, 0, 0, 3, 32 >>

BboQuotationMessageCapture2 ==
    << 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0,
       0, 0, 0, 1, 0, 34, 81, 0, 0, 31, 26, 206, 215, 201, 73, 88,
       66, 73, 32, 32, 32, 32, 32, 80, 0, 15, 6, 224, 0, 0, 15, 160,
       0, 15, 30, 180, 0, 0, 0, 100 >>

BboQuotationMessageCapture3 ==
    << 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0,
       0, 0, 0, 1, 0, 34, 81, 0, 0, 31, 26, 206, 216, 6, 33, 76,
       65, 66, 85, 32, 32, 32, 32, 80, 0, 19, 18, 208, 0, 0, 0, 1,
       0, 19, 84, 212, 0, 0, 0, 3 >>

BboQuotationMessageCapture4 ==
    << 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0,
       0, 0, 0, 1, 0, 34, 81, 0, 0, 31, 26, 206, 216, 25, 2, 67,
       76, 79, 85, 32, 32, 32, 32, 81, 0, 3, 60, 232, 0, 0, 5, 120,
       0, 3, 63, 64, 0, 0, 0, 200 >>

BboQuotationMessageCapture5 ==
    << 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0,
       0, 0, 0, 1, 0, 34, 81, 0, 0, 31, 26, 206, 216, 126, 136, 76,
       65, 66, 68, 32, 32, 32, 32, 80, 0, 0, 226, 244, 0, 0, 11, 42,
       0, 0, 229, 176, 0, 0, 11, 84 >>

RegShoRestrictionMessageCapture1 ==
    << 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0,
       0, 0, 0, 1, 0, 18, 89, 0, 0, 31, 26, 207, 142, 107, 119, 72,
       85, 82, 65, 32, 32, 32, 32, 49 >>

RegShoRestrictionMessageCapture2 ==
    << 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0,
       0, 0, 0, 1, 0, 18, 89, 0, 0, 31, 26, 219, 19, 3, 13, 70,
       65, 65, 83, 32, 32, 32, 32, 49 >>

RegShoRestrictionMessageCapture3 ==
    << 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0,
       0, 0, 0, 1, 0, 18, 89, 0, 0, 31, 26, 220, 112, 244, 46, 67,
       71, 66, 83, 87, 32, 32, 32, 49 >>

RegShoRestrictionMessageCapture4 ==
    << 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0,
       0, 0, 0, 1, 0, 18, 89, 0, 0, 31, 26, 228, 234, 49, 119, 84,
       67, 77, 68, 32, 32, 32, 32, 49 >>

RegShoRestrictionMessageCapture5 ==
    << 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0,
       0, 0, 0, 1, 0, 18, 89, 0, 0, 31, 26, 238, 41, 210, 60, 87,
       71, 83, 87, 87, 32, 32, 32, 49 >>

StockTradingActionMessageCapture1 ==
    << 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0,
       0, 0, 0, 1, 0, 23, 72, 0, 0, 31, 30, 148, 69, 119, 52, 90,
       86, 90, 90, 84, 32, 32, 32, 81, 80, 76, 85, 68, 80 >>

StockTradingActionMessageCapture2 ==
    << 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0,
       0, 0, 0, 1, 0, 23, 72, 0, 0, 31, 63, 0, 10, 117, 194, 66,
       86, 83, 32, 32, 32, 32, 32, 81, 80, 76, 85, 68, 80 >>

StockTradingActionMessageCapture3 ==
    << 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0,
       0, 0, 0, 1, 0, 23, 72, 0, 0, 31, 93, 207, 118, 37, 81, 90,
       88, 90, 90, 84, 32, 32, 32, 81, 80, 76, 85, 68, 80 >>

StockTradingActionMessageCapture4 ==
    << 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0,
       0, 0, 0, 1, 0, 23, 72, 0, 3, 31, 100, 109, 172, 108, 122, 90,
       86, 90, 90, 84, 32, 32, 32, 81, 84, 32, 32, 32, 32 >>

StockTradingActionMessageCapture5 ==
    << 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0,
       0, 0, 0, 1, 0, 23, 72, 0, 2, 31, 163, 168, 221, 168, 37, 90,
       88, 90, 90, 84, 32, 32, 32, 81, 84, 32, 32, 32, 32 >>

SystemEventMessageCapture1 ==
    << 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0,
       0, 0, 0, 1, 0, 10, 83, 0, 0, 31, 26, 206, 219, 18, 129, 81 >>

SystemEventMessageCapture2 ==
    << 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0,
       0, 0, 0, 1, 0, 10, 83, 0, 0, 31, 26, 206, 219, 18, 129, 81 >>

SystemEventMessageCapture3 ==
    << 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0,
       0, 0, 0, 1, 0, 10, 83, 0, 0, 31, 26, 206, 219, 18, 129, 81 >>

Captures == { BboQuotationMessageCapture1, BboQuotationMessageCapture2, BboQuotationMessageCapture3, BboQuotationMessageCapture4, BboQuotationMessageCapture5, RegShoRestrictionMessageCapture1, RegShoRestrictionMessageCapture2, RegShoRestrictionMessageCapture3, RegShoRestrictionMessageCapture4, RegShoRestrictionMessageCapture5, StockTradingActionMessageCapture1, StockTradingActionMessageCapture2, StockTradingActionMessageCapture3, StockTradingActionMessageCapture4, StockTradingActionMessageCapture5, SystemEventMessageCapture1, SystemEventMessageCapture2, SystemEventMessageCapture3 }

(* Every recorded packet reads, reads whole, and writes back unchanged *)
CapturesRoundTrip ==
    \A bytes \in Captures :
        LET read == DecodePacket(bytes)
        IN  /\ read.ok
            /\ read.rest = << >>
            /\ EncodePacket(read.value) = bytes

(* Every recorded packet is bytes *)
CapturesAreBytes == \A bytes \in Captures : \A i \in 1 .. Len(bytes) : bytes[i] \in Byte

BboQuotationMessageCapture1Holds ==
    [ session |-> <<0, 0, 0, 0, 0, 0, 0, 0, 0, 0>>,
      sequenceNumber |-> <<0, 0, 0, 0, 0, 0, 0, 0>>,
      message |-> << [ payload |-> [ tag |-> 81,
                                     body |-> [ trackingNumber |-> <<0, 0>>,
                                                timeStamp |-> <<31, 26, 206, 215, 92, 236>>,
                                                stock |-> <<73, 88, 74, 32, 32, 32, 32, 32>>,
                                                securityClass |-> <<80>>,
                                                bestBidPrice |-> <<0, 14, 32, 104>>,
                                                bestBidSize |-> <<0, 0, 1, 144>>,
                                                bestOfferPrice |-> <<0, 14, 48, 208>>,
                                                bestOfferSize |-> <<0, 0, 3, 32>> ] ] ] >> ]

BboQuotationMessageCapture2Holds ==
    [ session |-> <<0, 0, 0, 0, 0, 0, 0, 0, 0, 0>>,
      sequenceNumber |-> <<0, 0, 0, 0, 0, 0, 0, 0>>,
      message |-> << [ payload |-> [ tag |-> 81,
                                     body |-> [ trackingNumber |-> <<0, 0>>,
                                                timeStamp |-> <<31, 26, 206, 215, 201, 73>>,
                                                stock |-> <<88, 66, 73, 32, 32, 32, 32, 32>>,
                                                securityClass |-> <<80>>,
                                                bestBidPrice |-> <<0, 15, 6, 224>>,
                                                bestBidSize |-> <<0, 0, 15, 160>>,
                                                bestOfferPrice |-> <<0, 15, 30, 180>>,
                                                bestOfferSize |-> <<0, 0, 0, 100>> ] ] ] >> ]

BboQuotationMessageCapture3Holds ==
    [ session |-> <<0, 0, 0, 0, 0, 0, 0, 0, 0, 0>>,
      sequenceNumber |-> <<0, 0, 0, 0, 0, 0, 0, 0>>,
      message |-> << [ payload |-> [ tag |-> 81,
                                     body |-> [ trackingNumber |-> <<0, 0>>,
                                                timeStamp |-> <<31, 26, 206, 216, 6, 33>>,
                                                stock |-> <<76, 65, 66, 85, 32, 32, 32, 32>>,
                                                securityClass |-> <<80>>,
                                                bestBidPrice |-> <<0, 19, 18, 208>>,
                                                bestBidSize |-> <<0, 0, 0, 1>>,
                                                bestOfferPrice |-> <<0, 19, 84, 212>>,
                                                bestOfferSize |-> <<0, 0, 0, 3>> ] ] ] >> ]

BboQuotationMessageCapture4Holds ==
    [ session |-> <<0, 0, 0, 0, 0, 0, 0, 0, 0, 0>>,
      sequenceNumber |-> <<0, 0, 0, 0, 0, 0, 0, 0>>,
      message |-> << [ payload |-> [ tag |-> 81,
                                     body |-> [ trackingNumber |-> <<0, 0>>,
                                                timeStamp |-> <<31, 26, 206, 216, 25, 2>>,
                                                stock |-> <<67, 76, 79, 85, 32, 32, 32, 32>>,
                                                securityClass |-> <<81>>,
                                                bestBidPrice |-> <<0, 3, 60, 232>>,
                                                bestBidSize |-> <<0, 0, 5, 120>>,
                                                bestOfferPrice |-> <<0, 3, 63, 64>>,
                                                bestOfferSize |-> <<0, 0, 0, 200>> ] ] ] >> ]

BboQuotationMessageCapture5Holds ==
    [ session |-> <<0, 0, 0, 0, 0, 0, 0, 0, 0, 0>>,
      sequenceNumber |-> <<0, 0, 0, 0, 0, 0, 0, 0>>,
      message |-> << [ payload |-> [ tag |-> 81,
                                     body |-> [ trackingNumber |-> <<0, 0>>,
                                                timeStamp |-> <<31, 26, 206, 216, 126, 136>>,
                                                stock |-> <<76, 65, 66, 68, 32, 32, 32, 32>>,
                                                securityClass |-> <<80>>,
                                                bestBidPrice |-> <<0, 0, 226, 244>>,
                                                bestBidSize |-> <<0, 0, 11, 42>>,
                                                bestOfferPrice |-> <<0, 0, 229, 176>>,
                                                bestOfferSize |-> <<0, 0, 11, 84>> ] ] ] >> ]

RegShoRestrictionMessageCapture1Holds ==
    [ session |-> <<0, 0, 0, 0, 0, 0, 0, 0, 0, 0>>,
      sequenceNumber |-> <<0, 0, 0, 0, 0, 0, 0, 0>>,
      message |-> << [ payload |-> [ tag |-> 89,
                                     body |-> [ trackingNumber |-> <<0, 0>>,
                                                timeStamp |-> <<31, 26, 207, 142, 107, 119>>,
                                                stock |-> <<72, 85, 82, 65, 32, 32, 32, 32>>,
                                                regShoAction |-> <<49>> ] ] ] >> ]

RegShoRestrictionMessageCapture2Holds ==
    [ session |-> <<0, 0, 0, 0, 0, 0, 0, 0, 0, 0>>,
      sequenceNumber |-> <<0, 0, 0, 0, 0, 0, 0, 0>>,
      message |-> << [ payload |-> [ tag |-> 89,
                                     body |-> [ trackingNumber |-> <<0, 0>>,
                                                timeStamp |-> <<31, 26, 219, 19, 3, 13>>,
                                                stock |-> <<70, 65, 65, 83, 32, 32, 32, 32>>,
                                                regShoAction |-> <<49>> ] ] ] >> ]

RegShoRestrictionMessageCapture3Holds ==
    [ session |-> <<0, 0, 0, 0, 0, 0, 0, 0, 0, 0>>,
      sequenceNumber |-> <<0, 0, 0, 0, 0, 0, 0, 0>>,
      message |-> << [ payload |-> [ tag |-> 89,
                                     body |-> [ trackingNumber |-> <<0, 0>>,
                                                timeStamp |-> <<31, 26, 220, 112, 244, 46>>,
                                                stock |-> <<67, 71, 66, 83, 87, 32, 32, 32>>,
                                                regShoAction |-> <<49>> ] ] ] >> ]

RegShoRestrictionMessageCapture4Holds ==
    [ session |-> <<0, 0, 0, 0, 0, 0, 0, 0, 0, 0>>,
      sequenceNumber |-> <<0, 0, 0, 0, 0, 0, 0, 0>>,
      message |-> << [ payload |-> [ tag |-> 89,
                                     body |-> [ trackingNumber |-> <<0, 0>>,
                                                timeStamp |-> <<31, 26, 228, 234, 49, 119>>,
                                                stock |-> <<84, 67, 77, 68, 32, 32, 32, 32>>,
                                                regShoAction |-> <<49>> ] ] ] >> ]

RegShoRestrictionMessageCapture5Holds ==
    [ session |-> <<0, 0, 0, 0, 0, 0, 0, 0, 0, 0>>,
      sequenceNumber |-> <<0, 0, 0, 0, 0, 0, 0, 0>>,
      message |-> << [ payload |-> [ tag |-> 89,
                                     body |-> [ trackingNumber |-> <<0, 0>>,
                                                timeStamp |-> <<31, 26, 238, 41, 210, 60>>,
                                                stock |-> <<87, 71, 83, 87, 87, 32, 32, 32>>,
                                                regShoAction |-> <<49>> ] ] ] >> ]

StockTradingActionMessageCapture1Holds ==
    [ session |-> <<0, 0, 0, 0, 0, 0, 0, 0, 0, 0>>,
      sequenceNumber |-> <<0, 0, 0, 0, 0, 0, 0, 0>>,
      message |-> << [ payload |-> [ tag |-> 72,
                                     body |-> [ trackingNumber |-> <<0, 0>>,
                                                timeStamp |-> <<31, 30, 148, 69, 119, 52>>,
                                                stock |-> <<90, 86, 90, 90, 84, 32, 32, 32>>,
                                                securityClass |-> <<81>>,
                                                currentTradingState |-> <<80>>,
                                                reason |-> <<76, 85, 68, 80>> ] ] ] >> ]

StockTradingActionMessageCapture2Holds ==
    [ session |-> <<0, 0, 0, 0, 0, 0, 0, 0, 0, 0>>,
      sequenceNumber |-> <<0, 0, 0, 0, 0, 0, 0, 0>>,
      message |-> << [ payload |-> [ tag |-> 72,
                                     body |-> [ trackingNumber |-> <<0, 0>>,
                                                timeStamp |-> <<31, 63, 0, 10, 117, 194>>,
                                                stock |-> <<66, 86, 83, 32, 32, 32, 32, 32>>,
                                                securityClass |-> <<81>>,
                                                currentTradingState |-> <<80>>,
                                                reason |-> <<76, 85, 68, 80>> ] ] ] >> ]

StockTradingActionMessageCapture3Holds ==
    [ session |-> <<0, 0, 0, 0, 0, 0, 0, 0, 0, 0>>,
      sequenceNumber |-> <<0, 0, 0, 0, 0, 0, 0, 0>>,
      message |-> << [ payload |-> [ tag |-> 72,
                                     body |-> [ trackingNumber |-> <<0, 0>>,
                                                timeStamp |-> <<31, 93, 207, 118, 37, 81>>,
                                                stock |-> <<90, 88, 90, 90, 84, 32, 32, 32>>,
                                                securityClass |-> <<81>>,
                                                currentTradingState |-> <<80>>,
                                                reason |-> <<76, 85, 68, 80>> ] ] ] >> ]

StockTradingActionMessageCapture4Holds ==
    [ session |-> <<0, 0, 0, 0, 0, 0, 0, 0, 0, 0>>,
      sequenceNumber |-> <<0, 0, 0, 0, 0, 0, 0, 0>>,
      message |-> << [ payload |-> [ tag |-> 72,
                                     body |-> [ trackingNumber |-> <<0, 3>>,
                                                timeStamp |-> <<31, 100, 109, 172, 108, 122>>,
                                                stock |-> <<90, 86, 90, 90, 84, 32, 32, 32>>,
                                                securityClass |-> <<81>>,
                                                currentTradingState |-> <<84>>,
                                                reason |-> <<32, 32, 32, 32>> ] ] ] >> ]

StockTradingActionMessageCapture5Holds ==
    [ session |-> <<0, 0, 0, 0, 0, 0, 0, 0, 0, 0>>,
      sequenceNumber |-> <<0, 0, 0, 0, 0, 0, 0, 0>>,
      message |-> << [ payload |-> [ tag |-> 72,
                                     body |-> [ trackingNumber |-> <<0, 2>>,
                                                timeStamp |-> <<31, 163, 168, 221, 168, 37>>,
                                                stock |-> <<90, 88, 90, 90, 84, 32, 32, 32>>,
                                                securityClass |-> <<81>>,
                                                currentTradingState |-> <<84>>,
                                                reason |-> <<32, 32, 32, 32>> ] ] ] >> ]

SystemEventMessageCapture1Holds ==
    [ session |-> <<0, 0, 0, 0, 0, 0, 0, 0, 0, 0>>,
      sequenceNumber |-> <<0, 0, 0, 0, 0, 0, 0, 0>>,
      message |-> << [ payload |-> [ tag |-> 83,
                                     body |-> [ trackingNumber |-> <<0, 0>>,
                                                timeStamp |-> <<31, 26, 206, 219, 18, 129>>,
                                                eventCode |-> <<81>> ] ] ] >> ]

SystemEventMessageCapture2Holds ==
    [ session |-> <<0, 0, 0, 0, 0, 0, 0, 0, 0, 0>>,
      sequenceNumber |-> <<0, 0, 0, 0, 0, 0, 0, 0>>,
      message |-> << [ payload |-> [ tag |-> 83,
                                     body |-> [ trackingNumber |-> <<0, 0>>,
                                                timeStamp |-> <<31, 26, 206, 219, 18, 129>>,
                                                eventCode |-> <<81>> ] ] ] >> ]

SystemEventMessageCapture3Holds ==
    [ session |-> <<0, 0, 0, 0, 0, 0, 0, 0, 0, 0>>,
      sequenceNumber |-> <<0, 0, 0, 0, 0, 0, 0, 0>>,
      message |-> << [ payload |-> [ tag |-> 83,
                                     body |-> [ trackingNumber |-> <<0, 0>>,
                                                timeStamp |-> <<31, 26, 206, 219, 18, 129>>,
                                                eventCode |-> <<81>> ] ] ] >> ]

(* Every recorded packet holds what the model's parser reads from it, apart from this module *)
CapturesHoldValues ==
    /\ DecodePacket(BboQuotationMessageCapture1).value = BboQuotationMessageCapture1Holds
    /\ DecodePacket(BboQuotationMessageCapture2).value = BboQuotationMessageCapture2Holds
    /\ DecodePacket(BboQuotationMessageCapture3).value = BboQuotationMessageCapture3Holds
    /\ DecodePacket(BboQuotationMessageCapture4).value = BboQuotationMessageCapture4Holds
    /\ DecodePacket(BboQuotationMessageCapture5).value = BboQuotationMessageCapture5Holds
    /\ DecodePacket(RegShoRestrictionMessageCapture1).value = RegShoRestrictionMessageCapture1Holds
    /\ DecodePacket(RegShoRestrictionMessageCapture2).value = RegShoRestrictionMessageCapture2Holds
    /\ DecodePacket(RegShoRestrictionMessageCapture3).value = RegShoRestrictionMessageCapture3Holds
    /\ DecodePacket(RegShoRestrictionMessageCapture4).value = RegShoRestrictionMessageCapture4Holds
    /\ DecodePacket(RegShoRestrictionMessageCapture5).value = RegShoRestrictionMessageCapture5Holds
    /\ DecodePacket(StockTradingActionMessageCapture1).value = StockTradingActionMessageCapture1Holds
    /\ DecodePacket(StockTradingActionMessageCapture2).value = StockTradingActionMessageCapture2Holds
    /\ DecodePacket(StockTradingActionMessageCapture3).value = StockTradingActionMessageCapture3Holds
    /\ DecodePacket(StockTradingActionMessageCapture4).value = StockTradingActionMessageCapture4Holds
    /\ DecodePacket(StockTradingActionMessageCapture5).value = StockTradingActionMessageCapture5Holds
    /\ DecodePacket(SystemEventMessageCapture1).value = SystemEventMessageCapture1Holds
    /\ DecodePacket(SystemEventMessageCapture2).value = SystemEventMessageCapture2Holds
    /\ DecodePacket(SystemEventMessageCapture3).value = SystemEventMessageCapture3Holds

=============================================================================

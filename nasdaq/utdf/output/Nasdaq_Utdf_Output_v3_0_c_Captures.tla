---------------- MODULE Nasdaq_Utdf_Output_v3_0_c_Captures -----------------
(***************************************************************************)
(* Recorded National Association of Securities Dealers Automated           *)
(* Quotations (Nasdaq) Output v3.0.c packets, as the bytes they were       *)
(* captured as. Each one decodes, consumes the whole packet, and encodes   *)
(* back to exactly the bytes it was read from.                             *)
(***************************************************************************)
EXTENDS Nasdaq_Utdf_Output_v3_0_c

AuctionCollarMessageCapture ==
    << 48, 48, 48, 48, 49, 49, 49, 56, 53, 84, 0, 0, 0, 0, 0, 11,
       64, 184, 0, 1, 0, 69, 49, 65, 69, 81, 32, 24, 215, 89, 42, 72,
       103, 97, 14, 24, 215, 89, 42, 72, 101, 194, 15, 0, 0, 0, 24, 71,
       197, 7, 215, 65, 73, 78, 70, 32, 32, 32, 32, 32, 32, 32, 0, 0,
       0, 2, 0, 0, 0, 0, 1, 67, 202, 160, 0, 0, 0, 0, 1, 83,
       247, 64, 0, 0, 0, 0, 1, 8, 228, 128, 0 >>

CrossSroTradingActionMessageCapture ==
    << 48, 48, 48, 48, 49, 49, 49, 56, 53, 84, 0, 0, 0, 0, 0, 11,
       64, 183, 0, 1, 0, 59, 49, 65, 72, 81, 32, 24, 215, 89, 42, 72,
       101, 142, 215, 24, 215, 89, 42, 72, 100, 122, 116, 0, 0, 0, 24, 71,
       197, 0, 0, 65, 73, 78, 70, 32, 32, 32, 32, 32, 32, 32, 80, 0,
       0, 0, 1, 24, 215, 89, 42, 72, 100, 122, 116, 76, 85, 68, 80, 32,
       32 >>

FractionalAsOfTradeMessageCapture ==
    << 48, 48, 48, 48, 49, 49, 49, 56, 53, 84, 0, 0, 0, 0, 0, 24,
       125, 163, 0, 1, 0, 88, 49, 84, 81, 68, 81, 24, 215, 89, 62, 17,
       8, 228, 26, 24, 214, 132, 84, 104, 254, 208, 0, 0, 0, 0, 0, 0,
       108, 84, 237, 0, 0, 0, 0, 0, 0, 0, 0, 72, 69, 76, 80, 32,
       32, 32, 32, 32, 32, 32, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0,
       0, 0, 0, 188, 192, 80, 0, 0, 0, 7, 45, 202, 62, 64, 64, 32,
       85, 87, 88, 0, 0, 67, 24, 214, 132, 84, 104, 254, 208, 0 >>

FractionalTradeCancelErrorMessageCapture ==
    << 48, 48, 48, 48, 49, 49, 49, 56, 53, 84, 0, 0, 0, 0, 0, 24,
       137, 84, 0, 1, 0, 146, 49, 84, 79, 68, 78, 24, 215, 89, 122, 20,
       20, 198, 243, 24, 215, 86, 233, 125, 174, 56, 192, 0, 0, 0, 0, 0,
       1, 152, 5, 24, 215, 89, 122, 20, 4, 100, 100, 77, 65, 82, 65, 32,
       32, 32, 32, 32, 32, 32, 67, 0, 0, 0, 0, 0, 0, 2, 114, 0,
       0, 0, 0, 0, 211, 10, 144, 0, 0, 0, 0, 29, 205, 101, 0, 64,
       32, 84, 32, 32, 0, 0, 0, 0, 0, 0, 0, 213, 81, 96, 0, 0,
       0, 0, 0, 206, 37, 112, 0, 0, 0, 0, 0, 210, 87, 168, 0, 0,
       6, 49, 74, 183, 168, 248, 48, 68, 0, 0, 0, 0, 0, 212, 142, 16,
       0, 0, 0, 0, 0, 206, 37, 112, 0, 0, 0, 0, 0, 210, 87, 168,
       0, 0, 0, 149, 151, 60, 155, 40 >>

FractionalTradeReportMessageLongFormMessageCapture ==
    << 48, 48, 48, 48, 49, 49, 49, 56, 53, 84, 0, 0, 0, 0, 0, 8,
       180, 253, 0, 1, 0, 81, 49, 84, 78, 81, 32, 24, 215, 89, 38, 199,
       228, 61, 99, 24, 215, 89, 38, 199, 228, 1, 78, 0, 0, 0, 10, 196,
       12, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 82, 77, 83, 71, 87,
       32, 32, 32, 32, 32, 32, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0,
       0, 0, 0, 0, 140, 60, 0, 0, 0, 0, 6, 35, 167, 192, 64, 79,
       32, 88, 88, 0, 0, 55, 55 >>

FractionalTradeReportMessageShortFormMessageCapture ==
    << 48, 48, 48, 48, 49, 49, 49, 56, 53, 84, 0, 0, 0, 0, 0, 7,
       231, 62, 0, 1, 0, 67, 49, 84, 77, 81, 32, 24, 215, 89, 38, 199,
       222, 120, 35, 24, 215, 89, 38, 199, 222, 55, 202, 0, 0, 0, 10, 195,
       238, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 69, 79, 83, 69, 32,
       0, 0, 0, 0, 0, 0, 0, 186, 1, 151, 0, 0, 0, 0, 5, 245,
       225, 0, 64, 32, 84, 32, 32, 48, 48 >>

LimitUpLimitDownPriceBandMessageCapture ==
    << 48, 48, 48, 48, 49, 49, 49, 56, 53, 84, 0, 0, 0, 0, 0, 7,
       231, 72, 0, 1, 0, 65, 49, 65, 80, 69, 32, 24, 215, 89, 38, 199,
       255, 121, 240, 0, 0, 0, 0, 0, 0, 0, 0, 255, 255, 255, 255, 255,
       255, 255, 255, 67, 73, 78, 71, 32, 32, 32, 32, 32, 32, 32, 65, 24,
       215, 89, 38, 199, 255, 121, 240, 0, 0, 0, 0, 0, 72, 83, 160, 0,
       0, 0, 0, 0, 88, 128, 64 >>

MarketSessionOpenMessageCapture ==
    << 48, 48, 48, 48, 49, 49, 49, 56, 53, 84, 0, 0, 0, 0, 0, 20,
       169, 29, 0, 1, 0, 29, 49, 67, 79, 69, 32, 24, 215, 89, 38, 199,
       223, 114, 254, 0, 0, 0, 0, 0, 0, 0, 0, 255, 255, 255, 255, 255,
       255, 255, 255 >>

RegShoShortSalePriceTestRestrictedIndicatorMessageCapture ==
    << 48, 48, 48, 48, 49, 49, 49, 56, 53, 84, 0, 0, 0, 0, 0, 20,
       170, 33, 0, 1, 0, 41, 49, 65, 86, 81, 32, 24, 215, 89, 38, 200,
       242, 243, 217, 24, 215, 89, 38, 200, 240, 237, 248, 0, 0, 0, 10, 205,
       54, 0, 0, 75, 76, 88, 69, 82, 32, 32, 32, 32, 32, 32, 49 >>

Captures == { AuctionCollarMessageCapture, CrossSroTradingActionMessageCapture, FractionalAsOfTradeMessageCapture, FractionalTradeCancelErrorMessageCapture, FractionalTradeReportMessageLongFormMessageCapture, FractionalTradeReportMessageShortFormMessageCapture, LimitUpLimitDownPriceBandMessageCapture, MarketSessionOpenMessageCapture, RegShoShortSalePriceTestRestrictedIndicatorMessageCapture }

(* Every recorded packet reads, reads whole, and writes back unchanged *)
CapturesRoundTrip ==
    \A bytes \in Captures :
        LET read == DecodePacket(bytes)
        IN  /\ read.ok
            /\ read.rest = << >>
            /\ EncodePacket(read.value) = bytes

(* Every recorded packet is bytes *)
CapturesAreBytes == \A bytes \in Captures : \A i \in 1 .. Len(bytes) : bytes[i] \in Byte

=============================================================================

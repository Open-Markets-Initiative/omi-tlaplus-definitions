------------------ MODULE IexEquities_Tops_v1_66_Captures ------------------
(***************************************************************************)
(* Recorded Investors Exchange Top Of Book v1.66 packets, as the bytes     *)
(* they were captured as. Each one decodes, consumes the whole packet,     *)
(* encodes back to exactly the bytes it was read from, and holds the       *)
(* values another reader of the same model takes from those bytes.         *)
(***************************************************************************)
EXTENDS IexEquities_Tops_v1_66

AuctionInformationMessageCapture ==
    << 1, 0, 3, 128, 1, 0, 0, 0, 0, 0, 195, 77, 82, 0, 1, 0,
       215, 251, 185, 0, 0, 0, 0, 0, 99, 150, 4, 0, 0, 0, 0, 0,
       107, 189, 176, 19, 247, 182, 222, 23, 80, 0, 65, 79, 158, 3, 164, 19,
       247, 182, 222, 23, 90, 69, 88, 73, 84, 32, 32, 32, 208, 7, 0, 0,
       160, 134, 1, 0, 0, 0, 0, 0, 160, 134, 1, 0, 0, 0, 0, 0,
       0, 0, 0, 0, 78, 0, 88, 82, 133, 102, 160, 134, 1, 0, 0, 0,
       0, 0, 160, 134, 1, 0, 0, 0, 0, 0, 144, 95, 1, 0, 0, 0,
       0, 0, 176, 173, 1, 0, 0, 0, 0, 0 >>

QuoteUpdateMessageCapture ==
    << 1, 0, 3, 128, 1, 0, 0, 0, 0, 0, 195, 77, 44, 0, 1, 0,
       83, 220, 21, 0, 0, 0, 0, 0, 43, 217, 0, 0, 0, 0, 0, 0,
       71, 119, 46, 202, 41, 178, 222, 23, 42, 0, 81, 64, 171, 117, 9, 202,
       41, 178, 222, 23, 67, 82, 71, 89, 32, 32, 32, 32, 0, 0, 0, 0,
       0, 0, 0, 0, 0, 0, 0, 0, 236, 32, 2, 0, 0, 0, 0, 0,
       125, 0, 0, 0 >>

RetailLiquidityIndicatorMessageCapture ==
    << 1, 0, 3, 128, 1, 0, 0, 0, 0, 0, 195, 77, 20, 0, 1, 0,
       123, 25, 201, 0, 0, 0, 0, 0, 66, 237, 4, 0, 0, 0, 0, 0,
       197, 10, 255, 7, 19, 183, 222, 23, 18, 0, 73, 65, 21, 64, 56, 4,
       19, 183, 222, 23, 85, 68, 79, 87, 32, 32, 32, 32 >>

ShortSalePriceTestStatusMessageCapture ==
    << 1, 0, 3, 128, 1, 0, 0, 0, 0, 0, 195, 77, 21, 0, 1, 0,
       151, 191, 21, 0, 0, 0, 0, 0, 205, 215, 0, 0, 0, 0, 0, 0,
       87, 145, 178, 205, 106, 176, 222, 23, 19, 0, 80, 1, 87, 145, 178, 205,
       106, 176, 222, 23, 70, 71, 73, 32, 32, 32, 32, 32, 78 >>

SystemEventMessageCapture ==
    << 1, 0, 3, 128, 1, 0, 0, 0, 0, 0, 195, 77, 12, 0, 1, 0,
       71, 220, 21, 0, 0, 0, 0, 0, 42, 217, 0, 0, 0, 0, 0, 0,
       205, 162, 235, 186, 41, 178, 222, 23, 10, 0, 83, 83, 205, 162, 235, 186,
       41, 178, 222, 23 >>

TradeReportMessageCapture ==
    << 1, 0, 3, 128, 1, 0, 0, 0, 0, 0, 195, 77, 40, 0, 1, 0,
       143, 222, 21, 0, 0, 0, 0, 0, 56, 217, 0, 0, 0, 0, 0, 0,
       196, 243, 59, 241, 41, 178, 222, 23, 38, 0, 84, 64, 223, 152, 18, 241,
       41, 178, 222, 23, 76, 65, 67, 32, 32, 32, 32, 32, 100, 0, 0, 0,
       156, 99, 0, 0, 0, 0, 0, 0, 165, 249, 23, 0, 0, 0, 0, 0 >>

TradingStatusMessageCapture ==
    << 1, 0, 3, 128, 1, 0, 0, 0, 0, 0, 195, 77, 24, 0, 1, 0,
       173, 196, 21, 0, 0, 0, 0, 0, 11, 216, 0, 0, 0, 0, 0, 0,
       222, 255, 139, 206, 106, 176, 222, 23, 22, 0, 72, 72, 222, 255, 139, 206,
       106, 176, 222, 23, 65, 83, 76, 78, 32, 32, 32, 32, 78, 65, 32, 32 >>

Captures == { AuctionInformationMessageCapture, QuoteUpdateMessageCapture, RetailLiquidityIndicatorMessageCapture, ShortSalePriceTestStatusMessageCapture, SystemEventMessageCapture, TradeReportMessageCapture, TradingStatusMessageCapture }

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

AuctionInformationMessageCaptureHolds ==
    [ version |-> <<1>>,
      reserved |-> <<0>>,
      messageProtocolId |-> <<3, 128>>,
      channelId |-> <<1, 0, 0, 0>>,
      sessionId |-> <<0, 0, 195, 77>>,
      streamOffset |-> <<215, 251, 185, 0, 0, 0, 0, 0>>,
      firstMessageSequenceNumber |-> <<99, 150, 4, 0, 0, 0, 0, 0>>,
      sendTime |-> <<107, 189, 176, 19, 247, 182, 222, 23>>,
      message |-> << [ messageData |-> [ tag |-> 65,
                                         body |-> [ auctionType |-> <<79>>,
                                                    timestamp |-> <<158, 3, 164, 19, 247, 182, 222, 23>>,
                                                    symbol |-> <<90, 69, 88, 73, 84, 32, 32, 32>>,
                                                    pairedShares |-> <<208, 7, 0, 0>>,
                                                    referencePrice |-> <<160, 134, 1, 0, 0, 0, 0, 0>>,
                                                    indicativeClearingPrice |-> <<160, 134, 1, 0, 0, 0, 0, 0>>,
                                                    imbalanceShares |-> <<0, 0, 0, 0>>,
                                                    imbalanceSide |-> <<78>>,
                                                    extensionNumber |-> <<0>>,
                                                    scheduledAuctionTime |-> <<88, 82, 133, 102>>,
                                                    auctionBookClearingPrice |-> <<160, 134, 1, 0, 0, 0, 0, 0>>,
                                                    collarReferencePrice |-> <<160, 134, 1, 0, 0, 0, 0, 0>>,
                                                    lowerAuctionCollar |-> <<144, 95, 1, 0, 0, 0, 0, 0>>,
                                                    upperAuctionCollar |-> <<176, 173, 1, 0, 0, 0, 0, 0>> ] ] ] >> ]

QuoteUpdateMessageCaptureHolds ==
    [ version |-> <<1>>,
      reserved |-> <<0>>,
      messageProtocolId |-> <<3, 128>>,
      channelId |-> <<1, 0, 0, 0>>,
      sessionId |-> <<0, 0, 195, 77>>,
      streamOffset |-> <<83, 220, 21, 0, 0, 0, 0, 0>>,
      firstMessageSequenceNumber |-> <<43, 217, 0, 0, 0, 0, 0, 0>>,
      sendTime |-> <<71, 119, 46, 202, 41, 178, 222, 23>>,
      message |-> << [ messageData |-> [ tag |-> 81,
                                         body |-> [ quoteUpdateFlags |-> <<64>>,
                                                    timestamp |-> <<171, 117, 9, 202, 41, 178, 222, 23>>,
                                                    symbol |-> <<67, 82, 71, 89, 32, 32, 32, 32>>,
                                                    bidSize |-> <<0, 0, 0, 0>>,
                                                    bidPrice |-> <<0, 0, 0, 0, 0, 0, 0, 0>>,
                                                    askPrice |-> <<236, 32, 2, 0, 0, 0, 0, 0>>,
                                                    askSize |-> <<125, 0, 0, 0>> ] ] ] >> ]

RetailLiquidityIndicatorMessageCaptureHolds ==
    [ version |-> <<1>>,
      reserved |-> <<0>>,
      messageProtocolId |-> <<3, 128>>,
      channelId |-> <<1, 0, 0, 0>>,
      sessionId |-> <<0, 0, 195, 77>>,
      streamOffset |-> <<123, 25, 201, 0, 0, 0, 0, 0>>,
      firstMessageSequenceNumber |-> <<66, 237, 4, 0, 0, 0, 0, 0>>,
      sendTime |-> <<197, 10, 255, 7, 19, 183, 222, 23>>,
      message |-> << [ messageData |-> [ tag |-> 73,
                                         body |-> [ retailLiquidityIndicator |-> <<65>>,
                                                    timestamp |-> <<21, 64, 56, 4, 19, 183, 222, 23>>,
                                                    symbol |-> <<85, 68, 79, 87, 32, 32, 32, 32>> ] ] ] >> ]

ShortSalePriceTestStatusMessageCaptureHolds ==
    [ version |-> <<1>>,
      reserved |-> <<0>>,
      messageProtocolId |-> <<3, 128>>,
      channelId |-> <<1, 0, 0, 0>>,
      sessionId |-> <<0, 0, 195, 77>>,
      streamOffset |-> <<151, 191, 21, 0, 0, 0, 0, 0>>,
      firstMessageSequenceNumber |-> <<205, 215, 0, 0, 0, 0, 0, 0>>,
      sendTime |-> <<87, 145, 178, 205, 106, 176, 222, 23>>,
      message |-> << [ messageData |-> [ tag |-> 80,
                                         body |-> [ shortSalePriceTestStatus |-> <<1>>,
                                                    timestamp |-> <<87, 145, 178, 205, 106, 176, 222, 23>>,
                                                    symbol |-> <<70, 71, 73, 32, 32, 32, 32, 32>>,
                                                    detail |-> <<78>> ] ] ] >> ]

SystemEventMessageCaptureHolds ==
    [ version |-> <<1>>,
      reserved |-> <<0>>,
      messageProtocolId |-> <<3, 128>>,
      channelId |-> <<1, 0, 0, 0>>,
      sessionId |-> <<0, 0, 195, 77>>,
      streamOffset |-> <<71, 220, 21, 0, 0, 0, 0, 0>>,
      firstMessageSequenceNumber |-> <<42, 217, 0, 0, 0, 0, 0, 0>>,
      sendTime |-> <<205, 162, 235, 186, 41, 178, 222, 23>>,
      message |-> << [ messageData |-> [ tag |-> 83,
                                         body |-> [ systemEvent |-> <<83>>, timestamp |-> <<205, 162, 235, 186, 41, 178, 222, 23>> ] ] ] >> ]

TradeReportMessageCaptureHolds ==
    [ version |-> <<1>>,
      reserved |-> <<0>>,
      messageProtocolId |-> <<3, 128>>,
      channelId |-> <<1, 0, 0, 0>>,
      sessionId |-> <<0, 0, 195, 77>>,
      streamOffset |-> <<143, 222, 21, 0, 0, 0, 0, 0>>,
      firstMessageSequenceNumber |-> <<56, 217, 0, 0, 0, 0, 0, 0>>,
      sendTime |-> <<196, 243, 59, 241, 41, 178, 222, 23>>,
      message |-> << [ messageData |-> [ tag |-> 84,
                                         body |-> [ saleConditionFlags |-> <<64>>,
                                                    timestamp |-> <<223, 152, 18, 241, 41, 178, 222, 23>>,
                                                    symbol |-> <<76, 65, 67, 32, 32, 32, 32, 32>>,
                                                    size |-> <<100, 0, 0, 0>>,
                                                    price |-> <<156, 99, 0, 0, 0, 0, 0, 0>>,
                                                    tradeId |-> <<165, 249, 23, 0, 0, 0, 0, 0>> ] ] ] >> ]

TradingStatusMessageCaptureHolds ==
    [ version |-> <<1>>,
      reserved |-> <<0>>,
      messageProtocolId |-> <<3, 128>>,
      channelId |-> <<1, 0, 0, 0>>,
      sessionId |-> <<0, 0, 195, 77>>,
      streamOffset |-> <<173, 196, 21, 0, 0, 0, 0, 0>>,
      firstMessageSequenceNumber |-> <<11, 216, 0, 0, 0, 0, 0, 0>>,
      sendTime |-> <<222, 255, 139, 206, 106, 176, 222, 23>>,
      message |-> << [ messageData |-> [ tag |-> 72,
                                         body |-> [ tradingStatus |-> <<72>>,
                                                    timestamp |-> <<222, 255, 139, 206, 106, 176, 222, 23>>,
                                                    symbol |-> <<65, 83, 76, 78, 32, 32, 32, 32>>,
                                                    reason |-> <<78, 65, 32, 32>> ] ] ] >> ]

(* Every recorded packet holds what the model's parser reads from it, apart from this module *)
CapturesHoldValues ==
    /\ DecodePacket(AuctionInformationMessageCapture).value = AuctionInformationMessageCaptureHolds
    /\ DecodePacket(QuoteUpdateMessageCapture).value = QuoteUpdateMessageCaptureHolds
    /\ DecodePacket(RetailLiquidityIndicatorMessageCapture).value = RetailLiquidityIndicatorMessageCaptureHolds
    /\ DecodePacket(ShortSalePriceTestStatusMessageCapture).value = ShortSalePriceTestStatusMessageCaptureHolds
    /\ DecodePacket(SystemEventMessageCapture).value = SystemEventMessageCaptureHolds
    /\ DecodePacket(TradeReportMessageCapture).value = TradeReportMessageCaptureHolds
    /\ DecodePacket(TradingStatusMessageCapture).value = TradingStatusMessageCaptureHolds

=============================================================================

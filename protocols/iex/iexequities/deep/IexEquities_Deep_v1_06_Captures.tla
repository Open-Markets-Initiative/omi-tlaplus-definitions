------------------ MODULE IexEquities_Deep_v1_06_Captures ------------------
(***************************************************************************)
(* Recorded Investors Exchange Depth Of Book v1.06 packets, as the bytes   *)
(* they were captured as. Each one decodes, consumes the whole packet,     *)
(* encodes back to exactly the bytes it was read from, and holds the       *)
(* values another reader of the same model takes from those bytes.         *)
(***************************************************************************)
EXTENDS IexEquities_Deep_v1_06

AuctionInformationMessageCapture ==
    << 1, 0, 4, 128, 1, 0, 0, 0, 0, 0, 221, 72, 82, 0, 1, 0,
       97, 181, 94, 0, 0, 0, 0, 0, 252, 17, 3, 0, 0, 0, 0, 0,
       227, 186, 30, 124, 125, 206, 93, 22, 80, 0, 65, 79, 5, 243, 240, 123,
       125, 206, 93, 22, 90, 73, 69, 88, 84, 32, 32, 32, 208, 7, 0, 0,
       16, 39, 0, 0, 0, 0, 0, 0, 16, 39, 0, 0, 0, 0, 0, 0,
       0, 0, 0, 0, 78, 0, 104, 39, 16, 96, 16, 39, 0, 0, 0, 0,
       0, 0, 16, 39, 0, 0, 0, 0, 0, 0, 136, 19, 0, 0, 0, 0,
       0, 0, 152, 58, 0, 0, 0, 0, 0, 0 >>

HeartbeatCapture ==
    << 1, 0, 4, 128, 1, 0, 0, 0, 0, 0, 221, 72, 0, 0, 0, 0,
       0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0,
       189, 68, 70, 95, 90, 199, 93, 22 >>

OfficialPriceMessageCapture ==
    << 1, 0, 4, 128, 1, 0, 0, 0, 0, 0, 221, 72, 28, 0, 1, 0,
       153, 55, 100, 0, 0, 0, 0, 0, 129, 61, 3, 0, 0, 0, 0, 0,
       103, 49, 147, 108, 153, 206, 93, 22, 26, 0, 88, 81, 103, 49, 147, 108,
       153, 206, 93, 22, 90, 69, 88, 73, 84, 32, 32, 32, 160, 134, 1, 0,
       0, 0, 0, 0 >>

PriceLevelBuyUpdateMessageCapture ==
    << 1, 0, 4, 128, 1, 0, 0, 0, 0, 0, 221, 72, 32, 0, 1, 0,
       209, 175, 9, 0, 0, 0, 0, 0, 122, 114, 0, 0, 0, 0, 0, 0,
       217, 64, 191, 45, 176, 201, 93, 22, 30, 0, 56, 1, 70, 39, 186, 43,
       176, 201, 93, 22, 73, 80, 79, 69, 32, 32, 32, 32, 100, 0, 0, 0,
       8, 195, 2, 0, 0, 0, 0, 0 >>

PriceLevelSellUpdateMessageCapture ==
    << 1, 0, 4, 128, 1, 0, 0, 0, 0, 0, 221, 72, 32, 0, 1, 0,
       177, 175, 9, 0, 0, 0, 0, 0, 121, 114, 0, 0, 0, 0, 0, 0,
       142, 125, 115, 45, 176, 201, 93, 22, 30, 0, 53, 1, 238, 38, 72, 44,
       176, 201, 93, 22, 76, 84, 72, 77, 32, 32, 32, 32, 100, 0, 0, 0,
       112, 130, 3, 0, 0, 0, 0, 0 >>

SecurityEventMessageCapture ==
    << 1, 0, 4, 128, 1, 0, 0, 0, 0, 0, 221, 72, 20, 0, 1, 0,
       169, 190, 99, 0, 0, 0, 0, 0, 17, 56, 3, 0, 0, 0, 0, 0,
       112, 176, 234, 107, 153, 206, 93, 22, 18, 0, 69, 79, 215, 123, 177, 107,
       153, 206, 93, 22, 66, 68, 71, 69, 32, 32, 32, 32 >>

ShortSalePriceTestStatusMessageCapture ==
    << 1, 0, 4, 128, 1, 0, 0, 0, 0, 0, 221, 72, 21, 0, 1, 0,
       154, 150, 9, 0, 0, 0, 0, 0, 74, 113, 0, 0, 0, 0, 0, 0,
       2, 101, 132, 131, 113, 199, 93, 22, 19, 0, 80, 1, 218, 76, 132, 131,
       113, 199, 93, 22, 65, 77, 80, 69, 32, 32, 32, 32, 78 >>

SystemEventMessageCapture ==
    << 1, 0, 4, 128, 1, 0, 0, 0, 0, 0, 221, 72, 12, 0, 1, 0,
       165, 175, 9, 0, 0, 0, 0, 0, 120, 114, 0, 0, 0, 0, 0, 0,
       57, 136, 64, 35, 176, 201, 93, 22, 10, 0, 83, 83, 57, 136, 64, 35,
       176, 201, 93, 22 >>

TradeReportMessageCapture ==
    << 1, 0, 4, 128, 1, 0, 0, 0, 0, 0, 221, 72, 40, 0, 1, 0,
       209, 195, 9, 0, 0, 0, 0, 0, 26, 115, 0, 0, 0, 0, 0, 0,
       127, 63, 248, 88, 176, 201, 93, 22, 38, 0, 84, 64, 237, 70, 219, 88,
       176, 201, 93, 22, 65, 77, 67, 32, 32, 32, 32, 32, 105, 0, 0, 0,
       72, 188, 0, 0, 0, 0, 0, 0, 64, 36, 36, 0, 0, 0, 0, 0 >>

TradingStatusMessageCapture ==
    << 1, 0, 4, 128, 1, 0, 0, 0, 0, 0, 221, 72, 24, 0, 1, 0,
       117, 154, 9, 0, 0, 0, 0, 0, 121, 113, 0, 0, 0, 0, 0, 0,
       182, 51, 38, 134, 113, 199, 93, 22, 22, 0, 72, 72, 182, 51, 38, 134,
       113, 199, 93, 22, 69, 73, 68, 88, 32, 32, 32, 32, 78, 65, 32, 32 >>

Captures == { AuctionInformationMessageCapture, HeartbeatCapture, OfficialPriceMessageCapture, PriceLevelBuyUpdateMessageCapture, PriceLevelSellUpdateMessageCapture, SecurityEventMessageCapture, ShortSalePriceTestStatusMessageCapture, SystemEventMessageCapture, TradeReportMessageCapture, TradingStatusMessageCapture }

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
      messageProtocolId |-> <<4, 128>>,
      channelId |-> <<1, 0, 0, 0>>,
      sessionId |-> <<0, 0, 221, 72>>,
      streamOffset |-> <<97, 181, 94, 0, 0, 0, 0, 0>>,
      firstMessageSequenceNumber |-> <<252, 17, 3, 0, 0, 0, 0, 0>>,
      sendTime |-> <<227, 186, 30, 124, 125, 206, 93, 22>>,
      message |-> << [ messageData |-> [ tag |-> 65,
                                         body |-> [ auctionType |-> <<79>>,
                                                    timestamp |-> <<5, 243, 240, 123, 125, 206, 93, 22>>,
                                                    symbol |-> <<90, 73, 69, 88, 84, 32, 32, 32>>,
                                                    pairedShares |-> <<208, 7, 0, 0>>,
                                                    referencePrice |-> <<16, 39, 0, 0, 0, 0, 0, 0>>,
                                                    indicativeClearingPrice |-> <<16, 39, 0, 0, 0, 0, 0, 0>>,
                                                    imbalanceShares |-> <<0, 0, 0, 0>>,
                                                    imbalanceSide |-> <<78>>,
                                                    extensionNumber |-> <<0>>,
                                                    scheduledAuctionTime |-> <<104, 39, 16, 96>>,
                                                    auctionBookClearingPrice |-> <<16, 39, 0, 0, 0, 0, 0, 0>>,
                                                    collarReferencePrice |-> <<16, 39, 0, 0, 0, 0, 0, 0>>,
                                                    lowerAuctionCollar |-> <<136, 19, 0, 0, 0, 0, 0, 0>>,
                                                    upperAuctionCollar |-> <<152, 58, 0, 0, 0, 0, 0, 0>> ] ] ] >> ]

HeartbeatCaptureHolds ==
    [ version |-> <<1>>,
      reserved |-> <<0>>,
      messageProtocolId |-> <<4, 128>>,
      channelId |-> <<1, 0, 0, 0>>,
      sessionId |-> <<0, 0, 221, 72>>,
      streamOffset |-> <<0, 0, 0, 0, 0, 0, 0, 0>>,
      firstMessageSequenceNumber |-> <<1, 0, 0, 0, 0, 0, 0, 0>>,
      sendTime |-> <<189, 68, 70, 95, 90, 199, 93, 22>>,
      message |-> << >> ]

OfficialPriceMessageCaptureHolds ==
    [ version |-> <<1>>,
      reserved |-> <<0>>,
      messageProtocolId |-> <<4, 128>>,
      channelId |-> <<1, 0, 0, 0>>,
      sessionId |-> <<0, 0, 221, 72>>,
      streamOffset |-> <<153, 55, 100, 0, 0, 0, 0, 0>>,
      firstMessageSequenceNumber |-> <<129, 61, 3, 0, 0, 0, 0, 0>>,
      sendTime |-> <<103, 49, 147, 108, 153, 206, 93, 22>>,
      message |-> << [ messageData |-> [ tag |-> 88,
                                         body |-> [ priceType |-> <<81>>,
                                                    timestamp |-> <<103, 49, 147, 108, 153, 206, 93, 22>>,
                                                    symbol |-> <<90, 69, 88, 73, 84, 32, 32, 32>>,
                                                    officialPrice |-> <<160, 134, 1, 0, 0, 0, 0, 0>> ] ] ] >> ]

PriceLevelBuyUpdateMessageCaptureHolds ==
    [ version |-> <<1>>,
      reserved |-> <<0>>,
      messageProtocolId |-> <<4, 128>>,
      channelId |-> <<1, 0, 0, 0>>,
      sessionId |-> <<0, 0, 221, 72>>,
      streamOffset |-> <<209, 175, 9, 0, 0, 0, 0, 0>>,
      firstMessageSequenceNumber |-> <<122, 114, 0, 0, 0, 0, 0, 0>>,
      sendTime |-> <<217, 64, 191, 45, 176, 201, 93, 22>>,
      message |-> << [ messageData |-> [ tag |-> 56,
                                         body |-> [ eventFlags |-> <<1>>,
                                                    timestamp |-> <<70, 39, 186, 43, 176, 201, 93, 22>>,
                                                    symbol |-> <<73, 80, 79, 69, 32, 32, 32, 32>>,
                                                    size |-> <<100, 0, 0, 0>>,
                                                    price |-> <<8, 195, 2, 0, 0, 0, 0, 0>> ] ] ] >> ]

PriceLevelSellUpdateMessageCaptureHolds ==
    [ version |-> <<1>>,
      reserved |-> <<0>>,
      messageProtocolId |-> <<4, 128>>,
      channelId |-> <<1, 0, 0, 0>>,
      sessionId |-> <<0, 0, 221, 72>>,
      streamOffset |-> <<177, 175, 9, 0, 0, 0, 0, 0>>,
      firstMessageSequenceNumber |-> <<121, 114, 0, 0, 0, 0, 0, 0>>,
      sendTime |-> <<142, 125, 115, 45, 176, 201, 93, 22>>,
      message |-> << [ messageData |-> [ tag |-> 53,
                                         body |-> [ eventFlags |-> <<1>>,
                                                    timestamp |-> <<238, 38, 72, 44, 176, 201, 93, 22>>,
                                                    symbol |-> <<76, 84, 72, 77, 32, 32, 32, 32>>,
                                                    size |-> <<100, 0, 0, 0>>,
                                                    price |-> <<112, 130, 3, 0, 0, 0, 0, 0>> ] ] ] >> ]

SecurityEventMessageCaptureHolds ==
    [ version |-> <<1>>,
      reserved |-> <<0>>,
      messageProtocolId |-> <<4, 128>>,
      channelId |-> <<1, 0, 0, 0>>,
      sessionId |-> <<0, 0, 221, 72>>,
      streamOffset |-> <<169, 190, 99, 0, 0, 0, 0, 0>>,
      firstMessageSequenceNumber |-> <<17, 56, 3, 0, 0, 0, 0, 0>>,
      sendTime |-> <<112, 176, 234, 107, 153, 206, 93, 22>>,
      message |-> << [ messageData |-> [ tag |-> 69,
                                         body |-> [ securityEvent |-> <<79>>,
                                                    timestamp |-> <<215, 123, 177, 107, 153, 206, 93, 22>>,
                                                    symbol |-> <<66, 68, 71, 69, 32, 32, 32, 32>> ] ] ] >> ]

ShortSalePriceTestStatusMessageCaptureHolds ==
    [ version |-> <<1>>,
      reserved |-> <<0>>,
      messageProtocolId |-> <<4, 128>>,
      channelId |-> <<1, 0, 0, 0>>,
      sessionId |-> <<0, 0, 221, 72>>,
      streamOffset |-> <<154, 150, 9, 0, 0, 0, 0, 0>>,
      firstMessageSequenceNumber |-> <<74, 113, 0, 0, 0, 0, 0, 0>>,
      sendTime |-> <<2, 101, 132, 131, 113, 199, 93, 22>>,
      message |-> << [ messageData |-> [ tag |-> 80,
                                         body |-> [ shortSalePriceTestStatus |-> <<1>>,
                                                    timestamp |-> <<218, 76, 132, 131, 113, 199, 93, 22>>,
                                                    symbol |-> <<65, 77, 80, 69, 32, 32, 32, 32>>,
                                                    detail |-> <<78>> ] ] ] >> ]

SystemEventMessageCaptureHolds ==
    [ version |-> <<1>>,
      reserved |-> <<0>>,
      messageProtocolId |-> <<4, 128>>,
      channelId |-> <<1, 0, 0, 0>>,
      sessionId |-> <<0, 0, 221, 72>>,
      streamOffset |-> <<165, 175, 9, 0, 0, 0, 0, 0>>,
      firstMessageSequenceNumber |-> <<120, 114, 0, 0, 0, 0, 0, 0>>,
      sendTime |-> <<57, 136, 64, 35, 176, 201, 93, 22>>,
      message |-> << [ messageData |-> [ tag |-> 83,
                                         body |-> [ systemEvent |-> <<83>>, timestamp |-> <<57, 136, 64, 35, 176, 201, 93, 22>> ] ] ] >> ]

TradeReportMessageCaptureHolds ==
    [ version |-> <<1>>,
      reserved |-> <<0>>,
      messageProtocolId |-> <<4, 128>>,
      channelId |-> <<1, 0, 0, 0>>,
      sessionId |-> <<0, 0, 221, 72>>,
      streamOffset |-> <<209, 195, 9, 0, 0, 0, 0, 0>>,
      firstMessageSequenceNumber |-> <<26, 115, 0, 0, 0, 0, 0, 0>>,
      sendTime |-> <<127, 63, 248, 88, 176, 201, 93, 22>>,
      message |-> << [ messageData |-> [ tag |-> 84,
                                         body |-> [ saleConditionFlags |-> <<64>>,
                                                    timestamp |-> <<237, 70, 219, 88, 176, 201, 93, 22>>,
                                                    symbol |-> <<65, 77, 67, 32, 32, 32, 32, 32>>,
                                                    size |-> <<105, 0, 0, 0>>,
                                                    price |-> <<72, 188, 0, 0, 0, 0, 0, 0>>,
                                                    tradeId |-> <<64, 36, 36, 0, 0, 0, 0, 0>> ] ] ] >> ]

TradingStatusMessageCaptureHolds ==
    [ version |-> <<1>>,
      reserved |-> <<0>>,
      messageProtocolId |-> <<4, 128>>,
      channelId |-> <<1, 0, 0, 0>>,
      sessionId |-> <<0, 0, 221, 72>>,
      streamOffset |-> <<117, 154, 9, 0, 0, 0, 0, 0>>,
      firstMessageSequenceNumber |-> <<121, 113, 0, 0, 0, 0, 0, 0>>,
      sendTime |-> <<182, 51, 38, 134, 113, 199, 93, 22>>,
      message |-> << [ messageData |-> [ tag |-> 72,
                                         body |-> [ tradingStatus |-> <<72>>,
                                                    timestamp |-> <<182, 51, 38, 134, 113, 199, 93, 22>>,
                                                    symbol |-> <<69, 73, 68, 88, 32, 32, 32, 32>>,
                                                    reason |-> <<78, 65, 32, 32>> ] ] ] >> ]

(* Every recorded packet holds what the model's parser reads from it, apart from this module *)
CapturesHoldValues ==
    /\ DecodePacket(AuctionInformationMessageCapture).value = AuctionInformationMessageCaptureHolds
    /\ DecodePacket(HeartbeatCapture).value = HeartbeatCaptureHolds
    /\ DecodePacket(OfficialPriceMessageCapture).value = OfficialPriceMessageCaptureHolds
    /\ DecodePacket(PriceLevelBuyUpdateMessageCapture).value = PriceLevelBuyUpdateMessageCaptureHolds
    /\ DecodePacket(PriceLevelSellUpdateMessageCapture).value = PriceLevelSellUpdateMessageCaptureHolds
    /\ DecodePacket(SecurityEventMessageCapture).value = SecurityEventMessageCaptureHolds
    /\ DecodePacket(ShortSalePriceTestStatusMessageCapture).value = ShortSalePriceTestStatusMessageCaptureHolds
    /\ DecodePacket(SystemEventMessageCapture).value = SystemEventMessageCaptureHolds
    /\ DecodePacket(TradeReportMessageCapture).value = TradeReportMessageCaptureHolds
    /\ DecodePacket(TradingStatusMessageCapture).value = TradingStatusMessageCaptureHolds

=============================================================================

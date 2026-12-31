-------------- MODULE ArcaOptions_ComplexFeed_v1_0_h_Captures --------------
(***************************************************************************)
(* Recorded New York Stock Exchange Complex Feed v1.0.h packets, as the    *)
(* bytes they were captured as. Each one decodes, consumes the whole       *)
(* packet, encodes back to exactly the bytes it was read from, and holds   *)
(* the values another reader of the same model takes from those bytes.     *)
(***************************************************************************)
EXTENDS ArcaOptions_ComplexFeed_v1_0_h

ComplexSeriesIndexMappingMessageCapture ==
    << 111, 0, 11, 4, 238, 135, 3, 0, 240, 68, 238, 99, 0, 58, 203, 0,
       29, 0, 60, 0, 148, 226, 143, 81, 4, 0, 60, 2, 0, 195, 231, 124,
       2, 1, 0, 66, 79, 197, 231, 124, 2, 1, 0, 83, 79, 20, 0, 32,
       0, 240, 68, 238, 99, 0, 112, 202, 0, 148, 226, 143, 81, 1, 0, 0,
       0, 23, 0, 51, 0, 240, 68, 238, 99, 0, 112, 202, 0, 148, 226, 143,
       81, 1, 0, 0, 0, 66, 79, 126, 23, 0, 51, 0, 240, 68, 238, 99,
       0, 112, 202, 0, 148, 226, 143, 81, 2, 0, 0, 0, 79, 79, 126 >>

OptionsQuoteMessageCapture ==
    << 58, 0, 11, 1, 242, 135, 3, 0, 240, 68, 238, 99, 0, 186, 203, 0,
       42, 0, 84, 1, 0, 162, 203, 0, 148, 226, 143, 81, 3, 0, 0, 0,
       100, 50, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0,
       49, 0, 0, 0, 0, 0, 0, 0, 0, 0 >>

OptionsStatusMessageCapture ==
    << 111, 0, 11, 4, 238, 135, 3, 0, 240, 68, 238, 99, 0, 58, 203, 0,
       29, 0, 60, 0, 148, 226, 143, 81, 4, 0, 60, 2, 0, 195, 231, 124,
       2, 1, 0, 66, 79, 197, 231, 124, 2, 1, 0, 83, 79, 20, 0, 32,
       0, 240, 68, 238, 99, 0, 112, 202, 0, 148, 226, 143, 81, 1, 0, 0,
       0, 23, 0, 51, 0, 240, 68, 238, 99, 0, 112, 202, 0, 148, 226, 143,
       81, 1, 0, 0, 0, 66, 79, 126, 23, 0, 51, 0, 240, 68, 238, 99,
       0, 112, 202, 0, 148, 226, 143, 81, 2, 0, 0, 0, 79, 79, 126 >>

OptionsTradeMessageCapture ==
    << 52, 0, 11, 1, 177, 224, 0, 0, 240, 68, 238, 99, 0, 241, 45, 47,
       36, 0, 64, 1, 240, 68, 238, 99, 0, 145, 45, 47, 246, 50, 140, 81,
       9, 0, 0, 0, 15, 92, 89, 0, 44, 207, 255, 255, 40, 0, 0, 0,
       106, 32, 0, 32 >>

SourceTimeReferenceMessageCapture ==
    << 74, 0, 11, 2, 80, 189, 8, 0, 240, 68, 238, 99, 0, 198, 85, 0,
       16, 0, 2, 0, 51, 0, 0, 0, 0, 0, 0, 0, 240, 68, 238, 99,
       42, 0, 84, 1, 0, 60, 85, 0, 45, 117, 138, 81, 106, 0, 0, 0,
       0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0,
       49, 0, 0, 0, 0, 0, 0, 0, 0, 0 >>

SymbolClearMessageCapture ==
    << 111, 0, 11, 4, 238, 135, 3, 0, 240, 68, 238, 99, 0, 58, 203, 0,
       29, 0, 60, 0, 148, 226, 143, 81, 4, 0, 60, 2, 0, 195, 231, 124,
       2, 1, 0, 66, 79, 197, 231, 124, 2, 1, 0, 83, 79, 20, 0, 32,
       0, 240, 68, 238, 99, 0, 112, 202, 0, 148, 226, 143, 81, 1, 0, 0,
       0, 23, 0, 51, 0, 240, 68, 238, 99, 0, 112, 202, 0, 148, 226, 143,
       81, 1, 0, 0, 0, 66, 79, 126, 23, 0, 51, 0, 240, 68, 238, 99,
       0, 112, 202, 0, 148, 226, 143, 81, 2, 0, 0, 0, 79, 79, 126 >>

Captures == { ComplexSeriesIndexMappingMessageCapture, OptionsQuoteMessageCapture, OptionsStatusMessageCapture, OptionsTradeMessageCapture, SourceTimeReferenceMessageCapture, SymbolClearMessageCapture }

(* Every recorded packet reads, reads whole, and writes back unchanged *)
CapturesRoundTrip ==
    \A bytes \in Captures :
        LET read == DecodePacket(bytes)
        IN  /\ read.ok
            /\ read.rest = << >>
            /\ EncodePacket(read.value) = bytes

(* Every recorded packet is bytes *)
CapturesAreBytes == \A bytes \in Captures : \A i \in 1 .. Len(bytes) : bytes[i] \in Byte

(* The model's parser reads no value from these, which are held to the bytes that lie there: Reserved 1, Second Reserved 1, Third Reserved 1 *)

ComplexSeriesIndexMappingMessageCaptureHolds ==
    [ pktSize |-> <<111, 0>>,
      deliveryFlag |-> 11,
      seqNum |-> <<238, 135, 3, 0>>,
      sendTime |-> [ seconds |-> <<240, 68, 238, 99>>, nanoseconds |-> <<0, 58, 203, 0>> ],
      message |-> << [ payload |-> [ tag |-> 60,
                                     body |-> [ seriesIndex |-> <<148, 226, 143, 81>>,
                                                marketId |-> <<4, 0>>,
                                                systemId |-> <<60>>,
                                                complexSeriesIndexMappingLeg |-> << [ symbolIndex |-> <<195, 231, 124, 2>>,
                                                                                      legRatioQty |-> <<1, 0>>,
                                                                                      legSide |-> <<66>>,
                                                                                      legSecurityType |-> <<79>> ],
                                                                                    [ symbolIndex |-> <<197, 231, 124, 2>>,
                                                                                      legRatioQty |-> <<1, 0>>,
                                                                                      legSide |-> <<83>>,
                                                                                      legSecurityType |-> <<79>> ] >> ] ] ],
                     [ payload |-> [ tag |-> 32,
                                     body |-> [ sourceTime |-> <<240, 68, 238, 99>>,
                                                sourceTimeNs |-> <<0, 112, 202, 0>>,
                                                symbolIndex |-> <<148, 226, 143, 81>>,
                                                nextSourceSeqNum |-> <<1, 0, 0, 0>> ] ] ],
                     [ payload |-> [ tag |-> 51,
                                     body |-> [ sourceTime |-> <<240, 68, 238, 99>>,
                                                sourceTimeNs |-> <<0, 112, 202, 0>>,
                                                seriesIndex |-> <<148, 226, 143, 81>>,
                                                seriesSeqNum |-> <<1, 0, 0, 0>>,
                                                seriesStatus |-> <<66>>,
                                                optionsStatusMarketState |-> <<79>>,
                                                optionsStatusHaltCondition |-> <<126>> ] ] ],
                     [ payload |-> [ tag |-> 51,
                                     body |-> [ sourceTime |-> <<240, 68, 238, 99>>,
                                                sourceTimeNs |-> <<0, 112, 202, 0>>,
                                                seriesIndex |-> <<148, 226, 143, 81>>,
                                                seriesSeqNum |-> <<2, 0, 0, 0>>,
                                                seriesStatus |-> <<79>>,
                                                optionsStatusMarketState |-> <<79>>,
                                                optionsStatusHaltCondition |-> <<126>> ] ] ] >> ]

OptionsQuoteMessageCaptureHolds ==
    [ pktSize |-> <<58, 0>>,
      deliveryFlag |-> 11,
      seqNum |-> <<242, 135, 3, 0>>,
      sendTime |-> [ seconds |-> <<240, 68, 238, 99>>, nanoseconds |-> <<0, 186, 203, 0>> ],
      message |-> << [ payload |-> [ tag |-> 340,
                                     body |-> [ sourceTimeNs |-> <<0, 162, 203, 0>>,
                                                seriesIndex |-> <<148, 226, 143, 81>>,
                                                seriesSeqNum |-> <<3, 0, 0, 0>>,
                                                askPrice |-> <<100, 50, 0, 0>>,
                                                askVolume |-> <<1, 0, 0, 0>>,
                                                bidPrice |-> <<0, 0, 0, 0>>,
                                                bidVolume |-> <<0, 0, 0, 0>>,
                                                quoteCondition |-> <<49>>,
                                                reserved1 |-> <<0>>,
                                                askCustomerVolume |-> <<0, 0, 0, 0>>,
                                                bidCustomerVolume |-> <<0, 0, 0, 0>> ] ] ] >> ]

OptionsStatusMessageCaptureHolds ==
    [ pktSize |-> <<111, 0>>,
      deliveryFlag |-> 11,
      seqNum |-> <<238, 135, 3, 0>>,
      sendTime |-> [ seconds |-> <<240, 68, 238, 99>>, nanoseconds |-> <<0, 58, 203, 0>> ],
      message |-> << [ payload |-> [ tag |-> 60,
                                     body |-> [ seriesIndex |-> <<148, 226, 143, 81>>,
                                                marketId |-> <<4, 0>>,
                                                systemId |-> <<60>>,
                                                complexSeriesIndexMappingLeg |-> << [ symbolIndex |-> <<195, 231, 124, 2>>,
                                                                                      legRatioQty |-> <<1, 0>>,
                                                                                      legSide |-> <<66>>,
                                                                                      legSecurityType |-> <<79>> ],
                                                                                    [ symbolIndex |-> <<197, 231, 124, 2>>,
                                                                                      legRatioQty |-> <<1, 0>>,
                                                                                      legSide |-> <<83>>,
                                                                                      legSecurityType |-> <<79>> ] >> ] ] ],
                     [ payload |-> [ tag |-> 32,
                                     body |-> [ sourceTime |-> <<240, 68, 238, 99>>,
                                                sourceTimeNs |-> <<0, 112, 202, 0>>,
                                                symbolIndex |-> <<148, 226, 143, 81>>,
                                                nextSourceSeqNum |-> <<1, 0, 0, 0>> ] ] ],
                     [ payload |-> [ tag |-> 51,
                                     body |-> [ sourceTime |-> <<240, 68, 238, 99>>,
                                                sourceTimeNs |-> <<0, 112, 202, 0>>,
                                                seriesIndex |-> <<148, 226, 143, 81>>,
                                                seriesSeqNum |-> <<1, 0, 0, 0>>,
                                                seriesStatus |-> <<66>>,
                                                optionsStatusMarketState |-> <<79>>,
                                                optionsStatusHaltCondition |-> <<126>> ] ] ],
                     [ payload |-> [ tag |-> 51,
                                     body |-> [ sourceTime |-> <<240, 68, 238, 99>>,
                                                sourceTimeNs |-> <<0, 112, 202, 0>>,
                                                seriesIndex |-> <<148, 226, 143, 81>>,
                                                seriesSeqNum |-> <<2, 0, 0, 0>>,
                                                seriesStatus |-> <<79>>,
                                                optionsStatusMarketState |-> <<79>>,
                                                optionsStatusHaltCondition |-> <<126>> ] ] ] >> ]

OptionsTradeMessageCaptureHolds ==
    [ pktSize |-> <<52, 0>>,
      deliveryFlag |-> 11,
      seqNum |-> <<177, 224, 0, 0>>,
      sendTime |-> [ seconds |-> <<240, 68, 238, 99>>, nanoseconds |-> <<0, 241, 45, 47>> ],
      message |-> << [ payload |-> [ tag |-> 320,
                                     body |-> [ sourceTime |-> <<240, 68, 238, 99>>,
                                                sourceTimeNs |-> <<0, 145, 45, 47>>,
                                                seriesIndex |-> <<246, 50, 140, 81>>,
                                                seriesSeqNum |-> <<9, 0, 0, 0>>,
                                                tradeId |-> <<15, 92, 89, 0>>,
                                                tradePrice |-> <<44, 207, 255, 255>>,
                                                volume |-> <<40, 0, 0, 0>>,
                                                tradeCond1 |-> <<106>>,
                                                reserved1 |-> <<32>>,
                                                secondReserved1 |-> <<0>>,
                                                thirdReserved1 |-> <<32>> ] ] ] >> ]

SourceTimeReferenceMessageCaptureHolds ==
    [ pktSize |-> <<74, 0>>,
      deliveryFlag |-> 11,
      seqNum |-> <<80, 189, 8, 0>>,
      sendTime |-> [ seconds |-> <<240, 68, 238, 99>>, nanoseconds |-> <<0, 198, 85, 0>> ],
      message |-> << [ payload |-> [ tag |-> 2,
                                     body |-> [ id |-> <<51, 0, 0, 0>>, symbolSeqNum |-> <<0, 0, 0, 0>>, sourceTime |-> <<240, 68, 238, 99>> ] ] ],
                     [ payload |-> [ tag |-> 340,
                                     body |-> [ sourceTimeNs |-> <<0, 60, 85, 0>>,
                                                seriesIndex |-> <<45, 117, 138, 81>>,
                                                seriesSeqNum |-> <<106, 0, 0, 0>>,
                                                askPrice |-> <<0, 0, 0, 0>>,
                                                askVolume |-> <<0, 0, 0, 0>>,
                                                bidPrice |-> <<0, 0, 0, 0>>,
                                                bidVolume |-> <<0, 0, 0, 0>>,
                                                quoteCondition |-> <<49>>,
                                                reserved1 |-> <<0>>,
                                                askCustomerVolume |-> <<0, 0, 0, 0>>,
                                                bidCustomerVolume |-> <<0, 0, 0, 0>> ] ] ] >> ]

SymbolClearMessageCaptureHolds ==
    [ pktSize |-> <<111, 0>>,
      deliveryFlag |-> 11,
      seqNum |-> <<238, 135, 3, 0>>,
      sendTime |-> [ seconds |-> <<240, 68, 238, 99>>, nanoseconds |-> <<0, 58, 203, 0>> ],
      message |-> << [ payload |-> [ tag |-> 60,
                                     body |-> [ seriesIndex |-> <<148, 226, 143, 81>>,
                                                marketId |-> <<4, 0>>,
                                                systemId |-> <<60>>,
                                                complexSeriesIndexMappingLeg |-> << [ symbolIndex |-> <<195, 231, 124, 2>>,
                                                                                      legRatioQty |-> <<1, 0>>,
                                                                                      legSide |-> <<66>>,
                                                                                      legSecurityType |-> <<79>> ],
                                                                                    [ symbolIndex |-> <<197, 231, 124, 2>>,
                                                                                      legRatioQty |-> <<1, 0>>,
                                                                                      legSide |-> <<83>>,
                                                                                      legSecurityType |-> <<79>> ] >> ] ] ],
                     [ payload |-> [ tag |-> 32,
                                     body |-> [ sourceTime |-> <<240, 68, 238, 99>>,
                                                sourceTimeNs |-> <<0, 112, 202, 0>>,
                                                symbolIndex |-> <<148, 226, 143, 81>>,
                                                nextSourceSeqNum |-> <<1, 0, 0, 0>> ] ] ],
                     [ payload |-> [ tag |-> 51,
                                     body |-> [ sourceTime |-> <<240, 68, 238, 99>>,
                                                sourceTimeNs |-> <<0, 112, 202, 0>>,
                                                seriesIndex |-> <<148, 226, 143, 81>>,
                                                seriesSeqNum |-> <<1, 0, 0, 0>>,
                                                seriesStatus |-> <<66>>,
                                                optionsStatusMarketState |-> <<79>>,
                                                optionsStatusHaltCondition |-> <<126>> ] ] ],
                     [ payload |-> [ tag |-> 51,
                                     body |-> [ sourceTime |-> <<240, 68, 238, 99>>,
                                                sourceTimeNs |-> <<0, 112, 202, 0>>,
                                                seriesIndex |-> <<148, 226, 143, 81>>,
                                                seriesSeqNum |-> <<2, 0, 0, 0>>,
                                                seriesStatus |-> <<79>>,
                                                optionsStatusMarketState |-> <<79>>,
                                                optionsStatusHaltCondition |-> <<126>> ] ] ] >> ]

(* Every recorded packet holds what the model's parser reads from it, apart from this module *)
CapturesHoldValues ==
    /\ DecodePacket(ComplexSeriesIndexMappingMessageCapture).value = ComplexSeriesIndexMappingMessageCaptureHolds
    /\ DecodePacket(OptionsQuoteMessageCapture).value = OptionsQuoteMessageCaptureHolds
    /\ DecodePacket(OptionsStatusMessageCapture).value = OptionsStatusMessageCaptureHolds
    /\ DecodePacket(OptionsTradeMessageCapture).value = OptionsTradeMessageCaptureHolds
    /\ DecodePacket(SourceTimeReferenceMessageCapture).value = SourceTimeReferenceMessageCaptureHolds
    /\ DecodePacket(SymbolClearMessageCapture).value = SymbolClearMessageCaptureHolds

=============================================================================

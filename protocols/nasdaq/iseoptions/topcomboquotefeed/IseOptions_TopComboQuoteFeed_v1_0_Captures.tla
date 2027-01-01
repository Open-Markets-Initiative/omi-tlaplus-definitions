------------ MODULE IseOptions_TopComboQuoteFeed_v1_0_Captures -------------
(***************************************************************************)
(* Recorded National Association of Securities Dealers Automated           *)
(* Quotations (Nasdaq) Ise Top Combo Quote Feed v1.0 packets, as the bytes *)
(* they were captured as. Each one decodes, consumes the whole packet,     *)
(* encodes back to exactly the bytes it was read from, and holds the       *)
(* values another reader of the same model takes from those bytes.         *)
(***************************************************************************)
EXTENDS IseOptions_TopComboQuoteFeed_v1_0

ComplexStrategyDirectoryMessageCapture ==
    << 48, 48, 48, 48, 48, 56, 51, 54, 55, 73, 0, 0, 0, 0, 0, 4,
       225, 38, 0, 1, 0, 83, 82, 46, 28, 20, 35, 187, 157, 0, 32, 11,
       152, 86, 1, 65, 77, 90, 78, 32, 32, 32, 32, 32, 32, 32, 32, 32,
       2, 0, 0, 190, 7, 65, 77, 90, 78, 32, 32, 0, 19, 1, 4, 0,
       0, 0, 35, 189, 80, 31, 0, 67, 66, 0, 0, 0, 1, 0, 0, 190,
       9, 65, 77, 90, 78, 32, 32, 1, 19, 1, 4, 0, 0, 0, 35, 204,
       54, 209, 128, 67, 83, 0, 0, 0, 1 >>

ComplexStrategyTickerMessageCapture ==
    << 48, 48, 48, 48, 48, 56, 51, 54, 55, 73, 0, 0, 0, 0, 0, 4,
       232, 220, 0, 1, 0, 52, 116, 46, 74, 169, 33, 123, 6, 0, 31, 239,
       220, 0, 0, 0, 0, 7, 39, 14, 0, 0, 0, 0, 1, 0, 0, 0,
       8, 0, 0, 0, 0, 7, 54, 80, 64, 0, 0, 0, 0, 7, 39, 14,
       0, 0, 0, 0, 0, 7, 54, 80, 64, 76 >>

HeartbeatCapture ==
    << 48, 48, 48, 48, 48, 56, 51, 54, 55, 73, 0, 0, 0, 0, 0, 5,
       217, 33, 0, 0 >>

StrategyBestAskUpdateCapture ==
    << 48, 48, 48, 48, 48, 56, 51, 54, 55, 73, 0, 0, 0, 0, 0, 4,
       198, 252, 0, 1, 0, 40, 69, 45, 155, 4, 22, 212, 2, 0, 32, 6,
       164, 32, 0, 0, 10, 40, 0, 0, 0, 100, 0, 0, 0, 0, 0, 0,
       0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 >>

StrategyBestBidAndAskUpdateCapture ==
    << 48, 48, 48, 48, 48, 56, 51, 54, 55, 73, 0, 0, 0, 0, 0, 4,
       207, 181, 0, 1, 0, 68, 67, 45, 195, 36, 52, 99, 155, 0, 31, 235,
       0, 32, 0, 0, 97, 168, 0, 0, 0, 61, 0, 0, 0, 0, 0, 0,
       0, 0, 0, 0, 0, 61, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0,
       0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0,
       0, 0, 0, 0, 0, 0, 0, 0, 0, 0 >>

StrategyBestBidUpdateCapture ==
    << 48, 48, 48, 48, 48, 56, 51, 54, 55, 73, 0, 0, 0, 0, 0, 4,
       198, 247, 0, 1, 0, 40, 68, 45, 154, 249, 11, 235, 211, 0, 31, 145,
       36, 32, 0, 0, 53, 232, 0, 0, 0, 27, 0, 0, 0, 0, 0, 0,
       0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 >>

StrategyOpenClosedMessageCapture ==
    << 48, 48, 48, 48, 48, 56, 51, 54, 55, 73, 0, 0, 0, 0, 0, 5,
       102, 14, 0, 1, 0, 12, 79, 48, 241, 193, 48, 223, 64, 0, 32, 34,
       152, 89 >>

StrategyTradingActionMessageCapture ==
    << 48, 48, 48, 48, 48, 56, 51, 54, 55, 73, 0, 0, 0, 0, 0, 5,
       102, 29, 0, 1, 0, 12, 72, 48, 241, 214, 186, 129, 116, 0, 32, 34,
       156, 84 >>

Captures == { ComplexStrategyDirectoryMessageCapture, ComplexStrategyTickerMessageCapture, HeartbeatCapture, StrategyBestAskUpdateCapture, StrategyBestBidAndAskUpdateCapture, StrategyBestBidUpdateCapture, StrategyOpenClosedMessageCapture, StrategyTradingActionMessageCapture }

(* Every recorded packet reads, reads whole, and writes back unchanged *)
CapturesRoundTrip ==
    \A bytes \in Captures :
        LET read == DecodePacket(bytes)
        IN  /\ read.ok
            /\ read.rest = << >>
            /\ EncodePacket(read.value) = bytes

(* Every recorded packet is bytes *)
CapturesAreBytes == \A bytes \in Captures : \A i \in 1 .. Len(bytes) : bytes[i] \in Byte

ComplexStrategyDirectoryMessageCaptureHolds ==
    [ session |-> <<48, 48, 48, 48, 48, 56, 51, 54, 55, 73>>,
      sequenceNumber |-> <<0, 0, 0, 0, 0, 4, 225, 38>>,
      message |-> << [ payload |-> [ tag |-> 82,
                                     body |-> [ timestamp |-> <<46, 28, 20, 35, 187, 157>>,
                                                strategyId |-> <<0, 32, 11, 152>>,
                                                strategyType |-> <<86>>,
                                                source |-> <<1>>,
                                                underlyingSymbol |-> <<65, 77, 90, 78, 32, 32, 32, 32, 32, 32, 32, 32, 32>>,
                                                legInformation |-> << [ optionId |-> <<0, 0, 190, 7>>,
                                                                        securitySymbol |-> <<65, 77, 90, 78, 32, 32>>,
                                                                        legId |-> <<0>>,
                                                                        expirationYear |-> <<19>>,
                                                                        expirationMonth |-> <<1>>,
                                                                        expirationDay |-> <<4>>,
                                                                        explicitStrikePrice |-> <<0, 0, 0, 35, 189, 80, 31, 0>>,
                                                                        optionType |-> <<67>>,
                                                                        side |-> <<66>>,
                                                                        legRatio |-> <<0, 0, 0, 1>> ],
                                                                      [ optionId |-> <<0, 0, 190, 9>>,
                                                                        securitySymbol |-> <<65, 77, 90, 78, 32, 32>>,
                                                                        legId |-> <<1>>,
                                                                        expirationYear |-> <<19>>,
                                                                        expirationMonth |-> <<1>>,
                                                                        expirationDay |-> <<4>>,
                                                                        explicitStrikePrice |-> <<0, 0, 0, 35, 204, 54, 209, 128>>,
                                                                        optionType |-> <<67>>,
                                                                        side |-> <<83>>,
                                                                        legRatio |-> <<0, 0, 0, 1>> ] >> ] ] ] >> ]

ComplexStrategyTickerMessageCaptureHolds ==
    [ session |-> <<48, 48, 48, 48, 48, 56, 51, 54, 55, 73>>,
      sequenceNumber |-> <<0, 0, 0, 0, 0, 4, 232, 220>>,
      message |-> << [ payload |-> [ tag |-> 116,
                                     body |-> [ timestamp |-> <<46, 74, 169, 33, 123, 6>>,
                                                strategyId |-> <<0, 31, 239, 220>>,
                                                lastPrice |-> <<0, 0, 0, 0, 7, 39, 14, 0>>,
                                                size |-> <<0, 0, 0, 1>>,
                                                volume |-> <<0, 0, 0, 8>>,
                                                high |-> <<0, 0, 0, 0, 7, 54, 80, 64>>,
                                                low |-> <<0, 0, 0, 0, 7, 39, 14, 0>>,
                                                first |-> <<0, 0, 0, 0, 7, 54, 80, 64>>,
                                                tradeCondition |-> <<76>> ] ] ] >> ]

HeartbeatCaptureHolds ==
    [ session |-> <<48, 48, 48, 48, 48, 56, 51, 54, 55, 73>>,
      sequenceNumber |-> <<0, 0, 0, 0, 0, 5, 217, 33>>,
      message |-> << >> ]

StrategyBestAskUpdateCaptureHolds ==
    [ session |-> <<48, 48, 48, 48, 48, 56, 51, 54, 55, 73>>,
      sequenceNumber |-> <<0, 0, 0, 0, 0, 4, 198, 252>>,
      message |-> << [ payload |-> [ tag |-> 69,
                                     body |-> [ timestamp |-> <<45, 155, 4, 22, 212, 2>>,
                                                strategyId |-> <<0, 32, 6, 164>>,
                                                quoteCondition |-> <<32>>,
                                                price |-> <<0, 0, 10, 40>>,
                                                size |-> <<0, 0, 0, 100>>,
                                                custSize |-> <<0, 0, 0, 0>>,
                                                proCustSize |-> <<0, 0, 0, 0>>,
                                                nttSize |-> <<0, 0, 0, 0>>,
                                                marketSize |-> <<0, 0, 0, 0>>,
                                                nttMarketSize |-> <<0, 0, 0, 0>> ] ] ] >> ]

StrategyBestBidAndAskUpdateCaptureHolds ==
    [ session |-> <<48, 48, 48, 48, 48, 56, 51, 54, 55, 73>>,
      sequenceNumber |-> <<0, 0, 0, 0, 0, 4, 207, 181>>,
      message |-> << [ payload |-> [ tag |-> 67,
                                     body |-> [ timestamp |-> <<45, 195, 36, 52, 99, 155>>,
                                                strategyId |-> <<0, 31, 235, 0>>,
                                                quoteCondition |-> <<32>>,
                                                bidPrice |-> <<0, 0, 97, 168>>,
                                                bidSize |-> <<0, 0, 0, 61>>,
                                                bidCustSize |-> <<0, 0, 0, 0>>,
                                                bidProCustSize |-> <<0, 0, 0, 0>>,
                                                bidNttSize |-> <<0, 0, 0, 61>>,
                                                bidMarketSize |-> <<0, 0, 0, 0>>,
                                                bidNttMarketSize |-> <<0, 0, 0, 0>>,
                                                askPrice |-> <<0, 0, 0, 0>>,
                                                askSize |-> <<0, 0, 0, 0>>,
                                                askCustSize |-> <<0, 0, 0, 0>>,
                                                askProCustSize |-> <<0, 0, 0, 0>>,
                                                askNttSize |-> <<0, 0, 0, 0>>,
                                                askMarketSize |-> <<0, 0, 0, 0>>,
                                                askNttMarketSize |-> <<0, 0, 0, 0>> ] ] ] >> ]

StrategyBestBidUpdateCaptureHolds ==
    [ session |-> <<48, 48, 48, 48, 48, 56, 51, 54, 55, 73>>,
      sequenceNumber |-> <<0, 0, 0, 0, 0, 4, 198, 247>>,
      message |-> << [ payload |-> [ tag |-> 68,
                                     body |-> [ timestamp |-> <<45, 154, 249, 11, 235, 211>>,
                                                strategyId |-> <<0, 31, 145, 36>>,
                                                quoteCondition |-> <<32>>,
                                                price |-> <<0, 0, 53, 232>>,
                                                size |-> <<0, 0, 0, 27>>,
                                                custSize |-> <<0, 0, 0, 0>>,
                                                proCustSize |-> <<0, 0, 0, 0>>,
                                                nttSize |-> <<0, 0, 0, 0>>,
                                                marketSize |-> <<0, 0, 0, 0>>,
                                                nttMarketSize |-> <<0, 0, 0, 0>> ] ] ] >> ]

StrategyOpenClosedMessageCaptureHolds ==
    [ session |-> <<48, 48, 48, 48, 48, 56, 51, 54, 55, 73>>,
      sequenceNumber |-> <<0, 0, 0, 0, 0, 5, 102, 14>>,
      message |-> << [ payload |-> [ tag |-> 79,
                                     body |-> [ timestamp |-> <<48, 241, 193, 48, 223, 64>>,
                                                strategyId |-> <<0, 32, 34, 152>>,
                                                openState |-> <<89>> ] ] ] >> ]

StrategyTradingActionMessageCaptureHolds ==
    [ session |-> <<48, 48, 48, 48, 48, 56, 51, 54, 55, 73>>,
      sequenceNumber |-> <<0, 0, 0, 0, 0, 5, 102, 29>>,
      message |-> << [ payload |-> [ tag |-> 72,
                                     body |-> [ timestamp |-> <<48, 241, 214, 186, 129, 116>>,
                                                strategyId |-> <<0, 32, 34, 156>>,
                                                currentTradingState |-> <<84>> ] ] ] >> ]

(* Every recorded packet holds what the model's parser reads from it, apart from this module *)
CapturesHoldValues ==
    /\ DecodePacket(ComplexStrategyDirectoryMessageCapture).value = ComplexStrategyDirectoryMessageCaptureHolds
    /\ DecodePacket(ComplexStrategyTickerMessageCapture).value = ComplexStrategyTickerMessageCaptureHolds
    /\ DecodePacket(HeartbeatCapture).value = HeartbeatCaptureHolds
    /\ DecodePacket(StrategyBestAskUpdateCapture).value = StrategyBestAskUpdateCaptureHolds
    /\ DecodePacket(StrategyBestBidAndAskUpdateCapture).value = StrategyBestBidAndAskUpdateCaptureHolds
    /\ DecodePacket(StrategyBestBidUpdateCapture).value = StrategyBestBidUpdateCaptureHolds
    /\ DecodePacket(StrategyOpenClosedMessageCapture).value = StrategyOpenClosedMessageCaptureHolds
    /\ DecodePacket(StrategyTradingActionMessageCapture).value = StrategyTradingActionMessageCaptureHolds

=============================================================================

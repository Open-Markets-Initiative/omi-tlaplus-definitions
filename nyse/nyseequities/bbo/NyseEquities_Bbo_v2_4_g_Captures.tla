----------------- MODULE NyseEquities_Bbo_v2_4_g_Captures ------------------
(***************************************************************************)
(* Recorded New York Stock Exchange Best Bid And Offer v2.4.g packets, as  *)
(* the bytes they were captured as. Each one decodes, consumes the whole   *)
(* packet, encodes back to exactly the bytes it was read from, and holds   *)
(* the values another reader of the same model takes from those bytes.     *)
(***************************************************************************)
EXTENDS NyseEquities_Bbo_v2_4_g

QuoteMessageCapture ==
    << 54, 0, 11, 1, 59, 1, 0, 0, 252, 183, 211, 89, 26, 53, 85, 10,
       38, 0, 140, 0, 240, 129, 58, 3, 177, 18, 0, 0, 6, 0, 0, 0,
       120, 180, 0, 0, 144, 1, 0, 0, 176, 179, 0, 0, 68, 47, 0, 0,
       79, 32, 187, 3, 0, 0 >>

SecurityStatusMessageCapture ==
    << 62, 0, 11, 1, 96, 0, 0, 0, 252, 183, 211, 89, 120, 193, 184, 7,
       46, 0, 34, 0, 129, 188, 108, 87, 192, 77, 50, 6, 87, 142, 0, 0,
       2, 0, 0, 0, 80, 32, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0,
       0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 126, 80, 32 >>

SequenceNumberResetMessageCapture ==
    << 30, 0, 12, 1, 1, 0, 0, 0, 252, 183, 211, 89, 118, 221, 150, 6,
       14, 0, 1, 0, 107, 174, 211, 89, 229, 2, 246, 2, 3, 1 >>

SymbolIndexMappingMessageCapture ==
    << 60, 0, 11, 1, 2, 0, 0, 0, 252, 183, 211, 89, 201, 215, 153, 6,
       44, 0, 3, 0, 87, 142, 0, 0, 65, 67, 80, 0, 0, 0, 0, 0,
       0, 0, 0, 65, 1, 0, 5, 78, 4, 80, 100, 0, 168, 216, 1, 0,
       0, 0, 0, 0, 0, 78, 1, 0, 1, 0, 0, 0 >>

TradingSessionChangeMessageCapture ==
    << 37, 0, 11, 1, 51, 1, 0, 0, 252, 183, 211, 89, 227, 201, 60, 10,
       21, 0, 33, 0, 216, 53, 109, 87, 200, 210, 253, 2, 177, 18, 0, 0,
       5, 0, 0, 0, 2 >>

Captures == { QuoteMessageCapture, SecurityStatusMessageCapture, SequenceNumberResetMessageCapture, SymbolIndexMappingMessageCapture, TradingSessionChangeMessageCapture }

(* Every recorded packet reads, reads whole, and writes back unchanged *)
CapturesRoundTrip ==
    \A bytes \in Captures :
        LET read == DecodePacket(bytes)
        IN  /\ read.ok
            /\ read.rest = << >>
            /\ EncodePacket(read.value) = bytes

(* Every recorded packet is bytes *)
CapturesAreBytes == \A bytes \in Captures : \A i \in 1 .. Len(bytes) : bytes[i] \in Byte

(* The model's parser reads no value from these, which are held to the bytes that lie there: Reserved 4, Reserved 1, Reserved 2 *)

QuoteMessageCaptureHolds ==
    [ packetSize |-> <<54, 0>>,
      deliveryFlag |-> <<11>>,
      sequenceNumber |-> <<59, 1, 0, 0>>,
      sendTime |-> [ seconds |-> <<252, 183, 211, 89>>, nanoseconds |-> <<26, 53, 85, 10>> ],
      message |-> << [ payload |-> [ tag |-> 140,
                                     body |-> [ sourceTimeNs |-> <<240, 129, 58, 3>>,
                                                symbolIndex |-> <<177, 18, 0, 0>>,
                                                symbolSeqNum |-> <<6, 0, 0, 0>>,
                                                askPrice |-> <<120, 180, 0, 0>>,
                                                askVolume |-> <<144, 1, 0, 0>>,
                                                bidPrice |-> <<176, 179, 0, 0>>,
                                                bidVolume |-> <<68, 47, 0, 0>>,
                                                quoteCondition |-> <<79>>,
                                                rpiIndicator |-> <<32>>,
                                                reserved4 |-> <<187, 3, 0, 0>> ] ] ] >> ]

SecurityStatusMessageCaptureHolds ==
    [ packetSize |-> <<62, 0>>,
      deliveryFlag |-> <<11>>,
      sequenceNumber |-> <<96, 0, 0, 0>>,
      sendTime |-> [ seconds |-> <<252, 183, 211, 89>>, nanoseconds |-> <<120, 193, 184, 7>> ],
      message |-> << [ payload |-> [ tag |-> 34,
                                     body |-> [ sourceTime |-> <<129, 188, 108, 87>>,
                                                sourceTimeNs |-> <<192, 77, 50, 6>>,
                                                symbolIndex |-> <<87, 142, 0, 0>>,
                                                symbolSeqNum |-> <<2, 0, 0, 0>>,
                                                securityStatus |-> <<80>>,
                                                haltCondition |-> <<32>>,
                                                reserved4 |-> <<1, 0, 0, 0>>,
                                                price1 |-> <<0, 0, 0, 0>>,
                                                price2 |-> <<0, 0, 0, 0>>,
                                                ssrTriggeringExchangeId |-> <<0>>,
                                                ssrTriggeringVolume |-> <<0, 0, 0, 0>>,
                                                time |-> <<0, 0, 0, 0>>,
                                                ssrState |-> <<126>>,
                                                marketState |-> <<80>>,
                                                sessionState |-> <<32>> ] ] ] >> ]

SequenceNumberResetMessageCaptureHolds ==
    [ packetSize |-> <<30, 0>>,
      deliveryFlag |-> <<12>>,
      sequenceNumber |-> <<1, 0, 0, 0>>,
      sendTime |-> [ seconds |-> <<252, 183, 211, 89>>, nanoseconds |-> <<118, 221, 150, 6>> ],
      message |-> << [ payload |-> [ tag |-> 1,
                                     body |-> [ sourceTime |-> <<107, 174, 211, 89>>,
                                                sourceTimeNs |-> <<229, 2, 246, 2>>,
                                                productId |-> <<3>>,
                                                channelId |-> <<1>> ] ] ] >> ]

SymbolIndexMappingMessageCaptureHolds ==
    [ packetSize |-> <<60, 0>>,
      deliveryFlag |-> <<11>>,
      sequenceNumber |-> <<2, 0, 0, 0>>,
      sendTime |-> [ seconds |-> <<252, 183, 211, 89>>, nanoseconds |-> <<201, 215, 153, 6>> ],
      message |-> << [ payload |-> [ tag |-> 3,
                                     body |-> [ symbolIndex |-> <<87, 142, 0, 0>>,
                                                symbol |-> <<65, 67, 80, 0, 0, 0, 0, 0, 0, 0, 0>>,
                                                reserved1 |-> <<65>>,
                                                marketId |-> <<1, 0>>,
                                                systemId |-> <<5>>,
                                                exchangeCode |-> <<78>>,
                                                priceScaleCode |-> <<4>>,
                                                securityType |-> <<80>>,
                                                lotSize |-> <<100, 0>>,
                                                prevClosePrice |-> <<168, 216, 1, 0>>,
                                                prevCloseVolume |-> <<0, 0, 0, 0>>,
                                                priceResolution |-> <<0>>,
                                                roundLot |-> <<78>>,
                                                mpv |-> <<1, 0>>,
                                                unitOfTrade |-> <<1, 0>>,
                                                reserved2 |-> <<0, 0>> ] ] ] >> ]

TradingSessionChangeMessageCaptureHolds ==
    [ packetSize |-> <<37, 0>>,
      deliveryFlag |-> <<11>>,
      sequenceNumber |-> <<51, 1, 0, 0>>,
      sendTime |-> [ seconds |-> <<252, 183, 211, 89>>, nanoseconds |-> <<227, 201, 60, 10>> ],
      message |-> << [ payload |-> [ tag |-> 33,
                                     body |-> [ sourceTime |-> <<216, 53, 109, 87>>,
                                                sourceTimeNs |-> <<200, 210, 253, 2>>,
                                                symbolIndex |-> <<177, 18, 0, 0>>,
                                                symbolSeqNum |-> <<5, 0, 0, 0>>,
                                                tradingSession |-> <<2>> ] ] ] >> ]

(* Every recorded packet holds what the model's parser reads from it, apart from this module *)
CapturesHoldValues ==
    /\ DecodePacket(QuoteMessageCapture).value = QuoteMessageCaptureHolds
    /\ DecodePacket(SecurityStatusMessageCapture).value = SecurityStatusMessageCaptureHolds
    /\ DecodePacket(SequenceNumberResetMessageCapture).value = SequenceNumberResetMessageCaptureHolds
    /\ DecodePacket(SymbolIndexMappingMessageCapture).value = SymbolIndexMappingMessageCaptureHolds
    /\ DecodePacket(TradingSessionChangeMessageCapture).value = TradingSessionChangeMessageCaptureHolds

=============================================================================

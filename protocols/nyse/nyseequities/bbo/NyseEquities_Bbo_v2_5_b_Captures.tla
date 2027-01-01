----------------- MODULE NyseEquities_Bbo_v2_5_b_Captures ------------------
(***************************************************************************)
(* Recorded New York Stock Exchange Best Bid And Offer v2.5.b packets, as  *)
(* the bytes they were captured as. Each one decodes, consumes the whole   *)
(* packet, encodes back to exactly the bytes it was read from, and holds   *)
(* the values another reader of the same model takes from those bytes.     *)
(***************************************************************************)
EXTENDS NyseEquities_Bbo_v2_5_b

QuoteMessageCapture ==
    << 50, 0, 11, 1, 197, 121, 7, 0, 88, 184, 228, 100, 0, 107, 11, 0,
       34, 0, 140, 0, 0, 230, 10, 0, 64, 63, 0, 0, 4, 0, 0, 0,
       176, 120, 102, 2, 100, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0,
       82, 32 >>

RefreshHeaderMessageCapture ==
    << 122, 0, 19, 3, 50, 11, 21, 0, 81, 185, 228, 100, 0, 91, 88, 13,
       16, 0, 35, 0, 1, 0, 1, 0, 86, 208, 7, 0, 5, 0, 0, 0,
       44, 0, 3, 0, 36, 4, 0, 0, 67, 86, 76, 89, 0, 0, 0, 0,
       0, 0, 0, 0, 10, 0, 56, 81, 6, 67, 100, 0, 176, 158, 60, 1,
       0, 0, 0, 0, 0, 78, 100, 0, 1, 0, 0, 0, 46, 0, 34, 0,
       88, 184, 228, 100, 0, 84, 215, 1, 36, 4, 0, 0, 5, 0, 0, 0,
       79, 126, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 32, 0,
       0, 0, 0, 0, 0, 0, 0, 126, 79, 0 >>

SecurityStatusMessageCapture ==
    << 62, 0, 11, 1, 168, 124, 7, 0, 88, 184, 228, 100, 0, 55, 207, 0,
       46, 0, 34, 0, 88, 184, 228, 100, 0, 186, 206, 0, 68, 39, 0, 0,
       4, 0, 0, 0, 79, 126, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0,
       0, 0, 32, 0, 0, 0, 0, 0, 0, 0, 0, 126, 79, 0 >>

SourceTimeReferenceMessageCapture ==
    << 32, 0, 11, 1, 175, 121, 7, 0, 88, 184, 228, 100, 0, 86, 2, 0,
       16, 0, 2, 0, 54, 0, 0, 0, 0, 0, 0, 0, 88, 184, 228, 100 >>

Captures == { QuoteMessageCapture, RefreshHeaderMessageCapture, SecurityStatusMessageCapture, SourceTimeReferenceMessageCapture }

(* Every recorded packet reads, reads whole, and writes back unchanged *)
CapturesRoundTrip ==
    \A bytes \in Captures :
        LET read == DecodePacket(bytes)
        IN  /\ read.ok
            /\ read.rest = << >>
            /\ EncodePacket(read.value) = bytes

(* Every recorded packet is bytes *)
CapturesAreBytes == \A bytes \in Captures : \A i \in 1 .. Len(bytes) : bytes[i] \in Byte

(* The model's parser reads no value from these, which are held to the bytes that lie there: Reserved 1, Reserved 2, Reserved 4 *)

QuoteMessageCaptureHolds ==
    [ pktSize |-> <<50, 0>>,
      deliveryFlag |-> 11,
      seqNum |-> <<197, 121, 7, 0>>,
      sendTime |-> [ seconds |-> <<88, 184, 228, 100>>, nanoseconds |-> <<0, 107, 11, 0>> ],
      message |-> << [ payload |-> [ tag |-> 140,
                                     body |-> [ sourceTimeNs |-> <<0, 230, 10, 0>>,
                                                symbolIndex |-> <<64, 63, 0, 0>>,
                                                symbolSeqNum |-> <<4, 0, 0, 0>>,
                                                askPrice |-> <<176, 120, 102, 2>>,
                                                askVolume |-> <<100, 0, 0, 0>>,
                                                bidPrice |-> <<0, 0, 0, 0>>,
                                                bidVolume |-> <<0, 0, 0, 0>>,
                                                quoteCondition |-> <<82>>,
                                                rpiIndicator |-> <<32>> ] ] ] >> ]

RefreshHeaderMessageCaptureHolds ==
    [ pktSize |-> <<122, 0>>,
      deliveryFlag |-> 19,
      seqNum |-> <<50, 11, 21, 0>>,
      sendTime |-> [ seconds |-> <<81, 185, 228, 100>>, nanoseconds |-> <<0, 91, 88, 13>> ],
      message |-> << [ payload |-> [ tag |-> 35,
                                     body |-> [ totalRefreshPkts |-> <<1, 0>>,
                                                currentRefreshPktChoice |-> [ tag |-> 1,
                                                                              body |-> [ lastSeqNum |-> <<86, 208, 7, 0>>, lastSymbolSeqNum |-> <<5, 0, 0, 0>> ] ] ] ] ],
                     [ payload |-> [ tag |-> 3,
                                     body |-> [ symbolIndex |-> <<36, 4, 0, 0>>,
                                                symbol |-> <<67, 86, 76, 89, 0, 0, 0, 0, 0, 0, 0>>,
                                                reserved1 |-> <<0>>,
                                                marketId |-> <<10, 0>>,
                                                systemId |-> <<56>>,
                                                exchangeCode |-> <<81>>,
                                                priceScaleCode |-> <<6>>,
                                                securityType |-> <<67>>,
                                                lotSize |-> <<100, 0>>,
                                                prevClosePrice |-> <<176, 158, 60, 1>>,
                                                prevCloseVolume |-> <<0, 0, 0, 0>>,
                                                priceResolution |-> <<0>>,
                                                roundLot |-> <<78>>,
                                                mpv |-> <<100, 0>>,
                                                unitOfTrade |-> <<1, 0>>,
                                                reserved2 |-> <<0, 0>> ] ] ],
                     [ payload |-> [ tag |-> 34,
                                     body |-> [ sourceTime |-> <<88, 184, 228, 100>>,
                                                sourceTimeNs |-> <<0, 84, 215, 1>>,
                                                symbolIndex |-> <<36, 4, 0, 0>>,
                                                symbolSeqNum |-> <<5, 0, 0, 0>>,
                                                securityStatus |-> <<79>>,
                                                haltCondition |-> <<126>>,
                                                reserved4 |-> <<0, 0, 0, 0>>,
                                                price1 |-> <<0, 0, 0, 0>>,
                                                price2 |-> <<0, 0, 0, 0>>,
                                                ssrTriggeringExchangeId |-> <<32>>,
                                                ssrTriggeringVolume |-> <<0, 0, 0, 0>>,
                                                time |-> <<0, 0, 0, 0>>,
                                                ssrState |-> <<126>>,
                                                marketState |-> <<79>>,
                                                sessionState |-> <<0>> ] ] ] >> ]

SecurityStatusMessageCaptureHolds ==
    [ pktSize |-> <<62, 0>>,
      deliveryFlag |-> 11,
      seqNum |-> <<168, 124, 7, 0>>,
      sendTime |-> [ seconds |-> <<88, 184, 228, 100>>, nanoseconds |-> <<0, 55, 207, 0>> ],
      message |-> << [ payload |-> [ tag |-> 34,
                                     body |-> [ sourceTime |-> <<88, 184, 228, 100>>,
                                                sourceTimeNs |-> <<0, 186, 206, 0>>,
                                                symbolIndex |-> <<68, 39, 0, 0>>,
                                                symbolSeqNum |-> <<4, 0, 0, 0>>,
                                                securityStatus |-> <<79>>,
                                                haltCondition |-> <<126>>,
                                                reserved4 |-> <<0, 0, 0, 0>>,
                                                price1 |-> <<0, 0, 0, 0>>,
                                                price2 |-> <<0, 0, 0, 0>>,
                                                ssrTriggeringExchangeId |-> <<32>>,
                                                ssrTriggeringVolume |-> <<0, 0, 0, 0>>,
                                                time |-> <<0, 0, 0, 0>>,
                                                ssrState |-> <<126>>,
                                                marketState |-> <<79>>,
                                                sessionState |-> <<0>> ] ] ] >> ]

SourceTimeReferenceMessageCaptureHolds ==
    [ pktSize |-> <<32, 0>>,
      deliveryFlag |-> 11,
      seqNum |-> <<175, 121, 7, 0>>,
      sendTime |-> [ seconds |-> <<88, 184, 228, 100>>, nanoseconds |-> <<0, 86, 2, 0>> ],
      message |-> << [ payload |-> [ tag |-> 2,
                                     body |-> [ id |-> <<54, 0, 0, 0>>,
                                                symbolSeqNum |-> <<0, 0, 0, 0>>,
                                                sourceTime |-> <<88, 184, 228, 100>> ] ] ] >> ]

(* Every recorded packet holds what the model's parser reads from it, apart from this module *)
CapturesHoldValues ==
    /\ DecodePacket(QuoteMessageCapture).value = QuoteMessageCaptureHolds
    /\ DecodePacket(RefreshHeaderMessageCapture).value = RefreshHeaderMessageCaptureHolds
    /\ DecodePacket(SecurityStatusMessageCapture).value = SecurityStatusMessageCaptureHolds
    /\ DecodePacket(SourceTimeReferenceMessageCapture).value = SourceTimeReferenceMessageCaptureHolds

=============================================================================

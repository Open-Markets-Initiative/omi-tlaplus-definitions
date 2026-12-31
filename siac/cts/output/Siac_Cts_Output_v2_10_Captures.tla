------------------ MODULE Siac_Cts_Output_v2_10_Captures -------------------
(***************************************************************************)
(* Recorded The Securities Industry Automation Corporation Output v2.10    *)
(* packets, as the bytes they were captured as. Each one decodes, consumes *)
(* the whole packet, encodes back to exactly the bytes it was read from,   *)
(* and holds the values another reader of the same model takes from those  *)
(* bytes.                                                                  *)
(***************************************************************************)
EXTENDS Siac_Cts_Output_v2_10

TradeCorrectionMessageCapture ==
    << 2, 0, 192, 84, 79, 0, 51, 81, 37, 1, 103, 151, 250, 10, 29, 212,
       142, 0, 41, 25, 0, 172, 84, 67, 68, 103, 151, 241, 51, 36, 122, 97,
       0, 1, 105, 16, 21, 22, 0, 0, 72, 48, 77, 76, 57, 50, 72, 76,
       32, 32, 32, 32, 32, 32, 32, 32, 32, 48, 32, 55, 90, 86, 0, 0,
       0, 0, 0, 85, 8, 92, 0, 0, 128, 232, 0, 48, 49, 32, 78, 103,
       151, 250, 10, 29, 211, 227, 100, 0, 0, 72, 48, 75, 82, 55, 78, 32,
       55, 32, 86, 0, 0, 0, 0, 0, 85, 8, 92, 0, 0, 128, 232, 0,
       48, 49, 32, 78, 48, 0, 0, 0, 0, 78, 0, 0, 0, 0, 0, 81,
       84, 80, 0, 0, 0, 0, 0, 82, 121, 72, 0, 0, 0, 0, 0, 79,
       166, 160, 1, 37, 60, 215, 52, 0, 0, 0, 0, 0, 0, 0, 0, 0,
       81, 103, 216, 0, 0, 0, 0, 0, 82, 121, 72, 0, 0, 0, 0, 0,
       79, 166, 160, 0, 0, 0, 0, 0, 81, 209, 80, 0, 187, 58, 250, 52 >>

Captures == { TradeCorrectionMessageCapture }

(* Every recorded packet reads, reads whole, and writes back unchanged *)
CapturesRoundTrip ==
    \A bytes \in Captures :
        LET read == DecodePacket(bytes)
        IN  /\ read.ok
            /\ read.rest = << >>
            /\ EncodePacket(read.value) = bytes

(* Every recorded packet is bytes *)
CapturesAreBytes == \A bytes \in Captures : \A i \in 1 .. Len(bytes) : bytes[i] \in Byte

(* The model's parser reads no value from these, which are held to the bytes that lie there: Block Pad Byte *)

TradeCorrectionMessageCaptureHolds ==
    [ version |-> <<2>>,
      blockSize |-> <<0, 192>>,
      dataFeedIndicator |-> <<84>>,
      retransmissionIndicator |-> <<79>>,
      blockSequenceNumber |-> <<0, 51, 81, 37>>,
      sipBlockTimestamp |-> [ seconds |-> <<103, 151, 250, 10>>, nanoseconds |-> <<29, 212, 142, 0>> ],
      blockChecksum |-> <<41, 25>>,
      message |-> << [ categoryPayload |-> [ tag |-> 84,
                                             body |-> [ tradeMessagePayload |-> [ tag |-> 67,
                                                                                  body |-> [ participantId |-> <<68>>,
                                                                                             timestamp1 |-> [ seconds |-> <<103, 151, 241, 51>>, nanoseconds |-> <<36, 122, 97, 0>> ],
                                                                                             messageId |-> <<1>>,
                                                                                             transactionId |-> <<105, 16, 21, 22>>,
                                                                                             participantReferenceNumber |-> <<0, 0, 72, 48, 77, 76, 57, 50>>,
                                                                                             securitySymbol |-> <<72, 76, 32, 32, 32, 32, 32, 32, 32, 32, 32>>,
                                                                                             instrumentType |-> <<48>>,
                                                                                             correctedTrade |-> [ saleConditions |-> [ settlementType |-> <<32>>,
                                                                                                                                       tradeThroughExemptReason |-> <<55>>,
                                                                                                                                       extendedHoursOrSequenceType |-> <<90>>,
                                                                                                                                       sroTradeDetail |-> <<86>> ],
                                                                                                                  tradePrice |-> <<0, 0, 0, 0, 0, 85, 8, 92>>,
                                                                                                                  tradeVolume |-> <<0, 0, 128, 232>>,
                                                                                                                  sellersSaleDays |-> <<0>>,
                                                                                                                  stopStockIndicator |-> <<48>>,
                                                                                                                  tradeThroughExemptIndicator |-> <<49>>,
                                                                                                                  shortSaleRestrictionIndicator |-> <<32>> ],
                                                                                             tradeReportingFacilityId |-> <<78>>,
                                                                                             timestamp2 |-> [ seconds |-> <<103, 151, 250, 10>>, nanoseconds |-> <<29, 211, 227, 100>> ],
                                                                                             originalParticipantReferenceNumber |-> <<0, 0, 72, 48, 75, 82, 55, 78>>,
                                                                                             originalTrade |-> [ saleConditions |-> [ settlementType |-> <<32>>,
                                                                                                                                      tradeThroughExemptReason |-> <<55>>,
                                                                                                                                      extendedHoursOrSequenceType |-> <<32>>,
                                                                                                                                      sroTradeDetail |-> <<86>> ],
                                                                                                                 tradePrice |-> <<0, 0, 0, 0, 0, 85, 8, 92>>,
                                                                                                                 tradeVolume |-> <<0, 0, 128, 232>>,
                                                                                                                 sellersSaleDays |-> <<0>>,
                                                                                                                 stopStockIndicator |-> <<48>>,
                                                                                                                 tradeThroughExemptIndicator |-> <<49>>,
                                                                                                                 shortSaleRestrictionIndicator |-> <<32>> ],
                                                                                             primaryListingMarketParticipantId |-> <<78>>,
                                                                                             financialStatusIndicator |-> <<48>>,
                                                                                             consolidatedData |-> [ previousClosePriceDate |-> <<0, 0, 0, 0>>,
                                                                                                                    lastParticipantId |-> <<78>>,
                                                                                                                    lastPrice |-> <<0, 0, 0, 0, 0, 81, 84, 80>>,
                                                                                                                    highPrice |-> <<0, 0, 0, 0, 0, 82, 121, 72>>,
                                                                                                                    lowPrice |-> <<0, 0, 0, 0, 0, 79, 166, 160>>,
                                                                                                                    totalVolumeShort |-> <<1, 37, 60, 215>>,
                                                                                                                    tick |-> <<52>> ],
                                                                                             participantData |-> [ previousClosePriceDate |-> <<0, 0, 0, 0>>,
                                                                                                                   lastPrice |-> <<0, 0, 0, 0, 0, 81, 103, 216>>,
                                                                                                                   highPrice |-> <<0, 0, 0, 0, 0, 82, 121, 72>>,
                                                                                                                   lowPrice |-> <<0, 0, 0, 0, 0, 79, 166, 160>>,
                                                                                                                   openPrice |-> <<0, 0, 0, 0, 0, 81, 209, 80>>,
                                                                                                                   totalVolumeShort |-> <<0, 187, 58, 250>>,
                                                                                                                   tick |-> <<52>> ] ] ] ] ] ] >>,
      blockPadByte |-> << >> ]

(* Every recorded packet holds what the model's parser reads from it, apart from this module *)
CapturesHoldValues ==
    /\ DecodePacket(TradeCorrectionMessageCapture).value = TradeCorrectionMessageCaptureHolds

=============================================================================

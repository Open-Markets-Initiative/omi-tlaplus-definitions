------------------- MODULE Siac_Cts_Output_v2_9_Captures -------------------
(***************************************************************************)
(* Recorded The Securities Industry Automation Corporation Output v2.9     *)
(* packets, as the bytes they were captured as. Each one decodes, consumes *)
(* the whole packet, encodes back to exactly the bytes it was read from,   *)
(* and holds the values another reader of the same model takes from those  *)
(* bytes.                                                                  *)
(***************************************************************************)
EXTENDS Siac_Cts_Output_v2_9

LineIntegrityMessageCapture ==
    << 2, 0, 46, 84, 79, 0, 42, 49, 147, 1, 103, 151, 236, 247, 20, 128,
       106, 0, 10, 129, 0, 26, 67, 84, 83, 103, 151, 236, 247, 20, 128, 102,
       0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 >>

LongTradeMessageCapture ==
    << 2, 0, 92, 84, 79, 0, 42, 48, 64, 1, 103, 151, 236, 244, 13, 213,
       109, 0, 19, 170, 0, 72, 84, 76, 78, 103, 151, 236, 244, 13, 213, 0,
       227, 1, 15, 1, 6, 93, 0, 0, 48, 48, 50, 49, 73, 84, 71, 77,
       69, 32, 32, 32, 32, 32, 32, 32, 32, 48, 32, 32, 32, 32, 0, 0,
       0, 0, 1, 157, 131, 96, 0, 0, 0, 100, 0, 48, 48, 32, 0, 0,
       0, 0, 0, 0, 0, 0, 32, 78, 48, 32, 68, 68 >>

TradingStatusMessageCapture ==
    << 2, 0, 96, 84, 79, 0, 42, 157, 173, 1, 103, 151, 237, 154, 0, 89,
       255, 0, 16, 161, 0, 76, 84, 83, 83, 103, 151, 237, 154, 0, 89, 230,
       0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 72, 89,
       66, 88, 32, 32, 32, 32, 32, 32, 32, 48, 0, 0, 0, 0, 0, 0,
       0, 0, 0, 0, 0, 0, 2, 4, 52, 112, 0, 0, 0, 0, 1, 166,
       93, 0, 0, 0, 0, 0, 0, 0, 0, 0, 70, 32, 32, 78, 48, 66 >>

Captures == { LineIntegrityMessageCapture, LongTradeMessageCapture, TradingStatusMessageCapture }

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

LineIntegrityMessageCaptureHolds ==
    [ version |-> <<2>>,
      blockSize |-> <<0, 46>>,
      dataFeedIndicator |-> <<84>>,
      retransmissionIndicator |-> <<79>>,
      blockSequenceNumber |-> <<0, 42, 49, 147>>,
      sipBlockTimestamp |-> [ seconds |-> <<103, 151, 236, 247>>, nanoseconds |-> <<20, 128, 106, 0>> ],
      blockChecksum |-> <<10, 129>>,
      message |-> << [ categoryPayload |-> [ tag |-> 67,
                                             body |-> [ controlMessagePayload |-> [ tag |-> 84,
                                                                                    body |-> [ participantId |-> <<83>>,
                                                                                               timestamp1 |-> [ seconds |-> <<103, 151, 236, 247>>, nanoseconds |-> <<20, 128, 102, 0>> ],
                                                                                               messageId |-> <<1>>,
                                                                                               transactionId |-> <<0, 0, 0, 0>>,
                                                                                               participantReferenceNumber |-> <<0, 0, 0, 0, 0, 0, 0, 0>> ] ] ] ] ] >>,
      blockPadByte |-> << >> ]

LongTradeMessageCaptureHolds ==
    [ version |-> <<2>>,
      blockSize |-> <<0, 92>>,
      dataFeedIndicator |-> <<84>>,
      retransmissionIndicator |-> <<79>>,
      blockSequenceNumber |-> <<0, 42, 48, 64>>,
      sipBlockTimestamp |-> [ seconds |-> <<103, 151, 236, 244>>, nanoseconds |-> <<13, 213, 109, 0>> ],
      blockChecksum |-> <<19, 170>>,
      message |-> << [ categoryPayload |-> [ tag |-> 84,
                                             body |-> [ tradeMessagePayload |-> [ tag |-> 76,
                                                                                  body |-> [ participantId |-> <<78>>,
                                                                                             timestamp1 |-> [ seconds |-> <<103, 151, 236, 244>>, nanoseconds |-> <<13, 213, 0, 227>> ],
                                                                                             messageId |-> <<1>>,
                                                                                             transactionId |-> <<15, 1, 6, 93>>,
                                                                                             participantReferenceNumber |-> <<0, 0, 48, 48, 50, 49, 73, 84>>,
                                                                                             securitySymbol |-> <<71, 77, 69, 32, 32, 32, 32, 32, 32, 32, 32>>,
                                                                                             instrumentType |-> <<48>>,
                                                                                             saleConditions |-> [ settlementType |-> <<32>>,
                                                                                                                  tradeThroughExemptReason |-> <<32>>,
                                                                                                                  extendedHoursOrSequenceType |-> <<32>>,
                                                                                                                  sroTradeDetail |-> <<32>> ],
                                                                                             tradePrice |-> <<0, 0, 0, 0, 1, 157, 131, 96>>,
                                                                                             tradeVolume |-> <<0, 0, 0, 100>>,
                                                                                             sellersSaleDays |-> <<0>>,
                                                                                             stopStockIndicator |-> <<48>>,
                                                                                             tradeThroughExemptIndicator |-> <<48>>,
                                                                                             tradeReportingFacilityId |-> <<32>>,
                                                                                             timestamp2 |-> [ seconds |-> <<0, 0, 0, 0>>, nanoseconds |-> <<0, 0, 0, 0>> ],
                                                                                             shortSaleRestrictionIndicator |-> <<32>>,
                                                                                             primaryListingMarketParticipantId |-> <<78>>,
                                                                                             financialStatusIndicator |-> <<48>>,
                                                                                             heldTradeIndicator |-> <<32>>,
                                                                                             consolidatedHighLowLastIndicator |-> <<68>>,
                                                                                             participantOpenHighLowLastIndicator |-> <<68>> ] ] ] ] ] >>,
      blockPadByte |-> << >> ]

TradingStatusMessageCaptureHolds ==
    [ version |-> <<2>>,
      blockSize |-> <<0, 96>>,
      dataFeedIndicator |-> <<84>>,
      retransmissionIndicator |-> <<79>>,
      blockSequenceNumber |-> <<0, 42, 157, 173>>,
      sipBlockTimestamp |-> [ seconds |-> <<103, 151, 237, 154>>, nanoseconds |-> <<0, 89, 255, 0>> ],
      blockChecksum |-> <<16, 161>>,
      message |-> << [ categoryPayload |-> [ tag |-> 84,
                                             body |-> [ tradeMessagePayload |-> [ tag |-> 83,
                                                                                  body |-> [ participantId |-> <<83>>,
                                                                                             timestamp1 |-> [ seconds |-> <<103, 151, 237, 154>>, nanoseconds |-> <<0, 89, 230, 0>> ],
                                                                                             messageId |-> <<1>>,
                                                                                             transactionId |-> <<0, 0, 0, 0>>,
                                                                                             participantReferenceNumber |-> <<0, 0, 0, 0, 0, 0, 0, 0>>,
                                                                                             securitySymbol |-> <<72, 89, 66, 88, 32, 32, 32, 32, 32, 32, 32>>,
                                                                                             instrumentType |-> <<48>>,
                                                                                             lastPrice |-> <<0, 0, 0, 0, 0, 0, 0, 0>>,
                                                                                             highIndicationPriceUpperLimitPriceBand |-> <<0, 0, 0, 0, 2, 4, 52, 112>>,
                                                                                             lowIndicationPriceLowerLimitPriceBand |-> <<0, 0, 0, 0, 1, 166, 93, 0>>,
                                                                                             buyVolume |-> <<0, 0, 0, 0>>,
                                                                                             sellVolume |-> <<0, 0, 0, 0>>,
                                                                                             securityStatus |-> <<70>>,
                                                                                             haltReason |-> <<32>>,
                                                                                             shortSaleRestrictionIndicator |-> <<32>>,
                                                                                             primaryListingMarketParticipantId |-> <<78>>,
                                                                                             financialStatusIndicator |-> <<48>>,
                                                                                             limitUpLimitDownIndicator |-> <<66>> ] ] ] ] ] >>,
      blockPadByte |-> << >> ]

(* Every recorded packet holds what the model's parser reads from it, apart from this module *)
CapturesHoldValues ==
    /\ DecodePacket(LineIntegrityMessageCapture).value = LineIntegrityMessageCaptureHolds
    /\ DecodePacket(LongTradeMessageCapture).value = LongTradeMessageCaptureHolds
    /\ DecodePacket(TradingStatusMessageCapture).value = TradingStatusMessageCaptureHolds

=============================================================================

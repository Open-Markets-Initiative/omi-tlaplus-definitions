------------------ MODULE Siac_Cts_Output_v1_91_Captures -------------------
(***************************************************************************)
(* Recorded The Securities Industry Automation Corporation Output v1.91    *)
(* packets, as the bytes they were captured as. Each one decodes, consumes *)
(* the whole packet, encodes back to exactly the bytes it was read from,   *)
(* and holds the values another reader of the same model takes from those  *)
(* bytes.                                                                  *)
(***************************************************************************)
EXTENDS Siac_Cts_Output_v1_91

IndexMessageCapture ==
    << 0, 0, 66, 84, 79, 0, 4, 20, 183, 1, 89, 178, 237, 230, 3, 247,
       62, 88, 13, 182, 0, 45, 73, 73, 90, 0, 0, 0, 0, 0, 0, 0,
       0, 1, 4, 1, 33, 169, 0, 0, 48, 48, 50, 88, 118, 101, 78, 69,
       65, 82, 46, 73, 86, 32, 32, 32, 32, 0, 0, 0, 0, 2, 254, 102,
       12, 0 >>

LineIntegrityMessageCapture ==
    << 0, 0, 46, 84, 79, 0, 4, 22, 215, 1, 89, 178, 238, 22, 0, 0,
       156, 64, 5, 179, 0, 26, 67, 84, 83, 0, 0, 0, 0, 0, 0, 0,
       0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 >>

LongTradeMessageCapture ==
    << 0, 0, 92, 84, 79, 0, 14, 191, 220, 1, 89, 178, 242, 116, 54, 143,
       61, 72, 23, 242, 0, 72, 84, 76, 78, 89, 178, 242, 116, 54, 137, 66,
       8, 1, 22, 1, 217, 208, 0, 0, 48, 70, 83, 75, 75, 68, 65, 76,
       76, 69, 32, 32, 32, 32, 32, 32, 32, 48, 32, 70, 32, 73, 0, 0,
       0, 0, 4, 209, 16, 16, 0, 0, 0, 17, 0, 48, 49, 32, 89, 178,
       242, 116, 42, 70, 189, 24, 32, 78, 48, 32, 65, 65 >>

ShortTradeMessageCapture ==
    << 0, 0, 60, 84, 79, 0, 14, 191, 224, 1, 89, 178, 242, 116, 57, 134,
       30, 184, 17, 148, 0, 40, 84, 84, 84, 89, 178, 242, 116, 57, 124, 71,
       48, 1, 1, 9, 182, 110, 0, 0, 57, 48, 68, 64, 67, 86, 65, 77,
       80, 32, 32, 73, 52, 51, 217, 0, 20, 78, 65, 65 >>

TradingStatusMessageCapture ==
    << 0, 0, 96, 84, 79, 0, 15, 65, 245, 1, 89, 178, 243, 210, 1, 227,
       184, 8, 14, 108, 0, 76, 84, 83, 83, 0, 0, 0, 0, 0, 0, 0,
       0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 65, 78,
       87, 32, 32, 32, 32, 32, 32, 32, 32, 48, 0, 0, 0, 0, 0, 0,
       0, 0, 0, 0, 0, 0, 0, 88, 128, 64, 0, 0, 0, 0, 0, 57,
       251, 192, 0, 0, 0, 0, 0, 0, 0, 0, 70, 32, 32, 78, 48, 66 >>

Captures == { IndexMessageCapture, LineIntegrityMessageCapture, LongTradeMessageCapture, ShortTradeMessageCapture, TradingStatusMessageCapture }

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

IndexMessageCaptureHolds ==
    [ version |-> <<0>>,
      blockSize |-> <<0, 66>>,
      dataFeedIndicator |-> <<84>>,
      retransmissionIndicator |-> <<79>>,
      blockSequenceNumber |-> <<0, 4, 20, 183>>,
      sipBlockTimestamp |-> [ seconds |-> <<89, 178, 237, 230>>, nanoseconds |-> <<3, 247, 62, 88>> ],
      blockChecksum |-> <<13, 182>>,
      message |-> << [ categoryPayload |-> [ tag |-> 73,
                                             body |-> [ indicesMessagePayload |-> [ tag |-> 73,
                                                                                    body |-> [ participantId |-> <<90>>,
                                                                                               timestamp1 |-> [ seconds |-> <<0, 0, 0, 0>>, nanoseconds |-> <<0, 0, 0, 0>> ],
                                                                                               messageId |-> <<1>>,
                                                                                               transactionId |-> <<4, 1, 33, 169>>,
                                                                                               participantReferenceNumber |-> <<0, 0, 48, 48, 50, 88, 118, 101>>,
                                                                                               indexSymbol |-> <<78, 69, 65, 82, 46, 73, 86, 32, 32, 32, 32>>,
                                                                                               indexValue |-> <<0, 0, 0, 0, 2, 254, 102, 12>> ] ] ] ] ] >>,
      blockPadByte |-> <<0>> ]

LineIntegrityMessageCaptureHolds ==
    [ version |-> <<0>>,
      blockSize |-> <<0, 46>>,
      dataFeedIndicator |-> <<84>>,
      retransmissionIndicator |-> <<79>>,
      blockSequenceNumber |-> <<0, 4, 22, 215>>,
      sipBlockTimestamp |-> [ seconds |-> <<89, 178, 238, 22>>, nanoseconds |-> <<0, 0, 156, 64>> ],
      blockChecksum |-> <<5, 179>>,
      message |-> << [ categoryPayload |-> [ tag |-> 67,
                                             body |-> [ controlMessagePayload |-> [ tag |-> 84,
                                                                                    body |-> [ participantId |-> <<83>>,
                                                                                               timestamp1 |-> [ seconds |-> <<0, 0, 0, 0>>, nanoseconds |-> <<0, 0, 0, 0>> ],
                                                                                               messageId |-> <<1>>,
                                                                                               transactionId |-> <<0, 0, 0, 0>>,
                                                                                               participantReferenceNumber |-> <<0, 0, 0, 0, 0, 0, 0, 0>> ] ] ] ] ] >>,
      blockPadByte |-> << >> ]

LongTradeMessageCaptureHolds ==
    [ version |-> <<0>>,
      blockSize |-> <<0, 92>>,
      dataFeedIndicator |-> <<84>>,
      retransmissionIndicator |-> <<79>>,
      blockSequenceNumber |-> <<0, 14, 191, 220>>,
      sipBlockTimestamp |-> [ seconds |-> <<89, 178, 242, 116>>, nanoseconds |-> <<54, 143, 61, 72>> ],
      blockChecksum |-> <<23, 242>>,
      message |-> << [ categoryPayload |-> [ tag |-> 84,
                                             body |-> [ tradeMessagePayload |-> [ tag |-> 76,
                                                                                  body |-> [ participantId |-> <<78>>,
                                                                                             timestamp1 |-> [ seconds |-> <<89, 178, 242, 116>>, nanoseconds |-> <<54, 137, 66, 8>> ],
                                                                                             messageId |-> <<1>>,
                                                                                             transactionId |-> <<22, 1, 217, 208>>,
                                                                                             participantReferenceNumber |-> <<0, 0, 48, 70, 83, 75, 75, 68>>,
                                                                                             securitySymbol |-> <<65, 76, 76, 69, 32, 32, 32, 32, 32, 32, 32>>,
                                                                                             instrumentType |-> <<48>>,
                                                                                             saleConditions |-> [ category1 |-> <<32>>, category2 |-> <<70>>, category3 |-> <<32>>, category4 |-> <<73>> ],
                                                                                             tradePrice |-> <<0, 0, 0, 0, 4, 209, 16, 16>>,
                                                                                             tradeVolume |-> <<0, 0, 0, 17>>,
                                                                                             sellersSaleDays |-> <<0>>,
                                                                                             stopStockIndicator |-> <<48>>,
                                                                                             tradeThroughExemptIndicator |-> <<49>>,
                                                                                             tradeReportingFacilityId |-> <<32>>,
                                                                                             timestamp2 |-> [ seconds |-> <<89, 178, 242, 116>>, nanoseconds |-> <<42, 70, 189, 24>> ],
                                                                                             shortSaleRestrictionIndicator |-> <<32>>,
                                                                                             primaryListingMarketParticipantId |-> <<78>>,
                                                                                             financialStatusIndicator |-> <<48>>,
                                                                                             heldTradeIndicator |-> <<32>>,
                                                                                             consolidatedHighLowLastIndicator |-> <<65>>,
                                                                                             participantOpenHighLowLastIndicator |-> <<65>> ] ] ] ] ] >>,
      blockPadByte |-> << >> ]

ShortTradeMessageCaptureHolds ==
    [ version |-> <<0>>,
      blockSize |-> <<0, 60>>,
      dataFeedIndicator |-> <<84>>,
      retransmissionIndicator |-> <<79>>,
      blockSequenceNumber |-> <<0, 14, 191, 224>>,
      sipBlockTimestamp |-> [ seconds |-> <<89, 178, 242, 116>>, nanoseconds |-> <<57, 134, 30, 184>> ],
      blockChecksum |-> <<17, 148>>,
      message |-> << [ categoryPayload |-> [ tag |-> 84,
                                             body |-> [ tradeMessagePayload |-> [ tag |-> 84,
                                                                                  body |-> [ participantId |-> <<84>>,
                                                                                             timestamp1 |-> [ seconds |-> <<89, 178, 242, 116>>, nanoseconds |-> <<57, 124, 71, 48>> ],
                                                                                             messageId |-> <<1>>,
                                                                                             transactionId |-> <<1, 9, 182, 110>>,
                                                                                             participantReferenceNumber |-> <<0, 0, 57, 48, 68, 64, 67, 86>>,
                                                                                             securitySymbolShort |-> <<65, 77, 80, 32, 32>>,
                                                                                             saleCondition |-> <<73>>,
                                                                                             saleConditionCategory |-> <<52>>,
                                                                                             tradePriceShort |-> <<51, 217>>,
                                                                                             tradeVolumeShort |-> <<0, 20>>,
                                                                                             primaryListingMarketParticipantId |-> <<78>>,
                                                                                             consolidatedHighLowLastIndicator |-> <<65>>,
                                                                                             participantOpenHighLowLastIndicator |-> <<65>> ] ] ] ] ] >>,
      blockPadByte |-> << >> ]

TradingStatusMessageCaptureHolds ==
    [ version |-> <<0>>,
      blockSize |-> <<0, 96>>,
      dataFeedIndicator |-> <<84>>,
      retransmissionIndicator |-> <<79>>,
      blockSequenceNumber |-> <<0, 15, 65, 245>>,
      sipBlockTimestamp |-> [ seconds |-> <<89, 178, 243, 210>>, nanoseconds |-> <<1, 227, 184, 8>> ],
      blockChecksum |-> <<14, 108>>,
      message |-> << [ categoryPayload |-> [ tag |-> 84,
                                             body |-> [ tradeMessagePayload |-> [ tag |-> 83,
                                                                                  body |-> [ participantId |-> <<83>>,
                                                                                             timestamp1 |-> [ seconds |-> <<0, 0, 0, 0>>, nanoseconds |-> <<0, 0, 0, 0>> ],
                                                                                             messageId |-> <<1>>,
                                                                                             transactionId |-> <<0, 0, 0, 0>>,
                                                                                             participantReferenceNumber |-> <<0, 0, 0, 0, 0, 0, 0, 0>>,
                                                                                             securitySymbol |-> <<65, 78, 87, 32, 32, 32, 32, 32, 32, 32, 32>>,
                                                                                             instrumentType |-> <<48>>,
                                                                                             lastPrice |-> <<0, 0, 0, 0, 0, 0, 0, 0>>,
                                                                                             highIndicationPriceUpperLimitPriceBand |-> <<0, 0, 0, 0, 0, 88, 128, 64>>,
                                                                                             lowIndicationPriceLowerLimitPriceBand |-> <<0, 0, 0, 0, 0, 57, 251, 192>>,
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
    /\ DecodePacket(IndexMessageCapture).value = IndexMessageCaptureHolds
    /\ DecodePacket(LineIntegrityMessageCapture).value = LineIntegrityMessageCaptureHolds
    /\ DecodePacket(LongTradeMessageCapture).value = LongTradeMessageCaptureHolds
    /\ DecodePacket(ShortTradeMessageCapture).value = ShortTradeMessageCaptureHolds
    /\ DecodePacket(TradingStatusMessageCapture).value = TradingStatusMessageCaptureHolds

=============================================================================

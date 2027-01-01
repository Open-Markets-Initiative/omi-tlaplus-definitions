----------------- MODULE Siac_Cqs_Output_v2_11_b_Captures ------------------
(***************************************************************************)
(* Recorded The Securities Industry Automation Corporation v2.11.b         *)
(* packets, as the bytes they were captured as. Each one decodes, consumes *)
(* the whole packet, encodes back to exactly the bytes it was read from,   *)
(* and holds the values another reader of the same model takes from those  *)
(* bytes.                                                                  *)
(***************************************************************************)
EXTENDS Siac_Cqs_Output_v2_11_b

AuctionStatusMessageCapture ==
    << 2, 0, 148, 81, 79, 0, 107, 79, 192, 1, 106, 177, 50, 131, 3, 220,
       71, 30, 21, 24, 0, 128, 81, 65, 80, 106, 177, 50, 131, 3, 219, 212,
       230, 1, 60, 6, 200, 128, 0, 0, 48, 48, 68, 73, 52, 48, 84, 72,
       89, 32, 32, 32, 32, 32, 32, 32, 32, 48, 0, 0, 0, 0, 1, 66,
       146, 32, 0, 0, 0, 0, 1, 82, 190, 192, 0, 0, 0, 0, 1, 7,
       250, 32, 0, 32, 80, 48, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0,
       0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0,
       0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0,
       0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0,
       0, 0, 0, 0 >>

LineIntegrityMessageCapture ==
    << 2, 0, 46, 81, 79, 0, 248, 15, 85, 1, 106, 177, 49, 88, 0, 10,
       58, 253, 10, 38, 0, 26, 67, 84, 83, 106, 177, 49, 88, 0, 9, 102,
       64, 1, 3, 64, 0, 0, 13, 13, 48, 49, 77, 48, 77, 52 >>

OddLotLongQuoteMessageCapture ==
    << 2, 0, 72, 81, 79, 0, 248, 14, 169, 1, 106, 177, 49, 87, 59, 152,
       14, 161, 17, 142, 0, 51, 81, 77, 80, 106, 177, 49, 87, 59, 151, 170,
       182, 1, 54, 5, 27, 203, 0, 0, 48, 48, 65, 54, 85, 66, 67, 78,
       69, 81, 32, 32, 32, 32, 32, 32, 32, 69, 66, 1, 0, 80, 0, 0,
       0, 0, 2, 100, 242, 16, 2, 0 >>

OddLotShortQuoteMessageCapture ==
    << 2, 0, 56, 81, 79, 0, 24, 2, 72, 1, 106, 177, 49, 88, 0, 10,
       127, 129, 11, 68, 0, 35, 81, 82, 85, 106, 177, 49, 88, 0, 6, 189,
       210, 1, 20, 2, 58, 215, 0, 0, 0, 0, 0, 0, 0, 0, 88, 76,
       85, 32, 32, 76, 88, 0, 0, 0 >>

RoundLotLongQuoteMessageCapture ==
    << 2, 0, 124, 81, 79, 0, 20, 95, 185, 1, 106, 177, 49, 87, 59, 151,
       210, 228, 26, 110, 0, 103, 81, 75, 80, 106, 177, 49, 87, 59, 151, 82,
       253, 1, 80, 4, 153, 200, 0, 0, 48, 48, 57, 54, 69, 56, 74, 68,
       83, 84, 32, 32, 32, 32, 32, 32, 32, 82, 32, 0, 0, 0, 0, 1,
       74, 129, 96, 0, 0, 5, 220, 0, 0, 0, 0, 1, 78, 3, 208, 0,
       0, 0, 100, 32, 32, 32, 32, 32, 32, 32, 32, 0, 0, 0, 0, 0,
       0, 0, 0, 32, 80, 32, 32, 32, 71, 72, 66, 1, 0, 80, 0, 0,
       0, 0, 1, 75, 224, 240, 55, 32, 32, 32, 32, 0 >>

Captures == { AuctionStatusMessageCapture, LineIntegrityMessageCapture, OddLotLongQuoteMessageCapture, OddLotShortQuoteMessageCapture, RoundLotLongQuoteMessageCapture }

(* Every recorded packet reads, reads whole, and writes back unchanged *)
CapturesRoundTrip ==
    \A bytes \in Captures :
        LET read == DecodePacket(bytes)
        IN  /\ read.ok
            /\ read.rest = << >>
            /\ EncodePacket(read.value) = bytes

(* Every recorded packet is bytes *)
CapturesAreBytes == \A bytes \in Captures : \A i \in 1 .. Len(bytes) : bytes[i] \in Byte

(* The model's parser reads no value from these, which are held to the bytes that lie there: Reserved 62, Block Pad Byte *)

AuctionStatusMessageCaptureHolds ==
    [ version |-> <<2>>,
      blockSize |-> <<0, 148>>,
      dataFeedIndicator |-> <<81>>,
      retransmissionIndicator |-> <<79>>,
      blockSequenceNumber |-> <<0, 107, 79, 192>>,
      sipBlockTimestamp |-> [ seconds |-> <<106, 177, 50, 131>>, nanoseconds |-> <<3, 220, 71, 30>> ],
      blockChecksum |-> <<21, 24>>,
      message |-> << [ categoryPayload |-> [ tag |-> 81,
                                             body |-> [ quoteMessagePayload |-> [ tag |-> 65,
                                                                                  body |-> [ participantId |-> <<80>>,
                                                                                             timestamp1 |-> [ seconds |-> <<106, 177, 50, 131>>, nanoseconds |-> <<3, 219, 212, 230>> ],
                                                                                             messageId |-> <<1>>,
                                                                                             transactionId |-> <<60, 6, 200, 128>>,
                                                                                             participantReferenceNumber |-> <<0, 0, 48, 48, 68, 73, 52, 48>>,
                                                                                             securitySymbol |-> <<84, 72, 89, 32, 32, 32, 32, 32, 32, 32, 32>>,
                                                                                             instrumentType |-> <<48>>,
                                                                                             auctionCollarReferencePrice |-> <<0, 0, 0, 0, 1, 66, 146, 32>>,
                                                                                             auctionCollarUpperThresholdPrice |-> <<0, 0, 0, 0, 1, 82, 190, 192>>,
                                                                                             auctionCollarLowerThresholdPrice |-> <<0, 0, 0, 0, 1, 7, 250, 32>>,
                                                                                             numberOfExtensions |-> <<0>>,
                                                                                             shortSaleRestrictionIndicator |-> <<32>>,
                                                                                             primaryListingMarketParticipantId |-> <<80>>,
                                                                                             financialStatusIndicator |-> <<48>>,
                                                                                             reserved62 |-> <<0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0>> ] ] ] ] ] >>,
      blockPadByte |-> << >> ]

LineIntegrityMessageCaptureHolds ==
    [ version |-> <<2>>,
      blockSize |-> <<0, 46>>,
      dataFeedIndicator |-> <<81>>,
      retransmissionIndicator |-> <<79>>,
      blockSequenceNumber |-> <<0, 248, 15, 85>>,
      sipBlockTimestamp |-> [ seconds |-> <<106, 177, 49, 88>>, nanoseconds |-> <<0, 10, 58, 253>> ],
      blockChecksum |-> <<10, 38>>,
      message |-> << [ categoryPayload |-> [ tag |-> 67,
                                             body |-> [ controlMessagePayload |-> [ tag |-> 84,
                                                                                    body |-> [ participantId |-> <<83>>,
                                                                                               timestamp1 |-> [ seconds |-> <<106, 177, 49, 88>>, nanoseconds |-> <<0, 9, 102, 64>> ],
                                                                                               messageId |-> <<1>>,
                                                                                               transactionId |-> <<3, 64, 0, 0>>,
                                                                                               participantReferenceNumber |-> <<13, 13, 48, 49, 77, 48, 77, 52>> ] ] ] ] ] >>,
      blockPadByte |-> << >> ]

OddLotLongQuoteMessageCaptureHolds ==
    [ version |-> <<2>>,
      blockSize |-> <<0, 72>>,
      dataFeedIndicator |-> <<81>>,
      retransmissionIndicator |-> <<79>>,
      blockSequenceNumber |-> <<0, 248, 14, 169>>,
      sipBlockTimestamp |-> [ seconds |-> <<106, 177, 49, 87>>, nanoseconds |-> <<59, 152, 14, 161>> ],
      blockChecksum |-> <<17, 142>>,
      message |-> << [ categoryPayload |-> [ tag |-> 81,
                                             body |-> [ quoteMessagePayload |-> [ tag |-> 77,
                                                                                  body |-> [ participantId |-> <<80>>,
                                                                                             timestamp1 |-> [ seconds |-> <<106, 177, 49, 87>>, nanoseconds |-> <<59, 151, 170, 182>> ],
                                                                                             messageId |-> <<1>>,
                                                                                             transactionId |-> <<54, 5, 27, 203>>,
                                                                                             participantReferenceNumber |-> <<0, 0, 48, 48, 65, 54, 85, 66>>,
                                                                                             securitySymbol |-> <<67, 78, 69, 81, 32, 32, 32, 32, 32, 32, 32>>,
                                                                                             clearPriorOddLotQuotes |-> <<66>>,
                                                                                             oddLotBidLongQuoteAppendage |-> << [ oddLotQuoteParticipantId |-> <<80>>,
                                                                                                                                  oddLotQuotePriceLong |-> <<0, 0, 0, 0, 2, 100, 242, 16>>,
                                                                                                                                  oddLotQuoteSize |-> <<2>> ] >>,
                                                                                             oddLotOfferLongQuoteAppendage |-> << >>,
                                                                                             boloIndicatorChoice |-> [ tag |-> 69, body |-> [empty |-> 0] ] ] ] ] ] ] >>,
      blockPadByte |-> <<0>> ]

OddLotShortQuoteMessageCaptureHolds ==
    [ version |-> <<2>>,
      blockSize |-> <<0, 56>>,
      dataFeedIndicator |-> <<81>>,
      retransmissionIndicator |-> <<79>>,
      blockSequenceNumber |-> <<0, 24, 2, 72>>,
      sipBlockTimestamp |-> [ seconds |-> <<106, 177, 49, 88>>, nanoseconds |-> <<0, 10, 127, 129>> ],
      blockChecksum |-> <<11, 68>>,
      message |-> << [ categoryPayload |-> [ tag |-> 81,
                                             body |-> [ quoteMessagePayload |-> [ tag |-> 82,
                                                                                  body |-> [ participantId |-> <<85>>,
                                                                                             timestamp1 |-> [ seconds |-> <<106, 177, 49, 88>>, nanoseconds |-> <<0, 6, 189, 210>> ],
                                                                                             messageId |-> <<1>>,
                                                                                             transactionId |-> <<20, 2, 58, 215>>,
                                                                                             participantReferenceNumber |-> <<0, 0, 0, 0, 0, 0, 0, 0>>,
                                                                                             securitySymbol5 |-> <<88, 76, 85, 32, 32>>,
                                                                                             clearPriorOddLotQuotes |-> <<88>>,
                                                                                             oddLotBidShortQuoteAppendage |-> << >>,
                                                                                             oddLotOfferShortQuoteAppendage |-> << >>,
                                                                                             boloIndicatorChoice |-> [ tag |-> 76, body |-> [empty |-> 0] ] ] ] ] ] ] >>,
      blockPadByte |-> <<0>> ]

RoundLotLongQuoteMessageCaptureHolds ==
    [ version |-> <<2>>,
      blockSize |-> <<0, 124>>,
      dataFeedIndicator |-> <<81>>,
      retransmissionIndicator |-> <<79>>,
      blockSequenceNumber |-> <<0, 20, 95, 185>>,
      sipBlockTimestamp |-> [ seconds |-> <<106, 177, 49, 87>>, nanoseconds |-> <<59, 151, 210, 228>> ],
      blockChecksum |-> <<26, 110>>,
      message |-> << [ categoryPayload |-> [ tag |-> 81,
                                             body |-> [ quoteMessagePayload |-> [ tag |-> 75,
                                                                                  body |-> [ participantId |-> <<80>>,
                                                                                             timestamp1 |-> [ seconds |-> <<106, 177, 49, 87>>, nanoseconds |-> <<59, 151, 82, 253>> ],
                                                                                             messageId |-> <<1>>,
                                                                                             transactionId |-> <<80, 4, 153, 200>>,
                                                                                             participantReferenceNumber |-> <<0, 0, 48, 48, 57, 54, 69, 56>>,
                                                                                             securitySymbol |-> <<74, 68, 83, 84, 32, 32, 32, 32, 32, 32, 32>>,
                                                                                             quoteCondition |-> <<82>>,
                                                                                             securityStatusIndicator |-> <<32>>,
                                                                                             roundLotBidPriceLowerLimitPriceBand |-> <<0, 0, 0, 0, 1, 74, 129, 96>>,
                                                                                             roundLotBidSizeLong |-> <<0, 0, 5, 220>>,
                                                                                             roundLotOfferPriceUpperLimitPriceBand |-> <<0, 0, 0, 0, 1, 78, 3, 208>>,
                                                                                             roundLotOfferSizeLong |-> <<0, 0, 0, 100>>,
                                                                                             retailInterestIndicator |-> <<32>>,
                                                                                             settlementCondition |-> <<32>>,
                                                                                             marketCondition |-> <<32>>,
                                                                                             finraMarketMakerId |-> <<32, 32, 32, 32>>,
                                                                                             finraBboIndicator |-> <<32>>,
                                                                                             timestamp2 |-> [ seconds |-> <<0, 0, 0, 0>>, nanoseconds |-> <<0, 0, 0, 0>> ],
                                                                                             shortSaleRestrictionIndicator |-> <<32>>,
                                                                                             primaryListingMarketParticipantId |-> <<80>>,
                                                                                             sipGeneratedMessageIdentifier |-> <<32>>,
                                                                                             limitUpLimitDownLuldIndicator |-> <<32>>,
                                                                                             nationalBboLuldIndicator |-> <<32>>,
                                                                                             clearPriorOddLotQuotes |-> <<66>>,
                                                                                             nationalBboIndicatorChoice |-> [ tag |-> 71, body |-> [empty |-> 0] ],
                                                                                             oddLotBidExtendedQuoteAppendage |-> << [ oddLotQuoteParticipantId |-> <<80>>,
                                                                                                                                      oddLotQuotePriceLong |-> <<0, 0, 0, 0, 1, 75, 224, 240>>,
                                                                                                                                      oddLotQuoteSize |-> <<55>>,
                                                                                                                                      oddLotFinraMarketMakerId |-> <<32, 32, 32, 32>> ] >>,
                                                                                             oddLotOfferExtendedQuoteAppendage |-> << >>,
                                                                                             boloIndicatorChoice |-> [ tag |-> 72, body |-> [empty |-> 0] ] ] ] ] ] ] >>,
      blockPadByte |-> <<0>> ]

(* Every recorded packet holds what the model's parser reads from it, apart from this module *)
CapturesHoldValues ==
    /\ DecodePacket(AuctionStatusMessageCapture).value = AuctionStatusMessageCaptureHolds
    /\ DecodePacket(LineIntegrityMessageCapture).value = LineIntegrityMessageCaptureHolds
    /\ DecodePacket(OddLotLongQuoteMessageCapture).value = OddLotLongQuoteMessageCaptureHolds
    /\ DecodePacket(OddLotShortQuoteMessageCapture).value = OddLotShortQuoteMessageCaptureHolds
    /\ DecodePacket(RoundLotLongQuoteMessageCapture).value = RoundLotLongQuoteMessageCaptureHolds

=============================================================================

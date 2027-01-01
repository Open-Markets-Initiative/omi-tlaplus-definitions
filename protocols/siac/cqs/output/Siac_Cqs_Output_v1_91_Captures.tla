------------------ MODULE Siac_Cqs_Output_v1_91_Captures -------------------
(***************************************************************************)
(* Recorded The Securities Industry Automation Corporation Output v1.91    *)
(* packets, as the bytes they were captured as. Each one decodes, consumes *)
(* the whole packet, encodes back to exactly the bytes it was read from,   *)
(* and holds the values another reader of the same model takes from those  *)
(* bytes.                                                                  *)
(***************************************************************************)
EXTENDS Siac_Cqs_Output_v1_91

LongQuoteMessageCapture ==
    << 0, 0, 144, 81, 79, 1, 47, 81, 21, 1, 91, 209, 222, 0, 31, 101,
       56, 23, 26, 130, 0, 123, 81, 76, 75, 91, 209, 222, 0, 31, 94, 124,
       176, 1, 7, 77, 179, 112, 0, 0, 48, 48, 85, 105, 85, 104, 83, 84,
       79, 82, 32, 32, 32, 32, 32, 32, 32, 48, 82, 32, 0, 0, 0, 0,
       1, 193, 95, 16, 0, 0, 0, 1, 0, 0, 0, 0, 1, 193, 173, 48,
       0, 0, 0, 1, 32, 32, 32, 32, 32, 32, 32, 32, 0, 0, 0, 0,
       0, 0, 0, 1, 32, 78, 48, 32, 32, 65, 85, 90, 82, 0, 0, 0,
       0, 1, 193, 134, 32, 0, 0, 0, 3, 32, 32, 32, 32, 90, 82, 0,
       0, 0, 0, 1, 193, 173, 48, 0, 0, 0, 2, 32, 32, 32, 32, 0 >>

Captures == { LongQuoteMessageCapture }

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

LongQuoteMessageCaptureHolds ==
    [ version |-> <<0>>,
      blockSize |-> <<0, 144>>,
      dataFeedIndicator |-> <<81>>,
      retransmissionIndicator |-> <<79>>,
      blockSequenceNumber |-> <<1, 47, 81, 21>>,
      sipBlockTimestamp |-> [ seconds |-> <<91, 209, 222, 0>>, nanoseconds |-> <<31, 101, 56, 23>> ],
      blockChecksum |-> <<26, 130>>,
      message |-> << [ categoryPayload |-> [ tag |-> 81,
                                             body |-> [ quoteMessagePayload |-> [ tag |-> 76,
                                                                                  body |-> [ participantId |-> <<75>>,
                                                                                             participantTimestamp |-> [ seconds |-> <<91, 209, 222, 0>>, nanoseconds |-> <<31, 94, 124, 176>> ],
                                                                                             messageId |-> <<1>>,
                                                                                             transactionId |-> <<7, 77, 179, 112>>,
                                                                                             participantReferenceNumber |-> <<0, 0, 48, 48, 85, 105, 85, 104>>,
                                                                                             securitySymbolLong |-> <<83, 84, 79, 82, 32, 32, 32, 32, 32, 32, 32>>,
                                                                                             instrumentType |-> <<48>>,
                                                                                             quoteCondition |-> <<82>>,
                                                                                             securityStatusIndicator |-> <<32>>,
                                                                                             bidPriceLowerLimitPriceBand |-> <<0, 0, 0, 0, 1, 193, 95, 16>>,
                                                                                             bidSizeLong |-> <<0, 0, 0, 1>>,
                                                                                             offerPriceUpperLimitPriceBand |-> <<0, 0, 0, 0, 1, 193, 173, 48>>,
                                                                                             offerSizeLong |-> <<0, 0, 0, 1>>,
                                                                                             retailInterestIndicator |-> <<32>>,
                                                                                             settlementCondition |-> <<32>>,
                                                                                             marketCondition |-> <<32>>,
                                                                                             finraMarketMakerId |-> <<32, 32, 32, 32>>,
                                                                                             finraBboIndicator |-> <<32>>,
                                                                                             adfTimestamp |-> [ seconds |-> <<0, 0, 0, 0>>, nanoseconds |-> <<0, 0, 0, 1>> ],
                                                                                             shortSaleRestrictionIndicator |-> <<32>>,
                                                                                             primaryListingMarketParticipantId |-> <<78>>,
                                                                                             financialStatusIndicator |-> <<48>>,
                                                                                             sipGeneratedMessageIdentifier |-> <<32>>,
                                                                                             luldIndicator |-> <<32>>,
                                                                                             nationalBboLuldIndicator |-> <<65>>,
                                                                                             nationalBboIndicatorChoice |-> [ tag |-> 85,
                                                                                                                              body |-> [ nationalBestBidLongAppendage |-> [ bestBidParticipantId |-> <<90>>,
                                                                                                                                                                            bestBidQuoteCondition |-> <<82>>,
                                                                                                                                                                            bestBidPriceLong |-> <<0, 0, 0, 0, 1, 193, 134, 32>>,
                                                                                                                                                                            bestBidSizeLong |-> <<0, 0, 0, 3>>,
                                                                                                                                                                            finraBestBidMarketMakerId |-> <<32, 32, 32, 32>> ],
                                                                                                                                         nationalBestOfferLongAppendage |-> [ bestOfferParticipantId |-> <<90>>,
                                                                                                                                                                              bestOfferQuoteCondition |-> <<82>>,
                                                                                                                                                                              bestOfferPriceLong |-> <<0, 0, 0, 0, 1, 193, 173, 48>>,
                                                                                                                                                                              bestOfferSizeLong |-> <<0, 0, 0, 2>>,
                                                                                                                                                                              finraBestOfferMarketMakerId |-> <<32, 32, 32, 32>> ] ] ] ] ] ] ] ] >>,
      blockPadByte |-> <<0>> ]

(* Every recorded packet holds what the model's parser reads from it, apart from this module *)
CapturesHoldValues ==
    /\ DecodePacket(LongQuoteMessageCapture).value = LongQuoteMessageCaptureHolds

=============================================================================

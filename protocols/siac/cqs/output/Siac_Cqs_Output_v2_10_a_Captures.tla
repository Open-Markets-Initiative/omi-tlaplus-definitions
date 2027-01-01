----------------- MODULE Siac_Cqs_Output_v2_10_a_Captures ------------------
(***************************************************************************)
(* Recorded The Securities Industry Automation Corporation v2.10.a         *)
(* packets, as the bytes they were captured as. Each one decodes, consumes *)
(* the whole packet, encodes back to exactly the bytes it was read from,   *)
(* and holds the values another reader of the same model takes from those  *)
(* bytes.                                                                  *)
(***************************************************************************)
EXTENDS Siac_Cqs_Output_v2_10_a

EndOfDayMessageCapture ==
    << 2, 0, 46, 81, 79, 1, 140, 31, 129, 1, 105, 213, 155, 172, 0, 0,
       45, 231, 9, 173, 0, 26, 67, 90, 83, 105, 213, 155, 172, 0, 0, 11,
       123, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 >>

FinraCloseMessageCapture ==
    << 2, 0, 46, 81, 79, 1, 138, 57, 167, 1, 105, 213, 133, 104, 0, 28,
       163, 67, 10, 170, 0, 26, 67, 67, 68, 105, 213, 133, 104, 0, 18, 115,
       121, 1, 0, 0, 0, 0, 0, 0, 65, 48, 48, 48, 48, 50 >>

FinraOpenMessageCapture ==
    << 2, 0, 46, 81, 79, 0, 5, 23, 107, 1, 105, 212, 241, 192, 0, 43,
       193, 255, 12, 255, 0, 26, 67, 79, 68, 105, 212, 241, 192, 0, 32, 194,
       219, 1, 0, 0, 0, 0, 0, 0, 65, 48, 48, 48, 48, 49 >>

LineIntegrityMessageCapture ==
    << 2, 0, 46, 81, 79, 0, 0, 0, 0, 1, 105, 212, 133, 39, 43, 159,
       48, 110, 8, 151, 0, 26, 67, 84, 83, 105, 212, 133, 39, 43, 159, 41,
       148, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 >>

LongQuoteMessageCapture ==
    << 2, 0, 108, 81, 79, 0, 0, 0, 203, 1, 105, 212, 150, 92, 28, 243,
       200, 73, 18, 234, 0, 87, 81, 76, 78, 105, 212, 135, 175, 17, 102, 187,
       189, 1, 65, 0, 0, 4, 1, 0, 48, 48, 48, 48, 48, 49, 76, 86,
       87, 82, 46, 87, 83, 32, 32, 32, 32, 48, 82, 32, 0, 0, 0, 0,
       0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0,
       0, 0, 0, 0, 32, 32, 32, 32, 32, 32, 32, 32, 0, 0, 0, 0,
       0, 0, 0, 0, 67, 78, 48, 32, 32, 32, 79, 0 >>

MarketWideCircuitBreakerDeclineLevelStatusMessageCapture ==
    << 2, 0, 72, 81, 79, 0, 4, 4, 168, 1, 105, 212, 227, 179, 51, 241,
       128, 196, 18, 163, 0, 51, 77, 75, 83, 105, 212, 227, 179, 51, 241, 94,
       125, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0,
       0, 1, 110, 130, 75, 64, 0, 0, 0, 1, 86, 220, 250, 208, 0, 0,
       0, 1, 59, 70, 193, 32, 0, 0 >>

StartOfDayMessageCapture ==
    << 2, 0, 46, 81, 79, 0, 0, 0, 0, 1, 105, 212, 150, 88, 0, 6,
       82, 152, 7, 226, 0, 26, 67, 65, 83, 105, 212, 150, 88, 0, 1, 166,
       50, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 >>

SymbolReferenceDataMessageCapture ==
    << 2, 1, 182, 81, 79, 0, 0, 0, 1, 2, 105, 212, 150, 88, 0, 6,
       125, 183, 63, 240, 0, 209, 65, 83, 83, 105, 212, 150, 88, 0, 1, 166,
       50, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 74, 69,
       78, 65, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32,
       32, 32, 32, 32, 78, 0, 0, 0, 0, 0, 155, 202, 208, 0, 0, 0,
       0, 0, 155, 202, 208, 0, 100, 0, 50, 0, 15, 66, 64, 48, 48, 48,
       32, 32, 48, 0, 0, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32,
       32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32,
       32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32,
       32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32,
       32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32,
       32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32,
       32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32,
       32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32,
       32, 32, 32, 32, 32, 0, 209, 65, 83, 83, 105, 212, 150, 88, 0, 1,
       166, 50, 2, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 74,
       69, 78, 65, 114, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32,
       32, 32, 32, 32, 32, 78, 0, 0, 0, 0, 0, 2, 152, 16, 0, 0,
       0, 0, 0, 2, 152, 16, 0, 100, 0, 48, 0, 15, 66, 64, 48, 48,
       48, 32, 32, 48, 0, 0, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32,
       32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32,
       32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32,
       32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32,
       32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32,
       32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32,
       32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32,
       32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32,
       32, 32, 32, 32, 32, 32 >>

Captures == { EndOfDayMessageCapture, FinraCloseMessageCapture, FinraOpenMessageCapture, LineIntegrityMessageCapture, LongQuoteMessageCapture, MarketWideCircuitBreakerDeclineLevelStatusMessageCapture, StartOfDayMessageCapture, SymbolReferenceDataMessageCapture }

(* Every recorded packet reads, reads whole, and writes back unchanged *)
CapturesRoundTrip ==
    \A bytes \in Captures :
        LET read == DecodePacket(bytes)
        IN  /\ read.ok
            /\ read.rest = << >>
            /\ EncodePacket(read.value) = bytes

(* Every recorded packet is bytes *)
CapturesAreBytes == \A bytes \in Captures : \A i \in 1 .. Len(bytes) : bytes[i] \in Byte

(* The model's parser reads no value from these, which are held to the bytes that lie there: Block Pad Byte, Reserved, Second Reserved, Third Reserved, Reserved 128 *)

EndOfDayMessageCaptureHolds ==
    [ version |-> <<2>>,
      blockSize |-> <<0, 46>>,
      dataFeedIndicator |-> <<81>>,
      retransmissionIndicator |-> <<79>>,
      blockSequenceNumber |-> <<1, 140, 31, 129>>,
      sipBlockTimestamp |-> [ seconds |-> <<105, 213, 155, 172>>, nanoseconds |-> <<0, 0, 45, 231>> ],
      blockChecksum |-> <<9, 173>>,
      message |-> << [ categoryPayload |-> [ tag |-> 67,
                                             body |-> [ controlMessagePayload |-> [ tag |-> 90,
                                                                                    body |-> [ participantId |-> <<83>>,
                                                                                               timestamp1 |-> [ seconds |-> <<105, 213, 155, 172>>, nanoseconds |-> <<0, 0, 11, 123>> ],
                                                                                               messageId |-> <<1>>,
                                                                                               transactionId |-> <<0, 0, 0, 0>>,
                                                                                               participantReferenceNumber |-> <<0, 0, 0, 0, 0, 0, 0, 0>> ] ] ] ] ] >>,
      blockPadByte |-> << >> ]

FinraCloseMessageCaptureHolds ==
    [ version |-> <<2>>,
      blockSize |-> <<0, 46>>,
      dataFeedIndicator |-> <<81>>,
      retransmissionIndicator |-> <<79>>,
      blockSequenceNumber |-> <<1, 138, 57, 167>>,
      sipBlockTimestamp |-> [ seconds |-> <<105, 213, 133, 104>>, nanoseconds |-> <<0, 28, 163, 67>> ],
      blockChecksum |-> <<10, 170>>,
      message |-> << [ categoryPayload |-> [ tag |-> 67,
                                             body |-> [ controlMessagePayload |-> [ tag |-> 67,
                                                                                    body |-> [ participantId |-> <<68>>,
                                                                                               timestamp1 |-> [ seconds |-> <<105, 213, 133, 104>>, nanoseconds |-> <<0, 18, 115, 121>> ],
                                                                                               messageId |-> <<1>>,
                                                                                               transactionId |-> <<0, 0, 0, 0>>,
                                                                                               participantReferenceNumber |-> <<0, 0, 65, 48, 48, 48, 48, 50>> ] ] ] ] ] >>,
      blockPadByte |-> << >> ]

FinraOpenMessageCaptureHolds ==
    [ version |-> <<2>>,
      blockSize |-> <<0, 46>>,
      dataFeedIndicator |-> <<81>>,
      retransmissionIndicator |-> <<79>>,
      blockSequenceNumber |-> <<0, 5, 23, 107>>,
      sipBlockTimestamp |-> [ seconds |-> <<105, 212, 241, 192>>, nanoseconds |-> <<0, 43, 193, 255>> ],
      blockChecksum |-> <<12, 255>>,
      message |-> << [ categoryPayload |-> [ tag |-> 67,
                                             body |-> [ controlMessagePayload |-> [ tag |-> 79,
                                                                                    body |-> [ participantId |-> <<68>>,
                                                                                               timestamp1 |-> [ seconds |-> <<105, 212, 241, 192>>, nanoseconds |-> <<0, 32, 194, 219>> ],
                                                                                               messageId |-> <<1>>,
                                                                                               transactionId |-> <<0, 0, 0, 0>>,
                                                                                               participantReferenceNumber |-> <<0, 0, 65, 48, 48, 48, 48, 49>> ] ] ] ] ] >>,
      blockPadByte |-> << >> ]

LineIntegrityMessageCaptureHolds ==
    [ version |-> <<2>>,
      blockSize |-> <<0, 46>>,
      dataFeedIndicator |-> <<81>>,
      retransmissionIndicator |-> <<79>>,
      blockSequenceNumber |-> <<0, 0, 0, 0>>,
      sipBlockTimestamp |-> [ seconds |-> <<105, 212, 133, 39>>, nanoseconds |-> <<43, 159, 48, 110>> ],
      blockChecksum |-> <<8, 151>>,
      message |-> << [ categoryPayload |-> [ tag |-> 67,
                                             body |-> [ controlMessagePayload |-> [ tag |-> 84,
                                                                                    body |-> [ participantId |-> <<83>>,
                                                                                               timestamp1 |-> [ seconds |-> <<105, 212, 133, 39>>, nanoseconds |-> <<43, 159, 41, 148>> ],
                                                                                               messageId |-> <<1>>,
                                                                                               transactionId |-> <<0, 0, 0, 0>>,
                                                                                               participantReferenceNumber |-> <<0, 0, 0, 0, 0, 0, 0, 0>> ] ] ] ] ] >>,
      blockPadByte |-> << >> ]

LongQuoteMessageCaptureHolds ==
    [ version |-> <<2>>,
      blockSize |-> <<0, 108>>,
      dataFeedIndicator |-> <<81>>,
      retransmissionIndicator |-> <<79>>,
      blockSequenceNumber |-> <<0, 0, 0, 203>>,
      sipBlockTimestamp |-> [ seconds |-> <<105, 212, 150, 92>>, nanoseconds |-> <<28, 243, 200, 73>> ],
      blockChecksum |-> <<18, 234>>,
      message |-> << [ categoryPayload |-> [ tag |-> 81,
                                             body |-> [ quoteMessagePayload |-> [ tag |-> 76,
                                                                                  body |-> [ participantId |-> <<78>>,
                                                                                             timestamp1 |-> [ seconds |-> <<105, 212, 135, 175>>, nanoseconds |-> <<17, 102, 187, 189>> ],
                                                                                             messageId |-> <<1>>,
                                                                                             transactionId |-> <<65, 0, 0, 4>>,
                                                                                             participantReferenceNumber |-> <<1, 0, 48, 48, 48, 48, 48, 49>>,
                                                                                             securitySymbol |-> <<76, 86, 87, 82, 46, 87, 83, 32, 32, 32, 32>>,
                                                                                             instrumentType |-> <<48>>,
                                                                                             quoteCondition |-> <<82>>,
                                                                                             securityStatusIndicator |-> <<32>>,
                                                                                             bidPriceLowerLimitPriceBand |-> <<0, 0, 0, 0, 0, 0, 0, 0>>,
                                                                                             bidSizeLong |-> <<0, 0, 0, 0>>,
                                                                                             offerPriceUpperLimitPriceBand |-> <<0, 0, 0, 0, 0, 0, 0, 0>>,
                                                                                             offerSizeLong |-> <<0, 0, 0, 0>>,
                                                                                             retailInterestIndicator |-> <<32>>,
                                                                                             settlementCondition |-> <<32>>,
                                                                                             marketCondition |-> <<32>>,
                                                                                             finraMarketMakerId |-> <<32, 32, 32, 32>>,
                                                                                             finraBboIndicator |-> <<32>>,
                                                                                             timestamp2 |-> [ seconds |-> <<0, 0, 0, 0>>, nanoseconds |-> <<0, 0, 0, 0>> ],
                                                                                             shortSaleRestrictionIndicator |-> <<67>>,
                                                                                             primaryListingMarketParticipantId |-> <<78>>,
                                                                                             financialStatusIndicator |-> <<48>>,
                                                                                             sipGeneratedMessageIdentifier |-> <<32>>,
                                                                                             limitUpLimitDownLuldIndicator |-> <<32>>,
                                                                                             nationalBboLuldIndicator |-> <<32>>,
                                                                                             nationalBboIndicatorChoice |-> [ tag |-> 79, body |-> [empty |-> 0] ] ] ] ] ] ] >>,
      blockPadByte |-> <<0>> ]

MarketWideCircuitBreakerDeclineLevelStatusMessageCaptureHolds ==
    [ version |-> <<2>>,
      blockSize |-> <<0, 72>>,
      dataFeedIndicator |-> <<81>>,
      retransmissionIndicator |-> <<79>>,
      blockSequenceNumber |-> <<0, 4, 4, 168>>,
      sipBlockTimestamp |-> [ seconds |-> <<105, 212, 227, 179>>, nanoseconds |-> <<51, 241, 128, 196>> ],
      blockChecksum |-> <<18, 163>>,
      message |-> << [ categoryPayload |-> [ tag |-> 77,
                                             body |-> [ marketStatusMessagePayload |-> [ tag |-> 75,
                                                                                         body |-> [ participantId |-> <<83>>,
                                                                                                    timestamp1 |-> [ seconds |-> <<105, 212, 227, 179>>, nanoseconds |-> <<51, 241, 94, 125>> ],
                                                                                                    messageId |-> <<1>>,
                                                                                                    transactionId |-> <<0, 0, 0, 0>>,
                                                                                                    participantReferenceNumber |-> <<0, 0, 0, 0, 0, 0, 0, 0>>,
                                                                                                    mwcbLevel1 |-> <<0, 0, 0, 1, 110, 130, 75, 64>>,
                                                                                                    mwcbLevel2 |-> <<0, 0, 0, 1, 86, 220, 250, 208>>,
                                                                                                    mwcbLevel3 |-> <<0, 0, 0, 1, 59, 70, 193, 32>>,
                                                                                                    reserved |-> <<0>> ] ] ] ] ] >>,
      blockPadByte |-> <<0>> ]

StartOfDayMessageCaptureHolds ==
    [ version |-> <<2>>,
      blockSize |-> <<0, 46>>,
      dataFeedIndicator |-> <<81>>,
      retransmissionIndicator |-> <<79>>,
      blockSequenceNumber |-> <<0, 0, 0, 0>>,
      sipBlockTimestamp |-> [ seconds |-> <<105, 212, 150, 88>>, nanoseconds |-> <<0, 6, 82, 152>> ],
      blockChecksum |-> <<7, 226>>,
      message |-> << [ categoryPayload |-> [ tag |-> 67,
                                             body |-> [ controlMessagePayload |-> [ tag |-> 65,
                                                                                    body |-> [ participantId |-> <<83>>,
                                                                                               timestamp1 |-> [ seconds |-> <<105, 212, 150, 88>>, nanoseconds |-> <<0, 1, 166, 50>> ],
                                                                                               messageId |-> <<1>>,
                                                                                               transactionId |-> <<0, 0, 0, 0>>,
                                                                                               participantReferenceNumber |-> <<0, 0, 0, 0, 0, 0, 0, 0>> ] ] ] ] ] >>,
      blockPadByte |-> << >> ]

SymbolReferenceDataMessageCaptureHolds ==
    [ version |-> <<2>>,
      blockSize |-> <<1, 182>>,
      dataFeedIndicator |-> <<81>>,
      retransmissionIndicator |-> <<79>>,
      blockSequenceNumber |-> <<0, 0, 0, 1>>,
      sipBlockTimestamp |-> [ seconds |-> <<105, 212, 150, 88>>, nanoseconds |-> <<0, 6, 125, 183>> ],
      blockChecksum |-> <<63, 240>>,
      message |-> << [ categoryPayload |-> [ tag |-> 65,
                                             body |-> [ administrativeMessagePayload |-> [ tag |-> 83,
                                                                                           body |-> [ participantId |-> <<83>>,
                                                                                                      timestamp1 |-> [ seconds |-> <<105, 212, 150, 88>>, nanoseconds |-> <<0, 1, 166, 50>> ],
                                                                                                      messageId |-> <<1>>,
                                                                                                      transactionId |-> <<0, 0, 0, 0>>,
                                                                                                      participantReferenceNumber |-> <<0, 0, 0, 0, 0, 0, 0, 0>>,
                                                                                                      securitySymbol |-> <<74, 69, 78, 65, 32, 32, 32, 32, 32, 32, 32>>,
                                                                                                      priorSecuritySymbol |-> <<32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32>>,
                                                                                                      primaryListingMarketParticipantId |-> <<78>>,
                                                                                                      primaryListingMarketPreviousClosingPrice |-> <<0, 0, 0, 0, 0, 155, 202, 208>>,
                                                                                                      consolidatedClosingPrice |-> <<0, 0, 0, 0, 0, 155, 202, 208>>,
                                                                                                      roundLotSize |-> <<0, 100>>,
                                                                                                      reserved |-> <<0>>,
                                                                                                      luldTier |-> <<50>>,
                                                                                                      luldLeverageRatio |-> <<0, 15, 66, 64>>,
                                                                                                      test |-> <<48>>,
                                                                                                      ipo |-> <<48>>,
                                                                                                      financialStatusIndicator |-> <<48>>,
                                                                                                      shortSaleRestrictionIndicator |-> <<32>>,
                                                                                                      haltReason |-> <<32>>,
                                                                                                      instrumentType |-> <<48>>,
                                                                                                      secondReserved |-> <<0>>,
                                                                                                      thirdReserved |-> <<0>>,
                                                                                                      reserved128 |-> <<32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32>> ] ] ] ] ],
                     [ categoryPayload |-> [ tag |-> 65,
                                             body |-> [ administrativeMessagePayload |-> [ tag |-> 83,
                                                                                           body |-> [ participantId |-> <<83>>,
                                                                                                      timestamp1 |-> [ seconds |-> <<105, 212, 150, 88>>, nanoseconds |-> <<0, 1, 166, 50>> ],
                                                                                                      messageId |-> <<2>>,
                                                                                                      transactionId |-> <<0, 0, 0, 0>>,
                                                                                                      participantReferenceNumber |-> <<0, 0, 0, 0, 0, 0, 0, 0>>,
                                                                                                      securitySymbol |-> <<74, 69, 78, 65, 114, 32, 32, 32, 32, 32, 32>>,
                                                                                                      priorSecuritySymbol |-> <<32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32>>,
                                                                                                      primaryListingMarketParticipantId |-> <<78>>,
                                                                                                      primaryListingMarketPreviousClosingPrice |-> <<0, 0, 0, 0, 0, 2, 152, 16>>,
                                                                                                      consolidatedClosingPrice |-> <<0, 0, 0, 0, 0, 2, 152, 16>>,
                                                                                                      roundLotSize |-> <<0, 100>>,
                                                                                                      reserved |-> <<0>>,
                                                                                                      luldTier |-> <<48>>,
                                                                                                      luldLeverageRatio |-> <<0, 15, 66, 64>>,
                                                                                                      test |-> <<48>>,
                                                                                                      ipo |-> <<48>>,
                                                                                                      financialStatusIndicator |-> <<48>>,
                                                                                                      shortSaleRestrictionIndicator |-> <<32>>,
                                                                                                      haltReason |-> <<32>>,
                                                                                                      instrumentType |-> <<48>>,
                                                                                                      secondReserved |-> <<0>>,
                                                                                                      thirdReserved |-> <<0>>,
                                                                                                      reserved128 |-> <<32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32>> ] ] ] ] ] >>,
      blockPadByte |-> << >> ]

(* Every recorded packet holds what the model's parser reads from it, apart from this module *)
CapturesHoldValues ==
    /\ DecodePacket(EndOfDayMessageCapture).value = EndOfDayMessageCaptureHolds
    /\ DecodePacket(FinraCloseMessageCapture).value = FinraCloseMessageCaptureHolds
    /\ DecodePacket(FinraOpenMessageCapture).value = FinraOpenMessageCaptureHolds
    /\ DecodePacket(LineIntegrityMessageCapture).value = LineIntegrityMessageCaptureHolds
    /\ DecodePacket(LongQuoteMessageCapture).value = LongQuoteMessageCaptureHolds
    /\ DecodePacket(MarketWideCircuitBreakerDeclineLevelStatusMessageCapture).value = MarketWideCircuitBreakerDeclineLevelStatusMessageCaptureHolds
    /\ DecodePacket(StartOfDayMessageCapture).value = StartOfDayMessageCaptureHolds
    /\ DecodePacket(SymbolReferenceDataMessageCapture).value = SymbolReferenceDataMessageCaptureHolds

=============================================================================

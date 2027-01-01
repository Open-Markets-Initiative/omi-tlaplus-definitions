------------------ MODULE Siac_Opra_Output_v6_1_Captures -------------------
(***************************************************************************)
(* Recorded The Securities Industry Automation Corporation Output v6.1     *)
(* packets, as the bytes they were captured as. Each one decodes, consumes *)
(* the whole packet, encodes back to exactly the bytes it was read from,   *)
(* and holds the values another reader of the same model takes from those  *)
(* bytes.                                                                  *)
(***************************************************************************)
EXTENDS Siac_Opra_Output_v6_1

ControlMessageCapture ==
    << 6, 0, 34, 79, 32, 0, 21, 57, 215, 47, 1, 100, 228, 198, 108, 30,
       14, 59, 0, 5, 210, 79, 72, 78, 32, 0, 0, 0, 0, 0, 0, 0,
       0, 0 >>

EquityAndIndexLastSaleMessageCapture ==
    << 6, 0, 64, 79, 32, 0, 21, 49, 20, 92, 1, 100, 228, 198, 104, 10,
       45, 18, 0, 10, 53, 69, 97, 97, 32, 30, 0, 114, 22, 10, 40, 196,
       224, 83, 80, 89, 32, 32, 0, 84, 22, 23, 65, 0, 0, 17, 8, 0,
       0, 0, 1, 66, 0, 0, 0, 13, 0, 0, 0, 0, 0, 0, 0, 0 >>

ShortEquityAndIndexQuoteMessageCapture ==
    << 6, 0, 50, 79, 32, 0, 12, 96, 62, 190, 1, 100, 228, 198, 103, 59,
       151, 206, 0, 16, 114, 67, 113, 65, 65, 65, 11, 204, 67, 59, 147, 44,
       200, 83, 80, 89, 32, 67, 15, 24, 17, 198, 6, 240, 0, 207, 6, 254,
       0, 212 >>

Captures == { ControlMessageCapture, EquityAndIndexLastSaleMessageCapture, ShortEquityAndIndexQuoteMessageCapture }

(* Every recorded packet reads, reads whole, and writes back unchanged *)
CapturesRoundTrip ==
    \A bytes \in Captures :
        LET read == DecodePacket(bytes)
        IN  /\ read.ok
            /\ read.rest = << >>
            /\ EncodePacket(read.value) = bytes

(* Every recorded packet is bytes *)
CapturesAreBytes == \A bytes \in Captures : \A i \in 1 .. Len(bytes) : bytes[i] \in Byte

(* The model's parser reads no value from these, which are held to the bytes that lie there: Block Pad Byte, Reserved 1, Reserved 4 *)

ControlMessageCaptureHolds ==
    [ version |-> <<6>>,
      blockSize |-> <<0, 34>>,
      dataFeedIndicator |-> <<79>>,
      retransmissionIndicator |-> <<32>>,
      sessionIndicator |-> <<0>>,
      blockSequenceNumber |-> <<21, 57, 215, 47>>,
      blockTimestamp |-> [ seconds |-> <<100, 228, 198, 108>>, nanoseconds |-> <<30, 14, 59, 0>> ],
      blockChecksum |-> <<5, 210>>,
      message |-> << [ participantId |-> <<79>>,
                       payload |-> [ tag |-> 72,
                                     body |-> [ controlMessagePayload |-> [ tag |-> 78,
                                                                            body |-> [ messageIndicator |-> <<32>>,
                                                                                       transactionId |-> <<0, 0, 0, 0>>,
                                                                                       participantReferenceNumber |-> <<0, 0, 0, 0>> ] ] ] ] ] >>,
      blockPadByte |-> <<0>> ]

EquityAndIndexLastSaleMessageCaptureHolds ==
    [ version |-> <<6>>,
      blockSize |-> <<0, 64>>,
      dataFeedIndicator |-> <<79>>,
      retransmissionIndicator |-> <<32>>,
      sessionIndicator |-> <<0>>,
      blockSequenceNumber |-> <<21, 49, 20, 92>>,
      blockTimestamp |-> [ seconds |-> <<100, 228, 198, 104>>, nanoseconds |-> <<10, 45, 18, 0>> ],
      blockChecksum |-> <<10, 53>>,
      message |-> << [ participantId |-> <<69>>,
                       payload |-> [ tag |-> 97,
                                     body |-> [ equityAndIndexLastSaleMessagePayload |-> [ tag |-> 97,
                                                                                           body |-> [ messageIndicator |-> <<32>>,
                                                                                                      transactionId |-> <<30, 0, 114, 22>>,
                                                                                                      participantReferenceNumber |-> <<10, 40, 196, 224>>,
                                                                                                      securitySymbol |-> <<83, 80, 89, 32, 32>>,
                                                                                                      reserved1 |-> <<0>>,
                                                                                                      expirationBlock |-> [ expirationMonth |-> <<84>>, expirationDay |-> <<22>>, expirationYear |-> <<23>> ],
                                                                                                      strikePriceDenominatorCode |-> <<65>>,
                                                                                                      strikePrice |-> <<0, 0, 17, 8>>,
                                                                                                      volume |-> <<0, 0, 0, 1>>,
                                                                                                      premiumPriceDenominatorCode |-> <<66>>,
                                                                                                      premiumPrice |-> <<0, 0, 0, 13>>,
                                                                                                      tradeIdentifier |-> <<0, 0, 0, 0>>,
                                                                                                      reserved4 |-> <<0, 0, 0, 0>> ] ] ] ] ] >>,
      blockPadByte |-> << >> ]

ShortEquityAndIndexQuoteMessageCaptureHolds ==
    [ version |-> <<6>>,
      blockSize |-> <<0, 50>>,
      dataFeedIndicator |-> <<79>>,
      retransmissionIndicator |-> <<32>>,
      sessionIndicator |-> <<0>>,
      blockSequenceNumber |-> <<12, 96, 62, 190>>,
      blockTimestamp |-> [ seconds |-> <<100, 228, 198, 103>>, nanoseconds |-> <<59, 151, 206, 0>> ],
      blockChecksum |-> <<16, 114>>,
      message |-> << [ participantId |-> <<67>>,
                       payload |-> [ tag |-> 113,
                                     body |-> [ shortEquityAndIndexQuoteMessagePayload |-> [ tag |-> 65,
                                                                                             body |-> [ transactionId |-> <<65, 11, 204, 67>>,
                                                                                                        participantReferenceNumber |-> <<59, 147, 44, 200>>,
                                                                                                        securitySymbolShort |-> <<83, 80, 89, 32>>,
                                                                                                        expirationBlock |-> [ expirationMonth |-> <<67>>, expirationDay |-> <<15>>, expirationYear |-> <<24>> ],
                                                                                                        strikePriceShort |-> <<17, 198>>,
                                                                                                        bidPriceShort |-> <<6, 240>>,
                                                                                                        bidSizeShort |-> <<0, 207>>,
                                                                                                        offerPriceShort |-> <<6, 254>>,
                                                                                                        offerSizeShort |-> <<0, 212>>,
                                                                                                        bboIndicatorChoice |-> [ tag |-> 65, body |-> [empty |-> 0] ] ] ] ] ] ] >>,
      blockPadByte |-> << >> ]

(* Every recorded packet holds what the model's parser reads from it, apart from this module *)
CapturesHoldValues ==
    /\ DecodePacket(ControlMessageCapture).value = ControlMessageCaptureHolds
    /\ DecodePacket(EquityAndIndexLastSaleMessageCapture).value = EquityAndIndexLastSaleMessageCaptureHolds
    /\ DecodePacket(ShortEquityAndIndexQuoteMessageCapture).value = ShortEquityAndIndexQuoteMessageCaptureHolds

=============================================================================

------------- MODULE BlueEquities_MemoirLastSale_v1_3_Captures -------------
(***************************************************************************)
(* Recorded Blue Ocean Technologies Member Order Information Record Last   *)
(* Sale v1.3 packets, as the bytes they were captured as. Each one         *)
(* decodes, consumes the whole packet, encodes back to exactly the bytes   *)
(* it was read from, and holds the values another reader of the same model *)
(* takes from those bytes.                                                 *)
(***************************************************************************)
EXTENDS BlueEquities_MemoirLastSale_v1_3

InstrumentDirectoryMessageCapture ==
    << 2, 18, 66, 79, 65, 84, 104, 143, 196, 130, 0, 0, 0, 0, 0, 0,
       17, 156, 0, 1, 0, 41, 0, 35, 1, 4, 1, 3, 24, 88, 91, 72,
       240, 72, 245, 53, 44, 66, 67, 80, 78, 74, 0, 0, 0, 0, 0, 0,
       0, 0, 0, 0, 0, 100, 0, 0, 0, 0, 0, 0, 0, 39, 16 >>

SecurityTradingStatusMessageCapture ==
    << 2, 18, 66, 79, 65, 84, 104, 143, 196, 130, 0, 0, 0, 0, 0, 0,
       16, 185, 0, 1, 0, 18, 0, 12, 3, 4, 1, 3, 24, 88, 91, 72,
       240, 67, 166, 201, 52, 251, 72, 65 >>

TradeReportMessageCapture ==
    << 2, 18, 66, 79, 65, 84, 104, 143, 196, 130, 0, 0, 0, 0, 0, 0,
       91, 86, 0, 1, 0, 40, 0, 34, 10, 4, 1, 3, 24, 88, 98, 107,
       190, 198, 45, 29, 43, 82, 22, 0, 0, 0, 0, 0, 0, 1, 0, 0,
       0, 1, 0, 0, 0, 0, 2, 98, 90, 0, 64, 32, 84, 73 >>

TradingSessionStatusMessageCapture ==
    << 2, 18, 66, 79, 65, 84, 104, 143, 196, 130, 0, 0, 0, 0, 0, 0,
       91, 85, 0, 1, 0, 15, 0, 9, 5, 4, 1, 3, 24, 88, 96, 184,
       104, 63, 19, 12, 49 >>

Captures == { InstrumentDirectoryMessageCapture, SecurityTradingStatusMessageCapture, TradeReportMessageCapture, TradingSessionStatusMessageCapture }

(* Every recorded packet reads, reads whole, and writes back unchanged *)
CapturesRoundTrip ==
    \A bytes \in Captures :
        LET read == DecodePacket(bytes)
        IN  /\ read.ok
            /\ read.rest = << >>
            /\ EncodePacket(read.value) = bytes

(* Every recorded packet is bytes *)
CapturesAreBytes == \A bytes \in Captures : \A i \in 1 .. Len(bytes) : bytes[i] \in Byte

InstrumentDirectoryMessageCaptureHolds ==
    [ headerLength |-> <<18>>,
      sessionId |-> <<66, 79, 65, 84, 104, 143, 196, 130>>,
      sequenceNumber |-> <<0, 0, 0, 0, 0, 0, 17, 156>>,
      sequencedMessages |-> [ tag |-> 2,
                              body |-> [ message |-> << [ sbeMessage |-> [ schemaId |-> <<4>>,
                                                                           version |-> <<1, 3>>,
                                                                           payload |-> [ tag |-> 1,
                                                                                         body |-> [ timestamp |-> <<24, 88, 91, 72, 240, 72, 245, 53>>,
                                                                                                    securityId |-> <<44, 66>>,
                                                                                                    symbol |-> <<67, 80, 78, 74, 0, 0>>,
                                                                                                    symbolSfx |-> <<0, 0, 0, 0, 0, 0>>,
                                                                                                    roundLot |-> <<0, 0, 0, 100>>,
                                                                                                    isTestSymbol |-> <<0>>,
                                                                                                    mpv |-> <<0, 0, 0, 0, 0, 0, 39, 16>> ] ] ] ] >> ] ] ]

SecurityTradingStatusMessageCaptureHolds ==
    [ headerLength |-> <<18>>,
      sessionId |-> <<66, 79, 65, 84, 104, 143, 196, 130>>,
      sequenceNumber |-> <<0, 0, 0, 0, 0, 0, 16, 185>>,
      sequencedMessages |-> [ tag |-> 2,
                              body |-> [ message |-> << [ sbeMessage |-> [ schemaId |-> <<4>>,
                                                                           version |-> <<1, 3>>,
                                                                           payload |-> [ tag |-> 3,
                                                                                         body |-> [ timestamp |-> <<24, 88, 91, 72, 240, 67, 166, 201>>,
                                                                                                    securityId |-> <<52, 251>>,
                                                                                                    securityTradingStatus |-> <<72>>,
                                                                                                    securityTradingStatusReason |-> <<65>> ] ] ] ] >> ] ] ]

TradeReportMessageCaptureHolds ==
    [ headerLength |-> <<18>>,
      sessionId |-> <<66, 79, 65, 84, 104, 143, 196, 130>>,
      sequenceNumber |-> <<0, 0, 0, 0, 0, 0, 91, 86>>,
      sequencedMessages |-> [ tag |-> 2,
                              body |-> [ message |-> << [ sbeMessage |-> [ schemaId |-> <<4>>,
                                                                           version |-> <<1, 3>>,
                                                                           payload |-> [ tag |-> 10,
                                                                                         body |-> [ timestamp |-> <<24, 88, 98, 107, 190, 198, 45, 29>>,
                                                                                                    securityId |-> <<43, 82>>,
                                                                                                    tradeId |-> <<22, 0, 0, 0, 0, 0, 0, 1>>,
                                                                                                    tradeQty |-> <<0, 0, 0, 1>>,
                                                                                                    tradePrice |-> <<0, 0, 0, 0, 2, 98, 90, 0>>,
                                                                                                    saleCondition1 |-> <<64>>,
                                                                                                    saleCondition2 |-> <<32>>,
                                                                                                    saleCondition3 |-> <<84>>,
                                                                                                    saleCondition4 |-> <<73>> ] ] ] ] >> ] ] ]

TradingSessionStatusMessageCaptureHolds ==
    [ headerLength |-> <<18>>,
      sessionId |-> <<66, 79, 65, 84, 104, 143, 196, 130>>,
      sequenceNumber |-> <<0, 0, 0, 0, 0, 0, 91, 85>>,
      sequencedMessages |-> [ tag |-> 2,
                              body |-> [ message |-> << [ sbeMessage |-> [ schemaId |-> <<4>>,
                                                                           version |-> <<1, 3>>,
                                                                           payload |-> [ tag |-> 5,
                                                                                         body |-> [ timestamp |-> <<24, 88, 96, 184, 104, 63, 19, 12>>, tradingSession |-> <<49>> ] ] ] ] >> ] ] ]

(* Every recorded packet holds what the model's parser reads from it, apart from this module *)
CapturesHoldValues ==
    /\ DecodePacket(InstrumentDirectoryMessageCapture).value = InstrumentDirectoryMessageCaptureHolds
    /\ DecodePacket(SecurityTradingStatusMessageCapture).value = SecurityTradingStatusMessageCaptureHolds
    /\ DecodePacket(TradeReportMessageCapture).value = TradeReportMessageCaptureHolds
    /\ DecodePacket(TradingSessionStatusMessageCapture).value = TradingSessionStatusMessageCaptureHolds

=============================================================================

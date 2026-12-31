--------------- MODULE NationalEquities_Trades_v2_6_Captures ---------------
(***************************************************************************)
(* Recorded New York Stock Exchange Trades v2.6 packets, as the bytes they *)
(* were captured as. Each one decodes, consumes the whole packet, encodes  *)
(* back to exactly the bytes it was read from, and holds the values        *)
(* another reader of the same model takes from those bytes.                *)
(***************************************************************************)
EXTENDS NationalEquities_Trades_v2_6

SecurityStatusMessageCapture ==
    << 62, 0, 11, 1, 147, 250, 0, 0, 88, 184, 228, 100, 0, 84, 207, 0,
       46, 0, 34, 0, 88, 184, 228, 100, 0, 186, 206, 0, 68, 39, 0, 0,
       4, 0, 0, 0, 79, 126, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0,
       0, 0, 32, 0, 0, 0, 0, 0, 0, 0, 0, 126, 79, 0 >>

TradeMessageCapture ==
    << 52, 0, 11, 1, 226, 38, 1, 0, 88, 184, 228, 100, 0, 217, 89, 5,
       36, 0, 220, 0, 88, 184, 228, 100, 0, 59, 89, 5, 34, 152, 0, 0,
       5, 0, 0, 0, 137, 3, 0, 0, 176, 155, 105, 4, 13, 0, 0, 0,
       64, 70, 32, 73 >>

Captures == { SecurityStatusMessageCapture, TradeMessageCapture }

(* Every recorded packet reads, reads whole, and writes back unchanged *)
CapturesRoundTrip ==
    \A bytes \in Captures :
        LET read == DecodePacket(bytes)
        IN  /\ read.ok
            /\ read.rest = << >>
            /\ EncodePacket(read.value) = bytes

(* Every recorded packet is bytes *)
CapturesAreBytes == \A bytes \in Captures : \A i \in 1 .. Len(bytes) : bytes[i] \in Byte

(* The model's parser reads no value from these, which are held to the bytes that lie there: Reserved 4 *)

SecurityStatusMessageCaptureHolds ==
    [ pktSize |-> <<62, 0>>,
      deliveryFlag |-> 11,
      seqNum |-> <<147, 250, 0, 0>>,
      sendTime |-> [ seconds |-> <<88, 184, 228, 100>>, nanoseconds |-> <<0, 84, 207, 0>> ],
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

TradeMessageCaptureHolds ==
    [ pktSize |-> <<52, 0>>,
      deliveryFlag |-> 11,
      seqNum |-> <<226, 38, 1, 0>>,
      sendTime |-> [ seconds |-> <<88, 184, 228, 100>>, nanoseconds |-> <<0, 217, 89, 5>> ],
      message |-> << [ payload |-> [ tag |-> 220,
                                     body |-> [ sourceTime |-> <<88, 184, 228, 100>>,
                                                sourceTimeNs |-> <<0, 59, 89, 5>>,
                                                symbolIndex |-> <<34, 152, 0, 0>>,
                                                symbolSeqNum |-> <<5, 0, 0, 0>>,
                                                tradeId |-> <<137, 3, 0, 0>>,
                                                price |-> <<176, 155, 105, 4>>,
                                                volume |-> <<13, 0, 0, 0>>,
                                                tradeCond1 |-> <<64>>,
                                                tradeCond2 |-> <<70>>,
                                                tradeCond3 |-> <<32>>,
                                                tradeCond4 |-> <<73>> ] ] ] >> ]

(* Every recorded packet holds what the model's parser reads from it, apart from this module *)
CapturesHoldValues ==
    /\ DecodePacket(SecurityStatusMessageCapture).value = SecurityStatusMessageCaptureHolds
    /\ DecodePacket(TradeMessageCapture).value = TradeMessageCaptureHolds

=============================================================================

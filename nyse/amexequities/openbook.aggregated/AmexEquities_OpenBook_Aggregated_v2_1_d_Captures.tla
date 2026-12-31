--------- MODULE AmexEquities_OpenBook_Aggregated_v2_1_d_Captures ----------
(***************************************************************************)
(* Recorded New York Stock Exchange Open Book Aggregated v2.1.d packets,   *)
(* as the bytes they were captured as. Each one decodes, consumes the      *)
(* whole packet, encodes back to exactly the bytes it was read from, and   *)
(* holds the values another reader of the same model takes from those      *)
(* bytes.                                                                  *)
(***************************************************************************)
EXTENDS AmexEquities_OpenBook_Aggregated_v2_1_d

OrderbookDeltaUpdateMessageCapture ==
    << 40, 0, 11, 1, 46, 3, 0, 0, 176, 104, 66, 89, 3, 53, 157, 1,
       24, 0, 111, 0, 176, 104, 66, 89, 50, 226, 152, 1, 185, 17, 0, 0,
       0, 0, 0, 0, 69, 0, 0, 0 >>

OrderbookSnapshotMessageCapture ==
    << 98, 0, 11, 2, 10, 0, 0, 0, 242, 12, 66, 89, 38, 83, 46, 56,
       44, 0, 3, 0, 206, 222, 0, 0, 65, 84, 69, 83, 84, 32, 76, 0,
       0, 0, 0, 0, 9, 0, 56, 65, 6, 84, 100, 0, 48, 81, 125, 1,
       0, 0, 0, 0, 0, 78, 100, 0, 1, 0, 0, 0, 38, 0, 110, 0,
       242, 12, 66, 89, 8, 234, 43, 56, 206, 222, 0, 0, 0, 0, 0, 0,
       65, 84, 69, 83, 84, 32, 76, 0, 0, 0, 0, 6, 80, 0, 0, 100,
       0, 0 >>

SequenceNumberResetMessageCapture ==
    << 30, 0, 12, 1, 1, 0, 0, 0, 156, 12, 66, 89, 41, 28, 143, 52,
       14, 0, 1, 0, 81, 12, 66, 89, 39, 14, 49, 53, 50, 1 >>

SymbolIndexMappingMessageCapture ==
    << 98, 0, 11, 2, 10, 0, 0, 0, 242, 12, 66, 89, 38, 83, 46, 56,
       44, 0, 3, 0, 206, 222, 0, 0, 65, 84, 69, 83, 84, 32, 76, 0,
       0, 0, 0, 0, 9, 0, 56, 65, 6, 84, 100, 0, 48, 81, 125, 1,
       0, 0, 0, 0, 0, 78, 100, 0, 1, 0, 0, 0, 38, 0, 110, 0,
       242, 12, 66, 89, 8, 234, 43, 56, 206, 222, 0, 0, 0, 0, 0, 0,
       65, 84, 69, 83, 84, 32, 76, 0, 0, 0, 0, 6, 80, 0, 0, 100,
       0, 0 >>

Captures == { OrderbookDeltaUpdateMessageCapture, OrderbookSnapshotMessageCapture, SequenceNumberResetMessageCapture, SymbolIndexMappingMessageCapture }

(* Every recorded packet reads, reads whole, and writes back unchanged *)
CapturesRoundTrip ==
    \A bytes \in Captures :
        LET read == DecodePacket(bytes)
        IN  /\ read.ok
            /\ read.rest = << >>
            /\ EncodePacket(read.value) = bytes

(* Every recorded packet is bytes *)
CapturesAreBytes == \A bytes \in Captures : \A i \in 1 .. Len(bytes) : bytes[i] \in Byte

(* The model's parser reads no value from these, which are held to the bytes that lie there: Reserved 1, Reserved 2 *)

OrderbookDeltaUpdateMessageCaptureHolds ==
    [ packetSize |-> <<40, 0>>,
      deliveryFlag |-> <<11>>,
      sequenceNumber |-> <<46, 3, 0, 0>>,
      sendTime |-> [ seconds |-> <<176, 104, 66, 89>>, nanoseconds |-> <<3, 53, 157, 1>> ],
      message |-> << [ payload |-> [ tag |-> 111,
                                     body |-> [ sourceTime |-> <<176, 104, 66, 89>>,
                                                sourceTimeNs |-> <<50, 226, 152, 1>>,
                                                symbolIndex |-> <<185, 17, 0, 0>>,
                                                ultraLastSeqNum |-> <<0, 0, 0, 0>>,
                                                tradingStatus |-> <<69>>,
                                                remainingCount |-> <<0, 0>>,
                                                deltaPricePoint |-> << >> ] ] ] >> ]

OrderbookSnapshotMessageCaptureHolds ==
    [ packetSize |-> <<98, 0>>,
      deliveryFlag |-> <<11>>,
      sequenceNumber |-> <<10, 0, 0, 0>>,
      sendTime |-> [ seconds |-> <<242, 12, 66, 89>>, nanoseconds |-> <<38, 83, 46, 56>> ],
      message |-> << [ payload |-> [ tag |-> 3,
                                     body |-> [ symbolIndex |-> <<206, 222, 0, 0>>,
                                                symbol |-> <<65, 84, 69, 83, 84, 32, 76, 0, 0, 0, 0>>,
                                                reserved1 |-> <<0>>,
                                                marketId |-> <<9, 0>>,
                                                systemId |-> <<56>>,
                                                exchangeCode |-> <<65>>,
                                                priceScaleCode |-> <<6>>,
                                                securityType |-> <<84>>,
                                                lotSize |-> <<100, 0>>,
                                                prevClosePrice |-> <<48, 81, 125, 1>>,
                                                prevCloseVolume |-> <<0, 0, 0, 0>>,
                                                priceResolution |-> <<0>>,
                                                roundLot |-> <<78>>,
                                                mpv |-> <<100, 0>>,
                                                unitOfTrade |-> <<1, 0>>,
                                                reserved2 |-> <<0, 0>> ] ] ],
                     [ payload |-> [ tag |-> 110,
                                     body |-> [ sourceTime |-> <<242, 12, 66, 89>>,
                                                sourceTimeNs |-> <<8, 234, 43, 56>>,
                                                symbolIndex |-> <<206, 222, 0, 0>>,
                                                ultraLastSeqNum |-> <<0, 0, 0, 0>>,
                                                symbol |-> <<65, 84, 69, 83, 84, 32, 76, 0, 0, 0, 0>>,
                                                priceScaleCode |-> <<6>>,
                                                tradingStatus |-> <<80>>,
                                                remainingCount |-> <<0, 0>>,
                                                mpv |-> <<100, 0>>,
                                                snapshotPricePoint |-> << >> ] ] ] >> ]

SequenceNumberResetMessageCaptureHolds ==
    [ packetSize |-> <<30, 0>>,
      deliveryFlag |-> <<12>>,
      sequenceNumber |-> <<1, 0, 0, 0>>,
      sendTime |-> [ seconds |-> <<156, 12, 66, 89>>, nanoseconds |-> <<41, 28, 143, 52>> ],
      message |-> << [ payload |-> [ tag |-> 1,
                                     body |-> [ sourceTime |-> <<81, 12, 66, 89>>,
                                                sourceTimeNs |-> <<39, 14, 49, 53>>,
                                                productId |-> <<50>>,
                                                channelId |-> <<1>> ] ] ] >> ]

SymbolIndexMappingMessageCaptureHolds ==
    [ packetSize |-> <<98, 0>>,
      deliveryFlag |-> <<11>>,
      sequenceNumber |-> <<10, 0, 0, 0>>,
      sendTime |-> [ seconds |-> <<242, 12, 66, 89>>, nanoseconds |-> <<38, 83, 46, 56>> ],
      message |-> << [ payload |-> [ tag |-> 3,
                                     body |-> [ symbolIndex |-> <<206, 222, 0, 0>>,
                                                symbol |-> <<65, 84, 69, 83, 84, 32, 76, 0, 0, 0, 0>>,
                                                reserved1 |-> <<0>>,
                                                marketId |-> <<9, 0>>,
                                                systemId |-> <<56>>,
                                                exchangeCode |-> <<65>>,
                                                priceScaleCode |-> <<6>>,
                                                securityType |-> <<84>>,
                                                lotSize |-> <<100, 0>>,
                                                prevClosePrice |-> <<48, 81, 125, 1>>,
                                                prevCloseVolume |-> <<0, 0, 0, 0>>,
                                                priceResolution |-> <<0>>,
                                                roundLot |-> <<78>>,
                                                mpv |-> <<100, 0>>,
                                                unitOfTrade |-> <<1, 0>>,
                                                reserved2 |-> <<0, 0>> ] ] ],
                     [ payload |-> [ tag |-> 110,
                                     body |-> [ sourceTime |-> <<242, 12, 66, 89>>,
                                                sourceTimeNs |-> <<8, 234, 43, 56>>,
                                                symbolIndex |-> <<206, 222, 0, 0>>,
                                                ultraLastSeqNum |-> <<0, 0, 0, 0>>,
                                                symbol |-> <<65, 84, 69, 83, 84, 32, 76, 0, 0, 0, 0>>,
                                                priceScaleCode |-> <<6>>,
                                                tradingStatus |-> <<80>>,
                                                remainingCount |-> <<0, 0>>,
                                                mpv |-> <<100, 0>>,
                                                snapshotPricePoint |-> << >> ] ] ] >> ]

(* Every recorded packet holds what the model's parser reads from it, apart from this module *)
CapturesHoldValues ==
    /\ DecodePacket(OrderbookDeltaUpdateMessageCapture).value = OrderbookDeltaUpdateMessageCaptureHolds
    /\ DecodePacket(OrderbookSnapshotMessageCapture).value = OrderbookSnapshotMessageCaptureHolds
    /\ DecodePacket(SequenceNumberResetMessageCapture).value = SequenceNumberResetMessageCaptureHolds
    /\ DecodePacket(SymbolIndexMappingMessageCapture).value = SymbolIndexMappingMessageCaptureHolds

=============================================================================

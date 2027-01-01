--------------- MODULE NyseEquities_DepthFeed_v1_1_Captures ----------------
(***************************************************************************)
(* Recorded New York Stock Exchange Depth Feed v1.1 packets, as the bytes  *)
(* they were captured as. Each one decodes, consumes the whole packet,     *)
(* encodes back to exactly the bytes it was read from, and holds the       *)
(* values another reader of the same model takes from those bytes.         *)
(***************************************************************************)
EXTENDS NyseEquities_DepthFeed_v1_1

DeltaMessageCapture ==
    << 51, 0, 11, 1, 27, 149, 3, 0, 225, 31, 33, 102, 225, 211, 90, 16,
       35, 0, 115, 0, 223, 31, 33, 102, 53, 72, 24, 57, 28, 27, 0, 0,
       226, 3, 0, 0, 1, 112, 205, 243, 10, 83, 1, 11, 0, 7, 0, 188,
       2, 0, 0 >>

ImbalanceMessageCapture ==
    << 89, 0, 11, 1, 239, 148, 3, 0, 224, 31, 33, 102, 115, 105, 30, 3,
       73, 0, 105, 0, 224, 31, 33, 102, 188, 71, 29, 3, 71, 65, 0, 0,
       212, 1, 0, 0, 48, 11, 202, 4, 0, 0, 0, 0, 0, 0, 0, 0,
       0, 0, 0, 0, 162, 3, 77, 32, 0, 0, 0, 0, 0, 0, 0, 0,
       0, 0, 0, 0, 0, 0, 0, 0, 64, 209, 238, 4, 32, 69, 165, 4,
       0, 0, 0, 0, 0, 0, 0, 32, 32 >>

SecurityStatusMessageCapture ==
    << 62, 0, 11, 1, 173, 160, 3, 0, 88, 32, 33, 102, 110, 10, 70, 0,
       46, 0, 34, 0, 88, 32, 33, 102, 17, 123, 68, 0, 174, 6, 0, 0,
       25, 0, 0, 0, 79, 80, 10, 0, 0, 0, 0, 0, 0, 0, 0, 0,
       0, 0, 32, 0, 0, 0, 0, 0, 0, 0, 0, 126, 79, 0 >>

Captures == { DeltaMessageCapture, ImbalanceMessageCapture, SecurityStatusMessageCapture }

(* Every recorded packet reads, reads whole, and writes back unchanged *)
CapturesRoundTrip ==
    \A bytes \in Captures :
        LET read == DecodePacket(bytes)
        IN  /\ read.ok
            /\ read.rest = << >>
            /\ EncodePacket(read.value) = bytes

(* Every recorded packet is bytes *)
CapturesAreBytes == \A bytes \in Captures : \A i \in 1 .. Len(bytes) : bytes[i] \in Byte

(* The model's parser reads no value from these, which are held to the bytes that lie there: Reserved 2 *)

DeltaMessageCaptureHolds ==
    [ pktSize |-> <<51, 0>>,
      deliveryFlag |-> 11,
      seqNum |-> <<27, 149, 3, 0>>,
      sendTime |-> [ seconds |-> <<225, 31, 33, 102>>, nanoseconds |-> <<225, 211, 90, 16>> ],
      message |-> << [ payload |-> [ tag |-> 115,
                                     body |-> [ sourceTime |-> <<223, 31, 33, 102>>,
                                                sourceTimeNs |-> <<53, 72, 24, 57>>,
                                                symbolIndex |-> <<28, 27, 0, 0>>,
                                                symbolSeqNum |-> <<226, 3, 0, 0>>,
                                                pricePoint |-> << [ price |-> <<112, 205, 243, 10>>,
                                                                    side |-> <<83>>,
                                                                    participant |-> << [ marketId |-> <<11, 0>>, numberOfOrders |-> <<7, 0>>, volume |-> <<188, 2, 0, 0>> ] >> ] >> ] ] ] >> ]

ImbalanceMessageCaptureHolds ==
    [ pktSize |-> <<89, 0>>,
      deliveryFlag |-> 11,
      seqNum |-> <<239, 148, 3, 0>>,
      sendTime |-> [ seconds |-> <<224, 31, 33, 102>>, nanoseconds |-> <<115, 105, 30, 3>> ],
      message |-> << [ payload |-> [ tag |-> 105,
                                     body |-> [ sourceTime |-> <<224, 31, 33, 102>>,
                                                sourceTimeNs |-> <<188, 71, 29, 3>>,
                                                symbolIndex |-> <<71, 65, 0, 0>>,
                                                symbolSeqNum |-> <<212, 1, 0, 0>>,
                                                referencePrice |-> <<48, 11, 202, 4>>,
                                                pairedQty |-> <<0, 0, 0, 0>>,
                                                totalImbalanceQty |-> <<0, 0, 0, 0>>,
                                                marketImbalanceQty |-> <<0, 0, 0, 0>>,
                                                auctionTime |-> <<162, 3>>,
                                                auctionType |-> <<77>>,
                                                imbalanceSide |-> <<32>>,
                                                continuousBookClearingPrice |-> <<0, 0, 0, 0>>,
                                                auctionInterestClearingPrice |-> <<0, 0, 0, 0>>,
                                                ssrFilingPrice |-> <<0, 0, 0, 0>>,
                                                indicativeMatchPrice |-> <<0, 0, 0, 0>>,
                                                upperCollar |-> <<64, 209, 238, 4>>,
                                                lowerCollar |-> <<32, 69, 165, 4>>,
                                                auctionStatus |-> <<0>>,
                                                freezeStatus |-> <<0>>,
                                                numExtensions |-> <<0>>,
                                                unpairedQty |-> <<0, 0, 0, 0>>,
                                                unpairedSide |-> <<32>>,
                                                significantImbalance |-> <<32>> ] ] ] >> ]

SecurityStatusMessageCaptureHolds ==
    [ pktSize |-> <<62, 0>>,
      deliveryFlag |-> 11,
      seqNum |-> <<173, 160, 3, 0>>,
      sendTime |-> [ seconds |-> <<88, 32, 33, 102>>, nanoseconds |-> <<110, 10, 70, 0>> ],
      message |-> << [ payload |-> [ tag |-> 34,
                                     body |-> [ sourceTime |-> <<88, 32, 33, 102>>,
                                                sourceTimeNs |-> <<17, 123, 68, 0>>,
                                                symbolIndex |-> <<174, 6, 0, 0>>,
                                                symbolSeqNum |-> <<25, 0, 0, 0>>,
                                                securityStatus |-> <<79>>,
                                                haltCondition |-> <<80>>,
                                                marketId |-> <<10, 0>>,
                                                reserved2 |-> <<0, 0>>,
                                                price1 |-> <<0, 0, 0, 0>>,
                                                price2 |-> <<0, 0, 0, 0>>,
                                                ssrTriggeringExchangeId |-> <<32>>,
                                                ssrTriggeringVolume |-> <<0, 0, 0, 0>>,
                                                time |-> <<0, 0, 0, 0>>,
                                                ssrState |-> <<126>>,
                                                marketState |-> <<79>>,
                                                sessionState |-> <<0>> ] ] ] >> ]

(* Every recorded packet holds what the model's parser reads from it, apart from this module *)
CapturesHoldValues ==
    /\ DecodePacket(DeltaMessageCapture).value = DeltaMessageCaptureHolds
    /\ DecodePacket(ImbalanceMessageCapture).value = ImbalanceMessageCaptureHolds
    /\ DecodePacket(SecurityStatusMessageCapture).value = SecurityStatusMessageCaptureHolds

=============================================================================

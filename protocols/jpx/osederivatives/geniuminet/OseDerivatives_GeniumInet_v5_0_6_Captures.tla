------------- MODULE OseDerivatives_GeniumInet_v5_0_6_Captures -------------
(***************************************************************************)
(* Recorded Japan Exchange Group Genium Inet v5.0.6 packets, as the bytes  *)
(* they were captured as. Each one decodes, consumes the whole packet,     *)
(* encodes back to exactly the bytes it was read from, and holds the       *)
(* values another reader of the same model takes from those bytes.         *)
(***************************************************************************)
EXTENDS OseDerivatives_GeniumInet_v5_0_6

AddOrderNoMpidCapture ==
    << 74, 80, 50, 57, 55, 56, 55, 54, 57, 49, 0, 0, 0, 0, 0, 226,
       44, 34, 0, 1, 0, 37, 65, 0, 45, 122, 253, 113, 161, 138, 195, 2,
       183, 111, 160, 0, 3, 0, 116, 83, 0, 0, 0, 5, 0, 0, 0, 0,
       0, 0, 0, 7, 39, 96, 184, 16, 0, 0, 2 >>

EquilibriumPriceUpdateCapture ==
    << 74, 80, 50, 57, 55, 56, 55, 54, 57, 49, 0, 0, 0, 0, 2, 87,
       216, 3, 0, 1, 0, 53, 90, 3, 195, 216, 179, 5, 164, 0, 101, 0,
       0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 128,
       0, 0, 0, 0, 169, 95, 96, 0, 182, 87, 176, 0, 0, 0, 0, 0,
       0, 0, 20, 0, 0, 0, 0, 0, 0, 0, 1 >>

OrderBookStateMessageCapture ==
    << 74, 80, 50, 57, 55, 56, 55, 54, 57, 49, 0, 0, 0, 0, 2, 87,
       224, 206, 0, 1, 0, 29, 79, 6, 150, 145, 242, 5, 164, 0, 101, 68,
       67, 66, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32,
       32, 32, 32 >>

OrderDeleteMessageCapture ==
    << 74, 80, 50, 57, 55, 56, 55, 54, 57, 49, 0, 0, 0, 0, 0, 226,
       44, 35, 0, 1, 0, 18, 68, 0, 45, 143, 9, 113, 161, 138, 195, 2,
       183, 111, 153, 0, 3, 0, 116, 83 >>

OrderExecutedMessageCapture ==
    << 74, 80, 50, 57, 55, 56, 55, 54, 57, 49, 0, 0, 0, 0, 0, 226,
       44, 117, 0, 1, 0, 52, 69, 3, 208, 64, 41, 113, 161, 138, 195, 2,
       183, 112, 1, 0, 3, 0, 116, 83, 0, 0, 0, 0, 0, 0, 0, 1,
       1, 34, 229, 3, 0, 4, 20, 96, 0, 0, 0, 0, 32, 32, 32, 32,
       32, 32, 32, 32, 32, 32, 32, 32, 32, 32 >>

OrderExecutedWithPriceMessageCapture ==
    << 74, 80, 50, 57, 55, 56, 55, 54, 57, 49, 0, 0, 0, 0, 2, 91,
       210, 223, 0, 5, 0, 53, 90, 0, 117, 7, 180, 5, 63, 0, 101, 0,
       0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 128,
       0, 0, 0, 128, 0, 0, 0, 128, 0, 0, 0, 0, 0, 0, 0, 0,
       0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 29, 79, 0, 117,
       7, 180, 5, 63, 0, 101, 78, 95, 90, 65, 82, 65, 66, 65, 32, 32,
       32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 0, 58, 67, 0, 117, 7,
       180, 113, 161, 138, 193, 3, 196, 170, 117, 5, 63, 0, 101, 66, 0, 0,
       0, 0, 0, 0, 0, 1, 1, 34, 229, 1, 0, 0, 65, 11, 0, 0,
       0, 0, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32,
       0, 79, 88, 128, 89, 89, 0, 58, 67, 0, 117, 7, 180, 113, 161, 138,
       193, 3, 195, 139, 62, 5, 63, 0, 101, 83, 0, 0, 0, 0, 0, 0,
       0, 1, 1, 34, 229, 1, 0, 0, 65, 11, 0, 0, 0, 0, 32, 32,
       32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 0, 79, 88, 128,
       89, 78, 0, 18, 68, 0, 117, 7, 180, 113, 161, 138, 193, 3, 196, 170,
       118, 5, 63, 0, 101, 66 >>

SecondsMessageCapture ==
    << 74, 80, 50, 57, 55, 56, 55, 54, 57, 49, 0, 0, 0, 0, 0, 168,
       17, 199, 0, 2, 0, 5, 84, 106, 136, 82, 216, 0, 18, 68, 0, 53,
       169, 249, 113, 161, 138, 194, 3, 148, 154, 98, 2, 238, 0, 101, 83 >>

Captures == { AddOrderNoMpidCapture, EquilibriumPriceUpdateCapture, OrderBookStateMessageCapture, OrderDeleteMessageCapture, OrderExecutedMessageCapture, OrderExecutedWithPriceMessageCapture, SecondsMessageCapture }

(* Every recorded packet reads, reads whole, and writes back unchanged *)
CapturesRoundTrip ==
    \A bytes \in Captures :
        LET read == DecodePacket(bytes)
        IN  /\ read.ok
            /\ read.rest = << >>
            /\ EncodePacket(read.value) = bytes

(* Every recorded packet is bytes *)
CapturesAreBytes == \A bytes \in Captures : \A i \in 1 .. Len(bytes) : bytes[i] \in Byte

(* The model's parser reads no value from these, which are held to the bytes that lie there: Reserved 24 *)

AddOrderNoMpidCaptureHolds ==
    [ session |-> <<74, 80, 50, 57, 55, 56, 55, 54, 57, 49>>,
      sequenceNumber |-> <<0, 0, 0, 0, 0, 226, 44, 34>>,
      message |-> << [ payload |-> [ tag |-> 65,
                                     body |-> [ nanoseconds |-> <<0, 45, 122, 253>>,
                                                orderId |-> <<113, 161, 138, 195, 2, 183, 111, 160>>,
                                                orderBookId |-> <<0, 3, 0, 116>>,
                                                side |-> <<83>>,
                                                orderBookPosition |-> <<0, 0, 0, 5>>,
                                                quantity |-> <<0, 0, 0, 0, 0, 0, 0, 7>>,
                                                price |-> <<39, 96, 184, 16>>,
                                                orderAttributes |-> <<0, 0>>,
                                                lotType |-> <<2>> ] ] ] >> ]

EquilibriumPriceUpdateCaptureHolds ==
    [ session |-> <<74, 80, 50, 57, 55, 56, 55, 54, 57, 49>>,
      sequenceNumber |-> <<0, 0, 0, 0, 2, 87, 216, 3>>,
      message |-> << [ payload |-> [ tag |-> 90,
                                     body |-> [ nanoseconds |-> <<3, 195, 216, 179>>,
                                                orderBookId |-> <<5, 164, 0, 101>>,
                                                availableBidQuantityAtEquilibriumPrice |-> <<0, 0, 0, 0, 0, 0, 0, 0>>,
                                                availableAskQuantityAtEquilibriumPrice |-> <<0, 0, 0, 0, 0, 0, 0, 0>>,
                                                equilibriumPrice |-> <<128, 0, 0, 0>>,
                                                reserved24 |-> <<0, 169, 95, 96, 0, 182, 87, 176, 0, 0, 0, 0, 0, 0, 0, 20, 0, 0, 0, 0, 0, 0, 0, 1>> ] ] ] >> ]

OrderBookStateMessageCaptureHolds ==
    [ session |-> <<74, 80, 50, 57, 55, 56, 55, 54, 57, 49>>,
      sequenceNumber |-> <<0, 0, 0, 0, 2, 87, 224, 206>>,
      message |-> << [ payload |-> [ tag |-> 79,
                                     body |-> [ nanoseconds |-> <<6, 150, 145, 242>>,
                                                orderBookId |-> <<5, 164, 0, 101>>,
                                                stateName |-> <<68, 67, 66, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32>> ] ] ] >> ]

OrderDeleteMessageCaptureHolds ==
    [ session |-> <<74, 80, 50, 57, 55, 56, 55, 54, 57, 49>>,
      sequenceNumber |-> <<0, 0, 0, 0, 0, 226, 44, 35>>,
      message |-> << [ payload |-> [ tag |-> 68,
                                     body |-> [ nanoseconds |-> <<0, 45, 143, 9>>,
                                                orderId |-> <<113, 161, 138, 195, 2, 183, 111, 153>>,
                                                orderBookId |-> <<0, 3, 0, 116>>,
                                                side |-> <<83>> ] ] ] >> ]

OrderExecutedMessageCaptureHolds ==
    [ session |-> <<74, 80, 50, 57, 55, 56, 55, 54, 57, 49>>,
      sequenceNumber |-> <<0, 0, 0, 0, 0, 226, 44, 117>>,
      message |-> << [ payload |-> [ tag |-> 69,
                                     body |-> [ nanoseconds |-> <<3, 208, 64, 41>>,
                                                orderId |-> <<113, 161, 138, 195, 2, 183, 112, 1>>,
                                                orderBookId |-> <<0, 3, 0, 116>>,
                                                side |-> <<83>>,
                                                executedQuantity |-> <<0, 0, 0, 0, 0, 0, 0, 1>>,
                                                matchId |-> <<1, 34, 229, 3, 0, 4, 20, 96>>,
                                                comboGroupId |-> <<0, 0, 0, 0>>,
                                                participantIdOwner |-> <<32, 32, 32, 32, 32, 32, 32>>,
                                                participantIdCounterparty |-> <<32, 32, 32, 32, 32, 32, 32>> ] ] ] >> ]

OrderExecutedWithPriceMessageCaptureHolds ==
    [ session |-> <<74, 80, 50, 57, 55, 56, 55, 54, 57, 49>>,
      sequenceNumber |-> <<0, 0, 0, 0, 2, 91, 210, 223>>,
      message |-> << [ payload |-> [ tag |-> 90,
                                     body |-> [ nanoseconds |-> <<0, 117, 7, 180>>,
                                                orderBookId |-> <<5, 63, 0, 101>>,
                                                availableBidQuantityAtEquilibriumPrice |-> <<0, 0, 0, 0, 0, 0, 0, 0>>,
                                                availableAskQuantityAtEquilibriumPrice |-> <<0, 0, 0, 0, 0, 0, 0, 0>>,
                                                equilibriumPrice |-> <<128, 0, 0, 0>>,
                                                reserved24 |-> <<128, 0, 0, 0, 128, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0>> ] ] ],
                     [ payload |-> [ tag |-> 79,
                                     body |-> [ nanoseconds |-> <<0, 117, 7, 180>>,
                                                orderBookId |-> <<5, 63, 0, 101>>,
                                                stateName |-> <<78, 95, 90, 65, 82, 65, 66, 65, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32>> ] ] ],
                     [ payload |-> [ tag |-> 67,
                                     body |-> [ nanoseconds |-> <<0, 117, 7, 180>>,
                                                orderId |-> <<113, 161, 138, 193, 3, 196, 170, 117>>,
                                                orderBookId |-> <<5, 63, 0, 101>>,
                                                side |-> <<66>>,
                                                executedQuantity |-> <<0, 0, 0, 0, 0, 0, 0, 1>>,
                                                matchId |-> <<1, 34, 229, 1, 0, 0, 65, 11>>,
                                                comboGroupId |-> <<0, 0, 0, 0>>,
                                                ownerParticipantId |-> <<32, 32, 32, 32, 32, 32, 32>>,
                                                counterpartyParticipantId |-> <<32, 32, 32, 32, 32, 32, 32>>,
                                                tradePrice |-> <<0, 79, 88, 128>>,
                                                occurredAtCross |-> <<89>>,
                                                printable |-> <<89>> ] ] ],
                     [ payload |-> [ tag |-> 67,
                                     body |-> [ nanoseconds |-> <<0, 117, 7, 180>>,
                                                orderId |-> <<113, 161, 138, 193, 3, 195, 139, 62>>,
                                                orderBookId |-> <<5, 63, 0, 101>>,
                                                side |-> <<83>>,
                                                executedQuantity |-> <<0, 0, 0, 0, 0, 0, 0, 1>>,
                                                matchId |-> <<1, 34, 229, 1, 0, 0, 65, 11>>,
                                                comboGroupId |-> <<0, 0, 0, 0>>,
                                                ownerParticipantId |-> <<32, 32, 32, 32, 32, 32, 32>>,
                                                counterpartyParticipantId |-> <<32, 32, 32, 32, 32, 32, 32>>,
                                                tradePrice |-> <<0, 79, 88, 128>>,
                                                occurredAtCross |-> <<89>>,
                                                printable |-> <<78>> ] ] ],
                     [ payload |-> [ tag |-> 68,
                                     body |-> [ nanoseconds |-> <<0, 117, 7, 180>>,
                                                orderId |-> <<113, 161, 138, 193, 3, 196, 170, 118>>,
                                                orderBookId |-> <<5, 63, 0, 101>>,
                                                side |-> <<66>> ] ] ] >> ]

SecondsMessageCaptureHolds ==
    [ session |-> <<74, 80, 50, 57, 55, 56, 55, 54, 57, 49>>,
      sequenceNumber |-> <<0, 0, 0, 0, 0, 168, 17, 199>>,
      message |-> << [ payload |-> [ tag |-> 84, body |-> [ seconds |-> <<106, 136, 82, 216>> ] ] ],
                     [ payload |-> [ tag |-> 68,
                                     body |-> [ nanoseconds |-> <<0, 53, 169, 249>>,
                                                orderId |-> <<113, 161, 138, 194, 3, 148, 154, 98>>,
                                                orderBookId |-> <<2, 238, 0, 101>>,
                                                side |-> <<83>> ] ] ] >> ]

(* Every recorded packet holds what the model's parser reads from it, apart from this module *)
CapturesHoldValues ==
    /\ DecodePacket(AddOrderNoMpidCapture).value = AddOrderNoMpidCaptureHolds
    /\ DecodePacket(EquilibriumPriceUpdateCapture).value = EquilibriumPriceUpdateCaptureHolds
    /\ DecodePacket(OrderBookStateMessageCapture).value = OrderBookStateMessageCaptureHolds
    /\ DecodePacket(OrderDeleteMessageCapture).value = OrderDeleteMessageCaptureHolds
    /\ DecodePacket(OrderExecutedMessageCapture).value = OrderExecutedMessageCaptureHolds
    /\ DecodePacket(OrderExecutedWithPriceMessageCapture).value = OrderExecutedWithPriceMessageCaptureHolds
    /\ DecodePacket(SecondsMessageCapture).value = SecondsMessageCaptureHolds

=============================================================================

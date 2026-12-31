------------ MODULE AmexEquities_IntegratedFeed_v2_5_g_Captures ------------
(***************************************************************************)
(* Recorded New York Stock Exchange Integrated Feed v2.5.g packets, as the *)
(* bytes they were captured as. Each one decodes, consumes the whole       *)
(* packet, encodes back to exactly the bytes it was read from, and holds   *)
(* the values another reader of the same model takes from those bytes.     *)
(***************************************************************************)
EXTENDS AmexEquities_IntegratedFeed_v2_5_g

AddOrderMessageCapture ==
    << 55, 0, 11, 1, 131, 207, 0, 0, 87, 184, 228, 100, 203, 18, 153, 59,
       39, 0, 100, 0, 161, 241, 152, 59, 226, 3, 0, 0, 21, 0, 0, 0,
       42, 48, 1, 0, 0, 9, 56, 0, 176, 104, 176, 4, 32, 3, 0, 0,
       66, 32, 32, 32, 32, 32, 0 >>

CrossTradeMessageCapture ==
    << 78, 0, 11, 2, 48, 83, 2, 0, 88, 184, 228, 100, 249, 35, 152, 1,
       29, 0, 111, 0, 252, 195, 150, 1, 56, 61, 0, 0, 28, 0, 0, 0,
       107, 152, 0, 0, 192, 168, 50, 0, 1, 0, 0, 0, 79, 33, 0, 110,
       0, 252, 195, 150, 1, 56, 61, 0, 0, 29, 0, 0, 0, 95, 2, 0,
       0, 192, 168, 50, 0, 1, 0, 0, 0, 0, 64, 79, 32, 73 >>

DeleteOrderMessageCapture ==
    << 41, 0, 11, 1, 149, 81, 2, 0, 88, 184, 228, 100, 86, 167, 3, 0,
       25, 0, 102, 0, 123, 128, 3, 0, 215, 253, 0, 0, 20, 0, 0, 0,
       204, 172, 2, 0, 0, 9, 52, 0, 0 >>

ModifyOrderMessageCapture ==
    << 51, 0, 11, 1, 61, 208, 0, 0, 88, 184, 228, 100, 64, 141, 178, 0,
       35, 0, 101, 0, 212, 43, 178, 0, 139, 25, 1, 0, 0, 3, 0, 0,
       66, 122, 1, 0, 0, 9, 56, 0, 16, 20, 149, 0, 12, 23, 0, 0,
       0, 83, 0 >>

NonDisplayedTradeMessageCapture ==
    << 49, 0, 11, 1, 237, 210, 1, 0, 88, 184, 228, 100, 207, 25, 35, 0,
       33, 0, 110, 0, 184, 83, 34, 0, 90, 59, 0, 0, 50, 0, 0, 0,
       218, 10, 0, 0, 72, 77, 6, 0, 152, 0, 0, 0, 0, 64, 79, 32,
       32 >>

OrderExecutionMessageCapture ==
    << 58, 0, 11, 1, 159, 151, 1, 0, 88, 184, 228, 100, 8, 70, 10, 2,
       42, 0, 103, 0, 113, 202, 9, 2, 226, 67, 0, 0, 71, 2, 0, 0,
       85, 56, 2, 0, 0, 9, 53, 0, 150, 20, 0, 0, 84, 44, 7, 0,
       30, 1, 0, 0, 1, 0, 64, 32, 32, 32 >>

ReplaceOrderMessageCapture ==
    << 58, 0, 11, 1, 91, 142, 1, 0, 88, 184, 228, 100, 221, 89, 12, 0,
       42, 0, 104, 0, 100, 43, 12, 0, 242, 27, 0, 0, 14, 0, 0, 0,
       173, 35, 2, 0, 0, 9, 53, 0, 227, 35, 2, 0, 0, 9, 53, 0,
       176, 195, 146, 3, 100, 0, 0, 0, 66, 0 >>

SecurityStatusMessageCapture ==
    << 62, 0, 11, 1, 97, 211, 1, 0, 88, 184, 228, 100, 14, 177, 154, 0,
       46, 0, 34, 0, 88, 184, 228, 100, 254, 91, 154, 0, 29, 39, 0, 0,
       13, 0, 0, 0, 79, 126, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0,
       0, 0, 32, 0, 0, 0, 0, 0, 0, 0, 0, 126, 79, 0 >>

SourceTimeReferenceMessageCapture ==
    << 57, 0, 11, 2, 146, 81, 2, 0, 88, 184, 228, 100, 15, 35, 2, 0,
       16, 0, 2, 0, 52, 0, 0, 0, 0, 0, 0, 0, 88, 184, 228, 100,
       25, 0, 102, 0, 171, 236, 1, 0, 248, 121, 0, 0, 10, 0, 0, 0,
       236, 136, 2, 0, 0, 9, 52, 0, 0 >>

Captures == { AddOrderMessageCapture, CrossTradeMessageCapture, DeleteOrderMessageCapture, ModifyOrderMessageCapture, NonDisplayedTradeMessageCapture, OrderExecutionMessageCapture, ReplaceOrderMessageCapture, SecurityStatusMessageCapture, SourceTimeReferenceMessageCapture }

(* Every recorded packet reads, reads whole, and writes back unchanged *)
CapturesRoundTrip ==
    \A bytes \in Captures :
        LET read == DecodePacket(bytes)
        IN  /\ read.ok
            /\ read.rest = << >>
            /\ EncodePacket(read.value) = bytes

(* Every recorded packet is bytes *)
CapturesAreBytes == \A bytes \in Captures : \A i \in 1 .. Len(bytes) : bytes[i] \in Byte

(* The model's parser reads no value from these, which are held to the bytes that lie there: Reserved 1, Reserved 4 *)

AddOrderMessageCaptureHolds ==
    [ pktSize |-> <<55, 0>>,
      deliveryFlag |-> 11,
      seqNum |-> <<131, 207, 0, 0>>,
      sendTime |-> [ seconds |-> <<87, 184, 228, 100>>, nanoseconds |-> <<203, 18, 153, 59>> ],
      message |-> << [ payload |-> [ tag |-> 100,
                                     body |-> [ sourceTimeNs |-> <<161, 241, 152, 59>>,
                                                symbolIndex |-> <<226, 3, 0, 0>>,
                                                symbolSeqNum |-> <<21, 0, 0, 0>>,
                                                orderId |-> <<42, 48, 1, 0, 0, 9, 56, 0>>,
                                                price |-> <<176, 104, 176, 4>>,
                                                volume |-> <<32, 3, 0, 0>>,
                                                side |-> <<66>>,
                                                firmId |-> <<32, 32, 32, 32, 32>>,
                                                reserved1 |-> <<0>> ] ] ] >> ]

CrossTradeMessageCaptureHolds ==
    [ pktSize |-> <<78, 0>>,
      deliveryFlag |-> 11,
      seqNum |-> <<48, 83, 2, 0>>,
      sendTime |-> [ seconds |-> <<88, 184, 228, 100>>, nanoseconds |-> <<249, 35, 152, 1>> ],
      message |-> << [ payload |-> [ tag |-> 111,
                                     body |-> [ sourceTimeNs |-> <<252, 195, 150, 1>>,
                                                symbolIndex |-> <<56, 61, 0, 0>>,
                                                symbolSeqNum |-> <<28, 0, 0, 0>>,
                                                crossId |-> <<107, 152, 0, 0>>,
                                                price |-> <<192, 168, 50, 0>>,
                                                volume |-> <<1, 0, 0, 0>>,
                                                crossType |-> <<79>> ] ] ],
                     [ payload |-> [ tag |-> 110,
                                     body |-> [ sourceTimeNs |-> <<252, 195, 150, 1>>,
                                                symbolIndex |-> <<56, 61, 0, 0>>,
                                                symbolSeqNum |-> <<29, 0, 0, 0>>,
                                                tradeId |-> <<95, 2, 0, 0>>,
                                                price |-> <<192, 168, 50, 0>>,
                                                volume |-> <<1, 0, 0, 0>>,
                                                printableFlag |-> <<0>>,
                                                tradeCond1 |-> <<64>>,
                                                tradeCond2 |-> <<79>>,
                                                tradeCond3 |-> <<32>>,
                                                tradeCond4 |-> <<73>> ] ] ] >> ]

DeleteOrderMessageCaptureHolds ==
    [ pktSize |-> <<41, 0>>,
      deliveryFlag |-> 11,
      seqNum |-> <<149, 81, 2, 0>>,
      sendTime |-> [ seconds |-> <<88, 184, 228, 100>>, nanoseconds |-> <<86, 167, 3, 0>> ],
      message |-> << [ payload |-> [ tag |-> 102,
                                     body |-> [ sourceTimeNs |-> <<123, 128, 3, 0>>,
                                                symbolIndex |-> <<215, 253, 0, 0>>,
                                                symbolSeqNum |-> <<20, 0, 0, 0>>,
                                                orderId |-> <<204, 172, 2, 0, 0, 9, 52, 0>>,
                                                reserved1 |-> <<0>> ] ] ] >> ]

ModifyOrderMessageCaptureHolds ==
    [ pktSize |-> <<51, 0>>,
      deliveryFlag |-> 11,
      seqNum |-> <<61, 208, 0, 0>>,
      sendTime |-> [ seconds |-> <<88, 184, 228, 100>>, nanoseconds |-> <<64, 141, 178, 0>> ],
      message |-> << [ payload |-> [ tag |-> 101,
                                     body |-> [ sourceTimeNs |-> <<212, 43, 178, 0>>,
                                                symbolIndex |-> <<139, 25, 1, 0>>,
                                                symbolSeqNum |-> <<0, 3, 0, 0>>,
                                                orderId |-> <<66, 122, 1, 0, 0, 9, 56, 0>>,
                                                price |-> <<16, 20, 149, 0>>,
                                                volume |-> <<12, 23, 0, 0>>,
                                                positionChange |-> <<0>>,
                                                side |-> <<83>>,
                                                reserved1 |-> <<0>> ] ] ] >> ]

NonDisplayedTradeMessageCaptureHolds ==
    [ pktSize |-> <<49, 0>>,
      deliveryFlag |-> 11,
      seqNum |-> <<237, 210, 1, 0>>,
      sendTime |-> [ seconds |-> <<88, 184, 228, 100>>, nanoseconds |-> <<207, 25, 35, 0>> ],
      message |-> << [ payload |-> [ tag |-> 110,
                                     body |-> [ sourceTimeNs |-> <<184, 83, 34, 0>>,
                                                symbolIndex |-> <<90, 59, 0, 0>>,
                                                symbolSeqNum |-> <<50, 0, 0, 0>>,
                                                tradeId |-> <<218, 10, 0, 0>>,
                                                price |-> <<72, 77, 6, 0>>,
                                                volume |-> <<152, 0, 0, 0>>,
                                                printableFlag |-> <<0>>,
                                                tradeCond1 |-> <<64>>,
                                                tradeCond2 |-> <<79>>,
                                                tradeCond3 |-> <<32>>,
                                                tradeCond4 |-> <<32>> ] ] ] >> ]

OrderExecutionMessageCaptureHolds ==
    [ pktSize |-> <<58, 0>>,
      deliveryFlag |-> 11,
      seqNum |-> <<159, 151, 1, 0>>,
      sendTime |-> [ seconds |-> <<88, 184, 228, 100>>, nanoseconds |-> <<8, 70, 10, 2>> ],
      message |-> << [ payload |-> [ tag |-> 103,
                                     body |-> [ sourceTimeNs |-> <<113, 202, 9, 2>>,
                                                symbolIndex |-> <<226, 67, 0, 0>>,
                                                symbolSeqNum |-> <<71, 2, 0, 0>>,
                                                orderId |-> <<85, 56, 2, 0, 0, 9, 53, 0>>,
                                                tradeId |-> <<150, 20, 0, 0>>,
                                                price |-> <<84, 44, 7, 0>>,
                                                volume |-> <<30, 1, 0, 0>>,
                                                printableFlag |-> <<1>>,
                                                reserved1 |-> <<0>>,
                                                tradeCond1 |-> <<64>>,
                                                tradeCond2 |-> <<32>>,
                                                tradeCond3 |-> <<32>>,
                                                tradeCond4 |-> <<32>> ] ] ] >> ]

ReplaceOrderMessageCaptureHolds ==
    [ pktSize |-> <<58, 0>>,
      deliveryFlag |-> 11,
      seqNum |-> <<91, 142, 1, 0>>,
      sendTime |-> [ seconds |-> <<88, 184, 228, 100>>, nanoseconds |-> <<221, 89, 12, 0>> ],
      message |-> << [ payload |-> [ tag |-> 104,
                                     body |-> [ sourceTimeNs |-> <<100, 43, 12, 0>>,
                                                symbolIndex |-> <<242, 27, 0, 0>>,
                                                symbolSeqNum |-> <<14, 0, 0, 0>>,
                                                orderId |-> <<173, 35, 2, 0, 0, 9, 53, 0>>,
                                                newOrderId |-> <<227, 35, 2, 0, 0, 9, 53, 0>>,
                                                price |-> <<176, 195, 146, 3>>,
                                                volume |-> <<100, 0, 0, 0>>,
                                                side |-> <<66>>,
                                                reserved1 |-> <<0>> ] ] ] >> ]

SecurityStatusMessageCaptureHolds ==
    [ pktSize |-> <<62, 0>>,
      deliveryFlag |-> 11,
      seqNum |-> <<97, 211, 1, 0>>,
      sendTime |-> [ seconds |-> <<88, 184, 228, 100>>, nanoseconds |-> <<14, 177, 154, 0>> ],
      message |-> << [ payload |-> [ tag |-> 34,
                                     body |-> [ sourceTime |-> <<88, 184, 228, 100>>,
                                                sourceTimeNs |-> <<254, 91, 154, 0>>,
                                                symbolIndex |-> <<29, 39, 0, 0>>,
                                                symbolSeqNum |-> <<13, 0, 0, 0>>,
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

SourceTimeReferenceMessageCaptureHolds ==
    [ pktSize |-> <<57, 0>>,
      deliveryFlag |-> 11,
      seqNum |-> <<146, 81, 2, 0>>,
      sendTime |-> [ seconds |-> <<88, 184, 228, 100>>, nanoseconds |-> <<15, 35, 2, 0>> ],
      message |-> << [ payload |-> [ tag |-> 2,
                                     body |-> [ id |-> <<52, 0, 0, 0>>,
                                                symbolSeqNum |-> <<0, 0, 0, 0>>,
                                                sourceTime |-> <<88, 184, 228, 100>> ] ] ],
                     [ payload |-> [ tag |-> 102,
                                     body |-> [ sourceTimeNs |-> <<171, 236, 1, 0>>,
                                                symbolIndex |-> <<248, 121, 0, 0>>,
                                                symbolSeqNum |-> <<10, 0, 0, 0>>,
                                                orderId |-> <<236, 136, 2, 0, 0, 9, 52, 0>>,
                                                reserved1 |-> <<0>> ] ] ] >> ]

(* Every recorded packet holds what the model's parser reads from it, apart from this module *)
CapturesHoldValues ==
    /\ DecodePacket(AddOrderMessageCapture).value = AddOrderMessageCaptureHolds
    /\ DecodePacket(CrossTradeMessageCapture).value = CrossTradeMessageCaptureHolds
    /\ DecodePacket(DeleteOrderMessageCapture).value = DeleteOrderMessageCaptureHolds
    /\ DecodePacket(ModifyOrderMessageCapture).value = ModifyOrderMessageCaptureHolds
    /\ DecodePacket(NonDisplayedTradeMessageCapture).value = NonDisplayedTradeMessageCaptureHolds
    /\ DecodePacket(OrderExecutionMessageCapture).value = OrderExecutionMessageCaptureHolds
    /\ DecodePacket(ReplaceOrderMessageCapture).value = ReplaceOrderMessageCaptureHolds
    /\ DecodePacket(SecurityStatusMessageCapture).value = SecurityStatusMessageCaptureHolds
    /\ DecodePacket(SourceTimeReferenceMessageCapture).value = SourceTimeReferenceMessageCaptureHolds

=============================================================================

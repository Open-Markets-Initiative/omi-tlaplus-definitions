----------------- MODULE JnxEquities_Pts_v1_7_Udp_Captures -----------------
(***************************************************************************)
(* Recorded Japannext Securities Proprietary Trading System v1.7 packets,  *)
(* as the bytes they were captured as. Each one decodes, consumes the      *)
(* whole packet, encodes back to exactly the bytes it was read from, and   *)
(* holds the values another reader of the same model takes from those      *)
(* bytes.                                                                  *)
(***************************************************************************)
EXTENDS JnxEquities_Pts_v1_7_Udp

OrderAddedWithoutAttributesMessageCapture ==
    << 49, 54, 57, 55, 54, 53, 57, 50, 56, 52, 0, 0, 0, 0, 0, 0,
       49, 33, 0, 1, 0, 30, 65, 1, 89, 172, 48, 2, 206, 192, 11, 193,
       100, 76, 1, 66, 0, 0, 3, 232, 56, 48, 53, 56, 68, 65, 89, 32,
       0, 1, 22, 172 >>

OrderDeletedMessageCapture ==
    << 49, 54, 57, 55, 54, 53, 57, 50, 56, 52, 0, 0, 0, 0, 0, 0,
       183, 75, 0, 1, 0, 13, 68, 35, 240, 69, 136, 2, 206, 192, 11, 193,
       100, 205, 238 >>

OrderExecutedMessageCapture ==
    << 49, 54, 57, 55, 54, 53, 57, 50, 56, 52, 0, 0, 0, 0, 0, 0,
       49, 45, 0, 1, 0, 25, 69, 5, 36, 178, 56, 2, 206, 192, 11, 193,
       100, 76, 11, 0, 0, 0, 1, 2, 206, 192, 11, 193, 100, 76, 1 >>

OrderReplacedMessageCapture ==
    << 49, 54, 57, 55, 54, 53, 57, 50, 56, 52, 0, 0, 0, 0, 0, 0,
       183, 83, 0, 1, 0, 29, 85, 36, 27, 18, 144, 2, 206, 192, 11, 193,
       100, 205, 243, 2, 206, 192, 11, 193, 100, 205, 243, 0, 0, 0, 100, 0,
       0, 146, 74 >>

SecondsMessageCapture ==
    << 49, 54, 57, 55, 54, 53, 57, 50, 56, 52, 0, 0, 0, 0, 0, 0,
       72, 249, 0, 1, 0, 5, 84, 0, 0, 117, 245 >>

ShortSellingPriceRestrictionStateMessageCapture ==
    << 49, 54, 57, 55, 54, 53, 57, 50, 56, 52, 0, 0, 0, 0, 0, 0,
       49, 22, 0, 1, 0, 14, 89, 0, 0, 19, 136, 51, 54, 50, 56, 68,
       65, 89, 32, 49 >>

SystemEventMessageCapture ==
    << 49, 54, 57, 55, 54, 53, 57, 50, 56, 52, 0, 0, 0, 0, 0, 0,
       49, 32, 0, 1, 0, 10, 83, 0, 0, 19, 136, 68, 65, 89, 32, 81 >>

TradingStateMessageCapture ==
    << 49, 54, 57, 55, 54, 53, 57, 50, 56, 52, 0, 0, 0, 0, 0, 0,
       49, 18, 0, 2, 0, 5, 84, 0, 0, 105, 124, 0, 14, 72, 12, 124,
       152, 32, 49, 51, 50, 52, 68, 65, 89, 32, 86 >>

Captures == { OrderAddedWithoutAttributesMessageCapture, OrderDeletedMessageCapture, OrderExecutedMessageCapture, OrderReplacedMessageCapture, SecondsMessageCapture, ShortSellingPriceRestrictionStateMessageCapture, SystemEventMessageCapture, TradingStateMessageCapture }

(* Every recorded packet reads, reads whole, and writes back unchanged *)
CapturesRoundTrip ==
    \A bytes \in Captures :
        LET read == DecodePacket(bytes)
        IN  /\ read.ok
            /\ read.rest = << >>
            /\ EncodePacket(read.value) = bytes

(* Every recorded packet is bytes *)
CapturesAreBytes == \A bytes \in Captures : \A i \in 1 .. Len(bytes) : bytes[i] \in Byte

OrderAddedWithoutAttributesMessageCaptureHolds ==
    [ session |-> <<49, 54, 57, 55, 54, 53, 57, 50, 56, 52>>,
      sequenceNumber |-> <<0, 0, 0, 0, 0, 0, 49, 33>>,
      message |-> << [ udpPayload |-> [ tag |-> 65,
                                        body |-> [ nanoseconds |-> <<1, 89, 172, 48>>,
                                                   orderNumber |-> <<2, 206, 192, 11, 193, 100, 76, 1>>,
                                                   buySellIndicator |-> <<66>>,
                                                   quantity |-> <<0, 0, 3, 232>>,
                                                   orderbookId |-> <<56, 48, 53, 56>>,
                                                   group |-> <<68, 65, 89, 32>>,
                                                   price |-> <<0, 1, 22, 172>> ] ] ] >> ]

OrderDeletedMessageCaptureHolds ==
    [ session |-> <<49, 54, 57, 55, 54, 53, 57, 50, 56, 52>>,
      sequenceNumber |-> <<0, 0, 0, 0, 0, 0, 183, 75>>,
      message |-> << [ udpPayload |-> [ tag |-> 68,
                                        body |-> [ nanoseconds |-> <<35, 240, 69, 136>>,
                                                   orderNumber |-> <<2, 206, 192, 11, 193, 100, 205, 238>> ] ] ] >> ]

OrderExecutedMessageCaptureHolds ==
    [ session |-> <<49, 54, 57, 55, 54, 53, 57, 50, 56, 52>>,
      sequenceNumber |-> <<0, 0, 0, 0, 0, 0, 49, 45>>,
      message |-> << [ udpPayload |-> [ tag |-> 69,
                                        body |-> [ nanoseconds |-> <<5, 36, 178, 56>>,
                                                   orderNumber |-> <<2, 206, 192, 11, 193, 100, 76, 11>>,
                                                   executedQuantity |-> <<0, 0, 0, 1>>,
                                                   matchNumber |-> <<2, 206, 192, 11, 193, 100, 76, 1>> ] ] ] >> ]

OrderReplacedMessageCaptureHolds ==
    [ session |-> <<49, 54, 57, 55, 54, 53, 57, 50, 56, 52>>,
      sequenceNumber |-> <<0, 0, 0, 0, 0, 0, 183, 83>>,
      message |-> << [ udpPayload |-> [ tag |-> 85,
                                        body |-> [ nanoseconds |-> <<36, 27, 18, 144>>,
                                                   originalOrderNumber |-> <<2, 206, 192, 11, 193, 100, 205, 243>>,
                                                   newOrderNumber |-> <<2, 206, 192, 11, 193, 100, 205, 243>>,
                                                   quantity |-> <<0, 0, 0, 100>>,
                                                   price |-> <<0, 0, 146, 74>> ] ] ] >> ]

SecondsMessageCaptureHolds ==
    [ session |-> <<49, 54, 57, 55, 54, 53, 57, 50, 56, 52>>,
      sequenceNumber |-> <<0, 0, 0, 0, 0, 0, 72, 249>>,
      message |-> << [ udpPayload |-> [ tag |-> 84, body |-> [ seconds |-> <<0, 0, 117, 245>> ] ] ] >> ]

ShortSellingPriceRestrictionStateMessageCaptureHolds ==
    [ session |-> <<49, 54, 57, 55, 54, 53, 57, 50, 56, 52>>,
      sequenceNumber |-> <<0, 0, 0, 0, 0, 0, 49, 22>>,
      message |-> << [ udpPayload |-> [ tag |-> 89,
                                        body |-> [ nanoseconds |-> <<0, 0, 19, 136>>,
                                                   orderbookId |-> <<51, 54, 50, 56>>,
                                                   group |-> <<68, 65, 89, 32>>,
                                                   shortSellingState |-> <<49>> ] ] ] >> ]

SystemEventMessageCaptureHolds ==
    [ session |-> <<49, 54, 57, 55, 54, 53, 57, 50, 56, 52>>,
      sequenceNumber |-> <<0, 0, 0, 0, 0, 0, 49, 32>>,
      message |-> << [ udpPayload |-> [ tag |-> 83,
                                        body |-> [ nanoseconds |-> <<0, 0, 19, 136>>, group |-> <<68, 65, 89, 32>>, systemEvent |-> <<81>> ] ] ] >> ]

TradingStateMessageCaptureHolds ==
    [ session |-> <<49, 54, 57, 55, 54, 53, 57, 50, 56, 52>>,
      sequenceNumber |-> <<0, 0, 0, 0, 0, 0, 49, 18>>,
      message |-> << [ udpPayload |-> [ tag |-> 84, body |-> [ seconds |-> <<0, 0, 105, 124>> ] ] ],
                     [ udpPayload |-> [ tag |-> 72,
                                        body |-> [ nanoseconds |-> <<12, 124, 152, 32>>,
                                                   orderbookId |-> <<49, 51, 50, 52>>,
                                                   group |-> <<68, 65, 89, 32>>,
                                                   tradingState |-> <<86>> ] ] ] >> ]

(* Every recorded packet holds what the model's parser reads from it, apart from this module *)
CapturesHoldValues ==
    /\ DecodePacket(OrderAddedWithoutAttributesMessageCapture).value = OrderAddedWithoutAttributesMessageCaptureHolds
    /\ DecodePacket(OrderDeletedMessageCapture).value = OrderDeletedMessageCaptureHolds
    /\ DecodePacket(OrderExecutedMessageCapture).value = OrderExecutedMessageCaptureHolds
    /\ DecodePacket(OrderReplacedMessageCapture).value = OrderReplacedMessageCaptureHolds
    /\ DecodePacket(SecondsMessageCapture).value = SecondsMessageCaptureHolds
    /\ DecodePacket(ShortSellingPriceRestrictionStateMessageCapture).value = ShortSellingPriceRestrictionStateMessageCaptureHolds
    /\ DecodePacket(SystemEventMessageCapture).value = SystemEventMessageCaptureHolds
    /\ DecodePacket(TradingStateMessageCapture).value = TradingStateMessageCaptureHolds

=============================================================================

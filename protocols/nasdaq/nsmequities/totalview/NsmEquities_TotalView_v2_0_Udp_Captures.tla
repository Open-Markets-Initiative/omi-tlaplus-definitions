-------------- MODULE NsmEquities_TotalView_v2_0_Udp_Captures --------------
(***************************************************************************)
(* Recorded National Association of Securities Dealers Automated           *)
(* Quotations (Nasdaq) TotalView Itch v2.0 packets, as the bytes they were *)
(* captured as. Each one decodes, consumes the whole packet, encodes back  *)
(* to exactly the bytes it was read from, and holds the values another     *)
(* reader of the same model takes from those bytes.                        *)
(***************************************************************************)
EXTENDS NsmEquities_TotalView_v2_0_Udp

AddOrderMessageCapture ==
    << 83, 48, 49, 48, 51, 48, 51, 118, 50, 0, 1, 0, 0, 0, 1, 0,
       42, 0, 50, 53, 50, 48, 51, 56, 52, 55, 65, 32, 32, 32, 32, 32,
       32, 32, 52, 50, 66, 32, 32, 32, 32, 32, 49, 68, 69, 76, 76, 32,
       32, 32, 32, 32, 32, 32, 49, 48, 48, 48, 48, 89 >>

OrderCancelMessageCapture ==
    << 83, 48, 49, 48, 51, 48, 51, 118, 50, 0, 1, 0, 0, 0, 1, 0,
       24, 0, 50, 53, 50, 49, 49, 57, 56, 50, 88, 32, 32, 32, 32, 32,
       32, 32, 52, 50, 32, 32, 32, 32, 32, 49 >>

OrderExecutedMessageCapture ==
    << 83, 48, 49, 48, 51, 48, 51, 118, 50, 0, 1, 0, 0, 0, 1, 0,
       33, 0, 50, 53, 50, 50, 54, 51, 48, 54, 69, 32, 32, 32, 32, 32,
       32, 32, 54, 53, 32, 32, 32, 49, 48, 48, 32, 32, 32, 32, 32, 32,
       32, 32, 49 >>

SystemEventMessageCapture ==
    << 83, 48, 49, 48, 51, 48, 51, 118, 50, 0, 1, 0, 0, 0, 1, 0,
       10, 0, 50, 53, 50, 48, 48, 48, 48, 49, 83, 83 >>

TradeMessageCapture ==
    << 83, 48, 49, 48, 51, 48, 51, 118, 50, 0, 164, 0, 0, 0, 1, 0,
       50, 0, 50, 53, 51, 57, 54, 56, 48, 56, 80, 32, 32, 32, 32, 32,
       32, 49, 50, 53, 83, 32, 32, 32, 49, 48, 48, 83, 80, 89, 32, 32,
       32, 32, 32, 32, 32, 57, 49, 49, 57, 48, 48, 32, 32, 32, 32, 32,
       32, 32, 32, 51 >>

Captures == { AddOrderMessageCapture, OrderCancelMessageCapture, OrderExecutedMessageCapture, SystemEventMessageCapture, TradeMessageCapture }

(* Every recorded packet reads, reads whole, and writes back unchanged *)
CapturesRoundTrip ==
    \A bytes \in Captures :
        LET read == DecodePacket(bytes)
        IN  /\ read.ok
            /\ read.rest = << >>
            /\ EncodePacket(read.value) = bytes

(* Every recorded packet is bytes *)
CapturesAreBytes == \A bytes \in Captures : \A i \in 1 .. Len(bytes) : bytes[i] \in Byte

AddOrderMessageCaptureHolds ==
    [ session |-> <<83, 48, 49, 48, 51, 48, 51, 118, 50, 0>>,
      sequenceNumber |-> <<1, 0, 0, 0>>,
      message |-> << [ messageBody |-> [ tag |-> 42,
                                         body |-> [ timestamp |-> <<50, 53, 50, 48, 51, 56, 52, 55>>,
                                                    payload |-> [ tag |-> 65,
                                                                  body |-> [ orderReferenceNumber |-> <<32, 32, 32, 32, 32, 32, 32, 52, 50>>,
                                                                             side |-> <<66>>,
                                                                             shares |-> <<32, 32, 32, 32, 32, 49>>,
                                                                             stock |-> <<68, 69, 76, 76, 32, 32>>,
                                                                             price |-> <<32, 32, 32, 32, 32, 49, 48, 48, 48, 48>>,
                                                                             display |-> <<89>> ] ] ] ] ] >> ]

OrderCancelMessageCaptureHolds ==
    [ session |-> <<83, 48, 49, 48, 51, 48, 51, 118, 50, 0>>,
      sequenceNumber |-> <<1, 0, 0, 0>>,
      message |-> << [ messageBody |-> [ tag |-> 24,
                                         body |-> [ timestamp |-> <<50, 53, 50, 49, 49, 57, 56, 50>>,
                                                    payload |-> [ tag |-> 88,
                                                                  body |-> [ orderReferenceNumber |-> <<32, 32, 32, 32, 32, 32, 32, 52, 50>>,
                                                                             canceledShares |-> <<32, 32, 32, 32, 32, 49>> ] ] ] ] ] >> ]

OrderExecutedMessageCaptureHolds ==
    [ session |-> <<83, 48, 49, 48, 51, 48, 51, 118, 50, 0>>,
      sequenceNumber |-> <<1, 0, 0, 0>>,
      message |-> << [ messageBody |-> [ tag |-> 33,
                                         body |-> [ timestamp |-> <<50, 53, 50, 50, 54, 51, 48, 54>>,
                                                    payload |-> [ tag |-> 69,
                                                                  body |-> [ orderReferenceNumber |-> <<32, 32, 32, 32, 32, 32, 32, 54, 53>>,
                                                                             executedShares |-> <<32, 32, 32, 49, 48, 48>>,
                                                                             matchNumber |-> <<32, 32, 32, 32, 32, 32, 32, 32, 49>> ] ] ] ] ] >> ]

SystemEventMessageCaptureHolds ==
    [ session |-> <<83, 48, 49, 48, 51, 48, 51, 118, 50, 0>>,
      sequenceNumber |-> <<1, 0, 0, 0>>,
      message |-> << [ messageBody |-> [ tag |-> 10,
                                         body |-> [ timestamp |-> <<50, 53, 50, 48, 48, 48, 48, 49>>,
                                                    payload |-> [ tag |-> 83, body |-> [ eventCode |-> <<83>> ] ] ] ] ] >> ]

TradeMessageCaptureHolds ==
    [ session |-> <<83, 48, 49, 48, 51, 48, 51, 118, 50, 0>>,
      sequenceNumber |-> <<164, 0, 0, 0>>,
      message |-> << [ messageBody |-> [ tag |-> 50,
                                         body |-> [ timestamp |-> <<50, 53, 51, 57, 54, 56, 48, 56>>,
                                                    payload |-> [ tag |-> 80,
                                                                  body |-> [ orderReferenceNumber |-> <<32, 32, 32, 32, 32, 32, 49, 50, 53>>,
                                                                             side |-> <<83>>,
                                                                             shares |-> <<32, 32, 32, 49, 48, 48>>,
                                                                             stock |-> <<83, 80, 89, 32, 32, 32>>,
                                                                             price |-> <<32, 32, 32, 32, 57, 49, 49, 57, 48, 48>>,
                                                                             matchNumber |-> <<32, 32, 32, 32, 32, 32, 32, 32, 51>> ] ] ] ] ] >> ]

(* Every recorded packet holds what the model's parser reads from it, apart from this module *)
CapturesHoldValues ==
    /\ DecodePacket(AddOrderMessageCapture).value = AddOrderMessageCaptureHolds
    /\ DecodePacket(OrderCancelMessageCapture).value = OrderCancelMessageCaptureHolds
    /\ DecodePacket(OrderExecutedMessageCapture).value = OrderExecutedMessageCaptureHolds
    /\ DecodePacket(SystemEventMessageCapture).value = SystemEventMessageCaptureHolds
    /\ DecodePacket(TradeMessageCapture).value = TradeMessageCaptureHolds

=============================================================================

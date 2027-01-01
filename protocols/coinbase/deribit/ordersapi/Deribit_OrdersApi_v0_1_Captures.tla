------------------ MODULE Deribit_OrdersApi_v0_1_Captures ------------------
(***************************************************************************)
(* Recorded Coinbase Orders Api v0.1 packets, as the bytes they were       *)
(* captured as. Each one decodes, consumes the whole packet, encodes back  *)
(* to exactly the bytes it was read from, and holds the values another     *)
(* reader of the same model takes from those bytes.                        *)
(***************************************************************************)
EXTENDS Deribit_OrdersApi_v0_1

AmendOrderRejectMessageCapture ==
    << 219, 0, 82, 0, 212, 0, 1, 0, 91, 254, 2, 0, 0, 0, 0, 0,
       157, 123, 3, 0, 0, 0, 0, 0, 117, 23, 239, 224, 218, 19, 165, 24,
       100, 37, 238, 224, 218, 19, 165, 24, 7, 0, 64, 12, 19, 102, 86, 2,
       107, 171, 63, 104, 0, 0, 0, 0, 41, 251, 2, 0, 0, 0, 0, 0,
       0, 0, 0, 0, 0, 0, 0, 128, 94, 168, 8, 0, 0, 0, 0, 0,
       12, 0 >>

AmendOrderRequestMessageCapture ==
    << 219, 0, 84, 0, 110, 0, 1, 0, 0, 118, 3, 0, 0, 0, 0, 0,
       179, 248, 2, 0, 0, 0, 0, 0, 88, 90, 23, 159, 212, 19, 165, 24,
       59, 168, 63, 104, 0, 0, 0, 0, 141, 245, 2, 0, 0, 0, 0, 0,
       68, 165, 8, 0, 0, 0, 0, 0, 128, 189, 81, 42, 0, 0, 0, 0,
       0, 136, 82, 106, 116, 0, 0, 0, 247, 0, 0, 0, 0, 0, 0, 0,
       128, 0, 6, 0 >>

AmendOrderResponseMessageCapture ==
    << 219, 0, 133, 0, 210, 0, 1, 0, 183, 248, 2, 0, 0, 0, 0, 0,
       1, 118, 3, 0, 0, 0, 0, 0, 78, 252, 223, 161, 212, 19, 165, 24,
       107, 104, 223, 161, 212, 19, 165, 24, 4, 0, 64, 217, 248, 101, 86, 2,
       59, 168, 63, 104, 0, 0, 0, 0, 141, 245, 2, 0, 0, 0, 0, 0,
       1, 0, 0, 48, 178, 101, 86, 2, 68, 165, 8, 0, 0, 0, 0, 0,
       128, 189, 81, 42, 0, 0, 0, 0, 5, 0, 0, 0, 0, 0, 0, 0,
       2, 0, 0, 0, 0, 0, 0, 0, 0, 0, 5, 0, 0, 0, 0, 0,
       0, 0, 2, 29, 65, 222, 161, 212, 19, 165, 24, 1, 128, 25, 0, 0,
       0, 34, 0, 0, 0 >>

CancelOrderRequestMessageCapture ==
    << 219, 0, 56, 0, 120, 0, 1, 0, 76, 119, 3, 0, 0, 0, 0, 0,
       3, 250, 2, 0, 0, 0, 0, 0, 64, 101, 44, 119, 214, 19, 165, 24,
       249, 134, 63, 104, 0, 0, 0, 0, 217, 246, 2, 0, 0, 0, 0, 0,
       235, 39, 8, 0, 0, 0, 0, 0 >>

CancelOrderResponseMessageCapture ==
    << 219, 0, 88, 0, 220, 0, 1, 0, 4, 250, 2, 0, 0, 0, 0, 0,
       80, 119, 3, 0, 0, 0, 0, 0, 219, 144, 0, 122, 214, 19, 165, 24,
       182, 185, 255, 121, 214, 19, 165, 24, 5, 0, 128, 149, 0, 102, 86, 2,
       249, 134, 63, 104, 0, 0, 0, 0, 217, 246, 2, 0, 0, 0, 0, 0,
       1, 0, 64, 197, 232, 98, 86, 2, 235, 39, 8, 0, 0, 0, 0, 0,
       88, 75, 251, 121, 214, 19, 165, 24 >>

MassQuoteRejectMessageCapture ==
    << 219, 0, 93, 0, 232, 0, 1, 0, 104, 167, 0, 0, 0, 0, 0, 0,
       66, 165, 0, 0, 0, 0, 0, 0, 143, 124, 250, 165, 212, 19, 165, 24,
       229, 123, 250, 165, 212, 19, 165, 24, 0, 0, 0, 0, 0, 0, 0, 128,
       221, 204, 173, 98, 0, 0, 0, 0, 245, 141, 0, 0, 0, 0, 0, 0,
       0, 16, 0, 73, 123, 15, 85, 2, 6, 19, 82, 97, 116, 101, 32, 108,
       105, 109, 105, 116, 32, 101, 120, 99, 101, 101, 100, 101, 100 >>

MassQuoteRequestMessageCapture ==
    << 219, 0, 115, 0, 130, 0, 1, 0, 99, 165, 0, 0, 0, 0, 0, 0,
       135, 167, 0, 0, 0, 0, 0, 0, 192, 106, 39, 117, 213, 19, 165, 24,
       253, 204, 173, 98, 0, 0, 0, 0, 21, 142, 0, 0, 0, 0, 0, 0,
       0, 16, 0, 111, 164, 11, 85, 2, 0, 0, 0, 0, 0, 0, 0, 0,
       0, 46, 0, 1, 0, 87, 171, 8, 0, 0, 0, 0, 0, 128, 178, 230,
       14, 0, 0, 0, 0, 0, 73, 127, 15, 0, 0, 0, 0, 0, 0, 0,
       0, 0, 0, 0, 0, 247, 0, 136, 82, 106, 116, 0, 0, 0, 247, 0,
       0, 6, 0 >>

MassQuoteResponseMessageCapture ==
    << 219, 0, 176, 0, 230, 0, 1, 0, 137, 167, 0, 0, 0, 0, 0, 0,
       99, 165, 0, 0, 0, 0, 0, 0, 157, 34, 12, 120, 213, 19, 165, 24,
       160, 149, 11, 120, 213, 19, 165, 24, 1, 0, 128, 91, 252, 101, 86, 2,
       253, 204, 173, 98, 0, 0, 0, 0, 21, 142, 0, 0, 0, 0, 0, 0,
       0, 16, 0, 111, 164, 11, 85, 2, 218, 233, 251, 119, 213, 19, 165, 24,
       80, 0, 1, 0, 87, 171, 8, 0, 0, 0, 0, 0, 6, 16, 192, 158,
       203, 101, 86, 2, 5, 16, 192, 167, 232, 101, 86, 2, 128, 178, 230, 14,
       0, 0, 0, 0, 0, 73, 127, 15, 0, 0, 0, 0, 5, 0, 0, 0,
       0, 0, 0, 0, 2, 5, 0, 0, 0, 0, 0, 0, 0, 2, 0, 0,
       0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0,
       5, 1, 128, 128, 33, 0, 0, 0, 33, 0, 0, 0, 34, 0, 0, 0 >>

NewOrderRejectMessageCapture ==
    << 219, 0, 101, 0, 202, 0, 1, 0, 188, 248, 2, 0, 0, 0, 0, 0,
       5, 118, 3, 0, 0, 0, 0, 0, 64, 164, 248, 166, 212, 19, 165, 24,
       47, 163, 248, 166, 212, 19, 165, 24, 0, 0, 0, 0, 0, 0, 0, 128,
       65, 171, 63, 104, 0, 0, 0, 0, 147, 245, 2, 0, 0, 0, 0, 0,
       0, 0, 0, 0, 0, 0, 0, 128, 73, 165, 8, 0, 0, 0, 0, 0,
       25, 19, 82, 97, 116, 101, 32, 108, 105, 109, 105, 116, 32, 101, 120, 99,
       101, 101, 100, 101, 100 >>

NewOrderRequestMessageCapture ==
    << 219, 0, 95, 0, 100, 0, 1, 0, 253, 117, 3, 0, 0, 0, 0, 0,
       177, 248, 2, 0, 0, 0, 0, 0, 56, 90, 10, 159, 212, 19, 165, 24,
       60, 171, 63, 104, 0, 0, 0, 0, 138, 245, 2, 0, 0, 0, 0, 0,
       66, 165, 8, 0, 0, 0, 0, 0, 0, 35, 102, 48, 0, 0, 0, 0,
       0, 136, 82, 106, 116, 0, 0, 0, 247, 0, 0, 0, 0, 0, 0, 0,
       128, 0, 0, 0, 0, 0, 0, 0, 0, 128, 1, 0, 6, 0, 0 >>

NewOrderResponseMessageCapture ==
    << 219, 0, 134, 0, 200, 0, 1, 0, 180, 248, 2, 0, 0, 0, 0, 0,
       254, 117, 3, 0, 0, 0, 0, 0, 153, 147, 212, 161, 212, 19, 165, 24,
       213, 3, 212, 161, 212, 19, 165, 24, 2, 0, 0, 217, 248, 101, 86, 2,
       60, 171, 63, 104, 0, 0, 0, 0, 138, 245, 2, 0, 0, 0, 0, 0,
       0, 0, 0, 217, 248, 101, 86, 2, 66, 165, 8, 0, 0, 0, 0, 0,
       0, 35, 102, 48, 0, 0, 0, 0, 5, 0, 0, 0, 0, 0, 0, 0,
       2, 0, 0, 0, 0, 0, 0, 0, 0, 0, 5, 0, 0, 0, 0, 0,
       0, 0, 2, 185, 165, 210, 161, 212, 19, 165, 24, 1, 1, 128, 25, 0,
       0, 0, 34, 0, 0, 0 >>

OrderFilledMessageCapture ==
    << 219, 0, 116, 0, 44, 1, 1, 0, 174, 249, 2, 0, 0, 0, 0, 0,
       246, 118, 3, 0, 0, 0, 0, 0, 15, 14, 159, 158, 213, 19, 165, 24,
       177, 5, 155, 158, 213, 19, 165, 24, 3, 0, 64, 253, 252, 101, 86, 2,
       60, 0, 1, 0, 74, 167, 63, 104, 0, 0, 0, 0, 3, 0, 192, 233,
       157, 101, 86, 2, 100, 168, 8, 0, 0, 0, 0, 0, 0, 16, 64, 253,
       252, 101, 86, 2, 128, 70, 10, 12, 0, 0, 0, 0, 5, 0, 0, 0,
       0, 0, 0, 0, 2, 5, 0, 0, 0, 0, 0, 0, 0, 2, 255, 2,
       34, 0, 0, 0 >>

Captures == { AmendOrderRejectMessageCapture, AmendOrderRequestMessageCapture, AmendOrderResponseMessageCapture, CancelOrderRequestMessageCapture, CancelOrderResponseMessageCapture, MassQuoteRejectMessageCapture, MassQuoteRequestMessageCapture, MassQuoteResponseMessageCapture, NewOrderRejectMessageCapture, NewOrderRequestMessageCapture, NewOrderResponseMessageCapture, OrderFilledMessageCapture }

(* Every recorded packet reads, reads whole, and writes back unchanged *)
CapturesRoundTrip ==
    \A bytes \in Captures :
        LET read == DecodePacket(bytes)
        IN  /\ read.ok
            /\ read.rest = << >>
            /\ EncodePacket(read.value) = bytes

(* Every recorded packet is bytes *)
CapturesAreBytes == \A bytes \in Captures : \A i \in 1 .. Len(bytes) : bytes[i] \in Byte

(* The model's parser reads no value from these, which are held to the bytes that lie there: Padding *)

AmendOrderRejectMessageCaptureHolds ==
    [ sbeMessage |-> << [ protocolId |-> <<219>>,
                          sessionFlags |-> <<0>>,
                          schemaVersion |-> <<1, 0>>,
                          sequenceNumber |-> <<91, 254, 2, 0, 0, 0, 0, 0>>,
                          lastProcessedSeqNo |-> <<157, 123, 3, 0, 0, 0, 0, 0>>,
                          sendTimeNs |-> <<117, 23, 239, 224, 218, 19, 165, 24>>,
                          payload |-> [ tag |-> 212,
                                        body |-> [ timestamp |-> <<100, 37, 238, 224, 218, 19, 165, 24>>,
                                                   execId |-> <<7, 0, 64, 12, 19, 102, 86, 2>>,
                                                   clientOrderId |-> <<107, 171, 63, 104, 0, 0, 0, 0>>,
                                                   correlationId |-> <<41, 251, 2, 0, 0, 0, 0, 0>>,
                                                   orderId |-> <<0, 0, 0, 0, 0, 0, 0, 128>>,
                                                   instrumentId |-> <<94, 168, 8, 0, 0, 0, 0, 0>>,
                                                   orderRejectReason |-> <<12>>,
                                                   details |-> [ detailsData |-> << >> ] ] ],
                          padding |-> << >> ] >> ]

AmendOrderRequestMessageCaptureHolds ==
    [ sbeMessage |-> << [ protocolId |-> <<219>>,
                          sessionFlags |-> <<0>>,
                          schemaVersion |-> <<1, 0>>,
                          sequenceNumber |-> <<0, 118, 3, 0, 0, 0, 0, 0>>,
                          lastProcessedSeqNo |-> <<179, 248, 2, 0, 0, 0, 0, 0>>,
                          sendTimeNs |-> <<88, 90, 23, 159, 212, 19, 165, 24>>,
                          payload |-> [ tag |-> 110,
                                        body |-> [ clientOrderId |-> <<59, 168, 63, 104, 0, 0, 0, 0>>,
                                                   correlationId |-> <<141, 245, 2, 0, 0, 0, 0, 0>>,
                                                   instrumentId |-> <<68, 165, 8, 0, 0, 0, 0, 0>>,
                                                   price |-> <<128, 189, 81, 42, 0, 0, 0, 0>>,
                                                   quantity |-> [ mantissa |-> <<0, 136, 82, 106, 116, 0, 0, 0>>, exponent |-> <<247>> ],
                                                   showQty |-> [ mantissaOptional |-> <<0, 0, 0, 0, 0, 0, 0, 128>>, exponent |-> <<0>> ],
                                                   flagsReplaceOrderFlags |-> <<6, 0>> ] ],
                          padding |-> << >> ] >> ]

AmendOrderResponseMessageCaptureHolds ==
    [ sbeMessage |-> << [ protocolId |-> <<219>>,
                          sessionFlags |-> <<0>>,
                          schemaVersion |-> <<1, 0>>,
                          sequenceNumber |-> <<183, 248, 2, 0, 0, 0, 0, 0>>,
                          lastProcessedSeqNo |-> <<1, 118, 3, 0, 0, 0, 0, 0>>,
                          sendTimeNs |-> <<78, 252, 223, 161, 212, 19, 165, 24>>,
                          payload |-> [ tag |-> 210,
                                        body |-> [ timestamp |-> <<107, 104, 223, 161, 212, 19, 165, 24>>,
                                                   execId |-> <<4, 0, 64, 217, 248, 101, 86, 2>>,
                                                   clientOrderId |-> <<59, 168, 63, 104, 0, 0, 0, 0>>,
                                                   correlationId |-> <<141, 245, 2, 0, 0, 0, 0, 0>>,
                                                   orderId |-> <<1, 0, 0, 48, 178, 101, 86, 2>>,
                                                   instrumentId |-> <<68, 165, 8, 0, 0, 0, 0, 0>>,
                                                   price |-> <<128, 189, 81, 42, 0, 0, 0, 0>>,
                                                   quantity |-> [ mantissa |-> <<5, 0, 0, 0, 0, 0, 0, 0>>, exponent |-> <<2>> ],
                                                   totalFilled |-> [ mantissa |-> <<0, 0, 0, 0, 0, 0, 0, 0>>, exponent |-> <<0>> ],
                                                   visibleQty |-> [ mantissa |-> <<5, 0, 0, 0, 0, 0, 0, 0>>, exponent |-> <<2>> ],
                                                   receiveTime |-> <<29, 65, 222, 161, 212, 19, 165, 24>>,
                                                   status |-> <<1>>,
                                                   cancelReason |-> <<128>>,
                                                   fillsGroups |-> [ blockLength |-> <<25, 0>>, fillsGroup |-> << >> ],
                                                   legsGroups |-> [ blockLength |-> <<34, 0>>, legsGroup |-> << >> ] ] ],
                          padding |-> << >> ] >> ]

CancelOrderRequestMessageCaptureHolds ==
    [ sbeMessage |-> << [ protocolId |-> <<219>>,
                          sessionFlags |-> <<0>>,
                          schemaVersion |-> <<1, 0>>,
                          sequenceNumber |-> <<76, 119, 3, 0, 0, 0, 0, 0>>,
                          lastProcessedSeqNo |-> <<3, 250, 2, 0, 0, 0, 0, 0>>,
                          sendTimeNs |-> <<64, 101, 44, 119, 214, 19, 165, 24>>,
                          payload |-> [ tag |-> 120,
                                        body |-> [ clientOrderId |-> <<249, 134, 63, 104, 0, 0, 0, 0>>,
                                                   correlationId |-> <<217, 246, 2, 0, 0, 0, 0, 0>>,
                                                   instrumentId |-> <<235, 39, 8, 0, 0, 0, 0, 0>> ] ],
                          padding |-> << >> ] >> ]

CancelOrderResponseMessageCaptureHolds ==
    [ sbeMessage |-> << [ protocolId |-> <<219>>,
                          sessionFlags |-> <<0>>,
                          schemaVersion |-> <<1, 0>>,
                          sequenceNumber |-> <<4, 250, 2, 0, 0, 0, 0, 0>>,
                          lastProcessedSeqNo |-> <<80, 119, 3, 0, 0, 0, 0, 0>>,
                          sendTimeNs |-> <<219, 144, 0, 122, 214, 19, 165, 24>>,
                          payload |-> [ tag |-> 220,
                                        body |-> [ timestamp |-> <<182, 185, 255, 121, 214, 19, 165, 24>>,
                                                   execId |-> <<5, 0, 128, 149, 0, 102, 86, 2>>,
                                                   clientOrderId |-> <<249, 134, 63, 104, 0, 0, 0, 0>>,
                                                   correlationId |-> <<217, 246, 2, 0, 0, 0, 0, 0>>,
                                                   orderId |-> <<1, 0, 64, 197, 232, 98, 86, 2>>,
                                                   instrumentId |-> <<235, 39, 8, 0, 0, 0, 0, 0>>,
                                                   receiveTime |-> <<88, 75, 251, 121, 214, 19, 165, 24>> ] ],
                          padding |-> << >> ] >> ]

MassQuoteRejectMessageCaptureHolds ==
    [ sbeMessage |-> << [ protocolId |-> <<219>>,
                          sessionFlags |-> <<0>>,
                          schemaVersion |-> <<1, 0>>,
                          sequenceNumber |-> <<104, 167, 0, 0, 0, 0, 0, 0>>,
                          lastProcessedSeqNo |-> <<66, 165, 0, 0, 0, 0, 0, 0>>,
                          sendTimeNs |-> <<143, 124, 250, 165, 212, 19, 165, 24>>,
                          payload |-> [ tag |-> 232,
                                        body |-> [ timestamp |-> <<229, 123, 250, 165, 212, 19, 165, 24>>,
                                                   execId |-> <<0, 0, 0, 0, 0, 0, 0, 128>>,
                                                   quoteId |-> <<221, 204, 173, 98, 0, 0, 0, 0>>,
                                                   correlationId |-> <<245, 141, 0, 0, 0, 0, 0, 0>>,
                                                   mmpGroupId |-> <<0, 16, 0, 73, 123, 15, 85, 2>>,
                                                   massQuoteRejectReason |-> <<6>>,
                                                   details |-> [ detailsData |-> <<82, 97, 116, 101, 32, 108, 105, 109, 105, 116, 32, 101, 120, 99, 101, 101, 100, 101, 100>> ] ] ],
                          padding |-> << >> ] >> ]

MassQuoteRequestMessageCaptureHolds ==
    [ sbeMessage |-> << [ protocolId |-> <<219>>,
                          sessionFlags |-> <<0>>,
                          schemaVersion |-> <<1, 0>>,
                          sequenceNumber |-> <<99, 165, 0, 0, 0, 0, 0, 0>>,
                          lastProcessedSeqNo |-> <<135, 167, 0, 0, 0, 0, 0, 0>>,
                          sendTimeNs |-> <<192, 106, 39, 117, 213, 19, 165, 24>>,
                          payload |-> [ tag |-> 130,
                                        body |-> [ quoteId |-> <<253, 204, 173, 98, 0, 0, 0, 0>>,
                                                   correlationId |-> <<21, 142, 0, 0, 0, 0, 0, 0>>,
                                                   mmpGroupId |-> <<0, 16, 0, 111, 164, 11, 85, 2>>,
                                                   selfMatchPreventionId |-> <<0, 0, 0, 0, 0, 0, 0, 0>>,
                                                   flagsMassQuoteFlags |-> <<0>>,
                                                   quoteRequestGroups |-> [ blockLength |-> <<46, 0>>,
                                                                            quoteRequestGroup |-> << [ instrumentId |-> <<87, 171, 8, 0, 0, 0, 0, 0>>,
                                                                                                       bidPriceOptional |-> <<128, 178, 230, 14, 0, 0, 0, 0>>,
                                                                                                       askPriceOptional |-> <<0, 73, 127, 15, 0, 0, 0, 0>>,
                                                                                                       bidQty |-> [ mantissa |-> <<0, 0, 0, 0, 0, 0, 0, 0>>, exponent |-> <<247>> ],
                                                                                                       askQty |-> [ mantissa |-> <<0, 136, 82, 106, 116, 0, 0, 0>>, exponent |-> <<247>> ],
                                                                                                       bidFlags |-> <<0, 0>>,
                                                                                                       askFlags |-> <<6, 0>> ] >> ] ] ],
                          padding |-> << >> ] >> ]

MassQuoteResponseMessageCaptureHolds ==
    [ sbeMessage |-> << [ protocolId |-> <<219>>,
                          sessionFlags |-> <<0>>,
                          schemaVersion |-> <<1, 0>>,
                          sequenceNumber |-> <<137, 167, 0, 0, 0, 0, 0, 0>>,
                          lastProcessedSeqNo |-> <<99, 165, 0, 0, 0, 0, 0, 0>>,
                          sendTimeNs |-> <<157, 34, 12, 120, 213, 19, 165, 24>>,
                          payload |-> [ tag |-> 230,
                                        body |-> [ timestamp |-> <<160, 149, 11, 120, 213, 19, 165, 24>>,
                                                   execId |-> <<1, 0, 128, 91, 252, 101, 86, 2>>,
                                                   quoteId |-> <<253, 204, 173, 98, 0, 0, 0, 0>>,
                                                   correlationId |-> <<21, 142, 0, 0, 0, 0, 0, 0>>,
                                                   mmpGroupId |-> <<0, 16, 0, 111, 164, 11, 85, 2>>,
                                                   receiveTime |-> <<218, 233, 251, 119, 213, 19, 165, 24>>,
                                                   quoteResponseGroups |-> [ blockLength |-> <<80, 0>>,
                                                                             quoteResponseGroup |-> << [ instrumentId |-> <<87, 171, 8, 0, 0, 0, 0, 0>>,
                                                                                                         bidOrderId |-> <<6, 16, 192, 158, 203, 101, 86, 2>>,
                                                                                                         askOrderId |-> <<5, 16, 192, 167, 232, 101, 86, 2>>,
                                                                                                         bidPrice |-> <<128, 178, 230, 14, 0, 0, 0, 0>>,
                                                                                                         askPrice |-> <<0, 73, 127, 15, 0, 0, 0, 0>>,
                                                                                                         bidQty |-> [ mantissa |-> <<5, 0, 0, 0, 0, 0, 0, 0>>, exponent |-> <<2>> ],
                                                                                                         askQty |-> [ mantissa |-> <<5, 0, 0, 0, 0, 0, 0, 0>>, exponent |-> <<2>> ],
                                                                                                         bidFilledQty |-> [ mantissa |-> <<0, 0, 0, 0, 0, 0, 0, 0>>, exponent |-> <<0>> ],
                                                                                                         askFilledQty |-> [ mantissa |-> <<0, 0, 0, 0, 0, 0, 0, 0>>, exponent |-> <<0>> ],
                                                                                                         bidStatus |-> <<5>>,
                                                                                                         askStatus |-> <<1>>,
                                                                                                         bidRejectReason |-> <<128>>,
                                                                                                         askRejectReason |-> <<128>> ] >> ],
                                                   bidFillsGroups |-> [ blockLength |-> <<33, 0>>, bidFillsGroup |-> << >> ],
                                                   askFillsGroups |-> [ blockLength |-> <<33, 0>>, askFillsGroup |-> << >> ],
                                                   legsGroups |-> [ blockLength |-> <<34, 0>>, legsGroup |-> << >> ] ] ],
                          padding |-> << >> ] >> ]

NewOrderRejectMessageCaptureHolds ==
    [ sbeMessage |-> << [ protocolId |-> <<219>>,
                          sessionFlags |-> <<0>>,
                          schemaVersion |-> <<1, 0>>,
                          sequenceNumber |-> <<188, 248, 2, 0, 0, 0, 0, 0>>,
                          lastProcessedSeqNo |-> <<5, 118, 3, 0, 0, 0, 0, 0>>,
                          sendTimeNs |-> <<64, 164, 248, 166, 212, 19, 165, 24>>,
                          payload |-> [ tag |-> 202,
                                        body |-> [ timestamp |-> <<47, 163, 248, 166, 212, 19, 165, 24>>,
                                                   execId |-> <<0, 0, 0, 0, 0, 0, 0, 128>>,
                                                   clientOrderId |-> <<65, 171, 63, 104, 0, 0, 0, 0>>,
                                                   correlationId |-> <<147, 245, 2, 0, 0, 0, 0, 0>>,
                                                   orderId |-> <<0, 0, 0, 0, 0, 0, 0, 128>>,
                                                   instrumentId |-> <<73, 165, 8, 0, 0, 0, 0, 0>>,
                                                   orderRejectReason |-> <<25>>,
                                                   details |-> [ detailsData |-> <<82, 97, 116, 101, 32, 108, 105, 109, 105, 116, 32, 101, 120, 99, 101, 101, 100, 101, 100>> ] ] ],
                          padding |-> << >> ] >> ]

NewOrderRequestMessageCaptureHolds ==
    [ sbeMessage |-> << [ protocolId |-> <<219>>,
                          sessionFlags |-> <<0>>,
                          schemaVersion |-> <<1, 0>>,
                          sequenceNumber |-> <<253, 117, 3, 0, 0, 0, 0, 0>>,
                          lastProcessedSeqNo |-> <<177, 248, 2, 0, 0, 0, 0, 0>>,
                          sendTimeNs |-> <<56, 90, 10, 159, 212, 19, 165, 24>>,
                          payload |-> [ tag |-> 100,
                                        body |-> [ clientOrderId |-> <<60, 171, 63, 104, 0, 0, 0, 0>>,
                                                   correlationId |-> <<138, 245, 2, 0, 0, 0, 0, 0>>,
                                                   instrumentId |-> <<66, 165, 8, 0, 0, 0, 0, 0>>,
                                                   price |-> <<0, 35, 102, 48, 0, 0, 0, 0>>,
                                                   quantity |-> [ mantissa |-> <<0, 136, 82, 106, 116, 0, 0, 0>>, exponent |-> <<247>> ],
                                                   showQty |-> [ mantissaOptional |-> <<0, 0, 0, 0, 0, 0, 0, 128>>, exponent |-> <<0>> ],
                                                   selfMatchPreventionId |-> <<0, 0, 0, 0, 0, 0, 0, 128>>,
                                                   side |-> <<1>>,
                                                   timeInForce |-> <<0>>,
                                                   flagsOrderFlags |-> <<6, 0>>,
                                                   selfTradingMode |-> <<0>> ] ],
                          padding |-> << >> ] >> ]

NewOrderResponseMessageCaptureHolds ==
    [ sbeMessage |-> << [ protocolId |-> <<219>>,
                          sessionFlags |-> <<0>>,
                          schemaVersion |-> <<1, 0>>,
                          sequenceNumber |-> <<180, 248, 2, 0, 0, 0, 0, 0>>,
                          lastProcessedSeqNo |-> <<254, 117, 3, 0, 0, 0, 0, 0>>,
                          sendTimeNs |-> <<153, 147, 212, 161, 212, 19, 165, 24>>,
                          payload |-> [ tag |-> 200,
                                        body |-> [ timestamp |-> <<213, 3, 212, 161, 212, 19, 165, 24>>,
                                                   execId |-> <<2, 0, 0, 217, 248, 101, 86, 2>>,
                                                   clientOrderId |-> <<60, 171, 63, 104, 0, 0, 0, 0>>,
                                                   correlationId |-> <<138, 245, 2, 0, 0, 0, 0, 0>>,
                                                   orderId |-> <<0, 0, 0, 217, 248, 101, 86, 2>>,
                                                   instrumentId |-> <<66, 165, 8, 0, 0, 0, 0, 0>>,
                                                   price |-> <<0, 35, 102, 48, 0, 0, 0, 0>>,
                                                   quantity |-> [ mantissa |-> <<5, 0, 0, 0, 0, 0, 0, 0>>, exponent |-> <<2>> ],
                                                   totalFilled |-> [ mantissa |-> <<0, 0, 0, 0, 0, 0, 0, 0>>, exponent |-> <<0>> ],
                                                   visibleQty |-> [ mantissa |-> <<5, 0, 0, 0, 0, 0, 0, 0>>, exponent |-> <<2>> ],
                                                   receiveTime |-> <<185, 165, 210, 161, 212, 19, 165, 24>>,
                                                   side |-> <<1>>,
                                                   status |-> <<1>>,
                                                   cancelReason |-> <<128>>,
                                                   fillsGroups |-> [ blockLength |-> <<25, 0>>, fillsGroup |-> << >> ],
                                                   legsGroups |-> [ blockLength |-> <<34, 0>>, legsGroup |-> << >> ] ] ],
                          padding |-> << >> ] >> ]

OrderFilledMessageCaptureHolds ==
    [ sbeMessage |-> << [ protocolId |-> <<219>>,
                          sessionFlags |-> <<0>>,
                          schemaVersion |-> <<1, 0>>,
                          sequenceNumber |-> <<174, 249, 2, 0, 0, 0, 0, 0>>,
                          lastProcessedSeqNo |-> <<246, 118, 3, 0, 0, 0, 0, 0>>,
                          sendTimeNs |-> <<15, 14, 159, 158, 213, 19, 165, 24>>,
                          payload |-> [ tag |-> 300,
                                        body |-> [ timestamp |-> <<177, 5, 155, 158, 213, 19, 165, 24>>,
                                                   execId |-> <<3, 0, 64, 253, 252, 101, 86, 2>>,
                                                   orderFilledFillsGroups |-> [ blockLength |-> <<60, 0>>,
                                                                                orderFilledFillsGroup |-> << [ clientOrderId |-> <<74, 167, 63, 104, 0, 0, 0, 0>>,
                                                                                                               orderId |-> <<3, 0, 192, 233, 157, 101, 86, 2>>,
                                                                                                               instrumentId |-> <<100, 168, 8, 0, 0, 0, 0, 0>>,
                                                                                                               matchId |-> <<0, 16, 64, 253, 252, 101, 86, 2>>,
                                                                                                               price |-> <<128, 70, 10, 12, 0, 0, 0, 0>>,
                                                                                                               fillQty |-> [ mantissa |-> <<5, 0, 0, 0, 0, 0, 0, 0>>, exponent |-> <<2>> ],
                                                                                                               totalFilled |-> [ mantissa |-> <<5, 0, 0, 0, 0, 0, 0, 0>>, exponent |-> <<2>> ],
                                                                                                               side |-> <<255>>,
                                                                                                               flagsFillFlags |-> <<2>> ] >> ],
                                                   orderFilledLegsGroups |-> [ blockLength |-> <<34, 0>>, orderFilledLegsGroup |-> << >> ] ] ],
                          padding |-> << >> ] >> ]

(* Every recorded packet holds what the model's parser reads from it, apart from this module *)
CapturesHoldValues ==
    /\ DecodePacket(AmendOrderRejectMessageCapture).value = AmendOrderRejectMessageCaptureHolds
    /\ DecodePacket(AmendOrderRequestMessageCapture).value = AmendOrderRequestMessageCaptureHolds
    /\ DecodePacket(AmendOrderResponseMessageCapture).value = AmendOrderResponseMessageCaptureHolds
    /\ DecodePacket(CancelOrderRequestMessageCapture).value = CancelOrderRequestMessageCaptureHolds
    /\ DecodePacket(CancelOrderResponseMessageCapture).value = CancelOrderResponseMessageCaptureHolds
    /\ DecodePacket(MassQuoteRejectMessageCapture).value = MassQuoteRejectMessageCaptureHolds
    /\ DecodePacket(MassQuoteRequestMessageCapture).value = MassQuoteRequestMessageCaptureHolds
    /\ DecodePacket(MassQuoteResponseMessageCapture).value = MassQuoteResponseMessageCaptureHolds
    /\ DecodePacket(NewOrderRejectMessageCapture).value = NewOrderRejectMessageCaptureHolds
    /\ DecodePacket(NewOrderRequestMessageCapture).value = NewOrderRequestMessageCaptureHolds
    /\ DecodePacket(NewOrderResponseMessageCapture).value = NewOrderResponseMessageCaptureHolds
    /\ DecodePacket(OrderFilledMessageCapture).value = OrderFilledMessageCaptureHolds

=============================================================================

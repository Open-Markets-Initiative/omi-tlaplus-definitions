------------ MODULE CoinbaseDerivatives_OrdersApi_v1_8_Captures ------------
(***************************************************************************)
(* Recorded Coinbase Orders Api v1.8 packets, as the bytes they were       *)
(* captured as. Each one decodes, consumes the whole packet, encodes back  *)
(* to exactly the bytes it was read from, and holds the values another     *)
(* reader of the same model takes from those bytes.                        *)
(***************************************************************************)
EXTENDS CoinbaseDerivatives_OrdersApi_v1_8

CancelOrderMessageCapture ==
    << 241, 0, 52, 0, 6, 0, 0, 0, 5, 0, 0, 0, 0, 0, 0, 0,
       200, 92, 223, 59, 157, 65, 100, 24, 20, 0, 130, 0, 77, 4, 8, 0,
       5, 0, 0, 0, 0, 0, 0, 0, 6, 0, 0, 0, 0, 0, 0, 0,
       4, 0, 0, 0 >>

CancelOrderRejectMessageCapture ==
    << 241, 0, 96, 0, 6, 0, 0, 0, 6, 0, 0, 0, 0, 0, 0, 0,
       128, 50, 61, 150, 157, 65, 100, 24, 64, 0, 233, 0, 77, 4, 8, 0,
       64, 116, 24, 150, 157, 65, 100, 24, 60, 0, 0, 0, 0, 0, 0, 0,
       62, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 128,
       2, 85, 78, 75, 78, 79, 87, 78, 95, 79, 82, 68, 69, 82, 0, 0,
       0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 >>

LastExecIdMessageCapture ==
    << 241, 0, 56, 0, 4, 0, 0, 0, 4, 0, 0, 0, 0, 0, 0, 0,
       64, 113, 86, 34, 159, 65, 100, 24, 24, 0, 250, 0, 77, 4, 8, 0,
       200, 158, 40, 34, 159, 65, 100, 24, 0, 0, 0, 0, 0, 0, 0, 128,
       61, 1, 0, 0, 0, 0, 0, 0 >>

LastExecIdRequestMessageCapture ==
    << 241, 0, 40, 0, 4, 0, 0, 0, 3, 0, 0, 0, 0, 0, 0, 0,
       240, 218, 15, 34, 159, 65, 100, 24, 8, 0, 150, 0, 77, 4, 8, 0,
       61, 1, 0, 0, 0, 0, 0, 0 >>

LoggedOutMessageCapture ==
    << 241, 0, 96, 0, 8, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0,
       24, 88, 30, 62, 157, 65, 100, 24, 64, 0, 201, 0, 76, 4, 2, 0,
       67, 76, 73, 69, 78, 84, 95, 76, 79, 71, 79, 85, 84, 0, 0, 0,
       0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0,
       0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0,
       0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 >>

LogonConfMessageCapture ==
    << 241, 0, 40, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0,
       8, 3, 50, 53, 157, 65, 100, 24, 4, 0, 200, 0, 76, 4, 2, 0,
       5, 0, 0, 0, 0, 0, 0, 0 >>

LogonMessageCapture ==
    << 241, 0, 81, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0,
       120, 30, 103, 51, 157, 65, 100, 24, 49, 0, 100, 0, 76, 4, 2, 0,
       117, 115, 101, 114, 95, 50, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0,
       106, 81, 89, 113, 115, 59, 103, 109, 60, 121, 112, 114, 0, 0, 0, 0,
       0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0,
       1 >>

LogoutMessageCapture ==
    << 241, 0, 96, 0, 8, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0,
       24, 89, 9, 62, 157, 65, 100, 24, 64, 0, 101, 0, 76, 4, 2, 0,
       117, 115, 101, 114, 32, 108, 111, 103, 111, 117, 116, 0, 0, 0, 0, 0,
       0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0,
       0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0,
       0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 >>

MassCancelOrderAckMessageCapture ==
    << 241, 0, 96, 0, 5, 0, 0, 0, 5, 0, 0, 0, 0, 0, 0, 0,
       136, 244, 92, 107, 157, 65, 100, 24, 57, 0, 230, 0, 77, 4, 8, 0,
       184, 78, 35, 107, 157, 65, 100, 24, 39, 0, 0, 0, 0, 0, 0, 0,
       36, 0, 0, 0, 0, 0, 0, 0, 39, 0, 0, 0, 0, 0, 0, 0,
       36, 0, 0, 0, 0, 0, 0, 0, 48, 210, 245, 106, 157, 65, 100, 24,
       0, 0, 0, 0, 22, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0,
       241, 0, 64, 0, 6, 0, 0, 0, 5, 0, 0, 0, 0, 0, 0, 0,
       128, 156, 93, 107, 157, 65, 100, 24, 30, 0, 231, 0, 77, 4, 8, 0,
       184, 78, 35, 107, 157, 65, 100, 24, 42, 0, 0, 0, 0, 0, 0, 0,
       39, 0, 0, 0, 0, 0, 0, 0, 3, 0, 0, 0, 0, 0, 0, 0 >>

MassCancelOrderMessageCapture ==
    << 241, 0, 55, 0, 5, 0, 0, 0, 4, 0, 0, 0, 0, 0, 0, 0,
       208, 17, 238, 106, 157, 65, 100, 24, 23, 0, 131, 0, 77, 4, 8, 0,
       39, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 128,
       0, 0, 0, 128, 128, 0, 0 >>

MassCancelOrderRejectMessageCapture ==
    << 241, 0, 80, 0, 6, 0, 0, 0, 6, 0, 0, 0, 0, 0, 0, 0,
       216, 180, 98, 63, 159, 65, 100, 24, 48, 0, 232, 0, 77, 4, 8, 0,
       104, 3, 82, 63, 159, 65, 100, 24, 99, 1, 0, 0, 0, 0, 0, 0,
       108, 105, 109, 105, 116, 32, 112, 114, 105, 99, 101, 32, 115, 99, 111, 112,
       101, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 >>

NewOrderMessageCapture ==
    << 241, 0, 68, 0, 4, 0, 0, 0, 3, 0, 0, 0, 0, 0, 0, 0,
       64, 23, 29, 58, 157, 65, 100, 24, 36, 0, 110, 0, 77, 4, 8, 0,
       4, 0, 0, 0, 0, 0, 0, 0, 4, 0, 0, 0, 0, 0, 0, 0,
       0, 232, 118, 72, 23, 0, 0, 0, 1, 0, 0, 0, 4, 0, 0, 0,
       1, 0, 0, 0 >>

OrderCanceledMessageCapture ==
    << 241, 0, 96, 0, 6, 0, 0, 0, 6, 0, 0, 0, 0, 0, 0, 0,
       184, 234, 41, 60, 157, 65, 100, 24, 57, 0, 230, 0, 77, 4, 8, 0,
       96, 6, 12, 60, 157, 65, 100, 24, 3, 0, 0, 0, 0, 0, 0, 0,
       5, 0, 0, 0, 0, 0, 0, 0, 6, 0, 0, 0, 0, 0, 0, 0,
       2, 0, 0, 0, 0, 0, 0, 0, 184, 136, 230, 59, 157, 65, 100, 24,
       0, 0, 0, 0, 4, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0 >>

OrderEnteredMessageCapture ==
    << 241, 0, 80, 0, 4, 0, 0, 0, 4, 0, 0, 0, 0, 0, 0, 0,
       144, 183, 139, 58, 157, 65, 100, 24, 48, 0, 210, 0, 77, 4, 8, 0,
       184, 252, 50, 58, 157, 65, 100, 24, 1, 0, 0, 0, 0, 0, 0, 0,
       4, 0, 0, 0, 0, 0, 0, 0, 4, 0, 0, 0, 0, 0, 0, 0,
       1, 0, 0, 0, 0, 0, 0, 0, 16, 1, 34, 58, 157, 65, 100, 24 >>

OrderFilledMessageCapture ==
    << 241, 0, 120, 0, 5, 0, 0, 0, 4, 0, 0, 0, 0, 0, 0, 0,
       88, 202, 105, 3, 158, 65, 100, 24, 81, 0, 240, 0, 77, 4, 8, 0,
       176, 224, 85, 3, 158, 65, 100, 24, 98, 0, 0, 0, 0, 0, 0, 0,
       96, 0, 0, 0, 0, 0, 0, 0, 100, 0, 0, 0, 0, 0, 0, 0,
       100, 0, 0, 0, 0, 0, 0, 0, 94, 0, 0, 0, 0, 0, 0, 0,
       0, 131, 37, 83, 255, 255, 255, 255, 1, 0, 0, 0, 0, 0, 0, 0,
       0, 131, 37, 83, 255, 255, 255, 255, 1, 0, 0, 0, 93, 0, 0, 0,
       0, 0, 0, 0, 0, 0, 0, 0 >>

OrderRejectMessageCapture ==
    << 241, 0, 112, 0, 5, 0, 0, 0, 5, 0, 0, 0, 0, 0, 0, 0,
       104, 221, 105, 79, 157, 65, 100, 24, 80, 0, 221, 0, 77, 4, 8, 0,
       240, 16, 59, 79, 157, 65, 100, 24, 13, 0, 0, 0, 0, 0, 0, 0,
       13, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0,
       8, 112, 111, 115, 116, 79, 110, 108, 121, 32, 111, 114, 100, 101, 114, 32,
       105, 115, 32, 97, 103, 103, 114, 101, 115, 115, 105, 118, 101, 0, 0, 0,
       0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 >>

OrderReplacedMessageCapture ==
    << 241, 0, 96, 0, 14, 0, 0, 0, 12, 0, 0, 0, 0, 0, 0, 0,
       0, 183, 243, 83, 157, 65, 100, 24, 60, 0, 220, 0, 77, 4, 8, 0,
       128, 56, 212, 83, 157, 65, 100, 24, 21, 0, 0, 0, 0, 0, 0, 0,
       21, 0, 0, 0, 0, 0, 0, 0, 22, 0, 0, 0, 0, 0, 0, 0,
       20, 0, 0, 0, 0, 0, 0, 0, 144, 24, 203, 83, 157, 65, 100, 24,
       0, 0, 0, 0, 10, 0, 0, 0, 14, 0, 0, 0, 0, 0, 0, 0 >>

PingMessageCapture ==
    << 241, 0, 49, 0, 4, 0, 0, 0, 3, 0, 0, 0, 0, 0, 0, 0,
       200, 17, 211, 136, 157, 65, 100, 24, 16, 0, 102, 0, 77, 4, 8, 0,
       55, 0, 0, 0, 0, 0, 0, 0, 18, 159, 23, 246, 140, 26, 1, 0,
       0 >>

PongMessageCapture ==
    << 241, 0, 64, 0, 4, 0, 0, 0, 4, 0, 0, 0, 0, 0, 0, 0,
       80, 130, 2, 137, 157, 65, 100, 24, 25, 0, 202, 0, 77, 4, 8, 0,
       55, 0, 0, 0, 0, 0, 0, 0, 18, 159, 23, 246, 140, 26, 1, 0,
       200, 177, 226, 136, 157, 65, 100, 24, 0, 0, 0, 0, 0, 0, 0, 0 >>

ReplaceOrderMessageCapture ==
    << 241, 0, 67, 0, 7, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0,
       16, 87, 215, 81, 157, 65, 100, 24, 35, 0, 120, 0, 77, 4, 8, 0,
       14, 0, 0, 0, 0, 0, 0, 0, 17, 0, 0, 0, 0, 0, 0, 0,
       0, 124, 172, 191, 23, 0, 0, 0, 0, 0, 0, 128, 14, 0, 0, 0,
       0, 0, 128 >>

SetAccountMessageCapture ==
    << 241, 0, 56, 0, 2, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0,
       248, 78, 111, 57, 157, 65, 100, 24, 24, 0, 105, 0, 77, 4, 8, 0,
       2, 0, 0, 0, 0, 0, 0, 0, 116, 101, 115, 116, 65, 99, 99, 116,
       0, 0, 0, 0, 0, 0, 0, 0 >>

SetAckMessageCapture ==
    << 241, 0, 40, 0, 2, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0,
       16, 139, 142, 57, 157, 65, 100, 24, 8, 0, 205, 0, 77, 4, 8, 0,
       2, 0, 0, 0, 0, 0, 0, 0 >>

SetTraderMessageCapture ==
    << 241, 0, 56, 0, 3, 0, 0, 0, 2, 0, 0, 0, 0, 0, 0, 0,
       184, 75, 148, 57, 157, 65, 100, 24, 24, 0, 106, 0, 77, 4, 8, 0,
       3, 0, 0, 0, 0, 0, 0, 0, 116, 101, 115, 116, 84, 114, 97, 100,
       101, 114, 0, 0, 0, 0, 0, 0 >>

UnlockTradingAckMessageCapture ==
    << 241, 0, 56, 0, 10, 0, 0, 0, 8, 0, 0, 0, 0, 0, 0, 0,
       184, 199, 63, 27, 158, 65, 100, 24, 20, 0, 234, 0, 77, 4, 8, 0,
       208, 214, 39, 27, 158, 65, 100, 24, 123, 0, 0, 0, 0, 0, 0, 0,
       1, 0, 0, 0, 0, 0, 0, 0 >>

UnlockTradingMessageCapture ==
    << 241, 0, 41, 0, 8, 0, 0, 0, 9, 0, 0, 0, 0, 0, 0, 0,
       208, 241, 228, 26, 158, 65, 100, 24, 9, 0, 132, 0, 77, 4, 8, 0,
       123, 0, 0, 0, 0, 0, 0, 0, 1 >>

Captures == { CancelOrderMessageCapture, CancelOrderRejectMessageCapture, LastExecIdMessageCapture, LastExecIdRequestMessageCapture, LoggedOutMessageCapture, LogonConfMessageCapture, LogonMessageCapture, LogoutMessageCapture, MassCancelOrderAckMessageCapture, MassCancelOrderMessageCapture, MassCancelOrderRejectMessageCapture, NewOrderMessageCapture, OrderCanceledMessageCapture, OrderEnteredMessageCapture, OrderFilledMessageCapture, OrderRejectMessageCapture, OrderReplacedMessageCapture, PingMessageCapture, PongMessageCapture, ReplaceOrderMessageCapture, SetAccountMessageCapture, SetAckMessageCapture, SetTraderMessageCapture, UnlockTradingAckMessageCapture, UnlockTradingMessageCapture }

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

CancelOrderMessageCaptureHolds ==
    [ sbeMessage |-> << [ protocolId |-> <<241>>,
                          sessionFlags |-> <<0>>,
                          sequenceNumber |-> <<6, 0, 0, 0>>,
                          lastProcessedSeqNo |-> <<5, 0, 0, 0>>,
                          reserved |-> <<0, 0, 0, 0>>,
                          sendTimeEpochNanos |-> <<200, 92, 223, 59, 157, 65, 100, 24>>,
                          blockLength |-> <<20, 0>>,
                          version |-> <<8, 0>>,
                          payload |-> [ tag |-> << 1101, 130 >>,
                                        body |-> [ clientOrderId |-> <<5, 0, 0, 0, 0, 0, 0, 0>>,
                                                   correlationId |-> <<6, 0, 0, 0, 0, 0, 0, 0>>,
                                                   instrumentId |-> <<4, 0, 0, 0>> ] ],
                          padding |-> << >> ] >> ]

CancelOrderRejectMessageCaptureHolds ==
    [ sbeMessage |-> << [ protocolId |-> <<241>>,
                          sessionFlags |-> <<0>>,
                          sequenceNumber |-> <<6, 0, 0, 0>>,
                          lastProcessedSeqNo |-> <<6, 0, 0, 0>>,
                          reserved |-> <<0, 0, 0, 0>>,
                          sendTimeEpochNanos |-> <<128, 50, 61, 150, 157, 65, 100, 24>>,
                          blockLength |-> <<64, 0>>,
                          version |-> <<8, 0>>,
                          payload |-> [ tag |-> << 1101, 233 >>,
                                        body |-> [ timestamp |-> <<64, 116, 24, 150, 157, 65, 100, 24>>,
                                                   clientOrderId |-> <<60, 0, 0, 0, 0, 0, 0, 0>>,
                                                   correlationId |-> <<62, 0, 0, 0, 0, 0, 0, 0>>,
                                                   orderIdOptional |-> <<0, 0, 0, 0, 0, 0, 0, 128>>,
                                                   cancelOrderRejectReason |-> <<2>>,
                                                   cancelOrderRejectDetails |-> <<85, 78, 75, 78, 79, 87, 78, 95, 79, 82, 68, 69, 82, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0>> ] ],
                          padding |-> << >> ] >> ]

LastExecIdMessageCaptureHolds ==
    [ sbeMessage |-> << [ protocolId |-> <<241>>,
                          sessionFlags |-> <<0>>,
                          sequenceNumber |-> <<4, 0, 0, 0>>,
                          lastProcessedSeqNo |-> <<4, 0, 0, 0>>,
                          reserved |-> <<0, 0, 0, 0>>,
                          sendTimeEpochNanos |-> <<64, 113, 86, 34, 159, 65, 100, 24>>,
                          blockLength |-> <<24, 0>>,
                          version |-> <<8, 0>>,
                          payload |-> [ tag |-> << 1101, 250 >>,
                                        body |-> [ timestamp |-> <<200, 158, 40, 34, 159, 65, 100, 24>>,
                                                   lastExecId |-> <<0, 0, 0, 0, 0, 0, 0, 128>>,
                                                   correlationId |-> <<61, 1, 0, 0, 0, 0, 0, 0>> ] ],
                          padding |-> << >> ] >> ]

LastExecIdRequestMessageCaptureHolds ==
    [ sbeMessage |-> << [ protocolId |-> <<241>>,
                          sessionFlags |-> <<0>>,
                          sequenceNumber |-> <<4, 0, 0, 0>>,
                          lastProcessedSeqNo |-> <<3, 0, 0, 0>>,
                          reserved |-> <<0, 0, 0, 0>>,
                          sendTimeEpochNanos |-> <<240, 218, 15, 34, 159, 65, 100, 24>>,
                          blockLength |-> <<8, 0>>,
                          version |-> <<8, 0>>,
                          payload |-> [ tag |-> << 1101, 150 >>, body |-> [ correlationId |-> <<61, 1, 0, 0, 0, 0, 0, 0>> ] ],
                          padding |-> << >> ] >> ]

LoggedOutMessageCaptureHolds ==
    [ sbeMessage |-> << [ protocolId |-> <<241>>,
                          sessionFlags |-> <<0>>,
                          sequenceNumber |-> <<8, 0, 0, 0>>,
                          lastProcessedSeqNo |-> <<7, 0, 0, 0>>,
                          reserved |-> <<0, 0, 0, 0>>,
                          sendTimeEpochNanos |-> <<24, 88, 30, 62, 157, 65, 100, 24>>,
                          blockLength |-> <<64, 0>>,
                          version |-> <<2, 0>>,
                          payload |-> [ tag |-> << 1100, 201 >>,
                                        body |-> [ logoutReason |-> <<67, 76, 73, 69, 78, 84, 95, 76, 79, 71, 79, 85, 84, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0>> ] ],
                          padding |-> << >> ] >> ]

LogonConfMessageCaptureHolds ==
    [ sbeMessage |-> << [ protocolId |-> <<241>>,
                          sessionFlags |-> <<0>>,
                          sequenceNumber |-> <<1, 0, 0, 0>>,
                          lastProcessedSeqNo |-> <<0, 0, 0, 0>>,
                          reserved |-> <<0, 0, 0, 0>>,
                          sendTimeEpochNanos |-> <<8, 3, 50, 53, 157, 65, 100, 24>>,
                          blockLength |-> <<4, 0>>,
                          version |-> <<2, 0>>,
                          payload |-> [ tag |-> << 1100, 200 >>, body |-> [ heartbeatIntervalSeconds |-> <<5, 0, 0, 0>> ] ],
                          padding |-> <<0, 0, 0, 0>> ] >> ]

LogonMessageCaptureHolds ==
    [ sbeMessage |-> << [ protocolId |-> <<241>>,
                          sessionFlags |-> <<0>>,
                          sequenceNumber |-> <<1, 0, 0, 0>>,
                          lastProcessedSeqNo |-> <<0, 0, 0, 0>>,
                          reserved |-> <<0, 0, 0, 0>>,
                          sendTimeEpochNanos |-> <<120, 30, 103, 51, 157, 65, 100, 24>>,
                          blockLength |-> <<49, 0>>,
                          version |-> <<2, 0>>,
                          payload |-> [ tag |-> << 1100, 100 >>,
                                        body |-> [ username |-> <<117, 115, 101, 114, 95, 50, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0>>,
                                                   password |-> <<106, 81, 89, 113, 115, 59, 103, 109, 60, 121, 112, 114, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0>>,
                                                   resetSeqNum |-> <<1>> ] ],
                          padding |-> << >> ] >> ]

LogoutMessageCaptureHolds ==
    [ sbeMessage |-> << [ protocolId |-> <<241>>,
                          sessionFlags |-> <<0>>,
                          sequenceNumber |-> <<8, 0, 0, 0>>,
                          lastProcessedSeqNo |-> <<7, 0, 0, 0>>,
                          reserved |-> <<0, 0, 0, 0>>,
                          sendTimeEpochNanos |-> <<24, 89, 9, 62, 157, 65, 100, 24>>,
                          blockLength |-> <<64, 0>>,
                          version |-> <<2, 0>>,
                          payload |-> [ tag |-> << 1100, 101 >>,
                                        body |-> [ logoutReason |-> <<117, 115, 101, 114, 32, 108, 111, 103, 111, 117, 116, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0>> ] ],
                          padding |-> << >> ] >> ]

MassCancelOrderAckMessageCaptureHolds ==
    [ sbeMessage |-> << [ protocolId |-> <<241>>,
                          sessionFlags |-> <<0>>,
                          sequenceNumber |-> <<5, 0, 0, 0>>,
                          lastProcessedSeqNo |-> <<5, 0, 0, 0>>,
                          reserved |-> <<0, 0, 0, 0>>,
                          sendTimeEpochNanos |-> <<136, 244, 92, 107, 157, 65, 100, 24>>,
                          blockLength |-> <<57, 0>>,
                          version |-> <<8, 0>>,
                          payload |-> [ tag |-> << 1101, 230 >>,
                                        body |-> [ timestamp |-> <<184, 78, 35, 107, 157, 65, 100, 24>>,
                                                   execId |-> <<39, 0, 0, 0, 0, 0, 0, 0>>,
                                                   clientOrderId |-> <<36, 0, 0, 0, 0, 0, 0, 0>>,
                                                   correlationId |-> <<39, 0, 0, 0, 0, 0, 0, 0>>,
                                                   orderId |-> <<36, 0, 0, 0, 0, 0, 0, 0>>,
                                                   receiveTime |-> <<48, 210, 245, 106, 157, 65, 100, 24>>,
                                                   totalFilled |-> <<0, 0, 0, 0>>,
                                                   instrumentId |-> <<22, 0, 0, 0>>,
                                                   cancelReason |-> <<1>> ] ],
                          padding |-> <<0, 0, 0, 0, 0, 0, 0>> ],
                        [ protocolId |-> <<241>>,
                          sessionFlags |-> <<0>>,
                          sequenceNumber |-> <<6, 0, 0, 0>>,
                          lastProcessedSeqNo |-> <<5, 0, 0, 0>>,
                          reserved |-> <<0, 0, 0, 0>>,
                          sendTimeEpochNanos |-> <<128, 156, 93, 107, 157, 65, 100, 24>>,
                          blockLength |-> <<30, 0>>,
                          version |-> <<8, 0>>,
                          payload |-> [ tag |-> << 1101, 231 >>,
                                        body |-> [ timestamp |-> <<184, 78, 35, 107, 157, 65, 100, 24>>,
                                                   execId |-> <<42, 0, 0, 0, 0, 0, 0, 0>>,
                                                   correlationId |-> <<39, 0, 0, 0, 0, 0, 0, 0>>,
                                                   canceledCount |-> <<3, 0, 0, 0>>,
                                                   onlyCurrentSession |-> <<0>>,
                                                   tradingLockApplied |-> <<0>> ] ],
                          padding |-> <<0, 0>> ] >> ]

MassCancelOrderMessageCaptureHolds ==
    [ sbeMessage |-> << [ protocolId |-> <<241>>,
                          sessionFlags |-> <<0>>,
                          sequenceNumber |-> <<5, 0, 0, 0>>,
                          lastProcessedSeqNo |-> <<4, 0, 0, 0>>,
                          reserved |-> <<0, 0, 0, 0>>,
                          sendTimeEpochNanos |-> <<208, 17, 238, 106, 157, 65, 100, 24>>,
                          blockLength |-> <<23, 0>>,
                          version |-> <<8, 0>>,
                          payload |-> [ tag |-> << 1101, 131 >>,
                                        body |-> [ correlationId |-> <<39, 0, 0, 0, 0, 0, 0, 0>>,
                                                   limitPrice |-> <<0, 0, 0, 0, 0, 0, 0, 128>>,
                                                   instrumentId |-> <<0, 0, 0, 128>>,
                                                   side |-> <<128>>,
                                                   currentSessionOnly |-> <<0>>,
                                                   requestTradingLock |-> <<0>> ] ],
                          padding |-> << >> ] >> ]

MassCancelOrderRejectMessageCaptureHolds ==
    [ sbeMessage |-> << [ protocolId |-> <<241>>,
                          sessionFlags |-> <<0>>,
                          sequenceNumber |-> <<6, 0, 0, 0>>,
                          lastProcessedSeqNo |-> <<6, 0, 0, 0>>,
                          reserved |-> <<0, 0, 0, 0>>,
                          sendTimeEpochNanos |-> <<216, 180, 98, 63, 159, 65, 100, 24>>,
                          blockLength |-> <<48, 0>>,
                          version |-> <<8, 0>>,
                          payload |-> [ tag |-> << 1101, 232 >>,
                                        body |-> [ timestamp |-> <<104, 3, 82, 63, 159, 65, 100, 24>>,
                                                   correlationId |-> <<99, 1, 0, 0, 0, 0, 0, 0>>,
                                                   errorMessage |-> <<108, 105, 109, 105, 116, 32, 112, 114, 105, 99, 101, 32, 115, 99, 111, 112, 101, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0>> ] ],
                          padding |-> << >> ] >> ]

NewOrderMessageCaptureHolds ==
    [ sbeMessage |-> << [ protocolId |-> <<241>>,
                          sessionFlags |-> <<0>>,
                          sequenceNumber |-> <<4, 0, 0, 0>>,
                          lastProcessedSeqNo |-> <<3, 0, 0, 0>>,
                          reserved |-> <<0, 0, 0, 0>>,
                          sendTimeEpochNanos |-> <<64, 23, 29, 58, 157, 65, 100, 24>>,
                          blockLength |-> <<36, 0>>,
                          version |-> <<8, 0>>,
                          payload |-> [ tag |-> << 1101, 110 >>,
                                        body |-> [ clientOrderId |-> <<4, 0, 0, 0, 0, 0, 0, 0>>,
                                                   correlationId |-> <<4, 0, 0, 0, 0, 0, 0, 0>>,
                                                   limitPrice |-> <<0, 232, 118, 72, 23, 0, 0, 0>>,
                                                   quantity |-> <<1, 0, 0, 0>>,
                                                   instrumentId |-> <<4, 0, 0, 0>>,
                                                   side |-> <<1>>,
                                                   newOrderFlags |-> <<0>>,
                                                   goodTilDate |-> <<0, 0>> ] ],
                          padding |-> << >> ] >> ]

OrderCanceledMessageCaptureHolds ==
    [ sbeMessage |-> << [ protocolId |-> <<241>>,
                          sessionFlags |-> <<0>>,
                          sequenceNumber |-> <<6, 0, 0, 0>>,
                          lastProcessedSeqNo |-> <<6, 0, 0, 0>>,
                          reserved |-> <<0, 0, 0, 0>>,
                          sendTimeEpochNanos |-> <<184, 234, 41, 60, 157, 65, 100, 24>>,
                          blockLength |-> <<57, 0>>,
                          version |-> <<8, 0>>,
                          payload |-> [ tag |-> << 1101, 230 >>,
                                        body |-> [ timestamp |-> <<96, 6, 12, 60, 157, 65, 100, 24>>,
                                                   execId |-> <<3, 0, 0, 0, 0, 0, 0, 0>>,
                                                   clientOrderId |-> <<5, 0, 0, 0, 0, 0, 0, 0>>,
                                                   correlationId |-> <<6, 0, 0, 0, 0, 0, 0, 0>>,
                                                   orderId |-> <<2, 0, 0, 0, 0, 0, 0, 0>>,
                                                   receiveTime |-> <<184, 136, 230, 59, 157, 65, 100, 24>>,
                                                   totalFilled |-> <<0, 0, 0, 0>>,
                                                   instrumentId |-> <<4, 0, 0, 0>>,
                                                   cancelReason |-> <<1>> ] ],
                          padding |-> <<0, 0, 0, 0, 0, 0, 0>> ] >> ]

OrderEnteredMessageCaptureHolds ==
    [ sbeMessage |-> << [ protocolId |-> <<241>>,
                          sessionFlags |-> <<0>>,
                          sequenceNumber |-> <<4, 0, 0, 0>>,
                          lastProcessedSeqNo |-> <<4, 0, 0, 0>>,
                          reserved |-> <<0, 0, 0, 0>>,
                          sendTimeEpochNanos |-> <<144, 183, 139, 58, 157, 65, 100, 24>>,
                          blockLength |-> <<48, 0>>,
                          version |-> <<8, 0>>,
                          payload |-> [ tag |-> << 1101, 210 >>,
                                        body |-> [ timestamp |-> <<184, 252, 50, 58, 157, 65, 100, 24>>,
                                                   execId |-> <<1, 0, 0, 0, 0, 0, 0, 0>>,
                                                   clientOrderId |-> <<4, 0, 0, 0, 0, 0, 0, 0>>,
                                                   correlationId |-> <<4, 0, 0, 0, 0, 0, 0, 0>>,
                                                   orderId |-> <<1, 0, 0, 0, 0, 0, 0, 0>>,
                                                   receiveTime |-> <<16, 1, 34, 58, 157, 65, 100, 24>> ] ],
                          padding |-> << >> ] >> ]

OrderFilledMessageCaptureHolds ==
    [ sbeMessage |-> << [ protocolId |-> <<241>>,
                          sessionFlags |-> <<0>>,
                          sequenceNumber |-> <<5, 0, 0, 0>>,
                          lastProcessedSeqNo |-> <<4, 0, 0, 0>>,
                          reserved |-> <<0, 0, 0, 0>>,
                          sendTimeEpochNanos |-> <<88, 202, 105, 3, 158, 65, 100, 24>>,
                          blockLength |-> <<81, 0>>,
                          version |-> <<8, 0>>,
                          payload |-> [ tag |-> << 1101, 240 >>,
                                        body |-> [ timestamp |-> <<176, 224, 85, 3, 158, 65, 100, 24>>,
                                                   execId |-> <<98, 0, 0, 0, 0, 0, 0, 0>>,
                                                   matchId |-> <<96, 0, 0, 0, 0, 0, 0, 0>>,
                                                   clientOrderId |-> <<100, 0, 0, 0, 0, 0, 0, 0>>,
                                                   correlationId |-> <<100, 0, 0, 0, 0, 0, 0, 0>>,
                                                   orderId |-> <<94, 0, 0, 0, 0, 0, 0, 0>>,
                                                   filledVwap |-> <<0, 131, 37, 83, 255, 255, 255, 255>>,
                                                   totalFilled |-> <<1, 0, 0, 0>>,
                                                   availableQty |-> <<0, 0, 0, 0>>,
                                                   fillPrice |-> <<0, 131, 37, 83, 255, 255, 255, 255>>,
                                                   fillQty |-> <<1, 0, 0, 0>>,
                                                   instrumentId |-> <<93, 0, 0, 0>>,
                                                   isAggressor |-> <<0>> ] ],
                          padding |-> <<0, 0, 0, 0, 0, 0, 0>> ] >> ]

OrderRejectMessageCaptureHolds ==
    [ sbeMessage |-> << [ protocolId |-> <<241>>,
                          sessionFlags |-> <<0>>,
                          sequenceNumber |-> <<5, 0, 0, 0>>,
                          lastProcessedSeqNo |-> <<5, 0, 0, 0>>,
                          reserved |-> <<0, 0, 0, 0>>,
                          sendTimeEpochNanos |-> <<104, 221, 105, 79, 157, 65, 100, 24>>,
                          blockLength |-> <<80, 0>>,
                          version |-> <<8, 0>>,
                          payload |-> [ tag |-> << 1101, 221 >>,
                                        body |-> [ timestamp |-> <<240, 16, 59, 79, 157, 65, 100, 24>>,
                                                   clientOrderId |-> <<13, 0, 0, 0, 0, 0, 0, 0>>,
                                                   correlationId |-> <<13, 0, 0, 0, 0, 0, 0, 0>>,
                                                   orderIdOptional |-> <<0, 0, 0, 0, 0, 0, 0, 0>>,
                                                   orderRejectReason |-> <<8>>,
                                                   orderRejectDetails |-> <<112, 111, 115, 116, 79, 110, 108, 121, 32, 111, 114, 100, 101, 114, 32, 105, 115, 32, 97, 103, 103, 114, 101, 115, 115, 105, 118, 101, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0>> ] ],
                          padding |-> << >> ] >> ]

OrderReplacedMessageCaptureHolds ==
    [ sbeMessage |-> << [ protocolId |-> <<241>>,
                          sessionFlags |-> <<0>>,
                          sequenceNumber |-> <<14, 0, 0, 0>>,
                          lastProcessedSeqNo |-> <<12, 0, 0, 0>>,
                          reserved |-> <<0, 0, 0, 0>>,
                          sendTimeEpochNanos |-> <<0, 183, 243, 83, 157, 65, 100, 24>>,
                          blockLength |-> <<60, 0>>,
                          version |-> <<8, 0>>,
                          payload |-> [ tag |-> << 1101, 220 >>,
                                        body |-> [ timestamp |-> <<128, 56, 212, 83, 157, 65, 100, 24>>,
                                                   execId |-> <<21, 0, 0, 0, 0, 0, 0, 0>>,
                                                   clientOrderId |-> <<21, 0, 0, 0, 0, 0, 0, 0>>,
                                                   correlationId |-> <<22, 0, 0, 0, 0, 0, 0, 0>>,
                                                   orderId |-> <<20, 0, 0, 0, 0, 0, 0, 0>>,
                                                   receiveTime |-> <<144, 24, 203, 83, 157, 65, 100, 24>>,
                                                   totalFilled |-> <<0, 0, 0, 0>>,
                                                   availableQty |-> <<10, 0, 0, 0>>,
                                                   instrumentId |-> <<14, 0, 0, 0>> ] ],
                          padding |-> <<0, 0, 0, 0>> ] >> ]

PingMessageCaptureHolds ==
    [ sbeMessage |-> << [ protocolId |-> <<241>>,
                          sessionFlags |-> <<0>>,
                          sequenceNumber |-> <<4, 0, 0, 0>>,
                          lastProcessedSeqNo |-> <<3, 0, 0, 0>>,
                          reserved |-> <<0, 0, 0, 0>>,
                          sendTimeEpochNanos |-> <<200, 17, 211, 136, 157, 65, 100, 24>>,
                          blockLength |-> <<16, 0>>,
                          version |-> <<8, 0>>,
                          payload |-> [ tag |-> << 1101, 102 >>,
                                        body |-> [ correlationId |-> <<55, 0, 0, 0, 0, 0, 0, 0>>,
                                                   requestTime |-> <<18, 159, 23, 246, 140, 26, 1, 0>>,
                                                   data |-> [ dataValue |-> << >> ] ] ],
                          padding |-> << >> ] >> ]

PongMessageCaptureHolds ==
    [ sbeMessage |-> << [ protocolId |-> <<241>>,
                          sessionFlags |-> <<0>>,
                          sequenceNumber |-> <<4, 0, 0, 0>>,
                          lastProcessedSeqNo |-> <<4, 0, 0, 0>>,
                          reserved |-> <<0, 0, 0, 0>>,
                          sendTimeEpochNanos |-> <<80, 130, 2, 137, 157, 65, 100, 24>>,
                          blockLength |-> <<25, 0>>,
                          version |-> <<8, 0>>,
                          payload |-> [ tag |-> << 1101, 202 >>,
                                        body |-> [ correlationId |-> <<55, 0, 0, 0, 0, 0, 0, 0>>,
                                                   requestTime |-> <<18, 159, 23, 246, 140, 26, 1, 0>>,
                                                   serverTime |-> <<200, 177, 226, 136, 157, 65, 100, 24>>,
                                                   tradingInstrumentStatus |-> <<0>>,
                                                   data |-> [ dataValue |-> << >> ] ] ],
                          padding |-> <<0, 0, 0, 0, 0, 0>> ] >> ]

ReplaceOrderMessageCaptureHolds ==
    [ sbeMessage |-> << [ protocolId |-> <<241>>,
                          sessionFlags |-> <<0>>,
                          sequenceNumber |-> <<7, 0, 0, 0>>,
                          lastProcessedSeqNo |-> <<7, 0, 0, 0>>,
                          reserved |-> <<0, 0, 0, 0>>,
                          sendTimeEpochNanos |-> <<16, 87, 215, 81, 157, 65, 100, 24>>,
                          blockLength |-> <<35, 0>>,
                          version |-> <<8, 0>>,
                          payload |-> [ tag |-> << 1101, 120 >>,
                                        body |-> [ clientOrderId |-> <<14, 0, 0, 0, 0, 0, 0, 0>>,
                                                   correlationId |-> <<17, 0, 0, 0, 0, 0, 0, 0>>,
                                                   newLimitPrice |-> <<0, 124, 172, 191, 23, 0, 0, 0>>,
                                                   newQuantity |-> <<0, 0, 0, 128>>,
                                                   instrumentId |-> <<14, 0, 0, 0>>,
                                                   goodTilDate |-> <<0, 0>>,
                                                   timeInForce |-> <<128>> ] ],
                          padding |-> << >> ] >> ]

SetAccountMessageCaptureHolds ==
    [ sbeMessage |-> << [ protocolId |-> <<241>>,
                          sessionFlags |-> <<0>>,
                          sequenceNumber |-> <<2, 0, 0, 0>>,
                          lastProcessedSeqNo |-> <<1, 0, 0, 0>>,
                          reserved |-> <<0, 0, 0, 0>>,
                          sendTimeEpochNanos |-> <<248, 78, 111, 57, 157, 65, 100, 24>>,
                          blockLength |-> <<24, 0>>,
                          version |-> <<8, 0>>,
                          payload |-> [ tag |-> << 1101, 105 >>,
                                        body |-> [ correlationId |-> <<2, 0, 0, 0, 0, 0, 0, 0>>,
                                                   account |-> <<116, 101, 115, 116, 65, 99, 99, 116, 0, 0, 0, 0, 0, 0, 0, 0>> ] ],
                          padding |-> << >> ] >> ]

SetAckMessageCaptureHolds ==
    [ sbeMessage |-> << [ protocolId |-> <<241>>,
                          sessionFlags |-> <<0>>,
                          sequenceNumber |-> <<2, 0, 0, 0>>,
                          lastProcessedSeqNo |-> <<1, 0, 0, 0>>,
                          reserved |-> <<0, 0, 0, 0>>,
                          sendTimeEpochNanos |-> <<16, 139, 142, 57, 157, 65, 100, 24>>,
                          blockLength |-> <<8, 0>>,
                          version |-> <<8, 0>>,
                          payload |-> [ tag |-> << 1101, 205 >>, body |-> [ correlationId |-> <<2, 0, 0, 0, 0, 0, 0, 0>> ] ],
                          padding |-> << >> ] >> ]

SetTraderMessageCaptureHolds ==
    [ sbeMessage |-> << [ protocolId |-> <<241>>,
                          sessionFlags |-> <<0>>,
                          sequenceNumber |-> <<3, 0, 0, 0>>,
                          lastProcessedSeqNo |-> <<2, 0, 0, 0>>,
                          reserved |-> <<0, 0, 0, 0>>,
                          sendTimeEpochNanos |-> <<184, 75, 148, 57, 157, 65, 100, 24>>,
                          blockLength |-> <<24, 0>>,
                          version |-> <<8, 0>>,
                          payload |-> [ tag |-> << 1101, 106 >>,
                                        body |-> [ correlationId |-> <<3, 0, 0, 0, 0, 0, 0, 0>>,
                                                   trader |-> <<116, 101, 115, 116, 84, 114, 97, 100, 101, 114, 0, 0, 0, 0, 0, 0>> ] ],
                          padding |-> << >> ] >> ]

UnlockTradingAckMessageCaptureHolds ==
    [ sbeMessage |-> << [ protocolId |-> <<241>>,
                          sessionFlags |-> <<0>>,
                          sequenceNumber |-> <<10, 0, 0, 0>>,
                          lastProcessedSeqNo |-> <<8, 0, 0, 0>>,
                          reserved |-> <<0, 0, 0, 0>>,
                          sendTimeEpochNanos |-> <<184, 199, 63, 27, 158, 65, 100, 24>>,
                          blockLength |-> <<20, 0>>,
                          version |-> <<8, 0>>,
                          payload |-> [ tag |-> << 1101, 234 >>,
                                        body |-> [ timestamp |-> <<208, 214, 39, 27, 158, 65, 100, 24>>,
                                                   correlationId |-> <<123, 0, 0, 0, 0, 0, 0, 0>>,
                                                   numUsersAffected |-> <<1, 0, 0, 0>> ] ],
                          padding |-> <<0, 0, 0, 0>> ] >> ]

UnlockTradingMessageCaptureHolds ==
    [ sbeMessage |-> << [ protocolId |-> <<241>>,
                          sessionFlags |-> <<0>>,
                          sequenceNumber |-> <<8, 0, 0, 0>>,
                          lastProcessedSeqNo |-> <<9, 0, 0, 0>>,
                          reserved |-> <<0, 0, 0, 0>>,
                          sendTimeEpochNanos |-> <<208, 241, 228, 26, 158, 65, 100, 24>>,
                          blockLength |-> <<9, 0>>,
                          version |-> <<8, 0>>,
                          payload |-> [ tag |-> << 1101, 132 >>,
                                        body |-> [ correlationId |-> <<123, 0, 0, 0, 0, 0, 0, 0>>, currentSessionOnly |-> <<1>> ] ],
                          padding |-> << >> ] >> ]

(* Every recorded packet holds what the model's parser reads from it, apart from this module *)
CapturesHoldValues ==
    /\ DecodePacket(CancelOrderMessageCapture).value = CancelOrderMessageCaptureHolds
    /\ DecodePacket(CancelOrderRejectMessageCapture).value = CancelOrderRejectMessageCaptureHolds
    /\ DecodePacket(LastExecIdMessageCapture).value = LastExecIdMessageCaptureHolds
    /\ DecodePacket(LastExecIdRequestMessageCapture).value = LastExecIdRequestMessageCaptureHolds
    /\ DecodePacket(LoggedOutMessageCapture).value = LoggedOutMessageCaptureHolds
    /\ DecodePacket(LogonConfMessageCapture).value = LogonConfMessageCaptureHolds
    /\ DecodePacket(LogonMessageCapture).value = LogonMessageCaptureHolds
    /\ DecodePacket(LogoutMessageCapture).value = LogoutMessageCaptureHolds
    /\ DecodePacket(MassCancelOrderAckMessageCapture).value = MassCancelOrderAckMessageCaptureHolds
    /\ DecodePacket(MassCancelOrderMessageCapture).value = MassCancelOrderMessageCaptureHolds
    /\ DecodePacket(MassCancelOrderRejectMessageCapture).value = MassCancelOrderRejectMessageCaptureHolds
    /\ DecodePacket(NewOrderMessageCapture).value = NewOrderMessageCaptureHolds
    /\ DecodePacket(OrderCanceledMessageCapture).value = OrderCanceledMessageCaptureHolds
    /\ DecodePacket(OrderEnteredMessageCapture).value = OrderEnteredMessageCaptureHolds
    /\ DecodePacket(OrderFilledMessageCapture).value = OrderFilledMessageCaptureHolds
    /\ DecodePacket(OrderRejectMessageCapture).value = OrderRejectMessageCaptureHolds
    /\ DecodePacket(OrderReplacedMessageCapture).value = OrderReplacedMessageCaptureHolds
    /\ DecodePacket(PingMessageCapture).value = PingMessageCaptureHolds
    /\ DecodePacket(PongMessageCapture).value = PongMessageCaptureHolds
    /\ DecodePacket(ReplaceOrderMessageCapture).value = ReplaceOrderMessageCaptureHolds
    /\ DecodePacket(SetAccountMessageCapture).value = SetAccountMessageCaptureHolds
    /\ DecodePacket(SetAckMessageCapture).value = SetAckMessageCaptureHolds
    /\ DecodePacket(SetTraderMessageCapture).value = SetTraderMessageCaptureHolds
    /\ DecodePacket(UnlockTradingAckMessageCapture).value = UnlockTradingAckMessageCaptureHolds
    /\ DecodePacket(UnlockTradingMessageCapture).value = UnlockTradingMessageCaptureHolds

=============================================================================

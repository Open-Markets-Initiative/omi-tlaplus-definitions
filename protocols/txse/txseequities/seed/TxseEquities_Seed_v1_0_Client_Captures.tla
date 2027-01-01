-------------- MODULE TxseEquities_Seed_v1_0_Client_Captures ---------------
(***************************************************************************)
(* Recorded Texas Stock Exchange Session Enabled Entry Daemon v1.0         *)
(* packets, as the bytes they were captured as. Each one decodes, consumes *)
(* the whole packet, encodes back to exactly the bytes it was read from,   *)
(* and holds the values another reader of the same model takes from those  *)
(* bytes.                                                                  *)
(***************************************************************************)
EXTENDS TxseEquities_Seed_v1_0_Client

LimitOrderMessageCapture ==
    << 40, 0, 54, 76, 0, 2, 0, 0, 4, 0, 0, 0, 0, 0, 0, 0,
       100, 0, 0, 0, 17, 1, 0, 0, 4, 11, 0, 73, 217, 113, 2, 0,
       0, 0, 80, 79, 28, 1, 102, 222, 171, 0 >>

LogonRequestPacketCapture ==
    << 33, 0, 53, 0, 0, 0, 0, 0, 0, 0, 0, 79, 69, 77, 65, 78,
       74, 85, 76, 79, 69, 77, 65, 78, 74, 85, 76, 1, 0, 0, 0, 0,
       0, 0, 0 >>

Captures == { LimitOrderMessageCapture, LogonRequestPacketCapture }

(* Every recorded packet reads, reads whole, and writes back unchanged *)
CapturesRoundTrip ==
    \A bytes \in Captures :
        LET read == DecodeClientPacket(bytes)
        IN  /\ read.ok
            /\ read.rest = << >>
            /\ EncodeClientPacket(read.value) = bytes

(* Every recorded packet is bytes *)
CapturesAreBytes == \A bytes \in Captures : \A i \in 1 .. Len(bytes) : bytes[i] \in Byte

LimitOrderMessageCaptureHolds ==
    [ clientRakeTcpMessage |-> << [ clientPayload |-> [ tag |-> 54,
                                                        body |-> [ unsequencedMessage |-> [ tag |-> 76,
                                                                                            body |-> [ limitOrderPresenceBits |-> 512,
                                                                                                       clOrdId |-> <<4, 0, 0, 0, 0, 0, 0, 0>>,
                                                                                                       orderQty |-> <<100, 0, 0, 0>>,
                                                                                                       limitOrderBitFields |-> <<17, 1, 0, 0>>,
                                                                                                       symbolId |-> <<4, 11>>,
                                                                                                       price |-> <<0, 73, 217, 113, 2, 0, 0, 0>>,
                                                                                                       limitOrderSelfMatchScope |-> << >>,
                                                                                                       limitOrderSelfMatchInstruction |-> << >>,
                                                                                                       limitOrderPriceSlideInstruction |-> << >>,
                                                                                                       limitOrderMinQty |-> << >>,
                                                                                                       limitOrderMaxFloorQty |-> << >>,
                                                                                                       limitOrderMaxReplenishQtyRange |-> << >>,
                                                                                                       limitOrderMaxReplenishTimeRange |-> << >>,
                                                                                                       limitOrderReferencePriceTarget |-> << >>,
                                                                                                       limitOrderExpireTime |-> << >>,
                                                                                                       limitOrderUserData |-> << <<80, 79, 28, 1, 102, 222, 171, 0>> >>,
                                                                                                       limitOrderMpid |-> << >>,
                                                                                                       limitOrderMemberGroup |-> << >>,
                                                                                                       limitOrderLocateBroker |-> << >> ] ] ] ] ] >> ]

LogonRequestPacketCaptureHolds ==
    [ clientRakeTcpMessage |-> << [ clientPayload |-> [ tag |-> 53,
                                                        body |-> [ session |-> <<0, 0, 0, 0, 0, 0, 0, 0>>,
                                                                   senderComp |-> <<79, 69, 77, 65, 78, 74, 85, 76>>,
                                                                   token |-> <<79, 69, 77, 65, 78, 74, 85, 76>>,
                                                                   nextSequenceNumber |-> <<1, 0, 0, 0, 0, 0, 0, 0>> ] ] ] >> ]

(* Every recorded packet holds what the model's parser reads from it, apart from this module *)
CapturesHoldValues ==
    /\ DecodeClientPacket(LimitOrderMessageCapture).value = LimitOrderMessageCaptureHolds
    /\ DecodeClientPacket(LogonRequestPacketCapture).value = LogonRequestPacketCaptureHolds

=============================================================================

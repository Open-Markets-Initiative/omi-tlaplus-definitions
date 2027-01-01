-------- MODULE CfeFutures_BinaryOrderEntry_v1_0_Exchange_Captures ---------
(***************************************************************************)
(* Recorded Chicago Board Options Exchange Futures Binary Order Entry v1.0 *)
(* packets, as the bytes they were captured as. Each one decodes, consumes *)
(* the whole packet, encodes back to exactly the bytes it was read from,   *)
(* and holds the values another reader of the same model takes from those  *)
(* bytes.                                                                  *)
(***************************************************************************)
EXTENDS CfeFutures_BinaryOrderEntry_v1_0_Exchange

QuoteUpdateAcknowledgementCapture ==
    << 176, 227, 53, 0, 235, 5, 1, 0, 0, 0, 0, 0, 144, 210, 55, 36,
       128, 80, 130, 22, 49, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0,
       0, 0, 0, 0, 89, 47, 55, 36, 128, 80, 130, 22, 1, 139, 196, 138,
       7, 126, 123, 43, 2, 65, 0 >>

ServerHeartbeatCapture ==
    << 176, 227, 10, 0, 248, 1, 0, 0, 0, 0, 0, 0 >>

Captures == { QuoteUpdateAcknowledgementCapture, ServerHeartbeatCapture }

(* Every recorded packet reads, reads whole, and writes back unchanged *)
CapturesRoundTrip ==
    \A bytes \in Captures :
        LET read == DecodeExchangePacket(bytes)
        IN  /\ read.ok
            /\ read.rest = << >>
            /\ EncodeExchangePacket(read.value) = bytes

(* Every recorded packet is bytes *)
CapturesAreBytes == \A bytes \in Captures : \A i \in 1 .. Len(bytes) : bytes[i] \in Byte

(* The model's parser reads no value from these, which are held to the bytes that lie there: Reserved Field *)

QuoteUpdateAcknowledgementCaptureHolds ==
    [ startOfMessage |-> <<176, 227>>,
      messageLength |-> <<53, 0>>,
      matchingUnit |-> <<1>>,
      reservedField |-> <<0>>,
      sequenceNumber |-> <<0, 0, 0, 0>>,
      exchangeMessage |-> [ tag |-> 1515,
                            body |-> [ transactionTime |-> <<144, 210, 55, 36, 128, 80, 130, 22>>,
                                       quoteUpdateId |-> <<49, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0>>,
                                       requestReceivedTime |-> <<89, 47, 55, 36, 128, 80, 130, 22>>,
                                       quoteUpdateAcknowledgementGroup |-> << [ orderId |-> <<139, 196, 138, 7, 126, 123, 43, 2>>,
                                                                                quoteResult |-> <<65>>,
                                                                                subLiquidityIndicator |-> <<0>> ] >> ] ] ]

ServerHeartbeatCaptureHolds ==
    [ startOfMessage |-> <<176, 227>>,
      messageLength |-> <<10, 0>>,
      matchingUnit |-> <<0>>,
      reservedField |-> <<0>>,
      sequenceNumber |-> <<0, 0, 0, 0>>,
      exchangeMessage |-> [ tag |-> 504, body |-> [empty |-> 0] ] ]

(* Every recorded packet holds what the model's parser reads from it, apart from this module *)
CapturesHoldValues ==
    /\ DecodeExchangePacket(QuoteUpdateAcknowledgementCapture).value = QuoteUpdateAcknowledgementCaptureHolds
    /\ DecodeExchangePacket(ServerHeartbeatCapture).value = ServerHeartbeatCaptureHolds

=============================================================================

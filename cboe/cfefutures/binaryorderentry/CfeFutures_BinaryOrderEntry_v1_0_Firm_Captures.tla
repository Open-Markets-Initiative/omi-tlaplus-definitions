---------- MODULE CfeFutures_BinaryOrderEntry_v1_0_Firm_Captures -----------
(***************************************************************************)
(* Recorded Chicago Board Options Exchange Futures Binary Order Entry v1.0 *)
(* packets, as the bytes they were captured as. Each one decodes, consumes *)
(* the whole packet, encodes back to exactly the bytes it was read from,   *)
(* and holds the values another reader of the same model takes from those  *)
(* bytes.                                                                  *)
(***************************************************************************)
EXTENDS CfeFutures_BinaryOrderEntry_v1_0_Firm

ClientHeartbeatCapture ==
    << 176, 227, 10, 0, 3, 0, 0, 0, 0, 0, 0, 0 >>

QuoteUpdateCapture ==
    << 176, 227, 99, 0, 238, 3, 0, 0, 20, 0, 0, 0, 49, 0, 0, 0,
       0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 79, 77, 73, 32,
       0, 0, 0, 0, 0, 0, 0, 0, 79, 77, 73, 49, 50, 51, 52, 53,
       0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 67, 50, 78, 79, 77, 73,
       32, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0,
       1, 48, 48, 48, 51, 100, 90, 49, 78, 24, 222, 4, 0, 0, 0, 0,
       0, 2, 0, 0, 0 >>

Captures == { ClientHeartbeatCapture, QuoteUpdateCapture }

(* Every recorded packet reads, reads whole, and writes back unchanged *)
CapturesRoundTrip ==
    \A bytes \in Captures :
        LET read == DecodeFirmPacket(bytes)
        IN  /\ read.ok
            /\ read.rest = << >>
            /\ EncodeFirmPacket(read.value) = bytes

(* Every recorded packet is bytes *)
CapturesAreBytes == \A bytes \in Captures : \A i \in 1 .. Len(bytes) : bytes[i] \in Byte

(* The model's parser reads no value from these, which are held to the bytes that lie there: Reserved Field *)

ClientHeartbeatCaptureHolds ==
    [ startOfMessage |-> <<176, 227>>,
      messageLength |-> <<10, 0>>,
      matchingUnit |-> <<0>>,
      reservedField |-> <<0>>,
      sequenceNumber |-> <<0, 0, 0, 0>>,
      firmMessage |-> [ tag |-> 3, body |-> [empty |-> 0] ] ]

QuoteUpdateCaptureHolds ==
    [ startOfMessage |-> <<176, 227>>,
      messageLength |-> <<99, 0>>,
      matchingUnit |-> <<0>>,
      reservedField |-> <<0>>,
      sequenceNumber |-> <<20, 0, 0, 0>>,
      firmMessage |-> [ tag |-> 1006,
                        body |-> [ quoteUpdateId |-> <<49, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0>>,
                                   clearingFirm |-> <<79, 77, 73, 32>>,
                                   clearingAccount |-> <<0, 0, 0, 0>>,
                                   cmtaNumber |-> <<0, 0, 0, 0>>,
                                   account |-> <<79, 77, 73, 49, 50, 51, 52, 53, 0, 0, 0, 0, 0, 0, 0, 0>>,
                                   customGroupId |-> <<0, 0>>,
                                   capacity |-> <<67>>,
                                   ctiCode |-> <<50>>,
                                   manualOrderIndicator |-> <<78>>,
                                   oeoId |-> <<79, 77, 73, 32, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0>>,
                                   sizeModifier |-> <<0>>,
                                   quoteUpdateGroup |-> << [ quoteSymbol |-> <<48, 48, 48, 51, 100, 90>>,
                                                             side |-> <<49>>,
                                                             openClose |-> <<78>>,
                                                             price |-> <<24, 222, 4, 0, 0, 0, 0, 0>>,
                                                             orderQty |-> <<2, 0, 0, 0>> ] >> ] ] ]

(* Every recorded packet holds what the model's parser reads from it, apart from this module *)
CapturesHoldValues ==
    /\ DecodeFirmPacket(ClientHeartbeatCapture).value = ClientHeartbeatCaptureHolds
    /\ DecodeFirmPacket(QuoteUpdateCapture).value = QuoteUpdateCaptureHolds

=============================================================================

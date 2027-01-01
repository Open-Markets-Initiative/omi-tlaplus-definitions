------------------ MODULE IexEquities_Tops_v1_56_Captures ------------------
(***************************************************************************)
(* Recorded Investors Exchange Top Of Book v1.56 packets, as the bytes     *)
(* they were captured as. Each one decodes, consumes the whole packet,     *)
(* encodes back to exactly the bytes it was read from, and holds the       *)
(* values another reader of the same model takes from those bytes.         *)
(***************************************************************************)
EXTENDS IexEquities_Tops_v1_56

QuoteUpdateMessageCapture ==
    << 1, 0, 2, 128, 1, 0, 0, 0, 0, 0, 59, 68, 44, 0, 1, 0,
       124, 171, 5, 0, 0, 0, 0, 0, 254, 32, 0, 0, 0, 0, 0, 0,
       245, 171, 227, 222, 32, 186, 241, 20, 42, 0, 81, 64, 73, 238, 47, 222,
       32, 186, 241, 20, 90, 73, 69, 88, 84, 32, 32, 32, 0, 0, 0, 0,
       0, 0, 0, 0, 0, 0, 0, 0, 16, 39, 0, 0, 0, 0, 0, 0,
       100, 0, 0, 0 >>

TradeReportMessageCapture ==
    << 1, 0, 2, 128, 1, 0, 0, 0, 0, 0, 59, 68, 44, 0, 1, 0,
       52, 173, 5, 0, 0, 0, 0, 0, 8, 33, 0, 0, 0, 0, 0, 0,
       236, 110, 2, 48, 40, 186, 241, 20, 42, 0, 84, 64, 13, 160, 211, 47,
       40, 186, 241, 20, 90, 73, 69, 88, 84, 32, 32, 32, 100, 0, 0, 0,
       16, 39, 0, 0, 0, 0, 0, 0, 230, 164, 4, 0, 0, 0, 0, 0,
       0, 0, 0, 0 >>

Captures == { QuoteUpdateMessageCapture, TradeReportMessageCapture }

(* Every recorded packet reads, reads whole, and writes back unchanged *)
CapturesRoundTrip ==
    \A bytes \in Captures :
        LET read == DecodePacket(bytes)
        IN  /\ read.ok
            /\ read.rest = << >>
            /\ EncodePacket(read.value) = bytes

(* Every recorded packet is bytes *)
CapturesAreBytes == \A bytes \in Captures : \A i \in 1 .. Len(bytes) : bytes[i] \in Byte

(* The model's parser reads no value from these, which are held to the bytes that lie there: Reserved, Reserved 4 *)

QuoteUpdateMessageCaptureHolds ==
    [ version |-> <<1>>,
      reserved |-> <<0>>,
      messageProtocolId |-> <<2, 128>>,
      channelId |-> <<1, 0, 0, 0>>,
      sessionId |-> <<0, 0, 59, 68>>,
      streamOffset |-> <<124, 171, 5, 0, 0, 0, 0, 0>>,
      firstMessageSequenceNumber |-> <<254, 32, 0, 0, 0, 0, 0, 0>>,
      sendTime |-> <<245, 171, 227, 222, 32, 186, 241, 20>>,
      message |-> << [ messageData |-> [ tag |-> 81,
                                         body |-> [ quoteUpdateFlags |-> <<64>>,
                                                    timestamp |-> <<73, 238, 47, 222, 32, 186, 241, 20>>,
                                                    symbol |-> <<90, 73, 69, 88, 84, 32, 32, 32>>,
                                                    bidSize |-> <<0, 0, 0, 0>>,
                                                    bidPrice |-> <<0, 0, 0, 0, 0, 0, 0, 0>>,
                                                    askPrice |-> <<16, 39, 0, 0, 0, 0, 0, 0>>,
                                                    askSize |-> <<100, 0, 0, 0>> ] ] ] >> ]

TradeReportMessageCaptureHolds ==
    [ version |-> <<1>>,
      reserved |-> <<0>>,
      messageProtocolId |-> <<2, 128>>,
      channelId |-> <<1, 0, 0, 0>>,
      sessionId |-> <<0, 0, 59, 68>>,
      streamOffset |-> <<52, 173, 5, 0, 0, 0, 0, 0>>,
      firstMessageSequenceNumber |-> <<8, 33, 0, 0, 0, 0, 0, 0>>,
      sendTime |-> <<236, 110, 2, 48, 40, 186, 241, 20>>,
      message |-> << [ messageData |-> [ tag |-> 84,
                                         body |-> [ saleConditionFlags |-> <<64>>,
                                                    timestamp |-> <<13, 160, 211, 47, 40, 186, 241, 20>>,
                                                    symbol |-> <<90, 73, 69, 88, 84, 32, 32, 32>>,
                                                    size |-> <<100, 0, 0, 0>>,
                                                    price |-> <<16, 39, 0, 0, 0, 0, 0, 0>>,
                                                    tradeId |-> <<230, 164, 4, 0, 0, 0, 0, 0>>,
                                                    reserved4 |-> <<0, 0, 0, 0>> ] ] ] >> ]

(* Every recorded packet holds what the model's parser reads from it, apart from this module *)
CapturesHoldValues ==
    /\ DecodePacket(QuoteUpdateMessageCapture).value = QuoteUpdateMessageCaptureHolds
    /\ DecodePacket(TradeReportMessageCapture).value = TradeReportMessageCaptureHolds

=============================================================================

------------- MODULE Cme_Globex_Mdp3_v1_12_ClientTcp_Captures --------------
(***************************************************************************)
(* Recorded CME Group Market Data Platform 3 v1.12 packets, as the bytes   *)
(* they were captured as. Each one decodes, consumes the whole packet,     *)
(* encodes back to exactly the bytes it was read from, and holds the       *)
(* values another reader of the same model takes from those bytes.         *)
(***************************************************************************)
EXTENDS Cme_Globex_Mdp3_v1_12_ClientTcp

MarketDataRequestCapture ==
    << 254, 202, 4, 0, 0, 0, 64, 44, 70, 123, 231, 194, 162, 22, 25, 0,
       5, 0, 205, 0, 2, 0, 0, 0, 3, 0, 0, 0, 1, 6, 0, 0,
       4, 0, 1, 120, 120, 180, 0 >>

SecurityListRequestCapture ==
    << 254, 202, 2, 0, 0, 0, 160, 253, 89, 85, 225, 194, 162, 22, 29, 0,
       5, 0, 208, 0, 2, 0, 0, 0, 1, 0, 0, 0, 1, 6, 0, 0,
       4, 0, 2, 120, 120, 180, 0, 157, 120, 180, 0 >>

SecurityStatusRequestCapture ==
    << 254, 202, 3, 0, 0, 0, 60, 154, 91, 102, 225, 194, 162, 22, 29, 0,
       5, 0, 209, 0, 2, 0, 0, 0, 2, 0, 0, 0, 1, 6, 0, 0,
       4, 0, 2, 120, 120, 180, 0, 157, 120, 180, 0 >>

SubscriberHeartbeatCapture ==
    << 254, 202, 6, 0, 0, 0, 192, 196, 87, 160, 242, 194, 162, 22, 10, 0,
       0, 0, 210, 0, 2, 0, 0, 0 >>

Captures == { MarketDataRequestCapture, SecurityListRequestCapture, SecurityStatusRequestCapture, SubscriberHeartbeatCapture }

(* Every recorded packet reads, reads whole, and writes back unchanged *)
CapturesRoundTrip ==
    \A bytes \in Captures :
        LET read == DecodeClientTcpPacket(bytes)
        IN  /\ read.ok
            /\ read.rest = << >>
            /\ EncodeClientTcpPacket(read.value) = bytes

(* Every recorded packet is bytes *)
CapturesAreBytes == \A bytes \in Captures : \A i \in 1 .. Len(bytes) : bytes[i] \in Byte

MarketDataRequestCaptureHolds ==
    [ clientTcpFrame |-> << [ clientTechnicalHeader |-> [ encodingType |-> <<254, 202>>,
                                                          messageSequenceNumber |-> <<4, 0, 0, 0>>,
                                                          tcpSendingTime |-> <<64, 44, 70, 123, 231, 194, 162, 22>> ],
                              blockLength |-> <<5, 0>>,
                              schemaId |-> <<2, 0>>,
                              version |-> <<0, 0>>,
                              clientPayload |-> [ tag |-> 205,
                                                  body |-> [ mdReqId |-> <<3, 0, 0, 0>>,
                                                             subscriptionReqType |-> <<1>>,
                                                             requestedSecurityGroups |-> [ blockLength |-> <<6, 0>>, requestedSecurityGroup |-> << >> ],
                                                             relatedSymbolGroups |-> [ blockLength |-> <<4, 0>>,
                                                                                       relatedSymbolGroup |-> << [ securityId |-> <<120, 120, 180, 0>> ] >> ] ] ] ] >> ]

SecurityListRequestCaptureHolds ==
    [ clientTcpFrame |-> << [ clientTechnicalHeader |-> [ encodingType |-> <<254, 202>>,
                                                          messageSequenceNumber |-> <<2, 0, 0, 0>>,
                                                          tcpSendingTime |-> <<160, 253, 89, 85, 225, 194, 162, 22>> ],
                              blockLength |-> <<5, 0>>,
                              schemaId |-> <<2, 0>>,
                              version |-> <<0, 0>>,
                              clientPayload |-> [ tag |-> 208,
                                                  body |-> [ mdReqId |-> <<1, 0, 0, 0>>,
                                                             subscriptionReqType |-> <<1>>,
                                                             requestedSecurityGroups |-> [ blockLength |-> <<6, 0>>, requestedSecurityGroup |-> << >> ],
                                                             relatedSymbolGroups |-> [ blockLength |-> <<4, 0>>,
                                                                                       relatedSymbolGroup |-> << [ securityId |-> <<120, 120, 180, 0>> ], [ securityId |-> <<157, 120, 180, 0>> ] >> ] ] ] ] >> ]

SecurityStatusRequestCaptureHolds ==
    [ clientTcpFrame |-> << [ clientTechnicalHeader |-> [ encodingType |-> <<254, 202>>,
                                                          messageSequenceNumber |-> <<3, 0, 0, 0>>,
                                                          tcpSendingTime |-> <<60, 154, 91, 102, 225, 194, 162, 22>> ],
                              blockLength |-> <<5, 0>>,
                              schemaId |-> <<2, 0>>,
                              version |-> <<0, 0>>,
                              clientPayload |-> [ tag |-> 209,
                                                  body |-> [ mdReqId |-> <<2, 0, 0, 0>>,
                                                             subscriptionReqType |-> <<1>>,
                                                             requestedSecurityGroups |-> [ blockLength |-> <<6, 0>>, requestedSecurityGroup |-> << >> ],
                                                             relatedSymbolGroups |-> [ blockLength |-> <<4, 0>>,
                                                                                       relatedSymbolGroup |-> << [ securityId |-> <<120, 120, 180, 0>> ], [ securityId |-> <<157, 120, 180, 0>> ] >> ] ] ] ] >> ]

SubscriberHeartbeatCaptureHolds ==
    [ clientTcpFrame |-> << [ clientTechnicalHeader |-> [ encodingType |-> <<254, 202>>,
                                                          messageSequenceNumber |-> <<6, 0, 0, 0>>,
                                                          tcpSendingTime |-> <<192, 196, 87, 160, 242, 194, 162, 22>> ],
                              blockLength |-> <<0, 0>>,
                              schemaId |-> <<2, 0>>,
                              version |-> <<0, 0>>,
                              clientPayload |-> [ tag |-> 210, body |-> [empty |-> 0] ] ] >> ]

(* Every recorded packet holds what the model's parser reads from it, apart from this module *)
CapturesHoldValues ==
    /\ DecodeClientTcpPacket(MarketDataRequestCapture).value = MarketDataRequestCaptureHolds
    /\ DecodeClientTcpPacket(SecurityListRequestCapture).value = SecurityListRequestCaptureHolds
    /\ DecodeClientTcpPacket(SecurityStatusRequestCapture).value = SecurityStatusRequestCaptureHolds
    /\ DecodeClientTcpPacket(SubscriberHeartbeatCapture).value = SubscriberHeartbeatCaptureHolds

=============================================================================

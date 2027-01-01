------------ MODULE Spectra_FutInfoIncremental_v8_0_0_Captures -------------
(***************************************************************************)
(* Recorded Moscow Exchange SIMBA Spectra Futures Instrument Incremental   *)
(* v8.0.0 packets, as the bytes they were captured as. Each one decodes,   *)
(* consumes the whole packet, encodes back to exactly the bytes it was     *)
(* read from, and holds the values another reader of the same model takes  *)
(* from those bytes.                                                       *)
(***************************************************************************)
EXTENDS Spectra_FutInfoIncremental_v8_0_0

HeartbeatMessageCapture ==
    << 173, 19, 0, 0, 36, 0, 9, 0, 46, 91, 238, 55, 108, 200, 175, 24,
       0, 0, 0, 0, 0, 0, 0, 0, 255, 255, 255, 255, 0, 0, 1, 0,
       68, 77, 8, 0 >>

SecurityGroupStatusMessageCapture ==
    << 175, 19, 0, 0, 74, 0, 9, 0, 156, 87, 154, 9, 121, 200, 175, 24,
       0, 0, 0, 0, 0, 0, 0, 0, 255, 255, 255, 255, 38, 0, 22, 0,
       68, 77, 8, 0, 13, 0, 0, 0, 0, 0, 0, 0, 8, 0, 0, 0,
       0, 4, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 238, 27, 0,
       0, 18, 0, 0, 222, 8, 121, 200, 175, 24 >>

SecurityMassStatusMessageCapture ==
    << 19, 21, 0, 0, 50, 0, 9, 0, 112, 118, 95, 95, 122, 200, 175, 24,
       0, 0, 0, 0, 0, 0, 0, 0, 255, 255, 255, 255, 0, 0, 19, 0,
       68, 77, 8, 0, 5, 0, 2, 0, 214, 55, 118, 0, 122, 4, 13, 121,
       0, 122 >>

TradingSessionStatusMessageCapture ==
    << 17, 21, 0, 0, 84, 0, 9, 0, 249, 48, 251, 46, 121, 200, 175, 24,
       0, 0, 0, 0, 0, 0, 0, 0, 255, 255, 255, 255, 48, 0, 26, 0,
       68, 77, 8, 0, 0, 6, 20, 201, 212, 250, 71, 0, 64, 171, 194, 203,
       212, 250, 71, 0, 5, 138, 29, 0, 0, 2, 68, 3, 233, 2, 0, 0,
       0, 0, 0, 0, 128, 156, 172, 201, 212, 250, 71, 0, 64, 171, 194, 203,
       212, 250, 71, 0 >>

Captures == { HeartbeatMessageCapture, SecurityGroupStatusMessageCapture, SecurityMassStatusMessageCapture, TradingSessionStatusMessageCapture }

(* Every recorded packet reads, reads whole, and writes back unchanged *)
CapturesRoundTrip ==
    \A bytes \in Captures :
        LET read == DecodeUdpPacket(bytes)
        IN  /\ read.ok
            /\ read.rest = << >>
            /\ EncodeUdpPacket(read.value) = bytes

(* Every recorded packet is bytes *)
CapturesAreBytes == \A bytes \in Captures : \A i \in 1 .. Len(bytes) : bytes[i] \in Byte

HeartbeatMessageCaptureHolds ==
    [ marketDataPacketHeader |-> [ msgSeqNum |-> <<173, 19, 0, 0>>,
                                   msgSize |-> <<36, 0>>,
                                   msgFlags |-> <<9, 0>>,
                                   sendingTime |-> <<46, 91, 238, 55, 108, 200, 175, 24>> ],
      incrementalPacketHeader |-> [ transactTime |-> <<0, 0, 0, 0, 0, 0, 0, 0>>,
                                    exchangeTradingSessionIdOptional |-> <<255, 255, 255, 255>> ],
      message |-> << [ blockLength |-> <<0, 0>>,
                       schemaId |-> <<68, 77>>,
                       version |-> <<8, 0>>,
                       payload |-> [ tag |-> 1, body |-> [empty |-> 0] ] ] >> ]

SecurityGroupStatusMessageCaptureHolds ==
    [ marketDataPacketHeader |-> [ msgSeqNum |-> <<175, 19, 0, 0>>,
                                   msgSize |-> <<74, 0>>,
                                   msgFlags |-> <<9, 0>>,
                                   sendingTime |-> <<156, 87, 154, 9, 121, 200, 175, 24>> ],
      incrementalPacketHeader |-> [ transactTime |-> <<0, 0, 0, 0, 0, 0, 0, 0>>,
                                    exchangeTradingSessionIdOptional |-> <<255, 255, 255, 255>> ],
      message |-> << [ blockLength |-> <<38, 0>>,
                       schemaId |-> <<68, 77>>,
                       version |-> <<8, 0>>,
                       payload |-> [ tag |-> 22,
                                     body |-> [ securityGroupId |-> <<13, 0, 0, 0, 0, 0, 0, 0>>,
                                                haltType |-> <<8>>,
                                                tradeModeMask |-> <<0, 0, 0, 0>>,
                                                groupMaskOptional |-> <<4, 0, 0, 0, 0, 0, 0, 0>>,
                                                sectionIdOptional |-> <<0, 0, 0, 0>>,
                                                baseContractIdOptional |-> <<238, 27, 0, 0>>,
                                                securityTradingStatus |-> <<18>>,
                                                statusChangeTime |-> <<0, 0, 222, 8, 121, 200, 175, 24>> ] ] ] >> ]

SecurityMassStatusMessageCaptureHolds ==
    [ marketDataPacketHeader |-> [ msgSeqNum |-> <<19, 21, 0, 0>>,
                                   msgSize |-> <<50, 0>>,
                                   msgFlags |-> <<9, 0>>,
                                   sendingTime |-> <<112, 118, 95, 95, 122, 200, 175, 24>> ],
      incrementalPacketHeader |-> [ transactTime |-> <<0, 0, 0, 0, 0, 0, 0, 0>>,
                                    exchangeTradingSessionIdOptional |-> <<255, 255, 255, 255>> ],
      message |-> << [ blockLength |-> <<0, 0>>,
                       schemaId |-> <<68, 77>>,
                       version |-> <<8, 0>>,
                       payload |-> [ tag |-> 19,
                                     body |-> [ relatedSymGroups |-> [ blockLength |-> <<5, 0>>,
                                                                       relatedSymGroup |-> << [ securityId |-> <<214, 55, 118, 0>>, securityTradingStatus |-> <<122>> ],
                                                                                              [ securityId |-> <<4, 13, 121, 0>>, securityTradingStatus |-> <<122>> ] >> ] ] ] ] >> ]

TradingSessionStatusMessageCaptureHolds ==
    [ marketDataPacketHeader |-> [ msgSeqNum |-> <<17, 21, 0, 0>>,
                                   msgSize |-> <<84, 0>>,
                                   msgFlags |-> <<9, 0>>,
                                   sendingTime |-> <<249, 48, 251, 46, 121, 200, 175, 24>> ],
      incrementalPacketHeader |-> [ transactTime |-> <<0, 0, 0, 0, 0, 0, 0, 0>>,
                                    exchangeTradingSessionIdOptional |-> <<255, 255, 255, 255>> ],
      message |-> << [ blockLength |-> <<48, 0>>,
                       schemaId |-> <<68, 77>>,
                       version |-> <<8, 0>>,
                       payload |-> [ tag |-> 26,
                                     body |-> [ tradSesOpenTime |-> <<0, 6, 20, 201, 212, 250, 71, 0>>,
                                                tradSesCloseTime |-> <<64, 171, 194, 203, 212, 250, 71, 0>>,
                                                tradingSessionId |-> <<5>>,
                                                exchangeTradingSessionIdInt32NullOptional |-> <<138, 29, 0, 0>>,
                                                tradSesStatus |-> <<2>>,
                                                marketSegmentId |-> <<68>>,
                                                tradSesEvent |-> <<3>>,
                                                tradePeriodId |-> <<233, 2, 0, 0, 0, 0, 0, 0>>,
                                                settlSessBegin |-> <<128, 156, 172, 201, 212, 250, 71, 0>>,
                                                clrSessBegin |-> <<64, 171, 194, 203, 212, 250, 71, 0>> ] ] ] >> ]

(* Every recorded packet holds what the model's parser reads from it, apart from this module *)
CapturesHoldValues ==
    /\ DecodeUdpPacket(HeartbeatMessageCapture).value = HeartbeatMessageCaptureHolds
    /\ DecodeUdpPacket(SecurityGroupStatusMessageCapture).value = SecurityGroupStatusMessageCaptureHolds
    /\ DecodeUdpPacket(SecurityMassStatusMessageCapture).value = SecurityMassStatusMessageCaptureHolds
    /\ DecodeUdpPacket(TradingSessionStatusMessageCapture).value = TradingSessionStatusMessageCaptureHolds

=============================================================================

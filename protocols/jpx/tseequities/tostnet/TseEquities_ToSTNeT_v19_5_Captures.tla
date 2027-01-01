---------------- MODULE TseEquities_ToSTNeT_v19_5_Captures -----------------
(***************************************************************************)
(* Recorded Japan Exchange Group ToSTNeT v19.5 packets, as the bytes they  *)
(* were captured as. Each one decodes, consumes the whole packet, encodes  *)
(* back to exactly the bytes it was read from, and holds the values        *)
(* another reader of the same model takes from those bytes.                *)
(***************************************************************************)
EXTENDS TseEquities_ToSTNeT_v19_5

ControlMessageCapture ==
    << 17, 32, 32, 32, 32, 53, 52, 48, 52, 49, 48, 48, 57, 56, 48, 50,
       54, 54, 57, 48, 53, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32,
       32, 32, 32, 32, 32, 32, 32, 32, 18, 76, 67, 32, 32, 49, 32, 49,
       52, 51, 48, 32, 32, 17 >>

ToSTNeTByIssueInformationMessageCapture ==
    << 17, 32, 32, 32, 49, 49, 54, 48, 52, 49, 48, 48, 57, 56, 48, 48,
       55, 52, 49, 48, 48, 49, 48, 48, 48, 49, 49, 49, 32, 32, 32, 32,
       32, 32, 32, 57, 48, 50, 50, 32, 18, 84, 73, 32, 32, 49, 32, 32,
       32, 32, 32, 32, 32, 32, 32, 32, 32, 48, 32, 32, 32, 32, 32, 32,
       51, 57, 48, 56, 48, 48, 48, 48, 43, 49, 52, 51, 48, 48, 48, 48,
       48, 32, 32, 32, 32, 48, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32,
       32, 49, 48, 48, 48, 32, 32, 32, 32, 32, 32, 32, 32, 51, 57, 48,
       56, 48, 48, 17 >>

Captures == { ControlMessageCapture, ToSTNeTByIssueInformationMessageCapture }

(* Every recorded packet reads, reads whole, and writes back unchanged *)
CapturesRoundTrip ==
    \A bytes \in Captures :
        LET read == DecodeUdpPacket(bytes)
        IN  /\ read.ok
            /\ read.rest = << >>
            /\ EncodeUdpPacket(read.value) = bytes

(* Every recorded packet is bytes *)
CapturesAreBytes == \A bytes \in Captures : \A i \in 1 .. Len(bytes) : bytes[i] \in Byte

ControlMessageCaptureHolds ==
    [ startOfMessage |-> <<17>>,
      serviceHeader |-> [ messageLength |-> <<32, 32, 32, 32, 53, 52>>,
                          messageSerialNo |-> [ multicastGroupNumber |-> <<48, 52, 49>>,
                                                sequenceNumber |-> <<48, 48, 57, 56, 48, 50, 54, 54>> ],
                          messageType |-> [ messageTypeLargeClassification |-> 57, messageTypeMediumClassification |-> <<48, 53>> ],
                          exchangeCode |-> <<32>>,
                          sessionDistinction |-> <<32, 32>>,
                          issueClassificationMediumClassification |-> <<32, 32>>,
                          issueCode |-> [ tag |-> 8224,
                                          body |-> [ blankIssueCode |-> <<32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32>> ] ] ],
      separationBetweenServiceHeaderAndDataSection |-> <<18>>,
      tagInformation |-> << [ payload |-> [ tag |-> 19523,
                                            body |-> [ reserved2 |-> <<32, 32>>,
                                                       testModeFlag |-> <<49>>,
                                                       startEndFlag |-> <<32>>,
                                                       time |-> <<49, 52, 51, 48, 32, 32>> ] ],
                              separationOfTag |-> <<17>> ] >> ]

ToSTNeTByIssueInformationMessageCaptureHolds ==
    [ startOfMessage |-> <<17>>,
      serviceHeader |-> [ messageLength |-> <<32, 32, 32, 49, 49, 54>>,
                          messageSerialNo |-> [ multicastGroupNumber |-> <<48, 52, 49>>,
                                                sequenceNumber |-> <<48, 48, 57, 56, 48, 48, 55, 52>> ],
                          messageType |-> [ messageTypeLargeClassification |-> 49, messageTypeMediumClassification |-> <<48, 48>> ],
                          exchangeCode |-> <<49>>,
                          sessionDistinction |-> <<48, 48>>,
                          issueClassificationMediumClassification |-> <<49, 49>>,
                          issueCode |-> [ tag |-> 12337,
                                          body |-> [ stockSpace |-> <<32, 32, 32, 32, 32, 32, 32>>,
                                                     stockProperNameCode |-> <<57, 48, 50, 50>>,
                                                     stockReservedCode |-> <<32>> ] ] ],
      separationBetweenServiceHeaderAndDataSection |-> <<18>>,
      tagInformation |-> << [ payload |-> [ tag |-> 21577,
                                            body |-> [ reserved2 |-> <<32, 32>>,
                                                       marketIdentificationFlag |-> <<49>>,
                                                       tradingHalt |-> [ stateFlag |-> <<32, 32>>, time |-> <<32, 32, 32, 32, 32, 32>> ],
                                                       transactionIdentificationFlag |-> <<32>>,
                                                       price |-> [ priceCode |-> <<32, 32>>,
                                                                   lotSizeUnitFlag |-> <<48>>,
                                                                   priceValue |-> <<32, 32, 32, 32, 32, 32, 51, 57, 48, 56, 48, 48, 48, 48>>,
                                                                   sign |-> <<43>>,
                                                                   preciseTime |-> <<49, 52, 51, 48, 48, 48, 48, 48, 32, 32, 32, 32>> ],
                                                       tradingVolume |-> [ tradingVolumeTurnoverUnitFlag |-> <<48>>,
                                                                           tradingVolumeValue |-> <<32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 32, 49, 48, 48>> ],
                                                       turnover |-> [ tradingVolumeTurnoverUnitFlag |-> <<48>>,
                                                                      turnoverValue |-> <<32, 32, 32, 32, 32, 32, 32, 32, 51, 57, 48, 56, 48, 48>> ] ] ],
                              separationOfTag |-> <<17>> ] >> ]

(* Every recorded packet holds what the model's parser reads from it, apart from this module *)
CapturesHoldValues ==
    /\ DecodeUdpPacket(ControlMessageCapture).value = ControlMessageCaptureHolds
    /\ DecodeUdpPacket(ToSTNeTByIssueInformationMessageCapture).value = ToSTNeTByIssueInformationMessageCaptureHolds

=============================================================================

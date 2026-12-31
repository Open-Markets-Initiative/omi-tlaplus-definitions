-------- MODULE Cboe_TitaniumConsolidated_Indices_v1_4_13_Captures ---------
(***************************************************************************)
(* Recorded Chicago Board Options Exchange Global Indices Feed v1.4.13     *)
(* packets, as the bytes they were captured as. Each one decodes, consumes *)
(* the whole packet, encodes back to exactly the bytes it was read from,   *)
(* and holds the values another reader of the same model takes from those  *)
(* bytes.                                                                  *)
(***************************************************************************)
EXTENDS Cboe_TitaniumConsolidated_Indices_v1_4_13

ContributorValueMessageCapture ==
    << 1, 0, 48, 0, 0, 1, 155, 39, 90, 123, 201, 1, 0, 50, 156, 123,
       0, 32, 23, 88, 0, 50, 156, 123, 0, 0, 1, 155, 39, 90, 123, 192,
       8, 77, 83, 84, 80, 56, 53, 78, 69, 1, 51, 252, 1, 15, 19, 19 >>

HeartbeatMessageCapture ==
    << 1, 0, 24, 0, 0, 1, 155, 39, 90, 127, 197, 1, 0, 9, 236, 81,
       0, 8, 16, 48, 0, 9, 236, 81 >>

IndexDefinitionMessageCapture ==
    << 1, 0, 236, 0, 0, 1, 155, 39, 90, 218, 104, 4, 0, 5, 7, 98,
       0, 55, 26, 68, 0, 5, 7, 98, 0, 0, 0, 165, 0, 0, 7, 152,
       7, 66, 85, 75, 50, 53, 48, 78, 11, 67, 98, 111, 101, 32, 85, 75,
       32, 50, 53, 48, 10, 50, 48, 50, 53, 45, 49, 50, 45, 49, 54, 1,
       67, 79, 1, 3, 67, 71, 73, 0, 55, 26, 68, 0, 5, 7, 99, 0,
       0, 0, 166, 0, 0, 7, 152, 7, 66, 85, 75, 50, 53, 48, 80, 11,
       67, 98, 111, 101, 32, 85, 75, 32, 50, 53, 48, 10, 50, 48, 50, 53,
       45, 49, 50, 45, 49, 54, 1, 67, 79, 1, 3, 67, 71, 73, 0, 55,
       26, 68, 0, 5, 7, 100, 0, 0, 0, 167, 0, 0, 7, 152, 7, 66,
       85, 75, 51, 53, 48, 78, 11, 67, 98, 111, 101, 32, 85, 75, 32, 51,
       53, 48, 10, 50, 48, 50, 53, 45, 49, 50, 45, 49, 54, 1, 67, 79,
       1, 3, 67, 71, 73, 0, 55, 26, 68, 0, 5, 7, 101, 0, 0, 0,
       168, 0, 0, 7, 152, 7, 66, 85, 75, 51, 53, 48, 80, 11, 67, 98,
       111, 101, 32, 85, 75, 32, 51, 53, 48, 10, 50, 48, 50, 53, 45, 49,
       50, 45, 49, 54, 1, 67, 79, 1, 3, 67, 71, 73 >>

IndexValueMessageCapture ==
    << 1, 0, 51, 0, 0, 1, 155, 39, 90, 123, 197, 1, 1, 73, 54, 232,
       0, 35, 22, 88, 1, 73, 54, 232, 7, 79, 88, 84, 53, 75, 82, 80,
       3, 51, 250, 0, 0, 100, 22, 48, 250, 0, 0, 99, 225, 49, 250, 0,
       0, 100, 76 >>

IndexValueWithStatusMessageCapture ==
    << 1, 0, 39, 0, 0, 1, 155, 39, 90, 126, 29, 1, 0, 92, 205, 65,
       0, 23, 25, 88, 0, 92, 205, 65, 78, 6, 66, 68, 69, 52, 48, 78,
       1, 51, 252, 0, 30, 101, 152 >>

Captures == { ContributorValueMessageCapture, HeartbeatMessageCapture, IndexDefinitionMessageCapture, IndexValueMessageCapture, IndexValueWithStatusMessageCapture }

(* Every recorded packet reads, reads whole, and writes back unchanged *)
CapturesRoundTrip ==
    \A bytes \in Captures :
        LET read == DecodePacket(bytes)
        IN  /\ read.ok
            /\ read.rest = << >>
            /\ EncodePacket(read.value) = bytes

(* Every recorded packet is bytes *)
CapturesAreBytes == \A bytes \in Captures : \A i \in 1 .. Len(bytes) : bytes[i] \in Byte

ContributorValueMessageCaptureHolds ==
    [ version |-> <<1>>,
      length |-> <<0, 48>>,
      sendingTime |-> <<0, 0, 1, 155, 39, 90, 123, 201>>,
      firstMsgSeqNum |-> <<0, 50, 156, 123>>,
      message |-> << [ messageType |-> <<88>>,
                       msgSeqNum |-> <<0, 50, 156, 123>>,
                       payload |-> [ tag |-> 23,
                                     body |-> [ transactTime |-> <<0, 0, 1, 155, 39, 90, 123, 192>>,
                                                symbol |-> [ symbolChars |-> <<77, 83, 84, 80, 56, 53, 78, 69>> ],
                                                mdEntries |-> << [ mdEntryType |-> <<51>>,
                                                                   mdEntryPx |-> [ exponent |-> <<252>>, mantissa |-> <<1, 15, 19, 19>> ] ] >> ] ] ] >> ]

HeartbeatMessageCaptureHolds ==
    [ version |-> <<1>>,
      length |-> <<0, 24>>,
      sendingTime |-> <<0, 0, 1, 155, 39, 90, 127, 197>>,
      firstMsgSeqNum |-> <<0, 9, 236, 81>>,
      message |-> << [ messageType |-> <<48>>,
                       msgSeqNum |-> <<0, 9, 236, 81>>,
                       payload |-> [ tag |-> 16, body |-> [empty |-> 0] ] ] >> ]

IndexDefinitionMessageCaptureHolds ==
    [ version |-> <<1>>,
      length |-> <<0, 236>>,
      sendingTime |-> <<0, 0, 1, 155, 39, 90, 218, 104>>,
      firstMsgSeqNum |-> <<0, 5, 7, 98>>,
      message |-> << [ messageType |-> <<68>>,
                       msgSeqNum |-> <<0, 5, 7, 98>>,
                       payload |-> [ tag |-> 26,
                                     body |-> [ currentRecordNumber |-> <<0, 0, 0, 165>>,
                                                totalNumberOfRecords |-> <<0, 0, 7, 152>>,
                                                symbol |-> [ symbolChars |-> <<66, 85, 75, 50, 53, 48, 78>> ],
                                                description |-> <<67, 98, 111, 101, 32, 85, 75, 32, 50, 53, 48>>,
                                                date |-> [ byteLength |-> <<10>>, dateChars |-> <<50, 48, 50, 53, 45, 49, 50, 45, 49, 54>> ],
                                                status |-> <<1>>,
                                                agentClassification |-> <<67, 79>>,
                                                channels |-> << [ channel |-> <<67, 71, 73>> ] >> ] ] ],
                     [ messageType |-> <<68>>,
                       msgSeqNum |-> <<0, 5, 7, 99>>,
                       payload |-> [ tag |-> 26,
                                     body |-> [ currentRecordNumber |-> <<0, 0, 0, 166>>,
                                                totalNumberOfRecords |-> <<0, 0, 7, 152>>,
                                                symbol |-> [ symbolChars |-> <<66, 85, 75, 50, 53, 48, 80>> ],
                                                description |-> <<67, 98, 111, 101, 32, 85, 75, 32, 50, 53, 48>>,
                                                date |-> [ byteLength |-> <<10>>, dateChars |-> <<50, 48, 50, 53, 45, 49, 50, 45, 49, 54>> ],
                                                status |-> <<1>>,
                                                agentClassification |-> <<67, 79>>,
                                                channels |-> << [ channel |-> <<67, 71, 73>> ] >> ] ] ],
                     [ messageType |-> <<68>>,
                       msgSeqNum |-> <<0, 5, 7, 100>>,
                       payload |-> [ tag |-> 26,
                                     body |-> [ currentRecordNumber |-> <<0, 0, 0, 167>>,
                                                totalNumberOfRecords |-> <<0, 0, 7, 152>>,
                                                symbol |-> [ symbolChars |-> <<66, 85, 75, 51, 53, 48, 78>> ],
                                                description |-> <<67, 98, 111, 101, 32, 85, 75, 32, 51, 53, 48>>,
                                                date |-> [ byteLength |-> <<10>>, dateChars |-> <<50, 48, 50, 53, 45, 49, 50, 45, 49, 54>> ],
                                                status |-> <<1>>,
                                                agentClassification |-> <<67, 79>>,
                                                channels |-> << [ channel |-> <<67, 71, 73>> ] >> ] ] ],
                     [ messageType |-> <<68>>,
                       msgSeqNum |-> <<0, 5, 7, 101>>,
                       payload |-> [ tag |-> 26,
                                     body |-> [ currentRecordNumber |-> <<0, 0, 0, 168>>,
                                                totalNumberOfRecords |-> <<0, 0, 7, 152>>,
                                                symbol |-> [ symbolChars |-> <<66, 85, 75, 51, 53, 48, 80>> ],
                                                description |-> <<67, 98, 111, 101, 32, 85, 75, 32, 51, 53, 48>>,
                                                date |-> [ byteLength |-> <<10>>, dateChars |-> <<50, 48, 50, 53, 45, 49, 50, 45, 49, 54>> ],
                                                status |-> <<1>>,
                                                agentClassification |-> <<67, 79>>,
                                                channels |-> << [ channel |-> <<67, 71, 73>> ] >> ] ] ] >> ]

IndexValueMessageCaptureHolds ==
    [ version |-> <<1>>,
      length |-> <<0, 51>>,
      sendingTime |-> <<0, 0, 1, 155, 39, 90, 123, 197>>,
      firstMsgSeqNum |-> <<1, 73, 54, 232>>,
      message |-> << [ messageType |-> <<88>>,
                       msgSeqNum |-> <<1, 73, 54, 232>>,
                       payload |-> [ tag |-> 22,
                                     body |-> [ symbol |-> [ symbolChars |-> <<79, 88, 84, 53, 75, 82, 80>> ],
                                                mdEntries |-> << [ mdEntryType |-> <<51>>,
                                                                   mdEntryPx |-> [ exponent |-> <<250>>, mantissa |-> <<0, 0, 100, 22>> ] ],
                                                                 [ mdEntryType |-> <<48>>,
                                                                   mdEntryPx |-> [ exponent |-> <<250>>, mantissa |-> <<0, 0, 99, 225>> ] ],
                                                                 [ mdEntryType |-> <<49>>,
                                                                   mdEntryPx |-> [ exponent |-> <<250>>, mantissa |-> <<0, 0, 100, 76>> ] ] >> ] ] ] >> ]

IndexValueWithStatusMessageCaptureHolds ==
    [ version |-> <<1>>,
      length |-> <<0, 39>>,
      sendingTime |-> <<0, 0, 1, 155, 39, 90, 126, 29>>,
      firstMsgSeqNum |-> <<0, 92, 205, 65>>,
      message |-> << [ messageType |-> <<88>>,
                       msgSeqNum |-> <<0, 92, 205, 65>>,
                       payload |-> [ tag |-> 25,
                                     body |-> [ indexStatus |-> <<78>>,
                                                symbol |-> [ symbolChars |-> <<66, 68, 69, 52, 48, 78>> ],
                                                mdEntries |-> << [ mdEntryType |-> <<51>>,
                                                                   mdEntryPx |-> [ exponent |-> <<252>>, mantissa |-> <<0, 30, 101, 152>> ] ] >> ] ] ] >> ]

(* Every recorded packet holds what the model's parser reads from it, apart from this module *)
CapturesHoldValues ==
    /\ DecodePacket(ContributorValueMessageCapture).value = ContributorValueMessageCaptureHolds
    /\ DecodePacket(HeartbeatMessageCapture).value = HeartbeatMessageCaptureHolds
    /\ DecodePacket(IndexDefinitionMessageCapture).value = IndexDefinitionMessageCaptureHolds
    /\ DecodePacket(IndexValueMessageCapture).value = IndexValueMessageCaptureHolds
    /\ DecodePacket(IndexValueWithStatusMessageCapture).value = IndexValueWithStatusMessageCaptureHolds

=============================================================================

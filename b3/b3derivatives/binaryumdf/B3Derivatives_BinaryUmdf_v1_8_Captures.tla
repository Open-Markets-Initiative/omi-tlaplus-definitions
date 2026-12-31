-------------- MODULE B3Derivatives_BinaryUmdf_v1_8_Captures ---------------
(***************************************************************************)
(* Recorded Brasil, Bolsa, Balcão Binary Unified Market Data Feed v1.8     *)
(* packets, as the bytes they were captured as. Each one decodes, consumes *)
(* the whole packet, encodes back to exactly the bytes it was read from,   *)
(* and holds the values another reader of the same model takes from those  *)
(* bytes.                                                                  *)
(***************************************************************************)
EXTENDS B3Derivatives_BinaryUmdf_v1_8

SecurityDefinitionMessageCapture ==
    << 50, 0, 223, 21, 6, 0, 0, 0, 45, 183, 229, 244, 230, 155, 243, 23,
       42, 1, 80, 235, 230, 0, 12, 0, 2, 0, 9, 0, 239, 133, 243, 144,
       46, 0, 0, 0, 66, 86, 77, 70, 56, 49, 57, 0, 65, 72, 69, 66,
       51, 70, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0,
       77, 3, 235, 3, 1, 0, 0, 0, 64, 66, 15, 0, 0, 0, 0, 0,
       0, 0, 0, 0, 0, 0, 0, 128, 0, 225, 245, 5, 0, 0, 0, 0,
       0, 0, 0, 0, 0, 0, 0, 128, 255, 180, 134, 165, 0, 0, 0, 0,
       69, 75, 128, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0,
       1, 0, 0, 0, 0, 0, 0, 0, 99, 0, 0, 0, 0, 0, 0, 0,
       1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0,
       106, 0, 0, 0, 134, 71, 0, 0, 160, 192, 44, 0, 66, 82, 0, 0,
       0, 0, 0, 0, 0, 0, 2, 0, 160, 192, 44, 0, 0, 0, 0, 0,
       66, 82, 65, 72, 69, 66, 65, 67, 78, 79, 82, 48, 65, 72, 69, 66,
       0, 0, 69, 83, 86, 85, 70, 82, 15, 39, 12, 0, 0, 15, 39, 12,
       0, 0, 66, 82, 76, 0, 0, 0, 66, 82, 76, 0, 0, 0, 1, 2,
       5, 255, 255, 0, 50, 0, 255, 0, 255, 255, 0, 0, 0, 0, 0, 0,
       0, 128, 28, 0, 1, 66, 133, 243, 144, 46, 0, 0, 0, 65, 72, 69,
       66, 51, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0,
       0, 38, 0, 0, 2, 0, 2, 34, 1, 24, 1, 14, 83, 80, 84, 85,
       82, 73, 83, 32, 32, 32, 32, 32, 79, 78 >>

SequenceMessageCapture ==
    << 50, 1, 223, 21, 0, 0, 0, 0, 13, 183, 146, 97, 151, 156, 243, 23,
       16, 0, 80, 235, 4, 0, 2, 0, 2, 0, 9, 0, 68, 45, 1, 0 >>

Captures == { SecurityDefinitionMessageCapture, SequenceMessageCapture }

(* Every recorded packet reads, reads whole, and writes back unchanged *)
CapturesRoundTrip ==
    \A bytes \in Captures :
        LET read == DecodePacket(bytes)
        IN  /\ read.ok
            /\ read.rest = << >>
            /\ EncodePacket(read.value) = bytes

(* Every recorded packet is bytes *)
CapturesAreBytes == \A bytes \in Captures : \A i \in 1 .. Len(bytes) : bytes[i] \in Byte

(* The model's parser reads no value from these, which are held to the bytes that lie there: Packet Reserved *)

SecurityDefinitionMessageCaptureHolds ==
    [ packetHeader |-> [ channelId |-> <<50>>,
                         packetReserved |-> <<0>>,
                         sequenceVersion |-> <<223, 21>>,
                         sequenceNumber |-> <<6, 0, 0, 0>>,
                         sendingTime |-> <<45, 183, 229, 244, 230, 155, 243, 23>> ],
      message |-> << [ encodingType |-> <<80, 235>>,
                       blockLength |-> <<230, 0>>,
                       schemaId |-> <<2, 0>>,
                       version |-> <<9, 0>>,
                       payload |-> [ tag |-> 12,
                                     body |-> [ securityId |-> <<239, 133, 243, 144, 46, 0, 0, 0>>,
                                                securityExchange |-> <<66, 86, 77, 70>>,
                                                securityIdSource |-> <<56>>,
                                                securityGroup |-> <<49, 57, 0>>,
                                                symbol |-> <<65, 72, 69, 66, 51, 70, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0>>,
                                                securityUpdateAction |-> <<77>>,
                                                securityType |-> <<3>>,
                                                securitySubType |-> <<235, 3>>,
                                                totNoRelatedSym |-> <<1, 0, 0, 0>>,
                                                minPriceIncrementOptional |-> <<64, 66, 15, 0, 0, 0, 0, 0>>,
                                                strikePrice |-> <<0, 0, 0, 0, 0, 0, 0, 128>>,
                                                contractMultiplier |-> <<0, 225, 245, 5, 0, 0, 0, 0>>,
                                                priceDivisor |-> <<0, 0, 0, 0, 0, 0, 0, 128>>,
                                                securityValidityTimestamp |-> <<255, 180, 134, 165, 0, 0, 0, 0>>,
                                                noSharesIssued |-> <<69, 75, 128, 0, 0, 0, 0, 0>>,
                                                clearingHouseId |-> <<0, 0, 0, 0, 0, 0, 0, 0>>,
                                                minOrderQty |-> <<1, 0, 0, 0, 0, 0, 0, 0>>,
                                                maxOrderQty |-> <<99, 0, 0, 0, 0, 0, 0, 0>>,
                                                minLotSize |-> <<1, 0, 0, 0, 0, 0, 0, 0>>,
                                                minTradeVol |-> <<0, 0, 0, 0, 0, 0, 0, 0>>,
                                                corporateActionEventId |-> <<106, 0, 0, 0>>,
                                                issueDate |-> <<134, 71, 0, 0>>,
                                                maturityDate |-> <<160, 192, 44, 0>>,
                                                countryOfIssue |-> <<66, 82>>,
                                                startDate |-> <<0, 0, 0, 0>>,
                                                endDate |-> <<0, 0, 0, 0>>,
                                                settlType |-> <<2, 0>>,
                                                settlDate |-> <<160, 192, 44, 0>>,
                                                datedDate |-> <<0, 0, 0, 0>>,
                                                isinNumber |-> <<66, 82, 65, 72, 69, 66, 65, 67, 78, 79, 82, 48>>,
                                                asset |-> <<65, 72, 69, 66, 0, 0>>,
                                                cfiCode |-> <<69, 83, 86, 85, 70, 82>>,
                                                maturityMonthYear |-> [ year |-> <<15, 39>>, month |-> <<12>>, day |-> <<0>>, week |-> <<0>> ],
                                                contractSettlMonth |-> [ year |-> <<15, 39>>, month |-> <<12>>, day |-> <<0>>, week |-> <<0>> ],
                                                currency |-> <<66, 82, 76>>,
                                                strikeCurrency |-> <<0, 0, 0>>,
                                                settlCurrency |-> <<66, 82, 76>>,
                                                securityStrategyType |-> <<0, 0, 0>>,
                                                lotType |-> <<1>>,
                                                tickSizeDenominator |-> <<2>>,
                                                product |-> <<5>>,
                                                exerciseStyle |-> <<255>>,
                                                putOrCall |-> <<255>>,
                                                priceTypeOptional |-> <<0>>,
                                                marketSegmentId |-> <<50>>,
                                                governanceIndicator |-> <<0>>,
                                                securityMatchType |-> <<255>>,
                                                lastFragment |-> <<0>>,
                                                multiLegModel |-> <<255>>,
                                                multiLegPriceMethod |-> <<255>>,
                                                minCrossQty |-> <<0, 0, 0, 0, 0, 0, 0, 128>>,
                                                underlyingsGroups |-> [ blockLength |-> <<28, 0>>,
                                                                        underlyingsGroup |-> << [ underlyingSecurityId |-> <<66, 133, 243, 144, 46, 0, 0, 0>>,
                                                                                                  underlyingSymbol |-> <<65, 72, 69, 66, 51, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0>> ] >> ],
                                                legsGroups |-> [ blockLength |-> <<38, 0>>, legsGroup |-> << >> ],
                                                instrAttribsGroups |-> [ blockLength |-> <<2, 0>>,
                                                                         instrAttribsGroup |-> << [ instrAttribType |-> <<34>>, instrAttribValue |-> <<1>> ],
                                                                                                  [ instrAttribType |-> <<24>>, instrAttribValue |-> <<1>> ] >> ],
                                                securityDesc |-> [ securityDescData |-> <<83, 80, 84, 85, 82, 73, 83, 32, 32, 32, 32, 32, 79, 78>> ] ] ] ] >> ]

SequenceMessageCaptureHolds ==
    [ packetHeader |-> [ channelId |-> <<50>>,
                         packetReserved |-> <<1>>,
                         sequenceVersion |-> <<223, 21>>,
                         sequenceNumber |-> <<0, 0, 0, 0>>,
                         sendingTime |-> <<13, 183, 146, 97, 151, 156, 243, 23>> ],
      message |-> << [ encodingType |-> <<80, 235>>,
                       blockLength |-> <<4, 0>>,
                       schemaId |-> <<2, 0>>,
                       version |-> <<9, 0>>,
                       payload |-> [ tag |-> 2, body |-> [ nextSeqNo |-> <<68, 45, 1, 0>> ] ] ] >> ]

(* Every recorded packet holds what the model's parser reads from it, apart from this module *)
CapturesHoldValues ==
    /\ DecodePacket(SecurityDefinitionMessageCapture).value = SecurityDefinitionMessageCaptureHolds
    /\ DecodePacket(SequenceMessageCapture).value = SequenceMessageCaptureHolds

=============================================================================

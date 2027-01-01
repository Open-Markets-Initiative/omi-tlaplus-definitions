------------- MODULE PearlEquities_ExpressOrders_v2_6_Captures -------------
(***************************************************************************)
(* Recorded Miami International Holdings Express Orders v2.6 packets, as   *)
(* the bytes they were captured as. Each one decodes, consumes the whole   *)
(* packet, encodes back to exactly the bytes it was read from, and holds   *)
(* the values another reader of the same model takes from those bytes.     *)
(***************************************************************************)
EXTENDS PearlEquities_ExpressOrders_v2_6

CancelOrderRequestCapture ==
    << 69, 0, 85, 67, 79, 0, 0, 0, 0, 0, 0, 0, 0, 81, 83, 83,
       75, 49, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0,
       0, 0, 0, 0, 0, 53, 51, 56, 52, 55, 48, 57, 54, 50, 0, 0,
       0, 0, 0, 0, 0, 0, 0, 0, 0, 2, 0, 0, 2, 0, 0, 0,
       0, 0, 0, 0, 0, 0, 0 >>

CancelOrderResponseCapture ==
    << 91, 0, 115, 28, 0, 0, 0, 0, 0, 0, 0, 1, 67, 82, 89, 29,
       94, 116, 140, 233, 239, 23, 81, 83, 83, 75, 49, 0, 0, 0, 0, 0,
       0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 53, 51,
       56, 52, 55, 48, 57, 54, 50, 0, 0, 0, 0, 0, 0, 0, 0, 0,
       0, 0, 2, 0, 0, 2, 81, 0, 0, 0, 192, 126, 83, 2, 0, 0,
       0, 0, 32, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 >>

CancelReduceSizeOrderNotificationCapture ==
    << 83, 0, 115, 29, 0, 0, 0, 0, 0, 0, 0, 1, 88, 78, 89, 29,
       94, 116, 140, 233, 239, 23, 81, 83, 83, 75, 53, 51, 56, 52, 55, 48,
       57, 54, 50, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 2, 0,
       0, 2, 81, 0, 0, 0, 192, 126, 83, 2, 0, 0, 0, 0, 85, 0,
       0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 32, 32, 0, 0, 0,
       0, 0, 0, 0, 0 >>

ClientHeartbeatCapture ==
    << 1, 0, 49 >>

LoginRequestCapture ==
    << 46, 0, 108, 49, 46, 48, 32, 32, 81, 83, 83, 75, 49, 48, 48, 49,
       69, 81, 84, 49, 32, 77, 69, 79, 50, 46, 54, 32, 32, 2, 1, 1,
       0, 0, 0, 0, 0, 0, 0, 1, 1, 0, 0, 0, 0, 0, 0, 0 >>

LoginResponseCapture ==
    << 22, 0, 114, 2, 32, 1, 24, 0, 0, 0, 0, 0, 0, 0, 32, 1,
       18, 0, 0, 0, 0, 0, 0, 0 >>

NewOrderNotificationCapture ==
    << 149, 0, 115, 26, 0, 0, 0, 0, 0, 0, 0, 1, 79, 49, 52, 18,
       150, 81, 1, 233, 239, 23, 81, 83, 83, 75, 81, 0, 0, 0, 192, 126,
       83, 2, 53, 51, 56, 52, 55, 48, 57, 54, 50, 0, 0, 0, 0, 0,
       0, 0, 0, 0, 0, 0, 2, 0, 0, 2, 48, 5, 36, 11, 0, 0,
       0, 0, 8, 0, 0, 0, 8, 0, 82, 49, 78, 0, 32, 2, 0, 0,
       0, 0, 0, 0, 0, 0, 65, 66, 69, 67, 0, 0, 0, 0, 0, 0,
       0, 0, 0, 0, 0, 0, 0, 66, 69, 67, 0, 0, 0, 0, 0, 0,
       0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 66,
       69, 67, 0, 32, 65, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0,
       0, 0, 0, 0, 0, 0, 0 >>

NewOrderRequestMessageCapture ==
    << 132, 0, 85, 78, 49, 0, 0, 0, 0, 0, 0, 0, 0, 81, 83, 83,
       75, 53, 51, 56, 52, 55, 49, 49, 55, 52, 0, 0, 0, 0, 0, 0,
       0, 0, 0, 0, 0, 2, 0, 0, 2, 0, 0, 0, 0, 0, 0, 0,
       0, 8, 0, 0, 0, 8, 100, 73, 50, 78, 0, 32, 2, 0, 0, 0,
       0, 0, 0, 0, 0, 65, 66, 69, 67, 0, 0, 0, 0, 0, 0, 0,
       0, 0, 0, 0, 0, 0, 66, 69, 67, 0, 2, 0, 0, 0, 0, 0,
       0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 66, 69,
       67, 0, 32, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0,
       0, 0, 0, 0, 0, 0 >>

OrderPriceUpdateNotificationCapture ==
    << 50, 0, 115, 27, 0, 0, 0, 0, 0, 0, 0, 1, 80, 85, 52, 18,
       150, 81, 1, 233, 239, 23, 2, 0, 0, 2, 81, 0, 0, 0, 192, 126,
       83, 2, 48, 5, 36, 11, 0, 0, 0, 0, 78, 0, 0, 0, 0, 0,
       0, 0, 0, 0 >>

ServerHeartbeatCapture ==
    << 1, 0, 48 >>

SymbolUpdateCapture ==
    << 71, 0, 115, 2, 0, 0, 0, 0, 0, 0, 0, 1, 83, 85, 80, 151,
       66, 225, 59, 220, 239, 23, 1, 0, 0, 2, 65, 65, 76, 32, 32, 32,
       32, 32, 32, 32, 32, 0, 78, 0, 100, 0, 0, 0, 48, 54, 58, 48,
       48, 58, 48, 48, 50, 51, 58, 48, 48, 58, 48, 48, 81, 0, 0, 0,
       0, 0, 0, 0, 0, 0, 0, 0, 0 >>

SystemStateNotificationCapture ==
    << 38, 0, 115, 1, 0, 0, 0, 0, 0, 0, 0, 1, 83, 78, 68, 239,
       57, 68, 59, 220, 239, 23, 77, 69, 79, 50, 46, 54, 32, 32, 1, 83,
       0, 0, 0, 0, 0, 0, 0, 0 >>

Captures == { CancelOrderRequestCapture, CancelOrderResponseCapture, CancelReduceSizeOrderNotificationCapture, ClientHeartbeatCapture, LoginRequestCapture, LoginResponseCapture, NewOrderNotificationCapture, NewOrderRequestMessageCapture, OrderPriceUpdateNotificationCapture, ServerHeartbeatCapture, SymbolUpdateCapture, SystemStateNotificationCapture }

(* Every recorded packet reads, reads whole, and writes back unchanged *)
CapturesRoundTrip ==
    \A bytes \in Captures :
        LET read == DecodePacket(bytes)
        IN  /\ read.ok
            /\ read.rest = << >>
            /\ EncodePacket(read.value) = bytes

(* Every recorded packet is bytes *)
CapturesAreBytes == \A bytes \in Captures : \A i \in 1 .. Len(bytes) : bytes[i] \in Byte

(* The model's parser reads no value from these, which are held to the bytes that lie there: Reserved 8, Reserved 10, Reserved 18, Reserved 19, Reserved 9, Reserved 1, Second Reserved 1, Reserved 12 *)

CancelOrderRequestCaptureHolds ==
    [ esesmTcpPacket |-> << [ esesmPayload |-> [ tag |-> 85,
                                                 body |-> [ unsequencedMessage |-> [ tag |-> 17231,
                                                                                     body |-> [ reserved8 |-> <<0, 0, 0, 0, 0, 0, 0, 0>>,
                                                                                                mpid |-> <<81, 83, 83, 75>>,
                                                                                                clientOrderId |-> <<49, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0>>,
                                                                                                originalClientOrderId |-> <<53, 51, 56, 52, 55, 48, 57, 54, 50, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0>>,
                                                                                                symbolId |-> <<2, 0, 0, 2>>,
                                                                                                reserved10 |-> <<0, 0, 0, 0, 0, 0, 0, 0, 0, 0>> ] ] ] ] ] >> ]

CancelOrderResponseCaptureHolds ==
    [ esesmTcpPacket |-> << [ esesmPayload |-> [ tag |-> 115,
                                                 body |-> [ sequenceNumber |-> <<28, 0, 0, 0, 0, 0, 0, 0>>,
                                                            matchingEngineId |-> <<1>>,
                                                            sequencedMessage |-> [ tag |-> 17234,
                                                                                   body |-> [ matchingEngineTime |-> <<89, 29, 94, 116, 140, 233, 239, 23>>,
                                                                                              mpid |-> <<81, 83, 83, 75>>,
                                                                                              clientOrderId |-> <<49, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0>>,
                                                                                              originalClientOrderId |-> <<53, 51, 56, 52, 55, 48, 57, 54, 50, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0>>,
                                                                                              symbolId |-> <<2, 0, 0, 2>>,
                                                                                              orderId |-> <<81, 0, 0, 0, 192, 126, 83, 2>>,
                                                                                              leavesQty |-> <<0, 0, 0, 0>>,
                                                                                              cancelStatus |-> <<32>>,
                                                                                              reserved10 |-> <<0, 0, 0, 0, 0, 0, 0, 0, 0, 0>> ] ] ] ] ] >> ]

CancelReduceSizeOrderNotificationCaptureHolds ==
    [ esesmTcpPacket |-> << [ esesmPayload |-> [ tag |-> 115,
                                                 body |-> [ sequenceNumber |-> <<29, 0, 0, 0, 0, 0, 0, 0>>,
                                                            matchingEngineId |-> <<1>>,
                                                            sequencedMessage |-> [ tag |-> 22606,
                                                                                   body |-> [ matchingEngineTime |-> <<89, 29, 94, 116, 140, 233, 239, 23>>,
                                                                                              mpid |-> <<81, 83, 83, 75>>,
                                                                                              clientOrderId |-> <<53, 51, 56, 52, 55, 48, 57, 54, 50, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0>>,
                                                                                              symbolId |-> <<2, 0, 0, 2>>,
                                                                                              orderId |-> <<81, 0, 0, 0, 192, 126, 83, 2>>,
                                                                                              leavesQty |-> <<0, 0, 0, 0>>,
                                                                                              cancelReason |-> <<85>>,
                                                                                              lastPrice |-> <<0, 0, 0, 0, 0, 0, 0, 0>>,
                                                                                              lastSize |-> <<0, 0, 0, 0>>,
                                                                                              pendingCancelStatus |-> <<32>>,
                                                                                              pendingRejectReason |-> <<32>>,
                                                                                              reserved8 |-> <<0, 0, 0, 0, 0, 0, 0, 0>> ] ] ] ] ] >> ]

ClientHeartbeatCaptureHolds ==
    [ esesmTcpPacket |-> << [ esesmPayload |-> [ tag |-> 49, body |-> [empty |-> 0] ] ] >> ]

LoginRequestCaptureHolds ==
    [ esesmTcpPacket |-> << [ esesmPayload |-> [ tag |-> 108,
                                                 body |-> [ esesmVersion |-> <<49, 46, 48, 32, 32>>,
                                                            username |-> <<81, 83, 83, 75, 49>>,
                                                            computerId |-> <<48, 48, 49, 69, 81, 84, 49, 32>>,
                                                            applicationProtocol |-> <<77, 69, 79, 50, 46, 54, 32, 32>>,
                                                            requestedMatchingEngine |-> << [ requestedTradingSessionId |-> <<1>>, requestedSequenceNumber |-> <<1, 0, 0, 0, 0, 0, 0, 0>> ],
                                                                                           [ requestedTradingSessionId |-> <<1>>, requestedSequenceNumber |-> <<1, 0, 0, 0, 0, 0, 0, 0>> ] >> ] ] ] >> ]

LoginResponseCaptureHolds ==
    [ esesmTcpPacket |-> << [ esesmPayload |-> [ tag |-> 114,
                                                 body |-> [ loginMatchingEngine |-> << [ loginStatus |-> <<32>>,
                                                                                         tradingSessionId |-> <<1>>,
                                                                                         highestSequenceNumber |-> <<24, 0, 0, 0, 0, 0, 0, 0>> ],
                                                                                       [ loginStatus |-> <<32>>,
                                                                                         tradingSessionId |-> <<1>>,
                                                                                         highestSequenceNumber |-> <<18, 0, 0, 0, 0, 0, 0, 0>> ] >> ] ] ] >> ]

NewOrderNotificationCaptureHolds ==
    [ esesmTcpPacket |-> << [ esesmPayload |-> [ tag |-> 115,
                                                 body |-> [ sequenceNumber |-> <<26, 0, 0, 0, 0, 0, 0, 0>>,
                                                            matchingEngineId |-> <<1>>,
                                                            sequencedMessage |-> [ tag |-> 20273,
                                                                                   body |-> [ matchingEngineTime |-> <<52, 18, 150, 81, 1, 233, 239, 23>>,
                                                                                              mpid |-> <<81, 83, 83, 75>>,
                                                                                              orderId |-> <<81, 0, 0, 0, 192, 126, 83, 2>>,
                                                                                              clientOrderId |-> <<53, 51, 56, 52, 55, 48, 57, 54, 50, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0>>,
                                                                                              symbolId |-> <<2, 0, 0, 2>>,
                                                                                              price |-> <<48, 5, 36, 11, 0, 0, 0, 0>>,
                                                                                              size |-> <<8, 0, 0, 0>>,
                                                                                              newOrderInstructions |-> <<8, 0>>,
                                                                                              timeInForce |-> <<82>>,
                                                                                              orderType |-> <<49>>,
                                                                                              priceSlidingAndRepriceFrequency |-> <<78>>,
                                                                                              selfTradeProtection |-> <<0>>,
                                                                                              selfTradeProtectionGroup |-> <<32>>,
                                                                                              routing |-> <<2>>,
                                                                                              tradingCollarDollarValue |-> <<0, 0, 0, 0, 0, 0, 0, 0>>,
                                                                                              capacity |-> <<65>>,
                                                                                              account |-> <<66, 69, 67, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0>>,
                                                                                              clearingAccount |-> <<66, 69, 67, 0>>,
                                                                                              minQty |-> <<0, 0, 0, 0>>,
                                                                                              maxFloorQty |-> <<0, 0, 0, 0>>,
                                                                                              displayRangeQty |-> <<0, 0, 0, 0>>,
                                                                                              pegOffset |-> <<0, 0, 0, 0, 0, 0, 0, 0>>,
                                                                                              locateAccount |-> <<66, 69, 67, 0>>,
                                                                                              purgeGroup |-> <<32>>,
                                                                                              originalOrderCapacity |-> <<65>>,
                                                                                              reserved18 |-> <<0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0>> ] ] ] ] ] >> ]

NewOrderRequestMessageCaptureHolds ==
    [ esesmTcpPacket |-> << [ esesmPayload |-> [ tag |-> 85,
                                                 body |-> [ unsequencedMessage |-> [ tag |-> 20017,
                                                                                     body |-> [ reserved8 |-> <<0, 0, 0, 0, 0, 0, 0, 0>>,
                                                                                                mpid |-> <<81, 83, 83, 75>>,
                                                                                                clientOrderId |-> <<53, 51, 56, 52, 55, 49, 49, 55, 52, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0>>,
                                                                                                symbolId |-> <<2, 0, 0, 2>>,
                                                                                                price |-> <<0, 0, 0, 0, 0, 0, 0, 0>>,
                                                                                                size |-> <<8, 0, 0, 0>>,
                                                                                                newOrderInstructions |-> <<8, 100>>,
                                                                                                timeInForce |-> <<73>>,
                                                                                                orderType |-> <<50>>,
                                                                                                priceSlidingAndRepriceFrequency |-> <<78>>,
                                                                                                selfTradeProtection |-> <<0>>,
                                                                                                selfTradeProtectionGroup |-> <<32>>,
                                                                                                routing |-> <<2>>,
                                                                                                tradingCollarDollarValue |-> <<0, 0, 0, 0, 0, 0, 0, 0>>,
                                                                                                capacity |-> <<65>>,
                                                                                                account |-> <<66, 69, 67, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0>>,
                                                                                                clearingAccount |-> <<66, 69, 67, 0>>,
                                                                                                minQty |-> <<2, 0, 0, 0>>,
                                                                                                maxFloorQty |-> <<0, 0, 0, 0>>,
                                                                                                displayRangeQty |-> <<0, 0, 0, 0>>,
                                                                                                pegOffset |-> <<0, 0, 0, 0, 0, 0, 0, 0>>,
                                                                                                locateAccount |-> <<66, 69, 67, 0>>,
                                                                                                purgeGroup |-> <<32>>,
                                                                                                reserved19 |-> <<0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0>> ] ] ] ] ] >> ]

OrderPriceUpdateNotificationCaptureHolds ==
    [ esesmTcpPacket |-> << [ esesmPayload |-> [ tag |-> 115,
                                                 body |-> [ sequenceNumber |-> <<27, 0, 0, 0, 0, 0, 0, 0>>,
                                                            matchingEngineId |-> <<1>>,
                                                            sequencedMessage |-> [ tag |-> 20565,
                                                                                   body |-> [ matchingEngineTime |-> <<52, 18, 150, 81, 1, 233, 239, 23>>,
                                                                                              symbolId |-> <<2, 0, 0, 2>>,
                                                                                              orderId |-> <<81, 0, 0, 0, 192, 126, 83, 2>>,
                                                                                              workingPrice |-> <<48, 5, 36, 11, 0, 0, 0, 0>>,
                                                                                              nbboIndicator |-> <<78>>,
                                                                                              reserved9 |-> <<0, 0, 0, 0, 0, 0, 0, 0, 0>> ] ] ] ] ] >> ]

ServerHeartbeatCaptureHolds ==
    [ esesmTcpPacket |-> << [ esesmPayload |-> [ tag |-> 48, body |-> [empty |-> 0] ] ] >> ]

SymbolUpdateCaptureHolds ==
    [ esesmTcpPacket |-> << [ esesmPayload |-> [ tag |-> 115,
                                                 body |-> [ sequenceNumber |-> <<2, 0, 0, 0, 0, 0, 0, 0>>,
                                                            matchingEngineId |-> <<1>>,
                                                            sequencedMessage |-> [ tag |-> 21333,
                                                                                   body |-> [ matchingEngineTime |-> <<80, 151, 66, 225, 59, 220, 239, 23>>,
                                                                                              symbolId |-> <<1, 0, 0, 2>>,
                                                                                              tickerSymbol |-> <<65, 65, 76, 32, 32, 32, 32, 32, 32, 32, 32>>,
                                                                                              reserved1 |-> <<0>>,
                                                                                              testSecurityIndicator |-> <<78>>,
                                                                                              secondReserved1 |-> <<0>>,
                                                                                              lotSize |-> <<100, 0, 0, 0>>,
                                                                                              openingTime |-> <<48, 54, 58, 48, 48, 58, 48, 48>>,
                                                                                              closingTime |-> <<50, 51, 58, 48, 48, 58, 48, 48>>,
                                                                                              primaryMarketCode |-> <<81>>,
                                                                                              reserved12 |-> <<0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0>> ] ] ] ] ] >> ]

SystemStateNotificationCaptureHolds ==
    [ esesmTcpPacket |-> << [ esesmPayload |-> [ tag |-> 115,
                                                 body |-> [ sequenceNumber |-> <<1, 0, 0, 0, 0, 0, 0, 0>>,
                                                            matchingEngineId |-> <<1>>,
                                                            sequencedMessage |-> [ tag |-> 21326,
                                                                                   body |-> [ matchingEngineTime |-> <<68, 239, 57, 68, 59, 220, 239, 23>>,
                                                                                              meoVersion |-> <<77, 69, 79, 50, 46, 54, 32, 32>>,
                                                                                              sessionId |-> <<1>>,
                                                                                              systemStatus |-> <<83>>,
                                                                                              reserved8 |-> <<0, 0, 0, 0, 0, 0, 0, 0>> ] ] ] ] ] >> ]

(* Every recorded packet holds what the model's parser reads from it, apart from this module *)
CapturesHoldValues ==
    /\ DecodePacket(CancelOrderRequestCapture).value = CancelOrderRequestCaptureHolds
    /\ DecodePacket(CancelOrderResponseCapture).value = CancelOrderResponseCaptureHolds
    /\ DecodePacket(CancelReduceSizeOrderNotificationCapture).value = CancelReduceSizeOrderNotificationCaptureHolds
    /\ DecodePacket(ClientHeartbeatCapture).value = ClientHeartbeatCaptureHolds
    /\ DecodePacket(LoginRequestCapture).value = LoginRequestCaptureHolds
    /\ DecodePacket(LoginResponseCapture).value = LoginResponseCaptureHolds
    /\ DecodePacket(NewOrderNotificationCapture).value = NewOrderNotificationCaptureHolds
    /\ DecodePacket(NewOrderRequestMessageCapture).value = NewOrderRequestMessageCaptureHolds
    /\ DecodePacket(OrderPriceUpdateNotificationCapture).value = OrderPriceUpdateNotificationCaptureHolds
    /\ DecodePacket(ServerHeartbeatCapture).value = ServerHeartbeatCaptureHolds
    /\ DecodePacket(SymbolUpdateCapture).value = SymbolUpdateCaptureHolds
    /\ DecodePacket(SystemStateNotificationCapture).value = SystemStateNotificationCaptureHolds

=============================================================================

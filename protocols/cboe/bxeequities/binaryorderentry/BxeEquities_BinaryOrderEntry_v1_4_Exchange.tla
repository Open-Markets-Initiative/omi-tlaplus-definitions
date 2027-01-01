------------ MODULE BxeEquities_BinaryOrderEntry_v1_4_Exchange -------------
(***************************************************************************)
(* Chicago Board Options Exchange  v1.4                                    *)
(*                                                                         *)
(* Generated from the binary model. A field is the bytes it occupies; an   *)
(* integer is read only where a rule depends on one - a length, a count, a *)
(* message type - which are the dependencies the parse rules run on.       *)
(*                                                                         *)
(* TLC checks that every record decodes back to what was encoded, that it  *)
(* is written with each field where the model places it, that a dispatch   *)
(* selects the message its type names, and that a derived length or count  *)
(* is written from what it describes.                                      *)
(*                                                                         *)
(* Note: TLC evaluates integers in 32 bits, so a field wider than that has *)
(* no range it can enumerate; every field is checked as its bytes, which   *)
(* is exact at any width.                                                  *)
(*                                                                         *)
(* License: MIT No Attribution                                             *)
(***************************************************************************)
EXTENDS Integers, Sequences

(***************************************************************************)
(* Wire primitives                                                         *)
(***************************************************************************)

Byte == 0 .. 255

(* An unsigned integer, least significant byte first. Read only where a rule *)
(* depends on the value: a length, a count, a message type. *)
RECURSIVE DecodeUIntLE(_)
DecodeUIntLE(bytes) ==
    IF bytes = << >>
    THEN 0
    ELSE Head(bytes) + 256 * DecodeUIntLE(Tail(bytes))

RECURSIVE EncodeUIntLE(_, _)
EncodeUIntLE(value, width) ==
    IF width = 0
    THEN << >>
    ELSE <<value % 256>> \o EncodeUIntLE(value \div 256, width - 1)

(* The same, most significant byte first, which is how a big endian protocol writes it *)
RECURSIVE DecodeUIntBE(_)
DecodeUIntBE(bytes) ==
    IF bytes = << >>
    THEN 0
    ELSE DecodeUIntBE(SubSeq(bytes, 1, Len(bytes) - 1)) * 256 + bytes[Len(bytes)]

RECURSIVE EncodeUIntBE(_, _)
EncodeUIntBE(value, width) ==
    IF width = 0
    THEN << >>
    ELSE EncodeUIntBE(value \div 256, width - 1) \o <<value % 256>>

(***************************************************************************)
(* A decoder yields the value it read and the bytes left, or fails         *)
(***************************************************************************)

Fail == [ok |-> FALSE]
Ok(value, rest) == [ok |-> TRUE, value |-> value, rest |-> rest]

(* The bytes a field of this width occupies, kept as they lie *)
ReadBytes(bytes, width) ==
    IF Len(bytes) < width
    THEN Fail
    ELSE Ok(SubSeq(bytes, 1, width), SubSeq(bytes, width + 1, Len(bytes)))

(* The integer a rule depends on, in the byte order the field states *)
ReadUIntLE(bytes, width) ==
    IF Len(bytes) < width
    THEN Fail
    ELSE Ok(DecodeUIntLE(SubSeq(bytes, 1, width)), SubSeq(bytes, width + 1, Len(bytes)))

ReadUIntBE(bytes, width) ==
    IF Len(bytes) < width
    THEN Fail
    ELSE Ok(DecodeUIntBE(SubSeq(bytes, 1, width)), SubSeq(bytes, width + 1, Len(bytes)))

(***************************************************************************)
(* The values a field is checked at: zero, the spaces a text field is      *)
(* padded with, and                                                        *)
(* every bit set, which is where an encoding goes wrong if it goes wrong   *)
(***************************************************************************)

Sample(width) ==
    { [i \in 1 .. width |-> 0],
      [i \in 1 .. width |-> 32],
      [i \in 1 .. width |-> 255] }

(* The bytes a field of no width of its own is checked at: none, one, and a short run *)
SampleBytes == { << >>, <<0>>, <<32, 255>> }

(* The lists a record is checked over: none, one, and a run of two. What a run has *)
(* to get right is reading one entry after another, which two of a kind already say. *)
SampleLists(entries) ==
    { << >> }
        \cup { <<one>> : one \in entries }
        \cup { <<one, one>> : one \in entries }

(***************************************************************************)
(* Unit Sequence: 5 bytes                                                  *)
(***************************************************************************)

UnitSequence ==
    [ unitNumber     : Sample(1),
      sequenceNumber : Sample(4) ]

EncodeUnitSequence(message) ==
    message.unitNumber
        \o message.sequenceNumber

DecodeUnitSequence(bytes) ==
    LET unitNumber == ReadBytes(bytes, 1) IN IF ~unitNumber.ok THEN Fail ELSE
    LET sequenceNumber == ReadBytes(unitNumber.rest, 4) IN IF ~sequenceNumber.ok THEN Fail ELSE
    Ok([ unitNumber     |-> unitNumber.value,
         sequenceNumber |-> sequenceNumber.value ], sequenceNumber.rest)

ZeroUnitSequence ==
    [ unitNumber     |-> [i \in 1 .. 1 |-> 0],
      sequenceNumber |-> [i \in 1 .. 4 |-> 0] ]

(* Unit Sequence at zero, then each field in turn at the values it is checked at *)
CheckedUnitSequence ==
    { ZeroUnitSequence }
        \cup { [ZeroUnitSequence EXCEPT !.unitNumber = one] : one \in Sample(1) }
        \cup { [ZeroUnitSequence EXCEPT !.sequenceNumber = one] : one \in Sample(4) }

(* A run of Unit Sequence, written one after another *)
RECURSIVE EncodeUnitSequenceList(_)
EncodeUnitSequenceList(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeUnitSequence(Head(messages)) \o EncodeUnitSequenceList(Tail(messages))

(* As many Unit Sequence as the field that counts them says *)
RECURSIVE ReadUnitSequenceList(_, _)
ReadUnitSequenceList(bytes, count) ==
    IF count = 0
    THEN Ok(<< >>, bytes)
    ELSE LET one == DecodeUnitSequence(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadUnitSequenceList(one.rest, count - 1)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Unit Sequence of each kind, for the lists that carry them *)
OneUnitSequence == { ZeroUnitSequence }

(***************************************************************************)
(* Login Response Message                                                  *)
(***************************************************************************)

LoginResponseMessage ==
    [ loginResponseStatus : Sample(1),
      loginResponseText   : Sample(60),
      clientSequence      : Sample(4),
      unitSequence        : SampleLists(OneUnitSequence) ]

EncodeLoginResponseMessage(message) ==
    message.loginResponseStatus
        \o message.loginResponseText
        \o message.clientSequence
        \o EncodeUIntBE(Len(message.unitSequence), 1)
        \o EncodeUnitSequenceList(message.unitSequence)

DecodeLoginResponseMessage(bytes) ==
    LET loginResponseStatus == ReadBytes(bytes, 1) IN IF ~loginResponseStatus.ok THEN Fail ELSE
    LET loginResponseText == ReadBytes(loginResponseStatus.rest, 60) IN IF ~loginResponseText.ok THEN Fail ELSE
    LET clientSequence == ReadBytes(loginResponseText.rest, 4) IN IF ~clientSequence.ok THEN Fail ELSE
    LET numberOfUnits == ReadUIntBE(clientSequence.rest, 1) IN IF ~numberOfUnits.ok THEN Fail ELSE
    LET unitSequence == ReadUnitSequenceList(numberOfUnits.rest, numberOfUnits.value) IN IF ~unitSequence.ok THEN Fail ELSE
    Ok([ loginResponseStatus |-> loginResponseStatus.value,
         loginResponseText   |-> loginResponseText.value,
         clientSequence      |-> clientSequence.value,
         unitSequence        |-> unitSequence.value ], unitSequence.rest)

ZeroLoginResponseMessage ==
    [ loginResponseStatus |-> [i \in 1 .. 1 |-> 0],
      loginResponseText   |-> [i \in 1 .. 60 |-> 0],
      clientSequence      |-> [i \in 1 .. 4 |-> 0],
      unitSequence        |-> << >> ]

(* Login Response Message at zero, then each field in turn at the values it is checked at *)
CheckedLoginResponseMessage ==
    { ZeroLoginResponseMessage }
        \cup { [ZeroLoginResponseMessage EXCEPT !.loginResponseStatus = one] : one \in Sample(1) }
        \cup { [ZeroLoginResponseMessage EXCEPT !.loginResponseText = one] : one \in Sample(60) }
        \cup { [ZeroLoginResponseMessage EXCEPT !.clientSequence = one] : one \in Sample(4) }
        \cup { [ZeroLoginResponseMessage EXCEPT !.unitSequence = one] : one \in SampleLists(OneUnitSequence) }

(***************************************************************************)
(* Logout Response Message: 61 bytes                                       *)
(***************************************************************************)

LogoutResponseMessage ==
    [ logoutReason     : Sample(1),
      logoutReasonText : Sample(60) ]

EncodeLogoutResponseMessage(message) ==
    message.logoutReason
        \o message.logoutReasonText

DecodeLogoutResponseMessage(bytes) ==
    LET logoutReason == ReadBytes(bytes, 1) IN IF ~logoutReason.ok THEN Fail ELSE
    LET logoutReasonText == ReadBytes(logoutReason.rest, 60) IN IF ~logoutReasonText.ok THEN Fail ELSE
    Ok([ logoutReason     |-> logoutReason.value,
         logoutReasonText |-> logoutReasonText.value ], logoutReasonText.rest)

ZeroLogoutResponseMessage ==
    [ logoutReason     |-> [i \in 1 .. 1 |-> 0],
      logoutReasonText |-> [i \in 1 .. 60 |-> 0] ]

(* Logout Response Message at zero, then each field in turn at the values it is checked at *)
CheckedLogoutResponseMessage ==
    { ZeroLogoutResponseMessage }
        \cup { [ZeroLogoutResponseMessage EXCEPT !.logoutReason = one] : one \in Sample(1) }
        \cup { [ZeroLogoutResponseMessage EXCEPT !.logoutReasonText = one] : one \in Sample(60) }

(***************************************************************************)
(* Order Acknowledgement Eu Equities V 1: 90 bytes                         *)
(***************************************************************************)

OrderAcknowledgementEuEquitiesV1 ==
    [ inFlight               : Sample(2),
      transactionTime        : Sample(8),
      orderId                : Sample(8),
      clearingFirm           : Sample(4),
      clearingAccount        : Sample(4),
      clOrdId                : Sample(20),
      symbol                 : Sample(8),
      orderQty               : Sample(4),
      price                  : Sample(8),
      displayPrice           : Sample(8),
      workingPrice           : Sample(8),
      leavesQty              : Sample(4),
      side                   : Sample(1),
      ordType                : Sample(1),
      baseLiquidityIndicator : Sample(1),
      subLiquidityIndicator  : Sample(1) ]

EncodeOrderAcknowledgementEuEquitiesV1(message) ==
    message.inFlight
        \o message.transactionTime
        \o message.orderId
        \o message.clearingFirm
        \o message.clearingAccount
        \o message.clOrdId
        \o message.symbol
        \o message.orderQty
        \o message.price
        \o message.displayPrice
        \o message.workingPrice
        \o message.leavesQty
        \o message.side
        \o message.ordType
        \o message.baseLiquidityIndicator
        \o message.subLiquidityIndicator

DecodeOrderAcknowledgementEuEquitiesV1(bytes) ==
    LET inFlight == ReadBytes(bytes, 2) IN IF ~inFlight.ok THEN Fail ELSE
    LET transactionTime == ReadBytes(inFlight.rest, 8) IN IF ~transactionTime.ok THEN Fail ELSE
    LET orderId == ReadBytes(transactionTime.rest, 8) IN IF ~orderId.ok THEN Fail ELSE
    LET clearingFirm == ReadBytes(orderId.rest, 4) IN IF ~clearingFirm.ok THEN Fail ELSE
    LET clearingAccount == ReadBytes(clearingFirm.rest, 4) IN IF ~clearingAccount.ok THEN Fail ELSE
    LET clOrdId == ReadBytes(clearingAccount.rest, 20) IN IF ~clOrdId.ok THEN Fail ELSE
    LET symbol == ReadBytes(clOrdId.rest, 8) IN IF ~symbol.ok THEN Fail ELSE
    LET orderQty == ReadBytes(symbol.rest, 4) IN IF ~orderQty.ok THEN Fail ELSE
    LET price == ReadBytes(orderQty.rest, 8) IN IF ~price.ok THEN Fail ELSE
    LET displayPrice == ReadBytes(price.rest, 8) IN IF ~displayPrice.ok THEN Fail ELSE
    LET workingPrice == ReadBytes(displayPrice.rest, 8) IN IF ~workingPrice.ok THEN Fail ELSE
    LET leavesQty == ReadBytes(workingPrice.rest, 4) IN IF ~leavesQty.ok THEN Fail ELSE
    LET side == ReadBytes(leavesQty.rest, 1) IN IF ~side.ok THEN Fail ELSE
    LET ordType == ReadBytes(side.rest, 1) IN IF ~ordType.ok THEN Fail ELSE
    LET baseLiquidityIndicator == ReadBytes(ordType.rest, 1) IN IF ~baseLiquidityIndicator.ok THEN Fail ELSE
    LET subLiquidityIndicator == ReadBytes(baseLiquidityIndicator.rest, 1) IN IF ~subLiquidityIndicator.ok THEN Fail ELSE
    Ok([ inFlight               |-> inFlight.value,
         transactionTime        |-> transactionTime.value,
         orderId                |-> orderId.value,
         clearingFirm           |-> clearingFirm.value,
         clearingAccount        |-> clearingAccount.value,
         clOrdId                |-> clOrdId.value,
         symbol                 |-> symbol.value,
         orderQty               |-> orderQty.value,
         price                  |-> price.value,
         displayPrice           |-> displayPrice.value,
         workingPrice           |-> workingPrice.value,
         leavesQty              |-> leavesQty.value,
         side                   |-> side.value,
         ordType                |-> ordType.value,
         baseLiquidityIndicator |-> baseLiquidityIndicator.value,
         subLiquidityIndicator  |-> subLiquidityIndicator.value ], subLiquidityIndicator.rest)

ZeroOrderAcknowledgementEuEquitiesV1 ==
    [ inFlight               |-> [i \in 1 .. 2 |-> 0],
      transactionTime        |-> [i \in 1 .. 8 |-> 0],
      orderId                |-> [i \in 1 .. 8 |-> 0],
      clearingFirm           |-> [i \in 1 .. 4 |-> 0],
      clearingAccount        |-> [i \in 1 .. 4 |-> 0],
      clOrdId                |-> [i \in 1 .. 20 |-> 0],
      symbol                 |-> [i \in 1 .. 8 |-> 0],
      orderQty               |-> [i \in 1 .. 4 |-> 0],
      price                  |-> [i \in 1 .. 8 |-> 0],
      displayPrice           |-> [i \in 1 .. 8 |-> 0],
      workingPrice           |-> [i \in 1 .. 8 |-> 0],
      leavesQty              |-> [i \in 1 .. 4 |-> 0],
      side                   |-> [i \in 1 .. 1 |-> 0],
      ordType                |-> [i \in 1 .. 1 |-> 0],
      baseLiquidityIndicator |-> [i \in 1 .. 1 |-> 0],
      subLiquidityIndicator  |-> [i \in 1 .. 1 |-> 0] ]

(* Order Acknowledgement Eu Equities V 1 at zero, then each field in turn at the values it is checked at *)
CheckedOrderAcknowledgementEuEquitiesV1 ==
    { ZeroOrderAcknowledgementEuEquitiesV1 }
        \cup { [ZeroOrderAcknowledgementEuEquitiesV1 EXCEPT !.inFlight = one] : one \in Sample(2) }
        \cup { [ZeroOrderAcknowledgementEuEquitiesV1 EXCEPT !.transactionTime = one] : one \in Sample(8) }
        \cup { [ZeroOrderAcknowledgementEuEquitiesV1 EXCEPT !.orderId = one] : one \in Sample(8) }
        \cup { [ZeroOrderAcknowledgementEuEquitiesV1 EXCEPT !.clearingFirm = one] : one \in Sample(4) }
        \cup { [ZeroOrderAcknowledgementEuEquitiesV1 EXCEPT !.clearingAccount = one] : one \in Sample(4) }
        \cup { [ZeroOrderAcknowledgementEuEquitiesV1 EXCEPT !.clOrdId = one] : one \in Sample(20) }
        \cup { [ZeroOrderAcknowledgementEuEquitiesV1 EXCEPT !.symbol = one] : one \in Sample(8) }
        \cup { [ZeroOrderAcknowledgementEuEquitiesV1 EXCEPT !.orderQty = one] : one \in Sample(4) }
        \cup { [ZeroOrderAcknowledgementEuEquitiesV1 EXCEPT !.price = one] : one \in Sample(8) }
        \cup { [ZeroOrderAcknowledgementEuEquitiesV1 EXCEPT !.displayPrice = one] : one \in Sample(8) }
        \cup { [ZeroOrderAcknowledgementEuEquitiesV1 EXCEPT !.workingPrice = one] : one \in Sample(8) }
        \cup { [ZeroOrderAcknowledgementEuEquitiesV1 EXCEPT !.leavesQty = one] : one \in Sample(4) }
        \cup { [ZeroOrderAcknowledgementEuEquitiesV1 EXCEPT !.side = one] : one \in Sample(1) }
        \cup { [ZeroOrderAcknowledgementEuEquitiesV1 EXCEPT !.ordType = one] : one \in Sample(1) }
        \cup { [ZeroOrderAcknowledgementEuEquitiesV1 EXCEPT !.baseLiquidityIndicator = one] : one \in Sample(1) }
        \cup { [ZeroOrderAcknowledgementEuEquitiesV1 EXCEPT !.subLiquidityIndicator = one] : one \in Sample(1) }

(***************************************************************************)
(* Order Rejected Eu Equities V 1: 95 bytes                                *)
(***************************************************************************)

OrderRejectedEuEquitiesV1 ==
    [ inFlight          : Sample(2),
      transactionTime   : Sample(8),
      clearingFirm      : Sample(4),
      clOrdId           : Sample(20),
      orderRejectReason : Sample(1),
      text              : Sample(60) ]

EncodeOrderRejectedEuEquitiesV1(message) ==
    message.inFlight
        \o message.transactionTime
        \o message.clearingFirm
        \o message.clOrdId
        \o message.orderRejectReason
        \o message.text

DecodeOrderRejectedEuEquitiesV1(bytes) ==
    LET inFlight == ReadBytes(bytes, 2) IN IF ~inFlight.ok THEN Fail ELSE
    LET transactionTime == ReadBytes(inFlight.rest, 8) IN IF ~transactionTime.ok THEN Fail ELSE
    LET clearingFirm == ReadBytes(transactionTime.rest, 4) IN IF ~clearingFirm.ok THEN Fail ELSE
    LET clOrdId == ReadBytes(clearingFirm.rest, 20) IN IF ~clOrdId.ok THEN Fail ELSE
    LET orderRejectReason == ReadBytes(clOrdId.rest, 1) IN IF ~orderRejectReason.ok THEN Fail ELSE
    LET text == ReadBytes(orderRejectReason.rest, 60) IN IF ~text.ok THEN Fail ELSE
    Ok([ inFlight          |-> inFlight.value,
         transactionTime   |-> transactionTime.value,
         clearingFirm      |-> clearingFirm.value,
         clOrdId           |-> clOrdId.value,
         orderRejectReason |-> orderRejectReason.value,
         text              |-> text.value ], text.rest)

ZeroOrderRejectedEuEquitiesV1 ==
    [ inFlight          |-> [i \in 1 .. 2 |-> 0],
      transactionTime   |-> [i \in 1 .. 8 |-> 0],
      clearingFirm      |-> [i \in 1 .. 4 |-> 0],
      clOrdId           |-> [i \in 1 .. 20 |-> 0],
      orderRejectReason |-> [i \in 1 .. 1 |-> 0],
      text              |-> [i \in 1 .. 60 |-> 0] ]

(* Order Rejected Eu Equities V 1 at zero, then each field in turn at the values it is checked at *)
CheckedOrderRejectedEuEquitiesV1 ==
    { ZeroOrderRejectedEuEquitiesV1 }
        \cup { [ZeroOrderRejectedEuEquitiesV1 EXCEPT !.inFlight = one] : one \in Sample(2) }
        \cup { [ZeroOrderRejectedEuEquitiesV1 EXCEPT !.transactionTime = one] : one \in Sample(8) }
        \cup { [ZeroOrderRejectedEuEquitiesV1 EXCEPT !.clearingFirm = one] : one \in Sample(4) }
        \cup { [ZeroOrderRejectedEuEquitiesV1 EXCEPT !.clOrdId = one] : one \in Sample(20) }
        \cup { [ZeroOrderRejectedEuEquitiesV1 EXCEPT !.orderRejectReason = one] : one \in Sample(1) }
        \cup { [ZeroOrderRejectedEuEquitiesV1 EXCEPT !.text = one] : one \in Sample(60) }

(***************************************************************************)
(* Order Cancelled Eu Equities V 1: 35 bytes                               *)
(***************************************************************************)

OrderCancelledEuEquitiesV1 ==
    [ inFlight        : Sample(2),
      transactionTime : Sample(8),
      clearingFirm    : Sample(4),
      clOrdId         : Sample(20),
      cancelReason    : Sample(1) ]

EncodeOrderCancelledEuEquitiesV1(message) ==
    message.inFlight
        \o message.transactionTime
        \o message.clearingFirm
        \o message.clOrdId
        \o message.cancelReason

DecodeOrderCancelledEuEquitiesV1(bytes) ==
    LET inFlight == ReadBytes(bytes, 2) IN IF ~inFlight.ok THEN Fail ELSE
    LET transactionTime == ReadBytes(inFlight.rest, 8) IN IF ~transactionTime.ok THEN Fail ELSE
    LET clearingFirm == ReadBytes(transactionTime.rest, 4) IN IF ~clearingFirm.ok THEN Fail ELSE
    LET clOrdId == ReadBytes(clearingFirm.rest, 20) IN IF ~clOrdId.ok THEN Fail ELSE
    LET cancelReason == ReadBytes(clOrdId.rest, 1) IN IF ~cancelReason.ok THEN Fail ELSE
    Ok([ inFlight        |-> inFlight.value,
         transactionTime |-> transactionTime.value,
         clearingFirm    |-> clearingFirm.value,
         clOrdId         |-> clOrdId.value,
         cancelReason    |-> cancelReason.value ], cancelReason.rest)

ZeroOrderCancelledEuEquitiesV1 ==
    [ inFlight        |-> [i \in 1 .. 2 |-> 0],
      transactionTime |-> [i \in 1 .. 8 |-> 0],
      clearingFirm    |-> [i \in 1 .. 4 |-> 0],
      clOrdId         |-> [i \in 1 .. 20 |-> 0],
      cancelReason    |-> [i \in 1 .. 1 |-> 0] ]

(* Order Cancelled Eu Equities V 1 at zero, then each field in turn at the values it is checked at *)
CheckedOrderCancelledEuEquitiesV1 ==
    { ZeroOrderCancelledEuEquitiesV1 }
        \cup { [ZeroOrderCancelledEuEquitiesV1 EXCEPT !.inFlight = one] : one \in Sample(2) }
        \cup { [ZeroOrderCancelledEuEquitiesV1 EXCEPT !.transactionTime = one] : one \in Sample(8) }
        \cup { [ZeroOrderCancelledEuEquitiesV1 EXCEPT !.clearingFirm = one] : one \in Sample(4) }
        \cup { [ZeroOrderCancelledEuEquitiesV1 EXCEPT !.clOrdId = one] : one \in Sample(20) }
        \cup { [ZeroOrderCancelledEuEquitiesV1 EXCEPT !.cancelReason = one] : one \in Sample(1) }

(***************************************************************************)
(* Cancel Rejected Eu Equities V 1: 95 bytes                               *)
(***************************************************************************)

CancelRejectedEuEquitiesV1 ==
    [ inFlight           : Sample(2),
      transactionTime    : Sample(8),
      clearingFirm       : Sample(4),
      clOrdId            : Sample(20),
      cancelRejectReason : Sample(1),
      text               : Sample(60) ]

EncodeCancelRejectedEuEquitiesV1(message) ==
    message.inFlight
        \o message.transactionTime
        \o message.clearingFirm
        \o message.clOrdId
        \o message.cancelRejectReason
        \o message.text

DecodeCancelRejectedEuEquitiesV1(bytes) ==
    LET inFlight == ReadBytes(bytes, 2) IN IF ~inFlight.ok THEN Fail ELSE
    LET transactionTime == ReadBytes(inFlight.rest, 8) IN IF ~transactionTime.ok THEN Fail ELSE
    LET clearingFirm == ReadBytes(transactionTime.rest, 4) IN IF ~clearingFirm.ok THEN Fail ELSE
    LET clOrdId == ReadBytes(clearingFirm.rest, 20) IN IF ~clOrdId.ok THEN Fail ELSE
    LET cancelRejectReason == ReadBytes(clOrdId.rest, 1) IN IF ~cancelRejectReason.ok THEN Fail ELSE
    LET text == ReadBytes(cancelRejectReason.rest, 60) IN IF ~text.ok THEN Fail ELSE
    Ok([ inFlight           |-> inFlight.value,
         transactionTime    |-> transactionTime.value,
         clearingFirm       |-> clearingFirm.value,
         clOrdId            |-> clOrdId.value,
         cancelRejectReason |-> cancelRejectReason.value,
         text               |-> text.value ], text.rest)

ZeroCancelRejectedEuEquitiesV1 ==
    [ inFlight           |-> [i \in 1 .. 2 |-> 0],
      transactionTime    |-> [i \in 1 .. 8 |-> 0],
      clearingFirm       |-> [i \in 1 .. 4 |-> 0],
      clOrdId            |-> [i \in 1 .. 20 |-> 0],
      cancelRejectReason |-> [i \in 1 .. 1 |-> 0],
      text               |-> [i \in 1 .. 60 |-> 0] ]

(* Cancel Rejected Eu Equities V 1 at zero, then each field in turn at the values it is checked at *)
CheckedCancelRejectedEuEquitiesV1 ==
    { ZeroCancelRejectedEuEquitiesV1 }
        \cup { [ZeroCancelRejectedEuEquitiesV1 EXCEPT !.inFlight = one] : one \in Sample(2) }
        \cup { [ZeroCancelRejectedEuEquitiesV1 EXCEPT !.transactionTime = one] : one \in Sample(8) }
        \cup { [ZeroCancelRejectedEuEquitiesV1 EXCEPT !.clearingFirm = one] : one \in Sample(4) }
        \cup { [ZeroCancelRejectedEuEquitiesV1 EXCEPT !.clOrdId = one] : one \in Sample(20) }
        \cup { [ZeroCancelRejectedEuEquitiesV1 EXCEPT !.cancelRejectReason = one] : one \in Sample(1) }
        \cup { [ZeroCancelRejectedEuEquitiesV1 EXCEPT !.text = one] : one \in Sample(60) }

(***************************************************************************)
(* Order Modified Eu Equities V 1: 112 bytes                               *)
(***************************************************************************)

OrderModifiedEuEquitiesV1 ==
    [ inFlight               : Sample(2),
      transactionTime        : Sample(8),
      clearingFirm           : Sample(4),
      clOrdId                : Sample(20),
      origClOrdId            : Sample(20),
      ordType                : Sample(1),
      baseLiquidityIndicator : Sample(1),
      orderId                : Sample(8),
      secondaryOrderId       : Sample(8),
      price                  : Sample(8),
      expireTime             : Sample(8),
      displayPrice           : Sample(8),
      workingPrice           : Sample(8),
      orderQty               : Sample(4),
      leavesQty              : Sample(4) ]

EncodeOrderModifiedEuEquitiesV1(message) ==
    message.inFlight
        \o message.transactionTime
        \o message.clearingFirm
        \o message.clOrdId
        \o message.origClOrdId
        \o message.ordType
        \o message.baseLiquidityIndicator
        \o message.orderId
        \o message.secondaryOrderId
        \o message.price
        \o message.expireTime
        \o message.displayPrice
        \o message.workingPrice
        \o message.orderQty
        \o message.leavesQty

DecodeOrderModifiedEuEquitiesV1(bytes) ==
    LET inFlight == ReadBytes(bytes, 2) IN IF ~inFlight.ok THEN Fail ELSE
    LET transactionTime == ReadBytes(inFlight.rest, 8) IN IF ~transactionTime.ok THEN Fail ELSE
    LET clearingFirm == ReadBytes(transactionTime.rest, 4) IN IF ~clearingFirm.ok THEN Fail ELSE
    LET clOrdId == ReadBytes(clearingFirm.rest, 20) IN IF ~clOrdId.ok THEN Fail ELSE
    LET origClOrdId == ReadBytes(clOrdId.rest, 20) IN IF ~origClOrdId.ok THEN Fail ELSE
    LET ordType == ReadBytes(origClOrdId.rest, 1) IN IF ~ordType.ok THEN Fail ELSE
    LET baseLiquidityIndicator == ReadBytes(ordType.rest, 1) IN IF ~baseLiquidityIndicator.ok THEN Fail ELSE
    LET orderId == ReadBytes(baseLiquidityIndicator.rest, 8) IN IF ~orderId.ok THEN Fail ELSE
    LET secondaryOrderId == ReadBytes(orderId.rest, 8) IN IF ~secondaryOrderId.ok THEN Fail ELSE
    LET price == ReadBytes(secondaryOrderId.rest, 8) IN IF ~price.ok THEN Fail ELSE
    LET expireTime == ReadBytes(price.rest, 8) IN IF ~expireTime.ok THEN Fail ELSE
    LET displayPrice == ReadBytes(expireTime.rest, 8) IN IF ~displayPrice.ok THEN Fail ELSE
    LET workingPrice == ReadBytes(displayPrice.rest, 8) IN IF ~workingPrice.ok THEN Fail ELSE
    LET orderQty == ReadBytes(workingPrice.rest, 4) IN IF ~orderQty.ok THEN Fail ELSE
    LET leavesQty == ReadBytes(orderQty.rest, 4) IN IF ~leavesQty.ok THEN Fail ELSE
    Ok([ inFlight               |-> inFlight.value,
         transactionTime        |-> transactionTime.value,
         clearingFirm           |-> clearingFirm.value,
         clOrdId                |-> clOrdId.value,
         origClOrdId            |-> origClOrdId.value,
         ordType                |-> ordType.value,
         baseLiquidityIndicator |-> baseLiquidityIndicator.value,
         orderId                |-> orderId.value,
         secondaryOrderId       |-> secondaryOrderId.value,
         price                  |-> price.value,
         expireTime             |-> expireTime.value,
         displayPrice           |-> displayPrice.value,
         workingPrice           |-> workingPrice.value,
         orderQty               |-> orderQty.value,
         leavesQty              |-> leavesQty.value ], leavesQty.rest)

ZeroOrderModifiedEuEquitiesV1 ==
    [ inFlight               |-> [i \in 1 .. 2 |-> 0],
      transactionTime        |-> [i \in 1 .. 8 |-> 0],
      clearingFirm           |-> [i \in 1 .. 4 |-> 0],
      clOrdId                |-> [i \in 1 .. 20 |-> 0],
      origClOrdId            |-> [i \in 1 .. 20 |-> 0],
      ordType                |-> [i \in 1 .. 1 |-> 0],
      baseLiquidityIndicator |-> [i \in 1 .. 1 |-> 0],
      orderId                |-> [i \in 1 .. 8 |-> 0],
      secondaryOrderId       |-> [i \in 1 .. 8 |-> 0],
      price                  |-> [i \in 1 .. 8 |-> 0],
      expireTime             |-> [i \in 1 .. 8 |-> 0],
      displayPrice           |-> [i \in 1 .. 8 |-> 0],
      workingPrice           |-> [i \in 1 .. 8 |-> 0],
      orderQty               |-> [i \in 1 .. 4 |-> 0],
      leavesQty              |-> [i \in 1 .. 4 |-> 0] ]

(* Order Modified Eu Equities V 1 at zero, then each field in turn at the values it is checked at *)
CheckedOrderModifiedEuEquitiesV1 ==
    { ZeroOrderModifiedEuEquitiesV1 }
        \cup { [ZeroOrderModifiedEuEquitiesV1 EXCEPT !.inFlight = one] : one \in Sample(2) }
        \cup { [ZeroOrderModifiedEuEquitiesV1 EXCEPT !.transactionTime = one] : one \in Sample(8) }
        \cup { [ZeroOrderModifiedEuEquitiesV1 EXCEPT !.clearingFirm = one] : one \in Sample(4) }
        \cup { [ZeroOrderModifiedEuEquitiesV1 EXCEPT !.clOrdId = one] : one \in Sample(20) }
        \cup { [ZeroOrderModifiedEuEquitiesV1 EXCEPT !.origClOrdId = one] : one \in Sample(20) }
        \cup { [ZeroOrderModifiedEuEquitiesV1 EXCEPT !.ordType = one] : one \in Sample(1) }
        \cup { [ZeroOrderModifiedEuEquitiesV1 EXCEPT !.baseLiquidityIndicator = one] : one \in Sample(1) }
        \cup { [ZeroOrderModifiedEuEquitiesV1 EXCEPT !.orderId = one] : one \in Sample(8) }
        \cup { [ZeroOrderModifiedEuEquitiesV1 EXCEPT !.secondaryOrderId = one] : one \in Sample(8) }
        \cup { [ZeroOrderModifiedEuEquitiesV1 EXCEPT !.price = one] : one \in Sample(8) }
        \cup { [ZeroOrderModifiedEuEquitiesV1 EXCEPT !.expireTime = one] : one \in Sample(8) }
        \cup { [ZeroOrderModifiedEuEquitiesV1 EXCEPT !.displayPrice = one] : one \in Sample(8) }
        \cup { [ZeroOrderModifiedEuEquitiesV1 EXCEPT !.workingPrice = one] : one \in Sample(8) }
        \cup { [ZeroOrderModifiedEuEquitiesV1 EXCEPT !.orderQty = one] : one \in Sample(4) }
        \cup { [ZeroOrderModifiedEuEquitiesV1 EXCEPT !.leavesQty = one] : one \in Sample(4) }

(***************************************************************************)
(* Modify Rejected Eu Equities V 1: 115 bytes                              *)
(***************************************************************************)

ModifyRejectedEuEquitiesV1 ==
    [ inFlight           : Sample(2),
      transactionTime    : Sample(8),
      clearingFirm       : Sample(4),
      clOrdId            : Sample(20),
      origClOrdId        : Sample(20),
      modifyRejectReason : Sample(1),
      text               : Sample(60) ]

EncodeModifyRejectedEuEquitiesV1(message) ==
    message.inFlight
        \o message.transactionTime
        \o message.clearingFirm
        \o message.clOrdId
        \o message.origClOrdId
        \o message.modifyRejectReason
        \o message.text

DecodeModifyRejectedEuEquitiesV1(bytes) ==
    LET inFlight == ReadBytes(bytes, 2) IN IF ~inFlight.ok THEN Fail ELSE
    LET transactionTime == ReadBytes(inFlight.rest, 8) IN IF ~transactionTime.ok THEN Fail ELSE
    LET clearingFirm == ReadBytes(transactionTime.rest, 4) IN IF ~clearingFirm.ok THEN Fail ELSE
    LET clOrdId == ReadBytes(clearingFirm.rest, 20) IN IF ~clOrdId.ok THEN Fail ELSE
    LET origClOrdId == ReadBytes(clOrdId.rest, 20) IN IF ~origClOrdId.ok THEN Fail ELSE
    LET modifyRejectReason == ReadBytes(origClOrdId.rest, 1) IN IF ~modifyRejectReason.ok THEN Fail ELSE
    LET text == ReadBytes(modifyRejectReason.rest, 60) IN IF ~text.ok THEN Fail ELSE
    Ok([ inFlight           |-> inFlight.value,
         transactionTime    |-> transactionTime.value,
         clearingFirm       |-> clearingFirm.value,
         clOrdId            |-> clOrdId.value,
         origClOrdId        |-> origClOrdId.value,
         modifyRejectReason |-> modifyRejectReason.value,
         text               |-> text.value ], text.rest)

ZeroModifyRejectedEuEquitiesV1 ==
    [ inFlight           |-> [i \in 1 .. 2 |-> 0],
      transactionTime    |-> [i \in 1 .. 8 |-> 0],
      clearingFirm       |-> [i \in 1 .. 4 |-> 0],
      clOrdId            |-> [i \in 1 .. 20 |-> 0],
      origClOrdId        |-> [i \in 1 .. 20 |-> 0],
      modifyRejectReason |-> [i \in 1 .. 1 |-> 0],
      text               |-> [i \in 1 .. 60 |-> 0] ]

(* Modify Rejected Eu Equities V 1 at zero, then each field in turn at the values it is checked at *)
CheckedModifyRejectedEuEquitiesV1 ==
    { ZeroModifyRejectedEuEquitiesV1 }
        \cup { [ZeroModifyRejectedEuEquitiesV1 EXCEPT !.inFlight = one] : one \in Sample(2) }
        \cup { [ZeroModifyRejectedEuEquitiesV1 EXCEPT !.transactionTime = one] : one \in Sample(8) }
        \cup { [ZeroModifyRejectedEuEquitiesV1 EXCEPT !.clearingFirm = one] : one \in Sample(4) }
        \cup { [ZeroModifyRejectedEuEquitiesV1 EXCEPT !.clOrdId = one] : one \in Sample(20) }
        \cup { [ZeroModifyRejectedEuEquitiesV1 EXCEPT !.origClOrdId = one] : one \in Sample(20) }
        \cup { [ZeroModifyRejectedEuEquitiesV1 EXCEPT !.modifyRejectReason = one] : one \in Sample(1) }
        \cup { [ZeroModifyRejectedEuEquitiesV1 EXCEPT !.text = one] : one \in Sample(60) }

(***************************************************************************)
(* Order Execution Eu Equities V 1: 101 bytes                              *)
(***************************************************************************)

OrderExecutionEuEquitiesV1 ==
    [ inFlight               : Sample(2),
      transactionTime        : Sample(8),
      orderId                : Sample(8),
      secondaryOrderId       : Sample(8),
      execId                 : Sample(8),
      clearingFirm           : Sample(4),
      clearingAccount        : Sample(4),
      clOrdId                : Sample(20),
      symbol                 : Sample(8),
      lastShares             : Sample(4),
      lastPx                 : Sample(8),
      leavesQty              : Sample(4),
      side                   : Sample(1),
      baseLiquidityIndicator : Sample(1),
      subLiquidityIndicator  : Sample(1),
      contraBroker           : Sample(4),
      lastMkt                : Sample(4),
      feeCode                : Sample(2),
      ccp                    : Sample(1),
      waiverType             : Sample(1) ]

EncodeOrderExecutionEuEquitiesV1(message) ==
    message.inFlight
        \o message.transactionTime
        \o message.orderId
        \o message.secondaryOrderId
        \o message.execId
        \o message.clearingFirm
        \o message.clearingAccount
        \o message.clOrdId
        \o message.symbol
        \o message.lastShares
        \o message.lastPx
        \o message.leavesQty
        \o message.side
        \o message.baseLiquidityIndicator
        \o message.subLiquidityIndicator
        \o message.contraBroker
        \o message.lastMkt
        \o message.feeCode
        \o message.ccp
        \o message.waiverType

DecodeOrderExecutionEuEquitiesV1(bytes) ==
    LET inFlight == ReadBytes(bytes, 2) IN IF ~inFlight.ok THEN Fail ELSE
    LET transactionTime == ReadBytes(inFlight.rest, 8) IN IF ~transactionTime.ok THEN Fail ELSE
    LET orderId == ReadBytes(transactionTime.rest, 8) IN IF ~orderId.ok THEN Fail ELSE
    LET secondaryOrderId == ReadBytes(orderId.rest, 8) IN IF ~secondaryOrderId.ok THEN Fail ELSE
    LET execId == ReadBytes(secondaryOrderId.rest, 8) IN IF ~execId.ok THEN Fail ELSE
    LET clearingFirm == ReadBytes(execId.rest, 4) IN IF ~clearingFirm.ok THEN Fail ELSE
    LET clearingAccount == ReadBytes(clearingFirm.rest, 4) IN IF ~clearingAccount.ok THEN Fail ELSE
    LET clOrdId == ReadBytes(clearingAccount.rest, 20) IN IF ~clOrdId.ok THEN Fail ELSE
    LET symbol == ReadBytes(clOrdId.rest, 8) IN IF ~symbol.ok THEN Fail ELSE
    LET lastShares == ReadBytes(symbol.rest, 4) IN IF ~lastShares.ok THEN Fail ELSE
    LET lastPx == ReadBytes(lastShares.rest, 8) IN IF ~lastPx.ok THEN Fail ELSE
    LET leavesQty == ReadBytes(lastPx.rest, 4) IN IF ~leavesQty.ok THEN Fail ELSE
    LET side == ReadBytes(leavesQty.rest, 1) IN IF ~side.ok THEN Fail ELSE
    LET baseLiquidityIndicator == ReadBytes(side.rest, 1) IN IF ~baseLiquidityIndicator.ok THEN Fail ELSE
    LET subLiquidityIndicator == ReadBytes(baseLiquidityIndicator.rest, 1) IN IF ~subLiquidityIndicator.ok THEN Fail ELSE
    LET contraBroker == ReadBytes(subLiquidityIndicator.rest, 4) IN IF ~contraBroker.ok THEN Fail ELSE
    LET lastMkt == ReadBytes(contraBroker.rest, 4) IN IF ~lastMkt.ok THEN Fail ELSE
    LET feeCode == ReadBytes(lastMkt.rest, 2) IN IF ~feeCode.ok THEN Fail ELSE
    LET ccp == ReadBytes(feeCode.rest, 1) IN IF ~ccp.ok THEN Fail ELSE
    LET waiverType == ReadBytes(ccp.rest, 1) IN IF ~waiverType.ok THEN Fail ELSE
    Ok([ inFlight               |-> inFlight.value,
         transactionTime        |-> transactionTime.value,
         orderId                |-> orderId.value,
         secondaryOrderId       |-> secondaryOrderId.value,
         execId                 |-> execId.value,
         clearingFirm           |-> clearingFirm.value,
         clearingAccount        |-> clearingAccount.value,
         clOrdId                |-> clOrdId.value,
         symbol                 |-> symbol.value,
         lastShares             |-> lastShares.value,
         lastPx                 |-> lastPx.value,
         leavesQty              |-> leavesQty.value,
         side                   |-> side.value,
         baseLiquidityIndicator |-> baseLiquidityIndicator.value,
         subLiquidityIndicator  |-> subLiquidityIndicator.value,
         contraBroker           |-> contraBroker.value,
         lastMkt                |-> lastMkt.value,
         feeCode                |-> feeCode.value,
         ccp                    |-> ccp.value,
         waiverType             |-> waiverType.value ], waiverType.rest)

ZeroOrderExecutionEuEquitiesV1 ==
    [ inFlight               |-> [i \in 1 .. 2 |-> 0],
      transactionTime        |-> [i \in 1 .. 8 |-> 0],
      orderId                |-> [i \in 1 .. 8 |-> 0],
      secondaryOrderId       |-> [i \in 1 .. 8 |-> 0],
      execId                 |-> [i \in 1 .. 8 |-> 0],
      clearingFirm           |-> [i \in 1 .. 4 |-> 0],
      clearingAccount        |-> [i \in 1 .. 4 |-> 0],
      clOrdId                |-> [i \in 1 .. 20 |-> 0],
      symbol                 |-> [i \in 1 .. 8 |-> 0],
      lastShares             |-> [i \in 1 .. 4 |-> 0],
      lastPx                 |-> [i \in 1 .. 8 |-> 0],
      leavesQty              |-> [i \in 1 .. 4 |-> 0],
      side                   |-> [i \in 1 .. 1 |-> 0],
      baseLiquidityIndicator |-> [i \in 1 .. 1 |-> 0],
      subLiquidityIndicator  |-> [i \in 1 .. 1 |-> 0],
      contraBroker           |-> [i \in 1 .. 4 |-> 0],
      lastMkt                |-> [i \in 1 .. 4 |-> 0],
      feeCode                |-> [i \in 1 .. 2 |-> 0],
      ccp                    |-> [i \in 1 .. 1 |-> 0],
      waiverType             |-> [i \in 1 .. 1 |-> 0] ]

(* Order Execution Eu Equities V 1 at zero, then each field in turn at the values it is checked at *)
CheckedOrderExecutionEuEquitiesV1 ==
    { ZeroOrderExecutionEuEquitiesV1 }
        \cup { [ZeroOrderExecutionEuEquitiesV1 EXCEPT !.inFlight = one] : one \in Sample(2) }
        \cup { [ZeroOrderExecutionEuEquitiesV1 EXCEPT !.transactionTime = one] : one \in Sample(8) }
        \cup { [ZeroOrderExecutionEuEquitiesV1 EXCEPT !.orderId = one] : one \in Sample(8) }
        \cup { [ZeroOrderExecutionEuEquitiesV1 EXCEPT !.secondaryOrderId = one] : one \in Sample(8) }
        \cup { [ZeroOrderExecutionEuEquitiesV1 EXCEPT !.execId = one] : one \in Sample(8) }
        \cup { [ZeroOrderExecutionEuEquitiesV1 EXCEPT !.clearingFirm = one] : one \in Sample(4) }
        \cup { [ZeroOrderExecutionEuEquitiesV1 EXCEPT !.clearingAccount = one] : one \in Sample(4) }
        \cup { [ZeroOrderExecutionEuEquitiesV1 EXCEPT !.clOrdId = one] : one \in Sample(20) }
        \cup { [ZeroOrderExecutionEuEquitiesV1 EXCEPT !.symbol = one] : one \in Sample(8) }
        \cup { [ZeroOrderExecutionEuEquitiesV1 EXCEPT !.lastShares = one] : one \in Sample(4) }
        \cup { [ZeroOrderExecutionEuEquitiesV1 EXCEPT !.lastPx = one] : one \in Sample(8) }
        \cup { [ZeroOrderExecutionEuEquitiesV1 EXCEPT !.leavesQty = one] : one \in Sample(4) }
        \cup { [ZeroOrderExecutionEuEquitiesV1 EXCEPT !.side = one] : one \in Sample(1) }
        \cup { [ZeroOrderExecutionEuEquitiesV1 EXCEPT !.baseLiquidityIndicator = one] : one \in Sample(1) }
        \cup { [ZeroOrderExecutionEuEquitiesV1 EXCEPT !.subLiquidityIndicator = one] : one \in Sample(1) }
        \cup { [ZeroOrderExecutionEuEquitiesV1 EXCEPT !.contraBroker = one] : one \in Sample(4) }
        \cup { [ZeroOrderExecutionEuEquitiesV1 EXCEPT !.lastMkt = one] : one \in Sample(4) }
        \cup { [ZeroOrderExecutionEuEquitiesV1 EXCEPT !.feeCode = one] : one \in Sample(2) }
        \cup { [ZeroOrderExecutionEuEquitiesV1 EXCEPT !.ccp = one] : one \in Sample(1) }
        \cup { [ZeroOrderExecutionEuEquitiesV1 EXCEPT !.waiverType = one] : one \in Sample(1) }

(***************************************************************************)
(* Purge Acknowledgement Eu Equities V 1: 34 bytes                         *)
(***************************************************************************)

PurgeAcknowledgementEuEquitiesV1 ==
    [ inFlight            : Sample(2),
      transactionTime     : Sample(8),
      massCancelId        : Sample(20),
      cancelledOrderCount : Sample(4) ]

EncodePurgeAcknowledgementEuEquitiesV1(message) ==
    message.inFlight
        \o message.transactionTime
        \o message.massCancelId
        \o message.cancelledOrderCount

DecodePurgeAcknowledgementEuEquitiesV1(bytes) ==
    LET inFlight == ReadBytes(bytes, 2) IN IF ~inFlight.ok THEN Fail ELSE
    LET transactionTime == ReadBytes(inFlight.rest, 8) IN IF ~transactionTime.ok THEN Fail ELSE
    LET massCancelId == ReadBytes(transactionTime.rest, 20) IN IF ~massCancelId.ok THEN Fail ELSE
    LET cancelledOrderCount == ReadBytes(massCancelId.rest, 4) IN IF ~cancelledOrderCount.ok THEN Fail ELSE
    Ok([ inFlight            |-> inFlight.value,
         transactionTime     |-> transactionTime.value,
         massCancelId        |-> massCancelId.value,
         cancelledOrderCount |-> cancelledOrderCount.value ], cancelledOrderCount.rest)

ZeroPurgeAcknowledgementEuEquitiesV1 ==
    [ inFlight            |-> [i \in 1 .. 2 |-> 0],
      transactionTime     |-> [i \in 1 .. 8 |-> 0],
      massCancelId        |-> [i \in 1 .. 20 |-> 0],
      cancelledOrderCount |-> [i \in 1 .. 4 |-> 0] ]

(* Purge Acknowledgement Eu Equities V 1 at zero, then each field in turn at the values it is checked at *)
CheckedPurgeAcknowledgementEuEquitiesV1 ==
    { ZeroPurgeAcknowledgementEuEquitiesV1 }
        \cup { [ZeroPurgeAcknowledgementEuEquitiesV1 EXCEPT !.inFlight = one] : one \in Sample(2) }
        \cup { [ZeroPurgeAcknowledgementEuEquitiesV1 EXCEPT !.transactionTime = one] : one \in Sample(8) }
        \cup { [ZeroPurgeAcknowledgementEuEquitiesV1 EXCEPT !.massCancelId = one] : one \in Sample(20) }
        \cup { [ZeroPurgeAcknowledgementEuEquitiesV1 EXCEPT !.cancelledOrderCount = one] : one \in Sample(4) }

(***************************************************************************)
(* Purge Rejected Eu Equities V 1: 91 bytes                                *)
(***************************************************************************)

PurgeRejectedEuEquitiesV1 ==
    [ inFlight          : Sample(2),
      transactionTime   : Sample(8),
      massCancelId      : Sample(20),
      purgeRejectReason : Sample(1),
      text              : Sample(60) ]

EncodePurgeRejectedEuEquitiesV1(message) ==
    message.inFlight
        \o message.transactionTime
        \o message.massCancelId
        \o message.purgeRejectReason
        \o message.text

DecodePurgeRejectedEuEquitiesV1(bytes) ==
    LET inFlight == ReadBytes(bytes, 2) IN IF ~inFlight.ok THEN Fail ELSE
    LET transactionTime == ReadBytes(inFlight.rest, 8) IN IF ~transactionTime.ok THEN Fail ELSE
    LET massCancelId == ReadBytes(transactionTime.rest, 20) IN IF ~massCancelId.ok THEN Fail ELSE
    LET purgeRejectReason == ReadBytes(massCancelId.rest, 1) IN IF ~purgeRejectReason.ok THEN Fail ELSE
    LET text == ReadBytes(purgeRejectReason.rest, 60) IN IF ~text.ok THEN Fail ELSE
    Ok([ inFlight          |-> inFlight.value,
         transactionTime   |-> transactionTime.value,
         massCancelId      |-> massCancelId.value,
         purgeRejectReason |-> purgeRejectReason.value,
         text              |-> text.value ], text.rest)

ZeroPurgeRejectedEuEquitiesV1 ==
    [ inFlight          |-> [i \in 1 .. 2 |-> 0],
      transactionTime   |-> [i \in 1 .. 8 |-> 0],
      massCancelId      |-> [i \in 1 .. 20 |-> 0],
      purgeRejectReason |-> [i \in 1 .. 1 |-> 0],
      text              |-> [i \in 1 .. 60 |-> 0] ]

(* Purge Rejected Eu Equities V 1 at zero, then each field in turn at the values it is checked at *)
CheckedPurgeRejectedEuEquitiesV1 ==
    { ZeroPurgeRejectedEuEquitiesV1 }
        \cup { [ZeroPurgeRejectedEuEquitiesV1 EXCEPT !.inFlight = one] : one \in Sample(2) }
        \cup { [ZeroPurgeRejectedEuEquitiesV1 EXCEPT !.transactionTime = one] : one \in Sample(8) }
        \cup { [ZeroPurgeRejectedEuEquitiesV1 EXCEPT !.massCancelId = one] : one \in Sample(20) }
        \cup { [ZeroPurgeRejectedEuEquitiesV1 EXCEPT !.purgeRejectReason = one] : one \in Sample(1) }
        \cup { [ZeroPurgeRejectedEuEquitiesV1 EXCEPT !.text = one] : one \in Sample(60) }

(***************************************************************************)
(* Order Restated Eu Equities V 1: 96 bytes                                *)
(***************************************************************************)

OrderRestatedEuEquitiesV1 ==
    [ inFlight               : Sample(2),
      transactionTime        : Sample(8),
      clearingFirm           : Sample(4),
      clOrdId                : Sample(20),
      orderRestatementReason : Sample(1),
      baseLiquidityIndicator : Sample(1),
      orderId                : Sample(8),
      secondaryOrderId       : Sample(8),
      price                  : Sample(8),
      displayPrice           : Sample(8),
      workingPrice           : Sample(8),
      orderQty               : Sample(4),
      leavesQty              : Sample(4),
      lastPx                 : Sample(8),
      lastShares             : Sample(4) ]

EncodeOrderRestatedEuEquitiesV1(message) ==
    message.inFlight
        \o message.transactionTime
        \o message.clearingFirm
        \o message.clOrdId
        \o message.orderRestatementReason
        \o message.baseLiquidityIndicator
        \o message.orderId
        \o message.secondaryOrderId
        \o message.price
        \o message.displayPrice
        \o message.workingPrice
        \o message.orderQty
        \o message.leavesQty
        \o message.lastPx
        \o message.lastShares

DecodeOrderRestatedEuEquitiesV1(bytes) ==
    LET inFlight == ReadBytes(bytes, 2) IN IF ~inFlight.ok THEN Fail ELSE
    LET transactionTime == ReadBytes(inFlight.rest, 8) IN IF ~transactionTime.ok THEN Fail ELSE
    LET clearingFirm == ReadBytes(transactionTime.rest, 4) IN IF ~clearingFirm.ok THEN Fail ELSE
    LET clOrdId == ReadBytes(clearingFirm.rest, 20) IN IF ~clOrdId.ok THEN Fail ELSE
    LET orderRestatementReason == ReadBytes(clOrdId.rest, 1) IN IF ~orderRestatementReason.ok THEN Fail ELSE
    LET baseLiquidityIndicator == ReadBytes(orderRestatementReason.rest, 1) IN IF ~baseLiquidityIndicator.ok THEN Fail ELSE
    LET orderId == ReadBytes(baseLiquidityIndicator.rest, 8) IN IF ~orderId.ok THEN Fail ELSE
    LET secondaryOrderId == ReadBytes(orderId.rest, 8) IN IF ~secondaryOrderId.ok THEN Fail ELSE
    LET price == ReadBytes(secondaryOrderId.rest, 8) IN IF ~price.ok THEN Fail ELSE
    LET displayPrice == ReadBytes(price.rest, 8) IN IF ~displayPrice.ok THEN Fail ELSE
    LET workingPrice == ReadBytes(displayPrice.rest, 8) IN IF ~workingPrice.ok THEN Fail ELSE
    LET orderQty == ReadBytes(workingPrice.rest, 4) IN IF ~orderQty.ok THEN Fail ELSE
    LET leavesQty == ReadBytes(orderQty.rest, 4) IN IF ~leavesQty.ok THEN Fail ELSE
    LET lastPx == ReadBytes(leavesQty.rest, 8) IN IF ~lastPx.ok THEN Fail ELSE
    LET lastShares == ReadBytes(lastPx.rest, 4) IN IF ~lastShares.ok THEN Fail ELSE
    Ok([ inFlight               |-> inFlight.value,
         transactionTime        |-> transactionTime.value,
         clearingFirm           |-> clearingFirm.value,
         clOrdId                |-> clOrdId.value,
         orderRestatementReason |-> orderRestatementReason.value,
         baseLiquidityIndicator |-> baseLiquidityIndicator.value,
         orderId                |-> orderId.value,
         secondaryOrderId       |-> secondaryOrderId.value,
         price                  |-> price.value,
         displayPrice           |-> displayPrice.value,
         workingPrice           |-> workingPrice.value,
         orderQty               |-> orderQty.value,
         leavesQty              |-> leavesQty.value,
         lastPx                 |-> lastPx.value,
         lastShares             |-> lastShares.value ], lastShares.rest)

ZeroOrderRestatedEuEquitiesV1 ==
    [ inFlight               |-> [i \in 1 .. 2 |-> 0],
      transactionTime        |-> [i \in 1 .. 8 |-> 0],
      clearingFirm           |-> [i \in 1 .. 4 |-> 0],
      clOrdId                |-> [i \in 1 .. 20 |-> 0],
      orderRestatementReason |-> [i \in 1 .. 1 |-> 0],
      baseLiquidityIndicator |-> [i \in 1 .. 1 |-> 0],
      orderId                |-> [i \in 1 .. 8 |-> 0],
      secondaryOrderId       |-> [i \in 1 .. 8 |-> 0],
      price                  |-> [i \in 1 .. 8 |-> 0],
      displayPrice           |-> [i \in 1 .. 8 |-> 0],
      workingPrice           |-> [i \in 1 .. 8 |-> 0],
      orderQty               |-> [i \in 1 .. 4 |-> 0],
      leavesQty              |-> [i \in 1 .. 4 |-> 0],
      lastPx                 |-> [i \in 1 .. 8 |-> 0],
      lastShares             |-> [i \in 1 .. 4 |-> 0] ]

(* Order Restated Eu Equities V 1 at zero, then each field in turn at the values it is checked at *)
CheckedOrderRestatedEuEquitiesV1 ==
    { ZeroOrderRestatedEuEquitiesV1 }
        \cup { [ZeroOrderRestatedEuEquitiesV1 EXCEPT !.inFlight = one] : one \in Sample(2) }
        \cup { [ZeroOrderRestatedEuEquitiesV1 EXCEPT !.transactionTime = one] : one \in Sample(8) }
        \cup { [ZeroOrderRestatedEuEquitiesV1 EXCEPT !.clearingFirm = one] : one \in Sample(4) }
        \cup { [ZeroOrderRestatedEuEquitiesV1 EXCEPT !.clOrdId = one] : one \in Sample(20) }
        \cup { [ZeroOrderRestatedEuEquitiesV1 EXCEPT !.orderRestatementReason = one] : one \in Sample(1) }
        \cup { [ZeroOrderRestatedEuEquitiesV1 EXCEPT !.baseLiquidityIndicator = one] : one \in Sample(1) }
        \cup { [ZeroOrderRestatedEuEquitiesV1 EXCEPT !.orderId = one] : one \in Sample(8) }
        \cup { [ZeroOrderRestatedEuEquitiesV1 EXCEPT !.secondaryOrderId = one] : one \in Sample(8) }
        \cup { [ZeroOrderRestatedEuEquitiesV1 EXCEPT !.price = one] : one \in Sample(8) }
        \cup { [ZeroOrderRestatedEuEquitiesV1 EXCEPT !.displayPrice = one] : one \in Sample(8) }
        \cup { [ZeroOrderRestatedEuEquitiesV1 EXCEPT !.workingPrice = one] : one \in Sample(8) }
        \cup { [ZeroOrderRestatedEuEquitiesV1 EXCEPT !.orderQty = one] : one \in Sample(4) }
        \cup { [ZeroOrderRestatedEuEquitiesV1 EXCEPT !.leavesQty = one] : one \in Sample(4) }
        \cup { [ZeroOrderRestatedEuEquitiesV1 EXCEPT !.lastPx = one] : one \in Sample(8) }
        \cup { [ZeroOrderRestatedEuEquitiesV1 EXCEPT !.lastShares = one] : one \in Sample(4) }

(***************************************************************************)
(* Trade Cancel Correct Eu Equities V 1: 58 bytes                          *)
(***************************************************************************)

TradeCancelCorrectEuEquitiesV1 ==
    [ inFlight        : Sample(2),
      transactionTime : Sample(8),
      clearingFirm    : Sample(4),
      clOrdId         : Sample(20),
      orderId         : Sample(8),
      execRefId       : Sample(8),
      origTime        : Sample(8) ]

EncodeTradeCancelCorrectEuEquitiesV1(message) ==
    message.inFlight
        \o message.transactionTime
        \o message.clearingFirm
        \o message.clOrdId
        \o message.orderId
        \o message.execRefId
        \o message.origTime

DecodeTradeCancelCorrectEuEquitiesV1(bytes) ==
    LET inFlight == ReadBytes(bytes, 2) IN IF ~inFlight.ok THEN Fail ELSE
    LET transactionTime == ReadBytes(inFlight.rest, 8) IN IF ~transactionTime.ok THEN Fail ELSE
    LET clearingFirm == ReadBytes(transactionTime.rest, 4) IN IF ~clearingFirm.ok THEN Fail ELSE
    LET clOrdId == ReadBytes(clearingFirm.rest, 20) IN IF ~clOrdId.ok THEN Fail ELSE
    LET orderId == ReadBytes(clOrdId.rest, 8) IN IF ~orderId.ok THEN Fail ELSE
    LET execRefId == ReadBytes(orderId.rest, 8) IN IF ~execRefId.ok THEN Fail ELSE
    LET origTime == ReadBytes(execRefId.rest, 8) IN IF ~origTime.ok THEN Fail ELSE
    Ok([ inFlight        |-> inFlight.value,
         transactionTime |-> transactionTime.value,
         clearingFirm    |-> clearingFirm.value,
         clOrdId         |-> clOrdId.value,
         orderId         |-> orderId.value,
         execRefId       |-> execRefId.value,
         origTime        |-> origTime.value ], origTime.rest)

ZeroTradeCancelCorrectEuEquitiesV1 ==
    [ inFlight        |-> [i \in 1 .. 2 |-> 0],
      transactionTime |-> [i \in 1 .. 8 |-> 0],
      clearingFirm    |-> [i \in 1 .. 4 |-> 0],
      clOrdId         |-> [i \in 1 .. 20 |-> 0],
      orderId         |-> [i \in 1 .. 8 |-> 0],
      execRefId       |-> [i \in 1 .. 8 |-> 0],
      origTime        |-> [i \in 1 .. 8 |-> 0] ]

(* Trade Cancel Correct Eu Equities V 1 at zero, then each field in turn at the values it is checked at *)
CheckedTradeCancelCorrectEuEquitiesV1 ==
    { ZeroTradeCancelCorrectEuEquitiesV1 }
        \cup { [ZeroTradeCancelCorrectEuEquitiesV1 EXCEPT !.inFlight = one] : one \in Sample(2) }
        \cup { [ZeroTradeCancelCorrectEuEquitiesV1 EXCEPT !.transactionTime = one] : one \in Sample(8) }
        \cup { [ZeroTradeCancelCorrectEuEquitiesV1 EXCEPT !.clearingFirm = one] : one \in Sample(4) }
        \cup { [ZeroTradeCancelCorrectEuEquitiesV1 EXCEPT !.clOrdId = one] : one \in Sample(20) }
        \cup { [ZeroTradeCancelCorrectEuEquitiesV1 EXCEPT !.orderId = one] : one \in Sample(8) }
        \cup { [ZeroTradeCancelCorrectEuEquitiesV1 EXCEPT !.execRefId = one] : one \in Sample(8) }
        \cup { [ZeroTradeCancelCorrectEuEquitiesV1 EXCEPT !.origTime = one] : one \in Sample(8) }

(***************************************************************************)
(* Done For Day Eu Equities V 1: 42 bytes                                  *)
(***************************************************************************)

DoneForDayEuEquitiesV1 ==
    [ inFlight        : Sample(2),
      transactionTime : Sample(8),
      clearingFirm    : Sample(4),
      clOrdId         : Sample(20),
      symbol          : Sample(8) ]

EncodeDoneForDayEuEquitiesV1(message) ==
    message.inFlight
        \o message.transactionTime
        \o message.clearingFirm
        \o message.clOrdId
        \o message.symbol

DecodeDoneForDayEuEquitiesV1(bytes) ==
    LET inFlight == ReadBytes(bytes, 2) IN IF ~inFlight.ok THEN Fail ELSE
    LET transactionTime == ReadBytes(inFlight.rest, 8) IN IF ~transactionTime.ok THEN Fail ELSE
    LET clearingFirm == ReadBytes(transactionTime.rest, 4) IN IF ~clearingFirm.ok THEN Fail ELSE
    LET clOrdId == ReadBytes(clearingFirm.rest, 20) IN IF ~clOrdId.ok THEN Fail ELSE
    LET symbol == ReadBytes(clOrdId.rest, 8) IN IF ~symbol.ok THEN Fail ELSE
    Ok([ inFlight        |-> inFlight.value,
         transactionTime |-> transactionTime.value,
         clearingFirm    |-> clearingFirm.value,
         clOrdId         |-> clOrdId.value,
         symbol          |-> symbol.value ], symbol.rest)

ZeroDoneForDayEuEquitiesV1 ==
    [ inFlight        |-> [i \in 1 .. 2 |-> 0],
      transactionTime |-> [i \in 1 .. 8 |-> 0],
      clearingFirm    |-> [i \in 1 .. 4 |-> 0],
      clOrdId         |-> [i \in 1 .. 20 |-> 0],
      symbol          |-> [i \in 1 .. 8 |-> 0] ]

(* Done For Day Eu Equities V 1 at zero, then each field in turn at the values it is checked at *)
CheckedDoneForDayEuEquitiesV1 ==
    { ZeroDoneForDayEuEquitiesV1 }
        \cup { [ZeroDoneForDayEuEquitiesV1 EXCEPT !.inFlight = one] : one \in Sample(2) }
        \cup { [ZeroDoneForDayEuEquitiesV1 EXCEPT !.transactionTime = one] : one \in Sample(8) }
        \cup { [ZeroDoneForDayEuEquitiesV1 EXCEPT !.clearingFirm = one] : one \in Sample(4) }
        \cup { [ZeroDoneForDayEuEquitiesV1 EXCEPT !.clOrdId = one] : one \in Sample(20) }
        \cup { [ZeroDoneForDayEuEquitiesV1 EXCEPT !.symbol = one] : one \in Sample(8) }

(***************************************************************************)
(* Purge Reset Acknowledgement Eu Equities V 1: 19 bytes                   *)
(***************************************************************************)

PurgeResetAcknowledgementEuEquitiesV1 ==
    [ inFlight         : Sample(2),
      purgeResetId     : Sample(16),
      purgeResetResult : Sample(1) ]

EncodePurgeResetAcknowledgementEuEquitiesV1(message) ==
    message.inFlight
        \o message.purgeResetId
        \o message.purgeResetResult

DecodePurgeResetAcknowledgementEuEquitiesV1(bytes) ==
    LET inFlight == ReadBytes(bytes, 2) IN IF ~inFlight.ok THEN Fail ELSE
    LET purgeResetId == ReadBytes(inFlight.rest, 16) IN IF ~purgeResetId.ok THEN Fail ELSE
    LET purgeResetResult == ReadBytes(purgeResetId.rest, 1) IN IF ~purgeResetResult.ok THEN Fail ELSE
    Ok([ inFlight         |-> inFlight.value,
         purgeResetId     |-> purgeResetId.value,
         purgeResetResult |-> purgeResetResult.value ], purgeResetResult.rest)

ZeroPurgeResetAcknowledgementEuEquitiesV1 ==
    [ inFlight         |-> [i \in 1 .. 2 |-> 0],
      purgeResetId     |-> [i \in 1 .. 16 |-> 0],
      purgeResetResult |-> [i \in 1 .. 1 |-> 0] ]

(* Purge Reset Acknowledgement Eu Equities V 1 at zero, then each field in turn at the values it is checked at *)
CheckedPurgeResetAcknowledgementEuEquitiesV1 ==
    { ZeroPurgeResetAcknowledgementEuEquitiesV1 }
        \cup { [ZeroPurgeResetAcknowledgementEuEquitiesV1 EXCEPT !.inFlight = one] : one \in Sample(2) }
        \cup { [ZeroPurgeResetAcknowledgementEuEquitiesV1 EXCEPT !.purgeResetId = one] : one \in Sample(16) }
        \cup { [ZeroPurgeResetAcknowledgementEuEquitiesV1 EXCEPT !.purgeResetResult = one] : one \in Sample(1) }

(***************************************************************************)
(* Exchange Message, selected by Exchange Message Type                     *)
(***************************************************************************)

LoginResponseMessageCode == 501  \* 0x1f5
ReplayCompleteCode == 502  \* 0x1f6
LogoutResponseMessageCode == 503  \* 0x1f7
ServerHeartbeatCode == 504  \* 0x1f8
OrderAcknowledgementEuEquitiesV1Code == 7501  \* 0x1d4d
OrderRejectedEuEquitiesV1Code == 7502  \* 0x1d4e
OrderCancelledEuEquitiesV1Code == 7506  \* 0x1d52
CancelRejectedEuEquitiesV1Code == 7507  \* 0x1d53
OrderModifiedEuEquitiesV1Code == 7503  \* 0x1d4f
ModifyRejectedEuEquitiesV1Code == 7504  \* 0x1d50
OrderExecutionEuEquitiesV1Code == 7505  \* 0x1d51
PurgeAcknowledgementEuEquitiesV1Code == 7509  \* 0x1d55
PurgeRejectedEuEquitiesV1Code == 7510  \* 0x1d56
OrderRestatedEuEquitiesV1Code == 7511  \* 0x1d57
TradeCancelCorrectEuEquitiesV1Code == 7508  \* 0x1d54
DoneForDayEuEquitiesV1Code == 7512  \* 0x1d58
PurgeResetAcknowledgementEuEquitiesV1Code == 7513  \* 0x1d59

ExchangeMessage ==
    [ tag : {LoginResponseMessageCode}, body : LoginResponseMessage ]
        \cup [ tag : {ReplayCompleteCode}, body : {[empty |-> 0]} ]
        \cup [ tag : {LogoutResponseMessageCode}, body : LogoutResponseMessage ]
        \cup [ tag : {ServerHeartbeatCode}, body : {[empty |-> 0]} ]
        \cup [ tag : {OrderAcknowledgementEuEquitiesV1Code}, body : OrderAcknowledgementEuEquitiesV1 ]
        \cup [ tag : {OrderRejectedEuEquitiesV1Code}, body : OrderRejectedEuEquitiesV1 ]
        \cup [ tag : {OrderCancelledEuEquitiesV1Code}, body : OrderCancelledEuEquitiesV1 ]
        \cup [ tag : {CancelRejectedEuEquitiesV1Code}, body : CancelRejectedEuEquitiesV1 ]
        \cup [ tag : {OrderModifiedEuEquitiesV1Code}, body : OrderModifiedEuEquitiesV1 ]
        \cup [ tag : {ModifyRejectedEuEquitiesV1Code}, body : ModifyRejectedEuEquitiesV1 ]
        \cup [ tag : {OrderExecutionEuEquitiesV1Code}, body : OrderExecutionEuEquitiesV1 ]
        \cup [ tag : {PurgeAcknowledgementEuEquitiesV1Code}, body : PurgeAcknowledgementEuEquitiesV1 ]
        \cup [ tag : {PurgeRejectedEuEquitiesV1Code}, body : PurgeRejectedEuEquitiesV1 ]
        \cup [ tag : {OrderRestatedEuEquitiesV1Code}, body : OrderRestatedEuEquitiesV1 ]
        \cup [ tag : {TradeCancelCorrectEuEquitiesV1Code}, body : TradeCancelCorrectEuEquitiesV1 ]
        \cup [ tag : {DoneForDayEuEquitiesV1Code}, body : DoneForDayEuEquitiesV1 ]
        \cup [ tag : {PurgeResetAcknowledgementEuEquitiesV1Code}, body : PurgeResetAcknowledgementEuEquitiesV1 ]

EncodeExchangeMessage(message) ==
    CASE message.tag = LoginResponseMessageCode -> EncodeLoginResponseMessage(message.body)
      [] message.tag = ReplayCompleteCode -> << >>
      [] message.tag = LogoutResponseMessageCode -> EncodeLogoutResponseMessage(message.body)
      [] message.tag = ServerHeartbeatCode -> << >>
      [] message.tag = OrderAcknowledgementEuEquitiesV1Code -> EncodeOrderAcknowledgementEuEquitiesV1(message.body)
      [] message.tag = OrderRejectedEuEquitiesV1Code -> EncodeOrderRejectedEuEquitiesV1(message.body)
      [] message.tag = OrderCancelledEuEquitiesV1Code -> EncodeOrderCancelledEuEquitiesV1(message.body)
      [] message.tag = CancelRejectedEuEquitiesV1Code -> EncodeCancelRejectedEuEquitiesV1(message.body)
      [] message.tag = OrderModifiedEuEquitiesV1Code -> EncodeOrderModifiedEuEquitiesV1(message.body)
      [] message.tag = ModifyRejectedEuEquitiesV1Code -> EncodeModifyRejectedEuEquitiesV1(message.body)
      [] message.tag = OrderExecutionEuEquitiesV1Code -> EncodeOrderExecutionEuEquitiesV1(message.body)
      [] message.tag = PurgeAcknowledgementEuEquitiesV1Code -> EncodePurgeAcknowledgementEuEquitiesV1(message.body)
      [] message.tag = PurgeRejectedEuEquitiesV1Code -> EncodePurgeRejectedEuEquitiesV1(message.body)
      [] message.tag = OrderRestatedEuEquitiesV1Code -> EncodeOrderRestatedEuEquitiesV1(message.body)
      [] message.tag = TradeCancelCorrectEuEquitiesV1Code -> EncodeTradeCancelCorrectEuEquitiesV1(message.body)
      [] message.tag = DoneForDayEuEquitiesV1Code -> EncodeDoneForDayEuEquitiesV1(message.body)
      [] message.tag = PurgeResetAcknowledgementEuEquitiesV1Code -> EncodePurgeResetAcknowledgementEuEquitiesV1(message.body)

DecodeExchangeMessage(tag, bytes) ==
    LET read ==
            CASE tag = LoginResponseMessageCode -> DecodeLoginResponseMessage(bytes)
              [] tag = ReplayCompleteCode -> Ok([empty |-> 0], bytes)
              [] tag = LogoutResponseMessageCode -> DecodeLogoutResponseMessage(bytes)
              [] tag = ServerHeartbeatCode -> Ok([empty |-> 0], bytes)
              [] tag = OrderAcknowledgementEuEquitiesV1Code -> DecodeOrderAcknowledgementEuEquitiesV1(bytes)
              [] tag = OrderRejectedEuEquitiesV1Code -> DecodeOrderRejectedEuEquitiesV1(bytes)
              [] tag = OrderCancelledEuEquitiesV1Code -> DecodeOrderCancelledEuEquitiesV1(bytes)
              [] tag = CancelRejectedEuEquitiesV1Code -> DecodeCancelRejectedEuEquitiesV1(bytes)
              [] tag = OrderModifiedEuEquitiesV1Code -> DecodeOrderModifiedEuEquitiesV1(bytes)
              [] tag = ModifyRejectedEuEquitiesV1Code -> DecodeModifyRejectedEuEquitiesV1(bytes)
              [] tag = OrderExecutionEuEquitiesV1Code -> DecodeOrderExecutionEuEquitiesV1(bytes)
              [] tag = PurgeAcknowledgementEuEquitiesV1Code -> DecodePurgeAcknowledgementEuEquitiesV1(bytes)
              [] tag = PurgeRejectedEuEquitiesV1Code -> DecodePurgeRejectedEuEquitiesV1(bytes)
              [] tag = OrderRestatedEuEquitiesV1Code -> DecodeOrderRestatedEuEquitiesV1(bytes)
              [] tag = TradeCancelCorrectEuEquitiesV1Code -> DecodeTradeCancelCorrectEuEquitiesV1(bytes)
              [] tag = DoneForDayEuEquitiesV1Code -> DecodeDoneForDayEuEquitiesV1(bytes)
              [] tag = PurgeResetAcknowledgementEuEquitiesV1Code -> DecodePurgeResetAcknowledgementEuEquitiesV1(bytes)
              [] OTHER -> Fail
    IN  IF ~read.ok THEN Fail ELSE Ok([tag |-> tag, body |-> read.value], read.rest)

ZeroExchangeMessage == [tag |-> LoginResponseMessageCode, body |-> ZeroLoginResponseMessage]

(* Each Exchange Message in turn, at the values the message it names is checked at *)
CheckedExchangeMessage ==
    { [tag |-> LoginResponseMessageCode, body |-> one] : one \in CheckedLoginResponseMessage }
        \cup { [tag |-> ReplayCompleteCode, body |-> [empty |-> 0]] }
        \cup { [tag |-> LogoutResponseMessageCode, body |-> one] : one \in CheckedLogoutResponseMessage }
        \cup { [tag |-> ServerHeartbeatCode, body |-> [empty |-> 0]] }
        \cup { [tag |-> OrderAcknowledgementEuEquitiesV1Code, body |-> one] : one \in CheckedOrderAcknowledgementEuEquitiesV1 }
        \cup { [tag |-> OrderRejectedEuEquitiesV1Code, body |-> one] : one \in CheckedOrderRejectedEuEquitiesV1 }
        \cup { [tag |-> OrderCancelledEuEquitiesV1Code, body |-> one] : one \in CheckedOrderCancelledEuEquitiesV1 }
        \cup { [tag |-> CancelRejectedEuEquitiesV1Code, body |-> one] : one \in CheckedCancelRejectedEuEquitiesV1 }
        \cup { [tag |-> OrderModifiedEuEquitiesV1Code, body |-> one] : one \in CheckedOrderModifiedEuEquitiesV1 }
        \cup { [tag |-> ModifyRejectedEuEquitiesV1Code, body |-> one] : one \in CheckedModifyRejectedEuEquitiesV1 }
        \cup { [tag |-> OrderExecutionEuEquitiesV1Code, body |-> one] : one \in CheckedOrderExecutionEuEquitiesV1 }
        \cup { [tag |-> PurgeAcknowledgementEuEquitiesV1Code, body |-> one] : one \in CheckedPurgeAcknowledgementEuEquitiesV1 }
        \cup { [tag |-> PurgeRejectedEuEquitiesV1Code, body |-> one] : one \in CheckedPurgeRejectedEuEquitiesV1 }
        \cup { [tag |-> OrderRestatedEuEquitiesV1Code, body |-> one] : one \in CheckedOrderRestatedEuEquitiesV1 }
        \cup { [tag |-> TradeCancelCorrectEuEquitiesV1Code, body |-> one] : one \in CheckedTradeCancelCorrectEuEquitiesV1 }
        \cup { [tag |-> DoneForDayEuEquitiesV1Code, body |-> one] : one \in CheckedDoneForDayEuEquitiesV1 }
        \cup { [tag |-> PurgeResetAcknowledgementEuEquitiesV1Code, body |-> one] : one \in CheckedPurgeResetAcknowledgementEuEquitiesV1 }

(***************************************************************************)
(* Exchange Packet                                                         *)
(***************************************************************************)

ExchangePacket ==
    [ startOfMessage  : Sample(2),
      messageLength   : Sample(2),
      matchingUnit    : Sample(1),
      reservedField   : Sample(1),
      sequenceNumber  : Sample(4),
      exchangeMessage : ExchangeMessage ]

EncodeExchangePacket(message) ==
    message.startOfMessage
        \o message.messageLength
        \o EncodeUIntLE(message.exchangeMessage.tag, 2)
        \o message.matchingUnit
        \o message.reservedField
        \o message.sequenceNumber
        \o EncodeExchangeMessage(message.exchangeMessage)

DecodeExchangePacket(bytes) ==
    LET startOfMessage == ReadBytes(bytes, 2) IN IF ~startOfMessage.ok THEN Fail ELSE
    LET messageLength == ReadBytes(startOfMessage.rest, 2) IN IF ~messageLength.ok THEN Fail ELSE
    LET exchangeMessageType == ReadUIntLE(messageLength.rest, 2) IN IF ~exchangeMessageType.ok THEN Fail ELSE
    LET matchingUnit == ReadBytes(exchangeMessageType.rest, 1) IN IF ~matchingUnit.ok THEN Fail ELSE
    LET reservedField == ReadBytes(matchingUnit.rest, 1) IN IF ~reservedField.ok THEN Fail ELSE
    LET sequenceNumber == ReadBytes(reservedField.rest, 4) IN IF ~sequenceNumber.ok THEN Fail ELSE
    LET exchangeMessage == DecodeExchangeMessage(exchangeMessageType.value, sequenceNumber.rest) IN IF ~exchangeMessage.ok THEN Fail ELSE
    Ok([ startOfMessage  |-> startOfMessage.value,
         messageLength   |-> messageLength.value,
         matchingUnit    |-> matchingUnit.value,
         reservedField   |-> reservedField.value,
         sequenceNumber  |-> sequenceNumber.value,
         exchangeMessage |-> exchangeMessage.value ], exchangeMessage.rest)

ZeroExchangePacket ==
    [ startOfMessage  |-> [i \in 1 .. 2 |-> 0],
      messageLength   |-> [i \in 1 .. 2 |-> 0],
      matchingUnit    |-> [i \in 1 .. 1 |-> 0],
      reservedField   |-> [i \in 1 .. 1 |-> 0],
      sequenceNumber  |-> [i \in 1 .. 4 |-> 0],
      exchangeMessage |-> ZeroExchangeMessage ]

(* Exchange Packet at zero, then each field in turn at the values it is checked at *)
CheckedExchangePacket ==
    { ZeroExchangePacket }
        \cup { [ZeroExchangePacket EXCEPT !.startOfMessage = one] : one \in Sample(2) }
        \cup { [ZeroExchangePacket EXCEPT !.messageLength = one] : one \in Sample(2) }
        \cup { [ZeroExchangePacket EXCEPT !.matchingUnit = one] : one \in Sample(1) }
        \cup { [ZeroExchangePacket EXCEPT !.reservedField = one] : one \in Sample(1) }
        \cup { [ZeroExchangePacket EXCEPT !.sequenceNumber = one] : one \in Sample(4) }
        \cup { [ZeroExchangePacket EXCEPT !.exchangeMessage = one] : one \in CheckedExchangeMessage }

(***************************************************************************)
(* What TLC checks                                                         *)
(***************************************************************************)

(* An integer a rule depends on writes its width and reads back what was written *)
RoundTripUIntLE ==
    \A width \in 1 .. 3 :
        \A value \in {0, 1, 255, 256, 65535} :
            (value < 256 ^ width) =>
                /\ Len(EncodeUIntLE(value, width)) = width
                /\ DecodeUIntLE(EncodeUIntLE(value, width)) = value
                /\ Len(EncodeUIntBE(value, width)) = width
                /\ DecodeUIntBE(EncodeUIntBE(value, width)) = value
                /\ \A i \in 1 .. width : EncodeUIntLE(value, width)[i] \in Byte
                /\ \A i \in 1 .. width : EncodeUIntBE(value, width)[i] \in Byte

(* Every Unit Sequence decodes back to what was encoded, and leaves nothing over *)
RoundTripUnitSequence ==
    \A message \in CheckedUnitSequence :
        LET read == DecodeUnitSequence(EncodeUnitSequence(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Login Response Message decodes back to what was encoded, and leaves nothing over *)
RoundTripLoginResponseMessage ==
    \A message \in CheckedLoginResponseMessage :
        LET read == DecodeLoginResponseMessage(EncodeLoginResponseMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Logout Response Message decodes back to what was encoded, and leaves nothing over *)
RoundTripLogoutResponseMessage ==
    \A message \in CheckedLogoutResponseMessage :
        LET read == DecodeLogoutResponseMessage(EncodeLogoutResponseMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Order Acknowledgement Eu Equities V 1 decodes back to what was encoded, and leaves nothing over *)
RoundTripOrderAcknowledgementEuEquitiesV1 ==
    \A message \in CheckedOrderAcknowledgementEuEquitiesV1 :
        LET read == DecodeOrderAcknowledgementEuEquitiesV1(EncodeOrderAcknowledgementEuEquitiesV1(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Order Rejected Eu Equities V 1 decodes back to what was encoded, and leaves nothing over *)
RoundTripOrderRejectedEuEquitiesV1 ==
    \A message \in CheckedOrderRejectedEuEquitiesV1 :
        LET read == DecodeOrderRejectedEuEquitiesV1(EncodeOrderRejectedEuEquitiesV1(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Order Cancelled Eu Equities V 1 decodes back to what was encoded, and leaves nothing over *)
RoundTripOrderCancelledEuEquitiesV1 ==
    \A message \in CheckedOrderCancelledEuEquitiesV1 :
        LET read == DecodeOrderCancelledEuEquitiesV1(EncodeOrderCancelledEuEquitiesV1(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Cancel Rejected Eu Equities V 1 decodes back to what was encoded, and leaves nothing over *)
RoundTripCancelRejectedEuEquitiesV1 ==
    \A message \in CheckedCancelRejectedEuEquitiesV1 :
        LET read == DecodeCancelRejectedEuEquitiesV1(EncodeCancelRejectedEuEquitiesV1(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Order Modified Eu Equities V 1 decodes back to what was encoded, and leaves nothing over *)
RoundTripOrderModifiedEuEquitiesV1 ==
    \A message \in CheckedOrderModifiedEuEquitiesV1 :
        LET read == DecodeOrderModifiedEuEquitiesV1(EncodeOrderModifiedEuEquitiesV1(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Modify Rejected Eu Equities V 1 decodes back to what was encoded, and leaves nothing over *)
RoundTripModifyRejectedEuEquitiesV1 ==
    \A message \in CheckedModifyRejectedEuEquitiesV1 :
        LET read == DecodeModifyRejectedEuEquitiesV1(EncodeModifyRejectedEuEquitiesV1(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Order Execution Eu Equities V 1 decodes back to what was encoded, and leaves nothing over *)
RoundTripOrderExecutionEuEquitiesV1 ==
    \A message \in CheckedOrderExecutionEuEquitiesV1 :
        LET read == DecodeOrderExecutionEuEquitiesV1(EncodeOrderExecutionEuEquitiesV1(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Purge Acknowledgement Eu Equities V 1 decodes back to what was encoded, and leaves nothing over *)
RoundTripPurgeAcknowledgementEuEquitiesV1 ==
    \A message \in CheckedPurgeAcknowledgementEuEquitiesV1 :
        LET read == DecodePurgeAcknowledgementEuEquitiesV1(EncodePurgeAcknowledgementEuEquitiesV1(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Purge Rejected Eu Equities V 1 decodes back to what was encoded, and leaves nothing over *)
RoundTripPurgeRejectedEuEquitiesV1 ==
    \A message \in CheckedPurgeRejectedEuEquitiesV1 :
        LET read == DecodePurgeRejectedEuEquitiesV1(EncodePurgeRejectedEuEquitiesV1(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Order Restated Eu Equities V 1 decodes back to what was encoded, and leaves nothing over *)
RoundTripOrderRestatedEuEquitiesV1 ==
    \A message \in CheckedOrderRestatedEuEquitiesV1 :
        LET read == DecodeOrderRestatedEuEquitiesV1(EncodeOrderRestatedEuEquitiesV1(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Trade Cancel Correct Eu Equities V 1 decodes back to what was encoded, and leaves nothing over *)
RoundTripTradeCancelCorrectEuEquitiesV1 ==
    \A message \in CheckedTradeCancelCorrectEuEquitiesV1 :
        LET read == DecodeTradeCancelCorrectEuEquitiesV1(EncodeTradeCancelCorrectEuEquitiesV1(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Done For Day Eu Equities V 1 decodes back to what was encoded, and leaves nothing over *)
RoundTripDoneForDayEuEquitiesV1 ==
    \A message \in CheckedDoneForDayEuEquitiesV1 :
        LET read == DecodeDoneForDayEuEquitiesV1(EncodeDoneForDayEuEquitiesV1(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Purge Reset Acknowledgement Eu Equities V 1 decodes back to what was encoded, and leaves nothing over *)
RoundTripPurgeResetAcknowledgementEuEquitiesV1 ==
    \A message \in CheckedPurgeResetAcknowledgementEuEquitiesV1 :
        LET read == DecodePurgeResetAcknowledgementEuEquitiesV1(EncodePurgeResetAcknowledgementEuEquitiesV1(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Exchange Packet decodes back to what was encoded, and leaves nothing over *)
RoundTripExchangePacket ==
    \A message \in CheckedExchangePacket :
        LET read == DecodeExchangePacket(EncodeExchangePacket(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* A Exchange Message is selected by the Exchange Message Type it is written under *)
SelectsExchangeMessage ==
    \A message \in CheckedExchangeMessage :
        LET sent == EncodeExchangeMessage(message)
            read == DecodeExchangeMessage(message.tag, sent)
        IN  read.ok /\ read.value.tag = message.tag

(***************************************************************************)
(* Where the model says each byte lies. A round trip holds of a field      *)
(* written and read at the same wrong place, so each record is also held   *)
(* to messages laid out from the model: the widths, the order and the byte *)
(* orders it states, written here as numbers rather than worked out by the *)
(* encoders they check. A byte a field keeps as it lies holds its own      *)
(* position in its record; a length, a count or a type is the bytes the    *)
(* model says it is written as.                                            *)
(***************************************************************************)

(* Bytes from a position on, counted from one, each holding its position *)
Placed(first, width) == [index \in 1 .. width |-> (first + index - 1) % 256]

(* Unit Sequence laid out: what each field holds, and the bytes the model sends it as *)
LaidUnitSequence ==
    << [ value |-> [ unitNumber     |-> Placed(1, 1),
                     sequenceNumber |-> Placed(2, 4) ],
         sent  |-> Placed(1, 5) ] >>

(* Unit Sequence writes every byte where the model places it, and reads it from there *)
LayoutUnitSequence ==
    \A at \in DOMAIN LaidUnitSequence :
        LET laid == LaidUnitSequence[at]
            read == DecodeUnitSequence(laid.sent)
        IN  /\ EncodeUnitSequence(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Login Response Message laid out: what each field holds, and the bytes the model sends it as *)
LaidLoginResponseMessage ==
    << [ value |-> [ loginResponseStatus |-> Placed(1, 1),
                     loginResponseText   |-> Placed(2, 60),
                     clientSequence      |-> Placed(62, 4),
                     unitSequence        |-> <<LaidUnitSequence[1].value, LaidUnitSequence[1].value>> ],
         sent  |-> Placed(1, 65) \o <<2>> \o LaidUnitSequence[1].sent \o LaidUnitSequence[1].sent ] >>

(* Login Response Message writes every byte where the model places it, and reads it from there *)
LayoutLoginResponseMessage ==
    \A at \in DOMAIN LaidLoginResponseMessage :
        LET laid == LaidLoginResponseMessage[at]
            read == DecodeLoginResponseMessage(laid.sent)
        IN  /\ EncodeLoginResponseMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Logout Response Message laid out: what each field holds, and the bytes the model sends it as *)
LaidLogoutResponseMessage ==
    << [ value |-> [ logoutReason     |-> Placed(1, 1),
                     logoutReasonText |-> Placed(2, 60) ],
         sent  |-> Placed(1, 61) ] >>

(* Logout Response Message writes every byte where the model places it, and reads it from there *)
LayoutLogoutResponseMessage ==
    \A at \in DOMAIN LaidLogoutResponseMessage :
        LET laid == LaidLogoutResponseMessage[at]
            read == DecodeLogoutResponseMessage(laid.sent)
        IN  /\ EncodeLogoutResponseMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Order Acknowledgement Eu Equities V 1 laid out: what each field holds, and the bytes the model sends it as *)
LaidOrderAcknowledgementEuEquitiesV1 ==
    << [ value |-> [ inFlight               |-> Placed(1, 2),
                     transactionTime        |-> Placed(3, 8),
                     orderId                |-> Placed(11, 8),
                     clearingFirm           |-> Placed(19, 4),
                     clearingAccount        |-> Placed(23, 4),
                     clOrdId                |-> Placed(27, 20),
                     symbol                 |-> Placed(47, 8),
                     orderQty               |-> Placed(55, 4),
                     price                  |-> Placed(59, 8),
                     displayPrice           |-> Placed(67, 8),
                     workingPrice           |-> Placed(75, 8),
                     leavesQty              |-> Placed(83, 4),
                     side                   |-> Placed(87, 1),
                     ordType                |-> Placed(88, 1),
                     baseLiquidityIndicator |-> Placed(89, 1),
                     subLiquidityIndicator  |-> Placed(90, 1) ],
         sent  |-> Placed(1, 90) ] >>

(* Order Acknowledgement Eu Equities V 1 writes every byte where the model places it, and reads it from there *)
LayoutOrderAcknowledgementEuEquitiesV1 ==
    \A at \in DOMAIN LaidOrderAcknowledgementEuEquitiesV1 :
        LET laid == LaidOrderAcknowledgementEuEquitiesV1[at]
            read == DecodeOrderAcknowledgementEuEquitiesV1(laid.sent)
        IN  /\ EncodeOrderAcknowledgementEuEquitiesV1(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Order Rejected Eu Equities V 1 laid out: what each field holds, and the bytes the model sends it as *)
LaidOrderRejectedEuEquitiesV1 ==
    << [ value |-> [ inFlight          |-> Placed(1, 2),
                     transactionTime   |-> Placed(3, 8),
                     clearingFirm      |-> Placed(11, 4),
                     clOrdId           |-> Placed(15, 20),
                     orderRejectReason |-> Placed(35, 1),
                     text              |-> Placed(36, 60) ],
         sent  |-> Placed(1, 95) ] >>

(* Order Rejected Eu Equities V 1 writes every byte where the model places it, and reads it from there *)
LayoutOrderRejectedEuEquitiesV1 ==
    \A at \in DOMAIN LaidOrderRejectedEuEquitiesV1 :
        LET laid == LaidOrderRejectedEuEquitiesV1[at]
            read == DecodeOrderRejectedEuEquitiesV1(laid.sent)
        IN  /\ EncodeOrderRejectedEuEquitiesV1(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Order Cancelled Eu Equities V 1 laid out: what each field holds, and the bytes the model sends it as *)
LaidOrderCancelledEuEquitiesV1 ==
    << [ value |-> [ inFlight        |-> Placed(1, 2),
                     transactionTime |-> Placed(3, 8),
                     clearingFirm    |-> Placed(11, 4),
                     clOrdId         |-> Placed(15, 20),
                     cancelReason    |-> Placed(35, 1) ],
         sent  |-> Placed(1, 35) ] >>

(* Order Cancelled Eu Equities V 1 writes every byte where the model places it, and reads it from there *)
LayoutOrderCancelledEuEquitiesV1 ==
    \A at \in DOMAIN LaidOrderCancelledEuEquitiesV1 :
        LET laid == LaidOrderCancelledEuEquitiesV1[at]
            read == DecodeOrderCancelledEuEquitiesV1(laid.sent)
        IN  /\ EncodeOrderCancelledEuEquitiesV1(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Cancel Rejected Eu Equities V 1 laid out: what each field holds, and the bytes the model sends it as *)
LaidCancelRejectedEuEquitiesV1 ==
    << [ value |-> [ inFlight           |-> Placed(1, 2),
                     transactionTime    |-> Placed(3, 8),
                     clearingFirm       |-> Placed(11, 4),
                     clOrdId            |-> Placed(15, 20),
                     cancelRejectReason |-> Placed(35, 1),
                     text               |-> Placed(36, 60) ],
         sent  |-> Placed(1, 95) ] >>

(* Cancel Rejected Eu Equities V 1 writes every byte where the model places it, and reads it from there *)
LayoutCancelRejectedEuEquitiesV1 ==
    \A at \in DOMAIN LaidCancelRejectedEuEquitiesV1 :
        LET laid == LaidCancelRejectedEuEquitiesV1[at]
            read == DecodeCancelRejectedEuEquitiesV1(laid.sent)
        IN  /\ EncodeCancelRejectedEuEquitiesV1(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Order Modified Eu Equities V 1 laid out: what each field holds, and the bytes the model sends it as *)
LaidOrderModifiedEuEquitiesV1 ==
    << [ value |-> [ inFlight               |-> Placed(1, 2),
                     transactionTime        |-> Placed(3, 8),
                     clearingFirm           |-> Placed(11, 4),
                     clOrdId                |-> Placed(15, 20),
                     origClOrdId            |-> Placed(35, 20),
                     ordType                |-> Placed(55, 1),
                     baseLiquidityIndicator |-> Placed(56, 1),
                     orderId                |-> Placed(57, 8),
                     secondaryOrderId       |-> Placed(65, 8),
                     price                  |-> Placed(73, 8),
                     expireTime             |-> Placed(81, 8),
                     displayPrice           |-> Placed(89, 8),
                     workingPrice           |-> Placed(97, 8),
                     orderQty               |-> Placed(105, 4),
                     leavesQty              |-> Placed(109, 4) ],
         sent  |-> Placed(1, 112) ] >>

(* Order Modified Eu Equities V 1 writes every byte where the model places it, and reads it from there *)
LayoutOrderModifiedEuEquitiesV1 ==
    \A at \in DOMAIN LaidOrderModifiedEuEquitiesV1 :
        LET laid == LaidOrderModifiedEuEquitiesV1[at]
            read == DecodeOrderModifiedEuEquitiesV1(laid.sent)
        IN  /\ EncodeOrderModifiedEuEquitiesV1(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Modify Rejected Eu Equities V 1 laid out: what each field holds, and the bytes the model sends it as *)
LaidModifyRejectedEuEquitiesV1 ==
    << [ value |-> [ inFlight           |-> Placed(1, 2),
                     transactionTime    |-> Placed(3, 8),
                     clearingFirm       |-> Placed(11, 4),
                     clOrdId            |-> Placed(15, 20),
                     origClOrdId        |-> Placed(35, 20),
                     modifyRejectReason |-> Placed(55, 1),
                     text               |-> Placed(56, 60) ],
         sent  |-> Placed(1, 115) ] >>

(* Modify Rejected Eu Equities V 1 writes every byte where the model places it, and reads it from there *)
LayoutModifyRejectedEuEquitiesV1 ==
    \A at \in DOMAIN LaidModifyRejectedEuEquitiesV1 :
        LET laid == LaidModifyRejectedEuEquitiesV1[at]
            read == DecodeModifyRejectedEuEquitiesV1(laid.sent)
        IN  /\ EncodeModifyRejectedEuEquitiesV1(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Order Execution Eu Equities V 1 laid out: what each field holds, and the bytes the model sends it as *)
LaidOrderExecutionEuEquitiesV1 ==
    << [ value |-> [ inFlight               |-> Placed(1, 2),
                     transactionTime        |-> Placed(3, 8),
                     orderId                |-> Placed(11, 8),
                     secondaryOrderId       |-> Placed(19, 8),
                     execId                 |-> Placed(27, 8),
                     clearingFirm           |-> Placed(35, 4),
                     clearingAccount        |-> Placed(39, 4),
                     clOrdId                |-> Placed(43, 20),
                     symbol                 |-> Placed(63, 8),
                     lastShares             |-> Placed(71, 4),
                     lastPx                 |-> Placed(75, 8),
                     leavesQty              |-> Placed(83, 4),
                     side                   |-> Placed(87, 1),
                     baseLiquidityIndicator |-> Placed(88, 1),
                     subLiquidityIndicator  |-> Placed(89, 1),
                     contraBroker           |-> Placed(90, 4),
                     lastMkt                |-> Placed(94, 4),
                     feeCode                |-> Placed(98, 2),
                     ccp                    |-> Placed(100, 1),
                     waiverType             |-> Placed(101, 1) ],
         sent  |-> Placed(1, 101) ] >>

(* Order Execution Eu Equities V 1 writes every byte where the model places it, and reads it from there *)
LayoutOrderExecutionEuEquitiesV1 ==
    \A at \in DOMAIN LaidOrderExecutionEuEquitiesV1 :
        LET laid == LaidOrderExecutionEuEquitiesV1[at]
            read == DecodeOrderExecutionEuEquitiesV1(laid.sent)
        IN  /\ EncodeOrderExecutionEuEquitiesV1(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Purge Acknowledgement Eu Equities V 1 laid out: what each field holds, and the bytes the model sends it as *)
LaidPurgeAcknowledgementEuEquitiesV1 ==
    << [ value |-> [ inFlight            |-> Placed(1, 2),
                     transactionTime     |-> Placed(3, 8),
                     massCancelId        |-> Placed(11, 20),
                     cancelledOrderCount |-> Placed(31, 4) ],
         sent  |-> Placed(1, 34) ] >>

(* Purge Acknowledgement Eu Equities V 1 writes every byte where the model places it, and reads it from there *)
LayoutPurgeAcknowledgementEuEquitiesV1 ==
    \A at \in DOMAIN LaidPurgeAcknowledgementEuEquitiesV1 :
        LET laid == LaidPurgeAcknowledgementEuEquitiesV1[at]
            read == DecodePurgeAcknowledgementEuEquitiesV1(laid.sent)
        IN  /\ EncodePurgeAcknowledgementEuEquitiesV1(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Purge Rejected Eu Equities V 1 laid out: what each field holds, and the bytes the model sends it as *)
LaidPurgeRejectedEuEquitiesV1 ==
    << [ value |-> [ inFlight          |-> Placed(1, 2),
                     transactionTime   |-> Placed(3, 8),
                     massCancelId      |-> Placed(11, 20),
                     purgeRejectReason |-> Placed(31, 1),
                     text              |-> Placed(32, 60) ],
         sent  |-> Placed(1, 91) ] >>

(* Purge Rejected Eu Equities V 1 writes every byte where the model places it, and reads it from there *)
LayoutPurgeRejectedEuEquitiesV1 ==
    \A at \in DOMAIN LaidPurgeRejectedEuEquitiesV1 :
        LET laid == LaidPurgeRejectedEuEquitiesV1[at]
            read == DecodePurgeRejectedEuEquitiesV1(laid.sent)
        IN  /\ EncodePurgeRejectedEuEquitiesV1(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Order Restated Eu Equities V 1 laid out: what each field holds, and the bytes the model sends it as *)
LaidOrderRestatedEuEquitiesV1 ==
    << [ value |-> [ inFlight               |-> Placed(1, 2),
                     transactionTime        |-> Placed(3, 8),
                     clearingFirm           |-> Placed(11, 4),
                     clOrdId                |-> Placed(15, 20),
                     orderRestatementReason |-> Placed(35, 1),
                     baseLiquidityIndicator |-> Placed(36, 1),
                     orderId                |-> Placed(37, 8),
                     secondaryOrderId       |-> Placed(45, 8),
                     price                  |-> Placed(53, 8),
                     displayPrice           |-> Placed(61, 8),
                     workingPrice           |-> Placed(69, 8),
                     orderQty               |-> Placed(77, 4),
                     leavesQty              |-> Placed(81, 4),
                     lastPx                 |-> Placed(85, 8),
                     lastShares             |-> Placed(93, 4) ],
         sent  |-> Placed(1, 96) ] >>

(* Order Restated Eu Equities V 1 writes every byte where the model places it, and reads it from there *)
LayoutOrderRestatedEuEquitiesV1 ==
    \A at \in DOMAIN LaidOrderRestatedEuEquitiesV1 :
        LET laid == LaidOrderRestatedEuEquitiesV1[at]
            read == DecodeOrderRestatedEuEquitiesV1(laid.sent)
        IN  /\ EncodeOrderRestatedEuEquitiesV1(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Trade Cancel Correct Eu Equities V 1 laid out: what each field holds, and the bytes the model sends it as *)
LaidTradeCancelCorrectEuEquitiesV1 ==
    << [ value |-> [ inFlight        |-> Placed(1, 2),
                     transactionTime |-> Placed(3, 8),
                     clearingFirm    |-> Placed(11, 4),
                     clOrdId         |-> Placed(15, 20),
                     orderId         |-> Placed(35, 8),
                     execRefId       |-> Placed(43, 8),
                     origTime        |-> Placed(51, 8) ],
         sent  |-> Placed(1, 58) ] >>

(* Trade Cancel Correct Eu Equities V 1 writes every byte where the model places it, and reads it from there *)
LayoutTradeCancelCorrectEuEquitiesV1 ==
    \A at \in DOMAIN LaidTradeCancelCorrectEuEquitiesV1 :
        LET laid == LaidTradeCancelCorrectEuEquitiesV1[at]
            read == DecodeTradeCancelCorrectEuEquitiesV1(laid.sent)
        IN  /\ EncodeTradeCancelCorrectEuEquitiesV1(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Done For Day Eu Equities V 1 laid out: what each field holds, and the bytes the model sends it as *)
LaidDoneForDayEuEquitiesV1 ==
    << [ value |-> [ inFlight        |-> Placed(1, 2),
                     transactionTime |-> Placed(3, 8),
                     clearingFirm    |-> Placed(11, 4),
                     clOrdId         |-> Placed(15, 20),
                     symbol          |-> Placed(35, 8) ],
         sent  |-> Placed(1, 42) ] >>

(* Done For Day Eu Equities V 1 writes every byte where the model places it, and reads it from there *)
LayoutDoneForDayEuEquitiesV1 ==
    \A at \in DOMAIN LaidDoneForDayEuEquitiesV1 :
        LET laid == LaidDoneForDayEuEquitiesV1[at]
            read == DecodeDoneForDayEuEquitiesV1(laid.sent)
        IN  /\ EncodeDoneForDayEuEquitiesV1(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Purge Reset Acknowledgement Eu Equities V 1 laid out: what each field holds, and the bytes the model sends it as *)
LaidPurgeResetAcknowledgementEuEquitiesV1 ==
    << [ value |-> [ inFlight         |-> Placed(1, 2),
                     purgeResetId     |-> Placed(3, 16),
                     purgeResetResult |-> Placed(19, 1) ],
         sent  |-> Placed(1, 19) ] >>

(* Purge Reset Acknowledgement Eu Equities V 1 writes every byte where the model places it, and reads it from there *)
LayoutPurgeResetAcknowledgementEuEquitiesV1 ==
    \A at \in DOMAIN LaidPurgeResetAcknowledgementEuEquitiesV1 :
        LET laid == LaidPurgeResetAcknowledgementEuEquitiesV1[at]
            read == DecodePurgeResetAcknowledgementEuEquitiesV1(laid.sent)
        IN  /\ EncodePurgeResetAcknowledgementEuEquitiesV1(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Exchange Packet laid out: what each field holds, and the bytes the model sends it as *)
LaidExchangePacket ==
    LET first ==
            [ startOfMessage  |-> Placed(1, 2),
              messageLength   |-> Placed(3, 2),
              matchingUnit    |-> Placed(7, 1),
              reservedField   |-> Placed(8, 1),
              sequenceNumber  |-> Placed(9, 4),
              exchangeMessage |-> [tag |-> LoginResponseMessageCode, body |-> LaidLoginResponseMessage[1].value] ]
    IN
    << [ value |-> first,
         sent  |-> Placed(1, 4) \o <<245, 1>> \o Placed(7, 6) \o LaidLoginResponseMessage[1].sent ],
       [ value |-> [first EXCEPT !.exchangeMessage = [tag |-> ReplayCompleteCode, body |-> [empty |-> 0]]],
         sent  |-> Placed(1, 4) \o <<246, 1>> \o Placed(7, 6) ],
       [ value |-> [first EXCEPT !.exchangeMessage = [tag |-> LogoutResponseMessageCode, body |-> LaidLogoutResponseMessage[1].value]],
         sent  |-> Placed(1, 4) \o <<247, 1>> \o Placed(7, 6) \o LaidLogoutResponseMessage[1].sent ],
       [ value |-> [first EXCEPT !.exchangeMessage = [tag |-> ServerHeartbeatCode, body |-> [empty |-> 0]]],
         sent  |-> Placed(1, 4) \o <<248, 1>> \o Placed(7, 6) ],
       [ value |-> [first EXCEPT !.exchangeMessage = [tag |-> OrderAcknowledgementEuEquitiesV1Code, body |-> LaidOrderAcknowledgementEuEquitiesV1[1].value]],
         sent  |-> Placed(1, 4) \o <<77, 29>> \o Placed(7, 6) \o LaidOrderAcknowledgementEuEquitiesV1[1].sent ],
       [ value |-> [first EXCEPT !.exchangeMessage = [tag |-> OrderRejectedEuEquitiesV1Code, body |-> LaidOrderRejectedEuEquitiesV1[1].value]],
         sent  |-> Placed(1, 4) \o <<78, 29>> \o Placed(7, 6) \o LaidOrderRejectedEuEquitiesV1[1].sent ],
       [ value |-> [first EXCEPT !.exchangeMessage = [tag |-> OrderCancelledEuEquitiesV1Code, body |-> LaidOrderCancelledEuEquitiesV1[1].value]],
         sent  |-> Placed(1, 4) \o <<82, 29>> \o Placed(7, 6) \o LaidOrderCancelledEuEquitiesV1[1].sent ],
       [ value |-> [first EXCEPT !.exchangeMessage = [tag |-> CancelRejectedEuEquitiesV1Code, body |-> LaidCancelRejectedEuEquitiesV1[1].value]],
         sent  |-> Placed(1, 4) \o <<83, 29>> \o Placed(7, 6) \o LaidCancelRejectedEuEquitiesV1[1].sent ],
       [ value |-> [first EXCEPT !.exchangeMessage = [tag |-> OrderModifiedEuEquitiesV1Code, body |-> LaidOrderModifiedEuEquitiesV1[1].value]],
         sent  |-> Placed(1, 4) \o <<79, 29>> \o Placed(7, 6) \o LaidOrderModifiedEuEquitiesV1[1].sent ],
       [ value |-> [first EXCEPT !.exchangeMessage = [tag |-> ModifyRejectedEuEquitiesV1Code, body |-> LaidModifyRejectedEuEquitiesV1[1].value]],
         sent  |-> Placed(1, 4) \o <<80, 29>> \o Placed(7, 6) \o LaidModifyRejectedEuEquitiesV1[1].sent ],
       [ value |-> [first EXCEPT !.exchangeMessage = [tag |-> OrderExecutionEuEquitiesV1Code, body |-> LaidOrderExecutionEuEquitiesV1[1].value]],
         sent  |-> Placed(1, 4) \o <<81, 29>> \o Placed(7, 6) \o LaidOrderExecutionEuEquitiesV1[1].sent ],
       [ value |-> [first EXCEPT !.exchangeMessage = [tag |-> PurgeAcknowledgementEuEquitiesV1Code, body |-> LaidPurgeAcknowledgementEuEquitiesV1[1].value]],
         sent  |-> Placed(1, 4) \o <<85, 29>> \o Placed(7, 6) \o LaidPurgeAcknowledgementEuEquitiesV1[1].sent ],
       [ value |-> [first EXCEPT !.exchangeMessage = [tag |-> PurgeRejectedEuEquitiesV1Code, body |-> LaidPurgeRejectedEuEquitiesV1[1].value]],
         sent  |-> Placed(1, 4) \o <<86, 29>> \o Placed(7, 6) \o LaidPurgeRejectedEuEquitiesV1[1].sent ],
       [ value |-> [first EXCEPT !.exchangeMessage = [tag |-> OrderRestatedEuEquitiesV1Code, body |-> LaidOrderRestatedEuEquitiesV1[1].value]],
         sent  |-> Placed(1, 4) \o <<87, 29>> \o Placed(7, 6) \o LaidOrderRestatedEuEquitiesV1[1].sent ],
       [ value |-> [first EXCEPT !.exchangeMessage = [tag |-> TradeCancelCorrectEuEquitiesV1Code, body |-> LaidTradeCancelCorrectEuEquitiesV1[1].value]],
         sent  |-> Placed(1, 4) \o <<84, 29>> \o Placed(7, 6) \o LaidTradeCancelCorrectEuEquitiesV1[1].sent ],
       [ value |-> [first EXCEPT !.exchangeMessage = [tag |-> DoneForDayEuEquitiesV1Code, body |-> LaidDoneForDayEuEquitiesV1[1].value]],
         sent  |-> Placed(1, 4) \o <<88, 29>> \o Placed(7, 6) \o LaidDoneForDayEuEquitiesV1[1].sent ],
       [ value |-> [first EXCEPT !.exchangeMessage = [tag |-> PurgeResetAcknowledgementEuEquitiesV1Code, body |-> LaidPurgeResetAcknowledgementEuEquitiesV1[1].value]],
         sent  |-> Placed(1, 4) \o <<89, 29>> \o Placed(7, 6) \o LaidPurgeResetAcknowledgementEuEquitiesV1[1].sent ] >>

(* Exchange Packet writes every byte where the model places it, and reads it from there *)
LayoutExchangePacket ==
    \A at \in DOMAIN LaidExchangePacket :
        LET laid == LaidExchangePacket[at]
            read == DecodeExchangePacket(laid.sent)
        IN  /\ EncodeExchangePacket(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

-----------------------------------------------------------------------------
(* The state the session machine will run over. It stands still until there are *)
(* transitions to take. *)

VARIABLE parsed

Init == parsed = << >>
Next == UNCHANGED parsed
Spec == Init /\ [][Next]_parsed

=============================================================================

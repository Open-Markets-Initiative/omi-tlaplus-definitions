--------------- MODULE HkexSecurities_FullTickRetrans_v1_46 ----------------
(***************************************************************************)
(* Hong Kong Exchanges and Clearing Orion Market Data Cash FullTick        *)
(* Retransmission v1.46                                                    *)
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
(* Add Order Message: 28 bytes                                             *)
(***************************************************************************)

AddOrderMessage ==
    [ securityCode      : Sample(4),
      orderId           : Sample(8),
      price             : Sample(4),
      quantity          : Sample(4),
      side              : Sample(2),
      orderType         : Sample(1),
      filler1           : Sample(1),
      orderBookPosition : Sample(4) ]

EncodeAddOrderMessage(message) ==
    message.securityCode
        \o message.orderId
        \o message.price
        \o message.quantity
        \o message.side
        \o message.orderType
        \o message.filler1
        \o message.orderBookPosition

DecodeAddOrderMessage(bytes) ==
    LET securityCode == ReadBytes(bytes, 4) IN IF ~securityCode.ok THEN Fail ELSE
    LET orderId == ReadBytes(securityCode.rest, 8) IN IF ~orderId.ok THEN Fail ELSE
    LET price == ReadBytes(orderId.rest, 4) IN IF ~price.ok THEN Fail ELSE
    LET quantity == ReadBytes(price.rest, 4) IN IF ~quantity.ok THEN Fail ELSE
    LET side == ReadBytes(quantity.rest, 2) IN IF ~side.ok THEN Fail ELSE
    LET orderType == ReadBytes(side.rest, 1) IN IF ~orderType.ok THEN Fail ELSE
    LET filler1 == ReadBytes(orderType.rest, 1) IN IF ~filler1.ok THEN Fail ELSE
    LET orderBookPosition == ReadBytes(filler1.rest, 4) IN IF ~orderBookPosition.ok THEN Fail ELSE
    Ok([ securityCode      |-> securityCode.value,
         orderId           |-> orderId.value,
         price             |-> price.value,
         quantity          |-> quantity.value,
         side              |-> side.value,
         orderType         |-> orderType.value,
         filler1           |-> filler1.value,
         orderBookPosition |-> orderBookPosition.value ], orderBookPosition.rest)

ZeroAddOrderMessage ==
    [ securityCode      |-> [i \in 1 .. 4 |-> 0],
      orderId           |-> [i \in 1 .. 8 |-> 0],
      price             |-> [i \in 1 .. 4 |-> 0],
      quantity          |-> [i \in 1 .. 4 |-> 0],
      side              |-> [i \in 1 .. 2 |-> 0],
      orderType         |-> [i \in 1 .. 1 |-> 0],
      filler1           |-> [i \in 1 .. 1 |-> 0],
      orderBookPosition |-> [i \in 1 .. 4 |-> 0] ]

(* Add Order Message at zero, then each field in turn at the values it is checked at *)
CheckedAddOrderMessage ==
    { ZeroAddOrderMessage }
        \cup { [ZeroAddOrderMessage EXCEPT !.securityCode = one] : one \in Sample(4) }
        \cup { [ZeroAddOrderMessage EXCEPT !.orderId = one] : one \in Sample(8) }
        \cup { [ZeroAddOrderMessage EXCEPT !.price = one] : one \in Sample(4) }
        \cup { [ZeroAddOrderMessage EXCEPT !.quantity = one] : one \in Sample(4) }
        \cup { [ZeroAddOrderMessage EXCEPT !.side = one] : one \in Sample(2) }
        \cup { [ZeroAddOrderMessage EXCEPT !.orderType = one] : one \in Sample(1) }
        \cup { [ZeroAddOrderMessage EXCEPT !.filler1 = one] : one \in Sample(1) }
        \cup { [ZeroAddOrderMessage EXCEPT !.orderBookPosition = one] : one \in Sample(4) }

(***************************************************************************)
(* Sequence Reset Message: 4 bytes                                         *)
(***************************************************************************)

SequenceResetMessage ==
    [ newSeqNo : Sample(4) ]

EncodeSequenceResetMessage(message) ==
    message.newSeqNo

DecodeSequenceResetMessage(bytes) ==
    LET newSeqNo == ReadBytes(bytes, 4) IN IF ~newSeqNo.ok THEN Fail ELSE
    Ok([ newSeqNo |-> newSeqNo.value ], newSeqNo.rest)

ZeroSequenceResetMessage ==
    [ newSeqNo |-> [i \in 1 .. 4 |-> 0] ]

(* Sequence Reset Message at zero, then each field in turn at the values it is checked at *)
CheckedSequenceResetMessage ==
    { ZeroSequenceResetMessage }
        \cup { [ZeroSequenceResetMessage EXCEPT !.newSeqNo = one] : one \in Sample(4) }

(***************************************************************************)
(* Disaster Recovery Signal Message: 4 bytes                               *)
(***************************************************************************)

DisasterRecoverySignalMessage ==
    [ drStatus : Sample(4) ]

EncodeDisasterRecoverySignalMessage(message) ==
    message.drStatus

DecodeDisasterRecoverySignalMessage(bytes) ==
    LET drStatus == ReadBytes(bytes, 4) IN IF ~drStatus.ok THEN Fail ELSE
    Ok([ drStatus |-> drStatus.value ], drStatus.rest)

ZeroDisasterRecoverySignalMessage ==
    [ drStatus |-> [i \in 1 .. 4 |-> 0] ]

(* Disaster Recovery Signal Message at zero, then each field in turn at the values it is checked at *)
CheckedDisasterRecoverySignalMessage ==
    { ZeroDisasterRecoverySignalMessage }
        \cup { [ZeroDisasterRecoverySignalMessage EXCEPT !.drStatus = one] : one \in Sample(4) }

(***************************************************************************)
(* Delete Order Message: 16 bytes                                          *)
(***************************************************************************)

DeleteOrderMessage ==
    [ securityCode : Sample(4),
      orderId      : Sample(8),
      side         : Sample(2),
      filler2      : Sample(2) ]

EncodeDeleteOrderMessage(message) ==
    message.securityCode
        \o message.orderId
        \o message.side
        \o message.filler2

DecodeDeleteOrderMessage(bytes) ==
    LET securityCode == ReadBytes(bytes, 4) IN IF ~securityCode.ok THEN Fail ELSE
    LET orderId == ReadBytes(securityCode.rest, 8) IN IF ~orderId.ok THEN Fail ELSE
    LET side == ReadBytes(orderId.rest, 2) IN IF ~side.ok THEN Fail ELSE
    LET filler2 == ReadBytes(side.rest, 2) IN IF ~filler2.ok THEN Fail ELSE
    Ok([ securityCode |-> securityCode.value,
         orderId      |-> orderId.value,
         side         |-> side.value,
         filler2      |-> filler2.value ], filler2.rest)

ZeroDeleteOrderMessage ==
    [ securityCode |-> [i \in 1 .. 4 |-> 0],
      orderId      |-> [i \in 1 .. 8 |-> 0],
      side         |-> [i \in 1 .. 2 |-> 0],
      filler2      |-> [i \in 1 .. 2 |-> 0] ]

(* Delete Order Message at zero, then each field in turn at the values it is checked at *)
CheckedDeleteOrderMessage ==
    { ZeroDeleteOrderMessage }
        \cup { [ZeroDeleteOrderMessage EXCEPT !.securityCode = one] : one \in Sample(4) }
        \cup { [ZeroDeleteOrderMessage EXCEPT !.orderId = one] : one \in Sample(8) }
        \cup { [ZeroDeleteOrderMessage EXCEPT !.side = one] : one \in Sample(2) }
        \cup { [ZeroDeleteOrderMessage EXCEPT !.filler2 = one] : one \in Sample(2) }

(***************************************************************************)
(* Indicative Equilibrium Price Message: 16 bytes                          *)
(***************************************************************************)

IndicativeEquilibriumPriceMessage ==
    [ securityCode      : Sample(4),
      price             : Sample(4),
      aggregateQuantity : Sample(8) ]

EncodeIndicativeEquilibriumPriceMessage(message) ==
    message.securityCode
        \o message.price
        \o message.aggregateQuantity

DecodeIndicativeEquilibriumPriceMessage(bytes) ==
    LET securityCode == ReadBytes(bytes, 4) IN IF ~securityCode.ok THEN Fail ELSE
    LET price == ReadBytes(securityCode.rest, 4) IN IF ~price.ok THEN Fail ELSE
    LET aggregateQuantity == ReadBytes(price.rest, 8) IN IF ~aggregateQuantity.ok THEN Fail ELSE
    Ok([ securityCode      |-> securityCode.value,
         price             |-> price.value,
         aggregateQuantity |-> aggregateQuantity.value ], aggregateQuantity.rest)

ZeroIndicativeEquilibriumPriceMessage ==
    [ securityCode      |-> [i \in 1 .. 4 |-> 0],
      price             |-> [i \in 1 .. 4 |-> 0],
      aggregateQuantity |-> [i \in 1 .. 8 |-> 0] ]

(* Indicative Equilibrium Price Message at zero, then each field in turn at the values it is checked at *)
CheckedIndicativeEquilibriumPriceMessage ==
    { ZeroIndicativeEquilibriumPriceMessage }
        \cup { [ZeroIndicativeEquilibriumPriceMessage EXCEPT !.securityCode = one] : one \in Sample(4) }
        \cup { [ZeroIndicativeEquilibriumPriceMessage EXCEPT !.price = one] : one \in Sample(4) }
        \cup { [ZeroIndicativeEquilibriumPriceMessage EXCEPT !.aggregateQuantity = one] : one \in Sample(8) }

(***************************************************************************)
(* Modify Order Message: 24 bytes                                          *)
(***************************************************************************)

ModifyOrderMessage ==
    [ securityCode      : Sample(4),
      orderId           : Sample(8),
      quantity          : Sample(4),
      side              : Sample(2),
      filler2           : Sample(2),
      orderBookPosition : Sample(4) ]

EncodeModifyOrderMessage(message) ==
    message.securityCode
        \o message.orderId
        \o message.quantity
        \o message.side
        \o message.filler2
        \o message.orderBookPosition

DecodeModifyOrderMessage(bytes) ==
    LET securityCode == ReadBytes(bytes, 4) IN IF ~securityCode.ok THEN Fail ELSE
    LET orderId == ReadBytes(securityCode.rest, 8) IN IF ~orderId.ok THEN Fail ELSE
    LET quantity == ReadBytes(orderId.rest, 4) IN IF ~quantity.ok THEN Fail ELSE
    LET side == ReadBytes(quantity.rest, 2) IN IF ~side.ok THEN Fail ELSE
    LET filler2 == ReadBytes(side.rest, 2) IN IF ~filler2.ok THEN Fail ELSE
    LET orderBookPosition == ReadBytes(filler2.rest, 4) IN IF ~orderBookPosition.ok THEN Fail ELSE
    Ok([ securityCode      |-> securityCode.value,
         orderId           |-> orderId.value,
         quantity          |-> quantity.value,
         side              |-> side.value,
         filler2           |-> filler2.value,
         orderBookPosition |-> orderBookPosition.value ], orderBookPosition.rest)

ZeroModifyOrderMessage ==
    [ securityCode      |-> [i \in 1 .. 4 |-> 0],
      orderId           |-> [i \in 1 .. 8 |-> 0],
      quantity          |-> [i \in 1 .. 4 |-> 0],
      side              |-> [i \in 1 .. 2 |-> 0],
      filler2           |-> [i \in 1 .. 2 |-> 0],
      orderBookPosition |-> [i \in 1 .. 4 |-> 0] ]

(* Modify Order Message at zero, then each field in turn at the values it is checked at *)
CheckedModifyOrderMessage ==
    { ZeroModifyOrderMessage }
        \cup { [ZeroModifyOrderMessage EXCEPT !.securityCode = one] : one \in Sample(4) }
        \cup { [ZeroModifyOrderMessage EXCEPT !.orderId = one] : one \in Sample(8) }
        \cup { [ZeroModifyOrderMessage EXCEPT !.quantity = one] : one \in Sample(4) }
        \cup { [ZeroModifyOrderMessage EXCEPT !.side = one] : one \in Sample(2) }
        \cup { [ZeroModifyOrderMessage EXCEPT !.filler2 = one] : one \in Sample(2) }
        \cup { [ZeroModifyOrderMessage EXCEPT !.orderBookPosition = one] : one \in Sample(4) }

(***************************************************************************)
(* Order Imbalance Message: 16 bytes                                       *)
(***************************************************************************)

OrderImbalanceMessage ==
    [ securityCode            : Sample(4),
      orderImbalanceDirection : Sample(1),
      filler1                 : Sample(1),
      orderImbalanceQuantity  : Sample(8),
      filler2                 : Sample(2) ]

EncodeOrderImbalanceMessage(message) ==
    message.securityCode
        \o message.orderImbalanceDirection
        \o message.filler1
        \o message.orderImbalanceQuantity
        \o message.filler2

DecodeOrderImbalanceMessage(bytes) ==
    LET securityCode == ReadBytes(bytes, 4) IN IF ~securityCode.ok THEN Fail ELSE
    LET orderImbalanceDirection == ReadBytes(securityCode.rest, 1) IN IF ~orderImbalanceDirection.ok THEN Fail ELSE
    LET filler1 == ReadBytes(orderImbalanceDirection.rest, 1) IN IF ~filler1.ok THEN Fail ELSE
    LET orderImbalanceQuantity == ReadBytes(filler1.rest, 8) IN IF ~orderImbalanceQuantity.ok THEN Fail ELSE
    LET filler2 == ReadBytes(orderImbalanceQuantity.rest, 2) IN IF ~filler2.ok THEN Fail ELSE
    Ok([ securityCode            |-> securityCode.value,
         orderImbalanceDirection |-> orderImbalanceDirection.value,
         filler1                 |-> filler1.value,
         orderImbalanceQuantity  |-> orderImbalanceQuantity.value,
         filler2                 |-> filler2.value ], filler2.rest)

ZeroOrderImbalanceMessage ==
    [ securityCode            |-> [i \in 1 .. 4 |-> 0],
      orderImbalanceDirection |-> [i \in 1 .. 1 |-> 0],
      filler1                 |-> [i \in 1 .. 1 |-> 0],
      orderImbalanceQuantity  |-> [i \in 1 .. 8 |-> 0],
      filler2                 |-> [i \in 1 .. 2 |-> 0] ]

(* Order Imbalance Message at zero, then each field in turn at the values it is checked at *)
CheckedOrderImbalanceMessage ==
    { ZeroOrderImbalanceMessage }
        \cup { [ZeroOrderImbalanceMessage EXCEPT !.securityCode = one] : one \in Sample(4) }
        \cup { [ZeroOrderImbalanceMessage EXCEPT !.orderImbalanceDirection = one] : one \in Sample(1) }
        \cup { [ZeroOrderImbalanceMessage EXCEPT !.filler1 = one] : one \in Sample(1) }
        \cup { [ZeroOrderImbalanceMessage EXCEPT !.orderImbalanceQuantity = one] : one \in Sample(8) }
        \cup { [ZeroOrderImbalanceMessage EXCEPT !.filler2 = one] : one \in Sample(2) }

(***************************************************************************)
(* Market Definition Message: 36 bytes                                     *)
(***************************************************************************)

MarketDefinitionMessage ==
    [ marketCode         : Sample(4),
      marketName         : Sample(25),
      currencyCode       : Sample(3),
      numberOfSecurities : Sample(4) ]

EncodeMarketDefinitionMessage(message) ==
    message.marketCode
        \o message.marketName
        \o message.currencyCode
        \o message.numberOfSecurities

DecodeMarketDefinitionMessage(bytes) ==
    LET marketCode == ReadBytes(bytes, 4) IN IF ~marketCode.ok THEN Fail ELSE
    LET marketName == ReadBytes(marketCode.rest, 25) IN IF ~marketName.ok THEN Fail ELSE
    LET currencyCode == ReadBytes(marketName.rest, 3) IN IF ~currencyCode.ok THEN Fail ELSE
    LET numberOfSecurities == ReadBytes(currencyCode.rest, 4) IN IF ~numberOfSecurities.ok THEN Fail ELSE
    Ok([ marketCode         |-> marketCode.value,
         marketName         |-> marketName.value,
         currencyCode       |-> currencyCode.value,
         numberOfSecurities |-> numberOfSecurities.value ], numberOfSecurities.rest)

ZeroMarketDefinitionMessage ==
    [ marketCode         |-> [i \in 1 .. 4 |-> 0],
      marketName         |-> [i \in 1 .. 25 |-> 0],
      currencyCode       |-> [i \in 1 .. 3 |-> 0],
      numberOfSecurities |-> [i \in 1 .. 4 |-> 0] ]

(* Market Definition Message at zero, then each field in turn at the values it is checked at *)
CheckedMarketDefinitionMessage ==
    { ZeroMarketDefinitionMessage }
        \cup { [ZeroMarketDefinitionMessage EXCEPT !.marketCode = one] : one \in Sample(4) }
        \cup { [ZeroMarketDefinitionMessage EXCEPT !.marketName = one] : one \in Sample(25) }
        \cup { [ZeroMarketDefinitionMessage EXCEPT !.currencyCode = one] : one \in Sample(3) }
        \cup { [ZeroMarketDefinitionMessage EXCEPT !.numberOfSecurities = one] : one \in Sample(4) }

(***************************************************************************)
(* Face Value Composite: 9 bytes                                           *)
(***************************************************************************)

FaceValueComposite ==
    [ faceValue           : Sample(8),
      decimalsInFaceValue : Sample(1) ]

EncodeFaceValueComposite(message) ==
    message.faceValue
        \o message.decimalsInFaceValue

DecodeFaceValueComposite(bytes) ==
    LET faceValue == ReadBytes(bytes, 8) IN IF ~faceValue.ok THEN Fail ELSE
    LET decimalsInFaceValue == ReadBytes(faceValue.rest, 1) IN IF ~decimalsInFaceValue.ok THEN Fail ELSE
    Ok([ faceValue           |-> faceValue.value,
         decimalsInFaceValue |-> decimalsInFaceValue.value ], decimalsInFaceValue.rest)

ZeroFaceValueComposite ==
    [ faceValue           |-> [i \in 1 .. 8 |-> 0],
      decimalsInFaceValue |-> [i \in 1 .. 1 |-> 0] ]

(* Face Value Composite at zero, then each field in turn at the values it is checked at *)
CheckedFaceValueComposite ==
    { ZeroFaceValueComposite }
        \cup { [ZeroFaceValueComposite EXCEPT !.faceValue = one] : one \in Sample(8) }
        \cup { [ZeroFaceValueComposite EXCEPT !.decimalsInFaceValue = one] : one \in Sample(1) }

(***************************************************************************)
(* Call Price Composite: 5 bytes                                           *)
(***************************************************************************)

CallPriceComposite ==
    [ callPrice           : Sample(4),
      decimalsInCallPrice : Sample(1) ]

EncodeCallPriceComposite(message) ==
    message.callPrice
        \o message.decimalsInCallPrice

DecodeCallPriceComposite(bytes) ==
    LET callPrice == ReadBytes(bytes, 4) IN IF ~callPrice.ok THEN Fail ELSE
    LET decimalsInCallPrice == ReadBytes(callPrice.rest, 1) IN IF ~decimalsInCallPrice.ok THEN Fail ELSE
    Ok([ callPrice           |-> callPrice.value,
         decimalsInCallPrice |-> decimalsInCallPrice.value ], decimalsInCallPrice.rest)

ZeroCallPriceComposite ==
    [ callPrice           |-> [i \in 1 .. 4 |-> 0],
      decimalsInCallPrice |-> [i \in 1 .. 1 |-> 0] ]

(* Call Price Composite at zero, then each field in turn at the values it is checked at *)
CheckedCallPriceComposite ==
    { ZeroCallPriceComposite }
        \cup { [ZeroCallPriceComposite EXCEPT !.callPrice = one] : one \in Sample(4) }
        \cup { [ZeroCallPriceComposite EXCEPT !.decimalsInCallPrice = one] : one \in Sample(1) }

(***************************************************************************)
(* Entitlement Composite: 5 bytes                                          *)
(***************************************************************************)

EntitlementComposite ==
    [ entitlement           : Sample(4),
      decimalsInEntitlement : Sample(1) ]

EncodeEntitlementComposite(message) ==
    message.entitlement
        \o message.decimalsInEntitlement

DecodeEntitlementComposite(bytes) ==
    LET entitlement == ReadBytes(bytes, 4) IN IF ~entitlement.ok THEN Fail ELSE
    LET decimalsInEntitlement == ReadBytes(entitlement.rest, 1) IN IF ~decimalsInEntitlement.ok THEN Fail ELSE
    Ok([ entitlement           |-> entitlement.value,
         decimalsInEntitlement |-> decimalsInEntitlement.value ], decimalsInEntitlement.rest)

ZeroEntitlementComposite ==
    [ entitlement           |-> [i \in 1 .. 4 |-> 0],
      decimalsInEntitlement |-> [i \in 1 .. 1 |-> 0] ]

(* Entitlement Composite at zero, then each field in turn at the values it is checked at *)
CheckedEntitlementComposite ==
    { ZeroEntitlementComposite }
        \cup { [ZeroEntitlementComposite EXCEPT !.entitlement = one] : one \in Sample(4) }
        \cup { [ZeroEntitlementComposite EXCEPT !.decimalsInEntitlement = one] : one \in Sample(1) }

(***************************************************************************)
(* Underlying Security: 8 bytes                                            *)
(***************************************************************************)

UnderlyingSecurity ==
    [ underlyingSecurityCode : Sample(4),
      filler4                : Sample(4) ]

EncodeUnderlyingSecurity(message) ==
    message.underlyingSecurityCode
        \o message.filler4

DecodeUnderlyingSecurity(bytes) ==
    LET underlyingSecurityCode == ReadBytes(bytes, 4) IN IF ~underlyingSecurityCode.ok THEN Fail ELSE
    LET filler4 == ReadBytes(underlyingSecurityCode.rest, 4) IN IF ~filler4.ok THEN Fail ELSE
    Ok([ underlyingSecurityCode |-> underlyingSecurityCode.value,
         filler4                |-> filler4.value ], filler4.rest)

ZeroUnderlyingSecurity ==
    [ underlyingSecurityCode |-> [i \in 1 .. 4 |-> 0],
      filler4                |-> [i \in 1 .. 4 |-> 0] ]

(* Underlying Security at zero, then each field in turn at the values it is checked at *)
CheckedUnderlyingSecurity ==
    { ZeroUnderlyingSecurity }
        \cup { [ZeroUnderlyingSecurity EXCEPT !.underlyingSecurityCode = one] : one \in Sample(4) }
        \cup { [ZeroUnderlyingSecurity EXCEPT !.filler4 = one] : one \in Sample(4) }

(* A run of Underlying Security, written one after another *)
RECURSIVE EncodeUnderlyingSecurityList(_)
EncodeUnderlyingSecurityList(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeUnderlyingSecurity(Head(messages)) \o EncodeUnderlyingSecurityList(Tail(messages))

(* As many Underlying Security as the field that counts them says *)
RECURSIVE ReadUnderlyingSecurityList(_, _)
ReadUnderlyingSecurityList(bytes, count) ==
    IF count = 0
    THEN Ok(<< >>, bytes)
    ELSE LET one == DecodeUnderlyingSecurity(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadUnderlyingSecurityList(one.rest, count - 1)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Underlying Security of each kind, for the lists that carry them *)
OneUnderlyingSecurity == { ZeroUnderlyingSecurity }

(***************************************************************************)
(* Security Definition Message                                             *)
(***************************************************************************)

SecurityDefinitionMessage ==
    [ securityCode             : Sample(4),
      marketCode               : Sample(4),
      isinCode                 : Sample(12),
      instrumentType           : Sample(4),
      productType              : Sample(1),
      filler1                  : Sample(1),
      spreadTableCode          : Sample(2),
      securityShortName        : Sample(40),
      currencyCode             : Sample(3),
      securityNameGccs         : Sample(60),
      securityNameGb           : Sample(60),
      lotSize                  : Sample(4),
      filler4                  : Sample(4),
      previousClosingPrice     : Sample(4),
      vcmFlag                  : Sample(1),
      shortSellFlag            : Sample(1),
      casFlag                  : Sample(1),
      ccassFlag                : Sample(1),
      dummySecurityFlag        : Sample(1),
      secondFiller1            : Sample(1),
      stampDutyFlag            : Sample(1),
      thirdFiller1             : Sample(1),
      listingDate              : Sample(4),
      delistingDate            : Sample(4),
      freeText                 : Sample(38),
      filler62                 : Sample(62),
      posFlag                  : Sample(1),
      posUpperLimit            : Sample(4),
      posLowerLimit            : Sample(4),
      domainStmtSecurityCode   : Sample(4),
      filler37                 : Sample(37),
      efnFlag                  : Sample(1),
      accruedInterest          : Sample(4),
      couponRate               : Sample(4),
      fourthFiller1            : Sample(1),
      faceValueComposite       : FaceValueComposite,
      faceValueCurrency        : Sample(3),
      bondMaturityDate         : Sample(4),
      investorType             : Sample(1),
      filler44                 : Sample(44),
      conversionRatio          : Sample(4),
      strikePrice1             : Sample(4),
      strikePrice2             : Sample(4),
      warrantMaturityDate      : Sample(4),
      callPutFlag              : Sample(1),
      style                    : Sample(1),
      filler2                  : Sample(2),
      warrantType              : Sample(1),
      callPriceComposite       : CallPriceComposite,
      entitlementComposite     : EntitlementComposite,
      noWarrantsPerEntitlement : Sample(4),
      filler63                 : Sample(63),
      underlyingSecurity       : SampleLists(OneUnderlyingSecurity) ]

EncodeSecurityDefinitionMessage(message) ==
    message.securityCode
        \o message.marketCode
        \o message.isinCode
        \o message.instrumentType
        \o message.productType
        \o message.filler1
        \o message.spreadTableCode
        \o message.securityShortName
        \o message.currencyCode
        \o message.securityNameGccs
        \o message.securityNameGb
        \o message.lotSize
        \o message.filler4
        \o message.previousClosingPrice
        \o message.vcmFlag
        \o message.shortSellFlag
        \o message.casFlag
        \o message.ccassFlag
        \o message.dummySecurityFlag
        \o message.secondFiller1
        \o message.stampDutyFlag
        \o message.thirdFiller1
        \o message.listingDate
        \o message.delistingDate
        \o message.freeText
        \o message.filler62
        \o message.posFlag
        \o message.posUpperLimit
        \o message.posLowerLimit
        \o message.domainStmtSecurityCode
        \o message.filler37
        \o message.efnFlag
        \o message.accruedInterest
        \o message.couponRate
        \o message.fourthFiller1
        \o EncodeFaceValueComposite(message.faceValueComposite)
        \o message.faceValueCurrency
        \o message.bondMaturityDate
        \o message.investorType
        \o message.filler44
        \o message.conversionRatio
        \o message.strikePrice1
        \o message.strikePrice2
        \o message.warrantMaturityDate
        \o message.callPutFlag
        \o message.style
        \o message.filler2
        \o message.warrantType
        \o EncodeCallPriceComposite(message.callPriceComposite)
        \o EncodeEntitlementComposite(message.entitlementComposite)
        \o message.noWarrantsPerEntitlement
        \o message.filler63
        \o EncodeUIntLE(Len(message.underlyingSecurity), 2)
        \o EncodeUnderlyingSecurityList(message.underlyingSecurity)

DecodeSecurityDefinitionMessage(bytes) ==
    LET securityCode == ReadBytes(bytes, 4) IN IF ~securityCode.ok THEN Fail ELSE
    LET marketCode == ReadBytes(securityCode.rest, 4) IN IF ~marketCode.ok THEN Fail ELSE
    LET isinCode == ReadBytes(marketCode.rest, 12) IN IF ~isinCode.ok THEN Fail ELSE
    LET instrumentType == ReadBytes(isinCode.rest, 4) IN IF ~instrumentType.ok THEN Fail ELSE
    LET productType == ReadBytes(instrumentType.rest, 1) IN IF ~productType.ok THEN Fail ELSE
    LET filler1 == ReadBytes(productType.rest, 1) IN IF ~filler1.ok THEN Fail ELSE
    LET spreadTableCode == ReadBytes(filler1.rest, 2) IN IF ~spreadTableCode.ok THEN Fail ELSE
    LET securityShortName == ReadBytes(spreadTableCode.rest, 40) IN IF ~securityShortName.ok THEN Fail ELSE
    LET currencyCode == ReadBytes(securityShortName.rest, 3) IN IF ~currencyCode.ok THEN Fail ELSE
    LET securityNameGccs == ReadBytes(currencyCode.rest, 60) IN IF ~securityNameGccs.ok THEN Fail ELSE
    LET securityNameGb == ReadBytes(securityNameGccs.rest, 60) IN IF ~securityNameGb.ok THEN Fail ELSE
    LET lotSize == ReadBytes(securityNameGb.rest, 4) IN IF ~lotSize.ok THEN Fail ELSE
    LET filler4 == ReadBytes(lotSize.rest, 4) IN IF ~filler4.ok THEN Fail ELSE
    LET previousClosingPrice == ReadBytes(filler4.rest, 4) IN IF ~previousClosingPrice.ok THEN Fail ELSE
    LET vcmFlag == ReadBytes(previousClosingPrice.rest, 1) IN IF ~vcmFlag.ok THEN Fail ELSE
    LET shortSellFlag == ReadBytes(vcmFlag.rest, 1) IN IF ~shortSellFlag.ok THEN Fail ELSE
    LET casFlag == ReadBytes(shortSellFlag.rest, 1) IN IF ~casFlag.ok THEN Fail ELSE
    LET ccassFlag == ReadBytes(casFlag.rest, 1) IN IF ~ccassFlag.ok THEN Fail ELSE
    LET dummySecurityFlag == ReadBytes(ccassFlag.rest, 1) IN IF ~dummySecurityFlag.ok THEN Fail ELSE
    LET secondFiller1 == ReadBytes(dummySecurityFlag.rest, 1) IN IF ~secondFiller1.ok THEN Fail ELSE
    LET stampDutyFlag == ReadBytes(secondFiller1.rest, 1) IN IF ~stampDutyFlag.ok THEN Fail ELSE
    LET thirdFiller1 == ReadBytes(stampDutyFlag.rest, 1) IN IF ~thirdFiller1.ok THEN Fail ELSE
    LET listingDate == ReadBytes(thirdFiller1.rest, 4) IN IF ~listingDate.ok THEN Fail ELSE
    LET delistingDate == ReadBytes(listingDate.rest, 4) IN IF ~delistingDate.ok THEN Fail ELSE
    LET freeText == ReadBytes(delistingDate.rest, 38) IN IF ~freeText.ok THEN Fail ELSE
    LET filler62 == ReadBytes(freeText.rest, 62) IN IF ~filler62.ok THEN Fail ELSE
    LET posFlag == ReadBytes(filler62.rest, 1) IN IF ~posFlag.ok THEN Fail ELSE
    LET posUpperLimit == ReadBytes(posFlag.rest, 4) IN IF ~posUpperLimit.ok THEN Fail ELSE
    LET posLowerLimit == ReadBytes(posUpperLimit.rest, 4) IN IF ~posLowerLimit.ok THEN Fail ELSE
    LET domainStmtSecurityCode == ReadBytes(posLowerLimit.rest, 4) IN IF ~domainStmtSecurityCode.ok THEN Fail ELSE
    LET filler37 == ReadBytes(domainStmtSecurityCode.rest, 37) IN IF ~filler37.ok THEN Fail ELSE
    LET efnFlag == ReadBytes(filler37.rest, 1) IN IF ~efnFlag.ok THEN Fail ELSE
    LET accruedInterest == ReadBytes(efnFlag.rest, 4) IN IF ~accruedInterest.ok THEN Fail ELSE
    LET couponRate == ReadBytes(accruedInterest.rest, 4) IN IF ~couponRate.ok THEN Fail ELSE
    LET fourthFiller1 == ReadBytes(couponRate.rest, 1) IN IF ~fourthFiller1.ok THEN Fail ELSE
    LET faceValueComposite == DecodeFaceValueComposite(fourthFiller1.rest) IN IF ~faceValueComposite.ok THEN Fail ELSE
    LET faceValueCurrency == ReadBytes(faceValueComposite.rest, 3) IN IF ~faceValueCurrency.ok THEN Fail ELSE
    LET bondMaturityDate == ReadBytes(faceValueCurrency.rest, 4) IN IF ~bondMaturityDate.ok THEN Fail ELSE
    LET investorType == ReadBytes(bondMaturityDate.rest, 1) IN IF ~investorType.ok THEN Fail ELSE
    LET filler44 == ReadBytes(investorType.rest, 44) IN IF ~filler44.ok THEN Fail ELSE
    LET conversionRatio == ReadBytes(filler44.rest, 4) IN IF ~conversionRatio.ok THEN Fail ELSE
    LET strikePrice1 == ReadBytes(conversionRatio.rest, 4) IN IF ~strikePrice1.ok THEN Fail ELSE
    LET strikePrice2 == ReadBytes(strikePrice1.rest, 4) IN IF ~strikePrice2.ok THEN Fail ELSE
    LET warrantMaturityDate == ReadBytes(strikePrice2.rest, 4) IN IF ~warrantMaturityDate.ok THEN Fail ELSE
    LET callPutFlag == ReadBytes(warrantMaturityDate.rest, 1) IN IF ~callPutFlag.ok THEN Fail ELSE
    LET style == ReadBytes(callPutFlag.rest, 1) IN IF ~style.ok THEN Fail ELSE
    LET filler2 == ReadBytes(style.rest, 2) IN IF ~filler2.ok THEN Fail ELSE
    LET warrantType == ReadBytes(filler2.rest, 1) IN IF ~warrantType.ok THEN Fail ELSE
    LET callPriceComposite == DecodeCallPriceComposite(warrantType.rest) IN IF ~callPriceComposite.ok THEN Fail ELSE
    LET entitlementComposite == DecodeEntitlementComposite(callPriceComposite.rest) IN IF ~entitlementComposite.ok THEN Fail ELSE
    LET noWarrantsPerEntitlement == ReadBytes(entitlementComposite.rest, 4) IN IF ~noWarrantsPerEntitlement.ok THEN Fail ELSE
    LET filler63 == ReadBytes(noWarrantsPerEntitlement.rest, 63) IN IF ~filler63.ok THEN Fail ELSE
    LET noUnderlyingSecurities == ReadUIntLE(filler63.rest, 2) IN IF ~noUnderlyingSecurities.ok THEN Fail ELSE
    LET underlyingSecurity == ReadUnderlyingSecurityList(noUnderlyingSecurities.rest, noUnderlyingSecurities.value) IN IF ~underlyingSecurity.ok THEN Fail ELSE
    Ok([ securityCode             |-> securityCode.value,
         marketCode               |-> marketCode.value,
         isinCode                 |-> isinCode.value,
         instrumentType           |-> instrumentType.value,
         productType              |-> productType.value,
         filler1                  |-> filler1.value,
         spreadTableCode          |-> spreadTableCode.value,
         securityShortName        |-> securityShortName.value,
         currencyCode             |-> currencyCode.value,
         securityNameGccs         |-> securityNameGccs.value,
         securityNameGb           |-> securityNameGb.value,
         lotSize                  |-> lotSize.value,
         filler4                  |-> filler4.value,
         previousClosingPrice     |-> previousClosingPrice.value,
         vcmFlag                  |-> vcmFlag.value,
         shortSellFlag            |-> shortSellFlag.value,
         casFlag                  |-> casFlag.value,
         ccassFlag                |-> ccassFlag.value,
         dummySecurityFlag        |-> dummySecurityFlag.value,
         secondFiller1            |-> secondFiller1.value,
         stampDutyFlag            |-> stampDutyFlag.value,
         thirdFiller1             |-> thirdFiller1.value,
         listingDate              |-> listingDate.value,
         delistingDate            |-> delistingDate.value,
         freeText                 |-> freeText.value,
         filler62                 |-> filler62.value,
         posFlag                  |-> posFlag.value,
         posUpperLimit            |-> posUpperLimit.value,
         posLowerLimit            |-> posLowerLimit.value,
         domainStmtSecurityCode   |-> domainStmtSecurityCode.value,
         filler37                 |-> filler37.value,
         efnFlag                  |-> efnFlag.value,
         accruedInterest          |-> accruedInterest.value,
         couponRate               |-> couponRate.value,
         fourthFiller1            |-> fourthFiller1.value,
         faceValueComposite       |-> faceValueComposite.value,
         faceValueCurrency        |-> faceValueCurrency.value,
         bondMaturityDate         |-> bondMaturityDate.value,
         investorType             |-> investorType.value,
         filler44                 |-> filler44.value,
         conversionRatio          |-> conversionRatio.value,
         strikePrice1             |-> strikePrice1.value,
         strikePrice2             |-> strikePrice2.value,
         warrantMaturityDate      |-> warrantMaturityDate.value,
         callPutFlag              |-> callPutFlag.value,
         style                    |-> style.value,
         filler2                  |-> filler2.value,
         warrantType              |-> warrantType.value,
         callPriceComposite       |-> callPriceComposite.value,
         entitlementComposite     |-> entitlementComposite.value,
         noWarrantsPerEntitlement |-> noWarrantsPerEntitlement.value,
         filler63                 |-> filler63.value,
         underlyingSecurity       |-> underlyingSecurity.value ], underlyingSecurity.rest)

ZeroSecurityDefinitionMessage ==
    [ securityCode             |-> [i \in 1 .. 4 |-> 0],
      marketCode               |-> [i \in 1 .. 4 |-> 0],
      isinCode                 |-> [i \in 1 .. 12 |-> 0],
      instrumentType           |-> [i \in 1 .. 4 |-> 0],
      productType              |-> [i \in 1 .. 1 |-> 0],
      filler1                  |-> [i \in 1 .. 1 |-> 0],
      spreadTableCode          |-> [i \in 1 .. 2 |-> 0],
      securityShortName        |-> [i \in 1 .. 40 |-> 0],
      currencyCode             |-> [i \in 1 .. 3 |-> 0],
      securityNameGccs         |-> [i \in 1 .. 60 |-> 0],
      securityNameGb           |-> [i \in 1 .. 60 |-> 0],
      lotSize                  |-> [i \in 1 .. 4 |-> 0],
      filler4                  |-> [i \in 1 .. 4 |-> 0],
      previousClosingPrice     |-> [i \in 1 .. 4 |-> 0],
      vcmFlag                  |-> [i \in 1 .. 1 |-> 0],
      shortSellFlag            |-> [i \in 1 .. 1 |-> 0],
      casFlag                  |-> [i \in 1 .. 1 |-> 0],
      ccassFlag                |-> [i \in 1 .. 1 |-> 0],
      dummySecurityFlag        |-> [i \in 1 .. 1 |-> 0],
      secondFiller1            |-> [i \in 1 .. 1 |-> 0],
      stampDutyFlag            |-> [i \in 1 .. 1 |-> 0],
      thirdFiller1             |-> [i \in 1 .. 1 |-> 0],
      listingDate              |-> [i \in 1 .. 4 |-> 0],
      delistingDate            |-> [i \in 1 .. 4 |-> 0],
      freeText                 |-> [i \in 1 .. 38 |-> 0],
      filler62                 |-> [i \in 1 .. 62 |-> 0],
      posFlag                  |-> [i \in 1 .. 1 |-> 0],
      posUpperLimit            |-> [i \in 1 .. 4 |-> 0],
      posLowerLimit            |-> [i \in 1 .. 4 |-> 0],
      domainStmtSecurityCode   |-> [i \in 1 .. 4 |-> 0],
      filler37                 |-> [i \in 1 .. 37 |-> 0],
      efnFlag                  |-> [i \in 1 .. 1 |-> 0],
      accruedInterest          |-> [i \in 1 .. 4 |-> 0],
      couponRate               |-> [i \in 1 .. 4 |-> 0],
      fourthFiller1            |-> [i \in 1 .. 1 |-> 0],
      faceValueComposite       |-> ZeroFaceValueComposite,
      faceValueCurrency        |-> [i \in 1 .. 3 |-> 0],
      bondMaturityDate         |-> [i \in 1 .. 4 |-> 0],
      investorType             |-> [i \in 1 .. 1 |-> 0],
      filler44                 |-> [i \in 1 .. 44 |-> 0],
      conversionRatio          |-> [i \in 1 .. 4 |-> 0],
      strikePrice1             |-> [i \in 1 .. 4 |-> 0],
      strikePrice2             |-> [i \in 1 .. 4 |-> 0],
      warrantMaturityDate      |-> [i \in 1 .. 4 |-> 0],
      callPutFlag              |-> [i \in 1 .. 1 |-> 0],
      style                    |-> [i \in 1 .. 1 |-> 0],
      filler2                  |-> [i \in 1 .. 2 |-> 0],
      warrantType              |-> [i \in 1 .. 1 |-> 0],
      callPriceComposite       |-> ZeroCallPriceComposite,
      entitlementComposite     |-> ZeroEntitlementComposite,
      noWarrantsPerEntitlement |-> [i \in 1 .. 4 |-> 0],
      filler63                 |-> [i \in 1 .. 63 |-> 0],
      underlyingSecurity       |-> << >> ]

(* Security Definition Message at zero, then each field in turn at the values it is checked at *)
CheckedSecurityDefinitionMessage ==
    { ZeroSecurityDefinitionMessage }
        \cup { [ZeroSecurityDefinitionMessage EXCEPT !.securityCode = one] : one \in Sample(4) }
        \cup { [ZeroSecurityDefinitionMessage EXCEPT !.marketCode = one] : one \in Sample(4) }
        \cup { [ZeroSecurityDefinitionMessage EXCEPT !.isinCode = one] : one \in Sample(12) }
        \cup { [ZeroSecurityDefinitionMessage EXCEPT !.instrumentType = one] : one \in Sample(4) }
        \cup { [ZeroSecurityDefinitionMessage EXCEPT !.productType = one] : one \in Sample(1) }
        \cup { [ZeroSecurityDefinitionMessage EXCEPT !.filler1 = one] : one \in Sample(1) }
        \cup { [ZeroSecurityDefinitionMessage EXCEPT !.spreadTableCode = one] : one \in Sample(2) }
        \cup { [ZeroSecurityDefinitionMessage EXCEPT !.securityShortName = one] : one \in Sample(40) }
        \cup { [ZeroSecurityDefinitionMessage EXCEPT !.currencyCode = one] : one \in Sample(3) }
        \cup { [ZeroSecurityDefinitionMessage EXCEPT !.securityNameGccs = one] : one \in Sample(60) }
        \cup { [ZeroSecurityDefinitionMessage EXCEPT !.securityNameGb = one] : one \in Sample(60) }
        \cup { [ZeroSecurityDefinitionMessage EXCEPT !.lotSize = one] : one \in Sample(4) }
        \cup { [ZeroSecurityDefinitionMessage EXCEPT !.filler4 = one] : one \in Sample(4) }
        \cup { [ZeroSecurityDefinitionMessage EXCEPT !.previousClosingPrice = one] : one \in Sample(4) }
        \cup { [ZeroSecurityDefinitionMessage EXCEPT !.vcmFlag = one] : one \in Sample(1) }
        \cup { [ZeroSecurityDefinitionMessage EXCEPT !.shortSellFlag = one] : one \in Sample(1) }
        \cup { [ZeroSecurityDefinitionMessage EXCEPT !.casFlag = one] : one \in Sample(1) }
        \cup { [ZeroSecurityDefinitionMessage EXCEPT !.ccassFlag = one] : one \in Sample(1) }
        \cup { [ZeroSecurityDefinitionMessage EXCEPT !.dummySecurityFlag = one] : one \in Sample(1) }
        \cup { [ZeroSecurityDefinitionMessage EXCEPT !.secondFiller1 = one] : one \in Sample(1) }
        \cup { [ZeroSecurityDefinitionMessage EXCEPT !.stampDutyFlag = one] : one \in Sample(1) }
        \cup { [ZeroSecurityDefinitionMessage EXCEPT !.thirdFiller1 = one] : one \in Sample(1) }
        \cup { [ZeroSecurityDefinitionMessage EXCEPT !.listingDate = one] : one \in Sample(4) }
        \cup { [ZeroSecurityDefinitionMessage EXCEPT !.delistingDate = one] : one \in Sample(4) }
        \cup { [ZeroSecurityDefinitionMessage EXCEPT !.freeText = one] : one \in Sample(38) }
        \cup { [ZeroSecurityDefinitionMessage EXCEPT !.filler62 = one] : one \in Sample(62) }
        \cup { [ZeroSecurityDefinitionMessage EXCEPT !.posFlag = one] : one \in Sample(1) }
        \cup { [ZeroSecurityDefinitionMessage EXCEPT !.posUpperLimit = one] : one \in Sample(4) }
        \cup { [ZeroSecurityDefinitionMessage EXCEPT !.posLowerLimit = one] : one \in Sample(4) }
        \cup { [ZeroSecurityDefinitionMessage EXCEPT !.domainStmtSecurityCode = one] : one \in Sample(4) }
        \cup { [ZeroSecurityDefinitionMessage EXCEPT !.filler37 = one] : one \in Sample(37) }
        \cup { [ZeroSecurityDefinitionMessage EXCEPT !.efnFlag = one] : one \in Sample(1) }
        \cup { [ZeroSecurityDefinitionMessage EXCEPT !.accruedInterest = one] : one \in Sample(4) }
        \cup { [ZeroSecurityDefinitionMessage EXCEPT !.couponRate = one] : one \in Sample(4) }
        \cup { [ZeroSecurityDefinitionMessage EXCEPT !.fourthFiller1 = one] : one \in Sample(1) }
        \cup { [ZeroSecurityDefinitionMessage EXCEPT !.faceValueComposite = one] : one \in CheckedFaceValueComposite }
        \cup { [ZeroSecurityDefinitionMessage EXCEPT !.faceValueCurrency = one] : one \in Sample(3) }
        \cup { [ZeroSecurityDefinitionMessage EXCEPT !.bondMaturityDate = one] : one \in Sample(4) }
        \cup { [ZeroSecurityDefinitionMessage EXCEPT !.investorType = one] : one \in Sample(1) }
        \cup { [ZeroSecurityDefinitionMessage EXCEPT !.filler44 = one] : one \in Sample(44) }
        \cup { [ZeroSecurityDefinitionMessage EXCEPT !.conversionRatio = one] : one \in Sample(4) }
        \cup { [ZeroSecurityDefinitionMessage EXCEPT !.strikePrice1 = one] : one \in Sample(4) }
        \cup { [ZeroSecurityDefinitionMessage EXCEPT !.strikePrice2 = one] : one \in Sample(4) }
        \cup { [ZeroSecurityDefinitionMessage EXCEPT !.warrantMaturityDate = one] : one \in Sample(4) }
        \cup { [ZeroSecurityDefinitionMessage EXCEPT !.callPutFlag = one] : one \in Sample(1) }
        \cup { [ZeroSecurityDefinitionMessage EXCEPT !.style = one] : one \in Sample(1) }
        \cup { [ZeroSecurityDefinitionMessage EXCEPT !.filler2 = one] : one \in Sample(2) }
        \cup { [ZeroSecurityDefinitionMessage EXCEPT !.warrantType = one] : one \in Sample(1) }
        \cup { [ZeroSecurityDefinitionMessage EXCEPT !.callPriceComposite = one] : one \in CheckedCallPriceComposite }
        \cup { [ZeroSecurityDefinitionMessage EXCEPT !.entitlementComposite = one] : one \in CheckedEntitlementComposite }
        \cup { [ZeroSecurityDefinitionMessage EXCEPT !.noWarrantsPerEntitlement = one] : one \in Sample(4) }
        \cup { [ZeroSecurityDefinitionMessage EXCEPT !.filler63 = one] : one \in Sample(63) }
        \cup { [ZeroSecurityDefinitionMessage EXCEPT !.underlyingSecurity = one] : one \in SampleLists(OneUnderlyingSecurity) }

(***************************************************************************)
(* Liquidity Provider: 2 bytes                                             *)
(***************************************************************************)

LiquidityProvider ==
    [ lpBrokerNumber : Sample(2) ]

EncodeLiquidityProvider(message) ==
    message.lpBrokerNumber

DecodeLiquidityProvider(bytes) ==
    LET lpBrokerNumber == ReadBytes(bytes, 2) IN IF ~lpBrokerNumber.ok THEN Fail ELSE
    Ok([ lpBrokerNumber |-> lpBrokerNumber.value ], lpBrokerNumber.rest)

ZeroLiquidityProvider ==
    [ lpBrokerNumber |-> [i \in 1 .. 2 |-> 0] ]

(* Liquidity Provider at zero, then each field in turn at the values it is checked at *)
CheckedLiquidityProvider ==
    { ZeroLiquidityProvider }
        \cup { [ZeroLiquidityProvider EXCEPT !.lpBrokerNumber = one] : one \in Sample(2) }

(* A run of Liquidity Provider, written one after another *)
RECURSIVE EncodeLiquidityProviderList(_)
EncodeLiquidityProviderList(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeLiquidityProvider(Head(messages)) \o EncodeLiquidityProviderList(Tail(messages))

(* As many Liquidity Provider as the field that counts them says *)
RECURSIVE ReadLiquidityProviderList(_, _)
ReadLiquidityProviderList(bytes, count) ==
    IF count = 0
    THEN Ok(<< >>, bytes)
    ELSE LET one == DecodeLiquidityProvider(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadLiquidityProviderList(one.rest, count - 1)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Liquidity Provider of each kind, for the lists that carry them *)
OneLiquidityProvider == { ZeroLiquidityProvider }

(***************************************************************************)
(* Liquidity Provider Message                                              *)
(***************************************************************************)

LiquidityProviderMessage ==
    [ securityCode      : Sample(4),
      liquidityProvider : SampleLists(OneLiquidityProvider) ]

EncodeLiquidityProviderMessage(message) ==
    message.securityCode
        \o EncodeUIntLE(Len(message.liquidityProvider), 2)
        \o EncodeLiquidityProviderList(message.liquidityProvider)

DecodeLiquidityProviderMessage(bytes) ==
    LET securityCode == ReadBytes(bytes, 4) IN IF ~securityCode.ok THEN Fail ELSE
    LET noLiquidityProviders == ReadUIntLE(securityCode.rest, 2) IN IF ~noLiquidityProviders.ok THEN Fail ELSE
    LET liquidityProvider == ReadLiquidityProviderList(noLiquidityProviders.rest, noLiquidityProviders.value) IN IF ~liquidityProvider.ok THEN Fail ELSE
    Ok([ securityCode      |-> securityCode.value,
         liquidityProvider |-> liquidityProvider.value ], liquidityProvider.rest)

ZeroLiquidityProviderMessage ==
    [ securityCode      |-> [i \in 1 .. 4 |-> 0],
      liquidityProvider |-> << >> ]

(* Liquidity Provider Message at zero, then each field in turn at the values it is checked at *)
CheckedLiquidityProviderMessage ==
    { ZeroLiquidityProviderMessage }
        \cup { [ZeroLiquidityProviderMessage EXCEPT !.securityCode = one] : one \in Sample(4) }
        \cup { [ZeroLiquidityProviderMessage EXCEPT !.liquidityProvider = one] : one \in SampleLists(OneLiquidityProvider) }

(***************************************************************************)
(* Currency Rate Message: 12 bytes                                         *)
(***************************************************************************)

CurrencyRateMessage ==
    [ currencyCode   : Sample(3),
      filler1        : Sample(1),
      currencyFactor : Sample(2),
      filler2        : Sample(2),
      currencyRate   : Sample(4) ]

EncodeCurrencyRateMessage(message) ==
    message.currencyCode
        \o message.filler1
        \o message.currencyFactor
        \o message.filler2
        \o message.currencyRate

DecodeCurrencyRateMessage(bytes) ==
    LET currencyCode == ReadBytes(bytes, 3) IN IF ~currencyCode.ok THEN Fail ELSE
    LET filler1 == ReadBytes(currencyCode.rest, 1) IN IF ~filler1.ok THEN Fail ELSE
    LET currencyFactor == ReadBytes(filler1.rest, 2) IN IF ~currencyFactor.ok THEN Fail ELSE
    LET filler2 == ReadBytes(currencyFactor.rest, 2) IN IF ~filler2.ok THEN Fail ELSE
    LET currencyRate == ReadBytes(filler2.rest, 4) IN IF ~currencyRate.ok THEN Fail ELSE
    Ok([ currencyCode   |-> currencyCode.value,
         filler1        |-> filler1.value,
         currencyFactor |-> currencyFactor.value,
         filler2        |-> filler2.value,
         currencyRate   |-> currencyRate.value ], currencyRate.rest)

ZeroCurrencyRateMessage ==
    [ currencyCode   |-> [i \in 1 .. 3 |-> 0],
      filler1        |-> [i \in 1 .. 1 |-> 0],
      currencyFactor |-> [i \in 1 .. 2 |-> 0],
      filler2        |-> [i \in 1 .. 2 |-> 0],
      currencyRate   |-> [i \in 1 .. 4 |-> 0] ]

(* Currency Rate Message at zero, then each field in turn at the values it is checked at *)
CheckedCurrencyRateMessage ==
    { ZeroCurrencyRateMessage }
        \cup { [ZeroCurrencyRateMessage EXCEPT !.currencyCode = one] : one \in Sample(3) }
        \cup { [ZeroCurrencyRateMessage EXCEPT !.filler1 = one] : one \in Sample(1) }
        \cup { [ZeroCurrencyRateMessage EXCEPT !.currencyFactor = one] : one \in Sample(2) }
        \cup { [ZeroCurrencyRateMessage EXCEPT !.filler2 = one] : one \in Sample(2) }
        \cup { [ZeroCurrencyRateMessage EXCEPT !.currencyRate = one] : one \in Sample(4) }

(***************************************************************************)
(* Reference Price Message: 16 bytes                                       *)
(***************************************************************************)

ReferencePriceMessage ==
    [ securityCode   : Sample(4),
      referencePrice : Sample(4),
      lowerPrice     : Sample(4),
      upperPrice     : Sample(4) ]

EncodeReferencePriceMessage(message) ==
    message.securityCode
        \o message.referencePrice
        \o message.lowerPrice
        \o message.upperPrice

DecodeReferencePriceMessage(bytes) ==
    LET securityCode == ReadBytes(bytes, 4) IN IF ~securityCode.ok THEN Fail ELSE
    LET referencePrice == ReadBytes(securityCode.rest, 4) IN IF ~referencePrice.ok THEN Fail ELSE
    LET lowerPrice == ReadBytes(referencePrice.rest, 4) IN IF ~lowerPrice.ok THEN Fail ELSE
    LET upperPrice == ReadBytes(lowerPrice.rest, 4) IN IF ~upperPrice.ok THEN Fail ELSE
    Ok([ securityCode   |-> securityCode.value,
         referencePrice |-> referencePrice.value,
         lowerPrice     |-> lowerPrice.value,
         upperPrice     |-> upperPrice.value ], upperPrice.rest)

ZeroReferencePriceMessage ==
    [ securityCode   |-> [i \in 1 .. 4 |-> 0],
      referencePrice |-> [i \in 1 .. 4 |-> 0],
      lowerPrice     |-> [i \in 1 .. 4 |-> 0],
      upperPrice     |-> [i \in 1 .. 4 |-> 0] ]

(* Reference Price Message at zero, then each field in turn at the values it is checked at *)
CheckedReferencePriceMessage ==
    { ZeroReferencePriceMessage }
        \cup { [ZeroReferencePriceMessage EXCEPT !.securityCode = one] : one \in Sample(4) }
        \cup { [ZeroReferencePriceMessage EXCEPT !.referencePrice = one] : one \in Sample(4) }
        \cup { [ZeroReferencePriceMessage EXCEPT !.lowerPrice = one] : one \in Sample(4) }
        \cup { [ZeroReferencePriceMessage EXCEPT !.upperPrice = one] : one \in Sample(4) }

(***************************************************************************)
(* Refresh Complete Message: 4 bytes                                       *)
(***************************************************************************)

RefreshCompleteMessage ==
    [ lastSeqNum : Sample(4) ]

EncodeRefreshCompleteMessage(message) ==
    message.lastSeqNum

DecodeRefreshCompleteMessage(bytes) ==
    LET lastSeqNum == ReadBytes(bytes, 4) IN IF ~lastSeqNum.ok THEN Fail ELSE
    Ok([ lastSeqNum |-> lastSeqNum.value ], lastSeqNum.rest)

ZeroRefreshCompleteMessage ==
    [ lastSeqNum |-> [i \in 1 .. 4 |-> 0] ]

(* Refresh Complete Message at zero, then each field in turn at the values it is checked at *)
CheckedRefreshCompleteMessage ==
    { ZeroRefreshCompleteMessage }
        \cup { [ZeroRefreshCompleteMessage EXCEPT !.lastSeqNum = one] : one \in Sample(4) }

(***************************************************************************)
(* Logon Message: 12 bytes                                                 *)
(***************************************************************************)

LogonMessage ==
    [ username : Sample(12) ]

EncodeLogonMessage(message) ==
    message.username

DecodeLogonMessage(bytes) ==
    LET username == ReadBytes(bytes, 12) IN IF ~username.ok THEN Fail ELSE
    Ok([ username |-> username.value ], username.rest)

ZeroLogonMessage ==
    [ username |-> [i \in 1 .. 12 |-> 0] ]

(* Logon Message at zero, then each field in turn at the values it is checked at *)
CheckedLogonMessage ==
    { ZeroLogonMessage }
        \cup { [ZeroLogonMessage EXCEPT !.username = one] : one \in Sample(12) }

(***************************************************************************)
(* Logon Response Message: 4 bytes                                         *)
(***************************************************************************)

LogonResponseMessage ==
    [ sessionStatus : Sample(1),
      filler3       : Sample(3) ]

EncodeLogonResponseMessage(message) ==
    message.sessionStatus
        \o message.filler3

DecodeLogonResponseMessage(bytes) ==
    LET sessionStatus == ReadBytes(bytes, 1) IN IF ~sessionStatus.ok THEN Fail ELSE
    LET filler3 == ReadBytes(sessionStatus.rest, 3) IN IF ~filler3.ok THEN Fail ELSE
    Ok([ sessionStatus |-> sessionStatus.value,
         filler3       |-> filler3.value ], filler3.rest)

ZeroLogonResponseMessage ==
    [ sessionStatus |-> [i \in 1 .. 1 |-> 0],
      filler3       |-> [i \in 1 .. 3 |-> 0] ]

(* Logon Response Message at zero, then each field in turn at the values it is checked at *)
CheckedLogonResponseMessage ==
    { ZeroLogonResponseMessage }
        \cup { [ZeroLogonResponseMessage EXCEPT !.sessionStatus = one] : one \in Sample(1) }
        \cup { [ZeroLogonResponseMessage EXCEPT !.filler3 = one] : one \in Sample(3) }

(***************************************************************************)
(* Retransmission Request Message: 12 bytes                                *)
(***************************************************************************)

RetransmissionRequestMessage ==
    [ channelId   : Sample(2),
      filler2     : Sample(2),
      beginSeqNum : Sample(4),
      endSeqNum   : Sample(4) ]

EncodeRetransmissionRequestMessage(message) ==
    message.channelId
        \o message.filler2
        \o message.beginSeqNum
        \o message.endSeqNum

DecodeRetransmissionRequestMessage(bytes) ==
    LET channelId == ReadBytes(bytes, 2) IN IF ~channelId.ok THEN Fail ELSE
    LET filler2 == ReadBytes(channelId.rest, 2) IN IF ~filler2.ok THEN Fail ELSE
    LET beginSeqNum == ReadBytes(filler2.rest, 4) IN IF ~beginSeqNum.ok THEN Fail ELSE
    LET endSeqNum == ReadBytes(beginSeqNum.rest, 4) IN IF ~endSeqNum.ok THEN Fail ELSE
    Ok([ channelId   |-> channelId.value,
         filler2     |-> filler2.value,
         beginSeqNum |-> beginSeqNum.value,
         endSeqNum   |-> endSeqNum.value ], endSeqNum.rest)

ZeroRetransmissionRequestMessage ==
    [ channelId   |-> [i \in 1 .. 2 |-> 0],
      filler2     |-> [i \in 1 .. 2 |-> 0],
      beginSeqNum |-> [i \in 1 .. 4 |-> 0],
      endSeqNum   |-> [i \in 1 .. 4 |-> 0] ]

(* Retransmission Request Message at zero, then each field in turn at the values it is checked at *)
CheckedRetransmissionRequestMessage ==
    { ZeroRetransmissionRequestMessage }
        \cup { [ZeroRetransmissionRequestMessage EXCEPT !.channelId = one] : one \in Sample(2) }
        \cup { [ZeroRetransmissionRequestMessage EXCEPT !.filler2 = one] : one \in Sample(2) }
        \cup { [ZeroRetransmissionRequestMessage EXCEPT !.beginSeqNum = one] : one \in Sample(4) }
        \cup { [ZeroRetransmissionRequestMessage EXCEPT !.endSeqNum = one] : one \in Sample(4) }

(***************************************************************************)
(* Retransmission Response Message: 12 bytes                               *)
(***************************************************************************)

RetransmissionResponseMessage ==
    [ channelId     : Sample(2),
      retransStatus : Sample(1),
      filler1       : Sample(1),
      beginSeqNum   : Sample(4),
      endSeqNum     : Sample(4) ]

EncodeRetransmissionResponseMessage(message) ==
    message.channelId
        \o message.retransStatus
        \o message.filler1
        \o message.beginSeqNum
        \o message.endSeqNum

DecodeRetransmissionResponseMessage(bytes) ==
    LET channelId == ReadBytes(bytes, 2) IN IF ~channelId.ok THEN Fail ELSE
    LET retransStatus == ReadBytes(channelId.rest, 1) IN IF ~retransStatus.ok THEN Fail ELSE
    LET filler1 == ReadBytes(retransStatus.rest, 1) IN IF ~filler1.ok THEN Fail ELSE
    LET beginSeqNum == ReadBytes(filler1.rest, 4) IN IF ~beginSeqNum.ok THEN Fail ELSE
    LET endSeqNum == ReadBytes(beginSeqNum.rest, 4) IN IF ~endSeqNum.ok THEN Fail ELSE
    Ok([ channelId     |-> channelId.value,
         retransStatus |-> retransStatus.value,
         filler1       |-> filler1.value,
         beginSeqNum   |-> beginSeqNum.value,
         endSeqNum     |-> endSeqNum.value ], endSeqNum.rest)

ZeroRetransmissionResponseMessage ==
    [ channelId     |-> [i \in 1 .. 2 |-> 0],
      retransStatus |-> [i \in 1 .. 1 |-> 0],
      filler1       |-> [i \in 1 .. 1 |-> 0],
      beginSeqNum   |-> [i \in 1 .. 4 |-> 0],
      endSeqNum     |-> [i \in 1 .. 4 |-> 0] ]

(* Retransmission Response Message at zero, then each field in turn at the values it is checked at *)
CheckedRetransmissionResponseMessage ==
    { ZeroRetransmissionResponseMessage }
        \cup { [ZeroRetransmissionResponseMessage EXCEPT !.channelId = one] : one \in Sample(2) }
        \cup { [ZeroRetransmissionResponseMessage EXCEPT !.retransStatus = one] : one \in Sample(1) }
        \cup { [ZeroRetransmissionResponseMessage EXCEPT !.filler1 = one] : one \in Sample(1) }
        \cup { [ZeroRetransmissionResponseMessage EXCEPT !.beginSeqNum = one] : one \in Sample(4) }
        \cup { [ZeroRetransmissionResponseMessage EXCEPT !.endSeqNum = one] : one \in Sample(4) }

(***************************************************************************)
(* Trading Session Status Message: 28 bytes                                *)
(***************************************************************************)

TradingSessionStatusMessage ==
    [ marketCode            : Sample(4),
      filler1               : Sample(1),
      tradingSessionSubId   : Sample(1),
      tradingSesStatus      : Sample(1),
      tradingSesControlFlag : Sample(1),
      filler4               : Sample(4),
      startDateTime         : Sample(8),
      endDateTime           : Sample(8) ]

EncodeTradingSessionStatusMessage(message) ==
    message.marketCode
        \o message.filler1
        \o message.tradingSessionSubId
        \o message.tradingSesStatus
        \o message.tradingSesControlFlag
        \o message.filler4
        \o message.startDateTime
        \o message.endDateTime

DecodeTradingSessionStatusMessage(bytes) ==
    LET marketCode == ReadBytes(bytes, 4) IN IF ~marketCode.ok THEN Fail ELSE
    LET filler1 == ReadBytes(marketCode.rest, 1) IN IF ~filler1.ok THEN Fail ELSE
    LET tradingSessionSubId == ReadBytes(filler1.rest, 1) IN IF ~tradingSessionSubId.ok THEN Fail ELSE
    LET tradingSesStatus == ReadBytes(tradingSessionSubId.rest, 1) IN IF ~tradingSesStatus.ok THEN Fail ELSE
    LET tradingSesControlFlag == ReadBytes(tradingSesStatus.rest, 1) IN IF ~tradingSesControlFlag.ok THEN Fail ELSE
    LET filler4 == ReadBytes(tradingSesControlFlag.rest, 4) IN IF ~filler4.ok THEN Fail ELSE
    LET startDateTime == ReadBytes(filler4.rest, 8) IN IF ~startDateTime.ok THEN Fail ELSE
    LET endDateTime == ReadBytes(startDateTime.rest, 8) IN IF ~endDateTime.ok THEN Fail ELSE
    Ok([ marketCode            |-> marketCode.value,
         filler1               |-> filler1.value,
         tradingSessionSubId   |-> tradingSessionSubId.value,
         tradingSesStatus      |-> tradingSesStatus.value,
         tradingSesControlFlag |-> tradingSesControlFlag.value,
         filler4               |-> filler4.value,
         startDateTime         |-> startDateTime.value,
         endDateTime           |-> endDateTime.value ], endDateTime.rest)

ZeroTradingSessionStatusMessage ==
    [ marketCode            |-> [i \in 1 .. 4 |-> 0],
      filler1               |-> [i \in 1 .. 1 |-> 0],
      tradingSessionSubId   |-> [i \in 1 .. 1 |-> 0],
      tradingSesStatus      |-> [i \in 1 .. 1 |-> 0],
      tradingSesControlFlag |-> [i \in 1 .. 1 |-> 0],
      filler4               |-> [i \in 1 .. 4 |-> 0],
      startDateTime         |-> [i \in 1 .. 8 |-> 0],
      endDateTime           |-> [i \in 1 .. 8 |-> 0] ]

(* Trading Session Status Message at zero, then each field in turn at the values it is checked at *)
CheckedTradingSessionStatusMessage ==
    { ZeroTradingSessionStatusMessage }
        \cup { [ZeroTradingSessionStatusMessage EXCEPT !.marketCode = one] : one \in Sample(4) }
        \cup { [ZeroTradingSessionStatusMessage EXCEPT !.filler1 = one] : one \in Sample(1) }
        \cup { [ZeroTradingSessionStatusMessage EXCEPT !.tradingSessionSubId = one] : one \in Sample(1) }
        \cup { [ZeroTradingSessionStatusMessage EXCEPT !.tradingSesStatus = one] : one \in Sample(1) }
        \cup { [ZeroTradingSessionStatusMessage EXCEPT !.tradingSesControlFlag = one] : one \in Sample(1) }
        \cup { [ZeroTradingSessionStatusMessage EXCEPT !.filler4 = one] : one \in Sample(4) }
        \cup { [ZeroTradingSessionStatusMessage EXCEPT !.startDateTime = one] : one \in Sample(8) }
        \cup { [ZeroTradingSessionStatusMessage EXCEPT !.endDateTime = one] : one \in Sample(8) }

(***************************************************************************)
(* Security Status Message: 8 bytes                                        *)
(***************************************************************************)

SecurityStatusMessage ==
    [ securityCode        : Sample(4),
      suspensionIndicator : Sample(1),
      filler3             : Sample(3) ]

EncodeSecurityStatusMessage(message) ==
    message.securityCode
        \o message.suspensionIndicator
        \o message.filler3

DecodeSecurityStatusMessage(bytes) ==
    LET securityCode == ReadBytes(bytes, 4) IN IF ~securityCode.ok THEN Fail ELSE
    LET suspensionIndicator == ReadBytes(securityCode.rest, 1) IN IF ~suspensionIndicator.ok THEN Fail ELSE
    LET filler3 == ReadBytes(suspensionIndicator.rest, 3) IN IF ~filler3.ok THEN Fail ELSE
    Ok([ securityCode        |-> securityCode.value,
         suspensionIndicator |-> suspensionIndicator.value,
         filler3             |-> filler3.value ], filler3.rest)

ZeroSecurityStatusMessage ==
    [ securityCode        |-> [i \in 1 .. 4 |-> 0],
      suspensionIndicator |-> [i \in 1 .. 1 |-> 0],
      filler3             |-> [i \in 1 .. 3 |-> 0] ]

(* Security Status Message at zero, then each field in turn at the values it is checked at *)
CheckedSecurityStatusMessage ==
    { ZeroSecurityStatusMessage }
        \cup { [ZeroSecurityStatusMessage EXCEPT !.securityCode = one] : one \in Sample(4) }
        \cup { [ZeroSecurityStatusMessage EXCEPT !.suspensionIndicator = one] : one \in Sample(1) }
        \cup { [ZeroSecurityStatusMessage EXCEPT !.filler3 = one] : one \in Sample(3) }

(***************************************************************************)
(* Trade Message: 28 bytes                                                 *)
(***************************************************************************)

TradeMessage ==
    [ securityCode : Sample(4),
      tradeId      : Sample(4),
      price        : Sample(4),
      quantity     : Sample(4),
      trdType      : Sample(2),
      filler2      : Sample(2),
      tradeTime    : Sample(8) ]

EncodeTradeMessage(message) ==
    message.securityCode
        \o message.tradeId
        \o message.price
        \o message.quantity
        \o message.trdType
        \o message.filler2
        \o message.tradeTime

DecodeTradeMessage(bytes) ==
    LET securityCode == ReadBytes(bytes, 4) IN IF ~securityCode.ok THEN Fail ELSE
    LET tradeId == ReadBytes(securityCode.rest, 4) IN IF ~tradeId.ok THEN Fail ELSE
    LET price == ReadBytes(tradeId.rest, 4) IN IF ~price.ok THEN Fail ELSE
    LET quantity == ReadBytes(price.rest, 4) IN IF ~quantity.ok THEN Fail ELSE
    LET trdType == ReadBytes(quantity.rest, 2) IN IF ~trdType.ok THEN Fail ELSE
    LET filler2 == ReadBytes(trdType.rest, 2) IN IF ~filler2.ok THEN Fail ELSE
    LET tradeTime == ReadBytes(filler2.rest, 8) IN IF ~tradeTime.ok THEN Fail ELSE
    Ok([ securityCode |-> securityCode.value,
         tradeId      |-> tradeId.value,
         price        |-> price.value,
         quantity     |-> quantity.value,
         trdType      |-> trdType.value,
         filler2      |-> filler2.value,
         tradeTime    |-> tradeTime.value ], tradeTime.rest)

ZeroTradeMessage ==
    [ securityCode |-> [i \in 1 .. 4 |-> 0],
      tradeId      |-> [i \in 1 .. 4 |-> 0],
      price        |-> [i \in 1 .. 4 |-> 0],
      quantity     |-> [i \in 1 .. 4 |-> 0],
      trdType      |-> [i \in 1 .. 2 |-> 0],
      filler2      |-> [i \in 1 .. 2 |-> 0],
      tradeTime    |-> [i \in 1 .. 8 |-> 0] ]

(* Trade Message at zero, then each field in turn at the values it is checked at *)
CheckedTradeMessage ==
    { ZeroTradeMessage }
        \cup { [ZeroTradeMessage EXCEPT !.securityCode = one] : one \in Sample(4) }
        \cup { [ZeroTradeMessage EXCEPT !.tradeId = one] : one \in Sample(4) }
        \cup { [ZeroTradeMessage EXCEPT !.price = one] : one \in Sample(4) }
        \cup { [ZeroTradeMessage EXCEPT !.quantity = one] : one \in Sample(4) }
        \cup { [ZeroTradeMessage EXCEPT !.trdType = one] : one \in Sample(2) }
        \cup { [ZeroTradeMessage EXCEPT !.filler2 = one] : one \in Sample(2) }
        \cup { [ZeroTradeMessage EXCEPT !.tradeTime = one] : one \in Sample(8) }

(***************************************************************************)
(* Trade Cancel Message: 8 bytes                                           *)
(***************************************************************************)

TradeCancelMessage ==
    [ securityCode : Sample(4),
      tradeId      : Sample(4) ]

EncodeTradeCancelMessage(message) ==
    message.securityCode
        \o message.tradeId

DecodeTradeCancelMessage(bytes) ==
    LET securityCode == ReadBytes(bytes, 4) IN IF ~securityCode.ok THEN Fail ELSE
    LET tradeId == ReadBytes(securityCode.rest, 4) IN IF ~tradeId.ok THEN Fail ELSE
    Ok([ securityCode |-> securityCode.value,
         tradeId      |-> tradeId.value ], tradeId.rest)

ZeroTradeCancelMessage ==
    [ securityCode |-> [i \in 1 .. 4 |-> 0],
      tradeId      |-> [i \in 1 .. 4 |-> 0] ]

(* Trade Cancel Message at zero, then each field in turn at the values it is checked at *)
CheckedTradeCancelMessage ==
    { ZeroTradeCancelMessage }
        \cup { [ZeroTradeCancelMessage EXCEPT !.securityCode = one] : one \in Sample(4) }
        \cup { [ZeroTradeCancelMessage EXCEPT !.tradeId = one] : one \in Sample(4) }

(***************************************************************************)
(* Vcm Trigger Message: 32 bytes                                           *)
(***************************************************************************)

VcmTriggerMessage ==
    [ securityCode        : Sample(4),
      coolingOffStartTime : Sample(8),
      coolingOffEndTime   : Sample(8),
      vcmReferencePrice   : Sample(4),
      vcmLowerPrice       : Sample(4),
      vcmUpperPrice       : Sample(4) ]

EncodeVcmTriggerMessage(message) ==
    message.securityCode
        \o message.coolingOffStartTime
        \o message.coolingOffEndTime
        \o message.vcmReferencePrice
        \o message.vcmLowerPrice
        \o message.vcmUpperPrice

DecodeVcmTriggerMessage(bytes) ==
    LET securityCode == ReadBytes(bytes, 4) IN IF ~securityCode.ok THEN Fail ELSE
    LET coolingOffStartTime == ReadBytes(securityCode.rest, 8) IN IF ~coolingOffStartTime.ok THEN Fail ELSE
    LET coolingOffEndTime == ReadBytes(coolingOffStartTime.rest, 8) IN IF ~coolingOffEndTime.ok THEN Fail ELSE
    LET vcmReferencePrice == ReadBytes(coolingOffEndTime.rest, 4) IN IF ~vcmReferencePrice.ok THEN Fail ELSE
    LET vcmLowerPrice == ReadBytes(vcmReferencePrice.rest, 4) IN IF ~vcmLowerPrice.ok THEN Fail ELSE
    LET vcmUpperPrice == ReadBytes(vcmLowerPrice.rest, 4) IN IF ~vcmUpperPrice.ok THEN Fail ELSE
    Ok([ securityCode        |-> securityCode.value,
         coolingOffStartTime |-> coolingOffStartTime.value,
         coolingOffEndTime   |-> coolingOffEndTime.value,
         vcmReferencePrice   |-> vcmReferencePrice.value,
         vcmLowerPrice       |-> vcmLowerPrice.value,
         vcmUpperPrice       |-> vcmUpperPrice.value ], vcmUpperPrice.rest)

ZeroVcmTriggerMessage ==
    [ securityCode        |-> [i \in 1 .. 4 |-> 0],
      coolingOffStartTime |-> [i \in 1 .. 8 |-> 0],
      coolingOffEndTime   |-> [i \in 1 .. 8 |-> 0],
      vcmReferencePrice   |-> [i \in 1 .. 4 |-> 0],
      vcmLowerPrice       |-> [i \in 1 .. 4 |-> 0],
      vcmUpperPrice       |-> [i \in 1 .. 4 |-> 0] ]

(* Vcm Trigger Message at zero, then each field in turn at the values it is checked at *)
CheckedVcmTriggerMessage ==
    { ZeroVcmTriggerMessage }
        \cup { [ZeroVcmTriggerMessage EXCEPT !.securityCode = one] : one \in Sample(4) }
        \cup { [ZeroVcmTriggerMessage EXCEPT !.coolingOffStartTime = one] : one \in Sample(8) }
        \cup { [ZeroVcmTriggerMessage EXCEPT !.coolingOffEndTime = one] : one \in Sample(8) }
        \cup { [ZeroVcmTriggerMessage EXCEPT !.vcmReferencePrice = one] : one \in Sample(4) }
        \cup { [ZeroVcmTriggerMessage EXCEPT !.vcmLowerPrice = one] : one \in Sample(4) }
        \cup { [ZeroVcmTriggerMessage EXCEPT !.vcmUpperPrice = one] : one \in Sample(4) }

(***************************************************************************)
(* Payload, selected by Msg Type                                           *)
(***************************************************************************)

AddOrderMessageCode == 30  \* 0x1e
SequenceResetMessageCode == 100  \* 0x64
DisasterRecoverySignalMessageCode == 105  \* 0x69
DeleteOrderMessageCode == 32  \* 0x20
IndicativeEquilibriumPriceMessageCode == 41  \* 0x29
ModifyOrderMessageCode == 31  \* 0x1f
OrderImbalanceMessageCode == 56  \* 0x38
MarketDefinitionMessageCode == 10  \* 0x0a
SecurityDefinitionMessageCode == 11  \* 0x0b
LiquidityProviderMessageCode == 13  \* 0x0d
CurrencyRateMessageCode == 14  \* 0x0e
ReferencePriceMessageCode == 43  \* 0x2b
RefreshCompleteMessageCode == 203  \* 0xcb
LogonMessageCode == 101  \* 0x65
LogonResponseMessageCode == 102  \* 0x66
RetransmissionRequestMessageCode == 201  \* 0xc9
RetransmissionResponseMessageCode == 202  \* 0xca
TradingSessionStatusMessageCode == 20  \* 0x14
SecurityStatusMessageCode == 21  \* 0x15
TradeMessageCode == 50  \* 0x32
TradeCancelMessageCode == 51  \* 0x33
VcmTriggerMessageCode == 23  \* 0x17

Payload ==
    [ tag : {AddOrderMessageCode}, body : AddOrderMessage ]
        \cup [ tag : {SequenceResetMessageCode}, body : SequenceResetMessage ]
        \cup [ tag : {DisasterRecoverySignalMessageCode}, body : DisasterRecoverySignalMessage ]
        \cup [ tag : {DeleteOrderMessageCode}, body : DeleteOrderMessage ]
        \cup [ tag : {IndicativeEquilibriumPriceMessageCode}, body : IndicativeEquilibriumPriceMessage ]
        \cup [ tag : {ModifyOrderMessageCode}, body : ModifyOrderMessage ]
        \cup [ tag : {OrderImbalanceMessageCode}, body : OrderImbalanceMessage ]
        \cup [ tag : {MarketDefinitionMessageCode}, body : MarketDefinitionMessage ]
        \cup [ tag : {SecurityDefinitionMessageCode}, body : SecurityDefinitionMessage ]
        \cup [ tag : {LiquidityProviderMessageCode}, body : LiquidityProviderMessage ]
        \cup [ tag : {CurrencyRateMessageCode}, body : CurrencyRateMessage ]
        \cup [ tag : {ReferencePriceMessageCode}, body : ReferencePriceMessage ]
        \cup [ tag : {RefreshCompleteMessageCode}, body : RefreshCompleteMessage ]
        \cup [ tag : {LogonMessageCode}, body : LogonMessage ]
        \cup [ tag : {LogonResponseMessageCode}, body : LogonResponseMessage ]
        \cup [ tag : {RetransmissionRequestMessageCode}, body : RetransmissionRequestMessage ]
        \cup [ tag : {RetransmissionResponseMessageCode}, body : RetransmissionResponseMessage ]
        \cup [ tag : {TradingSessionStatusMessageCode}, body : TradingSessionStatusMessage ]
        \cup [ tag : {SecurityStatusMessageCode}, body : SecurityStatusMessage ]
        \cup [ tag : {TradeMessageCode}, body : TradeMessage ]
        \cup [ tag : {TradeCancelMessageCode}, body : TradeCancelMessage ]
        \cup [ tag : {VcmTriggerMessageCode}, body : VcmTriggerMessage ]

EncodePayload(message) ==
    CASE message.tag = AddOrderMessageCode -> EncodeAddOrderMessage(message.body)
      [] message.tag = SequenceResetMessageCode -> EncodeSequenceResetMessage(message.body)
      [] message.tag = DisasterRecoverySignalMessageCode -> EncodeDisasterRecoverySignalMessage(message.body)
      [] message.tag = DeleteOrderMessageCode -> EncodeDeleteOrderMessage(message.body)
      [] message.tag = IndicativeEquilibriumPriceMessageCode -> EncodeIndicativeEquilibriumPriceMessage(message.body)
      [] message.tag = ModifyOrderMessageCode -> EncodeModifyOrderMessage(message.body)
      [] message.tag = OrderImbalanceMessageCode -> EncodeOrderImbalanceMessage(message.body)
      [] message.tag = MarketDefinitionMessageCode -> EncodeMarketDefinitionMessage(message.body)
      [] message.tag = SecurityDefinitionMessageCode -> EncodeSecurityDefinitionMessage(message.body)
      [] message.tag = LiquidityProviderMessageCode -> EncodeLiquidityProviderMessage(message.body)
      [] message.tag = CurrencyRateMessageCode -> EncodeCurrencyRateMessage(message.body)
      [] message.tag = ReferencePriceMessageCode -> EncodeReferencePriceMessage(message.body)
      [] message.tag = RefreshCompleteMessageCode -> EncodeRefreshCompleteMessage(message.body)
      [] message.tag = LogonMessageCode -> EncodeLogonMessage(message.body)
      [] message.tag = LogonResponseMessageCode -> EncodeLogonResponseMessage(message.body)
      [] message.tag = RetransmissionRequestMessageCode -> EncodeRetransmissionRequestMessage(message.body)
      [] message.tag = RetransmissionResponseMessageCode -> EncodeRetransmissionResponseMessage(message.body)
      [] message.tag = TradingSessionStatusMessageCode -> EncodeTradingSessionStatusMessage(message.body)
      [] message.tag = SecurityStatusMessageCode -> EncodeSecurityStatusMessage(message.body)
      [] message.tag = TradeMessageCode -> EncodeTradeMessage(message.body)
      [] message.tag = TradeCancelMessageCode -> EncodeTradeCancelMessage(message.body)
      [] message.tag = VcmTriggerMessageCode -> EncodeVcmTriggerMessage(message.body)

DecodePayload(tag, bytes) ==
    LET read ==
            CASE tag = AddOrderMessageCode -> DecodeAddOrderMessage(bytes)
              [] tag = SequenceResetMessageCode -> DecodeSequenceResetMessage(bytes)
              [] tag = DisasterRecoverySignalMessageCode -> DecodeDisasterRecoverySignalMessage(bytes)
              [] tag = DeleteOrderMessageCode -> DecodeDeleteOrderMessage(bytes)
              [] tag = IndicativeEquilibriumPriceMessageCode -> DecodeIndicativeEquilibriumPriceMessage(bytes)
              [] tag = ModifyOrderMessageCode -> DecodeModifyOrderMessage(bytes)
              [] tag = OrderImbalanceMessageCode -> DecodeOrderImbalanceMessage(bytes)
              [] tag = MarketDefinitionMessageCode -> DecodeMarketDefinitionMessage(bytes)
              [] tag = SecurityDefinitionMessageCode -> DecodeSecurityDefinitionMessage(bytes)
              [] tag = LiquidityProviderMessageCode -> DecodeLiquidityProviderMessage(bytes)
              [] tag = CurrencyRateMessageCode -> DecodeCurrencyRateMessage(bytes)
              [] tag = ReferencePriceMessageCode -> DecodeReferencePriceMessage(bytes)
              [] tag = RefreshCompleteMessageCode -> DecodeRefreshCompleteMessage(bytes)
              [] tag = LogonMessageCode -> DecodeLogonMessage(bytes)
              [] tag = LogonResponseMessageCode -> DecodeLogonResponseMessage(bytes)
              [] tag = RetransmissionRequestMessageCode -> DecodeRetransmissionRequestMessage(bytes)
              [] tag = RetransmissionResponseMessageCode -> DecodeRetransmissionResponseMessage(bytes)
              [] tag = TradingSessionStatusMessageCode -> DecodeTradingSessionStatusMessage(bytes)
              [] tag = SecurityStatusMessageCode -> DecodeSecurityStatusMessage(bytes)
              [] tag = TradeMessageCode -> DecodeTradeMessage(bytes)
              [] tag = TradeCancelMessageCode -> DecodeTradeCancelMessage(bytes)
              [] tag = VcmTriggerMessageCode -> DecodeVcmTriggerMessage(bytes)
              [] OTHER -> Fail
    IN  IF ~read.ok THEN Fail ELSE Ok([tag |-> tag, body |-> read.value], read.rest)

ZeroPayload == [tag |-> AddOrderMessageCode, body |-> ZeroAddOrderMessage]

(* Each Payload in turn, at the values the message it names is checked at *)
CheckedPayload ==
    { [tag |-> AddOrderMessageCode, body |-> one] : one \in CheckedAddOrderMessage }
        \cup { [tag |-> SequenceResetMessageCode, body |-> one] : one \in CheckedSequenceResetMessage }
        \cup { [tag |-> DisasterRecoverySignalMessageCode, body |-> one] : one \in CheckedDisasterRecoverySignalMessage }
        \cup { [tag |-> DeleteOrderMessageCode, body |-> one] : one \in CheckedDeleteOrderMessage }
        \cup { [tag |-> IndicativeEquilibriumPriceMessageCode, body |-> one] : one \in CheckedIndicativeEquilibriumPriceMessage }
        \cup { [tag |-> ModifyOrderMessageCode, body |-> one] : one \in CheckedModifyOrderMessage }
        \cup { [tag |-> OrderImbalanceMessageCode, body |-> one] : one \in CheckedOrderImbalanceMessage }
        \cup { [tag |-> MarketDefinitionMessageCode, body |-> one] : one \in CheckedMarketDefinitionMessage }
        \cup { [tag |-> SecurityDefinitionMessageCode, body |-> one] : one \in CheckedSecurityDefinitionMessage }
        \cup { [tag |-> LiquidityProviderMessageCode, body |-> one] : one \in CheckedLiquidityProviderMessage }
        \cup { [tag |-> CurrencyRateMessageCode, body |-> one] : one \in CheckedCurrencyRateMessage }
        \cup { [tag |-> ReferencePriceMessageCode, body |-> one] : one \in CheckedReferencePriceMessage }
        \cup { [tag |-> RefreshCompleteMessageCode, body |-> one] : one \in CheckedRefreshCompleteMessage }
        \cup { [tag |-> LogonMessageCode, body |-> one] : one \in CheckedLogonMessage }
        \cup { [tag |-> LogonResponseMessageCode, body |-> one] : one \in CheckedLogonResponseMessage }
        \cup { [tag |-> RetransmissionRequestMessageCode, body |-> one] : one \in CheckedRetransmissionRequestMessage }
        \cup { [tag |-> RetransmissionResponseMessageCode, body |-> one] : one \in CheckedRetransmissionResponseMessage }
        \cup { [tag |-> TradingSessionStatusMessageCode, body |-> one] : one \in CheckedTradingSessionStatusMessage }
        \cup { [tag |-> SecurityStatusMessageCode, body |-> one] : one \in CheckedSecurityStatusMessage }
        \cup { [tag |-> TradeMessageCode, body |-> one] : one \in CheckedTradeMessage }
        \cup { [tag |-> TradeCancelMessageCode, body |-> one] : one \in CheckedTradeCancelMessage }
        \cup { [tag |-> VcmTriggerMessageCode, body |-> one] : one \in CheckedVcmTriggerMessage }

(***************************************************************************)
(* Message, framed by Msg Size                                             *)
(***************************************************************************)

Message ==
    [ payload : Payload ]

EncodeMessageBody(message) ==
    EncodeUIntLE(message.payload.tag, 2)
        \o EncodePayload(message.payload)

(* Msg Size counts the bytes it frames, so it is written from them *)
EncodeMessage(message) ==
    LET body == EncodeMessageBody(message)
    IN  EncodeUIntLE(Len(body) + 2, 2) \o body

DecodeMessageBody(bytes) ==
    LET msgType == ReadUIntLE(bytes, 2) IN IF ~msgType.ok THEN Fail ELSE
    LET payload == DecodePayload(msgType.value, msgType.rest) IN IF ~payload.ok THEN Fail ELSE
    Ok([ payload |-> payload.value ], payload.rest)

DecodeMessage(bytes) ==
    LET length == ReadUIntLE(bytes, 2) IN IF ~length.ok THEN Fail ELSE
    LET size == length.value - 2 IN
    IF size < 0 \/ Len(length.rest) < size THEN Fail ELSE
    LET framed == SubSeq(length.rest, 1, size)
        beyond == SubSeq(length.rest, size + 1, Len(length.rest))
        body   == DecodeMessageBody(framed)
    IN  IF ~body.ok \/ body.rest # << >> THEN Fail ELSE
    Ok(body.value, beyond)

ZeroMessage ==
    [ payload |-> ZeroPayload ]

(* Message at zero, then each field in turn at the values it is checked at *)
CheckedMessage ==
    { ZeroMessage }
        \cup { [ZeroMessage EXCEPT !.payload = one] : one \in CheckedPayload }

(* A run of Message, written one after another *)
RECURSIVE EncodeMessageList(_)
EncodeMessageList(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeMessage(Head(messages)) \o EncodeMessageList(Tail(messages))

(* As many Message as the field that counts them says *)
RECURSIVE ReadMessageList(_, _)
ReadMessageList(bytes, count) ==
    IF count = 0
    THEN Ok(<< >>, bytes)
    ELSE LET one == DecodeMessage(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadMessageList(one.rest, count - 1)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Message of each kind, for the lists that carry them *)
OneMessage ==
    { [ZeroMessage EXCEPT !.payload = [tag |-> AddOrderMessageCode, body |-> ZeroAddOrderMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> SequenceResetMessageCode, body |-> ZeroSequenceResetMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> DisasterRecoverySignalMessageCode, body |-> ZeroDisasterRecoverySignalMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> DeleteOrderMessageCode, body |-> ZeroDeleteOrderMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> IndicativeEquilibriumPriceMessageCode, body |-> ZeroIndicativeEquilibriumPriceMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> ModifyOrderMessageCode, body |-> ZeroModifyOrderMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> OrderImbalanceMessageCode, body |-> ZeroOrderImbalanceMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> MarketDefinitionMessageCode, body |-> ZeroMarketDefinitionMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> SecurityDefinitionMessageCode, body |-> ZeroSecurityDefinitionMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> LiquidityProviderMessageCode, body |-> ZeroLiquidityProviderMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> CurrencyRateMessageCode, body |-> ZeroCurrencyRateMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> ReferencePriceMessageCode, body |-> ZeroReferencePriceMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> RefreshCompleteMessageCode, body |-> ZeroRefreshCompleteMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> LogonMessageCode, body |-> ZeroLogonMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> LogonResponseMessageCode, body |-> ZeroLogonResponseMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> RetransmissionRequestMessageCode, body |-> ZeroRetransmissionRequestMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> RetransmissionResponseMessageCode, body |-> ZeroRetransmissionResponseMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> TradingSessionStatusMessageCode, body |-> ZeroTradingSessionStatusMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> SecurityStatusMessageCode, body |-> ZeroSecurityStatusMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> TradeMessageCode, body |-> ZeroTradeMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> TradeCancelMessageCode, body |-> ZeroTradeCancelMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> VcmTriggerMessageCode, body |-> ZeroVcmTriggerMessage]] }

(***************************************************************************)
(* Packet                                                                  *)
(***************************************************************************)

Packet ==
    [ pktSize  : Sample(2),
      filler   : Sample(1),
      seqNum   : Sample(4),
      sendTime : Sample(8),
      message  : SampleLists(OneMessage) ]

EncodePacket(message) ==
    message.pktSize
        \o EncodeUIntBE(Len(message.message), 1)
        \o message.filler
        \o message.seqNum
        \o message.sendTime
        \o EncodeMessageList(message.message)

DecodePacket(bytes) ==
    LET pktSize == ReadBytes(bytes, 2) IN IF ~pktSize.ok THEN Fail ELSE
    LET msgCount == ReadUIntBE(pktSize.rest, 1) IN IF ~msgCount.ok THEN Fail ELSE
    LET filler == ReadBytes(msgCount.rest, 1) IN IF ~filler.ok THEN Fail ELSE
    LET seqNum == ReadBytes(filler.rest, 4) IN IF ~seqNum.ok THEN Fail ELSE
    LET sendTime == ReadBytes(seqNum.rest, 8) IN IF ~sendTime.ok THEN Fail ELSE
    LET message == ReadMessageList(sendTime.rest, msgCount.value) IN IF ~message.ok THEN Fail ELSE
    Ok([ pktSize  |-> pktSize.value,
         filler   |-> filler.value,
         seqNum   |-> seqNum.value,
         sendTime |-> sendTime.value,
         message  |-> message.value ], message.rest)

ZeroPacket ==
    [ pktSize  |-> [i \in 1 .. 2 |-> 0],
      filler   |-> [i \in 1 .. 1 |-> 0],
      seqNum   |-> [i \in 1 .. 4 |-> 0],
      sendTime |-> [i \in 1 .. 8 |-> 0],
      message  |-> << >> ]

(* Packet at zero, then each field in turn at the values it is checked at *)
CheckedPacket ==
    { ZeroPacket }
        \cup { [ZeroPacket EXCEPT !.pktSize = one] : one \in Sample(2) }
        \cup { [ZeroPacket EXCEPT !.filler = one] : one \in Sample(1) }
        \cup { [ZeroPacket EXCEPT !.seqNum = one] : one \in Sample(4) }
        \cup { [ZeroPacket EXCEPT !.sendTime = one] : one \in Sample(8) }
        \cup { [ZeroPacket EXCEPT !.message = one] : one \in SampleLists(OneMessage) }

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

(* Every Add Order Message decodes back to what was encoded, and leaves nothing over *)
RoundTripAddOrderMessage ==
    \A message \in CheckedAddOrderMessage :
        LET read == DecodeAddOrderMessage(EncodeAddOrderMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Sequence Reset Message decodes back to what was encoded, and leaves nothing over *)
RoundTripSequenceResetMessage ==
    \A message \in CheckedSequenceResetMessage :
        LET read == DecodeSequenceResetMessage(EncodeSequenceResetMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Disaster Recovery Signal Message decodes back to what was encoded, and leaves nothing over *)
RoundTripDisasterRecoverySignalMessage ==
    \A message \in CheckedDisasterRecoverySignalMessage :
        LET read == DecodeDisasterRecoverySignalMessage(EncodeDisasterRecoverySignalMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Delete Order Message decodes back to what was encoded, and leaves nothing over *)
RoundTripDeleteOrderMessage ==
    \A message \in CheckedDeleteOrderMessage :
        LET read == DecodeDeleteOrderMessage(EncodeDeleteOrderMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Indicative Equilibrium Price Message decodes back to what was encoded, and leaves nothing over *)
RoundTripIndicativeEquilibriumPriceMessage ==
    \A message \in CheckedIndicativeEquilibriumPriceMessage :
        LET read == DecodeIndicativeEquilibriumPriceMessage(EncodeIndicativeEquilibriumPriceMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Modify Order Message decodes back to what was encoded, and leaves nothing over *)
RoundTripModifyOrderMessage ==
    \A message \in CheckedModifyOrderMessage :
        LET read == DecodeModifyOrderMessage(EncodeModifyOrderMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Order Imbalance Message decodes back to what was encoded, and leaves nothing over *)
RoundTripOrderImbalanceMessage ==
    \A message \in CheckedOrderImbalanceMessage :
        LET read == DecodeOrderImbalanceMessage(EncodeOrderImbalanceMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Market Definition Message decodes back to what was encoded, and leaves nothing over *)
RoundTripMarketDefinitionMessage ==
    \A message \in CheckedMarketDefinitionMessage :
        LET read == DecodeMarketDefinitionMessage(EncodeMarketDefinitionMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Face Value Composite decodes back to what was encoded, and leaves nothing over *)
RoundTripFaceValueComposite ==
    \A message \in CheckedFaceValueComposite :
        LET read == DecodeFaceValueComposite(EncodeFaceValueComposite(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Call Price Composite decodes back to what was encoded, and leaves nothing over *)
RoundTripCallPriceComposite ==
    \A message \in CheckedCallPriceComposite :
        LET read == DecodeCallPriceComposite(EncodeCallPriceComposite(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Entitlement Composite decodes back to what was encoded, and leaves nothing over *)
RoundTripEntitlementComposite ==
    \A message \in CheckedEntitlementComposite :
        LET read == DecodeEntitlementComposite(EncodeEntitlementComposite(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Underlying Security decodes back to what was encoded, and leaves nothing over *)
RoundTripUnderlyingSecurity ==
    \A message \in CheckedUnderlyingSecurity :
        LET read == DecodeUnderlyingSecurity(EncodeUnderlyingSecurity(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Security Definition Message decodes back to what was encoded, and leaves nothing over *)
RoundTripSecurityDefinitionMessage ==
    \A message \in CheckedSecurityDefinitionMessage :
        LET read == DecodeSecurityDefinitionMessage(EncodeSecurityDefinitionMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Liquidity Provider decodes back to what was encoded, and leaves nothing over *)
RoundTripLiquidityProvider ==
    \A message \in CheckedLiquidityProvider :
        LET read == DecodeLiquidityProvider(EncodeLiquidityProvider(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Liquidity Provider Message decodes back to what was encoded, and leaves nothing over *)
RoundTripLiquidityProviderMessage ==
    \A message \in CheckedLiquidityProviderMessage :
        LET read == DecodeLiquidityProviderMessage(EncodeLiquidityProviderMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Currency Rate Message decodes back to what was encoded, and leaves nothing over *)
RoundTripCurrencyRateMessage ==
    \A message \in CheckedCurrencyRateMessage :
        LET read == DecodeCurrencyRateMessage(EncodeCurrencyRateMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Reference Price Message decodes back to what was encoded, and leaves nothing over *)
RoundTripReferencePriceMessage ==
    \A message \in CheckedReferencePriceMessage :
        LET read == DecodeReferencePriceMessage(EncodeReferencePriceMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Refresh Complete Message decodes back to what was encoded, and leaves nothing over *)
RoundTripRefreshCompleteMessage ==
    \A message \in CheckedRefreshCompleteMessage :
        LET read == DecodeRefreshCompleteMessage(EncodeRefreshCompleteMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Logon Message decodes back to what was encoded, and leaves nothing over *)
RoundTripLogonMessage ==
    \A message \in CheckedLogonMessage :
        LET read == DecodeLogonMessage(EncodeLogonMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Logon Response Message decodes back to what was encoded, and leaves nothing over *)
RoundTripLogonResponseMessage ==
    \A message \in CheckedLogonResponseMessage :
        LET read == DecodeLogonResponseMessage(EncodeLogonResponseMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Retransmission Request Message decodes back to what was encoded, and leaves nothing over *)
RoundTripRetransmissionRequestMessage ==
    \A message \in CheckedRetransmissionRequestMessage :
        LET read == DecodeRetransmissionRequestMessage(EncodeRetransmissionRequestMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Retransmission Response Message decodes back to what was encoded, and leaves nothing over *)
RoundTripRetransmissionResponseMessage ==
    \A message \in CheckedRetransmissionResponseMessage :
        LET read == DecodeRetransmissionResponseMessage(EncodeRetransmissionResponseMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Trading Session Status Message decodes back to what was encoded, and leaves nothing over *)
RoundTripTradingSessionStatusMessage ==
    \A message \in CheckedTradingSessionStatusMessage :
        LET read == DecodeTradingSessionStatusMessage(EncodeTradingSessionStatusMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Security Status Message decodes back to what was encoded, and leaves nothing over *)
RoundTripSecurityStatusMessage ==
    \A message \in CheckedSecurityStatusMessage :
        LET read == DecodeSecurityStatusMessage(EncodeSecurityStatusMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Trade Message decodes back to what was encoded, and leaves nothing over *)
RoundTripTradeMessage ==
    \A message \in CheckedTradeMessage :
        LET read == DecodeTradeMessage(EncodeTradeMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Trade Cancel Message decodes back to what was encoded, and leaves nothing over *)
RoundTripTradeCancelMessage ==
    \A message \in CheckedTradeCancelMessage :
        LET read == DecodeTradeCancelMessage(EncodeTradeCancelMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Vcm Trigger Message decodes back to what was encoded, and leaves nothing over *)
RoundTripVcmTriggerMessage ==
    \A message \in CheckedVcmTriggerMessage :
        LET read == DecodeVcmTriggerMessage(EncodeVcmTriggerMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Message decodes back to what was encoded, and leaves nothing over *)
RoundTripMessage ==
    \A message \in CheckedMessage :
        LET read == DecodeMessage(EncodeMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Packet decodes back to what was encoded, and leaves nothing over *)
RoundTripPacket ==
    \A message \in CheckedPacket :
        LET read == DecodePacket(EncodePacket(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* A Payload is selected by the Msg Type it is written under *)
SelectsPayload ==
    \A message \in CheckedPayload :
        LET sent == EncodePayload(message)
            read == DecodePayload(message.tag, sent)
        IN  read.ok /\ read.value.tag = message.tag

(* Msg Size is written from the bytes it frames *)
FramesMessage ==
    \A message \in CheckedMessage :
        LET bytes == EncodeMessage(message)
        IN  DecodeUIntLE(SubSeq(bytes, 1, 2)) = Len(bytes) - 0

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

(* The same bytes, each holding which 256 its position is in *)
Paged(first, width) == [index \in 1 .. width |-> (first + index - 2) \div 256]

(* Add Order Message laid out: what each field holds, and the bytes the model sends it as *)
LaidAddOrderMessage ==
    << [ value |-> [ securityCode      |-> Placed(1, 4),
                     orderId           |-> Placed(5, 8),
                     price             |-> Placed(13, 4),
                     quantity          |-> Placed(17, 4),
                     side              |-> Placed(21, 2),
                     orderType         |-> Placed(23, 1),
                     filler1           |-> Placed(24, 1),
                     orderBookPosition |-> Placed(25, 4) ],
         sent  |-> Placed(1, 28) ] >>

(* Add Order Message writes every byte where the model places it, and reads it from there *)
LayoutAddOrderMessage ==
    \A at \in DOMAIN LaidAddOrderMessage :
        LET laid == LaidAddOrderMessage[at]
            read == DecodeAddOrderMessage(laid.sent)
        IN  /\ EncodeAddOrderMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Sequence Reset Message laid out: what each field holds, and the bytes the model sends it as *)
LaidSequenceResetMessage ==
    << [ value |-> [ newSeqNo |-> Placed(1, 4) ],
         sent  |-> Placed(1, 4) ] >>

(* Sequence Reset Message writes every byte where the model places it, and reads it from there *)
LayoutSequenceResetMessage ==
    \A at \in DOMAIN LaidSequenceResetMessage :
        LET laid == LaidSequenceResetMessage[at]
            read == DecodeSequenceResetMessage(laid.sent)
        IN  /\ EncodeSequenceResetMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Disaster Recovery Signal Message laid out: what each field holds, and the bytes the model sends it as *)
LaidDisasterRecoverySignalMessage ==
    << [ value |-> [ drStatus |-> Placed(1, 4) ],
         sent  |-> Placed(1, 4) ] >>

(* Disaster Recovery Signal Message writes every byte where the model places it, and reads it from there *)
LayoutDisasterRecoverySignalMessage ==
    \A at \in DOMAIN LaidDisasterRecoverySignalMessage :
        LET laid == LaidDisasterRecoverySignalMessage[at]
            read == DecodeDisasterRecoverySignalMessage(laid.sent)
        IN  /\ EncodeDisasterRecoverySignalMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Delete Order Message laid out: what each field holds, and the bytes the model sends it as *)
LaidDeleteOrderMessage ==
    << [ value |-> [ securityCode |-> Placed(1, 4),
                     orderId      |-> Placed(5, 8),
                     side         |-> Placed(13, 2),
                     filler2      |-> Placed(15, 2) ],
         sent  |-> Placed(1, 16) ] >>

(* Delete Order Message writes every byte where the model places it, and reads it from there *)
LayoutDeleteOrderMessage ==
    \A at \in DOMAIN LaidDeleteOrderMessage :
        LET laid == LaidDeleteOrderMessage[at]
            read == DecodeDeleteOrderMessage(laid.sent)
        IN  /\ EncodeDeleteOrderMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Indicative Equilibrium Price Message laid out: what each field holds, and the bytes the model sends it as *)
LaidIndicativeEquilibriumPriceMessage ==
    << [ value |-> [ securityCode      |-> Placed(1, 4),
                     price             |-> Placed(5, 4),
                     aggregateQuantity |-> Placed(9, 8) ],
         sent  |-> Placed(1, 16) ] >>

(* Indicative Equilibrium Price Message writes every byte where the model places it, and reads it from there *)
LayoutIndicativeEquilibriumPriceMessage ==
    \A at \in DOMAIN LaidIndicativeEquilibriumPriceMessage :
        LET laid == LaidIndicativeEquilibriumPriceMessage[at]
            read == DecodeIndicativeEquilibriumPriceMessage(laid.sent)
        IN  /\ EncodeIndicativeEquilibriumPriceMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Modify Order Message laid out: what each field holds, and the bytes the model sends it as *)
LaidModifyOrderMessage ==
    << [ value |-> [ securityCode      |-> Placed(1, 4),
                     orderId           |-> Placed(5, 8),
                     quantity          |-> Placed(13, 4),
                     side              |-> Placed(17, 2),
                     filler2           |-> Placed(19, 2),
                     orderBookPosition |-> Placed(21, 4) ],
         sent  |-> Placed(1, 24) ] >>

(* Modify Order Message writes every byte where the model places it, and reads it from there *)
LayoutModifyOrderMessage ==
    \A at \in DOMAIN LaidModifyOrderMessage :
        LET laid == LaidModifyOrderMessage[at]
            read == DecodeModifyOrderMessage(laid.sent)
        IN  /\ EncodeModifyOrderMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Order Imbalance Message laid out: what each field holds, and the bytes the model sends it as *)
LaidOrderImbalanceMessage ==
    << [ value |-> [ securityCode            |-> Placed(1, 4),
                     orderImbalanceDirection |-> Placed(5, 1),
                     filler1                 |-> Placed(6, 1),
                     orderImbalanceQuantity  |-> Placed(7, 8),
                     filler2                 |-> Placed(15, 2) ],
         sent  |-> Placed(1, 16) ] >>

(* Order Imbalance Message writes every byte where the model places it, and reads it from there *)
LayoutOrderImbalanceMessage ==
    \A at \in DOMAIN LaidOrderImbalanceMessage :
        LET laid == LaidOrderImbalanceMessage[at]
            read == DecodeOrderImbalanceMessage(laid.sent)
        IN  /\ EncodeOrderImbalanceMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Market Definition Message laid out: what each field holds, and the bytes the model sends it as *)
LaidMarketDefinitionMessage ==
    << [ value |-> [ marketCode         |-> Placed(1, 4),
                     marketName         |-> Placed(5, 25),
                     currencyCode       |-> Placed(30, 3),
                     numberOfSecurities |-> Placed(33, 4) ],
         sent  |-> Placed(1, 36) ] >>

(* Market Definition Message writes every byte where the model places it, and reads it from there *)
LayoutMarketDefinitionMessage ==
    \A at \in DOMAIN LaidMarketDefinitionMessage :
        LET laid == LaidMarketDefinitionMessage[at]
            read == DecodeMarketDefinitionMessage(laid.sent)
        IN  /\ EncodeMarketDefinitionMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Face Value Composite laid out: what each field holds, and the bytes the model sends it as *)
LaidFaceValueComposite ==
    << [ value |-> [ faceValue           |-> Placed(1, 8),
                     decimalsInFaceValue |-> Placed(9, 1) ],
         sent  |-> Placed(1, 9) ] >>

(* Face Value Composite writes every byte where the model places it, and reads it from there *)
LayoutFaceValueComposite ==
    \A at \in DOMAIN LaidFaceValueComposite :
        LET laid == LaidFaceValueComposite[at]
            read == DecodeFaceValueComposite(laid.sent)
        IN  /\ EncodeFaceValueComposite(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Call Price Composite laid out: what each field holds, and the bytes the model sends it as *)
LaidCallPriceComposite ==
    << [ value |-> [ callPrice           |-> Placed(1, 4),
                     decimalsInCallPrice |-> Placed(5, 1) ],
         sent  |-> Placed(1, 5) ] >>

(* Call Price Composite writes every byte where the model places it, and reads it from there *)
LayoutCallPriceComposite ==
    \A at \in DOMAIN LaidCallPriceComposite :
        LET laid == LaidCallPriceComposite[at]
            read == DecodeCallPriceComposite(laid.sent)
        IN  /\ EncodeCallPriceComposite(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Entitlement Composite laid out: what each field holds, and the bytes the model sends it as *)
LaidEntitlementComposite ==
    << [ value |-> [ entitlement           |-> Placed(1, 4),
                     decimalsInEntitlement |-> Placed(5, 1) ],
         sent  |-> Placed(1, 5) ] >>

(* Entitlement Composite writes every byte where the model places it, and reads it from there *)
LayoutEntitlementComposite ==
    \A at \in DOMAIN LaidEntitlementComposite :
        LET laid == LaidEntitlementComposite[at]
            read == DecodeEntitlementComposite(laid.sent)
        IN  /\ EncodeEntitlementComposite(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Underlying Security laid out: what each field holds, and the bytes the model sends it as *)
LaidUnderlyingSecurity ==
    << [ value |-> [ underlyingSecurityCode |-> Placed(1, 4),
                     filler4                |-> Placed(5, 4) ],
         sent  |-> Placed(1, 8) ] >>

(* Underlying Security writes every byte where the model places it, and reads it from there *)
LayoutUnderlyingSecurity ==
    \A at \in DOMAIN LaidUnderlyingSecurity :
        LET laid == LaidUnderlyingSecurity[at]
            read == DecodeUnderlyingSecurity(laid.sent)
        IN  /\ EncodeUnderlyingSecurity(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Security Definition Message laid out: what each field holds, and the bytes the model sends it as *)
LaidSecurityDefinitionMessage ==
    LET first ==
            [ securityCode             |-> Placed(1, 4),
              marketCode               |-> Placed(5, 4),
              isinCode                 |-> Placed(9, 12),
              instrumentType           |-> Placed(21, 4),
              productType              |-> Placed(25, 1),
              filler1                  |-> Placed(26, 1),
              spreadTableCode          |-> Placed(27, 2),
              securityShortName        |-> Placed(29, 40),
              currencyCode             |-> Placed(69, 3),
              securityNameGccs         |-> Placed(72, 60),
              securityNameGb           |-> Placed(132, 60),
              lotSize                  |-> Placed(192, 4),
              filler4                  |-> Placed(196, 4),
              previousClosingPrice     |-> Placed(200, 4),
              vcmFlag                  |-> Placed(204, 1),
              shortSellFlag            |-> Placed(205, 1),
              casFlag                  |-> Placed(206, 1),
              ccassFlag                |-> Placed(207, 1),
              dummySecurityFlag        |-> Placed(208, 1),
              secondFiller1            |-> Placed(209, 1),
              stampDutyFlag            |-> Placed(210, 1),
              thirdFiller1             |-> Placed(211, 1),
              listingDate              |-> Placed(212, 4),
              delistingDate            |-> Placed(216, 4),
              freeText                 |-> Placed(220, 38),
              filler62                 |-> Placed(258, 62),
              posFlag                  |-> Placed(320, 1),
              posUpperLimit            |-> Placed(321, 4),
              posLowerLimit            |-> Placed(325, 4),
              domainStmtSecurityCode   |-> Placed(329, 4),
              filler37                 |-> Placed(333, 37),
              efnFlag                  |-> Placed(370, 1),
              accruedInterest          |-> Placed(371, 4),
              couponRate               |-> Placed(375, 4),
              fourthFiller1            |-> Placed(379, 1),
              faceValueComposite       |-> LaidFaceValueComposite[1].value,
              faceValueCurrency        |-> Placed(389, 3),
              bondMaturityDate         |-> Placed(392, 4),
              investorType             |-> Placed(396, 1),
              filler44                 |-> Placed(397, 44),
              conversionRatio          |-> Placed(441, 4),
              strikePrice1             |-> Placed(445, 4),
              strikePrice2             |-> Placed(449, 4),
              warrantMaturityDate      |-> Placed(453, 4),
              callPutFlag              |-> Placed(457, 1),
              style                    |-> Placed(458, 1),
              filler2                  |-> Placed(459, 2),
              warrantType              |-> Placed(461, 1),
              callPriceComposite       |-> LaidCallPriceComposite[1].value,
              entitlementComposite     |-> LaidEntitlementComposite[1].value,
              noWarrantsPerEntitlement |-> Placed(472, 4),
              filler63                 |-> Placed(476, 63),
              underlyingSecurity       |-> <<LaidUnderlyingSecurity[1].value, LaidUnderlyingSecurity[1].value>> ]
    IN
    << [ value |-> first,
         sent  |-> Placed(1, 379) \o LaidFaceValueComposite[1].sent \o Placed(389, 73) \o LaidCallPriceComposite[1].sent \o LaidEntitlementComposite[1].sent \o Placed(472, 67) \o <<2, 0>> \o LaidUnderlyingSecurity[1].sent \o LaidUnderlyingSecurity[1].sent ],
       [ value |-> [first EXCEPT !.securityCode = Paged(1, 4), !.marketCode = Paged(5, 4), !.isinCode = Paged(9, 12), !.instrumentType = Paged(21, 4), !.productType = Paged(25, 1), !.filler1 = Paged(26, 1), !.spreadTableCode = Paged(27, 2), !.securityShortName = Paged(29, 40), !.currencyCode = Paged(69, 3), !.securityNameGccs = Paged(72, 60), !.securityNameGb = Paged(132, 60), !.lotSize = Paged(192, 4), !.filler4 = Paged(196, 4), !.previousClosingPrice = Paged(200, 4), !.vcmFlag = Paged(204, 1), !.shortSellFlag = Paged(205, 1), !.casFlag = Paged(206, 1), !.ccassFlag = Paged(207, 1), !.dummySecurityFlag = Paged(208, 1), !.secondFiller1 = Paged(209, 1), !.stampDutyFlag = Paged(210, 1), !.thirdFiller1 = Paged(211, 1), !.listingDate = Paged(212, 4), !.delistingDate = Paged(216, 4), !.freeText = Paged(220, 38), !.filler62 = Paged(258, 62), !.posFlag = Paged(320, 1), !.posUpperLimit = Paged(321, 4), !.posLowerLimit = Paged(325, 4), !.domainStmtSecurityCode = Paged(329, 4), !.filler37 = Paged(333, 37), !.efnFlag = Paged(370, 1), !.accruedInterest = Paged(371, 4), !.couponRate = Paged(375, 4), !.fourthFiller1 = Paged(379, 1), !.faceValueCurrency = Paged(389, 3), !.bondMaturityDate = Paged(392, 4), !.investorType = Paged(396, 1), !.filler44 = Paged(397, 44), !.conversionRatio = Paged(441, 4), !.strikePrice1 = Paged(445, 4), !.strikePrice2 = Paged(449, 4), !.warrantMaturityDate = Paged(453, 4), !.callPutFlag = Paged(457, 1), !.style = Paged(458, 1), !.filler2 = Paged(459, 2), !.warrantType = Paged(461, 1), !.noWarrantsPerEntitlement = Paged(472, 4), !.filler63 = Paged(476, 63)],
         sent  |-> Paged(1, 379) \o LaidFaceValueComposite[1].sent \o Paged(389, 73) \o LaidCallPriceComposite[1].sent \o LaidEntitlementComposite[1].sent \o Paged(472, 67) \o <<2, 0>> \o LaidUnderlyingSecurity[1].sent \o LaidUnderlyingSecurity[1].sent ] >>

(* Security Definition Message writes every byte where the model places it, and reads it from there *)
LayoutSecurityDefinitionMessage ==
    \A at \in DOMAIN LaidSecurityDefinitionMessage :
        LET laid == LaidSecurityDefinitionMessage[at]
            read == DecodeSecurityDefinitionMessage(laid.sent)
        IN  /\ EncodeSecurityDefinitionMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Liquidity Provider laid out: what each field holds, and the bytes the model sends it as *)
LaidLiquidityProvider ==
    << [ value |-> [ lpBrokerNumber |-> Placed(1, 2) ],
         sent  |-> Placed(1, 2) ] >>

(* Liquidity Provider writes every byte where the model places it, and reads it from there *)
LayoutLiquidityProvider ==
    \A at \in DOMAIN LaidLiquidityProvider :
        LET laid == LaidLiquidityProvider[at]
            read == DecodeLiquidityProvider(laid.sent)
        IN  /\ EncodeLiquidityProvider(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Liquidity Provider Message laid out: what each field holds, and the bytes the model sends it as *)
LaidLiquidityProviderMessage ==
    << [ value |-> [ securityCode      |-> Placed(1, 4),
                     liquidityProvider |-> <<LaidLiquidityProvider[1].value, LaidLiquidityProvider[1].value>> ],
         sent  |-> Placed(1, 4) \o <<2, 0>> \o LaidLiquidityProvider[1].sent \o LaidLiquidityProvider[1].sent ] >>

(* Liquidity Provider Message writes every byte where the model places it, and reads it from there *)
LayoutLiquidityProviderMessage ==
    \A at \in DOMAIN LaidLiquidityProviderMessage :
        LET laid == LaidLiquidityProviderMessage[at]
            read == DecodeLiquidityProviderMessage(laid.sent)
        IN  /\ EncodeLiquidityProviderMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Currency Rate Message laid out: what each field holds, and the bytes the model sends it as *)
LaidCurrencyRateMessage ==
    << [ value |-> [ currencyCode   |-> Placed(1, 3),
                     filler1        |-> Placed(4, 1),
                     currencyFactor |-> Placed(5, 2),
                     filler2        |-> Placed(7, 2),
                     currencyRate   |-> Placed(9, 4) ],
         sent  |-> Placed(1, 12) ] >>

(* Currency Rate Message writes every byte where the model places it, and reads it from there *)
LayoutCurrencyRateMessage ==
    \A at \in DOMAIN LaidCurrencyRateMessage :
        LET laid == LaidCurrencyRateMessage[at]
            read == DecodeCurrencyRateMessage(laid.sent)
        IN  /\ EncodeCurrencyRateMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Reference Price Message laid out: what each field holds, and the bytes the model sends it as *)
LaidReferencePriceMessage ==
    << [ value |-> [ securityCode   |-> Placed(1, 4),
                     referencePrice |-> Placed(5, 4),
                     lowerPrice     |-> Placed(9, 4),
                     upperPrice     |-> Placed(13, 4) ],
         sent  |-> Placed(1, 16) ] >>

(* Reference Price Message writes every byte where the model places it, and reads it from there *)
LayoutReferencePriceMessage ==
    \A at \in DOMAIN LaidReferencePriceMessage :
        LET laid == LaidReferencePriceMessage[at]
            read == DecodeReferencePriceMessage(laid.sent)
        IN  /\ EncodeReferencePriceMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Refresh Complete Message laid out: what each field holds, and the bytes the model sends it as *)
LaidRefreshCompleteMessage ==
    << [ value |-> [ lastSeqNum |-> Placed(1, 4) ],
         sent  |-> Placed(1, 4) ] >>

(* Refresh Complete Message writes every byte where the model places it, and reads it from there *)
LayoutRefreshCompleteMessage ==
    \A at \in DOMAIN LaidRefreshCompleteMessage :
        LET laid == LaidRefreshCompleteMessage[at]
            read == DecodeRefreshCompleteMessage(laid.sent)
        IN  /\ EncodeRefreshCompleteMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Logon Message laid out: what each field holds, and the bytes the model sends it as *)
LaidLogonMessage ==
    << [ value |-> [ username |-> Placed(1, 12) ],
         sent  |-> Placed(1, 12) ] >>

(* Logon Message writes every byte where the model places it, and reads it from there *)
LayoutLogonMessage ==
    \A at \in DOMAIN LaidLogonMessage :
        LET laid == LaidLogonMessage[at]
            read == DecodeLogonMessage(laid.sent)
        IN  /\ EncodeLogonMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Logon Response Message laid out: what each field holds, and the bytes the model sends it as *)
LaidLogonResponseMessage ==
    << [ value |-> [ sessionStatus |-> Placed(1, 1),
                     filler3       |-> Placed(2, 3) ],
         sent  |-> Placed(1, 4) ] >>

(* Logon Response Message writes every byte where the model places it, and reads it from there *)
LayoutLogonResponseMessage ==
    \A at \in DOMAIN LaidLogonResponseMessage :
        LET laid == LaidLogonResponseMessage[at]
            read == DecodeLogonResponseMessage(laid.sent)
        IN  /\ EncodeLogonResponseMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Retransmission Request Message laid out: what each field holds, and the bytes the model sends it as *)
LaidRetransmissionRequestMessage ==
    << [ value |-> [ channelId   |-> Placed(1, 2),
                     filler2     |-> Placed(3, 2),
                     beginSeqNum |-> Placed(5, 4),
                     endSeqNum   |-> Placed(9, 4) ],
         sent  |-> Placed(1, 12) ] >>

(* Retransmission Request Message writes every byte where the model places it, and reads it from there *)
LayoutRetransmissionRequestMessage ==
    \A at \in DOMAIN LaidRetransmissionRequestMessage :
        LET laid == LaidRetransmissionRequestMessage[at]
            read == DecodeRetransmissionRequestMessage(laid.sent)
        IN  /\ EncodeRetransmissionRequestMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Retransmission Response Message laid out: what each field holds, and the bytes the model sends it as *)
LaidRetransmissionResponseMessage ==
    << [ value |-> [ channelId     |-> Placed(1, 2),
                     retransStatus |-> Placed(3, 1),
                     filler1       |-> Placed(4, 1),
                     beginSeqNum   |-> Placed(5, 4),
                     endSeqNum     |-> Placed(9, 4) ],
         sent  |-> Placed(1, 12) ] >>

(* Retransmission Response Message writes every byte where the model places it, and reads it from there *)
LayoutRetransmissionResponseMessage ==
    \A at \in DOMAIN LaidRetransmissionResponseMessage :
        LET laid == LaidRetransmissionResponseMessage[at]
            read == DecodeRetransmissionResponseMessage(laid.sent)
        IN  /\ EncodeRetransmissionResponseMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Trading Session Status Message laid out: what each field holds, and the bytes the model sends it as *)
LaidTradingSessionStatusMessage ==
    << [ value |-> [ marketCode            |-> Placed(1, 4),
                     filler1               |-> Placed(5, 1),
                     tradingSessionSubId   |-> Placed(6, 1),
                     tradingSesStatus      |-> Placed(7, 1),
                     tradingSesControlFlag |-> Placed(8, 1),
                     filler4               |-> Placed(9, 4),
                     startDateTime         |-> Placed(13, 8),
                     endDateTime           |-> Placed(21, 8) ],
         sent  |-> Placed(1, 28) ] >>

(* Trading Session Status Message writes every byte where the model places it, and reads it from there *)
LayoutTradingSessionStatusMessage ==
    \A at \in DOMAIN LaidTradingSessionStatusMessage :
        LET laid == LaidTradingSessionStatusMessage[at]
            read == DecodeTradingSessionStatusMessage(laid.sent)
        IN  /\ EncodeTradingSessionStatusMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Security Status Message laid out: what each field holds, and the bytes the model sends it as *)
LaidSecurityStatusMessage ==
    << [ value |-> [ securityCode        |-> Placed(1, 4),
                     suspensionIndicator |-> Placed(5, 1),
                     filler3             |-> Placed(6, 3) ],
         sent  |-> Placed(1, 8) ] >>

(* Security Status Message writes every byte where the model places it, and reads it from there *)
LayoutSecurityStatusMessage ==
    \A at \in DOMAIN LaidSecurityStatusMessage :
        LET laid == LaidSecurityStatusMessage[at]
            read == DecodeSecurityStatusMessage(laid.sent)
        IN  /\ EncodeSecurityStatusMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Trade Message laid out: what each field holds, and the bytes the model sends it as *)
LaidTradeMessage ==
    << [ value |-> [ securityCode |-> Placed(1, 4),
                     tradeId      |-> Placed(5, 4),
                     price        |-> Placed(9, 4),
                     quantity     |-> Placed(13, 4),
                     trdType      |-> Placed(17, 2),
                     filler2      |-> Placed(19, 2),
                     tradeTime    |-> Placed(21, 8) ],
         sent  |-> Placed(1, 28) ] >>

(* Trade Message writes every byte where the model places it, and reads it from there *)
LayoutTradeMessage ==
    \A at \in DOMAIN LaidTradeMessage :
        LET laid == LaidTradeMessage[at]
            read == DecodeTradeMessage(laid.sent)
        IN  /\ EncodeTradeMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Trade Cancel Message laid out: what each field holds, and the bytes the model sends it as *)
LaidTradeCancelMessage ==
    << [ value |-> [ securityCode |-> Placed(1, 4),
                     tradeId      |-> Placed(5, 4) ],
         sent  |-> Placed(1, 8) ] >>

(* Trade Cancel Message writes every byte where the model places it, and reads it from there *)
LayoutTradeCancelMessage ==
    \A at \in DOMAIN LaidTradeCancelMessage :
        LET laid == LaidTradeCancelMessage[at]
            read == DecodeTradeCancelMessage(laid.sent)
        IN  /\ EncodeTradeCancelMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Vcm Trigger Message laid out: what each field holds, and the bytes the model sends it as *)
LaidVcmTriggerMessage ==
    << [ value |-> [ securityCode        |-> Placed(1, 4),
                     coolingOffStartTime |-> Placed(5, 8),
                     coolingOffEndTime   |-> Placed(13, 8),
                     vcmReferencePrice   |-> Placed(21, 4),
                     vcmLowerPrice       |-> Placed(25, 4),
                     vcmUpperPrice       |-> Placed(29, 4) ],
         sent  |-> Placed(1, 32) ] >>

(* Vcm Trigger Message writes every byte where the model places it, and reads it from there *)
LayoutVcmTriggerMessage ==
    \A at \in DOMAIN LaidVcmTriggerMessage :
        LET laid == LaidVcmTriggerMessage[at]
            read == DecodeVcmTriggerMessage(laid.sent)
        IN  /\ EncodeVcmTriggerMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Message laid out: what each field holds, and the bytes the model sends it as *)
LaidMessage ==
    << [ value |-> [ payload |-> [tag |-> AddOrderMessageCode, body |-> LaidAddOrderMessage[1].value] ],
         sent  |-> <<32, 0, 30, 0>> \o LaidAddOrderMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> SequenceResetMessageCode, body |-> LaidSequenceResetMessage[1].value] ],
         sent  |-> <<8, 0, 100, 0>> \o LaidSequenceResetMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> DisasterRecoverySignalMessageCode, body |-> LaidDisasterRecoverySignalMessage[1].value] ],
         sent  |-> <<8, 0, 105, 0>> \o LaidDisasterRecoverySignalMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> DeleteOrderMessageCode, body |-> LaidDeleteOrderMessage[1].value] ],
         sent  |-> <<20, 0, 32, 0>> \o LaidDeleteOrderMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> IndicativeEquilibriumPriceMessageCode, body |-> LaidIndicativeEquilibriumPriceMessage[1].value] ],
         sent  |-> <<20, 0, 41, 0>> \o LaidIndicativeEquilibriumPriceMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> ModifyOrderMessageCode, body |-> LaidModifyOrderMessage[1].value] ],
         sent  |-> <<28, 0, 31, 0>> \o LaidModifyOrderMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> OrderImbalanceMessageCode, body |-> LaidOrderImbalanceMessage[1].value] ],
         sent  |-> <<20, 0, 56, 0>> \o LaidOrderImbalanceMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> MarketDefinitionMessageCode, body |-> LaidMarketDefinitionMessage[1].value] ],
         sent  |-> <<40, 0, 10, 0>> \o LaidMarketDefinitionMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> SecurityDefinitionMessageCode, body |-> LaidSecurityDefinitionMessage[1].value] ],
         sent  |-> <<48, 2, 11, 0>> \o LaidSecurityDefinitionMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> LiquidityProviderMessageCode, body |-> LaidLiquidityProviderMessage[1].value] ],
         sent  |-> <<14, 0, 13, 0>> \o LaidLiquidityProviderMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> CurrencyRateMessageCode, body |-> LaidCurrencyRateMessage[1].value] ],
         sent  |-> <<16, 0, 14, 0>> \o LaidCurrencyRateMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> ReferencePriceMessageCode, body |-> LaidReferencePriceMessage[1].value] ],
         sent  |-> <<20, 0, 43, 0>> \o LaidReferencePriceMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> RefreshCompleteMessageCode, body |-> LaidRefreshCompleteMessage[1].value] ],
         sent  |-> <<8, 0, 203, 0>> \o LaidRefreshCompleteMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> LogonMessageCode, body |-> LaidLogonMessage[1].value] ],
         sent  |-> <<16, 0, 101, 0>> \o LaidLogonMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> LogonResponseMessageCode, body |-> LaidLogonResponseMessage[1].value] ],
         sent  |-> <<8, 0, 102, 0>> \o LaidLogonResponseMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> RetransmissionRequestMessageCode, body |-> LaidRetransmissionRequestMessage[1].value] ],
         sent  |-> <<16, 0, 201, 0>> \o LaidRetransmissionRequestMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> RetransmissionResponseMessageCode, body |-> LaidRetransmissionResponseMessage[1].value] ],
         sent  |-> <<16, 0, 202, 0>> \o LaidRetransmissionResponseMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> TradingSessionStatusMessageCode, body |-> LaidTradingSessionStatusMessage[1].value] ],
         sent  |-> <<32, 0, 20, 0>> \o LaidTradingSessionStatusMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> SecurityStatusMessageCode, body |-> LaidSecurityStatusMessage[1].value] ],
         sent  |-> <<12, 0, 21, 0>> \o LaidSecurityStatusMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> TradeMessageCode, body |-> LaidTradeMessage[1].value] ],
         sent  |-> <<32, 0, 50, 0>> \o LaidTradeMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> TradeCancelMessageCode, body |-> LaidTradeCancelMessage[1].value] ],
         sent  |-> <<12, 0, 51, 0>> \o LaidTradeCancelMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> VcmTriggerMessageCode, body |-> LaidVcmTriggerMessage[1].value] ],
         sent  |-> <<36, 0, 23, 0>> \o LaidVcmTriggerMessage[1].sent ] >>

(* Message writes every byte where the model places it, and reads it from there *)
LayoutMessage ==
    \A at \in DOMAIN LaidMessage :
        LET laid == LaidMessage[at]
            read == DecodeMessage(laid.sent)
        IN  /\ EncodeMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Packet laid out: what each field holds, and the bytes the model sends it as *)
LaidPacket ==
    << [ value |-> [ pktSize  |-> Placed(1, 2),
                     filler   |-> Placed(4, 1),
                     seqNum   |-> Placed(5, 4),
                     sendTime |-> Placed(9, 8),
                     message  |-> <<LaidMessage[1].value, LaidMessage[2].value>> ],
         sent  |-> Placed(1, 2) \o <<2>> \o Placed(4, 13) \o LaidMessage[1].sent \o LaidMessage[2].sent ] >>

(* Packet writes every byte where the model places it, and reads it from there *)
LayoutPacket ==
    \A at \in DOMAIN LaidPacket :
        LET laid == LaidPacket[at]
            read == DecodePacket(laid.sent)
        IN  /\ EncodePacket(laid.value) = laid.sent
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

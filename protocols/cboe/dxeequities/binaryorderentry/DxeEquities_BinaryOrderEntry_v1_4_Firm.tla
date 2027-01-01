-------------- MODULE DxeEquities_BinaryOrderEntry_v1_4_Firm ---------------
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
(* Login Request Message                                                   *)
(***************************************************************************)

LoginRequestMessage ==
    [ sessionId         : Sample(4),
      sessionSubId      : Sample(4),
      password          : Sample(10),
      replayInstruction : Sample(1),
      unitSequence      : SampleLists(OneUnitSequence) ]

EncodeLoginRequestMessage(message) ==
    message.sessionId
        \o message.sessionSubId
        \o message.password
        \o message.replayInstruction
        \o EncodeUIntBE(Len(message.unitSequence), 1)
        \o EncodeUnitSequenceList(message.unitSequence)

DecodeLoginRequestMessage(bytes) ==
    LET sessionId == ReadBytes(bytes, 4) IN IF ~sessionId.ok THEN Fail ELSE
    LET sessionSubId == ReadBytes(sessionId.rest, 4) IN IF ~sessionSubId.ok THEN Fail ELSE
    LET password == ReadBytes(sessionSubId.rest, 10) IN IF ~password.ok THEN Fail ELSE
    LET replayInstruction == ReadBytes(password.rest, 1) IN IF ~replayInstruction.ok THEN Fail ELSE
    LET numberOfUnits == ReadUIntBE(replayInstruction.rest, 1) IN IF ~numberOfUnits.ok THEN Fail ELSE
    LET unitSequence == ReadUnitSequenceList(numberOfUnits.rest, numberOfUnits.value) IN IF ~unitSequence.ok THEN Fail ELSE
    Ok([ sessionId         |-> sessionId.value,
         sessionSubId      |-> sessionSubId.value,
         password          |-> password.value,
         replayInstruction |-> replayInstruction.value,
         unitSequence      |-> unitSequence.value ], unitSequence.rest)

ZeroLoginRequestMessage ==
    [ sessionId         |-> [i \in 1 .. 4 |-> 0],
      sessionSubId      |-> [i \in 1 .. 4 |-> 0],
      password          |-> [i \in 1 .. 10 |-> 0],
      replayInstruction |-> [i \in 1 .. 1 |-> 0],
      unitSequence      |-> << >> ]

(* Login Request Message at zero, then each field in turn at the values it is checked at *)
CheckedLoginRequestMessage ==
    { ZeroLoginRequestMessage }
        \cup { [ZeroLoginRequestMessage EXCEPT !.sessionId = one] : one \in Sample(4) }
        \cup { [ZeroLoginRequestMessage EXCEPT !.sessionSubId = one] : one \in Sample(4) }
        \cup { [ZeroLoginRequestMessage EXCEPT !.password = one] : one \in Sample(10) }
        \cup { [ZeroLoginRequestMessage EXCEPT !.replayInstruction = one] : one \in Sample(1) }
        \cup { [ZeroLoginRequestMessage EXCEPT !.unitSequence = one] : one \in SampleLists(OneUnitSequence) }

(***************************************************************************)
(* Prevent Match: 3 bytes                                                  *)
(***************************************************************************)

PreventMatch ==
    [ mtpModifier    : Sample(1),
      uniqueIdLevel  : Sample(1),
      tradingGroupId : Sample(1) ]

EncodePreventMatch(message) ==
    message.mtpModifier
        \o message.uniqueIdLevel
        \o message.tradingGroupId

DecodePreventMatch(bytes) ==
    LET mtpModifier == ReadBytes(bytes, 1) IN IF ~mtpModifier.ok THEN Fail ELSE
    LET uniqueIdLevel == ReadBytes(mtpModifier.rest, 1) IN IF ~uniqueIdLevel.ok THEN Fail ELSE
    LET tradingGroupId == ReadBytes(uniqueIdLevel.rest, 1) IN IF ~tradingGroupId.ok THEN Fail ELSE
    Ok([ mtpModifier    |-> mtpModifier.value,
         uniqueIdLevel  |-> uniqueIdLevel.value,
         tradingGroupId |-> tradingGroupId.value ], tradingGroupId.rest)

ZeroPreventMatch ==
    [ mtpModifier    |-> [i \in 1 .. 1 |-> 0],
      uniqueIdLevel  |-> [i \in 1 .. 1 |-> 0],
      tradingGroupId |-> [i \in 1 .. 1 |-> 0] ]

(* Prevent Match at zero, then each field in turn at the values it is checked at *)
CheckedPreventMatch ==
    { ZeroPreventMatch }
        \cup { [ZeroPreventMatch EXCEPT !.mtpModifier = one] : one \in Sample(1) }
        \cup { [ZeroPreventMatch EXCEPT !.uniqueIdLevel = one] : one \in Sample(1) }
        \cup { [ZeroPreventMatch EXCEPT !.tradingGroupId = one] : one \in Sample(1) }

(***************************************************************************)
(* New Order Eu Equities V 1: 122 bytes                                    *)
(***************************************************************************)

NewOrderEuEquitiesV1 ==
    [ clearingFirm          : Sample(4),
      clearingAccount       : Sample(4),
      clOrdId               : Sample(20),
      symbol                : Sample(8),
      price                 : Sample(8),
      orderQty              : Sample(4),
      minQty                : Sample(4),
      maxFloor              : Sample(4),
      pegDifference         : Sample(8),
      expireTime            : Sample(8),
      routingInst2          : Sample(2),
      bookInst              : Sample(2),
      side                  : Sample(1),
      ordType               : Sample(1),
      timeInForce           : Sample(1),
      execInst              : Sample(1),
      extExecInst           : Sample(1),
      displayIndicator      : Sample(1),
      capacity              : Sample(1),
      liquidityProvision    : Sample(1),
      account               : Sample(16),
      clientId              : Sample(4),
      investorId            : Sample(4),
      executorId            : Sample(4),
      riskGroupId           : Sample(2),
      clientQualifiedRole   : Sample(1),
      investorQualifiedRole : Sample(1),
      executorQualifiedRole : Sample(1),
      orderOrigination      : Sample(1),
      algorithmicIndicator  : Sample(1),
      preventMatch          : PreventMatch ]

EncodeNewOrderEuEquitiesV1(message) ==
    message.clearingFirm
        \o message.clearingAccount
        \o message.clOrdId
        \o message.symbol
        \o message.price
        \o message.orderQty
        \o message.minQty
        \o message.maxFloor
        \o message.pegDifference
        \o message.expireTime
        \o message.routingInst2
        \o message.bookInst
        \o message.side
        \o message.ordType
        \o message.timeInForce
        \o message.execInst
        \o message.extExecInst
        \o message.displayIndicator
        \o message.capacity
        \o message.liquidityProvision
        \o message.account
        \o message.clientId
        \o message.investorId
        \o message.executorId
        \o message.riskGroupId
        \o message.clientQualifiedRole
        \o message.investorQualifiedRole
        \o message.executorQualifiedRole
        \o message.orderOrigination
        \o message.algorithmicIndicator
        \o EncodePreventMatch(message.preventMatch)

DecodeNewOrderEuEquitiesV1(bytes) ==
    LET clearingFirm == ReadBytes(bytes, 4) IN IF ~clearingFirm.ok THEN Fail ELSE
    LET clearingAccount == ReadBytes(clearingFirm.rest, 4) IN IF ~clearingAccount.ok THEN Fail ELSE
    LET clOrdId == ReadBytes(clearingAccount.rest, 20) IN IF ~clOrdId.ok THEN Fail ELSE
    LET symbol == ReadBytes(clOrdId.rest, 8) IN IF ~symbol.ok THEN Fail ELSE
    LET price == ReadBytes(symbol.rest, 8) IN IF ~price.ok THEN Fail ELSE
    LET orderQty == ReadBytes(price.rest, 4) IN IF ~orderQty.ok THEN Fail ELSE
    LET minQty == ReadBytes(orderQty.rest, 4) IN IF ~minQty.ok THEN Fail ELSE
    LET maxFloor == ReadBytes(minQty.rest, 4) IN IF ~maxFloor.ok THEN Fail ELSE
    LET pegDifference == ReadBytes(maxFloor.rest, 8) IN IF ~pegDifference.ok THEN Fail ELSE
    LET expireTime == ReadBytes(pegDifference.rest, 8) IN IF ~expireTime.ok THEN Fail ELSE
    LET routingInst2 == ReadBytes(expireTime.rest, 2) IN IF ~routingInst2.ok THEN Fail ELSE
    LET bookInst == ReadBytes(routingInst2.rest, 2) IN IF ~bookInst.ok THEN Fail ELSE
    LET side == ReadBytes(bookInst.rest, 1) IN IF ~side.ok THEN Fail ELSE
    LET ordType == ReadBytes(side.rest, 1) IN IF ~ordType.ok THEN Fail ELSE
    LET timeInForce == ReadBytes(ordType.rest, 1) IN IF ~timeInForce.ok THEN Fail ELSE
    LET execInst == ReadBytes(timeInForce.rest, 1) IN IF ~execInst.ok THEN Fail ELSE
    LET extExecInst == ReadBytes(execInst.rest, 1) IN IF ~extExecInst.ok THEN Fail ELSE
    LET displayIndicator == ReadBytes(extExecInst.rest, 1) IN IF ~displayIndicator.ok THEN Fail ELSE
    LET capacity == ReadBytes(displayIndicator.rest, 1) IN IF ~capacity.ok THEN Fail ELSE
    LET liquidityProvision == ReadBytes(capacity.rest, 1) IN IF ~liquidityProvision.ok THEN Fail ELSE
    LET account == ReadBytes(liquidityProvision.rest, 16) IN IF ~account.ok THEN Fail ELSE
    LET clientId == ReadBytes(account.rest, 4) IN IF ~clientId.ok THEN Fail ELSE
    LET investorId == ReadBytes(clientId.rest, 4) IN IF ~investorId.ok THEN Fail ELSE
    LET executorId == ReadBytes(investorId.rest, 4) IN IF ~executorId.ok THEN Fail ELSE
    LET riskGroupId == ReadBytes(executorId.rest, 2) IN IF ~riskGroupId.ok THEN Fail ELSE
    LET clientQualifiedRole == ReadBytes(riskGroupId.rest, 1) IN IF ~clientQualifiedRole.ok THEN Fail ELSE
    LET investorQualifiedRole == ReadBytes(clientQualifiedRole.rest, 1) IN IF ~investorQualifiedRole.ok THEN Fail ELSE
    LET executorQualifiedRole == ReadBytes(investorQualifiedRole.rest, 1) IN IF ~executorQualifiedRole.ok THEN Fail ELSE
    LET orderOrigination == ReadBytes(executorQualifiedRole.rest, 1) IN IF ~orderOrigination.ok THEN Fail ELSE
    LET algorithmicIndicator == ReadBytes(orderOrigination.rest, 1) IN IF ~algorithmicIndicator.ok THEN Fail ELSE
    LET preventMatch == DecodePreventMatch(algorithmicIndicator.rest) IN IF ~preventMatch.ok THEN Fail ELSE
    Ok([ clearingFirm          |-> clearingFirm.value,
         clearingAccount       |-> clearingAccount.value,
         clOrdId               |-> clOrdId.value,
         symbol                |-> symbol.value,
         price                 |-> price.value,
         orderQty              |-> orderQty.value,
         minQty                |-> minQty.value,
         maxFloor              |-> maxFloor.value,
         pegDifference         |-> pegDifference.value,
         expireTime            |-> expireTime.value,
         routingInst2          |-> routingInst2.value,
         bookInst              |-> bookInst.value,
         side                  |-> side.value,
         ordType               |-> ordType.value,
         timeInForce           |-> timeInForce.value,
         execInst              |-> execInst.value,
         extExecInst           |-> extExecInst.value,
         displayIndicator      |-> displayIndicator.value,
         capacity              |-> capacity.value,
         liquidityProvision    |-> liquidityProvision.value,
         account               |-> account.value,
         clientId              |-> clientId.value,
         investorId            |-> investorId.value,
         executorId            |-> executorId.value,
         riskGroupId           |-> riskGroupId.value,
         clientQualifiedRole   |-> clientQualifiedRole.value,
         investorQualifiedRole |-> investorQualifiedRole.value,
         executorQualifiedRole |-> executorQualifiedRole.value,
         orderOrigination      |-> orderOrigination.value,
         algorithmicIndicator  |-> algorithmicIndicator.value,
         preventMatch          |-> preventMatch.value ], preventMatch.rest)

ZeroNewOrderEuEquitiesV1 ==
    [ clearingFirm          |-> [i \in 1 .. 4 |-> 0],
      clearingAccount       |-> [i \in 1 .. 4 |-> 0],
      clOrdId               |-> [i \in 1 .. 20 |-> 0],
      symbol                |-> [i \in 1 .. 8 |-> 0],
      price                 |-> [i \in 1 .. 8 |-> 0],
      orderQty              |-> [i \in 1 .. 4 |-> 0],
      minQty                |-> [i \in 1 .. 4 |-> 0],
      maxFloor              |-> [i \in 1 .. 4 |-> 0],
      pegDifference         |-> [i \in 1 .. 8 |-> 0],
      expireTime            |-> [i \in 1 .. 8 |-> 0],
      routingInst2          |-> [i \in 1 .. 2 |-> 0],
      bookInst              |-> [i \in 1 .. 2 |-> 0],
      side                  |-> [i \in 1 .. 1 |-> 0],
      ordType               |-> [i \in 1 .. 1 |-> 0],
      timeInForce           |-> [i \in 1 .. 1 |-> 0],
      execInst              |-> [i \in 1 .. 1 |-> 0],
      extExecInst           |-> [i \in 1 .. 1 |-> 0],
      displayIndicator      |-> [i \in 1 .. 1 |-> 0],
      capacity              |-> [i \in 1 .. 1 |-> 0],
      liquidityProvision    |-> [i \in 1 .. 1 |-> 0],
      account               |-> [i \in 1 .. 16 |-> 0],
      clientId              |-> [i \in 1 .. 4 |-> 0],
      investorId            |-> [i \in 1 .. 4 |-> 0],
      executorId            |-> [i \in 1 .. 4 |-> 0],
      riskGroupId           |-> [i \in 1 .. 2 |-> 0],
      clientQualifiedRole   |-> [i \in 1 .. 1 |-> 0],
      investorQualifiedRole |-> [i \in 1 .. 1 |-> 0],
      executorQualifiedRole |-> [i \in 1 .. 1 |-> 0],
      orderOrigination      |-> [i \in 1 .. 1 |-> 0],
      algorithmicIndicator  |-> [i \in 1 .. 1 |-> 0],
      preventMatch          |-> ZeroPreventMatch ]

(* New Order Eu Equities V 1 at zero, then each field in turn at the values it is checked at *)
CheckedNewOrderEuEquitiesV1 ==
    { ZeroNewOrderEuEquitiesV1 }
        \cup { [ZeroNewOrderEuEquitiesV1 EXCEPT !.clearingFirm = one] : one \in Sample(4) }
        \cup { [ZeroNewOrderEuEquitiesV1 EXCEPT !.clearingAccount = one] : one \in Sample(4) }
        \cup { [ZeroNewOrderEuEquitiesV1 EXCEPT !.clOrdId = one] : one \in Sample(20) }
        \cup { [ZeroNewOrderEuEquitiesV1 EXCEPT !.symbol = one] : one \in Sample(8) }
        \cup { [ZeroNewOrderEuEquitiesV1 EXCEPT !.price = one] : one \in Sample(8) }
        \cup { [ZeroNewOrderEuEquitiesV1 EXCEPT !.orderQty = one] : one \in Sample(4) }
        \cup { [ZeroNewOrderEuEquitiesV1 EXCEPT !.minQty = one] : one \in Sample(4) }
        \cup { [ZeroNewOrderEuEquitiesV1 EXCEPT !.maxFloor = one] : one \in Sample(4) }
        \cup { [ZeroNewOrderEuEquitiesV1 EXCEPT !.pegDifference = one] : one \in Sample(8) }
        \cup { [ZeroNewOrderEuEquitiesV1 EXCEPT !.expireTime = one] : one \in Sample(8) }
        \cup { [ZeroNewOrderEuEquitiesV1 EXCEPT !.routingInst2 = one] : one \in Sample(2) }
        \cup { [ZeroNewOrderEuEquitiesV1 EXCEPT !.bookInst = one] : one \in Sample(2) }
        \cup { [ZeroNewOrderEuEquitiesV1 EXCEPT !.side = one] : one \in Sample(1) }
        \cup { [ZeroNewOrderEuEquitiesV1 EXCEPT !.ordType = one] : one \in Sample(1) }
        \cup { [ZeroNewOrderEuEquitiesV1 EXCEPT !.timeInForce = one] : one \in Sample(1) }
        \cup { [ZeroNewOrderEuEquitiesV1 EXCEPT !.execInst = one] : one \in Sample(1) }
        \cup { [ZeroNewOrderEuEquitiesV1 EXCEPT !.extExecInst = one] : one \in Sample(1) }
        \cup { [ZeroNewOrderEuEquitiesV1 EXCEPT !.displayIndicator = one] : one \in Sample(1) }
        \cup { [ZeroNewOrderEuEquitiesV1 EXCEPT !.capacity = one] : one \in Sample(1) }
        \cup { [ZeroNewOrderEuEquitiesV1 EXCEPT !.liquidityProvision = one] : one \in Sample(1) }
        \cup { [ZeroNewOrderEuEquitiesV1 EXCEPT !.account = one] : one \in Sample(16) }
        \cup { [ZeroNewOrderEuEquitiesV1 EXCEPT !.clientId = one] : one \in Sample(4) }
        \cup { [ZeroNewOrderEuEquitiesV1 EXCEPT !.investorId = one] : one \in Sample(4) }
        \cup { [ZeroNewOrderEuEquitiesV1 EXCEPT !.executorId = one] : one \in Sample(4) }
        \cup { [ZeroNewOrderEuEquitiesV1 EXCEPT !.riskGroupId = one] : one \in Sample(2) }
        \cup { [ZeroNewOrderEuEquitiesV1 EXCEPT !.clientQualifiedRole = one] : one \in Sample(1) }
        \cup { [ZeroNewOrderEuEquitiesV1 EXCEPT !.investorQualifiedRole = one] : one \in Sample(1) }
        \cup { [ZeroNewOrderEuEquitiesV1 EXCEPT !.executorQualifiedRole = one] : one \in Sample(1) }
        \cup { [ZeroNewOrderEuEquitiesV1 EXCEPT !.orderOrigination = one] : one \in Sample(1) }
        \cup { [ZeroNewOrderEuEquitiesV1 EXCEPT !.algorithmicIndicator = one] : one \in Sample(1) }
        \cup { [ZeroNewOrderEuEquitiesV1 EXCEPT !.preventMatch = one] : one \in CheckedPreventMatch }

(***************************************************************************)
(* Cancel Order Eu Equities V 1: 24 bytes                                  *)
(***************************************************************************)

CancelOrderEuEquitiesV1 ==
    [ clearingFirm : Sample(4),
      origClOrdId  : Sample(20) ]

EncodeCancelOrderEuEquitiesV1(message) ==
    message.clearingFirm
        \o message.origClOrdId

DecodeCancelOrderEuEquitiesV1(bytes) ==
    LET clearingFirm == ReadBytes(bytes, 4) IN IF ~clearingFirm.ok THEN Fail ELSE
    LET origClOrdId == ReadBytes(clearingFirm.rest, 20) IN IF ~origClOrdId.ok THEN Fail ELSE
    Ok([ clearingFirm |-> clearingFirm.value,
         origClOrdId  |-> origClOrdId.value ], origClOrdId.rest)

ZeroCancelOrderEuEquitiesV1 ==
    [ clearingFirm |-> [i \in 1 .. 4 |-> 0],
      origClOrdId  |-> [i \in 1 .. 20 |-> 0] ]

(* Cancel Order Eu Equities V 1 at zero, then each field in turn at the values it is checked at *)
CheckedCancelOrderEuEquitiesV1 ==
    { ZeroCancelOrderEuEquitiesV1 }
        \cup { [ZeroCancelOrderEuEquitiesV1 EXCEPT !.clearingFirm = one] : one \in Sample(4) }
        \cup { [ZeroCancelOrderEuEquitiesV1 EXCEPT !.origClOrdId = one] : one \in Sample(20) }

(***************************************************************************)
(* Modify Order Eu Equities V 1: 74 bytes                                  *)
(***************************************************************************)

ModifyOrderEuEquitiesV1 ==
    [ clearingFirm       : Sample(4),
      clOrdId            : Sample(20),
      origClOrdId        : Sample(20),
      symbol             : Sample(8),
      price              : Sample(8),
      expireTime         : Sample(8),
      orderQty           : Sample(4),
      ordType            : Sample(1),
      cancelOrigOnReject : Sample(1) ]

EncodeModifyOrderEuEquitiesV1(message) ==
    message.clearingFirm
        \o message.clOrdId
        \o message.origClOrdId
        \o message.symbol
        \o message.price
        \o message.expireTime
        \o message.orderQty
        \o message.ordType
        \o message.cancelOrigOnReject

DecodeModifyOrderEuEquitiesV1(bytes) ==
    LET clearingFirm == ReadBytes(bytes, 4) IN IF ~clearingFirm.ok THEN Fail ELSE
    LET clOrdId == ReadBytes(clearingFirm.rest, 20) IN IF ~clOrdId.ok THEN Fail ELSE
    LET origClOrdId == ReadBytes(clOrdId.rest, 20) IN IF ~origClOrdId.ok THEN Fail ELSE
    LET symbol == ReadBytes(origClOrdId.rest, 8) IN IF ~symbol.ok THEN Fail ELSE
    LET price == ReadBytes(symbol.rest, 8) IN IF ~price.ok THEN Fail ELSE
    LET expireTime == ReadBytes(price.rest, 8) IN IF ~expireTime.ok THEN Fail ELSE
    LET orderQty == ReadBytes(expireTime.rest, 4) IN IF ~orderQty.ok THEN Fail ELSE
    LET ordType == ReadBytes(orderQty.rest, 1) IN IF ~ordType.ok THEN Fail ELSE
    LET cancelOrigOnReject == ReadBytes(ordType.rest, 1) IN IF ~cancelOrigOnReject.ok THEN Fail ELSE
    Ok([ clearingFirm       |-> clearingFirm.value,
         clOrdId            |-> clOrdId.value,
         origClOrdId        |-> origClOrdId.value,
         symbol             |-> symbol.value,
         price              |-> price.value,
         expireTime         |-> expireTime.value,
         orderQty           |-> orderQty.value,
         ordType            |-> ordType.value,
         cancelOrigOnReject |-> cancelOrigOnReject.value ], cancelOrigOnReject.rest)

ZeroModifyOrderEuEquitiesV1 ==
    [ clearingFirm       |-> [i \in 1 .. 4 |-> 0],
      clOrdId            |-> [i \in 1 .. 20 |-> 0],
      origClOrdId        |-> [i \in 1 .. 20 |-> 0],
      symbol             |-> [i \in 1 .. 8 |-> 0],
      price              |-> [i \in 1 .. 8 |-> 0],
      expireTime         |-> [i \in 1 .. 8 |-> 0],
      orderQty           |-> [i \in 1 .. 4 |-> 0],
      ordType            |-> [i \in 1 .. 1 |-> 0],
      cancelOrigOnReject |-> [i \in 1 .. 1 |-> 0] ]

(* Modify Order Eu Equities V 1 at zero, then each field in turn at the values it is checked at *)
CheckedModifyOrderEuEquitiesV1 ==
    { ZeroModifyOrderEuEquitiesV1 }
        \cup { [ZeroModifyOrderEuEquitiesV1 EXCEPT !.clearingFirm = one] : one \in Sample(4) }
        \cup { [ZeroModifyOrderEuEquitiesV1 EXCEPT !.clOrdId = one] : one \in Sample(20) }
        \cup { [ZeroModifyOrderEuEquitiesV1 EXCEPT !.origClOrdId = one] : one \in Sample(20) }
        \cup { [ZeroModifyOrderEuEquitiesV1 EXCEPT !.symbol = one] : one \in Sample(8) }
        \cup { [ZeroModifyOrderEuEquitiesV1 EXCEPT !.price = one] : one \in Sample(8) }
        \cup { [ZeroModifyOrderEuEquitiesV1 EXCEPT !.expireTime = one] : one \in Sample(8) }
        \cup { [ZeroModifyOrderEuEquitiesV1 EXCEPT !.orderQty = one] : one \in Sample(4) }
        \cup { [ZeroModifyOrderEuEquitiesV1 EXCEPT !.ordType = one] : one \in Sample(1) }
        \cup { [ZeroModifyOrderEuEquitiesV1 EXCEPT !.cancelOrigOnReject = one] : one \in Sample(1) }

(***************************************************************************)
(* Mass Cancel Inst: 16 bytes                                              *)
(***************************************************************************)

MassCancelInst ==
    [ clearingFirmFilter   : Sample(1),
      acknowledgementStyle : Sample(1),
      lockoutInstruction   : Sample(1),
      instructionDetails   : Sample(13) ]

EncodeMassCancelInst(message) ==
    message.clearingFirmFilter
        \o message.acknowledgementStyle
        \o message.lockoutInstruction
        \o message.instructionDetails

DecodeMassCancelInst(bytes) ==
    LET clearingFirmFilter == ReadBytes(bytes, 1) IN IF ~clearingFirmFilter.ok THEN Fail ELSE
    LET acknowledgementStyle == ReadBytes(clearingFirmFilter.rest, 1) IN IF ~acknowledgementStyle.ok THEN Fail ELSE
    LET lockoutInstruction == ReadBytes(acknowledgementStyle.rest, 1) IN IF ~lockoutInstruction.ok THEN Fail ELSE
    LET instructionDetails == ReadBytes(lockoutInstruction.rest, 13) IN IF ~instructionDetails.ok THEN Fail ELSE
    Ok([ clearingFirmFilter   |-> clearingFirmFilter.value,
         acknowledgementStyle |-> acknowledgementStyle.value,
         lockoutInstruction   |-> lockoutInstruction.value,
         instructionDetails   |-> instructionDetails.value ], instructionDetails.rest)

ZeroMassCancelInst ==
    [ clearingFirmFilter   |-> [i \in 1 .. 1 |-> 0],
      acknowledgementStyle |-> [i \in 1 .. 1 |-> 0],
      lockoutInstruction   |-> [i \in 1 .. 1 |-> 0],
      instructionDetails   |-> [i \in 1 .. 13 |-> 0] ]

(* Mass Cancel Inst at zero, then each field in turn at the values it is checked at *)
CheckedMassCancelInst ==
    { ZeroMassCancelInst }
        \cup { [ZeroMassCancelInst EXCEPT !.clearingFirmFilter = one] : one \in Sample(1) }
        \cup { [ZeroMassCancelInst EXCEPT !.acknowledgementStyle = one] : one \in Sample(1) }
        \cup { [ZeroMassCancelInst EXCEPT !.lockoutInstruction = one] : one \in Sample(1) }
        \cup { [ZeroMassCancelInst EXCEPT !.instructionDetails = one] : one \in Sample(13) }

(***************************************************************************)
(* Purge Orders Eu Equities V 1: 52 bytes                                  *)
(***************************************************************************)

PurgeOrdersEuEquitiesV1 ==
    [ massCancelId       : Sample(20),
      massCancelInst     : MassCancelInst,
      clearingFirm       : Sample(4),
      symbol             : Sample(8),
      targetMatchingUnit : Sample(1),
      riskGroupIdCnt     : 0 .. 255,
      riskGroupId        : Sample(2) ]

EncodePurgeOrdersEuEquitiesV1(message) ==
    message.massCancelId
        \o EncodeMassCancelInst(message.massCancelInst)
        \o message.clearingFirm
        \o message.symbol
        \o message.targetMatchingUnit
        \o EncodeUIntBE(message.riskGroupIdCnt, 1)
        \o message.riskGroupId

DecodePurgeOrdersEuEquitiesV1(bytes) ==
    LET massCancelId == ReadBytes(bytes, 20) IN IF ~massCancelId.ok THEN Fail ELSE
    LET massCancelInst == DecodeMassCancelInst(massCancelId.rest) IN IF ~massCancelInst.ok THEN Fail ELSE
    LET clearingFirm == ReadBytes(massCancelInst.rest, 4) IN IF ~clearingFirm.ok THEN Fail ELSE
    LET symbol == ReadBytes(clearingFirm.rest, 8) IN IF ~symbol.ok THEN Fail ELSE
    LET targetMatchingUnit == ReadBytes(symbol.rest, 1) IN IF ~targetMatchingUnit.ok THEN Fail ELSE
    LET riskGroupIdCnt == ReadUIntBE(targetMatchingUnit.rest, 1) IN IF ~riskGroupIdCnt.ok THEN Fail ELSE
    LET riskGroupId == ReadBytes(riskGroupIdCnt.rest, 2) IN IF ~riskGroupId.ok THEN Fail ELSE
    Ok([ massCancelId       |-> massCancelId.value,
         massCancelInst     |-> massCancelInst.value,
         clearingFirm       |-> clearingFirm.value,
         symbol             |-> symbol.value,
         targetMatchingUnit |-> targetMatchingUnit.value,
         riskGroupIdCnt     |-> riskGroupIdCnt.value,
         riskGroupId        |-> riskGroupId.value ], riskGroupId.rest)

ZeroPurgeOrdersEuEquitiesV1 ==
    [ massCancelId       |-> [i \in 1 .. 20 |-> 0],
      massCancelInst     |-> ZeroMassCancelInst,
      clearingFirm       |-> [i \in 1 .. 4 |-> 0],
      symbol             |-> [i \in 1 .. 8 |-> 0],
      targetMatchingUnit |-> [i \in 1 .. 1 |-> 0],
      riskGroupIdCnt     |-> 0,
      riskGroupId        |-> [i \in 1 .. 2 |-> 0] ]

(* Purge Orders Eu Equities V 1 at zero, then each field in turn at the values it is checked at *)
CheckedPurgeOrdersEuEquitiesV1 ==
    { ZeroPurgeOrdersEuEquitiesV1 }
        \cup { [ZeroPurgeOrdersEuEquitiesV1 EXCEPT !.massCancelId = one] : one \in Sample(20) }
        \cup { [ZeroPurgeOrdersEuEquitiesV1 EXCEPT !.massCancelInst = one] : one \in CheckedMassCancelInst }
        \cup { [ZeroPurgeOrdersEuEquitiesV1 EXCEPT !.clearingFirm = one] : one \in Sample(4) }
        \cup { [ZeroPurgeOrdersEuEquitiesV1 EXCEPT !.symbol = one] : one \in Sample(8) }
        \cup { [ZeroPurgeOrdersEuEquitiesV1 EXCEPT !.targetMatchingUnit = one] : one \in Sample(1) }
        \cup { [ZeroPurgeOrdersEuEquitiesV1 EXCEPT !.riskGroupIdCnt = one] : one \in {0, 1, 255} }
        \cup { [ZeroPurgeOrdersEuEquitiesV1 EXCEPT !.riskGroupId = one] : one \in Sample(2) }

(***************************************************************************)
(* Purge Reset: 1 bytes                                                    *)
(***************************************************************************)

PurgeReset ==
    [ lockoutReset : Sample(1) ]

EncodePurgeReset(message) ==
    message.lockoutReset

DecodePurgeReset(bytes) ==
    LET lockoutReset == ReadBytes(bytes, 1) IN IF ~lockoutReset.ok THEN Fail ELSE
    Ok([ lockoutReset |-> lockoutReset.value ], lockoutReset.rest)

ZeroPurgeReset ==
    [ lockoutReset |-> [i \in 1 .. 1 |-> 0] ]

(* Purge Reset at zero, then each field in turn at the values it is checked at *)
CheckedPurgeReset ==
    { ZeroPurgeReset }
        \cup { [ZeroPurgeReset EXCEPT !.lockoutReset = one] : one \in Sample(1) }

(***************************************************************************)
(* Purge Reset Eu Equities V 1: 32 bytes                                   *)
(***************************************************************************)

PurgeResetEuEquitiesV1 ==
    [ purgeResetId       : Sample(16),
      purgeReset         : PurgeReset,
      clearingFirm       : Sample(4),
      symbol             : Sample(8),
      targetMatchingUnit : Sample(1),
      riskGroupId        : Sample(2) ]

EncodePurgeResetEuEquitiesV1(message) ==
    message.purgeResetId
        \o EncodePurgeReset(message.purgeReset)
        \o message.clearingFirm
        \o message.symbol
        \o message.targetMatchingUnit
        \o message.riskGroupId

DecodePurgeResetEuEquitiesV1(bytes) ==
    LET purgeResetId == ReadBytes(bytes, 16) IN IF ~purgeResetId.ok THEN Fail ELSE
    LET purgeReset == DecodePurgeReset(purgeResetId.rest) IN IF ~purgeReset.ok THEN Fail ELSE
    LET clearingFirm == ReadBytes(purgeReset.rest, 4) IN IF ~clearingFirm.ok THEN Fail ELSE
    LET symbol == ReadBytes(clearingFirm.rest, 8) IN IF ~symbol.ok THEN Fail ELSE
    LET targetMatchingUnit == ReadBytes(symbol.rest, 1) IN IF ~targetMatchingUnit.ok THEN Fail ELSE
    LET riskGroupId == ReadBytes(targetMatchingUnit.rest, 2) IN IF ~riskGroupId.ok THEN Fail ELSE
    Ok([ purgeResetId       |-> purgeResetId.value,
         purgeReset         |-> purgeReset.value,
         clearingFirm       |-> clearingFirm.value,
         symbol             |-> symbol.value,
         targetMatchingUnit |-> targetMatchingUnit.value,
         riskGroupId        |-> riskGroupId.value ], riskGroupId.rest)

ZeroPurgeResetEuEquitiesV1 ==
    [ purgeResetId       |-> [i \in 1 .. 16 |-> 0],
      purgeReset         |-> ZeroPurgeReset,
      clearingFirm       |-> [i \in 1 .. 4 |-> 0],
      symbol             |-> [i \in 1 .. 8 |-> 0],
      targetMatchingUnit |-> [i \in 1 .. 1 |-> 0],
      riskGroupId        |-> [i \in 1 .. 2 |-> 0] ]

(* Purge Reset Eu Equities V 1 at zero, then each field in turn at the values it is checked at *)
CheckedPurgeResetEuEquitiesV1 ==
    { ZeroPurgeResetEuEquitiesV1 }
        \cup { [ZeroPurgeResetEuEquitiesV1 EXCEPT !.purgeResetId = one] : one \in Sample(16) }
        \cup { [ZeroPurgeResetEuEquitiesV1 EXCEPT !.purgeReset = one] : one \in CheckedPurgeReset }
        \cup { [ZeroPurgeResetEuEquitiesV1 EXCEPT !.clearingFirm = one] : one \in Sample(4) }
        \cup { [ZeroPurgeResetEuEquitiesV1 EXCEPT !.symbol = one] : one \in Sample(8) }
        \cup { [ZeroPurgeResetEuEquitiesV1 EXCEPT !.targetMatchingUnit = one] : one \in Sample(1) }
        \cup { [ZeroPurgeResetEuEquitiesV1 EXCEPT !.riskGroupId = one] : one \in Sample(2) }

(***************************************************************************)
(* Firm Message, selected by Firm Message Type                             *)
(***************************************************************************)

LoginRequestMessageCode == 1  \* 0x01
LogoutRequestCode == 2  \* 0x02
ClientHeartbeatCode == 3  \* 0x03
NewOrderEuEquitiesV1Code == 7001  \* 0x1b59
CancelOrderEuEquitiesV1Code == 7003  \* 0x1b5b
ModifyOrderEuEquitiesV1Code == 7002  \* 0x1b5a
PurgeOrdersEuEquitiesV1Code == 7004  \* 0x1b5c
PurgeResetEuEquitiesV1Code == 7005  \* 0x1b5d

FirmMessage ==
    [ tag : {LoginRequestMessageCode}, body : LoginRequestMessage ]
        \cup [ tag : {LogoutRequestCode}, body : {[empty |-> 0]} ]
        \cup [ tag : {ClientHeartbeatCode}, body : {[empty |-> 0]} ]
        \cup [ tag : {NewOrderEuEquitiesV1Code}, body : NewOrderEuEquitiesV1 ]
        \cup [ tag : {CancelOrderEuEquitiesV1Code}, body : CancelOrderEuEquitiesV1 ]
        \cup [ tag : {ModifyOrderEuEquitiesV1Code}, body : ModifyOrderEuEquitiesV1 ]
        \cup [ tag : {PurgeOrdersEuEquitiesV1Code}, body : PurgeOrdersEuEquitiesV1 ]
        \cup [ tag : {PurgeResetEuEquitiesV1Code}, body : PurgeResetEuEquitiesV1 ]

EncodeFirmMessage(message) ==
    CASE message.tag = LoginRequestMessageCode -> EncodeLoginRequestMessage(message.body)
      [] message.tag = LogoutRequestCode -> << >>
      [] message.tag = ClientHeartbeatCode -> << >>
      [] message.tag = NewOrderEuEquitiesV1Code -> EncodeNewOrderEuEquitiesV1(message.body)
      [] message.tag = CancelOrderEuEquitiesV1Code -> EncodeCancelOrderEuEquitiesV1(message.body)
      [] message.tag = ModifyOrderEuEquitiesV1Code -> EncodeModifyOrderEuEquitiesV1(message.body)
      [] message.tag = PurgeOrdersEuEquitiesV1Code -> EncodePurgeOrdersEuEquitiesV1(message.body)
      [] message.tag = PurgeResetEuEquitiesV1Code -> EncodePurgeResetEuEquitiesV1(message.body)

DecodeFirmMessage(tag, bytes) ==
    LET read ==
            CASE tag = LoginRequestMessageCode -> DecodeLoginRequestMessage(bytes)
              [] tag = LogoutRequestCode -> Ok([empty |-> 0], bytes)
              [] tag = ClientHeartbeatCode -> Ok([empty |-> 0], bytes)
              [] tag = NewOrderEuEquitiesV1Code -> DecodeNewOrderEuEquitiesV1(bytes)
              [] tag = CancelOrderEuEquitiesV1Code -> DecodeCancelOrderEuEquitiesV1(bytes)
              [] tag = ModifyOrderEuEquitiesV1Code -> DecodeModifyOrderEuEquitiesV1(bytes)
              [] tag = PurgeOrdersEuEquitiesV1Code -> DecodePurgeOrdersEuEquitiesV1(bytes)
              [] tag = PurgeResetEuEquitiesV1Code -> DecodePurgeResetEuEquitiesV1(bytes)
              [] OTHER -> Fail
    IN  IF ~read.ok THEN Fail ELSE Ok([tag |-> tag, body |-> read.value], read.rest)

ZeroFirmMessage == [tag |-> LoginRequestMessageCode, body |-> ZeroLoginRequestMessage]

(* Each Firm Message in turn, at the values the message it names is checked at *)
CheckedFirmMessage ==
    { [tag |-> LoginRequestMessageCode, body |-> one] : one \in CheckedLoginRequestMessage }
        \cup { [tag |-> LogoutRequestCode, body |-> [empty |-> 0]] }
        \cup { [tag |-> ClientHeartbeatCode, body |-> [empty |-> 0]] }
        \cup { [tag |-> NewOrderEuEquitiesV1Code, body |-> one] : one \in CheckedNewOrderEuEquitiesV1 }
        \cup { [tag |-> CancelOrderEuEquitiesV1Code, body |-> one] : one \in CheckedCancelOrderEuEquitiesV1 }
        \cup { [tag |-> ModifyOrderEuEquitiesV1Code, body |-> one] : one \in CheckedModifyOrderEuEquitiesV1 }
        \cup { [tag |-> PurgeOrdersEuEquitiesV1Code, body |-> one] : one \in CheckedPurgeOrdersEuEquitiesV1 }
        \cup { [tag |-> PurgeResetEuEquitiesV1Code, body |-> one] : one \in CheckedPurgeResetEuEquitiesV1 }

(***************************************************************************)
(* Firm Packet                                                             *)
(***************************************************************************)

FirmPacket ==
    [ startOfMessage : Sample(2),
      messageLength  : Sample(2),
      matchingUnit   : Sample(1),
      reservedField  : Sample(1),
      sequenceNumber : Sample(4),
      firmMessage    : FirmMessage ]

EncodeFirmPacket(message) ==
    message.startOfMessage
        \o message.messageLength
        \o EncodeUIntLE(message.firmMessage.tag, 2)
        \o message.matchingUnit
        \o message.reservedField
        \o message.sequenceNumber
        \o EncodeFirmMessage(message.firmMessage)

DecodeFirmPacket(bytes) ==
    LET startOfMessage == ReadBytes(bytes, 2) IN IF ~startOfMessage.ok THEN Fail ELSE
    LET messageLength == ReadBytes(startOfMessage.rest, 2) IN IF ~messageLength.ok THEN Fail ELSE
    LET firmMessageType == ReadUIntLE(messageLength.rest, 2) IN IF ~firmMessageType.ok THEN Fail ELSE
    LET matchingUnit == ReadBytes(firmMessageType.rest, 1) IN IF ~matchingUnit.ok THEN Fail ELSE
    LET reservedField == ReadBytes(matchingUnit.rest, 1) IN IF ~reservedField.ok THEN Fail ELSE
    LET sequenceNumber == ReadBytes(reservedField.rest, 4) IN IF ~sequenceNumber.ok THEN Fail ELSE
    LET firmMessage == DecodeFirmMessage(firmMessageType.value, sequenceNumber.rest) IN IF ~firmMessage.ok THEN Fail ELSE
    Ok([ startOfMessage |-> startOfMessage.value,
         messageLength  |-> messageLength.value,
         matchingUnit   |-> matchingUnit.value,
         reservedField  |-> reservedField.value,
         sequenceNumber |-> sequenceNumber.value,
         firmMessage    |-> firmMessage.value ], firmMessage.rest)

ZeroFirmPacket ==
    [ startOfMessage |-> [i \in 1 .. 2 |-> 0],
      messageLength  |-> [i \in 1 .. 2 |-> 0],
      matchingUnit   |-> [i \in 1 .. 1 |-> 0],
      reservedField  |-> [i \in 1 .. 1 |-> 0],
      sequenceNumber |-> [i \in 1 .. 4 |-> 0],
      firmMessage    |-> ZeroFirmMessage ]

(* Firm Packet at zero, then each field in turn at the values it is checked at *)
CheckedFirmPacket ==
    { ZeroFirmPacket }
        \cup { [ZeroFirmPacket EXCEPT !.startOfMessage = one] : one \in Sample(2) }
        \cup { [ZeroFirmPacket EXCEPT !.messageLength = one] : one \in Sample(2) }
        \cup { [ZeroFirmPacket EXCEPT !.matchingUnit = one] : one \in Sample(1) }
        \cup { [ZeroFirmPacket EXCEPT !.reservedField = one] : one \in Sample(1) }
        \cup { [ZeroFirmPacket EXCEPT !.sequenceNumber = one] : one \in Sample(4) }
        \cup { [ZeroFirmPacket EXCEPT !.firmMessage = one] : one \in CheckedFirmMessage }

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

(* Every Login Request Message decodes back to what was encoded, and leaves nothing over *)
RoundTripLoginRequestMessage ==
    \A message \in CheckedLoginRequestMessage :
        LET read == DecodeLoginRequestMessage(EncodeLoginRequestMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Prevent Match decodes back to what was encoded, and leaves nothing over *)
RoundTripPreventMatch ==
    \A message \in CheckedPreventMatch :
        LET read == DecodePreventMatch(EncodePreventMatch(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every New Order Eu Equities V 1 decodes back to what was encoded, and leaves nothing over *)
RoundTripNewOrderEuEquitiesV1 ==
    \A message \in CheckedNewOrderEuEquitiesV1 :
        LET read == DecodeNewOrderEuEquitiesV1(EncodeNewOrderEuEquitiesV1(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Cancel Order Eu Equities V 1 decodes back to what was encoded, and leaves nothing over *)
RoundTripCancelOrderEuEquitiesV1 ==
    \A message \in CheckedCancelOrderEuEquitiesV1 :
        LET read == DecodeCancelOrderEuEquitiesV1(EncodeCancelOrderEuEquitiesV1(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Modify Order Eu Equities V 1 decodes back to what was encoded, and leaves nothing over *)
RoundTripModifyOrderEuEquitiesV1 ==
    \A message \in CheckedModifyOrderEuEquitiesV1 :
        LET read == DecodeModifyOrderEuEquitiesV1(EncodeModifyOrderEuEquitiesV1(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Mass Cancel Inst decodes back to what was encoded, and leaves nothing over *)
RoundTripMassCancelInst ==
    \A message \in CheckedMassCancelInst :
        LET read == DecodeMassCancelInst(EncodeMassCancelInst(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Purge Orders Eu Equities V 1 decodes back to what was encoded, and leaves nothing over *)
RoundTripPurgeOrdersEuEquitiesV1 ==
    \A message \in CheckedPurgeOrdersEuEquitiesV1 :
        LET read == DecodePurgeOrdersEuEquitiesV1(EncodePurgeOrdersEuEquitiesV1(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Purge Reset decodes back to what was encoded, and leaves nothing over *)
RoundTripPurgeReset ==
    \A message \in CheckedPurgeReset :
        LET read == DecodePurgeReset(EncodePurgeReset(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Purge Reset Eu Equities V 1 decodes back to what was encoded, and leaves nothing over *)
RoundTripPurgeResetEuEquitiesV1 ==
    \A message \in CheckedPurgeResetEuEquitiesV1 :
        LET read == DecodePurgeResetEuEquitiesV1(EncodePurgeResetEuEquitiesV1(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Firm Packet decodes back to what was encoded, and leaves nothing over *)
RoundTripFirmPacket ==
    \A message \in CheckedFirmPacket :
        LET read == DecodeFirmPacket(EncodeFirmPacket(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* A Firm Message is selected by the Firm Message Type it is written under *)
SelectsFirmMessage ==
    \A message \in CheckedFirmMessage :
        LET sent == EncodeFirmMessage(message)
            read == DecodeFirmMessage(message.tag, sent)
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

(* Login Request Message laid out: what each field holds, and the bytes the model sends it as *)
LaidLoginRequestMessage ==
    << [ value |-> [ sessionId         |-> Placed(1, 4),
                     sessionSubId      |-> Placed(5, 4),
                     password          |-> Placed(9, 10),
                     replayInstruction |-> Placed(19, 1),
                     unitSequence      |-> <<LaidUnitSequence[1].value, LaidUnitSequence[1].value>> ],
         sent  |-> Placed(1, 19) \o <<2>> \o LaidUnitSequence[1].sent \o LaidUnitSequence[1].sent ] >>

(* Login Request Message writes every byte where the model places it, and reads it from there *)
LayoutLoginRequestMessage ==
    \A at \in DOMAIN LaidLoginRequestMessage :
        LET laid == LaidLoginRequestMessage[at]
            read == DecodeLoginRequestMessage(laid.sent)
        IN  /\ EncodeLoginRequestMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Prevent Match laid out: what each field holds, and the bytes the model sends it as *)
LaidPreventMatch ==
    << [ value |-> [ mtpModifier    |-> Placed(1, 1),
                     uniqueIdLevel  |-> Placed(2, 1),
                     tradingGroupId |-> Placed(3, 1) ],
         sent  |-> Placed(1, 3) ] >>

(* Prevent Match writes every byte where the model places it, and reads it from there *)
LayoutPreventMatch ==
    \A at \in DOMAIN LaidPreventMatch :
        LET laid == LaidPreventMatch[at]
            read == DecodePreventMatch(laid.sent)
        IN  /\ EncodePreventMatch(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* New Order Eu Equities V 1 laid out: what each field holds, and the bytes the model sends it as *)
LaidNewOrderEuEquitiesV1 ==
    << [ value |-> [ clearingFirm          |-> Placed(1, 4),
                     clearingAccount       |-> Placed(5, 4),
                     clOrdId               |-> Placed(9, 20),
                     symbol                |-> Placed(29, 8),
                     price                 |-> Placed(37, 8),
                     orderQty              |-> Placed(45, 4),
                     minQty                |-> Placed(49, 4),
                     maxFloor              |-> Placed(53, 4),
                     pegDifference         |-> Placed(57, 8),
                     expireTime            |-> Placed(65, 8),
                     routingInst2          |-> Placed(73, 2),
                     bookInst              |-> Placed(75, 2),
                     side                  |-> Placed(77, 1),
                     ordType               |-> Placed(78, 1),
                     timeInForce           |-> Placed(79, 1),
                     execInst              |-> Placed(80, 1),
                     extExecInst           |-> Placed(81, 1),
                     displayIndicator      |-> Placed(82, 1),
                     capacity              |-> Placed(83, 1),
                     liquidityProvision    |-> Placed(84, 1),
                     account               |-> Placed(85, 16),
                     clientId              |-> Placed(101, 4),
                     investorId            |-> Placed(105, 4),
                     executorId            |-> Placed(109, 4),
                     riskGroupId           |-> Placed(113, 2),
                     clientQualifiedRole   |-> Placed(115, 1),
                     investorQualifiedRole |-> Placed(116, 1),
                     executorQualifiedRole |-> Placed(117, 1),
                     orderOrigination      |-> Placed(118, 1),
                     algorithmicIndicator  |-> Placed(119, 1),
                     preventMatch          |-> LaidPreventMatch[1].value ],
         sent  |-> Placed(1, 119) \o LaidPreventMatch[1].sent ] >>

(* New Order Eu Equities V 1 writes every byte where the model places it, and reads it from there *)
LayoutNewOrderEuEquitiesV1 ==
    \A at \in DOMAIN LaidNewOrderEuEquitiesV1 :
        LET laid == LaidNewOrderEuEquitiesV1[at]
            read == DecodeNewOrderEuEquitiesV1(laid.sent)
        IN  /\ EncodeNewOrderEuEquitiesV1(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Cancel Order Eu Equities V 1 laid out: what each field holds, and the bytes the model sends it as *)
LaidCancelOrderEuEquitiesV1 ==
    << [ value |-> [ clearingFirm |-> Placed(1, 4),
                     origClOrdId  |-> Placed(5, 20) ],
         sent  |-> Placed(1, 24) ] >>

(* Cancel Order Eu Equities V 1 writes every byte where the model places it, and reads it from there *)
LayoutCancelOrderEuEquitiesV1 ==
    \A at \in DOMAIN LaidCancelOrderEuEquitiesV1 :
        LET laid == LaidCancelOrderEuEquitiesV1[at]
            read == DecodeCancelOrderEuEquitiesV1(laid.sent)
        IN  /\ EncodeCancelOrderEuEquitiesV1(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Modify Order Eu Equities V 1 laid out: what each field holds, and the bytes the model sends it as *)
LaidModifyOrderEuEquitiesV1 ==
    << [ value |-> [ clearingFirm       |-> Placed(1, 4),
                     clOrdId            |-> Placed(5, 20),
                     origClOrdId        |-> Placed(25, 20),
                     symbol             |-> Placed(45, 8),
                     price              |-> Placed(53, 8),
                     expireTime         |-> Placed(61, 8),
                     orderQty           |-> Placed(69, 4),
                     ordType            |-> Placed(73, 1),
                     cancelOrigOnReject |-> Placed(74, 1) ],
         sent  |-> Placed(1, 74) ] >>

(* Modify Order Eu Equities V 1 writes every byte where the model places it, and reads it from there *)
LayoutModifyOrderEuEquitiesV1 ==
    \A at \in DOMAIN LaidModifyOrderEuEquitiesV1 :
        LET laid == LaidModifyOrderEuEquitiesV1[at]
            read == DecodeModifyOrderEuEquitiesV1(laid.sent)
        IN  /\ EncodeModifyOrderEuEquitiesV1(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Mass Cancel Inst laid out: what each field holds, and the bytes the model sends it as *)
LaidMassCancelInst ==
    << [ value |-> [ clearingFirmFilter   |-> Placed(1, 1),
                     acknowledgementStyle |-> Placed(2, 1),
                     lockoutInstruction   |-> Placed(3, 1),
                     instructionDetails   |-> Placed(4, 13) ],
         sent  |-> Placed(1, 16) ] >>

(* Mass Cancel Inst writes every byte where the model places it, and reads it from there *)
LayoutMassCancelInst ==
    \A at \in DOMAIN LaidMassCancelInst :
        LET laid == LaidMassCancelInst[at]
            read == DecodeMassCancelInst(laid.sent)
        IN  /\ EncodeMassCancelInst(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Purge Orders Eu Equities V 1 laid out: what each field holds, and the bytes the model sends it as *)
LaidPurgeOrdersEuEquitiesV1 ==
    << [ value |-> [ massCancelId       |-> Placed(1, 20),
                     massCancelInst     |-> LaidMassCancelInst[1].value,
                     clearingFirm       |-> Placed(37, 4),
                     symbol             |-> Placed(41, 8),
                     targetMatchingUnit |-> Placed(49, 1),
                     riskGroupIdCnt     |-> 50,
                     riskGroupId        |-> Placed(51, 2) ],
         sent  |-> Placed(1, 20) \o LaidMassCancelInst[1].sent \o Placed(37, 13) \o <<50>> \o Placed(51, 2) ] >>

(* Purge Orders Eu Equities V 1 writes every byte where the model places it, and reads it from there *)
LayoutPurgeOrdersEuEquitiesV1 ==
    \A at \in DOMAIN LaidPurgeOrdersEuEquitiesV1 :
        LET laid == LaidPurgeOrdersEuEquitiesV1[at]
            read == DecodePurgeOrdersEuEquitiesV1(laid.sent)
        IN  /\ EncodePurgeOrdersEuEquitiesV1(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Purge Reset laid out: what each field holds, and the bytes the model sends it as *)
LaidPurgeReset ==
    << [ value |-> [ lockoutReset |-> Placed(1, 1) ],
         sent  |-> Placed(1, 1) ] >>

(* Purge Reset writes every byte where the model places it, and reads it from there *)
LayoutPurgeReset ==
    \A at \in DOMAIN LaidPurgeReset :
        LET laid == LaidPurgeReset[at]
            read == DecodePurgeReset(laid.sent)
        IN  /\ EncodePurgeReset(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Purge Reset Eu Equities V 1 laid out: what each field holds, and the bytes the model sends it as *)
LaidPurgeResetEuEquitiesV1 ==
    << [ value |-> [ purgeResetId       |-> Placed(1, 16),
                     purgeReset         |-> LaidPurgeReset[1].value,
                     clearingFirm       |-> Placed(18, 4),
                     symbol             |-> Placed(22, 8),
                     targetMatchingUnit |-> Placed(30, 1),
                     riskGroupId        |-> Placed(31, 2) ],
         sent  |-> Placed(1, 16) \o LaidPurgeReset[1].sent \o Placed(18, 15) ] >>

(* Purge Reset Eu Equities V 1 writes every byte where the model places it, and reads it from there *)
LayoutPurgeResetEuEquitiesV1 ==
    \A at \in DOMAIN LaidPurgeResetEuEquitiesV1 :
        LET laid == LaidPurgeResetEuEquitiesV1[at]
            read == DecodePurgeResetEuEquitiesV1(laid.sent)
        IN  /\ EncodePurgeResetEuEquitiesV1(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Firm Packet laid out: what each field holds, and the bytes the model sends it as *)
LaidFirmPacket ==
    LET first ==
            [ startOfMessage |-> Placed(1, 2),
              messageLength  |-> Placed(3, 2),
              matchingUnit   |-> Placed(7, 1),
              reservedField  |-> Placed(8, 1),
              sequenceNumber |-> Placed(9, 4),
              firmMessage    |-> [tag |-> LoginRequestMessageCode, body |-> LaidLoginRequestMessage[1].value] ]
    IN
    << [ value |-> first,
         sent  |-> Placed(1, 4) \o <<1, 0>> \o Placed(7, 6) \o LaidLoginRequestMessage[1].sent ],
       [ value |-> [first EXCEPT !.firmMessage = [tag |-> LogoutRequestCode, body |-> [empty |-> 0]]],
         sent  |-> Placed(1, 4) \o <<2, 0>> \o Placed(7, 6) ],
       [ value |-> [first EXCEPT !.firmMessage = [tag |-> ClientHeartbeatCode, body |-> [empty |-> 0]]],
         sent  |-> Placed(1, 4) \o <<3, 0>> \o Placed(7, 6) ],
       [ value |-> [first EXCEPT !.firmMessage = [tag |-> NewOrderEuEquitiesV1Code, body |-> LaidNewOrderEuEquitiesV1[1].value]],
         sent  |-> Placed(1, 4) \o <<89, 27>> \o Placed(7, 6) \o LaidNewOrderEuEquitiesV1[1].sent ],
       [ value |-> [first EXCEPT !.firmMessage = [tag |-> CancelOrderEuEquitiesV1Code, body |-> LaidCancelOrderEuEquitiesV1[1].value]],
         sent  |-> Placed(1, 4) \o <<91, 27>> \o Placed(7, 6) \o LaidCancelOrderEuEquitiesV1[1].sent ],
       [ value |-> [first EXCEPT !.firmMessage = [tag |-> ModifyOrderEuEquitiesV1Code, body |-> LaidModifyOrderEuEquitiesV1[1].value]],
         sent  |-> Placed(1, 4) \o <<90, 27>> \o Placed(7, 6) \o LaidModifyOrderEuEquitiesV1[1].sent ],
       [ value |-> [first EXCEPT !.firmMessage = [tag |-> PurgeOrdersEuEquitiesV1Code, body |-> LaidPurgeOrdersEuEquitiesV1[1].value]],
         sent  |-> Placed(1, 4) \o <<92, 27>> \o Placed(7, 6) \o LaidPurgeOrdersEuEquitiesV1[1].sent ],
       [ value |-> [first EXCEPT !.firmMessage = [tag |-> PurgeResetEuEquitiesV1Code, body |-> LaidPurgeResetEuEquitiesV1[1].value]],
         sent  |-> Placed(1, 4) \o <<93, 27>> \o Placed(7, 6) \o LaidPurgeResetEuEquitiesV1[1].sent ] >>

(* Firm Packet writes every byte where the model places it, and reads it from there *)
LayoutFirmPacket ==
    \A at \in DOMAIN LaidFirmPacket :
        LET laid == LaidFirmPacket[at]
            read == DecodeFirmPacket(laid.sent)
        IN  /\ EncodeFirmPacket(laid.value) = laid.sent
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

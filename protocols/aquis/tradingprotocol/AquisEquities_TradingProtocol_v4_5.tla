---------------- MODULE AquisEquities_TradingProtocol_v4_5 -----------------
(***************************************************************************)
(* Aquis Exchange Aquis Trading Protocol v4.5                              *)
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
(* Login Message: 40 bytes                                                 *)
(***************************************************************************)

LoginMessage ==
    [ protocolVersion   : Sample(2),
      senderId          : Sample(16),
      password          : Sample(16),
      inactivityTimeout : Sample(2),
      atpSeqNo          : Sample(4) ]

EncodeLoginMessage(message) ==
    message.protocolVersion
        \o message.senderId
        \o message.password
        \o message.inactivityTimeout
        \o message.atpSeqNo

DecodeLoginMessage(bytes) ==
    LET protocolVersion == ReadBytes(bytes, 2) IN IF ~protocolVersion.ok THEN Fail ELSE
    LET senderId == ReadBytes(protocolVersion.rest, 16) IN IF ~senderId.ok THEN Fail ELSE
    LET password == ReadBytes(senderId.rest, 16) IN IF ~password.ok THEN Fail ELSE
    LET inactivityTimeout == ReadBytes(password.rest, 2) IN IF ~inactivityTimeout.ok THEN Fail ELSE
    LET atpSeqNo == ReadBytes(inactivityTimeout.rest, 4) IN IF ~atpSeqNo.ok THEN Fail ELSE
    Ok([ protocolVersion   |-> protocolVersion.value,
         senderId          |-> senderId.value,
         password          |-> password.value,
         inactivityTimeout |-> inactivityTimeout.value,
         atpSeqNo          |-> atpSeqNo.value ], atpSeqNo.rest)

ZeroLoginMessage ==
    [ protocolVersion   |-> [i \in 1 .. 2 |-> 0],
      senderId          |-> [i \in 1 .. 16 |-> 0],
      password          |-> [i \in 1 .. 16 |-> 0],
      inactivityTimeout |-> [i \in 1 .. 2 |-> 0],
      atpSeqNo          |-> [i \in 1 .. 4 |-> 0] ]

(* Login Message at zero, then each field in turn at the values it is checked at *)
CheckedLoginMessage ==
    { ZeroLoginMessage }
        \cup { [ZeroLoginMessage EXCEPT !.protocolVersion = one] : one \in Sample(2) }
        \cup { [ZeroLoginMessage EXCEPT !.senderId = one] : one \in Sample(16) }
        \cup { [ZeroLoginMessage EXCEPT !.password = one] : one \in Sample(16) }
        \cup { [ZeroLoginMessage EXCEPT !.inactivityTimeout = one] : one \in Sample(2) }
        \cup { [ZeroLoginMessage EXCEPT !.atpSeqNo = one] : one \in Sample(4) }

(***************************************************************************)
(* Login Response Message: 5 bytes                                         *)
(***************************************************************************)

LoginResponseMessage ==
    [ resultCode  : Sample(1),
      clientSeqNo : Sample(4) ]

EncodeLoginResponseMessage(message) ==
    message.resultCode
        \o message.clientSeqNo

DecodeLoginResponseMessage(bytes) ==
    LET resultCode == ReadBytes(bytes, 1) IN IF ~resultCode.ok THEN Fail ELSE
    LET clientSeqNo == ReadBytes(resultCode.rest, 4) IN IF ~clientSeqNo.ok THEN Fail ELSE
    Ok([ resultCode  |-> resultCode.value,
         clientSeqNo |-> clientSeqNo.value ], clientSeqNo.rest)

ZeroLoginResponseMessage ==
    [ resultCode  |-> [i \in 1 .. 1 |-> 0],
      clientSeqNo |-> [i \in 1 .. 4 |-> 0] ]

(* Login Response Message at zero, then each field in turn at the values it is checked at *)
CheckedLoginResponseMessage ==
    { ZeroLoginResponseMessage }
        \cup { [ZeroLoginResponseMessage EXCEPT !.resultCode = one] : one \in Sample(1) }
        \cup { [ZeroLoginResponseMessage EXCEPT !.clientSeqNo = one] : one \in Sample(4) }

(***************************************************************************)
(* Logout Message: 33 bytes                                                *)
(***************************************************************************)

LogoutMessage ==
    [ logoutReasonCode : Sample(1),
      reasonText       : Sample(32) ]

EncodeLogoutMessage(message) ==
    message.logoutReasonCode
        \o message.reasonText

DecodeLogoutMessage(bytes) ==
    LET logoutReasonCode == ReadBytes(bytes, 1) IN IF ~logoutReasonCode.ok THEN Fail ELSE
    LET reasonText == ReadBytes(logoutReasonCode.rest, 32) IN IF ~reasonText.ok THEN Fail ELSE
    Ok([ logoutReasonCode |-> logoutReasonCode.value,
         reasonText       |-> reasonText.value ], reasonText.rest)

ZeroLogoutMessage ==
    [ logoutReasonCode |-> [i \in 1 .. 1 |-> 0],
      reasonText       |-> [i \in 1 .. 32 |-> 0] ]

(* Logout Message at zero, then each field in turn at the values it is checked at *)
CheckedLogoutMessage ==
    { ZeroLogoutMessage }
        \cup { [ZeroLogoutMessage EXCEPT !.logoutReasonCode = one] : one \in Sample(1) }
        \cup { [ZeroLogoutMessage EXCEPT !.reasonText = one] : one \in Sample(32) }

(***************************************************************************)
(* Order Add Message: 43 bytes                                             *)
(***************************************************************************)

OrderAddMessage ==
    [ securityIdShort : Sample(2),
      orderType       : Sample(1),
      timeInForce     : Sample(1),
      side            : Sample(1),
      quantity        : Sample(4),
      price           : Sample(8),
      orderCapacity   : Sample(1),
      account         : Sample(1),
      userTag         : Sample(8),
      flags           : Sample(1),
      tableSelect1    : Sample(1),
      shortCode1      : Sample(4),
      tableSelect2    : Sample(1),
      shortCode2      : Sample(4),
      tableSelect3    : Sample(1),
      shortCode3      : Sample(4) ]

EncodeOrderAddMessage(message) ==
    message.securityIdShort
        \o message.orderType
        \o message.timeInForce
        \o message.side
        \o message.quantity
        \o message.price
        \o message.orderCapacity
        \o message.account
        \o message.userTag
        \o message.flags
        \o message.tableSelect1
        \o message.shortCode1
        \o message.tableSelect2
        \o message.shortCode2
        \o message.tableSelect3
        \o message.shortCode3

DecodeOrderAddMessage(bytes) ==
    LET securityIdShort == ReadBytes(bytes, 2) IN IF ~securityIdShort.ok THEN Fail ELSE
    LET orderType == ReadBytes(securityIdShort.rest, 1) IN IF ~orderType.ok THEN Fail ELSE
    LET timeInForce == ReadBytes(orderType.rest, 1) IN IF ~timeInForce.ok THEN Fail ELSE
    LET side == ReadBytes(timeInForce.rest, 1) IN IF ~side.ok THEN Fail ELSE
    LET quantity == ReadBytes(side.rest, 4) IN IF ~quantity.ok THEN Fail ELSE
    LET price == ReadBytes(quantity.rest, 8) IN IF ~price.ok THEN Fail ELSE
    LET orderCapacity == ReadBytes(price.rest, 1) IN IF ~orderCapacity.ok THEN Fail ELSE
    LET account == ReadBytes(orderCapacity.rest, 1) IN IF ~account.ok THEN Fail ELSE
    LET userTag == ReadBytes(account.rest, 8) IN IF ~userTag.ok THEN Fail ELSE
    LET flags == ReadBytes(userTag.rest, 1) IN IF ~flags.ok THEN Fail ELSE
    LET tableSelect1 == ReadBytes(flags.rest, 1) IN IF ~tableSelect1.ok THEN Fail ELSE
    LET shortCode1 == ReadBytes(tableSelect1.rest, 4) IN IF ~shortCode1.ok THEN Fail ELSE
    LET tableSelect2 == ReadBytes(shortCode1.rest, 1) IN IF ~tableSelect2.ok THEN Fail ELSE
    LET shortCode2 == ReadBytes(tableSelect2.rest, 4) IN IF ~shortCode2.ok THEN Fail ELSE
    LET tableSelect3 == ReadBytes(shortCode2.rest, 1) IN IF ~tableSelect3.ok THEN Fail ELSE
    LET shortCode3 == ReadBytes(tableSelect3.rest, 4) IN IF ~shortCode3.ok THEN Fail ELSE
    Ok([ securityIdShort |-> securityIdShort.value,
         orderType       |-> orderType.value,
         timeInForce     |-> timeInForce.value,
         side            |-> side.value,
         quantity        |-> quantity.value,
         price           |-> price.value,
         orderCapacity   |-> orderCapacity.value,
         account         |-> account.value,
         userTag         |-> userTag.value,
         flags           |-> flags.value,
         tableSelect1    |-> tableSelect1.value,
         shortCode1      |-> shortCode1.value,
         tableSelect2    |-> tableSelect2.value,
         shortCode2      |-> shortCode2.value,
         tableSelect3    |-> tableSelect3.value,
         shortCode3      |-> shortCode3.value ], shortCode3.rest)

ZeroOrderAddMessage ==
    [ securityIdShort |-> [i \in 1 .. 2 |-> 0],
      orderType       |-> [i \in 1 .. 1 |-> 0],
      timeInForce     |-> [i \in 1 .. 1 |-> 0],
      side            |-> [i \in 1 .. 1 |-> 0],
      quantity        |-> [i \in 1 .. 4 |-> 0],
      price           |-> [i \in 1 .. 8 |-> 0],
      orderCapacity   |-> [i \in 1 .. 1 |-> 0],
      account         |-> [i \in 1 .. 1 |-> 0],
      userTag         |-> [i \in 1 .. 8 |-> 0],
      flags           |-> [i \in 1 .. 1 |-> 0],
      tableSelect1    |-> [i \in 1 .. 1 |-> 0],
      shortCode1      |-> [i \in 1 .. 4 |-> 0],
      tableSelect2    |-> [i \in 1 .. 1 |-> 0],
      shortCode2      |-> [i \in 1 .. 4 |-> 0],
      tableSelect3    |-> [i \in 1 .. 1 |-> 0],
      shortCode3      |-> [i \in 1 .. 4 |-> 0] ]

(* Order Add Message at zero, then each field in turn at the values it is checked at *)
CheckedOrderAddMessage ==
    { ZeroOrderAddMessage }
        \cup { [ZeroOrderAddMessage EXCEPT !.securityIdShort = one] : one \in Sample(2) }
        \cup { [ZeroOrderAddMessage EXCEPT !.orderType = one] : one \in Sample(1) }
        \cup { [ZeroOrderAddMessage EXCEPT !.timeInForce = one] : one \in Sample(1) }
        \cup { [ZeroOrderAddMessage EXCEPT !.side = one] : one \in Sample(1) }
        \cup { [ZeroOrderAddMessage EXCEPT !.quantity = one] : one \in Sample(4) }
        \cup { [ZeroOrderAddMessage EXCEPT !.price = one] : one \in Sample(8) }
        \cup { [ZeroOrderAddMessage EXCEPT !.orderCapacity = one] : one \in Sample(1) }
        \cup { [ZeroOrderAddMessage EXCEPT !.account = one] : one \in Sample(1) }
        \cup { [ZeroOrderAddMessage EXCEPT !.userTag = one] : one \in Sample(8) }
        \cup { [ZeroOrderAddMessage EXCEPT !.flags = one] : one \in Sample(1) }
        \cup { [ZeroOrderAddMessage EXCEPT !.tableSelect1 = one] : one \in Sample(1) }
        \cup { [ZeroOrderAddMessage EXCEPT !.shortCode1 = one] : one \in Sample(4) }
        \cup { [ZeroOrderAddMessage EXCEPT !.tableSelect2 = one] : one \in Sample(1) }
        \cup { [ZeroOrderAddMessage EXCEPT !.shortCode2 = one] : one \in Sample(4) }
        \cup { [ZeroOrderAddMessage EXCEPT !.tableSelect3 = one] : one \in Sample(1) }
        \cup { [ZeroOrderAddMessage EXCEPT !.shortCode3 = one] : one \in Sample(4) }

(***************************************************************************)
(* Order Add Extended Message: 88 bytes                                    *)
(***************************************************************************)

OrderAddExtendedMessage ==
    [ securityIdShort    : Sample(2),
      orderType          : Sample(1),
      timeInForce        : Sample(1),
      side               : Sample(1),
      quantity           : Sample(4),
      price              : Sample(8),
      orderCapacity      : Sample(1),
      account            : Sample(1),
      userTag            : Sample(8),
      flags              : Sample(1),
      tableSelect1       : Sample(1),
      shortCode1         : Sample(4),
      tableSelect2       : Sample(1),
      shortCode2         : Sample(4),
      tableSelect3       : Sample(1),
      shortCode3         : Sample(4),
      displayQuantity    : Sample(4),
      minQty             : Sample(4),
      extendedOrderFlags : Sample(1),
      reserved8          : Sample(8),
      designatedOrderId  : Sample(8),
      reserved2          : Sample(2),
      pegDifference      : Sample(8),
      displayLowQty      : Sample(4),
      displayHighQty     : Sample(4),
      orderFlags2        : Sample(2) ]

EncodeOrderAddExtendedMessage(message) ==
    message.securityIdShort
        \o message.orderType
        \o message.timeInForce
        \o message.side
        \o message.quantity
        \o message.price
        \o message.orderCapacity
        \o message.account
        \o message.userTag
        \o message.flags
        \o message.tableSelect1
        \o message.shortCode1
        \o message.tableSelect2
        \o message.shortCode2
        \o message.tableSelect3
        \o message.shortCode3
        \o message.displayQuantity
        \o message.minQty
        \o message.extendedOrderFlags
        \o message.reserved8
        \o message.designatedOrderId
        \o message.reserved2
        \o message.pegDifference
        \o message.displayLowQty
        \o message.displayHighQty
        \o message.orderFlags2

DecodeOrderAddExtendedMessage(bytes) ==
    LET securityIdShort == ReadBytes(bytes, 2) IN IF ~securityIdShort.ok THEN Fail ELSE
    LET orderType == ReadBytes(securityIdShort.rest, 1) IN IF ~orderType.ok THEN Fail ELSE
    LET timeInForce == ReadBytes(orderType.rest, 1) IN IF ~timeInForce.ok THEN Fail ELSE
    LET side == ReadBytes(timeInForce.rest, 1) IN IF ~side.ok THEN Fail ELSE
    LET quantity == ReadBytes(side.rest, 4) IN IF ~quantity.ok THEN Fail ELSE
    LET price == ReadBytes(quantity.rest, 8) IN IF ~price.ok THEN Fail ELSE
    LET orderCapacity == ReadBytes(price.rest, 1) IN IF ~orderCapacity.ok THEN Fail ELSE
    LET account == ReadBytes(orderCapacity.rest, 1) IN IF ~account.ok THEN Fail ELSE
    LET userTag == ReadBytes(account.rest, 8) IN IF ~userTag.ok THEN Fail ELSE
    LET flags == ReadBytes(userTag.rest, 1) IN IF ~flags.ok THEN Fail ELSE
    LET tableSelect1 == ReadBytes(flags.rest, 1) IN IF ~tableSelect1.ok THEN Fail ELSE
    LET shortCode1 == ReadBytes(tableSelect1.rest, 4) IN IF ~shortCode1.ok THEN Fail ELSE
    LET tableSelect2 == ReadBytes(shortCode1.rest, 1) IN IF ~tableSelect2.ok THEN Fail ELSE
    LET shortCode2 == ReadBytes(tableSelect2.rest, 4) IN IF ~shortCode2.ok THEN Fail ELSE
    LET tableSelect3 == ReadBytes(shortCode2.rest, 1) IN IF ~tableSelect3.ok THEN Fail ELSE
    LET shortCode3 == ReadBytes(tableSelect3.rest, 4) IN IF ~shortCode3.ok THEN Fail ELSE
    LET displayQuantity == ReadBytes(shortCode3.rest, 4) IN IF ~displayQuantity.ok THEN Fail ELSE
    LET minQty == ReadBytes(displayQuantity.rest, 4) IN IF ~minQty.ok THEN Fail ELSE
    LET extendedOrderFlags == ReadBytes(minQty.rest, 1) IN IF ~extendedOrderFlags.ok THEN Fail ELSE
    LET reserved8 == ReadBytes(extendedOrderFlags.rest, 8) IN IF ~reserved8.ok THEN Fail ELSE
    LET designatedOrderId == ReadBytes(reserved8.rest, 8) IN IF ~designatedOrderId.ok THEN Fail ELSE
    LET reserved2 == ReadBytes(designatedOrderId.rest, 2) IN IF ~reserved2.ok THEN Fail ELSE
    LET pegDifference == ReadBytes(reserved2.rest, 8) IN IF ~pegDifference.ok THEN Fail ELSE
    LET displayLowQty == ReadBytes(pegDifference.rest, 4) IN IF ~displayLowQty.ok THEN Fail ELSE
    LET displayHighQty == ReadBytes(displayLowQty.rest, 4) IN IF ~displayHighQty.ok THEN Fail ELSE
    LET orderFlags2 == ReadBytes(displayHighQty.rest, 2) IN IF ~orderFlags2.ok THEN Fail ELSE
    Ok([ securityIdShort    |-> securityIdShort.value,
         orderType          |-> orderType.value,
         timeInForce        |-> timeInForce.value,
         side               |-> side.value,
         quantity           |-> quantity.value,
         price              |-> price.value,
         orderCapacity      |-> orderCapacity.value,
         account            |-> account.value,
         userTag            |-> userTag.value,
         flags              |-> flags.value,
         tableSelect1       |-> tableSelect1.value,
         shortCode1         |-> shortCode1.value,
         tableSelect2       |-> tableSelect2.value,
         shortCode2         |-> shortCode2.value,
         tableSelect3       |-> tableSelect3.value,
         shortCode3         |-> shortCode3.value,
         displayQuantity    |-> displayQuantity.value,
         minQty             |-> minQty.value,
         extendedOrderFlags |-> extendedOrderFlags.value,
         reserved8          |-> reserved8.value,
         designatedOrderId  |-> designatedOrderId.value,
         reserved2          |-> reserved2.value,
         pegDifference      |-> pegDifference.value,
         displayLowQty      |-> displayLowQty.value,
         displayHighQty     |-> displayHighQty.value,
         orderFlags2        |-> orderFlags2.value ], orderFlags2.rest)

ZeroOrderAddExtendedMessage ==
    [ securityIdShort    |-> [i \in 1 .. 2 |-> 0],
      orderType          |-> [i \in 1 .. 1 |-> 0],
      timeInForce        |-> [i \in 1 .. 1 |-> 0],
      side               |-> [i \in 1 .. 1 |-> 0],
      quantity           |-> [i \in 1 .. 4 |-> 0],
      price              |-> [i \in 1 .. 8 |-> 0],
      orderCapacity      |-> [i \in 1 .. 1 |-> 0],
      account            |-> [i \in 1 .. 1 |-> 0],
      userTag            |-> [i \in 1 .. 8 |-> 0],
      flags              |-> [i \in 1 .. 1 |-> 0],
      tableSelect1       |-> [i \in 1 .. 1 |-> 0],
      shortCode1         |-> [i \in 1 .. 4 |-> 0],
      tableSelect2       |-> [i \in 1 .. 1 |-> 0],
      shortCode2         |-> [i \in 1 .. 4 |-> 0],
      tableSelect3       |-> [i \in 1 .. 1 |-> 0],
      shortCode3         |-> [i \in 1 .. 4 |-> 0],
      displayQuantity    |-> [i \in 1 .. 4 |-> 0],
      minQty             |-> [i \in 1 .. 4 |-> 0],
      extendedOrderFlags |-> [i \in 1 .. 1 |-> 0],
      reserved8          |-> [i \in 1 .. 8 |-> 0],
      designatedOrderId  |-> [i \in 1 .. 8 |-> 0],
      reserved2          |-> [i \in 1 .. 2 |-> 0],
      pegDifference      |-> [i \in 1 .. 8 |-> 0],
      displayLowQty      |-> [i \in 1 .. 4 |-> 0],
      displayHighQty     |-> [i \in 1 .. 4 |-> 0],
      orderFlags2        |-> [i \in 1 .. 2 |-> 0] ]

(* Order Add Extended Message at zero, then each field in turn at the values it is checked at *)
CheckedOrderAddExtendedMessage ==
    { ZeroOrderAddExtendedMessage }
        \cup { [ZeroOrderAddExtendedMessage EXCEPT !.securityIdShort = one] : one \in Sample(2) }
        \cup { [ZeroOrderAddExtendedMessage EXCEPT !.orderType = one] : one \in Sample(1) }
        \cup { [ZeroOrderAddExtendedMessage EXCEPT !.timeInForce = one] : one \in Sample(1) }
        \cup { [ZeroOrderAddExtendedMessage EXCEPT !.side = one] : one \in Sample(1) }
        \cup { [ZeroOrderAddExtendedMessage EXCEPT !.quantity = one] : one \in Sample(4) }
        \cup { [ZeroOrderAddExtendedMessage EXCEPT !.price = one] : one \in Sample(8) }
        \cup { [ZeroOrderAddExtendedMessage EXCEPT !.orderCapacity = one] : one \in Sample(1) }
        \cup { [ZeroOrderAddExtendedMessage EXCEPT !.account = one] : one \in Sample(1) }
        \cup { [ZeroOrderAddExtendedMessage EXCEPT !.userTag = one] : one \in Sample(8) }
        \cup { [ZeroOrderAddExtendedMessage EXCEPT !.flags = one] : one \in Sample(1) }
        \cup { [ZeroOrderAddExtendedMessage EXCEPT !.tableSelect1 = one] : one \in Sample(1) }
        \cup { [ZeroOrderAddExtendedMessage EXCEPT !.shortCode1 = one] : one \in Sample(4) }
        \cup { [ZeroOrderAddExtendedMessage EXCEPT !.tableSelect2 = one] : one \in Sample(1) }
        \cup { [ZeroOrderAddExtendedMessage EXCEPT !.shortCode2 = one] : one \in Sample(4) }
        \cup { [ZeroOrderAddExtendedMessage EXCEPT !.tableSelect3 = one] : one \in Sample(1) }
        \cup { [ZeroOrderAddExtendedMessage EXCEPT !.shortCode3 = one] : one \in Sample(4) }
        \cup { [ZeroOrderAddExtendedMessage EXCEPT !.displayQuantity = one] : one \in Sample(4) }
        \cup { [ZeroOrderAddExtendedMessage EXCEPT !.minQty = one] : one \in Sample(4) }
        \cup { [ZeroOrderAddExtendedMessage EXCEPT !.extendedOrderFlags = one] : one \in Sample(1) }
        \cup { [ZeroOrderAddExtendedMessage EXCEPT !.reserved8 = one] : one \in Sample(8) }
        \cup { [ZeroOrderAddExtendedMessage EXCEPT !.designatedOrderId = one] : one \in Sample(8) }
        \cup { [ZeroOrderAddExtendedMessage EXCEPT !.reserved2 = one] : one \in Sample(2) }
        \cup { [ZeroOrderAddExtendedMessage EXCEPT !.pegDifference = one] : one \in Sample(8) }
        \cup { [ZeroOrderAddExtendedMessage EXCEPT !.displayLowQty = one] : one \in Sample(4) }
        \cup { [ZeroOrderAddExtendedMessage EXCEPT !.displayHighQty = one] : one \in Sample(4) }
        \cup { [ZeroOrderAddExtendedMessage EXCEPT !.orderFlags2 = one] : one \in Sample(2) }

(***************************************************************************)
(* Order Cancel Message: 28 bytes                                          *)
(***************************************************************************)

OrderCancelMessage ==
    [ orderRef     : Sample(4),
      userTag      : Sample(8),
      flags        : Sample(1),
      tableSelect1 : Sample(1),
      shortCode1   : Sample(4),
      tableSelect2 : Sample(1),
      shortCode2   : Sample(4),
      tableSelect3 : Sample(1),
      shortCode3   : Sample(4) ]

EncodeOrderCancelMessage(message) ==
    message.orderRef
        \o message.userTag
        \o message.flags
        \o message.tableSelect1
        \o message.shortCode1
        \o message.tableSelect2
        \o message.shortCode2
        \o message.tableSelect3
        \o message.shortCode3

DecodeOrderCancelMessage(bytes) ==
    LET orderRef == ReadBytes(bytes, 4) IN IF ~orderRef.ok THEN Fail ELSE
    LET userTag == ReadBytes(orderRef.rest, 8) IN IF ~userTag.ok THEN Fail ELSE
    LET flags == ReadBytes(userTag.rest, 1) IN IF ~flags.ok THEN Fail ELSE
    LET tableSelect1 == ReadBytes(flags.rest, 1) IN IF ~tableSelect1.ok THEN Fail ELSE
    LET shortCode1 == ReadBytes(tableSelect1.rest, 4) IN IF ~shortCode1.ok THEN Fail ELSE
    LET tableSelect2 == ReadBytes(shortCode1.rest, 1) IN IF ~tableSelect2.ok THEN Fail ELSE
    LET shortCode2 == ReadBytes(tableSelect2.rest, 4) IN IF ~shortCode2.ok THEN Fail ELSE
    LET tableSelect3 == ReadBytes(shortCode2.rest, 1) IN IF ~tableSelect3.ok THEN Fail ELSE
    LET shortCode3 == ReadBytes(tableSelect3.rest, 4) IN IF ~shortCode3.ok THEN Fail ELSE
    Ok([ orderRef     |-> orderRef.value,
         userTag      |-> userTag.value,
         flags        |-> flags.value,
         tableSelect1 |-> tableSelect1.value,
         shortCode1   |-> shortCode1.value,
         tableSelect2 |-> tableSelect2.value,
         shortCode2   |-> shortCode2.value,
         tableSelect3 |-> tableSelect3.value,
         shortCode3   |-> shortCode3.value ], shortCode3.rest)

ZeroOrderCancelMessage ==
    [ orderRef     |-> [i \in 1 .. 4 |-> 0],
      userTag      |-> [i \in 1 .. 8 |-> 0],
      flags        |-> [i \in 1 .. 1 |-> 0],
      tableSelect1 |-> [i \in 1 .. 1 |-> 0],
      shortCode1   |-> [i \in 1 .. 4 |-> 0],
      tableSelect2 |-> [i \in 1 .. 1 |-> 0],
      shortCode2   |-> [i \in 1 .. 4 |-> 0],
      tableSelect3 |-> [i \in 1 .. 1 |-> 0],
      shortCode3   |-> [i \in 1 .. 4 |-> 0] ]

(* Order Cancel Message at zero, then each field in turn at the values it is checked at *)
CheckedOrderCancelMessage ==
    { ZeroOrderCancelMessage }
        \cup { [ZeroOrderCancelMessage EXCEPT !.orderRef = one] : one \in Sample(4) }
        \cup { [ZeroOrderCancelMessage EXCEPT !.userTag = one] : one \in Sample(8) }
        \cup { [ZeroOrderCancelMessage EXCEPT !.flags = one] : one \in Sample(1) }
        \cup { [ZeroOrderCancelMessage EXCEPT !.tableSelect1 = one] : one \in Sample(1) }
        \cup { [ZeroOrderCancelMessage EXCEPT !.shortCode1 = one] : one \in Sample(4) }
        \cup { [ZeroOrderCancelMessage EXCEPT !.tableSelect2 = one] : one \in Sample(1) }
        \cup { [ZeroOrderCancelMessage EXCEPT !.shortCode2 = one] : one \in Sample(4) }
        \cup { [ZeroOrderCancelMessage EXCEPT !.tableSelect3 = one] : one \in Sample(1) }
        \cup { [ZeroOrderCancelMessage EXCEPT !.shortCode3 = one] : one \in Sample(4) }

(***************************************************************************)
(* Order Modify Message: 41 bytes                                          *)
(***************************************************************************)

OrderModifyMessage ==
    [ orderRef      : Sample(4),
      price         : Sample(8),
      quantity      : Sample(4),
      userTag       : Sample(8),
      flags         : Sample(1),
      tableSelect1  : Sample(1),
      shortCode1    : Sample(4),
      tableSelect2  : Sample(1),
      shortCode2    : Sample(4),
      tableSelect3  : Sample(1),
      shortCode3    : Sample(4),
      orderCapacity : Sample(1) ]

EncodeOrderModifyMessage(message) ==
    message.orderRef
        \o message.price
        \o message.quantity
        \o message.userTag
        \o message.flags
        \o message.tableSelect1
        \o message.shortCode1
        \o message.tableSelect2
        \o message.shortCode2
        \o message.tableSelect3
        \o message.shortCode3
        \o message.orderCapacity

DecodeOrderModifyMessage(bytes) ==
    LET orderRef == ReadBytes(bytes, 4) IN IF ~orderRef.ok THEN Fail ELSE
    LET price == ReadBytes(orderRef.rest, 8) IN IF ~price.ok THEN Fail ELSE
    LET quantity == ReadBytes(price.rest, 4) IN IF ~quantity.ok THEN Fail ELSE
    LET userTag == ReadBytes(quantity.rest, 8) IN IF ~userTag.ok THEN Fail ELSE
    LET flags == ReadBytes(userTag.rest, 1) IN IF ~flags.ok THEN Fail ELSE
    LET tableSelect1 == ReadBytes(flags.rest, 1) IN IF ~tableSelect1.ok THEN Fail ELSE
    LET shortCode1 == ReadBytes(tableSelect1.rest, 4) IN IF ~shortCode1.ok THEN Fail ELSE
    LET tableSelect2 == ReadBytes(shortCode1.rest, 1) IN IF ~tableSelect2.ok THEN Fail ELSE
    LET shortCode2 == ReadBytes(tableSelect2.rest, 4) IN IF ~shortCode2.ok THEN Fail ELSE
    LET tableSelect3 == ReadBytes(shortCode2.rest, 1) IN IF ~tableSelect3.ok THEN Fail ELSE
    LET shortCode3 == ReadBytes(tableSelect3.rest, 4) IN IF ~shortCode3.ok THEN Fail ELSE
    LET orderCapacity == ReadBytes(shortCode3.rest, 1) IN IF ~orderCapacity.ok THEN Fail ELSE
    Ok([ orderRef      |-> orderRef.value,
         price         |-> price.value,
         quantity      |-> quantity.value,
         userTag       |-> userTag.value,
         flags         |-> flags.value,
         tableSelect1  |-> tableSelect1.value,
         shortCode1    |-> shortCode1.value,
         tableSelect2  |-> tableSelect2.value,
         shortCode2    |-> shortCode2.value,
         tableSelect3  |-> tableSelect3.value,
         shortCode3    |-> shortCode3.value,
         orderCapacity |-> orderCapacity.value ], orderCapacity.rest)

ZeroOrderModifyMessage ==
    [ orderRef      |-> [i \in 1 .. 4 |-> 0],
      price         |-> [i \in 1 .. 8 |-> 0],
      quantity      |-> [i \in 1 .. 4 |-> 0],
      userTag       |-> [i \in 1 .. 8 |-> 0],
      flags         |-> [i \in 1 .. 1 |-> 0],
      tableSelect1  |-> [i \in 1 .. 1 |-> 0],
      shortCode1    |-> [i \in 1 .. 4 |-> 0],
      tableSelect2  |-> [i \in 1 .. 1 |-> 0],
      shortCode2    |-> [i \in 1 .. 4 |-> 0],
      tableSelect3  |-> [i \in 1 .. 1 |-> 0],
      shortCode3    |-> [i \in 1 .. 4 |-> 0],
      orderCapacity |-> [i \in 1 .. 1 |-> 0] ]

(* Order Modify Message at zero, then each field in turn at the values it is checked at *)
CheckedOrderModifyMessage ==
    { ZeroOrderModifyMessage }
        \cup { [ZeroOrderModifyMessage EXCEPT !.orderRef = one] : one \in Sample(4) }
        \cup { [ZeroOrderModifyMessage EXCEPT !.price = one] : one \in Sample(8) }
        \cup { [ZeroOrderModifyMessage EXCEPT !.quantity = one] : one \in Sample(4) }
        \cup { [ZeroOrderModifyMessage EXCEPT !.userTag = one] : one \in Sample(8) }
        \cup { [ZeroOrderModifyMessage EXCEPT !.flags = one] : one \in Sample(1) }
        \cup { [ZeroOrderModifyMessage EXCEPT !.tableSelect1 = one] : one \in Sample(1) }
        \cup { [ZeroOrderModifyMessage EXCEPT !.shortCode1 = one] : one \in Sample(4) }
        \cup { [ZeroOrderModifyMessage EXCEPT !.tableSelect2 = one] : one \in Sample(1) }
        \cup { [ZeroOrderModifyMessage EXCEPT !.shortCode2 = one] : one \in Sample(4) }
        \cup { [ZeroOrderModifyMessage EXCEPT !.tableSelect3 = one] : one \in Sample(1) }
        \cup { [ZeroOrderModifyMessage EXCEPT !.shortCode3 = one] : one \in Sample(4) }
        \cup { [ZeroOrderModifyMessage EXCEPT !.orderCapacity = one] : one \in Sample(1) }

(***************************************************************************)
(* Order Modify Extended Message: 57 bytes                                 *)
(***************************************************************************)

OrderModifyExtendedMessage ==
    [ orderRef        : Sample(4),
      price           : Sample(8),
      quantity        : Sample(4),
      userTag         : Sample(8),
      flags           : Sample(1),
      tableSelect1    : Sample(1),
      shortCode1      : Sample(4),
      tableSelect2    : Sample(1),
      shortCode2      : Sample(4),
      tableSelect3    : Sample(1),
      shortCode3      : Sample(4),
      orderCapacity   : Sample(1),
      displayQuantity : Sample(4),
      minQty          : Sample(4),
      reserved8       : Sample(8) ]

EncodeOrderModifyExtendedMessage(message) ==
    message.orderRef
        \o message.price
        \o message.quantity
        \o message.userTag
        \o message.flags
        \o message.tableSelect1
        \o message.shortCode1
        \o message.tableSelect2
        \o message.shortCode2
        \o message.tableSelect3
        \o message.shortCode3
        \o message.orderCapacity
        \o message.displayQuantity
        \o message.minQty
        \o message.reserved8

DecodeOrderModifyExtendedMessage(bytes) ==
    LET orderRef == ReadBytes(bytes, 4) IN IF ~orderRef.ok THEN Fail ELSE
    LET price == ReadBytes(orderRef.rest, 8) IN IF ~price.ok THEN Fail ELSE
    LET quantity == ReadBytes(price.rest, 4) IN IF ~quantity.ok THEN Fail ELSE
    LET userTag == ReadBytes(quantity.rest, 8) IN IF ~userTag.ok THEN Fail ELSE
    LET flags == ReadBytes(userTag.rest, 1) IN IF ~flags.ok THEN Fail ELSE
    LET tableSelect1 == ReadBytes(flags.rest, 1) IN IF ~tableSelect1.ok THEN Fail ELSE
    LET shortCode1 == ReadBytes(tableSelect1.rest, 4) IN IF ~shortCode1.ok THEN Fail ELSE
    LET tableSelect2 == ReadBytes(shortCode1.rest, 1) IN IF ~tableSelect2.ok THEN Fail ELSE
    LET shortCode2 == ReadBytes(tableSelect2.rest, 4) IN IF ~shortCode2.ok THEN Fail ELSE
    LET tableSelect3 == ReadBytes(shortCode2.rest, 1) IN IF ~tableSelect3.ok THEN Fail ELSE
    LET shortCode3 == ReadBytes(tableSelect3.rest, 4) IN IF ~shortCode3.ok THEN Fail ELSE
    LET orderCapacity == ReadBytes(shortCode3.rest, 1) IN IF ~orderCapacity.ok THEN Fail ELSE
    LET displayQuantity == ReadBytes(orderCapacity.rest, 4) IN IF ~displayQuantity.ok THEN Fail ELSE
    LET minQty == ReadBytes(displayQuantity.rest, 4) IN IF ~minQty.ok THEN Fail ELSE
    LET reserved8 == ReadBytes(minQty.rest, 8) IN IF ~reserved8.ok THEN Fail ELSE
    Ok([ orderRef        |-> orderRef.value,
         price           |-> price.value,
         quantity        |-> quantity.value,
         userTag         |-> userTag.value,
         flags           |-> flags.value,
         tableSelect1    |-> tableSelect1.value,
         shortCode1      |-> shortCode1.value,
         tableSelect2    |-> tableSelect2.value,
         shortCode2      |-> shortCode2.value,
         tableSelect3    |-> tableSelect3.value,
         shortCode3      |-> shortCode3.value,
         orderCapacity   |-> orderCapacity.value,
         displayQuantity |-> displayQuantity.value,
         minQty          |-> minQty.value,
         reserved8       |-> reserved8.value ], reserved8.rest)

ZeroOrderModifyExtendedMessage ==
    [ orderRef        |-> [i \in 1 .. 4 |-> 0],
      price           |-> [i \in 1 .. 8 |-> 0],
      quantity        |-> [i \in 1 .. 4 |-> 0],
      userTag         |-> [i \in 1 .. 8 |-> 0],
      flags           |-> [i \in 1 .. 1 |-> 0],
      tableSelect1    |-> [i \in 1 .. 1 |-> 0],
      shortCode1      |-> [i \in 1 .. 4 |-> 0],
      tableSelect2    |-> [i \in 1 .. 1 |-> 0],
      shortCode2      |-> [i \in 1 .. 4 |-> 0],
      tableSelect3    |-> [i \in 1 .. 1 |-> 0],
      shortCode3      |-> [i \in 1 .. 4 |-> 0],
      orderCapacity   |-> [i \in 1 .. 1 |-> 0],
      displayQuantity |-> [i \in 1 .. 4 |-> 0],
      minQty          |-> [i \in 1 .. 4 |-> 0],
      reserved8       |-> [i \in 1 .. 8 |-> 0] ]

(* Order Modify Extended Message at zero, then each field in turn at the values it is checked at *)
CheckedOrderModifyExtendedMessage ==
    { ZeroOrderModifyExtendedMessage }
        \cup { [ZeroOrderModifyExtendedMessage EXCEPT !.orderRef = one] : one \in Sample(4) }
        \cup { [ZeroOrderModifyExtendedMessage EXCEPT !.price = one] : one \in Sample(8) }
        \cup { [ZeroOrderModifyExtendedMessage EXCEPT !.quantity = one] : one \in Sample(4) }
        \cup { [ZeroOrderModifyExtendedMessage EXCEPT !.userTag = one] : one \in Sample(8) }
        \cup { [ZeroOrderModifyExtendedMessage EXCEPT !.flags = one] : one \in Sample(1) }
        \cup { [ZeroOrderModifyExtendedMessage EXCEPT !.tableSelect1 = one] : one \in Sample(1) }
        \cup { [ZeroOrderModifyExtendedMessage EXCEPT !.shortCode1 = one] : one \in Sample(4) }
        \cup { [ZeroOrderModifyExtendedMessage EXCEPT !.tableSelect2 = one] : one \in Sample(1) }
        \cup { [ZeroOrderModifyExtendedMessage EXCEPT !.shortCode2 = one] : one \in Sample(4) }
        \cup { [ZeroOrderModifyExtendedMessage EXCEPT !.tableSelect3 = one] : one \in Sample(1) }
        \cup { [ZeroOrderModifyExtendedMessage EXCEPT !.shortCode3 = one] : one \in Sample(4) }
        \cup { [ZeroOrderModifyExtendedMessage EXCEPT !.orderCapacity = one] : one \in Sample(1) }
        \cup { [ZeroOrderModifyExtendedMessage EXCEPT !.displayQuantity = one] : one \in Sample(4) }
        \cup { [ZeroOrderModifyExtendedMessage EXCEPT !.minQty = one] : one \in Sample(4) }
        \cup { [ZeroOrderModifyExtendedMessage EXCEPT !.reserved8 = one] : one \in Sample(8) }

(***************************************************************************)
(* Order Add Response Message: 32 bytes                                    *)
(***************************************************************************)

OrderAddResponseMessage ==
    [ orderRef               : Sample(4),
      marketDataId           : Sample(4),
      orderAddResponseStatus : Sample(1),
      tradedQuantity         : Sample(4),
      timestamp              : Sample(8),
      userTag                : Sample(8),
      orderAddResponseFlags  : Sample(1),
      reserved2              : Sample(2) ]

EncodeOrderAddResponseMessage(message) ==
    message.orderRef
        \o message.marketDataId
        \o message.orderAddResponseStatus
        \o message.tradedQuantity
        \o message.timestamp
        \o message.userTag
        \o message.orderAddResponseFlags
        \o message.reserved2

DecodeOrderAddResponseMessage(bytes) ==
    LET orderRef == ReadBytes(bytes, 4) IN IF ~orderRef.ok THEN Fail ELSE
    LET marketDataId == ReadBytes(orderRef.rest, 4) IN IF ~marketDataId.ok THEN Fail ELSE
    LET orderAddResponseStatus == ReadBytes(marketDataId.rest, 1) IN IF ~orderAddResponseStatus.ok THEN Fail ELSE
    LET tradedQuantity == ReadBytes(orderAddResponseStatus.rest, 4) IN IF ~tradedQuantity.ok THEN Fail ELSE
    LET timestamp == ReadBytes(tradedQuantity.rest, 8) IN IF ~timestamp.ok THEN Fail ELSE
    LET userTag == ReadBytes(timestamp.rest, 8) IN IF ~userTag.ok THEN Fail ELSE
    LET orderAddResponseFlags == ReadBytes(userTag.rest, 1) IN IF ~orderAddResponseFlags.ok THEN Fail ELSE
    LET reserved2 == ReadBytes(orderAddResponseFlags.rest, 2) IN IF ~reserved2.ok THEN Fail ELSE
    Ok([ orderRef               |-> orderRef.value,
         marketDataId           |-> marketDataId.value,
         orderAddResponseStatus |-> orderAddResponseStatus.value,
         tradedQuantity         |-> tradedQuantity.value,
         timestamp              |-> timestamp.value,
         userTag                |-> userTag.value,
         orderAddResponseFlags  |-> orderAddResponseFlags.value,
         reserved2              |-> reserved2.value ], reserved2.rest)

ZeroOrderAddResponseMessage ==
    [ orderRef               |-> [i \in 1 .. 4 |-> 0],
      marketDataId           |-> [i \in 1 .. 4 |-> 0],
      orderAddResponseStatus |-> [i \in 1 .. 1 |-> 0],
      tradedQuantity         |-> [i \in 1 .. 4 |-> 0],
      timestamp              |-> [i \in 1 .. 8 |-> 0],
      userTag                |-> [i \in 1 .. 8 |-> 0],
      orderAddResponseFlags  |-> [i \in 1 .. 1 |-> 0],
      reserved2              |-> [i \in 1 .. 2 |-> 0] ]

(* Order Add Response Message at zero, then each field in turn at the values it is checked at *)
CheckedOrderAddResponseMessage ==
    { ZeroOrderAddResponseMessage }
        \cup { [ZeroOrderAddResponseMessage EXCEPT !.orderRef = one] : one \in Sample(4) }
        \cup { [ZeroOrderAddResponseMessage EXCEPT !.marketDataId = one] : one \in Sample(4) }
        \cup { [ZeroOrderAddResponseMessage EXCEPT !.orderAddResponseStatus = one] : one \in Sample(1) }
        \cup { [ZeroOrderAddResponseMessage EXCEPT !.tradedQuantity = one] : one \in Sample(4) }
        \cup { [ZeroOrderAddResponseMessage EXCEPT !.timestamp = one] : one \in Sample(8) }
        \cup { [ZeroOrderAddResponseMessage EXCEPT !.userTag = one] : one \in Sample(8) }
        \cup { [ZeroOrderAddResponseMessage EXCEPT !.orderAddResponseFlags = one] : one \in Sample(1) }
        \cup { [ZeroOrderAddResponseMessage EXCEPT !.reserved2 = one] : one \in Sample(2) }

(***************************************************************************)
(* Order Cancel Response Message: 27 bytes                                 *)
(***************************************************************************)

OrderCancelResponseMessage ==
    [ orderRef                  : Sample(4),
      requestRef                : Sample(4),
      orderCancelResponseStatus : Sample(1),
      cancellationTimestamp     : Sample(8),
      userTag                   : Sample(8),
      reserved2                 : Sample(2) ]

EncodeOrderCancelResponseMessage(message) ==
    message.orderRef
        \o message.requestRef
        \o message.orderCancelResponseStatus
        \o message.cancellationTimestamp
        \o message.userTag
        \o message.reserved2

DecodeOrderCancelResponseMessage(bytes) ==
    LET orderRef == ReadBytes(bytes, 4) IN IF ~orderRef.ok THEN Fail ELSE
    LET requestRef == ReadBytes(orderRef.rest, 4) IN IF ~requestRef.ok THEN Fail ELSE
    LET orderCancelResponseStatus == ReadBytes(requestRef.rest, 1) IN IF ~orderCancelResponseStatus.ok THEN Fail ELSE
    LET cancellationTimestamp == ReadBytes(orderCancelResponseStatus.rest, 8) IN IF ~cancellationTimestamp.ok THEN Fail ELSE
    LET userTag == ReadBytes(cancellationTimestamp.rest, 8) IN IF ~userTag.ok THEN Fail ELSE
    LET reserved2 == ReadBytes(userTag.rest, 2) IN IF ~reserved2.ok THEN Fail ELSE
    Ok([ orderRef                  |-> orderRef.value,
         requestRef                |-> requestRef.value,
         orderCancelResponseStatus |-> orderCancelResponseStatus.value,
         cancellationTimestamp     |-> cancellationTimestamp.value,
         userTag                   |-> userTag.value,
         reserved2                 |-> reserved2.value ], reserved2.rest)

ZeroOrderCancelResponseMessage ==
    [ orderRef                  |-> [i \in 1 .. 4 |-> 0],
      requestRef                |-> [i \in 1 .. 4 |-> 0],
      orderCancelResponseStatus |-> [i \in 1 .. 1 |-> 0],
      cancellationTimestamp     |-> [i \in 1 .. 8 |-> 0],
      userTag                   |-> [i \in 1 .. 8 |-> 0],
      reserved2                 |-> [i \in 1 .. 2 |-> 0] ]

(* Order Cancel Response Message at zero, then each field in turn at the values it is checked at *)
CheckedOrderCancelResponseMessage ==
    { ZeroOrderCancelResponseMessage }
        \cup { [ZeroOrderCancelResponseMessage EXCEPT !.orderRef = one] : one \in Sample(4) }
        \cup { [ZeroOrderCancelResponseMessage EXCEPT !.requestRef = one] : one \in Sample(4) }
        \cup { [ZeroOrderCancelResponseMessage EXCEPT !.orderCancelResponseStatus = one] : one \in Sample(1) }
        \cup { [ZeroOrderCancelResponseMessage EXCEPT !.cancellationTimestamp = one] : one \in Sample(8) }
        \cup { [ZeroOrderCancelResponseMessage EXCEPT !.userTag = one] : one \in Sample(8) }
        \cup { [ZeroOrderCancelResponseMessage EXCEPT !.reserved2 = one] : one \in Sample(2) }

(***************************************************************************)
(* Order Modify Response Message: 28 bytes                                 *)
(***************************************************************************)

OrderModifyResponseMessage ==
    [ orderRef                  : Sample(4),
      requestRef                : Sample(4),
      orderModifyResponseStatus : Sample(1),
      modificationTimestamp     : Sample(8),
      userTag                   : Sample(8),
      orderModifyResponseFlags  : Sample(1),
      reserved2                 : Sample(2) ]

EncodeOrderModifyResponseMessage(message) ==
    message.orderRef
        \o message.requestRef
        \o message.orderModifyResponseStatus
        \o message.modificationTimestamp
        \o message.userTag
        \o message.orderModifyResponseFlags
        \o message.reserved2

DecodeOrderModifyResponseMessage(bytes) ==
    LET orderRef == ReadBytes(bytes, 4) IN IF ~orderRef.ok THEN Fail ELSE
    LET requestRef == ReadBytes(orderRef.rest, 4) IN IF ~requestRef.ok THEN Fail ELSE
    LET orderModifyResponseStatus == ReadBytes(requestRef.rest, 1) IN IF ~orderModifyResponseStatus.ok THEN Fail ELSE
    LET modificationTimestamp == ReadBytes(orderModifyResponseStatus.rest, 8) IN IF ~modificationTimestamp.ok THEN Fail ELSE
    LET userTag == ReadBytes(modificationTimestamp.rest, 8) IN IF ~userTag.ok THEN Fail ELSE
    LET orderModifyResponseFlags == ReadBytes(userTag.rest, 1) IN IF ~orderModifyResponseFlags.ok THEN Fail ELSE
    LET reserved2 == ReadBytes(orderModifyResponseFlags.rest, 2) IN IF ~reserved2.ok THEN Fail ELSE
    Ok([ orderRef                  |-> orderRef.value,
         requestRef                |-> requestRef.value,
         orderModifyResponseStatus |-> orderModifyResponseStatus.value,
         modificationTimestamp     |-> modificationTimestamp.value,
         userTag                   |-> userTag.value,
         orderModifyResponseFlags  |-> orderModifyResponseFlags.value,
         reserved2                 |-> reserved2.value ], reserved2.rest)

ZeroOrderModifyResponseMessage ==
    [ orderRef                  |-> [i \in 1 .. 4 |-> 0],
      requestRef                |-> [i \in 1 .. 4 |-> 0],
      orderModifyResponseStatus |-> [i \in 1 .. 1 |-> 0],
      modificationTimestamp     |-> [i \in 1 .. 8 |-> 0],
      userTag                   |-> [i \in 1 .. 8 |-> 0],
      orderModifyResponseFlags  |-> [i \in 1 .. 1 |-> 0],
      reserved2                 |-> [i \in 1 .. 2 |-> 0] ]

(* Order Modify Response Message at zero, then each field in turn at the values it is checked at *)
CheckedOrderModifyResponseMessage ==
    { ZeroOrderModifyResponseMessage }
        \cup { [ZeroOrderModifyResponseMessage EXCEPT !.orderRef = one] : one \in Sample(4) }
        \cup { [ZeroOrderModifyResponseMessage EXCEPT !.requestRef = one] : one \in Sample(4) }
        \cup { [ZeroOrderModifyResponseMessage EXCEPT !.orderModifyResponseStatus = one] : one \in Sample(1) }
        \cup { [ZeroOrderModifyResponseMessage EXCEPT !.modificationTimestamp = one] : one \in Sample(8) }
        \cup { [ZeroOrderModifyResponseMessage EXCEPT !.userTag = one] : one \in Sample(8) }
        \cup { [ZeroOrderModifyResponseMessage EXCEPT !.orderModifyResponseFlags = one] : one \in Sample(1) }
        \cup { [ZeroOrderModifyResponseMessage EXCEPT !.reserved2 = one] : one \in Sample(2) }

(***************************************************************************)
(* Iceberg Order Refresh Message: 16 bytes                                 *)
(***************************************************************************)

IcebergOrderRefreshMessage ==
    [ orderRef     : Sample(4),
      origAqxOrdId : Sample(4),
      newAqxOrdId  : Sample(4),
      quantity     : Sample(4) ]

EncodeIcebergOrderRefreshMessage(message) ==
    message.orderRef
        \o message.origAqxOrdId
        \o message.newAqxOrdId
        \o message.quantity

DecodeIcebergOrderRefreshMessage(bytes) ==
    LET orderRef == ReadBytes(bytes, 4) IN IF ~orderRef.ok THEN Fail ELSE
    LET origAqxOrdId == ReadBytes(orderRef.rest, 4) IN IF ~origAqxOrdId.ok THEN Fail ELSE
    LET newAqxOrdId == ReadBytes(origAqxOrdId.rest, 4) IN IF ~newAqxOrdId.ok THEN Fail ELSE
    LET quantity == ReadBytes(newAqxOrdId.rest, 4) IN IF ~quantity.ok THEN Fail ELSE
    Ok([ orderRef     |-> orderRef.value,
         origAqxOrdId |-> origAqxOrdId.value,
         newAqxOrdId  |-> newAqxOrdId.value,
         quantity     |-> quantity.value ], quantity.rest)

ZeroIcebergOrderRefreshMessage ==
    [ orderRef     |-> [i \in 1 .. 4 |-> 0],
      origAqxOrdId |-> [i \in 1 .. 4 |-> 0],
      newAqxOrdId  |-> [i \in 1 .. 4 |-> 0],
      quantity     |-> [i \in 1 .. 4 |-> 0] ]

(* Iceberg Order Refresh Message at zero, then each field in turn at the values it is checked at *)
CheckedIcebergOrderRefreshMessage ==
    { ZeroIcebergOrderRefreshMessage }
        \cup { [ZeroIcebergOrderRefreshMessage EXCEPT !.orderRef = one] : one \in Sample(4) }
        \cup { [ZeroIcebergOrderRefreshMessage EXCEPT !.origAqxOrdId = one] : one \in Sample(4) }
        \cup { [ZeroIcebergOrderRefreshMessage EXCEPT !.newAqxOrdId = one] : one \in Sample(4) }
        \cup { [ZeroIcebergOrderRefreshMessage EXCEPT !.quantity = one] : one \in Sample(4) }

(***************************************************************************)
(* Trade Capture Message: 27 bytes                                         *)
(***************************************************************************)

TradeCaptureMessage ==
    [ quantity          : Sample(4),
      price             : Sample(8),
      securityIdLong    : Sample(4),
      tradeCaptureType  : Sample(1),
      tradeCaptureFlags : Sample(1),
      account           : Sample(1),
      userTag           : Sample(8) ]

EncodeTradeCaptureMessage(message) ==
    message.quantity
        \o message.price
        \o message.securityIdLong
        \o message.tradeCaptureType
        \o message.tradeCaptureFlags
        \o message.account
        \o message.userTag

DecodeTradeCaptureMessage(bytes) ==
    LET quantity == ReadBytes(bytes, 4) IN IF ~quantity.ok THEN Fail ELSE
    LET price == ReadBytes(quantity.rest, 8) IN IF ~price.ok THEN Fail ELSE
    LET securityIdLong == ReadBytes(price.rest, 4) IN IF ~securityIdLong.ok THEN Fail ELSE
    LET tradeCaptureType == ReadBytes(securityIdLong.rest, 1) IN IF ~tradeCaptureType.ok THEN Fail ELSE
    LET tradeCaptureFlags == ReadBytes(tradeCaptureType.rest, 1) IN IF ~tradeCaptureFlags.ok THEN Fail ELSE
    LET account == ReadBytes(tradeCaptureFlags.rest, 1) IN IF ~account.ok THEN Fail ELSE
    LET userTag == ReadBytes(account.rest, 8) IN IF ~userTag.ok THEN Fail ELSE
    Ok([ quantity          |-> quantity.value,
         price             |-> price.value,
         securityIdLong    |-> securityIdLong.value,
         tradeCaptureType  |-> tradeCaptureType.value,
         tradeCaptureFlags |-> tradeCaptureFlags.value,
         account           |-> account.value,
         userTag           |-> userTag.value ], userTag.rest)

ZeroTradeCaptureMessage ==
    [ quantity          |-> [i \in 1 .. 4 |-> 0],
      price             |-> [i \in 1 .. 8 |-> 0],
      securityIdLong    |-> [i \in 1 .. 4 |-> 0],
      tradeCaptureType  |-> [i \in 1 .. 1 |-> 0],
      tradeCaptureFlags |-> [i \in 1 .. 1 |-> 0],
      account           |-> [i \in 1 .. 1 |-> 0],
      userTag           |-> [i \in 1 .. 8 |-> 0] ]

(* Trade Capture Message at zero, then each field in turn at the values it is checked at *)
CheckedTradeCaptureMessage ==
    { ZeroTradeCaptureMessage }
        \cup { [ZeroTradeCaptureMessage EXCEPT !.quantity = one] : one \in Sample(4) }
        \cup { [ZeroTradeCaptureMessage EXCEPT !.price = one] : one \in Sample(8) }
        \cup { [ZeroTradeCaptureMessage EXCEPT !.securityIdLong = one] : one \in Sample(4) }
        \cup { [ZeroTradeCaptureMessage EXCEPT !.tradeCaptureType = one] : one \in Sample(1) }
        \cup { [ZeroTradeCaptureMessage EXCEPT !.tradeCaptureFlags = one] : one \in Sample(1) }
        \cup { [ZeroTradeCaptureMessage EXCEPT !.account = one] : one \in Sample(1) }
        \cup { [ZeroTradeCaptureMessage EXCEPT !.userTag = one] : one \in Sample(8) }

(***************************************************************************)
(* Trade Capture Response Message: 19 bytes                                *)
(***************************************************************************)

TradeCaptureResponseMessage ==
    [ status     : Sample(1),
      tradeRef   : Sample(4),
      requestRef : Sample(4),
      userTag    : Sample(8),
      reserved2  : Sample(2) ]

EncodeTradeCaptureResponseMessage(message) ==
    message.status
        \o message.tradeRef
        \o message.requestRef
        \o message.userTag
        \o message.reserved2

DecodeTradeCaptureResponseMessage(bytes) ==
    LET status == ReadBytes(bytes, 1) IN IF ~status.ok THEN Fail ELSE
    LET tradeRef == ReadBytes(status.rest, 4) IN IF ~tradeRef.ok THEN Fail ELSE
    LET requestRef == ReadBytes(tradeRef.rest, 4) IN IF ~requestRef.ok THEN Fail ELSE
    LET userTag == ReadBytes(requestRef.rest, 8) IN IF ~userTag.ok THEN Fail ELSE
    LET reserved2 == ReadBytes(userTag.rest, 2) IN IF ~reserved2.ok THEN Fail ELSE
    Ok([ status     |-> status.value,
         tradeRef   |-> tradeRef.value,
         requestRef |-> requestRef.value,
         userTag    |-> userTag.value,
         reserved2  |-> reserved2.value ], reserved2.rest)

ZeroTradeCaptureResponseMessage ==
    [ status     |-> [i \in 1 .. 1 |-> 0],
      tradeRef   |-> [i \in 1 .. 4 |-> 0],
      requestRef |-> [i \in 1 .. 4 |-> 0],
      userTag    |-> [i \in 1 .. 8 |-> 0],
      reserved2  |-> [i \in 1 .. 2 |-> 0] ]

(* Trade Capture Response Message at zero, then each field in turn at the values it is checked at *)
CheckedTradeCaptureResponseMessage ==
    { ZeroTradeCaptureResponseMessage }
        \cup { [ZeroTradeCaptureResponseMessage EXCEPT !.status = one] : one \in Sample(1) }
        \cup { [ZeroTradeCaptureResponseMessage EXCEPT !.tradeRef = one] : one \in Sample(4) }
        \cup { [ZeroTradeCaptureResponseMessage EXCEPT !.requestRef = one] : one \in Sample(4) }
        \cup { [ZeroTradeCaptureResponseMessage EXCEPT !.userTag = one] : one \in Sample(8) }
        \cup { [ZeroTradeCaptureResponseMessage EXCEPT !.reserved2 = one] : one \in Sample(2) }

(***************************************************************************)
(* Trade Message: 42 bytes                                                 *)
(***************************************************************************)

TradeMessage ==
    [ orderRef        : Sample(4),
      quantity        : Sample(4),
      price           : Sample(8),
      side            : Sample(1),
      tradeRef        : Sample(4),
      ccpCode         : Sample(1),
      liqIndicator    : Sample(1),
      securityIdShort : Sample(2),
      tradeTimestamp  : Sample(8),
      userTag         : Sample(8),
      tradeFlags      : Sample(1) ]

EncodeTradeMessage(message) ==
    message.orderRef
        \o message.quantity
        \o message.price
        \o message.side
        \o message.tradeRef
        \o message.ccpCode
        \o message.liqIndicator
        \o message.securityIdShort
        \o message.tradeTimestamp
        \o message.userTag
        \o message.tradeFlags

DecodeTradeMessage(bytes) ==
    LET orderRef == ReadBytes(bytes, 4) IN IF ~orderRef.ok THEN Fail ELSE
    LET quantity == ReadBytes(orderRef.rest, 4) IN IF ~quantity.ok THEN Fail ELSE
    LET price == ReadBytes(quantity.rest, 8) IN IF ~price.ok THEN Fail ELSE
    LET side == ReadBytes(price.rest, 1) IN IF ~side.ok THEN Fail ELSE
    LET tradeRef == ReadBytes(side.rest, 4) IN IF ~tradeRef.ok THEN Fail ELSE
    LET ccpCode == ReadBytes(tradeRef.rest, 1) IN IF ~ccpCode.ok THEN Fail ELSE
    LET liqIndicator == ReadBytes(ccpCode.rest, 1) IN IF ~liqIndicator.ok THEN Fail ELSE
    LET securityIdShort == ReadBytes(liqIndicator.rest, 2) IN IF ~securityIdShort.ok THEN Fail ELSE
    LET tradeTimestamp == ReadBytes(securityIdShort.rest, 8) IN IF ~tradeTimestamp.ok THEN Fail ELSE
    LET userTag == ReadBytes(tradeTimestamp.rest, 8) IN IF ~userTag.ok THEN Fail ELSE
    LET tradeFlags == ReadBytes(userTag.rest, 1) IN IF ~tradeFlags.ok THEN Fail ELSE
    Ok([ orderRef        |-> orderRef.value,
         quantity        |-> quantity.value,
         price           |-> price.value,
         side            |-> side.value,
         tradeRef        |-> tradeRef.value,
         ccpCode         |-> ccpCode.value,
         liqIndicator    |-> liqIndicator.value,
         securityIdShort |-> securityIdShort.value,
         tradeTimestamp  |-> tradeTimestamp.value,
         userTag         |-> userTag.value,
         tradeFlags      |-> tradeFlags.value ], tradeFlags.rest)

ZeroTradeMessage ==
    [ orderRef        |-> [i \in 1 .. 4 |-> 0],
      quantity        |-> [i \in 1 .. 4 |-> 0],
      price           |-> [i \in 1 .. 8 |-> 0],
      side            |-> [i \in 1 .. 1 |-> 0],
      tradeRef        |-> [i \in 1 .. 4 |-> 0],
      ccpCode         |-> [i \in 1 .. 1 |-> 0],
      liqIndicator    |-> [i \in 1 .. 1 |-> 0],
      securityIdShort |-> [i \in 1 .. 2 |-> 0],
      tradeTimestamp  |-> [i \in 1 .. 8 |-> 0],
      userTag         |-> [i \in 1 .. 8 |-> 0],
      tradeFlags      |-> [i \in 1 .. 1 |-> 0] ]

(* Trade Message at zero, then each field in turn at the values it is checked at *)
CheckedTradeMessage ==
    { ZeroTradeMessage }
        \cup { [ZeroTradeMessage EXCEPT !.orderRef = one] : one \in Sample(4) }
        \cup { [ZeroTradeMessage EXCEPT !.quantity = one] : one \in Sample(4) }
        \cup { [ZeroTradeMessage EXCEPT !.price = one] : one \in Sample(8) }
        \cup { [ZeroTradeMessage EXCEPT !.side = one] : one \in Sample(1) }
        \cup { [ZeroTradeMessage EXCEPT !.tradeRef = one] : one \in Sample(4) }
        \cup { [ZeroTradeMessage EXCEPT !.ccpCode = one] : one \in Sample(1) }
        \cup { [ZeroTradeMessage EXCEPT !.liqIndicator = one] : one \in Sample(1) }
        \cup { [ZeroTradeMessage EXCEPT !.securityIdShort = one] : one \in Sample(2) }
        \cup { [ZeroTradeMessage EXCEPT !.tradeTimestamp = one] : one \in Sample(8) }
        \cup { [ZeroTradeMessage EXCEPT !.userTag = one] : one \in Sample(8) }
        \cup { [ZeroTradeMessage EXCEPT !.tradeFlags = one] : one \in Sample(1) }

(***************************************************************************)
(* Trade Bust Message: 29 bytes                                            *)
(***************************************************************************)

TradeBustMessage ==
    [ orderRef      : Sample(4),
      quantity      : Sample(4),
      price         : Sample(8),
      side          : Sample(1),
      tradeRef      : Sample(4),
      bustTimestamp : Sample(8) ]

EncodeTradeBustMessage(message) ==
    message.orderRef
        \o message.quantity
        \o message.price
        \o message.side
        \o message.tradeRef
        \o message.bustTimestamp

DecodeTradeBustMessage(bytes) ==
    LET orderRef == ReadBytes(bytes, 4) IN IF ~orderRef.ok THEN Fail ELSE
    LET quantity == ReadBytes(orderRef.rest, 4) IN IF ~quantity.ok THEN Fail ELSE
    LET price == ReadBytes(quantity.rest, 8) IN IF ~price.ok THEN Fail ELSE
    LET side == ReadBytes(price.rest, 1) IN IF ~side.ok THEN Fail ELSE
    LET tradeRef == ReadBytes(side.rest, 4) IN IF ~tradeRef.ok THEN Fail ELSE
    LET bustTimestamp == ReadBytes(tradeRef.rest, 8) IN IF ~bustTimestamp.ok THEN Fail ELSE
    Ok([ orderRef      |-> orderRef.value,
         quantity      |-> quantity.value,
         price         |-> price.value,
         side          |-> side.value,
         tradeRef      |-> tradeRef.value,
         bustTimestamp |-> bustTimestamp.value ], bustTimestamp.rest)

ZeroTradeBustMessage ==
    [ orderRef      |-> [i \in 1 .. 4 |-> 0],
      quantity      |-> [i \in 1 .. 4 |-> 0],
      price         |-> [i \in 1 .. 8 |-> 0],
      side          |-> [i \in 1 .. 1 |-> 0],
      tradeRef      |-> [i \in 1 .. 4 |-> 0],
      bustTimestamp |-> [i \in 1 .. 8 |-> 0] ]

(* Trade Bust Message at zero, then each field in turn at the values it is checked at *)
CheckedTradeBustMessage ==
    { ZeroTradeBustMessage }
        \cup { [ZeroTradeBustMessage EXCEPT !.orderRef = one] : one \in Sample(4) }
        \cup { [ZeroTradeBustMessage EXCEPT !.quantity = one] : one \in Sample(4) }
        \cup { [ZeroTradeBustMessage EXCEPT !.price = one] : one \in Sample(8) }
        \cup { [ZeroTradeBustMessage EXCEPT !.side = one] : one \in Sample(1) }
        \cup { [ZeroTradeBustMessage EXCEPT !.tradeRef = one] : one \in Sample(4) }
        \cup { [ZeroTradeBustMessage EXCEPT !.bustTimestamp = one] : one \in Sample(8) }

(***************************************************************************)
(* Ioi Add Message: 99 bytes                                               *)
(***************************************************************************)

IoiAddMessage ==
    [ securityIdShort  : Sample(2),
      ioiOrderType     : Sample(1),
      timeInForce      : Sample(1),
      side             : Sample(1),
      quantity         : Sample(4),
      price            : Sample(8),
      orderCapacity    : Sample(1),
      account          : Sample(1),
      userTag          : Sample(8),
      flags            : Sample(1),
      tableSelect1     : Sample(1),
      shortCode1       : Sample(4),
      tableSelect2     : Sample(1),
      shortCode2       : Sample(4),
      tableSelect3     : Sample(1),
      shortCode3       : Sample(4),
      minQty           : Sample(4),
      ioiExtendedFlags : Sample(1),
      optimXUniverse   : Sample(1),
      blotterBlacklist : Sample(50) ]

EncodeIoiAddMessage(message) ==
    message.securityIdShort
        \o message.ioiOrderType
        \o message.timeInForce
        \o message.side
        \o message.quantity
        \o message.price
        \o message.orderCapacity
        \o message.account
        \o message.userTag
        \o message.flags
        \o message.tableSelect1
        \o message.shortCode1
        \o message.tableSelect2
        \o message.shortCode2
        \o message.tableSelect3
        \o message.shortCode3
        \o message.minQty
        \o message.ioiExtendedFlags
        \o message.optimXUniverse
        \o message.blotterBlacklist

DecodeIoiAddMessage(bytes) ==
    LET securityIdShort == ReadBytes(bytes, 2) IN IF ~securityIdShort.ok THEN Fail ELSE
    LET ioiOrderType == ReadBytes(securityIdShort.rest, 1) IN IF ~ioiOrderType.ok THEN Fail ELSE
    LET timeInForce == ReadBytes(ioiOrderType.rest, 1) IN IF ~timeInForce.ok THEN Fail ELSE
    LET side == ReadBytes(timeInForce.rest, 1) IN IF ~side.ok THEN Fail ELSE
    LET quantity == ReadBytes(side.rest, 4) IN IF ~quantity.ok THEN Fail ELSE
    LET price == ReadBytes(quantity.rest, 8) IN IF ~price.ok THEN Fail ELSE
    LET orderCapacity == ReadBytes(price.rest, 1) IN IF ~orderCapacity.ok THEN Fail ELSE
    LET account == ReadBytes(orderCapacity.rest, 1) IN IF ~account.ok THEN Fail ELSE
    LET userTag == ReadBytes(account.rest, 8) IN IF ~userTag.ok THEN Fail ELSE
    LET flags == ReadBytes(userTag.rest, 1) IN IF ~flags.ok THEN Fail ELSE
    LET tableSelect1 == ReadBytes(flags.rest, 1) IN IF ~tableSelect1.ok THEN Fail ELSE
    LET shortCode1 == ReadBytes(tableSelect1.rest, 4) IN IF ~shortCode1.ok THEN Fail ELSE
    LET tableSelect2 == ReadBytes(shortCode1.rest, 1) IN IF ~tableSelect2.ok THEN Fail ELSE
    LET shortCode2 == ReadBytes(tableSelect2.rest, 4) IN IF ~shortCode2.ok THEN Fail ELSE
    LET tableSelect3 == ReadBytes(shortCode2.rest, 1) IN IF ~tableSelect3.ok THEN Fail ELSE
    LET shortCode3 == ReadBytes(tableSelect3.rest, 4) IN IF ~shortCode3.ok THEN Fail ELSE
    LET minQty == ReadBytes(shortCode3.rest, 4) IN IF ~minQty.ok THEN Fail ELSE
    LET ioiExtendedFlags == ReadBytes(minQty.rest, 1) IN IF ~ioiExtendedFlags.ok THEN Fail ELSE
    LET optimXUniverse == ReadBytes(ioiExtendedFlags.rest, 1) IN IF ~optimXUniverse.ok THEN Fail ELSE
    LET blotterBlacklist == ReadBytes(optimXUniverse.rest, 50) IN IF ~blotterBlacklist.ok THEN Fail ELSE
    Ok([ securityIdShort  |-> securityIdShort.value,
         ioiOrderType     |-> ioiOrderType.value,
         timeInForce      |-> timeInForce.value,
         side             |-> side.value,
         quantity         |-> quantity.value,
         price            |-> price.value,
         orderCapacity    |-> orderCapacity.value,
         account          |-> account.value,
         userTag          |-> userTag.value,
         flags            |-> flags.value,
         tableSelect1     |-> tableSelect1.value,
         shortCode1       |-> shortCode1.value,
         tableSelect2     |-> tableSelect2.value,
         shortCode2       |-> shortCode2.value,
         tableSelect3     |-> tableSelect3.value,
         shortCode3       |-> shortCode3.value,
         minQty           |-> minQty.value,
         ioiExtendedFlags |-> ioiExtendedFlags.value,
         optimXUniverse   |-> optimXUniverse.value,
         blotterBlacklist |-> blotterBlacklist.value ], blotterBlacklist.rest)

ZeroIoiAddMessage ==
    [ securityIdShort  |-> [i \in 1 .. 2 |-> 0],
      ioiOrderType     |-> [i \in 1 .. 1 |-> 0],
      timeInForce      |-> [i \in 1 .. 1 |-> 0],
      side             |-> [i \in 1 .. 1 |-> 0],
      quantity         |-> [i \in 1 .. 4 |-> 0],
      price            |-> [i \in 1 .. 8 |-> 0],
      orderCapacity    |-> [i \in 1 .. 1 |-> 0],
      account          |-> [i \in 1 .. 1 |-> 0],
      userTag          |-> [i \in 1 .. 8 |-> 0],
      flags            |-> [i \in 1 .. 1 |-> 0],
      tableSelect1     |-> [i \in 1 .. 1 |-> 0],
      shortCode1       |-> [i \in 1 .. 4 |-> 0],
      tableSelect2     |-> [i \in 1 .. 1 |-> 0],
      shortCode2       |-> [i \in 1 .. 4 |-> 0],
      tableSelect3     |-> [i \in 1 .. 1 |-> 0],
      shortCode3       |-> [i \in 1 .. 4 |-> 0],
      minQty           |-> [i \in 1 .. 4 |-> 0],
      ioiExtendedFlags |-> [i \in 1 .. 1 |-> 0],
      optimXUniverse   |-> [i \in 1 .. 1 |-> 0],
      blotterBlacklist |-> [i \in 1 .. 50 |-> 0] ]

(* Ioi Add Message at zero, then each field in turn at the values it is checked at *)
CheckedIoiAddMessage ==
    { ZeroIoiAddMessage }
        \cup { [ZeroIoiAddMessage EXCEPT !.securityIdShort = one] : one \in Sample(2) }
        \cup { [ZeroIoiAddMessage EXCEPT !.ioiOrderType = one] : one \in Sample(1) }
        \cup { [ZeroIoiAddMessage EXCEPT !.timeInForce = one] : one \in Sample(1) }
        \cup { [ZeroIoiAddMessage EXCEPT !.side = one] : one \in Sample(1) }
        \cup { [ZeroIoiAddMessage EXCEPT !.quantity = one] : one \in Sample(4) }
        \cup { [ZeroIoiAddMessage EXCEPT !.price = one] : one \in Sample(8) }
        \cup { [ZeroIoiAddMessage EXCEPT !.orderCapacity = one] : one \in Sample(1) }
        \cup { [ZeroIoiAddMessage EXCEPT !.account = one] : one \in Sample(1) }
        \cup { [ZeroIoiAddMessage EXCEPT !.userTag = one] : one \in Sample(8) }
        \cup { [ZeroIoiAddMessage EXCEPT !.flags = one] : one \in Sample(1) }
        \cup { [ZeroIoiAddMessage EXCEPT !.tableSelect1 = one] : one \in Sample(1) }
        \cup { [ZeroIoiAddMessage EXCEPT !.shortCode1 = one] : one \in Sample(4) }
        \cup { [ZeroIoiAddMessage EXCEPT !.tableSelect2 = one] : one \in Sample(1) }
        \cup { [ZeroIoiAddMessage EXCEPT !.shortCode2 = one] : one \in Sample(4) }
        \cup { [ZeroIoiAddMessage EXCEPT !.tableSelect3 = one] : one \in Sample(1) }
        \cup { [ZeroIoiAddMessage EXCEPT !.shortCode3 = one] : one \in Sample(4) }
        \cup { [ZeroIoiAddMessage EXCEPT !.minQty = one] : one \in Sample(4) }
        \cup { [ZeroIoiAddMessage EXCEPT !.ioiExtendedFlags = one] : one \in Sample(1) }
        \cup { [ZeroIoiAddMessage EXCEPT !.optimXUniverse = one] : one \in Sample(1) }
        \cup { [ZeroIoiAddMessage EXCEPT !.blotterBlacklist = one] : one \in Sample(50) }

(***************************************************************************)
(* Ioi Invite Message: 36 bytes                                            *)
(***************************************************************************)

IoiInviteMessage ==
    [ orderRef        : Sample(4),
      price           : Sample(8),
      quantity        : Sample(4),
      minQty          : Sample(4),
      inviteTimestamp : Sample(8),
      userTag         : Sample(8) ]

EncodeIoiInviteMessage(message) ==
    message.orderRef
        \o message.price
        \o message.quantity
        \o message.minQty
        \o message.inviteTimestamp
        \o message.userTag

DecodeIoiInviteMessage(bytes) ==
    LET orderRef == ReadBytes(bytes, 4) IN IF ~orderRef.ok THEN Fail ELSE
    LET price == ReadBytes(orderRef.rest, 8) IN IF ~price.ok THEN Fail ELSE
    LET quantity == ReadBytes(price.rest, 4) IN IF ~quantity.ok THEN Fail ELSE
    LET minQty == ReadBytes(quantity.rest, 4) IN IF ~minQty.ok THEN Fail ELSE
    LET inviteTimestamp == ReadBytes(minQty.rest, 8) IN IF ~inviteTimestamp.ok THEN Fail ELSE
    LET userTag == ReadBytes(inviteTimestamp.rest, 8) IN IF ~userTag.ok THEN Fail ELSE
    Ok([ orderRef        |-> orderRef.value,
         price           |-> price.value,
         quantity        |-> quantity.value,
         minQty          |-> minQty.value,
         inviteTimestamp |-> inviteTimestamp.value,
         userTag         |-> userTag.value ], userTag.rest)

ZeroIoiInviteMessage ==
    [ orderRef        |-> [i \in 1 .. 4 |-> 0],
      price           |-> [i \in 1 .. 8 |-> 0],
      quantity        |-> [i \in 1 .. 4 |-> 0],
      minQty          |-> [i \in 1 .. 4 |-> 0],
      inviteTimestamp |-> [i \in 1 .. 8 |-> 0],
      userTag         |-> [i \in 1 .. 8 |-> 0] ]

(* Ioi Invite Message at zero, then each field in turn at the values it is checked at *)
CheckedIoiInviteMessage ==
    { ZeroIoiInviteMessage }
        \cup { [ZeroIoiInviteMessage EXCEPT !.orderRef = one] : one \in Sample(4) }
        \cup { [ZeroIoiInviteMessage EXCEPT !.price = one] : one \in Sample(8) }
        \cup { [ZeroIoiInviteMessage EXCEPT !.quantity = one] : one \in Sample(4) }
        \cup { [ZeroIoiInviteMessage EXCEPT !.minQty = one] : one \in Sample(4) }
        \cup { [ZeroIoiInviteMessage EXCEPT !.inviteTimestamp = one] : one \in Sample(8) }
        \cup { [ZeroIoiInviteMessage EXCEPT !.userTag = one] : one \in Sample(8) }

(***************************************************************************)
(* Ioi Firmup Message: 29 bytes                                            *)
(***************************************************************************)

IoiFirmupMessage ==
    [ orderRef    : Sample(4),
      price       : Sample(8),
      quantity    : Sample(4),
      minQty      : Sample(4),
      userTag     : Sample(8),
      timeInForce : Sample(1) ]

EncodeIoiFirmupMessage(message) ==
    message.orderRef
        \o message.price
        \o message.quantity
        \o message.minQty
        \o message.userTag
        \o message.timeInForce

DecodeIoiFirmupMessage(bytes) ==
    LET orderRef == ReadBytes(bytes, 4) IN IF ~orderRef.ok THEN Fail ELSE
    LET price == ReadBytes(orderRef.rest, 8) IN IF ~price.ok THEN Fail ELSE
    LET quantity == ReadBytes(price.rest, 4) IN IF ~quantity.ok THEN Fail ELSE
    LET minQty == ReadBytes(quantity.rest, 4) IN IF ~minQty.ok THEN Fail ELSE
    LET userTag == ReadBytes(minQty.rest, 8) IN IF ~userTag.ok THEN Fail ELSE
    LET timeInForce == ReadBytes(userTag.rest, 1) IN IF ~timeInForce.ok THEN Fail ELSE
    Ok([ orderRef    |-> orderRef.value,
         price       |-> price.value,
         quantity    |-> quantity.value,
         minQty      |-> minQty.value,
         userTag     |-> userTag.value,
         timeInForce |-> timeInForce.value ], timeInForce.rest)

ZeroIoiFirmupMessage ==
    [ orderRef    |-> [i \in 1 .. 4 |-> 0],
      price       |-> [i \in 1 .. 8 |-> 0],
      quantity    |-> [i \in 1 .. 4 |-> 0],
      minQty      |-> [i \in 1 .. 4 |-> 0],
      userTag     |-> [i \in 1 .. 8 |-> 0],
      timeInForce |-> [i \in 1 .. 1 |-> 0] ]

(* Ioi Firmup Message at zero, then each field in turn at the values it is checked at *)
CheckedIoiFirmupMessage ==
    { ZeroIoiFirmupMessage }
        \cup { [ZeroIoiFirmupMessage EXCEPT !.orderRef = one] : one \in Sample(4) }
        \cup { [ZeroIoiFirmupMessage EXCEPT !.price = one] : one \in Sample(8) }
        \cup { [ZeroIoiFirmupMessage EXCEPT !.quantity = one] : one \in Sample(4) }
        \cup { [ZeroIoiFirmupMessage EXCEPT !.minQty = one] : one \in Sample(4) }
        \cup { [ZeroIoiFirmupMessage EXCEPT !.userTag = one] : one \in Sample(8) }
        \cup { [ZeroIoiFirmupMessage EXCEPT !.timeInForce = one] : one \in Sample(1) }

(***************************************************************************)
(* Payload, selected by Msg Type                                           *)
(***************************************************************************)

LoginMessageCode == 1  \* 0x01
LoginResponseMessageCode == 2  \* 0x02
HeartbeatCode == 0  \* 0x00
LogoutRequestMessageCode == 3  \* 0x03
LogoutMessageCode == 4  \* 0x04
OrderAddMessageCode == 5  \* 0x05
OrderAddExtendedMessageCode == 21  \* 0x15
OrderCancelMessageCode == 7  \* 0x07
OrderModifyMessageCode == 9  \* 0x09
OrderModifyExtendedMessageCode == 22  \* 0x16
OrderAddResponseMessageCode == 6  \* 0x06
OrderCancelResponseMessageCode == 8  \* 0x08
OrderModifyResponseMessageCode == 10  \* 0x0a
IcebergOrderRefreshMessageCode == 23  \* 0x17
TradeCaptureMessageCode == 17  \* 0x11
TradeCaptureResponseMessageCode == 18  \* 0x12
TradeMessageCode == 11  \* 0x0b
TradeBustMessageCode == 12  \* 0x0c
IoiAddMessageCode == 27  \* 0x1b
IoiInviteMessageCode == 28  \* 0x1c
IoiFirmupMessageCode == 29  \* 0x1d

Payload ==
    [ tag : {LoginMessageCode}, body : LoginMessage ]
        \cup [ tag : {LoginResponseMessageCode}, body : LoginResponseMessage ]
        \cup [ tag : {HeartbeatCode}, body : {[empty |-> 0]} ]
        \cup [ tag : {LogoutRequestMessageCode}, body : {[empty |-> 0]} ]
        \cup [ tag : {LogoutMessageCode}, body : LogoutMessage ]
        \cup [ tag : {OrderAddMessageCode}, body : OrderAddMessage ]
        \cup [ tag : {OrderAddExtendedMessageCode}, body : OrderAddExtendedMessage ]
        \cup [ tag : {OrderCancelMessageCode}, body : OrderCancelMessage ]
        \cup [ tag : {OrderModifyMessageCode}, body : OrderModifyMessage ]
        \cup [ tag : {OrderModifyExtendedMessageCode}, body : OrderModifyExtendedMessage ]
        \cup [ tag : {OrderAddResponseMessageCode}, body : OrderAddResponseMessage ]
        \cup [ tag : {OrderCancelResponseMessageCode}, body : OrderCancelResponseMessage ]
        \cup [ tag : {OrderModifyResponseMessageCode}, body : OrderModifyResponseMessage ]
        \cup [ tag : {IcebergOrderRefreshMessageCode}, body : IcebergOrderRefreshMessage ]
        \cup [ tag : {TradeCaptureMessageCode}, body : TradeCaptureMessage ]
        \cup [ tag : {TradeCaptureResponseMessageCode}, body : TradeCaptureResponseMessage ]
        \cup [ tag : {TradeMessageCode}, body : TradeMessage ]
        \cup [ tag : {TradeBustMessageCode}, body : TradeBustMessage ]
        \cup [ tag : {IoiAddMessageCode}, body : IoiAddMessage ]
        \cup [ tag : {IoiInviteMessageCode}, body : IoiInviteMessage ]
        \cup [ tag : {IoiFirmupMessageCode}, body : IoiFirmupMessage ]

EncodePayload(message) ==
    CASE message.tag = LoginMessageCode -> EncodeLoginMessage(message.body)
      [] message.tag = LoginResponseMessageCode -> EncodeLoginResponseMessage(message.body)
      [] message.tag = HeartbeatCode -> << >>
      [] message.tag = LogoutRequestMessageCode -> << >>
      [] message.tag = LogoutMessageCode -> EncodeLogoutMessage(message.body)
      [] message.tag = OrderAddMessageCode -> EncodeOrderAddMessage(message.body)
      [] message.tag = OrderAddExtendedMessageCode -> EncodeOrderAddExtendedMessage(message.body)
      [] message.tag = OrderCancelMessageCode -> EncodeOrderCancelMessage(message.body)
      [] message.tag = OrderModifyMessageCode -> EncodeOrderModifyMessage(message.body)
      [] message.tag = OrderModifyExtendedMessageCode -> EncodeOrderModifyExtendedMessage(message.body)
      [] message.tag = OrderAddResponseMessageCode -> EncodeOrderAddResponseMessage(message.body)
      [] message.tag = OrderCancelResponseMessageCode -> EncodeOrderCancelResponseMessage(message.body)
      [] message.tag = OrderModifyResponseMessageCode -> EncodeOrderModifyResponseMessage(message.body)
      [] message.tag = IcebergOrderRefreshMessageCode -> EncodeIcebergOrderRefreshMessage(message.body)
      [] message.tag = TradeCaptureMessageCode -> EncodeTradeCaptureMessage(message.body)
      [] message.tag = TradeCaptureResponseMessageCode -> EncodeTradeCaptureResponseMessage(message.body)
      [] message.tag = TradeMessageCode -> EncodeTradeMessage(message.body)
      [] message.tag = TradeBustMessageCode -> EncodeTradeBustMessage(message.body)
      [] message.tag = IoiAddMessageCode -> EncodeIoiAddMessage(message.body)
      [] message.tag = IoiInviteMessageCode -> EncodeIoiInviteMessage(message.body)
      [] message.tag = IoiFirmupMessageCode -> EncodeIoiFirmupMessage(message.body)

DecodePayload(tag, bytes) ==
    LET read ==
            CASE tag = LoginMessageCode -> DecodeLoginMessage(bytes)
              [] tag = LoginResponseMessageCode -> DecodeLoginResponseMessage(bytes)
              [] tag = HeartbeatCode -> Ok([empty |-> 0], bytes)
              [] tag = LogoutRequestMessageCode -> Ok([empty |-> 0], bytes)
              [] tag = LogoutMessageCode -> DecodeLogoutMessage(bytes)
              [] tag = OrderAddMessageCode -> DecodeOrderAddMessage(bytes)
              [] tag = OrderAddExtendedMessageCode -> DecodeOrderAddExtendedMessage(bytes)
              [] tag = OrderCancelMessageCode -> DecodeOrderCancelMessage(bytes)
              [] tag = OrderModifyMessageCode -> DecodeOrderModifyMessage(bytes)
              [] tag = OrderModifyExtendedMessageCode -> DecodeOrderModifyExtendedMessage(bytes)
              [] tag = OrderAddResponseMessageCode -> DecodeOrderAddResponseMessage(bytes)
              [] tag = OrderCancelResponseMessageCode -> DecodeOrderCancelResponseMessage(bytes)
              [] tag = OrderModifyResponseMessageCode -> DecodeOrderModifyResponseMessage(bytes)
              [] tag = IcebergOrderRefreshMessageCode -> DecodeIcebergOrderRefreshMessage(bytes)
              [] tag = TradeCaptureMessageCode -> DecodeTradeCaptureMessage(bytes)
              [] tag = TradeCaptureResponseMessageCode -> DecodeTradeCaptureResponseMessage(bytes)
              [] tag = TradeMessageCode -> DecodeTradeMessage(bytes)
              [] tag = TradeBustMessageCode -> DecodeTradeBustMessage(bytes)
              [] tag = IoiAddMessageCode -> DecodeIoiAddMessage(bytes)
              [] tag = IoiInviteMessageCode -> DecodeIoiInviteMessage(bytes)
              [] tag = IoiFirmupMessageCode -> DecodeIoiFirmupMessage(bytes)
              [] OTHER -> Fail
    IN  IF ~read.ok THEN Fail ELSE Ok([tag |-> tag, body |-> read.value], read.rest)

ZeroPayload == [tag |-> LoginMessageCode, body |-> ZeroLoginMessage]

(* Each Payload in turn, at the values the message it names is checked at *)
CheckedPayload ==
    { [tag |-> LoginMessageCode, body |-> one] : one \in CheckedLoginMessage }
        \cup { [tag |-> LoginResponseMessageCode, body |-> one] : one \in CheckedLoginResponseMessage }
        \cup { [tag |-> HeartbeatCode, body |-> [empty |-> 0]] }
        \cup { [tag |-> LogoutRequestMessageCode, body |-> [empty |-> 0]] }
        \cup { [tag |-> LogoutMessageCode, body |-> one] : one \in CheckedLogoutMessage }
        \cup { [tag |-> OrderAddMessageCode, body |-> one] : one \in CheckedOrderAddMessage }
        \cup { [tag |-> OrderAddExtendedMessageCode, body |-> one] : one \in CheckedOrderAddExtendedMessage }
        \cup { [tag |-> OrderCancelMessageCode, body |-> one] : one \in CheckedOrderCancelMessage }
        \cup { [tag |-> OrderModifyMessageCode, body |-> one] : one \in CheckedOrderModifyMessage }
        \cup { [tag |-> OrderModifyExtendedMessageCode, body |-> one] : one \in CheckedOrderModifyExtendedMessage }
        \cup { [tag |-> OrderAddResponseMessageCode, body |-> one] : one \in CheckedOrderAddResponseMessage }
        \cup { [tag |-> OrderCancelResponseMessageCode, body |-> one] : one \in CheckedOrderCancelResponseMessage }
        \cup { [tag |-> OrderModifyResponseMessageCode, body |-> one] : one \in CheckedOrderModifyResponseMessage }
        \cup { [tag |-> IcebergOrderRefreshMessageCode, body |-> one] : one \in CheckedIcebergOrderRefreshMessage }
        \cup { [tag |-> TradeCaptureMessageCode, body |-> one] : one \in CheckedTradeCaptureMessage }
        \cup { [tag |-> TradeCaptureResponseMessageCode, body |-> one] : one \in CheckedTradeCaptureResponseMessage }
        \cup { [tag |-> TradeMessageCode, body |-> one] : one \in CheckedTradeMessage }
        \cup { [tag |-> TradeBustMessageCode, body |-> one] : one \in CheckedTradeBustMessage }
        \cup { [tag |-> IoiAddMessageCode, body |-> one] : one \in CheckedIoiAddMessage }
        \cup { [tag |-> IoiInviteMessageCode, body |-> one] : one \in CheckedIoiInviteMessage }
        \cup { [tag |-> IoiFirmupMessageCode, body |-> one] : one \in CheckedIoiFirmupMessage }

(***************************************************************************)
(* Message, framed by Msg Length                                           *)
(***************************************************************************)

Message ==
    [ msgSeqNo : Sample(4),
      payload  : Payload ]

EncodeMessageBody(message) ==
    EncodeUIntBE(message.payload.tag, 1)
        \o message.msgSeqNo
        \o EncodePayload(message.payload)

(* Msg Length counts the bytes it frames, so it is written from them *)
EncodeMessage(message) ==
    LET body == EncodeMessageBody(message)
    IN  EncodeUIntLE(Len(body) + 2, 2) \o body

DecodeMessageBody(bytes) ==
    LET msgType == ReadUIntBE(bytes, 1) IN IF ~msgType.ok THEN Fail ELSE
    LET msgSeqNo == ReadBytes(msgType.rest, 4) IN IF ~msgSeqNo.ok THEN Fail ELSE
    LET payload == DecodePayload(msgType.value, msgSeqNo.rest) IN IF ~payload.ok THEN Fail ELSE
    Ok([ msgSeqNo |-> msgSeqNo.value,
         payload  |-> payload.value ], payload.rest)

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
    [ msgSeqNo |-> [i \in 1 .. 4 |-> 0],
      payload  |-> ZeroPayload ]

(* Message at zero, then each field in turn at the values it is checked at *)
CheckedMessage ==
    { ZeroMessage }
        \cup { [ZeroMessage EXCEPT !.msgSeqNo = one] : one \in Sample(4) }
        \cup { [ZeroMessage EXCEPT !.payload = one] : one \in CheckedPayload }

(* A run of Message, written one after another *)
RECURSIVE EncodeMessageList(_)
EncodeMessageList(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeMessage(Head(messages)) \o EncodeMessageList(Tail(messages))

(* As many Message as the bytes hold, which is what its payload rule states. *)
(* Each one takes bytes off the reader, so the run ends where the data does. *)
RECURSIVE ReadMessageAll(_)
ReadMessageAll(bytes) ==
    IF bytes = << >>
    THEN Ok(<< >>, << >>)
    ELSE LET one == DecodeMessage(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadMessageAll(one.rest)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Message of each kind, for the lists that carry them *)
OneMessage ==
    { [ZeroMessage EXCEPT !.payload = [tag |-> LoginMessageCode, body |-> ZeroLoginMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> LoginResponseMessageCode, body |-> ZeroLoginResponseMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> HeartbeatCode, body |-> [empty |-> 0]]],
      [ZeroMessage EXCEPT !.payload = [tag |-> LogoutRequestMessageCode, body |-> [empty |-> 0]]],
      [ZeroMessage EXCEPT !.payload = [tag |-> LogoutMessageCode, body |-> ZeroLogoutMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> OrderAddMessageCode, body |-> ZeroOrderAddMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> OrderAddExtendedMessageCode, body |-> ZeroOrderAddExtendedMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> OrderCancelMessageCode, body |-> ZeroOrderCancelMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> OrderModifyMessageCode, body |-> ZeroOrderModifyMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> OrderModifyExtendedMessageCode, body |-> ZeroOrderModifyExtendedMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> OrderAddResponseMessageCode, body |-> ZeroOrderAddResponseMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> OrderCancelResponseMessageCode, body |-> ZeroOrderCancelResponseMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> OrderModifyResponseMessageCode, body |-> ZeroOrderModifyResponseMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> IcebergOrderRefreshMessageCode, body |-> ZeroIcebergOrderRefreshMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> TradeCaptureMessageCode, body |-> ZeroTradeCaptureMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> TradeCaptureResponseMessageCode, body |-> ZeroTradeCaptureResponseMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> TradeMessageCode, body |-> ZeroTradeMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> TradeBustMessageCode, body |-> ZeroTradeBustMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> IoiAddMessageCode, body |-> ZeroIoiAddMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> IoiInviteMessageCode, body |-> ZeroIoiInviteMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> IoiFirmupMessageCode, body |-> ZeroIoiFirmupMessage]] }

(***************************************************************************)
(* Packet                                                                  *)
(***************************************************************************)

Packet ==
    [ message : SampleLists(OneMessage) ]

EncodePacket(message) ==
    EncodeMessageList(message.message)

DecodePacket(bytes) ==
    LET message == ReadMessageAll(bytes) IN IF ~message.ok THEN Fail ELSE
    Ok([ message |-> message.value ], message.rest)

ZeroPacket ==
    [ message |-> << >> ]

(* Packet at zero, then each field in turn at the values it is checked at *)
CheckedPacket ==
    { ZeroPacket }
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

(* Every Login Message decodes back to what was encoded, and leaves nothing over *)
RoundTripLoginMessage ==
    \A message \in CheckedLoginMessage :
        LET read == DecodeLoginMessage(EncodeLoginMessage(message))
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

(* Every Logout Message decodes back to what was encoded, and leaves nothing over *)
RoundTripLogoutMessage ==
    \A message \in CheckedLogoutMessage :
        LET read == DecodeLogoutMessage(EncodeLogoutMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Order Add Message decodes back to what was encoded, and leaves nothing over *)
RoundTripOrderAddMessage ==
    \A message \in CheckedOrderAddMessage :
        LET read == DecodeOrderAddMessage(EncodeOrderAddMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Order Add Extended Message decodes back to what was encoded, and leaves nothing over *)
RoundTripOrderAddExtendedMessage ==
    \A message \in CheckedOrderAddExtendedMessage :
        LET read == DecodeOrderAddExtendedMessage(EncodeOrderAddExtendedMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Order Cancel Message decodes back to what was encoded, and leaves nothing over *)
RoundTripOrderCancelMessage ==
    \A message \in CheckedOrderCancelMessage :
        LET read == DecodeOrderCancelMessage(EncodeOrderCancelMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Order Modify Message decodes back to what was encoded, and leaves nothing over *)
RoundTripOrderModifyMessage ==
    \A message \in CheckedOrderModifyMessage :
        LET read == DecodeOrderModifyMessage(EncodeOrderModifyMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Order Modify Extended Message decodes back to what was encoded, and leaves nothing over *)
RoundTripOrderModifyExtendedMessage ==
    \A message \in CheckedOrderModifyExtendedMessage :
        LET read == DecodeOrderModifyExtendedMessage(EncodeOrderModifyExtendedMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Order Add Response Message decodes back to what was encoded, and leaves nothing over *)
RoundTripOrderAddResponseMessage ==
    \A message \in CheckedOrderAddResponseMessage :
        LET read == DecodeOrderAddResponseMessage(EncodeOrderAddResponseMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Order Cancel Response Message decodes back to what was encoded, and leaves nothing over *)
RoundTripOrderCancelResponseMessage ==
    \A message \in CheckedOrderCancelResponseMessage :
        LET read == DecodeOrderCancelResponseMessage(EncodeOrderCancelResponseMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Order Modify Response Message decodes back to what was encoded, and leaves nothing over *)
RoundTripOrderModifyResponseMessage ==
    \A message \in CheckedOrderModifyResponseMessage :
        LET read == DecodeOrderModifyResponseMessage(EncodeOrderModifyResponseMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Iceberg Order Refresh Message decodes back to what was encoded, and leaves nothing over *)
RoundTripIcebergOrderRefreshMessage ==
    \A message \in CheckedIcebergOrderRefreshMessage :
        LET read == DecodeIcebergOrderRefreshMessage(EncodeIcebergOrderRefreshMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Trade Capture Message decodes back to what was encoded, and leaves nothing over *)
RoundTripTradeCaptureMessage ==
    \A message \in CheckedTradeCaptureMessage :
        LET read == DecodeTradeCaptureMessage(EncodeTradeCaptureMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Trade Capture Response Message decodes back to what was encoded, and leaves nothing over *)
RoundTripTradeCaptureResponseMessage ==
    \A message \in CheckedTradeCaptureResponseMessage :
        LET read == DecodeTradeCaptureResponseMessage(EncodeTradeCaptureResponseMessage(message))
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

(* Every Trade Bust Message decodes back to what was encoded, and leaves nothing over *)
RoundTripTradeBustMessage ==
    \A message \in CheckedTradeBustMessage :
        LET read == DecodeTradeBustMessage(EncodeTradeBustMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Ioi Add Message decodes back to what was encoded, and leaves nothing over *)
RoundTripIoiAddMessage ==
    \A message \in CheckedIoiAddMessage :
        LET read == DecodeIoiAddMessage(EncodeIoiAddMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Ioi Invite Message decodes back to what was encoded, and leaves nothing over *)
RoundTripIoiInviteMessage ==
    \A message \in CheckedIoiInviteMessage :
        LET read == DecodeIoiInviteMessage(EncodeIoiInviteMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Ioi Firmup Message decodes back to what was encoded, and leaves nothing over *)
RoundTripIoiFirmupMessage ==
    \A message \in CheckedIoiFirmupMessage :
        LET read == DecodeIoiFirmupMessage(EncodeIoiFirmupMessage(message))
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

(* Msg Length is written from the bytes it frames *)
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

(* Login Message laid out: what each field holds, and the bytes the model sends it as *)
LaidLoginMessage ==
    << [ value |-> [ protocolVersion   |-> Placed(1, 2),
                     senderId          |-> Placed(3, 16),
                     password          |-> Placed(19, 16),
                     inactivityTimeout |-> Placed(35, 2),
                     atpSeqNo          |-> Placed(37, 4) ],
         sent  |-> Placed(1, 40) ] >>

(* Login Message writes every byte where the model places it, and reads it from there *)
LayoutLoginMessage ==
    \A at \in DOMAIN LaidLoginMessage :
        LET laid == LaidLoginMessage[at]
            read == DecodeLoginMessage(laid.sent)
        IN  /\ EncodeLoginMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Login Response Message laid out: what each field holds, and the bytes the model sends it as *)
LaidLoginResponseMessage ==
    << [ value |-> [ resultCode  |-> Placed(1, 1),
                     clientSeqNo |-> Placed(2, 4) ],
         sent  |-> Placed(1, 5) ] >>

(* Login Response Message writes every byte where the model places it, and reads it from there *)
LayoutLoginResponseMessage ==
    \A at \in DOMAIN LaidLoginResponseMessage :
        LET laid == LaidLoginResponseMessage[at]
            read == DecodeLoginResponseMessage(laid.sent)
        IN  /\ EncodeLoginResponseMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Logout Message laid out: what each field holds, and the bytes the model sends it as *)
LaidLogoutMessage ==
    << [ value |-> [ logoutReasonCode |-> Placed(1, 1),
                     reasonText       |-> Placed(2, 32) ],
         sent  |-> Placed(1, 33) ] >>

(* Logout Message writes every byte where the model places it, and reads it from there *)
LayoutLogoutMessage ==
    \A at \in DOMAIN LaidLogoutMessage :
        LET laid == LaidLogoutMessage[at]
            read == DecodeLogoutMessage(laid.sent)
        IN  /\ EncodeLogoutMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Order Add Message laid out: what each field holds, and the bytes the model sends it as *)
LaidOrderAddMessage ==
    << [ value |-> [ securityIdShort |-> Placed(1, 2),
                     orderType       |-> Placed(3, 1),
                     timeInForce     |-> Placed(4, 1),
                     side            |-> Placed(5, 1),
                     quantity        |-> Placed(6, 4),
                     price           |-> Placed(10, 8),
                     orderCapacity   |-> Placed(18, 1),
                     account         |-> Placed(19, 1),
                     userTag         |-> Placed(20, 8),
                     flags           |-> Placed(28, 1),
                     tableSelect1    |-> Placed(29, 1),
                     shortCode1      |-> Placed(30, 4),
                     tableSelect2    |-> Placed(34, 1),
                     shortCode2      |-> Placed(35, 4),
                     tableSelect3    |-> Placed(39, 1),
                     shortCode3      |-> Placed(40, 4) ],
         sent  |-> Placed(1, 43) ] >>

(* Order Add Message writes every byte where the model places it, and reads it from there *)
LayoutOrderAddMessage ==
    \A at \in DOMAIN LaidOrderAddMessage :
        LET laid == LaidOrderAddMessage[at]
            read == DecodeOrderAddMessage(laid.sent)
        IN  /\ EncodeOrderAddMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Order Add Extended Message laid out: what each field holds, and the bytes the model sends it as *)
LaidOrderAddExtendedMessage ==
    << [ value |-> [ securityIdShort    |-> Placed(1, 2),
                     orderType          |-> Placed(3, 1),
                     timeInForce        |-> Placed(4, 1),
                     side               |-> Placed(5, 1),
                     quantity           |-> Placed(6, 4),
                     price              |-> Placed(10, 8),
                     orderCapacity      |-> Placed(18, 1),
                     account            |-> Placed(19, 1),
                     userTag            |-> Placed(20, 8),
                     flags              |-> Placed(28, 1),
                     tableSelect1       |-> Placed(29, 1),
                     shortCode1         |-> Placed(30, 4),
                     tableSelect2       |-> Placed(34, 1),
                     shortCode2         |-> Placed(35, 4),
                     tableSelect3       |-> Placed(39, 1),
                     shortCode3         |-> Placed(40, 4),
                     displayQuantity    |-> Placed(44, 4),
                     minQty             |-> Placed(48, 4),
                     extendedOrderFlags |-> Placed(52, 1),
                     reserved8          |-> Placed(53, 8),
                     designatedOrderId  |-> Placed(61, 8),
                     reserved2          |-> Placed(69, 2),
                     pegDifference      |-> Placed(71, 8),
                     displayLowQty      |-> Placed(79, 4),
                     displayHighQty     |-> Placed(83, 4),
                     orderFlags2        |-> Placed(87, 2) ],
         sent  |-> Placed(1, 88) ] >>

(* Order Add Extended Message writes every byte where the model places it, and reads it from there *)
LayoutOrderAddExtendedMessage ==
    \A at \in DOMAIN LaidOrderAddExtendedMessage :
        LET laid == LaidOrderAddExtendedMessage[at]
            read == DecodeOrderAddExtendedMessage(laid.sent)
        IN  /\ EncodeOrderAddExtendedMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Order Cancel Message laid out: what each field holds, and the bytes the model sends it as *)
LaidOrderCancelMessage ==
    << [ value |-> [ orderRef     |-> Placed(1, 4),
                     userTag      |-> Placed(5, 8),
                     flags        |-> Placed(13, 1),
                     tableSelect1 |-> Placed(14, 1),
                     shortCode1   |-> Placed(15, 4),
                     tableSelect2 |-> Placed(19, 1),
                     shortCode2   |-> Placed(20, 4),
                     tableSelect3 |-> Placed(24, 1),
                     shortCode3   |-> Placed(25, 4) ],
         sent  |-> Placed(1, 28) ] >>

(* Order Cancel Message writes every byte where the model places it, and reads it from there *)
LayoutOrderCancelMessage ==
    \A at \in DOMAIN LaidOrderCancelMessage :
        LET laid == LaidOrderCancelMessage[at]
            read == DecodeOrderCancelMessage(laid.sent)
        IN  /\ EncodeOrderCancelMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Order Modify Message laid out: what each field holds, and the bytes the model sends it as *)
LaidOrderModifyMessage ==
    << [ value |-> [ orderRef      |-> Placed(1, 4),
                     price         |-> Placed(5, 8),
                     quantity      |-> Placed(13, 4),
                     userTag       |-> Placed(17, 8),
                     flags         |-> Placed(25, 1),
                     tableSelect1  |-> Placed(26, 1),
                     shortCode1    |-> Placed(27, 4),
                     tableSelect2  |-> Placed(31, 1),
                     shortCode2    |-> Placed(32, 4),
                     tableSelect3  |-> Placed(36, 1),
                     shortCode3    |-> Placed(37, 4),
                     orderCapacity |-> Placed(41, 1) ],
         sent  |-> Placed(1, 41) ] >>

(* Order Modify Message writes every byte where the model places it, and reads it from there *)
LayoutOrderModifyMessage ==
    \A at \in DOMAIN LaidOrderModifyMessage :
        LET laid == LaidOrderModifyMessage[at]
            read == DecodeOrderModifyMessage(laid.sent)
        IN  /\ EncodeOrderModifyMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Order Modify Extended Message laid out: what each field holds, and the bytes the model sends it as *)
LaidOrderModifyExtendedMessage ==
    << [ value |-> [ orderRef        |-> Placed(1, 4),
                     price           |-> Placed(5, 8),
                     quantity        |-> Placed(13, 4),
                     userTag         |-> Placed(17, 8),
                     flags           |-> Placed(25, 1),
                     tableSelect1    |-> Placed(26, 1),
                     shortCode1      |-> Placed(27, 4),
                     tableSelect2    |-> Placed(31, 1),
                     shortCode2      |-> Placed(32, 4),
                     tableSelect3    |-> Placed(36, 1),
                     shortCode3      |-> Placed(37, 4),
                     orderCapacity   |-> Placed(41, 1),
                     displayQuantity |-> Placed(42, 4),
                     minQty          |-> Placed(46, 4),
                     reserved8       |-> Placed(50, 8) ],
         sent  |-> Placed(1, 57) ] >>

(* Order Modify Extended Message writes every byte where the model places it, and reads it from there *)
LayoutOrderModifyExtendedMessage ==
    \A at \in DOMAIN LaidOrderModifyExtendedMessage :
        LET laid == LaidOrderModifyExtendedMessage[at]
            read == DecodeOrderModifyExtendedMessage(laid.sent)
        IN  /\ EncodeOrderModifyExtendedMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Order Add Response Message laid out: what each field holds, and the bytes the model sends it as *)
LaidOrderAddResponseMessage ==
    << [ value |-> [ orderRef               |-> Placed(1, 4),
                     marketDataId           |-> Placed(5, 4),
                     orderAddResponseStatus |-> Placed(9, 1),
                     tradedQuantity         |-> Placed(10, 4),
                     timestamp              |-> Placed(14, 8),
                     userTag                |-> Placed(22, 8),
                     orderAddResponseFlags  |-> Placed(30, 1),
                     reserved2              |-> Placed(31, 2) ],
         sent  |-> Placed(1, 32) ] >>

(* Order Add Response Message writes every byte where the model places it, and reads it from there *)
LayoutOrderAddResponseMessage ==
    \A at \in DOMAIN LaidOrderAddResponseMessage :
        LET laid == LaidOrderAddResponseMessage[at]
            read == DecodeOrderAddResponseMessage(laid.sent)
        IN  /\ EncodeOrderAddResponseMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Order Cancel Response Message laid out: what each field holds, and the bytes the model sends it as *)
LaidOrderCancelResponseMessage ==
    << [ value |-> [ orderRef                  |-> Placed(1, 4),
                     requestRef                |-> Placed(5, 4),
                     orderCancelResponseStatus |-> Placed(9, 1),
                     cancellationTimestamp     |-> Placed(10, 8),
                     userTag                   |-> Placed(18, 8),
                     reserved2                 |-> Placed(26, 2) ],
         sent  |-> Placed(1, 27) ] >>

(* Order Cancel Response Message writes every byte where the model places it, and reads it from there *)
LayoutOrderCancelResponseMessage ==
    \A at \in DOMAIN LaidOrderCancelResponseMessage :
        LET laid == LaidOrderCancelResponseMessage[at]
            read == DecodeOrderCancelResponseMessage(laid.sent)
        IN  /\ EncodeOrderCancelResponseMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Order Modify Response Message laid out: what each field holds, and the bytes the model sends it as *)
LaidOrderModifyResponseMessage ==
    << [ value |-> [ orderRef                  |-> Placed(1, 4),
                     requestRef                |-> Placed(5, 4),
                     orderModifyResponseStatus |-> Placed(9, 1),
                     modificationTimestamp     |-> Placed(10, 8),
                     userTag                   |-> Placed(18, 8),
                     orderModifyResponseFlags  |-> Placed(26, 1),
                     reserved2                 |-> Placed(27, 2) ],
         sent  |-> Placed(1, 28) ] >>

(* Order Modify Response Message writes every byte where the model places it, and reads it from there *)
LayoutOrderModifyResponseMessage ==
    \A at \in DOMAIN LaidOrderModifyResponseMessage :
        LET laid == LaidOrderModifyResponseMessage[at]
            read == DecodeOrderModifyResponseMessage(laid.sent)
        IN  /\ EncodeOrderModifyResponseMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Iceberg Order Refresh Message laid out: what each field holds, and the bytes the model sends it as *)
LaidIcebergOrderRefreshMessage ==
    << [ value |-> [ orderRef     |-> Placed(1, 4),
                     origAqxOrdId |-> Placed(5, 4),
                     newAqxOrdId  |-> Placed(9, 4),
                     quantity     |-> Placed(13, 4) ],
         sent  |-> Placed(1, 16) ] >>

(* Iceberg Order Refresh Message writes every byte where the model places it, and reads it from there *)
LayoutIcebergOrderRefreshMessage ==
    \A at \in DOMAIN LaidIcebergOrderRefreshMessage :
        LET laid == LaidIcebergOrderRefreshMessage[at]
            read == DecodeIcebergOrderRefreshMessage(laid.sent)
        IN  /\ EncodeIcebergOrderRefreshMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Trade Capture Message laid out: what each field holds, and the bytes the model sends it as *)
LaidTradeCaptureMessage ==
    << [ value |-> [ quantity          |-> Placed(1, 4),
                     price             |-> Placed(5, 8),
                     securityIdLong    |-> Placed(13, 4),
                     tradeCaptureType  |-> Placed(17, 1),
                     tradeCaptureFlags |-> Placed(18, 1),
                     account           |-> Placed(19, 1),
                     userTag           |-> Placed(20, 8) ],
         sent  |-> Placed(1, 27) ] >>

(* Trade Capture Message writes every byte where the model places it, and reads it from there *)
LayoutTradeCaptureMessage ==
    \A at \in DOMAIN LaidTradeCaptureMessage :
        LET laid == LaidTradeCaptureMessage[at]
            read == DecodeTradeCaptureMessage(laid.sent)
        IN  /\ EncodeTradeCaptureMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Trade Capture Response Message laid out: what each field holds, and the bytes the model sends it as *)
LaidTradeCaptureResponseMessage ==
    << [ value |-> [ status     |-> Placed(1, 1),
                     tradeRef   |-> Placed(2, 4),
                     requestRef |-> Placed(6, 4),
                     userTag    |-> Placed(10, 8),
                     reserved2  |-> Placed(18, 2) ],
         sent  |-> Placed(1, 19) ] >>

(* Trade Capture Response Message writes every byte where the model places it, and reads it from there *)
LayoutTradeCaptureResponseMessage ==
    \A at \in DOMAIN LaidTradeCaptureResponseMessage :
        LET laid == LaidTradeCaptureResponseMessage[at]
            read == DecodeTradeCaptureResponseMessage(laid.sent)
        IN  /\ EncodeTradeCaptureResponseMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Trade Message laid out: what each field holds, and the bytes the model sends it as *)
LaidTradeMessage ==
    << [ value |-> [ orderRef        |-> Placed(1, 4),
                     quantity        |-> Placed(5, 4),
                     price           |-> Placed(9, 8),
                     side            |-> Placed(17, 1),
                     tradeRef        |-> Placed(18, 4),
                     ccpCode         |-> Placed(22, 1),
                     liqIndicator    |-> Placed(23, 1),
                     securityIdShort |-> Placed(24, 2),
                     tradeTimestamp  |-> Placed(26, 8),
                     userTag         |-> Placed(34, 8),
                     tradeFlags      |-> Placed(42, 1) ],
         sent  |-> Placed(1, 42) ] >>

(* Trade Message writes every byte where the model places it, and reads it from there *)
LayoutTradeMessage ==
    \A at \in DOMAIN LaidTradeMessage :
        LET laid == LaidTradeMessage[at]
            read == DecodeTradeMessage(laid.sent)
        IN  /\ EncodeTradeMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Trade Bust Message laid out: what each field holds, and the bytes the model sends it as *)
LaidTradeBustMessage ==
    << [ value |-> [ orderRef      |-> Placed(1, 4),
                     quantity      |-> Placed(5, 4),
                     price         |-> Placed(9, 8),
                     side          |-> Placed(17, 1),
                     tradeRef      |-> Placed(18, 4),
                     bustTimestamp |-> Placed(22, 8) ],
         sent  |-> Placed(1, 29) ] >>

(* Trade Bust Message writes every byte where the model places it, and reads it from there *)
LayoutTradeBustMessage ==
    \A at \in DOMAIN LaidTradeBustMessage :
        LET laid == LaidTradeBustMessage[at]
            read == DecodeTradeBustMessage(laid.sent)
        IN  /\ EncodeTradeBustMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Ioi Add Message laid out: what each field holds, and the bytes the model sends it as *)
LaidIoiAddMessage ==
    << [ value |-> [ securityIdShort  |-> Placed(1, 2),
                     ioiOrderType     |-> Placed(3, 1),
                     timeInForce      |-> Placed(4, 1),
                     side             |-> Placed(5, 1),
                     quantity         |-> Placed(6, 4),
                     price            |-> Placed(10, 8),
                     orderCapacity    |-> Placed(18, 1),
                     account          |-> Placed(19, 1),
                     userTag          |-> Placed(20, 8),
                     flags            |-> Placed(28, 1),
                     tableSelect1     |-> Placed(29, 1),
                     shortCode1       |-> Placed(30, 4),
                     tableSelect2     |-> Placed(34, 1),
                     shortCode2       |-> Placed(35, 4),
                     tableSelect3     |-> Placed(39, 1),
                     shortCode3       |-> Placed(40, 4),
                     minQty           |-> Placed(44, 4),
                     ioiExtendedFlags |-> Placed(48, 1),
                     optimXUniverse   |-> Placed(49, 1),
                     blotterBlacklist |-> Placed(50, 50) ],
         sent  |-> Placed(1, 99) ] >>

(* Ioi Add Message writes every byte where the model places it, and reads it from there *)
LayoutIoiAddMessage ==
    \A at \in DOMAIN LaidIoiAddMessage :
        LET laid == LaidIoiAddMessage[at]
            read == DecodeIoiAddMessage(laid.sent)
        IN  /\ EncodeIoiAddMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Ioi Invite Message laid out: what each field holds, and the bytes the model sends it as *)
LaidIoiInviteMessage ==
    << [ value |-> [ orderRef        |-> Placed(1, 4),
                     price           |-> Placed(5, 8),
                     quantity        |-> Placed(13, 4),
                     minQty          |-> Placed(17, 4),
                     inviteTimestamp |-> Placed(21, 8),
                     userTag         |-> Placed(29, 8) ],
         sent  |-> Placed(1, 36) ] >>

(* Ioi Invite Message writes every byte where the model places it, and reads it from there *)
LayoutIoiInviteMessage ==
    \A at \in DOMAIN LaidIoiInviteMessage :
        LET laid == LaidIoiInviteMessage[at]
            read == DecodeIoiInviteMessage(laid.sent)
        IN  /\ EncodeIoiInviteMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Ioi Firmup Message laid out: what each field holds, and the bytes the model sends it as *)
LaidIoiFirmupMessage ==
    << [ value |-> [ orderRef    |-> Placed(1, 4),
                     price       |-> Placed(5, 8),
                     quantity    |-> Placed(13, 4),
                     minQty      |-> Placed(17, 4),
                     userTag     |-> Placed(21, 8),
                     timeInForce |-> Placed(29, 1) ],
         sent  |-> Placed(1, 29) ] >>

(* Ioi Firmup Message writes every byte where the model places it, and reads it from there *)
LayoutIoiFirmupMessage ==
    \A at \in DOMAIN LaidIoiFirmupMessage :
        LET laid == LaidIoiFirmupMessage[at]
            read == DecodeIoiFirmupMessage(laid.sent)
        IN  /\ EncodeIoiFirmupMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Message laid out: what each field holds, and the bytes the model sends it as *)
LaidMessage ==
    LET first ==
            [ msgSeqNo |-> Placed(4, 4),
              payload  |-> [tag |-> LoginMessageCode, body |-> LaidLoginMessage[1].value] ]
    IN
    << [ value |-> first,
         sent  |-> <<47, 0, 1>> \o Placed(4, 4) \o LaidLoginMessage[1].sent ],
       [ value |-> [first EXCEPT !.payload = [tag |-> LoginResponseMessageCode, body |-> LaidLoginResponseMessage[1].value]],
         sent  |-> <<12, 0, 2>> \o Placed(4, 4) \o LaidLoginResponseMessage[1].sent ],
       [ value |-> [first EXCEPT !.payload = [tag |-> HeartbeatCode, body |-> [empty |-> 0]]],
         sent  |-> <<7, 0, 0>> \o Placed(4, 4) ],
       [ value |-> [first EXCEPT !.payload = [tag |-> LogoutRequestMessageCode, body |-> [empty |-> 0]]],
         sent  |-> <<7, 0, 3>> \o Placed(4, 4) ],
       [ value |-> [first EXCEPT !.payload = [tag |-> LogoutMessageCode, body |-> LaidLogoutMessage[1].value]],
         sent  |-> <<40, 0, 4>> \o Placed(4, 4) \o LaidLogoutMessage[1].sent ],
       [ value |-> [first EXCEPT !.payload = [tag |-> OrderAddMessageCode, body |-> LaidOrderAddMessage[1].value]],
         sent  |-> <<50, 0, 5>> \o Placed(4, 4) \o LaidOrderAddMessage[1].sent ],
       [ value |-> [first EXCEPT !.payload = [tag |-> OrderAddExtendedMessageCode, body |-> LaidOrderAddExtendedMessage[1].value]],
         sent  |-> <<95, 0, 21>> \o Placed(4, 4) \o LaidOrderAddExtendedMessage[1].sent ],
       [ value |-> [first EXCEPT !.payload = [tag |-> OrderCancelMessageCode, body |-> LaidOrderCancelMessage[1].value]],
         sent  |-> <<35, 0, 7>> \o Placed(4, 4) \o LaidOrderCancelMessage[1].sent ],
       [ value |-> [first EXCEPT !.payload = [tag |-> OrderModifyMessageCode, body |-> LaidOrderModifyMessage[1].value]],
         sent  |-> <<48, 0, 9>> \o Placed(4, 4) \o LaidOrderModifyMessage[1].sent ],
       [ value |-> [first EXCEPT !.payload = [tag |-> OrderModifyExtendedMessageCode, body |-> LaidOrderModifyExtendedMessage[1].value]],
         sent  |-> <<64, 0, 22>> \o Placed(4, 4) \o LaidOrderModifyExtendedMessage[1].sent ],
       [ value |-> [first EXCEPT !.payload = [tag |-> OrderAddResponseMessageCode, body |-> LaidOrderAddResponseMessage[1].value]],
         sent  |-> <<39, 0, 6>> \o Placed(4, 4) \o LaidOrderAddResponseMessage[1].sent ],
       [ value |-> [first EXCEPT !.payload = [tag |-> OrderCancelResponseMessageCode, body |-> LaidOrderCancelResponseMessage[1].value]],
         sent  |-> <<34, 0, 8>> \o Placed(4, 4) \o LaidOrderCancelResponseMessage[1].sent ],
       [ value |-> [first EXCEPT !.payload = [tag |-> OrderModifyResponseMessageCode, body |-> LaidOrderModifyResponseMessage[1].value]],
         sent  |-> <<35, 0, 10>> \o Placed(4, 4) \o LaidOrderModifyResponseMessage[1].sent ],
       [ value |-> [first EXCEPT !.payload = [tag |-> IcebergOrderRefreshMessageCode, body |-> LaidIcebergOrderRefreshMessage[1].value]],
         sent  |-> <<23, 0, 23>> \o Placed(4, 4) \o LaidIcebergOrderRefreshMessage[1].sent ],
       [ value |-> [first EXCEPT !.payload = [tag |-> TradeCaptureMessageCode, body |-> LaidTradeCaptureMessage[1].value]],
         sent  |-> <<34, 0, 17>> \o Placed(4, 4) \o LaidTradeCaptureMessage[1].sent ],
       [ value |-> [first EXCEPT !.payload = [tag |-> TradeCaptureResponseMessageCode, body |-> LaidTradeCaptureResponseMessage[1].value]],
         sent  |-> <<26, 0, 18>> \o Placed(4, 4) \o LaidTradeCaptureResponseMessage[1].sent ],
       [ value |-> [first EXCEPT !.payload = [tag |-> TradeMessageCode, body |-> LaidTradeMessage[1].value]],
         sent  |-> <<49, 0, 11>> \o Placed(4, 4) \o LaidTradeMessage[1].sent ],
       [ value |-> [first EXCEPT !.payload = [tag |-> TradeBustMessageCode, body |-> LaidTradeBustMessage[1].value]],
         sent  |-> <<36, 0, 12>> \o Placed(4, 4) \o LaidTradeBustMessage[1].sent ],
       [ value |-> [first EXCEPT !.payload = [tag |-> IoiAddMessageCode, body |-> LaidIoiAddMessage[1].value]],
         sent  |-> <<106, 0, 27>> \o Placed(4, 4) \o LaidIoiAddMessage[1].sent ],
       [ value |-> [first EXCEPT !.payload = [tag |-> IoiInviteMessageCode, body |-> LaidIoiInviteMessage[1].value]],
         sent  |-> <<43, 0, 28>> \o Placed(4, 4) \o LaidIoiInviteMessage[1].sent ],
       [ value |-> [first EXCEPT !.payload = [tag |-> IoiFirmupMessageCode, body |-> LaidIoiFirmupMessage[1].value]],
         sent  |-> <<36, 0, 29>> \o Placed(4, 4) \o LaidIoiFirmupMessage[1].sent ] >>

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
    << [ value |-> [ message |-> <<LaidMessage[1].value, LaidMessage[2].value>> ],
         sent  |-> LaidMessage[1].sent \o LaidMessage[2].sent ] >>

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

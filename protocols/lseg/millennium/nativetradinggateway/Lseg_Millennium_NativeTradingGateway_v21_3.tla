------------ MODULE Lseg_Millennium_NativeTradingGateway_v21_3 -------------
(***************************************************************************)
(* London Stock Exchange Native Trading Gateway v21.3                      *)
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
(* Logon Message: 76 bytes                                                 *)
(***************************************************************************)

LogonMessage ==
    [ userName       : Sample(25),
      password       : Sample(25),
      newPassword    : Sample(25),
      messageVersion : Sample(1) ]

EncodeLogonMessage(message) ==
    message.userName
        \o message.password
        \o message.newPassword
        \o message.messageVersion

DecodeLogonMessage(bytes) ==
    LET userName == ReadBytes(bytes, 25) IN IF ~userName.ok THEN Fail ELSE
    LET password == ReadBytes(userName.rest, 25) IN IF ~password.ok THEN Fail ELSE
    LET newPassword == ReadBytes(password.rest, 25) IN IF ~newPassword.ok THEN Fail ELSE
    LET messageVersion == ReadBytes(newPassword.rest, 1) IN IF ~messageVersion.ok THEN Fail ELSE
    Ok([ userName       |-> userName.value,
         password       |-> password.value,
         newPassword    |-> newPassword.value,
         messageVersion |-> messageVersion.value ], messageVersion.rest)

ZeroLogonMessage ==
    [ userName       |-> [i \in 1 .. 25 |-> 0],
      password       |-> [i \in 1 .. 25 |-> 0],
      newPassword    |-> [i \in 1 .. 25 |-> 0],
      messageVersion |-> [i \in 1 .. 1 |-> 0] ]

(* Logon Message at zero, then each field in turn at the values it is checked at *)
CheckedLogonMessage ==
    { ZeroLogonMessage }
        \cup { [ZeroLogonMessage EXCEPT !.userName = one] : one \in Sample(25) }
        \cup { [ZeroLogonMessage EXCEPT !.password = one] : one \in Sample(25) }
        \cup { [ZeroLogonMessage EXCEPT !.newPassword = one] : one \in Sample(25) }
        \cup { [ZeroLogonMessage EXCEPT !.messageVersion = one] : one \in Sample(1) }

(***************************************************************************)
(* Logon Reply Message: 34 bytes                                           *)
(***************************************************************************)

LogonReplyMessage ==
    [ rejectCode             : Sample(4),
      passwordExpiryDayCount : Sample(30) ]

EncodeLogonReplyMessage(message) ==
    message.rejectCode
        \o message.passwordExpiryDayCount

DecodeLogonReplyMessage(bytes) ==
    LET rejectCode == ReadBytes(bytes, 4) IN IF ~rejectCode.ok THEN Fail ELSE
    LET passwordExpiryDayCount == ReadBytes(rejectCode.rest, 30) IN IF ~passwordExpiryDayCount.ok THEN Fail ELSE
    Ok([ rejectCode             |-> rejectCode.value,
         passwordExpiryDayCount |-> passwordExpiryDayCount.value ], passwordExpiryDayCount.rest)

ZeroLogonReplyMessage ==
    [ rejectCode             |-> [i \in 1 .. 4 |-> 0],
      passwordExpiryDayCount |-> [i \in 1 .. 30 |-> 0] ]

(* Logon Reply Message at zero, then each field in turn at the values it is checked at *)
CheckedLogonReplyMessage ==
    { ZeroLogonReplyMessage }
        \cup { [ZeroLogonReplyMessage EXCEPT !.rejectCode = one] : one \in Sample(4) }
        \cup { [ZeroLogonReplyMessage EXCEPT !.passwordExpiryDayCount = one] : one \in Sample(30) }

(***************************************************************************)
(* Logout Message: 20 bytes                                                *)
(***************************************************************************)

LogoutMessage ==
    [ reason : Sample(20) ]

EncodeLogoutMessage(message) ==
    message.reason

DecodeLogoutMessage(bytes) ==
    LET reason == ReadBytes(bytes, 20) IN IF ~reason.ok THEN Fail ELSE
    Ok([ reason |-> reason.value ], reason.rest)

ZeroLogoutMessage ==
    [ reason |-> [i \in 1 .. 20 |-> 0] ]

(* Logout Message at zero, then each field in turn at the values it is checked at *)
CheckedLogoutMessage ==
    { ZeroLogoutMessage }
        \cup { [ZeroLogoutMessage EXCEPT !.reason = one] : one \in Sample(20) }

(***************************************************************************)
(* Reject Message: 55 bytes                                                *)
(***************************************************************************)

RejectMessage ==
    [ rejectCode          : Sample(4),
      rejectReason        : Sample(30),
      rejectedMessageType : Sample(1),
      clientOrderId       : Sample(20) ]

EncodeRejectMessage(message) ==
    message.rejectCode
        \o message.rejectReason
        \o message.rejectedMessageType
        \o message.clientOrderId

DecodeRejectMessage(bytes) ==
    LET rejectCode == ReadBytes(bytes, 4) IN IF ~rejectCode.ok THEN Fail ELSE
    LET rejectReason == ReadBytes(rejectCode.rest, 30) IN IF ~rejectReason.ok THEN Fail ELSE
    LET rejectedMessageType == ReadBytes(rejectReason.rest, 1) IN IF ~rejectedMessageType.ok THEN Fail ELSE
    LET clientOrderId == ReadBytes(rejectedMessageType.rest, 20) IN IF ~clientOrderId.ok THEN Fail ELSE
    Ok([ rejectCode          |-> rejectCode.value,
         rejectReason        |-> rejectReason.value,
         rejectedMessageType |-> rejectedMessageType.value,
         clientOrderId       |-> clientOrderId.value ], clientOrderId.rest)

ZeroRejectMessage ==
    [ rejectCode          |-> [i \in 1 .. 4 |-> 0],
      rejectReason        |-> [i \in 1 .. 30 |-> 0],
      rejectedMessageType |-> [i \in 1 .. 1 |-> 0],
      clientOrderId       |-> [i \in 1 .. 20 |-> 0] ]

(* Reject Message at zero, then each field in turn at the values it is checked at *)
CheckedRejectMessage ==
    { ZeroRejectMessage }
        \cup { [ZeroRejectMessage EXCEPT !.rejectCode = one] : one \in Sample(4) }
        \cup { [ZeroRejectMessage EXCEPT !.rejectReason = one] : one \in Sample(30) }
        \cup { [ZeroRejectMessage EXCEPT !.rejectedMessageType = one] : one \in Sample(1) }
        \cup { [ZeroRejectMessage EXCEPT !.clientOrderId = one] : one \in Sample(20) }

(***************************************************************************)
(* System Status Message: 2 bytes                                          *)
(***************************************************************************)

SystemStatusMessage ==
    [ appId     : Sample(1),
      appStatus : Sample(1) ]

EncodeSystemStatusMessage(message) ==
    message.appId
        \o message.appStatus

DecodeSystemStatusMessage(bytes) ==
    LET appId == ReadBytes(bytes, 1) IN IF ~appId.ok THEN Fail ELSE
    LET appStatus == ReadBytes(appId.rest, 1) IN IF ~appStatus.ok THEN Fail ELSE
    Ok([ appId     |-> appId.value,
         appStatus |-> appStatus.value ], appStatus.rest)

ZeroSystemStatusMessage ==
    [ appId     |-> [i \in 1 .. 1 |-> 0],
      appStatus |-> [i \in 1 .. 1 |-> 0] ]

(* System Status Message at zero, then each field in turn at the values it is checked at *)
CheckedSystemStatusMessage ==
    { ZeroSystemStatusMessage }
        \cup { [ZeroSystemStatusMessage EXCEPT !.appId = one] : one \in Sample(1) }
        \cup { [ZeroSystemStatusMessage EXCEPT !.appStatus = one] : one \in Sample(1) }

(***************************************************************************)
(* New Order Message: 121 bytes                                            *)
(***************************************************************************)

NewOrderMessage ==
    [ clientOrderId           : Sample(20),
      traderId                : Sample(11),
      account                 : Sample(10),
      clearingAccount         : Sample(1),
      instrumentId            : Sample(4),
      miFidFlags              : Sample(1),
      partyRoleQualifiers     : Sample(1),
      orderType               : Sample(1),
      tif                     : Sample(1),
      expireDateTime          : Sample(4),
      side                    : Sample(1),
      orderQty                : Sample(4),
      displayQty              : Sample(4),
      limitPrice              : Sample(8),
      capacity                : Sample(1),
      autoCancel              : Sample(1),
      newOrderOrderSubType    : Sample(1),
      anonymity               : Sample(1),
      stopPrice               : Sample(8),
      passiveOnlyOrder        : Sample(1),
      clientId                : Sample(4),
      investmentDecisionMaker : Sample(4),
      groupId                 : Sample(1),
      minimumQuantity         : Sample(4),
      executingTrader         : Sample(4),
      offset                  : Sample(4),
      newOrderPeggedExecInst  : Sample(1),
      ownerType               : Sample(1),
      reserved14              : Sample(14) ]

EncodeNewOrderMessage(message) ==
    message.clientOrderId
        \o message.traderId
        \o message.account
        \o message.clearingAccount
        \o message.instrumentId
        \o message.miFidFlags
        \o message.partyRoleQualifiers
        \o message.orderType
        \o message.tif
        \o message.expireDateTime
        \o message.side
        \o message.orderQty
        \o message.displayQty
        \o message.limitPrice
        \o message.capacity
        \o message.autoCancel
        \o message.newOrderOrderSubType
        \o message.anonymity
        \o message.stopPrice
        \o message.passiveOnlyOrder
        \o message.clientId
        \o message.investmentDecisionMaker
        \o message.groupId
        \o message.minimumQuantity
        \o message.executingTrader
        \o message.offset
        \o message.newOrderPeggedExecInst
        \o message.ownerType
        \o message.reserved14

DecodeNewOrderMessage(bytes) ==
    LET clientOrderId == ReadBytes(bytes, 20) IN IF ~clientOrderId.ok THEN Fail ELSE
    LET traderId == ReadBytes(clientOrderId.rest, 11) IN IF ~traderId.ok THEN Fail ELSE
    LET account == ReadBytes(traderId.rest, 10) IN IF ~account.ok THEN Fail ELSE
    LET clearingAccount == ReadBytes(account.rest, 1) IN IF ~clearingAccount.ok THEN Fail ELSE
    LET instrumentId == ReadBytes(clearingAccount.rest, 4) IN IF ~instrumentId.ok THEN Fail ELSE
    LET miFidFlags == ReadBytes(instrumentId.rest, 1) IN IF ~miFidFlags.ok THEN Fail ELSE
    LET partyRoleQualifiers == ReadBytes(miFidFlags.rest, 1) IN IF ~partyRoleQualifiers.ok THEN Fail ELSE
    LET orderType == ReadBytes(partyRoleQualifiers.rest, 1) IN IF ~orderType.ok THEN Fail ELSE
    LET tif == ReadBytes(orderType.rest, 1) IN IF ~tif.ok THEN Fail ELSE
    LET expireDateTime == ReadBytes(tif.rest, 4) IN IF ~expireDateTime.ok THEN Fail ELSE
    LET side == ReadBytes(expireDateTime.rest, 1) IN IF ~side.ok THEN Fail ELSE
    LET orderQty == ReadBytes(side.rest, 4) IN IF ~orderQty.ok THEN Fail ELSE
    LET displayQty == ReadBytes(orderQty.rest, 4) IN IF ~displayQty.ok THEN Fail ELSE
    LET limitPrice == ReadBytes(displayQty.rest, 8) IN IF ~limitPrice.ok THEN Fail ELSE
    LET capacity == ReadBytes(limitPrice.rest, 1) IN IF ~capacity.ok THEN Fail ELSE
    LET autoCancel == ReadBytes(capacity.rest, 1) IN IF ~autoCancel.ok THEN Fail ELSE
    LET newOrderOrderSubType == ReadBytes(autoCancel.rest, 1) IN IF ~newOrderOrderSubType.ok THEN Fail ELSE
    LET anonymity == ReadBytes(newOrderOrderSubType.rest, 1) IN IF ~anonymity.ok THEN Fail ELSE
    LET stopPrice == ReadBytes(anonymity.rest, 8) IN IF ~stopPrice.ok THEN Fail ELSE
    LET passiveOnlyOrder == ReadBytes(stopPrice.rest, 1) IN IF ~passiveOnlyOrder.ok THEN Fail ELSE
    LET clientId == ReadBytes(passiveOnlyOrder.rest, 4) IN IF ~clientId.ok THEN Fail ELSE
    LET investmentDecisionMaker == ReadBytes(clientId.rest, 4) IN IF ~investmentDecisionMaker.ok THEN Fail ELSE
    LET groupId == ReadBytes(investmentDecisionMaker.rest, 1) IN IF ~groupId.ok THEN Fail ELSE
    LET minimumQuantity == ReadBytes(groupId.rest, 4) IN IF ~minimumQuantity.ok THEN Fail ELSE
    LET executingTrader == ReadBytes(minimumQuantity.rest, 4) IN IF ~executingTrader.ok THEN Fail ELSE
    LET offset == ReadBytes(executingTrader.rest, 4) IN IF ~offset.ok THEN Fail ELSE
    LET newOrderPeggedExecInst == ReadBytes(offset.rest, 1) IN IF ~newOrderPeggedExecInst.ok THEN Fail ELSE
    LET ownerType == ReadBytes(newOrderPeggedExecInst.rest, 1) IN IF ~ownerType.ok THEN Fail ELSE
    LET reserved14 == ReadBytes(ownerType.rest, 14) IN IF ~reserved14.ok THEN Fail ELSE
    Ok([ clientOrderId           |-> clientOrderId.value,
         traderId                |-> traderId.value,
         account                 |-> account.value,
         clearingAccount         |-> clearingAccount.value,
         instrumentId            |-> instrumentId.value,
         miFidFlags              |-> miFidFlags.value,
         partyRoleQualifiers     |-> partyRoleQualifiers.value,
         orderType               |-> orderType.value,
         tif                     |-> tif.value,
         expireDateTime          |-> expireDateTime.value,
         side                    |-> side.value,
         orderQty                |-> orderQty.value,
         displayQty              |-> displayQty.value,
         limitPrice              |-> limitPrice.value,
         capacity                |-> capacity.value,
         autoCancel              |-> autoCancel.value,
         newOrderOrderSubType    |-> newOrderOrderSubType.value,
         anonymity               |-> anonymity.value,
         stopPrice               |-> stopPrice.value,
         passiveOnlyOrder        |-> passiveOnlyOrder.value,
         clientId                |-> clientId.value,
         investmentDecisionMaker |-> investmentDecisionMaker.value,
         groupId                 |-> groupId.value,
         minimumQuantity         |-> minimumQuantity.value,
         executingTrader         |-> executingTrader.value,
         offset                  |-> offset.value,
         newOrderPeggedExecInst  |-> newOrderPeggedExecInst.value,
         ownerType               |-> ownerType.value,
         reserved14              |-> reserved14.value ], reserved14.rest)

ZeroNewOrderMessage ==
    [ clientOrderId           |-> [i \in 1 .. 20 |-> 0],
      traderId                |-> [i \in 1 .. 11 |-> 0],
      account                 |-> [i \in 1 .. 10 |-> 0],
      clearingAccount         |-> [i \in 1 .. 1 |-> 0],
      instrumentId            |-> [i \in 1 .. 4 |-> 0],
      miFidFlags              |-> [i \in 1 .. 1 |-> 0],
      partyRoleQualifiers     |-> [i \in 1 .. 1 |-> 0],
      orderType               |-> [i \in 1 .. 1 |-> 0],
      tif                     |-> [i \in 1 .. 1 |-> 0],
      expireDateTime          |-> [i \in 1 .. 4 |-> 0],
      side                    |-> [i \in 1 .. 1 |-> 0],
      orderQty                |-> [i \in 1 .. 4 |-> 0],
      displayQty              |-> [i \in 1 .. 4 |-> 0],
      limitPrice              |-> [i \in 1 .. 8 |-> 0],
      capacity                |-> [i \in 1 .. 1 |-> 0],
      autoCancel              |-> [i \in 1 .. 1 |-> 0],
      newOrderOrderSubType    |-> [i \in 1 .. 1 |-> 0],
      anonymity               |-> [i \in 1 .. 1 |-> 0],
      stopPrice               |-> [i \in 1 .. 8 |-> 0],
      passiveOnlyOrder        |-> [i \in 1 .. 1 |-> 0],
      clientId                |-> [i \in 1 .. 4 |-> 0],
      investmentDecisionMaker |-> [i \in 1 .. 4 |-> 0],
      groupId                 |-> [i \in 1 .. 1 |-> 0],
      minimumQuantity         |-> [i \in 1 .. 4 |-> 0],
      executingTrader         |-> [i \in 1 .. 4 |-> 0],
      offset                  |-> [i \in 1 .. 4 |-> 0],
      newOrderPeggedExecInst  |-> [i \in 1 .. 1 |-> 0],
      ownerType               |-> [i \in 1 .. 1 |-> 0],
      reserved14              |-> [i \in 1 .. 14 |-> 0] ]

(* New Order Message at zero, then each field in turn at the values it is checked at *)
CheckedNewOrderMessage ==
    { ZeroNewOrderMessage }
        \cup { [ZeroNewOrderMessage EXCEPT !.clientOrderId = one] : one \in Sample(20) }
        \cup { [ZeroNewOrderMessage EXCEPT !.traderId = one] : one \in Sample(11) }
        \cup { [ZeroNewOrderMessage EXCEPT !.account = one] : one \in Sample(10) }
        \cup { [ZeroNewOrderMessage EXCEPT !.clearingAccount = one] : one \in Sample(1) }
        \cup { [ZeroNewOrderMessage EXCEPT !.instrumentId = one] : one \in Sample(4) }
        \cup { [ZeroNewOrderMessage EXCEPT !.miFidFlags = one] : one \in Sample(1) }
        \cup { [ZeroNewOrderMessage EXCEPT !.partyRoleQualifiers = one] : one \in Sample(1) }
        \cup { [ZeroNewOrderMessage EXCEPT !.orderType = one] : one \in Sample(1) }
        \cup { [ZeroNewOrderMessage EXCEPT !.tif = one] : one \in Sample(1) }
        \cup { [ZeroNewOrderMessage EXCEPT !.expireDateTime = one] : one \in Sample(4) }
        \cup { [ZeroNewOrderMessage EXCEPT !.side = one] : one \in Sample(1) }
        \cup { [ZeroNewOrderMessage EXCEPT !.orderQty = one] : one \in Sample(4) }
        \cup { [ZeroNewOrderMessage EXCEPT !.displayQty = one] : one \in Sample(4) }
        \cup { [ZeroNewOrderMessage EXCEPT !.limitPrice = one] : one \in Sample(8) }
        \cup { [ZeroNewOrderMessage EXCEPT !.capacity = one] : one \in Sample(1) }
        \cup { [ZeroNewOrderMessage EXCEPT !.autoCancel = one] : one \in Sample(1) }
        \cup { [ZeroNewOrderMessage EXCEPT !.newOrderOrderSubType = one] : one \in Sample(1) }
        \cup { [ZeroNewOrderMessage EXCEPT !.anonymity = one] : one \in Sample(1) }
        \cup { [ZeroNewOrderMessage EXCEPT !.stopPrice = one] : one \in Sample(8) }
        \cup { [ZeroNewOrderMessage EXCEPT !.passiveOnlyOrder = one] : one \in Sample(1) }
        \cup { [ZeroNewOrderMessage EXCEPT !.clientId = one] : one \in Sample(4) }
        \cup { [ZeroNewOrderMessage EXCEPT !.investmentDecisionMaker = one] : one \in Sample(4) }
        \cup { [ZeroNewOrderMessage EXCEPT !.groupId = one] : one \in Sample(1) }
        \cup { [ZeroNewOrderMessage EXCEPT !.minimumQuantity = one] : one \in Sample(4) }
        \cup { [ZeroNewOrderMessage EXCEPT !.executingTrader = one] : one \in Sample(4) }
        \cup { [ZeroNewOrderMessage EXCEPT !.offset = one] : one \in Sample(4) }
        \cup { [ZeroNewOrderMessage EXCEPT !.newOrderPeggedExecInst = one] : one \in Sample(1) }
        \cup { [ZeroNewOrderMessage EXCEPT !.ownerType = one] : one \in Sample(1) }
        \cup { [ZeroNewOrderMessage EXCEPT !.reserved14 = one] : one \in Sample(14) }

(***************************************************************************)
(* New Quote Message: 77 bytes                                             *)
(***************************************************************************)

NewQuoteMessage ==
    [ clientOrderId           : Sample(20),
      traderId                : Sample(11),
      clearingAccount         : Sample(1),
      instrumentId            : Sample(4),
      bidPrice                : Sample(8),
      bidSize                 : Sample(4),
      askPrice                : Sample(8),
      askSize                 : Sample(4),
      capacity                : Sample(1),
      autoCancel              : Sample(1),
      clientId                : Sample(4),
      investmentDecisionMaker : Sample(4),
      executingTrader         : Sample(4),
      miFidFlags              : Sample(1),
      partyRoleQualifiers     : Sample(1),
      newQuotePeggedExecInst  : Sample(1) ]

EncodeNewQuoteMessage(message) ==
    message.clientOrderId
        \o message.traderId
        \o message.clearingAccount
        \o message.instrumentId
        \o message.bidPrice
        \o message.bidSize
        \o message.askPrice
        \o message.askSize
        \o message.capacity
        \o message.autoCancel
        \o message.clientId
        \o message.investmentDecisionMaker
        \o message.executingTrader
        \o message.miFidFlags
        \o message.partyRoleQualifiers
        \o message.newQuotePeggedExecInst

DecodeNewQuoteMessage(bytes) ==
    LET clientOrderId == ReadBytes(bytes, 20) IN IF ~clientOrderId.ok THEN Fail ELSE
    LET traderId == ReadBytes(clientOrderId.rest, 11) IN IF ~traderId.ok THEN Fail ELSE
    LET clearingAccount == ReadBytes(traderId.rest, 1) IN IF ~clearingAccount.ok THEN Fail ELSE
    LET instrumentId == ReadBytes(clearingAccount.rest, 4) IN IF ~instrumentId.ok THEN Fail ELSE
    LET bidPrice == ReadBytes(instrumentId.rest, 8) IN IF ~bidPrice.ok THEN Fail ELSE
    LET bidSize == ReadBytes(bidPrice.rest, 4) IN IF ~bidSize.ok THEN Fail ELSE
    LET askPrice == ReadBytes(bidSize.rest, 8) IN IF ~askPrice.ok THEN Fail ELSE
    LET askSize == ReadBytes(askPrice.rest, 4) IN IF ~askSize.ok THEN Fail ELSE
    LET capacity == ReadBytes(askSize.rest, 1) IN IF ~capacity.ok THEN Fail ELSE
    LET autoCancel == ReadBytes(capacity.rest, 1) IN IF ~autoCancel.ok THEN Fail ELSE
    LET clientId == ReadBytes(autoCancel.rest, 4) IN IF ~clientId.ok THEN Fail ELSE
    LET investmentDecisionMaker == ReadBytes(clientId.rest, 4) IN IF ~investmentDecisionMaker.ok THEN Fail ELSE
    LET executingTrader == ReadBytes(investmentDecisionMaker.rest, 4) IN IF ~executingTrader.ok THEN Fail ELSE
    LET miFidFlags == ReadBytes(executingTrader.rest, 1) IN IF ~miFidFlags.ok THEN Fail ELSE
    LET partyRoleQualifiers == ReadBytes(miFidFlags.rest, 1) IN IF ~partyRoleQualifiers.ok THEN Fail ELSE
    LET newQuotePeggedExecInst == ReadBytes(partyRoleQualifiers.rest, 1) IN IF ~newQuotePeggedExecInst.ok THEN Fail ELSE
    Ok([ clientOrderId           |-> clientOrderId.value,
         traderId                |-> traderId.value,
         clearingAccount         |-> clearingAccount.value,
         instrumentId            |-> instrumentId.value,
         bidPrice                |-> bidPrice.value,
         bidSize                 |-> bidSize.value,
         askPrice                |-> askPrice.value,
         askSize                 |-> askSize.value,
         capacity                |-> capacity.value,
         autoCancel              |-> autoCancel.value,
         clientId                |-> clientId.value,
         investmentDecisionMaker |-> investmentDecisionMaker.value,
         executingTrader         |-> executingTrader.value,
         miFidFlags              |-> miFidFlags.value,
         partyRoleQualifiers     |-> partyRoleQualifiers.value,
         newQuotePeggedExecInst  |-> newQuotePeggedExecInst.value ], newQuotePeggedExecInst.rest)

ZeroNewQuoteMessage ==
    [ clientOrderId           |-> [i \in 1 .. 20 |-> 0],
      traderId                |-> [i \in 1 .. 11 |-> 0],
      clearingAccount         |-> [i \in 1 .. 1 |-> 0],
      instrumentId            |-> [i \in 1 .. 4 |-> 0],
      bidPrice                |-> [i \in 1 .. 8 |-> 0],
      bidSize                 |-> [i \in 1 .. 4 |-> 0],
      askPrice                |-> [i \in 1 .. 8 |-> 0],
      askSize                 |-> [i \in 1 .. 4 |-> 0],
      capacity                |-> [i \in 1 .. 1 |-> 0],
      autoCancel              |-> [i \in 1 .. 1 |-> 0],
      clientId                |-> [i \in 1 .. 4 |-> 0],
      investmentDecisionMaker |-> [i \in 1 .. 4 |-> 0],
      executingTrader         |-> [i \in 1 .. 4 |-> 0],
      miFidFlags              |-> [i \in 1 .. 1 |-> 0],
      partyRoleQualifiers     |-> [i \in 1 .. 1 |-> 0],
      newQuotePeggedExecInst  |-> [i \in 1 .. 1 |-> 0] ]

(* New Quote Message at zero, then each field in turn at the values it is checked at *)
CheckedNewQuoteMessage ==
    { ZeroNewQuoteMessage }
        \cup { [ZeroNewQuoteMessage EXCEPT !.clientOrderId = one] : one \in Sample(20) }
        \cup { [ZeroNewQuoteMessage EXCEPT !.traderId = one] : one \in Sample(11) }
        \cup { [ZeroNewQuoteMessage EXCEPT !.clearingAccount = one] : one \in Sample(1) }
        \cup { [ZeroNewQuoteMessage EXCEPT !.instrumentId = one] : one \in Sample(4) }
        \cup { [ZeroNewQuoteMessage EXCEPT !.bidPrice = one] : one \in Sample(8) }
        \cup { [ZeroNewQuoteMessage EXCEPT !.bidSize = one] : one \in Sample(4) }
        \cup { [ZeroNewQuoteMessage EXCEPT !.askPrice = one] : one \in Sample(8) }
        \cup { [ZeroNewQuoteMessage EXCEPT !.askSize = one] : one \in Sample(4) }
        \cup { [ZeroNewQuoteMessage EXCEPT !.capacity = one] : one \in Sample(1) }
        \cup { [ZeroNewQuoteMessage EXCEPT !.autoCancel = one] : one \in Sample(1) }
        \cup { [ZeroNewQuoteMessage EXCEPT !.clientId = one] : one \in Sample(4) }
        \cup { [ZeroNewQuoteMessage EXCEPT !.investmentDecisionMaker = one] : one \in Sample(4) }
        \cup { [ZeroNewQuoteMessage EXCEPT !.executingTrader = one] : one \in Sample(4) }
        \cup { [ZeroNewQuoteMessage EXCEPT !.miFidFlags = one] : one \in Sample(1) }
        \cup { [ZeroNewQuoteMessage EXCEPT !.partyRoleQualifiers = one] : one \in Sample(1) }
        \cup { [ZeroNewQuoteMessage EXCEPT !.newQuotePeggedExecInst = one] : one \in Sample(1) }

(***************************************************************************)
(* Order Cancel Replace Request Message: 112 bytes                         *)
(***************************************************************************)

OrderCancelReplaceRequestMessage ==
    [ clientOrderId         : Sample(20),
      originalClientOrderId : Sample(20),
      orderId               : Sample(12),
      instrumentId          : Sample(4),
      groupId               : Sample(1),
      reserved1             : Sample(1),
      expireDateTime        : Sample(4),
      orderQty              : Sample(4),
      displayQty            : Sample(4),
      limitPrice            : Sample(8),
      account               : Sample(10),
      secondReserved1       : Sample(1),
      side                  : Sample(1),
      stopPrice             : Sample(8),
      passiveOnlyOrder      : Sample(1),
      offset                : Sample(4),
      reserved5             : Sample(5),
      minimumQuantity       : Sample(4) ]

EncodeOrderCancelReplaceRequestMessage(message) ==
    message.clientOrderId
        \o message.originalClientOrderId
        \o message.orderId
        \o message.instrumentId
        \o message.groupId
        \o message.reserved1
        \o message.expireDateTime
        \o message.orderQty
        \o message.displayQty
        \o message.limitPrice
        \o message.account
        \o message.secondReserved1
        \o message.side
        \o message.stopPrice
        \o message.passiveOnlyOrder
        \o message.offset
        \o message.reserved5
        \o message.minimumQuantity

DecodeOrderCancelReplaceRequestMessage(bytes) ==
    LET clientOrderId == ReadBytes(bytes, 20) IN IF ~clientOrderId.ok THEN Fail ELSE
    LET originalClientOrderId == ReadBytes(clientOrderId.rest, 20) IN IF ~originalClientOrderId.ok THEN Fail ELSE
    LET orderId == ReadBytes(originalClientOrderId.rest, 12) IN IF ~orderId.ok THEN Fail ELSE
    LET instrumentId == ReadBytes(orderId.rest, 4) IN IF ~instrumentId.ok THEN Fail ELSE
    LET groupId == ReadBytes(instrumentId.rest, 1) IN IF ~groupId.ok THEN Fail ELSE
    LET reserved1 == ReadBytes(groupId.rest, 1) IN IF ~reserved1.ok THEN Fail ELSE
    LET expireDateTime == ReadBytes(reserved1.rest, 4) IN IF ~expireDateTime.ok THEN Fail ELSE
    LET orderQty == ReadBytes(expireDateTime.rest, 4) IN IF ~orderQty.ok THEN Fail ELSE
    LET displayQty == ReadBytes(orderQty.rest, 4) IN IF ~displayQty.ok THEN Fail ELSE
    LET limitPrice == ReadBytes(displayQty.rest, 8) IN IF ~limitPrice.ok THEN Fail ELSE
    LET account == ReadBytes(limitPrice.rest, 10) IN IF ~account.ok THEN Fail ELSE
    LET secondReserved1 == ReadBytes(account.rest, 1) IN IF ~secondReserved1.ok THEN Fail ELSE
    LET side == ReadBytes(secondReserved1.rest, 1) IN IF ~side.ok THEN Fail ELSE
    LET stopPrice == ReadBytes(side.rest, 8) IN IF ~stopPrice.ok THEN Fail ELSE
    LET passiveOnlyOrder == ReadBytes(stopPrice.rest, 1) IN IF ~passiveOnlyOrder.ok THEN Fail ELSE
    LET offset == ReadBytes(passiveOnlyOrder.rest, 4) IN IF ~offset.ok THEN Fail ELSE
    LET reserved5 == ReadBytes(offset.rest, 5) IN IF ~reserved5.ok THEN Fail ELSE
    LET minimumQuantity == ReadBytes(reserved5.rest, 4) IN IF ~minimumQuantity.ok THEN Fail ELSE
    Ok([ clientOrderId         |-> clientOrderId.value,
         originalClientOrderId |-> originalClientOrderId.value,
         orderId               |-> orderId.value,
         instrumentId          |-> instrumentId.value,
         groupId               |-> groupId.value,
         reserved1             |-> reserved1.value,
         expireDateTime        |-> expireDateTime.value,
         orderQty              |-> orderQty.value,
         displayQty            |-> displayQty.value,
         limitPrice            |-> limitPrice.value,
         account               |-> account.value,
         secondReserved1       |-> secondReserved1.value,
         side                  |-> side.value,
         stopPrice             |-> stopPrice.value,
         passiveOnlyOrder      |-> passiveOnlyOrder.value,
         offset                |-> offset.value,
         reserved5             |-> reserved5.value,
         minimumQuantity       |-> minimumQuantity.value ], minimumQuantity.rest)

ZeroOrderCancelReplaceRequestMessage ==
    [ clientOrderId         |-> [i \in 1 .. 20 |-> 0],
      originalClientOrderId |-> [i \in 1 .. 20 |-> 0],
      orderId               |-> [i \in 1 .. 12 |-> 0],
      instrumentId          |-> [i \in 1 .. 4 |-> 0],
      groupId               |-> [i \in 1 .. 1 |-> 0],
      reserved1             |-> [i \in 1 .. 1 |-> 0],
      expireDateTime        |-> [i \in 1 .. 4 |-> 0],
      orderQty              |-> [i \in 1 .. 4 |-> 0],
      displayQty            |-> [i \in 1 .. 4 |-> 0],
      limitPrice            |-> [i \in 1 .. 8 |-> 0],
      account               |-> [i \in 1 .. 10 |-> 0],
      secondReserved1       |-> [i \in 1 .. 1 |-> 0],
      side                  |-> [i \in 1 .. 1 |-> 0],
      stopPrice             |-> [i \in 1 .. 8 |-> 0],
      passiveOnlyOrder      |-> [i \in 1 .. 1 |-> 0],
      offset                |-> [i \in 1 .. 4 |-> 0],
      reserved5             |-> [i \in 1 .. 5 |-> 0],
      minimumQuantity       |-> [i \in 1 .. 4 |-> 0] ]

(* Order Cancel Replace Request Message at zero, then each field in turn at the values it is checked at *)
CheckedOrderCancelReplaceRequestMessage ==
    { ZeroOrderCancelReplaceRequestMessage }
        \cup { [ZeroOrderCancelReplaceRequestMessage EXCEPT !.clientOrderId = one] : one \in Sample(20) }
        \cup { [ZeroOrderCancelReplaceRequestMessage EXCEPT !.originalClientOrderId = one] : one \in Sample(20) }
        \cup { [ZeroOrderCancelReplaceRequestMessage EXCEPT !.orderId = one] : one \in Sample(12) }
        \cup { [ZeroOrderCancelReplaceRequestMessage EXCEPT !.instrumentId = one] : one \in Sample(4) }
        \cup { [ZeroOrderCancelReplaceRequestMessage EXCEPT !.groupId = one] : one \in Sample(1) }
        \cup { [ZeroOrderCancelReplaceRequestMessage EXCEPT !.reserved1 = one] : one \in Sample(1) }
        \cup { [ZeroOrderCancelReplaceRequestMessage EXCEPT !.expireDateTime = one] : one \in Sample(4) }
        \cup { [ZeroOrderCancelReplaceRequestMessage EXCEPT !.orderQty = one] : one \in Sample(4) }
        \cup { [ZeroOrderCancelReplaceRequestMessage EXCEPT !.displayQty = one] : one \in Sample(4) }
        \cup { [ZeroOrderCancelReplaceRequestMessage EXCEPT !.limitPrice = one] : one \in Sample(8) }
        \cup { [ZeroOrderCancelReplaceRequestMessage EXCEPT !.account = one] : one \in Sample(10) }
        \cup { [ZeroOrderCancelReplaceRequestMessage EXCEPT !.secondReserved1 = one] : one \in Sample(1) }
        \cup { [ZeroOrderCancelReplaceRequestMessage EXCEPT !.side = one] : one \in Sample(1) }
        \cup { [ZeroOrderCancelReplaceRequestMessage EXCEPT !.stopPrice = one] : one \in Sample(8) }
        \cup { [ZeroOrderCancelReplaceRequestMessage EXCEPT !.passiveOnlyOrder = one] : one \in Sample(1) }
        \cup { [ZeroOrderCancelReplaceRequestMessage EXCEPT !.offset = one] : one \in Sample(4) }
        \cup { [ZeroOrderCancelReplaceRequestMessage EXCEPT !.reserved5 = one] : one \in Sample(5) }
        \cup { [ZeroOrderCancelReplaceRequestMessage EXCEPT !.minimumQuantity = one] : one \in Sample(4) }

(***************************************************************************)
(* Order Cancel Request Message: 69 bytes                                  *)
(***************************************************************************)

OrderCancelRequestMessage ==
    [ clientOrderId         : Sample(20),
      originalClientOrderId : Sample(20),
      orderId               : Sample(12),
      instrumentId          : Sample(4),
      reserved1             : Sample(1),
      secondReserved1       : Sample(1),
      side                  : Sample(1),
      rfqId                 : Sample(10) ]

EncodeOrderCancelRequestMessage(message) ==
    message.clientOrderId
        \o message.originalClientOrderId
        \o message.orderId
        \o message.instrumentId
        \o message.reserved1
        \o message.secondReserved1
        \o message.side
        \o message.rfqId

DecodeOrderCancelRequestMessage(bytes) ==
    LET clientOrderId == ReadBytes(bytes, 20) IN IF ~clientOrderId.ok THEN Fail ELSE
    LET originalClientOrderId == ReadBytes(clientOrderId.rest, 20) IN IF ~originalClientOrderId.ok THEN Fail ELSE
    LET orderId == ReadBytes(originalClientOrderId.rest, 12) IN IF ~orderId.ok THEN Fail ELSE
    LET instrumentId == ReadBytes(orderId.rest, 4) IN IF ~instrumentId.ok THEN Fail ELSE
    LET reserved1 == ReadBytes(instrumentId.rest, 1) IN IF ~reserved1.ok THEN Fail ELSE
    LET secondReserved1 == ReadBytes(reserved1.rest, 1) IN IF ~secondReserved1.ok THEN Fail ELSE
    LET side == ReadBytes(secondReserved1.rest, 1) IN IF ~side.ok THEN Fail ELSE
    LET rfqId == ReadBytes(side.rest, 10) IN IF ~rfqId.ok THEN Fail ELSE
    Ok([ clientOrderId         |-> clientOrderId.value,
         originalClientOrderId |-> originalClientOrderId.value,
         orderId               |-> orderId.value,
         instrumentId          |-> instrumentId.value,
         reserved1             |-> reserved1.value,
         secondReserved1       |-> secondReserved1.value,
         side                  |-> side.value,
         rfqId                 |-> rfqId.value ], rfqId.rest)

ZeroOrderCancelRequestMessage ==
    [ clientOrderId         |-> [i \in 1 .. 20 |-> 0],
      originalClientOrderId |-> [i \in 1 .. 20 |-> 0],
      orderId               |-> [i \in 1 .. 12 |-> 0],
      instrumentId          |-> [i \in 1 .. 4 |-> 0],
      reserved1             |-> [i \in 1 .. 1 |-> 0],
      secondReserved1       |-> [i \in 1 .. 1 |-> 0],
      side                  |-> [i \in 1 .. 1 |-> 0],
      rfqId                 |-> [i \in 1 .. 10 |-> 0] ]

(* Order Cancel Request Message at zero, then each field in turn at the values it is checked at *)
CheckedOrderCancelRequestMessage ==
    { ZeroOrderCancelRequestMessage }
        \cup { [ZeroOrderCancelRequestMessage EXCEPT !.clientOrderId = one] : one \in Sample(20) }
        \cup { [ZeroOrderCancelRequestMessage EXCEPT !.originalClientOrderId = one] : one \in Sample(20) }
        \cup { [ZeroOrderCancelRequestMessage EXCEPT !.orderId = one] : one \in Sample(12) }
        \cup { [ZeroOrderCancelRequestMessage EXCEPT !.instrumentId = one] : one \in Sample(4) }
        \cup { [ZeroOrderCancelRequestMessage EXCEPT !.reserved1 = one] : one \in Sample(1) }
        \cup { [ZeroOrderCancelRequestMessage EXCEPT !.secondReserved1 = one] : one \in Sample(1) }
        \cup { [ZeroOrderCancelRequestMessage EXCEPT !.side = one] : one \in Sample(1) }
        \cup { [ZeroOrderCancelRequestMessage EXCEPT !.rfqId = one] : one \in Sample(10) }

(***************************************************************************)
(* Order Mass Cancel Request Message: 42 bytes                             *)
(***************************************************************************)

OrderMassCancelRequestMessage ==
    [ clientOrderId                      : Sample(20),
      massCancelRequestType              : Sample(1),
      instrumentId                       : Sample(4),
      reserved1                          : Sample(1),
      groupId                            : Sample(1),
      segment                            : Sample(4),
      orderMassCancelRequestOrderSubType : Sample(1),
      reserved10                         : Sample(10) ]

EncodeOrderMassCancelRequestMessage(message) ==
    message.clientOrderId
        \o message.massCancelRequestType
        \o message.instrumentId
        \o message.reserved1
        \o message.groupId
        \o message.segment
        \o message.orderMassCancelRequestOrderSubType
        \o message.reserved10

DecodeOrderMassCancelRequestMessage(bytes) ==
    LET clientOrderId == ReadBytes(bytes, 20) IN IF ~clientOrderId.ok THEN Fail ELSE
    LET massCancelRequestType == ReadBytes(clientOrderId.rest, 1) IN IF ~massCancelRequestType.ok THEN Fail ELSE
    LET instrumentId == ReadBytes(massCancelRequestType.rest, 4) IN IF ~instrumentId.ok THEN Fail ELSE
    LET reserved1 == ReadBytes(instrumentId.rest, 1) IN IF ~reserved1.ok THEN Fail ELSE
    LET groupId == ReadBytes(reserved1.rest, 1) IN IF ~groupId.ok THEN Fail ELSE
    LET segment == ReadBytes(groupId.rest, 4) IN IF ~segment.ok THEN Fail ELSE
    LET orderMassCancelRequestOrderSubType == ReadBytes(segment.rest, 1) IN IF ~orderMassCancelRequestOrderSubType.ok THEN Fail ELSE
    LET reserved10 == ReadBytes(orderMassCancelRequestOrderSubType.rest, 10) IN IF ~reserved10.ok THEN Fail ELSE
    Ok([ clientOrderId                      |-> clientOrderId.value,
         massCancelRequestType              |-> massCancelRequestType.value,
         instrumentId                       |-> instrumentId.value,
         reserved1                          |-> reserved1.value,
         groupId                            |-> groupId.value,
         segment                            |-> segment.value,
         orderMassCancelRequestOrderSubType |-> orderMassCancelRequestOrderSubType.value,
         reserved10                         |-> reserved10.value ], reserved10.rest)

ZeroOrderMassCancelRequestMessage ==
    [ clientOrderId                      |-> [i \in 1 .. 20 |-> 0],
      massCancelRequestType              |-> [i \in 1 .. 1 |-> 0],
      instrumentId                       |-> [i \in 1 .. 4 |-> 0],
      reserved1                          |-> [i \in 1 .. 1 |-> 0],
      groupId                            |-> [i \in 1 .. 1 |-> 0],
      segment                            |-> [i \in 1 .. 4 |-> 0],
      orderMassCancelRequestOrderSubType |-> [i \in 1 .. 1 |-> 0],
      reserved10                         |-> [i \in 1 .. 10 |-> 0] ]

(* Order Mass Cancel Request Message at zero, then each field in turn at the values it is checked at *)
CheckedOrderMassCancelRequestMessage ==
    { ZeroOrderMassCancelRequestMessage }
        \cup { [ZeroOrderMassCancelRequestMessage EXCEPT !.clientOrderId = one] : one \in Sample(20) }
        \cup { [ZeroOrderMassCancelRequestMessage EXCEPT !.massCancelRequestType = one] : one \in Sample(1) }
        \cup { [ZeroOrderMassCancelRequestMessage EXCEPT !.instrumentId = one] : one \in Sample(4) }
        \cup { [ZeroOrderMassCancelRequestMessage EXCEPT !.reserved1 = one] : one \in Sample(1) }
        \cup { [ZeroOrderMassCancelRequestMessage EXCEPT !.groupId = one] : one \in Sample(1) }
        \cup { [ZeroOrderMassCancelRequestMessage EXCEPT !.segment = one] : one \in Sample(4) }
        \cup { [ZeroOrderMassCancelRequestMessage EXCEPT !.orderMassCancelRequestOrderSubType = one] : one \in Sample(1) }
        \cup { [ZeroOrderMassCancelRequestMessage EXCEPT !.reserved10 = one] : one \in Sample(10) }

(***************************************************************************)
(* Transact Time: 8 bytes                                                  *)
(***************************************************************************)

TransactTime ==
    [ seconds     : Sample(4),
      nanoseconds : Sample(4) ]

EncodeTransactTime(message) ==
    message.seconds
        \o message.nanoseconds

DecodeTransactTime(bytes) ==
    LET seconds == ReadBytes(bytes, 4) IN IF ~seconds.ok THEN Fail ELSE
    LET nanoseconds == ReadBytes(seconds.rest, 4) IN IF ~nanoseconds.ok THEN Fail ELSE
    Ok([ seconds     |-> seconds.value,
         nanoseconds |-> nanoseconds.value ], nanoseconds.rest)

ZeroTransactTime ==
    [ seconds     |-> [i \in 1 .. 4 |-> 0],
      nanoseconds |-> [i \in 1 .. 4 |-> 0] ]

(* Transact Time at zero, then each field in turn at the values it is checked at *)
CheckedTransactTime ==
    { ZeroTransactTime }
        \cup { [ZeroTransactTime EXCEPT !.seconds = one] : one \in Sample(4) }
        \cup { [ZeroTransactTime EXCEPT !.nanoseconds = one] : one \in Sample(4) }

(***************************************************************************)
(* Execution Report Message: 151 bytes                                     *)
(***************************************************************************)

ExecutionReportMessage ==
    [ appId                         : Sample(1),
      sequenceNo                    : Sample(4),
      executionId                   : Sample(12),
      clientOrderId                 : Sample(20),
      orderId                       : Sample(12),
      execType                      : Sample(1),
      executionReportRefId          : Sample(12),
      executionReportOrderStatus    : Sample(1),
      orderRejectCode               : Sample(4),
      executedPrice                 : Sample(8),
      executedQty                   : Sample(4),
      leavesQty                     : Sample(4),
      waiverFlagsPostTradeFlags     : Sample(1),
      displayQty                    : Sample(4),
      instrumentId                  : Sample(4),
      restatementReason             : Sample(1),
      executionReportPeggedExecInst : Sample(1),
      side                          : Sample(1),
      ownerType                     : Sample(1),
      reserved7                     : Sample(7),
      counterparty                  : Sample(11),
      tradeLiquidityIndicator       : Sample(1),
      tradeMatchId                  : Sample(8),
      transactTime                  : TransactTime,
      lastMarket                    : Sample(1),
      typeOfTrade                   : Sample(1),
      capacity                      : Sample(1),
      reserved1                     : Sample(1),
      publicOrderId                 : Sample(12),
      minimumQuantity               : Sample(4) ]

EncodeExecutionReportMessage(message) ==
    message.appId
        \o message.sequenceNo
        \o message.executionId
        \o message.clientOrderId
        \o message.orderId
        \o message.execType
        \o message.executionReportRefId
        \o message.executionReportOrderStatus
        \o message.orderRejectCode
        \o message.executedPrice
        \o message.executedQty
        \o message.leavesQty
        \o message.waiverFlagsPostTradeFlags
        \o message.displayQty
        \o message.instrumentId
        \o message.restatementReason
        \o message.executionReportPeggedExecInst
        \o message.side
        \o message.ownerType
        \o message.reserved7
        \o message.counterparty
        \o message.tradeLiquidityIndicator
        \o message.tradeMatchId
        \o EncodeTransactTime(message.transactTime)
        \o message.lastMarket
        \o message.typeOfTrade
        \o message.capacity
        \o message.reserved1
        \o message.publicOrderId
        \o message.minimumQuantity

DecodeExecutionReportMessage(bytes) ==
    LET appId == ReadBytes(bytes, 1) IN IF ~appId.ok THEN Fail ELSE
    LET sequenceNo == ReadBytes(appId.rest, 4) IN IF ~sequenceNo.ok THEN Fail ELSE
    LET executionId == ReadBytes(sequenceNo.rest, 12) IN IF ~executionId.ok THEN Fail ELSE
    LET clientOrderId == ReadBytes(executionId.rest, 20) IN IF ~clientOrderId.ok THEN Fail ELSE
    LET orderId == ReadBytes(clientOrderId.rest, 12) IN IF ~orderId.ok THEN Fail ELSE
    LET execType == ReadBytes(orderId.rest, 1) IN IF ~execType.ok THEN Fail ELSE
    LET executionReportRefId == ReadBytes(execType.rest, 12) IN IF ~executionReportRefId.ok THEN Fail ELSE
    LET executionReportOrderStatus == ReadBytes(executionReportRefId.rest, 1) IN IF ~executionReportOrderStatus.ok THEN Fail ELSE
    LET orderRejectCode == ReadBytes(executionReportOrderStatus.rest, 4) IN IF ~orderRejectCode.ok THEN Fail ELSE
    LET executedPrice == ReadBytes(orderRejectCode.rest, 8) IN IF ~executedPrice.ok THEN Fail ELSE
    LET executedQty == ReadBytes(executedPrice.rest, 4) IN IF ~executedQty.ok THEN Fail ELSE
    LET leavesQty == ReadBytes(executedQty.rest, 4) IN IF ~leavesQty.ok THEN Fail ELSE
    LET waiverFlagsPostTradeFlags == ReadBytes(leavesQty.rest, 1) IN IF ~waiverFlagsPostTradeFlags.ok THEN Fail ELSE
    LET displayQty == ReadBytes(waiverFlagsPostTradeFlags.rest, 4) IN IF ~displayQty.ok THEN Fail ELSE
    LET instrumentId == ReadBytes(displayQty.rest, 4) IN IF ~instrumentId.ok THEN Fail ELSE
    LET restatementReason == ReadBytes(instrumentId.rest, 1) IN IF ~restatementReason.ok THEN Fail ELSE
    LET executionReportPeggedExecInst == ReadBytes(restatementReason.rest, 1) IN IF ~executionReportPeggedExecInst.ok THEN Fail ELSE
    LET side == ReadBytes(executionReportPeggedExecInst.rest, 1) IN IF ~side.ok THEN Fail ELSE
    LET ownerType == ReadBytes(side.rest, 1) IN IF ~ownerType.ok THEN Fail ELSE
    LET reserved7 == ReadBytes(ownerType.rest, 7) IN IF ~reserved7.ok THEN Fail ELSE
    LET counterparty == ReadBytes(reserved7.rest, 11) IN IF ~counterparty.ok THEN Fail ELSE
    LET tradeLiquidityIndicator == ReadBytes(counterparty.rest, 1) IN IF ~tradeLiquidityIndicator.ok THEN Fail ELSE
    LET tradeMatchId == ReadBytes(tradeLiquidityIndicator.rest, 8) IN IF ~tradeMatchId.ok THEN Fail ELSE
    LET transactTime == DecodeTransactTime(tradeMatchId.rest) IN IF ~transactTime.ok THEN Fail ELSE
    LET lastMarket == ReadBytes(transactTime.rest, 1) IN IF ~lastMarket.ok THEN Fail ELSE
    LET typeOfTrade == ReadBytes(lastMarket.rest, 1) IN IF ~typeOfTrade.ok THEN Fail ELSE
    LET capacity == ReadBytes(typeOfTrade.rest, 1) IN IF ~capacity.ok THEN Fail ELSE
    LET reserved1 == ReadBytes(capacity.rest, 1) IN IF ~reserved1.ok THEN Fail ELSE
    LET publicOrderId == ReadBytes(reserved1.rest, 12) IN IF ~publicOrderId.ok THEN Fail ELSE
    LET minimumQuantity == ReadBytes(publicOrderId.rest, 4) IN IF ~minimumQuantity.ok THEN Fail ELSE
    Ok([ appId                         |-> appId.value,
         sequenceNo                    |-> sequenceNo.value,
         executionId                   |-> executionId.value,
         clientOrderId                 |-> clientOrderId.value,
         orderId                       |-> orderId.value,
         execType                      |-> execType.value,
         executionReportRefId          |-> executionReportRefId.value,
         executionReportOrderStatus    |-> executionReportOrderStatus.value,
         orderRejectCode               |-> orderRejectCode.value,
         executedPrice                 |-> executedPrice.value,
         executedQty                   |-> executedQty.value,
         leavesQty                     |-> leavesQty.value,
         waiverFlagsPostTradeFlags     |-> waiverFlagsPostTradeFlags.value,
         displayQty                    |-> displayQty.value,
         instrumentId                  |-> instrumentId.value,
         restatementReason             |-> restatementReason.value,
         executionReportPeggedExecInst |-> executionReportPeggedExecInst.value,
         side                          |-> side.value,
         ownerType                     |-> ownerType.value,
         reserved7                     |-> reserved7.value,
         counterparty                  |-> counterparty.value,
         tradeLiquidityIndicator       |-> tradeLiquidityIndicator.value,
         tradeMatchId                  |-> tradeMatchId.value,
         transactTime                  |-> transactTime.value,
         lastMarket                    |-> lastMarket.value,
         typeOfTrade                   |-> typeOfTrade.value,
         capacity                      |-> capacity.value,
         reserved1                     |-> reserved1.value,
         publicOrderId                 |-> publicOrderId.value,
         minimumQuantity               |-> minimumQuantity.value ], minimumQuantity.rest)

ZeroExecutionReportMessage ==
    [ appId                         |-> [i \in 1 .. 1 |-> 0],
      sequenceNo                    |-> [i \in 1 .. 4 |-> 0],
      executionId                   |-> [i \in 1 .. 12 |-> 0],
      clientOrderId                 |-> [i \in 1 .. 20 |-> 0],
      orderId                       |-> [i \in 1 .. 12 |-> 0],
      execType                      |-> [i \in 1 .. 1 |-> 0],
      executionReportRefId          |-> [i \in 1 .. 12 |-> 0],
      executionReportOrderStatus    |-> [i \in 1 .. 1 |-> 0],
      orderRejectCode               |-> [i \in 1 .. 4 |-> 0],
      executedPrice                 |-> [i \in 1 .. 8 |-> 0],
      executedQty                   |-> [i \in 1 .. 4 |-> 0],
      leavesQty                     |-> [i \in 1 .. 4 |-> 0],
      waiverFlagsPostTradeFlags     |-> [i \in 1 .. 1 |-> 0],
      displayQty                    |-> [i \in 1 .. 4 |-> 0],
      instrumentId                  |-> [i \in 1 .. 4 |-> 0],
      restatementReason             |-> [i \in 1 .. 1 |-> 0],
      executionReportPeggedExecInst |-> [i \in 1 .. 1 |-> 0],
      side                          |-> [i \in 1 .. 1 |-> 0],
      ownerType                     |-> [i \in 1 .. 1 |-> 0],
      reserved7                     |-> [i \in 1 .. 7 |-> 0],
      counterparty                  |-> [i \in 1 .. 11 |-> 0],
      tradeLiquidityIndicator       |-> [i \in 1 .. 1 |-> 0],
      tradeMatchId                  |-> [i \in 1 .. 8 |-> 0],
      transactTime                  |-> ZeroTransactTime,
      lastMarket                    |-> [i \in 1 .. 1 |-> 0],
      typeOfTrade                   |-> [i \in 1 .. 1 |-> 0],
      capacity                      |-> [i \in 1 .. 1 |-> 0],
      reserved1                     |-> [i \in 1 .. 1 |-> 0],
      publicOrderId                 |-> [i \in 1 .. 12 |-> 0],
      minimumQuantity               |-> [i \in 1 .. 4 |-> 0] ]

(* Execution Report Message at zero, then each field in turn at the values it is checked at *)
CheckedExecutionReportMessage ==
    { ZeroExecutionReportMessage }
        \cup { [ZeroExecutionReportMessage EXCEPT !.appId = one] : one \in Sample(1) }
        \cup { [ZeroExecutionReportMessage EXCEPT !.sequenceNo = one] : one \in Sample(4) }
        \cup { [ZeroExecutionReportMessage EXCEPT !.executionId = one] : one \in Sample(12) }
        \cup { [ZeroExecutionReportMessage EXCEPT !.clientOrderId = one] : one \in Sample(20) }
        \cup { [ZeroExecutionReportMessage EXCEPT !.orderId = one] : one \in Sample(12) }
        \cup { [ZeroExecutionReportMessage EXCEPT !.execType = one] : one \in Sample(1) }
        \cup { [ZeroExecutionReportMessage EXCEPT !.executionReportRefId = one] : one \in Sample(12) }
        \cup { [ZeroExecutionReportMessage EXCEPT !.executionReportOrderStatus = one] : one \in Sample(1) }
        \cup { [ZeroExecutionReportMessage EXCEPT !.orderRejectCode = one] : one \in Sample(4) }
        \cup { [ZeroExecutionReportMessage EXCEPT !.executedPrice = one] : one \in Sample(8) }
        \cup { [ZeroExecutionReportMessage EXCEPT !.executedQty = one] : one \in Sample(4) }
        \cup { [ZeroExecutionReportMessage EXCEPT !.leavesQty = one] : one \in Sample(4) }
        \cup { [ZeroExecutionReportMessage EXCEPT !.waiverFlagsPostTradeFlags = one] : one \in Sample(1) }
        \cup { [ZeroExecutionReportMessage EXCEPT !.displayQty = one] : one \in Sample(4) }
        \cup { [ZeroExecutionReportMessage EXCEPT !.instrumentId = one] : one \in Sample(4) }
        \cup { [ZeroExecutionReportMessage EXCEPT !.restatementReason = one] : one \in Sample(1) }
        \cup { [ZeroExecutionReportMessage EXCEPT !.executionReportPeggedExecInst = one] : one \in Sample(1) }
        \cup { [ZeroExecutionReportMessage EXCEPT !.side = one] : one \in Sample(1) }
        \cup { [ZeroExecutionReportMessage EXCEPT !.ownerType = one] : one \in Sample(1) }
        \cup { [ZeroExecutionReportMessage EXCEPT !.reserved7 = one] : one \in Sample(7) }
        \cup { [ZeroExecutionReportMessage EXCEPT !.counterparty = one] : one \in Sample(11) }
        \cup { [ZeroExecutionReportMessage EXCEPT !.tradeLiquidityIndicator = one] : one \in Sample(1) }
        \cup { [ZeroExecutionReportMessage EXCEPT !.tradeMatchId = one] : one \in Sample(8) }
        \cup { [ZeroExecutionReportMessage EXCEPT !.transactTime = one] : one \in CheckedTransactTime }
        \cup { [ZeroExecutionReportMessage EXCEPT !.lastMarket = one] : one \in Sample(1) }
        \cup { [ZeroExecutionReportMessage EXCEPT !.typeOfTrade = one] : one \in Sample(1) }
        \cup { [ZeroExecutionReportMessage EXCEPT !.capacity = one] : one \in Sample(1) }
        \cup { [ZeroExecutionReportMessage EXCEPT !.reserved1 = one] : one \in Sample(1) }
        \cup { [ZeroExecutionReportMessage EXCEPT !.publicOrderId = one] : one \in Sample(12) }
        \cup { [ZeroExecutionReportMessage EXCEPT !.minimumQuantity = one] : one \in Sample(4) }

(***************************************************************************)
(* Transact Time: 8 bytes                                                  *)
(***************************************************************************)

TransactTime2 ==
    [ seconds     : Sample(4),
      nanoseconds : Sample(4) ]

EncodeTransactTime2(message) ==
    message.seconds
        \o message.nanoseconds

DecodeTransactTime2(bytes) ==
    LET seconds == ReadBytes(bytes, 4) IN IF ~seconds.ok THEN Fail ELSE
    LET nanoseconds == ReadBytes(seconds.rest, 4) IN IF ~nanoseconds.ok THEN Fail ELSE
    Ok([ seconds     |-> seconds.value,
         nanoseconds |-> nanoseconds.value ], nanoseconds.rest)

ZeroTransactTime2 ==
    [ seconds     |-> [i \in 1 .. 4 |-> 0],
      nanoseconds |-> [i \in 1 .. 4 |-> 0] ]

(* Transact Time at zero, then each field in turn at the values it is checked at *)
CheckedTransactTime2 ==
    { ZeroTransactTime2 }
        \cup { [ZeroTransactTime2 EXCEPT !.seconds = one] : one \in Sample(4) }
        \cup { [ZeroTransactTime2 EXCEPT !.nanoseconds = one] : one \in Sample(4) }

(***************************************************************************)
(* Order Cancel Reject Message: 59 bytes                                   *)
(***************************************************************************)

OrderCancelRejectMessage ==
    [ appId              : Sample(1),
      sequenceNo         : Sample(4),
      clientOrderId      : Sample(20),
      orderId            : Sample(12),
      cancelRejectReason : Sample(4),
      transactTime       : TransactTime2,
      rfqId              : Sample(10) ]

EncodeOrderCancelRejectMessage(message) ==
    message.appId
        \o message.sequenceNo
        \o message.clientOrderId
        \o message.orderId
        \o message.cancelRejectReason
        \o EncodeTransactTime2(message.transactTime)
        \o message.rfqId

DecodeOrderCancelRejectMessage(bytes) ==
    LET appId == ReadBytes(bytes, 1) IN IF ~appId.ok THEN Fail ELSE
    LET sequenceNo == ReadBytes(appId.rest, 4) IN IF ~sequenceNo.ok THEN Fail ELSE
    LET clientOrderId == ReadBytes(sequenceNo.rest, 20) IN IF ~clientOrderId.ok THEN Fail ELSE
    LET orderId == ReadBytes(clientOrderId.rest, 12) IN IF ~orderId.ok THEN Fail ELSE
    LET cancelRejectReason == ReadBytes(orderId.rest, 4) IN IF ~cancelRejectReason.ok THEN Fail ELSE
    LET transactTime == DecodeTransactTime2(cancelRejectReason.rest) IN IF ~transactTime.ok THEN Fail ELSE
    LET rfqId == ReadBytes(transactTime.rest, 10) IN IF ~rfqId.ok THEN Fail ELSE
    Ok([ appId              |-> appId.value,
         sequenceNo         |-> sequenceNo.value,
         clientOrderId      |-> clientOrderId.value,
         orderId            |-> orderId.value,
         cancelRejectReason |-> cancelRejectReason.value,
         transactTime       |-> transactTime.value,
         rfqId              |-> rfqId.value ], rfqId.rest)

ZeroOrderCancelRejectMessage ==
    [ appId              |-> [i \in 1 .. 1 |-> 0],
      sequenceNo         |-> [i \in 1 .. 4 |-> 0],
      clientOrderId      |-> [i \in 1 .. 20 |-> 0],
      orderId            |-> [i \in 1 .. 12 |-> 0],
      cancelRejectReason |-> [i \in 1 .. 4 |-> 0],
      transactTime       |-> ZeroTransactTime2,
      rfqId              |-> [i \in 1 .. 10 |-> 0] ]

(* Order Cancel Reject Message at zero, then each field in turn at the values it is checked at *)
CheckedOrderCancelRejectMessage ==
    { ZeroOrderCancelRejectMessage }
        \cup { [ZeroOrderCancelRejectMessage EXCEPT !.appId = one] : one \in Sample(1) }
        \cup { [ZeroOrderCancelRejectMessage EXCEPT !.sequenceNo = one] : one \in Sample(4) }
        \cup { [ZeroOrderCancelRejectMessage EXCEPT !.clientOrderId = one] : one \in Sample(20) }
        \cup { [ZeroOrderCancelRejectMessage EXCEPT !.orderId = one] : one \in Sample(12) }
        \cup { [ZeroOrderCancelRejectMessage EXCEPT !.cancelRejectReason = one] : one \in Sample(4) }
        \cup { [ZeroOrderCancelRejectMessage EXCEPT !.transactTime = one] : one \in CheckedTransactTime2 }
        \cup { [ZeroOrderCancelRejectMessage EXCEPT !.rfqId = one] : one \in Sample(10) }

(***************************************************************************)
(* Transact Time: 8 bytes                                                  *)
(***************************************************************************)

TransactTime3 ==
    [ seconds     : Sample(4),
      nanoseconds : Sample(4) ]

EncodeTransactTime3(message) ==
    message.seconds
        \o message.nanoseconds

DecodeTransactTime3(bytes) ==
    LET seconds == ReadBytes(bytes, 4) IN IF ~seconds.ok THEN Fail ELSE
    LET nanoseconds == ReadBytes(seconds.rest, 4) IN IF ~nanoseconds.ok THEN Fail ELSE
    Ok([ seconds     |-> seconds.value,
         nanoseconds |-> nanoseconds.value ], nanoseconds.rest)

ZeroTransactTime3 ==
    [ seconds     |-> [i \in 1 .. 4 |-> 0],
      nanoseconds |-> [i \in 1 .. 4 |-> 0] ]

(* Transact Time at zero, then each field in turn at the values it is checked at *)
CheckedTransactTime3 ==
    { ZeroTransactTime3 }
        \cup { [ZeroTransactTime3 EXCEPT !.seconds = one] : one \in Sample(4) }
        \cup { [ZeroTransactTime3 EXCEPT !.nanoseconds = one] : one \in Sample(4) }

(***************************************************************************)
(* Order Mass Cancel Report Message: 52 bytes                              *)
(***************************************************************************)

OrderMassCancelReportMessage ==
    [ appId                  : Sample(1),
      sequenceNo             : Sample(4),
      clientOrderId          : Sample(20),
      massCancelResponse     : Sample(1),
      massCancelRejectReason : Sample(4),
      reserved4              : Sample(4),
      transactTime           : TransactTime3,
      reserved10             : Sample(10) ]

EncodeOrderMassCancelReportMessage(message) ==
    message.appId
        \o message.sequenceNo
        \o message.clientOrderId
        \o message.massCancelResponse
        \o message.massCancelRejectReason
        \o message.reserved4
        \o EncodeTransactTime3(message.transactTime)
        \o message.reserved10

DecodeOrderMassCancelReportMessage(bytes) ==
    LET appId == ReadBytes(bytes, 1) IN IF ~appId.ok THEN Fail ELSE
    LET sequenceNo == ReadBytes(appId.rest, 4) IN IF ~sequenceNo.ok THEN Fail ELSE
    LET clientOrderId == ReadBytes(sequenceNo.rest, 20) IN IF ~clientOrderId.ok THEN Fail ELSE
    LET massCancelResponse == ReadBytes(clientOrderId.rest, 1) IN IF ~massCancelResponse.ok THEN Fail ELSE
    LET massCancelRejectReason == ReadBytes(massCancelResponse.rest, 4) IN IF ~massCancelRejectReason.ok THEN Fail ELSE
    LET reserved4 == ReadBytes(massCancelRejectReason.rest, 4) IN IF ~reserved4.ok THEN Fail ELSE
    LET transactTime == DecodeTransactTime3(reserved4.rest) IN IF ~transactTime.ok THEN Fail ELSE
    LET reserved10 == ReadBytes(transactTime.rest, 10) IN IF ~reserved10.ok THEN Fail ELSE
    Ok([ appId                  |-> appId.value,
         sequenceNo             |-> sequenceNo.value,
         clientOrderId          |-> clientOrderId.value,
         massCancelResponse     |-> massCancelResponse.value,
         massCancelRejectReason |-> massCancelRejectReason.value,
         reserved4              |-> reserved4.value,
         transactTime           |-> transactTime.value,
         reserved10             |-> reserved10.value ], reserved10.rest)

ZeroOrderMassCancelReportMessage ==
    [ appId                  |-> [i \in 1 .. 1 |-> 0],
      sequenceNo             |-> [i \in 1 .. 4 |-> 0],
      clientOrderId          |-> [i \in 1 .. 20 |-> 0],
      massCancelResponse     |-> [i \in 1 .. 1 |-> 0],
      massCancelRejectReason |-> [i \in 1 .. 4 |-> 0],
      reserved4              |-> [i \in 1 .. 4 |-> 0],
      transactTime           |-> ZeroTransactTime3,
      reserved10             |-> [i \in 1 .. 10 |-> 0] ]

(* Order Mass Cancel Report Message at zero, then each field in turn at the values it is checked at *)
CheckedOrderMassCancelReportMessage ==
    { ZeroOrderMassCancelReportMessage }
        \cup { [ZeroOrderMassCancelReportMessage EXCEPT !.appId = one] : one \in Sample(1) }
        \cup { [ZeroOrderMassCancelReportMessage EXCEPT !.sequenceNo = one] : one \in Sample(4) }
        \cup { [ZeroOrderMassCancelReportMessage EXCEPT !.clientOrderId = one] : one \in Sample(20) }
        \cup { [ZeroOrderMassCancelReportMessage EXCEPT !.massCancelResponse = one] : one \in Sample(1) }
        \cup { [ZeroOrderMassCancelReportMessage EXCEPT !.massCancelRejectReason = one] : one \in Sample(4) }
        \cup { [ZeroOrderMassCancelReportMessage EXCEPT !.reserved4 = one] : one \in Sample(4) }
        \cup { [ZeroOrderMassCancelReportMessage EXCEPT !.transactTime = one] : one \in CheckedTransactTime3 }
        \cup { [ZeroOrderMassCancelReportMessage EXCEPT !.reserved10 = one] : one \in Sample(10) }

(***************************************************************************)
(* Quote Request Message: 180 bytes                                        *)
(***************************************************************************)

QuoteRequestMessage ==
    [ partitionId             : Sample(1),
      sequenceNumber          : Sample(4),
      quoteReqId              : Sample(10),
      orderBook               : Sample(1),
      privateQuote            : Sample(1),
      instrumentId            : Sample(4),
      side                    : Sample(1),
      orderQuantity           : Sample(4),
      expireTime              : Sample(4),
      marketMakers            : Sample(60),
      contraTrader            : Sample(11),
      contraFirm              : Sample(11),
      rfqId                   : Sample(10),
      clientId                : Sample(4),
      investmentDecisionMaker : Sample(4),
      executingTrader         : Sample(4),
      miFidFlags              : Sample(1),
      partyRoleQualifiers     : Sample(1),
      quoteRequestType        : Sample(1),
      price                   : Sample(8),
      rfqExecutionDelay       : Sample(1),
      rfqMinQuotes            : Sample(1),
      accountType             : Sample(1),
      orderCapacity           : Sample(1),
      rfqDiscloseSide         : Sample(1),
      expireTimeMilliseconds  : Sample(4),
      autoRfqExecStrategy     : Sample(1),
      numOfCompetitors        : Sample(1),
      marketMakerRank         : Sample(1),
      reserved23              : Sample(23) ]

EncodeQuoteRequestMessage(message) ==
    message.partitionId
        \o message.sequenceNumber
        \o message.quoteReqId
        \o message.orderBook
        \o message.privateQuote
        \o message.instrumentId
        \o message.side
        \o message.orderQuantity
        \o message.expireTime
        \o message.marketMakers
        \o message.contraTrader
        \o message.contraFirm
        \o message.rfqId
        \o message.clientId
        \o message.investmentDecisionMaker
        \o message.executingTrader
        \o message.miFidFlags
        \o message.partyRoleQualifiers
        \o message.quoteRequestType
        \o message.price
        \o message.rfqExecutionDelay
        \o message.rfqMinQuotes
        \o message.accountType
        \o message.orderCapacity
        \o message.rfqDiscloseSide
        \o message.expireTimeMilliseconds
        \o message.autoRfqExecStrategy
        \o message.numOfCompetitors
        \o message.marketMakerRank
        \o message.reserved23

DecodeQuoteRequestMessage(bytes) ==
    LET partitionId == ReadBytes(bytes, 1) IN IF ~partitionId.ok THEN Fail ELSE
    LET sequenceNumber == ReadBytes(partitionId.rest, 4) IN IF ~sequenceNumber.ok THEN Fail ELSE
    LET quoteReqId == ReadBytes(sequenceNumber.rest, 10) IN IF ~quoteReqId.ok THEN Fail ELSE
    LET orderBook == ReadBytes(quoteReqId.rest, 1) IN IF ~orderBook.ok THEN Fail ELSE
    LET privateQuote == ReadBytes(orderBook.rest, 1) IN IF ~privateQuote.ok THEN Fail ELSE
    LET instrumentId == ReadBytes(privateQuote.rest, 4) IN IF ~instrumentId.ok THEN Fail ELSE
    LET side == ReadBytes(instrumentId.rest, 1) IN IF ~side.ok THEN Fail ELSE
    LET orderQuantity == ReadBytes(side.rest, 4) IN IF ~orderQuantity.ok THEN Fail ELSE
    LET expireTime == ReadBytes(orderQuantity.rest, 4) IN IF ~expireTime.ok THEN Fail ELSE
    LET marketMakers == ReadBytes(expireTime.rest, 60) IN IF ~marketMakers.ok THEN Fail ELSE
    LET contraTrader == ReadBytes(marketMakers.rest, 11) IN IF ~contraTrader.ok THEN Fail ELSE
    LET contraFirm == ReadBytes(contraTrader.rest, 11) IN IF ~contraFirm.ok THEN Fail ELSE
    LET rfqId == ReadBytes(contraFirm.rest, 10) IN IF ~rfqId.ok THEN Fail ELSE
    LET clientId == ReadBytes(rfqId.rest, 4) IN IF ~clientId.ok THEN Fail ELSE
    LET investmentDecisionMaker == ReadBytes(clientId.rest, 4) IN IF ~investmentDecisionMaker.ok THEN Fail ELSE
    LET executingTrader == ReadBytes(investmentDecisionMaker.rest, 4) IN IF ~executingTrader.ok THEN Fail ELSE
    LET miFidFlags == ReadBytes(executingTrader.rest, 1) IN IF ~miFidFlags.ok THEN Fail ELSE
    LET partyRoleQualifiers == ReadBytes(miFidFlags.rest, 1) IN IF ~partyRoleQualifiers.ok THEN Fail ELSE
    LET quoteRequestType == ReadBytes(partyRoleQualifiers.rest, 1) IN IF ~quoteRequestType.ok THEN Fail ELSE
    LET price == ReadBytes(quoteRequestType.rest, 8) IN IF ~price.ok THEN Fail ELSE
    LET rfqExecutionDelay == ReadBytes(price.rest, 1) IN IF ~rfqExecutionDelay.ok THEN Fail ELSE
    LET rfqMinQuotes == ReadBytes(rfqExecutionDelay.rest, 1) IN IF ~rfqMinQuotes.ok THEN Fail ELSE
    LET accountType == ReadBytes(rfqMinQuotes.rest, 1) IN IF ~accountType.ok THEN Fail ELSE
    LET orderCapacity == ReadBytes(accountType.rest, 1) IN IF ~orderCapacity.ok THEN Fail ELSE
    LET rfqDiscloseSide == ReadBytes(orderCapacity.rest, 1) IN IF ~rfqDiscloseSide.ok THEN Fail ELSE
    LET expireTimeMilliseconds == ReadBytes(rfqDiscloseSide.rest, 4) IN IF ~expireTimeMilliseconds.ok THEN Fail ELSE
    LET autoRfqExecStrategy == ReadBytes(expireTimeMilliseconds.rest, 1) IN IF ~autoRfqExecStrategy.ok THEN Fail ELSE
    LET numOfCompetitors == ReadBytes(autoRfqExecStrategy.rest, 1) IN IF ~numOfCompetitors.ok THEN Fail ELSE
    LET marketMakerRank == ReadBytes(numOfCompetitors.rest, 1) IN IF ~marketMakerRank.ok THEN Fail ELSE
    LET reserved23 == ReadBytes(marketMakerRank.rest, 23) IN IF ~reserved23.ok THEN Fail ELSE
    Ok([ partitionId             |-> partitionId.value,
         sequenceNumber          |-> sequenceNumber.value,
         quoteReqId              |-> quoteReqId.value,
         orderBook               |-> orderBook.value,
         privateQuote            |-> privateQuote.value,
         instrumentId            |-> instrumentId.value,
         side                    |-> side.value,
         orderQuantity           |-> orderQuantity.value,
         expireTime              |-> expireTime.value,
         marketMakers            |-> marketMakers.value,
         contraTrader            |-> contraTrader.value,
         contraFirm              |-> contraFirm.value,
         rfqId                   |-> rfqId.value,
         clientId                |-> clientId.value,
         investmentDecisionMaker |-> investmentDecisionMaker.value,
         executingTrader         |-> executingTrader.value,
         miFidFlags              |-> miFidFlags.value,
         partyRoleQualifiers     |-> partyRoleQualifiers.value,
         quoteRequestType        |-> quoteRequestType.value,
         price                   |-> price.value,
         rfqExecutionDelay       |-> rfqExecutionDelay.value,
         rfqMinQuotes            |-> rfqMinQuotes.value,
         accountType             |-> accountType.value,
         orderCapacity           |-> orderCapacity.value,
         rfqDiscloseSide         |-> rfqDiscloseSide.value,
         expireTimeMilliseconds  |-> expireTimeMilliseconds.value,
         autoRfqExecStrategy     |-> autoRfqExecStrategy.value,
         numOfCompetitors        |-> numOfCompetitors.value,
         marketMakerRank         |-> marketMakerRank.value,
         reserved23              |-> reserved23.value ], reserved23.rest)

ZeroQuoteRequestMessage ==
    [ partitionId             |-> [i \in 1 .. 1 |-> 0],
      sequenceNumber          |-> [i \in 1 .. 4 |-> 0],
      quoteReqId              |-> [i \in 1 .. 10 |-> 0],
      orderBook               |-> [i \in 1 .. 1 |-> 0],
      privateQuote            |-> [i \in 1 .. 1 |-> 0],
      instrumentId            |-> [i \in 1 .. 4 |-> 0],
      side                    |-> [i \in 1 .. 1 |-> 0],
      orderQuantity           |-> [i \in 1 .. 4 |-> 0],
      expireTime              |-> [i \in 1 .. 4 |-> 0],
      marketMakers            |-> [i \in 1 .. 60 |-> 0],
      contraTrader            |-> [i \in 1 .. 11 |-> 0],
      contraFirm              |-> [i \in 1 .. 11 |-> 0],
      rfqId                   |-> [i \in 1 .. 10 |-> 0],
      clientId                |-> [i \in 1 .. 4 |-> 0],
      investmentDecisionMaker |-> [i \in 1 .. 4 |-> 0],
      executingTrader         |-> [i \in 1 .. 4 |-> 0],
      miFidFlags              |-> [i \in 1 .. 1 |-> 0],
      partyRoleQualifiers     |-> [i \in 1 .. 1 |-> 0],
      quoteRequestType        |-> [i \in 1 .. 1 |-> 0],
      price                   |-> [i \in 1 .. 8 |-> 0],
      rfqExecutionDelay       |-> [i \in 1 .. 1 |-> 0],
      rfqMinQuotes            |-> [i \in 1 .. 1 |-> 0],
      accountType             |-> [i \in 1 .. 1 |-> 0],
      orderCapacity           |-> [i \in 1 .. 1 |-> 0],
      rfqDiscloseSide         |-> [i \in 1 .. 1 |-> 0],
      expireTimeMilliseconds  |-> [i \in 1 .. 4 |-> 0],
      autoRfqExecStrategy     |-> [i \in 1 .. 1 |-> 0],
      numOfCompetitors        |-> [i \in 1 .. 1 |-> 0],
      marketMakerRank         |-> [i \in 1 .. 1 |-> 0],
      reserved23              |-> [i \in 1 .. 23 |-> 0] ]

(* Quote Request Message at zero, then each field in turn at the values it is checked at *)
CheckedQuoteRequestMessage ==
    { ZeroQuoteRequestMessage }
        \cup { [ZeroQuoteRequestMessage EXCEPT !.partitionId = one] : one \in Sample(1) }
        \cup { [ZeroQuoteRequestMessage EXCEPT !.sequenceNumber = one] : one \in Sample(4) }
        \cup { [ZeroQuoteRequestMessage EXCEPT !.quoteReqId = one] : one \in Sample(10) }
        \cup { [ZeroQuoteRequestMessage EXCEPT !.orderBook = one] : one \in Sample(1) }
        \cup { [ZeroQuoteRequestMessage EXCEPT !.privateQuote = one] : one \in Sample(1) }
        \cup { [ZeroQuoteRequestMessage EXCEPT !.instrumentId = one] : one \in Sample(4) }
        \cup { [ZeroQuoteRequestMessage EXCEPT !.side = one] : one \in Sample(1) }
        \cup { [ZeroQuoteRequestMessage EXCEPT !.orderQuantity = one] : one \in Sample(4) }
        \cup { [ZeroQuoteRequestMessage EXCEPT !.expireTime = one] : one \in Sample(4) }
        \cup { [ZeroQuoteRequestMessage EXCEPT !.marketMakers = one] : one \in Sample(60) }
        \cup { [ZeroQuoteRequestMessage EXCEPT !.contraTrader = one] : one \in Sample(11) }
        \cup { [ZeroQuoteRequestMessage EXCEPT !.contraFirm = one] : one \in Sample(11) }
        \cup { [ZeroQuoteRequestMessage EXCEPT !.rfqId = one] : one \in Sample(10) }
        \cup { [ZeroQuoteRequestMessage EXCEPT !.clientId = one] : one \in Sample(4) }
        \cup { [ZeroQuoteRequestMessage EXCEPT !.investmentDecisionMaker = one] : one \in Sample(4) }
        \cup { [ZeroQuoteRequestMessage EXCEPT !.executingTrader = one] : one \in Sample(4) }
        \cup { [ZeroQuoteRequestMessage EXCEPT !.miFidFlags = one] : one \in Sample(1) }
        \cup { [ZeroQuoteRequestMessage EXCEPT !.partyRoleQualifiers = one] : one \in Sample(1) }
        \cup { [ZeroQuoteRequestMessage EXCEPT !.quoteRequestType = one] : one \in Sample(1) }
        \cup { [ZeroQuoteRequestMessage EXCEPT !.price = one] : one \in Sample(8) }
        \cup { [ZeroQuoteRequestMessage EXCEPT !.rfqExecutionDelay = one] : one \in Sample(1) }
        \cup { [ZeroQuoteRequestMessage EXCEPT !.rfqMinQuotes = one] : one \in Sample(1) }
        \cup { [ZeroQuoteRequestMessage EXCEPT !.accountType = one] : one \in Sample(1) }
        \cup { [ZeroQuoteRequestMessage EXCEPT !.orderCapacity = one] : one \in Sample(1) }
        \cup { [ZeroQuoteRequestMessage EXCEPT !.rfqDiscloseSide = one] : one \in Sample(1) }
        \cup { [ZeroQuoteRequestMessage EXCEPT !.expireTimeMilliseconds = one] : one \in Sample(4) }
        \cup { [ZeroQuoteRequestMessage EXCEPT !.autoRfqExecStrategy = one] : one \in Sample(1) }
        \cup { [ZeroQuoteRequestMessage EXCEPT !.numOfCompetitors = one] : one \in Sample(1) }
        \cup { [ZeroQuoteRequestMessage EXCEPT !.marketMakerRank = one] : one \in Sample(1) }
        \cup { [ZeroQuoteRequestMessage EXCEPT !.reserved23 = one] : one \in Sample(23) }

(***************************************************************************)
(* Quote Status Report Message: 143 bytes                                  *)
(***************************************************************************)

QuoteStatusReportMessage ==
    [ partitionId            : Sample(1),
      sequenceNumber         : Sample(4),
      quoteMsgId             : Sample(20),
      quoteReqId             : Sample(10),
      quoteStatus            : Sample(1),
      rejectCode             : Sample(4),
      orderBook              : Sample(1),
      marketMakers           : Sample(60),
      rfqId                  : Sample(10),
      expireTime             : Sample(4),
      bidId                  : Sample(12),
      offerId                : Sample(12),
      expireTimeMilliseconds : Sample(4) ]

EncodeQuoteStatusReportMessage(message) ==
    message.partitionId
        \o message.sequenceNumber
        \o message.quoteMsgId
        \o message.quoteReqId
        \o message.quoteStatus
        \o message.rejectCode
        \o message.orderBook
        \o message.marketMakers
        \o message.rfqId
        \o message.expireTime
        \o message.bidId
        \o message.offerId
        \o message.expireTimeMilliseconds

DecodeQuoteStatusReportMessage(bytes) ==
    LET partitionId == ReadBytes(bytes, 1) IN IF ~partitionId.ok THEN Fail ELSE
    LET sequenceNumber == ReadBytes(partitionId.rest, 4) IN IF ~sequenceNumber.ok THEN Fail ELSE
    LET quoteMsgId == ReadBytes(sequenceNumber.rest, 20) IN IF ~quoteMsgId.ok THEN Fail ELSE
    LET quoteReqId == ReadBytes(quoteMsgId.rest, 10) IN IF ~quoteReqId.ok THEN Fail ELSE
    LET quoteStatus == ReadBytes(quoteReqId.rest, 1) IN IF ~quoteStatus.ok THEN Fail ELSE
    LET rejectCode == ReadBytes(quoteStatus.rest, 4) IN IF ~rejectCode.ok THEN Fail ELSE
    LET orderBook == ReadBytes(rejectCode.rest, 1) IN IF ~orderBook.ok THEN Fail ELSE
    LET marketMakers == ReadBytes(orderBook.rest, 60) IN IF ~marketMakers.ok THEN Fail ELSE
    LET rfqId == ReadBytes(marketMakers.rest, 10) IN IF ~rfqId.ok THEN Fail ELSE
    LET expireTime == ReadBytes(rfqId.rest, 4) IN IF ~expireTime.ok THEN Fail ELSE
    LET bidId == ReadBytes(expireTime.rest, 12) IN IF ~bidId.ok THEN Fail ELSE
    LET offerId == ReadBytes(bidId.rest, 12) IN IF ~offerId.ok THEN Fail ELSE
    LET expireTimeMilliseconds == ReadBytes(offerId.rest, 4) IN IF ~expireTimeMilliseconds.ok THEN Fail ELSE
    Ok([ partitionId            |-> partitionId.value,
         sequenceNumber         |-> sequenceNumber.value,
         quoteMsgId             |-> quoteMsgId.value,
         quoteReqId             |-> quoteReqId.value,
         quoteStatus            |-> quoteStatus.value,
         rejectCode             |-> rejectCode.value,
         orderBook              |-> orderBook.value,
         marketMakers           |-> marketMakers.value,
         rfqId                  |-> rfqId.value,
         expireTime             |-> expireTime.value,
         bidId                  |-> bidId.value,
         offerId                |-> offerId.value,
         expireTimeMilliseconds |-> expireTimeMilliseconds.value ], expireTimeMilliseconds.rest)

ZeroQuoteStatusReportMessage ==
    [ partitionId            |-> [i \in 1 .. 1 |-> 0],
      sequenceNumber         |-> [i \in 1 .. 4 |-> 0],
      quoteMsgId             |-> [i \in 1 .. 20 |-> 0],
      quoteReqId             |-> [i \in 1 .. 10 |-> 0],
      quoteStatus            |-> [i \in 1 .. 1 |-> 0],
      rejectCode             |-> [i \in 1 .. 4 |-> 0],
      orderBook              |-> [i \in 1 .. 1 |-> 0],
      marketMakers           |-> [i \in 1 .. 60 |-> 0],
      rfqId                  |-> [i \in 1 .. 10 |-> 0],
      expireTime             |-> [i \in 1 .. 4 |-> 0],
      bidId                  |-> [i \in 1 .. 12 |-> 0],
      offerId                |-> [i \in 1 .. 12 |-> 0],
      expireTimeMilliseconds |-> [i \in 1 .. 4 |-> 0] ]

(* Quote Status Report Message at zero, then each field in turn at the values it is checked at *)
CheckedQuoteStatusReportMessage ==
    { ZeroQuoteStatusReportMessage }
        \cup { [ZeroQuoteStatusReportMessage EXCEPT !.partitionId = one] : one \in Sample(1) }
        \cup { [ZeroQuoteStatusReportMessage EXCEPT !.sequenceNumber = one] : one \in Sample(4) }
        \cup { [ZeroQuoteStatusReportMessage EXCEPT !.quoteMsgId = one] : one \in Sample(20) }
        \cup { [ZeroQuoteStatusReportMessage EXCEPT !.quoteReqId = one] : one \in Sample(10) }
        \cup { [ZeroQuoteStatusReportMessage EXCEPT !.quoteStatus = one] : one \in Sample(1) }
        \cup { [ZeroQuoteStatusReportMessage EXCEPT !.rejectCode = one] : one \in Sample(4) }
        \cup { [ZeroQuoteStatusReportMessage EXCEPT !.orderBook = one] : one \in Sample(1) }
        \cup { [ZeroQuoteStatusReportMessage EXCEPT !.marketMakers = one] : one \in Sample(60) }
        \cup { [ZeroQuoteStatusReportMessage EXCEPT !.rfqId = one] : one \in Sample(10) }
        \cup { [ZeroQuoteStatusReportMessage EXCEPT !.expireTime = one] : one \in Sample(4) }
        \cup { [ZeroQuoteStatusReportMessage EXCEPT !.bidId = one] : one \in Sample(12) }
        \cup { [ZeroQuoteStatusReportMessage EXCEPT !.offerId = one] : one \in Sample(12) }
        \cup { [ZeroQuoteStatusReportMessage EXCEPT !.expireTimeMilliseconds = one] : one \in Sample(4) }

(***************************************************************************)
(* Quote Request Reject Message: 110 bytes                                 *)
(***************************************************************************)

QuoteRequestRejectMessage ==
    [ partitionId    : Sample(1),
      sequenceNumber : Sample(4),
      quoteReqId     : Sample(10),
      rejectCode     : Sample(4),
      orderBook      : Sample(1),
      instrumentId   : Sample(4),
      side           : Sample(1),
      orderQuantity  : Sample(4),
      marketMakers   : Sample(60),
      contraTrader   : Sample(11),
      rfqId          : Sample(10) ]

EncodeQuoteRequestRejectMessage(message) ==
    message.partitionId
        \o message.sequenceNumber
        \o message.quoteReqId
        \o message.rejectCode
        \o message.orderBook
        \o message.instrumentId
        \o message.side
        \o message.orderQuantity
        \o message.marketMakers
        \o message.contraTrader
        \o message.rfqId

DecodeQuoteRequestRejectMessage(bytes) ==
    LET partitionId == ReadBytes(bytes, 1) IN IF ~partitionId.ok THEN Fail ELSE
    LET sequenceNumber == ReadBytes(partitionId.rest, 4) IN IF ~sequenceNumber.ok THEN Fail ELSE
    LET quoteReqId == ReadBytes(sequenceNumber.rest, 10) IN IF ~quoteReqId.ok THEN Fail ELSE
    LET rejectCode == ReadBytes(quoteReqId.rest, 4) IN IF ~rejectCode.ok THEN Fail ELSE
    LET orderBook == ReadBytes(rejectCode.rest, 1) IN IF ~orderBook.ok THEN Fail ELSE
    LET instrumentId == ReadBytes(orderBook.rest, 4) IN IF ~instrumentId.ok THEN Fail ELSE
    LET side == ReadBytes(instrumentId.rest, 1) IN IF ~side.ok THEN Fail ELSE
    LET orderQuantity == ReadBytes(side.rest, 4) IN IF ~orderQuantity.ok THEN Fail ELSE
    LET marketMakers == ReadBytes(orderQuantity.rest, 60) IN IF ~marketMakers.ok THEN Fail ELSE
    LET contraTrader == ReadBytes(marketMakers.rest, 11) IN IF ~contraTrader.ok THEN Fail ELSE
    LET rfqId == ReadBytes(contraTrader.rest, 10) IN IF ~rfqId.ok THEN Fail ELSE
    Ok([ partitionId    |-> partitionId.value,
         sequenceNumber |-> sequenceNumber.value,
         quoteReqId     |-> quoteReqId.value,
         rejectCode     |-> rejectCode.value,
         orderBook      |-> orderBook.value,
         instrumentId   |-> instrumentId.value,
         side           |-> side.value,
         orderQuantity  |-> orderQuantity.value,
         marketMakers   |-> marketMakers.value,
         contraTrader   |-> contraTrader.value,
         rfqId          |-> rfqId.value ], rfqId.rest)

ZeroQuoteRequestRejectMessage ==
    [ partitionId    |-> [i \in 1 .. 1 |-> 0],
      sequenceNumber |-> [i \in 1 .. 4 |-> 0],
      quoteReqId     |-> [i \in 1 .. 10 |-> 0],
      rejectCode     |-> [i \in 1 .. 4 |-> 0],
      orderBook      |-> [i \in 1 .. 1 |-> 0],
      instrumentId   |-> [i \in 1 .. 4 |-> 0],
      side           |-> [i \in 1 .. 1 |-> 0],
      orderQuantity  |-> [i \in 1 .. 4 |-> 0],
      marketMakers   |-> [i \in 1 .. 60 |-> 0],
      contraTrader   |-> [i \in 1 .. 11 |-> 0],
      rfqId          |-> [i \in 1 .. 10 |-> 0] ]

(* Quote Request Reject Message at zero, then each field in turn at the values it is checked at *)
CheckedQuoteRequestRejectMessage ==
    { ZeroQuoteRequestRejectMessage }
        \cup { [ZeroQuoteRequestRejectMessage EXCEPT !.partitionId = one] : one \in Sample(1) }
        \cup { [ZeroQuoteRequestRejectMessage EXCEPT !.sequenceNumber = one] : one \in Sample(4) }
        \cup { [ZeroQuoteRequestRejectMessage EXCEPT !.quoteReqId = one] : one \in Sample(10) }
        \cup { [ZeroQuoteRequestRejectMessage EXCEPT !.rejectCode = one] : one \in Sample(4) }
        \cup { [ZeroQuoteRequestRejectMessage EXCEPT !.orderBook = one] : one \in Sample(1) }
        \cup { [ZeroQuoteRequestRejectMessage EXCEPT !.instrumentId = one] : one \in Sample(4) }
        \cup { [ZeroQuoteRequestRejectMessage EXCEPT !.side = one] : one \in Sample(1) }
        \cup { [ZeroQuoteRequestRejectMessage EXCEPT !.orderQuantity = one] : one \in Sample(4) }
        \cup { [ZeroQuoteRequestRejectMessage EXCEPT !.marketMakers = one] : one \in Sample(60) }
        \cup { [ZeroQuoteRequestRejectMessage EXCEPT !.contraTrader = one] : one \in Sample(11) }
        \cup { [ZeroQuoteRequestRejectMessage EXCEPT !.rfqId = one] : one \in Sample(10) }

(***************************************************************************)
(* Rfq Quote Message: 142 bytes                                            *)
(***************************************************************************)

RfqQuoteMessage ==
    [ partitionId             : Sample(1),
      sequenceNumber          : Sample(4),
      quoteMsgId              : Sample(20),
      rfqId                   : Sample(10),
      instrumentId            : Sample(4),
      bidPrice                : Sample(8),
      bidQuantity             : Sample(4),
      offerPrice              : Sample(8),
      offerQuantity           : Sample(4),
      autoCancel              : Sample(1),
      marketMaker             : Sample(11),
      marketMakerFirm         : Sample(11),
      bidId                   : Sample(12),
      offerId                 : Sample(12),
      capacity                : Sample(1),
      clearingAccount         : Sample(1),
      clientId                : Sample(4),
      investmentDecisionMaker : Sample(4),
      executingTrader         : Sample(4),
      miFidFlags              : Sample(1),
      partyRoleQualifiers     : Sample(1),
      reserved16              : Sample(16) ]

EncodeRfqQuoteMessage(message) ==
    message.partitionId
        \o message.sequenceNumber
        \o message.quoteMsgId
        \o message.rfqId
        \o message.instrumentId
        \o message.bidPrice
        \o message.bidQuantity
        \o message.offerPrice
        \o message.offerQuantity
        \o message.autoCancel
        \o message.marketMaker
        \o message.marketMakerFirm
        \o message.bidId
        \o message.offerId
        \o message.capacity
        \o message.clearingAccount
        \o message.clientId
        \o message.investmentDecisionMaker
        \o message.executingTrader
        \o message.miFidFlags
        \o message.partyRoleQualifiers
        \o message.reserved16

DecodeRfqQuoteMessage(bytes) ==
    LET partitionId == ReadBytes(bytes, 1) IN IF ~partitionId.ok THEN Fail ELSE
    LET sequenceNumber == ReadBytes(partitionId.rest, 4) IN IF ~sequenceNumber.ok THEN Fail ELSE
    LET quoteMsgId == ReadBytes(sequenceNumber.rest, 20) IN IF ~quoteMsgId.ok THEN Fail ELSE
    LET rfqId == ReadBytes(quoteMsgId.rest, 10) IN IF ~rfqId.ok THEN Fail ELSE
    LET instrumentId == ReadBytes(rfqId.rest, 4) IN IF ~instrumentId.ok THEN Fail ELSE
    LET bidPrice == ReadBytes(instrumentId.rest, 8) IN IF ~bidPrice.ok THEN Fail ELSE
    LET bidQuantity == ReadBytes(bidPrice.rest, 4) IN IF ~bidQuantity.ok THEN Fail ELSE
    LET offerPrice == ReadBytes(bidQuantity.rest, 8) IN IF ~offerPrice.ok THEN Fail ELSE
    LET offerQuantity == ReadBytes(offerPrice.rest, 4) IN IF ~offerQuantity.ok THEN Fail ELSE
    LET autoCancel == ReadBytes(offerQuantity.rest, 1) IN IF ~autoCancel.ok THEN Fail ELSE
    LET marketMaker == ReadBytes(autoCancel.rest, 11) IN IF ~marketMaker.ok THEN Fail ELSE
    LET marketMakerFirm == ReadBytes(marketMaker.rest, 11) IN IF ~marketMakerFirm.ok THEN Fail ELSE
    LET bidId == ReadBytes(marketMakerFirm.rest, 12) IN IF ~bidId.ok THEN Fail ELSE
    LET offerId == ReadBytes(bidId.rest, 12) IN IF ~offerId.ok THEN Fail ELSE
    LET capacity == ReadBytes(offerId.rest, 1) IN IF ~capacity.ok THEN Fail ELSE
    LET clearingAccount == ReadBytes(capacity.rest, 1) IN IF ~clearingAccount.ok THEN Fail ELSE
    LET clientId == ReadBytes(clearingAccount.rest, 4) IN IF ~clientId.ok THEN Fail ELSE
    LET investmentDecisionMaker == ReadBytes(clientId.rest, 4) IN IF ~investmentDecisionMaker.ok THEN Fail ELSE
    LET executingTrader == ReadBytes(investmentDecisionMaker.rest, 4) IN IF ~executingTrader.ok THEN Fail ELSE
    LET miFidFlags == ReadBytes(executingTrader.rest, 1) IN IF ~miFidFlags.ok THEN Fail ELSE
    LET partyRoleQualifiers == ReadBytes(miFidFlags.rest, 1) IN IF ~partyRoleQualifiers.ok THEN Fail ELSE
    LET reserved16 == ReadBytes(partyRoleQualifiers.rest, 16) IN IF ~reserved16.ok THEN Fail ELSE
    Ok([ partitionId             |-> partitionId.value,
         sequenceNumber          |-> sequenceNumber.value,
         quoteMsgId              |-> quoteMsgId.value,
         rfqId                   |-> rfqId.value,
         instrumentId            |-> instrumentId.value,
         bidPrice                |-> bidPrice.value,
         bidQuantity             |-> bidQuantity.value,
         offerPrice              |-> offerPrice.value,
         offerQuantity           |-> offerQuantity.value,
         autoCancel              |-> autoCancel.value,
         marketMaker             |-> marketMaker.value,
         marketMakerFirm         |-> marketMakerFirm.value,
         bidId                   |-> bidId.value,
         offerId                 |-> offerId.value,
         capacity                |-> capacity.value,
         clearingAccount         |-> clearingAccount.value,
         clientId                |-> clientId.value,
         investmentDecisionMaker |-> investmentDecisionMaker.value,
         executingTrader         |-> executingTrader.value,
         miFidFlags              |-> miFidFlags.value,
         partyRoleQualifiers     |-> partyRoleQualifiers.value,
         reserved16              |-> reserved16.value ], reserved16.rest)

ZeroRfqQuoteMessage ==
    [ partitionId             |-> [i \in 1 .. 1 |-> 0],
      sequenceNumber          |-> [i \in 1 .. 4 |-> 0],
      quoteMsgId              |-> [i \in 1 .. 20 |-> 0],
      rfqId                   |-> [i \in 1 .. 10 |-> 0],
      instrumentId            |-> [i \in 1 .. 4 |-> 0],
      bidPrice                |-> [i \in 1 .. 8 |-> 0],
      bidQuantity             |-> [i \in 1 .. 4 |-> 0],
      offerPrice              |-> [i \in 1 .. 8 |-> 0],
      offerQuantity           |-> [i \in 1 .. 4 |-> 0],
      autoCancel              |-> [i \in 1 .. 1 |-> 0],
      marketMaker             |-> [i \in 1 .. 11 |-> 0],
      marketMakerFirm         |-> [i \in 1 .. 11 |-> 0],
      bidId                   |-> [i \in 1 .. 12 |-> 0],
      offerId                 |-> [i \in 1 .. 12 |-> 0],
      capacity                |-> [i \in 1 .. 1 |-> 0],
      clearingAccount         |-> [i \in 1 .. 1 |-> 0],
      clientId                |-> [i \in 1 .. 4 |-> 0],
      investmentDecisionMaker |-> [i \in 1 .. 4 |-> 0],
      executingTrader         |-> [i \in 1 .. 4 |-> 0],
      miFidFlags              |-> [i \in 1 .. 1 |-> 0],
      partyRoleQualifiers     |-> [i \in 1 .. 1 |-> 0],
      reserved16              |-> [i \in 1 .. 16 |-> 0] ]

(* Rfq Quote Message at zero, then each field in turn at the values it is checked at *)
CheckedRfqQuoteMessage ==
    { ZeroRfqQuoteMessage }
        \cup { [ZeroRfqQuoteMessage EXCEPT !.partitionId = one] : one \in Sample(1) }
        \cup { [ZeroRfqQuoteMessage EXCEPT !.sequenceNumber = one] : one \in Sample(4) }
        \cup { [ZeroRfqQuoteMessage EXCEPT !.quoteMsgId = one] : one \in Sample(20) }
        \cup { [ZeroRfqQuoteMessage EXCEPT !.rfqId = one] : one \in Sample(10) }
        \cup { [ZeroRfqQuoteMessage EXCEPT !.instrumentId = one] : one \in Sample(4) }
        \cup { [ZeroRfqQuoteMessage EXCEPT !.bidPrice = one] : one \in Sample(8) }
        \cup { [ZeroRfqQuoteMessage EXCEPT !.bidQuantity = one] : one \in Sample(4) }
        \cup { [ZeroRfqQuoteMessage EXCEPT !.offerPrice = one] : one \in Sample(8) }
        \cup { [ZeroRfqQuoteMessage EXCEPT !.offerQuantity = one] : one \in Sample(4) }
        \cup { [ZeroRfqQuoteMessage EXCEPT !.autoCancel = one] : one \in Sample(1) }
        \cup { [ZeroRfqQuoteMessage EXCEPT !.marketMaker = one] : one \in Sample(11) }
        \cup { [ZeroRfqQuoteMessage EXCEPT !.marketMakerFirm = one] : one \in Sample(11) }
        \cup { [ZeroRfqQuoteMessage EXCEPT !.bidId = one] : one \in Sample(12) }
        \cup { [ZeroRfqQuoteMessage EXCEPT !.offerId = one] : one \in Sample(12) }
        \cup { [ZeroRfqQuoteMessage EXCEPT !.capacity = one] : one \in Sample(1) }
        \cup { [ZeroRfqQuoteMessage EXCEPT !.clearingAccount = one] : one \in Sample(1) }
        \cup { [ZeroRfqQuoteMessage EXCEPT !.clientId = one] : one \in Sample(4) }
        \cup { [ZeroRfqQuoteMessage EXCEPT !.investmentDecisionMaker = one] : one \in Sample(4) }
        \cup { [ZeroRfqQuoteMessage EXCEPT !.executingTrader = one] : one \in Sample(4) }
        \cup { [ZeroRfqQuoteMessage EXCEPT !.miFidFlags = one] : one \in Sample(1) }
        \cup { [ZeroRfqQuoteMessage EXCEPT !.partyRoleQualifiers = one] : one \in Sample(1) }
        \cup { [ZeroRfqQuoteMessage EXCEPT !.reserved16 = one] : one \in Sample(16) }

(***************************************************************************)
(* Quote Ack Message: 65 bytes                                             *)
(***************************************************************************)

QuoteAckMessage ==
    [ partitionId    : Sample(1),
      sequenceNumber : Sample(4),
      quoteMsgId     : Sample(20),
      rfqId          : Sample(10),
      bidId          : Sample(12),
      offerId        : Sample(12),
      quoteAckStatus : Sample(1),
      rejectCode     : Sample(4),
      orderBook      : Sample(1) ]

EncodeQuoteAckMessage(message) ==
    message.partitionId
        \o message.sequenceNumber
        \o message.quoteMsgId
        \o message.rfqId
        \o message.bidId
        \o message.offerId
        \o message.quoteAckStatus
        \o message.rejectCode
        \o message.orderBook

DecodeQuoteAckMessage(bytes) ==
    LET partitionId == ReadBytes(bytes, 1) IN IF ~partitionId.ok THEN Fail ELSE
    LET sequenceNumber == ReadBytes(partitionId.rest, 4) IN IF ~sequenceNumber.ok THEN Fail ELSE
    LET quoteMsgId == ReadBytes(sequenceNumber.rest, 20) IN IF ~quoteMsgId.ok THEN Fail ELSE
    LET rfqId == ReadBytes(quoteMsgId.rest, 10) IN IF ~rfqId.ok THEN Fail ELSE
    LET bidId == ReadBytes(rfqId.rest, 12) IN IF ~bidId.ok THEN Fail ELSE
    LET offerId == ReadBytes(bidId.rest, 12) IN IF ~offerId.ok THEN Fail ELSE
    LET quoteAckStatus == ReadBytes(offerId.rest, 1) IN IF ~quoteAckStatus.ok THEN Fail ELSE
    LET rejectCode == ReadBytes(quoteAckStatus.rest, 4) IN IF ~rejectCode.ok THEN Fail ELSE
    LET orderBook == ReadBytes(rejectCode.rest, 1) IN IF ~orderBook.ok THEN Fail ELSE
    Ok([ partitionId    |-> partitionId.value,
         sequenceNumber |-> sequenceNumber.value,
         quoteMsgId     |-> quoteMsgId.value,
         rfqId          |-> rfqId.value,
         bidId          |-> bidId.value,
         offerId        |-> offerId.value,
         quoteAckStatus |-> quoteAckStatus.value,
         rejectCode     |-> rejectCode.value,
         orderBook      |-> orderBook.value ], orderBook.rest)

ZeroQuoteAckMessage ==
    [ partitionId    |-> [i \in 1 .. 1 |-> 0],
      sequenceNumber |-> [i \in 1 .. 4 |-> 0],
      quoteMsgId     |-> [i \in 1 .. 20 |-> 0],
      rfqId          |-> [i \in 1 .. 10 |-> 0],
      bidId          |-> [i \in 1 .. 12 |-> 0],
      offerId        |-> [i \in 1 .. 12 |-> 0],
      quoteAckStatus |-> [i \in 1 .. 1 |-> 0],
      rejectCode     |-> [i \in 1 .. 4 |-> 0],
      orderBook      |-> [i \in 1 .. 1 |-> 0] ]

(* Quote Ack Message at zero, then each field in turn at the values it is checked at *)
CheckedQuoteAckMessage ==
    { ZeroQuoteAckMessage }
        \cup { [ZeroQuoteAckMessage EXCEPT !.partitionId = one] : one \in Sample(1) }
        \cup { [ZeroQuoteAckMessage EXCEPT !.sequenceNumber = one] : one \in Sample(4) }
        \cup { [ZeroQuoteAckMessage EXCEPT !.quoteMsgId = one] : one \in Sample(20) }
        \cup { [ZeroQuoteAckMessage EXCEPT !.rfqId = one] : one \in Sample(10) }
        \cup { [ZeroQuoteAckMessage EXCEPT !.bidId = one] : one \in Sample(12) }
        \cup { [ZeroQuoteAckMessage EXCEPT !.offerId = one] : one \in Sample(12) }
        \cup { [ZeroQuoteAckMessage EXCEPT !.quoteAckStatus = one] : one \in Sample(1) }
        \cup { [ZeroQuoteAckMessage EXCEPT !.rejectCode = one] : one \in Sample(4) }
        \cup { [ZeroQuoteAckMessage EXCEPT !.orderBook = one] : one \in Sample(1) }

(***************************************************************************)
(* Quote Response Message: 88 bytes                                        *)
(***************************************************************************)

QuoteResponseMessage ==
    [ partitionId     : Sample(1),
      sequenceNumber  : Sample(4),
      quoteMsgId      : Sample(20),
      rfqId           : Sample(10),
      quoteRespType   : Sample(1),
      instrumentId    : Sample(4),
      side            : Sample(1),
      orderQuantity   : Sample(4),
      limitPrice      : Sample(8),
      orderBook       : Sample(1),
      bidId           : Sample(12),
      offerId         : Sample(12),
      capacity        : Sample(1),
      clearingAccount : Sample(1),
      reserved8       : Sample(8) ]

EncodeQuoteResponseMessage(message) ==
    message.partitionId
        \o message.sequenceNumber
        \o message.quoteMsgId
        \o message.rfqId
        \o message.quoteRespType
        \o message.instrumentId
        \o message.side
        \o message.orderQuantity
        \o message.limitPrice
        \o message.orderBook
        \o message.bidId
        \o message.offerId
        \o message.capacity
        \o message.clearingAccount
        \o message.reserved8

DecodeQuoteResponseMessage(bytes) ==
    LET partitionId == ReadBytes(bytes, 1) IN IF ~partitionId.ok THEN Fail ELSE
    LET sequenceNumber == ReadBytes(partitionId.rest, 4) IN IF ~sequenceNumber.ok THEN Fail ELSE
    LET quoteMsgId == ReadBytes(sequenceNumber.rest, 20) IN IF ~quoteMsgId.ok THEN Fail ELSE
    LET rfqId == ReadBytes(quoteMsgId.rest, 10) IN IF ~rfqId.ok THEN Fail ELSE
    LET quoteRespType == ReadBytes(rfqId.rest, 1) IN IF ~quoteRespType.ok THEN Fail ELSE
    LET instrumentId == ReadBytes(quoteRespType.rest, 4) IN IF ~instrumentId.ok THEN Fail ELSE
    LET side == ReadBytes(instrumentId.rest, 1) IN IF ~side.ok THEN Fail ELSE
    LET orderQuantity == ReadBytes(side.rest, 4) IN IF ~orderQuantity.ok THEN Fail ELSE
    LET limitPrice == ReadBytes(orderQuantity.rest, 8) IN IF ~limitPrice.ok THEN Fail ELSE
    LET orderBook == ReadBytes(limitPrice.rest, 1) IN IF ~orderBook.ok THEN Fail ELSE
    LET bidId == ReadBytes(orderBook.rest, 12) IN IF ~bidId.ok THEN Fail ELSE
    LET offerId == ReadBytes(bidId.rest, 12) IN IF ~offerId.ok THEN Fail ELSE
    LET capacity == ReadBytes(offerId.rest, 1) IN IF ~capacity.ok THEN Fail ELSE
    LET clearingAccount == ReadBytes(capacity.rest, 1) IN IF ~clearingAccount.ok THEN Fail ELSE
    LET reserved8 == ReadBytes(clearingAccount.rest, 8) IN IF ~reserved8.ok THEN Fail ELSE
    Ok([ partitionId     |-> partitionId.value,
         sequenceNumber  |-> sequenceNumber.value,
         quoteMsgId      |-> quoteMsgId.value,
         rfqId           |-> rfqId.value,
         quoteRespType   |-> quoteRespType.value,
         instrumentId    |-> instrumentId.value,
         side            |-> side.value,
         orderQuantity   |-> orderQuantity.value,
         limitPrice      |-> limitPrice.value,
         orderBook       |-> orderBook.value,
         bidId           |-> bidId.value,
         offerId         |-> offerId.value,
         capacity        |-> capacity.value,
         clearingAccount |-> clearingAccount.value,
         reserved8       |-> reserved8.value ], reserved8.rest)

ZeroQuoteResponseMessage ==
    [ partitionId     |-> [i \in 1 .. 1 |-> 0],
      sequenceNumber  |-> [i \in 1 .. 4 |-> 0],
      quoteMsgId      |-> [i \in 1 .. 20 |-> 0],
      rfqId           |-> [i \in 1 .. 10 |-> 0],
      quoteRespType   |-> [i \in 1 .. 1 |-> 0],
      instrumentId    |-> [i \in 1 .. 4 |-> 0],
      side            |-> [i \in 1 .. 1 |-> 0],
      orderQuantity   |-> [i \in 1 .. 4 |-> 0],
      limitPrice      |-> [i \in 1 .. 8 |-> 0],
      orderBook       |-> [i \in 1 .. 1 |-> 0],
      bidId           |-> [i \in 1 .. 12 |-> 0],
      offerId         |-> [i \in 1 .. 12 |-> 0],
      capacity        |-> [i \in 1 .. 1 |-> 0],
      clearingAccount |-> [i \in 1 .. 1 |-> 0],
      reserved8       |-> [i \in 1 .. 8 |-> 0] ]

(* Quote Response Message at zero, then each field in turn at the values it is checked at *)
CheckedQuoteResponseMessage ==
    { ZeroQuoteResponseMessage }
        \cup { [ZeroQuoteResponseMessage EXCEPT !.partitionId = one] : one \in Sample(1) }
        \cup { [ZeroQuoteResponseMessage EXCEPT !.sequenceNumber = one] : one \in Sample(4) }
        \cup { [ZeroQuoteResponseMessage EXCEPT !.quoteMsgId = one] : one \in Sample(20) }
        \cup { [ZeroQuoteResponseMessage EXCEPT !.rfqId = one] : one \in Sample(10) }
        \cup { [ZeroQuoteResponseMessage EXCEPT !.quoteRespType = one] : one \in Sample(1) }
        \cup { [ZeroQuoteResponseMessage EXCEPT !.instrumentId = one] : one \in Sample(4) }
        \cup { [ZeroQuoteResponseMessage EXCEPT !.side = one] : one \in Sample(1) }
        \cup { [ZeroQuoteResponseMessage EXCEPT !.orderQuantity = one] : one \in Sample(4) }
        \cup { [ZeroQuoteResponseMessage EXCEPT !.limitPrice = one] : one \in Sample(8) }
        \cup { [ZeroQuoteResponseMessage EXCEPT !.orderBook = one] : one \in Sample(1) }
        \cup { [ZeroQuoteResponseMessage EXCEPT !.bidId = one] : one \in Sample(12) }
        \cup { [ZeroQuoteResponseMessage EXCEPT !.offerId = one] : one \in Sample(12) }
        \cup { [ZeroQuoteResponseMessage EXCEPT !.capacity = one] : one \in Sample(1) }
        \cup { [ZeroQuoteResponseMessage EXCEPT !.clearingAccount = one] : one \in Sample(1) }
        \cup { [ZeroQuoteResponseMessage EXCEPT !.reserved8 = one] : one \in Sample(8) }

(***************************************************************************)
(* Transact Time: 8 bytes                                                  *)
(***************************************************************************)

TransactTime4 ==
    [ seconds     : Sample(4),
      nanoseconds : Sample(4) ]

EncodeTransactTime4(message) ==
    message.seconds
        \o message.nanoseconds

DecodeTransactTime4(bytes) ==
    LET seconds == ReadBytes(bytes, 4) IN IF ~seconds.ok THEN Fail ELSE
    LET nanoseconds == ReadBytes(seconds.rest, 4) IN IF ~nanoseconds.ok THEN Fail ELSE
    Ok([ seconds     |-> seconds.value,
         nanoseconds |-> nanoseconds.value ], nanoseconds.rest)

ZeroTransactTime4 ==
    [ seconds     |-> [i \in 1 .. 4 |-> 0],
      nanoseconds |-> [i \in 1 .. 4 |-> 0] ]

(* Transact Time at zero, then each field in turn at the values it is checked at *)
CheckedTransactTime4 ==
    { ZeroTransactTime4 }
        \cup { [ZeroTransactTime4 EXCEPT !.seconds = one] : one \in Sample(4) }
        \cup { [ZeroTransactTime4 EXCEPT !.nanoseconds = one] : one \in Sample(4) }

(***************************************************************************)
(* Rfq Execution Report Message: 153 bytes                                 *)
(***************************************************************************)

RfqExecutionReportMessage ==
    [ partitionId                   : Sample(1),
      sequenceNumber                : Sample(4),
      executionId                   : Sample(12),
      rfqId                         : Sample(10),
      orderId                       : Sample(12),
      executionType                 : Sample(1),
      tradeMatchId                  : Sample(8),
      side                          : Sample(1),
      executedQuantity              : Sample(4),
      executedPrice                 : Sample(8),
      transactTime                  : TransactTime4,
      reserved8                     : Sample(8),
      secondReserved8               : Sample(8),
      rfqExecutionReportOrderStatus : Sample(1),
      leavesQuantity                : Sample(4),
      instrumentId                  : Sample(4),
      thirdReserved8                : Sample(8),
      fourthReserved8               : Sample(8),
      contraFirm                    : Sample(11),
      capacity                      : Sample(1),
      clearingAccount               : Sample(1),
      waiverFlags                   : Sample(1),
      executionReportRefId          : Sample(12),
      contraOrderBook               : Sample(1),
      avgPx                         : Sample(8),
      lastMarket                    : Sample(1),
      reserved7                     : Sample(7) ]

EncodeRfqExecutionReportMessage(message) ==
    message.partitionId
        \o message.sequenceNumber
        \o message.executionId
        \o message.rfqId
        \o message.orderId
        \o message.executionType
        \o message.tradeMatchId
        \o message.side
        \o message.executedQuantity
        \o message.executedPrice
        \o EncodeTransactTime4(message.transactTime)
        \o message.reserved8
        \o message.secondReserved8
        \o message.rfqExecutionReportOrderStatus
        \o message.leavesQuantity
        \o message.instrumentId
        \o message.thirdReserved8
        \o message.fourthReserved8
        \o message.contraFirm
        \o message.capacity
        \o message.clearingAccount
        \o message.waiverFlags
        \o message.executionReportRefId
        \o message.contraOrderBook
        \o message.avgPx
        \o message.lastMarket
        \o message.reserved7

DecodeRfqExecutionReportMessage(bytes) ==
    LET partitionId == ReadBytes(bytes, 1) IN IF ~partitionId.ok THEN Fail ELSE
    LET sequenceNumber == ReadBytes(partitionId.rest, 4) IN IF ~sequenceNumber.ok THEN Fail ELSE
    LET executionId == ReadBytes(sequenceNumber.rest, 12) IN IF ~executionId.ok THEN Fail ELSE
    LET rfqId == ReadBytes(executionId.rest, 10) IN IF ~rfqId.ok THEN Fail ELSE
    LET orderId == ReadBytes(rfqId.rest, 12) IN IF ~orderId.ok THEN Fail ELSE
    LET executionType == ReadBytes(orderId.rest, 1) IN IF ~executionType.ok THEN Fail ELSE
    LET tradeMatchId == ReadBytes(executionType.rest, 8) IN IF ~tradeMatchId.ok THEN Fail ELSE
    LET side == ReadBytes(tradeMatchId.rest, 1) IN IF ~side.ok THEN Fail ELSE
    LET executedQuantity == ReadBytes(side.rest, 4) IN IF ~executedQuantity.ok THEN Fail ELSE
    LET executedPrice == ReadBytes(executedQuantity.rest, 8) IN IF ~executedPrice.ok THEN Fail ELSE
    LET transactTime == DecodeTransactTime4(executedPrice.rest) IN IF ~transactTime.ok THEN Fail ELSE
    LET reserved8 == ReadBytes(transactTime.rest, 8) IN IF ~reserved8.ok THEN Fail ELSE
    LET secondReserved8 == ReadBytes(reserved8.rest, 8) IN IF ~secondReserved8.ok THEN Fail ELSE
    LET rfqExecutionReportOrderStatus == ReadBytes(secondReserved8.rest, 1) IN IF ~rfqExecutionReportOrderStatus.ok THEN Fail ELSE
    LET leavesQuantity == ReadBytes(rfqExecutionReportOrderStatus.rest, 4) IN IF ~leavesQuantity.ok THEN Fail ELSE
    LET instrumentId == ReadBytes(leavesQuantity.rest, 4) IN IF ~instrumentId.ok THEN Fail ELSE
    LET thirdReserved8 == ReadBytes(instrumentId.rest, 8) IN IF ~thirdReserved8.ok THEN Fail ELSE
    LET fourthReserved8 == ReadBytes(thirdReserved8.rest, 8) IN IF ~fourthReserved8.ok THEN Fail ELSE
    LET contraFirm == ReadBytes(fourthReserved8.rest, 11) IN IF ~contraFirm.ok THEN Fail ELSE
    LET capacity == ReadBytes(contraFirm.rest, 1) IN IF ~capacity.ok THEN Fail ELSE
    LET clearingAccount == ReadBytes(capacity.rest, 1) IN IF ~clearingAccount.ok THEN Fail ELSE
    LET waiverFlags == ReadBytes(clearingAccount.rest, 1) IN IF ~waiverFlags.ok THEN Fail ELSE
    LET executionReportRefId == ReadBytes(waiverFlags.rest, 12) IN IF ~executionReportRefId.ok THEN Fail ELSE
    LET contraOrderBook == ReadBytes(executionReportRefId.rest, 1) IN IF ~contraOrderBook.ok THEN Fail ELSE
    LET avgPx == ReadBytes(contraOrderBook.rest, 8) IN IF ~avgPx.ok THEN Fail ELSE
    LET lastMarket == ReadBytes(avgPx.rest, 1) IN IF ~lastMarket.ok THEN Fail ELSE
    LET reserved7 == ReadBytes(lastMarket.rest, 7) IN IF ~reserved7.ok THEN Fail ELSE
    Ok([ partitionId                   |-> partitionId.value,
         sequenceNumber                |-> sequenceNumber.value,
         executionId                   |-> executionId.value,
         rfqId                         |-> rfqId.value,
         orderId                       |-> orderId.value,
         executionType                 |-> executionType.value,
         tradeMatchId                  |-> tradeMatchId.value,
         side                          |-> side.value,
         executedQuantity              |-> executedQuantity.value,
         executedPrice                 |-> executedPrice.value,
         transactTime                  |-> transactTime.value,
         reserved8                     |-> reserved8.value,
         secondReserved8               |-> secondReserved8.value,
         rfqExecutionReportOrderStatus |-> rfqExecutionReportOrderStatus.value,
         leavesQuantity                |-> leavesQuantity.value,
         instrumentId                  |-> instrumentId.value,
         thirdReserved8                |-> thirdReserved8.value,
         fourthReserved8               |-> fourthReserved8.value,
         contraFirm                    |-> contraFirm.value,
         capacity                      |-> capacity.value,
         clearingAccount               |-> clearingAccount.value,
         waiverFlags                   |-> waiverFlags.value,
         executionReportRefId          |-> executionReportRefId.value,
         contraOrderBook               |-> contraOrderBook.value,
         avgPx                         |-> avgPx.value,
         lastMarket                    |-> lastMarket.value,
         reserved7                     |-> reserved7.value ], reserved7.rest)

ZeroRfqExecutionReportMessage ==
    [ partitionId                   |-> [i \in 1 .. 1 |-> 0],
      sequenceNumber                |-> [i \in 1 .. 4 |-> 0],
      executionId                   |-> [i \in 1 .. 12 |-> 0],
      rfqId                         |-> [i \in 1 .. 10 |-> 0],
      orderId                       |-> [i \in 1 .. 12 |-> 0],
      executionType                 |-> [i \in 1 .. 1 |-> 0],
      tradeMatchId                  |-> [i \in 1 .. 8 |-> 0],
      side                          |-> [i \in 1 .. 1 |-> 0],
      executedQuantity              |-> [i \in 1 .. 4 |-> 0],
      executedPrice                 |-> [i \in 1 .. 8 |-> 0],
      transactTime                  |-> ZeroTransactTime4,
      reserved8                     |-> [i \in 1 .. 8 |-> 0],
      secondReserved8               |-> [i \in 1 .. 8 |-> 0],
      rfqExecutionReportOrderStatus |-> [i \in 1 .. 1 |-> 0],
      leavesQuantity                |-> [i \in 1 .. 4 |-> 0],
      instrumentId                  |-> [i \in 1 .. 4 |-> 0],
      thirdReserved8                |-> [i \in 1 .. 8 |-> 0],
      fourthReserved8               |-> [i \in 1 .. 8 |-> 0],
      contraFirm                    |-> [i \in 1 .. 11 |-> 0],
      capacity                      |-> [i \in 1 .. 1 |-> 0],
      clearingAccount               |-> [i \in 1 .. 1 |-> 0],
      waiverFlags                   |-> [i \in 1 .. 1 |-> 0],
      executionReportRefId          |-> [i \in 1 .. 12 |-> 0],
      contraOrderBook               |-> [i \in 1 .. 1 |-> 0],
      avgPx                         |-> [i \in 1 .. 8 |-> 0],
      lastMarket                    |-> [i \in 1 .. 1 |-> 0],
      reserved7                     |-> [i \in 1 .. 7 |-> 0] ]

(* Rfq Execution Report Message at zero, then each field in turn at the values it is checked at *)
CheckedRfqExecutionReportMessage ==
    { ZeroRfqExecutionReportMessage }
        \cup { [ZeroRfqExecutionReportMessage EXCEPT !.partitionId = one] : one \in Sample(1) }
        \cup { [ZeroRfqExecutionReportMessage EXCEPT !.sequenceNumber = one] : one \in Sample(4) }
        \cup { [ZeroRfqExecutionReportMessage EXCEPT !.executionId = one] : one \in Sample(12) }
        \cup { [ZeroRfqExecutionReportMessage EXCEPT !.rfqId = one] : one \in Sample(10) }
        \cup { [ZeroRfqExecutionReportMessage EXCEPT !.orderId = one] : one \in Sample(12) }
        \cup { [ZeroRfqExecutionReportMessage EXCEPT !.executionType = one] : one \in Sample(1) }
        \cup { [ZeroRfqExecutionReportMessage EXCEPT !.tradeMatchId = one] : one \in Sample(8) }
        \cup { [ZeroRfqExecutionReportMessage EXCEPT !.side = one] : one \in Sample(1) }
        \cup { [ZeroRfqExecutionReportMessage EXCEPT !.executedQuantity = one] : one \in Sample(4) }
        \cup { [ZeroRfqExecutionReportMessage EXCEPT !.executedPrice = one] : one \in Sample(8) }
        \cup { [ZeroRfqExecutionReportMessage EXCEPT !.transactTime = one] : one \in CheckedTransactTime4 }
        \cup { [ZeroRfqExecutionReportMessage EXCEPT !.reserved8 = one] : one \in Sample(8) }
        \cup { [ZeroRfqExecutionReportMessage EXCEPT !.secondReserved8 = one] : one \in Sample(8) }
        \cup { [ZeroRfqExecutionReportMessage EXCEPT !.rfqExecutionReportOrderStatus = one] : one \in Sample(1) }
        \cup { [ZeroRfqExecutionReportMessage EXCEPT !.leavesQuantity = one] : one \in Sample(4) }
        \cup { [ZeroRfqExecutionReportMessage EXCEPT !.instrumentId = one] : one \in Sample(4) }
        \cup { [ZeroRfqExecutionReportMessage EXCEPT !.thirdReserved8 = one] : one \in Sample(8) }
        \cup { [ZeroRfqExecutionReportMessage EXCEPT !.fourthReserved8 = one] : one \in Sample(8) }
        \cup { [ZeroRfqExecutionReportMessage EXCEPT !.contraFirm = one] : one \in Sample(11) }
        \cup { [ZeroRfqExecutionReportMessage EXCEPT !.capacity = one] : one \in Sample(1) }
        \cup { [ZeroRfqExecutionReportMessage EXCEPT !.clearingAccount = one] : one \in Sample(1) }
        \cup { [ZeroRfqExecutionReportMessage EXCEPT !.waiverFlags = one] : one \in Sample(1) }
        \cup { [ZeroRfqExecutionReportMessage EXCEPT !.executionReportRefId = one] : one \in Sample(12) }
        \cup { [ZeroRfqExecutionReportMessage EXCEPT !.contraOrderBook = one] : one \in Sample(1) }
        \cup { [ZeroRfqExecutionReportMessage EXCEPT !.avgPx = one] : one \in Sample(8) }
        \cup { [ZeroRfqExecutionReportMessage EXCEPT !.lastMarket = one] : one \in Sample(1) }
        \cup { [ZeroRfqExecutionReportMessage EXCEPT !.reserved7 = one] : one \in Sample(7) }

(***************************************************************************)
(* Transact Time: 8 bytes                                                  *)
(***************************************************************************)

TransactTime5 ==
    [ seconds     : Sample(4),
      nanoseconds : Sample(4) ]

EncodeTransactTime5(message) ==
    message.seconds
        \o message.nanoseconds

DecodeTransactTime5(bytes) ==
    LET seconds == ReadBytes(bytes, 4) IN IF ~seconds.ok THEN Fail ELSE
    LET nanoseconds == ReadBytes(seconds.rest, 4) IN IF ~nanoseconds.ok THEN Fail ELSE
    Ok([ seconds     |-> seconds.value,
         nanoseconds |-> nanoseconds.value ], nanoseconds.rest)

ZeroTransactTime5 ==
    [ seconds     |-> [i \in 1 .. 4 |-> 0],
      nanoseconds |-> [i \in 1 .. 4 |-> 0] ]

(* Transact Time at zero, then each field in turn at the values it is checked at *)
CheckedTransactTime5 ==
    { ZeroTransactTime5 }
        \cup { [ZeroTransactTime5 EXCEPT !.seconds = one] : one \in Sample(4) }
        \cup { [ZeroTransactTime5 EXCEPT !.nanoseconds = one] : one \in Sample(4) }

(***************************************************************************)
(* Business Reject Message: 59 bytes                                       *)
(***************************************************************************)

BusinessRejectMessage ==
    [ appId         : Sample(1),
      sequenceNo    : Sample(4),
      rejectCode    : Sample(4),
      clientOrderId : Sample(20),
      orderId       : Sample(12),
      transactTime  : TransactTime5,
      reserved10    : Sample(10) ]

EncodeBusinessRejectMessage(message) ==
    message.appId
        \o message.sequenceNo
        \o message.rejectCode
        \o message.clientOrderId
        \o message.orderId
        \o EncodeTransactTime5(message.transactTime)
        \o message.reserved10

DecodeBusinessRejectMessage(bytes) ==
    LET appId == ReadBytes(bytes, 1) IN IF ~appId.ok THEN Fail ELSE
    LET sequenceNo == ReadBytes(appId.rest, 4) IN IF ~sequenceNo.ok THEN Fail ELSE
    LET rejectCode == ReadBytes(sequenceNo.rest, 4) IN IF ~rejectCode.ok THEN Fail ELSE
    LET clientOrderId == ReadBytes(rejectCode.rest, 20) IN IF ~clientOrderId.ok THEN Fail ELSE
    LET orderId == ReadBytes(clientOrderId.rest, 12) IN IF ~orderId.ok THEN Fail ELSE
    LET transactTime == DecodeTransactTime5(orderId.rest) IN IF ~transactTime.ok THEN Fail ELSE
    LET reserved10 == ReadBytes(transactTime.rest, 10) IN IF ~reserved10.ok THEN Fail ELSE
    Ok([ appId         |-> appId.value,
         sequenceNo    |-> sequenceNo.value,
         rejectCode    |-> rejectCode.value,
         clientOrderId |-> clientOrderId.value,
         orderId       |-> orderId.value,
         transactTime  |-> transactTime.value,
         reserved10    |-> reserved10.value ], reserved10.rest)

ZeroBusinessRejectMessage ==
    [ appId         |-> [i \in 1 .. 1 |-> 0],
      sequenceNo    |-> [i \in 1 .. 4 |-> 0],
      rejectCode    |-> [i \in 1 .. 4 |-> 0],
      clientOrderId |-> [i \in 1 .. 20 |-> 0],
      orderId       |-> [i \in 1 .. 12 |-> 0],
      transactTime  |-> ZeroTransactTime5,
      reserved10    |-> [i \in 1 .. 10 |-> 0] ]

(* Business Reject Message at zero, then each field in turn at the values it is checked at *)
CheckedBusinessRejectMessage ==
    { ZeroBusinessRejectMessage }
        \cup { [ZeroBusinessRejectMessage EXCEPT !.appId = one] : one \in Sample(1) }
        \cup { [ZeroBusinessRejectMessage EXCEPT !.sequenceNo = one] : one \in Sample(4) }
        \cup { [ZeroBusinessRejectMessage EXCEPT !.rejectCode = one] : one \in Sample(4) }
        \cup { [ZeroBusinessRejectMessage EXCEPT !.clientOrderId = one] : one \in Sample(20) }
        \cup { [ZeroBusinessRejectMessage EXCEPT !.orderId = one] : one \in Sample(12) }
        \cup { [ZeroBusinessRejectMessage EXCEPT !.transactTime = one] : one \in CheckedTransactTime5 }
        \cup { [ZeroBusinessRejectMessage EXCEPT !.reserved10 = one] : one \in Sample(10) }

(***************************************************************************)
(* Payload, selected by Message Type                                       *)
(***************************************************************************)

LogonMessageCode == 65  \* "A"
LogonReplyMessageCode == 66  \* "B"
LogoutMessageCode == 53  \* "5"
HeartbeatMessageCode == 48  \* "0"
RejectMessageCode == 51  \* "3"
SystemStatusMessageCode == 110  \* "n"
NewOrderMessageCode == 68  \* "D"
NewQuoteMessageCode == 83  \* "S"
OrderCancelReplaceRequestMessageCode == 71  \* "G"
OrderCancelRequestMessageCode == 70  \* "F"
OrderMassCancelRequestMessageCode == 113  \* "q"
ExecutionReportMessageCode == 56  \* "8"
OrderCancelRejectMessageCode == 57  \* "9"
OrderMassCancelReportMessageCode == 114  \* "r"
QuoteRequestMessageCode == 97  \* "a"
QuoteStatusReportMessageCode == 99  \* "c"
QuoteRequestRejectMessageCode == 98  \* "b"
RfqQuoteMessageCode == 100  \* "d"
QuoteAckMessageCode == 101  \* "e"
QuoteResponseMessageCode == 102  \* "f"
RfqExecutionReportMessageCode == 103  \* "g"
BusinessRejectMessageCode == 106  \* "j"

Payload ==
    [ tag : {LogonMessageCode}, body : LogonMessage ]
        \cup [ tag : {LogonReplyMessageCode}, body : LogonReplyMessage ]
        \cup [ tag : {LogoutMessageCode}, body : LogoutMessage ]
        \cup [ tag : {HeartbeatMessageCode}, body : {[empty |-> 0]} ]
        \cup [ tag : {RejectMessageCode}, body : RejectMessage ]
        \cup [ tag : {SystemStatusMessageCode}, body : SystemStatusMessage ]
        \cup [ tag : {NewOrderMessageCode}, body : NewOrderMessage ]
        \cup [ tag : {NewQuoteMessageCode}, body : NewQuoteMessage ]
        \cup [ tag : {OrderCancelReplaceRequestMessageCode}, body : OrderCancelReplaceRequestMessage ]
        \cup [ tag : {OrderCancelRequestMessageCode}, body : OrderCancelRequestMessage ]
        \cup [ tag : {OrderMassCancelRequestMessageCode}, body : OrderMassCancelRequestMessage ]
        \cup [ tag : {ExecutionReportMessageCode}, body : ExecutionReportMessage ]
        \cup [ tag : {OrderCancelRejectMessageCode}, body : OrderCancelRejectMessage ]
        \cup [ tag : {OrderMassCancelReportMessageCode}, body : OrderMassCancelReportMessage ]
        \cup [ tag : {QuoteRequestMessageCode}, body : QuoteRequestMessage ]
        \cup [ tag : {QuoteStatusReportMessageCode}, body : QuoteStatusReportMessage ]
        \cup [ tag : {QuoteRequestRejectMessageCode}, body : QuoteRequestRejectMessage ]
        \cup [ tag : {RfqQuoteMessageCode}, body : RfqQuoteMessage ]
        \cup [ tag : {QuoteAckMessageCode}, body : QuoteAckMessage ]
        \cup [ tag : {QuoteResponseMessageCode}, body : QuoteResponseMessage ]
        \cup [ tag : {RfqExecutionReportMessageCode}, body : RfqExecutionReportMessage ]
        \cup [ tag : {BusinessRejectMessageCode}, body : BusinessRejectMessage ]

EncodePayload(message) ==
    CASE message.tag = LogonMessageCode -> EncodeLogonMessage(message.body)
      [] message.tag = LogonReplyMessageCode -> EncodeLogonReplyMessage(message.body)
      [] message.tag = LogoutMessageCode -> EncodeLogoutMessage(message.body)
      [] message.tag = HeartbeatMessageCode -> << >>
      [] message.tag = RejectMessageCode -> EncodeRejectMessage(message.body)
      [] message.tag = SystemStatusMessageCode -> EncodeSystemStatusMessage(message.body)
      [] message.tag = NewOrderMessageCode -> EncodeNewOrderMessage(message.body)
      [] message.tag = NewQuoteMessageCode -> EncodeNewQuoteMessage(message.body)
      [] message.tag = OrderCancelReplaceRequestMessageCode -> EncodeOrderCancelReplaceRequestMessage(message.body)
      [] message.tag = OrderCancelRequestMessageCode -> EncodeOrderCancelRequestMessage(message.body)
      [] message.tag = OrderMassCancelRequestMessageCode -> EncodeOrderMassCancelRequestMessage(message.body)
      [] message.tag = ExecutionReportMessageCode -> EncodeExecutionReportMessage(message.body)
      [] message.tag = OrderCancelRejectMessageCode -> EncodeOrderCancelRejectMessage(message.body)
      [] message.tag = OrderMassCancelReportMessageCode -> EncodeOrderMassCancelReportMessage(message.body)
      [] message.tag = QuoteRequestMessageCode -> EncodeQuoteRequestMessage(message.body)
      [] message.tag = QuoteStatusReportMessageCode -> EncodeQuoteStatusReportMessage(message.body)
      [] message.tag = QuoteRequestRejectMessageCode -> EncodeQuoteRequestRejectMessage(message.body)
      [] message.tag = RfqQuoteMessageCode -> EncodeRfqQuoteMessage(message.body)
      [] message.tag = QuoteAckMessageCode -> EncodeQuoteAckMessage(message.body)
      [] message.tag = QuoteResponseMessageCode -> EncodeQuoteResponseMessage(message.body)
      [] message.tag = RfqExecutionReportMessageCode -> EncodeRfqExecutionReportMessage(message.body)
      [] message.tag = BusinessRejectMessageCode -> EncodeBusinessRejectMessage(message.body)

DecodePayload(tag, bytes) ==
    LET read ==
            CASE tag = LogonMessageCode -> DecodeLogonMessage(bytes)
              [] tag = LogonReplyMessageCode -> DecodeLogonReplyMessage(bytes)
              [] tag = LogoutMessageCode -> DecodeLogoutMessage(bytes)
              [] tag = HeartbeatMessageCode -> Ok([empty |-> 0], bytes)
              [] tag = RejectMessageCode -> DecodeRejectMessage(bytes)
              [] tag = SystemStatusMessageCode -> DecodeSystemStatusMessage(bytes)
              [] tag = NewOrderMessageCode -> DecodeNewOrderMessage(bytes)
              [] tag = NewQuoteMessageCode -> DecodeNewQuoteMessage(bytes)
              [] tag = OrderCancelReplaceRequestMessageCode -> DecodeOrderCancelReplaceRequestMessage(bytes)
              [] tag = OrderCancelRequestMessageCode -> DecodeOrderCancelRequestMessage(bytes)
              [] tag = OrderMassCancelRequestMessageCode -> DecodeOrderMassCancelRequestMessage(bytes)
              [] tag = ExecutionReportMessageCode -> DecodeExecutionReportMessage(bytes)
              [] tag = OrderCancelRejectMessageCode -> DecodeOrderCancelRejectMessage(bytes)
              [] tag = OrderMassCancelReportMessageCode -> DecodeOrderMassCancelReportMessage(bytes)
              [] tag = QuoteRequestMessageCode -> DecodeQuoteRequestMessage(bytes)
              [] tag = QuoteStatusReportMessageCode -> DecodeQuoteStatusReportMessage(bytes)
              [] tag = QuoteRequestRejectMessageCode -> DecodeQuoteRequestRejectMessage(bytes)
              [] tag = RfqQuoteMessageCode -> DecodeRfqQuoteMessage(bytes)
              [] tag = QuoteAckMessageCode -> DecodeQuoteAckMessage(bytes)
              [] tag = QuoteResponseMessageCode -> DecodeQuoteResponseMessage(bytes)
              [] tag = RfqExecutionReportMessageCode -> DecodeRfqExecutionReportMessage(bytes)
              [] tag = BusinessRejectMessageCode -> DecodeBusinessRejectMessage(bytes)
              [] OTHER -> Fail
    IN  IF ~read.ok THEN Fail ELSE Ok([tag |-> tag, body |-> read.value], read.rest)

ZeroPayload == [tag |-> LogonMessageCode, body |-> ZeroLogonMessage]

(* Each Payload in turn, at the values the message it names is checked at *)
CheckedPayload ==
    { [tag |-> LogonMessageCode, body |-> one] : one \in CheckedLogonMessage }
        \cup { [tag |-> LogonReplyMessageCode, body |-> one] : one \in CheckedLogonReplyMessage }
        \cup { [tag |-> LogoutMessageCode, body |-> one] : one \in CheckedLogoutMessage }
        \cup { [tag |-> HeartbeatMessageCode, body |-> [empty |-> 0]] }
        \cup { [tag |-> RejectMessageCode, body |-> one] : one \in CheckedRejectMessage }
        \cup { [tag |-> SystemStatusMessageCode, body |-> one] : one \in CheckedSystemStatusMessage }
        \cup { [tag |-> NewOrderMessageCode, body |-> one] : one \in CheckedNewOrderMessage }
        \cup { [tag |-> NewQuoteMessageCode, body |-> one] : one \in CheckedNewQuoteMessage }
        \cup { [tag |-> OrderCancelReplaceRequestMessageCode, body |-> one] : one \in CheckedOrderCancelReplaceRequestMessage }
        \cup { [tag |-> OrderCancelRequestMessageCode, body |-> one] : one \in CheckedOrderCancelRequestMessage }
        \cup { [tag |-> OrderMassCancelRequestMessageCode, body |-> one] : one \in CheckedOrderMassCancelRequestMessage }
        \cup { [tag |-> ExecutionReportMessageCode, body |-> one] : one \in CheckedExecutionReportMessage }
        \cup { [tag |-> OrderCancelRejectMessageCode, body |-> one] : one \in CheckedOrderCancelRejectMessage }
        \cup { [tag |-> OrderMassCancelReportMessageCode, body |-> one] : one \in CheckedOrderMassCancelReportMessage }
        \cup { [tag |-> QuoteRequestMessageCode, body |-> one] : one \in CheckedQuoteRequestMessage }
        \cup { [tag |-> QuoteStatusReportMessageCode, body |-> one] : one \in CheckedQuoteStatusReportMessage }
        \cup { [tag |-> QuoteRequestRejectMessageCode, body |-> one] : one \in CheckedQuoteRequestRejectMessage }
        \cup { [tag |-> RfqQuoteMessageCode, body |-> one] : one \in CheckedRfqQuoteMessage }
        \cup { [tag |-> QuoteAckMessageCode, body |-> one] : one \in CheckedQuoteAckMessage }
        \cup { [tag |-> QuoteResponseMessageCode, body |-> one] : one \in CheckedQuoteResponseMessage }
        \cup { [tag |-> RfqExecutionReportMessageCode, body |-> one] : one \in CheckedRfqExecutionReportMessage }
        \cup { [tag |-> BusinessRejectMessageCode, body |-> one] : one \in CheckedBusinessRejectMessage }

(***************************************************************************)
(* Message, framed by Message Length                                       *)
(***************************************************************************)

Message ==
    [ startOfMessage : Sample(1),
      payload        : Payload ]

EncodeMessageBody(message) ==
    EncodeUIntBE(message.payload.tag, 1)
        \o EncodePayload(message.payload)

(* Message Length counts the bytes it frames, so it is written from them *)
EncodeMessage(message) ==
    LET body == EncodeMessageBody(message)
    IN  message.startOfMessage \o EncodeUIntLE(Len(body), 2) \o body

DecodeMessage(bytes) ==
    LET startOfMessage == ReadBytes(bytes, 1) IN IF ~startOfMessage.ok THEN Fail ELSE
    LET length == ReadUIntLE(startOfMessage.rest, 2) IN IF ~length.ok THEN Fail ELSE
    IF Len(length.rest) < length.value THEN Fail ELSE
    LET framed == SubSeq(length.rest, 1, length.value)
        beyond == SubSeq(length.rest, length.value + 1, Len(length.rest))
    IN
    LET messageType == ReadUIntBE(framed, 1) IN IF ~messageType.ok THEN Fail ELSE
    LET payload == DecodePayload(messageType.value, messageType.rest) IN IF ~payload.ok THEN Fail ELSE
    IF payload.rest # << >> THEN Fail ELSE
    Ok([ startOfMessage |-> startOfMessage.value,
         payload        |-> payload.value ], beyond)

ZeroMessage ==
    [ startOfMessage |-> [i \in 1 .. 1 |-> 0],
      payload        |-> ZeroPayload ]

(* Message at zero, then each field in turn at the values it is checked at *)
CheckedMessage ==
    { ZeroMessage }
        \cup { [ZeroMessage EXCEPT !.startOfMessage = one] : one \in Sample(1) }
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
    { [ZeroMessage EXCEPT !.payload = [tag |-> LogonMessageCode, body |-> ZeroLogonMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> LogonReplyMessageCode, body |-> ZeroLogonReplyMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> LogoutMessageCode, body |-> ZeroLogoutMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> HeartbeatMessageCode, body |-> [empty |-> 0]]],
      [ZeroMessage EXCEPT !.payload = [tag |-> RejectMessageCode, body |-> ZeroRejectMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> SystemStatusMessageCode, body |-> ZeroSystemStatusMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> NewOrderMessageCode, body |-> ZeroNewOrderMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> NewQuoteMessageCode, body |-> ZeroNewQuoteMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> OrderCancelReplaceRequestMessageCode, body |-> ZeroOrderCancelReplaceRequestMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> OrderCancelRequestMessageCode, body |-> ZeroOrderCancelRequestMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> OrderMassCancelRequestMessageCode, body |-> ZeroOrderMassCancelRequestMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> ExecutionReportMessageCode, body |-> ZeroExecutionReportMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> OrderCancelRejectMessageCode, body |-> ZeroOrderCancelRejectMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> OrderMassCancelReportMessageCode, body |-> ZeroOrderMassCancelReportMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> QuoteRequestMessageCode, body |-> ZeroQuoteRequestMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> QuoteStatusReportMessageCode, body |-> ZeroQuoteStatusReportMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> QuoteRequestRejectMessageCode, body |-> ZeroQuoteRequestRejectMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> RfqQuoteMessageCode, body |-> ZeroRfqQuoteMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> QuoteAckMessageCode, body |-> ZeroQuoteAckMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> QuoteResponseMessageCode, body |-> ZeroQuoteResponseMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> RfqExecutionReportMessageCode, body |-> ZeroRfqExecutionReportMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> BusinessRejectMessageCode, body |-> ZeroBusinessRejectMessage]] }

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

(* Every Logon Message decodes back to what was encoded, and leaves nothing over *)
RoundTripLogonMessage ==
    \A message \in CheckedLogonMessage :
        LET read == DecodeLogonMessage(EncodeLogonMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Logon Reply Message decodes back to what was encoded, and leaves nothing over *)
RoundTripLogonReplyMessage ==
    \A message \in CheckedLogonReplyMessage :
        LET read == DecodeLogonReplyMessage(EncodeLogonReplyMessage(message))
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

(* Every Reject Message decodes back to what was encoded, and leaves nothing over *)
RoundTripRejectMessage ==
    \A message \in CheckedRejectMessage :
        LET read == DecodeRejectMessage(EncodeRejectMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every System Status Message decodes back to what was encoded, and leaves nothing over *)
RoundTripSystemStatusMessage ==
    \A message \in CheckedSystemStatusMessage :
        LET read == DecodeSystemStatusMessage(EncodeSystemStatusMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every New Order Message decodes back to what was encoded, and leaves nothing over *)
RoundTripNewOrderMessage ==
    \A message \in CheckedNewOrderMessage :
        LET read == DecodeNewOrderMessage(EncodeNewOrderMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every New Quote Message decodes back to what was encoded, and leaves nothing over *)
RoundTripNewQuoteMessage ==
    \A message \in CheckedNewQuoteMessage :
        LET read == DecodeNewQuoteMessage(EncodeNewQuoteMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Order Cancel Replace Request Message decodes back to what was encoded, and leaves nothing over *)
RoundTripOrderCancelReplaceRequestMessage ==
    \A message \in CheckedOrderCancelReplaceRequestMessage :
        LET read == DecodeOrderCancelReplaceRequestMessage(EncodeOrderCancelReplaceRequestMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Order Cancel Request Message decodes back to what was encoded, and leaves nothing over *)
RoundTripOrderCancelRequestMessage ==
    \A message \in CheckedOrderCancelRequestMessage :
        LET read == DecodeOrderCancelRequestMessage(EncodeOrderCancelRequestMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Order Mass Cancel Request Message decodes back to what was encoded, and leaves nothing over *)
RoundTripOrderMassCancelRequestMessage ==
    \A message \in CheckedOrderMassCancelRequestMessage :
        LET read == DecodeOrderMassCancelRequestMessage(EncodeOrderMassCancelRequestMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Transact Time decodes back to what was encoded, and leaves nothing over *)
RoundTripTransactTime ==
    \A message \in CheckedTransactTime :
        LET read == DecodeTransactTime(EncodeTransactTime(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Execution Report Message decodes back to what was encoded, and leaves nothing over *)
RoundTripExecutionReportMessage ==
    \A message \in CheckedExecutionReportMessage :
        LET read == DecodeExecutionReportMessage(EncodeExecutionReportMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Transact Time decodes back to what was encoded, and leaves nothing over *)
RoundTripTransactTime2 ==
    \A message \in CheckedTransactTime2 :
        LET read == DecodeTransactTime2(EncodeTransactTime2(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Order Cancel Reject Message decodes back to what was encoded, and leaves nothing over *)
RoundTripOrderCancelRejectMessage ==
    \A message \in CheckedOrderCancelRejectMessage :
        LET read == DecodeOrderCancelRejectMessage(EncodeOrderCancelRejectMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Transact Time decodes back to what was encoded, and leaves nothing over *)
RoundTripTransactTime3 ==
    \A message \in CheckedTransactTime3 :
        LET read == DecodeTransactTime3(EncodeTransactTime3(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Order Mass Cancel Report Message decodes back to what was encoded, and leaves nothing over *)
RoundTripOrderMassCancelReportMessage ==
    \A message \in CheckedOrderMassCancelReportMessage :
        LET read == DecodeOrderMassCancelReportMessage(EncodeOrderMassCancelReportMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Quote Request Message decodes back to what was encoded, and leaves nothing over *)
RoundTripQuoteRequestMessage ==
    \A message \in CheckedQuoteRequestMessage :
        LET read == DecodeQuoteRequestMessage(EncodeQuoteRequestMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Quote Status Report Message decodes back to what was encoded, and leaves nothing over *)
RoundTripQuoteStatusReportMessage ==
    \A message \in CheckedQuoteStatusReportMessage :
        LET read == DecodeQuoteStatusReportMessage(EncodeQuoteStatusReportMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Quote Request Reject Message decodes back to what was encoded, and leaves nothing over *)
RoundTripQuoteRequestRejectMessage ==
    \A message \in CheckedQuoteRequestRejectMessage :
        LET read == DecodeQuoteRequestRejectMessage(EncodeQuoteRequestRejectMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Rfq Quote Message decodes back to what was encoded, and leaves nothing over *)
RoundTripRfqQuoteMessage ==
    \A message \in CheckedRfqQuoteMessage :
        LET read == DecodeRfqQuoteMessage(EncodeRfqQuoteMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Quote Ack Message decodes back to what was encoded, and leaves nothing over *)
RoundTripQuoteAckMessage ==
    \A message \in CheckedQuoteAckMessage :
        LET read == DecodeQuoteAckMessage(EncodeQuoteAckMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Quote Response Message decodes back to what was encoded, and leaves nothing over *)
RoundTripQuoteResponseMessage ==
    \A message \in CheckedQuoteResponseMessage :
        LET read == DecodeQuoteResponseMessage(EncodeQuoteResponseMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Transact Time decodes back to what was encoded, and leaves nothing over *)
RoundTripTransactTime4 ==
    \A message \in CheckedTransactTime4 :
        LET read == DecodeTransactTime4(EncodeTransactTime4(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Rfq Execution Report Message decodes back to what was encoded, and leaves nothing over *)
RoundTripRfqExecutionReportMessage ==
    \A message \in CheckedRfqExecutionReportMessage :
        LET read == DecodeRfqExecutionReportMessage(EncodeRfqExecutionReportMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Transact Time decodes back to what was encoded, and leaves nothing over *)
RoundTripTransactTime5 ==
    \A message \in CheckedTransactTime5 :
        LET read == DecodeTransactTime5(EncodeTransactTime5(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Business Reject Message decodes back to what was encoded, and leaves nothing over *)
RoundTripBusinessRejectMessage ==
    \A message \in CheckedBusinessRejectMessage :
        LET read == DecodeBusinessRejectMessage(EncodeBusinessRejectMessage(message))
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

(* A Payload is selected by the Message Type it is written under *)
SelectsPayload ==
    \A message \in CheckedPayload :
        LET sent == EncodePayload(message)
            read == DecodePayload(message.tag, sent)
        IN  read.ok /\ read.value.tag = message.tag

(* Message Length is written from the bytes it frames *)
FramesMessage ==
    \A message \in CheckedMessage :
        LET bytes == EncodeMessage(message)
        IN  DecodeUIntLE(SubSeq(bytes, 2, 3)) = Len(bytes) - 3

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

(* Logon Message laid out: what each field holds, and the bytes the model sends it as *)
LaidLogonMessage ==
    << [ value |-> [ userName       |-> Placed(1, 25),
                     password       |-> Placed(26, 25),
                     newPassword    |-> Placed(51, 25),
                     messageVersion |-> Placed(76, 1) ],
         sent  |-> Placed(1, 76) ] >>

(* Logon Message writes every byte where the model places it, and reads it from there *)
LayoutLogonMessage ==
    \A at \in DOMAIN LaidLogonMessage :
        LET laid == LaidLogonMessage[at]
            read == DecodeLogonMessage(laid.sent)
        IN  /\ EncodeLogonMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Logon Reply Message laid out: what each field holds, and the bytes the model sends it as *)
LaidLogonReplyMessage ==
    << [ value |-> [ rejectCode             |-> Placed(1, 4),
                     passwordExpiryDayCount |-> Placed(5, 30) ],
         sent  |-> Placed(1, 34) ] >>

(* Logon Reply Message writes every byte where the model places it, and reads it from there *)
LayoutLogonReplyMessage ==
    \A at \in DOMAIN LaidLogonReplyMessage :
        LET laid == LaidLogonReplyMessage[at]
            read == DecodeLogonReplyMessage(laid.sent)
        IN  /\ EncodeLogonReplyMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Logout Message laid out: what each field holds, and the bytes the model sends it as *)
LaidLogoutMessage ==
    << [ value |-> [ reason |-> Placed(1, 20) ],
         sent  |-> Placed(1, 20) ] >>

(* Logout Message writes every byte where the model places it, and reads it from there *)
LayoutLogoutMessage ==
    \A at \in DOMAIN LaidLogoutMessage :
        LET laid == LaidLogoutMessage[at]
            read == DecodeLogoutMessage(laid.sent)
        IN  /\ EncodeLogoutMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Reject Message laid out: what each field holds, and the bytes the model sends it as *)
LaidRejectMessage ==
    << [ value |-> [ rejectCode          |-> Placed(1, 4),
                     rejectReason        |-> Placed(5, 30),
                     rejectedMessageType |-> Placed(35, 1),
                     clientOrderId       |-> Placed(36, 20) ],
         sent  |-> Placed(1, 55) ] >>

(* Reject Message writes every byte where the model places it, and reads it from there *)
LayoutRejectMessage ==
    \A at \in DOMAIN LaidRejectMessage :
        LET laid == LaidRejectMessage[at]
            read == DecodeRejectMessage(laid.sent)
        IN  /\ EncodeRejectMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* System Status Message laid out: what each field holds, and the bytes the model sends it as *)
LaidSystemStatusMessage ==
    << [ value |-> [ appId     |-> Placed(1, 1),
                     appStatus |-> Placed(2, 1) ],
         sent  |-> Placed(1, 2) ] >>

(* System Status Message writes every byte where the model places it, and reads it from there *)
LayoutSystemStatusMessage ==
    \A at \in DOMAIN LaidSystemStatusMessage :
        LET laid == LaidSystemStatusMessage[at]
            read == DecodeSystemStatusMessage(laid.sent)
        IN  /\ EncodeSystemStatusMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* New Order Message laid out: what each field holds, and the bytes the model sends it as *)
LaidNewOrderMessage ==
    << [ value |-> [ clientOrderId           |-> Placed(1, 20),
                     traderId                |-> Placed(21, 11),
                     account                 |-> Placed(32, 10),
                     clearingAccount         |-> Placed(42, 1),
                     instrumentId            |-> Placed(43, 4),
                     miFidFlags              |-> Placed(47, 1),
                     partyRoleQualifiers     |-> Placed(48, 1),
                     orderType               |-> Placed(49, 1),
                     tif                     |-> Placed(50, 1),
                     expireDateTime          |-> Placed(51, 4),
                     side                    |-> Placed(55, 1),
                     orderQty                |-> Placed(56, 4),
                     displayQty              |-> Placed(60, 4),
                     limitPrice              |-> Placed(64, 8),
                     capacity                |-> Placed(72, 1),
                     autoCancel              |-> Placed(73, 1),
                     newOrderOrderSubType    |-> Placed(74, 1),
                     anonymity               |-> Placed(75, 1),
                     stopPrice               |-> Placed(76, 8),
                     passiveOnlyOrder        |-> Placed(84, 1),
                     clientId                |-> Placed(85, 4),
                     investmentDecisionMaker |-> Placed(89, 4),
                     groupId                 |-> Placed(93, 1),
                     minimumQuantity         |-> Placed(94, 4),
                     executingTrader         |-> Placed(98, 4),
                     offset                  |-> Placed(102, 4),
                     newOrderPeggedExecInst  |-> Placed(106, 1),
                     ownerType               |-> Placed(107, 1),
                     reserved14              |-> Placed(108, 14) ],
         sent  |-> Placed(1, 121) ] >>

(* New Order Message writes every byte where the model places it, and reads it from there *)
LayoutNewOrderMessage ==
    \A at \in DOMAIN LaidNewOrderMessage :
        LET laid == LaidNewOrderMessage[at]
            read == DecodeNewOrderMessage(laid.sent)
        IN  /\ EncodeNewOrderMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* New Quote Message laid out: what each field holds, and the bytes the model sends it as *)
LaidNewQuoteMessage ==
    << [ value |-> [ clientOrderId           |-> Placed(1, 20),
                     traderId                |-> Placed(21, 11),
                     clearingAccount         |-> Placed(32, 1),
                     instrumentId            |-> Placed(33, 4),
                     bidPrice                |-> Placed(37, 8),
                     bidSize                 |-> Placed(45, 4),
                     askPrice                |-> Placed(49, 8),
                     askSize                 |-> Placed(57, 4),
                     capacity                |-> Placed(61, 1),
                     autoCancel              |-> Placed(62, 1),
                     clientId                |-> Placed(63, 4),
                     investmentDecisionMaker |-> Placed(67, 4),
                     executingTrader         |-> Placed(71, 4),
                     miFidFlags              |-> Placed(75, 1),
                     partyRoleQualifiers     |-> Placed(76, 1),
                     newQuotePeggedExecInst  |-> Placed(77, 1) ],
         sent  |-> Placed(1, 77) ] >>

(* New Quote Message writes every byte where the model places it, and reads it from there *)
LayoutNewQuoteMessage ==
    \A at \in DOMAIN LaidNewQuoteMessage :
        LET laid == LaidNewQuoteMessage[at]
            read == DecodeNewQuoteMessage(laid.sent)
        IN  /\ EncodeNewQuoteMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Order Cancel Replace Request Message laid out: what each field holds, and the bytes the model sends it as *)
LaidOrderCancelReplaceRequestMessage ==
    << [ value |-> [ clientOrderId         |-> Placed(1, 20),
                     originalClientOrderId |-> Placed(21, 20),
                     orderId               |-> Placed(41, 12),
                     instrumentId          |-> Placed(53, 4),
                     groupId               |-> Placed(57, 1),
                     reserved1             |-> Placed(58, 1),
                     expireDateTime        |-> Placed(59, 4),
                     orderQty              |-> Placed(63, 4),
                     displayQty            |-> Placed(67, 4),
                     limitPrice            |-> Placed(71, 8),
                     account               |-> Placed(79, 10),
                     secondReserved1       |-> Placed(89, 1),
                     side                  |-> Placed(90, 1),
                     stopPrice             |-> Placed(91, 8),
                     passiveOnlyOrder      |-> Placed(99, 1),
                     offset                |-> Placed(100, 4),
                     reserved5             |-> Placed(104, 5),
                     minimumQuantity       |-> Placed(109, 4) ],
         sent  |-> Placed(1, 112) ] >>

(* Order Cancel Replace Request Message writes every byte where the model places it, and reads it from there *)
LayoutOrderCancelReplaceRequestMessage ==
    \A at \in DOMAIN LaidOrderCancelReplaceRequestMessage :
        LET laid == LaidOrderCancelReplaceRequestMessage[at]
            read == DecodeOrderCancelReplaceRequestMessage(laid.sent)
        IN  /\ EncodeOrderCancelReplaceRequestMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Order Cancel Request Message laid out: what each field holds, and the bytes the model sends it as *)
LaidOrderCancelRequestMessage ==
    << [ value |-> [ clientOrderId         |-> Placed(1, 20),
                     originalClientOrderId |-> Placed(21, 20),
                     orderId               |-> Placed(41, 12),
                     instrumentId          |-> Placed(53, 4),
                     reserved1             |-> Placed(57, 1),
                     secondReserved1       |-> Placed(58, 1),
                     side                  |-> Placed(59, 1),
                     rfqId                 |-> Placed(60, 10) ],
         sent  |-> Placed(1, 69) ] >>

(* Order Cancel Request Message writes every byte where the model places it, and reads it from there *)
LayoutOrderCancelRequestMessage ==
    \A at \in DOMAIN LaidOrderCancelRequestMessage :
        LET laid == LaidOrderCancelRequestMessage[at]
            read == DecodeOrderCancelRequestMessage(laid.sent)
        IN  /\ EncodeOrderCancelRequestMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Order Mass Cancel Request Message laid out: what each field holds, and the bytes the model sends it as *)
LaidOrderMassCancelRequestMessage ==
    << [ value |-> [ clientOrderId                      |-> Placed(1, 20),
                     massCancelRequestType              |-> Placed(21, 1),
                     instrumentId                       |-> Placed(22, 4),
                     reserved1                          |-> Placed(26, 1),
                     groupId                            |-> Placed(27, 1),
                     segment                            |-> Placed(28, 4),
                     orderMassCancelRequestOrderSubType |-> Placed(32, 1),
                     reserved10                         |-> Placed(33, 10) ],
         sent  |-> Placed(1, 42) ] >>

(* Order Mass Cancel Request Message writes every byte where the model places it, and reads it from there *)
LayoutOrderMassCancelRequestMessage ==
    \A at \in DOMAIN LaidOrderMassCancelRequestMessage :
        LET laid == LaidOrderMassCancelRequestMessage[at]
            read == DecodeOrderMassCancelRequestMessage(laid.sent)
        IN  /\ EncodeOrderMassCancelRequestMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Transact Time laid out: what each field holds, and the bytes the model sends it as *)
LaidTransactTime ==
    << [ value |-> [ seconds     |-> Placed(1, 4),
                     nanoseconds |-> Placed(5, 4) ],
         sent  |-> Placed(1, 8) ] >>

(* Transact Time writes every byte where the model places it, and reads it from there *)
LayoutTransactTime ==
    \A at \in DOMAIN LaidTransactTime :
        LET laid == LaidTransactTime[at]
            read == DecodeTransactTime(laid.sent)
        IN  /\ EncodeTransactTime(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Execution Report Message laid out: what each field holds, and the bytes the model sends it as *)
LaidExecutionReportMessage ==
    << [ value |-> [ appId                         |-> Placed(1, 1),
                     sequenceNo                    |-> Placed(2, 4),
                     executionId                   |-> Placed(6, 12),
                     clientOrderId                 |-> Placed(18, 20),
                     orderId                       |-> Placed(38, 12),
                     execType                      |-> Placed(50, 1),
                     executionReportRefId          |-> Placed(51, 12),
                     executionReportOrderStatus    |-> Placed(63, 1),
                     orderRejectCode               |-> Placed(64, 4),
                     executedPrice                 |-> Placed(68, 8),
                     executedQty                   |-> Placed(76, 4),
                     leavesQty                     |-> Placed(80, 4),
                     waiverFlagsPostTradeFlags     |-> Placed(84, 1),
                     displayQty                    |-> Placed(85, 4),
                     instrumentId                  |-> Placed(89, 4),
                     restatementReason             |-> Placed(93, 1),
                     executionReportPeggedExecInst |-> Placed(94, 1),
                     side                          |-> Placed(95, 1),
                     ownerType                     |-> Placed(96, 1),
                     reserved7                     |-> Placed(97, 7),
                     counterparty                  |-> Placed(104, 11),
                     tradeLiquidityIndicator       |-> Placed(115, 1),
                     tradeMatchId                  |-> Placed(116, 8),
                     transactTime                  |-> LaidTransactTime[1].value,
                     lastMarket                    |-> Placed(132, 1),
                     typeOfTrade                   |-> Placed(133, 1),
                     capacity                      |-> Placed(134, 1),
                     reserved1                     |-> Placed(135, 1),
                     publicOrderId                 |-> Placed(136, 12),
                     minimumQuantity               |-> Placed(148, 4) ],
         sent  |-> Placed(1, 123) \o LaidTransactTime[1].sent \o Placed(132, 20) ] >>

(* Execution Report Message writes every byte where the model places it, and reads it from there *)
LayoutExecutionReportMessage ==
    \A at \in DOMAIN LaidExecutionReportMessage :
        LET laid == LaidExecutionReportMessage[at]
            read == DecodeExecutionReportMessage(laid.sent)
        IN  /\ EncodeExecutionReportMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Transact Time laid out: what each field holds, and the bytes the model sends it as *)
LaidTransactTime2 ==
    << [ value |-> [ seconds     |-> Placed(1, 4),
                     nanoseconds |-> Placed(5, 4) ],
         sent  |-> Placed(1, 8) ] >>

(* Transact Time writes every byte where the model places it, and reads it from there *)
LayoutTransactTime2 ==
    \A at \in DOMAIN LaidTransactTime2 :
        LET laid == LaidTransactTime2[at]
            read == DecodeTransactTime2(laid.sent)
        IN  /\ EncodeTransactTime2(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Order Cancel Reject Message laid out: what each field holds, and the bytes the model sends it as *)
LaidOrderCancelRejectMessage ==
    << [ value |-> [ appId              |-> Placed(1, 1),
                     sequenceNo         |-> Placed(2, 4),
                     clientOrderId      |-> Placed(6, 20),
                     orderId            |-> Placed(26, 12),
                     cancelRejectReason |-> Placed(38, 4),
                     transactTime       |-> LaidTransactTime2[1].value,
                     rfqId              |-> Placed(50, 10) ],
         sent  |-> Placed(1, 41) \o LaidTransactTime2[1].sent \o Placed(50, 10) ] >>

(* Order Cancel Reject Message writes every byte where the model places it, and reads it from there *)
LayoutOrderCancelRejectMessage ==
    \A at \in DOMAIN LaidOrderCancelRejectMessage :
        LET laid == LaidOrderCancelRejectMessage[at]
            read == DecodeOrderCancelRejectMessage(laid.sent)
        IN  /\ EncodeOrderCancelRejectMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Transact Time laid out: what each field holds, and the bytes the model sends it as *)
LaidTransactTime3 ==
    << [ value |-> [ seconds     |-> Placed(1, 4),
                     nanoseconds |-> Placed(5, 4) ],
         sent  |-> Placed(1, 8) ] >>

(* Transact Time writes every byte where the model places it, and reads it from there *)
LayoutTransactTime3 ==
    \A at \in DOMAIN LaidTransactTime3 :
        LET laid == LaidTransactTime3[at]
            read == DecodeTransactTime3(laid.sent)
        IN  /\ EncodeTransactTime3(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Order Mass Cancel Report Message laid out: what each field holds, and the bytes the model sends it as *)
LaidOrderMassCancelReportMessage ==
    << [ value |-> [ appId                  |-> Placed(1, 1),
                     sequenceNo             |-> Placed(2, 4),
                     clientOrderId          |-> Placed(6, 20),
                     massCancelResponse     |-> Placed(26, 1),
                     massCancelRejectReason |-> Placed(27, 4),
                     reserved4              |-> Placed(31, 4),
                     transactTime           |-> LaidTransactTime3[1].value,
                     reserved10             |-> Placed(43, 10) ],
         sent  |-> Placed(1, 34) \o LaidTransactTime3[1].sent \o Placed(43, 10) ] >>

(* Order Mass Cancel Report Message writes every byte where the model places it, and reads it from there *)
LayoutOrderMassCancelReportMessage ==
    \A at \in DOMAIN LaidOrderMassCancelReportMessage :
        LET laid == LaidOrderMassCancelReportMessage[at]
            read == DecodeOrderMassCancelReportMessage(laid.sent)
        IN  /\ EncodeOrderMassCancelReportMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Quote Request Message laid out: what each field holds, and the bytes the model sends it as *)
LaidQuoteRequestMessage ==
    << [ value |-> [ partitionId             |-> Placed(1, 1),
                     sequenceNumber          |-> Placed(2, 4),
                     quoteReqId              |-> Placed(6, 10),
                     orderBook               |-> Placed(16, 1),
                     privateQuote            |-> Placed(17, 1),
                     instrumentId            |-> Placed(18, 4),
                     side                    |-> Placed(22, 1),
                     orderQuantity           |-> Placed(23, 4),
                     expireTime              |-> Placed(27, 4),
                     marketMakers            |-> Placed(31, 60),
                     contraTrader            |-> Placed(91, 11),
                     contraFirm              |-> Placed(102, 11),
                     rfqId                   |-> Placed(113, 10),
                     clientId                |-> Placed(123, 4),
                     investmentDecisionMaker |-> Placed(127, 4),
                     executingTrader         |-> Placed(131, 4),
                     miFidFlags              |-> Placed(135, 1),
                     partyRoleQualifiers     |-> Placed(136, 1),
                     quoteRequestType        |-> Placed(137, 1),
                     price                   |-> Placed(138, 8),
                     rfqExecutionDelay       |-> Placed(146, 1),
                     rfqMinQuotes            |-> Placed(147, 1),
                     accountType             |-> Placed(148, 1),
                     orderCapacity           |-> Placed(149, 1),
                     rfqDiscloseSide         |-> Placed(150, 1),
                     expireTimeMilliseconds  |-> Placed(151, 4),
                     autoRfqExecStrategy     |-> Placed(155, 1),
                     numOfCompetitors        |-> Placed(156, 1),
                     marketMakerRank         |-> Placed(157, 1),
                     reserved23              |-> Placed(158, 23) ],
         sent  |-> Placed(1, 180) ] >>

(* Quote Request Message writes every byte where the model places it, and reads it from there *)
LayoutQuoteRequestMessage ==
    \A at \in DOMAIN LaidQuoteRequestMessage :
        LET laid == LaidQuoteRequestMessage[at]
            read == DecodeQuoteRequestMessage(laid.sent)
        IN  /\ EncodeQuoteRequestMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Quote Status Report Message laid out: what each field holds, and the bytes the model sends it as *)
LaidQuoteStatusReportMessage ==
    << [ value |-> [ partitionId            |-> Placed(1, 1),
                     sequenceNumber         |-> Placed(2, 4),
                     quoteMsgId             |-> Placed(6, 20),
                     quoteReqId             |-> Placed(26, 10),
                     quoteStatus            |-> Placed(36, 1),
                     rejectCode             |-> Placed(37, 4),
                     orderBook              |-> Placed(41, 1),
                     marketMakers           |-> Placed(42, 60),
                     rfqId                  |-> Placed(102, 10),
                     expireTime             |-> Placed(112, 4),
                     bidId                  |-> Placed(116, 12),
                     offerId                |-> Placed(128, 12),
                     expireTimeMilliseconds |-> Placed(140, 4) ],
         sent  |-> Placed(1, 143) ] >>

(* Quote Status Report Message writes every byte where the model places it, and reads it from there *)
LayoutQuoteStatusReportMessage ==
    \A at \in DOMAIN LaidQuoteStatusReportMessage :
        LET laid == LaidQuoteStatusReportMessage[at]
            read == DecodeQuoteStatusReportMessage(laid.sent)
        IN  /\ EncodeQuoteStatusReportMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Quote Request Reject Message laid out: what each field holds, and the bytes the model sends it as *)
LaidQuoteRequestRejectMessage ==
    << [ value |-> [ partitionId    |-> Placed(1, 1),
                     sequenceNumber |-> Placed(2, 4),
                     quoteReqId     |-> Placed(6, 10),
                     rejectCode     |-> Placed(16, 4),
                     orderBook      |-> Placed(20, 1),
                     instrumentId   |-> Placed(21, 4),
                     side           |-> Placed(25, 1),
                     orderQuantity  |-> Placed(26, 4),
                     marketMakers   |-> Placed(30, 60),
                     contraTrader   |-> Placed(90, 11),
                     rfqId          |-> Placed(101, 10) ],
         sent  |-> Placed(1, 110) ] >>

(* Quote Request Reject Message writes every byte where the model places it, and reads it from there *)
LayoutQuoteRequestRejectMessage ==
    \A at \in DOMAIN LaidQuoteRequestRejectMessage :
        LET laid == LaidQuoteRequestRejectMessage[at]
            read == DecodeQuoteRequestRejectMessage(laid.sent)
        IN  /\ EncodeQuoteRequestRejectMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Rfq Quote Message laid out: what each field holds, and the bytes the model sends it as *)
LaidRfqQuoteMessage ==
    << [ value |-> [ partitionId             |-> Placed(1, 1),
                     sequenceNumber          |-> Placed(2, 4),
                     quoteMsgId              |-> Placed(6, 20),
                     rfqId                   |-> Placed(26, 10),
                     instrumentId            |-> Placed(36, 4),
                     bidPrice                |-> Placed(40, 8),
                     bidQuantity             |-> Placed(48, 4),
                     offerPrice              |-> Placed(52, 8),
                     offerQuantity           |-> Placed(60, 4),
                     autoCancel              |-> Placed(64, 1),
                     marketMaker             |-> Placed(65, 11),
                     marketMakerFirm         |-> Placed(76, 11),
                     bidId                   |-> Placed(87, 12),
                     offerId                 |-> Placed(99, 12),
                     capacity                |-> Placed(111, 1),
                     clearingAccount         |-> Placed(112, 1),
                     clientId                |-> Placed(113, 4),
                     investmentDecisionMaker |-> Placed(117, 4),
                     executingTrader         |-> Placed(121, 4),
                     miFidFlags              |-> Placed(125, 1),
                     partyRoleQualifiers     |-> Placed(126, 1),
                     reserved16              |-> Placed(127, 16) ],
         sent  |-> Placed(1, 142) ] >>

(* Rfq Quote Message writes every byte where the model places it, and reads it from there *)
LayoutRfqQuoteMessage ==
    \A at \in DOMAIN LaidRfqQuoteMessage :
        LET laid == LaidRfqQuoteMessage[at]
            read == DecodeRfqQuoteMessage(laid.sent)
        IN  /\ EncodeRfqQuoteMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Quote Ack Message laid out: what each field holds, and the bytes the model sends it as *)
LaidQuoteAckMessage ==
    << [ value |-> [ partitionId    |-> Placed(1, 1),
                     sequenceNumber |-> Placed(2, 4),
                     quoteMsgId     |-> Placed(6, 20),
                     rfqId          |-> Placed(26, 10),
                     bidId          |-> Placed(36, 12),
                     offerId        |-> Placed(48, 12),
                     quoteAckStatus |-> Placed(60, 1),
                     rejectCode     |-> Placed(61, 4),
                     orderBook      |-> Placed(65, 1) ],
         sent  |-> Placed(1, 65) ] >>

(* Quote Ack Message writes every byte where the model places it, and reads it from there *)
LayoutQuoteAckMessage ==
    \A at \in DOMAIN LaidQuoteAckMessage :
        LET laid == LaidQuoteAckMessage[at]
            read == DecodeQuoteAckMessage(laid.sent)
        IN  /\ EncodeQuoteAckMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Quote Response Message laid out: what each field holds, and the bytes the model sends it as *)
LaidQuoteResponseMessage ==
    << [ value |-> [ partitionId     |-> Placed(1, 1),
                     sequenceNumber  |-> Placed(2, 4),
                     quoteMsgId      |-> Placed(6, 20),
                     rfqId           |-> Placed(26, 10),
                     quoteRespType   |-> Placed(36, 1),
                     instrumentId    |-> Placed(37, 4),
                     side            |-> Placed(41, 1),
                     orderQuantity   |-> Placed(42, 4),
                     limitPrice      |-> Placed(46, 8),
                     orderBook       |-> Placed(54, 1),
                     bidId           |-> Placed(55, 12),
                     offerId         |-> Placed(67, 12),
                     capacity        |-> Placed(79, 1),
                     clearingAccount |-> Placed(80, 1),
                     reserved8       |-> Placed(81, 8) ],
         sent  |-> Placed(1, 88) ] >>

(* Quote Response Message writes every byte where the model places it, and reads it from there *)
LayoutQuoteResponseMessage ==
    \A at \in DOMAIN LaidQuoteResponseMessage :
        LET laid == LaidQuoteResponseMessage[at]
            read == DecodeQuoteResponseMessage(laid.sent)
        IN  /\ EncodeQuoteResponseMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Transact Time laid out: what each field holds, and the bytes the model sends it as *)
LaidTransactTime4 ==
    << [ value |-> [ seconds     |-> Placed(1, 4),
                     nanoseconds |-> Placed(5, 4) ],
         sent  |-> Placed(1, 8) ] >>

(* Transact Time writes every byte where the model places it, and reads it from there *)
LayoutTransactTime4 ==
    \A at \in DOMAIN LaidTransactTime4 :
        LET laid == LaidTransactTime4[at]
            read == DecodeTransactTime4(laid.sent)
        IN  /\ EncodeTransactTime4(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Rfq Execution Report Message laid out: what each field holds, and the bytes the model sends it as *)
LaidRfqExecutionReportMessage ==
    << [ value |-> [ partitionId                   |-> Placed(1, 1),
                     sequenceNumber                |-> Placed(2, 4),
                     executionId                   |-> Placed(6, 12),
                     rfqId                         |-> Placed(18, 10),
                     orderId                       |-> Placed(28, 12),
                     executionType                 |-> Placed(40, 1),
                     tradeMatchId                  |-> Placed(41, 8),
                     side                          |-> Placed(49, 1),
                     executedQuantity              |-> Placed(50, 4),
                     executedPrice                 |-> Placed(54, 8),
                     transactTime                  |-> LaidTransactTime4[1].value,
                     reserved8                     |-> Placed(70, 8),
                     secondReserved8               |-> Placed(78, 8),
                     rfqExecutionReportOrderStatus |-> Placed(86, 1),
                     leavesQuantity                |-> Placed(87, 4),
                     instrumentId                  |-> Placed(91, 4),
                     thirdReserved8                |-> Placed(95, 8),
                     fourthReserved8               |-> Placed(103, 8),
                     contraFirm                    |-> Placed(111, 11),
                     capacity                      |-> Placed(122, 1),
                     clearingAccount               |-> Placed(123, 1),
                     waiverFlags                   |-> Placed(124, 1),
                     executionReportRefId          |-> Placed(125, 12),
                     contraOrderBook               |-> Placed(137, 1),
                     avgPx                         |-> Placed(138, 8),
                     lastMarket                    |-> Placed(146, 1),
                     reserved7                     |-> Placed(147, 7) ],
         sent  |-> Placed(1, 61) \o LaidTransactTime4[1].sent \o Placed(70, 84) ] >>

(* Rfq Execution Report Message writes every byte where the model places it, and reads it from there *)
LayoutRfqExecutionReportMessage ==
    \A at \in DOMAIN LaidRfqExecutionReportMessage :
        LET laid == LaidRfqExecutionReportMessage[at]
            read == DecodeRfqExecutionReportMessage(laid.sent)
        IN  /\ EncodeRfqExecutionReportMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Transact Time laid out: what each field holds, and the bytes the model sends it as *)
LaidTransactTime5 ==
    << [ value |-> [ seconds     |-> Placed(1, 4),
                     nanoseconds |-> Placed(5, 4) ],
         sent  |-> Placed(1, 8) ] >>

(* Transact Time writes every byte where the model places it, and reads it from there *)
LayoutTransactTime5 ==
    \A at \in DOMAIN LaidTransactTime5 :
        LET laid == LaidTransactTime5[at]
            read == DecodeTransactTime5(laid.sent)
        IN  /\ EncodeTransactTime5(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Business Reject Message laid out: what each field holds, and the bytes the model sends it as *)
LaidBusinessRejectMessage ==
    << [ value |-> [ appId         |-> Placed(1, 1),
                     sequenceNo    |-> Placed(2, 4),
                     rejectCode    |-> Placed(6, 4),
                     clientOrderId |-> Placed(10, 20),
                     orderId       |-> Placed(30, 12),
                     transactTime  |-> LaidTransactTime5[1].value,
                     reserved10    |-> Placed(50, 10) ],
         sent  |-> Placed(1, 41) \o LaidTransactTime5[1].sent \o Placed(50, 10) ] >>

(* Business Reject Message writes every byte where the model places it, and reads it from there *)
LayoutBusinessRejectMessage ==
    \A at \in DOMAIN LaidBusinessRejectMessage :
        LET laid == LaidBusinessRejectMessage[at]
            read == DecodeBusinessRejectMessage(laid.sent)
        IN  /\ EncodeBusinessRejectMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Message laid out: what each field holds, and the bytes the model sends it as *)
LaidMessage ==
    LET first ==
            [ startOfMessage |-> Placed(1, 1),
              payload        |-> [tag |-> LogonMessageCode, body |-> LaidLogonMessage[1].value] ]
    IN
    << [ value |-> first,
         sent  |-> Placed(1, 1) \o <<77, 0, 65>> \o LaidLogonMessage[1].sent ],
       [ value |-> [first EXCEPT !.payload = [tag |-> LogonReplyMessageCode, body |-> LaidLogonReplyMessage[1].value]],
         sent  |-> Placed(1, 1) \o <<35, 0, 66>> \o LaidLogonReplyMessage[1].sent ],
       [ value |-> [first EXCEPT !.payload = [tag |-> LogoutMessageCode, body |-> LaidLogoutMessage[1].value]],
         sent  |-> Placed(1, 1) \o <<21, 0, 53>> \o LaidLogoutMessage[1].sent ],
       [ value |-> [first EXCEPT !.payload = [tag |-> HeartbeatMessageCode, body |-> [empty |-> 0]]],
         sent  |-> Placed(1, 1) \o <<1, 0, 48>> ],
       [ value |-> [first EXCEPT !.payload = [tag |-> RejectMessageCode, body |-> LaidRejectMessage[1].value]],
         sent  |-> Placed(1, 1) \o <<56, 0, 51>> \o LaidRejectMessage[1].sent ],
       [ value |-> [first EXCEPT !.payload = [tag |-> SystemStatusMessageCode, body |-> LaidSystemStatusMessage[1].value]],
         sent  |-> Placed(1, 1) \o <<3, 0, 110>> \o LaidSystemStatusMessage[1].sent ],
       [ value |-> [first EXCEPT !.payload = [tag |-> NewOrderMessageCode, body |-> LaidNewOrderMessage[1].value]],
         sent  |-> Placed(1, 1) \o <<122, 0, 68>> \o LaidNewOrderMessage[1].sent ],
       [ value |-> [first EXCEPT !.payload = [tag |-> NewQuoteMessageCode, body |-> LaidNewQuoteMessage[1].value]],
         sent  |-> Placed(1, 1) \o <<78, 0, 83>> \o LaidNewQuoteMessage[1].sent ],
       [ value |-> [first EXCEPT !.payload = [tag |-> OrderCancelReplaceRequestMessageCode, body |-> LaidOrderCancelReplaceRequestMessage[1].value]],
         sent  |-> Placed(1, 1) \o <<113, 0, 71>> \o LaidOrderCancelReplaceRequestMessage[1].sent ],
       [ value |-> [first EXCEPT !.payload = [tag |-> OrderCancelRequestMessageCode, body |-> LaidOrderCancelRequestMessage[1].value]],
         sent  |-> Placed(1, 1) \o <<70, 0, 70>> \o LaidOrderCancelRequestMessage[1].sent ],
       [ value |-> [first EXCEPT !.payload = [tag |-> OrderMassCancelRequestMessageCode, body |-> LaidOrderMassCancelRequestMessage[1].value]],
         sent  |-> Placed(1, 1) \o <<43, 0, 113>> \o LaidOrderMassCancelRequestMessage[1].sent ],
       [ value |-> [first EXCEPT !.payload = [tag |-> ExecutionReportMessageCode, body |-> LaidExecutionReportMessage[1].value]],
         sent  |-> Placed(1, 1) \o <<152, 0, 56>> \o LaidExecutionReportMessage[1].sent ],
       [ value |-> [first EXCEPT !.payload = [tag |-> OrderCancelRejectMessageCode, body |-> LaidOrderCancelRejectMessage[1].value]],
         sent  |-> Placed(1, 1) \o <<60, 0, 57>> \o LaidOrderCancelRejectMessage[1].sent ],
       [ value |-> [first EXCEPT !.payload = [tag |-> OrderMassCancelReportMessageCode, body |-> LaidOrderMassCancelReportMessage[1].value]],
         sent  |-> Placed(1, 1) \o <<53, 0, 114>> \o LaidOrderMassCancelReportMessage[1].sent ],
       [ value |-> [first EXCEPT !.payload = [tag |-> QuoteRequestMessageCode, body |-> LaidQuoteRequestMessage[1].value]],
         sent  |-> Placed(1, 1) \o <<181, 0, 97>> \o LaidQuoteRequestMessage[1].sent ],
       [ value |-> [first EXCEPT !.payload = [tag |-> QuoteStatusReportMessageCode, body |-> LaidQuoteStatusReportMessage[1].value]],
         sent  |-> Placed(1, 1) \o <<144, 0, 99>> \o LaidQuoteStatusReportMessage[1].sent ],
       [ value |-> [first EXCEPT !.payload = [tag |-> QuoteRequestRejectMessageCode, body |-> LaidQuoteRequestRejectMessage[1].value]],
         sent  |-> Placed(1, 1) \o <<111, 0, 98>> \o LaidQuoteRequestRejectMessage[1].sent ],
       [ value |-> [first EXCEPT !.payload = [tag |-> RfqQuoteMessageCode, body |-> LaidRfqQuoteMessage[1].value]],
         sent  |-> Placed(1, 1) \o <<143, 0, 100>> \o LaidRfqQuoteMessage[1].sent ],
       [ value |-> [first EXCEPT !.payload = [tag |-> QuoteAckMessageCode, body |-> LaidQuoteAckMessage[1].value]],
         sent  |-> Placed(1, 1) \o <<66, 0, 101>> \o LaidQuoteAckMessage[1].sent ],
       [ value |-> [first EXCEPT !.payload = [tag |-> QuoteResponseMessageCode, body |-> LaidQuoteResponseMessage[1].value]],
         sent  |-> Placed(1, 1) \o <<89, 0, 102>> \o LaidQuoteResponseMessage[1].sent ],
       [ value |-> [first EXCEPT !.payload = [tag |-> RfqExecutionReportMessageCode, body |-> LaidRfqExecutionReportMessage[1].value]],
         sent  |-> Placed(1, 1) \o <<154, 0, 103>> \o LaidRfqExecutionReportMessage[1].sent ],
       [ value |-> [first EXCEPT !.payload = [tag |-> BusinessRejectMessageCode, body |-> LaidBusinessRejectMessage[1].value]],
         sent  |-> Placed(1, 1) \o <<60, 0, 106>> \o LaidBusinessRejectMessage[1].sent ] >>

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

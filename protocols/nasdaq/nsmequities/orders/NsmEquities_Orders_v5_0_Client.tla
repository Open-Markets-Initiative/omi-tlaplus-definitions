------------------ MODULE NsmEquities_Orders_v5_0_Client -------------------
(***************************************************************************)
(* National Association of Securities Dealers Automated Quotations         *)
(* (Nasdaq) Orders v5.0                                                    *)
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
(*                                                                         *)
(* Note: Appendage Length and what follows it are read only when the       *)
(* message runs on past what precedes them.                                *)
(*                                                                         *)
(* Note: Unsequenced Data Packet fills what is left of the frame Packet    *)
(* Length states, which is what it is read from.                           *)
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

(* The integer a text protocol writes as the characters of itself: a count of one is *)
(* the character "1", which is the byte 49. Read by its digits, and written back *)
(* zero filled to the width the field states, which is how such a field is filled. *)
Digit == 48 .. 57

RECURSIVE DecodeDigits(_)
DecodeDigits(bytes) ==
    IF bytes = << >>
    THEN 0
    ELSE DecodeDigits(SubSeq(bytes, 1, Len(bytes) - 1)) * 10 + (bytes[Len(bytes)] - 48)

RECURSIVE EncodeDigits(_, _)
EncodeDigits(value, width) ==
    IF width = 0
    THEN << >>
    ELSE EncodeDigits(value \div 10, width - 1) \o <<48 + (value % 10)>>

(* A field written as digits that holds anything else is no number, so it is not read: *)
(* the value would not be what the bytes say, and would not write back as them. *)
ReadDigits(bytes, width) ==
    IF Len(bytes) < width \/ \E i \in 1 .. width : bytes[i] \notin Digit
    THEN Fail
    ELSE Ok(DecodeDigits(SubSeq(bytes, 1, width)), SubSeq(bytes, width + 1, Len(bytes)))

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
(* Debug Packet                                                            *)
(***************************************************************************)

DebugPacket ==
    [ debugText : SampleBytes ]

EncodeDebugPacket(message) ==
    message.debugText

DecodeDebugPacket(bytes) ==
    LET debugText == Ok(bytes, << >>) IN IF ~debugText.ok THEN Fail ELSE
    Ok([ debugText |-> debugText.value ], debugText.rest)

ZeroDebugPacket ==
    [ debugText |-> << >> ]

(* Debug Packet at zero, then each field in turn at the values it is checked at *)
CheckedDebugPacket ==
    { ZeroDebugPacket }
        \cup { [ZeroDebugPacket EXCEPT !.debugText = one] : one \in SampleBytes }

(***************************************************************************)
(* Login Request Packet: 46 bytes                                          *)
(***************************************************************************)

LoginRequestPacket ==
    [ username                : Sample(6),
      password                : Sample(10),
      requestedSession        : Sample(10),
      requestedSequenceNumber : Sample(20) ]

EncodeLoginRequestPacket(message) ==
    message.username
        \o message.password
        \o message.requestedSession
        \o message.requestedSequenceNumber

DecodeLoginRequestPacket(bytes) ==
    LET username == ReadBytes(bytes, 6) IN IF ~username.ok THEN Fail ELSE
    LET password == ReadBytes(username.rest, 10) IN IF ~password.ok THEN Fail ELSE
    LET requestedSession == ReadBytes(password.rest, 10) IN IF ~requestedSession.ok THEN Fail ELSE
    LET requestedSequenceNumber == ReadBytes(requestedSession.rest, 20) IN IF ~requestedSequenceNumber.ok THEN Fail ELSE
    Ok([ username                |-> username.value,
         password                |-> password.value,
         requestedSession        |-> requestedSession.value,
         requestedSequenceNumber |-> requestedSequenceNumber.value ], requestedSequenceNumber.rest)

ZeroLoginRequestPacket ==
    [ username                |-> [i \in 1 .. 6 |-> 0],
      password                |-> [i \in 1 .. 10 |-> 0],
      requestedSession        |-> [i \in 1 .. 10 |-> 0],
      requestedSequenceNumber |-> [i \in 1 .. 20 |-> 0] ]

(* Login Request Packet at zero, then each field in turn at the values it is checked at *)
CheckedLoginRequestPacket ==
    { ZeroLoginRequestPacket }
        \cup { [ZeroLoginRequestPacket EXCEPT !.username = one] : one \in Sample(6) }
        \cup { [ZeroLoginRequestPacket EXCEPT !.password = one] : one \in Sample(10) }
        \cup { [ZeroLoginRequestPacket EXCEPT !.requestedSession = one] : one \in Sample(10) }
        \cup { [ZeroLoginRequestPacket EXCEPT !.requestedSequenceNumber = one] : one \in Sample(20) }

(***************************************************************************)
(* Firm: 4 bytes                                                           *)
(***************************************************************************)

Firm ==
    [ firm : Sample(4) ]

EncodeFirm(message) ==
    message.firm

DecodeFirm(bytes) ==
    LET firm == ReadBytes(bytes, 4) IN IF ~firm.ok THEN Fail ELSE
    Ok([ firm |-> firm.value ], firm.rest)

ZeroFirm ==
    [ firm |-> [i \in 1 .. 4 |-> 0] ]

(* Firm at zero, then each field in turn at the values it is checked at *)
CheckedFirm ==
    { ZeroFirm }
        \cup { [ZeroFirm EXCEPT !.firm = one] : one \in Sample(4) }

(***************************************************************************)
(* Min Qty: 4 bytes                                                        *)
(***************************************************************************)

MinQty ==
    [ minQty : Sample(4) ]

EncodeMinQty(message) ==
    message.minQty

DecodeMinQty(bytes) ==
    LET minQty == ReadBytes(bytes, 4) IN IF ~minQty.ok THEN Fail ELSE
    Ok([ minQty |-> minQty.value ], minQty.rest)

ZeroMinQty ==
    [ minQty |-> [i \in 1 .. 4 |-> 0] ]

(* Min Qty at zero, then each field in turn at the values it is checked at *)
CheckedMinQty ==
    { ZeroMinQty }
        \cup { [ZeroMinQty EXCEPT !.minQty = one] : one \in Sample(4) }

(***************************************************************************)
(* Customer Type: 1 bytes                                                  *)
(***************************************************************************)

CustomerType ==
    [ customerType : Sample(1) ]

EncodeCustomerType(message) ==
    message.customerType

DecodeCustomerType(bytes) ==
    LET customerType == ReadBytes(bytes, 1) IN IF ~customerType.ok THEN Fail ELSE
    Ok([ customerType |-> customerType.value ], customerType.rest)

ZeroCustomerType ==
    [ customerType |-> [i \in 1 .. 1 |-> 0] ]

(* Customer Type at zero, then each field in turn at the values it is checked at *)
CheckedCustomerType ==
    { ZeroCustomerType }
        \cup { [ZeroCustomerType EXCEPT !.customerType = one] : one \in Sample(1) }

(***************************************************************************)
(* Max Floor: 4 bytes                                                      *)
(***************************************************************************)

MaxFloor ==
    [ maxFloor : Sample(4) ]

EncodeMaxFloor(message) ==
    message.maxFloor

DecodeMaxFloor(bytes) ==
    LET maxFloor == ReadBytes(bytes, 4) IN IF ~maxFloor.ok THEN Fail ELSE
    Ok([ maxFloor |-> maxFloor.value ], maxFloor.rest)

ZeroMaxFloor ==
    [ maxFloor |-> [i \in 1 .. 4 |-> 0] ]

(* Max Floor at zero, then each field in turn at the values it is checked at *)
CheckedMaxFloor ==
    { ZeroMaxFloor }
        \cup { [ZeroMaxFloor EXCEPT !.maxFloor = one] : one \in Sample(4) }

(***************************************************************************)
(* Price Type: 1 bytes                                                     *)
(***************************************************************************)

PriceType ==
    [ priceType : Sample(1) ]

EncodePriceType(message) ==
    message.priceType

DecodePriceType(bytes) ==
    LET priceType == ReadBytes(bytes, 1) IN IF ~priceType.ok THEN Fail ELSE
    Ok([ priceType |-> priceType.value ], priceType.rest)

ZeroPriceType ==
    [ priceType |-> [i \in 1 .. 1 |-> 0] ]

(* Price Type at zero, then each field in turn at the values it is checked at *)
CheckedPriceType ==
    { ZeroPriceType }
        \cup { [ZeroPriceType EXCEPT !.priceType = one] : one \in Sample(1) }

(***************************************************************************)
(* Peg Offset: 4 bytes                                                     *)
(***************************************************************************)

PegOffset ==
    [ pegOffset : Sample(4) ]

EncodePegOffset(message) ==
    message.pegOffset

DecodePegOffset(bytes) ==
    LET pegOffset == ReadBytes(bytes, 4) IN IF ~pegOffset.ok THEN Fail ELSE
    Ok([ pegOffset |-> pegOffset.value ], pegOffset.rest)

ZeroPegOffset ==
    [ pegOffset |-> [i \in 1 .. 4 |-> 0] ]

(* Peg Offset at zero, then each field in turn at the values it is checked at *)
CheckedPegOffset ==
    { ZeroPegOffset }
        \cup { [ZeroPegOffset EXCEPT !.pegOffset = one] : one \in Sample(4) }

(***************************************************************************)
(* Discretion Price: 8 bytes                                               *)
(***************************************************************************)

DiscretionPrice ==
    [ discretionPrice : Sample(8) ]

EncodeDiscretionPrice(message) ==
    message.discretionPrice

DecodeDiscretionPrice(bytes) ==
    LET discretionPrice == ReadBytes(bytes, 8) IN IF ~discretionPrice.ok THEN Fail ELSE
    Ok([ discretionPrice |-> discretionPrice.value ], discretionPrice.rest)

ZeroDiscretionPrice ==
    [ discretionPrice |-> [i \in 1 .. 8 |-> 0] ]

(* Discretion Price at zero, then each field in turn at the values it is checked at *)
CheckedDiscretionPrice ==
    { ZeroDiscretionPrice }
        \cup { [ZeroDiscretionPrice EXCEPT !.discretionPrice = one] : one \in Sample(8) }

(***************************************************************************)
(* Discretion Price Type: 1 bytes                                          *)
(***************************************************************************)

DiscretionPriceType ==
    [ discretionPriceType : Sample(1) ]

EncodeDiscretionPriceType(message) ==
    message.discretionPriceType

DecodeDiscretionPriceType(bytes) ==
    LET discretionPriceType == ReadBytes(bytes, 1) IN IF ~discretionPriceType.ok THEN Fail ELSE
    Ok([ discretionPriceType |-> discretionPriceType.value ], discretionPriceType.rest)

ZeroDiscretionPriceType ==
    [ discretionPriceType |-> [i \in 1 .. 1 |-> 0] ]

(* Discretion Price Type at zero, then each field in turn at the values it is checked at *)
CheckedDiscretionPriceType ==
    { ZeroDiscretionPriceType }
        \cup { [ZeroDiscretionPriceType EXCEPT !.discretionPriceType = one] : one \in Sample(1) }

(***************************************************************************)
(* Discretion Peg Offset: 4 bytes                                          *)
(***************************************************************************)

DiscretionPegOffset ==
    [ discretionPegOffset : Sample(4) ]

EncodeDiscretionPegOffset(message) ==
    message.discretionPegOffset

DecodeDiscretionPegOffset(bytes) ==
    LET discretionPegOffset == ReadBytes(bytes, 4) IN IF ~discretionPegOffset.ok THEN Fail ELSE
    Ok([ discretionPegOffset |-> discretionPegOffset.value ], discretionPegOffset.rest)

ZeroDiscretionPegOffset ==
    [ discretionPegOffset |-> [i \in 1 .. 4 |-> 0] ]

(* Discretion Peg Offset at zero, then each field in turn at the values it is checked at *)
CheckedDiscretionPegOffset ==
    { ZeroDiscretionPegOffset }
        \cup { [ZeroDiscretionPegOffset EXCEPT !.discretionPegOffset = one] : one \in Sample(4) }

(***************************************************************************)
(* Post Only: 1 bytes                                                      *)
(***************************************************************************)

PostOnly ==
    [ postOnly : Sample(1) ]

EncodePostOnly(message) ==
    message.postOnly

DecodePostOnly(bytes) ==
    LET postOnly == ReadBytes(bytes, 1) IN IF ~postOnly.ok THEN Fail ELSE
    Ok([ postOnly |-> postOnly.value ], postOnly.rest)

ZeroPostOnly ==
    [ postOnly |-> [i \in 1 .. 1 |-> 0] ]

(* Post Only at zero, then each field in turn at the values it is checked at *)
CheckedPostOnly ==
    { ZeroPostOnly }
        \cup { [ZeroPostOnly EXCEPT !.postOnly = one] : one \in Sample(1) }

(***************************************************************************)
(* Random Reserves: 4 bytes                                                *)
(***************************************************************************)

RandomReserves ==
    [ randomReserves : Sample(4) ]

EncodeRandomReserves(message) ==
    message.randomReserves

DecodeRandomReserves(bytes) ==
    LET randomReserves == ReadBytes(bytes, 4) IN IF ~randomReserves.ok THEN Fail ELSE
    Ok([ randomReserves |-> randomReserves.value ], randomReserves.rest)

ZeroRandomReserves ==
    [ randomReserves |-> [i \in 1 .. 4 |-> 0] ]

(* Random Reserves at zero, then each field in turn at the values it is checked at *)
CheckedRandomReserves ==
    { ZeroRandomReserves }
        \cup { [ZeroRandomReserves EXCEPT !.randomReserves = one] : one \in Sample(4) }

(***************************************************************************)
(* Expire Time: 4 bytes                                                    *)
(***************************************************************************)

ExpireTime ==
    [ expireTime : Sample(4) ]

EncodeExpireTime(message) ==
    message.expireTime

DecodeExpireTime(bytes) ==
    LET expireTime == ReadBytes(bytes, 4) IN IF ~expireTime.ok THEN Fail ELSE
    Ok([ expireTime |-> expireTime.value ], expireTime.rest)

ZeroExpireTime ==
    [ expireTime |-> [i \in 1 .. 4 |-> 0] ]

(* Expire Time at zero, then each field in turn at the values it is checked at *)
CheckedExpireTime ==
    { ZeroExpireTime }
        \cup { [ZeroExpireTime EXCEPT !.expireTime = one] : one \in Sample(4) }

(***************************************************************************)
(* Trade Now: 1 bytes                                                      *)
(***************************************************************************)

TradeNow ==
    [ tradeNow : Sample(1) ]

EncodeTradeNow(message) ==
    message.tradeNow

DecodeTradeNow(bytes) ==
    LET tradeNow == ReadBytes(bytes, 1) IN IF ~tradeNow.ok THEN Fail ELSE
    Ok([ tradeNow |-> tradeNow.value ], tradeNow.rest)

ZeroTradeNow ==
    [ tradeNow |-> [i \in 1 .. 1 |-> 0] ]

(* Trade Now at zero, then each field in turn at the values it is checked at *)
CheckedTradeNow ==
    { ZeroTradeNow }
        \cup { [ZeroTradeNow EXCEPT !.tradeNow = one] : one \in Sample(1) }

(***************************************************************************)
(* Handle Inst: 1 bytes                                                    *)
(***************************************************************************)

HandleInst ==
    [ handleInst : Sample(1) ]

EncodeHandleInst(message) ==
    message.handleInst

DecodeHandleInst(bytes) ==
    LET handleInst == ReadBytes(bytes, 1) IN IF ~handleInst.ok THEN Fail ELSE
    Ok([ handleInst |-> handleInst.value ], handleInst.rest)

ZeroHandleInst ==
    [ handleInst |-> [i \in 1 .. 1 |-> 0] ]

(* Handle Inst at zero, then each field in turn at the values it is checked at *)
CheckedHandleInst ==
    { ZeroHandleInst }
        \cup { [ZeroHandleInst EXCEPT !.handleInst = one] : one \in Sample(1) }

(***************************************************************************)
(* Group Id: 2 bytes                                                       *)
(***************************************************************************)

GroupId ==
    [ groupId : Sample(2) ]

EncodeGroupId(message) ==
    message.groupId

DecodeGroupId(bytes) ==
    LET groupId == ReadBytes(bytes, 2) IN IF ~groupId.ok THEN Fail ELSE
    Ok([ groupId |-> groupId.value ], groupId.rest)

ZeroGroupId ==
    [ groupId |-> [i \in 1 .. 2 |-> 0] ]

(* Group Id at zero, then each field in turn at the values it is checked at *)
CheckedGroupId ==
    { ZeroGroupId }
        \cup { [ZeroGroupId EXCEPT !.groupId = one] : one \in Sample(2) }

(***************************************************************************)
(* Shares Located: 1 bytes                                                 *)
(***************************************************************************)

SharesLocated ==
    [ sharesLocated : Sample(1) ]

EncodeSharesLocated(message) ==
    message.sharesLocated

DecodeSharesLocated(bytes) ==
    LET sharesLocated == ReadBytes(bytes, 1) IN IF ~sharesLocated.ok THEN Fail ELSE
    Ok([ sharesLocated |-> sharesLocated.value ], sharesLocated.rest)

ZeroSharesLocated ==
    [ sharesLocated |-> [i \in 1 .. 1 |-> 0] ]

(* Shares Located at zero, then each field in turn at the values it is checked at *)
CheckedSharesLocated ==
    { ZeroSharesLocated }
        \cup { [ZeroSharesLocated EXCEPT !.sharesLocated = one] : one \in Sample(1) }

(***************************************************************************)
(* Locate Broker: 4 bytes                                                  *)
(***************************************************************************)

LocateBroker ==
    [ locateBroker : Sample(4) ]

EncodeLocateBroker(message) ==
    message.locateBroker

DecodeLocateBroker(bytes) ==
    LET locateBroker == ReadBytes(bytes, 4) IN IF ~locateBroker.ok THEN Fail ELSE
    Ok([ locateBroker |-> locateBroker.value ], locateBroker.rest)

ZeroLocateBroker ==
    [ locateBroker |-> [i \in 1 .. 4 |-> 0] ]

(* Locate Broker at zero, then each field in turn at the values it is checked at *)
CheckedLocateBroker ==
    { ZeroLocateBroker }
        \cup { [ZeroLocateBroker EXCEPT !.locateBroker = one] : one \in Sample(4) }

(***************************************************************************)
(* User Ref Idx: 1 bytes                                                   *)
(***************************************************************************)

UserRefIdx ==
    [ userRefIdx : Sample(1) ]

EncodeUserRefIdx(message) ==
    message.userRefIdx

DecodeUserRefIdx(bytes) ==
    LET userRefIdx == ReadBytes(bytes, 1) IN IF ~userRefIdx.ok THEN Fail ELSE
    Ok([ userRefIdx |-> userRefIdx.value ], userRefIdx.rest)

ZeroUserRefIdx ==
    [ userRefIdx |-> [i \in 1 .. 1 |-> 0] ]

(* User Ref Idx at zero, then each field in turn at the values it is checked at *)
CheckedUserRefIdx ==
    { ZeroUserRefIdx }
        \cup { [ZeroUserRefIdx EXCEPT !.userRefIdx = one] : one \in Sample(1) }

(***************************************************************************)
(* Aiq Strategy: 1 bytes                                                   *)
(***************************************************************************)

AiqStrategy ==
    [ aiqStrategy : Sample(1) ]

EncodeAiqStrategy(message) ==
    message.aiqStrategy

DecodeAiqStrategy(bytes) ==
    LET aiqStrategy == ReadBytes(bytes, 1) IN IF ~aiqStrategy.ok THEN Fail ELSE
    Ok([ aiqStrategy |-> aiqStrategy.value ], aiqStrategy.rest)

ZeroAiqStrategy ==
    [ aiqStrategy |-> [i \in 1 .. 1 |-> 0] ]

(* Aiq Strategy at zero, then each field in turn at the values it is checked at *)
CheckedAiqStrategy ==
    { ZeroAiqStrategy }
        \cup { [ZeroAiqStrategy EXCEPT !.aiqStrategy = one] : one \in Sample(1) }

(***************************************************************************)
(* Aiq Group Id: 2 bytes                                                   *)
(***************************************************************************)

AiqGroupId ==
    [ aiqGroupId : Sample(2) ]

EncodeAiqGroupId(message) ==
    message.aiqGroupId

DecodeAiqGroupId(bytes) ==
    LET aiqGroupId == ReadBytes(bytes, 2) IN IF ~aiqGroupId.ok THEN Fail ELSE
    Ok([ aiqGroupId |-> aiqGroupId.value ], aiqGroupId.rest)

ZeroAiqGroupId ==
    [ aiqGroupId |-> [i \in 1 .. 2 |-> 0] ]

(* Aiq Group Id at zero, then each field in turn at the values it is checked at *)
CheckedAiqGroupId ==
    { ZeroAiqGroupId }
        \cup { [ZeroAiqGroupId EXCEPT !.aiqGroupId = one] : one \in Sample(2) }

(***************************************************************************)
(* Enter Order Optional Value, selected by Enter Order Optional Field      *)
(***************************************************************************)

FirmCode == 2  \* 0x02
MinQtyCode == 3  \* 0x03
CustomerTypeCode == 4  \* 0x04
MaxFloorCode == 5  \* 0x05
PriceTypeCode == 6  \* 0x06
PegOffsetCode == 7  \* 0x07
DiscretionPriceCode == 9  \* 0x09
DiscretionPriceTypeCode == 10  \* 0x0a
DiscretionPegOffsetCode == 11  \* 0x0b
PostOnlyCode == 12  \* 0x0c
RandomReservesCode == 13  \* 0x0d
ExpireTimeCode == 15  \* 0x0f
TradeNowCode == 16  \* 0x10
HandleInstCode == 17  \* 0x11
GroupIdCode == 24  \* 0x18
SharesLocatedCode == 25  \* 0x19
LocateBrokerCode == 26  \* 0x1a
UserRefIdxCode == 28  \* 0x1c
AiqStrategyCode == 29  \* 0x1d
AiqGroupIdCode == 30  \* 0x1e

EnterOrderOptionalValue ==
    [ tag : {FirmCode}, body : Firm ]
        \cup [ tag : {MinQtyCode}, body : MinQty ]
        \cup [ tag : {CustomerTypeCode}, body : CustomerType ]
        \cup [ tag : {MaxFloorCode}, body : MaxFloor ]
        \cup [ tag : {PriceTypeCode}, body : PriceType ]
        \cup [ tag : {PegOffsetCode}, body : PegOffset ]
        \cup [ tag : {DiscretionPriceCode}, body : DiscretionPrice ]
        \cup [ tag : {DiscretionPriceTypeCode}, body : DiscretionPriceType ]
        \cup [ tag : {DiscretionPegOffsetCode}, body : DiscretionPegOffset ]
        \cup [ tag : {PostOnlyCode}, body : PostOnly ]
        \cup [ tag : {RandomReservesCode}, body : RandomReserves ]
        \cup [ tag : {ExpireTimeCode}, body : ExpireTime ]
        \cup [ tag : {TradeNowCode}, body : TradeNow ]
        \cup [ tag : {HandleInstCode}, body : HandleInst ]
        \cup [ tag : {GroupIdCode}, body : GroupId ]
        \cup [ tag : {SharesLocatedCode}, body : SharesLocated ]
        \cup [ tag : {LocateBrokerCode}, body : LocateBroker ]
        \cup [ tag : {UserRefIdxCode}, body : UserRefIdx ]
        \cup [ tag : {AiqStrategyCode}, body : AiqStrategy ]
        \cup [ tag : {AiqGroupIdCode}, body : AiqGroupId ]

EncodeEnterOrderOptionalValue(message) ==
    CASE message.tag = FirmCode -> EncodeFirm(message.body)
      [] message.tag = MinQtyCode -> EncodeMinQty(message.body)
      [] message.tag = CustomerTypeCode -> EncodeCustomerType(message.body)
      [] message.tag = MaxFloorCode -> EncodeMaxFloor(message.body)
      [] message.tag = PriceTypeCode -> EncodePriceType(message.body)
      [] message.tag = PegOffsetCode -> EncodePegOffset(message.body)
      [] message.tag = DiscretionPriceCode -> EncodeDiscretionPrice(message.body)
      [] message.tag = DiscretionPriceTypeCode -> EncodeDiscretionPriceType(message.body)
      [] message.tag = DiscretionPegOffsetCode -> EncodeDiscretionPegOffset(message.body)
      [] message.tag = PostOnlyCode -> EncodePostOnly(message.body)
      [] message.tag = RandomReservesCode -> EncodeRandomReserves(message.body)
      [] message.tag = ExpireTimeCode -> EncodeExpireTime(message.body)
      [] message.tag = TradeNowCode -> EncodeTradeNow(message.body)
      [] message.tag = HandleInstCode -> EncodeHandleInst(message.body)
      [] message.tag = GroupIdCode -> EncodeGroupId(message.body)
      [] message.tag = SharesLocatedCode -> EncodeSharesLocated(message.body)
      [] message.tag = LocateBrokerCode -> EncodeLocateBroker(message.body)
      [] message.tag = UserRefIdxCode -> EncodeUserRefIdx(message.body)
      [] message.tag = AiqStrategyCode -> EncodeAiqStrategy(message.body)
      [] message.tag = AiqGroupIdCode -> EncodeAiqGroupId(message.body)

DecodeEnterOrderOptionalValue(tag, bytes) ==
    LET read ==
            CASE tag = FirmCode -> DecodeFirm(bytes)
              [] tag = MinQtyCode -> DecodeMinQty(bytes)
              [] tag = CustomerTypeCode -> DecodeCustomerType(bytes)
              [] tag = MaxFloorCode -> DecodeMaxFloor(bytes)
              [] tag = PriceTypeCode -> DecodePriceType(bytes)
              [] tag = PegOffsetCode -> DecodePegOffset(bytes)
              [] tag = DiscretionPriceCode -> DecodeDiscretionPrice(bytes)
              [] tag = DiscretionPriceTypeCode -> DecodeDiscretionPriceType(bytes)
              [] tag = DiscretionPegOffsetCode -> DecodeDiscretionPegOffset(bytes)
              [] tag = PostOnlyCode -> DecodePostOnly(bytes)
              [] tag = RandomReservesCode -> DecodeRandomReserves(bytes)
              [] tag = ExpireTimeCode -> DecodeExpireTime(bytes)
              [] tag = TradeNowCode -> DecodeTradeNow(bytes)
              [] tag = HandleInstCode -> DecodeHandleInst(bytes)
              [] tag = GroupIdCode -> DecodeGroupId(bytes)
              [] tag = SharesLocatedCode -> DecodeSharesLocated(bytes)
              [] tag = LocateBrokerCode -> DecodeLocateBroker(bytes)
              [] tag = UserRefIdxCode -> DecodeUserRefIdx(bytes)
              [] tag = AiqStrategyCode -> DecodeAiqStrategy(bytes)
              [] tag = AiqGroupIdCode -> DecodeAiqGroupId(bytes)
              [] OTHER -> Fail
    IN  IF ~read.ok THEN Fail ELSE Ok([tag |-> tag, body |-> read.value], read.rest)

ZeroEnterOrderOptionalValue == [tag |-> FirmCode, body |-> ZeroFirm]

(* Each Enter Order Optional Value in turn, at the values the message it names is checked at *)
CheckedEnterOrderOptionalValue ==
    { [tag |-> FirmCode, body |-> one] : one \in CheckedFirm }
        \cup { [tag |-> MinQtyCode, body |-> one] : one \in CheckedMinQty }
        \cup { [tag |-> CustomerTypeCode, body |-> one] : one \in CheckedCustomerType }
        \cup { [tag |-> MaxFloorCode, body |-> one] : one \in CheckedMaxFloor }
        \cup { [tag |-> PriceTypeCode, body |-> one] : one \in CheckedPriceType }
        \cup { [tag |-> PegOffsetCode, body |-> one] : one \in CheckedPegOffset }
        \cup { [tag |-> DiscretionPriceCode, body |-> one] : one \in CheckedDiscretionPrice }
        \cup { [tag |-> DiscretionPriceTypeCode, body |-> one] : one \in CheckedDiscretionPriceType }
        \cup { [tag |-> DiscretionPegOffsetCode, body |-> one] : one \in CheckedDiscretionPegOffset }
        \cup { [tag |-> PostOnlyCode, body |-> one] : one \in CheckedPostOnly }
        \cup { [tag |-> RandomReservesCode, body |-> one] : one \in CheckedRandomReserves }
        \cup { [tag |-> ExpireTimeCode, body |-> one] : one \in CheckedExpireTime }
        \cup { [tag |-> TradeNowCode, body |-> one] : one \in CheckedTradeNow }
        \cup { [tag |-> HandleInstCode, body |-> one] : one \in CheckedHandleInst }
        \cup { [tag |-> GroupIdCode, body |-> one] : one \in CheckedGroupId }
        \cup { [tag |-> SharesLocatedCode, body |-> one] : one \in CheckedSharesLocated }
        \cup { [tag |-> LocateBrokerCode, body |-> one] : one \in CheckedLocateBroker }
        \cup { [tag |-> UserRefIdxCode, body |-> one] : one \in CheckedUserRefIdx }
        \cup { [tag |-> AiqStrategyCode, body |-> one] : one \in CheckedAiqStrategy }
        \cup { [tag |-> AiqGroupIdCode, body |-> one] : one \in CheckedAiqGroupId }

(***************************************************************************)
(* Enter Order Appendage, framed by Optional Field Length                  *)
(***************************************************************************)

EnterOrderAppendage ==
    [ enterOrderOptionalValue : EnterOrderOptionalValue ]

EncodeEnterOrderAppendageBody(message) ==
    EncodeUIntBE(message.enterOrderOptionalValue.tag, 1)
        \o EncodeEnterOrderOptionalValue(message.enterOrderOptionalValue)

(* Optional Field Length counts the bytes it frames, so it is written from them *)
EncodeEnterOrderAppendage(message) ==
    LET body == EncodeEnterOrderAppendageBody(message)
    IN  EncodeUIntBE(Len(body), 1) \o body

DecodeEnterOrderAppendageBody(bytes) ==
    LET enterOrderOptionalField == ReadUIntBE(bytes, 1) IN IF ~enterOrderOptionalField.ok THEN Fail ELSE
    LET enterOrderOptionalValue == DecodeEnterOrderOptionalValue(enterOrderOptionalField.value, enterOrderOptionalField.rest) IN IF ~enterOrderOptionalValue.ok THEN Fail ELSE
    Ok([ enterOrderOptionalValue |-> enterOrderOptionalValue.value ], enterOrderOptionalValue.rest)

DecodeEnterOrderAppendage(bytes) ==
    LET length == ReadUIntBE(bytes, 1) IN IF ~length.ok THEN Fail ELSE
    IF Len(length.rest) < length.value THEN Fail ELSE
    LET framed == SubSeq(length.rest, 1, length.value)
        beyond == SubSeq(length.rest, length.value + 1, Len(length.rest))
        body   == DecodeEnterOrderAppendageBody(framed)
    IN  IF ~body.ok \/ body.rest # << >> THEN Fail ELSE
    Ok(body.value, beyond)

ZeroEnterOrderAppendage ==
    [ enterOrderOptionalValue |-> ZeroEnterOrderOptionalValue ]

(* Enter Order Appendage at zero, then each field in turn at the values it is checked at *)
CheckedEnterOrderAppendage ==
    { ZeroEnterOrderAppendage }
        \cup { [ZeroEnterOrderAppendage EXCEPT !.enterOrderOptionalValue = one] : one \in CheckedEnterOrderOptionalValue }

(* A run of Enter Order Appendage, written one after another *)
RECURSIVE EncodeEnterOrderAppendageList(_)
EncodeEnterOrderAppendageList(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeEnterOrderAppendage(Head(messages)) \o EncodeEnterOrderAppendageList(Tail(messages))

(* As many Enter Order Appendage as the bytes hold, which is what its payload rule states. *)
(* Each one takes bytes off the reader, so the run ends where the data does. *)
RECURSIVE ReadEnterOrderAppendageAll(_)
ReadEnterOrderAppendageAll(bytes) ==
    IF bytes = << >>
    THEN Ok(<< >>, << >>)
    ELSE LET one == DecodeEnterOrderAppendage(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadEnterOrderAppendageAll(one.rest)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Enter Order Appendage of each kind, for the lists that carry them *)
OneEnterOrderAppendage ==
    { [ZeroEnterOrderAppendage EXCEPT !.enterOrderOptionalValue = [tag |-> FirmCode, body |-> ZeroFirm]],
      [ZeroEnterOrderAppendage EXCEPT !.enterOrderOptionalValue = [tag |-> MinQtyCode, body |-> ZeroMinQty]],
      [ZeroEnterOrderAppendage EXCEPT !.enterOrderOptionalValue = [tag |-> CustomerTypeCode, body |-> ZeroCustomerType]],
      [ZeroEnterOrderAppendage EXCEPT !.enterOrderOptionalValue = [tag |-> MaxFloorCode, body |-> ZeroMaxFloor]],
      [ZeroEnterOrderAppendage EXCEPT !.enterOrderOptionalValue = [tag |-> PriceTypeCode, body |-> ZeroPriceType]],
      [ZeroEnterOrderAppendage EXCEPT !.enterOrderOptionalValue = [tag |-> PegOffsetCode, body |-> ZeroPegOffset]],
      [ZeroEnterOrderAppendage EXCEPT !.enterOrderOptionalValue = [tag |-> DiscretionPriceCode, body |-> ZeroDiscretionPrice]],
      [ZeroEnterOrderAppendage EXCEPT !.enterOrderOptionalValue = [tag |-> DiscretionPriceTypeCode, body |-> ZeroDiscretionPriceType]],
      [ZeroEnterOrderAppendage EXCEPT !.enterOrderOptionalValue = [tag |-> DiscretionPegOffsetCode, body |-> ZeroDiscretionPegOffset]],
      [ZeroEnterOrderAppendage EXCEPT !.enterOrderOptionalValue = [tag |-> PostOnlyCode, body |-> ZeroPostOnly]],
      [ZeroEnterOrderAppendage EXCEPT !.enterOrderOptionalValue = [tag |-> RandomReservesCode, body |-> ZeroRandomReserves]],
      [ZeroEnterOrderAppendage EXCEPT !.enterOrderOptionalValue = [tag |-> ExpireTimeCode, body |-> ZeroExpireTime]],
      [ZeroEnterOrderAppendage EXCEPT !.enterOrderOptionalValue = [tag |-> TradeNowCode, body |-> ZeroTradeNow]],
      [ZeroEnterOrderAppendage EXCEPT !.enterOrderOptionalValue = [tag |-> HandleInstCode, body |-> ZeroHandleInst]],
      [ZeroEnterOrderAppendage EXCEPT !.enterOrderOptionalValue = [tag |-> GroupIdCode, body |-> ZeroGroupId]],
      [ZeroEnterOrderAppendage EXCEPT !.enterOrderOptionalValue = [tag |-> SharesLocatedCode, body |-> ZeroSharesLocated]],
      [ZeroEnterOrderAppendage EXCEPT !.enterOrderOptionalValue = [tag |-> LocateBrokerCode, body |-> ZeroLocateBroker]],
      [ZeroEnterOrderAppendage EXCEPT !.enterOrderOptionalValue = [tag |-> UserRefIdxCode, body |-> ZeroUserRefIdx]],
      [ZeroEnterOrderAppendage EXCEPT !.enterOrderOptionalValue = [tag |-> AiqStrategyCode, body |-> ZeroAiqStrategy]],
      [ZeroEnterOrderAppendage EXCEPT !.enterOrderOptionalValue = [tag |-> AiqGroupIdCode, body |-> ZeroAiqGroupId]] }

(***************************************************************************)
(* Enter Order Message                                                     *)
(***************************************************************************)

EnterOrderMessage ==
    [ userRefNum                  : Sample(4),
      side                        : Sample(1),
      quantity                    : Sample(4),
      symbol                      : Sample(8),
      price                       : Sample(8),
      timeInForce                 : Sample(1),
      display                     : Sample(1),
      capacity                    : Sample(1),
      interMarketSweepEligibility : Sample(1),
      crossType                   : Sample(1),
      clordid                     : Sample(14),
      enterOrderAppendage         : SampleLists(OneEnterOrderAppendage) ]

EncodeEnterOrderMessage(message) ==
    LET payload == EncodeEnterOrderAppendageList(message.enterOrderAppendage)
    IN  message.userRefNum
            \o message.side
            \o message.quantity
            \o message.symbol
            \o message.price
            \o message.timeInForce
            \o message.display
            \o message.capacity
            \o message.interMarketSweepEligibility
            \o message.crossType
            \o message.clordid
            \o EncodeUIntBE(Len(payload), 2)
            \o payload

DecodeEnterOrderMessage(bytes) ==
    LET userRefNum == ReadBytes(bytes, 4) IN IF ~userRefNum.ok THEN Fail ELSE
    LET side == ReadBytes(userRefNum.rest, 1) IN IF ~side.ok THEN Fail ELSE
    LET quantity == ReadBytes(side.rest, 4) IN IF ~quantity.ok THEN Fail ELSE
    LET symbol == ReadBytes(quantity.rest, 8) IN IF ~symbol.ok THEN Fail ELSE
    LET price == ReadBytes(symbol.rest, 8) IN IF ~price.ok THEN Fail ELSE
    LET timeInForce == ReadBytes(price.rest, 1) IN IF ~timeInForce.ok THEN Fail ELSE
    LET display == ReadBytes(timeInForce.rest, 1) IN IF ~display.ok THEN Fail ELSE
    LET capacity == ReadBytes(display.rest, 1) IN IF ~capacity.ok THEN Fail ELSE
    LET interMarketSweepEligibility == ReadBytes(capacity.rest, 1) IN IF ~interMarketSweepEligibility.ok THEN Fail ELSE
    LET crossType == ReadBytes(interMarketSweepEligibility.rest, 1) IN IF ~crossType.ok THEN Fail ELSE
    LET clordid == ReadBytes(crossType.rest, 14) IN IF ~clordid.ok THEN Fail ELSE
    LET appendageLength == ReadUIntBE(clordid.rest, 2) IN IF ~appendageLength.ok THEN Fail ELSE
    IF Len(appendageLength.rest) < appendageLength.value THEN Fail ELSE
    LET framed == SubSeq(appendageLength.rest, 1, appendageLength.value)
        beyond == SubSeq(appendageLength.rest, appendageLength.value + 1, Len(appendageLength.rest))
        enterOrderAppendage == ReadEnterOrderAppendageAll(framed)
    IN  IF ~enterOrderAppendage.ok \/ enterOrderAppendage.rest # << >> THEN Fail ELSE
    Ok([ userRefNum                  |-> userRefNum.value,
         side                        |-> side.value,
         quantity                    |-> quantity.value,
         symbol                      |-> symbol.value,
         price                       |-> price.value,
         timeInForce                 |-> timeInForce.value,
         display                     |-> display.value,
         capacity                    |-> capacity.value,
         interMarketSweepEligibility |-> interMarketSweepEligibility.value,
         crossType                   |-> crossType.value,
         clordid                     |-> clordid.value,
         enterOrderAppendage         |-> enterOrderAppendage.value ], beyond)

ZeroEnterOrderMessage ==
    [ userRefNum                  |-> [i \in 1 .. 4 |-> 0],
      side                        |-> [i \in 1 .. 1 |-> 0],
      quantity                    |-> [i \in 1 .. 4 |-> 0],
      symbol                      |-> [i \in 1 .. 8 |-> 0],
      price                       |-> [i \in 1 .. 8 |-> 0],
      timeInForce                 |-> [i \in 1 .. 1 |-> 0],
      display                     |-> [i \in 1 .. 1 |-> 0],
      capacity                    |-> [i \in 1 .. 1 |-> 0],
      interMarketSweepEligibility |-> [i \in 1 .. 1 |-> 0],
      crossType                   |-> [i \in 1 .. 1 |-> 0],
      clordid                     |-> [i \in 1 .. 14 |-> 0],
      enterOrderAppendage         |-> << >> ]

(* Enter Order Message at zero, then each field in turn at the values it is checked at *)
CheckedEnterOrderMessage ==
    { ZeroEnterOrderMessage }
        \cup { [ZeroEnterOrderMessage EXCEPT !.userRefNum = one] : one \in Sample(4) }
        \cup { [ZeroEnterOrderMessage EXCEPT !.side = one] : one \in Sample(1) }
        \cup { [ZeroEnterOrderMessage EXCEPT !.quantity = one] : one \in Sample(4) }
        \cup { [ZeroEnterOrderMessage EXCEPT !.symbol = one] : one \in Sample(8) }
        \cup { [ZeroEnterOrderMessage EXCEPT !.price = one] : one \in Sample(8) }
        \cup { [ZeroEnterOrderMessage EXCEPT !.timeInForce = one] : one \in Sample(1) }
        \cup { [ZeroEnterOrderMessage EXCEPT !.display = one] : one \in Sample(1) }
        \cup { [ZeroEnterOrderMessage EXCEPT !.capacity = one] : one \in Sample(1) }
        \cup { [ZeroEnterOrderMessage EXCEPT !.interMarketSweepEligibility = one] : one \in Sample(1) }
        \cup { [ZeroEnterOrderMessage EXCEPT !.crossType = one] : one \in Sample(1) }
        \cup { [ZeroEnterOrderMessage EXCEPT !.clordid = one] : one \in Sample(14) }
        \cup { [ZeroEnterOrderMessage EXCEPT !.enterOrderAppendage = one] : one \in SampleLists(OneEnterOrderAppendage) }

(***************************************************************************)
(* Min Qty: 4 bytes                                                        *)
(***************************************************************************)

MinQty2 ==
    [ minQty : Sample(4) ]

EncodeMinQty2(message) ==
    message.minQty

DecodeMinQty2(bytes) ==
    LET minQty == ReadBytes(bytes, 4) IN IF ~minQty.ok THEN Fail ELSE
    Ok([ minQty |-> minQty.value ], minQty.rest)

ZeroMinQty2 ==
    [ minQty |-> [i \in 1 .. 4 |-> 0] ]

(* Min Qty at zero, then each field in turn at the values it is checked at *)
CheckedMinQty2 ==
    { ZeroMinQty2 }
        \cup { [ZeroMinQty2 EXCEPT !.minQty = one] : one \in Sample(4) }

(***************************************************************************)
(* Max Floor: 4 bytes                                                      *)
(***************************************************************************)

MaxFloor2 ==
    [ maxFloor : Sample(4) ]

EncodeMaxFloor2(message) ==
    message.maxFloor

DecodeMaxFloor2(bytes) ==
    LET maxFloor == ReadBytes(bytes, 4) IN IF ~maxFloor.ok THEN Fail ELSE
    Ok([ maxFloor |-> maxFloor.value ], maxFloor.rest)

ZeroMaxFloor2 ==
    [ maxFloor |-> [i \in 1 .. 4 |-> 0] ]

(* Max Floor at zero, then each field in turn at the values it is checked at *)
CheckedMaxFloor2 ==
    { ZeroMaxFloor2 }
        \cup { [ZeroMaxFloor2 EXCEPT !.maxFloor = one] : one \in Sample(4) }

(***************************************************************************)
(* Price Type: 1 bytes                                                     *)
(***************************************************************************)

PriceType2 ==
    [ priceType : Sample(1) ]

EncodePriceType2(message) ==
    message.priceType

DecodePriceType2(bytes) ==
    LET priceType == ReadBytes(bytes, 1) IN IF ~priceType.ok THEN Fail ELSE
    Ok([ priceType |-> priceType.value ], priceType.rest)

ZeroPriceType2 ==
    [ priceType |-> [i \in 1 .. 1 |-> 0] ]

(* Price Type at zero, then each field in turn at the values it is checked at *)
CheckedPriceType2 ==
    { ZeroPriceType2 }
        \cup { [ZeroPriceType2 EXCEPT !.priceType = one] : one \in Sample(1) }

(***************************************************************************)
(* Post Only: 1 bytes                                                      *)
(***************************************************************************)

PostOnly2 ==
    [ postOnly : Sample(1) ]

EncodePostOnly2(message) ==
    message.postOnly

DecodePostOnly2(bytes) ==
    LET postOnly == ReadBytes(bytes, 1) IN IF ~postOnly.ok THEN Fail ELSE
    Ok([ postOnly |-> postOnly.value ], postOnly.rest)

ZeroPostOnly2 ==
    [ postOnly |-> [i \in 1 .. 1 |-> 0] ]

(* Post Only at zero, then each field in turn at the values it is checked at *)
CheckedPostOnly2 ==
    { ZeroPostOnly2 }
        \cup { [ZeroPostOnly2 EXCEPT !.postOnly = one] : one \in Sample(1) }

(***************************************************************************)
(* Expire Time: 4 bytes                                                    *)
(***************************************************************************)

ExpireTime2 ==
    [ expireTime : Sample(4) ]

EncodeExpireTime2(message) ==
    message.expireTime

DecodeExpireTime2(bytes) ==
    LET expireTime == ReadBytes(bytes, 4) IN IF ~expireTime.ok THEN Fail ELSE
    Ok([ expireTime |-> expireTime.value ], expireTime.rest)

ZeroExpireTime2 ==
    [ expireTime |-> [i \in 1 .. 4 |-> 0] ]

(* Expire Time at zero, then each field in turn at the values it is checked at *)
CheckedExpireTime2 ==
    { ZeroExpireTime2 }
        \cup { [ZeroExpireTime2 EXCEPT !.expireTime = one] : one \in Sample(4) }

(***************************************************************************)
(* Trade Now: 1 bytes                                                      *)
(***************************************************************************)

TradeNow2 ==
    [ tradeNow : Sample(1) ]

EncodeTradeNow2(message) ==
    message.tradeNow

DecodeTradeNow2(bytes) ==
    LET tradeNow == ReadBytes(bytes, 1) IN IF ~tradeNow.ok THEN Fail ELSE
    Ok([ tradeNow |-> tradeNow.value ], tradeNow.rest)

ZeroTradeNow2 ==
    [ tradeNow |-> [i \in 1 .. 1 |-> 0] ]

(* Trade Now at zero, then each field in turn at the values it is checked at *)
CheckedTradeNow2 ==
    { ZeroTradeNow2 }
        \cup { [ZeroTradeNow2 EXCEPT !.tradeNow = one] : one \in Sample(1) }

(***************************************************************************)
(* Handle Inst: 1 bytes                                                    *)
(***************************************************************************)

HandleInst2 ==
    [ handleInst : Sample(1) ]

EncodeHandleInst2(message) ==
    message.handleInst

DecodeHandleInst2(bytes) ==
    LET handleInst == ReadBytes(bytes, 1) IN IF ~handleInst.ok THEN Fail ELSE
    Ok([ handleInst |-> handleInst.value ], handleInst.rest)

ZeroHandleInst2 ==
    [ handleInst |-> [i \in 1 .. 1 |-> 0] ]

(* Handle Inst at zero, then each field in turn at the values it is checked at *)
CheckedHandleInst2 ==
    { ZeroHandleInst2 }
        \cup { [ZeroHandleInst2 EXCEPT !.handleInst = one] : one \in Sample(1) }

(***************************************************************************)
(* Random Reserves: 4 bytes                                                *)
(***************************************************************************)

RandomReserves2 ==
    [ randomReserves : Sample(4) ]

EncodeRandomReserves2(message) ==
    message.randomReserves

DecodeRandomReserves2(bytes) ==
    LET randomReserves == ReadBytes(bytes, 4) IN IF ~randomReserves.ok THEN Fail ELSE
    Ok([ randomReserves |-> randomReserves.value ], randomReserves.rest)

ZeroRandomReserves2 ==
    [ randomReserves |-> [i \in 1 .. 4 |-> 0] ]

(* Random Reserves at zero, then each field in turn at the values it is checked at *)
CheckedRandomReserves2 ==
    { ZeroRandomReserves2 }
        \cup { [ZeroRandomReserves2 EXCEPT !.randomReserves = one] : one \in Sample(4) }

(***************************************************************************)
(* Peg Offset: 4 bytes                                                     *)
(***************************************************************************)

PegOffset2 ==
    [ pegOffset : Sample(4) ]

EncodePegOffset2(message) ==
    message.pegOffset

DecodePegOffset2(bytes) ==
    LET pegOffset == ReadBytes(bytes, 4) IN IF ~pegOffset.ok THEN Fail ELSE
    Ok([ pegOffset |-> pegOffset.value ], pegOffset.rest)

ZeroPegOffset2 ==
    [ pegOffset |-> [i \in 1 .. 4 |-> 0] ]

(* Peg Offset at zero, then each field in turn at the values it is checked at *)
CheckedPegOffset2 ==
    { ZeroPegOffset2 }
        \cup { [ZeroPegOffset2 EXCEPT !.pegOffset = one] : one \in Sample(4) }

(***************************************************************************)
(* Discretion Price: 8 bytes                                               *)
(***************************************************************************)

DiscretionPrice2 ==
    [ discretionPrice : Sample(8) ]

EncodeDiscretionPrice2(message) ==
    message.discretionPrice

DecodeDiscretionPrice2(bytes) ==
    LET discretionPrice == ReadBytes(bytes, 8) IN IF ~discretionPrice.ok THEN Fail ELSE
    Ok([ discretionPrice |-> discretionPrice.value ], discretionPrice.rest)

ZeroDiscretionPrice2 ==
    [ discretionPrice |-> [i \in 1 .. 8 |-> 0] ]

(* Discretion Price at zero, then each field in turn at the values it is checked at *)
CheckedDiscretionPrice2 ==
    { ZeroDiscretionPrice2 }
        \cup { [ZeroDiscretionPrice2 EXCEPT !.discretionPrice = one] : one \in Sample(8) }

(***************************************************************************)
(* Discretion Price Type: 1 bytes                                          *)
(***************************************************************************)

DiscretionPriceType2 ==
    [ discretionPriceType : Sample(1) ]

EncodeDiscretionPriceType2(message) ==
    message.discretionPriceType

DecodeDiscretionPriceType2(bytes) ==
    LET discretionPriceType == ReadBytes(bytes, 1) IN IF ~discretionPriceType.ok THEN Fail ELSE
    Ok([ discretionPriceType |-> discretionPriceType.value ], discretionPriceType.rest)

ZeroDiscretionPriceType2 ==
    [ discretionPriceType |-> [i \in 1 .. 1 |-> 0] ]

(* Discretion Price Type at zero, then each field in turn at the values it is checked at *)
CheckedDiscretionPriceType2 ==
    { ZeroDiscretionPriceType2 }
        \cup { [ZeroDiscretionPriceType2 EXCEPT !.discretionPriceType = one] : one \in Sample(1) }

(***************************************************************************)
(* Discretion Peg Offset: 4 bytes                                          *)
(***************************************************************************)

DiscretionPegOffset2 ==
    [ discretionPegOffset : Sample(4) ]

EncodeDiscretionPegOffset2(message) ==
    message.discretionPegOffset

DecodeDiscretionPegOffset2(bytes) ==
    LET discretionPegOffset == ReadBytes(bytes, 4) IN IF ~discretionPegOffset.ok THEN Fail ELSE
    Ok([ discretionPegOffset |-> discretionPegOffset.value ], discretionPegOffset.rest)

ZeroDiscretionPegOffset2 ==
    [ discretionPegOffset |-> [i \in 1 .. 4 |-> 0] ]

(* Discretion Peg Offset at zero, then each field in turn at the values it is checked at *)
CheckedDiscretionPegOffset2 ==
    { ZeroDiscretionPegOffset2 }
        \cup { [ZeroDiscretionPegOffset2 EXCEPT !.discretionPegOffset = one] : one \in Sample(4) }

(***************************************************************************)
(* Shares Located: 1 bytes                                                 *)
(***************************************************************************)

SharesLocated2 ==
    [ sharesLocated : Sample(1) ]

EncodeSharesLocated2(message) ==
    message.sharesLocated

DecodeSharesLocated2(bytes) ==
    LET sharesLocated == ReadBytes(bytes, 1) IN IF ~sharesLocated.ok THEN Fail ELSE
    Ok([ sharesLocated |-> sharesLocated.value ], sharesLocated.rest)

ZeroSharesLocated2 ==
    [ sharesLocated |-> [i \in 1 .. 1 |-> 0] ]

(* Shares Located at zero, then each field in turn at the values it is checked at *)
CheckedSharesLocated2 ==
    { ZeroSharesLocated2 }
        \cup { [ZeroSharesLocated2 EXCEPT !.sharesLocated = one] : one \in Sample(1) }

(***************************************************************************)
(* Locate Broker: 4 bytes                                                  *)
(***************************************************************************)

LocateBroker2 ==
    [ locateBroker : Sample(4) ]

EncodeLocateBroker2(message) ==
    message.locateBroker

DecodeLocateBroker2(bytes) ==
    LET locateBroker == ReadBytes(bytes, 4) IN IF ~locateBroker.ok THEN Fail ELSE
    Ok([ locateBroker |-> locateBroker.value ], locateBroker.rest)

ZeroLocateBroker2 ==
    [ locateBroker |-> [i \in 1 .. 4 |-> 0] ]

(* Locate Broker at zero, then each field in turn at the values it is checked at *)
CheckedLocateBroker2 ==
    { ZeroLocateBroker2 }
        \cup { [ZeroLocateBroker2 EXCEPT !.locateBroker = one] : one \in Sample(4) }

(***************************************************************************)
(* User Ref Idx: 1 bytes                                                   *)
(***************************************************************************)

UserRefIdx2 ==
    [ userRefIdx : Sample(1) ]

EncodeUserRefIdx2(message) ==
    message.userRefIdx

DecodeUserRefIdx2(bytes) ==
    LET userRefIdx == ReadBytes(bytes, 1) IN IF ~userRefIdx.ok THEN Fail ELSE
    Ok([ userRefIdx |-> userRefIdx.value ], userRefIdx.rest)

ZeroUserRefIdx2 ==
    [ userRefIdx |-> [i \in 1 .. 1 |-> 0] ]

(* User Ref Idx at zero, then each field in turn at the values it is checked at *)
CheckedUserRefIdx2 ==
    { ZeroUserRefIdx2 }
        \cup { [ZeroUserRefIdx2 EXCEPT !.userRefIdx = one] : one \in Sample(1) }

(***************************************************************************)
(* Side: 1 bytes                                                           *)
(***************************************************************************)

Side ==
    [ side : Sample(1) ]

EncodeSide(message) ==
    message.side

DecodeSide(bytes) ==
    LET side == ReadBytes(bytes, 1) IN IF ~side.ok THEN Fail ELSE
    Ok([ side |-> side.value ], side.rest)

ZeroSide ==
    [ side |-> [i \in 1 .. 1 |-> 0] ]

(* Side at zero, then each field in turn at the values it is checked at *)
CheckedSide ==
    { ZeroSide }
        \cup { [ZeroSide EXCEPT !.side = one] : one \in Sample(1) }

(***************************************************************************)
(* Aiq Strategy: 1 bytes                                                   *)
(***************************************************************************)

AiqStrategy2 ==
    [ aiqStrategy : Sample(1) ]

EncodeAiqStrategy2(message) ==
    message.aiqStrategy

DecodeAiqStrategy2(bytes) ==
    LET aiqStrategy == ReadBytes(bytes, 1) IN IF ~aiqStrategy.ok THEN Fail ELSE
    Ok([ aiqStrategy |-> aiqStrategy.value ], aiqStrategy.rest)

ZeroAiqStrategy2 ==
    [ aiqStrategy |-> [i \in 1 .. 1 |-> 0] ]

(* Aiq Strategy at zero, then each field in turn at the values it is checked at *)
CheckedAiqStrategy2 ==
    { ZeroAiqStrategy2 }
        \cup { [ZeroAiqStrategy2 EXCEPT !.aiqStrategy = one] : one \in Sample(1) }

(***************************************************************************)
(* Aiq Group Id: 2 bytes                                                   *)
(***************************************************************************)

AiqGroupId2 ==
    [ aiqGroupId : Sample(2) ]

EncodeAiqGroupId2(message) ==
    message.aiqGroupId

DecodeAiqGroupId2(bytes) ==
    LET aiqGroupId == ReadBytes(bytes, 2) IN IF ~aiqGroupId.ok THEN Fail ELSE
    Ok([ aiqGroupId |-> aiqGroupId.value ], aiqGroupId.rest)

ZeroAiqGroupId2 ==
    [ aiqGroupId |-> [i \in 1 .. 2 |-> 0] ]

(* Aiq Group Id at zero, then each field in turn at the values it is checked at *)
CheckedAiqGroupId2 ==
    { ZeroAiqGroupId2 }
        \cup { [ZeroAiqGroupId2 EXCEPT !.aiqGroupId = one] : one \in Sample(2) }

(***************************************************************************)
(* Replace Order Optional Value, selected by Replace Order Optional Field  *)
(***************************************************************************)

MinQtyCode2 == 3  \* 0x03
MaxFloorCode2 == 5  \* 0x05
PriceTypeCode2 == 6  \* 0x06
PostOnlyCode2 == 12  \* 0x0c
ExpireTimeCode2 == 15  \* 0x0f
TradeNowCode2 == 16  \* 0x10
HandleInstCode2 == 17  \* 0x11
RandomReservesCode2 == 13  \* 0x0d
PegOffsetCode2 == 7  \* 0x07
DiscretionPriceCode2 == 9  \* 0x09
DiscretionPriceTypeCode2 == 10  \* 0x0a
DiscretionPegOffsetCode2 == 11  \* 0x0b
SharesLocatedCode2 == 25  \* 0x19
LocateBrokerCode2 == 26  \* 0x1a
UserRefIdxCode2 == 28  \* 0x1c
SideCode == 27  \* 0x1b
AiqStrategyCode2 == 29  \* 0x1d
AiqGroupIdCode2 == 30  \* 0x1e

ReplaceOrderOptionalValue ==
    [ tag : {MinQtyCode2}, body : MinQty2 ]
        \cup [ tag : {MaxFloorCode2}, body : MaxFloor2 ]
        \cup [ tag : {PriceTypeCode2}, body : PriceType2 ]
        \cup [ tag : {PostOnlyCode2}, body : PostOnly2 ]
        \cup [ tag : {ExpireTimeCode2}, body : ExpireTime2 ]
        \cup [ tag : {TradeNowCode2}, body : TradeNow2 ]
        \cup [ tag : {HandleInstCode2}, body : HandleInst2 ]
        \cup [ tag : {RandomReservesCode2}, body : RandomReserves2 ]
        \cup [ tag : {PegOffsetCode2}, body : PegOffset2 ]
        \cup [ tag : {DiscretionPriceCode2}, body : DiscretionPrice2 ]
        \cup [ tag : {DiscretionPriceTypeCode2}, body : DiscretionPriceType2 ]
        \cup [ tag : {DiscretionPegOffsetCode2}, body : DiscretionPegOffset2 ]
        \cup [ tag : {SharesLocatedCode2}, body : SharesLocated2 ]
        \cup [ tag : {LocateBrokerCode2}, body : LocateBroker2 ]
        \cup [ tag : {UserRefIdxCode2}, body : UserRefIdx2 ]
        \cup [ tag : {SideCode}, body : Side ]
        \cup [ tag : {AiqStrategyCode2}, body : AiqStrategy2 ]
        \cup [ tag : {AiqGroupIdCode2}, body : AiqGroupId2 ]

EncodeReplaceOrderOptionalValue(message) ==
    CASE message.tag = MinQtyCode2 -> EncodeMinQty2(message.body)
      [] message.tag = MaxFloorCode2 -> EncodeMaxFloor2(message.body)
      [] message.tag = PriceTypeCode2 -> EncodePriceType2(message.body)
      [] message.tag = PostOnlyCode2 -> EncodePostOnly2(message.body)
      [] message.tag = ExpireTimeCode2 -> EncodeExpireTime2(message.body)
      [] message.tag = TradeNowCode2 -> EncodeTradeNow2(message.body)
      [] message.tag = HandleInstCode2 -> EncodeHandleInst2(message.body)
      [] message.tag = RandomReservesCode2 -> EncodeRandomReserves2(message.body)
      [] message.tag = PegOffsetCode2 -> EncodePegOffset2(message.body)
      [] message.tag = DiscretionPriceCode2 -> EncodeDiscretionPrice2(message.body)
      [] message.tag = DiscretionPriceTypeCode2 -> EncodeDiscretionPriceType2(message.body)
      [] message.tag = DiscretionPegOffsetCode2 -> EncodeDiscretionPegOffset2(message.body)
      [] message.tag = SharesLocatedCode2 -> EncodeSharesLocated2(message.body)
      [] message.tag = LocateBrokerCode2 -> EncodeLocateBroker2(message.body)
      [] message.tag = UserRefIdxCode2 -> EncodeUserRefIdx2(message.body)
      [] message.tag = SideCode -> EncodeSide(message.body)
      [] message.tag = AiqStrategyCode2 -> EncodeAiqStrategy2(message.body)
      [] message.tag = AiqGroupIdCode2 -> EncodeAiqGroupId2(message.body)

DecodeReplaceOrderOptionalValue(tag, bytes) ==
    LET read ==
            CASE tag = MinQtyCode2 -> DecodeMinQty2(bytes)
              [] tag = MaxFloorCode2 -> DecodeMaxFloor2(bytes)
              [] tag = PriceTypeCode2 -> DecodePriceType2(bytes)
              [] tag = PostOnlyCode2 -> DecodePostOnly2(bytes)
              [] tag = ExpireTimeCode2 -> DecodeExpireTime2(bytes)
              [] tag = TradeNowCode2 -> DecodeTradeNow2(bytes)
              [] tag = HandleInstCode2 -> DecodeHandleInst2(bytes)
              [] tag = RandomReservesCode2 -> DecodeRandomReserves2(bytes)
              [] tag = PegOffsetCode2 -> DecodePegOffset2(bytes)
              [] tag = DiscretionPriceCode2 -> DecodeDiscretionPrice2(bytes)
              [] tag = DiscretionPriceTypeCode2 -> DecodeDiscretionPriceType2(bytes)
              [] tag = DiscretionPegOffsetCode2 -> DecodeDiscretionPegOffset2(bytes)
              [] tag = SharesLocatedCode2 -> DecodeSharesLocated2(bytes)
              [] tag = LocateBrokerCode2 -> DecodeLocateBroker2(bytes)
              [] tag = UserRefIdxCode2 -> DecodeUserRefIdx2(bytes)
              [] tag = SideCode -> DecodeSide(bytes)
              [] tag = AiqStrategyCode2 -> DecodeAiqStrategy2(bytes)
              [] tag = AiqGroupIdCode2 -> DecodeAiqGroupId2(bytes)
              [] OTHER -> Fail
    IN  IF ~read.ok THEN Fail ELSE Ok([tag |-> tag, body |-> read.value], read.rest)

ZeroReplaceOrderOptionalValue == [tag |-> MinQtyCode2, body |-> ZeroMinQty2]

(* Each Replace Order Optional Value in turn, at the values the message it names is checked at *)
CheckedReplaceOrderOptionalValue ==
    { [tag |-> MinQtyCode2, body |-> one] : one \in CheckedMinQty2 }
        \cup { [tag |-> MaxFloorCode2, body |-> one] : one \in CheckedMaxFloor2 }
        \cup { [tag |-> PriceTypeCode2, body |-> one] : one \in CheckedPriceType2 }
        \cup { [tag |-> PostOnlyCode2, body |-> one] : one \in CheckedPostOnly2 }
        \cup { [tag |-> ExpireTimeCode2, body |-> one] : one \in CheckedExpireTime2 }
        \cup { [tag |-> TradeNowCode2, body |-> one] : one \in CheckedTradeNow2 }
        \cup { [tag |-> HandleInstCode2, body |-> one] : one \in CheckedHandleInst2 }
        \cup { [tag |-> RandomReservesCode2, body |-> one] : one \in CheckedRandomReserves2 }
        \cup { [tag |-> PegOffsetCode2, body |-> one] : one \in CheckedPegOffset2 }
        \cup { [tag |-> DiscretionPriceCode2, body |-> one] : one \in CheckedDiscretionPrice2 }
        \cup { [tag |-> DiscretionPriceTypeCode2, body |-> one] : one \in CheckedDiscretionPriceType2 }
        \cup { [tag |-> DiscretionPegOffsetCode2, body |-> one] : one \in CheckedDiscretionPegOffset2 }
        \cup { [tag |-> SharesLocatedCode2, body |-> one] : one \in CheckedSharesLocated2 }
        \cup { [tag |-> LocateBrokerCode2, body |-> one] : one \in CheckedLocateBroker2 }
        \cup { [tag |-> UserRefIdxCode2, body |-> one] : one \in CheckedUserRefIdx2 }
        \cup { [tag |-> SideCode, body |-> one] : one \in CheckedSide }
        \cup { [tag |-> AiqStrategyCode2, body |-> one] : one \in CheckedAiqStrategy2 }
        \cup { [tag |-> AiqGroupIdCode2, body |-> one] : one \in CheckedAiqGroupId2 }

(***************************************************************************)
(* Replace Order Appendage, framed by Optional Field Length                *)
(***************************************************************************)

ReplaceOrderAppendage ==
    [ replaceOrderOptionalValue : ReplaceOrderOptionalValue ]

EncodeReplaceOrderAppendageBody(message) ==
    EncodeUIntBE(message.replaceOrderOptionalValue.tag, 1)
        \o EncodeReplaceOrderOptionalValue(message.replaceOrderOptionalValue)

(* Optional Field Length counts the bytes it frames, so it is written from them *)
EncodeReplaceOrderAppendage(message) ==
    LET body == EncodeReplaceOrderAppendageBody(message)
    IN  EncodeUIntBE(Len(body), 1) \o body

DecodeReplaceOrderAppendageBody(bytes) ==
    LET replaceOrderOptionalField == ReadUIntBE(bytes, 1) IN IF ~replaceOrderOptionalField.ok THEN Fail ELSE
    LET replaceOrderOptionalValue == DecodeReplaceOrderOptionalValue(replaceOrderOptionalField.value, replaceOrderOptionalField.rest) IN IF ~replaceOrderOptionalValue.ok THEN Fail ELSE
    Ok([ replaceOrderOptionalValue |-> replaceOrderOptionalValue.value ], replaceOrderOptionalValue.rest)

DecodeReplaceOrderAppendage(bytes) ==
    LET length == ReadUIntBE(bytes, 1) IN IF ~length.ok THEN Fail ELSE
    IF Len(length.rest) < length.value THEN Fail ELSE
    LET framed == SubSeq(length.rest, 1, length.value)
        beyond == SubSeq(length.rest, length.value + 1, Len(length.rest))
        body   == DecodeReplaceOrderAppendageBody(framed)
    IN  IF ~body.ok \/ body.rest # << >> THEN Fail ELSE
    Ok(body.value, beyond)

ZeroReplaceOrderAppendage ==
    [ replaceOrderOptionalValue |-> ZeroReplaceOrderOptionalValue ]

(* Replace Order Appendage at zero, then each field in turn at the values it is checked at *)
CheckedReplaceOrderAppendage ==
    { ZeroReplaceOrderAppendage }
        \cup { [ZeroReplaceOrderAppendage EXCEPT !.replaceOrderOptionalValue = one] : one \in CheckedReplaceOrderOptionalValue }

(* A run of Replace Order Appendage, written one after another *)
RECURSIVE EncodeReplaceOrderAppendageList(_)
EncodeReplaceOrderAppendageList(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeReplaceOrderAppendage(Head(messages)) \o EncodeReplaceOrderAppendageList(Tail(messages))

(* As many Replace Order Appendage as the bytes hold, which is what its payload rule states. *)
(* Each one takes bytes off the reader, so the run ends where the data does. *)
RECURSIVE ReadReplaceOrderAppendageAll(_)
ReadReplaceOrderAppendageAll(bytes) ==
    IF bytes = << >>
    THEN Ok(<< >>, << >>)
    ELSE LET one == DecodeReplaceOrderAppendage(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadReplaceOrderAppendageAll(one.rest)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Replace Order Appendage of each kind, for the lists that carry them *)
OneReplaceOrderAppendage ==
    { [ZeroReplaceOrderAppendage EXCEPT !.replaceOrderOptionalValue = [tag |-> MinQtyCode2, body |-> ZeroMinQty2]],
      [ZeroReplaceOrderAppendage EXCEPT !.replaceOrderOptionalValue = [tag |-> MaxFloorCode2, body |-> ZeroMaxFloor2]],
      [ZeroReplaceOrderAppendage EXCEPT !.replaceOrderOptionalValue = [tag |-> PriceTypeCode2, body |-> ZeroPriceType2]],
      [ZeroReplaceOrderAppendage EXCEPT !.replaceOrderOptionalValue = [tag |-> PostOnlyCode2, body |-> ZeroPostOnly2]],
      [ZeroReplaceOrderAppendage EXCEPT !.replaceOrderOptionalValue = [tag |-> ExpireTimeCode2, body |-> ZeroExpireTime2]],
      [ZeroReplaceOrderAppendage EXCEPT !.replaceOrderOptionalValue = [tag |-> TradeNowCode2, body |-> ZeroTradeNow2]],
      [ZeroReplaceOrderAppendage EXCEPT !.replaceOrderOptionalValue = [tag |-> HandleInstCode2, body |-> ZeroHandleInst2]],
      [ZeroReplaceOrderAppendage EXCEPT !.replaceOrderOptionalValue = [tag |-> RandomReservesCode2, body |-> ZeroRandomReserves2]],
      [ZeroReplaceOrderAppendage EXCEPT !.replaceOrderOptionalValue = [tag |-> PegOffsetCode2, body |-> ZeroPegOffset2]],
      [ZeroReplaceOrderAppendage EXCEPT !.replaceOrderOptionalValue = [tag |-> DiscretionPriceCode2, body |-> ZeroDiscretionPrice2]],
      [ZeroReplaceOrderAppendage EXCEPT !.replaceOrderOptionalValue = [tag |-> DiscretionPriceTypeCode2, body |-> ZeroDiscretionPriceType2]],
      [ZeroReplaceOrderAppendage EXCEPT !.replaceOrderOptionalValue = [tag |-> DiscretionPegOffsetCode2, body |-> ZeroDiscretionPegOffset2]],
      [ZeroReplaceOrderAppendage EXCEPT !.replaceOrderOptionalValue = [tag |-> SharesLocatedCode2, body |-> ZeroSharesLocated2]],
      [ZeroReplaceOrderAppendage EXCEPT !.replaceOrderOptionalValue = [tag |-> LocateBrokerCode2, body |-> ZeroLocateBroker2]],
      [ZeroReplaceOrderAppendage EXCEPT !.replaceOrderOptionalValue = [tag |-> UserRefIdxCode2, body |-> ZeroUserRefIdx2]],
      [ZeroReplaceOrderAppendage EXCEPT !.replaceOrderOptionalValue = [tag |-> SideCode, body |-> ZeroSide]],
      [ZeroReplaceOrderAppendage EXCEPT !.replaceOrderOptionalValue = [tag |-> AiqStrategyCode2, body |-> ZeroAiqStrategy2]],
      [ZeroReplaceOrderAppendage EXCEPT !.replaceOrderOptionalValue = [tag |-> AiqGroupIdCode2, body |-> ZeroAiqGroupId2]] }

(***************************************************************************)
(* Replace Order Message                                                   *)
(***************************************************************************)

ReplaceOrderMessage ==
    [ origUserRefNum              : Sample(4),
      userRefNum                  : Sample(4),
      quantity                    : Sample(4),
      price                       : Sample(8),
      timeInForce                 : Sample(1),
      display                     : Sample(1),
      interMarketSweepEligibility : Sample(1),
      clordid                     : Sample(14),
      replaceOrderAppendage       : SampleLists(OneReplaceOrderAppendage) ]

EncodeReplaceOrderMessage(message) ==
    LET payload == EncodeReplaceOrderAppendageList(message.replaceOrderAppendage)
    IN  message.origUserRefNum
            \o message.userRefNum
            \o message.quantity
            \o message.price
            \o message.timeInForce
            \o message.display
            \o message.interMarketSweepEligibility
            \o message.clordid
            \o EncodeUIntBE(Len(payload), 2)
            \o payload

DecodeReplaceOrderMessage(bytes) ==
    LET origUserRefNum == ReadBytes(bytes, 4) IN IF ~origUserRefNum.ok THEN Fail ELSE
    LET userRefNum == ReadBytes(origUserRefNum.rest, 4) IN IF ~userRefNum.ok THEN Fail ELSE
    LET quantity == ReadBytes(userRefNum.rest, 4) IN IF ~quantity.ok THEN Fail ELSE
    LET price == ReadBytes(quantity.rest, 8) IN IF ~price.ok THEN Fail ELSE
    LET timeInForce == ReadBytes(price.rest, 1) IN IF ~timeInForce.ok THEN Fail ELSE
    LET display == ReadBytes(timeInForce.rest, 1) IN IF ~display.ok THEN Fail ELSE
    LET interMarketSweepEligibility == ReadBytes(display.rest, 1) IN IF ~interMarketSweepEligibility.ok THEN Fail ELSE
    LET clordid == ReadBytes(interMarketSweepEligibility.rest, 14) IN IF ~clordid.ok THEN Fail ELSE
    LET appendageLength == ReadUIntBE(clordid.rest, 2) IN IF ~appendageLength.ok THEN Fail ELSE
    IF Len(appendageLength.rest) < appendageLength.value THEN Fail ELSE
    LET framed == SubSeq(appendageLength.rest, 1, appendageLength.value)
        beyond == SubSeq(appendageLength.rest, appendageLength.value + 1, Len(appendageLength.rest))
        replaceOrderAppendage == ReadReplaceOrderAppendageAll(framed)
    IN  IF ~replaceOrderAppendage.ok \/ replaceOrderAppendage.rest # << >> THEN Fail ELSE
    Ok([ origUserRefNum              |-> origUserRefNum.value,
         userRefNum                  |-> userRefNum.value,
         quantity                    |-> quantity.value,
         price                       |-> price.value,
         timeInForce                 |-> timeInForce.value,
         display                     |-> display.value,
         interMarketSweepEligibility |-> interMarketSweepEligibility.value,
         clordid                     |-> clordid.value,
         replaceOrderAppendage       |-> replaceOrderAppendage.value ], beyond)

ZeroReplaceOrderMessage ==
    [ origUserRefNum              |-> [i \in 1 .. 4 |-> 0],
      userRefNum                  |-> [i \in 1 .. 4 |-> 0],
      quantity                    |-> [i \in 1 .. 4 |-> 0],
      price                       |-> [i \in 1 .. 8 |-> 0],
      timeInForce                 |-> [i \in 1 .. 1 |-> 0],
      display                     |-> [i \in 1 .. 1 |-> 0],
      interMarketSweepEligibility |-> [i \in 1 .. 1 |-> 0],
      clordid                     |-> [i \in 1 .. 14 |-> 0],
      replaceOrderAppendage       |-> << >> ]

(* Replace Order Message at zero, then each field in turn at the values it is checked at *)
CheckedReplaceOrderMessage ==
    { ZeroReplaceOrderMessage }
        \cup { [ZeroReplaceOrderMessage EXCEPT !.origUserRefNum = one] : one \in Sample(4) }
        \cup { [ZeroReplaceOrderMessage EXCEPT !.userRefNum = one] : one \in Sample(4) }
        \cup { [ZeroReplaceOrderMessage EXCEPT !.quantity = one] : one \in Sample(4) }
        \cup { [ZeroReplaceOrderMessage EXCEPT !.price = one] : one \in Sample(8) }
        \cup { [ZeroReplaceOrderMessage EXCEPT !.timeInForce = one] : one \in Sample(1) }
        \cup { [ZeroReplaceOrderMessage EXCEPT !.display = one] : one \in Sample(1) }
        \cup { [ZeroReplaceOrderMessage EXCEPT !.interMarketSweepEligibility = one] : one \in Sample(1) }
        \cup { [ZeroReplaceOrderMessage EXCEPT !.clordid = one] : one \in Sample(14) }
        \cup { [ZeroReplaceOrderMessage EXCEPT !.replaceOrderAppendage = one] : one \in SampleLists(OneReplaceOrderAppendage) }

(***************************************************************************)
(* User Ref Idx: 1 bytes                                                   *)
(***************************************************************************)

UserRefIdx3 ==
    [ userRefIdx : Sample(1) ]

EncodeUserRefIdx3(message) ==
    message.userRefIdx

DecodeUserRefIdx3(bytes) ==
    LET userRefIdx == ReadBytes(bytes, 1) IN IF ~userRefIdx.ok THEN Fail ELSE
    Ok([ userRefIdx |-> userRefIdx.value ], userRefIdx.rest)

ZeroUserRefIdx3 ==
    [ userRefIdx |-> [i \in 1 .. 1 |-> 0] ]

(* User Ref Idx at zero, then each field in turn at the values it is checked at *)
CheckedUserRefIdx3 ==
    { ZeroUserRefIdx3 }
        \cup { [ZeroUserRefIdx3 EXCEPT !.userRefIdx = one] : one \in Sample(1) }

(***************************************************************************)
(* Cancel Order Optional Value, selected by Cancel Order Optional Field    *)
(***************************************************************************)

UserRefIdxCode3 == 28  \* 0x1c

CancelOrderOptionalValue ==
    [ tag : {UserRefIdxCode3}, body : UserRefIdx3 ]

EncodeCancelOrderOptionalValue(message) ==
    CASE message.tag = UserRefIdxCode3 -> EncodeUserRefIdx3(message.body)

DecodeCancelOrderOptionalValue(tag, bytes) ==
    LET read ==
            CASE tag = UserRefIdxCode3 -> DecodeUserRefIdx3(bytes)
              [] OTHER -> Fail
    IN  IF ~read.ok THEN Fail ELSE Ok([tag |-> tag, body |-> read.value], read.rest)

ZeroCancelOrderOptionalValue == [tag |-> UserRefIdxCode3, body |-> ZeroUserRefIdx3]

(* Each Cancel Order Optional Value in turn, at the values the message it names is checked at *)
CheckedCancelOrderOptionalValue ==
    { [tag |-> UserRefIdxCode3, body |-> one] : one \in CheckedUserRefIdx3 }

(***************************************************************************)
(* Cancel Order Appendage, framed by Optional Field Length                 *)
(***************************************************************************)

CancelOrderAppendage ==
    [ cancelOrderOptionalValue : CancelOrderOptionalValue ]

EncodeCancelOrderAppendageBody(message) ==
    EncodeUIntBE(message.cancelOrderOptionalValue.tag, 1)
        \o EncodeCancelOrderOptionalValue(message.cancelOrderOptionalValue)

(* Optional Field Length counts the bytes it frames, so it is written from them *)
EncodeCancelOrderAppendage(message) ==
    LET body == EncodeCancelOrderAppendageBody(message)
    IN  EncodeUIntBE(Len(body), 1) \o body

DecodeCancelOrderAppendageBody(bytes) ==
    LET cancelOrderOptionalField == ReadUIntBE(bytes, 1) IN IF ~cancelOrderOptionalField.ok THEN Fail ELSE
    LET cancelOrderOptionalValue == DecodeCancelOrderOptionalValue(cancelOrderOptionalField.value, cancelOrderOptionalField.rest) IN IF ~cancelOrderOptionalValue.ok THEN Fail ELSE
    Ok([ cancelOrderOptionalValue |-> cancelOrderOptionalValue.value ], cancelOrderOptionalValue.rest)

DecodeCancelOrderAppendage(bytes) ==
    LET length == ReadUIntBE(bytes, 1) IN IF ~length.ok THEN Fail ELSE
    IF Len(length.rest) < length.value THEN Fail ELSE
    LET framed == SubSeq(length.rest, 1, length.value)
        beyond == SubSeq(length.rest, length.value + 1, Len(length.rest))
        body   == DecodeCancelOrderAppendageBody(framed)
    IN  IF ~body.ok \/ body.rest # << >> THEN Fail ELSE
    Ok(body.value, beyond)

ZeroCancelOrderAppendage ==
    [ cancelOrderOptionalValue |-> ZeroCancelOrderOptionalValue ]

(* Cancel Order Appendage at zero, then each field in turn at the values it is checked at *)
CheckedCancelOrderAppendage ==
    { ZeroCancelOrderAppendage }
        \cup { [ZeroCancelOrderAppendage EXCEPT !.cancelOrderOptionalValue = one] : one \in CheckedCancelOrderOptionalValue }

(* A run of Cancel Order Appendage, written one after another *)
RECURSIVE EncodeCancelOrderAppendageList(_)
EncodeCancelOrderAppendageList(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeCancelOrderAppendage(Head(messages)) \o EncodeCancelOrderAppendageList(Tail(messages))

(* As many Cancel Order Appendage as the bytes hold, which is what its payload rule states. *)
(* Each one takes bytes off the reader, so the run ends where the data does. *)
RECURSIVE ReadCancelOrderAppendageAll(_)
ReadCancelOrderAppendageAll(bytes) ==
    IF bytes = << >>
    THEN Ok(<< >>, << >>)
    ELSE LET one == DecodeCancelOrderAppendage(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadCancelOrderAppendageAll(one.rest)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Cancel Order Appendage of each kind, for the lists that carry them *)
OneCancelOrderAppendage ==
    { [ZeroCancelOrderAppendage EXCEPT !.cancelOrderOptionalValue = [tag |-> UserRefIdxCode3, body |-> ZeroUserRefIdx3]] }

(***************************************************************************)
(* Cancel Order Message                                                    *)
(***************************************************************************)

CancelOrderMessageTail ==
    [ cancelOrderAppendage : SampleLists(OneCancelOrderAppendage) ]

EncodeCancelOrderMessageTail(message) ==
    LET payload == EncodeCancelOrderAppendageList(message.cancelOrderAppendage)
    IN  EncodeUIntBE(Len(payload), 2)
            \o payload

DecodeCancelOrderMessageTail(bytes) ==
    LET appendageLength == ReadUIntBE(bytes, 2) IN IF ~appendageLength.ok THEN Fail ELSE
    IF Len(appendageLength.rest) < appendageLength.value THEN Fail ELSE
    LET framed == SubSeq(appendageLength.rest, 1, appendageLength.value)
        beyond == SubSeq(appendageLength.rest, appendageLength.value + 1, Len(appendageLength.rest))
        cancelOrderAppendage == ReadCancelOrderAppendageAll(framed)
    IN  IF ~cancelOrderAppendage.ok \/ cancelOrderAppendage.rest # << >> THEN Fail ELSE
    Ok([ cancelOrderAppendage |-> cancelOrderAppendage.value ], beyond)

ZeroCancelOrderMessageTail ==
    [ cancelOrderAppendage |-> << >> ]

(* Cancel Order Message at zero, then each field in turn at the values it is checked at *)
CheckedCancelOrderMessageTail ==
    { ZeroCancelOrderMessageTail }
        \cup { [ZeroCancelOrderMessageTail EXCEPT !.cancelOrderAppendage = one] : one \in SampleLists(OneCancelOrderAppendage) }

(* Cancel Order Message runs on only when bytes remain, so it is there or it is not *)
WithoutCancelOrderMessageTail == [there |-> FALSE, value |-> ZeroCancelOrderMessageTail]

MaybeCancelOrderMessageTail ==
    { WithoutCancelOrderMessageTail }
        \cup { [there |-> TRUE, value |-> one] : one \in CheckedCancelOrderMessageTail }

ReadCancelOrderMessageTailMaybe(bytes) ==
    IF bytes = << >> THEN Ok(WithoutCancelOrderMessageTail, << >>)
    ELSE LET one == DecodeCancelOrderMessageTail(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE Ok([there |-> TRUE, value |-> one.value], one.rest)

(***************************************************************************)
(* Cancel Order Message                                                    *)
(***************************************************************************)

CancelOrderMessage ==
    [ userRefNum             : Sample(4),
      quantity               : Sample(4),
      cancelOrderMessageTail : MaybeCancelOrderMessageTail ]

EncodeCancelOrderMessage(message) ==
    message.userRefNum
        \o message.quantity
        \o IF message.cancelOrderMessageTail.there THEN EncodeCancelOrderMessageTail(message.cancelOrderMessageTail.value) ELSE << >>

DecodeCancelOrderMessage(bytes) ==
    LET userRefNum == ReadBytes(bytes, 4) IN IF ~userRefNum.ok THEN Fail ELSE
    LET quantity == ReadBytes(userRefNum.rest, 4) IN IF ~quantity.ok THEN Fail ELSE
    LET cancelOrderMessageTail == ReadCancelOrderMessageTailMaybe(quantity.rest) IN IF ~cancelOrderMessageTail.ok THEN Fail ELSE
    Ok([ userRefNum             |-> userRefNum.value,
         quantity               |-> quantity.value,
         cancelOrderMessageTail |-> cancelOrderMessageTail.value ], cancelOrderMessageTail.rest)

ZeroCancelOrderMessage ==
    [ userRefNum             |-> [i \in 1 .. 4 |-> 0],
      quantity               |-> [i \in 1 .. 4 |-> 0],
      cancelOrderMessageTail |-> WithoutCancelOrderMessageTail ]

(* Cancel Order Message at zero, then each field in turn at the values it is checked at *)
CheckedCancelOrderMessage ==
    { ZeroCancelOrderMessage }
        \cup { [ZeroCancelOrderMessage EXCEPT !.userRefNum = one] : one \in Sample(4) }
        \cup { [ZeroCancelOrderMessage EXCEPT !.quantity = one] : one \in Sample(4) }
        \cup { [ZeroCancelOrderMessage EXCEPT !.cancelOrderMessageTail = one] : one \in MaybeCancelOrderMessageTail }

(***************************************************************************)
(* User Ref Idx: 1 bytes                                                   *)
(***************************************************************************)

UserRefIdx4 ==
    [ userRefIdx : Sample(1) ]

EncodeUserRefIdx4(message) ==
    message.userRefIdx

DecodeUserRefIdx4(bytes) ==
    LET userRefIdx == ReadBytes(bytes, 1) IN IF ~userRefIdx.ok THEN Fail ELSE
    Ok([ userRefIdx |-> userRefIdx.value ], userRefIdx.rest)

ZeroUserRefIdx4 ==
    [ userRefIdx |-> [i \in 1 .. 1 |-> 0] ]

(* User Ref Idx at zero, then each field in turn at the values it is checked at *)
CheckedUserRefIdx4 ==
    { ZeroUserRefIdx4 }
        \cup { [ZeroUserRefIdx4 EXCEPT !.userRefIdx = one] : one \in Sample(1) }

(***************************************************************************)
(* Shares Located: 1 bytes                                                 *)
(***************************************************************************)

SharesLocated3 ==
    [ sharesLocated : Sample(1) ]

EncodeSharesLocated3(message) ==
    message.sharesLocated

DecodeSharesLocated3(bytes) ==
    LET sharesLocated == ReadBytes(bytes, 1) IN IF ~sharesLocated.ok THEN Fail ELSE
    Ok([ sharesLocated |-> sharesLocated.value ], sharesLocated.rest)

ZeroSharesLocated3 ==
    [ sharesLocated |-> [i \in 1 .. 1 |-> 0] ]

(* Shares Located at zero, then each field in turn at the values it is checked at *)
CheckedSharesLocated3 ==
    { ZeroSharesLocated3 }
        \cup { [ZeroSharesLocated3 EXCEPT !.sharesLocated = one] : one \in Sample(1) }

(***************************************************************************)
(* Locate Broker: 4 bytes                                                  *)
(***************************************************************************)

LocateBroker3 ==
    [ locateBroker : Sample(4) ]

EncodeLocateBroker3(message) ==
    message.locateBroker

DecodeLocateBroker3(bytes) ==
    LET locateBroker == ReadBytes(bytes, 4) IN IF ~locateBroker.ok THEN Fail ELSE
    Ok([ locateBroker |-> locateBroker.value ], locateBroker.rest)

ZeroLocateBroker3 ==
    [ locateBroker |-> [i \in 1 .. 4 |-> 0] ]

(* Locate Broker at zero, then each field in turn at the values it is checked at *)
CheckedLocateBroker3 ==
    { ZeroLocateBroker3 }
        \cup { [ZeroLocateBroker3 EXCEPT !.locateBroker = one] : one \in Sample(4) }

(***************************************************************************)
(* Modify Order Optional Value, selected by Modify Order Optional Field    *)
(***************************************************************************)

UserRefIdxCode4 == 28  \* 0x1c
SharesLocatedCode3 == 25  \* 0x19
LocateBrokerCode3 == 26  \* 0x1a

ModifyOrderOptionalValue ==
    [ tag : {UserRefIdxCode4}, body : UserRefIdx4 ]
        \cup [ tag : {SharesLocatedCode3}, body : SharesLocated3 ]
        \cup [ tag : {LocateBrokerCode3}, body : LocateBroker3 ]

EncodeModifyOrderOptionalValue(message) ==
    CASE message.tag = UserRefIdxCode4 -> EncodeUserRefIdx4(message.body)
      [] message.tag = SharesLocatedCode3 -> EncodeSharesLocated3(message.body)
      [] message.tag = LocateBrokerCode3 -> EncodeLocateBroker3(message.body)

DecodeModifyOrderOptionalValue(tag, bytes) ==
    LET read ==
            CASE tag = UserRefIdxCode4 -> DecodeUserRefIdx4(bytes)
              [] tag = SharesLocatedCode3 -> DecodeSharesLocated3(bytes)
              [] tag = LocateBrokerCode3 -> DecodeLocateBroker3(bytes)
              [] OTHER -> Fail
    IN  IF ~read.ok THEN Fail ELSE Ok([tag |-> tag, body |-> read.value], read.rest)

ZeroModifyOrderOptionalValue == [tag |-> UserRefIdxCode4, body |-> ZeroUserRefIdx4]

(* Each Modify Order Optional Value in turn, at the values the message it names is checked at *)
CheckedModifyOrderOptionalValue ==
    { [tag |-> UserRefIdxCode4, body |-> one] : one \in CheckedUserRefIdx4 }
        \cup { [tag |-> SharesLocatedCode3, body |-> one] : one \in CheckedSharesLocated3 }
        \cup { [tag |-> LocateBrokerCode3, body |-> one] : one \in CheckedLocateBroker3 }

(***************************************************************************)
(* Modify Order Appendage, framed by Optional Field Length                 *)
(***************************************************************************)

ModifyOrderAppendage ==
    [ modifyOrderOptionalValue : ModifyOrderOptionalValue ]

EncodeModifyOrderAppendageBody(message) ==
    EncodeUIntBE(message.modifyOrderOptionalValue.tag, 1)
        \o EncodeModifyOrderOptionalValue(message.modifyOrderOptionalValue)

(* Optional Field Length counts the bytes it frames, so it is written from them *)
EncodeModifyOrderAppendage(message) ==
    LET body == EncodeModifyOrderAppendageBody(message)
    IN  EncodeUIntBE(Len(body), 1) \o body

DecodeModifyOrderAppendageBody(bytes) ==
    LET modifyOrderOptionalField == ReadUIntBE(bytes, 1) IN IF ~modifyOrderOptionalField.ok THEN Fail ELSE
    LET modifyOrderOptionalValue == DecodeModifyOrderOptionalValue(modifyOrderOptionalField.value, modifyOrderOptionalField.rest) IN IF ~modifyOrderOptionalValue.ok THEN Fail ELSE
    Ok([ modifyOrderOptionalValue |-> modifyOrderOptionalValue.value ], modifyOrderOptionalValue.rest)

DecodeModifyOrderAppendage(bytes) ==
    LET length == ReadUIntBE(bytes, 1) IN IF ~length.ok THEN Fail ELSE
    IF Len(length.rest) < length.value THEN Fail ELSE
    LET framed == SubSeq(length.rest, 1, length.value)
        beyond == SubSeq(length.rest, length.value + 1, Len(length.rest))
        body   == DecodeModifyOrderAppendageBody(framed)
    IN  IF ~body.ok \/ body.rest # << >> THEN Fail ELSE
    Ok(body.value, beyond)

ZeroModifyOrderAppendage ==
    [ modifyOrderOptionalValue |-> ZeroModifyOrderOptionalValue ]

(* Modify Order Appendage at zero, then each field in turn at the values it is checked at *)
CheckedModifyOrderAppendage ==
    { ZeroModifyOrderAppendage }
        \cup { [ZeroModifyOrderAppendage EXCEPT !.modifyOrderOptionalValue = one] : one \in CheckedModifyOrderOptionalValue }

(* A run of Modify Order Appendage, written one after another *)
RECURSIVE EncodeModifyOrderAppendageList(_)
EncodeModifyOrderAppendageList(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeModifyOrderAppendage(Head(messages)) \o EncodeModifyOrderAppendageList(Tail(messages))

(* As many Modify Order Appendage as the bytes hold, which is what its payload rule states. *)
(* Each one takes bytes off the reader, so the run ends where the data does. *)
RECURSIVE ReadModifyOrderAppendageAll(_)
ReadModifyOrderAppendageAll(bytes) ==
    IF bytes = << >>
    THEN Ok(<< >>, << >>)
    ELSE LET one == DecodeModifyOrderAppendage(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadModifyOrderAppendageAll(one.rest)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Modify Order Appendage of each kind, for the lists that carry them *)
OneModifyOrderAppendage ==
    { [ZeroModifyOrderAppendage EXCEPT !.modifyOrderOptionalValue = [tag |-> UserRefIdxCode4, body |-> ZeroUserRefIdx4]],
      [ZeroModifyOrderAppendage EXCEPT !.modifyOrderOptionalValue = [tag |-> SharesLocatedCode3, body |-> ZeroSharesLocated3]],
      [ZeroModifyOrderAppendage EXCEPT !.modifyOrderOptionalValue = [tag |-> LocateBrokerCode3, body |-> ZeroLocateBroker3]] }

(***************************************************************************)
(* Modify Order Message                                                    *)
(***************************************************************************)

ModifyOrderMessageTail ==
    [ modifyOrderAppendage : SampleLists(OneModifyOrderAppendage) ]

EncodeModifyOrderMessageTail(message) ==
    LET payload == EncodeModifyOrderAppendageList(message.modifyOrderAppendage)
    IN  EncodeUIntBE(Len(payload), 2)
            \o payload

DecodeModifyOrderMessageTail(bytes) ==
    LET appendageLength == ReadUIntBE(bytes, 2) IN IF ~appendageLength.ok THEN Fail ELSE
    IF Len(appendageLength.rest) < appendageLength.value THEN Fail ELSE
    LET framed == SubSeq(appendageLength.rest, 1, appendageLength.value)
        beyond == SubSeq(appendageLength.rest, appendageLength.value + 1, Len(appendageLength.rest))
        modifyOrderAppendage == ReadModifyOrderAppendageAll(framed)
    IN  IF ~modifyOrderAppendage.ok \/ modifyOrderAppendage.rest # << >> THEN Fail ELSE
    Ok([ modifyOrderAppendage |-> modifyOrderAppendage.value ], beyond)

ZeroModifyOrderMessageTail ==
    [ modifyOrderAppendage |-> << >> ]

(* Modify Order Message at zero, then each field in turn at the values it is checked at *)
CheckedModifyOrderMessageTail ==
    { ZeroModifyOrderMessageTail }
        \cup { [ZeroModifyOrderMessageTail EXCEPT !.modifyOrderAppendage = one] : one \in SampleLists(OneModifyOrderAppendage) }

(* Modify Order Message runs on only when bytes remain, so it is there or it is not *)
WithoutModifyOrderMessageTail == [there |-> FALSE, value |-> ZeroModifyOrderMessageTail]

MaybeModifyOrderMessageTail ==
    { WithoutModifyOrderMessageTail }
        \cup { [there |-> TRUE, value |-> one] : one \in CheckedModifyOrderMessageTail }

ReadModifyOrderMessageTailMaybe(bytes) ==
    IF bytes = << >> THEN Ok(WithoutModifyOrderMessageTail, << >>)
    ELSE LET one == DecodeModifyOrderMessageTail(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE Ok([there |-> TRUE, value |-> one.value], one.rest)

(***************************************************************************)
(* Modify Order Message                                                    *)
(***************************************************************************)

ModifyOrderMessage ==
    [ userRefNum             : Sample(4),
      side                   : Sample(1),
      quantity               : Sample(4),
      modifyOrderMessageTail : MaybeModifyOrderMessageTail ]

EncodeModifyOrderMessage(message) ==
    message.userRefNum
        \o message.side
        \o message.quantity
        \o IF message.modifyOrderMessageTail.there THEN EncodeModifyOrderMessageTail(message.modifyOrderMessageTail.value) ELSE << >>

DecodeModifyOrderMessage(bytes) ==
    LET userRefNum == ReadBytes(bytes, 4) IN IF ~userRefNum.ok THEN Fail ELSE
    LET side == ReadBytes(userRefNum.rest, 1) IN IF ~side.ok THEN Fail ELSE
    LET quantity == ReadBytes(side.rest, 4) IN IF ~quantity.ok THEN Fail ELSE
    LET modifyOrderMessageTail == ReadModifyOrderMessageTailMaybe(quantity.rest) IN IF ~modifyOrderMessageTail.ok THEN Fail ELSE
    Ok([ userRefNum             |-> userRefNum.value,
         side                   |-> side.value,
         quantity               |-> quantity.value,
         modifyOrderMessageTail |-> modifyOrderMessageTail.value ], modifyOrderMessageTail.rest)

ZeroModifyOrderMessage ==
    [ userRefNum             |-> [i \in 1 .. 4 |-> 0],
      side                   |-> [i \in 1 .. 1 |-> 0],
      quantity               |-> [i \in 1 .. 4 |-> 0],
      modifyOrderMessageTail |-> WithoutModifyOrderMessageTail ]

(* Modify Order Message at zero, then each field in turn at the values it is checked at *)
CheckedModifyOrderMessage ==
    { ZeroModifyOrderMessage }
        \cup { [ZeroModifyOrderMessage EXCEPT !.userRefNum = one] : one \in Sample(4) }
        \cup { [ZeroModifyOrderMessage EXCEPT !.side = one] : one \in Sample(1) }
        \cup { [ZeroModifyOrderMessage EXCEPT !.quantity = one] : one \in Sample(4) }
        \cup { [ZeroModifyOrderMessage EXCEPT !.modifyOrderMessageTail = one] : one \in MaybeModifyOrderMessageTail }

(***************************************************************************)
(* User Ref Idx: 1 bytes                                                   *)
(***************************************************************************)

UserRefIdx5 ==
    [ userRefIdx : Sample(1) ]

EncodeUserRefIdx5(message) ==
    message.userRefIdx

DecodeUserRefIdx5(bytes) ==
    LET userRefIdx == ReadBytes(bytes, 1) IN IF ~userRefIdx.ok THEN Fail ELSE
    Ok([ userRefIdx |-> userRefIdx.value ], userRefIdx.rest)

ZeroUserRefIdx5 ==
    [ userRefIdx |-> [i \in 1 .. 1 |-> 0] ]

(* User Ref Idx at zero, then each field in turn at the values it is checked at *)
CheckedUserRefIdx5 ==
    { ZeroUserRefIdx5 }
        \cup { [ZeroUserRefIdx5 EXCEPT !.userRefIdx = one] : one \in Sample(1) }

(***************************************************************************)
(* Account Query Optional Value, selected by Account Query Optional Field  *)
(***************************************************************************)

UserRefIdxCode5 == 28  \* 0x1c

AccountQueryOptionalValue ==
    [ tag : {UserRefIdxCode5}, body : UserRefIdx5 ]

EncodeAccountQueryOptionalValue(message) ==
    CASE message.tag = UserRefIdxCode5 -> EncodeUserRefIdx5(message.body)

DecodeAccountQueryOptionalValue(tag, bytes) ==
    LET read ==
            CASE tag = UserRefIdxCode5 -> DecodeUserRefIdx5(bytes)
              [] OTHER -> Fail
    IN  IF ~read.ok THEN Fail ELSE Ok([tag |-> tag, body |-> read.value], read.rest)

ZeroAccountQueryOptionalValue == [tag |-> UserRefIdxCode5, body |-> ZeroUserRefIdx5]

(* Each Account Query Optional Value in turn, at the values the message it names is checked at *)
CheckedAccountQueryOptionalValue ==
    { [tag |-> UserRefIdxCode5, body |-> one] : one \in CheckedUserRefIdx5 }

(***************************************************************************)
(* Account Query Appendage, framed by Optional Field Length                *)
(***************************************************************************)

AccountQueryAppendage ==
    [ accountQueryOptionalValue : AccountQueryOptionalValue ]

EncodeAccountQueryAppendageBody(message) ==
    EncodeUIntBE(message.accountQueryOptionalValue.tag, 1)
        \o EncodeAccountQueryOptionalValue(message.accountQueryOptionalValue)

(* Optional Field Length counts the bytes it frames, so it is written from them *)
EncodeAccountQueryAppendage(message) ==
    LET body == EncodeAccountQueryAppendageBody(message)
    IN  EncodeUIntBE(Len(body), 1) \o body

DecodeAccountQueryAppendageBody(bytes) ==
    LET accountQueryOptionalField == ReadUIntBE(bytes, 1) IN IF ~accountQueryOptionalField.ok THEN Fail ELSE
    LET accountQueryOptionalValue == DecodeAccountQueryOptionalValue(accountQueryOptionalField.value, accountQueryOptionalField.rest) IN IF ~accountQueryOptionalValue.ok THEN Fail ELSE
    Ok([ accountQueryOptionalValue |-> accountQueryOptionalValue.value ], accountQueryOptionalValue.rest)

DecodeAccountQueryAppendage(bytes) ==
    LET length == ReadUIntBE(bytes, 1) IN IF ~length.ok THEN Fail ELSE
    IF Len(length.rest) < length.value THEN Fail ELSE
    LET framed == SubSeq(length.rest, 1, length.value)
        beyond == SubSeq(length.rest, length.value + 1, Len(length.rest))
        body   == DecodeAccountQueryAppendageBody(framed)
    IN  IF ~body.ok \/ body.rest # << >> THEN Fail ELSE
    Ok(body.value, beyond)

ZeroAccountQueryAppendage ==
    [ accountQueryOptionalValue |-> ZeroAccountQueryOptionalValue ]

(* Account Query Appendage at zero, then each field in turn at the values it is checked at *)
CheckedAccountQueryAppendage ==
    { ZeroAccountQueryAppendage }
        \cup { [ZeroAccountQueryAppendage EXCEPT !.accountQueryOptionalValue = one] : one \in CheckedAccountQueryOptionalValue }

(* A run of Account Query Appendage, written one after another *)
RECURSIVE EncodeAccountQueryAppendageList(_)
EncodeAccountQueryAppendageList(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeAccountQueryAppendage(Head(messages)) \o EncodeAccountQueryAppendageList(Tail(messages))

(* As many Account Query Appendage as the bytes hold, which is what its payload rule states. *)
(* Each one takes bytes off the reader, so the run ends where the data does. *)
RECURSIVE ReadAccountQueryAppendageAll(_)
ReadAccountQueryAppendageAll(bytes) ==
    IF bytes = << >>
    THEN Ok(<< >>, << >>)
    ELSE LET one == DecodeAccountQueryAppendage(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadAccountQueryAppendageAll(one.rest)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Account Query Appendage of each kind, for the lists that carry them *)
OneAccountQueryAppendage ==
    { [ZeroAccountQueryAppendage EXCEPT !.accountQueryOptionalValue = [tag |-> UserRefIdxCode5, body |-> ZeroUserRefIdx5]] }

(***************************************************************************)
(* Account Query Message                                                   *)
(***************************************************************************)

AccountQueryMessageTail ==
    [ accountQueryAppendage : SampleLists(OneAccountQueryAppendage) ]

EncodeAccountQueryMessageTail(message) ==
    LET payload == EncodeAccountQueryAppendageList(message.accountQueryAppendage)
    IN  EncodeUIntBE(Len(payload), 2)
            \o payload

DecodeAccountQueryMessageTail(bytes) ==
    LET appendageLength == ReadUIntBE(bytes, 2) IN IF ~appendageLength.ok THEN Fail ELSE
    IF Len(appendageLength.rest) < appendageLength.value THEN Fail ELSE
    LET framed == SubSeq(appendageLength.rest, 1, appendageLength.value)
        beyond == SubSeq(appendageLength.rest, appendageLength.value + 1, Len(appendageLength.rest))
        accountQueryAppendage == ReadAccountQueryAppendageAll(framed)
    IN  IF ~accountQueryAppendage.ok \/ accountQueryAppendage.rest # << >> THEN Fail ELSE
    Ok([ accountQueryAppendage |-> accountQueryAppendage.value ], beyond)

ZeroAccountQueryMessageTail ==
    [ accountQueryAppendage |-> << >> ]

(* Account Query Message at zero, then each field in turn at the values it is checked at *)
CheckedAccountQueryMessageTail ==
    { ZeroAccountQueryMessageTail }
        \cup { [ZeroAccountQueryMessageTail EXCEPT !.accountQueryAppendage = one] : one \in SampleLists(OneAccountQueryAppendage) }

(* Account Query Message runs on only when bytes remain, so it is there or it is not *)
WithoutAccountQueryMessageTail == [there |-> FALSE, value |-> ZeroAccountQueryMessageTail]

MaybeAccountQueryMessageTail ==
    { WithoutAccountQueryMessageTail }
        \cup { [there |-> TRUE, value |-> one] : one \in CheckedAccountQueryMessageTail }

ReadAccountQueryMessageTailMaybe(bytes) ==
    IF bytes = << >> THEN Ok(WithoutAccountQueryMessageTail, << >>)
    ELSE LET one == DecodeAccountQueryMessageTail(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE Ok([there |-> TRUE, value |-> one.value], one.rest)

(***************************************************************************)
(* Account Query Message                                                   *)
(***************************************************************************)

AccountQueryMessage ==
    [ accountQueryMessageTail : MaybeAccountQueryMessageTail ]

EncodeAccountQueryMessage(message) ==
    IF message.accountQueryMessageTail.there THEN EncodeAccountQueryMessageTail(message.accountQueryMessageTail.value) ELSE << >>

DecodeAccountQueryMessage(bytes) ==
    LET accountQueryMessageTail == ReadAccountQueryMessageTailMaybe(bytes) IN IF ~accountQueryMessageTail.ok THEN Fail ELSE
    Ok([ accountQueryMessageTail |-> accountQueryMessageTail.value ], accountQueryMessageTail.rest)

ZeroAccountQueryMessage ==
    [ accountQueryMessageTail |-> WithoutAccountQueryMessageTail ]

(* Account Query Message at zero, then each field in turn at the values it is checked at *)
CheckedAccountQueryMessage ==
    { ZeroAccountQueryMessage }
        \cup { [ZeroAccountQueryMessage EXCEPT !.accountQueryMessageTail = one] : one \in MaybeAccountQueryMessageTail }

(***************************************************************************)
(* Side: 1 bytes                                                           *)
(***************************************************************************)

Side2 ==
    [ side : Sample(1) ]

EncodeSide2(message) ==
    message.side

DecodeSide2(bytes) ==
    LET side == ReadBytes(bytes, 1) IN IF ~side.ok THEN Fail ELSE
    Ok([ side |-> side.value ], side.rest)

ZeroSide2 ==
    [ side |-> [i \in 1 .. 1 |-> 0] ]

(* Side at zero, then each field in turn at the values it is checked at *)
CheckedSide2 ==
    { ZeroSide2 }
        \cup { [ZeroSide2 EXCEPT !.side = one] : one \in Sample(1) }

(***************************************************************************)
(* Group Id: 2 bytes                                                       *)
(***************************************************************************)

GroupId2 ==
    [ groupId : Sample(2) ]

EncodeGroupId2(message) ==
    message.groupId

DecodeGroupId2(bytes) ==
    LET groupId == ReadBytes(bytes, 2) IN IF ~groupId.ok THEN Fail ELSE
    Ok([ groupId |-> groupId.value ], groupId.rest)

ZeroGroupId2 ==
    [ groupId |-> [i \in 1 .. 2 |-> 0] ]

(* Group Id at zero, then each field in turn at the values it is checked at *)
CheckedGroupId2 ==
    { ZeroGroupId2 }
        \cup { [ZeroGroupId2 EXCEPT !.groupId = one] : one \in Sample(2) }

(***************************************************************************)
(* User Ref Idx: 1 bytes                                                   *)
(***************************************************************************)

UserRefIdx6 ==
    [ userRefIdx : Sample(1) ]

EncodeUserRefIdx6(message) ==
    message.userRefIdx

DecodeUserRefIdx6(bytes) ==
    LET userRefIdx == ReadBytes(bytes, 1) IN IF ~userRefIdx.ok THEN Fail ELSE
    Ok([ userRefIdx |-> userRefIdx.value ], userRefIdx.rest)

ZeroUserRefIdx6 ==
    [ userRefIdx |-> [i \in 1 .. 1 |-> 0] ]

(* User Ref Idx at zero, then each field in turn at the values it is checked at *)
CheckedUserRefIdx6 ==
    { ZeroUserRefIdx6 }
        \cup { [ZeroUserRefIdx6 EXCEPT !.userRefIdx = one] : one \in Sample(1) }

(***************************************************************************)
(* Mass Cancel Request Optional Value, selected by Mass Cancel Request     *)
(* Optional Field                                                          *)
(***************************************************************************)

SideCode2 == 27  \* 0x1b
GroupIdCode2 == 24  \* 0x18
UserRefIdxCode6 == 28  \* 0x1c

MassCancelRequestOptionalValue ==
    [ tag : {SideCode2}, body : Side2 ]
        \cup [ tag : {GroupIdCode2}, body : GroupId2 ]
        \cup [ tag : {UserRefIdxCode6}, body : UserRefIdx6 ]

EncodeMassCancelRequestOptionalValue(message) ==
    CASE message.tag = SideCode2 -> EncodeSide2(message.body)
      [] message.tag = GroupIdCode2 -> EncodeGroupId2(message.body)
      [] message.tag = UserRefIdxCode6 -> EncodeUserRefIdx6(message.body)

DecodeMassCancelRequestOptionalValue(tag, bytes) ==
    LET read ==
            CASE tag = SideCode2 -> DecodeSide2(bytes)
              [] tag = GroupIdCode2 -> DecodeGroupId2(bytes)
              [] tag = UserRefIdxCode6 -> DecodeUserRefIdx6(bytes)
              [] OTHER -> Fail
    IN  IF ~read.ok THEN Fail ELSE Ok([tag |-> tag, body |-> read.value], read.rest)

ZeroMassCancelRequestOptionalValue == [tag |-> SideCode2, body |-> ZeroSide2]

(* Each Mass Cancel Request Optional Value in turn, at the values the message it names is checked at *)
CheckedMassCancelRequestOptionalValue ==
    { [tag |-> SideCode2, body |-> one] : one \in CheckedSide2 }
        \cup { [tag |-> GroupIdCode2, body |-> one] : one \in CheckedGroupId2 }
        \cup { [tag |-> UserRefIdxCode6, body |-> one] : one \in CheckedUserRefIdx6 }

(***************************************************************************)
(* Mass Cancel Request Appendage, framed by Optional Field Length          *)
(***************************************************************************)

MassCancelRequestAppendage ==
    [ massCancelRequestOptionalValue : MassCancelRequestOptionalValue ]

EncodeMassCancelRequestAppendageBody(message) ==
    EncodeUIntBE(message.massCancelRequestOptionalValue.tag, 1)
        \o EncodeMassCancelRequestOptionalValue(message.massCancelRequestOptionalValue)

(* Optional Field Length counts the bytes it frames, so it is written from them *)
EncodeMassCancelRequestAppendage(message) ==
    LET body == EncodeMassCancelRequestAppendageBody(message)
    IN  EncodeUIntBE(Len(body), 1) \o body

DecodeMassCancelRequestAppendageBody(bytes) ==
    LET massCancelRequestOptionalField == ReadUIntBE(bytes, 1) IN IF ~massCancelRequestOptionalField.ok THEN Fail ELSE
    LET massCancelRequestOptionalValue == DecodeMassCancelRequestOptionalValue(massCancelRequestOptionalField.value, massCancelRequestOptionalField.rest) IN IF ~massCancelRequestOptionalValue.ok THEN Fail ELSE
    Ok([ massCancelRequestOptionalValue |-> massCancelRequestOptionalValue.value ], massCancelRequestOptionalValue.rest)

DecodeMassCancelRequestAppendage(bytes) ==
    LET length == ReadUIntBE(bytes, 1) IN IF ~length.ok THEN Fail ELSE
    IF Len(length.rest) < length.value THEN Fail ELSE
    LET framed == SubSeq(length.rest, 1, length.value)
        beyond == SubSeq(length.rest, length.value + 1, Len(length.rest))
        body   == DecodeMassCancelRequestAppendageBody(framed)
    IN  IF ~body.ok \/ body.rest # << >> THEN Fail ELSE
    Ok(body.value, beyond)

ZeroMassCancelRequestAppendage ==
    [ massCancelRequestOptionalValue |-> ZeroMassCancelRequestOptionalValue ]

(* Mass Cancel Request Appendage at zero, then each field in turn at the values it is checked at *)
CheckedMassCancelRequestAppendage ==
    { ZeroMassCancelRequestAppendage }
        \cup { [ZeroMassCancelRequestAppendage EXCEPT !.massCancelRequestOptionalValue = one] : one \in CheckedMassCancelRequestOptionalValue }

(* A run of Mass Cancel Request Appendage, written one after another *)
RECURSIVE EncodeMassCancelRequestAppendageList(_)
EncodeMassCancelRequestAppendageList(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeMassCancelRequestAppendage(Head(messages)) \o EncodeMassCancelRequestAppendageList(Tail(messages))

(* As many Mass Cancel Request Appendage as the bytes hold, which is what its payload rule states. *)
(* Each one takes bytes off the reader, so the run ends where the data does. *)
RECURSIVE ReadMassCancelRequestAppendageAll(_)
ReadMassCancelRequestAppendageAll(bytes) ==
    IF bytes = << >>
    THEN Ok(<< >>, << >>)
    ELSE LET one == DecodeMassCancelRequestAppendage(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadMassCancelRequestAppendageAll(one.rest)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Mass Cancel Request Appendage of each kind, for the lists that carry them *)
OneMassCancelRequestAppendage ==
    { [ZeroMassCancelRequestAppendage EXCEPT !.massCancelRequestOptionalValue = [tag |-> SideCode2, body |-> ZeroSide2]],
      [ZeroMassCancelRequestAppendage EXCEPT !.massCancelRequestOptionalValue = [tag |-> GroupIdCode2, body |-> ZeroGroupId2]],
      [ZeroMassCancelRequestAppendage EXCEPT !.massCancelRequestOptionalValue = [tag |-> UserRefIdxCode6, body |-> ZeroUserRefIdx6]] }

(***************************************************************************)
(* Mass Cancel Request Message                                             *)
(***************************************************************************)

MassCancelRequestMessage ==
    [ userRefNum                 : Sample(4),
      firm                       : Sample(4),
      symbol                     : Sample(8),
      massCancelRequestAppendage : SampleLists(OneMassCancelRequestAppendage) ]

EncodeMassCancelRequestMessage(message) ==
    LET payload == EncodeMassCancelRequestAppendageList(message.massCancelRequestAppendage)
    IN  message.userRefNum
            \o message.firm
            \o message.symbol
            \o EncodeUIntBE(Len(payload), 2)
            \o payload

DecodeMassCancelRequestMessage(bytes) ==
    LET userRefNum == ReadBytes(bytes, 4) IN IF ~userRefNum.ok THEN Fail ELSE
    LET firm == ReadBytes(userRefNum.rest, 4) IN IF ~firm.ok THEN Fail ELSE
    LET symbol == ReadBytes(firm.rest, 8) IN IF ~symbol.ok THEN Fail ELSE
    LET appendageLength == ReadUIntBE(symbol.rest, 2) IN IF ~appendageLength.ok THEN Fail ELSE
    IF Len(appendageLength.rest) < appendageLength.value THEN Fail ELSE
    LET framed == SubSeq(appendageLength.rest, 1, appendageLength.value)
        beyond == SubSeq(appendageLength.rest, appendageLength.value + 1, Len(appendageLength.rest))
        massCancelRequestAppendage == ReadMassCancelRequestAppendageAll(framed)
    IN  IF ~massCancelRequestAppendage.ok \/ massCancelRequestAppendage.rest # << >> THEN Fail ELSE
    Ok([ userRefNum                 |-> userRefNum.value,
         firm                       |-> firm.value,
         symbol                     |-> symbol.value,
         massCancelRequestAppendage |-> massCancelRequestAppendage.value ], beyond)

ZeroMassCancelRequestMessage ==
    [ userRefNum                 |-> [i \in 1 .. 4 |-> 0],
      firm                       |-> [i \in 1 .. 4 |-> 0],
      symbol                     |-> [i \in 1 .. 8 |-> 0],
      massCancelRequestAppendage |-> << >> ]

(* Mass Cancel Request Message at zero, then each field in turn at the values it is checked at *)
CheckedMassCancelRequestMessage ==
    { ZeroMassCancelRequestMessage }
        \cup { [ZeroMassCancelRequestMessage EXCEPT !.userRefNum = one] : one \in Sample(4) }
        \cup { [ZeroMassCancelRequestMessage EXCEPT !.firm = one] : one \in Sample(4) }
        \cup { [ZeroMassCancelRequestMessage EXCEPT !.symbol = one] : one \in Sample(8) }
        \cup { [ZeroMassCancelRequestMessage EXCEPT !.massCancelRequestAppendage = one] : one \in SampleLists(OneMassCancelRequestAppendage) }

(***************************************************************************)
(* User Ref Idx: 1 bytes                                                   *)
(***************************************************************************)

UserRefIdx7 ==
    [ userRefIdx : Sample(1) ]

EncodeUserRefIdx7(message) ==
    message.userRefIdx

DecodeUserRefIdx7(bytes) ==
    LET userRefIdx == ReadBytes(bytes, 1) IN IF ~userRefIdx.ok THEN Fail ELSE
    Ok([ userRefIdx |-> userRefIdx.value ], userRefIdx.rest)

ZeroUserRefIdx7 ==
    [ userRefIdx |-> [i \in 1 .. 1 |-> 0] ]

(* User Ref Idx at zero, then each field in turn at the values it is checked at *)
CheckedUserRefIdx7 ==
    { ZeroUserRefIdx7 }
        \cup { [ZeroUserRefIdx7 EXCEPT !.userRefIdx = one] : one \in Sample(1) }

(***************************************************************************)
(* Disable Order Entry Request Optional Value, selected by Disable Order   *)
(* Entry Request Optional Field                                            *)
(***************************************************************************)

UserRefIdxCode7 == 28  \* 0x1c

DisableOrderEntryRequestOptionalValue ==
    [ tag : {UserRefIdxCode7}, body : UserRefIdx7 ]

EncodeDisableOrderEntryRequestOptionalValue(message) ==
    CASE message.tag = UserRefIdxCode7 -> EncodeUserRefIdx7(message.body)

DecodeDisableOrderEntryRequestOptionalValue(tag, bytes) ==
    LET read ==
            CASE tag = UserRefIdxCode7 -> DecodeUserRefIdx7(bytes)
              [] OTHER -> Fail
    IN  IF ~read.ok THEN Fail ELSE Ok([tag |-> tag, body |-> read.value], read.rest)

ZeroDisableOrderEntryRequestOptionalValue == [tag |-> UserRefIdxCode7, body |-> ZeroUserRefIdx7]

(* Each Disable Order Entry Request Optional Value in turn, at the values the message it names is checked at *)
CheckedDisableOrderEntryRequestOptionalValue ==
    { [tag |-> UserRefIdxCode7, body |-> one] : one \in CheckedUserRefIdx7 }

(***************************************************************************)
(* Disable Order Entry Request Appendage, framed by Optional Field Length  *)
(***************************************************************************)

DisableOrderEntryRequestAppendage ==
    [ disableOrderEntryRequestOptionalValue : DisableOrderEntryRequestOptionalValue ]

EncodeDisableOrderEntryRequestAppendageBody(message) ==
    EncodeUIntBE(message.disableOrderEntryRequestOptionalValue.tag, 1)
        \o EncodeDisableOrderEntryRequestOptionalValue(message.disableOrderEntryRequestOptionalValue)

(* Optional Field Length counts the bytes it frames, so it is written from them *)
EncodeDisableOrderEntryRequestAppendage(message) ==
    LET body == EncodeDisableOrderEntryRequestAppendageBody(message)
    IN  EncodeUIntBE(Len(body), 1) \o body

DecodeDisableOrderEntryRequestAppendageBody(bytes) ==
    LET disableOrderEntryRequestOptionalField == ReadUIntBE(bytes, 1) IN IF ~disableOrderEntryRequestOptionalField.ok THEN Fail ELSE
    LET disableOrderEntryRequestOptionalValue == DecodeDisableOrderEntryRequestOptionalValue(disableOrderEntryRequestOptionalField.value, disableOrderEntryRequestOptionalField.rest) IN IF ~disableOrderEntryRequestOptionalValue.ok THEN Fail ELSE
    Ok([ disableOrderEntryRequestOptionalValue |-> disableOrderEntryRequestOptionalValue.value ], disableOrderEntryRequestOptionalValue.rest)

DecodeDisableOrderEntryRequestAppendage(bytes) ==
    LET length == ReadUIntBE(bytes, 1) IN IF ~length.ok THEN Fail ELSE
    IF Len(length.rest) < length.value THEN Fail ELSE
    LET framed == SubSeq(length.rest, 1, length.value)
        beyond == SubSeq(length.rest, length.value + 1, Len(length.rest))
        body   == DecodeDisableOrderEntryRequestAppendageBody(framed)
    IN  IF ~body.ok \/ body.rest # << >> THEN Fail ELSE
    Ok(body.value, beyond)

ZeroDisableOrderEntryRequestAppendage ==
    [ disableOrderEntryRequestOptionalValue |-> ZeroDisableOrderEntryRequestOptionalValue ]

(* Disable Order Entry Request Appendage at zero, then each field in turn at the values it is checked at *)
CheckedDisableOrderEntryRequestAppendage ==
    { ZeroDisableOrderEntryRequestAppendage }
        \cup { [ZeroDisableOrderEntryRequestAppendage EXCEPT !.disableOrderEntryRequestOptionalValue = one] : one \in CheckedDisableOrderEntryRequestOptionalValue }

(* A run of Disable Order Entry Request Appendage, written one after another *)
RECURSIVE EncodeDisableOrderEntryRequestAppendageList(_)
EncodeDisableOrderEntryRequestAppendageList(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeDisableOrderEntryRequestAppendage(Head(messages)) \o EncodeDisableOrderEntryRequestAppendageList(Tail(messages))

(* As many Disable Order Entry Request Appendage as the bytes hold, which is what its payload rule states. *)
(* Each one takes bytes off the reader, so the run ends where the data does. *)
RECURSIVE ReadDisableOrderEntryRequestAppendageAll(_)
ReadDisableOrderEntryRequestAppendageAll(bytes) ==
    IF bytes = << >>
    THEN Ok(<< >>, << >>)
    ELSE LET one == DecodeDisableOrderEntryRequestAppendage(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadDisableOrderEntryRequestAppendageAll(one.rest)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Disable Order Entry Request Appendage of each kind, for the lists that carry them *)
OneDisableOrderEntryRequestAppendage ==
    { [ZeroDisableOrderEntryRequestAppendage EXCEPT !.disableOrderEntryRequestOptionalValue = [tag |-> UserRefIdxCode7, body |-> ZeroUserRefIdx7]] }

(***************************************************************************)
(* Disable Order Entry Request Message                                     *)
(***************************************************************************)

DisableOrderEntryRequestMessage ==
    [ userRefNum                        : Sample(4),
      firm                              : Sample(4),
      disableOrderEntryRequestAppendage : SampleLists(OneDisableOrderEntryRequestAppendage) ]

EncodeDisableOrderEntryRequestMessage(message) ==
    LET payload == EncodeDisableOrderEntryRequestAppendageList(message.disableOrderEntryRequestAppendage)
    IN  message.userRefNum
            \o message.firm
            \o EncodeUIntBE(Len(payload), 2)
            \o payload

DecodeDisableOrderEntryRequestMessage(bytes) ==
    LET userRefNum == ReadBytes(bytes, 4) IN IF ~userRefNum.ok THEN Fail ELSE
    LET firm == ReadBytes(userRefNum.rest, 4) IN IF ~firm.ok THEN Fail ELSE
    LET appendageLength == ReadUIntBE(firm.rest, 2) IN IF ~appendageLength.ok THEN Fail ELSE
    IF Len(appendageLength.rest) < appendageLength.value THEN Fail ELSE
    LET framed == SubSeq(appendageLength.rest, 1, appendageLength.value)
        beyond == SubSeq(appendageLength.rest, appendageLength.value + 1, Len(appendageLength.rest))
        disableOrderEntryRequestAppendage == ReadDisableOrderEntryRequestAppendageAll(framed)
    IN  IF ~disableOrderEntryRequestAppendage.ok \/ disableOrderEntryRequestAppendage.rest # << >> THEN Fail ELSE
    Ok([ userRefNum                        |-> userRefNum.value,
         firm                              |-> firm.value,
         disableOrderEntryRequestAppendage |-> disableOrderEntryRequestAppendage.value ], beyond)

ZeroDisableOrderEntryRequestMessage ==
    [ userRefNum                        |-> [i \in 1 .. 4 |-> 0],
      firm                              |-> [i \in 1 .. 4 |-> 0],
      disableOrderEntryRequestAppendage |-> << >> ]

(* Disable Order Entry Request Message at zero, then each field in turn at the values it is checked at *)
CheckedDisableOrderEntryRequestMessage ==
    { ZeroDisableOrderEntryRequestMessage }
        \cup { [ZeroDisableOrderEntryRequestMessage EXCEPT !.userRefNum = one] : one \in Sample(4) }
        \cup { [ZeroDisableOrderEntryRequestMessage EXCEPT !.firm = one] : one \in Sample(4) }
        \cup { [ZeroDisableOrderEntryRequestMessage EXCEPT !.disableOrderEntryRequestAppendage = one] : one \in SampleLists(OneDisableOrderEntryRequestAppendage) }

(***************************************************************************)
(* User Ref Idx: 1 bytes                                                   *)
(***************************************************************************)

UserRefIdx8 ==
    [ userRefIdx : Sample(1) ]

EncodeUserRefIdx8(message) ==
    message.userRefIdx

DecodeUserRefIdx8(bytes) ==
    LET userRefIdx == ReadBytes(bytes, 1) IN IF ~userRefIdx.ok THEN Fail ELSE
    Ok([ userRefIdx |-> userRefIdx.value ], userRefIdx.rest)

ZeroUserRefIdx8 ==
    [ userRefIdx |-> [i \in 1 .. 1 |-> 0] ]

(* User Ref Idx at zero, then each field in turn at the values it is checked at *)
CheckedUserRefIdx8 ==
    { ZeroUserRefIdx8 }
        \cup { [ZeroUserRefIdx8 EXCEPT !.userRefIdx = one] : one \in Sample(1) }

(***************************************************************************)
(* Enable Order Entry Request Optional Value, selected by Enable Order     *)
(* Entry Request Optional Field                                            *)
(***************************************************************************)

UserRefIdxCode8 == 28  \* 0x1c

EnableOrderEntryRequestOptionalValue ==
    [ tag : {UserRefIdxCode8}, body : UserRefIdx8 ]

EncodeEnableOrderEntryRequestOptionalValue(message) ==
    CASE message.tag = UserRefIdxCode8 -> EncodeUserRefIdx8(message.body)

DecodeEnableOrderEntryRequestOptionalValue(tag, bytes) ==
    LET read ==
            CASE tag = UserRefIdxCode8 -> DecodeUserRefIdx8(bytes)
              [] OTHER -> Fail
    IN  IF ~read.ok THEN Fail ELSE Ok([tag |-> tag, body |-> read.value], read.rest)

ZeroEnableOrderEntryRequestOptionalValue == [tag |-> UserRefIdxCode8, body |-> ZeroUserRefIdx8]

(* Each Enable Order Entry Request Optional Value in turn, at the values the message it names is checked at *)
CheckedEnableOrderEntryRequestOptionalValue ==
    { [tag |-> UserRefIdxCode8, body |-> one] : one \in CheckedUserRefIdx8 }

(***************************************************************************)
(* Enable Order Entry Request Appendage, framed by Optional Field Length   *)
(***************************************************************************)

EnableOrderEntryRequestAppendage ==
    [ enableOrderEntryRequestOptionalValue : EnableOrderEntryRequestOptionalValue ]

EncodeEnableOrderEntryRequestAppendageBody(message) ==
    EncodeUIntBE(message.enableOrderEntryRequestOptionalValue.tag, 1)
        \o EncodeEnableOrderEntryRequestOptionalValue(message.enableOrderEntryRequestOptionalValue)

(* Optional Field Length counts the bytes it frames, so it is written from them *)
EncodeEnableOrderEntryRequestAppendage(message) ==
    LET body == EncodeEnableOrderEntryRequestAppendageBody(message)
    IN  EncodeUIntBE(Len(body), 1) \o body

DecodeEnableOrderEntryRequestAppendageBody(bytes) ==
    LET enableOrderEntryRequestOptionalField == ReadUIntBE(bytes, 1) IN IF ~enableOrderEntryRequestOptionalField.ok THEN Fail ELSE
    LET enableOrderEntryRequestOptionalValue == DecodeEnableOrderEntryRequestOptionalValue(enableOrderEntryRequestOptionalField.value, enableOrderEntryRequestOptionalField.rest) IN IF ~enableOrderEntryRequestOptionalValue.ok THEN Fail ELSE
    Ok([ enableOrderEntryRequestOptionalValue |-> enableOrderEntryRequestOptionalValue.value ], enableOrderEntryRequestOptionalValue.rest)

DecodeEnableOrderEntryRequestAppendage(bytes) ==
    LET length == ReadUIntBE(bytes, 1) IN IF ~length.ok THEN Fail ELSE
    IF Len(length.rest) < length.value THEN Fail ELSE
    LET framed == SubSeq(length.rest, 1, length.value)
        beyond == SubSeq(length.rest, length.value + 1, Len(length.rest))
        body   == DecodeEnableOrderEntryRequestAppendageBody(framed)
    IN  IF ~body.ok \/ body.rest # << >> THEN Fail ELSE
    Ok(body.value, beyond)

ZeroEnableOrderEntryRequestAppendage ==
    [ enableOrderEntryRequestOptionalValue |-> ZeroEnableOrderEntryRequestOptionalValue ]

(* Enable Order Entry Request Appendage at zero, then each field in turn at the values it is checked at *)
CheckedEnableOrderEntryRequestAppendage ==
    { ZeroEnableOrderEntryRequestAppendage }
        \cup { [ZeroEnableOrderEntryRequestAppendage EXCEPT !.enableOrderEntryRequestOptionalValue = one] : one \in CheckedEnableOrderEntryRequestOptionalValue }

(* A run of Enable Order Entry Request Appendage, written one after another *)
RECURSIVE EncodeEnableOrderEntryRequestAppendageList(_)
EncodeEnableOrderEntryRequestAppendageList(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeEnableOrderEntryRequestAppendage(Head(messages)) \o EncodeEnableOrderEntryRequestAppendageList(Tail(messages))

(* As many Enable Order Entry Request Appendage as the bytes hold, which is what its payload rule states. *)
(* Each one takes bytes off the reader, so the run ends where the data does. *)
RECURSIVE ReadEnableOrderEntryRequestAppendageAll(_)
ReadEnableOrderEntryRequestAppendageAll(bytes) ==
    IF bytes = << >>
    THEN Ok(<< >>, << >>)
    ELSE LET one == DecodeEnableOrderEntryRequestAppendage(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadEnableOrderEntryRequestAppendageAll(one.rest)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Enable Order Entry Request Appendage of each kind, for the lists that carry them *)
OneEnableOrderEntryRequestAppendage ==
    { [ZeroEnableOrderEntryRequestAppendage EXCEPT !.enableOrderEntryRequestOptionalValue = [tag |-> UserRefIdxCode8, body |-> ZeroUserRefIdx8]] }

(***************************************************************************)
(* Enable Order Entry Request Message                                      *)
(***************************************************************************)

EnableOrderEntryRequestMessage ==
    [ userRefNum                       : Sample(4),
      firm                             : Sample(4),
      enableOrderEntryRequestAppendage : SampleLists(OneEnableOrderEntryRequestAppendage) ]

EncodeEnableOrderEntryRequestMessage(message) ==
    LET payload == EncodeEnableOrderEntryRequestAppendageList(message.enableOrderEntryRequestAppendage)
    IN  message.userRefNum
            \o message.firm
            \o EncodeUIntBE(Len(payload), 2)
            \o payload

DecodeEnableOrderEntryRequestMessage(bytes) ==
    LET userRefNum == ReadBytes(bytes, 4) IN IF ~userRefNum.ok THEN Fail ELSE
    LET firm == ReadBytes(userRefNum.rest, 4) IN IF ~firm.ok THEN Fail ELSE
    LET appendageLength == ReadUIntBE(firm.rest, 2) IN IF ~appendageLength.ok THEN Fail ELSE
    IF Len(appendageLength.rest) < appendageLength.value THEN Fail ELSE
    LET framed == SubSeq(appendageLength.rest, 1, appendageLength.value)
        beyond == SubSeq(appendageLength.rest, appendageLength.value + 1, Len(appendageLength.rest))
        enableOrderEntryRequestAppendage == ReadEnableOrderEntryRequestAppendageAll(framed)
    IN  IF ~enableOrderEntryRequestAppendage.ok \/ enableOrderEntryRequestAppendage.rest # << >> THEN Fail ELSE
    Ok([ userRefNum                       |-> userRefNum.value,
         firm                             |-> firm.value,
         enableOrderEntryRequestAppendage |-> enableOrderEntryRequestAppendage.value ], beyond)

ZeroEnableOrderEntryRequestMessage ==
    [ userRefNum                       |-> [i \in 1 .. 4 |-> 0],
      firm                             |-> [i \in 1 .. 4 |-> 0],
      enableOrderEntryRequestAppendage |-> << >> ]

(* Enable Order Entry Request Message at zero, then each field in turn at the values it is checked at *)
CheckedEnableOrderEntryRequestMessage ==
    { ZeroEnableOrderEntryRequestMessage }
        \cup { [ZeroEnableOrderEntryRequestMessage EXCEPT !.userRefNum = one] : one \in Sample(4) }
        \cup { [ZeroEnableOrderEntryRequestMessage EXCEPT !.firm = one] : one \in Sample(4) }
        \cup { [ZeroEnableOrderEntryRequestMessage EXCEPT !.enableOrderEntryRequestAppendage = one] : one \in SampleLists(OneEnableOrderEntryRequestAppendage) }

(***************************************************************************)
(* Unsequenced Message, selected by Unsequenced Message Type               *)
(***************************************************************************)

EnterOrderMessageCode == 79  \* "O"
ReplaceOrderMessageCode == 85  \* "U"
CancelOrderMessageCode == 88  \* "X"
ModifyOrderMessageCode == 77  \* "M"
AccountQueryMessageCode == 81  \* "Q"
MassCancelRequestMessageCode == 67  \* "C"
DisableOrderEntryRequestMessageCode == 68  \* "D"
EnableOrderEntryRequestMessageCode == 69  \* "E"

UnsequencedMessage ==
    [ tag : {EnterOrderMessageCode}, body : EnterOrderMessage ]
        \cup [ tag : {ReplaceOrderMessageCode}, body : ReplaceOrderMessage ]
        \cup [ tag : {CancelOrderMessageCode}, body : CancelOrderMessage ]
        \cup [ tag : {ModifyOrderMessageCode}, body : ModifyOrderMessage ]
        \cup [ tag : {AccountQueryMessageCode}, body : AccountQueryMessage ]
        \cup [ tag : {MassCancelRequestMessageCode}, body : MassCancelRequestMessage ]
        \cup [ tag : {DisableOrderEntryRequestMessageCode}, body : DisableOrderEntryRequestMessage ]
        \cup [ tag : {EnableOrderEntryRequestMessageCode}, body : EnableOrderEntryRequestMessage ]

EncodeUnsequencedMessage(message) ==
    CASE message.tag = EnterOrderMessageCode -> EncodeEnterOrderMessage(message.body)
      [] message.tag = ReplaceOrderMessageCode -> EncodeReplaceOrderMessage(message.body)
      [] message.tag = CancelOrderMessageCode -> EncodeCancelOrderMessage(message.body)
      [] message.tag = ModifyOrderMessageCode -> EncodeModifyOrderMessage(message.body)
      [] message.tag = AccountQueryMessageCode -> EncodeAccountQueryMessage(message.body)
      [] message.tag = MassCancelRequestMessageCode -> EncodeMassCancelRequestMessage(message.body)
      [] message.tag = DisableOrderEntryRequestMessageCode -> EncodeDisableOrderEntryRequestMessage(message.body)
      [] message.tag = EnableOrderEntryRequestMessageCode -> EncodeEnableOrderEntryRequestMessage(message.body)

DecodeUnsequencedMessage(tag, bytes) ==
    LET read ==
            CASE tag = EnterOrderMessageCode -> DecodeEnterOrderMessage(bytes)
              [] tag = ReplaceOrderMessageCode -> DecodeReplaceOrderMessage(bytes)
              [] tag = CancelOrderMessageCode -> DecodeCancelOrderMessage(bytes)
              [] tag = ModifyOrderMessageCode -> DecodeModifyOrderMessage(bytes)
              [] tag = AccountQueryMessageCode -> DecodeAccountQueryMessage(bytes)
              [] tag = MassCancelRequestMessageCode -> DecodeMassCancelRequestMessage(bytes)
              [] tag = DisableOrderEntryRequestMessageCode -> DecodeDisableOrderEntryRequestMessage(bytes)
              [] tag = EnableOrderEntryRequestMessageCode -> DecodeEnableOrderEntryRequestMessage(bytes)
              [] OTHER -> Fail
    IN  IF ~read.ok THEN Fail ELSE Ok([tag |-> tag, body |-> read.value], read.rest)

ZeroUnsequencedMessage == [tag |-> EnterOrderMessageCode, body |-> ZeroEnterOrderMessage]

(* Each Unsequenced Message in turn, at the values the message it names is checked at *)
CheckedUnsequencedMessage ==
    { [tag |-> EnterOrderMessageCode, body |-> one] : one \in CheckedEnterOrderMessage }
        \cup { [tag |-> ReplaceOrderMessageCode, body |-> one] : one \in CheckedReplaceOrderMessage }
        \cup { [tag |-> CancelOrderMessageCode, body |-> one] : one \in CheckedCancelOrderMessage }
        \cup { [tag |-> ModifyOrderMessageCode, body |-> one] : one \in CheckedModifyOrderMessage }
        \cup { [tag |-> AccountQueryMessageCode, body |-> one] : one \in CheckedAccountQueryMessage }
        \cup { [tag |-> MassCancelRequestMessageCode, body |-> one] : one \in CheckedMassCancelRequestMessage }
        \cup { [tag |-> DisableOrderEntryRequestMessageCode, body |-> one] : one \in CheckedDisableOrderEntryRequestMessage }
        \cup { [tag |-> EnableOrderEntryRequestMessageCode, body |-> one] : one \in CheckedEnableOrderEntryRequestMessage }

(***************************************************************************)
(* Unsequenced Data Packet                                                 *)
(***************************************************************************)

UnsequencedDataPacket ==
    [ unsequencedMessage : UnsequencedMessage ]

EncodeUnsequencedDataPacket(message) ==
    EncodeUIntBE(message.unsequencedMessage.tag, 1)
        \o EncodeUnsequencedMessage(message.unsequencedMessage)

DecodeUnsequencedDataPacket(bytes) ==
    LET unsequencedMessageType == ReadUIntBE(bytes, 1) IN IF ~unsequencedMessageType.ok THEN Fail ELSE
    LET unsequencedMessage == DecodeUnsequencedMessage(unsequencedMessageType.value, unsequencedMessageType.rest) IN IF ~unsequencedMessage.ok THEN Fail ELSE
    Ok([ unsequencedMessage |-> unsequencedMessage.value ], unsequencedMessage.rest)

ZeroUnsequencedDataPacket ==
    [ unsequencedMessage |-> ZeroUnsequencedMessage ]

(* Unsequenced Data Packet at zero, then each field in turn at the values it is checked at *)
CheckedUnsequencedDataPacket ==
    { ZeroUnsequencedDataPacket }
        \cup { [ZeroUnsequencedDataPacket EXCEPT !.unsequencedMessage = one] : one \in CheckedUnsequencedMessage }

(***************************************************************************)
(* Client Payload, selected by Client Packet Type                          *)
(***************************************************************************)

DebugPacketCode == 43  \* "+"
LoginRequestPacketCode == 76  \* "L"
UnsequencedDataPacketCode == 85  \* "U"
ClientHeartbeatCode == 82  \* "R"
LogoutRequestCode == 79  \* "O"

ClientPayload ==
    [ tag : {DebugPacketCode}, body : DebugPacket ]
        \cup [ tag : {LoginRequestPacketCode}, body : LoginRequestPacket ]
        \cup [ tag : {UnsequencedDataPacketCode}, body : UnsequencedDataPacket ]
        \cup [ tag : {ClientHeartbeatCode}, body : {[empty |-> 0]} ]
        \cup [ tag : {LogoutRequestCode}, body : {[empty |-> 0]} ]

EncodeClientPayload(message) ==
    CASE message.tag = DebugPacketCode -> EncodeDebugPacket(message.body)
      [] message.tag = LoginRequestPacketCode -> EncodeLoginRequestPacket(message.body)
      [] message.tag = UnsequencedDataPacketCode -> EncodeUnsequencedDataPacket(message.body)
      [] message.tag = ClientHeartbeatCode -> << >>
      [] message.tag = LogoutRequestCode -> << >>

DecodeClientPayload(tag, bytes) ==
    LET read ==
            CASE tag = DebugPacketCode -> DecodeDebugPacket(bytes)
              [] tag = LoginRequestPacketCode -> DecodeLoginRequestPacket(bytes)
              [] tag = UnsequencedDataPacketCode -> DecodeUnsequencedDataPacket(bytes)
              [] tag = ClientHeartbeatCode -> Ok([empty |-> 0], bytes)
              [] tag = LogoutRequestCode -> Ok([empty |-> 0], bytes)
              [] OTHER -> Fail
    IN  IF ~read.ok THEN Fail ELSE Ok([tag |-> tag, body |-> read.value], read.rest)

ZeroClientPayload == [tag |-> DebugPacketCode, body |-> ZeroDebugPacket]

(* Each Client Payload in turn, at the values the message it names is checked at *)
CheckedClientPayload ==
    { [tag |-> DebugPacketCode, body |-> one] : one \in CheckedDebugPacket }
        \cup { [tag |-> LoginRequestPacketCode, body |-> one] : one \in CheckedLoginRequestPacket }
        \cup { [tag |-> UnsequencedDataPacketCode, body |-> one] : one \in CheckedUnsequencedDataPacket }
        \cup { [tag |-> ClientHeartbeatCode, body |-> [empty |-> 0]] }
        \cup { [tag |-> LogoutRequestCode, body |-> [empty |-> 0]] }

(***************************************************************************)
(* Client Soup Bin Tcp Packet, framed by Packet Length                     *)
(***************************************************************************)

ClientSoupBinTcpPacket ==
    [ clientPayload : ClientPayload ]

EncodeClientSoupBinTcpPacketBody(message) ==
    EncodeUIntBE(message.clientPayload.tag, 1)
        \o EncodeClientPayload(message.clientPayload)

(* Packet Length counts the bytes it frames, so it is written from them *)
EncodeClientSoupBinTcpPacket(message) ==
    LET body == EncodeClientSoupBinTcpPacketBody(message)
    IN  EncodeUIntBE(Len(body), 2) \o body

DecodeClientSoupBinTcpPacketBody(bytes) ==
    LET clientPacketType == ReadUIntBE(bytes, 1) IN IF ~clientPacketType.ok THEN Fail ELSE
    LET clientPayload == DecodeClientPayload(clientPacketType.value, clientPacketType.rest) IN IF ~clientPayload.ok THEN Fail ELSE
    Ok([ clientPayload |-> clientPayload.value ], clientPayload.rest)

DecodeClientSoupBinTcpPacket(bytes) ==
    LET length == ReadUIntBE(bytes, 2) IN IF ~length.ok THEN Fail ELSE
    IF Len(length.rest) < length.value THEN Fail ELSE
    LET framed == SubSeq(length.rest, 1, length.value)
        beyond == SubSeq(length.rest, length.value + 1, Len(length.rest))
        body   == DecodeClientSoupBinTcpPacketBody(framed)
    IN  IF ~body.ok \/ body.rest # << >> THEN Fail ELSE
    Ok(body.value, beyond)

ZeroClientSoupBinTcpPacket ==
    [ clientPayload |-> ZeroClientPayload ]

(* Client Soup Bin Tcp Packet at zero, then each field in turn at the values it is checked at *)
CheckedClientSoupBinTcpPacket ==
    { ZeroClientSoupBinTcpPacket }
        \cup { [ZeroClientSoupBinTcpPacket EXCEPT !.clientPayload = one] : one \in CheckedClientPayload }

(* A run of Client Soup Bin Tcp Packet, written one after another *)
RECURSIVE EncodeClientSoupBinTcpPacketList(_)
EncodeClientSoupBinTcpPacketList(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeClientSoupBinTcpPacket(Head(messages)) \o EncodeClientSoupBinTcpPacketList(Tail(messages))

(* As many Client Soup Bin Tcp Packet as the bytes hold, which is what its payload rule states. *)
(* Each one takes bytes off the reader, so the run ends where the data does. *)
RECURSIVE ReadClientSoupBinTcpPacketAll(_)
ReadClientSoupBinTcpPacketAll(bytes) ==
    IF bytes = << >>
    THEN Ok(<< >>, << >>)
    ELSE LET one == DecodeClientSoupBinTcpPacket(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadClientSoupBinTcpPacketAll(one.rest)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Client Soup Bin Tcp Packet of each kind, for the lists that carry them *)
OneClientSoupBinTcpPacket ==
    { [ZeroClientSoupBinTcpPacket EXCEPT !.clientPayload = [tag |-> DebugPacketCode, body |-> ZeroDebugPacket]],
      [ZeroClientSoupBinTcpPacket EXCEPT !.clientPayload = [tag |-> LoginRequestPacketCode, body |-> ZeroLoginRequestPacket]],
      [ZeroClientSoupBinTcpPacket EXCEPT !.clientPayload = [tag |-> UnsequencedDataPacketCode, body |-> ZeroUnsequencedDataPacket]],
      [ZeroClientSoupBinTcpPacket EXCEPT !.clientPayload = [tag |-> ClientHeartbeatCode, body |-> [empty |-> 0]]],
      [ZeroClientSoupBinTcpPacket EXCEPT !.clientPayload = [tag |-> LogoutRequestCode, body |-> [empty |-> 0]]] }

(***************************************************************************)
(* Client Packet                                                           *)
(***************************************************************************)

ClientPacket ==
    [ clientSoupBinTcpPacket : SampleLists(OneClientSoupBinTcpPacket) ]

EncodeClientPacket(message) ==
    EncodeClientSoupBinTcpPacketList(message.clientSoupBinTcpPacket)

DecodeClientPacket(bytes) ==
    LET clientSoupBinTcpPacket == ReadClientSoupBinTcpPacketAll(bytes) IN IF ~clientSoupBinTcpPacket.ok THEN Fail ELSE
    Ok([ clientSoupBinTcpPacket |-> clientSoupBinTcpPacket.value ], clientSoupBinTcpPacket.rest)

ZeroClientPacket ==
    [ clientSoupBinTcpPacket |-> << >> ]

(* Client Packet at zero, then each field in turn at the values it is checked at *)
CheckedClientPacket ==
    { ZeroClientPacket }
        \cup { [ZeroClientPacket EXCEPT !.clientSoupBinTcpPacket = one] : one \in SampleLists(OneClientSoupBinTcpPacket) }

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

(* Every Debug Packet decodes back to what was encoded, and leaves nothing over *)
RoundTripDebugPacket ==
    \A message \in CheckedDebugPacket :
        LET read == DecodeDebugPacket(EncodeDebugPacket(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Login Request Packet decodes back to what was encoded, and leaves nothing over *)
RoundTripLoginRequestPacket ==
    \A message \in CheckedLoginRequestPacket :
        LET read == DecodeLoginRequestPacket(EncodeLoginRequestPacket(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Firm decodes back to what was encoded, and leaves nothing over *)
RoundTripFirm ==
    \A message \in CheckedFirm :
        LET read == DecodeFirm(EncodeFirm(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Min Qty decodes back to what was encoded, and leaves nothing over *)
RoundTripMinQty ==
    \A message \in CheckedMinQty :
        LET read == DecodeMinQty(EncodeMinQty(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Customer Type decodes back to what was encoded, and leaves nothing over *)
RoundTripCustomerType ==
    \A message \in CheckedCustomerType :
        LET read == DecodeCustomerType(EncodeCustomerType(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Max Floor decodes back to what was encoded, and leaves nothing over *)
RoundTripMaxFloor ==
    \A message \in CheckedMaxFloor :
        LET read == DecodeMaxFloor(EncodeMaxFloor(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Price Type decodes back to what was encoded, and leaves nothing over *)
RoundTripPriceType ==
    \A message \in CheckedPriceType :
        LET read == DecodePriceType(EncodePriceType(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Peg Offset decodes back to what was encoded, and leaves nothing over *)
RoundTripPegOffset ==
    \A message \in CheckedPegOffset :
        LET read == DecodePegOffset(EncodePegOffset(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Discretion Price decodes back to what was encoded, and leaves nothing over *)
RoundTripDiscretionPrice ==
    \A message \in CheckedDiscretionPrice :
        LET read == DecodeDiscretionPrice(EncodeDiscretionPrice(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Discretion Price Type decodes back to what was encoded, and leaves nothing over *)
RoundTripDiscretionPriceType ==
    \A message \in CheckedDiscretionPriceType :
        LET read == DecodeDiscretionPriceType(EncodeDiscretionPriceType(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Discretion Peg Offset decodes back to what was encoded, and leaves nothing over *)
RoundTripDiscretionPegOffset ==
    \A message \in CheckedDiscretionPegOffset :
        LET read == DecodeDiscretionPegOffset(EncodeDiscretionPegOffset(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Post Only decodes back to what was encoded, and leaves nothing over *)
RoundTripPostOnly ==
    \A message \in CheckedPostOnly :
        LET read == DecodePostOnly(EncodePostOnly(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Random Reserves decodes back to what was encoded, and leaves nothing over *)
RoundTripRandomReserves ==
    \A message \in CheckedRandomReserves :
        LET read == DecodeRandomReserves(EncodeRandomReserves(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Expire Time decodes back to what was encoded, and leaves nothing over *)
RoundTripExpireTime ==
    \A message \in CheckedExpireTime :
        LET read == DecodeExpireTime(EncodeExpireTime(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Trade Now decodes back to what was encoded, and leaves nothing over *)
RoundTripTradeNow ==
    \A message \in CheckedTradeNow :
        LET read == DecodeTradeNow(EncodeTradeNow(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Handle Inst decodes back to what was encoded, and leaves nothing over *)
RoundTripHandleInst ==
    \A message \in CheckedHandleInst :
        LET read == DecodeHandleInst(EncodeHandleInst(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Group Id decodes back to what was encoded, and leaves nothing over *)
RoundTripGroupId ==
    \A message \in CheckedGroupId :
        LET read == DecodeGroupId(EncodeGroupId(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Shares Located decodes back to what was encoded, and leaves nothing over *)
RoundTripSharesLocated ==
    \A message \in CheckedSharesLocated :
        LET read == DecodeSharesLocated(EncodeSharesLocated(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Locate Broker decodes back to what was encoded, and leaves nothing over *)
RoundTripLocateBroker ==
    \A message \in CheckedLocateBroker :
        LET read == DecodeLocateBroker(EncodeLocateBroker(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every User Ref Idx decodes back to what was encoded, and leaves nothing over *)
RoundTripUserRefIdx ==
    \A message \in CheckedUserRefIdx :
        LET read == DecodeUserRefIdx(EncodeUserRefIdx(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Aiq Strategy decodes back to what was encoded, and leaves nothing over *)
RoundTripAiqStrategy ==
    \A message \in CheckedAiqStrategy :
        LET read == DecodeAiqStrategy(EncodeAiqStrategy(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Aiq Group Id decodes back to what was encoded, and leaves nothing over *)
RoundTripAiqGroupId ==
    \A message \in CheckedAiqGroupId :
        LET read == DecodeAiqGroupId(EncodeAiqGroupId(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Enter Order Appendage decodes back to what was encoded, and leaves nothing over *)
RoundTripEnterOrderAppendage ==
    \A message \in CheckedEnterOrderAppendage :
        LET read == DecodeEnterOrderAppendage(EncodeEnterOrderAppendage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Enter Order Message decodes back to what was encoded, and leaves nothing over *)
RoundTripEnterOrderMessage ==
    \A message \in CheckedEnterOrderMessage :
        LET read == DecodeEnterOrderMessage(EncodeEnterOrderMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Min Qty decodes back to what was encoded, and leaves nothing over *)
RoundTripMinQty2 ==
    \A message \in CheckedMinQty2 :
        LET read == DecodeMinQty2(EncodeMinQty2(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Max Floor decodes back to what was encoded, and leaves nothing over *)
RoundTripMaxFloor2 ==
    \A message \in CheckedMaxFloor2 :
        LET read == DecodeMaxFloor2(EncodeMaxFloor2(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Price Type decodes back to what was encoded, and leaves nothing over *)
RoundTripPriceType2 ==
    \A message \in CheckedPriceType2 :
        LET read == DecodePriceType2(EncodePriceType2(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Post Only decodes back to what was encoded, and leaves nothing over *)
RoundTripPostOnly2 ==
    \A message \in CheckedPostOnly2 :
        LET read == DecodePostOnly2(EncodePostOnly2(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Expire Time decodes back to what was encoded, and leaves nothing over *)
RoundTripExpireTime2 ==
    \A message \in CheckedExpireTime2 :
        LET read == DecodeExpireTime2(EncodeExpireTime2(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Trade Now decodes back to what was encoded, and leaves nothing over *)
RoundTripTradeNow2 ==
    \A message \in CheckedTradeNow2 :
        LET read == DecodeTradeNow2(EncodeTradeNow2(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Handle Inst decodes back to what was encoded, and leaves nothing over *)
RoundTripHandleInst2 ==
    \A message \in CheckedHandleInst2 :
        LET read == DecodeHandleInst2(EncodeHandleInst2(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Random Reserves decodes back to what was encoded, and leaves nothing over *)
RoundTripRandomReserves2 ==
    \A message \in CheckedRandomReserves2 :
        LET read == DecodeRandomReserves2(EncodeRandomReserves2(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Peg Offset decodes back to what was encoded, and leaves nothing over *)
RoundTripPegOffset2 ==
    \A message \in CheckedPegOffset2 :
        LET read == DecodePegOffset2(EncodePegOffset2(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Discretion Price decodes back to what was encoded, and leaves nothing over *)
RoundTripDiscretionPrice2 ==
    \A message \in CheckedDiscretionPrice2 :
        LET read == DecodeDiscretionPrice2(EncodeDiscretionPrice2(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Discretion Price Type decodes back to what was encoded, and leaves nothing over *)
RoundTripDiscretionPriceType2 ==
    \A message \in CheckedDiscretionPriceType2 :
        LET read == DecodeDiscretionPriceType2(EncodeDiscretionPriceType2(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Discretion Peg Offset decodes back to what was encoded, and leaves nothing over *)
RoundTripDiscretionPegOffset2 ==
    \A message \in CheckedDiscretionPegOffset2 :
        LET read == DecodeDiscretionPegOffset2(EncodeDiscretionPegOffset2(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Shares Located decodes back to what was encoded, and leaves nothing over *)
RoundTripSharesLocated2 ==
    \A message \in CheckedSharesLocated2 :
        LET read == DecodeSharesLocated2(EncodeSharesLocated2(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Locate Broker decodes back to what was encoded, and leaves nothing over *)
RoundTripLocateBroker2 ==
    \A message \in CheckedLocateBroker2 :
        LET read == DecodeLocateBroker2(EncodeLocateBroker2(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every User Ref Idx decodes back to what was encoded, and leaves nothing over *)
RoundTripUserRefIdx2 ==
    \A message \in CheckedUserRefIdx2 :
        LET read == DecodeUserRefIdx2(EncodeUserRefIdx2(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Side decodes back to what was encoded, and leaves nothing over *)
RoundTripSide ==
    \A message \in CheckedSide :
        LET read == DecodeSide(EncodeSide(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Aiq Strategy decodes back to what was encoded, and leaves nothing over *)
RoundTripAiqStrategy2 ==
    \A message \in CheckedAiqStrategy2 :
        LET read == DecodeAiqStrategy2(EncodeAiqStrategy2(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Aiq Group Id decodes back to what was encoded, and leaves nothing over *)
RoundTripAiqGroupId2 ==
    \A message \in CheckedAiqGroupId2 :
        LET read == DecodeAiqGroupId2(EncodeAiqGroupId2(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Replace Order Appendage decodes back to what was encoded, and leaves nothing over *)
RoundTripReplaceOrderAppendage ==
    \A message \in CheckedReplaceOrderAppendage :
        LET read == DecodeReplaceOrderAppendage(EncodeReplaceOrderAppendage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Replace Order Message decodes back to what was encoded, and leaves nothing over *)
RoundTripReplaceOrderMessage ==
    \A message \in CheckedReplaceOrderMessage :
        LET read == DecodeReplaceOrderMessage(EncodeReplaceOrderMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every User Ref Idx decodes back to what was encoded, and leaves nothing over *)
RoundTripUserRefIdx3 ==
    \A message \in CheckedUserRefIdx3 :
        LET read == DecodeUserRefIdx3(EncodeUserRefIdx3(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Cancel Order Appendage decodes back to what was encoded, and leaves nothing over *)
RoundTripCancelOrderAppendage ==
    \A message \in CheckedCancelOrderAppendage :
        LET read == DecodeCancelOrderAppendage(EncodeCancelOrderAppendage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Cancel Order Message decodes back to what was encoded, and leaves nothing over *)
RoundTripCancelOrderMessageTail ==
    \A message \in CheckedCancelOrderMessageTail :
        LET read == DecodeCancelOrderMessageTail(EncodeCancelOrderMessageTail(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Cancel Order Message decodes back to what was encoded, and leaves nothing over *)
RoundTripCancelOrderMessage ==
    \A message \in CheckedCancelOrderMessage :
        LET read == DecodeCancelOrderMessage(EncodeCancelOrderMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every User Ref Idx decodes back to what was encoded, and leaves nothing over *)
RoundTripUserRefIdx4 ==
    \A message \in CheckedUserRefIdx4 :
        LET read == DecodeUserRefIdx4(EncodeUserRefIdx4(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Shares Located decodes back to what was encoded, and leaves nothing over *)
RoundTripSharesLocated3 ==
    \A message \in CheckedSharesLocated3 :
        LET read == DecodeSharesLocated3(EncodeSharesLocated3(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Locate Broker decodes back to what was encoded, and leaves nothing over *)
RoundTripLocateBroker3 ==
    \A message \in CheckedLocateBroker3 :
        LET read == DecodeLocateBroker3(EncodeLocateBroker3(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Modify Order Appendage decodes back to what was encoded, and leaves nothing over *)
RoundTripModifyOrderAppendage ==
    \A message \in CheckedModifyOrderAppendage :
        LET read == DecodeModifyOrderAppendage(EncodeModifyOrderAppendage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Modify Order Message decodes back to what was encoded, and leaves nothing over *)
RoundTripModifyOrderMessageTail ==
    \A message \in CheckedModifyOrderMessageTail :
        LET read == DecodeModifyOrderMessageTail(EncodeModifyOrderMessageTail(message))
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

(* Every User Ref Idx decodes back to what was encoded, and leaves nothing over *)
RoundTripUserRefIdx5 ==
    \A message \in CheckedUserRefIdx5 :
        LET read == DecodeUserRefIdx5(EncodeUserRefIdx5(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Account Query Appendage decodes back to what was encoded, and leaves nothing over *)
RoundTripAccountQueryAppendage ==
    \A message \in CheckedAccountQueryAppendage :
        LET read == DecodeAccountQueryAppendage(EncodeAccountQueryAppendage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Account Query Message decodes back to what was encoded, and leaves nothing over *)
RoundTripAccountQueryMessageTail ==
    \A message \in CheckedAccountQueryMessageTail :
        LET read == DecodeAccountQueryMessageTail(EncodeAccountQueryMessageTail(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Account Query Message decodes back to what was encoded, and leaves nothing over *)
RoundTripAccountQueryMessage ==
    \A message \in CheckedAccountQueryMessage :
        LET read == DecodeAccountQueryMessage(EncodeAccountQueryMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Side decodes back to what was encoded, and leaves nothing over *)
RoundTripSide2 ==
    \A message \in CheckedSide2 :
        LET read == DecodeSide2(EncodeSide2(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Group Id decodes back to what was encoded, and leaves nothing over *)
RoundTripGroupId2 ==
    \A message \in CheckedGroupId2 :
        LET read == DecodeGroupId2(EncodeGroupId2(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every User Ref Idx decodes back to what was encoded, and leaves nothing over *)
RoundTripUserRefIdx6 ==
    \A message \in CheckedUserRefIdx6 :
        LET read == DecodeUserRefIdx6(EncodeUserRefIdx6(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Mass Cancel Request Appendage decodes back to what was encoded, and leaves nothing over *)
RoundTripMassCancelRequestAppendage ==
    \A message \in CheckedMassCancelRequestAppendage :
        LET read == DecodeMassCancelRequestAppendage(EncodeMassCancelRequestAppendage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Mass Cancel Request Message decodes back to what was encoded, and leaves nothing over *)
RoundTripMassCancelRequestMessage ==
    \A message \in CheckedMassCancelRequestMessage :
        LET read == DecodeMassCancelRequestMessage(EncodeMassCancelRequestMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every User Ref Idx decodes back to what was encoded, and leaves nothing over *)
RoundTripUserRefIdx7 ==
    \A message \in CheckedUserRefIdx7 :
        LET read == DecodeUserRefIdx7(EncodeUserRefIdx7(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Disable Order Entry Request Appendage decodes back to what was encoded, and leaves nothing over *)
RoundTripDisableOrderEntryRequestAppendage ==
    \A message \in CheckedDisableOrderEntryRequestAppendage :
        LET read == DecodeDisableOrderEntryRequestAppendage(EncodeDisableOrderEntryRequestAppendage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Disable Order Entry Request Message decodes back to what was encoded, and leaves nothing over *)
RoundTripDisableOrderEntryRequestMessage ==
    \A message \in CheckedDisableOrderEntryRequestMessage :
        LET read == DecodeDisableOrderEntryRequestMessage(EncodeDisableOrderEntryRequestMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every User Ref Idx decodes back to what was encoded, and leaves nothing over *)
RoundTripUserRefIdx8 ==
    \A message \in CheckedUserRefIdx8 :
        LET read == DecodeUserRefIdx8(EncodeUserRefIdx8(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Enable Order Entry Request Appendage decodes back to what was encoded, and leaves nothing over *)
RoundTripEnableOrderEntryRequestAppendage ==
    \A message \in CheckedEnableOrderEntryRequestAppendage :
        LET read == DecodeEnableOrderEntryRequestAppendage(EncodeEnableOrderEntryRequestAppendage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Enable Order Entry Request Message decodes back to what was encoded, and leaves nothing over *)
RoundTripEnableOrderEntryRequestMessage ==
    \A message \in CheckedEnableOrderEntryRequestMessage :
        LET read == DecodeEnableOrderEntryRequestMessage(EncodeEnableOrderEntryRequestMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Unsequenced Data Packet decodes back to what was encoded, and leaves nothing over *)
RoundTripUnsequencedDataPacket ==
    \A message \in CheckedUnsequencedDataPacket :
        LET read == DecodeUnsequencedDataPacket(EncodeUnsequencedDataPacket(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Client Soup Bin Tcp Packet decodes back to what was encoded, and leaves nothing over *)
RoundTripClientSoupBinTcpPacket ==
    \A message \in CheckedClientSoupBinTcpPacket :
        LET read == DecodeClientSoupBinTcpPacket(EncodeClientSoupBinTcpPacket(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Client Packet decodes back to what was encoded, and leaves nothing over *)
RoundTripClientPacket ==
    \A message \in CheckedClientPacket :
        LET read == DecodeClientPacket(EncodeClientPacket(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* A Enter Order Optional Value is selected by the Enter Order Optional Field it is written under *)
SelectsEnterOrderOptionalValue ==
    \A message \in CheckedEnterOrderOptionalValue :
        LET sent == EncodeEnterOrderOptionalValue(message)
            read == DecodeEnterOrderOptionalValue(message.tag, sent)
        IN  read.ok /\ read.value.tag = message.tag

(* A Replace Order Optional Value is selected by the Replace Order Optional Field it is written under *)
SelectsReplaceOrderOptionalValue ==
    \A message \in CheckedReplaceOrderOptionalValue :
        LET sent == EncodeReplaceOrderOptionalValue(message)
            read == DecodeReplaceOrderOptionalValue(message.tag, sent)
        IN  read.ok /\ read.value.tag = message.tag

(* A Cancel Order Optional Value is selected by the Cancel Order Optional Field it is written under *)
SelectsCancelOrderOptionalValue ==
    \A message \in CheckedCancelOrderOptionalValue :
        LET sent == EncodeCancelOrderOptionalValue(message)
            read == DecodeCancelOrderOptionalValue(message.tag, sent)
        IN  read.ok /\ read.value.tag = message.tag

(* A Modify Order Optional Value is selected by the Modify Order Optional Field it is written under *)
SelectsModifyOrderOptionalValue ==
    \A message \in CheckedModifyOrderOptionalValue :
        LET sent == EncodeModifyOrderOptionalValue(message)
            read == DecodeModifyOrderOptionalValue(message.tag, sent)
        IN  read.ok /\ read.value.tag = message.tag

(* A Account Query Optional Value is selected by the Account Query Optional Field it is written under *)
SelectsAccountQueryOptionalValue ==
    \A message \in CheckedAccountQueryOptionalValue :
        LET sent == EncodeAccountQueryOptionalValue(message)
            read == DecodeAccountQueryOptionalValue(message.tag, sent)
        IN  read.ok /\ read.value.tag = message.tag

(* A Mass Cancel Request Optional Value is selected by the Mass Cancel Request Optional Field it is written under *)
SelectsMassCancelRequestOptionalValue ==
    \A message \in CheckedMassCancelRequestOptionalValue :
        LET sent == EncodeMassCancelRequestOptionalValue(message)
            read == DecodeMassCancelRequestOptionalValue(message.tag, sent)
        IN  read.ok /\ read.value.tag = message.tag

(* A Disable Order Entry Request Optional Value is selected by the Disable Order Entry Request Optional Field it is written under *)
SelectsDisableOrderEntryRequestOptionalValue ==
    \A message \in CheckedDisableOrderEntryRequestOptionalValue :
        LET sent == EncodeDisableOrderEntryRequestOptionalValue(message)
            read == DecodeDisableOrderEntryRequestOptionalValue(message.tag, sent)
        IN  read.ok /\ read.value.tag = message.tag

(* A Enable Order Entry Request Optional Value is selected by the Enable Order Entry Request Optional Field it is written under *)
SelectsEnableOrderEntryRequestOptionalValue ==
    \A message \in CheckedEnableOrderEntryRequestOptionalValue :
        LET sent == EncodeEnableOrderEntryRequestOptionalValue(message)
            read == DecodeEnableOrderEntryRequestOptionalValue(message.tag, sent)
        IN  read.ok /\ read.value.tag = message.tag

(* A Unsequenced Message is selected by the Unsequenced Message Type it is written under *)
SelectsUnsequencedMessage ==
    \A message \in CheckedUnsequencedMessage :
        LET sent == EncodeUnsequencedMessage(message)
            read == DecodeUnsequencedMessage(message.tag, sent)
        IN  read.ok /\ read.value.tag = message.tag

(* A Client Payload is selected by the Client Packet Type it is written under *)
SelectsClientPayload ==
    \A message \in CheckedClientPayload :
        LET sent == EncodeClientPayload(message)
            read == DecodeClientPayload(message.tag, sent)
        IN  read.ok /\ read.value.tag = message.tag

(* Optional Field Length is written from the bytes it frames *)
FramesEnterOrderAppendage ==
    \A message \in CheckedEnterOrderAppendage :
        LET bytes == EncodeEnterOrderAppendage(message)
        IN  DecodeUIntBE(SubSeq(bytes, 1, 1)) = Len(bytes) - 1

(* Optional Field Length is written from the bytes it frames *)
FramesReplaceOrderAppendage ==
    \A message \in CheckedReplaceOrderAppendage :
        LET bytes == EncodeReplaceOrderAppendage(message)
        IN  DecodeUIntBE(SubSeq(bytes, 1, 1)) = Len(bytes) - 1

(* Optional Field Length is written from the bytes it frames *)
FramesCancelOrderAppendage ==
    \A message \in CheckedCancelOrderAppendage :
        LET bytes == EncodeCancelOrderAppendage(message)
        IN  DecodeUIntBE(SubSeq(bytes, 1, 1)) = Len(bytes) - 1

(* Optional Field Length is written from the bytes it frames *)
FramesModifyOrderAppendage ==
    \A message \in CheckedModifyOrderAppendage :
        LET bytes == EncodeModifyOrderAppendage(message)
        IN  DecodeUIntBE(SubSeq(bytes, 1, 1)) = Len(bytes) - 1

(* Optional Field Length is written from the bytes it frames *)
FramesAccountQueryAppendage ==
    \A message \in CheckedAccountQueryAppendage :
        LET bytes == EncodeAccountQueryAppendage(message)
        IN  DecodeUIntBE(SubSeq(bytes, 1, 1)) = Len(bytes) - 1

(* Optional Field Length is written from the bytes it frames *)
FramesMassCancelRequestAppendage ==
    \A message \in CheckedMassCancelRequestAppendage :
        LET bytes == EncodeMassCancelRequestAppendage(message)
        IN  DecodeUIntBE(SubSeq(bytes, 1, 1)) = Len(bytes) - 1

(* Optional Field Length is written from the bytes it frames *)
FramesDisableOrderEntryRequestAppendage ==
    \A message \in CheckedDisableOrderEntryRequestAppendage :
        LET bytes == EncodeDisableOrderEntryRequestAppendage(message)
        IN  DecodeUIntBE(SubSeq(bytes, 1, 1)) = Len(bytes) - 1

(* Optional Field Length is written from the bytes it frames *)
FramesEnableOrderEntryRequestAppendage ==
    \A message \in CheckedEnableOrderEntryRequestAppendage :
        LET bytes == EncodeEnableOrderEntryRequestAppendage(message)
        IN  DecodeUIntBE(SubSeq(bytes, 1, 1)) = Len(bytes) - 1

(* Packet Length is written from the bytes it frames *)
FramesClientSoupBinTcpPacket ==
    \A message \in CheckedClientSoupBinTcpPacket :
        LET bytes == EncodeClientSoupBinTcpPacket(message)
        IN  DecodeUIntBE(SubSeq(bytes, 1, 2)) = Len(bytes) - 2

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

(* Debug Packet laid out: what each field holds, and the bytes the model sends it as *)
LaidDebugPacket ==
    << [ value |-> [ debugText |-> Placed(1, 3) ],
         sent  |-> Placed(1, 3) ] >>

(* Debug Packet writes every byte where the model places it, and reads it from there *)
LayoutDebugPacket ==
    \A at \in DOMAIN LaidDebugPacket :
        LET laid == LaidDebugPacket[at]
            read == DecodeDebugPacket(laid.sent)
        IN  /\ EncodeDebugPacket(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Login Request Packet laid out: what each field holds, and the bytes the model sends it as *)
LaidLoginRequestPacket ==
    << [ value |-> [ username                |-> Placed(1, 6),
                     password                |-> Placed(7, 10),
                     requestedSession        |-> Placed(17, 10),
                     requestedSequenceNumber |-> Placed(27, 20) ],
         sent  |-> Placed(1, 46) ] >>

(* Login Request Packet writes every byte where the model places it, and reads it from there *)
LayoutLoginRequestPacket ==
    \A at \in DOMAIN LaidLoginRequestPacket :
        LET laid == LaidLoginRequestPacket[at]
            read == DecodeLoginRequestPacket(laid.sent)
        IN  /\ EncodeLoginRequestPacket(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Firm laid out: what each field holds, and the bytes the model sends it as *)
LaidFirm ==
    << [ value |-> [ firm |-> Placed(1, 4) ],
         sent  |-> Placed(1, 4) ] >>

(* Firm writes every byte where the model places it, and reads it from there *)
LayoutFirm ==
    \A at \in DOMAIN LaidFirm :
        LET laid == LaidFirm[at]
            read == DecodeFirm(laid.sent)
        IN  /\ EncodeFirm(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Min Qty laid out: what each field holds, and the bytes the model sends it as *)
LaidMinQty ==
    << [ value |-> [ minQty |-> Placed(1, 4) ],
         sent  |-> Placed(1, 4) ] >>

(* Min Qty writes every byte where the model places it, and reads it from there *)
LayoutMinQty ==
    \A at \in DOMAIN LaidMinQty :
        LET laid == LaidMinQty[at]
            read == DecodeMinQty(laid.sent)
        IN  /\ EncodeMinQty(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Customer Type laid out: what each field holds, and the bytes the model sends it as *)
LaidCustomerType ==
    << [ value |-> [ customerType |-> Placed(1, 1) ],
         sent  |-> Placed(1, 1) ] >>

(* Customer Type writes every byte where the model places it, and reads it from there *)
LayoutCustomerType ==
    \A at \in DOMAIN LaidCustomerType :
        LET laid == LaidCustomerType[at]
            read == DecodeCustomerType(laid.sent)
        IN  /\ EncodeCustomerType(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Max Floor laid out: what each field holds, and the bytes the model sends it as *)
LaidMaxFloor ==
    << [ value |-> [ maxFloor |-> Placed(1, 4) ],
         sent  |-> Placed(1, 4) ] >>

(* Max Floor writes every byte where the model places it, and reads it from there *)
LayoutMaxFloor ==
    \A at \in DOMAIN LaidMaxFloor :
        LET laid == LaidMaxFloor[at]
            read == DecodeMaxFloor(laid.sent)
        IN  /\ EncodeMaxFloor(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Price Type laid out: what each field holds, and the bytes the model sends it as *)
LaidPriceType ==
    << [ value |-> [ priceType |-> Placed(1, 1) ],
         sent  |-> Placed(1, 1) ] >>

(* Price Type writes every byte where the model places it, and reads it from there *)
LayoutPriceType ==
    \A at \in DOMAIN LaidPriceType :
        LET laid == LaidPriceType[at]
            read == DecodePriceType(laid.sent)
        IN  /\ EncodePriceType(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Peg Offset laid out: what each field holds, and the bytes the model sends it as *)
LaidPegOffset ==
    << [ value |-> [ pegOffset |-> Placed(1, 4) ],
         sent  |-> Placed(1, 4) ] >>

(* Peg Offset writes every byte where the model places it, and reads it from there *)
LayoutPegOffset ==
    \A at \in DOMAIN LaidPegOffset :
        LET laid == LaidPegOffset[at]
            read == DecodePegOffset(laid.sent)
        IN  /\ EncodePegOffset(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Discretion Price laid out: what each field holds, and the bytes the model sends it as *)
LaidDiscretionPrice ==
    << [ value |-> [ discretionPrice |-> Placed(1, 8) ],
         sent  |-> Placed(1, 8) ] >>

(* Discretion Price writes every byte where the model places it, and reads it from there *)
LayoutDiscretionPrice ==
    \A at \in DOMAIN LaidDiscretionPrice :
        LET laid == LaidDiscretionPrice[at]
            read == DecodeDiscretionPrice(laid.sent)
        IN  /\ EncodeDiscretionPrice(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Discretion Price Type laid out: what each field holds, and the bytes the model sends it as *)
LaidDiscretionPriceType ==
    << [ value |-> [ discretionPriceType |-> Placed(1, 1) ],
         sent  |-> Placed(1, 1) ] >>

(* Discretion Price Type writes every byte where the model places it, and reads it from there *)
LayoutDiscretionPriceType ==
    \A at \in DOMAIN LaidDiscretionPriceType :
        LET laid == LaidDiscretionPriceType[at]
            read == DecodeDiscretionPriceType(laid.sent)
        IN  /\ EncodeDiscretionPriceType(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Discretion Peg Offset laid out: what each field holds, and the bytes the model sends it as *)
LaidDiscretionPegOffset ==
    << [ value |-> [ discretionPegOffset |-> Placed(1, 4) ],
         sent  |-> Placed(1, 4) ] >>

(* Discretion Peg Offset writes every byte where the model places it, and reads it from there *)
LayoutDiscretionPegOffset ==
    \A at \in DOMAIN LaidDiscretionPegOffset :
        LET laid == LaidDiscretionPegOffset[at]
            read == DecodeDiscretionPegOffset(laid.sent)
        IN  /\ EncodeDiscretionPegOffset(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Post Only laid out: what each field holds, and the bytes the model sends it as *)
LaidPostOnly ==
    << [ value |-> [ postOnly |-> Placed(1, 1) ],
         sent  |-> Placed(1, 1) ] >>

(* Post Only writes every byte where the model places it, and reads it from there *)
LayoutPostOnly ==
    \A at \in DOMAIN LaidPostOnly :
        LET laid == LaidPostOnly[at]
            read == DecodePostOnly(laid.sent)
        IN  /\ EncodePostOnly(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Random Reserves laid out: what each field holds, and the bytes the model sends it as *)
LaidRandomReserves ==
    << [ value |-> [ randomReserves |-> Placed(1, 4) ],
         sent  |-> Placed(1, 4) ] >>

(* Random Reserves writes every byte where the model places it, and reads it from there *)
LayoutRandomReserves ==
    \A at \in DOMAIN LaidRandomReserves :
        LET laid == LaidRandomReserves[at]
            read == DecodeRandomReserves(laid.sent)
        IN  /\ EncodeRandomReserves(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Expire Time laid out: what each field holds, and the bytes the model sends it as *)
LaidExpireTime ==
    << [ value |-> [ expireTime |-> Placed(1, 4) ],
         sent  |-> Placed(1, 4) ] >>

(* Expire Time writes every byte where the model places it, and reads it from there *)
LayoutExpireTime ==
    \A at \in DOMAIN LaidExpireTime :
        LET laid == LaidExpireTime[at]
            read == DecodeExpireTime(laid.sent)
        IN  /\ EncodeExpireTime(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Trade Now laid out: what each field holds, and the bytes the model sends it as *)
LaidTradeNow ==
    << [ value |-> [ tradeNow |-> Placed(1, 1) ],
         sent  |-> Placed(1, 1) ] >>

(* Trade Now writes every byte where the model places it, and reads it from there *)
LayoutTradeNow ==
    \A at \in DOMAIN LaidTradeNow :
        LET laid == LaidTradeNow[at]
            read == DecodeTradeNow(laid.sent)
        IN  /\ EncodeTradeNow(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Handle Inst laid out: what each field holds, and the bytes the model sends it as *)
LaidHandleInst ==
    << [ value |-> [ handleInst |-> Placed(1, 1) ],
         sent  |-> Placed(1, 1) ] >>

(* Handle Inst writes every byte where the model places it, and reads it from there *)
LayoutHandleInst ==
    \A at \in DOMAIN LaidHandleInst :
        LET laid == LaidHandleInst[at]
            read == DecodeHandleInst(laid.sent)
        IN  /\ EncodeHandleInst(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Group Id laid out: what each field holds, and the bytes the model sends it as *)
LaidGroupId ==
    << [ value |-> [ groupId |-> Placed(1, 2) ],
         sent  |-> Placed(1, 2) ] >>

(* Group Id writes every byte where the model places it, and reads it from there *)
LayoutGroupId ==
    \A at \in DOMAIN LaidGroupId :
        LET laid == LaidGroupId[at]
            read == DecodeGroupId(laid.sent)
        IN  /\ EncodeGroupId(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Shares Located laid out: what each field holds, and the bytes the model sends it as *)
LaidSharesLocated ==
    << [ value |-> [ sharesLocated |-> Placed(1, 1) ],
         sent  |-> Placed(1, 1) ] >>

(* Shares Located writes every byte where the model places it, and reads it from there *)
LayoutSharesLocated ==
    \A at \in DOMAIN LaidSharesLocated :
        LET laid == LaidSharesLocated[at]
            read == DecodeSharesLocated(laid.sent)
        IN  /\ EncodeSharesLocated(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Locate Broker laid out: what each field holds, and the bytes the model sends it as *)
LaidLocateBroker ==
    << [ value |-> [ locateBroker |-> Placed(1, 4) ],
         sent  |-> Placed(1, 4) ] >>

(* Locate Broker writes every byte where the model places it, and reads it from there *)
LayoutLocateBroker ==
    \A at \in DOMAIN LaidLocateBroker :
        LET laid == LaidLocateBroker[at]
            read == DecodeLocateBroker(laid.sent)
        IN  /\ EncodeLocateBroker(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* User Ref Idx laid out: what each field holds, and the bytes the model sends it as *)
LaidUserRefIdx ==
    << [ value |-> [ userRefIdx |-> Placed(1, 1) ],
         sent  |-> Placed(1, 1) ] >>

(* User Ref Idx writes every byte where the model places it, and reads it from there *)
LayoutUserRefIdx ==
    \A at \in DOMAIN LaidUserRefIdx :
        LET laid == LaidUserRefIdx[at]
            read == DecodeUserRefIdx(laid.sent)
        IN  /\ EncodeUserRefIdx(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Aiq Strategy laid out: what each field holds, and the bytes the model sends it as *)
LaidAiqStrategy ==
    << [ value |-> [ aiqStrategy |-> Placed(1, 1) ],
         sent  |-> Placed(1, 1) ] >>

(* Aiq Strategy writes every byte where the model places it, and reads it from there *)
LayoutAiqStrategy ==
    \A at \in DOMAIN LaidAiqStrategy :
        LET laid == LaidAiqStrategy[at]
            read == DecodeAiqStrategy(laid.sent)
        IN  /\ EncodeAiqStrategy(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Aiq Group Id laid out: what each field holds, and the bytes the model sends it as *)
LaidAiqGroupId ==
    << [ value |-> [ aiqGroupId |-> Placed(1, 2) ],
         sent  |-> Placed(1, 2) ] >>

(* Aiq Group Id writes every byte where the model places it, and reads it from there *)
LayoutAiqGroupId ==
    \A at \in DOMAIN LaidAiqGroupId :
        LET laid == LaidAiqGroupId[at]
            read == DecodeAiqGroupId(laid.sent)
        IN  /\ EncodeAiqGroupId(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Enter Order Appendage laid out: what each field holds, and the bytes the model sends it as *)
LaidEnterOrderAppendage ==
    << [ value |-> [ enterOrderOptionalValue |-> [tag |-> FirmCode, body |-> LaidFirm[1].value] ],
         sent  |-> <<5, 2>> \o LaidFirm[1].sent ],
       [ value |-> [ enterOrderOptionalValue |-> [tag |-> MinQtyCode, body |-> LaidMinQty[1].value] ],
         sent  |-> <<5, 3>> \o LaidMinQty[1].sent ],
       [ value |-> [ enterOrderOptionalValue |-> [tag |-> CustomerTypeCode, body |-> LaidCustomerType[1].value] ],
         sent  |-> <<2, 4>> \o LaidCustomerType[1].sent ],
       [ value |-> [ enterOrderOptionalValue |-> [tag |-> MaxFloorCode, body |-> LaidMaxFloor[1].value] ],
         sent  |-> <<5, 5>> \o LaidMaxFloor[1].sent ],
       [ value |-> [ enterOrderOptionalValue |-> [tag |-> PriceTypeCode, body |-> LaidPriceType[1].value] ],
         sent  |-> <<2, 6>> \o LaidPriceType[1].sent ],
       [ value |-> [ enterOrderOptionalValue |-> [tag |-> PegOffsetCode, body |-> LaidPegOffset[1].value] ],
         sent  |-> <<5, 7>> \o LaidPegOffset[1].sent ],
       [ value |-> [ enterOrderOptionalValue |-> [tag |-> DiscretionPriceCode, body |-> LaidDiscretionPrice[1].value] ],
         sent  |-> <<9, 9>> \o LaidDiscretionPrice[1].sent ],
       [ value |-> [ enterOrderOptionalValue |-> [tag |-> DiscretionPriceTypeCode, body |-> LaidDiscretionPriceType[1].value] ],
         sent  |-> <<2, 10>> \o LaidDiscretionPriceType[1].sent ],
       [ value |-> [ enterOrderOptionalValue |-> [tag |-> DiscretionPegOffsetCode, body |-> LaidDiscretionPegOffset[1].value] ],
         sent  |-> <<5, 11>> \o LaidDiscretionPegOffset[1].sent ],
       [ value |-> [ enterOrderOptionalValue |-> [tag |-> PostOnlyCode, body |-> LaidPostOnly[1].value] ],
         sent  |-> <<2, 12>> \o LaidPostOnly[1].sent ],
       [ value |-> [ enterOrderOptionalValue |-> [tag |-> RandomReservesCode, body |-> LaidRandomReserves[1].value] ],
         sent  |-> <<5, 13>> \o LaidRandomReserves[1].sent ],
       [ value |-> [ enterOrderOptionalValue |-> [tag |-> ExpireTimeCode, body |-> LaidExpireTime[1].value] ],
         sent  |-> <<5, 15>> \o LaidExpireTime[1].sent ],
       [ value |-> [ enterOrderOptionalValue |-> [tag |-> TradeNowCode, body |-> LaidTradeNow[1].value] ],
         sent  |-> <<2, 16>> \o LaidTradeNow[1].sent ],
       [ value |-> [ enterOrderOptionalValue |-> [tag |-> HandleInstCode, body |-> LaidHandleInst[1].value] ],
         sent  |-> <<2, 17>> \o LaidHandleInst[1].sent ],
       [ value |-> [ enterOrderOptionalValue |-> [tag |-> GroupIdCode, body |-> LaidGroupId[1].value] ],
         sent  |-> <<3, 24>> \o LaidGroupId[1].sent ],
       [ value |-> [ enterOrderOptionalValue |-> [tag |-> SharesLocatedCode, body |-> LaidSharesLocated[1].value] ],
         sent  |-> <<2, 25>> \o LaidSharesLocated[1].sent ],
       [ value |-> [ enterOrderOptionalValue |-> [tag |-> LocateBrokerCode, body |-> LaidLocateBroker[1].value] ],
         sent  |-> <<5, 26>> \o LaidLocateBroker[1].sent ],
       [ value |-> [ enterOrderOptionalValue |-> [tag |-> UserRefIdxCode, body |-> LaidUserRefIdx[1].value] ],
         sent  |-> <<2, 28>> \o LaidUserRefIdx[1].sent ],
       [ value |-> [ enterOrderOptionalValue |-> [tag |-> AiqStrategyCode, body |-> LaidAiqStrategy[1].value] ],
         sent  |-> <<2, 29>> \o LaidAiqStrategy[1].sent ],
       [ value |-> [ enterOrderOptionalValue |-> [tag |-> AiqGroupIdCode, body |-> LaidAiqGroupId[1].value] ],
         sent  |-> <<3, 30>> \o LaidAiqGroupId[1].sent ] >>

(* Enter Order Appendage writes every byte where the model places it, and reads it from there *)
LayoutEnterOrderAppendage ==
    \A at \in DOMAIN LaidEnterOrderAppendage :
        LET laid == LaidEnterOrderAppendage[at]
            read == DecodeEnterOrderAppendage(laid.sent)
        IN  /\ EncodeEnterOrderAppendage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Enter Order Message laid out: what each field holds, and the bytes the model sends it as *)
LaidEnterOrderMessage ==
    << [ value |-> [ userRefNum                  |-> Placed(1, 4),
                     side                        |-> Placed(5, 1),
                     quantity                    |-> Placed(6, 4),
                     symbol                      |-> Placed(10, 8),
                     price                       |-> Placed(18, 8),
                     timeInForce                 |-> Placed(26, 1),
                     display                     |-> Placed(27, 1),
                     capacity                    |-> Placed(28, 1),
                     interMarketSweepEligibility |-> Placed(29, 1),
                     crossType                   |-> Placed(30, 1),
                     clordid                     |-> Placed(31, 14),
                     enterOrderAppendage         |-> <<LaidEnterOrderAppendage[1].value, LaidEnterOrderAppendage[2].value>> ],
         sent  |-> Placed(1, 44) \o <<0, 12>> \o LaidEnterOrderAppendage[1].sent \o LaidEnterOrderAppendage[2].sent ] >>

(* Enter Order Message writes every byte where the model places it, and reads it from there *)
LayoutEnterOrderMessage ==
    \A at \in DOMAIN LaidEnterOrderMessage :
        LET laid == LaidEnterOrderMessage[at]
            read == DecodeEnterOrderMessage(laid.sent)
        IN  /\ EncodeEnterOrderMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Min Qty laid out: what each field holds, and the bytes the model sends it as *)
LaidMinQty2 ==
    << [ value |-> [ minQty |-> Placed(1, 4) ],
         sent  |-> Placed(1, 4) ] >>

(* Min Qty writes every byte where the model places it, and reads it from there *)
LayoutMinQty2 ==
    \A at \in DOMAIN LaidMinQty2 :
        LET laid == LaidMinQty2[at]
            read == DecodeMinQty2(laid.sent)
        IN  /\ EncodeMinQty2(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Max Floor laid out: what each field holds, and the bytes the model sends it as *)
LaidMaxFloor2 ==
    << [ value |-> [ maxFloor |-> Placed(1, 4) ],
         sent  |-> Placed(1, 4) ] >>

(* Max Floor writes every byte where the model places it, and reads it from there *)
LayoutMaxFloor2 ==
    \A at \in DOMAIN LaidMaxFloor2 :
        LET laid == LaidMaxFloor2[at]
            read == DecodeMaxFloor2(laid.sent)
        IN  /\ EncodeMaxFloor2(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Price Type laid out: what each field holds, and the bytes the model sends it as *)
LaidPriceType2 ==
    << [ value |-> [ priceType |-> Placed(1, 1) ],
         sent  |-> Placed(1, 1) ] >>

(* Price Type writes every byte where the model places it, and reads it from there *)
LayoutPriceType2 ==
    \A at \in DOMAIN LaidPriceType2 :
        LET laid == LaidPriceType2[at]
            read == DecodePriceType2(laid.sent)
        IN  /\ EncodePriceType2(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Post Only laid out: what each field holds, and the bytes the model sends it as *)
LaidPostOnly2 ==
    << [ value |-> [ postOnly |-> Placed(1, 1) ],
         sent  |-> Placed(1, 1) ] >>

(* Post Only writes every byte where the model places it, and reads it from there *)
LayoutPostOnly2 ==
    \A at \in DOMAIN LaidPostOnly2 :
        LET laid == LaidPostOnly2[at]
            read == DecodePostOnly2(laid.sent)
        IN  /\ EncodePostOnly2(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Expire Time laid out: what each field holds, and the bytes the model sends it as *)
LaidExpireTime2 ==
    << [ value |-> [ expireTime |-> Placed(1, 4) ],
         sent  |-> Placed(1, 4) ] >>

(* Expire Time writes every byte where the model places it, and reads it from there *)
LayoutExpireTime2 ==
    \A at \in DOMAIN LaidExpireTime2 :
        LET laid == LaidExpireTime2[at]
            read == DecodeExpireTime2(laid.sent)
        IN  /\ EncodeExpireTime2(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Trade Now laid out: what each field holds, and the bytes the model sends it as *)
LaidTradeNow2 ==
    << [ value |-> [ tradeNow |-> Placed(1, 1) ],
         sent  |-> Placed(1, 1) ] >>

(* Trade Now writes every byte where the model places it, and reads it from there *)
LayoutTradeNow2 ==
    \A at \in DOMAIN LaidTradeNow2 :
        LET laid == LaidTradeNow2[at]
            read == DecodeTradeNow2(laid.sent)
        IN  /\ EncodeTradeNow2(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Handle Inst laid out: what each field holds, and the bytes the model sends it as *)
LaidHandleInst2 ==
    << [ value |-> [ handleInst |-> Placed(1, 1) ],
         sent  |-> Placed(1, 1) ] >>

(* Handle Inst writes every byte where the model places it, and reads it from there *)
LayoutHandleInst2 ==
    \A at \in DOMAIN LaidHandleInst2 :
        LET laid == LaidHandleInst2[at]
            read == DecodeHandleInst2(laid.sent)
        IN  /\ EncodeHandleInst2(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Random Reserves laid out: what each field holds, and the bytes the model sends it as *)
LaidRandomReserves2 ==
    << [ value |-> [ randomReserves |-> Placed(1, 4) ],
         sent  |-> Placed(1, 4) ] >>

(* Random Reserves writes every byte where the model places it, and reads it from there *)
LayoutRandomReserves2 ==
    \A at \in DOMAIN LaidRandomReserves2 :
        LET laid == LaidRandomReserves2[at]
            read == DecodeRandomReserves2(laid.sent)
        IN  /\ EncodeRandomReserves2(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Peg Offset laid out: what each field holds, and the bytes the model sends it as *)
LaidPegOffset2 ==
    << [ value |-> [ pegOffset |-> Placed(1, 4) ],
         sent  |-> Placed(1, 4) ] >>

(* Peg Offset writes every byte where the model places it, and reads it from there *)
LayoutPegOffset2 ==
    \A at \in DOMAIN LaidPegOffset2 :
        LET laid == LaidPegOffset2[at]
            read == DecodePegOffset2(laid.sent)
        IN  /\ EncodePegOffset2(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Discretion Price laid out: what each field holds, and the bytes the model sends it as *)
LaidDiscretionPrice2 ==
    << [ value |-> [ discretionPrice |-> Placed(1, 8) ],
         sent  |-> Placed(1, 8) ] >>

(* Discretion Price writes every byte where the model places it, and reads it from there *)
LayoutDiscretionPrice2 ==
    \A at \in DOMAIN LaidDiscretionPrice2 :
        LET laid == LaidDiscretionPrice2[at]
            read == DecodeDiscretionPrice2(laid.sent)
        IN  /\ EncodeDiscretionPrice2(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Discretion Price Type laid out: what each field holds, and the bytes the model sends it as *)
LaidDiscretionPriceType2 ==
    << [ value |-> [ discretionPriceType |-> Placed(1, 1) ],
         sent  |-> Placed(1, 1) ] >>

(* Discretion Price Type writes every byte where the model places it, and reads it from there *)
LayoutDiscretionPriceType2 ==
    \A at \in DOMAIN LaidDiscretionPriceType2 :
        LET laid == LaidDiscretionPriceType2[at]
            read == DecodeDiscretionPriceType2(laid.sent)
        IN  /\ EncodeDiscretionPriceType2(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Discretion Peg Offset laid out: what each field holds, and the bytes the model sends it as *)
LaidDiscretionPegOffset2 ==
    << [ value |-> [ discretionPegOffset |-> Placed(1, 4) ],
         sent  |-> Placed(1, 4) ] >>

(* Discretion Peg Offset writes every byte where the model places it, and reads it from there *)
LayoutDiscretionPegOffset2 ==
    \A at \in DOMAIN LaidDiscretionPegOffset2 :
        LET laid == LaidDiscretionPegOffset2[at]
            read == DecodeDiscretionPegOffset2(laid.sent)
        IN  /\ EncodeDiscretionPegOffset2(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Shares Located laid out: what each field holds, and the bytes the model sends it as *)
LaidSharesLocated2 ==
    << [ value |-> [ sharesLocated |-> Placed(1, 1) ],
         sent  |-> Placed(1, 1) ] >>

(* Shares Located writes every byte where the model places it, and reads it from there *)
LayoutSharesLocated2 ==
    \A at \in DOMAIN LaidSharesLocated2 :
        LET laid == LaidSharesLocated2[at]
            read == DecodeSharesLocated2(laid.sent)
        IN  /\ EncodeSharesLocated2(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Locate Broker laid out: what each field holds, and the bytes the model sends it as *)
LaidLocateBroker2 ==
    << [ value |-> [ locateBroker |-> Placed(1, 4) ],
         sent  |-> Placed(1, 4) ] >>

(* Locate Broker writes every byte where the model places it, and reads it from there *)
LayoutLocateBroker2 ==
    \A at \in DOMAIN LaidLocateBroker2 :
        LET laid == LaidLocateBroker2[at]
            read == DecodeLocateBroker2(laid.sent)
        IN  /\ EncodeLocateBroker2(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* User Ref Idx laid out: what each field holds, and the bytes the model sends it as *)
LaidUserRefIdx2 ==
    << [ value |-> [ userRefIdx |-> Placed(1, 1) ],
         sent  |-> Placed(1, 1) ] >>

(* User Ref Idx writes every byte where the model places it, and reads it from there *)
LayoutUserRefIdx2 ==
    \A at \in DOMAIN LaidUserRefIdx2 :
        LET laid == LaidUserRefIdx2[at]
            read == DecodeUserRefIdx2(laid.sent)
        IN  /\ EncodeUserRefIdx2(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Side laid out: what each field holds, and the bytes the model sends it as *)
LaidSide ==
    << [ value |-> [ side |-> Placed(1, 1) ],
         sent  |-> Placed(1, 1) ] >>

(* Side writes every byte where the model places it, and reads it from there *)
LayoutSide ==
    \A at \in DOMAIN LaidSide :
        LET laid == LaidSide[at]
            read == DecodeSide(laid.sent)
        IN  /\ EncodeSide(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Aiq Strategy laid out: what each field holds, and the bytes the model sends it as *)
LaidAiqStrategy2 ==
    << [ value |-> [ aiqStrategy |-> Placed(1, 1) ],
         sent  |-> Placed(1, 1) ] >>

(* Aiq Strategy writes every byte where the model places it, and reads it from there *)
LayoutAiqStrategy2 ==
    \A at \in DOMAIN LaidAiqStrategy2 :
        LET laid == LaidAiqStrategy2[at]
            read == DecodeAiqStrategy2(laid.sent)
        IN  /\ EncodeAiqStrategy2(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Aiq Group Id laid out: what each field holds, and the bytes the model sends it as *)
LaidAiqGroupId2 ==
    << [ value |-> [ aiqGroupId |-> Placed(1, 2) ],
         sent  |-> Placed(1, 2) ] >>

(* Aiq Group Id writes every byte where the model places it, and reads it from there *)
LayoutAiqGroupId2 ==
    \A at \in DOMAIN LaidAiqGroupId2 :
        LET laid == LaidAiqGroupId2[at]
            read == DecodeAiqGroupId2(laid.sent)
        IN  /\ EncodeAiqGroupId2(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Replace Order Appendage laid out: what each field holds, and the bytes the model sends it as *)
LaidReplaceOrderAppendage ==
    << [ value |-> [ replaceOrderOptionalValue |-> [tag |-> MinQtyCode2, body |-> LaidMinQty2[1].value] ],
         sent  |-> <<5, 3>> \o LaidMinQty2[1].sent ],
       [ value |-> [ replaceOrderOptionalValue |-> [tag |-> MaxFloorCode2, body |-> LaidMaxFloor2[1].value] ],
         sent  |-> <<5, 5>> \o LaidMaxFloor2[1].sent ],
       [ value |-> [ replaceOrderOptionalValue |-> [tag |-> PriceTypeCode2, body |-> LaidPriceType2[1].value] ],
         sent  |-> <<2, 6>> \o LaidPriceType2[1].sent ],
       [ value |-> [ replaceOrderOptionalValue |-> [tag |-> PostOnlyCode2, body |-> LaidPostOnly2[1].value] ],
         sent  |-> <<2, 12>> \o LaidPostOnly2[1].sent ],
       [ value |-> [ replaceOrderOptionalValue |-> [tag |-> ExpireTimeCode2, body |-> LaidExpireTime2[1].value] ],
         sent  |-> <<5, 15>> \o LaidExpireTime2[1].sent ],
       [ value |-> [ replaceOrderOptionalValue |-> [tag |-> TradeNowCode2, body |-> LaidTradeNow2[1].value] ],
         sent  |-> <<2, 16>> \o LaidTradeNow2[1].sent ],
       [ value |-> [ replaceOrderOptionalValue |-> [tag |-> HandleInstCode2, body |-> LaidHandleInst2[1].value] ],
         sent  |-> <<2, 17>> \o LaidHandleInst2[1].sent ],
       [ value |-> [ replaceOrderOptionalValue |-> [tag |-> RandomReservesCode2, body |-> LaidRandomReserves2[1].value] ],
         sent  |-> <<5, 13>> \o LaidRandomReserves2[1].sent ],
       [ value |-> [ replaceOrderOptionalValue |-> [tag |-> PegOffsetCode2, body |-> LaidPegOffset2[1].value] ],
         sent  |-> <<5, 7>> \o LaidPegOffset2[1].sent ],
       [ value |-> [ replaceOrderOptionalValue |-> [tag |-> DiscretionPriceCode2, body |-> LaidDiscretionPrice2[1].value] ],
         sent  |-> <<9, 9>> \o LaidDiscretionPrice2[1].sent ],
       [ value |-> [ replaceOrderOptionalValue |-> [tag |-> DiscretionPriceTypeCode2, body |-> LaidDiscretionPriceType2[1].value] ],
         sent  |-> <<2, 10>> \o LaidDiscretionPriceType2[1].sent ],
       [ value |-> [ replaceOrderOptionalValue |-> [tag |-> DiscretionPegOffsetCode2, body |-> LaidDiscretionPegOffset2[1].value] ],
         sent  |-> <<5, 11>> \o LaidDiscretionPegOffset2[1].sent ],
       [ value |-> [ replaceOrderOptionalValue |-> [tag |-> SharesLocatedCode2, body |-> LaidSharesLocated2[1].value] ],
         sent  |-> <<2, 25>> \o LaidSharesLocated2[1].sent ],
       [ value |-> [ replaceOrderOptionalValue |-> [tag |-> LocateBrokerCode2, body |-> LaidLocateBroker2[1].value] ],
         sent  |-> <<5, 26>> \o LaidLocateBroker2[1].sent ],
       [ value |-> [ replaceOrderOptionalValue |-> [tag |-> UserRefIdxCode2, body |-> LaidUserRefIdx2[1].value] ],
         sent  |-> <<2, 28>> \o LaidUserRefIdx2[1].sent ],
       [ value |-> [ replaceOrderOptionalValue |-> [tag |-> SideCode, body |-> LaidSide[1].value] ],
         sent  |-> <<2, 27>> \o LaidSide[1].sent ],
       [ value |-> [ replaceOrderOptionalValue |-> [tag |-> AiqStrategyCode2, body |-> LaidAiqStrategy2[1].value] ],
         sent  |-> <<2, 29>> \o LaidAiqStrategy2[1].sent ],
       [ value |-> [ replaceOrderOptionalValue |-> [tag |-> AiqGroupIdCode2, body |-> LaidAiqGroupId2[1].value] ],
         sent  |-> <<3, 30>> \o LaidAiqGroupId2[1].sent ] >>

(* Replace Order Appendage writes every byte where the model places it, and reads it from there *)
LayoutReplaceOrderAppendage ==
    \A at \in DOMAIN LaidReplaceOrderAppendage :
        LET laid == LaidReplaceOrderAppendage[at]
            read == DecodeReplaceOrderAppendage(laid.sent)
        IN  /\ EncodeReplaceOrderAppendage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Replace Order Message laid out: what each field holds, and the bytes the model sends it as *)
LaidReplaceOrderMessage ==
    << [ value |-> [ origUserRefNum              |-> Placed(1, 4),
                     userRefNum                  |-> Placed(5, 4),
                     quantity                    |-> Placed(9, 4),
                     price                       |-> Placed(13, 8),
                     timeInForce                 |-> Placed(21, 1),
                     display                     |-> Placed(22, 1),
                     interMarketSweepEligibility |-> Placed(23, 1),
                     clordid                     |-> Placed(24, 14),
                     replaceOrderAppendage       |-> <<LaidReplaceOrderAppendage[1].value, LaidReplaceOrderAppendage[2].value>> ],
         sent  |-> Placed(1, 37) \o <<0, 12>> \o LaidReplaceOrderAppendage[1].sent \o LaidReplaceOrderAppendage[2].sent ] >>

(* Replace Order Message writes every byte where the model places it, and reads it from there *)
LayoutReplaceOrderMessage ==
    \A at \in DOMAIN LaidReplaceOrderMessage :
        LET laid == LaidReplaceOrderMessage[at]
            read == DecodeReplaceOrderMessage(laid.sent)
        IN  /\ EncodeReplaceOrderMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* User Ref Idx laid out: what each field holds, and the bytes the model sends it as *)
LaidUserRefIdx3 ==
    << [ value |-> [ userRefIdx |-> Placed(1, 1) ],
         sent  |-> Placed(1, 1) ] >>

(* User Ref Idx writes every byte where the model places it, and reads it from there *)
LayoutUserRefIdx3 ==
    \A at \in DOMAIN LaidUserRefIdx3 :
        LET laid == LaidUserRefIdx3[at]
            read == DecodeUserRefIdx3(laid.sent)
        IN  /\ EncodeUserRefIdx3(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Cancel Order Appendage laid out: what each field holds, and the bytes the model sends it as *)
LaidCancelOrderAppendage ==
    << [ value |-> [ cancelOrderOptionalValue |-> [tag |-> UserRefIdxCode3, body |-> LaidUserRefIdx3[1].value] ],
         sent  |-> <<2, 28>> \o LaidUserRefIdx3[1].sent ] >>

(* Cancel Order Appendage writes every byte where the model places it, and reads it from there *)
LayoutCancelOrderAppendage ==
    \A at \in DOMAIN LaidCancelOrderAppendage :
        LET laid == LaidCancelOrderAppendage[at]
            read == DecodeCancelOrderAppendage(laid.sent)
        IN  /\ EncodeCancelOrderAppendage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Cancel Order Message laid out: what each field holds, and the bytes the model sends it as *)
LaidCancelOrderMessageTail ==
    << [ value |-> [ cancelOrderAppendage |-> <<LaidCancelOrderAppendage[1].value, LaidCancelOrderAppendage[1].value>> ],
         sent  |-> <<0, 6>> \o LaidCancelOrderAppendage[1].sent \o LaidCancelOrderAppendage[1].sent ] >>

(* Cancel Order Message writes every byte where the model places it, and reads it from there *)
LayoutCancelOrderMessageTail ==
    \A at \in DOMAIN LaidCancelOrderMessageTail :
        LET laid == LaidCancelOrderMessageTail[at]
            read == DecodeCancelOrderMessageTail(laid.sent)
        IN  /\ EncodeCancelOrderMessageTail(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Cancel Order Message laid out: what each field holds, and the bytes the model sends it as *)
LaidCancelOrderMessage ==
    LET first ==
            [ userRefNum             |-> Placed(1, 4),
              quantity               |-> Placed(5, 4),
              cancelOrderMessageTail |-> [there |-> TRUE, value |-> LaidCancelOrderMessageTail[1].value] ]
    IN
    << [ value |-> first,
         sent  |-> Placed(1, 8) \o LaidCancelOrderMessageTail[1].sent ],
       [ value |-> [first EXCEPT !.cancelOrderMessageTail = WithoutCancelOrderMessageTail],
         sent  |-> Placed(1, 8) ] >>

(* Cancel Order Message writes every byte where the model places it, and reads it from there *)
LayoutCancelOrderMessage ==
    \A at \in DOMAIN LaidCancelOrderMessage :
        LET laid == LaidCancelOrderMessage[at]
            read == DecodeCancelOrderMessage(laid.sent)
        IN  /\ EncodeCancelOrderMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* User Ref Idx laid out: what each field holds, and the bytes the model sends it as *)
LaidUserRefIdx4 ==
    << [ value |-> [ userRefIdx |-> Placed(1, 1) ],
         sent  |-> Placed(1, 1) ] >>

(* User Ref Idx writes every byte where the model places it, and reads it from there *)
LayoutUserRefIdx4 ==
    \A at \in DOMAIN LaidUserRefIdx4 :
        LET laid == LaidUserRefIdx4[at]
            read == DecodeUserRefIdx4(laid.sent)
        IN  /\ EncodeUserRefIdx4(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Shares Located laid out: what each field holds, and the bytes the model sends it as *)
LaidSharesLocated3 ==
    << [ value |-> [ sharesLocated |-> Placed(1, 1) ],
         sent  |-> Placed(1, 1) ] >>

(* Shares Located writes every byte where the model places it, and reads it from there *)
LayoutSharesLocated3 ==
    \A at \in DOMAIN LaidSharesLocated3 :
        LET laid == LaidSharesLocated3[at]
            read == DecodeSharesLocated3(laid.sent)
        IN  /\ EncodeSharesLocated3(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Locate Broker laid out: what each field holds, and the bytes the model sends it as *)
LaidLocateBroker3 ==
    << [ value |-> [ locateBroker |-> Placed(1, 4) ],
         sent  |-> Placed(1, 4) ] >>

(* Locate Broker writes every byte where the model places it, and reads it from there *)
LayoutLocateBroker3 ==
    \A at \in DOMAIN LaidLocateBroker3 :
        LET laid == LaidLocateBroker3[at]
            read == DecodeLocateBroker3(laid.sent)
        IN  /\ EncodeLocateBroker3(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Modify Order Appendage laid out: what each field holds, and the bytes the model sends it as *)
LaidModifyOrderAppendage ==
    << [ value |-> [ modifyOrderOptionalValue |-> [tag |-> UserRefIdxCode4, body |-> LaidUserRefIdx4[1].value] ],
         sent  |-> <<2, 28>> \o LaidUserRefIdx4[1].sent ],
       [ value |-> [ modifyOrderOptionalValue |-> [tag |-> SharesLocatedCode3, body |-> LaidSharesLocated3[1].value] ],
         sent  |-> <<2, 25>> \o LaidSharesLocated3[1].sent ],
       [ value |-> [ modifyOrderOptionalValue |-> [tag |-> LocateBrokerCode3, body |-> LaidLocateBroker3[1].value] ],
         sent  |-> <<5, 26>> \o LaidLocateBroker3[1].sent ] >>

(* Modify Order Appendage writes every byte where the model places it, and reads it from there *)
LayoutModifyOrderAppendage ==
    \A at \in DOMAIN LaidModifyOrderAppendage :
        LET laid == LaidModifyOrderAppendage[at]
            read == DecodeModifyOrderAppendage(laid.sent)
        IN  /\ EncodeModifyOrderAppendage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Modify Order Message laid out: what each field holds, and the bytes the model sends it as *)
LaidModifyOrderMessageTail ==
    << [ value |-> [ modifyOrderAppendage |-> <<LaidModifyOrderAppendage[1].value, LaidModifyOrderAppendage[2].value>> ],
         sent  |-> <<0, 6>> \o LaidModifyOrderAppendage[1].sent \o LaidModifyOrderAppendage[2].sent ] >>

(* Modify Order Message writes every byte where the model places it, and reads it from there *)
LayoutModifyOrderMessageTail ==
    \A at \in DOMAIN LaidModifyOrderMessageTail :
        LET laid == LaidModifyOrderMessageTail[at]
            read == DecodeModifyOrderMessageTail(laid.sent)
        IN  /\ EncodeModifyOrderMessageTail(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Modify Order Message laid out: what each field holds, and the bytes the model sends it as *)
LaidModifyOrderMessage ==
    LET first ==
            [ userRefNum             |-> Placed(1, 4),
              side                   |-> Placed(5, 1),
              quantity               |-> Placed(6, 4),
              modifyOrderMessageTail |-> [there |-> TRUE, value |-> LaidModifyOrderMessageTail[1].value] ]
    IN
    << [ value |-> first,
         sent  |-> Placed(1, 9) \o LaidModifyOrderMessageTail[1].sent ],
       [ value |-> [first EXCEPT !.modifyOrderMessageTail = WithoutModifyOrderMessageTail],
         sent  |-> Placed(1, 9) ] >>

(* Modify Order Message writes every byte where the model places it, and reads it from there *)
LayoutModifyOrderMessage ==
    \A at \in DOMAIN LaidModifyOrderMessage :
        LET laid == LaidModifyOrderMessage[at]
            read == DecodeModifyOrderMessage(laid.sent)
        IN  /\ EncodeModifyOrderMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* User Ref Idx laid out: what each field holds, and the bytes the model sends it as *)
LaidUserRefIdx5 ==
    << [ value |-> [ userRefIdx |-> Placed(1, 1) ],
         sent  |-> Placed(1, 1) ] >>

(* User Ref Idx writes every byte where the model places it, and reads it from there *)
LayoutUserRefIdx5 ==
    \A at \in DOMAIN LaidUserRefIdx5 :
        LET laid == LaidUserRefIdx5[at]
            read == DecodeUserRefIdx5(laid.sent)
        IN  /\ EncodeUserRefIdx5(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Account Query Appendage laid out: what each field holds, and the bytes the model sends it as *)
LaidAccountQueryAppendage ==
    << [ value |-> [ accountQueryOptionalValue |-> [tag |-> UserRefIdxCode5, body |-> LaidUserRefIdx5[1].value] ],
         sent  |-> <<2, 28>> \o LaidUserRefIdx5[1].sent ] >>

(* Account Query Appendage writes every byte where the model places it, and reads it from there *)
LayoutAccountQueryAppendage ==
    \A at \in DOMAIN LaidAccountQueryAppendage :
        LET laid == LaidAccountQueryAppendage[at]
            read == DecodeAccountQueryAppendage(laid.sent)
        IN  /\ EncodeAccountQueryAppendage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Account Query Message laid out: what each field holds, and the bytes the model sends it as *)
LaidAccountQueryMessageTail ==
    << [ value |-> [ accountQueryAppendage |-> <<LaidAccountQueryAppendage[1].value, LaidAccountQueryAppendage[1].value>> ],
         sent  |-> <<0, 6>> \o LaidAccountQueryAppendage[1].sent \o LaidAccountQueryAppendage[1].sent ] >>

(* Account Query Message writes every byte where the model places it, and reads it from there *)
LayoutAccountQueryMessageTail ==
    \A at \in DOMAIN LaidAccountQueryMessageTail :
        LET laid == LaidAccountQueryMessageTail[at]
            read == DecodeAccountQueryMessageTail(laid.sent)
        IN  /\ EncodeAccountQueryMessageTail(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Account Query Message laid out: what each field holds, and the bytes the model sends it as *)
LaidAccountQueryMessage ==
    << [ value |-> [ accountQueryMessageTail |-> [there |-> TRUE, value |-> LaidAccountQueryMessageTail[1].value] ],
         sent  |-> LaidAccountQueryMessageTail[1].sent ],
       [ value |-> [ accountQueryMessageTail |-> WithoutAccountQueryMessageTail ],
         sent  |-> << >> ] >>

(* Account Query Message writes every byte where the model places it, and reads it from there *)
LayoutAccountQueryMessage ==
    \A at \in DOMAIN LaidAccountQueryMessage :
        LET laid == LaidAccountQueryMessage[at]
            read == DecodeAccountQueryMessage(laid.sent)
        IN  /\ EncodeAccountQueryMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Side laid out: what each field holds, and the bytes the model sends it as *)
LaidSide2 ==
    << [ value |-> [ side |-> Placed(1, 1) ],
         sent  |-> Placed(1, 1) ] >>

(* Side writes every byte where the model places it, and reads it from there *)
LayoutSide2 ==
    \A at \in DOMAIN LaidSide2 :
        LET laid == LaidSide2[at]
            read == DecodeSide2(laid.sent)
        IN  /\ EncodeSide2(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Group Id laid out: what each field holds, and the bytes the model sends it as *)
LaidGroupId2 ==
    << [ value |-> [ groupId |-> Placed(1, 2) ],
         sent  |-> Placed(1, 2) ] >>

(* Group Id writes every byte where the model places it, and reads it from there *)
LayoutGroupId2 ==
    \A at \in DOMAIN LaidGroupId2 :
        LET laid == LaidGroupId2[at]
            read == DecodeGroupId2(laid.sent)
        IN  /\ EncodeGroupId2(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* User Ref Idx laid out: what each field holds, and the bytes the model sends it as *)
LaidUserRefIdx6 ==
    << [ value |-> [ userRefIdx |-> Placed(1, 1) ],
         sent  |-> Placed(1, 1) ] >>

(* User Ref Idx writes every byte where the model places it, and reads it from there *)
LayoutUserRefIdx6 ==
    \A at \in DOMAIN LaidUserRefIdx6 :
        LET laid == LaidUserRefIdx6[at]
            read == DecodeUserRefIdx6(laid.sent)
        IN  /\ EncodeUserRefIdx6(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Mass Cancel Request Appendage laid out: what each field holds, and the bytes the model sends it as *)
LaidMassCancelRequestAppendage ==
    << [ value |-> [ massCancelRequestOptionalValue |-> [tag |-> SideCode2, body |-> LaidSide2[1].value] ],
         sent  |-> <<2, 27>> \o LaidSide2[1].sent ],
       [ value |-> [ massCancelRequestOptionalValue |-> [tag |-> GroupIdCode2, body |-> LaidGroupId2[1].value] ],
         sent  |-> <<3, 24>> \o LaidGroupId2[1].sent ],
       [ value |-> [ massCancelRequestOptionalValue |-> [tag |-> UserRefIdxCode6, body |-> LaidUserRefIdx6[1].value] ],
         sent  |-> <<2, 28>> \o LaidUserRefIdx6[1].sent ] >>

(* Mass Cancel Request Appendage writes every byte where the model places it, and reads it from there *)
LayoutMassCancelRequestAppendage ==
    \A at \in DOMAIN LaidMassCancelRequestAppendage :
        LET laid == LaidMassCancelRequestAppendage[at]
            read == DecodeMassCancelRequestAppendage(laid.sent)
        IN  /\ EncodeMassCancelRequestAppendage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Mass Cancel Request Message laid out: what each field holds, and the bytes the model sends it as *)
LaidMassCancelRequestMessage ==
    << [ value |-> [ userRefNum                 |-> Placed(1, 4),
                     firm                       |-> Placed(5, 4),
                     symbol                     |-> Placed(9, 8),
                     massCancelRequestAppendage |-> <<LaidMassCancelRequestAppendage[1].value, LaidMassCancelRequestAppendage[2].value>> ],
         sent  |-> Placed(1, 16) \o <<0, 7>> \o LaidMassCancelRequestAppendage[1].sent \o LaidMassCancelRequestAppendage[2].sent ] >>

(* Mass Cancel Request Message writes every byte where the model places it, and reads it from there *)
LayoutMassCancelRequestMessage ==
    \A at \in DOMAIN LaidMassCancelRequestMessage :
        LET laid == LaidMassCancelRequestMessage[at]
            read == DecodeMassCancelRequestMessage(laid.sent)
        IN  /\ EncodeMassCancelRequestMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* User Ref Idx laid out: what each field holds, and the bytes the model sends it as *)
LaidUserRefIdx7 ==
    << [ value |-> [ userRefIdx |-> Placed(1, 1) ],
         sent  |-> Placed(1, 1) ] >>

(* User Ref Idx writes every byte where the model places it, and reads it from there *)
LayoutUserRefIdx7 ==
    \A at \in DOMAIN LaidUserRefIdx7 :
        LET laid == LaidUserRefIdx7[at]
            read == DecodeUserRefIdx7(laid.sent)
        IN  /\ EncodeUserRefIdx7(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Disable Order Entry Request Appendage laid out: what each field holds, and the bytes the model sends it as *)
LaidDisableOrderEntryRequestAppendage ==
    << [ value |-> [ disableOrderEntryRequestOptionalValue |-> [tag |-> UserRefIdxCode7, body |-> LaidUserRefIdx7[1].value] ],
         sent  |-> <<2, 28>> \o LaidUserRefIdx7[1].sent ] >>

(* Disable Order Entry Request Appendage writes every byte where the model places it, and reads it from there *)
LayoutDisableOrderEntryRequestAppendage ==
    \A at \in DOMAIN LaidDisableOrderEntryRequestAppendage :
        LET laid == LaidDisableOrderEntryRequestAppendage[at]
            read == DecodeDisableOrderEntryRequestAppendage(laid.sent)
        IN  /\ EncodeDisableOrderEntryRequestAppendage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Disable Order Entry Request Message laid out: what each field holds, and the bytes the model sends it as *)
LaidDisableOrderEntryRequestMessage ==
    << [ value |-> [ userRefNum                        |-> Placed(1, 4),
                     firm                              |-> Placed(5, 4),
                     disableOrderEntryRequestAppendage |-> <<LaidDisableOrderEntryRequestAppendage[1].value, LaidDisableOrderEntryRequestAppendage[1].value>> ],
         sent  |-> Placed(1, 8) \o <<0, 6>> \o LaidDisableOrderEntryRequestAppendage[1].sent \o LaidDisableOrderEntryRequestAppendage[1].sent ] >>

(* Disable Order Entry Request Message writes every byte where the model places it, and reads it from there *)
LayoutDisableOrderEntryRequestMessage ==
    \A at \in DOMAIN LaidDisableOrderEntryRequestMessage :
        LET laid == LaidDisableOrderEntryRequestMessage[at]
            read == DecodeDisableOrderEntryRequestMessage(laid.sent)
        IN  /\ EncodeDisableOrderEntryRequestMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* User Ref Idx laid out: what each field holds, and the bytes the model sends it as *)
LaidUserRefIdx8 ==
    << [ value |-> [ userRefIdx |-> Placed(1, 1) ],
         sent  |-> Placed(1, 1) ] >>

(* User Ref Idx writes every byte where the model places it, and reads it from there *)
LayoutUserRefIdx8 ==
    \A at \in DOMAIN LaidUserRefIdx8 :
        LET laid == LaidUserRefIdx8[at]
            read == DecodeUserRefIdx8(laid.sent)
        IN  /\ EncodeUserRefIdx8(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Enable Order Entry Request Appendage laid out: what each field holds, and the bytes the model sends it as *)
LaidEnableOrderEntryRequestAppendage ==
    << [ value |-> [ enableOrderEntryRequestOptionalValue |-> [tag |-> UserRefIdxCode8, body |-> LaidUserRefIdx8[1].value] ],
         sent  |-> <<2, 28>> \o LaidUserRefIdx8[1].sent ] >>

(* Enable Order Entry Request Appendage writes every byte where the model places it, and reads it from there *)
LayoutEnableOrderEntryRequestAppendage ==
    \A at \in DOMAIN LaidEnableOrderEntryRequestAppendage :
        LET laid == LaidEnableOrderEntryRequestAppendage[at]
            read == DecodeEnableOrderEntryRequestAppendage(laid.sent)
        IN  /\ EncodeEnableOrderEntryRequestAppendage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Enable Order Entry Request Message laid out: what each field holds, and the bytes the model sends it as *)
LaidEnableOrderEntryRequestMessage ==
    << [ value |-> [ userRefNum                       |-> Placed(1, 4),
                     firm                             |-> Placed(5, 4),
                     enableOrderEntryRequestAppendage |-> <<LaidEnableOrderEntryRequestAppendage[1].value, LaidEnableOrderEntryRequestAppendage[1].value>> ],
         sent  |-> Placed(1, 8) \o <<0, 6>> \o LaidEnableOrderEntryRequestAppendage[1].sent \o LaidEnableOrderEntryRequestAppendage[1].sent ] >>

(* Enable Order Entry Request Message writes every byte where the model places it, and reads it from there *)
LayoutEnableOrderEntryRequestMessage ==
    \A at \in DOMAIN LaidEnableOrderEntryRequestMessage :
        LET laid == LaidEnableOrderEntryRequestMessage[at]
            read == DecodeEnableOrderEntryRequestMessage(laid.sent)
        IN  /\ EncodeEnableOrderEntryRequestMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Unsequenced Data Packet laid out: what each field holds, and the bytes the model sends it as *)
LaidUnsequencedDataPacket ==
    << [ value |-> [ unsequencedMessage |-> [tag |-> EnterOrderMessageCode, body |-> LaidEnterOrderMessage[1].value] ],
         sent  |-> <<79>> \o LaidEnterOrderMessage[1].sent ],
       [ value |-> [ unsequencedMessage |-> [tag |-> ReplaceOrderMessageCode, body |-> LaidReplaceOrderMessage[1].value] ],
         sent  |-> <<85>> \o LaidReplaceOrderMessage[1].sent ],
       [ value |-> [ unsequencedMessage |-> [tag |-> CancelOrderMessageCode, body |-> LaidCancelOrderMessage[1].value] ],
         sent  |-> <<88>> \o LaidCancelOrderMessage[1].sent ],
       [ value |-> [ unsequencedMessage |-> [tag |-> ModifyOrderMessageCode, body |-> LaidModifyOrderMessage[1].value] ],
         sent  |-> <<77>> \o LaidModifyOrderMessage[1].sent ],
       [ value |-> [ unsequencedMessage |-> [tag |-> AccountQueryMessageCode, body |-> LaidAccountQueryMessage[1].value] ],
         sent  |-> <<81>> \o LaidAccountQueryMessage[1].sent ],
       [ value |-> [ unsequencedMessage |-> [tag |-> MassCancelRequestMessageCode, body |-> LaidMassCancelRequestMessage[1].value] ],
         sent  |-> <<67>> \o LaidMassCancelRequestMessage[1].sent ],
       [ value |-> [ unsequencedMessage |-> [tag |-> DisableOrderEntryRequestMessageCode, body |-> LaidDisableOrderEntryRequestMessage[1].value] ],
         sent  |-> <<68>> \o LaidDisableOrderEntryRequestMessage[1].sent ],
       [ value |-> [ unsequencedMessage |-> [tag |-> EnableOrderEntryRequestMessageCode, body |-> LaidEnableOrderEntryRequestMessage[1].value] ],
         sent  |-> <<69>> \o LaidEnableOrderEntryRequestMessage[1].sent ] >>

(* Unsequenced Data Packet writes every byte where the model places it, and reads it from there *)
LayoutUnsequencedDataPacket ==
    \A at \in DOMAIN LaidUnsequencedDataPacket :
        LET laid == LaidUnsequencedDataPacket[at]
            read == DecodeUnsequencedDataPacket(laid.sent)
        IN  /\ EncodeUnsequencedDataPacket(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Client Soup Bin Tcp Packet laid out: what each field holds, and the bytes the model sends it as *)
LaidClientSoupBinTcpPacket ==
    << [ value |-> [ clientPayload |-> [tag |-> DebugPacketCode, body |-> LaidDebugPacket[1].value] ],
         sent  |-> <<0, 4, 43>> \o LaidDebugPacket[1].sent ],
       [ value |-> [ clientPayload |-> [tag |-> LoginRequestPacketCode, body |-> LaidLoginRequestPacket[1].value] ],
         sent  |-> <<0, 47, 76>> \o LaidLoginRequestPacket[1].sent ],
       [ value |-> [ clientPayload |-> [tag |-> UnsequencedDataPacketCode, body |-> LaidUnsequencedDataPacket[1].value] ],
         sent  |-> <<0, 60, 85>> \o LaidUnsequencedDataPacket[1].sent ],
       [ value |-> [ clientPayload |-> [tag |-> ClientHeartbeatCode, body |-> [empty |-> 0]] ],
         sent  |-> <<0, 1, 82>> ],
       [ value |-> [ clientPayload |-> [tag |-> LogoutRequestCode, body |-> [empty |-> 0]] ],
         sent  |-> <<0, 1, 79>> ] >>

(* Client Soup Bin Tcp Packet writes every byte where the model places it, and reads it from there *)
LayoutClientSoupBinTcpPacket ==
    \A at \in DOMAIN LaidClientSoupBinTcpPacket :
        LET laid == LaidClientSoupBinTcpPacket[at]
            read == DecodeClientSoupBinTcpPacket(laid.sent)
        IN  /\ EncodeClientSoupBinTcpPacket(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Client Packet laid out: what each field holds, and the bytes the model sends it as *)
LaidClientPacket ==
    << [ value |-> [ clientSoupBinTcpPacket |-> <<LaidClientSoupBinTcpPacket[1].value, LaidClientSoupBinTcpPacket[2].value>> ],
         sent  |-> LaidClientSoupBinTcpPacket[1].sent \o LaidClientSoupBinTcpPacket[2].sent ] >>

(* Client Packet writes every byte where the model places it, and reads it from there *)
LayoutClientPacket ==
    \A at \in DOMAIN LaidClientPacket :
        LET laid == LaidClientPacket[at]
            read == DecodeClientPacket(laid.sent)
        IN  /\ EncodeClientPacket(laid.value) = laid.sent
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

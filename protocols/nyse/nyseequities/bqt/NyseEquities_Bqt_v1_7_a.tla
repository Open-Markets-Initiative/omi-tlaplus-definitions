---------------------- MODULE NyseEquities_Bqt_v1_7_a ----------------------
(***************************************************************************)
(* New York Stock Exchange Best Quote And Trade v1.7.a                     *)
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
(* Note: a Current Refresh Pkt of any value but 1 carries none of them.    *)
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
(* Send Time: 8 bytes                                                      *)
(***************************************************************************)

SendTime ==
    [ seconds     : Sample(4),
      nanoseconds : Sample(4) ]

EncodeSendTime(message) ==
    message.seconds
        \o message.nanoseconds

DecodeSendTime(bytes) ==
    LET seconds == ReadBytes(bytes, 4) IN IF ~seconds.ok THEN Fail ELSE
    LET nanoseconds == ReadBytes(seconds.rest, 4) IN IF ~nanoseconds.ok THEN Fail ELSE
    Ok([ seconds     |-> seconds.value,
         nanoseconds |-> nanoseconds.value ], nanoseconds.rest)

ZeroSendTime ==
    [ seconds     |-> [i \in 1 .. 4 |-> 0],
      nanoseconds |-> [i \in 1 .. 4 |-> 0] ]

(* Send Time at zero, then each field in turn at the values it is checked at *)
CheckedSendTime ==
    { ZeroSendTime }
        \cup { [ZeroSendTime EXCEPT !.seconds = one] : one \in Sample(4) }
        \cup { [ZeroSendTime EXCEPT !.nanoseconds = one] : one \in Sample(4) }

(***************************************************************************)
(* Sequence Number Reset Message: 10 bytes                                 *)
(***************************************************************************)

SequenceNumberResetMessage ==
    [ sourceTime   : Sample(4),
      sourceTimeNs : Sample(4),
      productId    : Sample(1),
      channelId    : Sample(1) ]

EncodeSequenceNumberResetMessage(message) ==
    message.sourceTime
        \o message.sourceTimeNs
        \o message.productId
        \o message.channelId

DecodeSequenceNumberResetMessage(bytes) ==
    LET sourceTime == ReadBytes(bytes, 4) IN IF ~sourceTime.ok THEN Fail ELSE
    LET sourceTimeNs == ReadBytes(sourceTime.rest, 4) IN IF ~sourceTimeNs.ok THEN Fail ELSE
    LET productId == ReadBytes(sourceTimeNs.rest, 1) IN IF ~productId.ok THEN Fail ELSE
    LET channelId == ReadBytes(productId.rest, 1) IN IF ~channelId.ok THEN Fail ELSE
    Ok([ sourceTime   |-> sourceTime.value,
         sourceTimeNs |-> sourceTimeNs.value,
         productId    |-> productId.value,
         channelId    |-> channelId.value ], channelId.rest)

ZeroSequenceNumberResetMessage ==
    [ sourceTime   |-> [i \in 1 .. 4 |-> 0],
      sourceTimeNs |-> [i \in 1 .. 4 |-> 0],
      productId    |-> [i \in 1 .. 1 |-> 0],
      channelId    |-> [i \in 1 .. 1 |-> 0] ]

(* Sequence Number Reset Message at zero, then each field in turn at the values it is checked at *)
CheckedSequenceNumberResetMessage ==
    { ZeroSequenceNumberResetMessage }
        \cup { [ZeroSequenceNumberResetMessage EXCEPT !.sourceTime = one] : one \in Sample(4) }
        \cup { [ZeroSequenceNumberResetMessage EXCEPT !.sourceTimeNs = one] : one \in Sample(4) }
        \cup { [ZeroSequenceNumberResetMessage EXCEPT !.productId = one] : one \in Sample(1) }
        \cup { [ZeroSequenceNumberResetMessage EXCEPT !.channelId = one] : one \in Sample(1) }

(***************************************************************************)
(* Symbol Index Mapping Message: 40 bytes                                  *)
(***************************************************************************)

SymbolIndexMappingMessage ==
    [ symbolIndex     : Sample(4),
      symbol          : Sample(11),
      reserved1       : Sample(1),
      marketId        : Sample(2),
      systemId        : Sample(1),
      exchangeCode    : Sample(1),
      priceScaleCode  : Sample(1),
      securityType    : Sample(1),
      lotSize         : Sample(2),
      prevClosePrice  : Sample(4),
      prevCloseVolume : Sample(4),
      priceResolution : Sample(1),
      roundLot        : Sample(1),
      mpv             : Sample(2),
      unitOfTrade     : Sample(2),
      reserved2       : Sample(2) ]

EncodeSymbolIndexMappingMessage(message) ==
    message.symbolIndex
        \o message.symbol
        \o message.reserved1
        \o message.marketId
        \o message.systemId
        \o message.exchangeCode
        \o message.priceScaleCode
        \o message.securityType
        \o message.lotSize
        \o message.prevClosePrice
        \o message.prevCloseVolume
        \o message.priceResolution
        \o message.roundLot
        \o message.mpv
        \o message.unitOfTrade
        \o message.reserved2

DecodeSymbolIndexMappingMessage(bytes) ==
    LET symbolIndex == ReadBytes(bytes, 4) IN IF ~symbolIndex.ok THEN Fail ELSE
    LET symbol == ReadBytes(symbolIndex.rest, 11) IN IF ~symbol.ok THEN Fail ELSE
    LET reserved1 == ReadBytes(symbol.rest, 1) IN IF ~reserved1.ok THEN Fail ELSE
    LET marketId == ReadBytes(reserved1.rest, 2) IN IF ~marketId.ok THEN Fail ELSE
    LET systemId == ReadBytes(marketId.rest, 1) IN IF ~systemId.ok THEN Fail ELSE
    LET exchangeCode == ReadBytes(systemId.rest, 1) IN IF ~exchangeCode.ok THEN Fail ELSE
    LET priceScaleCode == ReadBytes(exchangeCode.rest, 1) IN IF ~priceScaleCode.ok THEN Fail ELSE
    LET securityType == ReadBytes(priceScaleCode.rest, 1) IN IF ~securityType.ok THEN Fail ELSE
    LET lotSize == ReadBytes(securityType.rest, 2) IN IF ~lotSize.ok THEN Fail ELSE
    LET prevClosePrice == ReadBytes(lotSize.rest, 4) IN IF ~prevClosePrice.ok THEN Fail ELSE
    LET prevCloseVolume == ReadBytes(prevClosePrice.rest, 4) IN IF ~prevCloseVolume.ok THEN Fail ELSE
    LET priceResolution == ReadBytes(prevCloseVolume.rest, 1) IN IF ~priceResolution.ok THEN Fail ELSE
    LET roundLot == ReadBytes(priceResolution.rest, 1) IN IF ~roundLot.ok THEN Fail ELSE
    LET mpv == ReadBytes(roundLot.rest, 2) IN IF ~mpv.ok THEN Fail ELSE
    LET unitOfTrade == ReadBytes(mpv.rest, 2) IN IF ~unitOfTrade.ok THEN Fail ELSE
    LET reserved2 == ReadBytes(unitOfTrade.rest, 2) IN IF ~reserved2.ok THEN Fail ELSE
    Ok([ symbolIndex     |-> symbolIndex.value,
         symbol          |-> symbol.value,
         reserved1       |-> reserved1.value,
         marketId        |-> marketId.value,
         systemId        |-> systemId.value,
         exchangeCode    |-> exchangeCode.value,
         priceScaleCode  |-> priceScaleCode.value,
         securityType    |-> securityType.value,
         lotSize         |-> lotSize.value,
         prevClosePrice  |-> prevClosePrice.value,
         prevCloseVolume |-> prevCloseVolume.value,
         priceResolution |-> priceResolution.value,
         roundLot        |-> roundLot.value,
         mpv             |-> mpv.value,
         unitOfTrade     |-> unitOfTrade.value,
         reserved2       |-> reserved2.value ], reserved2.rest)

ZeroSymbolIndexMappingMessage ==
    [ symbolIndex     |-> [i \in 1 .. 4 |-> 0],
      symbol          |-> [i \in 1 .. 11 |-> 0],
      reserved1       |-> [i \in 1 .. 1 |-> 0],
      marketId        |-> [i \in 1 .. 2 |-> 0],
      systemId        |-> [i \in 1 .. 1 |-> 0],
      exchangeCode    |-> [i \in 1 .. 1 |-> 0],
      priceScaleCode  |-> [i \in 1 .. 1 |-> 0],
      securityType    |-> [i \in 1 .. 1 |-> 0],
      lotSize         |-> [i \in 1 .. 2 |-> 0],
      prevClosePrice  |-> [i \in 1 .. 4 |-> 0],
      prevCloseVolume |-> [i \in 1 .. 4 |-> 0],
      priceResolution |-> [i \in 1 .. 1 |-> 0],
      roundLot        |-> [i \in 1 .. 1 |-> 0],
      mpv             |-> [i \in 1 .. 2 |-> 0],
      unitOfTrade     |-> [i \in 1 .. 2 |-> 0],
      reserved2       |-> [i \in 1 .. 2 |-> 0] ]

(* Symbol Index Mapping Message at zero, then each field in turn at the values it is checked at *)
CheckedSymbolIndexMappingMessage ==
    { ZeroSymbolIndexMappingMessage }
        \cup { [ZeroSymbolIndexMappingMessage EXCEPT !.symbolIndex = one] : one \in Sample(4) }
        \cup { [ZeroSymbolIndexMappingMessage EXCEPT !.symbol = one] : one \in Sample(11) }
        \cup { [ZeroSymbolIndexMappingMessage EXCEPT !.reserved1 = one] : one \in Sample(1) }
        \cup { [ZeroSymbolIndexMappingMessage EXCEPT !.marketId = one] : one \in Sample(2) }
        \cup { [ZeroSymbolIndexMappingMessage EXCEPT !.systemId = one] : one \in Sample(1) }
        \cup { [ZeroSymbolIndexMappingMessage EXCEPT !.exchangeCode = one] : one \in Sample(1) }
        \cup { [ZeroSymbolIndexMappingMessage EXCEPT !.priceScaleCode = one] : one \in Sample(1) }
        \cup { [ZeroSymbolIndexMappingMessage EXCEPT !.securityType = one] : one \in Sample(1) }
        \cup { [ZeroSymbolIndexMappingMessage EXCEPT !.lotSize = one] : one \in Sample(2) }
        \cup { [ZeroSymbolIndexMappingMessage EXCEPT !.prevClosePrice = one] : one \in Sample(4) }
        \cup { [ZeroSymbolIndexMappingMessage EXCEPT !.prevCloseVolume = one] : one \in Sample(4) }
        \cup { [ZeroSymbolIndexMappingMessage EXCEPT !.priceResolution = one] : one \in Sample(1) }
        \cup { [ZeroSymbolIndexMappingMessage EXCEPT !.roundLot = one] : one \in Sample(1) }
        \cup { [ZeroSymbolIndexMappingMessage EXCEPT !.mpv = one] : one \in Sample(2) }
        \cup { [ZeroSymbolIndexMappingMessage EXCEPT !.unitOfTrade = one] : one \in Sample(2) }
        \cup { [ZeroSymbolIndexMappingMessage EXCEPT !.reserved2 = one] : one \in Sample(2) }

(***************************************************************************)
(* Retransmission Request Message: 20 bytes                                *)
(***************************************************************************)

RetransmissionRequestMessage ==
    [ beginSeqNum : Sample(4),
      endSeqNum   : Sample(4),
      sourceId    : Sample(10),
      productId   : Sample(1),
      channelId   : Sample(1) ]

EncodeRetransmissionRequestMessage(message) ==
    message.beginSeqNum
        \o message.endSeqNum
        \o message.sourceId
        \o message.productId
        \o message.channelId

DecodeRetransmissionRequestMessage(bytes) ==
    LET beginSeqNum == ReadBytes(bytes, 4) IN IF ~beginSeqNum.ok THEN Fail ELSE
    LET endSeqNum == ReadBytes(beginSeqNum.rest, 4) IN IF ~endSeqNum.ok THEN Fail ELSE
    LET sourceId == ReadBytes(endSeqNum.rest, 10) IN IF ~sourceId.ok THEN Fail ELSE
    LET productId == ReadBytes(sourceId.rest, 1) IN IF ~productId.ok THEN Fail ELSE
    LET channelId == ReadBytes(productId.rest, 1) IN IF ~channelId.ok THEN Fail ELSE
    Ok([ beginSeqNum |-> beginSeqNum.value,
         endSeqNum   |-> endSeqNum.value,
         sourceId    |-> sourceId.value,
         productId   |-> productId.value,
         channelId   |-> channelId.value ], channelId.rest)

ZeroRetransmissionRequestMessage ==
    [ beginSeqNum |-> [i \in 1 .. 4 |-> 0],
      endSeqNum   |-> [i \in 1 .. 4 |-> 0],
      sourceId    |-> [i \in 1 .. 10 |-> 0],
      productId   |-> [i \in 1 .. 1 |-> 0],
      channelId   |-> [i \in 1 .. 1 |-> 0] ]

(* Retransmission Request Message at zero, then each field in turn at the values it is checked at *)
CheckedRetransmissionRequestMessage ==
    { ZeroRetransmissionRequestMessage }
        \cup { [ZeroRetransmissionRequestMessage EXCEPT !.beginSeqNum = one] : one \in Sample(4) }
        \cup { [ZeroRetransmissionRequestMessage EXCEPT !.endSeqNum = one] : one \in Sample(4) }
        \cup { [ZeroRetransmissionRequestMessage EXCEPT !.sourceId = one] : one \in Sample(10) }
        \cup { [ZeroRetransmissionRequestMessage EXCEPT !.productId = one] : one \in Sample(1) }
        \cup { [ZeroRetransmissionRequestMessage EXCEPT !.channelId = one] : one \in Sample(1) }

(***************************************************************************)
(* Request Response Message: 25 bytes                                      *)
(***************************************************************************)

RequestResponseMessage ==
    [ requestSeqNum : Sample(4),
      beginSeqNum   : Sample(4),
      endSeqNum     : Sample(4),
      sourceId      : Sample(10),
      productId     : Sample(1),
      channelId     : Sample(1),
      status        : Sample(1) ]

EncodeRequestResponseMessage(message) ==
    message.requestSeqNum
        \o message.beginSeqNum
        \o message.endSeqNum
        \o message.sourceId
        \o message.productId
        \o message.channelId
        \o message.status

DecodeRequestResponseMessage(bytes) ==
    LET requestSeqNum == ReadBytes(bytes, 4) IN IF ~requestSeqNum.ok THEN Fail ELSE
    LET beginSeqNum == ReadBytes(requestSeqNum.rest, 4) IN IF ~beginSeqNum.ok THEN Fail ELSE
    LET endSeqNum == ReadBytes(beginSeqNum.rest, 4) IN IF ~endSeqNum.ok THEN Fail ELSE
    LET sourceId == ReadBytes(endSeqNum.rest, 10) IN IF ~sourceId.ok THEN Fail ELSE
    LET productId == ReadBytes(sourceId.rest, 1) IN IF ~productId.ok THEN Fail ELSE
    LET channelId == ReadBytes(productId.rest, 1) IN IF ~channelId.ok THEN Fail ELSE
    LET status == ReadBytes(channelId.rest, 1) IN IF ~status.ok THEN Fail ELSE
    Ok([ requestSeqNum |-> requestSeqNum.value,
         beginSeqNum   |-> beginSeqNum.value,
         endSeqNum     |-> endSeqNum.value,
         sourceId      |-> sourceId.value,
         productId     |-> productId.value,
         channelId     |-> channelId.value,
         status        |-> status.value ], status.rest)

ZeroRequestResponseMessage ==
    [ requestSeqNum |-> [i \in 1 .. 4 |-> 0],
      beginSeqNum   |-> [i \in 1 .. 4 |-> 0],
      endSeqNum     |-> [i \in 1 .. 4 |-> 0],
      sourceId      |-> [i \in 1 .. 10 |-> 0],
      productId     |-> [i \in 1 .. 1 |-> 0],
      channelId     |-> [i \in 1 .. 1 |-> 0],
      status        |-> [i \in 1 .. 1 |-> 0] ]

(* Request Response Message at zero, then each field in turn at the values it is checked at *)
CheckedRequestResponseMessage ==
    { ZeroRequestResponseMessage }
        \cup { [ZeroRequestResponseMessage EXCEPT !.requestSeqNum = one] : one \in Sample(4) }
        \cup { [ZeroRequestResponseMessage EXCEPT !.beginSeqNum = one] : one \in Sample(4) }
        \cup { [ZeroRequestResponseMessage EXCEPT !.endSeqNum = one] : one \in Sample(4) }
        \cup { [ZeroRequestResponseMessage EXCEPT !.sourceId = one] : one \in Sample(10) }
        \cup { [ZeroRequestResponseMessage EXCEPT !.productId = one] : one \in Sample(1) }
        \cup { [ZeroRequestResponseMessage EXCEPT !.channelId = one] : one \in Sample(1) }
        \cup { [ZeroRequestResponseMessage EXCEPT !.status = one] : one \in Sample(1) }

(***************************************************************************)
(* Heartbeat Response Message: 10 bytes                                    *)
(***************************************************************************)

HeartbeatResponseMessage ==
    [ sourceId : Sample(10) ]

EncodeHeartbeatResponseMessage(message) ==
    message.sourceId

DecodeHeartbeatResponseMessage(bytes) ==
    LET sourceId == ReadBytes(bytes, 10) IN IF ~sourceId.ok THEN Fail ELSE
    Ok([ sourceId |-> sourceId.value ], sourceId.rest)

ZeroHeartbeatResponseMessage ==
    [ sourceId |-> [i \in 1 .. 10 |-> 0] ]

(* Heartbeat Response Message at zero, then each field in turn at the values it is checked at *)
CheckedHeartbeatResponseMessage ==
    { ZeroHeartbeatResponseMessage }
        \cup { [ZeroHeartbeatResponseMessage EXCEPT !.sourceId = one] : one \in Sample(10) }

(***************************************************************************)
(* Symbol Index Mapping Request Message: 17 bytes                          *)
(***************************************************************************)

SymbolIndexMappingRequestMessage ==
    [ symbolIndex      : Sample(4),
      sourceId         : Sample(10),
      productId        : Sample(1),
      channelId        : Sample(1),
      retransmitMethod : Sample(1) ]

EncodeSymbolIndexMappingRequestMessage(message) ==
    message.symbolIndex
        \o message.sourceId
        \o message.productId
        \o message.channelId
        \o message.retransmitMethod

DecodeSymbolIndexMappingRequestMessage(bytes) ==
    LET symbolIndex == ReadBytes(bytes, 4) IN IF ~symbolIndex.ok THEN Fail ELSE
    LET sourceId == ReadBytes(symbolIndex.rest, 10) IN IF ~sourceId.ok THEN Fail ELSE
    LET productId == ReadBytes(sourceId.rest, 1) IN IF ~productId.ok THEN Fail ELSE
    LET channelId == ReadBytes(productId.rest, 1) IN IF ~channelId.ok THEN Fail ELSE
    LET retransmitMethod == ReadBytes(channelId.rest, 1) IN IF ~retransmitMethod.ok THEN Fail ELSE
    Ok([ symbolIndex      |-> symbolIndex.value,
         sourceId         |-> sourceId.value,
         productId        |-> productId.value,
         channelId        |-> channelId.value,
         retransmitMethod |-> retransmitMethod.value ], retransmitMethod.rest)

ZeroSymbolIndexMappingRequestMessage ==
    [ symbolIndex      |-> [i \in 1 .. 4 |-> 0],
      sourceId         |-> [i \in 1 .. 10 |-> 0],
      productId        |-> [i \in 1 .. 1 |-> 0],
      channelId        |-> [i \in 1 .. 1 |-> 0],
      retransmitMethod |-> [i \in 1 .. 1 |-> 0] ]

(* Symbol Index Mapping Request Message at zero, then each field in turn at the values it is checked at *)
CheckedSymbolIndexMappingRequestMessage ==
    { ZeroSymbolIndexMappingRequestMessage }
        \cup { [ZeroSymbolIndexMappingRequestMessage EXCEPT !.symbolIndex = one] : one \in Sample(4) }
        \cup { [ZeroSymbolIndexMappingRequestMessage EXCEPT !.sourceId = one] : one \in Sample(10) }
        \cup { [ZeroSymbolIndexMappingRequestMessage EXCEPT !.productId = one] : one \in Sample(1) }
        \cup { [ZeroSymbolIndexMappingRequestMessage EXCEPT !.channelId = one] : one \in Sample(1) }
        \cup { [ZeroSymbolIndexMappingRequestMessage EXCEPT !.retransmitMethod = one] : one \in Sample(1) }

(***************************************************************************)
(* Refresh Request Message: 16 bytes                                       *)
(***************************************************************************)

RefreshRequestMessage ==
    [ symbolIndex : Sample(4),
      sourceId    : Sample(10),
      productId   : Sample(1),
      channelId   : Sample(1) ]

EncodeRefreshRequestMessage(message) ==
    message.symbolIndex
        \o message.sourceId
        \o message.productId
        \o message.channelId

DecodeRefreshRequestMessage(bytes) ==
    LET symbolIndex == ReadBytes(bytes, 4) IN IF ~symbolIndex.ok THEN Fail ELSE
    LET sourceId == ReadBytes(symbolIndex.rest, 10) IN IF ~sourceId.ok THEN Fail ELSE
    LET productId == ReadBytes(sourceId.rest, 1) IN IF ~productId.ok THEN Fail ELSE
    LET channelId == ReadBytes(productId.rest, 1) IN IF ~channelId.ok THEN Fail ELSE
    Ok([ symbolIndex |-> symbolIndex.value,
         sourceId    |-> sourceId.value,
         productId   |-> productId.value,
         channelId   |-> channelId.value ], channelId.rest)

ZeroRefreshRequestMessage ==
    [ symbolIndex |-> [i \in 1 .. 4 |-> 0],
      sourceId    |-> [i \in 1 .. 10 |-> 0],
      productId   |-> [i \in 1 .. 1 |-> 0],
      channelId   |-> [i \in 1 .. 1 |-> 0] ]

(* Refresh Request Message at zero, then each field in turn at the values it is checked at *)
CheckedRefreshRequestMessage ==
    { ZeroRefreshRequestMessage }
        \cup { [ZeroRefreshRequestMessage EXCEPT !.symbolIndex = one] : one \in Sample(4) }
        \cup { [ZeroRefreshRequestMessage EXCEPT !.sourceId = one] : one \in Sample(10) }
        \cup { [ZeroRefreshRequestMessage EXCEPT !.productId = one] : one \in Sample(1) }
        \cup { [ZeroRefreshRequestMessage EXCEPT !.channelId = one] : one \in Sample(1) }

(***************************************************************************)
(* Message Unavailable Message: 10 bytes                                   *)
(***************************************************************************)

MessageUnavailableMessage ==
    [ beginSeqNum : Sample(4),
      endSeqNum   : Sample(4),
      productId   : Sample(1),
      channelId   : Sample(1) ]

EncodeMessageUnavailableMessage(message) ==
    message.beginSeqNum
        \o message.endSeqNum
        \o message.productId
        \o message.channelId

DecodeMessageUnavailableMessage(bytes) ==
    LET beginSeqNum == ReadBytes(bytes, 4) IN IF ~beginSeqNum.ok THEN Fail ELSE
    LET endSeqNum == ReadBytes(beginSeqNum.rest, 4) IN IF ~endSeqNum.ok THEN Fail ELSE
    LET productId == ReadBytes(endSeqNum.rest, 1) IN IF ~productId.ok THEN Fail ELSE
    LET channelId == ReadBytes(productId.rest, 1) IN IF ~channelId.ok THEN Fail ELSE
    Ok([ beginSeqNum |-> beginSeqNum.value,
         endSeqNum   |-> endSeqNum.value,
         productId   |-> productId.value,
         channelId   |-> channelId.value ], channelId.rest)

ZeroMessageUnavailableMessage ==
    [ beginSeqNum |-> [i \in 1 .. 4 |-> 0],
      endSeqNum   |-> [i \in 1 .. 4 |-> 0],
      productId   |-> [i \in 1 .. 1 |-> 0],
      channelId   |-> [i \in 1 .. 1 |-> 0] ]

(* Message Unavailable Message at zero, then each field in turn at the values it is checked at *)
CheckedMessageUnavailableMessage ==
    { ZeroMessageUnavailableMessage }
        \cup { [ZeroMessageUnavailableMessage EXCEPT !.beginSeqNum = one] : one \in Sample(4) }
        \cup { [ZeroMessageUnavailableMessage EXCEPT !.endSeqNum = one] : one \in Sample(4) }
        \cup { [ZeroMessageUnavailableMessage EXCEPT !.productId = one] : one \in Sample(1) }
        \cup { [ZeroMessageUnavailableMessage EXCEPT !.channelId = one] : one \in Sample(1) }

(***************************************************************************)
(* Consolidated Symbol Clear Message: 18 bytes                             *)
(***************************************************************************)

ConsolidatedSymbolClearMessage ==
    [ sourceTime          : Sample(4),
      sourceTimeNs        : Sample(4),
      symbolIndex         : Sample(4),
      nextSourceSeqNumber : Sample(4),
      marketId            : Sample(2) ]

EncodeConsolidatedSymbolClearMessage(message) ==
    message.sourceTime
        \o message.sourceTimeNs
        \o message.symbolIndex
        \o message.nextSourceSeqNumber
        \o message.marketId

DecodeConsolidatedSymbolClearMessage(bytes) ==
    LET sourceTime == ReadBytes(bytes, 4) IN IF ~sourceTime.ok THEN Fail ELSE
    LET sourceTimeNs == ReadBytes(sourceTime.rest, 4) IN IF ~sourceTimeNs.ok THEN Fail ELSE
    LET symbolIndex == ReadBytes(sourceTimeNs.rest, 4) IN IF ~symbolIndex.ok THEN Fail ELSE
    LET nextSourceSeqNumber == ReadBytes(symbolIndex.rest, 4) IN IF ~nextSourceSeqNumber.ok THEN Fail ELSE
    LET marketId == ReadBytes(nextSourceSeqNumber.rest, 2) IN IF ~marketId.ok THEN Fail ELSE
    Ok([ sourceTime          |-> sourceTime.value,
         sourceTimeNs        |-> sourceTimeNs.value,
         symbolIndex         |-> symbolIndex.value,
         nextSourceSeqNumber |-> nextSourceSeqNumber.value,
         marketId            |-> marketId.value ], marketId.rest)

ZeroConsolidatedSymbolClearMessage ==
    [ sourceTime          |-> [i \in 1 .. 4 |-> 0],
      sourceTimeNs        |-> [i \in 1 .. 4 |-> 0],
      symbolIndex         |-> [i \in 1 .. 4 |-> 0],
      nextSourceSeqNumber |-> [i \in 1 .. 4 |-> 0],
      marketId            |-> [i \in 1 .. 2 |-> 0] ]

(* Consolidated Symbol Clear Message at zero, then each field in turn at the values it is checked at *)
CheckedConsolidatedSymbolClearMessage ==
    { ZeroConsolidatedSymbolClearMessage }
        \cup { [ZeroConsolidatedSymbolClearMessage EXCEPT !.sourceTime = one] : one \in Sample(4) }
        \cup { [ZeroConsolidatedSymbolClearMessage EXCEPT !.sourceTimeNs = one] : one \in Sample(4) }
        \cup { [ZeroConsolidatedSymbolClearMessage EXCEPT !.symbolIndex = one] : one \in Sample(4) }
        \cup { [ZeroConsolidatedSymbolClearMessage EXCEPT !.nextSourceSeqNumber = one] : one \in Sample(4) }
        \cup { [ZeroConsolidatedSymbolClearMessage EXCEPT !.marketId = one] : one \in Sample(2) }

(***************************************************************************)
(* Consolidated Trading Session Change Message: 19 bytes                   *)
(***************************************************************************)

ConsolidatedTradingSessionChangeMessage ==
    [ sourceTime      : Sample(4),
      sourceTimeNs    : Sample(4),
      symbolIndex     : Sample(4),
      symbolSeqNumber : Sample(4),
      tradeSession    : Sample(1),
      marketId        : Sample(2) ]

EncodeConsolidatedTradingSessionChangeMessage(message) ==
    message.sourceTime
        \o message.sourceTimeNs
        \o message.symbolIndex
        \o message.symbolSeqNumber
        \o message.tradeSession
        \o message.marketId

DecodeConsolidatedTradingSessionChangeMessage(bytes) ==
    LET sourceTime == ReadBytes(bytes, 4) IN IF ~sourceTime.ok THEN Fail ELSE
    LET sourceTimeNs == ReadBytes(sourceTime.rest, 4) IN IF ~sourceTimeNs.ok THEN Fail ELSE
    LET symbolIndex == ReadBytes(sourceTimeNs.rest, 4) IN IF ~symbolIndex.ok THEN Fail ELSE
    LET symbolSeqNumber == ReadBytes(symbolIndex.rest, 4) IN IF ~symbolSeqNumber.ok THEN Fail ELSE
    LET tradeSession == ReadBytes(symbolSeqNumber.rest, 1) IN IF ~tradeSession.ok THEN Fail ELSE
    LET marketId == ReadBytes(tradeSession.rest, 2) IN IF ~marketId.ok THEN Fail ELSE
    Ok([ sourceTime      |-> sourceTime.value,
         sourceTimeNs    |-> sourceTimeNs.value,
         symbolIndex     |-> symbolIndex.value,
         symbolSeqNumber |-> symbolSeqNumber.value,
         tradeSession    |-> tradeSession.value,
         marketId        |-> marketId.value ], marketId.rest)

ZeroConsolidatedTradingSessionChangeMessage ==
    [ sourceTime      |-> [i \in 1 .. 4 |-> 0],
      sourceTimeNs    |-> [i \in 1 .. 4 |-> 0],
      symbolIndex     |-> [i \in 1 .. 4 |-> 0],
      symbolSeqNumber |-> [i \in 1 .. 4 |-> 0],
      tradeSession    |-> [i \in 1 .. 1 |-> 0],
      marketId        |-> [i \in 1 .. 2 |-> 0] ]

(* Consolidated Trading Session Change Message at zero, then each field in turn at the values it is checked at *)
CheckedConsolidatedTradingSessionChangeMessage ==
    { ZeroConsolidatedTradingSessionChangeMessage }
        \cup { [ZeroConsolidatedTradingSessionChangeMessage EXCEPT !.sourceTime = one] : one \in Sample(4) }
        \cup { [ZeroConsolidatedTradingSessionChangeMessage EXCEPT !.sourceTimeNs = one] : one \in Sample(4) }
        \cup { [ZeroConsolidatedTradingSessionChangeMessage EXCEPT !.symbolIndex = one] : one \in Sample(4) }
        \cup { [ZeroConsolidatedTradingSessionChangeMessage EXCEPT !.symbolSeqNumber = one] : one \in Sample(4) }
        \cup { [ZeroConsolidatedTradingSessionChangeMessage EXCEPT !.tradeSession = one] : one \in Sample(1) }
        \cup { [ZeroConsolidatedTradingSessionChangeMessage EXCEPT !.marketId = one] : one \in Sample(2) }

(***************************************************************************)
(* Consolidated Security Status Message: 42 bytes                          *)
(***************************************************************************)

ConsolidatedSecurityStatusMessage ==
    [ sourceTime              : Sample(4),
      sourceTimeNs            : Sample(4),
      symbolIndex             : Sample(4),
      symbolSeqNumber         : Sample(4),
      securityStatus          : Sample(1),
      haltCondition           : Sample(1),
      marketId                : Sample(2),
      reserved2               : Sample(2),
      price1                  : Sample(4),
      price2                  : Sample(4),
      ssrTriggeringExchangeId : Sample(1),
      ssrTriggeringVolume     : Sample(4),
      time                    : Sample(4),
      ssrState                : Sample(1),
      marketState             : Sample(1),
      sessionState            : Sample(1) ]

EncodeConsolidatedSecurityStatusMessage(message) ==
    message.sourceTime
        \o message.sourceTimeNs
        \o message.symbolIndex
        \o message.symbolSeqNumber
        \o message.securityStatus
        \o message.haltCondition
        \o message.marketId
        \o message.reserved2
        \o message.price1
        \o message.price2
        \o message.ssrTriggeringExchangeId
        \o message.ssrTriggeringVolume
        \o message.time
        \o message.ssrState
        \o message.marketState
        \o message.sessionState

DecodeConsolidatedSecurityStatusMessage(bytes) ==
    LET sourceTime == ReadBytes(bytes, 4) IN IF ~sourceTime.ok THEN Fail ELSE
    LET sourceTimeNs == ReadBytes(sourceTime.rest, 4) IN IF ~sourceTimeNs.ok THEN Fail ELSE
    LET symbolIndex == ReadBytes(sourceTimeNs.rest, 4) IN IF ~symbolIndex.ok THEN Fail ELSE
    LET symbolSeqNumber == ReadBytes(symbolIndex.rest, 4) IN IF ~symbolSeqNumber.ok THEN Fail ELSE
    LET securityStatus == ReadBytes(symbolSeqNumber.rest, 1) IN IF ~securityStatus.ok THEN Fail ELSE
    LET haltCondition == ReadBytes(securityStatus.rest, 1) IN IF ~haltCondition.ok THEN Fail ELSE
    LET marketId == ReadBytes(haltCondition.rest, 2) IN IF ~marketId.ok THEN Fail ELSE
    LET reserved2 == ReadBytes(marketId.rest, 2) IN IF ~reserved2.ok THEN Fail ELSE
    LET price1 == ReadBytes(reserved2.rest, 4) IN IF ~price1.ok THEN Fail ELSE
    LET price2 == ReadBytes(price1.rest, 4) IN IF ~price2.ok THEN Fail ELSE
    LET ssrTriggeringExchangeId == ReadBytes(price2.rest, 1) IN IF ~ssrTriggeringExchangeId.ok THEN Fail ELSE
    LET ssrTriggeringVolume == ReadBytes(ssrTriggeringExchangeId.rest, 4) IN IF ~ssrTriggeringVolume.ok THEN Fail ELSE
    LET time == ReadBytes(ssrTriggeringVolume.rest, 4) IN IF ~time.ok THEN Fail ELSE
    LET ssrState == ReadBytes(time.rest, 1) IN IF ~ssrState.ok THEN Fail ELSE
    LET marketState == ReadBytes(ssrState.rest, 1) IN IF ~marketState.ok THEN Fail ELSE
    LET sessionState == ReadBytes(marketState.rest, 1) IN IF ~sessionState.ok THEN Fail ELSE
    Ok([ sourceTime              |-> sourceTime.value,
         sourceTimeNs            |-> sourceTimeNs.value,
         symbolIndex             |-> symbolIndex.value,
         symbolSeqNumber         |-> symbolSeqNumber.value,
         securityStatus          |-> securityStatus.value,
         haltCondition           |-> haltCondition.value,
         marketId                |-> marketId.value,
         reserved2               |-> reserved2.value,
         price1                  |-> price1.value,
         price2                  |-> price2.value,
         ssrTriggeringExchangeId |-> ssrTriggeringExchangeId.value,
         ssrTriggeringVolume     |-> ssrTriggeringVolume.value,
         time                    |-> time.value,
         ssrState                |-> ssrState.value,
         marketState             |-> marketState.value,
         sessionState            |-> sessionState.value ], sessionState.rest)

ZeroConsolidatedSecurityStatusMessage ==
    [ sourceTime              |-> [i \in 1 .. 4 |-> 0],
      sourceTimeNs            |-> [i \in 1 .. 4 |-> 0],
      symbolIndex             |-> [i \in 1 .. 4 |-> 0],
      symbolSeqNumber         |-> [i \in 1 .. 4 |-> 0],
      securityStatus          |-> [i \in 1 .. 1 |-> 0],
      haltCondition           |-> [i \in 1 .. 1 |-> 0],
      marketId                |-> [i \in 1 .. 2 |-> 0],
      reserved2               |-> [i \in 1 .. 2 |-> 0],
      price1                  |-> [i \in 1 .. 4 |-> 0],
      price2                  |-> [i \in 1 .. 4 |-> 0],
      ssrTriggeringExchangeId |-> [i \in 1 .. 1 |-> 0],
      ssrTriggeringVolume     |-> [i \in 1 .. 4 |-> 0],
      time                    |-> [i \in 1 .. 4 |-> 0],
      ssrState                |-> [i \in 1 .. 1 |-> 0],
      marketState             |-> [i \in 1 .. 1 |-> 0],
      sessionState            |-> [i \in 1 .. 1 |-> 0] ]

(* Consolidated Security Status Message at zero, then each field in turn at the values it is checked at *)
CheckedConsolidatedSecurityStatusMessage ==
    { ZeroConsolidatedSecurityStatusMessage }
        \cup { [ZeroConsolidatedSecurityStatusMessage EXCEPT !.sourceTime = one] : one \in Sample(4) }
        \cup { [ZeroConsolidatedSecurityStatusMessage EXCEPT !.sourceTimeNs = one] : one \in Sample(4) }
        \cup { [ZeroConsolidatedSecurityStatusMessage EXCEPT !.symbolIndex = one] : one \in Sample(4) }
        \cup { [ZeroConsolidatedSecurityStatusMessage EXCEPT !.symbolSeqNumber = one] : one \in Sample(4) }
        \cup { [ZeroConsolidatedSecurityStatusMessage EXCEPT !.securityStatus = one] : one \in Sample(1) }
        \cup { [ZeroConsolidatedSecurityStatusMessage EXCEPT !.haltCondition = one] : one \in Sample(1) }
        \cup { [ZeroConsolidatedSecurityStatusMessage EXCEPT !.marketId = one] : one \in Sample(2) }
        \cup { [ZeroConsolidatedSecurityStatusMessage EXCEPT !.reserved2 = one] : one \in Sample(2) }
        \cup { [ZeroConsolidatedSecurityStatusMessage EXCEPT !.price1 = one] : one \in Sample(4) }
        \cup { [ZeroConsolidatedSecurityStatusMessage EXCEPT !.price2 = one] : one \in Sample(4) }
        \cup { [ZeroConsolidatedSecurityStatusMessage EXCEPT !.ssrTriggeringExchangeId = one] : one \in Sample(1) }
        \cup { [ZeroConsolidatedSecurityStatusMessage EXCEPT !.ssrTriggeringVolume = one] : one \in Sample(4) }
        \cup { [ZeroConsolidatedSecurityStatusMessage EXCEPT !.time = one] : one \in Sample(4) }
        \cup { [ZeroConsolidatedSecurityStatusMessage EXCEPT !.ssrState = one] : one \in Sample(1) }
        \cup { [ZeroConsolidatedSecurityStatusMessage EXCEPT !.marketState = one] : one \in Sample(1) }
        \cup { [ZeroConsolidatedSecurityStatusMessage EXCEPT !.sessionState = one] : one \in Sample(1) }

(***************************************************************************)
(* Full Refresh Header: 8 bytes                                            *)
(***************************************************************************)

FullRefreshHeader ==
    [ lastSeqNum       : Sample(4),
      lastSymbolSeqNum : Sample(4) ]

EncodeFullRefreshHeader(message) ==
    message.lastSeqNum
        \o message.lastSymbolSeqNum

DecodeFullRefreshHeader(bytes) ==
    LET lastSeqNum == ReadBytes(bytes, 4) IN IF ~lastSeqNum.ok THEN Fail ELSE
    LET lastSymbolSeqNum == ReadBytes(lastSeqNum.rest, 4) IN IF ~lastSymbolSeqNum.ok THEN Fail ELSE
    Ok([ lastSeqNum       |-> lastSeqNum.value,
         lastSymbolSeqNum |-> lastSymbolSeqNum.value ], lastSymbolSeqNum.rest)

ZeroFullRefreshHeader ==
    [ lastSeqNum       |-> [i \in 1 .. 4 |-> 0],
      lastSymbolSeqNum |-> [i \in 1 .. 4 |-> 0] ]

(* Full Refresh Header at zero, then each field in turn at the values it is checked at *)
CheckedFullRefreshHeader ==
    { ZeroFullRefreshHeader }
        \cup { [ZeroFullRefreshHeader EXCEPT !.lastSeqNum = one] : one \in Sample(4) }
        \cup { [ZeroFullRefreshHeader EXCEPT !.lastSymbolSeqNum = one] : one \in Sample(4) }

(***************************************************************************)
(* What Current Refresh Pkt decides is present                             *)
(***************************************************************************)

FullRefreshHeaderCode == 1  \* 0x01
CurrentRefreshPktNoneCode == 0  \* 

CurrentRefreshPktChoice ==
    [ tag : {FullRefreshHeaderCode}, body : FullRefreshHeader ]
        \cup [ tag : {CurrentRefreshPktNoneCode}, body : {[empty |-> 0]} ]

EncodeCurrentRefreshPktChoice(message) ==
    CASE message.tag = FullRefreshHeaderCode -> EncodeFullRefreshHeader(message.body)
      [] OTHER -> << >>

DecodeCurrentRefreshPktChoice(tag, bytes) ==
    LET read ==
            CASE tag = FullRefreshHeaderCode -> DecodeFullRefreshHeader(bytes)
              [] OTHER -> Ok([empty |-> 0], bytes)
    IN  IF ~read.ok THEN Fail ELSE Ok([tag |-> tag, body |-> read.value], read.rest)

ZeroCurrentRefreshPktChoice == [tag |-> FullRefreshHeaderCode, body |-> ZeroFullRefreshHeader]

(* Each Current Refresh Pkt in turn, at the values the message it names is checked at *)
CheckedCurrentRefreshPktChoice ==
    { [tag |-> FullRefreshHeaderCode, body |-> one] : one \in CheckedFullRefreshHeader }
        \cup { [tag |-> CurrentRefreshPktNoneCode, body |-> [empty |-> 0]] }

(***************************************************************************)
(* Refresh Header Message                                                  *)
(***************************************************************************)

RefreshHeaderMessage ==
    [ totalRefreshPkts        : Sample(2),
      currentRefreshPktChoice : CurrentRefreshPktChoice ]

EncodeRefreshHeaderMessage(message) ==
    EncodeUIntLE(message.currentRefreshPktChoice.tag, 2)
        \o message.totalRefreshPkts
        \o EncodeCurrentRefreshPktChoice(message.currentRefreshPktChoice)

DecodeRefreshHeaderMessage(bytes) ==
    LET currentRefreshPkt == ReadUIntLE(bytes, 2) IN IF ~currentRefreshPkt.ok THEN Fail ELSE
    LET totalRefreshPkts == ReadBytes(currentRefreshPkt.rest, 2) IN IF ~totalRefreshPkts.ok THEN Fail ELSE
    LET currentRefreshPktChoice == DecodeCurrentRefreshPktChoice(currentRefreshPkt.value, totalRefreshPkts.rest) IN IF ~currentRefreshPktChoice.ok THEN Fail ELSE
    Ok([ totalRefreshPkts        |-> totalRefreshPkts.value,
         currentRefreshPktChoice |-> currentRefreshPktChoice.value ], currentRefreshPktChoice.rest)

ZeroRefreshHeaderMessage ==
    [ totalRefreshPkts        |-> [i \in 1 .. 2 |-> 0],
      currentRefreshPktChoice |-> ZeroCurrentRefreshPktChoice ]

(* Refresh Header Message at zero, then each field in turn at the values it is checked at *)
CheckedRefreshHeaderMessage ==
    { ZeroRefreshHeaderMessage }
        \cup { [ZeroRefreshHeaderMessage EXCEPT !.totalRefreshPkts = one] : one \in Sample(2) }
        \cup { [ZeroRefreshHeaderMessage EXCEPT !.currentRefreshPktChoice = one] : one \in CheckedCurrentRefreshPktChoice }

(***************************************************************************)
(* Bqt Message: 31 bytes                                                   *)
(***************************************************************************)

BqtMessage ==
    [ symbolIndex            : Sample(4),
      symbolSeqNumber        : Sample(4),
      askPrice               : Sample(4),
      askVolume              : Sample(4),
      bidPrice               : Sample(4),
      bidVolume              : Sample(4),
      askQuoteCondition      : Sample(1),
      bidQuoteCondition      : Sample(1),
      retailPricingIndicator : Sample(1),
      marketIdOfBestAsk      : Sample(2),
      marketIdOfBestBid      : Sample(2) ]

EncodeBqtMessage(message) ==
    message.symbolIndex
        \o message.symbolSeqNumber
        \o message.askPrice
        \o message.askVolume
        \o message.bidPrice
        \o message.bidVolume
        \o message.askQuoteCondition
        \o message.bidQuoteCondition
        \o message.retailPricingIndicator
        \o message.marketIdOfBestAsk
        \o message.marketIdOfBestBid

DecodeBqtMessage(bytes) ==
    LET symbolIndex == ReadBytes(bytes, 4) IN IF ~symbolIndex.ok THEN Fail ELSE
    LET symbolSeqNumber == ReadBytes(symbolIndex.rest, 4) IN IF ~symbolSeqNumber.ok THEN Fail ELSE
    LET askPrice == ReadBytes(symbolSeqNumber.rest, 4) IN IF ~askPrice.ok THEN Fail ELSE
    LET askVolume == ReadBytes(askPrice.rest, 4) IN IF ~askVolume.ok THEN Fail ELSE
    LET bidPrice == ReadBytes(askVolume.rest, 4) IN IF ~bidPrice.ok THEN Fail ELSE
    LET bidVolume == ReadBytes(bidPrice.rest, 4) IN IF ~bidVolume.ok THEN Fail ELSE
    LET askQuoteCondition == ReadBytes(bidVolume.rest, 1) IN IF ~askQuoteCondition.ok THEN Fail ELSE
    LET bidQuoteCondition == ReadBytes(askQuoteCondition.rest, 1) IN IF ~bidQuoteCondition.ok THEN Fail ELSE
    LET retailPricingIndicator == ReadBytes(bidQuoteCondition.rest, 1) IN IF ~retailPricingIndicator.ok THEN Fail ELSE
    LET marketIdOfBestAsk == ReadBytes(retailPricingIndicator.rest, 2) IN IF ~marketIdOfBestAsk.ok THEN Fail ELSE
    LET marketIdOfBestBid == ReadBytes(marketIdOfBestAsk.rest, 2) IN IF ~marketIdOfBestBid.ok THEN Fail ELSE
    Ok([ symbolIndex            |-> symbolIndex.value,
         symbolSeqNumber        |-> symbolSeqNumber.value,
         askPrice               |-> askPrice.value,
         askVolume              |-> askVolume.value,
         bidPrice               |-> bidPrice.value,
         bidVolume              |-> bidVolume.value,
         askQuoteCondition      |-> askQuoteCondition.value,
         bidQuoteCondition      |-> bidQuoteCondition.value,
         retailPricingIndicator |-> retailPricingIndicator.value,
         marketIdOfBestAsk      |-> marketIdOfBestAsk.value,
         marketIdOfBestBid      |-> marketIdOfBestBid.value ], marketIdOfBestBid.rest)

ZeroBqtMessage ==
    [ symbolIndex            |-> [i \in 1 .. 4 |-> 0],
      symbolSeqNumber        |-> [i \in 1 .. 4 |-> 0],
      askPrice               |-> [i \in 1 .. 4 |-> 0],
      askVolume              |-> [i \in 1 .. 4 |-> 0],
      bidPrice               |-> [i \in 1 .. 4 |-> 0],
      bidVolume              |-> [i \in 1 .. 4 |-> 0],
      askQuoteCondition      |-> [i \in 1 .. 1 |-> 0],
      bidQuoteCondition      |-> [i \in 1 .. 1 |-> 0],
      retailPricingIndicator |-> [i \in 1 .. 1 |-> 0],
      marketIdOfBestAsk      |-> [i \in 1 .. 2 |-> 0],
      marketIdOfBestBid      |-> [i \in 1 .. 2 |-> 0] ]

(* Bqt Message at zero, then each field in turn at the values it is checked at *)
CheckedBqtMessage ==
    { ZeroBqtMessage }
        \cup { [ZeroBqtMessage EXCEPT !.symbolIndex = one] : one \in Sample(4) }
        \cup { [ZeroBqtMessage EXCEPT !.symbolSeqNumber = one] : one \in Sample(4) }
        \cup { [ZeroBqtMessage EXCEPT !.askPrice = one] : one \in Sample(4) }
        \cup { [ZeroBqtMessage EXCEPT !.askVolume = one] : one \in Sample(4) }
        \cup { [ZeroBqtMessage EXCEPT !.bidPrice = one] : one \in Sample(4) }
        \cup { [ZeroBqtMessage EXCEPT !.bidVolume = one] : one \in Sample(4) }
        \cup { [ZeroBqtMessage EXCEPT !.askQuoteCondition = one] : one \in Sample(1) }
        \cup { [ZeroBqtMessage EXCEPT !.bidQuoteCondition = one] : one \in Sample(1) }
        \cup { [ZeroBqtMessage EXCEPT !.retailPricingIndicator = one] : one \in Sample(1) }
        \cup { [ZeroBqtMessage EXCEPT !.marketIdOfBestAsk = one] : one \in Sample(2) }
        \cup { [ZeroBqtMessage EXCEPT !.marketIdOfBestBid = one] : one \in Sample(2) }

(***************************************************************************)
(* Consolidated Single Sided Quote Message: 21 bytes                       *)
(***************************************************************************)

ConsolidatedSingleSidedQuoteMessage ==
    [ symbolIndex            : Sample(4),
      symbolSeqNumber        : Sample(4),
      side                   : Sample(1),
      price                  : Sample(4),
      volume                 : Sample(4),
      quoteCondition         : Sample(1),
      retailPricingIndicator : Sample(1),
      marketId               : Sample(2) ]

EncodeConsolidatedSingleSidedQuoteMessage(message) ==
    message.symbolIndex
        \o message.symbolSeqNumber
        \o message.side
        \o message.price
        \o message.volume
        \o message.quoteCondition
        \o message.retailPricingIndicator
        \o message.marketId

DecodeConsolidatedSingleSidedQuoteMessage(bytes) ==
    LET symbolIndex == ReadBytes(bytes, 4) IN IF ~symbolIndex.ok THEN Fail ELSE
    LET symbolSeqNumber == ReadBytes(symbolIndex.rest, 4) IN IF ~symbolSeqNumber.ok THEN Fail ELSE
    LET side == ReadBytes(symbolSeqNumber.rest, 1) IN IF ~side.ok THEN Fail ELSE
    LET price == ReadBytes(side.rest, 4) IN IF ~price.ok THEN Fail ELSE
    LET volume == ReadBytes(price.rest, 4) IN IF ~volume.ok THEN Fail ELSE
    LET quoteCondition == ReadBytes(volume.rest, 1) IN IF ~quoteCondition.ok THEN Fail ELSE
    LET retailPricingIndicator == ReadBytes(quoteCondition.rest, 1) IN IF ~retailPricingIndicator.ok THEN Fail ELSE
    LET marketId == ReadBytes(retailPricingIndicator.rest, 2) IN IF ~marketId.ok THEN Fail ELSE
    Ok([ symbolIndex            |-> symbolIndex.value,
         symbolSeqNumber        |-> symbolSeqNumber.value,
         side                   |-> side.value,
         price                  |-> price.value,
         volume                 |-> volume.value,
         quoteCondition         |-> quoteCondition.value,
         retailPricingIndicator |-> retailPricingIndicator.value,
         marketId               |-> marketId.value ], marketId.rest)

ZeroConsolidatedSingleSidedQuoteMessage ==
    [ symbolIndex            |-> [i \in 1 .. 4 |-> 0],
      symbolSeqNumber        |-> [i \in 1 .. 4 |-> 0],
      side                   |-> [i \in 1 .. 1 |-> 0],
      price                  |-> [i \in 1 .. 4 |-> 0],
      volume                 |-> [i \in 1 .. 4 |-> 0],
      quoteCondition         |-> [i \in 1 .. 1 |-> 0],
      retailPricingIndicator |-> [i \in 1 .. 1 |-> 0],
      marketId               |-> [i \in 1 .. 2 |-> 0] ]

(* Consolidated Single Sided Quote Message at zero, then each field in turn at the values it is checked at *)
CheckedConsolidatedSingleSidedQuoteMessage ==
    { ZeroConsolidatedSingleSidedQuoteMessage }
        \cup { [ZeroConsolidatedSingleSidedQuoteMessage EXCEPT !.symbolIndex = one] : one \in Sample(4) }
        \cup { [ZeroConsolidatedSingleSidedQuoteMessage EXCEPT !.symbolSeqNumber = one] : one \in Sample(4) }
        \cup { [ZeroConsolidatedSingleSidedQuoteMessage EXCEPT !.side = one] : one \in Sample(1) }
        \cup { [ZeroConsolidatedSingleSidedQuoteMessage EXCEPT !.price = one] : one \in Sample(4) }
        \cup { [ZeroConsolidatedSingleSidedQuoteMessage EXCEPT !.volume = one] : one \in Sample(4) }
        \cup { [ZeroConsolidatedSingleSidedQuoteMessage EXCEPT !.quoteCondition = one] : one \in Sample(1) }
        \cup { [ZeroConsolidatedSingleSidedQuoteMessage EXCEPT !.retailPricingIndicator = one] : one \in Sample(1) }
        \cup { [ZeroConsolidatedSingleSidedQuoteMessage EXCEPT !.marketId = one] : one \in Sample(2) }

(***************************************************************************)
(* Consolidated Trade Message: 52 bytes                                    *)
(***************************************************************************)

ConsolidatedTradeMessage ==
    [ sourceTime         : Sample(4),
      sourceTimeNs       : Sample(4),
      symbolIndex        : Sample(4),
      symbolSeqNumber    : Sample(4),
      tradeId            : Sample(4),
      price              : Sample(4),
      volume             : Sample(4),
      tradeCondition1    : Sample(1),
      tradeCondition2    : Sample(1),
      tradeCondition3    : Sample(1),
      tradeCondition4    : Sample(1),
      tradeThroughExempt : Sample(1),
      liquidityFlag      : Sample(1),
      askPrice           : Sample(4),
      askVolume          : Sample(4),
      bidPrice           : Sample(4),
      bidVolume          : Sample(4),
      marketId           : Sample(2) ]

EncodeConsolidatedTradeMessage(message) ==
    message.sourceTime
        \o message.sourceTimeNs
        \o message.symbolIndex
        \o message.symbolSeqNumber
        \o message.tradeId
        \o message.price
        \o message.volume
        \o message.tradeCondition1
        \o message.tradeCondition2
        \o message.tradeCondition3
        \o message.tradeCondition4
        \o message.tradeThroughExempt
        \o message.liquidityFlag
        \o message.askPrice
        \o message.askVolume
        \o message.bidPrice
        \o message.bidVolume
        \o message.marketId

DecodeConsolidatedTradeMessage(bytes) ==
    LET sourceTime == ReadBytes(bytes, 4) IN IF ~sourceTime.ok THEN Fail ELSE
    LET sourceTimeNs == ReadBytes(sourceTime.rest, 4) IN IF ~sourceTimeNs.ok THEN Fail ELSE
    LET symbolIndex == ReadBytes(sourceTimeNs.rest, 4) IN IF ~symbolIndex.ok THEN Fail ELSE
    LET symbolSeqNumber == ReadBytes(symbolIndex.rest, 4) IN IF ~symbolSeqNumber.ok THEN Fail ELSE
    LET tradeId == ReadBytes(symbolSeqNumber.rest, 4) IN IF ~tradeId.ok THEN Fail ELSE
    LET price == ReadBytes(tradeId.rest, 4) IN IF ~price.ok THEN Fail ELSE
    LET volume == ReadBytes(price.rest, 4) IN IF ~volume.ok THEN Fail ELSE
    LET tradeCondition1 == ReadBytes(volume.rest, 1) IN IF ~tradeCondition1.ok THEN Fail ELSE
    LET tradeCondition2 == ReadBytes(tradeCondition1.rest, 1) IN IF ~tradeCondition2.ok THEN Fail ELSE
    LET tradeCondition3 == ReadBytes(tradeCondition2.rest, 1) IN IF ~tradeCondition3.ok THEN Fail ELSE
    LET tradeCondition4 == ReadBytes(tradeCondition3.rest, 1) IN IF ~tradeCondition4.ok THEN Fail ELSE
    LET tradeThroughExempt == ReadBytes(tradeCondition4.rest, 1) IN IF ~tradeThroughExempt.ok THEN Fail ELSE
    LET liquidityFlag == ReadBytes(tradeThroughExempt.rest, 1) IN IF ~liquidityFlag.ok THEN Fail ELSE
    LET askPrice == ReadBytes(liquidityFlag.rest, 4) IN IF ~askPrice.ok THEN Fail ELSE
    LET askVolume == ReadBytes(askPrice.rest, 4) IN IF ~askVolume.ok THEN Fail ELSE
    LET bidPrice == ReadBytes(askVolume.rest, 4) IN IF ~bidPrice.ok THEN Fail ELSE
    LET bidVolume == ReadBytes(bidPrice.rest, 4) IN IF ~bidVolume.ok THEN Fail ELSE
    LET marketId == ReadBytes(bidVolume.rest, 2) IN IF ~marketId.ok THEN Fail ELSE
    Ok([ sourceTime         |-> sourceTime.value,
         sourceTimeNs       |-> sourceTimeNs.value,
         symbolIndex        |-> symbolIndex.value,
         symbolSeqNumber    |-> symbolSeqNumber.value,
         tradeId            |-> tradeId.value,
         price              |-> price.value,
         volume             |-> volume.value,
         tradeCondition1    |-> tradeCondition1.value,
         tradeCondition2    |-> tradeCondition2.value,
         tradeCondition3    |-> tradeCondition3.value,
         tradeCondition4    |-> tradeCondition4.value,
         tradeThroughExempt |-> tradeThroughExempt.value,
         liquidityFlag      |-> liquidityFlag.value,
         askPrice           |-> askPrice.value,
         askVolume          |-> askVolume.value,
         bidPrice           |-> bidPrice.value,
         bidVolume          |-> bidVolume.value,
         marketId           |-> marketId.value ], marketId.rest)

ZeroConsolidatedTradeMessage ==
    [ sourceTime         |-> [i \in 1 .. 4 |-> 0],
      sourceTimeNs       |-> [i \in 1 .. 4 |-> 0],
      symbolIndex        |-> [i \in 1 .. 4 |-> 0],
      symbolSeqNumber    |-> [i \in 1 .. 4 |-> 0],
      tradeId            |-> [i \in 1 .. 4 |-> 0],
      price              |-> [i \in 1 .. 4 |-> 0],
      volume             |-> [i \in 1 .. 4 |-> 0],
      tradeCondition1    |-> [i \in 1 .. 1 |-> 0],
      tradeCondition2    |-> [i \in 1 .. 1 |-> 0],
      tradeCondition3    |-> [i \in 1 .. 1 |-> 0],
      tradeCondition4    |-> [i \in 1 .. 1 |-> 0],
      tradeThroughExempt |-> [i \in 1 .. 1 |-> 0],
      liquidityFlag      |-> [i \in 1 .. 1 |-> 0],
      askPrice           |-> [i \in 1 .. 4 |-> 0],
      askVolume          |-> [i \in 1 .. 4 |-> 0],
      bidPrice           |-> [i \in 1 .. 4 |-> 0],
      bidVolume          |-> [i \in 1 .. 4 |-> 0],
      marketId           |-> [i \in 1 .. 2 |-> 0] ]

(* Consolidated Trade Message at zero, then each field in turn at the values it is checked at *)
CheckedConsolidatedTradeMessage ==
    { ZeroConsolidatedTradeMessage }
        \cup { [ZeroConsolidatedTradeMessage EXCEPT !.sourceTime = one] : one \in Sample(4) }
        \cup { [ZeroConsolidatedTradeMessage EXCEPT !.sourceTimeNs = one] : one \in Sample(4) }
        \cup { [ZeroConsolidatedTradeMessage EXCEPT !.symbolIndex = one] : one \in Sample(4) }
        \cup { [ZeroConsolidatedTradeMessage EXCEPT !.symbolSeqNumber = one] : one \in Sample(4) }
        \cup { [ZeroConsolidatedTradeMessage EXCEPT !.tradeId = one] : one \in Sample(4) }
        \cup { [ZeroConsolidatedTradeMessage EXCEPT !.price = one] : one \in Sample(4) }
        \cup { [ZeroConsolidatedTradeMessage EXCEPT !.volume = one] : one \in Sample(4) }
        \cup { [ZeroConsolidatedTradeMessage EXCEPT !.tradeCondition1 = one] : one \in Sample(1) }
        \cup { [ZeroConsolidatedTradeMessage EXCEPT !.tradeCondition2 = one] : one \in Sample(1) }
        \cup { [ZeroConsolidatedTradeMessage EXCEPT !.tradeCondition3 = one] : one \in Sample(1) }
        \cup { [ZeroConsolidatedTradeMessage EXCEPT !.tradeCondition4 = one] : one \in Sample(1) }
        \cup { [ZeroConsolidatedTradeMessage EXCEPT !.tradeThroughExempt = one] : one \in Sample(1) }
        \cup { [ZeroConsolidatedTradeMessage EXCEPT !.liquidityFlag = one] : one \in Sample(1) }
        \cup { [ZeroConsolidatedTradeMessage EXCEPT !.askPrice = one] : one \in Sample(4) }
        \cup { [ZeroConsolidatedTradeMessage EXCEPT !.askVolume = one] : one \in Sample(4) }
        \cup { [ZeroConsolidatedTradeMessage EXCEPT !.bidPrice = one] : one \in Sample(4) }
        \cup { [ZeroConsolidatedTradeMessage EXCEPT !.bidVolume = one] : one \in Sample(4) }
        \cup { [ZeroConsolidatedTradeMessage EXCEPT !.marketId = one] : one \in Sample(2) }

(***************************************************************************)
(* Consolidated Trade Cancel Bust Message: 22 bytes                        *)
(***************************************************************************)

ConsolidatedTradeCancelBustMessage ==
    [ sourceTime      : Sample(4),
      sourceTimeNs    : Sample(4),
      symbolIndex     : Sample(4),
      symbolSeqNumber : Sample(4),
      tradeId         : Sample(4),
      marketId        : Sample(2) ]

EncodeConsolidatedTradeCancelBustMessage(message) ==
    message.sourceTime
        \o message.sourceTimeNs
        \o message.symbolIndex
        \o message.symbolSeqNumber
        \o message.tradeId
        \o message.marketId

DecodeConsolidatedTradeCancelBustMessage(bytes) ==
    LET sourceTime == ReadBytes(bytes, 4) IN IF ~sourceTime.ok THEN Fail ELSE
    LET sourceTimeNs == ReadBytes(sourceTime.rest, 4) IN IF ~sourceTimeNs.ok THEN Fail ELSE
    LET symbolIndex == ReadBytes(sourceTimeNs.rest, 4) IN IF ~symbolIndex.ok THEN Fail ELSE
    LET symbolSeqNumber == ReadBytes(symbolIndex.rest, 4) IN IF ~symbolSeqNumber.ok THEN Fail ELSE
    LET tradeId == ReadBytes(symbolSeqNumber.rest, 4) IN IF ~tradeId.ok THEN Fail ELSE
    LET marketId == ReadBytes(tradeId.rest, 2) IN IF ~marketId.ok THEN Fail ELSE
    Ok([ sourceTime      |-> sourceTime.value,
         sourceTimeNs    |-> sourceTimeNs.value,
         symbolIndex     |-> symbolIndex.value,
         symbolSeqNumber |-> symbolSeqNumber.value,
         tradeId         |-> tradeId.value,
         marketId        |-> marketId.value ], marketId.rest)

ZeroConsolidatedTradeCancelBustMessage ==
    [ sourceTime      |-> [i \in 1 .. 4 |-> 0],
      sourceTimeNs    |-> [i \in 1 .. 4 |-> 0],
      symbolIndex     |-> [i \in 1 .. 4 |-> 0],
      symbolSeqNumber |-> [i \in 1 .. 4 |-> 0],
      tradeId         |-> [i \in 1 .. 4 |-> 0],
      marketId        |-> [i \in 1 .. 2 |-> 0] ]

(* Consolidated Trade Cancel Bust Message at zero, then each field in turn at the values it is checked at *)
CheckedConsolidatedTradeCancelBustMessage ==
    { ZeroConsolidatedTradeCancelBustMessage }
        \cup { [ZeroConsolidatedTradeCancelBustMessage EXCEPT !.sourceTime = one] : one \in Sample(4) }
        \cup { [ZeroConsolidatedTradeCancelBustMessage EXCEPT !.sourceTimeNs = one] : one \in Sample(4) }
        \cup { [ZeroConsolidatedTradeCancelBustMessage EXCEPT !.symbolIndex = one] : one \in Sample(4) }
        \cup { [ZeroConsolidatedTradeCancelBustMessage EXCEPT !.symbolSeqNumber = one] : one \in Sample(4) }
        \cup { [ZeroConsolidatedTradeCancelBustMessage EXCEPT !.tradeId = one] : one \in Sample(4) }
        \cup { [ZeroConsolidatedTradeCancelBustMessage EXCEPT !.marketId = one] : one \in Sample(2) }

(***************************************************************************)
(* Consolidated Trade Correction Message: 39 bytes                         *)
(***************************************************************************)

ConsolidatedTradeCorrectionMessage ==
    [ sourceTime         : Sample(4),
      sourceTimeNs       : Sample(4),
      symbolIndex        : Sample(4),
      symbolSeqNumber    : Sample(4),
      originalTradeId    : Sample(4),
      tradeId            : Sample(4),
      price              : Sample(4),
      volume             : Sample(4),
      tradeCondition1    : Sample(1),
      tradeCondition2    : Sample(1),
      tradeCondition3    : Sample(1),
      tradeCondition4    : Sample(1),
      tradeThroughExempt : Sample(1),
      marketId           : Sample(2) ]

EncodeConsolidatedTradeCorrectionMessage(message) ==
    message.sourceTime
        \o message.sourceTimeNs
        \o message.symbolIndex
        \o message.symbolSeqNumber
        \o message.originalTradeId
        \o message.tradeId
        \o message.price
        \o message.volume
        \o message.tradeCondition1
        \o message.tradeCondition2
        \o message.tradeCondition3
        \o message.tradeCondition4
        \o message.tradeThroughExempt
        \o message.marketId

DecodeConsolidatedTradeCorrectionMessage(bytes) ==
    LET sourceTime == ReadBytes(bytes, 4) IN IF ~sourceTime.ok THEN Fail ELSE
    LET sourceTimeNs == ReadBytes(sourceTime.rest, 4) IN IF ~sourceTimeNs.ok THEN Fail ELSE
    LET symbolIndex == ReadBytes(sourceTimeNs.rest, 4) IN IF ~symbolIndex.ok THEN Fail ELSE
    LET symbolSeqNumber == ReadBytes(symbolIndex.rest, 4) IN IF ~symbolSeqNumber.ok THEN Fail ELSE
    LET originalTradeId == ReadBytes(symbolSeqNumber.rest, 4) IN IF ~originalTradeId.ok THEN Fail ELSE
    LET tradeId == ReadBytes(originalTradeId.rest, 4) IN IF ~tradeId.ok THEN Fail ELSE
    LET price == ReadBytes(tradeId.rest, 4) IN IF ~price.ok THEN Fail ELSE
    LET volume == ReadBytes(price.rest, 4) IN IF ~volume.ok THEN Fail ELSE
    LET tradeCondition1 == ReadBytes(volume.rest, 1) IN IF ~tradeCondition1.ok THEN Fail ELSE
    LET tradeCondition2 == ReadBytes(tradeCondition1.rest, 1) IN IF ~tradeCondition2.ok THEN Fail ELSE
    LET tradeCondition3 == ReadBytes(tradeCondition2.rest, 1) IN IF ~tradeCondition3.ok THEN Fail ELSE
    LET tradeCondition4 == ReadBytes(tradeCondition3.rest, 1) IN IF ~tradeCondition4.ok THEN Fail ELSE
    LET tradeThroughExempt == ReadBytes(tradeCondition4.rest, 1) IN IF ~tradeThroughExempt.ok THEN Fail ELSE
    LET marketId == ReadBytes(tradeThroughExempt.rest, 2) IN IF ~marketId.ok THEN Fail ELSE
    Ok([ sourceTime         |-> sourceTime.value,
         sourceTimeNs       |-> sourceTimeNs.value,
         symbolIndex        |-> symbolIndex.value,
         symbolSeqNumber    |-> symbolSeqNumber.value,
         originalTradeId    |-> originalTradeId.value,
         tradeId            |-> tradeId.value,
         price              |-> price.value,
         volume             |-> volume.value,
         tradeCondition1    |-> tradeCondition1.value,
         tradeCondition2    |-> tradeCondition2.value,
         tradeCondition3    |-> tradeCondition3.value,
         tradeCondition4    |-> tradeCondition4.value,
         tradeThroughExempt |-> tradeThroughExempt.value,
         marketId           |-> marketId.value ], marketId.rest)

ZeroConsolidatedTradeCorrectionMessage ==
    [ sourceTime         |-> [i \in 1 .. 4 |-> 0],
      sourceTimeNs       |-> [i \in 1 .. 4 |-> 0],
      symbolIndex        |-> [i \in 1 .. 4 |-> 0],
      symbolSeqNumber    |-> [i \in 1 .. 4 |-> 0],
      originalTradeId    |-> [i \in 1 .. 4 |-> 0],
      tradeId            |-> [i \in 1 .. 4 |-> 0],
      price              |-> [i \in 1 .. 4 |-> 0],
      volume             |-> [i \in 1 .. 4 |-> 0],
      tradeCondition1    |-> [i \in 1 .. 1 |-> 0],
      tradeCondition2    |-> [i \in 1 .. 1 |-> 0],
      tradeCondition3    |-> [i \in 1 .. 1 |-> 0],
      tradeCondition4    |-> [i \in 1 .. 1 |-> 0],
      tradeThroughExempt |-> [i \in 1 .. 1 |-> 0],
      marketId           |-> [i \in 1 .. 2 |-> 0] ]

(* Consolidated Trade Correction Message at zero, then each field in turn at the values it is checked at *)
CheckedConsolidatedTradeCorrectionMessage ==
    { ZeroConsolidatedTradeCorrectionMessage }
        \cup { [ZeroConsolidatedTradeCorrectionMessage EXCEPT !.sourceTime = one] : one \in Sample(4) }
        \cup { [ZeroConsolidatedTradeCorrectionMessage EXCEPT !.sourceTimeNs = one] : one \in Sample(4) }
        \cup { [ZeroConsolidatedTradeCorrectionMessage EXCEPT !.symbolIndex = one] : one \in Sample(4) }
        \cup { [ZeroConsolidatedTradeCorrectionMessage EXCEPT !.symbolSeqNumber = one] : one \in Sample(4) }
        \cup { [ZeroConsolidatedTradeCorrectionMessage EXCEPT !.originalTradeId = one] : one \in Sample(4) }
        \cup { [ZeroConsolidatedTradeCorrectionMessage EXCEPT !.tradeId = one] : one \in Sample(4) }
        \cup { [ZeroConsolidatedTradeCorrectionMessage EXCEPT !.price = one] : one \in Sample(4) }
        \cup { [ZeroConsolidatedTradeCorrectionMessage EXCEPT !.volume = one] : one \in Sample(4) }
        \cup { [ZeroConsolidatedTradeCorrectionMessage EXCEPT !.tradeCondition1 = one] : one \in Sample(1) }
        \cup { [ZeroConsolidatedTradeCorrectionMessage EXCEPT !.tradeCondition2 = one] : one \in Sample(1) }
        \cup { [ZeroConsolidatedTradeCorrectionMessage EXCEPT !.tradeCondition3 = one] : one \in Sample(1) }
        \cup { [ZeroConsolidatedTradeCorrectionMessage EXCEPT !.tradeCondition4 = one] : one \in Sample(1) }
        \cup { [ZeroConsolidatedTradeCorrectionMessage EXCEPT !.tradeThroughExempt = one] : one \in Sample(1) }
        \cup { [ZeroConsolidatedTradeCorrectionMessage EXCEPT !.marketId = one] : one \in Sample(2) }

(***************************************************************************)
(* Close Price: 6 bytes                                                    *)
(***************************************************************************)

ClosePrice ==
    [ marketIdOfTheClose : Sample(2),
      close              : Sample(4) ]

EncodeClosePrice(message) ==
    message.marketIdOfTheClose
        \o message.close

DecodeClosePrice(bytes) ==
    LET marketIdOfTheClose == ReadBytes(bytes, 2) IN IF ~marketIdOfTheClose.ok THEN Fail ELSE
    LET close == ReadBytes(marketIdOfTheClose.rest, 4) IN IF ~close.ok THEN Fail ELSE
    Ok([ marketIdOfTheClose |-> marketIdOfTheClose.value,
         close              |-> close.value ], close.rest)

ZeroClosePrice ==
    [ marketIdOfTheClose |-> [i \in 1 .. 2 |-> 0],
      close              |-> [i \in 1 .. 4 |-> 0] ]

(* Close Price at zero, then each field in turn at the values it is checked at *)
CheckedClosePrice ==
    { ZeroClosePrice }
        \cup { [ZeroClosePrice EXCEPT !.marketIdOfTheClose = one] : one \in Sample(2) }
        \cup { [ZeroClosePrice EXCEPT !.close = one] : one \in Sample(4) }

(* A run of Close Price, written one after another *)
RECURSIVE EncodeClosePriceList(_)
EncodeClosePriceList(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeClosePrice(Head(messages)) \o EncodeClosePriceList(Tail(messages))

(* As many Close Price as the field that counts them says *)
RECURSIVE ReadClosePriceList(_, _)
ReadClosePriceList(bytes, count) ==
    IF count = 0
    THEN Ok(<< >>, bytes)
    ELSE LET one == DecodeClosePrice(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadClosePriceList(one.rest, count - 1)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Close Price of each kind, for the lists that carry them *)
OneClosePrice == { ZeroClosePrice }

(***************************************************************************)
(* Consolidated Stock Summary Message                                      *)
(***************************************************************************)

ConsolidatedStockSummaryMessage ==
    [ sourceTime          : Sample(4),
      sourceTimeNs        : Sample(4),
      symbolIndex         : Sample(4),
      highPrice           : Sample(4),
      lowPrice            : Sample(4),
      open                : Sample(4),
      totalVolume         : Sample(4),
      marketIdOfHighPrice : Sample(2),
      marketIdOfLowPrice  : Sample(2),
      marketIdOfOpenPrice : Sample(2),
      closePrice          : SampleLists(OneClosePrice) ]

EncodeConsolidatedStockSummaryMessage(message) ==
    message.sourceTime
        \o message.sourceTimeNs
        \o message.symbolIndex
        \o message.highPrice
        \o message.lowPrice
        \o message.open
        \o message.totalVolume
        \o message.marketIdOfHighPrice
        \o message.marketIdOfLowPrice
        \o message.marketIdOfOpenPrice
        \o EncodeUIntBE(Len(message.closePrice), 1)
        \o EncodeClosePriceList(message.closePrice)

DecodeConsolidatedStockSummaryMessage(bytes) ==
    LET sourceTime == ReadBytes(bytes, 4) IN IF ~sourceTime.ok THEN Fail ELSE
    LET sourceTimeNs == ReadBytes(sourceTime.rest, 4) IN IF ~sourceTimeNs.ok THEN Fail ELSE
    LET symbolIndex == ReadBytes(sourceTimeNs.rest, 4) IN IF ~symbolIndex.ok THEN Fail ELSE
    LET highPrice == ReadBytes(symbolIndex.rest, 4) IN IF ~highPrice.ok THEN Fail ELSE
    LET lowPrice == ReadBytes(highPrice.rest, 4) IN IF ~lowPrice.ok THEN Fail ELSE
    LET open == ReadBytes(lowPrice.rest, 4) IN IF ~open.ok THEN Fail ELSE
    LET totalVolume == ReadBytes(open.rest, 4) IN IF ~totalVolume.ok THEN Fail ELSE
    LET marketIdOfHighPrice == ReadBytes(totalVolume.rest, 2) IN IF ~marketIdOfHighPrice.ok THEN Fail ELSE
    LET marketIdOfLowPrice == ReadBytes(marketIdOfHighPrice.rest, 2) IN IF ~marketIdOfLowPrice.ok THEN Fail ELSE
    LET marketIdOfOpenPrice == ReadBytes(marketIdOfLowPrice.rest, 2) IN IF ~marketIdOfOpenPrice.ok THEN Fail ELSE
    LET numClosePrices == ReadUIntBE(marketIdOfOpenPrice.rest, 1) IN IF ~numClosePrices.ok THEN Fail ELSE
    LET closePrice == ReadClosePriceList(numClosePrices.rest, numClosePrices.value) IN IF ~closePrice.ok THEN Fail ELSE
    Ok([ sourceTime          |-> sourceTime.value,
         sourceTimeNs        |-> sourceTimeNs.value,
         symbolIndex         |-> symbolIndex.value,
         highPrice           |-> highPrice.value,
         lowPrice            |-> lowPrice.value,
         open                |-> open.value,
         totalVolume         |-> totalVolume.value,
         marketIdOfHighPrice |-> marketIdOfHighPrice.value,
         marketIdOfLowPrice  |-> marketIdOfLowPrice.value,
         marketIdOfOpenPrice |-> marketIdOfOpenPrice.value,
         closePrice          |-> closePrice.value ], closePrice.rest)

ZeroConsolidatedStockSummaryMessage ==
    [ sourceTime          |-> [i \in 1 .. 4 |-> 0],
      sourceTimeNs        |-> [i \in 1 .. 4 |-> 0],
      symbolIndex         |-> [i \in 1 .. 4 |-> 0],
      highPrice           |-> [i \in 1 .. 4 |-> 0],
      lowPrice            |-> [i \in 1 .. 4 |-> 0],
      open                |-> [i \in 1 .. 4 |-> 0],
      totalVolume         |-> [i \in 1 .. 4 |-> 0],
      marketIdOfHighPrice |-> [i \in 1 .. 2 |-> 0],
      marketIdOfLowPrice  |-> [i \in 1 .. 2 |-> 0],
      marketIdOfOpenPrice |-> [i \in 1 .. 2 |-> 0],
      closePrice          |-> << >> ]

(* Consolidated Stock Summary Message at zero, then each field in turn at the values it is checked at *)
CheckedConsolidatedStockSummaryMessage ==
    { ZeroConsolidatedStockSummaryMessage }
        \cup { [ZeroConsolidatedStockSummaryMessage EXCEPT !.sourceTime = one] : one \in Sample(4) }
        \cup { [ZeroConsolidatedStockSummaryMessage EXCEPT !.sourceTimeNs = one] : one \in Sample(4) }
        \cup { [ZeroConsolidatedStockSummaryMessage EXCEPT !.symbolIndex = one] : one \in Sample(4) }
        \cup { [ZeroConsolidatedStockSummaryMessage EXCEPT !.highPrice = one] : one \in Sample(4) }
        \cup { [ZeroConsolidatedStockSummaryMessage EXCEPT !.lowPrice = one] : one \in Sample(4) }
        \cup { [ZeroConsolidatedStockSummaryMessage EXCEPT !.open = one] : one \in Sample(4) }
        \cup { [ZeroConsolidatedStockSummaryMessage EXCEPT !.totalVolume = one] : one \in Sample(4) }
        \cup { [ZeroConsolidatedStockSummaryMessage EXCEPT !.marketIdOfHighPrice = one] : one \in Sample(2) }
        \cup { [ZeroConsolidatedStockSummaryMessage EXCEPT !.marketIdOfLowPrice = one] : one \in Sample(2) }
        \cup { [ZeroConsolidatedStockSummaryMessage EXCEPT !.marketIdOfOpenPrice = one] : one \in Sample(2) }
        \cup { [ZeroConsolidatedStockSummaryMessage EXCEPT !.closePrice = one] : one \in SampleLists(OneClosePrice) }

(***************************************************************************)
(* Consolidated Volume Message: 14 bytes                                   *)
(***************************************************************************)

ConsolidatedVolumeMessage ==
    [ symbolIndex     : Sample(4),
      symbolSeqNumber : Sample(4),
      totalVolume     : Sample(4),
      reason          : Sample(1),
      complete        : Sample(1) ]

EncodeConsolidatedVolumeMessage(message) ==
    message.symbolIndex
        \o message.symbolSeqNumber
        \o message.totalVolume
        \o message.reason
        \o message.complete

DecodeConsolidatedVolumeMessage(bytes) ==
    LET symbolIndex == ReadBytes(bytes, 4) IN IF ~symbolIndex.ok THEN Fail ELSE
    LET symbolSeqNumber == ReadBytes(symbolIndex.rest, 4) IN IF ~symbolSeqNumber.ok THEN Fail ELSE
    LET totalVolume == ReadBytes(symbolSeqNumber.rest, 4) IN IF ~totalVolume.ok THEN Fail ELSE
    LET reason == ReadBytes(totalVolume.rest, 1) IN IF ~reason.ok THEN Fail ELSE
    LET complete == ReadBytes(reason.rest, 1) IN IF ~complete.ok THEN Fail ELSE
    Ok([ symbolIndex     |-> symbolIndex.value,
         symbolSeqNumber |-> symbolSeqNumber.value,
         totalVolume     |-> totalVolume.value,
         reason          |-> reason.value,
         complete        |-> complete.value ], complete.rest)

ZeroConsolidatedVolumeMessage ==
    [ symbolIndex     |-> [i \in 1 .. 4 |-> 0],
      symbolSeqNumber |-> [i \in 1 .. 4 |-> 0],
      totalVolume     |-> [i \in 1 .. 4 |-> 0],
      reason          |-> [i \in 1 .. 1 |-> 0],
      complete        |-> [i \in 1 .. 1 |-> 0] ]

(* Consolidated Volume Message at zero, then each field in turn at the values it is checked at *)
CheckedConsolidatedVolumeMessage ==
    { ZeroConsolidatedVolumeMessage }
        \cup { [ZeroConsolidatedVolumeMessage EXCEPT !.symbolIndex = one] : one \in Sample(4) }
        \cup { [ZeroConsolidatedVolumeMessage EXCEPT !.symbolSeqNumber = one] : one \in Sample(4) }
        \cup { [ZeroConsolidatedVolumeMessage EXCEPT !.totalVolume = one] : one \in Sample(4) }
        \cup { [ZeroConsolidatedVolumeMessage EXCEPT !.reason = one] : one \in Sample(1) }
        \cup { [ZeroConsolidatedVolumeMessage EXCEPT !.complete = one] : one \in Sample(1) }

(***************************************************************************)
(* Payload, selected by Message Type                                       *)
(***************************************************************************)

SequenceNumberResetMessageCode == 1  \* 0x01
SymbolIndexMappingMessageCode == 3  \* 0x03
RetransmissionRequestMessageCode == 10  \* 0x0a
RequestResponseMessageCode == 11  \* 0x0b
HeartbeatResponseMessageCode == 12  \* 0x0c
SymbolIndexMappingRequestMessageCode == 13  \* 0x0d
RefreshRequestMessageCode == 15  \* 0x0f
MessageUnavailableMessageCode == 31  \* 0x1f
ConsolidatedSymbolClearMessageCode == 32  \* 0x20
ConsolidatedTradingSessionChangeMessageCode == 33  \* 0x21
ConsolidatedSecurityStatusMessageCode == 34  \* 0x22
RefreshHeaderMessageCode == 35  \* 0x23
BqtMessageCode == 142  \* 0x8e
ConsolidatedSingleSidedQuoteMessageCode == 143  \* 0x8f
ConsolidatedTradeMessageCode == 220  \* 0xdc
ConsolidatedTradeCancelBustMessageCode == 221  \* 0xdd
ConsolidatedTradeCorrectionMessageCode == 222  \* 0xde
ConsolidatedStockSummaryMessageCode == 229  \* 0xe5
ConsolidatedVolumeMessageCode == 240  \* 0xf0

Payload ==
    [ tag : {SequenceNumberResetMessageCode}, body : SequenceNumberResetMessage ]
        \cup [ tag : {SymbolIndexMappingMessageCode}, body : SymbolIndexMappingMessage ]
        \cup [ tag : {RetransmissionRequestMessageCode}, body : RetransmissionRequestMessage ]
        \cup [ tag : {RequestResponseMessageCode}, body : RequestResponseMessage ]
        \cup [ tag : {HeartbeatResponseMessageCode}, body : HeartbeatResponseMessage ]
        \cup [ tag : {SymbolIndexMappingRequestMessageCode}, body : SymbolIndexMappingRequestMessage ]
        \cup [ tag : {RefreshRequestMessageCode}, body : RefreshRequestMessage ]
        \cup [ tag : {MessageUnavailableMessageCode}, body : MessageUnavailableMessage ]
        \cup [ tag : {ConsolidatedSymbolClearMessageCode}, body : ConsolidatedSymbolClearMessage ]
        \cup [ tag : {ConsolidatedTradingSessionChangeMessageCode}, body : ConsolidatedTradingSessionChangeMessage ]
        \cup [ tag : {ConsolidatedSecurityStatusMessageCode}, body : ConsolidatedSecurityStatusMessage ]
        \cup [ tag : {RefreshHeaderMessageCode}, body : RefreshHeaderMessage ]
        \cup [ tag : {BqtMessageCode}, body : BqtMessage ]
        \cup [ tag : {ConsolidatedSingleSidedQuoteMessageCode}, body : ConsolidatedSingleSidedQuoteMessage ]
        \cup [ tag : {ConsolidatedTradeMessageCode}, body : ConsolidatedTradeMessage ]
        \cup [ tag : {ConsolidatedTradeCancelBustMessageCode}, body : ConsolidatedTradeCancelBustMessage ]
        \cup [ tag : {ConsolidatedTradeCorrectionMessageCode}, body : ConsolidatedTradeCorrectionMessage ]
        \cup [ tag : {ConsolidatedStockSummaryMessageCode}, body : ConsolidatedStockSummaryMessage ]
        \cup [ tag : {ConsolidatedVolumeMessageCode}, body : ConsolidatedVolumeMessage ]

EncodePayload(message) ==
    CASE message.tag = SequenceNumberResetMessageCode -> EncodeSequenceNumberResetMessage(message.body)
      [] message.tag = SymbolIndexMappingMessageCode -> EncodeSymbolIndexMappingMessage(message.body)
      [] message.tag = RetransmissionRequestMessageCode -> EncodeRetransmissionRequestMessage(message.body)
      [] message.tag = RequestResponseMessageCode -> EncodeRequestResponseMessage(message.body)
      [] message.tag = HeartbeatResponseMessageCode -> EncodeHeartbeatResponseMessage(message.body)
      [] message.tag = SymbolIndexMappingRequestMessageCode -> EncodeSymbolIndexMappingRequestMessage(message.body)
      [] message.tag = RefreshRequestMessageCode -> EncodeRefreshRequestMessage(message.body)
      [] message.tag = MessageUnavailableMessageCode -> EncodeMessageUnavailableMessage(message.body)
      [] message.tag = ConsolidatedSymbolClearMessageCode -> EncodeConsolidatedSymbolClearMessage(message.body)
      [] message.tag = ConsolidatedTradingSessionChangeMessageCode -> EncodeConsolidatedTradingSessionChangeMessage(message.body)
      [] message.tag = ConsolidatedSecurityStatusMessageCode -> EncodeConsolidatedSecurityStatusMessage(message.body)
      [] message.tag = RefreshHeaderMessageCode -> EncodeRefreshHeaderMessage(message.body)
      [] message.tag = BqtMessageCode -> EncodeBqtMessage(message.body)
      [] message.tag = ConsolidatedSingleSidedQuoteMessageCode -> EncodeConsolidatedSingleSidedQuoteMessage(message.body)
      [] message.tag = ConsolidatedTradeMessageCode -> EncodeConsolidatedTradeMessage(message.body)
      [] message.tag = ConsolidatedTradeCancelBustMessageCode -> EncodeConsolidatedTradeCancelBustMessage(message.body)
      [] message.tag = ConsolidatedTradeCorrectionMessageCode -> EncodeConsolidatedTradeCorrectionMessage(message.body)
      [] message.tag = ConsolidatedStockSummaryMessageCode -> EncodeConsolidatedStockSummaryMessage(message.body)
      [] message.tag = ConsolidatedVolumeMessageCode -> EncodeConsolidatedVolumeMessage(message.body)

DecodePayload(tag, bytes) ==
    LET read ==
            CASE tag = SequenceNumberResetMessageCode -> DecodeSequenceNumberResetMessage(bytes)
              [] tag = SymbolIndexMappingMessageCode -> DecodeSymbolIndexMappingMessage(bytes)
              [] tag = RetransmissionRequestMessageCode -> DecodeRetransmissionRequestMessage(bytes)
              [] tag = RequestResponseMessageCode -> DecodeRequestResponseMessage(bytes)
              [] tag = HeartbeatResponseMessageCode -> DecodeHeartbeatResponseMessage(bytes)
              [] tag = SymbolIndexMappingRequestMessageCode -> DecodeSymbolIndexMappingRequestMessage(bytes)
              [] tag = RefreshRequestMessageCode -> DecodeRefreshRequestMessage(bytes)
              [] tag = MessageUnavailableMessageCode -> DecodeMessageUnavailableMessage(bytes)
              [] tag = ConsolidatedSymbolClearMessageCode -> DecodeConsolidatedSymbolClearMessage(bytes)
              [] tag = ConsolidatedTradingSessionChangeMessageCode -> DecodeConsolidatedTradingSessionChangeMessage(bytes)
              [] tag = ConsolidatedSecurityStatusMessageCode -> DecodeConsolidatedSecurityStatusMessage(bytes)
              [] tag = RefreshHeaderMessageCode -> DecodeRefreshHeaderMessage(bytes)
              [] tag = BqtMessageCode -> DecodeBqtMessage(bytes)
              [] tag = ConsolidatedSingleSidedQuoteMessageCode -> DecodeConsolidatedSingleSidedQuoteMessage(bytes)
              [] tag = ConsolidatedTradeMessageCode -> DecodeConsolidatedTradeMessage(bytes)
              [] tag = ConsolidatedTradeCancelBustMessageCode -> DecodeConsolidatedTradeCancelBustMessage(bytes)
              [] tag = ConsolidatedTradeCorrectionMessageCode -> DecodeConsolidatedTradeCorrectionMessage(bytes)
              [] tag = ConsolidatedStockSummaryMessageCode -> DecodeConsolidatedStockSummaryMessage(bytes)
              [] tag = ConsolidatedVolumeMessageCode -> DecodeConsolidatedVolumeMessage(bytes)
              [] OTHER -> Fail
    IN  IF ~read.ok THEN Fail ELSE Ok([tag |-> tag, body |-> read.value], read.rest)

ZeroPayload == [tag |-> SequenceNumberResetMessageCode, body |-> ZeroSequenceNumberResetMessage]

(* Each Payload in turn, at the values the message it names is checked at *)
CheckedPayload ==
    { [tag |-> SequenceNumberResetMessageCode, body |-> one] : one \in CheckedSequenceNumberResetMessage }
        \cup { [tag |-> SymbolIndexMappingMessageCode, body |-> one] : one \in CheckedSymbolIndexMappingMessage }
        \cup { [tag |-> RetransmissionRequestMessageCode, body |-> one] : one \in CheckedRetransmissionRequestMessage }
        \cup { [tag |-> RequestResponseMessageCode, body |-> one] : one \in CheckedRequestResponseMessage }
        \cup { [tag |-> HeartbeatResponseMessageCode, body |-> one] : one \in CheckedHeartbeatResponseMessage }
        \cup { [tag |-> SymbolIndexMappingRequestMessageCode, body |-> one] : one \in CheckedSymbolIndexMappingRequestMessage }
        \cup { [tag |-> RefreshRequestMessageCode, body |-> one] : one \in CheckedRefreshRequestMessage }
        \cup { [tag |-> MessageUnavailableMessageCode, body |-> one] : one \in CheckedMessageUnavailableMessage }
        \cup { [tag |-> ConsolidatedSymbolClearMessageCode, body |-> one] : one \in CheckedConsolidatedSymbolClearMessage }
        \cup { [tag |-> ConsolidatedTradingSessionChangeMessageCode, body |-> one] : one \in CheckedConsolidatedTradingSessionChangeMessage }
        \cup { [tag |-> ConsolidatedSecurityStatusMessageCode, body |-> one] : one \in CheckedConsolidatedSecurityStatusMessage }
        \cup { [tag |-> RefreshHeaderMessageCode, body |-> one] : one \in CheckedRefreshHeaderMessage }
        \cup { [tag |-> BqtMessageCode, body |-> one] : one \in CheckedBqtMessage }
        \cup { [tag |-> ConsolidatedSingleSidedQuoteMessageCode, body |-> one] : one \in CheckedConsolidatedSingleSidedQuoteMessage }
        \cup { [tag |-> ConsolidatedTradeMessageCode, body |-> one] : one \in CheckedConsolidatedTradeMessage }
        \cup { [tag |-> ConsolidatedTradeCancelBustMessageCode, body |-> one] : one \in CheckedConsolidatedTradeCancelBustMessage }
        \cup { [tag |-> ConsolidatedTradeCorrectionMessageCode, body |-> one] : one \in CheckedConsolidatedTradeCorrectionMessage }
        \cup { [tag |-> ConsolidatedStockSummaryMessageCode, body |-> one] : one \in CheckedConsolidatedStockSummaryMessage }
        \cup { [tag |-> ConsolidatedVolumeMessageCode, body |-> one] : one \in CheckedConsolidatedVolumeMessage }

(***************************************************************************)
(* Message, framed by Message Size                                         *)
(***************************************************************************)

Message ==
    [ payload : Payload ]

EncodeMessageBody(message) ==
    EncodeUIntLE(message.payload.tag, 2)
        \o EncodePayload(message.payload)

(* Message Size counts the bytes it frames, so it is written from them *)
EncodeMessage(message) ==
    LET body == EncodeMessageBody(message)
    IN  EncodeUIntLE(Len(body) + 2, 2) \o body

DecodeMessageBody(bytes) ==
    LET messageType == ReadUIntLE(bytes, 2) IN IF ~messageType.ok THEN Fail ELSE
    LET payload == DecodePayload(messageType.value, messageType.rest) IN IF ~payload.ok THEN Fail ELSE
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
    { [ZeroMessage EXCEPT !.payload = [tag |-> SequenceNumberResetMessageCode, body |-> ZeroSequenceNumberResetMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> SymbolIndexMappingMessageCode, body |-> ZeroSymbolIndexMappingMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> RetransmissionRequestMessageCode, body |-> ZeroRetransmissionRequestMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> RequestResponseMessageCode, body |-> ZeroRequestResponseMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> HeartbeatResponseMessageCode, body |-> ZeroHeartbeatResponseMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> SymbolIndexMappingRequestMessageCode, body |-> ZeroSymbolIndexMappingRequestMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> RefreshRequestMessageCode, body |-> ZeroRefreshRequestMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> MessageUnavailableMessageCode, body |-> ZeroMessageUnavailableMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> ConsolidatedSymbolClearMessageCode, body |-> ZeroConsolidatedSymbolClearMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> ConsolidatedTradingSessionChangeMessageCode, body |-> ZeroConsolidatedTradingSessionChangeMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> ConsolidatedSecurityStatusMessageCode, body |-> ZeroConsolidatedSecurityStatusMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> RefreshHeaderMessageCode, body |-> ZeroRefreshHeaderMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> BqtMessageCode, body |-> ZeroBqtMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> ConsolidatedSingleSidedQuoteMessageCode, body |-> ZeroConsolidatedSingleSidedQuoteMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> ConsolidatedTradeMessageCode, body |-> ZeroConsolidatedTradeMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> ConsolidatedTradeCancelBustMessageCode, body |-> ZeroConsolidatedTradeCancelBustMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> ConsolidatedTradeCorrectionMessageCode, body |-> ZeroConsolidatedTradeCorrectionMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> ConsolidatedStockSummaryMessageCode, body |-> ZeroConsolidatedStockSummaryMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> ConsolidatedVolumeMessageCode, body |-> ZeroConsolidatedVolumeMessage]] }

(***************************************************************************)
(* Packet                                                                  *)
(***************************************************************************)

Packet ==
    [ packetSize     : Sample(2),
      deliveryFlag   : Sample(1),
      sequenceNumber : Sample(4),
      sendTime       : SendTime,
      message        : SampleLists(OneMessage) ]

EncodePacket(message) ==
    message.packetSize
        \o message.deliveryFlag
        \o EncodeUIntBE(Len(message.message), 1)
        \o message.sequenceNumber
        \o EncodeSendTime(message.sendTime)
        \o EncodeMessageList(message.message)

DecodePacket(bytes) ==
    LET packetSize == ReadBytes(bytes, 2) IN IF ~packetSize.ok THEN Fail ELSE
    LET deliveryFlag == ReadBytes(packetSize.rest, 1) IN IF ~deliveryFlag.ok THEN Fail ELSE
    LET messageCount == ReadUIntBE(deliveryFlag.rest, 1) IN IF ~messageCount.ok THEN Fail ELSE
    LET sequenceNumber == ReadBytes(messageCount.rest, 4) IN IF ~sequenceNumber.ok THEN Fail ELSE
    LET sendTime == DecodeSendTime(sequenceNumber.rest) IN IF ~sendTime.ok THEN Fail ELSE
    LET message == ReadMessageList(sendTime.rest, messageCount.value) IN IF ~message.ok THEN Fail ELSE
    Ok([ packetSize     |-> packetSize.value,
         deliveryFlag   |-> deliveryFlag.value,
         sequenceNumber |-> sequenceNumber.value,
         sendTime       |-> sendTime.value,
         message        |-> message.value ], message.rest)

ZeroPacket ==
    [ packetSize     |-> [i \in 1 .. 2 |-> 0],
      deliveryFlag   |-> [i \in 1 .. 1 |-> 0],
      sequenceNumber |-> [i \in 1 .. 4 |-> 0],
      sendTime       |-> ZeroSendTime,
      message        |-> << >> ]

(* Packet at zero, then each field in turn at the values it is checked at *)
CheckedPacket ==
    { ZeroPacket }
        \cup { [ZeroPacket EXCEPT !.packetSize = one] : one \in Sample(2) }
        \cup { [ZeroPacket EXCEPT !.deliveryFlag = one] : one \in Sample(1) }
        \cup { [ZeroPacket EXCEPT !.sequenceNumber = one] : one \in Sample(4) }
        \cup { [ZeroPacket EXCEPT !.sendTime = one] : one \in CheckedSendTime }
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

(* Every Send Time decodes back to what was encoded, and leaves nothing over *)
RoundTripSendTime ==
    \A message \in CheckedSendTime :
        LET read == DecodeSendTime(EncodeSendTime(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Sequence Number Reset Message decodes back to what was encoded, and leaves nothing over *)
RoundTripSequenceNumberResetMessage ==
    \A message \in CheckedSequenceNumberResetMessage :
        LET read == DecodeSequenceNumberResetMessage(EncodeSequenceNumberResetMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Symbol Index Mapping Message decodes back to what was encoded, and leaves nothing over *)
RoundTripSymbolIndexMappingMessage ==
    \A message \in CheckedSymbolIndexMappingMessage :
        LET read == DecodeSymbolIndexMappingMessage(EncodeSymbolIndexMappingMessage(message))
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

(* Every Request Response Message decodes back to what was encoded, and leaves nothing over *)
RoundTripRequestResponseMessage ==
    \A message \in CheckedRequestResponseMessage :
        LET read == DecodeRequestResponseMessage(EncodeRequestResponseMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Heartbeat Response Message decodes back to what was encoded, and leaves nothing over *)
RoundTripHeartbeatResponseMessage ==
    \A message \in CheckedHeartbeatResponseMessage :
        LET read == DecodeHeartbeatResponseMessage(EncodeHeartbeatResponseMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Symbol Index Mapping Request Message decodes back to what was encoded, and leaves nothing over *)
RoundTripSymbolIndexMappingRequestMessage ==
    \A message \in CheckedSymbolIndexMappingRequestMessage :
        LET read == DecodeSymbolIndexMappingRequestMessage(EncodeSymbolIndexMappingRequestMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Refresh Request Message decodes back to what was encoded, and leaves nothing over *)
RoundTripRefreshRequestMessage ==
    \A message \in CheckedRefreshRequestMessage :
        LET read == DecodeRefreshRequestMessage(EncodeRefreshRequestMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Message Unavailable Message decodes back to what was encoded, and leaves nothing over *)
RoundTripMessageUnavailableMessage ==
    \A message \in CheckedMessageUnavailableMessage :
        LET read == DecodeMessageUnavailableMessage(EncodeMessageUnavailableMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Consolidated Symbol Clear Message decodes back to what was encoded, and leaves nothing over *)
RoundTripConsolidatedSymbolClearMessage ==
    \A message \in CheckedConsolidatedSymbolClearMessage :
        LET read == DecodeConsolidatedSymbolClearMessage(EncodeConsolidatedSymbolClearMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Consolidated Trading Session Change Message decodes back to what was encoded, and leaves nothing over *)
RoundTripConsolidatedTradingSessionChangeMessage ==
    \A message \in CheckedConsolidatedTradingSessionChangeMessage :
        LET read == DecodeConsolidatedTradingSessionChangeMessage(EncodeConsolidatedTradingSessionChangeMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Consolidated Security Status Message decodes back to what was encoded, and leaves nothing over *)
RoundTripConsolidatedSecurityStatusMessage ==
    \A message \in CheckedConsolidatedSecurityStatusMessage :
        LET read == DecodeConsolidatedSecurityStatusMessage(EncodeConsolidatedSecurityStatusMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Full Refresh Header decodes back to what was encoded, and leaves nothing over *)
RoundTripFullRefreshHeader ==
    \A message \in CheckedFullRefreshHeader :
        LET read == DecodeFullRefreshHeader(EncodeFullRefreshHeader(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Refresh Header Message decodes back to what was encoded, and leaves nothing over *)
RoundTripRefreshHeaderMessage ==
    \A message \in CheckedRefreshHeaderMessage :
        LET read == DecodeRefreshHeaderMessage(EncodeRefreshHeaderMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Bqt Message decodes back to what was encoded, and leaves nothing over *)
RoundTripBqtMessage ==
    \A message \in CheckedBqtMessage :
        LET read == DecodeBqtMessage(EncodeBqtMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Consolidated Single Sided Quote Message decodes back to what was encoded, and leaves nothing over *)
RoundTripConsolidatedSingleSidedQuoteMessage ==
    \A message \in CheckedConsolidatedSingleSidedQuoteMessage :
        LET read == DecodeConsolidatedSingleSidedQuoteMessage(EncodeConsolidatedSingleSidedQuoteMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Consolidated Trade Message decodes back to what was encoded, and leaves nothing over *)
RoundTripConsolidatedTradeMessage ==
    \A message \in CheckedConsolidatedTradeMessage :
        LET read == DecodeConsolidatedTradeMessage(EncodeConsolidatedTradeMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Consolidated Trade Cancel Bust Message decodes back to what was encoded, and leaves nothing over *)
RoundTripConsolidatedTradeCancelBustMessage ==
    \A message \in CheckedConsolidatedTradeCancelBustMessage :
        LET read == DecodeConsolidatedTradeCancelBustMessage(EncodeConsolidatedTradeCancelBustMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Consolidated Trade Correction Message decodes back to what was encoded, and leaves nothing over *)
RoundTripConsolidatedTradeCorrectionMessage ==
    \A message \in CheckedConsolidatedTradeCorrectionMessage :
        LET read == DecodeConsolidatedTradeCorrectionMessage(EncodeConsolidatedTradeCorrectionMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Close Price decodes back to what was encoded, and leaves nothing over *)
RoundTripClosePrice ==
    \A message \in CheckedClosePrice :
        LET read == DecodeClosePrice(EncodeClosePrice(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Consolidated Stock Summary Message decodes back to what was encoded, and leaves nothing over *)
RoundTripConsolidatedStockSummaryMessage ==
    \A message \in CheckedConsolidatedStockSummaryMessage :
        LET read == DecodeConsolidatedStockSummaryMessage(EncodeConsolidatedStockSummaryMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Consolidated Volume Message decodes back to what was encoded, and leaves nothing over *)
RoundTripConsolidatedVolumeMessage ==
    \A message \in CheckedConsolidatedVolumeMessage :
        LET read == DecodeConsolidatedVolumeMessage(EncodeConsolidatedVolumeMessage(message))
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

(* A Current Refresh Pkt is selected by the Current Refresh Pkt it is written under *)
SelectsCurrentRefreshPktChoice ==
    \A message \in CheckedCurrentRefreshPktChoice :
        LET sent == EncodeCurrentRefreshPktChoice(message)
            read == DecodeCurrentRefreshPktChoice(message.tag, sent)
        IN  read.ok /\ read.value.tag = message.tag

(* A Payload is selected by the Message Type it is written under *)
SelectsPayload ==
    \A message \in CheckedPayload :
        LET sent == EncodePayload(message)
            read == DecodePayload(message.tag, sent)
        IN  read.ok /\ read.value.tag = message.tag

(* Message Size is written from the bytes it frames *)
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

(* Send Time laid out: what each field holds, and the bytes the model sends it as *)
LaidSendTime ==
    << [ value |-> [ seconds     |-> Placed(1, 4),
                     nanoseconds |-> Placed(5, 4) ],
         sent  |-> Placed(1, 8) ] >>

(* Send Time writes every byte where the model places it, and reads it from there *)
LayoutSendTime ==
    \A at \in DOMAIN LaidSendTime :
        LET laid == LaidSendTime[at]
            read == DecodeSendTime(laid.sent)
        IN  /\ EncodeSendTime(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Sequence Number Reset Message laid out: what each field holds, and the bytes the model sends it as *)
LaidSequenceNumberResetMessage ==
    << [ value |-> [ sourceTime   |-> Placed(1, 4),
                     sourceTimeNs |-> Placed(5, 4),
                     productId    |-> Placed(9, 1),
                     channelId    |-> Placed(10, 1) ],
         sent  |-> Placed(1, 10) ] >>

(* Sequence Number Reset Message writes every byte where the model places it, and reads it from there *)
LayoutSequenceNumberResetMessage ==
    \A at \in DOMAIN LaidSequenceNumberResetMessage :
        LET laid == LaidSequenceNumberResetMessage[at]
            read == DecodeSequenceNumberResetMessage(laid.sent)
        IN  /\ EncodeSequenceNumberResetMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Symbol Index Mapping Message laid out: what each field holds, and the bytes the model sends it as *)
LaidSymbolIndexMappingMessage ==
    << [ value |-> [ symbolIndex     |-> Placed(1, 4),
                     symbol          |-> Placed(5, 11),
                     reserved1       |-> Placed(16, 1),
                     marketId        |-> Placed(17, 2),
                     systemId        |-> Placed(19, 1),
                     exchangeCode    |-> Placed(20, 1),
                     priceScaleCode  |-> Placed(21, 1),
                     securityType    |-> Placed(22, 1),
                     lotSize         |-> Placed(23, 2),
                     prevClosePrice  |-> Placed(25, 4),
                     prevCloseVolume |-> Placed(29, 4),
                     priceResolution |-> Placed(33, 1),
                     roundLot        |-> Placed(34, 1),
                     mpv             |-> Placed(35, 2),
                     unitOfTrade     |-> Placed(37, 2),
                     reserved2       |-> Placed(39, 2) ],
         sent  |-> Placed(1, 40) ] >>

(* Symbol Index Mapping Message writes every byte where the model places it, and reads it from there *)
LayoutSymbolIndexMappingMessage ==
    \A at \in DOMAIN LaidSymbolIndexMappingMessage :
        LET laid == LaidSymbolIndexMappingMessage[at]
            read == DecodeSymbolIndexMappingMessage(laid.sent)
        IN  /\ EncodeSymbolIndexMappingMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Retransmission Request Message laid out: what each field holds, and the bytes the model sends it as *)
LaidRetransmissionRequestMessage ==
    << [ value |-> [ beginSeqNum |-> Placed(1, 4),
                     endSeqNum   |-> Placed(5, 4),
                     sourceId    |-> Placed(9, 10),
                     productId   |-> Placed(19, 1),
                     channelId   |-> Placed(20, 1) ],
         sent  |-> Placed(1, 20) ] >>

(* Retransmission Request Message writes every byte where the model places it, and reads it from there *)
LayoutRetransmissionRequestMessage ==
    \A at \in DOMAIN LaidRetransmissionRequestMessage :
        LET laid == LaidRetransmissionRequestMessage[at]
            read == DecodeRetransmissionRequestMessage(laid.sent)
        IN  /\ EncodeRetransmissionRequestMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Request Response Message laid out: what each field holds, and the bytes the model sends it as *)
LaidRequestResponseMessage ==
    << [ value |-> [ requestSeqNum |-> Placed(1, 4),
                     beginSeqNum   |-> Placed(5, 4),
                     endSeqNum     |-> Placed(9, 4),
                     sourceId      |-> Placed(13, 10),
                     productId     |-> Placed(23, 1),
                     channelId     |-> Placed(24, 1),
                     status        |-> Placed(25, 1) ],
         sent  |-> Placed(1, 25) ] >>

(* Request Response Message writes every byte where the model places it, and reads it from there *)
LayoutRequestResponseMessage ==
    \A at \in DOMAIN LaidRequestResponseMessage :
        LET laid == LaidRequestResponseMessage[at]
            read == DecodeRequestResponseMessage(laid.sent)
        IN  /\ EncodeRequestResponseMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Heartbeat Response Message laid out: what each field holds, and the bytes the model sends it as *)
LaidHeartbeatResponseMessage ==
    << [ value |-> [ sourceId |-> Placed(1, 10) ],
         sent  |-> Placed(1, 10) ] >>

(* Heartbeat Response Message writes every byte where the model places it, and reads it from there *)
LayoutHeartbeatResponseMessage ==
    \A at \in DOMAIN LaidHeartbeatResponseMessage :
        LET laid == LaidHeartbeatResponseMessage[at]
            read == DecodeHeartbeatResponseMessage(laid.sent)
        IN  /\ EncodeHeartbeatResponseMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Symbol Index Mapping Request Message laid out: what each field holds, and the bytes the model sends it as *)
LaidSymbolIndexMappingRequestMessage ==
    << [ value |-> [ symbolIndex      |-> Placed(1, 4),
                     sourceId         |-> Placed(5, 10),
                     productId        |-> Placed(15, 1),
                     channelId        |-> Placed(16, 1),
                     retransmitMethod |-> Placed(17, 1) ],
         sent  |-> Placed(1, 17) ] >>

(* Symbol Index Mapping Request Message writes every byte where the model places it, and reads it from there *)
LayoutSymbolIndexMappingRequestMessage ==
    \A at \in DOMAIN LaidSymbolIndexMappingRequestMessage :
        LET laid == LaidSymbolIndexMappingRequestMessage[at]
            read == DecodeSymbolIndexMappingRequestMessage(laid.sent)
        IN  /\ EncodeSymbolIndexMappingRequestMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Refresh Request Message laid out: what each field holds, and the bytes the model sends it as *)
LaidRefreshRequestMessage ==
    << [ value |-> [ symbolIndex |-> Placed(1, 4),
                     sourceId    |-> Placed(5, 10),
                     productId   |-> Placed(15, 1),
                     channelId   |-> Placed(16, 1) ],
         sent  |-> Placed(1, 16) ] >>

(* Refresh Request Message writes every byte where the model places it, and reads it from there *)
LayoutRefreshRequestMessage ==
    \A at \in DOMAIN LaidRefreshRequestMessage :
        LET laid == LaidRefreshRequestMessage[at]
            read == DecodeRefreshRequestMessage(laid.sent)
        IN  /\ EncodeRefreshRequestMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Message Unavailable Message laid out: what each field holds, and the bytes the model sends it as *)
LaidMessageUnavailableMessage ==
    << [ value |-> [ beginSeqNum |-> Placed(1, 4),
                     endSeqNum   |-> Placed(5, 4),
                     productId   |-> Placed(9, 1),
                     channelId   |-> Placed(10, 1) ],
         sent  |-> Placed(1, 10) ] >>

(* Message Unavailable Message writes every byte where the model places it, and reads it from there *)
LayoutMessageUnavailableMessage ==
    \A at \in DOMAIN LaidMessageUnavailableMessage :
        LET laid == LaidMessageUnavailableMessage[at]
            read == DecodeMessageUnavailableMessage(laid.sent)
        IN  /\ EncodeMessageUnavailableMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Consolidated Symbol Clear Message laid out: what each field holds, and the bytes the model sends it as *)
LaidConsolidatedSymbolClearMessage ==
    << [ value |-> [ sourceTime          |-> Placed(1, 4),
                     sourceTimeNs        |-> Placed(5, 4),
                     symbolIndex         |-> Placed(9, 4),
                     nextSourceSeqNumber |-> Placed(13, 4),
                     marketId            |-> Placed(17, 2) ],
         sent  |-> Placed(1, 18) ] >>

(* Consolidated Symbol Clear Message writes every byte where the model places it, and reads it from there *)
LayoutConsolidatedSymbolClearMessage ==
    \A at \in DOMAIN LaidConsolidatedSymbolClearMessage :
        LET laid == LaidConsolidatedSymbolClearMessage[at]
            read == DecodeConsolidatedSymbolClearMessage(laid.sent)
        IN  /\ EncodeConsolidatedSymbolClearMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Consolidated Trading Session Change Message laid out: what each field holds, and the bytes the model sends it as *)
LaidConsolidatedTradingSessionChangeMessage ==
    << [ value |-> [ sourceTime      |-> Placed(1, 4),
                     sourceTimeNs    |-> Placed(5, 4),
                     symbolIndex     |-> Placed(9, 4),
                     symbolSeqNumber |-> Placed(13, 4),
                     tradeSession    |-> Placed(17, 1),
                     marketId        |-> Placed(18, 2) ],
         sent  |-> Placed(1, 19) ] >>

(* Consolidated Trading Session Change Message writes every byte where the model places it, and reads it from there *)
LayoutConsolidatedTradingSessionChangeMessage ==
    \A at \in DOMAIN LaidConsolidatedTradingSessionChangeMessage :
        LET laid == LaidConsolidatedTradingSessionChangeMessage[at]
            read == DecodeConsolidatedTradingSessionChangeMessage(laid.sent)
        IN  /\ EncodeConsolidatedTradingSessionChangeMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Consolidated Security Status Message laid out: what each field holds, and the bytes the model sends it as *)
LaidConsolidatedSecurityStatusMessage ==
    << [ value |-> [ sourceTime              |-> Placed(1, 4),
                     sourceTimeNs            |-> Placed(5, 4),
                     symbolIndex             |-> Placed(9, 4),
                     symbolSeqNumber         |-> Placed(13, 4),
                     securityStatus          |-> Placed(17, 1),
                     haltCondition           |-> Placed(18, 1),
                     marketId                |-> Placed(19, 2),
                     reserved2               |-> Placed(21, 2),
                     price1                  |-> Placed(23, 4),
                     price2                  |-> Placed(27, 4),
                     ssrTriggeringExchangeId |-> Placed(31, 1),
                     ssrTriggeringVolume     |-> Placed(32, 4),
                     time                    |-> Placed(36, 4),
                     ssrState                |-> Placed(40, 1),
                     marketState             |-> Placed(41, 1),
                     sessionState            |-> Placed(42, 1) ],
         sent  |-> Placed(1, 42) ] >>

(* Consolidated Security Status Message writes every byte where the model places it, and reads it from there *)
LayoutConsolidatedSecurityStatusMessage ==
    \A at \in DOMAIN LaidConsolidatedSecurityStatusMessage :
        LET laid == LaidConsolidatedSecurityStatusMessage[at]
            read == DecodeConsolidatedSecurityStatusMessage(laid.sent)
        IN  /\ EncodeConsolidatedSecurityStatusMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Full Refresh Header laid out: what each field holds, and the bytes the model sends it as *)
LaidFullRefreshHeader ==
    << [ value |-> [ lastSeqNum       |-> Placed(1, 4),
                     lastSymbolSeqNum |-> Placed(5, 4) ],
         sent  |-> Placed(1, 8) ] >>

(* Full Refresh Header writes every byte where the model places it, and reads it from there *)
LayoutFullRefreshHeader ==
    \A at \in DOMAIN LaidFullRefreshHeader :
        LET laid == LaidFullRefreshHeader[at]
            read == DecodeFullRefreshHeader(laid.sent)
        IN  /\ EncodeFullRefreshHeader(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Refresh Header Message laid out: what each field holds, and the bytes the model sends it as *)
LaidRefreshHeaderMessage ==
    LET first ==
            [ totalRefreshPkts        |-> Placed(3, 2),
              currentRefreshPktChoice |-> [tag |-> FullRefreshHeaderCode, body |-> LaidFullRefreshHeader[1].value] ]
    IN
    << [ value |-> first,
         sent  |-> <<1, 0>> \o Placed(3, 2) \o LaidFullRefreshHeader[1].sent ],
       [ value |-> [first EXCEPT !.currentRefreshPktChoice = [tag |-> CurrentRefreshPktNoneCode, body |-> [empty |-> 0]]],
         sent  |-> <<0, 0>> \o Placed(3, 2) ] >>

(* Refresh Header Message writes every byte where the model places it, and reads it from there *)
LayoutRefreshHeaderMessage ==
    \A at \in DOMAIN LaidRefreshHeaderMessage :
        LET laid == LaidRefreshHeaderMessage[at]
            read == DecodeRefreshHeaderMessage(laid.sent)
        IN  /\ EncodeRefreshHeaderMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Bqt Message laid out: what each field holds, and the bytes the model sends it as *)
LaidBqtMessage ==
    << [ value |-> [ symbolIndex            |-> Placed(1, 4),
                     symbolSeqNumber        |-> Placed(5, 4),
                     askPrice               |-> Placed(9, 4),
                     askVolume              |-> Placed(13, 4),
                     bidPrice               |-> Placed(17, 4),
                     bidVolume              |-> Placed(21, 4),
                     askQuoteCondition      |-> Placed(25, 1),
                     bidQuoteCondition      |-> Placed(26, 1),
                     retailPricingIndicator |-> Placed(27, 1),
                     marketIdOfBestAsk      |-> Placed(28, 2),
                     marketIdOfBestBid      |-> Placed(30, 2) ],
         sent  |-> Placed(1, 31) ] >>

(* Bqt Message writes every byte where the model places it, and reads it from there *)
LayoutBqtMessage ==
    \A at \in DOMAIN LaidBqtMessage :
        LET laid == LaidBqtMessage[at]
            read == DecodeBqtMessage(laid.sent)
        IN  /\ EncodeBqtMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Consolidated Single Sided Quote Message laid out: what each field holds, and the bytes the model sends it as *)
LaidConsolidatedSingleSidedQuoteMessage ==
    << [ value |-> [ symbolIndex            |-> Placed(1, 4),
                     symbolSeqNumber        |-> Placed(5, 4),
                     side                   |-> Placed(9, 1),
                     price                  |-> Placed(10, 4),
                     volume                 |-> Placed(14, 4),
                     quoteCondition         |-> Placed(18, 1),
                     retailPricingIndicator |-> Placed(19, 1),
                     marketId               |-> Placed(20, 2) ],
         sent  |-> Placed(1, 21) ] >>

(* Consolidated Single Sided Quote Message writes every byte where the model places it, and reads it from there *)
LayoutConsolidatedSingleSidedQuoteMessage ==
    \A at \in DOMAIN LaidConsolidatedSingleSidedQuoteMessage :
        LET laid == LaidConsolidatedSingleSidedQuoteMessage[at]
            read == DecodeConsolidatedSingleSidedQuoteMessage(laid.sent)
        IN  /\ EncodeConsolidatedSingleSidedQuoteMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Consolidated Trade Message laid out: what each field holds, and the bytes the model sends it as *)
LaidConsolidatedTradeMessage ==
    << [ value |-> [ sourceTime         |-> Placed(1, 4),
                     sourceTimeNs       |-> Placed(5, 4),
                     symbolIndex        |-> Placed(9, 4),
                     symbolSeqNumber    |-> Placed(13, 4),
                     tradeId            |-> Placed(17, 4),
                     price              |-> Placed(21, 4),
                     volume             |-> Placed(25, 4),
                     tradeCondition1    |-> Placed(29, 1),
                     tradeCondition2    |-> Placed(30, 1),
                     tradeCondition3    |-> Placed(31, 1),
                     tradeCondition4    |-> Placed(32, 1),
                     tradeThroughExempt |-> Placed(33, 1),
                     liquidityFlag      |-> Placed(34, 1),
                     askPrice           |-> Placed(35, 4),
                     askVolume          |-> Placed(39, 4),
                     bidPrice           |-> Placed(43, 4),
                     bidVolume          |-> Placed(47, 4),
                     marketId           |-> Placed(51, 2) ],
         sent  |-> Placed(1, 52) ] >>

(* Consolidated Trade Message writes every byte where the model places it, and reads it from there *)
LayoutConsolidatedTradeMessage ==
    \A at \in DOMAIN LaidConsolidatedTradeMessage :
        LET laid == LaidConsolidatedTradeMessage[at]
            read == DecodeConsolidatedTradeMessage(laid.sent)
        IN  /\ EncodeConsolidatedTradeMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Consolidated Trade Cancel Bust Message laid out: what each field holds, and the bytes the model sends it as *)
LaidConsolidatedTradeCancelBustMessage ==
    << [ value |-> [ sourceTime      |-> Placed(1, 4),
                     sourceTimeNs    |-> Placed(5, 4),
                     symbolIndex     |-> Placed(9, 4),
                     symbolSeqNumber |-> Placed(13, 4),
                     tradeId         |-> Placed(17, 4),
                     marketId        |-> Placed(21, 2) ],
         sent  |-> Placed(1, 22) ] >>

(* Consolidated Trade Cancel Bust Message writes every byte where the model places it, and reads it from there *)
LayoutConsolidatedTradeCancelBustMessage ==
    \A at \in DOMAIN LaidConsolidatedTradeCancelBustMessage :
        LET laid == LaidConsolidatedTradeCancelBustMessage[at]
            read == DecodeConsolidatedTradeCancelBustMessage(laid.sent)
        IN  /\ EncodeConsolidatedTradeCancelBustMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Consolidated Trade Correction Message laid out: what each field holds, and the bytes the model sends it as *)
LaidConsolidatedTradeCorrectionMessage ==
    << [ value |-> [ sourceTime         |-> Placed(1, 4),
                     sourceTimeNs       |-> Placed(5, 4),
                     symbolIndex        |-> Placed(9, 4),
                     symbolSeqNumber    |-> Placed(13, 4),
                     originalTradeId    |-> Placed(17, 4),
                     tradeId            |-> Placed(21, 4),
                     price              |-> Placed(25, 4),
                     volume             |-> Placed(29, 4),
                     tradeCondition1    |-> Placed(33, 1),
                     tradeCondition2    |-> Placed(34, 1),
                     tradeCondition3    |-> Placed(35, 1),
                     tradeCondition4    |-> Placed(36, 1),
                     tradeThroughExempt |-> Placed(37, 1),
                     marketId           |-> Placed(38, 2) ],
         sent  |-> Placed(1, 39) ] >>

(* Consolidated Trade Correction Message writes every byte where the model places it, and reads it from there *)
LayoutConsolidatedTradeCorrectionMessage ==
    \A at \in DOMAIN LaidConsolidatedTradeCorrectionMessage :
        LET laid == LaidConsolidatedTradeCorrectionMessage[at]
            read == DecodeConsolidatedTradeCorrectionMessage(laid.sent)
        IN  /\ EncodeConsolidatedTradeCorrectionMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Close Price laid out: what each field holds, and the bytes the model sends it as *)
LaidClosePrice ==
    << [ value |-> [ marketIdOfTheClose |-> Placed(1, 2),
                     close              |-> Placed(3, 4) ],
         sent  |-> Placed(1, 6) ] >>

(* Close Price writes every byte where the model places it, and reads it from there *)
LayoutClosePrice ==
    \A at \in DOMAIN LaidClosePrice :
        LET laid == LaidClosePrice[at]
            read == DecodeClosePrice(laid.sent)
        IN  /\ EncodeClosePrice(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Consolidated Stock Summary Message laid out: what each field holds, and the bytes the model sends it as *)
LaidConsolidatedStockSummaryMessage ==
    << [ value |-> [ sourceTime          |-> Placed(1, 4),
                     sourceTimeNs        |-> Placed(5, 4),
                     symbolIndex         |-> Placed(9, 4),
                     highPrice           |-> Placed(13, 4),
                     lowPrice            |-> Placed(17, 4),
                     open                |-> Placed(21, 4),
                     totalVolume         |-> Placed(25, 4),
                     marketIdOfHighPrice |-> Placed(29, 2),
                     marketIdOfLowPrice  |-> Placed(31, 2),
                     marketIdOfOpenPrice |-> Placed(33, 2),
                     closePrice          |-> <<LaidClosePrice[1].value, LaidClosePrice[1].value>> ],
         sent  |-> Placed(1, 34) \o <<2>> \o LaidClosePrice[1].sent \o LaidClosePrice[1].sent ] >>

(* Consolidated Stock Summary Message writes every byte where the model places it, and reads it from there *)
LayoutConsolidatedStockSummaryMessage ==
    \A at \in DOMAIN LaidConsolidatedStockSummaryMessage :
        LET laid == LaidConsolidatedStockSummaryMessage[at]
            read == DecodeConsolidatedStockSummaryMessage(laid.sent)
        IN  /\ EncodeConsolidatedStockSummaryMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Consolidated Volume Message laid out: what each field holds, and the bytes the model sends it as *)
LaidConsolidatedVolumeMessage ==
    << [ value |-> [ symbolIndex     |-> Placed(1, 4),
                     symbolSeqNumber |-> Placed(5, 4),
                     totalVolume     |-> Placed(9, 4),
                     reason          |-> Placed(13, 1),
                     complete        |-> Placed(14, 1) ],
         sent  |-> Placed(1, 14) ] >>

(* Consolidated Volume Message writes every byte where the model places it, and reads it from there *)
LayoutConsolidatedVolumeMessage ==
    \A at \in DOMAIN LaidConsolidatedVolumeMessage :
        LET laid == LaidConsolidatedVolumeMessage[at]
            read == DecodeConsolidatedVolumeMessage(laid.sent)
        IN  /\ EncodeConsolidatedVolumeMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Message laid out: what each field holds, and the bytes the model sends it as *)
LaidMessage ==
    << [ value |-> [ payload |-> [tag |-> SequenceNumberResetMessageCode, body |-> LaidSequenceNumberResetMessage[1].value] ],
         sent  |-> <<14, 0, 1, 0>> \o LaidSequenceNumberResetMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> SymbolIndexMappingMessageCode, body |-> LaidSymbolIndexMappingMessage[1].value] ],
         sent  |-> <<44, 0, 3, 0>> \o LaidSymbolIndexMappingMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> RetransmissionRequestMessageCode, body |-> LaidRetransmissionRequestMessage[1].value] ],
         sent  |-> <<24, 0, 10, 0>> \o LaidRetransmissionRequestMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> RequestResponseMessageCode, body |-> LaidRequestResponseMessage[1].value] ],
         sent  |-> <<29, 0, 11, 0>> \o LaidRequestResponseMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> HeartbeatResponseMessageCode, body |-> LaidHeartbeatResponseMessage[1].value] ],
         sent  |-> <<14, 0, 12, 0>> \o LaidHeartbeatResponseMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> SymbolIndexMappingRequestMessageCode, body |-> LaidSymbolIndexMappingRequestMessage[1].value] ],
         sent  |-> <<21, 0, 13, 0>> \o LaidSymbolIndexMappingRequestMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> RefreshRequestMessageCode, body |-> LaidRefreshRequestMessage[1].value] ],
         sent  |-> <<20, 0, 15, 0>> \o LaidRefreshRequestMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> MessageUnavailableMessageCode, body |-> LaidMessageUnavailableMessage[1].value] ],
         sent  |-> <<14, 0, 31, 0>> \o LaidMessageUnavailableMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> ConsolidatedSymbolClearMessageCode, body |-> LaidConsolidatedSymbolClearMessage[1].value] ],
         sent  |-> <<22, 0, 32, 0>> \o LaidConsolidatedSymbolClearMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> ConsolidatedTradingSessionChangeMessageCode, body |-> LaidConsolidatedTradingSessionChangeMessage[1].value] ],
         sent  |-> <<23, 0, 33, 0>> \o LaidConsolidatedTradingSessionChangeMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> ConsolidatedSecurityStatusMessageCode, body |-> LaidConsolidatedSecurityStatusMessage[1].value] ],
         sent  |-> <<46, 0, 34, 0>> \o LaidConsolidatedSecurityStatusMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> RefreshHeaderMessageCode, body |-> LaidRefreshHeaderMessage[1].value] ],
         sent  |-> <<16, 0, 35, 0>> \o LaidRefreshHeaderMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> BqtMessageCode, body |-> LaidBqtMessage[1].value] ],
         sent  |-> <<35, 0, 142, 0>> \o LaidBqtMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> ConsolidatedSingleSidedQuoteMessageCode, body |-> LaidConsolidatedSingleSidedQuoteMessage[1].value] ],
         sent  |-> <<25, 0, 143, 0>> \o LaidConsolidatedSingleSidedQuoteMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> ConsolidatedTradeMessageCode, body |-> LaidConsolidatedTradeMessage[1].value] ],
         sent  |-> <<56, 0, 220, 0>> \o LaidConsolidatedTradeMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> ConsolidatedTradeCancelBustMessageCode, body |-> LaidConsolidatedTradeCancelBustMessage[1].value] ],
         sent  |-> <<26, 0, 221, 0>> \o LaidConsolidatedTradeCancelBustMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> ConsolidatedTradeCorrectionMessageCode, body |-> LaidConsolidatedTradeCorrectionMessage[1].value] ],
         sent  |-> <<43, 0, 222, 0>> \o LaidConsolidatedTradeCorrectionMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> ConsolidatedStockSummaryMessageCode, body |-> LaidConsolidatedStockSummaryMessage[1].value] ],
         sent  |-> <<51, 0, 229, 0>> \o LaidConsolidatedStockSummaryMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> ConsolidatedVolumeMessageCode, body |-> LaidConsolidatedVolumeMessage[1].value] ],
         sent  |-> <<18, 0, 240, 0>> \o LaidConsolidatedVolumeMessage[1].sent ] >>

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
    << [ value |-> [ packetSize     |-> Placed(1, 2),
                     deliveryFlag   |-> Placed(3, 1),
                     sequenceNumber |-> Placed(5, 4),
                     sendTime       |-> LaidSendTime[1].value,
                     message        |-> <<LaidMessage[1].value, LaidMessage[2].value>> ],
         sent  |-> Placed(1, 3) \o <<2>> \o Placed(5, 4) \o LaidSendTime[1].sent \o LaidMessage[1].sent \o LaidMessage[2].sent ] >>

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

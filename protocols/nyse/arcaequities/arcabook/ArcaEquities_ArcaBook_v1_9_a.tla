------------------- MODULE ArcaEquities_ArcaBook_v1_9_a --------------------
(***************************************************************************)
(* New York Stock Exchange ArcaBook v1.9.a                                 *)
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
(* Source Time Reference Message: 12 bytes                                 *)
(***************************************************************************)

SourceTimeReferenceMessage ==
    [ symbolIndex  : Sample(4),
      symbolSeqNum : Sample(4),
      sourceTime   : Sample(4) ]

EncodeSourceTimeReferenceMessage(message) ==
    message.symbolIndex
        \o message.symbolSeqNum
        \o message.sourceTime

DecodeSourceTimeReferenceMessage(bytes) ==
    LET symbolIndex == ReadBytes(bytes, 4) IN IF ~symbolIndex.ok THEN Fail ELSE
    LET symbolSeqNum == ReadBytes(symbolIndex.rest, 4) IN IF ~symbolSeqNum.ok THEN Fail ELSE
    LET sourceTime == ReadBytes(symbolSeqNum.rest, 4) IN IF ~sourceTime.ok THEN Fail ELSE
    Ok([ symbolIndex  |-> symbolIndex.value,
         symbolSeqNum |-> symbolSeqNum.value,
         sourceTime   |-> sourceTime.value ], sourceTime.rest)

ZeroSourceTimeReferenceMessage ==
    [ symbolIndex  |-> [i \in 1 .. 4 |-> 0],
      symbolSeqNum |-> [i \in 1 .. 4 |-> 0],
      sourceTime   |-> [i \in 1 .. 4 |-> 0] ]

(* Source Time Reference Message at zero, then each field in turn at the values it is checked at *)
CheckedSourceTimeReferenceMessage ==
    { ZeroSourceTimeReferenceMessage }
        \cup { [ZeroSourceTimeReferenceMessage EXCEPT !.symbolIndex = one] : one \in Sample(4) }
        \cup { [ZeroSourceTimeReferenceMessage EXCEPT !.symbolSeqNum = one] : one \in Sample(4) }
        \cup { [ZeroSourceTimeReferenceMessage EXCEPT !.sourceTime = one] : one \in Sample(4) }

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
(* Symbol Index Mapping Message: 34 bytes                                  *)
(***************************************************************************)

SymbolIndexMappingMessage ==
    [ symbolIndex     : Sample(4),
      symbol          : Sample(11),
      filler          : Sample(1),
      marketId        : Sample(2),
      systemId        : Sample(1),
      exchangeCode    : Sample(1),
      priceScaleCode  : Sample(1),
      securityType    : Sample(1),
      uot             : Sample(2),
      prevClosePrice  : Sample(4),
      prevCloseVolume : Sample(4),
      priceResolution : Sample(1),
      roundLot        : Sample(1) ]

EncodeSymbolIndexMappingMessage(message) ==
    message.symbolIndex
        \o message.symbol
        \o message.filler
        \o message.marketId
        \o message.systemId
        \o message.exchangeCode
        \o message.priceScaleCode
        \o message.securityType
        \o message.uot
        \o message.prevClosePrice
        \o message.prevCloseVolume
        \o message.priceResolution
        \o message.roundLot

DecodeSymbolIndexMappingMessage(bytes) ==
    LET symbolIndex == ReadBytes(bytes, 4) IN IF ~symbolIndex.ok THEN Fail ELSE
    LET symbol == ReadBytes(symbolIndex.rest, 11) IN IF ~symbol.ok THEN Fail ELSE
    LET filler == ReadBytes(symbol.rest, 1) IN IF ~filler.ok THEN Fail ELSE
    LET marketId == ReadBytes(filler.rest, 2) IN IF ~marketId.ok THEN Fail ELSE
    LET systemId == ReadBytes(marketId.rest, 1) IN IF ~systemId.ok THEN Fail ELSE
    LET exchangeCode == ReadBytes(systemId.rest, 1) IN IF ~exchangeCode.ok THEN Fail ELSE
    LET priceScaleCode == ReadBytes(exchangeCode.rest, 1) IN IF ~priceScaleCode.ok THEN Fail ELSE
    LET securityType == ReadBytes(priceScaleCode.rest, 1) IN IF ~securityType.ok THEN Fail ELSE
    LET uot == ReadBytes(securityType.rest, 2) IN IF ~uot.ok THEN Fail ELSE
    LET prevClosePrice == ReadBytes(uot.rest, 4) IN IF ~prevClosePrice.ok THEN Fail ELSE
    LET prevCloseVolume == ReadBytes(prevClosePrice.rest, 4) IN IF ~prevCloseVolume.ok THEN Fail ELSE
    LET priceResolution == ReadBytes(prevCloseVolume.rest, 1) IN IF ~priceResolution.ok THEN Fail ELSE
    LET roundLot == ReadBytes(priceResolution.rest, 1) IN IF ~roundLot.ok THEN Fail ELSE
    Ok([ symbolIndex     |-> symbolIndex.value,
         symbol          |-> symbol.value,
         filler          |-> filler.value,
         marketId        |-> marketId.value,
         systemId        |-> systemId.value,
         exchangeCode    |-> exchangeCode.value,
         priceScaleCode  |-> priceScaleCode.value,
         securityType    |-> securityType.value,
         uot             |-> uot.value,
         prevClosePrice  |-> prevClosePrice.value,
         prevCloseVolume |-> prevCloseVolume.value,
         priceResolution |-> priceResolution.value,
         roundLot        |-> roundLot.value ], roundLot.rest)

ZeroSymbolIndexMappingMessage ==
    [ symbolIndex     |-> [i \in 1 .. 4 |-> 0],
      symbol          |-> [i \in 1 .. 11 |-> 0],
      filler          |-> [i \in 1 .. 1 |-> 0],
      marketId        |-> [i \in 1 .. 2 |-> 0],
      systemId        |-> [i \in 1 .. 1 |-> 0],
      exchangeCode    |-> [i \in 1 .. 1 |-> 0],
      priceScaleCode  |-> [i \in 1 .. 1 |-> 0],
      securityType    |-> [i \in 1 .. 1 |-> 0],
      uot             |-> [i \in 1 .. 2 |-> 0],
      prevClosePrice  |-> [i \in 1 .. 4 |-> 0],
      prevCloseVolume |-> [i \in 1 .. 4 |-> 0],
      priceResolution |-> [i \in 1 .. 1 |-> 0],
      roundLot        |-> [i \in 1 .. 1 |-> 0] ]

(* Symbol Index Mapping Message at zero, then each field in turn at the values it is checked at *)
CheckedSymbolIndexMappingMessage ==
    { ZeroSymbolIndexMappingMessage }
        \cup { [ZeroSymbolIndexMappingMessage EXCEPT !.symbolIndex = one] : one \in Sample(4) }
        \cup { [ZeroSymbolIndexMappingMessage EXCEPT !.symbol = one] : one \in Sample(11) }
        \cup { [ZeroSymbolIndexMappingMessage EXCEPT !.filler = one] : one \in Sample(1) }
        \cup { [ZeroSymbolIndexMappingMessage EXCEPT !.marketId = one] : one \in Sample(2) }
        \cup { [ZeroSymbolIndexMappingMessage EXCEPT !.systemId = one] : one \in Sample(1) }
        \cup { [ZeroSymbolIndexMappingMessage EXCEPT !.exchangeCode = one] : one \in Sample(1) }
        \cup { [ZeroSymbolIndexMappingMessage EXCEPT !.priceScaleCode = one] : one \in Sample(1) }
        \cup { [ZeroSymbolIndexMappingMessage EXCEPT !.securityType = one] : one \in Sample(1) }
        \cup { [ZeroSymbolIndexMappingMessage EXCEPT !.uot = one] : one \in Sample(2) }
        \cup { [ZeroSymbolIndexMappingMessage EXCEPT !.prevClosePrice = one] : one \in Sample(4) }
        \cup { [ZeroSymbolIndexMappingMessage EXCEPT !.prevCloseVolume = one] : one \in Sample(4) }
        \cup { [ZeroSymbolIndexMappingMessage EXCEPT !.priceResolution = one] : one \in Sample(1) }
        \cup { [ZeroSymbolIndexMappingMessage EXCEPT !.roundLot = one] : one \in Sample(1) }

(***************************************************************************)
(* Vendor Mapping Message: 33 bytes                                        *)
(***************************************************************************)

VendorMappingMessage ==
    [ symbolIndex : Sample(4),
      vendorId    : Sample(8),
      vendorId2   : Sample(20),
      vendor      : Sample(1) ]

EncodeVendorMappingMessage(message) ==
    message.symbolIndex
        \o message.vendorId
        \o message.vendorId2
        \o message.vendor

DecodeVendorMappingMessage(bytes) ==
    LET symbolIndex == ReadBytes(bytes, 4) IN IF ~symbolIndex.ok THEN Fail ELSE
    LET vendorId == ReadBytes(symbolIndex.rest, 8) IN IF ~vendorId.ok THEN Fail ELSE
    LET vendorId2 == ReadBytes(vendorId.rest, 20) IN IF ~vendorId2.ok THEN Fail ELSE
    LET vendor == ReadBytes(vendorId2.rest, 1) IN IF ~vendor.ok THEN Fail ELSE
    Ok([ symbolIndex |-> symbolIndex.value,
         vendorId    |-> vendorId.value,
         vendorId2   |-> vendorId2.value,
         vendor      |-> vendor.value ], vendor.rest)

ZeroVendorMappingMessage ==
    [ symbolIndex |-> [i \in 1 .. 4 |-> 0],
      vendorId    |-> [i \in 1 .. 8 |-> 0],
      vendorId2   |-> [i \in 1 .. 20 |-> 0],
      vendor      |-> [i \in 1 .. 1 |-> 0] ]

(* Vendor Mapping Message at zero, then each field in turn at the values it is checked at *)
CheckedVendorMappingMessage ==
    { ZeroVendorMappingMessage }
        \cup { [ZeroVendorMappingMessage EXCEPT !.symbolIndex = one] : one \in Sample(4) }
        \cup { [ZeroVendorMappingMessage EXCEPT !.vendorId = one] : one \in Sample(8) }
        \cup { [ZeroVendorMappingMessage EXCEPT !.vendorId2 = one] : one \in Sample(20) }
        \cup { [ZeroVendorMappingMessage EXCEPT !.vendor = one] : one \in Sample(1) }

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
(* Symbol Clear Message: 16 bytes                                          *)
(***************************************************************************)

SymbolClearMessage ==
    [ sourceTime       : Sample(4),
      sourceTimeNs     : Sample(4),
      symbolIndex      : Sample(4),
      nextSourceSeqNum : Sample(4) ]

EncodeSymbolClearMessage(message) ==
    message.sourceTime
        \o message.sourceTimeNs
        \o message.symbolIndex
        \o message.nextSourceSeqNum

DecodeSymbolClearMessage(bytes) ==
    LET sourceTime == ReadBytes(bytes, 4) IN IF ~sourceTime.ok THEN Fail ELSE
    LET sourceTimeNs == ReadBytes(sourceTime.rest, 4) IN IF ~sourceTimeNs.ok THEN Fail ELSE
    LET symbolIndex == ReadBytes(sourceTimeNs.rest, 4) IN IF ~symbolIndex.ok THEN Fail ELSE
    LET nextSourceSeqNum == ReadBytes(symbolIndex.rest, 4) IN IF ~nextSourceSeqNum.ok THEN Fail ELSE
    Ok([ sourceTime       |-> sourceTime.value,
         sourceTimeNs     |-> sourceTimeNs.value,
         symbolIndex      |-> symbolIndex.value,
         nextSourceSeqNum |-> nextSourceSeqNum.value ], nextSourceSeqNum.rest)

ZeroSymbolClearMessage ==
    [ sourceTime       |-> [i \in 1 .. 4 |-> 0],
      sourceTimeNs     |-> [i \in 1 .. 4 |-> 0],
      symbolIndex      |-> [i \in 1 .. 4 |-> 0],
      nextSourceSeqNum |-> [i \in 1 .. 4 |-> 0] ]

(* Symbol Clear Message at zero, then each field in turn at the values it is checked at *)
CheckedSymbolClearMessage ==
    { ZeroSymbolClearMessage }
        \cup { [ZeroSymbolClearMessage EXCEPT !.sourceTime = one] : one \in Sample(4) }
        \cup { [ZeroSymbolClearMessage EXCEPT !.sourceTimeNs = one] : one \in Sample(4) }
        \cup { [ZeroSymbolClearMessage EXCEPT !.symbolIndex = one] : one \in Sample(4) }
        \cup { [ZeroSymbolClearMessage EXCEPT !.nextSourceSeqNum = one] : one \in Sample(4) }

(***************************************************************************)
(* Trading Session Change Message: 17 bytes                                *)
(***************************************************************************)

TradingSessionChangeMessage ==
    [ sourceTime     : Sample(4),
      sourceTimeNs   : Sample(4),
      symbolIndex    : Sample(4),
      symbolSeqNum   : Sample(4),
      tradingSession : Sample(1) ]

EncodeTradingSessionChangeMessage(message) ==
    message.sourceTime
        \o message.sourceTimeNs
        \o message.symbolIndex
        \o message.symbolSeqNum
        \o message.tradingSession

DecodeTradingSessionChangeMessage(bytes) ==
    LET sourceTime == ReadBytes(bytes, 4) IN IF ~sourceTime.ok THEN Fail ELSE
    LET sourceTimeNs == ReadBytes(sourceTime.rest, 4) IN IF ~sourceTimeNs.ok THEN Fail ELSE
    LET symbolIndex == ReadBytes(sourceTimeNs.rest, 4) IN IF ~symbolIndex.ok THEN Fail ELSE
    LET symbolSeqNum == ReadBytes(symbolIndex.rest, 4) IN IF ~symbolSeqNum.ok THEN Fail ELSE
    LET tradingSession == ReadBytes(symbolSeqNum.rest, 1) IN IF ~tradingSession.ok THEN Fail ELSE
    Ok([ sourceTime     |-> sourceTime.value,
         sourceTimeNs   |-> sourceTimeNs.value,
         symbolIndex    |-> symbolIndex.value,
         symbolSeqNum   |-> symbolSeqNum.value,
         tradingSession |-> tradingSession.value ], tradingSession.rest)

ZeroTradingSessionChangeMessage ==
    [ sourceTime     |-> [i \in 1 .. 4 |-> 0],
      sourceTimeNs   |-> [i \in 1 .. 4 |-> 0],
      symbolIndex    |-> [i \in 1 .. 4 |-> 0],
      symbolSeqNum   |-> [i \in 1 .. 4 |-> 0],
      tradingSession |-> [i \in 1 .. 1 |-> 0] ]

(* Trading Session Change Message at zero, then each field in turn at the values it is checked at *)
CheckedTradingSessionChangeMessage ==
    { ZeroTradingSessionChangeMessage }
        \cup { [ZeroTradingSessionChangeMessage EXCEPT !.sourceTime = one] : one \in Sample(4) }
        \cup { [ZeroTradingSessionChangeMessage EXCEPT !.sourceTimeNs = one] : one \in Sample(4) }
        \cup { [ZeroTradingSessionChangeMessage EXCEPT !.symbolIndex = one] : one \in Sample(4) }
        \cup { [ZeroTradingSessionChangeMessage EXCEPT !.symbolSeqNum = one] : one \in Sample(4) }
        \cup { [ZeroTradingSessionChangeMessage EXCEPT !.tradingSession = one] : one \in Sample(1) }

(***************************************************************************)
(* Security Status Message: 18 bytes                                       *)
(***************************************************************************)

SecurityStatusMessage ==
    [ sourceTime     : Sample(4),
      sourceTimeNs   : Sample(4),
      symbolIndex    : Sample(4),
      symbolSeqNum   : Sample(4),
      securityStatus : Sample(1),
      haltCondition  : Sample(1) ]

EncodeSecurityStatusMessage(message) ==
    message.sourceTime
        \o message.sourceTimeNs
        \o message.symbolIndex
        \o message.symbolSeqNum
        \o message.securityStatus
        \o message.haltCondition

DecodeSecurityStatusMessage(bytes) ==
    LET sourceTime == ReadBytes(bytes, 4) IN IF ~sourceTime.ok THEN Fail ELSE
    LET sourceTimeNs == ReadBytes(sourceTime.rest, 4) IN IF ~sourceTimeNs.ok THEN Fail ELSE
    LET symbolIndex == ReadBytes(sourceTimeNs.rest, 4) IN IF ~symbolIndex.ok THEN Fail ELSE
    LET symbolSeqNum == ReadBytes(symbolIndex.rest, 4) IN IF ~symbolSeqNum.ok THEN Fail ELSE
    LET securityStatus == ReadBytes(symbolSeqNum.rest, 1) IN IF ~securityStatus.ok THEN Fail ELSE
    LET haltCondition == ReadBytes(securityStatus.rest, 1) IN IF ~haltCondition.ok THEN Fail ELSE
    Ok([ sourceTime     |-> sourceTime.value,
         sourceTimeNs   |-> sourceTimeNs.value,
         symbolIndex    |-> symbolIndex.value,
         symbolSeqNum   |-> symbolSeqNum.value,
         securityStatus |-> securityStatus.value,
         haltCondition  |-> haltCondition.value ], haltCondition.rest)

ZeroSecurityStatusMessage ==
    [ sourceTime     |-> [i \in 1 .. 4 |-> 0],
      sourceTimeNs   |-> [i \in 1 .. 4 |-> 0],
      symbolIndex    |-> [i \in 1 .. 4 |-> 0],
      symbolSeqNum   |-> [i \in 1 .. 4 |-> 0],
      securityStatus |-> [i \in 1 .. 1 |-> 0],
      haltCondition  |-> [i \in 1 .. 1 |-> 0] ]

(* Security Status Message at zero, then each field in turn at the values it is checked at *)
CheckedSecurityStatusMessage ==
    { ZeroSecurityStatusMessage }
        \cup { [ZeroSecurityStatusMessage EXCEPT !.sourceTime = one] : one \in Sample(4) }
        \cup { [ZeroSecurityStatusMessage EXCEPT !.sourceTimeNs = one] : one \in Sample(4) }
        \cup { [ZeroSecurityStatusMessage EXCEPT !.symbolIndex = one] : one \in Sample(4) }
        \cup { [ZeroSecurityStatusMessage EXCEPT !.symbolSeqNum = one] : one \in Sample(4) }
        \cup { [ZeroSecurityStatusMessage EXCEPT !.securityStatus = one] : one \in Sample(1) }
        \cup { [ZeroSecurityStatusMessage EXCEPT !.haltCondition = one] : one \in Sample(1) }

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
(* Add Order Message: 27 bytes                                             *)
(***************************************************************************)

AddOrderMessage ==
    [ sourceTimeNs        : Sample(4),
      symbolIndex         : Sample(4),
      symbolSeqNum        : Sample(4),
      orderId             : Sample(4),
      price               : Sample(4),
      volume              : Sample(4),
      side                : Sample(1),
      orderIdgtcIndicator : Sample(1),
      tradeSession        : Sample(1) ]

EncodeAddOrderMessage(message) ==
    message.sourceTimeNs
        \o message.symbolIndex
        \o message.symbolSeqNum
        \o message.orderId
        \o message.price
        \o message.volume
        \o message.side
        \o message.orderIdgtcIndicator
        \o message.tradeSession

DecodeAddOrderMessage(bytes) ==
    LET sourceTimeNs == ReadBytes(bytes, 4) IN IF ~sourceTimeNs.ok THEN Fail ELSE
    LET symbolIndex == ReadBytes(sourceTimeNs.rest, 4) IN IF ~symbolIndex.ok THEN Fail ELSE
    LET symbolSeqNum == ReadBytes(symbolIndex.rest, 4) IN IF ~symbolSeqNum.ok THEN Fail ELSE
    LET orderId == ReadBytes(symbolSeqNum.rest, 4) IN IF ~orderId.ok THEN Fail ELSE
    LET price == ReadBytes(orderId.rest, 4) IN IF ~price.ok THEN Fail ELSE
    LET volume == ReadBytes(price.rest, 4) IN IF ~volume.ok THEN Fail ELSE
    LET side == ReadBytes(volume.rest, 1) IN IF ~side.ok THEN Fail ELSE
    LET orderIdgtcIndicator == ReadBytes(side.rest, 1) IN IF ~orderIdgtcIndicator.ok THEN Fail ELSE
    LET tradeSession == ReadBytes(orderIdgtcIndicator.rest, 1) IN IF ~tradeSession.ok THEN Fail ELSE
    Ok([ sourceTimeNs        |-> sourceTimeNs.value,
         symbolIndex         |-> symbolIndex.value,
         symbolSeqNum        |-> symbolSeqNum.value,
         orderId             |-> orderId.value,
         price               |-> price.value,
         volume              |-> volume.value,
         side                |-> side.value,
         orderIdgtcIndicator |-> orderIdgtcIndicator.value,
         tradeSession        |-> tradeSession.value ], tradeSession.rest)

ZeroAddOrderMessage ==
    [ sourceTimeNs        |-> [i \in 1 .. 4 |-> 0],
      symbolIndex         |-> [i \in 1 .. 4 |-> 0],
      symbolSeqNum        |-> [i \in 1 .. 4 |-> 0],
      orderId             |-> [i \in 1 .. 4 |-> 0],
      price               |-> [i \in 1 .. 4 |-> 0],
      volume              |-> [i \in 1 .. 4 |-> 0],
      side                |-> [i \in 1 .. 1 |-> 0],
      orderIdgtcIndicator |-> [i \in 1 .. 1 |-> 0],
      tradeSession        |-> [i \in 1 .. 1 |-> 0] ]

(* Add Order Message at zero, then each field in turn at the values it is checked at *)
CheckedAddOrderMessage ==
    { ZeroAddOrderMessage }
        \cup { [ZeroAddOrderMessage EXCEPT !.sourceTimeNs = one] : one \in Sample(4) }
        \cup { [ZeroAddOrderMessage EXCEPT !.symbolIndex = one] : one \in Sample(4) }
        \cup { [ZeroAddOrderMessage EXCEPT !.symbolSeqNum = one] : one \in Sample(4) }
        \cup { [ZeroAddOrderMessage EXCEPT !.orderId = one] : one \in Sample(4) }
        \cup { [ZeroAddOrderMessage EXCEPT !.price = one] : one \in Sample(4) }
        \cup { [ZeroAddOrderMessage EXCEPT !.volume = one] : one \in Sample(4) }
        \cup { [ZeroAddOrderMessage EXCEPT !.side = one] : one \in Sample(1) }
        \cup { [ZeroAddOrderMessage EXCEPT !.orderIdgtcIndicator = one] : one \in Sample(1) }
        \cup { [ZeroAddOrderMessage EXCEPT !.tradeSession = one] : one \in Sample(1) }

(***************************************************************************)
(* Attributed Add Order Message: 32 bytes                                  *)
(***************************************************************************)

AttributedAddOrderMessage ==
    [ sourceTimeNs        : Sample(4),
      symbolIndex         : Sample(4),
      symbolSeqNum        : Sample(4),
      orderId             : Sample(4),
      price               : Sample(4),
      volume              : Sample(4),
      side                : Sample(1),
      orderIdgtcIndicator : Sample(1),
      tradeSession        : Sample(1),
      firmId              : Sample(5) ]

EncodeAttributedAddOrderMessage(message) ==
    message.sourceTimeNs
        \o message.symbolIndex
        \o message.symbolSeqNum
        \o message.orderId
        \o message.price
        \o message.volume
        \o message.side
        \o message.orderIdgtcIndicator
        \o message.tradeSession
        \o message.firmId

DecodeAttributedAddOrderMessage(bytes) ==
    LET sourceTimeNs == ReadBytes(bytes, 4) IN IF ~sourceTimeNs.ok THEN Fail ELSE
    LET symbolIndex == ReadBytes(sourceTimeNs.rest, 4) IN IF ~symbolIndex.ok THEN Fail ELSE
    LET symbolSeqNum == ReadBytes(symbolIndex.rest, 4) IN IF ~symbolSeqNum.ok THEN Fail ELSE
    LET orderId == ReadBytes(symbolSeqNum.rest, 4) IN IF ~orderId.ok THEN Fail ELSE
    LET price == ReadBytes(orderId.rest, 4) IN IF ~price.ok THEN Fail ELSE
    LET volume == ReadBytes(price.rest, 4) IN IF ~volume.ok THEN Fail ELSE
    LET side == ReadBytes(volume.rest, 1) IN IF ~side.ok THEN Fail ELSE
    LET orderIdgtcIndicator == ReadBytes(side.rest, 1) IN IF ~orderIdgtcIndicator.ok THEN Fail ELSE
    LET tradeSession == ReadBytes(orderIdgtcIndicator.rest, 1) IN IF ~tradeSession.ok THEN Fail ELSE
    LET firmId == ReadBytes(tradeSession.rest, 5) IN IF ~firmId.ok THEN Fail ELSE
    Ok([ sourceTimeNs        |-> sourceTimeNs.value,
         symbolIndex         |-> symbolIndex.value,
         symbolSeqNum        |-> symbolSeqNum.value,
         orderId             |-> orderId.value,
         price               |-> price.value,
         volume              |-> volume.value,
         side                |-> side.value,
         orderIdgtcIndicator |-> orderIdgtcIndicator.value,
         tradeSession        |-> tradeSession.value,
         firmId              |-> firmId.value ], firmId.rest)

ZeroAttributedAddOrderMessage ==
    [ sourceTimeNs        |-> [i \in 1 .. 4 |-> 0],
      symbolIndex         |-> [i \in 1 .. 4 |-> 0],
      symbolSeqNum        |-> [i \in 1 .. 4 |-> 0],
      orderId             |-> [i \in 1 .. 4 |-> 0],
      price               |-> [i \in 1 .. 4 |-> 0],
      volume              |-> [i \in 1 .. 4 |-> 0],
      side                |-> [i \in 1 .. 1 |-> 0],
      orderIdgtcIndicator |-> [i \in 1 .. 1 |-> 0],
      tradeSession        |-> [i \in 1 .. 1 |-> 0],
      firmId              |-> [i \in 1 .. 5 |-> 0] ]

(* Attributed Add Order Message at zero, then each field in turn at the values it is checked at *)
CheckedAttributedAddOrderMessage ==
    { ZeroAttributedAddOrderMessage }
        \cup { [ZeroAttributedAddOrderMessage EXCEPT !.sourceTimeNs = one] : one \in Sample(4) }
        \cup { [ZeroAttributedAddOrderMessage EXCEPT !.symbolIndex = one] : one \in Sample(4) }
        \cup { [ZeroAttributedAddOrderMessage EXCEPT !.symbolSeqNum = one] : one \in Sample(4) }
        \cup { [ZeroAttributedAddOrderMessage EXCEPT !.orderId = one] : one \in Sample(4) }
        \cup { [ZeroAttributedAddOrderMessage EXCEPT !.price = one] : one \in Sample(4) }
        \cup { [ZeroAttributedAddOrderMessage EXCEPT !.volume = one] : one \in Sample(4) }
        \cup { [ZeroAttributedAddOrderMessage EXCEPT !.side = one] : one \in Sample(1) }
        \cup { [ZeroAttributedAddOrderMessage EXCEPT !.orderIdgtcIndicator = one] : one \in Sample(1) }
        \cup { [ZeroAttributedAddOrderMessage EXCEPT !.tradeSession = one] : one \in Sample(1) }
        \cup { [ZeroAttributedAddOrderMessage EXCEPT !.firmId = one] : one \in Sample(5) }

(***************************************************************************)
(* Modify Order Message: 27 bytes                                          *)
(***************************************************************************)

ModifyOrderMessage ==
    [ sourceTimeNs        : Sample(4),
      symbolIndex         : Sample(4),
      symbolSeqNum        : Sample(4),
      orderId             : Sample(4),
      price               : Sample(4),
      volume              : Sample(4),
      side                : Sample(1),
      orderIdgtcIndicator : Sample(1),
      reasonCode          : Sample(1) ]

EncodeModifyOrderMessage(message) ==
    message.sourceTimeNs
        \o message.symbolIndex
        \o message.symbolSeqNum
        \o message.orderId
        \o message.price
        \o message.volume
        \o message.side
        \o message.orderIdgtcIndicator
        \o message.reasonCode

DecodeModifyOrderMessage(bytes) ==
    LET sourceTimeNs == ReadBytes(bytes, 4) IN IF ~sourceTimeNs.ok THEN Fail ELSE
    LET symbolIndex == ReadBytes(sourceTimeNs.rest, 4) IN IF ~symbolIndex.ok THEN Fail ELSE
    LET symbolSeqNum == ReadBytes(symbolIndex.rest, 4) IN IF ~symbolSeqNum.ok THEN Fail ELSE
    LET orderId == ReadBytes(symbolSeqNum.rest, 4) IN IF ~orderId.ok THEN Fail ELSE
    LET price == ReadBytes(orderId.rest, 4) IN IF ~price.ok THEN Fail ELSE
    LET volume == ReadBytes(price.rest, 4) IN IF ~volume.ok THEN Fail ELSE
    LET side == ReadBytes(volume.rest, 1) IN IF ~side.ok THEN Fail ELSE
    LET orderIdgtcIndicator == ReadBytes(side.rest, 1) IN IF ~orderIdgtcIndicator.ok THEN Fail ELSE
    LET reasonCode == ReadBytes(orderIdgtcIndicator.rest, 1) IN IF ~reasonCode.ok THEN Fail ELSE
    Ok([ sourceTimeNs        |-> sourceTimeNs.value,
         symbolIndex         |-> symbolIndex.value,
         symbolSeqNum        |-> symbolSeqNum.value,
         orderId             |-> orderId.value,
         price               |-> price.value,
         volume              |-> volume.value,
         side                |-> side.value,
         orderIdgtcIndicator |-> orderIdgtcIndicator.value,
         reasonCode          |-> reasonCode.value ], reasonCode.rest)

ZeroModifyOrderMessage ==
    [ sourceTimeNs        |-> [i \in 1 .. 4 |-> 0],
      symbolIndex         |-> [i \in 1 .. 4 |-> 0],
      symbolSeqNum        |-> [i \in 1 .. 4 |-> 0],
      orderId             |-> [i \in 1 .. 4 |-> 0],
      price               |-> [i \in 1 .. 4 |-> 0],
      volume              |-> [i \in 1 .. 4 |-> 0],
      side                |-> [i \in 1 .. 1 |-> 0],
      orderIdgtcIndicator |-> [i \in 1 .. 1 |-> 0],
      reasonCode          |-> [i \in 1 .. 1 |-> 0] ]

(* Modify Order Message at zero, then each field in turn at the values it is checked at *)
CheckedModifyOrderMessage ==
    { ZeroModifyOrderMessage }
        \cup { [ZeroModifyOrderMessage EXCEPT !.sourceTimeNs = one] : one \in Sample(4) }
        \cup { [ZeroModifyOrderMessage EXCEPT !.symbolIndex = one] : one \in Sample(4) }
        \cup { [ZeroModifyOrderMessage EXCEPT !.symbolSeqNum = one] : one \in Sample(4) }
        \cup { [ZeroModifyOrderMessage EXCEPT !.orderId = one] : one \in Sample(4) }
        \cup { [ZeroModifyOrderMessage EXCEPT !.price = one] : one \in Sample(4) }
        \cup { [ZeroModifyOrderMessage EXCEPT !.volume = one] : one \in Sample(4) }
        \cup { [ZeroModifyOrderMessage EXCEPT !.side = one] : one \in Sample(1) }
        \cup { [ZeroModifyOrderMessage EXCEPT !.orderIdgtcIndicator = one] : one \in Sample(1) }
        \cup { [ZeroModifyOrderMessage EXCEPT !.reasonCode = one] : one \in Sample(1) }

(***************************************************************************)
(* Delete Order Message: 19 bytes                                          *)
(***************************************************************************)

DeleteOrderMessage ==
    [ sourceTimeNs        : Sample(4),
      symbolIndex         : Sample(4),
      symbolSeqNum        : Sample(4),
      orderId             : Sample(4),
      side                : Sample(1),
      orderIdgtcIndicator : Sample(1),
      reasonCode          : Sample(1) ]

EncodeDeleteOrderMessage(message) ==
    message.sourceTimeNs
        \o message.symbolIndex
        \o message.symbolSeqNum
        \o message.orderId
        \o message.side
        \o message.orderIdgtcIndicator
        \o message.reasonCode

DecodeDeleteOrderMessage(bytes) ==
    LET sourceTimeNs == ReadBytes(bytes, 4) IN IF ~sourceTimeNs.ok THEN Fail ELSE
    LET symbolIndex == ReadBytes(sourceTimeNs.rest, 4) IN IF ~symbolIndex.ok THEN Fail ELSE
    LET symbolSeqNum == ReadBytes(symbolIndex.rest, 4) IN IF ~symbolSeqNum.ok THEN Fail ELSE
    LET orderId == ReadBytes(symbolSeqNum.rest, 4) IN IF ~orderId.ok THEN Fail ELSE
    LET side == ReadBytes(orderId.rest, 1) IN IF ~side.ok THEN Fail ELSE
    LET orderIdgtcIndicator == ReadBytes(side.rest, 1) IN IF ~orderIdgtcIndicator.ok THEN Fail ELSE
    LET reasonCode == ReadBytes(orderIdgtcIndicator.rest, 1) IN IF ~reasonCode.ok THEN Fail ELSE
    Ok([ sourceTimeNs        |-> sourceTimeNs.value,
         symbolIndex         |-> symbolIndex.value,
         symbolSeqNum        |-> symbolSeqNum.value,
         orderId             |-> orderId.value,
         side                |-> side.value,
         orderIdgtcIndicator |-> orderIdgtcIndicator.value,
         reasonCode          |-> reasonCode.value ], reasonCode.rest)

ZeroDeleteOrderMessage ==
    [ sourceTimeNs        |-> [i \in 1 .. 4 |-> 0],
      symbolIndex         |-> [i \in 1 .. 4 |-> 0],
      symbolSeqNum        |-> [i \in 1 .. 4 |-> 0],
      orderId             |-> [i \in 1 .. 4 |-> 0],
      side                |-> [i \in 1 .. 1 |-> 0],
      orderIdgtcIndicator |-> [i \in 1 .. 1 |-> 0],
      reasonCode          |-> [i \in 1 .. 1 |-> 0] ]

(* Delete Order Message at zero, then each field in turn at the values it is checked at *)
CheckedDeleteOrderMessage ==
    { ZeroDeleteOrderMessage }
        \cup { [ZeroDeleteOrderMessage EXCEPT !.sourceTimeNs = one] : one \in Sample(4) }
        \cup { [ZeroDeleteOrderMessage EXCEPT !.symbolIndex = one] : one \in Sample(4) }
        \cup { [ZeroDeleteOrderMessage EXCEPT !.symbolSeqNum = one] : one \in Sample(4) }
        \cup { [ZeroDeleteOrderMessage EXCEPT !.orderId = one] : one \in Sample(4) }
        \cup { [ZeroDeleteOrderMessage EXCEPT !.side = one] : one \in Sample(1) }
        \cup { [ZeroDeleteOrderMessage EXCEPT !.orderIdgtcIndicator = one] : one \in Sample(1) }
        \cup { [ZeroDeleteOrderMessage EXCEPT !.reasonCode = one] : one \in Sample(1) }

(***************************************************************************)
(* Execution Message: 30 bytes                                             *)
(***************************************************************************)

ExecutionMessage ==
    [ sourceTimeNs        : Sample(4),
      symbolIndex         : Sample(4),
      symbolSeqNum        : Sample(4),
      orderId             : Sample(4),
      price               : Sample(4),
      volume              : Sample(4),
      orderIdgtcIndicator : Sample(1),
      reasonCode          : Sample(1),
      tradeId             : Sample(4) ]

EncodeExecutionMessage(message) ==
    message.sourceTimeNs
        \o message.symbolIndex
        \o message.symbolSeqNum
        \o message.orderId
        \o message.price
        \o message.volume
        \o message.orderIdgtcIndicator
        \o message.reasonCode
        \o message.tradeId

DecodeExecutionMessage(bytes) ==
    LET sourceTimeNs == ReadBytes(bytes, 4) IN IF ~sourceTimeNs.ok THEN Fail ELSE
    LET symbolIndex == ReadBytes(sourceTimeNs.rest, 4) IN IF ~symbolIndex.ok THEN Fail ELSE
    LET symbolSeqNum == ReadBytes(symbolIndex.rest, 4) IN IF ~symbolSeqNum.ok THEN Fail ELSE
    LET orderId == ReadBytes(symbolSeqNum.rest, 4) IN IF ~orderId.ok THEN Fail ELSE
    LET price == ReadBytes(orderId.rest, 4) IN IF ~price.ok THEN Fail ELSE
    LET volume == ReadBytes(price.rest, 4) IN IF ~volume.ok THEN Fail ELSE
    LET orderIdgtcIndicator == ReadBytes(volume.rest, 1) IN IF ~orderIdgtcIndicator.ok THEN Fail ELSE
    LET reasonCode == ReadBytes(orderIdgtcIndicator.rest, 1) IN IF ~reasonCode.ok THEN Fail ELSE
    LET tradeId == ReadBytes(reasonCode.rest, 4) IN IF ~tradeId.ok THEN Fail ELSE
    Ok([ sourceTimeNs        |-> sourceTimeNs.value,
         symbolIndex         |-> symbolIndex.value,
         symbolSeqNum        |-> symbolSeqNum.value,
         orderId             |-> orderId.value,
         price               |-> price.value,
         volume              |-> volume.value,
         orderIdgtcIndicator |-> orderIdgtcIndicator.value,
         reasonCode          |-> reasonCode.value,
         tradeId             |-> tradeId.value ], tradeId.rest)

ZeroExecutionMessage ==
    [ sourceTimeNs        |-> [i \in 1 .. 4 |-> 0],
      symbolIndex         |-> [i \in 1 .. 4 |-> 0],
      symbolSeqNum        |-> [i \in 1 .. 4 |-> 0],
      orderId             |-> [i \in 1 .. 4 |-> 0],
      price               |-> [i \in 1 .. 4 |-> 0],
      volume              |-> [i \in 1 .. 4 |-> 0],
      orderIdgtcIndicator |-> [i \in 1 .. 1 |-> 0],
      reasonCode          |-> [i \in 1 .. 1 |-> 0],
      tradeId             |-> [i \in 1 .. 4 |-> 0] ]

(* Execution Message at zero, then each field in turn at the values it is checked at *)
CheckedExecutionMessage ==
    { ZeroExecutionMessage }
        \cup { [ZeroExecutionMessage EXCEPT !.sourceTimeNs = one] : one \in Sample(4) }
        \cup { [ZeroExecutionMessage EXCEPT !.symbolIndex = one] : one \in Sample(4) }
        \cup { [ZeroExecutionMessage EXCEPT !.symbolSeqNum = one] : one \in Sample(4) }
        \cup { [ZeroExecutionMessage EXCEPT !.orderId = one] : one \in Sample(4) }
        \cup { [ZeroExecutionMessage EXCEPT !.price = one] : one \in Sample(4) }
        \cup { [ZeroExecutionMessage EXCEPT !.volume = one] : one \in Sample(4) }
        \cup { [ZeroExecutionMessage EXCEPT !.orderIdgtcIndicator = one] : one \in Sample(1) }
        \cup { [ZeroExecutionMessage EXCEPT !.reasonCode = one] : one \in Sample(1) }
        \cup { [ZeroExecutionMessage EXCEPT !.tradeId = one] : one \in Sample(4) }

(***************************************************************************)
(* Add Order Refresh Message: 31 bytes                                     *)
(***************************************************************************)

AddOrderRefreshMessage ==
    [ sourceTime          : Sample(4),
      sourceTimeNs        : Sample(4),
      symbolIndex         : Sample(4),
      symbolSeqNum        : Sample(4),
      orderId             : Sample(4),
      price               : Sample(4),
      volume              : Sample(4),
      side                : Sample(1),
      orderIdgtcIndicator : Sample(1),
      tradeSession        : Sample(1) ]

EncodeAddOrderRefreshMessage(message) ==
    message.sourceTime
        \o message.sourceTimeNs
        \o message.symbolIndex
        \o message.symbolSeqNum
        \o message.orderId
        \o message.price
        \o message.volume
        \o message.side
        \o message.orderIdgtcIndicator
        \o message.tradeSession

DecodeAddOrderRefreshMessage(bytes) ==
    LET sourceTime == ReadBytes(bytes, 4) IN IF ~sourceTime.ok THEN Fail ELSE
    LET sourceTimeNs == ReadBytes(sourceTime.rest, 4) IN IF ~sourceTimeNs.ok THEN Fail ELSE
    LET symbolIndex == ReadBytes(sourceTimeNs.rest, 4) IN IF ~symbolIndex.ok THEN Fail ELSE
    LET symbolSeqNum == ReadBytes(symbolIndex.rest, 4) IN IF ~symbolSeqNum.ok THEN Fail ELSE
    LET orderId == ReadBytes(symbolSeqNum.rest, 4) IN IF ~orderId.ok THEN Fail ELSE
    LET price == ReadBytes(orderId.rest, 4) IN IF ~price.ok THEN Fail ELSE
    LET volume == ReadBytes(price.rest, 4) IN IF ~volume.ok THEN Fail ELSE
    LET side == ReadBytes(volume.rest, 1) IN IF ~side.ok THEN Fail ELSE
    LET orderIdgtcIndicator == ReadBytes(side.rest, 1) IN IF ~orderIdgtcIndicator.ok THEN Fail ELSE
    LET tradeSession == ReadBytes(orderIdgtcIndicator.rest, 1) IN IF ~tradeSession.ok THEN Fail ELSE
    Ok([ sourceTime          |-> sourceTime.value,
         sourceTimeNs        |-> sourceTimeNs.value,
         symbolIndex         |-> symbolIndex.value,
         symbolSeqNum        |-> symbolSeqNum.value,
         orderId             |-> orderId.value,
         price               |-> price.value,
         volume              |-> volume.value,
         side                |-> side.value,
         orderIdgtcIndicator |-> orderIdgtcIndicator.value,
         tradeSession        |-> tradeSession.value ], tradeSession.rest)

ZeroAddOrderRefreshMessage ==
    [ sourceTime          |-> [i \in 1 .. 4 |-> 0],
      sourceTimeNs        |-> [i \in 1 .. 4 |-> 0],
      symbolIndex         |-> [i \in 1 .. 4 |-> 0],
      symbolSeqNum        |-> [i \in 1 .. 4 |-> 0],
      orderId             |-> [i \in 1 .. 4 |-> 0],
      price               |-> [i \in 1 .. 4 |-> 0],
      volume              |-> [i \in 1 .. 4 |-> 0],
      side                |-> [i \in 1 .. 1 |-> 0],
      orderIdgtcIndicator |-> [i \in 1 .. 1 |-> 0],
      tradeSession        |-> [i \in 1 .. 1 |-> 0] ]

(* Add Order Refresh Message at zero, then each field in turn at the values it is checked at *)
CheckedAddOrderRefreshMessage ==
    { ZeroAddOrderRefreshMessage }
        \cup { [ZeroAddOrderRefreshMessage EXCEPT !.sourceTime = one] : one \in Sample(4) }
        \cup { [ZeroAddOrderRefreshMessage EXCEPT !.sourceTimeNs = one] : one \in Sample(4) }
        \cup { [ZeroAddOrderRefreshMessage EXCEPT !.symbolIndex = one] : one \in Sample(4) }
        \cup { [ZeroAddOrderRefreshMessage EXCEPT !.symbolSeqNum = one] : one \in Sample(4) }
        \cup { [ZeroAddOrderRefreshMessage EXCEPT !.orderId = one] : one \in Sample(4) }
        \cup { [ZeroAddOrderRefreshMessage EXCEPT !.price = one] : one \in Sample(4) }
        \cup { [ZeroAddOrderRefreshMessage EXCEPT !.volume = one] : one \in Sample(4) }
        \cup { [ZeroAddOrderRefreshMessage EXCEPT !.side = one] : one \in Sample(1) }
        \cup { [ZeroAddOrderRefreshMessage EXCEPT !.orderIdgtcIndicator = one] : one \in Sample(1) }
        \cup { [ZeroAddOrderRefreshMessage EXCEPT !.tradeSession = one] : one \in Sample(1) }

(***************************************************************************)
(* Attributed Add Order Refresh Message: 36 bytes                          *)
(***************************************************************************)

AttributedAddOrderRefreshMessage ==
    [ sourceTime          : Sample(4),
      sourceTimeNs        : Sample(4),
      symbolIndex         : Sample(4),
      symbolSeqNum        : Sample(4),
      orderId             : Sample(4),
      price               : Sample(4),
      volume              : Sample(4),
      side                : Sample(1),
      orderIdgtcIndicator : Sample(1),
      tradeSession        : Sample(1),
      firmId              : Sample(5) ]

EncodeAttributedAddOrderRefreshMessage(message) ==
    message.sourceTime
        \o message.sourceTimeNs
        \o message.symbolIndex
        \o message.symbolSeqNum
        \o message.orderId
        \o message.price
        \o message.volume
        \o message.side
        \o message.orderIdgtcIndicator
        \o message.tradeSession
        \o message.firmId

DecodeAttributedAddOrderRefreshMessage(bytes) ==
    LET sourceTime == ReadBytes(bytes, 4) IN IF ~sourceTime.ok THEN Fail ELSE
    LET sourceTimeNs == ReadBytes(sourceTime.rest, 4) IN IF ~sourceTimeNs.ok THEN Fail ELSE
    LET symbolIndex == ReadBytes(sourceTimeNs.rest, 4) IN IF ~symbolIndex.ok THEN Fail ELSE
    LET symbolSeqNum == ReadBytes(symbolIndex.rest, 4) IN IF ~symbolSeqNum.ok THEN Fail ELSE
    LET orderId == ReadBytes(symbolSeqNum.rest, 4) IN IF ~orderId.ok THEN Fail ELSE
    LET price == ReadBytes(orderId.rest, 4) IN IF ~price.ok THEN Fail ELSE
    LET volume == ReadBytes(price.rest, 4) IN IF ~volume.ok THEN Fail ELSE
    LET side == ReadBytes(volume.rest, 1) IN IF ~side.ok THEN Fail ELSE
    LET orderIdgtcIndicator == ReadBytes(side.rest, 1) IN IF ~orderIdgtcIndicator.ok THEN Fail ELSE
    LET tradeSession == ReadBytes(orderIdgtcIndicator.rest, 1) IN IF ~tradeSession.ok THEN Fail ELSE
    LET firmId == ReadBytes(tradeSession.rest, 5) IN IF ~firmId.ok THEN Fail ELSE
    Ok([ sourceTime          |-> sourceTime.value,
         sourceTimeNs        |-> sourceTimeNs.value,
         symbolIndex         |-> symbolIndex.value,
         symbolSeqNum        |-> symbolSeqNum.value,
         orderId             |-> orderId.value,
         price               |-> price.value,
         volume              |-> volume.value,
         side                |-> side.value,
         orderIdgtcIndicator |-> orderIdgtcIndicator.value,
         tradeSession        |-> tradeSession.value,
         firmId              |-> firmId.value ], firmId.rest)

ZeroAttributedAddOrderRefreshMessage ==
    [ sourceTime          |-> [i \in 1 .. 4 |-> 0],
      sourceTimeNs        |-> [i \in 1 .. 4 |-> 0],
      symbolIndex         |-> [i \in 1 .. 4 |-> 0],
      symbolSeqNum        |-> [i \in 1 .. 4 |-> 0],
      orderId             |-> [i \in 1 .. 4 |-> 0],
      price               |-> [i \in 1 .. 4 |-> 0],
      volume              |-> [i \in 1 .. 4 |-> 0],
      side                |-> [i \in 1 .. 1 |-> 0],
      orderIdgtcIndicator |-> [i \in 1 .. 1 |-> 0],
      tradeSession        |-> [i \in 1 .. 1 |-> 0],
      firmId              |-> [i \in 1 .. 5 |-> 0] ]

(* Attributed Add Order Refresh Message at zero, then each field in turn at the values it is checked at *)
CheckedAttributedAddOrderRefreshMessage ==
    { ZeroAttributedAddOrderRefreshMessage }
        \cup { [ZeroAttributedAddOrderRefreshMessage EXCEPT !.sourceTime = one] : one \in Sample(4) }
        \cup { [ZeroAttributedAddOrderRefreshMessage EXCEPT !.sourceTimeNs = one] : one \in Sample(4) }
        \cup { [ZeroAttributedAddOrderRefreshMessage EXCEPT !.symbolIndex = one] : one \in Sample(4) }
        \cup { [ZeroAttributedAddOrderRefreshMessage EXCEPT !.symbolSeqNum = one] : one \in Sample(4) }
        \cup { [ZeroAttributedAddOrderRefreshMessage EXCEPT !.orderId = one] : one \in Sample(4) }
        \cup { [ZeroAttributedAddOrderRefreshMessage EXCEPT !.price = one] : one \in Sample(4) }
        \cup { [ZeroAttributedAddOrderRefreshMessage EXCEPT !.volume = one] : one \in Sample(4) }
        \cup { [ZeroAttributedAddOrderRefreshMessage EXCEPT !.side = one] : one \in Sample(1) }
        \cup { [ZeroAttributedAddOrderRefreshMessage EXCEPT !.orderIdgtcIndicator = one] : one \in Sample(1) }
        \cup { [ZeroAttributedAddOrderRefreshMessage EXCEPT !.tradeSession = one] : one \in Sample(1) }
        \cup { [ZeroAttributedAddOrderRefreshMessage EXCEPT !.firmId = one] : one \in Sample(5) }

(***************************************************************************)
(* Imbalance Message: 48 bytes                                             *)
(***************************************************************************)

ImbalanceMessage ==
    [ sourceTime                  : Sample(4),
      sourceTimeNs                : Sample(4),
      symbolIndex                 : Sample(4),
      symbolSeqNum                : Sample(4),
      referencePrice              : Sample(4),
      pairedQty                   : Sample(4),
      totalImbalanceQty           : Sample(4),
      marketImbalanceQty          : Sample(4),
      auctionTime                 : Sample(2),
      auctionType                 : Sample(1),
      imbalanceSide               : Sample(1),
      continuousBookClearingPrice : Sample(4),
      closingOnlyClearingPrice    : Sample(4),
      ssrFilingPrice              : Sample(4) ]

EncodeImbalanceMessage(message) ==
    message.sourceTime
        \o message.sourceTimeNs
        \o message.symbolIndex
        \o message.symbolSeqNum
        \o message.referencePrice
        \o message.pairedQty
        \o message.totalImbalanceQty
        \o message.marketImbalanceQty
        \o message.auctionTime
        \o message.auctionType
        \o message.imbalanceSide
        \o message.continuousBookClearingPrice
        \o message.closingOnlyClearingPrice
        \o message.ssrFilingPrice

DecodeImbalanceMessage(bytes) ==
    LET sourceTime == ReadBytes(bytes, 4) IN IF ~sourceTime.ok THEN Fail ELSE
    LET sourceTimeNs == ReadBytes(sourceTime.rest, 4) IN IF ~sourceTimeNs.ok THEN Fail ELSE
    LET symbolIndex == ReadBytes(sourceTimeNs.rest, 4) IN IF ~symbolIndex.ok THEN Fail ELSE
    LET symbolSeqNum == ReadBytes(symbolIndex.rest, 4) IN IF ~symbolSeqNum.ok THEN Fail ELSE
    LET referencePrice == ReadBytes(symbolSeqNum.rest, 4) IN IF ~referencePrice.ok THEN Fail ELSE
    LET pairedQty == ReadBytes(referencePrice.rest, 4) IN IF ~pairedQty.ok THEN Fail ELSE
    LET totalImbalanceQty == ReadBytes(pairedQty.rest, 4) IN IF ~totalImbalanceQty.ok THEN Fail ELSE
    LET marketImbalanceQty == ReadBytes(totalImbalanceQty.rest, 4) IN IF ~marketImbalanceQty.ok THEN Fail ELSE
    LET auctionTime == ReadBytes(marketImbalanceQty.rest, 2) IN IF ~auctionTime.ok THEN Fail ELSE
    LET auctionType == ReadBytes(auctionTime.rest, 1) IN IF ~auctionType.ok THEN Fail ELSE
    LET imbalanceSide == ReadBytes(auctionType.rest, 1) IN IF ~imbalanceSide.ok THEN Fail ELSE
    LET continuousBookClearingPrice == ReadBytes(imbalanceSide.rest, 4) IN IF ~continuousBookClearingPrice.ok THEN Fail ELSE
    LET closingOnlyClearingPrice == ReadBytes(continuousBookClearingPrice.rest, 4) IN IF ~closingOnlyClearingPrice.ok THEN Fail ELSE
    LET ssrFilingPrice == ReadBytes(closingOnlyClearingPrice.rest, 4) IN IF ~ssrFilingPrice.ok THEN Fail ELSE
    Ok([ sourceTime                  |-> sourceTime.value,
         sourceTimeNs                |-> sourceTimeNs.value,
         symbolIndex                 |-> symbolIndex.value,
         symbolSeqNum                |-> symbolSeqNum.value,
         referencePrice              |-> referencePrice.value,
         pairedQty                   |-> pairedQty.value,
         totalImbalanceQty           |-> totalImbalanceQty.value,
         marketImbalanceQty          |-> marketImbalanceQty.value,
         auctionTime                 |-> auctionTime.value,
         auctionType                 |-> auctionType.value,
         imbalanceSide               |-> imbalanceSide.value,
         continuousBookClearingPrice |-> continuousBookClearingPrice.value,
         closingOnlyClearingPrice    |-> closingOnlyClearingPrice.value,
         ssrFilingPrice              |-> ssrFilingPrice.value ], ssrFilingPrice.rest)

ZeroImbalanceMessage ==
    [ sourceTime                  |-> [i \in 1 .. 4 |-> 0],
      sourceTimeNs                |-> [i \in 1 .. 4 |-> 0],
      symbolIndex                 |-> [i \in 1 .. 4 |-> 0],
      symbolSeqNum                |-> [i \in 1 .. 4 |-> 0],
      referencePrice              |-> [i \in 1 .. 4 |-> 0],
      pairedQty                   |-> [i \in 1 .. 4 |-> 0],
      totalImbalanceQty           |-> [i \in 1 .. 4 |-> 0],
      marketImbalanceQty          |-> [i \in 1 .. 4 |-> 0],
      auctionTime                 |-> [i \in 1 .. 2 |-> 0],
      auctionType                 |-> [i \in 1 .. 1 |-> 0],
      imbalanceSide               |-> [i \in 1 .. 1 |-> 0],
      continuousBookClearingPrice |-> [i \in 1 .. 4 |-> 0],
      closingOnlyClearingPrice    |-> [i \in 1 .. 4 |-> 0],
      ssrFilingPrice              |-> [i \in 1 .. 4 |-> 0] ]

(* Imbalance Message at zero, then each field in turn at the values it is checked at *)
CheckedImbalanceMessage ==
    { ZeroImbalanceMessage }
        \cup { [ZeroImbalanceMessage EXCEPT !.sourceTime = one] : one \in Sample(4) }
        \cup { [ZeroImbalanceMessage EXCEPT !.sourceTimeNs = one] : one \in Sample(4) }
        \cup { [ZeroImbalanceMessage EXCEPT !.symbolIndex = one] : one \in Sample(4) }
        \cup { [ZeroImbalanceMessage EXCEPT !.symbolSeqNum = one] : one \in Sample(4) }
        \cup { [ZeroImbalanceMessage EXCEPT !.referencePrice = one] : one \in Sample(4) }
        \cup { [ZeroImbalanceMessage EXCEPT !.pairedQty = one] : one \in Sample(4) }
        \cup { [ZeroImbalanceMessage EXCEPT !.totalImbalanceQty = one] : one \in Sample(4) }
        \cup { [ZeroImbalanceMessage EXCEPT !.marketImbalanceQty = one] : one \in Sample(4) }
        \cup { [ZeroImbalanceMessage EXCEPT !.auctionTime = one] : one \in Sample(2) }
        \cup { [ZeroImbalanceMessage EXCEPT !.auctionType = one] : one \in Sample(1) }
        \cup { [ZeroImbalanceMessage EXCEPT !.imbalanceSide = one] : one \in Sample(1) }
        \cup { [ZeroImbalanceMessage EXCEPT !.continuousBookClearingPrice = one] : one \in Sample(4) }
        \cup { [ZeroImbalanceMessage EXCEPT !.closingOnlyClearingPrice = one] : one \in Sample(4) }
        \cup { [ZeroImbalanceMessage EXCEPT !.ssrFilingPrice = one] : one \in Sample(4) }

(***************************************************************************)
(* Payload, selected by Message Type                                       *)
(***************************************************************************)

SequenceNumberResetMessageCode == 1  \* 0x01
SourceTimeReferenceMessageCode == 2  \* 0x02
HeartbeatResponseMessageCode == 12  \* 0x0c
RetransmissionRequestMessageCode == 10  \* 0x0a
RefreshRequestMessageCode == 15  \* 0x0f
RequestResponseMessageCode == 11  \* 0x0b
SymbolIndexMappingRequestMessageCode == 13  \* 0x0d
SymbolIndexMappingMessageCode == 3  \* 0x03
VendorMappingMessageCode == 4  \* 0x04
MessageUnavailableMessageCode == 31  \* 0x1f
SymbolClearMessageCode == 32  \* 0x20
TradingSessionChangeMessageCode == 33  \* 0x21
SecurityStatusMessageCode == 34  \* 0x22
RefreshHeaderMessageCode == 35  \* 0x23
AddOrderMessageCode == 100  \* 0x64
AttributedAddOrderMessageCode == 107  \* 0x6b
ModifyOrderMessageCode == 101  \* 0x65
DeleteOrderMessageCode == 102  \* 0x66
ExecutionMessageCode == 103  \* 0x67
AddOrderRefreshMessageCode == 106  \* 0x6a
AttributedAddOrderRefreshMessageCode == 108  \* 0x6c
ImbalanceMessageCode == 105  \* 0x69

Payload ==
    [ tag : {SequenceNumberResetMessageCode}, body : SequenceNumberResetMessage ]
        \cup [ tag : {SourceTimeReferenceMessageCode}, body : SourceTimeReferenceMessage ]
        \cup [ tag : {HeartbeatResponseMessageCode}, body : HeartbeatResponseMessage ]
        \cup [ tag : {RetransmissionRequestMessageCode}, body : RetransmissionRequestMessage ]
        \cup [ tag : {RefreshRequestMessageCode}, body : RefreshRequestMessage ]
        \cup [ tag : {RequestResponseMessageCode}, body : RequestResponseMessage ]
        \cup [ tag : {SymbolIndexMappingRequestMessageCode}, body : SymbolIndexMappingRequestMessage ]
        \cup [ tag : {SymbolIndexMappingMessageCode}, body : SymbolIndexMappingMessage ]
        \cup [ tag : {VendorMappingMessageCode}, body : VendorMappingMessage ]
        \cup [ tag : {MessageUnavailableMessageCode}, body : MessageUnavailableMessage ]
        \cup [ tag : {SymbolClearMessageCode}, body : SymbolClearMessage ]
        \cup [ tag : {TradingSessionChangeMessageCode}, body : TradingSessionChangeMessage ]
        \cup [ tag : {SecurityStatusMessageCode}, body : SecurityStatusMessage ]
        \cup [ tag : {RefreshHeaderMessageCode}, body : RefreshHeaderMessage ]
        \cup [ tag : {AddOrderMessageCode}, body : AddOrderMessage ]
        \cup [ tag : {AttributedAddOrderMessageCode}, body : AttributedAddOrderMessage ]
        \cup [ tag : {ModifyOrderMessageCode}, body : ModifyOrderMessage ]
        \cup [ tag : {DeleteOrderMessageCode}, body : DeleteOrderMessage ]
        \cup [ tag : {ExecutionMessageCode}, body : ExecutionMessage ]
        \cup [ tag : {AddOrderRefreshMessageCode}, body : AddOrderRefreshMessage ]
        \cup [ tag : {AttributedAddOrderRefreshMessageCode}, body : AttributedAddOrderRefreshMessage ]
        \cup [ tag : {ImbalanceMessageCode}, body : ImbalanceMessage ]

EncodePayload(message) ==
    CASE message.tag = SequenceNumberResetMessageCode -> EncodeSequenceNumberResetMessage(message.body)
      [] message.tag = SourceTimeReferenceMessageCode -> EncodeSourceTimeReferenceMessage(message.body)
      [] message.tag = HeartbeatResponseMessageCode -> EncodeHeartbeatResponseMessage(message.body)
      [] message.tag = RetransmissionRequestMessageCode -> EncodeRetransmissionRequestMessage(message.body)
      [] message.tag = RefreshRequestMessageCode -> EncodeRefreshRequestMessage(message.body)
      [] message.tag = RequestResponseMessageCode -> EncodeRequestResponseMessage(message.body)
      [] message.tag = SymbolIndexMappingRequestMessageCode -> EncodeSymbolIndexMappingRequestMessage(message.body)
      [] message.tag = SymbolIndexMappingMessageCode -> EncodeSymbolIndexMappingMessage(message.body)
      [] message.tag = VendorMappingMessageCode -> EncodeVendorMappingMessage(message.body)
      [] message.tag = MessageUnavailableMessageCode -> EncodeMessageUnavailableMessage(message.body)
      [] message.tag = SymbolClearMessageCode -> EncodeSymbolClearMessage(message.body)
      [] message.tag = TradingSessionChangeMessageCode -> EncodeTradingSessionChangeMessage(message.body)
      [] message.tag = SecurityStatusMessageCode -> EncodeSecurityStatusMessage(message.body)
      [] message.tag = RefreshHeaderMessageCode -> EncodeRefreshHeaderMessage(message.body)
      [] message.tag = AddOrderMessageCode -> EncodeAddOrderMessage(message.body)
      [] message.tag = AttributedAddOrderMessageCode -> EncodeAttributedAddOrderMessage(message.body)
      [] message.tag = ModifyOrderMessageCode -> EncodeModifyOrderMessage(message.body)
      [] message.tag = DeleteOrderMessageCode -> EncodeDeleteOrderMessage(message.body)
      [] message.tag = ExecutionMessageCode -> EncodeExecutionMessage(message.body)
      [] message.tag = AddOrderRefreshMessageCode -> EncodeAddOrderRefreshMessage(message.body)
      [] message.tag = AttributedAddOrderRefreshMessageCode -> EncodeAttributedAddOrderRefreshMessage(message.body)
      [] message.tag = ImbalanceMessageCode -> EncodeImbalanceMessage(message.body)

DecodePayload(tag, bytes) ==
    LET read ==
            CASE tag = SequenceNumberResetMessageCode -> DecodeSequenceNumberResetMessage(bytes)
              [] tag = SourceTimeReferenceMessageCode -> DecodeSourceTimeReferenceMessage(bytes)
              [] tag = HeartbeatResponseMessageCode -> DecodeHeartbeatResponseMessage(bytes)
              [] tag = RetransmissionRequestMessageCode -> DecodeRetransmissionRequestMessage(bytes)
              [] tag = RefreshRequestMessageCode -> DecodeRefreshRequestMessage(bytes)
              [] tag = RequestResponseMessageCode -> DecodeRequestResponseMessage(bytes)
              [] tag = SymbolIndexMappingRequestMessageCode -> DecodeSymbolIndexMappingRequestMessage(bytes)
              [] tag = SymbolIndexMappingMessageCode -> DecodeSymbolIndexMappingMessage(bytes)
              [] tag = VendorMappingMessageCode -> DecodeVendorMappingMessage(bytes)
              [] tag = MessageUnavailableMessageCode -> DecodeMessageUnavailableMessage(bytes)
              [] tag = SymbolClearMessageCode -> DecodeSymbolClearMessage(bytes)
              [] tag = TradingSessionChangeMessageCode -> DecodeTradingSessionChangeMessage(bytes)
              [] tag = SecurityStatusMessageCode -> DecodeSecurityStatusMessage(bytes)
              [] tag = RefreshHeaderMessageCode -> DecodeRefreshHeaderMessage(bytes)
              [] tag = AddOrderMessageCode -> DecodeAddOrderMessage(bytes)
              [] tag = AttributedAddOrderMessageCode -> DecodeAttributedAddOrderMessage(bytes)
              [] tag = ModifyOrderMessageCode -> DecodeModifyOrderMessage(bytes)
              [] tag = DeleteOrderMessageCode -> DecodeDeleteOrderMessage(bytes)
              [] tag = ExecutionMessageCode -> DecodeExecutionMessage(bytes)
              [] tag = AddOrderRefreshMessageCode -> DecodeAddOrderRefreshMessage(bytes)
              [] tag = AttributedAddOrderRefreshMessageCode -> DecodeAttributedAddOrderRefreshMessage(bytes)
              [] tag = ImbalanceMessageCode -> DecodeImbalanceMessage(bytes)
              [] OTHER -> Fail
    IN  IF ~read.ok THEN Fail ELSE Ok([tag |-> tag, body |-> read.value], read.rest)

ZeroPayload == [tag |-> SequenceNumberResetMessageCode, body |-> ZeroSequenceNumberResetMessage]

(* Each Payload in turn, at the values the message it names is checked at *)
CheckedPayload ==
    { [tag |-> SequenceNumberResetMessageCode, body |-> one] : one \in CheckedSequenceNumberResetMessage }
        \cup { [tag |-> SourceTimeReferenceMessageCode, body |-> one] : one \in CheckedSourceTimeReferenceMessage }
        \cup { [tag |-> HeartbeatResponseMessageCode, body |-> one] : one \in CheckedHeartbeatResponseMessage }
        \cup { [tag |-> RetransmissionRequestMessageCode, body |-> one] : one \in CheckedRetransmissionRequestMessage }
        \cup { [tag |-> RefreshRequestMessageCode, body |-> one] : one \in CheckedRefreshRequestMessage }
        \cup { [tag |-> RequestResponseMessageCode, body |-> one] : one \in CheckedRequestResponseMessage }
        \cup { [tag |-> SymbolIndexMappingRequestMessageCode, body |-> one] : one \in CheckedSymbolIndexMappingRequestMessage }
        \cup { [tag |-> SymbolIndexMappingMessageCode, body |-> one] : one \in CheckedSymbolIndexMappingMessage }
        \cup { [tag |-> VendorMappingMessageCode, body |-> one] : one \in CheckedVendorMappingMessage }
        \cup { [tag |-> MessageUnavailableMessageCode, body |-> one] : one \in CheckedMessageUnavailableMessage }
        \cup { [tag |-> SymbolClearMessageCode, body |-> one] : one \in CheckedSymbolClearMessage }
        \cup { [tag |-> TradingSessionChangeMessageCode, body |-> one] : one \in CheckedTradingSessionChangeMessage }
        \cup { [tag |-> SecurityStatusMessageCode, body |-> one] : one \in CheckedSecurityStatusMessage }
        \cup { [tag |-> RefreshHeaderMessageCode, body |-> one] : one \in CheckedRefreshHeaderMessage }
        \cup { [tag |-> AddOrderMessageCode, body |-> one] : one \in CheckedAddOrderMessage }
        \cup { [tag |-> AttributedAddOrderMessageCode, body |-> one] : one \in CheckedAttributedAddOrderMessage }
        \cup { [tag |-> ModifyOrderMessageCode, body |-> one] : one \in CheckedModifyOrderMessage }
        \cup { [tag |-> DeleteOrderMessageCode, body |-> one] : one \in CheckedDeleteOrderMessage }
        \cup { [tag |-> ExecutionMessageCode, body |-> one] : one \in CheckedExecutionMessage }
        \cup { [tag |-> AddOrderRefreshMessageCode, body |-> one] : one \in CheckedAddOrderRefreshMessage }
        \cup { [tag |-> AttributedAddOrderRefreshMessageCode, body |-> one] : one \in CheckedAttributedAddOrderRefreshMessage }
        \cup { [tag |-> ImbalanceMessageCode, body |-> one] : one \in CheckedImbalanceMessage }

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
      [ZeroMessage EXCEPT !.payload = [tag |-> SourceTimeReferenceMessageCode, body |-> ZeroSourceTimeReferenceMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> HeartbeatResponseMessageCode, body |-> ZeroHeartbeatResponseMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> RetransmissionRequestMessageCode, body |-> ZeroRetransmissionRequestMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> RefreshRequestMessageCode, body |-> ZeroRefreshRequestMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> RequestResponseMessageCode, body |-> ZeroRequestResponseMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> SymbolIndexMappingRequestMessageCode, body |-> ZeroSymbolIndexMappingRequestMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> SymbolIndexMappingMessageCode, body |-> ZeroSymbolIndexMappingMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> VendorMappingMessageCode, body |-> ZeroVendorMappingMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> MessageUnavailableMessageCode, body |-> ZeroMessageUnavailableMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> SymbolClearMessageCode, body |-> ZeroSymbolClearMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> TradingSessionChangeMessageCode, body |-> ZeroTradingSessionChangeMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> SecurityStatusMessageCode, body |-> ZeroSecurityStatusMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> RefreshHeaderMessageCode, body |-> ZeroRefreshHeaderMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> AddOrderMessageCode, body |-> ZeroAddOrderMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> AttributedAddOrderMessageCode, body |-> ZeroAttributedAddOrderMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> ModifyOrderMessageCode, body |-> ZeroModifyOrderMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> DeleteOrderMessageCode, body |-> ZeroDeleteOrderMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> ExecutionMessageCode, body |-> ZeroExecutionMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> AddOrderRefreshMessageCode, body |-> ZeroAddOrderRefreshMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> AttributedAddOrderRefreshMessageCode, body |-> ZeroAttributedAddOrderRefreshMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> ImbalanceMessageCode, body |-> ZeroImbalanceMessage]] }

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

(* Every Source Time Reference Message decodes back to what was encoded, and leaves nothing over *)
RoundTripSourceTimeReferenceMessage ==
    \A message \in CheckedSourceTimeReferenceMessage :
        LET read == DecodeSourceTimeReferenceMessage(EncodeSourceTimeReferenceMessage(message))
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

(* Every Retransmission Request Message decodes back to what was encoded, and leaves nothing over *)
RoundTripRetransmissionRequestMessage ==
    \A message \in CheckedRetransmissionRequestMessage :
        LET read == DecodeRetransmissionRequestMessage(EncodeRetransmissionRequestMessage(message))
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

(* Every Request Response Message decodes back to what was encoded, and leaves nothing over *)
RoundTripRequestResponseMessage ==
    \A message \in CheckedRequestResponseMessage :
        LET read == DecodeRequestResponseMessage(EncodeRequestResponseMessage(message))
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

(* Every Symbol Index Mapping Message decodes back to what was encoded, and leaves nothing over *)
RoundTripSymbolIndexMappingMessage ==
    \A message \in CheckedSymbolIndexMappingMessage :
        LET read == DecodeSymbolIndexMappingMessage(EncodeSymbolIndexMappingMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Vendor Mapping Message decodes back to what was encoded, and leaves nothing over *)
RoundTripVendorMappingMessage ==
    \A message \in CheckedVendorMappingMessage :
        LET read == DecodeVendorMappingMessage(EncodeVendorMappingMessage(message))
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

(* Every Symbol Clear Message decodes back to what was encoded, and leaves nothing over *)
RoundTripSymbolClearMessage ==
    \A message \in CheckedSymbolClearMessage :
        LET read == DecodeSymbolClearMessage(EncodeSymbolClearMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Trading Session Change Message decodes back to what was encoded, and leaves nothing over *)
RoundTripTradingSessionChangeMessage ==
    \A message \in CheckedTradingSessionChangeMessage :
        LET read == DecodeTradingSessionChangeMessage(EncodeTradingSessionChangeMessage(message))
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

(* Every Add Order Message decodes back to what was encoded, and leaves nothing over *)
RoundTripAddOrderMessage ==
    \A message \in CheckedAddOrderMessage :
        LET read == DecodeAddOrderMessage(EncodeAddOrderMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Attributed Add Order Message decodes back to what was encoded, and leaves nothing over *)
RoundTripAttributedAddOrderMessage ==
    \A message \in CheckedAttributedAddOrderMessage :
        LET read == DecodeAttributedAddOrderMessage(EncodeAttributedAddOrderMessage(message))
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

(* Every Delete Order Message decodes back to what was encoded, and leaves nothing over *)
RoundTripDeleteOrderMessage ==
    \A message \in CheckedDeleteOrderMessage :
        LET read == DecodeDeleteOrderMessage(EncodeDeleteOrderMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Execution Message decodes back to what was encoded, and leaves nothing over *)
RoundTripExecutionMessage ==
    \A message \in CheckedExecutionMessage :
        LET read == DecodeExecutionMessage(EncodeExecutionMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Add Order Refresh Message decodes back to what was encoded, and leaves nothing over *)
RoundTripAddOrderRefreshMessage ==
    \A message \in CheckedAddOrderRefreshMessage :
        LET read == DecodeAddOrderRefreshMessage(EncodeAddOrderRefreshMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Attributed Add Order Refresh Message decodes back to what was encoded, and leaves nothing over *)
RoundTripAttributedAddOrderRefreshMessage ==
    \A message \in CheckedAttributedAddOrderRefreshMessage :
        LET read == DecodeAttributedAddOrderRefreshMessage(EncodeAttributedAddOrderRefreshMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Imbalance Message decodes back to what was encoded, and leaves nothing over *)
RoundTripImbalanceMessage ==
    \A message \in CheckedImbalanceMessage :
        LET read == DecodeImbalanceMessage(EncodeImbalanceMessage(message))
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

(* Source Time Reference Message laid out: what each field holds, and the bytes the model sends it as *)
LaidSourceTimeReferenceMessage ==
    << [ value |-> [ symbolIndex  |-> Placed(1, 4),
                     symbolSeqNum |-> Placed(5, 4),
                     sourceTime   |-> Placed(9, 4) ],
         sent  |-> Placed(1, 12) ] >>

(* Source Time Reference Message writes every byte where the model places it, and reads it from there *)
LayoutSourceTimeReferenceMessage ==
    \A at \in DOMAIN LaidSourceTimeReferenceMessage :
        LET laid == LaidSourceTimeReferenceMessage[at]
            read == DecodeSourceTimeReferenceMessage(laid.sent)
        IN  /\ EncodeSourceTimeReferenceMessage(laid.value) = laid.sent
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

(* Symbol Index Mapping Message laid out: what each field holds, and the bytes the model sends it as *)
LaidSymbolIndexMappingMessage ==
    << [ value |-> [ symbolIndex     |-> Placed(1, 4),
                     symbol          |-> Placed(5, 11),
                     filler          |-> Placed(16, 1),
                     marketId        |-> Placed(17, 2),
                     systemId        |-> Placed(19, 1),
                     exchangeCode    |-> Placed(20, 1),
                     priceScaleCode  |-> Placed(21, 1),
                     securityType    |-> Placed(22, 1),
                     uot             |-> Placed(23, 2),
                     prevClosePrice  |-> Placed(25, 4),
                     prevCloseVolume |-> Placed(29, 4),
                     priceResolution |-> Placed(33, 1),
                     roundLot        |-> Placed(34, 1) ],
         sent  |-> Placed(1, 34) ] >>

(* Symbol Index Mapping Message writes every byte where the model places it, and reads it from there *)
LayoutSymbolIndexMappingMessage ==
    \A at \in DOMAIN LaidSymbolIndexMappingMessage :
        LET laid == LaidSymbolIndexMappingMessage[at]
            read == DecodeSymbolIndexMappingMessage(laid.sent)
        IN  /\ EncodeSymbolIndexMappingMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Vendor Mapping Message laid out: what each field holds, and the bytes the model sends it as *)
LaidVendorMappingMessage ==
    << [ value |-> [ symbolIndex |-> Placed(1, 4),
                     vendorId    |-> Placed(5, 8),
                     vendorId2   |-> Placed(13, 20),
                     vendor      |-> Placed(33, 1) ],
         sent  |-> Placed(1, 33) ] >>

(* Vendor Mapping Message writes every byte where the model places it, and reads it from there *)
LayoutVendorMappingMessage ==
    \A at \in DOMAIN LaidVendorMappingMessage :
        LET laid == LaidVendorMappingMessage[at]
            read == DecodeVendorMappingMessage(laid.sent)
        IN  /\ EncodeVendorMappingMessage(laid.value) = laid.sent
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

(* Symbol Clear Message laid out: what each field holds, and the bytes the model sends it as *)
LaidSymbolClearMessage ==
    << [ value |-> [ sourceTime       |-> Placed(1, 4),
                     sourceTimeNs     |-> Placed(5, 4),
                     symbolIndex      |-> Placed(9, 4),
                     nextSourceSeqNum |-> Placed(13, 4) ],
         sent  |-> Placed(1, 16) ] >>

(* Symbol Clear Message writes every byte where the model places it, and reads it from there *)
LayoutSymbolClearMessage ==
    \A at \in DOMAIN LaidSymbolClearMessage :
        LET laid == LaidSymbolClearMessage[at]
            read == DecodeSymbolClearMessage(laid.sent)
        IN  /\ EncodeSymbolClearMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Trading Session Change Message laid out: what each field holds, and the bytes the model sends it as *)
LaidTradingSessionChangeMessage ==
    << [ value |-> [ sourceTime     |-> Placed(1, 4),
                     sourceTimeNs   |-> Placed(5, 4),
                     symbolIndex    |-> Placed(9, 4),
                     symbolSeqNum   |-> Placed(13, 4),
                     tradingSession |-> Placed(17, 1) ],
         sent  |-> Placed(1, 17) ] >>

(* Trading Session Change Message writes every byte where the model places it, and reads it from there *)
LayoutTradingSessionChangeMessage ==
    \A at \in DOMAIN LaidTradingSessionChangeMessage :
        LET laid == LaidTradingSessionChangeMessage[at]
            read == DecodeTradingSessionChangeMessage(laid.sent)
        IN  /\ EncodeTradingSessionChangeMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Security Status Message laid out: what each field holds, and the bytes the model sends it as *)
LaidSecurityStatusMessage ==
    << [ value |-> [ sourceTime     |-> Placed(1, 4),
                     sourceTimeNs   |-> Placed(5, 4),
                     symbolIndex    |-> Placed(9, 4),
                     symbolSeqNum   |-> Placed(13, 4),
                     securityStatus |-> Placed(17, 1),
                     haltCondition  |-> Placed(18, 1) ],
         sent  |-> Placed(1, 18) ] >>

(* Security Status Message writes every byte where the model places it, and reads it from there *)
LayoutSecurityStatusMessage ==
    \A at \in DOMAIN LaidSecurityStatusMessage :
        LET laid == LaidSecurityStatusMessage[at]
            read == DecodeSecurityStatusMessage(laid.sent)
        IN  /\ EncodeSecurityStatusMessage(laid.value) = laid.sent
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

(* Add Order Message laid out: what each field holds, and the bytes the model sends it as *)
LaidAddOrderMessage ==
    << [ value |-> [ sourceTimeNs        |-> Placed(1, 4),
                     symbolIndex         |-> Placed(5, 4),
                     symbolSeqNum        |-> Placed(9, 4),
                     orderId             |-> Placed(13, 4),
                     price               |-> Placed(17, 4),
                     volume              |-> Placed(21, 4),
                     side                |-> Placed(25, 1),
                     orderIdgtcIndicator |-> Placed(26, 1),
                     tradeSession        |-> Placed(27, 1) ],
         sent  |-> Placed(1, 27) ] >>

(* Add Order Message writes every byte where the model places it, and reads it from there *)
LayoutAddOrderMessage ==
    \A at \in DOMAIN LaidAddOrderMessage :
        LET laid == LaidAddOrderMessage[at]
            read == DecodeAddOrderMessage(laid.sent)
        IN  /\ EncodeAddOrderMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Attributed Add Order Message laid out: what each field holds, and the bytes the model sends it as *)
LaidAttributedAddOrderMessage ==
    << [ value |-> [ sourceTimeNs        |-> Placed(1, 4),
                     symbolIndex         |-> Placed(5, 4),
                     symbolSeqNum        |-> Placed(9, 4),
                     orderId             |-> Placed(13, 4),
                     price               |-> Placed(17, 4),
                     volume              |-> Placed(21, 4),
                     side                |-> Placed(25, 1),
                     orderIdgtcIndicator |-> Placed(26, 1),
                     tradeSession        |-> Placed(27, 1),
                     firmId              |-> Placed(28, 5) ],
         sent  |-> Placed(1, 32) ] >>

(* Attributed Add Order Message writes every byte where the model places it, and reads it from there *)
LayoutAttributedAddOrderMessage ==
    \A at \in DOMAIN LaidAttributedAddOrderMessage :
        LET laid == LaidAttributedAddOrderMessage[at]
            read == DecodeAttributedAddOrderMessage(laid.sent)
        IN  /\ EncodeAttributedAddOrderMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Modify Order Message laid out: what each field holds, and the bytes the model sends it as *)
LaidModifyOrderMessage ==
    << [ value |-> [ sourceTimeNs        |-> Placed(1, 4),
                     symbolIndex         |-> Placed(5, 4),
                     symbolSeqNum        |-> Placed(9, 4),
                     orderId             |-> Placed(13, 4),
                     price               |-> Placed(17, 4),
                     volume              |-> Placed(21, 4),
                     side                |-> Placed(25, 1),
                     orderIdgtcIndicator |-> Placed(26, 1),
                     reasonCode          |-> Placed(27, 1) ],
         sent  |-> Placed(1, 27) ] >>

(* Modify Order Message writes every byte where the model places it, and reads it from there *)
LayoutModifyOrderMessage ==
    \A at \in DOMAIN LaidModifyOrderMessage :
        LET laid == LaidModifyOrderMessage[at]
            read == DecodeModifyOrderMessage(laid.sent)
        IN  /\ EncodeModifyOrderMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Delete Order Message laid out: what each field holds, and the bytes the model sends it as *)
LaidDeleteOrderMessage ==
    << [ value |-> [ sourceTimeNs        |-> Placed(1, 4),
                     symbolIndex         |-> Placed(5, 4),
                     symbolSeqNum        |-> Placed(9, 4),
                     orderId             |-> Placed(13, 4),
                     side                |-> Placed(17, 1),
                     orderIdgtcIndicator |-> Placed(18, 1),
                     reasonCode          |-> Placed(19, 1) ],
         sent  |-> Placed(1, 19) ] >>

(* Delete Order Message writes every byte where the model places it, and reads it from there *)
LayoutDeleteOrderMessage ==
    \A at \in DOMAIN LaidDeleteOrderMessage :
        LET laid == LaidDeleteOrderMessage[at]
            read == DecodeDeleteOrderMessage(laid.sent)
        IN  /\ EncodeDeleteOrderMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Execution Message laid out: what each field holds, and the bytes the model sends it as *)
LaidExecutionMessage ==
    << [ value |-> [ sourceTimeNs        |-> Placed(1, 4),
                     symbolIndex         |-> Placed(5, 4),
                     symbolSeqNum        |-> Placed(9, 4),
                     orderId             |-> Placed(13, 4),
                     price               |-> Placed(17, 4),
                     volume              |-> Placed(21, 4),
                     orderIdgtcIndicator |-> Placed(25, 1),
                     reasonCode          |-> Placed(26, 1),
                     tradeId             |-> Placed(27, 4) ],
         sent  |-> Placed(1, 30) ] >>

(* Execution Message writes every byte where the model places it, and reads it from there *)
LayoutExecutionMessage ==
    \A at \in DOMAIN LaidExecutionMessage :
        LET laid == LaidExecutionMessage[at]
            read == DecodeExecutionMessage(laid.sent)
        IN  /\ EncodeExecutionMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Add Order Refresh Message laid out: what each field holds, and the bytes the model sends it as *)
LaidAddOrderRefreshMessage ==
    << [ value |-> [ sourceTime          |-> Placed(1, 4),
                     sourceTimeNs        |-> Placed(5, 4),
                     symbolIndex         |-> Placed(9, 4),
                     symbolSeqNum        |-> Placed(13, 4),
                     orderId             |-> Placed(17, 4),
                     price               |-> Placed(21, 4),
                     volume              |-> Placed(25, 4),
                     side                |-> Placed(29, 1),
                     orderIdgtcIndicator |-> Placed(30, 1),
                     tradeSession        |-> Placed(31, 1) ],
         sent  |-> Placed(1, 31) ] >>

(* Add Order Refresh Message writes every byte where the model places it, and reads it from there *)
LayoutAddOrderRefreshMessage ==
    \A at \in DOMAIN LaidAddOrderRefreshMessage :
        LET laid == LaidAddOrderRefreshMessage[at]
            read == DecodeAddOrderRefreshMessage(laid.sent)
        IN  /\ EncodeAddOrderRefreshMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Attributed Add Order Refresh Message laid out: what each field holds, and the bytes the model sends it as *)
LaidAttributedAddOrderRefreshMessage ==
    << [ value |-> [ sourceTime          |-> Placed(1, 4),
                     sourceTimeNs        |-> Placed(5, 4),
                     symbolIndex         |-> Placed(9, 4),
                     symbolSeqNum        |-> Placed(13, 4),
                     orderId             |-> Placed(17, 4),
                     price               |-> Placed(21, 4),
                     volume              |-> Placed(25, 4),
                     side                |-> Placed(29, 1),
                     orderIdgtcIndicator |-> Placed(30, 1),
                     tradeSession        |-> Placed(31, 1),
                     firmId              |-> Placed(32, 5) ],
         sent  |-> Placed(1, 36) ] >>

(* Attributed Add Order Refresh Message writes every byte where the model places it, and reads it from there *)
LayoutAttributedAddOrderRefreshMessage ==
    \A at \in DOMAIN LaidAttributedAddOrderRefreshMessage :
        LET laid == LaidAttributedAddOrderRefreshMessage[at]
            read == DecodeAttributedAddOrderRefreshMessage(laid.sent)
        IN  /\ EncodeAttributedAddOrderRefreshMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Imbalance Message laid out: what each field holds, and the bytes the model sends it as *)
LaidImbalanceMessage ==
    << [ value |-> [ sourceTime                  |-> Placed(1, 4),
                     sourceTimeNs                |-> Placed(5, 4),
                     symbolIndex                 |-> Placed(9, 4),
                     symbolSeqNum                |-> Placed(13, 4),
                     referencePrice              |-> Placed(17, 4),
                     pairedQty                   |-> Placed(21, 4),
                     totalImbalanceQty           |-> Placed(25, 4),
                     marketImbalanceQty          |-> Placed(29, 4),
                     auctionTime                 |-> Placed(33, 2),
                     auctionType                 |-> Placed(35, 1),
                     imbalanceSide               |-> Placed(36, 1),
                     continuousBookClearingPrice |-> Placed(37, 4),
                     closingOnlyClearingPrice    |-> Placed(41, 4),
                     ssrFilingPrice              |-> Placed(45, 4) ],
         sent  |-> Placed(1, 48) ] >>

(* Imbalance Message writes every byte where the model places it, and reads it from there *)
LayoutImbalanceMessage ==
    \A at \in DOMAIN LaidImbalanceMessage :
        LET laid == LaidImbalanceMessage[at]
            read == DecodeImbalanceMessage(laid.sent)
        IN  /\ EncodeImbalanceMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Message laid out: what each field holds, and the bytes the model sends it as *)
LaidMessage ==
    << [ value |-> [ payload |-> [tag |-> SequenceNumberResetMessageCode, body |-> LaidSequenceNumberResetMessage[1].value] ],
         sent  |-> <<14, 0, 1, 0>> \o LaidSequenceNumberResetMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> SourceTimeReferenceMessageCode, body |-> LaidSourceTimeReferenceMessage[1].value] ],
         sent  |-> <<16, 0, 2, 0>> \o LaidSourceTimeReferenceMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> HeartbeatResponseMessageCode, body |-> LaidHeartbeatResponseMessage[1].value] ],
         sent  |-> <<14, 0, 12, 0>> \o LaidHeartbeatResponseMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> RetransmissionRequestMessageCode, body |-> LaidRetransmissionRequestMessage[1].value] ],
         sent  |-> <<24, 0, 10, 0>> \o LaidRetransmissionRequestMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> RefreshRequestMessageCode, body |-> LaidRefreshRequestMessage[1].value] ],
         sent  |-> <<20, 0, 15, 0>> \o LaidRefreshRequestMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> RequestResponseMessageCode, body |-> LaidRequestResponseMessage[1].value] ],
         sent  |-> <<29, 0, 11, 0>> \o LaidRequestResponseMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> SymbolIndexMappingRequestMessageCode, body |-> LaidSymbolIndexMappingRequestMessage[1].value] ],
         sent  |-> <<21, 0, 13, 0>> \o LaidSymbolIndexMappingRequestMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> SymbolIndexMappingMessageCode, body |-> LaidSymbolIndexMappingMessage[1].value] ],
         sent  |-> <<38, 0, 3, 0>> \o LaidSymbolIndexMappingMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> VendorMappingMessageCode, body |-> LaidVendorMappingMessage[1].value] ],
         sent  |-> <<37, 0, 4, 0>> \o LaidVendorMappingMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> MessageUnavailableMessageCode, body |-> LaidMessageUnavailableMessage[1].value] ],
         sent  |-> <<14, 0, 31, 0>> \o LaidMessageUnavailableMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> SymbolClearMessageCode, body |-> LaidSymbolClearMessage[1].value] ],
         sent  |-> <<20, 0, 32, 0>> \o LaidSymbolClearMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> TradingSessionChangeMessageCode, body |-> LaidTradingSessionChangeMessage[1].value] ],
         sent  |-> <<21, 0, 33, 0>> \o LaidTradingSessionChangeMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> SecurityStatusMessageCode, body |-> LaidSecurityStatusMessage[1].value] ],
         sent  |-> <<22, 0, 34, 0>> \o LaidSecurityStatusMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> RefreshHeaderMessageCode, body |-> LaidRefreshHeaderMessage[1].value] ],
         sent  |-> <<16, 0, 35, 0>> \o LaidRefreshHeaderMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> AddOrderMessageCode, body |-> LaidAddOrderMessage[1].value] ],
         sent  |-> <<31, 0, 100, 0>> \o LaidAddOrderMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> AttributedAddOrderMessageCode, body |-> LaidAttributedAddOrderMessage[1].value] ],
         sent  |-> <<36, 0, 107, 0>> \o LaidAttributedAddOrderMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> ModifyOrderMessageCode, body |-> LaidModifyOrderMessage[1].value] ],
         sent  |-> <<31, 0, 101, 0>> \o LaidModifyOrderMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> DeleteOrderMessageCode, body |-> LaidDeleteOrderMessage[1].value] ],
         sent  |-> <<23, 0, 102, 0>> \o LaidDeleteOrderMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> ExecutionMessageCode, body |-> LaidExecutionMessage[1].value] ],
         sent  |-> <<34, 0, 103, 0>> \o LaidExecutionMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> AddOrderRefreshMessageCode, body |-> LaidAddOrderRefreshMessage[1].value] ],
         sent  |-> <<35, 0, 106, 0>> \o LaidAddOrderRefreshMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> AttributedAddOrderRefreshMessageCode, body |-> LaidAttributedAddOrderRefreshMessage[1].value] ],
         sent  |-> <<40, 0, 108, 0>> \o LaidAttributedAddOrderRefreshMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> ImbalanceMessageCode, body |-> LaidImbalanceMessage[1].value] ],
         sent  |-> <<52, 0, 105, 0>> \o LaidImbalanceMessage[1].sent ] >>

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

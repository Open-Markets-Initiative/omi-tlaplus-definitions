----------------- MODULE Spectra_OrderEntry_v9_12_0_Server -----------------
(***************************************************************************)
(* Moscow Exchange Spectra Order Entry v9.12.0                             *)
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
(* Establishment Ack Message: 20 bytes                                     *)
(***************************************************************************)

EstablishmentAckMessage ==
    [ requestTimestamp  : Sample(8),
      keepaliveInterval : Sample(4),
      nextSeqNo         : Sample(8) ]

EncodeEstablishmentAckMessage(message) ==
    message.requestTimestamp
        \o message.keepaliveInterval
        \o message.nextSeqNo

DecodeEstablishmentAckMessage(bytes) ==
    LET requestTimestamp == ReadBytes(bytes, 8) IN IF ~requestTimestamp.ok THEN Fail ELSE
    LET keepaliveInterval == ReadBytes(requestTimestamp.rest, 4) IN IF ~keepaliveInterval.ok THEN Fail ELSE
    LET nextSeqNo == ReadBytes(keepaliveInterval.rest, 8) IN IF ~nextSeqNo.ok THEN Fail ELSE
    Ok([ requestTimestamp  |-> requestTimestamp.value,
         keepaliveInterval |-> keepaliveInterval.value,
         nextSeqNo         |-> nextSeqNo.value ], nextSeqNo.rest)

ZeroEstablishmentAckMessage ==
    [ requestTimestamp  |-> [i \in 1 .. 8 |-> 0],
      keepaliveInterval |-> [i \in 1 .. 4 |-> 0],
      nextSeqNo         |-> [i \in 1 .. 8 |-> 0] ]

(* Establishment Ack Message at zero, then each field in turn at the values it is checked at *)
CheckedEstablishmentAckMessage ==
    { ZeroEstablishmentAckMessage }
        \cup { [ZeroEstablishmentAckMessage EXCEPT !.requestTimestamp = one] : one \in Sample(8) }
        \cup { [ZeroEstablishmentAckMessage EXCEPT !.keepaliveInterval = one] : one \in Sample(4) }
        \cup { [ZeroEstablishmentAckMessage EXCEPT !.nextSeqNo = one] : one \in Sample(8) }

(***************************************************************************)
(* Establishment Reject Message: 9 bytes                                   *)
(***************************************************************************)

EstablishmentRejectMessage ==
    [ requestTimestamp        : Sample(8),
      establishmentRejectCode : Sample(1) ]

EncodeEstablishmentRejectMessage(message) ==
    message.requestTimestamp
        \o message.establishmentRejectCode

DecodeEstablishmentRejectMessage(bytes) ==
    LET requestTimestamp == ReadBytes(bytes, 8) IN IF ~requestTimestamp.ok THEN Fail ELSE
    LET establishmentRejectCode == ReadBytes(requestTimestamp.rest, 1) IN IF ~establishmentRejectCode.ok THEN Fail ELSE
    Ok([ requestTimestamp        |-> requestTimestamp.value,
         establishmentRejectCode |-> establishmentRejectCode.value ], establishmentRejectCode.rest)

ZeroEstablishmentRejectMessage ==
    [ requestTimestamp        |-> [i \in 1 .. 8 |-> 0],
      establishmentRejectCode |-> [i \in 1 .. 1 |-> 0] ]

(* Establishment Reject Message at zero, then each field in turn at the values it is checked at *)
CheckedEstablishmentRejectMessage ==
    { ZeroEstablishmentRejectMessage }
        \cup { [ZeroEstablishmentRejectMessage EXCEPT !.requestTimestamp = one] : one \in Sample(8) }
        \cup { [ZeroEstablishmentRejectMessage EXCEPT !.establishmentRejectCode = one] : one \in Sample(1) }

(***************************************************************************)
(* Terminate Message: 1 bytes                                              *)
(***************************************************************************)

TerminateMessage ==
    [ terminationCode : Sample(1) ]

EncodeTerminateMessage(message) ==
    message.terminationCode

DecodeTerminateMessage(bytes) ==
    LET terminationCode == ReadBytes(bytes, 1) IN IF ~terminationCode.ok THEN Fail ELSE
    Ok([ terminationCode |-> terminationCode.value ], terminationCode.rest)

ZeroTerminateMessage ==
    [ terminationCode |-> [i \in 1 .. 1 |-> 0] ]

(* Terminate Message at zero, then each field in turn at the values it is checked at *)
CheckedTerminateMessage ==
    { ZeroTerminateMessage }
        \cup { [ZeroTerminateMessage EXCEPT !.terminationCode = one] : one \in Sample(1) }

(***************************************************************************)
(* Retransmission Message: 20 bytes                                        *)
(***************************************************************************)

RetransmissionMessage ==
    [ nextSeqNo        : Sample(8),
      requestTimestamp : Sample(8),
      count            : Sample(4) ]

EncodeRetransmissionMessage(message) ==
    message.nextSeqNo
        \o message.requestTimestamp
        \o message.count

DecodeRetransmissionMessage(bytes) ==
    LET nextSeqNo == ReadBytes(bytes, 8) IN IF ~nextSeqNo.ok THEN Fail ELSE
    LET requestTimestamp == ReadBytes(nextSeqNo.rest, 8) IN IF ~requestTimestamp.ok THEN Fail ELSE
    LET count == ReadBytes(requestTimestamp.rest, 4) IN IF ~count.ok THEN Fail ELSE
    Ok([ nextSeqNo        |-> nextSeqNo.value,
         requestTimestamp |-> requestTimestamp.value,
         count            |-> count.value ], count.rest)

ZeroRetransmissionMessage ==
    [ nextSeqNo        |-> [i \in 1 .. 8 |-> 0],
      requestTimestamp |-> [i \in 1 .. 8 |-> 0],
      count            |-> [i \in 1 .. 4 |-> 0] ]

(* Retransmission Message at zero, then each field in turn at the values it is checked at *)
CheckedRetransmissionMessage ==
    { ZeroRetransmissionMessage }
        \cup { [ZeroRetransmissionMessage EXCEPT !.nextSeqNo = one] : one \in Sample(8) }
        \cup { [ZeroRetransmissionMessage EXCEPT !.requestTimestamp = one] : one \in Sample(8) }
        \cup { [ZeroRetransmissionMessage EXCEPT !.count = one] : one \in Sample(4) }

(***************************************************************************)
(* Sequence Message: 8 bytes                                               *)
(***************************************************************************)

SequenceMessage ==
    [ nextSeqNo : Sample(8) ]

EncodeSequenceMessage(message) ==
    message.nextSeqNo

DecodeSequenceMessage(bytes) ==
    LET nextSeqNo == ReadBytes(bytes, 8) IN IF ~nextSeqNo.ok THEN Fail ELSE
    Ok([ nextSeqNo |-> nextSeqNo.value ], nextSeqNo.rest)

ZeroSequenceMessage ==
    [ nextSeqNo |-> [i \in 1 .. 8 |-> 0] ]

(* Sequence Message at zero, then each field in turn at the values it is checked at *)
CheckedSequenceMessage ==
    { ZeroSequenceMessage }
        \cup { [ZeroSequenceMessage EXCEPT !.nextSeqNo = one] : one \in Sample(8) }

(***************************************************************************)
(* Flood Reject Message: 16 bytes                                          *)
(***************************************************************************)

FloodRejectMessage ==
    [ clOrdId       : Sample(8),
      queueSize     : Sample(4),
      penaltyRemain : Sample(4) ]

EncodeFloodRejectMessage(message) ==
    message.clOrdId
        \o message.queueSize
        \o message.penaltyRemain

DecodeFloodRejectMessage(bytes) ==
    LET clOrdId == ReadBytes(bytes, 8) IN IF ~clOrdId.ok THEN Fail ELSE
    LET queueSize == ReadBytes(clOrdId.rest, 4) IN IF ~queueSize.ok THEN Fail ELSE
    LET penaltyRemain == ReadBytes(queueSize.rest, 4) IN IF ~penaltyRemain.ok THEN Fail ELSE
    Ok([ clOrdId       |-> clOrdId.value,
         queueSize     |-> queueSize.value,
         penaltyRemain |-> penaltyRemain.value ], penaltyRemain.rest)

ZeroFloodRejectMessage ==
    [ clOrdId       |-> [i \in 1 .. 8 |-> 0],
      queueSize     |-> [i \in 1 .. 4 |-> 0],
      penaltyRemain |-> [i \in 1 .. 4 |-> 0] ]

(* Flood Reject Message at zero, then each field in turn at the values it is checked at *)
CheckedFloodRejectMessage ==
    { ZeroFloodRejectMessage }
        \cup { [ZeroFloodRejectMessage EXCEPT !.clOrdId = one] : one \in Sample(8) }
        \cup { [ZeroFloodRejectMessage EXCEPT !.queueSize = one] : one \in Sample(4) }
        \cup { [ZeroFloodRejectMessage EXCEPT !.penaltyRemain = one] : one \in Sample(4) }

(***************************************************************************)
(* Session Reject Message: 13 bytes                                        *)
(***************************************************************************)

SessionRejectMessage ==
    [ clOrdId             : Sample(8),
      refTagId            : Sample(4),
      sessionRejectReason : Sample(1) ]

EncodeSessionRejectMessage(message) ==
    message.clOrdId
        \o message.refTagId
        \o message.sessionRejectReason

DecodeSessionRejectMessage(bytes) ==
    LET clOrdId == ReadBytes(bytes, 8) IN IF ~clOrdId.ok THEN Fail ELSE
    LET refTagId == ReadBytes(clOrdId.rest, 4) IN IF ~refTagId.ok THEN Fail ELSE
    LET sessionRejectReason == ReadBytes(refTagId.rest, 1) IN IF ~sessionRejectReason.ok THEN Fail ELSE
    Ok([ clOrdId             |-> clOrdId.value,
         refTagId            |-> refTagId.value,
         sessionRejectReason |-> sessionRejectReason.value ], sessionRejectReason.rest)

ZeroSessionRejectMessage ==
    [ clOrdId             |-> [i \in 1 .. 8 |-> 0],
      refTagId            |-> [i \in 1 .. 4 |-> 0],
      sessionRejectReason |-> [i \in 1 .. 1 |-> 0] ]

(* Session Reject Message at zero, then each field in turn at the values it is checked at *)
CheckedSessionRejectMessage ==
    { ZeroSessionRejectMessage }
        \cup { [ZeroSessionRejectMessage EXCEPT !.clOrdId = one] : one \in Sample(8) }
        \cup { [ZeroSessionRejectMessage EXCEPT !.refTagId = one] : one \in Sample(4) }
        \cup { [ZeroSessionRejectMessage EXCEPT !.sessionRejectReason = one] : one \in Sample(1) }

(***************************************************************************)
(* Business Message Reject Message: 20 bytes                               *)
(***************************************************************************)

BusinessMessageRejectMessage ==
    [ clOrdId      : Sample(8),
      timestamp    : Sample(8),
      ordRejReason : Sample(4) ]

EncodeBusinessMessageRejectMessage(message) ==
    message.clOrdId
        \o message.timestamp
        \o message.ordRejReason

DecodeBusinessMessageRejectMessage(bytes) ==
    LET clOrdId == ReadBytes(bytes, 8) IN IF ~clOrdId.ok THEN Fail ELSE
    LET timestamp == ReadBytes(clOrdId.rest, 8) IN IF ~timestamp.ok THEN Fail ELSE
    LET ordRejReason == ReadBytes(timestamp.rest, 4) IN IF ~ordRejReason.ok THEN Fail ELSE
    Ok([ clOrdId      |-> clOrdId.value,
         timestamp    |-> timestamp.value,
         ordRejReason |-> ordRejReason.value ], ordRejReason.rest)

ZeroBusinessMessageRejectMessage ==
    [ clOrdId      |-> [i \in 1 .. 8 |-> 0],
      timestamp    |-> [i \in 1 .. 8 |-> 0],
      ordRejReason |-> [i \in 1 .. 4 |-> 0] ]

(* Business Message Reject Message at zero, then each field in turn at the values it is checked at *)
CheckedBusinessMessageRejectMessage ==
    { ZeroBusinessMessageRejectMessage }
        \cup { [ZeroBusinessMessageRejectMessage EXCEPT !.clOrdId = one] : one \in Sample(8) }
        \cup { [ZeroBusinessMessageRejectMessage EXCEPT !.timestamp = one] : one \in Sample(8) }
        \cup { [ZeroBusinessMessageRejectMessage EXCEPT !.ordRejReason = one] : one \in Sample(4) }

(***************************************************************************)
(* New Order Single Response Message: 74 bytes                             *)
(***************************************************************************)

NewOrderSingleResponseMessage ==
    [ clOrdId          : Sample(8),
      timestamp        : Sample(8),
      expireDate       : Sample(8),
      orderId          : Sample(8),
      flags            : Sample(8),
      flags2           : Sample(8),
      price            : Sample(8),
      securityId       : Sample(4),
      orderQty         : Sample(4),
      tradingSessionId : Sample(4),
      clOrdLinkId      : Sample(4),
      side             : Sample(1),
      complianceId     : Sample(1) ]

EncodeNewOrderSingleResponseMessage(message) ==
    message.clOrdId
        \o message.timestamp
        \o message.expireDate
        \o message.orderId
        \o message.flags
        \o message.flags2
        \o message.price
        \o message.securityId
        \o message.orderQty
        \o message.tradingSessionId
        \o message.clOrdLinkId
        \o message.side
        \o message.complianceId

DecodeNewOrderSingleResponseMessage(bytes) ==
    LET clOrdId == ReadBytes(bytes, 8) IN IF ~clOrdId.ok THEN Fail ELSE
    LET timestamp == ReadBytes(clOrdId.rest, 8) IN IF ~timestamp.ok THEN Fail ELSE
    LET expireDate == ReadBytes(timestamp.rest, 8) IN IF ~expireDate.ok THEN Fail ELSE
    LET orderId == ReadBytes(expireDate.rest, 8) IN IF ~orderId.ok THEN Fail ELSE
    LET flags == ReadBytes(orderId.rest, 8) IN IF ~flags.ok THEN Fail ELSE
    LET flags2 == ReadBytes(flags.rest, 8) IN IF ~flags2.ok THEN Fail ELSE
    LET price == ReadBytes(flags2.rest, 8) IN IF ~price.ok THEN Fail ELSE
    LET securityId == ReadBytes(price.rest, 4) IN IF ~securityId.ok THEN Fail ELSE
    LET orderQty == ReadBytes(securityId.rest, 4) IN IF ~orderQty.ok THEN Fail ELSE
    LET tradingSessionId == ReadBytes(orderQty.rest, 4) IN IF ~tradingSessionId.ok THEN Fail ELSE
    LET clOrdLinkId == ReadBytes(tradingSessionId.rest, 4) IN IF ~clOrdLinkId.ok THEN Fail ELSE
    LET side == ReadBytes(clOrdLinkId.rest, 1) IN IF ~side.ok THEN Fail ELSE
    LET complianceId == ReadBytes(side.rest, 1) IN IF ~complianceId.ok THEN Fail ELSE
    Ok([ clOrdId          |-> clOrdId.value,
         timestamp        |-> timestamp.value,
         expireDate       |-> expireDate.value,
         orderId          |-> orderId.value,
         flags            |-> flags.value,
         flags2           |-> flags2.value,
         price            |-> price.value,
         securityId       |-> securityId.value,
         orderQty         |-> orderQty.value,
         tradingSessionId |-> tradingSessionId.value,
         clOrdLinkId      |-> clOrdLinkId.value,
         side             |-> side.value,
         complianceId     |-> complianceId.value ], complianceId.rest)

ZeroNewOrderSingleResponseMessage ==
    [ clOrdId          |-> [i \in 1 .. 8 |-> 0],
      timestamp        |-> [i \in 1 .. 8 |-> 0],
      expireDate       |-> [i \in 1 .. 8 |-> 0],
      orderId          |-> [i \in 1 .. 8 |-> 0],
      flags            |-> [i \in 1 .. 8 |-> 0],
      flags2           |-> [i \in 1 .. 8 |-> 0],
      price            |-> [i \in 1 .. 8 |-> 0],
      securityId       |-> [i \in 1 .. 4 |-> 0],
      orderQty         |-> [i \in 1 .. 4 |-> 0],
      tradingSessionId |-> [i \in 1 .. 4 |-> 0],
      clOrdLinkId      |-> [i \in 1 .. 4 |-> 0],
      side             |-> [i \in 1 .. 1 |-> 0],
      complianceId     |-> [i \in 1 .. 1 |-> 0] ]

(* New Order Single Response Message at zero, then each field in turn at the values it is checked at *)
CheckedNewOrderSingleResponseMessage ==
    { ZeroNewOrderSingleResponseMessage }
        \cup { [ZeroNewOrderSingleResponseMessage EXCEPT !.clOrdId = one] : one \in Sample(8) }
        \cup { [ZeroNewOrderSingleResponseMessage EXCEPT !.timestamp = one] : one \in Sample(8) }
        \cup { [ZeroNewOrderSingleResponseMessage EXCEPT !.expireDate = one] : one \in Sample(8) }
        \cup { [ZeroNewOrderSingleResponseMessage EXCEPT !.orderId = one] : one \in Sample(8) }
        \cup { [ZeroNewOrderSingleResponseMessage EXCEPT !.flags = one] : one \in Sample(8) }
        \cup { [ZeroNewOrderSingleResponseMessage EXCEPT !.flags2 = one] : one \in Sample(8) }
        \cup { [ZeroNewOrderSingleResponseMessage EXCEPT !.price = one] : one \in Sample(8) }
        \cup { [ZeroNewOrderSingleResponseMessage EXCEPT !.securityId = one] : one \in Sample(4) }
        \cup { [ZeroNewOrderSingleResponseMessage EXCEPT !.orderQty = one] : one \in Sample(4) }
        \cup { [ZeroNewOrderSingleResponseMessage EXCEPT !.tradingSessionId = one] : one \in Sample(4) }
        \cup { [ZeroNewOrderSingleResponseMessage EXCEPT !.clOrdLinkId = one] : one \in Sample(4) }
        \cup { [ZeroNewOrderSingleResponseMessage EXCEPT !.side = one] : one \in Sample(1) }
        \cup { [ZeroNewOrderSingleResponseMessage EXCEPT !.complianceId = one] : one \in Sample(1) }

(***************************************************************************)
(* New Order Iceberg Response Message: 90 bytes                            *)
(***************************************************************************)

NewOrderIcebergResponseMessage ==
    [ clOrdId            : Sample(8),
      timestamp          : Sample(8),
      expireDate         : Sample(8),
      orderId            : Sample(8),
      displayOrderId     : Sample(8),
      flags              : Sample(8),
      flags2             : Sample(8),
      price              : Sample(8),
      securityId         : Sample(4),
      orderQty           : Sample(4),
      displayQty         : Sample(4),
      displayVarianceQty : Sample(4),
      tradingSessionId   : Sample(4),
      clOrdLinkId        : Sample(4),
      side               : Sample(1),
      complianceId       : Sample(1) ]

EncodeNewOrderIcebergResponseMessage(message) ==
    message.clOrdId
        \o message.timestamp
        \o message.expireDate
        \o message.orderId
        \o message.displayOrderId
        \o message.flags
        \o message.flags2
        \o message.price
        \o message.securityId
        \o message.orderQty
        \o message.displayQty
        \o message.displayVarianceQty
        \o message.tradingSessionId
        \o message.clOrdLinkId
        \o message.side
        \o message.complianceId

DecodeNewOrderIcebergResponseMessage(bytes) ==
    LET clOrdId == ReadBytes(bytes, 8) IN IF ~clOrdId.ok THEN Fail ELSE
    LET timestamp == ReadBytes(clOrdId.rest, 8) IN IF ~timestamp.ok THEN Fail ELSE
    LET expireDate == ReadBytes(timestamp.rest, 8) IN IF ~expireDate.ok THEN Fail ELSE
    LET orderId == ReadBytes(expireDate.rest, 8) IN IF ~orderId.ok THEN Fail ELSE
    LET displayOrderId == ReadBytes(orderId.rest, 8) IN IF ~displayOrderId.ok THEN Fail ELSE
    LET flags == ReadBytes(displayOrderId.rest, 8) IN IF ~flags.ok THEN Fail ELSE
    LET flags2 == ReadBytes(flags.rest, 8) IN IF ~flags2.ok THEN Fail ELSE
    LET price == ReadBytes(flags2.rest, 8) IN IF ~price.ok THEN Fail ELSE
    LET securityId == ReadBytes(price.rest, 4) IN IF ~securityId.ok THEN Fail ELSE
    LET orderQty == ReadBytes(securityId.rest, 4) IN IF ~orderQty.ok THEN Fail ELSE
    LET displayQty == ReadBytes(orderQty.rest, 4) IN IF ~displayQty.ok THEN Fail ELSE
    LET displayVarianceQty == ReadBytes(displayQty.rest, 4) IN IF ~displayVarianceQty.ok THEN Fail ELSE
    LET tradingSessionId == ReadBytes(displayVarianceQty.rest, 4) IN IF ~tradingSessionId.ok THEN Fail ELSE
    LET clOrdLinkId == ReadBytes(tradingSessionId.rest, 4) IN IF ~clOrdLinkId.ok THEN Fail ELSE
    LET side == ReadBytes(clOrdLinkId.rest, 1) IN IF ~side.ok THEN Fail ELSE
    LET complianceId == ReadBytes(side.rest, 1) IN IF ~complianceId.ok THEN Fail ELSE
    Ok([ clOrdId            |-> clOrdId.value,
         timestamp          |-> timestamp.value,
         expireDate         |-> expireDate.value,
         orderId            |-> orderId.value,
         displayOrderId     |-> displayOrderId.value,
         flags              |-> flags.value,
         flags2             |-> flags2.value,
         price              |-> price.value,
         securityId         |-> securityId.value,
         orderQty           |-> orderQty.value,
         displayQty         |-> displayQty.value,
         displayVarianceQty |-> displayVarianceQty.value,
         tradingSessionId   |-> tradingSessionId.value,
         clOrdLinkId        |-> clOrdLinkId.value,
         side               |-> side.value,
         complianceId       |-> complianceId.value ], complianceId.rest)

ZeroNewOrderIcebergResponseMessage ==
    [ clOrdId            |-> [i \in 1 .. 8 |-> 0],
      timestamp          |-> [i \in 1 .. 8 |-> 0],
      expireDate         |-> [i \in 1 .. 8 |-> 0],
      orderId            |-> [i \in 1 .. 8 |-> 0],
      displayOrderId     |-> [i \in 1 .. 8 |-> 0],
      flags              |-> [i \in 1 .. 8 |-> 0],
      flags2             |-> [i \in 1 .. 8 |-> 0],
      price              |-> [i \in 1 .. 8 |-> 0],
      securityId         |-> [i \in 1 .. 4 |-> 0],
      orderQty           |-> [i \in 1 .. 4 |-> 0],
      displayQty         |-> [i \in 1 .. 4 |-> 0],
      displayVarianceQty |-> [i \in 1 .. 4 |-> 0],
      tradingSessionId   |-> [i \in 1 .. 4 |-> 0],
      clOrdLinkId        |-> [i \in 1 .. 4 |-> 0],
      side               |-> [i \in 1 .. 1 |-> 0],
      complianceId       |-> [i \in 1 .. 1 |-> 0] ]

(* New Order Iceberg Response Message at zero, then each field in turn at the values it is checked at *)
CheckedNewOrderIcebergResponseMessage ==
    { ZeroNewOrderIcebergResponseMessage }
        \cup { [ZeroNewOrderIcebergResponseMessage EXCEPT !.clOrdId = one] : one \in Sample(8) }
        \cup { [ZeroNewOrderIcebergResponseMessage EXCEPT !.timestamp = one] : one \in Sample(8) }
        \cup { [ZeroNewOrderIcebergResponseMessage EXCEPT !.expireDate = one] : one \in Sample(8) }
        \cup { [ZeroNewOrderIcebergResponseMessage EXCEPT !.orderId = one] : one \in Sample(8) }
        \cup { [ZeroNewOrderIcebergResponseMessage EXCEPT !.displayOrderId = one] : one \in Sample(8) }
        \cup { [ZeroNewOrderIcebergResponseMessage EXCEPT !.flags = one] : one \in Sample(8) }
        \cup { [ZeroNewOrderIcebergResponseMessage EXCEPT !.flags2 = one] : one \in Sample(8) }
        \cup { [ZeroNewOrderIcebergResponseMessage EXCEPT !.price = one] : one \in Sample(8) }
        \cup { [ZeroNewOrderIcebergResponseMessage EXCEPT !.securityId = one] : one \in Sample(4) }
        \cup { [ZeroNewOrderIcebergResponseMessage EXCEPT !.orderQty = one] : one \in Sample(4) }
        \cup { [ZeroNewOrderIcebergResponseMessage EXCEPT !.displayQty = one] : one \in Sample(4) }
        \cup { [ZeroNewOrderIcebergResponseMessage EXCEPT !.displayVarianceQty = one] : one \in Sample(4) }
        \cup { [ZeroNewOrderIcebergResponseMessage EXCEPT !.tradingSessionId = one] : one \in Sample(4) }
        \cup { [ZeroNewOrderIcebergResponseMessage EXCEPT !.clOrdLinkId = one] : one \in Sample(4) }
        \cup { [ZeroNewOrderIcebergResponseMessage EXCEPT !.side = one] : one \in Sample(1) }
        \cup { [ZeroNewOrderIcebergResponseMessage EXCEPT !.complianceId = one] : one \in Sample(1) }

(***************************************************************************)
(* Order Cancel Response Message: 52 bytes                                 *)
(***************************************************************************)

OrderCancelResponseMessage ==
    [ clOrdId          : Sample(8),
      timestamp        : Sample(8),
      orderId          : Sample(8),
      flags            : Sample(8),
      flags2           : Sample(8),
      orderQty         : Sample(4),
      tradingSessionId : Sample(4),
      clOrdLinkId      : Sample(4) ]

EncodeOrderCancelResponseMessage(message) ==
    message.clOrdId
        \o message.timestamp
        \o message.orderId
        \o message.flags
        \o message.flags2
        \o message.orderQty
        \o message.tradingSessionId
        \o message.clOrdLinkId

DecodeOrderCancelResponseMessage(bytes) ==
    LET clOrdId == ReadBytes(bytes, 8) IN IF ~clOrdId.ok THEN Fail ELSE
    LET timestamp == ReadBytes(clOrdId.rest, 8) IN IF ~timestamp.ok THEN Fail ELSE
    LET orderId == ReadBytes(timestamp.rest, 8) IN IF ~orderId.ok THEN Fail ELSE
    LET flags == ReadBytes(orderId.rest, 8) IN IF ~flags.ok THEN Fail ELSE
    LET flags2 == ReadBytes(flags.rest, 8) IN IF ~flags2.ok THEN Fail ELSE
    LET orderQty == ReadBytes(flags2.rest, 4) IN IF ~orderQty.ok THEN Fail ELSE
    LET tradingSessionId == ReadBytes(orderQty.rest, 4) IN IF ~tradingSessionId.ok THEN Fail ELSE
    LET clOrdLinkId == ReadBytes(tradingSessionId.rest, 4) IN IF ~clOrdLinkId.ok THEN Fail ELSE
    Ok([ clOrdId          |-> clOrdId.value,
         timestamp        |-> timestamp.value,
         orderId          |-> orderId.value,
         flags            |-> flags.value,
         flags2           |-> flags2.value,
         orderQty         |-> orderQty.value,
         tradingSessionId |-> tradingSessionId.value,
         clOrdLinkId      |-> clOrdLinkId.value ], clOrdLinkId.rest)

ZeroOrderCancelResponseMessage ==
    [ clOrdId          |-> [i \in 1 .. 8 |-> 0],
      timestamp        |-> [i \in 1 .. 8 |-> 0],
      orderId          |-> [i \in 1 .. 8 |-> 0],
      flags            |-> [i \in 1 .. 8 |-> 0],
      flags2           |-> [i \in 1 .. 8 |-> 0],
      orderQty         |-> [i \in 1 .. 4 |-> 0],
      tradingSessionId |-> [i \in 1 .. 4 |-> 0],
      clOrdLinkId      |-> [i \in 1 .. 4 |-> 0] ]

(* Order Cancel Response Message at zero, then each field in turn at the values it is checked at *)
CheckedOrderCancelResponseMessage ==
    { ZeroOrderCancelResponseMessage }
        \cup { [ZeroOrderCancelResponseMessage EXCEPT !.clOrdId = one] : one \in Sample(8) }
        \cup { [ZeroOrderCancelResponseMessage EXCEPT !.timestamp = one] : one \in Sample(8) }
        \cup { [ZeroOrderCancelResponseMessage EXCEPT !.orderId = one] : one \in Sample(8) }
        \cup { [ZeroOrderCancelResponseMessage EXCEPT !.flags = one] : one \in Sample(8) }
        \cup { [ZeroOrderCancelResponseMessage EXCEPT !.flags2 = one] : one \in Sample(8) }
        \cup { [ZeroOrderCancelResponseMessage EXCEPT !.orderQty = one] : one \in Sample(4) }
        \cup { [ZeroOrderCancelResponseMessage EXCEPT !.tradingSessionId = one] : one \in Sample(4) }
        \cup { [ZeroOrderCancelResponseMessage EXCEPT !.clOrdLinkId = one] : one \in Sample(4) }

(***************************************************************************)
(* Order Replace Response Message: 69 bytes                                *)
(***************************************************************************)

OrderReplaceResponseMessage ==
    [ clOrdId          : Sample(8),
      timestamp        : Sample(8),
      orderId          : Sample(8),
      prevOrderId      : Sample(8),
      flags            : Sample(8),
      flags2           : Sample(8),
      price            : Sample(8),
      orderQty         : Sample(4),
      tradingSessionId : Sample(4),
      clOrdLinkId      : Sample(4),
      complianceId     : Sample(1) ]

EncodeOrderReplaceResponseMessage(message) ==
    message.clOrdId
        \o message.timestamp
        \o message.orderId
        \o message.prevOrderId
        \o message.flags
        \o message.flags2
        \o message.price
        \o message.orderQty
        \o message.tradingSessionId
        \o message.clOrdLinkId
        \o message.complianceId

DecodeOrderReplaceResponseMessage(bytes) ==
    LET clOrdId == ReadBytes(bytes, 8) IN IF ~clOrdId.ok THEN Fail ELSE
    LET timestamp == ReadBytes(clOrdId.rest, 8) IN IF ~timestamp.ok THEN Fail ELSE
    LET orderId == ReadBytes(timestamp.rest, 8) IN IF ~orderId.ok THEN Fail ELSE
    LET prevOrderId == ReadBytes(orderId.rest, 8) IN IF ~prevOrderId.ok THEN Fail ELSE
    LET flags == ReadBytes(prevOrderId.rest, 8) IN IF ~flags.ok THEN Fail ELSE
    LET flags2 == ReadBytes(flags.rest, 8) IN IF ~flags2.ok THEN Fail ELSE
    LET price == ReadBytes(flags2.rest, 8) IN IF ~price.ok THEN Fail ELSE
    LET orderQty == ReadBytes(price.rest, 4) IN IF ~orderQty.ok THEN Fail ELSE
    LET tradingSessionId == ReadBytes(orderQty.rest, 4) IN IF ~tradingSessionId.ok THEN Fail ELSE
    LET clOrdLinkId == ReadBytes(tradingSessionId.rest, 4) IN IF ~clOrdLinkId.ok THEN Fail ELSE
    LET complianceId == ReadBytes(clOrdLinkId.rest, 1) IN IF ~complianceId.ok THEN Fail ELSE
    Ok([ clOrdId          |-> clOrdId.value,
         timestamp        |-> timestamp.value,
         orderId          |-> orderId.value,
         prevOrderId      |-> prevOrderId.value,
         flags            |-> flags.value,
         flags2           |-> flags2.value,
         price            |-> price.value,
         orderQty         |-> orderQty.value,
         tradingSessionId |-> tradingSessionId.value,
         clOrdLinkId      |-> clOrdLinkId.value,
         complianceId     |-> complianceId.value ], complianceId.rest)

ZeroOrderReplaceResponseMessage ==
    [ clOrdId          |-> [i \in 1 .. 8 |-> 0],
      timestamp        |-> [i \in 1 .. 8 |-> 0],
      orderId          |-> [i \in 1 .. 8 |-> 0],
      prevOrderId      |-> [i \in 1 .. 8 |-> 0],
      flags            |-> [i \in 1 .. 8 |-> 0],
      flags2           |-> [i \in 1 .. 8 |-> 0],
      price            |-> [i \in 1 .. 8 |-> 0],
      orderQty         |-> [i \in 1 .. 4 |-> 0],
      tradingSessionId |-> [i \in 1 .. 4 |-> 0],
      clOrdLinkId      |-> [i \in 1 .. 4 |-> 0],
      complianceId     |-> [i \in 1 .. 1 |-> 0] ]

(* Order Replace Response Message at zero, then each field in turn at the values it is checked at *)
CheckedOrderReplaceResponseMessage ==
    { ZeroOrderReplaceResponseMessage }
        \cup { [ZeroOrderReplaceResponseMessage EXCEPT !.clOrdId = one] : one \in Sample(8) }
        \cup { [ZeroOrderReplaceResponseMessage EXCEPT !.timestamp = one] : one \in Sample(8) }
        \cup { [ZeroOrderReplaceResponseMessage EXCEPT !.orderId = one] : one \in Sample(8) }
        \cup { [ZeroOrderReplaceResponseMessage EXCEPT !.prevOrderId = one] : one \in Sample(8) }
        \cup { [ZeroOrderReplaceResponseMessage EXCEPT !.flags = one] : one \in Sample(8) }
        \cup { [ZeroOrderReplaceResponseMessage EXCEPT !.flags2 = one] : one \in Sample(8) }
        \cup { [ZeroOrderReplaceResponseMessage EXCEPT !.price = one] : one \in Sample(8) }
        \cup { [ZeroOrderReplaceResponseMessage EXCEPT !.orderQty = one] : one \in Sample(4) }
        \cup { [ZeroOrderReplaceResponseMessage EXCEPT !.tradingSessionId = one] : one \in Sample(4) }
        \cup { [ZeroOrderReplaceResponseMessage EXCEPT !.clOrdLinkId = one] : one \in Sample(4) }
        \cup { [ZeroOrderReplaceResponseMessage EXCEPT !.complianceId = one] : one \in Sample(1) }

(***************************************************************************)
(* Order Mass Cancel Response Message: 20 bytes                            *)
(***************************************************************************)

OrderMassCancelResponseMessage ==
    [ clOrdId             : Sample(8),
      timestamp           : Sample(8),
      totalAffectedOrders : Sample(4) ]

EncodeOrderMassCancelResponseMessage(message) ==
    message.clOrdId
        \o message.timestamp
        \o message.totalAffectedOrders

DecodeOrderMassCancelResponseMessage(bytes) ==
    LET clOrdId == ReadBytes(bytes, 8) IN IF ~clOrdId.ok THEN Fail ELSE
    LET timestamp == ReadBytes(clOrdId.rest, 8) IN IF ~timestamp.ok THEN Fail ELSE
    LET totalAffectedOrders == ReadBytes(timestamp.rest, 4) IN IF ~totalAffectedOrders.ok THEN Fail ELSE
    Ok([ clOrdId             |-> clOrdId.value,
         timestamp           |-> timestamp.value,
         totalAffectedOrders |-> totalAffectedOrders.value ], totalAffectedOrders.rest)

ZeroOrderMassCancelResponseMessage ==
    [ clOrdId             |-> [i \in 1 .. 8 |-> 0],
      timestamp           |-> [i \in 1 .. 8 |-> 0],
      totalAffectedOrders |-> [i \in 1 .. 4 |-> 0] ]

(* Order Mass Cancel Response Message at zero, then each field in turn at the values it is checked at *)
CheckedOrderMassCancelResponseMessage ==
    { ZeroOrderMassCancelResponseMessage }
        \cup { [ZeroOrderMassCancelResponseMessage EXCEPT !.clOrdId = one] : one \in Sample(8) }
        \cup { [ZeroOrderMassCancelResponseMessage EXCEPT !.timestamp = one] : one \in Sample(8) }
        \cup { [ZeroOrderMassCancelResponseMessage EXCEPT !.totalAffectedOrders = one] : one \in Sample(4) }

(***************************************************************************)
(* Execution Single Report Message: 77 bytes                               *)
(***************************************************************************)

ExecutionSingleReportMessage ==
    [ clOrdId          : Sample(8),
      timestamp        : Sample(8),
      orderId          : Sample(8),
      trdMatchId       : Sample(8),
      flags            : Sample(8),
      flags2           : Sample(8),
      lastPx           : Sample(8),
      lastQty          : Sample(4),
      orderQty         : Sample(4),
      tradingSessionId : Sample(4),
      clOrdLinkId      : Sample(4),
      securityId       : Sample(4),
      side             : Sample(1) ]

EncodeExecutionSingleReportMessage(message) ==
    message.clOrdId
        \o message.timestamp
        \o message.orderId
        \o message.trdMatchId
        \o message.flags
        \o message.flags2
        \o message.lastPx
        \o message.lastQty
        \o message.orderQty
        \o message.tradingSessionId
        \o message.clOrdLinkId
        \o message.securityId
        \o message.side

DecodeExecutionSingleReportMessage(bytes) ==
    LET clOrdId == ReadBytes(bytes, 8) IN IF ~clOrdId.ok THEN Fail ELSE
    LET timestamp == ReadBytes(clOrdId.rest, 8) IN IF ~timestamp.ok THEN Fail ELSE
    LET orderId == ReadBytes(timestamp.rest, 8) IN IF ~orderId.ok THEN Fail ELSE
    LET trdMatchId == ReadBytes(orderId.rest, 8) IN IF ~trdMatchId.ok THEN Fail ELSE
    LET flags == ReadBytes(trdMatchId.rest, 8) IN IF ~flags.ok THEN Fail ELSE
    LET flags2 == ReadBytes(flags.rest, 8) IN IF ~flags2.ok THEN Fail ELSE
    LET lastPx == ReadBytes(flags2.rest, 8) IN IF ~lastPx.ok THEN Fail ELSE
    LET lastQty == ReadBytes(lastPx.rest, 4) IN IF ~lastQty.ok THEN Fail ELSE
    LET orderQty == ReadBytes(lastQty.rest, 4) IN IF ~orderQty.ok THEN Fail ELSE
    LET tradingSessionId == ReadBytes(orderQty.rest, 4) IN IF ~tradingSessionId.ok THEN Fail ELSE
    LET clOrdLinkId == ReadBytes(tradingSessionId.rest, 4) IN IF ~clOrdLinkId.ok THEN Fail ELSE
    LET securityId == ReadBytes(clOrdLinkId.rest, 4) IN IF ~securityId.ok THEN Fail ELSE
    LET side == ReadBytes(securityId.rest, 1) IN IF ~side.ok THEN Fail ELSE
    Ok([ clOrdId          |-> clOrdId.value,
         timestamp        |-> timestamp.value,
         orderId          |-> orderId.value,
         trdMatchId       |-> trdMatchId.value,
         flags            |-> flags.value,
         flags2           |-> flags2.value,
         lastPx           |-> lastPx.value,
         lastQty          |-> lastQty.value,
         orderQty         |-> orderQty.value,
         tradingSessionId |-> tradingSessionId.value,
         clOrdLinkId      |-> clOrdLinkId.value,
         securityId       |-> securityId.value,
         side             |-> side.value ], side.rest)

ZeroExecutionSingleReportMessage ==
    [ clOrdId          |-> [i \in 1 .. 8 |-> 0],
      timestamp        |-> [i \in 1 .. 8 |-> 0],
      orderId          |-> [i \in 1 .. 8 |-> 0],
      trdMatchId       |-> [i \in 1 .. 8 |-> 0],
      flags            |-> [i \in 1 .. 8 |-> 0],
      flags2           |-> [i \in 1 .. 8 |-> 0],
      lastPx           |-> [i \in 1 .. 8 |-> 0],
      lastQty          |-> [i \in 1 .. 4 |-> 0],
      orderQty         |-> [i \in 1 .. 4 |-> 0],
      tradingSessionId |-> [i \in 1 .. 4 |-> 0],
      clOrdLinkId      |-> [i \in 1 .. 4 |-> 0],
      securityId       |-> [i \in 1 .. 4 |-> 0],
      side             |-> [i \in 1 .. 1 |-> 0] ]

(* Execution Single Report Message at zero, then each field in turn at the values it is checked at *)
CheckedExecutionSingleReportMessage ==
    { ZeroExecutionSingleReportMessage }
        \cup { [ZeroExecutionSingleReportMessage EXCEPT !.clOrdId = one] : one \in Sample(8) }
        \cup { [ZeroExecutionSingleReportMessage EXCEPT !.timestamp = one] : one \in Sample(8) }
        \cup { [ZeroExecutionSingleReportMessage EXCEPT !.orderId = one] : one \in Sample(8) }
        \cup { [ZeroExecutionSingleReportMessage EXCEPT !.trdMatchId = one] : one \in Sample(8) }
        \cup { [ZeroExecutionSingleReportMessage EXCEPT !.flags = one] : one \in Sample(8) }
        \cup { [ZeroExecutionSingleReportMessage EXCEPT !.flags2 = one] : one \in Sample(8) }
        \cup { [ZeroExecutionSingleReportMessage EXCEPT !.lastPx = one] : one \in Sample(8) }
        \cup { [ZeroExecutionSingleReportMessage EXCEPT !.lastQty = one] : one \in Sample(4) }
        \cup { [ZeroExecutionSingleReportMessage EXCEPT !.orderQty = one] : one \in Sample(4) }
        \cup { [ZeroExecutionSingleReportMessage EXCEPT !.tradingSessionId = one] : one \in Sample(4) }
        \cup { [ZeroExecutionSingleReportMessage EXCEPT !.clOrdLinkId = one] : one \in Sample(4) }
        \cup { [ZeroExecutionSingleReportMessage EXCEPT !.securityId = one] : one \in Sample(4) }
        \cup { [ZeroExecutionSingleReportMessage EXCEPT !.side = one] : one \in Sample(1) }

(***************************************************************************)
(* Execution Multileg Report Message: 85 bytes                             *)
(***************************************************************************)

ExecutionMultilegReportMessage ==
    [ clOrdId          : Sample(8),
      timestamp        : Sample(8),
      orderId          : Sample(8),
      trdMatchId       : Sample(8),
      flags            : Sample(8),
      flags2           : Sample(8),
      lastPx           : Sample(8),
      legPrice         : Sample(8),
      lastQty          : Sample(4),
      orderQty         : Sample(4),
      tradingSessionId : Sample(4),
      clOrdLinkId      : Sample(4),
      securityId       : Sample(4),
      side             : Sample(1) ]

EncodeExecutionMultilegReportMessage(message) ==
    message.clOrdId
        \o message.timestamp
        \o message.orderId
        \o message.trdMatchId
        \o message.flags
        \o message.flags2
        \o message.lastPx
        \o message.legPrice
        \o message.lastQty
        \o message.orderQty
        \o message.tradingSessionId
        \o message.clOrdLinkId
        \o message.securityId
        \o message.side

DecodeExecutionMultilegReportMessage(bytes) ==
    LET clOrdId == ReadBytes(bytes, 8) IN IF ~clOrdId.ok THEN Fail ELSE
    LET timestamp == ReadBytes(clOrdId.rest, 8) IN IF ~timestamp.ok THEN Fail ELSE
    LET orderId == ReadBytes(timestamp.rest, 8) IN IF ~orderId.ok THEN Fail ELSE
    LET trdMatchId == ReadBytes(orderId.rest, 8) IN IF ~trdMatchId.ok THEN Fail ELSE
    LET flags == ReadBytes(trdMatchId.rest, 8) IN IF ~flags.ok THEN Fail ELSE
    LET flags2 == ReadBytes(flags.rest, 8) IN IF ~flags2.ok THEN Fail ELSE
    LET lastPx == ReadBytes(flags2.rest, 8) IN IF ~lastPx.ok THEN Fail ELSE
    LET legPrice == ReadBytes(lastPx.rest, 8) IN IF ~legPrice.ok THEN Fail ELSE
    LET lastQty == ReadBytes(legPrice.rest, 4) IN IF ~lastQty.ok THEN Fail ELSE
    LET orderQty == ReadBytes(lastQty.rest, 4) IN IF ~orderQty.ok THEN Fail ELSE
    LET tradingSessionId == ReadBytes(orderQty.rest, 4) IN IF ~tradingSessionId.ok THEN Fail ELSE
    LET clOrdLinkId == ReadBytes(tradingSessionId.rest, 4) IN IF ~clOrdLinkId.ok THEN Fail ELSE
    LET securityId == ReadBytes(clOrdLinkId.rest, 4) IN IF ~securityId.ok THEN Fail ELSE
    LET side == ReadBytes(securityId.rest, 1) IN IF ~side.ok THEN Fail ELSE
    Ok([ clOrdId          |-> clOrdId.value,
         timestamp        |-> timestamp.value,
         orderId          |-> orderId.value,
         trdMatchId       |-> trdMatchId.value,
         flags            |-> flags.value,
         flags2           |-> flags2.value,
         lastPx           |-> lastPx.value,
         legPrice         |-> legPrice.value,
         lastQty          |-> lastQty.value,
         orderQty         |-> orderQty.value,
         tradingSessionId |-> tradingSessionId.value,
         clOrdLinkId      |-> clOrdLinkId.value,
         securityId       |-> securityId.value,
         side             |-> side.value ], side.rest)

ZeroExecutionMultilegReportMessage ==
    [ clOrdId          |-> [i \in 1 .. 8 |-> 0],
      timestamp        |-> [i \in 1 .. 8 |-> 0],
      orderId          |-> [i \in 1 .. 8 |-> 0],
      trdMatchId       |-> [i \in 1 .. 8 |-> 0],
      flags            |-> [i \in 1 .. 8 |-> 0],
      flags2           |-> [i \in 1 .. 8 |-> 0],
      lastPx           |-> [i \in 1 .. 8 |-> 0],
      legPrice         |-> [i \in 1 .. 8 |-> 0],
      lastQty          |-> [i \in 1 .. 4 |-> 0],
      orderQty         |-> [i \in 1 .. 4 |-> 0],
      tradingSessionId |-> [i \in 1 .. 4 |-> 0],
      clOrdLinkId      |-> [i \in 1 .. 4 |-> 0],
      securityId       |-> [i \in 1 .. 4 |-> 0],
      side             |-> [i \in 1 .. 1 |-> 0] ]

(* Execution Multileg Report Message at zero, then each field in turn at the values it is checked at *)
CheckedExecutionMultilegReportMessage ==
    { ZeroExecutionMultilegReportMessage }
        \cup { [ZeroExecutionMultilegReportMessage EXCEPT !.clOrdId = one] : one \in Sample(8) }
        \cup { [ZeroExecutionMultilegReportMessage EXCEPT !.timestamp = one] : one \in Sample(8) }
        \cup { [ZeroExecutionMultilegReportMessage EXCEPT !.orderId = one] : one \in Sample(8) }
        \cup { [ZeroExecutionMultilegReportMessage EXCEPT !.trdMatchId = one] : one \in Sample(8) }
        \cup { [ZeroExecutionMultilegReportMessage EXCEPT !.flags = one] : one \in Sample(8) }
        \cup { [ZeroExecutionMultilegReportMessage EXCEPT !.flags2 = one] : one \in Sample(8) }
        \cup { [ZeroExecutionMultilegReportMessage EXCEPT !.lastPx = one] : one \in Sample(8) }
        \cup { [ZeroExecutionMultilegReportMessage EXCEPT !.legPrice = one] : one \in Sample(8) }
        \cup { [ZeroExecutionMultilegReportMessage EXCEPT !.lastQty = one] : one \in Sample(4) }
        \cup { [ZeroExecutionMultilegReportMessage EXCEPT !.orderQty = one] : one \in Sample(4) }
        \cup { [ZeroExecutionMultilegReportMessage EXCEPT !.tradingSessionId = one] : one \in Sample(4) }
        \cup { [ZeroExecutionMultilegReportMessage EXCEPT !.clOrdLinkId = one] : one \in Sample(4) }
        \cup { [ZeroExecutionMultilegReportMessage EXCEPT !.securityId = one] : one \in Sample(4) }
        \cup { [ZeroExecutionMultilegReportMessage EXCEPT !.side = one] : one \in Sample(1) }

(***************************************************************************)
(* Empty Book Message: 12 bytes                                            *)
(***************************************************************************)

EmptyBookMessage ==
    [ timestamp        : Sample(8),
      tradingSessionId : Sample(4) ]

EncodeEmptyBookMessage(message) ==
    message.timestamp
        \o message.tradingSessionId

DecodeEmptyBookMessage(bytes) ==
    LET timestamp == ReadBytes(bytes, 8) IN IF ~timestamp.ok THEN Fail ELSE
    LET tradingSessionId == ReadBytes(timestamp.rest, 4) IN IF ~tradingSessionId.ok THEN Fail ELSE
    Ok([ timestamp        |-> timestamp.value,
         tradingSessionId |-> tradingSessionId.value ], tradingSessionId.rest)

ZeroEmptyBookMessage ==
    [ timestamp        |-> [i \in 1 .. 8 |-> 0],
      tradingSessionId |-> [i \in 1 .. 4 |-> 0] ]

(* Empty Book Message at zero, then each field in turn at the values it is checked at *)
CheckedEmptyBookMessage ==
    { ZeroEmptyBookMessage }
        \cup { [ZeroEmptyBookMessage EXCEPT !.timestamp = one] : one \in Sample(8) }
        \cup { [ZeroEmptyBookMessage EXCEPT !.tradingSessionId = one] : one \in Sample(4) }

(***************************************************************************)
(* System Event Message: 21 bytes                                          *)
(***************************************************************************)

SystemEventMessage ==
    [ timestamp        : Sample(8),
      eventId          : Sample(8),
      tradingSessionId : Sample(4),
      tradSesEvent     : Sample(1) ]

EncodeSystemEventMessage(message) ==
    message.timestamp
        \o message.eventId
        \o message.tradingSessionId
        \o message.tradSesEvent

DecodeSystemEventMessage(bytes) ==
    LET timestamp == ReadBytes(bytes, 8) IN IF ~timestamp.ok THEN Fail ELSE
    LET eventId == ReadBytes(timestamp.rest, 8) IN IF ~eventId.ok THEN Fail ELSE
    LET tradingSessionId == ReadBytes(eventId.rest, 4) IN IF ~tradingSessionId.ok THEN Fail ELSE
    LET tradSesEvent == ReadBytes(tradingSessionId.rest, 1) IN IF ~tradSesEvent.ok THEN Fail ELSE
    Ok([ timestamp        |-> timestamp.value,
         eventId          |-> eventId.value,
         tradingSessionId |-> tradingSessionId.value,
         tradSesEvent     |-> tradSesEvent.value ], tradSesEvent.rest)

ZeroSystemEventMessage ==
    [ timestamp        |-> [i \in 1 .. 8 |-> 0],
      eventId          |-> [i \in 1 .. 8 |-> 0],
      tradingSessionId |-> [i \in 1 .. 4 |-> 0],
      tradSesEvent     |-> [i \in 1 .. 1 |-> 0] ]

(* System Event Message at zero, then each field in turn at the values it is checked at *)
CheckedSystemEventMessage ==
    { ZeroSystemEventMessage }
        \cup { [ZeroSystemEventMessage EXCEPT !.timestamp = one] : one \in Sample(8) }
        \cup { [ZeroSystemEventMessage EXCEPT !.eventId = one] : one \in Sample(8) }
        \cup { [ZeroSystemEventMessage EXCEPT !.tradingSessionId = one] : one \in Sample(4) }
        \cup { [ZeroSystemEventMessage EXCEPT !.tradSesEvent = one] : one \in Sample(1) }

(***************************************************************************)
(* Server Payload, selected by Template Id                                 *)
(***************************************************************************)

EstablishmentAckMessageCode == 5001  \* 0x1389
EstablishmentRejectMessageCode == 5002  \* 0x138a
TerminateMessageCode == 5003  \* 0x138b
RetransmissionMessageCode == 5005  \* 0x138d
SequenceMessageCode == 5006  \* 0x138e
FloodRejectMessageCode == 5007  \* 0x138f
SessionRejectMessageCode == 5008  \* 0x1390
BusinessMessageRejectMessageCode == 5009  \* 0x1391
NewOrderSingleResponseMessageCode == 7015  \* 0x1b67
NewOrderIcebergResponseMessageCode == 7016  \* 0x1b68
OrderCancelResponseMessageCode == 7017  \* 0x1b69
OrderReplaceResponseMessageCode == 7018  \* 0x1b6a
OrderMassCancelResponseMessageCode == 7007  \* 0x1b5f
ExecutionSingleReportMessageCode == 7019  \* 0x1b6b
ExecutionMultilegReportMessageCode == 7020  \* 0x1b6c
EmptyBookMessageCode == 7010  \* 0x1b62
SystemEventMessageCode == 7014  \* 0x1b66

ServerPayload ==
    [ tag : {EstablishmentAckMessageCode}, body : EstablishmentAckMessage ]
        \cup [ tag : {EstablishmentRejectMessageCode}, body : EstablishmentRejectMessage ]
        \cup [ tag : {TerminateMessageCode}, body : TerminateMessage ]
        \cup [ tag : {RetransmissionMessageCode}, body : RetransmissionMessage ]
        \cup [ tag : {SequenceMessageCode}, body : SequenceMessage ]
        \cup [ tag : {FloodRejectMessageCode}, body : FloodRejectMessage ]
        \cup [ tag : {SessionRejectMessageCode}, body : SessionRejectMessage ]
        \cup [ tag : {BusinessMessageRejectMessageCode}, body : BusinessMessageRejectMessage ]
        \cup [ tag : {NewOrderSingleResponseMessageCode}, body : NewOrderSingleResponseMessage ]
        \cup [ tag : {NewOrderIcebergResponseMessageCode}, body : NewOrderIcebergResponseMessage ]
        \cup [ tag : {OrderCancelResponseMessageCode}, body : OrderCancelResponseMessage ]
        \cup [ tag : {OrderReplaceResponseMessageCode}, body : OrderReplaceResponseMessage ]
        \cup [ tag : {OrderMassCancelResponseMessageCode}, body : OrderMassCancelResponseMessage ]
        \cup [ tag : {ExecutionSingleReportMessageCode}, body : ExecutionSingleReportMessage ]
        \cup [ tag : {ExecutionMultilegReportMessageCode}, body : ExecutionMultilegReportMessage ]
        \cup [ tag : {EmptyBookMessageCode}, body : EmptyBookMessage ]
        \cup [ tag : {SystemEventMessageCode}, body : SystemEventMessage ]

EncodeServerPayload(message) ==
    CASE message.tag = EstablishmentAckMessageCode -> EncodeEstablishmentAckMessage(message.body)
      [] message.tag = EstablishmentRejectMessageCode -> EncodeEstablishmentRejectMessage(message.body)
      [] message.tag = TerminateMessageCode -> EncodeTerminateMessage(message.body)
      [] message.tag = RetransmissionMessageCode -> EncodeRetransmissionMessage(message.body)
      [] message.tag = SequenceMessageCode -> EncodeSequenceMessage(message.body)
      [] message.tag = FloodRejectMessageCode -> EncodeFloodRejectMessage(message.body)
      [] message.tag = SessionRejectMessageCode -> EncodeSessionRejectMessage(message.body)
      [] message.tag = BusinessMessageRejectMessageCode -> EncodeBusinessMessageRejectMessage(message.body)
      [] message.tag = NewOrderSingleResponseMessageCode -> EncodeNewOrderSingleResponseMessage(message.body)
      [] message.tag = NewOrderIcebergResponseMessageCode -> EncodeNewOrderIcebergResponseMessage(message.body)
      [] message.tag = OrderCancelResponseMessageCode -> EncodeOrderCancelResponseMessage(message.body)
      [] message.tag = OrderReplaceResponseMessageCode -> EncodeOrderReplaceResponseMessage(message.body)
      [] message.tag = OrderMassCancelResponseMessageCode -> EncodeOrderMassCancelResponseMessage(message.body)
      [] message.tag = ExecutionSingleReportMessageCode -> EncodeExecutionSingleReportMessage(message.body)
      [] message.tag = ExecutionMultilegReportMessageCode -> EncodeExecutionMultilegReportMessage(message.body)
      [] message.tag = EmptyBookMessageCode -> EncodeEmptyBookMessage(message.body)
      [] message.tag = SystemEventMessageCode -> EncodeSystemEventMessage(message.body)

DecodeServerPayload(tag, bytes) ==
    LET read ==
            CASE tag = EstablishmentAckMessageCode -> DecodeEstablishmentAckMessage(bytes)
              [] tag = EstablishmentRejectMessageCode -> DecodeEstablishmentRejectMessage(bytes)
              [] tag = TerminateMessageCode -> DecodeTerminateMessage(bytes)
              [] tag = RetransmissionMessageCode -> DecodeRetransmissionMessage(bytes)
              [] tag = SequenceMessageCode -> DecodeSequenceMessage(bytes)
              [] tag = FloodRejectMessageCode -> DecodeFloodRejectMessage(bytes)
              [] tag = SessionRejectMessageCode -> DecodeSessionRejectMessage(bytes)
              [] tag = BusinessMessageRejectMessageCode -> DecodeBusinessMessageRejectMessage(bytes)
              [] tag = NewOrderSingleResponseMessageCode -> DecodeNewOrderSingleResponseMessage(bytes)
              [] tag = NewOrderIcebergResponseMessageCode -> DecodeNewOrderIcebergResponseMessage(bytes)
              [] tag = OrderCancelResponseMessageCode -> DecodeOrderCancelResponseMessage(bytes)
              [] tag = OrderReplaceResponseMessageCode -> DecodeOrderReplaceResponseMessage(bytes)
              [] tag = OrderMassCancelResponseMessageCode -> DecodeOrderMassCancelResponseMessage(bytes)
              [] tag = ExecutionSingleReportMessageCode -> DecodeExecutionSingleReportMessage(bytes)
              [] tag = ExecutionMultilegReportMessageCode -> DecodeExecutionMultilegReportMessage(bytes)
              [] tag = EmptyBookMessageCode -> DecodeEmptyBookMessage(bytes)
              [] tag = SystemEventMessageCode -> DecodeSystemEventMessage(bytes)
              [] OTHER -> Fail
    IN  IF ~read.ok THEN Fail ELSE Ok([tag |-> tag, body |-> read.value], read.rest)

ZeroServerPayload == [tag |-> EstablishmentAckMessageCode, body |-> ZeroEstablishmentAckMessage]

(* Each Server Payload in turn, at the values the message it names is checked at *)
CheckedServerPayload ==
    { [tag |-> EstablishmentAckMessageCode, body |-> one] : one \in CheckedEstablishmentAckMessage }
        \cup { [tag |-> EstablishmentRejectMessageCode, body |-> one] : one \in CheckedEstablishmentRejectMessage }
        \cup { [tag |-> TerminateMessageCode, body |-> one] : one \in CheckedTerminateMessage }
        \cup { [tag |-> RetransmissionMessageCode, body |-> one] : one \in CheckedRetransmissionMessage }
        \cup { [tag |-> SequenceMessageCode, body |-> one] : one \in CheckedSequenceMessage }
        \cup { [tag |-> FloodRejectMessageCode, body |-> one] : one \in CheckedFloodRejectMessage }
        \cup { [tag |-> SessionRejectMessageCode, body |-> one] : one \in CheckedSessionRejectMessage }
        \cup { [tag |-> BusinessMessageRejectMessageCode, body |-> one] : one \in CheckedBusinessMessageRejectMessage }
        \cup { [tag |-> NewOrderSingleResponseMessageCode, body |-> one] : one \in CheckedNewOrderSingleResponseMessage }
        \cup { [tag |-> NewOrderIcebergResponseMessageCode, body |-> one] : one \in CheckedNewOrderIcebergResponseMessage }
        \cup { [tag |-> OrderCancelResponseMessageCode, body |-> one] : one \in CheckedOrderCancelResponseMessage }
        \cup { [tag |-> OrderReplaceResponseMessageCode, body |-> one] : one \in CheckedOrderReplaceResponseMessage }
        \cup { [tag |-> OrderMassCancelResponseMessageCode, body |-> one] : one \in CheckedOrderMassCancelResponseMessage }
        \cup { [tag |-> ExecutionSingleReportMessageCode, body |-> one] : one \in CheckedExecutionSingleReportMessage }
        \cup { [tag |-> ExecutionMultilegReportMessageCode, body |-> one] : one \in CheckedExecutionMultilegReportMessage }
        \cup { [tag |-> EmptyBookMessageCode, body |-> one] : one \in CheckedEmptyBookMessage }
        \cup { [tag |-> SystemEventMessageCode, body |-> one] : one \in CheckedSystemEventMessage }

(***************************************************************************)
(* Server Message, framed by Block Length                                  *)
(***************************************************************************)

ServerMessage ==
    [ schemaId      : Sample(2),
      version       : Sample(2),
      serverPayload : ServerPayload ]

EncodeServerMessageBody(message) ==
    EncodeUIntLE(message.serverPayload.tag, 2)
        \o message.schemaId
        \o message.version
        \o EncodeServerPayload(message.serverPayload)

(* Block Length counts the bytes it frames, so it is written from them *)
EncodeServerMessage(message) ==
    LET body == EncodeServerMessageBody(message)
    IN  EncodeUIntLE(Len(body) - 6, 2) \o body

DecodeServerMessageBody(bytes) ==
    LET templateId == ReadUIntLE(bytes, 2) IN IF ~templateId.ok THEN Fail ELSE
    LET schemaId == ReadBytes(templateId.rest, 2) IN IF ~schemaId.ok THEN Fail ELSE
    LET version == ReadBytes(schemaId.rest, 2) IN IF ~version.ok THEN Fail ELSE
    LET serverPayload == DecodeServerPayload(templateId.value, version.rest) IN IF ~serverPayload.ok THEN Fail ELSE
    Ok([ schemaId      |-> schemaId.value,
         version       |-> version.value,
         serverPayload |-> serverPayload.value ], serverPayload.rest)

DecodeServerMessage(bytes) ==
    LET length == ReadUIntLE(bytes, 2) IN IF ~length.ok THEN Fail ELSE
    LET size == length.value + 6 IN
    IF size < 0 \/ Len(length.rest) < size THEN Fail ELSE
    LET framed == SubSeq(length.rest, 1, size)
        beyond == SubSeq(length.rest, size + 1, Len(length.rest))
        body   == DecodeServerMessageBody(framed)
    IN  IF ~body.ok \/ body.rest # << >> THEN Fail ELSE
    Ok(body.value, beyond)

ZeroServerMessage ==
    [ schemaId      |-> [i \in 1 .. 2 |-> 0],
      version       |-> [i \in 1 .. 2 |-> 0],
      serverPayload |-> ZeroServerPayload ]

(* Server Message at zero, then each field in turn at the values it is checked at *)
CheckedServerMessage ==
    { ZeroServerMessage }
        \cup { [ZeroServerMessage EXCEPT !.schemaId = one] : one \in Sample(2) }
        \cup { [ZeroServerMessage EXCEPT !.version = one] : one \in Sample(2) }
        \cup { [ZeroServerMessage EXCEPT !.serverPayload = one] : one \in CheckedServerPayload }

(* A run of Server Message, written one after another *)
RECURSIVE EncodeServerMessageList(_)
EncodeServerMessageList(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeServerMessage(Head(messages)) \o EncodeServerMessageList(Tail(messages))

(* As many Server Message as the bytes hold, which is what its payload rule states. *)
(* Each one takes bytes off the reader, so the run ends where the data does. *)
RECURSIVE ReadServerMessageAll(_)
ReadServerMessageAll(bytes) ==
    IF bytes = << >>
    THEN Ok(<< >>, << >>)
    ELSE LET one == DecodeServerMessage(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadServerMessageAll(one.rest)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Server Message of each kind, for the lists that carry them *)
OneServerMessage ==
    { [ZeroServerMessage EXCEPT !.serverPayload = [tag |-> EstablishmentAckMessageCode, body |-> ZeroEstablishmentAckMessage]],
      [ZeroServerMessage EXCEPT !.serverPayload = [tag |-> EstablishmentRejectMessageCode, body |-> ZeroEstablishmentRejectMessage]],
      [ZeroServerMessage EXCEPT !.serverPayload = [tag |-> TerminateMessageCode, body |-> ZeroTerminateMessage]],
      [ZeroServerMessage EXCEPT !.serverPayload = [tag |-> RetransmissionMessageCode, body |-> ZeroRetransmissionMessage]],
      [ZeroServerMessage EXCEPT !.serverPayload = [tag |-> SequenceMessageCode, body |-> ZeroSequenceMessage]],
      [ZeroServerMessage EXCEPT !.serverPayload = [tag |-> FloodRejectMessageCode, body |-> ZeroFloodRejectMessage]],
      [ZeroServerMessage EXCEPT !.serverPayload = [tag |-> SessionRejectMessageCode, body |-> ZeroSessionRejectMessage]],
      [ZeroServerMessage EXCEPT !.serverPayload = [tag |-> BusinessMessageRejectMessageCode, body |-> ZeroBusinessMessageRejectMessage]],
      [ZeroServerMessage EXCEPT !.serverPayload = [tag |-> NewOrderSingleResponseMessageCode, body |-> ZeroNewOrderSingleResponseMessage]],
      [ZeroServerMessage EXCEPT !.serverPayload = [tag |-> NewOrderIcebergResponseMessageCode, body |-> ZeroNewOrderIcebergResponseMessage]],
      [ZeroServerMessage EXCEPT !.serverPayload = [tag |-> OrderCancelResponseMessageCode, body |-> ZeroOrderCancelResponseMessage]],
      [ZeroServerMessage EXCEPT !.serverPayload = [tag |-> OrderReplaceResponseMessageCode, body |-> ZeroOrderReplaceResponseMessage]],
      [ZeroServerMessage EXCEPT !.serverPayload = [tag |-> OrderMassCancelResponseMessageCode, body |-> ZeroOrderMassCancelResponseMessage]],
      [ZeroServerMessage EXCEPT !.serverPayload = [tag |-> ExecutionSingleReportMessageCode, body |-> ZeroExecutionSingleReportMessage]],
      [ZeroServerMessage EXCEPT !.serverPayload = [tag |-> ExecutionMultilegReportMessageCode, body |-> ZeroExecutionMultilegReportMessage]],
      [ZeroServerMessage EXCEPT !.serverPayload = [tag |-> EmptyBookMessageCode, body |-> ZeroEmptyBookMessage]],
      [ZeroServerMessage EXCEPT !.serverPayload = [tag |-> SystemEventMessageCode, body |-> ZeroSystemEventMessage]] }

(***************************************************************************)
(* Server Packet                                                           *)
(***************************************************************************)

ServerPacket ==
    [ serverMessage : SampleLists(OneServerMessage) ]

EncodeServerPacket(message) ==
    EncodeServerMessageList(message.serverMessage)

DecodeServerPacket(bytes) ==
    LET serverMessage == ReadServerMessageAll(bytes) IN IF ~serverMessage.ok THEN Fail ELSE
    Ok([ serverMessage |-> serverMessage.value ], serverMessage.rest)

ZeroServerPacket ==
    [ serverMessage |-> << >> ]

(* Server Packet at zero, then each field in turn at the values it is checked at *)
CheckedServerPacket ==
    { ZeroServerPacket }
        \cup { [ZeroServerPacket EXCEPT !.serverMessage = one] : one \in SampleLists(OneServerMessage) }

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

(* Every Establishment Ack Message decodes back to what was encoded, and leaves nothing over *)
RoundTripEstablishmentAckMessage ==
    \A message \in CheckedEstablishmentAckMessage :
        LET read == DecodeEstablishmentAckMessage(EncodeEstablishmentAckMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Establishment Reject Message decodes back to what was encoded, and leaves nothing over *)
RoundTripEstablishmentRejectMessage ==
    \A message \in CheckedEstablishmentRejectMessage :
        LET read == DecodeEstablishmentRejectMessage(EncodeEstablishmentRejectMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Terminate Message decodes back to what was encoded, and leaves nothing over *)
RoundTripTerminateMessage ==
    \A message \in CheckedTerminateMessage :
        LET read == DecodeTerminateMessage(EncodeTerminateMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Retransmission Message decodes back to what was encoded, and leaves nothing over *)
RoundTripRetransmissionMessage ==
    \A message \in CheckedRetransmissionMessage :
        LET read == DecodeRetransmissionMessage(EncodeRetransmissionMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Sequence Message decodes back to what was encoded, and leaves nothing over *)
RoundTripSequenceMessage ==
    \A message \in CheckedSequenceMessage :
        LET read == DecodeSequenceMessage(EncodeSequenceMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Flood Reject Message decodes back to what was encoded, and leaves nothing over *)
RoundTripFloodRejectMessage ==
    \A message \in CheckedFloodRejectMessage :
        LET read == DecodeFloodRejectMessage(EncodeFloodRejectMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Session Reject Message decodes back to what was encoded, and leaves nothing over *)
RoundTripSessionRejectMessage ==
    \A message \in CheckedSessionRejectMessage :
        LET read == DecodeSessionRejectMessage(EncodeSessionRejectMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Business Message Reject Message decodes back to what was encoded, and leaves nothing over *)
RoundTripBusinessMessageRejectMessage ==
    \A message \in CheckedBusinessMessageRejectMessage :
        LET read == DecodeBusinessMessageRejectMessage(EncodeBusinessMessageRejectMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every New Order Single Response Message decodes back to what was encoded, and leaves nothing over *)
RoundTripNewOrderSingleResponseMessage ==
    \A message \in CheckedNewOrderSingleResponseMessage :
        LET read == DecodeNewOrderSingleResponseMessage(EncodeNewOrderSingleResponseMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every New Order Iceberg Response Message decodes back to what was encoded, and leaves nothing over *)
RoundTripNewOrderIcebergResponseMessage ==
    \A message \in CheckedNewOrderIcebergResponseMessage :
        LET read == DecodeNewOrderIcebergResponseMessage(EncodeNewOrderIcebergResponseMessage(message))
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

(* Every Order Replace Response Message decodes back to what was encoded, and leaves nothing over *)
RoundTripOrderReplaceResponseMessage ==
    \A message \in CheckedOrderReplaceResponseMessage :
        LET read == DecodeOrderReplaceResponseMessage(EncodeOrderReplaceResponseMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Order Mass Cancel Response Message decodes back to what was encoded, and leaves nothing over *)
RoundTripOrderMassCancelResponseMessage ==
    \A message \in CheckedOrderMassCancelResponseMessage :
        LET read == DecodeOrderMassCancelResponseMessage(EncodeOrderMassCancelResponseMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Execution Single Report Message decodes back to what was encoded, and leaves nothing over *)
RoundTripExecutionSingleReportMessage ==
    \A message \in CheckedExecutionSingleReportMessage :
        LET read == DecodeExecutionSingleReportMessage(EncodeExecutionSingleReportMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Execution Multileg Report Message decodes back to what was encoded, and leaves nothing over *)
RoundTripExecutionMultilegReportMessage ==
    \A message \in CheckedExecutionMultilegReportMessage :
        LET read == DecodeExecutionMultilegReportMessage(EncodeExecutionMultilegReportMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Empty Book Message decodes back to what was encoded, and leaves nothing over *)
RoundTripEmptyBookMessage ==
    \A message \in CheckedEmptyBookMessage :
        LET read == DecodeEmptyBookMessage(EncodeEmptyBookMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every System Event Message decodes back to what was encoded, and leaves nothing over *)
RoundTripSystemEventMessage ==
    \A message \in CheckedSystemEventMessage :
        LET read == DecodeSystemEventMessage(EncodeSystemEventMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Server Message decodes back to what was encoded, and leaves nothing over *)
RoundTripServerMessage ==
    \A message \in CheckedServerMessage :
        LET read == DecodeServerMessage(EncodeServerMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Server Packet decodes back to what was encoded, and leaves nothing over *)
RoundTripServerPacket ==
    \A message \in CheckedServerPacket :
        LET read == DecodeServerPacket(EncodeServerPacket(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* A Server Payload is selected by the Template Id it is written under *)
SelectsServerPayload ==
    \A message \in CheckedServerPayload :
        LET sent == EncodeServerPayload(message)
            read == DecodeServerPayload(message.tag, sent)
        IN  read.ok /\ read.value.tag = message.tag

(* Block Length is written from the bytes it frames *)
FramesServerMessage ==
    \A message \in CheckedServerMessage :
        LET bytes == EncodeServerMessage(message)
        IN  DecodeUIntLE(SubSeq(bytes, 1, 2)) = Len(bytes) - 8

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

(* Establishment Ack Message laid out: what each field holds, and the bytes the model sends it as *)
LaidEstablishmentAckMessage ==
    << [ value |-> [ requestTimestamp  |-> Placed(1, 8),
                     keepaliveInterval |-> Placed(9, 4),
                     nextSeqNo         |-> Placed(13, 8) ],
         sent  |-> Placed(1, 20) ] >>

(* Establishment Ack Message writes every byte where the model places it, and reads it from there *)
LayoutEstablishmentAckMessage ==
    \A at \in DOMAIN LaidEstablishmentAckMessage :
        LET laid == LaidEstablishmentAckMessage[at]
            read == DecodeEstablishmentAckMessage(laid.sent)
        IN  /\ EncodeEstablishmentAckMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Establishment Reject Message laid out: what each field holds, and the bytes the model sends it as *)
LaidEstablishmentRejectMessage ==
    << [ value |-> [ requestTimestamp        |-> Placed(1, 8),
                     establishmentRejectCode |-> Placed(9, 1) ],
         sent  |-> Placed(1, 9) ] >>

(* Establishment Reject Message writes every byte where the model places it, and reads it from there *)
LayoutEstablishmentRejectMessage ==
    \A at \in DOMAIN LaidEstablishmentRejectMessage :
        LET laid == LaidEstablishmentRejectMessage[at]
            read == DecodeEstablishmentRejectMessage(laid.sent)
        IN  /\ EncodeEstablishmentRejectMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Terminate Message laid out: what each field holds, and the bytes the model sends it as *)
LaidTerminateMessage ==
    << [ value |-> [ terminationCode |-> Placed(1, 1) ],
         sent  |-> Placed(1, 1) ] >>

(* Terminate Message writes every byte where the model places it, and reads it from there *)
LayoutTerminateMessage ==
    \A at \in DOMAIN LaidTerminateMessage :
        LET laid == LaidTerminateMessage[at]
            read == DecodeTerminateMessage(laid.sent)
        IN  /\ EncodeTerminateMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Retransmission Message laid out: what each field holds, and the bytes the model sends it as *)
LaidRetransmissionMessage ==
    << [ value |-> [ nextSeqNo        |-> Placed(1, 8),
                     requestTimestamp |-> Placed(9, 8),
                     count            |-> Placed(17, 4) ],
         sent  |-> Placed(1, 20) ] >>

(* Retransmission Message writes every byte where the model places it, and reads it from there *)
LayoutRetransmissionMessage ==
    \A at \in DOMAIN LaidRetransmissionMessage :
        LET laid == LaidRetransmissionMessage[at]
            read == DecodeRetransmissionMessage(laid.sent)
        IN  /\ EncodeRetransmissionMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Sequence Message laid out: what each field holds, and the bytes the model sends it as *)
LaidSequenceMessage ==
    << [ value |-> [ nextSeqNo |-> Placed(1, 8) ],
         sent  |-> Placed(1, 8) ] >>

(* Sequence Message writes every byte where the model places it, and reads it from there *)
LayoutSequenceMessage ==
    \A at \in DOMAIN LaidSequenceMessage :
        LET laid == LaidSequenceMessage[at]
            read == DecodeSequenceMessage(laid.sent)
        IN  /\ EncodeSequenceMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Flood Reject Message laid out: what each field holds, and the bytes the model sends it as *)
LaidFloodRejectMessage ==
    << [ value |-> [ clOrdId       |-> Placed(1, 8),
                     queueSize     |-> Placed(9, 4),
                     penaltyRemain |-> Placed(13, 4) ],
         sent  |-> Placed(1, 16) ] >>

(* Flood Reject Message writes every byte where the model places it, and reads it from there *)
LayoutFloodRejectMessage ==
    \A at \in DOMAIN LaidFloodRejectMessage :
        LET laid == LaidFloodRejectMessage[at]
            read == DecodeFloodRejectMessage(laid.sent)
        IN  /\ EncodeFloodRejectMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Session Reject Message laid out: what each field holds, and the bytes the model sends it as *)
LaidSessionRejectMessage ==
    << [ value |-> [ clOrdId             |-> Placed(1, 8),
                     refTagId            |-> Placed(9, 4),
                     sessionRejectReason |-> Placed(13, 1) ],
         sent  |-> Placed(1, 13) ] >>

(* Session Reject Message writes every byte where the model places it, and reads it from there *)
LayoutSessionRejectMessage ==
    \A at \in DOMAIN LaidSessionRejectMessage :
        LET laid == LaidSessionRejectMessage[at]
            read == DecodeSessionRejectMessage(laid.sent)
        IN  /\ EncodeSessionRejectMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Business Message Reject Message laid out: what each field holds, and the bytes the model sends it as *)
LaidBusinessMessageRejectMessage ==
    << [ value |-> [ clOrdId      |-> Placed(1, 8),
                     timestamp    |-> Placed(9, 8),
                     ordRejReason |-> Placed(17, 4) ],
         sent  |-> Placed(1, 20) ] >>

(* Business Message Reject Message writes every byte where the model places it, and reads it from there *)
LayoutBusinessMessageRejectMessage ==
    \A at \in DOMAIN LaidBusinessMessageRejectMessage :
        LET laid == LaidBusinessMessageRejectMessage[at]
            read == DecodeBusinessMessageRejectMessage(laid.sent)
        IN  /\ EncodeBusinessMessageRejectMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* New Order Single Response Message laid out: what each field holds, and the bytes the model sends it as *)
LaidNewOrderSingleResponseMessage ==
    << [ value |-> [ clOrdId          |-> Placed(1, 8),
                     timestamp        |-> Placed(9, 8),
                     expireDate       |-> Placed(17, 8),
                     orderId          |-> Placed(25, 8),
                     flags            |-> Placed(33, 8),
                     flags2           |-> Placed(41, 8),
                     price            |-> Placed(49, 8),
                     securityId       |-> Placed(57, 4),
                     orderQty         |-> Placed(61, 4),
                     tradingSessionId |-> Placed(65, 4),
                     clOrdLinkId      |-> Placed(69, 4),
                     side             |-> Placed(73, 1),
                     complianceId     |-> Placed(74, 1) ],
         sent  |-> Placed(1, 74) ] >>

(* New Order Single Response Message writes every byte where the model places it, and reads it from there *)
LayoutNewOrderSingleResponseMessage ==
    \A at \in DOMAIN LaidNewOrderSingleResponseMessage :
        LET laid == LaidNewOrderSingleResponseMessage[at]
            read == DecodeNewOrderSingleResponseMessage(laid.sent)
        IN  /\ EncodeNewOrderSingleResponseMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* New Order Iceberg Response Message laid out: what each field holds, and the bytes the model sends it as *)
LaidNewOrderIcebergResponseMessage ==
    << [ value |-> [ clOrdId            |-> Placed(1, 8),
                     timestamp          |-> Placed(9, 8),
                     expireDate         |-> Placed(17, 8),
                     orderId            |-> Placed(25, 8),
                     displayOrderId     |-> Placed(33, 8),
                     flags              |-> Placed(41, 8),
                     flags2             |-> Placed(49, 8),
                     price              |-> Placed(57, 8),
                     securityId         |-> Placed(65, 4),
                     orderQty           |-> Placed(69, 4),
                     displayQty         |-> Placed(73, 4),
                     displayVarianceQty |-> Placed(77, 4),
                     tradingSessionId   |-> Placed(81, 4),
                     clOrdLinkId        |-> Placed(85, 4),
                     side               |-> Placed(89, 1),
                     complianceId       |-> Placed(90, 1) ],
         sent  |-> Placed(1, 90) ] >>

(* New Order Iceberg Response Message writes every byte where the model places it, and reads it from there *)
LayoutNewOrderIcebergResponseMessage ==
    \A at \in DOMAIN LaidNewOrderIcebergResponseMessage :
        LET laid == LaidNewOrderIcebergResponseMessage[at]
            read == DecodeNewOrderIcebergResponseMessage(laid.sent)
        IN  /\ EncodeNewOrderIcebergResponseMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Order Cancel Response Message laid out: what each field holds, and the bytes the model sends it as *)
LaidOrderCancelResponseMessage ==
    << [ value |-> [ clOrdId          |-> Placed(1, 8),
                     timestamp        |-> Placed(9, 8),
                     orderId          |-> Placed(17, 8),
                     flags            |-> Placed(25, 8),
                     flags2           |-> Placed(33, 8),
                     orderQty         |-> Placed(41, 4),
                     tradingSessionId |-> Placed(45, 4),
                     clOrdLinkId      |-> Placed(49, 4) ],
         sent  |-> Placed(1, 52) ] >>

(* Order Cancel Response Message writes every byte where the model places it, and reads it from there *)
LayoutOrderCancelResponseMessage ==
    \A at \in DOMAIN LaidOrderCancelResponseMessage :
        LET laid == LaidOrderCancelResponseMessage[at]
            read == DecodeOrderCancelResponseMessage(laid.sent)
        IN  /\ EncodeOrderCancelResponseMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Order Replace Response Message laid out: what each field holds, and the bytes the model sends it as *)
LaidOrderReplaceResponseMessage ==
    << [ value |-> [ clOrdId          |-> Placed(1, 8),
                     timestamp        |-> Placed(9, 8),
                     orderId          |-> Placed(17, 8),
                     prevOrderId      |-> Placed(25, 8),
                     flags            |-> Placed(33, 8),
                     flags2           |-> Placed(41, 8),
                     price            |-> Placed(49, 8),
                     orderQty         |-> Placed(57, 4),
                     tradingSessionId |-> Placed(61, 4),
                     clOrdLinkId      |-> Placed(65, 4),
                     complianceId     |-> Placed(69, 1) ],
         sent  |-> Placed(1, 69) ] >>

(* Order Replace Response Message writes every byte where the model places it, and reads it from there *)
LayoutOrderReplaceResponseMessage ==
    \A at \in DOMAIN LaidOrderReplaceResponseMessage :
        LET laid == LaidOrderReplaceResponseMessage[at]
            read == DecodeOrderReplaceResponseMessage(laid.sent)
        IN  /\ EncodeOrderReplaceResponseMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Order Mass Cancel Response Message laid out: what each field holds, and the bytes the model sends it as *)
LaidOrderMassCancelResponseMessage ==
    << [ value |-> [ clOrdId             |-> Placed(1, 8),
                     timestamp           |-> Placed(9, 8),
                     totalAffectedOrders |-> Placed(17, 4) ],
         sent  |-> Placed(1, 20) ] >>

(* Order Mass Cancel Response Message writes every byte where the model places it, and reads it from there *)
LayoutOrderMassCancelResponseMessage ==
    \A at \in DOMAIN LaidOrderMassCancelResponseMessage :
        LET laid == LaidOrderMassCancelResponseMessage[at]
            read == DecodeOrderMassCancelResponseMessage(laid.sent)
        IN  /\ EncodeOrderMassCancelResponseMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Execution Single Report Message laid out: what each field holds, and the bytes the model sends it as *)
LaidExecutionSingleReportMessage ==
    << [ value |-> [ clOrdId          |-> Placed(1, 8),
                     timestamp        |-> Placed(9, 8),
                     orderId          |-> Placed(17, 8),
                     trdMatchId       |-> Placed(25, 8),
                     flags            |-> Placed(33, 8),
                     flags2           |-> Placed(41, 8),
                     lastPx           |-> Placed(49, 8),
                     lastQty          |-> Placed(57, 4),
                     orderQty         |-> Placed(61, 4),
                     tradingSessionId |-> Placed(65, 4),
                     clOrdLinkId      |-> Placed(69, 4),
                     securityId       |-> Placed(73, 4),
                     side             |-> Placed(77, 1) ],
         sent  |-> Placed(1, 77) ] >>

(* Execution Single Report Message writes every byte where the model places it, and reads it from there *)
LayoutExecutionSingleReportMessage ==
    \A at \in DOMAIN LaidExecutionSingleReportMessage :
        LET laid == LaidExecutionSingleReportMessage[at]
            read == DecodeExecutionSingleReportMessage(laid.sent)
        IN  /\ EncodeExecutionSingleReportMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Execution Multileg Report Message laid out: what each field holds, and the bytes the model sends it as *)
LaidExecutionMultilegReportMessage ==
    << [ value |-> [ clOrdId          |-> Placed(1, 8),
                     timestamp        |-> Placed(9, 8),
                     orderId          |-> Placed(17, 8),
                     trdMatchId       |-> Placed(25, 8),
                     flags            |-> Placed(33, 8),
                     flags2           |-> Placed(41, 8),
                     lastPx           |-> Placed(49, 8),
                     legPrice         |-> Placed(57, 8),
                     lastQty          |-> Placed(65, 4),
                     orderQty         |-> Placed(69, 4),
                     tradingSessionId |-> Placed(73, 4),
                     clOrdLinkId      |-> Placed(77, 4),
                     securityId       |-> Placed(81, 4),
                     side             |-> Placed(85, 1) ],
         sent  |-> Placed(1, 85) ] >>

(* Execution Multileg Report Message writes every byte where the model places it, and reads it from there *)
LayoutExecutionMultilegReportMessage ==
    \A at \in DOMAIN LaidExecutionMultilegReportMessage :
        LET laid == LaidExecutionMultilegReportMessage[at]
            read == DecodeExecutionMultilegReportMessage(laid.sent)
        IN  /\ EncodeExecutionMultilegReportMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Empty Book Message laid out: what each field holds, and the bytes the model sends it as *)
LaidEmptyBookMessage ==
    << [ value |-> [ timestamp        |-> Placed(1, 8),
                     tradingSessionId |-> Placed(9, 4) ],
         sent  |-> Placed(1, 12) ] >>

(* Empty Book Message writes every byte where the model places it, and reads it from there *)
LayoutEmptyBookMessage ==
    \A at \in DOMAIN LaidEmptyBookMessage :
        LET laid == LaidEmptyBookMessage[at]
            read == DecodeEmptyBookMessage(laid.sent)
        IN  /\ EncodeEmptyBookMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* System Event Message laid out: what each field holds, and the bytes the model sends it as *)
LaidSystemEventMessage ==
    << [ value |-> [ timestamp        |-> Placed(1, 8),
                     eventId          |-> Placed(9, 8),
                     tradingSessionId |-> Placed(17, 4),
                     tradSesEvent     |-> Placed(21, 1) ],
         sent  |-> Placed(1, 21) ] >>

(* System Event Message writes every byte where the model places it, and reads it from there *)
LayoutSystemEventMessage ==
    \A at \in DOMAIN LaidSystemEventMessage :
        LET laid == LaidSystemEventMessage[at]
            read == DecodeSystemEventMessage(laid.sent)
        IN  /\ EncodeSystemEventMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Server Message laid out: what each field holds, and the bytes the model sends it as *)
LaidServerMessage ==
    LET first ==
            [ schemaId      |-> Placed(5, 2),
              version       |-> Placed(7, 2),
              serverPayload |-> [tag |-> EstablishmentAckMessageCode, body |-> LaidEstablishmentAckMessage[1].value] ]
    IN
    << [ value |-> first,
         sent  |-> <<20, 0, 137, 19>> \o Placed(5, 4) \o LaidEstablishmentAckMessage[1].sent ],
       [ value |-> [first EXCEPT !.serverPayload = [tag |-> EstablishmentRejectMessageCode, body |-> LaidEstablishmentRejectMessage[1].value]],
         sent  |-> <<9, 0, 138, 19>> \o Placed(5, 4) \o LaidEstablishmentRejectMessage[1].sent ],
       [ value |-> [first EXCEPT !.serverPayload = [tag |-> TerminateMessageCode, body |-> LaidTerminateMessage[1].value]],
         sent  |-> <<1, 0, 139, 19>> \o Placed(5, 4) \o LaidTerminateMessage[1].sent ],
       [ value |-> [first EXCEPT !.serverPayload = [tag |-> RetransmissionMessageCode, body |-> LaidRetransmissionMessage[1].value]],
         sent  |-> <<20, 0, 141, 19>> \o Placed(5, 4) \o LaidRetransmissionMessage[1].sent ],
       [ value |-> [first EXCEPT !.serverPayload = [tag |-> SequenceMessageCode, body |-> LaidSequenceMessage[1].value]],
         sent  |-> <<8, 0, 142, 19>> \o Placed(5, 4) \o LaidSequenceMessage[1].sent ],
       [ value |-> [first EXCEPT !.serverPayload = [tag |-> FloodRejectMessageCode, body |-> LaidFloodRejectMessage[1].value]],
         sent  |-> <<16, 0, 143, 19>> \o Placed(5, 4) \o LaidFloodRejectMessage[1].sent ],
       [ value |-> [first EXCEPT !.serverPayload = [tag |-> SessionRejectMessageCode, body |-> LaidSessionRejectMessage[1].value]],
         sent  |-> <<13, 0, 144, 19>> \o Placed(5, 4) \o LaidSessionRejectMessage[1].sent ],
       [ value |-> [first EXCEPT !.serverPayload = [tag |-> BusinessMessageRejectMessageCode, body |-> LaidBusinessMessageRejectMessage[1].value]],
         sent  |-> <<20, 0, 145, 19>> \o Placed(5, 4) \o LaidBusinessMessageRejectMessage[1].sent ],
       [ value |-> [first EXCEPT !.serverPayload = [tag |-> NewOrderSingleResponseMessageCode, body |-> LaidNewOrderSingleResponseMessage[1].value]],
         sent  |-> <<74, 0, 103, 27>> \o Placed(5, 4) \o LaidNewOrderSingleResponseMessage[1].sent ],
       [ value |-> [first EXCEPT !.serverPayload = [tag |-> NewOrderIcebergResponseMessageCode, body |-> LaidNewOrderIcebergResponseMessage[1].value]],
         sent  |-> <<90, 0, 104, 27>> \o Placed(5, 4) \o LaidNewOrderIcebergResponseMessage[1].sent ],
       [ value |-> [first EXCEPT !.serverPayload = [tag |-> OrderCancelResponseMessageCode, body |-> LaidOrderCancelResponseMessage[1].value]],
         sent  |-> <<52, 0, 105, 27>> \o Placed(5, 4) \o LaidOrderCancelResponseMessage[1].sent ],
       [ value |-> [first EXCEPT !.serverPayload = [tag |-> OrderReplaceResponseMessageCode, body |-> LaidOrderReplaceResponseMessage[1].value]],
         sent  |-> <<69, 0, 106, 27>> \o Placed(5, 4) \o LaidOrderReplaceResponseMessage[1].sent ],
       [ value |-> [first EXCEPT !.serverPayload = [tag |-> OrderMassCancelResponseMessageCode, body |-> LaidOrderMassCancelResponseMessage[1].value]],
         sent  |-> <<20, 0, 95, 27>> \o Placed(5, 4) \o LaidOrderMassCancelResponseMessage[1].sent ],
       [ value |-> [first EXCEPT !.serverPayload = [tag |-> ExecutionSingleReportMessageCode, body |-> LaidExecutionSingleReportMessage[1].value]],
         sent  |-> <<77, 0, 107, 27>> \o Placed(5, 4) \o LaidExecutionSingleReportMessage[1].sent ],
       [ value |-> [first EXCEPT !.serverPayload = [tag |-> ExecutionMultilegReportMessageCode, body |-> LaidExecutionMultilegReportMessage[1].value]],
         sent  |-> <<85, 0, 108, 27>> \o Placed(5, 4) \o LaidExecutionMultilegReportMessage[1].sent ],
       [ value |-> [first EXCEPT !.serverPayload = [tag |-> EmptyBookMessageCode, body |-> LaidEmptyBookMessage[1].value]],
         sent  |-> <<12, 0, 98, 27>> \o Placed(5, 4) \o LaidEmptyBookMessage[1].sent ],
       [ value |-> [first EXCEPT !.serverPayload = [tag |-> SystemEventMessageCode, body |-> LaidSystemEventMessage[1].value]],
         sent  |-> <<21, 0, 102, 27>> \o Placed(5, 4) \o LaidSystemEventMessage[1].sent ] >>

(* Server Message writes every byte where the model places it, and reads it from there *)
LayoutServerMessage ==
    \A at \in DOMAIN LaidServerMessage :
        LET laid == LaidServerMessage[at]
            read == DecodeServerMessage(laid.sent)
        IN  /\ EncodeServerMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Server Packet laid out: what each field holds, and the bytes the model sends it as *)
LaidServerPacket ==
    << [ value |-> [ serverMessage |-> <<LaidServerMessage[1].value, LaidServerMessage[2].value>> ],
         sent  |-> LaidServerMessage[1].sent \o LaidServerMessage[2].sent ] >>

(* Server Packet writes every byte where the model places it, and reads it from there *)
LayoutServerPacket ==
    \A at \in DOMAIN LaidServerPacket :
        LET laid == LaidServerPacket[at]
            read == DecodeServerPacket(laid.sent)
        IN  /\ EncodeServerPacket(laid.value) = laid.sent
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

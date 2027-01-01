--------------- MODULE Moex_Asts_InstrumentDefinitions_v1_13 ---------------
(***************************************************************************)
(* Moscow Exchange SIMBA ASTS Instrument Definitions v1.13                 *)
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
(* Note: Message is of no one width: each is read by its own fields, and   *)
(* since every reading of it takes at least 8 bytes off the reader the run *)
(* ends where the data does.                                               *)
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
(* Market Data Packet Header: 16 bytes                                     *)
(***************************************************************************)

MarketDataPacketHeader ==
    [ msgSeqNum   : Sample(4),
      msgSize     : Sample(2),
      msgFlags    : Sample(2),
      sendingTime : Sample(8) ]

EncodeMarketDataPacketHeader(message) ==
    message.msgSeqNum
        \o message.msgSize
        \o message.msgFlags
        \o message.sendingTime

DecodeMarketDataPacketHeader(bytes) ==
    LET msgSeqNum == ReadBytes(bytes, 4) IN IF ~msgSeqNum.ok THEN Fail ELSE
    LET msgSize == ReadBytes(msgSeqNum.rest, 2) IN IF ~msgSize.ok THEN Fail ELSE
    LET msgFlags == ReadBytes(msgSize.rest, 2) IN IF ~msgFlags.ok THEN Fail ELSE
    LET sendingTime == ReadBytes(msgFlags.rest, 8) IN IF ~sendingTime.ok THEN Fail ELSE
    Ok([ msgSeqNum   |-> msgSeqNum.value,
         msgSize     |-> msgSize.value,
         msgFlags    |-> msgFlags.value,
         sendingTime |-> sendingTime.value ], sendingTime.rest)

ZeroMarketDataPacketHeader ==
    [ msgSeqNum   |-> [i \in 1 .. 4 |-> 0],
      msgSize     |-> [i \in 1 .. 2 |-> 0],
      msgFlags    |-> [i \in 1 .. 2 |-> 0],
      sendingTime |-> [i \in 1 .. 8 |-> 0] ]

(* Market Data Packet Header at zero, then each field in turn at the values it is checked at *)
CheckedMarketDataPacketHeader ==
    { ZeroMarketDataPacketHeader }
        \cup { [ZeroMarketDataPacketHeader EXCEPT !.msgSeqNum = one] : one \in Sample(4) }
        \cup { [ZeroMarketDataPacketHeader EXCEPT !.msgSize = one] : one \in Sample(2) }
        \cup { [ZeroMarketDataPacketHeader EXCEPT !.msgFlags = one] : one \in Sample(2) }
        \cup { [ZeroMarketDataPacketHeader EXCEPT !.sendingTime = one] : one \in Sample(8) }

(***************************************************************************)
(* Settl Date 1: 4 bytes                                                   *)
(***************************************************************************)

SettlDate1 ==
    [ year  : Sample(2),
      month : Sample(1),
      day   : Sample(1) ]

EncodeSettlDate1(message) ==
    message.year
        \o message.month
        \o message.day

DecodeSettlDate1(bytes) ==
    LET year == ReadBytes(bytes, 2) IN IF ~year.ok THEN Fail ELSE
    LET month == ReadBytes(year.rest, 1) IN IF ~month.ok THEN Fail ELSE
    LET day == ReadBytes(month.rest, 1) IN IF ~day.ok THEN Fail ELSE
    Ok([ year  |-> year.value,
         month |-> month.value,
         day   |-> day.value ], day.rest)

ZeroSettlDate1 ==
    [ year  |-> [i \in 1 .. 2 |-> 0],
      month |-> [i \in 1 .. 1 |-> 0],
      day   |-> [i \in 1 .. 1 |-> 0] ]

(* Settl Date 1 at zero, then each field in turn at the values it is checked at *)
CheckedSettlDate1 ==
    { ZeroSettlDate1 }
        \cup { [ZeroSettlDate1 EXCEPT !.year = one] : one \in Sample(2) }
        \cup { [ZeroSettlDate1 EXCEPT !.month = one] : one \in Sample(1) }
        \cup { [ZeroSettlDate1 EXCEPT !.day = one] : one \in Sample(1) }

(***************************************************************************)
(* Settl Date 2: 4 bytes                                                   *)
(***************************************************************************)

SettlDate2 ==
    [ year  : Sample(2),
      month : Sample(1),
      day   : Sample(1) ]

EncodeSettlDate2(message) ==
    message.year
        \o message.month
        \o message.day

DecodeSettlDate2(bytes) ==
    LET year == ReadBytes(bytes, 2) IN IF ~year.ok THEN Fail ELSE
    LET month == ReadBytes(year.rest, 1) IN IF ~month.ok THEN Fail ELSE
    LET day == ReadBytes(month.rest, 1) IN IF ~day.ok THEN Fail ELSE
    Ok([ year  |-> year.value,
         month |-> month.value,
         day   |-> day.value ], day.rest)

ZeroSettlDate2 ==
    [ year  |-> [i \in 1 .. 2 |-> 0],
      month |-> [i \in 1 .. 1 |-> 0],
      day   |-> [i \in 1 .. 1 |-> 0] ]

(* Settl Date 2 at zero, then each field in turn at the values it is checked at *)
CheckedSettlDate2 ==
    { ZeroSettlDate2 }
        \cup { [ZeroSettlDate2 EXCEPT !.year = one] : one \in Sample(2) }
        \cup { [ZeroSettlDate2 EXCEPT !.month = one] : one \in Sample(1) }
        \cup { [ZeroSettlDate2 EXCEPT !.day = one] : one \in Sample(1) }

(***************************************************************************)
(* Encoded Security Desc                                                   *)
(***************************************************************************)

EncodedSecurityDesc ==
    [ encodedSecurityDescData : SampleBytes ]

EncodeEncodedSecurityDesc(message) ==
    EncodeUIntLE(Len(message.encodedSecurityDescData), 2)
        \o message.encodedSecurityDescData

DecodeEncodedSecurityDesc(bytes) ==
    LET encodedSecurityDescLength == ReadUIntLE(bytes, 2) IN IF ~encodedSecurityDescLength.ok THEN Fail ELSE
    LET encodedSecurityDescData == ReadBytes(encodedSecurityDescLength.rest, encodedSecurityDescLength.value) IN IF ~encodedSecurityDescData.ok THEN Fail ELSE
    Ok([ encodedSecurityDescData |-> encodedSecurityDescData.value ], encodedSecurityDescData.rest)

ZeroEncodedSecurityDesc ==
    [ encodedSecurityDescData |-> << >> ]

(* Encoded Security Desc at zero, then each field in turn at the values it is checked at *)
CheckedEncodedSecurityDesc ==
    { ZeroEncodedSecurityDesc }
        \cup { [ZeroEncodedSecurityDesc EXCEPT !.encodedSecurityDescData = one] : one \in SampleBytes }

(***************************************************************************)
(* Security Desc                                                           *)
(***************************************************************************)

SecurityDesc ==
    [ securityDescData : SampleBytes ]

EncodeSecurityDesc(message) ==
    EncodeUIntLE(Len(message.securityDescData), 2)
        \o message.securityDescData

DecodeSecurityDesc(bytes) ==
    LET securityDescLength == ReadUIntLE(bytes, 2) IN IF ~securityDescLength.ok THEN Fail ELSE
    LET securityDescData == ReadBytes(securityDescLength.rest, securityDescLength.value) IN IF ~securityDescData.ok THEN Fail ELSE
    Ok([ securityDescData |-> securityDescData.value ], securityDescData.rest)

ZeroSecurityDesc ==
    [ securityDescData |-> << >> ]

(* Security Desc at zero, then each field in turn at the values it is checked at *)
CheckedSecurityDesc ==
    { ZeroSecurityDesc }
        \cup { [ZeroSecurityDesc EXCEPT !.securityDescData = one] : one \in SampleBytes }

(***************************************************************************)
(* Encoded Short Security Desc                                             *)
(***************************************************************************)

EncodedShortSecurityDesc ==
    [ encodedShortSecurityDescData : SampleBytes ]

EncodeEncodedShortSecurityDesc(message) ==
    EncodeUIntLE(Len(message.encodedShortSecurityDescData), 2)
        \o message.encodedShortSecurityDescData

DecodeEncodedShortSecurityDesc(bytes) ==
    LET encodedShortSecurityDescLength == ReadUIntLE(bytes, 2) IN IF ~encodedShortSecurityDescLength.ok THEN Fail ELSE
    LET encodedShortSecurityDescData == ReadBytes(encodedShortSecurityDescLength.rest, encodedShortSecurityDescLength.value) IN IF ~encodedShortSecurityDescData.ok THEN Fail ELSE
    Ok([ encodedShortSecurityDescData |-> encodedShortSecurityDescData.value ], encodedShortSecurityDescData.rest)

ZeroEncodedShortSecurityDesc ==
    [ encodedShortSecurityDescData |-> << >> ]

(* Encoded Short Security Desc at zero, then each field in turn at the values it is checked at *)
CheckedEncodedShortSecurityDesc ==
    { ZeroEncodedShortSecurityDesc }
        \cup { [ZeroEncodedShortSecurityDesc EXCEPT !.encodedShortSecurityDescData = one] : one \in SampleBytes }

(***************************************************************************)
(* Security Definition Message                                             *)
(***************************************************************************)

SecurityDefinitionMessage ==
    [ totNumReports            : Sample(4),
      board                    : Sample(4),
      symbol                   : Sample(12),
      tradingSessionId         : Sample(1),
      tradingSessionSubId      : Sample(1),
      securityType             : Sample(6),
      roundLot                 : Sample(4),
      lotDivider               : Sample(2),
      pricePrecision           : Sample(1),
      minPriceIncrement        : Sample(8),
      currency                 : Sample(4),
      faceValue                : Sample(8),
      settlCurrency            : Sample(4),
      settlDate1               : SettlDate1,
      settlDate2               : SettlDate2,
      settlType                : Sample(12),
      baseSwapPx               : Sample(8),
      marketSegmentId          : Sample(1),
      lowLimitPx               : Sample(8),
      highLimitPx              : Sample(8),
      secStatus                : Sample(1),
      encodedSecurityDesc      : EncodedSecurityDesc,
      securityDesc             : SecurityDesc,
      encodedShortSecurityDesc : EncodedShortSecurityDesc ]

EncodeSecurityDefinitionMessage(message) ==
    message.totNumReports
        \o message.board
        \o message.symbol
        \o message.tradingSessionId
        \o message.tradingSessionSubId
        \o message.securityType
        \o message.roundLot
        \o message.lotDivider
        \o message.pricePrecision
        \o message.minPriceIncrement
        \o message.currency
        \o message.faceValue
        \o message.settlCurrency
        \o EncodeSettlDate1(message.settlDate1)
        \o EncodeSettlDate2(message.settlDate2)
        \o message.settlType
        \o message.baseSwapPx
        \o message.marketSegmentId
        \o message.lowLimitPx
        \o message.highLimitPx
        \o message.secStatus
        \o EncodeEncodedSecurityDesc(message.encodedSecurityDesc)
        \o EncodeSecurityDesc(message.securityDesc)
        \o EncodeEncodedShortSecurityDesc(message.encodedShortSecurityDesc)

DecodeSecurityDefinitionMessage(bytes) ==
    LET totNumReports == ReadBytes(bytes, 4) IN IF ~totNumReports.ok THEN Fail ELSE
    LET board == ReadBytes(totNumReports.rest, 4) IN IF ~board.ok THEN Fail ELSE
    LET symbol == ReadBytes(board.rest, 12) IN IF ~symbol.ok THEN Fail ELSE
    LET tradingSessionId == ReadBytes(symbol.rest, 1) IN IF ~tradingSessionId.ok THEN Fail ELSE
    LET tradingSessionSubId == ReadBytes(tradingSessionId.rest, 1) IN IF ~tradingSessionSubId.ok THEN Fail ELSE
    LET securityType == ReadBytes(tradingSessionSubId.rest, 6) IN IF ~securityType.ok THEN Fail ELSE
    LET roundLot == ReadBytes(securityType.rest, 4) IN IF ~roundLot.ok THEN Fail ELSE
    LET lotDivider == ReadBytes(roundLot.rest, 2) IN IF ~lotDivider.ok THEN Fail ELSE
    LET pricePrecision == ReadBytes(lotDivider.rest, 1) IN IF ~pricePrecision.ok THEN Fail ELSE
    LET minPriceIncrement == ReadBytes(pricePrecision.rest, 8) IN IF ~minPriceIncrement.ok THEN Fail ELSE
    LET currency == ReadBytes(minPriceIncrement.rest, 4) IN IF ~currency.ok THEN Fail ELSE
    LET faceValue == ReadBytes(currency.rest, 8) IN IF ~faceValue.ok THEN Fail ELSE
    LET settlCurrency == ReadBytes(faceValue.rest, 4) IN IF ~settlCurrency.ok THEN Fail ELSE
    LET settlDate1 == DecodeSettlDate1(settlCurrency.rest) IN IF ~settlDate1.ok THEN Fail ELSE
    LET settlDate2 == DecodeSettlDate2(settlDate1.rest) IN IF ~settlDate2.ok THEN Fail ELSE
    LET settlType == ReadBytes(settlDate2.rest, 12) IN IF ~settlType.ok THEN Fail ELSE
    LET baseSwapPx == ReadBytes(settlType.rest, 8) IN IF ~baseSwapPx.ok THEN Fail ELSE
    LET marketSegmentId == ReadBytes(baseSwapPx.rest, 1) IN IF ~marketSegmentId.ok THEN Fail ELSE
    LET lowLimitPx == ReadBytes(marketSegmentId.rest, 8) IN IF ~lowLimitPx.ok THEN Fail ELSE
    LET highLimitPx == ReadBytes(lowLimitPx.rest, 8) IN IF ~highLimitPx.ok THEN Fail ELSE
    LET secStatus == ReadBytes(highLimitPx.rest, 1) IN IF ~secStatus.ok THEN Fail ELSE
    LET encodedSecurityDesc == DecodeEncodedSecurityDesc(secStatus.rest) IN IF ~encodedSecurityDesc.ok THEN Fail ELSE
    LET securityDesc == DecodeSecurityDesc(encodedSecurityDesc.rest) IN IF ~securityDesc.ok THEN Fail ELSE
    LET encodedShortSecurityDesc == DecodeEncodedShortSecurityDesc(securityDesc.rest) IN IF ~encodedShortSecurityDesc.ok THEN Fail ELSE
    Ok([ totNumReports            |-> totNumReports.value,
         board                    |-> board.value,
         symbol                   |-> symbol.value,
         tradingSessionId         |-> tradingSessionId.value,
         tradingSessionSubId      |-> tradingSessionSubId.value,
         securityType             |-> securityType.value,
         roundLot                 |-> roundLot.value,
         lotDivider               |-> lotDivider.value,
         pricePrecision           |-> pricePrecision.value,
         minPriceIncrement        |-> minPriceIncrement.value,
         currency                 |-> currency.value,
         faceValue                |-> faceValue.value,
         settlCurrency            |-> settlCurrency.value,
         settlDate1               |-> settlDate1.value,
         settlDate2               |-> settlDate2.value,
         settlType                |-> settlType.value,
         baseSwapPx               |-> baseSwapPx.value,
         marketSegmentId          |-> marketSegmentId.value,
         lowLimitPx               |-> lowLimitPx.value,
         highLimitPx              |-> highLimitPx.value,
         secStatus                |-> secStatus.value,
         encodedSecurityDesc      |-> encodedSecurityDesc.value,
         securityDesc             |-> securityDesc.value,
         encodedShortSecurityDesc |-> encodedShortSecurityDesc.value ], encodedShortSecurityDesc.rest)

ZeroSecurityDefinitionMessage ==
    [ totNumReports            |-> [i \in 1 .. 4 |-> 0],
      board                    |-> [i \in 1 .. 4 |-> 0],
      symbol                   |-> [i \in 1 .. 12 |-> 0],
      tradingSessionId         |-> [i \in 1 .. 1 |-> 0],
      tradingSessionSubId      |-> [i \in 1 .. 1 |-> 0],
      securityType             |-> [i \in 1 .. 6 |-> 0],
      roundLot                 |-> [i \in 1 .. 4 |-> 0],
      lotDivider               |-> [i \in 1 .. 2 |-> 0],
      pricePrecision           |-> [i \in 1 .. 1 |-> 0],
      minPriceIncrement        |-> [i \in 1 .. 8 |-> 0],
      currency                 |-> [i \in 1 .. 4 |-> 0],
      faceValue                |-> [i \in 1 .. 8 |-> 0],
      settlCurrency            |-> [i \in 1 .. 4 |-> 0],
      settlDate1               |-> ZeroSettlDate1,
      settlDate2               |-> ZeroSettlDate2,
      settlType                |-> [i \in 1 .. 12 |-> 0],
      baseSwapPx               |-> [i \in 1 .. 8 |-> 0],
      marketSegmentId          |-> [i \in 1 .. 1 |-> 0],
      lowLimitPx               |-> [i \in 1 .. 8 |-> 0],
      highLimitPx              |-> [i \in 1 .. 8 |-> 0],
      secStatus                |-> [i \in 1 .. 1 |-> 0],
      encodedSecurityDesc      |-> ZeroEncodedSecurityDesc,
      securityDesc             |-> ZeroSecurityDesc,
      encodedShortSecurityDesc |-> ZeroEncodedShortSecurityDesc ]

(* Security Definition Message at zero, then each field in turn at the values it is checked at *)
CheckedSecurityDefinitionMessage ==
    { ZeroSecurityDefinitionMessage }
        \cup { [ZeroSecurityDefinitionMessage EXCEPT !.totNumReports = one] : one \in Sample(4) }
        \cup { [ZeroSecurityDefinitionMessage EXCEPT !.board = one] : one \in Sample(4) }
        \cup { [ZeroSecurityDefinitionMessage EXCEPT !.symbol = one] : one \in Sample(12) }
        \cup { [ZeroSecurityDefinitionMessage EXCEPT !.tradingSessionId = one] : one \in Sample(1) }
        \cup { [ZeroSecurityDefinitionMessage EXCEPT !.tradingSessionSubId = one] : one \in Sample(1) }
        \cup { [ZeroSecurityDefinitionMessage EXCEPT !.securityType = one] : one \in Sample(6) }
        \cup { [ZeroSecurityDefinitionMessage EXCEPT !.roundLot = one] : one \in Sample(4) }
        \cup { [ZeroSecurityDefinitionMessage EXCEPT !.lotDivider = one] : one \in Sample(2) }
        \cup { [ZeroSecurityDefinitionMessage EXCEPT !.pricePrecision = one] : one \in Sample(1) }
        \cup { [ZeroSecurityDefinitionMessage EXCEPT !.minPriceIncrement = one] : one \in Sample(8) }
        \cup { [ZeroSecurityDefinitionMessage EXCEPT !.currency = one] : one \in Sample(4) }
        \cup { [ZeroSecurityDefinitionMessage EXCEPT !.faceValue = one] : one \in Sample(8) }
        \cup { [ZeroSecurityDefinitionMessage EXCEPT !.settlCurrency = one] : one \in Sample(4) }
        \cup { [ZeroSecurityDefinitionMessage EXCEPT !.settlDate1 = one] : one \in CheckedSettlDate1 }
        \cup { [ZeroSecurityDefinitionMessage EXCEPT !.settlDate2 = one] : one \in CheckedSettlDate2 }
        \cup { [ZeroSecurityDefinitionMessage EXCEPT !.settlType = one] : one \in Sample(12) }
        \cup { [ZeroSecurityDefinitionMessage EXCEPT !.baseSwapPx = one] : one \in Sample(8) }
        \cup { [ZeroSecurityDefinitionMessage EXCEPT !.marketSegmentId = one] : one \in Sample(1) }
        \cup { [ZeroSecurityDefinitionMessage EXCEPT !.lowLimitPx = one] : one \in Sample(8) }
        \cup { [ZeroSecurityDefinitionMessage EXCEPT !.highLimitPx = one] : one \in Sample(8) }
        \cup { [ZeroSecurityDefinitionMessage EXCEPT !.secStatus = one] : one \in Sample(1) }
        \cup { [ZeroSecurityDefinitionMessage EXCEPT !.encodedSecurityDesc = one] : one \in CheckedEncodedSecurityDesc }
        \cup { [ZeroSecurityDefinitionMessage EXCEPT !.securityDesc = one] : one \in CheckedSecurityDesc }
        \cup { [ZeroSecurityDefinitionMessage EXCEPT !.encodedShortSecurityDesc = one] : one \in CheckedEncodedShortSecurityDesc }

(***************************************************************************)
(* Payload, selected by Template Id                                        *)
(***************************************************************************)

HeartbeatMessageCode == 1  \* 0x01
SecurityDefinitionMessageCode == 8  \* 0x08

Payload ==
    [ tag : {HeartbeatMessageCode}, body : {[empty |-> 0]} ]
        \cup [ tag : {SecurityDefinitionMessageCode}, body : SecurityDefinitionMessage ]

EncodePayload(message) ==
    CASE message.tag = HeartbeatMessageCode -> << >>
      [] message.tag = SecurityDefinitionMessageCode -> EncodeSecurityDefinitionMessage(message.body)

DecodePayload(tag, bytes) ==
    LET read ==
            CASE tag = HeartbeatMessageCode -> Ok([empty |-> 0], bytes)
              [] tag = SecurityDefinitionMessageCode -> DecodeSecurityDefinitionMessage(bytes)
              [] OTHER -> Fail
    IN  IF ~read.ok THEN Fail ELSE Ok([tag |-> tag, body |-> read.value], read.rest)

ZeroPayload == [tag |-> HeartbeatMessageCode, body |-> [empty |-> 0]]

(* Each Payload in turn, at the values the message it names is checked at *)
CheckedPayload ==
    { [tag |-> HeartbeatMessageCode, body |-> [empty |-> 0]] }
        \cup { [tag |-> SecurityDefinitionMessageCode, body |-> one] : one \in CheckedSecurityDefinitionMessage }

(***************************************************************************)
(* Message                                                                 *)
(***************************************************************************)

Message ==
    [ blockLength : Sample(2),
      schemaId    : Sample(2),
      version     : Sample(2),
      payload     : Payload ]

EncodeMessage(message) ==
    message.blockLength
        \o EncodeUIntLE(message.payload.tag, 2)
        \o message.schemaId
        \o message.version
        \o EncodePayload(message.payload)

DecodeMessage(bytes) ==
    LET blockLength == ReadBytes(bytes, 2) IN IF ~blockLength.ok THEN Fail ELSE
    LET templateId == ReadUIntLE(blockLength.rest, 2) IN IF ~templateId.ok THEN Fail ELSE
    LET schemaId == ReadBytes(templateId.rest, 2) IN IF ~schemaId.ok THEN Fail ELSE
    LET version == ReadBytes(schemaId.rest, 2) IN IF ~version.ok THEN Fail ELSE
    LET payload == DecodePayload(templateId.value, version.rest) IN IF ~payload.ok THEN Fail ELSE
    Ok([ blockLength |-> blockLength.value,
         schemaId    |-> schemaId.value,
         version     |-> version.value,
         payload     |-> payload.value ], payload.rest)

ZeroMessage ==
    [ blockLength |-> [i \in 1 .. 2 |-> 0],
      schemaId    |-> [i \in 1 .. 2 |-> 0],
      version     |-> [i \in 1 .. 2 |-> 0],
      payload     |-> ZeroPayload ]

(* Message at zero, then each field in turn at the values it is checked at *)
CheckedMessage ==
    { ZeroMessage }
        \cup { [ZeroMessage EXCEPT !.blockLength = one] : one \in Sample(2) }
        \cup { [ZeroMessage EXCEPT !.schemaId = one] : one \in Sample(2) }
        \cup { [ZeroMessage EXCEPT !.version = one] : one \in Sample(2) }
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
    { [ZeroMessage EXCEPT !.payload = [tag |-> HeartbeatMessageCode, body |-> [empty |-> 0]]],
      [ZeroMessage EXCEPT !.payload = [tag |-> SecurityDefinitionMessageCode, body |-> ZeroSecurityDefinitionMessage]] }

(***************************************************************************)
(* Udp Packet                                                              *)
(***************************************************************************)

UdpPacket ==
    [ marketDataPacketHeader : MarketDataPacketHeader,
      message                : SampleLists(OneMessage) ]

EncodeUdpPacket(message) ==
    EncodeMarketDataPacketHeader(message.marketDataPacketHeader)
        \o EncodeMessageList(message.message)

DecodeUdpPacket(bytes) ==
    LET marketDataPacketHeader == DecodeMarketDataPacketHeader(bytes) IN IF ~marketDataPacketHeader.ok THEN Fail ELSE
    LET message == ReadMessageAll(marketDataPacketHeader.rest) IN IF ~message.ok THEN Fail ELSE
    Ok([ marketDataPacketHeader |-> marketDataPacketHeader.value,
         message                |-> message.value ], message.rest)

ZeroUdpPacket ==
    [ marketDataPacketHeader |-> ZeroMarketDataPacketHeader,
      message                |-> << >> ]

(* Udp Packet at zero, then each field in turn at the values it is checked at *)
CheckedUdpPacket ==
    { ZeroUdpPacket }
        \cup { [ZeroUdpPacket EXCEPT !.marketDataPacketHeader = one] : one \in CheckedMarketDataPacketHeader }
        \cup { [ZeroUdpPacket EXCEPT !.message = one] : one \in SampleLists(OneMessage) }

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

(* Every Market Data Packet Header decodes back to what was encoded, and leaves nothing over *)
RoundTripMarketDataPacketHeader ==
    \A message \in CheckedMarketDataPacketHeader :
        LET read == DecodeMarketDataPacketHeader(EncodeMarketDataPacketHeader(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Settl Date 1 decodes back to what was encoded, and leaves nothing over *)
RoundTripSettlDate1 ==
    \A message \in CheckedSettlDate1 :
        LET read == DecodeSettlDate1(EncodeSettlDate1(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Settl Date 2 decodes back to what was encoded, and leaves nothing over *)
RoundTripSettlDate2 ==
    \A message \in CheckedSettlDate2 :
        LET read == DecodeSettlDate2(EncodeSettlDate2(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Encoded Security Desc decodes back to what was encoded, and leaves nothing over *)
RoundTripEncodedSecurityDesc ==
    \A message \in CheckedEncodedSecurityDesc :
        LET read == DecodeEncodedSecurityDesc(EncodeEncodedSecurityDesc(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Security Desc decodes back to what was encoded, and leaves nothing over *)
RoundTripSecurityDesc ==
    \A message \in CheckedSecurityDesc :
        LET read == DecodeSecurityDesc(EncodeSecurityDesc(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Encoded Short Security Desc decodes back to what was encoded, and leaves nothing over *)
RoundTripEncodedShortSecurityDesc ==
    \A message \in CheckedEncodedShortSecurityDesc :
        LET read == DecodeEncodedShortSecurityDesc(EncodeEncodedShortSecurityDesc(message))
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

(* Every Message decodes back to what was encoded, and leaves nothing over *)
RoundTripMessage ==
    \A message \in CheckedMessage :
        LET read == DecodeMessage(EncodeMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Udp Packet decodes back to what was encoded, and leaves nothing over *)
RoundTripUdpPacket ==
    \A message \in CheckedUdpPacket :
        LET read == DecodeUdpPacket(EncodeUdpPacket(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* A Payload is selected by the Template Id it is written under *)
SelectsPayload ==
    \A message \in CheckedPayload :
        LET sent == EncodePayload(message)
            read == DecodePayload(message.tag, sent)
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

(* Market Data Packet Header laid out: what each field holds, and the bytes the model sends it as *)
LaidMarketDataPacketHeader ==
    << [ value |-> [ msgSeqNum   |-> Placed(1, 4),
                     msgSize     |-> Placed(5, 2),
                     msgFlags    |-> Placed(7, 2),
                     sendingTime |-> Placed(9, 8) ],
         sent  |-> Placed(1, 16) ] >>

(* Market Data Packet Header writes every byte where the model places it, and reads it from there *)
LayoutMarketDataPacketHeader ==
    \A at \in DOMAIN LaidMarketDataPacketHeader :
        LET laid == LaidMarketDataPacketHeader[at]
            read == DecodeMarketDataPacketHeader(laid.sent)
        IN  /\ EncodeMarketDataPacketHeader(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Settl Date 1 laid out: what each field holds, and the bytes the model sends it as *)
LaidSettlDate1 ==
    << [ value |-> [ year  |-> Placed(1, 2),
                     month |-> Placed(3, 1),
                     day   |-> Placed(4, 1) ],
         sent  |-> Placed(1, 4) ] >>

(* Settl Date 1 writes every byte where the model places it, and reads it from there *)
LayoutSettlDate1 ==
    \A at \in DOMAIN LaidSettlDate1 :
        LET laid == LaidSettlDate1[at]
            read == DecodeSettlDate1(laid.sent)
        IN  /\ EncodeSettlDate1(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Settl Date 2 laid out: what each field holds, and the bytes the model sends it as *)
LaidSettlDate2 ==
    << [ value |-> [ year  |-> Placed(1, 2),
                     month |-> Placed(3, 1),
                     day   |-> Placed(4, 1) ],
         sent  |-> Placed(1, 4) ] >>

(* Settl Date 2 writes every byte where the model places it, and reads it from there *)
LayoutSettlDate2 ==
    \A at \in DOMAIN LaidSettlDate2 :
        LET laid == LaidSettlDate2[at]
            read == DecodeSettlDate2(laid.sent)
        IN  /\ EncodeSettlDate2(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Encoded Security Desc laid out: what each field holds, and the bytes the model sends it as *)
LaidEncodedSecurityDesc ==
    << [ value |-> [ encodedSecurityDescData |-> Placed(3, 3) ],
         sent  |-> <<3, 0>> \o Placed(3, 3) ] >>

(* Encoded Security Desc writes every byte where the model places it, and reads it from there *)
LayoutEncodedSecurityDesc ==
    \A at \in DOMAIN LaidEncodedSecurityDesc :
        LET laid == LaidEncodedSecurityDesc[at]
            read == DecodeEncodedSecurityDesc(laid.sent)
        IN  /\ EncodeEncodedSecurityDesc(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Security Desc laid out: what each field holds, and the bytes the model sends it as *)
LaidSecurityDesc ==
    << [ value |-> [ securityDescData |-> Placed(3, 3) ],
         sent  |-> <<3, 0>> \o Placed(3, 3) ] >>

(* Security Desc writes every byte where the model places it, and reads it from there *)
LayoutSecurityDesc ==
    \A at \in DOMAIN LaidSecurityDesc :
        LET laid == LaidSecurityDesc[at]
            read == DecodeSecurityDesc(laid.sent)
        IN  /\ EncodeSecurityDesc(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Encoded Short Security Desc laid out: what each field holds, and the bytes the model sends it as *)
LaidEncodedShortSecurityDesc ==
    << [ value |-> [ encodedShortSecurityDescData |-> Placed(3, 3) ],
         sent  |-> <<3, 0>> \o Placed(3, 3) ] >>

(* Encoded Short Security Desc writes every byte where the model places it, and reads it from there *)
LayoutEncodedShortSecurityDesc ==
    \A at \in DOMAIN LaidEncodedShortSecurityDesc :
        LET laid == LaidEncodedShortSecurityDesc[at]
            read == DecodeEncodedShortSecurityDesc(laid.sent)
        IN  /\ EncodeEncodedShortSecurityDesc(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Security Definition Message laid out: what each field holds, and the bytes the model sends it as *)
LaidSecurityDefinitionMessage ==
    << [ value |-> [ totNumReports            |-> Placed(1, 4),
                     board                    |-> Placed(5, 4),
                     symbol                   |-> Placed(9, 12),
                     tradingSessionId         |-> Placed(21, 1),
                     tradingSessionSubId      |-> Placed(22, 1),
                     securityType             |-> Placed(23, 6),
                     roundLot                 |-> Placed(29, 4),
                     lotDivider               |-> Placed(33, 2),
                     pricePrecision           |-> Placed(35, 1),
                     minPriceIncrement        |-> Placed(36, 8),
                     currency                 |-> Placed(44, 4),
                     faceValue                |-> Placed(48, 8),
                     settlCurrency            |-> Placed(56, 4),
                     settlDate1               |-> LaidSettlDate1[1].value,
                     settlDate2               |-> LaidSettlDate2[1].value,
                     settlType                |-> Placed(68, 12),
                     baseSwapPx               |-> Placed(80, 8),
                     marketSegmentId          |-> Placed(88, 1),
                     lowLimitPx               |-> Placed(89, 8),
                     highLimitPx              |-> Placed(97, 8),
                     secStatus                |-> Placed(105, 1),
                     encodedSecurityDesc      |-> LaidEncodedSecurityDesc[1].value,
                     securityDesc             |-> LaidSecurityDesc[1].value,
                     encodedShortSecurityDesc |-> LaidEncodedShortSecurityDesc[1].value ],
         sent  |-> Placed(1, 59) \o LaidSettlDate1[1].sent \o LaidSettlDate2[1].sent \o Placed(68, 38) \o LaidEncodedSecurityDesc[1].sent \o LaidSecurityDesc[1].sent \o LaidEncodedShortSecurityDesc[1].sent ] >>

(* Security Definition Message writes every byte where the model places it, and reads it from there *)
LayoutSecurityDefinitionMessage ==
    \A at \in DOMAIN LaidSecurityDefinitionMessage :
        LET laid == LaidSecurityDefinitionMessage[at]
            read == DecodeSecurityDefinitionMessage(laid.sent)
        IN  /\ EncodeSecurityDefinitionMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Message laid out: what each field holds, and the bytes the model sends it as *)
LaidMessage ==
    LET first ==
            [ blockLength |-> Placed(1, 2),
              schemaId    |-> Placed(5, 2),
              version     |-> Placed(7, 2),
              payload     |-> [tag |-> HeartbeatMessageCode, body |-> [empty |-> 0]] ]
    IN
    << [ value |-> first,
         sent  |-> Placed(1, 2) \o <<1, 0>> \o Placed(5, 4) ],
       [ value |-> [first EXCEPT !.payload = [tag |-> SecurityDefinitionMessageCode, body |-> LaidSecurityDefinitionMessage[1].value]],
         sent  |-> Placed(1, 2) \o <<8, 0>> \o Placed(5, 4) \o LaidSecurityDefinitionMessage[1].sent ] >>

(* Message writes every byte where the model places it, and reads it from there *)
LayoutMessage ==
    \A at \in DOMAIN LaidMessage :
        LET laid == LaidMessage[at]
            read == DecodeMessage(laid.sent)
        IN  /\ EncodeMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Udp Packet laid out: what each field holds, and the bytes the model sends it as *)
LaidUdpPacket ==
    << [ value |-> [ marketDataPacketHeader |-> LaidMarketDataPacketHeader[1].value,
                     message                |-> <<LaidMessage[1].value, LaidMessage[2].value>> ],
         sent  |-> LaidMarketDataPacketHeader[1].sent \o LaidMessage[1].sent \o LaidMessage[2].sent ] >>

(* Udp Packet writes every byte where the model places it, and reads it from there *)
LayoutUdpPacket ==
    \A at \in DOMAIN LaidUdpPacket :
        LET laid == LaidUdpPacket[at]
            read == DecodeUdpPacket(laid.sent)
        IN  /\ EncodeUdpPacket(laid.value) = laid.sent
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
